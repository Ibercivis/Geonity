import { useState } from 'react'
import { useTranslation } from 'react-i18next'
import { Alert, AlertDescription } from '@/components/ui/alert'
import { Button } from '@/components/ui/button'
import { X, AppStoreLogo, GooglePlayLogo } from '@/components/main/icons'
import { browserDevice, prefersBrowser, rememberBrowser, stores } from '@/lib/mobile-promotion'

export function MobilePromotionBanner() {
  const { t } = useTranslation()
  const [dismissed, setDismissed] = useState(prefersBrowser)
  const device = browserDevice()
  if (dismissed || (device !== 'ios' && device !== 'android')) return null
  return <Alert role="region" aria-label={t('mobilePromoBannerTitle')} className="mb-5 flex flex-wrap items-center gap-3">
    <AlertDescription className="min-w-0 flex-1 basis-48">
      <p className="font-semibold">{t('mobilePromoBannerTitle')}</p>
      <p>{t('mobilePromoBannerDescription')}</p>
    </AlertDescription>
    <Button variant="outline" asChild className="h-auto min-h-11 whitespace-normal"><a href={stores[device]}>{device === 'ios' ? <AppStoreLogo aria-hidden="true" size={18} /> : <GooglePlayLogo aria-hidden="true" size={18} />}{t(device === 'ios' ? 'mobilePromoApple' : 'mobilePromoGoogle')}</a></Button>
    <Button variant="ghost" className="h-11 w-11" aria-label={t('mobilePromoDismiss')} onClick={() => { rememberBrowser(); setDismissed(true) }}><X aria-hidden="true" size={20} /></Button>
  </Alert>
}
