"""Refresh the volume subset of posted ClinicalTrials.gov results."""
from pathlib import Path
import json
import csv
import subprocess

HERE=Path(__file__).resolve().parent
BASE='https://clinicaltrials.gov/api/v2/studies/NCT'
TRIAL='[OBSERVED HUMAN TRIAL]'

def extract():
    records=[]
    for n,j in [('04437511',12),('03131453',7),('02565511',8)]:
        f=HERE/'.cache'/(n+'.json')
        f.parent.mkdir(exist_ok=True)
        if not f.exists():
            subprocess.run(['curl','-fsSL','--retry','3',BASE+n,'-o',str(f)],check=True)
        record=json.loads(f.read_bytes())
        outcome=record['resultsSection']['outcomeMeasuresModule']['outcomeMeasures'][j]
        assert 'Volume' in outcome['title']
        for c in outcome['classes']:
            label=c['title']
            if 'Whole Brain' not in label and not label.startswith('WB '): continue
            sizes={d['groupId']:d['value'] for d in c.get('denoms',outcome.get('denoms'))[0]['counts']}
            for row in c['categories'][0]['measurements']:
                group=row['groupId']
                if n=='02565511' and group not in ('OG002','OG003'): continue
                desc=next(g['title'] for g in outcome['groups'] if g['id']==group)
                arm='placebo' if 'placebo' in desc.lower() else 'active_'+group
                records.append(dict(study='NCT'+n,outcome_index=j+1,visit=label.split(' n=')[0],arm=arm,n=sizes[group],
                    estimate=row['value'],dispersion=row['spread'],dispersion_type=outcome['dispersionType'],
                    unit='mL' if n=='04437511' else 'annual percent',source=BASE+n,evidence=TRIAL))
    assert len(records)==19
    with (HERE/'data'/'registry_volumes.csv').open('w',newline='') as f:
        out=csv.DictWriter(f,fieldnames=records[0].keys());out.writeheader();out.writerows(records)

if __name__=='__main__':extract()
