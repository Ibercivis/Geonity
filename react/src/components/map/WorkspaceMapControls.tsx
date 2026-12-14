import { useEffect, useRef, useState } from 'react'
import { GeolocateControl, NavigationControl, ScaleControl, useControl, useMap } from 'react-map-gl/mapbox'
import { useTranslation } from 'react-i18next'
import { useWorkspaceFullscreen, workspaceIsFullscreen } from './workspaceControls'

/** Native control and real browser fullscreen. Body is the common ancestor of
 * the existing workspace AND body-portaled Radix dialogs; scoped CSS excludes
 * global navigation. No reparenting, second map, or shared portal changes.
 * GL JS 3.21 discards fullscreen promises: handle the request locally so a
 * rejection is caught, announced, and never presented as successful entry. */
function WorkspaceFullscreenControl() {
  const { t } = useTranslation()
  const [message, setMessage] = useState('')
  const labels = useRef(t)
  useEffect(() => { labels.current = t }, [t])
  useControl(({ mapLib }) => {
    const native = new mapLib.FullscreenControl({ container: document.body })
    let element: HTMLElement | null = null
    let button: HTMLButtonElement | null = null
    let entered = false
    let mounted = true
    const update = () => {
      const active = workspaceIsFullscreen()
      if (entered && !active && button?.isConnected && !document.querySelector('[role="dialog"][data-state="open"]')) button.focus({ preventScroll: true })
      entered = active
    }
    const click = (event: Event) => {
      event.stopPropagation()
      setMessage('')
      try {
        const operation = workspaceIsFullscreen() ? document.exitFullscreen() : document.body.requestFullscreen()
        operation.catch(() => { if (mounted) setMessage(labels.current('mapFullscreenUnavailable')) })
      } catch { setMessage(labels.current('mapFullscreenUnavailable')) }
    }
    return {
      onAdd(map) {
        mounted = true
        element = native.onAdd(map)
        button = element.querySelector('button')
        if (!document.fullscreenEnabled || !document.body.requestFullscreen) {
          element.style.display = 'none'
          setMessage(labels.current('mapFullscreenUnavailable'))
        }
        // Capture at the returned public DOM container, before the SDK handler.
        element.addEventListener('click', click, true)
        document.addEventListener('fullscreenchange', update)
        return element
      },
      onRemove() {
        mounted = false
        element?.removeEventListener('click', click, true)
        document.removeEventListener('fullscreenchange', update)
        native.onRemove()
        if (workspaceIsFullscreen()) void document.exitFullscreen().catch(() => {})
      },
    }
  }, { position: 'top-right' })
  return <span className="sr-only" role="status">{message}</span>
}

export function WorkspaceMapControls() {
  const { t } = useTranslation()
  const { current: map } = useMap()
  const fullscreen = useWorkspaceFullscreen()
  useEffect(() => {
    const rail = map?.getContainer().querySelector<HTMLElement>('.mapboxgl-ctrl-top-right')
    if (!rail) return
    const update = () => {
      rail.setAttribute('role', 'group')
      rail.setAttribute('aria-label', t('mapNavigation'))
      const controls: [string, string][] = [
        ['.mapboxgl-ctrl-zoom-in', t('mapZoomIn')], ['.mapboxgl-ctrl-zoom-out', t('mapZoomOut')],
        ['.mapboxgl-ctrl-compass', t('mapResetNorth')],
        ['.mapboxgl-ctrl-geolocate', t(rail.querySelector<HTMLButtonElement>('.mapboxgl-ctrl-geolocate')?.disabled ? 'mapLocationUnavailable' : 'mapMyLocation')],
        ['.mapboxgl-ctrl-fullscreen, .mapboxgl-ctrl-shrink', t(fullscreen ? 'mapExitFullscreen' : 'mapFullscreen')],
      ]
      for (const [selector, label] of controls) {
        const button = rail.querySelector<HTMLButtonElement>(selector)
        button?.setAttribute('aria-label', label)
        button?.firstElementChild?.setAttribute('title', label)
      }
    }
    update()
    const observer = new MutationObserver(update)
    observer.observe(rail, { subtree: true, childList: true, attributes: true, attributeFilter: ['class', 'disabled'] })
    return () => observer.disconnect()
  }, [map, t, fullscreen])
  return <>
    <NavigationControl position="top-right" />
    <GeolocateControl position="top-right" />
    <WorkspaceFullscreenControl />
    <ScaleControl position="bottom-left" unit="metric" maxWidth={100} />
  </>
}
