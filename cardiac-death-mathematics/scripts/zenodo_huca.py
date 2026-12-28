"""Brugada-HUCA, Costa Cortez & Garcia Iglesias, PhysioNet v2 doi:10.13026/9gvk-m592.
Read both versions privately, emit aggregate comparisons under CC BY-SA 4.0.
"""
import argparse
import csv
import hashlib
from itertools import product
import io
import json
import os
from pathlib import Path
from urllib.request import urlopen
import zipfile

import numpy as np
from scipy.signal import find_peaks
from scipy.stats import rankdata

ROOT=Path(__file__).resolve().parents[1]
RAW=ROOT/'data/zenodo/raw'
MANIFEST={1:'e97ed22632bc69330080ed26afbda923da94467b60dd84350aac4f4406c8fe43',
          2:'b8de13b45428323824e307c0f1bcac61fe5889c9b0ed2bb01a59de9bfe83a6ee'}
B=10000
SEED=62491
def sha(x):
    return hashlib.sha256(x).hexdigest()

def release(version, fetch):
    fname=RAW/f'hu{version}.zip'
    url=f'https://physionet.org/content/brugada-huca/get-zip/{version}.0.0/'
    if not fname.exists():
        if not fetch:
            raise SystemExit('Missing HUCA archive. Use --fetch to obtain public research inputs.')
        RAW.mkdir(mode=0o700,parents=True,exist_ok=True)
        with urlopen(url,timeout=120) as r:
            data=r.read(30*1024**2)
    else:
        data=fname.read_bytes()
    with zipfile.ZipFile(io.BytesIO(data)) as z:
        names={q.filename.split('/',1)[1]:q for q in z.infolist()}
        manifest=z.read(names['SHA256SUMS.txt'])
        if sha(manifest)!=MANIFEST[version]:
            raise ValueError('HUCA manifest hash differs')
        expected={q.split()[1]:q.split()[0] for q in manifest.decode().splitlines()}
        if set(expected)!=set(names)-{'SHA256SUMS.txt'}:
            raise ValueError('Archive manifest coverage')
        values={k:z.read(names[k]) for k in expected}
        if any(sha(values[k])!=v for k,v in expected.items()):
            raise ValueError('HUCA input checksum mismatch')
    if not fname.exists():
        with os.fdopen(os.open(fname,os.O_WRONLY|os.O_CREAT|os.O_EXCL,0o400),'wb') as fp:
            fp.write(data)
    paths=values['RECORDS'].decode().splitlines()
    rows=list(csv.DictReader(io.StringIO(values['metadata.csv'].decode())))
    labels={r['patient_id']:r for r in rows}
    keys=set(labels)
    assert len(rows)==len(keys) and {f'files/{k}/{k}' for k in keys}==set(paths)
    assert all(r[j] in ('0','1','2') for r in rows for j in r if j!='patient_id')
    wave={k:values[k] for k in values if k.endswith(('.hea','.dat'))}
    return labels,wave,dict(source=url,sha256_manifest=sha(manifest),verified_files=len(expected),
                       rows=len(rows),unique_codes=len(keys),records_list_entries=len(paths),
                       distinct_paths=len(set(paths)),signals=sum(k.endswith('.dat') for k in wave))

def signal(wave,k):
    src=f'files/{k}/{k}'
    head=wave[src+'.hea'].decode().splitlines()
    assert head[0].split()[1:]==['12','100','1200']
    x=np.frombuffer(wave[src+'.dat'],dtype='<i2').reshape((1200,12))
    assert np.all(x!=-32768)
    names='I II III aVR aVL aVF V1 V2 V3 V4 V5 V6'.split()
    for i,lead in enumerate(names):
        line=head[i+1].split()
        assert line[1:5]==['16','1000.0(0)/mV','16','0'] and line[8]==lead
        assert int(line[5])==x[0,i] and int(line[6])%65536==int(x[:,i].sum())%65536
    return x.astype(float)/1000

