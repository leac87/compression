// Compare the same eight caps with identical canonical ties. Data and the
// common packet verification are outside the timers. One-time imports excluded.
import {readFile,writeFile} from 'node:fs/promises';
import {cpus} from 'node:os';
import {createHash} from 'node:crypto';
import assert from 'node:assert/strict';
import {encodeAllCaps} from './bytes.mjs';
import {seq,parts,sum} from './partition.mjs';
import {entropyStream,overhead,pack,unpack} from './packet.mjs';
const file=f=>new URL('../'+f,import.meta.url);
const {pairs}=JSON.parse(await readFile(file('results/counts.json')));
const g=await Promise.all(pairs.filter(x=>x.split!=='control').map(async x=>{
  const data=await readFile(file('work/'+x.id+'.xy'));
  assert.equal(createHash('sha256').update(data).digest('hex'),x.xy);
  return [data.subarray(0,x.n),data.subarray(x.n)];
}));
function exhaustive(X,Y){
  const cache=[null,...seq(255).map(i=>entropyStream(X,Y,i+1))];
  const scores=parts.map(ls=>overhead(ls.length)+sum(ls.map(m=>cache[m].length)));
  const winners=seq(8).map(k=>{
    let best=0;
    for(let i=1;i<parts.length;i++)if(parts[i].length<=k+1&&scores[i]<scores[best])best=i;
    return parts[best];
  });
  return {packets:winners.map(ls=>pack(X,Y,ls,cache))};
}
const rows=[];
function compare([X,Y],reverse){
  const row={},outputs={};
  for(const name of (reverse?['limited','full']:['full','limited'])){
    const fn=name==='full'?exhaustive:encodeAllCaps;
    const start=performance.now();
    outputs[name]=fn(X,Y).packets;
    row[name]=performance.now()-start;
  }
  for(let i=0;i<8;i++){
    const orig=outputs.full[i];
    assert(orig.equals(outputs.limited[i]));
    assert(unpack(X,orig).equals(Y));
  }
  return row;
}
compare(g[0],false);
for(let i=0;i<3;i++){
  const data=g.map((pair,j)=>compare(pair,(i+j)%2));
  const record={full:sum(data.map(x=>x.full)),limited:sum(data.map(x=>x.limited))};
  rows.push(record);console.log(record);
}
const median=key=>rows.map(x=>x[key]).sort((a,b)=>a-b)[1];
const result={node:process.version,cpu:cpus()[0].model,unit:'ms',pairs:g.length,rows,ratio:median('full')/median('limited')};
await writeFile(file('results/timing.json'),JSON.stringify(result,null,2)+'\n');
