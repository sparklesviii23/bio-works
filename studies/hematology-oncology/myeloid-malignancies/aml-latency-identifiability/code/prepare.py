"""Rebuild aggregate tables from public sources. No participant-level outputs."""
from pathlib import Path
from collections import defaultdict, Counter
import ast
import csv
import json
import hashlib
import subprocess
import numpy as np
import pandas as pd
from scipy.stats import binomtest
from bs4 import BeautifulSoup
import openpyxl
import pymupdf

ROOT = Path(__file__).resolve().parent
D, W = ROOT/'data', ROOT/'work'
D.mkdir(exist_ok=True)
W.mkdir(exist_ok=True)
WAT = ('https://raw.githubusercontent.com/the-blundell-lab/preAML_evolutionary_dynamics/'
       '5a53fe78c58956e0f2276ba1cac8422d0cfdc60d/Data_files/')
MSK = 'https://www.cbioportal.org/api/studies/'
PUB = 'https://www.ebi.ac.uk/europepmc/webservices/rest/'
SEER = 'https://seer.cancer.gov/archive/csr/1975_20{}/browse_csr.php?pageSEL=sect_13_table.13&sectionSEL=13'
URLS = {
    'clinical.csv': WAT+'UKCTOCS_participant_clinical_characteristics_rounded.csv',
    'optim.txt': WAT+'Optimiser_results_v15.txt',
    'allofus.pdf': 'https://stacks.cdc.gov/view/cdc/231491/cdc_231491_DS1.pdf',
    'msk23.xlsx': 'https://pmc-oa-opendata.s3.amazonaws.com/PMC10875331.1/BLOODA_ADV-2023-011262-mmc2.xlsx',
    'AGE.json': MSK+'msk_ch_2020/clinical-data?clinicalDataType=PATIENT&attributeId=AGE&pageSize=50000',
    'msk23ids.json': MSK+'msk_ch_2023/patients?pageSize=50000',
    **{f'{k}.xml': PUB+k+'/fullTextXML' for k in ['PMC7891089', 'PMC12169786']},
    **{f'seer{k}.html': SEER.format(k) for k in ['07','12','17']},
    **{name:'https://ndownloader.figshare.com/files/'+str(i) for name,i in
       [('fabre.txt',28917615),('excluded.txt',28917612),('excluded2.txt',28917573),('uk.csv',28917528)]}
}


def save(name, rows):
    pd.DataFrame(rows).to_csv(D/(name+'.csv'), index=False, float_format='%.10g')


def fetch():
    manifest = []
    for name,url in URLS.items():
        path = W/name
        if not path.exists() or path.stat().st_size == 0:
            tmp = path.with_suffix('.partial')
            subprocess.run(['curl','-fsSL','--retry','2',url,'-o',str(tmp)], check=True)
            tmp.replace(path)
        manifest.append(dict(file=name, source=url, bytes=path.stat().st_size,
                             sha256=hashlib.sha256(path.read_bytes()).hexdigest()))
    save('sources',manifest)


def incidence():
    records = []
    for year in ['07','12','17']:
        html = BeautifulSoup((W/f'seer{year}.html').read_bytes(), 'html.parser')
        # In both CSR releases the second table is the age-specific AML table.
        assert 'Acute Myeloid Leukemia' in html.get_text()
        for row in html.select('table')[1].select('tr'):
            s = list(row.stripped_strings)
            if len(s)==10 and s[0][0].isdigit() and '-' in s[0]:
                lo = int(s[0].split('-')[0])
                if lo>=20:
                    records.append(dict(population=f'SEER{year}',lo=lo,
                                        both=float(s[1]),male=float(s[2]),female=float(s[3])))
    for row in csv.DictReader(open(W/'uk.csv')):
        if ' to ' in row['age_range']:
            lo=int(row['age_range'].split()[0])
            if 20<=lo<=80:
                records.append(dict(population='UK_Fabre',lo=lo,
                                    male=float(row['male_incidence']),female=float(row['female_incidence'])))
    assert len(records)==52
    save('incidence',records)