def contrast(x):
    e=(np.diff(x,axis=0,prepend=x[:1])**2).sum(axis=1)
    e=np.convolve(e,np.ones(3)/3,mode='same')
    p=find_peaks(e,distance=40,height=.15*np.quantile(e,.99))[0]
    p=p[(p>=16)&(p+16<=len(e))]
    if len(p)<4 or not np.isfinite(x).all():
        return None
    def med(a):
        return np.median(x[p[:,None]+np.arange(a,a+6)][:,:,[6,8]],axis=1)
    baseline=med(-16)
    def diffs(a):
        s=med(a)-baseline
        return s[:,0]-s[:,1]
    d=diffs(8)
    m=len(p)//2
    return [np.median(d),np.median(diffs(6)),np.median(diffs(10)),np.median(d[:m]),np.median(d[-m:]),len(p)]

def auc(x,y):
    # Rows are bootstrap samples, not independent observations within the source.
    if not np.all((y==0)|(y==1)):
        raise ValueError("Nonbinary AUC reference")
    n=y.sum(axis=-1)
    if np.any((n==0)|(n==x.shape[-1])):
        raise ValueError('AUC needs both labels')
    return ((rankdata(x,axis=-1)*y).sum(axis=-1)-n*(n+1)/2)/(n*(x.shape[-1]-n))

def boot_aucs(x,y,indices):
    return np.concatenate([auc(x[b],y[b]) for b in np.array_split(indices,40)])

def ci(a,b):
    return dict(estimate=float(a),percentile95=np.quantile(b,[.025,.975]).tolist())

def counts(x,y):
    if not np.all(((x==0)|(x==1))&((y==0)|(y==1))):
        raise ValueError("Unassigned category in binary table")
    return dict(n00=int(((x==0)&(y==0)).sum()),n01=int(((x==0)&(y==1)).sum()),
                n10=int(((x==1)&(y==0)).sum()),n11=int(((x==1)&(y==1)).sum()))

def decompose(x,p,q):
    """Finite pair counts, independent of rank-sum implementation. First group scored higher."""
    if not ((p<=q).all() and set(np.unique(p))==set(np.unique(q))=={0,1}):
        raise ValueError('Nested binary positive sets required')
    groups=dict(A=x[p==1],B=x[(p==0)&(q==1)],C=x[q==0])
    sizes={k:len(u) for k,u in groups.items()}
    if not all(sizes.values()):
        raise ValueError('Empty group')
    rng=np.random.default_rng(SEED+1)
    weights={k:rng.multinomial(Bsize,np.full(Bsize,1/Bsize),size=B).astype(float)
             for k,Bsize in sizes.items()}
    out=dict(sizes=sizes,bootstrap_seed=SEED+1,bootstrap_reps=B)
    boot={}
    for pair in ['AB','AC','BC']:
        i,j=pair
        delta=groups[i][:,None]-groups[j][None,:]
        w=int((delta>0).sum())
        t=int((delta==0).sum())
        total=delta.size
        kernel=(delta>0)+0.5*(delta==0)
        boot[pair]=((weights[i]@kernel)*weights[j]).sum(axis=1)/total
        out[pair]=dict(pairs=total,wins=w,ties=t,losses=total-w-t,
                       **ci((2*w+t)/(2*total),boot[pair]))
    def combine(u,v,d):
        return (out[u]['pairs']*d[u]+out[v]['pairs']*d[v])/(out[u]['pairs']+out[v]['pairs'])
    pts={name:out[name]['estimate'] for name in boot}
    old=combine('AB','AC',pts)
    new=combine('AC','BC',pts)
    assert np.isclose(old,auc(x,p),rtol=0,atol=1e-14)
    assert np.isclose(new,auc(x,q),rtol=0,atol=1e-14)
    out['reconstructed_v1']=old
    out['reconstructed_v2']=new
    out['fixed_group_change']=ci(new-old,combine('AC','BC',boot)-combine('AB','AC',boot))
    return out

