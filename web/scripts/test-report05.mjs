import { readFile } from 'node:fs/promises'
import { join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

const scriptDir = resolve(fileURLToPath(new URL('.', import.meta.url)))
const dashboardPath = join(scriptDir, '..', 'public', 'data', 'dashboard.json')
const adoptionViewPath = join(scriptDir, '..', 'src', 'pages', 'EvAdoptionView.tsx')
const dashboard = JSON.parse(await readFile(dashboardPath, 'utf8'))
const adoptionViewSource = await readFile(adoptionViewPath, 'utf8')
const rows = dashboard.evAdoption
const dates = ['2026-01-01', '2026-04-01', '2026-07-01']
const states = [
  'Baden-Württemberg', 'Bayern', 'Berlin', 'Brandenburg', 'Bremen', 'Hamburg', 'Hessen',
  'Mecklenburg-Vorpommern', 'Niedersachsen', 'Nordrhein-Westfalen', 'Rheinland-Pfalz',
  'Saarland', 'Sachsen', 'Sachsen-Anhalt', 'Schleswig-Holstein', 'Thüringen',
]

function assertEqual(actual, expected, label) {
  if (actual !== expected) throw new Error(`${label}: expected ${expected}, received ${actual}`)
}

function assertClose(actual, expected, label, tolerance = 0.000001) {
  if (Math.abs(actual - expected) > tolerance) throw new Error(`${label}: expected ${expected}, received ${actual}`)
}

function safePercentageChange(current, previous) {
  if (current === null || previous === null || previous === 0) return null
  return ((current - previous) / previous) * 100
}

function sum(date, field) {
  return rows.filter((row) => row.kbaReferenceDate === date).reduce((total, row) => total + row[field], 0)
}

const expectedControlAttributes = [
  ['ev-adoption-state', 'ev-adoption-state'],
  ['ev-adoption-window', 'ev-adoption-window'],
  ['ev-adoption-metric', 'ev-adoption-metric'],
]
const selectMarkup = adoptionViewSource.match(/<select\b[^>]*>/g) ?? []
assertEqual(new Set(expectedControlAttributes.map(([id]) => id)).size, 3, 'Report 05 control id uniqueness')
assertEqual(new Set(expectedControlAttributes.map(([, name]) => name)).size, 3, 'Report 05 control name uniqueness')
for (const [id, name] of expectedControlAttributes) {
  const occurrences = selectMarkup.filter((markup) => markup.includes(`id="${id}"`) && markup.includes(`name="${name}"`))
  assertEqual(occurrences.length, 1, `Report 05 ${id} id/name contract`)
}

assertEqual(rows.length, 48, 'Report 05 row count')
assertEqual(new Set(rows.map((row) => row.stateName)).size, 16, 'Report 05 state count')
assertEqual(new Set(rows.map((row) => row.kbaReferenceDate)).size, 3, 'Report 05 date count')
assertEqual(new Set(rows.map((row) => `${row.stateName}|${row.kbaReferenceDate}`)).size, 48, 'Report 05 state/date key uniqueness')
assertEqual(JSON.stringify([...new Set(rows.map((row) => row.stateName))].sort()), JSON.stringify([...states].sort()), 'Report 05 state membership')
assertEqual(JSON.stringify([...new Set(rows.map((row) => row.kbaReferenceDate))].sort()), JSON.stringify([...dates].sort()), 'Report 05 date membership')

const expectedStateTotals = {
  '2026-01-01': { passengerCarStock: 49436020, bevStock: 2031870, phevStock: 1121516 },
  '2026-04-01': { passengerCarStock: 49494647, bevStock: 2167111, phevStock: 1165933 },
  '2026-07-01': { passengerCarStock: 49644855, bevStock: 2362218, phevStock: 1225241 },
}
for (const date of dates) {
  for (const [field, expected] of Object.entries(expectedStateTotals[date])) assertEqual(sum(date, field), expected, `Report 05 ${date} ${field}`)
}

const official = new Map(dashboard.history.filter((row) => dates.includes(row.stockDate)).map((row) => [row.stockDate, row]))
const expectedNationalTotals = {
  '2026-01-01': { passengerCarStock: 49486487, bevStock: 2034260, phevStock: 1122958 },
  '2026-04-01': { passengerCarStock: 49546014, bevStock: 2169717, phevStock: 1167434 },
  '2026-07-01': { passengerCarStock: 49696710, bevStock: 2365047, phevStock: 1226863 },
}
for (const date of dates) {
  const row = official.get(date)
  if (!row) throw new Error(`Missing official Germany row for ${date}`)
  for (const [field, expected] of Object.entries(expectedNationalTotals[date])) assertEqual(row[field], expected, `Report 05 official ${date} ${field}`)
  assertEqual(row.bevStock - sum(date, 'bevStock') >= 0, true, `Report 05 ${date} BEV Sonstige residual is non-negative`)
  assertEqual(row.phevStock - sum(date, 'phevStock') >= 0, true, `Report 05 ${date} PHEV Sonstige residual is non-negative`)
  assertEqual(row.passengerCarStock - sum(date, 'passengerCarStock') >= 0, true, `Report 05 ${date} passenger-car Sonstige residual is non-negative`)
}

const periods = [
  ['2026-01-01', '2026-04-01', 135241, 44417],
  ['2026-04-01', '2026-07-01', 195107, 59308],
  ['2026-01-01', '2026-07-01', 330348, 103725],
]
for (const [start, end, expectedBevChange, expectedPhevChange] of periods) {
  const bevChange = sum(end, 'bevStock') - sum(start, 'bevStock')
  const phevChange = sum(end, 'phevStock') - sum(start, 'phevStock')
  assertEqual(bevChange, expectedBevChange, `Report 05 ${start} to ${end} BEV change`)
  assertEqual(phevChange, expectedPhevChange, `Report 05 ${start} to ${end} PHEV change`)
  assertClose(rows.filter((row) => row.kbaReferenceDate === end).reduce((total, row) => total + (start === '2026-01-01' ? row.bevContributionToSixteenStateChangePctFromJanuary : row.bevContributionToSixteenStateChangePct), 0), 100, `Report 05 ${start} to ${end} contribution total`)
}

const aprilRepresentative = rows.find((row) => row.stateName === 'Baden-Württemberg' && row.kbaReferenceDate === '2026-04-01')
if (!aprilRepresentative) throw new Error('Missing Report 05 representative April row')
assertEqual(aprilRepresentative.bevStockChangeFromPrevious, 20005, 'Report 05 representative BEV interval change')
assertClose(aprilRepresentative.bevGrowthPctFromPrevious, 6.2115754828, 'Report 05 representative BEV interval growth', 0.0000001)
assertClose(aprilRepresentative.bevPenetrationChangePpFromPrevious, 0.2815611077, 'Report 05 representative penetration change', 0.0000001)

const januaryRepresentative = rows.find((row) => row.stateName === 'Baden-Württemberg' && row.kbaReferenceDate === '2026-01-01')
if (!januaryRepresentative) throw new Error('Missing Report 05 representative January row')
assertEqual(januaryRepresentative.bevStockChangeFromPrevious, null, 'Report 05 baseline interval change')
assertEqual(januaryRepresentative.bevGrowthPctFromPrevious, null, 'Report 05 baseline percentage change')
assertEqual(safePercentageChange(4, 0), null, 'Report 05 zero denominator handling')
assertEqual(safePercentageChange(null, 4), null, 'Report 05 missing numerator handling')
assertEqual(safePercentageChange(4, null), null, 'Report 05 missing denominator handling')

console.log('Report 05 calculations passed: 16 states, three dates, interval/cumulative changes, penetration, contribution, and Germany/16-state reconciliation.')
