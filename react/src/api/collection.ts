import { api } from '@/lib/axios'

/** Existing APIs may return arrays or DRF pages. Fetch the complete collection
 * before client-side filtering/sorting. Never follow next links to another host
 * or resource, and never silently treat a partial collection as complete. */
export async function allApiRows<T>(path: string): Promise<T[]> {
  type Collection = T[] | { results: T[]; next?: string | null; count?: number }
  const session = localStorage.getItem('auth_token')
  const origin = window.location.origin
  const base = new URL(api.defaults.baseURL ?? '/', origin)
  const initial = new URL(base.pathname.replace(/\/$/, '') + path, base.origin)
  const upstream = new URL(
    import.meta.env.VITE_API_URL || 'https://geonity.ibercivis.es/api',
    origin,
  )
  let next: string | null = initial.href
  const visited = new Set<string>()
  const rows: T[] = []
  let expected: number | undefined
  while (next) {
    const uri: URL = new URL(next, initial)
    if (
      uri.origin !== initial.origin ||
      uri.pathname !== initial.pathname ||
      visited.has(uri.href) ||
      visited.size >= 500
    )
      throw new Error('Invalid collection pagination')
    visited.add(uri.href)
    const request: string = uri.pathname + uri.search
    // api already prefixes baseURL, so pass a resource-relative URL.
    const relative: string = request.slice(base.pathname.replace(/\/$/, '').length)
    const response = await api.get<Collection>(relative)
    const data: Collection = response.data
    if (session !== localStorage.getItem('auth_token')) throw new Error('Session changed')
    if (Array.isArray(data)) {
      rows.push(...data)
      next = null
      continue
    }
    if (!data || !Array.isArray(data.results)) throw new Error('Incomplete collection')
    rows.push(...data.results)
    if (typeof data.count === 'number') expected = data.count
    if (data.next) {
      const candidate: URL = new URL(data.next, uri)
      if (
        (candidate.origin === upstream.origin || candidate.origin === initial.origin) &&
        candidate.pathname === upstream.pathname.replace(/\/$/, '') + path
      ) {
        candidate.href = initial.origin + initial.pathname + candidate.search
      }
      // Same-origin dev proxy receives upstream absolute URLs; translate only
      // the known API path and host, never arbitrary credential destinations.
      if (candidate.origin !== initial.origin) throw new Error('External pagination URL')
      next = candidate.href
    } else next = null
  }
  if (expected !== undefined && rows.length !== expected) throw new Error('Incomplete collection')
  return rows
}
