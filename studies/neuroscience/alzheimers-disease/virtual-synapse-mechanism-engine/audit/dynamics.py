"""Numerical cross-examination of the compiled dynamics, with no saved inputs.

Run from the root with python -B -m audit.dynamics. The observables, SI
conversions, conservation rows, integrator driver, and protocols here are
independent of the production reporting functions. Both use the same RHS.
Error budgets test the implemented model, not its biological adequacy.
"""
from math import exp, pi
import numpy as np
from scipy.constants import Avogadro, elementary_charge
from scipy.integrate import solve_ivp
from scipy.optimize import brentq
from scipy.linalg import expm
from src import engine as e, fast as f, units as u
from src.schema import F, D, S, M, L, SCHEMAS
from src.native import library, ptr

# 1 mM = 1 mol/m^3. 1 µM µm^3 = 10^-21 mol. 1 pA ms = 10^-15 C.
N = Avogadro * 1e-18
Q = 1e-15 / (elementary_charge * Avogadro * 1e-21)
LIMIT = 1e-10


def require(condition, detail):
    if not condition:
        raise ArithmeticError(detail)


def peak(x):
    return float(np.max(np.abs(x)))


def bound(x, limit, label):
    require(0 <= x < limit, f'{label} = {x} must be below {limit}')
    return float(x)


def si(r, length, v, diff, rho):
    """Geometry in metres, seconds, farads and particles before conversion."""
    neck = pi * (r * 1e-6)**2
    radius = (3 * v * 1e-18 / (4 * pi))**(1/3)
    head = 4 * pi * radius**2
    resistance = rho * length * 1e-6 / neck
    exchange = diff * 1e-12 * neck / (length * 1e-6)
    return dict(neck_area_um2=neck * 1e12, head_area_um2=head * 1e12,
                neck_R_MOhm=resistance / 1e6, head_pF=.01 * head * 1e12,
                transport_um3_s=exchange * 1e18, exchange_per_s=exchange / (v * 1e-18),
                molecules_per_s_per_mM=exchange * Avogadro, molecules_per_mM=v * N)


def dimensions():
    expected = dict(capacitive_current_pA=1, ohmic_current_pA=1,
        megohm_conductance_to_nS=1e3, ohm_m_to_megohm_um=1, flux_charge_to_uM_um3=Q,
        nm_to_um=.001, memory_rate_s_to_per_hour=3600, permeability=1,
        calcium_amount=1, pressure_ratio=1, ATP_amount_to_particles=N,
        ATP_to_ADP_mM_s=1e18, adenine_from_pA=1e6 / (elementary_charge * Avogadro),
        ATPase_turnover=1, rate_to_flux=1e-18, first_order=1, rate_event=1e21,
        beta_buffer=1, calcium_mM_to_uM=1000)
    def relative(actual, ref):
        require(actual.keys() == ref.keys(), actual.keys() ^ ref.keys())
        return max(abs(actual[k]/v - 1) for k, v in ref.items())
    err = max(relative(u.checks(), expected), abs(u.QIONS * elementary_charge * 1e15 - 1),
              abs(u.MOL_PER_MMUM3 * 1e18 - 1))
    for geo in ((.05,.5,.1,95,1.5), (.019,.86,.028,350,.9), (.115,.15,.235,300,2)):
        err = max(err, relative(u.geometry(*geo), si(*geo)))
    for a, b in ((u.mM,u.mol), (u.pA,u.pF), (u.um**3,u.um**2), (u.pA*u.ms,u.uM)):
        try:
            a.ratio(b)
        except ValueError:
            continue
        raise ArithmeticError('incompatible units accepted')
    units = {'1','mV','uM.um3','uM','mM','fC','um','um3','um2/s','ohm.m','pA/pF',
             'mM/s','nS/um2','Hz','1/h','1/s','h','nM','uM.ms'}
    for mapping in SCHEMAS.values():
        require(set(mapping.values()) <= units, 'unknown unit tag')
    return dict(identities=len(expected), geometry_cases=3,
                max_relative_error=bound(err, 1e-13, 'SI conversion'))


