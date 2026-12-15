import { afterEach, beforeEach } from 'vitest'
import { AxiosError, type AxiosAdapter, type InternalAxiosRequestConfig } from 'axios'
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
    const response = { status, data, statusText: '', headers: {}, config }
    if (config.validateStatus && !config.validateStatus(status)) {
      throw new AxiosError(`Request failed with status code ${status}`, AxiosError.ERR_BAD_REQUEST, config, null, response)
    }
    return response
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
