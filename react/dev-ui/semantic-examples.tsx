import {CoordinateInputs} from '../src/components/observation-form/fields'
import { CheckCircle, Info, Warning, WarningCircle } from '@phosphor-icons/react'
import { useState } from 'react'
import { Alert, AlertDescription } from '../src/components/ui/alert'
import { Badge } from '../src/components/ui/badge'
import { Button } from '../src/components/ui/button'
import { Input } from '../src/components/ui/input'
import { Label } from '../src/components/ui/label'
import { Textarea } from '../src/components/ui/textarea'
import { CountrySelect } from '../src/components/ui/country-select'
import { RichTextEditor } from '../src/components/ui/rich-text-editor'
import * as S from '../src/components/ui/select'

const variants = ['default', 'info', 'success', 'warning', 'destructive'] as const
const icons = { info: Info, success: CheckCircle, warning: Warning, destructive: WarningCircle }

/** Original components, with both real CSS contexts. No catalog color overrides. */
export function SemanticExamples() {
  const [country, setCountry] = useState('ES')
  const [description, setDescription] = useState('<p>Descripción local.</p>')
  return <div className="gui-comparison">{[false, true].map(scoped => {
    const prefix = scoped ? 'main' : 'global'
    return <section key={prefix} data-semantic-context={prefix} className={(scoped ? 'main-page gui-project-context ' : '') + 'gui-form'}>
      <h3>{scoped ? 'Dentro de .main-page' : 'Contexto global'}</h3>
      {variants.map(variant => {
        const Icon = variant === 'default' ? null : icons[variant]
        return <Alert key={variant} data-semantic-alert={variant} variant={variant} role={variant === 'destructive' ? 'alert' : 'status'}>
          {Icon && <Icon size={16} aria-hidden />}
          <strong>{variant}: mensaje de ejemplo</strong>
          <AlertDescription>El texto identifica el estado; el color no es la única señal.</AlertDescription>
        </Alert>
      })}
      <div className="gui-row">
        <Button variant="destructive" data-semantic-action>Eliminar ejemplo local</Button>
        <Badge variant="destructive" data-semantic-badge>Error</Badge>
        <Button variant="outline" className="text-destructive-text" data-semantic-text>Cancelar invitación</Button>
      </div>
      <Label htmlFor={`${prefix}-normal`}>Campo normal</Label>
      <Input id={`${prefix}-normal`} placeholder="Texto auxiliar" data-semantic-field="normal" />
      <Button variant="outline" onClick={() => document.getElementById(`${prefix}-normal`)?.focus()}>Enfocar campo</Button>
      <Label htmlFor={`${prefix}-error`}>Coordenada con error local</Label>
      <Input id={`${prefix}-error`} aria-invalid aria-describedby={`${prefix}-error-description`} className="border-destructive-border focus-visible:ring-destructive-border" data-semantic-field="error" defaultValue="Inválida" />
      <p id={`${prefix}-error-description`} className="text-destructive-text">Introduce una coordenada válida.</p>
      <Label htmlFor={`${prefix}-disabled`}>Campo deshabilitado</Label>
      <Input id={`${prefix}-disabled`} disabled value="No disponible" data-semantic-field="disabled" />
      <Label htmlFor={`${prefix}-textarea`}>Descripción</Label>
      <Textarea id={`${prefix}-textarea`} placeholder="Descripción local" data-semantic-field="textarea" />
      <Label htmlFor={`${prefix}-select`}>Tema</Label>
      <S.Select><S.SelectTrigger id={`${prefix}-select`} data-semantic-field="select"><S.SelectValue placeholder="Elige un tema" /></S.SelectTrigger><S.SelectContent><S.SelectItem value="water">Agua</S.SelectItem><S.SelectItem value="nature">Naturaleza</S.SelectItem></S.SelectContent></S.Select>
      <p>Controles que comparten el borde de campos</p>
      <div data-semantic-country><CountrySelect value={country} onChange={setCountry} lang="es" /></div>
      <div data-semantic-rich><RichTextEditor ariaLabel={`Descripción ${prefix}`} value={description} onChange={setDescription} /></div>
    </section>
  })}</div>
}

export function PortalPreview() {
  return <>
    <Alert variant="destructive" data-portal-alert><AlertDescription>Error local de ejemplo.</AlertDescription></Alert>
    <Input aria-label="Campo dentro del portal" data-portal-field placeholder="Nombre" />
    <Button variant="destructive" data-portal-action>Eliminar ejemplo local</Button>
  </>
}

export function CoordinateExample(){const [last,setLast]=useState<unknown>(null);return <><CoordinateInputs location={null} onChange={(lon,lat,fly)=>setLast({lon,lat,fly})}/><output data-coordinate-result>{JSON.stringify(last)}</output></>}
