import { useState, useEffect, useEffectEvent, useRef, useSyncExternalStore, type ComponentProps } from 'react'
import * as DialogPrimitive from '@radix-ui/react-dialog'
import { Trash2, CalendarDays, MapPin, X, ChevronLeft, ChevronRight, Copy } from '@/components/main/icons'
import { useMutation, useQueryClient } from '@tanstack/react-query'
import { useTranslation } from 'react-i18next'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import { Sheet, SheetContent, SheetTitle, SheetClose } from '@/components/ui/sheet'
import { Tooltip, TooltipContent, TooltipTrigger } from '@/components/ui/tooltip'
import { projectsApi } from '@/api/projects'
import { resolveLocalized, mediaUrl, parseGeoposition } from '@/lib/utils'
import { toast } from '@/hooks/use-toast'
import { useTranslationLang } from '@/hooks/use-translation-lang'
import { useIsMobile } from '@/hooks/use-is-mobile'
import { config } from '@/config/env'
import type { FieldForm, Observation } from '@/types'
import { coordinateText, displayedCoordinateText, observationEntries } from './observationPresentation'
import { ObservationValueRow } from './ObservationValues'
import { ObservationGallery, type ObservationPhoto } from './ObservationGallery'
import { ObservationTeamData } from './ObservationTeamData'
import '@/styles/observation-panel.css'

interface GeoPlace { country?: string; region?: string; place?: string }
const GEOCODE_CACHE_MAX = 100
const geocodeCache = new Map<string, GeoPlace>()

interface ObservationPanelProps {
  observation: Observation | null
  open: boolean
  fieldForm?: FieldForm
  projectId: number
  onClose: () => void
  observations?: Observation[]
  onNavigate?: (obs: Observation) => void
  /** Only project workspaces dock on desktop; public embeds retain their overlay. */
  workspace?: boolean
  loading?: boolean
  error?: boolean
}
const desktopQuery = '(min-width: 1024px)'
function subscribeDesktop(notify: () => void) {
  const media = window.matchMedia(desktopQuery)
  media.addEventListener('change', notify)
  return () => media.removeEventListener('change', notify)
}
const desktopSnapshot = () => window.matchMedia(desktopQuery).matches

export function ObservationPanel(props: ObservationPanelProps) {
  // A consultation keeps its content/navigation lifecycle local to the panel.
  return props.open ? <ObservationPanelSession {...props} /> : null
}

function IconAction({ label, children, ...props }: ComponentProps<typeof Button> & { label: string }) {
  return <Tooltip><TooltipTrigger asChild><Button variant="ghost" size="icon" aria-label={label} {...props}>{children}</Button></TooltipTrigger><TooltipContent>{label}</TooltipContent></Tooltip>
}

