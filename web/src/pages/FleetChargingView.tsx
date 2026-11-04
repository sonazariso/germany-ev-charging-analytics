import { useMemo, useState, type KeyboardEvent } from 'react'
import { ArrowDownWideNarrow, ArrowUpWideNarrow, Car, Gauge, Plug, RotateCcw, Table2, Wrench, Zap } from 'lucide-react'
import { ChartCard } from '../components/ChartCard'
import { EChart } from '../components/EChart'
import { KpiCard } from '../components/KpiCard'
import { SourceDates } from '../components/SourceDates'
import { StateSelectionBanner } from '../components/StateSelectionBanner'
import { formatCount, formatExactDate, formatPercent, formatRatio, formatRatioExact } from '../data/format'
import { colors, chartTextStyle } from '../data/theme'
import type { DashboardData } from '../data/types'

interface FleetChargingViewProps {
  data: DashboardData
}
interface FleetRow {
  stateName: string
  bevStock: number
  chargingPoints: number
  bevsPerPoint: number
  fastPointSharePct: number
  bevPenetrationPct: number
  kbaReferenceDate: string
  bnetzaReferenceDate: string
}

interface ScenarioRow extends FleetRow {
  targetPoints: number
  additionalPoints: number
  scenarioTotalPoints: number
  resultingBevsPerPoint: number
}

interface ScenarioResult {
  rows: ScenarioRow[]
  totalBevStock: number
  currentChargingPoints: number
  targetPoints: number
  additionalPoints: number
  scenarioTotalPoints: number
  resultingBevsPerPoint: number
}

type RegionalSortKey = 'stateName' | 'bevStock' | 'chargingPoints' | 'bevsPerPoint' | 'fastPointSharePct' | 'bevPenetrationPct'
type SortDirection = 'asc' | 'desc'
type ScenarioScope = 'ALL' | string

const regionalSortLabels: Array<{ key: RegionalSortKey; label: string }> = [
  { key: 'stateName', label: 'Federal State' },
  { key: 'bevStock', label: 'BEV Stock' },
  { key: 'chargingPoints', label: 'Charging Points' },
  { key: 'bevsPerPoint', label: 'BEVs per Point' },
  { key: 'fastPointSharePct', label: 'Fast-point Share' },
  { key: 'bevPenetrationPct', label: 'BEV Penetration' },
]

function buildFleetRows(data: DashboardData): FleetRow[] {
  const chargingByState = new Map(data.stateCharging.map((row) => [row.stateName, row]))
  return data.stateComparison.map((comparison) => {
    const charging = chargingByState.get(comparison.stateName)
    const chargingPoints = charging?.chargingPointCount ?? comparison.chargingPointCount
    const fastPointSharePct = charging?.fastPointSharePct ?? comparison.fastPointSharePct
    return {
      stateName: comparison.stateName,
      bevStock: comparison.bevPassengerCarStock,
      chargingPoints,
      bevsPerPoint: comparison.bevPassengerCarStock / chargingPoints,
      fastPointSharePct,
      bevPenetrationPct: comparison.bevPenetrationPct,
      kbaReferenceDate: comparison.kbaReferenceDate,
      bnetzaReferenceDate: comparison.bnetzaReferenceDate,
    }
  })
}

function parseTargetRatio(value: string) {
  if (!value.trim()) return null
  const parsed = Number(value)
  return Number.isFinite(parsed) && parsed > 0 ? parsed : null
}

function targetInputError(value: string) {
  if (!value.trim()) return null
  const parsed = Number(value)
  if (!Number.isFinite(parsed)) return 'Enter a finite positive number.'
  if (parsed <= 0) return 'Enter a target greater than zero.'
  return null
}

