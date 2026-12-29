"""Offline endpoint transport, time-course controls and additive MRI accounting."""
from pathlib import Path
import numpy as np
import pandas as pd
from scipy import stats
from scipy.optimize import linprog

HERE = Path(__file__).resolve().parent
DATA = HERE / 'data'
OUT = HERE / 'results'
SIM = '[IN-SILICO SIMULATION]'
BOUND = '[INFERRED PHYSICAL BOUND]'
VOLUMES = ['plaque','interstitial_fluid','glia','neuropil','soma']
SEED = 84217


def read(name):
    t = pd.read_csv(DATA/(name+'.csv'))
    assert t.evidence.eq('[OBSERVED HUMAN TRIAL]').all()
    return t


def save(name, table, evidence=SIM):
    OUT.mkdir(exist_ok=True)
    pd.DataFrame(table).assign(evidence=evidence).to_csv(
        OUT/(name+'.csv'), index=False, float_format='%.10g')


def advantage(placebo_worsening, fast=0., progression=0., intercepted=0.,
              engagement=0., accessible=0., offset=0.):
    """All fractions dimensionless, offset in the supplied outcome units."""
    tau_response = np.asarray(engagement) * accessible
    prevented = 1 - (1 - np.asarray(intercepted)) * (1 - tau_response)
    return fast + np.asarray(placebo_worsening) * progression * prevented - offset


def reversible_offset(initial, months, decay_months, reversible=1.):
    """Positive cognitive cost remaining after stopping, with an optional persistent fraction."""
    if np.any(np.asarray(decay_months) <= 0):
        raise ValueError('decay time must be positive')
    return initial * (1 - reversible + reversible * np.exp(-np.asarray(months)/decay_months))


def shares(excess, plaque_share, fluid_share, tissue_share, neuropil_share):
    """Signed excess volume loss. The two split parameters are conditional fractions."""
    a = excess * plaque_share
    t = excess * tissue_share
    rem = excess - a - t
    return np.stack([a, rem * fluid_share, rem * (1-fluid_share),
                     t * neuropil_share, t * (1-neuropil_share)], axis=-1)


def volume():
    source = read('volume')
    examples, sensitivity, timing, checks = [], [], [], []
    rng = np.random.default_rng(SEED)
    for row in source.dropna(subset=['excess_loss']).itertuples():
        base = dict(drug=row.drug,study=row.study,visit=row.visit,unit=row.unit,excess=row.excess_loss)
        plaque = .1 if row.drug not in ['umibecestat','verubecestat'] else 0.
        for mode, tissue in [('non_neural_only',0.),('neural_heavy',.7),
                             ('neural_preservation',-.15),('swelling_plus_loss',1.25)]:
            v = shares(row.excess_loss,plaque,.6,tissue,.85)
            examples.append(dict(**base,mode=mode, **dict(zip(VOLUMES,v)),
                neural_loss=v[-2:].sum(), total=v.sum()))
        # Draw decompositions conditional on each total. This is feasible-set sampling.
        m = 10000
        p = rng.uniform(0.,2*plaque,m)
        f, n = rng.uniform(0.,1.,(2,m))
        tissue = rng.uniform(-.25,1.3,m)
        v = shares(row.excess_loss,p,f,tissue,n)
        sensitivity.append(dict(**base,draws=m,neural_min=v[:,-2:].sum(1).min(),
                neural_max=v[:,-2:].sum(1).max(),max_residual=abs(v.sum(1)-row.excess_loss).max()))
    save('volume_witnesses', examples)
    save('volume_sweep', sensitivity)
    # Force three competing shapes through the final value, then score earlier observations.
    for study,t in source.dropna(subset=['week','excess_loss']).groupby('study'):
        if len(t)<2 or t.unit.nunique()!=1 or t.unit.iloc[0]=='pp_per_year':continue
        end = t.iloc[-1]
        for r in t.iloc[:-1].itertuples():
            shapes = {'linear':r.week/end.week,'early_plateau':1.,
                      'late_convex':(r.week/end.week)**2}
            if np.isfinite(r.pet_cl):shapes['pet_proportional']=r.pet_cl/end.pet_cl
            for name, frac in shapes.items():
                timing.append(dict(study=study,week=r.week,unit=r.unit,curve=name,
                    observed=r.excess_loss,predicted=frac*end.excess_loss,
                    residual=r.excess_loss-frac*end.excess_loss,pet_week=r.pet_week))
    save('volume_time_checks',timing)
    # Cross-drug test of universal volume per Centiloid. Never equate CL with physical volume.
    w = source[source.unit=='mL'].dropna(subset=['excess_loss']).copy()
    a = w[w.study=='CLARITY'].iloc[-1]
    for r in w.itertuples():
        prediction = r.pet_cl*a.excess_loss/a.pet_cl
        checks.append(dict(drug=r.drug,study=r.study,visit=r.visit,observed_ml=r.excess_loss,
                      predicted_ml=prediction,observed_minus_model_ml=r.excess_loss-prediction,
                      comparison='anchor' if r.week==79 else 'held out'))
    save('volume_transport',checks)
    # Independent aggregation of posted registry arms, with the original units retained.
    reg = read('registry_volumes')
    checks = []
    for (study,visit),t in reg.groupby(['study','visit']):
        x = t[t.arm!='placebo']; b = t[t.arm=='placebo'].iloc[0]
        avg = np.average(x.estimate,weights=x.n)
        checks.append(dict(study=study,visit=visit,unit=b.unit,n_active=x.n.sum(),
                      n_placebo=b.n,active=avg,placebo=b.estimate,excess_from_arm_means=b.estimate-avg))
    save('registry_checks',checks,BOUND)


