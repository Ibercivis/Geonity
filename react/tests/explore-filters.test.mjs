import {test} from 'node:test'
import assert from 'node:assert/strict'
import {registerHooks} from 'node:module'
import {readFileSync} from 'node:fs'
// Node supplies Vite's empty media env for pure adapter tests; application functions are unmodified.
registerHooks({resolve(specifier,context,next){if(specifier==='@/lib/utils')return next(new URL('../src/lib/utils.ts',import.meta.url).href,context);return next(specifier,context)},load(url,context,next){if(url.endsWith('/src/lib/utils.ts'))return {format:'module-typescript',source:readFileSync(new URL(url),'utf8').replace('import.meta.env.VITE_MEDIA_URL',"''"),shortCircuit:true};return next(url,context)}})
const {filterProjects,DEFAULT_FILTERS,normalize,sortProjects,suggestProjects}=await import('../src/api/explore.ts')
const rows=[{id:1,name:'Água',topic:[{id:10}],countries:['ES'],ended:false,is_private:false},{id:2,name:'Education',topic:[20],countries:['PT'],ended:false,is_private:true},{id:3,name:'Global',topic:[10,20],countries:[],is_global:true,ended:false,is_private:false},{id:4,name:'Ended',topic:10,countries:['ES'],ended:true},{id:5,name:'Draft',topic:[10],draft:true}]
const ids=f=>filterProjects(rows,{...DEFAULT_FILTERS,...f},'es',[]).map(p=>p.id)
test('single and multiple themes use OR, dimensions AND, draft exclusion and no mutation',()=>{assert.deepEqual(ids({topic:'10'}),[1,3]);assert.deepEqual(ids({topic:['10','20']}),[1,2,3]);assert.deepEqual(ids({topic:['10','20'],access:'protected'}),[2]);assert.deepEqual(ids({topic:[]}),[1,2,3]);assert.deepEqual(ids({topic:['999']}),[])})
test('country semantics retain global inclusion and exact raw country matching',()=>{assert.deepEqual(ids({country:'ES'}),[1,3]);assert.deepEqual(ids({country:'PT'}),[2,3]);assert.deepEqual(ids({country:'global'}),[3])})
test('active default and status override remain exact',()=>{assert.equal(DEFAULT_FILTERS.status,'active');assert.deepEqual(ids({status:'all'}),[1,2,3,4]);assert.deepEqual(ids({status:'ended'}),[4])})

test('draft views fail closed without an explicit authorized collection',()=>{assert.deepEqual(ids({status:'draft'}),[]);assert.deepEqual(ids({status:'all'}),[1,2,3,4])})

test('authorized drafts retain status separation, search and topic filters',()=>{const authorized=new Set([5]);const run=f=>filterProjects(rows,{...DEFAULT_FILTERS,...f},'es',[],authorized).map(p=>p.id);assert.deepEqual(run({status:'draft'}),[5]);assert.deepEqual(run({status:'all'}),[1,2,3,4,5]);assert.deepEqual(run({status:'active'}),[1,2,3]);assert.deepEqual(run({status:'ended'}),[4]);assert.deepEqual(run({status:'draft',search:'agua'}),[]);assert.deepEqual(run({status:'draft',topic:['20']}),[]);assert.deepEqual(filterProjects([...rows,{...rows[4],id:99}],{...DEFAULT_FILTERS,status:'draft'},'es',[],authorized).map(p=>p.id),[5])})
test('normalization and existing recommendations/suggestions remain compatible',()=>{assert.equal(normalize(' ÁGUA '),'agua');assert.equal(normalize('Éducation'),'education');assert.equal(normalize('Ελληνικά'),'ελληνικα');assert.deepEqual(ids({search:'AGUA'}),[1]);assert.equal(suggestProjects(rows,'agua','es')[0].id,1);const ordered=sortProjects([{...rows[0],total_likes:2},{...rows[1],total_likes:5}],'recommended');assert.deepEqual(ordered.map(p=>p.id),[2,1])})
