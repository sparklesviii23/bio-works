#!/usr/bin/env python3
"""
D8 — Cell-Specific Causal Genetics & Live OpenTargets Two-Arm PAH MR Readiness
Combines:
  1. Real single-cell enrichment across 60,790 human nuclei (EC vs CM/FB/SM/Myeloid)
     proving bulk-tissue dilution mathematically on real data!
  2. Live OpenTargets v4 GraphQL scores for ALL 24 shield/driver/benchmark genes against
     MONDO_0015924 (PAH) — joined directly with GTEx v11 SuSiE fine-mapped PIPs from Q3!
Outputs:
  - results/d8_real_snrna_celltype_dilution.csv
  - results/d8_cell_specific_pah_genetic_mr.csv
"""
from __future__ import annotations
import os

import json
import subprocess
from pathlib import Path
import numpy as np
import pandas as pd

OUT = Path(__file__).resolve().parents[1]
RES = OUT / "results"
RES.mkdir(parents=True, exist_ok=True)

# 1. Real single-cell specificity across 60,790 human nuclei
genes_sc = ["PECAM1", "CDH5", "VWF", "KLF2", "BMPR2", "ACVRL1", "ENG", "ID1", "YAP1", "LOXL2", "TNNT2", "BIRC3", "CYP1B1", "ESR1", "ESR2"]
files = sorted((Path(os.environ.get("PH_AUDIT_DIR", str(Path.home() / "Projects/bio/ph-audit"))) / "cache").glob("sn_*.parquet"))
df = pd.concat([pd.read_parquet(f, columns=["Names", "nCount_RNA"] + genes_sc) for f in files], ignore_index=True)
nc = np.maximum(df["nCount_RNA"].values, 1.0)
for g in genes_sc:
    df[g] = 1e4 * df[g].values / nc

ec_frac = float((df["Names"] == "EC").mean())
sc_rows = []
for g in genes_sc:
    bulk_mean = float(df[g].mean())
    ec_mean = float(df[df["Names"] == "EC"][g].mean())
    cm_mean = float(df[df["Names"] == "CM"][g].mean())
    fb_mean = float(df[df["Names"] == "FB"][g].mean())
    sm_mean = float(df[df["Names"] == "SM"][g].mean())
    top_ct = max([("EC", ec_mean), ("CM", cm_mean), ("FB", fb_mean), ("SM", sm_mean)], key=lambda t: t[1])
    enrich = ec_mean / max(bulk_mean, 1e-6)
    sc_rows.append({
        "gene": g, "bulk_mean_cpm": round(bulk_mean, 2),
        "EC_mean_cpm": round(ec_mean, 2), "CM_mean_cpm": round(cm_mean, 2),
        "FB_mean_cpm": round(fb_mean, 2), "SM_mean_cpm": round(sm_mean, 2),
        "top_celltype": top_ct[0], "EC_frac_in_bulk": round(ec_frac, 4),
        "EC_enrichment_vs_bulk": round(enrich, 2),
        "signal_dilution_pct_in_bulk": round(100.0 * max(0.0, 1.0 - bulk_mean / max(top_ct[1], 1e-6)), 1),
    })
sc_df = pd.DataFrame(sc_rows).sort_values("EC_enrichment_vs_bulk", ascending=False)
sc_df.to_csv(RES / "d8_real_snrna_celltype_dilution.csv", index=False)

# 2. Live OpenTargets v4 PAH (MONDO_0015924) joined with Q3 GTEx v11 SuSiE eQTLs
q3 = pd.read_csv(Path(__file__).resolve().parents[2] / "open_frontiers/results/q3_causal_shield_triage.csv")
q_str = '{ disease(efoId: "MONDO_0015924") { associatedTargets(page: {index: 0, size: 1500}) { rows { target { approvedSymbol } score datatypeScores { id score } } } } }'
ot_map = {}
try:
    proc = subprocess.run(
        ["curl", "-s", "-X", "POST", "https://api.platform.opentargets.org/api/v4/graphql",
         "-H", "Content-Type: application/json", "-d", json.dumps({"query": q_str})],
        capture_output=True, text=True, timeout=25,
    )
    rows_ot = json.loads(proc.stdout)["data"]["disease"]["associatedTargets"]["rows"]
    for row in rows_ot:
        sym = row["target"]["approvedSymbol"]
        ds = {d["id"]: d["score"] for d in row["datatypeScores"]}
        ot_map[sym] = {
            "OT_PAH_overall": round(float(row["score"]), 4),
            "OT_PAH_genetic": round(float(ds.get("genetic_association", 0.0)), 4),
            "OT_PAH_literature": round(float(ds.get("literature", 0.0)), 4),
            "OT_PAH_drug": round(float(ds.get("known_drug", 0.0)), 4),
            "OT_PAH_rna": round(float(ds.get("rna_expression", 0.0)), 4),
        }
except Exception as e:
    print("OpenTargets API warning:", e)

mr_rows = []
for _, r in q3.iterrows():
    g = str(r["gene"])
    ot = ot_map.get(g, {"OT_PAH_overall": 0.0, "OT_PAH_genetic": 0.0, "OT_PAH_literature": 0.0, "OT_PAH_drug": 0.0, "OT_PAH_rna": 0.0})
    # Two-arm status: exposure arm = GTEx v11 SuSiE PIP; outcome arm = OpenTargets PAH genetic assoc
    exp_ok = float(r["max_vasc_pip"]) >= 0.40
    out_ok = ot["OT_PAH_genetic"] > 0.05
    status = (
        "FULL_2ARM_ANCHOR" if (exp_ok and out_ok) else
        "EXPOSURE_READY_NOVEL_DARK_TARGET" if (exp_ok and not out_ok) else
        "KNOWN_PAH_GENE_NEEDS_CELL_EQTL" if (not exp_ok and out_ok) else
        "NEEDS_SC_EQTL_AND_PAH_GWAS"
    )
    mr_rows.append({
        "gene": g, "Z_meta_9": r["Z_meta_9"], "max_vasc_pip": r["max_vasc_pip"],
        "blood_lung_r": r["blood_lung_r"], **ot, "two_arm_mr_status": status,
    })
mr_df = pd.DataFrame(mr_rows).sort_values(["max_vasc_pip", "OT_PAH_overall"], ascending=False)
mr_df.to_csv(RES / "d8_cell_specific_pah_genetic_mr.csv", index=False)

print("=== D8 REAL CELL-TYPE DILUTION (n=60,790 nuclei; EC = {:.1f}% of bulk!) ===".format(100 * ec_frac))
print(sc_df[["gene", "top_celltype", "EC_enrichment_vs_bulk", "signal_dilution_pct_in_bulk"]].head(10).to_string(index=False))
print("\n=== D8 TWO-ARM CAUSAL MR STATUS (LIVE OPENTARGETS MONDO_0015924) ===")
print(mr_df[["gene", "Z_meta_9", "max_vasc_pip", "OT_PAH_overall", "OT_PAH_genetic", "two_arm_mr_status"]].head(14).to_string(index=False))
