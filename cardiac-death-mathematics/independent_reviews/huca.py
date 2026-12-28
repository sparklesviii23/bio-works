"""Alternative HUCA scorer. Integer ADC arithmetic and explicit tied pair counts.
Same peak-selection library as the main study. No participant-level output.
"""
import csv,io,json,zipfile,statistics
from fractions import Fraction
from pathlib import Path
import numpy as np
from scipy.signal import find_peaks
R=Path(__file__).resolve().parents[1]
def release(i):
    with zipfile.ZipFile(R/f'data/zenodo/raw/hu{i}.zip') as z:
        def get(t):return z.read(next(p for p in z.namelist() if p.endswith('/'+t)))
        labels={r['patient_id']:int(r['brugada']) for r in csv.DictReader(io.StringIO(get('metadata.csv').decode()))}
        signals={Path(p).stem:z.read(p) for p in z.namelist() if p.endswith('.dat')}
        headers={Path(p).stem:z.read(p) for p in z.namelist() if p.endswith('.hea')}
        assert labels.keys()==signals.keys()==headers.keys()
        return labels,signals,headers
def score(raw):
    a=np.frombuffer(raw,'<i2').astype('int64').reshape(-1,12)
    d=a[1:]-a[:-1]
    sums=np.r_[0,np.einsum('ij,ij->i',d,d)]
    v=np.pad(sums,1)
    energy=v[:-2]+v[1:-1]+v[2:]
    peaks=find_peaks(energy,height=np.percentile(energy,99)*.15,distance=40)[0]
    def mid(t,c):
        x=sorted(a[t:t+6,c])
        return int(x[2]+x[3])
    def contrast(t):return mid(t,6)-mid(t,8)
    vals=[contrast(t+8)-contrast(t-16) for t in peaks if 16<=t<=len(a)-16]
    assert len(vals)>=4
    return int(2*statistics.median(vals)) # quarter ADC units
def check():
    x,a,h=release(1);y,b,k=release(2)
    assert a==b and h==k and len(a)==363 and len(set(a.values()))==359
    order=sorted(a)
    s=np.array([score(a[i]) for i in order],dtype=int)
    wins2=(s[:,None]>s)*2+(s[:,None]==s)
    report=json.loads((R/'results/zenodo_huca.json').read_text())
    reference=report['primary_80ms']
    rng=np.random.default_rng(report['seed'])
    n=len(s);B=report['bootstrap_n']
    draws=rng.integers(n,size=(B,n))
    weights=np.zeros((B,n))
    np.add.at(weights,(np.arange(B)[:,None],draws),1)
    result={'credit':report['credit'],'signals':len(s),'distinct':len(set(a.values()))}
    def rank(which,labels):
        z=np.array([int(labels[i]>0) for i in order])
        tot=int(z.sum()*(n-z.sum()))
        twice=int(z@wins2@(1-z))
        p=weights*z; q=weights*(1-z)
        sample=((p@wins2)*q).sum(1)/(2*p.sum(1)*q.sum(1))
        result[which]=dict(twice_wins_plus_ties=twice,all_pairs=tot,auc=str(Fraction(twice,2*tot)))
        return Fraction(twice,2*tot),sample
    e1,c1=rank('v1',x);e2,c2=rank('v2',y)
    result['v2_minus_v1']=dict(auc=str(e2-e1))
    for which,est,dist in [('v1',e1,c1),('v2',e2,c2),('v2_minus_v1',e2-e1,c2-c1)]:
        interval=np.quantile(dist,[.025,.975])
        result[which]['percentile95']=interval.tolist()
        assert abs(float(est)-reference[which]['estimate'])<1e-14
        np.testing.assert_allclose(interval,reference[which]['percentile95'],rtol=0,atol=1e-13)
    (R/'results/huca_integer_audit.json').write_text(json.dumps(result,indent=2)+'\n')
    print(result)
if __name__=='__main__':check()
