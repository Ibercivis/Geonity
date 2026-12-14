import { TopicFilter } from '@/components/explore/TopicFilter'
import '@/styles/explore.css'
import { MobilePromotionBanner } from '@/components/shared/MobilePromotionBanner'
import { useMemo, useState } from 'react'
import { useSearchParams, useLocation, useNavigate } from 'react-router-dom'
import { useQuery } from '@tanstack/react-query'
import { useTranslation } from 'react-i18next'
import { projectsApi } from '@/api/projects'
import { allApiRows } from '@/api/collection'
import { useAuthStore } from '@/store/auth'
import type { Project } from '@/types'
import {
  ACCESS_VALUES,
  DEFAULT_FILTERS,
  SORT_VALUES,
  STATUS_VALUES,
  availableProjectSorts,
  filterProjects,
  sortProjects,
  type ExploreFilters,
} from '@/api/explore'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select'
import {
  MainHero,
  FilterBar,
  FilterChip,
  ResetFilters,
  MainState,
  MainSkeleton,
} from '@/components/main/MainUI'
import { ProjectSearchBox } from '@/components/shared/ProjectSearchBox'
import { Pagination } from '@/components/shared/Pagination'
import { ExploreProjectCard } from '@/components/home/ExploreProjectCard'
import { useAllProjects } from '@/hooks/use-all-projects'
import { useTranslationLang } from '@/hooks/use-translation-lang'
import { countryName } from '@/lib/countries'
import { Globe, CheckCircle2, Lock } from '@/components/main/icons'
const PAGE_SIZE = 12,
  ALL = '__all__'
const oneOf = <T extends string>(v: string | null, values: readonly T[], fallback: T): T =>
  values.includes(v as T) ? (v as T) : fallback
