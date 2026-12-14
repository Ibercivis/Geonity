import {useState} from 'react'
import {QueryClient,QueryClientProvider} from '@tanstack/react-query'
import {MemoryRouter} from 'react-router-dom'
import {api} from '../src/lib/axios'
import {ProjectCard} from '../src/components/main/ProjectCard'
import {OrgRowCard} from '../src/components/organizations/OrgRowCard'
import {ManageProjectRow} from '../src/components/manage/ManageProjectRow'
import {ActivityRow} from '../src/components/manage/ActivityRow'
import {SectionHeader,StatusBadge,FilterChip,ResetFilters,MainState,MainSkeleton} from '../src/components/main/MainUI'
import {ProjectSearchBox} from '../src/components/shared/ProjectSearchBox'
import {useAllProjects} from '../src/hooks/use-all-projects'
import {Button} from '../src/components/ui/button'
import {Label} from '../src/components/ui/label'
import {Input} from '../src/components/ui/input'
import {Textarea} from '../src/components/ui/textarea'
import {Checkbox} from '../src/components/ui/checkbox'
import {Switch} from '../src/components/ui/switch'
import * as S from '../src/components/ui/select'
import {Alert,AlertDescription} from '../src/components/ui/alert'
import {Heart,MapPin} from '../src/components/main/icons'
import type {Project,Organization} from '../src/types'
const image='http://127.0.0.1:5199/synthetic-cover.svg'
const projects=Array.from({length:5},(_,i)=>({id:9000+i,name:i===3?'Proyecto con un título muy largo de seguimiento ciudadano de la biodiversidad y los ecosistemas acuáticos':'Proyecto sintético '+(i+1),description:'Descripción sintética para revisar la composición original.',cover:i===4?null:[{image}],organizations:[],countries:['ES'],topic:[],is_creator:false,is_admin:false,has_observations:i>0,post_observation_message:'',fuzzy:false,field_form:null,is_global:false,draft:i===1,ended:i===2,is_private:false,observation_count:[0,1,1000,100000,12][i],total_likes:3,is_liked_by_user:false})) as unknown as Project[]
const adapterCalls:{method:string;path:string}[]=[]
// No real transport exists in this isolated entry. Unknown operations fail closed.
api.defaults.adapter=async config=>{
 const url=new URL(config.url??'','http://catalog.invalid'),method=(config.method??'get').toLowerCase()
 adapterCalls.push({method,path:url.pathname})
 let data:unknown
 if(method==='get'&&url.pathname==='/project/')data=structuredClone(projects)
 else if(method==='get'&&url.pathname==='/project/topics/')data=[]
 else if(method==='post'&&/^\/projects\/\d+\/toggle-like\/$/.test(url.pathname))data={liked:true}
 else throw Error('Unsupported local catalog request')
 return {data,status:200,statusText:'Local synthetic fixture',headers:{},config}
}
const client=new QueryClient({defaultOptions:{queries:{retry:false,staleTime:Infinity}}})
export function Providers({children}:{children:React.ReactNode}){return <MemoryRouter><QueryClientProvider client={client}>{children}</QueryClientProvider></MemoryRouter>}
export function ButtonGallery(){return <div className="gui-comparison"><h3>Dimensiones naturales · variantes</h3><div className="gui-row">{(['default','secondary','outline','ghost','link','destructive'] as const).map(v=><Button key={v} variant={v}>{v}</Button>)}</div><h3>Tamaños e iconos</h3><div className="gui-row">{(['sm','default','lg'] as const).map(s=><Button key={s} size={s}><MapPin/>Tamaño {s}</Button>)}<Button size="icon" aria-label="Favorito de ejemplo"><Heart/></Button><Button disabled>Deshabilitado</Button></div><h3>Ancho completo (composición)</h3><div className="gui-full"><Button>Acción de ancho completo</Button></div><p>Hover: sitúa el puntero. Foco: usa Tab. Las variantes son las originales.</p></div>}
export function ConfigurationForm(){const [error,setError]=useState(false),[saved,setSaved]=useState(false);return <form noValidate className="gui-form" onSubmit={e=>{e.preventDefault();const data=new FormData(e.currentTarget);const invalid=!String(data.get('name')??'').trim();setError(invalid);setSaved(!invalid)}}><Label htmlFor="config-name">Nombre del proyecto (obligatorio)</Label><Input id="config-name" name="name" required aria-invalid={error} aria-describedby={error?'config-error':'config-help'}/><small id="config-help">Datos de demostración, sin envío remoto.</small>{error&&<p id="config-error" className="gui-error" role="alert">Introduce un nombre.</p>}<Label htmlFor="config-description">Descripción (opcional)</Label><Textarea id="config-description" name="description"/><Label htmlFor="config-topic">Tema</Label><S.Select defaultValue="water"><S.SelectTrigger id="config-topic"><S.SelectValue/></S.SelectTrigger><S.SelectContent><S.SelectItem value="water">Agua</S.SelectItem><S.SelectItem value="nature">Naturaleza</S.SelectItem></S.SelectContent></S.Select><label className="gui-row"><Checkbox aria-label="Aceptar condiciones de ejemplo"/>Acepto las condiciones de ejemplo</label><label className="gui-row"><Switch aria-label="Mostrar ayuda"/>Mostrar ayuda</label><Label htmlFor="config-id">Identificador (solo lectura)</Label><Input id="config-id" readOnly value="LOCAL-9000"/><Label htmlFor="config-disabled">Publicación remota (deshabilitada)</Label><Input id="config-disabled" disabled value="No disponible"/><div className="gui-row"><Button type="submit">Guardar ejemplo</Button><Button type="reset" variant="outline" onClick={()=>{setError(false);setSaved(false)}}>Restablecer</Button></div>{saved&&<Alert variant="success"><AlertDescription>Validación local correcta. No se ha guardado en un servidor.</AlertDescription></Alert>}</form>}
export function ProjectExamples(){const {data=[]}=useAllProjects();return <div className="main-page gui-project-context"><SectionHeader title="Proyectos reales con fixtures" subtitle="Normal, compacta y estados documentados"/><div className="gui-project-grid">{data.map(p=><div key={p.id}><StatusBadge draft={p.draft} ended={p.ended}/><ProjectCard project={p}/></div>)}</div><h3>Variantes compactas</h3><div className="gui-project-grid">{data.slice(0,2).map(p=><ProjectCard key={p.id} project={p} compact/>)}</div><p>La tarjeta normal no inventa una etiqueta de borrador: el estado adicional de esta composición usa StatusBadge.</p><h3>Fila horizontal original</h3><ManageProjectRow project={{id:9010,name:'Proyecto horizontal sintético',cover:null,draft:false,ended:false,observations:123,participants:8,lastActivity:null}}/><h3>Organización</h3><OrgRowCard org={{id:9020,name:'Organización sintética',principalName:'Organización sintética',description:'Ejemplo local de tarjeta original.',logo:null,cover:null,type:[],countries:['ES'],is_global:false,is_creator:false,is_admin:false} as Organization} types={[]}/><h3>Actividad de una observación</h3><ul><ActivityRow compact item={{id:1,type:'observation_created',created_at:'2026-11-26T12:00:00Z',actor:{id:1,name:'Persona sintética',is_me:true},project:{id:9000,name:'Proyecto sintético'}}}/></ul></div>}
export function SearchExamples(){const [value,setValue]=useState(''),[filter,setFilter]=useState(true),[submitted,setSubmitted]=useState('');return <div className="main-page gui-project-context"><ProjectSearchBox value={value} onValueChange={setValue} onSubmit={setSubmitted} placeholder="Buscar proyectos sintéticos"/><div className="gui-row">{filter&&<FilterChip label="Agua" onRemove={()=>setFilter(false)}/>}<ResetFilters onClick={()=>{setValue('');setFilter(true)}}/></div><p aria-live="polite">Consulta local: {submitted}</p><MainState title="Sin resultados" description="Estado vacío original, con contenido sintético."/><MainSkeleton count={2} rows/></div>}
