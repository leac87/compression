"""Generate two synthetic byte vectors with Pillow, unrelated to the study photos."""
from pathlib import Path
from io import BytesIO
from PIL import Image
from base64 import b64encode
import json
def sample(dt,progressive):
    def pixel(u,v):
        x=(u+dt)%256
        y=v%192
        l=(x//29+y//23)%2*72
        return ((2*x+y+l)%256,(8*y+x+8*(x//11))%256,(x+y+l+32)%256)
    im=Image.new('RGB',(256,192))
    im.putdata([pixel(x,y) for y in range(192) for x in range(256)])
    buf=BytesIO()
    im.save(buf,format='JPEG',quality=93,subsampling=2,progressive=progressive,comment=b'RPJA test data')
    return b64encode(buf.getvalue()).decode()
d=dict(baseline=sample(0,False),progressive=sample(4,True))
Path(__file__).with_name('vectors.json').write_text(json.dumps(d,indent=2)+'\n',encoding='ascii')
