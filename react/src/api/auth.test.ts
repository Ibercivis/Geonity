// @vitest-environment jsdom
import { expect, test } from 'vitest'
import { fakeApi } from '@/test/fake-api'
import { authApi } from '@/api/auth'
import { linkOffer as offer } from '@/test/link-offer'

const code = { code: 'an-authorization-code', code_verifier: 'the-verifier' }

const api = fakeApi()

test('a sign-in the API answers with a token signs in', async () => {
  api.answers = [{ status: 200, data: { key: 'the-token' } }]

  expect(await authApi.loginWithIbercivis(code)).toEqual({ key: 'the-token' })
})

test('a sign-in the API answers with an offer yields the offer and no token', async () => {
  api.answers = [{ status: 202, data: offer }]

  expect(await authApi.loginWithIbercivis(code)).toEqual({ offer })
})

test('accepting sends the offer back with the version of the text it carried', async () => {
  api.answers = [{ status: 200, data: { key: 'the-token' } }]

  expect(await authApi.acceptIbercivisLink(offer)).toEqual({ key: 'the-token' })
  expect(api.sent[0].url).toBe('/users/auth/ibercivis/link/')
  expect(JSON.parse(api.sent[0].data)).toEqual({
    link_ticket: 'one-answer',
    wording: 'the-version-shown',
  })
})
