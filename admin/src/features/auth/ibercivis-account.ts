/**
 * Signing in with an Ibercivis account: the sign-in service that the Ibercivis citizen
 * science sites share, over OpenID Connect.
 *
 * This module does the browser's part, as the web app's `react/src/lib/ibercivis-account.ts`
 * does. It opens the service's sign-in page with a PKCE challenge and a `state`. When the
 * service returns to the callback page, it checks that the answer matches the request, and
 * returns the authorization code and the PKCE verifier. The API exchanges the code with its
 * own secret, so the browser never receives a token from the service.
 */
import * as oauth from 'oauth4webapi'

import type { IbercivisAccountCode } from '@/lib/api/auth'

const issuer = ((import.meta.env.VITE_IBERCIVIS_ACCOUNT_ISSUER as string | undefined) ?? '').trim()
const clientId = ((import.meta.env.VITE_IBERCIVIS_ACCOUNT_CLIENT_ID as string | undefined) ?? '').trim()

/** Off unless both are set: no button, and the callback page has nothing to finish. */
export const ibercivisAccountEnabled = Boolean(issuer && clientId)

export const IBERCIVIS_ACCOUNT_CALLBACK_PATH = '/auth/ibercivis/callback'

/** The service grants this client these scopes and refuses a request for any other. */
const SCOPE = 'openid email'

/**
 * Each started sign-in has its own `localStorage` entry, named by its `state`. The link in
 * the confirmation email opens a new tab, and `sessionStorage` would be empty there.
 */
const PENDING_PREFIX = 'geonity.ibercivisAccountPending.'

/**
 * The service sets no total limit: a person can leave its password page open for hours, and
 * still come back with a valid code. After a day, a sign-in counts as abandoned.
 */
const PENDING_MAX_AGE_MS = 24 * 60 * 60 * 1000

/**
 * This page has no sign-in to finish: another tab finished it, the person reloaded the page,
 * or the record expired.
 */
export class NoPendingSignIn extends Error {}

type Pending = {
  codeVerifier: string
  state: string
  startedAt: number
}

/**
 * The API accepts this page only if its own settings name it: the admin panel is not the
 * web app, whose callback the API takes when a request names none.
 */
function redirectUri(): string {
  return `${window.location.origin}${IBERCIVIS_ACCOUNT_CALLBACK_PATH}`
}

/** False too for an entry that cannot be read, which would otherwise stop every later sign-in. */
function canStillFinish(entry: string | null) {
  try {
    const { startedAt } = JSON.parse(entry ?? 'null') as Pending
    return Date.now() - startedAt <= PENDING_MAX_AGE_MS
  } catch {
    return false
  }
}

function deleteExpiredSignIns() {
  for (const key of Object.keys(window.localStorage)) {
    if (!key.startsWith(PENDING_PREFIX)) continue
    if (!canStillFinish(window.localStorage.getItem(key))) window.localStorage.removeItem(key)
  }
}

async function discover(): Promise<oauth.AuthorizationServer> {
  if (!issuer) throw new Error('The Ibercivis account is not configured')
  const issuerUrl = new URL(issuer)
  const response = await oauth.discoveryRequest(issuerUrl, {
    // The local environment reaches the service over plain HTTP. A production build never does.
    [oauth.allowInsecureRequests]: import.meta.env.DEV,
  })
  return oauth.processDiscoveryResponse(issuerUrl, response)
}

export async function startIbercivisAccountSignIn(): Promise<void> {
  const as = await discover()
  if (!as.authorization_endpoint) throw new Error('The service names no authorization endpoint')

  const pending: Pending = {
    codeVerifier: oauth.generateRandomCodeVerifier(),
    state: oauth.generateRandomState(),
    startedAt: Date.now(),
  }
  deleteExpiredSignIns()
  window.localStorage.setItem(PENDING_PREFIX + pending.state, JSON.stringify(pending))

  const url = new URL(as.authorization_endpoint)
  url.searchParams.set('client_id', clientId)
  url.searchParams.set('redirect_uri', redirectUri())
  url.searchParams.set('response_type', 'code')
  url.searchParams.set('scope', SCOPE)
  url.searchParams.set('code_challenge', await oauth.calculatePKCECodeChallenge(pending.codeVerifier))
  url.searchParams.set('code_challenge_method', 'S256')
  url.searchParams.set('state', pending.state)
  window.location.assign(url.href)
}

/**
 * Checks the answer the service sent back to the callback page: the `state` this browser
 * kept, and the `iss` the service names itself with. Throws `NoPendingSignIn` when this
 * page has no sign-in to finish, and another error when the person declined or when the
 * answer is not the one asked for. Works once, because it deletes the verifier.
 */
export async function finishIbercivisAccountSignIn(callbackUrl: URL): Promise<IbercivisAccountCode> {
  deleteExpiredSignIns()
  // When another tab finishes the sign-in, the service sends this answer to the tab that
  // waited. The entry stays, because the other tab may not have read it yet.
  if (callbackUrl.searchParams.get('error_description') === 'authentication_expired') throw new NoPendingSignIn()
  const key = PENDING_PREFIX + callbackUrl.searchParams.get('state')
  const stored = window.localStorage.getItem(key)
  window.localStorage.removeItem(key)
  if (!stored) throw new NoPendingSignIn()
  const pending = JSON.parse(stored) as Pending

  const as = await discover()
  const params = oauth.validateAuthResponse(as, { client_id: clientId }, callbackUrl, pending.state)
  const code = params.get('code')
  if (!code) throw new Error('The service returned no authorization code')
  return { code, code_verifier: pending.codeVerifier, redirect_uri: redirectUri() }
}
