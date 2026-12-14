import { useState, useRef, useLayoutEffect, useCallback, type ReactNode } from 'react'
import * as DialogPrimitive from '@radix-ui/react-dialog'
import { useTranslation } from 'react-i18next'
import { Dialog, DialogPortal, DialogOverlay, DialogTitle, DialogClose } from '@/components/ui/dialog'
import { Button } from '@/components/ui/button'
import { X, ChevronLeft, ChevronRight, ZoomIn, ZoomOut } from '@/components/main/icons'

export interface ObservationPhoto { url: string; label: string }

function Photo({ url, label, full = false, onAvailability }: ObservationPhoto & { full?: boolean; onAvailability?: (ready: boolean) => void }) {
  const { t } = useTranslation()
  const [state, setState] = useState<'loading' | 'ready' | 'error'>('loading')
  return <span className={full ? 'observation-photo-full' : 'observation-photo-thumb'} aria-busy={state === 'loading'}>
    {state !== 'error' && <img src={url} alt={label} draggable={false} loading={full ? 'eager' : 'lazy'} onLoad={() => { setState('ready'); onAvailability?.(true) }} onError={() => { setState('error'); onAvailability?.(false) }} />}
    {state !== 'ready' && <span role="status" className="observation-photo-status">{t(state === 'error' ? 'observationImageError' : 'loading')}</span>}
  </span>
}

function ZoomAction({ label, disabled, onClick, children }: { label: string; disabled?: boolean; onClick: () => void; children: ReactNode }) {
  return <Button variant="ghost" size="icon" disabled={disabled} onClick={onClick} aria-label={label} title={label}>{children}</Button>
}

