"""Cross-check trial arms, event definitions and follow-up constraints."""
from common import np,pd,stats,save
from geo import grab
from safety import d,q,n,y,fitpredict
from bleed_exposure import exposures,PG
from scipy.special import ndtr
from scipy.stats import qmc,norm
import hashlib,pypdf,json,re

ema="https://www.ema.europa.eu/en/documents/variation-report/winrevair-vr-0000278021-epar-assessment-report_en.pdf"
studies=["03496207","04576988","04896008","04811092"]

def records():
    rows=[];fc=[]
    for trial,k in zip(d.trial,studies):
        url="https://clinicaltrials.gov/api/v2/studies/NCT"+k
        p=grab(url,"NCT"+k+".json")
        j=json.loads(p.read_bytes())
        dt=j['protocolSection']['statusModule']['lastUpdatePostDateStruct']['date']
        c=j['resultsSection']['baselineCharacteristicsModule']
        ev=j['resultsSection']['adverseEventsModule']
        if trial in ('STELLAR','HYPERION'):
            cl=next(r for r in c["measures"] if "WHO" in r['title'])
            for label in cl['classes']:
                for cat in label['categories']:
                    if "III" in cat.get('title',label.get('title','')):
                        fc.append(tuple(int(t['value']) for t in cat['measurements']))
        for key in ["seriousEvents","otherEvents"]:
            for name in ('Epistaxis','Telangiectasia'):
                items=[z for z in ev[key] if z['term']==name]
                if not items:continue
                for item in items[0]['stats']:
                    idx=int(item['groupId'][2:])
                    if trial=="PULSAR" and idx>2:continue
                    rows.append(dict(trial=trial,identifier='NCT'+k,revision=dt,term=name,type=key,
                                  group=idx,n=item['numAtRisk'],cases=item['numAffected'],
                                  episodes=item.get('numEvents',None)))
    assert fc==[(84,82,166),(124,128,252)]
    r=pd.DataFrame(rows)
    save(r,"safety_records")
    t=r[(r.trial=="STELLAR")&(r.group%2==0)]
    def val(what,kind):
        z=t[t.term==what].groupby("group")[kind].sum()
        return list(z)
    assert val("Epistaxis","episodes")==[24,37]
    assert val("Telangiectasia","episodes")==[21,16]
    assert val("Epistaxis","cases")==[20,26] and val("Telangiectasia","cases")==[17,12]
    # The late serious epistaxis can occur in a person with a nonserious event.
    close=[]
    for endpoint,total,early,later in [("epistaxis",36,20,(25,26)),("telangiectasia",27,17,(12,))]:
        for late in later:
            common=early+late-total
            assert 0<=common<=min(early,late)
            for missing_early in range(6):
                a=early-missing_early
                if a<common:continue
                b=158-a
                r=common/a
                t=(late-common)/b
                close.append(dict(terminal=endpoint,both_periods=common,early=early,late=late,early_not_retained=missing_early,
                         early_retained=a,other_retained=b,first_late=late-common,risk_early=r,risk_other=t,RR=r/t,
                         AUC_binary=.5*(1+common/late-(a-common)/(158-late))))
    save(close,"safety_recurrence")
    print(pd.DataFrame(close).groupby("terminal")[["both_periods","RR","AUC_binary"]].agg(["min","max"]).round(5).to_string())

