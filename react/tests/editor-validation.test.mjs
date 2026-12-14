import test from 'node:test'
import assert from 'node:assert/strict'
import {
  publicationChecks,
  hasContent,
  apiErrorText,
  parseLocalized,
} from '../src/components/project-editor/validation.ts'

const project = () => ({
  name: 'Un proyecto',
  description: { default: 'Una descripción' },
  cover: null,
  coverPreview: '/cover.jpg',
  topicIds: [1],
  fields: [{ id: 'q1', type: 'STR', question_text: { default: 'Una pregunta' }, choices: [] }],
  isPrivate: false,
  rawPassword: '',
  anonymousContribution: false,
  isGlobal: true,
  countries: [],
})
test('Publication needs no observations or extra translations', () =>
  assert.ok(publicationChecks(project()).every((c) => c.complete)))
test('No cover or topics yield actionable checks', () => {
  const p = project()
  p.coverPreview = null
  p.topicIds = []
  const failed = publicationChecks(p).filter((c) => !c.complete)
  assert.deepEqual(
    failed.map((c) => c.id),
    ['project-cover', 'project-topics'],
  )
  assert.ok(failed.every((c) => c.tab === 'info'))
})
test('Empty rich text is not a valid description or question', () => {
  const p = project()
  p.description = { default: '<p>&nbsp;</p>' }
  p.fields[0].question_text = { default: '<p></p>' }
  assert.equal(publicationChecks(p).filter((c) => !c.complete).length, 2)
})
test('Question errors point to their actual local ID', () => {
  const p = project()
  p.fields[0].question_text = {}
  const error = publicationChecks(p).find((c) => c.fieldId)
  assert.equal(error.fieldId, 'q1')
  assert.equal(error.tab, 'fields')
})
test('Choice values must be present, unique and have labels', () => {
  const p = project()
  p.fields[0].type = 'CHOICE'
  p.fields[0].choices = [
    { value: 'one', label: { default: 'Uno' } },
    { value: 'one', label: { default: 'Dos' } },
  ]
  assert.ok(publicationChecks(p).some((c) => c.id === 'field-choices' && !c.complete))
  p.fields[0].choices[1].value = 'two'
  assert.ok(publicationChecks(p).every((c) => c.complete))
})
test('An existing private password may be kept; a new private project needs one', () => {
  const p = project()
  p.isPrivate = true
  assert.equal(publicationChecks(p).at(-1).complete, false)
  assert.equal(publicationChecks(p, true).at(-1).complete, true)
})
test('Private access and anonymous QR cannot coexist', () => {
  const p = project()
  p.isPrivate = true
  p.rawPassword = 'example'
  p.anonymousContribution = true
  assert.equal(publicationChecks(p).at(-1).complete, false)
})
test('Non-global projects need countries', () => {
  const p = project()
  p.isGlobal = false
  assert.equal(publicationChecks(p).at(-1).complete, false)
  p.countries = ['CO']
  assert.equal(publicationChecks(p).at(-1).complete, true)
})
test('Localized legacy strings and JSON preserve real translations', () => {
  assert.deepEqual(parseLocalized('Texto'), { default: 'Texto' })
  assert.deepEqual(parseLocalized('{"default":"Texto","en":"Text"}'), {
    default: 'Texto',
    en: 'Text',
  })
  assert.deepEqual(parseLocalized({ default: 'Texto', es: 42 }), { default: 'Texto' })
  assert.deepEqual(parseLocalized(null), {})
  assert.deepEqual(parseLocalized([]), {})
})
test('Content does not require English or Spanish if another base language is valid', () =>
  assert.equal(hasContent({ pt: 'Uma descrição' }), true))
test('Server nested validation failures remain visible', () =>
  assert.equal(
    apiErrorText({
      response: {
        data: { field_form: { questions: ['Pregunta inválida'] }, draft: ['No se puede publicar'] },
      },
    }),
    'Pregunta inválida · No se puede publicar',
  ))
test('Name length follows the real server maximum of 200', () => {
  const p = project()
  p.name = 'a'.repeat(201)
  assert.equal(publicationChecks(p)[0].complete, false)
})
