import { Link } from 'react-router-dom'
import { useTranslation } from 'react-i18next'
import { ArrowRight } from '@/components/main/icons'
import type { ManageSummary } from '@/api/home'
export function ManageCard({
  summary,
  loading = false,
  error = false,
}: {
  summary?: ManageSummary
  loading?: boolean
  error?: boolean
}) {
  const { t } = useTranslation()
  const value = (n?: number) => (n === undefined ? (loading ? '…' : '—') : n.toLocaleString())
  return (
    <section className="main-panel main-manage-shortcut">
      <div className="main-shortcut-heading">
        <div>
          <h2>{t('homeYourProjects')}</h2>
        </div>

      </div>
      <div className="main-mini-stats" aria-busy={loading}>
        <div className="main-mini-stat">
          <strong>{value(summary?.active)}</strong>
          <span>{t('mainActiveProjects')}</span>
        </div>
        <div className="main-mini-stat">
          <strong>{value(summary?.drafts)}</strong>
          <span>{t('manageTabDraft')}</span>
        </div>
      </div>
      {error && <p className="mt-3 text-xs text-muted-foreground">{t('mainMetricsUnavailable')}</p>}
      <Link to="/gestionar" className="main-text-link home-manage-link">{t('homeManageLink')}<ArrowRight aria-hidden className="h-4 w-4" /></Link>
    </section>
  )
}
