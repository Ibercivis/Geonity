export function greetingPeriod(hour: number) {
  return hour >= 6 && hour < 12 ? 'morning' : hour >= 12 && hour < 21 ? 'afternoon' : 'night'
}
/** Read-only initializer: first visit in this browser/account, not server onboarding. */
export function welcomeForBrowser(account: number) {
  try {
    const session = sessionStorage.getItem(`geonity.home.session.v1:${account}`)
    if (session !== null) return session === 'welcome'
    return localStorage.getItem(`geonity.home.seen.v1:${account}`) === null
  } catch { return false }
}
