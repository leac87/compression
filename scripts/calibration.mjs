// Check actual frozen mode-1 probabilities before integrating a sign product.
// Usage: node scripts/calibration.mjs SOURCE_FOLDER [ADDITIONAL_FOLDER] [--write]
import {readFile,writeFile,stat} from 'node:fs/promises';
import {join,resolve} from 'node:path';
import assert from 'node:assert/strict';
import {app,sha,run,inner,temporary,root,pool} from '../src/archive.mjs';
const argv=process.argv.slice(2),dirs=argv.filter(x=>!x.startsWith('--')).map(x=>resolve(x));
const load=async p=>JSON.parse(await readFile(join(root,'results',p+'.json')));
const {rows}=await load('sources');
const pilot=/^(T01|T04|T07|T09)_/;
const calc=([n,w,z])=>{
 if(!n)return 0;
 const p=z/(65536*n),q=w/n;
 assert(p>0&&p<1&&q>0&&q<1);
 return n*(q*Math.log2(q/p)+(1-q)*Math.log2((1-q)/(1-p)));
};
function aggregate(data){
 const c=Array.from({length:64},(_,j)=>[0,1,2].map(k=>data.reduce((s,r)=>s+r.counters[j][k],0)));
 assert(c[36][0]>0&&c[62][0]===0);
 assert.equal(c[37][0],c.slice(54,62).reduce((a,r)=>a+r[0],0));
 for(let i=0;i<18;i++)assert.equal(c[i][0],c[18+i][0]);
 for(let i=0;i<8;i++){
   assert.equal(c[38+i][0],c[46+i][0]);
   assert.equal(c[46+i][1],c[46+i][0], "a spatial vote opposed the product");
 }
 return {images:data.length,counters:c,lowerBits:[...c.slice(0,36),c[36],c[37],...c.slice(38,46)].map(x=>+calc(x).toFixed(5))};
}
async function measure(r){
 const f=r.id+'.jpg';
 const path=(await Promise.all(dirs.map(async d=>await stat(join(d,f)).then(()=>join(d,f),()=>null)))).find(Boolean);
 assert(path,'missing '+f);
 const b=await readFile(path);assert.equal(sha(b),r.sha256);
 return temporary(async d=>{
    const dest=join(d,'out.pja'),audit=join(d,'audit.bin');
    const env={...process.env,RPA_AUDIT:audit};delete env.ALBJ_REPLAY;
    await run(app(33),['a','--threads=1',path,'-o',dest],env);
    const packed=await readFile(dest);
    assert((await inner(1,Buffer.alloc(0),null,null,packed)).equals(b));
    const buf=await readFile(audit);assert.equal(buf.length,64*24);
    const counters=Array.from({length:64},(_,j)=>[0,1,2].map(k=>Number(buf.readBigUInt64LE(24*j+k*8))));
    assert(counters[36][0]>0 && counters[62][0]===0);
    console.log('verified',r.id);
    return {id:r.id,payload:sha(packed),counters};
 });
}
const data=dirs.length?await pool(rows,Number(process.env.RPA_JOBS||1),measure):(await load('calibration')).data;
const table={
 development:aggregate(data.filter(r=>pilot.test(r.id))),
 evaluation:aggregate(data.filter(r=>/^[TX]/.test(r.id)&&!pilot.test(r.id))),
 fresh:aggregate(data.filter(r=>/^F/.test(r.id))),
 controls:aggregate(data.filter(r=>/^C/.test(r.id))),
 all:aggregate(data)
};
const out={table,data};
if(argv.includes('--write')){
 assert(dirs.length);
 await writeFile(join(root,'results/calibration.json'),JSON.stringify(out,null,1)+'\n',{flag:'wx'});
}else assert.deepEqual(out,await load('calibration'));
for(const [split,v] of Object.entries(table)){
 console.log(split,v.images,'events',v.counters[36][0],'slice',v.counters[37][0],'bits',v.lowerBits[37]);
}
