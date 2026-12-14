import { useTranslation } from 'react-i18next'
import type { OrgType } from '@/api/organizations'

export function OrgTypePicker({ types, selected, onToggle }: { types: OrgType[]; selected: number[]; onToggle: (id: number) => void }) {
  const { t } = useTranslation()
  return <fieldset className="space-y-2">
    <legend className="text-sm font-medium">{t('type')}</legend>
    <p className="text-xs text-muted-foreground">{t('orgTypesHelp')}</p>
    <div className="org-type-picker flex flex-wrap gap-2">
      {types.map(type => <button key={type.id} type="button" aria-pressed={selected.includes(type.id)} onClick={() => onToggle(type.id)}>{type.type}</button>)}
    </div>
  </fieldset>
}
