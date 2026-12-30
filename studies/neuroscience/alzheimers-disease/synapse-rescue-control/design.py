"""[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]
A prospective, finite-grid search with separate trial-level confirmation.
"""
import csv
from functools import lru_cache
from itertools import product
from math import comb
from scipy.special import betaincinv
from model import *

STRESS=('Clean','Slow','Bursts','Combined')
PROTOCOLS=('Static','Electrical','Fast PS','Flux','Reference','Full','No sham')
DONORS=tuple(range(5,25))
SIZES=tuple(range(1,17))  # per arm per donor
TIMING=list(product((8,12),(32,40),((8,16),(16,24),(24,32))))
DEV,CONF=800,3000
TRAIN_SEED,TEST_SEED=489125,982147
MECH=('Outward','Inward')
CELLS=len(STRESS)*len(MECH)
# Exact paired sign test. Ties omitted and one-sided predeclared.
SIGN=np.array([[sum(comb(n,k) for k in range(x,n+1))/2**n if x<=n else 1
                for x in range(25)] for n in range(25)])


def report(name,rows):
    rows=list(rows)
    from io import StringIO
    f=StringIO(newline='')
    writer=csv.DictWriter(f,fieldnames=[*rows[0],'tag'])
    writer.writeheader()
    for row in rows:
        writer.writerow(dict(row,tag=TAG))
    publish(RESULTS/(name+'.csv'),f.getvalue())


def lower(k,n,family=CELLS):
    """Bonferroni-adjusted lower endpoints of two-sided 95% exact intervals."""
    return np.where(np.asarray(k)>0,betaincinv(np.maximum(1,k),n-np.asarray(k)+1,.025/family),0)


@lru_cache(maxsize=32)
def table(start,wash,slow,twin,treated,dt=1.):
    # Discrete state grid defines the sampling law exactly. No fitted templates.
    grid=np.indices((3,5,3,3)).reshape(4,-1)
    f,r,g,h=grid
    kwargs={} if treated else dict(a=0.,s=0.,c=0.)
    states=micro(f+1,slow=slow,twin=twin,start=start,wash=wash,reserve=.78+.10*r,
                 gain=.80+.20*g,complement=.72+.28*h,visits=TIMES,dt=dt,**kwargs)
    return {row['t']:{k:np.broadcast_to(v,f.shape).copy() for k,v in row.items()} for row in states}


def assay(rng,dims,twin,harsh,offset=0):
    """Two independent initial PS fractions in matched sister membranes, plus ATP control."""
    k,f=(.040,.240) if twin else (.020,.120)
    common=rng.normal(0,.12,dims)
    # Correlated donor efficiency. Four technical repeats averaged in each channel.
    def flux(x,energy):
        return (1+common)*(k*(1-2*x)-f*x*energy)+rng.normal(0,.0036 if harsh else .0026,dims)
    v1,v2,v3=flux(.05,1),flux(.30,1),flux(.30,.5)
    ko,fi=invert(v1,v2)
    challenge=(v3-v2)/.15
    # Require transport and ATP response to agree, with a no-call band.
    return ko+offset,fi,challenge


def measures(rng,sz,phenotype,idx,states,start,times,harsh,donor,stress,refgain=1):
    """All channels share a contact identity and monotonically lost follow-up."""
    alive=rng.random(sz)
    lost=rng.exponential(1,sz)
    gain,effect,drift,off=donor
    N=lambda:rng.standard_normal(sz)
    reads={}
    for t in (24,*times):
        r=states[t]
        def x(k): return r[k][idx]
        visible=(alive<x('survival'))&(lost>(t-start)*(.0038 if harsh else .0018))
        E,H=x('E'),x('H')
        # Equal pulse and sham windows. Elevated bursts can mimic transmission.
        p=np.clip((.65 if harsh else .22)*H,0,.92)
        stim=rng.binomial(12,p)/12
        sham=rng.binomial(12,p)/12
        raw=E*gain+effect+.92*stim+.061*N()
        subtract=raw-.92*sham
        spontaneous=rng.poisson(40*H)/40+.03*N()+drift
        lag=x('ref')*off
        probe=x('PS')+lag+.012*N()
        ref=refgain*lag+.009*N()
        # The static channel has unknown gain and saturates.
        signal=x('C')+.4*stim
        calcium=signal/(.35+signal)*gain*np.exp(-.004*(t+4))+.07*N()
        reads[t]=(visible,raw,subtract,spontaneous,probe,ref,calcium)
    return reads


