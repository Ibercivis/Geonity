import { test } from 'node:test'
import assert from 'node:assert/strict'
import { normalizeProfile, profileText, uniqueRows, createdProjectCount, personalObservations, profileError } from '../src/components/profile/profile-data.ts'

test('Null profile fields and literal null are empty; privacy never becomes public accidentally',()=>{
  const row=normalizeProfile({first_name:null,last_name:'null',biography:undefined,country:null,cover:'null',language:null,visibility:null})
  assert.equal(row.first_name,'');assert.equal(row.last_name,'');assert.equal(row.biography,'');assert.equal(row.country,'');assert.equal(row.cover,null);assert.equal(row.visibility,false)
})
test('Real names, biography, cover, country and privacy are preserved',()=>{
  const row=normalizeProfile({first_name:'Ana',last_name:'Ruiz',biography:'<p>Ciencia ciudadana</p>',country:{code:'CO',name:'Colombia'},cover:'/profile/cover.jpg',visibility:true})
  assert.equal(row.country,'CO');assert.equal(row.cover,'/profile/cover.jpg');assert.equal(row.biography,'<p>Ciencia ciudadana</p>');assert.equal(row.visibility,true)
  assert.equal(profileText('Null'),'Null')
})
test('Created project count excludes administered projects and duplicate records',()=>{
  assert.equal(createdProjectCount([{id:1,is_creator:true},{id:2,is_creator:false},{id:1,is_creator:true}]),1)
  assert.equal(createdProjectCount([]),0);assert.equal(createdProjectCount(undefined),null);assert.equal(createdProjectCount([{id:2}]),null)
  assert.equal(createdProjectCount(undefined,[{id:1},{id:3}]),2)
  assert.equal(createdProjectCount([{id:2,is_creator:true}],[]),0)
})
test('Personal observations exclude anonymous/other users and sort real dates',()=>{
  const rows=personalObservations([{id:1,is_mine:true,timestamp:'2026-11-01'},{id:2,is_mine:false,timestamp:'2026-11-03'},{id:3,is_anonymous:true,timestamp:'2026-11-04'},{id:4,is_mine:true,timestamp:'2026-11-02'},{id:1,is_mine:true,timestamp:'2026-11-01'}])
  assert.deepEqual(rows.map(r=>r.id),[4,1]);assert.equal(uniqueRows([{id:1},{id:1}]).length,1)
})
test('Server errors remain actionable and HTML error pages are not shown',()=>{
  assert.equal(profileError({response:{data:{biography:['Texto no válido.']}}},'Error'),'Texto no válido.')
  assert.equal(profileError({response:{data:'<html>Server error</html>'}},'Error'),'Error')
})
