"""Identification and sampling limits from published CTEPH counts."""
from common import *
from fractions import Fraction as F
from itertools import product


def sharp(p, s, r):
    # p: immediate risk. s: fraction with a later procedure. r: late conditional risk.
    # Return sharp limits on the delayed minus immediate risk in the selected group.
    assert 0 < s <= 1 and 0 <= p <= 1 and 0 <= r <= 1
    return r - min(1, p / s), r - max(0, (p + s - 1) / s)


def event_bounds():
    p, s, r = F(22,52), F(36,53), F(5,36)
    lo, hi = sharp(p,s,r)
    # Construct tables over S, Y0 and Y1. Y1 is defined conditionally on S.
    rows=[]
    for name,effect in [('lower',lo),('upper',hi)]:
        m=r-effect
        pieces=dict(both=s*max(0,r+m-1),early_only=s*min(m,1-r),late_only=s*min(r,1-m),neither=s*max(0,1-r-m),unselected_early=p-s*m,unselected_no_early=1-s-p+s*m)
        assert sum(pieces.values())==1 and min(pieces.values())>=0
        assert pieces["early_only"]+pieces["both"]+pieces["unselected_early"]==p
        assert pieces["both"]+pieces["late_only"]==r*s
        rows.append(dict(limit=name,effect=str(effect),**{k:str(v) for k,v in pieces.items()}))
    save(rows,"race_witness")
    cp=lambda k,n:stats.binomtest(k,n).proportion_ci(confidence_level=1-.05/3,method="exact")
    P,S,R=cp(22,52),cp(36,53),cp(5,36)
    grid=[sharp(x,y,z) for x,y,z in product(P,S,R)]
    l=sharp(P.high,S.low,R.low)[0]
    h=sharp(P.low,S.low,R.high)[1]
    assert (l,h)==(min(a for a,b in grid),max(b for a,b in grid))
    fe=lambda t,alt="two-sided":stats.fisher_exact(t,alternative=alt).pvalue
    save([dict(immediate=float(p),late_rate=float(s),conditional_late_risk=float(r),lo=float(lo),hi=float(hi),joint_outer_lo=l,joint_outer_hi=h,
                naive_late_minus_immediate=float(r-p),naive_fisher=fe([[5,31],[22,30]]),
                null_control_difference=float(p-(1-s+s*r)),one_sided_test=fe([[22,30],[22,31]],"greater"),
                early_comparison_p=fe([[22,30],[5,48]]),
                known_union_min=5/53,known_union_max=10/53)],"race_safety")
    save([dict(margin=k,n=n,events=v,lo=c.low,hi=c.high) for k,n,v,c in [('early',52,22,P),('later procedure',53,36,S),('late given procedure',36,5,R)]],"race_intervals")


def history():
    # Conditional reconstruction. Require complete denominators and conventional rounding.
    def invert(n,y):
        v=[k for k in range(n+1) if (2*y-1)*n<=2000*k<(2*y+1)*n]
        assert len(v)==1
        return v[0]
    a,b=576,136
    series=[]
    for setting,i,j in [("proximal",925,662),("surgery",226,37)]:
        x,y=invert(a,i),invert(b,j)
        t=[[x,a-x],[y,b-y]]
        odds=stats.contingency.odds_ratio(t)
        low,high=odds.confidence_interval()
        series.append(dict(selection=setting,VTE=x,no_VTE=y,N_VTE=a,N_no_VTE=b,full_share=a/(a+b),selected_share=x/(x+y),
             fraction_ratio=(x/a)/(y/b),conditional_OR=odds.statistic,lo=low,hi=high,p=stats.fisher_exact(t).pvalue))
    save(series,"cteph_history")


def onset():
    # H: positive review within the D observed diagnoses. T: cases already present.
    from math import ceil, floor
    out=[]
    for cohort,n,flag,d,h in [('FOCUS radiology',303,8,5,4),('InShape',341,27,9,8)]:
        for i,j in product([0,5,8,9,10],[0,2,5,8,9,10]):
            a,b=F(i,10),F(j,10)
            low=max(0,ceil((h-b*d)/(1-b))) if b<1 else 0
            high=min(d,floor(h/a)) if a else d
            ok=[t for t in range(d+1) if any(0<=h-r<=d-t and r>=a*t and h-r<=b*(d-t) for r in range(t+1))]
            assert ok==list(range(low,high+1))
            out.append(dict(study=cohort,n=n,flagged=flag,total=d,flagged_among_diagnosed=h,
                             missed_diagnoses_per_unflagged=(d-h)/(n-flag),observed_fraction=d/n,
                             min_sensitivity=float(a),max_false_positive=float(b),
                             new_min=d-high if ok else None,new_max=d-low if ok else None,compatible=bool(ok)))
    save(out,'cteph_onset')

if __name__=="__main__":
    event_bounds()
    history()
    onset()
