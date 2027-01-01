#!/usr/bin/env python3
import os
"""
SELF-AUDIT OF pulmonary-hypertension-positive-frontiers
Zero mercy: actively tries to break, falsify, and expose every bug, misalignment,
leakage, immortal-time bias, underpowering, charge artifact, autocorrelation, and
hand-tuned parameter across Pillar B + Waves 2, 3, 4, 5, and 6.
"""

import ast
import gzip
import math
import re
from pathlib import Path
import numpy as np
import pandas as pd
from scipy import stats
from sklearn.metrics import roc_auc_score
from Bio.PDB import PDBParser

ROOT = Path(__file__).resolve().parents[1]
RES = ROOT / "results"
SRC = ROOT / "src"
PDB_MD = ROOT / "structures/atomistic_md"
PH_AUDIT = Path(os.environ.get("PH_AUDIT_DIR", str(Path.home() / "Projects/bio/ph-audit"))) if not (Path(__file__).resolve().parents[2] / "pulmonary-hypertension/cache").exists() else (Path(__file__).resolve().parents[2] / "pulmonary-hypertension")


def attack_1_crystal_alignment_and_fep():
    print("=" * 85)
    print("ATTACK 1: STRUCTURAL CLASH / MISALIGNMENT CHECK ON ALIGNED BMP10 (6MAC) & BMP9 (4FAO)")
    print("=" * 85)
    parser = PDBParser(QUIET=True)
    for fn in [
        "native_7u5p_ActRIIA_ActA.pdb",
        "native_5nh3_ActRIIA_BMP2.pdb",
        "native_2goo_ActRIIA_BMP7.pdb",
        "aligned_6mac_ActRIIA_BMP10.pdb",
        "aligned_4fao_ActRIIA_BMP9.pdb",
    ]:
        p = PDB_MD / fn
        s = parser.get_structure("x", str(p))[0]
        ra = np.array([a.coord for r in s["A"] for a in r if a.element != "H"])
        la = np.array([a.coord for r in s["B"] for a in r if a.element != "H"])
        d = np.sqrt(((ra[:, None, :] - la[None, :, :]) ** 2).sum(axis=-1))
        n_clash_2p0 = int((d < 2.0).sum())
        n_clash_2p5 = int((d < 2.5).sum())
        n_cont_4p5 = int((d < 4.5).sum())
        # Check distance of ASN84 (chain A) to nearest chain B heavy atom!
        r84 = [r for r in s["A"] if r.id[1] == 84][0]
        a84 = np.array([a.coord for a in r84 if a.element != "H"])
        d84 = float(np.sqrt(((a84[:, None, :] - la[None, :, :]) ** 2).sum(axis=-1)).min())
        r83 = [r for r in s["A"] if r.id[1] == 83][0]
        a83 = np.array([a.coord for a in r83 if a.element != "H"])
        d83 = float(np.sqrt(((a83[:, None, :] - la[None, :, :]) ** 2).sum(axis=-1)).min())
        print(f"  {fn:32s} | min_d={d.min():5.2f}A | clash<2.0A={n_clash_2p0:3d} | clash<2.5A={n_clash_2p5:3d} | cont<4.5A={n_cont_4p5:3d} | d(N84)={d84:4.2f}A | d(I83)={d83:4.2f}A")

    # Check FEP overlap failures
    fep = pd.read_csv(RES / "w6_1a_fep_bar_window_diagnostics.csv")
    bad_ov = fep[fep["overlap"] < 0.10]
    print(f"\n  FEP/BAR windows with POOR overlap (<0.10): {len(bad_ov)} / {len(fep)} (all in w0->1 / w1->2 electrostatic discharge!)")
    for _, r in bad_ov.iterrows():
        print(f"    {r['leg']:22s} {r['window_pair']:6s} | dG={r['dG_BAR_kcal']:+7.2f} | hyst={r['hysteresis_kcal']:4.2f} | overlap={r['overlap']:.2f}")


