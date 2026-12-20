import AppShell from '@/features/app/AppShell'
import { GoogleAuthCallbackPage } from '@/features/auth/components/GoogleAuthCallbackPage'
import { IbercivisAccountCallbackPage } from '@/features/auth/components/IbercivisAccountCallbackPage'
import { getGoogleCallbackPath } from '@/features/auth/google'
import { IBERCIVIS_ACCOUNT_CALLBACK_PATH } from '@/features/auth/ibercivis-account'

function normalizePathname(pathname: string): string {
	if (!pathname) return '/'
	return pathname.endsWith('/') && pathname !== '/' ? pathname.slice(0, -1) : pathname
}

export default function App() {
	const pathname = typeof window === 'undefined' ? '/' : window.location.pathname
	const callbackPath = normalizePathname(getGoogleCallbackPath())

	if (normalizePathname(pathname) === callbackPath) {
		return <GoogleAuthCallbackPage />
	}

	if (normalizePathname(pathname) === IBERCIVIS_ACCOUNT_CALLBACK_PATH) {
		return <IbercivisAccountCallbackPage />
	}

	return <AppShell />
}
