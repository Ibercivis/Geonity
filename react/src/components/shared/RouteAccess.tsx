import { Navigate, useLocation, useNavigate, useParams, useSearchParams } from 'react-router-dom'
import { browserDestination, rememberBrowser } from '@/lib/mobile-promotion'
import { ProjectDetailPage } from '@/pages/ProjectDetailPage'
import { ProjectAppLanding } from '@/components/project/ProjectAppLanding'
import { useAuthStore } from '@/store/auth'

export function RequireAuth({ children }: { children: React.ReactNode }) {
  const token = useAuthStore((s) => s.token)
  if (!token) return <Navigate to="/login" replace />
  return <>{children}</>
}

/** Store alternatives must be reachable before signing in; project data stays protected. */
export function ProjectEntryRoute() {
  const { id } = useParams<{ id: string }>()
  const [params] = useSearchParams()
  const location = useLocation()
  const navigate = useNavigate()
  const token = useAuthStore(s => s.token)
  if (params.get('app') === '1' && id && /^[1-9][0-9]*$/.test(id) && Number.isSafeInteger(Number(id))) {
    return <ProjectAppLanding onContinue={() => {
      rememberBrowser()
      navigate(browserDestination(location.pathname + location.search + location.hash), { replace: true, state: { promotionContinuation: true } })
    }} />
  }
  if (!token && location.state?.promotionContinuation) {
    return <Navigate to="/login" replace state={{ promotionReturn: location.pathname + location.search + location.hash }} />
  }
  return <RequireAuth><ProjectDetailPage /></RequireAuth>
}

/** Preserve legacy email/mobile detail URLs. */
export function RedirectWithId({ to }: { to: string }) {
  const { id } = useParams()
  return <Navigate to={`${to}/${id}`} replace />
}
