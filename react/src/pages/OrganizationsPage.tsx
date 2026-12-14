import { useMemo, useRef, useState } from 'react'
import { useSearchParams } from 'react-router-dom'
import { useTranslation } from 'react-i18next'
import { Tag, Globe, Users, Plus, ArrowRight } from '@/components/main/icons'
import '@/styles/explore.css'
import {
  DEFAULT_ORG_FILTERS,
  ORG_ACTIVITY_VALUES,
  ORG_SORT_VALUES,
  featuredOrgs,
  filterOrgs,
  sortOrgs,
  type OrgFilters,
} from '@/api/orgExplore'
import { Button } from '@/components/ui/button'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select'
import { Pagination } from '@/components/shared/Pagination'
import {
  MainHero,
  FilterBar,
  FilterChip,
  ResetFilters,
  MainState,
  MainSkeleton,
  SectionHeader,
} from '@/components/main/MainUI'
import { CreateOrgDialog } from '@/components/organizations/CreateOrgDialog'
import { FeaturedOrgCard } from '@/components/organizations/FeaturedOrgCard'
import { OrgRowCard } from '@/components/organizations/OrgRowCard'
import { OrgSearchBox } from '@/components/organizations/OrgSearchBox'
import { PendingInvitationsBanner } from '@/components/organizations/PendingInvitationsBanner'
import { useOrgsData } from '@/hooks/use-orgs-data'
import { useTranslationLang } from '@/hooks/use-translation-lang'
import { regionName } from '@/lib/countries'
const PAGE_SIZE = 12,
  ALL = '__all__'
const oneOf = <T extends string>(v: string | null, values: readonly T[], fallback: T): T =>
  values.includes(v as T) ? (v as T) : fallback
