"""Research only. Aggregate-only reanalysis of Tse et al., doi:10.5281/zenodo.3266179."""
from pathlib import Path
import argparse
import csv
from collections import Counter
import hashlib
import json
import math
import os
from urllib.request import urlopen
import xml.etree.ElementTree as ET
import zipfile

import numpy as np
import openpyxl
from openpyxl.utils import get_column_letter as col

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'results'
BASE = ROOT / 'data/zenodo'
FILE = BASE / 'raw/Brugada ECG Database.xlsx'
SHA = 'f71b578239b5f37040b2afb946625413cb037d5057d4cf6d0ae649ad604ec4b9'
SEED = 20261227
B = 10000
PRIMARY = [2,4,5,6,9,10,11,35,36,37,41,42,43]  # 1-based
A = range(3,133)
C = range(152,232)
def getfile(fetch=False):
    meta = json.loads((BASE/'metadata.json').read_text())
    f, = meta['files']
    if not FILE.exists():
        if not fetch:
            raise SystemExit('Missing research-only XLSX. Use --fetch only for authorized research.')
        FILE.parent.mkdir(mode=0o700,parents=True,exist_ok=True)
        assert f['links']['self']=='https://zenodo.org/api/records/3266179/files/Brugada%20ECG%20Database.xlsx/content'
        with urlopen(f['links']['self'],timeout=60) as response:
            data=response.read(f['size']+1)
        if hashlib.sha256(data).hexdigest()!=SHA:
            raise ValueError('Unexpected XLSX from Zenodo, aborting')
        with os.fdopen(os.open(FILE,os.O_WRONLY|os.O_CREAT|os.O_EXCL,0o400),'wb') as fh:
            fh.write(data)
    data = FILE.read_bytes()
    if (len(data)!=f['size'] or 'md5:'+hashlib.md5(data).hexdigest()!=f['checksum']
            or hashlib.sha256(data).hexdigest()!=SHA):
        raise ValueError('XLSX checksum mismatch')
    return dict(doi=meta['doi'],version='v1',file=f['key'],size=f['size'],
                zenodo_checksum=f['checksum'],sha256=SHA,mode='research only, cite DOI',
                source='https://zenodo.org/records/3266179',
                local_input='data/zenodo/raw/ (private, excluded)',
                versions_returned=json.loads((BASE/'versions.json').read_text())['hits']['total'])

def writecsv(file,rows):
    with (OUT/file).open('w',newline='') as fh:
        writer=csv.DictWriter(fh,fieldnames=rows[0].keys())
        writer.writeheader()
        writer.writerows(rows)

def writejson(file,record):
    (OUT/file).write_text(json.dumps(record,indent=2,allow_nan=False)+'\n')

def xml_counts():
    """Independent OOXML pass, no openpyxl, no cached formula counted as a record."""
    with zipfile.ZipFile(FILE) as z:
        tree=ET.fromstring(z.read('xl/worksheets/sheet1.xml'))
    ns='{http://schemas.openxmlformats.org/spreadsheetml/2006/main}'
    literal={c.attrib['r']:c.findtext(ns+'v') for c in tree.iter(ns+'c')
             if c.find(ns+'f') is None and c.find(ns+'v') is not None}
    def vals(letter,ix):
        return [literal[letter+str(i)] for i in ix if letter+str(i) in literal]
    valid=[i for i in A if all(col(j)+str(i) in literal for j in [1]+PRIMARY)]
    return dict(upper_rows=len(valid),upper_ids=len(set(vals('A',A))),
                atrial_ids=len(set(vals('DN',A))),date_cells=len(vals('EV',A)),
                lower_rr=len(vals('B',C)),lower_control_codes=len(set(vals('DL',C))),
                lower_ids=len(set(vals('A',C))),
                id_mismatch=sum(literal['A'+str(i)]!=literal['DN'+str(i)] for i in valid))

def isnum(v):
    return type(v) in (float,int) and math.isfinite(v)

def unit(j,name):
    if j in [1,118]:return 'code'
    if j==2:return 'presumed ms'
    if j==3:return 'presumed beats/min'
    if 4<=j<=8:return 'ST scale unspecified'
    if 9<=j<=15 or 17<=j<=51:return 'ms per associated study'
    if j==16 or 52<=j<=76 or 89<=j<=93:return 'ratio'
    if 77<=j<=82:return '1/ms'
    if 83<=j<=88 or 119<=j<=122 or '(ms)' in name:return 'ms'
    if ' - mm' in name:return 'mm'
    if 'date' in name.lower():return 'calendar'
    return 'unspecified or composite'

