"""Positive and negative controls for count prediction on the observed reduced library sizes."""
from count_shape import np,pd,build_groups,save,fit,matrix,K,EDGE
from functools import lru_cache

@lru_cache(maxsize=None)
def design(depth):
    size=int(np.ceil(2*depth*EDGE[14]+70))
    y=np.arange(min(size,depth+1))
    return matrix(y,np.full_like(y,depth))

def run(groups,truth,rng,runs=20):
    truth=np.bincount(truth,minlength=K)/len(truth)
    levels=[500*2**np.floor(np.log2(n/500.)).astype(int) for _,n in groups]
    matrices=[];sim=[];population=[]
    for depth in sorted(set(np.concatenate(levels))):
        A=design(int(depth))
        p=A@truth
        keep=p>1.e-16
        p=p[keep]
        assert abs(p.sum()-1)<5.e-13
        p=p/p.sum()
        matrices.append(A[keep])
        m=np.array([np.sum(k==depth) for k in levels])
        population.append(p[None,:]*m[:,None])
        sim.append(np.stack([rng.multinomial(int(v),p,size=runs) for v in m],axis=1))
    A=np.vstack(matrices)
    pop=np.hstack(population)
    pop=pop/pop.sum(axis=1,keepdims=True)
    F=np.concatenate(sim,axis=2).astype(float)
    F/=F.sum(axis=2,keepdims=True)
    # Under a common distribution the population gain is a conditional KL projection.
    single,free,gap,_=fit(A,pop.mean(axis=0))
    oracle=pop.mean(axis=0)@np.log((A@truth)/(A@single[2]))
    values=[]
    for b in range(runs):
        data=F[b]
        held=[];expected=[]
        for i in range(len(groups)):
            uni,wide,err,_=fit(A,np.delete(data,i,0).mean(axis=0))
            diff=np.log((A@wide[2])/(A@uni[2]))
            held.append(data[i]@diff)
            expected.append(pop[i]@diff)
        values.append(dict(run=b+1,oracle=oracle,gap=gap,folds=len(groups),observed=np.mean(held),expected=np.mean(expected),positive=np.sum(np.array(held)>0)))
    return values

if __name__=='__main__':
    rows=[];rng=np.random.default_rng(2026121506)
    for indices in [(9,), (8,12), (5,13)]:
        for (study,cell),group in build_groups().items():
            ratio=2**((indices[-1]-indices[0])/2.)
            out=run(group,indices,rng)
            rows.extend([dict(study=study,cell=cell,ratio=ratio,**d) for d in out])
            print(study,cell,ratio,out[0]['oracle'],np.mean([d['observed'] for d in out]),flush=True)
    p=pd.DataFrame(rows)
    save(p,'count_controls')
    results=[]
    for (ratio,runid),q in p.groupby(['ratio','run']):
        result=dict(ratio=ratio,run=runid,positive=q.positive.sum())
        for col in ['observed','expected','oracle']:result[col]=np.average(q[col],weights=q.folds)
        results.append(result)
    save(results,'count_control_summary')
    print(pd.DataFrame(results).groupby('ratio')['observed'].describe().round(6),flush=True)
