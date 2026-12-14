import {readFile,writeFile,copyFile} from 'node:fs/promises';
import assert from 'node:assert/strict';
const base=new URL('../tools/condition/',import.meta.url);
const read=async p=>(await readFile(new URL(p,base),'utf8')).replaceAll('\r','');
const write=(p,s)=>writeFile(new URL(p,base),s);
let [loop,c,pas,model]=await Promise.all(['pjav7c_loop.h','pjav7c.c','pjav7.pas','conditional.h'].map(read));
function replace(s,t,u){assert.equal(s.split(t).length,2,t);return s.replace(t,u)}
model=replace(model,'intptr_t lab_bytes(void) { return sizeof(lab_model); }','');
pas=replace(pas,'  if Length(imageReplay)>0 then begin\n    SetLength(stateBuffer,lab_bytes);',
'  SetLength(stateBuffer,lab_bytes);\n  wk.state := @stateBuffer[0];\n  if Length(imageReplay)>0 then begin');
c=replace(c,'#include "conditional.h"','#include "conditional.h"\n#include "relation.h"');
loop=replace(loop,'lab_model *phi=(lab_model*)wk->state;',`lab_model *phi=wk->projection?(lab_model*)wk->state:0;
  phase_state *ph=(phase_state*)((lab_model*)wk->state+1);`);
loop=replace(loop,'      int rem = n, ssum = 0, lastIdx = 0;',`      int rem = n, ssum = 0, lastIdx = 0;
      if(n>0 && !lb){start_phase(ph);
#if REL_MODE>=4
        grad_begin(ph);
#endif
#if REL_MODE>=9
        signal_begin(ph,haveL?coef+lbase:0,haveA?coef+abase:0,q);
#endif
      }`);
loop=replace(loop,'          int neg = ls != 1 || cs != 1 ?',`          int neg;
          if(!lb && REL_MODE>0){
            int orig=32768;
            int expert=phi?lab_probability(phi,orig):orig;
            int p=phi?lab_blend(phi,orig,expert):orig;
            int amp=(int)clip((int64_t)x*q[k],16383);
            int scored=phase_predict(ph,p,pos,x,n,haveL?coef[lbase+k]:0,haveA?coef[abase+k]:0,phi!=0,phi?ref[k]:0,amp);
#if ENC
            neg=ebit(dc,scored,v<0);
#else
            neg=dbit(dc,scored);
#endif
            if(phi)lab_observe(phi,orig,expert,neg);
            phase_update(ph,scored,neg);
            phase_set(ph,pos,neg,x);
#if REL_MODE>=4
            grad_set(ph,pos,neg,amp);
#endif
#if REL_MODE>=9
            signal_update(ph,pos,neg,amp);
#endif
          }else neg = ls != 1 || cs != 1 ?`);
loop=replace(loop,'      /* 3b. row 0 and column 0, interleaved, each predicted across its edge */',`#if REL_MODE>=9 && REL_MODE!=27
      if(!lb && !n && (erem[0] || erem[1])) signal_begin(ph,haveL?coef+lbase:0,haveA?coef+abase:0,q);
#endif
      /* 3b. row 0 and column 0, interleaved, each predicted across its edge */`);
const original=`          int neg = FN(avg2)(phi, dc, &m->esr[(((ep & 1) * 3 + sg) * PQ_BUCKETS + (pbq >> 1)) * 9 + rel],
                             &m->eSgn[((((ep * 3 + agr[et]) * 3 + sg) * 3 + s1) * 3 + s2) * 3 + clip(pb, 2)], v < 0);`;
loop=replace(loop,original,`#if REL_MODE>=9 && REL_MODE!=27
          abit_t *ca=&m->esr[(((ep & 1) * 3 + sg) * PQ_BUCKETS + (pbq >> 1)) * 9 + rel];
          abit_t *cd=&m->eSgn[((((ep * 3 + agr[et]) * 3 + sg) * 3 + s1) * 3 + s2) * 3 + clip(pb, 2)];
          int z0=T.st[ca->p >> 4], z1=T.st[cd->p >> 4];
          int orig=(int)T.sq[(z0+z1)/2 + 2048]<<4;
          int expert=phi?lab_probability(phi,orig):orig;
          int p=phi?lab_blend(phi,orig,expert):orig;
          int scored=edge_sign(ph,p,ep,x,n,(int)predQ,agr[et],lb!=0,s1-1,s2-1,
               clip(x*q[k],16383),z0,z1,lb?sgn3(lb[k])-1:0,cb?sgn3(cb[k])-1:0,
               ep>=4?b[T.unzig[u?(u-2)*8:w-2]]:0);
#if ENC
          int neg=ebit(dc,scored,v<0);
#else
          int neg=dbit(dc,scored);
#endif
          if(phi)lab_observe(phi,orig,expert,neg);
          phase_update(ph,scored,neg);
          learn(ca,neg);learn(cd,neg);
#else
${original}
#endif`);
const dcSign='        res = FN(avg2)(phi, dc, &m->dsf[(((dctx >> 1) * 9 + frac) * 3 + gl) * 3 + ga], &m->dsX[(nsg * 9 + frac) * 3 + dS], rT < 0) ? -x : x;';
loop=replace(loop,dcSign,`#if REL_MODE>=9 && REL_MODE!=27
        abit_t *ca=&m->dsf[(((dctx >> 1) * 9 + frac) * 3 + gl) * 3 + ga];
        abit_t *cd=&m->dsX[(nsg * 9 + frac) * 3 + dS];
        int z0=T.st[ca->p >> 4], z1=T.st[cd->p >> 4];
        int orig=(int)T.sq[(z0+z1)/2 + 2048]<<4;
        int expert=phi?lab_probability(phi,orig):orig;
        int p=phi?lab_blend(phi,orig,expert):orig;
        int scored=level_sign(ph,p,x,frac,dctx,dX,dS,nsg,n,(int)pred,q[0],
                         haveL?leftC->px:0,haveA?rowC[bx].px:0,ka,gl-1,ga-1,z0,z1);
#if ENC
        int neg=ebit(dc,scored,rT<0);
#else
        int neg=dbit(dc,scored);
#endif
        if(phi)lab_observe(phi,orig,expert,neg);
        phase_update(ph,scored,neg);
        learn(ca,neg);learn(cd,neg);
        res=neg?-x:x;
#else
${dcSign}
#endif`);
await Promise.all([write('pjav7c_loop.h',loop),write('pjav7c.c',c),write('pjav7.pas',pas),write('conditional.h',model),copyFile(new URL('../src/relation.h',import.meta.url),new URL('relation.h',base))]);