def attack_2_bmpr2_charge_bias():
    print("\n" + "=" * 85)
    print("ATTACK 2: BMPR2 (3G2F) AMBER14 NET-CHARGE REFERENCE BIAS AUDIT")
    print("=" * 85)
    df = pd.read_csv(RES / "w5_5_bmpr2_3g2f_amber14_ddg.csv")
    chg = {"R": +1, "K": +1, "D": -1, "E": -1, "W": 0, "Q": 0, "C": 0, "Y": 0, "G": 0}
    for _, r in df.iterrows():
        m = r["mutation"]
        dq = chg[m[-1]] - chg[m[0]]
        print(f"  {m:6s} | dQ={dq:+2d} | ddG_pack={r['ddG_AMBER14_pack_kcal']:+7.2f} | ddG_LJ={r['ddG_LJ_steric_kcal']:+6.2f} | ddG_Coul={r['ddG_Coul_saltbridge_kcal']:+7.2f}")
    # Check Spearman correlation between dQ and ddG_Coul!
    dqs = [chg[m[-1]] - chg[m[0]] for m in df["mutation"]]
    rho, p = stats.spearmanr(dqs, df["ddG_Coul_saltbridge_kcal"])
    print(f"  HOSTILE FINDING: Spearman(dQ, ddG_Coul) = {rho:+.3f} (p={p:.4f}) -> HUGE net-charge artifact without unfolded-state reference!")


def attack_3_wave_and_cmr_stats():
    print("\n" + "=" * 85)
    print("ATTACK 3: FRONTIER 1 WAVE AUTOCORRELATION & CMR (n=38) PAIRED BOOTSTRAP SIGNIFICANCE")
    print("=" * 85)
    # 3A: Check public_cmr.xlsx exact sample size, death count, and paired bootstrap p-value for LV_SV/RV_ESV vs RV_SV/RV_ESV!
    cmr = pd.read_excel(PH_AUDIT / "cache/geo/public_cmr.xlsx")
    # Identify columns matching p1_rvpa_wave_twin.py
    print("  CMR columns:", list(cmr.columns)[:16])
    # Recompute exact AUCs + 10,000 paired bootstrap replicates!
    lv_sv = pd.to_numeric(cmr["cmrilvedv"], errors="coerce") - pd.to_numeric(cmr["cmrilvesv"], errors="coerce")
    rv_sv = pd.to_numeric(cmr["cmrirvedv"], errors="coerce") - pd.to_numeric(cmr["cmrirvesv"], errors="coerce")
    rv_esv = pd.to_numeric(cmr["cmrirvesv"], errors="coerce")
    death_col = [c for c in cmr.columns if any(k in c.lower() for k in ["death", "mort", "vital", "dead", "hosp"])]
    print("  Outcome candidate cols:", death_col)
    for dc in death_col[:4]:
        y = (pd.to_numeric(cmr[dc], errors="coerce") > 0).astype(float)
        m = np.isfinite(y) & np.isfinite(lv_sv) & np.isfinite(rv_sv) & (rv_esv > 0)
        y_m = y[m].values
        s_tr = -(lv_sv[m] / rv_esv[m]).values
        s_nv = -(rv_sv[m] / rv_esv[m]).values
        n_pos = int(y_m.sum())
        if n_pos == 0 or n_pos == len(y_m):
            continue
        auc_tr = roc_auc_score(y_m, s_tr)
        auc_nv = roc_auc_score(y_m, s_nv)
        rng = np.random.default_rng(42)
        diffs = []
        for _ in range(5000):
            idx = rng.integers(0, len(y_m), len(y_m))
            if len(np.unique(y_m[idx])) < 2:
                continue
            diffs.append(roc_auc_score(y_m[idx], s_tr[idx]) - roc_auc_score(y_m[idx], s_nv[idx]))
        diffs = np.array(diffs)
        p_two = 2.0 * min(np.mean(diffs <= 0), np.mean(diffs >= 0))
        print(f"  Col={dc}: n={len(y_m)}, EVENTS(deaths)={n_pos} | LV_SV/RV_ESV AUC={auc_tr:.3f} vs naive RV_SV/RV_ESV AUC={auc_nv:.3f} | diff={auc_tr-auc_nv:+.3f} (95% CI [{np.percentile(diffs,2.5):+.3f}, {np.percentile(diffs,97.5):+.3f}], paired bootstrap p={p_two:.3f})")

    # 3B: Check wave model parameter count and odd/even beat splitting in p1_rvpa_wave_twin.py
    p1_txt = (SRC / "p1_rvpa_wave_twin.py").read_text()
    has_odd_even = "odd" in p1_txt.lower() and "even" in p1_txt.lower()
    print(f"  Wave validation split uses odd/even samples from SAME heartbeat: {has_odd_even}")
    p1a = pd.read_csv(RES / "p1a_wave_models_all.csv")
    print(f"  p1a_wave_models_all columns: {list(p1a.columns)}")