/** Native scroll/pointer panning does not update React state during movement. */
function ZoomPhoto({ photo, navigation }: { photo: ObservationPhoto; navigation: ReactNode }) {
  const { t } = useTranslation()
  const [zoom, setZoom] = useState(1)
  const [ready, setReady] = useState(false)
  const stage = useRef<HTMLDivElement>(null)
  const canvas = useRef<HTMLDivElement>(null)
  const horizontal = useRef<HTMLDivElement>(null)
  const horizontalTrack = useRef<HTMLDivElement>(null)
  const zoomFactor = useRef(1)
  const center = useRef({ x: .5, y: .5 })
  const drag = useRef<{ id: number; x: number; y: number; left: number; top: number } | null>(null)
  const syncHorizontal = useCallback(() => {
    const element = stage.current, bar = horizontal.current, track = horizontalTrack.current
    if (!element || !bar || !track) return
    const width = `${bar.clientWidth + element.scrollWidth - element.clientWidth}px`
    if (track.style.width !== width) track.style.width = width
    const overflow = element.scrollWidth > element.clientWidth + 1
    bar.dataset.overflow = String(overflow)
    bar.tabIndex = overflow ? 0 : -1
    if (Math.abs(bar.scrollLeft - element.scrollLeft) > .5) bar.scrollLeft = element.scrollLeft
  }, [])
  const layoutImage = useCallback(() => {
    const element = stage.current, plane = canvas.current
    if (!element || !plane) return
    const image = plane.querySelector('img'), frame = plane.querySelector<HTMLElement>('.observation-photo-full')
    let width = element.clientWidth, height = element.clientHeight
    if (image?.naturalWidth && image.naturalHeight && frame) {
      const fit = Math.min(width / image.naturalWidth, height / image.naturalHeight)
      const imageWidth = image.naturalWidth * fit * zoomFactor.current
      const imageHeight = image.naturalHeight * fit * zoomFactor.current
      frame.style.width = `${imageWidth}px`
      frame.style.height = `${imageHeight}px`
      width = Math.max(width, imageWidth)
      height = Math.max(height, imageHeight)
    }
    if (plane.style.width !== `${width}px`) plane.style.width = `${width}px`
    if (plane.style.height !== `${height}px`) plane.style.height = `${height}px`
    syncHorizontal()
  }, [syncHorizontal])
  const changeZoom = (next: number, point?: { x: number; y: number }) => {
    const element = stage.current
    if (element) center.current = { x: (element.scrollLeft + (point?.x ?? element.clientWidth / 2)) / element.scrollWidth, y: (element.scrollTop + (point?.y ?? element.clientHeight / 2)) / element.scrollHeight }
    setZoom(Math.min(4, Math.max(1, next)))
  }
  useLayoutEffect(() => {
    const element = stage.current
    if (!element) return
    zoomFactor.current = zoom
    layoutImage()
    element.scrollLeft = zoom === 1 ? 0 : center.current.x * element.scrollWidth - element.clientWidth / 2
    element.scrollTop = zoom === 1 ? 0 : center.current.y * element.scrollHeight - element.clientHeight / 2
    syncHorizontal()
  }, [zoom, ready, layoutImage, syncHorizontal])
  useLayoutEffect(() => {
    const observer = new ResizeObserver(layoutImage)
    for (const element of [stage.current, canvas.current, horizontal.current]) if (element) observer.observe(element)
    return () => observer.disconnect()
  }, [layoutImage])
  const endDrag = () => {
    drag.current = null
    if (stage.current) delete stage.current.dataset.dragging
  }
  return <>
    <div ref={stage} className="observation-zoom-stage" tabIndex={0} role="region" aria-label={t('observationPhotoPan')} data-zoom={zoom}
      onScroll={syncHorizontal}
      onDoubleClick={event => {
        if (!ready || zoom >= 4 || event.ctrlKey || event.metaKey || event.altKey) return
        const image = event.currentTarget.querySelector('img')?.getBoundingClientRect()
        if (!image || event.clientX < image.left || event.clientX > image.right || event.clientY < image.top || event.clientY > image.bottom) return
        event.preventDefault()
        const bounds = event.currentTarget.getBoundingClientRect()
        changeZoom(zoom + 1, { x: event.clientX - bounds.left, y: event.clientY - bounds.top })
      }}
      onPointerDown={event => {
        if (zoom <= 1 || event.pointerType !== 'mouse' || event.button !== 0) return
        const element = event.currentTarget
        drag.current = { id: event.pointerId, x: event.clientX, y: event.clientY, left: element.scrollLeft, top: element.scrollTop }
        element.dataset.dragging = 'true'
        element.setPointerCapture(event.pointerId)
      }}
      onPointerMove={event => {
        const start = drag.current
        if (!start || start.id !== event.pointerId) return
        event.currentTarget.scrollLeft = start.left - (event.clientX - start.x)
        event.currentTarget.scrollTop = start.top - (event.clientY - start.y)
      }} onPointerUp={endDrag} onPointerCancel={endDrag} onLostPointerCapture={endDrag}
      onKeyDown={event => {
        if (zoom <= 1 || event.ctrlKey || event.metaKey || event.altKey) return
        const directions: Record<string, [number, number]> = { ArrowLeft: [-60, 0], ArrowRight: [60, 0], ArrowUp: [0, -60], ArrowDown: [0, 60] }
        const step = directions[event.key]
        if (step) { event.preventDefault(); event.stopPropagation(); event.currentTarget.scrollLeft += step[0]; event.currentTarget.scrollTop += step[1] }
      }}>
      <div ref={canvas} className="observation-zoom-canvas"><Photo {...photo} full onAvailability={setReady} /></div>
    </div>
    <div className="observation-viewer-tools">
      <div className="observation-zoom-controls">
        <ZoomAction label={t('observationPhotoZoomOut')} disabled={!ready || zoom <= 1} onClick={() => changeZoom(zoom - .5)}><ZoomOut aria-hidden size={21} /></ZoomAction>
        <output aria-label={t('observationPhotoZoomLevel')} aria-live="polite">{Math.round(zoom * 100)}%</output>
        <ZoomAction label={t('observationPhotoZoomIn')} disabled={!ready || zoom >= 4} onClick={() => changeZoom(zoom + .5)}><ZoomIn aria-hidden size={21} /></ZoomAction>
      </div>
      {navigation}
    </div>
    <div ref={horizontal} className="observation-horizontal-scrollbar" data-overflow="false" tabIndex={-1} role="region" aria-label={t('observationPhotoPanHorizontal')} onKeyDown={event => {
      if (!event.ctrlKey && !event.metaKey && !event.altKey && ['ArrowLeft', 'ArrowRight', 'Home', 'End'].includes(event.key)) event.stopPropagation()
    }} onScroll={event => {
      const element = stage.current
      if (element && Math.abs(element.scrollLeft - event.currentTarget.scrollLeft) > .5) element.scrollLeft = event.currentTarget.scrollLeft
    }}><div ref={horizontalTrack} /></div>
  </>
}

