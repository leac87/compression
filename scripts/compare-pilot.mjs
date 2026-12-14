// Offline pilot report. Run after the three verified four-group replays.
import {readFile,writeFile} from 'node:fs/promises';
import {join} from 'node:path';
import assert from 'node:assert/strict';
import {root,app,sha} from '../src/archive.mjs';
const ids=['T01','T04','T07','T09'];
const read=async (tag,id,m)=>JSON.parse(await readFile(join(root,'timings',tag,id+'-m'+m+'-verify.json')));
const modes=[5,9,29];
const hashes=Object.fromEntries(await Promise.all(modes.map(async m=>[m,sha(await readFile(app(m)))])));
const rows=await Promise.all(ids.map(async id=>{
 const runs=await Promise.all(modes.map(m=>read(m===5?'v5':'locked',id,m)));
 const [base,full,ablate]=runs;
 for (const r of runs){
   assert.equal(r.appSha256,hashes[r.mode]);
   assert.equal(r.id,id);assert(r.verified);assert.equal(r.task,'verify');
   assert.equal(r.bytes+r.gain,base.bytes);
   assert.equal(r.info.length,base.info.length);
   for(const [i,f] of r.info.entries()){
     for(const key of ['name','sha','side','ref'])assert.equal(f[key],base.info[i][key]);
     assert.equal(f.now+f.gain,base.info[i].now);
   }
 }
 const framing=base.bytes-base.info.reduce((sum,x)=>sum+x.now+x.side,0);
 for (const r of runs)assert.equal(framing,r.bytes-r.info.reduce((sum,x)=>sum+x.now+x.side,0));
 return {id,baseline:base.bytes,full:full.bytes,noAdditionalDerivatives:ablate.bytes,
         gain:base.bytes-full.bytes,derivativeGain:ablate.bytes-full.bytes,framing,
         individual:full.info.map((r,i)=>({name:r.name,side:r.side,payload:r.now,gain:r.gain,derivativeGain:ablate.info[i].now-r.now}))};
}));
const sum=k=>rows.reduce((a,r)=>a+r[k],0);
const totals=Object.fromEntries(['baseline','full','noAdditionalDerivatives','gain','derivativeGain','framing'].map(k=>[k,sum(k)]));
totals.percent=totals.gain*100/totals.baseline;
totals.derivativePercent=totals.derivativeGain*100/totals.noAdditionalDerivatives;
await writeFile(join(root,'timings','pilot.json'),JSON.stringify({hashes,rows,totals},null,2)+'\n');
console.log(totals);
