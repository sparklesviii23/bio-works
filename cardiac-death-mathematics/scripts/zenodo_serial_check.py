"""Independent aggregate recheck of serial ECG rows by reading OOXML directly."""
from collections import defaultdict
from datetime import datetime
import hashlib,json,math,statistics,zipfile
from pathlib import Path
from xml.etree import ElementTree as ET
ROOT=Path(__file__).resolve().parents[1]
def main():
    report=json.loads((ROOT/'results/zenodo_serial.json').read_text())
    path=ROOT/'data/zenodo/raw/auto.xlsx'
    if hashlib.sha256(path.read_bytes()).hexdigest()!=report['source']['sha256']:
        raise ValueError('Check serial XLSX')
    with zipfile.ZipFile(path) as z:
        ns='{http://schemas.openxmlformats.org/spreadsheetml/2006/main}'
        strings=[''.join(t.text or '' for t in s.iter(ns+'t')) for s in ET.fromstring(z.read('xl/sharedStrings.xml'))]
        tree=ET.fromstring(z.read('xl/worksheets/sheet1.xml'))
    rows=defaultdict(lambda:defaultdict(list))
    pid=date=None
    seen=set()
    # Consecutive runs independently recover the merge-aware grouping for these pinned bytes.
    for r in tree.iter(ns+'row'):
        i=r.attrib['r']
        if int(i)<4:continue
        row={}
        for c in r.iter(ns+'c'):
            letter=c.attrib['r'][:-len(i)]
            if letter not in {'A','B','AD','IP','IR','KL','KN'}:continue
            val=c.findtext(ns+'v')
            if val is not None:
                row[letter]=strings[int(val)] if c.attrib.get('t')=='s' else float(val)
        if 'A' in row:
            pid=int(row['A'])
            date=None
        if 'B' in row:date=row['B']
        assert pid and date
        stamp=datetime.fromisoformat(date+'T'+row['AD'])
        assert (pid,stamp) not in seen
        seen.add((pid,stamp))
        rows[pid][stamp.date()].append((row['KL']-row['KN'],row['IP']-row['IR'] if min(row['IP'],row['IR'])>0 else None))
    ids=sorted((p for p,a in rows.items() if len(a)>1),key=lambda p:hashlib.sha256(('cardiac-ZL-v2/'+str(p)).encode()).hexdigest())
    def extremes(p,j):
        d=rows[p]
        return [statistics.median(v[j] for v in d[k] if v[j] is not None)
                if any(v[j] is not None for v in d[k]) else None for k in (min(d),max(d))]
    pairs=[extremes(p,0) for p in ids]
    qrs=[extremes(p,1) for p in ids]
    both=[(b-a,d-c) for (a,b),(c,d) in zip(pairs,qrs) if None not in (c,d)]
    k=len(ids)*2//3
    mu=statistics.fmean(b for _,b in pairs[:k])
    diff=statistics.fmean(abs(a-b)-abs(mu-b) for a,b in pairs[k:])
    numerics={'stability_r':statistics.correlation(*zip(*pairs)),
              'change_r':statistics.correlation(*zip(*both)),'heldout_delta':diff}
    expected=[report['results']['st80']['r']['estimate'],report['results']['change_association']['r']['estimate'],
              report['results']['heldout_st80']['delta']['estimate']]
    assert all(math.isclose(x,y,abs_tol=1e-12) for x,y in zip(numerics.values(),expected))
    assert len(rows)==report['flow']['nominal_people'] and len(seen)==report['flow']['unique_person_timestamps']
    result=dict(people=len(rows),times=len(seen),days=sum(map(len,rows.values())),paired=len(pairs),**numerics)
    (ROOT/'results/zenodo_serial_check.json').write_text(json.dumps(result,indent=2)+'\n')
if __name__=='__main__':main()
