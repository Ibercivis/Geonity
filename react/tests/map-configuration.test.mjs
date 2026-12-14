import { test } from 'node:test'
import assert from 'node:assert/strict'
import { automaticBands, bandLabel, canUseScientificField, createScientificView,
  defaultMapConfiguration, numericValue, observationValue, readMapConfiguration,
  scientificColor, validateMapConfiguration } from '../src/components/map/mapConfiguration.ts'
import { loadMapDraft, saveMapDraft } from '../src/components/map/mapDraftStorage.ts'

const numeric = { id: '11', label: 'Medida', kind: 'numeric', choices: [] }
test('numeric values keep zero/negatives and reject missing, boolean, units and malformed values', () => {
  assert.equal(numericValue('0'), 0)
  assert.equal(numericValue('-0,25'), -.25)
  for (const value of [null, undefined, '', ' ', false, true, '20 mg/L', '1,234.56', Infinity, NaN]) assert.equal(numericValue(value), null)
})
test('interval boundaries use continuous half-open ranges including decimal values', () => {
  const view = createScientificView(numeric, [0, 100])
  assert.deepEqual(view.bands.map(b => b.upper), [25, 50, 75, null])
  assert.equal(scientificColor(view, 24.999), view.bands[0].color)
  assert.equal(scientificColor(view, 25), view.bands[1].color)
  assert.equal(scientificColor(view, 75), view.bands[3].color)
  assert.equal(scientificColor(view, null), view.missingColor)
  assert.equal(bandLabel(view.bands, 1), '25 ≤ valor < 50')
})
test('automatic proposals handle empty, constant, very small and large datasets', () => {
  assert.equal(automaticBands([]).length, 1)
  assert.equal(automaticBands([5, 5, null]).length, 1)
  assert.ok(automaticBands([1e-10, 2e-10]).every(b => b.upper === null || Number.isFinite(b.upper)))
  assert.equal(automaticBands(Array.from({ length: 150000 }, (_, i) => i)).length, 4)
})
test('reject unordered/overlapping/open intermediate bands and invalid persisted versions', () => {
  const cfg = defaultMapConfiguration()
  cfg.science = createScientificView(numeric, [0, 100])
  assert.deepEqual(validateMapConfiguration(cfg), [])
  cfg.science.bands[1].upper = 10
  assert.ok(validateMapConfiguration(cfg).length)
  assert.equal(readMapConfiguration(cfg), null)
  assert.equal(readMapConfiguration({ version: 2 }), null)
  assert.equal(readMapConfiguration({ ...defaultMapConfiguration(), initialView: 'science' }), null)
  assert.equal(readMapConfiguration({ ...defaultMapConfiguration(), basemaps: [] }), null)
})
test('categorical encoding uses stable values, preserves unknown/missing and rejects multiselect', () => {
  const view = createScientificView({ id: '12', label: 'Suelo', kind: 'category', choices: [
    { value: 'a', label: 'Arenoso' }, { value: 'b', label: 'Arcilloso' },
  ] })
  assert.equal(scientificColor(view, 'b'), view.categories[1].color)
  for (const value of ['', 'other', null, ['a']]) assert.equal(scientificColor(view, value), view.missingColor)
})
test('public scientific variables never include admin/private fields or unsupported answer types', () => {
  assert.equal(canUseScientificField({ answer_type: 'NUM' }), true)
  for (const field of [{ answer_type: 'NUM', public: false }, { answer_type: 'CHOICE', is_private: true },
    { answer_type: 'NUM', private: true }, { answer_type: 'IMG' }, { answer_type: 'MCHOICE' }, { answer_type: 'STR' }]) {
    assert.equal(canUseScientificField(field), false)
  }
  assert.equal(observationValue([{ key: '11', value: 0 }], '11'), 0)
  assert.equal(observationValue({ 11: 5, admin_values: [{ key: 'secret', value: 9 }] }, 'secret'), undefined)
})

test('persisted configurations validate colors, labels, known bases and required property types', () => {
  const config = { ...defaultMapConfiguration(), science: createScientificView(numeric, [0, 100]) }
  for (const invalid of [
    { ...config, basemaps: ['__proto__'], initialBasemap: '__proto__' },
    { ...config, science: { ...config.science, fieldId: 11 } },
    { ...config, science: { ...config.science, unit: {} } },
    { ...config, science: { ...config.science, missingColor: 'url(https://example.invalid)' } },
    { ...config, science: { ...config.science, bands: [{ upper: null, color: '#2463EB', label: {} }] } },
  ]) assert.equal(readMapConfiguration(invalid), null)
})

test('draft storage isolates accounts/projects and stores no observation data', () => {
  const records = new Map()
  globalThis.localStorage = { getItem: key => records.get(key) ?? null, setItem: (key, value) => records.set(key, value) }
  const first = defaultMapConfiguration()
  const second = { ...defaultMapConfiguration(), initialBasemap: 'satellite' }
  saveMapDraft(13, 1, first)
  saveMapDraft(13, 2, second)
  assert.equal(loadMapDraft(13, 1).initialBasemap, 'light')
  assert.equal(loadMapDraft(13, 2).initialBasemap, 'satellite')
  assert.equal(loadMapDraft(172, 1), null)
  assert.equal(loadMapDraft(13, undefined), null)
  assert.equal([...records.values()].some(value => /geoposition|auth_token|observations/.test(value)), false)
  delete globalThis.localStorage
})