def ledgers(x, volume):
    """Linear inventories. Supply changes from the initial state, or rates."""
    # The reference volume scales cytosolic pools. ER/MAM/matrix are
    # additional effective capacities. This is not a packing calculation.
    cap = si(.05,.5,volume,95,1.5)['head_pF']
    rows = dict(head=dict(vh=cap,qhead=1,qneck=1),
                dendrite=dict(vd=120,qdend=1,qneck=-1), pv=dict(vp=45,qpv=1),
                total=dict(vh=cap,vd=120,vp=45,qhead=1,qdend=1,qpv=1),
                ionic=dict(qhead=1,naNet=1/Q,kNet=1/Q,clNet=-1/Q,hNet=1/Q,caBath=-2/Q),
                calcium=dict(nano=.18*volume,bulk=20.685*volume,er=.18*volume,
                             mam=.15*volume,matrix=9*volume,caBath=1,caShaft=1),
                sodium=dict(na=1000*volume,naNet=-1,naNeck=-1),
                glutamate=dict(glu=1,ann=1,cleared=1), glia=dict(astroNa=1,astroHydro=-3),
                adenylate=dict(atp=1,adp=1), creatine=dict(pcr=1,cr=1),
                phosphocreatine=dict(pcr=1,ck=1),
                ATP=dict(atp=1,hydro=1,synth=-1,exchange=-1,ck=-1))
    return {k:peak(sum(x[..., F[i]] * factor for i,factor in row.items()))
            for k,row in rows.items()}


def update(worst, current):
    for k,v in current.items():
        require(np.isfinite(v), k)
        worst[k] = max(worst.get(k, 0.), float(v))


def off_path():
    """Independent flux calculation outside the training or reporting paths."""
    rng = np.random.default_rng(86386)
    residual = rate = 0.
    for _ in range(96):
        r, length, vol = rng.uniform([.019,.15,.028],[.115,.86,.235])
        d = f.drive(radius=r,length=length,volume=vol,diff=rng.uniform(30,300),
                    load=rng.random(),rho=rng.uniform(.9,2.),glia=rng.random())
        get = lambda k:d[D[k]]
        x = f.initial(atp=rng.uniform(.1,2.9),bulk=rng.uniform(.01,2))
        x[[F[i] for i in ('opA','opN','opX','inhib','excite')]] = rng.random(5)
        x[[F[i] for i in ('vh','vd','vp')]] = rng.uniform(-78,38,3)
        x[F['na']] = rng.uniform(5,25)
        x[F['ann']] = rng.uniform(.1,3)
        z,er,j,mit,ros = rng.uniform([.01,.01,.01,.01,.01],[15,250,5,3,.9])
        x[[F[k] for k in ('nano','er','mam','matrix','ros')]] = z,er,j,mit,ros
        x[F['pcr']] = rng.uniform(.1,4.9)
        x[F['cr']] = 5.-x[F['pcr']]
        y = np.empty_like(x)
        library().fast_rhs(ptr(x),ptr(d),ptr(y))
        rate = max(rate, max(ledgers(y,vol).values()))
        g = si(r,length,vol,get('diff'),get('rho'))
        surf = g['head_area_um2']
        a,c,na,v = x[[F[k] for k in ('atp','bulk','na','vh')]]
        pump = 1/(1+.21/a)
        nka = .028*surf*pump/(1+(12/na)**2) * Q
        pmca = .098*surf*pump/(1+.23/c)
        serca = .15*vol*pump/(1+(.25/c)**2)
        ncx = .062*surf/(1+.65/c)
        pore = get('load')*get('pore')*surf
        aligned = exp(-.5*(get('align')/.115)**2)
        unblock = 3.57/(3.57+exp(-.062*v))
        ga = .40*aligned*x[F['opA']]
        gn = .065*unblock*aligned*x[F['opN']]
        gx = .080*unblock*x[F['opX']]
        # Opening reverses at 0 mV: solve 55a - 90(1-a-c) + 120c = 0.
        gna = (90*ga+(90-210*.038)*(gn+gx))/145+.52*pore
        gk = ga+.962*(gn+gx)+.97*pore-gna
        # Recover individual compartment fluxes before taking a total.
        ryr = 6e-5*vol*(er-c)/(1+(1.2/c)**2)
        ip3 = 6.5e-5*vol*(er-j)*(.63+get('ip3')/(1+(.35/c)**2))
        mcu = .038*vol/(1+(1.4/j)**2)
        leak = vol*(mit-c)*(.0007+.5/(1+exp((1.6-mit)/.13-3*ros)))
        vgcc = .0028*surf/(1+exp(-(v+24)/6))**2
        inward = (.038*(gn+gx)+vgcc+.03*pore)*(120-v)*Q/2
        ambient = surf*(.062*.07/.72+.098*.07/.30*2/2.21)
        refs = dict(qneck=(v-x[F['vd']])*1000/g['neck_R_MOhm'],
            naNet=Q*gna*(55-v)-3*nka+3*ncx, kNet=Q*gk*(-90-v)+2*nka,
            hNet=2*pmca, clNet=Q*.004*surf*(v+68),
            naNeck=300*g['neck_area_um2']/length*(12-na),
            caShaft=.350*g['neck_area_um2']/length*(c-.07),
            qAMPA=-ga*v,qNMDA=-gn*v,qExtra=-gx*v,
            caNMDA=gn*.038*(120-v)*Q/2,caExtra=gx*.038*(120-v)*Q/2,
            caPore=.03*pore*(120-v)*Q/2, caVGCC=vgcc*(120-v)*Q/2,
            caBath=pmca+ncx-inward-ambient, nano=(inward/vol-z+c)/.18,
            er=(serca-ryr-ip3)/(.18*vol),mam=(ip3-mcu)/(.15*vol)+(c-j)/.16,
            matrix=(mcu-leak)/(9*vol),
            ck=.002*(x[F['pcr']]*(3-a)-2*a*x[F['cr']]),
            synth=(.18+.85/(1+ros))*(3-a)/(3.32-a)/1000,
            glu=6*(get('cleft')*x[F['ann']]/get('annulus')-x[F['glu']]),
            hydro=((nka+pmca+serca/2)/vol+get('actinCost')+get('flipCost'))/1000,
            exchange=g['exchange_per_s']*(get('shaft')-a)/1000,
            astroHydro=1.35*get('glia')/(1+32*get('annulus')/x[F['ann']]))
        residual = max(residual, max(abs(y[F[k]]-v) for k,v in refs.items()))
    return dict(states=96, max_flux_error=bound(residual, LIMIT, 'fast flux'),
                max_ledger_rate=bound(rate, LIMIT, 'fast rates'))


