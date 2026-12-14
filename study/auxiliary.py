"""Compare the counter surplus with JPEGs nested in the study inputs.
Output only totals. The main table counts codec events, including candidate trials.
"""
from pathlib import Path
import numpy as np,jpeglib,subprocess,hashlib,json,tempfile,sys
if not __debug__:raise RuntimeError("Enable assertions")
repo=Path(__file__).resolve().parents[1]
def embedded(paths):
    n=w=images=files=0
    with tempfile.TemporaryDirectory(dir=Path.cwd()) as d:
        f=Path(d)/'component.jpg'
        for p,digest in paths:
            b=p.read_bytes()
            assert hashlib.sha256(b).hexdigest()==digest
            obj=json.loads(subprocess.check_output([repo/'tools/pja.exe','info','--json',str(p)],stderr=subprocess.DEVNULL,
                           creationflags=getattr(subprocess,'CREATE_NO_WINDOW',0)).splitlines()[0])
            seen=set()
            for x in obj.get('embedded',[]):
                start=x['offset'];a=b[start:start+x['length']]
                if a in seen:continue
                seen.add(a)
                assert a[:2]==b'\xff\xd8'
                f.write_bytes(a)
                u=jpeglib.read_dct(str(f)).Y[:,:,1:,1:]
                n+=int((u!=0).sum());w+=int((u<0).sum());images+=1
            files+=bool(seen)
    return dict(filesWithParts=files,uniquePartsPerHostSummed=images,events=n,negative=w)
private=[(Path('native')/(r['id']+'.jpg'),r['digest']) for r in json.loads(Path('nativeMeta.json').read_text())[:32]]
public=[]
for r in json.loads((repo/'results/sources.json').read_text('utf8'))['rows']:
    f=next(Path(d)/(r['id']+'.jpg') for d in sys.argv[1:] if (Path(d)/(r['id']+'.jpg')).exists())
    public.append((f,r['sha256']))
print(json.dumps(dict(native=embedded(private),public=embedded(public)),indent=2))
