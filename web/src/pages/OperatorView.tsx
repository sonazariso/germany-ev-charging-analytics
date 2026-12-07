import { useMemo, useState, type KeyboardEvent } from 'react'
import { ArrowDownWideNarrow, ArrowUpWideNarrow, Building2, Gauge, Info, Plug, RotateCcw, Search, ShieldCheck, Table2, UsersRound, Zap } from 'lucide-react'
import { ChartCard } from '../components/ChartCard'
import { EChart } from '../components/EChart'
import { KpiCard } from '../components/KpiCard'
import { SourceDates } from '../components/SourceDates'
import { formatCount, formatExactDate, formatPercent } from '../data/format'
import { colors, chartTextStyle } from '../data/theme'
import type { DashboardData, OperatorCharging } from '../data/types'

interface OperatorViewProps {
  data: DashboardData
}

interface OperatorSummary {
  operatorLabel: string
  privacyStatus: OperatorCharging['operatorPrivacyStatus']
  equipmentCount: number
  chargingPointCount: number
  normalChargingPointCount: number
  fastChargingPointCount: number
  stateCount: number
  stateNames: string[]
}

type SortKey = 'operatorLabel' | 'equipmentCount' | 'chargingPointCount' | 'equipmentSharePct' | 'chargingPointSharePct' | 'fastPointSharePct' | 'stateCount'
type SortDirection = 'asc' | 'desc'
type ChartMetric = 'equipmentSharePct' | 'chargingPointSharePct'

const WITHHELD_LABEL = 'Withheld individual operators'
const PUBLISHED_STATUS = 'PUBLISHED_LABEL'

const sortLabels: Array<{ key: SortKey; label: string }> = [
  { key: 'operatorLabel', label: 'Operator label' },
  { key: 'equipmentCount', label: 'Equipment' },
  { key: 'equipmentSharePct', label: 'Equipment share' },
  { key: 'chargingPointCount', label: 'Charging points' },
  { key: 'chargingPointSharePct', label: 'Point share' },
  { key: 'fastPointSharePct', label: 'Fast-point share' },
  { key: 'stateCount', label: 'Federal states' },
]

function operatorKey(operatorLabel: string, privacyStatus: OperatorCharging['operatorPrivacyStatus']) {
  return `${privacyStatus}|${operatorLabel}`
}

function aggregateOperatorRows(rows: OperatorCharging[]): OperatorSummary[] {
  const grouped = new Map<string, OperatorSummary & { states: Set<string> }>()
  for (const row of rows) {
    const key = operatorKey(row.operatorLabel, row.operatorPrivacyStatus)
    const current = grouped.get(key) ?? {
      operatorLabel: row.operatorLabel,
      privacyStatus: row.operatorPrivacyStatus,
      equipmentCount: 0,
      chargingPointCount: 0,
      normalChargingPointCount: 0,
      fastChargingPointCount: 0,
      stateCount: 0,
      stateNames: [],
      states: new Set<string>(),
    }
    current.equipmentCount += row.equipmentCount
    current.chargingPointCount += row.chargingPointCount
    current.normalChargingPointCount += row.normalChargingPointCount
    current.fastChargingPointCount += row.fastChargingPointCount
    current.states.add(row.stateName)
    grouped.set(key, current)
  }
  return [...grouped.values()].map(({ states, ...row }) => ({ ...row, stateCount: states.size, stateNames: [...states].sort((left, right) => left.localeCompare(right)) }))
}

function share(numerator: number, denominator: number) {
  return denominator > 0 ? (numerator / denominator) * 100 : 0
}

