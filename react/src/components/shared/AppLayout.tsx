import { Outlet, useLocation } from 'react-router-dom'
import { useEffect, useRef, useState } from 'react'
import { Navbar } from './Navbar'
import '@/styles/project-workspace.css'

export function AppLayout() {
  const outlet = useRef<HTMLElement>(null)
  const location = useLocation()
  const projectWorkspace = /^\/projects\/[1-9][0-9]*\/?$/.test(location.pathname) && new URLSearchParams(location.search).get('app') !== '1'
  const captureWorkspace = /^\/projects\/[1-9][0-9]*\/observations\/new\/?$/.test(location.pathname)
  const [compactKey, setCompactKey] = useState<string | null>(null)
  useEffect(() => {
    const content = outlet.current
    if (!content) return
    // These workspaces retain their original map/editor/form height budget.
    const fixed = /^\/projects\/(?:new|[^/]+\/(?:edit|observations\/new))\/?$/.test(location.pathname)
    const wide = matchMedia('(min-width: 768px)')
    let compact = false
    let initialized = false
    const update = () => {
      const root = content.firstElementChild
      const top = root instanceof HTMLElement ? root.scrollTop : 0
      const next = !fixed && wide.matches && (compact ? top > 24 : top > 80)
      if (initialized && next === compact) return
      initialized = true
      compact = next
      setCompactKey(next ? location.key : null)
    }
    const scroll = (event: Event) => {
      // Ignore nested lists, maps, dialogs and editor panes.
      if (event.target === content.firstElementChild) update()
    }
    content.addEventListener('scroll', scroll, { capture: true, passive: true })
    wide.addEventListener('change', update)
    // Route restoration can arrive after the layout commits.
    const frame = requestAnimationFrame(update)
    return () => {
      cancelAnimationFrame(frame)
      content.removeEventListener('scroll', scroll, true)
      wide.removeEventListener('change', update)
    }
  }, [location.pathname, location.key])
  return (
    <div className="app-layout flex flex-col h-dvh min-h-0 bg-background" data-project-workspace={projectWorkspace || undefined}>
      <Navbar compact={projectWorkspace || captureWorkspace || compactKey === location.key} />
      <main ref={outlet} className="app-outlet flex-1 min-h-0 min-w-0 overflow-hidden">
        <Outlet />
      </main>
    </div>
  )
}
