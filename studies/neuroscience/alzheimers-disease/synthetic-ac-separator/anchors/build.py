"""Reproduce the synthetic alignment exercise offline. Requires NumPy."""
from collections import defaultdict
import io
import sys
from pathlib import Path
if __package__ in ('',None):sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from lab.config import publish,write_arrays
from csv import DictReader, DictWriter
from fractions import Fraction as Q
from math import exp, expm1, log
from statistics import NormalDist
import numpy as np

BASE = Path(__file__).resolve().parent
LABEL = "[SYNTHETIC PATIENT CHART — OPTIMAL EXPERIMENTAL DESIGN]"
URL = "https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf"
GAINS = {"CDR-SB": Q(".451")/546, "ADAS-Cog 14": Q("1.442")/546,
         "ADCOMS": Q(".050")/546, "ADCS ADL-MCI": Q("2.016")/546}
WEEKS = {3:13, 6:27, 9:39, 12:53, 15:65, 18:79}
SET = ("FAS+", "FDA FAS")
ARM = ("placebo", "lecanemab")
N = 12000
SEED = 723109


def read(name):
    with (BASE / name).open(encoding="utf-8", newline="") as stream:
        return list(DictReader(stream))


def write(name, rows):
    with io.StringIO(newline="") as stream:
        out = DictWriter(stream, fieldnames=list(rows[0]), lineterminator="\n")
        out.writeheader()
        out.writerows(rows)
        publish(BASE/name,stream.getvalue().encode('utf-8'))


def point(q):
    assert (1000*q).denominator == 1
    return f"{float(q):.3f}"


def decimal(q):
    return f"{float(q):.15g}"


def interpolate(points, day):
    if day == 0:
        return Q(0)
    for (t,y),(t1,y1) in zip(points, points[1:]):
        if t < day <= t1:
            return y+(y1-y)*Q(day-t,t1-t)
    raise ValueError("Outside calibrated dates")


def curves():
    rows, arms = [], []
    targets = defaultdict(lambda: [(0,Q(0))])
    offsets = defaultdict(lambda: [(0,Q(0))])
    for r in read("public.csv"):
        key = (r["analysis"],r["endpoint"])
        group, endpoint = key
        m,sw = int(r["month"]),int(r["study_week"])
        week = sw-1
        day = week*7
        assert sw == WEEKS[m] and group in SET
        assert 0 < int(r["n_placebo"]) <= (875 if group=="FAS+" else 833)
        assert 0 < int(r["n_treated"]) <= (859 if group=="FAS+" else 833)
        sign = 1 if endpoint == "ADCS ADL-MCI" else -1
        delta = Q(r["difference_treated_minus_placebo"])
        assert Q(r["ci_low"]) < delta < Q(r["ci_high"])
        target = sign*delta
        p,t = Q(r["placebo"]),Q(r["treated"])
        printing = target - sign*(t-p)
        assert abs(printing) <= Q(".001")
        gain = GAINS[endpoint]
        previous, yprev = targets[key][-1]
        assert day > previous and target > yprev
        targets[key].append((day,target))
        offset = target-gain*day
        offsets[key].append((day, offset))
        # Equilibrium reference u=1, initial state 1, all integrals are day.
        integral = {"A":Q(day), "B":Q(day), "C":Q(day)}
        match = {k:offset+gain*area for k,area in integral.items()}
        assert all(q == target for q in match.values())
        source = URL + "#page=" + r["page"]
        rows.append(dict(study="Clarity AD 301",phase=3,analysis=group,endpoint=endpoint,
                    month=m,study_week=sw,week=week,six_month_grid=int(m%6==0),
                    n_placebo=r["n_placebo"],n_treated=r["n_treated"],
                    placebo=r["placebo"],treated=r["treated"],target=point(target),
                    A=point(match["A"]),B=point(match["B"]),C=point(match["C"]),
                    gain_per_day=decimal(gain),shared_offset=decimal(offset),source=source,
                    day=day,table=r["table"],positive_direction="treated-placebo" if sign>0 else "placebo-treated",
                    printed_gap_correction=point(printing),gain_exact=str(gain),offset_exact=str(offset),
                    interval_benefit_per_day=decimal((target-yprev)/(day-previous)),label=LABEL))
        if endpoint=="CDR-SB" and m%6==0:
            for arm, observed, count in (("placebo",p,r["n_placebo"]),("lecanemab",t,r["n_treated"])):
                fitted = {k:p if arm=="placebo" else p+sign*(v-printing)
                          for k,v in match.items()}
                assert all(q==observed for q in fitted.values())
                arms.append(dict(study="Clarity AD 301",phase=3,analysis=group,
                                 endpoint=endpoint,arm=arm,month=m,study_week=sw,
                                 week=week,day=day,n=count,target=point(observed),
                                 A=point(fitted["A"]),B=point(fitted["B"]),C=point(fitted["C"]),
                                 source=source,label=LABEL))
    assert len(arms)==12 and len(rows)==18 and sum(a["six_month_grid"] for a in rows)==12
    assert len(targets)==8
    for key in targets:
        assert targets[key][-1][0]==546
        for day in range(547):
            assert interpolate(targets[key],day)==interpolate(offsets[key],day)+GAINS[key[1]]*day
    write("matched.csv",rows)
    write("arms.csv",arms)
    return targets,offsets


