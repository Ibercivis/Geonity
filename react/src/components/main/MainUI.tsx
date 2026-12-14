import type { ReactNode } from 'react'
import { useTranslation } from 'react-i18next'
import { Link } from 'react-router-dom'
import { ArrowRight, Filters, RotateCcw, X, AlertCircle, Search, type MainIcon } from './icons'
import { Button } from '@/components/ui/button'

export function MainHero({
  title,
  subtitle,
  children,
  home = false,
  icon: Icon,
  action,
}: {
  title: string
  subtitle?: string
  children?: ReactNode
  home?: boolean
  icon?: MainIcon
  action?: ReactNode
}) {
  return (
    <section className={`main-hero ${home ? 'main-hero--home' : ''}`}>
      <div className="main-hero-inner">
        <div className="main-hero-title">
          {Icon && (
            <span className="main-icon-tile">
              <Icon aria-hidden />
            </span>
          )}
          <h1>{title}</h1>
        </div>
        {subtitle && <p>{subtitle}</p>}
        {children && <div className="main-hero-search">{children}</div>}
      </div>
      {action && <div className="main-hero-action">{action}</div>}
    </section>
  )
}
export function SectionHeader({
  title,
  subtitle,
  icon: Icon,
  action,
}: {
  title: string
  subtitle?: string
  icon?: MainIcon
  action?: { to: string; label: string } | ReactNode
}) {
  return (
    <div className="main-section-header">
      <div className="main-section-heading">
        {Icon && (
          <span className="main-icon-tile">
            <Icon aria-hidden />
          </span>
        )}
        <div>
          <h2>{title}</h2>
          {subtitle && <p>{subtitle}</p>}
        </div>
      </div>
      {action && typeof action === 'object' && 'to' in action ? (
        <Link className="main-text-link" to={action.to as string}>
          {action.label as string}
          <ArrowRight aria-hidden />
        </Link>
      ) : (
        (action as ReactNode)
      )}
    </div>
  )
}
export function FilterBar({
  children,
  sort,
  advanced,
  expanded,
  onToggle,
}: {
  children: ReactNode
  sort?: ReactNode
  advanced?: ReactNode
  expanded?: boolean
  onToggle?: () => void
}) {
  const { t } = useTranslation()
  return (
    <div className="main-filter-region">
      <div className="main-filter-bar">
        <span className="main-filter-label">
          <Filters aria-hidden />
          {t('mainFilters')}
        </span>
        {children}
        {advanced && (
          <Button
            variant="ghost"
            className="main-filter-more"
            aria-expanded={!!expanded}
            aria-controls={expanded ? 'advanced-filters' : undefined}
            onClick={onToggle}
          >
            <Filters aria-hidden />
            {t('mainMoreFilters')}
          </Button>
        )}
        {sort && <div className="main-filter-sort">{sort}</div>}
      </div>
      {advanced && expanded && (
        <div id="advanced-filters" className="main-advanced-filters">
          {advanced}
        </div>
      )}
    </div>
  )
}
export function FilterChip({ label, onRemove }: { label: string; onRemove: () => void }) {
  const { t } = useTranslation()
  return (
    <button
      className="main-filter-chip"
      type="button"
      onClick={onRemove}
      aria-label={t('mainRemoveFilter', { filter: label })}
    >
      {label}
      <X aria-hidden />
    </button>
  )
}
export function ResetFilters({ onClick }: { onClick: () => void }) {
  const { t } = useTranslation()
  return (
    <button className="main-reset" type="button" onClick={onClick}>
      <RotateCcw aria-hidden />
      {t('exploreClearFilters')}
    </button>
  )
}
export function MainState({
  title,
  description,
  error,
  onRetry,
  action,
}: {
  title: string
  description?: string
  error?: boolean
  onRetry?: () => void
  action?: ReactNode
}) {
  const { t } = useTranslation()
  const Icon = error ? AlertCircle : Search
  return (
    <div className="main-state" role={error ? 'alert' : 'status'}>
      <Icon aria-hidden />
      <h3>{title}</h3>
      {description && <p>{description}</p>}
      {onRetry && (
        <Button variant="outline" onClick={onRetry}>
          {t('retry')}
        </Button>
      )}
      {action}
    </div>
  )
}
export function MainSkeleton({ count = 4, rows = false }: { count?: number; rows?: boolean }) {
  const { t } = useTranslation()
  return (
    <div
      className={rows ? 'main-skeleton-rows' : 'main-card-grid'}
      role="status"
      aria-label={t('loading')}
    >
      {Array.from({ length: count }, (_, i) => (
        <div key={i} className="main-skeleton" aria-hidden />
      ))}
    </div>
  )
}
export function StatusBadge({ draft, ended }: { draft?: boolean; ended?: boolean }) {
  const { t } = useTranslation()
  return (
    <span className={`main-status ${draft ? 'is-draft' : ended ? 'is-ended' : 'is-active'}`}>
      <span aria-hidden />
      {draft ? t('manageStatusDraft') : ended ? t('manageStatusEnded') : t('mainProjectActive')}
    </span>
  )
}
