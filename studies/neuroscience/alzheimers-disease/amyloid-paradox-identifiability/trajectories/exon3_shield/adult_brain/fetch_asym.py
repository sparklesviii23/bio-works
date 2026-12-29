"""[OBSERVED HUMAN BRAIN] GSE118553 published array intensities and GPL10558 target audit."""
import gzip,subprocess,csv,json
from pathlib import Path
import pandas as pd
ROOT=Path(__file__).resolve().parent
cache=ROOT/'.cache';data=ROOT/'data'
BASE='https://ftp.ncbi.nlm.nih.gov/geo/'
URL='https://api.genome.ucsc.edu/getData/sequence?genome=hg38;chrom=chr17;start=45890000;end=46040000'
def fetch(name,url,limited=False):
    f=cache/name
    if not f.exists():
        p=['curl','-fsSL','--retry','3']
        if limited:p+=['--range','0-23000000']
        subprocess.run(p+[url,'-o',str(f)],check=True)
    return f
def build():
    cache.mkdir(exist_ok=True)
    f=cache/'gpl_short'
    if not f.exists():
        # The platform table comes first. Avoid downloading the full multi-study archive.
        raw=fetch('gpl_prefix',BASE+'platforms/GPL10nnn/GPL10558/soft/GPL10558_family.soft.gz',True)
        with gzip.open(raw,'rt',errors='replace') as lines, f.with_suffix('.tmp').open('w') as stream:
            for l in lines:
                stream.write(l)
                if l.startswith('!platform_table_end'):break
            assert l.startswith('!platform_table_end')
        f.with_suffix('.tmp').rename(f)
    dna=json.loads(fetch('tau_dna',URL).read_bytes())['dna'].upper()
    targets={};rows=[]
    with f.open() as stream:
        for l in stream:
            fields=l.rstrip('\n').split('\t')
            if not l.startswith('ILMN_') or fields[12] not in 'MAPT C3 C1QA C1QB C1QC FYN TYK2'.split():continue
            g=fields[12];probe=fields[0];targets[probe]=g;start=mismatch=None
            if g=='MAPT':
                seq=fields[18]
                # Local mapping audit only. At least one exact 15-base seed.
                candidates={dna.find(seq[i:i+15])-i for i in range(len(seq)-14) if dna.count(seq[i:i+15])==1}
                mismatch,b=min((sum(s!=t for s,t in zip(seq,dna[k:k+len(seq)])),k) for k in candidates)
                start=45890001+b
                assert mismatch<=1 and start>45974471
            rows.append(dict(probe=probe,symbol=g,hg38_MAPT_start=start,mismatches=mismatch))
    assert len(rows)==14
    pd.DataFrame(rows).assign(evidence='[INFERRED BOUND]').to_csv(data/'asym_probes.csv',index=False,float_format='%.0f')
    p=fetch('asym.gz',BASE+'series/GSE118nnn/GSE118553/matrix/GSE118553_series_matrix.txt.gz')
    d={}
    with gzip.open(p,'rt') as f:
        for k,*v in filter(bool,csv.reader(f,delimiter='\t')):
            if k=='!Sample_geo_accession':d['gsm']=v
            if k=='!Sample_characteristics_ch1':
                field=v[0].split(':')[0].lower()
                d[field]=[s.split(': ',1)[1].strip() for s in v]
            if k=='ID_REF':assert v==d['gsm']
            if k in targets:d[k]=[float(t) for t in v]
    t=pd.DataFrame(d).rename(columns={'individual':'donor','disease state':'condition','gender':'sex','tissue':'region'})
    assert set(targets)<=set(t)
    print(t.shape,t.donor.nunique(),t.groupby('donor').condition.nunique().max(),t.duplicated(['donor','region']).sum())
    print(t.groupby(['region','condition']).size())
    print(t[['sex','age','condition']].nunique(),t.age.value_counts().tail())
    t.assign(evidence='[OBSERVED HUMAN BRAIN]').to_csv(data/'asym.csv',index=False,float_format='%.10g')
if __name__=='__main__':build()
