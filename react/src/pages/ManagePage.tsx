import { useMemo, useRef } from 'react'
import { Link, useSearchParams } from 'react-router-dom'
import { useQuery } from '@tanstack/react-query'
import { useTranslation } from 'react-i18next'
import { Layers, Plus, Search, X, Database, ExternalLink } from '@/components/main/icons'
import { config } from '@/config/env'
import { MANAGE_PAGE_SIZE, MANAGE_TABS, type ManageTab } from '@/api/manage'
import { normalize } from '@/api/explore'
import { projectsApi } from '@/api/projects'
import { useManagedProjects } from '@/hooks/use-managed-projects'
import { useAllProjects } from '@/hooks/use-all-projects'
import { Button } from '@/components/ui/button'
import { Pagination } from '@/components/shared/Pagination'
import { ManageProjectRow } from '@/components/manage/ManageProjectRow'
import { RecentActivityCard } from '@/components/manage/RecentActivityCard'
import { MainState, MainSkeleton } from '@/components/main/MainUI'
import { useTranslationLang } from '@/hooks/use-translation-lang'
import { resolveLocalized } from '@/lib/utils'
type Tab = ManageTab | 'all'
export function ManagePage() {
  const { t } = useTranslation()
  const lang = useTranslationLang()
  const [params, setParams] = useSearchParams()
  const requested = params.get('tab')
  const tab: Tab =
    requested === 'all' || MANAGE_TABS.includes(requested as ManageTab)
      ? (requested as Tab)
      : 'active'
  const search = params.get('search') ?? ''
  const listRef = useRef<HTMLDivElement>(null)
  const query = useManagedProjects()
  const catalog = useAllProjects()
  const enriched = useMemo(() => {
    const metadata = new Map(catalog.data?.map((p) => [p.id, p]))
    return query.data?.map((p) => ({
      ...p,
      description: p.description ?? metadata.get(p.id)?.description,
      topics: p.topics ?? metadata.get(p.id)?.topic,
    }))
  }, [catalog.data, query.data])
  const { data: topics = [] } = useQuery({
    queryKey: ['topics', lang],
    queryFn: projectsApi.topics,
  })
  const counts = query.data
    ? {
        all: query.data.length,
        active: query.data.filter((p) => !p.draft && !p.ended).length,
        draft: query.data.filter((p) => p.draft).length,
        ended: query.data.filter((p) => !p.draft && p.ended).length,
      }
    : undefined
  const results = useMemo(
    () =>
      (enriched ?? []).filter(
        (p) =>
          (tab === 'all' ||
            (tab === 'draft'
              ? p.draft
              : tab === 'ended'
                ? !p.draft && p.ended
                : !p.draft && !p.ended)) &&
          (!search ||
            normalize(
              resolveLocalized(p.name, lang) + ' ' + resolveLocalized(p.description ?? '', lang),
            ).includes(normalize(search))),
      ),
    [enriched, tab, search, lang],
  )
  const pageCount = Math.max(1, Math.ceil(results.length / MANAGE_PAGE_SIZE))
  const page = Math.min(Math.max(1, Math.floor(Number(params.get('page'))) || 1), pageCount)
  const update = (key: string, value: string) => {
    const next = new URLSearchParams(window.location.search)
    next.delete('page')
    if (value) next.set(key, value)
    else next.delete(key)
    setParams(next, { replace: true })
  }
  const labels: Record<Tab, string> = {
    all: t('mainAllProjects'),
    active: t('manageTabActive'),
    draft: t('manageTabDraft'),
    ended: t('manageTabEnded'),
  }
  return (
    <div className="main-page main-page--brand main-page--manage">
      <div className="main-shell">
        <header className="main-manage-header">
          <div className="main-section-heading">
            <span className="main-icon-tile">
              <Layers aria-hidden />
            </span>
            <div>
              <h1>{t('manageTitle')}</h1>
              <p>{t('mainManageDescription')}</p>
            </div>
          </div>
          <Button asChild size="lg">
            <Link to="/projects/new">
              <Plus className="h-5 w-5" aria-hidden />
              {t('mainCreateProject')}
            </Link>
          </Button>
        </header>
        <div className="main-manage-layout">
          <section className="min-w-0">
            <div className="main-manage-toolbar">
              <div className="main-tabs" role="group" aria-label={t('mainProjectStatus')}>
                {(['all', ...MANAGE_TABS] as Tab[]).map((key) => (
                  <button
                    className="main-tab"
                    key={key}
                    type="button"
                    aria-pressed={key === tab}
                    onClick={() => update('tab', key === 'active' ? '' : key)}
                  >
                    {labels[key]}
                    {counts ? ` (${counts[key]})` : ''}
                  </button>
                ))}
              </div>
              <label className="main-inline-search">
                <Search aria-hidden />
                <input
                  value={search}
                  onChange={(e) => update('search', e.target.value)}
                  placeholder={t('mainSearchManaged')}
                  aria-label={t('mainSearchManaged')}
                />
                {search && (
                  <button
                    type="button"
                    onClick={() => update('search', '')}
                    aria-label={t('mainClearSearch')}
                  >
                    <X className="h-4 w-4" />
                  </button>
                )}
              </label>
            </div>
            {query.isPending ? (
              <MainSkeleton count={4} rows />
            ) : query.isError ? (
              <MainState error title={t('homeSectionError')} onRetry={() => query.refetch()} />
            ) : !query.data?.length ? (
              <MainState
                title={t('manageEmptyAll')}
                action={
                  <Button asChild>
                    <Link to="/projects/new">{t('manageCreateFirst')}</Link>
                  </Button>
                }
              />
            ) : !results.length ? (
              <MainState title={search ? t('noResults') : t(`manageEmpty_${tab}`)} />
            ) : (
              <div ref={listRef} className="main-manage-list">
                {results.slice((page - 1) * MANAGE_PAGE_SIZE, page * MANAGE_PAGE_SIZE).map((p) => (
                  <ManageProjectRow key={p.id} project={p} topics={topics} />
                ))}
                <div className="main-pagination">
                  <p className="main-result-count">
                    {t('mainShowingProjects', { count: results.length })}
                  </p>
                  <Pagination
                    page={page}
                    pageCount={pageCount}
                    onChange={(n) => {
                      const next = new URLSearchParams(params)
                      if (n <= 1) next.delete('page')
                      else next.set('page', String(n))
                      setParams(next, { replace: true })
                      listRef.current?.scrollIntoView({
                        block: 'start',
                        behavior: window.matchMedia('(prefers-reduced-motion: reduce)').matches
                          ? 'instant'
                          : 'smooth',
                      })
                    }}
                  />
                </div>
              </div>
            )}
          </section>
          <aside className="main-sidebar">
            <a
              className="main-panel main-admin-link"
              href={config.adminUrl}
              target="_blank"
              rel="noopener noreferrer"
            >
              <Database aria-hidden />
              <span>
                <strong>Geonity Admin</strong>
                <span>{t('adminPanelDesc')}</span>
              </span>
              <ExternalLink aria-hidden />
            </a>
            <RecentActivityCard />
          </aside>
        </div>
      </div>
    </div>
  )
}
