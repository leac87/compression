// An eight-state source. Each bit in a cell mask denotes one source value.
import assert from 'node:assert/strict';
export const seq=n=>Array.from({length:n},(_,i)=>i);
export const sum=a=>a.reduce((v,x)=>v+x,0);
export const S=seq(8),FULL=255;
export const cells=seq(256).map(m=>S.filter(i=>(m>>i)&1));
export const id=labels=>labels.join(',');
export const parts=[];
function visit(left,ls){
  if(!left){parts.push(ls);return}
  const pivot=left&-left;
  for(let a=left;a>0;a=(a-1)&left)if(a&pivot)visit(left^a,[...ls,a]);
}
visit(FULL,[]);
export const index=new Map(parts.map((x,i)=>[id(x),i]));
assert.equal(parts.length,4140);assert.equal(index.size,4140);
export function optimize(costs){
  // Exact label count. Canonical pivot avoids counting permutations.
  const dp=seq(9).map(()=>Array(256).fill(null));
  dp[0][0]={cost:0,ls:[]};
  for(let k=1;k<=8;k++)for(let m=1;m<=255;m++){
    if(cells[m].length<k)continue;
    for(let a=m;a;a=(a-1)&m){
      if(!(a&(m&-m)))continue;
      const b=dp[k-1][m^a];
      if(!b)continue;
      const v=costs[a]+b.cost;
      if(!dp[k][m]||v<dp[k][m].cost)dp[k][m]={cost:v,ls:[a,...b.ls]};
    }
  }
  return dp.slice(1).map(d=>d[255]);
}
export const lookup=ls=>S.map(i=>ls.findIndex(m=>m>>i&1));
