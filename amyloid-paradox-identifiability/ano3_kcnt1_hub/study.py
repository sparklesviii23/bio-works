"""Cross-assay stress tests. No global likelihood over unlike measurements."""

import numpy as np
import pandas as pd
from physiology import B, T, OUT, run, write

MODELS = ["M1", "M2", "M3", "M4"]
PARAMS = "activation gh gk gn ts na0 nafactor naref pulse".split()
TARGET = 0.5


def calibrate():
    g = np.random.default_rng(676)
    rows = []
    for i in range(1600):
        un = g.uniform
        p = dict(
            activation=un(-20, -12),
            gh=un(0.62, 1.3),
            gk=np.exp(un(np.log(0.65), np.log(9))),
            gn=un(18, 50),
            ts=np.exp(un(np.log(0.4), np.log(18))),
            na0=un(9, 20),
            nafactor=un(0.009, 0.058),
            naref=un(19, 50),
            pulse=25,
        )
        rows += [dict(p, a=1), dict(p, a=0)]
    r, _ = run(rows, dt=0.025, end=90)
    d = pd.concat(
        [
            pd.DataFrame(rows)[::2].reset_index(drop=True),
            r[::2].iloc[:, :5].reset_index(drop=True),
            r[1::2].iloc[:, :5].reset_index(drop=True).add_suffix("_ko"),
        ],
        axis=1,
    )
    d["fit"] = sum(
        ((d[k] - T.loc[k, "control"]) / T.loc[k, "control_se"]) ** 2 for k in ["width", "threshold"]
    )
    d["accepted"] = d.fit < 4
    write("calibration", d)
    ref = d.loc[d.fit.idxmin(), PARAMS].astype(float).to_dict()
    write("reference", [{**B, **ref}])
    return ref, d[d.accepted][PARAMS].to_dict("records")


def run_case(ref, model, a, block=0, **other):
    p = dict(
        ref,
        a=a,
        block=block,
        coupling=float(model in ("M2", "M3")),
        sk=0.16 * a if model == "M4" else 0,
    )
    return {**p, **other}


def ps(k, flip=4, t=60):
    b = 2 * k + np.log(2) / flip
    return -k / b * np.expm1(-b * t)


def need(kctrl, kloss, flip=4, target=TARGET):
    # Exact inverse for target fraction at steady state.
    f = np.log(2) / flip
    return 1 - target * kctrl * f / ((f + 2 * kctrl * (1 - target)) * kloss)


def factorial(ref):
    cases = []
    labels = []
    for drive in (4, 7, 12):
        for model in MODELS:
            for block in (0, 0.5, 1):
                for a in (1, 0):
                    cases.append(run_case(ref, model, a, block, tonic=drive))
                    labels.append(dict(drive=drive, model=model, block=block, a=a))
    rr, tr = run(cases, keep=8)
    raw = pd.concat([pd.DataFrame(labels), rr], axis=1)
    np.savez_compressed(OUT / "traces.npz", state=tr.astype("float32"))

    def param(model):
        pair = raw.query("model==@model and drive==7 and block==0")
        return need(*(0.16 * pair.occ)) if model != "M2" else 0

    d = {m: param(m) for m in MODELS}
    raw["direct"] = raw.model.map(d)
    raw["k"] = 0.16 * raw.occ * (1 - raw.direct * (1 - raw.a))
    raw["ps"] = ps(raw.k)
    write("factorial", raw)
    x = raw.query("drive==7")
    ref_cases = [cases[i] for i in x.index]
    err = []
    for dt in [0.05, 0.025, 0.0125, 0.00625]:
        tmp = run(ref_cases, dt=dt)[0]
        tmp["dt"] = dt
        err.append(pd.concat([x.iloc[:, :4].reset_index(drop=True), tmp], axis=1))
    write("convergence", pd.concat(err))
    sig = []
    for model in MODELS:
        q = x[x.model == model].set_index(["a", "block"])

        def get(a, b):
            return q.loc[(a, b), :]

        for b in [0, 0.5, 1]:
            w, l = get(1, b), get(0, b)
            sig.append(
                dict(
                    model=model,
                    block=b,
                    delta_current=l.clamp - w.clamp,
                    delta_rate=l.rate - w.rate,
                    ca_ratio=l.ca / w.ca,
                    ps_ratio=l.ps / w.ps,
                    replay_ps_ratio=ps(0.16 * w.occ * (1 - d[model])) / w.ps,
                    current_interaction=(l.clamp - w.clamp) - (get(0, 0).clamp - get(1, 0).clamp),
                    direct=d[model],
                )
            )
    write("signatures", sig)
    return d


