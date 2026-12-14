export interface Check {
  id: string
  tab: string
  label: string
  complete: boolean
  fieldId?: string
}

export function plainText(value: string): string {
  return value
    .replace(/<[^>]*>/g, '')
    .replace(/&nbsp;|&#160;/g, ' ')
    .trim()
}

export function hasContent(value: Record<string, string>): boolean {
  return Object.values(value).some((text) => typeof text === 'string' && !!plainText(text))
}

export function parseLocalized(value: unknown): Record<string, string> {
  if (typeof value === 'string') {
    try {
      const parsed: unknown = JSON.parse(value)
      if (parsed && typeof parsed === 'object' && !Array.isArray(parsed))
        return parseLocalized(parsed)
    } catch {
      /* Plain text is an existing supported representation. */
    }
    return value ? { default: value } : {}
  }
  if (!value || typeof value !== 'object' || Array.isArray(value)) return {}
  return Object.fromEntries(
    Object.entries(value).filter(
      (entry): entry is [string, string] => typeof entry[1] === 'string',
    ),
  )
}

interface EditableProject {
  name: string
  description: Record<string, string>
  cover: unknown
  coverPreview: string | null
  topicIds: number[]
  fields: {
    id: string
    question_text: Record<string, string>
    type: string
    choices: { value: string; label: Record<string, string> }[]
  }[]
  isPrivate: boolean
  rawPassword: string
  anonymousContribution: boolean
  isGlobal: boolean
  countries: string[]
}

/** Publication checks are independent of draft saving and observation counts. */
export function publicationChecks(form: EditableProject, existingPrivate = false): Check[] {
  const checks: Check[] = [
    {
      id: 'project-name',
      tab: 'info',
      label: 'Nombre del proyecto (1–200 caracteres)',
      complete: !!form.name.trim() && form.name.length <= 200,
    },
    {
      id: 'project-description',
      tab: 'info',
      label: 'Descripción del proyecto',
      complete: hasContent(form.description),
    },
    {
      id: 'project-cover',
      tab: 'info',
      label: 'Imagen de portada',
      complete: !!(form.cover || form.coverPreview),
    },
    {
      id: 'project-topics',
      tab: 'info',
      label: 'Al menos una temática',
      complete: form.topicIds.length > 0,
    },
    {
      id: 'project-questions',
      tab: 'fields',
      label: 'Al menos una pregunta',
      complete: form.fields.length > 0,
    },
  ]
  form.fields.forEach((field, index) => {
    if (!hasContent(field.question_text))
      checks.push({
        id: 'field-question',
        fieldId: field.id,
        tab: 'fields',
        label: `Completa el texto de la pregunta ${index + 1}`,
        complete: false,
      })
    if (['CHOICE', 'MCHOICE'].includes(field.type)) {
      const valid =
        field.choices.length > 0 &&
        field.choices.every((c) => c.value.trim() && hasContent(c.label)) &&
        new Set(field.choices.map((c) => c.value)).size === field.choices.length
      if (!valid)
        checks.push({
          id: 'field-choices',
          fieldId: field.id,
          tab: 'fields',
          label: `Define opciones válidas y distintas en la pregunta ${index + 1}`,
          complete: false,
        })
    }
  })
  checks.push({
    id: 'project-access',
    tab: 'settings',
    label: 'Configuración de acceso coherente',
    complete:
      (!form.isPrivate || !!form.rawPassword.trim() || existingPrivate) &&
      !(form.isPrivate && form.anonymousContribution) &&
      (form.isGlobal || form.countries.length > 0),
  })
  return checks
}

/** Surface server field errors, rather than claiming a failed save succeeded. */
export function apiErrorText(error: unknown): string {
  const data = (error as { response?: { data?: unknown } })?.response?.data
  const collect = (value: unknown): string[] => {
    if (typeof value === 'string') return [value]
    if (Array.isArray(value)) return value.flatMap(collect)
    if (value && typeof value === 'object') return Object.values(value).flatMap(collect)
    return []
  }
  return (
    collect(data).join(' · ') ||
    'No se ha podido guardar. Revisa la conexión y vuelve a intentarlo.'
  )
}