export function OrganizationsPage() {
  const { t } = useTranslation(),
    lang = useTranslationLang()
  const [params, setParams] = useSearchParams(),
    [createOpen, setCreateOpen] = useState(false),
    [advanced, setAdvanced] = useState(false)
  const listRef = useRef<HTMLElement>(null)
  const { orgs, types, projects, stats } = useOrgsData()
  const all = orgs.data ?? [],
    orgTypes = types.data ?? []
  const filters: OrgFilters = {
    search: params.get('search') ?? '',
    type: params.get('type') ?? '',
    country: params.get('country') ?? '',
    activity: oneOf(params.get('activity'), ORG_ACTIVITY_VALUES, DEFAULT_ORG_FILTERS.activity),
    mine: params.get('mine') === '1',
    sort: oneOf(params.get('sort'), ORG_SORT_VALUES, DEFAULT_ORG_FILTERS.sort),
  }
  const [draft, setDraft] = useState({ at: filters.search, value: filters.search })
  const searchText = draft.at === filters.search ? draft.value : filters.search
  const countries = [
    ...new Set(all.flatMap((o) => (Array.isArray(o.countries) ? o.countries : []))),
  ].sort()
  const membershipKnown = all.some((o) => typeof o.is_member === 'boolean')
  const changed = (Object.keys(DEFAULT_ORG_FILTERS) as (keyof OrgFilters)[]).some(
    (key) => key !== 'sort' && filters[key] !== DEFAULT_ORG_FILTERS[key],
  )
  const setFilter = (patch: Partial<OrgFilters>) => {
    // Router transitions may still be rendering the previous filters when a
    // second control fires. Merge into the current URL to retain every choice.
    const out = new URLSearchParams(window.location.search)
    out.delete('page')
    for (const key of Object.keys(patch) as (keyof OrgFilters)[]) {
      const value = patch[key]
      if (value === undefined || value === DEFAULT_ORG_FILTERS[key]) out.delete(key)
      else out.set(key, value === true ? '1' : String(value))
    }
    setParams(out, { replace: true })
  }
  const reset = () => {
    setDraft({ at: '', value: '' })
    setParams({}, { replace: true })
  }
  const results = useMemo(
    () => sortOrgs(filterOrgs(orgs.data ?? [], filters, stats), filters.sort, stats),
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [orgs.data, params, stats],
  )
  const featured = useMemo(
    () => (changed ? [] : featuredOrgs(orgs.data ?? [], stats)),
    [changed, orgs.data, stats],
  )
  const pages = Math.max(1, Math.ceil(results.length / PAGE_SIZE)),
    page = Math.min(Math.max(1, Math.floor(Number(params.get('page'))) || 1), pages)
  const labels: Record<OrgFilters['sort'], string> = {
    relevant: t('orgSortRelevant'),
    projects: t('orgSortProjects'),
    name: t('orgSortName'),
  }
  const scrollToList = () =>
    listRef.current?.scrollIntoView({
      block: 'start',
      behavior: window.matchMedia('(prefers-reduced-motion: reduce)').matches
        ? 'instant'
        : 'smooth',
    })
  return (
    <div className="main-page main-page--brand main-page--explore main-page--organizations">
      <MainHero title={t('orgPageTitle')} subtitle={t('mainOrgSubtitle')} action={<Button onClick={() => setCreateOpen(true)}><Plus className="h-4 w-4" aria-hidden />{t('mainCreateOrganization')}</Button>}>
        <OrgSearchBox
          value={searchText}
          onValueChange={(value) => setDraft({ at: filters.search, value })}
          onSubmit={(search) => setFilter({ search })}
          placeholder={t('orgSearchPlaceholder')}
          orgs={all}
          types={orgTypes}
        />
      </MainHero>
      <div className="main-shell">
        <FilterBar
          expanded={advanced}
          onToggle={() => setAdvanced((v) => !v)}
          advanced={
            <Select
              value={filters.activity}
              onValueChange={(activity) =>
                setFilter({ activity: activity as OrgFilters['activity'] })
              }
              disabled={projects.isError}
            >
              <SelectTrigger
                className="main-filter-select"
                aria-label={t('orgFilterActivity')}
                data-active={filters.activity !== 'all'}
              >
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">{t('orgActivityAll')}</SelectItem>
                <SelectItem value="active">{t('orgActivityActive')}</SelectItem>
              </SelectContent>
            </Select>
          }

        >
          <Select
            value={filters.type || ALL}
            onValueChange={(type) => setFilter({ type: type === ALL ? '' : type })}
          >
            <SelectTrigger
              className="main-filter-select"
              aria-label={t('orgFilterType')}
              data-active={!!filters.type}
            >
              <Tag className="h-4 w-4" aria-hidden />
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value={ALL}>{t('mainOrgType')}</SelectItem>
              {orgTypes.map((type) => (
                <SelectItem key={type.id} value={String(type.id)}>
                  {type.type}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
          <Select
            value={filters.country || ALL}
            onValueChange={(country) => setFilter({ country: country === ALL ? '' : country })}
          >
            <SelectTrigger
              className="main-filter-select"
              aria-label={t('country')}
              data-active={!!filters.country}
            >
              <Globe className="h-4 w-4" aria-hidden />
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value={ALL}>{t('country')}</SelectItem>
              {countries.map((c) => (
                <SelectItem key={c} value={c}>
                  {regionName(c, lang)}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
          <Select
            value={filters.mine ? 'mine' : 'all'}
            onValueChange={(value) => setFilter({ mine: value === 'mine' })}
          >
            <SelectTrigger
              className="main-filter-select"
              aria-label={t('mainMembership')}
              data-active={filters.mine}
            >
              <Users className="h-4 w-4" aria-hidden />
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="all">{t('mainAllOrganizations')}</SelectItem>
              <SelectItem value="mine" disabled={!membershipKnown}>
                {t('mainMyOrganizations')}
              </SelectItem>
            </SelectContent>
          </Select>
        </FilterBar>
        {changed && (
          <div className="main-active-filters">
            {filters.search && (
              <FilterChip label={filters.search} onRemove={() => setFilter({ search: '' })} />
            )}
            {filters.type && (
              <FilterChip
                label={orgTypes.find((v) => String(v.id) === filters.type)?.type ?? filters.type}
                onRemove={() => setFilter({ type: '' })}
              />
            )}
            {filters.country && (
              <FilterChip
                label={regionName(filters.country, lang)}
                onRemove={() => setFilter({ country: '' })}
              />
            )}
            {filters.mine && (
              <FilterChip
                label={t('mainMyOrganizations')}
                onRemove={() => setFilter({ mine: false })}
              />
            )}
            {filters.activity !== 'all' && (
              <FilterChip
                label={t('orgActivityActive')}
                onRemove={() => setFilter({ activity: 'all' })}
              />
            )}
            <ResetFilters onClick={reset} />
          </div>
        )}
        <PendingInvitationsBanner />
        {orgs.isPending ? (
          <MainSkeleton count={8} />
        ) : orgs.isError ? (
          <MainState error title={t('homeSectionError')} onRetry={() => orgs.refetch()} />
        ) : (
          <>
            {featured.length > 0 && (
              <section>
                <SectionHeader
                  title={t('orgFeaturedTitle')}
                  action={
                    <button type="button" className="main-text-link" onClick={scrollToList}>
                      {t('orgSeeAll')}
                      <ArrowRight aria-hidden />
                    </button>
                  }
                />
                <div className="main-featured-grid">
                  {featured.map((o) => (
                    <FeaturedOrgCard key={o.id} org={o} />
                  ))}
                </div>
              </section>
            )}
            <section ref={listRef}>
              <div className="org-results-toolbar">
                <SectionHeader title={t('orgAllTitle')} subtitle={t('orgCount', { count: results.length })} />
<Select
              value={filters.sort}
              onValueChange={(sort) => setFilter({ sort: sort as OrgFilters['sort'] })}
            >
              <SelectTrigger className="main-filter-select" aria-label={t('exploreSortBy')}>
                <span>
                  {t('exploreSortBy')}: {labels[filters.sort]}
                </span>
              </SelectTrigger>
              <SelectContent>
                {ORG_SORT_VALUES.map((v) => (
                  <SelectItem key={v} value={v}>
                    {labels[v]}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
              </div>
              {!membershipKnown && all.length > 0 && (
                <p className="main-result-count">{t('mainMembershipUnavailable')}</p>
              )}
              {filters.activity === 'active' && projects.isError ? (
                <MainState
                  error
                  title={t('mainOrganizationActivityUnavailable')}
                  onRetry={() => projects.refetch()}
                />
              ) : !results.length ? (
                <MainState
                  title={t('noResults')}
                  action={changed ? <ResetFilters onClick={reset} /> : undefined}
                />
              ) : (
                <>
                  <div className="main-card-grid">
                    {results.slice((page - 1) * PAGE_SIZE, page * PAGE_SIZE).map((o) => (
                      <OrgRowCard key={o.id} org={o} types={orgTypes} />
                    ))}
                  </div>
                  <div className="main-pagination">
                    <Pagination
                      page={page}
                      pageCount={pages}
                      onChange={(n) => {
                        const out = new URLSearchParams(params)
                        if (n <= 1) out.delete('page')
                        else out.set('page', String(n))
                        setParams(out, { replace: true })
                        scrollToList()
                      }}
                    />
                  </div>
                </>
              )}
            </section>
          </>
        )}
      </div>
      <CreateOrgDialog open={createOpen} onOpenChange={setCreateOpen} />
    </div>
  )
}
