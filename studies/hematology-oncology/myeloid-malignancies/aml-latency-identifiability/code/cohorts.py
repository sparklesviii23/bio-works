"""Human cohort reductions. Use only baseline cohorts for model calibration."""
import os, re, glob, csv, json, ast
from pathlib import Path
from collections import Counter, defaultdict
import pandas as pd
import numpy as np
from bs4 import BeautifulSoup
import openpyxl

ROOT=Path(__file__).resolve().parent
W=ROOT/'work'
D=ROOT/'audit'
D.mkdir(exist_ok=True)
genes=['DNMT3A','TET2','ASXL1','SF3B1','SRSF2','U2AF1','IDH1','IDH2','TP53','NPM1','FLT3']
classes=['DNMT3A','TET2','Splice','Other']
def group(g):
    return g if g in classes[:2] else ('Splice' if g in genes[3:6] else 'Other')

def get(k):
    return json.loads((W/k).read_text())

def save(k,data):
    pd.DataFrame(data).to_csv(D/(k+'.csv'),index=False,float_format='%.10g')

def registry():
    h=BeautifulSoup((W/'seer17.html').read_bytes(),'html.parser')
    ages=[]
    for r in h.select('table')[1].select('tr'):
        row=list(r.stripped_strings)
        if len(row)==10 and (row[0].startswith('<') or row[0][:1].isdigit()):
            label=row[0]
            a=int(re.search(r'\d+',label)[0]) if '<' not in label else 0
            end=1 if a==0 else (5 if a==1 else (a+5 if a<85 else None))
            ages.append(dict(label=label,lo=a,mid=(a+end)/2 if end else np.nan,
                             both=float(row[1]),male=float(row[2]),female=float(row[3])))
    t=pd.DataFrame(ages)
    assert len(t)==19 and t.iloc[-1].lo==85
    scores=[]
    for sex in ['both','male','female']:
        z=t[t.mid.notna()]
        x=np.log(z.mid.to_numpy())
        y=np.log(z[sex].to_numpy())
        t.loc[z.index,'slope_'+sex]=np.gradient(y,x)
        for start in [20,40,50]:
            for deg in [1,2]:
                keep=z.lo>=start
                xx=x[keep]-np.log(60)
                yy=y[keep]
                poly=np.polyfit(xx,yy,deg)
                res=yy-np.polyval(poly,xx)
                cv=[yi-np.polyval(np.polyfit(np.delete(xx,i),np.delete(yy,i),deg),xx[i]) for i,yi in enumerate(yy)]
                scores.append(dict(sex=sex,start=start,degree=deg,k60=poly[-2],
                       curvature=2*poly[0] if deg==2 else 0,log_rmse=np.mean(res**2)**.5,
                       loo_log_rmse=np.mean(np.square(cv))**.5))
    save('seer_all',t)
    save('power',scores)
    life=pd.read_excel(W/'life.xlsx',header=None).iloc[3:104,1:3].astype(float)
    life.columns=['qx','lx']
    life.insert(0,'age',np.arange(101))
    assert life.lx.is_monotonic_decreasing
    save('life',life)

def logodds(v):
    v=np.clip(np.asarray(v)*2,1e-5,.999)
    return np.log(v/(1-v))