function calculateScenario(rows: FleetRow[], targetRatio: number): ScenarioResult | null {
  const scenarioRows: ScenarioRow[] = []
  for (const row of rows) {
    const targetPoints = Math.ceil(row.bevStock / targetRatio)
    if (!Number.isSafeInteger(targetPoints)) return null
    const additionalPoints = Math.max(0, targetPoints - row.chargingPoints)
    const scenarioTotalPoints = row.chargingPoints + additionalPoints
    if (!Number.isSafeInteger(additionalPoints) || !Number.isSafeInteger(scenarioTotalPoints) || scenarioTotalPoints <= 0) return null
    const resultingBevsPerPoint = row.bevStock / scenarioTotalPoints
    if (!Number.isFinite(resultingBevsPerPoint)) return null
    scenarioRows.push({ ...row, targetPoints, additionalPoints, scenarioTotalPoints, resultingBevsPerPoint })
  }

  const totalBevStock = scenarioRows.reduce((sum, row) => sum + row.bevStock, 0)
  const currentChargingPoints = scenarioRows.reduce((sum, row) => sum + row.chargingPoints, 0)
  const targetPoints = scenarioRows.reduce((sum, row) => sum + row.targetPoints, 0)
  const additionalPoints = scenarioRows.reduce((sum, row) => sum + row.additionalPoints, 0)
  const scenarioTotalPoints = scenarioRows.reduce((sum, row) => sum + row.scenarioTotalPoints, 0)
  const resultingBevsPerPoint = totalBevStock / scenarioTotalPoints
  if (![totalBevStock, currentChargingPoints, targetPoints, additionalPoints, scenarioTotalPoints, resultingBevsPerPoint].every(Number.isFinite)) return null

  return { rows: scenarioRows, totalBevStock, currentChargingPoints, targetPoints, additionalPoints, scenarioTotalPoints, resultingBevsPerPoint }
}

function regionalSortValue(row: FleetRow, key: RegionalSortKey): number | string {
  if (key === 'stateName') return row.stateName
  return row[key]
}

function buildRegionalRankingOption(rows: FleetRow[], selectedState: string | null) {
  const rankedRows = [...rows].sort((left, right) => right.bevsPerPoint - left.bevsPerPoint)
  return {
    animationDuration: 350,
    textStyle: chartTextStyle,
    tooltip: {
      trigger: 'axis',
      confine: true,
      axisPointer: { type: 'shadow' },
      backgroundColor: colors.deepForest,
      borderWidth: 0,
      textStyle: { color: '#FFFFFF' },
      formatter: (params: unknown) => {
        const point = Array.isArray(params) ? params[0] as Record<string, unknown> : params as Record<string, unknown>
        const row = rows.find((item) => item.stateName === String(point?.name ?? ''))
        return row ? `<div class="tooltip-date">${row.stateName}</div><div class="tooltip-row"><span>BEV stock</span><strong>${formatCount(row.bevStock)}</strong></div><div class="tooltip-row"><span>Charging points</span><strong>${formatCount(row.chargingPoints)}</strong></div><div class="tooltip-row"><span>BEVs per point</span><strong>${formatRatioExact(row.bevsPerPoint)}</strong></div><div class="tooltip-row"><span>KBA date</span><strong>${formatExactDate(row.kbaReferenceDate)}</strong></div><div class="tooltip-row"><span>BNetzA date</span><strong>${formatExactDate(row.bnetzaReferenceDate)}</strong></div>` : ''
      },
    },
    grid: { left: 170, right: 72, top: 8, bottom: 28 },
    xAxis: {
      type: 'value',
      min: 0,
      axisLine: { lineStyle: { color: colors.grid } },
      axisTick: { show: false },
      axisLabel: { color: colors.axis, fontSize: 10, formatter: (value: number) => formatRatio(value) },
      splitLine: { lineStyle: { color: colors.grid } },
    },
    yAxis: {
      type: 'category',
      inverse: true,
      data: rankedRows.map((row) => row.stateName),
      axisLine: { show: false },
      axisTick: { show: false },
      axisLabel: { color: colors.muted, fontSize: 10, width: 160, overflow: 'truncate' },
    },
    series: [{
      type: 'bar',
      barWidth: 13,
      data: rankedRows.map((row) => ({
        name: row.stateName,
        value: row.bevsPerPoint,
        itemStyle: {
          color: row.stateName === selectedState ? colors.deepForest : colors.sage,
          opacity: selectedState === null || row.stateName === selectedState ? 1 : 0.3,
          borderRadius: [0, 4, 4, 0],
        },
      })),
      label: { show: true, position: 'right', distance: 7, color: colors.deepForest, fontSize: 10, fontWeight: 750, formatter: (params: Record<string, unknown>) => formatRatio(Number(params.value)) },
      emphasis: { focus: 'self' },
    }],
  }
}

