"""[INFERRED PHYSICAL BOUND] Offline adult-brain falsification tests for the six-layer model."""
from pathlib import Path
import numpy as np
import pandas as pd
from scipy import stats

HERE = Path(__file__).resolve().parent
DATA = HERE / 'data'
OUT = HERE / 'results'
OBS = '[OBSERVED HUMAN SINGLE-CELL/TISSUE]'
BOUND = '[INFERRED PHYSICAL BOUND]'
SIM = '[IN-SILICO SIMULATION]'
SEED = 365201
STD = '10Xv3.1'
MULTI = '10xMulti'
CORE = ['MTG', 'MEC', 'DFC']
KIN = ['MAPT', 'FYN', 'TYK2', 'MARK1', 'MARK2', 'MARK3', 'MARK4']
LIPID = ['ANO6', 'ATP8A1', 'ATP8A2', 'XKR8', 'CASP3']
IMMUNE = ['C1QA', 'C1QB', 'C1QC', 'C3', 'TREM2', 'MERTK']
PANEL = KIN + LIPID + IMMUNE + ['PVALB', 'SST', 'GRIN2B', 'ANO3', 'ITPR1']


def read(name):
    p = DATA / (name + '.csv')
    df = pd.read_csv(p if p.exists() else str(p)+'.gz')
    return df.drop(columns='evidence')


def save(name, table, tag=BOUND, family=None):
    v = pd.DataFrame(table).copy()
    if family:
        v['q'] = v.groupby(family).p.transform(lambda x: stats.false_discovery_control(x))
    v['evidence'] = tag
    v.to_csv(OUT / (name + '.csv'), index=False, float_format='%.10g')
    return v


def linear(data, y, x, cov=(), multiplier=1., log=True):
    """OLS with HC3 covariance. Exponentiate only log2 outcomes."""
    v = data[[y,x,*cov]].dropna()
    X = v[[x,*cov]].to_numpy(dtype=float)
    X = np.column_stack([np.ones(len(X)), X-X.mean(0)])
    assert np.linalg.matrix_rank(X) == X.shape[1], (x, y, cov)
    target = v[y].to_numpy(dtype=float)
    inverse = np.linalg.inv(X.T @ X)
    beta = inverse @ X.T @ target
    leverage = ((X @ inverse)*X).sum(1)
    assert leverage.max() < 1-1e-8
    resid = target - X @ beta
    influence = (inverse @ X.T) * (resid / (1-leverage))
    estimate = beta[1]*multiplier
    se = np.linalg.norm(influence[1]) * multiplier
    df = len(v)-X.shape[1]
    h = stats.t.ppf(.975,df)*se
    result = np.array([estimate, estimate-h, estimate+h])
    if log:
        result = np.exp2(result)
    return dict(n=len(v),estimate=result[0],low=result[1],high=result[2],
                p=2*stats.t.sf(abs(estimate/se),df),largest_leverage=leverage.max())


def paired(v, ratio=True):
    x = np.asarray(v.dropna())
    n = len(x)
    mean = x.mean()
    se = stats.sem(x)
    margin = stats.t.ppf(.975, n-1)*se
    result = np.array([mean, mean-margin, mean+margin])
    if ratio:
        result = np.exp2(result)
    return dict(n=n,estimate=result[0],low=result[1],high=result[2],
                p=2*stats.t.sf(abs(mean/se),n-1),positive=int((x>0).sum()))


