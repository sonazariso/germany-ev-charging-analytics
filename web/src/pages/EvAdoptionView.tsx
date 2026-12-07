import { useMemo, useState, type KeyboardEvent } from 'react'
import { ArrowDownWideNarrow, ArrowUpWideNarrow, BarChart3, Car, Gauge, Info, RotateCcw, Table2, TrendingUp } from 'lucide-react'
import { ChartCard } from '../components/ChartCard'
import { EChart } from '../components/EChart'
import { KpiCard } from '../components/KpiCard'
import { SourceDates } from '../components/SourceDates'
import { formatCount, formatDateLabel, formatPercent, formatSignedPercentagePoints } from '../data/format'
import { colors, chartTextStyle } from '../data/theme'
import type { DashboardData, EvAdoptionRow } from '../data/types'

interface EvAdoptionViewProps {
  data: DashboardData
}

type QuarterKey = 'jan' | 'apr' | 'jul'
type PeriodKey = 'jan-apr' | 'apr-jul' | 'jan-jul'
type ChangeBasis = 'absolute' | 'percent'
type RankingMetric = 'bevAbsolute' | 'bevPercent' | 'phevAbsolute' | 'phevPercent' | 'penetration' | 'contribution'
type AdoptionSortKey = 'stateName' | 'bevStockEnd' | 'bevChange' | 'bevGrowthPct' | 'phevStockEnd' | 'phevChange' | 'phevGrowthPct' | 'bevPenetrationPct' | 'bevPenetrationChangePp' | 'bevContribution'
type SortDirection = 'asc' | 'desc'

interface AdoptionProfile {
  stateName: string
  jan: EvAdoptionRow
  apr: EvAdoptionRow
  jul: EvAdoptionRow
}

interface PeriodDefinition {
  label: string
  start: QuarterKey
  end: QuarterKey
}

interface PeriodRow {
  stateName: string
  bevStockStart: number
  bevStockEnd: number
  bevChange: number | null
  bevGrowthPct: number | null
  phevStockStart: number
  phevStockEnd: number
  phevChange: number | null
  phevGrowthPct: number | null
  bevPenetrationStart: number
  bevPenetrationEnd: number
  bevPenetrationChangePp: number | null
  bevContribution: number | null
}

const quarterDates: Record<QuarterKey, string> = {
  jan: '2026-01-01',
  apr: '2026-04-01',
  jul: '2026-07-01',
}

const periodDefinitions: Record<PeriodKey, PeriodDefinition> = {
  'jan-apr': { label: 'Jan → Apr 2026', start: 'jan', end: 'apr' },
  'apr-jul': { label: 'Apr → Jul 2026', start: 'apr', end: 'jul' },
  'jan-jul': { label: 'Jan → Jul 2026', start: 'jan', end: 'jul' },
}

function shortPeriodLabel(period: PeriodDefinition) {
  return period.label.replace(' 2026', '')
}

const rankingLabels: Record<RankingMetric, string> = {
  bevAbsolute: 'BEV absolute change',
  bevPercent: 'BEV percentage growth',
  phevAbsolute: 'PHEV absolute change',
  phevPercent: 'PHEV percentage growth',
  penetration: 'BEV penetration change',
  contribution: 'BEV contribution to 16-state change',
}

const sortLabels: Array<{ key: AdoptionSortKey; label: string }> = [
  { key: 'stateName', label: 'Federal State' },
  { key: 'bevStockEnd', label: 'BEV Stock' },
  { key: 'bevChange', label: 'BEV Δ' },
  { key: 'bevGrowthPct', label: 'BEV Growth' },
  { key: 'phevStockEnd', label: 'PHEV Stock' },
  { key: 'phevChange', label: 'PHEV Δ' },
  { key: 'phevGrowthPct', label: 'PHEV Growth' },
  { key: 'bevPenetrationPct', label: 'BEV Penetration' },
  { key: 'bevPenetrationChangePp', label: 'Penetration Δ' },
  { key: 'bevContribution', label: 'Contribution' },
]

const axisLabel = { color: colors.axis, fontSize: 10 }
const splitLine = { lineStyle: { color: colors.grid, width: 1 } }

function safePercentageChange(current: number | null, previous: number | null) {
  if (current === null || previous === null || previous === 0) return null
  return ((current - previous) / previous) * 100
}

function safePercentagePoints(current: number | null, previous: number | null) {
  if (current === null || previous === null) return null
  return current - previous
}

function formatSignedCount(value: number | null) {
  if (value === null) return '—'
  if (value === 0) return '0'
  return `${value > 0 ? '+' : '−'}${formatCount(Math.abs(value))}`
}

function formatSignedPercent(value: number | null, digits = 1) {
  if (value === null) return '—'
  if (value === 0) return '0%'
  return `${value > 0 ? '+' : '−'}${formatPercent(Math.abs(value), digits)}`
}

function formatRankingValue(metric: RankingMetric, value: number | null) {
  if (value === null) return '—'
  if (metric === 'bevAbsolute' || metric === 'phevAbsolute') return formatSignedCount(value)
  if (metric === 'penetration') return formatSignedPercentagePoints(value, 2)
  return formatSignedPercent(value, 1)
}

