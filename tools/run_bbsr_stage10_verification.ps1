[CmdletBinding()]
param(
    [string]$ReportDirectory
)

$ErrorActionPreference = 'Stop'

$scriptRoot = if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
    (Resolve-Path -LiteralPath $PSScriptRoot).Path
} else {
    $invocationDirectory = Split-Path -Parent $MyInvocation.MyCommand.Definition
    (Resolve-Path -LiteralPath $invocationDirectory).Path
}
$supportFile = Join-Path $scriptRoot 'bbsr_stage10_runner_support.ps1'
if (-not (Test-Path -LiteralPath $supportFile)) {
    throw "Stage 10 runner support file not found: $supportFile"
}
. $supportFile

$projectRoot = (Resolve-Path (Join-Path $scriptRoot '..')).Path
$verificationFile = Join-Path $projectRoot 'sql\bbsr_validation\07_verify_bbsr_canonical_raw_fks.sql'
$reportRoot = Resolve-BbsrStage10ReportDirectory -ReportDirectory $ReportDirectory -ScriptRoot $scriptRoot
$timestamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ')
$jsonReport = Join-Path $reportRoot "bbsr-stage10-verification-$timestamp.json"
$textReport = Join-Path $reportRoot "bbsr-stage10-verification-$timestamp.txt"

$sqlcmdCommand = Get-Command sqlcmd -ErrorAction SilentlyContinue
$identity = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
$expectedIdentity = 'ws2025\saeed'
$steps = @()
$verificationPayload = $null
$status = 'FAILED'
$failureReason = ''

function Write-VerificationEvidence {
    $evidence = [ordered]@{
        report_type = 'bbsr_stage10_readonly_verification_runner'
        status = $status
        failure_reason = $failureReason
        execution_utc = (Get-Date).ToUniversalTime().ToString('o')
        project_root = $projectRoot
        database = 'GermanyEVCharging'
        server = 'ws2025\SQLEXPRESS'
        requested_transport = 'Shared Memory'
        sqlcmd_transport_argument = 'lpc:.\SQLEXPRESS'
        windows_identity = $identity
        approved_windows_identity = $expectedIdentity
        verification_file = $verificationFile
        sql_exit_codes = @($steps | ForEach-Object {
            [ordered]@{ name = $_.name; exit_code = $_.exit_code }
        })
        steps = @($steps)
        verification_report = $verificationPayload
        read_only = $true
        database_modified = $false
        migration_executed = $false
        source_file_id = 5
        source_sha256 = '083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525'
    }

    $json = $evidence | ConvertTo-Json -Depth 30
    Set-Content -LiteralPath $jsonReport -Value $json -Encoding UTF8

    $text = @(
        'BBSR Stage 10 read-only verification runner'
        "Status: $status"
        "Failure reason: $failureReason"
        "Execution UTC: $($evidence.execution_utc)"
        "Windows identity: $identity"
        "Approved identity: $expectedIdentity"
        "Verification: $verificationFile"
    )
    foreach ($step in $steps) {
        $text += ''
        $text += "===== $($step.name) | exit_code=$($step.exit_code) ====="
        $text += $step.diagnostics
    }
    if ($null -ne $verificationPayload) {
        $text += ''
        $text += "Verification payload status: $($verificationPayload.Status)"
        $text += "RAW rows: $($verificationPayload.RawRows); RAW Data rows: $($verificationPayload.RawDataRows)"
        $text += "Typed counts: $($verificationPayload.TypedCounts | ConvertTo-Json -Compress)"
        $text += "Orphan audit: $($verificationPayload.OrphanAudit | ConvertTo-Json -Compress)"
        $text += "Duplicate audit: $($verificationPayload.DuplicateAudit | ConvertTo-Json -Compress)"
        $text += "Canonical FK mappings: $($verificationPayload.CanonicalForeignKeyMappings | ConvertTo-Json -Compress)"
    }
    Set-Content -LiteralPath $textReport -Value ($text -join [Environment]::NewLine) -Encoding UTF8

    Write-Output "Evidence JSON: $jsonReport"
    Write-Output "Evidence text: $textReport"
}

if ($identity -ine $expectedIdentity) {
    $status = 'BLOCKED'
    $failureReason = "Verification must execute as $expectedIdentity; current identity is $identity."
    Write-VerificationEvidence
    exit 12
}

if ($null -eq $sqlcmdCommand) {
    $status = 'FAILED'
    $failureReason = 'sqlcmd.exe is not available on PATH.'
    Write-VerificationEvidence
    exit 13
}

if (-not (Test-Path -LiteralPath $verificationFile)) {
    $status = 'FAILED'
    $failureReason = "Verification file not found: $verificationFile"
    Write-VerificationEvidence
    exit 14
}

$verificationArgs = @(
    '-S', 'lpc:.\SQLEXPRESS',
    '-E',
    '-C',
    '-d', 'GermanyEVCharging',
    '-b',
    '-r', '1',
    '-y', '0',
    '-Y', '0',
    '-i', $verificationFile
)
$verification = Invoke-NativeCapture -Name 'post_deployment_readonly_verification' -FilePath $sqlcmdCommand.Source -Arguments $verificationArgs
$steps += $verification

if (-not [string]::IsNullOrWhiteSpace($verification.stdout)) {
    try {
        # -h is intentionally omitted because sqlcmd rejects -h together with
        # -y 0/-Y 0. Without -h, sqlcmd prefixes the result with a column
        # heading and separator; parse the first complete JSON object in the
        # remaining output.
        $jsonStart = $verification.stdout.IndexOf('{')
        $jsonEnd = $verification.stdout.LastIndexOf('}')
        if ($jsonStart -lt 0 -or $jsonEnd -lt $jsonStart) {
            throw 'Verification output did not contain a JSON object.'
        }
        $verificationPayload = $verification.stdout.Substring($jsonStart, $jsonEnd - $jsonStart + 1) | ConvertFrom-Json
    }
    catch {
        $failureReason = "Verification returned non-JSON stdout: $($_.Exception.Message)"
    }
}

if ($verification.exit_code -ne 0) {
    if ([string]::IsNullOrWhiteSpace($failureReason)) {
        $failureReason = "Read-only verification sqlcmd exit code was $($verification.exit_code)."
    }
} elseif ($null -eq $verificationPayload) {
    $failureReason = 'Read-only verification produced no JSON payload.'
} elseif ($verificationPayload.Status -ne 'PASS' -or -not [bool]$verificationPayload.ReadOnlyChecksPassed) {
    $failureReason = 'Read-only verification payload did not report PASS.'
} else {
    $status = 'BBSR_TECHNICAL_SEPARATION_COMPLETE'
}

if ($status -ne 'BBSR_TECHNICAL_SEPARATION_COMPLETE' -and [string]::IsNullOrWhiteSpace($failureReason)) {
    $failureReason = 'Read-only verification failed closed.'
}
Write-VerificationEvidence
if ($status -eq 'BBSR_TECHNICAL_SEPARATION_COMPLETE') { exit 0 }
exit 15
