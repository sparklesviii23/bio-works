"""Compact, deterministic project artifacts. No trajectory files."""
from pathlib import Path
import json, os, numpy as np
from .schema import ROOT,OUT

def basic(x):
    if isinstance(x,np.ndarray):return x.tolist()
    if isinstance(x,np.generic):return x.item()
    if isinstance(x,Path):return str(x.relative_to(ROOT))
    raise TypeError(type(x))

def publish(path,data):
    if isinstance(data,str):data=data.encode('utf8')
    path.parent.mkdir(parents=True,exist_ok=True)
    if path.exists() and path.read_bytes()==data:return
    tmp=path.with_name('.'+path.name+'.tmp')
    try:
        tmp.write_bytes(data)
        tmp.replace(path)
    finally:tmp.unlink(missing_ok=True)

def write(name,data):
    content=json.dumps(data,default=basic,allow_nan=False,ensure_ascii=False,sort_keys=True,separators=(',',':'))+'\n'
    publish(OUT/(name+'.json'),content)
    print(name,len(content.encode()),'bytes',flush=True)

def read(name):return json.loads((OUT/(name+'.json')).read_text())

def budget():
    total=sum(p.stat().st_size for p in ROOT.rglob('*') if p.is_file())
    print('Total project bytes',total,flush=True)
    assert total<25_000_000
    return total