def call(reads,times,protocol):
    """No latent state, labels or mechanism assignment are accessible here."""
    if protocol=='Static':
        present,*_,y=reads[24]
        return np.where(present,np.where(y>.68,2,np.where(y<.48,3,1)),0)
    votes=[]
    for t in times:
        visible,raw,net,h,p,ref,_=reads[t]
        ev=raw if protocol in ('Electrical','No sham') else net
        ps=p-ref if protocol in ('Reference','Full','No sham') else p
        clear=(ps<.10) if protocol!='Electrical' else True
        healthy=(ev>.53)&(h<.32)&clear
        noisy=(h>.54)&(ev<.40)
        ghost=(ev<.24)&(h<.32)
        votes.append(np.where(visible,healthy*1+noisy*2+ghost*3,0))
    return np.where(votes[0]==votes[1],votes[0],0)


def samples(seed,n,d,m,start,wash,offsets,stress,twin,protocols=('Full',),
            rare=False,refgain=1,fluxshift=0,dt=1.):
    """Generate full trials. Same donor biology in paired wells, distinct sites."""
    rng=np.random.default_rng(seed)
    harsh=stress in ('Bursts','Combined')
    slow=stress in ('Slow','Combined')
    D=(n,d,1)
    sz=(n,d,m)
    normal=lambda:rng.standard_normal(D)
    donor=(1+.06*normal(),.034*normal(),.035*normal(),1+.09*normal())
    reserve=normal()
    batch=normal()
    comp=normal()
    ko,fi,challenge=assay(rng,D,twin,harsh,fluxshift)
    # A varied mixture in each independent culture, with no supplied site labels.
    p1=np.clip(1/3+.065*batch,.15,.55)
    p3=np.clip((.06 if rare else 1/3)+(.015 if rare else .06)*normal(),.02,.41)
    data={p:[] for p in protocols}
    for treated in (True,False):
        u=rng.random(sz)
        f=np.where(u<p1,1,np.where(u>=1-p3,3,2))
        r=np.clip(np.rint(2+.67*reserve+.87*rng.standard_normal(sz)),0,4).astype(int)
        g=np.clip(np.rint(1+.53*batch+.55*rng.standard_normal(sz)),0,2).astype(int)
        h=np.clip(np.rint(1+.6*comp+.47*rng.standard_normal(sz)),0,2).astype(int)
        idx=((f-1)*5+r)*9+g*3+h
        states=table(start,wash,slow,twin,treated,dt)
        times=tuple(wash+delta for delta in offsets)
        reads=measures(rng,sz,f,idx,states,start,times,harsh,donor,stress,refgain)
        for protocol in protocols:
            pred=call(reads,times,protocol)
            data[protocol].append((f,pred))
    return data,(ko[:,:,0],fi[:,:,0],challenge[:,:,0])


def prefix(x,ds,ms):
    return x.cumsum(2)[:,:,np.array(ms)-1].cumsum(1)[:,np.array(ds)-1]


def score(pair,assays,twin,protocol,ds,ms):
    """Each trial must call the common mechanism and all three treated types,
    get no treated calls wrong, and show a positive paired rescue contrast.
    """
    (y,p),(_,q)=pair
    ok=(y==p)
    wrong=prefix((p!=0)&~ok,ds,ms)>0
    witnesses=[]
    for f in (1,2,3):
        represented=((ok&(y==f)).cumsum(2)[:,:,np.array(ms)-1]>0)
        witnesses.append(represented.cumsum(1)[:,np.array(ds)-1]>=2)
    contrast=((p==1)*1-(q==1)*1).cumsum(2)[:,:,np.array(ms)-1]
    nonties=(contrast!=0).cumsum(1)[:,np.array(ds)-1]
    wins=(contrast>0).cumsum(1)[:,np.array(ds)-1]
    significant=SIGN[nonties,wins]<=.05
    evidence=np.logical_and.reduce(witnesses)&~wrong
    k,f,z=[x.cumsum(1)[:,np.array(ds)-1]/np.array(ds) for x in assays]
    mechanism=np.where((k<.027)&(f<.165)&(z<.165),1,
                 np.where((k>.033)&(f>.195)&(z>.195),2,0))
    if protocol not in ('Flux','Full','No sham'):
        mechanism[:]=0
    success=evidence&significant&(mechanism[:,:,None]==1+int(twin))
    resolved=[((p==j).cumsum(2)[:,:,np.array(ms)-1]>0).cumsum(1)[:,np.array(ds)-1]>=2 for j in (1,2,3)]
    issued=np.logical_and.reduce(resolved)&significant&(mechanism[:,:,None]!=0)
    ns=success.sum(0)
    return dict(correct=ns,power=success.mean(0),lower=lower(ns,len(y)),
                abstain=1-issued.mean(0),wrong_trial=(issued&~success).mean(0),
                fate_power=evidence.mean(0),contrast=significant.mean(0),
                coverage=prefix(p!=0,ds,ms).mean(0)/np.outer(ds,ms),
                **{'fate'+str(j+1):v.mean(0) for j,v in enumerate(witnesses)})