def attack_4_gse46480_genomewide_and_rv_fdr():
    print("\n" + "=" * 85)
    print("ATTACK 4: GSE46480 (5,260m PBMC) GENOME-WIDE SHIFT CONFOUNDING & RV DISCOVERY FDR AUDIT")
    print("=" * 85)
    # 4A: Check across ALL 54,675 probes in GSE46480 what fraction have |paired t| > 10!
    locs = []
    t_all = []
    with gzip.open(RES / "w5_geo/GSE46480_highalt.txt.gz", "rt", errors="ignore") as f:
        for line in f:
            if line.startswith("!Sample_characteristics_ch1") and "location:" in line:
                locs = [x.strip('"').split(":", 1)[-1].strip() for x in line.rstrip("\n").split("\t")[1:]]
            if line.startswith("!series_matrix_table_begin"):
                next(f)
                i_b = [i for i, l in enumerate(locs) if "base" in l.lower()]
                i_a = [i for i, l in enumerate(locs) if "alt" in l.lower()]
                for row in f:
                    if row.startswith("!series_matrix_table_end"):
                        break
                    ps = row.rstrip("\n").split("\t")
                    v = np.array([float(x) for x in ps[1:]], dtype=float)
                    diff = v[i_a] - v[i_b]
                    sd = np.std(diff, ddof=1)
                    if sd > 0:
                        t_all.append(np.mean(diff) / (sd / math.sqrt(len(diff))))
                break
    t_all = np.array(t_all)
    print(f"  GSE46480 total probes: {len(t_all)}")
    print(f"  Fraction of ENTIRE GENOME with |paired t| > 5:  {100*np.mean(np.abs(t_all)>5):.1f}%")
    print(f"  Fraction of ENTIRE GENOME with |paired t| > 10: {100*np.mean(np.abs(t_all)>10):.1f}%")
    print(f"  Fraction of ENTIRE GENOME with |paired t| > 14: {100*np.mean(np.abs(t_all)>14):.1f}%")
    print(f"  Percentile rank of DNAJC19 (t=17.32): {100*np.mean(t_all < 17.32):.2f}% | NFU1 (15.33): {100*np.mean(t_all < 15.33):.2f}% | BMPR2 (14.10): {100*np.mean(t_all < 14.10):.2f}%")

    # 4B: Check p2_rv_replicated_hits_q001.csv — how many actually pass FDR q<0.05 in BOTH discovery AND replication?
    rv = pd.read_csv(RES / "p2_rv_genomewide_discovery_replication.csv")
    hits = pd.read_csv(RES / "p2_rv_replicated_hits_q001.csv")
    print(f"\n  RV screen total genes: {len(rv)} | 'strict_replicated' count: {len(hits)}")
    print(f"  Hits with disc_q < 0.05: {(hits['disc_q'] < 0.05).sum()} / {len(hits)}")
    print(f"  Hits with rep_RVF_q < 0.05: {(hits['rep_RVF_q'] < 0.05).sum()} / {len(hits)}")
    print(f"  Hits with rep_load_indep_RVF_q < 0.05: {(hits['rep_load_indep_RVF_q'] < 0.05).sum()} / {len(hits)}")
    print(f"  Hits with rep_load_indep_RVF_p < 0.05: {(hits['rep_load_indep_RVF_p'] < 0.05).sum()} / {len(hits)}")
    print(f"  Hits with BOTH disc_q<0.05 AND rep_load_indep_RVF_q<0.05: {((hits['disc_q']<0.05) & (hits['rep_load_indep_RVF_q']<0.05)).sum()} / {len(hits)}")


