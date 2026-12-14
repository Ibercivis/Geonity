import { useMemo } from 'react'
import { useQuery } from '@tanstack/react-query'
import { useTranslation } from 'react-i18next'
import { Sparkles, Search } from '@/components/main/icons'
import { loadHomeDashboard, loadManageSummary } from '@/api/home'
import { sortProjects } from '@/api/explore'
import { useAllProjects } from '@/hooks/use-all-projects'
import { useAuthStore } from '@/store/auth'
import { useTranslationLang } from '@/hooks/use-translation-lang'
import { HomeHero } from '@/components/home/HomeHero'
import { ContinueProjectCard } from '@/components/home/ContinueProjectCard'
import { DiscoverProjectCard } from '@/components/home/DiscoverProjectCard'
import { ManageCard } from '@/components/home/ManageCard'
import { ImpactCard } from '@/components/home/ImpactCard'
import { MainState, MainSkeleton, SectionHeader } from '@/components/main/MainUI'
export function HomePage() {
  const { t } = useTranslation()
  const lang = useTranslationLang()
  const user = useAuthStore((s) => s.user)
  const dashboard = useQuery({
    queryKey: ['home', 'personal', user?.pk, lang],
    queryFn: loadHomeDashboard,
    enabled: !!user,
  })
  const managed = useQuery({
    queryKey: ['manage', 'summary', user?.pk, lang],
    queryFn: loadManageSummary,
    enabled: !!user,
  })
  const discover = useAllProjects()
  const continuing = dashboard.data?.continuing
  const candidates = useMemo(() => {
    const mine = new Set(continuing?.map((p) => p.id))
    return sortProjects(
      (discover.data ?? []).filter((p) => !p.draft && !p.ended && !mine.has(p.id)),
      'recommended',
    ).slice(0, 4)
  }, [discover.data, continuing])
  const counts = managed.data
  const continueFailed = dashboard.isError || dashboard.data?.continueError
  return (
    <div className="main-page main-page--home">
      <HomeHero />
      <div className="main-shell main-dashboard">
        <div className="main-home-content">
          {dashboard.isLoading ? (
            <MainSkeleton count={3} rows />
          ) : (
            continuing &&
            continuing.length > 0 && (
              <section>
                <SectionHeader
                  title={t('homeContinueTitle')}
                  subtitle={t('homeContinueSubtitle')}
                  icon={Sparkles}
                />
                <div className="main-continue-grid">
                  {continuing.slice(0, 3).map((p) => (
                    <ContinueProjectCard key={p.id} project={p} />
                  ))}
                </div>
              </section>
            )
          )}
          {continueFailed && (
            <MainState
              error
              title={t('mainParticipationUnavailable')}
              onRetry={() => dashboard.refetch()}
            />
          )}
          <section>
            <SectionHeader
              title={t('homeDiscoverTitle')}
              subtitle={t('homeDiscoverSubtitle')}
              icon={Search}
              action={{ to: '/explorar', label: t('homeSeeAllProjects') }}
            />
            {discover.isLoading ? (
              <MainSkeleton />
            ) : discover.isError ? (
              <MainState error title={t('homeSectionError')} onRetry={() => discover.refetch()} />
            ) : candidates.length === 0 ? (
              <MainState title={t('noResults')} />
            ) : (
              <div className="main-card-grid main-discover-grid">
                {candidates.map((p) => (
                  <DiscoverProjectCard key={p.id} project={p} />
                ))}
              </div>
            )}
          </section>
        </div>
        <aside className="main-sidebar">
          <ManageCard summary={counts} loading={managed.isLoading} error={managed.isError} />
          <ImpactCard
            impact={dashboard.data?.impact}
            loading={dashboard.isLoading}
            error={dashboard.isError || dashboard.data?.impactError}
          />
        </aside>
      </div>
    </div>
  )
}
