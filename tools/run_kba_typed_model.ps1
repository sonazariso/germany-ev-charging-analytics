[CmdletBinding()]
param(
    [string]$MigrationPath,
    [string]$ReportDirectory
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($MigrationPath)) {
    $MigrationPath = Join-Path $PSScriptRoot '..\sql\migrations\20261201_02_create_kba_typed_model.sql'
}
if ([string]::IsNullOrWhiteSpace($ReportDirectory)) {
    $ReportDirectory = Join-Path $PSScriptRoot '..\reports'
}

$approvedIdentity = 'ws2025\saeed'
$currentIdentity = [Security.Principal.WindowsIdentity]::GetCurrent().Name
$stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ')
$stdoutPath = Join-Path $ReportDirectory "kba-typed-migration-$stamp.stdout.txt"
$stderrPath = Join-Path $ReportDirectory "kba-typed-migration-$stamp.stderr.txt"
$reportPath = Join-Path $ReportDirectory "kba-typed-migration-$stamp.json"

New-Item -ItemType Directory -Force -Path $ReportDirectory | Out-Null

if ($currentIdentity -cne $approvedIdentity) {
    $blocked = [ordered]@{
        status = 'PENDING_APPROVED_LIVE_DEPLOYMENT'
        database_connection_attempted = $false
        writes_performed = $false
        approved_identity = $approvedIdentity
        actual_identity = $currentIdentity
        migration = (Resolve-Path -LiteralPath $MigrationPath).Path
        reason = 'The runner refuses SQL writes unless Windows identity is exactly ws2025\saeed.'
    }
    $blocked | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $reportPath -Encoding UTF8
    $blocked | ConvertTo-Json -Depth 6
    exit 3
}

$sqlcmd = (Get-Command sqlcmd -CommandType Application -ErrorAction Stop).Source
$migration = (Resolve-Path -LiteralPath $MigrationPath).Path

# Keep the established connection and safety flags. Do not add -W, -h, or a
# conflicting -y/-Y combination. stdout and stderr are intentionally separate.
$arguments = @(
    '-S', 'lpc:.\SQLEXPRESS',
    '-d', 'GermanyEVCharging',
    '-E',
    '-C',
    '-b',
    '-y', '0',
    '-Y', '0',
    '-i', $migration
)

$process = Start-Process `
    -FilePath $sqlcmd `
    -ArgumentList $arguments `
    -RedirectStandardOutput $stdoutPath `
    -RedirectStandardError $stderrPath `
    -NoNewWindow `
    -Wait `
    -PassThru

$stdoutText = if (Test-Path -LiteralPath $stdoutPath) { Get-Content -Raw -LiteralPath $stdoutPath } else { '' }
$commitConfirmed = $process.ExitCode -eq 0 -and $stdoutText -match '(?im)TransactionStatus\s+COMMITTED|\bCOMMITTED\b'
$status = if ($commitConfirmed) { 'COMMITTED' } else { 'FAILED_OR_ROLLED_BACK' }
$result = [ordered]@{
    status = $status
    database_connection_attempted = $true
    writes_attempted = $true
    commit_confirmed = $commitConfirmed
    writes_performed = $commitConfirmed
    approved_identity = $approvedIdentity
    actual_identity = $currentIdentity
    server = 'lpc:.\SQLEXPRESS'
    database = 'GermanyEVCharging'
    migration = $migration
    sqlcmd = $sqlcmd
    sqlcmd_arguments = $arguments
    process_exit_code = $process.ExitCode
    stdout_path = (Resolve-Path -LiteralPath $stdoutPath).Path
    stderr_path = (Resolve-Path -LiteralPath $stderrPath).Path
    report_path = $reportPath
}
$result | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $reportPath -Encoding UTF8
$result | ConvertTo-Json -Depth 8
exit $process.ExitCode
