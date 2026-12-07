import { createHash } from 'node:crypto'
import { readFile, writeFile, mkdir } from 'node:fs/promises'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

const scriptDir = dirname(fileURLToPath(import.meta.url))
const webRoot = resolve(scriptDir, '..')
const repoRoot = resolve(webRoot, '..')
const exportRoot = join(repoRoot, 'data', 'exports', 'dashboard')
const preparationRoot = join(exportRoot, 'preparation')
const manifestPath = join(exportRoot, 'export_manifest.json')
const geoJsonPath = join(webRoot, 'public', 'data', 'germany-states.geo.json')

const expectedStates = [
  'Baden-Württemberg',
  'Bayern',
  'Berlin',
  'Brandenburg',
  'Bremen',
  'Hamburg',
  'Hessen',
  'Mecklenburg-Vorpommern',
  'Niedersachsen',
  'Nordrhein-Westfalen',
  'Rheinland-Pfalz',
  'Saarland',
  'Sachsen',
  'Sachsen-Anhalt',
  'Schleswig-Holstein',
  'Thüringen',
]

const adoptionDates = ['2026-01-01', '2026-04-01', '2026-07-01']
const previousAdoptionDate = new Map([
  ['2026-01-01', null],
  ['2026-04-01', '2026-01-01'],
  ['2026-07-01', '2026-04-01'],
])
const expectedStateTotals = {
  '2026-01-01': { passengerCarStock: 49436020, bevStock: 2031870, phevStock: 1121516 },
  '2026-04-01': { passengerCarStock: 49494647, bevStock: 2167111, phevStock: 1165933 },
  '2026-07-01': { passengerCarStock: 49644855, bevStock: 2362218, phevStock: 1225241 },
}
const expectedNationalTotals = {
  '2026-01-01': { passengerCarStock: 49486487, bevStock: 2034260, phevStock: 1122958 },
  '2026-04-01': { passengerCarStock: 49546014, bevStock: 2169717, phevStock: 1167434 },
  '2026-07-01': { passengerCarStock: 49696710, bevStock: 2365047, phevStock: 1226863 },
}

const publicOperatorMarker = /(?:\b(?:gmbh|ag|kg|ug|e\.?\s*v\.?|se|ohg|e\.?\s*g\.?|aktiengesellschaft|gesellschaft\s+mit\s+beschränkter\s+haftung|gmbh\s*&\s*co\.?\s*(?:kg|ohg))\b|\b(?:stadtwerke?|gemeindewerke?|gemeinde(?:verwaltung)?|stadtverwaltung|landratsamt|landkreis|kreisfreie\s+stadt|zweckverband|verbandsgemeinde|samtgemeinde|kirchengemeinde|universitätsstadt|universitaet|sparkasse|volksbank|amt|markt)\b)/i
const privateOrUncertainOperatorMarker = /(?:,|\bc\s*\/\s*o\b|\binh(?:aber(?:in)?)?\b|\beinzel(?:unternehmen|unternehmer(?:in)?|firma|person)\b|\bfreiberuf(?:ler|lich)\b|\bpersonenges(?:ellschaft)?\b|\be\.?\s*k(?:fr)?\.?|\b(?:herr|frau|prof|dr)\.?(?=\s|$)|\bgeschw\.?\b|&\s*(?:sohn|söhne)\b|\b(?:gbr|famil(?:ie|ien)\w*|eheleute|erben|personen(?:gemeinschaft)?|privat\w*)\b)/i
const withheldOperatorLabel = 'Withheld individual operators'
const withheldOperatorStatus = 'WITHHELD_INDIVIDUAL_LABELS'
const publishedOperatorStatus = 'PUBLISHED_LABEL'

const urbanRuralCategories = {
  1: { categoryName: 'Independent urban districts', sourceCategoryNameDe: 'kreisfreie Großstadt' },
  2: { categoryName: 'Urban districts', sourceCategoryNameDe: 'städtischer Kreis' },
  3: { categoryName: 'Rural districts with concentration approaches', sourceCategoryNameDe: 'ländlicher Kreis mit Verdichtungsansätzen' },
  4: { categoryName: 'Sparsely populated rural districts', sourceCategoryNameDe: 'dünn besiedelter ländlicher Kreis' },
}

const urbanRuralExpected = [
  { typeCode: 1, historicalUnitCount: 68, sourceComponentCount: 68, chargingPointCount: 69863, fastPointSharePct: 18.7538468145 },
  { typeCode: 2, historicalUnitCount: 131, sourceComponentCount: 132, chargingPointCount: 77986, fastPointSharePct: 26.8214807786 },
  { typeCode: 3, historicalUnitCount: 98, sourceComponentCount: 98, chargingPointCount: 32342, fastPointSharePct: 32.6324902603 },
  { typeCode: 4, historicalUnitCount: 103, sourceComponentCount: 103, chargingPointCount: 31062, fastPointSharePct: 33.8838452128 },
]

function parseCsv(text) {
  const rows = []
  let row = []
  let field = ''
  let quoted = false

  for (let index = 0; index < text.length; index += 1) {
    const character = text[index]
    const next = text[index + 1]

    if (quoted) {
      if (character === '"' && next === '"') {
        field += '"'
        index += 1
      } else if (character === '"') {
        quoted = false
      } else {
        field += character
      }
      continue
    }

    if (character === '"' && field.length === 0) {
      quoted = true
    } else if (character === ',') {
      row.push(field)
      field = ''
    } else if (character === '\n') {
      row.push(field.endsWith('\r') ? field.slice(0, -1) : field)
      rows.push(row)
      row = []
      field = ''
    } else {
      field += character
    }
  }

  if (field.length > 0 || row.length > 0) {
    row.push(field.endsWith('\r') ? field.slice(0, -1) : field)
    rows.push(row)
  }

  const [headers, ...records] = rows
  if (!headers || headers.length === 0) {
    throw new Error('CSV has no header row')
  }

  return records
    .filter((values) => values.some((value) => value !== ''))
    .map((values) => Object.fromEntries(headers.map((header, index) => [header, values[index] ?? ''])))
}

