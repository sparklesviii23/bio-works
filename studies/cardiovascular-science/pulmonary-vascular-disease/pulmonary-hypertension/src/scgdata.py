"""Download public, de-identified PhysioNet SCG-RHC pressure windows. Cache stays local."""
import requests,numpy as np,pandas as pd,hashlib,time,json,re
from pathlib import Path
from functools import lru_cache
from concurrent.futures import ThreadPoolExecutor
ROOT=Path("cache/scg")
BASE='https://physionet.org/files/scg-rhc-wearable-database/1.0.0/'
CHECK='3ae22f5ede395a5a682cd3fafee01346e6febdae854788c72db649e3db5a7b93'
def fetch(name,sha):
    path=ROOT/Path(name).name
    ROOT.mkdir(exist_ok=True,parents=True)
    if not path.exists():
        for i in range(5):
            try:
                r=requests.get(BASE+name,timeout=(8,50))
                r.raise_for_status()
                assert hashlib.sha256(r.content).hexdigest()==sha
                path.write_bytes(r.content)
                break
            except (requests.RequestException,AssertionError):
                if i==4:raise
                time.sleep(2**i)
    assert hashlib.sha256(path.read_bytes()).hexdigest()==sha
    return path

@lru_cache(None)
def hashes():
    path=fetch('SHA256SUMS.txt',CHECK)
    return {f:h for h,f in [t.strip().split() for t in path.read_text().splitlines() if t.strip()]}

def data(name):
    return fetch(name,hashes()[name])
@lru_cache(None)
def times():
    return json.loads(data('meta_information/PAM_PCWP_timestamp_in_TBME.json').read_text())
def first():
    data('RECORDS');data('LICENSE.txt')
    for f in ['RHC_values.csv','acronyms_RHC.csv','list_coarsely_aligned.txt','clinic_names_RHC.csv']:
        data('meta_information/'+f)
    q=['processed_data/'+k+ext for k in sorted(times()) for ext in ['.hea','.json']]
    with ThreadPoolExecutor(3) as pool:list(pool.map(data,q))
if __name__=='__main__':first()


def clockseconds(s):
    h,m,f=map(float,s.split()[-1].split(':'))
    return h*3600+m*60+f

def window(key,ch):
    rows=data('processed_data/'+key+'.hea').read_text().splitlines()
    label,n,hz,count,start=rows[0].split()
    n,hz,count=map(int,(n,hz,count))
    assert n==len(rows)-1 and hz==500 and label==key
    meta=json.loads(data('processed_data/'+key+'.json').read_text())
    assert clockseconds(start)==clockseconds(meta['MacStTime'])
    rel=clockseconds(times()[key][ch]['datetime'])-clockseconds(start)
    fields=[r.split() for r in rows[1:]]
    assert all(f[0]==key+'.dat' and f[1]=='32' for f in fields)
    q=[j for j,f in enumerate(fields) if f[-1]=='RHC_pressure'];assert len(q)==1
    j=q[0];unit=fields[j][2];assert unit=='100000.0(0)/mmHg'
    s0=int((rel-20)*hz);s1=int((rel+20)*hz)
    assert 0<=s0<s1<=count
    first=s0*n*4;last=s1*n*4-1
    filename='processed_data/'+key+'.dat'
    assert filename in hashes()
    dest=ROOT/(key+'_'+ch+'.bin')
    url=BASE+filename
    if not dest.exists():
        for i in range(5):
            try:
                r=requests.get(url,headers={'Range':f'bytes={first}-{last}','Accept-Encoding':'identity'},timeout=(8,90))
                r.raise_for_status()
                assert r.status_code==206 and r.headers['Content-Range']==f'bytes {first}-{last}/{count*n*4}'
                assert len(r.content)==last-first+1
                dest.write_bytes(r.content)
                break
            except (requests.RequestException,AssertionError,KeyError):
                if i==4:raise
                time.sleep(2**i)
    buf=dest.read_bytes()
    assert len(buf)==last-first+1
    arr=np.frombuffer(buf,dtype='<i4').reshape(-1,n)[:,j]
    result=arr.astype(float)/1.e5
    result[arr==-2147483648]=np.nan
    return result,dict(file=filename,reference=ch,offset=first,bytes=len(buf),sha256=hashlib.sha256(buf).hexdigest())

def allwindows():
    first();rows=[]
    todo=[(k,w) for k,v in sorted(times().items()) for w in ['PA_BL','PCW_BL','PA_VI','PCW_VI'] if v[w]['datetime']]
    with ThreadPoolExecutor(3) as pool:
        for i,(_,line) in enumerate(pool.map(lambda q:window(*q),todo)):
            rows.append(line)
            if (i+1)%10==0:print('checked pressure windows',i+1,flush=True)
    # This file stays in the private cache. Only a combined manifest digest is distributed.
    raw=pd.DataFrame(rows).to_csv(index=False).encode()
    (ROOT/'windows.csv').write_bytes(raw)
    return hashlib.sha256(raw).hexdigest()

