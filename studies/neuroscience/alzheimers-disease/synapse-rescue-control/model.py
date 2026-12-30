"""[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]
Split-step microdomain simulator. Time in h. Normalized units unless stated.
"""
from pathlib import Path
import json
import numpy as np

TAG = '[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]'
ROOT = Path(__file__).resolve().parent
RESULTS = ROOT/'results'
TIMES = [-4,0,4,8,12,16,24,32,36,40,48,56,64,72]
DEFAULT = dict(a=.8, c=.65, s=.55, b=0., amyloid=True, slow=False, noisy=False, fate=1, seed=123)


def publish(path,contents):
    """Preserve verified results on replay even under transient storage pressure."""
    import errno,time
    if isinstance(contents,str):
        contents=contents.encode('utf-8')
    if path.exists() and path.read_bytes()==contents:
        return
    scratch=path.with_name('.'+path.name+'.writing')
    for attempt in range(241):
        try:
            if not scratch.exists() or scratch.read_bytes()!=contents:
                scratch.write_bytes(contents)
            scratch.replace(path)
            return
        except OSError as err:
            if err.errno!=errno.ENOSPC or attempt==240:
                raise
            if attempt==0:
                print('Low disk space, retrying',path.name,flush=True)
            time.sleep(2)


def window(a,c,s):
    """Steady reduced model. Arguments in [0,1], arrays broadcast."""
    k=.032*(1-.65*a)*(1-.8*s)+.002
    f=.1+.06*a+.025*c
    D=.18+.54*(1-a)+.42*s
    L=.8+.35*c-.25*s
    G=.65*a+.45*c+.30*s-.35*c*c-.55
    H=D/L
    return dict(k=k,f=f,D=D,L=L,G=G,H=H,
                fraction=np.where((.8*k<.1*f)&(H<.60),np.clip(G,0,1),0))


def interval(a,c):
    """Strict repair, PS and noise bounds before cube clipping."""
    return ((.55-.65*a-.45*c+.35*c*c)/.30,
            (1-(.125*(.10+.06*a+.025*c)-.002)/(.032*(1-.65*a)))/.8,
            (.6*(.8+.35*c)-.18-.54*(1-a))/.57)


def lipid(x,k,f,dt=1.):
    lam=2*k+f
    value=x+(k-lam*x)*(-np.expm1(-lam*dt))/np.where(lam==0,1,lam)
    # With pure inward flow avoid subtracting two nearly equal values.
    return np.where(k==0,x*np.exp(-f*dt),value)


def invert(v1,v2,x1=.05,x2=.30):
    if x1==x2:
        raise ValueError('Different starting fractions required')
    lam=(v1-v2)/(x2-x1)
    k=v1+lam*x1
    return k,lam-2*k


