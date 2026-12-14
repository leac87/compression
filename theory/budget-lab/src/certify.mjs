// Rational interval proof of the deterministic budget optima for the observed
// finite tables. All logarithms are natural. No binary floating point is used
// in the score comparisons. Integer endpoints use a global scale of 2^176.
import {createHash} from 'node:crypto';
import {readFile,writeFile} from 'node:fs/promises';
import assert from 'node:assert/strict';
import {S,cells,parts,seq,id,index,optimize} from './partition.mjs';
const path=f=>new URL('../results/'+f,import.meta.url);
const {pairs}=JSON.parse(await readFile(path('counts.json')));
const D=1n<<176n;
const floor=(x,y)=>x>=0n?x/y:-((-x+y-1n)/y);
const ceil=(x,y)=>-floor(-x,y);
const zero=[0n,0n];
const add=([a,b],[c,d])=>[a+c,b+d];
const sub=([a,b],[c,d])=>[a-d,b-c];
const mul=([a,b],x)=>[a*x,b*x]; // x >= 0
const div=([a,b],x)=>[floor(a,x),ceil(b,x)];
const sum=xs=>xs.reduce((a,b)=>a+b,0n);
const tot=xs=>xs.reduce(add,zero);
const logUnit=(a,b)=>{ // log((b+a)/(b-a)), 0 <= a/b <= 1/3
  assert(a>=0n&&3n*a<=b);
  let p=a*D/b,q=ceil(a*D,b),z=a*a,t=b*b,v=0n,w=0n;
  for(let i=1n;i<121n;i+=2n){
    v+=p/i;w+=ceil(q,i);
    p=p*z/t;q=ceil(q*z,t);
  }
  // Remaining 2*atanh tail is at most 2*(a/b)^121/(1-(a/b)^2).
  return [2n*v,2n*w+3n*q];
};
const ln2=logUnit(1n,3n);
const memo=new Map([[0n,zero]]);
function xl(x){
  if(!memo.has(x)){
    const k=BigInt(x.toString(2).length-1),p=1n<<k;
    memo.set(x,mul(add(mul(ln2,k),logUnit(x-p,x+p)),x));
  }
  return memo.get(x);
}
const ent=mass=>sub(tot(mass.map(xl)),xl(sum(mass)));
const top=(arr,hi=0)=>arr.reduce((a,b)=>a[hi]>=b[hi]?a:b);
const cert=(rows,field)=>{
  const win=top(rows.map(z=>z[field])),j=rows.find(x=>x[field]===win);
  const other=rows.filter(x=>x!==j);
  const gap=other.length?win[0]-top(other.map(z=>z[field]),1)[1]:null;
  assert(gap===null||gap>0n,'Unresolved ordering '+field);
  return {index:j.i,ls:parts[j.i],lower:win[0].toString(),upper:win[1].toString(),gapMin:gap?.toString()??null};
};
const negative=([a,b])=>[-b,-a];
const perms=[[0,1,2],[0,2,1],[1,0,2],[1,2,0],[2,0,1],[2,1,0]];
function strictRule(n,hits,mass){
  // W scaled by n^3. The difference bitmask h identifies the positions
  // where a repeated input sign is observed. All other channels are fixed.
  const W=S.map(i=>S.map(y=>hits.reduce((p,k,j)=>p*(((i^y)>>j&1)?n-k:k),1n)));
  const noise=div(negative(ent(W[0])),n**3n);
  const capacity=mul(sub(mul(ln2,3n),noise),2n);
  const memo=new Map();
  function repetition(m,v,h){
    const key=[m,v,h].join(':');
    if(!memo.has(key)){
      const out=S.map(y=>v*W[0][y]+(m-v)*W[h][y]);
      memo.set(key,div(negative(ent(out)),m*n**3n));
    }
    return memo.get(key);
  }
  return cells.map(c=>{
    const m=sum(c.map(x=>mass[x]));
    if(m===0n)return {lo:0n,hi:0n};
    const plus=[0,1,2].map(j=>sum(c.filter(x=>!(x>>j&1)).map(x=>mass[x])));
    const marginal=tot(plus.map((v,j)=>{
      const w=v*hits[j]+(m-v)*(n-hits[j]);
      return mul(add(ln2,div(ent([w,m*n-w]),m*n)),2n);
    }));
    const increments=perms.map(order=>{
      let h=0;
      return tot(order.map(j=>{
        const z=plus[j];
        const diff=sub(repetition(m,z,h|1<<j),repetition(m,z,h));
        h|=1<<j;
        return mul(diff,2n);
      }));
    });
    const high=sub(capacity,top(increments));
    return {lo:floor(marginal[0]*m,n),hi:ceil(high[1]*m,n)};
  });
}
const stats=[];
for(const row of pairs){
  const {id:name,split,train}=row,n=BigInt(row.cut);
  const mass=row.counts.map(BigInt);
  const hits=[0,1,2].map(j=>sum(train.map((z,i)=> ((Math.floor(i/8)^i)>>j&1)?0n:BigInt(z))));
  const fitted=S.map(x=>S.map(y=>hits.reduce((p,h,j)=>p*(((x^y)>>j&1)?n-h:h),mass[x])));
  const empirical=S.map(i=>train.slice(i*8,i*8+8).map(BigInt));
  const bounds=strictRule(n,hits,mass);
  const solutions={};
  for(const [type,joint,N] of [['fitted',fitted,n**4n],['training',empirical,n]]){
    assert.equal(sum(joint.flat()),N);
    const data=cells.map(c=>{
      const z=S.map(y=>sum(c.map(x=>joint[x][y]))),t=sum(z);
      const numerator=sum([0,1,2].map(j=>sum(z.map((v,y)=>y>>j&1?v:-v))**2n));
      return {H:div(ent(z),N),Q:t===0n?zero:div([numerator*D,numerator*D],N*t)};
    });
    const norm=mul(mul(ln2,3n),2n);
    const scores=parts.map((ls,i)=>{
      const I=sub(tot(ls.map(m=>data[m].H)),data[255].H);
      const B=sub(tot(ls.map(m=>data[m].Q)),data[255].Q);
      const R=sub(mul(I,2n),B);
      const lo=sum(ls.map(m=>bounds[m].lo)),hi=sum(ls.map(m=>bounds[m].hi));
      if(type==='fitted'){
        const exact=add(norm,mul(tot(ls.map(m=>data[m].H)),2n));
        assert(lo<=exact[1]&&exact[0]<=hi);
      }
      return {i,I,B,R,neg:negative(R),k:ls.length,lo,hi};
    });
    scores[0].I=scores[0].B=scores[0].R=scores[0].neg=zero;
    const results=seq(8).map(k=>{
      const pool=scores.filter(s=>s.k<=k+1);
      const record=cert(pool,'I');
      if(type!=='fitted')return {cap:k+1,MI:record};
      const safeLo=pool.reduce((a,b)=>a>b.lo?a:b.lo,0n);
      const kept=pool.filter(z=>z.hi>=safeLo);
      const keepHash=createHash('sha256').update(kept.map(z=>z.i).join(',')).digest('hex');
      const leading=cert(pool,'B');
      assert(kept.some(z=>z.i===record.index));
      return {cap:k+1,MI:record,leading,keepHash,over:cert(pool,'R'),under:cert(pool,'neg'),remaining:kept.length,
        low:safeLo.toString(),minSlack:kept.length===pool.length?null:(safeLo-pool.filter(z=>z.hi<safeLo).reduce((a,b)=>a>b.hi?a:b.hi,-100000n*D)).toString()};
    });
    // Ties for the unique constant are common at low strengths. Compare
    // optimal costs to an independently implemented subset recursion.
    const dp=optimize(data.map(d=>-Number(d.H[0])/Number(D)));
    let best=Infinity;
    for(const k of seq(8)){
      best=Math.min(best,dp[k].cost);
      const I=Number(results[k].MI.lower)/Number(D);
      assert(Math.abs(I+best+Number(data[255].H[0])/Number(D))<1e-11);
    }
    if(type==='fitted'){
      const ls=results[1].MI.ls;
      assert.equal(ls.length===1?0:ls[1],row.best);
      const lead=results[1].leading.ls;
      assert.equal(lead.length===1?0:lead[1],row.first);
    }
    solutions[type]=results;
  }
  stats.push({id:name,split,solutions});
  console.log(name,solutions.fitted.map(q=>q.MI.index).join(' '));
}
await writeFile(path('certificates.json'),JSON.stringify({scale:D.toString(),rows:stats},null,2)+'\n');
