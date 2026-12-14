import { useTranslation } from 'react-i18next'
import { formatNumber } from '@/components/stats/format'
import { useTranslationLang } from '@/hooks/use-translation-lang'
import { relativeTime } from './project-utils'
import type { Impact } from '@/api/home'
export function ImpactCard({
  impact,
  loading = false,
  error = false,
}: {
  impact?: Impact
  loading?: boolean
  error?: boolean
}) {
  const { t } = useTranslation()
  const lang = useTranslationLang()
  const n = (v?: number | null) =>
    typeof v === 'number' ? formatNumber(v, lang) : loading ? '…' : '—'
  const last = relativeTime(impact?.lastObservation, lang)
  return (
    <section className="main-panel main-impact-panel" aria-busy={loading}>
      <h2>{t('homeImpactTitle')}</h2>
      <div className="main-impact-total">
        <strong>{n(impact?.observations)}</strong>
        <span>{t('homeImpactObservations')}</span>
      </div>
      <div className="main-mini-stats">
        <div className="main-mini-stat">
          <strong>{n(impact?.projectsParticipating)}</strong>
          <span>{t('homeImpactProjects')}</span>
        </div>
        <div className="main-mini-stat">
          <strong>{n(impact?.thisMonth.value)}</strong>
          <span>{t('homeImpactThisMonth')}</span>
        </div>
      </div>
      <p className="main-impact-last">

        {last
          ? t('homeImpactLastObservation', { when: last })
          : error
            ? t('mainMetricsUnavailable')
            : t('mainNoContributionDate')}
      </p>
    </section>
  )
}