def train(method, tol, step, glia=1., release=3000., stimulus=14., drive=None, init=None):
    """Re-integrate each pulse segment, preserving both transition times."""
    d = f.drive(glia=glia) if drive is None else drive.copy()
    y = f.initial(release) if init is None else init.copy()
    require(abs(y[F['glu']]*N/1000-release) < LIMIT, 'quantum size')
    native = library().fast_rhs
    def rhs(t, state):
        rate = np.empty(len(F))
        native(ptr(np.ascontiguousarray(state)),ptr(d),ptr(rate))
        return rate
    segs = [y[None,:]]
    for start,end,pulse in ((0,3,0),(3,6,stimulus),(6,60,0)):
        d[D['pulse']] = pulse
        times = np.arange(start*40+1,end*40+1)/40
        result = solve_ivp(rhs, (start,end), y, method=method, rtol=tol,
                           atol=.001*tol, max_step=step, t_eval=times)
        require(result.success, result.message)
        segs.append(result.y.T)
        y = result.y[:,-1].copy()
    out = np.vstack(segs)
    require(np.isfinite(out).all(), 'nonfinite fast solution')
    for k in ('nano','bulk','er','mam','matrix','atp','adp','pcr','cr','na','glu','ann'):
        require(out[:,F[k]].min() >= -LIMIT, k)
    for k in ('md','hd','nd','mp','hp','np','opA','opN','opX','inhib','excite'):
        require(peak(out[:,F[k]]-.5) <= .5+LIMIT, k)
    return out,ledgers(out-out[:1],d[D['volume']])


