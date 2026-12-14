import { defineConfig, loadEnv } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'
import path from 'path'
import { appearancePlugin } from './appearance-plugin'

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  const apiUrl = process.env.VITE_API_URL || env.VITE_API_URL || 'https://geonity.ibercivis.es/api'
  const upstream = new URL(apiUrl, 'https://geonity.ibercivis.es')
  return {
    plugins: [appearancePlugin(), react(), tailwindcss()],
    resolve: {
      alias: {
        '@': path.resolve(__dirname, './src'),
      },
    },
    server: {
      // QA exports are served as static review artifacts; watching large image
      // copies can trigger EBUSY on Windows and does not provide useful HMR.
      watch: { ignored: ['**/audit/**', '**/*-redesign.log', '**/lint-main-pages.log'] },
      proxy: {
        '/api-proxy': {
          target: upstream.origin,
          changeOrigin: true,
          rewrite: (path) => path.replace(/^\/api-proxy/, upstream.pathname.replace(/\/$/, '')),
        },
        '/media-proxy': {
          target: upstream.origin,
          changeOrigin: true,
          rewrite: (path) => path.replace(/^\/media-proxy/, ''),
        },
      },
    },
  }
})