def longitudinal():
    rows=[]
    def record(study,person,g,a,v,depth):
        order=np.argsort(a)
        a,v,depth=[np.asarray(z,dtype=float)[order] for z in [a,v,depth]]
        if len(a)<2 or a[-1]<=a[0] or np.any(~np.isfinite(v)) or v.max()>=.45:return
        # First-to-last secants reduce the impact of uneven visit spacing.
        if study=='Fabre':
            v=(v*depth+.5)/(depth+1)
        if study=='LBC':
            v=(v*depth+.5)/(depth+1)
        dt=a[-1]-a[0]
        if dt<.5:return
        rows.append(dict(study=study,person=str(person),gene=g,group=group(g),start=a[0],
                         end=a[-1],dt=dt,v1=v[0],v2=v[-1],peak=v.max(),depth=depth.mean(),
                         growth=(logodds(v[-1])-logodds(v[0]))/dt))
    x=pd.read_table(W/'fabre.txt')
    omit=set(int(k) for f in ['excluded.txt','excluded2.txt'] for k in (W/f).read_text().split())
    x=x[~x.SardID.isin(omit)]
    counts=dict(fabre_people=x.SardID.nunique(),fabre_rows=len(x),fabre_measured=x.VAF.count())
    for k,d in x.groupby(['SardID','Gene','CHR','START','REF','ALT']):
        record('Fabre',k[0],k[1],d.Age,d.MUTcount_Xadj/d.TOTALcount,d.TOTALcount)
    z=pd.read_table(W/'replicates.txt')
    cv=[]
    for _,g in z.groupby(['SardID','Phase','variant']):
        if len(g)<2:continue
        p=(g.MUTcount.sum()+.5)/(g.TOTALcount.sum()+1)
        cv.append(dict(mean=p,observed_variance=g.VAF.var(),binomial=p*(1-p)*(1/g.TOTALcount).mean()))
    save('replicates',cv)
    b=pd.read_table(W/'bick.txt')
    counts['bick_trajectories']=len(b)
    for i,r in b.iterrows():
        record('BioVU',i,r.Gene,[r.BaselineAge,r.BaselineAge+r['deltaT(years)']],[r.VAF1,r.VAF2],[np.nan]*2)
    x=pd.read_table(W/'lbc.tsv.gz')
    counts.update(lbc_people=x.participant_id.nunique(),lbc_calls=len(x))
    old=x.participant_id.str.contains('LBC21')
    x['age']=np.where(old,79,70)+3*(x.wave-1)
    x=x[(~old|(x.wave>1))&(x.DP>0)&x.PreferredSymbol.isin(genes)]
    # A conservative sensitivity subset, not the Robertson LiFT call set.
    # Select on peak evidence once per allele. Retain low-count follow-up waves.
    x=x[(x.HasSeqDirBias!='Yes')&(x.gnomAD_AF.fillna(0)<.001)&
        (x.FunctionalStatus!='Likely_Non_Somatic')&x.Variant_Classification.isin([
        'Missense_Mutation','Frame_Shift_Del','Frame_Shift_Ins','Nonsense_Mutation',
        'Splice_Site','In_Frame_Ins','In_Frame_Del','Nonstop_Mutation'])]
    counts['lbc_qc_rows']=len(x)
    for k,d in x.groupby(['participant_id','PreferredSymbol','chromosome','position','reference','mutation']):
        d=d.sort_values('DP').drop_duplicates('wave',keep='last')
        if not ((d.AF>=.02)&(d.UAO>=3)).any():continue
        record('LBC',k[0],k[1],d.age,d.AF,d.DP)
    x=pd.DataFrame(rows)
    l=x[x.study=='LBC']
    counts.update(lbc_retained=len(l),lbc_retained_people=l.person.nunique())
    x.to_csv(W/'trajectories.csv',index=False)
    save('longitudinal_counts',[counts])
    summary=[]
    for lod in [0,.005,.01,.02]:
        for (src,g),d in x[x.peak>=lod].groupby(['study','group']):
            for label,y in [('all',d),('before65',d[d.end<=65]),('after65',d[d.start>=65])]:
                if y.empty:continue
                summary.append(dict(study=src,group=g,lod=lod,period=label,n=len(y),median=y.growth.median(),
                    mean=y.growth.mean(),sd=y.growth.std(),q25=y.growth.quantile(.25),q75=y.growth.quantile(.75)))
    save('growth',summary)
    save('individual_genes',[dict(study=s,gene=g,n=len(y),median=y.growth.median(),
                   min_start=y.start.min(),max_end=y.end.max())for (s,g),y in x.groupby(['study','gene']) if g in genes])

def splitval(a):
    if a in ['NULL','NA',None]:return []
    if isinstance(a,str) and a.startswith('c('):
        return [v.strip(' "') for v in a[2:-1].split(',')]
    return [a]

