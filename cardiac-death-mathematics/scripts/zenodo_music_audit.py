"""Independent audit of MUSIC by inverse censoring weighting and joint adverse completions."""
import csv,hashlib,io,json,os
from collections import Counter
from fractions import Fraction
from pathlib import Path
from urllib.request import urlopen
ROOT=Path(__file__).resolve().parents[1]
def main():
    src=os.environ.get('MUSIC_CSV')
    raw=(Path(src).read_bytes() if src else urlopen('https://physionet.org/files/music-sudden-cardiac-death/1.0.1/subject-info.csv',timeout=60).read())
    if hashlib.sha256(raw).hexdigest()!='dae6975035fbc38e36bb57305021b31205f62e4e7af4b213cceeb781367fdd45':
        raise ValueError('MUSIC version')
    records=csv.DictReader(io.StringIO(raw.decode('latin1')),delimiter=';')
    groups={'H':[],'L':[],'U':[]}
    for r in records:
        ef=r['LVEF (%)']
        cause=r['Cause of death']
        exit=r['Exit of the study']
        group=('H' if int(ef)<=35 else 'L') if ef else 'U'
        groups[group].append((int(r['Follow-up period from enrollment (days)']),
                              'S' if cause=='3' else 'X' if exit in ('2','3') else 'C'))
    out={}
    ref=json.loads((ROOT/'statistical_analysis/music.json').read_text())
    for name,h in [('12m',365),('36m',1095)]:
        counts={}
        checks={}
        for g,rows in groups.items():
            n=len(rows)
            events=Counter((d,k) for d,k in rows if d<=h)
            counts[g]=Counter(k for d,k in rows if d<=h)
            if g=='U': continue
            weight=Fraction(1)
            risk=Fraction(0)
            for day in sorted({d for d,k in events}):
                risk+=weight*events[day,'S']/len(rows)
                n_after_deaths=n-events[day,'S']-events[day,'X']
                if events[day,'C']:
                    weight*=Fraction(n_after_deaths,n_after_deaths-events[day,'C'])
                n=n_after_deaths-events[day,'C']

            checks[g]=float(risk)
            assert abs(checks[g]-ref[name]['groups'][g]['CIF_scd'])<1e-14
        s=counts['L']['S']
        t=counts['H']['S']
        u=counts['U']['S']+counts['U']['C']
        lo=Fraction(s,s+t+counts['H']['C']+u)
        hi=Fraction(s+counts['L']['C']+u,s+t+counts['L']['C']+u)
        out[name]=dict(cif_ipcw=checks,counts=counts,full_992_unrestricted_completion=[str(lo),str(hi)])
    (ROOT/'results/zenodo_music_audit.json').write_text(json.dumps(out,indent=2)+'\n')
if __name__=='__main__':main()
