import { afterEach, beforeEach } from 'vitest'
import type { AxiosAdapter, InternalAxiosRequestConfig } from 'axios'
import { api } from '@/lib/axios'

/**
 * Puts a fake API behind `api` for every test in the calling file. Set `answers`
 * before the requests; `sent` holds the requests made, in order, and the nth
 * request gets the nth answer.
 */
export function fakeApi() {
  const fake = {
    sent: [] as InternalAxiosRequestConfig[],
    answers: [] as { status: number; data: unknown }[],
  }
  const realAdapter = api.defaults.adapter
  const adapter: AxiosAdapter = async (config) => {
    fake.sent.push(config)
    const { status, data } = fake.answers[fake.sent.length - 1]
    return { status, data, statusText: '', headers: {}, config }
  }
  beforeEach(() => {
    fake.sent = []
    fake.answers = []
    api.defaults.adapter = adapter
  })
  afterEach(() => {
    api.defaults.adapter = realAdapter
  })
  return fake
}
