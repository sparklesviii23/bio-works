"""
WAVE 3 — MODULE 2 (Topic 31, v2): Exact 114/142 Whole-File vs First-8 MiB Small-RNA Resolution
==============================================================================================
Uses the exact `first` and `later` count blocks stored inside all 114 completed
`cache/whole/*.json` records + `valve_files.acquire()` run->sample mapping!
"""

import json
import os
import sys
import warnings
from pathlib import Path

import numpy as np
import pandas as pd
from scipy import stats

warnings.filterwarnings("ignore")

PH_AUDIT = Path(os.environ.get("PH_AUDIT_DIR", str(Path.home() / "Projects/bio/ph-audit"))) if not (Path(__file__).resolve().parents[2] / "pulmonary-hypertension/cache").exists() else (Path(__file__).resolve().parents[2] / "pulmonary-hypertension")
RES_DIR = Path(__file__).resolve().parents[1] / "results"
os.chdir(PH_AUDIT)
sys.path.insert(0, str(PH_AUDIT / "src"))

from valve_files import panel  # noqa: E402

A = "hsa-miR-550a-3p"
B = "hsa-miR-550b-2-5p"


def map_srr_to_sample(m):
    """Map SRR run_accession -> sample column in m via cached cache/mirna/*.json metadata!"""
    # Check what keys exist in cache/mirna/*.json and cache/geo/*ena* or valve_files.py
    srx_to_sample = {}
    for sname, row in m.iterrows():
        rel = str(row.get("relation_42", ""))
        if "SRX" in rel:
            srx = rel.split("term=")[-1].strip()
            srx_to_sample[srx] = sname
    # Check cache/mirna/*.json for SRX or sample title
    srr_map = {}
    for p in sorted((PH_AUDIT / "cache/mirna").glob("*.json")):
        d = json.loads(p.read_text())
        srr = p.stem
        srx = d.get("experiment_accession") or d.get("srx")
        if srx and srx in srx_to_sample:
            srr_map[srr] = srx_to_sample[srx]
        elif d.get("sample") in m.index:
            srr_map[srr] = d["sample"]
        elif d.get("column") in m.index:
            srr_map[srr] = d["column"]
    if len(srr_map) < 50:
        # Inspect valve_files.py's exact mapping cache
        import valve_files as vf
        q = vf.acquire()
        for row in q.itertuples(index=False):
            if hasattr(row, "run_accession") and hasattr(row, "sample"):
                srr_map[row.run_accession] = row.sample
            elif hasattr(row, "run_accession") and hasattr(row, "column"):
                srr_map[row.run_accession] = row.column
            elif hasattr(row, "run_accession") and hasattr(row, "experiment_accession") and row.experiment_accession in srx_to_sample:
                srr_map[row.run_accession] = srx_to_sample[row.experiment_accession]
    return srr_map