def gtex():
    v = read('gtex_genes')
    z = v.pivot(index=['datasetId','tissueSiteDetailId'], columns='geneSymbol', values='median')
    assert set(PANEL)==set(z) and z.shape==(26,23)
    portal = []
    for ds,t in z.groupby(level=0):
        k=t.droplevel(0)
        for g in PANEL:
            a = k.loc['Brain_Hippocampus',g]
            b = k.loc['Brain_Cerebellum',g]
            portal.append(dict(dataset=ds,gene=g,hip_tpm=a,cb_tpm=b,hip_over_cb=a/b))
    save('portal',portal)
    d = read('gtex_donors')
    assert d.shape[0]==2824 and d.donor.nunique()==396
    depth = d.J14+d.J24+d.J34
    d['depth']=depth
    d['logdepth']=np.log2(depth.clip(lower=1))
    for label,field in [('0N','J14'),('1N','J24'),('2N','J34')]:
        d[label]=(100*d[field]/depth).where(depth>=20)
    d['exon3_given_insert']=(100*d.J34/(d.J24+d.J34)).where(depth>=20)
    d['4R']=(100*d.J9_10/(d.J9_10+d.J9_11)).where(d.J9_10+d.J9_11>=20)
    f=['0N','1N','2N','exon3_given_insert','4R']
    genes = PANEL+['AIF1','RBFOX3','GFAP']
    d[genes] = np.log2(d[genes].clip(lower=1).div(d.area,axis=0)*1e6)
    d['C1q'] = d[IMMUNE[:3]].mean(axis=1)
    d['ANO6_vs_ATP8A1'] = d.ANO6-d.ATP8A1
    d['MARK'] = d[KIN[3:]].mean(axis=1)
    contrasts=[]
    for g in f+PANEL+['C1q','MARK','ANO6_vs_ATP8A1']:
        w = d.pivot(index='donor',columns='region',values=g)
        for ref in ['Cerebellum','Frontal Cortex (BA9)','Caudate (basal ganglia)']:
            r=w[['Hippocampus',ref]].dropna()
            contrasts.append(dict(feature=g,reference=ref,unit='percentage_points' if g in f else 'fold',
                            hip_mean=r.Hippocampus.mean(),ref_mean=r[ref].mean(),
                            **paired(r.Hippocampus-r[ref], g not in f)))
    save('gtex_paired',contrasts,family=['unit','reference'])
    rows=[]
    for reg in ['Hippocampus','Cerebellum']:
        a=d[d.region==reg]
        for name,cs in [('depth',['rin','logdepth']),('markers',['rin','logdepth','AIF1','RBFOX3','GFAP'])]:
            for marker in ['1N','2N','exon3_given_insert']:
                for g in ['C1q','C3','TREM2','FYN','TYK2','MARK','ANO6','ATP8A1','ANO6_vs_ATP8A1','ANO3','ITPR1']:
                    rows.append(dict(region=reg,marker=marker,model=name,gene=g,**linear(a,g,marker,cs)))
    save('gtex_link',rows,family=['region','model','marker'])


def mayo():
    v=read('mayo_autopsy')
    assert len(v)==248
    t=v.groupby(['braak','thal'],as_index=False).agg(n=('erc_tau','size'),ent_median=('erc_tau','median'))
    surface=read('mayo_gam').pivot(index=['braak','thal'],columns='region',values='estimates').reset_index()
    surface['entorhinal_minus_calcarine']=surface.ERC-surface.Calcarine
    surface['hippocampus_minus_calcarine']=surface['Anterior HP']-surface.Calcarine
    save('mayo_regions',surface.merge(t,how='left',on=['braak','thal']).fillna({'n':0}))
    rows=[]
    for name,d in [('all',v),('Braak_III_IV',v[v.braak.isin([3,4])]),('Braak_V_VI',v[v.braak>=5])]:
        a=d.copy()
        a['positive']=(a.thal>=3).astype(int)
        indicators=pd.get_dummies(a.braak,prefix='stage',drop_first=True)
        a=a.join(indicators)
        rows.append(dict(sample=name,thal_ge3=a.positive.sum(),thal_lower=(1-a.positive).sum(),
                    **linear(a,'erc_tau','positive',list(indicators),log=False)))
    save('mayo_stage',rows)


def get_network_inputs():
    v=read('dlbs')
    sc,fc=read('struc'),read('func')
    labels=list(sc.node)
    assert labels==list(sc.columns[:-1])==list(fc.node)==list(fc.columns[:-1])
    keys=[x[2:].lower() for x in labels[:34]]
    assert [x[2:].lower() for x in labels[34:]]==keys
    idx=[j for j,k in enumerate(keys) if all(t+'_'+k in v.columns for t in ['a2','t2','t3'])]
    def collapse(d):
        w=d[labels].to_numpy()
        w=(w[:34,:34]+w[34:,34:]+w[:34,34:]+w[34:,:34])/4
        w=np.maximum(w[np.ix_(idx,idx)],0)
        np.fill_diagonal(w,0)
        return w
    roi=[keys[i] for i in idx]
    cols=[[t+'_'+k for k in roi] for t in ['a2','t2','t3']]
    a=v.dropna(subset=['tau_years',*sum(cols,[])])
    amy,tau,future=[a[c].to_numpy() for c in cols]
    times=a.tau_years.to_numpy()[:,None]
    assert np.all(times>0)
    return amy,tau,(future-tau)/times,{'structural':collapse(sc),'functional':collapse(fc)},roi


