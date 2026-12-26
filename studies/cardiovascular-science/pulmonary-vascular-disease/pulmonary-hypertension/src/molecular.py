"""Model-based discrimination. No structure design, treatment proposal or dosing calculator."""

from common import *
from scipy.optimize import brentq
from itertools import permutations, product, combinations
from scipy.integrate import solve_ivp
import json

L = PR / "l1/results"
rng = np.random.default_rng(2026121501)


def calibrate():
    g = pd.read_csv(PR / "p3/results/gbsa.csv").query('mutant=="WT"')
    assert np.allclose(g.complex - g.receptor - g.partner, g.endpoint, atol=1e-8)
    d = g.pivot(index="ligand", columns="copy", values="endpoint")
    c = pd.read_csv(L / "calibration.csv", index_col=0)
    d["kd_pm"] = c.trap
    d["energy"] = d[["A", "B"]].mean(axis=1)
    # Apparent free energy standardized to 1 M, temperature is an illustrative 298.15 K.
    RT = 0.00198720425864 * 298.15
    d["apparent_dg"] = RT * np.log(d.kd_pm * 1e-12)
    d["residual"] = d.energy - d.apparent_dg
    d["copy_span"] = (d.A - d.B).abs()
    save(d.reset_index(), "binding_energy")
    assert len(d) == 5

    def ranks(y):
        return stats.rankdata(y) - 3

    x = ranks(d.kd_pm)
    Y = np.array(list(permutations(x)))

    def rho(v):
        z = ranks(v)
        return x @ z / (np.linalg.norm(z) * np.linalg.norm(x))

    rows = []
    for a in ("A", "B", "energy"):
        u = ranks(d[a])
        p = (np.abs(Y @ u) >= abs(x @ u) - 1e-9).mean()
        rows.append(
            dict(
                copy=a,
                rho=rho(d[a]),
                p=p,
                offset_error=np.ptp((d[a] - d.apparent_dg).values) / 2,
            )
        )
    save(rows, "binding_replay")
    # All order changes occur at pairwise crossings of barycentric averages.
    cut = [0.0, 1.0]
    pr = []
    for i, j in combinations(d.index, 2):
        v = d.loc[i] - d.loc[j]
        da = v.A
        db = v.B
        if da * db < 0:
            cut.append(db / (db - da))
        pr.append(
            dict(
                first=i,
                second=j,
                copy_A=da,
                copy_B=db,
                apparent=v.apparent_dg,
                wrong_both=int(da * v.apparent_dg < 0 and db * v.apparent_dg < 0),
                sign_reversal=int(da * db < 0),
            )
        )
    cut = np.unique(cut)
    ro = []
    for l, h in zip(cut[:-1], cut[1:]):
        z = (l + h) / 2
        ro.append(dict(lower=l, upper=h, rho=rho(z * d.A + (1 - z) * d.B)))
    save(ro, "binding_intervals")
    save(pr, "binding_pairs")
    # Literature ranges from Table 2, PMC11346422. Different platforms, Cartesian states not independent experiments.
    values = {
        "ActA": [22, 23, 43, 59, 90],
        "ActB": [9.5, 61, 53],
        "GDF11": [573, 52],
        "BMP9": [6430],
        "BMP10": [88.6, 381, 1000],
    }
    variants = np.stack([ranks(v) for v in product(*(values[a] for a in d.index))])
    slopes = []
    for l, h in zip(cut[:-1], cut[1:]):
        z = (l + h) / 2
        v = ranks(z * d.A + (1 - z) * d.B)
        slopes.extend(
            variants @ v / (np.linalg.norm(variants, axis=1) * np.linalg.norm(v))
        )
    ref = []
    for vals in product(*(values[a] for a in d.index)):
        ref.append(stats.spearmanr(vals, d.energy).statistic)
    gtab = [
        dict(
            kd_combinations=len(ref),
            order_intervals=len(ro),
            min_rho=min(t["rho"] for t in ro),
            max_rho=max(t["rho"] for t in ro),
            wrong_both=sum(t["wrong_both"] for t in pr),
            mean_energy_min_lit=min(ref),
            mean_energy_max_lit=max(ref),
            both_min=min(slopes),
            both_max=max(slopes),
            median_copy_span=d.copy_span.median(),
            apparent_span=np.ptp(d.apparent_dg),
            offset_floor=np.ptp(d.residual) / 2,
        )
    ]
    save(gtab, "binding_robustness")
    print(gtab, flush=True)
    # Independent least-squares cross-assay prediction on uncensored rows only.
    v = c.dropna(subset=["IC50"]).query("lower==0")
    out = []
    for k in v.index:
        tr = v.drop(k)
        bb = np.polyfit(np.log(tr.trap), np.log(tr.IC50), 1)
        p = np.exp(np.polyval(bb, np.log(v.loc[k, "trap"])))
        truth = v.loc[k, "IC50"]
        out.append(
            dict(ligand=k, predicted=p, observed=truth, fold=max(p / truth, truth / p))
        )
    save(out, "binding_reporter")


