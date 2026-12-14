import { Link } from 'react-router-dom'
import { useTranslation } from 'react-i18next'
import { KNOWN_ACTIVITY_TYPES, type ActivityItem } from '@/api/activity'
import { mediaUrl } from '@/lib/utils'
import { useTranslationLang } from '@/hooks/use-translation-lang'
import { relativeTime } from '@/components/home/project-utils'
import { MapPin, Users, Pencil, CheckCircle2, Clock } from '@/components/main/icons'

const isKnown = (type: string) => (KNOWN_ACTIVITY_TYPES as readonly string[]).includes(type)

export function ActivityRow({ item, compact = false }: { item: ActivityItem; compact?: boolean }) {
  const { t } = useTranslation()
  const lang = useTranslationLang()
  const cover = item.project.cover_thumb ? mediaUrl(item.project.cover_thumb) : null

  const actor = item.actor ? (item.actor.is_me ? t('activityYou') : item.actor.name) : t('activityAnonymous')
  // Unknown types (added by the server later) get a generic label instead of breaking the list.
  const title = isKnown(item.type)
    ? t(`activityType_${item.type}`, { count: item.meta?.count ?? 1 })
    : t('activityType_unknown')

  if (compact) {
    const Icon = item.type === 'observation_created' ? MapPin : item.type === 'participant_joined' ? Users
      : item.type === 'project_ended' ? CheckCircle2 : item.type.startsWith('project_') ? Pencil : Clock
    return <li><Link to={`/projects/${item.project.id}`} className="main-activity-row">
      <span className="main-activity-icon"><Icon aria-hidden /></span>
      <span className="main-activity-copy"><strong>{item.project.name}</strong><span>{title}</span></span>
      <time dateTime={item.created_at}>{relativeTime(item.created_at,lang)}</time>
    </Link></li>
  }
  return (
    <li>
      <Link
        to={`/projects/${item.project.id}`}
        className="activity-detail-row transition-colors"
      >
        <div className="h-10 w-10 shrink-0 overflow-hidden rounded-md bg-muted">
          {cover && <img src={cover} alt="" loading="lazy" className="h-full w-full object-cover" />}
        </div>
        <div className="min-w-0 flex-1">
          <p className="text-sm font-medium">{title}</p>
          <p className="text-xs text-muted-foreground">{actor} · {item.project.name}</p>
        </div>
        <time dateTime={item.created_at} className="shrink-0 text-xs text-muted-foreground">{relativeTime(item.created_at, lang)}</time>
      </Link>
    </li>
  )
}
