import { api } from '@/lib/axios'
import {
  IBERCIVIS_ACCOUNT_LINK_WORDING,
  type IbercivisAccountCode,
  type IbercivisAccountLinkOffer,
} from '@/lib/ibercivis-account'
import type { AuthResponse, LoginCredentials, LogoutResponse, User, UserProfile } from '@/types'

export const authApi = {
  login: (data: LoginCredentials) =>
    api.post<AuthResponse>('/users/authentication/login/', data).then((r) => r.data),

  /** Sends the reset email; the link in it opens a page served by the backend. */
  requestPasswordReset: (email: string) =>
    api.post('/users/authentication/password/reset/', { email }).then((r) => r.data),

  getUser: () =>
    api.get<User>('/users/authentication/user/').then((r) => r.data),

  getProfile: () =>
    api.get<UserProfile>('/users/profile/').then((r) => r.data),

  updateProfile: (data: FormData) =>
    api.patch<UserProfile>('/users/profile/', data).then((r) => r.data),

  /** Language the backend uses for this user's emails. Kept in sync with the UI language. */
  updateLanguage: (language: string) =>
    api.patch<UserProfile>('/users/profile/', { language }).then((r) => r.data),

  deleteAccount: (keepObservations: boolean) =>
    api.delete('/users/delete/', { data: { keep_observations: keepObservations } }),

  recordConsent: (termsVersion: string, privacyVersion: string) =>
    api.post<User>('/users/consent/', { terms_version: termsVersion, privacy_version: privacyVersion }).then((r) => r.data),

  // Google OAuth – token exchange (access_token obtained externally)
  loginWithGoogle: (accessToken: string) =>
    api
      .post<AuthResponse>('/users/auth/google/', { access_token: accessToken })
      .then((r) => r.data),

  /**
   * The API redeems the code the Ibercivis sign-in brought back, and answers with its own token --
   * unless a Geonity account already holds the address. Then it answers 202 with an offer to link
   * that account, and no token.
   */
  loginWithIbercivis: (code: IbercivisAccountCode) =>
    api
      .post<AuthResponse | IbercivisAccountLinkOffer>('/users/auth/ibercivis/', code)
      .then((r): AuthResponse | { offer: IbercivisAccountLinkOffer } =>
        r.status === 202 ? { offer: r.data as IbercivisAccountLinkOffer } : (r.data as AuthResponse)
      ),

  /** Accepts the offer: links the two accounts, and answers with a token like any sign-in. */
  acceptIbercivisLink: (offer: IbercivisAccountLinkOffer) =>
    api
      .post<AuthResponse>('/users/auth/ibercivis/link/', {
        link_ticket: offer.link_ticket,
        wording: IBERCIVIS_ACCOUNT_LINK_WORDING,
      })
      .then((r) => r.data),

  /** Deletes the token on the server. */
  logout: () => api.post<LogoutResponse>('/users/authentication/logout/').then((r) => r.data),
}
