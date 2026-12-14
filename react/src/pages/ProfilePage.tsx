import { useEffect, useRef, useState, type ReactNode } from 'react'
import DOMPurify from 'dompurify'
import { Link } from 'react-router-dom'
import { useQuery } from '@tanstack/react-query'
import { useTranslation } from 'react-i18next'
import {
  BinocularsIcon,
  StackIcon,
  UsersThreeIcon,
  GearIcon,
  PencilSimpleIcon,
  CameraIcon,
  HeartIcon,
  MapPinLineIcon,
  BuildingsIcon,
  ArrowRightIcon,
  ArrowSquareOutIcon,
  CaretDownIcon,
} from '@phosphor-icons/react'
import { Button } from '@/components/ui/button'
import { allApiRows } from '@/api/collection'
import { authApi } from '@/api/auth'
import { loadImpact } from '@/api/home'
import { mediaUrl, resolveLocalized } from '@/lib/utils'
import { communityUrl } from '@/lib/community'
import { projectCoverUrl, relativeTime } from '@/components/home/project-utils'
import { useTranslationLang } from '@/hooks/use-translation-lang'
import { useAuthStore } from '@/store/auth'
import { AccountSettingsDialog, ProfileEditDialog } from '@/components/profile/ProfileDialogs'
import {
  createdProjectCount,
  normalizeProfile,
  personalObservations,
  profileText,
  uniqueRows,
} from '@/components/profile/profile-data'
import type { Observation, Organization, Project } from '@/types'
import '@/components/profile/profile.css'

function CoverImage({ src }: { src: string }) {
  const [failed, setFailed] = useState(false)
  return failed ? null : <img src={src} alt="" onError={() => setFailed(true)} />
}
function MetricCard({ children, onClick }: { children: ReactNode; onClick?: () => void }) {
  return onClick ? (
    <button type="button" className="profile-metric" onClick={onClick}>
      {children}
    </button>
  ) : (
    <div className="profile-metric">{children}</div>
  )
}

function ProjectRow({
  project,
  lang,
  favorite = false,
}: {
  project: Project
  lang: string
  favorite?: boolean
}) {
  const { t } = useTranslation(),
    [failed, setFailed] = useState(false)
  const cover = projectCoverUrl(project),
    name = resolveLocalized(project.name, lang)
  const count = project.observation_count ?? project.contributions,
    likes = project.total_likes ?? project.likes_count
  return (
    <Link className="profile-project" to={'/projects/' + project.id}>
      <span className="profile-project-image">
        {cover && !failed ? (
          <img src={cover} alt="" onError={() => setFailed(true)} />
        ) : (
          <StackIcon aria-hidden />
        )}
      </span>
      <span className="profile-project-copy">
        <strong>{name}</strong>
        <span className="profile-project-metrics">
          {typeof count === 'number' && (
            <span aria-label={t('profilePage.projectObservations', { count })}>
              <MapPinLineIcon aria-hidden />
              {count}
            </span>
          )}
          {typeof likes === 'number' && (
            <span
              className={favorite || project.is_liked_by_user ? 'is-liked' : ''}
              aria-label={t('profilePage.projectLikes', { count: likes })}
            >
              <HeartIcon
                weight={favorite || project.is_liked_by_user ? 'fill' : 'regular'}
                aria-hidden
              />
              {likes}
            </span>
          )}
        </span>
        {(project.ended || project.draft) && (
          <span className="profile-state">
            {project.ended ? t('ended') : t('profilePage.draft')}
          </span>
        )}
      </span>
    </Link>
  )
}

function Biography({ value }: { value: string }) {
  const { t } = useTranslation(),
    [expanded, setExpanded] = useState(false),
    [expandable, setExpandable] = useState(false)
  const ref = useRef<HTMLDivElement>(null)
  useEffect(() => {
    if (expanded || !ref.current) return
    const element = ref.current,
      measure = () => setExpandable(element.scrollHeight > element.clientHeight + 1)
    const observer = new ResizeObserver(measure)
    observer.observe(element)
    measure()
    return () => observer.disconnect()
  }, [value, expanded])
  const html = DOMPurify.sanitize(value)
  if (!html.trim() || !html.replace(/<[^>]*>/g, '').trim())
    return <p className="profile-muted">{t('profilePage.noBiography')}</p>
  return (
    <div>
      <div
        ref={ref}
        className="profile-biography"
        data-expanded={expanded}
        dangerouslySetInnerHTML={{ __html: html }}
      />
      {expandable && (
        <button
          className="profile-text-action"
          onClick={() => setExpanded(!expanded)}
          aria-expanded={expanded}
        >
          {expanded ? t('profilePage.less') : t('profilePage.more')}
          <CaretDownIcon aria-hidden />
        </button>
      )}
    </div>
  )
}

