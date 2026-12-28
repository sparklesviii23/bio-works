"""Reconcile local citation records, provenance, source hashes and quantitative claims."""
import csv,json,re,hashlib
from pathlib import Path
R=Path(__file__).resolve().parents[1]
def js(p):return json.loads((R/p).read_text())
def csvrows(p):return list(csv.DictReader((R/p).open()))
def digest(p):return hashlib.sha256((R/p).read_bytes()).hexdigest()
def write(p,rows):
    with (R/p).open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
def comparable(rows):
    if not rows or len({(r['origin'],r['endpoint'],r['horizon'],r['population']) for r in rows})!=1:
        raise ValueError('incompatible provenance, endpoint, horizon or population')
    if rows[0]['origin'] not in {'human','synthetic'} or any(r['horizon'] is None for r in rows):
        raise ValueError('missing origin or time support')
    return rows
def audit():
    docs=[*sorted((R/'manuscripts').glob('*.tex')),R/'presentation/ten_minutes.tex']
    papers='\n'.join(p.read_text() for p in docs)
    index={}
    for file in ['epidemiology/screen.csv','literature/brs/sources.csv']:
        for j,r in enumerate(csvrows(file),2):index[r['pmid']]=file+':'+str(j)
    citations=[]
    for pmid in sorted(set(re.findall(r'(?<![\w.])\d{8}(?!\w)',papers))):
        citations.append(dict(reference=pmid,source=index[pmid],url=f'https://pubmed.ncbi.nlm.nih.gov/{pmid}/'))
    registry=['epidemiology/report.md','validation/zenodo_methods.md','simulations/protocol.md']
    for doi in sorted(set(re.findall(r'\\doi\{([^}]+)\}',papers))):
        citations.append(dict(reference=doi,source=next(p for p in registry if doi in (R/p).read_text()),url='https://doi.org/'+doi))
    for url in set(re.findall(r'\\href\{(https?://[^}#]+)\}',papers)):
        assert url.startswith('https://arxiv.org/abs/') and url.split('/')[-1] in (R/'mathematics/A_proofs.md').read_text()
        citations.append(dict(reference=url.split('/')[-1],source='mathematics/A_proofs.md',url=url))
    assert len(citations)>=30
    write('results/citations.csv',citations)
    for paper in docs:
        for pic in re.findall(r'\\(?:fig|includegraphics)(?:\[[^]]*\])?\{([^}]+)\}',paper.read_text()):
            if '#' not in pic:assert (paper.parent/pic).is_file(),pic
    for p,kind in [('music','public human participant analysis'),('zenodo_analysis','human_derived_ecg'),('zenodo_serial','human_automated_ecg'),('zenodo_huca','human_waveform')]:
        assert js(('statistical_analysis/' if p=='music' else 'results/')+p+'.json')['kind']==kind
    for p in ('simulation','adequacy','challenge'):assert js('results/'+p+'.json')['origin']=='synthetic'
    m=js('statistical_analysis/music.json')
    for t in ('12m','36m'):
        for g in 'HL':
            assert abs(m[t]['groups'][g]['CIF_scd']-js('results/zenodo_music_audit.json')[t]['cif_ipcw'][g])<1e-12
    ledger=[]
    seen=set()
    for r in csvrows('results/numerical_claims_audit.csv'):
        p=r['source'];assert digest(p)==r['source_sha256']
        if r['id'] in seen:continue
        seen.add(r['id'])
        if p in ['results/simulation.json','results/adequacy.json','results/challenge.json']:origin,rev='synthetic','independent_reviews/simulation.md'
        elif 'zenodo_music' in p or 'statistical_analysis' in p or 'independent.json' in p or 'epidemiology/' in p:origin,rev='cohort or published input, reconstruction or stated sensitivity','independent_reviews/final_A.md'
        else:origin,rev='human summary or measurement analysis','independent_reviews/final_B.md'
        ledger.append(dict(id=r['id'],version='V2',location=r['template']+' @'+r['slot']+'@',result=r['value'],dependency=p,origin=origin,review=rev,status='source digest matched',limit='See input methods and scope in linked review. No causal inference.'))
    write('results/evidence_ledger.csv',ledger)
    print(len(citations),'citation records resolved locally,',len(ledger),'distinct computed manuscript and talk slots')
if __name__=='__main__':audit()
