// Isolated review server: static immutable build + synthetic GETs. No proxy.
import http from 'node:http';
import fs from 'node:fs/promises';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
import {responseFor,projectId,formId,observations,project} from './scientific-audit-fixture.mjs';

export async function serveAudit({port=0,output,build=process.env.SCIENTIFIC_AUDIT_BUILD??'audit/design-review-build'}={}){
  const root=path.resolve(build),requests=[];
  const server=http.createServer(async(req,res)=>{
    try{
      const url=new URL(req.url,'http://audit.invalid');
      if(!['GET','HEAD'].includes(req.method)){requests.push({path:url.pathname,method:req.method,blocked:true});res.writeHead(403,{'Content-Type':'application/json'});return res.end(JSON.stringify({detail:'Synthetic audit rejects writes; no upstream exists.'}));}
      if(url.pathname==='/audit-info'){
        res.writeHead(200,{'Content-Type':'text/html; charset=utf-8'});
        return res.end('<!doctype html><meta charset="utf-8"><title>Geonity · Auditoría sintética</title><h1>Auditoría sintética de mapas</h1><p>Sin conexión a la API real. Las escrituras se rechazan. El fondo es neutro, sin teselas reales. Los cortes y unidades son ficticios.</p><ul><li><a href="/projects/990013/edit">Editor actual: guardar solo borrador local</a></li><li><a href="/projects/990013">Detalle con contrato actual: General</a></li><li><a href="/projects/990014">Lector numérico: contrato futuro simulado</a></li><li><a href="/projects/990015">Lector categórico: contrato futuro simulado</a></li><li><a href="/projects/990016">Lector booleano: contrato futuro simulado</a></li><li><a href="/projects/990017">Segunda variable numérica: otro proyecto ficticio</a></li><li><a href="/projects/990018">H3: solo recuentos sintéticos</a></li><li><a href="/map/990013">Mapa público actual: sin representación científica</a></li></ul><p>Los enlaces de lector científico prueban código cliente existente, no publicación real ni varias representaciones en un proyecto.</p>');
      }
      if(/^\/(api-proxy|api)\//.test(url.pathname)){
        const apiPath=url.pathname.replace(/^\/(api-proxy|api)/,'');
        const ref=new URL(req.headers.referer??'http://audit.invalid');
        const field=ref.pathname.includes('/990015')?'990103':ref.pathname.includes('/990016')?'990104':ref.pathname.includes('/990017')?'990102':ref.pathname.includes('/990014')?'990101':'none';
        let body=responseFor(apiPath,'audit-field='+field);
        if(apiPath===`/field_form/${formId}/observations/map/`&&field==='none')body=body.map(({values,...point})=>point);
        if(apiPath===`/project/${projectId}/public-map/`)body={map_type:'points',project:{id:projectId,name:project().name,organizations:[]},observations:observations.map(o=>({id:o.id,lon:Number(o.geoposition.match(/POINT \(([^ ]+)/)[1]),lat:Number(o.geoposition.match(/ ([^ ]+)\)/)[1])}))};
        requests.push({path:apiPath,method:req.method,synthetic:true,known:body!==undefined});
        res.writeHead(body===undefined?404:200,{'Content-Type':'application/json','Cache-Control':'no-store'});
        return res.end(JSON.stringify(body??{detail:'Unimplemented synthetic GET; no upstream.'}));
      }
      if(url.pathname.startsWith('/audit/glyphs/')){
        // Valid synthetic fontstack protobuf. No hosted glyphs or geographic tiles.
        // A zero-size glyph makes the SDK glyph array explicit; empty bytes do not.
        const parts=url.pathname.split('/'),font=Buffer.from(decodeURIComponent(parts[3])),range=Buffer.from(parts[4].replace('.pbf',''));
        const stack=Buffer.concat([Buffer.from([10,font.length]),font,Buffer.from([18,range.length]),range,Buffer.from([26,14,8,0,18,0,24,0,32,0,40,0,48,0,56,0])]);
        res.writeHead(200,{'Content-Type':'application/x-protobuf'});return res.end(Buffer.concat([Buffer.from([10,stack.length]),stack]));
      }
      let file=path.resolve(root,'.'+decodeURIComponent(url.pathname));
      if(!file.startsWith(root+path.sep)){res.writeHead(403);return res.end();}
      if(!(await fs.stat(file).catch(()=>null))?.isFile())file=path.join(root,'index.html');
      const ext=path.extname(file),types={'.js':'text/javascript','.css':'text/css','.svg':'image/svg+xml','.webp':'image/webp','.png':'image/png','.woff2':'font/woff2'};
      res.setHeader('Content-Security-Policy',"default-src 'self' blob: data:; connect-src 'self' blob:; script-src 'self' 'unsafe-inline' blob:; style-src 'self' 'unsafe-inline'; worker-src 'self' blob:; img-src 'self' data: blob:; font-src 'self' data:");
      res.setHeader('Content-Type',types[ext]??'text/html; charset=utf-8');
      let body=await fs.readFile(file);
      if(file.endsWith('index.html')){
        const shim=`<script>localStorage.setItem('auth_token','synthetic-audit-only');localStorage.setItem('i18nextLng','es');localStorage.setItem('geonity:appearance','light');const auditFetch=window.fetch.bind(window);window.fetch=(input,init)=>{const u=new URL(typeof input==='string'?input:input.url,location.href);if(u.origin!==location.origin){if(u.hostname.endsWith('mapbox.com')&&u.pathname.includes('/styles/'))return Promise.resolve(new Response(JSON.stringify({version:8,glyphs:location.origin+'/audit/glyphs/{fontstack}/{range}.pbf',sources:{},layers:[{id:'audit-neutral',type:'background',paint:{'background-color':'#e7eeed'}}]}),{status:200,headers:{'Content-Type':'application/json'}}));return Promise.reject(new Error('Audit blocks external network'));}return auditFetch(input,init);};</script>`;
        body=Buffer.from(body.toString('utf8').replace('<head>','<head>'+shim).replace(/<title>.*?<\/title>/,'<title>Geonity · SINTÉTICO · Sin API real</title>'));
      }
      res.end(body);
    }catch{res.writeHead(500);res.end('Synthetic server error; no upstream.');}
  });
  await new Promise(resolve=>server.listen(port,'127.0.0.1',resolve));
  const origin=`http://127.0.0.1:${server.address().port}`;
  return {origin,requests,server,async close(){await new Promise(resolve=>server.close(resolve));if(output)await fs.writeFile(output,JSON.stringify({origin,realBackendWrites:0,requests},null,2));}};
}
if(process.argv[1]===fileURLToPath(import.meta.url)){
  const audit=await serveAudit({port:Number(process.env.SCIENTIFIC_AUDIT_PORT??5273),output:process.env.SCIENTIFIC_AUDIT_REQUESTS});
  console.log(audit.origin+'/audit-info');
  for(const signal of ['SIGINT','SIGTERM'])process.on(signal,()=>audit.close().finally(()=>process.exit()));
}
