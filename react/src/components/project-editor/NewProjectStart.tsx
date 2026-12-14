import { useState } from 'react'
import { Link } from 'react-router-dom'
import { useQuery } from '@tanstack/react-query'
import { useTranslation } from 'react-i18next'
import {
  ArrowLeftIcon,
  BinocularsIcon,
  PencilSimpleIcon,
  GearIcon,
  CheckCircleIcon,
  FileTextIcon,
  ListBulletsIcon,
  MapTrifoldIcon,
  UsersThreeIcon,
  InfoIcon,
  DotsThreeIcon,
  MapPinIcon,
  DownloadSimpleIcon,
} from '@phosphor-icons/react'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu'
import { allApiRows } from '@/api/collection'
import { projectsApi } from '@/api/projects'
import { resolveLocalized } from '@/lib/utils'
import { relativeTime } from '@/components/home/project-utils'
import { useTranslationLang } from '@/hooks/use-translation-lang'
import { toast } from '@/hooks/use-toast'
import landscape from '@/assets/project-landscape.svg'
import type { Project } from '@/types'
import './new-project.css'

export function NewProjectStart({
  name,
  onNameChange,
  onContinue,
}: {
  name: string
  onNameChange: (name: string) => void
  onContinue: () => void
}) {
  const { t } = useTranslation(),
    lang = useTranslationLang()
  const [downloading, setDownloading] = useState<number | null>(null)
  const drafts = useQuery({
    queryKey: ['my-admin-projects'],
    queryFn: () => allApiRows<Project>('/project/my_admin_projects/'),
  })
  const rows = (drafts.data ?? []).filter(
    (project) => project.draft && (project.is_creator || project.is_admin),
  )
  async function exportProject(project: Project) {
    if (downloading !== null) return
    setDownloading(project.id)
    let url: string | undefined
    try {
      const data = await projectsApi.exportJson(project.id)
      url = URL.createObjectURL(data)
      const anchor = document.createElement('a')
      anchor.href = url
      anchor.download = 'geonity-project-' + project.id + '.json'
      anchor.click()
    } catch {
      toast({
        title: t('error'),
        description: t('newProjectPage.exportError'),
        variant: 'destructive',
      })
    } finally {
      if (url) URL.revokeObjectURL(url)
      setDownloading(null)
    }
  }
  return (
    <div className="new-project-start">
      <div className="new-project-shell">
        <Link className="new-project-back" to="/gestionar">
          <ArrowLeftIcon aria-hidden />
          <span>{t('newProjectPage.title')}</span>
        </Link>
        <div className="new-project-layout">
          <div className="new-project-main">
            <header className="new-project-intro">
              <span className="new-project-binoculars">
                <BinocularsIcon aria-hidden />
              </span>
              <div>
                <h1>{t('newProjectPage.heading')}</h1>
                <p>{t('newProjectPage.description')}</p>
              </div>
            </header>
            <ol className="new-project-steps">
              {[
                { icon: PencilSimpleIcon, label: t('newProjectPage.stepName') },
                { icon: GearIcon, label: t('newProjectPage.stepSetup') },
                { icon: CheckCircleIcon, label: t('newProjectPage.stepPublish') },
              ].map(({ icon: Icon, label }) => (
                <li key={label}>
                  <Icon aria-hidden />
                  <span>{label}</span>
                </li>
              ))}
            </ol>
            <form
              className="new-project-form"
              onSubmit={(event) => {
                event.preventDefault()
                if (name.trim() && name.length <= 200) onContinue()
              }}
            >
              <div className="new-project-name">
                <Label htmlFor="new-project-name">{t('newProjectPage.name')} *</Label>
                <Input
                  id="new-project-name"
                  value={name}
                  maxLength={200}
                  onChange={(event) => onNameChange(event.target.value)}
                  placeholder={t('newProjectPage.placeholder')}
                  required
                  aria-describedby="new-project-count new-project-save-notice"
                />
                <span id="new-project-count" className="new-project-counter">
                  {name.length} / 200
                </span>
              </div>
              <div className="new-project-notice" id="new-project-save-notice">
                <InfoIcon aria-hidden />
                <span>{t('newProjectPage.notice')}</span>
              </div>
              <p className="new-project-save-detail">{t('newProjectPage.saveDetail')}</p>
              <Button
                type="submit"
                className="new-project-continue"
                disabled={!name.trim() || name.length > 200}
              >
                {t('newProjectPage.continue')}
              </Button>
              {rows.length > 0 && (
                <section className="new-project-drafts">
                  <header>
                    <h2>{t('newProjectPage.resume')}</h2>
                    {rows.length > 3 && (
                      <Link to="/gestionar?tab=draft">{t('profilePage.viewAll')}</Link>
                    )}
                  </header>
                  <div className="new-project-draft-grid">
                    {rows.slice(0, 3).map((project) => {
                      const label = resolveLocalized(project.name, lang),
                        modified = relativeTime(project.updated_at, lang)
                      return (
                        <article className="new-project-draft" key={project.id}>
                          <FileTextIcon aria-hidden />
                          <Link to={'/projects/' + project.id + '/edit'}>
                            <strong>{label}</strong>
                            <span>
                              {modified
                                ? t('newProjectPage.edited', { time: modified })
                                : t('profilePage.draft')}
                            </span>
                          </Link>
                          <DropdownMenu>
                            <DropdownMenuTrigger asChild>
                              <Button
                                type="button"
                                variant="ghost"
                                size="icon"
                                aria-label={t('newProjectPage.options', { name: label })}
                              >
                                <DotsThreeIcon aria-hidden />
                              </Button>
                            </DropdownMenuTrigger>
                            <DropdownMenuContent>
                              <DropdownMenuItem asChild>
                                <Link to={'/projects/' + project.id + '/edit'}>
                                  {t('newProjectPage.resumeEditing')}
                                </Link>
                              </DropdownMenuItem>
                              <DropdownMenuItem
                                disabled={downloading !== null}
                                onSelect={() => exportProject(project)}
                              >
                                <DownloadSimpleIcon aria-hidden className="mr-2" />
                                {t('newProjectPage.export')}
                              </DropdownMenuItem>
                            </DropdownMenuContent>
                          </DropdownMenu>
                        </article>
                      )
                    })}
                  </div>
                </section>
              )}
              {drafts.isError && (
                <p className="new-project-save-detail">
                  {t('newProjectPage.draftsError')}{' '}
                  <button
                    type="button"
                    className="new-project-retry"
                    onClick={() => drafts.refetch()}
                  >
                    {t('profilePage.retry')}
                  </button>
                </p>
              )}

            </form>
          </div>
          <aside className="new-project-next">
            <div className="new-project-illustration">
              <img src={landscape} alt="" />
              <MapPinIcon weight="fill" aria-hidden />
            </div>
            <h2>{t('newProjectPage.next')}</h2>
            <ul>
              {[
                { icon: FileTextIcon, label: t('newProjectPage.info') },
                { icon: ListBulletsIcon, label: t('newProjectPage.questions') },
                { icon: MapTrifoldIcon, label: t('newProjectPage.map') },
                { icon: UsersThreeIcon, label: t('newProjectPage.organizations') },
              ].map(({ icon: Icon, label }) => (
                <li key={label}>
                  <span>
                    <Icon aria-hidden />
                  </span>
                  <p>{label}</p>
                </li>
              ))}
            </ul>
          </aside>
        </div>
      </div>
    </div>
  )
}
