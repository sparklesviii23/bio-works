"""Shared configuration for a fully synthetic, offline experiment."""
from __future__ import annotations
from dataclasses import dataclass,asdict
from pathlib import Path
import numpy as np
import csv, json,io,os,tempfile
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'results'
LABEL='[SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]'
HS=(3.5,7.,14.,30.,90.)
HGRID=(3.,3.5,5.,7.,10.,14.,21.,30.,45.,60.,90.,120.,182.,270.,365.)
NREF=256
CLASSES=('A','B','C')
PAIRS=((0,2),(0,1),(1,2))
BASE_SEED=620239
TRAIN=12000
HELD=12000
DISC=2048
GAIN=.451/546
DECLINE=1.663/546
START=-56
DAY0=-28
DIGITAL=.35
SENSOR=.8
CDR=.83
RESIDUAL=.15
SIGMA={'D1':CDR,'D2':DIGITAL,'D3':DIGITAL,'D4':SENSOR}
UNITS={'D1':'CDR-SB points','D2':'digital, point-equivalent','D3':'digital, point-equivalent','D4':'sensor, full modulated effect'}
DESIGNS={'D1':'Six-month CDR-SB','D2':'Gap + digital','D3':'Interval crossover + digital','D4':'Paired digital + rapid sensor'}

@dataclass(frozen=True)
class Scenario:
    name:str='reference'
    residual:float=RESIDUAL
    skip:float=.045
    delay:float=.12
    miss:float=.045
    dropout:float=.065
    mixture:bool=False
    nonlinear:bool=False
    drift:float=0.
    informative:bool=False
    nonrestart:bool=False
    jitter:int=1
    sensor_lag:float=.75
    coupling:float=1.
    hidden_delay:bool=False
    calendar:bool=False
    serum:str='late'
    marker_drift:float=0.
    full_cycle:bool=False

@dataclass(frozen=True)
class Plan:
    name:str
    kind:str
    intervals:tuple[int,...]
    end:int
    scale:float=1.
    @property
    def cycle(self):return 28 if self.kind=='monthly' else 14
    def pulses(self):
        # The time origin is the most recent on-time reference pulse. A gap
        # of L runs from that pulse to the next nominal pulse at L.
        p=self.cycle
        t=np.arange(START,0,p,dtype=int).tolist()+[0]
        if self.kind=='cross':
            for n in self.intervals:t.append(t[-1]+n)
        elif self.kind=='gap':t.append(self.intervals[0])
        while t[-1]+p<=self.end+10:t.append(t[-1]+p)
        a=np.array(t,dtype=int)
        size=np.ones(len(a))
        if self.kind=='step':size[(a>0)&(a<self.intervals[0])]=self.scale
        return a,size

def plan(name):
    if name=='coarse':return Plan(name,'coarse',(),546)
    if name=='monthly':return Plan(name,'monthly',(),168)
    if name=='continuation':return Plan(name,'continuation',(),168)
    if name.startswith('gap'):
        L=int(name[3:]);return Plan(name,'gap',(L,),L+56)
    if name.startswith('step'):
        L=int(name[4:]);return Plan(name,'step',(L,),L+56,.25)
    cross={'short-first':(14,14,14,42)*2,'long-first':(42,14,14,14)*2,
           'alternate':(14,42)*3,'reverse':(42,14)*3,
           'chirp':(14,42,14,14,42,14,28)}
    if name in cross:
        a=cross[name];return Plan(name,'cross',a,sum(a))
    raise KeyError(name)

def publish(path,data):
    """Keep earlier files intact during a transient shortage of local space."""
    import errno,time
    deadline=time.monotonic()+300
    while True:
        try:
            return write_once(path,data)
        except OSError as exc:
            if exc.errno!=errno.ENOSPC or time.monotonic()>deadline:raise
            time.sleep(3)

def write_once(path,data):
    if path.exists() and path.read_bytes()==data:
        return
    path.parent.mkdir(parents=True,exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent,delete=False) as out:
        tmp=Path(out.name)
        try:
            out.write(data)
            out.flush()
            os.fsync(out.fileno())
            out.close()
            tmp.chmod(0o644)
            tmp.replace(path)
        finally:
            tmp.unlink(missing_ok=True)

def write_arrays(path,**records):
    stream=io.BytesIO()
    np.savez_compressed(stream,**records)
    publish(path,stream.getvalue())

def write_csv(name,records,folder=OUT):
    records=list(records)
    assert records
    folder.mkdir(exist_ok=True,parents=True)
    def clean(x):
        if isinstance(x,(np.floating,float)):
            if np.isposinf(x):return 'inf'
            if not np.isfinite(x):return ''
            return f'{x:.12g}'
        if isinstance(x,np.bool_):return int(x)
        return x
    with io.StringIO(newline='') as f:
        writer=csv.DictWriter(f,fieldnames=records[0],lineterminator='\n');writer.writeheader()
        for row in records:writer.writerow({k:clean(v) for k,v in row.items()})
        publish(folder/(name+'.csv'),f.getvalue().encode('utf-8'))

def read_csv(name,folder=OUT):
    with open(folder/(name+'.csv'),encoding='utf-8-sig',newline='') as f:return list(csv.DictReader(f))

def write_json(name,x,folder=OUT):
    folder.mkdir(exist_ok=True,parents=True)
    with io.StringIO() as f:
        json.dump(x,f,indent=2,ensure_ascii=False,allow_nan=False,
                  default=lambda v:v.tolist() if isinstance(v,np.ndarray) else v.item())
        f.write('\n')
        publish(folder/(name+'.json'),f.getvalue().encode('utf-8'))

def read_json(name,folder=OUT):
    return json.loads((folder/(name+'.json')).read_text())

def rng(seed:int,part:int):
    return np.random.default_rng(np.random.SeedSequence([BASE_SEED,int(seed),int(part)]))

def viewer_cache():
    """Read the exact presentation data sent to the browser."""
    html=(ROOT/'explore.html').read_text(encoding='utf-8')
    content=html.split('<script id="data" type="application/json">',1)[1]
    return json.loads(content.split('</script>',1)[0])
