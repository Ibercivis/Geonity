import { useTranslation } from 'react-i18next'
import { Button } from '@/components/ui/button'
import type { IbercivisAccountLinkWording } from '@/lib/ibercivis-account'

interface Props {
  wording: IbercivisAccountLinkWording
  busy?: boolean
  onAccept: () => void
  onDecline: () => void
}

/**
 * Asks somebody arriving with an Ibercivis account whether to link it to the
 * Geonity account that already holds their address. Nothing is linked unless
 * they accept; declining leaves that account as it was.
 *
 * The text is the API's, in the language the request named, because the API
 * records which text was accepted. Only the links to the two documents are this
 * app's. They open in a new tab: the offer lives only on the page showing this,
 * and leaving it would lose the offer.
 */
export function IbercivisAccountLinkStep({ wording, busy, onAccept, onDecline }: Props) {
  const { t } = useTranslation()
  const link = (href: string, label: string) => (
    <a href={href} target="_blank" rel="noopener noreferrer" className="text-primary hover:underline">
      {label}
    </a>
  )

  return (
    <div className="space-y-4 text-left [overflow-wrap:anywhere]">
      <h2 className="text-base font-semibold">{wording.title}</h2>
      <p>{wording.body}</p>
      <div className="space-y-1">
        <p>{wording.terms}</p>
        <p className="flex flex-wrap gap-x-3">
          {link('/terms-of-use', t('tou.title'))}
          {link('/privacy-policy', t('pp.title'))}
        </p>
      </div>
      <p className="text-xs text-muted-foreground">{wording.decline_note}</p>
      <div className="flex flex-col gap-2">
        <Button type="button" disabled={busy} onClick={onAccept}>
          {wording.accept}
        </Button>
        <Button type="button" variant="ghost" disabled={busy} onClick={onDecline}>
          {wording.decline}
        </Button>
      </div>
    </div>
  )
}