function buildValueAxisBounds(values: Array<number | null>, positivePadding = 1.12) {
  const finiteValues = values.filter((value): value is number => value !== null && Number.isFinite(value))
  if (finiteValues.length === 0) return { min: 0, max: 1 }

  const minimum = Math.min(...finiteValues)
  const maximum = Math.max(...finiteValues)
  const min = minimum < 0 ? minimum * 1.08 : 0
  const max = maximum > 0 ? maximum * positivePadding : 0
  return min === 0 && max === 0 ? { min: 0, max: 1 } : { min, max }
}

function formatCompactAxis(value: number) {
  if (!Number.isFinite(value)) return ''
  const absolute = Math.abs(value)
  if (absolute >= 1_000_000) return `${(value / 1_000_000).toFixed(absolute >= 10_000_000 ? 0 : 1).replace(/\.0$/, '')}M`
  if (absolute >= 1_000) return `${(value / 1_000).toFixed(absolute >= 100_000 ? 0 : 1).replace(/\.0$/, '')}k`
  return String(value)
}

function formatPercentagePointAxis(value: number) {
  if (!Number.isFinite(value)) return ''
  if (Math.abs(value) < 0.0001) return '0'
  return `${value.toFixed(Math.abs(value) < 10 ? 1 : 0).replace(/\.0$/, '')} pp`
}

function niceAxisInterval(span: number, targetSegments: number) {
  const roughInterval = span / targetSegments
  const exponent = Math.floor(Math.log10(roughInterval))
  const magnitude = 10 ** exponent
  const normalized = roughInterval / magnitude
  const factor = normalized < 1.5 ? 1 : normalized < 2.5 ? 2 : normalized < 4 ? 3 : normalized < 7 ? 5 : 10
  return factor * magnitude
}

function roundAxisNumber(value: number) {
  return Number(value.toFixed(12))
}

function buildMobileValueAxis(values: Array<number | null>, positivePadding = 1.12, targetSegments = 3) {
  const bounds = buildValueAxisBounds(values, positivePadding)
  const span = bounds.max - bounds.min
  if (!Number.isFinite(span) || span <= 0) return { min: 0, max: 1, interval: 0.5 }

  // The interval is explicit because ECharts splitNumber is only an
  // approximate hint. The default gives four labels through 520px; the
  // narrowest band requests two segments and three labels.
  const interval = roundAxisNumber(niceAxisInterval(span, targetSegments))
  const min = bounds.min < 0 ? Math.floor(bounds.min / interval) * interval : 0
  const max = bounds.max > 0 ? Math.ceil(bounds.max / interval) * interval : 0
  return { min: roundAxisNumber(min), max: roundAxisNumber(max), interval }
}

function buildProfiles(rows: EvAdoptionRow[]): AdoptionProfile[] {
  const byKey = new Map(rows.map((row) => [`${row.stateName}|${row.kbaReferenceDate}`, row]))
  const stateNames = [...new Set(rows.map((row) => row.stateName))]
  return stateNames.map((stateName) => ({
    stateName,
    jan: byKey.get(`${stateName}|${quarterDates.jan}`)!,
    apr: byKey.get(`${stateName}|${quarterDates.apr}`)!,
    jul: byKey.get(`${stateName}|${quarterDates.jul}`)!,
  }))
}

function buildPeriodRow(profile: AdoptionProfile, periodKey: PeriodKey): PeriodRow {
  const period = periodDefinitions[periodKey]
  const start = profile[period.start]
  const end = profile[period.end]
  const cumulative = periodKey === 'jan-jul'
  return {
    stateName: profile.stateName,
    bevStockStart: start.bevStock,
    bevStockEnd: end.bevStock,
    bevChange: cumulative ? end.bevStockChangeFromJanuary : end.bevStockChangeFromPrevious,
    bevGrowthPct: cumulative ? end.bevGrowthPctFromJanuary : end.bevGrowthPctFromPrevious,
    phevStockStart: start.phevStock,
    phevStockEnd: end.phevStock,
    phevChange: cumulative ? end.phevStockChangeFromJanuary : end.phevStockChangeFromPrevious,
    phevGrowthPct: cumulative ? end.phevGrowthPctFromJanuary : end.phevGrowthPctFromPrevious,
    bevPenetrationStart: start.bevPenetrationPct,
    bevPenetrationEnd: end.bevPenetrationPct,
    bevPenetrationChangePp: cumulative ? end.bevPenetrationChangePpFromJanuary : end.bevPenetrationChangePpFromPrevious,
    bevContribution: cumulative ? end.bevContributionToSixteenStateChangePctFromJanuary : end.bevContributionToSixteenStateChangePct,
  }
}

function metricValue(row: PeriodRow, metric: RankingMetric): number | null {
  if (metric === 'bevAbsolute') return row.bevChange
  if (metric === 'bevPercent') return row.bevGrowthPct
  if (metric === 'phevAbsolute') return row.phevChange
  if (metric === 'phevPercent') return row.phevGrowthPct
  if (metric === 'penetration') return row.bevPenetrationChangePp
  return row.bevContribution
}