def compare_fast():
    settings = [('BDF',1e-10,.15),('BDF',2e-11,.05),
                ('Radau',1e-9,.15),('Radau',1e-10,.05)]
    worst, runs, differences = {}, [], {}
    for args in settings:
        x,err = train(*args)
        update(worst, err)
        require(min(x[:,F[k]].max() for k in ('vh','vd','vp')) > 0, 'spike failed')
        runs.append(x)
    for x in runs[:-1]:
        delta = runs[-1]-x
        for unit in sorted(set(SCHEMAS['F'].values())):
            idx = [F[k] for k,v in SCHEMAS['F'].items() if v==unit]
            update(differences,{unit:peak(delta[:,idx])})
    bound(max(worst.values()), LIMIT, 'fast drift')
    for unit,tol in {'mV':1e-4,'fC':.01,'1':1e-5,'uM':1e-4,'mM':1e-6,'uM.um3':1e-3}.items():
        bound(differences[unit],tol,unit)
    return dict(method_rtol_step_ms=settings, max_drift=worst,
                max_trace_difference_from_fine_Radau=differences)


def cross_scale():
    """Rebuild the transfer table with independent Radau integration."""
    opts = ('Radau',1e-9,.075)
    spike,worst = train(*opts,release=0.)
    table = np.zeros((7,len(L)))
    names = dict(ampa='qAMPA',nmda='qNMDA',extra='qExtra',naA='qNaA',naN='qNaN',
                 naX='qNaX',caN='caNMDA',caX='caExtra')
    for i,g in enumerate((.1,.25,.4,.55,.7,.85,1.)):
        x,err = train(*opts,glia=g,stimulus=0.)
        update(worst,err)
        for k,field in names.items():
            table[i,L[k]] = x[-1,F[field]]
        table[i,L['caV']] = spike[-1,F['caVGCC']]
        table[i,L['probe']] = x[120,F['qAMPA']]
        bulk = x[:,F['bulk']]-.07
        table[i,L['peakArea']] = (.5*(bulk[0]+bulk[-1])+bulk[1:-1].sum())/40
        table[i,L['coupling']] = x[-1,F['qdend']]/(x[-1,F['qAMPA']]+x[-1,F['qNMDA']])
    production = e.links()
    error = peak((production-table)/table)
    result = dict(entries=table.size,max_relative_error=bound(error,2e-7,'impulses'),
                  max_drift=bound(max(worst.values()),LIMIT,'impulse drift'))
    return table,result


def slow_balances(state, tau=1.):
    """Check all conserved pools, fuel flux, and absorption semantics."""
    x = lambda name:state[...,S[name]]
    errors = dict(PS=peak(x('outer')+x('inner')-1),
        receptor=peak(x('syn')+x('extra')+x('endo')-1),
        tau=peak(x('tauBound')+x('tauP')+x('tauD')-tau),
        actin=peak(x('actin')+x('monomer')-1),
        PSD=peak(x('psd')+x('scaffold')-1),
        adenylate=peak(x('atp')+x('adp')-3), creatine=peak(x('pcr')+x('cr')-5),
        CK=peak(x('adp')*x('pcr')-2*x('atp')*x('cr')),
        demand=peak(x('ATPdemand')-x('ATPna')-x('ATPca')-x('ATPact')-x('ATPlipid')-x('ATPproof')),
        ATP=peak(x('ATPmade')+x('ATPneck')-x('ATPdemand')),
        live=peak(x('locked')+x('lost')-1), removed=peak(x('viability')*x('lost')))
    for name in ('outer','inner','syn','extra','endo','actin','monomer','psd','scaffold',
                 'tauBound','tauP','tauD','comp','progress','locked','lost','checkpoint'):
        require(peak(x(name)-.5) <= .5+LIMIT, name)
    require(np.array_equal(x('progress')==1, x('lost')==1), 'removal threshold')
    bound(max(errors.values()),LIMIT,'slow balances')
    return errors


