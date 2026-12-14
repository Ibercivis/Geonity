// Isolated synthetic capture schema, API and media. Never forwards API writes.
import { setup, launch } from './observation113-fixture.mjs'
export { launch }
const q=(id,answer_type,text,mandatory=false,extra={})=>({id,answer_type,question_text:{default:text,en:text,es:text},question_help:{default:'Synthetic description; preserve the original question and value.'},mandatory,order:id,choices:[],allow_other:false,...extra})
export const questions=[
 q(101,'STR','Sample reference',true),q(102,'NUM','Measurement (unit remains in the original label)',true),
 q(103,'CHOICE','Site conditions',true,{choices:[{value:'a',label:{default:'Option A'}},{value:'b',label:{default:'Option B'}}]}),
 q(104,'MCHOICE','Collection methods',true,{choices:[{value:'visual',label:{default:'Visual'}},{value:'manual',label:{default:'Manual'}}],allow_other:true}),
 q(105,'IMAGE','Sample photograph',true),q(106,'DATE','Sampling date'),q(107,'BOOL','Confirmed'),q(108,'FILE','Supporting file'),
 q(109,'QR','Sample code'),q(110,'INT','Legacy count'),q(111,'FLOAT','Legacy decimal'),q(112,'STR','Long question '.repeat(15)),
 ...Array.from({length:10},(_,i)=>q(120+i,'STR','Additional dynamic question '+(i+1))),
]
export async function capture(browser,options={}){
 const t=await setup(browser,{skipMapWait:true,bareApi:true,form:{id:120,questions},project:{show_post_message:true,post_observation_message:{default:'Synthetic confirmed receipt.'}},offlineStyle:{version:8,glyphs:'https://api.mapbox.com/fonts/v1/synthetic/{fontstack}/{range}.pbf',sources:{},layers:[]},...options})
 const p=t.page,submissions=[]
 await t.context.route('**/observations/',async route=>{
  if(route.request().method()!=='POST')return route.fallback()
  submissions.push(route.request().postDataBuffer().toString('utf8'))
  await new Promise(resolve=>setTimeout(resolve,350))
  return route.fulfill({status:options.submitError?400:201,json:options.submitError?{detail:'Synthetic submission error'}:{id:990001}})
 })
 await p.goto((process.env.QA_ORIGIN??'http://127.0.0.1:5238')+'/projects/11/observations/new')
 await p.locator('#obs-form').waitFor()
 await p.locator('.mapboxgl-canvas').waitFor({state:'attached'})
 await p.waitForTimeout(150)
 return {...t,submissions}
}
export async function mapReference(p){
 await p.waitForFunction(()=>{
  const el=document.querySelector('.mapboxgl-map');if(!el)return false
  let fiber=el[Object.keys(el).find(k=>k.startsWith('__reactFiber'))]
  while(fiber){if(fiber.memoizedProps?.pickingMode){let h=fiber.memoizedState;while(h){if(typeof h.memoizedState?.current?.getMap==='function'){window.__captureMap=h.memoizedState.current.getMap();return window.__captureMap.isStyleLoaded()}h=h.next}}fiber=fiber.return}return false
 })
 await p.evaluate(()=>{if(!window.__captureMap.getLayer('capture-qa-background'))window.__captureMap.addLayer({id:'capture-qa-background',type:'background',paint:{'background-color':'#dce5df'}},window.__captureMap.getStyle().layers[0]?.id)})
}