def washout():
    x = read('washout')
    u = x.sd_active**2/x.n_active
    v = x.sd_placebo**2/x.n_placebo
    df = (u+v)**2/(u*u/(x.n_active-1)+v*v/(x.n_placebo-1))
    w = stats.t.ppf(.975,df)*np.sqrt(u+v)
    d = x.active-x.placebo
    save('rbans',x.assign(gap=d,low=d-w,high=d+w),BOUND)
    # Drug-placebo contrasts are descriptive. Last-on and off samples differ.
    initial, after = -d.iloc[2], -d.iloc[3]
    months = 3.5
    rows = []
    for half in [0.25,.5,1.,2.,4.,8.,np.inf]:
        for fraction in [0.,.5,.75,1.]:
            cost = reversible_offset(initial,months,half/np.log(2),fraction)
            rows.append(dict(half_months=half,reversible_share=fraction,predicted_off=-cost,
                 marginal_residual=cost-after,predicted_rebound=initial-cost,
                 paired_rebound=d.iloc[4],paired_low=(d-w).iloc[4],paired_high=(d+w).iloc[4]))
    save('washout_sweep',rows)
    # Half-time family reproducing the last-on/off point ratio if that ratio were exact.
    rows = []
    for frac in [1.,.95,.90,.85,.83]:
        remaining = (after/initial-1+frac)/frac
        for elapsed in [2.8,3.5,5.6]:
            scale = -elapsed/np.log(remaining)
            rows.append(dict(reversible_share=frac,elapsed_months=elapsed,half_months=scale*np.log(2),
                        predicted_cost=reversible_offset(initial,elapsed,scale,frac)))
    save('washout_equivalent', rows)


def clinical():
    q = read('clarity')
    end = q.iloc[-1]
    w, y = q.week.to_numpy(float), q.placebo.to_numpy()
    rate = end.gap/end.placebo
    delayed = (w/(2*104+w))/(end.week/(2*104+end.week))
    hypotheses = {'sham':0.*w,'instant_offset':np.full(len(q),end.gap),
                   'proportional':advantage(y,progression=rate,intercepted=1.),
                   'two_year_lag':advantage(y,progression=rate,intercepted=delayed)}
    rows = []
    for label,values in hypotheses.items():
        for r,z in zip(q.itertuples(),values):
            rows.append(dict(study='CLARITY',week=r.week,model=label,
                  observed=r.gap,predicted=z,residual=r.gap-z,inside_interval=r.lo<=z<=r.hi,
                  role='anchor' if r.week==79 and label!='sham' else 'comparison'))
    d = read('cognition')
    for r in d[(d.scale=='CDR-SB') & (d.drug.isin(['donanemab','gantenerumab','aducanumab']))].itertuples():
        z = advantage(r.placebo,progression=rate,intercepted=1.)
        rows.append(dict(study=r.study,week=r.week,model='proportional',observed=r.advantage,
                    predicted=z,residual=r.advantage-z,inside_interval=r.low<=z<=r.high,
                    role='external transfer'))
    save('clinical_bridge',rows)
    # Can the six timepoints distinguish direct prevention, delayed and acute components?
    grid = []
    rng = np.random.default_rng(SEED)
    a, b, c = rng.dirichlet([1.,1.,1.],size=40000).T
    for target,label in [(np.full(len(a),end.gap),'fixed endpoint'),
                          (rng.uniform(end.lo,end.hi,len(a)),'endpoint interval')]:
        pred = target[:,None]*(a[:,None]*y/end.placebo+b[:,None]*y/end.placebo*delayed+c[:,None])
        ok = ((pred >= q.lo.to_numpy()) & (pred <= q.hi.to_numpy())).all(axis=1)
        for k,share in [('proportional',a),('delayed',b),('instant',c)]:
            grid.append(dict(anchor=label,component=k,n=len(a),accepted=ok.sum(),
                    min_share=share[ok].min(),max_share=share[ok].max()))
    save('mixture_sweep',grid)
    # Endpoint shares sum to 1. Introduce the inverse endpoint as a fourth
    # variable, making every marginal visit-interval restriction linear.
    basis = np.column_stack([y/end.placebo, y/end.placebo * delayed, np.ones(len(w))])
    limits = []
    for label, inv_bounds in [('fixed endpoint',(1/end.gap,1/end.gap)),
                              ('endpoint interval',(1/end.hi,1/end.lo))]:
        for j,k in enumerate(['proportional','delayed','instant']):
            bounds = []
            for direction in (1.,-1.):
                objective = np.eye(4)[j] * direction
                lp = linprog(objective,
                    A_ub=np.vstack([np.c_[basis,-q.hi],np.c_[-basis,q.lo]]),
                    b_ub=np.zeros(2*len(w)), A_eq=[[1.,1.,1.,0.]], b_eq=[1.],
                    bounds=[(0.,1.)]*3+[inv_bounds])
                assert lp.success
                bounds.append(lp.x[j])
            limits.append(dict(anchor=label,component=k,min_share=bounds[0],max_share=bounds[1]))
    save('mixture_limits',limits,BOUND)
    # Test the naive identity between PET/CSF movement and fractional clinical slowing.
    t = read('tau'); rows = []
    for r in t.itertuples():
        for delivery in [0.,.01,.05,.1,.25,.5,1.]:
            for share in [.1,.5,1.]:
                lower = advantage(1.,progression=share,engagement=r.lower_pct/100,accessible=delivery)
                upper = advantage(1.,progression=share,engagement=r.upper_pct/100,accessible=delivery)
                rows.append(dict(study=r.study,assay=r.assay,access=delivery,pathway_share=share,
                        scenario_min=lower,scenario_max=upper))
    save('tau_transfer',rows)


def main():
    clinical()
    washout()
    volume()
    print('Clinical trial checks complete')

if __name__=='__main__':main()
