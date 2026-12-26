"""Reanalysis of published aggregate oxygenation data with denominator checks."""
from common import np,pd,stats,save
from geo import grab
import re,html,zipfile,hashlib
import xml.etree.ElementTree as ET
from pathlib import Path
import itertools

source='https://pmc-oa-opendata.s3.amazonaws.com/PMC12519707.1/'
maron='https://pmc-oa-opendata.s3.amazonaws.com/PMC9053004.1/'
wax='https://trea.com/information/treatment-for-interstitial-lung-disease/patentgrant/ab9920e6-3077-4a58-bbed-981460cc0a59'

# Numeric observations transcribed from the two forest plots.
FIRST=[
  ('Stolz',2008,'COPD',60.7,7.5,20,65.7,10.9,10,-.56,-1.33,.22,5.0),
  ('Valerio',2009,'COPD',61,8,16,55,12,16,.57,-.14,1.28,6.0),
  ('Blanco',2013,'COPD',64.5,12.2,24,63,19.26,25,.09,-.47,.65,9.5),
  ('Vitulo',2016,'COPD',69.03,7.84,18,70.24,15.29,10,-.11,-.88,.67,5.0),
  ('Maron',2022,'COPD',94,1.56,28,94.7,2.47,14,-.36,-1.01,.29,7.2),
  ('Nathan',2019,'ILD',67.5,12.6,32,64.7,24.1,37,.14,-.33,.61,13.1),
  ('Waxman',2021,'ILD',94.5,4.35,163,94.5,4.22,163,0.,-.22,.22,54.3)]
CHANGE=[
  ('Blanco',2013,'COPD',2.4,5.7,24,3.8,7.1,25,-.21,-.78,.35,16.8),
  ('Goudie',2014,'COPD',-.91,1.6,56,-.7,2,57,-.12,-.48,.25,38.7),
  ('Vitulo',2016,'COPD',-4.33,13.9,15,-4.16,21.13,10,-.01,-.81,.79,8.3),
  ('Corte',2014,'ILD',-.76,4,25,-.57,3.9,14,-.05,-.70,.61,12.4),
  ('Nathan',2019,'ILD',-.5,21,33,-10.4,24.9,38,.42,-.05,.89,23.8)]
cols='study year group mt st nt mc sc nc reported low high percent'.split()


def texts(t):return ' '.join(''.join(t.itertext()).split())


def check():
    for k,h in enumerate(['65c646c2b44bb0bd43a0314039d689d615c7a7334a2f1acad723aa43ceb458d1',
                          'fac21abc8d8463e8479c7d98e24561ce6dcb3ac5e981474e9a04eaffbf139d21'],1):
        p=grab(source+'bmjresp-12-1-g00'+str(k)+'.jpg')
        assert hashlib.file_digest(p.open('rb'),'sha256').hexdigest()==h
    p=ET.parse(grab(source+'PMC12519707.1.xml'))
    t=[texts(r) for r in p.findall('.//table-wrap')[0].iter('tr')]
    Ns=[int(re.findall(r'(?:Intervention|Placebo)(\d+)',r)[0]) for r in t[1:]]
    assert len(Ns)==18 and sum(Ns)==827 and Ns[-2:]==[15,9]
    # The source reports randomized counts and available subsets separately.
    t=ET.parse(grab(maron+'PMC9053004.1.xml'))
    assert 'N = 42' in texts(t.getroot())
    W='{http://schemas.openxmlformats.org/wordprocessingml/2006/main}'
    p=grab(maron+'PUL2-12-e12043-s002.docx')
    with zipfile.ZipFile(p) as z:
        doc=ET.fromstring(z.read('word/document.xml'))
    def table(t):
        return [[''.join(k.text or '' for k in c.iter(W+'t')).strip() for c in r.iter(W+'tc')] for r in t.iter(W+'tr')]
    tables=[table(w) for w in doc.iter(W+'tbl')]
    a=[t for t in tables if any('SaO2 (%)' in row for row in t)]
    baseline=next(row for row in a[0] if 'SaO2 (%)' in row)
    change=next(t for t in tables if 'SaO2 from baseline at 12 mo' in t[0][0])
    assert [change[1][k] for k in (1,4)]==['7','15']
    assert baseline[1:5]==['14','95 [93–96]','28','94 [93–95]']
    raw=grab(wax,'US11730710-Table11.source').read_text()
    content=' '.join(html.unescape(re.sub('<[^>]+>',' ',raw)).split())
    assert 'Week 16 Pre-walk SpO 2 (%) n 130 122 Mean (SD) 94.5 (4.35) 94.5 (4.22)' in content
    out=[]
    for arm,j,n1,n2,n3 in [('treatment',3,28,15,15),('placebo',1,14,9,7)]:
        n=int(baseline[j])
        assert n==n1
        med,q1,q3=map(int,re.findall(r'\d+',baseline[j+1]))
        av=(med+q1+q3)/3
        sd=(q3-q1)/(2*stats.norm.ppf((.75*n-.125)/(n+.25)))
        k=3 if j==3 else 6
        m,s,N=FIRST[4][k:k+3]
        assert round(av,1)==m and round(sd,2)==s and n==N
        out.append(dict(study='Maron',arm=arm,randomized=n,review_table=n2,review_figure=N,week52_change=n3,baseline_estimated_mean=av,baseline_estimated_sd=sd,plot_mean=m,plot_sd=s))
    for arm,n,sd in [('treatment',130,4.35),('placebo',122,4.22)]:
        out.append(dict(study='Waxman',arm=arm,randomized=163,review_table=163,review_figure=163,week16_prewalk=n,plot_mean=94.5,plot_sd=sd))
    save(out,'oxygen_source_check')


