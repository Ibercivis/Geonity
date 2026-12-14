import { useQuery } from '@tanstack/react-query'
import { useAuthStore } from '@/store/auth'
import { useTranslationLang } from './use-translation-lang'
import { allApiRows } from '@/api/collection'
import type { Project } from '@/types'

/** Every published project, shared by Explore and the search autocomplete (single request, cached). */
export function useAllProjects() {
  const user = useAuthStore((s) => s.user)
  const token = useAuthStore((s) => s.token)
  const lang = useTranslationLang()
  const queryKey = ['explore', 'all', user?.pk ?? 'guest', lang] as const
  return {
    ...useQuery({
      queryKey,
      queryFn: () => allApiRows<Project>('/project/'),
      enabled: !token || !!user,
    }),
    queryKey,
  }
}