def micro(fate=1, a=.8,c=.65,s=.55,b=0.,amyloid=True,slow=False,
          reserve=1.,gain=1.,complement=1.,start=8,wash=32,twin=False,
          visits=range(-4,73),dt=1.,trem2=1.,leak=.002):
    """Potential path given continued contact. Sample survival separately.
    Exact frozen-rate steps for lipid, exponential relaxations for other states.
    Fate is a delayed response phenotype, not an observed outcome.
    """
    relax=lambda d: -np.expm1(-dt/d)
    A,tau,C,ATP,PS,E,H,X,I,S,dwell,lag,memory=0.,.03,.055,.95,.018,.96,.08,.14,.12,1.,0.,0.,0.
    out,inn=.003,.16
    injury=float(amyloid)
    z=(np.asarray(fate)==2)*injury
    dead=(np.asarray(fate)==3)*injury
    for j in range(round(76/dt)+1):
        t=-4+j*dt
        if t in visits:
            yield dict(t=int(t),A=A,tau=tau,C=C,ATP=ATP,PS=PS,probe=PS+lag,
                       ref=lag,E=E,H=H,X=X,I=I,survival=S,out=out,inn=inn)
        on=float(start<=t<wash)
        u,v,w,block=a*on,c*on,s*on,b*on
        insult=injury*float(0<=t<wash)
        A=A+relax(2.4)*(insult*(1-u)-A)
        delayed=injury*(1-np.exp(-max(t-24,0)/4))
        if on:
            memory=memory+relax(8)*(.65*u+.45*v+.30*w-.35*v*v-memory)
        deficit=np.maximum(0,1-memory/(.68/reserve))*delayed
        drive=.10+.47*A+.28*H*S+.18*w+.40*block*injury
        X=X+relax(2.2)*(drive+.29*X-.42*I-X)
        I=I+relax(3.1)*(.055+.52*X+.32*v-I)
        X=np.maximum(.02,X)
        H=H+relax(3.4)*((.045+.32*A+.34*X+.86*z*delayed+.44*deficit
                           +.15*w+.22*block*injury)*gain/(1+1.35*v)-H)
        tau=tau+dt*(.009*A+.014*H+.045*(X-.60)*tau)
        C=C+relax(1.7)*(.023+.92*A+.38*H+.20*X+.21*tau+.36*dead*delayed-C)
        ATP=ATP+relax(3.6)*(np.minimum(1.,1.06*reserve/(1+1.33*C+.38*tau+1.3*dead*delayed))-ATP)
        base=.078*C*C/(.28+C*C)
        leakrate=leak+.019*dead*delayed+.009*deficit
        scale=1-.80*w
        out=np.where(twin,base,scale*base)+leakrate
        inn=.211*ATP/(.32+ATP)*np.where(twin,(base+leakrate)/(scale*base+leakrate),1.)
        PS=lipid(PS,out,inn,dt)
        target=np.where(slow,.145,.009)*float(0<=t<wash)*injury
        lag=lag+np.where(target>lag,relax(3),np.where(slow,relax(48),relax(1)))*(target-lag)
        dwell=np.where(PS>=.10,dwell+dt,dwell*np.exp(-dt/2))
        if t>=start:
            mask=np.minimum(.50,1.8*lag)
            hazard=.0008+.033*trem2*complement*(1-block)*(1-mask)*(1-np.exp(-dwell/3))*np.minimum(1.,PS/.17)
            S=S*np.exp(-dt*hazard)
        refractory=injury*float(0<=t<24)
        competence=(1-.98*dead*delayed)*(1-.72*z*delayed)*(1-.78*deficit)
        targetE=np.minimum(1.,1.12*ATP)*competence/(1+2.7*A+.58*tau+1.15*np.maximum(0,H-.22))
        E=E+relax(2.8+3*delayed)*((1-.68*refractory)*targetE-E)


def simulate(a,c,s,b,amyloid,slow,noisy,fate,seed,start=8):
    """Illustrative sensor stream with a portable integer noise sequence."""
    def noise():
        nonlocal seed
        seed=(1664525*seed+1013904223)%4294967296
        return seed/2147483648-1
    rows=[]
    indicator=0.
    for state in micro(fate,a,c,s,b,amyloid,slow,start=start):
        r={k:float(v) for k,v in state.items()}
        t=r['t']
        burst=(noise()+1<min(1.6,r['H']))*(.66 if noisy else .14)
        indicator=.18*indicator+.82*(r['C']+.18*r['E']+burst)
        scale=.085 if noisy else .026
        r.update(calcium=max(0,indicator/(.35+indicator)*np.exp(-.004*(t+4))+scale*noise()),
                 evoked=max(0,r['E']+burst+scale*noise()),
                 spont=max(0,r['H']+scale*noise()),
                 probe=max(0,r['probe']+.20*scale*noise()),
                 ref=max(0,r['ref']+.12*scale*noise()))
        rows.append(r)
    return rows


def fixtures():
    combos=[dict(DEFAULT,fate=i,slow=slow,noisy=slow,seed=50+i) for i in [1,2,3] for slow in [False,True]]
    combos += [dict(DEFAULT,amyloid=False),dict(DEFAULT,a=0,c=0,s=0,b=1,fate=2),
               dict(DEFAULT,a=.24,c=.1,s=.99,b=.41,slow=True,fate=3),dict(DEFAULT,a=1,s=1,c=1,b=1)]
    combos += [dict(DEFAULT,start=5,fate=i,seed=30+i,noisy=True,slow=True) for i in [1,2,3]]
    parity=[dict(options=o,rows=simulate(**o),window={k:float(v) for k,v in window(o['a'],o['c'],o['s']).items()},tag=TAG) for o in combos]
    publish(ROOT/'parity.json',json.dumps(parity,separators=(',',':')))
    trio=[dict(tag=TAG,id=i,donor=1,fate=i,rows=simulate(**dict(DEFAULT,slow=True,fate=i))) for i in (1,2,3)]
    publish(RESULTS/'trio.json',json.dumps(trio,separators=(',',':')))


if __name__=='__main__':
    fixtures()
