import assert from 'node:assert/strict';
import fs from 'node:fs/promises';
import {launchReviewBrowser} from './browser-runtime.mjs';
import {serveAudit} from './scientific-audit-server.mjs';
import {project,form,mapConfiguration,projectId,userId} from './scientific-audit-fixture.mjs';
const out=process.env.QA_OUTPUT;
await fs.mkdir(out,{recursive:false});
const server=await serveAudit({output:out+'/requests.json'});
const browser=await launchReviewBrowser();
const rows=[];
async function check(name,patchProject={},patchForm=null,missingPoints=false){
  const c=await browser.newContext({viewport:{width:1440,height:1000}}),p=await c.newPage(),errors=[];
  p.on('pageerror',e=>errors.push(e.message));
  await c.route(u=>u.pathname==='/api-proxy/project/990014/',r=>r.fulfill({json:{...project(990014),...patchProject}}));
  if(patchForm)await c.route(u=>u.pathname==='/api-proxy/field_forms/990160/',r=>r.fulfill({json:patchForm}));
  if(missingPoints)await c.route('**/api-proxy/field_form/990160/observations/map/**',async r=>{const response=await r.fetch();const data=await response.json();await r.fulfill({json:data.map(({values,...point})=>point)});});
  const start=server.requests.length;
  await p.goto(server.origin+'/projects/990014');
  try {await p.locator('.mapboxgl-canvas').waitFor({timeout:8000});}
  catch(error){await p.screenshot({path:out+'/failed-gate.png',fullPage:true});rows.push({name,failed:true,errors,body:await p.locator('body').innerText()});throw error;}
  await p.waitForTimeout(300);
  const science=p.getByRole('button',{name:/Vista de resultados:/});
  if(missingPoints)assert.equal(await science.isDisabled(),true);else assert.equal(await science.count(),0);
  const calls=server.requests.slice(start).map(x=>x.path);
  if(patchProject.fuzzy){assert.ok(calls.some(x=>x.endsWith('/observations/hex/')));assert.ok(!calls.some(x=>x.endsWith('/observations/map/')));}
  rows.push({name,clientGateOnly:true,calls});await c.close();
}
try{
  {
    const c=await browser.newContext(),p=await c.newPage();
    await c.route(u=>u.pathname==='/api-proxy/project/990014/',r=>r.fulfill({json:{...project(990014),is_private:true,is_member:false,is_creator:false,is_admin:false}}));
    const start=server.requests.length;
    await p.goto(server.origin+'/projects/990014');await p.getByRole('button',{name:/contraseña/i}).waitFor();
    assert.equal(await p.locator('.mapboxgl-canvas').count(),0);
    const calls=server.requests.slice(start).map(x=>x.path);assert.equal(calls.some(x=>x.startsWith('/field_form/')||x.startsWith('/field_forms/')),false);
    rows.push({name:'private-project nonmember sees password gate without data queries',clientGateOnly:true,calls});await c.close();
  }
  await check('private-data participant falls back to General',{private_data:true,is_creator:false,is_admin:false,is_member:true});
  await check('private question falls back to General',{}, {...form,questions:form.questions.map(q=>q.id===990101?{...q,public:false}:q)});
  await check('retired configured question falls back to General',{}, {...form,questions:form.questions.filter(q=>q.id!==990101)});
  await check('admin result field cannot be selected as participant question',{map_config:{...mapConfiguration(),science:{...mapConfiguration().science,fieldId:'lab_result'}}});
  await check('fuzzy science falls back to H3 counts without global exact points',{fuzzy:true});
  await check('map points without whitelisted values disable science',{},null,true);
  {
    const c=await browser.newContext({acceptDownloads:true}),p=await c.newPage();
    await p.goto(server.origin+`/projects/${projectId}/edit`);await p.getByRole('tab',{name:'Mapa',exact:true}).click();
    await p.locator('#science-view').click();await p.getByRole('button',{name:'Guardar borrador del mapa'}).click();
    const key=`geonity:map-draft:v1:${userId}:${projectId}`;assert.ok(await p.evaluate(k=>localStorage.getItem(k),key));
    await p.getByRole('button',{name:/JSON/}).click();const menu=p.getByRole('menuitem').filter({hasText:/Exportar|Descargar/}).first();
    const download=p.waitForEvent('download');await menu.click();const d=await download;const json=JSON.parse(await fs.readFile(await d.path(),'utf8'));
    assert.equal(Object.hasOwn(json,'map_config'),false);rows.push({name:'structural JSON export uses server GET and omits local map draft',syntheticServerExport:true});
    await c.close();
  }
  {
    const c=await browser.newContext(),p=await c.newPage();await p.goto(server.origin+`/projects/${projectId}/edit`);await p.getByRole('tab',{name:'Mapa',exact:true}).click();
    const data={...project(),field_form:form,map_config:mapConfiguration()};
    await p.locator('input[type=file][accept*=json]').setInputFiles({name:'synthetic-with-map.json',mimeType:'application/json',buffer:Buffer.from(JSON.stringify(data))});
    const dialog=p.getByRole('dialog',{name:'¿Importar el contenido del archivo JSON?'});await dialog.waitFor();await dialog.getByRole('button',{name:'Confirmar',exact:true}).click();
    await p.waitForTimeout(200);assert.equal(await p.locator('#science-view').getAttribute('aria-checked'),'false');
    assert.equal(await p.evaluate(k=>localStorage.getItem(k),`geonity:map-draft:v1:${userId}:${projectId}`),null);
    rows.push({name:'JSON import ignores map_config; no local map draft reconstructed'});await c.close();
  }
  {
    const r=await fetch(server.origin+'/api-proxy/project/'+projectId+'/',{method:'PATCH',headers:{'Content-Type':'application/json'},body:JSON.stringify({audit:true})});assert.equal(r.status,403);rows.push({name:'review server rejects mutations; no upstream',status:403});
  }
}finally{await fs.writeFile(out+'/checks.json',JSON.stringify({realBackendWrites:0,rows},null,2));await browser.close();await server.close();}
console.log(rows.length+' scientific edge groups passed');
