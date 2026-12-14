import { test } from 'node:test'
import assert from 'node:assert/strict'
import { registerHooks } from 'node:module'
import { readFileSync, existsSync } from 'node:fs'
registerHooks({
  resolve(specifier, context, next) {
    if (specifier.startsWith('@/')) {
      const base = new URL('../src/' + specifier.slice(2), import.meta.url)
      return next(new URL(base.href + '.ts').href, context)
    }
    if (specifier === './normalize-choices') return next(new URL('../src/components/observation-form/normalize-choices.ts', import.meta.url).href, context)
    return next(specifier, context)
  },
  load(url, context, next) {
    if (url.endsWith('/src/lib/utils.ts')) return { format: 'module-typescript', source: readFileSync(new URL(url), 'utf8').replace('import.meta.env.VITE_MEDIA_URL', "''"), shortCircuit: true }
    return next(url, context)
  },
})
const p = await import('../src/components/map/observationPresentation.ts')
test('orders only returned answers, preserving historical data and never synthesizing hidden/schema fields', () => {
  const form = { questions: [{ id: 1, order: 2 }, { id: 2, order: 1 }, { id: 3, public: false, order: 0 }] }
  const data = [{ key: '1', value: false }, { key: '999', value: { retained: true } }, { key: '2', value: 0 }]
  const original = structuredClone(data), entries = p.observationEntries(data, form)
  assert.deepEqual(entries.map(x => x.key), ['2', '1', '999'])
  assert.deepEqual(data, original)
  assert.equal(entries[0].value, 0); assert.equal(entries[1].value, false)
  assert.equal(p.observationEntries(undefined).length, 0)
})
test('Other companions preserve boolean semantics and orphaned historical answers', () => {
  const entries = p.observationEntries({ 1: 'old', '1_is_other': 'false', '1_other_text': 'ignored', 2: 'other', '2_is_other': 'true', '2_other_text': 'exact, free text', '999_other_text': 'orphan' })
  assert.equal(entries.find(x => x.key === '1').value, 'old')
  assert.equal(entries.find(x => x.key === '2').value, 'exact, free text')
  assert.equal(entries.find(x => x.key === '999_other_text').value, 'orphan')
})
test('absence is distinct from zero and false', () => {
  for (const value of [null, undefined, '', []]) assert.equal(p.isUnanswered(value), true)
  for (const value of [0, false, '0', 'false', {}, ' ']) assert.equal(p.isUnanswered(value), false)
})

test('orphaned Other text resolves its actual parent question without changing stored data', () => {
  const form = { questions: [{ id: 492, order: 1, question_text: { default: 'Actual parent question' }, answer_type: 'CHOICE' }, { id: 500, order: 2 }] }
  const data = [{ key: '492_other_text', value: 'Original free text, unsplit' }, { key: '500', value: '' }]
  const original = structuredClone(data)
  const entries = p.observationEntries(data, form)
  assert.equal(entries[0].question, form.questions[0])
  assert.equal(entries[0].key, '492_other_text')
  assert.equal(entries[0].isOther, true)
  assert.equal(entries[0].value, 'Original free text, unsplit')
  assert.equal(entries[1].value, '')
  assert.deepEqual(data, original)
  const unknown = p.observationEntries(data).find(entry => entry.key === '492_other_text')
  assert.equal(unknown.question, undefined)
  assert.equal(unknown.value, data[0].value)
})
test('choice labels share capture normalization and retain retired values', () => {
  const choices = [{ value: 'a', label: { default: 'Default', es: 'Original label' } }, 'b', { default: 'legacy' }]
  assert.equal(p.choiceLabel('a', choices, 'es'), 'Original label')
  assert.equal(p.choiceLabel('removed', choices, 'es'), 'removed')
  assert.equal(p.choiceLabel('legacy', choices, 'es'), 'legacy')
  assert.deepEqual(p.multipleValues(['a,b', 'c'], []), ['a,b', 'c'])
  assert.deepEqual(p.multipleValues('a,b', ['a,b']), ['a,b'])
  assert.deepEqual(p.multipleValues('a,b', []), ['a', 'b'])
})
test('numeric display keeps sign, precision, trailing zero, exponent, absent unit and original storage', () => {
  assert.equal(p.numericValue('-0.0000001234500', 'es'), '-0,0000001234500')
  assert.equal(p.numericValue('70.40000000000000001', 'en'), '70.40000000000000001')
  assert.equal(p.numericValue('+1.2300e-12', 'es'), '+1,2300e-12')
  assert.equal(p.numericValue(0, 'es'), '0')
  assert.equal(p.numericValue(70.4, 'es'), '70,4')
  assert.equal(p.numericValue(-0, 'es'), '-0')
  assert.equal(p.numericValue('776 µS/cm', 'es'), '776 µS/cm')
})
test('date-only values do not shift date/timezone and invalid/history time precision remains raw', () => {
  assert.equal(p.fieldDate('2026-10-27', 'es'), '27/10/2026')
  assert.equal(p.fieldDate('2026-02-31', 'es'), '2026-02-31')
  assert.equal(p.fieldDate('2026-10-27T12:09:11.123456+02:00', 'es'), '2026-10-27T12:09:11.123456+02:00')
})
test('clipboard uses only authorized WKT coordinates, latitude first and every original decimal digit', () => {
  assert.equal(p.coordinateText('POINT (-1.352780000000001 40.97151000000009)'), '40.97151000000009, -1.352780000000001')
  for (const value of [undefined, '', 'POINT (NaN 40)', 'HEX REDACTED']) assert.equal(p.coordinateText(value), null)
})
test('seven locales contain every new observation key and preserve placeholders', () => {
  const english = JSON.parse(readFileSync(new URL('../src/locales/en.json', import.meta.url)))
  for (const lang of ['es', 'en', 'de', 'fr', 'it', 'nl', 'pt']) {
    const dictionary = JSON.parse(readFileSync(new URL(`../src/locales/${lang}.json`, import.meta.url)))
    assert.ok(dictionary.observationFiles)
    assert.ok(dictionary.observationTeamData)
    for (const key of Object.keys(english).filter(key => key.startsWith('observation') && /Panel|Photo|Coordinates|NoAnswer|Position|Navigation|Title|AdminValues|^observationYes$|^observationNo$/.test(key))) {
      assert.ok(dictionary[key], `${lang}:${key}`)
      assert.deepEqual(dictionary[key].match(/{{\w+}}/g), english[key].match(/{{\w+}}/g))
    }
  }
  assert.ok(existsSync(new URL('../src/components/map/ObservationValues.tsx', import.meta.url)))
})

test('coordinate display rounds to at most five places while clipboard keeps the authorized source', () => {
  const source = 'POINT (-4.62689123456789 41.65564323456789)'
  assert.equal(p.displayedCoordinateText(source), '41.65564, -4.62689')
  assert.equal(p.coordinateText(source), '41.65564323456789, -4.62689123456789')
  assert.equal(p.displayedCoordinateText('POINT (0.000000012345 -0.000000098765)'), '0, 0')
  assert.equal(p.displayedCoordinateText('POINT (-180 90)'), '90, -180')
  for (const value of [undefined, '', 'POINT (NaN 40)', 'HEX REDACTED']) assert.equal(p.displayedCoordinateText(value), null)
})
