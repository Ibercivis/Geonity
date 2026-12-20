import i18n from 'i18next'

import { buildApiUrl, buildAuthHeaders, extractServerError, readResponseBody } from './http'

export const CURRENT_TERMS_VERSION = '2025-04'
export const CURRENT_PRIVACY_VERSION = '2025-04'

export type ConsentUser = {
  terms_accepted_at: string | null
  terms_version: string | null
  privacy_accepted_at: string | null
  privacy_version: string | null
}

function extractAuthKey(body: unknown): string | null {
  if (!body || typeof body !== 'object') return null

  const record = body as Record<string, unknown>
  if (typeof record.key === 'string') return record.key
  if (typeof record.token === 'string') return record.token
  if (typeof record.access === 'string') return record.access
  return null
}

function extractUserLabel(body: unknown, fallbackEmail: string): string {
  if (!body || typeof body !== 'object') return fallbackEmail

  const record = body as Record<string, unknown>
  const candidates = [
    record.name,
    record.full_name,
    record.fullName,
    record.username,
    record.principalName,
    record.email,
  ]

  for (const candidate of candidates) {
    if (typeof candidate === 'string' && candidate.trim()) return candidate.trim()
  }

  const user = record.user
  if (user && typeof user === 'object' && !Array.isArray(user)) {
    const nested = user as Record<string, unknown>
    for (const candidate of [nested.name, nested.full_name, nested.fullName, nested.username, nested.principalName, nested.email]) {
      if (typeof candidate === 'string' && candidate.trim()) return candidate.trim()
    }
  }

  return fallbackEmail
}

function extractUserEmail(body: unknown, fallbackEmail = ''): string {
  if (!body || typeof body !== 'object') return fallbackEmail

  const record = body as Record<string, unknown>
  const candidates = [record.email, record.user_email, record.userEmail]

  for (const candidate of candidates) {
    if (typeof candidate === 'string' && candidate.trim()) return candidate.trim()
  }

  const user = record.user
  if (user && typeof user === 'object' && !Array.isArray(user)) {
    const nested = user as Record<string, unknown>
    for (const candidate of [nested.email, nested.user_email, nested.userEmail]) {
      if (typeof candidate === 'string' && candidate.trim()) return candidate.trim()
    }
  }

  return fallbackEmail
}

export async function loginWithCredentials({
  email,
  password,
}: {
  email: string
  password: string
}): Promise<{ authKey: string | null; data: unknown; userLabel: string; userEmail: string }> {
  const res = await fetch(buildApiUrl('/api/users/authentication/login/'), {
    method: 'POST',
    headers: {
      'content-type': 'application/json',
      accept: 'application/json',
    },
    credentials: 'include',
    body: JSON.stringify({
      email,
      username: email,
      password,
    }),
  })

  const { body } = await readResponseBody(res)

  if (!res.ok) {
    throw new Error(extractServerError(body) || `Login falló (${res.status})`)
  }

  return {
    authKey: extractAuthKey(body),
    data: body,
    userLabel: extractUserLabel(body, email),
    userEmail: extractUserEmail(body, email),
  }
}

