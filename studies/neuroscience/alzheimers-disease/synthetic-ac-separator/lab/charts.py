"""Synthetic chart export and measurement-channel sensitivity experiments."""
from .experiment import *
from .biology import modes,LN2
from .observations import obs,measure,ar,round_score,panel
HERE=ROOT/'charts'
# name, half-time of measurement response, assumed percent gain, visit SD (%).
# Use oriented change indices. These are hypothetical transfers, not concentrations.
EXAMPLES=[('p_tau217',60.,10.,14.),('GFAP',90.,10.,18.),
          ('YWHAG_NPTX2',14.,10.,18.),('TMS_EEG_P30',1.,10.,25.)]

def marked(p,subject,j):
    off=rng(subject.seed,100+j).normal(size=(subject.n,1))
    # One quarter common measurement variance, three quarters independent.
    nu=ar(p.date,subject.seed,60+j,3.8,.40)*subject.variability[:,None]
    return replace(p,base=p.base+.4*off,white=.5*p.white+np.sqrt(.75)*nu)

def readout(w,b,sigma,lag=None,scale=1.):
    g=measure(w,[b],lag=lag)[0]
    q=1-w.e.sc.residual
    if b.name=='cdr':raw=round_score(b.base+sigma*b.white-q*g)
    else:raw=scale*(b.base+sigma*b.white+q*g)
    return np.where(b.seen[None,:,:],raw,np.nan).astype(np.float32)

def export():
    HERE.mkdir(exist_ok=True)
    e,v=setup('D4',Scenario(),HELD,709)
    p=e.p;w=response(e,14.)
    fast,slow,mix=modes(p)
    dates=v[-1].date
    # Drug concentration is evaluated at the subinterval midpoint used
    # for the simulation. The state and visits are indexed at day + 0.5.
    row=slice(e.loc,None,len(e.dt))
    serum=obs(e.conc[row],dates)
    current=obs(e.c[row],dates)
    state=obs(w.x[row],dates)
    n=p.n
    records=dict(label=LABEL,seed=p.seed,n=n,mechanisms=CLASSES,response_half_days=14.,
        id=np.arange(1,n+1,dtype=np.int32),CL_L_per_hour=p.cl,V1_L=p.v1,V2_L=p.v2,
        PK_terminal_half_days=LN2/slow,PK_fast_half_days=LN2/fast,individual_half_days=LN2/w.k,
        baseline=p.baseline,background_slope=p.decline,relative_gain=p.response,
        marker_gain=p.sensor_gain,potency=p.potency,usual_target=e.muA,exit_day=e.schedule.exit,
        planned_pulses=e.schedule.planned,pulse_days=np.where(e.schedule.skipped,-999,e.schedule.delivered).T,
        serum_mid=serum,effective_input=1+(1-RESIDUAL)*current,A_state=1+(1-RESIDUAL)*state)
    extra=[panel(e,[-28,14,70,105,146],'cdr'),panel(e,grid('gap90',7),'digital')]
    channels=[('digital',v[0],DIGITAL,None,1.),('rapid',v[1],SENSOR,.75,1.),
              ('cdr',extra[0],CDR,None,1.),('weekly',extra[1],DIGITAL,None,1.)]
    for j,(name,lag,gain,sd) in enumerate(EXAMPLES):
        channels.append((name,marked(v[-1],p,j),sd/gain,lag,gain))
    small=[]
    for name,b,sd,lag,scale in channels:
        y=readout(w,b,sd,lag,scale)
        records[name+'_nominal']=b.days;records[name+'_day']=b.date;records[name+'_seen']=b.seen
        records[name]=y
        for i in range(10):
            for j,d in enumerate(b.days):
                small.append(dict(label=LABEL,synthetic_id=i+1,channel=name,scheduled_day=d,
                    actual_time=b.date[i,j]+.5,observed=int(b.seen[i,j]),
                    **{k:y[k0,i,j] for k0,k in enumerate(CLASSES)}))
    formats={'f':np.float32,'i':np.int16}
    records={k:np.asarray(x).astype(formats.get(np.asarray(x).dtype.kind,np.asarray(x).dtype))
             for k,x in records.items()}
    write_arrays(HERE/'charts.npz',**records)
    write_csv('example',small,HERE)
    from .observations import diff
    a=assemble(w,v).noisy(SENSOR,RESIDUAL)
    data=[]
    for key,b in zip(('digital','rapid'),v):
        data.append(np.stack([diff(np.nan_to_num(z)+b.adjustment,b.seen) for z in records[key]]))
    assert np.max(abs(a-np.concatenate(data,-1)))<1.e-5
    def pct(x):
        return {key:v for key,v in zip(['p05','p50','p95'],np.percentile(x,[5,50,95]))}
    summary=[dict(measure=k,**pct(records[k])) for k in ['V1_L','V2_L','CL_L_per_hour','PK_terminal_half_days',
                  'individual_half_days','usual_target']]
    for j,d in enumerate(v[-1].days):
        summary.append(dict(measure='input_at_'+str(d),**pct(records['effective_input'][:,j])))
    write_csv('population',summary)
    print('Saved',n,'charts and',len(small),'readable sample rows.',flush=True)

