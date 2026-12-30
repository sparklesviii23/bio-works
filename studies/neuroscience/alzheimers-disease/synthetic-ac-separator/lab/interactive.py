"""Additional replay data for the disconnected viewer."""
from .config import ROOT,read_csv,write_csv,LABEL
from .bracket_read import unpack,SPANS
from .ordered import cuts
import math

def drift_input():
    rows=read_csv('bracket_example',ROOT/'charts')
    items={}
    tests=[]
    for channel in ['B','A3.5','A90','C']:
        data=unpack(rows,channel)
        values=[]
        observations=[]
        for t,y in data:
            u=[];v=[]
            for j,g in enumerate(SPANS):
                p=2**(-g/.75)
                u.append((y[2*j+1]-p*y[2*j])/(1-p))
                v.append((t[2*j+1]-p*t[2*j])/(1-p))
            observations.append([*u,*v])
            raw=u[1]-u[0]
            slope=(v[1]-v[0])/180.
            adjusted=raw-(u[2]-u[0])*(v[1]-v[0])/(v[2]-v[0])
            values.append([raw,slope,adjusted])
        items[channel]=observations
        k=int(cuts(len(data))[-1])
        for shift in (-1.20,-.60,0.,.60,1.20):
            for mode in ('two','three'):
                d=[x+shift*r if mode=='two' else c for x,r,c in values]
                tests.append(dict(label=LABEL,channel=channel,shift=shift,mode=mode,negative=sum(x<0 for x in d),
                    positive=sum(x>0 for x in d),mean=math.fsum(d)/len(d),threshold=k,eligible=len(d)))
    write_csv('drift_replay',tests)
    return dict(data=items,threshold=k)

def cognitive():
    rows=read_csv('digital_confirmation')
    d={}
    for q in rows:
        d.setdefault(q['N'],{})[q['h_days']]={k:float(q[k]) for k in (
            'ac_accuracy','ac_auc','three_accuracy','worst_recall','mean_oracle','max_rule_min_bound')}
    test={}
    names={'reference':'Reference','two_speed':'Two speeds','four_hill':'Four Hill components','joint':'Combined challenge',
           'half_residual':'50% residual','double_error':'Double noise','joint_double':'Combined plus double noise',
           'high_residual':'90% residual','missed':'Many missing visits','no_signal':'100% residual'}
    for r in read_csv('digital_stress'):
        if r['N']=='20000' and r['scenario'] in names:
            z=test.setdefault(r['scenario'],dict(name=names[r['scenario']],data={}))
            z['data'][r['h_days']]=[float(r[k]) for k in ('ac_accuracy','three_accuracy','worst_recall')]
    calendar={}
    for q in read_csv('calendar_errors'):
        a=calendar.setdefault(q['decay_days'],{}).setdefault(q['shared_day_sd'],{}).setdefault(q['h_days'],{})
        a[q['enrollment_days']]=float(q['ac_accuracy'])
    return dict(metrics=d,challenges=test,calendar=calendar)

