"""Apply the registered-record rules, including the review of time intervals."""
from trial_catalog import catalog,record
from common import np,pd,save
from fractions import Fraction as F

# Scope and reason refer to the displayed results, not to the quality of a trial.
review={
"02021292":("CTEPH","Geometric percentage at week 16"),
"02070991":("left heart","Geometric percentage at week 12"),
"02234141":("PAH","Primary. Death in the complete participant table at week 24"),
"02279160":("PAH","Geometric means. Ratio in the adjusted analysis"),
"02290613":("early disease","No absolute change in PVR in posted outcomes"),
"02304705":("left heart","No numeric PVR change at 90 days"),
"02554903":("left heart","Ratio of PVR values"),
"02558231":("PAH","Geometric ratio. Safety period up to 42 months"),
"02664558":("PAH","Mean change. Seven months of safety data for a week 24 endpoint"),
"02885636":("left heart","Acute test"),
"02927366":("PAH","Ratio to baseline in the classes despite the units in the heading"),
"02951130":("neonatal","No adult population"),
"03273257":("CTEPH","Percentage of baseline"),
"03496207":("PAH","Separate. Mean change with sotatercept"),
"03541603":("left heart","Six weeks"),
"03554291":("PAH","No absolute change in PVR in posted outcomes"),
"03904693":("PAH","Geometric ratio with more than one active comparison"),
"03942211":("sarcoidosis","Percentage of baseline"),
"04456998":("PAH","Primary. Adjusted means with safety data through week 28"),
"04576988":("PAH","Separate. Median change with sotatercept"),
"04712669":("PAH","Percentage change during the randomized period"),
"04732221":("PAH","Percentage change in the base period"),
"04896008":("PAH","Median at week 24. Deaths over longer follow-up"),
"04945460":("left heart","Separate. Medians in the placebo-controlled period"),
"05128929":("PH including ILD","Two methods at two visits. No paired difference in the record"),
"05135000":("PAH","Mean change. Follow-up exceeds the limit of 28 extra days"),
"05339087":("early disease","Incipient disease. Follow-up at 30 days with a tolerance of 14 days"),
"05737940":("left heart","Geometric ratio"),
"05975905":("PAH","Medians. Death period includes changes of treatment"),
}

# Id, outcome position, first/only control, number of groups, outcome unit,
# week, length of study period as adjudicated from the group descriptions.
keep=[
("02234141",0,3,4,"mean",24,"matched"),
("04456998",0,0,2,"adjusted",24,"matched"),
("03496207",0,0,3,"mean",24,"matched"),
("04576988",4,1,2,"median",24,"matched"),
("02664558",0,1,2,"mean",24,"longer"),
("05135000",0,1,2,"mean",25,"longer"),
("04712669",0,2,3,"percent",24,"matched"),
("04732221",0,0,4,"percent",12,"matched"),
("02279160",0,1,2,"ratio",22,"matched"),
("04896008",8,1,2,"median",24,"longer"),
("04945460",0,2,3,"median",24,"matched"),
("05339087",0,1,2,"mean WU",24,"longer"),
]
def counts(code,group_count,events,flow):
    if code=="02234141":
        h=flow['periods'][0]
        assert h['title']=='Treatment Period (24 Weeks)'
        data=[[int(v['numSubjects']) for v in m['achievements'][:group_count]] for m in h['milestones'][:2]]
        n,completed=map(np.array,data)
        causes={m['type']:np.array([int(v['numSubjects']) for v in m['reasons'][:group_count]]) for m in h['dropWithdraws']}
        assert np.array_equal(n,completed+sum(causes.values()))
        return n,causes['Death'],'flow'
    g=events['eventGroups'][:group_count]
    return (np.asarray([v['deathsNumAtRisk'] for v in g]),np.asarray([v['deathsNumAffected'] for v in g]),'all-cause safety')

def screened():
    c=catalog()
    d=c[c.screen=='Review'].copy()
    assert set(d.study)=={'NCT'+k for k in review}
    d["population"]=[review[k[3:]][0] for k in d.study]
    d["decision"]=[review[k[3:]][1] for k in d.study]
    values=[];picked=[]
    for code,j,i,h,kind,weeks,time in keep:
        p,r=record("NCT"+code)
        a=r['outcomeMeasuresModule']['outcomeMeasures'][j]
        e=r['adverseEventsModule'];f=r['participantFlowModule']
        n,k,method=counts(code,h,e,f)
        vals=[F(u['value']) for u in a['classes'][0]['categories'][0]['measurements']]
        pv=[int(u['value']) for u in a['denoms'][0]['counts']]
        assert len(n)==len(k)==len(vals)==len(pv)==h
        for num in range(h):
            values.append(dict(study='NCT'+code,group=num+1,reference=int(i==num),kind=kind,
                method=method,week=weeks,n=int(n[num]),deaths=int(k[num]),n_pvr=pv[num],pvr=float(vals[num]),
                time=time,review=review[code][0]))
        active=np.arange(h)!=i
        n1=int(n[active].sum())
        if kind=='ratio':
            # 0.742 is the adjusted geometric ratio. Arm levels are not changes.
            dx=F(a['analyses'][0]['paramValue'])-1
        else:
            dx=sum(v*int(n[m]) for m,v in enumerate(vals) if m!=i)/n1-vals[i]
            if kind=='percent':dx/=100
            if kind=='mean WU':dx*=80
        picked.append(dict(study='NCT'+code,n0=int(n[i]),n1=n1,y0=int(k[i]),y1=int(k[active].sum()),
            trial_unit=kind,dx=str(dx),difference=float(dx),death_source=method,time=time,
            population=review[code][0],week=weeks))
    return d,pd.DataFrame(values),pd.DataFrame(picked)
if __name__=="__main__":
    d,v,p=screened()
    print(p[['study','n0','n1','y0','y1','trial_unit','difference']].to_string(index=False))
    save(d,'trial_screen');save(v,'trial_external_arms');save(p,'trial_external')

