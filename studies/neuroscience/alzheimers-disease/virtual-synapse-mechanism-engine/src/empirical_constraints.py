"""One parameter vector for twelve directional and quantitative challenges.

Thresholds define explicit Tier 2 challenges. They are separate from the
published measurements and from the external 24-hour check.
"""
from __future__ import annotations
from dataclasses import dataclass
from .experiments import *
from .pause import schedule,summarize,sparse_grid,run_pause
from .biological_sources import BENCHMARK_EVIDENCE,PUBLIC_SPINE_CHECK
from .io import budget,write,read
import time

# Positive margins mean that the criterion is reached. The numeric scale
# supplies the penalty when a search misses the threshold.
CRITERIA=[
 [('control_LTP','>=',.10,.10),('LTP_fraction','<=',.25,.25),('early_loss','<=',0.,1.)],
 [('gain_2h','<=',.90,.3),('gain_14d','>=',.95,.25),('long_loss','>=',1.,1.)],
 [('function','<=',.25,.25),('E_ratio','>=',1.50,.5),('intact','>=',1.,1.)],
 [('KO_E_ratio','<=',.80,.20),('KO_extra_ratio','<=',.80,.20),('same_input','>=',1.,1.)],
 [('different_neighbors','>=',1.,1.),('loss_fraction','>=',.05,.2),('loss_fraction','<=',.95,.2)],
 [('spill_ratio','>=',1.25,.25),('extra_ratio','>=',1.25,.25)],
 [('narrow_pump','<=',.75,.25),('narrow_flip','<=',.75,.25),('wide_min','>=',.90,.20),
  ('slope_ratio','>=',2.,2.)],
 [('early_PS','>=',.10,.10),('early_tag','>=',.25,.25),('wash_PS','<=',.06,.06),
  ('protected','>=',1.,1.),('long_loss','>=',1.,1.)],
 [('latency_change_h','>=',24.,48.)],
 [('direct_abs_area','<=',1.e-10,.001),('delayed_area','>=',.001,.005),
  ('opposite_min','>=',.0001,.02),('structural_retention','>=',1.,1.)],
 [('spike_ms','<=',10.,10.),('receptor_h','<=',2.,2.),('tag_h','>=',1.,5.),
  ('tag_h','<=',48.,48.),('loss_h','>=',48.,48.),('loss_h','<=',504.,168.)],
 [('brake_first','>=',1.,1.),('brake_second','<=',0.,1.),('sham','<=',0.,1.)]]

def residual(values,index):
    rows=[]
    for name,direction,threshold,scale in CRITERIA[index-1]:
        val=float(values[name])
        signed=(val-threshold)*(1 if direction=='>=' else -1)
        rows.append(dict(name=name,value=val,direction=direction,threshold=threshold,
            scale=scale,margin=signed,residual=max(0.,-signed/scale)))
    return rows

@lru_cache(maxsize=1)
def electrical():
    vals=[]
    for g in [1.,.50,.25]:
        t,x=fast.trajectory(fast.drive(glia=g),stimulus=0.)
        # Survival integral of the glutamate in the two extracellular volumes.
        mean=np.trapezoid(1.-x[:,F['cleared']]/x[0,F['glu']],t)
        vals.append(dict(glia=g,mean_clearance_ms=float(mean),
                  fraction=float(x[-1,F['caExtra']]/x[-1,F['caNMDA']]),extra=float(x[-1,F['caExtra']])))
    t,x=fast.trajectory()
    return vals,float(t[np.argmax(x[:,F['vd']])])

def energy_test(p,dt):
    out=[]
    for r in [.019,.024,.050,.055]:
        m=contact(radius=r,length=.85)[None]
        b=run(m,p=p,hours=0)
        x=run(m,controls(200.),p,72.,dt,b)
        out.append({**report(x,('atp','ATPmade','ATPneck','ATPdemand','outer','lost','exchangeRate')),
                    'radius_um':r,'pump':x[0,S['pump']]/b[0,S['pump']],
                    'flip':x[0,S['flipDrive']]/b[0,S['flipDrive']]})
    ratio=abs(out[1]['atp']-out[0]['atp'])/max(1.e-9,abs(out[3]['atp']-out[2]['atp']))
    return dict(narrow_pump=out[0]['pump'],narrow_flip=out[0]['flip'],
                wide_min=min(out[2]['pump'],out[2]['flip']),slope_ratio=ratio,at_radii=out)

