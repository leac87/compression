// Independent adaptive arithmetic streams, one per cell. The caller already
// has the reference sign triples X. No part of Y or of any histogram is free.
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {parts,index,id,lookup} from './partition.mjs';
const FULL=2**32,H=FULL/2,Q=FULL/4;
const digest=(X,Y)=>createHash('sha256').update(X).update(Y).digest();
export function entropyStream(X,Y,mask,payload){
  const wr=Y!==null,N=X.length;
  assert(N>0&&N<900000);
  const result=wr?Buffer.allocUnsafe(N*3+32):Buffer.alloc(N);
  const counts=[1,1,1,1,1,1,1,1];
  let total=8,lo=0,hi=FULL-1,code=0,pending=0,pos=0,byte=0,n=0;
  function get(){let i=pos++;return i<8*payload.length?(payload[i>>3]>>(7-(i&7)))&1:0}
  function emit(x){byte=2*byte+x;if(++pos%8===0){result[n++]=byte;byte=0}}
  function flush(x){emit(x);while(pending>0){emit(1-x);pending--}}
  if(!wr)for(let i=0;i<32;i++)code=2*code+get();
  for(let i=0;i<N;i++){
    if(!(mask>>X[i]&1))continue;
    let low=0,y=0,range=hi-lo+1;
    if(wr){y=Y[i];for(let j=0;j<y;j++)low+=counts[j]}
    else{
      const value=Math.floor(((code-lo+1)*total-1)/range);
      while(low+counts[y]<=value)low+=counts[y++];
      if(y>=8)throw Error('invalid arithmetic code');
      result[i]=y;
    }
    hi=lo+Math.floor(range*(low+counts[y])/total)-1;
    lo+=Math.floor(range*low/total);
    counts[y]+=2;total+=2;
    while(true){
      let off=0;
      if(hi<H){if(wr)flush(0)}
      else if(lo>=H){off=H;if(wr)flush(1)}
      else if(lo>=Q&&hi<3*Q){off=Q;if(wr)pending++}
      else break;
      lo=2*(lo-off);hi=2*(hi-off)+1;
      if(!wr)code=2*(code-off)+get();
    }
  }
  if(!wr)return result;
  pending++;flush(lo<Q?0:1);while(pos%8)emit(0);
  assert(n<=result.length);return Buffer.from(result.subarray(0,n));
}
export const overhead=k=>42+3*(k-1);
export function pack(X,Y,ls,streams=null){
  assert(X.length===Y.length&&X.every(v=>v<8)&&Y.every(v=>v<8));
  const code=index.get(id(ls));assert(Number.isInteger(code));
  const data=ls.map(m=>streams?.[m]??entropyStream(X,Y,m));
  const h=Buffer.alloc(overhead(ls.length));h.write('FBP1');h.writeUInt32LE(X.length,4);
  h.writeUInt16LE(code,8);digest(X,Y).copy(h,10);
  for(let i=0;i<data.length-1;i++)h.writeUIntLE(data[i].length,42+3*i,3);
  return Buffer.concat([h,...data]);
}
export function unpack(X,packet){
  assert(packet.length>=43&&packet.toString('ascii',0,4)==='FBP1'&&packet.readUInt32LE(4)===X.length);
  assert(X.every(v=>v<8));
  const ls=parts[packet.readUInt16LE(8)];assert(ls);
  const Y=Buffer.alloc(X.length);
  let offset=overhead(ls.length);
  for(let i=0;i<ls.length;i++){
    const end=i===ls.length-1?packet.length:offset+packet.readUIntLE(42+3*i,3);
    assert(end>offset&&end<=packet.length);
    const raw=entropyStream(X,null,ls[i],packet.subarray(offset,end));
    for(let j=0;j<X.length;j++)if((ls[i]>>X[j])&1)Y[j]=raw[j];
    offset=end;
  }
  assert(digest(X,Y).equals(packet.subarray(10,42)));
  return Y;
}
