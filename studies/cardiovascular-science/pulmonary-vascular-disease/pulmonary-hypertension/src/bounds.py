"""Sharp bounds for selected missing links in the PH atlas. All synthetic parameters are illustrative."""

from common import *
from scipy.special import logit, expit
from scipy.optimize import linprog
from itertools import product


def vessels():
    out = []
    for name, w, p in [
        ("equal 2", [1, 1], [0.5, 0.5]),
        ("unequal 2", [1, 3], [0.5, 0.5]),
        ("equal 24", [1] * 24, np.linspace(0.05, 0.95, 24)),
        ("dominant region", [1] * 24 + [40], [0.5] * 25),
    ]:
        pm = np.ones(1)
        for j, q in zip(w, p):
            piece = np.zeros(j + 1)
            piece[[0, -1]] = [1 - q, q]
            pm = np.convolve(pm, piece)
        if len(set(w)) == 1:
            assert np.all(pm[1:-1] ** 2 >= pm[:-2] * pm[2:] - 1e-14)
        assert np.isclose(pm.sum(), 1)
        for j, q in enumerate(pm):
            out.append(dict(case=name, x=j, probability=q))
    save(out, "aggregate_modes")
    # From a single cross-section sampled fraction we cannot infer a unique age, fitness or recruitment.
    out = []
    for f0 in [0.001, 0.03, 0.2]:
        for f in [0.5, 0.9]:
            for t in [1, 5, 20]:
                s = (logit(f) - logit(f0)) / t
                b = np.log((1 - f0) / (1 - f)) / t
                assert np.isclose(
                    expit(logit(f0) + s * t), 1 - (1 - f0) * np.exp(-b * t)
                )
                out.append(
                    dict(
                        start=f0,
                        end=f,
                        time=t,
                        selection_rate=s,
                        recruitment_only_rate=b,
                    )
                )
    save(out, "clone_snapshot")


def unpaired():
    z = pd.read_csv(PR / "wall1/results/donors.csv", dtype={"study": str})
    b = pd.read_csv(PR / "wall1/results/blood.csv")
    rows = []
    for k in ["lock", "reserve"]:
        for study, sub in z[
            (z.case == 1) & (z.study.isin(["48149", "117261", "113439"]))
        ].groupby("study"):
            # The coupling is over masses, not labels. Use each observation with empirical weight 1/n.
            x = np.sort(b[k].to_numpy())
            y = np.sort(sub[k].dropna().to_numpy())
            n, m = len(x), len(y)
            if m < 2:
                continue
            u, v = (x - x.mean()) / x.std(), (y - y.mean()) / y.std()
            a, c = np.repeat(u, m), np.repeat(v, n)
            lo, hi = np.mean(a * c[::-1]), np.mean(a * c)
            # Verify endpoints by an independent optimal-transport LP.
            from scipy.sparse import kron, eye, vstack

            A = vstack([kron(eye(n), np.ones((1, m))), kron(np.ones((1, n)), eye(m))])
            for s, e in [(1, lo), (-1, hi)]:
                q = linprog(
                    s * np.outer(u, v).ravel(),
                    A_eq=A,
                    b_eq=np.r_[np.full(n, 1 / n), np.full(m, 1 / m)],
                    method="highs",
                )
                assert q.success and np.isclose(q.fun * s, e)
            rows.append(
                dict(
                    score=k,
                    blood_n=n,
                    study=study,
                    tissue_n=m,
                    pearson_min=lo,
                    pearson_max=hi,
                )
            )
    assert len(rows) >= 2
    save(rows, "blood_coupling")


