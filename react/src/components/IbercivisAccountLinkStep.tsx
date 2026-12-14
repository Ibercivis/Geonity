import { Trans, useTranslation } from 'react-i18next'
import { Button } from '@/components/ui/button'

interface Props {
  email: string
  busy?: boolean
  onAccept: () => void
  onDecline: () => void
}

/**
 * Asks somebody arriving with an Ibercivis account whether to link it to the
 * Geonity account that already holds their address. Nothing is linked unless
 * they accept; declining leaves that account as it was.
 *
 * The links open in a new tab: the offer lives only on the page showing this, and
 * leaving it would lose the offer.
 *
 * Changing the text means changing `IBERCIVIS_ACCOUNT_LINK_WORDING` in
 * `lib/ibercivis-account.ts` too.
 */
export function IbercivisAccountLinkStep({ email, busy, onAccept, onDecline }: Props) {
  const { t } = useTranslation()
  const link = (href: string) => (
    <a href={href} target="_blank" rel="noopener noreferrer" className="text-primary hover:underline" />
  )

  return (
    <div className="space-y-4 text-left [overflow-wrap:anywhere]">
      <h2 className="text-base font-semibold">{t('ibercivisAccount.linkTitle')}</h2>
      <p>{t('ibercivisAccount.linkBody', { email })}</p>
      <p>
        <Trans
          i18nKey="ibercivisAccount.linkTerms"
          components={{ terms: link('/terms-of-use'), privacy: link('/privacy-policy') }}
        />
      </p>
      <p className="text-xs text-muted-foreground">{t('ibercivisAccount.linkDeclineNote')}</p>
      <div className="flex flex-col gap-2">
        <Button type="button" disabled={busy} onClick={onAccept}>
          {t('ibercivisAccount.linkAccept')}
        </Button>
        <Button type="button" variant="ghost" disabled={busy} onClick={onDecline}>
          {t('ibercivisAccount.linkDecline')}
        </Button>
      </div>
    </div>
  )
}
