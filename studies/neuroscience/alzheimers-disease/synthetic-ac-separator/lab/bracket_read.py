"""Independent reader of the synthetic six-observation file.

Run python lab/bracket_read.py for a replay with the standard library only.
The export stage is a separate entry point called during the full rebuild.
"""
from pathlib import Path
from itertools import product
import csv,math

HERE=Path(__file__).resolve().parents[1]
VISITS=('early_1','early_2','return_1','return_2','late_1','late_2')
CHANNELS=('A3.5','A7','A14','A30','A90','C','B')
EVENTS=('early_event','return_event','late_event')
LEVELS=('early_report','return_report','late_report')
CUT=math.log(200.)
BANDS={'shared10':(.65,.85),'shared25':(.5,1.)}
SPANS=(3.,35/24,3.)

def unpack(rows,key):
    out=[]
    for row in rows:
        names=(*VISITS,*EVENTS,*LEVELS,*(key+'_'+k for k in VISITS))
        if not all(row[k] for k in names):continue
        z=tuple(float(row[k]) for k in names)
        if not all(map(math.isfinite,z)):raise ValueError('Nonfinite observation')
        t,events,reports,y=z[:6],z[6:9],z[9:12],z[12:]
        if not all(t[i]<t[i+1] for i in range(5)):raise ValueError('Visit order')
        if not all(abs(t[2*i+1]-t[2*i]-SPANS[i])<1e-8 for i in range(3)):
            raise ValueError('The corner test uses a common span on each window')
        if abs(t[2]-events[1]-1/24)>1.e-8 or any(t[2*i]<=u for i,u in enumerate(events)):
            raise ValueError('Mismatched event')
        if min(reports)<=0:raise ValueError('Invalid exposure')
        if reports[1]*.90<1.10*max(reports[0],reports[2]):continue
        out.append((t,y))
    return out

def contrast(t,y,taus):
    # Apply the correction to the timestamps and the observations separately.
    q=[]
    m=[]
    for j,(gap,tau) in enumerate(zip(SPANS,taus,strict=True)):
        a,b=2*j,2*j+1
        factor=2**(-gap/tau)
        q.append((t[b]-factor*t[a])/(1-factor))
        m.append((y[b]-factor*y[a])/(1-factor))
    assert q[0]<q[1]<q[2]
    return ((q[2]-q[1])*(m[1]-m[0])+(q[1]-q[0])*(m[1]-m[2]))/(t[5]-t[1])

def score(samples,band):
    logs=[]
    for v in product(band,repeat=3):
        d=[contrast(t,y,v) for t,y in samples]
        def term(x):
            z=x/4.
            return math.log(2)-max(z,0.)-math.log1p(math.exp(-abs(z)))
        logs.append((math.fsum(term(x) for x in d),math.fsum(term(-x) for x in d)))
    lw=min(x for x,y in logs)
    hi=min(y for x,y in logs)
    if lw>=CUT and hi>=CUT:raise ArithmeticError('Contradictory decisions')
    return lw,hi,'negative' if lw>=CUT else 'positive' if hi>=CUT else 'inconclusive'

def replay():
    with (HERE/'charts'/'bracket_example.csv').open(encoding='utf-8',newline='') as f:
        rows=list(csv.DictReader(f))
    for ch in CHANNELS:
        s=unpack(rows,ch)
        for tag,band in BANDS.items():
            neg,pos,decision=score(s,band)
            yield dict(label=rows[0]['label'],channel=ch,N=len(rows),eligible=len(s),method=tag,
                       min_log_drop=neg,min_log_rise=pos,log_cut=CUT,result=decision)

def export():
    from .bracket import prep,measured,BLOCK,ALL,write_csv,ROOT,LABEL,decide,corners,evidence
    import numpy as np
    # Deliberately use the first group under the combined challenge.
    st=prep(ALL['joint'][0],BLOCK,134000)
    n=4096
    t,ok,y,reports,_=measured(st)
    seen=st.available&(t<st.e.schedule.exit[:,None])&np.repeat(st.delivered,2,axis=1)
    events=st.delivered&(st.anchors<st.e.schedule.exit[:,None])
    out=[]
    for i in range(n):
        row=dict(label=LABEL,record=i+1)
        for j,k in enumerate(EVENTS):row[k]=st.anchors[i,j] if events[i,j] else ''
        for j,k in enumerate(LEVELS):row[k]=reports[i,j] if seen[i,[0,3,4][j]] else ''
        for j,k in enumerate(VISITS):row[k]=t[i,j] if seen[i,j] else ''
        for k,z in zip(CHANNELS,y,strict=True):
            for j,u in enumerate(VISITS):row[k+'_'+u]=z[i,j] if seen[i,j] else ''
        out.append(row)
    write_csv('bracket_example',out,ROOT/'charts')
    pred=decide(t,ok,y,(n,))
    records=list(replay())
    for method,band in BANDS.items():
        l,r=evidence(corners(t,y,band),ok,n)
        for row in records:
            if row['method']!=method:continue
            i=CHANNELS.index(row['channel'])
            assert row['eligible']==ok[:n].sum()
            assert abs(row['min_log_drop']-l[i,0])<1.e-6
            assert abs(row['min_log_rise']-r[i,0])<1.e-6
            result={-1:'negative',1:'positive',0:'inconclusive'}[int(pred[method,n][0][i,0])]
            assert row['result']==result
    write_csv('bracket_replay',records)
    print('Six-reading replay',len(records),'matches,',int(ok[:n].sum()),'eligible.',flush=True)

if __name__=='__main__':
    for x in replay():
        print(x['label'],x['channel'],x['method'],x['eligible'],'usable',
              round(x['min_log_drop'],3),round(x['min_log_rise'],3),x['result'])

