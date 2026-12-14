import * as Popover from '@radix-ui/react-popover'
import { Link } from 'react-router-dom'
import { useTranslation } from 'react-i18next'
import { useQuery } from '@tanstack/react-query'
import { projectsApi } from '@/api/projects'
import { useTranslationLang } from '@/hooks/use-translation-lang'
import { projectTopicEntries, type ProjectTopic } from './project-content'
import type { Project } from '@/types'

export function ProjectTopicLink({ topic, className = 'main-topic' }: { topic: ProjectTopic; className?: string }) {
  return topic.id === null ? <span className={className}>{topic.label}</span> : (
    <Link className={`${className} pointer-events-auto relative z-[3]`} to={`/explorar?topic=${topic.id}`} onClick={event => event.stopPropagation()}>{topic.label}</Link>
  )
}
export function ProjectTopicOverflow({ topics, className = 'main-topic' }: { topics: ProjectTopic[]; className?: string }) {
  const { t } = useTranslation()
  if (!topics.length) return null
  return <Popover.Root>
    <Popover.Trigger asChild><button type="button" className={`${className} pointer-events-auto relative z-[3]`} onClick={event => event.stopPropagation()} aria-label={`${t('exploreFilterTopic')}: ${topics.map(topic => topic.label).join(', ')}`}>+{topics.length}</button></Popover.Trigger>
    <Popover.Portal><Popover.Content aria-label={t('exploreFilterTopic')} sideOffset={8} collisionPadding={12} className="z-50 flex max-w-[min(22rem,calc(100vw-24px))] flex-wrap gap-2 rounded-xl border bg-popover p-3 text-popover-foreground shadow-md" onClick={event => event.stopPropagation()}>
      {topics.map(topic => <ProjectTopicLink key={topic.id ?? topic.label} topic={topic} />)}
    </Popover.Content></Popover.Portal>
  </Popover.Root>
}
export function ProjectTopics({ project }: { project: Pick<Project, 'topic'> }) {
  const lang = useTranslationLang()
  const raw: unknown[] = Array.isArray(project.topic) ? project.topic : []
  const needsLabels = raw.some(value => typeof value === 'number' || (value && typeof value === 'object' && typeof (value as { id?: unknown }).id === 'number' && !(value as { topic?: unknown }).topic))
  const { data: topics = [] } = useQuery({ queryKey: ['topics', lang], queryFn: projectsApi.topics, enabled: needsLabels })
  const entries = projectTopicEntries(project, topics, lang)
  return <>{entries.slice(0, 2).map(topic => <ProjectTopicLink key={topic.id ?? topic.label} topic={topic} />)}<ProjectTopicOverflow topics={entries.slice(2)} /></>
}