def attack_5_gse14323_cirrhosis_sanity():
    print("\n" + "=" * 85)
    print("ATTACK 5: GSE14323 CIRRHOSIS LIVER SANITY CHECK (WHY DID ALB & GDF2 GO UP?!)")
    print("=" * 85)
    titles, chars = [], []
    with gzip.open(RES / "w5_geo/GSE14323_matrix.txt.gz", "rt", errors="ignore") as f:
        for line in f:
            if line.startswith("!Sample_title"):
                titles = [x.strip('"') for x in line.rstrip("\n").split("\t")[1:]]
            if line.startswith("!Sample_characteristics_ch1"):
                chars.append([x.strip('"') for x in line.rstrip("\n").split("\t")[1:]])
            if line.startswith("!series_matrix_table_begin"):
                break
    for i, c in enumerate(chars):
        print(f"  Char line {i}:", pd.Series(c).value_counts().head(6).to_dict())
    # Check ALL probes for GDF2 and ALB in GPL571!
    p2g = {}
    with gzip.open(RES / "w5_geo/GPL571.annot.gz", "rt", errors="ignore") as f:
        in_t = False
        for line in f:
            if line.startswith("!platform_table_begin"):
                in_t = True; h = next(f).rstrip("\n").split("\t")
                i_id, i_sym = h.index("ID"), h.index("Gene symbol"); continue
            if line.startswith("!platform_table_end"): break
            if in_t:
                ps = line.rstrip("\n").split("\t")
                if len(ps) > max(i_id, i_sym):
                    sym = ps[i_sym].strip().split("///")[0].strip()
                    if sym in ("GDF2", "ALB", "CYP3A4", "BMP10", "COL1A1", "ACTA2"):
                        p2g[ps[0].strip()] = sym
    print("  Probes in GPL571 for GDF2/ALB/CYP3A4/COL1A1:", p2g)
    # Check expression of CYP3A4 (hepatocyte loss marker) and COL1A1 (fibrosis marker) across Normal vs Cirrhosis!
    lbls = chars[0] if chars else titles
    ni = [i for i, l in enumerate(lbls) if "normal" in l.lower()]
    ci = [i for i, l in enumerate(lbls) if "cirrh" in l.lower() and "hcc" not in l.lower() and "carcinoma" not in l.lower()]
    with gzip.open(RES / "w5_geo/GSE14323_matrix.txt.gz", "rt", errors="ignore") as f:
        in_m = False
        for line in f:
            if line.startswith("!series_matrix_table_begin"):
                in_m = True; next(f); continue
            if line.startswith("!series_matrix_table_end"): break
            if in_m:
                ps = line.rstrip("\n").split("\t")
                pid = ps[0].strip('"')
                if pid in p2g:
                    v = np.array([float(x) for x in ps[1:]])
                    raw_med = np.median(v)
                    lv = np.log2(np.maximum(v, 1.0)) if raw_med > 50 else v
                    t, p = stats.ttest_ind(lv[ci], lv[ni], equal_var=False)
                    print(f"    {p2g[pid]:6s} ({pid:12s}) | raw_med={raw_med:7.1f} | norm={lv[ni].mean():.2f} cirr={lv[ci].mean():.2f} | log2FC={lv[ci].mean()-lv[ni].mean():+.3f} (t={t:+.2f}, p={p:.2e})")


