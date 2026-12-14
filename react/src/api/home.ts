import { api } from '@/lib/axios'
import { tryEndpoint } from '@/api/endpoint-fallback'
import { projectsApi } from '@/api/projects'
import { orgsApi } from '@/api/organizations'
import { allApiRows } from '@/api/collection'
import { projectCoverUrl } from '@/components/home/project-utils'
import type { LocalizedString, Observation, Project } from '@/types'

export interface ContinueItem {
  id: number
  name: LocalizedString
  cover: string | null
  organization?: string
  /** Personal contributions, never the global project total. */
  observations: number
  lastObservation: string | null
  ended: boolean
}
export interface Impact {
  observations: number | null
  projectsParticipating: number | null
  thisMonth: { value: number | null }
  lastObservation: string | null
}
export interface ManageSummary {
  active: number
  drafts: number
}
const validTime = (value?: string | null) => {
  const n = value ? Date.parse(value) : NaN
  return Number.isFinite(n) ? n : null
}
const count = (value: unknown): number | null =>
  typeof value === 'number' && Number.isFinite(value) && value >= 0 ? value : null
const owned = (rows: Observation[]) => [
  ...new Map(
    rows.filter((o) => !o.is_anonymous && o.is_mine !== false).map((o) => [o.id, o]),
  ).values(),
]
const canContinue = (p: Project) =>
  !p.draft &&
  !p.ended &&
  p.allowed_platforms !== 'mobile' &&
  !(p.is_private && p.is_member === false && !p.is_creator && !p.is_admin)

export function buildManage(admin: Project[]): ManageSummary {
  return {
    active: admin.filter((p) => !p.draft && !p.ended).length,
    drafts: admin.filter((p) => p.draft).length,
  }
}
export function buildImpact(observations: Observation[]): Impact {
  const rows = owned(observations),
    now = new Date()
  const dated = rows.map((o) => validTime(o.timestamp || o.created_at))
  const completeDates = dated.every((n) => n !== null)
  const projects = new Set(
    rows.map((o) => o.project_id).filter((id) => typeof id === 'number' && id > 0),
  )
  return {
    observations: rows.length,
    projectsParticipating: rows.every((o) => typeof o.project_id === 'number' && o.project_id > 0)
      ? projects.size
      : null,
    thisMonth: {
      value: completeDates
        ? dated.filter((ts) => {
            const d = new Date(ts!)
            return d.getFullYear() === now.getFullYear() && d.getMonth() === now.getMonth()
          }).length
        : null,
    },
    lastObservation:
      completeDates && dated.length
        ? new Date(dated.reduce<number>((max, value) => Math.max(max, value ?? 0), 0)).toISOString()
        : null,
  }
}
export function buildPersonalContinue(
  projects: Project[],
  observations: Observation[],
): ContinueItem[] {
  const rows = owned(observations)
  return [...new Map(projects.map((p) => [p.id, p])).values()]
    .filter(canContinue)
    .flatMap((p) => {
      const mine = rows.filter(
        (o) =>
          o.project_id === p.id ||
          (!o.project_id && p.field_form && (o.field_form_id ?? o.field_form) === p.field_form),
      )
      if (!mine.length) return []
      const times = mine.map((o) => validTime(o.timestamp || o.created_at))
      return [
        {
          id: p.id,
          name: p.name,
          cover: projectCoverUrl(p),
          observations: mine.length,
          ended: false,
          lastObservation: times.every((ts) => ts !== null)
            ? new Date(
                times.reduce<number>((max, value) => Math.max(max, value ?? 0), 0),
              ).toISOString()
            : null,
        },
      ]
    })
    .sort((a, b) => (validTime(b.lastObservation) ?? 0) - (validTime(a.lastObservation) ?? 0))
}
type ContinueResponse = Project & {
  my_observations_count?: number
  my_last_observation?: string | null
}
const personalRows = () => allApiRows<Observation>('/observations/my/')

export async function loadContinue(getRows = personalRows): Promise<ContinueItem[]> {
  const fresh = await tryEndpoint('home/continue', () =>
    allApiRows<ContinueResponse>('/home/continue/'),
  )
  if (fresh && fresh.every((p) => count(p.my_observations_count) !== null)) {
    return fresh
      .filter((p) => canContinue(p) && p.my_observations_count! > 0)
      .map((p) => ({
        id: p.id,
        name: p.name,
        cover: projectCoverUrl(p),
        observations: p.my_observations_count!,
        lastObservation: validTime(p.my_last_observation) === null ? null : p.my_last_observation!,
        ended: false,
      }))
      .sort((a, b) => (validTime(b.lastObservation) ?? 0) - (validTime(a.lastObservation) ?? 0))
  }
  const [rows, participating, admin] = await Promise.all([
    getRows(),
    allApiRows<Project>('/project/my_participating/'),
    allApiRows<Project>('/project/my_admin_projects/'),
  ])
  return buildPersonalContinue([...participating, ...admin], rows)
}
export async function loadImpact(getRows = personalRows): Promise<Impact> {
  const fresh = await tryEndpoint('users/me/impact', () =>
    api
      .get<{
        observations?: number
        projects_participating?: number
        this_month?: { value?: number }
        last_observation?: string | null
      }>('/users/me/impact/')
      .then((r) => r.data),
  )
  if (fresh)
    return {
      observations: count(fresh.observations),
      projectsParticipating: count(fresh.projects_participating),
      thisMonth: { value: count(fresh.this_month?.value) },
      lastObservation: validTime(fresh.last_observation) === null ? null : fresh.last_observation!,
    }
  return buildImpact(await getRows())
}
/** One shared fallback read; independent failures never invent zeros or dates. */
export async function loadHomeDashboard() {
  const session = localStorage.getItem('auth_token')
  let rows: Promise<Observation[]> | undefined
  const getRows = () => (rows ??= personalRows())
  const [continued, impact] = await Promise.allSettled([loadContinue(getRows), loadImpact(getRows)])
  if (session !== localStorage.getItem('auth_token')) throw new Error('Session changed')
  return {
    continuing: continued.status === 'fulfilled' ? continued.value : undefined,
    continueError: continued.status === 'rejected',
    impact: impact.status === 'fulfilled' ? impact.value : undefined,
    impactError: impact.status === 'rejected',
  }
}
export async function loadManageSummary(): Promise<ManageSummary> {
  const fresh = await tryEndpoint('manage/projects', () =>
    api
      .get<{ counts: { active: number; draft: number } }>('/manage/projects/', {
        params: { page_size: 1 },
      })
      .then((r) => r.data),
  )
  if (fresh) return { active: fresh.counts.active, drafts: fresh.counts.draft }
  return buildManage(await allApiRows<Project>('/project/my_admin_projects/'))
}
export async function loadPendingCount(): Promise<number> {
  const fresh = await tryEndpoint('users/me/pending-count', () =>
    api.get<{ invitations: number }>('/users/me/pending-count/').then((r) => r.data),
  )
  if (fresh) return fresh.invitations
  const [orgs, projects] = await Promise.all([
    orgsApi.pendingInvitations(),
    projectsApi.pendingInvitations(),
  ])
  return orgs.length + projects.length
}
