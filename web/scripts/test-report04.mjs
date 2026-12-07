import { readFile } from 'node:fs/promises'
import { join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

const scriptDir = resolve(fileURLToPath(new URL('.', import.meta.url)))
const dashboardPath = join(scriptDir, '..', 'public', 'data', 'dashboard.json')
const dashboard = JSON.parse(await readFile(dashboardPath, 'utf8'))
const rows = dashboard.stateComparison

function assertEqual(actual, expected, label) {
  if (actual !== expected) throw new Error(`${label}: expected ${expected}, received ${actual}`)
}

function assertClose(actual, expected, label, tolerance = 0.000001) {
  if (Math.abs(actual - expected) > tolerance) throw new Error(`${label}: expected ${expected}, received ${actual}`)
}

assertEqual(rows.length, 16, 'Report 04 state count')

const bevTotal = rows.reduce((total, row) => total + row.bevPassengerCarStock, 0)
const chargingPointTotal = rows.reduce((total, row) => total + row.chargingPointCount, 0)
assertEqual(bevTotal, 2362218, 'Report 04 BEV total')
assertEqual(chargingPointTotal, 211253, 'Report 04 charging-point total')

const derivedRows = rows.map((row) => {
  const bevSharePct = (row.bevPassengerCarStock / bevTotal) * 100
  const chargingPointSharePct = (row.chargingPointCount / chargingPointTotal) * 100
  return {
    ...row,
    bevSharePct,
    chargingPointSharePct,
    shareDifferencePp: bevSharePct - chargingPointSharePct,
  }
})

assertClose(derivedRows.reduce((total, row) => total + row.bevSharePct, 0), 100, 'BEV shares total')
assertClose(derivedRows.reduce((total, row) => total + row.chargingPointSharePct, 0), 100, 'Charging-point shares total')
assertClose(derivedRows.reduce((total, row) => total + row.shareDifferencePp, 0), 0, 'Percentage-point differences total')

const nordrheinWestfalen = derivedRows.find((row) => row.stateName === 'Nordrhein-Westfalen')
const berlin = derivedRows.find((row) => row.stateName === 'Berlin')
if (!nordrheinWestfalen || !berlin) throw new Error('Required Report 04 reference states are missing')
assertClose(nordrheinWestfalen.shareDifferencePp, 2.66376825, 'Nordrhein-Westfalen difference')
assertClose(berlin.shareDifferencePp, -1.31392344, 'Berlin difference')

assertEqual(new Set(rows.map((row) => row.kbaReferenceDate)).size, 1, 'KBA reference-date consistency')
assertEqual(new Set(rows.map((row) => row.bnetzaReferenceDate)).size, 1, 'BNetzA reference-date consistency')
assertEqual(rows[0].kbaReferenceDate, '2026-07-01', 'KBA reference date')
assertEqual(rows[0].bnetzaReferenceDate, '2026-09-30', 'BNetzA reference date')

console.log('Report 04 status-only calculations passed: 16 states, validated totals, shares, differences, and reference dates.')
