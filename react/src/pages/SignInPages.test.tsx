// @vitest-environment jsdom
import { afterEach, beforeAll, expect, test, vi } from 'vitest'
import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { MemoryRouter, Route, Routes } from 'react-router-dom'
import i18n from '@/lib/i18n'
import { fakeApi, NO_ANSWER } from '@/test/fake-api'
import { LoginPage } from '@/pages/LoginPage'
import { RegisterPage } from '@/pages/RegisterPage'
import { ForgotPasswordPage } from '@/pages/ForgotPasswordPage'

vi.mock('@/config/env', async (original) => ({
  config: {
    ...(await original<typeof import('@/config/env')>()).config,
    ibercivisAccountIssuer: 'https://accounts.ibercivis.test/realms/citsci',
    ibercivisAccountClientId: 'geonity',
  },
}))

vi.mock('@react-oauth/google', () => ({ useGoogleLogin: () => () => {} }))

// The registration form's checkboxes measure themselves, and jsdom has no ResizeObserver.
globalThis.ResizeObserver ??= class { observe() {} unobserve() {} disconnect() {} }

const api = fakeApi()

beforeAll(() => i18n.changeLanguage('en'))

afterEach(cleanup)

function open(path: string, ...answers: typeof api.answers) {
  api.answers = answers
  render(
    <QueryClientProvider client={new QueryClient({ defaultOptions: { queries: { retry: false } } })}>
      <MemoryRouter initialEntries={[path]}>
        <Routes>
          <Route path="/login" element={<LoginPage />} />
          <Route path="/register" element={<RegisterPage />} />
          <Route path="/forgot-password" element={<ForgotPasswordPage />} />
        </Routes>
      </MemoryRouter>
    </QueryClientProvider>
  )
}

const onlyIbercivis = { status: 200, data: { ibercivis_account_only: true } }
const everyWayIn = { status: 200, data: { ibercivis_account_only: false } }

const ibercivisButton = () => screen.findByRole('button', { name: /sign in with your ibercivis account/i })

test('the sign-in page asks the API which ways in are open', async () => {
  open('/login', everyWayIn)

  await waitFor(() => expect(api.sent).toHaveLength(1))
  expect(api.sent[0].url).toBe('/users/authentication/sign-in-options/')
})

test('when only an Ibercivis account signs in, the sign-in page offers nothing else', async () => {
  open('/login', onlyIbercivis)

  expect(await ibercivisButton()).toBeTruthy()
  await waitFor(() => expect(api.sent).toHaveLength(1))
  expect(screen.queryByLabelText('Password')).toBeNull()
  expect(screen.queryByRole('button', { name: /google/i })).toBeNull()
  expect(screen.queryByRole('link', { name: /forgot your password/i })).toBeNull()
  expect(screen.queryByRole('link', { name: /register/i })).toBeNull()
})

test('otherwise it offers the password, Google, the password reset and registration, and no Ibercivis sign-in', async () => {
  open('/login', everyWayIn)

  expect(await screen.findByLabelText('Password')).toBeTruthy()
  expect(screen.queryByRole('button', { name: /sign in with your ibercivis account/i })).toBeNull()
  expect(screen.getByRole('button', { name: /google/i })).toBeTruthy()
  expect(screen.getByRole('link', { name: /forgot your password/i })).toBeTruthy()
  expect(screen.getByRole('link', { name: /register/i }).getAttribute('href')).toBe('/register')
})

test('an API that does not know the question leaves every way in on the page', async () => {
  open('/login', { status: 404, data: { detail: 'Not found.' } })

  expect(await screen.findByLabelText('Password')).toBeTruthy()
  expect(screen.getByRole('link', { name: /register/i })).toBeTruthy()
})

test('when only an Ibercivis account signs in, the registration page leads to sign-in', async () => {
  open('/register', onlyIbercivis)

  expect(await ibercivisButton()).toBeTruthy()
  expect(screen.queryByLabelText('Confirm password')).toBeNull()
})

test('otherwise the registration page shows its form, once the API has answered', async () => {
  open('/register', everyWayIn)

  expect(screen.queryByLabelText('Confirm password')).toBeNull()
  expect(await screen.findByLabelText('Confirm password')).toBeTruthy()
})

test('when only an Ibercivis account signs in, the password reset page leads to sign-in', async () => {
  open('/forgot-password', onlyIbercivis)

  expect(await ibercivisButton()).toBeTruthy()
  expect(screen.queryByRole('button', { name: /send/i })).toBeNull()
})

test('otherwise the password reset page shows its form, once the API has answered', async () => {
  open('/forgot-password', everyWayIn)

  expect(screen.queryByRole('button', { name: /send/i })).toBeNull()
  expect(await screen.findByRole('button', { name: /send/i })).toBeTruthy()
})

test('when the API does not answer, the sign-in page says so and asks again on request', async () => {
  open('/login', NO_ANSWER, everyWayIn)

  fireEvent.click(await screen.findByRole('button', { name: /try again/i }))

  expect(await screen.findByLabelText('Password')).toBeTruthy()
  expect(screen.queryByRole('button', { name: /try again/i })).toBeNull()
})

test('when the API does not answer, the registration page says so instead of staying blank', async () => {
  open('/register', NO_ANSWER)

  expect(await screen.findByText(/geonity is not answering/i)).toBeTruthy()
  expect(screen.queryByLabelText('Confirm password')).toBeNull()
})

test('when the API does not answer, the password reset page says so instead of staying blank', async () => {
  open('/forgot-password', NO_ANSWER)

  expect(await screen.findByText(/geonity is not answering/i)).toBeTruthy()
  expect(screen.queryByRole('button', { name: /send/i })).toBeNull()
})
