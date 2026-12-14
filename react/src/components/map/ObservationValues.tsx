import { useTranslation } from 'react-i18next'
import { Badge } from '@/components/ui/badge'
import { useTranslationLang } from '@/hooks/use-translation-lang'
import { mediaUrl, resolveLocalized } from '@/lib/utils'
import type { ObservationQuestion } from '@/types'
import { choiceLabel, fieldDate, isUnanswered, multipleValues, numericValue, readableValue } from './observationPresentation'

/** A read-only answer renderer; shares choice normalization with the capture form. */
export function ObservationValue({ value, question, isOther = false }: { value: unknown; question?: ObservationQuestion; isOther?: boolean }) {
  const { t, i18n } = useTranslation()
  const lang = useTranslationLang()
  if (isUnanswered(value)) return <span className="text-muted-foreground">{t('observationNoAnswer')}</span>
  // Other free text is never interpreted as an option list/number/date.
  if (isOther) return <span className="whitespace-pre-wrap">{readableValue(value)}</span>
  if (typeof value === 'boolean') return <>{t(value ? 'observationYes' : 'observationNo')}</>
  if (!question && typeof value === 'number') return <span className="tabular-nums">{numericValue(value, i18n.language)}</span>
  const choices = question?.choices ?? []
  switch (question?.answer_type) {
    case 'BOOL':
      if (value === 'true' || value === '1' || value === 1) return <>{t('observationYes')}</>
      if (value === 'false' || value === '0' || value === 0) return <>{t('observationNo')}</>
      break
    case 'NUM': case 'INT': case 'FLOAT':
      return <span className="tabular-nums">{numericValue(value, i18n.language)}</span>
    case 'DATE': return <>{fieldDate(value, i18n.language)}</>
    case 'CHOICE': return <>{choiceLabel(value, choices, lang)}</>
    case 'MCHOICE': return <ul className="observation-choices" aria-label={resolveLocalized(question.question_text, lang)}>{multipleValues(value, choices).map((item, index) => <li key={index}><Badge variant="secondary">{choiceLabel(item, choices, lang)}</Badge></li>)}</ul>
    case 'FILE': {
      const url = typeof value === 'string' ? mediaUrl(value) : ''
      if (url && /^(https?:\/\/|\/)/i.test(url)) return <a className="underline underline-offset-4 focus-visible:outline focus-visible:outline-2 focus-visible:outline-ring" href={url} target="_blank" rel="noopener noreferrer">{readableValue(value)}</a>
      break
    }
  }
  return <span className="whitespace-pre-wrap">{readableValue(value)}</span>
}

export function ObservationValueRow({ label, value, question, isOther }: { label: string; value: unknown; question?: ObservationQuestion; isOther?: boolean }) {
  const { t } = useTranslation()
  const stacked = typeof value === 'object' || (typeof value === 'string' && (value.length > 100 || value.includes('\n')))
  return <div className="observation-value-row" data-stacked={stacked || undefined}>
    <dt>{label}{isOther && <Badge variant="outline" className="ml-2 font-normal normal-case tracking-normal">{t('otherAnswer')}</Badge>}</dt>
    <dd><ObservationValue value={value} question={question} isOther={isOther} /></dd>
  </div>
}
