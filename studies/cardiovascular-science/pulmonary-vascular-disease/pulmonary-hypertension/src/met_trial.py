"""Alternative summaries of the same walk test. Use reported aggregate values only."""
from common import np,pd,stats,save
from pathlib import Path
from animal_names import trial
from itertools import product
from fractions import Fraction as F
import hashlib,math

code="NCT03617458"
arms=['Metformin + mHealth Intervention','Placebo + Usual Care','Metformin + Usual Care','Placebo + mHealth Intervention']
contrasts={
 "drug_main":[.5,-.5,.5,-.5],
 "activity_main":[.5,-.5,-.5,.5],
 "joint_control":[1,-1,0,0],
 "drug_control":[0,-1,1,0],
 "activity_control":[0,-1,0,1],
 "interaction":[1,1,-1,-1],
 "drug_with_activity":[1,0,0,-1],
 "activity_with_drug":[1,0,-1,0],
}

def parse():
    p,r=trial(code)
    assert hashlib.sha256(Path("cache/geo/"+code+".json").read_bytes()).hexdigest()=="9f77ff48f3b9b99ec6d6ad98bda7fafc4b1bace223406c0bed9ab4d7c89f8798"
    assert p["statusModule"]["lastUpdatePostDateStruct"]["date"]=="2026-09-16"
    flow=r["participantFlowModule"]
    assert [z["title"] for z in flow["groups"]]==arms
    N=np.array([int(t['numSubjects']) for t in flow['periods'][0]['milestones'][0]['achievements']])
    assert N.tolist()==[18,17,19,19]
    outcomes=r['outcomeMeasuresModule']['outcomeMeasures']
    def ordered(src):
        assert [q['groupId'] for q in src]==['OG%03d'%i for i in range(4)]
        return src
    def denominator(o):
        return np.array([int(c["value"]) for c in ordered(o['denoms'][0]['counts'])])
    def walk(i):
        y=outcomes[i]
        assert [z["title"] for z in y["groups"]]==arms
        assert [j["title"] for j in y["classes"]]==["Baseline","12-Week"]
        assert y["paramType"]=="MEAN" and y["dispersionType"]=="Standard Deviation"
        out=[]
        for c in y["classes"]:
            denom=denominator(c if 'denoms' in c else y)
            cat=c["categories"]
            assert len(cat)==1 and 'denoms' not in cat[0]
            m=ordered(cat[0]["measurements"])
            out.append((denom,*[np.array([float(w[k]) for w in m]) for k in ("value","spread")]))
        return out
    (n,x,sx),(n1,a,sa)=walk(0)
    (n2,x2,sx2),(n3,b,sb)=walk(4)
    assert np.array_equal(n,n1) and np.array_equal(n,n3)
    assert np.array_equal(N,n2) and np.array_equal(x,x2) and np.array_equal(sx,sx2)
    assert (n<N).all() and n.sum()==60
    assert (a!=b).tolist()==[True,False,False,False] and (sa!=sb).tolist()==[True,False,False,True]
    table=pd.DataFrame(dict(arm=arms,allocated=N,primary_n=n,secondary_baseline_n=n2,
                          secondary_week12_n=n3,baseline=x,baseline_sd=sx,primary=a,primary_sd=sa,
                          secondary=b,secondary_sd=sb))
    save(table,"met_walk")
    return N,n,x,sx,a,sa,b,sb,outcomes

def common(n,mu1,s1,mu2,s2,mean,ss):
    """Two samples with n-2 common values. Centered square sums use sample SDs."""
    m=n-2
    z=np.arange(m)%2
    assert z.mean()==.5
    same=mean+(2*z-1)*np.sqrt(ss/m)
    def complete(mu,s):
        extra=(n*mu-m*mean)/2
        w=(n-1)*s*s-(m*n/2)*(mu-mean)**2-ss
        assert w>0
        y=np.r_[same,extra-np.sqrt(w/2),extra+np.sqrt(w/2)]
        assert np.isclose(y.mean(),mu,atol=1.e-10) and np.isclose(y.std(ddof=1),s,atol=1.e-10)
        assert np.all((y>=0)&(y<=800))
        return y
    u,v=complete(mu1,s1),complete(mu2,s2)
    assert (u==v).sum()==m
    return u,v

