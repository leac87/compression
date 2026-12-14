"""Fetch pinned public Wikimedia JPEGs or check an existing directory.
No network request is made without --download. Run with a descriptive user agent.
"""
import argparse,hashlib,json,time,urllib.request,urllib.parse
from pathlib import Path
p=argparse.ArgumentParser()
p.add_argument('folder',type=Path)
p.add_argument('--group',default='T01',help='one group ID, or all')
p.add_argument('--download',action='store_true')
args=p.parse_args()
base=Path(__file__).resolve().parents[1]
info=json.loads((base/'results/sources.json').read_text('utf8'))
rows={x['id']:x for x in info['rows']}
groups=[x for x in info['members'] if args.group in ('all',x['id'])]
if not groups:p.error('unknown group ID')
if args.download:args.folder.mkdir(parents=True,exist_ok=True)
class Strict(urllib.request.HTTPRedirectHandler):
    def redirect_request(self,*args,**kwargs):return None
fetch=urllib.request.build_opener(Strict)
previous=0
for group in groups:
    for rec in group['records']:
        r=rows[rec['id']]
        target=args.folder/(r['id']+'.jpg')
        valid=target.exists()
        if valid:data=target.read_bytes()
        elif args.download:
            url=urllib.parse.urlsplit(r['url'])
            if url.scheme!='https' or url.netloc!='upload.wikimedia.org' or not url.path.startswith('/wikipedia/commons/'):
                raise ValueError('Unexpected host')
            time.sleep(max(0,63+previous-time.monotonic()))
            req=urllib.request.Request(r['url'],headers={'User-Agent':'RPJA-replication/0.9 (+https://github.com/leac87/compression)'})
            previous=time.monotonic()
            with fetch.open(req,timeout=120) as res:data=res.read(134217729)
        else:raise FileNotFoundError(target.name+' is missing. Supply the pinned bytes or opt into --download.')
        if hashlib.sha256(data).hexdigest()!=r['sha256']:raise ValueError('SHA-256 differs for '+r['id']+'. Use the recorded source revision.')
        if not valid:
            with target.open('xb') as out:out.write(data)
        print('OK',r['id'])
