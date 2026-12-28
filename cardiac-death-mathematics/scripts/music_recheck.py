"""Independent exact competing-risk CIF using reverse dynamic programming, no record storage."""
import os, csv, io, subprocess, hashlib, json
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
ROOT=Path(__file__).resolve().parents[1]
def fetch():
    url='https://physionet.org/files/music-sudden-cardiac-death/1.0.1/subject-info.csv'
    raw=Path(os.environ["MUSIC_CSV"]).read_bytes() if os.environ.get("MUSIC_CSV") else subprocess.check_output(['curl','-fsSL','--retry','3',url])
    assert hashlib.sha256(raw).hexdigest()=='dae6975035fbc38e36bb57305021b31205f62e4e7af4b213cceeb781367fdd45'
    reader=csv.reader(io.StringIO(raw.decode('latin1')),delimiter=';')
    header=next(reader)
    assert 'LVEF' in header[51]
    rows=list(reader)
    assert len(set(r[0] for r in rows))==len(rows)==992
    return [(int(r[1]),int(r[3] or 0),int(r[4]),float(r[51].replace(',','.')) if r[51].strip() else None) for r in rows]
def backward(rows,horizon):
    # Conditional chance from each failure time forward, resolved backwards
    at_risk=len(rows); steps=[]
    days=Counter(t for t,x,d,z in rows if t<=horizon)
    for t,n in sorted(days.items()):
        deaths=sum(x in (2,3) for day,x,d,z in rows if day==t)
        scd=sum(d==3 for day,x,d,z in rows if day==t)
        steps.append((at_risk,deaths,scd))
        at_risk-=n
    value=F()
    for risk,exit_count,event in reversed(steps):
        value=(event+(risk-exit_count)*value)/risk
    return value
def main():
    rows=fetch()
    assert all((d!=0)==(x==3) for t,x,d,z in rows)
    out={'all_people':len(rows),'all_SCD':sum(d==3 for _,_,d,_ in rows),'missing':sum(z is None for *_,z in rows)}
    groups=[[r for r in rows if r[-1] is not None and (r[-1]>35)==g] for g in [False,True]]
    for t in (365,1095):
        h,l=groups; a,b=[backward(g,t) for g in groups]
        out[str(t)]={'N':[len(h),len(l)],'events':[sum(d==3 and day<=t for day,x,d,z in g) for g in groups],
          'incidence':[float(a),float(b)],'L_share':float(len(l)*b/(len(l)*b+len(h)*a))}
    print(out)
    (ROOT/'results/music_check.json').write_text(json.dumps(out,indent=2))
if __name__=='__main__':main()