def effects(df):
    t=df.copy()
    n=t.nt+t.nc
    pooled=np.sqrt(((t.nt-1)*t.st**2+(t.nc-1)*t.sc**2)/(n-2))
    t['g']=(1-3/(4*n-9))*(t.mt-t.mc)/pooled
    t['variance']=n/(t.nt*t.nc)+t.g**2/(2*(n-3.94))
    t['computed_low']=t.g-1.96*np.sqrt(t.variance)
    t['computed_high']=t.g+1.96*np.sqrt(t.variance)
    return t


def pool(t):
    x=t.g.to_numpy()
    v=t.variance.to_numpy()
    k=len(v)
    w=1/v
    mu=np.average(x,weights=w)
    Q=w@((x-mu)**2)
    tau=max(0,(Q-(k-1))/(w.sum()-w@w/w.sum()))
    I2=max(0.,1-(k-1)/Q) if Q else 0.
    z=1/(v+tau)
    m=np.average(x,weights=z)
    se=1/np.sqrt(z.sum())
    # Modified Hartung-Knapp with the variance floor and Student quantile.
    qadj=max(1,z@((x-m)**2)/(k-1))
    u=stats.t.isf(.025,k-1)*se*np.sqrt(qadj)
    result=dict(k=k,N=int((t.nt+t.nc).sum()),g=m,Q=Q,tau2=tau,I2=I2,se=se,lower=m-1.96*se,upper=m+1.96*se,p=2*stats.norm.sf(abs(m)/se),modified_lower=m-u,modified_upper=m+u,max_weight=max(z)/z.sum())
    return result,z/z.sum()