def network():
    amy,tau,y,graphs,roi=get_network_inputs()
    n,p=y.shape
    # Hold out all parcels of one person. Compute training sums without their rows.
    const=np.ones_like(y)
    local=[const,amy,tau,amy*tau]
    baseline=local+[const*amy.mean(1,keepdims=True),const*tau.mean(1,keepdims=True)]
    def predict(features,fixed=False):
        X=np.stack(features,axis=-1)
        gram=X.swapaxes(1,2)@X
        cross=X.swapaxes(1,2)@y[...,None]
        lhs,rhs=gram.sum(0)-gram,cross.sum(0)-cross
        if fixed:
            # Remove parcel means using only the other donors. Re-add the
            # training set outcome mean for the held-out prediction.
            mx=(X.sum(0)-X)/(n-1)
            my=(y.sum(0)-y)/(n-1)
            lhs-=(n-1)*(mx.swapaxes(1,2)@mx)
            rhs-=(n-1)*(mx.swapaxes(1,2)@my[...,None])
            X=X-mx
        b=np.linalg.solve(lhs,rhs)
        return (X@b)[...,0]+(my if fixed else 0)
    def score(pred):
        return np.sqrt(np.mean((pred-y)**2))
    controls=[]
    rows=[]
    for spec,inputs,fixed in [('local',local,False), ('local_global',baseline,False), ('parcel_effects',baseline[1:],True)]:
        base=predict(inputs,fixed)
        def with_spread(w):
            exposure=tau@(w/w.sum(axis=1,keepdims=True)).T
            return predict(inputs+[exposure],fixed)
        for name, pred in [('no_network',base)]+[(tag,with_spread(g)) for tag,g in graphs.items()]:
            rng=np.random.default_rng(SEED)
            pval=np.nan
            if name in graphs:
                w=graphs[name]
                null=[]
                for _ in range(499):
                    perm=rng.permutation(p)
                    null.append(score(with_spread(w[np.ix_(perm,perm)])))
                pval=(1+np.sum(np.array(null)<=score(pred)))/500
                controls.extend(dict(model=spec,graph=name,shuffle=i,rmse=v) for i,v in enumerate(null))
            # Conditional donor bootstrap of paired held-out errors, no retraining.
            err=np.mean((pred-y)**2,axis=1)
            ref=np.mean((base-y)**2,axis=1)
            idx=rng.integers(n,size=(10000,n))
            delta=np.sqrt(err[idx].mean(1))-np.sqrt(ref[idx].mean(1))
            lo,hi=np.quantile(delta,[.025,.975])
            rows.append(dict(baseline=spec,model=name,n=n,n_regions=p,rmse=score(pred),delta=score(pred)-score(base),low=lo,high=hi,
                             label_p=pval,correlation=np.corrcoef(y.ravel(),pred.ravel())[0,1]))
    save('network',rows)
    save('network_shams',controls,SIM)
    save('dlbs_regions',pd.DataFrame(dict(region=roi,n=n,amy2=amy.mean(0),tau2=tau.mean(0),annual_tau_change=y.mean(0))))
    d=read('dlbs').copy()
    d['cog_years']=d.age_cog3-d.age_cog2
    checks=[]
    for y,x,covs in [('tau3','amy2',['age2','f','tau2','tau_years']),
                     ('lns3','amy2',['age_cog2','f','lns2','cog_years','cortex2']),
                     ('lns3','tau2',['age_cog2','f','lns2','cog_years','cortex2']),
                     ('cortex3','tau2',['age2','f','cortex2','tau_years'])]:
        checks.append(dict(outcome=y,exposure=x,**linear(d,y,x,covs,multiplier=.1,log=False)))
    save('dlbs_checks',checks)

# These are recovered nuclei. A relative share cannot identify absolute cell loss.
INH=['Pvalb','Sst','Sst-Chodl','Vip','Chandelier','Sncg','Pax6','Lamp5','Lamp5-Lhx6']
EXC=['L23-IT','L4-IT','L5-ET','L5-IT','L56-NP','L6-CT','L6-IT','L6-IT-Car3','L6b','EC-IT','DG','CA2-4','Sub-CA1']
GATES=['C1q','C3','TREM2','MERTK','ITGAM','CD68']
CELL_KEYS=['donor','region','method']


