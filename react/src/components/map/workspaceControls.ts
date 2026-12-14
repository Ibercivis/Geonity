import { useSyncExternalStore } from 'react'
import type { TFunction } from 'i18next'

const subscribe = (update: () => void) => {
  document.addEventListener('fullscreenchange', update)
  return () => document.removeEventListener('fullscreenchange', update)
}
export const workspaceIsFullscreen = () => document.fullscreenElement === document.body
export const useWorkspaceFullscreen = () => useSyncExternalStore(subscribe, workspaceIsFullscreen, () => false)
export function workspaceControlLocale(t: TFunction) {
  return {
    'NavigationControl.ZoomIn': t('mapZoomIn'), 'NavigationControl.ZoomOut': t('mapZoomOut'),
    'NavigationControl.ResetBearing': t('mapResetNorth'),
    'GeolocateControl.FindMyLocation': t('mapMyLocation'),
    'GeolocateControl.LocationNotAvailable': t('mapLocationUnavailable'),
    'FullscreenControl.Enter': t('mapFullscreen'), 'FullscreenControl.Exit': t('mapExitFullscreen'),
  }
}
