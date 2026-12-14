import { readFileSync } from 'node:fs'
import type { Plugin } from 'vite'

// One source of truth, no separate request and no deferred-module theme flash.
export function appearancePlugin(): Plugin {
  return {
    name: 'geonity-appearance-bootstrap',
    transformIndexHtml: {
      order: 'pre',
      handler: () => [{ tag: 'script', children: readFileSync(new URL('./src/lib/appearance-init.js', import.meta.url), 'utf8'), injectTo: 'head-prepend' }],
    },
  }
}
