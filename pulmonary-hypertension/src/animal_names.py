"""Cross-reference publication years and drug names. No procedures or individual records."""
from pathlib import Path
import re, json, hashlib, csv, unicodedata, zipfile, xml.etree.ElementTree as ET
import pandas as pd
from common import save
from animal_query import registry

review=["terguride","nilotinib","aspirin","simvastatin","atorvastatin","aviptadil","imatinib","sorafenib","selonsertib","tacrolimus","pioglitazone","ubenimex","racecadotril","anakinra","ambrisentan","spironolactone","fulvestrant","tocilizumab","jtt-251"]
aliases={
 "aspirin":["acetylsalicylic acid","acetyl salicylic acid","asa"],
 "aviptadil":["vaso active intestinal peptide","vasoactive intestinal peptide","vip"],
 "imatinib":["sti571","qti571","av-101","av101"],
 "tacrolimus":["fk506","fk-506"],
 "terguride":["terguride"],
 "sirolimus":["rapamycin","abi-009"],
 "apelin":["apelin-13","pyr1 apelin-13"],
 "dehydroepiandrosterone":["dhea"],
 "acetylcysteine":["n-acetylcysteine","n acetylcysteine"],
 "tetrahydrobiopterin":["sapropterin"],
 "sodium nitrite":["nano2","air001"],
 "dichloroacetate":["diloroacetate","dca"],
 "l-arginine":["arginine"],
 "estradiol":["17β estradiol","17 β estradiol"],
 "tracleer":["bosentan"]
}
def norm(s):return ' '.join(re.sub('[^\\w]+',' ',unicodedata.normalize("NFKC",s).casefold()).split())
def labels():
    p=Path("input/animal_labels.tsv")
    assert hashlib.sha256(p.read_bytes()).hexdigest()=="f853f7aefa8bfaac6994c1b9cd7d6f7ab2f207fe3f9ca5b9e7bf23ef54f3bf47"
    d=pd.read_table(p,dtype={"item":str},keep_default_na=False)
    assert len(d)==409 and d.row.is_unique
    return d

def phrases(d):
    # First compare all tokens and contiguous names with all corresponding intervention fields.
    q=set()
    for s in d.item:
        t=norm(s).split()
        for i in range(len(t)):
            for j in range(i+1,min(i+5,len(t))+1):
                name=" ".join(t[i:j])
                if len(name)>=5:q.add(name)
    return q

def records():
    rows=[]
    entries=registry()
    for e in entries:
        p=e['protocolSection']
        ids=p['identificationModule']
        st=p['statusModule']
        design=p['designModule']
        info=design.get('designInfo',{})
        dat=dict(nct=ids['nctId'],acronym=ids.get('acronym',''),status=st['overallStatus'],
          title=ids['briefTitle'],start=st.get("startDateStruct",{}).get("date",""),last=st['lastUpdatePostDateStruct']['date'],
          conditions=" | ".join(p.get('conditionsModule',{}).get('conditions',[])),
          allocation=info.get('allocation',''),model=info.get('interventionModel',''),purpose=info.get('primaryPurpose',''),
          enrolled=design.get('enrollmentInfo',{}).get('count'),phase=" + ".join(design.get('phases',[])),results=e.get('hasResults',False))
        v=p.get('armsInterventionsModule',{}).get('interventions',[])
        names=[z for t in v for z in [t.get('name','')]+t.get('otherNames',[])]
        rows.append(dict(**dat,raw=names))
    return sorted(rows,key=lambda a:a["nct"])

def match(items,names):
    return {k for t in [" "+norm(label)+" " for label in items] for k in names if " "+k+" " in t}

def candidates():
    d=labels()
    r=records()
    phrases_all=phrases(d)
    terms={norm(z) for k,v in aliases.items() for z in [k]+v}
    kw=phrases_all|terms
    out=[]
    for a in r:
        m=match(a['raw'],kw)
        if m:out.append(dict(**a,match=sorted(m)))
    return out