def evaluate(schedule,seed,n,ds,ms,protocols=('Full',),**changes):
    start,wash,offsets=schedule
    results=[]
    for i,(stress,twin) in enumerate(product(STRESS,(False,True))):
        data,assays=samples(seed+i,n,max(ds),max(ms),start,wash,offsets,stress,twin,protocols,**changes)
        for protocol in protocols:
            stats=score(data[protocol],assays,twin,protocol,ds,ms)
            for x,d in enumerate(ds):
                for y,m in enumerate(ms):
                    results.append(dict(protocol=protocol,stress=stress,fate='All three',mechanism=MECH[int(twin)],
                        donors=d,per_donor=2*m,total=2*m*d,start=start,wash=wash,post1=wash+offsets[0],
                        post2=wash+offsets[1],reps=n,**{k:v[x,y].item() for k,v in stats.items()}))
    return results


def worst(rows):
    return dict(power=min(r['power'] for r in rows),lower=min(r['lower'] for r in rows),
                abstain=max(r['abstain'] for r in rows),fate_power=min(r['fate_power'] for r in rows))


def grid():
    summaries=[]
    for j,schedule in enumerate(TIMING):
        cells=evaluate(schedule,TRAIN_SEED,DEV,DONORS,SIZES,('Full','Flux','No sham'))
        groups={}
        for cell in cells:
            groups.setdefault((cell['protocol'],cell['donors'],cell['per_donor']),[]).append(cell)
        for method,d,m in product(('Full','Flux','No sham'),DONORS,SIZES):
            rows=groups[method,d,2*m]
            summaries.append(dict(index=j,protocol=method,**{k:rows[0][k] for k in ('donors','per_donor','total','start','wash','post1','post2')},**worst(rows)))
    selected=min((r for r in summaries if r['lower']>=.95),
                 key=lambda r:(r['total'],r['donors'],-r['lower'],r['post2'],r['index']))
    return selected,[dict(r,selected=int(r==selected)) for r in summaries]


def discover():
    selected,rows=grid()
    lock=json.loads((ROOT/'locked.json').read_text())
    assert all(selected[k]==lock[k] for k in ('protocol','index','start','wash','post1','post2','donors','per_donor','total'))
    print('Selected',selected,flush=True)
    report('power',(r for r in rows if r['index']==selected['index'] and r['protocol']==selected['protocol']))
    report('timings',(dict(index=i,start=t[0],wash=t[1],post1=t[1]+t[2][0],post2=t[1]+t[2][1],
         minimum=min(r['total'] for r in rows if r['index']==i and r['lower']>=.95),
         best_lower=max(r['lower'] for r in rows if r['index']==i)) for i,t in enumerate(TIMING)))
    import gzip,io
    out=io.StringIO()
    w=csv.DictWriter(out,fieldnames=[*rows[0],'tag'])
    w.writeheader()
    for r in rows:
        w.writerow(dict(r,tag=TAG))
    publish(RESULTS/'grid.csv.gz',gzip.compress(out.getvalue().encode(),mtime=0))


def confirm():
    lock=json.loads((ROOT/'locked.json').read_text())
    assert lock['seed']==TEST_SEED and lock['mc_trials']==CONF
    schedule=TIMING[lock['index']]
    ds=[lock['donors']]
    ms=[lock['per_donor']//2]
    allcells=evaluate(schedule,TEST_SEED,CONF,ds,ms,PROTOCOLS)
    conf=[r for r in allcells if r['protocol']==lock['protocol']]
    report('confirmation',conf)
    report('ablation_cells',allcells)
    report('ablation',(dict(protocol=p,stress=s,**worst([r for r in allcells if r['protocol']==p and r['stress']==s]))
                       for p,s in product(PROTOCOLS,STRESS)))
    print('Confirmation',worst(conf),flush=True)
    repl=evaluate(schedule,lock['replication_seed'],CONF,ds,ms)
    report('replication',repl)
    print('Replication',worst(repl),flush=True)
    report('misspecification',(dict(challenge=name,**worst(evaluate(schedule,961723,800,ds,ms,**kw)))
                               for name,kw in [('Rare ghosts',dict(rare=True)),('Reference gain 0.4',dict(refgain=.4)),
                                               ('Flux offset +0.010',dict(fluxshift=.010))]))


if __name__=='__main__':
    discover()
    confirm()
