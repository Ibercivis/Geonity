import { useMemo } from 'react'
import { useQuery } from '@tanstack/react-query'
import { orgsApi } from '@/api/organizations'
import { buildOrgStats } from '@/api/orgExplore'
import { useAllProjects } from '@/hooks/use-all-projects'
import { allApiRows } from '@/api/collection'
import { useAuthStore } from '@/store/auth'
import { useTranslationLang } from './use-translation-lang'
import type { Organization } from '@/types'

/** Organizations, their types and per-organization project counters (derived from the project list). */
export function useOrgsData() {
  const user = useAuthStore((s) => s.user)
  const lang = useTranslationLang()
  const orgs = useQuery({
    queryKey: ['organizations', 'all', user?.pk, lang],
    queryFn: () => allApiRows<Organization>('/organization/'),
    enabled: !!user,
  })
  const types = useQuery({
    queryKey: ['organization-types', lang],
    queryFn: orgsApi.types,
    staleTime: 5 * 60_000,
  })
  const projects = useAllProjects()
  const stats = useMemo(() => buildOrgStats(projects.data ?? []), [projects.data])
  return { orgs, types, projects, stats }
}
