import { useState } from 'react'
import { Link } from 'react-router-dom'
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import { useTranslation } from 'react-i18next'
import { Building2, Heart, Image as ImageIcon, MapPin, Lock } from './icons'
import { projectTopicEntries, plainDescription } from './project-content'
import { ProjectTopicLink, ProjectTopicOverflow } from './ProjectTopics'
import { StatusBadge } from './MainUI'
import { HomeTopicChips } from '@/components/home/HomeTopicChips'
import { projectsApi } from '@/api/projects'
import { projectCoverUrl } from '@/components/home/project-utils'
import { useAllProjects } from '@/hooks/use-all-projects'
import { useTranslationLang } from '@/hooks/use-translation-lang'
import { resolveLocalized } from '@/lib/utils'
import { toast } from '@/hooks/use-toast'
import type { Project } from '@/types'

export function ProjectCard({ project, compact = false }: { project: Project; compact?: boolean }) {
  const { t } = useTranslation()
  const lang = useTranslationLang()
  const { data: topics = [] } = useQuery({
    queryKey: ['topics', lang],
    queryFn: projectsApi.topics,
  })
  const { queryKey } = useAllProjects()
  const qc = useQueryClient()
  const cover = projectCoverUrl(project)
  const [broken, setBroken] = useState(false)
  const entries = projectTopicEntries(project, topics, lang)
  const labels = entries.map(topic => topic.label)
  const description = plainDescription(project.description, lang)
  const observations = project.observation_count ?? project.contributions
  const favorites = project.total_likes ?? project.likes_count
  const organization = project.organizations?.[0]
  const org = organization?.principalName || organization?.principal_name || organization?.name
  const like = useMutation({
    mutationFn: () => projectsApi.toggleLike(project.id),
    onSuccess: () =>
      qc.setQueryData<Project[]>(queryKey, (list) =>
        list?.map((p) =>
          p.id === project.id
            ? {
                ...p,
                is_liked_by_user: !p.is_liked_by_user,
                ...(typeof (p.total_likes ?? p.likes_count) === 'number'
                  ? {
                      total_likes: Math.max(
                        0,
                        (p.total_likes ?? p.likes_count ?? 0) + (p.is_liked_by_user ? -1 : 1),
                      ),
                    }
                  : {}),
              }
            : p,
        ),
      ),
    onError: () => toast({ title: t('error'), variant: 'destructive' }),
  })
  return (
    <article className={`main-project-card ${compact ? 'main-project-card--compact' : ''}`}>
      <div className="main-project-cover">
        {cover && !broken ? (
          <img src={cover} alt="" loading="lazy" onError={() => setBroken(true)} />
        ) : (
          <div className="main-cover-placeholder">
            <ImageIcon aria-hidden />
          </div>
        )}
        {compact ? (
          <HomeTopicChips labels={labels} topics={entries} />
        ) : (
          org && (
            <div className="main-cover-badges">
              <span className="main-organization-badge" title={org}>
                <Building2 aria-hidden />
                <span>{org}</span>
              </span>
            </div>
          )
        )}
      </div>
      <div className="main-project-body">
        <h3 className="line-clamp-2">
          <Link className="main-card-stretched-link" to={`/projects/${project.id}`}>
            {resolveLocalized(project.name, lang)}
          </Link>
        </h3>
        {description && <p className="main-project-description line-clamp-2">{description}</p>}
        {!compact && (
          <>
            <div className="main-project-topics">
              {project.ended && <StatusBadge ended />}
              {entries.slice(0, 2).map(topic => <ProjectTopicLink key={topic.id ?? topic.label} topic={topic} />)}
              <ProjectTopicOverflow topics={entries.slice(2)} />
              {project.is_private && (
                <span className="main-topic">
                  <Lock className="mr-1 h-3 w-3" aria-hidden />
                  {t('exploreProtected')}
                </span>
              )}
            </div>
            <div className="main-project-footer">
              <div className="main-project-metrics">
                <MapPin aria-hidden />
                <span>
                  {typeof observations === 'number'
                    ? t('homeObservationsCount', { count: observations })
                    : t('mainUnavailable')}
                </span>
                <button
                  className="main-like"
                  type="button"
                  onClick={() => like.mutate()}
                  disabled={like.isPending}
                  aria-pressed={!!project.is_liked_by_user}
                  aria-label={t('like')}
                >
                  <Heart aria-hidden weight={project.is_liked_by_user ? 'fill' : 'regular'} />
                  <span>{favorites ?? '—'}</span>
                </button>
              </div>
            </div>
          </>
        )}
      </div>
    </article>
  )
}
