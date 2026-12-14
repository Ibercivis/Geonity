import type { FieldForm, Observation, ObservationDataEntry } from '@/types'
import { normalizeChoices } from '@/components/observation-form/normalize-choices'
import { resolveLocalized } from '@/lib/utils'

/** Presentation only: render returned answers, never synthesize answers from the schema. */
export function observationEntries(data: Observation['data'] | undefined, form?: FieldForm) {
  const raw: ObservationDataEntry[] = Array.isArray(data) ? data : Object.entries(data ?? {}).map(([key, value]) => ({ key, value }))
  const answers = raw.filter(entry => !/^\d+_(is_other|other_text)$/.test(entry.key))
  const keys = new Set(answers.map(entry => entry.key))
  // Retain orphaned historical companion values instead of silently dropping them.
  for (const entry of raw) {
    const match = entry.key.match(/^(\d+)_(is_other|other_text)$/)
    if (match && !keys.has(match[1])) answers.push(entry)
  }
  return answers.map(entry => {
    const companion = entry.key.match(/^(\d+)_other_text$/)
    const flag = raw.find(item => item.key === `${entry.key}_is_other`)?.value
    const other = raw.find(item => item.key === `${entry.key}_other_text`)?.value
    const isOther = flag === true || flag === 1 || flag === '1' || (typeof flag === 'string' && flag.toLowerCase() === 'true')
    return {
      ...entry,
      value: isOther && other !== undefined && other !== null && other !== '' ? other : entry.value,
      isOther: isOther || !!companion,
      question: form?.questions.find(question => String(question.id) === (companion?.[1] ?? entry.key)),
    }
  }).sort((a, b) => (a.question?.order ?? Infinity) - (b.question?.order ?? Infinity))
}

export const isUnanswered = (value: unknown) => value === undefined || value === null || value === '' || (Array.isArray(value) && value.length === 0)

export function readableValue(value: unknown): string {
  if (value === null || value === undefined) return ''
  if (typeof value === 'object') return JSON.stringify(value, null, 2)
  return String(value)
}

export function choiceLabel(value: unknown, choices: unknown[], lang: string) {
  const raw = readableValue(value)
  const choice = normalizeChoices(choices).find(choice => choice.value === raw)
  return choice ? resolveLocalized(choice.label as never, lang) : raw
}

export function multipleValues(value: unknown, choices: unknown[]): unknown[] {
  if (Array.isArray(value)) return value
  // Comma decoding is restricted to a confirmed MCHOICE field. A known literal
  // option containing commas remains one option. Other strings are never split.
  if (typeof value === 'string' && !normalizeChoices(choices).some(choice => choice.value === value)) return value.split(',').map(item => item.trim())
  return [value]
}

/** Preserve every stored digit, trailing zero and exponent; never round/convert units. */
export function numericValue(value: unknown, locale: string): string {
  const raw = Object.is(value, -0) ? '-0' : readableValue(value)
  if (!/^[+-]?\d+(\.\d+)?([eE][+-]?\d+)?$/.test(raw)) return raw
  const decimal = new Intl.NumberFormat(locale).formatToParts(1.1).find(part => part.type === 'decimal')?.value ?? '.'
  return raw.replace('.', decimal)
}

export function fieldDate(value: unknown, locale: string): string {
  if (typeof value !== 'string') return readableValue(value)
  if (/^\d{4}-\d{2}-\d{2}$/.test(value)) {
    const date = new Date(`${value}T00:00:00Z`)
    return Number.isNaN(date.getTime()) || date.toISOString().slice(0, 10) !== value ? value : date.toLocaleDateString(locale, { timeZone: 'UTC' })
  }
  // Preserve time/offset/precision for historical non-date-only values.
  return value
}

export function coordinateText(geoposition?: string): string | null {
  // Same authorized WKT source and latitude,longitude display order as before.
  // Keep original decimal strings for copying, without toFixed precision loss.
  const match = geoposition?.match(/POINT\s*\(\s*([^\s]+)\s+([^\s)]+)\s*\)/)
  if (!match || !Number.isFinite(Number(match[1])) || !Number.isFinite(Number(match[2]))) return null
  return `${match[2]}, ${match[1]}`
}

/** Display only. Clipboard/export still use the original authorized precision. */
export function displayedCoordinateText(geoposition?: string): string | null {
  const full = coordinateText(geoposition)
  return full ? full.split(', ').map(value => String(Number(Number(value).toFixed(5)))).join(', ') : null
}
