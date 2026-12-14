import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { useTranslation } from 'react-i18next'
import { Button } from '@/components/ui/button'
import { ArrowRight } from '@/components/main/icons'
import { useAuthStore } from '@/store/auth'
import { greetingPeriod, welcomeForBrowser } from './home-greeting'
function Greeting({ account }: { account: number }) {
  const { t } = useTranslation()
  const user = useAuthStore(s => s.user)
  const profile = useAuthStore(s => s.profile)
  const [welcome] = useState(() => welcomeForBrowser(account))
  useEffect(() => {
    try {
      sessionStorage.setItem(`geonity.home.session.v1:${account}`, welcome ? 'welcome' : 'returning')
      localStorage.setItem(`geonity.home.seen.v1:${account}`, '1')
    } catch { /* Storage unavailable: fall back to the local-time greeting. */ }
  }, [account, welcome])
  const name = profile?.first_name?.trim() || user?.first_name?.trim() || ''
  const kind = welcome ? 'welcome' : greetingPeriod(new Date().getHours())
  return (
    <section className="main-hero main-hero--home"><div className="main-hero-inner home-personal-header">
      <div><h1>{t(`homeGreeting_${kind}${name ? 'Named' : ''}`, { name })}</h1>
        <p>{t(welcome ? 'homeGreeting_firstSubtitle' : 'homeGreeting_subtitle')}</p></div>
      <Button asChild><Link to="/explorar">{t('exploreProjects')}<ArrowRight aria-hidden /></Link></Button>
    </div></section>
  )
}
export function HomeHero() {
  const user = useAuthStore(s => s.user)
  return user ? <Greeting key={user.pk} account={user.pk} /> : null
}
