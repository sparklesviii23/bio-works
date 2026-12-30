"""Optical washout challenge. No online access, individual traces or inferred replicates.

Let m be the measured fraction left at T. In a mixture of independent
exponential decays, normalized by INITIAL signal, X=exp(-T*K) is in (0,1].
Thus E[X]=m. For t >= T the later survival is E[X**(t/T)]. Jensen gives
m**(t/T) as an attained minimum. X**(t/T) <= X gives a sharp supremum m,
approached by a zero-rate and an arbitrarily fast population. A finite
positive off-rate distribution need not attain this endpoint.

The results apply only to that mixture model for optical signal. Functional
inhibition, productive receptor occupancy and therapeutic activity are not
observed. The comparison with virtual kinetics requires extra assumptions.
"""
from math import exp, expm1, isfinite, log
from .io import write, budget

ARTICLE='https://pmc.ncbi.nlm.nih.gov/articles/PMC8687484/'
T=.25   # hours
LATER=(2,24,336)
RATES=(.005,.05,.5,1.,12.,24.)
LOSS=.132
BLEACH=.022
LOSS_SEM=.028
BLEACH_SEM=.011


def _check(m,T):
    if not (0<m<1 and T>0 and isfinite(T)):raise ValueError('Require 0 < m < 1 and finite T > 0')


def one_rate(m,T=T):
    """Single-rate equivalent in h^-1. An effective summary of this one endpoint."""
    _check(m,T)
    return -log(m)/T


def survival_bounds(m,t,T=T):
    _check(m,T)
    if not (T<=t and isfinite(t)):raise ValueError('Require a finite horizon at or after T')
    return dict(infimum=m**(t/T),supremum=m,upper_attained=(t==T),power=t/T)


def slow_bounds(m,threshold,T=T):
    """Sharp bounds for the fraction of initial signal with 0 <= K < threshold.

    For b=exp(-threshold*T), w=P(X>b). Then m <= w+(1-w)b and m >= w*b.
    The minimum is attained for m>b by mass at K=0 and K=threshold, and
    for m<=b by one rate. The maximum is 1 when m>b. Otherwise approach
    the upper bound with X just above b and X tending to zero. At m=b the
    distinction between a strict and closed threshold matters for attainment.
    """
    _check(m,T)
    if not (0<threshold and isfinite(threshold)):raise ValueError('Require finite threshold > 0')
    b=exp(-threshold*T)
    return dict(threshold_per_h=threshold,retained_at_cut=b,
        infimum=(m-b)/(-expm1(-threshold*T)) if m>b else 0.,
        supremum=1. if m>b else m/b,upper_attained=m>b)


def two_pool(m,slow=.005,fast=12.,times=LATER,T=T):
    """One explicit finite-rate witness, conditional on the supplied 15 min mean."""
    _check(m,T)
    if not (0<=slow<fast and isfinite(fast)):raise ValueError('Invalid rates')
    a=exp(-T*slow)
    b=exp(-T*fast)
    if not b<=m<=a or a==b:raise ValueError('Mean outside support')
    w=(m-b)/(a-b)
    def retained(t):
        if not (t>=0 and isfinite(t)):raise ValueError('Invalid time')
        return w*exp(-slow*t)+(1.-w)*exp(-fast*t)
    return dict(slow_per_h=slow,fast_per_h=fast,slow_weight=w,fast_weight=1.-w,
                at_T=retained(T),later={str(t):retained(t) for t in times})


def scenario(m):
    rate=one_rate(m)
    mismatch={}
    for k in (24,12):
        predicted=exp(-k*T)
        mismatch[str(k)]=dict(rate_per_h=k,predicted=predicted,
              excess_pp=100*(m-predicted),retained_ratio=m/predicted,rate_ratio=k/rate)
    return dict(retained=m,equivalent_per_h=rate,half_time_h=log(2.)/rate,
         mismatch=mismatch,later={str(t):survival_bounds(m,t) for t in LATER},
         slow={f'{v:g}':slow_bounds(m,v) for v in RATES},witness=two_pool(m))



