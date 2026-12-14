import fs from 'node:fs';
const file=new URL('../tests/fixtures/synthetic-main-pages.json',import.meta.url);
const topics=Array.from({length:17},(_,i)=>({id:i+1,topic:`Synthetic topic ${i+1}`,project_count:8}));
const orgTypes=Array.from({length:6},(_,i)=>({id:i+1,type:`Synthetic organization type ${i+1}`}));
const organizations=Array.from({length:16},(_,i)=>({id:31+i,principalName:`Synthetic organization ${i+1}`,description:'Generated organization for isolated review.',logo:'/synthetic/checkpoint-image.svg',cover:'/synthetic/checkpoint-image.svg',type:[orgTypes[i%6]],is_global:true,countries:[],project_count:2,is_creator:i===0,is_admin:i===0,is_member:i<2}));
const projects=Array.from({length:8},(_,i)=>({id:11+i,name:`Synthetic project ${i+1}`,description:'Generated project for isolated review.',cover:[{image:'/synthetic/checkpoint-image.svg'}],total_likes:2+i,contributions:5+i,observation_count:5+i,topic:[topics[i%17],topics[(i+1)%17],topics[(i+2)%17]],is_global:true,countries:[],is_private:false,ended:i===7,draft:false,allowed_platforms:'all',field_form:120,published_at:'2026-11-01T10:00:00Z',last_observation:'2026-12-10T10:00:00Z',created_at:'2026-11-01T10:00:00Z',updated_at:'2026-12-10T10:00:00Z',organizations:[organizations[i%16]],is_creator:i===0,is_admin:i===0,is_member:true}));
const generated=JSON.stringify({provenance:'Generated from fixed constants for isolated tests. No API responses, historical record values or external images are used.',projects,organizations,topics,orgTypes,countries:[{country:'ES',count:4},{country:'PT',count:4}]},null,2)+'\n';

if(process.argv.includes('--check')){if(fs.readFileSync(file,'utf8')!==generated)throw Error('Synthetic fixture differs from fixed generator');console.log('Synthetic fixture matches fixed constants.');}
else fs.writeFileSync(file,generated);
