"""Make deterministic ZIPs from a positive list, never from an entire working tree."""
from pathlib import Path
import argparse,hashlib,zipfile,io,json,re
root=Path(__file__).resolve().parents[1]
args=argparse.ArgumentParser()
args.add_argument('--projector',type=Path,default=root/'tools/projector.exe')
args.add_argument('--out',type=Path,default=root/'downloads')
cfg=args.parse_args()
def sha(d):return hashlib.sha256(d).hexdigest()
def safe(path,data):
    assert '..' not in Path(path).parts and not Path(path).is_absolute()
    assert Path(path).suffix.lower() in ('.exe','.py','.txt','.md','.ps1','.json','')
    for marker in ['users\\','/users/','documents\\','documents/','privatekey','github_'+'pat_']:
        if marker=='/users/' and not path.endswith('.exe'):continue
        assert marker.encode() not in data.lower() and marker.encode('utf-16le') not in data.lower(),(path,marker)
    if path.endswith('.exe'):assert data[:2]==b'MZ'
def make(kind):
    items=['LICENSE','THIRD_PARTY.md','PJA-LICENSE','PJA-NOTICE','Lepton-LICENSE.txt','Lepton-NOTICE.txt',
        'USAGE.md','scripts/vision.ps1','scripts/fit.py','scripts/align.py','tests/vectors.json','tests/smoke.py',
        'projector/CHANGES.md','rpja.exe','tools/model9.exe','tools/model40.exe','tools/projector.exe']
    items+=['licenses/'+k for k in ['Cargo.txt','FreePascal-RTL.txt','MinGW-w64.txt','Rust-COPYRIGHT.txt','Rust-LICENSE-APACHE.txt','Rust-LICENSE-MIT.txt']]
    if kind=='experiments':
        items+=['tools/pja.exe']+['tools/model%d.exe'%k for k in (0,1,2,3,4,5,6,8,25,28,29,30,31,32,33,34,35,36,37,38,39)]
    data={}
    for i in sorted(items):
        p=cfg.projector if i=='tools/projector.exe' else root/i
        assert p.is_file() and not p.is_symlink(),i
        data[i]=p.read_bytes()
        if not i.endswith('.exe'):data[i]=data[i].replace(b'\r\n',b'\n')
        safe(i,data[i])
    data['SHA256SUMS']=''.join(sha(v)+'  '+k+'\n' for k,v in data.items()).encode()
    folder='rpja-0.9.1-'+kind+'-win64'
    dst=cfg.out/(folder+'.zip')
    with zipfile.ZipFile(dst,'w') as z:
        for file,bytes_ in data.items():
            item=zipfile.ZipInfo(folder+'/'+file,(2026,12,13,12,0,0))
            item.create_system=3
            item.external_attr=(0o100755 if file.endswith('.exe') else 0o100644)<<16
            z.writestr(item,bytes_,compress_type=zipfile.ZIP_DEFLATED,compresslevel=7)
    with zipfile.ZipFile(dst) as z:
        assert z.testzip() is None and len(z.namelist())==len(data)
        for p in data:assert z.read(folder+'/'+p)==data[p]
    print(folder,len(data),dst.stat().st_size,sha(dst.read_bytes()))
    return dst
if __name__=='__main__':
    if not __debug__:raise SystemExit('Use Python with assertions enabled')
    cfg.out.mkdir(parents=True,exist_ok=True)
    files=[make(k) for k in ('client','experiments')]
    (cfg.out/'SHA256SUMS').write_bytes(''.join(sha(f.read_bytes())+'  '+f.name+'\n' for f in files).encode())
