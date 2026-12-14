import{setup,launch}from'./observation113-fixture.mjs'
export{launch}
export const types=['Gubernamental','ONG','Académica','Sector privado','Dirigido por la comunidad','Consorcio'].map((type,i)=>({id:i+1,type}))
export const projects=Array.from({length:16},(_,i)=>({id:11+i,name:{default:'Synthetic citizen science project '+(i+1)},description:{default:'Synthetic description for responsive review.'},cover:'/synthetic/media/landscape.svg',covers:[{image:'/synthetic/media/landscape.svg'}],topic:[1],field_form:120,organizations:[{id:31,principalName:'Synthetic organization'}],is_global:true,countries:[],draft:false,ended:i===15,is_private:false,is_creator:i===0,is_admin:i===0,is_member:true,contributions:8,observation_count:8,total_likes:2,published_at:'2026-11-01T10:00:00Z',last_observation:'2026-12-10T10:00:00Z',show_post_message:true,post_observation_message:{default:'Synthetic receipt',es:'Mensaje sintético',en:'Synthetic receipt'}}))
export const drafts=[{...projects[0],id:901,name:{default:'Synthetic owner draft'},draft:true,is_creator:true,is_admin:false},{...projects[0],id:902,name:{default:'Synthetic administrator draft'},draft:true,is_creator:false,is_admin:true}]
export const orgs=Array.from({length:7},(_,i)=>({id:31+i,principalName:'Synthetic organization '+(i+1),description:{default:'Original synthetic organization description.',es:'Descripción sintética',en:'Synthetic description'},type:[types[0],types[2]],cover:'/synthetic/media/landscape.svg',logo:'/synthetic/media/portrait.svg',is_global:i!==1,countries:i===1?['ES']:[],is_creator:i===0,is_admin:i===0,is_member:i===0,url:'https://example.invalid',contactName:'Synthetic contact',contactMail:'qa@example.invalid',members:[]}))
export const events=Array.from({length:8},(_,i)=>({id:i+1,type:i%2?'project_updated':'observation_created',created_at:`2026-12-${String(11-Math.floor(i/2)).padStart(2,'0')}T10:00:00Z`,actor:{id:701,name:'Synthetic author with a long display name',is_me:i%2===0},project:{id:11+i,name:'Synthetic project with a long name for activity wrapping '+(i+1),cover_thumb:'/synthetic/media/landscape.svg'}}))
export async function fixture(browser,options={}){
 const t=await setup(browser,{skipMapWait:true,bareApi:true,offlineStyle:{version:8,glyphs:'https://api.mapbox.com/fonts/v1/synthetic/{fontstack}/{range}.pbf',sources:{},layers:[]},...options}),posts=[]
 const state={count:options.count??3,...options},apiCalls=[]
 await t.page.clock.setFixedTime(new Date('2026-12-11T12:00:00+01:00'))
 await t.context.route('**/*',async route=>{
  const r=route.request(),u=new URL(r.url()),path=u.pathname.replace(/^\/(api-proxy|api)/,'')
  if(!/^\/(api-proxy|api)\//.test(u.pathname))return route.fallback()
  apiCalls.push({path,method:r.method()})
  if(path.includes('explore/drafts')||path==='/project/drafts/')throw Error('Unsafe all-draft endpoint must never be called')
  if(!['GET','OPTIONS'].includes(r.method())){
   posts.push({path,method:r.method(),body:r.postDataBuffer()?.toString('utf8')??''})
   return route.fulfill({status:state.writeError?400:200,json:state.writeError?{detail:'Synthetic rejection'}:path.startsWith('/organization/')?{...orgs[0],description:orgs[0].description.default}:projects[0]})
  }
  let data
  if(path==='/project/')data=projects.slice(0,state.catalogCount??projects.length)
  if(path==='/project/my_admin_projects/')data=state.deniedDrafts?null:[...projects.slice(0,2),...drafts,...(state.injectForeign?[{...drafts[0],id:990,is_creator:false,is_admin:false,name:{default:'FOREIGN DRAFT MUST NEVER APPEAR'}}]:[])]
  if(path==='/project/my_admin_projects/'&&state.deniedDrafts)return route.fulfill({status:403,json:{detail:'Synthetic denial'}})
  if(path==='/project/my_participating/')data=projects.slice(0,state.count)
  if(path==='/project/11/')data=projects[0]
  if(path==='/project/topics/')data=[{id:1,topic:'Synthetic topic'}]
  if(path==='/project/countries/')data=[{country:'ES',count:10}]
  if(path==='/home/continue/')data=projects.slice(0,state.count).map(p=>({...p,my_observations_count:2,my_last_observation:'2026-12-10T10:00:00Z'}))
  if(path==='/users/me/impact/')data={observations:12,projects_participating:3,this_month:{value:2},last_observation:'2026-12-10T10:00:00Z'}
  if(path==='/manage/projects/')return route.fulfill({status:404,json:{detail:'Use existing owner/admin collection'}})
  if(path==='/users/me/activity/')data={count:events.length,next:null,previous:null,results:events.filter(e=>u.searchParams.get('scope')==='mine'?e.actor.is_me:u.searchParams.get('scope')==='others'?!e.actor.is_me:true).slice(0,Number(u.searchParams.get('page_size')??20))}
  if(path==='/organization/'||path==='/organization/mine/')data=orgs.slice(0,state.orgCount??orgs.length).map(o=>({...o,description:o.description.default}))
  if(path==='/organization/31/') { const o=state.historicalOrg??orgs[0]; data=u.searchParams.get('raw')==='true'?o:{...o,description:o.description.default} }
  if(path==='/organization/31/projects/')data=projects.slice(0,2)
  if(path==='/organization/type/')data=types
  if(path.includes('/invitations/'))data=[]
  return data===undefined?route.fallback():route.fulfill({json:data})
 })
 return{...t,posts,state,apiCalls}
}
export async function visit(t,path){await t.page.goto(process.env.QA_ORIGIN+path);await t.page.waitForTimeout(170);await t.page.locator('h1').first().waitFor()}
export async function dimensions(p){return p.evaluate(()=>{const rect=s=>document.querySelector(s)?.getBoundingClientRect().toJSON();const all=s=>[...document.querySelectorAll(s)].slice(0,5).map(e=>e.getBoundingClientRect().width);return{width:innerWidth,height:innerHeight,overflow:document.documentElement.scrollWidth>innerWidth,shell:rect('.main-shell,.new-project-shell'),cards:all('.main-project-card,.main-continue,.main-org-card,.main-org-featured,.main-manage-row'),continueCards:all('.main-continue'),grid:rect('.main-card-grid'),sidebar:rect('.main-sidebar'),newName:rect('#new-project-name'),editor:rect('.editor-workspace')}})}
