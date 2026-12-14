import { useSyncExternalStore } from 'react'

export type Appearance = 'light' | 'dark' | 'system'
type Snapshot = Readonly<{ preference: Appearance; resolved: 'light' | 'dark' }>
declare global {
  interface Window {
    geonityAppearance: {
      getSnapshot: () => Snapshot
      subscribe: (notify: () => void) => () => void
      setPreference: (preference: Appearance) => void
    }
  }
}

export function useAppearance() {
  const store = window.geonityAppearance
  const snapshot = useSyncExternalStore(store.subscribe, store.getSnapshot)
  return { ...snapshot, setPreference: store.setPreference }
}