function asNumber(value, fieldName) {
  if (value === '' || value === null || value === undefined) return null
  const number = Number(value)
  if (!Number.isFinite(number)) throw new Error(`Expected numeric value for ${fieldName}, got ${value}`)
  return number
}

function asInteger(value, fieldName) {
  const number = asNumber(value, fieldName)
  if (number === null || !Number.isInteger(number)) throw new Error(`Expected integer value for ${fieldName}`)
  return number
}

function asDate(value, fieldName) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(value)) throw new Error(`Expected ISO date for ${fieldName}, got ${value}`)
  return value
}

function sum(rows, field) {
  return rows.reduce((total, row) => total + (row[field] ?? 0), 0)
}

function assertEqual(actual, expected, label) {
  if (actual !== expected) throw new Error(`${label}: expected ${expected}, received ${actual}`)
}

function assertClose(actual, expected, label, tolerance = 0.000001) {
  if (Math.abs(actual - expected) > tolerance) throw new Error(`${label}: expected ${expected}, received ${actual}`)
}

function percentageChange(current, previous) {
  if (current === null || previous === null || previous === 0) return null
  return ((current - previous) / previous) * 100
}

function percentagePoints(current, previous) {
  if (current === null || previous === null) return null
  return current - previous
}

function contributionPercent(change, totalChange) {
  if (change === null || totalChange === null || totalChange === 0) return null
  return (change / totalChange) * 100
}

async function readValidatedCsv(filename, expectedRows, manifestEntry = null) {
  const filePath = join(exportRoot, filename)
  const content = await readFile(filePath, 'utf8')
  const sha256 = createHash('sha256').update(content).digest('hex')
  if (manifestEntry) {
    assertEqual(sha256, manifestEntry.sha256, `${filename} SHA-256`)
    assertEqual(manifestEntry.row_count, expectedRows, `${filename} manifest row count`)
    assertEqual(manifestEntry.column_count, content.split('\n', 1)[0].split(',').length, `${filename} manifest column count`)
  }
  const rows = parseCsv(content)
  assertEqual(rows.length, expectedRows, `${filename} row count`)
  return { rows, sha256 }
}

const manifest = JSON.parse(await readFile(manifestPath, 'utf8'))
const manifestByFilename = new Map(manifest.exports.map((entry) => [entry.filename, entry]))

const nationalFile = await readValidatedCsv('national_charging_2026_09_30.csv', 1, manifestByFilename.get('national_charging_2026_09_30.csv'))
const stateChargingFile = await readValidatedCsv('state_charging_2026_09_30.csv', 16, manifestByFilename.get('state_charging_2026_09_30.csv'))
const stateComparisonFile = await readValidatedCsv('state_ev_charging_comparison_2026.csv', 16, manifestByFilename.get('state_ev_charging_comparison_2026.csv'))
const historyFile = await readValidatedCsv('kba_national_stock_history.csv', 33, manifestByFilename.get('kba_national_stock_history.csv'))
const stateEvAdoptionFile = await readValidatedCsv('kba_state_ev_stock_2026.csv', 48, manifestByFilename.get('kba_state_ev_stock_2026.csv'))
const bbsrDistrictFile = await readValidatedCsv('bbsr_district_charging_2025_geography.csv', 400, manifestByFilename.get('bbsr_district_charging_2025_geography.csv'))
const bbsrTypeFile = await readValidatedCsv('bbsr_type_charging_2025_geography.csv', 4, manifestByFilename.get('bbsr_type_charging_2025_geography.csv'))
const powerBandFile = await readValidatedCsv('preparation/power_band_distribution_2026_09_30.csv', 4)
const statusFile = await readValidatedCsv('preparation/equipment_status_breakdown_2026_09_30.csv', 2)
const operatorManifestEntry = manifestByFilename.get('operator_charging_2026_09_30.csv')
if (!operatorManifestEntry) throw new Error('Missing Batch 45 operator export manifest entry')
const operatorFile = await readValidatedCsv('operator_charging_2026_09_30.csv', operatorManifestEntry.row_count, operatorManifestEntry)
const geoJson = JSON.parse(await readFile(geoJsonPath, 'utf8'))

const nationalSource = nationalFile.rows[0]
const national = {
  geographyName: nationalSource.geography_name,
  bnetzaReferenceDate: asDate(nationalSource.bnetza_reference_date, 'national.bnetza_reference_date'),
  equipmentCount: asInteger(nationalSource.equipment_count, 'national.equipment_count'),
  declaredChargingPointCount: asInteger(nationalSource.declared_charging_point_count, 'national.declared_charging_point_count'),
  chargingPointCount: asInteger(nationalSource.charging_point_count, 'national.charging_point_count'),
  normalChargingPointCount: asInteger(nationalSource.normal_charging_point_count, 'national.normal_charging_point_count'),
  fastChargingPointCount: asInteger(nationalSource.fast_charging_point_count, 'national.fast_charging_point_count'),
  pointsGe150Kw: asInteger(nationalSource.points_ge_150_kw, 'national.points_ge_150_kw'),
  pointsGe350Kw: asInteger(nationalSource.points_ge_350_kw, 'national.points_ge_350_kw'),
  equipmentNominalPowerMw: asNumber(nationalSource.equipment_nominal_power_mw, 'national.equipment_nominal_power_mw'),
  fastPointSharePct: asNumber(nationalSource.fast_point_share_pct, 'national.fast_point_share_pct'),
  pointsGe150SharePct: asNumber(nationalSource.points_ge_150_share_pct, 'national.points_ge_150_share_pct'),
  pointsGe350SharePct: asNumber(nationalSource.points_ge_350_share_pct, 'national.points_ge_350_share_pct'),
}