def change_probe(targets,offsets):
    key = ("FAS+","CDR-SB")
    g = float(GAINS[key[1]])
    start,width = 182,28
    rows = []
    for h in (3.5,7,14,30,90):
        k=log(2)/h
        phi=lambda t:-expm1(-k*t)/k
        for day in (84,182,183,189,196,209,210,217,224,266,364,448,546):
            gap=max(0,min(width,day-start))
            after=max(0,day-start-width)
            u=int(day<start or day>=start+width)
            x_a=1+expm1(-k*gap)*exp(-k*after)
            area_loss=gap-phi(gap)*exp(-k*after)
            reference=float(interpolate(targets[key],day))
            background=float(interpolate(offsets[key],day))
            score={"A":background+g*(day-area_loss),
                   "B":background+g*day,
                   "C":background+g*(day-gap)}
            assert abs(score["B"]-reference)<1e-14
            assert score["C"]-1e-14<=score["A"]<=score["B"]+1e-14
            if gap==0:
                assert max(abs(value-reference) for value in score.values())<1e-14
            if day==210:
                assert score["C"]<score["A"]<score["B"]
                assert abs(x_a-exp(-k*width))<1e-14
            rows.append(dict(half_days=h,day=day,exposure=u,x_A=decimal(x_a),
                             x_B=1,x_C=u,reference=decimal(reference),
                             A=decimal(score["A"]), B=decimal(score["B"]), C=decimal(score["C"]),
                             A_minus_C=decimal(g*phi(gap)*exp(-k*after)),label=LABEL))
    write("probe.csv",rows)


def legacy():
    old,=read("legacy.csv")
    assert (old["case"],old["structure"],old["point"],old["h_weeks"])==("fixed_rate","moderate","fit","2")
    n=int(old["draws_per_truth"])
    a,c=[Q(old["correct_"+m+"_rate"])*n for m in "AC"]
    accuracy=(a+c)/(2*n)
    assert a.denominator==c.denominator==1
    assert accuracy==Q(old["balanced"])==Q("0.514")
    oracle=NormalDist().cdf(float(old["d_full"])/2)
    assert abs(oracle-float(old["oracle_full"]))<1e-12
    write("benchmark.csv",[dict(benchmark="Earlier summary-vector simulation",half_days=14,
        classes="A vs C",truth_draws_each=n,correct_A=int(a),correct_C=int(c),
        balanced_accuracy=decimal(accuracy),all32_known_pair_accuracy=decimal(oracle),
        selected_train=12,selected_held=4,core_train=10,clarity_held=6,label=LABEL)])