def timing():
    # Fig 4b uses establishment ages, not the Tau_times. Take the earliest clone
    # reaching each depth. Check shortcut against the authors' prefix imputation.
    p = list(csv.reader(open(W/'clinical.csv', encoding='latin1')))[1:]
    cases = {i[0]:int(i[2]) for i in p if i[1]=='CASE'}
    controls = {i[0] for i in p if i[1]=='CONTROL'}
    pairs = [(i[0],i[9]) for i in p if i[1]=='CASE' and i[9] in controls]
    assert len(pairs)==len({i[1] for i in pairs})==46
    assert all(any(i[0]==b and i[9]==a for i in p) for a,b in pairs)
    results = defaultdict(dict)
    stability=defaultdict(list)
    for row in csv.DictReader(open(W/'optim.txt'), delimiter='\t'):
        person = row['Sample_name']
        age = ast.literal_eval(row['Establishment_ages'])
        fitness = ast.literal_eval(row['Fitnesses'])
        fastest = max(fitness,key=fitness.get)
        expanded = age.copy()
        for key in age:
            for n in (1,2):
                prefix = key[:-n]
                if prefix and prefix not in age:
                    expanded[prefix] = min(expanded.get(prefix,np.inf),age[key])
        r = results[person]
        for n in [1,2,3,4]:
            r[n] = min((v for k,v in expanded.items() if min(4,len(k))==n), default=np.inf)
        r['branch'] = min(v for k,v in age.items() if k==fastest[:len(k)])
        r['branch_single'] = age.get(fastest[:1],np.inf)
        r['branch_single_known'] = float(fastest[:1] not in age)
        r['early_multi'] = r[1] if r[2]<105 else np.inf
        # X and Z label latent events in the deposited clonal structures.
        named=lambda k: sum(v not in ('X','Z') for v in k)
        r['named_multi']=min((v for k,v in age.items() if named(k)>=2),default=np.inf)
        r['named_first']=min((v for k,v in age.items() if named(k)>=1),default=np.inf)
        r['named_branch']=min((v for k,v in age.items() if k==fastest[:len(k)] and named(k)),default=np.inf)
        trials=ast.literal_eval(row['Seed_results'])
        assert len({len(v) for v in trials.values()})==1
        # Optimizer starts are a stability diagnostic, not draws from a posterior.
        early={'any':[], 'branch':[]}
        for j in range(len(next(iter(trials.values())))):
            winner=max(trials,key=lambda k:trials[k][j][1])
            trialage={k:v[j][0] for k,v in trials.items()}
            early['any'].append(min(trialage.values())<=20)
            early['branch'].append(min(v for k,v in trialage.items() if k==winner[:len(k)])<=20)
        for key,vals in early.items():
            stability['case' if person in cases else 'control',key].append(np.mean(vals))
        r['has_single'] = min((v for k,v in age.items() if len(k)==1),default=np.inf)
        r['lag'] = cases.get(person,0)-r[1]
        r['branch_lag'] = cases.get(person,0)-r['branch']
    assert len(results)==75
    records=[]
    specs = [('any_by_'+str(t),1,t) for t in (2,5,10,15,20,25,30,40,50,60)]
    specs += [('branch_by_20','branch',20),('direct_single_by_20','has_single',20)]
    specs += [('direct_branch_by_20','branch_single',20),('branch_first_known','branch_single_known',0),
              ('any_early_and_multi','early_multi',20)]
    specs += [('branch_by_'+str(t),'branch',t) for t in (2,5,10,15,25,30,40,50,60)]
    specs += [(f'depth_{n}',n,105) for n in range(1,5)]
    specs += [('second_by_20',2,20),('second_by_50',2,50)]
    specs += [('two_named','named_multi',105),('named_by_20','named_first',20),
              ('named_branch_by_20','named_branch',20)]
    for name,k,t in specs:
        def present(i):
            return results[i].get(k,np.inf)<=t
        cc = Counter((present(a),present(b)) for a,b in pairs)
        x,y = cc[True,False],cc[False,True]
        records.append(dict(feature=name,case=sum(map(present,cases)),control=sum(map(present,controls)),
                            both=cc[True,True],case_only=x,control_only=y,neither=cc[False,False],
                            p_exact=binomtest(x,x+y).pvalue if x+y else 1))
    save('ukctocs_paired',records)
    save('optimizer_stability',[dict(group=g,feature=k,fitted=len(v),all_early=sum(x==1 for x in v),
         mixed=sum(0<x<1 for x in v),never_early=sum(x==0 for x in v),sum_fractions=sum(v))
         for (g,k),v in stability.items()])
    save('diagnosis_ages',[dict(age=t,n=n) for t,n in sorted(Counter(cases.values()).items())])
    desc=[]
    for field in [1,2,3,4,'branch','lag','branch_lag']:
        v=np.array([results[i].get(field,np.nan) for i in cases])
        v=v[np.isfinite(v)]
        desc.append(dict(measure=field,n=len(v),median=np.median(v),q25=np.quantile(v,.25),
                         q75=np.quantile(v,.75),ge50=sum(v>=50),lt0=sum(v<0)))
    save('ukctocs_times',desc)