def coding():
    rows = []
    for sens, spec in [(0.90, 0.95), (0.9, 0.995), (0.9, 0.999), (0.8, 0.99)]:
        for p in [0.001, 0.01, 0.05, 0.2]:
            tp = p * sens
            fp = (1 - p) * (1 - spec)
            fn = p - tp
            tn = (1 - p) * spec
            rows.append(
                dict(
                    prevalence=p,
                    sensitivity=sens,
                    specificity=spec,
                    ppv=tp / (tp + fp),
                    npv=tn / (tn + fn),
                    referrals_per_true=(tp + fp) / tp,
                    specificity_for_80ppv=1 - (1 - 0.8) / 0.8 * tp / (1 - p),
                    attenuation=tp / (tp + fp) - fn / (fn + tn),
                )
            )
    save(rows, "screen_transport")
    # A two-population spectrum example. Marginal code positivity can even reverse the true difference.
    out = []
    for arm, p, se, sp in [("A", 0.02, 0.9, 0.95), ("B", 0.04, 0.9, 0.995)]:
        raw = se * p + (1 - sp) * (1 - p)
        out.append(
            dict(
                site=arm,
                true_rate=p,
                observed_rate=raw,
                corrected=(raw + sp - 1) / (se + sp - 1),
            )
        )
    assert out[0]["observed_rate"] > out[1]["observed_rate"]
    save(out, "coding_reversal")
    # Effect of verification bias. Exact bounds when only the screened positives have reference labels.
    out = []
    for screened, verified, diseased in [(10000, 300, 75), (10000, 800, 400)]:
        for fn_upper in [1, 0.05, 0.01, 0.001, 0]:
            missed = np.floor((screened - verified) * fn_upper)
            out.append(
                dict(
                    screened=screened,
                    verified_positive_screen=verified,
                    true_positives=diseased,
                    assumed_max_disease_in_negatives=fn_upper,
                    min_sensitivity=diseased / (diseased + missed),
                    max_sensitivity=1,
                    prevalence_lo=diseased / screened,
                    prevalence_hi=(diseased + missed) / screened,
                )
            )
    save(out, "verification_bias")


def repeated():
    # Dimensionless exposure variable with identical time-average 1. No drug or dosing parameter.
    rows = []
    for u in [0, 0.25, 0.5, 0.75, 1]:
        a = np.array([1 - u, 1 + u])
        rows.append(
            dict(
                amplitude=u,
                avg=a.mean(),
                concave=(a / (1 + a)).mean(),
                linear=a.mean(),
                convex=(a * a).mean(),
                high_threshold=(a > 1.5).mean(),
                low_threshold=(a > 0.5).mean(),
            )
        )
    save(rows, "exposure_curvature")
    # At common means, order affects final state depending on time constant.
    rows = []
    for tau in [0.1, 1, 10]:
        for xs in [[0.5, 1.5], [1.5, 0.5], [1.0, 1.0]]:
            v = 0
            for x in xs:
                v = x + (v - x) * np.exp(-1 / tau)
            rows.append(dict(tau=tau, first=xs[0], last=xs[-1], state_end=v))
    save(rows, "history_order")
    # Binary potential outcomes at one common horizon, illustrative, no time censoring.
    rows = []
    for c, t in [(0.5, 0.2), (0.2, 0.15), (0.1, 0.1)]:
        for both in [max(0, c + t - 1), min(c, t)]:
            p = [1 - c - t + both, c - both, t - both, both]
            assert min(p) >= -1e-10 and np.isclose(sum(p), 1)
            rows.append(
                dict(
                    control_risk=c,
                    active_risk=t,
                    neither=p[0],
                    benefits=p[1],
                    harmed=p[2],
                    both=p[3],
                )
            )
    save(rows, "benefit_bounds")
    # Equal measured surrogate and outcome margins can support opposite mediation.
    rows = []
    for a in [-1, 0, 1, 2]:
        # A randomized A, U and E independent standard normals, S=A+U, Y=A+U+E in every law.
        # Y=a*S + (1-a)*(A+U) + E has the same observed joint density.
        rows.append(
            dict(
                surrogate_to_outcome=a,
                direct_effect=1 - a,
                unobserved_loading=1 - a,
                mean_S_contrast=1,
                mean_Y_contrast=1,
                within_arm_cov=1,
                within_arm_varY=2,
            )
        )
    save(rows, "surrogate_twins")
    # At random sampling independent across modalities vs sharp Frechet bounds.
    rows = []
    for n in [2, 4, 6, 8]:
        for p in [0.8, 0.9, 0.95, 0.99]:
            rows.append(
                dict(
                    required_measurements=n,
                    each_retained=p,
                    complete_lower=max(0, 1 - n * (1 - p)),
                    complete_upper=p,
                    complete_independence=p**n,
                )
            )
    save(rows, "cohort_coverage")
    rows = []
    for p, r in [(0.8, 0.20), (0.95, 0.20), (177 / 203, 0.20)]:
        for delta in [0, 0.1, 0.3, 1]:
            rows.append(
                dict(
                    retention=p,
                    hypothetical_observed_risk=r,
                    max_abs_shift=delta,
                    total_min=p * r + (1 - p) * max(0, r - delta),
                    total_max=p * r + (1 - p) * min(1, r + delta),
                )
            )
    save(rows, "attrition")


if __name__ == "__main__":
    vessels()
    unpaired()
    coding()
    repeated()