def equilibrium(table):
    """One-step check against a direct linear solve and a bracketed ATP root."""
    m = e.neighbors(8, seed=478)
    residual = {}
    for tau in (0.,.6,1.):
        p = e.defaults(diff=95.,tauHours=76.,coop=tau,transducer=tau,valve=tau,
                       proof=tau,tether=tau,shear=tau)
        ctrl = e.controls(44.,tauSupply=tau,energy=.23,boostFlip=.57,induce=6.,gaba=.72)
        before = e.fresh(m,tau=tau)
        e.advance(before,m,ctrl,p,38.,.05,table)
        step = .03125
        after = e.advance(before.copy(),m,ctrl,p,step,step,table)
        slow_balances(after,tau)
        w = min(1.42,before[:,S['eGain']].mean())
        brake = .72*before[:,S['pvSupport']].mean()
        tonic = (.8+2.6*before[:,S['extSignal']])*before[:,S['toxin']]+2*before[:,S['fyn']]
        E,I = np.linalg.solve([[1-.52*w,1.4],[-1.4*brake,1]], [8+tonic.mean(),2*brake])
        update(residual,dict(E_Hz=peak(after[:,S['eRate']]-E),I_Hz=peak(after[:,S['iRate']]-I)))
        for geometry,prior,new in zip(m,before,after):
            old = lambda k:prior[S[k]]
            now = lambda k:new[S[k]]
            v,r,length = geometry[[M[k] for k in ('volume','radius','length')]]
            tox = 44/84+(old('occ')-44/84)*exp(-step*24*84/40)
            geom = si(r,length,v,95/(1+8*tau*tox),1.5)
            K,surf = geom['exchange_per_s'],geom['head_area_um2']
            q = lambda k:np.interp(now('glia'),np.linspace(.1,1,7),table[:,L[k]])
            align = exp((.035**2-(geometry[M['align']]+.1*tau*tox)**2)/(2*.115**2))
            A = old('syn')/.6*(1-.28*tox)*align
            B = old('psd')*align*(1-.26*tox)
            X = 1+2.2*old('tauD')
            hz = .11*E+.03*6
            # Molecules/s. A conductance in nS times mV gives pA.
            pore = surf*.0012*tox
            sodium = (hz*(A*q('naA')+B*q('naN')+X*q('naX'))*1e-15+
                      pore*120*.52*1e-12)/elementary_charge
            calcium = (hz*(B*q('caN')+X*q('caX'))+E*q('caV'))*N/1000
            calcium += pore*185*.03*1e-12/(2*elementary_charge)
            lipids = old('outer')*surf*250000*.54*(1+3*.57)/3600
            cycles = 100*tau*old('comp')*(1-old('checkpoint'))/86400
            support = geometry[M['capacity']]*old('mito')*(1+2.5*.23+tau*tox)
            vmax = .18+.85*support*old('psi')/145/(1+old('ros'))
            def flux(a):
                pump = a/(.21+a)
                flip = .5*a/(.20+a)+.5*a/(1.44+a)
                return dict(ATPmade=vmax*(3-a)/(3.32-a),ATPneck=K*(2-a),
                    ATPna=(.22+sodium/(3*v*N))*pump,
                    ATPca=(.12+calcium/(v*N))*a/(a+.32),
                    ATPact=(.21-.1*old('actin')+.04*old('kinase'))*a/(a+.15),
                    ATPlipid=lipids*flip/(v*N),ATPproof=cycles*pump/(v*N))
            def net(a):
                values = flux(a)
                return values.pop('ATPmade')+values.pop('ATPneck')-sum(values.values())
            root = brentq(net,0.,3.,xtol=1e-14)
            # Matrix exponentials provide a separate oracle for frozen-rate transfers.
            def two(pool,forward,backward,dt=step):
                return expm(dt*np.array([[-forward,backward],[forward,-backward]])) @ pool
            tb,tp,td = [old(k) for k in ('tauBound','tauP','tauD')]
            over = max(now('ca')-.115,0.)**2
            over /= over+.24**2
            phosphorylate = (tox*(1.55+.45*over+.6*td)+.3*over)/76.
            tb,tp = two([tb,tp],phosphorylate,1/(76*(1+1.5*tox)))
            tp,td = two([tp,td],(.4+1.8*tox)/76,.78/76)
            syn,extra,endo = [old(k) for k in ('syn','extra','endo')]
            capture = 2.4*now('psd')*now('actin')*exp(1.35*now('plasticity'))
            release = 1+1.75*now('phosphatase')
            exo = 1.84*root/(root+.30)*(1+2*now('kinase'))
            syn,extra = two([syn,extra],release,capture,step/2)
            extra,endo = two([extra,endo],.96+3.1*now('phosphatase'),exo)
            syn,extra = two([syn,extra],release,capture,step/2)
            PS = now('scramble')/(2*now('scramble')+now('flipRate'))
            PS += (old('outer')-PS)*exp(-step*(2*now('scramble')+now('flipRate')))
            update(residual,dict(ATP_mM=abs(root-now('atp')), PS=abs(PS-now('outer')),
                receptor=peak(new[[S[k] for k in ('syn','extra','endo')]]-[syn,extra,endo]),
                tau=peak(new[[S[k] for k in ('tauBound','tauP','tauD')]]-[tb,tp,td]),
                occupancy=abs(tox-now('occ')), alignment=abs(align-now('alignment')),
                exchange_per_s=abs(K-now('exchangeRate')),
                flux_mM_s=max(abs(now(k)-v) for k,v in flux(now('atp')).items())))
    bound(max(residual.values()),LIMIT,'slow one-step flux')
    return residual


