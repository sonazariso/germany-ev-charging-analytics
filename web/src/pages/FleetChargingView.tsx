import { useMemo, useState, type KeyboardEvent } from 'react'
import { ArrowDownWideNarrow, ArrowUpWideNarrow, Car, Gauge, Info, Plug, RotateCcw, Table2 } from 'lucide-react'
import { ChartCard } from '../components/ChartCard'
import { EChart } from '../components/EChart'
import { KpiCard } from '../components/KpiCard'
import { SourceDates } from '../components/SourceDates'
import { StateSelectionBanner } from '../components/StateSelectionBanner'
import { formatCount, formatExactDate, formatPercent, formatRatio, formatRatioExact, formatSignedPercentagePoints } from '../data/format'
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
  bevSharePct: number
  chargingPointSharePct: number
  shareDifferencePp: number
  fastPointSharePct: number
  bevPenetrationPct: number
  kbaReferenceDate: string
  bnetzaReferenceDate: string
}

type RegionalSortKey = 'stateName' | 'bevStock' | 'chargingPoints' | 'bevSharePct' | 'chargingPointSharePct' | 'shareDifferencePp' | 'bevsPerPoint' | 'fastPointSharePct' | 'bevPenetrationPct'
type SortDirection = 'asc' | 'desc'
type ChartMetric = 'shareDifference' | 'bevsPerPoint'

const regionalSortLabels: Array<{ key: RegionalSortKey; label: string }> = [
  { key: 'stateName', label: 'Federal State' },
  { key: 'bevStock', label: 'BEV Stock' },
  { key: 'chargingPoints', label: 'Charging Points' },
  { key: 'bevSharePct', label: 'BEV Share' },
  { key: 'chargingPointSharePct', label: 'Point Share' },
  { key: 'shareDifferencePp', label: 'Difference (pp)' },
  { key: 'bevsPerPoint', label: 'BEVs per Point' },
  { key: 'fastPointSharePct', label: 'Fast-point Share' },
  { key: 'bevPenetrationPct', label: 'BEV Penetration' },
]