def ema_check():
    f=grab(ema,"EMA-Winrevair-278021.pdf")
    assert hashlib.file_digest(f.open('rb'),'sha256').hexdigest()=="481636d7d3374cc8c10ca7e7c683260d2cb25ee7a592eb44d699d534145d4d99"
    r=pypdf.PdfReader(f)
    items={52:["14.6 (0.3 - 30.4)","15.0 (6.98)","434.5 days"],
           63:["11 also had events of epistaxis","Serious AEOI bleeding events were reported for 6 participants in each group"],
           64:["6 also had events of epistaxis","All participants in the sotatercept group with the AEOI thrombocytopenia"],
           73:["Epistaxis 32 (48.5) 7 (11.3) 7 (35.0) 1 (4.2)"],
           76:["9 (13.6) 0 (0.0) 4 (20.0) 1 (4.2)","17 (25.8) 2 (3.2) 5 (25.0) 1 (4.2)"],
           77:["10 (15.2) 6 (9.7) 3 (15.0) 3 (12.5)"],
           80:["Epistaxis 19 (51.4) 4 (12.1) 20 (41.7) 4 (7.5)","37 33 48 53"],
           83:["8 (21.6) 0 (0.0) 5 (10.4) 1 (1.9)","11 (29.7) 0 (0.0) 11 (22.9) 3 (5.7)"],
           84:["7 (18.9) 4 (12.1) 6 (12.5) 5 (9.4)"],
           85:["24.5% vs 16.3%","0% vs 2.7%"],
           91:["49.2% vs. 33.3%","18.5% vs. 4.8%","22.6% vs 16.3%"]}
    for page,checks in items.items():
        text=re.sub(r'[\s-]+','',r.pages[page-1].extract_text()).lower()
        for v in checks:assert re.sub(r'[\s-]+','',v).lower() in text,(page,v)
    # Independent reading of the embedded Tables 39 and 40, PDF page 85.
    arm=np.array([[21,27,65,59],[53,49,33,37]])
    assert np.all(arm[:,:2]+arm[:,2:]==86)
    assert np.isclose(13/53*100,24.5,atol=.05)
    assert np.isclose(12/53*100,22.6,atol=.05)
    assert np.isclose(32/65*100,49.2,atol=.05) and np.isclose(7/21*100,33.3,atol=.05)
    # Bounds given the arm count and the thrombocytopenia subset.
    rows=[]
    for i in range(6,40):
        involved=i/53;other=(39-i)/33
        assert 0<=other<=1 and i<=53-7
        rows.append(dict(epi_infusion=i,n_infusion=53,epi_other=39-i,n_other=33,rate=involved,
                         difference=involved-other,rate_other=other))
    save(rows,"safety_zenith")
    # Day limits use the largest number of days in a month and allow
    # half the rounding unit. The added window is a sensitivity scenario.
    a=9/74
    lam=-np.log1p(-a)/168
    x=[]
    for add in [0,56]:
        days=(15+.05)*31+add
        cap=(30.4+.05)*31+add
        avg=-np.expm1(-lam*days)
        withmed=1-.5*(np.exp(-lam*435)+np.exp(-lam*cap))
        target=39/86
        need=-np.expm1(np.log1p(-target)*168/days)
        lo=stats.beta.ppf(.025,9,66)
        hi=stats.beta.ppf(.975,10,65)
        x.append(dict(extra=add,mean_cap=days,cap=cap,bound_mean=avg,bound_median=withmed,
                zenith=target,pulsar=a,needed_minimum_risk=need,lo=lo,hi=hi))
    save(x,"safety_horizon")
    print(pd.DataFrame(x).round(5).to_string(index=False))

def compare():
    # Reported 17 percent refers to both randomized arms. If rounding is
    # to the nearest percent, between 53 and 55 of 320 had infusion.
    possible=[k for k in range(321) if 33*320<=200*k<35*320]
    assert possible==[53,54,55]
    noise=norm.ppf(qmc.Sobol(6,scramble=True,seed=764).random_base2(13))
    z=ndtr((noise[:,0,None]+noise[:,1:])/np.sqrt(2))
    t=d.days.values
    u0=d.fc34.values
    baseline=d.infusion.values
    f=np.array([35/74,84/163,1.,124/160])
    m,_=exposures()
    models=[]
    for k in [-2,-1,*range(56)]:
        v=baseline if k==-2 else np.array([29/74,65/163,53/86,.17 if k==-1 else k/160])
        u=u0 if k==-2 else f
        m2,i=exposures_for_classes(u)
        assert np.allclose(m,m2,atol=1e-10)
        scores=np.zeros((4,len(z)))
        for j in range(4):
            scores[j]=((z[:,0]>1-u[j])*1.+(z[:,1]>1-v[j])+(z[:,2]>.5)+z[:,3]+z[:,4])/5
        a=m[:,None]*2*scores**2/(.25+scores**2)
        b=t*(1+u+v)
        forecasts=[]
        for name,val in [("Independent",i[:,None]),("time and two margins",b[:,None]),("copula",a)]:
            preds=[]
            for h in range(4):
                x=val
                if name=="Independent" and h!=1:
                    x=val*(1+v[:,None]*(PG-1))
                fitted,beta=fitpredict(x,np.arange(4)!=h)
                preds.append(fitted[h])
                if k==-1 and h==1 and name=="copula":
                    pr=-np.expm1(-beta*x[h])
                    indicator=z[:,1]>1-v[h]
                    for s in (False,True):
                        obs=16/65 if s else 20/98
                        forecasts.append(dict(arm="STELLAR",infusion=s,observed=obs,estimate=pr[indicator==s].mean()))
            models.append(dict(scenario=k,hyperion_infusion=v[-1],method=name,MAE_pp=100*np.abs(q-preds).mean(),
                                **dict(zip(d.trial,preds))))
        if forecasts:save(forecasts,"safety_stellar_fold")
    r=pd.DataFrame(models)
    save(r,"safety_updates")
    old=pd.read_csv("results/safety_comparison.csv")
    assert np.max(abs(r[r.scenario==-2].MAE_pp.values-old.set_index('model').loc[['Independent','time and two margins','Copula'],'MAE_pp'].values))<1e-5
    print(r.iloc[:6].round(5).to_string(index=False))
    print(r[r.scenario>=0].groupby("method").MAE_pp.agg(["min","max"]))

def exposures_for_classes(u):
    return exposures(classes=u)

if __name__=="__main__":
    records()
    ema_check()
    compare()