def evidence():
    return dict(tier=1,article=ARTICLE,figure=ARTICLE+'#F1',
        xml='https://www.ebi.ac.uk/europepmc/webservices/rest/PMC8687484/fullTextXML',
        doi='https://doi.org/10.1523/ENEURO.0416-21.2021',
        citation='Actor-Engel et al., eNeuro 2021, 8(6), ENEURO.0416-21.2021',
        location='Results, Aβo stability paragraph citing Fig. 1F and 1G. Normalization and n in Fig. 1G legend. Statistical analysis states mean ± SEM.',
        provenance='Transcribed published group summaries only. No raw traces or replicate-level fits.',
        assay='Fluorescent oligomeric amyloid on live dissociated hippocampal neurons. Approximately ten minutes binding, then nominally Aβo-free solution.',
        denominator='Synaptic fluorescence immediately before washout. Fixed-sample bleaching is a separate measurement.',
        reported_units='Fraction lost, SEM in fraction units',time_min=T*60,neurons_G=5,
        synaptic_loss=LOSS,synaptic_sem=LOSS_SEM,nonsynaptic_loss=.127,nonsynaptic_sem=.033,
        fixed_loss=BLEACH,fixed_sem=BLEACH_SEM,fixed_n=None,
        fixed_n_note='No independent sample size assumed for the fixed-sample estimate.',
        crosscheck=dict(article='https://pmc.ncbi.nlm.nih.gov/articles/PMC3111138/',
            citation='Renner et al., Neuron 2010, Fig. 3A and Table 1',
            context='Single-particle tracking found time-dependent lateral mobility of surface Aβo. The experiment is not pooled or used to infer a washout rate.'))


def analyze():
    raw=1.-LOSS
    adjusted=raw/(1.-BLEACH)
    assert 0<raw<adjusted<1
    # Deliberately adversarial one-reported-SEM corners. The endpoints have
    # no joint coverage interpretation. Fixed and live populations differ.
    sensitivity={}
    for name,lo,hi in [('raw',raw-LOSS_SEM,raw+LOSS_SEM),
                  ('corrected',(raw-LOSS_SEM)/(1.-BLEACH+BLEACH_SEM),
                               (raw+LOSS_SEM)/(1.-BLEACH-BLEACH_SEM))]:
        sensitivity[name]=dict(retained=[lo,hi],equivalent_per_h=[one_rate(hi),one_rate(lo)],
            minimum_slow_below_12=slow_bounds(lo,12.)['infimum'],
            maximum_slow_below_005=slow_bounds(hi,.005)['supremum'])
    return dict(tier=2,published=evidence(),T_h=T,horizons_h=LATER,last_days=LATER[-1]/24.,
          raw=scenario(raw),corrected=scenario(adjusted),sensitivity=sensitivity,
          sensitivity_note='One-SEM input shifts for sensitivity only. No confidence level, likelihood, p value or independence assumption.',
          correction='If bleaching multiplies signal and transfers from fixed to live samples, divide live retention by fixed retention. This is a ratio of means.',
          scope='Only the 15 minute normalized group mean is conditioned on. Initial optical fractions are distinct from counts of molecules or sites.',
          assumptions=['Exponential subpopulations have static, finite nonnegative rates and nonnegative weights summing to one.',
              'The direct comparison assumes optical retention tracks the relevant occupancy, with no free ligand, local rebinding, signal influx, transport or optical transformations.',
              '24/h is the effective virtual off rate. 12/h is a hypothetical lower bound in the stationary challenge. Their predictions here are for a complete wash.',
              'A different preparation, fluorophore dynamics, internalization, cluster exchange or ongoing binding could invalidate the comparison.',
              'The short-window optical measurement alone provides no identified residual bioactivity, long-term occupancy or therapeutic efficacy.'],
          bounds='At or beyond T the signal infimum is m^(t/T), with sharp supremum m. Slow weights are initial optical fractions with K strictly below the threshold.',
          witness_note='One finite two-rate example. A single equivalent rate also fits the same endpoint. Neither distribution is inferred.',
          units='Hours, rates per hour and dimensionless fractions. excess_pp is retained minus predicted in percentage points.')


if __name__=='__main__':
    write('binding_evidence',analyze())
    budget()