def metadata():
    d=read('donors').set_index('donor')
    p=read('pathology').groupby('donor')[['CPS_Global','CPS_Global_pTau','CPS_Global_ABeta']].first()
    d=d.join(p)
    d['f']=(d.sex=='Female').astype(int)
    d['no_dementia']=(d.cognition=='No dementia').astype(int)
    d['highV']=(d.ADNC=='High')&(d.braak=='Braak V')
    return d


def sea_pools():
    x=read('counts')
    assert set(x.class_name)==set(INH+EXC+['Immune','Astrocyte'])
    assert x.loc[x.class_name=='Immune','type'].str.startswith('Micro-PVM').all()
    counts=x.groupby(CELL_KEYS+['class_name']).nuclei.sum().unstack().fillna(0)
    counts['E']=counts[EXC].sum(axis=1)
    counts['I']=counts[INH].sum(axis=1)
    counts['all_neurons']=counts.E+counts.I
    save('sea_coverage',counts.groupby(['region','method']).agg({'all_neurons':['size','sum'],'Immune':'sum','Astrocyte':'sum'}).set_axis(['donors','neurons','micro_pvm','astro'],axis=1).reset_index(),OBS)
    kind=x.class_name.map({'Immune':'Micro','Astrocyte':'Astro','Sst':'Sst','Pvalb':'Pvalb','EC-IT':'EC-IT','L23-IT':'L23-IT'})
    a=x[x.class_name.isin(EXC)].assign(pool='Exc')
    b=x[x['type']=='Micro-PVM_2'].assign(pool='Micro-PVM_2')
    v=pd.concat([x.assign(pool=kind),a,b]).groupby(CELL_KEYS+['pool'],as_index=False).sum(numeric_only=True)
    v['rin']=v.RIN_sum/v.RIN_n
    v['log_depth']=np.log2(v.UMI/v.nuclei)
    g=list(x.columns[x.columns.get_loc('MAPT'):x.columns.get_loc('GRIN2B')+1])
    v[g]=np.log2(1+v[g].div(v.UMI,axis=0)*1e6)
    v['C1q']=v[IMMUNE[:3]].mean(axis=1)
    v['axis']=v[GATES].mean(axis=1)
    v['MARK']=v[KIN[3:]].mean(axis=1)
    v['ANO6_vs_ATP8A1']=v.ANO6-v.ATP8A1
    v['ANO6_vs_ATP8A2']=v.ANO6-v.ATP8A2
    return counts,v


def sea_trajectory(counts,s,m):
    r=[]
    def fit(d,pool,g,reg,mode='age_sex',cov=None):
        if cov is None:cov=['age','f']
        if len(d)<15 or d[g].std()==0:return
        r.append(dict(pool=pool,feature=g,region=reg,model=mode,
                      **linear(d,g,'CPS_Global',cov,multiplier=.5)))
    c=counts.reset_index()
    c=c[(c.method==STD)&(c.all_neurons>=500)].copy()
    f=[]
    for num,den in [('E','all_neurons'),('I','all_neurons'),('Pvalb','all_neurons'),('Sst','all_neurons'),
                    ('Vip','all_neurons'),('Pvalb','I'),('Sst','I'),('Sst','Pvalb'),('E','I'),
                    ('EC-IT','E'),('L23-IT','E'),('Sst','Vip'),('Pvalb','Vip')]:
        feat=num+'_vs_'+den
        c[feat]=np.log2((c[num]+.5)/(c[den]+.5))
        f.append(feat)
    for reg in CORE+['core']:
        v=c[c.donor.map(c.donor.value_counts())==3] if reg=='core' else c[c.region==reg]
        d=v.groupby('donor')[f].mean().join(m)
        for g in f:
            if g.startswith('EC-IT') and reg!='MEC':continue
            if g.startswith('L23') and reg not in ['MTG','DFC']:continue
            fit(d,'composition',g,reg)
            fit(d[d.severe=='N'],'composition',g,reg,'remove_severe')
    tests=KIN+LIPID+['MARK','ANO6_vs_ATP8A1','ANO6_vs_ATP8A2','GRIN2B','SYP']
    markers={'Exc':tests,'Sst':tests+['SST'],'Pvalb':tests+['PVALB'],'Micro':GATES+['axis','ANO6','ATP8A1','P2RY12','TYK2','C1QA','C1QB','C1QC'],
             'Astro':['C3','ANO6','ATP8A1','GFAP'],'EC-IT':tests,'L23-IT':tests}
    paired_rows=[]
    detect=[]
    for pool,genes in markers.items():
        w=s[(s.pool==pool)&(s.nuclei>=20)]
        t=w[w.method==STD]
        for reg in CORE+['core']:
            if pool=='EC-IT' and reg!='MEC':continue
            if pool=='L23-IT' and reg not in ['MTG','DFC']:continue
            a=t[t.donor.map(t.donor.value_counts())==3] if reg=='core' else t[t.region==reg]
            d=a.groupby('donor')[genes+['rin','log_depth']].mean().join(m)
            for g in genes:
                fit(d,pool,g,reg)
                detect.append(dict(pool=pool,feature=g,region=reg,rows=len(a),above_zero=(a[g]>0).sum()))
                if reg=='core':
                    fit(d,pool,g,reg,'technical',['age','f','rin','log_depth'])
                    fit(d[d.severe=='N'],pool,g,reg,'remove_severe')
        if pool in ['EC-IT','L23-IT']:continue
        for g in genes:
            for region,ref,protocol in [('MEC','DFC',STD),('LEC','V1C',MULTI),('HIP','V1C',MULTI)]:
                a=w[w.method==protocol].pivot(index='donor',columns='region',values=g)
                delta=(a[region]-a[ref]).dropna()
                if len(delta)>=8 and delta.std()>0:
                    paired_rows.append(dict(pool=pool,feature=g,region=region,reference=ref,**paired(delta)))
    save('sea_trajectory',r,family=['pool','region','model'])
    save('sea_regional',paired_rows,family=['pool','region'])
    save('sea_detection',detect,OBS)


