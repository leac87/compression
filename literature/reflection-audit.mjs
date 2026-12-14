import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
import {join} from 'node:path'
import {createHash} from 'node:crypto'

// Pass the relation-lab folder. The checker reads only C constants and PJA's zigzag.
// It verifies the reflection action on the actual rounded kernels and then
// enumerates every ordered-by-scan set of four distinct interior parity classes.
if (!process.argv[2]) throw Error('Supply the path to the relation-lab folder')
const [basis,source,pas]=await Promise.all(['src/basis.h','src/relation.h','tools/pja/pas/pjajpeg.pas']
  .map(name=>readFile(join(process.argv[2],name),'utf8')))
const parse=s=>JSON.parse(s.replaceAll('{','[').replaceAll('}',']'))
const g=parse(basis.match(/gradients\[4\]\[64\]\[64\]\s*=\s*([^;]+);/)[1])
const pairs=parse(source.match(/pairs\[18\]\[2\]\s*=\s*([^;]+);/)[1])
const zigzag=pas.match(/ZIGZAG:\s*array\[0\.\.63\] of Byte\s*=\s*\(([^)]+)\)/i)[1].split(',').map(Number)
const coords=k=>[k&7,k>>3], index=(x,y)=>x+8*y, padded=k=>(k&7)+16*(k>>3)
const parity=k=>(k&1)+2*((k>>3)&1)
const sign=x=>x<0?-1:x>0?1:0
const interior=zigzag.filter(k=>coords(k).every(x=>x>0))
assert.equal(interior.length,49)
const classCounts=[0,1,2,3].map(c=>interior.filter(k=>parity(k)===c).length)
const result={basisSHA256:createHash('sha256').update(basis).digest('hex'),classCounts,
    mirrorComparisons:0,quadruples:0,quadruplesMatchingFixedLocalStencil:0,amplitudes:[1,1,1,1],
    signCases:0,planes:[]}
for(let m=0; m<4; m++){
  const [dx,dy]=[[1,1],[1,0],[0,1],[0,0]][m]
  for (let k=0;k<64;k++) for(let p=0;p<64;p++) {
    const [x,y]=coords(p), [u,v]=coords(k)
    // Pixel values have 8 active positions. Differences have 7, plus a padded zero.
    if ((dx&&x===7)||(dy&&y===7))assert.equal(g[m][k][p],0)
    const mirror=(z,b)=>b?(z===7?7:6-z):7-z
    const gx=g[m][k][index(mirror(x,dx),y)], gy=g[m][k][index(x,mirror(y,dy))]
    assert.equal(gx,g[m][k][p]*(-1)**(u+dx)||0)
    assert.equal(gy,g[m][k][p]*(-1)**(v+dy)||0)
    result.mirrorComparisons+=2
  }
  result.planes.push({plane:['mixed','horizontal','vertical','value'][m],nonzeroMargin:0,nonzeroSlope:0})
}
for(let i=0;i<49;i++) for(let j=i+1;j<49;j++) for(let k=j+1;k<49;k++) for(let l=k+1;l<49;l++) {
  const ids=[interior[i],interior[j],interior[k],interior[l]]
  if(new Set(ids.map(parity)).size!==4) continue
  result.quadruples++
  const [a,b,c,q]=ids.map(padded),set=new Set([a,b,c])
  if(pairs.some(([d,e])=>[q-d,q-e,q-d-e].every(x=>set.has(x))))result.quadruplesMatchingFixedLocalStencil++
  for(let m=0;m<4;m++) {
    const [A,B,C,G]=ids.map(t=>g[m][t])
    let baseMargin,baseSlope
    for(let mask=0;mask<8;mask++) {
      const x=(mask&1)?-1:1,y=(mask&2)?-1:1,z=(mask&4)?-1:1
      let margin=0,slope=0
      for(let p=0;p<64;p++){
        const v=x*A[p]+y*B[p]+z*C[p], u=G[p]
        margin+=Math.abs(v+u)-Math.abs(v-u)
        slope+=u*sign(v)
      }
      if(mask===0){
        baseMargin=margin
        baseSlope=slope
        if(margin) result.planes[m].nonzeroMargin++
        if(slope) result.planes[m].nonzeroSlope++
      }
      assert.equal(margin,baseMargin*x*y*z||0)
      assert.equal(slope,baseSlope*x*y*z||0)
      result.signCases++
    }
  }
}
assert.equal(result.quadruples,classCounts.reduce((a,b)=>a*b,1))
console.log(JSON.stringify(result,null,2))
