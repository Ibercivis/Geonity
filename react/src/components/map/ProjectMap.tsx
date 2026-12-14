import { useState, useCallback, useMemo, useRef, useEffect } from 'react'
import Map, {
  NavigationControl,
  GeolocateControl,
  Source,
  Layer,
  type MapRef,
  type MapMouseEvent,
} from 'react-map-gl/mapbox'
import type { GeoJSONSource } from 'mapbox-gl'
import { Layers, ChartColumn, Map as MapIcon, ChevronDown, X, AlertCircle } from 'lucide-react'
import { useTranslation } from 'react-i18next'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import { config } from '@/config/env'
import { useMapResize } from '@/hooks/use-map-resize'
import type { Observation } from '@/types'
import { BASEMAPS, GENERAL_COLOR, OWN_COLOR, bandLabel, defaultMapConfiguration, readMapConfiguration, observationValue, scientificBucket, type BasemapId, type MapConfiguration, type MapViewId } from './mapConfiguration'
import {
  observationsToGeoJSON,
  hexObsToGeoJSON,
  hexCentroidsToGeoJSON,
  MAP_STYLE_STREETS,
  MAP_STYLE_SATELLITE,
  CLUSTER_RADIUS,
  CLUSTER_MAX_ZOOM,
  ownershipClusterProperties,
  clusterContainsOwn, ownPointRingPaint, ownClusterRingPaint,
  clusterCirclePaint,
  clusterCountLayout,
  clusterCountPaint,
  singleCirclePaint,
  selectedRingPaint,
  pickedMarkerPaint,
  hexFillPaint,
  hexLabelLayout,
  hexLabelPaint,
  type HexObs,
} from './mapHelpers'

import 'mapbox-gl/dist/mapbox-gl.css'
import { WorkspaceMapControls } from './WorkspaceMapControls'
import { workspaceControlLocale } from './workspaceControls'
import '@/styles/map-workspace-tools.css'

export type { HexObs }

interface ProjectMapProps {
  observations?: Observation[]
  hexObservations?: HexObs[]
  fuzzy?: boolean
  onLocationPick?: (lon: number, lat: number) => void
  onObservationClick?: (obs: Observation) => void
  onZoomChange?: (zoom: number) => void
  pickingMode?: boolean
  /** Text of the floating hint in picking mode. Defaults to t('selectLocation'). Pass null to hide it. */
  pickingHint?: string | null
  pickedLocation?: [number, number] | null
  initialViewState?: { longitude: number; latitude: number; zoom: number }
  selectedObsId?: number | null
  flyTo?: [number, number] | null
  configuration?: MapConfiguration
  presentation?: boolean
  scienceDisabledReason?: string
  knownOwnIds?: ReadonlySet<number>
  ownershipEnabled?: boolean
  fitData?: boolean
  workspaceTools?: boolean
  captureTools?: boolean
}

interface SavedView {
  longitude: number
  latitude: number
  zoom: number
}

const DEFAULT_VIEW: SavedView = { longitude: 0, latitude: 20, zoom: 2 }
const MAP_VIEW_KEY = 'geonity_map_view'

function loadSavedView(): SavedView | null {
  try {
    const raw = sessionStorage.getItem(MAP_VIEW_KEY)
    if (!raw) return null
    const parsed = JSON.parse(raw) as Partial<SavedView>
    if (
      typeof parsed.longitude !== 'number' ||
      typeof parsed.latitude !== 'number' ||
      typeof parsed.zoom !== 'number'
    ) return null
    return { longitude: parsed.longitude, latitude: parsed.latitude, zoom: parsed.zoom }
  } catch {
    return null
  }
}

function saveView(view: SavedView) {
  try {
    sessionStorage.setItem(MAP_VIEW_KEY, JSON.stringify(view))
  } catch { /* ignore */ }
}

