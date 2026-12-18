/**
 * Signing in with an Ibercivis account: the sign-in service the Ibercivis citizen
 * science sites share, reached over OpenID Connect.
 *
 * This module does the browser's half, as the web app's `react/src/lib/ibercivis-account.ts`
 * does. It sends the person to the service with a PKCE challenge and a `state`. On the way
 * back it checks that the answer is the one it asked for, and yields the authorization code
 * and the PKCE verifier. The API redeems the code with its own secret, so the browser never
 * holds a token from the service.
 */
import * as oauth from 'oauth4webapi'

const issuer = ((import.meta.env.VITE_IBERCIVIS_ACCOUNT_ISSUER as string | undefined) ?? '').trim()
const clientId = ((import.meta.env.VITE_IBERCIVIS_ACCOUNT_CLIENT_ID as string | undefined) ?? '').trim()

/** Off unless both are set: no button, and the callback page has nothing to finish. */
export const ibercivisAccountEnabled = Boolean(issuer && clientId)

export const IBERCIVIS_ACCOUNT_CALLBACK_PATH = '/auth/ibercivis/callback'

/** The service grants this client these scopes and refuses a request for any other. */
const SCOPE = 'openid email'

const PENDING_KEY = 'geonity.ibercivisAccountPending'

type Pending = {
  codeVerifier: string
  state: string
}

/**
 * The text of the step that asks whether to link the accounts. The API sends it in the
 * language the request named, and records `version` with the acceptance.
 */
export type IbercivisAccountLinkWording = {
  version: string
  title: string
  body: string
  terms: string
  decline_note: string
  accept: string
  decline: string
}

/**
 * The API's answer when a Geonity account already uses the address: no token yet, and an
 * offer to link that account, valid for one answer within a few minutes.
 */
export type IbercivisAccountLinkOffer = {
  link_ticket: string
  email: string
  wording: IbercivisAccountLinkWording
}

/** What the callback page sends to the API. */
export type IbercivisAccountCode = {
  code: string
  code_verifier: string
  redirect_uri: string
}

/**
 * The API accepts this page only if its own settings name it: the admin panel is not the
 * web app, whose callback the API takes when a request names none.
 */
function redirectUri(): string {
  return `${window.location.origin}${IBERCIVIS_ACCOUNT_CALLBACK_PATH}`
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

/** Leaves the page for the service's sign-in. */
export async function startIbercivisAccountSignIn(): Promise<void> {
  const as = await discover()
  if (!as.authorization_endpoint) throw new Error('The service names no authorization endpoint')

  const pending: Pending = {
    codeVerifier: oauth.generateRandomCodeVerifier(),
    state: oauth.generateRandomState(),
  }
  window.sessionStorage.setItem(PENDING_KEY, JSON.stringify(pending))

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
 * kept, and the `iss` the service names itself with. Throws when the person declined, when
 * nothing was started in this tab, or when the answer is not the one asked for. Works once,
 * because it deletes the verifier.
 */
export async function finishIbercivisAccountSignIn(callbackUrl: URL): Promise<IbercivisAccountCode> {
  const stored = window.sessionStorage.getItem(PENDING_KEY)
  window.sessionStorage.removeItem(PENDING_KEY)
  if (!stored) throw new Error('No Ibercivis sign-in was started in this browser tab')
  const pending = JSON.parse(stored) as Pending

  const as = await discover()
  const params = oauth.validateAuthResponse(as, { client_id: clientId }, callbackUrl, pending.state)
  return { code: params.get('code')!, code_verifier: pending.codeVerifier, redirect_uri: redirectUri() }
}