def resilience(s,m):
    r=[]
    for pool,features in [('Micro',GATES+['axis','P2RY12','C1QA','C1QB','C1QC','ANO6','ATP8A1']),
                          ('Astro',['C3','GFAP']),('Micro-PVM_2',GATES+['axis'])]:
        sub=s[(s.pool==pool)&(s.method==STD)&(s.nuclei>=20)]
        def summarize(v):
            return v.groupby('donor')[features+['rin','log_depth']].mean().join(m[m.highV],how='inner')
        main=summarize(sub[sub.donor.map(sub.donor.value_counts())==3])
        for g in features:
            for name,a,cs in [('base',main,[]),('amyloid',main,['CPS_Global_ABeta']),
                              ('pathology',main,['CPS_Global_ABeta','CPS_Global_pTau']),
                              ('full',main,['CPS_Global_ABeta','CPS_Global_pTau','age','f','rin']),
                              ('MEC',summarize(sub[sub.region=='MEC']),['CPS_Global_ABeta','CPS_Global_pTau'])]:
                r.append(dict(pool=pool,feature=g,model=name,n_no=int(a.no_dementia.sum()),
                         n_dem=int((a.no_dementia==0).sum()),**linear(a,g,'no_dementia',cs)))
        if pool=='Micro':
            save('stage_V',main.groupby('cognition').agg(n=('age','size'),mean_age=('age','mean'),
                 mean_amyloid=('CPS_Global_ABeta','mean'),mean_tau=('CPS_Global_pTau','mean'),
                 avg_RIN=('rin','mean'),casi_count=('casi','count'),median_casi=('casi','median'),
                 median_months=('months','median')).reset_index())
            # Label permutation on the unadjusted composite to challenge group-score sensitivity.
            y=main.axis.to_numpy()
            n=int(main.no_dementia.sum())
            score=y[main.no_dementia.values==1].mean()-y[main.no_dementia.values==0].mean()
            rng=np.random.default_rng(SEED)
            orders=rng.random((19999,len(y))).argsort(axis=1)
            draws=y[orders[:,:n]].mean(axis=1)-y[orders[:,n:]].mean(axis=1)
            save('axis_control',[dict(n=len(y),n_no=n,fold=2**score,
                 permutation_p=(1+(abs(draws)>=abs(score)-1e-12).sum())/20000,draws=len(draws))],SIM)
    save('sea_resilience',r,family=['pool','model'])