function buildFleetRows(data: DashboardData): FleetRow[] {
  const chargingByState = new Map(data.stateCharging.map((row) => [row.stateName, row]))
  const baseRows = data.stateComparison.map((comparison) => {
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

  const totalBevStock = baseRows.reduce((sum, row) => sum + row.bevStock, 0)
  const totalChargingPoints = baseRows.reduce((sum, row) => sum + row.chargingPoints, 0)

  return baseRows.map((row) => {
    const bevSharePct = (row.bevStock / totalBevStock) * 100
    const chargingPointSharePct = (row.chargingPoints / totalChargingPoints) * 100
    return {
      ...row,
      bevSharePct,
      chargingPointSharePct,
      shareDifferencePp: bevSharePct - chargingPointSharePct,
    }
  })
}

function regionalSortValue(row: FleetRow, key: RegionalSortKey): number | string {
  if (key === 'stateName') return row.stateName
  return row[key]
}

function chartValue(row: FleetRow, metric: ChartMetric) {
  return metric === 'shareDifference' ? row.shareDifferencePp : row.bevsPerPoint
}

function buildRegionalRankingOption(rows: FleetRow[], selectedState: string | null, metric: ChartMetric) {
  const isShareDifference = metric === 'shareDifference'
  const rankedRows = [...rows].sort((left, right) => chartValue(right, metric) - chartValue(left, metric) || left.stateName.localeCompare(right.stateName))
  const maxAbsValue = Math.max(...rows.map((row) => Math.abs(chartValue(row, metric))), 0)
  const shareAxisExtent = Math.max(0.5, Math.ceil(maxAbsValue * 1.2 * 10) / 10)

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
        if (!row) return ''
        const metricValue = isShareDifference
          ? formatSignedPercentagePoints(row.shareDifferencePp)
          : formatRatioExact(row.bevsPerPoint)
        const metricName = isShareDifference ? 'Share difference' : 'BEVs per point'
        return `<div class="tooltip-date">${row.stateName}</div><div class="tooltip-row"><span>BEV stock</span><strong>${formatCount(row.bevStock)}</strong></div><div class="tooltip-row"><span>Charging points</span><strong>${formatCount(row.chargingPoints)}</strong></div><div class="tooltip-row"><span>BEV share</span><strong>${formatPercent(row.bevSharePct, 4)}</strong></div><div class="tooltip-row"><span>Point share</span><strong>${formatPercent(row.chargingPointSharePct, 4)}</strong></div><div class="tooltip-row"><span>${metricName}</span><strong>${metricValue}</strong></div><div class="tooltip-row"><span>KBA date</span><strong>${formatExactDate(row.kbaReferenceDate)}</strong></div><div class="tooltip-row"><span>BNetzA date</span><strong>${formatExactDate(row.bnetzaReferenceDate)}</strong></div>`
      },
    },
    grid: { left: 170, right: 82, top: 8, bottom: 30 },
    xAxis: {
      type: 'value',
      min: isShareDifference ? -shareAxisExtent : 0,
      ...(isShareDifference ? { max: shareAxisExtent } : {}),
      axisLine: { lineStyle: { color: colors.grid } },
      axisTick: { show: false },
      axisLabel: { color: colors.axis, fontSize: 10, formatter: (value: number) => isShareDifference ? formatSignedPercentagePoints(value, 1) : formatRatio(value) },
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
      data: rankedRows.map((row) => {
        const value = chartValue(row, metric)
        const selected = row.stateName === selectedState
        const baseColor = isShareDifference
          ? value >= 0 ? colors.mediumForest : colors.sage
          : colors.sage
        return {
          name: row.stateName,
          value,
          itemStyle: {
            color: selected ? colors.deepForest : baseColor,
            opacity: selectedState === null || selected ? 1 : 0.3,
            borderRadius: isShareDifference
              ? value >= 0 ? [0, 4, 4, 0] : [4, 0, 0, 4]
              : [0, 4, 4, 0],
          },
        }
      }),
      label: {
        show: true,
        position: (params: Record<string, unknown>) => Number(params.value) < 0 ? 'left' : 'right',
        distance: 7,
        color: colors.deepForest,
        fontSize: 10,
        fontWeight: 750,
        formatter: (params: Record<string, unknown>) => isShareDifference
          ? formatSignedPercentagePoints(Number(params.value))
          : formatRatio(Number(params.value)),
      },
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
  const [sortKey, setSortKey] = useState<RegionalSortKey>('shareDifferencePp')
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
      note="Shares use the 16-state totals. The percentage-point difference is BEV share minus charging-point share; it is descriptive and not a shortage or surplus measure."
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
                <td>{formatPercent(row.bevSharePct, 2)}</td>
                <td>{formatPercent(row.chargingPointSharePct, 2)}</td>
                <td><span className="metric-emphasis metric-emphasis--navy">{formatSignedPercentagePoints(row.shareDifferencePp)}</span></td>
                <td>{formatRatio(row.bevsPerPoint)}</td>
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

function ChartMetricToggle({ metric, onChange }: { metric: ChartMetric; onChange: (metric: ChartMetric) => void }) {
  return (
    <div className="fleet-chart-toggle" role="group" aria-label="Chart metric">
      <button type="button" className={metric === 'shareDifference' ? 'is-selected' : ''} aria-pressed={metric === 'shareDifference'} onClick={() => onChange('shareDifference')}>BEV share − point share</button>
      <button type="button" className={metric === 'bevsPerPoint' ? 'is-selected' : ''} aria-pressed={metric === 'bevsPerPoint'} onClick={() => onChange('bevsPerPoint')}>BEVs per point</button>
    </div>
  )
}

export function FleetChargingView({ data }: FleetChargingViewProps) {
  const rows = useMemo(() => buildFleetRows(data), [data])
  const [selectedState, setSelectedState] = useState<string | null>(null)
  const [chartMetric, setChartMetric] = useState<ChartMetric>('shareDifference')

  const totals = useMemo(() => ({
    bevStock: rows.reduce((sum, row) => sum + row.bevStock, 0),
    chargingPoints: rows.reduce((sum, row) => sum + row.chargingPoints, 0),
  }), [rows])
  const kbaDate = formatExactDate(data.meta.sourceDates.kba)
  const bnetzaDate = formatExactDate(data.meta.sourceDates.bnetza)
  const weightedBevsPerPoint = totals.bevStock / totals.chargingPoints
  const regionalRankingOption = useMemo(() => buildRegionalRankingOption(rows, selectedState, chartMetric), [rows, selectedState, chartMetric])

  const selectStateFromParams = (params: Record<string, unknown>) => {
    const stateName = typeof params.name === 'string' ? params.name : null
    if (stateName && rows.some((row) => row.stateName === stateName)) setSelectedState((current) => current === stateName ? null : stateName)
  }

  const chartTitle = chartMetric === 'shareDifference'
    ? 'BEV Share Minus Charging-Point Share by State'
    : 'BEVs per Charging Point by State'
  const chartSubtitle = chartMetric === 'shareDifference'
    ? 'Diverging bars · percentage-point difference · zero baseline'
    : 'Context ratio · descending ranking · zero baseline'
  const chartAriaLabel = chartMetric === 'shareDifference'
    ? 'Diverging bar chart of each state’s BEV share minus its charging-point share in percentage points'
    : 'Horizontal ranking of BEVs per published charging point across all 16 German federal states'

  return (
    <div className="page page--fleet-charging">
      <div className="page-heading">
        <div>
          <p className="eyebrow">Report 04 · Observed regional distribution</p>
          <h1>EV Fleet &amp; Charging Regional Distribution</h1>
          <p className="page-heading__lede">A descriptive 16-state comparison of registered BEV stock and published charging-point slots, with both source dates retained.</p>
        </div>
        <SourceDates bnetza={data.meta.sourceDates.bnetza} kba={data.meta.sourceDates.kba} />
      </div>

      <section aria-labelledby="fleet-comparison-title">
        <div className="section-heading fleet-section-heading">
          <div><p className="eyebrow">04 · Status-only view</p><h2 id="fleet-comparison-title">Observed Regional Distribution</h2></div>
          <span className="section-heading__note">16 named Bundesländer · descriptive only · no map</span>
        </div>

        <section className="kpi-grid kpi-grid--three fleet-kpi-grid" aria-label="Sixteen-state observed fleet and charging key performance indicators">
          <KpiCard label="BEV stock" value={formatCount(totals.bevStock)} detail={`KBA registered passenger cars · ${kbaDate}`} icon={Car} tone="navy" supplementary="16-state scope only" />
          <KpiCard label="Charging points" value={formatCount(totals.chargingPoints)} detail={`BNetzA published point slots · ${bnetzaDate}`} icon={Plug} tone="teal" supplementary="All 16 state rows summed" />
          <KpiCard label="BEVs per point" value={formatRatio(weightedBevsPerPoint)} detail="CONTEXT_ONLY · cross-snapshot descriptive ratio" icon={Gauge} tone="gold" supplementary="91-day source-date gap" />
        </section>

        <StateSelectionBanner stateName={selectedState} onClear={() => setSelectedState(null)} />

        <div className="dashboard-grid dashboard-grid--fleet-comparison">
          <ChartCard title={chartTitle} subtitle={chartSubtitle} className="chart-card--fleet-ranking" actions={<ChartMetricToggle metric={chartMetric} onChange={setChartMetric} />} note={chartMetric === 'shareDifference' ? 'Difference = state BEV share minus state charging-point share. Positive or negative values describe composition only; they do not prove shortages or surpluses.' : 'BEVs per point is CONTEXT_ONLY: KBA stock and BNetzA points are 91 days apart, and the ratio is not an adequacy indicator.'}>
            <EChart option={regionalRankingOption} height={394} ariaLabel={chartAriaLabel} onEvents={{ click: selectStateFromParams }} />
          </ChartCard>
          <RegionalTable rows={rows} selectedState={selectedState} onSelect={(stateName) => setSelectedState((current) => current === stateName ? null : stateName)} onClear={() => setSelectedState(null)} />
        </div>
      </section>

      <section className="fleet-methodology" aria-labelledby="fleet-methodology-title">
        <div className="methodology-note fleet-methodology__visible">
          <Info size={16} aria-hidden="true" />
          <p><strong>Limitation:</strong> This descriptive cross-snapshot comparison does not measure charging demand or prove infrastructure shortages or surpluses.</p>
        </div>
        <details className="fleet-methodology__details">
          <summary id="fleet-methodology-title">Methodology &amp; Data Limitations</summary>
          <div className="fleet-methodology__content">
            <p>BEV share is each state’s registered BEV stock divided by the validated 16-state total. Charging-point share is each state’s published point slots divided by the validated 16-state point total. The chart difference is BEV share minus charging-point share, expressed in percentage points. The alternative ratio is BEV stock divided by charging-point slots.</p>
            <ul className="fleet-limitations">
              <li>The comparison uses KBA registered BEV stock dated 1 July 2026 and BNetzA published charging points dated 30 September 2026, a 91-day gap.</li>
              <li>Registered BEVs do not equal charging demand; private and workplace charging are not represented adequately by this public-register comparison.</li>
              <li>The BNetzA register is a published snapshot, not a guaranteed complete inventory. Point slots are not equipment records, connectors, availability, utilization, energy delivered or grid capacity.</li>
              <li>The share difference and BEVs-per-point ratio are descriptive context measures. Neither supports an adequacy, shortage, surplus, investment or causal claim.</li>
            </ul>
          </div>
        </details>
      </section>
    </div>
  )
}