def slow_experiment(p, table, dt, worst):
    """Run fixed-clock perturbations after an independent 240 h healthy start."""
    m = e.contact()[None,:]
    def advance(initial, hours, level=0., action=None, h=dt, **opts):
        z = e.advance(initial.copy(),m,e.controls(level,action,**opts),p,hours,h,table)
        update(worst,slow_balances(z,opts.get('tauSupply',1.)))
        return z

    base = advance(e.fresh(m),240.)
    base[:,S['time']] = 0.
    gain = lambda x:float(x[0,S['viability']]/base[0,S['viability']])
    field = lambda x,k:float(x[0,S[k]])
    rest = advance(base,2160.)
    short = advance(base,24.,50.)
    washed = advance(short,336.)
    silence = advance(short,48.,50.)
    long = advance(silence,168.,50.)
    after = advance(long,336.)
    no_tau = advance(advance(e.fresh(m,tau=0.),240.,tauSupply=0.),72.,50.,tauSupply=0.)
    protected = advance(base,240.,50.,'immune')
    no_extra = advance(base,72.,50.,'blockX')
    rescued = advance(base,72.,50.,'clearance')
    # Identical state and elapsed time before the interventions, both orders.
    start = advance(base,156.5,50.)
    def order(a,b):
        return advance(advance(advance(start,24.,50.,a),24.,50.,b),336.)
    forward = order('immune','brakePV')
    reverse = order('brakePV','immune')
    r = dict(rest_error=abs(gain(rest)-1), tag_PS=field(short,'outer'),
             tag_comp=field(short,'comp'), recovered=gain(washed),
             function_72h=gain(silence), E_72h_Hz=field(silence,'eRate'),
             death_h=field(long,'death'), E_zero_tau_Hz=field(no_tau,'eRate'),
             E_no_extra_Hz=field(no_extra,'eRate'), immune_gain=gain(protected),
             cleared_error=abs(gain(rescued)-1), forward=gain(forward), reverse=gain(reverse))
    for k,hz in (('LTD',1.),('LTP',20.)):
        pulse = advance(base,1/12,h=dt/100,induce=hz)
        read = advance(pulse,.5,h=dt/10)
        r[k] = gain(read)
        r[k+'_recovery_error'] = abs(gain(advance(read,95.5))-1)
    require(gain(after)==0 and field(after,'death')==r['death_h'], 'removed contact returned')
    require(field(no_extra,'extSignal')==0 and field(no_tau,'fyn')==0, 'ablation failed')
    require(field(protected,'lost')==0 and field(protected,'progress')==0, 'immune block failed')
    if r['forward'] > .90:
        require(field(forward,'progress')<.10 and field(forward,'outer')<.06, 'incomplete rescue')
    return r,(base,short,washed)


