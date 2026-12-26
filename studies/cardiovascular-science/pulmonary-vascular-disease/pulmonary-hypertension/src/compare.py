"""Compare a separate execution to the current tables without modifying either run."""
import csv, hashlib, sys
from pathlib import Path
def tables(root):
    folder=Path(root)/'results'
    return {f.name:f for f in folder.glob('*.csv')}

def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

if __name__ == '__main__':
    here=Path.cwd()
    other=Path(sys.argv[1]).resolve()
    assert here.resolve()!=other
    a,b=tables(here),tables(other)
    assert a and set(a)==set(b),set(a)^set(b)
    rows=[]
    for k in sorted(a):
        assert not a[k].samefile(b[k]), k
        x,y=digest(a[k]),digest(b[k])
        rows.append((k,x,y,x==y))
    mismatch=[r[0] for r in rows if not r[-1]]
    print(f'{len(rows)} pairs, {len(mismatch)} different',mismatch[:20])
    if len(sys.argv)>2:
        outfile=Path(sys.argv[2])
        outfile.parent.mkdir(parents=True,exist_ok=True)
        with outfile.open('w',newline='') as f:
            w=csv.writer(f)
            w.writerow(['table','working_sha256','replay_sha256','byte_identical'])
            w.writerows(rows)
    if mismatch:sys.exit(1)