def growth():
    """Common change in within-variant log-VAF slope. Individual slopes are free."""
    x = pd.read_table(W/'fabre.txt').dropna(subset=['VAF'])
    omit = set(int(i) for f in ('excluded.txt','excluded2.txt') for i in (W/f).read_text().split())
    series = []
    for key,g in x.groupby(['SardID','Gene','CHR','START','REF','ALT']):
        if len(g)<3 or key[0] in omit:
            continue
        a = g.Age.to_numpy()
        if len(set(a))!=len(a):
            continue
        y = np.log((g.MUTcount_Xadj.to_numpy()+.5)/(g.TOTALcount.to_numpy()+1))
        series.append((key[0],a,y,g.VAF.max(),key[2]))
    out=[]
    for age in [60,65,70,75,80]:
        for sample in ['all','peak_ge_1pct','autosomal','two_each_side']:
            components = defaultdict(lambda:np.zeros(2))
            n=0
            for person,a,y,peak,chrom in series:
                if not min(a)<age<max(a): continue
                if sample=='peak_ge_1pct' and peak<.01: continue
                if sample=='autosomal' and str(chrom)=='X': continue
                if sample=='two_each_side' and min(sum(a<age),sum(a>=age))<2: continue
                z=np.maximum(a-age,0)
                X=np.column_stack([np.ones(len(a)),a-age])
                resid=z-X@np.linalg.lstsq(X,z,rcond=None)[0]
                components[person]+=[resid@y,resid@resid]
                n+=1
            if len(components)<5: continue
            c=np.array(list(components.values()))
            rng=np.random.default_rng(20261227)
            draws=rng.integers(len(c),size=(10000,len(c)))
            num,den=c[draws].sum(1).T
            low,high=np.quantile(num/den,[.025,.975])
            out.append(dict(knot=age,sample=sample,n_people=len(c),n_series=n,
                            delta=c[:,0].sum()/c[:,1].sum(),low=low,high=high))
    save('fabre_hinges',out)


def published():
    # Plot coordinates at 72 dpi, Fig 5C. Check actual point and tick positions.
    with pymupdf.open(W/'allofus.pdf') as doc:
        drawings=doc[7].get_drawings()
        pts=sorted((r.x0+r.x1,r.y0+r.y1) for d in drawings if d['fill']
                   and (r:=d['rect']).x1<300 and 300<r.y0<405 and 2<r.width<3)
        ticks=sorted(d['rect'].y0 for d in drawings if abs(d['rect'].x0-89.96)<.05
                     and 310<d['rect'].y0<406)
        assert len(pts)==8 and len(ticks)==5
        aou=[round((ticks[-1]-y/2)/(ticks[-1]-ticks[0])*.20,3) for _,y in pts]
    xml=BeautifulSoup((W/'PMC7891089.xml').read_bytes(),'xml')
    table=next(t for t in xml.select('table-wrap') if '16930' in t.get_text())
    rows=[list(r.stripped_strings) for r in table.select('tr')]
    bolton={}
    for r in rows:
        if len(r)==3 and '–' in r[0] and r[0][0].isdigit():
            a,b=[int(i.split()[0]) for i in r[1:]]
            bolton[int(r[0].split('–')[0])]=(b,a+b)
    assert np.sum(list(bolton.values()),axis=0).tolist()==[7216,24146]
    save('ch_prevalence',[dict(lo=i,msk20_positive=bolton[i][0],msk20_n=bolton[i][1],
                               aou_approx=aou[i//10-2]) for i in range(30,81,10)])
    xml=BeautifulSoup((W/'PMC12169786.xml').read_bytes(),'xml')
    tbl=next(t for t in xml.select('table-wrap') if '9374' in t.get_text())
    row=next(list(r.stripped_strings) for r in tbl.select('tr') if r.get_text(strip=True).startswith('AML'))
    assert [int(i.split()[0]) for i in row[1:]]==[39,39] and '24,749' in tbl.get_text()
    save('brogan',[dict(chip=1,n=9374,aml=39),dict(chip=0,n=24749,aml=39)])


def msk():
    v20,v23=[{i['patientId'] for i in json.loads((W/k).read_text())} for k in ('AGE.json','msk23ids.json')]
    assert (len(v20),len(v23))==(24146,42714)
    save('msk_release_ids',[dict(msk20=len(v20),msk23=len(v23),shared=len(v20&v23),union=len(v20|v23))])
    book=openpyxl.load_workbook(W/'msk23.xlsx',read_only=True)
    data=book['ch_data'].values
    header=next(data)
    groups=defaultdict(Counter)
    for vals in data:
        r=dict(zip(header,vals))
        age=r['PATIENT_age']
        k=min(2,r['CH_standardSilentClassification'].count('Standard'))
        cell=groups[age//5*5,k]
        cell['n']+=1
        aml='acute myeloid leukemia' in r['HEME_classification']
        cell['aml']+=int(aml)
        cell['any_heme']+=int(r['HEME_event'])
        death,note,event=(r[i] for i in ['PATIENT_daysUntilDeceased','PATIENT_daysUntilLastNote','HEME_daysToEvent'])
        # Cause-specific follow-up from the two-week landmark. If a date
        # conflicts, primary gives priority to the recorded event. Repeat
        # with strict censoring at earliest of last note or death.
        limit=death if isinstance(death,int) else note
        stop=event if r['HEME_event'] else limit
        strict=min(i for i in (event,death,note) if isinstance(i,int))
        cell['years']+=max(0,stop-14)/365.25
        cell['strict_years']+=max(0,strict-14)/365.25
        cell['strict_aml']+=int(aml and event==strict)
        cell['event_after_limit']+=int(stop>limit)
    book.close()
    assert sum(c['n'] for (a,k),c in groups.items() if k)==11735
    save('msk_followup',[dict(lo=a,standard_capped=k,**c) for (a,k),c in sorted(groups.items())])


if __name__=='__main__':
    fetch()
    for task in [incidence,timing,growth,published,msk]:
        task()
        print(task.__name__,'complete',flush=True)
