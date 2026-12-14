// Inlined synchronously in the document head for app and isolated catalog.
// One browser-local store; no auth/profile state, React provider or API request.
(() => {
  if (window.geonityAppearance) return
  const key = 'geonity.appearance'
  const valid = value => ['light', 'dark', 'system'].includes(value)
  const media = window.matchMedia('(prefers-color-scheme: dark)')
  const subscribers = new Set()
  let preference = 'system'
  try {
    const saved = localStorage.getItem(key)
    if (valid(saved)) preference = saved
  } catch { /* Private/restricted storage: retain an in-memory preference. */ }
  let snapshot
  function apply() {
    const resolved = preference === 'system' ? (media.matches ? 'dark' : 'light') : preference
    if (snapshot?.preference === preference && snapshot.resolved === resolved) return
    document.documentElement.classList.toggle('dark', resolved === 'dark')
    document.documentElement.style.colorScheme = resolved
    snapshot = Object.freeze({ preference, resolved })
    subscribers.forEach(notify => notify())
  }
  window.geonityAppearance = {
    getSnapshot: () => snapshot,
    subscribe: notify => { subscribers.add(notify); return () => subscribers.delete(notify) },
    setPreference: value => {
      if (!valid(value)) return
      preference = value
      try { localStorage.setItem(key, value) } catch { /* In-memory selection still works. */ }
      apply()
    },
  }
  apply()
  media.addEventListener('change', () => { if (preference === 'system') apply() })
})()
