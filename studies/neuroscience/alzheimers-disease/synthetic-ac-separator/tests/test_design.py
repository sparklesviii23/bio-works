"""Fisher search, dual bounds and fixed seeds."""
from lab.optimality import *
from lab.certify import count
from itertools import combinations

def test_addition_matches_direct_profiled_inverse():
    p=people(320,800,Scenario());e=exposure(p,plan('gap90'),Scenario())
    days=np.array([-28,-16,0,10,20,28,40,65,84,86,90,111,118,146])
    m=Theory.from_sample(assemble(response(e,90),panels(e,days,'D4')))
    f=[1,2,len(days)-1]
    result,base=add_information(info(m,SENSOR),f)
    assert np.allclose(base,design_d(m.select([0]+f),SENSOR)**2)
    for x in range(3,len(days)-1):
        ids=sorted([0,x]+f)
        assert np.allclose(design_d(m.select(ids),SENSOR)**2,result[x],atol=2e-10)

def test_fractional_dual_bounds_random_supports():
    gen=rng(91,99)
    t=np.array([1,2,4,5,9,13,16,19,23,24,27])
    for i in range(6):
        X=gen.normal(size=(len(t)*2,7))
        K=X@X.T+.5*np.eye(len(X));b=gen.normal(size=len(X))
        w=gen.uniform(.05,1,size=len(t))/3
        bd=Bound(K,b)
        ub,_=bd.upper(t,4,w)
        choices=[np.array(s) for s in combinations(range(len(t)),4) if min(np.diff(t[list(s)]))>=3]
        assert max(score(K,b,s) for s in choices)<=ub+1.e-10
        assert len(choices)==count(t,4)
        g=gen.uniform(size=len(t))
        v,ind=select_linear(t,g,4)
        assert np.isclose(v,max(g[s].sum() for s in choices))
        a=np.zeros(len(t));a[ind]=1
        assert np.isclose(bd.eval(a)[0],score(K,b,ind))

def test_discrete_certificate_accounts_for_every_schedule():
    winner=read_json('designs')['D4']
    assert winner['waveform']=='gap90' and winner['days']==[-28,-16,0,17,25,83,87,91,94,103,143,146]
    a=read_csv('discrete_search')
    assert set(r['waveform'] for r in a)==set(PROGRAMS)
    assert sum(int(r['total']) for r in a)==107147876632729
    for r in a:
        assert int(r['evaluated'])+int(r['pruned'])==int(r['total'])
        assert float(r['split'])<float(r['min_eig'])
        if r['waveform']=='gap90':
            assert int(r['total'])==4044456138606
            assert np.isclose(float(r['attained_d']),winner['worst_d'])
        else:
            assert float(r['squared_bound'])<winner['worst_d']**2
    assert len(read_csv('branches'))==8
    for r in read_csv('discrete_checks'):assert np.isclose(float(r['brute_max']),float(r['squared_bound']))
    for r in read_csv('optimality'):
        if r['waveform']!='gap90':assert float(r['upper_d'])<winner['worst_d']

def test_perturbation_and_coarse_programs():
    assert len(read_csv('screen'))==810
    for name in PROGRAMS:
        t,s=plan(name).pulses()
        assert np.all(np.diff(t)>0)
        if name.startswith('gap'):assert t[t>0][0]==int(name[3:])
        if name.startswith('step'):
            assert np.all(s[(t>0)&(t<int(name[4:]))]==.25)
    t=plan('reverse').pulses()[0]
    assert np.array_equal(np.diff(t[t>=0])[:6],[42,14]*3)
    assert np.all(np.diff(plan('monthly').pulses()[0])==28)

def test_stability_and_timing_resolution():
    v=read_csv('convergence')
    assert len(v)==30 and max(float(t['max_relative_change_in_distance']) for t in v)<.003
    s=read_csv('selection_stability')
    assert len(s)==16
    for x,y in zip(s[::2],s[1::2]):
        assert y['seed']==x['seed'] and float(y['screen_solution'])>float(x['screen_solution'])
        assert float(y['locked_distance'])/float(y['screen_solution'])>.90
        assert int(y['optional_overlap'])<=4

