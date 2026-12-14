"""Generate and check every odd-span instance with the Lean kernel.
Run after building VoteRectangle. Requires lean on PATH and LEAN_PATH set,
for example with lake env python catalogue.py. Uses no native_decide.
The Python boundary is parsing the C table and enumerating the instances.
"""
from pathlib import Path
import argparse,hashlib,json,re,subprocess as sp,tempfile
from itertools import product
if not __debug__:raise RuntimeError('Enable assertions')
root=Path(__file__).resolve().parent
src=root.parent/'src/basis.h'
preamble="""import VoteRectangle
noncomputable section
namespace SignBridge.Spatial.Catalogue
open Table

set_option maxHeartbeats 4000000
set_option maxRecDepth 16000

/- A column is a literal natural number. Cell zero occupies its lowest
   eleven bits. The shift by 512 represents negative values exactly. -/
def cell (col : ℕ) (i : Fin 64) : ℤ :=
  Int.ofNat ((col / 2^(11*i.val)) % 2048) - 512

def block (a b c d : ℕ) : Plane := fun i =>
  ⟨cell a i, cell b i, cell c i, cell d i⟩

def Both (g : Plane) : Prop :=
  ∀ a b c d : ℤ, 0 ≤ a → 0 ≤ b → 0 ≤ c → 0 ≤ d →
    Gate (response g delta a b c d) (QuadAt g a b c d) ∧
    Gate (response g slope a b c 1) (TriangleAt g a b c)

theorem certify (g : Plane) (dx dy : Bool)
    (hx : mir g (mirror false dx) Row.horizontal)
    (hy : mir g (mirror true dy) Row.vertical)
    (hc : Coherent g) : Both g := by
  intro a b c d ha hb hc' hd
  exact rectangle ⟨⟨perm false dx,hx⟩,⟨perm true dy,hy⟩⟩ hc ha hb hc' hd

"""
def packed(col):
    assert len(col)==64 and all(isinstance(x,int) and -512<=x<=512 for x in col)
    result=sum((v+512)<<(11*i) for i,v in enumerate(col))
    assert [(result>>(11*i))%2048-512 for i in range(64)]==col
    return result

def generate(m,basis,rects):
    dx=str(m in (0,1)).lower()
    dy=str(m in (0,2)).lower()
    lines=[preamble.replace('namespace SignBridge.Spatial.Catalogue',f'namespace SignBridge.Spatial.Catalogue.P{m}')]
    for k in range(64):
        if k%8 and k//8:
            lines.append(f'def k{k} : ℕ := {packed(basis[m][k])}')
    names=[]
    for (x,u),(y,v) in rects:
        cols=[8*y+x,8*y+u,8*v+x,8*v+u]
        name=f'plane{m}_x{x}_{u}_y{y}_{v}'
        names.append(name)
        g='block '+' '.join('k'+str(k) for k in cols)
        lines.append(f"""
theorem {name} : Both ({g}) := by
  apply certify _ {dx} {dy}
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms {name}
""")
    lines.append(f"end SignBridge.Spatial.Catalogue.P{m}\n")
    return '\n'.join(lines),names

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write',action='store_true',help='record a new verification summary')
    args=parser.parse_args()
    published=root/'catalogue'
    if args.write:published.mkdir(exist_ok=True)
    gethash=lambda b:hashlib.sha256(b).hexdigest()
    text=src.read_text(encoding='ascii')
    s=text.split('=',1)[1].split(';',1)[0]
    basis=json.loads(s.replace('{','[').replace('}',']'))
    assert len(basis)==4 and all(len(b)==64 for b in basis)
    spans=[(x,y) for x in range(1,8) for y in range(x+1,8) if (y-x)%2]
    rects=list(product(spans,repeat=2))
    assert len(set(rects))==144
    version=sp.check_output(['lean','--version'],text=True)
    assert 'version 4.36.0,' in version
    out=dict(lean='4.36.0',tableSHA256=gethash(text.encode('ascii')),planes=[])
    with tempfile.TemporaryDirectory() as td:
        for m in range(4):
            body,names=generate(m,basis,rects)
            path=Path(td)/f'Plane{m}.lean'
            path.write_bytes(body.encode('utf8'))
            committed=published/path.name
            if not args.write:assert committed.read_bytes()==path.read_bytes(),path.name
            run=sp.run(['lean','-j1','-DwarningAsError=true',str(path)],capture_output=True,encoding='utf8')
            if run.returncode:
                print((run.stdout+run.stderr)[:1800])
                raise RuntimeError('Lean failed')
            actual={}
            for line in run.stdout.splitlines():
                if not line.strip():continue
                match=re.fullmatch(rf"'SignBridge\.Spatial\.Catalogue\.P{m}\.(\w+)' depends on axioms: \[(.*)\]",line)
                assert match,line
                ax=sorted(match[2].split(', '))
                assert ax==['Classical.choice','Quot.sound','propext'],ax
                assert match[1] not in actual
                actual[match[1]]=ax
            assert set(actual)==set(names) and len(actual)==144
            if args.write:committed.write_bytes(path.read_bytes())
            out['planes'].append(dict(plane=m,verified=len(actual),sourceSHA256=gethash(path.read_bytes()),
                                     declarationsSHA256=gethash(json.dumps(actual,sort_keys=True).encode('ascii'))))
            print('Lean kernel accepted',len(actual),'instances on plane',m,flush=True)
    dest=published/'record.json'
    if args.write:dest.write_text(json.dumps(out,indent=2)+'\n',encoding='utf8',newline='\n')
    else:assert out==json.loads(dest.read_text('utf8'))
if __name__=='__main__':main()
