"""Cross-scale experiments with shared risk profiles and explicitly unobserved bridges."""

from dataclasses import replace
import numpy as np
import pandas as pd
from scipy.stats import norm, spearmanr
from common import ROOT, DATA, OUT, BOUND, write, data, V
from mechanism import Case, compare, binding, circuit, spine, solve, ENV, cost, SCALE, recover


def conditions():
    glia = (
        pd.read_csv(ROOT / "tissue/results/resilience.csv")
        .query("pool=='Astrocyte'")
        .set_index("feature")
        .ratio
    )
    return {
        "reference": {},
        "preserved_EAAT2": {"eaat": 1},
        "astro_C3_down": {"c3": glia["C3"]},
        "astro_both": {"c3": glia["C3"], "eaat": 1},
        "RNA_as_function": {"c3": glia["C3"], "eaat": 0.68 * glia["SLC1A2"]},
        "M146L": {"psen": "M146L"},
        "A246E": {"psen": "A246E"},
        "N141I": {"psen": "N141I"},
        "no_ER": {"ip": 0},
        "no_ano_lipid": {"ano": 0},
        "no_ano_ER": {"ano": 0, "route": "calcium"},
        "ano_inert": {"ano": 0, "route": "null"},
        "no_input": {"stress": 0},
        "block": {"gate": 0},
        "R47H": {"r47": 1},
        "R47H_sham": {"r47": 1, "ps_factor": 1},
        "competition": {"overlap": 1},
        "R47H_compete": {"r47": 1, "overlap": 1},
        "E4_compete": {"apo": "E4", "overlap": 1},
        "Ch_SPR": {"apo": "Ch", "assay": "SPR"},
        "Ch_BLI": {"apo": "Ch", "assay": "BLI"},
        "Ch_assist": {"apo": "Ch"},
        "Ch_compete": {"apo": "Ch", "coupling": "compete"},
        "Ch_sham": {"apo": "Ch", "coupling": "null"},
        "brake": {"brake": 0.2},
        "clear": {"clearance": 0.4},
        "combination": {"clearance": 0.4, "brake": 0.2},
        "strong_brake": {"brake": 0.55},
        "strong_combo": {"brake": 0.55, "clearance": 0.4},
    }


def run_cases():
    rows = []
    lines = []
    fast = []
    slow = []
    for arm, values in conditions().items():
        p = Case(**values)
        z = compare(p, Case())
        rows.append(dict(arm=arm, **{k: v for k, v in z.items() if not isinstance(v, list)}))
        _, u, v = circuit(p, True)
        fast.extend(dict(arm=arm, **r) for r in u)
        lines.extend(dict(arm=arm, **r) for r in v)
        for i, (t, y) in enumerate(zip(z["t"], z["cdr"])):
            slow.append(dict(arm=arm, month=3 * i + 3, seed=t, cdr=y, gap=ENV["placebo"][i] - y))
    write("cases", rows)
    write("pulses", fast)
    write("circuit", lines)
    write("clinical", slow)
    # Force the indirect hypothesis to reproduce the direct PS mean. Calcium still distinguishes them.
    from scipy.optimize import brentq

    a = Case(ano=0)
    target = spine(a)[0]["ps"]
    q = brentq(lambda x: spine(Case(ano=x, route="calcium"))[0]["ps"] - target, 0, 1)
    write(
        "switch_twins",
        [dict(route=p.route, ano=p.ano, **spine(p)[0]) for p in (a, Case(ano=q, route="calcium"))],
    )
    write("truncation", [dict(step=s, **spine(Case(), step=s)[0]) for s in (1, 2, 4)])


def sites():
    rows = []
    for apo in ["E3", "E4"]:
        for mutant in (0, 1):
            for penalty in [1, 2, 4] if mutant else [1]:
                for overlap in (0, 0.5, 1):
                    for e in (0, 30, 300, 3000):
                        for a in (0, 2, 24, 240):
                            p = Case(
                                apo=apo,
                                ambient=e,
                                oligomer=a,
                                r47=mutant,
                                ps_factor=penalty,
                                overlap=overlap,
                            )
                            rows.append(
                                dict(
                                    apo=apo,
                                    r47=mutant,
                                    penalty=penalty,
                                    overlap=overlap,
                                    apo_nM=e,
                                    ab_nM=a,
                                    **binding(p, 0.1),
                                )
                            )
    write("competition", rows)
    checks = []
    for label, first, second, observed in [
        ("E4", V["kd4"], V["kda"], V["preE"]),
        ("oAB", V["kda"], V["kd4"], V["preA"]),
    ]:
        b = 10000 / first
        c = 500 / second
        eff = observed / (1 - observed) * (1 + c) / b
        checks.append(
            dict(
                first=label,
                observed_drop=observed,
                simultaneous=b / (1 + b + c),
                independent=0,
                effective_retention=eff,
            )
        )
    write("sequence_check", checks)
    rows = []
    for tau in [1, 10, 100]:
        for e in [0, 12, 120]:
            for a in [1, ENV["helix"], 2.73]:
                h = tau / V["hspg"]
                rows.append(
                    dict(
                        tau_nM=tau,
                        apo_nM=e,
                        kd_factor=a,
                        heparin=h / (1 + h + e / (V["apoh"] * a)),
                        lrp=tau / (V["lrp"] + tau),
                        phospho_lrp=tau / (V["lrpp"] + tau),
                    )
                )
    write("entry_bounds", rows)


