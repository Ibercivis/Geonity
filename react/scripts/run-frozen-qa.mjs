import {spawn} from 'node:child_process';
import {serve} from './phase15-static.mjs';
const [runner,output]=process.argv.slice(2);
if(!runner||!/^[-a-z0-9]+\.mjs$/.test(runner)||!output)throw Error('Use runner.mjs fresh-output-directory');
const server=await serve(process.env.QA_BUILD??'audit/design-review-build');
try{
  const child=spawn(process.execPath,['scripts/'+runner],{stdio:'inherit',env:{...process.env,QA_ORIGIN:server.origin,QA_OUTPUT:output,QA_OFFLINE_MAP:'1'}});
  process.exitCode=await new Promise((resolve,reject)=>{child.once('error',reject);child.once('exit',code=>resolve(code??1));});
}finally{await new Promise(resolve=>server.server.close(resolve));}