def cases(e,v,h):
    w=response(e,h)
    for name,pair,sd,lag,gain in (
        ('paired',v,SENSOR,.75,1.),('rapid_only',v[-1:],SENSOR,.75,1.),
        ('digital_only',v[:1],DIGITAL,None,1.)):
        yield name,lag,sd,gain,assemble(w,pair,lag=lag)
    for j,(name,lag,gain,sd) in enumerate(EXAMPLES):
        b=marked(v[-1],e.p,j)
        yield name,lag,sd/gain,gain,assemble(w,[v[0],b],lag=lag)

def channels():
    train={}
    E,V=setup('D4',Scenario(),TRAIN,217)
    for h in HS:
        for name,lag,sd,gain,s in cases(E,V,h):
            train.setdefault(name,[]).append(Theory.from_sample(s))
    e,v=setup('D4',Scenario(),HELD,709)
    rows=[];sens=[]
    for i,h in enumerate(HS):
        for name,lag,sd,gain,s in cases(e,v,h):
            m=train[name][i];rule=Rule.fit(m,sd)
            blind=Bank.from_models(train[name],sd)
            a,b=paired_test(s,rule,blind,sd,RESIDUAL,NREF,3000,119110+i)
            ref=reference(rule.d)
            meta=dict(channel=name,h_days=h,measurement_half_days=lag,gain=gain,visit_SD=gain*sd,
                     normalized_SD=sd,N=NREF)
            rows.append({**meta,'ac_reference':ref['ac_accuracy'],'three_reference':ref['three_accuracy'],
                      **{'fixed_'+k:w for k,w in a.items()},**{'blind_'+k:w for k,w in b.items()}})
            if name in ('paired','rapid_only','digital_only'):continue
            for effect in (1.,3.,5.,10.,15.,20.):
                ratio=sd*gain/effect
                d=design_d(m,ratio)
                sens.append(dict(channel=name,h_days=h,measurement_half_days=lag,assumed_gain=effect,
                       visit_SD=sd*gain,normalized_SD=ratio,N=NREF,N_95_power=need(d,.95,'three_power'),
                       **reference(d)))
        print('Channels at',h,'days',flush=True)
    write_csv('channels',rows);write_csv('proxy_scenarios',sens)

def measurement_grid():
    # Two axes that the available studies cannot give us jointly.
    e,v=setup('D4',Scenario(),4800,8290)
    out=[]
    for h in HS:
        w=response(e,h)
        for lag in (0.,.25,.75,1.,2.,3.,5.,7.,10.,14.,21.,30.,45.,60.,90.,180.):
            m=Theory.from_sample(assemble(w,v,lag=lag))
            for sd in (.1,.25,.5,.8,1.,1.5,2.,3.,4.,5.,6.667,8.,10.):
                d=design_d(m,sd)
                out.append(dict(h_days=h,lag_days=lag,SD_per_full_gain=sd,N=NREF,
                         N_95_power=need(d,.95,'three_power'),**reference(d)))
    write_csv('measurement_grid',out)

if __name__=='__main__':
    export()
    channels()
    measurement_grid()
