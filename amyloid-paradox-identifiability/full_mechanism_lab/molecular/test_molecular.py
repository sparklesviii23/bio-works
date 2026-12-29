"""Conservation, source checks, interventions, mechanism aliases and counterexamples."""
import numpy as np
import pandas as pd
import pytest
from scipy.integrate import solve_ivp
from .run import (DATA,OUT,source,side_charges,ps_peak,advance,crossing,
                  duration_over,LN2,SIM,BOUND,BIO)

def table(name):return pd.read_csv(OUT/(name+'.csv'))

def test_source_and_results_labels():
    allowed={SIM,BOUND,BIO,'[OBSERVED MOUSE/FLY EXPERIMENT]','[OBSERVED HUMAN SINGLE-CELL/TISSUE]'}
    for d in [DATA,OUT]:
        for f in d.glob('*.csv*'):
            t=pd.read_csv(f)
            assert len(t) and set(t.evidence)<=allowed

def test_isoform_identity_and_charge():
    s=source('tau').set_index('form').sequence
    ref=s['2N4R']
    assert len(ref)==441
    assert ref[:44]+ref[102:]==s['0N4R']
    assert ref[:73]+ref[102:]==s['1N4R']
    for seq in s:
        assert seq[17]==seq[28]=='Y' and seq[261-(441-len(seq))]=='S'
    assert -4.1<side_charges(ref[73:102]).sum()<-3.8
    assert side_charges(ref[44:73]).sum()<side_charges(ref[73:102]).sum()
    assert table('membrane').query("surface_mV==0").partition_multiplier.eq(1).all()

def test_shared_structures():
    v=table('structure')
    for pdb,chain in [('8KDX','A'),('9GHK','B')]:
        t=v[(v.pdb==pdb)&(v.chain==chain)&(v.min_A<=4)]
        assert t.tau441.tolist()==list(range(214,221))
        assert ''.join(t.letter)=='SLPTPPT'
        assert (t.n_pairs_35<=t.n_pairs_40).all() and (t.n_pairs_40<=t.n_pairs_45).all()

def test_abundance_can_reverse_a_fly_contrast():
    v=table('fly_abundance_stress').query("task=='learning3' & repeats=='4R'")
    assert np.isclose(v.gap_difference.iloc[0],10.659)
    assert v.gap_difference.iloc[-1]<0
    assert table('cross_species').query("form=='2N4R'").gap_memory.item()>0
    assert len(table('human_baseline'))==30

def test_distinct_kinetics_are_not_identified():
    v=table('molecular_twins').iloc[1:4]
    assert v.PS_peak.nunique()==1
    assert v.site_signal.nunique()==2 and v.spine_tau.nunique()==2
    assert table('binding').query('relative_Kd==1').ratio.eq(1).all()

def test_compartment_conservation_and_ode():
    for k,f,t in [(.2,.3,1.),(1.,.04,3.),(.01,.05,30.),(0.,0.,1.),(.7,0.,4.)]:
        # Solve the two independent leaflet balances against the analytic one-state solution.
        def model(_,v):
            inward=f*v[1]+k*(v[1]-v[0])
            return [inward,-inward]
        x=solve_ivp(model,[0.,t],[.95,.05],rtol=1e-10,atol=1e-12).y
        assert np.allclose(x.sum(0),1) and x.min()>=0 and x[1].max()<=.5
        assert abs(advance(.05,t,k,f)-x[1,-1])<1e-9
    assert 0<ps_peak(0,xkr=.05)<.5
    assert ps_peak(0)==ps_peak(minutes=0)==ps_peak(scramble=0)==0
    with pytest.raises(ValueError):ps_peak(-1)

def test_threshold_and_residual():
    k=2/3.1;f=LN2/4
    t=crossing(k,f)
    assert np.isclose(ps_peak(minutes=t),.1)
    assert np.isclose(duration_over(0,k,f,2),2-t)
    assert np.isinf(crossing(0,f))
    assert np.isclose(advance(.4,4.,0.,f),.2)
    assert np.isclose(duration_over(.4,0,f,30),8)
    assert np.isclose(advance(0,2000,f*.1/.8,f),.1)
    assert np.all(ps_peak(np.array([1.,2.,3.]))<=.5)

def test_pulse_train_and_counterexample():
    v=table('pulse_trains')
    assert np.allclose(v.pulses*v.on_min,2)
    assert np.allclose(v.pulses*(v.on_min+v.off_min),120)
    assert v.query('pulses==120 & half_min==4').peak.item()<.1
    assert v.query('pulses==120 & half_min==15').peak.item()>.1
    assert v.query('pulses==1 & half_min==4').peak.item()>.1
    t=table('ps_uncertainty').query("stress=='residual'").set_index('strategy')
    assert t.loc['zero_scrambling','tagged_at_offset']==0<t.loc['zero_scrambling','tagged_at_24h']
    assert t.loc['block_recognition','tagged_at_offset']==t.loc['unmodified','tagged_at_offset']
    assert t.loc['block_recognition','recognized_at_offset']==0
    assert not t.newly_tagged.any()

def test_loss_probability_is_not_ps_fraction():
    t=table('loss_clock').query('eligible_share>loss_per_episode')
    p=-t.eligible_share*np.expm1(-t.required_hazard_per_hour*t.dwell_min/60)
    assert np.allclose(p,t.loss_per_episode)

def test_synapse_assays_and_unmeasured_interaction():
    a=table('screen_comparison').set_index('gene')
    assert a.loc['ANO3','above_one']==6 and a.loc['ANO6','above_one']==3
    t=table('annexin_clusters').query("direction=='V5-ITPR1'").iloc[0]
    assert (t.n_fields,t.n_units,t.positive_units)==(9,3,3)
    assert np.isclose(t.difference_pp,12.80130882)
    v=table('unmeasured_interaction')
    s=v.query('missing_joint_arm==0').groupby(['amyloid','ano3_intact']).predicted_signal.std()
    assert np.allclose(s,0)
    assert np.isclose(np.ptp(v.query('missing_joint_arm==1').predicted_signal.to_numpy()),1.)
