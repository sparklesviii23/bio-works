"""[IN-SILICO SIMULATION] Topology-constrained partial-cue tests with no test-time teaching."""
import json
import numpy as np
import pandas as pd
from scipy.stats import rankdata
from observations import DATA,write,OUT

def graph(which):
    if which=='human':
        w=np.loadtxt(DATA/'strucMatrix_ctx.csv',delimiter=',')
        labels=(DATA/'strucLabels_ctx.csv').read_text().strip().split(',')
    elif which=='mouse':
        x=pd.read_csv(DATA/'allen.csv')
        labels=list(x.columns[3:-1])
        w=x.groupby('source')[labels].mean().loc[labels].to_numpy()
    elif which=='fly':
        d=pd.read_csv(DATA/'fly.csv',index_col=0).drop(columns='evidence')
        labels=list(d.columns)
        w=d.loc[labels].to_numpy()
    else:raise KeyError(which)
    np.fill_diagonal(w,0)
    assert np.min(w)>=0 and w.shape==(len(labels),len(labels)) and w.sum(1).min()>0
    return labels,w/w.sum(axis=1,keepdims=True)
def auc(y,x):
    y=np.asarray(y,dtype=bool);x=np.asarray(x)
    n,m=y.sum(),(~y).sum()
    return (rankdata(x)[y].sum()-n*(n+1)/2)/(n*m) if n*m else np.nan
def store_weights(rng,w,n):
    # Abstract units are assigned to atlas parcels. A small uniform wiring floor preserves local links.
    k=len(w)
    lab=rng.permutation(np.arange(n)%k)
    wt=(w+w.T)[lab[:,None],lab[None,:]]*k/2+.18+2*(lab[:,None]==lab[None,:])
    a,b=np.triu_indices(n,1)
    r=rng.exponential(size=len(a))/wt[a,b]
    use=np.argsort(r)[:int(.44*len(a))]
    mask=np.zeros((n,n));mask[a[use],b[use]]=1
    return mask+mask.T
def recover(seed,which,loss,lesion='random',n=112,p=8):
    rng=np.random.default_rng(seed)
    w=GRAPH[which]
    mem=rng.choice([-1.,1.],size=(p,n))
    ideal=mem.T@mem
    mask=store_weights(rng,w,n)
    a,b=np.where(np.triu(mask,1))
    roll=rng.random(len(a))
    if lesion=='targeted':roll=roll-np.abs(ideal[a,b])
    elif lesion=='clustered':
        risk=rng.uniform(size=n)
        roll=.12*roll+np.minimum(risk[a],risk[b])
    hit=np.argsort(roll)[:round(loss*len(a))]
    lost=np.zeros((n,n));lost[a[hit],b[hit]]=1;lost+=lost.T
    avail=(mask-lost)*ideal
    # Alternative reservoir 1: a random 55% of missing effective contacts retain a silent template.
    keep=rng.random(len(hit))<.55
    wake=avail.copy()
    for i,j in [(a,b),(b,a)]:wake[i[hit[keep]],j[hit[keep]]]=ideal[i[hit[keep]],j[hit[keep]]]
    # Alternative 2: separate area with different connections, same stored patterns and same deletion probability.
    copy_mask=store_weights(rng,w,n)
    sub=np.triu(rng.random((n,n))>loss,1)
    replica=copy_mask*(sub+sub.T)*ideal
    # Alternative 3: one nonspecific scalar bias per neuron, no cue-dependent labels.
    tag=mem.mean(axis=0)*np.sqrt(p)
    # Alternative 4: two-step correlations scaled by expected number of common partners.
    strength=max(1.,n*(.44*(1-loss))**2)
    extra=(avail@avail)/strength*lost*.45
    rand=avail.copy()
    values=rng.permutation(ideal[a[hit],b[hit]])
    rand[a[hit],b[hit]]=values;rand[b[hit],a[hit]]=values
    order=rng.random(mem.shape).argsort(1).argsort(1)
    cue=order<n//2
    hidden=~cue
    stim=np.where(cue,mem,0.)
    def run(matrix,signal=stim,offset=0):
        s=signal
        for _ in range(4):
            s=np.where(signal!=0,signal,np.sign(s@matrix+offset))
        return s
    def score(y):return (.5+.5*mem*y)[hidden].reshape(p,-1).mean(1)
    damaged=run(avail)
    baseline=score(run(mask*ideal))
    before=score(damaged)
    # Proxy uses two partially nested cues, with no knowledge of the hidden correct answers.
    mild=np.where(order<n*.375,mem,0.)
    repeated=run(avail,mild)
    stability=(damaged*repeated)[hidden].reshape(p,-1).mean(1)
    first_field=stim@avail
    response=np.linalg.norm(first_field,axis=1)/np.sqrt(n*max(1,n*p*.44*.5))
    sham=rng.permutation(stability)
    methods={'damage':before,'silent':score(run(wake)),'copies':score(run(avail+replica)),
             'tags':score(run(avail,offset=3.0*tag)),'core':score(run(avail+extra)),
             'shuffled':score(run(rand)),'tag_sham':score(run(avail,offset=3.*rng.permutation(tag))),
             'copy_sham':score(run(avail+replica[::-1,::-1]))}
    rows=[]
    for name,y in methods.items():
        eligible=(baseline>=.9)&(before<.9)
        rows.append(dict(species=which,seed=seed,loss=loss,lesion=lesion,method=name,baseline=baseline.mean(),accuracy=y.mean(),
              eligible=eligible.sum(),restored=(eligible&(y>=.9)).sum(),harm=((before>=.9)&(y<.9)).sum(),n=p))
    markers=[dict(species=which,seed=seed,loss=loss,lesion=lesion,pattern=i,stable=stability[i],response=response[i],sham=sham[i],
           ok=methods['core'][i]>=.9,eligible=baseline[i]>=.9 and before[i]<.9,prior=before[i]) for i in range(p)]
    return rows,markers
