"""Paired counterfactuals using the same parameters, time evolution and initial states."""
from .engine import *
from .io import write
from .units import PARTICLES
import itertools

MEASURES=('atp','ca','hot','syn','psd','tauD','outer','comp','shield','drive','progress',
          'lost','eRate','iRate','viability','pump','flipDrive','stress','extSignal','synSignal')
def report(y,keys=MEASURES):
    return {k:float(y[...,S[k]].mean()) for k in keys}

def induction(p,load=0.,m=None,initial=None):
    if m is None:m=contact()[None,:]
    u=controls(load)
    # Exposure before the input train. Compare to a time-matched sham
    # because the baseline itself can change during the test.
    base=run(m,u,p,1/3,.002,initial=initial)
    def read(rate):
        z=run(m,controls(load,induce=rate),p,1/12,.0005,base)
        return run(m,u,p,.5,.005,z)
    paired,sham=read(20.),read(0.)
    v=lambda y:float(y[:,S['viability']].mean())
    return dict(pre=v(base),paired=v(paired),sham=v(sham),
        difference_over_pre=(v(paired)-v(sham))/v(base),lost=float(paired[:,S['lost']].mean()))

def probe_drive(x,m,p):
    """Project a surviving slow state onto the resolved electrical variables."""
    if x[S['lost']]:raise ValueError('removed contact')
    value=lambda k:x[S[k]]
    d=fast.drive(radius=m[M['radius']],length=m[M['length']],volume=m[M['volume']],
       align=m[M['align']]+p[P['shear']]*.1*value('toxin'),diff=p[P['diff']],
       load=value('toxin'),pore=p[P['poreG']],receptor=value('direct')*value('syn')/.60,
       psd=value('psd')*(1.-.26*value('toxin')),sensitization=1.+p[P['tauGain']]*value('fyn'),
       glia=value('glia'),pv=value('pvSupport'),mitochondria=value('mito'),
       ip3=.25+.45*value('toxin')+.65*value('fyn'),actinCost=value('ATPact'),flipCost=value('ATPlipid'))
    return d

def probe_initial(x,carry=False):
    value=lambda k:x[S[k]]
    y=fast.initial(atp=value('atp'),psi=value('psi'),ros=value('ros'))
    if carry:
        y[F['bulk']]=value('ca')
        y[F['nano']]=value('hot')
        y[F['mam']]=value('ca')
    return y

def functional_probe(x,m,p,carry=False):
    """Standardized one-quantum challenge. Carrying Ca is a stress test."""
    d=probe_drive(x,m,p)
    def stimulus(command):
        init=probe_initial(x,carry)
        return fast.trajectory(d,init,stimulus=command,method='Radau',tol=5.e-9,sample=.025)
    t,y=stimulus(0.)
    t2,paired=stimulus(14.)
    peak=lambda y:np.max(y[:,F['bulk']])-y[0,F['bulk']]
    return dict(early_AMPA_fC=float(y[np.argmin(abs(t-3.)),F['qAMPA']]),
        peak_EPSP_mV=float(np.max(y[:,F['vd']]+65.)),extra_Ca_uM_um3=float(y[-1,F['caExtra']]),
        paired_Ca_uM=float(peak(paired)),peak_spike_mV=float(paired[:,F['vh']].max()))

def identity(p):
    """A same-contact test under the assumptions. No replacement is allowed."""
    m=contact()[None,:]
    initial=run(m,p=p,hours=0)
    exposed=run(m,controls(50.),p,24.,.01,initial)
    rows=series(m,controls(),p,[2.,24.,72.,168.,336.],exposed,.025)
    long=run(m,controls(50.),p,240.,.025,initial)
    late=run(m,controls(),p,336.,.025,long)
    samples={}
    for name,y in [('control',initial),('tagged',exposed),('after',rows[-1])]:
        samples[name]={**functional_probe(y[0],m[0],p),
                       'paired_increment':induction(p,m=m,initial=y)['difference_over_pre']}
    delta={k:samples['after'][k]/v-1. for k,v in samples['control'].items()}
    return dict(tier=2,identity='same simulated contact, no replacement rule',
            protocol=dict(nominal_nM=50,short_hours=24,long_hours=240,wash_hours=336),
            initial=report(initial),tag=report(exposed),wash={str(t):report(y)
            for t,y in zip((2,24,72,168,336),rows)},long=report(long),long_after=report(late),
            probe=samples,relative_change=delta,worst_fraction=max(abs(z) for z in delta.values()),
            passes_five_percent=max(abs(z) for z in delta.values())<.05 and not bool(rows[-1,0,S['lost']]))

