"""Network check against the original published aggregate Table 2, no person records."""
from pathlib import Path
import csv, subprocess, xml.etree.ElementTree as ET, hashlib
base=Path(__file__).parent
records=list(csv.DictReader((base/'access.csv').open()))
rec=next(r for r in records if r['source']=='35023354')
doc=subprocess.check_output(['curl','-LsSf','--max-time','60','--retry','2',rec['url']])
if hashlib.sha256(doc).hexdigest()!=rec['sha256']:
    raise ValueError('PMC article changed. Reconcile manually before updating.')
root=ET.fromstring(doc)
rows=[[''.join(a.itertext()) for a in tr] for tr in root.findall('.//table-wrap')[1].findall('.//tr')]
assert rows[0][1:4]==['No SCD‐BrS (N=27)','SCD‐BrS (N=12)','Total (N=39)']
inputs=list(csv.DictReader((base/'paired_input.csv').open()))
for j,(idx,col) in enumerate([(1,3),(2,3),(3,3),(3,1),(3,2)]):
    assert f"N={inputs[j]['n']}" in rows[0][col]
    for k,var in enumerate(['AT','RT','ARI']):
        row=rows[idx+3*k]
        assert ('RVOT‐'+var) in row[0] and ('∆' in row[0])==(idx==3)
        v,sd=map(float,row[col].replace('−','-').split('±'))
        assert (v,sd)==(float(inputs[j][var]),float(inputs[j]['sd_'+var]))
print('PMC9238512 Table 2 verified 5 denominators and 15 mean/SD pairs.')