GRAPH={k:graph(k)[1] for k in ['human','mouse','fly']}
def build():
    source=json.loads((DATA/'items.json').read_text())
    v=pd.read_csv(DATA/'restoration.csv')
    prior=[]
    for loss in [50,75]:
        r=source[str(loss)]['infer']
        d=v[v.loss_pct==loss].groupby('condition').accuracy.mean()
        prior.append(dict(loss_pct=loss,n=r['eligible'],rescued=r['rescued'],fraction=r['rescued']/r['eligible'],
            damaged=d.damage,blind=d.same_blind,estimated=d.random_infer))
    write('earlier_memory',prior)
    rows=[];marker=[];network=[]
    for which,w in GRAPH.items():
        network.append(dict(species=which,n=len(w),links=(w>0).sum(),effective_degree=(1/(w*w).sum(1)).mean(),
            step2_return=np.trace(w@w)/len(w),step3_return=np.trace(w@w@w)/len(w)))
        for lesion in ['random','targeted','clustered']:
            for L in ([.25,.4,.5,.6,.7,.75,.85,.95] if lesion=='random' else [.5,.75]):
                for i in range(48):
                    obs,readouts=recover(19300+i,which,L,lesion)
                    rows.extend(obs);marker.extend(readouts)
    write('graph_measures',network)
    x=write('memory_seeds',rows)
    y=x.groupby(['species','lesion','method','loss'],as_index=False).agg(accuracy=('accuracy','mean'),sd=('accuracy','std'),
        eligible=('eligible','sum'),restored=('restored','sum'),harm=('harm','sum'),n=('n','sum'),baseline=('baseline','mean'))
    y['fraction']=y.restored/y.eligible.replace(0,np.nan)
    write('memory',y)
    d=pd.DataFrame(marker)
    d['split']=np.where((d.species=='human')&(d.seed<19324),'discovery','test')
    test=d[(d.split=='test')&d.eligible]
    checks=[]
    for (sp,lesion),t in test.groupby(['species','lesion']):
        for loss in ['pooled',.5,.75]:
            u=t if loss=='pooled' else t[t.loss==loss]
            for k in ['stable','response','sham','loss']:
                z=-u.loss if k=='loss' else u[k]
                checks.append(dict(species=sp,lesion=lesion,loss=loss,marker=k,n=len(u),positive=u.ok.sum(),
                                   auc=auc(u.ok,z)))
    write('marker_tests',checks)
    # Genuine holdout clustered by independent network seed. Threshold learned only from random human discovery networks.
    train=d[(d.split=='discovery')&d.eligible&(d.lesion=='random')]
    rng=np.random.default_rng(864)
    scores=[]
    def balanced(y,z):return .5*(z[y].mean()+(~z[~y]).mean()) if y.sum() and (~y).sum() else np.nan
    cut=max(np.arange(-1,1.01,.025),key=lambda c:balanced(train.ok,train.stable>=c))
    for (sp,lesion),s in test.groupby(['species','lesion']):
        y=s.ok.to_numpy();z=s.stable.to_numpy()
        units=s.seed.unique()
        groups=[np.where(s.seed.to_numpy()==i)[0] for i in units]
        a=[]
        for _ in range(300):
            ix=np.concatenate([groups[j] for j in rng.integers(len(groups),size=len(groups))])
            a.append(auc(y[ix],z[ix]))
        scores.append(dict(species=sp,lesion=lesion,n=len(s),n_seeds=len(units),cut=cut,auc=auc(y,z),
                     lo=np.nanpercentile(a,2.5),hi=np.nanpercentile(a,97.5),balanced=balanced(y,z>=cut),sham_auc=auc(y,s.sham)))
    write('marker_validation',scores)
if __name__=='__main__':build()