def assay():
    # A two-ligand aggregate consistency check, with no sample-level covariance.
    r = np.exp2([-0.28, -0.63])
    K = np.array([7480.0, 77.4])
    D = K * (1 / r - 1)
    eq = lambda b: K * (1 - r) / (r - b)
    eps = brentq(lambda b: eq(b)[0] - eq(b)[1], 0, min(r) - 1e-12)
    common = eq(eps).mean()
    assert np.allclose(eps + (1 - eps) / (1 + common / K), r)
    rows = []
    # Alternative antigen pools with the same observations and fixed bound visibility.
    for model, d, b in [
        ("shared", common, eps),
        ("antigen only", 0, 0),
        ("weak binding", D[1], 0),
        ("visible complexes", 1000, 0.8),
    ]:
        total = r / (b + (1 - b) / (1 + d / K))
        free = total / (1 + d / K)
        for k, g in enumerate(["BMP9", "BMP10"]):
            rows.append(
                dict(
                    model=model,
                    gene=g,
                    signal=r[k],
                    inferred_free_only=D[k],
                    common_scale=d,
                    visible=b,
                    total=total[k],
                    free=free[k],
                )
            )
    save(rows, "bmp_equivalent")

    def signals(x, a, e=eps, t=1):
        return t * (e + (1 - e) / (1 + x * a))

    def invert(x, y):
        ratio = ((y[..., 2] - y[..., 1]) / (x[1] - x[2])) / (
            (y[..., 1] - y[..., 0]) / (x[0] - x[1])
        )
        a = (ratio - 1) / (x[0] - ratio * x[2])
        f0 = 1 / (1 + x[0] * a)
        f2 = 1 / (1 + x[2] * a)
        amp = (y[..., 2] - y[..., 0]) / (f2 - f0)
        t = y[..., 0] + amp * (1 - f0)
        e = 1 - amp / t
        return a, t, e

    out = []
    for x in ([1.0, 0.5, 0.25], [1.0, 0.2, 0.01], [1.0, 0.1, 0.001]):
        x = np.array(x)
        for k, g in enumerate(["BMP9", "BMP10"]):
            a = common / K[k]
            y = signals(x, a)
            v, t, z = invert(x, y)
            assert np.allclose([a, 1, eps], [v, t, z])
            for sigma in [0.002, 0.01, 0.05]:
                # Relative additive Gaussian instrument error, no lower limit assumed.
                yy = y * (1 + sigma * rng.normal(size=(30000, 3)))
                with np.errstate(divide="ignore", invalid="ignore"):
                    aa, tt, ee = invert(x, yy)
                    ok = (aa >= 0) & (tt > 0) & (ee >= 0) & (ee <= 1)
                    free = tt / (1 + aa)
                    truth = 1 / (1 + a)
                    good = ok & (np.abs(np.log(free / truth)) < np.log(1.25))
                out.append(
                    dict(
                        gene=g,
                        x2=x[1],
                        x3=x[2],
                        relative_noise=sigma,
                        true_a=a,
                        physical=ok.mean(),
                        within_factor_1_25=good.mean(),
                        conditional_median=np.median(free[ok]) if ok.any() else np.nan,
                        free_truth=truth,
                    )
                )
    save(out, "bmp_inverse")
    # Check misspecification with an extra bound class. Three fitted readings and one withheld.
    x = np.array([1.0, 0.2, 0.01])
    mis = []
    for a in (1, 10, 100):
        for weight in (0.1, 0.5, 0.9):

            def mix(t):
                return weight * signals(t, a) + (1 - weight) * signals(t, 0.05 * a)

            va, vt, ve = invert(x, mix(x))
            hold = 0.05
            mis.append(
                dict(
                    a=a,
                    w=weight,
                    estimated_a=va,
                    apparent_free=vt / (1 + va),
                    true_free=weight / (1 + a) + (1 - weight) / (1 + 0.05 * a),
                    heldout_abs_error=abs(mix(hold) - signals(hold, va, ve, vt)),
                )
            )
    save(mis, "bmp_mixture_failure")


