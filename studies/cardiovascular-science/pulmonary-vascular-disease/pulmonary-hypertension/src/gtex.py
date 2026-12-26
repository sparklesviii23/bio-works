"""Paired whole blood vs lung in GTEx V8. Aggregate results only. See notes/locked_gtex.md."""
from common import S, np, pd, stats, save, sm, bh
from gtexdata import ROOT,reduce
from sklearn.model_selection import KFold
from sklearn.linear_model import LinearRegression
from scipy.stats import rankdata
import hashlib
from pathlib import Path
assert hashlib.sha256(Path('notes/locked_gtex.md').read_bytes()).hexdigest()=='2a54a783efd114c435793bc3666ee2ce17842536a23631bee5227e7a4777e31b'
R=['BMPR2','ACVRL1','ENG']
ERY=['HBA1','HBA2','HBB','ALAS2']
WBC=['PTPRC','LST1','CD3D']
OTHER=['XIST','TGFBI','BIRC3','LTBP2','COL6A3','COL18A1','TNC','ID1','ID2','ID3']
def values():
    reduce()
    tpm=np.load(ROOT/'paired_tpm.npy',mmap_mode='r')
    feats=pd.read_csv(ROOT/'features.csv',keep_default_na=False)
    feats['symbol']=feats.symbol.replace({'CYR61':'CCN1','CTGF':'CCN2'})
    c=pd.read_csv(ROOT/'covariates.csv')
    genes=S+R+ERY+WBC+OTHER
    assert len(set(genes))==len(genes)
    good=~feats.symbol.duplicated(keep=False)
    idx=feats[good].reset_index().set_index('symbol')['index']
    ids=idx.loc[genes].to_numpy()
    a=tpm[ids]
    x=np.log2(1+a)
    assert a.shape==(len(genes),2,len(c))
    return tpm,c,genes,idx,a,x

def unit(x):
    return (x-x.mean(axis=-1,keepdims=True))/x.std(axis=-1,ddof=1,keepdims=True)

def score(x):
    return unit(x).mean(axis=-3)

def correlation(x,y):
    return (unit(x)*unit(y)).sum(axis=-1)/(x.shape[-1]-1)

def rankcorr(x,y):
    return correlation(rankdata(x,axis=-1),rankdata(y,axis=-1))

def primary(x):
    n=x.shape[2];rng=np.random.default_rng(600813)
    observed=score(x)
    rho=rankcorr(*observed)
    a,b=unit(rankdata(observed,axis=-1))
    perm=np.array([a@rng.permutation(b)/(n-1) for _ in range(19999)])
    nhit=int((np.abs(perm)>=abs(rho)-1e-12).sum())
    boot=[]
    for _ in range(50):
        draw=rng.integers(n,size=(100,n))
        s=score(x[:,:,draw].transpose(2,0,1,3))
        boot.extend(rankcorr(s[:,0],s[:,1]))
    assert len(boot)==5000
    values=np.asarray(boot)
    finite=np.isfinite(values)
    assert finite.mean()>.995
    lo,hi=np.quantile(values[finite],[.025,.975])
    loo=np.array([rankcorr(*score(np.delete(x,j,axis=2))) for j in range(n)])
    return dict(pairs=n,spearman=rho,bootstrap_low=lo,bootstrap_high=hi,valid_boot=finite.sum(),permutation_extreme=nhit,permutations=19999,p=(nhit+1)/20000,pearson=correlation(*observed),min_omit_one=loo.min(),max_omit_one=loo.max())

def confounders(c,sp):
    for col in ['SMCENTER0','SMCENTER1','DTHHRDY','SEX','AGE']:
        c[col]=c[col].astype('string').fillna('unknown')
    def dummy(cols):
        return pd.get_dummies(c[cols],drop_first=True,dtype=float)
    donor=dummy(['AGE','SEX','DTHHRDY'])
    bloodqc=pd.concat([dummy(['SMCENTER0']),c[['SMRIN0','SMTSISCH0']]],axis=1)
    lungqc=pd.concat([dummy(['SMCENTER1']),c[['SMRIN1','SMTSISCH1']]],axis=1)
    qc=pd.concat([donor,bloodqc,lungqc],axis=1)
    cell=pd.DataFrame({k+str(j):sp[k][j] for k in ['erythroid','leukocyte'] for j in range(2)})
    return {'donor':donor,'donor_blood':pd.concat([donor,bloodqc],axis=1),'technical':qc,'composition':pd.concat([qc,cell],axis=1)}

def residual(yy,z):
    return yy-z@np.linalg.lstsq(z,yy,rcond=None)[0]

def adjusted(sp,conf):
    out=[]
    for k in ['seven','reserve','XIST']:
        for name,c in [('unadjusted',pd.DataFrame(index=np.arange(sp[k].shape[1]))),*conf.items()]:
            keep=c.notna().all(axis=1).to_numpy()
            n=keep.sum()
            z=np.column_stack([np.ones(n),c[keep].to_numpy(dtype=float)])
            rank=np.linalg.matrix_rank(z)
            # Overlapping blood/lung centers can encode the same column. Keep their column span once.
            z=np.linalg.svd(z,full_matrices=False)[0][:,:rank]
            s=sp[k][:,keep]
            a,b=unit(rankdata(s,axis=1))
            p=rankcorr(*s)
            r=correlation(residual(a,z),residual(b,z))
            m=sm.OLS(b,np.column_stack([a,z])).fit(cov_type='HC3',use_t=True)
            out.append(dict(pair=k,adjustment=name,n=n,nuisance_rank=rank,rho=p,partial_rank_correlation=r,slope=m.params[0],low=m.conf_int()[0,0],high=m.conf_int()[0,1],p_hc3=m.pvalues[0]))
    save(out,'gtex_adjusted')

