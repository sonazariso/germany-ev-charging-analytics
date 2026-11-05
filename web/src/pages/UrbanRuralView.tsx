import { useEffect, useMemo, useState, type KeyboardEvent } from 'react'
import { Building2, Gauge, Map, RotateCcw, Table2, Wrench, Zap } from 'lucide-react'
import { ChartCard } from '../components/ChartCard'
import { EChart } from '../components/EChart'
import { KpiCard } from '../components/KpiCard'
import { SourceDates } from '../components/SourceDates'
import { formatCount, formatPercent } from '../data/format'
import { colors, chartTextStyle, powerBandColors } from '../data/theme'
import type { DashboardData, UrbanRuralType } from '../data/types'

interface UrbanRuralViewProps {
  data: DashboardData
}

const axisLabel = { color: colors.axis, fontSize: 10 }
const splitLine = { lineStyle: { color: colors.grid, width: 1 } }
const powerBandNames = [
  'Normal ≤22 kW',
  'Fast >22 and <150 kW',
  'High power ≥150 and <350 kW',
  'Ultra-fast ≥350 kW',
]
const mobilePowerBandLabels: Record<string, string> = {
  'Normal ≤22 kW': 'Normal',
  'Fast >22 and <150 kW': 'Fast',
  'High power ≥150 and <350 kW': 'High power',
  'Ultra-fast ≥350 kW': 'Ultra-fast',
}

function useMediaQuery(query: string) {
  const [matches, setMatches] = useState(() => typeof window !== 'undefined' && window.matchMedia(query).matches)

  useEffect(() => {
    const mediaQuery = window.matchMedia(query)
    const handleChange = () => setMatches(mediaQuery.matches)
    handleChange()
    mediaQuery.addEventListener('change', handleChange)
    return () => mediaQuery.removeEventListener('change', handleChange)
  }, [query])

  return matches
}

function firstTooltipPoint(params: unknown) {
  const point = Array.isArray(params) ? params[0] : params
  return point && typeof point === 'object' ? point as Record<string, unknown> : {}
}

function findType(rows: UrbanRuralType[], name: string) {
  return rows.find((row) => row.categoryName === name || row.shortLabel === name)
}

function absoluteTooltip(params: unknown, rows: UrbanRuralType[]) {
  const point = firstTooltipPoint(params)
  const row = findType(rows, String(point.name ?? ''))
  if (!row) return ''
  return `<div class="tooltip-date">${row.shortLabel} · ${row.categoryName}</div><div class="tooltip-row"><span>Charging points</span><strong>${formatCount(row.chargingPointCount)}</strong></div><div class="tooltip-row"><span>National share</span><strong>${formatPercent(row.chargingPointNationalSharePct, 2)}</strong></div><div class="tooltip-row"><span>Historical units</span><strong>${formatCount(row.historicalUnitCount)}</strong></div>`
}

function mixTooltip(params: unknown, rows: UrbanRuralType[]) {
  const point = firstTooltipPoint(params)
  const row = findType(rows, String(point.name ?? ''))
  const bandName = String(point.seriesName ?? '')
  const band = row?.powerBands.find((item) => item.name === bandName)
  if (!row || !band) return ''
  return `<div class="tooltip-date">${row.shortLabel} · ${band.name}</div><div class="tooltip-row"><span>Composition</span><strong>${formatPercent(band.chargingPointSharePct, 2)}</strong></div><div class="tooltip-row"><span>Charging points</span><strong>${formatCount(band.chargingPointCount)}</strong></div><div class="tooltip-row"><span>Category total</span><strong>${formatCount(row.chargingPointCount)}</strong></div>`
}

function buildAbsoluteOption(rows: UrbanRuralType[], selectedTypeCode: number | null, isMobile: boolean) {
  const mobileTypeLabel = (value: string) => findType(rows, value)?.shortLabel ?? value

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
      formatter: (params: unknown) => absoluteTooltip(params, rows),
    },
    grid: isMobile ? { left: 58, right: 68, top: 14, bottom: 36 } : { left: 286, right: 100, top: 14, bottom: 34 },
    xAxis: {
      type: 'value',
      min: 0,
      max: 90000,
      interval: 30000,
      axisLine: { lineStyle: { color: colors.grid } },
      axisTick: { show: false },
      axisLabel: { ...axisLabel, ...(isMobile ? { fontSize: 9, hideOverlap: true } : {}) },
      splitLine,
    },
    yAxis: {
      type: 'category',
      inverse: true,
      data: rows.map((row) => row.categoryName),
      axisLine: { show: false },
      axisTick: { show: false },
      axisLabel: {
        ...axisLabel,
        color: colors.muted,
        width: isMobile ? 48 : 270,
        overflow: isMobile ? 'truncate' : 'break',
        lineHeight: 12,
        ...(isMobile ? { formatter: mobileTypeLabel } : {}),
      },
    },
    series: [{
      name: 'Charging points',
      type: 'bar',
      barWidth: 26,
      data: rows.map((row) => ({
        name: row.categoryName,
        value: row.chargingPointCount,
        typeCode: row.typeCode,
        itemStyle: {
          color: row.typeCode === selectedTypeCode ? colors.deepForest : colors.mediumForest,
          borderRadius: [0, 4, 4, 0],
          opacity: selectedTypeCode === null || row.typeCode === selectedTypeCode ? 1 : 0.28,
        },
      })),
      label: { show: true, position: 'right', distance: 8, color: colors.deepForest, fontSize: 10, fontWeight: 750, formatter: (params: Record<string, unknown>) => formatCount(Number(params.value)) },
      emphasis: { focus: 'self' },
    }],
  }
}