def evaluate(p=None,coarse=False):
    if p is None:p=defaults()
    step=.20 if coarse else .05
    short=.02 if coarse else .005
    m=contact()[None,:]
    ref=run(m,p=p,hours=0)
    drive=lambda a:controls(a)
    case=lambda h,u,init=ref:run(m,u,p,h,step,init)
    val=lambda a,key:float(a[0,S[key]])
    scale=lambda a,k:val(a,k)/max(val(ref,k),1.e-10)
    r=[]
    c0=induction(p,0.,initial=ref)
    c1=induction(p,200.,initial=ref)
    r.append(dict(control_LTP=c0['difference_over_pre'],
            LTP_fraction=c1['difference_over_pre']/max(c0['difference_over_pre'],1.e-8),
            early_loss=c1['lost'],control=c0,exposed=c1))
    # No comparisons condition on survival across different patient sets.
    small=run(m,drive(50.),p,24.,short,ref)
    washed=case(2.,drive(0.),small)
    end=case(334.,drive(0.),washed)
    senior=case(240.,drive(50.))
    long_after=case(336.,drive(0.),senior)
    r.append(dict(gain_2h=scale(washed,'viability'),gain_14d=scale(end,'viability'),
                  long_loss=val(long_after,'lost')))
    heavy=case(72.,drive(50.))
    r.append(dict(function=scale(heavy,'viability'),E_ratio=scale(heavy,'eRate'),
                  intact=val(heavy,'locked'),E_Hz=val(heavy,'eRate'),control_Hz=val(ref,'eRate')))
    ko=run(m,controls(50.,tauSupply=0.),p,72.,step)
    r.append(dict(KO_E_ratio=val(ko,'eRate')/max(1.e-9,val(heavy,'eRate')),
         KO_extra_ratio=val(ko,'extSignal')/max(1.e-9,val(heavy,'extSignal')),
         KO_Ca=val(ko,'ca'),WT_Ca=val(heavy,'ca'),
         same_input=int(abs(val(ko,'occ')-val(heavy,'occ'))<1.e-12)))
    group=neighbors()
    n0=run(group,p=p,hours=0)
    nx=run(group,drive(10.),p,336.,step,n0)
    loss=nx[:,S['lost']]
    r.append(dict(loss_fraction=loss.mean(),different_neighbors=int(np.sum(abs(np.diff(loss)))),
                  fate=loss.astype(int).tolist(),loss_times_h=nx[:,S['death']].tolist()))
    wave,spike=electrical()
    r.append(dict(spill_ratio=wave[-1]['fraction']/wave[0]['fraction'],
          extra_ratio=wave[-1]['extra']/wave[0]['extra'],measurements=wave))
    r.append(energy_test(p,step))
    shield=case(240.,controls(50.,action='immune'))
    r.append(dict(early_PS=val(small,'outer'),early_tag=val(small,'comp'),
                  wash_PS=val(end,'outer'),protected=val(shield,'locked'),long_loss=val(senior,'lost')))
    time=[]
    for f in [.7,1.,1.3]:
        x=case(504.,controls(20.,packing=f))
        time.append(val(x,'death') if val(x,'lost') else 504.)
    r.append(dict(latency_change_h=time[0]-time[2],low_h=time[0],normal_h=time[1],high_h=time[2],censor_h=504.))
    # Direct occupancy and receptor availability, fixed before the search.
    grid=None
    trial=summarize(schedule(p,5.,dt=step,grid=grid))
    if trial['alive']:
        cols=trial['readouts']
        direct,receptors=cols['direct'],cols['receptors']
        c10=dict(direct_abs_area=abs(direct['signed_area']),delayed_area=receptors['signed_area'],
              opposite_min=min(min(direct['daily']),-max(receptors['daily'])),
              receptor_pair=receptors['difference'],direct_pair=direct['difference'],
              direct_day=direct['daily'],receptor_day=receptors['daily'],
              bound_tau_day=cols['bound_tau']['daily'],function_day=cols['function']['daily'])
    else:
        c10=dict(direct_abs_area=.001,delayed_area=0.,opposite_min=-.1,
                 unavailable='contact lost before readout')
    # A preserved contact and an absorbed one at matched end times.
    under=case(240.,controls(50.,action='clearance'))
    c10['structural_retention']=val(under,'locked')*val(senior,'lost')
    r.append(c10)
    hours=np.arange(.125,48.01,.125)
    y=series(m,drive(50.),p,hours,ref,min(.05,step))
    def hit(cond):
        ix=np.flatnonzero(cond)
        return float(hours[ix[0]]) if len(ix) else 505.
    late=case(504.,drive(50.))
    r.append(dict(spike_ms=spike,receptor_h=hit(y[:,0,S['syn']]<.90*ref[0,S['syn']]),
        tag_h=hit(y[:,0,S['comp']]>.25),loss_h=val(late,'death') if val(late,'lost') else 505.))
    order=pair_check(p,[(7,4),(4,7)],step=min(step,.125))
    if order is not None:
        _,st=stage_states(p,step=min(step,.125))
        close=case(48.,drive(50.),st['late'])
        no=case(336.,drive(0.),close)
        r.append(dict(brake_first=int(order[0]['end'][0]),brake_second=int(order[1]['end'][0]),
                     sham=int(outcome(no,ref)[0]),start_progress=val(st['late'],'progress')))
    else:r.append(dict(brake_first=0,brake_second=0,sham=1,unavailable='no late stage reached'))
    assert len(r)==len(CRITERIA)==12
    checks=[residual(result,k) for k,result in enumerate(r,1)]
    losses=np.array([max(t['residual'] for t in values) for values in checks])
    return losses,r,checks

