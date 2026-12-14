import type { Observation, Project, UserProfile } from '@/types'

export const profileText = (value: unknown): string =>
  typeof value === 'string' && value !== 'null' && value !== 'undefined' ? value : ''

export function normalizeProfile(profile: UserProfile): UserProfile {
  const country = profile.country
  const code = profileText(typeof country === 'string' ? country : country?.code)
  return {
    ...profile,
    first_name: profileText(profile.first_name),
    last_name: profileText(profile.last_name),
    biography: profileText(profile.biography),
    email: profileText(profile.email) || undefined,
    country: /^[a-z]{2}$/i.test(code) ? code.toUpperCase() : '',
    cover: profileText(profile.cover) || null,
    language: profileText(profile.language),
    visibility: profile.visibility === true,
  }
}

export function uniqueRows<T extends { id: number }>(rows: T[]): T[] {
  return [...new Map(rows.map((row) => [row.id, row])).values()]
}

/** Missing creator flags cannot be interpreted as zero created projects. */
export function createdProjectCount(
  projects: Project[] | undefined,
  created?: { id: number }[],
): number | null {
  if (Array.isArray(created))
    return created.every((row) => Number.isSafeInteger(row.id) && row.id > 0)
      ? uniqueRows(created).length
      : null
  if (!projects || projects.some((project) => typeof project.is_creator !== 'boolean')) return null
  return uniqueRows(projects).filter((project) => project.is_creator).length
}

export function personalObservations(rows: Observation[]): Observation[] {
  return uniqueRows(rows.filter((row) => row.is_mine !== false && !row.is_anonymous)).sort(
    (a, b) => observationTime(b) - observationTime(a),
  )
}

export function observationTime(row: Observation): number {
  const time = Date.parse(row.timestamp || row.created_at)
  return Number.isFinite(time) ? time : 0
}

export function profileError(error: unknown, fallback: string): string {
  const data = (error as { response?: { data?: unknown } })?.response?.data
  if (typeof data === 'string' && !data.includes('<')) return data
  if (data && typeof data === 'object') {
    const messages = Object.values(data)
      .flat()
      .filter((v): v is string => typeof v === 'string')
    if (messages.length) return messages.join(' ')
  }
  return fallback
}