function buildMixOption(rows: UrbanRuralType[], selectedTypeCode: number | null, isMobile: boolean) {
  const mobileTypeLabel = (value: string) => findType(rows, value)?.shortLabel ?? value

  return {
    animationDuration: 350,
    textStyle: chartTextStyle,
    tooltip: {
      trigger: 'item',
      confine: true,
      backgroundColor: colors.deepForest,
      borderWidth: 0,
      textStyle: { color: '#FFFFFF' },
      formatter: (params: unknown) => mixTooltip(params, rows),
    },
    legend: {
      top: 0,
      left: isMobile ? 0 : 286,
      right: 0,
      ...(isMobile ? { width: '100%', itemGap: 7, formatter: (name: string) => mobilePowerBandLabels[name] ?? name } : {}),
      itemWidth: 12,
      itemHeight: 8,
      itemGap: isMobile ? 7 : 10,
      selectedMode: false,
      textStyle: { color: colors.muted, fontSize: isMobile ? 8 : 9 },
      data: powerBandNames,
    },
    grid: isMobile ? { left: 58, right: 14, top: 56, bottom: 34 } : { left: 286, right: 24, top: 38, bottom: 30 },
    xAxis: {
      type: 'value',
      min: 0,
      max: 100,
      interval: 25,
      axisLine: { lineStyle: { color: colors.grid } },
      axisTick: { show: false },
      axisLabel: { ...axisLabel, fontSize: isMobile ? 9 : axisLabel.fontSize, hideOverlap: isMobile, formatter: (value: number) => `${value}%` },
      splitLine,
    },
    yAxis: {
      type: 'category',
      inverse: true,
      data: rows.map((row) => row.categoryName),
      axisLine: { show: false },
      axisTick: { show: false },
      axisLabel: {
        ...axisLabel,
        color: colors.muted,
        width: isMobile ? 48 : 270,
        overflow: isMobile ? 'truncate' : 'break',
        lineHeight: 12,
        ...(isMobile ? { formatter: mobileTypeLabel } : {}),
      },
    },
    series: powerBandNames.map((bandName) => ({
      name: bandName,
      type: 'bar',
      stack: 'total',
      barWidth: 28,
      itemStyle: { color: powerBandColors[bandName] },
      data: rows.map((row) => {
        const band = row.powerBands.find((item) => item.name === bandName)
        return {
          name: row.categoryName,
          value: band?.chargingPointSharePct ?? 0,
          count: band?.chargingPointCount ?? 0,
          typeCode: row.typeCode,
          itemStyle: {
            color: powerBandColors[bandName],
            opacity: selectedTypeCode === null || row.typeCode === selectedTypeCode ? 1 : 0.22,
          },
        }
      }),
      label: {
        show: true,
        position: 'inside',
        color: colors.deepForest,
        fontSize: isMobile ? 8 : 9,
        fontWeight: 750,
        formatter: (params: Record<string, unknown>) => Number(params.value) >= (isMobile ? 9 : 8) ? `${Number(params.value).toFixed(1)}%` : '',
      },
      ...(isMobile ? { labelLayout: { hideOverlap: true } } : {}),
      emphasis: { focus: 'self' },
    })),
  }
}

function CategorySelector({ rows, selectedTypeCode, onSelect, onClear }: { rows: UrbanRuralType[]; selectedTypeCode: number | null; onSelect: (typeCode: number) => void; onClear: () => void }) {
  return (
    <div className="urban-rural-selector" aria-label="BBSR category selection">
      <div className="urban-rural-selector__label">Highlight a category</div>
      <div className="urban-rural-selector__controls">
        {rows.map((row) => (
          <button key={row.typeCode} type="button" className={`urban-rural-selector__button ${selectedTypeCode === row.typeCode ? 'is-selected' : ''}`} aria-pressed={selectedTypeCode === row.typeCode} onClick={() => onSelect(row.typeCode)}>
            <span className="urban-rural-selector__type">{row.shortLabel}</span>
            <span>{row.categoryName}</span>
          </button>
        ))}
        {selectedTypeCode !== null && <button type="button" className="button button--quiet urban-rural-selector__clear" onClick={onClear}><RotateCcw size={13} aria-hidden="true" /> Clear selection</button>}
      </div>
    </div>
  )
}

