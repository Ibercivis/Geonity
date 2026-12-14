import { NewProjectStart } from '@/components/project-editor/NewProjectStart'
import React, { useState, useEffect, useRef } from 'react'
import { useNavigate, useParams, useBlocker } from 'react-router-dom'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { useTranslation } from 'react-i18next'
import {
  ArrowLeftIcon as ArrowLeft,
  FloppyDiskIcon as Save,
  LockSimpleIcon as Lock,
  GlobeIcon as Globe,
  MapPinIcon as MapPin,
  PlusIcon as Plus,
  TrashIcon as Trash2,
  DotsSixVerticalIcon as GripVertical,
  DownloadSimpleIcon as Download,
  UploadSimpleIcon as Upload,
  XIcon as X,
  TextTIcon as Type,
  HashIcon as Hash,
  CalendarIcon as Calendar,
  ImageIcon as Image,
  FileIcon as File,
  CaretDownIcon as ChevronDown,
  CheckSquareIcon as CheckSquare,
  QrCodeIcon as QrCode,
  ToggleLeftIcon as ToggleLeft,
  CopyIcon as Copy,
  InfoIcon as Info,
  BuildingsIcon as Building2,
  GearIcon as Settings,
  ListBulletsIcon as ListBullets,
  CheckCircleIcon as CheckCircle,
  DotsThreeVerticalIcon as More,
  ArrowUpIcon as ArrowUp,
  ArrowDownIcon as ArrowDown,
  MapTrifoldIcon as MapIcon,
  DeviceMobileIcon as DeviceMobile,
  DatabaseIcon as Database,
  EnvelopeIcon as Mail,
  ArchiveIcon as Archive,
} from '@phosphor-icons/react'
import {
  DndContext,
  closestCenter,
  PointerSensor,
  useSensor,
  useSensors,
  type DragEndEvent,
} from '@dnd-kit/core'
import {
  SortableContext,
  useSortable,
  verticalListSortingStrategy,
  arrayMove,
} from '@dnd-kit/sortable'
import { CSS } from '@dnd-kit/utilities'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Switch } from '@/components/ui/switch'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select'
import { Card } from '@/components/ui/card'

import {
  Dialog,
  DialogContent,
  DialogTitle,
  DialogDescription,
  DialogFooter,
} from '@/components/ui/dialog'
import {
  DropdownMenu,
  DropdownMenuTrigger,
  DropdownMenuContent,
  DropdownMenuItem,
} from '@/components/ui/dropdown-menu'
import {
  EditorSection,
  PreviewPanel,
  PublishChecklist,
  FormPreview,
  SafeContent,
} from '@/components/project-editor/EditorPanels'
import {
  publicationChecks,
  apiErrorText,
  parseLocalized,
  type Check,
} from '@/components/project-editor/validation'
import '@/components/project-editor/editor.css'
import { CoverCropDialog } from '@/components/ui/cover-crop-dialog'
import { LocalizedField } from '@/components/ui/localized-field'
import { LOCALIZED_LANGS, type LocalizedLang } from '@/lib/languages'
import { CountrySelect } from '@/components/ui/country-select'
import { AnonymousQrBlock } from '@/components/project/AnonymousQrBlock'
import { MapConfigurationEditor } from '@/components/map/MapConfigurationEditor'
import { canUseScientificField, type MapVariable } from '@/components/map/mapConfiguration'
import { projectsApi } from '@/api/projects'
import { config } from '@/config/env'
import { orgsApi } from '@/api/organizations'
import { resolveLocalized, mediaUrl } from '@/lib/utils'
import { toast } from '@/hooks/use-toast'
import { useTranslationLang } from '@/hooks/use-translation-lang'
import type { AnswerType } from '@/types'
import { normalizeChoices } from '@/components/observation-form/normalize-choices'

const FIELD_TYPE_ICON: Record<string, React.ElementType> = {
  STR: Type,
  NUM: Hash,
  INT: Hash,
  FLOAT: Hash,
  DATE: Calendar,
  CHOICE: ListBullets,
  MCHOICE: CheckSquare,
  IMG: Image,
  IMAGE: Image,
  FILE: File,
  QR: QrCode,
  BARCODE: QrCode,
  BOOL: ToggleLeft,
}

const FIELD_TYPES: { value: AnswerType; label: string; icon: React.ElementType }[] = [
  { value: 'STR', label: 'Texto', icon: Type },
  { value: 'NUM', label: 'Número', icon: Hash },
  { value: 'DATE', label: 'Fecha', icon: Calendar },
  { value: 'CHOICE', label: 'Selección única', icon: ListBullets },
  { value: 'MCHOICE', label: 'Selección múltiple', icon: CheckSquare },
  { value: 'IMG', label: 'Imagen', icon: Image },
  { value: 'QR', label: 'QR / Código de barras', icon: QrCode },
]

// ─── Types ────────────────────────────────────────────────────────────────────

interface ChoiceDef {
  id: string
  value: string
  label: Record<string, string>
  autoValue: boolean // true → value is derived from default label
}

function slugify(text: string): string {
  return text
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9\s]/g, '')
    .replace(/\s+/g, '_')
}

interface FieldDef {
  id: string // local React key (UUID)
  serverId?: number // backend question id (present for existing questions)
  question_text: Record<string, string>
  question_help: Record<string, string>
  type: AnswerType
  mandatory: boolean
  allowOther: boolean
  choices: ChoiceDef[]
  order: number
}

interface FormState {
  name: string
  description: Record<string, string>
  cover: File | null
  coverPreview: string | null
  isPrivate: boolean
  rawPassword: string
  privateData: boolean
  isGlobal: boolean
  fuzzy: boolean

  topicIds: number[]
  countries: string[]
  fields: FieldDef[]
  postObservationMessage: Record<string, string>
  showPostMessage: boolean
  organizationIds: number[]
  ended: boolean
  allowedPlatforms: 'all' | 'mobile' | 'web'
  emailOnObservation: boolean
  emailMonthlyStats: boolean
  draft: boolean
  publicMap: boolean
  anonymousContribution: boolean
}

const emptyForm = (): FormState => ({
  name: '',
  description: {},
  cover: null,
  coverPreview: null,
  isPrivate: false,
  rawPassword: '',
  privateData: false,
  isGlobal: true,
  fuzzy: false,

  topicIds: [],
  countries: [],
  fields: [],
  postObservationMessage: {},
  showPostMessage: false,
  organizationIds: [],
  ended: false,
  allowedPlatforms: 'all',
  emailOnObservation: false,
  emailMonthlyStats: true, // backend default: the report only goes out if there was activity
  draft: true,
  publicMap: false,
  anonymousContribution: false,
})

// ─── Page ─────────────────────────────────────────────────────────────────────

export function ProjectFormPage() {
  const { id } = useParams()
  return <ProjectEditor key={id ?? 'new'} />
}