function sortValue(row: PeriodRow, key: AdoptionSortKey): string | number | null {
  if (key === 'stateName') return row.stateName
  if (key === 'bevStockEnd') return row.bevStockEnd
  if (key === 'bevChange') return row.bevChange
  if (key === 'bevGrowthPct') return row.bevGrowthPct
  if (key === 'phevStockEnd') return row.phevStockEnd
  if (key === 'phevChange') return row.phevChange
  if (key === 'phevGrowthPct') return row.phevGrowthPct
  if (key === 'bevPenetrationPct') return row.bevPenetrationEnd
  if (key === 'bevPenetrationChangePp') return row.bevPenetrationChangePp
  return row.bevContribution
}

function SortButton({ label, active, direction, onClick }: { label: string; active: boolean; direction: SortDirection; onClick: () => void }) {
  const Icon = direction === 'asc' ? ArrowUpWideNarrow : ArrowDownWideNarrow
  return <button type="button" className="adoption-table__sort" onClick={onClick} aria-label={`Sort by ${label}`}><span>{label}</span>{active ? <Icon size={12} aria-hidden="true" /> : <span className="adoption-table__sort-placeholder" aria-hidden="true" />}</button>
}

function TrendTooltip(params: unknown) {
  const points = Array.isArray(params) ? params as Array<Record<string, unknown>> : []
  if (points.length === 0) return ''
  const date = typeof points[0].axisValue === 'string' ? points[0].axisValue : ''
  return [
    `<div class="tooltip-date">${formatDateLabel(date)}</div>`,
    ...points.map((point) => `<div class="tooltip-row"><span>${String(point.seriesName)}</span><strong>${formatCount(Number(point.value))}</strong></div>`),
  ].join('')
}