single="""acetazolamide adenosine amlodipine bisoprolol capsaicin carvedilol celecoxib colchicine dexamethasone diltiazem doxycycline elafin enalapril enoxaparin erythropoietin felodipine fluoxetine ifetroban levosimendan losartan melatonin metformin nebivolol nifedipine nitrendipine olmesartan perindopril pirfenidone quinapril ranolazine ritonavir rosuvastatin telmisartan valsartan vardenafil warfarin"""
synonyms={
 "10-nitro-oleic acid":["10 nitro oleic acid","cxa-10","cxa10","10-nitro-9(e)-octadecenoic acid"],
 "adenosine":["adenosine"],
 "bardoxolone methyl":["bardoxolone"],
 "brain natriuretic peptide":["nesiritide"],
 "atrial natriuretic peptide":["carperitide"],
 "dimethyl fumarate":[],
 "PRX-08066":["prx08066"],
 "sodium nitrate":[],
 "sodium nitroprusside":[],
 "sodium tanshinone IIA sulphonate":["sodium tanshinone iia"],
 "compound 21":["c21","buloxibutid"],
 "nitroglycerin":["nitroglicerin"],
 "ifetroban":["ifetroban"],
 "liraglutide":[],
 "vardenafil":["levitra"],
 "fasudil":["ha-1077"],
}
def linklist():
    genes=sorted(set(review+single.split()+list(synonyms)+list(aliases))-{"tracleer"})
    key={g:{norm(q) for q in [g]+aliases.get(g,[])+synonyms.get(g,[])} for g in genes}
    d=labels()
    index={}
    for g,terms in key.items():
        w=[j for j,t in enumerate(d.item) if match([t],terms) and not (g=="sirolimus" and "ethyl)-rapamycin" in t)]
        v=d.iloc[w]
        if len(v):index[g]=v
    return key,index
def find(r):
    key,index=linklist()
    rows=[]
    for a in r:
        for g,v in index.items():
            terms=match(a['raw'],key[g])
            if not terms:continue
            y=int(a['start'][:4]) if a['start'] else 0
            before=v[v.publication_year<y]
            mct=before.model_group.isin(["MCT","both"])
            suhx=before.model_group.isin(["SuHx","both"])
            reversal=before.timing.str.contains('reversal')
            rows.append(dict(agent=g,nct=a["nct"],overlap=g in review,
                         tokens=" | ".join(sorted(terms)),start=a['start'],enrollment=a['enrolled'],
                         allocation=a['allocation'],status=a['status'],results=a['results'],purpose=a['purpose'],
                         animal_rows=len(v),earliest=v.publication_year.min(),rows_before=len(before),
                         models_before=(mct|suhx).sum(),rev_before=reversal.sum(),mct_rev=(mct&reversal).sum(),
                         suhx_rev=(suhx&reversal).sum(),title=a['title'],conditions=a['conditions']))
    return pd.DataFrame(rows)


def trial(code):
    from geo import grab
    assert re.fullmatch(r"NCT[0-9]{8}",code)
    data=json.loads(grab('https://clinicaltrials.gov/api/v2/studies/'+code,code+'.json').read_bytes())
    p=data['protocolSection']
    assert p['identificationModule']['nctId']==code
    return p,data.get("resultsSection",{})
def fetch(d):
    from concurrent.futures import ThreadPoolExecutor
    with ThreadPoolExecutor(max_workers=2) as pool:
        for i,t in enumerate(pool.map(trial,sorted(set(d.nct)))):
            if (i+1)%20==0:print("Checked",i+1,flush=True)


def compact(queries):
    key,index=linklist()
    cols=["nct","start","last","allocation","status","enrolled","purpose","results"]
    out=[]
    terms=set().union(*(key[g] for g in index))
    for q in queries:
        # Keep a sufficient projection. Exclude study descriptions and dose text.
        t=match(q["raw"],terms)
        row={k:q[k] for k in cols}
        row["tokens"]="|".join(sorted(t))
        out.append(row)
    return pd.DataFrame(out)

def write_snapshot():
    p=Path("input/animal_query.tsv")
    if p.exists():raise FileExistsError(p)
    q=compact(records())
    q.to_csv(p,sep="\t",index=False,float_format="%.0f")
    print(hashlib.sha256(p.read_bytes()).hexdigest())

def snapshot():
    assert hashlib.sha256(Path("paper/plans/animal.tex").read_bytes()).hexdigest()=="aed110d8b54e7d672f00a4355f460e22cb9cd47e2e3e0d1602cfe62af10c4bbc"
    p=Path("input/animal_query.tsv")
    assert hashlib.sha256(p.read_bytes()).hexdigest()==snapshot_digest
    r=pd.read_table(p,dtype=str,keep_default_na=False).to_dict("records")
    for a in r:
        a.update(raw=a.pop("tokens").split("|"),title="",conditions="",results=a["results"]=="True")
    return r


