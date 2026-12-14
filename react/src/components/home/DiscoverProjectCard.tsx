import type { Project } from '@/types'
import { ProjectCard } from '@/components/main/ProjectCard'
export function DiscoverProjectCard({ project }: { project: Project }) {
  return <ProjectCard project={project} compact />
}
