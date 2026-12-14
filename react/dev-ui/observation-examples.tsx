import { ObservationValueRow } from '../src/components/map/ObservationValues'
import { ObservationGallery } from '../src/components/map/ObservationGallery'
import { ObservationTeamData } from '../src/components/map/ObservationTeamData'
import '../src/styles/observation-panel.css'

export function ObservationExamples() {
  return <div style={{ maxWidth: 560 }}>
    <dl>
      <ObservationValueRow label="Referencia sintética" value="SYNTHETIC-001" />
      <ObservationValueRow label="Precisión original (sin unidad definida)" value="-0.0000001234500" question={{ id: 1, answer_type: 'NUM', question_text: '', choices: [], order: 1, mandatory: false, allow_other: false }} />
      <ObservationValueRow label="Opciones" value={['Visual', 'Manual']} question={{ id: 2, answer_type: 'MCHOICE', question_text: 'Opciones', choices: [], order: 2, mandatory: false, allow_other: false }} />
      <ObservationValueRow label="Confirmado" value={false} />
      <ObservationValueRow label="Sin respuesta" value={null} />
    </dl>
    <ObservationTeamData values={[{ key: 'a', label: 'Valor numérico sintético', value: 776 }, { key: 'b', label: 'Segundo valor sintético', value: 70.4 }, { key: 'note', label: 'Texto original con unidad', value: '776 µS/cm' }, { key: 'confirmed', label: 'Confirmado', value: false }]} />
    <ObservationGallery label="Fotografías (2)" photos={[{ url: '/synthetic-cover.svg', label: 'Pregunta de detalle · 1' }, { url: '/synthetic-cover.svg', label: 'Pregunta de entorno · 1' }]} />
  </div>
}
