// @vitest-environment jsdom
import { afterEach, beforeEach, expect, test, vi } from 'vitest'

const ISSUER = 'http://ibercivis-account.invalid/realms/citsci'

let leftFor: URL

/** Loads the module as a newly opened tab does: with an empty `sessionStorage`. */
async function openTab() {
  sessionStorage.clear()
  vi.resetModules()
  return import('@/lib/ibercivis-account')
}

/** Starts a sign-in in a tab of its own, and returns the `state` sent to the service. */
async function startInATab() {
  await (await openTab()).startIbercivisAccountSignIn()
  return leftFor.searchParams.get('state')!
}

function callback(state: string) {
  const url = new URL('http://localhost:5173/auth/ibercivis/callback')
  url.search = new URLSearchParams({ code: 'a-code', state }).toString()
  return url
}

beforeEach(async () => {
  localStorage.clear()
  // jsdom has its own `ArrayBuffer`, and `oauth4webapi` does not recognise Node's digest as one.
  vi.stubGlobal('ArrayBuffer', (await crypto.subtle.digest('SHA-256', new Uint8Array())).constructor)
  vi.stubEnv('VITE_IBERCIVIS_ACCOUNT_ISSUER', ISSUER)
  vi.stubEnv('VITE_IBERCIVIS_ACCOUNT_CLIENT_ID', 'geonity-web')
  vi.stubGlobal('location', {
    origin: 'http://localhost:5173',
    assign: (url: string) => { leftFor = new URL(url) },
  })
  vi.stubGlobal('fetch', async () => Response.json({
    issuer: ISSUER,
    authorization_endpoint: `${ISSUER}/protocol/openid-connect/auth`,
  }))
})

afterEach(() => {
  vi.useRealTimers()
})

function minutesPass(minutes: number) {
  vi.setSystemTime(Date.now() + minutes * 60_000)
}

test('a sign-in started in one tab finishes in another', async () => {
  const state = await startInATab()

  const { code, code_verifier } = await (await openTab()).finishIbercivisAccountSignIn(callback(state))

  expect(code).toBe('a-code')
  expect(await challengeOf(code_verifier)).toBe(leftFor.searchParams.get('code_challenge'))
})

/** The service sends the first tab back with this when another tab finishes the sign-in. */
function finishedInAnotherTab(state: string) {
  const url = callback(state)
  url.search = new URLSearchParams({
    error: 'temporarily_unavailable', error_description: 'authentication_expired', state,
  }).toString()
  return url
}

test('the tab that waited for the confirmation does not stop the tab that finishes', async () => {
  const state = await startInATab()
  const waiting = await openTab()

  await expect(waiting.finishIbercivisAccountSignIn(finishedInAnotherTab(state)))
    .rejects.toBeInstanceOf(waiting.NoPendingSignIn)

  await expect((await openTab()).finishIbercivisAccountSignIn(callback(state)))
    .resolves.toHaveProperty('code', 'a-code')
})

test('two sign-ins started in two tabs both finish', async () => {
  const first = await startInATab()
  const second = await startInATab()
  const tab = await openTab()

  await expect(tab.finishIbercivisAccountSignIn(callback(first))).resolves.toHaveProperty('code', 'a-code')
  await expect(tab.finishIbercivisAccountSignIn(callback(second))).resolves.toHaveProperty('code', 'a-code')
})

test('a sign-in finishes only once', async () => {
  const state = await startInATab()
  const tab = await openTab()
  await tab.finishIbercivisAccountSignIn(callback(state))

  await expect(tab.finishIbercivisAccountSignIn(callback(state))).rejects.toThrow()
})

test('an answer from another service is refused', async () => {
  const state = await startInATab()
  const tab = await openTab()
  const answer = callback(state)
  answer.searchParams.set('iss', 'http://another-service.invalid/realms/citsci')

  const refusal = await tab.finishIbercivisAccountSignIn(answer).catch((error: unknown) => error)

  expect(refusal).toBeInstanceOf(Error)
  expect(refusal).not.toBeInstanceOf(tab.NoPendingSignIn)
})

test('an answer without a code is refused', async () => {
  const state = await startInATab()
  const answer = callback(state)
  answer.searchParams.delete('code')

  await expect((await openTab()).finishIbercivisAccountSignIn(answer)).rejects.toThrow('no authorization code')
})

test('a sign-in finishes after the person leaves the password page open for hours', async () => {
  const state = await startInATab()
  minutesPass(8 * 60)

  await expect((await openTab()).finishIbercivisAccountSignIn(callback(state)))
    .resolves.toHaveProperty('code', 'a-code')
})

test('a sign-in started more than a day ago does not finish', async () => {
  const state = await startInATab()
  minutesPass(25 * 60)
  const tab = await openTab()

  await expect(tab.finishIbercivisAccountSignIn(callback(state))).rejects.toBeInstanceOf(tab.NoPendingSignIn)
})

test('starting a sign-in deletes the ones nobody finished in a day', async () => {
  localStorage.setItem('auth_token', 'kept')
  const abandoned = await startInATab()
  minutesPass(25 * 60)

  const state = await startInATab()

  const keys = Object.keys(localStorage).join()
  expect(keys).not.toContain(abandoned)
  expect(keys).toContain(state)
  expect(keys).toContain('auth_token')
})

test.each(['{not json', 'null', '{"startedAt":"not a time"}'])(
  'an entry that cannot be read (%s) is deleted, and does not stop a new sign-in',
  async (entry) => {
    localStorage.setItem('ibercivis-account.pending.damaged', entry)

    const state = await startInATab()

    expect(localStorage.getItem('ibercivis-account.pending.damaged')).toBeNull()
    await expect((await openTab()).finishIbercivisAccountSignIn(callback(state)))
      .resolves.toHaveProperty('code', 'a-code')
  }
)

/** The S256 challenge of RFC 7636, section 4.2, computed without the library. */
async function challengeOf(verifier: string) {
  const digest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(verifier))
  return btoa(String.fromCharCode(...new Uint8Array(digest)))
    .replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '')
}
