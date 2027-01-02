"""Reproduce the finite calculations. Python 3, standard library only.
Inputs transcribed from the studies cited in the paper. No patient data.
Differences follow the order stated in each result.
"""
from pathlib import Path
import math, json, itertools, csv
from fractions import Fraction as F
root=Path(__file__).resolve().parent
result={}
def put(key,**values):
    result[key]=values
def bounds(n,a,m,b,k):
    diffs=[(a+x-b-y)/n for x in range(m+1) for y in range(k+1)]
    return [min(diffs),max(diffs),sum(d<=0 for d in diffs),len(diffs)]
# Postpartum, Table 2, PMID 42566217. All completions of two arm counts.
visit=bounds(70,49,1,27,1)
control=bounds(70,26,23,19,9)
assert control[2:]==[6,240] and visit[2]==0
put('G49',visit=visit,control=control,raw_control=26/47-19/61,
    loss_of_sign_if='unobserved control successes minus intervention successes >= 7',
    least_intervention_successes_for_strict_benefit=3)
# Lee et al., Tables 1 and 2. Percentages in tenths of a percentage point.
# Half-open rounding interval [p-.05,p+.05) percent.
def denominators(n,e,p):
    return [d for d in range(e,n+1) if (2*p-1)*d<=2000*e<(2*p+1)*d]
def span(v):return [min(v),max(v)] if v else []
def audit(n,a,p,b,q):
    u=denominators(n,a,p)
    v=denominators(n,b,q)
    z=sorted(set(u).intersection(n-t for t in v))
    return dict(unexposed=span(u),exposed=span(v),sum_min=min(u)+min(v),
                compatible=span(z),count=len(z),crude_risk=(a+b)/n)
lo=audit(28317,686,82,793,38)
hi=audit(14509,525,135,646,61)
assert lo['count']==0 and hi['count']==29
# Counterfactual sum required for exact agreement at the printed band mean
n=14509
needed=[(n*.086-525)/(n-u) for u in range(3875,3904)]
put('G09',lower=lo,upper=hi,upper_equalizing_risk=span(needed),
    lower_excess_denominators=lo['sum_min']-28317,extra_events_at_central_prediction=n*.086-1171)
# STREAM, PMID 43001742. SAGA/SITE, PMID 42580354.
a=[(35+x)/521-(48+y)/639 for x in range(38) for y in range(36)]
assert len(a)==1368
put('G47',STREAM_crude_difference=119/938-87/942,STREAM_average_curve_gap=2/104,
    STREAM_average_gap_CI=[.3/104,3.7/104],SAGA_mortality_bounds=span(a),
    SAGA_completions=len(a),minimum_missing_stop_deaths_exceeding_margin_if_zero_continue=next(x for x in range(38) if (35+x)/521-48/639>.05))
# NICOTUNE PMID 43252773. Common critical value and symmetric intervals assumed.
d=18.3-8.9
w=3.2+4.4
put('G34',difference=d,conservative_interval=[d-w,d+w],
    simultaneous_marginal_coverage_lower_bound=.90,rounding_safe_interval=[13.85-12.15,22.75-5.65])
# HEPA trials PMID 40767818, 41988923. Conditional sensitivity only.
# Mixing equation m = p h + (1-p) l.
put('G06',active_minus_sham=127-126.5,high_minus_sham=-2.8-.2,
    illustrative_low_if_high_transports={str(p):(.5+3*p)/(1-p) for p in [.25,.5,.75]})
# PMID 39081880, modelled effect. Unit is 100 unrecognized high-risk person-years.
put('G04',remaining_per_100=100-17.9,interval=[100-21.9,100-13.1])
# PMID 43025043. Two-way movement in treatment recommendation (not risk category).
# Old yes/new no minus old no/new yes = .048
put('G12',total_risk_category_movement=.164+.131,net_down=.164-.131,
    loss_bounds=[.552-.504,min(.552,1-.504)],gain_bounds=[0,min(.504,1-.552)],
    event_fraction_in_lost_group_bounds=[.049*.048,.049*.496])
# PMID 38055194. Same participants contribute repeated end points. Use only MACE.
# Confidence envelope uses two marginal 95% CIs, hence >=90% joint coverage.
put('B55',frail_minus_nonfrail_per_1000_person_years=-13.8-(-9.1),
    conservative_90_envelope=[-16.2+8.5,-11.4+9.7],
    crude_rate_ratios=[88.2/102,51.7/60.8])
# STAREE PMID 42670961. Bounds on a union from the two endpoint margins.
def union(a,b,n):return (max(a,b)/n,min(a+b,n)/n)
u=union(297,637,4984)
v=union(412,676,4987)
put('B56',crude_vascular_difference=297/4984-412/4987,crude_disability_composite_difference=637/4984-676/4987,
    union_difference=[u[0]-v[1],u[1]-v[0]])
# Corrected Zheng and Roddick JAMA, Table and Key Points, PMC6439678.
put('B61',break_even_relative_weight=.41/.47,point_net_per_1000={str(w):4.1-w*4.7 for w in [.5,1,2]})
# SPRINT PMID 37401465. Published safety result retained separately.
put('B76',cv_death_hr_ratio=.91/.30,cv_death_conservative_90_envelope=[.52/.59,1.60/.16],
    safety='No significant frailty interaction reported for serious adverse events. Safety equivalence is unresolved.')
assert len(result)==11
(root/'results.json').write_text(json.dumps(result,indent=2,sort_keys=True)+'\n')
print(json.dumps(result,indent=1))
