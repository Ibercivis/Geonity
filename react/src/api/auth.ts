import { api } from '@/lib/axios'
import type { IbercivisAccountCode, IbercivisAccountLinkOffer } from '@/lib/ibercivis-account'
import type { AuthResponse, LoginCredentials, LogoutResponse, RegisterCredentials, User, UserProfile } from '@/types'

export const authApi = {
  login: (data: LoginCredentials) =>
    api.post<AuthResponse>('/users/authentication/login/', data).then((r) => r.data),

  register: (data: RegisterCredentials) =>
    api.post('/users/registration/', data).then((r) => r.data),

  /**
   * Whether "Sign in with Ibercivis" is the only way in. Any answer but a 200, such as the 404 of
   * an API without this route, means every way in is open, and shows no error.
   */
  getSignInOptions: () =>
    api
      .get<{ ibercivis_account_only: boolean }>('/users/authentication/sign-in-options/', {
        validateStatus: () => true,
      })
      .then((r) => r.status === 200 && r.data.ibercivis_account_only === true),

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
   * The API redeems the code the Ibercivis sign-in brought back, and answers with its own token, or
   * with a 202 carrying an `IbercivisAccountLinkOffer` instead.
   */
  loginWithIbercivis: (code: IbercivisAccountCode) =>
    api
      .post<AuthResponse | IbercivisAccountLinkOffer>('/users/auth/ibercivis/', code)
      .then((r): AuthResponse | { offer: IbercivisAccountLinkOffer } =>
        r.status === 202 ? { offer: r.data as IbercivisAccountLinkOffer } : (r.data as AuthResponse)
      ),

  /**
   * Accepts the offer: links the two accounts, and answers with a token like any sign-in. Names the
   * version of the text the offer carried, which is the text the step showed.
   */
  acceptIbercivisLink: (offer: IbercivisAccountLinkOffer) =>
    api
      .post<AuthResponse>('/users/auth/ibercivis/link/', {
        link_ticket: offer.link_ticket,
        wording: offer.wording.version,
      })
      .then((r) => r.data),

  /** Deletes the token on the server. */
  logout: () => api.post<LogoutResponse>('/users/authentication/logout/').then((r) => r.data),
}
