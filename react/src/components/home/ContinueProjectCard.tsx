import { Link } from 'react-router-dom'
import { useTranslation } from 'react-i18next'
import { Clock, MapPin, Plus, Image as ImageIcon } from '@/components/main/icons'
import { Button } from '@/components/ui/button'
import { mediaUrl, resolveLocalized } from '@/lib/utils'
import { useTranslationLang } from '@/hooks/use-translation-lang'
import type { ContinueItem } from '@/api/home'
import { relativeTime } from './project-utils'
export function ContinueProjectCard({ project }: { project: ContinueItem }) {
  const { t } = useTranslation()
  const lang = useTranslationLang()
  const cover = project.cover ? mediaUrl(project.cover) : null
  const last = relativeTime(project.lastObservation, lang)
  return (
    <article className="main-continue">
      <Link to={`/projects/${project.id}`} className="main-continue-top">
        <div className="main-continue-cover">
          {cover ? (
            <img src={cover} alt="" loading="lazy" />
          ) : (
            <div className="main-cover-placeholder">
              <ImageIcon aria-hidden />
            </div>
          )}
        </div>
        <div className="main-continue-info">
          <h3 className="line-clamp-2">{resolveLocalized(project.name, lang)}</h3>
          <p>
            <MapPin aria-hidden />
            {t('mainYourObservations', { count: project.observations })}
          </p>
        </div>
      </Link>
      <div className="main-continue-bottom">
        <div className="main-continue-date" role="group" aria-label={t('mainLastObservationLabel')}>
          <Clock aria-hidden />
          <span>{last ?? t('mainUnavailable')}</span>
        </div>
        {!project.ended && (
          <Button asChild className="main-continue-add">
            <Link to={`/projects/${project.id}/observations/new`}>
              <Plus aria-hidden />
              {t('addObservation')}
            </Link>
          </Button>
        )}
      </div>
    </article>
  )
}
