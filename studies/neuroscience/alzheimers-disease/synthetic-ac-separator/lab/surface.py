"""Compact response surfaces for the offline viewer. No random browser fits."""
from .stress import ALL
from .experiment import *
from .config import LABEL
from .observations import measure

ATTACKS=[
    ('reference','Reference conditions','Reference measurement model and visit errors.'),
    ('two_speed','Two speeds','People have 0.24× or 3.5× the chosen half-time, plus individual scatter.'),
    ('four_hill','Four Hill curves','A and C respond to two different mixtures of four smooth dose responses.'),
    ('up_20','Background drift','0.020 points per 18 months of extra benefit. A common linear trend is projected out.'),
    ('informative','Selective early pause','Stronger responders are more likely to miss the index pulse and leave early.'),
    ('wide_windows','Wide timing windows','Each dense recording block can shift by up to eight days.'),
    ('missed','Missed events','18% nominal pulse skips, 25% delays and 18% missed readings.'),
    ('joint','Combined challenge','Two speeds, four Hill components, background drift and selective early pause.'),
    ('sensor3','Sensor lag of 3 days','The rapid sensor reacts four times more slowly than its calibration.'),
    ('sensor14','Sensor lag of 14 days','The sensor is slower than the biological process at short half-times.'),
    ('alias','Delay mimics A','Only C’s rapid channel is secretly filtered until its trajectory equals A.'),
    ('input_only','Exposure-only sensor','The rapid channel follows the same input in A, B and C. Only cognition can differ.'),
    ('joint_brutal','Combined + weak sensor','Combined challenge, timing errors, misses, 50% coupling, five-day lag and twice the noise.')]
METHOD={'every_7':'Weekly','every_14':'Every 14 days','optimized_8':'8 selected','optimized_12':'12 selected',
        'optimized_16':'16 selected','optimized_20':'20 selected','fixed_182':'Every 6 months'}
CHOICES=[
   ('D4','gap90','Paired · 90-day gap',['optimized_12','optimized_8','optimized_16','optimized_20','every_7','every_14']),
   ('D1','coarse','Clinical · six-month visits',['fixed_182']),
   ('D2','gap90','Digital · 90-day gap',['every_7','every_14','optimized_12']),
   ('D3','reverse','Digital · interval crossover',['every_7','every_14','optimized_12']),
   ('D4','gap28','Paired · 28-day gap',['optimized_12','every_7','every_14']),
   ('D4','gap56','Paired · 56-day gap',['optimized_12','every_7','every_14']),
   ('D4','step90','Paired · partial step',['optimized_12','every_7','every_14']),
   ('D4','reverse','Paired · interval crossover',['optimized_12','every_7','every_14']),
   ('D4','chirp','Paired · variable intervals',['optimized_12','every_7','every_14']),
   ('D4','monthly','Paired · 28-day cycles',['optimized_12','every_7','every_14']),
   ('D4','continuation','Paired · 14-day cycles',['optimized_12','every_7','every_14'])]
def configurations():
    screen=read_csv('screen')
    locked=read_json('designs')
    configs=[]
    for i,(design,wave,title,methods) in enumerate(CHOICES):
        for j,method in enumerate(methods):
            if design=='D1':days=locked['D1']['days']
            else:
                x=next(q for q in screen if q['design']==design and q['waveform']==wave and q['method']==method)
                days=list(map(int,x['days'].split()))
            primary=(j==0 and i<4)
            if primary:assert days==locked[design]['days']
            configs.append(dict(group=i,method=METHOD[method],title=title,design=design,waveform=wave,
                                days=days,primary=primary,sigma=SIGMA[design],unit=UNITS[design]))
    return configs

def pack(rule,m):
    """Two per-subject log score means and four symmetric covariance terms."""
    w=rule.coef[[0,2]]
    base=w@m.center+rule.scores0[[0,2]]
    effect=m.signal@w.T
    z=[*base,*effect.ravel()]
    for a in [m.v0,m.v1,m.v2,m.error]:
        p=w@a@w.T
        z.extend([p[0,0],p[0,1],p[1,1]])
    return np.array(z)

def unpack(a,sigma,r):
    a=np.asarray(a)
    q=1-r
    mu=a[:2]+q*a[2:8].reshape(3,2)
    x,y,z=np.array([1.,q,q*q,sigma*sigma])@a[8:].reshape(4,3)
    return mu,np.array([[x,y],[y,z]])

def compact(x):
    return [float(f'{v:.10g}') for v in x]


def build():
    configs=configurations()
    data={};paths={};check=[]
    for group,(d,name,title,methods) in enumerate(CHOICES):
        ids=[j for j,z in enumerate(configs) if z['group']==group]
        known={}
        base=SIGMA[d]
        n=TRAIN if group<4 else DISC
        ps=plan(name)
        for key,label,note in ATTACKS:
            sc,mult=ALL.get(key,(Scenario(),1.))
            if key.startswith('sensor') or key in ('alias','input_only'):
                if d!='D4':continue
            if key=='wide_windows' and d=='D1':continue
            p=people(n,217,sc)
            e=exposure(p,ps,sc)
            views={j:panels(e,configs[j]['days'],d) for j in ids}
            if name not in paths:paths[name]={}
            keep_path=key=='reference' and name not in ('coarse',) and 'days' not in paths[name]
            if keep_path:
                sx=slice(DAY0-START,ps.end-START+1)
                row=slice(e.loc,None,len(e.dt))
                paths[name]['days']=list(range(DAY0,ps.end+1))
                paths[name]['u']=np.round(e.c[row][sx].mean(1,dtype=float),5).tolist()
                paths[name]['A']=[]
                paths[name]['pulse']=[int(t) for t in ps.pulses()[0] if DAY0<=t<=ps.end]
            for i,h in enumerate(HGRID):
                w=response(e,h)
                if keep_path:paths[name]['A'].append(np.round(w.x[row][sx].mean(1,dtype=float),5).tolist())
                for j in ids:
                    s=assemble(w,views[j])
                    m=Theory.from_sample(s)
                    if key=='reference':known[j,h]=Rule.fit(m,base)
                    rule=known[j,h]
                    z=compact(pack(rule,m))
                    data.setdefault(str(j),{}).setdefault(key,[]).append(z)
                    if i%3==1:
                        for mult2,r in [(1.,RESIDUAL),(2.6,.65)]:
                            mu,V=unpack(z,base*mult*mult2,r)
                            out=locked_normal(mu,V,NREF)
                            check.append(dict(config=j,design=d,h_days=h,scenario=key,
                                    multiplier=mult2,residual=r,N=NREF,**out))
                del w
            del e,views
        print('Viewer',title,len(ids),'schedules,',n,'participants',flush=True)
    b={'entries':configs,'attacks':[{ 'key':k,'name':v,'explanation':note,'scale':ALL.get(k,(None,1.))[1]}
                      for k,v,note in ATTACKS],'h':list(HGRID),'data':data,'paths':paths}
    write_csv('viewer_checks',check)
    return b

if __name__=='__main__':build()
