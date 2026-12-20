// @vitest-environment jsdom
import { afterEach, beforeAll, expect, test, vi } from 'vitest'
import { cleanup, render, screen } from '@testing-library/react'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { MemoryRouter } from 'react-router-dom'
import i18n from '@/lib/i18n'
import { fakeApi } from '@/test/fake-api'
import { LoginPage } from '@/pages/LoginPage'

// A build without the Ibercivis variables: it cannot start the Ibercivis sign-in.
vi.mock('@/lib/ibercivis-account', async (original) => ({
  ...(await original<typeof import('@/lib/ibercivis-account')>()),
  ibercivisAccountEnabled: false,
}))

vi.mock('@react-oauth/google', () => ({ useGoogleLogin: () => () => {} }))

const api = fakeApi()

beforeAll(() => i18n.changeLanguage('en'))

afterEach(cleanup)

test('when the API accepts only an Ibercivis account and this build cannot start it, the sign-in page says so', async () => {
  api.answers = [{ status: 200, data: { ibercivis_account_only: true } }]
  render(
    <QueryClientProvider client={new QueryClient({ defaultOptions: { queries: { retry: false } } })}>
      <MemoryRouter initialEntries={['/login']}>
        <LoginPage />
      </MemoryRouter>
    </QueryClientProvider>
  )

  expect(await screen.findByText(/sign-in is not available right now/i)).toBeTruthy()
  expect(screen.queryByRole('button', { name: /google|ibercivis/i })).toBeNull()
})
