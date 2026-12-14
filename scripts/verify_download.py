"""Local SHA-256 and path check for files within an extracted release folder."""
from pathlib import Path
import hashlib,sys
if not __debug__:raise SystemExit('Use Python with assertions enabled')
def check(root):
    for entry in (root/'SHA256SUMS').read_text('utf8').splitlines():
        h,n=entry.split('  ',1);path=(root/n).resolve()
        assert root in path.parents and hashlib.sha256(path.read_bytes()).hexdigest()==h,n
        print('OK',n)
if __name__=='__main__':check(Path(sys.argv[1]).resolve())
