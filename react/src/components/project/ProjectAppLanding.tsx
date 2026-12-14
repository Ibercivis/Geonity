import { useTranslation } from 'react-i18next'
import { Link } from 'react-router-dom'
import { Button } from '@/components/ui/button'
import { AppStoreLogo, GooglePlayLogo } from '@/components/main/icons'
import { browserDevice, stores, type Device } from '@/lib/mobile-promotion'
import logo from '@/assets/logo.webp'
import '@/styles/mobile-promotion.css'

/** One presentation for phone Home and historical app=1 entries; no data requests. */
export function ProjectAppLanding({ onContinue, platform }: { onContinue: () => void; platform?: Device }) {
  const { t } = useTranslation()
  const device = platform ?? browserDevice()
  const platforms = device === 'ios' || device === 'android' ? [device] as const : ['android', 'ios'] as const
  return <div className="mobile-promotion h-full overflow-y-auto bg-background text-foreground">
    <section className="mx-auto flex max-w-lg flex-col items-center gap-5 px-5 py-8 text-center" aria-labelledby="app-promotion-title">
      <img src={logo} alt="Geonity" width="64" height="64" className="rounded-xl" />
      <h1 id="app-promotion-title" className="text-3xl font-bold tracking-tight">{t('mobilePromoTitle')}</h1>
      <p className="text-muted-foreground">{t('mobilePromoDescription')}</p>
      <div className="mobile-promotion-actions flex w-full flex-col gap-5">
      <p className="text-sm text-muted-foreground">{t('mobilePromoAvailability')}</p>
      <div className="flex w-full flex-col gap-3">
        {platforms.map(platform => <Button key={platform} asChild className="h-auto min-h-11 whitespace-normal py-3"><a href={stores[platform]}>{platform === 'ios' ? <AppStoreLogo size={20} aria-hidden="true" /> : <GooglePlayLogo size={20} aria-hidden="true" />}{t(platform === 'ios' ? 'mobilePromoApple' : 'mobilePromoGoogle')}</a></Button>)}
        <Button variant="outline" className="h-auto min-h-11 whitespace-normal py-3" onClick={onContinue}>{t('mobilePromoContinue')}</Button>
      </div>
      </div>
      <nav className="flex flex-wrap justify-center gap-x-5 text-sm" aria-label={t('mobilePromoLegal')}>
        <Link className="inline-flex min-h-11 items-center underline focus-visible:outline focus-visible:outline-2" to="/privacy-policy">{t('privacyPolicyLink')}</Link>
        <Link className="inline-flex min-h-11 items-center underline focus-visible:outline focus-visible:outline-2" to="/terms-of-use">{t('tou.title')}</Link>
      </nav>
    </section>
  </div>
}
