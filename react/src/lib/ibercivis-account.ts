/**
 * Signing in with an Ibercivis account: the sign-in service the Ibercivis citizen
 * science sites share, reached over OpenID Connect.
 *
 * This module does the browser's half. It sends the person to the service with a
 * PKCE challenge and a `state`, and on the way back checks that the answer is the
 * one it asked for, and yields the authorization code and the PKCE verifier. The
 * API redeems the code with its own secret (`authApi.loginWithIbercivis`); the
 * browser never holds a token from the service.
 *
 * The protocol work is `oauth4webapi`'s. What is here is which values go where.
 */
import * as oauth from 'oauth4webapi'
import { config } from '@/config/env'

const issuer = config.ibercivisAccountIssuer
const clientId = config.ibercivisAccountClientId

/** Off unless both are set: no button, and the callback page has nothing to finish. */
export const ibercivisAccountEnabled = Boolean(issuer && clientId)

export const IBERCIVIS_ACCOUNT_CALLBACK_PATH = '/auth/ibercivis/callback'

/** The page where a person changes their Ibercivis account, the email address included. */
export const ibercivisAccountConsoleUrl = issuer ? `${issuer.replace(/\/+$/, '')}/account` : undefined

/** The service grants this client these scopes and refuses a request for any other. */
const SCOPE = 'openid email'

/**
 * Each started sign-in has its own `localStorage` entry, named by its `state`. The link in
 * the confirmation email opens a new tab, and `sessionStorage` would be empty there.
 */
const PENDING_PREFIX = 'ibercivis-account.pending.'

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

interface Pending {
  codeVerifier: string
  state: string
  startedAt: number
}

/**
 * The text of the step that asks, in the language the request named. It comes
 * from the API, which records `version` with the acceptance; the step shows the
 * rest as it comes.
 */
export interface IbercivisAccountLinkWording {
  version: string
  title: string
  body: string
  terms: string
  decline_note: string
  accept: string
  decline: string
}

/**
 * The API's answer when a Geonity account already holds the address: no token
 * yet, and an offer to link that account, good for one answer within minutes.
 */
export interface IbercivisAccountLinkOffer {
  link_ticket: string
  email: string
  wording: IbercivisAccountLinkWording
}

/** What the callback page hands to the API. */
export interface IbercivisAccountCode {
  code: string
  code_verifier: string
}

function redirectUri() {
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
  for (const key of Object.keys(localStorage)) {
    if (!key.startsWith(PENDING_PREFIX)) continue
    if (!canStillFinish(localStorage.getItem(key))) localStorage.removeItem(key)
  }
}

async function discover(): Promise<oauth.AuthorizationServer> {
  if (!issuer) throw new Error('The Ibercivis account is not configured')
  const issuerUrl = new URL(issuer)
  const response = await oauth.discoveryRequest(issuerUrl, {
    // The local environment reaches the service over plain HTTP. A production
    // build never does.
    [oauth.allowInsecureRequests]: import.meta.env.DEV,
  })
  return oauth.processDiscoveryResponse(issuerUrl, response)
}

/** Leaves the page for the service's sign-in. */
export async function startIbercivisAccountSignIn(): Promise<void> {
  const as = await discover()
  if (!as.authorization_endpoint) throw new Error('The service names no authorization endpoint')

  const pending: Pending = {
    codeVerifier: oauth.generateRandomCodeVerifier(),
    state: oauth.generateRandomState(),
    startedAt: Date.now(),
  }
  deleteExpiredSignIns()
  localStorage.setItem(PENDING_PREFIX + pending.state, JSON.stringify(pending))

  const url = new URL(as.authorization_endpoint)
  url.searchParams.set('client_id', clientId!)
  url.searchParams.set('redirect_uri', redirectUri())
  url.searchParams.set('response_type', 'code')
  url.searchParams.set('scope', SCOPE)
  url.searchParams.set('code_challenge', await oauth.calculatePKCECodeChallenge(pending.codeVerifier))
  url.searchParams.set('code_challenge_method', 'S256')
  url.searchParams.set('state', pending.state)
  window.location.assign(url.href)
}

/**
 * Checks the answer the service sent back to the callback page — the `state` this
 * browser kept, and the `iss` the service names itself with — and yields the code.
 * Throws `NoPendingSignIn` when this page has no sign-in to finish, and another
 * error when the person declined or when the answer is not the one asked for. Usable
 * once: the verifier is gone afterwards.
 */
export async function finishIbercivisAccountSignIn(callbackUrl: URL): Promise<IbercivisAccountCode> {
  deleteExpiredSignIns()
  // When another tab finishes the sign-in, the service sends this answer to the tab that
  // waited. The entry stays, because the other tab may not have read it yet.
  if (callbackUrl.searchParams.get('error_description') === 'authentication_expired') throw new NoPendingSignIn()
  const key = PENDING_PREFIX + callbackUrl.searchParams.get('state')
  const stored = localStorage.getItem(key)
  localStorage.removeItem(key)
  if (!stored) throw new NoPendingSignIn()
  const pending = JSON.parse(stored) as Pending

  const as = await discover()
  const params = oauth.validateAuthResponse(as, { client_id: clientId! }, callbackUrl, pending.state)
  const code = params.get('code')
  if (!code) throw new Error('The service returned no authorization code')
  return { code, code_verifier: pending.codeVerifier }
}
