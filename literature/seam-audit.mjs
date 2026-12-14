// Node.js 22+. Test the specified sign model's integer weights and identities.
// Only an explicit source header is read. No execution of that code or data lookup.
import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
import {join} from 'node:path'
import {createHash} from 'node:crypto'
const optimizer=process.argv[2]
if(!optimizer)throw Error('Supply the optimizer folder')
const raw=await readFile(join(optimizer,'src','signal.h'))
const text=raw.toString('utf8')
const cos=(i,p)=>i===0?1/Math.sqrt(2):Math.cos(Math.PI*i*(2*p+1)/16)
function table(name,expected) {
  const s=text.indexOf(name+'[')
  assert(s>=0,'missing '+name)
  const body=text.slice(s,text.indexOf(';',s))
  // The conditional rows of a single zero are ablations, omitted from this check.
  const rows=[...body.matchAll(/\{\s*(-?\d+(?:\s*,\s*-?\d+){7})\s*\}/g)].map(m=>m[1].split(',').map(Number))
  assert.deepEqual(rows,expected)
  return rows.flat().length
}
const seq=fn=>Array.from({length:8},(_,k)=>fn(k))
const nearest=x=>Math.round(x)||0
const sw=table('sw',[0,1,3].map(r=>seq(i=>nearest(256*(cos(i,0)-(r?cos(i,r):0))))))
const tangential=table('tangent',seq(j=>seq(p=>p===7?0:nearest(32*(cos(j,p)-cos(j,p+1))))))
let tuples=0
for(let n1=-7;n1<=7;n1++)for(let n0=-7;n0<=7;n0++)for(let c0=-7;c0<=7;c0++)for(let c1=-7;c1<=7;c1++){
 const en=n1-2*n0+c0, ec=n0-2*c0+c1, dn=n0-n1, dc=c0-c1
 assert(dn+dc===-(en+ec))
 assert(2*(n0-c0)+dn-dc===ec-en)
 tuples++
}
let scalarCases=0
for(let y=-512;y<=512;y++)for(let t=1;t<=128;t++) {
 assert(Math.max(-t,Math.min(t,y))===(Math.abs(y+t)-Math.abs(y-t))/2)
 scalarCases++
}
console.log({sha256:createHash('sha256').update(raw).digest('hex'),sw,tangential,tuples,scalarCases})
