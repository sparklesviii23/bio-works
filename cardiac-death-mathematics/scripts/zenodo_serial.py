"""Serial automated features, Tse et al., Zenodo 10.5281/zenodo.3465811. Research only."""
from pathlib import Path
from urllib.request import urlopen
import argparse
import collections
import csv
import datetime as dt
import hashlib
import json
import os
import xml.etree.ElementTree as ET
import zipfile

import numpy as np
import openpyxl
from openpyxl.utils import range_boundaries, get_column_letter

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'results'
BASE=ROOT/'data/zenodo'
FILE=BASE/'raw/auto.xlsx'
SHA='7925b1af83cf2aff38370c854d5eb4fb65c5dedb39a551920c5aec493cb9e083'
SEED=62493

def source(fetch):
    meta=json.loads((BASE/'3465811.json').read_text())
    x,=[f for f in meta['files'] if f['key'].endswith('.xlsx')]
    if not FILE.exists():
        if not fetch:
            raise SystemExit('Missing serial XLSX, use --fetch only for authorized research')
        FILE.parent.mkdir(mode=0o700,parents=True,exist_ok=True)
        assert x['links']['self']=='https://zenodo.org/api/records/3465811/files/Brugada%20ECG%20analysis.xlsx/content'
        with urlopen(x['links']['self'],timeout=60) as r:
            data=r.read(x['size']+1)
        if hashlib.sha256(data).hexdigest()!=SHA:
            raise ValueError('XLSX download checksum')
        with os.fdopen(os.open(FILE,os.O_WRONLY|os.O_CREAT|os.O_EXCL,0o400),'wb') as h:
            h.write(data)
    data=FILE.read_bytes()
    if hashlib.sha256(data).hexdigest()!=SHA or 'md5:'+hashlib.md5(data).hexdigest()!=x['checksum']:
        raise ValueError('Serial workbook checksum mismatch')
    return dict(doi=meta['doi'],version='v2',file=x['key'],bytes=len(data),
                md5=x['checksum'],sha256=SHA,mode='research only, cite DOI')

def extract():
    with zipfile.ZipFile(FILE) as z:
        tree=ET.fromstring(z.read('xl/worksheets/sheet1.xml'))
    w=openpyxl.load_workbook(FILE,read_only=True,data_only=True).worksheets[0]
    rows=list(w.values)
    assert len(rows)==1254 and len(rows[0])==510
    fields=[0,1,29,249,251,297,299]
    groups=['num','date','time','qrsdur','qrsdur','st80','st80']
    leads=['','','','V1','V3','V1','V3']
    dictionary=[]
    for j,key,lead in zip(fields,groups,leads):
        if j<30:assert rows[2][j]==key
        else:assert rows[1][j]==lead and rows[0][j-3 if lead=='V1' else j-5]==key
        dictionary.append(dict(column=get_column_letter(j+1),variable=key,lead=lead,
             unit='source units' if j>=30 else 'key',blank_before_expansion=sum(r[j] is None for r in rows[3:])))
    with (OUT/'zenodo_serial_dictionary.csv').open('w',newline='') as h:
        writer=csv.DictWriter(h,fieldnames=dictionary[0].keys());writer.writeheader();writer.writerows(dictionary)
    merged={}
    for m in tree.iter():
        if not m.tag.endswith('mergeCell'):continue
        j,a,k,b=range_boundaries(m.attrib['ref'])
        if j>2:continue
        assert j==k
        for i in range(a+1,b+1):
            assert rows[i-1][j-1] is None
            merged[i,j]=rows[a-1][j-1]
    obs=collections.defaultdict(list)
    for i,r in enumerate(rows[3:],4):
        code=merged.get((i,1),r[0])
        date=merged.get((i,2),r[1])
        assert isinstance(code,int)
        when=dt.datetime.fromisoformat(date+'T'+r[29])
        vec=tuple(r[j] for j in fields[3:])
        assert all(type(u) in (float,int) for u in vec)
        obs[code,when].append(vec)
    return obs,len(rows)-3