def matched(tpm,idx):
    # Match mean, SD and detection separately in both tissues on transformed scales.
    good=idx.to_numpy()
    summaries=np.zeros((len(tpm),6))
    for ids in np.array_split(good,70):
        a=tpm[ids];x=np.log2(1+a)
        v=np.stack([x.mean(axis=2),x.std(axis=2,ddof=1),(a>0).mean(axis=2)],axis=1)
        summaries[ids]=v.reshape(len(ids),-1)
    nonconstant=(summaries[:,2:4]>1e-6).all(axis=1)
    keep=good[nonconstant[good]]
    own=idx.loc[S].to_numpy()
    rest=keep[~np.isin(keep,own)]
    z=summaries.copy();z[:,:4]=np.log(z[:,:4]+1e-5);z[:,4:]=np.arcsin(np.sqrt(z[:,4:]))
    z=z/z[rest].std(axis=0)
    rng=np.random.default_rng(577286)
    observed=score(np.log2(1+tpm[own]))
    rho=rankcorr(*observed)
    bank=[];desc=[]
    for symbol,i in zip(S,own):
        dist=np.linalg.norm(z[rest]-z[i],axis=1)
        seq=np.argsort(dist,kind='stable')[:100]
        bank.append(rest[seq])
        desc.append(dict(gene=symbol,candidates=len(rest),min_distance=dist[seq[0]],max_distance=dist[seq[-1]],blood_target_detect=summaries[i,4],blood_median_match=np.median(summaries[rest[seq],4]),lung_target_detect=summaries[i,5],lung_median_match=np.median(summaries[rest[seq],5])))
    save(desc,'gtex_matching')
    runs=[]
    while len(runs)<20000:
        draw=np.stack([rng.choice(s,160) for s in bank],axis=1)
        draw=draw[(np.diff(np.sort(draw,axis=1),axis=1)>0).all(axis=1)]
        x=np.log2(1+tpm[draw])
        s=score(x)
        runs.extend(rankcorr(s[:,0],s[:,1]))
    v=np.array(runs[:20000])
    save([dict(draws=len(v),observed=rho,signed_fraction=np.mean(v>=rho),absolute_fraction=np.mean(abs(v)>=abs(rho)),median=np.median(v),q025=np.quantile(v,.025),q975=np.quantile(v,.975))],'gtex_matched')

def cv(x,c):
    # Covariates available without any lung sample. Predict the lung composite.
    keep=c.notna().all(axis=1).to_numpy()
    X=x[:7,0,keep].T;Y=x[:7,1,keep].T;Z=c[keep].to_numpy(dtype=float)
    n=len(Z)
    records=[]
    for rep in range(20):
        splits=KFold(10,shuffle=True,random_state=48072+rep).split(X)
        pred={};truth=np.empty(n)
        for train,test in splits:
            def std(a):
                s=a[train].std(axis=0,ddof=1);assert (s>0).all()
                return (a-a[train].mean(axis=0))/s
            x0=std(X);z=x0.mean(axis=1,keepdims=True)
            y=std(Y).mean(axis=1);truth[test]=y[test]
            for k,u in [('blood_score',z),('blood_genes',x0),('covariates',Z),('covariates_blood_score',np.column_stack([Z,z])),('covariates_blood_genes',np.column_stack([Z,x0]))]:
                mod=LinearRegression().fit(u[train],y[train])
                pred.setdefault(k,np.empty(n))[test]=mod.predict(u[test])
        for k,hat in pred.items():
            records.append(dict(n=n,rep=rep,model=k,r2=1-((truth-hat)**2).sum()/(truth**2).sum(),rmse=np.sqrt(((truth-hat)**2).mean()),rho=rankcorr(truth,hat),rmse_null=np.sqrt((truth**2).mean())))
    d=pd.DataFrame(records)
    save(d,'gtex_folds')
    out=[]
    for k,sub in d.groupby('model'):
        out.append(dict(n=n,model=k,repetitions=len(sub),median_r2=sub.r2.median(),min_r2=sub.r2.min(),max_r2=sub.r2.max(),median_rmse=sub.rmse.median(),median_rho=sub.rho.median(),null_rmse=sub.rmse_null.median()))
    save(out,'gtex_prediction')

def main():
    tpm,c,genes,idx,a,x=values()
    save(pd.read_csv(ROOT/'shape.csv'),'gtex_qc')
    obs=primary(x[:7])
    save([obs],'gtex_primary');print(obs,flush=True)
    stats0=[dict(gene=g,blood_detect=np.mean(u[0]>0),lung_detect=np.mean(u[1]>0),blood_median=np.median(u[0]),lung_median=np.median(u[1]),blood_mean=u[0].mean(),lung_mean=u[1].mean(),rho=rankcorr(*v),p_asymptotic=stats.spearmanr(*v).pvalue) for g,u,v in zip(genes,a,x)]
    gs=pd.DataFrame(stats0);gs['BH_all_listed']=bh(gs.p_asymptotic);save(gs,'gtex_genes')
    sets={'seven':S,'reserve':R,'erythroid':ERY,'leukocyte':WBC,'XIST':['XIST']}
    sets.update({'omit_'+q:[g for g in S if g!=q] for q in S})
    sp={k:score(x[[genes.index(g) for g in panel]]) for k,panel in sets.items()}
    save([dict(panel=k,rho=rankcorr(*v),pearson=correlation(*v)) for k,v in sp.items()],'gtex_scores')
    con=confounders(c,sp)
    adjusted(sp,con)
    cv(x,con['donor_blood'])
    matched(tpm,idx)
if __name__=='__main__':main()