STAGES=('early','late','removed')
def stage_states(p,load=50.,m=None,step=.05,level=.85):
    if m is None:m=contact()[None,:]
    ref=run(m,p=p,hours=0)
    times=np.arange(.25,24.*21+.01,.25)
    path=series(m,controls(load),p,times,ref,step)
    def first(index):
        v=np.flatnonzero(path[:,0,S['progress']]>=index)
        return path[v[0]].copy() if len(v) else None
    return ref,dict(early=path[47].copy(),late=first(level),removed=first(1.0))

def outcome(final,ref):
    a=final[0]
    ratio=a[S['viability']]/ref[0,S['viability']]
    ps=a[S['outer']]
    prog=a[S['progress']]
    ok=not a[S['lost']] and .90<=ratio<=1.10 and ps<.06 and prog<.10
    return bool(ok),float(ratio),float(ps),float(prog)

def sequences(p,load=50.,slot=24.,wash=336.,step=.05,recovery_step=.1):
    m=contact()[None,:]
    ref,states=stage_states(p,load,m,step)
    result={'tier':2,'load_nM':load,'slot_h':slot,'wash_h':wash,'actions':ACTIONS,'stages':{}}
    def finish(state):
        y=run(m,controls(),p,wash,recovery_step,state)
        return outcome(y,ref)
    for name,y in states.items():
        if y is None:
            result['stages'][name]=None
            continue
        each={}
        for size in (1,2,3):
            sham=run(m,controls(load),p,size*slot,step,y)
            each[size]=dict(sham=finish(sham),records=[],unique=0,passed=0,alive=0,unique_passed=0)
        prefix={():y}
        for size in each:
            q=each[size]
            for order in itertools.product(range(len(ACTIONS)),repeat=size):
                action=ACTIONS[order[-1]]
                z=run(m,controls(load,action),p,slot,step,prefix[order[:-1]])
                if size<3:prefix[order]=z
                good,gain,tag,progress=finish(z)
                q['records'].append([''.join(str(i) for i in order),int(good),round(gain,6),
                             round(tag,6),round(progress,6)])
                q['passed']+=int(good)
                q['alive']+=int(progress<1)
                if len(set(order))==size:
                    q['unique']+=1
                    q['unique_passed']+=int(good)
            scores={r[0]:r[1] for r in q['records']}
            q['reversed_pairs']=[k for k in scores if scores[k] and not scores[k[::-1]]]
            q['gained_over_sham']=q['passed'] if not q['sham'][0] else 0
            q['total']=len(scores)
        result['stages'][name]=dict(hour=float(y[0,S['time']]),start=report(y),lengths=each)
    return result

def pair_check(p,orders,load=50.,slot=24.,target=.85,step=.025,wash=336.,late_at=None):
    """Match histories. The same two input windows swap positions."""
    m=contact()[None,:]
    if late_at is None:
        ref,st=stage_states(p,load,m,step,target)
        state=st['late']
    else:
        ref=run(m,p=p,hours=0)
        state=run(m,controls(load),p,late_at,step,ref)
    if state is None:return None
    outputs=[]
    for order in orders:
        temp=state.copy()
        q=[report(temp)]
        for a in order:
            advance(temp,m,controls(load,ACTIONS[a]),p,slot,step)
            q.append(report(temp))
        advance(temp,m,controls(),p,wash,max(.05,step))
        q.append(report(temp))
        outputs.append(dict(order=list(order),phases=q,end=outcome(temp,ref)))
    return outputs