const stateCharging = stateChargingFile.rows.map((source) => ({
  stateName: source.state_name,
  bnetzaReferenceDate: asDate(source.bnetza_reference_date, 'stateCharging.bnetza_reference_date'),
  equipmentCount: asInteger(source.equipment_count, 'stateCharging.equipment_count'),
  chargingPointCount: asInteger(source.charging_point_count, 'stateCharging.charging_point_count'),
  normalChargingPointCount: asInteger(source.normal_charging_point_count, 'stateCharging.normal_charging_point_count'),
  fastChargingPointCount: asInteger(source.fast_charging_point_count, 'stateCharging.fast_charging_point_count'),
  pointsGe150Kw: asInteger(source.points_ge_150_kw, 'stateCharging.points_ge_150_kw'),
  pointsGe350Kw: asInteger(source.points_ge_350_kw, 'stateCharging.points_ge_350_kw'),
  equipmentNominalPowerMw: asNumber(source.equipment_nominal_power_mw, 'stateCharging.equipment_nominal_power_mw'),
  fastPointSharePct: asNumber(source.fast_point_share_pct, 'stateCharging.fast_point_share_pct'),
  pointsGe150SharePct: asNumber(source.points_ge_150_share_pct, 'stateCharging.points_ge_150_share_pct'),
  pointsGe350SharePct: asNumber(source.points_ge_350_share_pct, 'stateCharging.points_ge_350_share_pct'),
  chargingPointNationalSharePct: asNumber(source.charging_point_national_share_pct, 'stateCharging.charging_point_national_share_pct'),
}))

const stateComparison = stateComparisonFile.rows.map((source) => {
  const chargingPointCount = asInteger(source.charging_point_count, 'stateComparison.charging_point_count')
  const fastPointCount = asInteger(source.fast_point_count, 'stateComparison.fast_point_count')
  return {
    stateName: source.state_name,
    kbaReferenceDate: asDate(source.kba_reference_date, 'stateComparison.kba_reference_date'),
    bnetzaReferenceDate: asDate(source.bnetza_reference_date, 'stateComparison.bnetza_reference_date'),
    passengerCarStock: asInteger(source.passenger_car_stock, 'stateComparison.passenger_car_stock'),
    bevPassengerCarStock: asInteger(source.bev_passenger_car_stock, 'stateComparison.bev_passenger_car_stock'),
    phevPassengerCarStock: asInteger(source.phev_passenger_car_stock, 'stateComparison.phev_passenger_car_stock'),
    bevPenetrationPct: asNumber(source.bev_penetration_pct, 'stateComparison.bev_penetration_pct'),
    chargingPointCount,
    fastPointCount,
    fastPointSharePct: (fastPointCount / chargingPointCount) * 100,
    pointsGe150Kw: asInteger(source.points_ge_150_kw, 'stateComparison.points_ge_150_kw'),
    pointsGe350Kw: asInteger(source.points_ge_350_kw, 'stateComparison.points_ge_350_kw'),
    comparisonScope: source.comparison_scope,
    crossSourceTemporalLabel: source.cross_source_temporal_label,
    crossSourceDateNote: source.cross_source_date_note,
  }
})

const districts = bbsrDistrictFile.rows.map((source) => {
  const chargingPointCount = asInteger(source.charging_point_count, 'districts.charging_point_count')
  const fastChargingPointCount = asInteger(source.fast_charging_point_count, 'districts.fast_charging_point_count')
  const fastPointSharePct = asNumber(source.fast_point_share_pct, 'districts.fast_point_share_pct')
  assertClose(fastPointSharePct, (fastChargingPointCount / chargingPointCount) * 100, `District ${source.historical_bbsr_administrative_district_code} fast share`)
  return {
    districtCode: source.historical_bbsr_administrative_district_code,
    districtName: source.historical_bbsr_administrative_district_name,
    stateName: source.historical_bbsr_federal_state_name,
    bbsrReferenceDate: asDate(source.bbsr_reference_date, 'districts.bbsr_reference_date'),
    bnetzaReferenceDate: asDate(source.bnetza_reference_date, 'districts.bnetza_reference_date'),
    sourceComponentCount: asInteger(source.source_component_count, 'districts.source_component_count'),
    boundaryCompatibilityStatus: source.boundary_compatibility_status,
    equipmentCount: asInteger(source.equipment_count, 'districts.equipment_count'),
    declaredChargingPointCount: asInteger(source.declared_charging_point_count, 'districts.declared_charging_point_count'),
    chargingPointCount,
    normalChargingPointCount: asInteger(source.normal_charging_point_count, 'districts.normal_charging_point_count'),
    fastChargingPointCount,
    pointsGe150Kw: asInteger(source.points_ge_150_kw, 'districts.points_ge_150_kw'),
    pointsGe350Kw: asInteger(source.points_ge_350_kw, 'districts.points_ge_350_kw'),
    unclassifiablePowerPointCount: asInteger(source.unclassifiable_power_point_count, 'districts.unclassifiable_power_point_count'),
    equipmentNominalPowerMw: asNumber(source.equipment_nominal_power_mw, 'districts.equipment_nominal_power_mw'),
    fastPointSharePct,
    pointsGe150SharePct: asNumber(source.points_ge_150_share_pct, 'districts.points_ge_150_share_pct'),
    pointsGe350SharePct: asNumber(source.points_ge_350_share_pct, 'districts.points_ge_350_share_pct'),
  }
})

const history = historyFile.rows.map((source) => ({
  stockDate: asDate(source.stock_date, 'history.stock_date'),
  sourceReportSnapshot: asDate(source.source_report_snapshot, 'history.source_report_snapshot'),
  bevStock: asInteger(source.bev_passenger_car_stock, 'history.bev_passenger_car_stock'),
  phevStock: asInteger(source.phev_passenger_car_stock, 'history.phev_passenger_car_stock'),
  passengerCarStock: asInteger(source.passenger_car_stock, 'history.passenger_car_stock'),
  combinedPluginStock: asInteger(source.combined_plugin_passenger_car_stock, 'history.combined_plugin_passenger_car_stock'),
  bevPenetrationPct: asNumber(source.bev_penetration_pct, 'history.bev_penetration_pct'),
  phevPenetrationPct: asNumber(source.phev_penetration_pct, 'history.phev_penetration_pct'),
}))

