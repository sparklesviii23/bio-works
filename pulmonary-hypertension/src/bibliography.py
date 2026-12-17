"""Validate PMID and PMCID targets with Europe PMC. Cache public bibliographic metadata."""
from pathlib import Path
import csv,re,requests,time,json,html,hashlib
from sources import sources
p=Path('cache/bib');p.mkdir(exist_ok=True,parents=True)
reg=Path('audit/references.csv')
reg.parent.mkdir(exist_ok=True)
def targets():
    d={}
    for k,(title,url) in sources.items():
        m=re.search(r'(?:pubmed.ncbi.nlm.nih.gov/|pmc.ncbi.nlm.nih.gov/articles/)(PMC\d+|\d+)',url)
        if m:d[k]=m[1]
    return d

def query(ids,field):
    s=' OR '.join(f'{field}:{i}' for i in ids)
    url='https://www.ebi.ac.uk/europepmc/webservices/rest/search'
    for i in range(3):
        try:
            r=requests.get(url,params={'format':'json','query':'('+s+')'+(' AND SRC:MED' if field=='EXT_ID' else ''),'pageSize':100},timeout=45)
            r.raise_for_status()
            for item in r.json()['resultList']['result']:
                for id in (item.get('pmid'),item.get('pmcid')):
                    if id and id in ids:(p/(id+'.json')).write_text(json.dumps(item))
            print(field,len(ids),'asked,',sum((p/(q+'.json')).exists() for q in ids),'found',flush=True)
            return
        except requests.RequestException as e:print(e.__class__.__name__,flush=True);time.sleep(i+1)

def doi_data(doi):
    dest=p/(hashlib.sha256(doi.encode()).hexdigest()+'.json')
    if dest.exists():return json.loads(dest.read_text())
    for url in ('https://api.crossref.org/works/','https://api.datacite.org/dois/'):
        try:
            r=requests.get(url+doi,timeout=22)
            r.raise_for_status()
            if "crossref" in url:
                data=r.json()['message']
                authors=', '.join(t['family']+' '+''.join(w[:1] for w in t.get('given','').split()) if 'family' in t else t.get('name','') for t in data.get('author',[]))
                d=dict(authorString=authors,title=' '.join(data['title']),doi=data['DOI'],journalTitle=' '.join(data.get('container-title',[])),pubYear=data['published']['date-parts'][0][0])
            else:
                data=r.json()['data']['attributes']
                d=dict(authorString=', '.join(t.get('familyName',t['name']) for t in data['creators']),title=data['titles'][0]['title'],doi=data['doi'],journalTitle=data['publisher'],pubYear=data['publicationYear'])
            assert d['doi'].lower()==doi.lower()
            dest.write_text(json.dumps(d));return d
        except (requests.RequestException,KeyError,ValueError,AssertionError):continue
    return {}

def main():
    d=targets()
    for prefix,field in [(False,'EXT_ID'),(True,'PMCID')]:
        need=[x for x in d.values() if x.startswith('PMC')==prefix and not (p/(x+'.json')).exists()]
        for i in range(0,len(need),24):query(need[i:i+24],field)
        for item in need:
            if not (p/(item+".json")).exists():query([item],field)
    dx={k:link.split('doi.org/')[-1] for k,(_,link) in sources.items() if 'doi.org/' in link}
    with reg.open('w',newline='') as h:
        w=csv.writer(h);w.writerow(['key','identifier','year','title','journal','doi','retracted_flag','url','authors'])
        for k,id in {**d,**dx}.items():
            if k in d:
                f=p/(id+'.json')
                if not f.exists():print('Missing',k,id,flush=True);continue
                z=json.loads(f.read_text())
            else:
                z=doi_data(id)
                if not z:print("Missing DOI",k,flush=True);continue
            w.writerow([k,id,z.get('pubYear'),re.sub('<[^>]+>','',html.unescape(z['title'])),z.get('journalTitle'),z.get('doi'),z.get('retracted',''),sources[k][1],z.get('authorString','')])
if __name__=='__main__':main()
