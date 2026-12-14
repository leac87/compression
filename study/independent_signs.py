"""Count coefficient signs through libjpeg, independently of the PJA encoder.
Use jpeglib 1.0.2 and NumPy. Supply the public JPEG directories optionally.
Only aggregate counts are printed. No filenames or camera metadata are exported.
"""
from pathlib import Path
import json,numpy as np,jpeglib,hashlib,sys
if not __debug__:raise RuntimeError("Assertions must be enabled")
def profile(paths):
    hist=np.zeros((8,8,3,2),dtype=np.int64)
    more=0
    for p in paths:
        a=jpeglib.read_dct(str(p)).Y.reshape(-1,8,8).astype('i')
        a[:,0,:]=0;a[:,:,0]=0
        more+=int((a<0).sum()>(a>0).sum())
        for t,mask in enumerate([abs(a)==1,abs(a)==2,abs(a)>=3]):
            for s,q in enumerate([a>0,a<0]):hist[:,:,t,s]+=(mask&q).sum(axis=0)
    total=hist.sum(axis=(0,1,2))
    def kl(z):
        n=np.sum(z,axis=-1,keepdims=True);q=z/np.maximum(n,1)
        return float((np.log2(np.maximum(2*q,1e-99))*z).sum())
    return dict(files=len(paths),events=int(total.sum()),negative=int(total[1]),excessNegativeFiles=more,
        byMagnitude=hist.sum(axis=(0,1)).tolist(),pooledBiasBits=kl(total),
        frequencyBiasBits=kl(hist.sum(axis=2)),frequencyMagnitudeBiasBits=kl(hist))
files=json.loads(Path('nativeMeta.json').read_text())[:32]
private=[]
for x in files:
    f=Path('native')/(x['id']+'.jpg')
    assert hashlib.sha256(f.read_bytes()).hexdigest()==x['digest'];private.append(f)
out=dict(binding=jpeglib.__version__,libjpeg=jpeglib.version.get(),native=profile(private))
if len(sys.argv)>1:
    source=json.loads((Path(__file__).resolve().parents[1]/'results/sources.json').read_text(encoding='utf8'))
    public=[]
    for x in source['rows']:
        f=next(Path(d)/(x['id']+'.jpg') for d in sys.argv[1:] if (Path(d)/(x['id']+'.jpg')).exists())
        assert hashlib.sha256(f.read_bytes()).hexdigest()==x['sha256']
        public.append(f)
    out['public']=profile(public)
print(json.dumps(out,indent=2))