def summarize(obs,n):
    days=collections.defaultdict(lambda: collections.defaultdict(list))
    counts=collections.Counter()
    for (p,when),vecs in obs.items():
        counts['exact_target_duplicates']+=len(vecs)-len(set(vecs))
        if len(set(vecs))>1:
            counts['conflicting_timestamps']+=1
            continue
        q1,q3,s1,s3=vecs[0]
        counts['nonpositive_qrs']+=int(min(q1,q3)<=0)
        counts['st_any_zero']+=int(s1==0 or s3==0)
        counts['st_any_negative']+=int(s1<0 or s3<0)
        days[p][when.date()].append([s1-s3,q1-q3 if min(q1,q3)>0 else np.nan])
    def day_summary(v):
        a,b=np.array(v).T
        return [np.median(a),np.nanmedian(b) if np.isfinite(b).any() else np.nan]
    pairs=[]
    for p in sorted(days,key=lambda k:hashlib.sha256(f'cardiac-ZL-v2/{k}'.encode()).digest()):
        d=days[p]
        if len(d)<2:continue
        first,last=min(d),max(d)
        pairs.append([*day_summary(d[first]),*day_summary(d[last]),(last-first).days])
    counts.update({'conflicting_timestamps':0,'exact_target_duplicates':0})
    counts.update({'rows':n,'nominal_people':len({p for p,t in obs}),'unique_person_timestamps':len(obs),
        'distinct_person_days':sum(len(d) for d in days.values()),
        'days_multiple_ecgs':sum(len(v)>1 for d in days.values() for v in d.values()),
        'one_day_people':sum(len(d)==1 for d in days.values()),
        'paired_people':len(pairs)})
    return dict(counts),np.array(pairs)

def corr(a,b):
    a=a-a.mean(-1,keepdims=True)
    b=b-b.mean(-1,keepdims=True)
    return (a*b).sum(-1)/np.sqrt((a*a).sum(-1)*(b*b).sum(-1))

def ci(stat,boot):
    return dict(estimate=float(stat),percentile95=np.quantile(boot,[.025,.975]).tolist())

def analyze(arr):
    s0,q0,s1,q1,lag=arr.T
    rng=np.random.default_rng(SEED)
    def draw(n):return rng.integers(n,size=(10000,n))
    result=dict(seed=SEED,bootstrap_n=10000,lag_days_quartiles=np.quantile(lag,[.25,.5,.75]).tolist())
    for name,x,y in [('st80',s0,s1),('qrs',q0,q1),('change_association',s1-s0,q1-q0)]:
        keep=np.isfinite(x)&np.isfinite(y)
        a,b=x[keep],y[keep]
        ix=draw(len(a))
        result[name]=dict(n=len(a),r=ci(corr(a,b),corr(a[ix],b[ix])))
        if name!='change_association':
            d=abs(a-b)
            result[name]['median_abs_change']=ci(np.median(d),np.median(d[ix],axis=1))
    cut=2*len(s1)//3
    err=abs(s1[cut:]-s0[cut:]);base=abs(s1[cut:]-np.mean(s1[:cut]))
    ix=draw(len(err))
    result['heldout_st80']=dict(train=cut,test=len(err),persistence=ci(err.mean(),err[ix].mean(axis=1)),
        mean_baseline=ci(base.mean(),base[ix].mean(axis=1)),delta=ci((err-base).mean(),(err-base)[ix].mean(axis=1)))
    return result

def main(fetch):
    source_meta=source(fetch)
    counts,arr=summarize(*extract())
    report=dict(kind='human_automated_ecg',source=source_meta,flow=counts)
    (OUT/'zenodo_serial_flow.json').write_text(json.dumps(report,indent=2)+'\n')
    report['results']=analyze(arr)
    (OUT/'zenodo_serial.json').write_text(json.dumps(report,indent=2,allow_nan=False)+'\n')
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--fetch',action='store_true')
    main(p.parse_args().fetch)
