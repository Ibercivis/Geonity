import { useEffect } from 'react'
import { useEditor, EditorContent } from '@tiptap/react'
import StarterKit from '@tiptap/starter-kit'
import { Bold, List, ListOrdered } from 'lucide-react'
import { cn } from '@/lib/utils'

interface Props {
  id?: string
  ariaLabel?: string
  value: string
  onChange: (value: string) => void
  placeholder?: string
  className?: string
  rows?: number
}

function ToolbarButton({
  onClick,
  active,
  children,
  label,
}: {
  onClick: () => void
  active?: boolean
  children: React.ReactNode
  label: string
}) {
  return (
    <button
      type="button"
      aria-label={label}
      title={label}
      onMouseDown={(e) => {
        e.preventDefault()
        onClick()
      }}
      className={cn(
        'p-1.5 rounded hover:bg-accent hover:text-accent-foreground transition-colors',
        active && 'bg-accent text-accent-foreground',
      )}
    >
      {children}
    </button>
  )
}

export function RichTextEditor({
  value,
  onChange,
  placeholder,
  className,
  rows = 4,
  id,
  ariaLabel,
}: Props) {
  const editor = useEditor({
    extensions: [StarterKit],
    content: value,
    onUpdate: ({ editor }) => {
      const html = editor.isEmpty ? '' : editor.getHTML()
      onChange(html)
    },
    editorProps: {
      attributes: {
        ...(id ? { id } : {}),
        ...(ariaLabel ? { 'aria-label': ariaLabel } : {}),
        role: 'textbox',
        'aria-multiline': 'true',
        class: 'outline-none min-h-[var(--editor-min-h)] prose prose-sm max-w-none',
        'data-placeholder': placeholder ?? '',
      },
    },
  })

  // Sync when value changes externally (async data load)
  useEffect(() => {
    if (!editor) return
    const current = editor.isEmpty ? '' : editor.getHTML()
    if (value !== current) {
      editor.commands.setContent(value || '', { emitUpdate: false })
    }
  }, [value, editor])

  const minH = `${rows * 1.5}rem`

  return (
    <div
      className={cn(
        'geonity-field rounded-md border bg-transparent text-sm',
        className,
      )}
      style={{ '--editor-min-h': minH } as React.CSSProperties}
    >
      {/* Toolbar */}
      <div className="flex items-center gap-0.5 border-b px-2 py-1">
        <ToolbarButton
          label="Negrita"
          onClick={() => editor?.chain().focus().toggleBold().run()}
          active={editor?.isActive('bold')}
        >
          <Bold className="h-3.5 w-3.5" />
        </ToolbarButton>
        <ToolbarButton
          label="Lista con viñetas"
          onClick={() => editor?.chain().focus().toggleBulletList().run()}
          active={editor?.isActive('bulletList')}
        >
          <List className="h-3.5 w-3.5" />
        </ToolbarButton>
        <ToolbarButton
          label="Lista numerada"
          onClick={() => editor?.chain().focus().toggleOrderedList().run()}
          active={editor?.isActive('orderedList')}
        >
          <ListOrdered className="h-3.5 w-3.5" />
        </ToolbarButton>
      </div>

      {/* Editor area */}
      <div className="px-3 py-2">
        <EditorContent editor={editor} />
      </div>

      {/* Placeholder style */}
      <style>{`
        .tiptap.prose {
          --tw-prose-body: currentColor;
          --tw-prose-headings: currentColor;
          --tw-prose-lead: currentColor;
          --tw-prose-bold: currentColor;
          --tw-prose-quotes: currentColor;
          --tw-prose-code: currentColor;
          --tw-prose-links: hsl(var(--primary));
          --tw-prose-captions: hsl(var(--muted-foreground));
          --tw-prose-counters: hsl(var(--muted-foreground));
          --tw-prose-bullets: hsl(var(--muted-foreground));
        }
        .tiptap p.is-editor-empty:first-child::before {
          content: attr(data-placeholder);
          float: left;
          color: hsl(var(--muted-foreground));
          pointer-events: none;
          height: 0;
        }
      `}</style>
    </div>
  )
}
