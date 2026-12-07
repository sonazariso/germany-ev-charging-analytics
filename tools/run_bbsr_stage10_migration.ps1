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
$migrationFile = Join-Path $projectRoot 'sql\migrations\20261201_01_add_bbsr_canonical_raw_fks.sql'
$verificationFile = Join-Path $projectRoot 'sql\bbsr_validation\07_verify_bbsr_canonical_raw_fks.sql'
$stage05File = Join-Path $projectRoot 'sql\bbsr_validation\05_keys_cardinality.sql'
$stage06File = Join-Path $projectRoot 'sql\bbsr_validation\06_no_data_loss_double_counting.sql'
$timestamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ')
$reportRoot = Resolve-BbsrStage10ReportDirectory -ReportDirectory $ReportDirectory -ScriptRoot $scriptRoot
$jsonReport = Join-Path $reportRoot "bbsr-stage10-migration-$timestamp.json"
$textReport = Join-Path $reportRoot "bbsr-stage10-migration-$timestamp.txt"

$sqlcmdCommand = Get-Command sqlcmd -ErrorAction SilentlyContinue
if ($null -eq $sqlcmdCommand) {
    throw 'sqlcmd.exe is not available on PATH.'
}

$pythonCommand = Get-Command python -ErrorAction SilentlyContinue
$preferredPython = 'C:\Users\saeed\AppData\Local\Python\pythoncore-3.13-64\python.exe'
$pythonExecutable = if (Test-Path -LiteralPath $preferredPython) {
    $preferredPython
} elseif ($null -ne $pythonCommand) {
    $pythonCommand.Source
} else {
    $null
}
$identity = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
$expectedIdentity = 'ws2025\saeed'
$commonSqlcmdArguments = @(
    '-S', 'lpc:.\SQLEXPRESS',
    '-E',
    '-C',
    '-d', 'GermanyEVCharging',
    '-b',
    '-r', '1'
)

$steps = @()

function Write-Evidence {
    param(
        [Parameter(Mandatory = $true)][string]$Status,
        [Parameter(Mandatory = $true)][string]$FailureReason
    )

    $evidence = [ordered]@{
        report_type = 'bbsr_stage10_migration_runner'
        status = $Status
        failure_reason = $FailureReason
        execution_utc = (Get-Date).ToUniversalTime().ToString('o')
        project_root = $projectRoot
        database = 'GermanyEVCharging'
        server = 'ws2025\SQLEXPRESS'
        requested_transport = 'Shared Memory'
        sqlcmd_transport_argument = 'lpc:.\SQLEXPRESS'
        windows_identity = $identity
        approved_windows_identity = $expectedIdentity
        migration_file = $migrationFile
        verification_file = $verificationFile
        stage05_file = $stage05File
        stage06_file = $stage06File
        sql_exit_codes = @($steps | ForEach-Object {
            [ordered]@{ name = $_.name; exit_code = $_.exit_code }
        })
        steps = @($steps)
        database_write_scope = 'Only the three canonical RAW-coordinate foreign keys are authorized.'
        source_file_id = 5
        source_sha256 = '083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525'
    }

    $json = $evidence | ConvertTo-Json -Depth 20
    Set-Content -LiteralPath $jsonReport -Value $json -Encoding UTF8

    $text = @()
    $text += "BBSR Stage 10 migration runner"
    $text += "Status: $Status"
    $text += "Failure reason: $FailureReason"
    $text += "Execution UTC: $($evidence.execution_utc)"
    $text += "Windows identity: $identity"
    $text += "Approved identity: $expectedIdentity"
    $text += "Migration: $migrationFile"
    $text += "Verification: $verificationFile"
    foreach ($step in $steps) {
        $text += ''
        $text += "===== $($step.name) | exit_code=$($step.exit_code) ====="
        $text += $step.diagnostics
    }
    Set-Content -LiteralPath $textReport -Value ($text -join [Environment]::NewLine) -Encoding UTF8

    Write-Output "Evidence JSON: $jsonReport"
    Write-Output "Evidence text: $textReport"
}

