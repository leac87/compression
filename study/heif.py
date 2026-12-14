"""Local HEIF still index. Do not publish the output."""
import os,sys,collections,datetime,json,warnings,re
from PIL import Image
import pillow_heif as ph
from indexphotos import count
ph.options.DECODE_THREADS=1
def walk(d):
    try:
        with os.scandir(d) as it:
            for v in it:
                try:
                    if v.stat(follow_symlinks=False).st_file_attributes&(0x400|0x1000|0x40000|0x400000):continue
                    if v.is_dir(follow_symlinks=False):yield from walk(v.path)
                    elif v.is_file(follow_symlinks=False) and os.path.splitext(v.name)[1].lower() in ('.heic','.heif'):yield v.path
                except OSError:count['err']+=1
    except OSError:count['err']+=1
def scan(path):
    with open(path,'rb') as fp:
        meta=fp.read(240)
        if meta[4:8]!=b'ftyp' or meta[8:12] not in (b'heic',b'heix',b'mif1'):return 'format'
        f=ph.open_heif(fp,lazy_read=True)
        if len(f)!=1 or f.mimetype!='image/heic':return 'multi'
        if not (3_000_000<=f.size[0]*f.size[1]<=20_000_000):return 'dimensions'
        if not f.info.get('exif'):return 'no_exif'
        ex=Image.Exif();ex.load(f.info['exif'])
        if not ex.get(272):return 'no_model'
        sub=ex.get_ifd(34665);dt=sub.get(36867)
        if not dt:return 'no_time'
        when=datetime.datetime.strptime(dt[:19],'%Y:%m:%d %H:%M:%S')
        second=(when-datetime.datetime(1970,1,1)).total_seconds()
        frac=re.match('[0-9]+',str(sub.get(37521,'')).strip())
        if frac:second+=float('0.'+frac.group(0))
        return dict(path=path,model=str(ex[272]),shape=list(f.size),ori=int(ex.get(274,1)),sec=second)
if __name__=='__main__':
    with open(sys.argv[2],'x',encoding='utf8') as out:
        for p in walk(sys.argv[1]):
            try:r=scan(p)
            except Exception as e:count[type(e).__name__]+=1
            else:
                if isinstance(r,str):count[r]+=1
                else:count['ok']+=1;print(json.dumps(r),file=out)
            if sum(count.values())%1000==0:
                out.flush();print(dict(count),flush=True)
    print('done',dict(count),flush=True)