const rawAdoptionRows = stateEvAdoptionFile.rows.map((source) => {
  const stateName = source.state_name
  const kbaReferenceDate = asDate(source.kba_reference_date, 'evAdoption.kba_reference_date')
  if (!expectedStates.includes(stateName)) throw new Error(`Unexpected Report 05 state: ${stateName}`)
  if (!adoptionDates.includes(kbaReferenceDate)) throw new Error(`Unexpected Report 05 date: ${kbaReferenceDate}`)

  const passengerCarStock = asInteger(source.passenger_car_stock, 'evAdoption.passenger_car_stock')
  const bevStock = asInteger(source.bev_passenger_car_stock, 'evAdoption.bev_passenger_car_stock')
  const phevStock = asInteger(source.phev_passenger_car_stock, 'evAdoption.phev_passenger_car_stock')
  const combinedPluginStock = asInteger(source.combined_plugin_passenger_car_stock, 'evAdoption.combined_plugin_passenger_car_stock')
  const bevPenetrationPct = asNumber(source.bev_penetration_pct, 'evAdoption.bev_penetration_pct')
  const phevPenetrationPct = asNumber(source.phev_penetration_pct, 'evAdoption.phev_penetration_pct')
  const combinedPluginPenetrationPct = asNumber(source.combined_plugin_penetration_pct, 'evAdoption.combined_plugin_penetration_pct')

  assertEqual(combinedPluginStock, bevStock + phevStock, `${stateName} ${kbaReferenceDate} combined plugin stock`)
  assertClose(bevPenetrationPct, (bevStock / passengerCarStock) * 100, `${stateName} ${kbaReferenceDate} BEV penetration`)
  assertClose(phevPenetrationPct, (phevStock / passengerCarStock) * 100, `${stateName} ${kbaReferenceDate} PHEV penetration`)
  assertClose(combinedPluginPenetrationPct, (combinedPluginStock / passengerCarStock) * 100, `${stateName} ${kbaReferenceDate} combined penetration`)

  return {
    stateName,
    kbaReferenceDate,
    passengerCarStock,
    bevStock,
    phevStock,
    combinedPluginStock,
    bevPenetrationPct,
    phevPenetrationPct,
    combinedPluginPenetrationPct,
  }
})

const adoptionByKey = new Map()
for (const row of rawAdoptionRows) {
  const key = `${row.stateName}|${row.kbaReferenceDate}`
  if (adoptionByKey.has(key)) throw new Error(`Duplicate Report 05 state/date row: ${key}`)
  adoptionByKey.set(key, row)
}
assertEqual(rawAdoptionRows.length, expectedStates.length * adoptionDates.length, 'Report 05 state/date row count')
assertEqual(new Set(rawAdoptionRows.map((row) => row.stateName)).size, expectedStates.length, 'Report 05 state count')
assertEqual(new Set(rawAdoptionRows.map((row) => row.kbaReferenceDate)).size, adoptionDates.length, 'Report 05 date count')
for (const stateName of expectedStates) {
  for (const date of adoptionDates) {
    if (!adoptionByKey.has(`${stateName}|${date}`)) throw new Error(`Missing Report 05 state/date row: ${stateName} ${date}`)
  }
}

const adoptionTotals = new Map(adoptionDates.map((date) => {
  const rows = expectedStates.map((stateName) => adoptionByKey.get(`${stateName}|${date}`))
  return [date, {
    passengerCarStock: sum(rows, 'passengerCarStock'),
    bevStock: sum(rows, 'bevStock'),
    phevStock: sum(rows, 'phevStock'),
  }]
}))
for (const date of adoptionDates) {
  const totals = adoptionTotals.get(date)
  const expected = expectedStateTotals[date]
  assertEqual(totals.passengerCarStock, expected.passengerCarStock, `Report 05 ${date} 16-state passenger-car stock`)
  assertEqual(totals.bevStock, expected.bevStock, `Report 05 ${date} 16-state BEV stock`)
  assertEqual(totals.phevStock, expected.phevStock, `Report 05 ${date} 16-state PHEV stock`)

  const official = history.find((row) => row.stockDate === date)
  if (!official) throw new Error(`Missing official Germany history row for ${date}`)
  const expectedOfficial = expectedNationalTotals[date]
  assertEqual(official.passengerCarStock, expectedOfficial.passengerCarStock, `Report 05 ${date} official Germany passenger-car stock`)
  assertEqual(official.bevStock, expectedOfficial.bevStock, `Report 05 ${date} official Germany BEV stock`)
  assertEqual(official.phevStock, expectedOfficial.phevStock, `Report 05 ${date} official Germany PHEV stock`)
  if (official.bevStock < totals.bevStock || official.phevStock < totals.phevStock || official.passengerCarStock < totals.passengerCarStock) {
    throw new Error(`Report 05 ${date} official Germany total is below the 16-state sum`)
  }
}

