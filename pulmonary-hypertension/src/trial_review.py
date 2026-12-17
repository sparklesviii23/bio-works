"""Checks of arm annotations in Tables S2, S3 and S4 of PMC8556931."""
from common import np,pd,stats,save
from geo import grab
import re,zipfile,xml.etree.ElementTree as ET
from scipy.optimize import minimize_scalar,brentq

def table(loc):
    return [" ".join("".join(c.itertext()).split()) for c in loc]

def publication(pmc):
    return ET.parse(grab(f"https://pmc-oa-opendata.s3.amazonaws.com/PMC{pmc}.1/PMC{pmc}.1.xml"))

def pmid(x):
    return int(x.findtext('.//pub-id[@pub-id-type="pmid"]'))

def data():
    xml=publication(8556931)
    url="https://pmc-oa-opendata.s3.amazonaws.com/PMC8556931.1/13643_2021_1816_MOESM1_ESM.docx"
    with zipfile.ZipFile(grab(url)) as file:
        doc=ET.fromstring(file.read('word/document.xml'))
    tabs=[ [table(tr.findall("{*}tc")) for tr in tb.findall("{*}tr")] for tb in doc.findall(".//{*}tbl")]
    a,b,end=tabs[1:4]
    assert len(a)==len(b)==54
    rows=[]
    def f(x): return float(x) if x not in ("","-") else np.nan
    for i in range(2,len(a)):
        assert a[i][0]==b[i][0]
        if a[i][1]:
            label=a[i][1]; arm=0
        j=int(a[i][0])
        n=int(a[i][7])
        fem=re.fullmatch(r'(\d+) \(([\d.]+)\)',a[i][10])
        fc=np.array([f(t) for t in a[i][-4:]])
        rows.append(dict(study=j,source=pmid(xml.find(f".//ref-list/ref[@id='CR{j+10}']")),
                         label=label,arm=arm,n=n,duration=a[i][8],age=f(a[i][9]),
                         female=int(fem[1]),female_pct=float(fem[2]),FCn=fc.sum(),
                         FC34=fc[2:].sum(),FC3=fc[2],FC4=fc[3],
                         mPAP=f(b[i][3]),PVR=f(b[i][4]),RAP=f(b[i][5]),CI=f(b[i][6]),
                         Y1=f(b[i][7]),SE1=f(b[i][8]),
                         Y2=f(b[i][9]),Y3=f(b[i][10]),Y4=f(b[i][11]),Y5=f(b[i][12])))
        arm+=1
    d=pd.DataFrame(rows)
    d["total_below_cause"]=(d.Y3<d.Y5).where(d.Y5.notna()&d.Y3.notna())
    counts=[]
    for j in range(1,6):
        name=f'Y{j}'
        e=d.dropna(subset=[name])
        z=end[2*j+1]
        g=d[d.study.isin(e.study)]
        counts.append(dict(name=name,reported_studies=int(z[0]),reported_people=int(z[8]),reported_events=f(z[7]),studies=e.study.nunique(),arms=len(e),people=e.n.sum(),
                          events=e[name].sum() if j>1 else np.nan,
                          people_in_studies=g.n.sum(),missing_in_studies=len(g)-len(e)))
    return d,pd.DataFrame(counts)

