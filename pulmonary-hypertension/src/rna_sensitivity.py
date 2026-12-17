"""Signal stability, measurement assumptions and a separate illustrative joint-state bound."""

from pseudouridine import read
from common import *
from scipy.optimize import linprog
from itertools import product, combinations


def signal():
    m, tags = read()
    assert tags[0] == "PH1" and tags[5] == "Control1"
    x = m[m.SYMBOL == "TGFBI"]
    assert len(x) == 11
    depth, counts = [
        np.stack(
            [
                x[[t + "_" + ch + "_" + s for t in tags]].to_numpy(dtype=int)
                for ch in ["Treat", "Input"]
            ]
        )
        for s in ["depth", "gap"]
    ]
    assert np.all((0 <= counts) & (counts <= depth) & (depth > 0))
    y = counts / depth
    d = y[0] - y[1]
    tar = np.r_[np.ones(5), -np.ones(5)] / 5
    k = np.array(list(combinations(range(10), 5)))
    W = np.full((252, 10), -0.2)
    W[np.arange(252)[:, None], k] = 0.2
    assert np.allclose(tar, W[0])
    rows = []

    def test(name, z, ng=11):
        u = W @ z
        rows.append(
            dict(
                method=name,
                sites=ng,
                n=10,
                PH=z[:5].mean(),
                control=z[5:].mean(),
                delta=u[0],
                exact_p=np.mean(abs(u) >= abs(u[0]) - 1e-10),
                min_separation=z[:5].min() - z[5:].max(),
                minimum_after_drop1=min(
                    [np.delete(z[:5], j).mean() - z[5:].mean() for j in range(5)]
                    + [z[:5].mean() - np.delete(z[5:], j).mean() for j in range(5)]
                ),
            )
        )

    test("equal", d.mean(axis=0))
    test("equal background corrected", (d / (1 - y[1])).mean(axis=0))
    transfer = counts.sum(axis=1) / depth.sum(axis=1)
    test("per person pooled gaps over pooled depth", transfer[0] - transfer[1])
    test(
        "fixed harmonic depth weights",
        np.average(d, axis=0, weights=1 / (1 / depth).sum(axis=(0, 2))),
    )
    test("median site", np.median(d, axis=0))
    pooled = counts.sum(axis=2) / depth.sum(axis=2)
    for h in [1, 5, 10, 20, 50]:
        adjusted = (counts + h * pooled[:, :, None]) / (depth + h)
        test(
            "shrink to pooled site rate " + str(h),
            (adjusted[0] - adjusted[1]).mean(axis=0),
        )
    for k in range(11):
        test("omit site " + str(k + 1), np.delete(d, k, axis=0).mean(axis=0), 10)
    save(rows, "psi_estimators")
    # Conditional exchangeable-read null and donor bootstrap target different uncertainty.
    rng = np.random.default_rng(9523471)
    draw = 30000
    null = np.zeros((draw, 10))
    for ch, sgn in [(0, 1), (1, -1)]:
        for i in range(len(x)):
            q = rng.multivariate_hypergeometric(
                depth[ch, i], counts[ch, i].sum(), size=draw
            )
            assert np.all(q.sum(1) == counts[ch, i].sum())
            null += sgn * q / depth[ch, i] / len(x)
    w = null @ tar
    v = d.mean(0)
    ref = v @ tar
    bs = (
        np.column_stack(
            [
                rng.multinomial(5, np.ones(5) / 5, size=draw),
                -rng.multinomial(5, np.ones(5) / 5, size=draw),
            ]
        )
        / 5
    )
    q = bs @ v
    save(
        [
            dict(
                draws=draw,
                observed=ref,
                read_null_p=(1 + np.sum(abs(w) >= abs(ref) - 1e-10)) / (1 + draw),
                read_null_low=np.quantile(w, 0.025),
                read_null_high=np.quantile(w, 0.975),
                paired_channel_donor_boot_lo=np.quantile(q, 0.025),
                paired_channel_donor_boot_hi=np.quantile(q, 0.975),
                processed_PH=depth[0, :, :5].sum(),
                processed_control=depth[0, :, 5:].sum(),
                input_PH=depth[1, :, :5].sum(),
                input_control=depth[1, :, 5:].sum(),
            )
        ],
        "psi_uncertainty",
    )
    # Exact bias threshold for a group-differential error when the calibration slope is constant and positive.
    out = []
    for err in [0, 0.02, 0.04, 0.06, 0.07, 0.08, 0.10]:
        for slope in [1, 0.75, 0.5, 0.25]:
            out.append(
                dict(
                    hypothetical_calibration_slope=slope,
                    abs_group_error_at_most=err,
                    contrast_bound_low=max(-1, (ref - err) / slope),
                    contrast_bound_hi=min(1, (ref + err) / slope),
                    sign_robust=err < ref,
                )
            )
    save(out, "psi_bias")


def occupancy():
    # Dimensionless hypothetical state scores. No measured PH occupancy or sequence-specific parameter is used.
    states = np.array(list(product([0, 1], repeat=3)))
    out = []
    for p in [[0.5, 0.5, 0.5], [0.25, 0.25, 0.25], [0.3, 0.55, 0.75]]:
        p = np.array(p)
        w = np.prod(np.where(states, p, 1 - p), axis=1)
        for k, b in [
            ("any modified", states.sum(1) > 0),
            ("all modified", states.sum(1) == 3),
            (
                "synthetic two-state ensemble",
                1
                / (
                    1 + np.exp(2 - 4 * states[:, 0] * states[:, 1] + 1.5 * states[:, 2])
                ),
            ),
        ]:
            v = b.astype(float)
            low, high = [
                linprog(
                    j * v,
                    A_eq=np.vstack((np.ones(len(v)), states.T)),
                    b_eq=np.r_[1, p],
                    bounds=(0, None),
                    method="highs",
                )
                for j in [1, -1]
            ]
            assert (
                low.success
                and high.success
                and low.fun <= w @ v + 1e-9
                and -high.fun >= w @ v - 1e-9
            )
            if k == "all modified":
                assert np.allclose([low.fun, -high.fun], [max(0, p.sum() - 2), p.min()])
            if k == "any modified":
                assert np.allclose([low.fun, -high.fun], [p.max(), min(1, p.sum())])
            out.append(
                dict(
                    marginals=" ".join(map(str, p)),
                    functional=k,
                    minimum=low.fun,
                    independent=w @ v,
                    maximum=-high.fun,
                )
            )
    save(out, "rna_joints")


if __name__ == "__main__":
    signal()
    occupancy()
