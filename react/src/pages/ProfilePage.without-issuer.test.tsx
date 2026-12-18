// @vitest-environment jsdom
// Apart from ProfilePage.test.tsx because the link is worked out when its module
// loads, from the issuer this file leaves unset.
import { afterEach, beforeAll, expect, test, vi } from 'vitest'
import { cleanup, render, screen } from '@testing-library/react'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { MemoryRouter } from 'react-router-dom'
import i18n from '@/lib/i18n'
import { useAuthStore } from '@/store/auth'
import { fakeApi } from '@/test/fake-api'
import type { User } from '@/types'
import { ProfilePage } from '@/pages/ProfilePage'

vi.mock('@/config/env', async (original) => ({
  config: {
    ...(await original<typeof import('@/config/env')>()).config,
    ibercivisAccountIssuer: undefined,
  },
}))

const api = fakeApi()

beforeAll(() => i18n.changeLanguage('en'))

afterEach(cleanup)

test('without the Ibercivis account issuer, the profile shows the address read-only and no link', async () => {
  useAuthStore.setState({
    user: { pk: 1, email: 'ada@geonity.invalid', ibercivis_account_only: true } as User,
  })
  api.answers = [{
    status: 200,
    data: {
      username: 'ada', email: 'ada@geonity.invalid', first_name: 'Ada', last_name: 'L',
      biography: '', visibility: true, country: { code: 'ES', name: 'Spain' }, cover: null,
    },
  }]
  render(
    <QueryClientProvider client={new QueryClient()}>
      <MemoryRouter>
        <ProfilePage />
      </MemoryRouter>
    </QueryClientProvider>
  )

  expect(await screen.findByText('ada@geonity.invalid')).toBeTruthy()
  expect(screen.queryByRole('link', { name: /ibercivis account/i })).toBeNull()
})