export function ProjectMap({
  observations = [],
  hexObservations = [],
  fuzzy = false,
  onLocationPick,
  onObservationClick,
  onZoomChange,
  pickingMode = false,
  pickingHint,
  pickedLocation,
  initialViewState,
  selectedObsId,
  flyTo,
  configuration,
  presentation = false,
  scienceDisabledReason,
  fitData = false,
  knownOwnIds,
  ownershipEnabled = true,
  workspaceTools = false,
  captureTools = false,
}: ProjectMapProps) {
  const { t } = useTranslation()
  const mapRef = useRef<MapRef>(null)
  const containerRef = useMapResize(mapRef)
  const [satellite, setSatellite] = useState(false)
  const visual = useMemo(() => readMapConfiguration(configuration) ?? defaultMapConfiguration(), [configuration])
  const [view, setView] = useState<MapViewId>(visual.initialView)
  const [basemap, setBasemap] = useState<BasemapId>(visual.initialBasemap)
  const [legend, setLegend] = useState(true)
  const [basePicker, setBasePicker] = useState(false)
  const [mapError, setMapError] = useState(false)
  const [mapReady, setMapReady] = useState(false)
  const [mapAttempt, setMapAttempt] = useState(0)
  const [dataFilter, setDataFilter] = useState<{ fieldId: string; bucket: number } | null>(null)
  const fitted = useRef(false)
  useEffect(() => {
    if (!presentation || mapReady || !config.mapboxToken) return
    const timeout = window.setTimeout(() => setMapError(true), 15_000)
    return () => window.clearTimeout(timeout)
  }, [presentation, mapReady, mapAttempt])
  const scientific = presentation && view === 'science' && !!visual.science && !fuzzy && !scienceDisabledReason
  const selectedBasemap = visual.basemaps.includes(basemap) ? basemap : visual.initialBasemap
  const filteredObservations = useMemo(() => !scientific || !visual.science || dataFilter?.fieldId !== visual.science.fieldId
    ? observations : observations.filter((obs) => scientificBucket(visual.science!, observationValue(obs.data, visual.science!.fieldId)) === dataFilter.bucket), [observations, scientific, visual.science, dataFilter])
  const activeBucket = scientific && dataFilter?.fieldId === visual.science?.fieldId ? dataFilter?.bucket : null
  const selectBucket = (bucket: number) => setDataFilter(activeBucket === bucket ? null : { fieldId: visual.science!.fieldId, bucket })
  const [tooltip, setTooltip] = useState<{ x: number; y: number; content: string } | null>(null)
  const lastEmittedZoom = useRef<number | null>(null)

  const initialView = useMemo(
    () => initialViewState ?? loadSavedView() ?? DEFAULT_VIEW,
    // eslint-disable-next-line react-hooks/exhaustive-deps
    []
  )

  // GeoJSON data sources
  const observationsGeoJSON = useMemo(() => observationsToGeoJSON(fuzzy ? [] : filteredObservations, scientific ? visual.science : null, knownOwnIds, ownershipEnabled), [filteredObservations, fuzzy, scientific, visual.science, knownOwnIds, ownershipEnabled])
  const hexGeoJSON = useMemo(() => hexObsToGeoJSON(hexObservations), [hexObservations])
  const hexLabelsGeoJSON = useMemo(() => hexCentroidsToGeoJSON(hexObservations), [hexObservations])

  const pickedGeoJSON = useMemo(
    () => ({
      type: 'FeatureCollection' as const,
      features: pickedLocation
        ? [{
            type: 'Feature' as const,
            geometry: { type: 'Point' as const, coordinates: pickedLocation },
            properties: {},
          }]
        : [],
    }),
    [pickedLocation]
  )

  // flyTo prop → imperative map call
  useEffect(() => {
    if (!flyTo) return
    const map = mapRef.current
    if (!map) return
    map.flyTo({
      center: flyTo,
      zoom: Math.max(map.getZoom(), 13),
      duration: 600,
    })
  }, [flyTo])

  const handleMoveEnd = useCallback(() => {
    const map = mapRef.current
    if (!map) return
    const c = map.getCenter()
    const zoom = map.getZoom()
    saveView({ longitude: c.lng, latitude: c.lat, zoom })
    if (onZoomChange && fuzzy) {
      const rounded = Math.round(zoom)
      if (rounded !== lastEmittedZoom.current) {
        lastEmittedZoom.current = rounded
        onZoomChange(rounded)
      }
    }
  }, [fuzzy, onZoomChange])

  const fitObservations = useCallback(() => {
    if (!fitData || fitted.current || !mapRef.current) return
    const coordinates = fuzzy ? hexObservations.map((hex) => hex.centroid) : observationsGeoJSON.features.map((point) => point.geometry.coordinates)
    if (!coordinates.length) return
    const bounds = coordinates.reduce((box, [lon, lat]) => [Math.min(box[0], lon), Math.min(box[1], lat), Math.max(box[2], lon), Math.max(box[3], lat)], [Infinity, Infinity, -Infinity, -Infinity])
    fitted.current = true
    mapRef.current.fitBounds([[bounds[0], bounds[1]], [bounds[2], bounds[3]]], { padding: 70, maxZoom: 12, duration: 0 })
  }, [fitData, fuzzy, hexObservations, observationsGeoJSON])
  useEffect(() => { if (mapRef.current?.isStyleLoaded()) fitObservations() }, [fitObservations])

  const handleClick = useCallback(
    (e: MapMouseEvent) => {
      const feature = e.features?.[0]
      if (feature) {
        const props = feature.properties as {
          cluster?: boolean
          cluster_id?: number
          obsId?: number
        } | null
        if (props?.cluster && props.cluster_id !== undefined) {
          const source = mapRef.current?.getSource('observations') as GeoJSONSource | undefined
          if (!source) return
          source.getClusterExpansionZoom(props.cluster_id, (err, zoom) => {
            if (err || zoom == null) return
            const geom = feature.geometry as unknown as { coordinates: [number, number] }
            mapRef.current?.easeTo({ center: geom.coordinates, zoom, duration: 300 })
          })
          return
        }
        if (props?.obsId !== undefined && onObservationClick) {
          const obs = observations.find((o) => o.id === props.obsId)
          if (obs) onObservationClick(obs)
          return
        }
      }
      if (pickingMode && onLocationPick) {
        onLocationPick(e.lngLat.lng, e.lngLat.lat)
      }
    },
    [observations, onObservationClick, pickingMode, onLocationPick]
  )

  const handleMouseMove = useCallback((e: MapMouseEvent) => {
    const feature = e.features?.[0]
    if (!feature) {
      setTooltip(null)
      return
    }
    const props = feature.properties as {
      point_count?: number
      obsId?: number
      count?: number
    } | null
    let content: string | null = null
    if (props?.point_count) content = `${props.point_count} observations`
    else if (props?.obsId !== undefined) content = `Observation #${props.obsId}`
    else if (props?.count !== undefined) {
      content = `${props.count} observation${props.count !== 1 ? 's' : ''}`
    }
    if (!content) {
      setTooltip(null)
      return
    }
    setTooltip({ x: e.point.x, y: e.point.y, content })
  }, [])

  const handleMouseLeave = useCallback(() => setTooltip(null), [])

  const interactiveLayerIds = fuzzy ? ['hex-fill'] : ['clusters', 'unclustered']

  const singlePaint = useMemo(
    () => singleCirclePaint(selectedObsId ?? null, scientific),
    [selectedObsId, scientific]
  )

  if (!config.mapboxToken) return (
    <div role="alert" className="flex h-full min-h-48 items-center justify-center bg-muted p-6 text-center text-sm">
      {t('mapConfigurationMissing')}
    </div>
  )

  return (
    <div ref={containerRef} className={`relative w-full h-full${workspaceTools || captureTools ? ' project-map-tools' : ''}${captureTools ? ' capture-map-tools' : ''}`}>
      <Map
        key={mapAttempt}
        ref={mapRef}
        mapboxAccessToken={config.mapboxToken}
        initialViewState={initialView}
        mapStyle={presentation ? BASEMAPS[selectedBasemap].style : satellite ? MAP_STYLE_SATELLITE : MAP_STYLE_STREETS}
        projection="mercator"
        {...(workspaceTools || captureTools ? { locale: workspaceControlLocale(t) } : {})}
        reuseMaps={mapAttempt === 0}
        maxTileCacheSize={50}
        interactiveLayerIds={interactiveLayerIds}
        onClick={handleClick}
        onMouseMove={handleMouseMove}
        onMouseLeave={handleMouseLeave}
        onMoveEnd={handleMoveEnd}
        onLoad={() => { setMapReady(true); setMapError(false); fitObservations(); handleMoveEnd() }}
        onError={() => setMapError(true)}
        cursor={pickingMode ? 'crosshair' : undefined}
      >
        {workspaceTools ? <WorkspaceMapControls /> : <><NavigationControl position="top-right" /><GeolocateControl position="top-right" /></>}

        {!fuzzy && (
          <Source
            id="observations"
            type="geojson"
            data={observationsGeoJSON}
            cluster
            clusterRadius={CLUSTER_RADIUS}
            clusterMaxZoom={CLUSTER_MAX_ZOOM}
            clusterProperties={ownershipClusterProperties}
          >
            <Layer
              id="clusters"
              type="circle"
              filter={['has', 'point_count']}
              paint={clusterCirclePaint}
            />
            <Layer id="own-cluster-ring" type="circle" filter={['all', ['has', 'point_count'], clusterContainsOwn]} paint={ownClusterRingPaint} />
            <Layer
              id="cluster-count"
              type="symbol"
              filter={['has', 'point_count']}
              layout={clusterCountLayout}
              paint={clusterCountPaint}
            />
            {selectedObsId != null && (
              <Layer
                id="selected-ring"
                type="circle"
                filter={['all', ['!', ['has', 'point_count']], ['==', ['get', 'obsId'], selectedObsId]]}
                paint={selectedRingPaint}
              />
            )}
            {<Layer id="own-science-ring" type="circle"
              filter={['all', ['!', ['has', 'point_count']], ['==', ['get', 'isMine'], true]]}
              paint={ownPointRingPaint} />}
            <Layer
              id="unclustered"
              type="circle"
              filter={['!', ['has', 'point_count']]}
              paint={singlePaint}
            />
          </Source>
        )}

        {fuzzy && (
          <>
            <Source id="hex" type="geojson" data={hexGeoJSON}>
              <Layer id="hex-fill" type="fill" paint={hexFillPaint} />
            </Source>
            <Source id="hex-labels" type="geojson" data={hexLabelsGeoJSON}>
              <Layer
                id="hex-labels-text"
                type="symbol"
                layout={hexLabelLayout}
                paint={hexLabelPaint}
              />
            </Source>
          </>
        )}

        {pickedLocation && (
          <Source id="picked-location" type="geojson" data={pickedGeoJSON}>
            <Layer id="picked-location-circle" type="circle" paint={pickedMarkerPaint} />
          </Source>
        )}
      </Map>

      {/* Satellite toggle */}
      {!presentation && <div data-map-capture-base={captureTools || undefined} className="absolute top-[180px] md:top-[158px] right-[10px] z-10">
        <Button
          size="icon"
          variant={satellite ? 'default' : 'outline'}
          className="bg-background/90 backdrop-blur-sm shadow-md h-10 w-10 md:h-[29px] md:w-[29px]"
          onClick={() => setSatellite((s) => !s)}
          title={satellite ? t('streets') : t('satellite')}
        >
          <Layers className="h-4 w-4 md:h-3.5 md:w-3.5" />
        </Button>
      </div>}

      {presentation && <>
        <div className="absolute top-16 md:top-4 left-3 z-10 flex max-w-[calc(100%-76px)] flex-wrap items-center gap-2">
          <div className="flex rounded-xl border bg-background/95 p-1 shadow-sm" aria-label="Vistas del mapa">
            <button type="button" className={`flex items-center gap-2 rounded-lg px-3 py-2 text-xs font-semibold ${!scientific ? 'bg-primary text-primary-foreground' : ''}`} onClick={() => setView('general')} aria-pressed={!scientific}><MapIcon className="h-4 w-4" />General</button>
            {visual.science && <button type="button" aria-label={`Vista de resultados: ${visual.science.title.trim() || 'Resultados'}`} disabled={!!scienceDisabledReason || fuzzy} title={scienceDisabledReason || (fuzzy ? 'H3 solo proporciona recuentos agregados.' : visual.science.title.trim() || 'Resultados')} className={`flex min-w-0 items-center gap-2 rounded-lg px-3 py-2 text-xs font-semibold disabled:opacity-50 ${scientific ? 'bg-primary text-primary-foreground' : ''}`} onClick={() => setView('science')} aria-pressed={scientific}><ChartColumn className="h-4 w-4 shrink-0" /><span className="max-w-[140px] truncate sm:max-w-[180px]">{visual.science.title.trim() || 'Resultados'}</span></button>}
          </div>
          <span className="rounded-full border bg-background/95 px-3 py-1.5 text-xs shadow-sm">{fuzzy ? `${hexObservations.reduce((sum, hex) => sum + hex.count, 0)} observaciones · áreas H3` : `${filteredObservations.length} observaciones${activeBucket !== null ? ` de ${observations.length}` : ''}`}</span>
        </div>
        <div data-map-base-control className="absolute top-[180px] md:top-[158px] right-[10px] z-20">
          <Button type="button" size="sm" variant="outline" className="gap-2 bg-background/95 shadow-sm" onClick={() => setBasePicker(!basePicker)} aria-expanded={basePicker}><Layers className="h-4 w-4" /><span className="hidden sm:inline">Mapa base</span><ChevronDown className="h-3 w-3" /></Button>
          {basePicker && <div className="absolute right-0 mt-2 w-52 rounded-xl border bg-background p-1 shadow-lg">
            {visual.basemaps.map((id) => <button type="button" key={id} className={`block w-full rounded-lg px-3 py-2 text-left text-sm ${selectedBasemap === id ? 'bg-primary/10 text-primary font-semibold' : 'hover:bg-muted'}`} onClick={() => { setBasemap(id); setBasePicker(false); setMapError(false) }} aria-pressed={selectedBasemap === id}>{BASEMAPS[id].label}</button>)}
          </div>}
        </div>
        {legend ? <section data-map-legend aria-label="Leyenda del mapa" className="absolute bottom-10 left-3 z-10 max-w-[min(280px,calc(100%-24px))] rounded-xl border bg-background/95 p-3 shadow-sm backdrop-blur-sm">
          <div className="mb-2 flex items-start justify-between gap-4"><strong className="text-xs">{scientific ? `${visual.science!.title}${visual.science!.unit ? ` (${visual.science!.unit})` : ''}` : 'Observaciones'}</strong><button type="button" aria-label="Ocultar leyenda" onClick={() => setLegend(false)}><X className="h-4 w-4" /></button></div>
          <div className="max-h-44 overflow-y-auto space-y-1.5 text-xs">
            {scientific ? <>
              <p className="text-[10px] text-muted-foreground">Pulsa un intervalo o categoría para filtrar.</p>
              {visual.science!.kind === 'numeric' ? visual.science!.bands.map((band, index) => <button type="button" className={`block w-full rounded p-1 text-left ${activeBucket === index ? 'bg-primary/10 ring-1 ring-primary' : ''}`} key={index} aria-pressed={activeBucket === index} onClick={() => selectBucket(index)}><LegendRow color={band.color} label={bandLabel(visual.science!.bands, index)} /></button>) : visual.science!.categories.map((category, index) => <button type="button" key={category.value} className={`block w-full rounded p-1 text-left ${activeBucket === index ? 'bg-primary/10 ring-1 ring-primary' : ''}`} aria-pressed={activeBucket === index} onClick={() => selectBucket(index)}><LegendRow color={category.color} label={category.label || category.value} /></button>)}
              <button type="button" className={`block w-full rounded p-1 text-left ${activeBucket === -1 ? 'bg-primary/10 ring-1 ring-primary' : ''}`} aria-pressed={activeBucket === -1} onClick={() => selectBucket(-1)}><LegendRow color={visual.science!.missingColor} label="Sin valor / no clasificado" /></button>
              {activeBucket !== null && <button type="button" className="py-1 text-primary underline" onClick={() => setDataFilter(null)}>Quitar filtro de leyenda</button>}
              <div className="border-t pt-2 text-muted-foreground">Grupos: número de registros, sin promediar valores científicos.</div>
            </> : <LegendRow color={GENERAL_COLOR} label={fuzzy ? 'Área agregada · sin posiciones exactas' : 'Observación'} />}
            {!fuzzy && <>
              <LegendRow color="transparent" stroke={OWN_COLOR} label={t('mapOwnPoints')} />
            </>}
          </div>
        </section> : <Button data-map-legend type="button" size="sm" variant="outline" className="absolute bottom-10 left-3 z-10 bg-background/95" onClick={() => setLegend(true)}><Layers className="mr-2 h-4 w-4" />Ver leyenda</Button>}
        {!mapReady && !mapError && <div role="status" className="pointer-events-none absolute left-1/2 top-1/2 z-10 -translate-x-1/2 -translate-y-1/2 rounded-xl border bg-background/95 px-5 py-4 text-sm shadow-sm">Cargando cartografía…</div>}
        {mapError && <div role="alert" className="absolute bottom-10 right-3 z-10 max-w-72 rounded-lg border bg-background/95 p-3 text-xs"><AlertCircle className="mb-1 h-4 w-4" />No se han podido cargar los recursos cartográficos. Comprueba la conexión y la configuración de Mapbox.<Button className="mt-3 w-full" variant="outline" size="sm" onClick={() => { fitted.current = false; setMapReady(false); setMapError(false); setMapAttempt((attempt) => attempt + 1) }}>Reintentar mapa</Button></div>}
      </>}

      {/* Picking mode hint */}
      {pickingMode && pickingHint !== null && (
        <div data-map-picking-hint className="absolute top-4 left-1/2 -translate-x-1/2 z-10 pointer-events-none">
          <Badge variant="secondary" className="shadow-md bg-background/90 backdrop-blur-sm text-foreground">
            {pickingHint ?? t('selectLocation')}
          </Badge>
        </div>
      )}

      {/* Tooltip */}
      {tooltip && (
        <div
          className="absolute z-20 bg-background border rounded px-2 py-1 text-xs shadow pointer-events-none"
          style={{ left: tooltip.x + 12, top: tooltip.y - 12 }}
        >
          {tooltip.content}
        </div>
      )}
    </div>
  )
}

function LegendRow({ color, label, stroke }: { color: string; label: string; stroke?: string }) {
  return <div className="flex min-w-0 items-center gap-2"><span className="h-3 w-3 shrink-0 rounded-full border border-black/10" style={{ backgroundColor: color, ...(stroke ? { borderColor: stroke, borderWidth: 2 } : {}) }} /><span className="min-w-0 break-words">{label}</span></div>
}
