"""Independent search without an outcome restriction for the review of translation."""
from geo import grab
from pathlib import Path
import urllib.parse,json,hashlib,re,pandas as pd
def registry():
    assert hashlib.sha256(Path("paper/plans/animal.tex").read_bytes()).hexdigest()=="aed110d8b54e7d672f00a4355f460e22cb9cd47e2e3e0d1602cfe62af10c4bbc"
    fields="NCTId,BriefTitle,Acronym,OverallStatus,StudyType,StartDate,CompletionDate,DesignAllocation,DesignInterventionModel,DesignPrimaryPurpose,EnrollmentCount,HasResults,Condition,InterventionName,InterventionOtherName,InterventionType,Phase,LastUpdatePostDate"
    q={"query.cond":"Pulmonary Hypertension OR PAH","filter.advanced":"AREA[StudyType]INTERVENTIONAL",
       "countTotal":"true","fields":fields,"pageSize":1000}
    out=[]
    i=0
    while True:
        i+=1
        url='https://clinicaltrials.gov/api/v2/studies?'+urllib.parse.urlencode(q)
        d=json.loads(grab(url,f'ph_animal_{i}.json').read_bytes())
        out.extend(d['studies'])
        if i==1:total=d['totalCount']
        print(i,len(out),total,flush=True)
        if "nextPageToken" not in d:break
        q['pageToken']=d["nextPageToken"]
    assert len(out)==total
    assert len(set(t['protocolSection']['identificationModule']['nctId'] for t in out))==len(out)
    return out

if __name__=="__main__":registry()