function buildScenarioRankingOption(rows: ScenarioRow[]) {
  const rankedRows = [...rows].sort((left, right) => right.additionalPoints - left.additionalPoints || right.resultingBevsPerPoint - left.resultingBevsPerPoint)
  return {
    animationDuration: 350,
    textStyle: chartTextStyle,
    tooltip: {
      trigger: 'axis',
      confine: true,
      axisPointer: { type: 'shadow' },
      backgroundColor: colors.deepForest,
      borderWidth: 0,
      textStyle: { color: '#FFFFFF' },
      formatter: (params: unknown) => {
        const point = Array.isArray(params) ? params[0] as Record<string, unknown> : params as Record<string, unknown>
        const row = rows.find((item) => item.stateName === String(point?.name ?? ''))
        return row ? `<div class="tooltip-date">${row.stateName} · scenario</div><div class="tooltip-row"><span>Target points</span><strong>${formatCount(row.targetPoints)}</strong></div><div class="tooltip-row"><span>Additional points</span><strong>${formatCount(row.additionalPoints)}</strong></div><div class="tooltip-row"><span>Resulting BEVs/point</span><strong>${formatRatioExact(row.resultingBevsPerPoint)}</strong></div>` : ''
      },
    },
    grid: { left: 170, right: 80, top: 8, bottom: 28 },
    xAxis: {
      type: 'value',
      min: 0,
      axisLine: { lineStyle: { color: colors.grid } },
      axisTick: { show: false },
      axisLabel: { color: colors.axis, fontSize: 10, formatter: (value: number) => formatCount(value) },
      splitLine: { lineStyle: { color: colors.grid } },
    },
    yAxis: {
      type: 'category',
      inverse: true,
      data: rankedRows.map((row) => row.stateName),
      axisLine: { show: false },
      axisTick: { show: false },
      axisLabel: { color: colors.muted, fontSize: 10, width: 160, overflow: 'truncate' },
    },
    series: [{
      type: 'bar',
      barWidth: 13,
      barMinHeight: 3,
      data: rankedRows.map((row) => ({
        name: row.stateName,
        value: row.additionalPoints,
        itemStyle: { color: colors.olive, borderRadius: [0, 4, 4, 0] },
      })),
      label: { show: true, position: 'right', distance: 7, color: colors.deepForest, fontSize: 10, fontWeight: 750, formatter: (params: Record<string, unknown>) => formatCount(Number(params.value)) },
      emphasis: { focus: 'self' },
    }],
  }
}

function SortHeader({ label, sortKey, activeKey, direction, onSort }: { label: string; sortKey: RegionalSortKey; activeKey: RegionalSortKey; direction: SortDirection; onSort: (key: RegionalSortKey) => void }) {
  const active = activeKey === sortKey
  return (
    <button type="button" className="fleet-table__sort" onClick={() => onSort(sortKey)} aria-label={`Sort by ${label} ${active && direction === 'desc' ? 'ascending' : 'descending'}`}>
      <span>{label}</span>
      {active ? (direction === 'desc' ? <ArrowDownWideNarrow size={12} aria-hidden="true" /> : <ArrowUpWideNarrow size={12} aria-hidden="true" />) : <span className="fleet-table__sort-placeholder" aria-hidden="true" />}
    </button>
  )
}

