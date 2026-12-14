// Offline 8x8 cosine and first-difference bases. Decoder uses the exact
// same generated integer constants, never platform trig at run time.
import {writeFile} from 'node:fs/promises';
const seq=n=>Array.from({length:n},(_,j)=>j);
function wave(f,i,deriv){
 return deriv ? Math.sin(Math.PI*(i+1)*f/8)*Math.sin(Math.PI*f/16)
       : Math.cos(Math.PI*(i+0.5)*f/8);
}
const data=[3,1,2,0].map(t=>seq(64).map(k=>seq(64).map(i=>Math.round(512*
   wave(k%8,i%8,t&1)*wave(k>>3,i>>3,t&2)))));
let c='static const int16_t gradients[4][64][64]='+JSON.stringify(data).replaceAll('[','{').replaceAll(']','}').replaceAll('},{','},\n{')+';\n';
await writeFile(new URL('../src/basis.h',import.meta.url),c);