def profile():
    w=openpyxl.load_workbook(FILE,keep_links=False).worksheets[0]
    v=openpyxl.load_workbook(FILE,keep_links=False,data_only=True).worksheets[0]
    assert (w.max_row,w.max_column)==(249,176)
    eligible=[i for i in A if type(w.cell(i,1).value)==int and
              all(isnum(w.cell(i,j).value) for j in PRIMARY)]
    ids=[v.cell(i,1).value for i in eligible]
    listed=[v.cell(i,118).value for i in eligible]
    def distinct(ix,j):
        return set(v.cell(i,j).value for i in ix)-{None}
    assert len(set(ids))==len(ids)
    counts=dict(upper_rows=len(eligible),upper_ids=len(set(ids)),
                atrial_ids=len(set(listed)),date_cells=sum(v.cell(i,152).value!=None for i in A),
                lower_rr=sum(isnum(w.cell(i,2).value) for i in C),
                lower_control_codes=len(distinct(C,116)),lower_ids=len(distinct(C,1)),
                id_mismatch=sum(x!=y for x,y in zip(ids,listed)))
    if counts!=xml_counts():
        raise ValueError('OOXML and openpyxl disagree on counts')
    flow=[
        ('worksheet physical rows',w.max_row,'includes formatting'),
        ('headers',2,'exclude'),
        ('upper candidate rows',len(A),'A:DI ventricular block'),
        ('hidden upper nonrecords',sum(w.row_dimensions[i].hidden and
             all(c.value is None or c.data_type=='f' for c in w[i]) for i in A),'formula remnants, no ID or RR'),
        ('complete literal feature rows',len(eligible),'one triplet per row'),
        ('nominal people',counts['upper_ids'],'unique ventricular IDs, person mapping unverified'),
        ('repeat ventricular IDs',len(ids)-len(set(ids)),'no longitudinal pairs'),
        ('atrial side IDs',counts['atrial_ids'],'separate, no linkage'),
        ('side IDs disagree',counts['id_mismatch'],'do not borrow atrial dates'),
        ('atrial ECG date fields',counts['date_cells'],'distinct, no verified ventricular visits'),
        ('intervening rows',19,'summary formulae, blank rows and headers'),
        ('lower RR rows',counts['lower_rr'],'unconfirmed control block without ST entries, exclude'),
        ('lower ventricular IDs',counts['lower_ids'],'partial coverage'),
        ('lower IDs repeated from upper',len(distinct(C,1)&set(ids)),'ambiguous namespace'),
        ('distinct control codes',counts['lower_control_codes'],'unverified linkage'),
        ('trailing rows',18,'format only'),
        ('training',2*len(ids)//3,'nominal people'),
        ('holdout',len(ids)-2*len(ids)//3,'nominal people')]
    writecsv('zenodo_flow.csv',[dict(stage=s,n=n,interpretation=why) for s,n,why in flow])
    dictionary=[]
    for j in range(1,w.max_column+1):
        name=w.cell(2,j).value or 'unlabelled'
        raw=[w.cell(i,j) for i in eligible]
        x=[v.cell(i,j) for i in eligible]
        dictionary.append(dict(column=col(j),name=name,section=w.cell(1,j).value or '',
            upper_units=unit(j,name),upper_role=('ID' if j==1 else 'input' if j in PRIMARY
                else 'arithmetic audit' if j in [17,18,19,23,24,25,47,48,49] else 'unused'),
            upper_n=len(eligible),upper_blank=sum(c.value is None for c in x),
            upper_errors=sum(c.data_type=='e' for c in x),upper_formulas=sum(c.data_type=='f' for c in raw),
            upper_numeric=sum(isnum(c.value) for c in x),
            lower_header=(w.cell(150,j).value if j in (115,116,117) else
                          w.cell(151,j).value if j in range(118,123) else 'not assigned'),
            lower_nonblank=sum(v.cell(i,j).value is not None for i in C)))
    writecsv('zenodo_dictionary.csv',dictionary)
    counts.update(upper_hidden=len(A)-len(eligible),id_overlap=len(distinct(C,1)&set(ids)),
                  train_n=len(ids)*2//3,test_n=len(ids)-len(ids)*2//3,
                  distinct_atrial_dates=len(distinct(A,152)),
                  n_validated_longitudinal_pairs=0,n_verified_visits=None,n_verified_unique_people=None,
                  vf_events=None,diagnosis_labels=None,
                  age_lists_unlinked={k:dict(n=sum(isnum(v.cell(i,j).value) for i in C),
                      min=min(distinct(C,j)),max=max(distinct(C,j))) for k,j in [('BrS',115),('control',117)]})
    writejson('zenodo_counts.json',counts)
    return w,v,eligible,ids

def split(ids):
    train_ids=sorted(set(ids),key=lambda p: hashlib.sha256(f'cardiac-Z-v2/{p}'.encode()).digest())
    keys=set(train_ids[:len(train_ids)*2//3])
    train=np.array([i in keys for i in ids])
    return np.flatnonzero(train),np.flatnonzero(~train)

def ci(x,boot):
    return dict(estimate=float(x),percentile95=np.quantile(boot,[.025,.975]).tolist())

def corr(x,y):
    a=x-x.mean(axis=-1,keepdims=True)
    b=y-y.mean(axis=-1,keepdims=True)
    return (a*b).sum(axis=-1)/np.sqrt((a*a).sum(axis=-1)*(b*b).sum(axis=-1))

def analyze(w,v,rows,ids):
    rng=np.random.default_rng(SEED)
    train,test=split(ids)
    def triplet(j):
        return np.array([[v.cell(i,j+k).value for k in range(3)] for i in rows],dtype=float)
    st,q,qp,qt,jp,t,jt=map(triplet,[4,9,17,23,35,41,47])
    checks={}
    for name,lhs,rhs in [('QTp',qp,q+jp),('JT',jt,jp+t),('QT',qt,qp+t),('QT_from_QRS_JT',qt,q+jt)]:
        checks[name]=dict(cells=lhs.size,mismatches=int((lhs!=rhs).sum()),
                          max_abs_error=float(abs(lhs-rhs).max()))
    checks['nonpositive_interval_rows']=int(np.any(np.column_stack([q,t,jp])<=0,axis=1).sum())
    checks['distinct_triplets']=len(set(map(tuple,np.column_stack([q,t,st,jp]))))
    checks['n_rows']=len(rows)
    def delta(m):return m[:,0]-m[:,2]
    dx={'ST':delta(st),'QRS':delta(q),'Tpe':delta(t),'JT':delta(jt),'QT':delta(qt)}
    y=dx['ST']
    X=np.column_stack([np.ones(len(rows)),dx['QRS'],dx['Tpe']])
    designs={'mean':[0],'Q':[0,1],'T':[0,2],'QTogether':[0,1,2]}
    it=rng.choice(test,size=(B,len(test)))
    ir=rng.choice(train,size=(B,len(train)))
    errors={}
    perf={}
    refit={}
    for key,idx in designs.items():
        x=X[:,idx]
        b,_,rank,_=np.linalg.lstsq(x[train],y[train],rcond=None)
        if rank!=len(idx):
            raise ValueError('Rank-deficient design')
        errors[key]=np.abs(y-x@b)
        perf[key]=dict(coefficients=b.tolist(),mae=ci(errors[key][test].mean(),errors[key][it].mean(axis=1)))
        if key in ['Q','QTogether']:
            br=np.einsum('bij,bj->bi',np.linalg.pinv(x[ir]),y[ir])
            refit[key]=abs(y[it]-np.einsum('bij,bj->bi',x[it],br)).mean(axis=1)
    for key in ['Q','mean']:
        d=errors['QTogether']-errors[key]
        perf['QTogether_minus_'+key]=ci(d[test].mean(),d[it].mean(axis=1))
    perf['QTogether_minus_Q']['refit_percentile95']=np.quantile(refit['QTogether']-refit['Q'],[.025,.975]).tolist()
    explore={k:ci(d[train].mean(),d[ir].mean(axis=1)) for k,d in dx.items()}
    for key in ['Tpe','QT','JT']:
        x=dx['QRS']
        z=dx[key]
        explore['corr_QRS_'+key]=ci(corr(x[train],z[train]),corr(x[ir],z[ir]))
    # No row, patient code, date or cross-modal mapping is exported.
    writejson('zenodo_analysis.json',dict(kind='human_derived_ecg',doi='10.5281/zenodo.3266179',seed=SEED,
        bootstrap_n=B,n_train=len(train),n_test=len(test),checks=checks,
        training_only_V1_minus_V3=explore,heldout_ST_V1_minus_V3_workbook_units=perf))

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--fetch',action='store_true',help='Obtain research-only input from Zenodo if absent')
    parser.add_argument('--profile-only',action='store_true',help='Stop after aggregate integrity and schema counts')
    args=parser.parse_args()
    writejson('zenodo_manifest.json',getfile(args.fetch))
    data=profile()
    if not args.profile_only:
        analyze(*data)
