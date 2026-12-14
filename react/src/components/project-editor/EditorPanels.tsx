import type { ElementType, ReactNode } from 'react'
import { useForm } from 'react-hook-form'
import DOMPurify from 'dompurify'
import { CheckCircleIcon, InfoIcon, EyeIcon, WarningCircleIcon } from '@phosphor-icons/react'
import { ObservationField } from '@/components/observation-form/fields'
import { resolveLocalized } from '@/lib/utils'
import type { ObservationQuestion } from '@/types'
import type { Check } from './validation'

export function EditorSection({
  title,
  description,
  icon: Icon,
  children,
  intro = false,
  id,
}: {
  title: string
  description?: string
  icon?: ElementType
  children?: ReactNode
  intro?: boolean
  id?: string
}) {
  return (
    <section id={id} className={intro ? 'editor-intro' : 'editor-panel'}>
      <div className="editor-panel-heading">
        {Icon && (
          <span className="editor-icon">
            <Icon size={22} />
          </span>
        )}
        <div>
          <h2>{title}</h2>
          {description && <p>{description}</p>}
        </div>
      </div>
      {children}
    </section>
  )
}

export function PreviewPanel({
  title = 'Vista previa',
  children,
}: {
  title?: string
  children: ReactNode
}) {
  return (
    <EditorSection
      title={title}
      description="Vista previa de los cambios, todavía sin publicar."
      icon={EyeIcon}
    >
      <div className="editor-preview-content">{children}</div>
    </EditorSection>
  )
}

export function PublishChecklist({
  checks,
  onSelect,
}: {
  checks: Check[]
  onSelect: (check: Check) => void
}) {
  const ready = checks.every((check) => check.complete)
  return (
    <EditorSection
      title="Antes de publicar"
      description="Requisitos y comprobaciones del proyecto."
      icon={CheckCircleIcon}
    >
      <ul className="editor-checks">
        {checks.map((check, index) => (
          <li key={`${check.id}-${index}`}>
            <button
              type="button"
              onClick={() => onSelect(check)}
              className={check.complete ? 'complete' : 'pending'}
            >
              {check.complete ? <CheckCircleIcon size={21} /> : <WarningCircleIcon size={21} />}
              <span>{check.label}</span>
            </button>
          </li>
        ))}
      </ul>
      <div className={`editor-readiness ${ready ? 'ready' : ''}`}>
        <InfoIcon size={21} />
        <div>
          <strong>
            {ready ? 'Comprobaciones completas' : 'Completa los requisitos pendientes'}
          </strong>
          <p>
            {ready
              ? 'El servidor comprobará los requisitos al publicar.'
              : 'Pulsa un requisito para ir a su sección.'}
          </p>
        </div>
      </div>
    </EditorSection>
  )
}

export function SafeContent({ html, className = '' }: { html: string; className?: string }) {
  return (
    <div
      className={`editor-rich-preview ${className}`}
      dangerouslySetInnerHTML={{ __html: DOMPurify.sanitize(html) }}
    />
  )
}

/** Uses the participant's actual field renderers. No submission or observation endpoint. */
export function FormPreview({
  questions,
  lang,
}: {
  questions: ObservationQuestion[]
  lang: string
}) {
  const { register, control } = useForm<Record<string, unknown>>()
  return (
    <div className="editor-form-preview">
      {questions.length === 0 ? (
        <p>Añade una pregunta para previsualizar el formulario.</p>
      ) : (
        questions.map((q) => (
          <div className="editor-preview-question" key={q.id}>
            <label>
              {resolveLocalized(q.question_text, lang) || 'Pregunta sin título'}
              {q.mandatory && <span className="text-destructive-text"> *</span>}
            </label>
            {q.question_help && <SafeContent html={resolveLocalized(q.question_help, lang)} />}
            {(q.answer_type as string) === 'AUDIO' ? (
              <p className="editor-note">
                Audio: la captura de audio todavía no está disponible en la web.
              </p>
            ) : (
              <ObservationField
                questionId={String(q.id)}
                answerType={q.answer_type}
                choices={q.choices}
                allowOther={q.allow_other}
                required={false}
                lang={lang}
                control={control}
                register={register}
              />
            )}
          </div>
        ))
      )}
    </div>
  )
}