snapshot_digest="c0798852d03e7b8b7b18089e89e61029480f26ed15fa53660ae3704009d4d39e"
def run():
    review_file=Path("input/animal_review.tsv")
    assert hashlib.sha256(review_file.read_bytes()).hexdigest()=="4e4c56fbfcd672240ab31e9aa65f52dbf936a53037604ed251ab17531a139f13"
    screen=pd.read_table(review_file)
    allstudies=snapshot()
    d=find(allstudies).drop(columns=['title','conditions'])
    assert len(d)==150 and d.nct.nunique()==len(screen)==133
    z=d.merge(screen,on="nct",validate="m:1")
    assert (z.randomized==(z.allocation=='RANDOMIZED')).all()
    z["earlier"]=z.rows_before>0
    z["either"]=z.models_before>0
    z["reversal"]=(z.suhx_rev+z.mct_rev)>0
    z["same_year_possible"]=[int(y[:4])>=k if y else False for k,y in zip(z.earliest,z.start)]
    z["link"]="https://clinicaltrials.gov/study/"+z.nct
    save(z,"animal_trials")
    labels_frame=labels()
    count=labels_frame.groupby(["rodent","model_group","timing"]).agg(rows=("item","size"),
                  first=("publication_year","min"),last=("publication_year","max"),different_entries=("item","nunique")).reset_index()
    save(count,"animal_rows")
    key,index=linklist()
    names=[]
    for g in sorted(set(review)&set(index)):
        b=index[g]
        u=z[z.agent==g]
        c=u[(u.randomized==1)&(u.population=="PAH")]
        names.append(dict(agent=g,animal_rows=len(b),mct=b.model_group.isin(["MCT","both"]).sum(),
                 suhx=b.model_group.isin(["SuHx","both"]).sum(),reversal=b.timing.str.contains("reversal").sum(),
                 first=b.publication_year.min(),last=b.publication_year.max(),row_ids=" ".join(map(str,b.row)),
                 registry=u.nct.nunique(),RCT_PAH=c.nct.nunique(),with_earlier=c.earlier.sum(),
                 with_earlier_reversal=c.reversal.sum()))
    save(names,"animal_review")
    strict=z[(z.randomized==1)&(z.population=="PAH")]
    summary=[]
    finished=['COMPLETED','TERMINATED']
    for group,v in [("all",z),("randomized",z[z.randomized==1]),
             ("PAH or mixed",z[(z.randomized==1)&z.population.isin(['PAH','mixed'])]),
             ("PAH",strict),("PAH closed",strict[strict.status.isin(finished)]),
             ("PAH closed excluding extension",strict[strict.status.isin(finished)&(strict.nct!="NCT05557942")]),
             ("PAH closed posted",strict[strict.status.isin(finished)&strict.results])]:
        for label,mask in [("any",v.earliest>0),("same or prior",v.same_year_possible),("strict prior",v.earlier),
                      ("prior either model",v.either),("prior reversal",v.reversal),
                      ("prior MCT reversal",v.mct_rev>0),("prior SuHx reversal",v.suhx_rev>0)]:
            p=v.loc[mask]
            summary.append(dict(population=group,rule=label,studies=p.nct.nunique(),agents=p.agent.nunique(),
                    links=len(p),posted=p.loc[p.results].nct.nunique(),names=" | ".join(sorted(set(p.agent)))))
    # Membership checks. These are additions to the review, not a census.
    extra={"simvastatin":2003,"imatinib":2005}
    counter=[]
    for mixed in (False,True):
        candidates=z.population.eq("PAH")|(mixed&z.population.eq("mixed"))
        closed=z[candidates&(z.randomized==1)&z.status.isin(finished)&z.nct.ne("NCT05557942")].copy()
        for merge in ([False,True] if mixed else [False]):
            sub=closed.copy()
            if merge:
                # The design paper associates both registrations with one trial.
                ix=sub.nct.isin(["NCT02829034","NCT01839110"])
                assert ix.sum()==2 and sub.loc[ix,"agent"].eq("ranolazine").all()
                sub=sub.loc[sub.nct!="NCT02829034"]
            for enhanced in [False,True]:
                alt=[enhanced and row.agent in extra and extra[row.agent]<int(row.start[:4]) for row in sub.itertuples()]
                for flag in ['either','reversal']:
                    w=sub.loc[sub[flag]|pd.Series(alt,index=sub.index)]
                    counter.append(dict(allow_mixed=mixed,earlier_duplicate=merge,extra_sources=enhanced,rule=flag,
                                        records=w.nct.nunique(),agents=w.agent.nunique(),closed=sub.nct.nunique(),
                                        labels=" ".join(sorted(set(w.nct))),agent_names=" | ".join(sorted(set(w.agent)))))
    save(counter,"animal_additions")


    save(summary,"animal_scope")
    print("Registry, scope, agents",len(allstudies),len(strict),strict.agent.nunique())

if __name__=="__main__":run()