function ObservationPanelSession({ observation, open, fieldForm, onClose, observations = [], onNavigate, workspace, loading, error }: ObservationPanelProps) {
  const { t, i18n } = useTranslation()
  const lang = useTranslationLang()
  const qc = useQueryClient()
  const isMobile = useIsMobile()
  const docked = useSyncExternalStore(subscribeDesktop, desktopSnapshot, () => false) && workspace
  const heading = useRef<HTMLHeadingElement>(null)
  const header = useRef<HTMLDivElement>(null)
  const [headerFits, setHeaderFits] = useState(false)
  useEffect(() => {
    const element = header.current
    if (!docked || !element) return
    const update = () => {
      const identity = element.querySelector<HTMLElement>('.observation-identity')
      setHeaderFits(!!identity && identity.scrollHeight <= 40 && identity.scrollWidth <= identity.clientWidth && element.scrollWidth <= element.clientWidth)
    }
    const observer = new ResizeObserver(update)
    observer.observe(element)
    for (const child of element.children) observer.observe(child)
    update()
    return () => observer.disconnect()
  }, [docked, observation?.id, i18n.language])
  const previousFocus = useRef<HTMLElement | null>(null)
  const [placeState, setPlaceState] = useState<{ key: string; value: GeoPlace } | null>(null)
  const i18nLang = i18n.language?.split('-')[0] ?? 'en'
  const coords = observation ? parseGeoposition(observation.geoposition) : null
  const longitude = coords?.[0], latitude = coords?.[1]
  const geoKey = coords ? `${coords[0].toFixed(5)},${coords[1].toFixed(5)}` : ''
  const geoPlace = geocodeCache.get(geoKey) ?? (placeState?.key === geoKey ? placeState.value : null)

  // Preserve the original geocoding endpoint, rounded cache key and cache size.
  // Docking, expansion, galleries and copying add no geocoding request.
  const loadPlace = useEffectEvent((controller: AbortController) => {
    if (!geoKey || geocodeCache.has(geoKey) || !config.mapboxToken) return
    const url = `https://api.mapbox.com/geocoding/v5/mapbox.places/${longitude},${latitude}.json?types=country,region,place&language=${i18nLang}&access_token=${config.mapboxToken}`
    fetch(url, { signal: controller.signal }).then(r => r.json()).then(data => {
      const features: { place_type: string[]; text: string }[] = data.features ?? []
      const get = (type: string) => features.find(feature => feature.place_type.includes(type))?.text
      const value = { country: get('country'), region: get('region'), place: get('place') }
      if (geocodeCache.size >= GEOCODE_CACHE_MAX) geocodeCache.delete(geocodeCache.keys().next().value!)
      geocodeCache.set(geoKey, value)
      setPlaceState({ key: geoKey, value })
    }).catch(err => { if (err.name !== 'AbortError') console.error('[Geocoding]', err) })
  })
  useEffect(() => {
    const controller = new AbortController()
    loadPlace(controller)
    return () => controller.abort()
  }, [observation?.id, i18nLang])

  const deleteMutation = useMutation({
    mutationFn: (obsId: number) => projectsApi.deleteObservation(obsId),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['observations'] })
      qc.invalidateQueries({ queryKey: ['map-points'] })
      toast({ title: t('observationDeleted') })
      onClose()
    },
    onError: () => toast({ title: t('error'), variant: 'destructive' }),
  })
  const currentIndex = observation ? observations.findIndex(item => item.id === observation.id) : -1
  const canNav = observations.length > 1 && onNavigate && currentIndex >= 0
  const isFirst = currentIndex <= 0, isLast = currentIndex >= observations.length - 1
  const contentProps = {
    'aria-describedby': undefined,
    onOpenAutoFocus: (event: Event) => {
      event.preventDefault()
      previousFocus.current = document.activeElement instanceof HTMLElement && document.activeElement !== document.body ? document.activeElement : document.querySelector<HTMLCanvasElement>('.mapboxgl-canvas')
      heading.current?.focus()
    },
    onCloseAutoFocus: (event: Event) => { event.preventDefault(); if (previousFocus.current?.isConnected) previousFocus.current.focus() },
    onPointerDownOutside: (event: Event) => event.preventDefault(),
    onInteractOutside: (event: Event) => event.preventDefault(),
  }
  const content = <>
    {isMobile && <div aria-hidden className="mx-auto mt-2 h-1 w-10 rounded-full bg-muted-foreground/30 shrink-0" />}
    <div ref={header} className="observation-header border-b">
      <div className="observation-title-row">
        <div className="observation-identity">
        <SheetTitle ref={heading} tabIndex={-1}>{t('observationTitle')} <span className="observation-id">#{observation?.id}</span></SheetTitle>
      {(observation?.is_mine || observation?.is_anonymous) && <div className="flex flex-wrap gap-2">
        {observation.is_mine && <Badge variant="secondary">{t('mine')}</Badge>}
        {observation.is_anonymous && <Badge variant="outline" title={observation.anonymous_id ?? undefined}>{t('anonymous')}{observation.anonymous_id ? ` · ${observation.anonymous_id.slice(0, 4)}` : ''}</Badge>}
      </div>}
        </div>
      </div>
      {canNav && <nav className="observation-navigation" aria-label={t('observationNavigation')}>
        <IconAction label={t('observationPrevious')} disabled={isFirst} onClick={() => onNavigate(observations[currentIndex - 1])}><ChevronLeft aria-hidden size={18} /></IconAction>
        <span className="observation-position" aria-live="polite">{t('observationPosition', { current: currentIndex + 1, total: observations.length })}</span>
        <IconAction label={t('observationNext')} disabled={isLast} onClick={() => onNavigate(observations[currentIndex + 1])}><ChevronRight aria-hidden size={18} /></IconAction>
      </nav>}
      <SheetClose asChild><Button className="observation-close" variant="ghost" size="icon" aria-label={t('observationClose')}><X aria-hidden size={20} /></Button></SheetClose>
    </div>
    <ObservationContent key={observation?.id} observation={observation} fieldForm={fieldForm} place={geoPlace} loading={loading} error={error} lang={lang} />
    {observation?.is_mine && <div className="observation-footer"><Button variant="destructive" size="sm" className="w-full" onClick={() => deleteMutation.mutate(observation.id)} disabled={deleteMutation.isPending}><Trash2 aria-hidden size={18} className="mr-2" />{t('delete')}</Button></div>}
  </>
  return <Sheet open={open} onOpenChange={value => { if (!value) onClose() }} modal={false}>
    {docked ? <DialogPrimitive.Content {...contentProps} asChild><aside className="observation-panel observation-docked" data-header-fit={headerFits}>{content}</aside></DialogPrimitive.Content> : <SheetContent {...contentProps} side={isMobile ? 'bottom' : 'right'} hideOverlay hideClose className="observation-panel observation-overlay" data-workspace={workspace || undefined}>{content}</SheetContent>}
  </Sheet>
}