def discrepancy(N,n,x,sx,a,sa,b,sb):
    rows=[]
    for i in [0,3]:
        # A necessary condition for one changed value is
        # |s-s'| <= sqrt(n)|mu-mu'| <= s+s'. Use exact integer comparisons.
        m=int(n[i])
        mu,sd,mu2,sd2=[int(round(v[i]*10)) for v in (a,sa,b,sb)]
        dmin=max(0,abs(mu-mu2)-1)
        dmax=abs(mu-mu2)+1
        smin=max(0,abs(sd-sd2)-1)
        smax=sd+sd2+1
        assert m*dmin**2>smax**2 or m*dmax**2<smin**2
        sign="above" if m*dmin**2>smax**2 else "below"
        q,W=(420,27000) if i==0 else (485.6,79000)
        u,v=common(m,a[i],sa[i],b[i],sb[i],q,W)
        # Least unrestricted root mean square distance, with exact and rounded summaries.
        rms=math.hypot((mu-mu2)/10,math.sqrt(1-1/m)*(sd-sd2)/10)
        rms_rounded=math.hypot(dmin/10,math.sqrt(1-1/m)*smin/10)
        aligned=b[i]+(u-a[i])*sb[i]/sa[i]
        assert np.isclose(rms,np.sqrt(np.mean((u-aligned)**2)))
        assert np.isclose(np.std(aligned,ddof=1),sb[i])
        forced=max(0,2-int(N[i]-m))
        rows.append(dict(arm=arms[i],n=m,allocated=N[i],mean_gap_low=dmin/10,mean_gap_high=dmax/10,
            scaled_gap_low=np.sqrt(m)*dmin/10,scaled_gap_high=np.sqrt(m)*dmax/10,
            sd_gap_low=smin/10,sd_sum_high=smax/10,violation=sign,changed=2,forced_overlapping_changes=forced,
            common_mean=q,common_ss=W,min_value=min(u.min(),v.min()),max_value=max(u.max(),v.max()),
            a_extra_low=u[-2],a_extra_high=u[-1],b_extra_low=v[-2],b_extra_high=v[-1],
            rms=rms,rms_min_rounded=rms_rounded))
    save(rows,"met_moments")
    # In arm 4, one additional baseline record must account for the difference.
    # Allow half a metre for "483" in the second report and 0.05 for "483.0".
    assert int(N[-1])==19 and int(n[-1])==18 and x[-1]==483 and sx[-1]==85.6
    sd_low=F(8555,100)
    sd_high=F(8565,100)
    delta=F(55,100)
    resid=18*sd_low**2-17*sd_high**2-18*19*delta**2
    assert resid>0
    save([dict(arm=arms[-1],maximum_permitted_mean_gap=float(delta),
             necessary_mean_gap=math.sqrt(float((resid+18*19*delta**2)/(18*19))),
             maximum_full_sd=math.sqrt(float(sd_low**2-resid/18)),
             minimum_full_sd=float(sd_low),ss_deficit=float(resid))],"met_baseline")