export async function loginWithGoogleCode({
  code,
  redirectUri,
}: {
  code: string
  redirectUri: string
}): Promise<{ authKey: string | null; data: unknown; userLabel: string; userEmail: string }> {
  const res = await fetch(buildApiUrl('/api/users/auth/google/'), {
    method: 'POST',
    headers: {
      'content-type': 'application/json',
      accept: 'application/json',
    },
    credentials: 'include',
    body: JSON.stringify({
      code,
      redirect_uri: redirectUri,
    }),
  })

  const { body } = await readResponseBody(res)

  if (!res.ok) {
    throw new Error(extractServerError(body) || `Login con Google falló (${res.status})`)
  }

  const userEmail = extractUserEmail(body)

  return {
    authKey: extractAuthKey(body),
    data: body,
    userLabel: extractUserLabel(body, userEmail || 'Cuenta de Google'),
    userEmail,
  }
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
 * The API's 202 answer: no token yet, and an offer to link the Geonity account that has this
 * email. The offer is valid for one answer within a few minutes.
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
 * Whether signing in with an Ibercivis account is the only way to sign in. Any answer but a 200 is
 * `false`: an API without the route has every other way to sign in open. No answer at all is
 * `undefined`, as in the web app, so the login page shows only what it knows is open, and offers
 * to ask again.
 */
export async function fetchIbercivisAccountOnly(): Promise<boolean | undefined> {
  let res: Response
  try {
    res = await fetch(buildApiUrl('/api/users/authentication/sign-in-options/'), {
      headers: { accept: 'application/json' },
    })
  } catch {
    return undefined
  }
  if (res.status !== 200) return false
  const { body } = await readResponseBody(res)
  return (body as Record<string, unknown> | null)?.ibercivis_account_only === true
}

type SignedIn = { authKey: string | null; data: unknown; userLabel: string; userEmail: string }

async function sessionFrom(body: unknown): Promise<SignedIn> {
  const authKey = extractAuthKey(body)
  const res = authKey ? await fetch(buildApiUrl('/api/users/authentication/user/'), { headers: buildAuthHeaders(authKey) }) : null
  const user = res?.ok ? (await readResponseBody(res)).body : null
  const userEmail = extractUserEmail(user)
  return { authKey, data: body, userLabel: extractUserLabel(user, userEmail || 'Ibercivis'), userEmail }
}

/**
 * The API refused the sign-in with a message for the person. For example, another account
 * here already uses the address, and only the API knows what that person can do next.
 */
export class IbercivisAccountRefusal extends Error {}

async function postToIbercivisAccount(path: string, payload: unknown): Promise<{ res: Response; body: unknown }> {
  const res = await fetch(buildApiUrl(path), {
    method: 'POST',
    headers: {
      'content-type': 'application/json',
      accept: 'application/json',
      // The API writes the text of the link step in this language.
      'accept-language': i18n.resolvedLanguage ?? i18n.language ?? 'es',
    },
    credentials: 'include',
    body: JSON.stringify(payload),
  })
  const { body } = await readResponseBody(res)
  if (res.status === 400) {
    const [message] = ((body as Record<string, unknown> | null)?.email as unknown[] | undefined) ?? []
    if (typeof message === 'string') throw new IbercivisAccountRefusal(message)
  }
  if (!res.ok) throw new Error(`Ibercivis (${res.status})`)
  return { res, body }
}

/**
 * The API redeems the code the Ibercivis sign-in brought back. It answers with its own token,
 * or with a 202 that offers to link a Geonity account that already uses the address.
 */
export async function loginWithIbercivisCode(
  code: IbercivisAccountCode,
): Promise<SignedIn | { offer: IbercivisAccountLinkOffer }> {
  const { res, body } = await postToIbercivisAccount('/api/users/auth/ibercivis/', code)
  return res.status === 202 ? { offer: body as IbercivisAccountLinkOffer } : await sessionFrom(body)
}

/**
 * Accepts the offer: the API links the two accounts and answers with a token. The request names
 * the version of the text that the link step showed.
 */
export async function acceptIbercivisLink(offer: IbercivisAccountLinkOffer): Promise<SignedIn> {
  const { body } = await postToIbercivisAccount('/api/users/auth/ibercivis/link/', {
    link_ticket: offer.link_ticket,
    wording: offer.wording.version,
  })
  return await sessionFrom(body)
}

export async function fetchCurrentUser(authKey: string): Promise<ConsentUser> {
  const res = await fetch(buildApiUrl('/api/users/authentication/user/'), {
    headers: buildAuthHeaders(authKey),
    credentials: 'include',
  })

  const { body } = await readResponseBody(res)

  if (!res.ok) {
    throw new Error(extractServerError(body) || `Error al obtener usuario (${res.status})`)
  }

  const record = (body ?? {}) as Record<string, unknown>
  return {
    terms_accepted_at: typeof record.terms_accepted_at === 'string' ? record.terms_accepted_at : null,
    terms_version: typeof record.terms_version === 'string' ? record.terms_version : null,
    privacy_accepted_at: typeof record.privacy_accepted_at === 'string' ? record.privacy_accepted_at : null,
    privacy_version: typeof record.privacy_version === 'string' ? record.privacy_version : null,
  }
}

export async function postConsent(authKey: string): Promise<void> {
  const res = await fetch(buildApiUrl('/api/users/consent/'), {
    method: 'POST',
    headers: {
      ...buildAuthHeaders(authKey),
      'content-type': 'application/json',
    },
    credentials: 'include',
    body: JSON.stringify({
      terms_version: CURRENT_TERMS_VERSION,
      privacy_version: CURRENT_PRIVACY_VERSION,
    }),
  })

  const { body } = await readResponseBody(res)

  if (!res.ok) {
    throw new Error(extractServerError(body) || `Error al registrar consentimiento (${res.status})`)
  }
}

/** Deletes the token. When it came from an Ibercivis sign-in, answers the Ibercivis sign-out to visit. */
export async function logoutWithAuthKey(authKey: string): Promise<string | undefined> {
  const res = await fetch(buildApiUrl('/api/users/authentication/logout/'), {
    method: 'POST',
    headers: buildAuthHeaders(authKey),
    credentials: 'include',
  })

  const { body } = await readResponseBody(res)

  if (!res.ok) {
    throw new Error(extractServerError(body) || `Logout falló (${res.status})`)
  }
  const signOutUrl = (body as Record<string, unknown> | null)?.ibercivis_sign_out_url
  return typeof signOutUrl === 'string' ? signOutUrl : undefined
}
