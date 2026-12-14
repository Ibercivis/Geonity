import { useEffect, useRef, useState } from 'react'
import { ProjectTopicLink, ProjectTopicOverflow } from '@/components/main/ProjectTopics'
import type { ProjectTopic } from '@/components/main/project-content'

/** Complete labels only: measure the rendered chips, including the overflow
 * counter, rather than guessing widths from character counts or project names. */
export function HomeTopicChips({ labels, topics }: { labels: string[]; topics?: ProjectTopic[] }) {
  const row = useRef<HTMLDivElement>(null)
  const measurement = useRef<HTMLDivElement>(null)
  const [fit, setFit] = useState<{ labels: string[]; count: number } | null>(null)
  const count = fit?.labels === labels ? fit.count : 0

  useEffect(() => {
    const element = row.current
    const ruler = measurement.current
    if (!element || !ruler) return
    let alive = true
    const measure = () => {
      if (!alive) return
      const widths = [...ruler.querySelectorAll<HTMLElement>('[data-topic-measure]')].map(
        (chip) => chip.getBoundingClientRect().width,
      )
      const gap = parseFloat(getComputedStyle(element).columnGap) || 0
      let shown = Math.min(2, labels.length)
      for (; shown > 0; shown--) {
        const hidden = labels.length - shown
        const overflow = hidden
          ? (ruler
              .querySelector<HTMLElement>(`[data-more-count="${hidden}"]`)
              ?.getBoundingClientRect().width ?? Infinity)
          : 0
        const occupied =
          widths.slice(0, shown).reduce((sum, width) => sum + width, 0) +
          overflow +
          Math.max(0, shown + (hidden ? 1 : 0) - 1) * gap
        // A fractional pixel of breathing room avoids clipping at browser zoom.
        if (occupied <= element.clientWidth - 1) break
      }
      setFit((previous) =>
        previous?.labels === labels && previous.count === shown
          ? previous
          : { labels, count: shown },
      )
    }
    const observer = new ResizeObserver(measure)
    observer.observe(element)
    observer.observe(ruler)
    void document.fonts.ready.then(measure)
    document.fonts.addEventListener('loadingdone', measure)
    return () => {
      alive = false
      observer.disconnect()
      document.fonts.removeEventListener('loadingdone', measure)
    }
  }, [labels])

  if (!labels.length) return null
  const hidden = labels.slice(count)
  const counters = [
    ...new Set([labels.length, labels.length - 1, labels.length - 2].filter((n) => n > 0)),
  ]
  return (
    <div
      ref={row}
      className="main-cover-badges main-home-topic-row"
      style={{ flexWrap: 'nowrap', overflow: 'hidden' }}
      data-topic-ready={fit?.labels === labels}
    >
      {labels.slice(0, count).map((label, index) => (
        <span key={topics?.[index]?.id ?? index} data-topic-visible style={{ flexShrink: 0 }}><ProjectTopicLink topic={topics?.[index] ?? { id: null, label }} className="main-topic main-topic--overlay" /></span>
      ))}
      {hidden.length > 0 && (
        <span data-topic-overflow style={{ flexShrink: 0 }}><ProjectTopicOverflow topics={topics?.slice(count) ?? hidden.map(label => ({ id: null, label }))} className="main-topic main-topic--overlay" /></span>
      )}
      <div
        ref={measurement}
        className="main-home-topic-ruler"
        aria-hidden="true"
        style={{
          // The ruler must never become visible if page styles are absent or reloaded.
          position: 'absolute',
          visibility: 'hidden',
          opacity: 0,
          pointerEvents: 'none',
          display: 'flex',
          width: 'max-content',
          gap: 'inherit',
          top: 0,
          left: 0,
        }}
      >
        {labels.slice(0, 2).map((label, index) => (
          <span key={index} data-topic-measure className="main-topic main-topic--overlay">
            {label}
          </span>
        ))}
        {counters.map((n) => (
          <span key={n} data-more-count={n} className="main-topic main-topic--overlay">
            +{n}
          </span>
        ))}
      </div>
    </div>
  )
}
