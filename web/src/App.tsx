import { useEffect, useState } from 'react'
import { BarChart3, Building2, ChevronRight, CircleAlert, Database, Gauge, MapPinned, ShieldCheck, TrendingUp, UsersRound } from 'lucide-react'
import { loadDashboardData } from './data/loadData'
import type { DashboardData, GeoJsonFeatureCollection } from './data/types'
import { GeographicView } from './pages/GeographicView'
import { FleetChargingView } from './pages/FleetChargingView'
import { NationalSummary } from './pages/NationalSummary'
import { UrbanRuralView } from './pages/UrbanRuralView'
import { DataQualityView } from './pages/DataQualityView'
import { EvAdoptionView } from './pages/EvAdoptionView'
import { OperatorView } from './pages/OperatorView'

type Page = 'national' | 'geographic' | 'urban-rural' | 'fleet-charging' | 'ev-adoption' | 'operators' | 'quality'

const publicAsset = (path: string) => `${import.meta.env.BASE_URL}${path}`

function pageFromHash() : Page {
  if (window.location.hash === '#geographic') return 'geographic'
  if (window.location.hash === '#urban-rural') return 'urban-rural'
  if (window.location.hash === '#fleet-charging') return 'fleet-charging'
  if (window.location.hash === '#ev-adoption') return 'ev-adoption'
  if (window.location.hash === '#operators') return 'operators'
  if (window.location.hash === '#quality') return 'quality'
  return 'national'
}

export default function App() {
  const [page, setPage] = useState<Page>(() => pageFromHash())
  const [dashboard, setDashboard] = useState<DashboardData | null>(null)
  const [geoJson, setGeoJson] = useState<GeoJsonFeatureCollection | null>(null)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    const handleHashChange = () => setPage(pageFromHash())
    window.addEventListener('hashchange', handleHashChange)
    return () => window.removeEventListener('hashchange', handleHashChange)
  }, [])

  useEffect(() => {
    let cancelled = false
    loadDashboardData()
      .then(({ dashboard: loadedDashboard, geoJson: loadedGeoJson }) => {
        if (cancelled) return
        setDashboard(loadedDashboard)
        setGeoJson(loadedGeoJson)
      })
      .catch((loadError: unknown) => {
        if (cancelled) return
        setError(loadError instanceof Error ? loadError.message : 'The dashboard data could not be loaded.')
      })
    return () => { cancelled = true }
  }, [])

  const navigate = (nextPage: Page) => {
    window.location.hash = nextPage
    setPage(nextPage)
  }

  return (
    <div className="app-shell">
      <header className="topbar">
        <div className="topbar__inner">
          <button type="button" className="brand" onClick={() => navigate('national')} aria-label="Go to National Summary">
            <span className="brand__mark"><img src={publicAsset('branding/icon-64.png')} alt="Germany EV Charging Analytics" /></span>
            <span className="brand__copy"><strong>Germany EV</strong><small>Charging Analytics</small></span>
          </button>
          <nav className="primary-nav" aria-label="Dashboard pages">
            <button type="button" className={`nav-button ${page === 'national' ? 'is-active' : ''}`} onClick={() => navigate('national')} aria-label="National Summary" aria-current={page === 'national' ? 'page' : undefined}><BarChart3 size={16} aria-hidden="true" /><span className="nav-button__label">National Summary</span></button>
            <button type="button" className={`nav-button ${page === 'geographic' ? 'is-active' : ''}`} onClick={() => navigate('geographic')} aria-label="Geographic View" aria-current={page === 'geographic' ? 'page' : undefined}><MapPinned size={16} aria-hidden="true" /><span className="nav-button__label">Geographic View</span></button>
            <button type="button" className={`nav-button ${page === 'urban-rural' ? 'is-active' : ''}`} onClick={() => navigate('urban-rural')} aria-label="Urban vs. Rural" aria-current={page === 'urban-rural' ? 'page' : undefined}><Building2 size={16} aria-hidden="true" /><span className="nav-button__label">Urban vs. Rural</span></button>
            <button type="button" className={`nav-button ${page === 'fleet-charging' ? 'is-active' : ''}`} onClick={() => navigate('fleet-charging')} aria-label="Fleet & Charging Regional Distribution" aria-current={page === 'fleet-charging' ? 'page' : undefined}><Gauge size={16} aria-hidden="true" /><span className="nav-button__label">Fleet &amp; Charging</span></button>
            <button type="button" className={`nav-button ${page === 'ev-adoption' ? 'is-active' : ''}`} onClick={() => navigate('ev-adoption')} aria-label="Regional EV Adoption Dynamics" aria-current={page === 'ev-adoption' ? 'page' : undefined}><TrendingUp size={16} aria-hidden="true" /><span className="nav-button__label">EV Adoption</span></button>
            <button type="button" className={`nav-button ${page === 'operators' ? 'is-active' : ''}`} onClick={() => navigate('operators')} aria-label="Charging Operator Landscape" aria-current={page === 'operators' ? 'page' : undefined}><UsersRound size={16} aria-hidden="true" /><span className="nav-button__label">Operators</span></button>
            <button type="button" className={`nav-button ${page === 'quality' ? 'is-active' : ''}`} onClick={() => navigate('quality')} aria-label="Data Quality and Methodology" aria-current={page === 'quality' ? 'page' : undefined}><ShieldCheck size={16} aria-hidden="true" /><span className="nav-button__label">Data Quality</span></button>
          </nav>
          <div className="topbar__status"><Database size={14} aria-hidden="true" /> Validated local extracts <ChevronRight size={13} aria-hidden="true" /></div>
        </div>
      </header>

      <main className="app-main">
        {error ? (
          <section className="load-error" role="alert">
            <CircleAlert size={22} aria-hidden="true" />
            <div><h1>Dashboard data unavailable</h1><p>{error}</p><p>Run <code>npm run prepare:data</code> from the <code>web/</code> directory, then reload.</p></div>
          </section>
        ) : !dashboard || !geoJson ? (
          <div className="loading-state" role="status"><span className="loading-state__spinner" /> Loading validated dashboard data…</div>
        ) : page === 'national' ? (
          <NationalSummary data={dashboard} />
        ) : page === 'geographic' ? (
          <GeographicView data={dashboard} geoJson={geoJson} />
        ) : page === 'urban-rural' ? (
          <UrbanRuralView data={dashboard} />
        ) : page === 'fleet-charging' ? (
          <FleetChargingView data={dashboard} />
        ) : page === 'ev-adoption' ? (
          <EvAdoptionView data={dashboard} />
        ) : page === 'operators' ? (
          <OperatorView data={dashboard} />
        ) : (
          <DataQualityView data={dashboard} />
        )}
      </main>

      <footer className="app-footer">
        <span>Validated local web dashboard · {dashboard?.meta.preparationVersion ?? 'loading'}</span>
        <span>Local assets · no external map API</span>
      </footer>
    </div>
  )
}
