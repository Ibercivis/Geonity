import type { Project, Topic } from '@/types'
import { resolveLocalized } from '@/lib/utils'

/**
 * Explore filtering, sorting and autocomplete, done in the client over `GET /project/`.
 *
 * When the backend gets `GET /explore/projects/` and `/explore/projects/suggest/`
 * (see docs/API_PENDIENTE_REACT.md §1–§2), replace these functions with API calls; the page keeps the same
 * `ExploreFilters` shape.
 */

export type ExploreStatus = 'active' | 'draft' | 'ended' | 'all'
export type ExploreAccess = 'all' | 'public' | 'protected'
export type ExploreSort =
  'recommended' | 'last_observation' | 'created_at' | 'oldest' | 'observations' | 'likes' | 'name'

export interface ExploreFilters {
  search: string
  topic: string | string[]
  country: string
  status: ExploreStatus
  access: ExploreAccess
  sort: ExploreSort
}

export const DEFAULT_FILTERS: ExploreFilters = {
  search: '',
  topic: '',
  country: '',
  status: 'active',
  access: 'all',
  sort: 'recommended',
}

export const STATUS_VALUES: ExploreStatus[] = ['all', 'active', 'draft', 'ended']
export const ACCESS_VALUES: ExploreAccess[] = ['all', 'public', 'protected']
export const SORT_VALUES: ExploreSort[] = [
  'recommended',
  'likes',
  'observations',
  'last_observation',
  'created_at',
  'oldest',
  'name',
]

const RECENT_MS = 30 * 24 * 3600 * 1000
const time = (iso?: string | null) => {
  const n = iso ? Date.parse(iso) : NaN
  return Number.isFinite(n) ? n : 0
}

export function availableProjectSorts(projects: Project[]): ExploreSort[] {
  return SORT_VALUES.filter((sort) =>
    sort === 'last_observation'
      ? projects.some((p) => time(p.last_observation) > 0)
      : sort === 'created_at' || sort === 'oldest'
        ? projects.some((p) => time(p.published_at) > 0)
        : true,
  )
}

/** Lowercase and strip accents so «agua» matches «Água». */
export function normalize(text: string): string {
  return text.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase().trim()
}

function projectCountries(p: Project): string[] {
  if (typeof p.countries === 'string') {
    try {
      const countries: unknown = JSON.parse(p.countries || '[]')
      return Array.isArray(countries)
        ? countries.filter((c): c is string => typeof c === 'string')
        : []
    } catch {
      return []
    }
  }
  return p.countries ?? []
}

/** The list endpoint returns topics as `{ id, topic }` objects; the detail one as plain ids. Accept both. */
function projectTopicIds(p: Project): number[] {
  const raw = (Array.isArray(p.topic) ? p.topic : p.topic != null ? [p.topic] : []) as (
    number | { id: number }
  )[]
  return raw.map((t) => (typeof t === 'object' ? t.id : t))
}

function matchesSearch(p: Project, query: string, lang: string, topics: Topic[]): boolean {
  const q = normalize(query)
  if (!q) return true
  const haystack = [
    resolveLocalized(p.name, lang),
    resolveLocalized(p.description, lang).replace(/<[^>]*>/g, ' '),
    ...projectTopicIds(p).map((id) => topics.find((t) => t.id === id)?.topic ?? ''),
  ]
  return haystack.some((s) => normalize(s).includes(q))
}

export function filterProjects(
  projects: Project[],
  f: ExploreFilters,
  lang: string,
  topics: Topic[],
  authorizedDraftIds: ReadonlySet<number> = new Set(),
): Project[] {
  return projects.filter((p) => {
    if (p.draft && !authorizedDraftIds.has(p.id)) return false
    if (f.status === 'draft' && !p.draft) return false
    if (f.status === 'active' && (p.draft || p.ended)) return false
    if (f.status === 'ended' && (p.draft || !p.ended)) return false
    if (f.access === 'public' && p.is_private) return false
    if (f.access === 'protected' && !p.is_private) return false
    const selectedTopics = Array.isArray(f.topic) ? f.topic : f.topic ? [f.topic] : []
    if (selectedTopics.length && !selectedTopics.some(id => projectTopicIds(p).includes(Number(id)))) return false
    if (f.country && !p.is_global && !projectCountries(p).includes(f.country)) return false
    return matchesSearch(p, f.search, lang, topics)
  })
}

const observationsOf = (p: Project) => p.observation_count ?? p.contributions ?? 0

export function sortProjects(projects: Project[], sort: ExploreSort, lang?: string): Project[] {
  const byRecent = (a: Project, b: Project) => time(b.last_observation) - time(a.last_observation)
  const list = [...projects]
  switch (sort) {
    case 'last_observation':
      return list.sort(byRecent)
    case 'created_at':
      return list.sort((a, b) => time(b.published_at) - time(a.published_at))
    case 'oldest':
      return list.sort((a, b) =>
        !time(a.published_at)
          ? !time(b.published_at)
            ? 0
            : 1
          : !time(b.published_at)
            ? -1
            : time(a.published_at) - time(b.published_at),
      )
    case 'name':
      return list.sort((a, b) =>
        resolveLocalized(a.name, lang ?? 'es').localeCompare(
          resolveLocalized(b.name, lang ?? 'es'),
          lang,
        ),
      )
    case 'observations':
      return list.sort((a, b) => observationsOf(b) - observationsOf(a))
    case 'likes':
      return list.sort(
        (a, b) => (b.total_likes ?? b.likes_count ?? -1) - (a.total_likes ?? a.likes_count ?? -1),
      )
    default: {
      // Recommended: active first, then recent activity, then likes.
      const now = Date.now()
      const rank = (p: Project) =>
        (p.ended ? 0 : 2) + (now - time(p.last_observation) < RECENT_MS ? 1 : 0)
      return list.sort(
        (a, b) =>
          rank(b) - rank(a) ||
          (b.total_likes ?? b.likes_count ?? 0) - (a.total_likes ?? a.likes_count ?? 0) ||
          byRecent(a, b),
      )
    }
  }
}

export interface ProjectSuggestion {
  id: number
  name: string
  organization?: string
  ended: boolean
}

const MAX_SUGGESTIONS = 8

/** Autocomplete: names starting with the query first, then names containing it. */
export function suggestProjects(
  projects: Project[],
  query: string,
  lang: string,
): ProjectSuggestion[] {
  const q = normalize(query)
  if (q.length < 2) return []
  const starts: ProjectSuggestion[] = []
  const contains: ProjectSuggestion[] = []
  for (const p of projects) {
    if (p.draft) continue
    const name = resolveLocalized(p.name, lang)
    const n = normalize(name)
    if (!n.includes(q)) continue
    const org = (p.organizations?.[0] as { principalName?: string } | undefined)?.principalName
    ;(n.startsWith(q) ? starts : contains).push({
      id: p.id,
      name,
      organization: org,
      ended: !!p.ended,
    })
  }
  return [...starts, ...contains].slice(0, MAX_SUGGESTIONS)
}
