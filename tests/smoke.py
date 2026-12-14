"""Fresh-process black-box checks. No Python dependencies outside the standard library."""
import base64,hashlib,json,subprocess as sp,sys,os
from pathlib import Path
from tempfile import TemporaryDirectory
if not __debug__:raise RuntimeError("Assertions must be enabled")
here=Path(__file__).resolve().parent
base=here.parent
exe=base/'rpja.exe'
data=json.loads((here/'vectors.json').read_text(encoding='ascii'))
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def run(*args,success=True):
    r=sp.run([str(i) for i in args],timeout=180,capture_output=True)
    if (r.returncode==0)!=success:raise RuntimeError((args[0],args[1],r.returncode,r.stderr[-400:]))
    return r.stdout
with TemporaryDirectory() as d:
    root=Path(d)
    a=root/'café 1.jpg'
    b=root/'冬 (2).JPEG'
    a.write_bytes(base64.b64decode(data['baseline']))
    b.write_bytes(base64.b64decode(data['progressive']))
    before=[digest(i) for i in (a,b)]
    arc=root/'synthetic.rpa'
    run(exe,'pack',arc,a,b)
    out=root/'check'
    print('archive',arc.stat().st_size,digest(arc))
    run(exe,'list',arc)
    run(exe,'verify',arc)
    run(exe,'unpack',arc,out)
    assert [digest(out/i.name) for i in (a,b)]==before
    locked=digest(arc)
    run(exe,'pack',arc,b,a,success=False)
    run(exe,'unpack',arc,out,success=False)
    run(exe,'pack',root/'duplicate.rpa',a,a,success=False)
    assert digest(arc)==locked and not (root/'duplicate.rpa').exists()
    damaged=bytearray(arc.read_bytes());damaged[len(damaged)//2]^=1
    bad=root/'bad.rpa';bad.write_bytes(damaged)
    run(exe,'verify',bad,success=False)
    run(exe,'unpack',bad,root/'refuse',success=False)
    assert not (root/'refuse').exists()
    if '--node' in sys.argv:
        cli=base/'src/album.mjs'
        run('node',cli,'unpack',arc,root/'node')
        assert [digest(root/'node'/i.name) for i in (a,b)]==before
        run('node',cli,'pack',root/'node.rpa',a,b)
        assert digest(root/'node.rpa')==locked
        run(exe,'verify',root/'node.rpa')
    alt=root/'bias.rpa';best=root/'best.rpa'
    run(exe,'--bias','pack',alt,a,b)
    assert alt.read_bytes()[:8]==b'RPJA0040'
    run(exe,'--best','pack',best,a,b)
    assert best.read_bytes()==min([arc.read_bytes(),alt.read_bytes()],key=len)
    run(exe,'verify',alt);run(exe,'verify',best)
    run(exe,'unpack',alt,root/'alternate')
    assert [digest(root/'alternate'/i.name) for i in (a,b)]==before
    if '--node' in sys.argv:
        run('node',cli,'unpack',alt,root/'separate')
        assert [digest(root/'separate'/i.name) for i in (a,b)]==before
    if '--album' in sys.argv:
        for op in ('album','search'):
            m=root/(op+'.rpa')
            run(exe,op,m,a,b)
            run(exe,'verify',m)
            run(exe,'unpack',m,root/op)
            assert [digest(root/op/i.name) for i in (a,b)]==before
            print(op,m.stat().st_size,digest(m))
            if '--node' in sys.argv:
                run('node',cli,'unpack',m,root/('read-'+op))
                assert [digest(root/('read-'+op)/i.name) for i in (a,b)]==before
        ba=root/'bias-album.rpa';sel=root/'select-album.rpa'
        run(exe,'--bias','album',ba,a,b)
        run(exe,'--best','album',sel,a,b)
        run(exe,'verify',sel)
        run(exe,'verify',ba)
        assert sel.stat().st_size<=min(ba.stat().st_size,(root/'album.rpa').stat().st_size)
    assert [digest(i) for i in (a,b)]==before
    print('Exact baseline and progressive JPEG recovery, names, overwrite protection and corruption checks passed')