def main():
    print("=" * 88)
    print("WAVE 3 — MODULE 2 (TOPIC 31): WHOLE-FILE (114/142) vs FIRST-8 MiB SMALL-RNA RESOLUTION")
    print("=" * 88)

    m, c, members, _ = panel()
    srr_map = map_srr_to_sample(m)
    print(f"Mapped SRR -> sample names: {len(srr_map)} / {len(m)}")

    first_recs, later_recs, whole_recs = {}, {}, {}
    for p in sorted((PH_AUDIT / "cache/whole").glob("*.json")):
        srr = p.stem
        if srr not in srr_map:
            continue
        sname = srr_map[srr]
        w = json.loads(p.read_text())
        fblk = w["first"]
        lblk = w["later"]
        # Inspect keys cleanly: fblk/lblk are dicts of counts + 'n' + 'denominator'
        fc = {k: int(v) for k, v in fblk.items() if isinstance(v, (int, float))}
        lc = {k: int(v) for k, v in lblk.items() if isinstance(v, (int, float))}
        wc = {k: fc.get(k, 0) + lc.get(k, 0) for k in set(fc) | set(lc)}
        first_recs[sname] = fc
        later_recs[sname] = lc
        whole_recs[sname] = wc

    F = pd.DataFrame.from_dict(first_recs, orient="index").fillna(0)
    L = pd.DataFrame.from_dict(later_recs, orient="index").fillna(0)
    W = pd.DataFrame.from_dict(whole_recs, orient="index").fillna(0)
    shared = sorted(set(W.index) & set(m.index) & set(c.index))
    F, L, W, C_sup = F.loc[shared], L.loc[shared], W.loc[shared], c.loc[shared]
    print(f"Loaded & matched COMPLETE WHOLE-FILE records: {len(shared)} / 142")

    v_all = m[m.groupby(["male", "batch"]).case.transform("nunique") == 2]
    v_avail = v_all.loc[v_all.index.isin(shared)]
    v_strat = v_avail[v_avail.groupby(["male", "batch"]).case.transform("nunique") == 2]
    print(f"Primary 64-sample 5-strata design covered: {len(v_avail)} / {len(v_all)} "
          f"(usable balanced strata: {len(v_strat)}, cases={int(v_strat['case'].sum())}, controls={int((1-v_strat['case']).sum())})")

    print(f"\nExact read totals across {len(shared)} completed files:")
    print(f"  First-8 MiB: total reads = {int(F['n'].sum()):>13,} | {A} = {int(F[A].sum()):>5,} | {B} = {int(F[B].sum()):>4,}")
    print(f"  Later part:  total reads = {int(L['n'].sum()):>13,} | {A} = {int(L[A].sum()):>5,} | {B} = {int(L[B].sum()):>4,}")
    print(f"  WHOLE FILE:  total reads = {int(W['n'].sum()):>13,} | {A} = {int(W[A].sum()):>5,} | {B} = {int(W[B].sum()):>4,}")
    print(f"  Supplied:    matrix sum  = {int(C_sup.sum().sum()):>13,} | {A} = {int(C_sup[A].sum()):>5,} | {B} = {int(C_sup[B].sum()):>4,}")

    print("\nRank correlation with Supplied miRDeep2 matrix across 114 completed files:")
    for lbl, X in [("First-8 MiB", F), ("Later (Independent Remainder)", L), ("Complete Whole File", W)]:
        r_raw = stats.spearmanr(X[A], C_sup[A]).statistic
        r_rpm = stats.spearmanr(X[A] / np.maximum(X["n"], 1), C_sup[A] / np.maximum(W["n"], 1)).statistic
        r_pan = stats.spearmanr(X[A] / np.maximum(X["denominator"], 1), C_sup[A] / np.maximum(C_sup.sum(axis=1), 1)).statistic
        print(f"  {lbl:30s}: raw={r_raw:+.3f} | per-total-read={r_rpm:+.3f} | per-panel-read={r_pan:+.3f}")

    # Stratified within-batch-and-sex permutation test (25,000 permutations)
    x_mat = pd.get_dummies(v_strat["batch"] + "_" + v_strat["male"].astype(str), dtype=float).values
    g = v_strat["case"].values.astype(float)
    groups = v_strat.groupby(["male", "batch"]).indices
    def resid(u): return u - x_mat @ np.linalg.lstsq(x_mat, u, rcond=None)[0]
    h = resid(g)
    info = float(h @ h)
    rng = np.random.default_rng(20261224)
    n_perm = 25000
    perm = np.tile(g, (n_perm, 1))
    for idx in groups.values():
        perm[:, idx] = rng.permuted(perm[:, idx], axis=1)

    idx_s = v_strat.index
    tests_cfg = [
        ("First-8MiB / total_reads",      np.log2(1 + 1e6 * F.loc[idx_s, A] / F.loc[idx_s, "n"])),
        ("First-8MiB / panel_reads",      np.log2(1 + 1e6 * F.loc[idx_s, A] / F.loc[idx_s, "denominator"])),
        ("Later-Remainder / total_reads", np.log2(1 + 1e6 * L.loc[idx_s, A] / np.maximum(L.loc[idx_s, "n"], 1))),
        ("Later-Remainder / panel_reads", np.log2(1 + 1e6 * L.loc[idx_s, A] / np.maximum(L.loc[idx_s, "denominator"], 1))),
        ("WHOLE-FILE / total_reads",      np.log2(1 + 1e6 * W.loc[idx_s, A] / W.loc[idx_s, "n"])),
        ("WHOLE-FILE / panel_reads",      np.log2(1 + 1e6 * W.loc[idx_s, A] / W.loc[idx_s, "denominator"])),
        ("Supplied / whole_total_reads",  np.log2(1 + 1e6 * C_sup.loc[idx_s, A] / W.loc[idx_s, "n"])),
        ("Supplied / matrix_total",       np.log2(1 + 1e6 * C_sup.loc[idx_s, A] / C_sup.loc[idx_s].sum(axis=1))),
    ]
    rows = []
    for label, y_ser in tests_cfg:
        y = y_ser.values.astype(float)
        r = resid(y)
        delta = float((g @ r) / info)
        p_val = float((np.sum(np.abs((perm @ r) / info) >= abs(delta) - 1e-10) + 1) / (n_perm + 1))
        rows.append(dict(measure=label, n=len(v_strat), cases=int(g.sum()),
                         delta_log2RPM=delta, perm_p_2sided=p_val))
    rdf = pd.DataFrame(rows)
    rdf.to_csv(RES_DIR / "w3_2_mirna_114_whole_file_resolution.csv", index=False)
    print(f"\n--- STRATIFIED PERMUTATION RESOLUTION (n={len(v_strat)} samples, {len(groups)} strata, 25k perms) ---")
    print(rdf.round(6).to_string(index=False))

    # Direct measurement-gap test: (Supplied - Whole-File exact starts)
    diff_y = (np.log2(1 + 1e6 * C_sup.loc[idx_s, A] / W.loc[idx_s, "n"]) -
              np.log2(1 + 1e6 * W.loc[idx_s, A] / W.loc[idx_s, "n"])).values
    r_d = resid(diff_y)
    d_diff = float((g @ r_d) / info)
    p_diff = float((np.sum(np.abs((perm @ r_d) / info) >= abs(d_diff) - 1e-10) + 1) / (n_perm + 1))
    print(f"\nMeasurement Discrepancy (Supplied - Whole-File Exact Starts): delta={d_diff:+.4f} log2RPM, perm_p={p_diff:.5f}")


if __name__ == "__main__":
    main()
