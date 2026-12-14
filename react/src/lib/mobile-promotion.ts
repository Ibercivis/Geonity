export type Device = 'android' | 'ios' | 'tablet' | 'desktop' | 'unknown'
/** Conservative low-entropy hints affect promotion only. */
export function classifyDevice(ua: string, touch: number, standalone = false): Device {
  if (standalone || /FBAN|FBAV|Instagram|; wv\)/i.test(ua)) return 'unknown'
  if (/iPad|Tablet/i.test(ua) || (/Macintosh/i.test(ua) && touch > 1)) return 'tablet'
  if (/iPhone/i.test(ua) && touch > 0) return 'ios'
  if (/Android/i.test(ua)) return /Mobile/i.test(ua) && touch > 0 ? 'android' : 'tablet'
  if (/Windows NT|Macintosh|X11/i.test(ua) && touch === 0) return 'desktop'
  return 'unknown'
}
export function browserDevice(): Device {
  return classifyDevice(navigator.userAgent, navigator.maxTouchPoints,
    matchMedia('(display-mode: standalone)').matches || !!(navigator as Navigator & { standalone?: boolean }).standalone)
}
export const stores = {
  android: 'https://play.google.com/store/apps/details?id=es.ibercivis.geonity',
  ios: 'https://apps.apple.com/es/app/geonity/id6478667802',
} as const
export const promotionKey = 'geonity.web-choice.v1'
export const choiceLifetime = 30 * 24 * 60 * 60 * 1000
let sessionChoice = false
export function prefersBrowser(now = Date.now()): boolean {
  if (sessionChoice) return true
  try {
    const until = Number(localStorage.getItem(promotionKey))
    return Number.isFinite(until) && until > now && until <= now + choiceLifetime
  } catch { return true }
}
export function rememberBrowser(now = Date.now()) {
  sessionChoice = true
  try { localStorage.setItem(promotionKey, String(now + choiceLifetime)) } catch { /* Memory fallback. */ }
}
/** Remove only the historical promotion flag, preserving other URL components. */
export function browserDestination(href: string) {
  const url = new URL(href, 'https://local.invalid')
  url.searchParams.delete('app')
  return url.pathname + url.search + url.hash
}
/** Auth return is limited to the explicit project landing journey. */
export function safePromotionReturn(value: unknown): string {
  if (typeof value !== 'string' || !value.startsWith('/') || value.startsWith('//') || value.includes('\\')) return '/'
  const url = new URL(value, 'https://local.invalid')
  if (url.origin !== 'https://local.invalid' || !(url.pathname === '/' || /^\/projects\/[1-9][0-9]*\/?$/.test(url.pathname)) || url.searchParams.has('app')) return '/'
  return url.pathname + url.search + url.hash
}