function buildComparisonOption(rows: OperatorSummary[], equipmentTotal: number, pointTotal: number, selectedKey: string | null, metric: ChartMetric) {
  const ranked = [...rows]
    .filter((row) => row.privacyStatus === PUBLISHED_STATUS)
    .sort((left, right) => {
      const leftValue = metric === 'equipmentSharePct' ? share(left.equipmentCount, equipmentTotal) : share(left.chargingPointCount, pointTotal)
      const rightValue = metric === 'equipmentSharePct' ? share(right.equipmentCount, equipmentTotal) : share(right.chargingPointCount, pointTotal)
      return rightValue - leftValue || left.operatorLabel.localeCompare(right.operatorLabel)
    })
    .slice(0, 10)
    .reverse()
  const value = (row: OperatorSummary) => metric === 'equipmentSharePct' ? share(row.equipmentCount, equipmentTotal) : share(row.chargingPointCount, pointTotal)
  const label = metric === 'equipmentSharePct' ? 'Equipment share' : 'Charging-point share'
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
        const row = rows.find((item) => item.operatorLabel === String(point?.name ?? ''))
        return row ? `<div class="tooltip-date">${row.operatorLabel}</div><div class="tooltip-row"><span>Equipment</span><strong>${formatCount(row.equipmentCount)}</strong></div><div class="tooltip-row"><span>Charging points</span><strong>${formatCount(row.chargingPointCount)}</strong></div><div class="tooltip-row"><span>${label}</span><strong>${formatPercent(value(row), 2)}</strong></div>` : ''
      },
    },
    grid: { left: 212, right: 70, top: 12, bottom: 28 },
    xAxis: { type: 'value', min: 0, axisLine: { lineStyle: { color: colors.grid } }, axisTick: { show: false }, axisLabel: { color: colors.axis, fontSize: 10, formatter: (number: number) => `${number}%` }, splitLine: { lineStyle: { color: colors.grid } } },
    yAxis: { type: 'category', inverse: true, data: ranked.map((row) => row.operatorLabel), axisLine: { show: false }, axisTick: { show: false }, axisLabel: { color: colors.muted, fontSize: 9, width: 202, overflow: 'truncate' } },
    series: [{
      name: label,
      type: 'bar',
      barWidth: 16,
      data: ranked.map((row) => ({ name: row.operatorLabel, value: value(row), itemStyle: { color: operatorKey(row.operatorLabel, row.privacyStatus) === selectedKey ? colors.deepForest : colors.sage, borderRadius: [0, 4, 4, 0] } })),
      label: { show: true, position: 'right', color: colors.deepForest, fontSize: 9, formatter: (params: Record<string, unknown>) => formatPercent(Number(params.value), 2) },
    }],
  }
}

function buildCompositionOption(rows: OperatorSummary[], selectedKey: string | null) {
  const ranked = [...rows]
    .filter((row) => row.privacyStatus === PUBLISHED_STATUS)
    .sort((left, right) => right.chargingPointCount - left.chargingPointCount || left.operatorLabel.localeCompare(right.operatorLabel))
    .slice(0, 10)
    .reverse()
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
        const points = Array.isArray(params) ? params as Array<Record<string, unknown>> : []
        const row = rows.find((item) => item.operatorLabel === String(points[0]?.name ?? ''))
        if (!row) return ''
        return `<div class="tooltip-date">${row.operatorLabel}</div><div class="tooltip-row"><span>Normal points</span><strong>${formatCount(row.normalChargingPointCount)}</strong></div><div class="tooltip-row"><span>Fast points</span><strong>${formatCount(row.fastChargingPointCount)}</strong></div><div class="tooltip-row"><span>Fast share</span><strong>${formatPercent(share(row.fastChargingPointCount, row.chargingPointCount), 2)}</strong></div>`
      },
    },
    legend: { top: 0, right: 4, itemWidth: 12, itemHeight: 8, textStyle: { color: colors.muted, fontSize: 9 } },
    grid: { left: 212, right: 28, top: 32, bottom: 28 },
    xAxis: { type: 'value', min: 0, axisLine: { lineStyle: { color: colors.grid } }, axisTick: { show: false }, axisLabel: { color: colors.axis, fontSize: 10 }, splitLine: { lineStyle: { color: colors.grid } } },
    yAxis: { type: 'category', inverse: true, data: ranked.map((row) => row.operatorLabel), axisLine: { show: false }, axisTick: { show: false }, axisLabel: { color: colors.muted, fontSize: 9, width: 202, overflow: 'truncate' } },
    series: [
      { name: 'Normal ≤22 kW', type: 'bar', stack: 'points', barWidth: 16, itemStyle: { color: colors.sage }, data: ranked.map((row) => ({ name: row.operatorLabel, value: row.normalChargingPointCount, itemStyle: { opacity: selectedKey === null || operatorKey(row.operatorLabel, row.privacyStatus) === selectedKey ? 1 : 0.28 } })) },
      { name: 'Fast >22 kW', type: 'bar', stack: 'points', barWidth: 16, itemStyle: { color: colors.olive }, data: ranked.map((row) => ({ name: row.operatorLabel, value: row.fastChargingPointCount, itemStyle: { opacity: selectedKey === null || operatorKey(row.operatorLabel, row.privacyStatus) === selectedKey ? 1 : 0.28 } })) },
    ],
  }
}

