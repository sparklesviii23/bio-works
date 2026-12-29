"""Paired experiments. Compare the same hidden details before loss, after loss and after repair."""

import csv
import json
from collections import defaultdict
from pathlib import Path

import numpy as np

from circuit import A, Circuit, E, matrix, predict

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "results"
BANK = 192
STRESS = 96
START = 41000
LOSSES = [25, 50, 60, 75, 90, 100]
PARTNERS = {"same": 1.0, "random": None, "different": 0.0}
RULES = ["silent", "blind", "infer", "shuffle", "permuted", "template"]
LEVELS = [0, 25, 50, 75, 100]
LIMIT = 0.9


def summary(v):
    x = np.asarray(v, dtype=float)
    return {
        "mean": x.mean(),
        "se": x.std(ddof=1) / np.sqrt(len(x)),
        "p05": np.percentile(x, 5),
        "p95": np.percentile(x, 95),
    }


def pair(x, y):
    # Independent simulation units are networks. Pair all histories within each seed.
    diff = np.asarray(x) - np.asarray(y)
    s = summary(diff)
    s["mc95"] = [s["mean"] - 1.96 * s["se"], s["mean"] + 1.96 * s["se"]]
    return s


def cosine(x, y):
    den = np.linalg.norm(x) * np.linalg.norm(y)
    return float((x @ y) / den) if den else None


def measure(c, mask, w, pre, injured, after=True):
    old = c.probe.test(matrix(w))
    passed = old >= LIMIT
    good = pre >= LIMIT
    lost = good & (injured < LIMIT)
    idx = mask & ~c.survive
    row = {
        "density": mask.sum() / E,
        "overlap": (mask & c.initial).sum() / E,
        "active": np.count_nonzero(w) / E,
        "realigned": cosine(w[idx], c.signal[idx]),
        "accuracy": old.mean(),
        "success": passed.mean(),
        "exact": (old == 1.0).mean(),
        "eligible": lost.sum(),
        "saved": (lost & passed).sum(),
        "harmed": (good & (injured >= LIMIT) & ~passed).sum(),
    }
    if after:
        # A separate branch receives new associations only after the old-memory probe.
        added = matrix(w + c.novel * mask)
        row["new"] = c.fresh.test(added).mean()
        row["after"] = c.probe.test(added).mean()
    return row


def aggregate(rows):
    result = {}
    for k in rows[0]:
        vals = [r[k] for r in rows if r[k] is not None]
        if k in ["saved", "eligible", "harmed"]:
            result[k] = int(sum(vals))
        elif k in ["accuracy", "success", "exact", "after", "new"]:
            result[k] = summary(vals)
        else:
            result[k] = np.mean(vals) if vals else None
    d = result["eligible"]
    result["rescue"] = result["saved"] / d if d else None
    return result


def core():
    table = defaultdict(list)
    ladder = defaultdict(list)
    # Weight quality and anatomical partner choice independently manipulated.
    grid = defaultdict(list)
    example = {}
    for seed in range(START, START + BANK):
        c = Circuit(seed)
        base = c.signal * c.initial
        pre = c.probe.test(matrix(base))
        if seed == START:

            def packed(x):
                return [
                    "".join("+" if b > 0 else "-" if b < 0 else "." for b in a)
                    for a in x.T
                ]

            example["truth"] = packed(c.probe.truth)
            example["cue"] = packed(c.probe.truth * c.probe.cue)
            example["baseline"] = packed(c.probe.retrieve(matrix(base)))
        for loss in LOSSES:
            c.lesion(loss / 100)
            inj = c.probe.test(matrix(c.observed))
            est = predict(c.survive, c.observed, c.load)
            local = {"baseline": (c.initial, base), "damage": (c.survive, c.observed)}
            for place, p in PARTNERS.items():
                idx, mask = c.fill(p)
                for rule in RULES:
                    w = c.repair(idx, rule, est)
                    local[place + "_" + rule] = (mask, w)
                for growth in LEVELS[1:-1]:
                    idx, mask = c.fill(p, growth / 100)
                    for rule in ["blind", "infer", "template"]:
                        w = c.repair(idx, rule, est)
                        ladder[loss, place, rule, growth].append(
                            c.probe.test(matrix(w)).mean()
                        )
            for key, (mask, w) in local.items():
                table[loss, key].append(measure(c, mask, w, pre, inj))
                if seed == START and loss == 50:
                    example[key] = packed(c.probe.retrieve(matrix(w)))
            if loss in (50, 75):
                for part in LEVELS:
                    idx, _ = c.fill(part / 100)
                    for q in LEVELS:
                        w = c.repair(idx, "template", fidelity=q / 100)
                        grid[loss, part, q].append(c.probe.test(matrix(w)).mean())
        if (seed - START + 1) % 32 == 0:
            print("Simulated", seed - START + 1, "networks", flush=True)
    data = {}
    with (OUT / "networks.csv").open("w", newline="") as f:
        writer = csv.DictWriter(
            f,
            fieldnames=[
                "seed",
                "loss_pct",
                "condition",
                *next(iter(table.values()))[0].keys(),
            ],
        )
        writer.writeheader()
        for (loss, key), rows in table.items():
            for seed, r in enumerate(rows, START):
                writer.writerow(dict(seed=seed, loss_pct=loss, condition=key, **r))
    for loss in LOSSES:
        cases = {k: aggregate(v) for (a, k), v in table.items() if a == loss}
        contrasts = {}

        def compare(a, b, loss=loss):
            return {
                k: pair([r[k] for r in table[loss, a]], [r[k] for r in table[loss, b]])
                for k in ("accuracy", "success", "exact", "after", "new")
            }

        for k in cases:
            contrasts[k + "-damage"] = compare(k, "damage")
        for a, b in [
            ("same_infer", "different_infer"),
            ("same_infer", "same_shuffle"),
            ("same_infer", "same_blind"),
            ("same_template", "different_template"),
            ("same_blind", "different_blind"),
            ("same_template", "same_permuted"),
            ("random_infer", "random_shuffle"),
        ]:
            contrasts[a + "-" + b] = compare(a, b)
        levels = {}
        for place in PARTNERS:
            for rule in ("infer", "template", "blind"):
                name = place + "_" + rule
                levels[name] = [
                    cases["damage"]["accuracy"]["mean"],
                    *[np.mean(ladder[loss, place, rule, g]) for g in LEVELS[1:-1]],
                    cases[name]["accuracy"]["mean"],
                ]
        data[loss] = {"cases": cases, "contrasts": contrasts, "levels": levels}
        if loss in (50, 75):
            data[loss]["grid"] = [
                [np.mean(grid[loss, p, q]) for q in LEVELS] for p in LEVELS
            ]
    return data, example


