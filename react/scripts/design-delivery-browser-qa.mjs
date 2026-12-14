import fs from 'node:fs/promises';
import path from 'node:path';
import assert from 'node:assert/strict';
import {serve} from './phase15-static.mjs';
import {launchReviewBrowser} from './browser-runtime.mjs';

const out=process.env.QA_OUTPUT??'audit/main-review';
await fs.mkdir(path.dirname(out),{recursive:true});await fs.mkdir(out,{recursive:false});
let server;
if(!process.env.QA_ORIGIN){server=await serve(process.env.QA_BUILD??'audit/design-review-build');process.env.QA_ORIGIN=server.origin;}
process.env.QA_OFFLINE_MAP='1';
const origin=process.env.QA_ORIGIN;
const {fixture}=await import('./phase13-fixture.mjs');
const data=JSON.parse(await fs.readFile(new URL('../tests/fixtures/synthetic-main-pages.json',import.meta.url)));
assert.match(data.provenance,/Generated from fixed constants/);
assert.ok(!JSON.stringify(data).includes('geonity.ibercivis.es'));
const browser=await launchReviewBrowser(),rows=[],errors=[],writes=[];
try{
 for(const theme of ['light','dark'])for(const viewport of [{width:1366,height:768},{width:390,height:844}]){
  for(const [name,url] of [['home','/'],['explore','/explorar'],['manage','/gestionar'],['organizations','/organizations']]){
   const t=await fixture(browser,{theme,viewport}),p=t.page;
   p.on('pageerror',e=>errors.push(e.message));
   await t.context.route('**/*',async r=>{
    const request=r.request(),u=new URL(request.url()),api=/^\/(?:api-proxy|api)\//.test(u.pathname),route=u.pathname.replace(/^\/(api-proxy|api)/,'');
    if(api&&!['GET','OPTIONS'].includes(request.method())){writes.push(route);return r.fulfill({status:403,json:{detail:'Synthetic review rejects mutations'}});}
    if(request.resourceType()==='image'&&!u.pathname.startsWith('/assets/'))return r.fulfill({contentType:'image/svg+xml',body:'<svg xmlns="http://www.w3.org/2000/svg" width="640" height="320"><rect width="640" height="320" fill="#dbeafe"/><text x="24" y="60" font-size="24">Synthetic review image</text></svg>'});
    if(u.origin!==origin&&!u.hostname.endsWith('mapbox.com'))return r.fulfill({status:403,body:'No external review upstream'});
    const mock=route==='/project/'?data.projects:route==='/manage/projects/'?data.projects.slice(0,2).map(p=>({...p,is_admin:true})):route==='/organization/'?data.organizations:route==='/organization/mine/'?data.organizations.slice(0,2):route==='/project/topics/'?data.topics:route==='/project/countries/'?data.countries:route==='/organization/type/'?data.orgTypes:undefined;
    return mock===undefined?r.fallback():r.fulfill({json:mock});
   });
   await p.goto(origin+url);await p.locator('h1').first().waitFor();await p.evaluate(()=>document.fonts.ready);
   await p.waitForFunction(()=>[...document.images].filter(e=>{const r=e.getBoundingClientRect();return r.width>0&&r.height>0&&r.top<innerHeight&&r.bottom>0;}).every(e=>e.complete&&e.naturalWidth>0));
   await p.waitForTimeout(600);
   const geometry=await p.evaluate(()=>({overflow:document.documentElement.scrollWidth>innerWidth,width:innerWidth,height:innerHeight}));
   assert.equal(geometry.overflow,false);
   await p.screenshot({path:`${out}/${name}-${theme}-${viewport.width}.png`});
   rows.push({name,theme,...viewport,...geometry});await t.context.close();
  }
 }
 for(const theme of ['light','dark']){
  const t=await fixture(browser,{theme,viewport:{width:1366,height:900}}),p=t.page;
  await p.goto(origin+'/profile');await p.getByRole('button',{name:'Editar perfil',exact:true}).first().click();await p.locator('#profile-first-name').waitFor();
  await p.getByRole('heading',{name:'Editar perfil',exact:true}).click();await p.waitForTimeout(250);
  await p.screenshot({path:`${out}/profile-${theme}.png`});rows.push({name:'profile dialog',theme});await t.context.close();
 }
 assert.deepEqual(errors,[]);assert.deepEqual(writes,[]);
}finally{
 await fs.writeFile(out+'/checks.json',JSON.stringify({rows,errors,writes,fixture:'tests/fixtures/synthetic-main-pages.json',externalApiWrites:0},null,2));
 await browser.close();if(server)await new Promise(r=>server.server.close(r));
}
console.log(rows.length+' synthetic main/profile review cases passed');