def competition():
    # Minimal mass-action example: two soluble ligands share one finite receptor and one binding sink.
    from scipy.optimize import least_squares

    def solve(t, k):
        # f=(L1,L2,R,sink). Receptor/ligand complexes and soluble complexes.
        S = np.array([[1, 0, 1, 0], [0, 1, 1, 0], [1, 0, 0, 1], [0, 1, 0, 1]])
        c = 1 / np.array([0.3, 0.1, k, 0.03])
        T = np.array([1, 4, 1, t])

        def val(y):
            f = np.exp(y)
            b = c * np.exp(S @ y)
            return f + S.T @ b - T, np.diag(f) + S.T @ (b[:, None] * S), b

        fit = least_squares(
            lambda y: val(y)[0] / T,
            np.log(T),
            jac=lambda y: val(y)[1] / T[:, None],
            ftol=1e-13,
            xtol=1e-13,
            gtol=1e-13,
        )
        res, J, b = val(fit.x)
        slope = S @ np.linalg.solve(J, [0, 0, 0, t])
        assert np.max(abs(res)) < 1e-8 and np.linalg.eigvalsh(J).min() > 0
        return b[0], b[1], slope[0], slope[1], np.max(abs(res))

    data = []
    for k in [0.01, 0.1, 1, 10, 100]:
        for t in np.logspace(-3, 2, 61):
            a, b, u, v, err = solve(t, k)
            if np.isclose(t, 1):
                diff = (
                    np.log(solve(t * np.exp(1e-5), k)[0])
                    - np.log(solve(t * np.exp(-1e-5), k)[0])
                ) / 2e-5
                assert np.isclose(diff, u, atol=1e-7)
            data.append(
                dict(
                    relative_K=k,
                    sink=t,
                    channel1=a,
                    channel2=b,
                    slope1=u,
                    slope2=v,
                    error=err,
                )
            )
    save(data, "competition")


