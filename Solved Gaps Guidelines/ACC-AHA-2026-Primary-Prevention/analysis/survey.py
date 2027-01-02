"""Python 3 with numpy and pandas. Public CDC NHANES files. Local cache only."""
import pandas as pd, numpy as np, json,subprocess,tempfile,hashlib
from pathlib import Path
base=Path(__file__).resolve().parent
cache=Path(tempfile.gettempdir())/'cvd-public-nhanes'
cache.mkdir(exist_ok=True)
out={}
sources={}
def load(y,files):
    d=None
    for v in files.split():
        name=v+('_I' if y==2015 else '_H')+'.xpt'
        u=f'https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/{y}/DataFiles/{name}'
        f=cache/name
        if not f.exists(): subprocess.run(['curl','-fsSL','--retry','3',u,'-o',str(f)],check=True)
        sources[u]=hashlib.sha256(f.read_bytes()).hexdigest()
        a=pd.read_sas(f).set_index('SEQN',verify_integrity=True)
        d=a if d is None else d.join(a,rsuffix='_'+v)
    return d
def fit(d,x,y):
    # Taylor linearization. Retain all design units including those outside the domain.
    w=d.WTMEC2YR.to_numpy()
    x=np.array(x,float).T
    h=np.linalg.inv((x.T*w)@x)
    b=h@(x.T@(w*y))
    z=pd.Series((x@h[1])*w*(y-x@b),index=d.index)
    t=z.groupby([d.SDMVSTRA,d.SDMVPSU]).sum().reindex(units,fill_value=0)
    k=t.groupby(level=0).transform('size')
    se=np.sqrt(((t-t.groupby(level=0).transform('mean'))**2*k/(k-1)).sum())
    return np.round([b[1],se,b[1]-crit*se,b[1]+crit*se],4).tolist()
for y in [2013,2015]:
    a=load(y,'DEMO MCQ HDL TCHOL TST BMX'+(' SXQ BPX DIQ' if y==2015 else ''))
    units=a.groupby(['SDMVSTRA','SDMVPSU']).size().index
    df=len(units)-len(units.levels[0])
    crit={15:2.13145,16:2.11991,14:2.14479}[df]
    a=a[(a.WTMEC2YR>0)&(a.RIDAGEYR>=20)&a[['MCQ160'+v for v in 'BCDEF']].eq(2).all(axis=1)]
    d=a[a.RIAGENDR==1].dropna(subset=['LBXTST','BMXBMI','LBDHDD','LBXTC'])
    age=(d.RIDAGEYR-50)/10
    bmi=(d.BMXBMI-25)/5
    x=[np.ones(len(d)),d.LBXTST<300,age,age**2]
    r={'n':len(d),'low':int(x[1].sum()),'df':df}
    for key,v in [('HDL',d.LBDHDD),('nonHDL',d.LBXTC-d.LBDHDD)]:
        r[key]=[fit(d,x,v),fit(d,x+[bmi,bmi**2],v)]
    out['B21_'+str(y)]=r
a=a[a.RIDAGEYR<=59].copy()
s=a.SXQ295.fillna(a.SXQ296)
g=s.isin([1,3])
h=s==2
for key,v in [('BP',a.BPXSY1),('diabetes',a.DIQ010),('nonHDL',a.LBXTC-a.LBDHDD)]:
    if key=='BP':
        sys=a[['BPXSY1','BPXSY2','BPXSY3']].mean(axis=1)
        dia=a[['BPXDI1','BPXDI2','BPXDI3']].mean(axis=1)
        ok=sys.notna()&dia.notna()
        event=(sys>=130)|(dia>=80)
    elif key=='diabetes':
        ok=v.isin([1,2,3])
        event=v==1
    else:
        ok=v.notna()
        event=v>=160
    d=a[ok&(g|h)]
    w=a.WTMEC2YR
    def totals(mask):
        return np.array([w[ok&mask&event].sum(),w[ok&mask&~event].sum()])
    def p(t): return 100*t[0]/sum(t)
    l,r=totals(g),totals(h)
    def limits(m):
        u=totals(m)
        pos,neg=u*[1,0],u*[0,1]
        return [p(l+neg)-p(r+pos),p(l+pos)-p(r+neg)]
    m=~(g|h|(s==4))
    res={'n':[int((ok&j).sum()) for j in [g,h,m,s==4]],'percent':[p(l),p(r)],
         'difference':fit(d,[np.ones(len(d)),g.loc[d.index]],100.*event.loc[d.index]),
         'bounds':limits(m),'narrow':limits(m&(s!=6))}
    age=(d.RIDAGEYR-40)/10
    res['adjusted']=fit(d,[np.ones(len(d)),g.loc[d.index],age,age**2,d.RIAGENDR==2],100.*event.loc[d.index])
    # Only add weighted cases from the unresolved pool to the first group.
    res['case_fraction']=(p(r)/100*l.sum()-l[0])/(1-p(r)/100)/totals(m)[0]
    out['B24_B79_'+key]=res
out['sha256']=sources
(base/'survey.json').write_text(json.dumps(out,indent=2,sort_keys=True)+'\n')
print({k:v for k,v in out.items() if k!='sha256'})