type SectionProps = {
  title: string
  subtitle?: string
  children: ReactNode
  action?: ReactNode
  id?: string
}
function Section({ title, subtitle, children, action, id }: SectionProps) {
  return (
    <section className="profile-section" id={id} aria-label={title}>
      <header>
        <div>
          <h2>{title}</h2>
          {subtitle && <p>{subtitle}</p>}
        </div>
        {action}
      </header>
      {children}
    </section>
  )
}

function ProjectSection({
  title,
  subtitle,
  rows,
  loading,
  error,
  onRetry,
  lang,
  favorite = false,
  manage = false,
}: {
  title: string
  subtitle: string
  rows?: Project[]
  loading: boolean
  error: boolean
  onRetry: () => void
  lang: string
  favorite?: boolean
  manage?: boolean
}) {
  const { t } = useTranslation(),
    [all, setAll] = useState(false)
  const projects = uniqueRows(rows ?? [])
  const action =
    projects.length > 4 ? (
      manage ? (
        <Link className="profile-text-action" to="/gestionar?tab=all">
          {t('profilePage.viewAll')}
          <ArrowRightIcon aria-hidden />
        </Link>
      ) : (
        <button className="profile-text-action" aria-expanded={all} onClick={() => setAll(!all)}>
          {all ? t('profilePage.less') : t('profilePage.viewAll')}
          <ArrowRightIcon aria-hidden />
        </button>
      )
    ) : undefined
  return (
    <Section title={title} subtitle={subtitle} action={action}>
      <SectionState loading={loading} error={error} empty={!projects.length} onRetry={onRetry} />
      <div className="profile-project-grid">
        {projects.slice(0, all ? undefined : 4).map((project) => (
          <ProjectRow key={project.id} project={project} lang={lang} favorite={favorite} />
        ))}
      </div>
    </Section>
  )
}
function SectionState({
  loading,
  error,
  empty,
  onRetry,
}: {
  loading: boolean
  error: boolean
  empty: boolean
  onRetry: () => void
}) {
  const { t } = useTranslation()
  if (loading)
    return (
      <p className="profile-muted" role="status">
        {t('loading')}
      </p>
    )
  if (error)
    return (
      <p className="profile-error" role="alert">
        {t('profilePage.loadError')}{' '}
        <button onClick={onRetry} className="profile-text-action">
          {t('profilePage.retry')}
        </button>
      </p>
    )
  if (empty) return <p className="profile-muted profile-empty">{t('noResults')}</p>
  return null
}
function OrganizationRow({ org, admin }: { org: Organization; admin: boolean }) {
  const { t } = useTranslation(),
    [failed, setFailed] = useState(false)
  return (
    <Link className="profile-organization" to={'/organizations/' + org.id}>
      <span className="profile-organization-logo">
        {org.logo && !failed ? (
          <img src={mediaUrl(org.logo)} alt="" onError={() => setFailed(true)} />
        ) : (
          <BuildingsIcon aria-hidden />
        )}
      </span>
      <strong>{org.principalName}</strong>
      <span className={'profile-relation' + (admin ? ' is-admin' : '')}>
        {admin ? t('profilePage.administer') : t('profilePage.belong')}
      </span>
      <ArrowRightIcon aria-hidden />
    </Link>
  )
}

