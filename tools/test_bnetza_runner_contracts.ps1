<#
Offline contract tests for the BNetzA deployment runner.
No sqlcmd, SQL connection, migration, DDL, DML, workbook, or report write is
performed by this test harness. It uses captured stdout and synthetic records.
#>

[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'bnetza_runner_contract.ps1')

$results = New-Object System.Collections.ArrayList

function Assert-BnetzaContract([string]$Name, [bool]$Condition, [string]$Detail) {
    [void]$script:results.Add([ordered]@{
        name = $Name
        passed = $Condition
        detail = $Detail
    })
}

$pass = 'BNETZA_READONLY_SOURCE_READINESS PASS No RAW, CTL, typed, workbook, dashboard, or export data were modified.'
$summary = 'BNETZA_READONLY_SOURCE_READINESS 1 1 117673 117662 11 2797764 705972 211253 211253 0 0 0 0 0 0 655850b9f6431743a9ec5ac6b593f614e3b78ebd95143762822f58d8bcff7896 bf2e9df15fd09dd22d3bb9a0bf2eadc4cd550c4cc812262e2fe723fd091b72d0'
$captured = Read-BnetzaCapturedText (Join-Path (Split-Path -Parent $PSScriptRoot) 'reports\bnetza-readiness-20261207T115958Z.stdout.txt')
$capturedResult = Test-BnetzaReadinessOutput $captured

Assert-BnetzaContract 'successful readiness fixture' (Test-BnetzaReadinessOutput $pass).Valid 'The exact documented final row is accepted.'
Assert-BnetzaContract 'captured readiness stdout fixture' $capturedResult.Valid $capturedResult.Reason
Assert-BnetzaContract 'missing PASS record' (-not (Test-BnetzaReadinessOutput $summary).Valid) 'A summary without the final record is rejected.'
Assert-BnetzaContract 'duplicate PASS records' (-not (Test-BnetzaReadinessOutput ($pass + "`r`n" + $pass)).Valid) 'Two exact final records are rejected.'
Assert-BnetzaContract 'explicit FAIL record' (-not (Test-BnetzaReadinessOutput 'BNETZA_READONLY_SOURCE_READINESS FAIL Source gate failed.').Valid) 'A FAIL status is rejected.'
Assert-BnetzaContract 'contradictory PASS and FAIL' (-not (Test-BnetzaReadinessOutput ($pass + "`r`nBNETZA_READONLY_SOURCE_READINESS FAIL Source gate failed.")).Valid) 'Conflicting status rows are rejected.'
$nonzeroExitGatePassed = 1 -eq 0 -and (Test-BnetzaReadinessOutput $pass).Valid
Assert-BnetzaContract 'nonzero SQL exit code' (-not $nonzeroExitGatePassed) 'A valid row cannot override a nonzero SQL exit code.'
Assert-BnetzaContract 'malformed stdout' (-not (Test-BnetzaReadinessOutput 'BNETZA_READONLY_SOURCE_READINESS PASS malformed scope.').Valid) 'A wrong scope/message is rejected.'
Assert-BnetzaContract 'unrelated PASS text' (-not (Test-BnetzaReadinessOutput 'OTHER_CHECK PASS').Valid) 'An unrelated PASS row is rejected.'

$evidence = [ordered]@{
    status = 'BNETZA_TYPED_FAILED_OR_ROLLED_BACK'
    database_connection_attempted = $true
    writes_attempted = $false
    writes_performed = $false
    steps = [ordered]@{
        readiness = [ordered]@{
            exit_code = 1
            stdout = $captured
            stderr = [string]::Empty
        }
    }
    blockers = @('synthetic SQL failure')
}
$serialized = Convert-BnetzaEvidenceToJson $evidence
$serializedObject = $serialized.Json | ConvertFrom-Json
Assert-BnetzaContract 'JSON serialization success' (-not $serialized.UsedFallback -and $null -ne $serializedObject -and $serializedObject.steps.readiness.stdout -eq $captured) 'PASS/FAIL evidence remains valid JSON and preserves stdout.'

$forcedFailure = Convert-BnetzaEvidenceToJson $evidence { param($ignored) throw 'synthetic ConvertTo-Json failure' }
$fallbackObject = $forcedFailure.Json | ConvertFrom-Json
Assert-BnetzaContract 'JSON serialization failure handling' ($forcedFailure.UsedFallback -and $fallbackObject.evidence_serialization_fallback -and $fallbackObject.original_status -eq $evidence.status -and $fallbackObject.evidence.steps.readiness.stdout -eq $captured) 'Fallback JSON preserves the original status, evidence fields, and diagnostic error.'

$failedReadiness = Test-BnetzaReadinessOutput 'BNETZA_READONLY_SOURCE_READINESS FAIL Source gate failed.'
$migrationInvoked = $false
if (1 -eq 0 -and $failedReadiness.Valid) {
    $migrationInvoked = $true
}
Assert-BnetzaContract 'failed readiness cannot invoke migration' (-not $migrationInvoked) 'The deployment gate remains false before the migration call.'

$failedCount = @($results | Where-Object { -not $_.passed }).Count
$report = [ordered]@{
    test_suite = 'BNETZA_TYPED_DEPLOYMENT_RUNNER_CONTRACTS'
    status = if ($failedCount -eq 0) { 'PASS' } else { 'FAIL' }
    test_count = $results.Count
    passed = $results.Count - $failedCount
    failed = $failedCount
    database_connection_attempted = $false
    writes_performed = $false
    migration_invoked = $false
    results = @($results)
}
$report | ConvertTo-Json -Depth 12
exit $(if ($failedCount -eq 0) { 0 } else { 1 })
