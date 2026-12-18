import { useQuery } from '@tanstack/react-query'
import { authApi } from '@/api/auth'

/**
 * `ibercivisAccountOnly` is true when the API accepts no sign-in but the Ibercivis account. It is
 * undefined until the API answers, so a page can wait before it shows the other ways in.
 */
export function useSignInOptions() {
  const { data } = useQuery({ queryKey: ['sign-in-options'], queryFn: authApi.getSignInOptions })
  return { ibercivisAccountOnly: data }
}
