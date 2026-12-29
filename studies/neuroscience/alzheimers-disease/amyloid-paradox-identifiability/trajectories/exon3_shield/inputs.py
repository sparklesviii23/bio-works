"""Rebuild the frozen inputs from read-only upstream tables and three public APIs."""
from pathlib import Path
import urllib.request
import json
import hashlib
import pandas as pd

ROOT = Path(__file__).resolve().parent
DATA = ROOT/'data'
NEURON = '[OBSERVED HUMAN NEURON]'
BRAIN = '[OBSERVED HUMAN BRAIN]'
API = ('https://gtexportal.org/api/v2/expression/medianJunctionExpression?'
       'datasetId=gtex_v8&gencodeId=ENSG00000186868.15&itemsPerPage=10000')
ENSEMBL = 'https://rest.ensembl.org/lookup/symbol/homo_sapiens/MAPT?expand=1;content-type=application/json'
# Conventional MAPT numbering, with untranslated E0 before E1.
PAIRS = {'J14':(1,4),'J24':(2,4),'J34':(3,4),'J23':(2,3),'J9_10':(7,8),
         'J9_11':(7,9),'J10_11':(8,9)}

def fetch(url):
    with urllib.request.urlopen(url,timeout=60) as f:
        return json.load(f)

def gtex():
    tr = next(t for t in fetch(ENSEMBL)['Transcript']
              if t['id']=='ENST00000351559')
    assert tr['Translation']['length']==441
    e = tr['Exon']
    assert [e[i]['end']-e[i]['start']+1 for i in [2,3,8]]==[87,87,93]
    ids = {f"chr17_{e[i]['end']+1}_{e[j]['start']-1}":label for label,(i,j) in PAIRS.items()}
    response = fetch(API)
    assert response['paging_info']['numberOfPages']==1
    d = pd.DataFrame(response['data'])
    assert set(d.unit)=={'read count'} and set(d.geneSymbol)=={'MAPT'}
    d = d[d.tissueSiteDetailId.str.startswith('Brain_') & d.junctionId.isin(ids)].copy()
    d['junction'] = d.junctionId.map(ids)
    assert d.shape[0]==91 and not d.duplicated(['junction','tissueSiteDetailId']).any()
    return d[['tissueSiteDetailId','junction','junctionId','median','unit','datasetId','gencodeId']].assign(evidence=BRAIN)

def build():
    DATA.mkdir(exist_ok=True)
    names = ['0N3R','1N3R','2N3R','0N4R','1N4R','2N4R','WT','KO_GFP']
    files=['human_factorial/neurons.csv','tau_state/buchholz.csv','tau_pair/human.csv','tyr29/points.csv']
    b,s,a,p = [pd.read_csv(ROOT.parent/f) for f in files]
    b=b[b.figure=='B5BC'].pivot(index='state',columns='condition',values=['mean','sem'])
    b.columns=['_'.join(c) for c in b.columns]
    s=s[s.readout=='pS262'].set_index('group')[['fold','se']]
    a=a[a.panel=='B3B'].set_index('form').value.rename('axon_ratio')
    b=b.join(s).join(a).loc[names].rename_axis('form')
    b.assign(evidence=NEURON).to_csv(DATA/'cultures.csv')
    p.assign(evidence=NEURON).to_csv(DATA/'symbols.csv',index=False)
    gtex().to_csv(DATA/'junctions.csv',index=False)
    (DATA/'upstream.sha256').write_text(''.join(hashlib.sha256((ROOT.parent/f).read_bytes()).hexdigest()+'  ../'+f+'\n' for f in files))


def structural():
    """Derive summary features in the 441-residue coordinate system."""
    info=fetch('https://rest.uniprot.org/uniprotkb/P10636.json')
    seq=info['sequence']['value']
    variants={f['featureId']:(f['location']['start']['value'],f['location']['end']['value'])
              for f in info['features'] if f['type']=='Alternative sequence'}
    iso=next(c for c in info['comments'] if c['commentType']=='ALTERNATIVE PRODUCTS')
    def form(code):
        item=next(i for i in iso['isoforms'] if code in i['isoformIds'])
        skip={i for k in item['sequenceIds'] for i in range(variants[k][0],variants[k][1]+1)}
        return ''.join(a for i,a in enumerate(seq,1) if i not in skip)
    short,long=form('P10636-7'),form('P10636-8')
    assert (len(short),len(long))==(412,441) and long[:73]+long[102:]==short
    assert long[17]==long[28]=='Y' and long[261]=='S'
    table=[]
    for insert,start,end in [('E2',45,73),('E3',74,102)]:
        piece=long[start-1:end]
        table.append(dict(isoform='P10636-8',insert=insert,start=start,end=end,
                          length=len(piece),acidic=piece.count('D')+piece.count('E'),
                          basic=piece.count('R')+piece.count('K'),
                          sequence_version=info['entryAudit']['sequenceVersion'],evidence='[INFERRED BOUND]'))
    pd.DataFrame(table).to_csv(DATA/'structure.csv',index=False)

if __name__=='__main__':
    build()
    structural()
