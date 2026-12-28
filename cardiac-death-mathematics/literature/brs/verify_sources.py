"""Recheck DOI and correction metadata for the selected evidence set."""
from pathlib import Path
import urllib.parse as u, json, csv, subprocess, sys, datetime, hashlib, concurrent.futures
def get(url):
    return subprocess.check_output(['curl','-LsSf','--max-time','35','--retry','1',url])
def check(i):
    url='https://www.ebi.ac.uk/europepmc/webservices/rest/search?'+u.urlencode(dict(query='EXT_ID:'+i+' AND SRC:MED',format='json',resultType='core',pageSize=1))
    r=json.loads(get(url))['resultList']['result'][0]
    doi=r['doi']
    try:
        for path in dict.fromkeys([doi,u.quote(doi,safe=''),doi.upper(),u.quote(doi.upper(),safe='')]):
            try:
                c=json.loads(get('https://api.crossref.org/works/'+path))['message']
                break
            except subprocess.CalledProcessError:
                continue
        else: raise ValueError('no Crossref metadata')
        assert c['DOI'].lower()==doi.lower()
        info=[c.get('title',[''])[0],json.dumps(c.get('update-to',[])),json.dumps(c.get('updated-by',[]))]
    except Exception as e: info=['ERROR '+str(e),'','']
    return [i,r.get('pmcid',''),doi,r.get('authorString','').split(',')[0],r['pubYear'],r['title'],r['journalInfo']['journal']['medlineAbbreviation'],r.get('pageInfo',''),r.get('isRetracted','NA'),json.dumps(r.get('commentCorrectionList',{})),*info,'https://pubmed.ncbi.nlm.nih.gov/'+i+'/',url,datetime.datetime.now(datetime.timezone.utc).isoformat()]
if __name__=='__main__':
    with open(sys.argv[1],'x') as f, concurrent.futures.ThreadPoolExecutor(3) as pool:
        w=csv.writer(f); w.writerow('pmid pmcid doi first year title journal pages epmc_retracted linked_notices crossref_title update_to updated_by pubmed europepmc UTC'.split())
        for row in pool.map(check,Path('pmids.txt').read_text().split()):w.writerow(row);f.flush()
