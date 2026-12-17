"""Independent integer models for chart validation and an external cohort."""
from common import *
from scipy.optimize import LinearConstraint,milp
import itertools,xml.etree.ElementTree as ET
from geo import grab

def independent():
    m=pd.read_csv(R/'coding_margins.csv')
    summaries=pd.read_csv(R/'coding_limits.csv')
    cols=['R','A','T','case']
    d=pd.DataFrame(itertools.product([0,1],repeat=4),columns=cols)
    rows=[]
    for (scenario,site),g in m.groupby(['scenario','site']):
        W=[];lower=[];upper=[]
        for t in g.itertuples():
            j=d[list(t.rule)].all(axis=1).to_numpy() if t.rule!='base' else np.ones(16,bool)
            if t.side=='negative':j=~j
            W.extend([j,j*d.case.to_numpy()])
            lower.extend([t.N,t.lo]);upper.extend([t.N,t.hi])
        cv=LinearConstraint(np.array(W,dtype=float),lower,upper)
        expected=summaries[(summaries.scenario==scenario)&(summaries.site==site)]
        U=np.ones(16);D=d.case.to_numpy();B=d.R.to_numpy();Z=B*d['T'].to_numpy()
        N=int(g[g.rule=='base'].N.iloc[0]);Q=int(g[(g.rule=='R')&(g.side=='positive')].N.iloc[0]);T=int(g[(g.rule=='RT')&(g.side=='positive')].N.iloc[0])
        tests={'prevalence':(D,U),'R_sensitivity':(D*B,D),'RT_sensitivity':(D*Z,D),'RT_specificity':((1-D)*(1-Z),1-D),
           'RT_ppv':(D*Z,Z),'RT_npv':((1-Z)*(1-D),1-Z),'sensitivity_loss':(D*(B-Z),D),
           'fraction_R_cases_removed':(D*(B-Z),D*B),'precision_gain':(D*(Z*Q-B*T),U*(T*Q/N))}
        for t in expected.itertuples():
            # A better fraction would make the signed linear objective strictly negative.
            a,b=tests[t.quantity]
            mult=1 if t.direction=='lower' else -1
            r=milp(mult*(a-b*t.bound),integrality=np.ones(16),constraints=cv,options={'mip_rel_gap':0})
            assert r.success
            sol=np.rint(r.x).astype(int)
            assert np.min(sol)>=0 and min(W@sol-lower)>=0 and min(upper-W@sol)>=0
            value=(sol@a)/(sol@b)
            assert abs(t.bound-value)<1e-8
            rows.append(dict(scenario=scenario,site=site,quantity=t.quantity,direction=t.direction,milp=value,enumerated=t.bound))
    save(rows,"coding_milp")

def external():
    doc=ET.parse(grab("https://pmc-oa-opendata.s3.amazonaws.com/PMC5833187.1/PMC5833187.1.xml"))
    tables=doc.findall('.//table-wrap')
    records=[]
    for i,r in enumerate(tables[3].findall('.//tr')[3:],1):
        a=[' '.join(''.join(j.itertext()).split()) for j in r]
        if len(a)!=5:continue
        targets=np.array(list(map(float,a[1:])))
        v=[]
        for tp in range(1,29):
            for tn in range(1,150):
                out=100*np.array([tp/28,tn/149,tp/(tp+149-tn),tn/(tn+28-tp)])
                if np.max(abs(out-targets))<=.0050001:
                    v.append((tp,tn))
        assert len(v)==1
        tp,tn=v[0]
        records.append(dict(row=i+2,TP=tp,TN=tn,FP=149-tn,FN=28-tp,sensitivity=tp/28,specificity=tn/149,ppv=tp/(tp+149-tn),
                          npv=tn/(tn+28-tp)))
    assert len(records)==7
    save(records,"coding_external")

if __name__=="__main__":
    independent()
    external()
