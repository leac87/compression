import {readFile,writeFile} from 'node:fs/promises';
import assert from 'node:assert/strict';
const mode=Number(process.argv[2]);
assert([0,1,2,3,4,5,6,7,8,9,25,26,27,28,29,30,31,32,34,35,36,37,38,39,40].includes(mode));
let src=await readFile(new URL(mode<=3||[8,30,31,32,34,35].includes(mode)?'../src/signed-v1.h':'../src/relation.h',import.meta.url),'utf8');
src=src.replace('int l,int a,int hasRef,int ref){','int l,int a,int hasRef,int ref,int amp){');
if(mode===8) {
 // Compare against model 2. Identical sign support, magnitude addresses,
 // number of features, probability table shape, priors and learning.
 const line='int t=trip(b,c,f);';
 assert.equal(src.split(line).length,2);
 src=src.replace(line,'int t=(b && c && f)?nzsign(b):0;');
}
// Controls adapted from Fig. 4 of Ponomarenko et al., LNLA 2008.
// Mode 30 retains only the contiguous three-neighbor product.
// Mode 32 matches the other 17 terms' masks and capacity using first signs.
if(mode===30)src=src.replace('i<18;i++','i<1;i++');
if(mode===32)src=src.replace('int t=trip(b,c,f);','int t=i==0?trip(b,c,f):((b&&c&&f)?nzsign(b):0);');
if(mode===31||mode===36||mode===40){
 // Adapt all three definitions. Missing coefficients use a third state.
 // Fit a learned intercept for each of the 27 contexts on top of mode 1 or mode 9.
 const b=src.indexOf('    int z0=');
 const a=mode===31?src.indexOf('    if(!REL_MODE || REL_MODE>=2){'):b;
 assert(a>0 && b>=a);
 src=src.slice(0,a)+`    {
        int product=trip(p[-1],p[-17],p[-16]);
        // Stored sign +1 represents a negative DCT coefficient.
        int k1=product>0?1:(product<0?0:2);
        int k2=2, k3=2;
        if(p[-2]&&nzsign(p[-3])*nzsign(p[-1])==1)k2=p[-2]>0;
        if(p[-32]&&nzsign(p[-48])*nzsign(p[-16])==1)k3=p[-32]>0;
        feature(s,${mode===31?2200:54000}+9*k1+3*k2+k3,1);
    }
`+src.slice(b);
}
// Follow-up bias controls. The earlier odd predictor can have nonzero
// residuals in its even part. One global bias and three common classes
// of magnitude/frequency conditioning probe that component directly.
if([38,39,40].includes(mode)){
 const at=src.indexOf('    int z0=');assert(at>0);
 let extra='    feature(s,57000,1);\n';
 if(mode!==38)extra+=`    {
        int size=clip(x-1,7);
        feature(s,57064+pos,1);
        feature(s,57128+size,1);
        feature(s,57144+8*freq+size,1);
        feature(s,57176+8*dens+size,1);
        feature(s,57208+8*pos+size,1);
        feature(s,57720+4*pos+dens,1);
    }
`;
 src=src.slice(0,at)+extra+src.slice(at);
}
if(mode===37){
 src=src.replace("loc[320], val[320]","loc[384], val[384]");
 // Exploratory collinear triplets. Unlike a plain 27-way table these
 // retain all signs when the two outer bits disagree. For signs A,B,C
 // the ADCTC vote B [A=C] equals (B+ABC)/2 on nonzero support.
 const at=src.indexOf('    int z0=');assert(at>0);
 src=src.slice(0,at)+`    {
        const int shifts[]={1,16,17,15,-15};
        for(int i=0;i<5;i++){
            int d=shifts[i],b=p[-d],c=p[-2*d],f=p[-3*d];
            if(!b||!c||!f)continue;
            int t=trip(b,c,f),q=nzsign(c),h=54000+512*i;
            int mag=clip(bitlen64(iabs(b)+iabs(c)+iabs(f)),8)-1;
            feature(s,h+8*scale+mag,t);
            feature(s,h+64+4*freq+dens,t);
            feature(s,h+128+8*scale+mag,q);
            feature(s,h+192+4*freq+dens,q);
            feature(s,h+256+pos,t);
            feature(s,h+320+pos,q);
        }
    }
`+src.slice(at);
}
if(mode===34||mode===35){
 src=src.replace('int16_t h[256];','int16_t h[256]; int deq[64];')
  .replace('int loc[96], val[96]', 'int loc[144], val[144]')
  .replace('static inline int phase_predict(', '#define RECT_FLAT '+Number(mode===35)+'\n#include "rectangle.h"\nstatic inline int phase_predict(')
  .replace('    int z0=T.st[base>>4],correction=0;','    s->deq[pos]=amp; rectangle_votes(s,pos,amp,scale,freq,dens);\n    int z0=T.st[base>>4],correction=0;');
 assert(src.includes('rectangle_votes')&&src.includes('deq[64]')&&src.includes('val[144]'));
}
await writeFile(new URL('../tools/condition/relation.h',import.meta.url),src);
