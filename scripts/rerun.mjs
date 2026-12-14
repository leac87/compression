// Replay a group with pinned public source JPEGs in a directory, no geometry
// fitting or data downloads required. Example: node scripts/rerun.mjs T01 5 path
import {readFile} from 'node:fs/promises';
import {join,resolve} from 'node:path';
import assert from 'node:assert/strict';
import {root,app,code,sha,parse,inner} from '../src/archive.mjs';
const read=async f=>JSON.parse(await readFile(join(root,'results',f+'.json')));
const [id,k,folder]=process.argv.slice(2);
const mode=Number(k);
assert(folder&&Number.isInteger(mode),'Usage: node scripts/rerun.mjs GROUP MODE IMAGE_DIRECTORY');
const {rows,members}=await read('sources'),group=members.find(z=>z.id===id);assert(group);
const fresh=id.startsWith('F');
const prev=await read('public/'+id+'-m'+k).catch(async e=>{
 if(e.code!=='ENOENT')throw e;
 return fresh?(await read(id)).results.find(z=>z.mode===mode):await read(id+'-m'+k);
});
assert.equal(sha(await readFile(app(mode))),prev.model);
const originals=[],prior=[],files=[];
for(const f of group.records){
 const src=rows.find(z=>z.id===f.id),name=f.id+'.jpg',path=resolve(folder,name);
 const b=await readFile(path);assert.equal(sha(b),src.sha256);
 const side=f.field?await readFile(join(root,f.field)):Buffer.alloc(0);
 assert.equal(sha(side),f.fieldHash);
 originals.push(b);files.push(path);prior.push({type:f.field?22:21,ref:f.ref,side,name,size:b.length,hash:sha(b)});
}
const bytes=await code(mode,prior,files);
assert.equal(sha(bytes),prev.sha);
for(const [i,m] of parse(bytes).members.entries()){
 const restored=await inner(mode,m.side,files[m.ref],null,m.packed);
 assert(originals[i].equals(restored));
}
console.log('Verified',id,'mode',mode,bytes.length,'bytes',prev.sha);
