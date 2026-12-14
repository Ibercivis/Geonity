import fs from 'node:fs/promises';
import assert from 'node:assert/strict';
import {launchReviewBrowser} from './browser-runtime.mjs';
import {serveAudit} from './scientific-audit-server.mjs';
import {mapConfiguration,observations,userId,projectId} from './scientific-audit-fixture.mjs';
import {scientificColor,scientificBucket} from '../src/components/map/mapConfiguration.ts';

const out=process.env.QA_OUTPUT??'audit/scientific-maps-2026-12-13/browser';
await fs.mkdir(out,{recursive:false});
const audit=await serveAudit({output:out+'/requests.json'});
const browser=await launchReviewBrowser();
const context=await browser.newContext({viewport:{width:1600,height:1000},reducedMotion:'reduce',serviceWorkers:'block'});
const p=await context.newPage(),rows=[],errors=[];
p.on('pageerror',e=>errors.push(e.message));
const row=(name,data={})=>rows.push({name,...data});
async function map(){
  await p.waitForFunction(()=>{
    for(const node of document.querySelectorAll('.mapboxgl-map')){
      let f=node[Object.keys(node).find(k=>k.startsWith('__reactFiber'))];
      while(f){let hook=f.memoizedState;while(hook){if(typeof hook.memoizedState?.current?.getMap==='function'){const m=hook.memoizedState.current.getMap();if(m.isStyleLoaded()){window.__auditMap=m;return true;}}hook=hook.next;}f=f.return;}
    }return false;
  });
  await p.waitForFunction(()=>window.__auditMap.getSource('observations')||window.__auditMap.getSource('hex'));
  await p.waitForTimeout(120);
}
async function source(){return p.evaluate(()=>window.__auditMap.getSource('observations')?.serialize().data);}
async function camera(){return p.evaluate(()=>({center:window.__auditMap.getCenter().toArray(),zoom:window.__auditMap.getZoom(),bearing:window.__auditMap.getBearing(),pitch:window.__auditMap.getPitch()}));}
async function shot(name){await p.waitForTimeout(500);await p.screenshot({path:out+'/'+name+'.png',fullPage:true});}
try{
  await p.goto(audit.origin+`/projects/${projectId}/edit`);
  await p.getByRole('tab',{name:'Mapa',exact:true}).click();await map();
  await shot('01-editor-general');row('editor original general and real-data source',{sourceIsSyntheticDespiteUiRealLabel:true});
  await p.locator('#science-view').click();await p.locator('#map-variable').waitFor();await map();
  const options=await p.locator('#map-variable option').evaluateAll(a=>a.map(x=>({value:x.value,label:x.textContent})));
  assert.ok(options.some(x=>x.value==='990101'));assert.ok(options.some(x=>x.value==='990102'));assert.ok(options.some(x=>x.value==='990103'));assert.ok(options.some(x=>x.value==='990104'));assert.ok(!options.some(x=>x.value==='990105'||x.value==='lab_result'));
  row('two numeric/category/boolean allowed; private/admin excluded',{options});
  await p.getByRole('button',{name:'Personalizar leyenda y colores'}).click();
  await p.locator('#legend-unit').fill('u.a.');
  await p.getByRole('button',{name:'Paleta Violetas',exact:true}).click();
  for(const [index,value] of [[1,'10'],[2,'20'],[3,'30']])await p.getByLabel('Límite superior '+index,{exact:true}).fill(value);
  await p.getByLabel('Etiqueta intervalo 1',{exact:true}).fill('Rango sintético A');
  await p.getByRole('button',{name:/Vista de resultados:/}).click();await map();
  const numericSource=await source();
  assert.equal(numericSource.features.length,8);
  assert.notEqual(numericSource.features.find(x=>x.id===990001).properties.scienceColor,numericSource.features.find(x=>x.id===990006).properties.scienceColor);
  await shot('02-editor-variable-colors');row('numeric zero differs from null',{colors:numericSource.features.map(x=>({id:x.id,color:x.properties.scienceColor}))});
  await p.evaluate(()=>{window.__auditPrevious=window.__auditMap;window.__auditMap.jumpTo({center:[0,0],zoom:12});});const cameraBeforeDefault=await camera();
  await p.getByLabel('Vista inicial',{exact:true}).selectOption('science');await map();await p.waitForTimeout(600);
  row('editor initial-default change: observed native map and camera',{cameraBefore:cameraBeforeDefault,cameraAfter:await camera(),sameNativeMap:await p.evaluate(()=>window.__auditPrevious===window.__auditMap)});
  await p.getByRole('button',{name:'Guardar borrador del mapa'}).click();
  await p.getByText('Borrador visual guardado en este navegador.',{exact:false}).waitFor();
  const key=`geonity:map-draft:v1:${userId}:${projectId}`;
  const saved=await p.evaluate(k=>JSON.parse(localStorage.getItem(k)),key);assert.equal(saved.science.fieldId,'990101');assert.equal(saved.science.unit,'u.a.');
  await p.reload();await p.getByRole('tab',{name:'Mapa',exact:true}).click();await p.waitForFunction(()=>document.querySelector('#science-view')?.getAttribute('aria-checked')==='true');
  assert.equal(await p.locator('#legend-unit').count(),0); // Customize panel is transient.
  row('local visual draft survives page reload',{field:saved.science.fieldId,unit:saved.science.unit,remoteSave:false});
  await p.locator('#map-variable').selectOption('990102');
  await p.getByRole('button',{name:'Guardar borrador del mapa'}).click();
  const replaced=await p.evaluate(k=>JSON.parse(localStorage.getItem(k)),key);
  assert.equal(replaced.science.fieldId,'990102');assert.equal(Array.isArray(replaced.science),false);
  row('second numeric replaces singleton; no independent representation list');
  await p.goto(audit.origin+`/projects/${projectId}`);await map();
  assert.equal(await p.getByRole('button',{name:/Vista de resultados:/}).count(),0);
  await shot('03-detail-current-contract');row('local draft does not publish to project detail');
  const other=await browser.newContext();const otherPage=await other.newPage();await otherPage.goto(audit.origin+`/projects/${projectId}/edit`);await otherPage.getByRole('tab',{name:'Mapa',exact:true}).click();assert.equal(await otherPage.locator('#science-view').getAttribute('aria-checked'),'false');await other.close();row('fresh browser context cannot recover local draft');

  for(const [id,field,name] of [[990014,'990101','numeric'],[990015,'990103','category'],[990016,'990104','boolean'],[990017,'990102','second-numeric']]){
    await p.goto(audit.origin+'/projects/'+id);await map();
    await p.waitForFunction(()=>document.querySelector('[aria-label="Leyenda del mapa"]')?.textContent.includes('Grupos:'));
    const config=mapConfiguration(field),data=await source();
    assert.equal(data.features.length,8);
    for(const f of data.features){const obs=observations.find(x=>x.id===f.id),value=obs.data.find(x=>x.key===field)?.value;assert.equal(f.properties.scienceColor,scientificColor(config.science,value));}
    const state=await camera();await p.getByRole('button',{name:'General',exact:true}).click();await p.getByRole('button',{name:/Vista de resultados:/}).click();assert.deepEqual(await camera(),state);
    row(name+' actual renderer uses supplied conditional contract',{field,colors:data.features.map(f=>({id:f.id,color:f.properties.scienceColor})),cameraStableGeneralScience:true,serverContractSimulated:true});
    const legend=p.locator('[aria-label="Leyenda del mapa"]');
    await legend.getByRole('button',{name:'Sin valor / no clasificado',exact:true}).click();
    await p.waitForTimeout(90);const filtered=await source();const expected=observations.filter(o=>scientificBucket(config.science,o.data.find(x=>x.key===field)?.value)===-1).length;
    assert.equal(filtered.features.length,expected);assert.deepEqual(await camera(),state);
    row(name+' missing filter and displayed count',{expected,actual:filtered.features.length,countLabel:await p.locator('[aria-label="Vistas del mapa"]').locator('..').innerText()});
    await legend.getByRole('button',{name:'Quitar filtro de leyenda',exact:true}).click();
    await shot('04-'+name+'-legend');
    if(name==='numeric'){
      assert.equal(data.features.find(f=>f.id===990003).properties.scienceColor,config.science.bands[1].color);
      assert.equal(data.features.find(f=>f.id===990004).properties.scienceColor,config.science.bands[2].color);
      row('half-open boundary equality',{ten:1,twenty:2,zero:0,thresholdsAreSynthetic:true});
      await p.getByRole('switch',{name:'Mis observaciones',exact:true}).check();
      await p.waitForTimeout(120);assert.equal((await source()).features.length,3);assert.deepEqual(await camera(),state);
      await p.getByRole('switch',{name:'Mis observaciones',exact:true}).uncheck();await p.waitForTimeout(120);assert.equal((await source()).features.length,8);
      row('own and other observations remain separate under science',{own:3,all:8,cameraPreserved:true});
      await p.evaluate(()=>{window.__auditSelectedMap=window.__auditMap;window.__auditMap.jumpTo({center:[-2.2,41.14],zoom:9,bearing:13});});const c=await camera();
      await p.getByRole('button',{name:'Mapa base',exact:true}).click();await p.getByRole('button',{name:'Oscuro',exact:true}).click();await map();
      assert.deepEqual(await camera(),c);assert.equal(await p.evaluate(()=>window.__auditSelectedMap===window.__auditMap),true);row('basemap switch retains same native map/camera',{hostedTilesTested:false});
      const xy=await p.evaluate(()=>{const q=window.__auditMap.project([-2.7,41]);return {x:q.x,y:q.y};});const rect=await p.locator('.mapboxgl-canvas').boundingBox();await p.mouse.click(rect.x+xy.x,rect.y+xy.y);
      await p.locator('.observation-panel').waitFor();await p.getByText('Resultado de laboratorio sintético (u.a.)',{exact:true}).waitFor();await shot('05-observation-public-team-result');row('selection exposes authorized individual public admin result',{adminResultMapped:false});
    }
  }
  await p.goto(audit.origin+'/projects/990018');await p.locator('.mapboxgl-canvas').waitFor();await map();await shot('06-h3-counts');assert.equal(await p.getByRole('button',{name:/Vista de resultados:/}).count(),0);row('H3 count-only without scientific view');
  await p.goto(audit.origin+'/map/'+projectId);await p.locator('.mapboxgl-canvas').waitFor();assert.equal(await p.getByRole('button',{name:/Vista de resultados:/}).count(),0);await shot('07-public-map-general');row('public embed has no science selector');
  assert.equal(audit.requests.some(r=>!['GET','HEAD'].includes(r.method)),false);
  assert.deepEqual(errors,[]);
}catch(error){await shot('failure');row('FAILED',{message:error.message});throw error;}
finally{await fs.writeFile(out+'/checks.json',JSON.stringify({realBackendWrites:0,basemap:'neutral synthetic background; no hosted tiles',rows,pageErrors:errors},null,2));await context.close();await browser.close();await audit.close();}
console.log(rows.length+' scientific audit groups passed');
