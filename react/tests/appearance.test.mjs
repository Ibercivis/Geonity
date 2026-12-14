import { readFileSync } from 'node:fs'
import { runInNewContext } from 'node:vm'
import { performance } from 'node:perf_hooks'
import test from 'node:test'
import assert from 'node:assert/strict'

const source = readFileSync(new URL('../src/lib/appearance-init.js', import.meta.url), 'utf8')
function setup(saved, dark = false, unavailable = false) {
  const values = new Map(saved === undefined ? [] : [['geonity.appearance', saved]])
  const events = [], root = { style: {}, classList: { toggle: (name, enabled) => { root.dark = enabled } } }
  const media = { matches: dark, addEventListener: (_, callback) => events.push(callback) }
  const env = { window: { matchMedia: () => media }, document: { documentElement: root },
    localStorage: { getItem: key => { if (unavailable) throw Error('denied'); return values.get(key) },
      setItem: (key, value) => { if (unavailable) throw Error('denied'); values.set(key, value) } } }
  const start = performance.now(); runInNewContext(source, env); const elapsed = performance.now() - start
  return { env, root, events, media, elapsed, values, store: env.window.geonityAppearance,
    system: value => { media.matches = value; events.forEach(callback => callback()) } }
}
test('no saved preference and invalid values follow the system before React', () => {
  for (const saved of [undefined, '', 'invalid', 'DARK']) for (const dark of [false, true]) {
    const t = setup(saved, dark)
    assert.equal(t.store.getSnapshot().preference, 'system'); assert.equal(t.root.dark, dark)
    assert.equal(t.root.style.colorScheme, dark ? 'dark' : 'light')
  }
})
test('valid saved choices survive initialization and manual choices ignore system changes', () => {
  for (const value of ['light', 'dark', 'system']) {
    const t = setup(value, true); assert.equal(t.store.getSnapshot().preference, value)
    t.store.setPreference('light'); t.system(true); assert.equal(t.root.dark, false)
    t.store.setPreference('dark'); t.system(false); assert.equal(t.root.dark, true)
    assert.equal(t.values.get('geonity.appearance'), 'dark')
    const reloaded = setup(t.values.get('geonity.appearance'), false); assert.equal(reloaded.root.dark, true)
  }
})
test('system remains a distinct preference and follows live changes', () => {
  const t = setup('system'); const snapshots = []
  const unsubscribe = t.store.subscribe(() => snapshots.push(t.store.getSnapshot().resolved))
  t.system(true); t.system(true); t.system(false)
  assert.deepEqual(snapshots, ['dark', 'light']); assert.equal(t.store.getSnapshot().preference, 'system')
  unsubscribe(); t.system(true); assert.equal(snapshots.length, 2)
})
test('unavailable storage still supports selection; invalid updates are ignored', () => {
  const t = setup(undefined, false, true)
  t.store.setPreference('dark'); assert.equal(t.root.dark, true)
  const snapshot = t.store.getSnapshot(); t.store.setPreference('unexpected')
  assert.equal(t.store.getSnapshot(), snapshot)
})
test('repeated initialization and subscription cycles do not duplicate the media listener', () => {
  const t = setup(); const store = t.store
  runInNewContext(source, t.env); assert.equal(t.events.length, 1); assert.equal(t.env.window.geonityAppearance, store)
  for (let i = 0; i < 10; i++) t.store.subscribe(() => {})()
  assert.equal(t.events.length, 1)
})
