"""[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] Recompute marker-defined summaries from actual human VINE-seq nuclei."""

import csv
from collections import defaultdict

import numpy as np
from scipy.stats import binomtest

from depth import standardized
from markers import DATA, FIGURES, GENES, INFER, OBS, PANELS, RESULTS, TARGETS

GROUPS = [
    "arterial_EC",
    "arteriole_like_EC",
    "capillary_EC",
    "venous_EC",
    "PVM_like",
    "microglia_like",
    "astrocyte_like",
]
RULES = ["reference", "anchors", "broad", "strict"]
MIN_N = 5


def read(p):
    with p.open() as f:
        return list(csv.DictReader(f))


def save(name, rows):
    with (RESULTS / f"{name}.csv").open("w", newline="") as h:
        writer = csv.DictWriter(h, fieldnames=rows[0].keys())
        writer.writeheader()
        writer.writerows(rows)


def load():
    with np.load(DATA / "panel.npz", allow_pickle=False) as raw:
        assert raw["genes"].tolist() == GENES
        assert raw["label"].item() == OBS
        return raw["counts"], raw["sample"], raw["library"], read(DATA / "libraries.csv")


def indices(genes):
    return [GENES.index(g) for g in genes]


def groups(x, library, rule):
    """Classify without the target transcripts. RNA and feature totals are used for quality checks."""
    assert rule in RULES
    t, f, m = library.T
    qc = (t >= 200) & (f >= 200) & (f <= 5000) & (m <= 0.05 * t)

    def score(p, limit=None):
        names = PANELS[p][:limit]
        assert not set(names).intersection(TARGETS)
        return np.count_nonzero(x[:, indices(names)], axis=1)

    endo = score("EC")
    my = score("myeloid")
    astro = score("astrocyte")
    allowed = qc & (score("other") < 2) & (score("mural") < 2)
    if rule == "strict":
        allowed &= (f >= 350) & (m <= 0.02 * t)
    broad = rule == "broad"
    ec = allowed & (astro < 2) & (my < 2) & (endo >= (2 if broad else 3))
    immune = allowed & (astro < 2) & (endo < 2) & (my >= (3 if rule == "strict" else 2))
    ag = allowed & (astro >= 3) & (endo < 2) & (my < 2)
    zones = ["arterial", "capillary", "venous"]
    cut = 2 if rule == "anchors" else None
    z = {k: score(k, cut) for k in zones}
    out = {}
    for k in zones:
        eligible = z[k] > np.maximum(*[z[i] for i in zones if i != k])
        out[k + "_EC"] = ec & eligible & (z[k] >= (1 if broad or cut else 2))
    out["arteriole_like_EC"] = out["arterial_EC"] & (score("arteriole", 3) > 0)
    pv = score("PVM", None if broad else 2 if rule == "anchors" else 4)
    mg = score("microglia", 5)
    out["PVM_like"] = immune & (pv > 0) & (mg == 0)
    out["microglia_like"] = immune & (mg > 0) & (score("PVM") == 0)
    out["astrocyte_like"] = ag
    return qc, {k: out[k] for k in GROUPS}


def measures(x):
    labels = TARGETS + ["any_FCGR", "any_C1Q", "FCGR_and_C1Q", "CD163_or_MRC1"]
    a = x[:, indices(TARGETS)].astype(np.int32)
    fc = a[:, :3].sum(1)
    cq = a[:, 3:6].sum(1)
    # Both families present is an indicator only, not a UMI count.
    coincident = (fc > 0) & (cq > 0)
    markers = a[:, 7:9].sum(1)
    return labels, np.column_stack([a, fc, cq, coincident, markers])