def restart(p,table,dt,worst):
    """Cumulative mass and sign in a fixed sparse pause protocol, days -28 to 146."""
    m = e.contact()[None,:]
    ctrl = e.controls()
    y = e.advance(e.fresh(m),m,ctrl,p,240.,dt,table)
    y[:,S['time']] = 0.
    baseline = y[0,S['syn']]
    start = .25
    bath = np.array([1.,start,0.,0.,0.,0.])
    prev = -28.
    samples, errors = [], {}
    for day in (0.,17.5,25.5,90.,91.5,92.5,93.5,94.5,95.5,146.):
        on = prev < 0 or prev >= 90
        n = round(24*(day-prev)/dt)
        require(abs(dt*n-24*(day-prev))<LIMIT,'nonuniform step')
        library().bath_block(ptr(y),ptr(m),ptr(ctrl),ptr(p),ptr(table),1,dt,ptr(bath),
                             5.,float(on),7.,2.,19.,n)
        update(worst,slow_balances(y))
        require(y[0,S['lost']]==0, 'archived states cannot support a restart contrast')
        activity = 1 if on else 2**(-day/7.)
        production = np.log(2)*5*24*(day+28)/2
        update(errors,dict(activity=abs(bath[0]-activity),production_nM=abs(bath[2]-production),
            balance_nM=abs(bath[1]-start-(bath[2]-bath[3]))))
        samples.append([y[0,S['direct']],y[0,S['syn']]/baseline])
        prev = day
    delta = np.asarray(samples[4:9])-np.mean(samples[1:3],axis=0)
    bound(max(errors.values()),LIMIT,'extracellular mass')
    return delta,errors


def recovery_probe(states, p, table):
    """Standardized rechallenge of the same living contact, zero added load.

    As in the proposed protocol, retain ATP, membrane and mitochondrial
    parameters while clamping fast initial bulk Ca to 0.07 µM.
    """
    m = e.contact()[None,:]
    rows = []
    worst = {}
    for y in states:
        v = lambda k:y[0,S[k]]
        require(v('lost')==0, 'probe on a removed contact')
        d = f.drive(diff=95.,load=v('toxin'),receptor=v('direct')*v('syn')/.6,
            psd=v('psd')*(1-.26*v('toxin')),sensitization=1+2.2*v('fyn'),
            glia=v('glia'),pv=v('pvSupport'),mitochondria=v('mito'),
            ip3=.25+.45*v('toxin')+.65*v('fyn'),actinCost=v('ATPact'),flipCost=v('ATPlipid'))
        init = f.initial(atp=v('atp'),psi=v('psi'),ros=v('ros'))
        def probe(stim):
            out,errs = train('Radau',1e-9,.075,stimulus=stim,drive=d,init=init)
            update(worst,errs)
            return out
        single,paired = probe(0.),probe(14.)
        pre = e.advance(y.copy(),m,e.controls(),p,1/3,.001,table)
        def response(hz):
            pulse = e.advance(pre.copy(),m,e.controls(induce=hz),p,1/12,.00025,table)
            return e.advance(pulse,m,e.controls(),p,.5,.0025,table)[0,S['viability']]
        increment = (response(20)-response(0))/pre[0,S['viability']]
        rows.append([single[120,F['qAMPA']],single[:,F['vd']].max()+65,
                     single[-1,F['caExtra']],paired[:,F['bulk']].max()-.07,
                     paired[:,F['vh']].max(),increment])
    ref,tagged,recovered = np.array(rows)
    require(tagged[0]<ref[0], 'AMPA never depressed')
    return dict(max_drift=bound(max(worst.values()), LIMIT, 'probe drift'),
                tagged_AMPA_ratio=float(tagged[0]/ref[0]),
                max_recovered_fractional_change=bound(peak(recovered/ref-1),.05,'probe recovery'))


