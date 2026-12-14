// RouteAccess extraction regression: immutable local build, synthetic requests.
import assert from 'node:assert/strict'
import fs from 'node:fs/promises'
import { launch, fixture } from './phase13-fixture.mjs'

const out = process.env.QA_OUTPUT
await fs.mkdir(out, { recursive: false })
const origin = process.env.QA_ORIGIN
const browser = await launch()
const rows = []
try {
  for (const url of ['/project/11', '/organization/31', '/projects/11', '/projects/11?app=0']) {
    const context = await browser.newContext({ serviceWorkers: 'block' })
    const page = await context.newPage(), apiCalls = [], errors = []
    page.on('pageerror', e => errors.push(e.message))
    await context.route('**/*', route => {
      const u = new URL(route.request().url())
      if (u.origin !== origin) return route.fulfill({ status: 204, body: '' })
      if (/^\/(api|api-proxy)\//.test(u.pathname)) {
        apiCalls.push(u.pathname)
        return route.fulfill({ status: 403, json: { detail: 'Synthetic anonymous check' } })
      }
      return route.continue()
    })
    await page.goto(origin + url)
    await page.waitForURL('**/login')
    await page.locator('input[type=password]').waitFor()
    assert.deepEqual(apiCalls, [])
    assert.deepEqual(errors, [])
    rows.push({ url, login: true, protectedApiCalls: 0 })
    await context.close()
  }
  {
    const context = await browser.newContext({ serviceWorkers: 'block' })
    const page = await context.newPage()
    await context.route('**/*', route => {
      const u = new URL(route.request().url())
      return u.origin === origin && !/^\/(api|api-proxy)\//.test(u.pathname)
        ? route.continue() : route.fulfill({ status: 403, body: '' })
    })
    await page.goto(origin + '/projects/11?app=1&src=synthetic#details')
    await page.getByRole('button', { name: 'Continuar en el navegador' }).click()
    await page.waitForURL('**/login')
    const state = await page.evaluate(() => window.history.state.usr)
    assert.equal(state.promotionReturn, '/projects/11?src=synthetic#details')
    rows.push({ case: 'shared project browser continuation', retainedProjectQueryAndHash: true })
    await context.close()
  }
  for (const [url, destination] of [['/project/11', '/projects/11'], ['/organization/31', '/organizations/31']]) {
    const t = await fixture(browser)
    await t.page.goto(origin + url)
    await t.page.waitForURL(origin + destination)
    await t.page.locator('h1').first().waitFor()
    assert.deepEqual(t.errors, [])
    assert.deepEqual(t.posts, [])
    rows.push({ url, destination, syntheticSignedIn: true, writes: 0 })
    await t.context.close()
  }
} finally {
  await browser.close()
  await fs.writeFile(out + '/checks.json', JSON.stringify({ realBackendWrites: 0, rows }, null, 2))
}
console.log(rows.length + ' route-access checks passed')
