// Compare the four-column Lean slice with the actual integer table.
// Optional --emit regenerates VoteTable.lean from those same four columns.
import {readFile,writeFile} from 'node:fs/promises';
import {createHash} from 'node:crypto';
import assert from 'node:assert/strict';
const path=process.argv[2];
assert(path,'Supply the path to relation-lab/src/basis.h');
const bytes=await readFile(path);
const src=bytes.toString('utf8');
const raw=src.slice(src.indexOf('=')+1,src.indexOf(';'));
const basis=JSON.parse(raw.replaceAll('{','[').replaceAll('}',']'));
const target=new URL('./VoteTable.lean',import.meta.url);
assert.equal(basis.length,4);
let reflected=0,maxAbs=0,rectangles=0,coherenceChecks=0;
const facts=[];
const flip=(s,d)=>d?(14-s)%8:7-s;
for(const [m,b] of basis.entries()){
  assert.equal(b.length,64);
  const dx=m===0||m===1,dy=m===0||m===2;
  for(const [k,g] of b.entries()){
    assert.equal(g.length,64);
    for(const [i,v] of g.entries()){
      const x=i%8,y=i>>3;
      assert(Number.isSafeInteger(v));
      maxAbs=Math.max(maxAbs,Math.abs(v));
      assert.equal(g[8*y+flip(x,dx)]===v*(((k%8+dx)%2)?-1:1),true);
      assert.equal(g[8*flip(y,dy)+x]===v*((((k>>3)+dy)%2)?-1:1),true);
      reflected+=2;
    }
  }
  // Every interior rectangle with odd spans in both axes.
  // The target is at the larger horizontal and vertical frequencies.
  for(let x=1;x<8;x++)for(let u=x+1;u<8;u+=2)
  for(let y=1;y<8;y++)for(let v=y+1;v<8;v+=2){
    const cols=[8*y+x,8*y+u,8*v+x,8*v+u];
    rectangles++;
    for(let i=0;i<64;i++){
      const [a,c,e,t]=cols.map(k=>b[k][i]);
      assert(a*c*e*t>=0);
      const j=8*(i>>3)+flip(i%8,dx),k=8*flip(i>>3,dy)+i%8;
      const sx=((u+dx)%2)?-1:1,sy=((v+dy)%2)?-1:1;
      const h=cols.map(p=>b[p][j]),vert=cols.map(p=>b[p][k]);
      assert(h.every((n,q)=>n===sx*[-a,c,-e,t][q]));
      assert(vert.every((n,q)=>n===sy*[-a,-c,e,t][q]));
      coherenceChecks++;
    }
  }
  const rows=Array.from({length:64},(_,i)=>[b[9][i],b[10][i],b[17][i],b[18][i]]);
  let margin=0,soft=0,norm=0;
  for(const [a,b,c,d] of rows){
    const s=a+b+c;
    margin+=(Math.abs(s+d)-Math.abs(s-d))/2;
    soft+=d*Math.sign(s);
    norm+=Math.abs(d);
  }
  assert(margin<0 && soft<0 && norm>0);
  for(const x of [-1,1])for(const y of [-1,1])for(const z of [-1,1]){
    let rawMargin=0,slope=0;
    for(const [a,b,c,d] of rows){
      const s=a*x+b*y+c*z;
      rawMargin+=Math.abs(s+d)-Math.abs(s-d);
      slope+=d*Math.sign(s);
    }
    assert.equal(rawMargin,2*margin*x*y*z);
    assert.equal(slope,soft*x*y*z);
  }
  facts.push({m,dx,dy,rows,margin,soft,norm});
}
assert(maxAbs<=512);
assert.equal(rectangles,4*144);
let lean='import VoteSpatial\n\n';
lean+='/- Four 64-cell integer slices of gradients[m][k][i]. The columns are\n   k = 9, 10, 17, 18. Regenerate with basis-check.mjs. -/\n';
lean+='namespace SignBridge.Spatial.Table\nopen Finset\n\n';
lean+='set_option maxHeartbeats 4000000\nset_option maxRecDepth 16000\n\n';
lean+='def axis (deriv : Bool) (x : ℕ) := if deriv then (14-x)%8 else 7-x\n';
lean+='def mirror (vert deriv : Bool) (i : Fin 64) : Fin 64 :=\n';
lean+='  let x := i.val % 8\n  let y := i.val / 8\n';
lean+='  let j := if vert then 8 * axis deriv y + x else 8*y + axis deriv x\n';
lean+='  ⟨j%64,Nat.mod_lt _ (by decide)⟩\n\n';
lean+='theorem twice : ∀ v d i, mirror v d (mirror v d i) = i := by decide +kernel\n\n';
lean+='def perm (v d : Bool) : Equiv.Perm (Fin 64) :=\n';
lean+='  ⟨mirror v d,mirror v d,twice v d,twice v d⟩\n\n';
for(const {m,dx,dy,rows,margin,soft,norm} of facts){
  lean+='def data'+m+' : List Row := [\n';
  lean+=Array.from({length:16},(_,i)=>'  '+rows.slice(4*i,4*i+4).map(row=>'⟨'+row.join(',')+'⟩').join(', ')).join(',\n');
  lean+=']\n\ndef g'+m+' (i : Fin 64) := data'+m+'.getD i.val default\n\n';
  lean+='theorem reflections'+m+' : Reflections g'+m+' := by\n';
  lean+='  refine ⟨⟨perm false '+dx+',?_⟩,⟨perm true '+dy+',?_⟩⟩\n';
  lean+='  · change mir g'+m+' (mirror false '+dx+') Row.horizontal\n    unfold mir\n    decide +kernel\n';
  lean+='  · change mir g'+m+' (mirror true '+dy+') Row.vertical\n    unfold mir\n    decide +kernel\n\n';
  lean+='theorem values'+m+' : score g'+m+' delta 1 1 1 1 = '+margin+' ∧\n';
  lean+='    score g'+m+' slope 1 1 1 1 = '+soft+' ∧\n';
  lean+='    (∑ i, |(g'+m+' i).d|) = '+norm+' := by decide +kernel\n\n';
}
lean+='end SignBridge.Spatial.Table\n';
if(process.argv.includes('--emit')) await writeFile(target,lean);
else assert.equal((await readFile(target,'utf8')).replaceAll('\r',''),lean);
console.log(JSON.stringify({basisSHA256:createHash('sha256').update(bytes).digest('hex'),maxAbs,reflected,rectangles,coherenceChecks,
  facts:facts.map(({m,margin,soft,norm})=>({m,margin,soft,norm}))},null,2));
