import assert from 'node:assert/strict'
import { readFile } from 'node:fs/promises'
import { join } from 'node:path'

// Source-free default. Optional argument points to the local relation-lab folder.
// No image data are read. Position is u + 16v. Inputs having u=0 or v=0
// are still unknown during the 49 interior sign events.
const pairs = [[1,16],[1,17],[16,17],[1,15],[16,-15],[17,15],[17,-15],[1,32],[2,16],
  [2,32],[2,17],[32,17],[1,18],[16,33],[15,-1],[-15,-16],[1,31],[16,14]]
const zigzag = Array.from({length:64}, (_, i) => i).sort((a,b) => {
  const s = (a & 7) + (a >> 3), t = (b & 7) + (b >> 3)
  return s - t || (s & 1 ? a - b : b - a)
})
if (process.argv[2]) {
  const [v1,v2,pas] = await Promise.all(['src/signed-v1.h','src/relation.h','tools/pja/pas/pjajpeg.pas']
    .map(name=>readFile(join(process.argv[2],name),'utf8')))
  for (const source of [v1,v2]) {
    const rhs = source.match(/pairs\[18\]\[2\]\s*=\s*([^;]+);/)[1]
    assert.deepEqual(JSON.parse(rhs.replaceAll('{','[').replaceAll('}',']')), pairs)
  }
  const order=pas.match(/ZIGZAG:\s*array\[0\.\.63\] of Byte\s*=\s*\(([^)]+)\)/i)[1]
  assert.deepEqual(order.split(',').map(Number),zigzag)
}
const active = zigzag.filter(p => (p & 7) && (p >> 3)).map(x => (x & 7) + 16 * (x >> 3))
const eligible = pairs.map(([d,e]) => {
  const sites = active.filter((x,idx) => [x-d,x-e,x-d-e].every(y => active.slice(0,idx).includes(y)))
  return {d,e,maximumEligiblePositions:sites.length}
})
assert.equal(active.length,49)
assert.equal(eligible[0].maximumEligiblePositions,36)
const truth=[]
for (const a of [-1,0,1]) for (const b of [-1,0,1]) for (const c of [-1,0,1]) {
  // ADCTC (LNLA 2008), Figure 4 context 1: count of positives is 1 or 3.
  const plus = [a,b,c].filter(v=>v>0).length
  const state = [a,b,c].includes(0) ? 2 : [1,3].includes(plus) ? 0 : 1
  // Negative stored sign means positive physical coefficient in the new predictor.
  const vote = (-a)*(-b)*(-c) || 0
  assert.equal(vote,[-1,1,0][state])
  truth.push({a,b,c,state,vote})
}
const kernels = Array.from({length:8},(_,i)=>{
  const value = j => i===0 ? 1/Math.sqrt(2) : Math.cos((2*j+1)*i*Math.PI/16)
  return [value(0),value(0)-value(1),value(0)-value(3)].map(a=>Math.round(256*a)||0)
})
console.log(JSON.stringify({eligible,truthRows:truth.length,ADCTCstateToVote:[-1,1,0],
   seamKernels:[0,1,2].map(j=>kernels.map(k=>k[j]))}, null, 2))