def subtype_tests(counts,v,m):
    raw=fine_counts()
    sub=raw[(raw.method==STD)&raw.class_name.isin(['Sst','Pvalb','L23-IT'])].copy()
    subtype_rows=[]
    rna_rows=[]
    genes=['ANO6','ATP8A1','XKR8','CASP3','ANO3','ITPR1']
    for region in ['MTG','DFC','MEC']:
        totals=counts.xs((region,STD),level=['region','method'])
        totals=totals[totals.all_neurons>=500]
        for (pool,subtype),d in sub[sub.region==region].groupby(['class_name','type']):
            if len(d)<30 or d.nuclei.sum()<350:continue
            tmp=d.set_index('donor')
            num=tmp.nuclei.reindex(totals.index,fill_value=0)
            for ref in ['all_neurons',pool]:
                vals=np.log2((num+.5)/(totals[ref]+.5))
                a=m.join(vals.rename('share'),how='inner')
                subtype_rows.append(dict(region=region,pool=pool,subtype=subtype,
                   denominator='neurons' if ref=='all_neurons' else 'parent',nuclei=int(num.sum()),
                   **linear(a,'share','CPS_Global',['age','f'],.5)))
            tmp=tmp[tmp.nuclei>=20].copy()
            if len(tmp)<40:continue
            tmp[genes]=np.log2(1+tmp[genes].div(tmp.UMI,axis=0)*1e6)
            tmp['rin']=tmp.RIN_sum/tmp.RIN_n
            tmp['log_depth']=np.log2(tmp.UMI/tmp.nuclei)
            tmp=tmp.join(m)
            for gene in genes:
                for model,cov in [('base',['age','f']),('technical',['age','f','rin','log_depth'])]:
                    rna_rows.append(dict(region=region,pool=pool,subtype=subtype,feature=gene,model=model,
                                  **linear(tmp,gene,'CPS_Global',cov,.5)))
    save('subtype_counts',subtype_rows,family=['region','denominator'])
    save('subtype_expression',rna_rows,family=['region','model'])
    checks=[]
    for region in ['MTG','DFC']:
        for pool in ['L23-IT','Pvalb','Sst']:
            x=v[(v.pool==pool)&(v.method==STD)&(v.region==region)&(v.nuclei>=20)].set_index('donor').join(m)
            for gene in genes[:4]:
                for name,t,covs in [('base',x,['age','f']),('technical',x,['age','f','rin','log_depth']),
                                     ('remove_severe',x[x.severe=='N'],['age','f']),('pmi',x,['age','f','pmi'])]:
                    checks.append(dict(region=region,pool=pool,feature=gene,model=name,
                         **linear(t,gene,'CPS_Global',covs,.5)))
    save('lipid_checks',checks,family=['region','model'])


def heldout_subtypes(counts,m):
    """Retrospective split. Low-score profiles and subsequent slope estimates use disjoint donors."""
    raw=fine_counts()
    w=raw[(raw.method==STD)&(raw.region=='MTG')&raw.class_name.isin(['Sst','Pvalb','L23-IT'])]
    totals=counts.xs(('MTG',STD),level=['region','method'])
    d=totals[totals.all_neurons>=500].join(m).sort_values('CPS_Global')
    early,later=d.iloc[:20],d.iloc[20:]
    assert early.index.intersection(later.index).empty
    features=KIN+LIPID+['ANO3','ITPR1']
    rows=[]
    for (pool,typ),a in w.groupby(['class_name','type']):
        t=a.set_index('donor')
        b=t[t.index.isin(early.index)]
        if len(b)<15 or b.nuclei.sum()<350:continue
        # Pool counts in the low-pathology reference only to reduce sparsity.
        profile=np.log2(1+b[features].sum()*1e6/b.UMI.sum())
        profile['ANO6_vs_ATP8A1']=profile.ANO6-profile.ATP8A1
        profile['XKR8_CASP3']=(profile.XKR8+profile.CASP3)/2
        profile['MARK']=profile[KIN[3:]].mean()
        profile['ANO3_ITPR1']=(profile.ANO3+profile.ITPR1)/2
        test=later.copy()
        test['relative']=np.log2((t.nuclei.reindex(later.index,fill_value=0)+.5)/(test.all_neurons+.5))
        fit=linear(test,'relative','CPS_Global',['age','f'],.5)
        rows.append(dict(pool=pool,subtype=typ,baseline_donors=len(b),baseline_nuclei=b.nuclei.sum(),
                         **profile.to_dict(),**fit))
    df=save('subtype_split',rows)
    # Within-class ranks remove subclass-level contrasts. Permute loss labels only within class.
    fields=features+['ANO6_vs_ATP8A1','XKR8_CASP3','MARK','ANO3_ITPR1']
    ranks=df.groupby('pool')[fields+['estimate']].rank(pct=True)
    ranks=ranks-ranks.groupby(df.pool).transform('mean')
    ranks=ranks/np.linalg.norm(ranks,axis=0)
    rng=np.random.default_rng(SEED)
    X=ranks[fields].to_numpy()
    y=-ranks.estimate.to_numpy()
    obs=y@X
    z=np.empty((9999,len(y)))
    for idx in df.groupby('pool').indices.values():
        idx=np.asarray(idx)
        z[:,idx]=y[idx][rng.random((len(z),len(idx))).argsort(axis=1)]
    p=(1+(abs(z@X)>=abs(obs)-1e-12).sum(axis=0))/10000
    save('subtype_prediction',pd.DataFrame(dict(feature=fields,n_subtypes=len(df),
         low_cps_donors=len(early),slope_donors=len(later),rank_association=obs,
         p=p,q=stats.false_discovery_control(p))))


