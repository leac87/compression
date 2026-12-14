"""Local metadata inventory. Outputs contain private paths. Keep the catalog private."""
from pathlib import Path
import os,sys,json,warnings,datetime,collections,re
from PIL import Image
warnings.filterwarnings('ignore')
count=collections.Counter()
def tree(d):
    try:
        with os.scandir(d) as it:
            for v in it:
                try:
                    s=v.stat(follow_symlinks=False)
                    if getattr(s,'st_file_attributes',0)&(0x400|0x1000|0x40000|0x400000):
                        count['offline_or_link']+=1;continue
                    if v.is_dir(follow_symlinks=False):
                        yield from tree(v.path)
                    elif v.is_file(follow_symlinks=False):
                        k=os.path.splitext(v.name)[1].lower()
                        if k in ('.jpg','.jpeg'):
                            count['JPEG']+=1
                            if s.st_size>134217728 or s.st_size<150000:count['skip_size']+=1
                            else:yield v.path,s.st_size
                        elif k in ('.heic','.heif','.avif'):count['heif_avif']+=1
                        else:count['other']+=1
                except OSError:count['error']+=1
    except OSError:count['error']+=1
def scan(path,size):
    with open(path,'rb') as f:
        if f.read(2)!=b'\xff\xd8':return 'bad_jpg'
        f.seek(-2,2)
        end=f.read()==b'\xff\xd9'
        f.seek(0)
        with Image.open(f,formats=['JPEG']) as t:
            if not (3_000_000<=t.width*t.height<=30_000_000) or t.mode!='RGB':return 'skip_dimensions'
            ex=t.getexif()
            camera=str(ex.get(272,'')).strip()
            if not camera:return 'no_model'
            sub=ex.get_ifd(34665)
            dt=sub.get(36867)
            if not dt:return 'no_time'
            when=datetime.datetime.strptime(dt[:19],'%Y:%m:%d %H:%M:%S')
            second=(when-datetime.datetime(1970,1,1)).total_seconds()
            frac=re.match('[0-9]+',str(sub.get(37521,'')).strip())
            if frac:second+=float('0.'+frac.group(0))
            xmp=t.info.get('xmp',b'')
            flags=bool(re.search(rb':(?:MotionPhoto|MicroVideo)\s*=\s*["\']1["\']|:(?:MotionPhoto|MicroVideo)>\s*1\s*</|video/(mp4|quicktime)',xmp,re.I))
            return dict(path=path,size=size,model=camera,shape=list(t.size),ori=int(ex.get(274,1)),sec=second,motion=flags,end=end)
if __name__=='__main__':
    source,dest=sys.argv[1:]
    with open(dest,'x',encoding='utf8') as out:
        for path,size in tree(source):
            try:r=scan(path,size)
            except Exception:count['bad_exif']+=1;continue
            if isinstance(r,str):count[r]+=1;continue
            count[('motion' if r['motion'] else 'still')+('_eoi' if r['end'] else '_tail')]+=1
            print(json.dumps(r),file=out)
            if sum(count[k] for k in ('still_eoi','motion_eoi','still_tail','motion_tail'))%500==0:
                out.flush();print(dict(count),flush=True)
    print('done',dict(count),flush=True)