def summarize(x, sample, lib, metadata):
    labels, measure = measures(x)
    qc_rows = []
    aggregates = []
    summary = []
    contrasts = []
    status = []
    rng = np.random.default_rng(2022)
    for rule in RULES:
        qc, masks = groups(x, lib, rule)
        if rule == "reference":
            save("depth", standardized(sample, lib, metadata, masks, labels, measure, MIN_N))
        donors = defaultdict(dict)
        for i, rec in enumerate(metadata):
            selection = sample == i
            n_by = {g: int((selection & masks[g]).sum()) for g in GROUPS}
            qc_rows.append(
                dict(
                    label=OBS,
                    rule=rule,
                    sample=rec["sample"],
                    region=rec["region"],
                    status=rec["status"],
                    n_original=int(selection.sum()),
                    n_quality=int((qc & selection).sum()),
                    **n_by,
                )
            )
            for g, n in n_by.items():
                if n < MIN_N:
                    continue
                pick = selection & masks[g]
                counts = measure[pick].sum(0)
                library = lib[pick, 0].sum()
                positive = np.count_nonzero(measure[pick], axis=0)
                for j, k in enumerate(labels):
                    cpm = None if k == "FCGR_and_C1Q" else 1e6 * counts[j] / library
                    row = dict(
                        label=OBS,
                        region=rec["region"],
                        sample=rec["sample"],
                        status=rec["status"],
                        group=g,
                        gene=k,
                        n_nuclei=n,
                        library_umi=library,
                        target_umi=None if cpm is None else counts[j],
                        positive_nuclei=positive[j],
                        cpm=cpm,
                        pct_detected=100.0 * positive[j] / n,
                    )
                    donors[rec["region"], g, k][i] = row
                    if rule == "reference":
                        aggregates.append(row)
        for (region, g, k), by_donor in donors.items():
            rows = list(by_donor.values())
            joint = k == "FCGR_and_C1Q"
            nr = sum(r["n_nuclei"] for r in rows)
            summary.append(
                dict(
                    label=OBS,
                    region=region,
                    group=g,
                    gene=k,
                    n_donors=len(rows),
                    n_nuclei=nr,
                    mean_cpm=None if joint else np.mean([r["cpm"] for r in rows]),
                    mean_pct_detected=np.mean([r["pct_detected"] for r in rows]),
                    pooled_pct_detected=100 * sum(r["positive_nuclei"] for r in rows) / nr,
                    pooled_umi=None if joint else sum(r["target_umi"] for r in rows),
                    rule=rule,
                )
            )
            if rule != "reference":
                continue
            for cohort in ["NCI", "AD"]:
                segment = [r for r in rows if r["status"] == cohort]
                if not segment:
                    continue
                status.append(
                    dict(
                        label=OBS,
                        region=region,
                        group=g,
                        gene=k,
                        status=cohort,
                        n_donors=len(segment),
                        n_nuclei=sum(r["n_nuclei"] for r in segment),
                        mean_cpm=None if joint else np.mean([r["cpm"] for r in segment]),
                        mean_pct_detected=np.mean([r["pct_detected"] for r in segment]),
                    )
                )
        for region in ["HPC", "SFC"]:
            pairs = [
                ("capillary_EC", g, "TFRC")
                for g in ["arterial_EC", "arteriole_like_EC", "venous_EC"]
            ]
            pairs += [
                ("PVM_like", group, gene)
                for group in ["arterial_EC", "arteriole_like_EC", "capillary_EC", "microglia_like"]
                for gene in ["any_FCGR", "any_C1Q", "FCGR_and_C1Q", "CD163_or_MRC1", "SPP1"]
            ]
            for g, h, k in pairs:
                a, b = donors[region, g, k], donors[region, h, k]
                matched = sorted(set(a) & set(b))
                n = len(matched)
                if n < 2:
                    continue
                for field in ["pct_detected", "cpm"]:
                    if field == "cpm" and k == "FCGR_and_C1Q":
                        continue
                    p, q = [np.array([sel[i][field] for i in matched]) for sel in (a, b)]
                    d = p - q
                    lo, hi = np.percentile(d[rng.integers(0, n, (10000, n))].mean(1), [2.5, 97.5])
                    wins = (d > 0).sum()
                    informative = np.count_nonzero(d)
                    contrasts.append(
                        dict(
                            label=INFER,
                            rule=rule,
                            region=region,
                            gene=k,
                            metric=field,
                            numerator=g,
                            comparator=h,
                            n_pairs=n,
                            mean_a=p.mean(),
                            mean_b=q.mean(),
                            diff=d.mean(),
                            bootstrap_lo=lo,
                            bootstrap_hi=hi,
                            n_greater=wins,
                            n_ties=n - informative,
                            exact_sign_p=binomtest(wins, informative, 0.5).pvalue
                            if informative
                            else 1.0,
                        )
                    )
    save("quality", qc_rows)
    save("by_donor", aggregates)
    save("expression", [s for s in summary if s["rule"] == "reference" and s["gene"] in TARGETS])
    save("sensitivity", summary)
    save("by_diagnosis", status)
    save("paired", contrasts)
    return aggregates, summary


def run():
    from plot_atlas import draw

    RESULTS.mkdir(exist_ok=True)
    FIGURES.mkdir(exist_ok=True)
    a, s = summarize(*load())
    draw(a, s)


if __name__ == "__main__":
    run()