def fine_counts():
    """Targeted extra genes. Verify every donor, subtype and sample against three shared measurements."""
    keys=CELL_KEYS+['type']
    genes=['ANO3','ITPR1']
    raw=read('counts')
    a=raw[raw.class_name.isin(['Sst','Pvalb','L23-IT'])].set_index(keys)
    b=read('alternate').set_index(keys)
    assert a.index.is_unique and b.index.is_unique and len(a)==len(b)
    b=b.reindex(a.index)
    assert (a[['UMI','nuclei','ANO6']]==b[['UMI','nuclei','ANO6']]).all().all()
    return a.join(b[genes]).reset_index()


def alternate(m):
    a=fine_counts()
    a=a.groupby(CELL_KEYS+['class_name'],as_index=False).sum(numeric_only=True)
    genes=['ANO3','ITPR1','ANO6','ATP8A1','XKR8','CASP3']
    a[genes]=np.log2(1+a[genes].div(a.UMI,axis=0)*1e6)
    a['rin']=a.RIN_sum/a.RIN_n
    a['log_depth']=np.log2(a.UMI/a.nuclei)
    results=[]
    regions=[]
    for pool in ['L23-IT','Pvalb','Sst']:
        b=a[(a.nuclei>=20)&(a.class_name==pool)]
        for reg in CORE:
            t=b[(b.method==STD)&(b.region==reg)].set_index('donor').join(m)
            if len(t)<15:continue
            for g in genes:
                for label,covs in [('base',['age','f']),('technical',['age','f','rin','log_depth'])]:
                    results.append(dict(region=reg,pool=pool,model=label,gene=g,**linear(t,g,'CPS_Global',covs,.5)))
        for g in genes:
            for region,ref,protocol in [('MTG','DFC',STD),('MEC','DFC',STD),('LEC','V1C',MULTI),('HIP','V1C',MULTI)]:
                w=b[b.method==protocol].pivot(index='donor',columns='region',values=g)
                if region not in w or ref not in w:continue
                delta=(w[region]-w[ref]).dropna()
                if len(delta)>=8 and delta.std()>0:
                    regions.append(dict(pool=pool,feature=g,region=region,reference=ref,**paired(delta)))
    save('alternate',results,family=['region','pool','model'])
    save('alternate_regional',regions,family=['pool','region'])