const evAdoption = adoptionDates.flatMap((date) => expectedStates.map((stateName) => {
  const current = adoptionByKey.get(`${stateName}|${date}`)
  const previousDate = previousAdoptionDate.get(date)
  const previous = previousDate ? adoptionByKey.get(`${stateName}|${previousDate}`) : null
  const january = adoptionByKey.get(`${stateName}|2026-01-01`)
  const currentTotals = adoptionTotals.get(date)
  const previousTotals = previousDate ? adoptionTotals.get(previousDate) : null
  const januaryTotals = adoptionTotals.get('2026-01-01')
  const bevChangeFromPrevious = previous ? current.bevStock - previous.bevStock : null
  const phevChangeFromPrevious = previous ? current.phevStock - previous.phevStock : null
  const bevChangeFromJanuary = date === '2026-01-01' ? null : current.bevStock - january.bevStock
  const phevChangeFromJanuary = date === '2026-01-01' ? null : current.phevStock - january.phevStock

  return {
    ...current,
    bevStockChangeFromPrevious: bevChangeFromPrevious,
    bevGrowthPctFromPrevious: previous ? percentageChange(current.bevStock, previous.bevStock) : null,
    phevStockChangeFromPrevious: phevChangeFromPrevious,
    phevGrowthPctFromPrevious: previous ? percentageChange(current.phevStock, previous.phevStock) : null,
    bevPenetrationChangePpFromPrevious: previous ? percentagePoints(current.bevPenetrationPct, previous.bevPenetrationPct) : null,
    bevContributionToSixteenStateChangePct: previousTotals ? contributionPercent(bevChangeFromPrevious, currentTotals.bevStock - previousTotals.bevStock) : null,
    bevStockChangeFromJanuary: bevChangeFromJanuary,
    bevGrowthPctFromJanuary: date === '2026-01-01' ? null : percentageChange(current.bevStock, january.bevStock),
    phevStockChangeFromJanuary: phevChangeFromJanuary,
    phevGrowthPctFromJanuary: date === '2026-01-01' ? null : percentageChange(current.phevStock, january.phevStock),
    bevPenetrationChangePpFromJanuary: date === '2026-01-01' ? null : percentagePoints(current.bevPenetrationPct, january.bevPenetrationPct),
    bevContributionToSixteenStateChangePctFromJanuary: date === '2026-01-01' ? null : contributionPercent(bevChangeFromJanuary, currentTotals.bevStock - januaryTotals.bevStock),
  }
}))

const powerBands = powerBandFile.rows.map((source) => ({
  order: asInteger(source.power_band_order, 'powerBands.order'),
  name: source.power_band,
  bnetzaReferenceDate: asDate(source.bnetza_reference_date, 'powerBands.bnetza_reference_date'),
  chargingPointCount: asInteger(source.charging_point_count, 'powerBands.charging_point_count'),
  chargingPointSharePct: asNumber(source.charging_point_share_pct, 'powerBands.charging_point_share_pct'),
}))

const urbanRural = bbsrTypeFile.rows.map((source) => {
  const typeCode = asInteger(source.bbsr_settlement_type_code, 'urbanRural.type_code')
  const category = urbanRuralCategories[typeCode]
  if (!category) throw new Error(`Unexpected BBSR settlement type code: ${typeCode}`)

  const chargingPointCount = asInteger(source.charging_point_count, `urbanRural.${typeCode}.charging_point_count`)
  const normalChargingPointCount = asInteger(source.normal_charging_point_count, `urbanRural.${typeCode}.normal_charging_point_count`)
  const fastChargingPointCount = asInteger(source.fast_charging_point_count, `urbanRural.${typeCode}.fast_charging_point_count`)
  const pointsGe150Kw = asInteger(source.points_ge_150_kw, `urbanRural.${typeCode}.points_ge_150_kw`)
  const pointsGe350Kw = asInteger(source.points_ge_350_kw, `urbanRural.${typeCode}.points_ge_350_kw`)
  const exclusiveCounts = [
    normalChargingPointCount,
    fastChargingPointCount - pointsGe150Kw,
    pointsGe150Kw - pointsGe350Kw,
    pointsGe350Kw,
  ]
  if (exclusiveCounts.some((count) => count < 0)) throw new Error(`Negative exclusive power-band count for BBSR type ${typeCode}`)
  assertEqual(exclusiveCounts.reduce((total, count) => total + count, 0), chargingPointCount, `BBSR type ${typeCode} power-band total`)

  const bands = [
    'Normal ≤22 kW',
    'Fast >22 and <150 kW',
    'High power ≥150 and <350 kW',
    'Ultra-fast ≥350 kW',
  ].map((name, index) => ({
    name,
    chargingPointCount: exclusiveCounts[index],
    chargingPointSharePct: (exclusiveCounts[index] / chargingPointCount) * 100,
  }))

  return {
    typeCode,
    shortLabel: `Type ${typeCode}`,
    categoryName: category.categoryName,
    sourceCategoryNameDe: source.bbsr_settlement_type_name_de,
    bbsrReferenceDate: asDate(source.bbsr_reference_date, `urbanRural.${typeCode}.bbsr_reference_date`),
    bnetzaReferenceDate: asDate(source.bnetza_reference_date, `urbanRural.${typeCode}.bnetza_reference_date`),
    historicalUnitCount: asInteger(source.historical_bbsr_unit_count, `urbanRural.${typeCode}.historical_bbsr_unit_count`),
    sourceComponentCount: asInteger(source.source_component_count, `urbanRural.${typeCode}.source_component_count`),
    chargingPointCount,
    normalChargingPointCount,
    fastChargingPointCount,
    pointsGe150Kw,
    pointsGe350Kw,
    chargingPointNationalSharePct: asNumber(source.charging_point_national_share_pct, `urbanRural.${typeCode}.charging_point_national_share_pct`),
    fastPointSharePct: asNumber(source.fast_point_share_pct, `urbanRural.${typeCode}.fast_point_share_pct`),
    pointsGe150SharePct: asNumber(source.points_ge_150_share_pct, `urbanRural.${typeCode}.points_ge_150_share_pct`),
    pointsGe350SharePct: asNumber(source.points_ge_350_share_pct, `urbanRural.${typeCode}.points_ge_350_share_pct`),
    powerBands: bands,
  }
})

const equipmentStatus = statusFile.rows.map((source) => ({
  order: asInteger(source.status_order, 'equipmentStatus.order'),
  name: source.equipment_status,
  bnetzaReferenceDate: asDate(source.bnetza_reference_date, 'equipmentStatus.bnetza_reference_date'),
  equipmentCount: asInteger(source.equipment_count, 'equipmentStatus.equipment_count'),
  equipmentSharePct: asNumber(source.equipment_share_pct, 'equipmentStatus.equipment_share_pct'),
}))

