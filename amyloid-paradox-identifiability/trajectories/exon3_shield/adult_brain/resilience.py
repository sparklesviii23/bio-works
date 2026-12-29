"""[INFERRED BOUND] Compare independent donors at overlapping AD pathology stages."""
import numpy as np
import pandas as pd
from scipy import stats
from atlas import DATA,OUT,STD,MULTI,HT,BASE,FOCUS,AUX,read,sea,meta,bh,save

def hc3(frame,outcome,exposure,covars):
    v=frame[[outcome,exposure]+covars].dropna()
    y=v[outcome].to_numpy(float)
    x=v[[exposure]+covars].astype(float)
    x=x.loc[:,x.std()>1.e-10]
    assert x.columns[0]==exposure
    x=np.c_[np.ones(len(v)),x-x.mean()]
    assert np.linalg.matrix_rank(x)==x.shape[1]
    inv=np.linalg.inv(x.T@x)
    b=inv@x.T@y
    e=y-x@b
    h=(x*(x@inv)).sum(1)
    assert h.max()<1-1.e-9
    influence=(inv@x.T)*(e/(1-h))
    se=np.linalg.norm(influence[1])
    df=len(v)-x.shape[1];width=stats.t.ppf(.975,df)*se
    return dict(n=len(v),df=df,log2=b[1],se=se,ratio=2**b[1],low=2**(b[1]-width),high=2**(b[1]+width),
                p=2*stats.t.sf(abs(b[1])/se,df),max_leverage=h.max())

def compare(f,name,x='no_dem',cov=None):
    if cov is None:cov=[]
    a=f.loc[f[x]==1,name].dropna().to_numpy()
    b=f.loc[f[x]==0,name].dropna().to_numpy()
    out=dict(n_no=len(a),n_dem=len(b),mean_no=a.mean(),mean_dem=b.mean())
    if cov:
        return dict(**out,**hc3(f,name,x,cov))
    d=a.mean()-b.mean()
    v=a.var(ddof=1)/len(a);w=b.var(ddof=1)/len(b)
    df=(v+w)**2/(v*v/(len(a)-1)+w*w/(len(b)-1))
    se=np.sqrt(v+w);margin=stats.t.ppf(.975,df)*se
    return dict(**out,n=len(a)+len(b),df=df,log2=d,se=se,ratio=2**d,low=2**(d-margin),high=2**(d+margin),
                p=2*stats.t.sf(abs(d)/se,df),rank_p=stats.mannwhitneyu(a,b).pvalue)
def at_base(s,pool,g,regs=BASE,minimum=20,complete=3,method=STD):
    sub=s[(s.pool==pool)&s.region.isin(regs)&(s.nuclei>=minimum)&(s.method==method)]
    wide=sub.pivot(index='donor',columns='region',values=g)
    return wide.loc[wide.notna().sum(axis=1)>=complete].mean(axis=1)

