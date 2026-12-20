import { useTranslation } from 'react-i18next'
import { Button } from '@/components/ui/button'

/** What a sign-in page shows when the API did not say which ways in are open. */
export function SignInOptionsUnreachable({ onAskAgain }: { onAskAgain: () => void }) {
  const { t } = useTranslation()
  return (
    <div className="space-y-3 text-center">
      <p className="text-sm text-muted-foreground">{t('signInOptions.unreachable')}</p>
      <Button variant="outline" className="w-full" onClick={onAskAgain}>
        {t('signInOptions.tryAgain')}
      </Button>
    </div>
  )
}

/** The same, as the whole page, for a page that has nothing else to show without the answer. */
export function SignInOptionsUnreachablePage({ onAskAgain }: { onAskAgain: () => void }) {
  return (
    <div className="min-h-screen flex items-center justify-center p-8 bg-background">
      <div className="w-full max-w-sm">
        <SignInOptionsUnreachable onAskAgain={onAskAgain} />
      </div>
    </div>
  )
}