def alternatives(N,n,x,sx,a,sa,b,sb):
    sums=[]
    limits=[]
    rhos=[]
    for label,y,sy in [('primary',a,sa),('secondary',b,sb)]:
        k=N-n
        radius=sx*np.sqrt((N-1)*k/(n*N))
        A=((n-1)*sx**2).sum()
        B=((n-1)*sx*sy).sum()
        C=((n-1)*sy**2).sum()
        assert A*C>B**2
        df=n.sum()-5
        for c,w0 in contrasts.items():
            w=np.array(w0)
            outcome=w@y
            baseline=w@x
            diff=w@(y-x)
            # If n values are a subset of the full baseline, the centered
            # sum of squares limits the unreported mean of that subset.
            g=np.abs(w)@radius
            # Mean change when the missing outcomes are bounded in metres.
            def total(miss):return w@((y*n+k*miss)/N-x)
            lo=total(np.where(w<0,800.,0.))
            hi=total(np.where(w>0,800.,0.))
            assert np.isclose(total(y),diff)
            r=abs(diff)/(np.abs(w)@(k/N))
            assert np.isclose(total(y-np.sign(w*diff)*r),0,atol=1.e-8)
            # Separate sensitivity condition for equal missing values in all arms.
            equal=[total(m) for m in (0,800)]
            sums.append(dict(source=label,contrast=c,baseline=baseline,followup=outcome,
                marginal_change=diff,paired_min=diff-g,paired_max=diff+g,unobserved_0_800_low=lo,
                unobserved_0_800_high=hi,uniform_bias_radius=r,equal_missing_low=min(equal),
                equal_missing_high=max(equal)))
            # Hypothetical common participants with the printed baseline and follow-up
            # moments. This scenario ignores the inconsistent larger baseline set.
            se_min=np.linalg.norm(w*(sx-sy)/np.sqrt(n))
            se_max=np.linalg.norm(w*(sx+sy)/np.sqrt(n))
            denom=(2*w*w*sx*sy/n).sum()
            threshold=((w*w*(sx*sx+sy*sy)/n).sum()-(diff/stats.norm.ppf(.975))**2)/denom
            rhos.append(dict(source=label,contrast=c,se_min=se_min,se_max=se_max,normal_rho_cut=threshold,
                              t_min=abs(diff)/se_max,t_max=abs(diff)/se_min))
            R=B/A
            coeff=(w*w/n).sum()+baseline**2/A
            points=[-R,R]
            if outcome:points.append(baseline*C/(A*outcome))
            if baseline:points.append(outcome/baseline)
            def value(t):
                d=outcome-baseline*t
                return d/math.sqrt((C-A*t**2)*coeff/df)
            vals=np.array([value(t) for t in points if abs(t)<=R])
            limits.append(dict(source=label,contrast=c,max_abs_slope=R,minimum=outcome-R*abs(baseline),
                    maximum=outcome+R*abs(baseline),t_min=vals.min(),t_max=vals.max(),
                    p_low=2*stats.t.sf(max(abs(vals)),df),p_high=2*stats.t.sf(min(abs(vals)),df),
                    within_xx=A,within_yy=C,max_abs_xy=B,df=df))
    save(sums,"met_contrast")
    save(limits,"met_ancova")
    save(rhos,"met_variance")

def clinical(N,arr):
    rows=[]
    for i,desc in [(1,"class_improved"),(27,"hospitalized"),(29,"death")]:
        p=arr[i]
        assert [x["title"] for x in p["groups"]]==arms
        assert p["paramType"]=="COUNT_OF_PARTICIPANTS"
        cls=p["classes"][0]
        if i==1:assert cls["categories"][1]["title"].startswith("Improved")
        events=cls["categories"][int(i==1)]["measurements"]
        assert [x["groupId"] for x in events]==[q["id"] for q in p["groups"]]
        cases=np.array([int(t['value']) for t in events])
        n=np.array([int(t['value']) for t in p['denoms'][0]['counts']])
        assert (n<=N).all()
        def stats2(x,n,j,k):
            a,c=x[j].sum(),x[k].sum()
            b,d=n[j].sum()-a,n[k].sum()-c
            table=[[a,b],[c,d]]
            q=stats.fisher_exact(table).pvalue
            return a,c,a/(a+b)-c/(c+d),q
        for g,j,k in [('drug_main',[0,2],[1,3]),('activity_main',[0,3],[1,2]),('joint_control',[0],[1]),
                      ('drug_control',[2],[1]),('activity_control',[3],[1])]:
            u,v,d,p=stats2(cases,n,j,k)
            changes=[]
            for more in product(*(range(y+1) for y in N-n)):
                changes.append(stats2(cases+np.array(more),N,j,k)[2:])
            x,q=np.array(changes).T
            rows.append(dict(group=desc,contrast=g,active_events=u,active_n=n[j].sum(),
                    control_events=v,control_n=n[k].sum(),difference=d,fisher=p,
                    full_low=x.min(),full_high=x.max(),fisher_min=q.min(),fisher_max=q.max()))
    save(rows,"met_clinical")

def run():
    N,n,x,sx,a,sa,b,sb,outcomes=parse()
    discrepancy(N,n,x,sx,a,sa,b,sb)
    alternatives(N,n,x,sx,a,sa,b,sb)
    clinical(N,outcomes)

if __name__=="__main__":run()
