import { useEffect, useRef, type RefObject } from 'react'
import type { MapRef } from 'react-map-gl/mapbox'

/** Window resize alone misses drawers, split views and responsive grid changes. */
export function useMapResize(map: RefObject<MapRef | null>, ready = true) {
  const container = useRef<HTMLDivElement>(null)
  useEffect(() => {
    const element = container.current
    if (!ready || !element) return
    let frame = 0
    const observer = new ResizeObserver(() => {
      cancelAnimationFrame(frame)
      frame = requestAnimationFrame(() => map.current?.resize())
    })
    observer.observe(element)
    return () => {
      cancelAnimationFrame(frame)
      observer.disconnect()
    }
  }, [map, ready])
  return container
}
