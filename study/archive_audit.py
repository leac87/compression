"""Assemble the actual selected RPJA0009 files and check them in the native reader.
Works locally inside a private benchmark directory. Only stdout contains totals.
Every component also has a separate, direct payload round trip in benchmark.py.
"""
import sys,struct,hashlib,concurrent.futures,json,subprocess as sp
from tempfile import TemporaryDirectory
from pathlib import Path
from report import rates
def sha(b):return hashlib.sha256(b).digest()
if not __debug__:raise RuntimeError('Enable assertions')
family,folder,threads=sys.argv[1:]
exe=(Path(folder)/'rpja.exe').resolve()
assert family in ['native','derived'] and exe.exists()
pairs=json.loads(Path(family+'Pairs.json').read_text())
raw=rates(family,'9')
def cost(i,j=None):
    item=raw[i,j]
    return item['n']+item['side']
def packone(pair):
    i,j=pair
    choices=[(cost(i)+cost(j),i,j,False),(cost(i)+cost(j,i),i,j,True),(cost(j)+cost(i,j),j,i,True)]
    size,u,v,dep=min(choices,key=lambda x:x[0])
    body=b'RPJA0009'+struct.pack('<I',2)
    files={}
    for a,b in [(u,None),(v,u if dep else None)]:
        name='a.jpg' if a==i else 'b.jpg'
        data=(Path(family)/(a+'.jpg')).read_bytes()
        files[name]=data
        side=b''
        if b:
            s=(Path('maps')/(a+'-'+b+'.field')).read_bytes()
            assert sha(s).hex()==raw[a,b]['field']
            side=struct.pack('<I',len(s))+s
        blob=(Path('raw')/(a+'-'+(b or 'solo')+'.pja')).read_bytes()
        assert sha(blob).hex()==raw[a,b]['hash']
        body+=struct.pack('<BBHII',len(name),22 if b else 21,0 if b else 65535,len(data),len(side)+len(blob))
        body+=sha(data)+name.encode('ascii')+side+blob
    body+=sha(body)
    assert len(body)==size+142
    with TemporaryDirectory(dir=Path.cwd()) as t:
        tmp=Path(t)
        a=tmp/'trial.rpa';a.write_bytes(body)
        q=sp.run([exe,'unpack',a,tmp/'out'],capture_output=True,timeout=300,
                 creationflags=getattr(sp,'CREATE_NO_WINDOW',0))
        assert q.returncode==0
        for n,b in files.items():assert (tmp/'out'/n).read_bytes()==b
    return len(body),int(dep)
with concurrent.futures.ThreadPoolExecutor(max_workers=int(threads)) as pool:
    values=list(pool.map(packone,pairs))
print(json.dumps(dict(cohort=family,archives=len(values),restored=2*len(values),
    archivesBytes=sum(x for x,y in values),references=sum(y for x,y in values),allExact=True)))
