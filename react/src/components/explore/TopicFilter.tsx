import { useId, useMemo, useState } from 'react'
import * as Popover from '@radix-ui/react-popover'
import { useTranslation } from 'react-i18next'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Checkbox } from '@/components/ui/checkbox'
import { Tag, ChevronDown } from '@/components/main/icons'
import { normalize } from '@/api/explore'
import type { Topic } from '@/types'

/** Existing Radix popover + labelled checkboxes: filter options locally, never fetch projects. */
export function TopicFilter({ topics, selected, onChange }: { topics: Topic[]; selected: string[]; onChange: (ids: string[]) => void }) {
  const { t } = useTranslation()
  const id = useId()
  const [query, setQuery] = useState('')
  const options = useMemo(() => topics.filter(topic => normalize(topic.topic).includes(normalize(query))), [topics, query])
  return <Popover.Root onOpenChange={open => { if (!open) setQuery('') }}>
    <Popover.Trigger asChild>
      <Button variant="outline" className="main-filter-select" data-active={selected.length > 0} aria-label={t('exploreFilterTopic')}>
        <Tag className="h-4 w-4" aria-hidden />
        <span>{t('exploreFilterTopic')}{selected.length > 0 ? ` (${selected.length})` : ''}</span>
        <ChevronDown className="h-4 w-4 opacity-50" aria-hidden />
      </Button>
    </Popover.Trigger>
    <Popover.Portal>
      <Popover.Content align="start" sideOffset={8} collisionPadding={12} aria-label={t('exploreFilterTopic')} className="explore-topic-popover z-50 flex flex-col gap-3 rounded-xl border border-border bg-popover p-3 text-popover-foreground shadow-md">
        <Input aria-label={t('exploreTopicSearch')} placeholder={t('exploreTopicSearch')} value={query} onChange={event => setQuery(event.target.value)} />
        <div className="min-h-0 overflow-y-auto overscroll-contain" role="group" aria-label={t('exploreTopicOptions')}>
          {options.length ? options.map(topic => <label key={topic.id} htmlFor={`${id}-${topic.id}`} className="flex min-h-11 cursor-pointer items-center gap-3 rounded-md px-2 py-2 text-sm hover:bg-accent has-[:focus-visible]:outline has-[:focus-visible]:outline-2 has-[:focus-visible]:outline-ring">
            <Checkbox id={`${id}-${topic.id}`} checked={selected.includes(String(topic.id))} onCheckedChange={checked => onChange(checked === true ? [...selected, String(topic.id)] : selected.filter(value => value !== String(topic.id)))} />
            <span className="min-w-0 break-words">{topic.topic}</span>
          </label>) : <p role="status" className="px-2 py-3 text-sm text-muted-foreground">{t('exploreTopicEmpty')}</p>}
        </div>
        <Button variant="ghost" className="min-h-11 whitespace-normal" disabled={!selected.length} onClick={() => onChange([])}>{t('exploreTopicClear')}</Button>
      </Popover.Content>
    </Popover.Portal>
  </Popover.Root>
}
