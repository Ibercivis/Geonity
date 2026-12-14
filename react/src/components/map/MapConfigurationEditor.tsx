import { useEffect, useMemo, useRef, useState } from 'react'
import { useQuery } from '@tanstack/react-query'
import {
  ChartBarIcon as ChartColumn,
  CaretDownIcon as ChevronDown,
  EyeIcon as Eye,
  StackIcon as Layers,
  MapTrifoldIcon as MapIcon,
  PlusIcon as Plus,
  ArrowCounterClockwiseIcon as RotateCcw,
  FloppyDiskIcon as Save,
  TrashIcon as Trash2,
  XIcon as X,
} from '@phosphor-icons/react'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Switch } from '@/components/ui/switch'
import { useAuthStore } from '@/store/auth'
import { projectsApi } from '@/api/projects'
import type { Observation } from '@/types'
import { ProjectMap } from './ProjectMap'
import {
  automaticBands,
  BASEMAPS,
  bandLabel,
  createScientificView,
  defaultMapConfiguration,
  MAP_PALETTES,
  observationValue,
  readMapConfiguration,
  validateMapConfiguration,
  type BasemapId,
  type MapConfiguration,
  type MapVariable,
  type ScientificView,
} from './mapConfiguration'
import { loadMapDraft, saveMapDraft } from './mapDraftStorage'
import { useMapWorkspaceHeight } from '@/hooks/use-map-workspace-height'

interface Props {
  projectId: number | null
  fieldFormId?: number | null
  fields: MapVariable[]
  fuzzy: boolean
  canEdit: boolean
  hasObservations: boolean
  publishedConfiguration?: unknown
  onDirtyChange?: (dirty: boolean) => void
}

function demoObservations(variable?: MapVariable): Observation[] {
  return Array.from({ length: 48 }, (_, index) => ({
    id: -10000 - index,
    geoposition: `POINT (${-2.6 + (index % 8) * 0.38} ${40.2 + Math.floor(index / 8) * 0.28})`,
    field_form: 0,
    timestamp: '',
    created_at: '',
    images: [],
    admin_values: [],
    is_mine: index % 9 === 0,
    data: variable
      ? [
          {
            key: variable.id,
            value:
              variable.kind === 'numeric'
                ? (index * 17) % 113
                : (variable.choices[index % Math.max(1, variable.choices.length)]?.value ?? null),
          },
        ]
      : [],
  }))
}