const operatorRows = operatorFile.rows.map((source) => {
  const operatorLabel = source.operator_label
  const privacyStatus = source.operator_privacy_status
  const stateName = source.state_name
  if (!expectedStates.includes(stateName)) throw new Error(`Unexpected operator federal state: ${stateName}`)
  if (![publishedOperatorStatus, withheldOperatorStatus].includes(privacyStatus)) throw new Error(`Unexpected operator privacy status: ${privacyStatus}`)
  if (privacyStatus === withheldOperatorStatus && operatorLabel !== withheldOperatorLabel) throw new Error('Withheld operator row exposes a raw label')
  if (privacyStatus === publishedOperatorStatus && (!publicOperatorMarker.test(operatorLabel) || privateOrUncertainOperatorMarker.test(operatorLabel))) throw new Error(`Unverified operator label in public export: ${operatorLabel}`)
  return {
    operatorLabel,
    operatorPrivacyStatus: privacyStatus,
    bnetzaReferenceDate: asDate(source.bnetza_reference_date, 'operators.bnetza_reference_date'),
    stateName,
    equipmentCount: asInteger(source.equipment_count, 'operators.equipment_count'),
    chargingPointCount: asInteger(source.charging_point_count, 'operators.charging_point_count'),
    normalChargingPointCount: asInteger(source.normal_charging_point_count, 'operators.normal_charging_point_count'),
    fastChargingPointCount: asInteger(source.fast_charging_point_count, 'operators.fast_charging_point_count'),
  }
})

const operatorKeys = new Set()
for (const row of operatorRows) {
  const key = `${row.operatorLabel}|${row.operatorPrivacyStatus}|${row.bnetzaReferenceDate}|${row.stateName}`
  if (operatorKeys.has(key)) throw new Error(`Duplicate operator export row: ${key}`)
  operatorKeys.add(key)
}
const operatorTotals = {
  equipmentCount: sum(operatorRows, 'equipmentCount'),
  chargingPointCount: sum(operatorRows, 'chargingPointCount'),
  normalChargingPointCount: sum(operatorRows, 'normalChargingPointCount'),
  fastChargingPointCount: sum(operatorRows, 'fastChargingPointCount'),
}
assertEqual(operatorTotals.equipmentCount, 117662, 'Operator equipment reconciliation')
assertEqual(operatorTotals.chargingPointCount, 211253, 'Operator charging-point reconciliation')
assertEqual(operatorTotals.normalChargingPointCount, 156155, 'Operator normal-point reconciliation')
assertEqual(operatorTotals.fastChargingPointCount, 55098, 'Operator fast-point reconciliation')
const operatorStateTotals = new Map()
for (const row of operatorRows) {
  const current = operatorStateTotals.get(row.stateName) ?? { equipmentCount: 0, chargingPointCount: 0, normalChargingPointCount: 0, fastChargingPointCount: 0 }
  current.equipmentCount += row.equipmentCount
  current.chargingPointCount += row.chargingPointCount
  current.normalChargingPointCount += row.normalChargingPointCount
  current.fastChargingPointCount += row.fastChargingPointCount
  operatorStateTotals.set(row.stateName, current)
}
for (const state of stateCharging) {
  const operatorState = operatorStateTotals.get(state.stateName)
  if (!operatorState) throw new Error(`Missing operator state aggregate: ${state.stateName}`)
  assertEqual(operatorState.equipmentCount, state.equipmentCount, `${state.stateName} operator equipment reconciliation`)
  assertEqual(operatorState.chargingPointCount, state.chargingPointCount, `${state.stateName} operator point reconciliation`)
  assertEqual(operatorState.normalChargingPointCount, state.normalChargingPointCount, `${state.stateName} operator normal-point reconciliation`)
  assertEqual(operatorState.fastChargingPointCount, state.fastChargingPointCount, `${state.stateName} operator fast-point reconciliation`)
}
const withheldOperatorRows = operatorRows.filter((row) => row.operatorPrivacyStatus === withheldOperatorStatus)
const operatorBuckets = new Set(operatorRows.map((row) => row.operatorLabel))
const withheldOperatorEquipmentCount = sum(withheldOperatorRows, 'equipmentCount')
const withheldOperatorChargingPointCount = sum(withheldOperatorRows, 'chargingPointCount')