export function EvAdoptionView({ data }: EvAdoptionViewProps) {
  const [selectedState, setSelectedState] = useState<string | null>(null)
  const [selectedPeriod, setSelectedPeriod] = useState<PeriodKey>('jan-jul')
  const [changeBasis, setChangeBasis] = useState<ChangeBasis>('absolute')
  const [rankingMetric, setRankingMetric] = useState<RankingMetric>('bevAbsolute')
  const [sortKey, setSortKey] = useState<AdoptionSortKey>('bevChange')
  const [sortDirection, setSortDirection] = useState<SortDirection>('desc')

  const profiles = useMemo(() => buildProfiles(data.evAdoption), [data.evAdoption])
  const regionalTotals = useMemo(() => {
    return (Object.entries(quarterDates) as Array<[QuarterKey, string]>).map(([quarter, date]) => {
      const rows = profiles.map((profile) => profile[quarter])
      const passengerCarStock = rows.reduce((total, row) => total + row.passengerCarStock, 0)
      const bevStock = rows.reduce((total, row) => total + row.bevStock, 0)
      const phevStock = rows.reduce((total, row) => total + row.phevStock, 0)
      return {
        quarter,
        date,
        passengerCarStock,
        bevStock,
        phevStock,
        bevPenetrationPct: (bevStock / passengerCarStock) * 100,
        phevPenetrationPct: (phevStock / passengerCarStock) * 100,
      }
    })
  }, [profiles])

  const officialTotals = useMemo(() => regionalTotals.map(({ date }) => {
    const historyRow = data.history.find((row) => row.stockDate === date)!
    return {
      date,
      bevStock: historyRow.bevStock,
      phevStock: historyRow.phevStock,
      passengerCarStock: historyRow.passengerCarStock,
    }
  }), [data.history, regionalTotals])

  const periodRows = useMemo(() => profiles.map((profile) => buildPeriodRow(profile, selectedPeriod)), [profiles, selectedPeriod])
  const period = periodDefinitions[selectedPeriod]
  const periodTotals = useMemo(() => {
    const start = regionalTotals.find((row) => row.quarter === period.start)!
    const end = regionalTotals.find((row) => row.quarter === period.end)!
    const bevChange = end.bevStock - start.bevStock
    const phevChange = end.phevStock - start.phevStock
    return {
      bevStockStart: start.bevStock,
      bevStockEnd: end.bevStock,
      bevChange,
      bevGrowthPct: safePercentageChange(end.bevStock, start.bevStock),
      phevStockStart: start.phevStock,
      phevStockEnd: end.phevStock,
      phevChange,
      phevGrowthPct: safePercentageChange(end.phevStock, start.phevStock),
      bevPenetrationStart: start.bevPenetrationPct,
      bevPenetrationEnd: end.bevPenetrationPct,
      bevPenetrationChangePp: safePercentagePoints(end.bevPenetrationPct, start.bevPenetrationPct),
    }
  }, [period, regionalTotals])

  const sortedRows = useMemo(() => [...periodRows].sort((left, right) => {
    const leftValue = sortValue(left, sortKey)
    const rightValue = sortValue(right, sortKey)
    if (leftValue === rightValue) return left.stateName.localeCompare(right.stateName)
    if (leftValue === null) return 1
    if (rightValue === null) return -1
    const comparison = typeof leftValue === 'string' && typeof rightValue === 'string'
      ? leftValue.localeCompare(rightValue)
      : Number(leftValue) - Number(rightValue)
    return sortDirection === 'asc' ? comparison : -comparison
  }), [periodRows, sortDirection, sortKey])

  const selectedProfile = profiles.find((profile) => profile.stateName === selectedState)
  const selectedPeriodRow = selectedState ? periodRows.find((row) => row.stateName === selectedState) : null
  const julyRegional = regionalTotals.find((row) => row.quarter === 'jul')!
  const julyOfficial = officialTotals.find((row) => row.date === quarterDates.jul)!
  const julySonstigeBev = julyOfficial.bevStock - julyRegional.bevStock
  const rankingRows = useMemo(() => [...periodRows].sort((left, right) => {
    const leftValue = metricValue(left, rankingMetric)
    const rightValue = metricValue(right, rankingMetric)
    if (leftValue === null) return 1
    if (rightValue === null) return -1
    return rightValue - leftValue
  }), [periodRows, rankingMetric])

  const quarterOption = useMemo(() => {
    const maxValue = Math.max(...officialTotals.flatMap((row) => [row.bevStock, row.phevStock]))
    return {
      animationDuration: 350,
      textStyle: chartTextStyle,
      color: [colors.deepForest, colors.olive, colors.mediumForest, colors.sage],
      tooltip: { trigger: 'axis', confine: true, axisPointer: { type: 'line', lineStyle: { color: colors.axis, type: 'dashed' } }, backgroundColor: colors.deepForest, borderWidth: 0, textStyle: { color: '#FFFFFF' }, formatter: TrendTooltip },
      legend: { top: 0, right: 0, itemWidth: 12, itemHeight: 8, textStyle: { color: colors.muted, fontSize: 9 } },
      grid: { left: 50, right: 18, top: 34, bottom: 34 },
      xAxis: { type: 'category', data: regionalTotals.map((row) => row.date), axisLine: { lineStyle: { color: colors.grid } }, axisTick: { show: false }, axisLabel: { ...axisLabel, formatter: (value: string) => formatDateLabel(value) } },
      yAxis: { type: 'value', min: 0, max: Math.ceil(maxValue / 500000) * 500000, interval: 500000, axisLine: { show: false }, axisTick: { show: false }, axisLabel: { ...axisLabel, formatter: (value: number) => value === 0 ? '0' : `${(value / 1_000_000).toFixed(1)}M` }, splitLine },
      series: [
        { name: '16-state BEV', type: 'line', smooth: 0.15, showSymbol: true, symbolSize: 7, lineStyle: { width: 2.5 }, data: regionalTotals.map((row) => row.bevStock) },
        { name: '16-state PHEV', type: 'line', smooth: 0.15, showSymbol: true, symbolSize: 7, lineStyle: { width: 2.5 }, data: regionalTotals.map((row) => row.phevStock) },
        { name: 'Deutschland BEV', type: 'line', smooth: 0.15, showSymbol: true, symbolSize: 5, lineStyle: { width: 1.5, type: 'dashed' }, data: officialTotals.map((row) => row.bevStock) },
        { name: 'Deutschland PHEV', type: 'line', smooth: 0.15, showSymbol: true, symbolSize: 5, lineStyle: { width: 1.5, type: 'dashed' }, data: officialTotals.map((row) => row.phevStock) },
      ],
    }
  }, [officialTotals, regionalTotals])

  const changeOption = useMemo(() => {
    const periodKeys: PeriodKey[] = ['jan-apr', 'apr-jul', 'jan-jul']
    const totals = periodKeys.map((key) => {
      const definition = periodDefinitions[key]
      const start = regionalTotals.find((row) => row.quarter === definition.start)!
      const end = regionalTotals.find((row) => row.quarter === definition.end)!
      return {
        key,
        label: shortPeriodLabel(definition),
        bevChange: end.bevStock - start.bevStock,
        phevChange: end.phevStock - start.phevStock,
        bevGrowthPct: safePercentageChange(end.bevStock, start.bevStock),
        phevGrowthPct: safePercentageChange(end.phevStock, start.phevStock),
      }
    })
    const valueFor = (row: typeof totals[number], fuel: 'bev' | 'phev') => changeBasis === 'absolute'
      ? row[fuel === 'bev' ? 'bevChange' : 'phevChange']
      : row[fuel === 'bev' ? 'bevGrowthPct' : 'phevGrowthPct']
    return {
      animationDuration: 300,
      textStyle: chartTextStyle,
      color: [colors.deepForest, colors.olive],
      tooltip: { trigger: 'axis', confine: true, axisPointer: { type: 'shadow' }, backgroundColor: colors.deepForest, borderWidth: 0, textStyle: { color: '#FFFFFF' }, formatter: (params: unknown) => {
        const points = Array.isArray(params) ? params as Array<Record<string, unknown>> : []
        const label = points[0]?.axisValue ?? ''
        return [`<div class="tooltip-date">${String(label)}</div>`, ...points.map((point) => `<div class="tooltip-row"><span>${String(point.seriesName)}</span><strong>${changeBasis === 'absolute' ? formatSignedCount(Number(point.value)) : formatSignedPercent(Number(point.value))}</strong></div>`)].join('')
      } },
      legend: { top: 0, right: 0, itemWidth: 12, itemHeight: 8, textStyle: { color: colors.muted, fontSize: 10 } },
      grid: { left: changeBasis === 'absolute' ? 54 : 46, right: 18, top: 34, bottom: 34 },
      xAxis: { type: 'category', data: totals.map((row) => row.label), axisLine: { lineStyle: { color: colors.grid } }, axisTick: { show: false }, axisLabel: { ...axisLabel, fontSize: 9 } },
      yAxis: { type: 'value', axisLine: { show: false }, axisTick: { show: false }, axisLabel: { ...axisLabel, formatter: (value: number) => changeBasis === 'absolute' ? formatCount(value) : `${value}%` }, splitLine },
      series: [
        { name: 'BEV', type: 'bar', barMaxWidth: 24, data: totals.map((row) => valueFor(row, 'bev')), itemStyle: { borderRadius: [4, 4, 0, 0] }, label: { show: true, position: 'top', color: colors.deepForest, fontSize: 9, formatter: (params: Record<string, unknown>) => changeBasis === 'absolute' ? formatSignedCount(Number(params.value)) : formatSignedPercent(Number(params.value)) } },
        { name: 'PHEV', type: 'bar', barMaxWidth: 24, data: totals.map((row) => valueFor(row, 'phev')), itemStyle: { borderRadius: [4, 4, 0, 0] }, label: { show: true, position: 'top', color: colors.mediumForest, fontSize: 9, formatter: (params: Record<string, unknown>) => changeBasis === 'absolute' ? formatSignedCount(Number(params.value)) : formatSignedPercent(Number(params.value)) } },
      ],
    }
  }, [changeBasis, regionalTotals])

  const rankingOption = useMemo(() => {
    const values = rankingRows.map((row) => metricValue(row, rankingMetric))
    const axisBounds = buildValueAxisBounds(values)
    const mobileAxis = buildMobileValueAxis(values, 1.12, 3)
    const narrowAxis = buildMobileValueAxis(values, 1.12, 2)
    return {
      animationDuration: 300,
      textStyle: chartTextStyle,
      tooltip: { trigger: 'axis', confine: true, axisPointer: { type: 'shadow' }, backgroundColor: colors.deepForest, borderWidth: 0, textStyle: { color: '#FFFFFF' }, formatter: (params: unknown) => {
        const point = Array.isArray(params) ? params[0] as Record<string, unknown> : params as Record<string, unknown>
        const row = rankingRows.find((item) => item.stateName === String(point?.name ?? ''))
        return row ? `<div class="tooltip-date">${row.stateName}</div><div class="tooltip-row"><span>${rankingLabels[rankingMetric]}</span><strong>${formatRankingValue(rankingMetric, metricValue(row, rankingMetric))}</strong></div>` : ''
      } },
      grid: { left: 154, right: 92, top: 12, bottom: 30 },
      xAxis: { type: 'value', min: axisBounds.min, max: axisBounds.max, axisLine: { lineStyle: { color: colors.grid } }, axisTick: { show: false }, axisLabel: { ...axisLabel, formatter: (value: number) => rankingMetric === 'bevAbsolute' || rankingMetric === 'phevAbsolute' ? formatCount(value) : rankingMetric === 'penetration' ? `${value.toFixed(1)} pp` : `${value.toFixed(0)}%` }, splitLine },
      yAxis: { type: 'category', inverse: true, data: rankingRows.map((row) => row.stateName), axisLine: { show: false }, axisTick: { show: false }, axisLabel: { ...axisLabel, width: 145, overflow: 'truncate' } },
      series: [{ name: rankingLabels[rankingMetric], type: 'bar', barWidth: 13, data: rankingRows.map((row) => ({ name: row.stateName, value: metricValue(row, rankingMetric), itemStyle: { color: row.stateName === selectedState ? colors.deepForest : colors.sage, opacity: selectedState === null || row.stateName === selectedState ? 1 : 0.35, borderRadius: [0, 4, 4, 0] } })), label: { show: true, position: 'right', distance: 7, color: colors.deepForest, fontSize: 9, formatter: (params: Record<string, unknown>) => formatRankingValue(rankingMetric, Number(params.value)) } }],
      media: [{
        query: { maxWidth: 520 },
        option: {
          grid: { left: 132, right: 48, top: 12, bottom: 28 },
          xAxis: {
            min: mobileAxis.min,
            max: mobileAxis.max,
            interval: mobileAxis.interval,
            axisLabel: {
              ...axisLabel,
              fontSize: 9,
              margin: 8,
              hideOverlap: true,
              formatter: (value: number) => rankingMetric === 'bevAbsolute' || rankingMetric === 'phevAbsolute'
                ? formatCompactAxis(value)
                : rankingMetric === 'penetration'
                  ? formatPercentagePointAxis(value)
                  : `${value.toFixed(0)}%`,
            },
          },
          yAxis: { axisLabel: { ...axisLabel, fontSize: 10, width: 120, overflow: 'truncate' } },
          series: [{ label: { distance: 4, fontSize: 9 } }],
        },
      }, {
        query: { maxWidth: 360 },
        option: {
          grid: { left: 116, right: 36, top: 12, bottom: 28 },
          xAxis: { min: narrowAxis.min, max: narrowAxis.max, interval: narrowAxis.interval },
          yAxis: { axisLabel: { ...axisLabel, fontSize: 9, width: 104, overflow: 'truncate' } },
        },
      }],
    }
  }, [rankingMetric, rankingRows, selectedState])

  const penetrationOption = useMemo(() => {
    const rows = [...periodRows].sort((left, right) => (right.bevPenetrationChangePp ?? -Infinity) - (left.bevPenetrationChangePp ?? -Infinity))
    const axisBounds = buildValueAxisBounds(rows.map((row) => row.bevPenetrationChangePp), 1.18)
    const mobileAxis = buildMobileValueAxis(rows.map((row) => row.bevPenetrationChangePp), 1.18, 3)
    const narrowAxis = buildMobileValueAxis(rows.map((row) => row.bevPenetrationChangePp), 1.18, 2)
    return {
      animationDuration: 300,
      textStyle: chartTextStyle,
      tooltip: { trigger: 'axis', confine: true, axisPointer: { type: 'shadow' }, backgroundColor: colors.deepForest, borderWidth: 0, textStyle: { color: '#FFFFFF' }, formatter: (params: unknown) => {
        const point = Array.isArray(params) ? params[0] as Record<string, unknown> : params as Record<string, unknown>
        const row = rows.find((item) => item.stateName === String(point?.name ?? ''))
        return row ? `<div class="tooltip-date">${row.stateName}</div><div class="tooltip-row"><span>BEV penetration change</span><strong>${formatSignedPercentagePoints(row.bevPenetrationChangePp, 2)}</strong></div><div class="tooltip-row"><span>Ending penetration</span><strong>${formatPercent(row.bevPenetrationEnd, 2)}</strong></div>` : ''
      } },
      grid: { left: 154, right: 92, top: 12, bottom: 30 },
      xAxis: { type: 'value', min: axisBounds.min, max: axisBounds.max, axisLine: { lineStyle: { color: colors.grid } }, axisTick: { show: false }, axisLabel: { ...axisLabel, formatter: (value: number) => `${value.toFixed(1)} pp` }, splitLine },
      yAxis: { type: 'category', inverse: true, data: rows.map((row) => row.stateName), axisLine: { show: false }, axisTick: { show: false }, axisLabel: { ...axisLabel, width: 145, overflow: 'truncate' } },
      series: [{ name: 'BEV penetration change', type: 'bar', barWidth: 13, data: rows.map((row) => ({ name: row.stateName, value: row.bevPenetrationChangePp, itemStyle: { color: row.stateName === selectedState ? colors.deepForest : colors.olive, opacity: selectedState === null || row.stateName === selectedState ? 1 : 0.35, borderRadius: [0, 4, 4, 0] } })), label: { show: true, position: 'right', distance: 7, color: colors.deepForest, fontSize: 9, formatter: (params: Record<string, unknown>) => formatSignedPercentagePoints(Number(params.value), 2) } }],
      media: [{
        query: { maxWidth: 520 },
        option: {
          grid: { left: 132, right: 48, top: 12, bottom: 28 },
          xAxis: {
            min: mobileAxis.min,
            max: mobileAxis.max,
            interval: mobileAxis.interval,
            axisLabel: { ...axisLabel, fontSize: 9, margin: 8, hideOverlap: true, formatter: formatPercentagePointAxis },
          },
          yAxis: { axisLabel: { ...axisLabel, fontSize: 10, width: 120, overflow: 'truncate' } },
          series: [{ label: { distance: 4, fontSize: 9 } }],
        },
      }, {
        query: { maxWidth: 360 },
        option: {
          grid: { left: 116, right: 36, top: 12, bottom: 28 },
          xAxis: { min: narrowAxis.min, max: narrowAxis.max, interval: narrowAxis.interval },
          yAxis: { axisLabel: { ...axisLabel, fontSize: 9, width: 104, overflow: 'truncate' } },
        },
      }],
    }
  }, [periodRows, selectedState])

  const chooseStateFromChart = (params: Record<string, unknown>) => {
    const name = typeof params.name === 'string' ? params.name : null
    if (name && profiles.some((profile) => profile.stateName === name)) setSelectedState((current) => current === name ? null : name)
  }

  const handleSort = (nextKey: AdoptionSortKey) => {
    if (sortKey === nextKey) {
      setSortDirection((current) => current === 'asc' ? 'desc' : 'asc')
    } else {
      setSortKey(nextKey)
      setSortDirection(nextKey === 'stateName' ? 'asc' : 'desc')
    }
  }

  const resetControls = () => {
    setSelectedState(null)
    setSelectedPeriod('jan-jul')
    setChangeBasis('absolute')
    setRankingMetric('bevAbsolute')
    setSortKey('bevChange')
    setSortDirection('desc')
  }

  const activateRow = (stateName: string) => setSelectedState((current) => current === stateName ? null : stateName)
  const handleRowKeyDown = (event: KeyboardEvent<HTMLTableRowElement>, stateName: string) => {
    if (event.key === 'Enter' || event.key === ' ') {
      event.preventDefault()
      activateRow(stateName)
    }
  }

  return (
    <div className="page page--ev-adoption">
      <div className="page-heading">
        <div>
          <p className="eyebrow">Report 05 · Regional EV Adoption Dynamics</p>
          <h1>Registered EV stock across Germany’s 16 states</h1>
          <p className="page-heading__lede">Quarterly KBA stock changes, penetration and regional contribution for January, April and July 2026.</p>
        </div>
        <SourceDates bnetza={data.meta.sourceDates.bnetza} kbaDates={Object.values(quarterDates)} />
      </div>

      <section className="adoption-controls" aria-label="Regional adoption controls">
        <label className="adoption-control"><span>State selector</span><select id="ev-adoption-state" name="ev-adoption-state" value={selectedState ?? ''} onChange={(event) => setSelectedState(event.target.value || null)}><option value="">All 16 federal states</option>{profiles.map((profile) => <option key={profile.stateName} value={profile.stateName}>{profile.stateName}</option>)}</select></label>
        <label className="adoption-control"><span>Comparison window</span><select id="ev-adoption-window" name="ev-adoption-window" value={selectedPeriod} onChange={(event) => setSelectedPeriod(event.target.value as PeriodKey)}>{Object.entries(periodDefinitions).map(([key, definition]) => <option key={key} value={key}>{definition.label}</option>)}</select></label>
        {selectedState && <button type="button" className="button button--quiet adoption-control__clear" onClick={() => setSelectedState(null)}>Clear state</button>}
        <button type="button" className="button adoption-control__reset" onClick={resetControls}><RotateCcw size={13} aria-hidden="true" /> Reset controls</button>
      </section>

      <section className="kpi-grid kpi-grid--five" aria-label="Regional adoption key performance indicators">
        <KpiCard label="16-state BEV stock" value={formatCount(julyRegional.bevStock)} detail="Registered passenger cars · July 2026" icon={Car} tone="navy" supplementary={`${shortPeriodLabel(period)} ${formatSignedPercent(periodTotals.bevGrowthPct, 1)}`} />
        <KpiCard label="16-state BEV change" value={formatSignedCount(periodTotals.bevChange)} detail={`${period.label} · registered stock`} icon={TrendingUp} tone="teal" supplementary={`${formatSignedPercent(periodTotals.bevGrowthPct, 1)} percentage change`} />
        <KpiCard label="16-state PHEV stock" value={formatCount(julyRegional.phevStock)} detail="Registered passenger cars · July 2026" icon={Gauge} tone="blue" supplementary={`${shortPeriodLabel(period)} ${formatSignedPercent(periodTotals.phevGrowthPct, 1)}`} />
        <KpiCard label="BEV penetration" value={formatPercent(julyRegional.bevPenetrationPct, 2)} detail="BEV stock ÷ passenger-car stock" icon={BarChart3} tone="gold" supplementary={`${shortPeriodLabel(period)} ${formatSignedPercentagePoints(periodTotals.bevPenetrationChangePp, 2)}`} />
        <KpiCard label="Official Germany BEV" value={formatCount(julyOfficial.bevStock)} detail="Deutschland total · includes Sonstige" icon={Table2} tone="navy" supplementary={`Sonstige residual · ${formatCount(julySonstigeBev)}`} />
      </section>

      <div className="dashboard-grid dashboard-grid--adoption-main">
        <ChartCard title="Quarterly BEV / PHEV development" subtitle="Registered passenger-car stock · named states and official Deutschland shown separately" className="chart-card--adoption-trend" note="Solid lines sum the 16 named states. Dashed lines are the official Germany total and include Sonstige; they are not added to the state series.">
          <EChart option={quarterOption} height={245} ariaLabel="Line chart showing quarterly BEV and PHEV stock for the 16 named German states and official Germany total" />
        </ChartCard>
        <ChartCard title="Absolute vs. percentage growth" subtitle="All 16-state scope · compare intervals and cumulative change" className="chart-card--adoption-change" actions={<div className="adoption-toggle" role="group" aria-label="Growth display"><button type="button" className={changeBasis === 'absolute' ? 'is-selected' : ''} onClick={() => setChangeBasis('absolute')}>Absolute</button><button type="button" className={changeBasis === 'percent' ? 'is-selected' : ''} onClick={() => setChangeBasis('percent')}>Percentage</button></div>} note="Stock differences are snapshot changes. They are not new registrations, sales or causal effects.">
          <EChart option={changeOption} height={245} ariaLabel="Bar chart comparing BEV and PHEV stock growth in absolute or percentage terms across three 2026 periods" />
        </ChartCard>
      </div>

      <div className="dashboard-grid dashboard-grid--adoption-secondary">
        <ChartCard title="State growth ranking" subtitle={`${period.label} · ${rankingLabels[rankingMetric]}`} className="chart-card--adoption-ranking" actions={<label className="adoption-inline-control"><span>Metric</span><select id="ev-adoption-metric" name="ev-adoption-metric" value={rankingMetric} onChange={(event) => setRankingMetric(event.target.value as RankingMetric)}>{Object.entries(rankingLabels).map(([key, label]) => <option key={key} value={key}>{label}</option>)}</select></label>} note="Click a bar to select a state. Contribution uses the change in the 16-state BEV total as its denominator.">
          <EChart option={rankingOption} height={430} ariaLabel={`Horizontal bar chart ranking federal states by ${rankingLabels[rankingMetric]}`} onEvents={{ click: chooseStateFromChart }} />
        </ChartCard>
        <ChartCard title="BEV penetration change" subtitle={`${period.label} · percentage-point change using each period’s passenger-car denominator`} className="chart-card--adoption-penetration" note="Penetration is BEV registered stock divided by registered passenger-car stock; a percentage-point change is not a percent growth rate.">
          <EChart option={penetrationOption} height={430} ariaLabel="Horizontal bar chart showing BEV penetration change in percentage points for all federal states" onEvents={{ click: chooseStateFromChart }} />
        </ChartCard>
      </div>

      <ChartCard title="Regional comparison table" subtitle={`${period.label} · sortable 16-state view`} className="chart-card--adoption-table" actions={<span className="table-controls"><Table2 size={14} aria-hidden="true" /> {sortedRows.length} states</span>} note="All vehicle measures are KBA registered stock. The table excludes the official Deutschland and Sonstige rows from the 16-state ranking.">
        <div className="adoption-table-wrap table-wrap">
          <table className="comparison-table adoption-table">
            <thead><tr>{sortLabels.map((item) => <th key={item.key} scope="col"><SortButton label={item.label} active={sortKey === item.key} direction={sortDirection} onClick={() => handleSort(item.key)} /></th>)}</tr></thead>
            <tbody>{sortedRows.map((row) => <tr key={row.stateName} className={selectedState === row.stateName ? 'is-selected' : ''} onClick={() => activateRow(row.stateName)} onKeyDown={(event) => handleRowKeyDown(event, row.stateName)} tabIndex={0}>
              <th scope="row"><span className="state-cell"><span className="state-cell__marker" aria-hidden="true" /><span>{row.stateName}</span></span></th>
              <td>{formatCount(row.bevStockEnd)}</td>
              <td className="metric-emphasis metric-emphasis--navy">{formatSignedCount(row.bevChange)}</td>
              <td>{formatSignedPercent(row.bevGrowthPct, 1)}</td>
              <td>{formatCount(row.phevStockEnd)}</td>
              <td className="metric-emphasis metric-emphasis--navy">{formatSignedCount(row.phevChange)}</td>
              <td>{formatSignedPercent(row.phevGrowthPct, 1)}</td>
              <td>{formatPercent(row.bevPenetrationEnd, 2)}</td>
              <td>{formatSignedPercentagePoints(row.bevPenetrationChangePp, 2)}</td>
              <td>{formatPercent(row.bevContribution, 1)}</td>
            </tr>)}</tbody>
          </table>
        </div>
      </ChartCard>

      <section className="methodology-note adoption-methodology" aria-label="Report 05 methodology note">
        <Info size={16} aria-hidden="true" />
        <p><strong>Scope and interpretation:</strong> Report 05 uses KBA FZ 27 state-level registered stock at the three visible reference dates. Absolute change is <strong>end stock − start stock</strong>; percentage change is <strong>(end − start) ÷ start × 100</strong>; BEV penetration is <strong>BEV stock ÷ passenger-car stock × 100</strong>; penetration change is a percentage-point difference; state contribution is <strong>state BEV change ÷ 16-state BEV change × 100</strong>. The official Germany total is retained separately from the 16-state sum because it includes <strong>Sonstige</strong>.</p>
      </section>

      {selectedProfile && selectedPeriodRow && <section className="adoption-selected-note" aria-label="Selected state detail"><strong>{selectedProfile.stateName}</strong><span>BEV stock: {formatCount(selectedProfile.jul.bevStock)} in July 2026</span><span>BEV penetration: {formatPercent(selectedProfile.jul.bevPenetrationPct, 2)}</span><span>{shortPeriodLabel(period)} change: {formatSignedCount(selectedPeriodRow.bevChange)} ({formatSignedPercent(selectedPeriodRow.bevGrowthPct, 1)})</span><button type="button" className="button button--quiet" onClick={() => setSelectedState(null)}>Clear selection</button></section>}
    </div>
  )
}
