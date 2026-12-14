import { useId } from 'react'
import { useTranslation } from 'react-i18next'
import { SunIcon } from '@phosphor-icons/react/dist/csr/Sun'
import { MoonIcon } from '@phosphor-icons/react/dist/csr/Moon'
import { MonitorIcon } from '@phosphor-icons/react/dist/csr/Monitor'
import { DropdownMenuLabel, DropdownMenuRadioGroup, DropdownMenuRadioItem } from '@/components/ui/dropdown-menu'
import { useAppearance, type Appearance } from '@/hooks/use-appearance'

const options = [['light', SunIcon], ['dark', MoonIcon], ['system', MonitorIcon]] as const

export function AppearanceMenu() {
  const { t } = useTranslation()
  const id = useId()
  const { preference, setPreference } = useAppearance()
  return <>
    <DropdownMenuLabel id={id}>{t('appearance')}</DropdownMenuLabel>
    <DropdownMenuRadioGroup aria-labelledby={id} value={preference}
      onValueChange={value => setPreference(value as Appearance)}
      className="grid grid-cols-3 gap-1 px-1 pb-1"
      onKeyDown={event => {
        if (!['ArrowLeft', 'ArrowRight'].includes(event.key)) return
        const items = [...event.currentTarget.querySelectorAll<HTMLElement>('[role="menuitemradio"]')]
        const index = items.indexOf(document.activeElement as HTMLElement)
        if (index < 0) return
        event.preventDefault()
        event.stopPropagation()
        items[(index + (event.key === 'ArrowRight' ? 1 : -1) + items.length) % items.length].focus()
      }}>
      {options.map(([value, Icon]) => <DropdownMenuRadioItem key={value} value={value}
        onSelect={event => event.preventDefault()}
        className="min-h-16 min-w-0 flex-col gap-1 rounded-md border border-transparent px-2 py-3 text-sm transition-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-inset data-[state=checked]:border-primary data-[state=checked]:bg-accent data-[state=checked]:text-accent-foreground [&>span]:left-1 [&>span]:top-1 [&>span]:h-3 [&>span]:w-3">
        <Icon className="h-5 w-5" aria-hidden />
        {t(`appearance_${value}`)}
      </DropdownMenuRadioItem>)}
    </DropdownMenuRadioGroup>
  </>
}
