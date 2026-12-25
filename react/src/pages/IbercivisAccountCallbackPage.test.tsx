// @vitest-environment jsdom
import { afterEach, beforeAll, beforeEach, expect, test, vi } from 'vitest'
import { cleanup, render, screen, fireEvent } from '@testing-library/react'
import { MemoryRouter, Route, Routes } from 'react-router-dom'
import i18n from '@/lib/i18n'
import { fakeApi } from '@/test/fake-api'
import { linkOffer as offer } from '@/test/link-offer'
import { IbercivisAccountCallbackPage } from '@/pages/IbercivisAccountCallbackPage'

// The sign-in service's half: discovery and the state check. Only the last test runs the real one.
const finish = vi.hoisted(() => vi.fn())
vi.mock('@/lib/ibercivis-account', async (original) => ({
  ...(await original<typeof import('@/lib/ibercivis-account')>()),
  finishIbercivisAccountSignIn: finish,
}))

const api = fakeApi()

beforeAll(() => i18n.changeLanguage('en'))

beforeEach(() => {
  finish.mockResolvedValue({ code: 'a-code', code_verifier: 'a-verifier' })
})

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

test('an address in use is told what the API says to do next', async () => {
  api.answers = [{ status: 400, data: { email: ['Write to info@ibercivis.es to have it reviewed.'] } }]
  arrive()

  expect((await screen.findByRole('alert')).textContent).toBe('Write to info@ibercivis.es to have it reviewed.')
})

test('any other refusal is told the sign-in did not work', async () => {
  api.answers = [{ status: 400, data: { code: ['Incorrect value'] } }]
  arrive()

  const message = await screen.findByRole('alert')
  expect(message.textContent).toMatch(/did not work/i)
  expect(message.className).toContain('text-destructive')
})

test('a page that can no longer finish the sign-in says so', async () => {
  const real = await vi.importActual<typeof import('@/lib/ibercivis-account')>('@/lib/ibercivis-account')
  finish.mockImplementation(real.finishIbercivisAccountSignIn)
  arrive()

  const message = await screen.findByRole('alert')
  expect(message.textContent).toMatch(/can no longer finish.*sign in again/i)
  expect(message.className).not.toContain('text-destructive')
  expect(api.sent).toHaveLength(0)
})
