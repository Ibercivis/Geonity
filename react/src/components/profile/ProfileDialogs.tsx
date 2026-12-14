import { useRef, useState, useEffect } from 'react'
import { useMutation, useQueryClient } from '@tanstack/react-query'
import { useTranslation } from 'react-i18next'
import { useNavigate, Link } from 'react-router-dom'
import { CameraIcon, SignOutIcon, TrashIcon } from '@phosphor-icons/react'
import {
  Dialog,
  DialogContent,
  DialogHeader,
  DialogTitle,
  DialogFooter,
} from '@/components/ui/dialog'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Button } from '@/components/ui/button'
import { Switch } from '@/components/ui/switch'
import { CountrySelect } from '@/components/ui/country-select'
import { RichTextEditor } from '@/components/ui/rich-text-editor'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select'
import { VersionLabel } from '@/components/shared/VersionLabel'
import { LANGUAGE_LABELS, SUPPORTED_LANGS } from '@/lib/languages'
import { authApi } from '@/api/auth'
import { useAuthStore } from '@/store/auth'
import { toast } from '@/hooks/use-toast'
import { mediaUrl } from '@/lib/utils'
import { profileError, normalizeProfile, profileText } from './profile-data'
import type { UserProfile } from '@/types'

type Props = {
  profile: UserProfile
  open: boolean
  onOpenChange: (open: boolean) => void
  lang: string
}

export function ProfileEditDialog({ profile: original, open, onOpenChange, lang }: Props) {
  const { t } = useTranslation()
  const qc = useQueryClient()
  const setProfile = useAuthStore((s) => s.setProfile)
  const [form, setForm] = useState(() => normalizeProfile(original))
  const [cover, setCover] = useState<File | null>(null)
  const [preview, setPreview] = useState<string | null>(null)
  const [validation, setValidation] = useState('')
  const fileRef = useRef<HTMLInputElement>(null)
  const submitting = useRef(false)
  useEffect(() => {
    return () => {
      if (preview) URL.revokeObjectURL(preview)
    }
  }, [preview])
  const mutation = useMutation({
    mutationFn: async () => {
      const fd = new FormData()
      fd.append('first_name', form.first_name.trim())
      fd.append('last_name', form.last_name.trim())
      fd.append('biography', form.biography)
      const country = typeof form.country === 'string' ? form.country : form.country.code
      // The server rejects an empty country even on PATCH. Omit an unset value
      // so editing a profile without a country remains possible.
      if (country) fd.append('country', country)
      fd.append('visibility', String(form.visibility))
      if (cover) fd.append('cover', cover)
      return authApi.updateProfile(fd)
    },
    onSuccess: (data) => {
      setProfile(data)
      const auth = useAuthStore.getState()
      if(auth.user) auth.setUser({...auth.user,first_name:profileText(data.first_name),last_name:profileText(data.last_name)})
      qc.setQueryData(['profile'], data)
      toast({ title: t('profileUpdated') })
      onOpenChange(false)
    },
    onSettled: () => {
      submitting.current = false
    },
  })
  const set = <K extends keyof UserProfile>(key: K, value: UserProfile[K]) =>
    setForm((prev) => ({ ...prev, [key]: value }))
  const coverUrl = preview || (form.cover ? mediaUrl(form.cover) : null)
  return (
    <Dialog
      open={open}
      onOpenChange={(value) => {
        if (!mutation.isPending) onOpenChange(value)
      }}
    >
      <DialogContent className="profile-dialog max-w-2xl">
        <form
          onSubmit={(event) => {
            event.preventDefault()
            if (submitting.current) return
            if (form.first_name.length > 150 || form.last_name.length > 150) {
              setValidation(t('profilePage.nameValidation'))
              return
            }
            setValidation('')
            submitting.current = true
            mutation.mutate()
          }}
        >
          <DialogHeader>
            <DialogTitle>{t('editProfile')}</DialogTitle>
          </DialogHeader>
          <div className="profile-form">
            <Label htmlFor="profile-cover">{t('cover')}</Label>
            <button
              type="button"
              className="profile-edit-cover"
              onClick={() => fileRef.current?.click()}
              aria-label={t('changeCover')}
            >
              {coverUrl && <img src={coverUrl} alt="" />}
              <span>
                <CameraIcon aria-hidden />
                {t('changeCover')}
              </span>
            </button>
            <input
              ref={fileRef}
              id="profile-cover"
              type="file"
              accept="image/*"
              className="sr-only"
              onChange={(event) => {
                const file = event.target.files?.[0]
                if (!file) return
                if (
                  !file.type.startsWith('image/') ||
                  file.size > 10 * 1024 * 1024
                ) {
                  setValidation(t('profilePage.imageValidation'))
                  return
                }
                setValidation('')
                setCover(file)
                setPreview(URL.createObjectURL(file))
              }}
            />
            <p className="text-xs text-muted-foreground">{t('profileAvatarUnavailable')}</p>
            <div className="profile-form-pair">
              <div>
                <Label htmlFor="profile-first-name">{t('firstName')}</Label>
                <Input
                  id="profile-first-name"
                  autoComplete="given-name"
                  value={form.first_name}
                  maxLength={150}
                  onChange={(e) => set('first_name', e.target.value)}
                />
              </div>
              <div>
                <Label htmlFor="profile-last-name">{t('lastName')}</Label>
                <Input
                  id="profile-last-name"
                  autoComplete="family-name"
                  value={form.last_name}
                  maxLength={150}
                  onChange={(e) => set('last_name', e.target.value)}
                />
              </div>
            </div>
            <div>
              <Label htmlFor="profile-biography">{t('biography')}</Label>
              <RichTextEditor
                id="profile-biography"
                value={form.biography}
                onChange={(value) => set('biography', value)}
                rows={3}
              />
            </div>
            <div>
              <Label>{t('country')}</Label>
              <CountrySelect
                value={typeof form.country === 'string' ? form.country : ''}
                onChange={(value) => set('country', value)}
                lang={lang}
              />
            </div>
            <div className="profile-switch">
              <Switch
                id="profile-public"
                checked={form.visibility}
                onCheckedChange={(value) => set('visibility', value)}
              />
              <Label htmlFor="profile-public">{t('visibility')}</Label>
            </div>
            {(validation || mutation.isError) && (
              <p className="profile-error" role="alert">
                {validation || profileError(mutation.error, t('profilePage.saveError'))}
              </p>
            )}
          </div>
          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              disabled={mutation.isPending}
              onClick={() => onOpenChange(false)}
            >
              {t('cancel')}
            </Button>
            <Button type="submit" disabled={mutation.isPending}>
              {mutation.isPending ? t('loading') : t('save')}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  )
}

