"""Inverse residual search with a fixed set of twelve model checks.

Every candidate is one parameter vector for all experiments. A miss in a
finite search cannot prove an obstruction across all of biology.
"""
from __future__ import annotations
from multiprocessing import get_context
from concurrent.futures import ProcessPoolExecutor
from itertools import product
import os,math
from scipy.stats import qmc
from .empirical_constraints import evaluate,matrix
from .engine import *
from .io import write,budget
from .experiments import pair_check

# Domain endpoints. Positive scale parameters are sampled in log space.
# See the bound-by-bound qualifications in paper/BOUNDS.md.
BOUNDS={
    'diff':(52.,220.,True),'kd':(8.,42.,True),'poreG':(.00020,.0025,True),
    'scramble':(.55,1.8,True),'flip':(.55,1.8,True),'shield':(.16,.42,False),
    'tauGain':(.8,3.8,True),'pvLoss':(.65,1.25,False),'bioGain':(.72,1.28,False),
    'tauHours':(6.,120.,True),'tagHours':(2.,40.,True),'eatHours':(6.,96.,True),
    'isoformA':(0.,1.,False)}
OPS=('coop','transducer','valve','proof','tether','shear')
SEED=160923
DIMS=len(BOUNDS)
LATIN=768
NP=78
GENERATIONS=16

def decode(u):
    v=defaults()
    for x,(k,(a,b,log)) in zip(u,BOUNDS.items()):
        v[P[k]]=a*(b/a)**x if log else a+(b-a)*x
    return v

def encode(v):
    return np.array([math.log(v[P[k]]/a)/math.log(b/a) if log else (v[P[k]]-a)/(b-a)
                     for k,(a,b,log) in BOUNDS.items()])

def features(p,coarse=True):
    # A missing baseline leaves the entire row unscorable. These penalties
    # are used only for the optimizer, never reported as observed physiology.
    s=run(p=p,hours=0.)
    if s[0,S['lost']] or s[0,S['viability']]<.80:
        return np.r_[np.full(12,10.),np.zeros(9)]
    loss,r,_=evaluate(p,coarse)
    v=r[9]
    # The first twelve entries are maximum scaled violations by question.
    return np.r_[loss,v['opposite_min'],v['delayed_area'],r[6]['narrow_pump'],
         r[6]['narrow_flip'],r[2]['E_ratio'],r[1]['gain_14d'],r[11]['brake_first'],
         r[11]['brake_second'],r[4]['loss_fraction']]

def fitness(z,prior):
    d=np.minimum(z[:,:12],10.)
    miss=(d>0).sum(axis=1)
    # Prefer broad sign clearance, then small parameter displacement.
    robustness=np.clip(z[:,12]/.005,-1.,1.)
    return (3*miss+np.max(d,axis=1)+d.mean(axis=1)+.15*prior-.08*robustness)

def evaluate_block(arg):
    block,coarse=arg
    return np.stack([features(row,coarse) for row in block])

def batch(pool,values,coarse=True):
    assert len(values)>0
    values=np.asarray(values)
    jobs=[(values[i:i+4],coarse) for i in range(0,len(values),4)]
    if pool is None:return np.concatenate([evaluate_block(x) for x in jobs])
    return np.concatenate(list(pool.map(evaluate_block,jobs)))

def distance(parameters):
    return np.stack([encode(v)-encode(defaults()) for v in parameters])

def score(parameters,y):return fitness(y,(distance(parameters)**2).mean(axis=1))

def compact(p,z):
    return dict(params=as_dict('P',p),deficits=z[:12],passed=int(np.count_nonzero(z[:12]==0.)),
        sign_margin=z[12],area=z[13],pump=z[14],flip=z[15],E_ratio=z[16],
        gain=z[17],loss_fraction=z[20])

def direction(pool):
    # A two-axis transparent check, independent of stochastic optimization.
    hours=np.array([6,12,18,26,36,48,54,60,62,64,66,68,70,72,76,80,84,90,96,108,120],float)
    diffusion=np.array([52,55,60,65,70,75,80,85,90,95,100,105,110,120,140,175,220],float)
    grid=np.stack([defaults(tauHours=h,diff=d) for h,d in product(hours,diffusion)])
    z=batch(pool,grid)
    return grid,z,dict(hours=hours,diffusion=diffusion,
         misses=(z[:,:12]>0).sum(1).reshape(len(hours),-1),
         pump=z[:,14].reshape(len(hours),-1),margin=z[:,12].reshape(len(hours),-1))