assertEqual(national.geographyName, 'Germany', 'National geography')
assertEqual(national.bnetzaReferenceDate, '2026-09-30', 'BNetzA reference date')
assertEqual(national.equipmentCount, 117662, 'Equipment reconciliation')
assertEqual(national.chargingPointCount, 211253, 'Charging-point reconciliation')
assertEqual(national.normalChargingPointCount, 156155, 'Normal-point reconciliation')
assertEqual(national.fastChargingPointCount, 55098, 'Fast-point reconciliation')
assertEqual(national.pointsGe150Kw, 40950, '>=150 kW reconciliation')
assertEqual(national.pointsGe350Kw, 6950, '>=350 kW reconciliation')
assertClose(national.equipmentNominalPowerMw, 9215.4173, 'Nominal-power reconciliation')
assertEqual(sum(powerBands, 'chargingPointCount'), 211253, 'Mutually exclusive power-band total')
assertEqual(urbanRural.length, 4, 'BBSR type count')
for (const expected of urbanRuralExpected) {
  const actual = urbanRural.find((row) => row.typeCode === expected.typeCode)
  if (!actual) throw new Error(`Missing BBSR type ${expected.typeCode}`)
  assertEqual(actual.historicalUnitCount, expected.historicalUnitCount, `BBSR type ${expected.typeCode} historical unit count`)
  assertEqual(actual.sourceComponentCount, expected.sourceComponentCount, `BBSR type ${expected.typeCode} source component count`)
  assertEqual(actual.chargingPointCount, expected.chargingPointCount, `BBSR type ${expected.typeCode} charging-point count`)
  assertClose(actual.fastPointSharePct, expected.fastPointSharePct, `BBSR type ${expected.typeCode} fast share`)
}
assertEqual(sum(urbanRural, 'historicalUnitCount'), 400, 'Historical BBSR unit reconciliation')
assertEqual(sum(urbanRural, 'sourceComponentCount'), 401, 'BBSR source-component reconciliation')
assertEqual(sum(urbanRural, 'chargingPointCount'), 211253, 'BBSR national charging-point reconciliation')
assertEqual(sum(urbanRural, 'normalChargingPointCount'), 156155, 'BBSR normal-point reconciliation')
assertEqual(sum(urbanRural, 'fastChargingPointCount'), 55098, 'BBSR fast-point reconciliation')
assertEqual(sum(urbanRural, 'pointsGe150Kw'), 40950, 'BBSR >=150 kW reconciliation')
assertEqual(sum(urbanRural, 'pointsGe350Kw'), 6950, 'BBSR >=350 kW reconciliation')
assertEqual(sum(urbanRural.flatMap((row) => row.powerBands), 'chargingPointCount'), 211253, 'BBSR exclusive power-band reconciliation')
assertEqual(new Set(districts.map((row) => row.districtCode)).size, 400, 'Historical BBSR district key count')
assertEqual(sum(districts, 'sourceComponentCount'), 401, 'Historical BBSR source-component reconciliation')
assertEqual(sum(districts, 'equipmentCount'), 117662, 'Historical BBSR district equipment total')
assertEqual(sum(districts, 'chargingPointCount'), 211253, 'Historical BBSR district point total')
assertEqual(sum(districts, 'fastChargingPointCount'), 55098, 'Historical BBSR district fast-point total')
assertEqual(sum(districts, 'unclassifiablePowerPointCount'), 0, 'Historical BBSR district unclassifiable-power total')
for (const district of districts) {
  assertEqual(district.declaredChargingPointCount, district.chargingPointCount, `Historical BBSR district ${district.districtCode} declared/populated points`)
}
const districtTotalsByState = new Map()
for (const district of districts) {
  const current = districtTotalsByState.get(district.stateName) ?? { equipmentCount: 0, chargingPointCount: 0, fastChargingPointCount: 0 }
  current.equipmentCount += district.equipmentCount
  current.chargingPointCount += district.chargingPointCount
  current.fastChargingPointCount += district.fastChargingPointCount
  districtTotalsByState.set(district.stateName, current)
}
for (const state of stateCharging) {
  const districtTotals = districtTotalsByState.get(state.stateName)
  if (!districtTotals) throw new Error(`Missing historical BBSR district state reconciliation for ${state.stateName}`)
  assertEqual(districtTotals.equipmentCount, state.equipmentCount, `${state.stateName} district/equipment reconciliation`)
  assertEqual(districtTotals.chargingPointCount, state.chargingPointCount, `${state.stateName} district/point reconciliation`)
  assertEqual(districtTotals.fastChargingPointCount, state.fastChargingPointCount, `${state.stateName} district/fast-point reconciliation`)
}
assertEqual(sum(equipmentStatus, 'equipmentCount'), 117662, 'Equipment-status total')
assertEqual(sum(stateCharging, 'equipmentCount'), 117662, 'State equipment total')
assertEqual(sum(stateCharging, 'chargingPointCount'), 211253, 'State charging-point total')
assertEqual(sum(stateCharging, 'fastChargingPointCount'), 55098, 'State fast-point total')
assertEqual(sum(stateCharging, 'pointsGe150Kw'), 40950, 'State >=150 kW total')
assertEqual(sum(stateCharging, 'pointsGe350Kw'), 6950, 'State >=350 kW total')
assertEqual(new Set(stateCharging.map((row) => row.stateName)).size, 16, 'Federal-state count')
assertEqual(new Set(stateCharging.map((row) => row.stateName)).size, expectedStates.length, 'Federal-state membership count')
assertEqual(JSON.stringify([...new Set(stateCharging.map((row) => row.stateName))].sort()), JSON.stringify([...expectedStates].sort()), 'Federal-state membership')
assertEqual(sum(stateComparison, 'bevPassengerCarStock'), 2362218, 'Sixteen-state BEV total')
assertEqual(sum(stateComparison, 'chargingPointCount'), 211253, 'Comparison charging-point total')
assertEqual(history.length, 33, 'Historical KBA observation count')
assertEqual(new Set(history.map((row) => row.stockDate)).size, 33, 'Historical KBA date uniqueness')
assertEqual(new Set(stateComparison.map((row) => row.stateName)).size, 16, 'Comparison federal-state count')
assertEqual(stateComparison[0].kbaReferenceDate, '2026-07-01', 'Comparison KBA date')
assertEqual(sum(evAdoption.filter((row) => row.kbaReferenceDate === '2026-07-01'), 'bevStock'), 2362218, 'Report 05 July 16-state BEV total')
assertEqual(sum(evAdoption.filter((row) => row.kbaReferenceDate === '2026-07-01'), 'phevStock'), 1225241, 'Report 05 July 16-state PHEV total')
for (const date of adoptionDates.slice(1)) {
  const rows = evAdoption.filter((row) => row.kbaReferenceDate === date)
  assertClose(sum(rows, 'bevContributionToSixteenStateChangePct'), 100, `Report 05 ${date} BEV contribution total`)
}
const stateBevTotal = sum(stateComparison, 'bevPassengerCarStock')
const stateChargingPointTotal = sum(stateComparison, 'chargingPointCount')
const stateBevShareTotal = stateComparison.reduce((total, row) => total + (row.bevPassengerCarStock / stateBevTotal) * 100, 0)
const stateChargingPointShareTotal = stateComparison.reduce((total, row) => total + (row.chargingPointCount / stateChargingPointTotal) * 100, 0)
const stateShareDifferenceTotal = stateComparison.reduce((total, row) => total + ((row.bevPassengerCarStock / stateBevTotal) - (row.chargingPointCount / stateChargingPointTotal)) * 100, 0)
assertClose(stateBevShareTotal, 100, 'State BEV-share total', 0.000001)
assertClose(stateChargingPointShareTotal, 100, 'State charging-point-share total', 0.000001)
assertClose(stateShareDifferenceTotal, 0, 'State percentage-point difference total', 0.000001)
const nordrheinWestfalen = stateComparison.find((row) => row.stateName === 'Nordrhein-Westfalen')
const berlin = stateComparison.find((row) => row.stateName === 'Berlin')
if (!nordrheinWestfalen || !berlin) throw new Error('Required Report 04 reference states are missing')
assertClose(((nordrheinWestfalen.bevPassengerCarStock / stateBevTotal) - (nordrheinWestfalen.chargingPointCount / stateChargingPointTotal)) * 100, 2.66376825, 'Nordrhein-Westfalen share difference', 0.000001)
assertClose(((berlin.bevPassengerCarStock / stateBevTotal) - (berlin.chargingPointCount / stateChargingPointTotal)) * 100, -1.31392344, 'Berlin share difference', 0.000001)
assertEqual(geoJson.type, 'FeatureCollection', 'Map GeoJSON type')
assertEqual(geoJson.features.length, 16, 'Map feature count')
assertEqual(new Set(geoJson.features.map((feature) => feature.properties?.id)).size, 16, 'Map feature-id uniqueness')