export function MapConfigurationEditor({
  projectId,
  fieldFormId,
  fields,
  fuzzy,
  canEdit,
  hasObservations,
  publishedConfiguration,
  onDirtyChange,
}: Props) {
  const userId = useAuthStore((state) => state.user?.pk)
  const [draft, setConfiguration] = useState<MapConfiguration>(
    () =>
      loadMapDraft(projectId, userId) ??
      readMapConfiguration(publishedConfiguration) ??
      defaultMapConfiguration(),
  )
  const [automaticField, setAutomaticField] = useState<string | null>(null)
  const changed = useRef(false)
  const workspaceRef = useMapWorkspaceHeight()
  const [advanced, setAdvanced] = useState(false)
  const [customize, setCustomize] = useState(false)
  const [participant, setParticipant] = useState(false)
  const [source, setSource] = useState<'demo' | 'real'>(
    projectId && hasObservations ? 'real' : 'demo',
  )
  const [notice, setNotice] = useState('')
  const [selection, setSelection] = useState<Observation | null>(null)
  const [hexZoom, setHexZoom] = useState(5)
  useEffect(() => {
    // Synchronize the external account/project draft only until editing starts.
    if (!changed.current) {
      // eslint-disable-next-line react-hooks/set-state-in-effect
      setConfiguration(
        loadMapDraft(projectId, userId) ??
          readMapConfiguration(publishedConfiguration) ??
          defaultMapConfiguration(),
      )
    }
  }, [projectId, userId, publishedConfiguration])

  const variable = fields.find((field) => field.id === draft.science?.fieldId)
  const fullObservations = useQuery({
    queryKey: ['map-editor-values', fieldFormId],
    queryFn: () => projectsApi.getObservations(fieldFormId!),
    enabled: source === 'real' && !!fieldFormId && canEdit && !fuzzy && !!draft.science,
    staleTime: 60_000,
  })
  const points = useQuery({
    queryKey: ['map-points', fieldFormId],
    queryFn: () => projectsApi.getMapPoints(fieldFormId!),
    enabled: source === 'real' && !!fieldFormId && canEdit && !fuzzy && !draft.science,
    staleTime: 60_000,
  })
  const hexagons = useQuery({
    queryKey: ['hex-observations', fieldFormId, hexZoom],
    queryFn: () => projectsApi.getHexObservations(fieldFormId!, hexZoom),
    enabled: source === 'real' && !!fieldFormId && canEdit && fuzzy,
    staleTime: 60_000,
  })
  const demo = useMemo(() => demoObservations(variable), [variable])
  const actual = useMemo<Observation[]>(() => {
    if (draft.science)
      return Array.isArray(fullObservations.data) ? fullObservations.data.slice(0, 1000) : []
    return (points.data ?? []).slice(0, 1000).map((point) => ({
      id: point.id,
      geoposition: `POINT (${point.lon} ${point.lat})`,
      field_form: fieldFormId!,
      timestamp: '',
      created_at: '',
      images: [],
      admin_values: [],
      is_mine: point.is_mine ?? false,
      data: [],
    }))
  }, [draft.science, fullObservations.data, points.data, fieldFormId])
  const observations = source === 'demo' ? demo : actual
  const values = useMemo(
    () => observations.map((obs) => observationValue(obs.data, variable?.id ?? '')),
    [observations, variable],
  )
  const configuration = useMemo(
    () =>
      automaticField === draft.science?.fieldId && draft.science?.kind === 'numeric'
        ? {
            ...draft,
            science: { ...draft.science, bands: automaticBands(values, draft.science.palette) },
          }
        : draft,
    [draft, automaticField, values],
  )
  const errors = validateMapConfiguration(configuration)
  if (configuration.science && !variable)
    errors.push(
      'La variable ya no está en el formulario. Selecciónala de nuevo antes de guardar el borrador.',
    )
  if (configuration.science && variable && configuration.science.kind !== variable.kind)
    errors.push('El tipo de la pregunta ha cambiado. Vuelve a seleccionar la variable del mapa.')
  if (fuzzy && configuration.initialView === 'science')
    errors.push(
      'Selecciona la vista general como inicio: la vista de resultados por H3 requiere integración adicional.',
    )
  const previewConfig = errors.length ? defaultMapConfiguration() : configuration
  const loading =
    source === 'real' && (fullObservations.isFetching || points.isFetching || hexagons.isFetching)
  const failed =
    source === 'real' && (fullObservations.isError || points.isError || hexagons.isError)

  function update(patch: Partial<MapConfiguration>) {
    changed.current = true
    onDirtyChange?.(true)
    setConfiguration((current) => ({ ...current, ...patch }))
    setNotice('')
  }
  function science(patch: Partial<ScientificView>) {
    if (patch.bands) setAutomaticField(null)
    if (configuration.science) update({ science: { ...configuration.science, ...patch } })
  }
  function chooseVariable(id: string) {
    const selected = fields.find((field) => field.id === id)
    if (selected)
      update({
        science: createScientificView(
          selected,
          observations.map((obs) => observationValue(obs.data, id)),
        ),
      })
    setAutomaticField(selected?.kind === 'numeric' ? id : null)
    setSelection(null)
  }
  function choosePalette(id: string) {
    const current = configuration.science
    if (!current) return
    const colors = MAP_PALETTES[id].colors
    science({
      palette: id,
      bands: current.bands.map((band, index) => ({
        ...band,
        color: colors[Math.min(index, colors.length - 1)],
      })),
      categories: current.categories.map((category, index) => ({
        ...category,
        color: colors[index % colors.length],
      })),
    })
  }
  function toggleBasemap(id: BasemapId) {
    const next = configuration.basemaps.includes(id)
      ? configuration.basemaps.filter((item) => item !== id)
      : [...configuration.basemaps, id]
    if (!next.length) return
    update({
      basemaps: next,
      initialBasemap: next.includes(configuration.initialBasemap)
        ? configuration.initialBasemap
        : next[0],
    })
  }
  function save() {
    if (!userId || !canEdit || errors.length) return
    try {
      saveMapDraft(projectId, userId, configuration)
      setConfiguration(configuration)
      setAutomaticField(null)
      changed.current = false
      onDirtyChange?.(false)
      setNotice(
        'Borrador visual guardado en este navegador. No se ha publicado ni modificado el formulario.',
      )
    } catch {
      setNotice(
        'No se ha podido guardar el borrador local. Comprueba el almacenamiento del navegador.',
      )
    }
  }

  return (
    <div
      className="mx-auto w-full max-w-[1280px] space-y-4 px-4 py-4 sm:px-6"
      data-testid="map-configuration-editor"
    >
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div>
          <div className="flex flex-wrap items-baseline gap-x-3 gap-y-1">
          <h2 className="text-lg font-semibold">Mapa del proyecto</h2>
          <p className="text-sm text-muted-foreground">
            Elige qué datos mostrar y cómo distinguirlos con colores.
          </p>
          </div>
          <p className="mt-1 text-xs text-amber-800" role="note">
            <strong>Borrador local.</strong> Esta configuración todavía no se guarda en el servidor
            ni se publica para los participantes.
          </p>
        </div>
        <Button
          type="button"
          variant={participant ? 'default' : 'outline'}
          size="sm"
          onClick={() => setParticipant(!participant)}
        >
          <Eye className="mr-2 h-4 w-4" />
          {participant ? 'Volver al editor' : 'Vista participante'}
        </Button>
      </div>
      {!canEdit && (
        <p role="status" className="text-sm text-muted-foreground">
          {projectId === null
            ? 'Necesitas un proyecto existente con identificadores de preguntas persistentes para configurar el mapa.'
            : 'Solo el creador y los administradores pueden configurar el mapa de este proyecto.'}
        </p>
      )}
      <div
        ref={workspaceRef}
        data-map-editor-grid
        className={`grid gap-6 xl:h-[min(62dvh,600px)] xl:min-h-[480px] ${participant ? '' : 'xl:grid-cols-[340px_minmax(0,1fr)]'}`}
      >
        {!participant && (
          <aside className="rounded-2xl border bg-muted/20 xl:min-h-0 xl:overflow-y-auto">
            <div className="space-y-6 p-5">
              <section className="space-y-4">
                <h3 className="flex items-center gap-2 text-sm font-semibold">
                  <MapIcon className="h-4 w-4 text-primary" />
                  Vistas disponibles
                </h3>
                <div className="flex items-center justify-between rounded-xl border bg-background p-3">
                  <div>
                    <p className="text-sm font-medium">Todas las observaciones</p>
                    <p className="text-xs text-muted-foreground">Vista general de Geonity</p>
                  </div>
                  <span className="rounded-full bg-primary/10 px-2 py-1 text-[10px] font-semibold text-primary">
                    Siempre
                  </span>
                </div>
                <div className="flex items-center justify-between gap-3 rounded-xl border bg-background p-3">
                  <Label htmlFor="science-view" className="space-y-1">
                    <span className="flex items-center gap-2">
                      <ChartColumn className="h-4 w-4 text-violet-600" />
                      Vista de resultados
                    </span>
                    <span className="block text-xs font-normal leading-relaxed text-muted-foreground">
                      Colorea las observaciones según un dato
                    </span>
                  </Label>
                  <Switch
                    id="science-view"
                    checked={!!configuration.science}
                    disabled={!canEdit || !fields.length}
                    onCheckedChange={(enabled) =>
                      enabled
                        ? chooseVariable(fields[0].id)
                        : update({ science: null, initialView: 'general' })
                    }
                  />
                </div>
                {!fields.length && (
                  <p className="text-xs text-muted-foreground">
                    Añade una pregunta numérica o de selección única en Campos. Los campos privados
                    y administrativos no se ofrecen aquí.
                  </p>
                )}
                {configuration.science && (
                  <div className="space-y-4 rounded-xl border bg-background p-4">
                    <div className="space-y-2">
                      <Label htmlFor="legend-title">Nombre de la vista</Label>
                      <Input
                        id="legend-title"
                        value={configuration.science.title}
                        maxLength={120}
                        onChange={(e) => science({ title: e.target.value })}
                        disabled={!canEdit}
                        placeholder="Por ejemplo, Nitratos del agua"
                      />
                      <p className="text-xs leading-relaxed text-muted-foreground">
                        Elige un nombre para identificar esta vista y su leyenda en el borrador local.
                      </p>
                    </div>
                    <Label htmlFor="map-variable">Dato que quieres mostrar</Label>
                    <select
                      id="map-variable"
                      className="geonity-field h-10 w-full rounded-lg border bg-background px-2 text-sm"
                      value={variable?.id ?? ''}
                      onChange={(e) => chooseVariable(e.target.value)}
                      disabled={!canEdit}
                    >
                      <option value="" disabled>
                        Selecciona una variable
                      </option>
                      {fields.map((field) => (
                        <option key={field.id} value={field.id}>
                          {field.label}
                        </option>
                      ))}
                    </select>
                    <button
                      type="button"
                      className="flex w-full items-center justify-between py-2 text-left text-xs font-semibold text-primary"
                      onClick={() => setCustomize(!customize)}
                      aria-expanded={customize}
                    >
                      Personalizar leyenda y colores
                      <ChevronDown className="h-4 w-4" />
                    </button>
                    {customize && (
                      <div className="space-y-3 border-t pt-3">
                        <Label>Paleta de colores</Label>
                        <div className="grid grid-cols-2 gap-2">
                          {Object.entries(MAP_PALETTES).map(([id, palette]) => (
                            <button
                              type="button"
                              disabled={!canEdit}
                              key={id}
                              onClick={() => choosePalette(id)}
                              className={`rounded-lg border p-2 text-left text-[11px] ${configuration.science?.palette === id ? 'ring-2 ring-primary ring-offset-1' : ''}`}
                              aria-pressed={configuration.science?.palette === id}
                              aria-label={`Paleta ${palette.label}`}
                            >
                              <span className="mb-1 flex h-3 overflow-hidden rounded">
                                {palette.colors.map((color) => (
                                  <span
                                    key={color}
                                    className="flex-1"
                                    style={{ backgroundColor: color }}
                                  />
                                ))}
                              </span>
                              {palette.label}
                            </button>
                          ))}
                        </div>
                        <p className="text-xs leading-relaxed text-muted-foreground">
                          {configuration.science.kind === 'numeric'
                            ? 'Los colores agrupan cantidades en rangos. Los límites sugeridos solo organizan los datos: no indican si un resultado es bueno o malo.'
                            : 'Cada opción tiene un color: por ejemplo, un tipo de suelo o una respuesta sí/no. Los datos sin valor se distinguen en gris.'}
                        </p>

                        <Label htmlFor="legend-unit">Unidad (opcional)</Label>
                        <Input
                          id="legend-unit"
                          value={configuration.science.unit}
                          maxLength={30}
                          onChange={(e) => science({ unit: e.target.value })}
                          disabled={!canEdit}
                          placeholder="mg/L, µS/cm…"
                        />
                        {configuration.science.kind === 'numeric' ? (
                          <>
                            <div className="flex items-center justify-between">
                              <Label>Intervalos numéricos</Label>
                              <button
                                type="button"
                                disabled={!canEdit}
                                className="text-xs text-primary"
                                onClick={() =>
                                  science({
                                    bands: automaticBands(values, configuration.science!.palette),
                                  })
                                }
                              >
                                Proponer cortes
                              </button>
                            </div>
                            <p className="text-[11px] text-muted-foreground">
                              Cada límite superior queda fuera del intervalo y entra en el
                              siguiente. Se admiten negativos y decimales.
                            </p>
                            {configuration.science.bands.map((band, index) => (
                              <div key={index} className="space-y-1 rounded-lg border p-2">
                                <div className="flex items-center gap-2">
                                  <input
                                    type="color"
                                    aria-label={`Color intervalo ${index + 1}`}
                                    value={band.color}
                                    disabled={!canEdit}
                                    onChange={(e) =>
                                      science({
                                        bands: configuration.science!.bands.map((item, i) =>
                                          i === index ? { ...item, color: e.target.value } : item,
                                        ),
                                      })
                                    }
                                    className="geonity-field h-8 w-8 shrink-0 cursor-pointer rounded border p-0.5"
                                  />
                                  {band.upper === null ? (
                                    <span className="flex-1 text-xs">Sin límite superior</span>
                                  ) : (
                                    <Input
                                      type="number"
                                      step="any"
                                      aria-label={`Límite superior ${index + 1}`}
                                      value={band.upper}
                                      disabled={!canEdit}
                                      onChange={(e) =>
                                        science({
                                          bands: configuration.science!.bands.map((item, i) =>
                                            i === index
                                              ? {
                                                  ...item,
                                                  upper:
                                                    e.target.value === ''
                                                      ? NaN
                                                      : Number(e.target.value),
                                                }
                                              : item,
                                          ),
                                        })
                                      }
                                    />
                                  )}
                                  {band.upper !== null && (
                                    <button
                                      type="button"
                                      aria-label={`Eliminar límite ${index + 1}`}
                                      disabled={!canEdit}
                                      onClick={() =>
                                        science({
                                          bands: configuration.science!.bands.filter(
                                            (_, i) => i !== index,
                                          ),
                                        })
                                      }
                                    >
                                      <Trash2 className="h-3.5 w-3.5" />
                                    </button>
                                  )}
                                </div>
                                <p className="text-[10px] text-muted-foreground">
                                  {bandLabel(configuration.science!.bands, index)}
                                </p>
                                <Input
                                  aria-label={`Etiqueta intervalo ${index + 1}`}
                                  placeholder="Etiqueta opcional"
                                  value={band.label}
                                  maxLength={80}
                                  disabled={!canEdit}
                                  onChange={(e) =>
                                    science({
                                      bands: configuration.science!.bands.map((item, i) =>
                                        i === index ? { ...item, label: e.target.value } : item,
                                      ),
                                    })
                                  }
                                />
                              </div>
                            ))}
                            <Button
                              type="button"
                              variant="outline"
                              size="sm"
                              className="w-full"
                              disabled={!canEdit || configuration.science.bands.length >= 12}
                              onClick={() => {
                                const bands = configuration.science!.bands
                                const previous = bands.at(-2)?.upper ?? 0
                                science({
                                  bands: [
                                    ...bands.slice(0, -1),
                                    {
                                      upper: previous + Math.max(1, Math.abs(previous) * 0.25),
                                      color:
                                        MAP_PALETTES[configuration.science!.palette]?.colors[2] ??
                                        '#3182BD',
                                      label: '',
                                    },
                                    bands.at(-1)!,
                                  ],
                                })
                              }}
                            >
                              <Plus className="mr-1 h-3 w-3" />
                              Añadir intervalo
                            </Button>
                          </>
                        ) : (
                          configuration.science.categories.map((category, index) => (
                            <div className="flex items-center gap-2" key={category.value}>
                              <input
                                type="color"
                                aria-label={`Color ${category.label}`}
                                value={category.color}
                                disabled={!canEdit}
                                onChange={(e) =>
                                  science({
                                    categories: configuration.science!.categories.map((item, i) =>
                                      i === index ? { ...item, color: e.target.value } : item,
                                    ),
                                  })
                                }
                                className="geonity-field h-8 w-8 shrink-0"
                              />
                              <Input
                                aria-label={`Etiqueta ${category.value}`}
                                value={category.label}
                                disabled={!canEdit}
                                onChange={(e) =>
                                  science({
                                    categories: configuration.science!.categories.map((item, i) =>
                                      i === index ? { ...item, label: e.target.value } : item,
                                    ),
                                  })
                                }
                              />
                            </div>
                          ))
                        )}
                        <label className="flex items-center justify-between gap-2 text-xs">
                          Sin valor / no clasificado
                          <input
                            type="color"
                            aria-label="Color de valores ausentes"
                            value={configuration.science.missingColor}
                            disabled={!canEdit}
                            onChange={(e) => science({ missingColor: e.target.value })}
                            className="geonity-field h-8 w-8"
                          />
                        </label>
                      </div>
                    )}
                  </div>
                )}
              </section>
              <section className="space-y-2 border-t pt-4">
                <h3 className="text-sm font-semibold">Vista inicial</h3>
                <select
                  aria-label="Vista inicial"
                  className="geonity-field h-10 w-full rounded-lg border bg-background px-2 text-sm"
                  value={configuration.initialView}
                  disabled={!canEdit}
                  onChange={(e) =>
                    update({ initialView: e.target.value as MapConfiguration['initialView'] })
                  }
                >
                  <option value="general">Todas las observaciones</option>
                  {configuration.science && !fuzzy && (
                    <option value="science">
                      {configuration.science.title.trim() || 'Vista de resultados'}
                    </option>
                  )}
                </select>
              </section>
              <section className="border-t pt-4">
                <button
                  type="button"
                  className="flex w-full items-center justify-between text-sm font-semibold"
                  onClick={() => setAdvanced(!advanced)}
                  aria-expanded={advanced}
                >
                  <span className="flex items-center gap-2">
                    <Layers className="h-4 w-4" />
                    Cartografía avanzada
                  </span>
                  <ChevronDown className="h-4 w-4" />
                </button>
                {advanced && (
                  <div className="mt-3 space-y-3">
                    <p className="text-xs text-muted-foreground">
                      Fondos disponibles para los participantes
                    </p>
                    {Object.entries(BASEMAPS).map(([id, base]) => (
                      <label key={id} className="flex items-start gap-2 text-xs">
                        <input
                          type="checkbox"
                          className="mt-0.5"
                          checked={configuration.basemaps.includes(id as BasemapId)}
                          disabled={
                            !canEdit ||
                            (configuration.basemaps.length === 1 &&
                              configuration.basemaps[0] === id)
                          }
                          onChange={() => toggleBasemap(id as BasemapId)}
                        />
                        <span>
                          {base.label}
                          <small className="block text-muted-foreground">{base.description}</small>
                        </span>
                      </label>
                    ))}
                    <Label htmlFor="initial-basemap">Mapa base inicial</Label>
                    <select
                      id="initial-basemap"
                      className="geonity-field h-10 w-full rounded-lg border bg-background px-2 text-sm"
                      value={configuration.initialBasemap}
                      disabled={!canEdit}
                      onChange={(e) => update({ initialBasemap: e.target.value as BasemapId })}
                    >
                      {configuration.basemaps.map((id) => (
                        <option key={id} value={id}>
                          {BASEMAPS[id].label}
                        </option>
                      ))}
                    </select>
                    <p className="text-[11px] leading-relaxed text-muted-foreground">
                      Fondos Mapbox con atribución. Las imágenes varían según la zona; no se
                      garantiza ortofoto de una fecha o resolución concreta. Agua, vegetación y
                      otras capas temáticas quedan para otra iteración.
                    </p>
                  </div>
                )}
              </section>
              {errors.length > 0 && (
                <ul role="alert" className="space-y-1 text-xs text-destructive-text">
                  {errors.map((error) => (
                    <li key={error}>{error}</li>
                  ))}
                </ul>
              )}
              <Button
                type="button"
                className="w-full"
                disabled={!canEdit || !userId || errors.length > 0}
                onClick={save}
              >
                <Save className="mr-2 h-4 w-4" />
                Guardar borrador del mapa
              </Button>
              <button
                type="button"
                className="flex items-center gap-2 text-xs text-muted-foreground"
                onClick={() => {
                  update(defaultMapConfiguration())
                  setSelection(null)
                }}
                disabled={!canEdit}
              >
                <RotateCcw className="h-3 w-3" />
                Restablecer vista general
              </button>
              {notice && (
                <p role="status" className="text-xs leading-relaxed text-primary">
                  {notice}
                </p>
              )}
            </div>
          </aside>
        )}
        <section
          className="order-first flex min-w-0 flex-col overflow-hidden rounded-2xl border bg-background xl:order-none xl:min-h-0"
          aria-label="Previsualización del mapa"
        >
          <div className="flex flex-wrap items-center justify-between gap-2 border-b px-4 py-3">
            <div>
              <p className="text-xs font-semibold">
                {participant ? 'Así lo verá el participante' : 'Previsualización del mapa'}
              </p>
              <p className="mt-0.5 text-[11px] text-muted-foreground">
                {source === 'demo'
                  ? 'Datos simulados · no son observaciones científicas'
                  : `Datos reales · vista previa de hasta 1.000 registros${fuzzy ? ' agregados en H3' : ''}`}
              </p>
            </div>
            <select
              aria-label="Datos de la previsualización"
              className="geonity-field h-9 max-w-full rounded-lg border bg-background px-2 text-xs"
              value={source}
              onChange={(e) => {
                setSource(e.target.value as 'demo' | 'real')
                setSelection(null)
              }}
            >
              <option value="demo">Datos simulados</option>
              {!!projectId && !!fieldFormId && canEdit && (
                <option value="real">Observaciones reales</option>
              )}
            </select>
          </div>
          {fuzzy && (
            <div className="border-b bg-violet-50 px-4 py-2 text-xs text-violet-950">
              Ubicación difusa: se muestran áreas y recuentos. La API no proporciona valores
              científicos agregados por hexágono; esa vista no se simula con coordenadas exactas.
            </div>
          )}
          {(loading || failed) && (
            <div role="status" className="border-b px-4 py-2 text-xs">
              {failed
                ? 'No se han podido cargar los datos reales. No se han sustituido por datos simulados.'
                : 'Cargando datos reales…'}
            </div>
          )}
          <div data-map-canvas className="relative h-[440px] min-h-[360px] xl:h-auto xl:min-h-0 xl:flex-1">
            {fuzzy && source === 'demo' ? (
              <div className="flex h-full flex-col items-center justify-center gap-3 bg-muted/20 p-8 text-center">
                <MapIcon className="h-10 w-10 text-violet-500" />
                <h3 className="font-semibold">Previsualización de ubicación difusa</h3>
                <p className="max-w-sm text-sm text-muted-foreground">
                  Guarda el proyecto y consulta sus áreas H3 con observaciones reales. No se generan
                  ubicaciones exactas ficticias para esta vista.
                </p>
              </div>
            ) : (
              <ProjectMap
                key={`${configuration.initialView}:${configuration.initialBasemap}:${source}`}
                presentation
                configuration={previewConfig}
                observations={fuzzy ? [] : observations}
                fuzzy={fuzzy}
                hexObservations={hexagons.data ?? []}
                onZoomChange={setHexZoom}
                onObservationClick={setSelection}
                selectedObsId={selection?.id}
                fitData
                scienceDisabledReason={fuzzy ? 'La API H3 solo proporciona recuentos.' : undefined}
              />
            )}
            {source === 'demo' && !fuzzy && (
              <span className="absolute right-3 bottom-10 z-10 rounded-full border border-amber-200 bg-amber-50 px-3 py-1 text-[10px] font-bold text-amber-900">
                DATOS SIMULADOS
              </span>
            )}
            {selection && !fuzzy && (
              <div className="absolute right-3 bottom-20 z-20 max-w-64 rounded-xl border bg-background p-4 shadow-lg">
                <div className="flex items-center justify-between gap-4">
                  <strong className="text-sm">
                    {source === 'demo'
                      ? 'Registro de demostración'
                      : `Observación #${selection.id}`}
                  </strong>
                  <button
                    type="button"
                    aria-label="Cerrar observación de previsualización"
                    onClick={() => setSelection(null)}
                  >
                    <X className="h-4 w-4" />
                  </button>
                </div>
                <p className="mt-2 text-xs">
                  {variable
                    ? `${variable.label}: ${String(observationValue(selection.data, variable.id) ?? 'Sin valor')}`
                    : 'Selecciona una variable para explorar su representación.'}
                </p>
                {source === 'demo' && (
                  <p className="mt-2 text-[11px] text-muted-foreground">
                    Este registro no existe en Geonity y nunca se envía al servidor.
                  </p>
                )}
              </div>
            )}
          </div>
        </section>
      </div>
    </div>
  )
}
