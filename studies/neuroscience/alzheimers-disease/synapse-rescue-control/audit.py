"""[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]
Check individual chart performance, negative controls and transport specificity.
"""
from cohorts import BANKS, BLOCK, FIELDS, generate, digest
from design import *
from early import EARLY, PRIMARY
import io


def inspect_bank(name,save=True):
    """Use only the channels available to the decision rule. Keep all losses."""
    manifest=json.loads((ROOT/'charts'/(name+'.json')).read_text())
    counts={p:np.zeros((3,4),int) for p in PROTOCOLS}
    full=[]
    meta=[]
    for block in range(BANKS[name][1]):
        d,f=generate(name,block)
        assert digest(d,f)==manifest['blocks'][block]['sha256']
        reads={}
        for t in (24,48,56):
            vis,_,y,e,sham,h,probe,ref=d[:,TIMES.index(t),:8].T
            reads[t]=(vis==1,e,e-sham,h,probe,ref,y)
        for protocol in counts:
            label=call(reads,(48,56),protocol)
            np.add.at(counts[protocol],(f[:,0].astype(int)-1,label),1)
        if save:
            # Compact measured channels only. NaN marks loss of contact.
            full.append(d[:,:,:8].astype('<f2'))
            meta.append(f)
    if full:
        buff=io.BytesIO()
        np.savez_compressed(buff,tag=TAG,hours=TIMES,
            observations=np.concatenate(full),fields=FIELDS[:8],metadata=np.concatenate(meta),
            metadata_fields=['fate','slow','inward','noisy','reserve','complement','gain'])
        publish(ROOT/'charts'/(name+'.npz'),buff.getvalue())
    for p,mat in counts.items():
        for j,row in enumerate(mat):
            yield dict(bank=name,protocol=p,true_type=j+1,missing_or_inconclusive=row[0],
                       healthy=row[1],noisy=row[2],ghost=row[3],
                       recall=row[j+1]/row.sum(),coverage=row[1:].sum()/row.sum(),
                       accuracy_among_calls=row[j+1]/max(1,row[1:].sum()))


def contrasts():
    for label,kw in [('Vehicle',dict(a=0,c=0,s=0)),('Blockade',dict(a=0,c=0,s=0,b=1)),
                     ('Clearance',dict(c=0,s=0)),('Calming',dict(a=0,s=0)),('Sparing',dict(a=0,c=0)),
                     ('Pair',dict(s=0)),('Combined',{}),('High leak',dict(leak=.035)),
                     ('Inward',dict(twin=True)),('No TREM2',dict(trem2=0))]:
        for start in [5,8]:
            for f in [1,2,3]:
                for r in micro(f,start=start,visits=[24,32,40,48,56],**kw):
                    yield dict(strategy=label,start=start,fate=f,**r)


def negative():
    # Exchangeable treatment and control sites under a sharp no-treatment null.
    # Split independent simulated trials, retaining independent donor pairs within each.
    n=4000
    d,m=PRIMARY
    for i,stress in enumerate(STRESS):
        data,_=samples(90311+i,n,d,m,*EARLY,stress,False)
        _,pred=data['Full'][0]
        u,v=np.split(pred,2,axis=0)
        diff=(u==1).sum(2)-(v==1).sum(2)
        p=SIGN[(diff!=0).sum(1),(diff>0).sum(1)]
        yield dict(stress=stress,trials=n//2,sign_rejection=np.mean(p<=.05))


def extensions():
    d,m=PRIMARY
    base=evaluate(EARLY,485503,1200,[d],[m],PROTOCOLS)
    report('early_ablations',(dict(protocol=p,stress=s,**worst([r for r in base if r['protocol']==p and r['stress']==s]))
                       for p,s in product(PROTOCOLS,STRESS)))
    for name,kw in [('Rare ghosts',dict(rare=True)),('Reference gain 0.4',dict(refgain=.4)),
                    ('Flux offset +0.010',dict(fluxshift=.010))]:
        yield dict(challenge=name,**worst(evaluate(EARLY,863351,1200,[d],[m],**kw)))


def clocks():
    for a,c,s in [(.8,.65,.55),(.8,.65,1.),(.6,.65,.35),(0,0,0)]:
        row=window(a,c,s)
        k,f=row['k'],row['f']
        eq=k/(2*k+f)
        crossing=np.log((.2-eq)/(.1-eq))/(2*k+f) if eq<.1 else 'never'
        yield dict(a=a,c=c,s=s,**row,x_inf=eq,cross_from_20pct_h=crossing)


def combined_intervals():
    for name in ('confirmation','replication','early_confirmation','early_replication'):
        with (RESULTS/(name+'.csv')).open() as f:
            for r in csv.DictReader(f):
                k,n=int(r['correct']),int(r['reps'])
                yield dict(study=name,stress=r['stress'],mechanism=r['mechanism'],correct=k,trials=n,
                           lower_all32=float(lower(k,n,32)))


if __name__=='__main__':
    report('individual',(r for bank in BANKS for r in inspect_bank(bank)))
    report('contrasts',contrasts())
    report('null',negative())
    report('clocks',clocks())
    report('early_challenges',extensions())
    report('joint_bounds',combined_intervals())
