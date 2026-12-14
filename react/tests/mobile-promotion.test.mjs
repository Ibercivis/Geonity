import assert from 'node:assert/strict'
import {test} from 'node:test'
import {classifyDevice,browserDestination,safePromotionReturn,choiceLifetime,promotionKey,prefersBrowser,rememberBrowser} from '../src/lib/mobile-promotion.ts'
test('conservative device classification',()=>{
 for(const [ua,touch,expected] of [['iPhone',5,'ios'],['Android Mobile',5,'android'],['Android',5,'tablet'],['iPad',5,'tablet'],['Macintosh',5,'tablet'],['Windows NT',0,'desktop'],['Windows NT',5,'unknown'],['',0,'unknown'],['iPhone Instagram',5,'unknown'],['Android Mobile; wv)',5,'unknown']])assert.equal(classifyDevice(ua,touch),expected)
 assert.equal(classifyDevice('iPhone',5,true),'unknown')
})
test('continuation preserves repeated query and fragment, removes only app',()=>{
 assert.equal(browserDestination('/projects/12?app=1&src=x&filter=a&filter=b#section'),'/projects/12?src=x&filter=a&filter=b#section')
})
test('return allowlist rejects external and unsupported destinations',()=>{
 for(const v of ['//evil.test','/\\evil.test','https://evil.test','/projects/new','/projects/1/edit','/projects/1?app=1',{},null])assert.equal(safePromotionReturn(v),'/')
 assert.equal(safePromotionReturn('/projects/12?src=x#section'),'/projects/12?src=x#section')
 assert.equal(safePromotionReturn('/?src=x#section'),'/?src=x#section')
})
test('30 day expiry, invalid values and denied storage remain functional',()=>{
 let value=null
 globalThis.localStorage={getItem:()=>value,setItem:(k,v)=>{assert.equal(k,promotionKey);value=v}}
 assert.equal(prefersBrowser(100),false)
 value=String(100+choiceLifetime);assert.equal(prefersBrowser(100),true)
 assert.equal(prefersBrowser(101+choiceLifetime),false)
 value='invalid';assert.equal(prefersBrowser(100),false)
 globalThis.localStorage={getItem:()=>{throw Error('denied')},setItem:()=>{throw Error('denied')}}
 assert.equal(prefersBrowser(100),true);rememberBrowser(100);assert.equal(prefersBrowser(100),true)
})
