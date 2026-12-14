"""Validate the public ledger, assign cohorts and recompute each matched byte comparison."""
from pathlib import Path
import sys,hashlib,json
if not __debug__:raise SystemExit('Assertions must be enabled')
root=Path(__file__).resolve().parents[1]
def read(p):return json.loads(p.read_text('utf-8-sig'))
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def data(strict=True):
    src=read(root/'results/sources.json')
    hashes={r['id']:r['sha256'] for r in src['rows']}
    assert len(set(hashes.values()))==len(hashes)==46
    split={k:[] for k in ('pilot','evaluation','control','single')}
    for g in src['members']:
        name=g['id'];single=name.startswith('F')
        label='single' if single else 'pilot' if name in {'T01','T04','T07','T09'} else 'control' if name.startswith('C') else 'evaluation'
        modes=[0,1,2,3,5,6,8,9,29,31,40]+([25,28,34,35,36,37] if label=='pilot' else [])
        fixed=44
        for rec in g['records']:
            assert rec['id'] in hashes
            field=rec['field']
            assert rec['fieldHash']==(digest(root/field) if field else hashlib.sha256(b'').hexdigest())
            fixed+=44+len(rec['id']+'.jpg')+((root/field).stat().st_size if field else 0)
        if single:
            f=read(root/'results'/(name+'.json'));assert f['verified'] and f['sha']==hashes[name]
        r={'id':name,'files':len(g['records']),'framingAndMaps':fixed}
        for m in modes:
            v=str(m)
            if m in [25,28]:
                f=read(root/'timings/locked'/(name+'-m'+v+'-verify.json'));assert f['verified']
                val=f['bytes'];r[v]=val
                continue
            if m in [0,1,2,3,5,6,8]:
                if single:
                    z=next(x for x in f['results'] if x['mode']==m)
                    val=z['size'];assert val==fixed+z['payload']
                else:
                    z=read(root/'results'/(name+'-m'+v+'.json'));assert z['verified']
                    val=z['now'];assert val==fixed+sum(x['now'] for x in z['info'])
                    assert all(hashes[z['info'][i]['name'][:-4]]==z['info'][i]['sha'] for i in range(len(g['records'])))
            else:
                p=root/'results/public'/(name+'-m'+v+'.json')
                if not strict and not p.exists():continue
                z=read(p);assert z['verified'] and z['mode']==m and z['id']==name
                val=z['bytes'];assert fixed+sum(z['payloads'])==val
                if label=='pilot' and m in [9,29]:
                    trial=read(root/'timings/locked'/(name+'-m'+v+'-verify.json'))
                    assert val==trial['bytes'] and z['sha']==trial['archiveSha256']
            assert len(z['sha'])==len(z['model'])==64 and val>0
            r[v]=val
        split[label].append(r)
    assert [len(v) for v in split.values()]==[4,13,2,6]
    assert sum(r['files'] for rows in split.values() for r in rows)==46
    out={}
    for k,rows in split.items():
        keys=set.intersection(*(set(r) for r in rows))-{'id'}
        totals={i:sum(r[i] for r in rows) for i in sorted(keys)}
        comp={}
        for a,b in [(0,5),(5,9),(0,9),(29,9),(31,9),(8,2),(6,5),(2,34),(2,35),(35,34),(9,36),(9,37),(9,40),(25,9),(28,9)]:
            a,b=str(a),str(b)
            if a not in keys or b not in keys:continue
            saved=totals[a]-totals[b]
            comp[a+'_'+b]=dict(saved=saved,percent=round(100*saved/totals[a],6),wins=sum(r[a]>r[b] for r in rows),
               ties=sum(r[a]==r[b] for r in rows),losses=sum(r[a]<r[b] for r in rows))
        out[k]=dict(groups=len(rows),total=totals,comparisons=comp,rows=rows)
    return out
if __name__=='__main__':
    draft='--draft' in sys.argv
    out=data(not draft)
    if not draft:
        dest=root/'results/public_summary.json'
        if '--write' in sys.argv:
            dest.write_text(json.dumps(out,indent=2)+'\n',encoding='utf8',newline='\n')
        else:assert read(dest)==out
    for k,d in out.items():print(k,d['total'])
