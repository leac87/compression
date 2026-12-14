"""Compare the public source PDFs with the versions inspected.

Python 3.10+ uses only the standard library for hashing.
With --diagram, install pypdf 5.4.0, or provide --wheel PATH.
All public PDFs are read in memory. The script never fetches photographs.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
from io import BytesIO
from pathlib import Path
import sys
from urllib.request import Request, urlopen

papers = [
    ("ADCTC-proceedings", "https://new.eurasip.org/Proceedings/Ext/LNLA2008/papers/cr1017.pdf",
     "6dc52c1f8e14b202c35d0a2607e706bc1eed0a1e496440a185eb4dcfa7d80fd1"),
    ("ADCTC-author", "https://www.ponomarenko.info/lnla_adctc.pdf",
     "6e2434f54ad06ff6dbed56095dabff15a1356fc426bc57dd7613c4bf22c2aad2"),
    ("KhAI-2017", "https://dspace.library.khai.edu/xmlui/bitstream/handle/123456789/4129/Miroshnichenko.pdf?sequence=1&isAllowed=y",
     "16c76237f33d520aa0a622030d6caae7906a6f7b4f7fbe635efc22cfac4cff52"),
    ("ISandT-2018", "https://library.imaging.org/admin/apis/public/api/ist/website/downloadArticle/ei/30/13/art00019",
     "eb195d28d0cdb2f213bac828c7a67fec11d3501d7eaebfd697d6838951317d99"),
    ("Cambridge-2019", "https://www.cambridge.org/core/services/aop-cambridge-core/content/view/E937E353960C9E66B6CADFCF23F0C21A/S2048770319000064a.pdf/residual-sign-prediction-in-transform-domain-for-next-generation-video-coding.pdf",
     "317b152986c8e4811c3ecacadadda2cacb2260d9349c793db182e5f11b2e12fe"),
]

def verify(row):
    key, address, expected = row
    try:
        req = Request(address, headers={"User-Agent": "Open-source-comparison/1.0"})
        with urlopen(req, timeout=30) as response:
            data = response.read()
        digest = sha256(data).hexdigest()
        return key, digest, digest == expected, data if key == "ADCTC-proceedings" else None
    except OSError as error:
        return key, str(error), False, None

def diagram(data, wheel):
    if wheel:
        path = Path(wheel).resolve()
        if sha256(path.read_bytes()).hexdigest() != "db994ab47cadc81057ea1591b90e5b543e2b7ef2d0e31ef41a9bfe763c119dab":
            raise ValueError("Unexpected pypdf wheel hash")
        sys.path.insert(0, str(path))
    from pypdf import PdfReader
    pg = PdfReader(BytesIO(data)).pages[2]
    # The first 27 columns contain only the three adjacent diagrams and labels.
    excerpt = pg.extract_text(extraction_mode="layout").splitlines()
    rows = [" ".join(line[:27].split()) for line in excerpt]
    targets = ["1) 3) b", "b c 2) c", "a Y a b c Y Y"]
    found = [row for row in rows if row in targets]
    if found != targets:
        raise ValueError("Layout extraction changed, inspect Fig. 4 manually")
    if "IN [1,3]" not in " ".join(pg.extract_text().split()):
        raise ValueError("Set notation extraction changed")
    print("Fig. 4 label rows in extraction order", found)
    print("Manually confirm first square b,c over a,Y and Context 1 in the linked page.")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--diagram", action="store_true")
    parser.add_argument("--wheel")
    args = parser.parse_args()
    with ThreadPoolExecutor(max_workers=5) as workers:
        checks = list(workers.map(verify, papers))
    for name, digest, ok, _ in checks:
        print(name, "match" if ok else "REVIEW", digest)
    if args.diagram and checks[0][2]:
        diagram(checks[0][3], args.wheel)
    if not all(x[2] for x in checks):
        raise SystemExit(1)
