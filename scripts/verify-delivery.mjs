import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import {execFileSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';

const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'..');
const manifestPath='docs/delivery/design-delivery.json';
const manifest=JSON.parse(fs.readFileSync(path.join(root,manifestPath),'utf8'));
export function portableBytes(bytes) {
  try {
    const text=new TextDecoder('utf-8',{fatal:true}).decode(bytes);
    if(!text.includes('\0'))return Buffer.from(text.replaceAll('\r\n','\n'));
  } catch { /* Binary assets are hashed without conversion. */ }
  return bytes;
}
const failures=[],seen=new Set();
for(const row of manifest.files) {
  if(seen.has(row.path)||path.isAbsolute(row.path)||row.path.split('/').includes('..')) {
    failures.push('Invalid manifest path');continue;
  }
  seen.add(row.path);
  if(row.path===manifestPath)continue; // A document cannot contain its own digest.
  const file=path.join(root,row.path);
  if(!fs.existsSync(file)||!fs.lstatSync(file).isFile()){failures.push(row.path+': missing');continue;}
  const bytes=portableBytes(fs.readFileSync(file));
  const digest=crypto.createHash('sha256').update(bytes).digest('hex');
  if(digest!==row.sha256||bytes.length!==row.normalizedBytes)failures.push(row.path+': hash mismatch');
}
const git=args=>execFileSync('git',args,{cwd:root,encoding:'utf8',stdio:['ignore','pipe','pipe']});
const actual=new Set([
  ...git(['diff','--name-only','-z',manifest.base,'--']).split('\0'),
  ...git(['ls-files','--others','--exclude-standard','-z']).split('\0'),
].filter(Boolean));
for(const name of actual)if(!seen.has(name))failures.push(name+': outside selection');
for(const name of seen)if(!actual.has(name))failures.push(name+': not in delivery delta');
if(seen.size!==manifest.count)failures.push('Manifest count mismatch');
if(failures.length){console.error(failures.join('\n'));process.exitCode=1;}
else console.log(`Verified ${seen.size} selected files against ${manifest.base}; LF-normalized UTF-8 text, byte-exact binary assets.`);
