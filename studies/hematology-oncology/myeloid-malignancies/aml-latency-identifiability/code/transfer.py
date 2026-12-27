"""Score fixed CH-only fits. No optimization of model parameters or event rates."""
from fit import *
from scipy.stats import wasserstein_distance

def check_freeze():
    for line in (D/'freeze.sha256').read_text().splitlines():
        sha,name=line.split('  ')
        assert hashlib.sha256((ROOT/name).read_bytes()).hexdigest()==sha,name

def count_probs(m,k):
    p0=(k/(k+m))**k
    p1=p0*k*m/(k+m)
    return p0,p1,1-p0-p1

def poisson_interval(p):
    pmf=[1.]
    for v in p:pmf=np.convolve(pmf,[1-v,v])
    return np.searchsorted(np.cumsum(pmf),[.025,.975])

def center(y):return np.log(y)-np.log(y).mean()
def rms(x):return np.mean(x*x)**.5
def tab(n):return pd.read_csv(D/(n+'.csv'))

def run():
    check_freeze()
    tr=Train()
    fs=json.loads((D/'frozen.json').read_text())
    pop=tab('seer_all')
    pop=pop[(pop.lo>=20)&(pop.lo<85)]
    life=tab('life')
    y=pop.both.to_numpy()
    a=np.arange(20,85)
    mid=a+.5
    lx=life.lx.to_numpy()[a]
    age=pd.read_csv(ROOT/'data/diagnosis_ages.csv')
    T=np.repeat(age.age,age.n)
    lbc=pd.read_csv(W/'trajectories.csv').query("study=='LBC'").copy()
    lbc['case']=False
    fields=['study','case','group','start','end','growth']
    v=pd.concat([lbc[fields],pd.read_csv(W/'valslopes.csv')[fields]],ignore_index=True)
    hist=tab('diagnosis_histogram')
    def counts(study,key,subset='all'):
        h=hist[(hist.study==study)&(hist.set==subset)&(hist.gene==key)]
        return h.set_index('age').n.reindex(a,fill_value=0).values
    adj=[]
    for s in ['beat','tcga']:
        for lo,hi in [(0,20),(20,40),(40,60),(60,75),(75,85),(85,130)]:
            p=hist[(hist.study==s)&(hist.set=='all')&(hist.age>=lo)&(hist.age<hi)]
            tot=p[p.gene=='all'].n.sum()
            f=p[p.gene=='recurrent'].n.sum()
            adj.append(dict(study=s,lo=lo,end=hi,n=tot,fusion=f,fraction=f/tot if tot else np.nan))
    save('fusion_mix',adj)
    scores=[];profiles=[];growth=[];cases=[];trees=[];ch=[];loo=[];diagnosis=[];threshold=[];rates=[];res=[]
    for row in fs:
        name=row['model']
        p,base,extra=unpack(row)
        params=(p,base,extra)
        def B(t,**kw):return burden(t,*params,**kw)
        def total(t,**kw):return B(t,**kw).sum(axis=1)
        alpha=np.exp(p[9])
        gt=growth_mean(tr.g,*params)
        prior=tr.g.copy()
        prior['case']=False
        vv=pd.concat([prior[fields],v[fields]],ignore_index=True)
        vv['pred']=growth_mean(vv,*params)
        for (study,case,g),d in vv.groupby(['study','case','group']):
            growth.append(dict(model=name,study=study,case=case,group=g,n=len(d),observed=d.growth.mean(),
                               predicted=d.pred.mean(),rmse=rms(d.pred-d.growth),bias=(d.pred-d.growth).mean()))
        for (study,case),d in vv.groupby(['study','case']):
            res.append(dict(model=name,study=study,case=case,n=len(d),rmse=rms(d.pred-d.growth),
                       bias=(d.pred-d.growth).mean(),median_observed=d.growth.median(),median_pred=d.pred.median()))
        tp=tree_mean(tr.ta,*params)
        for i,k in enumerate(tr.tr.itertuples()):
            trees.append(dict(model=name,age=k.age,obs=k.shared,predicted=tp[i],log_error=np.log(tp[i])-tr.ty[i]))
        p0,p1,p2=count_probs(total(tr.ma),alpha)
        for decade,z in tr.ms.groupby(tr.ms.age//10):
            i=z.index
            ch.append(dict(model=name,age=decade*10,n=z.n.sum(),multi=z.multi.sum(),
                      pred_multi=(p2[i]*z.n).sum(),single=z.single.sum(),pred_single=(p1[i]*z.n).sum()))
        curve=total(mid)
        binned=curve.reshape(-1,5).mean(1)
        e=center(binned)-center(y)
        origin=total(T,upto=20)/total(T)
        lag=total(T,upto=(np.asarray(T)[:,None]-50))/total(T)
        pred_lo,pred_hi=poisson_interval(origin)
        lo50,hi50=poisson_interval(lag)
        for j,k in enumerate(pop.itertuples()):
            profiles.append(dict(model=name,age=k.mid,observed=k.both,relative_obs=k.both/y[0],
                   relative_pred=binned[j]/binned[0],mean_count=binned[j],log_shape_error=e[j]))
        # Sensitivity of the incidence shape to the unknown mapping from burden to AML.
        for power in [1,2,3]:
            g=(curve**power).reshape(-1,5).mean(1)
            rates.append(dict(model=name,power=power,log_shape_rmse=rms(center(g)-center(y)),
                       ratio70to50=g[10]/g[6],observed=y[10]/y[6]))
        for s in ['beat','tcga']:
            for key in ['all','without_recurrent','DNMT3A','Splice','TET2']:
                for subset in (['all','diagnostic'] if s=='beat' else ['all']):
                    events=counts(s,key,subset)
                    if events.sum()==0:continue
                    weights=lx*(curve if key in ['all','without_recurrent'] else B(mid)[:,classes.index(key)])
                    weights=weights/weights.sum()
                    med=a[np.searchsorted(np.cumsum(weights),.5)]
                    diagnosis.append(dict(model=name,study=s,gene=key,set=subset,n=events.sum(),
                        median_pred=med,median_obs=np.median(np.repeat(a,events)),w1=wasserstein_distance(a,a,events,weights),
                        ks=np.abs(np.cumsum(weights-events/events.sum())).max()))
                    if subset=='all' and key=='all':
                        for j,t in enumerate(a):
                            cases.append(dict(model=name,study=s,age=t,observed=events[j]/events.sum(),predicted=weights[j]))
            # Illustrative reweighting only. No population identifiability of the mixture.
            w=np.array([next(i['fraction'] for i in adj if i['study']==s and i['lo']<=t<i['end']) for t in pop.mid])
            target=y*(1-w)
            if np.all(target>0):loo.append(dict(model=name,reference=s,rmse=rms(center(binned)-center(target))))
        for lod in [.005,.01,.02]:
            m=total(np.array([57.5,62.5,67.5,72.5]),lod=lod)
            threshold.append(dict(model=name,lod=lod,ratio=m[2]/m[1],before=m[1]/m[0],after=m[3]/m[2],
                                  older=m[2],younger=m[1]))
        s=dict(model=name,train_ll=row['train_loglik'],train_aic=row['aic'],train_bic=row['bic'],
               growth_rmse=rms(gt-tr.y),tree_log_rmse=rms(np.log(tp)-tr.ty),
               tree_old_log_bias=np.mean((np.log(tp)-tr.ty)[tr.ta>=70]),
               msk_multi=float(np.dot(p2,tr.ms.n)),seer_log_shape_rmse=rms(e),origin=origin.sum(),
               origin_lo=pred_lo,origin_hi=pred_hi,lag50=lag.sum(),lag_lo=lo50,lag_hi=hi50)
        # Fourth block in 12-dimensional orthonormal log contrast space.
        # This is a fixed predictive density, not a re-fit to validation data.
        for tau in [.10,.20,.40]:
            ll=-.5*np.sum(e**2)/tau**2-(len(y)-1)*np.log(tau*np.sqrt(2*np.pi))
            s['shape_ll_'+str(tau)]=ll
            if tau==.20:
                s['combined_score']=row['train_loglik']+ll
                s['four_AIC_form']=2*row['k']-2*s['combined_score']
                s['four_BIC_form']=row['k']*np.log(row['n']+len(y)-1)-2*s['combined_score']
        scores.append(s)
    for k,data in [('scorecard',scores),('seer_transfer',profiles),('tree_transfer',trees),
                  ('msk_transfer',ch),('diagnosis_transfer',diagnosis),('diagnosis_density',cases),
                  ('growth_transfer',growth),('growth_error',res),('sensitivity_lod',threshold),
                  ('incidence_mapping',rates),('fusion_sensitivity',loo)]:save(k,data)

if __name__=='__main__':run()