def attr(f):
    return {i['patientId']:i['value'] for i in get(f)}

def msk():
    a,c,r,t,n=map(attr,['msk_a','msk_c','msk_r','msk_t','msk_cnt'])
    radiation=attr('msk_xrt') # RADIOTHERAPY_TX describes radioisotopes only
    ids={x['patientId'] for x in get("msk23ids.json")}
    assert len(set(a)&ids)==23198
    table=[]
    calls=[]
    for i,v in a.items():
        tx='unknown'
        if 'Yes' in (c.get(i),r.get(i),radiation.get(i)): tx='exposed'
        elif c.get(i)==r.get(i)==radiation.get(i)=='No' and t[i]=='Untreated':tx='naive'
        elif c.get(i)==r.get(i)==radiation.get(i)=='No':tx='no_chemo_RT_other'
        table.append(['MSK20',i,int(float(v)),tx,int(n.get(i,0))])
    for g in genes:
        for i in get('msk_'+g+'.json'):
            assert i['gene']['hugoGeneSymbol']==g
            calls.append(['MSK20',i['patientId'],g,np.nan])
    book=openpyxl.load_workbook(W/'msk23.xlsx',read_only=True)
    records=book['ch_data'].values
    next(records)
    mismatched=0
    for i,row in enumerate(records):
        tx='no_drug_record' if row[21]=='NULL' else 'recorded_drug'
        gs,vs,cs=map(splitval,[row[9],row[13],row[18]])
        table.append(['MSK23',str(i),row[2],tx,cs.count('Standard')])
        if not cs:continue
        if len(gs)!=len(cs):
            mismatched+=1
            continue
        vs=np.asarray(vs,float)
        assert np.allclose(vs,np.tile(vs[:len(cs)],len(cs)),equal_nan=True)
        vs=vs[:len(cs)]
        for g,v,k in zip(gs,vs,cs):
            if k=='Standard': calls.append(['MSK23',str(i),g,float(v)])
    book.close()
    d=pd.DataFrame(table,columns=['study','id','age','treatment','count'])
    save('msk_qc',[dict(msk20=len(a),msk23=len(table)-len(a),shared_ids=len(set(a)&ids),
                       msk23_gene_alignment_exclusions=mismatched)])
    x=pd.DataFrame(calls,columns=['study','id','gene','vaf']).merge(d,on=['study','id'],validate='m:1')
    x['group']=x.gene.map(group)
    x['age5']=x.age//5*5
    d['age5']=d.age//5*5
    x=x[x.age.between(18,95)].copy()
    d=d[d.age.between(18,95)].copy()
    save('msk_by_treatment',[dict(study=s,treatment=t,lo=a,n=len(g),single=(g['count']==1).sum(),
          multi=(g['count']>=2).sum(),calls=g['count'].sum()) for (s,t,a),g in d.groupby(['study','treatment','age5'])])
    vafs=[]
    for (s,t,a,g),p in x[x.gene.isin(genes)].groupby(['study','treatment','age5','gene']):
        m=p.vaf.dropna()
        vafs.append(dict(study=s,treatment=t,lo=a,gene=g,people=p.id.nunique(),variants=len(p),depth_available=len(m),
                         median=m.median(),p25=m.quantile(.25),p75=m.quantile(.75),lt05=(m<.005).sum() if len(m) else np.nan,
                         lt1=(m<.01).sum() if len(m) else np.nan,lt2=(m<.02).sum() if len(m) else np.nan))
    save('msk_vaf',vafs)
    save('msk_vaf_hist',[dict(study=s,treatment=t,age_decade=a,gene=g,vaf_lo=f,n=len(p)) for (s,t,a,g,f),p in
        x[x.gene.isin(genes)].groupby(['study','treatment',x.age//10*10,'gene',np.floor(x.vaf*200)/200])])
    ref=d[(d.study=='MSK20')&(d.treatment=='naive')]
    save('msk_hist',[dict(age=a,k=k,n=len(p)) for (a,k),p in ref.groupby(['age','count'])])
    counts=x[(x.study=='MSK20')&(x.treatment=='naive')].groupby(['age','group']).size().to_dict()
    save('msk_train',[dict(age=a,n=len(p),single=(p['count']==1).sum(),multi=(p['count']>=2).sum(),
                       total=p['count'].sum(),**{g:counts.get((a,g),0) for g in classes})
                      for a,p in ref.groupby('age')])

def newick(text):
    """Integer SNV branch lengths. Internal support labels are never tip IDs."""
    tokens=iter(re.findall(r"[^(),:;\s]+|[(),:;]",text))
    tok=next(tokens)
    def advance():
        nonlocal tok
        tok=next(tokens)
    def node():
        children=[]
        if tok=='(':
            advance()
            children.append(node())
            while tok==',':
                advance()
                children.append(node())
            assert tok==')'
            advance()
        name=''
        if tok not in [',',')',':',';']:
            name=tok
            advance()
        length=0.
        if tok==':':
            advance()
            length=float(tok)
            advance()
        return [name,length,children]
    tree=node()
    assert tok==';'
    return tree

def phylo():
    m=pd.read_csv(W/'summary.csv')
    donors=[]
    rows=[]
    for person,x in m.groupby('donor_id'):
        age=int(x.age.iloc[0])
        h=x[x.cell_type=='HSC']
        fs=list(W.glob(person+'_*.tree'))
        donors.append(dict(donor=person,age=age,colonies=len(x),hsc=len(h),
                       tel_median=pd.to_numeric(h.tel_length,errors='coerce').median(),tree=bool(fs)))
        if not fs or age==0:continue
        tree=newick(fs[0].read_text())
        paths={}
        def visit(t,d,ancestors):
            name,length,kids=t
            d+=length
            if not kids:
                paths[name]=ancestors+[(name,d)]
            for kid in kids:visit(kid,d,ancestors+[(id(t),d)])
        visit(tree,0,[])
        assert set(paths)<=set(x.PDID)
        paths=[paths[k] for k in sorted(set(h.PDID)&set(paths))]
        n=len(paths)
        median=np.median([p[-1][1] for p in paths])
        # Normalize shared SNV depths with a donor clock, extend tips to sampling.
        # Count independent child lineages at a section through the tree.
        for frac in [.25,.5,.75]:
            cut=median*frac
            cnt=Counter(next((k for k,d in p[:-1] if d>=cut),p[-1][0]) for p in paths)
            sizes=np.array(sorted(cnt.values(),reverse=True))
            assert sum(sizes)==n
            prob=sizes/n
            # A merger at a parent of d retained children reduces k by d-1.
            events=defaultdict(set)
            for path in paths:
                for j,(k,d) in enumerate(path[:-1]):
                    if d>=cut:events[(k,d)].add(path[j+1][0])
            total=0.
            k=n
            prev=age
            for (_,d),children in sorted(events.items(),key=lambda z:-z[0][1]):
                time=min(age,d/median*age)
                total+=k*(k-1)/2*(prev-time)
                k-=len(children)-1
                prev=time
            total+=k*(k-1)/2*(prev-age*frac)
            assert k==len(sizes)
            rows.append(dict(donor=person,age=age,n=n,fraction=frac,k=k,top10=prob[:10].sum(),
                             shannon=-np.sum(prob*np.log(prob)),evenness=-np.sum(prob*np.log(prob))/np.log(n),
                             shared=(sizes*(sizes-1)).sum()/n/(n-1),
                             ne_times_generation=total/(n-k) if k<n else np.inf,mergers=n-k))
    save('mitchell',rows)
    save('donors',donors)

def diagnoses():
    sv=get('sv.json')
    full=[];qc=[]
    for study in ['beat','tcga']:
        beat=study=='beat'
        age=pd.DataFrame(get(study+'age'))
        age['age']=pd.to_numeric(age.value,errors='coerce')
        seq=set(get(study+'sequenced'))
        if beat:
            codes=pd.DataFrame(get('beatONCOTREE_CODE'))
            aml=codes[codes.value=='AML']
            qc.append(dict(study=study,samples=len(codes),people=codes.patientId.nunique(),
                           aml_samples=len(aml),aml_people=aml.patientId.nunique()))
            for file,col in [('beatONCOTREE_CODE','type'),('beatstage','stage'),('beatFLT3_ITD','itd')]:
                age[col]=age.sampleId.map({r['sampleId']:r['value'] for r in get(file)})
            age=age[(age.type=='AML')&age.age.notna()].copy()
            age['priority']=age.stage!='Initial Diagnosis'
            age['unsequenced']=~age.sampleId.isin(seq)
            age=age.sort_values(['priority','unsequenced','sampleId']).drop_duplicates('patientId')
        else:
            qc.append(dict(study=study,samples=len(age),people=age.patientId.nunique(),
                           aml_samples=len(age),aml_people=age.patientId.nunique()))
        age=age.dropna(subset=['age'])
        assert age.patientId.is_unique
        for g in genes:
            mut=get(study+'_'+g+'.json')
            assert all(i['gene']['hugoGeneSymbol']==g for i in mut)
            key='sampleId' if beat else 'patientId'
            age[g]=age[key].isin({i[key] for i in mut})
        age['FLT3_mutation']=age.FLT3.copy()
        if beat:
            age['FLT3_ITD']=age.itd.eq('Positive')
            age['FLT3']|=age.FLT3_ITD
        age['sequenced']=age.sampleId.isin(seq) if beat else age.patientId.isin([q[:12] for q in seq])
        age['Splice']=age[genes[3:6]].any(axis=1)
        age['IDH']=age[['IDH1','IDH2']].any(axis=1)
        age['NPM1_FLT3']=age[['NPM1','FLT3']].any(axis=1)
        sub=[i for i in sv if (i['studyId']=='aml_ohsu_2022')==beat]
        recurrent=[{'RUNX1','RUNX1T1'},{'CBFB','MYH11'},{'PML','RARA'},{'DEK','NUP214'},
                   {'BCR','ABL1'},{'PICALM','MLLT10'}]
        def select(i):
            pair={i['site1HugoSymbol'],i['site2HugoSymbol']}
            return pair in recurrent or bool({'KMT2A','NUP98','MECOM'} & pair)
        age['any_fusion']=age[key].isin({r[key] for r in sub})
        age['recurrent_sv']=age[key].isin({r[key] for r in sub if select(r)})
        if beat:
            cyto=age.sampleId.map({r['sampleId']:r['value'] for r in get('beatKARYOTYPE')})
        else:
            cyto=age.patientId.map(attr('tcgacyto'))
        # Cytogenetic proxies for recurrent rearrangements, not verified transcripts.
        proxy=cyto.fillna('').str.lower().str.replace(' ','').str.contains(
            r't\((?:8;21|15;17|16;16|9;11|6;9|9;22)\)|inv\(16\)|(?:inv\(3\)|t\(3;3\))\(q21[^)]*q26')
        age['recurrent']=age.recurrent_sv|proxy
        age['any_fusion']|=age.recurrent
        age['study']=study
        age['primary']=age.stage=='Initial Diagnosis' if beat else True
        qc[-1].update(known_age=len(age),diagnostic=int(age.primary.sum()),
                      sequenced=int(age.sequenced.sum()),cyto_available=int(cyto.notna().sum()),
                      added_by_cyto=int((proxy&~age.recurrent_sv).sum()))
        full.append(age)
    save('diagnosis_qc',qc)
    a=pd.concat(full)
    dist=[];sizes=[]
    for s,x in a.groupby('study'):
        for label,y in [('all',x),('diagnostic',x[x.primary])]:
            for g in ['all','sequenced',*genes,'Splice','IDH','NPM1_FLT3','any_fusion','recurrent','without_recurrent',
                      'recurrent_sv','FLT3_mutation']+(['FLT3_ITD'] if s=='beat' else []):
                p=y if g=='all' else y[~y.recurrent if g=='without_recurrent' else y[g]]
                sizes.append(dict(study=s,set=label,gene=g,n=len(p),median=p.age.median(),q25=p.age.quantile(.25),
                                  q75=p.age.quantile(.75),under20=(p.age<20).sum()))
                for age,n in p.age.value_counts().sort_index().items():
                    dist.append(dict(study=s,set=label,gene=g,age=age,n=n))
    save('diagnosis_histogram',dist)
    save('diagnosis_summary',sizes)

def validation():
    frames=[]
    u=pd.read_csv(W/'uk_calls.csv',encoding='latin1')
    u=u[u.variant_type.isin(['SNV','Deletion','Insertion','Complex','ITD'])].copy()
    u['person']=u['sample name'].str.replace('_s[0-9]+$','',regex=True)
    u['mut']=u[['chromosome','start','REF','ALT']].astype(str).agg('_'.join,axis=1)
    u['v']=pd.to_numeric(u.iloc[:,12],errors='coerce')
    u['case']=u.person.str.startswith('C92')
    u['age']=u.age_sample_taken
    frames.append(('UKCTOCS',u))
    epic=[]
    for sheet in [0,1]:
        a=pd.read_excel(W/'epic-1.xlsx',sheet_name=sheet,header=3)
        v=pd.read_excel(W/'epic-2.xlsx',sheet_name=sheet,header=3)
        if sheet==0:
            a['Sample ID']=a.Sample
            a['Individual ID']=a.Sample
        a['age']=a.iloc[:,3 if sheet==0 else 22]
        a['person']=a['Individual ID']
        assert set(a.Group.str.casefold())=={'control','pre-aml'}
        a['case']=a.Group.str.casefold()=='pre-aml'
        assert a['Sample ID'].is_unique
        assert (v['Sample ID'].map(a.set_index('Sample ID').Group).str.casefold()==v.Group.str.casefold()).all()
        v['mut']=v[['Chromosome','Position','WT','MT']].astype(str).agg('_'.join,axis=1)
        z=a[['Sample ID','person','case','age']].dropna(subset=['Sample ID']).merge(
               v[['Sample ID','mut','VAF','Gene']],on='Sample ID',how='left')
        z=z.rename(columns={'VAF':'v','Gene':'gene'})
        frames.append(('EPIC_v' if sheet else 'EPIC_d',z))
    rows=[];slopes=[]
    for study,z in frames:
        z['age']=pd.to_numeric(z.age,errors='coerce')
        z['v']=pd.to_numeric(z.v,errors='coerce')
        for case,g in z.groupby('case'):
            for lod in [.005,.01,.02]:
                x=g[g.v>=lod].groupby('person').mut.nunique()
                rows.append(dict(study=study,case=case,lod=lod,listed_people=g.person.nunique(),
                          positive=len(x),multiple=(x>=2).sum(),distinct_age_repeat=(g.groupby('person').age.nunique()>=2).sum()))
            for (p,m),h in g.dropna(subset=['mut','v','age']).groupby(['person','mut']):
                h=h.sort_values('age')
                dt=h.age.iloc[-1]-h.age.iloc[0]
                if dt<1 or h.v.max()>=.45 or h.v.min()<=0:continue
                slopes.append(dict(study=study,case=case,group=group(h.gene.iloc[0]),start=h.age.iloc[0],
                         end=h.age.iloc[-1],growth=(logodds(h.v.iloc[-1])-logodds(h.v.iloc[0]))/dt))
    save('validation_counts',rows)
    pd.DataFrame(slopes).to_csv(W/'valslopes.csv',index=False)
    save('validation_slopes',pd.DataFrame(slopes).groupby(['study','case','group']).growth.agg(['size','median','mean']).reset_index())

if __name__=='__main__':
    for action in [registry,longitudinal,msk,phylo,diagnoses,validation]:
        action()
        print(action.__name__,'complete')

