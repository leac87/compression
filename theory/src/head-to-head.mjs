// Cost-matched, adaptive ideal length versus exact literal-length search.
// Both methods receive only ordered X,Y, use all data and pay the same headers.
// The ideal method must agree with the high precision independent ranking.
import {readFile,writeFile} from 'node:fs/promises';
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {cpus} from 'node:os';
import {parts,cells,seq,index,id,sum} from '../budget-lab/src/partition.mjs';
import {overhead,entropyStream,pack,unpack} from '../budget-lab/src/packet.mjs';
import {encodeAllCaps} from '../budget-lab/src/bytes.mjs';
const url=s=>new URL('../'+s,import.meta.url);
const [{pairs},ideal,bytes]=await Promise.all(['budget-lab/results/counts','results/ideal','budget-lab/results/byte-bounds'].map(async k=>JSON.parse(await readFile(url(k+'.json')))));
const g=await Promise.all(pairs.filter(x=>x.split!=='control').map(async r=>{
 const xy=await readFile(url('budget-lab/work/'+r.id+'.xy'));
 assert.equal(createHash('sha256').update(xy).digest('hex'),r.xy);
 return {X:xy.subarray(0,r.n),Y:xy.subarray(r.n),name:r.id};
}));
const odd=[0],even=[0];
function score(H,n) {
 for(let i=odd.length-1;i<n;i++){
  odd.push(odd[i]+Math.log2(1+2*i));even.push(even[i]+Math.log2(8+2*i));
 }
 return cells.map(c=>{
   const h=seq(8).map(y=>sum(c.map(x=>H[8*x+y])));
   return even[sum(h)]-sum(h.map(y=>odd[y]));
 });
}
function estimate(X,Y){
 const H=Array(64).fill(0);
 for(let i=0;i<X.length;i++)H[X[i]*8+Y[i]]++;
 const costs=score(H,X.length),win=Array(8).fill(0),best=Array(8).fill(Infinity);
 for(let i=0;i<parts.length;i++){
  const p=parts[i],k=p.length-1;
  let v=8*overhead(k+1);
  for(let m of p)v+=costs[m];
  if(v<best[k]){best[k]=v;win[k]=i}
 }
 const streams=[],records=[],packets=[];
 for(let k=0;k<8;k++){
  if(k&&best[k-1]<best[k]){best[k]=best[k-1];win[k]=win[k-1]}
  const p=parts[win[k]];
  for(let m of p)streams[m]??=entropyStream(X,Y,m);
  packets.push(pack(X,Y,p,streams));
  records.push({index:win[k]});
 }
 return {records,packets};
}
const doAll=(fn)=>g.map(({X,Y})=>fn(X,Y));
function check(values,mode){
 let streams=0,tot=0;
 for(const [j,{X,Y,name}] of g.entries()){
   const v=values[j];
   const ref=ideal.rows.find(t=>t.id===name);
   const rec=bytes.rows.find(t=>t.id===name).records;
   const masks=new Set();
   for(let i=0;i<8;i++){
    const rule=v.records[i].index,c=ref.caps[i],packet=v.packets[i];
    assert.equal(rule,index.get(id(c[mode])));
    assert.equal(packet.length,mode==='ideal'?c.ideal_bytes:c.actual);
    assert(unpack(X,packet).equals(Y));tot++;
    if(mode==='exact')assert.deepEqual(v.records[i],rec[i]);
    parts[rule].forEach(m=>masks.add(m));
   }
   streams+=masks.size;
 }
 return {streams,tot};
}
const modes={ideal:estimate,exact:encodeAllCaps};
const stats={};
for(const [mode,fn] of Object.entries(modes))stats[mode]=check(doAll(fn),mode);
const runs=[];
for(let i=0;i<10;i++){
 const row={};
 const v={};
 for(let mode of (i%2?['exact','ideal']:['ideal','exact'])){
  const t=performance.now();v[mode]=doAll(modes[mode]);row[mode]=performance.now()-t;
 }
 for(let k of Object.keys(modes))check(v[k],k);
 runs.push(row);
}
const summarize=k=>{let s=runs.map(r=>r[k]).sort((a,b)=>a-b);return {min:s[0],median:(s[4]+s[5])/2,max:s[9]}};
const result={runtime:process.version,cpu:cpus()[0].model,n:g.length,units:'ms for 19 in-memory pairs at all eight caps',outputs:stats,
 ideal:summarize('ideal'),exact:summarize('exact'),runs};
result.slowdown=result.exact.median/result.ideal.median;
console.log(JSON.stringify({...result,runs:undefined}));
await writeFile(url('results/head-to-head.json'),JSON.stringify(result,null,2)+'\n');
