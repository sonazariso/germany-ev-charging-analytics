import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

const nodeGlobals = globalThis as typeof globalThis & {
  process?: { env?: Record<string, string | undefined> }
}

export default defineConfig({
  plugins: [react()],
  // GitHub Pages serves project sites below /<repository-name>/. The local
  // default stays root-relative, while the manual Pages workflow supplies the
  // repository-specific path through VITE_BASE_PATH.
  base: nodeGlobals.process?.env?.VITE_BASE_PATH || '/',
  server: {
    port: 4173,
    strictPort: true,
  },
})
