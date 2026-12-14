// Four public pilot groups, fixed paths and references. Never reads a different group.
import {readFile,writeFile,mkdir,stat} from 'node:fs/promises';
import {join,resolve} from 'node:path';
import assert from 'node:assert/strict';
import {root,app,code,sha,parse,unpack,temporary,pool,run} from '../src/archive.mjs';
const [ms=5,s='T01,T04,T07,T09',dir=process.env.PILOT_IMAGES,task='verify',jobs='1',tag='main']=process.argv.slice(2);
const modes=String(ms).split(',').map(Number);
const ids=s.split(',');
assert(dir&&modes.every(m=>Number.isInteger(m)&&m>=0&&m<=99));
assert(ids.every(g=>['T01','T04','T07','T09'].includes(g)));
assert(['verify','encode','roots'].includes(task)&&['1','2'].includes(jobs)&&/^[a-z0-9_-]+$/.test(tag));
const read=async f=>JSON.parse(await readFile(join(root,'results',f+'.json')));
const {rows,members}=await read('sources');
const dest=join(root,'timings',tag);
await mkdir(dest,{recursive:true});
const runs=await pool(modes.flatMap(mode=>ids.map(id=>({id,mode}))),Number(jobs),async({id,mode})=>{
  const [prev,exe]=await Promise.all([read(id+'-m5'),readFile(app(mode))]);
  const data=members.find(g=>g.id===id).records;
  const sample=task==='roots'?data.slice(0,1):data;
  const records=await Promise.all(sample.map(async (f,i)=>{
    const r=rows.find(z=>z.id===f.id),name=f.id+'.jpg',path=resolve(dir,name);
    assert(new RegExp('^'+id+'_[0-9]{2}[.]jpg$').test(name));
    const [bytes,side]=await Promise.all([readFile(path),f.field?readFile(join(root,f.field)):Buffer.alloc(0)]);
    assert.equal(sha(bytes),r.sha256);assert.equal(sha(side),f.fieldHash);assert.equal(name,prev.info[i].name);
    return {path,bytes,meta:{type:f.field?22:21,ref:f.ref,side,name,size:bytes.length,hash:sha(bytes)}};
  }));
  const t=performance.now(),source=await code(mode,records.map(r=>r.meta),records.map(r=>r.path)),enc=Math.round(performance.now()-t);
  const result=parse(source);
  const baseline=task==='roots'?prev.info[0].now:prev.now;
  const length=task==='roots'?result.members[0].packed.length:source.length;
  if(mode===5){
    assert.equal(length,baseline);
    if(task!=='roots')assert.equal(sha(source),prev.sha);
  }
  const info=result.members.map((m,i)=>{
    assert.equal(m.hash,records[i].meta.hash);assert.equal(m.ref,records[i].meta.ref);
    assert(m.side.equals(records[i].meta.side));
    return {name:m.name,side:m.side.length,sha:m.hash,ref:m.ref,now:m.packed.length,gain:prev.info[i].now-m.packed.length};
  });
  assert.equal(info.reduce((s,r)=>s+r.gain,0),baseline-length);
  let dec=null;
  if(task==='verify')await temporary(async d=>{
    const p=join(d,'file.rpa'),q=join(d,'decoded');await writeFile(p,source);
    const st=performance.now();
    await run(process.execPath,[join(root,'src/archive.mjs'),'unpack',p,q]);
    const restored=await Promise.all(info.map(r=>readFile(join(q,r.name))));
    for(let i=0;i<info.length;i++)assert(restored[i].equals(records[i].bytes));
    dec=Math.round(performance.now()-st);
  });
  const ledger={id,mode,task,jobs:Number(jobs),appSha256:sha(exe),appBytes:exe.length,archiveSha256:sha(source),bytes:length,baseline,gain:baseline-length,enc,dec,verified:dec!==null,info};
  await writeFile(join(dest,id+'-m'+mode+'-'+task+'.json'),JSON.stringify(ledger,null,2)+'\n');
  console.log(id,mode,length,ledger.gain,enc,dec,ledger.verified);
  return ledger;
});
for(const m of modes) {
 const logs=runs.filter(r=>r.mode===m),sum=k=>logs.reduce((a,r)=>a+r[k],0);
 console.log(JSON.stringify({mode:m,bytes:sum('bytes'),gain:sum('gain'),percent:(sum('gain')*100/sum('baseline')).toFixed(4),enc:sum('enc'),dec:sum('dec'),verified:logs.every(r=>r.verified)}));
}