def trim():
    """Equal-size subset comparison. No assumption of equal prognosis in either arm."""
    from fractions import Fraction as F
    from math import ceil
    from scipy.optimize import milp,LinearConstraint,Bounds
    def support(n):
        return range(ceil(F('94.45')*n),ceil(F('94.55')*n))
    def sq(n,s):
        x,r=divmod(s,n)
        return (n-r)*x*x+r*(x+1)**2
    def upper_trim(s):
        for t in range(8*74,8*95):
            h=s-t-58*95-100
            assert h>=63*95
            val=74**2+sq(7,t-74)+58*95**2+sq(63,h)+100**2
            if val-F(s*s,130)<129*F('4.355')**2:return t
        raise AssertionError('no bound')
    def find(n,total,minvalue,sd,kind):
        values=np.arange(minvalue,101)
        rows=[np.ones_like(values),values,values**2,values<95,values>95]
        ll=F(total**2,n)+F(n-1)*(F(sd)-F('.005'))**2
        hh=F(total**2,n)+F(n-1)*(F(sd)+F('.005'))**2
        lower=[n,total,ceil(ll),0,0]
        upper=[n,total,ceil(hh)-1,n//2-1,n//2-1]
        if kind=='low':
            rows.append(values==100);lower.append(8);upper.append(n)
        if kind=='high':
            rows.extend([values<88,values*(values<88)]);lower.extend([8,upper_trim(total)]);upper.extend([8,upper_trim(total)])
        L=np.zeros(len(values));L[0]=L[-1]=1
        sol=milp(c=np.zeros(len(values)),integrality=np.ones(len(values)),bounds=Bounds(L,n),constraints=LinearConstraint(np.array(rows,float),lower,upper))
        assert sol.success
        counts=sol.x.round().astype(int)
        x=np.repeat(values,counts)
        assert len(x)==n and sum(x)==total and min(x)==minvalue and max(x)==100
        assert np.median(x)==95 and ll<=int(x@x)<hh
        if kind=='low':assert sum(x[-8:])==800
        if kind=='high':assert sum(x[:8])==upper_trim(total)
        return x
    # Lower limit: retain all but the largest eight possible readings.
    # Upper limit: retain all but the smallest eight possible readings.
    s0=min(support(130));s1=max(support(130),key=lambda s:s-upper_trim(s))
    assert (s0,s1)==(12279,12291)
    data=[];wit=[]
    for bound,s,control in [('low',s0,max(support(122))),('high',s1,min(support(122)))]:
        a=find(130,s,74,'4.35',bound)
        b=find(122,control,78,'4.22','reference')
        t=a[:-8] if bound=='low' else a[8:]
        delta=F(int(sum(t)-sum(b)),122)
        data.append(dict(limit=bound,treated_total=s,control_total=control,omitted=int(sum(a)-sum(t)),remaining=len(t),difference_exact=str(delta),difference=float(delta),sd_treated=a.std(ddof=1),sd_control=b.std(ddof=1)))
        for group,v in [('treatment',a),('control',b)]:
            for j in np.unique(v):
                wit.append(dict(limit=bound,group=group,synthetic_value=int(j),frequency=int(sum(v==j))))
    save(data,'oxygen_trim')
    save(wit,'oxygen_trim_examples')
    # Hypothetical complete groups if all missing measurements were defined.
    rows=[]
    for l,h in [(0,100),(70,100),(85,100),(90,100)]:
        rows.append(dict(lower_limit=l,upper_limit=h,low=(8*94.5+33*l-41*h)/163,high=(8*94.5+33*h-41*l)/163))
    save(rows,'oxygen_missing')

def run():
    check()
    trim()
    out=[]
    studies=[]
    for endpoint,rows in [('end',FIRST),('change',CHANGE)]:
        data=effects(pd.DataFrame(rows,columns=cols))
        v,w=pool(data)
        data['endpoint']=endpoint
        data['calculated_percent']=100*w
        studies.append(data)
        assert np.allclose(data.g.round(2),data.reported)
        assert np.allclose(data.computed_low.round(2),data.low)
        assert np.allclose(data.computed_high.round(2),data.high)
        assert np.allclose(data.calculated_percent.round(1),data.percent)
        for nm,mask in [('reported',data.nt>0),('COPD',data.group=='COPD'),('ILD',data.group=='ILD')]:
            item=pool(data[mask])[0]
            out.append(dict(endpoint=endpoint,estimate=nm,**item))
        for study in data.study:
            item=pool(data[data.study.ne(study)])[0]
            out.append(dict(endpoint=endpoint,estimate='omit '+study,**item))
        if endpoint=='end':
            for removed,available in [(True,True),(False,True)]:
                q=data.copy()
                if removed:q=q[q.study.ne('Maron')].copy()
                if available:q.loc[q.study.eq('Waxman'),['nt','nc']]=[130,122]
                item=pool(effects(q))[0]
                out.append(dict(endpoint=endpoint,estimate='available Waxman'+(' omit Maron' if removed else ''),**item))
            item=pool(data[~data.study.isin(['Maron','Waxman'])])[0]
            out.append(dict(endpoint=endpoint,estimate='omit both',**item))
    d=pd.concat(studies)
    save(d,'oxygen_studies')
    save(out,'oxygen_pool')

if __name__=='__main__':run()
