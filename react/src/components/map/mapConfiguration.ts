/** Versioned visual configuration. No observation data or credentials are stored here. */
export type BasemapId = 'light' | 'dark' | 'terrain' | 'satellite'
export type MapViewId = 'general' | 'science'
export interface MapBand { upper: number | null; color: string; label: string }
export interface MapCategory { value: string; color: string; label: string }
export interface ScientificView {
  fieldId: string
  kind: 'numeric' | 'category'
  title: string
  unit: string
  palette: string
  bands: MapBand[]
  categories: MapCategory[]
  missingColor: string
}
export interface MapConfiguration {
  version: 1
  initialView: MapViewId
  basemaps: BasemapId[]
  initialBasemap: BasemapId
  science: ScientificView | null
}
export interface MapVariable {
  id: string
  label: string
  kind: 'numeric' | 'category'
  choices: { value: string; label: string }[]
}
export const MAP_PALETTES: Record<string, { label: string; colors: string[] }> = {
  blue: { label: 'Azules', colors: ['#B9DCF6', '#6BAED6', '#3182BD', '#08519C'] },
  purple: { label: 'Violetas', colors: ['#DADAEB', '#BCBDDC', '#807DBA', '#54278F'] },
  green: { label: 'Verdes', colors: ['#BAE4BC', '#74C476', '#31A354', '#006D2C'] },
  contrast: { label: 'Contraste', colors: ['#0072B2', '#E69F00', '#009E73', '#CC79A7'] },
}
export const BASEMAPS: Record<BasemapId, { label: string; style: string; description: string }> = {
  light: { label: 'Claro', style: 'mapbox://styles/mapbox/light-v11', description: 'Cartografía clara' },
  dark: { label: 'Oscuro', style: 'mapbox://styles/mapbox/dark-v11', description: 'Cartografía oscura' },
  terrain: { label: 'Relieve', style: 'mapbox://styles/mapbox/outdoors-v12', description: 'Terreno y senderos' },
  satellite: { label: 'Ortofoto / satélite', style: 'mapbox://styles/mapbox/satellite-streets-v12', description: 'Imágenes disponibles según la zona y el proveedor' },
}
export const GENERAL_COLOR = '#2463EB'
/** Provisional authorship identity approved for testing, not an official foundation brand token. */
export const OWN_COLOR = '#F26B5B'
export const OWN_TEXT_COLOR = '#061128'
export const MISSING_COLOR = '#98A2B3'
export function defaultMapConfiguration(): MapConfiguration {
  return { version: 1, initialView: 'general', basemaps: ['light', 'satellite'], initialBasemap: 'light', science: null }
}
export function numericValue(value: unknown): number | null {
  if (typeof value === 'number') return Number.isFinite(value) ? value : null
  if (typeof value !== 'string' || !value.trim()) return null
  // Accept decimal comma, but never infer thousands separators or discard units.
  const text = value.trim().replace(',', '.')
  if (!/^[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:e[+-]?\d+)?$/i.test(text)) return null
  const number = Number(text)
  return Number.isFinite(number) ? number : null
}
export function observationValue(data: unknown, fieldId: string): unknown {
  if (Array.isArray(data)) return data.find((entry) => entry && String(entry.key) === fieldId)?.value
  if (data && typeof data === 'object' && Object.hasOwn(data, fieldId)) return (data as Record<string, unknown>)[fieldId]
  return undefined
}
export function automaticBands(values: unknown[], palette = 'blue'): MapBand[] {
  const numbers = values.map(numericValue).filter((n): n is number => n !== null)
  const colors = (MAP_PALETTES[palette] ?? MAP_PALETTES.blue).colors
  if (!numbers.length) return [{ upper: null, color: colors[2], label: '' }]
  const min = numbers.reduce((a, b) => Math.min(a, b), Infinity)
  const max = numbers.reduce((a, b) => Math.max(a, b), -Infinity)
  if (min === max) return [{ upper: null, color: colors[2], label: '' }]
  const cuts = [1, 2, 3].map((step) => Number((min + (max - min) * step / 4).toPrecision(8)))
  return [
    ...[...new Set(cuts)].filter((cut) => cut > min && cut < max)
      .map((upper, index) => ({ upper, color: colors[index], label: '' })),
    { upper: null, color: colors[3], label: '' },
  ]
}
export function createScientificView(variable: MapVariable, values: unknown[] = []): ScientificView {
  const colors = MAP_PALETTES.blue.colors
  return {
    fieldId: variable.id, kind: variable.kind, title: variable.label.slice(0, 120), unit: '', palette: 'blue',
    bands: automaticBands(values),
    categories: variable.choices.map((choice, i) => ({ ...choice, label: choice.label.slice(0, 160), color: colors[i % colors.length] })),
    missingColor: MISSING_COLOR,
  }
}
export function bandLabel(bands: MapBand[], index: number): string {
  const band = bands[index]
  if (band.label.trim()) return band.label
  const lower = index === 0 ? null : bands[index - 1].upper
  if (lower === null && band.upper === null) return 'Todos los valores numéricos'
  if (lower === null) return `< ${band.upper}`
  if (band.upper === null) return `≥ ${lower}`
  return `${lower} ≤ valor < ${band.upper}`
}
export function scientificColor(science: ScientificView, value: unknown): string {
  const bucket = scientificBucket(science, value)
  return bucket < 0 ? science.missingColor : science.kind === 'numeric' ? science.bands[bucket].color : science.categories[bucket].color
}
export function scientificBucket(science: ScientificView, value: unknown): number {
  if (science.kind === 'numeric') {
    const number = numericValue(value)
    if (number === null) return -1
    return science.bands.findIndex((band) => band.upper === null || number < band.upper)
  }
  if (value === null || value === undefined || Array.isArray(value) || typeof value === 'object') return -1
  return science.categories.findIndex((category) => category.value === String(value))
}
const isColor = (value: unknown): value is string => typeof value === 'string' && /^#[0-9a-f]{6}$/i.test(value)
export function validateMapConfiguration(config: MapConfiguration): string[] {
  const errors: string[] = []
  if (!config.basemaps.length || config.basemaps.some((id) => !Object.hasOwn(BASEMAPS, id)) || !config.basemaps.includes(config.initialBasemap)) errors.push('Selecciona al menos un mapa base y un fondo inicial permitido.')
  if (config.initialView === 'science' && !config.science) errors.push('La vista de resultados inicial necesita un dato seleccionado.')
  const science = config.science
  if (!science) return errors
  if (!science.fieldId || !science.title.trim()) errors.push('Selecciona una variable y escribe el título de la leyenda.')
  if (!isColor(science.missingColor)) errors.push('El color de valores ausentes no es válido.')
  if (science.kind === 'numeric') {
    if (!science.bands.length || science.bands.length > 12 || science.bands.at(-1)?.upper !== null) errors.push('Define entre 1 y 12 intervalos; el último debe quedar abierto.')
    let previous = -Infinity
    for (const [index, band] of science.bands.entries()) {
      if (!isColor(band.color)) errors.push('Hay colores de intervalos no válidos.')
      if (index < science.bands.length - 1) {
        if (band.upper === null || !Number.isFinite(band.upper) || band.upper <= previous) errors.push('Los límites deben ser números finitos estrictamente crecientes.')
        previous = band.upper ?? previous
      }
    }
  } else {
    if (!science.categories.length || science.categories.length > 50) errors.push('Define entre 1 y 50 categorías.')
    const seen = new Set<string>()
    for (const category of science.categories) {
      if (!category.value || seen.has(category.value) || !isColor(category.color)) errors.push('Revisa los valores únicos y los colores de las categorías.')
      seen.add(category.value)
    }
  }
  return [...new Set(errors)]
}
/** Reject unknown versions/malformed persisted configuration instead of silently publishing defaults. */
export function readMapConfiguration(value: unknown): MapConfiguration | null {
  if (!value || typeof value !== 'object') return null
  const candidate = value as MapConfiguration
  if (candidate.version !== 1 || !['general', 'science'].includes(candidate.initialView) ||
      !Array.isArray(candidate.basemaps) || candidate.basemaps.length > 4 ||
      new Set(candidate.basemaps).size !== candidate.basemaps.length || !('science' in candidate)) return null
  try {
    if (candidate.science && (!['numeric', 'category'].includes(candidate.science.kind) ||
      !Array.isArray(candidate.science.bands) || !Array.isArray(candidate.science.categories))) return null
    if (candidate.science) {
      const science = candidate.science
      if (typeof science.fieldId !== 'string' || !/^[a-zA-Z0-9_-]{1,100}$/.test(science.fieldId) ||
        typeof science.title !== 'string' || science.title.length > 120 ||
        typeof science.unit !== 'string' || science.unit.length > 30 ||
        typeof science.palette !== 'string' || !Object.hasOwn(MAP_PALETTES, science.palette) ||
        science.bands.some(band => !band || typeof band.label !== 'string' || band.label.length > 80) ||
        science.categories.some(category => !category || typeof category.value !== 'string' || typeof category.label !== 'string' || category.label.length > 160)) return null
    }
    return validateMapConfiguration(candidate).length ? null : candidate
  } catch { return null }
}
export function canUseScientificField(field: { answer_type: string; public?: boolean; is_private?: boolean; private?: boolean }): boolean {
  return field.public !== false && !field.is_private && !field.private && ['NUM', 'INT', 'FLOAT', 'CHOICE', 'BOOL'].includes(field.answer_type)
}
