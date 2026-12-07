export const colors = {
  canvas: '#F4F6F2',
  panel: '#FFFFFF',
  forest: '#41653E',
  sage: '#85AC75',
  lightSage: '#A8C99D',
  warmCream: '#F1EDC6',
  deepForest: '#183A0B',
  mediumForest: '#37601F',
  olive: '#98B638',
  limeYellow: '#E2E049',
  ink: '#183A0B',
  muted: '#53614E',
  axis: '#62715E',
  grid: '#DDE6D9',
  border: '#D6E1D1',
  selected: '#37601F',
  selectedSoft: '#EDF5E9',
  danger: '#8B3F36',
} as const

export const chartTextStyle = {
  color: colors.deepForest,
  fontFamily: 'Inter, ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif',
} as const

export const powerBandColors: Record<string, string> = {
  'Normal ≤22 kW': colors.sage,
  'Fast >22 and <150 kW': colors.olive,
  'High power ≥150 and <350 kW': colors.mediumForest,
  'Ultra-fast ≥350 kW': colors.limeYellow,
}
