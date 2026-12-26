import { useEffect, useRef, useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { useTranslation } from 'react-i18next'
import axios from 'axios'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { authApi } from '@/api/auth'
import {
  finishIbercivisAccountSignIn,
  NoPendingSignIn,
  type IbercivisAccountLinkOffer,
} from '@/lib/ibercivis-account'
import { IbercivisAccountLinkStep } from '@/components/IbercivisAccountLinkStep'
import { useCompleteSignIn } from '@/hooks/use-complete-sign-in'
import logoSrc from '@/assets/logo.webp'

/**
 * The API refuses an address another account here already uses with a message under `email`, which
 * says what to do next: only the API knows whether a password still opens that account. Null for
 * any other failure.
 */
function addressInUseMessage(error: unknown): string | null {
  if (!axios.isAxiosError(error) || error.response?.status !== 400) return null
  const [message] = error.response.data?.email ?? []
  return typeof message === 'string' ? message : null
}

/**
 * Where the Ibercivis sign-in service sends the person back to.
 *
 * When the API answers with an offer to link an existing account, the page asks
 * before signing anybody in.
 */
export function IbercivisAccountCallbackPage() {
  const { t } = useTranslation()
  const navigate = useNavigate()
  const { completeSignIn, consentGate } = useCompleteSignIn()
  const [failure, setFailure] = useState<string | null>(null)
  // Not an error: the person usually finished in another tab.
  const [nothingToFinish, setNothingToFinish] = useState(false)
  const [offer, setOffer] = useState<IbercivisAccountLinkOffer | null>(null)
  const [linking, setLinking] = useState(false)
  // The code and its verifier are good once, and StrictMode runs effects twice.
  const started = useRef(false)

  useEffect(() => {
    if (started.current) return
    started.current = true
    ;(async () => {
      try {
        const code = await finishIbercivisAccountSignIn(new URL(window.location.href))
        const answer = await authApi.loginWithIbercivis(code)
        if ('offer' in answer) setOffer(answer.offer)
        else await completeSignIn(answer.key)
      } catch (error) {
        if (error instanceof NoPendingSignIn) setNothingToFinish(true)
        else setFailure(addressInUseMessage(error) ?? t('ibercivisAccount.failed'))
      }
    })()
  }, [completeSignIn, t])

  const accept = async () => {
    if (!offer) return
    setLinking(true)
    let linked = false
    try {
      const { key } = await authApi.acceptIbercivisLink(offer)
      linked = true
      await completeSignIn(key)
    } catch {
      setOffer(null)
      setFailure(t(linked ? 'ibercivisAccount.failed' : 'ibercivisAccount.linkFailed'))
    } finally {
      setLinking(false)
    }
  }

  return (
    <div className="min-h-screen flex items-center justify-center p-8 bg-background">
      {consentGate}
      <Card className="w-full max-w-sm">
        <CardHeader className="text-center">
          <img src={logoSrc} alt="Geonity" className="h-16 w-16 rounded-xl mx-auto mb-2" />
          <CardTitle className="text-xl">Geonity</CardTitle>
        </CardHeader>
        <CardContent className="space-y-4 text-center text-sm">
          {offer ? (
            <IbercivisAccountLinkStep
              wording={offer.wording}
              busy={linking}
              onAccept={accept}
              onDecline={() => navigate('/login', { replace: true })}
            />
          ) : failure || nothingToFinish ? (
            <>
              <p role="alert" className={failure ? 'text-destructive' : undefined}>
                {failure ?? t('ibercivisAccount.noPendingSignIn')}
              </p>
              <Link to="/login" replace className="text-primary hover:underline">
                {t('ibercivisAccount.backToLogin')}
              </Link>
            </>
          ) : (
            <p className="text-muted-foreground">{t('ibercivisAccount.signingIn')}</p>
          )}
        </CardContent>
      </Card>
    </div>
  )
}