/** One authorized observation gallery; each caption retains its real question. */
export function ObservationGallery({ label, photos }: { label?: string; photos: ObservationPhoto[] }) {
  const { t } = useTranslation()
  const [index, setIndex] = useState<number | null>(null)
  const trigger = useRef<HTMLButtonElement | null>(null)
  const viewer = useRef<HTMLDivElement>(null)
  const restoreStageFocus = useRef(false)
  const current = index === null ? null : photos[index]
  const navigate = (next: number) => {
    restoreStageFocus.current = document.activeElement === viewer.current?.querySelector('.observation-zoom-stage')
    setIndex(next)
  }
  useLayoutEffect(() => {
    if (restoreStageFocus.current) {
      viewer.current?.querySelector<HTMLElement>('.observation-zoom-stage')?.focus()
      restoreStageFocus.current = false
    }
  }, [index])
  return <Dialog open={index !== null} onOpenChange={open => { if (!open) setIndex(null) }}><div className="observation-gallery">
    {label && <h4 className="text-sm font-medium">{label}</h4>}
    <div className="observation-photo-grid" data-single={photos.length === 1 || undefined}>
      {photos.map((photo, i) => <div className="observation-photo-item" key={`${photo.url}:${i}`}><button type="button" className="observation-photo-button" aria-label={t('observationOpenPhoto', { label: photo.label })} onClick={event => { trigger.current = event.currentTarget; setIndex(i) }}>
          <Photo {...photo} />
        </button><p className="observation-photo-caption">{photo.label}</p></div>)}
    </div>
        {index !== null && current && <DialogPortal>
          <DialogOverlay className="observation-viewer-overlay" />
          <DialogPrimitive.Content ref={viewer} className="observation-viewer" aria-describedby={undefined} onCloseAutoFocus={event => { event.preventDefault(); trigger.current?.focus() }} onKeyDown={event => {
            if (event.ctrlKey || event.metaKey || event.altKey) return
            if (event.key === 'ArrowLeft' && index > 0) { event.preventDefault(); navigate(index - 1) }
            if (event.key === 'ArrowRight' && index < photos.length - 1) { event.preventDefault(); navigate(index + 1) }
          }}>
            <div className="observation-viewer-heading"><DialogTitle>{current.label}</DialogTitle><DialogClose asChild><Button variant="ghost" size="icon" aria-label={t('observationClosePhoto')}><X aria-hidden size={20} /></Button></DialogClose></div>
            <ZoomPhoto key={`${index}:${current.url}`} photo={current} navigation={<div className="observation-viewer-navigation"><Button variant="ghost" size="icon" aria-label={t('observationPreviousPhoto')} disabled={index === 0} onClick={() => navigate(index - 1)}><ChevronLeft aria-hidden size={20} /></Button><span>{t('observationPosition', { current: index + 1, total: photos.length })}</span><Button variant="ghost" size="icon" aria-label={t('observationNextPhoto')} disabled={index === photos.length - 1} onClick={() => navigate(index + 1)}><ChevronRight aria-hidden size={20} /></Button></div>} />
          </DialogPrimitive.Content>
        </DialogPortal>}
  </div></Dialog>
}
