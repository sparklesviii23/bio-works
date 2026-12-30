"""[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]
Indexed lossless procedural archives. One deterministic block per random seed.
"""
import argparse
import hashlib
from model import *

FROZEN={'replica2':'0f4718cb747be8c0305cc13b5bb7a67e550623c9fdc23dd5e4ea1403861f43a4',
        'discovery':'4febc22f0e880ee59c70b7ccf81d9337885fd325370423e97381488b2715115f',
        'replica1':'5a8b4dab614c08f08d5aeeab363ae9beed47e822e316b6ac3688bf6ff2cd954c'}
BANKS={'discovery':(896124,5),'replica1':(287536,42),'replica2':(413209,42)}
BLOCK=2400
PER=24
FIELDS=('visible','present','calcium','evoked','sham','spont','probe','ref','ATP','PS','E','H','survival','C','X','I','tau')
OBS=FIELDS[2:8]


def generate(bank,block):
    seed,n=BANKS[bank]
    if block not in range(n):
        raise IndexError(block)
    rng=np.random.default_rng([seed,block])
    batch=lambda:np.repeat(rng.standard_normal(BLOCK//PER),PER)
    local=lambda:rng.standard_normal(BLOCK)
    fate=rng.integers(1,4,BLOCK)
    slow=np.repeat(rng.integers(0,2,BLOCK//PER),PER).astype(bool)
    twin=np.repeat(rng.integers(0,2,BLOCK//PER),PER).astype(bool)
    noisy=rng.random(BLOCK)<.5
    reserve=np.clip(1+.071*batch()+.083*local(),.69,1.31)
    complement=np.clip(1+.16*batch()+.07*local(),.4,1.6)
    drive=np.clip(1+.12*batch()+.05*local(),.55,1.45)
    quality=1+.06*batch()
    ebias=.034*batch()
    bias=.035*batch()
    lag_gain=1+.09*batch()
    focus=.05*local()
    life=rng.random(BLOCK)
    dropout=8+rng.exponential(1,BLOCK)/np.where(noisy,.0038,.0018)
    path=micro(fate,slow=slow,twin=twin,visits=TIMES,reserve=reserve,complement=complement,gain=drive)
    data=np.zeros((BLOCK,len(TIMES),len(FIELDS)),dtype='<f4')
    for j,r in enumerate(path):
        t=r['t']
        present=life<r['survival']
        visible=present&(dropout>t)
        p=np.clip(np.where(noisy,.65,.22)*r['H'],0,.92)
        stim=rng.binomial(12,p)/12
        sham=rng.binomial(12,p)/12
        raw=r['E']*quality+ebias+.92*stim+.061*local()
        spontaneous=rng.poisson(np.broadcast_to(40*r['H'],(BLOCK,)))/40+.03*local()+bias
        lag=r['ref']*lag_gain
        probe=r['PS']+lag+.012*local()
        reference=lag+.009*local()
        # One 2.4 s mini-movie per visit sampled at 10 Hz. State resets between visits.
        ca=0.
        fluorescence=0.
        for frame in range(24):
            impulse=.54*(rng.random(BLOCK)<np.minimum(.75,.11*r['H']))
            if frame==5:
                impulse=impulse+.42*r['E']
            ca=ca*np.exp(-.1/.45)+impulse
            fluorescence=fluorescence+(ca+r['C'])/(ca+r['C']+.35)
        focus=.86*focus+.036*local()
        calcium=fluorescence/24*quality*np.exp(-.004*(t+4)+focus)+.025*local()
        series=[visible,present,calcium,raw,.92*sham,spontaneous,probe,reference]
        series.extend(r[name] for name in FIELDS[8:])
        for col,v in enumerate(series):
            data[:,j,col]=v
        data[~visible,j,2:8]=np.nan
    meta=np.column_stack([fate,slow,twin,noisy,reserve,complement,drive]).astype('<f4')
    return data,meta


def digest(data,meta):
    h=hashlib.sha256()
    for part in (TAG.encode(),str((TIMES,FIELDS)).encode(),data.tobytes(),meta.tobytes()):
        h.update(part)
    return h.hexdigest()


def chart(bank,index,data,meta):
    i=index%BLOCK
    rows=[]
    for t,values in zip(TIMES,data[i]):
        row={k:(round(float(x),6) if np.isfinite(x) else None) for k,x in zip(FIELDS,values)}
        row.update(t=t,visible=int(row['visible']))
        rows.append(row)
    return dict(tag=TAG,bank=bank,id=index+1,donor=index//PER+1,fate=int(meta[i,0]),
                slow=bool(meta[i,1]),twin=bool(meta[i,2]),noisy=bool(meta[i,3]),rows=rows)


def read(bank,index):
    file=ROOT/'charts'/(bank+'.json')
    manifest=json.loads(file.read_text())
    block=index//BLOCK
    data,meta=generate(bank,block)
    if digest(data,meta)!=manifest['blocks'][block]['sha256']:
        raise RuntimeError('Regeneration mismatch. Verify runtime versions.')
    return chart(bank,index,data,meta)


def examples():
    # A balanced sample of the first batch of records, including losses.
    data,meta=generate('discovery',0)
    records=[]
    for fate in (1,2,3):
        for visible in (1,0):
            ids=[np.flatnonzero((meta[:,0]==fate)&(data[:,-1,0]==visible)&
                 (meta[:,2]==twin)&(meta[:,1]==slow)&(meta[:,3]==noisy))[0]
                 for twin in (0,1) for slow in (0,1) for noisy in (0,1)]
            for i in ids:
                rec=chart('discovery',int(i),data,meta)
                for row in rec['rows']:
                    for key in ('present',*FIELDS[8:],'sham'):
                        row.pop(key)
                records.append(rec)
    publish(ROOT/'example.json',json.dumps(records,separators=(',',':')))


def build(save=True,materialize=False):
    for bank,(seed,n) in BANKS.items():
        stats=dict(tag=TAG,bank=bank,seed=seed,block_size=BLOCK,sites=n*BLOCK,donors=n*BLOCK//PER,
                   fields=FIELDS,times=TIMES,numpy=np.__version__,blocks=[])
        for block in range(n):
            data,meta=generate(bank,block)
            if materialize:
                np.savez_compressed(ROOT/'charts'/f'{bank}_{block:02d}.npz',tag=TAG,data=data,meta=meta,
                                    fields=FIELDS,hours=TIMES)
            stats['blocks'].append(dict(block=block,sha256=digest(data,meta),
                visible24=int(data[:,TIMES.index(24),0].sum()),visible56=int(data[:,TIMES.index(56),0].sum()),
                tagged8=int((data[:,TIMES.index(8),9]>=.10).sum())))
        encoded=json.dumps(stats,indent=2).encode()
        if hashlib.sha256(encoded).hexdigest()!=FROZEN[bank]:
            raise RuntimeError(f'{bank} changed. Check code and runtime before using new draws.')
        if save:
            publish(ROOT/'charts'/(bank+'.json'),encoded)
        print(bank,stats['sites'],sum(row['tagged8'] for row in stats['blocks']),
              stats['blocks'][0]['sha256'],flush=True)
    if save:
        examples()


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=TAG)
    parser.add_argument('--read',nargs=2,metavar=('BANK','SITE'))
    parser.add_argument('--materialize',action='store_true')
    args=parser.parse_args()
    if args.read:
        print(json.dumps(read(args.read[0],int(args.read[1])-1),indent=2))
    else:
        build(materialize=args.materialize)