const sourceFiles = [
  { filename: 'national_charging_2026_09_30.csv', sha256: nationalFile.sha256, role: 'Batch 19 national charging fact' },
  { filename: 'state_charging_2026_09_30.csv', sha256: stateChargingFile.sha256, role: 'Batch 19 state charging fact' },
  { filename: 'state_ev_charging_comparison_2026.csv', sha256: stateComparisonFile.sha256, role: 'Batch 19 pre-combined state comparison fact' },
  { filename: 'kba_state_ev_stock_2026.csv', sha256: stateEvAdoptionFile.sha256, role: 'Batch 19 KBA state stock fact for Report 05' },
  { filename: 'kba_national_stock_history.csv', sha256: historyFile.sha256, role: 'Batch 19 national KBA history fact' },
  { filename: 'bbsr_district_charging_2025_geography.csv', sha256: bbsrDistrictFile.sha256, role: 'Batch 19 historical BBSR district charging fact' },
  { filename: 'bbsr_type_charging_2025_geography.csv', sha256: bbsrTypeFile.sha256, role: 'Batch 19 harmonized historical BBSR type charging fact' },
  { filename: 'operator_charging_2026_09_30.csv', sha256: operatorFile.sha256, role: 'Batch 45 privacy-safe operator/state charging fact' },
  { filename: 'preparation/power_band_distribution_2026_09_30.csv', sha256: powerBandFile.sha256, role: 'Batch 21 mutually exclusive presentation fact' },
  { filename: 'preparation/equipment_status_breakdown_2026_09_30.csv', sha256: statusFile.sha256, role: 'Batch 21 equipment-status presentation fact' },
]

const dashboard = {
  meta: {
    exportVersion: manifest.export_version,
    preparationVersion: 'batch45-web-dashboard-2026-11-09-v1',
    sourceFiles,
    sourceDates: {
      bnetza: '2026-09-30',
      kba: '2026-07-01',
    },
    quality: {
      sourcePopulatedBnetzaRows: 117670,
      normalizedEquipmentRows: 117662,
      equipmentPointMismatches: 0,
      orphanPointRows: 0,
      duplicateEquipmentKeys: 0,
      duplicatePointKeys: 0,
      pointsWithoutValidPower: 0,
      crosswalkSourceGeographies: 401,
      crosswalkMappedSourceGeographies: 401,
      kbaDistrictCodes: 400,
      provisionalCrosswalkMappings: 24,
      kbaDistrictDateRows: 1200,
      duplicateKbaDistrictDateKeys: 0,
      coordinateExceptions: 1,
      sharedTrierKbaCode: '07211',
      sharedTrierJulyBevStock: 7869,
      publicKeyExposure: 'Excluded from the public joined analytics view',
    },
    validation: {
      equipmentCount: 117662,
      chargingPointCount: 211253,
      normalChargingPointCount: 156155,
      fastChargingPointCount: 55098,
      pointsGe150Kw: 40950,
      pointsGe350Kw: 6950,
      equipmentNominalPowerMw: 9215.4173,
      nationalBevStock: 2365047,
      nationalPhevStock: 1226863,
      sixteenStateBevStock: 2362218,
      historicalKbaObservations: 33,
      regionalAdoptionRows: evAdoption.length,
      regionalAdoptionStates: expectedStates.length,
      regionalAdoptionDates: adoptionDates.length,
      federalStates: 16,
      powerBandsMutuallyExclusive: true,
      historicalBbsrUnits: 400,
      bbsrSourceComponents: 401,
      urbanRuralChargingPointCount: 211253,
      operatorExportRows: operatorRows.length,
      operatorBuckets: operatorBuckets.size,
      withheldOperatorEquipmentCount,
      withheldOperatorChargingPointCount,
    },
    map: {
      featureCount: geoJson.features.length,
      source: 'DeutschlandGeoJSON / GIS-DATA (DIVA-GIS)',
      license: 'Unlicense (source repository); attribution retained in web/public/data/geo-attribution.md',
      sourceUrl: 'https://github.com/isellsoap/deutschlandGeoJSON',
      assetUrl: 'https://raw.githubusercontent.com/isellsoap/deutschlandGeoJSON/main/2_bundeslaender/4_niedrig.geo.json',
    },
  },
  national,
  powerBands,
  urbanRural,
  equipmentStatus,
  history,
  stateCharging,
  stateComparison,
  evAdoption,
  districts,
  operators: operatorRows,
}

const outputPath = join(webRoot, 'public', 'data', 'dashboard.json')
await mkdir(dirname(outputPath), { recursive: true })
await writeFile(outputPath, `${JSON.stringify(dashboard, null, 2)}\n`, 'utf8')

console.log(`Prepared ${outputPath}`)
console.log(`Validated ${stateCharging.length} federal states, ${evAdoption.length} Report 05 state/date rows, ${districts.length} historical BBSR districts, ${operatorRows.length} privacy-safe Report 07 rows, ${history.length} KBA observations, and ${powerBands.length} mutually exclusive charging bands.`)
