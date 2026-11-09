import { AlertTriangle, BookOpen, CheckCircle2, CircleHelp, Database, ExternalLink, FileCheck2, Gauge, GitCompareArrows, KeyRound, MapPinned, MinusCircle, ShieldCheck } from 'lucide-react'
import { ChartCard } from '../components/ChartCard'
import { SourceDates } from '../components/SourceDates'
import { formatCount, formatExactDate } from '../data/format'
import type { DashboardData } from '../data/types'

interface DataQualityViewProps {
  data: DashboardData
}

type QualityStatus = 'PASS' | 'WARNING' | 'NOT VERIFIED' | 'NOT APPLICABLE'

const statusIcons = {
  PASS: CheckCircle2,
  WARNING: AlertTriangle,
  'NOT VERIFIED': CircleHelp,
  'NOT APPLICABLE': MinusCircle,
}

function StatusBadge({ status }: { status: QualityStatus }) {
  const Icon = statusIcons[status]
  const className = status.toLowerCase().replaceAll(' ', '-')
  return <span className={`quality-status quality-status--${className}`}><Icon size={13} aria-hidden="true" />{status}</span>
}

export function DataQualityView({ data }: DataQualityViewProps) {
  const quality = data.meta.quality
  const bbsrDate = data.districts[0]?.bbsrReferenceDate ?? '2025-12-31'

  const checks: Array<{ title: string; status: QualityStatus; metric: string; detail: string }> = [
    {
      title: 'Equipment and charging-point reconciliation',
      status: 'PASS',
      metric: `${formatCount(quality.equipmentPointMismatches)} mismatches · ${formatCount(quality.orphanPointRows)} orphan points`,
      detail: `${formatCount(data.national.equipmentCount)} equipment records and ${formatCount(data.national.chargingPointCount)} populated point slots are retained at separate grains. The source-aware key is source_id plus equipment Excel row.`,
    },
    {
      title: 'Connector-power parsing',
      status: 'PASS',
      metric: `${formatCount(quality.pointsWithoutValidPower)} unclassifiable points`,
      detail: `${formatCount(data.national.normalChargingPointCount)} points are at or below 22 kW and ${formatCount(data.national.fastChargingPointCount)} are above 22 kW; nested ≥150 kW and ≥350 kW thresholds remain visible.`,
    },
    {
      title: 'Source coverage and completeness',
      status: 'WARNING',
      metric: `${formatCount(quality.normalizedEquipmentRows)} normalized equipment rows`,
      detail: 'The BNetzA register is a published snapshot and must not be described as a complete inventory of all public chargers in Germany. Coverage checks confirm retention, not universal completeness.',
    },
    {
      title: 'Geographic mapping',
      status: 'WARNING',
      metric: `${formatCount(quality.crosswalkMappedSourceGeographies)} / ${formatCount(quality.crosswalkSourceGeographies)} mapped · ${formatCount(quality.provisionalCrosswalkMappings)} provisional`,
      detail: `The KBA model has ${formatCount(quality.kbaDistrictCodes)} registration-region codes. The ${quality.sharedTrierKbaCode} Trier code is shared and its July BEV stock (${formatCount(quality.sharedTrierJulyBevStock)}) is counted once; no city/county allocation is published.`,
    },
    {
      title: 'KBA district key integrity',
      status: 'PASS',
      metric: `${formatCount(quality.kbaDistrictDateRows)} code/date rows · ${formatCount(quality.duplicateKbaDistrictDateKeys)} duplicates`,
      detail: 'The three KBA district snapshots retain one row per registration-region code and reference date. Infrastructure values are never summed across repeated stock dates.',
    },
    {
      title: 'Identifier exposure',
      status: 'WARNING',
      metric: quality.publicKeyExposure,
      detail: 'Public-facing extracts avoid raw records and personal file paths. Public Key is retained only in the private core model; EVSE identifiers are not equipment foreign keys.',
    },
    {
      title: 'Cross-source date alignment',
      status: 'WARNING',
      metric: `BNetzA ${formatExactDate(data.meta.sourceDates.bnetza)} · KBA ${formatExactDate(data.meta.sourceDates.kba)}`,
      detail: `The infrastructure and vehicle snapshots are 91 days apart. The historical BBSR geographic stand is ${formatExactDate(bbsrDate)}. Cross-source ratios remain descriptive and are not adequacy measures.`,
    },
    {
      title: 'District BEV-to-charger ratio',
      status: 'NOT VERIFIED',
      metric: 'Not published',
      detail: 'No district BEV-to-charger ratio is exposed because the geographic matching and shared-registration-region treatment are not validated for that interpretation.',
    },
    {
      title: 'Utilization and service performance',
      status: 'NOT APPLICABLE',
      metric: 'No source fields',
      detail: 'Sessions, energy delivered, queue time, reliability, real-time availability, sales, causality, and infrastructure adequacy are outside the current source capability.',
    },
  ]

  const sources = [
    { name: 'Bundesnetzagentur · Ladesäulenregister', date: data.meta.sourceDates.bnetza, role: 'Published charging equipment and point snapshot', href: 'https://www.bundesnetzagentur.de/DE/Fachthemen/ElektrizitaetundGas/E-Mobilitaet/Ladesaeulenkarte/start.html' },
    { name: 'Kraftfahrt-Bundesamt · FZ 27', date: 'January, April and July 2026', role: 'Registered passenger-car stock, BEV and PHEV measures; Report 05 uses three state snapshots', href: 'https://www.govdata.de/suche/daten/fz-27-2026-bestand-an-kraftfahrzeugen-und-kraftfahrzeuganhangern-nach-ausgewahlten-merkmalen-bu' },
    { name: 'BBSR · reference tables', date: bbsrDate, role: 'Historical district and settlement-structural reference', href: 'https://www.bbsr.bund.de/BBSR/DE/forschung/raumbeobachtung/Raumabgrenzungen/downloads/download-referenzen.html' },
    { name: 'DeutschlandGeoJSON', date: 'Local 16-state asset', role: 'Visual state geometry only; metrics are not inferred from geometry', href: data.meta.map.sourceUrl },
  ]

  return (
    <div className="page page--quality">
      <div className="page-heading">
        <div>
          <p className="eyebrow">Dashboard appendix · unnumbered section</p>
          <h1>Data Quality &amp; Methodology</h1>
          <p className="page-heading__lede">Source dates, reconciliation controls, calculation definitions and limitations for Reports 01–05 and 07 and the district detail.</p>
        </div>
        <SourceDates bnetza={data.meta.sourceDates.bnetza} kba={data.meta.sourceDates.kba} bbsr={bbsrDate} />
      </div>

      <section className="quality-intro" aria-label="Quality section boundary">
        <ShieldCheck size={20} aria-hidden="true" />
        <div><strong>This is an unnumbered methodology section.</strong><p>It supports Reports 01–05 and 07 and is not a numbered report. Quality labels describe evidence status; they do not create new KPIs.</p></div>
      </section>

      <section className="quality-status-legend" aria-label="Quality status legend">
        <span>Evidence labels</span>
        {(['PASS', 'WARNING', 'NOT VERIFIED', 'NOT APPLICABLE'] as QualityStatus[]).map((status) => <StatusBadge key={status} status={status} />)}
      </section>

      <section className="quality-check-grid" aria-label="Data quality checks">
        {checks.map((check) => (
          <article className="quality-check-card" key={check.title}>
            <div className="quality-check-card__topline"><h2>{check.title}</h2><StatusBadge status={check.status} /></div>
            <strong className="quality-check-card__metric">{check.metric}</strong>
            <p>{check.detail}</p>
          </article>
        ))}
      </section>

      <div className="dashboard-grid dashboard-grid--quality">
        <ChartCard title="Official source inventory" subtitle="Reference dates carried into the dashboard" className="chart-card--quality-sources" note="The dashboard uses derived, validated extracts; raw workbooks and private paths are not exposed here.">
          <div className="source-inventory">
            {sources.map((source) => (
              <div className="source-inventory__row" key={source.name}>
                <Database size={15} aria-hidden="true" />
                <div><a href={source.href} target="_blank" rel="noreferrer">{source.name} <ExternalLink size={11} aria-hidden="true" /></a><span>{source.role}</span></div>
                <strong>{source.date.length === 10 ? formatExactDate(source.date) : source.date}</strong>
              </div>
            ))}
          </div>
        </ChartCard>

        <ChartCard title="KPI calculation definitions" subtitle="Current descriptive formulas and grains" className="chart-card--quality-kpis">
          <div className="quality-kpi-table-wrap">
            <table className="quality-kpi-table">
              <thead><tr><th scope="col">Measure</th><th scope="col">Definition</th><th scope="col">Grain / status</th></tr></thead>
              <tbody>
                <tr><th scope="row">Equipment</th><td>Count normalized BNetzA equipment rows.</td><td>Equipment · HEADLINE_READY_WITH_DATES</td></tr>
                <tr><th scope="row">Point slots</th><td>Count populated point rows; not connector count.</td><td>Point slot · HEADLINE_READY_WITH_DATES</td></tr>
                <tr><th scope="row">Fast share</th><td>Fast point slots ÷ all point slots × 100.</td><td>State/district · HEADLINE_READY_WITH_DATES</td></tr>
                <tr><th scope="row">BEV penetration</th><td>Registered BEV stock ÷ passenger-car stock × 100.</td><td>KBA state · dated descriptive KPI</td></tr>
                <tr><th scope="row">Regional adoption</th><td>State BEV/PHEV stock, interval and cumulative change, percentage change, BEV penetration, penetration change in percentage points, and each state's contribution to the 16-state BEV change.</td><td>16 states × 3 KBA dates · HEADLINE_READY_WITH_DATES</td></tr>
                <tr><th scope="row">Equipment share</th><td>Operator equipment records ÷ the in-scope BNetzA equipment total × 100; the all-state denominator is 117,662 and state selections recompute within the selected state.</td><td>Privacy-safe operator bucket × state/date · HEADLINE_READY_WITH_DATES</td></tr>
                <tr><th scope="row">Charging-point share</th><td>Operator charging-point slots ÷ the in-scope BNetzA point total × 100; the all-state denominator is 211,253 and state selections recompute within the selected state.</td><td>Privacy-safe operator bucket × state/date · HEADLINE_READY_WITH_DATES</td></tr>
                <tr><th scope="row">Top-10 concentration</th><td>Sum of the ten largest published operator-bucket counts ÷ the corresponding in-scope register total × 100; named rankings exclude the privacy bucket, which remains in the denominator.</td><td>Published BNetzA register · register share only</td></tr>
                <tr><th scope="row">Privacy-suppressed operator bucket</th><td>Individual and uncertain raw operator labels are grouped under <strong>Withheld individual operators</strong>; their aggregate equipment and point counts remain reconciled, but the bucket is not a legal-entity count.</td><td>Bucket × state/date · privacy contract PASS</td></tr>
                <tr><th scope="row">BEVs per point</th><td>BEV stock ÷ charging-point slots; no district version is published.</td><td>Cross-source · CONTEXT_ONLY / NOT VERIFIED by district</td></tr>
              </tbody>
            </table>
          </div>
        </ChartCard>
      </div>

      <section className="quality-methodology-grid" aria-label="Methodology controls">
        <article className="quality-methodology-card"><div className="quality-methodology-card__icon"><Gauge size={17} aria-hidden="true" /></div><h2>Power parsing</h2><p>Each point’s semicolon-separated declared-power tokens are parsed, decimal commas normalized, and classified once by the maximum valid token. The single-value helper is not used as the headline parser.</p></article>
        <article className="quality-methodology-card"><div className="quality-methodology-card__icon"><GitCompareArrows size={17} aria-hidden="true" /></div><h2>Grain and joins</h2><p>Equipment nominal power is aggregated before any point relationship. Equipment-to-point joins use <strong>source_id + equipment Excel row</strong>; KBA stock is joined only after charging aggregation by KBA code.</p></article>
        <article className="quality-methodology-card"><div className="quality-methodology-card__icon"><MapPinned size={17} aria-hidden="true" /></div><h2>Geographic boundary</h2><p>The state map has 16 features. District detail uses charging-only historical BBSR 2025 target units and tables/charts, not invented district geometry or an unverified BBSR-to-KBA bridge.</p></article>
        <article className="quality-methodology-card"><div className="quality-methodology-card__icon"><KeyRound size={17} aria-hidden="true" /></div><h2>Identifiers and privacy</h2><p>Public dashboard extracts contain aggregate measures and source-date metadata only. Raw records, personal file paths, private documentation and additional sensitive source fields are not published.</p></article>
      </section>

      <section className="quality-limitations" aria-labelledby="quality-limitations-title">
        <div className="section-heading"><div><p className="eyebrow">Interpretation boundary</p><h2 id="quality-limitations-title">Limitations and attribution</h2></div><span className="section-heading__note">Read before comparing sources</span></div>
        <div className="quality-limitations__content">
          <ul>
            <li>The BNetzA register is not a census of every public charger in Germany; the dashboard must not be read as complete public coverage.</li>
            <li>The 24 provisional crosswalk mappings remain quality flags, not officially verified boundary equivalences. Trier/Trier-Saarburg shared KBA stock is counted once and never allocated in the district view.</li>
            <li>BNetzA, KBA and historical BBSR dates differ. Ratios, shares and rankings are descriptive and do not establish utilization, adequacy, demand, shortage, surplus or causality.</li>
          </ul>
          <p className="quality-attribution-links"><BookOpen size={15} aria-hidden="true" /> Attribution: <a href="https://www.bundesnetzagentur.de/DE/Fachthemen/ElektrizitaetundGas/E-Mobilitaet/Ladesaeulenkarte/start.html" target="_blank" rel="noreferrer">BNetzA CC BY 4.0</a> · <a href="https://www.govdata.de/dl-de/by-2-0" target="_blank" rel="noreferrer">KBA DL-DE/by-2.0</a> · <a href="https://www.bbsr.bund.de/BBSR/DE/forschung/raumbeobachtung/Raumabgrenzungen/downloads/download-referenzen.html" target="_blank" rel="noreferrer">BBSR reference</a> · <a href={data.meta.map.sourceUrl} target="_blank" rel="noreferrer">state geometry</a></p>
        </div>
      </section>

      <section className="quality-evidence-note" aria-label="Quality evidence references"><FileCheck2 size={16} aria-hidden="true" /><p>Evidence is based on the validated project quality record, KPI catalog, geographic methodology, export manifest and deterministic dashboard preparation checks. The browser view does not open DuckDB or raw workbooks.</p></section>
    </div>
  )
}
