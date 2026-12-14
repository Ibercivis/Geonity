import DOMPurify from 'dompurify'
import type { Project, Topic } from '@/types'
import { resolveLocalized } from '@/lib/utils'

export function plainDescription(value: Project['description'], lang: string) {
  const text = resolveLocalized(value, lang)
  if (!text) return ''
  const element = document.createElement('div')
  element.innerHTML = DOMPurify.sanitize(text, { ALLOWED_TAGS: [] })
  return element.textContent?.replace(/\s+/g, ' ').trim() ?? ''
}
export function projectTopicLabels(project: Project, topics: Topic[], lang: string): string[] {
  return [...new Set(projectTopicEntries(project, topics, lang).map(topic => topic.label))]
}
export interface ProjectTopic { id: number | null; label: string }
export function projectTopicEntries(project: Pick<Project, 'topic'>, topics: Topic[], lang: string): ProjectTopic[] {
  const raw: unknown[] = Array.isArray(project.topic) ? project.topic : []
  const seen = new Set<string>()
  return raw.flatMap(value => {
    const row = value && typeof value === 'object' ? value as { id?: number; topic?: string | Record<string, string> } : null
    const candidate = typeof value === 'number' ? value : row?.id
    const id = typeof candidate === 'number' && Number.isSafeInteger(candidate) && candidate > 0 ? candidate : null
    const label = row?.topic ? resolveLocalized(row.topic, lang) : topics.find(t => t.id === id)?.topic ?? ''
    const key = id === null ? `label:${label}` : `id:${id}`
    if (!label || seen.has(key)) return []
    seen.add(key)
    return [{ id, label }]
  })
}
