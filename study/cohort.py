"""Select native stills and disjoint close events without using any rate estimates.
All paths here are private. Only publish the aggregate tables."""
import hashlib as H,os,sys,re,collections,json,datetime
from pathlib import Path
def read(p):return [json.loads(x) for x in Path(p).read_text(encoding='utf8').splitlines()]
def sha(b):return H.sha256(b).hexdigest()
def save(x,p):
    with open(p,'x',encoding='utf8') as f: json.dump(x,f)
def makegroups(rows,gap,limit):
    gs=collections.defaultdict(list)
    for x in rows:gs[x['model'],tuple(x['shape']),x['ori']].append(x)
    pairs=[]; ne=0
    for v in gs.values():
        v.sort(key=lambda x:(x['sec'],x['path']))
        chosen=None
        for a,b in zip(v,v[1:]+[None]):
            dt=b['sec']-a['sec'] if b else float('inf')
            if dt>gap:
                ne+=1
                if chosen:pairs.append(chosen[1:])
                chosen=None
            elif 0<dt<=limit and (not chosen or dt<chosen[0]):chosen=(dt,a,b)
    print('events',ne,'eligible',len(pairs))
    return pairs
if __name__=='__main__':
    if sys.argv[1]=='native':
        source,root=sys.argv[2:]
        known={r['sha256'] for r in json.loads(Path(source).read_text('utf8'))['rows']}
        clean=[];counts=collections.Counter()
        for x in read('list.jsonl'):
            b=Path(x['path']).read_bytes()
            if not x['end'] or x['motion'] or re.search(rb':(?:MotionPhoto|MicroVideo)\s*=\s*["\']1["\']|:(?:MotionPhoto|MicroVideo)>\s*1\s*</|video/(mp4|quicktime)',b[:1048576],re.I) or b'MotionPhoto_Data' in b or b'ftyp' in b and re.search(rb'ftyp(?:isom|mp4|qt  |3gp)',b):counts['motion_or_tail']+=1;continue
            d=sha(b)
            if d in known:counts['duplicate']+=1;continue
            known.add(d)
            x['digest']=d
            clean.append(x)
        clean.sort(key=lambda x:x['digest'])
        folder=Path(root);folder.mkdir()
        for i,x in enumerate(clean):
            x['id']=f'n{i:04}'
            b=Path(x['path']).read_bytes();assert sha(b)==x['digest']
            (folder/(x['id']+'.jpg')).write_bytes(b)
        print('native',len(clean),'bytes',sum(x['size'] for x in clean),dict(counts))
        groups=makegroups(clean,120,120)
        pairs=[[a['id'],b['id']] for a,b in groups]
        print('gaps', [sum(b['sec']-a['sec']<=t for a,b in groups) for t in [3,10,30,60,120]])
        save(clean,'nativeMeta.json');save(pairs,'nativePairs.json')
    else:
        import pillow_heif as ph
        from PIL import Image
        ph.options.DECODE_THREADS=2
        folder=Path(sys.argv[2]);folder.mkdir(exist_ok=True)
        pairs=makegroups(read('heif.jsonl'),60,3)
        def key(pair):
            return sha(('rpja-1/'+str(pair[0]['sec'])+'/'+str(pair[1]['sec'])+'/'+str(pair[0]['shape'])+'/'+pair[0]['model']).encode())
        pairs.sort(key=key)
        print('candidate events locked',len(pairs),flush=True)
        seen=set()
        clean=[];fail=collections.Counter()
        for a,b in pairs:
            try:
                imgs=[]
                for x in (a,b):
                    f=ph.open_heif(x['path'])
                    if len(f)!=1 or re.search(rb':(?:MotionPhoto|MicroVideo)\s*=\s*["\']1["\']|video/(mp4|quicktime)',f.info.get('xmp') or b'',re.I):raise ValueError('flags')
                    im=f.to_pillow().convert('RGB')
                    from io import BytesIO
                    buf=BytesIO();im.save(buf,'JPEG',quality=92,subsampling=2,optimize=False,progressive=False)
                    imgs.append(buf.getvalue())
                dig=[sha(i) for i in imgs]
                if len(set(dig))<2 or set(dig)&seen:fail['duplicate']+=1;continue
                seen.update(dig)
                for x,i,binary,h in zip((a,b),('a','b'),imgs,dig):
                    x['id']=f'h{len(clean):04}'+i;x['digest']=h;x['size']=len(binary)
                    (folder/(x['id']+'.jpg')).write_bytes(binary)
                clean.append([a,b])
                if len(clean)%20==0:print('derived',len(clean),dict(fail),flush=True)
                if len(clean)>=200:break
            except Exception as e:fail[type(e).__name__]+=1
        save([x for y in clean for x in y],'derivedMeta.json');save([[a['id'],b['id']] for a,b in clean],'derivedPairs.json')
        print('derived',len(clean),'pairs, bytes',sum(x['size'] for y in clean for x in y),dict(fail),flush=True)
