import fs from 'node:fs/promises';
import assert from 'node:assert/strict';
import {launchReviewBrowser} from './browser-runtime.mjs';
import {serve} from './phase15-static.mjs';

const out=process.env.QA_OUTPUT;
if(!out)throw Error('QA_OUTPUT must be a fresh directory');
await fs.mkdir(out,{recursive:false});
const server=await serve(process.env.QA_BUILD??'audit/design-review-build');
process.env.QA_ORIGIN=server.origin;
process.env.QA_OFFLINE_MAP='1';
const {capture,questions}=await import('./capture12-fixture.mjs');
const browser=await launchReviewBrowser();
const checks=[];
const staleExpected=process.env.QA_EXPECT_STALE==='true';
try{
  for(const [field,value] of [['#obs-lat','91'],['#obs-lon',''],['#obs-lon','bad']]){
    const t=await capture(browser,{form:{id:120,questions:questions.map(q=>({...q,mandatory:false}))}}),p=t.page;
    await p.locator('#obs-lat').fill('40.416780123');
    await p.locator('#obs-lon').fill('-3.703790123');
    await p.locator('#obs-lon').blur();
    await p.locator(field).fill(value);
    await p.getByRole('button',{name:'Enviar observación',exact:true}).click();
    await p.waitForTimeout(500);
    assert.equal(t.submissions.length,staleExpected?1:0);
    checks.push({case:'invalid/empty manual edit after valid location',field,value,submissions:t.submissions.length,baseline:staleExpected});
    if(!staleExpected){
      await p.locator('#obs-lat').fill('40,416780123');
      await p.locator('#obs-lon').fill('-3,703790123');
      await p.getByRole('button',{name:'Enviar observación',exact:true}).dblclick();
      await p.getByRole('dialog').waitFor();
      assert.equal(t.submissions.length,1);
      assert.ok(t.submissions[0].includes('"coordinates":[-3.703790123,40.416780123]'));
      checks.push({case:'valid recovery retains decimal precision and duplicate guard',submissions:1});
    }
    await t.context.close();
  }
  const t=await capture(browser,{form:{id:120,questions:questions.map(q=>({...q,mandatory:[107,108].includes(q.id)}))}}),p=t.page;
  await p.locator('#obs-lat').fill('40');await p.locator('#obs-lon').fill('-3');
  await p.getByRole('button',{name:'Enviar observación',exact:true}).click();
  await p.getByRole('dialog').waitFor();assert.equal(t.submissions.length,1);
  checks.push({case:'required BOOL/FILE missing validation reproduced',status:'pending product/type contract; not a desired pass',submissions:1});
  await t.context.close();
  if(!staleExpected){
    const {fixture}=await import('./phase13-fixture.mjs');
    const org=await fixture(browser);
    await org.context.addInitScript(()=>{
      window.__urls={created:[],revoked:[]};
      const create=URL.createObjectURL.bind(URL),revoke=URL.revokeObjectURL.bind(URL);
      URL.createObjectURL=blob=>{const url=create(blob);window.__urls.created.push(url);return url;};
      URL.revokeObjectURL=url=>{window.__urls.revoked.push(url);revoke(url);};
    });
    const p=org.page;await p.goto(server.origin+'/organizations');
    const strings=JSON.parse(await fs.readFile(new URL('../src/locales/es.json',import.meta.url)));
    await p.getByRole('button',{name:strings.mainCreateOrganization,exact:true}).click();
    const image=Buffer.from(await p.evaluate(()=>{const c=document.createElement('canvas');c.width=64;c.height=64;c.getContext('2d').fillRect(0,0,64,64);return c.toDataURL('image/png').split(',')[1];}),'base64');
    const upload=async(index,confirm=true)=>{
      await p.locator('input[type=file]').nth(index).setInputFiles({name:'synthetic.png',mimeType:'image/png',buffer:image});
      await p.locator('.reactEasyCrop_Image').waitFor();await p.waitForTimeout(200);
      await p.getByRole('button',{name:confirm?'Apply crop':'Cancel',exact:true}).click();
      await p.locator('.reactEasyCrop_Image').waitFor({state:'detached'});await p.waitForTimeout(100);
    };
    await upload(0);await upload(1);
    const logo=await p.evaluate(()=>window.__urls.created.at(-1));
    await upload(0);await upload(0,false);
    assert.equal(await p.evaluate(url=>window.__urls.revoked.includes(url),logo),false);
    await p.getByRole('button',{name:strings.cancel,exact:true}).click();
    assert.equal(await p.evaluate(()=>window.__urls.created.every(url=>window.__urls.revoked.includes(url))),true);
    checks.push({case:'independent crop/cover/logo URL replacement and cancel cleanup',passed:true});
    await p.getByRole('button',{name:strings.mainCreateOrganization,exact:true}).click();await upload(0);
    await p.evaluate(()=>{history.pushState(null,'','/explore');dispatchEvent(new PopStateEvent('popstate'));});
    await p.waitForTimeout(200);
    assert.equal(await p.evaluate(()=>window.__urls.created.every(url=>window.__urls.revoked.includes(url))),true);
    checks.push({case:'URL cleanup on route unmount',passed:true});
    assert.equal(org.posts.length,0);await org.context.close();
  }
}finally{
  await fs.writeFile(out+'/checks.json',JSON.stringify({checks,realApiWrites:0},null,2));
  await browser.close();await new Promise(resolve=>server.server.close(resolve));
}
console.log(checks.length+' delivery checks recorded; known BOOL/FILE debt stays explicit');