def ano3_checks(counts,m):
    """Post-selection challenges for the largest positive subtype association."""
    raw=fine_counts()
    raw=raw[raw.method==STD]
    totals=counts.xs(('MTG',STD),level=['region','method'])
    d=totals[totals.all_neurons>=500].join(m).sort_values('CPS_Global')
    eligible=set(pd.read_csv(OUT/'subtype_split.csv').subtype)
    out=[]
    for region,nref in [('MTG',15),('MTG',20),('MTG',25),('MTG',30),('DFC',20),('MEC',20)]:
        ref=d.iloc[:nref]
        b=counts.xs((region,STD),level=['region','method'])
        test=b[(b.all_neurons>=500)&(~b.index.isin(ref.index))].join(m)
        if region=='MTG':
            assert len(test)==len(d)-nref
        records=[]
        for (pool,typ),a in raw[raw.region=='MTG'].groupby(['class_name','type']):
            if typ not in eligible:continue
            local=raw[(raw.region==region)&(raw.type==typ)].set_index('donor')
            if len(local)<30 or local.nuclei.sum()<350:continue
            base=a[a.donor.isin(ref.index)]
            vals=local.nuclei.reindex(test.index,fill_value=0)
            r=dict(pool=pool,subtype=typ,pooled=np.log2(1+base.ANO3.sum()/base.UMI.sum()*1e6),
                   equal=np.log2(1+base.ANO3/base.UMI*1e6).mean())
            for kind,den in [('neurons','all_neurons'),('parent',pool)]:
                t=test.assign(y=np.log2((vals+.5)/(test[den]+.5)))
                r[kind]=-linear(t,'y','CPS_Global',['age','f'],.5)['estimate']
            records.append(r)
        z=pd.DataFrame(records)
        variants=[('pooled','neurons','all')]
        if region=='MTG' and nref==20:
            variants += [('equal','neurons','all'),('pooled','parent','all')]
            variants += [('pooled','neurons',g) for g in ['Sst','Pvalb','L23-IT']]
        for profile,y,subset in variants:
            a=z if subset=='all' else z[z.pool==subset].reset_index(drop=True)
            a=a.reset_index(drop=True)
            def corr(u):
                r=u.groupby('pool')[[profile,y]].rank(pct=True)
                centered=r-r.groupby(u.pool).transform('mean')
                return centered.corr().iloc[0,1]
            score=corr(a)
            loo=[corr(a.drop(i)) for i in a.index]
            out.append(dict(reference='MTG',outcome=region,n_reference=nref,n_outcome=len(test),
                     subtype_group=subset,n_subtypes=len(a),profile=profile,denominator=y,
                     rank_association=score,drop_type_min=min(loo),drop_type_max=max(loo)))
    save('ano3_checks',out)


def split_uncertainty(counts,m):
    """Resample donors as intact blocks within reference and slope sets."""
    raw=fine_counts()
    raw=raw[(raw.method==STD)&(raw.region=='MTG')]
    selected=pd.read_csv(OUT/'subtype_split.csv')
    totals=counts.xs(('MTG',STD),level=['region','method'])
    d=totals[totals.all_neurons>=500].join(m).sort_values('CPS_Global')
    ref,test=d.iloc[:20],d.iloc[20:]
    def wide(key,subset):
        return raw.pivot(index='donor',columns='type',values=key).reindex(
            index=subset.index,columns=selected.subtype).fillna(0).to_numpy()
    rng=np.random.default_rng(SEED)
    B=5000
    i=rng.integers(len(ref),size=(B,len(ref)))
    j=rng.integers(len(test),size=(B,len(test)))
    X=np.column_stack([np.ones(len(test)),test[['CPS_Global','age','f']].to_numpy()])[j]
    Y=np.log2((wide('nuclei',test)+.5)/(test.all_neurons.to_numpy()[:,None]+.5))
    XT=X.swapaxes(1,2)
    slope=-np.linalg.solve(XT@X,XT@Y[j])[:,1,:]
    def rank_rows(arr):
        a=np.zeros_like(arr)
        for idx in selected.groupby('pool').indices.values():
            ranks=stats.rankdata(arr[:,idx],axis=1)/len(idx)
            a[:,idx]=ranks-ranks.mean(axis=1,keepdims=True)
        return a/np.linalg.norm(a,axis=1,keepdims=True)
    target=rank_rows(slope)
    denom=wide('UMI',ref)[i].sum(1)
    results=[]
    for gene in ['ANO3','ITPR1','ANO6','ATP8A1','FYN','MAPT','XKR8','CASP3']:
        signal=wide(gene,ref)[i].sum(1)/denom
        values=(target*rank_rows(signal)).sum(1)
        lo,med,hi=np.percentile(values,[2.5,50,97.5])
        results.append(dict(feature=gene,draws=B,low=lo,median=med,high=hi,positive=(values>0).mean()))
    save('split_bootstrap',results)


def main():
    OUT.mkdir(exist_ok=True)
    gtex()
    mayo()
    network()
    c,v=sea_pools()
    m=metadata()
    sea_trajectory(c,v,m)
    resilience(v,m)
    subtype_tests(c,v,m)
    heldout_subtypes(c,m)
    alternate(m)
    ano3_checks(c,m)
    split_uncertainty(c,m)
    print('Adult brain analyses finished.')

if __name__=='__main__':
    main()