def robustness(params):
    gen = np.random.default_rng(603)
    rows = []
    meta = []
    for i, p in enumerate(params):
        for j in range(3):
            sample = dict(
                p, tonic=gen.uniform(4, 12), hill=gen.uniform(1.6, 3.2), er=gen.uniform(0, 0.35)
            )
            for key, ep in [("i", "current"), ("ec", "ec50")]:
                for n, gr in enumerate(["control", "loss"]):
                    sample[key + str(n)] = max(
                        1.0, gen.normal(T.loc[ep, gr], T.loc[ep, gr + "_se"])
                    )
            row = dict(
                draw=i,
                rep=j,
                flip=2 ** gen.uniform(0, 4),
                target=gen.uniform(0.45, 0.65),
                kmax=gen.uniform(0.07, 0.32),
            )
            rows.extend([dict(sample, a=a) for a in (1, 0)])
            meta.append(row)
    q = run(rows)[0]
    x = pd.concat(
        [
            pd.DataFrame(meta),
            pd.DataFrame(rows[::2]),
            q.iloc[::2].reset_index(drop=True),
            q.iloc[1::2].reset_index(drop=True).add_suffix("_ko"),
        ],
        axis=1,
    )
    c = x.occ * x.kmax
    l = x.occ_ko * x.kmax
    x["M2_ratio"] = ps(l, x.flip) / ps(c, x.flip)
    x["M3_required"] = need(c, l, x.flip, x.target)
    x["M3_valid"] = x.M3_required.between(0, 1)
    x["alternative_Ca_multiplier"] = 1 - x.M3_required
    write("ensemble", x)
    summaries = []
    for col in ["M2_ratio", "M3_required", "rate", "rate_ko", "ahp", "ahp_ko", "ca", "ca_ko"]:
        s = x[col]
        summaries.append(
            dict(
                metric=col, p05=s.quantile(0.05), median=s.median(), p95=s.quantile(0.95), n=len(s)
            )
        )
    write("ensemble_summary", summaries)


def falsify(ref, d):
    cases = []
    labels = []
    for name, electrical, lipid, params in [
        ("WT", 1, 1, {}),
        ("sham", 1, 1, {}),
        ("loss", 0, 1 - d["M3"], {}),
        ("electrical_only", 0, 1, {}),
        ("lipid_only", 1, 1 - d["M3"], {}),
        ("opposed", 0, 1.5, {}),
        ("current_replay", 1, 1 - d["M3"], {}),
        ("no_synaptic_drive", 1, 1, {"amyloid": 0}),
        ("affinity_only", 0, 1, {"i1": ref_current(ref)}),
        ("density_only", 0, 1, {"ec1": B["ec0"]}),
        ("persistent_control", 1, 1, {"transient": 0}),
        ("persistent_loss", 0, 1, {"transient": 0}),
        ("no_drive_control", 1, 1, {"amyloid": 0, "tonic": 0}),
        ("no_drive_loss", 0, 1, {"amyloid": 0, "tonic": 0}),
        ("parallel_effector", 0, 1 - d["M3"], {}),
        (
            "activation_compensation",
            0,
            1,
            {"activation": ref["activation"] - 3.0, "gh": ref["gh"] * 1.17},
        ),
    ]:
        cases.append(run_case(ref, "M3", electrical, **params))
        labels.append(dict(case=name, electrical=electrical, lipid=lipid))
    x = pd.concat([pd.DataFrame(labels), run(cases)[0]], axis=1)
    x["ps"] = ps(0.16 * x.occ * x.lipid)
    write("challenges", x)
    rows = []
    for u in np.linspace(0, 1, 21):
        for b in (0, 1):
            rows.append(dict(ref, coupling=u, a=0, block=b))
    y = pd.concat([pd.DataFrame(rows)[["coupling", "block"]], run(rows)[0]], axis=1)
    k = 0.16 * y.loc[0, "occ"]
    y["indirect_ratio"] = ps(0.16 * y.occ) / ps(k)
    for target in [0.5, 0.56, 0.65]:
        y["required_" + str(target)] = need(k, 0.16 * y.occ, target=target)
    write("transfer", y)


def ref_current(ref):
    r = ref["naref"]
    return B["i0"] * (1 + (B["ec0"] / r) ** B["hill"]) / (1 + (B["ec1"] / r) ** B["hill"])


if __name__ == "__main__":
    ref, params = calibrate()
    co = factorial(ref)
    robustness(params)
    falsify(ref, co)