function ObservationContent({ observation, fieldForm, place, loading, error, lang }: { observation: Observation | null; fieldForm?: FieldForm; place: GeoPlace | null; loading?: boolean; error?: boolean; lang: string }) {
  const { t, i18n } = useTranslation()
  const dateString = observation?.timestamp || observation?.created_at
  const date = dateString ? new Date(dateString) : null
  const validDate = date && !Number.isNaN(date.getTime()) ? date : null
  const time = validDate ? new Intl.DateTimeFormat(i18n.language, { hour: '2-digit', minute: '2-digit', second: '2-digit' }).format(validDate) : ''
  const coordinates = coordinateText(observation?.geoposition)
  const location = [place?.place, place?.region, place?.country].filter(Boolean).join(', ')
  const entries = observationEntries(observation?.data, fieldForm)
  const photos: ObservationPhoto[] = []
  const questionPhotoCounts = new Map<string, number>()
  const attachments: { url: string; label: string }[] = []
  for (const image of observation?.images ?? []) {
    const url = typeof image === 'string' ? mediaUrl(image) : mediaUrl(image.image)
    if (!url) continue
    const key = typeof image === 'string' || image.question == null ? '' : String(image.question)
    const question = fieldForm?.questions.find(question => String(question.id) === key)
    const label = question ? resolveLocalized(question.question_text, lang) : key || undefined
    if (question?.answer_type === 'FILE' || question?.answer_type === 'AUDIO') {
      attachments.push({ url, label: label ?? key })
      continue
    }
    const count = (questionPhotoCounts.get(key) ?? 0) + 1
    questionPhotoCounts.set(key, count)
    photos.push({ url, label: `${label ?? t('observationPhotos')} · ${count}` })
  }
  const copyCoordinates = async () => {
    if (!coordinates) return
    try {
      if (!navigator.clipboard?.writeText) throw new Error('Clipboard unavailable')
      await navigator.clipboard.writeText(coordinates)
      toast({ title: t('observationCoordinatesCopied') })
    } catch { toast({ title: t('observationCopyUnavailable'), variant: 'destructive' }) }
  }
  return <div id="observation-content" className="observation-content" aria-busy={loading || undefined}>
    <div className="observation-metadata">
      {validDate && <div className="observation-meta-row"><CalendarDays aria-hidden size={19} /><time dateTime={dateString}><strong>{validDate.toLocaleDateString(i18n.language, { year: 'numeric', month: 'long', day: 'numeric' })}</strong><span>{time}</span></time></div>}
      {coordinates && <div className="observation-meta-row"><MapPin aria-hidden size={19} /><div className="min-w-0 flex-1">{location && <strong>{location}</strong>}<span className="observation-coordinates">{displayedCoordinateText(observation?.geoposition)}</span></div><IconAction label={t('observationCopyCoordinates')} onClick={copyCoordinates}><Copy aria-hidden size={18} /></IconAction></div>}
    </div>
    {loading && <p role="status" className="text-sm text-muted-foreground">{t('loadingObservations')}</p>}
    {error && <p role="alert" className="text-sm text-destructive-text">{t('observationDetailError')}</p>}
    <ObservationTeamData values={observation?.admin_values ?? []} />
    {photos.length > 0 && <section aria-labelledby="observation-photos-title" className="observation-section"><h3 id="observation-photos-title">{t('observationPhotos')} <span className="text-muted-foreground font-normal">({photos.length})</span></h3><ObservationGallery photos={photos} /></section>}
    {entries.length > 0 && <section aria-labelledby="observation-data-title" className="observation-section"><h3 id="observation-data-title">{t('observationData')}</h3><dl>{entries.map((entry, index) => <ObservationValueRow key={`${entry.key}:${index}`} label={entry.question ? resolveLocalized(entry.question.question_text, lang) : entry.key} value={entry.value} question={entry.question} isOther={entry.isOther} />)}</dl></section>}
    {attachments.length > 0 && <section aria-labelledby="observation-files-title" className="observation-section"><h3 id="observation-files-title">{t('observationFiles')}</h3><dl>{attachments.map((attachment, index) => <div className="observation-value-row" key={index}><dt>{attachment.label}</dt><dd>{/^(https?:\/\/|\/)/i.test(attachment.url) ? <a className="underline underline-offset-4 focus-visible:outline focus-visible:outline-2 focus-visible:outline-ring" href={attachment.url} target="_blank" rel="noopener noreferrer">{attachment.url.split('/').at(-1)}</a> : attachment.url}</dd></div>)}</dl></section>}
  </div>
}