function ProjectEditor() {
  const { id } = useParams<{ id?: string }>()
  const projectId = id ? Number(id) : null
  const isEdit = projectId !== null

  const { t } = useTranslation()
  const navigate = useNavigate()
  const qc = useQueryClient()
  const lang = useTranslationLang()

  const [form, setForm] = useState<FormState>(emptyForm())
  const [activeTab, setActiveTab] = useState('info')
  const [infoLang, setInfoLang] = useState<LocalizedLang>('default')
  const [messageLang, setMessageLang] = useState<LocalizedLang>('default')
  const [mapVisited, setMapVisited] = useState(false)
  const [mapDirty, setMapDirty] = useState(false)
  const [cropSrc, setCropSrc] = useState<string | null>(null)
  const [coverObjectUrl, setCoverObjectUrl] = useState<string | null>(null)
  const coverInputRef = useRef<HTMLInputElement>(null)
  const importRef = useRef<HTMLInputElement>(null)
  const formInitialized = useRef(false)
  const submitLock = useRef(false)
  const allowSavedNavigation = useRef(false)
  const [saveAction, setSaveAction] = useState<'save' | 'exit' | 'publish'>('save')
  const [baseline, setBaseline] = useState(() => JSON.stringify(emptyForm()))
  const [saveError, setSaveError] = useState('')
  const [needsReload, setNeedsReload] = useState(false)
  const [savedOnce, setSavedOnce] = useState(false)
  const [afterSavePath, setAfterSavePath] = useState<string | null>(null)

  const [newStarted, setNewStarted] = useState(isEdit)
  const [confirmAction, setConfirmAction] = useState<{ title: string; run: () => void } | null>(
    null,
  )
  const [orgPicker, setOrgPicker] = useState(false)
  const [orgSearch, setOrgSearch] = useState('')
  const [topicSearch, setTopicSearch] = useState('')
  const [topicsOpen, setTopicsOpen] = useState(false)
  const fingerprint = JSON.stringify({
    ...form,
    cover: form.cover ? [form.cover.name, form.cover.size, form.cover.lastModified] : null,
  })
  const formDirty = fingerprint !== baseline
  const dirty = formDirty || mapDirty
  useEffect(() => {
    if (afterSavePath && !dirty) navigate(afterSavePath, { replace: true })
  }, [afterSavePath, dirty, navigate])
  const blocker = useBlocker(
    ({ currentLocation, nextLocation }) =>
      !allowSavedNavigation.current && dirty && currentLocation.pathname !== nextLocation.pathname,
  )
  useEffect(() => {
    const warn = (event: BeforeUnloadEvent) => {
      if (dirty) {
        event.preventDefault()
        event.returnValue = ''
      }
    }
    window.addEventListener('beforeunload', warn)
    return () => window.removeEventListener('beforeunload', warn)
  }, [dirty])

  const loadFromJson = (file: File) => {
    const reader = new FileReader()
    reader.onload = () => {
      try {
        const json = JSON.parse(reader.result as string)
        const parseLang = parseLocalized

        const questions: FieldDef[] = (json.field_form?.questions ?? []).map(
          (q: Record<string, unknown>, i: number) => ({
            id: crypto.randomUUID(),
            question_text: parseLang(q.question_text),
            question_help: parseLang(q.question_help),
            type: (q.answer_type ?? 'STR') as AnswerType,
            mandatory: Boolean(q.mandatory),
            allowOther: Boolean(q.allow_other),
            order: typeof q.order === 'number' ? q.order : i + 1,
            choices: normalizeChoices(Array.isArray(q.choices) ? q.choices : []).map((choice) => ({
              id: crypto.randomUUID(),
              value: choice.value,
              label: parseLang(choice.label),
              autoValue: false,
            })),
          }),
        )

        setForm((prev) => ({
          ...prev,
          name:
            typeof json.name === 'string' ? json.name : (json.name?.default ?? json.name?.en ?? ''),
          description: parseLang(json.description),
          postObservationMessage: parseLang(json.post_observation_message),
          isPrivate: Boolean(json.is_private),
          draft: prev.draft,
          isGlobal: json.is_global !== undefined ? Boolean(json.is_global) : true,
          fuzzy: Boolean(json.fuzzy),

          topicIds: Array.isArray(json.topic) ? json.topic.filter(Number.isInteger) : [],
          countries: Array.isArray(json.countries) ? json.countries : [],
          fields: structureLocked ? prev.fields : questions,
        }))

        toast({ title: t('formFromJson') })
      } catch {
        toast({ title: t('invalidJson'), variant: 'destructive' })
      }
    }
    reader.readAsText(file)
  }

  const { data: project, isLoading: projectLoading } = useQuery({
    queryKey: ['project-raw', projectId],
    queryFn: () => projectsApi.get(projectId!, true),
    enabled: isEdit,
  })

  const { data: existingFieldForm, isError: fieldFormError } = useQuery({
    queryKey: ['field-form-raw', project?.field_form],
    queryFn: () => projectsApi.getFieldForm(project!.field_form!, 'en'),
    enabled: isEdit && !!project?.field_form,
  })

  const { data: myOrgs = [] } = useQuery({
    queryKey: ['orgs-mine'],
    queryFn: orgsApi.mine,
  })

  const { data: topicsRaw = [] } = useQuery({
    queryKey: ['topics', lang],
    queryFn: () => projectsApi.topics(),
    staleTime: Infinity,
  })
  const topics = Array.isArray(topicsRaw)
    ? topicsRaw
    : (((topicsRaw as { results?: unknown[] }).results ?? []) as { id: number; topic: string }[])

  // Populate form when project loads (edit mode) — only once
  useEffect(() => {
    if (formInitialized.current) return
    if (!project) return
    if (isEdit && project.field_form && !existingFieldForm) return
    formInitialized.current = true
    const parseLang = parseLocalized
    const cover = project.cover
    const coverUrl = !cover
      ? null
      : typeof cover === 'string'
        ? mediaUrl(cover)
        : Array.isArray(cover)
          ? cover.length > 0
            ? mediaUrl(cover[0].image)
            : null
          : mediaUrl((cover as { image: string }).image)

    const projectCountries =
      typeof project.countries === 'string'
        ? JSON.parse(project.countries || '[]')
        : (project.countries ?? [])

    const loaded: FormState = {
      name: typeof project.name === 'string' ? project.name : resolveLocalized(project.name, 'en'),
      description: parseLang(project.description),
      cover: null,
      coverPreview: coverUrl,
      isPrivate: project.is_private,
      rawPassword: '',
      privateData: project.private_data ?? false,
      isGlobal: project.is_global,
      fuzzy: project.fuzzy || project.is_fuzzy || false,

      topicIds: Array.isArray(project.topic) ? project.topic : [project.topic].filter(Boolean),
      countries: projectCountries,
      fields: (existingFieldForm?.questions ?? [])
        .slice()
        .sort((a, b) => (a.order ?? 0) - (b.order ?? 0))
        .map((q, i) => ({
          id: crypto.randomUUID(),
          serverId: q.id,
          question_text: parseLang(q.question_text),
          question_help: parseLang(q.question_help),
          type: q.answer_type,
          mandatory: q.mandatory,
          allowOther: q.allow_other,
          order: q.order ?? i + 1,
          choices: normalizeChoices(q.choices ?? []).map((choice) => ({
            id: crypto.randomUUID(),
            value: choice.value,
            label: parseLang(choice.label),
            autoValue: false,
          })),
        })),
      postObservationMessage: parseLang(project.post_observation_message),
      showPostMessage: project.show_post_message ?? false,
      organizationIds: (project.organizations ?? []).map((o) => (typeof o === 'number' ? o : o.id)),
      ended: project.ended ?? false,
      allowedPlatforms: (project.allowed_platforms as 'all' | 'mobile' | 'web') ?? 'all',
      emailOnObservation: project.email_on_observation ?? false,
      emailMonthlyStats: project.email_monthly_stats ?? true,
      draft: project.draft ?? true,
      publicMap: project.public_map ?? false,
      anonymousContribution: project.anonymous_contribution ?? false,
    }
    // Hydrate a completed remote read once; tab switches never replace local edits.
    // eslint-disable-next-line react-hooks/set-state-in-effect
    setForm(loaded)
    setBaseline(JSON.stringify(loaded))
    setCoverObjectUrl(null)
  }, [project, existingFieldForm, isEdit])

  const structureLocked =
    isEdit &&
    (project?.draft === false || Boolean(project?.published_at) || !!project?.has_observations)
  const canEdit = !isEdit || !!(project?.is_creator || project?.is_admin)

  const [fieldLang, setFieldLang] = useState<LocalizedLang>('default')
  const [selectedFieldId, setSelectedFieldId] = useState<string | null>(null)

  const set = <K extends keyof FormState>(key: K, val: FormState[K]) => {
    if (key === 'fields' && structureLocked) return
    setForm((prev) => ({ ...prev, [key]: val }))
  }

  const setLoc = (field: 'description' | 'postObservationMessage', l: string, val: string) =>
    setForm((prev) => ({ ...prev, [field]: { ...prev[field], [l]: val } }))

  const validateChoices = (): string | null => {
    for (const field of form.fields) {
      if (field.type !== 'CHOICE' && field.type !== 'MCHOICE') continue
      const values = field.choices.map((c) => c.value).filter(Boolean)
      const unique = new Set(values)
      if (unique.size !== values.length) {
        const label = resolveLocalized(field.question_text, lang) || `Field ${field.order}`
        return `"${label}" tiene valores de opciones duplicados`
      }
    }
    return null
  }

  // Submit
  const saveMutation = useMutation({
    mutationFn: async (action: 'save' | 'exit' | 'publish') => {
      if (!canEdit) throw new Error('Sin permisos de edición')
      const publishing = action === 'publish'
      const fd = new FormData()
      fd.append('name', form.name)
      fd.append('description', JSON.stringify(form.description))
      if (!isEdit || form.isPrivate !== project?.is_private || form.rawPassword)
        fd.append('is_private', String(form.isPrivate))
      fd.append('is_global', String(form.isGlobal))
      fd.append('fuzzy', String(form.fuzzy))

      fd.append('private_data', String(form.privateData))
      fd.append('post_observation_message', JSON.stringify(form.postObservationMessage))
      fd.append('show_post_message', String(form.showPostMessage))
      if (form.cover) fd.append('cover', form.cover)
      if (form.isPrivate && form.rawPassword) fd.append('raw_password', form.rawPassword)
      fd.append('topic', JSON.stringify(form.topicIds))
      fd.append('organizations_write', JSON.stringify(form.organizationIds))
      fd.append('ended', String(form.ended))
      fd.append('allowed_platforms', form.allowedPlatforms)
      fd.append('email_on_observation', String(form.emailOnObservation))
      fd.append('email_monthly_stats', String(form.emailMonthlyStats))
      if (publishing || !isEdit) fd.append('draft', String(!publishing))
      fd.append('public_map', String(form.publicMap))
      fd.append('anonymous_contribution', String(form.anonymousContribution && !form.isPrivate))
      if (!form.isGlobal) fd.append('countries', JSON.stringify(form.countries))

      const buildQuestions = () =>
        form.fields.map((f, i) => ({
          ...(existingFieldForm?.questions.find((q) => q.id === f.serverId) ?? {}),
          ...(f.serverId !== undefined ? { id: f.serverId } : {}),
          question_text: f.question_text,
          question_help: Object.keys(f.question_help).length > 0 ? f.question_help : null,
          answer_type: f.type,
          mandatory: f.mandatory,
          order: i + 1,
          allow_other: f.allowOther,
          choices:
            (f.type === 'CHOICE' || f.type === 'MCHOICE') && f.choices.length > 0
              ? f.choices.map((c) => ({ value: c.value, label: c.label }))
              : null,
        }))

      if (isEdit) {
        if (form.cover) {
          // Cover changed: multipart/form-data, field_form as JSON string
          if (!structureLocked && (existingFieldForm || form.fields.length > 0)) {
            fd.append('field_form', JSON.stringify({ questions: buildQuestions() }))
          }
          return projectsApi.update(projectId!, fd)
        } else {
          // No cover change: application/json, field_form as nested object
          const body: Record<string, unknown> = {
            name: form.name,
            description: form.description,
            ...(!isEdit || form.isPrivate !== project?.is_private || form.rawPassword
              ? { is_private: form.isPrivate }
              : {}),
            is_global: form.isGlobal,
            fuzzy: form.fuzzy,
            private_data: form.privateData,
            post_observation_message: form.postObservationMessage,
            show_post_message: form.showPostMessage,
            topic: form.topicIds,
            organizations_write: form.organizationIds,
            ended: form.ended,
            allowed_platforms: form.allowedPlatforms,
            email_on_observation: form.emailOnObservation,
            email_monthly_stats: form.emailMonthlyStats,
            ...(publishing ? { draft: false } : {}),
            public_map: form.publicMap,
            anonymous_contribution: form.anonymousContribution && !form.isPrivate,
          }
          if (!form.isGlobal) body.countries = form.countries
          if (form.isPrivate && form.rawPassword) body.raw_password = form.rawPassword
          if (!structureLocked && (existingFieldForm || form.fields.length > 0))
            body.field_form = { questions: buildQuestions() }
          return projectsApi.update(projectId!, body)
        }
      } else {
        // CREATE: multipart/form-data, field_form as JSON string
        if (form.fields.length > 0) {
          fd.append('field_form', JSON.stringify({ questions: buildQuestions() }))
        }
        return projectsApi.create(fd)
      }
    },
    onSuccess: async (saved, action) => {
      if (action === 'publish' && saved.draft !== false) {
        setSaveError(
          'El servidor no ha confirmado la publicación. El proyecto sigue como borrador; revisa su estado antes de volver a intentarlo.',
        )
        return
      }
      setSaveError('')
      setSavedOnce(true)
      setBaseline(fingerprint)
      if (action === 'publish') setForm((prev) => ({ ...prev, draft: false }))
      toast({ title: action === 'publish' ? 'Proyecto publicado' : t('projectSaved') })
      qc.invalidateQueries({ queryKey: ['projects'] })
      qc.invalidateQueries({ queryKey: ['managed-projects'] })
      qc.invalidateQueries({ queryKey: ['manage'] })
      qc.invalidateQueries({ queryKey: ['home'] })
      if (action === 'exit' || !isEdit) {
        allowSavedNavigation.current = true
        // Allow the confirmed save navigation; the blocker is released below after baseline renders.
        setAfterSavePath(action === 'exit' ? '/gestionar' : `/projects/${saved.id}/edit`)
      } else {
        try {
          const canonical = await projectsApi.get(saved.id, true)
          const canonicalFields = canonical.field_form
            ? await projectsApi.getFieldForm(canonical.field_form)
            : undefined
          formInitialized.current = false
          if (canonicalFields)
            qc.setQueryData(['field-form-raw', canonical.field_form], canonicalFields)
          qc.setQueryData(['project-raw', projectId], canonical)
        } catch {
          setNeedsReload(true)
          setSaveError(
            'El servidor ha confirmado el guardado, pero no se ha podido recargar. Reabre el editor antes de seguir modificando preguntas.',
          )
        }
      }
    },
    onError: (error) => {
      setSaveError(apiErrorText(error))
      toast({ title: 'Error al guardar', description: apiErrorText(error), variant: 'destructive' })
    },
    onSettled: () => {
      submitLock.current = false
    },
  })

  // Field builder helpers
  const addField = (type: AnswerType = 'STR') => {
    const id = crypto.randomUUID()
    setSelectedFieldId(id)
    set('fields', [
      ...form.fields,
      {
        id,
        question_text: {},
        question_help: {},
        type,
        mandatory: false,
        allowOther: false,
        choices: [],
        order: form.fields.length + 1,
      },
    ])
  }

  const updateField = (fid: string, patch: Partial<FieldDef>) =>
    set(
      'fields',
      form.fields.map((f) => (f.id === fid ? { ...f, ...patch } : f)),
    )

  const removeField = (fid: string) =>
    setConfirmAction({
      title: '¿Eliminar esta pregunta y sus traducciones?',
      run: () =>
        set(
          'fields',
          form.fields.filter((f) => f.id !== fid),
        ),
    })

  const addChoiceWithLabel = (fid: string, lang: string, label: string) => {
    if (!label.trim()) return
    const field = form.fields.find((f) => f.id === fid)!
    const newLabel = { [lang]: label.trim() }
    const base = lang === 'default' ? slugify(label.trim()) : slugify(label.trim())
    const otherValues = field.choices.map((x) => x.value)
    let candidate = base
    let n = 2
    while (otherValues.includes(candidate)) candidate = `${base}_${n++}`
    updateField(fid, {
      choices: [
        ...field.choices,
        { id: crypto.randomUUID(), value: candidate, label: newLabel, autoValue: false },
      ],
    })
  }

  const updateChoice = (fid: string, cid: string, lang: string, val: string) => {
    const field = form.fields.find((f) => f.id === fid)!
    updateField(fid, {
      choices: field.choices.map((c) => {
        if (c.id !== cid) return c
        const newLabel = { ...c.label, [lang]: val }
        if (!c.autoValue || lang !== 'default') return { ...c, label: newLabel }
        const base = slugify(val)
        const otherValues = field.choices.filter((x) => x.id !== cid).map((x) => x.value)
        let candidate = base
        let n = 2
        while (otherValues.includes(candidate)) candidate = `${base}_${n++}`
        return { ...c, label: newLabel, value: candidate }
      }),
    })
  }

  const removeChoice = (fid: string, cid: string) => {
    const field = form.fields.find((f) => f.id === fid)!
    updateField(fid, { choices: field.choices.filter((c) => c.id !== cid) })
  }

  const sensors = useSensors(useSensor(PointerSensor, { activationConstraint: { distance: 5 } }))

  const handleDragEnd = (event: DragEndEvent) => {
    const { active, over } = event
    if (!over || active.id === over.id) return
    const oldIndex = form.fields.findIndex((f) => f.id === active.id)
    const newIndex = form.fields.findIndex((f) => f.id === over.id)
    set('fields', arrayMove(form.fields, oldIndex, newIndex))
  }

  const previewName = form.name || 'Nombre del proyecto'
  const previewCover = coverObjectUrl ?? form.coverPreview

  useEffect(
    () => () => {
      if (coverObjectUrl) URL.revokeObjectURL(coverObjectUrl)
    },
    [coverObjectUrl],
  )
  const handleCropConfirm = (file: File) => {
    setCoverObjectUrl(URL.createObjectURL(file))
    set('cover', file)
    setCropSrc(null)
    if (coverInputRef.current) coverInputRef.current.value = ''
  }

  const projectOrgs = (project?.organizations ?? []) as {
    id: number
    principalName?: string
    name?: string
    logo?: string | null
  }[]
  const mergedOrgs = [...myOrgs, ...projectOrgs.filter((po) => !myOrgs.some((o) => o.id === po.id))]

  const checks = publicationChecks(form, project?.is_private)
  const selectedField = form.fields.find((field) => field.id === selectedFieldId) ?? form.fields[0]
  const previewQuestions = form.fields.map((field, index) => ({
    id: index + 1,
    question_text: field.question_text,
    question_help: field.question_help,
    answer_type: field.type,
    mandatory: field.mandatory,
    allow_other: field.allowOther,
    choices: field.choices.map(({ value, label }) => ({ value, label })),
    order: index + 1,
  }))
  const goToCheck = (check: Check) => {
    setActiveTab(check.tab)
    if (check.fieldId) setSelectedFieldId(check.fieldId)
    requestAnimationFrame(() => {
      const element = document.getElementById(check.id)
      element?.scrollIntoView({ block: 'center', behavior: 'smooth' })
      element?.querySelector<HTMLElement>('input,textarea,[contenteditable],button')?.focus()
    })
  }
  const save = (action: 'save' | 'exit' | 'publish') => {
    if (submitLock.current || saveMutation.isPending || needsReload) return
    if (mapDirty && action !== 'save') {
      setActiveTab('map')
      setSaveError(
        'Guarda o restablece y guarda el borrador local del mapa antes de salir o publicar. Guardar el proyecto no guarda esa configuración en el servidor.',
      )
      return
    }
    if (action === 'publish' && checks.some((check) => !check.complete)) {
      goToCheck(checks.find((check) => !check.complete)!)
      setSaveError('Completa los requisitos pendientes antes de publicar.')
      return
    }
    const error = validateChoices()
    if (error) {
      setSaveError(error)
      setActiveTab('fields')
      return
    }
    setSaveAction(action)
    submitLock.current = true
    saveMutation.mutate(action)
  }
  const moveField = (index: number, delta: number) => {
    if (index + delta < 0 || index + delta >= form.fields.length) return
    set('fields', arrayMove(form.fields, index, index + delta))
  }
  const setting = (
    title: string,
    description: string,
    key:
      | 'isPrivate'
      | 'privateData'
      | 'isGlobal'
      | 'fuzzy'
      | 'ended'
      | 'emailOnObservation'
      | 'emailMonthlyStats'
      | 'publicMap'
      | 'anonymousContribution',
    Icon: React.ElementType,
  ) => (
    <div className="editor-row">
      <Icon className="editor-row-icon" />
      <div className="editor-row-text">
        <label htmlFor={`setting-${key}`} className="editor-row-title">
          {title}
        </label>
        <p>{description}</p>
      </div>
      <Switch
        id={`setting-${key}`}
        checked={form[key]}
        disabled={key === 'anonymousContribution' && form.isPrivate}
        onCheckedChange={(value) => {
          set(key, value)
          if (key === 'isPrivate' && value) set('anonymousContribution', false)
        }}
      />
    </div>
  )
  const confirmDialog = (
    <Dialog
      open={!!confirmAction}
      onOpenChange={(open) => {
        if (!open) setConfirmAction(null)
      }}
    >
      <DialogContent>
        <DialogTitle>{confirmAction?.title}</DialogTitle>
        <DialogDescription>
          Esta acción cambia el contenido del editor. Se aplicará al guardar el proyecto.
        </DialogDescription>
        <DialogFooter>
          <Button variant="outline" onClick={() => setConfirmAction(null)}>
            Cancelar
          </Button>
          <Button
            variant="destructive"
            onClick={() => {
              confirmAction?.run()
              setConfirmAction(null)
            }}
          >
            Confirmar
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
  const exitDialog = (
    <Dialog
      open={blocker.state === 'blocked'}
      onOpenChange={(open) => {
        if (!open && blocker.state === 'blocked') blocker.reset()
      }}
    >
      <DialogContent>
        <DialogTitle>Hay cambios sin guardar</DialogTitle>
        <DialogDescription>
          Guarda el proyecto antes de salir o descarta los cambios de esta edición.
        </DialogDescription>
        <DialogFooter>
          <Button variant="outline" onClick={() => blocker.state === 'blocked' && blocker.reset()}>
            Seguir editando
          </Button>
          <Button
            variant="destructive"
            onClick={() => blocker.state === 'blocked' && blocker.proceed()}
          >
            Salir sin guardar
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )

  if (fieldFormError)
    return (
      <div className="p-8" role="alert">
        No se ha podido cargar el formulario. No se abrirá un editor vacío que pueda sustituir tus
        preguntas.{' '}
        <Button
          onClick={() =>
            qc.invalidateQueries({ queryKey: ['field-form-raw', project?.field_form] })
          }
        >
          Reintentar
        </Button>
      </div>
    )

  if (isEdit && (projectLoading || (!!project?.field_form && !existingFieldForm)))
    return (
      <div className="p-8" role="status">
        {t('loading')}
      </div>
    )
  if (isEdit && (!project || !canEdit))
    return (
      <div className="p-8" role="alert">
        No se puede editar este proyecto. Comprueba tus permisos o vuelve a intentarlo.
        <Button variant="outline" onClick={() => navigate('/gestionar')}>
          Volver a Gestionar
        </Button>
      </div>
    )

  return (
    <div className="project-editor" data-testid="project-editor">
      {!newStarted ? (
        <NewProjectStart name={form.name} onNameChange={value => set('name', value)} onContinue={() => setNewStarted(true)} />
      ) : (
        <>
          <header className="editor-header">
            <div className="editor-toolbar">
              <div className="editor-title">
                <Button
                  variant="ghost"
                  size="icon"
                  aria-label="Volver a Gestionar"
                  onClick={() => navigate('/gestionar')}
                >
                  <ArrowLeft size={21} />
                </Button>
                <div>
                  <div className="editor-title-line">
                    <h1>
                      {isEdit
                        ? `Editar proyecto: ${form.name || '…'}`
                        : `Crear proyecto: ${form.name || '…'}`}
                    </h1>
                    <span className={`editor-badge ${!form.draft ? 'published' : ''}`}>
                      ● {form.draft ? 'Borrador' : 'Publicado'}
                    </span>
                  </div>
                  <p className="editor-status" role="status">
                    {saveMutation.isPending
                      ? 'Guardando…'
                      : saveMutation.isError
                        ? 'Error al guardar'
                        : needsReload
                          ? 'Cambios guardados; recarga pendiente'
                          : mapDirty && !formDirty
                            ? 'Mapa: cambios locales sin guardar'
                            : dirty
                              ? 'Cambios sin guardar'
                              : activeTab === 'map'
                                ? t('mapLocalNotPublished')
                                : savedOnce || isEdit
                                ? 'Cambios guardados en el servidor'
                                : 'Todavía sin guardar en el servidor'}
                  </p>
                </div>
              </div>
              <div className="editor-actions">
                <input
                  ref={importRef}
                  type="file"
                  accept=".json,application/json"
                  hidden
                  onChange={(event) => {
                    const file = event.target.files?.[0]
                    if (file)
                      setConfirmAction({
                        title: '¿Importar el contenido del archivo JSON?',
                        run: () => loadFromJson(file),
                      })
                    event.target.value = ''
                  }}
                />
                <DropdownMenu>
                  <DropdownMenuTrigger asChild>
                    <Button variant="outline" disabled={saveMutation.isPending}><Upload /> JSON <ChevronDown /></Button>
                  </DropdownMenuTrigger>
                  <DropdownMenuContent align="end">
                    <DropdownMenuItem onSelect={() => importRef.current?.click()}><Upload />{t('editorJsonImport')}</DropdownMenuItem>
                      <DropdownMenuItem disabled={!isEdit}
                        onSelect={async () => {
                          try {
                            const blob = await projectsApi.exportJson(projectId!)
                            const url = URL.createObjectURL(blob)
                            const anchor = document.createElement('a')
                            anchor.href = url
                            anchor.download = `project-${projectId}.json`
                            anchor.click()
                            setTimeout(() => URL.revokeObjectURL(url), 1000)
                          } catch (error) {
                            setSaveError(apiErrorText(error))
                          }
                        }}
                      >
                        <Download />
                        {t('editorJsonExport')}
                      </DropdownMenuItem>

                  </DropdownMenuContent>
                </DropdownMenu>
                <Button
                  variant="outline"
                  disabled={saveMutation.isPending || needsReload || !form.name.trim()}
                  onClick={() => save('save')}
                >
                  <Save />
                  {saveMutation.isPending && saveAction === 'save' ? 'Guardando…' : 'Guardar'}
                </Button>
                <Button
                  variant="outline"
                  disabled={saveMutation.isPending || !form.name.trim()}
                  onClick={() => save('exit')}
                >
                  Guardar y salir
                </Button>
                {form.draft && (
                  <Button
                    disabled={saveMutation.isPending || needsReload || !isEdit}
                    onClick={() =>
                      setConfirmAction({
                        title: '¿Revisar y publicar este proyecto?',
                        run: () => save('publish'),
                      })
                    }
                  >
                    <Upload />
                    {saveMutation.isPending && saveAction === 'publish'
                      ? 'Publicando…'
                      : 'Publicar'}
                  </Button>
                )}
              </div>
            </div>
            <div role="tablist" aria-label="Secciones del editor" className="editor-tabs">
              {[
                { id: 'info', label: 'Info del proyecto' },
                { id: 'fields', label: 'Campos de observación' },
                { id: 'map', label: 'Mapa' },
                { id: 'message', label: 'Mensaje de éxito' },
                { id: 'orgs', label: 'Organizaciones' },
                { id: 'settings', label: 'Configuración' },
              ].map((tab, index, tabs) => (
                <button
                  key={tab.id}
                  type="button"
                  role="tab"
                  id={`tab-${tab.id}`}
                  aria-controls="editor-tab-panel"
                  aria-selected={activeTab === tab.id}
                  tabIndex={activeTab === tab.id ? 0 : -1}
                  onClick={() => {
                    setActiveTab(tab.id)
                    if (tab.id === 'map') setMapVisited(true)
                  }}
                  onKeyDown={(event) => {
                    if (['ArrowRight', 'ArrowLeft', 'Home', 'End'].includes(event.key)) {
                      event.preventDefault()
                      const next =
                        event.key === 'Home'
                          ? 0
                          : event.key === 'End'
                            ? tabs.length - 1
                            : (index + (event.key === 'ArrowRight' ? 1 : -1) + tabs.length) %
                              tabs.length
                      setActiveTab(tabs[next].id)
                      if (tabs[next].id === 'map') setMapVisited(true)
                      document.getElementById(`tab-${tabs[next].id}`)?.focus()
                    }
                  }}
                >
                  {tab.label}
                </button>
              ))}
            </div>
          </header>
          <div
            id="editor-tab-panel"
            role="tabpanel"
            aria-labelledby={`tab-${activeTab}`}
            className={`editor-workspace ${activeTab === 'map' ? 'map-tab' : ''}`}
          >
            <fieldset className="editor-main" disabled={saveMutation.isPending || needsReload}>
              {saveError && (
                <div className="editor-error" role="alert">
                  {saveError}
                </div>
              )}
              {activeTab === 'info' && (
                <>
                  <EditorSection
                    intro
                    title="Información del proyecto"
                    description="Define los datos principales de tu proyecto. Serán visibles en el mapa y en la ficha pública."
                    icon={Info}
                  />
                  <div className="editor-panel editor-name-description">
                    <div className="editor-field" id="project-name">
                      <Label htmlFor="project-name-input">Nombre del proyecto *</Label>
                      <Input
                        id="project-name-input"
                        maxLength={200}
                        value={form.name}
                        onChange={(event) => set('name', event.target.value)}
                      />
                      <span className="editor-counter">{form.name.length} / 200</span>
                    </div>
                    <div id="project-description">
                      <LocalizedField
                        label="Descripción *"
                        value={form.description}
                        activeLang={infoLang}
                        onLangChange={setInfoLang}
                        onChange={(l, v) => setLoc('description', l, v)}
                        multiline
                        rows={3}
                      />
                    </div>
                  </div>
                  <EditorSection
                    id="project-cover"
                    title="Imagen de portada"
                    description="Se mostrará en la ficha del proyecto y en los listados."
                    icon={Image}
                  >
                    <div className="editor-cover">
                      <div className="editor-cover-image">
                        {previewCover ? (
                          <>
                            <img src={previewCover} alt="Portada del proyecto" />
                            <button
                              type="button"
                              aria-label={
                                isEdit && form.cover
                                  ? 'Descartar nueva portada'
                                  : 'Eliminar portada'
                              }
                              onClick={() => {
                                if (isEdit && form.coverPreview && !form.cover) {
                                  setSaveError(
                                    'La API actual permite sustituir la portada, pero no eliminar la imagen guardada. Cambia la imagen para reemplazarla.',
                                  )
                                  return
                                }
                                setConfirmAction({
                                  title: '¿Quitar la portada seleccionada?',
                                  run: () => {
                                    set('cover', null)
                                    if (!isEdit) set('coverPreview', null)
                                    setCoverObjectUrl(null)
                                  },
                                })
                              }}
                            >
                              <Trash2 size={18} />
                            </button>
                          </>
                        ) : (
                          <div className="editor-cover-empty">
                            <Image size={32} />
                          </div>
                        )}
                      </div>
                      <div>
                        <Button variant="outline" onClick={() => coverInputRef.current?.click()}>
                          <Upload className="mr-2" size={18} />
                          {previewCover ? 'Cambiar imagen' : 'Añadir imagen'}
                        </Button>
                        <p className="editor-note">
                          Selecciona una imagen y ajusta su encuadre.
                          <br />
                          La validación de formato y tamaño corresponde al servidor.
                        </p>
                      </div>
                    </div>
                    <input
                      ref={coverInputRef}
                      type="file"
                      accept="image/*"
                      hidden
                      onChange={(event) => {
                        const file = event.target.files?.[0]
                        if (!file) return
                        const reader = new FileReader()
                        reader.onload = () => setCropSrc(reader.result as string)
                        reader.readAsDataURL(file)
                      }}
                    />
                  </EditorSection>
                  <EditorSection
                    id="project-topics"
                    title="Temáticas"
                    description="Selecciona las áreas principales con las que se relaciona tu proyecto."
                    icon={ListBullets}
                  >
                    <div className="editor-chips">
                      {form.topicIds.map((id) => (
                        <span key={id} className="editor-chip">
                          {topics.find((topic) => topic.id === id)?.topic ?? `Temática ${id}`}
                          <button
                            aria-label={`Quitar temática ${id}`}
                            onClick={() =>
                              set(
                                'topicIds',
                                form.topicIds.filter((value) => value !== id),
                              )
                            }
                          >
                            <X size={13} />
                          </button>
                        </span>
                      ))}
                      <Button
                        variant="outline"
                        size="sm"
                        onClick={() => setTopicsOpen(!topicsOpen)}
                        aria-expanded={topicsOpen}
                      >
                        <Plus size={15} className="mr-1" />
                        Seleccionar temáticas
                      </Button>
                    </div>
                    {topicsOpen && (
                      <div className="mt-4 space-y-3">
                        <Input
                          aria-label="Buscar temáticas"
                          placeholder="Buscar temáticas…"
                          value={topicSearch}
                          onChange={(event) => setTopicSearch(event.target.value)}
                        />
                        <div className="flex flex-wrap gap-2">
                          {topics
                            .filter(
                              (topic) =>
                                !form.topicIds.includes(topic.id) &&
                                topic.topic
                                  .toLocaleLowerCase()
                                  .includes(topicSearch.toLocaleLowerCase()),
                            )
                            .map((topic) => (
                              <Button
                                variant="outline"
                                size="sm"
                                key={topic.id}
                                onClick={() => set('topicIds', [...form.topicIds, topic.id])}
                              >
                                {topic.topic}
                              </Button>
                            ))}
                        </div>
                      </div>
                    )}
                  </EditorSection>
                </>
              )}
              {activeTab === 'fields' && (
                <>
                  <EditorSection
                    intro
                    title="Formulario de observaciones"
                    description="Define las preguntas que responderán los participantes al registrar una observación."
                    icon={ListBullets}
                  />
                  {structureLocked && (
                    <div className="editor-limitation" role="status">
                      {t('projectFormLocked')} El esquema también se protege si ya existen
                      observaciones.
                    </div>
                  )}
                  <div className="editor-fields-grid">
                    <EditorSection
                      id="project-questions"
                      title="Preguntas del formulario"
                      description="Añade, edita y ordena las preguntas."
                    >
                      <div className="editor-section-action">
                        <DropdownMenu>
                          <DropdownMenuTrigger asChild>
                            <Button size="sm" disabled={structureLocked}>
                              <Plus className="mr-1" size={16} />
                              Añadir pregunta
                            </Button>
                          </DropdownMenuTrigger>
                          <DropdownMenuContent>
                            {FIELD_TYPES.map((type) => (
                              <DropdownMenuItem
                                key={type.value}
                                onSelect={() => {
                                  addField(type.value)
                                }}
                              >
                                <type.icon size={17} />
                                {type.label}
                              </DropdownMenuItem>
                            ))}
                          </DropdownMenuContent>
                        </DropdownMenu>
                      </div>
                      <DndContext
                        sensors={sensors}
                        collisionDetection={closestCenter}
                        onDragEnd={handleDragEnd}
                      >
                        <SortableContext
                          items={form.fields.map((field) => field.id)}
                          strategy={verticalListSortingStrategy}
                        >
                          <div className="editor-question-list">
                            {form.fields.map((field, index) => {
                              const Icon = FIELD_TYPE_ICON[field.type] ?? File
                              return (
                                <SortableFieldCard
                                  key={field.id}
                                  id={field.id}
                                  selected={selectedField?.id === field.id}
                                >
                                  {(listeners) => (
                                    <div className="editor-question-row">
                                      <button
                                        {...listeners}
                                        disabled={structureLocked}
                                        aria-label={`Arrastrar pregunta ${index + 1}`}
                                        className="cursor-grab touch-none text-muted-foreground"
                                      >
                                        <GripVertical size={17} />
                                      </button>
                                      <span className="editor-icon">
                                        <Icon />
                                      </span>
                                      <button
                                        className="editor-question-select"
                                        onClick={() => setSelectedFieldId(field.id)}
                                      >
                                        <strong>
                                          {resolveLocalized(field.question_text, fieldLang) ||
                                            `Pregunta ${index + 1}`}
                                        </strong>
                                        <small>
                                          {FIELD_TYPES.find((type) => type.value === field.type)
                                            ?.label ?? field.type}{' '}
                                          · {field.mandatory ? 'Obligatoria' : 'Opcional'}
                                        </small>
                                      </button>
                                      <DropdownMenu>
                                        <DropdownMenuTrigger asChild>
                                          <Button
                                            variant="ghost"
                                            size="icon"
                                            aria-label={`Opciones pregunta ${index + 1}`}
                                            disabled={structureLocked}
                                          >
                                            <More size={18} />
                                          </Button>
                                        </DropdownMenuTrigger>
                                        <DropdownMenuContent>
                                          <DropdownMenuItem
                                            disabled={index === 0}
                                            onSelect={() => moveField(index, -1)}
                                          >
                                            <ArrowUp />
                                            Mover arriba
                                          </DropdownMenuItem>
                                          <DropdownMenuItem
                                            disabled={index === form.fields.length - 1}
                                            onSelect={() => moveField(index, 1)}
                                          >
                                            <ArrowDown />
                                            Mover abajo
                                          </DropdownMenuItem>
                                          <DropdownMenuItem
                                            onSelect={() => {
                                              const duplicate = {
                                                ...field,
                                                id: crypto.randomUUID(),
                                                serverId: undefined,
                                                choices: field.choices.map((choice) => ({
                                                  ...choice,
                                                  id: crypto.randomUUID(),
                                                })),
                                              }
                                              set('fields', [
                                                ...form.fields.slice(0, index + 1),
                                                duplicate,
                                                ...form.fields.slice(index + 1),
                                              ])
                                              setSelectedFieldId(duplicate.id)
                                            }}
                                          >
                                            <Copy />
                                            Duplicar
                                          </DropdownMenuItem>
                                          <DropdownMenuItem onSelect={() => removeField(field.id)}>
                                            <Trash2 />
                                            Eliminar
                                          </DropdownMenuItem>
                                        </DropdownMenuContent>
                                      </DropdownMenu>
                                    </div>
                                  )}
                                </SortableFieldCard>
                              )
                            })}
                          </div>
                        </SortableContext>
                      </DndContext>
                      {!form.fields.length && (
                        <p className="editor-note">Todavía no hay preguntas.</p>
                      )}
                      <p className="editor-note mt-6">
                        Arrastra el control de una pregunta para moverla. También puedes utilizar su
                        menú de opciones.
                      </p>
                    </EditorSection>
                    <EditorSection
                      title="Editar pregunta"
                      description="Configura los detalles de la pregunta."
                      icon={Type}
                    >
                      {selectedField ? (
                        <fieldset disabled={structureLocked} className="editor-question-editor">
                          <div className="editor-field">
                            <Label>Tipo de respuesta</Label>
                            <Select
                              value={selectedField.type}
                              onValueChange={(value) =>
                                updateField(selectedField.id, { type: value as AnswerType })
                              }
                            >
                              <SelectTrigger>
                                <SelectValue />
                              </SelectTrigger>
                              <SelectContent>
                                {!FIELD_TYPES.some((type) => type.value === selectedField.type) && (
                                  <SelectItem value={selectedField.type}>
                                    {selectedField.type} · tipo existente
                                  </SelectItem>
                                )}
                                {FIELD_TYPES.map((type) => (
                                  <SelectItem key={type.value} value={type.value}>
                                    {type.label}
                                  </SelectItem>
                                ))}
                              </SelectContent>
                            </Select>
                          </div>
                          <div id="field-question">
                            <LocalizedField
                              label="Pregunta *"
                              value={selectedField.question_text}
                              activeLang={fieldLang}
                              hideLangTabs
                              onChange={(l, v) =>
                                updateField(selectedField.id, {
                                  question_text: { ...selectedField.question_text, [l]: v },
                                })
                              }
                            />
                          </div>
                          <LocalizedField
                            label="Ayuda (opcional)"
                            value={selectedField.question_help}
                            activeLang={fieldLang}
                            hideLangTabs
                            multiline
                            rows={2}
                            onChange={(l, v) =>
                              updateField(selectedField.id, {
                                question_help: { ...selectedField.question_help, [l]: v },
                              })
                            }
                          />
                          {['CHOICE', 'MCHOICE'].includes(selectedField.type) && (
                            <div className="editor-field" id="field-choices">
                              <Label>Opciones de respuesta</Label>
                              <ChoiceChips
                                choices={selectedField.choices}
                                lang={fieldLang}
                                onUpdate={(cid, val) =>
                                  updateChoice(selectedField.id, cid, fieldLang, val)
                                }
                                onRemove={(cid) =>
                                  setConfirmAction({
                                    title: '¿Eliminar esta opción y sus traducciones?',
                                    run: () => removeChoice(selectedField.id, cid),
                                  })
                                }
                                onAdd={(label) =>
                                  addChoiceWithLabel(selectedField.id, fieldLang, label)
                                }
                              />
                              <div className="editor-row">
                                <Label htmlFor="allow-other">Permitir otra respuesta</Label>
                                <Switch
                                  id="allow-other"
                                  checked={selectedField.allowOther}
                                  onCheckedChange={(value) =>
                                    updateField(selectedField.id, { allowOther: value })
                                  }
                                />
                              </div>
                            </div>
                          )}
                          <div className="editor-row">
                            <Label htmlFor="question-required">Pregunta obligatoria</Label>
                            <Switch
                              id="question-required"
                              checked={selectedField.mandatory}
                              onCheckedChange={(value) =>
                                updateField(selectedField.id, { mandatory: value })
                              }
                            />
                          </div>
                          <Button
                            variant="outline"
                            className="text-destructive-text"
                            onClick={() => removeField(selectedField.id)}
                          >
                            <Trash2 className="mr-2" size={16} />
                            Eliminar pregunta
                          </Button>
                        </fieldset>
                      ) : (
                        <p className="editor-note">Añade o selecciona una pregunta.</p>
                      )}
                      <div className="editor-languages">
                        <Globe size={18} />
                        {LOCALIZED_LANGS.map((l) => (
                          <button
                            key={l}
                            type="button"
                            aria-pressed={fieldLang === l}
                            onClick={() => setFieldLang(l)}
                          >
                            {l === 'default' ? 'Principal' : l.toUpperCase()}
                          </button>
                        ))}
                      </div>
                    </EditorSection>
                  </div>
                </>
              )}
              {(mapVisited || activeTab === 'map') && (
                <div hidden={activeTab !== 'map'}>
                  <MapConfigurationEditor
                    key={projectId ?? 'new'}
                    projectId={projectId}
                    fieldFormId={project?.field_form}
                    fuzzy={form.fuzzy}
                    canEdit={canEdit && isEdit}
                    onDirtyChange={setMapDirty}
                    hasObservations={
                      !!project?.has_observations || (project?.contributions ?? 0) > 0
                    }
                    publishedConfiguration={project?.map_config}
                    fields={form.fields
                      .filter((field) =>
                        canUseScientificField(
                          existingFieldForm?.questions.find((q) => q.id === field.serverId) ?? {
                            answer_type: field.type,
                          },
                        ),
                      )
                      .map((field): MapVariable => ({
                        id: String(field.serverId ?? field.id),
                        label:
                          resolveLocalized(field.question_text, lang) || `Campo ${field.order}`,
                        kind: ['NUM', 'INT', 'FLOAT'].includes(field.type) ? 'numeric' : 'category',
                        choices:
                          field.type === 'BOOL'
                            ? [
                                { value: 'true', label: 'Sí' },
                                { value: 'false', label: 'No' },
                              ]
                            : field.choices.map((choice) => ({
                                value: choice.value,
                                label: resolveLocalized(choice.label, lang) || choice.value,
                              })),
                      }))}
                  />
                </div>
              )}
              {activeTab === 'message' && (
                <>
                  <EditorSection
                    intro
                    title="Después de participar"
                    description="Confirma el envío y orienta al participante sobre lo que puede hacer después."
                    icon={CheckCircle}
                  />
                  <EditorSection
                    title="Mensaje de confirmación"
                    description="Agradece la participación y confirma que la observación se ha recibido."
                    icon={CheckCircle}
                  >
                    <div className="editor-row">
                      <Label htmlFor="custom-message">Mostrar mensaje personalizado</Label>
                      <Switch
                        id="custom-message"
                        checked={form.showPostMessage}
                        onCheckedChange={(value) => set('showPostMessage', value)}
                      />
                    </div>
                    {form.showPostMessage && (
                      <LocalizedField
                        label="Mensaje"
                        value={form.postObservationMessage}
                        activeLang={messageLang}
                        onLangChange={setMessageLang}
                        multiline
                        rows={5}
                        onChange={(l, v) => setLoc('postObservationMessage', l, v)}
                      />
                    )}
                    <p className="editor-note">{t('editorConfirmationFlow')}</p>
                  </EditorSection>

                </>
              )}
              {activeTab === 'orgs' && (
                <>
                  <EditorSection
                    intro
                    title="Organizaciones participantes"
                    description="Asocia las entidades que impulsan, colaboran o financian el proyecto. Este apartado es opcional."
                    icon={Building2}
                  />
                  <EditorSection
                    title="Lista de organizaciones"
                    description="Las asociaciones conservan los permisos actuales; no conceden acceso por un papel descriptivo."
                  >
                    <div className="editor-section-action">
                      <Button onClick={() => setOrgPicker(true)}>
                        <Plus className="mr-2" size={17} />
                        Añadir organización
                      </Button>
                    </div>
                    <div className="editor-orgs">
                      {form.organizationIds.map((id) => {
                        const org = mergedOrgs.find((item) => item.id === id)
                        const mine = myOrgs.some((item) => item.id === id)
                        return (
                          <div className="editor-org" key={id}>
                            {org?.logo ? (
                              <img src={mediaUrl(org.logo)} alt="" />
                            ) : (
                              <span className="editor-icon">
                                <Building2 size={23} />
                              </span>
                            )}
                            <strong>
                              {org?.principalName || org?.name || `Organización ${id}`}
                            </strong>
                            <span className="editor-note">Asociada</span>
                            <Button
                              variant="ghost"
                              size="icon"
                              disabled={!mine}
                              aria-label={`Quitar organización ${id}`}
                              onClick={() => {
                                if (form.organizationIds.length === 1 && isEdit) {
                                  setSaveError(
                                    'El servidor actual no elimina todas las asociaciones al recibir una lista vacía. Esta operación necesita corregirse en la API.',
                                  )
                                  return
                                }
                                setConfirmAction({
                                  title: '¿Quitar esta asociación?',
                                  run: () =>
                                    set(
                                      'organizationIds',
                                      form.organizationIds.filter((value) => value !== id),
                                    ),
                                })
                              }}
                            >
                              <Trash2 size={18} className="text-destructive-text" />
                            </Button>
                          </div>
                        )
                      })}
                      {!form.organizationIds.length && (
                        <p className="editor-note">
                          No hay organizaciones asociadas. Puedes publicar sin asociar una entidad.
                        </p>
                      )}
                    </div>
                  </EditorSection>
                  <EditorSection
                    title="Cómo se mostrarán"
                    description="La vista lateral presenta las asociaciones del formulario."
                    icon={Info}
                  >
                    <p className="editor-limitation">
                      La relación actual no guarda papeles descriptivos, visibilidad ni orden de
                      presentación. Coordinación y Socio necesitan atributos en la API, separados de
                      los permisos administrativos. No se habilitan controles que aparenten guardar
                      esos valores.
                    </p>
                  </EditorSection>
                </>
              )}
              {activeTab === 'settings' && (
                <>
                  <EditorSection
                    intro
                    title="Configuración del proyecto"
                    description="Define la privacidad, la participación y las opciones avanzadas de tu proyecto."
                    icon={Settings}
                  />
                  <EditorSection
                    id="project-access"
                    title="Privacidad y acceso"
                    description="Controla quién puede ver y participar en el proyecto."
                    icon={Lock}
                  >
                    {setting(
                      'Proyecto privado',
                      'Se requiere contraseña para ver y participar.',
                      'isPrivate',
                      Lock,
                    )}
                    {form.isPrivate && (
                      <div className="editor-field">
                        <Label htmlFor="project-password">Contraseña</Label>
                        <Input
                          id="project-password"
                          type="password"
                          autoComplete="new-password"
                          value={form.rawPassword}
                          placeholder={
                            isEdit && project?.is_private
                              ? 'Déjala vacía para conservar la contraseña actual'
                              : 'Escribe una contraseña'
                          }
                          onChange={(event) => set('rawPassword', event.target.value)}
                        />
                      </div>
                    )}
                  </EditorSection>
                  <EditorSection
                    title="Participación"
                    description="Define desde dónde y cómo se pueden enviar observaciones."
                    icon={Building2}
                  >
                    {setting(
                      'Global',
                      'Permite participar desde cualquier país.',
                      'isGlobal',
                      Globe,
                    )}
                    {!form.isGlobal && (
                      <div className="space-y-3">
                        <CountrySelect
                          value=""
                          exclude={form.countries}
                          lang={lang}
                          onChange={(code) => {
                            if (code && !form.countries.includes(code))
                              set('countries', [...form.countries, code])
                          }}
                        />
                        <div className="editor-chips">
                          {form.countries.map((code) => (
                            <span className="editor-chip" key={code}>
                              {code}
                              <button
                                aria-label={`Quitar país ${code}`}
                                onClick={() =>
                                  set(
                                    'countries',
                                    form.countries.filter((value) => value !== code),
                                  )
                                }
                              >
                                <X size={12} />
                              </button>
                            </span>
                          ))}
                        </div>
                      </div>
                    )}
                    <div className="editor-row">
                      <DeviceMobile className="editor-row-icon" />
                      <div className="editor-row-text">
                        <p className="editor-row-title">Plataformas permitidas</p>
                        <p>Elige en qué plataformas se puede participar.</p>
                      </div>
                      <Select
                        value={form.allowedPlatforms}
                        onValueChange={(value) =>
                          set('allowedPlatforms', value as FormState['allowedPlatforms'])
                        }
                      >
                        <SelectTrigger className="w-32">
                          <SelectValue />
                        </SelectTrigger>
                        <SelectContent>
                          <SelectItem value="all">Todas</SelectItem>
                          <SelectItem value="mobile">Móvil</SelectItem>
                          <SelectItem value="web">Web</SelectItem>
                        </SelectContent>
                      </Select>
                    </div>
                    {setting(
                      'Contribución anónima (QR)',
                      form.isPrivate
                        ? 'No está disponible en proyectos privados.'
                        : 'Permite contribuir mediante el enlace o QR del proyecto sin crear una cuenta.',
                      'anonymousContribution',
                      QrCode,
                    )}
                    {form.anonymousContribution && !form.isPrivate && isEdit && (
                      <AnonymousQrBlock
                        projectId={projectId!}
                        projectName={form.name}
                        token={project?.anonymous_contribution ? project?.anonymous_token : null}
                      />
                    )}
                  </EditorSection>
                  <EditorSection
                    title="Visibilidad y datos"
                    description="El acceso al mapa y la descarga de datos son opciones distintas."
                    icon={Database}
                  >
                    {setting(
                      'Mapa público',
                      'Permite consultar el mapa conforme a la configuración de acceso del proyecto.',
                      'publicMap',
                      MapIcon,
                    )}
                    {form.publicMap && isEdit && (
                      <div className="editor-chips">
                        {[
                          {
                            label: 'Abrir mapa',
                            text: `${window.location.origin}/map/${projectId}`,
                          },
                          {
                            label: 'Copiar URL',
                            text: `${window.location.origin}/map/${projectId}`,
                          },
                          {
                            label: 'Copiar API',
                            text: `${config.apiUrl}/project/${projectId}/public-map/?zoom=11`,
                          },
                          {
                            label: 'Copiar código de inserción',
                            text: `<iframe src="${window.location.origin}/map/${projectId}" width="100%" height="500" allowfullscreen></iframe>`,
                          },
                        ].map((item, index) => (
                          <Button
                            key={item.label}
                            variant="outline"
                            size="sm"
                            onClick={async () => {
                              if (index === 0) {
                                window.open(item.text, '_blank', 'noopener,noreferrer')
                                return
                              }
                              try {
                                await navigator.clipboard.writeText(item.text)
                                toast({ title: t('copied') })
                              } catch {
                                toast({ title: 'No se ha podido copiar', variant: 'destructive' })
                              }
                            }}
                          >
                            {item.label}
                          </Button>
                        ))}
                      </div>
                    )}
                    {setting(
                      'Datos privados',
                      'Impide la descarga pública de los datos, respetando los permisos existentes.',
                      'privateData',
                      Database,
                    )}
                  </EditorSection>
                  <details className="editor-panel editor-advanced">
                    <summary>
                      <div className="editor-panel-heading mb-0">
                        <span className="editor-icon">
                          <Settings size={22} />
                        </span>
                        <div>
                          <h2>Opciones avanzadas</h2>
                          <p>Ubicación aproximada, finalización y notificaciones.</p>
                        </div>
                      </div>
                      <ChevronDown size={20} />
                    </summary>
                    {setting(
                      'Geoposición aproximada',
                      'Muestra zonas aproximadas en lugar de ubicaciones exactas.',
                      'fuzzy',
                      MapPin,
                    )}
                    {setting(
                      'Finalizado',
                      'El proyecto ya no acepta nuevas observaciones.',
                      'ended',
                      Archive,
                    )}
                    {setting(
                      t('emailOnObservation'),
                      t('emailOnObservationDesc'),
                      'emailOnObservation',
                      Mail,
                    )}
                    {setting(
                      t('emailMonthlyStats'),
                      t('emailMonthlyStatsDesc'),
                      'emailMonthlyStats',
                      Mail,
                    )}
                  </details>
                </>
              )}
            </fieldset>
            {activeTab !== 'map' && (
              <aside className="editor-sidebar">
                {activeTab === 'info' && (
                  <PreviewPanel>
                    <div className="editor-preview-card">
                      {previewCover ? (
                        <img className="editor-preview-cover" src={previewCover} alt="" />
                      ) : (
                        <div className="editor-preview-cover editor-cover-empty">
                          <Image size={32} />
                        </div>
                      )}
                      <div className="editor-preview-body">
                        <h3>{previewName}</h3>
                        <SafeContent html={resolveLocalized(form.description, infoLang)} />
                        <div className="editor-chips">
                          {form.topicIds.map((id) => (
                            <span className="editor-chip" key={id}>
                              {topics.find((topic) => topic.id === id)?.topic ?? `Temática ${id}`}
                            </span>
                          ))}
                        </div>
                      </div>
                    </div>
                  </PreviewPanel>
                )}
                {activeTab === 'fields' && (
                  <PreviewPanel title="Vista previa del formulario">
                    <FormPreview questions={previewQuestions} lang={fieldLang} />
                  </PreviewPanel>
                )}
                {activeTab === 'message' && (
                  <PreviewPanel>
                    <div className="editor-success-preview">
                      <CheckCircle />
                      <h3>{t('observationSubmitted')}</h3>
                      {form.showPostMessage ? (
                        <SafeContent
                          html={resolveLocalized(form.postObservationMessage, messageLang)}
                        />
                      ) : (
                        <p className="editor-note">
                          El flujo actual confirma el envío y vuelve al proyecto.
                        </p>
                      )}
                      <Button
                        variant="outline"
                        onClick={() =>
                          toast({
                            title: 'Vista previa: al cerrar, el participante vuelve al proyecto.',
                          })
                        }
                      >
                        Cerrar
                      </Button>
                    </div>
                  </PreviewPanel>
                )}
                {activeTab === 'orgs' && (
                  <PreviewPanel>
                    <h3 className="mb-4 font-semibold">Organizaciones</h3>
                    <div className="editor-orgs">
                      {mergedOrgs
                        .filter((org) => form.organizationIds.includes(org.id))
                        .map((org) => (
                          <div className="editor-org" key={org.id}>
                            {org.logo ? (
                              <img src={mediaUrl(org.logo)} alt="" />
                            ) : (
                              <Building2 size={25} />
                            )}
                            <strong>{org.principalName || org.name}</strong>
                          </div>
                        ))}
                      {!form.organizationIds.length && (
                        <p className="editor-note">Sin organizaciones asociadas.</p>
                      )}
                    </div>
                  </PreviewPanel>
                )}
                {activeTab === 'settings' && (
                  <PreviewPanel title="Vista previa de configuración">
                    <div className="editor-settings-summary">
                      {[
                        {
                          title: 'Acceso',
                          value: form.isPrivate ? 'Privado' : 'Público',
                          Icon: Lock,
                        },
                        {
                          title: 'Alcance',
                          value: form.isGlobal
                            ? 'Global'
                            : form.countries.join(', ') || 'Sin países',
                          Icon: Globe,
                        },
                        {
                          title: 'Plataformas',
                          value:
                            form.allowedPlatforms === 'all'
                              ? 'Todas'
                              : form.allowedPlatforms === 'mobile'
                                ? 'Móvil'
                                : 'Web',
                          Icon: DeviceMobile,
                        },
                        {
                          title: 'Mapa',
                          value: form.publicMap ? 'Público' : 'Restringido',
                          Icon: MapIcon,
                        },
                        {
                          title: 'Datos',
                          value: form.privateData ? 'Privados' : 'Públicos',
                          Icon: Database,
                        },
                      ].map(({ title, value, Icon }) => (
                        <div className="editor-row" key={title}>
                          <Icon size={20} />
                          <strong className="flex-1">{title}</strong>
                          <span className="editor-settings-value">{value}</span>
                        </div>
                      ))}
                    </div>
                  </PreviewPanel>
                )}
                <PublishChecklist checks={checks} onSelect={goToCheck} />
              </aside>
            )}
          </div>
        </>
      )}
      <Dialog open={orgPicker} onOpenChange={setOrgPicker}>
        <DialogContent>
          <DialogTitle>Añadir organización</DialogTitle>
          <DialogDescription>Selecciona una de tus organizaciones autorizadas.</DialogDescription>
          <p className="text-sm text-muted-foreground">{t('projectOrgApprovalPending')}</p>
          <Input
            placeholder="Buscar mis organizaciones…"
            value={orgSearch}
            onChange={(event) => setOrgSearch(event.target.value)}
          />
          <div className="editor-org-select">
            {myOrgs
              .filter(
                (org) =>
                  !form.organizationIds.includes(org.id) &&
                  (org.principalName || org.name || '')
                    .toLocaleLowerCase()
                    .includes(orgSearch.toLocaleLowerCase()),
              )
              .map((org) => (
                <button
                  key={org.id}
                  onClick={() => {
                    set('organizationIds', [...form.organizationIds, org.id])
                    setOrgPicker(false)
                  }}
                >
                  {org.principalName || org.name}
                </button>
              ))}
            {!myOrgs.length && (
              <p className="editor-note">
                No hay organizaciones disponibles con tus permisos actuales.
              </p>
            )}
          </div>
        </DialogContent>
      </Dialog>
      {confirmDialog}
      {exitDialog}
      {cropSrc && (
        <CoverCropDialog
          src={cropSrc}
          onConfirm={handleCropConfirm}
          onCancel={() => {
            setCropSrc(null)
            if (coverInputRef.current) coverInputRef.current.value = ''
          }}
        />
      )}
    </div>
  )
}

// ─── Sortable field card ──────────────────────────────────────────────────────

// ─── ChoiceChips ─────────────────────────────────────────────────────────────

function ChoiceChips({
  choices,
  lang,
  onUpdate,
  onRemove,
  onAdd,
}: {
  choices: ChoiceDef[]
  lang: string
  onUpdate: (cid: string, val: string) => void
  onRemove: (cid: string) => void
  onAdd: (label: string) => void
}) {
  const [editingId, setEditingId] = useState<string | null>(null)
  const [editValue, setEditValue] = useState('')
  const [addValue, setAddValue] = useState('')

  const startEdit = (choice: ChoiceDef) => {
    setEditingId(choice.id)
    setEditValue(choice.label[lang] ?? choice.label['default'] ?? '')
  }

  const commitEdit = (cid: string) => {
    onUpdate(cid, editValue)
    setEditingId(null)
  }

  const commitAdd = () => {
    if (addValue.trim()) {
      onAdd(addValue.trim())
      setAddValue('')
    }
  }

  return (
    <div className="flex flex-wrap gap-1.5 items-center">
      {choices.map((choice) => {
        const label = choice.label[lang] ?? choice.label['default'] ?? ''
        const isEditing = editingId === choice.id
        return (
          <div
            key={choice.id}
            className="geonity-composite-field group inline-flex items-center gap-1 rounded-full border bg-secondary text-secondary-foreground text-xs px-2.5 py-1 max-w-[160px]"
          >
            {isEditing ? (
              <input
                autoFocus
                className="bg-transparent outline-none w-24 text-xs"
                value={editValue}
                onChange={(e) => setEditValue(e.target.value)}
                onBlur={() => commitEdit(choice.id)}
                onKeyDown={(e) => {
                  if (e.key === 'Enter') {
                    e.preventDefault()
                    commitEdit(choice.id)
                  }
                  if (e.key === 'Escape') setEditingId(null)
                }}
              />
            ) : (
              <span
                className="cursor-text truncate max-w-[110px]"
                title={label || choice.value}
                onClick={() => startEdit(choice)}
              >
                {label || (
                  <span className="italic text-muted-foreground">{choice.value || '…'}</span>
                )}
              </span>
            )}
            <button
              type="button"
              onClick={() => onRemove(choice.id)}
              className="text-muted-foreground hover:text-destructive-text transition-colors leading-none shrink-0"
            >
              <X className="h-3 w-3" />
            </button>
          </div>
        )
      })}

      {/* Add chip */}
      <div className="geonity-composite-field inline-flex items-center gap-1 rounded-full border border-dashed text-xs px-2.5 py-1 text-muted-foreground focus-within:text-foreground transition-colors">
        <Plus className="h-3 w-3 shrink-0" />
        <input
          className="bg-transparent outline-none w-20 text-xs placeholder:text-muted-foreground"
          placeholder="Añadir…"
          value={addValue}
          onChange={(e) => setAddValue(e.target.value)}
          onKeyDown={(e) => {
            if (e.key === 'Enter') {
              e.preventDefault()
              commitAdd()
            }
          }}
          onBlur={commitAdd}
        />
      </div>

      {/* Value hints */}
      {choices.length > 0 && (
        <div className="w-full flex flex-wrap gap-x-3 gap-y-0 mt-0.5">
          {choices.map(
            (c) =>
              c.value && (
                <span key={c.id} className="text-[10px] font-mono text-muted-foreground/50">
                  {c.value}
                </span>
              ),
          )}
        </div>
      )}
    </div>
  )
}

const SortableFieldCard = React.forwardRef<
  HTMLDivElement,
  {
    id: string
    selected: boolean
    children: (dragHandleListeners: Record<string, unknown>) => React.ReactNode
  }
>(({ id, selected, children }, scrollRef) => {
  const { attributes, listeners, setNodeRef, transform, transition, isDragging } = useSortable({
    id,
  })
  return (
    <Card
      ref={(el) => {
        setNodeRef(el)
        if (typeof scrollRef === 'function') scrollRef(el)
        else if (scrollRef) scrollRef.current = el
      }}
      style={{ transform: CSS.Transform.toString(transform), transition }}
      className={`editor-question ${selected ? 'selected' : ''} ${isDragging ? 'opacity-50' : ''}`}
    >
      {children({ ...listeners, ...attributes })}
    </Card>
  )
})
SortableFieldCard.displayName = 'SortableFieldCard'