def topology(c, kind):
    # Same unit strengths and a common inhibitory background in every case.
    # No signed memory weights survive. Compare two different wiring rules.
    if kind == "associated":
        order = np.argsort(-c.signal + c.loss_key)
    else:
        order = c.order
    target = np.zeros(len(A), bool)
    target[order[:E]] = True
    random = np.argsort(c.key)
    out = {}
    for k in ("same", "independent"):
        edges = target.copy()
        if k == "independent":
            edges[:] = False
            edges[random[:E]] = True
        a = c.probe.test(matrix(edges.astype(float) - E / len(A)))
        out[k] = a.mean()
        out[k + "_overlap"] = (target & edges).sum() / E
    return out


def sensitivity():
    cases = {
        "standard": {},
        "clustered": {"mode": "area"},
        "strongest": {"mode": "strong"},
        "sparse_cue": {"cue": 0.25},
        "rich_cue": {"cue": 0.75},
        "low_load": {"load": 7},
        "high_load": {"load": 15},
        "small_rank": {"rank": 6},
        "large_rank": {"rank": 18},
        "few_steps": {"steps": 1},
        "many_steps": {"steps": 48},
    }
    out = {}
    for name, args in cases.items():
        byloss = {}
        for loss in [50, 75]:
            rows = defaultdict(list)
            for s in range(STRESS):
                c = Circuit(
                    51000 + s, **{k: v for k, v in args.items() if k in {"cue", "load"}}
                )
                c.lesion(loss / 100, args.get("mode", "uniform"))
                est = predict(
                    c.survive,
                    c.observed,
                    c.load,
                    **{k: v for k, v in args.items() if k in {"steps", "rank"}},
                )
                vals = {"baseline": c.signal * c.initial, "damage": c.observed}
                for which in ("same", "different", "random"):
                    idx, _ = c.fill(PARTNERS[which])
                    for r in ("blind", "infer", "template"):
                        vals[which + "_" + r] = c.repair(idx, r, est)
                for key, w in vals.items():
                    rows[key].append(c.probe.test(matrix(w)).mean())
                deg = np.count_nonzero(matrix(c.observed), axis=0)
                rows["isolated"].append((deg == 0).mean())
            byloss[loss] = {k: summary(v) for k, v in rows.items()}
            for a, b in [
                ("same_infer", "damage"),
                ("same_infer", "different_infer"),
                ("same_blind", "damage"),
                ("random_infer", "damage"),
            ]:
                byloss[loss][a + "-" + b] = pair(rows[a], rows[b])
        out[name] = byloss
    return out


def alternative():
    out = {}
    for key in ["random", "associated"]:
        r = [topology(Circuit(61000 + s), key) for s in range(BANK)]
        out[key] = {k: summary([x[k] for x in r]) for k in r[0]}
        out[key]["delta"] = pair([x["same"] for x in r], [x["independent"] for x in r])
    return out


def main():
    OUT.mkdir(exist_ok=True)
    data, example = core()
    save = {
        "losses": LOSSES,
        "n": BANK,
        "start": START,
        "core": data,
        "example": example,
        "stress_n": STRESS,
        "stress": sensitivity(),
        "topology": alternative(),
    }
    (OUT / "experiment.json").write_text(
        json.dumps(save, indent=2, allow_nan=False, default=lambda v: v.item()) + "\n"
    )


if __name__ == "__main__":
    main()
