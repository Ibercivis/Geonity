import * as React from 'react'
import { useTranslation } from 'react-i18next'

import { Alert, AlertDescription } from '@/components/ui/alert'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import {
  finishIbercivisAccountSignIn,
  type IbercivisAccountLinkOffer,
} from '@/features/auth/ibercivis-account'
import { acceptIbercivisLink, IbercivisAccountRefusal, loginWithIbercivisCode } from '@/lib/api/auth'

function keepSession({ authKey, userEmail, userLabel }: { authKey: string | null; userEmail: string; userLabel: string }) {
  if (!authKey) throw new Error('No session token')
  window.localStorage.setItem('geonity.authKey', authKey)
  if (userEmail) window.localStorage.setItem('geonity.userEmail', userEmail)
  else window.localStorage.removeItem('geonity.userEmail')
  window.localStorage.setItem('geonity.userLabel', userLabel)
  window.location.replace('/')
}

/**
 * The page where the Ibercivis sign-in service sends the person back.
 *
 * If a Geonity account already uses the address, the API offers to link it. This page then
 * asks before it signs anybody in. The text of that question is the API's, because the API
 * records which text was accepted.
 */
export function IbercivisAccountCallbackPage() {
  const { t } = useTranslation()
  const [failure, setFailure] = React.useState<string | null>(null)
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
        else keepSession(answer)
      } catch (err) {
        setFailure(err instanceof IbercivisAccountRefusal ? err.message : t('ibercivisAccount.failed'))
      }
    })()
  }, [t])

  const accept = async () => {
    if (!offer) return
    setLinking(true)
    try {
      keepSession(await acceptIbercivisLink(offer))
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
              <p>{offer.wording.terms}</p>
              <p className="text-xs text-muted-foreground">{offer.wording.decline_note}</p>
              <div className="flex flex-col gap-2">
                <Button type="button" disabled={linking} onClick={() => void accept()}>
                  {offer.wording.accept}
                </Button>
                <Button type="button" variant="ghost" disabled={linking} onClick={() => window.location.replace('/')}>
                  {offer.wording.decline}
                </Button>
              </div>
            </>
          ) : failure ? (
            <>
              <Alert variant="destructive">
                <AlertDescription>{failure}</AlertDescription>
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
