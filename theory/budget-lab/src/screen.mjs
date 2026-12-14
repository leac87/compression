// Compare nested numerical screens on the same conditional distributions.
// The reference optima are independently certified with rational intervals.
import {createHash} from 'node:crypto';
import {readFile,writeFile} from 'node:fs/promises';
import assert from 'node:assert/strict';
import {S,cells,parts,seq,id,index,sum} from './partition.mjs';
const path=f=>new URL('../results/'+f+'.json',import.meta.url);
const read=async f=>JSON.parse(await readFile(path(f)));
const [{pairs},cert,streams]=await Promise.all(['counts','certificates','streams'].map(read));
const log=Math.log,xlog=x=>x?x*log(x):0,H=q=>-sum(q.map(xlog));
const psi=x=>Math.LN2-H([(1+x)/2,(1-x)/2]);
const sign=(x,j)=>1-2*(x>>j&1);
const tol=1e-10;
const checks=[];
const perms=[[0,1,2],[0,2,1],[1,0,2],[1,2,0],[2,0,1],[2,1,0]];
for(const x of pairs){
  const {r}=x,counts=x.counts.map(n=>n/x.cut),a=r.map(v=>v*v),t=sum(a);
  const W=S.map(i=>S.map(j=>r.reduce((q,b,k)=>q*(1+b*sign(i^j,k))/2,1)));
  const noise=H(W[0]),cap=2*sum(r.map(psi));
  const C=S.map(m=>H(S.map(y=>(W[0][y]+W[m][y])/2))-noise);
  const M=cap-t+Math.max(...S.map(m=>sum(a.filter((_,i)=>m>>i&1))-2*C[m]));
  const scores=cells.map((c,m)=>{
    if(!c.length)return null;
    const w=sum(c.map(i=>counts[i]));
    assert(w>0);
    const mu=r.map((_,j)=>sum(c.map(i=>counts[i]*sign(i,j)))/w);
    const q=sum(a.map((z,j)=>z*mu[j]**2));
    const lo=2*sum(r.map((z,j)=>psi(z*mu[j])));
    const actual=2*(3*Math.LN2-H(S.map(y=>sum(c.map(i=>counts[i]*W[i][y]))/w)));
    function upper(order,direct){
      let v=cap,h=0;
      for(const j of order){
        if(direct){
          const info=k=>H(S.map(y=>(1+mu[j])/2*W[0][y]+(1-mu[j])/2*W[k][y]));
          v-=2*(info(h|1<<j)-info(h));
        }else v-=2*(1-mu[j]**2)*(C[h|1<<j]-C[h]);
        h|=1<<j;
      }
      return v;
    }
    const hi=Math.min(...perms.map(order=>upper(order,false)));
    const strong=Math.min(...perms.map(order=>upper(order,true)));
    assert(q<=lo+tol&&lo<=actual+tol&&actual<=strong+tol&&strong<=hi+tol&&hi<=q+M+tol);
    return {q:q*w,lo:lo*w,actual:actual*w,hi:hi*w,strong:strong*w};
  });
  const v=parts.map((ls,i)=>{
    const o={k:ls.length,i};
    for(const key of ['q','lo','actual','hi','strong'])o[key]=sum(ls.map(m=>scores[m][key]));
    return o;
  });
  const solved=cert.rows.find(z=>z.id===x.id).solutions;
  const bank=streams.find(z=>z.id===x.id);
  const stats=seq(8).map(i=>{
    const pool=v.filter(s=>s.k<=i+1);
    const max=k=>Math.max(...pool.map(s=>s[k]));
    const b=max('q'),f=max('lo'),z=max('actual');
    const win=solved.fitted[i].MI.index,emp=solved.training[i].MI.index;
    assert(Math.abs(v[win].actual-z)<tol);
    const rawD=(Number(solved.fitted[i].MI.lower)/Number(cert.scale))*2;
    assert(Math.abs(rawD+v[0].actual-z)<tol);
    const keep=[pool,pool.filter(s=>s.q+t*t+tol>=b),pool.filter(s=>s.q+M+tol>=b),
      pool.filter(s=>s.hi+tol>=f),pool.filter(s=>s.strong+tol>=f)];
    for(const list of keep)assert(list.some(s=>s.i===win));
    const bytes=j=>42+3*(parts[j].length-1)+sum(parts[j].map(m=>bank.lengths[m]));
    const remaining=solved.fitted[i].remaining;
    assert.equal(remaining,keep.at(-1).length);
    assert.equal(createHash('sha256').update(keep.at(-1).map(s=>s.i).join(',')).digest('hex'),solved.fitted[i].keepHash);
    const screenedBytes=Math.min(...keep.at(-1).map(s=>bytes(s.i)));
    const loss=screenedBytes-bank.capped[i].bytes;
    assert(loss>=0);
    return {k:i+1,screenedBytes,loss,counts:keep.map(c=>c.length),win,emp,modelBytes:bytes(win),empBytes:bytes(emp),
      capBytes:bank.capped[i].bytes,fixedBytes:bank.exact[i].bytes};
  });
  checks.push({id:x.id,split:x.split,M,stats});
}
const summary={};
for(const [key,g] of Object.entries({...Object.groupBy(checks,x=>x.split),related:checks.filter(x=>x.split!=='control')})){
  const b=streams.filter(x=>g.some(y=>y.id===x.id));
  const rules=Object.fromEntries(['leading','fitted','center','majority'].map(k=>[k,sum(b.map(x=>x.rules[k].bytes))]));
  const budgets=seq(8).map(i=>{
    const v=g.map(x=>x.stats[i]);
    return {k:i+1,misses:v.filter(s=>s.loss>0).length,extraBytes:sum(v.map(s=>s.loss)),remaining:seq(5).map(j=>sum(v.map(x=>x.counts[j]))),
      ...Object.fromEntries(['modelBytes','empBytes','capBytes','fixedBytes'].map(k=>[k,sum(v.map(x=>x[k]))]))};
  });
  summary[key]={n:g.length,packetChecks:sum(b.map(x=>x.count)),rules,budgets};
}
console.log(JSON.stringify(summary.related,null,1));
await writeFile(path('screen'),JSON.stringify({summary,checks},null,2)+'\n');
