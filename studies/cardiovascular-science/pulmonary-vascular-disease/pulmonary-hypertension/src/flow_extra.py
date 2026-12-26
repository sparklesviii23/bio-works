"""Post hoc checks on the response to shear. All use the observed release labels."""
from flow import arterial,signs,geo,meta,G,S,save,np,pd,stats,summaries,multipletests
from itertools import combinations,product

def effects(d):
    # Simultaneous sign changes preserve dependence of genes within a source.
    mat=d.to_numpy()
    den=np.sqrt((mat**2).sum(axis=0))
    observed=np.abs(mat.sum(axis=0))/den
    count=np.zeros(len(observed),int)
    for start in range(0,2**len(d),8192):
        peak=(np.abs(signs(len(d))[start:start+8192]@mat)/den).max(axis=1)
        count+=np.sum(peak[:,None]>=observed[None,:]-1.e-10,axis=0)
    return count/2**len(d)

def summarize(x,name):
    n=len(x)
    vec=x.to_numpy()
    s=vec.mean()
    lo,hi=np.quantile((vec.sum()-vec)/(n-1),[0,1])
    p=(np.abs(signs(n)@vec)>=abs(vec.sum())-1.e-10).mean()
    return dict(measure=name,mean=s,low_drop=lo,high_drop=hi,n=n,median=x.median(),p=p)

def disease_test(ph,d,strata):
    # Fixed case counts in each stratum. Equal within-stratum contrast after residualization.
    ctl=(ph.disease=='Control Failed Donor').astype(float)
    pats=[]
    for tag in ph.groupby(strata):
        sel=tag[1].index
        k=int(ctl.loc[sel].sum())
        assert 0<k<len(sel)
        pats.append(list(combinations(sel,k)))
    Z=pd.get_dummies(ph[strata].agg('_'.join,axis=1),dtype=float)
    R=np.eye(len(d))-Z@np.linalg.pinv(Z.to_numpy())
    X=pd.DataFrame(np.ones((np.prod([len(v) for v in pats]),len(d))),columns=d.index)
    for i,arr in enumerate(product(*pats)):
        X.loc[i,[a for x in arr for a in x]]=0.
    test=X.to_numpy()@R.to_numpy()
    true=(1.-ctl.to_numpy())@R.to_numpy()
    num=test@d.to_numpy();den=(test**2).sum(axis=1)
    estimates=num/den[:,None]
    obs=true@d.to_numpy()/np.sum(true**2)
    assert np.any(np.max(abs(test-true[None,:]),axis=1)<1.e-12)
    return [dict(strata='_'.join(strata),labels=len(test),measure=m,coefficient=obs[i],p=np.mean(abs(estimates[:,i])>=abs(obs[i])-1.e-12)) for i,m in enumerate(d.columns)]

if __name__=='__main__':
    data,ph,_,_=arterial()
    s=data['shear'];ph=ph.loc[s.index].copy()
    details=meta(geo(303084));details['source']=details.title.str.split().str[1]
    ph['sex']=details.drop_duplicates('source').set_index('source').Sex
    output=[]
    for scale in ['z','log']:
        x=s[[scale+'.'+g for g in S]].copy();x.columns=S
        p=effects(x)
        for i,k in enumerate(S):
            output.append(dict(scale=scale,kind='component',max_p=p[i],**summarize(x[k],k)))
            output.append(dict(scale=scale,kind='omit',**summarize(x.drop(columns=k).mean(axis=1),k)))
        for title,sub in [('all',S),('omit_both_CCN',S[:-2]),('CCN',S[-2:])]:
            output.append(dict(scale=scale,kind='panel',**summarize(x[sub].mean(axis=1),title)))
    save(output,'flow_components')
    g=s[[k for k in s if k.split('.')[1] in ('seven','CCN','shear_reference','LOXL2','COL1A1')]]
    assoc=[]
    for f in [['round'],['round','sex']]:
        assoc+=disease_test(ph,g,f)
    save(assoc,'flow_interaction')
