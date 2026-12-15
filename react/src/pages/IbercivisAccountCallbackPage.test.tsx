// @vitest-environment jsdom
import { afterEach, beforeAll, expect, test, vi } from 'vitest'
import { cleanup, render, screen, fireEvent } from '@testing-library/react'
import { MemoryRouter, Route, Routes } from 'react-router-dom'
import i18n from '@/lib/i18n'
import { fakeApi } from '@/test/fake-api'
import { IbercivisAccountCallbackPage } from '@/pages/IbercivisAccountCallbackPage'

// The sign-in service's half: discovery and the state check. Not under test here.
vi.mock('@/lib/ibercivis-account', async (original) => ({
  ...(await original<typeof import('@/lib/ibercivis-account')>()),
  finishIbercivisAccountSignIn: async () => ({ code: 'a-code', code_verifier: 'a-verifier' }),
}))

const offer = { link_ticket: 'one-answer', email: 'veteran@geonity.invalid' }

const api = fakeApi()

beforeAll(() => i18n.changeLanguage('en'))

afterEach(cleanup)

function arrive() {
  render(
    <MemoryRouter initialEntries={['/auth/ibercivis/callback']}>
      <Routes>
        <Route path="/auth/ibercivis/callback" element={<IbercivisAccountCallbackPage />} />
        <Route path="/login" element={<p>the sign-in page</p>} />
        <Route path="/" element={<p>home</p>} />
      </Routes>
    </MemoryRouter>
  )
}

test('an offer is asked about, and declining sends nothing more', async () => {
  api.answers = [{ status: 202, data: offer }]
  arrive()

  fireEvent.click(await screen.findByRole('button', { name: /no, thanks/i }))

  expect(await screen.findByText('the sign-in page')).toBeTruthy()
  expect(api.sent).toHaveLength(1)
})

test('accepting the offer signs in to that account', async () => {
  api.answers = [
    { status: 202, data: offer },
    { status: 200, data: { key: 'the-key' } },
    { status: 200, data: { pk: 1, email: offer.email, terms_accepted_at: '2026-01-01T00:00:00Z' } },
  ]
  arrive()

  fireEvent.click(await screen.findByRole('button', { name: /link my account/i }))

  expect(await screen.findByText('home')).toBeTruthy()
  expect(api.sent[1].url).toBe('/users/auth/ibercivis/link/')
})

test('a refused acceptance signs nobody in', async () => {
  api.answers = [
    { status: 202, data: offer },
    { status: 400, data: { wording: ['Incorrect value'] } },
  ]
  arrive()

  fireEvent.click(await screen.findByRole('button', { name: /link my account/i }))

  expect((await screen.findByRole('alert')).textContent).toMatch(/not linked/i)
  expect(api.sent).toHaveLength(2)
})
