import {test} from 'node:test'
import assert from 'node:assert/strict'
import {greetingPeriod,welcomeForBrowser} from '../src/components/home/home-greeting.ts'
test('Device-hour boundaries use morning, afternoon and night without a timer',()=>{
 for(const [hour,period]of [[0,'night'],[5,'night'],[6,'morning'],[11,'morning'],[12,'afternoon'],[20,'afternoon'],[21,'night'],[23,'night']])assert.equal(greetingPeriod(hour),period)
})
test('Welcome is account scoped, read-only for Strict Mode, stable in the tab and optional without storage',()=>{
 const persistent=new Map(),session=new Map()
 globalThis.localStorage={getItem:k=>persistent.get(k)??null}
 globalThis.sessionStorage={getItem:k=>session.get(k)??null}
 assert.equal(welcomeForBrowser(1),true);assert.equal(welcomeForBrowser(1),true)
 assert.equal(persistent.size,0)
 persistent.set('geonity.home.seen.v1:1','1');session.set('geonity.home.session.v1:1','welcome')
 assert.equal(welcomeForBrowser(1),true)
 session.clear();assert.equal(welcomeForBrowser(1),false);assert.equal(welcomeForBrowser(2),true)
 globalThis.sessionStorage={getItem:()=>{throw Error('blocked')}}
 assert.equal(welcomeForBrowser(1),false)
 delete globalThis.localStorage;delete globalThis.sessionStorage
})