def reality_checks(p):
    # External discrepancies are kept separate from criteria used in the search.
    m=neighbors()
    b=run(m,p=p,hours=0)
    out={}
    for d in [0.,5.,50.,200.]:
        x=series(m,controls(d),p,[2.,24.],b,.025)
        ratios=x[0,:,S['outer']]/b[:,S['outer']]
        out[str(d)]=dict(n=len(m),lost=int(x[1,:,S['lost']].sum()),above_two=int((ratios>=2.).sum()),
            retained_at_double=int(np.sum((ratios>=2.)&(x[1,:,S['lost']]==0))))
    pic=induction(p,.2)['difference_over_pre']
    no=induction(p,0.)['difference_over_pre']
    return dict(public=PUBLIC_SPINE_CHECK['+'],unmatched_inputs=out,low_dose=dict(nM=.2,
          paired_increment=pic,control=no,enhancement=bool(pic>no)),
          glia=dict(reference_ms=electrical()[0][0]['mean_clearance_ms'],
         half_ms=electrical()[0][1]['mean_clearance_ms'],published_means_ms=[4.1,8.3]))

def matrix(p):
    loss,raw,checks=evaluate(p)
    rows=[]
    for i,source in enumerate(BENCHMARK_EVIDENCE):
        rows.append(dict(**source,tier=2,metrics=raw[i],checks=checks[i],pass_model=bool(loss[i]==0.),deficit=loss[i]))
    return dict(tier=2,parameters=as_dict('P',p),scope='Directional and numerical model tests, not empirical validation',
        count=int((loss==0).sum()),deficits=loss,rows=rows,external=reality_checks(p))

def main():
    p=defaults()
    r=matrix(p)
    write('constraints',r)
    for row in r['rows']:
        print(row['id'],row['name'],'PASS' if row['pass_model'] else 'MISSED',
              [round(float(t['value']),5) for t in row['checks']],flush=True)
    write('same_contact',identity(p))
    write('orders',sequences(p))
    run_pause(p)
    budget()

if __name__=='__main__':main()

