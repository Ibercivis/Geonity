import * as React from 'react'
import { useTranslation } from 'react-i18next'

import { Alert, AlertDescription } from '@/components/ui/alert'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { finishIbercivisAccountSignIn, NoPendingSignIn } from '@/features/auth/ibercivis-account'
import {
  acceptIbercivisLink,
  IbercivisAccountRefusal,
  loginWithIbercivisCode,
  type IbercivisAccountLinkOffer,
} from '@/lib/api/auth'

/**
 * The web app serves the two documents the link step names. The panel has no copy of them.
 * The links open in a new tab, because the offer exists only on this page.
 */
const WEB_APP_URL = ((import.meta.env.VITE_WEB_APP_URL as string | undefined) ?? '').trim() || 'https://geonity.ibercivis.es'

function DocumentLink({ path, label }: { path: string; label: string }) {
  return (
    <a href={new URL(path, WEB_APP_URL).href} target="_blank" rel="noopener noreferrer" className="text-primary hover:underline">
      {label}
    </a>
  )
}

function keepSessionAndOpenPanel({ authKey, userEmail, userLabel }: { authKey: string | null; userEmail: string; userLabel: string }) {
  if (!authKey) throw new Error('No session token')
  window.localStorage.setItem('geonity.authKey', authKey)
  if (userEmail) window.localStorage.setItem('geonity.userEmail', userEmail)
  else window.localStorage.removeItem('geonity.userEmail')
  window.localStorage.setItem('geonity.userLabel', userLabel)
  window.location.replace('/')
}

/**
 * The page that the Ibercivis sign-in service returns to.
 *
 * When the API answers with an offer to link accounts, this page asks before it signs anybody
 * in. The text of that question is the API's, because the API records which text was accepted.
 */
export function IbercivisAccountCallbackPage() {
  const { t } = useTranslation()
  const [failure, setFailure] = React.useState<string | null>(null)
  // Not an error: the person usually finished in another tab.
  const [nothingToFinish, setNothingToFinish] = React.useState(false)
  const [offer, setOffer] = React.useState<IbercivisAccountLinkOffer | null>(null)
  const [linking, setLinking] = React.useState(false)
  // The code and its verifier work once, and StrictMode runs effects twice.
  const started = React.useRef(false)

  React.useEffect(() => {
    if (started.current) return
    started.current = true
    void (async () => {
      try {
        const code = await finishIbercivisAccountSignIn(new URL(window.location.href))
        const answer = await loginWithIbercivisCode(code)
        if ('offer' in answer) setOffer(answer.offer)
        else keepSessionAndOpenPanel(answer)
      } catch (err) {
        if (err instanceof NoPendingSignIn) setNothingToFinish(true)
        else setFailure(err instanceof IbercivisAccountRefusal ? err.message : t('ibercivisAccount.failed'))
      }
    })()
  }, [t])

  const accept = async () => {
    if (!offer) return
    setLinking(true)
    try {
      keepSessionAndOpenPanel(await acceptIbercivisLink(offer))
    } catch {
      setOffer(null)
      setFailure(t('ibercivisAccount.linkFailed'))
    } finally {
      setLinking(false)
    }
  }

  return (
    <div className="flex min-h-screen items-center justify-center bg-background p-8">
      <Card className="w-full max-w-sm">
        <CardHeader className="text-center">
          <CardTitle>{offer ? offer.wording.title : t('ibercivisAccount.title')}</CardTitle>
          {offer ? null : <CardDescription>{t('login.cardDescription')}</CardDescription>}
        </CardHeader>
        <CardContent className="space-y-4 text-sm [overflow-wrap:anywhere]">
          {offer ? (
            <>
              <p>{offer.wording.body}</p>
              <div className="space-y-1">
                <p>{offer.wording.terms}</p>
                <p className="flex flex-wrap gap-x-3">
                  <DocumentLink path="/terms-of-use" label={t('ibercivisAccount.termsOfUse')} />
                  <DocumentLink path="/privacy-policy" label={t('ibercivisAccount.privacyPolicy')} />
                </p>
              </div>
              <p className="text-xs text-muted-foreground">{offer.wording.decline_note}</p>
              <div className="flex flex-col gap-2">
                <Button type="button" disabled={linking} onClick={() => void accept()}>
                  {offer.wording.accept}
                </Button>
                {/* Declining tells the API nothing. The offer expires after a few minutes. */}
                <Button type="button" variant="ghost" disabled={linking} onClick={() => window.location.replace('/')}>
                  {offer.wording.decline}
                </Button>
              </div>
            </>
          ) : failure || nothingToFinish ? (
            <>
              <Alert variant={failure ? 'destructive' : 'default'}>
                <AlertDescription>{failure ?? t('ibercivisAccount.noPendingSignIn')}</AlertDescription>
              </Alert>
              <Button type="button" variant="outline" className="w-full" onClick={() => window.location.replace('/')}>
                {t('ibercivisAccount.backToLogin')}
              </Button>
            </>
          ) : (
            <p className="text-center text-muted-foreground">{t('ibercivisAccount.signingIn')}</p>
          )}
        </CardContent>
      </Card>
    </div>
  )
}