def mixed_contacts(table,worst):
    """Check all six candidate terms on, off, and one at a time."""
    m = e.neighbors(12)
    optional = ('coop','transducer','valve','proof','tether','shear')
    modes = [(),optional]+[(k,) for k in optional]
    for mode in modes:
        p = e.defaults(diff=95.,tauHours=76.,**dict.fromkeys(mode,1.))
        y = e.fresh(m)
        samples = []
        for hours,nM in ((240,0.),(72,10.),(120,50.),(96,200.),(336,0.)):
            u0 = e.controls(nM)
            for _ in range(hours//3):
                e.advance(y,m,u0,p,3.,.05,table)
                samples.append(y.copy())
        z = np.stack(samples)
        require(np.min(np.diff(z[...,S['lost']],axis=0))>=0, 'absorbing state reversed')
        update(worst,slow_balances(z))
    return dict(contacts=len(m),modes=len(modes),observations=len(modes)*len(m)*len(samples))


def compare_slow(table):
    """Separate disagreement under refinement from absolute ledger drift."""
    steps = (.1,.05,.025,.0125)
    worst,bath,refinement,summary = {},{},{},{}
    for name,p in [('baseline',e.defaults()),('selected',e.defaults(diff=95.,tauHours=76.))]:
        previous = None
        for dt in steps:
            r,states = slow_experiment(p,table,dt,worst)
            delta,errors = restart(p,table,dt,worst)
            update(bath,errors)
            require(r['tag_PS']>.1 and r['tag_comp']>.25 and .95<r['recovered']<1.05, 'washout')
            require(r['function_72h']<.25 and r['E_72h_Hz']>3., 'weak-synapse/high-rate pairing')
            require(max(r['E_zero_tau_Hz'],r['E_no_extra_Hz'])<r['E_72h_Hz'], 'ablations')
            require(r['rest_error']<.002 and r['cleared_error']<.002, 'negative controls')
            require(r['LTP']>1.10 and r['LTD']<.96, 'healthy induction')
            require(max(r['LTP_recovery_error'],r['LTD_recovery_error'])<.001, 'recovery')
            require(0<r['death_h']<240 and r['reverse']==0, 'irreversibility')
            require((r['forward']>.90)==(name=='selected'), 'order reversal')
            require(np.all(delta[:,0]>0), 'immediate restart')
            signs = [-1]*5 if name=='selected' else [-1,1,1,1,1]
            require(np.array_equal(np.sign(delta[:,1]), signs), 'lagged restart')
            if previous is not None:
                last,prior = previous
                diff = {k:abs(v-last[k]) for k,v in r.items()}
                err = dict(death_h=diff.pop('death_h'), restart=peak(delta-prior),
                           rate_Hz=max(diff.pop(k) for k in tuple(diff) if k.endswith('_Hz')),
                           fractions=max(diff.values()))
                update(refinement.setdefault(str(dt),{}),err)
            previous = r,delta
        summary[name] = dict(fine_death_h=r['death_h'],forward_gain=r['forward'],reverse_gain=r['reverse'],
            max_restart_receptor_contrast=float(delta[:,1].max()),
            min_restart_direct_contrast=float(delta[:,0].min()))
        if name=='selected':
            summary['probe'] = recovery_probe(states,p,table)
    final = refinement[str(steps[-1])]
    for k,tol in dict(death_h=.02, restart=.0001, rate_Hz=.001, fractions=.002).items():
        bound(final[k],tol,k)
        require(final[k]<refinement[str(steps[1])][k], 'nonconvergent '+k)
    mixed = mixed_contacts(table,worst)
    return dict(step_h=steps,max_change_from_previous_step=refinement,
                max_drift=worst,bath_error=bath,heterogeneous=mixed,checks=summary)


def verify():
    """Recompute all tests in memory. Raise on any failed tolerance or sign."""
    units = dimensions()
    fluxes = off_path()
    fast = compare_fast()
    table,impulses = cross_scale()
    one = equilibrium(table)
    slow = compare_slow(table)
    max_drift = max(*fast['max_drift'].values(), impulses['max_drift'],
                    *slow['max_drift'].values(),slow['bath_error']['balance_nM'],
                    slow['checks']['probe']['max_drift'])
    return dict(max_absolute_drift=bound(max_drift,LIMIT,'all ledgers'),units=units,
                off_path=fluxes, fast=fast, transfer_table=impulses,
                independent_slow_step=one,slow=slow)


if __name__ == '__main__':
    import json
    print(json.dumps(verify(),sort_keys=True,allow_nan=False))