export function ExplorePage() {
  const { t } = useTranslation()
  const lang = useTranslationLang()
  const [params] = useSearchParams()
  const location = useLocation()
  const navigate = useNavigate()
  const user = useAuthStore(s => s.user)
  const setParams = (out: URLSearchParams, options = { replace: true }) => navigate({ pathname: location.pathname, search: out.toString(), hash: location.hash }, options)
  const catalog = useAllProjects()
  const sorts = availableProjectSorts(catalog.data ?? [])
  const filters: ExploreFilters = {
    search: params.get('search') ?? '',
    topic: [...new Set(params.getAll('topic').filter(Boolean))],
    country: params.get('country') ?? '',
    status: oneOf(params.get('status'), STATUS_VALUES, DEFAULT_FILTERS.status),
    access: oneOf(params.get('access'), ACCESS_VALUES, DEFAULT_FILTERS.access),
    sort: oneOf(params.get('sort'), catalog.data ? sorts : SORT_VALUES, DEFAULT_FILTERS.sort),
  }
  const [draft, setDraft] = useState({ at: filters.search, value: filters.search })
  const needsDrafts = filters.status === 'draft' || filters.status === 'all'
  // This owner/admin-scoped server collection is also used by Manage.
  // Never use the platform-wide /project/drafts/ or explore-drafts endpoints.
  const authorized = useQuery({
    queryKey: ['explore', 'authorized-drafts', user?.pk, lang],
    queryFn: () => allApiRows<Project>('/project/my_admin_projects/'),
    enabled: !!user && needsDrafts,
    retry: false,
  })
  const authorizedDrafts = useMemo(() => needsDrafts && !authorized.isError ? (authorized.data ?? []).filter(p => p.draft && (p.is_creator === true || p.is_admin === true)) : [], [authorized.data, authorized.isError, needsDrafts])
  const authorizedDraftIds = useMemo(() => new Set(authorizedDrafts.map(p => p.id)), [authorizedDrafts])
  const visibleCatalog = useMemo(() => [...(filters.status === 'draft' ? [] : catalog.data ?? []).filter(p => !p.draft), ...authorizedDrafts], [catalog.data, authorizedDrafts, filters.status])
  const loading = filters.status === 'draft' ? authorized.isPending : catalog.isPending || (needsDrafts && authorized.isPending)
  const failed = filters.status === 'draft' ? authorized.isError : catalog.isError
  const searchText = draft.at === filters.search ? draft.value : filters.search
  const { data: topics = [] } = useQuery({
    queryKey: ['topics', lang],
    queryFn: projectsApi.topics,
  })
  const { data: countries = [] } = useQuery({
    queryKey: ['project-countries'],
    queryFn: projectsApi.countries,
  })
  const setFilter = (patch: Partial<ExploreFilters>) => {
    const out = new URLSearchParams(window.location.search)
    out.delete('page')
    for (const key of Object.keys(patch) as (keyof ExploreFilters)[]) {
      const value = patch[key]
      if (Array.isArray(value)) { out.delete(key); value.forEach(item => out.append(key, item)) }
      else if (value === undefined || value === DEFAULT_FILTERS[key]) out.delete(key)
      else out.set(key, value)
    }
    setParams(out, { replace: true })
  }
  const reset = () => {
    setDraft({ at: '', value: '' })
    const out = new URLSearchParams(params)
    for (const key of [...Object.keys(DEFAULT_FILTERS), 'page']) out.delete(key)
    setParams(out, { replace: true })
  }
  const results = useMemo(
    () =>
      sortProjects(filterProjects(visibleCatalog, filters, lang, topics, authorizedDraftIds), filters.sort, lang),
    // URL is the source of truth for the filters.
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [visibleCatalog, authorizedDraftIds, params, lang, topics],
  )
  const pages = Math.max(1, Math.ceil(results.length / PAGE_SIZE))
  const page = Math.min(Math.max(1, Math.floor(Number(params.get('page'))) || 1), pages)
  const selectedTopics = filters.topic as string[]
  const locationLabel = (value: string) => value.toLowerCase() === 'global' ? t('exploreLocationGlobal') : countryName(value, lang)
  const changed = Object.keys(DEFAULT_FILTERS).some(
    (key) => key === 'topic' ? selectedTopics.length > 0 : filters[key as keyof ExploreFilters] !== DEFAULT_FILTERS[key as keyof ExploreFilters],
  )
  const sortLabels: Record<ExploreFilters['sort'], string> = {
    recommended: t('exploreSortRecommended'),
    likes: t('exploreSortLikes'),
    observations: t('sortMostObservations'),
    last_observation: t('sortLastObservation'),
    created_at: t('mainSortNewest'),
    oldest: t('mainSortOldest'),
    name: t('mainSortName'),
  }
  const statusLabel = {
    active: t('exploreStatusActive'),
    draft: t('manageTabDraft'),
    ended: t('exploreStatusEnded'),
    all: t('exploreStatusAll'),
  }
  const accessLabel = {
    all: t('exploreAccessAll'),
    public: t('exploreAccessPublic'),
    protected: t('exploreAccessProtected'),
  }
  return (
    <div className="main-page main-page--brand main-page--explore">
      <MainHero title={t('exploreTitle')} subtitle={t('mainExploreSubtitle')}>
        <ProjectSearchBox
          value={searchText}
          onValueChange={(value) => setDraft({ at: filters.search, value })}
          onSubmit={(search) => setFilter({ search })}
          placeholder={t('exploreSearchPlaceholder')}
        />
      </MainHero>
      <div className="main-shell">
        <MobilePromotionBanner />
        <FilterBar>
          <TopicFilter topics={topics} selected={selectedTopics} onChange={topic => setFilter({ topic })} />
          <Select
            value={filters.country || ALL}
            onValueChange={(country) => setFilter({ country: country === ALL ? '' : country })}
          >
            <SelectTrigger
              className="main-filter-select"
              aria-label={t('exploreLocation')}
              data-active={!!filters.country}
            >
              <Globe className="h-4 w-4" aria-hidden />
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value={ALL}>{t('exploreLocation')}</SelectItem>
              {countries.map((c) => (
                <SelectItem key={c.country} value={c.country}>
                  {locationLabel(c.country)}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
          <Select
            value={filters.status}
            onValueChange={(status) => setFilter({ status: status as ExploreFilters['status'] })}
          >
            <SelectTrigger
              className="main-filter-select"
              aria-label={t('exploreFilterStatus')}
              data-active={filters.status !== DEFAULT_FILTERS.status}
            >
              <CheckCircle2 className="h-4 w-4" aria-hidden />
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              {STATUS_VALUES.map((v) => (
                <SelectItem key={v} value={v}>
                  {statusLabel[v]}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
            <Select
              value={filters.access}
              onValueChange={(access) => setFilter({ access: access as ExploreFilters['access'] })}
            >
              <SelectTrigger
                className="main-filter-select"
                aria-label={t('exploreFilterAccess')}
                data-active={filters.access !== 'all'}
              >
                <Lock className="h-4 w-4" aria-hidden />
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                {ACCESS_VALUES.map((v) => (
                  <SelectItem key={v} value={v}>
                    {accessLabel[v]}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
        </FilterBar>
        {changed && (
          <div className="main-active-filters">
            {filters.search && (
              <FilterChip label={filters.search} onRemove={() => setFilter({ search: '' })} />
            )}
            {selectedTopics.map(id => <FilterChip key={id} label={topics.find(topic => String(topic.id) === id)?.topic ?? id} onRemove={() => setFilter({ topic: selectedTopics.filter(value => value !== id) })} />)}
            {filters.country && (
              <FilterChip
                label={locationLabel(filters.country)}
                onRemove={() => setFilter({ country: '' })}
              />
            )}
            {filters.status !== DEFAULT_FILTERS.status && (
              <FilterChip
                label={statusLabel[filters.status]}
                onRemove={() => setFilter({ status: DEFAULT_FILTERS.status })}
              />
            )}
            {filters.access !== 'all' && (
              <FilterChip
                label={accessLabel[filters.access]}
                onRemove={() => setFilter({ access: 'all' })}
              />
            )}
            {changed && <ResetFilters onClick={reset} />}
          </div>
        )}
        <div className="explore-results-toolbar">
        {!loading && !failed && (
          <p className="main-result-count" role="status">
            {t('exploreProjectsCount', { count: results.length })}
          </p>
        )}
            <Select
              value={filters.sort}
              onValueChange={(sort) => setFilter({ sort: sort as ExploreFilters['sort'] })}
            >
              <SelectTrigger className="main-filter-select" aria-label={t('exploreSortBy')}>
                <span>
                  {t('exploreSortBy')}: {sortLabels[filters.sort]}
                </span>
              </SelectTrigger>
              <SelectContent>
                {sorts.map((v) => (
                  <SelectItem key={v} value={v}>
                    {sortLabels[v]}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
        </div>
        {needsDrafts && <p className="main-result-count">{t('exploreAuthorizedDrafts')}</p>}
        {needsDrafts && authorized.isError && filters.status !== 'draft' && <MainState error title={t('homeSectionError')} onRetry={() => authorized.refetch()} />}
        {loading ? (
          <MainSkeleton count={8} />
        ) : failed ? (
          <MainState error title={t('homeSectionError')} onRetry={() => filters.status === 'draft' ? authorized.refetch() : catalog.refetch()} />
        ) : !results.length ? (
          <MainState
            title={t('noResults')}
            action={changed ? <ResetFilters onClick={reset} /> : undefined}
          />
        ) : (
          <>
            <div className="main-card-grid">
              {results.slice((page - 1) * PAGE_SIZE, page * PAGE_SIZE).map((p) => (
                <ExploreProjectCard key={p.id} project={p} />
              ))}
            </div>
            <div className="main-pagination">
              <Pagination
                page={page}
                pageCount={pages}
                onChange={(value) => {
                  const out = new URLSearchParams(params)
                  if (value <= 1) out.delete('page')
                  else out.set('page', String(value))
                  setParams(out, { replace: true })
                  document.querySelector('.main-page')?.scrollTo({
                    top: 200,
                    behavior: window.matchMedia('(prefers-reduced-motion: reduce)').matches
                      ? 'instant'
                      : 'smooth',
                  })
                }}
              />
            </div>
          </>
        )}
      </div>
    </div>
  )
}
