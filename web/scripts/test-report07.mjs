import assert from 'node:assert/strict'
import { readFile } from 'node:fs/promises'
import { resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

const scriptDir = resolve(fileURLToPath(new URL('.', import.meta.url)))
const repoRoot = resolve(scriptDir, '..', '..')
const dashboardPath = resolve(repoRoot, 'web', 'public', 'data', 'dashboard.json')
const exportPath = resolve(repoRoot, 'data', 'exports', 'dashboard', 'operator_charging_2026_09_30.csv')

const expectedStates = new Set([
  'Baden-Württemberg', 'Bayern', 'Berlin', 'Brandenburg', 'Bremen', 'Hamburg',
  'Hessen', 'Mecklenburg-Vorpommern', 'Niedersachsen', 'Nordrhein-Westfalen',
  'Rheinland-Pfalz', 'Saarland', 'Sachsen', 'Sachsen-Anhalt',
  'Schleswig-Holstein', 'Thüringen',
])
const publicOrganizationMarker = /(?:\b(?:gmbh|ag|kg|ug|e\.?\s*v\.?|se|ohg|e\.?\s*g\.?|aktiengesellschaft|gesellschaft\s+mit\s+beschränkter\s+haftung|gmbh\s*&\s*co\.?\s*(?:kg|ohg))\b|\b(?:stadtwerke?|gemeindewerke?|gemeinde(?:verwaltung)?|stadtverwaltung|landratsamt|landkreis|kreisfreie\s+stadt|zweckverband|verbandsgemeinde|samtgemeinde|kirchengemeinde|universitätsstadt|universitaet|sparkasse|volksbank|amt|markt)\b)/i
const privateOrUncertainMarker = /(?:,|\bc\s*\/\s*o\b|\binh(?:aber(?:in)?)?\b|\beinzel(?:unternehmen|unternehmer(?:in)?|firma|person)\b|\bfreiberuf(?:ler|lich)\b|\bpersonenges(?:ellschaft)?\b|\be\.?\s*k(?:fr)?\.?|\b(?:herr|frau|prof|dr)\.?(?=\s|$)|\bgeschw\.?\b|&\s*(?:sohn|söhne)\b|\b(?:gbr|famil(?:ie|ien)\w*|eheleute|erben|personen(?:gemeinschaft)?|privat\w*)\b)/i
const withheldLabel = 'Withheld individual operators'
const withheldStatus = 'WITHHELD_INDIVIDUAL_LABELS'
const publishedStatus = 'PUBLISHED_LABEL'
const allowedFields = new Set([
  'operatorLabel', 'operatorPrivacyStatus', 'bnetzaReferenceDate', 'stateName',
  'equipmentCount', 'chargingPointCount', 'normalChargingPointCount', 'fastChargingPointCount',
])
const forbiddenIdentifierPattern = /(?:operator[_ ]name|equipment[_ ]id|evse|public[_ ]key|latitude|longitude|address|display[_ ]name|excel[_ ]row|source[_ ]id)/i
const forbiddenIdentifierFieldPattern = /"(?:operator[_ ]name|equipment[_ ]id|evse|public[_ ]key|latitude|longitude|address|display[_ ]name|excel[_ ]row|source[_ ]id)"\s*:/i

function sum(rows, field) {
  return rows.reduce((total, row) => total + row[field], 0)
}

function aggregate(rows, field) {
  const grouped = new Map()
  for (const row of rows) grouped.set(row.operatorLabel, (grouped.get(row.operatorLabel) ?? 0) + row[field])
  return [...grouped.entries()]
}

function parseCsv(content) {
  const lines = content.trimEnd().split('\n')
  const headers = lines.shift().split(',')
  return { headers, rows: lines.map((line) => {
    const values = line.split(',')
    return Object.fromEntries(headers.map((header, index) => [header, values[index] ?? '']))
  }) }
}

const dashboardText = await readFile(dashboardPath, 'utf8')
const dashboard = JSON.parse(dashboardText)
const rows = dashboard.operators
assert.ok(Array.isArray(rows), 'Report 07 operator rows are present in dashboard JSON')
assert.equal(rows.length, 7139, 'Report 07 export row count')
assert.equal(dashboard.meta.validation.operatorExportRows, 7139, 'Report 07 validation row count')
assert.equal(dashboard.meta.validation.operatorBuckets, 5756, 'Report 07 operator bucket count')
assert.equal(dashboard.meta.validation.withheldOperatorEquipmentCount, 12867, 'Withheld equipment count')
assert.equal(dashboard.meta.validation.withheldOperatorChargingPointCount, 19936, 'Withheld charging-point count')

const keys = new Set()
const stateTotals = new Map()
for (const row of rows) {
  assert.deepEqual(Object.keys(row).sort(), [...allowedFields].sort(), 'Operator row has only approved aggregate fields')
  assert.equal(row.bnetzaReferenceDate, '2026-09-30', 'Operator row snapshot date')
  assert.ok(expectedStates.has(row.stateName), `Operator state is one of 16 federal states: ${row.stateName}`)
  assert.ok([publishedStatus, withheldStatus].includes(row.operatorPrivacyStatus), 'Operator privacy status is explicit')
  assert.ok(row.operatorLabel && !forbiddenIdentifierPattern.test(row.operatorLabel), 'Operator label contains no identifier field')
  assert.ok(row.equipmentCount >= 0 && row.chargingPointCount >= 0, 'Operator aggregate counts are non-negative')
  assert.equal(row.normalChargingPointCount + row.fastChargingPointCount, row.chargingPointCount, 'Operator normal/fast points reconcile')
  const key = `${row.operatorLabel}|${row.operatorPrivacyStatus}|${row.bnetzaReferenceDate}|${row.stateName}`
  assert.ok(!keys.has(key), `Operator grain is unique: ${key}`)
  keys.add(key)
  if (row.operatorPrivacyStatus === withheldStatus) assert.equal(row.operatorLabel, withheldLabel, 'Withheld rows use fixed privacy bucket')
  if (row.operatorPrivacyStatus === publishedStatus) {
    assert.match(row.operatorLabel, publicOrganizationMarker, 'Published label carries an organization/legal-form marker')
    assert.doesNotMatch(row.operatorLabel, privateOrUncertainMarker, 'Published label carries no personal/uncertain partnership cue')
  }
  const current = stateTotals.get(row.stateName) ?? { equipmentCount: 0, chargingPointCount: 0, normalChargingPointCount: 0, fastChargingPointCount: 0 }
  current.equipmentCount += row.equipmentCount
  current.chargingPointCount += row.chargingPointCount
  current.normalChargingPointCount += row.normalChargingPointCount
  current.fastChargingPointCount += row.fastChargingPointCount
  stateTotals.set(row.stateName, current)
}
assert.equal(new Set(rows.map((row) => row.operatorLabel)).size, 5756, 'Operator labels are bucketed without duplicate bucket names')
assert.equal(new Set(rows.filter((row) => row.operatorPrivacyStatus === withheldStatus).map((row) => row.stateName)).size, 16, 'Withheld bucket covers only the 16 state aggregates')
assert.equal(sum(rows, 'equipmentCount'), 117662, 'Operator equipment total reconciles')
assert.equal(sum(rows, 'chargingPointCount'), 211253, 'Operator charging-point total reconciles')
assert.equal(sum(rows, 'normalChargingPointCount'), 156155, 'Operator normal-point total reconciles')
assert.equal(sum(rows, 'fastChargingPointCount'), 55098, 'Operator fast-point total reconciles')
assert.equal(sum(rows.filter((row) => row.operatorPrivacyStatus === withheldStatus), 'equipmentCount'), 12867, 'Withheld equipment aggregates reconcile')
assert.equal(sum(rows.filter((row) => row.operatorPrivacyStatus === withheldStatus), 'chargingPointCount'), 19936, 'Withheld point aggregates reconcile')

for (const state of dashboard.stateCharging) {
  assert.deepEqual(stateTotals.get(state.stateName), {
    equipmentCount: state.equipmentCount,
    chargingPointCount: state.chargingPointCount,
    normalChargingPointCount: state.normalChargingPointCount,
    fastChargingPointCount: state.fastChargingPointCount,
  }, `Report 07 state reconciliation for ${state.stateName}`)
}

const publishedRows = rows.filter((row) => row.operatorPrivacyStatus === publishedStatus)
const topTenEquipment = aggregate(publishedRows, 'equipmentCount').sort((left, right) => right[1] - left[1] || left[0].localeCompare(right[0])).slice(0, 10)
const topTenPoints = aggregate(publishedRows, 'chargingPointCount').sort((left, right) => right[1] - left[1] || left[0].localeCompare(right[0])).slice(0, 10)
assert.equal(topTenEquipment.reduce((total, [, count]) => total + count, 0), 23251, 'Top 10 named-operator equipment count')
assert.equal(topTenPoints.reduce((total, [, count]) => total + count, 0), 38880, 'Top 10 named-operator charging-point count')
assert.ok(topTenEquipment.reduce((total, [, count]) => total + count, 0) / 117662 < 1, 'Top 10 equipment concentration is a register share')
assert.ok(topTenPoints.reduce((total, [, count]) => total + count, 0) / 211253 < 1, 'Top 10 point concentration is a register share')

const csv = parseCsv(await readFile(exportPath, 'utf8'))
assert.deepEqual(csv.headers, [
  'operator_label', 'operator_privacy_status', 'bnetza_reference_date', 'state_name',
  'equipment_count', 'charging_point_count', 'normal_charging_point_count', 'fast_charging_point_count',
], 'Public CSV has only approved fields')
assert.equal(csv.rows.length, 7139, 'Public CSV row count')
assert.ok(!forbiddenIdentifierFieldPattern.test(dashboardText), 'Dashboard JSON contains no operator row identifier field names')
assert.ok(!forbiddenIdentifierFieldPattern.test(await readFile(exportPath, 'utf8')), 'Public CSV contains no operator row identifier field names')
assert.ok(!dashboardText.includes('operator_name'), 'Raw operator column name is absent from public JSON')
assert.ok(!dashboardText.includes('operatorName'), 'Raw operator property name is absent from public JSON')

console.log('Report 07 checks passed: privacy-safe operator grain, 117,662 equipment, 211,253 charging points, 16-state reconciliation, and register-only concentration.')