def network():
    # Intracellular templates T and extracellular seed X. W is column stochastic.
    w = np.loadtxt(DATA / "strucMatrix_ctx.csv", delimiter=",")
    np.fill_diagonal(w, 0)
    w = w / w.sum(0)
    labels = (DATA / "strucLabels_ctx.csv").read_text().strip().split(",")
    g = np.random.default_rng(576)
    perm = g.permutation(68)
    graphs = {
        "structural": w,
        "relabeled": w[np.ix_(perm, perm)],
        "local": np.eye(68),
        "uniform": np.ones_like(w) / 68,
    }
    rows = []
    traj = []
    for strength in [0, 0.5, 1.0, 1.5]:
        p = Case(release=strength)
        z = solve(p)
        u = z["entry"]
        a = z["clear"]
        r = z["release_flux"]
        b = p.template
        for kind, W in graphs.items():
            I = np.eye(68)
            F = (b * I + r * u * W / (a + u)) / 0.55
            J = np.block([[(b - 0.55) * I, u * I], [r * W, -(a + u) * I]])
            rho = max(abs(np.linalg.eigvals(F)))
            rate = max(np.linalg.eigvals(J).real)
            rows.append(
                dict(
                    graph=kind,
                    release=strength,
                    analytic=z["r0"],
                    spectral=rho,
                    linear=z["growth"],
                    rate=rate,
                )
            )
    write("eigen", rows)
    # Withdraw the amyloid source and compare persistent vs driven trajectories.
    for desired in [0.75, 1, 1.25]:
        u = z["entry"]
        r = (0.55 * desired - b) * (a + u) / u
        for kind, W in graphs.items():
            for source in (0, 0.0001):
                t = np.zeros(68)
                t[labels.index("L_entorhinal")] = 0.01
                f = np.zeros(68)
                for i in range(3601):
                    if i % 120 == 0:
                        traj.append(
                            dict(
                                graph=kind,
                                year=i / 120,
                                source=source,
                                r0=desired,
                                total=t.sum(),
                                entorhinal=t[4],
                                spread=t.sum() - t[4],
                            )
                        )
                    dt = ((b * t + u * f + source) * (1 - t) - 0.55 * t) / 120
                    f += (r * (W @ t) - (a + u) * f) / 120
                    t += dt
    write("withdrawal", traj)
    threshold = []
    for rel in np.arange(0, 0.801, 0.02):
        for act in (0, 0.4, 1):
            for gene, route in [("E3", "assist"), ("Ch", "assist"), ("Ch", "compete")]:
                from mechanism import growth

                k = growth(Case(release=rel, apo=gene, coupling=route), dict(mean_excess=act))
                threshold.append(dict(release=rel, activity=act, apo=gene, route=route, **k))
    write("threshold", threshold)


