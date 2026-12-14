import { useState } from 'react'
import { Navigate, useLocation } from 'react-router-dom'
import { browserDevice, prefersBrowser, rememberBrowser } from '@/lib/mobile-promotion'
import { ProjectAppLanding } from '@/components/project/ProjectAppLanding'
import { useAuthStore } from '@/store/auth'

const initialHomeKey = window.location.pathname === '/' ? (window.history.state?.key ?? 'default') : null
export function HomePromotionGate({ children }: { children: React.ReactNode }) {
  const location = useLocation()
  const token = useAuthStore(s => s.token)
  const device = browserDevice()
  const [continued, setContinued] = useState(false)
  if (!continued && location.key === initialHomeKey && (device === 'ios' || device === 'android') && !prefersBrowser()) {
    return <ProjectAppLanding onContinue={() => { rememberBrowser(); setContinued(true) }} />
  }
  if (continued && !token) return <Navigate to="/login" replace state={{ promotionReturn: location.pathname + location.search + location.hash }} />
  return <>{children}</>
}

