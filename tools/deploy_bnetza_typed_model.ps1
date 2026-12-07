[CmdletBinding()]
param(
    [string]$ReadinessPath,
    [string]$BaselinePath,
    [string]$MigrationPath,
    [string]$ValidatorPath,
    [string]$DiagnosticPath,
    [string]$RollbackPath,
    [string]$ReportDirectory
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Resolve defaults from the script path, not from a parameter default. This is
# reliable when invoked from SSMS, a scheduled task, or another directory.
$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot
. (Join-Path $scriptRoot 'bnetza_runner_contract.ps1')
if ([string]::IsNullOrWhiteSpace($ReadinessPath)) { $ReadinessPath = Join-Path $projectRoot 'sql\bnetza_validation\00_bnetza_source_readiness.sql' }
if ([string]::IsNullOrWhiteSpace($BaselinePath)) { $BaselinePath = Join-Path $projectRoot 'sql\bnetza_validation\03_bnetza_raw_baseline.sql' }
if ([string]::IsNullOrWhiteSpace($MigrationPath)) { $MigrationPath = Join-Path $projectRoot 'sql\migrations\20261207_01_create_bnetza_typed_model.sql' }
if ([string]::IsNullOrWhiteSpace($ValidatorPath)) { $ValidatorPath = Join-Path $projectRoot 'sql\bnetza_validation\01_validate_bnetza_typed_model.sql' }
if ([string]::IsNullOrWhiteSpace($DiagnosticPath)) { $DiagnosticPath = Join-Path $projectRoot 'sql\bnetza_validation\02_diagnose_bnetza_position_slot.sql' }
if ([string]::IsNullOrWhiteSpace($RollbackPath)) { $RollbackPath = Join-Path $projectRoot 'sql\bnetza_validation\04_verify_bnetza_rollback_state.sql' }
if ([string]::IsNullOrWhiteSpace($ReportDirectory)) { $ReportDirectory = Join-Path $projectRoot 'reports' }

$approvedIdentity = 'ws2025\saeed'
$currentIdentity = [Security.Principal.WindowsIdentity]::GetCurrent().Name
$stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ')
$sourcePath = 'C:\PowerBI\EVChargingRaw\bnetza\Ladesaeulenregister_BNetzA_2026-09-30.xlsx'
$sourceExpectedSha256 = '1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342'
$reportPath = Join-Path $ReportDirectory "bnetza-typed-deployment-$stamp.json"
New-Item -ItemType Directory -Force -Path $ReportDirectory | Out-Null

function Resolve-ExistingPath([string]$PathValue) {
    if (-not (Test-Path -LiteralPath $PathValue -PathType Leaf)) {
        return $null
    }
    return (Resolve-Path -LiteralPath $PathValue).Path
}

function Get-Sha256OrNull([string]$PathValue) {
    $resolved = Resolve-ExistingPath $PathValue
    if ($null -eq $resolved) { return $null }
    return (Get-FileHash -LiteralPath $resolved -Algorithm SHA256).Hash.ToLowerInvariant()
}

$scriptPaths = [ordered]@{
    readiness = Resolve-ExistingPath $ReadinessPath
    baseline = Resolve-ExistingPath $BaselinePath
    migration = Resolve-ExistingPath $MigrationPath
    validator = Resolve-ExistingPath $ValidatorPath
    diagnostic = Resolve-ExistingPath $DiagnosticPath
    rollback = Resolve-ExistingPath $RollbackPath
}
$scriptHashes = [ordered]@{}
foreach ($key in $scriptPaths.Keys) {
    $scriptHashes[$key] = if ($null -eq $scriptPaths[$key]) { $null } else { Get-Sha256OrNull $scriptPaths[$key] }
}
$sourceObservedSha256 = Get-Sha256OrNull $sourcePath
$sourceIdentity = [ordered]@{
    path = $sourcePath
    expected_sha256 = $sourceExpectedSha256
    observed_sha256 = $sourceObservedSha256
    status = if ($sourceObservedSha256 -eq $sourceExpectedSha256) { 'PASS' } else { 'FAIL_OR_MISSING' }
}

if ($currentIdentity -cne $approvedIdentity) {
    $blocked = [ordered]@{
        status = 'BNETZA_TYPED_READY_FOR_APPROVED_DEPLOYMENT'
        generated_utc = (Get-Date).ToUniversalTime().ToString('o')
        database_connection_attempted = $false
        writes_attempted = $false
        writes_performed = $false
        approved_identity = $approvedIdentity
        actual_identity = $currentIdentity
        server = 'lpc:.\SQLEXPRESS'
        database = 'GermanyEVCharging'
        source_identity = $sourceIdentity
        scripts = $scriptPaths
        script_sha256 = $scriptHashes
        blockers = @('Live SQL is refused because the current Windows identity is not ws2025\saeed.', 'No migration, import, DDL, DML, or identity impersonation was attempted.')
        required_operator_command = '.\tools\deploy_bnetza_typed_model.ps1'
    }
    Write-BnetzaEvidence $blocked $reportPath 3
    exit 3
}

foreach ($key in $scriptPaths.Keys) {
    if ($null -eq $scriptPaths[$key]) {
        throw "Required BNetzA deployment script is missing: $key"
    }
}
if ($sourceObservedSha256 -ne $sourceExpectedSha256) {
    throw "Approved BNetzA workbook is missing or its SHA-256 differs from the approved value."
}

$sourceAuditPath = Join-Path $projectRoot 'reports\bnetza-source-audit-20261207.json'
if (-not (Test-Path -LiteralPath $sourceAuditPath -PathType Leaf)) {
    throw "The independent offline BNetzA source audit report is missing."
}
$sourceAudit = Read-BnetzaCapturedText $sourceAuditPath | ConvertFrom-Json
if ($sourceAudit.status -cne 'PASS' -or $sourceAudit.database_connection_attempted -ne $false -or $sourceAudit.writes_performed -ne $false) {
    throw "The independent BNetzA source audit is not PASS/read-only."
}

$sqlcmd = (Get-Command sqlcmd -CommandType Application -ErrorAction Stop).Source
$evidence = [ordered]@{
    status = 'BNETZA_DEPLOYMENT_NOT_FINISHED'
    generated_utc = (Get-Date).ToUniversalTime().ToString('o')
    database_connection_attempted = $false
    writes_attempted = $false
    writes_performed = $false
    approved_identity = $approvedIdentity
    actual_identity = $currentIdentity
    server = 'lpc:.\SQLEXPRESS'
    database = 'GermanyEVCharging'
    source_identity = $sourceIdentity
    scripts = $scriptPaths
    script_sha256 = $scriptHashes
    source_audit_report = $sourceAuditPath
    steps = [ordered]@{}
    blockers = @()
}

function Invoke-ReviewedSql([string]$StepName, [string]$ScriptPath) {
    $stdoutPath = Join-Path $ReportDirectory "bnetza-$StepName-$stamp.stdout.txt"
    $stderrPath = Join-Path $ReportDirectory "bnetza-$StepName-$stamp.stderr.txt"
    $arguments = @(
        '-S', 'lpc:.\SQLEXPRESS',
        '-E',
        '-C',
        '-d', 'GermanyEVCharging',
        '-b',
        '-y', '0',
        '-Y', '0',
        '-i', $ScriptPath
    )
    $process = Start-Process `
        -FilePath $sqlcmd `
        -ArgumentList $arguments `
        -RedirectStandardOutput $stdoutPath `
        -RedirectStandardError $stderrPath `
        -NoNewWindow `
        -Wait `
        -PassThru
    $stdout = Read-BnetzaCapturedText $stdoutPath
    $stderr = Read-BnetzaCapturedText $stderrPath
    $evidence.database_connection_attempted = $true
    $evidence.steps[$StepName] = [ordered]@{
        script = $ScriptPath
        arguments = $arguments
        exit_code = $process.ExitCode
        stdout_path = (Resolve-Path -LiteralPath $stdoutPath).Path
        stderr_path = (Resolve-Path -LiteralPath $stderrPath).Path
        stdout = [string]$stdout
        stderr = [string]$stderr
    }
    return [pscustomobject]@{ ExitCode = $process.ExitCode; Stdout = $stdout; Stderr = $stderr; StdoutPath = $stdoutPath; StderrPath = $stderrPath }
}

function Get-PrintedToken([string]$Text, [string]$Name) {
    $match = [regex]::Match($Text, "(?im)" + [regex]::Escape($Name) + "\s*=\s*([0-9A-F]{64})")
    if ($match.Success) { return $match.Groups[1].Value.ToLowerInvariant() }
    return $null
}

$baseline = Invoke-ReviewedSql 'baseline-before' $scriptPaths.baseline
if ($baseline.ExitCode -ne 0) {
    $evidence.status = 'BNETZA_TYPED_FAILED_OR_ROLLED_BACK'
    $evidence.blockers += 'Read-only RAW/CTL baseline failed; migration was not attempted.'
    $evidence.report_path = $reportPath
    Write-BnetzaEvidence $evidence $reportPath $baseline.ExitCode
    exit $baseline.ExitCode
}
$baselinePayload = Get-PrintedToken $baseline.Stdout 'BNETZA_RAW_BASELINE_PAYLOAD_SHA256'
$baselineControl = Get-PrintedToken $baseline.Stdout 'BNETZA_RAW_BASELINE_CONTROL_SHA256'
if ($null -eq $baselinePayload -or $null -eq $baselineControl) {
    $evidence.status = 'BNETZA_TYPED_FAILED_OR_ROLLED_BACK'
    $evidence.blockers += 'Baseline completed without independently parseable RAW/CTL fingerprints; migration was not attempted.'
    $evidence.report_path = $reportPath
    Write-BnetzaEvidence $evidence $reportPath 1
    exit 1
}

$readiness = Invoke-ReviewedSql 'readiness' $scriptPaths.readiness
$readinessContract = Test-BnetzaReadinessOutput $readiness.Stdout
$readinessGatePassed = $readiness.ExitCode -eq 0 -and $readinessContract.Valid
if (-not $readinessGatePassed) {
    $evidence.status = 'BNETZA_TYPED_FAILED_OR_ROLLED_BACK'
    $evidence.blockers += 'Read-only source readiness failed its exact output contract or SQL exit-code gate; migration was not attempted.'
    $evidence.readiness_contract = $readinessContract
    $evidence.report_path = $reportPath
    $readinessFailureExitCode = if ($readiness.ExitCode -ne 0) { $readiness.ExitCode } else { 1 }
    Write-BnetzaEvidence $evidence $reportPath $readinessFailureExitCode
    exit $readinessFailureExitCode
}

$evidence.writes_attempted = $true
$migration = Invoke-ReviewedSql 'migration' $scriptPaths.migration
if ($migration.ExitCode -ne 0 -or -not (Test-BnetzaDeploymentCommitOutput $migration.Stdout)) {
    $rollback = Invoke-ReviewedSql 'rollback-state' $scriptPaths.rollback
    $rollbackPass = $rollback.ExitCode -eq 0 -and (Test-BnetzaRollbackAbsentOutput $rollback.Stdout)
    $evidence.status = if ($rollbackPass) { 'BNETZA_TYPED_FAILED_OR_ROLLED_BACK' } else { 'BNETZA_TYPED_FAILED_OR_ROLLED_BACK_REVIEW_TARGET_STATE' }
    $evidence.blockers += 'Migration did not commit a validated transaction.'
    if (-not $rollbackPass) { $evidence.blockers += 'Independent rollback-state check did not prove target absence.' }
    $evidence.report_path = $reportPath
    $migrationFailureExitCode = if ($migration.ExitCode -ne 0) { $migration.ExitCode } else { 1 }
    Write-BnetzaEvidence $evidence $reportPath $migrationFailureExitCode
    exit $migrationFailureExitCode
}

$evidence.writes_performed = $true
$validator = Invoke-ReviewedSql 'validator' $scriptPaths.validator
$validatorPayload = Get-PrintedToken $validator.Stdout 'BNETZA_RAW_BASELINE_PAYLOAD_SHA256'
$validatorControl = Get-PrintedToken $validator.Stdout 'BNETZA_RAW_BASELINE_CONTROL_SHA256'
$baselineUnchanged = $null -ne $validatorPayload -and $validatorPayload -eq $baselinePayload -and $validatorControl -eq $baselineControl
$validatorPass = Test-BnetzaFinalNumericPassOutput $validator.Stdout 'BNETZA_TYPED_VALIDATION' 16
if ($validator.ExitCode -ne 0 -or -not $validatorPass -or -not $baselineUnchanged) {
    $evidence.status = 'BNETZA_TYPED_DEPLOYMENT_COMMITTED_PENDING_VALIDATION'
    $evidence.blockers += 'Independent post-commit validator did not pass, or RAW/CTL baseline fingerprints changed.'
    $evidence.baseline_fingerprint_match = $baselineUnchanged
    $evidence.report_path = $reportPath
    $validatorFailureExitCode = if ($validator.ExitCode -ne 0) { $validator.ExitCode } else { 1 }
    Write-BnetzaEvidence $evidence $reportPath $validatorFailureExitCode
    exit $validatorFailureExitCode
}

$diagnostic = Invoke-ReviewedSql 'position-slot-diagnostic' $scriptPaths.diagnostic
$diagnosticPass = Test-BnetzaFinalNumericPassOutput $diagnostic.Stdout 'BNETZA_POSITION_SLOT_DIAGNOSTIC' 5
if ($diagnostic.ExitCode -ne 0 -or -not $diagnosticPass) {
    $evidence.status = 'BNETZA_TYPED_DEPLOYMENT_COMMITTED_PENDING_VALIDATION'
    $evidence.blockers += 'Independent position/slot diagnostic did not pass.'
    $evidence.baseline_fingerprint_match = $baselineUnchanged
    $evidence.report_path = $reportPath
    $diagnosticFailureExitCode = if ($diagnostic.ExitCode -ne 0) { $diagnostic.ExitCode } else { 1 }
    Write-BnetzaEvidence $evidence $reportPath $diagnosticFailureExitCode
    exit $diagnosticFailureExitCode
}

$evidence.status = 'BNETZA_TECHNICAL_SEPARATION_COMPLETE'
$evidence.baseline_fingerprint_match = $baselineUnchanged
$evidence.independent_validation = 'PASS'
$evidence.report_path = $reportPath
Write-BnetzaEvidence $evidence $reportPath 0
exit 0
