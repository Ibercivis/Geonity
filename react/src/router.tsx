import { HomePromotionGate } from '@/components/shared/HomePromotionGate'
import { createBrowserRouter, Navigate } from 'react-router-dom'
import { AppLayout } from '@/components/shared/AppLayout'
import { LoginPage } from '@/pages/LoginPage'
import { RegisterPage } from '@/pages/RegisterPage'
import { ForgotPasswordPage } from '@/pages/ForgotPasswordPage'
import { ManagePage } from '@/pages/ManagePage'
import { ActivityPage } from '@/pages/ActivityPage'
import { HomePage } from '@/pages/HomePage'
import { ExplorePage } from '@/pages/ExplorePage'
import { RequireAuth, ProjectEntryRoute, RedirectWithId } from '@/components/shared/RouteAccess'
import { AddObservationPage } from '@/pages/AddObservationPage'
import { InvitationsPage } from '@/pages/InvitationsPage'
import { DeleteAccountPage } from '@/pages/DeleteAccountPage'
import { PrivacyPolicyPage } from '@/pages/PrivacyPolicyPage'
import { TermsOfUsePage } from '@/pages/TermsOfUsePage'
import { AboutPage } from '@/pages/AboutPage'
import { PublicMapPage } from '@/pages/PublicMapPage'
import { ContributePageLazy } from '@/pages/ContributePageLazy'
import { RouteErrorPage } from '@/pages/RouteErrorPage'
import { ProjectStatsPageLazy, MyStatsPageLazy, PlatformStatsPageLazy } from '@/pages/StatsPagesLazy'

// These routes own the rich-text/project editors. React Router keeps the
// current screen mounted while their modules load during SPA navigation.
async function projectFormRoute() {
  const { ProjectFormPage } = await import('@/pages/ProjectFormPage')
  return { element: <RequireAuth><ProjectFormPage /></RequireAuth> }
}

export const router = createBrowserRouter([
  {
    path: '/map/:id',
    element: <PublicMapPage />,
  },
  {
    path: '/contribute/:token',
    element: <ContributePageLazy />,
    errorElement: <RouteErrorPage />,
  },
  {
    path: '/login',
    element: <LoginPage />,
  },
  {
    path: '/register',
    element: <RegisterPage />,
  },
  {
    path: '/forgot-password',
    element: <ForgotPasswordPage />,
  },
  {
    path: '/',
    element: <AppLayout />,
    errorElement: <RouteErrorPage />,
    children: [
      // Public — accessible with or without auth
      { path: 'privacy-policy', element: <PrivacyPolicyPage /> },
      { path: 'terms-of-use', element: <TermsOfUsePage /> },
      // The server's notification and digest emails link to /project/:id and /organization/:id
      { path: 'project/:id', element: <RedirectWithId to="/projects" /> },
      { path: 'organization/:id', element: <RedirectWithId to="/organizations" /> },
      // The mobile app links to /terms
      { path: 'terms', element: <Navigate to="/terms-of-use" replace /> },
      { path: 'delete-account', element: <DeleteAccountPage /> },
      { path: 'about', element: <AboutPage /> },
      // Protected
      { index: true, element: <HomePromotionGate><RequireAuth><HomePage /></RequireAuth></HomePromotionGate> },
      { path: 'explorar', element: <RequireAuth><ExplorePage /></RequireAuth> },
      { path: 'gestionar', element: <RequireAuth><ManagePage /></RequireAuth> },
      { path: 'gestionar/actividad', element: <RequireAuth><ActivityPage /></RequireAuth> },
      { path: 'projects/new', lazy: projectFormRoute },
      { path: 'projects/:id', element: <ProjectEntryRoute /> },
      { path: 'projects/:id/edit', lazy: projectFormRoute },
      { path: 'projects/:id/observations/new', element: <RequireAuth><AddObservationPage /></RequireAuth> },
      { path: 'projects/:id/stats', element: <RequireAuth><ProjectStatsPageLazy /></RequireAuth> },
      { path: 'stats', element: <RequireAuth><MyStatsPageLazy /></RequireAuth> },
      { path: 'admin/stats', element: <RequireAuth><PlatformStatsPageLazy /></RequireAuth> },
      { path: 'organizations', lazy: async () => {
        const { OrganizationsPage } = await import('@/pages/OrganizationsPage')
        return { element: <RequireAuth><OrganizationsPage /></RequireAuth> }
      } },
      { path: 'organizations/:id', lazy: async () => {
        const { OrgDetailPage } = await import('@/pages/OrgDetailPage')
        return { element: <RequireAuth><OrgDetailPage /></RequireAuth> }
      } },
      { path: 'profile', lazy: async () => {
        const { ProfilePage } = await import('@/pages/ProfilePage')
        return { element: <RequireAuth><ProfilePage /></RequireAuth> }
      } },
      { path: 'invitations', element: <RequireAuth><InvitationsPage /></RequireAuth> },
    ],
  },
  {
    path: '*',
    element: <Navigate to="/" replace />,
  },
])