def trials():
    table = data("trials")
    rows = []
    for name, l, r in [("HOPE4MCI", "noncarrier", "carrier"), ("LEV-AD", "spikes", "no_spikes")]:
        u, v = [table[table["sample"] == k].iloc[0] for k in (l, r)]
        diff = u.estimate - v.estimate
        se = np.hypot(u.hi - u.lo, v.hi - v.lo) / 3.92
        rows.append(
            dict(
                study=name,
                endpoint=u.measure,
                contrast=diff,
                lo=diff - 1.96 * se,
                hi=diff + 1.96 * se,
                normal_p=2 * norm.sf(abs(diff / se)),
            )
        )
    write("subgroup", rows, BOUND)
    clear = data("clarity")
    d = pd.read_csv(OUT / "clinical.csv").query("arm=='clear'").reset_index(drop=True)
    write(
        "time_test",
        [
            dict(
                week=r.week,
                observed=r.gap,
                coupled=d.gap[i],
                proportional=0.451 / 1.663 * r.placebo,
                delayed=0.451 / 1.663 * r.placebo * (r.week / (208 + r.week)) / (79 / (208 + 79)),
                lo=r.lo,
                hi=r.hi,
                calibrated=r.week == 79,
            )
            for i, r in clear.iterrows()
        ],
    )
    rows = []
    for strength in (0, 0.10, 0.20, 0.55, 0.85):
        z = compare(Case(brake=strength))
        for _, r in table.query("study=='HOPE4MCI'").iterrows():
            pred = -1.22 * z["slow"]
            rows.append(
                dict(
                    brake=strength,
                    group=r["sample"],
                    forecast=pred,
                    actual=r.estimate,
                    inside=r.lo <= pred <= r.hi,
                    lower=r.lo,
                    upper=r.hi,
                )
            )
    write("hope_transfer", rows)
    # Binary physiological phenotype mixing and counterexamples.
    rows = []
    for active in (0, 0.2, 0.4, 0.7, 1):
        for high, low in [(0.15, 0.15), (0.55, 0), (0.55, -0.15)]:
            # Positive=improvement on CDR-SB axis, all class effects hypothetical.
            effect = active * high + (1 - active) * low
            for sensitivity, specificity in [(0.5, 0.5), (0.75, 0.8), (0.95, 0.95)]:
                treated = active * sensitivity + (1 - active) * (1 - specificity)
                ppv = active * sensitivity / treated
                sel = ppv * high + (1 - ppv) * low
                for overlap in (0, 0.5, 1):
                    inc = (1 - 0.451 / 1.663) * (1 - overlap) * sel / 1.22
                    rows.append(
                        dict(
                            active=active,
                            high=high,
                            low=low,
                            sensitivity=sensitivity,
                            specificity=specificity,
                            selected=treated,
                            ppv=ppv,
                            marginal=effect,
                            selected_effect=sel,
                            overlap=overlap,
                            selected_combo=0.451 / 1.663 + inc,
                            population_combo=0.451 / 1.663 + inc * treated,
                        )
                    )
    write("stratification", rows)
    # Reconstruct the two Generation trial week 26 contrasts with N weighting.
    reg = data("registry_volumes")
    rows = []
    for (study, visit), t in reg.groupby(["study", "visit"]):
        w = t[t.arm != "placebo"]
        p = t[t.arm == "placebo"]
        if len(p) == 1 and len(w) > 0:
            rows.append(
                dict(
                    study=study,
                    visit=visit,
                    unit=p.unit.iat[0],
                    contrast=p.estimate.iat[0] - np.average(w.estimate, weights=w.n),
                )
            )
    write("registry", rows, BOUND)


def sweep(n=512):
    g = np.random.default_rng(77201)
    rows = []
    for i in range(n):
        U = g.uniform
        p = Case(
            po=U(0.15, 0.32),
            activity=U(0.2, 1.45),
            release=U(0.1, 0.65),
            template=U(0.05, 0.4),
            uptake=U(0.5, 1.5),
            eaat=U(0.5, 1.1),
            c3=U(0.45, 1.6),
            overlap=U(0, 1),
            ip=U(0.4, 1.3),
            r47=int(g.integers(2)),
            ps_factor=U(1, 4),
            archive=U(0, 1),
            tax=U(0, 0.28),
            efficacy=U(0, 1),
            recovery=U(2, 15),
            khalf=U(0.55, 3),
        )
        brake = U(0.05, 0.55)
        a = solve(p)
        b = cost(p, a, 5)
        row = dict(
            seed=i,
            brake=brake,
            **{
                k: getattr(p, k)
                for k in [
                    "po",
                    "activity",
                    "release",
                    "template",
                    "uptake",
                    "eaat",
                    "c3",
                    "overlap",
                    "ip",
                    "r47",
                    "ps_factor",
                    "archive",
                    "tax",
                    "efficacy",
                    "recovery",
                    "khalf",
                ]
            },
            r0=a["r0"],
            ps=a["ps"],
        )
        for arm, dx in [
            ("block", dict(gate=0)),
            ("astro", dict(eaat=max(1, p.eaat), c3=p.c3 * 0.70)),
            ("clear", dict(clearance=0.4)),
            ("braking", dict(brake=brake)),
            ("combo", dict(brake=brake, clearance=0.4)),
        ]:
            q = replace(p, **dx)
            z = solve(q)
            row[arm] = SCALE * (1 + z["recover"]) / (1 + recover(Case())) * (1 - cost(q, z, 5) / b)
            row[arm + "_joint"] = int(z["useful"] > a["useful"] and z["excess"] <= a["excess"])
            row[arm + "_r0"] = z["r0"]
        row["interaction"] = (
            row["combo"] - row["clear"] - row["braking"] + row["clear"] * row["braking"]
        )
        rows.append(row)
    out = write("sweep", rows)
    write(
        "sensitivity",
        [
            dict(parameter=k, measure=m, r=spearmanr(out[k], out[m]).statistic)
            for k in out.columns[1:18]
            for m in ["r0", "ps", "combo", "interaction"]
        ],
    )


if __name__ == "__main__":
    run_cases()
    sites()
    network()
    trials()
    sweep()
