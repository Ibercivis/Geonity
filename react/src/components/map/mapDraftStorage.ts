import { readMapConfiguration, type MapConfiguration } from './mapConfiguration.ts'

function key(projectId: number | null, userId: number) {
  return `geonity:map-draft:v1:${userId}:${projectId ?? 'new'}`
}
export function loadMapDraft(projectId: number | null, userId?: number): MapConfiguration | null {
  if (!userId) return null
  try { return readMapConfiguration(JSON.parse(localStorage.getItem(key(projectId, userId)) ?? 'null')) }
  catch { return null }
}
export function saveMapDraft(projectId: number | null, userId: number, configuration: MapConfiguration): void {
  localStorage.setItem(key(projectId, userId), JSON.stringify(configuration))
}