function buildStateOption(rows: OperatorCharging[], selectedOperatorKey: string | null) {
  const byState = new Map<string, { equipmentCount: number; chargingPointCount: number }>()
  for (const row of rows) {
    if (selectedOperatorKey && operatorKey(row.operatorLabel, row.operatorPrivacyStatus) !== selectedOperatorKey) continue
    const current = byState.get(row.stateName) ?? { equipmentCount: 0, chargingPointCount: 0 }
    current.equipmentCount += row.equipmentCount
    current.chargingPointCount += row.chargingPointCount
    byState.set(row.stateName, current)
  }
  const stateRows = [...byState.entries()].sort((left, right) => right[1].chargingPointCount - left[1].chargingPointCount || left[0].localeCompare(right[0]))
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
        const row = stateRows.find(([state]) => state === String(point?.name ?? ''))
        return row ? `<div class="tooltip-date">${row[0]}</div><div class="tooltip-row"><span>Charging points</span><strong>${formatCount(row[1].chargingPointCount)}</strong></div><div class="tooltip-row"><span>Equipment</span><strong>${formatCount(row[1].equipmentCount)}</strong></div>` : ''
      },
    },
    grid: { left: 164, right: 66, top: 12, bottom: 28 },
    xAxis: { type: 'value', min: 0, axisLine: { lineStyle: { color: colors.grid } }, axisTick: { show: false }, axisLabel: { color: colors.axis, fontSize: 10 }, splitLine: { lineStyle: { color: colors.grid } } },
    yAxis: { type: 'category', inverse: true, data: stateRows.map(([state]) => state), axisLine: { show: false }, axisTick: { show: false }, axisLabel: { color: colors.muted, fontSize: 9, width: 154, overflow: 'truncate' } },
    series: [{ name: 'Charging points', type: 'bar', barWidth: 14, data: stateRows.map(([state, row]) => ({ name: state, value: row.chargingPointCount, itemStyle: { color: colors.mediumForest, borderRadius: [0, 4, 4, 0] } })), label: { show: true, position: 'right', color: colors.deepForest, fontSize: 9, formatter: (params: Record<string, unknown>) => formatCount(Number(params.value)) } }],
  }
}

function sortValue(row: OperatorSummary, key: SortKey, equipmentTotal: number, pointTotal: number): number | string {
  if (key === 'operatorLabel') return row.operatorLabel
  if (key === 'equipmentSharePct') return share(row.equipmentCount, equipmentTotal)
  if (key === 'chargingPointSharePct') return share(row.chargingPointCount, pointTotal)
  if (key === 'fastPointSharePct') return share(row.fastChargingPointCount, row.chargingPointCount)
  return row[key]
}

function SortHeader({ label, sortKey, activeKey, direction, onSort }: { label: string; sortKey: SortKey; activeKey: SortKey; direction: SortDirection; onSort: (key: SortKey) => void }) {
  const active = activeKey === sortKey
  return <button type="button" className="operator-table__sort" onClick={() => onSort(sortKey)} aria-label={`Sort by ${label} ${active && direction === 'desc' ? 'ascending' : 'descending'}`}><span>{label}</span>{active ? (direction === 'desc' ? <ArrowDownWideNarrow size={12} aria-hidden="true" /> : <ArrowUpWideNarrow size={12} aria-hidden="true" />) : <span className="operator-table__sort-placeholder" aria-hidden="true" />}</button>
}

