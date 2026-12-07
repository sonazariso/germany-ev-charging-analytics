Set-StrictMode -Version Latest

function Read-BnetzaCapturedText([string]$PathValue) {
    if (-not (Test-Path -LiteralPath $PathValue -PathType Leaf)) {
        return [string]::Empty
    }
    # File.ReadAllText returns a plain System.String. This avoids the
    # Windows PowerShell 5.1 ConvertTo-Json failure seen with the PSObject
    # wrapper returned by Get-Content -Raw for captured sqlcmd output.
    return [string][System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $PathValue).Path)
}

function New-BnetzaContractResult([bool]$Valid, [string]$Reason, [int]$PassRecordCount, [int]$SummaryRecordCount, [int]$StatusRecordCount) {
    return [pscustomobject]@{
        Valid = $Valid
        Reason = $Reason
        PassRecordCount = $PassRecordCount
        SummaryRecordCount = $SummaryRecordCount
        StatusRecordCount = $StatusRecordCount
    }
}

function Test-BnetzaReadinessOutput([AllowEmptyString()][string]$Text) {
    $passPattern = '^\s*BNETZA_READONLY_SOURCE_READINESS\s+PASS\s+No RAW, CTL, typed, workbook, dashboard, or export data were modified\.\s*$'
    $summaryPattern = '^\s*BNETZA_READONLY_SOURCE_READINESS(?:\s+[0-9]+){15}\s+[0-9A-Fa-f]{64}\s+[0-9A-Fa-f]{64}\s*$'
    $lines = @($Text -split "`r?`n" | Where-Object { $_ -match '\S' })
    $passLines = @($lines | Where-Object { $_ -match $passPattern })
    $summaryLines = @($lines | Where-Object { $_ -match $summaryPattern })
    $statusLines = @($lines | Where-Object {
        $_ -match '^\s*BNETZA_READONLY_SOURCE_READINESS\s+[A-Za-z][A-Za-z0-9_]*\b'
    })

    if ($passLines.Count -eq 0) {
        return New-BnetzaContractResult $false 'Missing exact BNETZA_READONLY_SOURCE_READINESS PASS record.' $passLines.Count $summaryLines.Count $statusLines.Count
    }
    if ($passLines.Count -ne 1) {
        return New-BnetzaContractResult $false 'Readiness output contains duplicate exact PASS records.' $passLines.Count $summaryLines.Count $statusLines.Count
    }
    if ($summaryLines.Count -gt 1) {
        return New-BnetzaContractResult $false 'Readiness output contains duplicate summary records.' $passLines.Count $summaryLines.Count $statusLines.Count
    }

    foreach ($line in $statusLines) {
        if ($line -notmatch $passPattern) {
            return New-BnetzaContractResult $false 'Readiness output contains an explicit, conflicting, or malformed status record.' $passLines.Count $summaryLines.Count $statusLines.Count
        }
    }

    $lastReadinessLine = @($lines | Where-Object { $_ -match '^\s*BNETZA_READONLY_SOURCE_READINESS\b' } | Select-Object -Last 1)
    if ($lastReadinessLine.Count -ne 1 -or $lastReadinessLine[0] -notmatch $passPattern) {
        return New-BnetzaContractResult $false 'The exact readiness PASS record is not the final readiness record.' $passLines.Count $summaryLines.Count $statusLines.Count
    }

    return New-BnetzaContractResult $true 'Exact readiness PASS record accepted.' $passLines.Count $summaryLines.Count $statusLines.Count
}

function Test-BnetzaFinalNumericPassOutput([AllowEmptyString()][string]$Text, [string]$CheckId, [int]$NumericFieldCount) {
    $escapedCheckId = [regex]::Escape($CheckId)
    $passPattern = '^\s*' + $escapedCheckId + '(?:\s+[0-9]+){' + $NumericFieldCount + '}\s+PASS\s*$'
    $checkPattern = '^\s*' + $escapedCheckId + '\b'
    $lines = @($Text -split "`r?`n" | Where-Object { $_ -match '\S' })
    $passLines = @($lines | Where-Object { $_ -match $passPattern })
    $checkLines = @($lines | Where-Object { $_ -match $checkPattern })
    if ($passLines.Count -ne 1) {
        return $false
    }
    if ($checkLines.Count -ne 1 -or $checkLines[0] -notmatch $passPattern) {
        return $false
    }
    return $true
}

function Test-BnetzaDeploymentCommitOutput([AllowEmptyString()][string]$Text) {
    $pattern = '^\s*BNETZA_TYPED_DEPLOYMENT\s+COMMITTED_PENDING_INDEPENDENT_VALIDATION\s+dbo\.BnetzaEquipmentObservation\s+dbo\.BnetzaPointSlotOccurrence\s+dbo\.vBnetzaPopulatedPointSlot\s+No RAW, CTL, BBSR, KBA, workbook, dashboard, or export object was modified\.\s*$'
    $lines = @($Text -split "`r?`n" | Where-Object { $_ -match '\S' })
    return @($lines | Where-Object { $_ -match $pattern }).Count -eq 1
}

