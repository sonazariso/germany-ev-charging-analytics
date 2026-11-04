import { useEffect, useState } from 'react'
import { BarChart3, Building2, ChevronRight, CircleAlert, Database, MapPinned } from 'lucide-react'
import { loadDashboardData } from './data/loadData'
import type { DashboardData, GeoJsonFeatureCollection } from './data/types'
import { GeographicView } from './pages/GeographicView'
import { NationalSummary } from './pages/NationalSummary'
import { UrbanRuralView } from './pages/UrbanRuralView'

type Page = 'national' | 'geographic' | 'urban-rural'

const publicAsset = (path: string) => `${import.meta.env.BASE_URL}${path}`

function pageFromHash() : Page {
  if (window.location.hash === '#geographic') return 'geographic'
  if (window.location.hash === '#urban-rural') return 'urban-rural'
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
            <button type="button" className={`nav-button ${page === 'national' ? 'is-active' : ''}`} onClick={() => navigate('national')} aria-current={page === 'national' ? 'page' : undefined}><BarChart3 size={16} aria-hidden="true" /> National Summary</button>
            <button type="button" className={`nav-button ${page === 'geographic' ? 'is-active' : ''}`} onClick={() => navigate('geographic')} aria-current={page === 'geographic' ? 'page' : undefined}><MapPinned size={16} aria-hidden="true" /> Geographic View</button>
            <button type="button" className={`nav-button ${page === 'urban-rural' ? 'is-active' : ''}`} onClick={() => navigate('urban-rural')} aria-current={page === 'urban-rural' ? 'page' : undefined}><Building2 size={16} aria-hidden="true" /> Urban vs. Rural</button>
          </nav>
          <div className="topbar__status"><Database size={14} aria-hidden="true" /> Validated local extracts <ChevronRight size={13} aria-hidden="true" /></div>
        </div>
      </header>

      <main className="app-main">
        <section className="hero-banner" aria-labelledby="hero-banner-title">
          <div className="hero-banner__copy">
            <p className="hero-banner__eyebrow">Evidence-led e-mobility</p>
            <h2 id="hero-banner-title">Germany’s charging network in context</h2>
            <p>Published public-charging infrastructure and registered electric-vehicle stock across national and state scopes.</p>
          </div>
          <div className="hero-banner__visual" aria-hidden="true" style={{ backgroundImage: `url("${publicAsset('assets/ev-charging-hero.png')}")` }} />
        </section>
        {error ? (
          <section className="load-error" role="alert">
            <CircleAlert size={22} aria-hidden="true" />
            <div><h1>Dashboard data unavailable</h1><p>{error}</p><p>Run <code>npm run prepare:data</code> from the <code>web/</code> directory, then reload.</p></div>
          </section>
        ) : !dashboard || !geoJson ? (
          <div className="loading-state" role="status"><span className="loading-state__spinner" /> Loading validated dashboard data…</div>
        ) : page === 'national' ? (
          <NationalSummary data={dashboard} />
        ) : (
          page === 'geographic' ? <GeographicView data={dashboard} geoJson={geoJson} /> : <UrbanRuralView data={dashboard} />
        )}
      </main>

      <footer className="app-footer">
        <span>Validated local web dashboard · {dashboard?.meta.preparationVersion ?? 'loading'}</span>
        <span>Local assets · no external map API</span>
      </footer>
    </div>
  )
}