def weighted(d,y='Y2',x='PVR',adj=(),method='REML',cc='zero',empirical=False):
    a=d.dropna(subset=[y,x,*adj])
    k=a[y].to_numpy(); n=a.n.to_numpy()
    c=.5*((k==0)|(k==n)) if cc=='zero' else (.5 if cc=='all' else 0)
    if y=='Y1':
        a=a.dropna(subset=['SE1'])
        z=a.Y1.to_numpy()
        v=a.SE1.to_numpy()**2
    else:
        z=np.log((k+c)/(n-k+c))
        v=1/(k+c)+1/(n-k+c)
    X=np.column_stack([np.ones(len(a)),a[x].to_numpy(),*[a[col].to_numpy() for col in adj]])
    df=len(a)-X.shape[1]
    if df<=0 or np.linalg.matrix_rank(X)!=X.shape[1]:
        raise ValueError('Insufficient rank')
    def at(t):
        w=1/(v+t); q=X.T*w
        K=q@X;G=np.linalg.inv(K)
        b=G@(q@z); r=z-X@b
        return w,G,b,r,(w*r)@r,np.linalg.slogdet(K)[1]
    w,G,b,r,Q,_=at(0.)
    dl=max(0,(Q-df)/(w.sum()-np.trace(G@((X.T*w**2)@X))))
    if method=='FE':
        t=0
    elif method=='DL':
        t=dl
    elif method=='PM':
        t=0. if Q<=df else brentq(lambda p:at(p)[4]-df,0.,1e6)
    else:
        def target(t):
            w,_,_,_,q,lk=at(t)
            return q-np.log(w).sum()+(lk if method=='REML' else 0.)
        best=minimize_scalar(target,bounds=(0, max(10,4*np.var(z))),method="bounded",options={"xatol":1e-13})
        t=best.x if target(best.x)<target(0)-1e-12 else 0.
    w,G,b,r,Q,logdet=at(t)
    se=np.sqrt(G[1,1])
    if empirical:
        score=pd.DataFrame(X.T*(w*r)).T.groupby(a.study.to_numpy()).sum().to_numpy()
        s=score.shape[0]
        se=np.sqrt((G@score.T@score@G)[1,1]*s/(s-1)*(len(a)-1)/df)
        p=stats.t.sf(abs(b[1]/se),s-1)*2
    else:
        p=stats.norm.sf(abs(b[1]/se))*2
    return dict(arms=len(a),studies=a.study.nunique(),n=a.n.sum(),events=sum(k) if y!='Y1' else np.nan,intercept=b[0],slope=b[1],se=se,p=p,tau2=t)


def mortality(d):
    doc=publication(9639175)
    rev=doc.findall('.//table-wrap')[0].findall('.//tr')[2:]
    published={}
    for row in rev:
        a=table(row)
        key=int(re.search(r'\[(\d+)\]',a[0])[1])
        ref=doc.findall(".//ref-list/ref")[key-1]
        assert int(ref.findtext("label"))==key
        if key==25:continue # Three groups in the death cell. No link in S2.
        u,v=[int(re.search(r'n=(\d+)',x)[1]) for x in a[-2:]]
        published[pmid(ref)]=(int(a[2]),v,u)
    ext=[]
    for j,g in d.groupby('study'):
        ref=int(g.source.iloc[0])
        if ref not in published:continue
        n,y0,y1=published[ref]
        # S2 orders the active comparator first for SERAPH.
        if j==10:assert "Wilkins" in g.label.iloc[0]
        record=dict(study=j,source=ref,arms=len(g),S2_n=g.n.sum(),review_n=n,
                    reference_first=y0,reference_other=y1)
        for t in ['Y3','Y4','Y5']:
            one=float(g[t].iloc[0]);two=g[t].iloc[1:].sum(min_count=len(g)-1)
            record[t+'_first']=one;record[t+'_other']=two
            record[t+'_match']=(one==y0 and two==y1) if np.isfinite(one+two) else np.nan
        ext.append(record)
    return pd.DataFrame(ext)

def model_sensitivity(d):
    d=d.copy()
    d['fc']=d.FC34/d.FCn
    d['fc_n']=d.FC34/d.n
    d['female_fraction']=d.female/d.n
    # Alternative reconstructions. The covariate choices follow inspection of the tables.
    # No individual treatment effect follows from these regressions.
    adj=['age','female_pct','fc']
    rows=[]
    for y in ['Y2','Y3','Y4','Y5']:
        for x in ('mPAP','PVR','RAP','CI','Y1'):
            for tag,omit in [('available',[]),('figure exclusions',[6,7,10]),('drop subgroup',[13])]:
                q=d[~d.study.isin(omit)]
                for label,a in [('age, printed female %, III+IV / known',adj),
                                ('age, female/n, III+IV / n',['age','female_fraction','fc_n']),
                                ('no covariates',[])]:
                    for emp in (False,True):
                        try:fit=weighted(q,y=y,x=x,adj=a,empirical=emp)
                        except ValueError: continue
                        rows.append(dict(y=y,x=x,selection=tag,covariates=label,
                                     variance='cluster CR1' if emp else 'model',**fit))
    return pd.DataFrame(rows)

def main():
    d,c=data()
    assert d['total_below_cause'].notna().sum()==26 and d.total_below_cause.sum()==8
    assert (c.iloc[1:].events==c.iloc[1:].reported_events).all()
    assert d.n.sum()==3438 and d.source.nunique()==21
    ext=mortality(d)
    m=model_sensitivity(d)
    save(d,'trial_arms')
    save(c,'trial_totals')
    save(ext,'trial_deaths')
    save(m,'trial_sensitivity')
    print(ext[['study','S2_n','review_n','Y3_match','Y4_match','Y5_match']].to_string(index=False))
if __name__=="__main__":
    main()