if ($identity -ine $expectedIdentity) {
    Write-Evidence -Status 'BLOCKED' -FailureReason "Runner must execute as $expectedIdentity; current identity is $identity."
    exit 12
}

if (-not (Test-Path -LiteralPath $migrationFile)) {
    Write-Evidence -Status 'FAILED' -FailureReason "Migration file not found: $migrationFile"
    exit 13
}

if (-not (Test-Path -LiteralPath $verificationFile)) {
    Write-Evidence -Status 'FAILED' -FailureReason "Verification file not found: $verificationFile"
    exit 14
}

$migrationArgs = $commonSqlcmdArguments + @('-i', $migrationFile)
$migration = Invoke-NativeCapture -Name 'migration' -FilePath $sqlcmdCommand.Source -Arguments $migrationArgs
$steps += $migration

if ($migration.exit_code -ne 0) {
    # A failed deployment must still produce an independent FK inventory so a
    # caller can verify whether SQL Server rolled back the transaction.
    $rollbackVerificationArgs = $commonSqlcmdArguments + @('-h', '-1', '-y', '0', '-Y', '0', '-i', $verificationFile)
    $rollbackVerification = Invoke-NativeCapture -Name 'post_failure_readonly_fk_inventory' -FilePath $sqlcmdCommand.Source -Arguments $rollbackVerificationArgs
    $steps += $rollbackVerification
    Write-Evidence -Status 'FAILED_ROLLED_BACK_OR_REQUIRES_REVIEW' -FailureReason "Migration sqlcmd exit code was $($migration.exit_code)."
    exit $migration.exit_code
}

$verificationArgs = $commonSqlcmdArguments + @('-h', '-1', '-y', '0', '-Y', '0', '-i', $verificationFile)
$verification = Invoke-NativeCapture -Name 'post_commit_readonly_verification' -FilePath $sqlcmdCommand.Source -Arguments $verificationArgs
$steps += $verification
if ($verification.exit_code -ne 0) {
    Write-Evidence -Status 'PARTIAL_STATE_REQUIRES_REVIEW' -FailureReason "Post-commit read-only verification sqlcmd exit code was $($verification.exit_code)."
    exit $verification.exit_code
}

$stage05Args = $commonSqlcmdArguments + @('-i', $stage05File)
$stage05 = Invoke-NativeCapture -Name 'stage05_keys_cardinality' -FilePath $sqlcmdCommand.Source -Arguments $stage05Args
$steps += $stage05
if ($stage05.exit_code -ne 0) {
    Write-Evidence -Status 'PARTIAL_STATE_REQUIRES_REVIEW' -FailureReason "Stage 05 sqlcmd exit code was $($stage05.exit_code)."
    exit $stage05.exit_code
}

$stage06Args = $commonSqlcmdArguments + @('-i', $stage06File)
$stage06 = Invoke-NativeCapture -Name 'stage06_no_data_loss_double_counting' -FilePath $sqlcmdCommand.Source -Arguments $stage06Args
$steps += $stage06
if ($stage06.exit_code -ne 0) {
    Write-Evidence -Status 'PARTIAL_STATE_REQUIRES_REVIEW' -FailureReason "Stage 06 sqlcmd exit code was $($stage06.exit_code)."
    exit $stage06.exit_code
}

if ($null -eq $pythonExecutable) {
    Write-Evidence -Status 'FAILED' -FailureReason 'python.exe is not available for the applicable automated test suite.'
    exit 15
}

$testArgs = @('-m', 'unittest', 'discover', '-s', 'tests', '-p', 'test_*.py')
$tests = Invoke-NativeCapture -Name 'python_unittest_suite' -FilePath $pythonExecutable -Arguments $testArgs
$steps += $tests
if ($tests.exit_code -ne 0) {
    Write-Evidence -Status 'FAILED' -FailureReason "Python test suite exit code was $($tests.exit_code)."
    exit $tests.exit_code
}

Write-Evidence -Status 'BBSR_TECHNICAL_SEPARATION_COMPLETE' -FailureReason ''
exit 0
