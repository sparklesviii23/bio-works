"""Descriptive NHANES domain estimates. python3 mortality.py, requires pandas, numpy and curl."""
import pandas as pd,numpy as np,subprocess,hashlib,json
from pathlib import Path
cache=Path("local")
cache.mkdir(exist_ok=True)
urls={}
def download(u):
 f=cache/u.split('/')[-1]
 if not f.exists():subprocess.run(['curl','-fsSL','--retry','3',u,'-o',str(f)],check=True)
 urls[u]=hashlib.sha256(f.read_bytes()).hexdigest()
 return f
def read(y,s):
 def x(v):
  return pd.read_sas(download(f'https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/{y}/DataFiles/{v}{s}.xpt')).set_index('SEQN',verify_integrity=True)
 a=x('DEMO').copy()
 b=x('MCQ')[['MCQ160'+j for j in 'BCDEF']]
 f=download(f'https://ftp.cdc.gov/pub/Health_Statistics/NCHS/datalinkage/linked_mortality/NHANES_{y}_{y+1}_MORT_2019_PUBLIC.dat')
 c=pd.read_fwf(f,colspecs=[(0,5),(14,15),(15,16),(16,19),(45,48)],names=['SEQN','ok','dead','cause','months'],na_values='.').set_index('SEQN',verify_integrity=True)
 assert set(a.index)==set(c.index)
 a['early']=y<2003
 a['w']=a.WTMEC4YR*.4 if y<2003 else a.WTMEC2YR*.2
 a['clean']=a.RIDSTATR.eq(2)&b.eq(2).all(axis=1)
 return a[['early','RIDAGEYR','SDMVSTRA','SDMVPSU','w','clean']].join(c)
a=pd.concat([read(1999+2*i,s) for i,s in enumerate(['','_B','_C','_D','_E'])],verify_integrity=True)
units=a.groupby('SDMVSTRA').SDMVPSU.unique()
d=a[(a.RIDAGEYR>=65)&a.clean.eq(True)&(a.w>0)&(a.ok==1)].copy()
assert d.months.notna().all() and d.loc[d.dead==0,'months'].min()>=120
assert d.loc[d.dead==1,'cause'].between(1,10).all()
def stats(e,w):
 t=e.months.to_numpy(int)
 died=(e.dead==1)&(e.months<=120)
 cv=(died&e.cause.isin([1,5])).to_numpy()
 def counts(m):return np.bincount(t,weights=w*m,minlength=121)[:121]
 total=w.sum()
 deaths=counts(died.to_numpy())
 at=total-np.r_[0,np.cumsum(deaths)[:-1]]
 cause=counts(cv)
 net=1-np.prod(1-cause/at)
 crude=cause.sum()/total
 aj=np.sum(np.r_[1,np.cumprod(1-deaths/at)[:-1]]*cause/at)
 assert abs(aj-crude)<1e-10
 return 100*np.array([crude,net,net-crude,deaths.sum()/total])
out={}
for l,h in [(65,69),(70,74),(75,79),(80,99),(65,99)]:
 e=d[d.RIDAGEYR.between(l,h)]
 w=e.w.to_numpy()
 v=stats(e,w)
 variance=np.zeros(4)
 for st,ps in units.items():
  m=len(ps)
  assert m>=2
  for j in ps:
   mult=np.where(e.SDMVSTRA==st,np.where(e.SDMVPSU==j,0.,m/(m-1)),1.)
   variance+=(stats(e,w*mult)-v)**2*(m-1)/m
 dead=e.dead.eq(1)&e.months.le(120)
 record=dict(n=len(e),cv=int((dead&e.cause.isin([1,5])).sum()),all_deaths=int(dead.sum()),estimate=v.tolist(),se=np.sqrt(variance).tolist(),unweighted=stats(e,np.ones(len(e))).tolist())
 record['by_period']=[stats(b,b.w.to_numpy()).tolist() for b in (e[e.early],e[~e.early])]
 print(np.round(record['by_period'],2))
 out[str(l)+'-'+str(h)]=record
 print(l,h,len(e),record['cv'],record['all_deaths'],np.round(v,3),np.round(np.sqrt(variance),3),np.round(record['unweighted'],3))
out['source_sha256']=urls
Path('mortality.json').write_text(json.dumps(out,indent=2,sort_keys=True)+'\n')
