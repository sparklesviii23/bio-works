"""[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]"""
from model import ROOT,publish
from hashlib import sha256
import csv
import json
from model import TAG


def main():
    files=[]
    for p in sorted(ROOT.rglob('*')):
        rel=p.relative_to(ROOT)
        if not p.is_file() or any(x.startswith('.') or x=='__pycache__' for x in rel.parts):
            continue
        if p.name=='SHA256SUMS':
            continue
        assert p.stat().st_size>0 and not p.name.endswith(('.saving','.pending')),p
        if p.suffix=='.csv':
            with p.open() as f:
                rows=list(csv.DictReader(f))
                assert rows and all(row['tag']==TAG for row in rows),p
        if p.suffix=='.json':
            rows=json.loads(p.read_text())
            assert all(row['tag']==TAG for row in (rows if isinstance(rows,list) else [rows])),p
        files.append(f'{sha256(p.read_bytes()).hexdigest()}  {rel}')
    publish(ROOT/'SHA256SUMS','\n'.join(files)+'\n')
    print(len(files),'artifacts indexed')


if __name__=='__main__':
    main()
