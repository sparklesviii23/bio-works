"""Re-run discovery into a fresh directory. Only bibliographic metadata retained."""
import csv, json, pathlib, sys, subprocess, datetime, urllib.parse as u, hashlib
P=pathlib.Path(sys.argv[1])
P.mkdir(exist_ok=False)
seeds='25810336 39624903 28472282 26516000 40294736 38426305 29959160 38747976 40505939 39355588'.split()
qs={'seeds':'('+' OR '.join('EXT_ID:'+i for i in seeds)+')',
'paired':'TITLE_ABS:"Brugada syndrome" AND (TITLE_ABS:"activation recovery" OR TITLE_ABS:"repolarization gradients" OR TITLE_ABS:"electrocardiographic imaging" OR TITLE_ABS:"repolarization abnormalities" OR TITLE_ABS:"conduction delay") AND (TITLE_ABS:mapping OR TITLE_ABS:patients)',
'structural':'TITLE:"Brugada syndrome" AND (TITLE:fibrosis OR TITLE:histopathology OR TITLE:"magnetic resonance" OR TITLE:"structural abnormalities")',
'trial':'TITLE:"Brugada syndrome" AND TITLE_ABS:ablation AND (TITLE_ABS:randomized OR TITLE_ABS:randomised)',
'genetic':'TITLE:"Brugada syndrome" AND (TITLE:polygenic OR TITLE:GWAS OR TITLE:"genome-wide" OR TITLE:"genetic testing" OR TITLE:"genetic architecture")',
'update':'TITLE:"Brugada syndrome" AND FIRST_PDATE:[2025-01-01 TO 2026-12-27] AND (TITLE_ABS:repolarization OR TITLE_ABS:depolarization OR TITLE_ABS:electroanatomical OR TITLE_ABS:histology OR TITLE_ABS:"phase mapping" OR TITLE_ABS:"conduction slowing")',
'notices':'TITLE:Brugada AND (TITLE:erratum OR TITLE:retraction OR TITLE:correction OR TITLE:corrigendum OR TITLE:withdrawal)'}
base='https://www.ebi.ac.uk/europepmc/webservices/rest/'
def fetch(url):
 b=subprocess.check_output(['curl','-LsSf','--max-time','60','--retry','2',url])
 return json.loads(b),hashlib.sha256(b).hexdigest()
rows={}
with (P/'queries.csv').open('w') as f:
 w=csv.writer(f);w.writerow(['UTC','id','URL','hits','retrieved','sha256_response'])
 urls={k:base+'search?'+u.urlencode(dict(query='SRC:MED AND '+v+' AND FIRST_PDATE:[1900-01-01 TO 2026-12-27]',format='json',pageSize=1000)) for k,v in qs.items()}
 for i in ['39624903','40294736','25810336']:
  urls['cites'+i]=base+'MED/'+i+'/citations?format=json&pageSize=1000'
 for k,url in urls.items():
  data,h=fetch(url); hits=data['hitCount']; records=data['citationList']['citation'] if k.startswith('cites') else data['resultList']['result']
  w.writerow([datetime.datetime.now(datetime.timezone.utc).isoformat(),k,url,hits,len(records),h]);print(k,hits,len(records),flush=True)
  for a in records:
   key=a['source']+':'+a['id']
   if key not in rows: rows[key]=[key,a.get('pubYear',a.get('publicationYear')),a.get('title',''),[]]
   rows[key][-1].append(k)
with (P/'index.csv').open('w') as f:
 w=csv.writer(f);w.writerow(['key','year','title','queries'])
 for key,y,title,q in rows.values(): w.writerow([key,y,title,' '.join(q)])
