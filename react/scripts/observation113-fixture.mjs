// Synthetic-only detail fixtures. No production writes, private media or accounts.
import { launchReviewBrowser } from './browser-runtime.mjs'
export const origin = process.env.QA_ORIGIN ?? 'http://127.0.0.1:5222'
export async function launch() {
  return launchReviewBrowser()
}
const question = (id, answer_type, label, extra = {}) => ({ id, answer_type, question_text: { default: label }, order: id, choices: [], ...extra })
export const form = { id: 120, questions: [
  question(1, 'STR', 'Sample reference'), question(2, 'STR', 'Field notes'),
  question(3, 'NUM', 'Measurement'), question(4, 'CHOICE', 'Habitat', { choices: [{ value: 'a', label: { default: 'Freshwater' } }] }),
  question(5, 'MCHOICE', 'Sampling methods', { choices: ['Visual', 'Manual'] }),
  question(6, 'IMG', 'Upstream photographs'), question(7, 'IMAGE', 'Downstream photographs'),
  question(8, 'BOOL', 'Confirmed'), question(9, 'INT', 'Count'), question(10, 'FLOAT', 'Difference'),
  question(11, 'DATE', 'Sampling date'), question(12, 'STR', 'Optional answer'),
  question(13, 'STR', 'Unanswered private schema field', { public: false }),
  question(14, 'QR', 'Sample code'), question(15, 'FILE', 'Attachment'),
  question(16, 'AUDIO', 'Recording'), question(17, 'STR', 'Long reference label '.repeat(8)),
] }
export const observations = [3, 2, 1].map((id, index) => ({
  id, geoposition: `POINT (${(index - 1) * .02} 0)`, timestamp: '2026-10-27T11:09:11.123Z', created_at: '2026-10-28T01:00:00Z', field_form: 120,
  is_mine: id !== 3, data: id === 2 ? [
    { key: '12', value: null }, { key: '1', value: 'SYNTHETIC-002' },
    { key: '2', value: 'Synthetic scientific notes.\n'.repeat(12) + '<b>Plain text, never HTML</b>' },
    { key: '3', value: '70.40000000000000001' }, { key: '4', value: 'retired-option' },
    { key: '5', value: ['Visual', 'Manual', 'retired,unsplit'] }, { key: '8', value: false },
    { key: '9', value: 0 }, { key: '10', value: '-0.0000001234500' }, { key: '11', value: '2026-10-27' },
    { key: '14', value: 'a,b,c' }, { key: '15', value: '/synthetic/media/report.txt' },
    { key: '16', value: { legacy: 'Unknown audio payload' } }, { key: '17', value: 'ValueWithNoSpaces'.repeat(30) },
    { key: '999', value: { historical: true, count: 0 } }, { key: '1000_other_text', value: 'Historical companion text' },
  ] : [{ key: '1', value: `SYNTHETIC-00${id}` }],
  images: id === 2 ? [
    { id: 21, question: 6, image: '/synthetic/media/portrait.svg' },
    { id: 22, question: 6, image: '/synthetic/media/landscape.svg' },
    { id: 23, question: 7, image: '/synthetic/media/missing.svg' },
  ] : [],
  admin_values: id === 2 ? [{ key: 'lab', label: 'Laboratory result (original unit in value)', value: '776 µS/cm' }, { key: 'review', label: 'Review note', value: 'Synthetic administrative text' }, { key: 'zero', label: 'Zero value', value: 0 }] : [],
}))
// Preserve WKT decimal strings in clipboard tests, without inventing precision.
observations[1].geoposition = 'POINT (0.000000012345 0.000000098765)'
export async function setup(browser, options = {}) {
  const context = options.context ?? await browser.newContext({ viewport: options.viewport ?? { width: 1366, height: 768 }, locale: options.lang === 'en' ? 'en-GB' : 'es-ES', timezoneId: 'Europe/Madrid', reducedMotion: 'reduce' })
  const calls = [], media = [], errors = [], mapRequests = [], geocoding = []
  await context.addInitScript(({ lang, theme }) => {
    localStorage.setItem('auth_token', 'synthetic-fixture')
    localStorage.setItem('i18nextLng', lang)
    localStorage.setItem('geonity.appearance', theme)
    sessionStorage.setItem('geonity_map_view', JSON.stringify({ longitude: 0, latitude: 0, zoom: 14 }))
    window.__qaClipboard = ''
    Object.defineProperty(navigator, 'clipboard', { configurable: true, value: { writeText: async text => { window.__qaClipboard = text } } })
    window.__qaGlContexts = 0
    window.__qaWorkerTypes = {}
    const post = Worker.prototype.postMessage
    Worker.prototype.postMessage = function (message, ...rest) {
      if (typeof message?.type === 'string') window.__qaWorkerTypes[message.type] = (window.__qaWorkerTypes[message.type] ?? 0) + 1
      return post.call(this, message, ...rest)
    }
    const seen = new WeakSet(), get = HTMLCanvasElement.prototype.getContext
    HTMLCanvasElement.prototype.getContext = function (...args) {
      const result = get.apply(this, args)
      if (result && /webgl/.test(args[0]) && !seen.has(this)) { seen.add(this); window.__qaGlContexts++ }
      return result
    }
  }, { lang: options.lang ?? 'es', theme: options.theme ?? 'light' })
  await context.route('**/*', async route => {
    const request = route.request(), url = new URL(request.url())
    if (url.hostname.endsWith('mapbox.com')) {
      if (url.pathname.includes('/geocoding/')) { geocoding.push(url.pathname); return route.fulfill({ json: { features: [{ place_type: ['place'], text: 'Synthetic locality' }, { place_type: ['country'], text: 'Synthetic country' }] } }) }
      mapRequests.push(url.pathname) // No tokens/query strings recorded.
      if (options.mapboxRequest) return options.mapboxRequest(route, url)
      if (options.offlineStyle && url.pathname.includes('/fonts/')) return route.fulfill({ contentType: 'application/x-protobuf', body: Buffer.alloc(0) })
      if (process.env.QA_OFFLINE_MAP !== '0') return route.fulfill({ json: options.offlineStyle ?? { version: 8, sources: {}, layers: [] } })
      return route.fulfill({ status: 403, body: 'External review requests are disabled' })
    }
    if (url.pathname.includes('/synthetic/media/')) {
      media.push(url.pathname)
      if (url.pathname.endsWith('missing.svg')) return route.fulfill({ status: 404, body: '' })
      if (url.pathname.endsWith('.txt')) return route.fulfill({ body: 'Synthetic attachment' })
      const portrait = url.pathname.includes('portrait')
      return route.fulfill({ contentType: 'image/svg+xml', body: `<svg xmlns="http://www.w3.org/2000/svg" width="${portrait ? 300 : 600}" height="${portrait ? 500 : 300}" viewBox="0 0 600 300"><rect width="600" height="300" fill="#c9dce8"/><path d="M0 220L140 90L280 200L430 70L600 210V300H0Z" fill="#688f7b"/><text x="20" y="40" font-family="sans-serif" font-size="22">Synthetic scientific photograph ${portrait ? 'A' : 'B'}</text></svg>` })
    }
    const api = /^\/(api-proxy|api)\//.test(url.pathname) || (options.bareApi && url.origin === origin && request.resourceType() === 'xhr')
    if (!api) return url.origin === origin ? route.continue() : route.fulfill({ status: 204, body: '' })
    const path = url.pathname.replace(/^\/(api-proxy|api)/, '')
    calls.push({ path, method: request.method() })
    if (!['GET', 'OPTIONS'].includes(request.method())) return route.fulfill({ status: 403, json: { detail: 'Synthetic QA blocks writes' } })
    let body = []
    if (path === '/users/authentication/user/') body = { pk: 701, first_name: 'Synthetic', email: 'qa@example.invalid' }
    if (path === '/users/profile/') body = { first_name: 'Synthetic', language: options.lang ?? 'es' }
    if (path === '/users/me/pending-count/') body = { invitations: 0 }
    if (path === '/project/11/') body = { id: 11, name: 'Synthetic scientific project without Name field', description: 'Synthetic project '.repeat(40), field_form: 120, organizations: [], is_creator: options.role !== 'outsider', is_member: options.role !== 'outsider', is_private: !!options.private, contributions: 3 }
    if (path === '/project/11/' && options.project) body = { ...body, ...options.project }
    if (path === '/field_forms/120/') body = options.form ?? form
    if (path === '/field_form/120/observations/map/') body = options.mapPoints ?? observations.map((o, i) => ({ id: o.id, lon: (i - 1) * .02, lat: 0, is_mine: o.is_mine }))
    if (path === '/field_form/120/observations/mine/') body = options.mineRows ?? observations.filter(o => o.is_mine)
    const match = path.match(/^\/observations\/(\d+)\/$/)
    if (match) {
      await new Promise(resolve => setTimeout(resolve, options.delay ?? 40))
      if (options.detailError) return route.fulfill({ status: 403, json: { detail: 'Synthetic denied detail' } })
      body = structuredClone(observations.find(o => o.id === Number(match[1])))
      if (options.role === 'outsider') { body.admin_values = []; body.data = body.data.filter(e => e.key !== '12'); body.is_mine = false }
      if (options.detail) body = { ...body, ...options.detail }
    }
    return route.fulfill({ json: body })
  })
  const page = await context.newPage()
  page.on('pageerror', error => errors.push(error.message))
  await page.goto(origin + '/projects/11')
  if (!options.skipMapWait && (!options.private || options.role !== 'outsider')) {
    await page.locator('.mapboxgl-canvas').waitFor()
    await page.waitForTimeout(1200)
  }
  if (options.theme === 'dark') await page.evaluate(() => window.geonityAppearance.setPreference('dark'))
  return { page, context, calls, media, errors, mapRequests, geocoding }
}
export async function openObservation(page) {
  const box = await page.locator('.mapboxgl-canvas').boundingBox()
  await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2)
  await page.getByText('SYNTHETIC-002', { exact: true }).waitFor()
}
