// Find a small pair of sequences with exactly the same joint histogram
// and a strict reversal of the optimal *number* of contexts.
// With just two occupied input words, only pool and split can be optimal.
import {pack,unpack} from '../budget-lab/src/packet.mjs';
import {writeFile} from 'node:fs/promises';
import assert from 'node:assert/strict';
let seed=514907;
const rnd=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296);
const shuffle=a=>{for(let i=a.length-1;i>0;i--){let j=Math.floor(rnd()*(i+1));[a[i],a[j]]=[a[j],a[i]]}};
const rep=(n,y)=>Array(n).fill(y);
const strategies=[[255],[253,2]];
function trial(X,Y) {
  const costs=strategies.map(c=>pack(X,Y,c).length);
  return {X:X.toString('hex'),Y:Y.toString('hex'),pooled:costs[0],split:costs[1]};
}
let last=0;
const log=new Float64Array(600).map((_,i)=>Math.log2(i));
function ideal(c){
  let l=0,t=8;
  for(const a of c)for(let j=0;j<a;j++){l+=log[t]-log[2*j+1];t+=2}
  return l
}
const N=128;
outer:for(let n=32;n<=220;n++)for(let m=Math.ceil(n/4);m<=n/2;m++)for(let a=0;a<=m/3;a++)for(let b=0;b<=(n-m)/3;b++){
 const A=[m-a,a],B=[b,n-m-b];
 const c=ideal(A),d=ideal(B),e=ideal([m-a+b,n-m-b+a]);
 const up=x=>Math.ceil(x/8),amb=x=>up(x+2.01)-up(x-.01);
 const gap=up(e)-up(c)-up(d)-3;
 if(gap+amb(e)<1||gap-amb(c)-amb(d)>-1)continue;
 const X=Buffer.from(Array.from({length:n},(_,i)=>i<m?0:1));
 let u=[...rep(m-a,0),...rep(a,1)],v=[...rep(b,0),...rep(n-m-b,1)];
 let pool,split;
 for(let t=0;t<N;t++){
   shuffle(u);shuffle(v);
   const Y=Buffer.from([...u,...v]);
   const r=trial(X,Y);
   if(r.pooled<r.split)pool=r;
   if(r.pooled>r.split)split=r;
   last++;
   if(pool&&split){
     for(let w of [pool,split]){
       const Z=Buffer.from(w.Y,'hex');
       const counts=[0,0,0,0];Z.forEach((y,i)=>counts[2*X[i]+y]++);
       assert.deepEqual(counts,[...A,...B]);
       for(let strategy of strategies)assert(unpack(X,pack(X,Z,strategy)).equals(Z));
     }
     let out={n,m,A,B,pool,split,idealBits:[c,d,e],last};
     console.log(JSON.stringify(out));
     await writeFile(new URL('../results/reversal.json',import.meta.url),JSON.stringify(out,null,2)+'\n');
     break outer
   }
 }
}
