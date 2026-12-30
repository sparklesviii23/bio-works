"""Independent string-level verification of the quantitative publications."""
from functools import lru_cache
from hashlib import sha256
from pathlib import Path
from urllib.parse import urlsplit,unquote
from xml.etree import ElementTree as ET
import re,json
from src.io import ROOT,read,basic

@lru_cache(maxsize=None)
def source(name):
    return json.loads((ROOT/'results'/(name+'.json')).read_text())

def resolve(path):
    name,*keys=path.split('/')
    obj=source(name)
    for k in keys:
        obj=obj[int(k)] if type(obj)==list else obj[k]
    return obj

def literals(document):
    # Numeric predictions, fitted parameters, displayed scales and intervention
    # times must be bound. Skip equation definitions, identifiers, ordinal
    # markers, chemical names, unit strings and link destinations.
    text=re.sub(r'\$\$.*?\$\$','',document,flags=re.S)
    unbound=[]
    for line in text.splitlines():
        txt=re.sub(r'\$[^$]*?\$|\]\([^)]+\)|`[^`]*`','',line)
        txt=re.sub(r'Tier [123]|^\d\. |Fig(?:ure)? [1-9]|Nav1\.1|PSD-95|GluN2B','',txt)
        txt=re.sub(r'^\| (?:[0-7]{1,2}|1/[hs]) \|','',txt)
        if re.search(r'(?<![A-Za-z0-9])\d+(?:[.,]\d+)?',txt):unbound.append(txt[:160])
    assert not unbound,('unbound reported numbers',unbound[:8])

def verify_spans(body,ledger):
    last=0;parts=[];n=0
    for start,stop,path,spec in ledger['spans']:
        assert 0<=last<=start<stop<=len(body),(path,start,stop,last)
        obj=resolve(path)
        exact=format(obj,spec)
        assert body[start:stop]==exact,(path,body[start:stop][:80],exact[:80])
        if type(obj) in (float,int):n+=1
        parts.extend([body[last:start],'◆'])
        last=stop
    parts.append(body[last:])
    assert ledger['count']==len(ledger['spans'])
    assert ledger['sha256']==sha256(body.encode()).hexdigest()
    literals(''.join(parts))
    return n

def links():
    local=0;web=set()
    for path in [ROOT/'README.md',*sorted((ROOT/'paper').glob('*.md'))]:
        body=path.read_text()
        for addr in re.findall(r'\]\(([^)]+)\)',body):
            link=urlsplit(addr)
            if link.scheme:
                assert link.scheme in ('http','https') and link.netloc,addr
                web.add(addr)
                continue
            p=(path.parent/unquote(link.path)).resolve() if link.path else path
            assert p.is_relative_to(ROOT) and p.is_file(),(path,p)
            if link.fragment:
                dest=p.read_text()
                keys={re.sub(r'[^a-z0-9 _-]','',s.lower()).replace(' ','-')
                    for s in re.findall(r'^#{1,6}\s+(.+)$',dest,re.M)}
                keys.update(re.findall(r'(?:id|name)="([^"]+)"',dest))
                assert link.fragment in keys,(addr,path)
            local+=1
    assert local>0 and len(web)>30
    return local,len(web)

def tables(body):
    size=0;fence=False
    for n,line in enumerate(body.splitlines(),1):
        if line.startswith('```'):fence=not fence
        if not fence and line.startswith('|'):
            now=line.count('|')
            assert not size or now==size,(n,now,size,line[:128])
            size=now
        else:size=0
    assert not fence

def protocol():
    d=read('report')
    keys=d['protocol']
    assert keys['alpha']+keys['interval']==1.
    assert keys['limits']==[.10,.05,.025,.01]
    assert set(map(str,keys['limits']))==set(read('memory')['recovery']['cutoffs'])
    assert keys['return_days']==read('memory')['days']
    assert keys['on_days']==-read('selected_pause')['protocol']['first_day']
    assert keys['circuits']==read('obstructions')['timing']['n']
    assert keys['nominal_nM']==read('selected_contact')['protocol']['nominal_nM']
    assert keys['spread']==read('sensitivity')['upper_factor']-1.
    assert keys['wash_days']*24==336 and keys['later_days']*24==672
    measurements=read('candidate')['rows'][6]['metrics']['at_radii']
    assert [round(t['radius_um']*1000) for t in measurements]==keys['energy_radii_nm']
    engineering=''.join(d['laws'].values())
    for item in ['.10,1.0),dt/1.5','1.42','dt/9.0','2.5*u[C_energy]','+.4*u[C_energy]']:
        assert item in engineering
    for kind,body in d['laws'].items():
        assert (ROOT/'src'/(kind+'.inc')).read_text()==body

def pictures():
    from src.figures import plates
    plateset=dict(plates())
    assert len(plateset)>=6 and set(plateset)=={p.name for p in (ROOT/'figures').glob('*.svg')}
    paper=(ROOT/'paper/MANUSCRIPT.md').read_text()
    for name,value in plateset.items():
        assert name in paper and (ROOT/'figures'/name).read_text()==value,name
        doc=ET.fromstring(value)
        assert doc.tag.endswith('svg') and doc.find('{*}title') is not None
        assert doc.find('{*}desc') is not None
        assert not re.search(r'<script|<image|\bhref=|\b(?:nan|inf)\b',value,re.I)
    return len(plateset)

def verify():
    from src import reporting
    source.cache_clear();reporting.get.cache_clear()
    assert json.loads(json.dumps(reporting.report_data(),default=basic,allow_nan=False))==read('report')
    protocol()
    papers=read('claims')['papers']
    assert set(papers)==set(reporting.DOCS)
    total=0;bound=0
    for name,log in papers.items():
        body=(ROOT/'paper'/(name+'.md')).read_text()
        bound+=verify_spans(body,log)
        total+=log['count']
        target,newrefs=reporting.article(name)
        assert body==target and newrefs==log['spans']
        tables(body)
    local,web=links()
    return dict(bound=total,numeric=bound,plots=pictures(),local_links=local,external_links=web)

if __name__=='__main__':print(verify())
