"""Published two-way safety margins. Identify admissible joint rates and distinctions."""
from common import np,pd,stats,save
from safety import d,q
from fractions import Fraction as F
from itertools import product

def feasible(N,I,A):
    for x in range(max(0,I+A-N),min(I,A)+1):
        yield (x,I-x,A-x,N-I-A+x)

def bestauc(cases,controls):
    # Score the four cells by their exact risks. For each unordered pair of cells
    # the larger case-control product belongs in the concordant order.
    score=sum(a*b for a,b in zip(cases,controls))
    for j in range(len(cases)):
        for k in range(j):
            score+=2*max(cases[j]*controls[k],cases[k]*controls[j])
    return F(score,2*sum(cases)*sum(controls))

def ratios(c,u):
    return [float(F(i,i+j)) if i+j else np.nan for i,j in zip(c,u)]

def backgrounds():
    choices=[]
    for arm,a,b in [("active",(36,16,32),(127,49,106)),("placebo",(3,0,2),(157,65,136))]:
        for c,u in product(feasible(*a),feasible(*b)):
            r=ratios(c,u)
            x=bestauc(c,u)
            # Scores within each stratum from the two observed indicators only.
            w={"arm":arm,"events_both":c[0],"nonevents_both":u[0],"oracle_auc":float(x),"oracle_exact":str(x)}
            for j,k in enumerate(["both","infusion_only","antithrombotic_only","neither"]):
                w["n_"+k]=c[j]+u[j];w["risk_"+k]=r[j]
            w.update(contrast_in_users=r[0]-r[2],contrast_in_nonusers=r[1]-r[3],
                     difference_of_differences=r[0]-r[2]-r[1]+r[3])
            choices.append(w)
    z=pd.DataFrame(choices)
    assert sum(z.arm=="active")==110
    save(z,"safety_backgrounds")
    print(z[z.arm=="active"][["oracle_auc","risk_both","risk_infusion_only","risk_antithrombotic_only","risk_neither","contrast_in_users","contrast_in_nonusers","difference_of_differences"]].agg(["min","max"]).to_string())

def episodes():
    rows=[]
    for trial,N,C,E,G,placebo,tele,dt,dc in [
            ("STELLAR",163,160,36,27,3,7,313,273),("ZENITH",86,86,39,22,8,3,435,268),
            ("HYPERION",160,160,51,42,11,18,443,350)]:
        for study,m,epi,tel,duration,both in [
                ("active",N,E,G,dt,{"STELLAR":12,"ZENITH":11}.get(trial)),
                ("placebo",C,placebo,tele,dc,0 if trial=="STELLAR" else None)]:
            lower=max(epi+tel-m,0) if both is None else both
            upper=min(epi,tel) if both is None else both
            record=dict(trial=trial,arm=study,n=m,days=duration,epistaxis=epi,telangiectasia=tel,
                        both_lo=lower,both_hi=upper,either_lo=epi+tel-upper,either_hi=epi+tel-lower,
                        P_epi_given_tele_lo=lower/tel,P_epi_given_tele_hi=upper/tel,
                        max_preceding_tele_sensitivity=upper/epi)
            if both is not None:
                tab=np.array([[both,epi-both],[tel-both,m-epi-tel+both]])
                test=stats.fisher_exact(tab)
                conditional=stats.contingency.odds_ratio(tab)
                interval=conditional.confidence_interval()
                record.update(odds_ratio=test.statistic,p_fisher=test.pvalue,
                              conditional_OR=conditional.statistic,lo=interval.low,hi=interval.high)
            rows.append(record)
    save(rows,"safety_episodes")
    print(rows[0])

def laboratory():
    rows=[]
    for event,y1,n1,y0,n0 in [
        ("epistaxis",36,163,3,160),("telangiectasia",27,163,7,160),
        ("hemorrhage FDA narrow",55,163,18,160),("serious hemorrhage FDA narrow",7,163,1,160),
        ("platelet minimum < 150",77,163,50,158),("platelet minimum < 75",18,163,6,158),
        ("platelet minimum < 50",5,163,1,158),("platelet minimum < 25",1,163,1,158),
        ("hemoglobin rise > 2",94,162,11,158),("hemoglobin rise > 3",40,162,5,158),
        ("hemoglobin rise > 4",9,162,0,158),("hemoglobin normal to high",87,163,23,160)]:
        p=stats.fisher_exact([[y1,n1-y1],[y0,n0-y0]]).pvalue
        rows.append(dict(endpoint=event,active=y1,n_active=n1,placebo=y0,n_placebo=n0,
                         observed_RD=y1/n1-y0/n0,rd_min=y1/163-(y0+160-n0)/160,rd_max=(y1+163-n1)/163-y0/160,
                         two_sided=p))
    out=pd.DataFrame(rows)
    from statsmodels.stats.multitest import multipletests
    out['holm_12']=multipletests(out.two_sided,method="holm")[1]
    save(out,"safety_laboratory")
    # Table 46 reports three nonexclusive flags and their union.
    rows=[]
    for ab,ac,bc,abc in product(range(10),range(18),range(10),range(10)):
        a=17-ab-ac-abc
        b=9-ab-bc-abc
        c=25-ac-bc-abc
        counts=[a,b,c,ab,ac,bc,abc]
        if min(counts)>=0 and sum(counts)==40:
            rows.append(dict(zip("a b c ab ac bc abc".split(),counts),multiple=ab+ac+bc+abc))
    save(rows,"safety_hemoglobin")
    print(len(rows),min(t['multiple'] for t in rows),max(t['multiple'] for t in rows))

def duration():
    # An illustration of the information loss when a duration median replaces
    # a distribution. It does not impose a biological model of treatment.
    m=d.days.values
    r=-np.log1p(-q[0])/m[0]
    g=lambda t:-np.expm1(-r*t)
    rows=[]
    for j,t in enumerate(m):
        p=g(t)
        assert np.isclose(q[0],p) if j==0 else p/2<q[j]<(1+p)/2
        second=-np.log1p(-(2*q[j]-p))/r
        assert np.isclose((g(t)+g(second))*.5,q[j])
        rows.append(dict(trial=d.trial[j],days=t,fraction=q[j],hazard=r,point=p,
                    median_only_lo=p/2,median_only_sup=(1+p)/2,other_days=second,
                    min_cap_ratio=max(1.,second/t)))
    save(rows,"safety_duration")
    print(pd.DataFrame(rows).round(5).to_string(index=False))

if __name__=="__main__":
    backgrounds()
    episodes()
    laboratory()
    duration()