def resilience(s,m):
    rows=[];sens=[];obs=[];continuous=[];means=[]
    for pool,g in FOCUS+AUX+[('Micro','complement')]:
        sub=m.join(at_base(s,pool,g).rename('score'),how='inner')
        eff=sub[sub.stage5]
        group='primary' if (pool,g) in FOCUS else 'additional'
        meta0=dict(family=group,pool=pool,gene=g)
        leave=np.array([compare(eff.drop(i),'score')['ratio'] for i in eff.index])
        rows.append(dict(**meta0,**compare(eff,'score'),omit_min=leave.min(),omit_max=leave.max()))
        obs.extend([dict(**meta0,donor=i,score=v.score,cognition=v.cognition) for i,v in eff.iterrows()])
        for status,k in [('none_low',sub[(sub.no_dem==1)&(sub.ADNC.isin(['Not AD','Low']))]),
                         ('high_V_no',eff[eff.no_dem==1]),('high_V_dem',eff[eff.no_dem==0]),
                         ('high_VI_dem',sub[(sub.high)&(sub.v6==1)&(sub.no_dem==0)])]:
            means.append(dict(**meta0,status=status,n=len(k),score=k.score.mean(),sd=k.score.std()))
        if group!='primary':continue
        checks=[('all_high',sub[sub.high],[]),('act_only',eff[eff.act==1],[]),
                ('recent_casi',eff[eff.months<=24],[]),
                ('ACT_time_adjusted',eff[eff.act==1],['months','age']),
                ('nonsevere',eff[eff.severe=='N'],[]),('age_sex_Thal',eff,['age','f','t5']),
                ('global_pathology',eff,['CPS_Global_pTau','CPS_Global_ABeta']),
                ('comorbid',eff,['lb','adv_late']),('cohort_pmi',eff,['act','pmi']),
                ('high_stage_adjusted',sub[sub.high],['v6','t5','age','f']),
                ('broader_ADNC',sub[sub.ADNC.isin(['High','Intermediate'])],['CPS_Global_pTau','CPS_Global_ABeta','age','f'])]
        for label,minimum,num in [('any_depth',1,3),('depth_50',50,3),('two_regions',20,2)]:
            v=m[m.stage5].join(at_base(s,pool,g,minimum=minimum,complete=num).rename('score'),how='inner')
            checks.append((label,v,[]))
        for reg,method in [('MTG',STD),('MEC',STD),('DFC',STD),('HIP',MULTI),('LEC',MULTI),('V1C',HT)]:
            v=m[m.stage5].join(at_base(s,pool,g,[reg],complete=1,method=method).rename('score'),how='inner')
            if min(v.no_dem.value_counts().reindex([0,1],fill_value=0))>=3:checks.append((reg,v,[]))
        if pool=='Micro':
            v=m[m.stage5].join(at_base(s,'Micro-PVM_2',g).rename('score'),how='inner')
            checks.append(('Micro-PVM_2',v,[]))
        for name,frame,c in checks:
            if min(frame.no_dem.value_counts().reindex([0,1],fill_value=0))>=3:
                sens.append(dict(**meta0,analysis=name,**compare(frame,'score',cov=c)))
        # Restrict score comparison to ACT. Report months since last test.
        v=sub[(sub.act==1)&sub.high].copy()
        v['casi10']=v.casi/10.
        for mode,cs in [('unadjusted',[]),('adjusted',['months','CPS_Global_pTau','age'])]:
            continuous.append(dict(**meta0,analysis=mode,**hc3(v,'score','casi10',cs)))
    save('resilience',bh(pd.DataFrame(rows),'family'));save('resilience_checks',sens)
    save('cognitive_score',bh(pd.DataFrame(continuous),'analysis'))
    save('resilience_values',obs);save('donor_group_means',means)
    desc=[]
    for name,v in [('all',m),('high',m[m.high]),('high_V',m[m.stage5]),
                   ('high_V_micro',m[m.stage5].join(at_base(s,'Micro','C3').rename('score'),how='inner'))]:
        for st,t in v.groupby('cognition'):
            desc.append(dict(selection=name,status=st,n=len(t),age=t.age.mean(),n_female=t.f.sum(),
                          thal5=t.t5.sum(),BraakVI=t.v6.sum(),ACT=t.act.sum(),casi_n=t.casi.count(),
                          median_casi=t.casi.median(),median_months=t.months.median(),late=t.adv_late.sum(),
                          lewy=t.lb.sum(),global_tau=t.CPS_Global_pTau.mean(),global_amyloid=t.CPS_Global_ABeta.mean()))
    save('clinical_summary',desc)

def netherlands():
    d=read('nbb')
    v=d[d.condition.isin(['AD','Resilient'])].copy()
    v['no_dem']=(v.condition=='Resilient').astype(int)
    v['f']=(v.sex=='F').astype(int);v['b']=(v.batch=='B').astype(int)
    assert v.condition.value_counts().to_dict()=={'AD':12,'Resilient':11}
    rows=[]
    for mode in ('median_ratio','CPM'):
        norm=v.median_ratio if mode=='median_ratio' else v.library/1e6
        cols=['C1QA','C1QB','C1QC','C3','FYN','TYK2','MAPT']
        x=np.log2(v[cols].div(norm,axis=0)+1)
        x['C1q']=x[['C1QA','C1QB','C1QC']].mean(axis=1)
        for g in x.columns:
            for cov in [[],['f','b']]:
                rows.append(dict(mode=mode,gene=g,adjusted=bool(cov),
                    **compare(v.assign(score=x[g]),'score',cov=cov)))
    save('nbb_resilience',bh(pd.DataFrame(rows),['mode','adjusted']))
    p=read('nbb_published');p['ratio']=2**p.log2FoldChange
    save('nbb_paper',p)
if __name__=='__main__':
    resilience(sea(),meta())
    netherlands()