def evolution(pool,gen,parents,z0):
    fit=score(parents,z0)
    # Anchor the population in diverse cells in addition to the strongest seeds.
    best=np.argsort(fit)[:NP//2]
    selected=np.r_[best,gen.choice(np.setdiff1d(np.arange(len(fit)),best),NP-len(best),replace=False)]
    parms,raw=parents[selected].copy(),z0[selected].copy()
    pop=np.stack([encode(v) for v in parms])
    seen=[];allz=[]
    for step in range(GENERATIONS):
        triples=np.array([gen.choice(np.delete(np.arange(NP),i),3,replace=False) for i in range(NP)])
        a,b,c=triples.T
        f=gen.uniform(.45,.9,size=(NP,1))
        v=pop[a]+f*(pop[b]-pop[c])
        # Reflection rather than trapping invalid points on an edge.
        v=1.-abs((v%2.)-1.)
        select=gen.random(v.shape)<.73
        select[np.arange(NP),gen.integers(DIMS,size=NP)]=True
        trial=np.where(select,v,pop)
        desc=np.stack([decode(r) for r in trial])
        z=batch(pool,desc)
        good=score(desc,z)<score(parms,raw)
        pop[good]=trial[good]
        parms[good]=desc[good]
        raw[good]=z[good]
        seen.append(desc);allz.append(z)
        if (step+1)%4==0:
            print('Differential evolution',step+1,'eligible 12/12',int((raw[:,:12].max(1)==0.).sum()),flush=True)
    return np.concatenate(seen),np.concatenate(allz)

def explore_ops(pool,parents,z0,gen):
    # All operations use the same calibration anchors. The first six
    # challenges each vary one amplitude, followed by a full on/off grid.
    keep=np.argsort(score(parents,z0))[:10]
    refs=np.vstack([defaults(),parents[keep]])
    cases=[];desc=[]
    for op in OPS:
        for i,base in enumerate(refs):
            for level in (.25,.5,.75,1.):
                p=base.copy()
                p[P[op]]=level
                cases.append(p)
                desc.append([op,i,level])
    x=np.stack(cases)
    z=batch(pool,x)
    zr=batch(pool,refs,False)
    rows=[]
    for op in OPS:
        ids=[i for i,item in enumerate(desc) if item[0]==op]
        j=ids[int(np.argmin(score(x[ids],z[ids])))]
        refid=desc[j][1]
        q=batch(pool,[x[j]],False)[0]
        rows.append(dict(name=op,tested=len(ids),screen_passes=int((z[ids,:12].max(1)==0).sum()),
            winning_amplitude=desc[j][2],fitted=compact(x[j],q),removed=compact(refs[refid],zr[refid]),
            at_reference=compact(x[ids[3]],batch(pool,[x[ids[3]]],False)[0])))
    # Exhaust all 2^6 structural choices on two matched, fixed vectors.
    combos=[]
    for base in refs[:2]:
        for bits in product([0.,1.],repeat=len(OPS)):
            p=base.copy()
            for op,value in zip(OPS,bits):p[P[op]]=value
            combos.append(p)
    full=batch(pool,combos,False)
    masks=np.array([[p[P[op]] for op in OPS] for p in combos],int)
    costs=np.sum(np.minimum(full[:,:12],5.)**2,axis=1)+.05*masks.sum(1)
    return dict(operations=rows,penalty_per_operator=.05,
        factorial=[dict(anchor=i//64,mask=''.join(map(str,masks[i])),passed=int(sum(full[i,:12]==0.)),
                  cost=round(float(costs[i]),8),max_deficit=round(float(full[i,:12].max()),8))
                  for i in range(len(combos))])

def nondominated(values):
    # Keep one representative at exact ties. Two axes are minimization costs.
    order=np.lexsort((np.arange(len(values)),values[:,1],values[:,0]))
    result=[];record=np.inf
    for i in order:
        if values[i,1]<record:
            result.append(int(i))
            record=values[i,1]
    return result

def run_search():
    workers=max(1,int(os.environ.get('SLICE_JOBS','4')))
    gen=np.random.default_rng(SEED)
    lhs=np.stack([decode(q) for q in qmc.LatinHypercube(d=DIMS,seed=SEED).random(LATIN)])
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        grid,zg,direction_map=direction(pool)
        print('Two-parameter screen',len(grid),'passing',int((zg[:,:12].max(1)==0.).sum()),flush=True)
        zl=batch(pool,lhs)
        print('Latin hypercube',LATIN,'passing',int((zl[:,:12].max(1)==0.).sum()),flush=True)
        parents=np.vstack([grid,lhs]);z0=np.vstack([zg,zl])
        de,zd=evolution(pool,gen,parents,z0)
        allp=np.vstack([parents,de]);allz=np.vstack([z0,zd])
        gridtop=np.argsort(score(grid,zg))[:18]
        top=np.argsort(score(allp,allz))[:36]
        ids=np.unique(np.r_[gridtop,top])
        zfine=batch(pool,allp[ids],False)
        order=np.argsort(score(allp[ids],zfine))
        best=ids[order[0]]
        fine_grid=np.flatnonzero(ids<len(grid))
        gidx=fine_grid[np.argmin(score(allp[ids[fine_grid]],zfine[fine_grid]))]
        best_grid=ids[gidx]
        print('Selected',best,best_grid,'passes',np.sum(zfine[order[0],:12]==0),np.sum(zfine[gidx,:12]==0),flush=True)
        grammar=explore_ops(pool,allp[ids[order]],zfine[order],gen)
    chosen=allp[best]
    g=allp[best_grid]
    axes=np.stack([allz[:,9],np.delete(allz[:,:12],9,axis=1).max(1)],axis=1)
    front=nondominated(axes)
    out=dict(tier=2,seed=SEED,bounds=BOUNDS,global_dimension=DIMS,latin=LATIN,
        generations=GENERATIONS,population=NP,global_total=len(allp),axis_total=len(grid),
        fine_confirmations=len(ids),fine_passing=int(sum(zfine[:,:12].max(1)==0)),
        screen_counts=[int((z[:,:12].max(1)==0.).sum()) for z in [zg,zl,zd]],
        optimal=compact(chosen,zfine[order[0]]),two_axis=compact(g,zfine[gidx]),
        two_axis_grid=direction_map,
        pareto=dict(points=np.round(axes,6),front_indices=front,front=[compact(allp[i],allz[i]) for i in front]),
        grammar=grammar)
    write('neptune',out)
    write('candidate',matrix(chosen))
    write('two_axis',matrix(g))
    print('Selected vector',as_dict('P',chosen),'two axes',g[P['diff']],g[P['tauHours']],flush=True)
    budget()

if __name__=='__main__':run_search()