export function ProfilePage() {
  const { t } = useTranslation(),
    lang = useTranslationLang(),
    user = useAuthStore((s) => s.user)
  const [edit, setEdit] = useState(false),
    [settings, setSettings] = useState(false),
    [allObservations, setAllObservations] = useState(false)
  const profileQuery = useQuery({ queryKey: ['profile'], queryFn: authApi.getProfile })
  const admin = useQuery({
    queryKey: ['my-admin-projects'],
    queryFn: () => allApiRows<Project>('/project/my_admin_projects/'),
  })
  const participating = useQuery({
    queryKey: ['my-participating'],
    queryFn: () => allApiRows<Project>('/project/my_participating/'),
  })
  const liked = useQuery({
    queryKey: ['my-liked'],
    queryFn: () => allApiRows<Project>('/project/my_liked/'),
  })
  const organizations = useQuery({
    queryKey: ['my-orgs'],
    queryFn: () => allApiRows<Organization>('/organization/mine/'),
  })
  const impact = useQuery({
    queryKey: ['profile', 'impact', user?.pk],
    queryFn: () => loadImpact(),
  })
  const observations = useQuery({
    queryKey: ['profile', 'observations', user?.pk],
    queryFn: () => allApiRows<Observation>('/observations/my/'),
    retry: false,
  })
  if (!profileQuery.data)
    return (
      <div className="profile-page">
        <div className="profile-shell">
          <h1>{t('profile')}</h1>
          <SectionState
            loading={profileQuery.isPending}
            error={profileQuery.isError}
            empty={false}
            onRetry={() => profileQuery.refetch()}
          />
        </div>
      </div>
    )
  const profile = normalizeProfile(profileQuery.data),
    name =
      [profile.first_name, profile.last_name].filter(Boolean).join(' ') ||
      user?.email ||
      t('profile')
  const orgs = uniqueRows(organizations.data ?? []).filter(
      (org) => org.is_creator || org.is_admin || org.is_member !== false,
    ),
    managedOrgs = orgs.filter((o) => o.is_creator || o.is_admin),
    memberOrgs = orgs.filter((o) => !o.is_creator && !o.is_admin)
  const projects = uniqueRows([
    ...(admin.data ?? []),
    ...(participating.data ?? []),
    ...(liked.data ?? []),
  ])
  const rows = personalObservations(observations.data ?? [])
  const observationProject = (row: Observation) =>
    projects.find(
      (p) =>
        p.id === row.project_id ||
        (!row.project_id && p.field_form === (row.field_form_id ?? row.field_form)),
    )
  const created = createdProjectCount(
    admin.isError ? undefined : admin.data,
    profile.created_projects,
  )
  const metrics = [
    {
      label: t('profilePage.myObservations'),
      icon: <BinocularsIcon />,
      value: impact.isError ? null : impact.data?.observations,
      loading: impact.isPending,
    },
    {
      label: t('profilePage.createdProjects'),
      icon: <StackIcon />,
      value: created,
      loading: admin.isPending,
    },
    {
      label: t('organizations'),
      icon: <UsersThreeIcon />,
      value: organizations.isError ? null : organizations.data ? orgs.length : null,
      loading: organizations.isPending,
    },
  ]
  return (
    <div className="profile-page">
      <div className="profile-shell">
        <aside className="profile-identity">
          <div className="profile-cover">
            {profile.cover && <CoverImage key={profile.cover} src={mediaUrl(profile.cover)} />}
            <button aria-label={t('changeCover')} onClick={() => setEdit(true)}>
              <CameraIcon aria-hidden />
            </button>
          </div>
          <div className="profile-avatar" aria-hidden>
            {(profile.first_name || profile.last_name || user?.email || 'G')
              .slice(0, 1)
              .toUpperCase()}
          </div>
          <div className="profile-identity-content">
            <h1>{name}</h1>
            <Biography value={profile.biography} />
            <Button variant="outline" className="profile-edit-button" onClick={() => setEdit(true)}>
              <PencilSimpleIcon aria-hidden />
              {t('editProfile')}
            </Button>
            <section className="profile-identity-section">
              <h2>{t('profilePage.account')}</h2>
              <button className="profile-account-action" onClick={() => setSettings(true)}>
                <span className="profile-icon">
                  <GearIcon aria-hidden />
                </span>
                <span>
                  <strong>{t('profilePage.accountSettings')}</strong>
                  <span>{t('profilePage.accountDescription')}</span>
                </span>
                <ArrowRightIcon aria-hidden />
              </button>
            </section>
            <section className="profile-identity-section">
              <h2>{t('profilePage.community')}</h2>
              <a
                className="profile-account-action"
                href={communityUrl(lang)}
                target="_blank"
                rel="noopener noreferrer"
              >
                <span className="profile-icon">
                  <UsersThreeIcon aria-hidden />
                </span>
                <span>
                  <strong>{t('telegramCommunity')}</strong>
                  <span>{t('profilePage.joinCommunity')}</span>
                </span>
                <ArrowSquareOutIcon aria-hidden />
              </a>
            </section>
          </div>
        </aside>
        <main className="profile-activity">
          <div className="profile-metrics">
            {metrics.map((metric, index) => (
              <MetricCard
                key={metric.label}
                onClick={
                  index === 0
                    ? () => {
                        setAllObservations(true)
                        requestAnimationFrame(() =>
                          document
                            .getElementById('profile-observations')
                            ?.scrollIntoView({ block: 'start', behavior: 'smooth' }),
                        )
                      }
                    : undefined
                }
              >
                <span aria-hidden>{metric.icon}</span>
                <div>
                  <strong
                    aria-label={
                      metric.loading
                        ? t('loading')
                        : metric.value == null
                          ? t('profilePage.unavailable')
                          : String(metric.value)
                    }
                  >
                    {metric.loading ? '…' : (metric.value ?? '—')}
                  </strong>
                  <span>{metric.label}</span>
                </div>
              </MetricCard>
            ))}
          </div>
          <ProjectSection
            title={t('profilePage.myProjects')}
            subtitle={t('profilePage.myProjectsDescription')}
            rows={admin.data}
            loading={admin.isPending}
            error={admin.isError}
            onRetry={() => admin.refetch()}
            lang={lang}
            manage
          />
          <ProjectSection
            title={t('profilePage.participating')}
            subtitle={t('profilePage.participatingDescription')}
            rows={participating.data}
            loading={participating.isPending}
            error={participating.isError}
            onRetry={() => participating.refetch()}
            lang={lang}
          />
          <ProjectSection
            title={t('profilePage.liked')}
            subtitle={t('profilePage.likedDescription')}
            rows={liked.data}
            loading={liked.isPending}
            error={liked.isError}
            onRetry={() => liked.refetch()}
            lang={lang}
            favorite
          />
          <Section
            title={t('profilePage.myOrganizations')}
            subtitle={t('profilePage.myOrganizationsDescription')}
          >
            <SectionState
              loading={organizations.isPending}
              error={organizations.isError}
              empty={false}
              onRetry={() => organizations.refetch()}
            />
            {!organizations.isPending && !organizations.isError && (
              <div className="profile-organization-groups">
                {[
                  { title: t('profilePage.organizationsManaged'), rows: managedOrgs, admin: true },
                  { title: t('profilePage.organizationsMember'), rows: memberOrgs, admin: false },
                ].map((group) => (
                  <div key={group.title}>
                    <h3>{group.title}</h3>
                    {group.rows.length ? (
                      group.rows.map((org) => (
                        <OrganizationRow key={org.id} org={org} admin={group.admin} />
                      ))
                    ) : (
                      <p className="profile-muted profile-empty">{t('noResults')}</p>
                    )}
                  </div>
                ))}
              </div>
            )}
          </Section>
          <Section
            id="profile-observations"
            title={t('profilePage.recentObservations')}
            action={
              rows.length > 4 ? (
                <button
                  className="profile-text-action"
                  onClick={() => setAllObservations(!allObservations)}
                  aria-expanded={allObservations}
                >
                  {allObservations ? t('profilePage.less') : t('profilePage.viewAll')}
                  <ArrowRightIcon aria-hidden />
                </button>
              ) : undefined
            }
          >
            <SectionState
              loading={observations.isPending}
              error={observations.isError}
              empty={!rows.length}
              onRetry={() => observations.refetch()}
            />
            <div className="profile-observation-list">
              {rows.slice(0, allObservations ? undefined : 4).map((row) => {
                const project = observationProject(row),
                  image = row.images?.[0],
                  src = typeof image === 'string' ? image : image?.image,
                  date = relativeTime(row.timestamp || row.created_at, lang),
                  label =
                    profileText(row.description) || t('profilePage.observationId', { id: row.id })
                return (
                  <div className="profile-observation" key={row.id}>
                    {src ? <img src={mediaUrl(src)} alt="" /> : <MapPinLineIcon aria-hidden />}
                    <div>
                      <strong>{label.replace(/<[^>]*>/g, '')}</strong>
                      {project ? (
                        <Link to={'/projects/' + project.id}>
                          {resolveLocalized(project.name, lang)}
                        </Link>
                      ) : (
                        row.project_name && <span>{row.project_name}</span>
                      )}
                    </div>
                    {date && <time dateTime={row.timestamp || row.created_at}>{date}</time>}
                  </div>
                )
              })}
            </div>
          </Section>
        </main>
      </div>
      {edit && <ProfileEditDialog profile={profile} open onOpenChange={setEdit} lang={lang} />}
      {settings && (
        <AccountSettingsDialog profile={profile} open onOpenChange={setSettings} lang={lang} />
      )}
    </div>
  )
}