export function OperatorView({ data }: OperatorViewProps) {
  const [selectedOperatorKey, setSelectedOperatorKey] = useState<string | null>(null)
  const [selectedState, setSelectedState] = useState<string>('all')
  const [searchTerm, setSearchTerm] = useState('')
  const [chartMetric, setChartMetric] = useState<ChartMetric>('equipmentSharePct')
  const [sortKey, setSortKey] = useState<SortKey>('equipmentCount')
  const [sortDirection, setSortDirection] = useState<SortDirection>('desc')

  const scopedRows = useMemo(() => selectedState === 'all' ? data.operators : data.operators.filter((row) => row.stateName === selectedState), [data.operators, selectedState])
  const summaries = useMemo(() => aggregateOperatorRows(scopedRows), [scopedRows])
  const totals = useMemo(() => ({
    equipmentCount: summaries.reduce((sum, row) => sum + row.equipmentCount, 0),
    chargingPointCount: summaries.reduce((sum, row) => sum + row.chargingPointCount, 0),
  }), [summaries])
  const visibleRows = useMemo(() => summaries.filter((row) => row.operatorLabel.toLocaleLowerCase().includes(searchTerm.toLocaleLowerCase())), [summaries, searchTerm])
  const tableRows = useMemo(() => [...visibleRows].sort((left, right) => {
    const leftValue = sortValue(left, sortKey, totals.equipmentCount, totals.chargingPointCount)
    const rightValue = sortValue(right, sortKey, totals.equipmentCount, totals.chargingPointCount)
    const comparison = typeof leftValue === 'string' && typeof rightValue === 'string' ? leftValue.localeCompare(rightValue) : Number(leftValue) - Number(rightValue)
    return (sortDirection === 'desc' ? -comparison : comparison) || left.operatorLabel.localeCompare(right.operatorLabel)
  }), [visibleRows, sortKey, sortDirection, totals])
  const selectedSummary = summaries.find((row) => operatorKey(row.operatorLabel, row.privacyStatus) === selectedOperatorKey)
  const publicRows = summaries.filter((row) => row.privacyStatus === PUBLISHED_STATUS)
  const topTenRows = [...publicRows].sort((left, right) => right.equipmentCount - left.equipmentCount || left.operatorLabel.localeCompare(right.operatorLabel)).slice(0, 10)
  const topTenEquipmentConcentration = share(topTenRows.reduce((sum, row) => sum + row.equipmentCount, 0), totals.equipmentCount)
  const topTenPointConcentration = share([...publicRows].sort((left, right) => right.chargingPointCount - left.chargingPointCount || left.operatorLabel.localeCompare(right.operatorLabel)).slice(0, 10).reduce((sum, row) => sum + row.chargingPointCount, 0), totals.chargingPointCount)
  const operatorOptions = [...summaries].sort((left, right) => left.operatorLabel.localeCompare(right.operatorLabel))
  const comparisonOption = useMemo(() => buildComparisonOption(summaries, totals.equipmentCount, totals.chargingPointCount, selectedOperatorKey, chartMetric), [summaries, totals, selectedOperatorKey, chartMetric])
  const compositionOption = useMemo(() => buildCompositionOption(summaries, selectedOperatorKey), [summaries, selectedOperatorKey])
  const stateRowsForChart = selectedState === 'all' ? data.operators : data.operators.filter((row) => row.stateName === selectedState)
  const stateOption = useMemo(() => buildStateOption(stateRowsForChart, selectedOperatorKey), [stateRowsForChart, selectedOperatorKey])

  const handleSort = (nextKey: SortKey) => {
    if (nextKey === sortKey) setSortDirection((current) => current === 'desc' ? 'asc' : 'desc')
    else {
      setSortKey(nextKey)
      setSortDirection(nextKey === 'operatorLabel' ? 'asc' : 'desc')
    }
  }

  const resetControls = () => {
    setSelectedOperatorKey(null)
    setSelectedState('all')
    setSearchTerm('')
    setSortKey('equipmentCount')
    setSortDirection('desc')
  }

  const handleStateChange = (nextState: string) => {
    setSelectedState(nextState)
    if (selectedOperatorKey && nextState !== 'all' && !data.operators.some((row) => row.stateName === nextState && operatorKey(row.operatorLabel, row.operatorPrivacyStatus) === selectedOperatorKey)) {
      setSelectedOperatorKey(null)
    }
  }

  const selectedStateLabel = selectedState === 'all' ? 'Germany · all 16 federal states' : selectedState
  const selectedOperatorLabel = selectedSummary?.operatorLabel ?? 'all operator buckets'
  const stateCount = new Set(scopedRows.map((row) => row.stateName)).size

  return (
    <div className="page page--operators">
      <div className="page-heading">
        <div>
          <p className="eyebrow">Report 07 · Published-register landscape</p>
          <h1>Charging Operator Landscape</h1>
          <p className="page-heading__lede">A privacy-safe view of exact raw operator labels in the published BNetzA register. Labels are not unique legal entities, and concentration is register share only.</p>
        </div>
        <SourceDates bnetza={data.meta.sourceDates.bnetza} />
      </div>

      <section className="operator-intro" aria-label="Operator privacy boundary">
        <ShieldCheck size={19} aria-hidden="true" />
        <div><strong>Privacy-safe public extract.</strong><p>Personal and uncertain operator identities are grouped as <strong>{WITHHELD_LABEL}</strong>. No source IDs, addresses, coordinates, EVSE IDs, Public Keys or row-level records are published.</p></div>
      </section>

      <section className="kpi-grid kpi-grid--six operator-kpi-grid" aria-label="Charging operator landscape key performance indicators">
        <KpiCard label="Equipment records" value={formatCount(totals.equipmentCount)} detail={`${selectedStateLabel} · BNetzA register`} icon={Plug} tone="navy" />
        <KpiCard label="Charging points" value={formatCount(totals.chargingPointCount)} detail="Populated point slots" icon={Zap} tone="teal" />
        <KpiCard label="Operator buckets" value={formatCount(summaries.length)} detail="Visible labels plus withheld bucket" icon={UsersRound} tone="blue" supplementary="Not legal-entity count" />
        <KpiCard label="Fast point share" value={formatPercent(share(summaries.reduce((sum, row) => sum + row.fastChargingPointCount, 0), totals.chargingPointCount), 2)} detail="Fast points ÷ point slots" icon={Gauge} tone="gold" />
        <KpiCard label="Federal states" value={formatCount(stateCount)} detail="States with registered equipment" icon={Building2} tone="teal" />
        <KpiCard label="Top 10 concentration" value={formatPercent(topTenEquipmentConcentration, 2)} detail="Equipment share within register" icon={UsersRound} tone="navy" supplementary={`${formatPercent(topTenPointConcentration, 2)} of point slots`} />
      </section>

      <div className="operator-controls" aria-label="Operator filters and selectors">
        <label className="operator-control operator-control--operator"><span>Operator selector</span><select value={selectedOperatorKey ?? ''} onChange={(event) => setSelectedOperatorKey(event.target.value || null)}><option value="">All operator buckets</option>{operatorOptions.map((row) => <option key={operatorKey(row.operatorLabel, row.privacyStatus)} value={operatorKey(row.operatorLabel, row.privacyStatus)}>{row.operatorLabel}{row.privacyStatus === 'WITHHELD_INDIVIDUAL_LABELS' ? ' · privacy bucket' : ''}</option>)}</select></label>
        <label className="operator-control"><span>Federal state</span><select value={selectedState} onChange={(event) => handleStateChange(event.target.value)}><option value="all">All 16 federal states</option>{data.stateCharging.map((row) => <option key={row.stateName} value={row.stateName}>{row.stateName}</option>)}</select></label>
        <label className="operator-control operator-control--search"><span>Search table</span><span className="operator-search"><Search size={14} aria-hidden="true" /><input type="search" value={searchTerm} onChange={(event) => setSearchTerm(event.target.value)} placeholder="Search operator labels" /></span></label>
        <button type="button" className="button button--quiet operator-reset" onClick={resetControls}><RotateCcw size={13} aria-hidden="true" /> Reset</button>
      </div>

      {selectedSummary && <div className="operator-selection" aria-label="Selected operator detail"><strong>{selectedOperatorLabel}</strong><span>{selectedSummary.privacyStatus === 'WITHHELD_INDIVIDUAL_LABELS' ? 'privacy bucket' : 'exact raw operator label'}</span><span>{formatCount(selectedSummary.equipmentCount)} equipment · {formatCount(selectedSummary.chargingPointCount)} points · {selectedSummary.stateCount} states</span><button type="button" className="button button--quiet" onClick={() => setSelectedOperatorKey(null)}>Clear operator</button></div>}

      <div className="dashboard-grid dashboard-grid--operator-main">
        <ChartCard title="Operator equipment vs point share" subtitle={`${selectedStateLabel} · top 10 published operator labels · ${chartMetric === 'equipmentSharePct' ? 'equipment share' : 'charging-point share'}`} className="chart-card--operator-ranking" actions={<div className="operator-chart-toggle" role="group" aria-label="Operator ranking metric"><button type="button" className={chartMetric === 'equipmentSharePct' ? 'is-selected' : ''} aria-pressed={chartMetric === 'equipmentSharePct'} onClick={() => setChartMetric('equipmentSharePct')}>Equipment share</button><button type="button" className={chartMetric === 'chargingPointSharePct' ? 'is-selected' : ''} aria-pressed={chartMetric === 'chargingPointSharePct'} onClick={() => setChartMetric('chargingPointSharePct')}>Point share</button></div>} note="Top 10 uses visible exact raw labels. The privacy bucket is excluded from the named ranking; all denominator totals still include its reconciled records.">
          <EChart option={comparisonOption} height={390} ariaLabel="Horizontal ranking of top published operator labels by registered equipment or charging-point share" />
        </ChartCard>
        <ChartCard title="Normal vs fast charging composition" subtitle="Top 10 published operator labels · point-slot counts" className="chart-card--operator-composition" note="Fast means maximum parsed declared power above 22 kW. Equipment and point slots remain separate grains.">
          <EChart option={compositionOption} height={390} ariaLabel="Stacked horizontal bars comparing normal and fast charging point slots for top operator labels" />
        </ChartCard>
      </div>

      <div className="dashboard-grid dashboard-grid--operator-secondary">
        <ChartCard title="Federal-state distribution" subtitle={`${selectedOperatorKey ? selectedOperatorLabel : 'All operator buckets'} · charging points by state`} className="chart-card--operator-state" note="State totals are descriptive distributions within the published BNetzA register; they do not represent market coverage or demand.">
          <EChart option={stateOption} height={410} ariaLabel="Horizontal bar chart showing charging-point distribution across the German federal states" />
        </ChartCard>
        <ChartCard title="Operator data table" subtitle={`${tableRows.length} of ${summaries.length} operator buckets · ${selectedStateLabel}`} className="chart-card--operator-table" actions={<span className="table-controls"><Table2 size={14} aria-hidden="true" /> Sortable</span>} note="Exact raw labels are displayed only when the privacy screen identifies an organization/legal-form marker. The withheld bucket is not a legal entity.">
          <div className="table-scroll-hint" id="operator-table-hint"><span className="table-scroll-hint__count"><Table2 size={13} aria-hidden="true" /><strong>{tableRows.length} rows</strong></span><span className="table-scroll-hint__direction">Click headings to sort · use search to narrow labels</span></div>
          <div className="table-wrap operator-table-wrap">
            <table className="comparison-table operator-table" aria-describedby="operator-table-hint">
              <thead><tr>{sortLabels.map((item) => <th key={item.key} scope="col" aria-sort={sortKey === item.key ? (sortDirection === 'desc' ? 'descending' : 'ascending') : 'none'}><SortHeader label={item.label} sortKey={item.key} activeKey={sortKey} direction={sortDirection} onSort={handleSort} /></th>)}</tr></thead>
              <tbody>{tableRows.map((row) => {
                const key = operatorKey(row.operatorLabel, row.privacyStatus)
                return <tr key={key} className={selectedOperatorKey === key ? 'is-selected' : ''} tabIndex={0} onClick={() => setSelectedOperatorKey((current) => current === key ? null : key)} onKeyDown={(event: KeyboardEvent<HTMLTableRowElement>) => { if (event.key === 'Enter' || event.key === ' ') { event.preventDefault(); setSelectedOperatorKey((current) => current === key ? null : key) } }}>
                  <th scope="row"><span className="operator-cell"><span className={`operator-cell__marker ${row.privacyStatus === 'WITHHELD_INDIVIDUAL_LABELS' ? 'is-withheld' : ''}`} aria-hidden="true" /><span><strong>{row.operatorLabel}</strong><small>{row.privacyStatus === 'WITHHELD_INDIVIDUAL_LABELS' ? 'Privacy-suppressed aggregate' : 'Exact raw label · not a legal-entity assertion'}</small></span></span></th>
                  <td>{formatCount(row.equipmentCount)}</td>
                  <td>{formatPercent(share(row.equipmentCount, totals.equipmentCount), 2)}</td>
                  <td>{formatCount(row.chargingPointCount)}</td>
                  <td>{formatPercent(share(row.chargingPointCount, totals.chargingPointCount), 2)}</td>
                  <td><span className="metric-emphasis metric-emphasis--navy">{formatPercent(share(row.fastChargingPointCount, row.chargingPointCount), 2)}</span></td>
                  <td>{formatCount(row.stateCount)}</td>
                </tr>
              })}</tbody>
            </table>
          </div>
        </ChartCard>
      </div>

      <section className="methodology-note operator-methodology" aria-label="Report 07 methodology note">
        <Info size={16} aria-hidden="true" />
        <p><strong>Method:</strong> equipment share = operator equipment count ÷ 117,662; charging-point share = operator point slots ÷ 211,253; fast share = fast point slots ÷ operator point slots. The grain is exact trimmed raw <strong>Betreiber</strong> label × federal state × BNetzA snapshot date. Similar names are not merged, raw labels are not unique legal entities, and concentration is share within the published BNetzA register—not total German market share. Source date: <strong>{formatExactDate(data.meta.sourceDates.bnetza)}</strong>.</p>
      </section>
    </div>
  )
}
