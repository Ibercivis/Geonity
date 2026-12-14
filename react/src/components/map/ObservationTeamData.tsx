import { useTranslation } from 'react-i18next'
import { ProjectTeamData } from '@/components/main/icons'
import type { AdminValue } from '@/types'
import { ObservationValue, ObservationValueRow } from './ObservationValues'
import { isUnanswered, readableValue } from './observationPresentation'

/** Only the already-authorized payload; numeric primitives are not inferred from text. */
export function ObservationTeamData({ values }: { values: AdminValue[] }) {
  const { t } = useTranslation()
  if (!values.some(item => !isUnanswered(item.value))) return null
  return <section aria-labelledby="observation-team-title" className="observation-section observation-team">
    <h3 id="observation-team-title"><ProjectTeamData aria-hidden size={20} />{t('observationTeamData')}</h3>
    <dl className="observation-team-grid">
      {values.map((item, index) => typeof item.value === 'number' && Number.isFinite(item.value)
        ? <div key={`${item.key}:${index}`} className="observation-team-number" data-wide={readableValue(item.value).length > 11 || undefined}>
            <dt>{item.label}</dt><dd><ObservationValue value={item.value} /></dd>
          </div>
        : <ObservationValueRow key={`${item.key}:${index}`} label={item.label} value={item.value} />)}
    </dl>
  </section>
}
