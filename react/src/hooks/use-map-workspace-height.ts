import { useEffect, useRef } from 'react'

/** Fit the editor map below its actual toolbar, including wrapped translations.
 * Use the natural top (not the scrolled top), so scrolling cannot grow the map. */
export function useMapWorkspaceHeight() {
  const ref = useRef<HTMLDivElement>(null)
  useEffect(() => {
    const grid = ref.current
    const editor = grid?.closest<HTMLElement>('.project-editor')
    const workspace = grid?.closest<HTMLElement>('.editor-workspace')
    if (!grid || !editor || !workspace) return
    const update = () => {
      const top = grid.getBoundingClientRect().top + editor.scrollTop
      const bottom = parseFloat(getComputedStyle(workspace).paddingBottom) || 0
      const minimum =
        parseFloat(getComputedStyle(grid).getPropertyValue('--workspace-min-height')) || 320
      const available = Math.max(minimum, Math.floor(window.innerHeight - top - bottom - 2))
      grid.style.setProperty('--map-available-height', `${available}px`)
    }
    const observer = new ResizeObserver(update)
    observer.observe(editor)
    const header = editor.querySelector('.editor-header')
    if (header) observer.observe(header)
    if (grid.previousElementSibling) observer.observe(grid.previousElementSibling)
    window.addEventListener('resize', update)
    update()
    return () => {
      observer.disconnect()
      window.removeEventListener('resize', update)
    }
  }, [])
  return ref
}
