// @vitest-environment jsdom
import { afterEach, beforeAll, expect, test, vi } from 'vitest'
import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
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
    ibercivisAccountIssuer: 'https://accounts.ibercivis.test/realms/citsci',
    ibercivisAccountClientId: 'geonity',
  },
}))

const api = fakeApi()

beforeAll(() => i18n.changeLanguage('en'))

afterEach(cleanup)

const profile = {
  username: 'ada', email: 'ada@geonity.invalid', first_name: 'Ada', last_name: 'L',
  biography: '', visibility: true, country: { code: 'ES', name: 'Spain' }, cover: null,
}

function openTheProfile(user: Partial<User>) {
  useAuthStore.setState({ user: { pk: 1, email: 'ada@geonity.invalid', ...user } as User })
  api.answers = [{ status: 200, data: profile }]
  render(
    <QueryClientProvider client={new QueryClient()}>
      <MemoryRouter>
        <ProfilePage />
      </MemoryRouter>
    </QueryClientProvider>
  )
}

test('when the address can be changed only in the Ibercivis account, the profile shows it read-only and links there', async () => {
  openTheProfile({ ibercivis_account_only: true })

  expect(await screen.findByText('ada@geonity.invalid')).toBeTruthy()
  const link = screen.getByRole('link', { name: /change it in your ibercivis account/i })
  expect(link.getAttribute('href')).toBe('https://accounts.ibercivis.test/realms/citsci/account')
  expect(screen.getByText(/the new address appears here the next time you sign in/i)).toBeTruthy()
})

test('the edit dialog neither shows the address nor sends it', async () => {
  openTheProfile({ ibercivis_account_only: true })

  fireEvent.click(await screen.findByRole('button', { name: /edit profile/i }))
  expect(screen.queryByDisplayValue('ada@geonity.invalid')).toBeNull()
  api.answers.push({ status: 200, data: profile })
  fireEvent.click(screen.getByRole('button', { name: /save/i }))

  await waitFor(() => expect(api.sent).toHaveLength(2))
  expect((api.sent[1].data as FormData).has('email')).toBe(false)
})

test('otherwise the profile shows no address, as before', async () => {
  openTheProfile({ ibercivis_account_only: false })

  expect(await screen.findByText('Ada L')).toBeTruthy()
  expect(screen.queryByText('ada@geonity.invalid')).toBeNull()
  expect(screen.queryByRole('link', { name: /ibercivis account/i })).toBeNull()
})
