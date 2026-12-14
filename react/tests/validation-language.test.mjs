import{test}from'node:test'
import assert from'node:assert/strict'
import{readFileSync}from'node:fs'
import{z}from'zod'
import{configureValidationLanguage}from'../src/lib/validation-language.ts'

test('default validation follows supported UI locales and normalizes regional tags',()=>{
 const email=z.string().email(),messages=[]
 for(const lang of['es-ES','en-GB','de-DE','fr-FR','it-IT','nl-NL','pt-BR']){
  configureValidationLanguage(lang);const result=email.safeParse('invalid');assert.equal(result.success,false);messages.push(result.error.issues[0].message)
 }
 assert.equal(new Set(messages).size,7);assert.ok(messages[0].includes('correo'));configureValidationLanguage('unsupported');assert.equal(email.safeParse('invalid').error.issues[0].message,messages[1]);configureValidationLanguage('en')
})

test('all supported dictionaries contain human login and connection messages',()=>{
 for(const lang of['es','en','de','fr','it','nl','pt']){const d=JSON.parse(readFileSync(new URL('../src/locales/'+lang+'.json',import.meta.url)));for(const k of['authInvalidEmail','authPasswordRequired','authAlternativeOr','authLoginFailed','authGoogleFailed','authGoogleCancelled','authConsentFailed','apiUnavailable','close'])assert.ok(d[k],lang+': '+k)}
})
