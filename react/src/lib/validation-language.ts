import { z } from 'zod'
import { de, en, es, fr, it, nl, pt } from 'zod/locales'
import { toSupportedLang, type SupportedLang } from './languages.ts'

const messages: Record<SupportedLang, typeof en> = { de, en, es, fr, it, nl, pt }

/** Use the UI's language for default validation messages; never infer it from location. */
export function configureValidationLanguage(language: string) {
  z.config(messages[toSupportedLang(language)]())
}
