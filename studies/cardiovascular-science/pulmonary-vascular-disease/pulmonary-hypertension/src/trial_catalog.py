"""Registry search and first-pass design checks for the external use of PVR."""
import urllib.parse,json,hashlib,re,time
from pathlib import Path
from geo import grab
from common import pd,save
from concurrent.futures import ThreadPoolExecutor

PLAN='89fef70eff6aaf1aa793bf1d736e392cc1df5365a069d414c7b463750ad25530'
frozen=Path('input/trial_query.tsv')

def search():
    assert hashlib.sha256(Path("paper/plans/trial_external.tex").read_bytes()).hexdigest()==PLAN
    if frozen.exists():
        assert hashlib.sha256(frozen.read_bytes()).hexdigest()=='15a04254dc57477bad6aa64267af1a8b0e5ed2e2144e8f2dcb1e8b7ef356247d'
        return pd.read_csv(frozen,sep='\t')
    out=[]
    for field in ['outc','term']:
        q={'query.cond':'Pulmonary Hypertension OR PAH','query.'+field:'"Pulmonary Vascular Resistance" OR PVR',
           'filter.advanced':'AREA[HasResults]true','pageSize':'1000','countTotal':'true','fields':'NCTId'}
        url='https://clinicaltrials.gov/api/v2/studies?'+urllib.parse.urlencode(q)
        d=json.loads(grab(url,f'ph_search_{field}.json').read_bytes())
        assert len(d['studies'])==d['totalCount']
        for t in d['studies']:
            code=t['protocolSection']['identificationModule']['nctId']
            out.append(dict(search=field,study=code))
    r=pd.DataFrame(out).sort_values(['search','study'])
    if frozen.exists():
        r=pd.read_csv(frozen,sep='\t')
    else:
        r.to_csv(frozen,index=False,sep='\t')
    return r

def record(code):
    assert re.fullmatch("NCT[0-9]{8}",code)
    f=grab('https://clinicaltrials.gov/api/v2/studies/'+code,code+'.json')
    j=json.loads(f.read_bytes())
    p=j['protocolSection'];s=p['statusModule'];t=p['identificationModule']
    assert t['nctId']==code and j['hasResults']
    return p,j.get('resultsSection',{})

def catalog():
    q=search()
    rows=[]
    for code in sorted(q.study.unique()):
        p,r=record(code)
        s=p['statusModule']
        i=p['identificationModule']
        start=s.get('startDateStruct',{}).get('date','')
        design=p['designModule'].get("designInfo",{})
        dt=s['lastUpdatePostDateStruct']['date']
        if design.get('allocation')!='RANDOMIZED':screen='No randomized allocation'
        elif design.get('interventionModel')!='PARALLEL':screen='No parallel allocation'
        elif start and int(start[:4])<2014:screen='Start before 2014'
        else:screen='Review'
        rows.append(dict(study=code,start=start,date=dt,name=i.get('acronym',''),title=i['briefTitle'],screen=screen,
              outcome_query=code in set(q[q.search=='outc'].study),text_query=code in set(q[q.search=='term'].study)))
    return pd.DataFrame(rows)

if __name__=="__main__":
    df=catalog()
    print(df.screen.value_counts())
    save(df,'trial_catalog')