export function AccountSettingsDialog({ profile, open, onOpenChange, lang }: Props) {
  const { t, i18n } = useTranslation(),
    qc = useQueryClient(),
    navigate = useNavigate()
  const user = useAuthStore((s) => s.user),
    setProfile = useAuthStore((s) => s.setProfile),
    logout = useAuthStore((s) => s.logout)
  const [language, setLanguage] = useState(profile.language || '')
  const [confirmDelete, setConfirmDelete] = useState(false),
    [keepObservations, setKeepObservations] = useState(true)
  const languageMutation = useMutation({
    mutationFn: () => authApi.updateLanguage(language),
    onSuccess: (data) => {
      qc.setQueryData(['profile'], data)
      setProfile(data)
      if (data.language && data.language !== lang) i18n.changeLanguage(data.language)
      toast({ title: t('profileUpdated') })
    },
  })
  const signOut = () => {
    logout()
    qc.clear()
    navigate('/login')
  }
  const deletion = useMutation({
    mutationFn: () => authApi.deleteAccount(keepObservations),
    onSuccess: signOut,
  })
  return (
    <>
      <Dialog open={open} onOpenChange={onOpenChange}>
        <DialogContent className="profile-dialog max-w-lg">
          <DialogHeader>
            <DialogTitle>{t('profilePage.accountSettings')}</DialogTitle>
          </DialogHeader>
          <div className="profile-form">
            <div>
              <Label>{t('email')}</Label>
              <p className="profile-account-email">{profile.email || user?.email || '—'}</p>
            </div>
            <div>
              <Label htmlFor="account-language">{t('emailLanguage')}</Label>
              <Select
                value={language || '__none__'}
                onValueChange={(value) => setLanguage(value === '__none__' ? '' : value)}
              >
                <SelectTrigger id="account-language">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="__none__">{t('emailLanguageNone')}</SelectItem>
                  {SUPPORTED_LANGS.map((l) => (
                    <SelectItem key={l} value={l}>
                      {LANGUAGE_LABELS[l]}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
              <p className="profile-muted">{t('emailLanguageDesc')}</p>
            </div>
            {languageMutation.isError && (
              <p role="alert" className="profile-error">
                {profileError(languageMutation.error, t('profilePage.saveError'))}
              </p>
            )}
            <Button
              disabled={languageMutation.isPending || language === (profile.language || '')}
              onClick={() => languageMutation.mutate()}
            >
              {languageMutation.isPending ? t('loading') : t('save')}
            </Button>
            <div className="profile-account-links">
              <Link to="/privacy-policy">{t('pp.title')}</Link>
              <Link to="/terms-of-use">{t('tou.title')}</Link>
              <Link to="/about">{t('about')}</Link>
              <VersionLabel />
            </div>
            <Button variant="outline" onClick={signOut}>
              <SignOutIcon aria-hidden />
              {t('logout')}
            </Button>
            <Button
              variant="outline"
              className="text-destructive-text"
              onClick={() => setConfirmDelete(true)}
            >
              <TrashIcon aria-hidden />
              {t('deleteAccount')}
            </Button>
          </div>
        </DialogContent>
      </Dialog>
      <Dialog
        open={confirmDelete}
        onOpenChange={(value) => {
          if (!deletion.isPending) setConfirmDelete(value)
        }}
      >
        <DialogContent className="profile-dialog max-w-md">
          <DialogHeader>
            <DialogTitle>{t('deleteAccount')}</DialogTitle>
          </DialogHeader>
          <p>{t('profilePage.deleteWarning')}</p>
          <div className="profile-switch">
            <Switch
              id="account-keep-observations"
              checked={keepObservations}
              onCheckedChange={setKeepObservations}
            />
            <Label htmlFor="account-keep-observations">{t('keepObservations')}</Label>
          </div>
          {deletion.isError && (
            <p role="alert" className="profile-error">
              {profileError(deletion.error, t('profilePage.saveError'))}
            </p>
          )}
          <DialogFooter>
            <Button
              variant="outline"
              disabled={deletion.isPending}
              onClick={() => setConfirmDelete(false)}
            >
              {t('cancel')}
            </Button>
            <Button
              variant="destructive"
              disabled={deletion.isPending}
              onClick={() => deletion.mutate()}
            >
              {deletion.isPending ? t('loading') : t('deleteAccount')}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </>
  )
}
