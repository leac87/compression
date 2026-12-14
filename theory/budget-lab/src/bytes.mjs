// A lower bound on the literal length of the KT arithmetic streams.
// Powers of two are exact. The remaining fixed-point mantissa is bracketed
// by rational chord interpolation and a second-derivative error bound.
import assert from 'node:assert/strict';
import {cells,parts,sum,seq} from './partition.mjs';
import {overhead,entropyStream,pack,unpack} from './packet.mjs';
const D=2**26,L=4096;
const odd=[0],even=[0];
function logUnit(a,b) {
  const K=1n<<88n;
  const up=(v,w)=>(v+w-1n)/w;
  let x=K*a/b,y=up(K*a,b),lo=0n,hi=0n;
  for(let j=1n;j<42n;j+=2n) {
    lo+=x/j;hi+=up(y,j);
    x=x*a*a/(b*b);y=up(y*a*a,b*b);
  }
  return [2n*lo,2n*hi+3n*y];
}
const [lo2,hi2]=logUnit(1n,3n);
const tab=seq(L+1).map(i=>{
  const [lo,hi]=logUnit(BigInt(i),BigInt(2*L+i));
  const a=lo*BigInt(D)/hi2;
  assert(hi*BigInt(D)<(a+2n)*lo2);
  return Number(a);
});
function lower(n){
  const k=31-Math.clz32(n),u=2**k,t=(n-u)*L,j=Math.floor(t/u);
  return k*D+tab[j]+Math.floor((tab[j+1]-tab[j])*(t-j*u)/u);
}
export function byteBounds(hist) {
  assert(hist.length===64&&hist.every(x=>Number.isInteger(x)&&x>=0));
  const n=sum(hist);assert(n>0&&n<900000);
  for(let i=odd.length-1;i<n;i++) {
    odd.push(odd[i]+lower(1+2*i)+4);
    even.push(even[i]+lower(8+2*i));
  }
  return cells.map(c=>{
    const counts=seq(8).map(y=>sum(c.map(x=>hist[8*x+y])));
    const m=sum(counts);
    // Rounding costs strictly less than 1/3 bit for this entire stream.
    const b=even[m]-sum(counts.map(z=>odd[z]));
    return Math.max(1,Math.ceil((b-Math.ceil(D/3))/(8*D)));
  });
}
export function select(bounds,getLength) {
  const table=parts.map((ls,i)=>({i,ls,low:overhead(ls.length)+sum(ls.map(m=>bounds[m]))}));
  const rows=table.sort((a,b)=>a.low-b.low||a.i-b.i);
  const lengths=new Map(),results=[];let tested=0;
  let best={bytes:Infinity};
  for(let k=1;k<=8;k++) {
    // Keep equals so the result also implements the exact canonical tie-break.
    for(const {i,ls,low} of rows) {
      if(low>best.bytes)break;
      if(ls.length!==k)continue;
      tested++;
      const bytes=overhead(k)+sum(ls.map(m=>{
        if(!lengths.has(m))lengths.set(m,getLength(m));
        return lengths.get(m);
      }));
      assert(bytes>=low);
      if(bytes<best.bytes||(bytes===best.bytes&&i<best.index))best={bytes,index:i};
    }
    results.push({...best,streams:lengths.size,tested});
  }
  return results;
}
export function encodeAllCaps(X,Y){
  const hist=Array(64).fill(0);
  assert(X.length===Y.length&&X.every(x=>x<8)&&Y.every(y=>y<8));
  for(let j=0;j<X.length;j++)hist[X[j]*8+Y[j]]++;
  const cache=[];
  const records=select(byteBounds(hist),m=>(cache[m]=entropyStream(X,Y,m)).length);
  const packets=records.map(r=>pack(X,Y,parts[r.index],cache));
  return {records,packets};
}
