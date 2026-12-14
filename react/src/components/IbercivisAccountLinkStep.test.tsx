// @vitest-environment jsdom
import { afterEach, beforeAll, expect, test, vi } from 'vitest'
import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import i18n from '@/lib/i18n'
import { IbercivisAccountLinkStep } from '@/components/IbercivisAccountLinkStep'

beforeAll(() => i18n.changeLanguage('en'))
afterEach(cleanup)

function showStep() {
  const accept = vi.fn()
  const decline = vi.fn()
  render(<IbercivisAccountLinkStep email="veteran@geonity.invalid" onAccept={accept} onDecline={decline} />)
  return { accept, decline }
}

test('names the account it would link, and the terms, before anything is linked', () => {
  const { accept } = showStep()

  expect(screen.getByText(/veteran@geonity\.invalid/)).toBeTruthy()
  expect(screen.getByRole('link', { name: /terms of use/i }).getAttribute('href')).toBe('/terms-of-use')
  expect(screen.getByRole('link', { name: /privacy policy/i }).getAttribute('href')).toBe('/privacy-policy')
  expect(accept).not.toHaveBeenCalled()
})

test('links only when the person accepts', () => {
  const { accept, decline } = showStep()

  fireEvent.click(screen.getByRole('button', { name: /link my account/i }))

  expect(accept).toHaveBeenCalledTimes(1)
  expect(decline).not.toHaveBeenCalled()
})

test('declining leaves without linking', () => {
  const { accept, decline } = showStep()

  fireEvent.click(screen.getByRole('button', { name: /no, thanks/i }))

  expect(decline).toHaveBeenCalledTimes(1)
  expect(accept).not.toHaveBeenCalled()
})