function Test-BnetzaRollbackAbsentOutput([AllowEmptyString()][string]$Text) {
    $pattern = '^\s*BNETZA_ROLLBACK_STATE\s+0\s+0\s+PASS_TARGETS_ABSENT\s*$'
    $lines = @($Text -split "`r?`n" | Where-Object { $_ -match '\S' })
    return @($lines | Where-Object { $_ -match $pattern }).Count -eq 1
}

function Convert-BnetzaEvidenceValue([AllowNull()][object]$Value) {
    if ($null -eq $Value) {
        return $null
    }
    try {
        if ($Value -is [string]) {
            return [string]$Value
        }
        if ($Value -is [System.Collections.IDictionary]) {
            $dictionary = [ordered]@{}
            foreach ($key in $Value.Keys) {
                $dictionary[[string]$key] = Convert-BnetzaEvidenceValue $Value[$key]
            }
            return $dictionary
        }
        if ($Value -is [System.Collections.IEnumerable] -and -not ($Value -is [string])) {
            $items = New-Object System.Collections.ArrayList
            foreach ($item in $Value) {
                [void]$items.Add((Convert-BnetzaEvidenceValue $item))
            }
            return ,@($items.ToArray())
        }
        if ($Value -is [System.ValueType]) {
            return $Value
        }
        $properties = @($Value.PSObject.Properties | Where-Object { $_.MemberType -in @('NoteProperty', 'Property') })
        if ($properties.Count -gt 0) {
            $object = [ordered]@{}
            foreach ($property in $properties) {
                $object[[string]$property.Name] = Convert-BnetzaEvidenceValue $property.Value
            }
            return $object
        }
        return [string]$Value
    }
    catch {
        $fallbackValueText = '<unavailable>'
        try { $fallbackValueText = [string]$Value } catch { }
        return [ordered]@{
            value_type = [string]$Value.GetType().FullName
            conversion_error = [string]$_.Exception.ToString()
            value_text = $fallbackValueText
        }
    }
}

function Convert-BnetzaEvidenceToJson([object]$Evidence, [scriptblock]$Serializer = $null) {
    if ($null -eq $Serializer) {
        $Serializer = {
            param($InputObject)
            ConvertTo-Json -InputObject $InputObject -Depth 30 -ErrorAction Stop
        }
    }

    try {
        $json = [string](& $Serializer $Evidence)
        if ([string]::IsNullOrWhiteSpace($json)) {
            throw 'ConvertTo-Json returned empty output.'
        }
        return [pscustomobject]@{
            Json = $json
            UsedFallback = $false
            SerializationError = $null
        }
    }
    catch {
        $primaryError = [string]$_.Exception.ToString()
        try {
            $safeEvidence = Convert-BnetzaEvidenceValue $Evidence
        }
        catch {
            $safeEvidence = [ordered]@{
                conversion_failed = $true
                conversion_error = [string]$_.Exception.ToString()
                original_evidence_type = [string]$Evidence.GetType().FullName
            }
        }
        $originalStatus = 'UNKNOWN'
        try { $originalStatus = [string]$Evidence['status'] } catch { }
        $fallback = [ordered]@{
            status = 'BNETZA_EVIDENCE_SERIALIZATION_FAILED'
            original_status = $originalStatus
            evidence_serialization_fallback = $true
            evidence_serialization_error = $primaryError
            evidence = $safeEvidence
        }
        try {
            $fallbackJson = [string](ConvertTo-Json -InputObject $fallback -Depth 30 -ErrorAction Stop)
            return [pscustomobject]@{
                Json = $fallbackJson
                UsedFallback = $true
                SerializationError = $primaryError
            }
        }
        catch {
            # Keep the original failure visible even if a pathological value
            # also defeats fallback serialization. This literal is valid JSON.
            $literal = '{"status":"BNETZA_EVIDENCE_SERIALIZATION_FAILED","evidence_serialization_fallback":true,"evidence_serialization_error":"Fallback JSON serialization failed."}'
            return [pscustomobject]@{
                Json = $literal
                UsedFallback = $true
                SerializationError = $primaryError + ' | fallback: ' + [string]$_.Exception.ToString()
            }
        }
    }
}

function Write-BnetzaEvidence([System.Collections.IDictionary]$Evidence, [string]$ReportPath, [int]$OriginalExitCode) {
    $Evidence['original_exit_code'] = $OriginalExitCode
    try {
        $serialization = Convert-BnetzaEvidenceToJson $Evidence
    }
    catch {
        $serialization = [pscustomobject]@{
            Json = '{"status":"BNETZA_EVIDENCE_SERIALIZATION_FAILED","evidence_serialization_fallback":true,"evidence_serialization_error":"Evidence serializer failed before fallback."}'
            UsedFallback = $true
            SerializationError = [string]$_.Exception.ToString()
        }
    }
    try {
        [System.IO.File]::WriteAllText($ReportPath, $serialization.Json, (New-Object System.Text.UTF8Encoding($true)))
    }
    catch {
        # Reporting must not replace the original SQL/readiness exit code.
        [Console]::Error.WriteLine('BNETZA evidence report write failed: ' + [string]$_.Exception.ToString())
        [Console]::Error.WriteLine('Original BNetzA operation exit code: ' + $OriginalExitCode.ToString())
    }
    return [string]$serialization.Json
}
