import { useQuery } from '@tanstack/react-query'
import { authApi } from '@/api/auth'

/**
 * `ibercivisAccountOnly` is true when the API accepts no sign-in but the Ibercivis account. It is
 * undefined until the API answers. A page waits for the answer before it shows a password or
 * registration form, because with the setting on the API refuses a form sent before that.
 * `unreachable` is true when the API gave no answer, and `askAgain` asks it again.
 */
export function useSignInOptions() {
  const { data, isError, refetch } = useQuery({ queryKey: ['sign-in-options'], queryFn: authApi.getSignInOptions })
  return { ibercivisAccountOnly: data, unreachable: isError, askAgain: () => void refetch() }
}
