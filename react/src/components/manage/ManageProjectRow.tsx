import { Link } from 'react-router-dom'
import { useTranslation } from 'react-i18next'
import {
  CalendarDays,
  MapPin,
  Users,
  Pencil,
  Eye,
  Image as ImageIcon,
} from '@/components/main/icons'
import { StatusBadge } from '@/components/main/MainUI'
import { Button } from '@/components/ui/button'
import type { ManageProject } from '@/api/manage'
import { resolveLocalized, mediaUrl } from '@/lib/utils'
import { useTranslationLang } from '@/hooks/use-translation-lang'
import { relativeTime } from '@/components/home/project-utils'
import { plainDescription, projectTopicEntries } from '@/components/main/project-content'
import { ProjectTopicLink, ProjectTopicOverflow } from '@/components/main/ProjectTopics'
import { ProjectActionsMenu } from './ProjectActionsMenu'
import type { Topic } from '@/types'
export function ManageProjectRow({
  project,
  topics = [],
}: {
  project: ManageProject
  topics?: Topic[]
}) {
  const { t } = useTranslation()
  const lang = useTranslationLang()
  const cover = project.cover ? mediaUrl(project.cover) : null
  const last = relativeTime(project.lastActivity, lang)
  const description = project.description ? plainDescription(project.description, lang) : ''
  const labels = projectTopicEntries(
    { topic: project.topics ?? [] },
    topics,
    lang,
  )
  const canEdit = project.role === 'owner' || project.role === 'admin'
  const view = project.ended || !canEdit
  return (
    <article className="main-manage-row">
      <div className="main-managed-info relative">
        <div className="main-managed-cover">
          {cover ? (
            <img src={cover} alt="" loading="lazy" />
          ) : (
            <div className="main-cover-placeholder">
              <ImageIcon aria-hidden />
            </div>
          )}
        </div>
        <div className="main-managed-copy">
          <h3 className="line-clamp-2"><Link className="main-card-stretched-link" to={`/projects/${project.id}`}>{resolveLocalized(project.name, lang)}</Link></h3>
          {description && <p className="line-clamp-2">{description}</p>}
          {!!labels.length && (
            <div className="main-project-topics">
              {labels.slice(0, 2).map(topic => <ProjectTopicLink key={topic.id ?? topic.label} topic={topic} />)}
              <ProjectTopicOverflow topics={labels.slice(2)} />
            </div>
          )}
          {project.role && (
            <span className="main-managed-role">
              {project.role === 'owner' ? t('manageRoleOwner') : t('manageRoleAdmin')}
            </span>
          )}
        </div>
      </div>
      <div className="main-managed-metrics">
        <span>
          <MapPin aria-hidden />
          {typeof project.observations === 'number'
            ? t('homeObservationsCount', { count: project.observations })
            : t('mainUnavailable')}
        </span>
        {project.participants !== undefined && (
          <span>
            <Users aria-hidden />
            {t('homeParticipantsCount', { count: project.participants })}
          </span>
        )}
        <span>
          <CalendarDays aria-hidden />
          {last ? t('manageLastActivity', { when: last }) : t('manageNoActivity')}
        </span>
      </div>
      <div className="main-managed-actions">
        <div className="main-managed-status-row">
          <StatusBadge draft={project.draft} ended={project.ended} />
          {canEdit && <ProjectActionsMenu project={project} />}
        </div>
        <Button asChild variant="outline" className="text-primary border-primary/30">
          <Link to={view ? `/projects/${project.id}` : `/projects/${project.id}/edit`}>
            {view ? (
              <Eye className="h-4 w-4" aria-hidden />
            ) : (
              <Pencil className="h-4 w-4" aria-hidden />
            )}
            {view
              ? t('viewProject')
              : project.draft
                ? t('manageContinueEditing')
                : t('editProject')}
          </Link>
        </Button>
      </div>
    </article>
  )
}