function RegionalTable({ rows, selectedState, onSelect, onClear }: { rows: FleetRow[]; selectedState: string | null; onSelect: (stateName: string) => void; onClear: () => void }) {
  const [sortKey, setSortKey] = useState<RegionalSortKey>('bevsPerPoint')
  const [sortDirection, setSortDirection] = useState<SortDirection>('desc')

  const tableRows = useMemo(() => [...rows].sort((left, right) => {
    const leftValue = regionalSortValue(left, sortKey)
    const rightValue = regionalSortValue(right, sortKey)
    if (leftValue === rightValue) return left.stateName.localeCompare(right.stateName)
    const comparison = typeof leftValue === 'string' && typeof rightValue === 'string'
      ? leftValue.localeCompare(rightValue)
      : Number(leftValue) - Number(rightValue)
    return sortDirection === 'desc' ? -comparison : comparison
  }), [rows, sortDirection, sortKey])

  const handleSort = (nextKey: RegionalSortKey) => {
    if (nextKey === sortKey) {
      setSortDirection((current) => current === 'desc' ? 'asc' : 'desc')
    } else {
      setSortKey(nextKey)
      setSortDirection(nextKey === 'stateName' ? 'asc' : 'desc')
    }
  }

  const handleRowKeyDown = (event: KeyboardEvent<HTMLTableRowElement>, stateName: string) => {
    if (event.key === 'Enter' || event.key === ' ') {
      event.preventDefault()
      onSelect(stateName)
    }
  }

  return (
    <ChartCard
      title="Regional comparison table"
      subtitle="All 16 federal states · exact values from the validated state contracts"
      className="chart-card--fleet-table"
      actions={selectedState ? <button type="button" className="button button--quiet" onClick={onClear}><RotateCcw size={13} aria-hidden="true" /> Clear selection</button> : undefined}
      note="BEVs per point is CONTEXT_ONLY: KBA stock and BNetzA points are 91 days apart, and the ratio is not an adequacy or shortage indicator."
    >
      <div className="table-scroll-hint" id="fleet-regional-table-hint">
        <span className="table-scroll-hint__count"><Table2 size={13} aria-hidden="true" /><strong>{rows.length} states</strong></span>
        <span className="table-scroll-hint__direction">Click or focus a row, then press Enter or Space · click headings to sort</span>
      </div>
      <div className="table-wrap fleet-table-wrap">
        <table className="comparison-table fleet-table" aria-describedby="fleet-regional-table-hint">
          <thead>
            <tr>
              {regionalSortLabels.map((item) => <th key={item.key} scope="col" aria-sort={sortKey === item.key ? (sortDirection === 'desc' ? 'descending' : 'ascending') : 'none'}><SortHeader label={item.label} sortKey={item.key} activeKey={sortKey} direction={sortDirection} onSort={handleSort} /></th>)}
            </tr>
          </thead>
          <tbody>
            {tableRows.map((row) => (
              <tr key={row.stateName} className={selectedState === row.stateName ? 'is-selected' : ''} tabIndex={0} onClick={() => onSelect(row.stateName)} onKeyDown={(event) => handleRowKeyDown(event, row.stateName)}>
                <th scope="row"><span className="state-cell"><span className="state-cell__marker" />{row.stateName}</span></th>
                <td>{formatCount(row.bevStock)}</td>
                <td>{formatCount(row.chargingPoints)}</td>
                <td><span className="metric-emphasis metric-emphasis--navy">{formatRatio(row.bevsPerPoint)}</span></td>
                <td>{formatPercent(row.fastPointSharePct, 2)}</td>
                <td><span className="metric-emphasis">{formatPercent(row.bevPenetrationPct, 2)}</span></td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </ChartCard>
  )
}

function ScenarioTable({ rows }: { rows: ScenarioRow[] }) {
  const tableRows = [...rows].sort((left, right) => left.stateName.localeCompare(right.stateName))
  return (
    <ChartCard
      title="Scenario detail table"
      subtitle="State-level arithmetic · target points use CEIL(BEV stock / target ratio)"
      className="chart-card--fleet-table"
      note="Existing points are never removed. Additional points are capped at zero per state, then summed for the selected scope."
    >
      <div className="table-scroll-hint" id="fleet-scenario-table-hint">
        <span className="table-scroll-hint__count"><Table2 size={13} aria-hidden="true" /><strong>{rows.length} {rows.length === 1 ? 'state' : 'states'}</strong></span>
        <span className="table-scroll-hint__direction">All-state scenarios sum the independently calculated state rows</span>
      </div>
      <div className="table-wrap fleet-table-wrap">
        <table className="comparison-table fleet-scenario-table" aria-describedby="fleet-scenario-table-hint">
          <thead>
            <tr><th scope="col">State</th><th scope="col">BEV Stock</th><th scope="col">Existing Points</th><th scope="col">Current BEVs/Point</th><th scope="col">Hypothetical Target Points</th><th scope="col">Additional Points</th><th scope="col">Resulting BEVs/Point</th></tr>
          </thead>
          <tbody>
            {tableRows.map((row) => (
              <tr key={row.stateName}>
                <th scope="row"><span className="state-cell"><span className="state-cell__marker" />{row.stateName}</span></th>
                <td>{formatCount(row.bevStock)}</td>
                <td>{formatCount(row.chargingPoints)}</td>
                <td>{formatRatio(row.bevsPerPoint)}</td>
                <td>{formatCount(row.targetPoints)}</td>
                <td><span className="metric-emphasis metric-emphasis--navy">{formatCount(row.additionalPoints)}</span></td>
                <td><span className="metric-emphasis">{formatRatio(row.resultingBevsPerPoint)}</span></td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </ChartCard>
  )
}

export function FleetChargingView({ data }: FleetChargingViewProps) {
  const rows = useMemo(() => buildFleetRows(data), [data])
  const [selectedState, setSelectedState] = useState<string | null>(null)
  const [scope, setScope] = useState<ScenarioScope>('ALL')
  const [targetInput, setTargetInput] = useState('')
  const targetRatio = parseTargetRatio(targetInput)
  const inputError = targetInputError(targetInput)

  const totals = useMemo(() => ({
    bevStock: rows.reduce((sum, row) => sum + row.bevStock, 0),
    chargingPoints: rows.reduce((sum, row) => sum + row.chargingPoints, 0),
  }), [rows])
  const weightedBevsPerPoint = totals.bevStock / totals.chargingPoints
  const regionalRankingOption = useMemo(() => buildRegionalRankingOption(rows, selectedState), [rows, selectedState])
  const scenarioScopeRows = scope === 'ALL' ? rows : rows.filter((row) => row.stateName === scope)
  const scenarioResult = useMemo(() => targetRatio === null || scenarioScopeRows.length === 0 ? null : calculateScenario(scenarioScopeRows, targetRatio), [scenarioScopeRows, targetRatio])
  const scenarioRankingOption = useMemo(() => scenarioResult ? buildScenarioRankingOption(scenarioResult.rows) : null, [scenarioResult])

  const selectStateFromParams = (params: Record<string, unknown>) => {
    const stateName = typeof params.name === 'string' ? params.name : null
    if (stateName && rows.some((row) => row.stateName === stateName)) setSelectedState((current) => current === stateName ? null : stateName)
  }

  const resetScenario = () => {
    setScope('ALL')
    setTargetInput('')
  }

  const scenarioError = targetRatio !== null && scenarioResult === null
    ? 'This target is too small to calculate safely with the validated counts. Enter a larger positive number.'
    : null

  return (
    <div className="page page--fleet-charging">
      <div className="page-heading">
        <div>
          <p className="eyebrow">Report 04 · Cross-snapshot planning context</p>
          <h1>EV Fleet &amp; Charging Infrastructure Alignment</h1>
          <p className="page-heading__lede">A transparent 16-state comparison and user-selected arithmetic scenario using registered BEV stock and published charging-point slots.</p>
        </div>
        <SourceDates bnetza={data.meta.sourceDates.bnetza} kba={data.meta.sourceDates.kba} />
      </div>

      <section aria-labelledby="fleet-comparison-title">
        <div className="section-heading fleet-section-heading">
          <div><p className="eyebrow">04A · Regional view</p><h2 id="fleet-comparison-title">Regional Infrastructure Comparison</h2></div>
          <span className="section-heading__note">16 named Bundesländer · no Deutschland or Sonstige row</span>
        </div>

        <section className="kpi-grid kpi-grid--three fleet-kpi-grid" aria-label="Sixteen-state fleet and charging key performance indicators">
          <KpiCard label="BEV stock" value={formatCount(totals.bevStock)} detail="KBA registered passenger cars · 1 Jul 2026" icon={Car} tone="navy" supplementary="16-state scope only" />
          <KpiCard label="Charging points" value={formatCount(totals.chargingPoints)} detail="BNetzA published point slots · 30 Sep 2026" icon={Plug} tone="teal" supplementary="All 16 state rows summed" />
          <KpiCard label="BEVs per point" value={formatRatio(weightedBevsPerPoint)} detail="CONTEXT_ONLY · cross-snapshot descriptive ratio" icon={Gauge} tone="gold" supplementary="91-day source-date gap" />
        </section>

        <StateSelectionBanner stateName={selectedState} onClear={() => setSelectedState(null)} />

        <div className="dashboard-grid dashboard-grid--fleet-comparison">
          <ChartCard title="BEVs per Charging Point by State" subtitle="Descending default ranking · zero baseline · two-decimal labels" className="chart-card--fleet-ranking" actions={<span className="chart-inline-label"><span className="legend-dot legend-dot--teal" /> Context only</span>} note="Higher or lower ratios are descriptive cross-snapshot differences, not evidence of infrastructure shortage, surplus or adequacy.">
            <EChart option={regionalRankingOption} height={394} ariaLabel="Horizontal ranking of BEVs per published charging point across all 16 German federal states" onEvents={{ click: selectStateFromParams }} />
          </ChartCard>
          <RegionalTable rows={rows} selectedState={selectedState} onSelect={(stateName) => setSelectedState((current) => current === stateName ? null : stateName)} onClear={() => setSelectedState(null)} />
        </div>
      </section>

      <section className="fleet-simulator" aria-labelledby="fleet-simulator-title">
        <div className="section-heading fleet-section-heading">
          <div><p className="eyebrow">04B · User-selected scenario</p><h2 id="fleet-simulator-title">Hypothetical Infrastructure Expansion Simulator</h2></div>
          <span className="section-heading__note">Arithmetic only · no official target assumed</span>
        </div>

        <div className="fleet-controls" aria-label="Scenario controls">
          <div className="fleet-control">
            <label htmlFor="fleet-scope">Federal State</label>
            <select id="fleet-scope" value={scope} onChange={(event) => setScope(event.target.value)}>
              <option value="ALL">All 16 states</option>
              {rows.map((row) => <option key={row.stateName} value={row.stateName}>{row.stateName}</option>)}
            </select>
          </div>
          <div className="fleet-control fleet-control--ratio">
            <label htmlFor="fleet-target">Hypothetical target BEVs per charging point</label>
            <input id="fleet-target" type="number" min="0" step="any" inputMode="decimal" value={targetInput} placeholder="10" aria-describedby={inputError ? 'fleet-target-help fleet-target-error' : 'fleet-target-help'} aria-invalid={inputError ? true : undefined} onChange={(event) => setTargetInput(event.currentTarget.value)} />
            <small id="fleet-target-help">Optional user input · enter a positive value to calculate.</small>
          </div>
          <button type="button" className="button fleet-reset" onClick={resetScenario}><RotateCcw size={14} aria-hidden="true" /> Reset scenario</button>
        </div>
        {inputError && <p id="fleet-target-error" className="fleet-input-message fleet-input-message--error" role="alert">{inputError}</p>}
        {!inputError && !targetInput.trim() && <p className="fleet-input-message">No scenario is calculated until a positive target is entered. The placeholder is an example, not a default threshold.</p>}
        {scenarioError && <p className="fleet-input-message fleet-input-message--error" role="alert">{scenarioError}</p>}

        {scenarioResult && targetRatio !== null && (
          <>
            <section className="kpi-grid kpi-grid--four fleet-scenario-kpis" aria-label="Scenario key performance indicators">
              <KpiCard label="Current charging points" value={formatCount(scenarioResult.currentChargingPoints)} detail="Selected scope · BNetzA point slots" icon={Plug} tone="teal" />
              <KpiCard label="Hypothetical target ratio" value={formatRatio(targetRatio)} detail="User-selected BEVs per point" icon={Gauge} tone="gold" supplementary="Not an official standard" />
              <KpiCard label="Additional points" value={formatCount(scenarioResult.additionalPoints)} detail="Sum of state-level MAX(0, target − existing)" icon={Zap} tone="blue" supplementary="Scenario only" />
              <KpiCard label="Resulting BEVs per point" value={formatRatio(scenarioResult.resultingBevsPerPoint)} detail="Scenario total points · descriptive" icon={Car} tone="navy" />
            </section>

            <div className="dashboard-grid dashboard-grid--fleet-scenario">
              <ChartCard title="Additional Points by State" subtitle={scope === 'ALL' ? 'All 16 states · independently calculated, then summed for the KPI' : `${scope} · independently calculated`} className="chart-card--fleet-ranking" note="Bars show mathematical additional point slots only. Existing points are retained when a state already meets the user-selected ratio.">
                <EChart option={scenarioRankingOption ?? {}} height={394} ariaLabel="Horizontal ranking of calculated additional charging points by state" />
              </ChartCard>
              <ScenarioTable rows={scenarioResult.rows} />
            </div>
          </>
        )}
      </section>

      <section className="methodology-note fleet-methodology" aria-label="Report 04 methodology and limitations">
        <Wrench size={16} aria-hidden="true" />
        <div>
          <p><strong>Scenario outputs represent mathematical changes needed to meet a user-selected BEV-to-point ratio. They are not verified infrastructure shortages or investment recommendations.</strong></p>
          <ul className="fleet-limitations">
            <li>BEV registrations are registered stock and do not equal charging demand.</li>
            <li>Private and workplace charging are not covered adequately by this public-register comparison.</li>
            <li>Charger utilization, accessibility, reliability, energy delivered and grid constraints are not modeled.</li>
            <li>BNetzA represents a published register snapshot, not guaranteed complete infrastructure coverage.</li>
            <li>KBA stock is dated 1 July 2026 and BNetzA points are dated 30 September 2026; the reference dates differ by 91 days.</li>
            <li>No official adequacy threshold has been established for this simulator. Higher ratios are not labelled as a need or shortage.</li>
          </ul>
        </div>
      </section>
      <div className="fleet-footer-note"><Zap size={14} aria-hidden="true" /> Charging-point slots are used throughout; equipment records and physical stations are not substituted for the validated point denominator.</div>
    </div>
  )
}
