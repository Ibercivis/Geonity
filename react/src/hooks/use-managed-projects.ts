import { useQuery } from '@tanstack/react-query'
import { loadManagedCatalog } from '@/api/manage'
import { useAuthStore } from '@/store/auth'
import { useTranslationLang } from './use-translation-lang'
export function useManagedProjects() {
  const user = useAuthStore((s) => s.user)
  const lang = useTranslationLang()
  return useQuery({
    queryKey: ['manage', 'catalog', user?.pk, lang],
    queryFn: loadManagedCatalog,
    enabled: !!user,
  })
}
