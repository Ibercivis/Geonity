// Audit-only data. IDs, units, bands and coordinates are synthetic, not thresholds.
export const projectId=990013, formId=990160, userId=990701;
export const fields=[
  {id:990101,answer_type:'NUM',question_text:{default:'Turbidez sintética'},question_help:{default:'Variable A; datos sin significado científico real.'},mandatory:false,order:1,choices:[]},
  {id:990102,answer_type:'NUM',question_text:{default:'Conductividad sintética'},question_help:{default:'Variable B; unidades arbitrarias.'},mandatory:false,order:2,choices:[]},
  {id:990103,answer_type:'CHOICE',question_text:{default:'Tipología sintética'},mandatory:false,order:3,choices:[{value:'a',label:{default:'Tipo A'}},{value:'b',label:{default:'Tipo B'}}]},
  {id:990104,answer_type:'BOOL',question_text:{default:'Confirmación sintética'},mandatory:false,order:4,choices:[]},
  {id:990105,answer_type:'NUM',question_text:{default:'Pregunta privada sintética'},public:false,mandatory:false,order:5,choices:[]},
];
export const observations=Array.from({length:8},(_,i)=>({
  id:990001+i,field_form:formId,geoposition:`POINT (${-2.7+i*.16} ${41+(i%3)*.14})`,
  timestamp:'2026-12-01T10:00:00Z',created_at:'2026-12-01T10:00:00Z',images:[],audios:[],
  is_mine:i<3,is_anonymous:false,
  data:[{key:'990101',value:[0,5,10,20,30,null,undefined,-5][i]},{key:'990102',value:[0,100,200,null,0,500,700,25][i]},{key:'990103',value:['a','b',null,'other','a','b',null,'a'][i]},{key:'990104',value:[true,false,null,true,false,null,true,false][i]}].filter(x=>x.value!==undefined),
  admin_values:i===6?[]:[{key:'lab_result',label:'Resultado de laboratorio sintético (u.a.)',value:[0,null,7.5,12,20,null,null,3][i]}],
}));
export const mapConfiguration=(fieldId='990101')=>({
  version:1,initialView:'science',basemaps:['light','dark','terrain','satellite'],initialBasemap:'light',
  science:{fieldId,kind:['990101','990102'].includes(fieldId)?'numeric':'category',title:fields.find(f=>String(f.id)===fieldId)?.question_text.default??'Synthetic',unit:['990101','990102'].includes(fieldId)?'u.a.':'',palette:'blue',bands:[{upper:10,color:'#B9DCF6',label:''},{upper:20,color:'#6BAED6',label:''},{upper:30,color:'#3182BD',label:''},{upper:null,color:'#08519C',label:''}],categories:fieldId==='990104'?[{value:'true',label:'Sí',color:'#3182BD'},{value:'false',label:'No',color:'#E69F00'}]:[{value:'a',label:'Tipo A',color:'#3182BD'},{value:'b',label:'Tipo B',color:'#E69F00'}],missingColor:'#98A2B3'},
});
export const form={id:formId,questions:fields};
export function project(id=projectId){
  const science=id===990014?'990101':id===990015?'990103':id===990016?'990104':id===990017?'990102':null;
  return {id,name:'AUDITORÍA SINTÉTICA · Agua',description:{default:'Proyecto ficticio de auditoría. Sin datos ni umbrales científicos reales.'},field_form:formId,organizations:[],topic:[],cover:[],is_creator:true,is_admin:true,is_member:true,is_private:false,private_data:false,fuzzy:id===990018,draft:true,has_observations:true,contributions:8,is_global:true,countries:[],post_observation_message:{default:''},show_post_message:true,...(science?{map_config:mapConfiguration(science)}:{})};
}
export function responseFor(path,search=''){
  if(path==='/users/authentication/user/')return {pk:userId,first_name:'Auditoría sintética',terms_accepted_at:'2026-12-01T00:00:00Z'};
  if(path==='/users/profile/')return {first_name:'Auditoría sintética',language:'es',country:''};
  if(path==='/users/me/pending-count/')return {invitations:0};
  const p=path.match(/^\/project\/(99001[3-8])\/$/);if(p)return project(Number(p[1]));
  if(path===`/field_forms/${formId}/`)return form;
  if(path===`/field_form/${formId}/observations/`)return observations;
  if(path===`/field_form/${formId}/observations/mine/`)return observations.filter(o=>o.is_mine);
  if(path===`/field_form/${formId}/observations/map/`){const q=new URLSearchParams(search);const field=q.get('audit-field')??'990101';return observations.map(o=>({id:o.id,lon:Number(o.geoposition.match(/POINT \(([^ ]+)/)[1]),lat:Number(o.geoposition.match(/ ([^ ]+)\)/)[1]),is_mine:o.is_mine,values:{[field]:o.data.find(x=>x.key===field)?.value??null}}));}
  if(path===`/field_form/${formId}/observations/hex/`)return {type:'FeatureCollection',features:[{type:'Feature',geometry:{type:'Point',coordinates:[-2.2,41.1]},properties:{count:8,hex_polygon:[[-2.5,41],[-2.2,40.9],[-1.9,41],[-1.9,41.3],[-2.2,41.4],[-2.5,41.3],[-2.5,41]]}}]};
  const o=path.match(/^\/observations\/(99000[1-8])\/$/);if(o)return observations.find(x=>x.id===Number(o[1]));
  if(/^\/project\/99001[3-8]\/export\/$/.test(path))return {...project(),field_form:form};
  if(/^\/project\/99001[3-8]\/invitations\/$/.test(path))return [];
  if(['/organization/','/organization/mine/','/organization/type/','/project/topics/','/project/countries/'].includes(path))return [];
  return undefined;
}