def coarse():
    """Calibration-only cohorts. One copy represents the exact A/B/C tie."""
    rng = np.random.default_rng(SEED)
    values = {(r["analysis"],r["arm"],int(r["month"])):Q(r["target"]) for r in read("arms.csv")}
    weeks = np.array([0,26,52,78])
    months = np.array([0,6,12,18])
    shape = (2,2,N,4)
    raw = np.empty(shape,dtype=np.int8)
    shift = np.zeros_like(raw)
    wanted = np.zeros((2,2,4),dtype=np.int64)
    audit = []
    for j,arm in enumerate(ARM):
        # Shared random draws across analysis scenarios. No participant
        # correspondence with any source study is asserted.
        initial = rng.standard_normal(N)
        slope = rng.standard_normal(N)
        err = rng.standard_normal((N,4))
        for t in range(1,4):
            err[:,t]=.55*err[:,t-1]+np.sqrt(1-.55**2)*err[:,t]
        changes = (1.45*slope[:,None]*(weeks/78)+.85*(err-err[:,:1]))
        for i,group in enumerate(SET):
            base_mean = ((3.22,3.17),(3.21,3.17))[i][j]
            baseline = np.clip(np.rint(2*(base_mean+1.35*initial)),1,18).astype(np.int8)
            raw[i,j,:,0] = baseline
            for t,month in enumerate(months[1:],1):
                anchor=values[group,arm,int(month)]
                latent = baseline+2*(float(anchor)+changes[:,t])
                observed=np.clip(np.rint(latent),0,36).astype(np.int8)
                raw[i,j,:,t] = observed
                desired=2*N*anchor
                assert desired.denominator==1
                wanted[i,j,t]=int(desired)
                current=int((observed-baseline).sum(dtype=np.int64))
                difference=int(desired)-current
                step=int(np.sign(difference))
                valid=np.flatnonzero((observed+step>=0)&(observed+step<=36))
                # Cheapest one-tick shifts first. A stable sort preserves
                # index order in a tie. |difference| ticks is the exact
                # lower bound on total absolute displacement.
                cost=1+2*step*(observed[valid]-latent[valid])
                order=valid[np.argsort(cost,kind="stable")]
                assert len(order)>=abs(difference)
                shift[i,j,order[:abs(difference)],t]=step
                aligned=observed+shift[i,j,:,t]
                final=int((aligned-baseline).sum(dtype=np.int64))
                assert final==desired
                assert int(abs(shift[i,j,:,t]).sum())==abs(difference)
                audit.append(dict(analysis=group,arm=arm,month=month,week=weeks[t],synthetic_n=N,
                    target=point(anchor),before_total_ticks=current,required_total_ticks=int(desired),
                    signed_ticks=difference,changed_rows=abs(difference),after_total_ticks=final,
                    exact_mean=point(Q(final,2*N)),before_mean=decimal(Q(current,2*N)),
                    min_score=float(aligned.min()/2),max_score=float(aligned.max()/2),
                    sd_of_change=decimal(np.std((aligned-baseline)/2,ddof=1)),seed=SEED,label=LABEL))
    aligned=raw+shift
    assert np.all((0<=aligned)&(aligned<=36))
    assert np.all(abs(shift)<=1) and np.all(shift[:,:,:,0]==0)
    assert np.all(np.diff(wanted[:,:,1:],axis=-1)>0)
    assert np.all(wanted[:,0,1:]>wanted[:,1,1:])
    assert np.all(np.any(aligned[:,0,:,:]!=aligned[:,1,:,:],axis=(1,2)))
    write_arrays(BASE/"coarse.npz", scores2=aligned,raw2=raw,shift2=shift,
        target_change_ticks=wanted,week=weeks,month=months,analysis=np.array(SET),
        arm=np.array(ARM),mechanisms=np.array(["A","B","C"]),seed=SEED,label=LABEL)
    with np.load(BASE/"coarse.npz", allow_pickle=False) as pack:
        a=pack["scores2"]
        assert a.shape==shape and np.array_equal(a,pack["raw2"]+pack["shift2"])
        assert np.array_equal((a-a[:,:,:,:1]).sum(axis=2,dtype=np.int64),pack["target_change_ticks"])
    write("alignment.csv",audit)


def main():
    if not __debug__:
        raise RuntimeError("Run with Python assertions enabled")
    targets,offsets=curves()
    change_probe(targets,offsets)
    legacy()
    coarse()
    for file in ("matched.csv","arms.csv"):
        assert all(row["target"]==row["A"]==row["B"]==row["C"] for row in read(file))
    print("Verified 18 Phase 3 contrasts, 12 six-month arm means with 12,000 synthetic profiles per arm, and the frozen 51.4% benchmark.")


if __name__=="__main__":
    main()