def main(fetch):
    old,a,v1=release(1,fetch)
    new,b,v2=release(2,fetch)
    assert old.keys()==new.keys() and a==b
    keys=sorted(new)
    def col(source,name):
        return np.array([int(source[k][name]) for k in keys])
    y1_raw=col(old,'brugada')
    y1=(y1_raw>0).astype(int)
    y2=col(new,'brugada')
    history=col(new,'any_basal_pattern')
    basal=col(new,'basal_pattern')
    current=(basal>0).astype(int)
    death=col(new,'sudden_death')
    assert np.array_equal(history,col(old,'basal_pattern'))
    assert np.array_equal(death,col(old,'sudden_death'))
    hashes=np.array([sha(b[f'files/{k}/{k}.dat']) for k in keys])
    count_raw=len(set(hashes))
    for h in set(hashes):
        assert len(set(y1[hashes==h]))==len(set(y2[hashes==h]))==1
    report=dict(kind='human_waveform',credit='Costa Cortez and Garcia Iglesias, PhysioNet 10.13026/9gvk-m592, aggregate reanalysis CC BY-SA 4.0',
                v1=v1,v2=v2,paired_people=len(keys),identical_waveform_and_header_pairs=len(keys),
                unique_dat_files=count_raw,untimed_sudden_death_flags=int(death.sum()),
                v1_code_counts=np.bincount(y1_raw).tolist(),diagnosis_v1_v2=counts(y1,y2),history_vs_current_nonzero=counts(history,current),
                diagnosis_v2_vs_current_nonzero=counts(y2,current),
                current_category_counts=np.bincount(basal).tolist(),samples_per_lead=1200,hz=100,leads=12)
    out=ROOT/'results/zenodo_huca.json'
    rows=[contrast(signal(b,k)) for k in keys]
    keep=np.array([r is not None for r in rows])
    z=np.array([r for r in rows if r is not None])
    z=np.round(z,6)
    report.update(usable=int(keep.sum()),excluded=int((~keep).sum()),
                  median_landmarks=float(np.median(z[:,5])),
                  median_abs_half_delta_mV=float(np.median(abs(z[:,3]-z[:,4]))),
                  half_correlation=float(np.corrcoef(z[:,3],z[:,4])[0,1]))
    rng=np.random.default_rng(SEED)
    def draws(n):return rng.integers(n,size=(B,n))
    idx=draws(len(z))
    report.update(bootstrap_n=B,seed=SEED)
    for j,key in enumerate(['primary_80ms','early_60ms','late_100ms']):
        x=z[:,j]
        p,q=y1[keep],y2[keep]
        first=boot_aucs(x,p,idx)
        second=boot_aucs(x,q,idx)
        report[key]=dict(v1=ci(auc(x,p),first),v2=ci(auc(x,q),second),
                         v2_minus_v1=ci(auc(x,q)-auc(x,p),second-first))
    x=z[:,0]
    report['decomposition']=decompose(x,y1[keep],y2[keep])
    # Exhaustive finite sensitivity for the ambiguous old code, independent of published margins.
    ambiguous=np.flatnonzero(y1_raw[keep]==2)
    possible=[]
    for labels in product([0,1],repeat=len(ambiguous)):
        y=y1[keep].copy()
        y[ambiguous]=labels
        possible.append(float(auc(x,y)))
    base=float(auc(x,y2[keep]))
    report['code2_binary_completions']=dict(count=len(possible),v1_range=[min(possible),max(possible)],
            v2_minus_v1_range=[base-max(possible),base-min(possible)])
    status=current[keep]
    report['current_nonzero']=ci(auc(x,status),boot_aucs(x,status,idx))
    x0=x[status==0]
    q0=y2[keep][status==0]
    report['diagnosis_in_current_zero']=dict(n=len(x0),positive=int(q0.sum()),
            **ci(auc(x0,q0),boot_aucs(x0,q0,draws(len(x0)))))
    _,unique=np.unique(hashes[keep],return_index=True)
    for name,subset in [('one_per_signal',unique),('omit_v1_code2',np.flatnonzero(y1_raw[keep]!=2))]:
        ix=draws(len(subset))
        p=y1[keep][subset]
        q=y2[keep][subset]
        xx=x[subset]
        first=boot_aucs(xx,p,ix)
        second=boot_aucs(xx,q,ix)
        report[name]=dict(n=len(subset),v1=ci(auc(xx,p),first),v2=ci(auc(xx,q),second),
                          v2_minus_v1=ci(auc(xx,q)-auc(xx,p),second-first))
    out.write_text(json.dumps(report,indent=2,allow_nan=False)+'\n')

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--fetch',action='store_true')
    main(parser.parse_args().fetch)