def matrix():
    # Two positive deposits, mature pool limits the reachable recovery with blocked production.
    # X(0)=1, irreducible floor F, production fraction u, releasable component half-life H.
    data = []
    for F, u, h, target in product(
        [0, 0.2, 0.4, 0.6, 0.8], [0, 0.1, 0.25, 0.5], [1, 4, 12], [0.4, 0.6, 0.8]
    ):
        final = F + (1 - F) * u
        first = (
            h * np.log2((1 - final) / (target - final))
            if final < target - 1e-12
            else np.inf
        )
        val = lambda t: final + (1 - final) * 2 ** (-t / h)
        if np.isfinite(first):
            assert np.isclose(val(first), target)
        data.append(
            dict(
                floor=F,
                production=u,
                half_life=h,
                goal=target,
                asymptote=final,
                reachable=np.isfinite(first),
                time=first if np.isfinite(first) else np.nan,
                at12=val(12),
                at24=val(24),
            )
        )
    save(data, "matrix_turnover")
    # Positive feedback producing a fold. Equilibrium count by exact cubic coefficients.
    rows = []
    for gain in [1.2, 1.52, 1.55, 1.65, 1.8, 2.0]:
        for drive in np.linspace(0.001, 0.35, 350):
            r = np.roots([1, -(drive + gain), 1, -drive])
            roots = np.sort(r.real[(abs(r.imag) < 1e-9) & (r.real > 0)])
            st = 2 * gain * roots / (1 + roots**2) ** 2 < 1
            rows.append(
                dict(
                    gain=gain,
                    drive=drive,
                    roots=len(roots),
                    stable=st.sum(),
                    lo=roots[0],
                    hi=roots[-1],
                )
            )
    df = pd.DataFrame(rows)
    assert df[df.gain < 8 * np.sqrt(3) / 9].roots.max() == 1
    save(df, "matrix_folds")
    # Fixed time-scale counterexamples to pressure identifying changes in matrix.
    x = []
    for t in [0, 0.5, 1, 2, 4, 8]:
        for name, alpha in [
            ("tone only", 0.0),
            ("slow matrix", 0.15),
            ("worsening matrix", -0.15),
        ]:
            p = 1 - 0.25 * (1 - np.exp(-2 * t))
            m = 1 - alpha * (1 - np.exp(-0.4 * t))
            tone = p / m
            assert np.isclose(tone * m, p)
            x.append(dict(model=name, time=t, load=p, matrix=m, tone=tone))
    save(x, "pressure_twins")


def domains():
    out = []
    for e in [0, 0.05, 0.15, 0.25, 0.375, 0.5, 0.65, 0.7, 0.74, 0.75]:
        t = np.full((4, 4), e / 3)
        np.fill_diagonal(t, 1 - e)
        h = 1 - 4 * e / 3
        v = np.array([-2, -1, 1, 2])
        assert np.allclose(t @ v, v * h)
        out.append(
            dict(
                error=e,
                retained_contrast=h,
                rank=np.linalg.matrix_rank(t),
                inflation=1 / h**2 if h > 0 else np.nan,
            )
        )
    save(out, "domain_misclassification")
    # All inversions in this exercise use measurements or mathematical witnesses, not intervention predictions.
    p = pd.read_table(PR / "uni/data/clin.tsv", low_memory=False)
    c = p[
        (p.Assembly == "GRCh38")
        & p.ClinicalSignificance.isin(
            ["Pathogenic", "Likely pathogenic", "Pathogenic/Likely pathogenic"]
        )
    ].drop_duplicates("VariationID")
    pos = pd.to_numeric(c.Name.str.extract(r"\(p\.[A-Z][a-z]{2}(\d+)")[0])
    domain = (
        pd.cut(
            pos,
            [0, 26, 150, 171, 202, 504, 1038],
            labels=["leader", "extracellular", "TM", "linker", "kinase", "tail"],
        )
        .astype("object")
        .fillna("unresolved")
    )
    frame = pd.DataFrame(
        {
            "domain": domain,
            "class": np.select(
                [
                    c.Name.str.contains("Ter|fs|delins", na=False),
                    c.Name.str.contains(
                        r"\(p\.[A-Z][a-z]{2}\d+[A-Z][a-z]{2}\)", na=False
                    ),
                ],
                ["stop/fs/delins text", "missense text"],
                default="other text",
            ),
        }
    )
    save(
        frame.groupby(["domain", "class"]).size().rename("rows").reset_index(),
        "clinvar_limits",
    )


if __name__ == "__main__":
    calibrate()
    assay()
    competition()
    matrix()
    domains()
