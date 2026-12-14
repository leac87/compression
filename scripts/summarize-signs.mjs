// Check all locked pilot evidence before printing the table.
import {readFile,writeFile} from 'node:fs/promises';
import {join} from 'node:path';
import assert from 'node:assert/strict';
import {app,root,sha} from '../src/archive.mjs';
const ids=['T01','T04','T07','T09'],modes=[5,9,29,28,25];
const file=(tag,id,m)=>join(root,'timings',tag,id+'-m'+m+'-verify.json');
const read=async (tag,id,m)=>JSON.parse(await readFile(file(tag,id,m)));
const engines=Object.fromEntries(await Promise.all(modes.map(async m=>{
  const b=await readFile(app(m));return [m,{size:b.length,sha256:sha(b)}];
})));
const s=n=>n.toLocaleString('en-US');
const groups=await Promise.all(ids.map(async id=>{
  const runs=await Promise.all(modes.map(m=>read(m===5?'v5':'locked',id,m)));
  const [base,full]=runs;
  const data={id,bytes:{},extra:{},original:0};
  const prev=JSON.parse(await readFile(join(root,'results',id+'-m5.json')));
  assert.equal(prev.sha,base.archiveSha256);
  data.original=prev.original;
  for(const [k,r] of runs.entries()){
    assert.equal(modes[k],r.mode);
    assert.equal(r.appSha256,engines[r.mode].sha256);
    assert.equal(r.id,id);assert(r.verified);assert.equal(r.task,'verify');
    assert.equal(r.bytes+r.gain,base.bytes);
    assert.equal(r.info.length,base.info.length);
    for(const [i,f] of r.info.entries()){
      for(const key of ['name','sha','side','ref'])assert.equal(f[key],base.info[i][key]);
      assert.equal(f.now+f.gain,base.info[i].now);
    }
    const framing=r.bytes-r.info.reduce((sum,x)=>sum+x.now+x.side,0);
    assert.equal(framing,base.bytes-base.info.reduce((sum,x)=>sum+x.now+x.side,0));
    data.bytes[r.mode]=r.bytes;data.extra[r.mode]=r.bytes-full.bytes;
  }
  data.archiveSHA256=full.archiveSha256;
  return data;
}));
const totals={original:groups.reduce((a,r)=>a+r.original,0),bytes:{},extra:{}};
for(const m of modes){
  totals.bytes[m]=groups.reduce((a,r)=>a+r.bytes[m],0);
  totals.extra[m]=groups.reduce((a,r)=>a+r.extra[m],0);
}
const normal=await read('locked','T01',9);
const fallback=await read('scalar','T01',9);
assert(fallback.verified);assert.equal(normal.archiveSha256,fallback.archiveSha256);
assert.equal(fallback.appSha256,engines[9].sha256);
const trials={};
const median=values=>values.toSorted((a,b)=>a-b)[1];
for(const m of [5,9]){
  const records=await Promise.all([1,2,3].map(n=>read('paired-'+n,'T01',m)));
  const expected=await read(m===5?'v5':'locked','T01',m);
  for(const t of records){
    assert(t.verified&&t.jobs===1);
    assert.equal(t.appSha256,engines[m].sha256);
    assert.equal(t.archiveSha256,expected.archiveSha256);
  }
  trials[m]={enc:records.map(r=>r.enc),dec:records.map(r=>r.dec),
    medianEncodeMs:median(records.map(r=>r.enc)),medianDecodeMs:median(records.map(r=>r.dec))};
}
const manifest={groups,totals,trials,engines,timingLimit:'Wall time with other laptop jobs running. Not a quiet speed benchmark.',sameT01ScalarHash:normal.archiveSha256};
await writeFile(join(root,'timings','signs.json'),JSON.stringify(manifest,null,2)+'\n');
const lines=['# Sign-model pilot','',
'Four earlier development groups, eight public JPEGs, fixed reference fields and coding order. Each row counts the entire archive. The installed reader is excluded. Every member was unpacked in a fresh process and compared with its complete source bytes. The new variants were selected on these groups. These are development measurements.','',
'| Group | Mode 5 | Mode 9 | Saved vs 5 | Mode 29 | Mode 28 | Mode 25 |','|---|---:|---:|---:|---:|---:|---:|'];
for(const d of [...groups,{...totals,id:'Total'}]){
  const b=d.bytes;
  lines.push('| '+[d.id,...[b[5],b[9],b[5]-b[9],b[29],b[28],b[25]].map(s)].join(' | ')+' |');
}
lines.push('','Mode 9 saved '+s(totals.extra[5])+' bytes over mode 5, or '+(100*totals.extra[5]/totals.bytes[5]).toFixed(4)+'% of the earlier archives. [Method and controls](SignModel.md).','',
'| Comparison archive | Bytes in comparison minus mode 9 | Difference as % of comparison |',
'| --- | ---: | ---: |');
for(const [m,title] of [[29,'29, both new normal differences removed'],[28,'28, far normal difference removed'],[25,'25, nonlinear tangential votes removed']]){
  lines.push('| '+title+' | '+s(totals.extra[m])+' | '+(100*totals.extra[m]/totals.bytes[m]).toFixed(4)+'% |');
}
lines.push('','Positive differences mean mode 9 used fewer bytes. The comparisons overlap. Each has the same framing, maps and order. They do not isolate a general mathematical property.','',
'## Timing during concurrent laptop activity','',
'Each T01 trial used one local worker. Other research jobs ran concurrently on the same machine. Projection and independent decoder-process launch are included, field fitting is excluded. Alternating trial order was 5 then 9, 9 then 5, and 5 then 9. The table gives milliseconds. Use a separate quiet run to estimate a speed ratio.','',
'| Mode | Encode times | Median | Decode times | Median |','|---|---|---:|---|---:|');
for(const m of [5,9]){
  const t=trials[m];
  lines.push('| '+[m,t.enc.join(', '),t.medianEncodeMs,t.dec.join(', '),t.medianDecodeMs].join(' | ')+' |');
}
lines.push('','The mode 9 T01 archive also matched its regular SHA-256 with PJA_NOASM and PJA_NOAVX2 both set to 1. This test covers one reference-bearing pair. The [structured report](../timings/signs.json) includes binary hashes and all archive byte totals.','');
await writeFile(join(root,'notes','SignPilot.md'),lines.join('\n'));
console.log(JSON.stringify({totals,trials}));
