// Algebraic normalization tests. No input files. Literal integer arithmetic is
// exact in this range, including intermediate halvings in the Hlawka gap.
import assert from 'node:assert/strict'
const {abs,min,max,sign}=Math
const yes=x=>max(0,x)
const ramp=(u,d)=>(abs(u+d)-abs(u-d))/2
const real=([a,b,c,d])=>yes(min(2*min(a,b,c,d),a+b+c+d-2*max(a,b,c,d)))
const overlap=(a,b,c,d)=>yes(min(a+b,c+d)-max(abs(a-b),abs(c-d)))
const gap=(x,y,z)=>abs(x)+abs(y)+abs(z)+abs(x+y+z)-abs(x+y)-abs(x+z)-abs(y+z)
const contrast=(a,b,c,d)=>ramp(a+b+c,d)+ramp(a-b-c,d)-ramp(a-b+c,d)-ramp(a+b-c,d)
let tuples=0,assignments=0
for(let a=0;a<=12;a++)for(let b=0;b<=12;b++)for(let c=0;c<=12;c++)for(let d=0;d<=12;d++) {
 const lengths=[a,b,c,d],R=real(lengths)
 assert(R===overlap(a,b,c,d))
 assert(R===overlap(a,c,b,d))
 assert(R===overlap(a,d,b,c))
 const [h,j,k,l]=lengths.toSorted((x,y)=>x-y)
 assert(gap(h,(j+k)/2,-(h+l)/2)===R)
 assert(max(0,min(2*h,h+j+k-l))===R)
 assert(contrast(a,b,c,d)===-R)
 let raw=0,box=0
 for(const i of [-1,1])for(const j of [-1,1])for(const k of [-1,1])for(const l of [-1,1]) {
   const weight=i*j*k*l
   const sum=i*a+j*b+k*c+l*d
   raw+=weight*abs(sum)
   box+=weight*yes(sum)
   assert(contrast(i*a,j*b,k*c,l*d)===-weight*R)
   assignments++
 }
 assert(raw===-4*R)
 assert(box===-2*R)
 const r1=real([a,b,c,1])
 const triangle=min(a,b,c)>0 && 2*max(a,b,c)<=a+b+c
 assert((r1>0)===triangle)
 const slope=sign(a+b+c)+sign(a-b-c)-sign(a-b+c)-sign(a+b-c)
 assert(slope===-r1)
 tuples++
}
console.log({tuples,assignments})