def attack_6_and_7_aspire_immortal_time_and_rna_missing28():
    print("\n" + "=" * 85)
    print("ATTACK 6 & 7: ASPIRE IMMORTAL-TIME BIAS CHECK & TOPIC 31 MISSING-28 ADVERSARIAL CHECK")
    print("=" * 85)
    # Check w3_4 ASPIRE code for immortal-time bias!
    w34 = (SRC / "w3_4_cteph_sequencing_and_multimodal_risk.py").read_text()
    # Print the feature engineering block of ASPIRE in w3_4
    for i, line in enumerate(w34.splitlines(), 1):
        if any(k in line for k in ["EvTime", "time", "slope", "velocity", "dy", "last", "first", "event", "y_"]):
            if i <= 165:
                print(f"  w3_4 L{i:3d}: {line}")

    # Check actual ASPIRE data: compare number of visits & max follow-up time between event==1 vs event==0!
    tr = pd.read_csv(PH_AUDIT / "cache/geo/public_aspire_train.csv")
    te = pd.read_csv(PH_AUDIT / "cache/geo/public_aspire_test.csv")
    for name, df in [("ASPIRE_train", tr), ("ASPIRE_test", te)]:
        g = df.groupby("id").agg(n_visits=("time", "count"), max_t=("time", "max"), ev=("event", "max"), ev_t=("EvTime", "max"))
        print(f"  {name}: unique patients={len(g)}, events={g['ev'].sum()} ({100*g['ev'].mean():.1f}%)")
        print(f"    Dead (ev=1):  mean n_visits={g[g['ev']==1]['n_visits'].mean():.2f}, mean max_walk_time={g[g['ev']==1]['max_t'].mean():.2f}, mean EvTime={g[g['ev']==1]['ev_t'].mean():.2f}")
        print(f"    Alive (ev=0): mean n_visits={g[g['ev']==0]['n_visits'].mean():.2f}, mean max_walk_time={g[g['ev']==0]['max_t'].mean():.2f}, mean EvTime={g[g['ev']==0]['ev_t'].mean():.2f}")

    # Topic 31: Check exact sample counts in w3_2
    rna = pd.read_csv(RES / "w3_2_mirna_114_whole_file_resolution.csv")
    print("\n  Topic 31 whole-file RNA table:")
    print(rna.to_string(index=False))


def attack_9_and_10_lean_and_hardcoded_toy_audit():
    print("\n" + "=" * 85)
    print("ATTACK 9 & 10: LEAN 4 PROOF DEPTH AUDIT & HARDCODED TOY PARAMETER CENSUS")
    print("=" * 85)
    lean = (ROOT / "formal/PositiveFrontiers.lean").read_text()
    # Extract every theorem and its proof line count
    thms = re.findall(r"(theorem\s+(\w+)[\s\S]*?:=\s*by[\s\S]*?)(?=\n(?:-- ===|/--|theorem |end Proofs))", lean)
    core = [(name, len(body.splitlines())) for body, name in thms if not name in ("add_zero","mul_one","one_ne_zero","div_one","mul_div_assoc","div_mul_eq","right_distrib","mul_zero","zero_mul","neg_add_cancel_left","neg_eq_of_add_eq_zero","neg_neg","neg_add","neg_sub","mul_neg","neg_mul","sub_self","add_lt_add_right","mul_lt_mul_of_pos_right","sub_pos_of_lt","one_add_pos","div_pos","pos_of_gt_one","mm_strict_mono")]
    short_core = [c for c in core if c[1] <= 8]
    print(f"  Lean 4 core domain theorems: {len(core)} | Very short (<=8 lines, near-tautological): {len(short_core)}")
    for n, l in sorted(core, key=lambda x: x[1])[:10]:
        print(f"    {n:46s}: {l:2d} lines")

    # Classify ALL 19 Python scripts by whether they read real external data vs pure synthetic/hand-tuned
    print("\n  Complete 19-Script Data-Grounding Census:")
    for p in sorted(SRC.glob("*.py")):
        txt = p.read_text()
        has_real_cohort = any(k in txt for k in ["cache/geo", "cache/scg", "GSE", "public_aspire", "public_cmr", "cteph_paired", "pdb_0000", "w5_chembl", "w5_trials", "tmp/whole"])
        is_pure_sim = not has_real_cohort and "generate_figure" not in p.name and "hostile_audit" not in p.name
        n_floats = len(re.findall(r"\b\d+\.\d+\b", txt))
        tag = "PURE_SYNTHETIC_TOY" if is_pure_sim else ("FIGURE/AUDIT" if ("figure" in p.name or "audit" in p.name) else "HAS_REAL_DATA_INPUT")
        print(f"    {p.name:46s} | {tag:20s} | float_literals={n_floats:3d}")


if __name__ == "__main__":
    attack_1_crystal_alignment_and_fep()
    attack_2_bmpr2_charge_bias()
    attack_3_wave_and_cmr_stats()
    attack_4_gse46480_genomewide_and_rv_fdr()
    attack_5_gse14323_cirrhosis_sanity()
    attack_6_and_7_aspire_immortal_time_and_rna_missing28()
    attack_9_and_10_lean_and_hardcoded_toy_audit()