export function UrbanRuralView({ data }: UrbanRuralViewProps) {
  const [selectedTypeCode, setSelectedTypeCode] = useState<number | null>(null)
  const isMobile = useMediaQuery('(max-width: 520px)')
  const rows = data.urbanRural

  const absoluteOption = useMemo(() => buildAbsoluteOption(rows, selectedTypeCode, isMobile), [rows, selectedTypeCode, isMobile])
  const mixOption = useMemo(() => buildMixOption(rows, selectedTypeCode, isMobile), [rows, selectedTypeCode, isMobile])

  const toggleType = (typeCode: number) => setSelectedTypeCode((current) => current === typeCode ? null : typeCode)

  const selectTypeFromParams = (params: Record<string, unknown>) => {
    const row = findType(rows, typeof params.name === 'string' ? params.name : '')
    if (row) toggleType(row.typeCode)
  }

  const handleRowKeyDown = (event: KeyboardEvent<HTMLTableRowElement>, typeCode: number) => {
    if (event.key === 'Enter' || event.key === ' ') {
      event.preventDefault()
      toggleType(typeCode)
    }
  }

  const typeTwo = rows.find((row) => row.typeCode === 2) ?? rows[0]
  const typeOne = rows.find((row) => row.typeCode === 1) ?? rows[0]
  const highestFast = rows.reduce((best, row) => row.fastPointSharePct > best.fastPointSharePct ? row : best, rows[0])
  const highestHighPower = rows.reduce((best, row) => row.pointsGe150SharePct > best.pointsGe150SharePct ? row : best, rows[0])

  return (
    <div className="page page--urban-rural">
      <div className="page-heading">
        <div>
          <p className="eyebrow">Report 03 · Historical BBSR comparison</p>
          <h1>Urban vs. Rural Charging Infrastructure</h1>
          <p className="page-heading__lede">Charging-only comparison of four mutually exclusive BBSR settlement-structural types.</p>
        </div>
        <SourceDates bnetza={data.meta.sourceDates.bnetza} bbsr={rows[0]?.bbsrReferenceDate} />
      </div>

      <CategorySelector rows={rows} selectedTypeCode={selectedTypeCode} onSelect={toggleType} onClear={() => setSelectedTypeCode(null)} />

      <section className="kpi-grid kpi-grid--four" aria-label="BBSR type key performance indicators">
        {rows.map((row) => {
          const icon = row.typeCode === 1 ? Building2 : row.typeCode === 2 ? Map : row.typeCode === 3 ? Gauge : Zap
          return <KpiCard key={row.typeCode} label={`${row.shortLabel} · ${row.categoryName}`} value={formatCount(row.chargingPointCount)} detail={`${formatPercent(row.fastPointSharePct, 2)} fast points · >22 kW`} icon={icon} tone={row.typeCode === 1 ? 'navy' : row.typeCode === 2 ? 'teal' : row.typeCode === 3 ? 'blue' : 'gold'} supplementary={`${formatPercent(row.chargingPointNationalSharePct, 2)} of national points`} />
        })}
      </section>

      <div className="dashboard-grid dashboard-grid--urban-rural-main">
        <ChartCard
          title="Absolute Charging Points"
          subtitle="Charging-point slots by historical BBSR category · zero baseline"
          actions={selectedTypeCode !== null ? <span className="active-filter"><span className="active-filter__dot" /> Type {selectedTypeCode} selected</span> : undefined}
          note="Type 2 has the largest absolute count; absolute scale and relative technology mix answer different questions."
        >
          <EChart option={absoluteOption} height={286} ariaLabel="Horizontal bar chart of charging-point counts for four historical BBSR settlement types" onEvents={{ click: selectTypeFromParams }} />
        </ChartCard>

        <ChartCard
          title="Charging Technology Mix"
          subtitle="100% stacked composition · click a category to link the views"
          note="Bands are mutually exclusive: normal, fast below 150 kW, high power below 350 kW, and ultra-fast."
        >
          <EChart option={mixOption} height={286} ariaLabel="100 percent stacked horizontal bar chart of charging technology mix by historical BBSR settlement type" onEvents={{ click: selectTypeFromParams }} />
        </ChartCard>
      </div>

      <ChartCard
        title="BBSR Type Comparison"
        subtitle="400 historical geographic units from 401 BNetzA source components"
        className="chart-card--urban-rural-table"
        actions={selectedTypeCode !== null ? <button type="button" className="button button--quiet" onClick={() => setSelectedTypeCode(null)}>Clear selection</button> : undefined}
        note="The historical unit count is the BBSR 2025 target grain. Source components remain visible in the provenance note; they are not a second geographic denominator."
      >
        <div className="table-scroll-hint" id="urban-rural-table-hint">
          <span className="table-scroll-hint__count"><Table2 size={13} aria-hidden="true" /><strong>4 BBSR types</strong></span>
          <span className="table-scroll-hint__direction">Click or focus a row, then press Enter or Space</span>
          <span className="table-scroll-hint__mobile">Swipe horizontally to view all columns</span>
        </div>
        <div className="table-wrap urban-rural-table-wrap">
          <table className="comparison-table urban-rural-table" aria-describedby="urban-rural-table-hint">
            <thead>
              <tr><th scope="col">BBSR Type</th><th scope="col">Historical geographic units</th><th scope="col">Charging points</th><th scope="col">Fast-point share</th><th scope="col">≥150 kW share</th><th scope="col">≥350 kW share</th></tr>
            </thead>
            <tbody>
              {rows.map((row) => (
                <tr key={row.typeCode} className={selectedTypeCode === row.typeCode ? 'is-selected' : ''} tabIndex={0} onClick={() => toggleType(row.typeCode)} onKeyDown={(event) => handleRowKeyDown(event, row.typeCode)}>
                  <th scope="row"><span className="urban-rural-type-cell"><span className="state-cell__marker" /><span><strong>{row.shortLabel}</strong><small>{row.categoryName}</small></span></span></th>
                  <td>{formatCount(row.historicalUnitCount)}</td>
                  <td><span className="metric-emphasis">{formatCount(row.chargingPointCount)}</span></td>
                  <td><span className="metric-emphasis">{formatPercent(row.fastPointSharePct, 2)}</span></td>
                  <td><span className="metric-emphasis metric-emphasis--navy">{formatPercent(row.pointsGe150SharePct, 2)}</span></td>
                  <td><span className="metric-emphasis metric-emphasis--navy">{formatPercent(row.pointsGe350SharePct, 2)}</span></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </ChartCard>

      <section className="urban-rural-findings" aria-labelledby="urban-rural-findings-title">
        <div className="section-heading">
          <div>
            <p className="eyebrow">Interpretation</p>
            <h2 id="urban-rural-findings-title">Key findings</h2>
          </div>
          <span className="section-heading__note">Descriptive counts and composition only</span>
        </div>
        <div className="urban-rural-finding-grid">
          <article className="finding-card"><span className="finding-card__index">01</span><h3>Absolute scale</h3><p>{typeTwo.categoryName} contain <strong>{formatCount(typeTwo.chargingPointCount)}</strong> points across <strong>{formatCount(typeTwo.historicalUnitCount)}</strong> historical units, while {typeOne.categoryName.toLowerCase()} contain <strong>{formatCount(typeOne.chargingPointCount)}</strong>. The larger count is not a per-unit or adequacy measure.</p></article>
          <article className="finding-card"><span className="finding-card__index">02</span><h3>Relative fast mix</h3><p>{highestFast.categoryName} have the highest fast-point share at <strong>{formatPercent(highestFast.fastPointSharePct, 2)}</strong>. The share compares technology composition within each category and should not be read as a demand or utilization estimate.</p></article>
          <article className="finding-card"><span className="finding-card__index">03</span><h3>High-power composition</h3><p>{highestHighPower.categoryName} have the highest ≥150 kW share at <strong>{formatPercent(highestHighPower.pointsGe150SharePct, 2)}</strong>, while their absolute total is smaller than Type 2. Scale and relative HPC composition therefore point to different comparisons.</p></article>
        </div>
      </section>

      <section className="methodology-note urban-rural-methodology" aria-label="Urban and rural methodology and limitations">
        <Wrench size={16} aria-hidden="true" />
        <div>
          <p><strong>Data basis:</strong> BBSR geographic vintage <strong>31 December 2025</strong> with BNetzA charging snapshot <strong>30 September 2026</strong>. The historical harmonization maps 401 source components to 400 BBSR units, consolidates Hanau with Main-Kinzig-Kreis for the historical target, corrects the Kassel city classification, and keeps Trier and Trier-Saarburg as separate BBSR geography.</p>
          <ul className="urban-rural-limitations">
            <li>Charging-only analysis; equipment rows and charging-point slots are distinct measures.</li>
            <li>No direct KBA-to-BBSR vehicle ratios or vehicle-stock joins are used.</li>
            <li>No infrastructure adequacy, demand, accessibility, utilization, availability, or causal claims are supported.</li>
          </ul>
        </div>
      </section>

      <div className="urban-rural-footer-note"><RotateCcw size={14} aria-hidden="true" /> Selection changes highlighting only; national totals and category denominators remain unchanged.</div>
    </div>
  )
}
