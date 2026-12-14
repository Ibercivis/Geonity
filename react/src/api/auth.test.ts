// @vitest-environment jsdom
import { afterEach, beforeEach, expect, test } from 'vitest'
import type { AxiosAdapter, InternalAxiosRequestConfig } from 'axios'
import { api } from '@/lib/axios'
import { authApi } from '@/api/auth'
import { IBERCIVIS_ACCOUNT_LINK_WORDING } from '@/lib/ibercivis-account'

const code = { code: 'an-authorization-code', code_verifier: 'the-verifier' }
const offer = { link_ticket: 'one-answer', email: 'veteran@geonity.invalid' }

let sent: InternalAxiosRequestConfig[]
let answers: { status: number; data: unknown }[]
const realAdapter = api.defaults.adapter

/** The API, answering each request with the next of `answers`. */
const fakeApi: AxiosAdapter = async (config) => {
  sent.push(config)
  const { status, data } = answers[sent.length - 1]
  return { status, data, statusText: '', headers: {}, config }
}

beforeEach(() => {
  sent = []
  api.defaults.adapter = fakeApi
})

afterEach(() => {
  api.defaults.adapter = realAdapter
})

test('a sign-in the API answers with a token signs in', async () => {
  answers = [{ status: 200, data: { key: 'the-token' } }]

  expect(await authApi.loginWithIbercivis(code)).toEqual({ key: 'the-token' })
})

test('a sign-in the API answers with an offer yields the offer and no token', async () => {
  answers = [{ status: 202, data: offer }]

  expect(await authApi.loginWithIbercivis(code)).toEqual({ offer })
})

test('accepting sends the offer back with the version of the wording shown', async () => {
  answers = [{ status: 200, data: { key: 'the-token' } }]

  expect(await authApi.acceptIbercivisLink(offer)).toEqual({ key: 'the-token' })
  expect(sent[0].url).toBe('/users/auth/ibercivis/link/')
  expect(JSON.parse(sent[0].data)).toEqual({
    link_ticket: 'one-answer',
    wording: IBERCIVIS_ACCOUNT_LINK_WORDING,
  })
})
