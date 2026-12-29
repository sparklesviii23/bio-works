"""Exploratory follow-up. Require consistent success across cues and score a fourth, unseen cue."""

import json
from collections import defaultdict

import numpy as np

from circuit import Circuit, P, Probe, matrix, predict
from restoration_study import BANK, LIMIT, OUT, START, pair, summary


def counts(scores):
    return (scores.reshape(3, P) >= LIMIT).sum(axis=0)


def nested(seed, c):
    rng = np.random.default_rng(seed + 400000)
    order = rng.random(c.old.shape).argsort(axis=0).argsort(axis=0)
    return [Probe(c.old, order < n) for n in (32, 64, 96)]


def run():
    data = {}
    for loss in (50, 75, 100):
        records = defaultdict(list)
        for seed in range(START, START + BANK):
            c = Circuit(seed).lesion(loss / 100)
            idx, _ = c.fill(None)
            est = predict(c.survive, c.observed, c.load)
            base = c.signal * c.initial
            damaged = c.observed
            initial = counts(c.probe.test(matrix(base))) >= 2
            impaired = counts(c.probe.test(matrix(damaged))) < 2
            selected = initial & impaired
            weak, fourth, strong = nested(seed, c)
            hold = ~strong.cue
            for key, weights in {
                "baseline": base,
                "damage": damaged,
                "blind": c.repair(idx, "blind"),
                "infer": c.repair(idx, "infer", est),
                "template": c.repair(idx, "template"),
            }.items():
                w = matrix(weights)
                total = counts(c.probe.test(w))
                score4 = fourth.test(w)

                def detail(p, c=c, w=w, hold=hold):
                    return 0.5 + 0.5 * np.mean((c.old * p.retrieve(w))[hold])

                records[key].append(
                    {
                        "eligible": selected.sum(),
                        "rescued": ((total >= 2) & selected).sum(),
                        "lost": ((total < 2) & initial & ~impaired).sum(),
                        "passed": (total >= 2).sum(),
                        "all_three": (total == 3).sum(),
                        "fourth": score4.mean(),
                        "fourth_selected": score4[selected].sum(),
                        "weak": detail(weak),
                        "strong": detail(strong),
                    }
                )
        results = {}
        for key, rows in records.items():
            r = {}
            for col in ("eligible", "rescued", "lost", "passed", "all_three"):
                r[col] = int(sum(v[col] for v in rows))
            for col in ("fourth", "weak", "strong"):
                r[col] = summary([v[col] for v in rows])
            r["fourth_selected"] = float(
                sum(v["fourth_selected"] for v in rows) / r["eligible"]
            )
            r["cue_change"] = pair(
                [v["strong"] for v in rows], [v["weak"] for v in rows]
            )
            r["fourth_change"] = pair(
                [v["fourth"] for v in rows], [v["fourth"] for v in records["damage"]]
            )
            results[key] = r
        data[loss] = results
    (OUT / "items.json").write_text(json.dumps(data, indent=2, allow_nan=False) + "\n")


if __name__ == "__main__":
    run()
