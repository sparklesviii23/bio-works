"""Download, audit, and compact public structural, snRNA-seq, and ChEMBL datasets."""

from __future__ import annotations

import csv
import gzip
import hashlib
import json
import math
import shutil
import urllib.parse
import urllib.request
from pathlib import Path
from typing import Dict, List

import numpy as np
import pandas as pd
from scipy import stats

from src.common import CRYOEM_DIR, DATA, LOCAL_5O3L, PDB_DIR

UA = {"User-Agent": "Mozilla/5.0 (compatible; biophysics-research/1.0)"}

PANEL_GENES = [
    # Microglia DAM / LDAM / cholesterol
    "TREM2", "TYROBP", "APOE", "SPP1", "CD74", "ABCA1", "ABCG1", "PLIN2",
    "SOAT1", "ACSL1", "C1QA", "C1QB", "P2RY12", "CX3CR1", "CD68", "LPL",
    # Astrocytes
    "SLC1A2", "SLC1A3", "AQP4", "GFAP", "C3", "SERPINA3", "SNTA1", "DAG1",
    "GLUL", "ALDH1L1",
    # Neurons / synapses / axon death
    "MAPT", "APP", "SNAP25", "SYP", "NPTX2", "SARM1", "NMNAT2", "RIPK1",
    "RIPK3", "MLKL", "GPX4", "ACSL4", "FTH1", "TFRC", "KIF5A", "DCTN1",
    "BDNF", "NTRK2",
    # Sex / X-escape
    "USP11", "KDM6A", "XIST", "ESR1", "ESR2", "DDX3X",
    # Co-pathology & proteostasis
    "TARDBP", "SNCA", "HSPA1A", "HSP90AA1", "SQSTM1", "BECN1", "LAMP1",
    "LAMP2", "TFEB",
    # Insulin / immune / vascular / chromatin
    "INSR", "IRS1", "IRS2", "GSK3B", "AKT1", "CD3E", "CD8A", "HLA-DRA",
    "PDGFRB", "CLDN5", "OCLN", "LMNB1", "H2AFX", "TP53", "CDKN1A", "CDKN2A",
    "SIRT1", "DNMT1",
]

CHEMBL_PANEL = [
    ("semagacestat", "gamma_secretase_inhibitor", "PSEN1"),
    ("avagacestat", "gamma_secretase_inhibitor", "PSEN1"),
    ("begacestat", "gamma_secretase_inhibitor", "PSEN1"),
    ("tarenflurbil", "gamma_secretase_modulator", "PSEN1"),
    ("bexarotene", "rxr_abca1_activator", "RXRA"),
    ("GW-3965", "lxr_abca1_activator", "NR1H3"),
    ("T0901317", "lxr_abca1_activator", "NR1H3"),
    ("LXR-623", "lxr_abca1_activator", "NR1H3"),
    ("necrostatin-1", "ripk1_necroptosis_inhibitor", "RIPK1"),
    ("GSK2982772", "ripk1_necroptosis_inhibitor", "RIPK1"),
    ("ferrostatin-1", "ferroptosis_inhibitor", "GPX4_axis"),
    ("liproxstatin-1", "ferroptosis_inhibitor", "GPX4_axis"),
    ("deferiprone", "iron_chelator_ferroptosis", "Fe"),
    ("tideglusib", "gsk3b_inhibitor", "GSK3B"),
    ("metformin", "insulin_ampk_modulator", "AMPK_IRS"),
    ("pioglitazone", "pparg_insulin_sensitizer", "PPARG"),
    ("rosiglitazone", "pparg_insulin_sensitizer", "PPARG"),
    ("tramiprosate", "abeta_hspg_modulator", "ABETA"),
    ("blarcamesine", "sigma1_autophagy", "SIGMAR1"),
    ("donepezil", "cns_positive_control", "ACHE"),
    ("galantamine", "cns_positive_control", "ACHE"),
    ("memantine", "cns_positive_control", "GRIN"),
]


def _download(url: str, dest: Path, timeout: int = 30) -> str:
    req = urllib.request.Request(url, headers=UA)
    dest.parent.mkdir(parents=True, exist_ok=True)
    with urllib.request.urlopen(req, timeout=timeout) as r, dest.open("wb") as fh:
        shutil.copyfileobj(r, fh)
    h = hashlib.sha256(dest.read_bytes()).hexdigest()
    return h


def _extract_3layer_pdb(src: Path, dst: Path) -> Dict[str, object]:
    """Select the 3 most closely stacked cross-beta chains (or first 3 chains) for compact storage."""
    chain_lines: Dict[str, List[str]] = {}
    chain_ca: Dict[str, List[np.ndarray]] = {}
    with src.open() as fh:
        for line in fh:
            if line.startswith("ENDMDL"):
                break
            if not line.startswith("ATOM"):
                continue
            ch = line[21].strip() or "A"
            chain_lines.setdefault(ch, []).append(line)
            if line[12:16].strip() == "CA":
                xyz = np.array([float(line[30:38]), float(line[38:46]), float(line[46:54])])
                chain_ca.setdefault(ch, []).append(xyz)

    chains = sorted(chain_ca.keys())
    if len(chains) <= 3:
        selected = chains
    else:
        # Compute centroids and find a triplet forming a straight ~4.7-4.8 A stack
        cents = {c: np.mean(chain_ca[c], axis=0) for c in chains}
        lens = {c: len(chain_ca[c]) for c in chains}
        # Group by identical residue count (common for protofilament symmetry)
        best_trip = chains[:3]
        best_score = 1e9
        for i in range(len(chains)):
            ci = chains[i]
            # Find nearest two distinct chains with same length
            dists = []
            for j in range(len(chains)):
                if i == j:
                    continue
                cj = chains[j]
                if abs(lens[ci] - lens[cj]) > 2:
                    continue
                d = float(np.linalg.norm(cents[ci] - cents[cj]))
                if 3.5 <= d <= 6.2:
                    dists.append((d, cj))
            dists.sort()
            if len(dists) >= 2:
                d1, cj1 = dists[0]
                d2, cj2 = dists[1]
                # Check collinearity (opposite sides of ci)
                v1 = cents[cj1] - cents[ci]
                v2 = cents[cj2] - cents[ci]
                cos_ang = float(np.dot(v1, v2) / (np.linalg.norm(v1) * np.linalg.norm(v2) + 1e-12))
                score = abs(d1 - 4.8) + abs(d2 - 4.8) + (cos_ang + 1.0) * 5.0
                if score < best_score:
                    best_score = score
                    best_trip = [cj1, ci, cj2]
        selected = best_trip

    dst.parent.mkdir(parents=True, exist_ok=True)
    with dst.open("w") as out:
        for ch in selected:
            for line in chain_lines[ch]:
                out.write(line)
            out.write("TER\n")
        out.write("END\n")

    return {
        "total_chains_in_full_pdb": len(chains),
        "selected_chains": selected,
        "selected_ca_counts": [len(chain_ca[c]) for c in selected],
        "slab_bytes": dst.stat().st_size,
    }


def fetch_structures() -> Dict[str, object]:
    PDB_DIR.mkdir(parents=True, exist_ok=True)
    CRYOEM_DIR.mkdir(parents=True, exist_ok=True)
    tmp_dir = Path("/tmp/alz_struct_cache")
    tmp_dir.mkdir(parents=True, exist_ok=True)
    manifest: Dict[str, object] = {"apoe": {}, "cryoem": {}}

    # 1. Full-length APOE3 NMR (2L7B): compute ensemble summary across all models, keep model 1
    p_2l7b_raw = tmp_dir / "2L7B_full.pdb"
    sha_2l7b = _download("https://files.rcsb.org/download/2L7B.pdb", p_2l7b_raw)
    models = []
    cur: Dict[int, np.ndarray] = {}
    model1_lines: List[str] = []
    in_model1 = False
    model_idx = 0
    with p_2l7b_raw.open() as fh:
        for line in fh:
            if line.startswith("MODEL"):
                model_idx += 1
                cur = {}
                in_model1 = (model_idx == 1)
                if in_model1:
                    model1_lines.append(line)
            elif line.startswith("ENDMDL"):
                if cur:
                    models.append(cur)
                if in_model1:
                    model1_lines.append(line)
                    in_model1 = False
            elif line.startswith("ATOM"):
                if in_model1 or model_idx == 0:
                    model1_lines.append(line)
                if line[12:16].strip() == "CA":
                    rs = int(line[22:26].strip())
                    cur[rs] = np.array([float(line[30:38]), float(line[38:46]), float(line[46:54])])
            elif model_idx == 0 and line.startswith(("HEADER", "TITLE", "REMARK", "SEQRES")):
                model1_lines.append(line)
    if cur and not models:
        models.append(cur)
    model1_lines.append("END\n")
    (PDB_DIR / "2L7B_model1.pdb").write_text("".join(model1_lines))

    # Ensemble R61-E255 CA distance across all 20 NMR models
    d61_255 = [float(np.linalg.norm(m[61] - m[255])) for m in models if 61 in m and 255 in m]
    d112_61 = [float(np.linalg.norm(m[112] - m[61])) for m in models if 112 in m and 61 in m]
    manifest["apoe"]["2L7B"] = {
        "sha256_full_pdb": sha_2l7b,
        "n_nmr_models": len(models),
        "r61_e255_ca_mean_A": float(np.mean(d61_255)),
        "r61_e255_ca_sd_A": float(np.std(d61_255)),
        "r61_e255_ca_range_A": [float(np.min(d61_255)), float(np.max(d61_255))],
        "c112_r61_ca_mean_A": float(np.mean(d112_61)),
    }

    # 2. AlphaFold v6 full-length WT APOE (UniProt P02649, 317 aa incl. 18-aa signal peptide)
    af_dest = PDB_DIR / "AF-P02649-F1-model_v6.pdb"
    sha_af = _download("https://alphafold.ebi.ac.uk/files/AF-P02649-F1-model_v6.pdb", af_dest)
    manifest["apoe"]["AF_P02649_v6"] = {
        "sha256": sha_af,
        "bytes": af_dest.stat().st_size,
    }

    # 3. Human brain cryo-EM amyloid folds (3-layer slabs)
    if LOCAL_5O3L.exists():
        shutil.copy2(LOCAL_5O3L, CRYOEM_DIR / "5O3L_3layer.pdb")
        manifest["cryoem"]["5O3L"] = {
            "label": "AD_PHF_tau",
            "source": "local_verified_copy",
            "slab_bytes": (CRYOEM_DIR / "5O3L_3layer.pdb").stat().st_size,
        }
    for pdb_id, label in [
        ("7Q4B", "AD_Abeta42_TypeI"),
        ("7PY2", "Human_TDP43_FTLD_LATE"),
        ("8A9L", "Human_aSyn_Lewy"),
        ("6XYO", "Human_aSyn_MSA"),
    ]:
        raw = tmp_dir / f"{pdb_id}.pdb"
        sha = _download(f"https://files.rcsb.org/download/{pdb_id}.pdb", raw)
        info = _extract_3layer_pdb(raw, CRYOEM_DIR / f"{pdb_id}_3layer.pdb")
        info["label"] = label
        info["sha256_full_pdb"] = sha
        manifest["cryoem"][pdb_id] = info

    shutil.rmtree(tmp_dir, ignore_errors=True)
    (CRYOEM_DIR / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    return manifest


def fetch_gse138852() -> Dict[str, object]:
    """Download GSE138852 (Grubman et al., Nat Neurosci 2019), extract compact panel + stats, delete raw."""
    tmp = Path("/tmp/gse138852_cache")
    tmp.mkdir(parents=True, exist_ok=True)
    cov_gz = tmp / "GSE138852_covariates.csv.gz"
    cnt_gz = tmp / "GSE138852_counts.csv.gz"

    sha_cov = _download(
        "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE138nnn/GSE138852/suppl/GSE138852_covariates.csv.gz",
        cov_gz,
        timeout=60,
    )
    sha_cnt = _download(
        "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE138nnn/GSE138852/suppl/GSE138852_counts.csv.gz",
        cnt_gz,
        timeout=120,
    )

    cov = pd.read_csv(cov_gz)
    cov.rename(columns={cov.columns[0]: "cell_id"}, inplace=True)
    print("GSE138852 covariates columns:", list(cov.columns), "n_cells:", len(cov))
    print("Sample covariate rows:\n", cov.head(3).to_string())

    # Stream counts file once: track library sizes per cell and grab rows matching PANEL_GENES
    panel_set = set(PANEL_GENES)
    matched_rows: Dict[str, np.ndarray] = {}
    lib_sizes = None
    cell_cols: List[str] = []
    n_genes_total = 0

    with gzip.open(cnt_gz, "rt") as fh:
        reader = csv.reader(fh)
        header = next(reader)
        cell_cols = header[1:]
        lib_sizes = np.zeros(len(cell_cols), dtype=np.float64)
        for row in reader:
            n_genes_total += 1
            raw_gene = row[0].strip()
            # Grubman uses SYMBOL or SYMBOL_ENSG... or ENSG...
            sym = raw_gene.split("_")[0].upper()
            vals = np.fromiter((float(x) for x in row[1:]), dtype=np.float64, count=len(cell_cols))
            lib_sizes += vals
            if sym in panel_set and sym not in matched_rows:
                matched_rows[sym] = vals

    print(f"GSE138852 scanned {n_genes_total} genes x {len(cell_cols)} cells; matched {len(matched_rows)}/{len(PANEL_GENES)} panel genes.")

    # Align covariate rows with count columns
    cov_idx = cov.set_index("cell_id").reindex(cell_cols).reset_index()
    # Identify diagnosis, donor/patient, cellType columns
    col_map = {c.lower(): c for c in cov_idx.columns}
    diag_col = col_map.get("oup.sample.cond") or col_map.get("cond") or next(c for c in cov_idx.columns if "cond" in c.lower() or "diag" in c.lower())
    donor_col = col_map.get("batch") or col_map.get("patient") or next(c for c in cov_idx.columns if "batch" in c.lower() or "donor" in c.lower() or "patient" in c.lower())
    ct_col = col_map.get("celltype") or next(c for c in cov_idx.columns if "cell" in c.lower() and "type" in c.lower())
    sex_col = col_map.get("sex") or next((c for c in cov_idx.columns if "sex" in c.lower()), None)

    print("Using columns:", diag_col, donor_col, ct_col, sex_col)
    print("Unique diagnoses:", cov_idx[diag_col].value_counts().to_dict())
    print("Unique cell types:", cov_idx[ct_col].value_counts().to_dict())
    print("Unique donors:", cov_idx[donor_col].value_counts().to_dict())

    # Convert matched gene counts to log1p(CP10k)
    scale = 10000.0 / np.maximum(lib_sizes, 1.0)
    # Parse real pooled 10x library ID from cell_id suffix (e.g., AAACCTGGTAGAAAGG_AD5_AD6 -> AD5_AD6)
    pool_ids = pd.Series(cell_cols).str.split("_", n=1).str[1].fillna("unknown")
    expr = pd.DataFrame({
        "cell_id": cell_cols,
        "cond": cov_idx[diag_col].astype(str),
        "donor": pool_ids.astype(str),
        "celltype": cov_idx[ct_col].astype(str),
        "lib_size": lib_sizes,
    })
    if sex_col:
        expr["sex"] = cov_idx[sex_col].astype(str)
    for g in sorted(matched_rows.keys()):
        expr[g] = np.log1p(matched_rows[g] * scale)

    is_ad = expr["cond"].str.upper().str.contains("AD") & ~expr["cond"].str.upper().str.contains("CT")
    expr["is_ad"] = is_ad.astype(int)

    # Save single-cell panel for microglia and astrocytes (compact CSV)
    mg_as = expr[expr["celltype"].str.lower().isin(["mg", "astro", "microglia", "astrocyte", "astrocytes"])].copy()
    mg_as.to_csv(DATA / "gse138852_microglia_astrocyte_cells.csv", index=False, float_format="%.4f")

    # Compute comprehensive cell-type + pseudobulk donor-level stats
    celltype_counts = {}
    gene_stats: Dict[str, Dict[str, object]] = {}
    for ct, grp in expr.groupby("celltype"):
        g_ad = grp[grp["is_ad"] == 1]
        g_ct = grp[grp["is_ad"] == 0]
        celltype_counts[ct] = {
            "n_total": int(len(grp)),
            "n_ad": int(len(g_ad)),
            "n_ctrl": int(len(g_ct)),
            "frac_ad": float(len(g_ad) / max((expr["is_ad"] == 1).sum(), 1)),
            "frac_ctrl": float(len(g_ct) / max((expr["is_ad"] == 0).sum(), 1)),
        }
        # Donor pseudobulk inside this cell type (keep donors with >= 5 cells of this type)
        pb = grp.groupby(["donor", "is_ad"])[sorted(matched_rows.keys())].mean().reset_index()
        pb_cnt = grp.groupby(["donor", "is_ad"]).size().reset_index(name="n")
        pb = pb.merge(pb_cnt, on=["donor", "is_ad"])
        pb = pb[pb["n"] >= 5]
        pb_ad = pb[pb["is_ad"] == 1]
        pb_ct = pb[pb["is_ad"] == 0]

        ct_g: Dict[str, object] = {}
        for g in sorted(matched_rows.keys()):
            xa = g_ad[g].to_numpy()
            xc = g_ct[g].to_numpy()
            if len(xa) < 5 or len(xc) < 5:
                continue
            sd_pool = math.sqrt(0.5 * (float(np.var(xa, ddof=1)) + float(np.var(xc, ddof=1))))
            d_sc = float((xa.mean() - xc.mean()) / sd_pool) if sd_pool > 1e-12 else 0.0
            try:
                _, p_mw = stats.mannwhitneyu(xa, xc, alternative="two-sided")
            except Exception:
                p_mw = 1.0
            # Pseudobulk Welch t
            pb_d = None
            pb_p = None
            if len(pb_ad) >= 3 and len(pb_ct) >= 3:
                ya = pb_ad[g].to_numpy()
                yc = pb_ct[g].to_numpy()
                spb = math.sqrt(0.5 * (float(np.var(ya, ddof=1)) + float(np.var(yc, ddof=1))))
                pb_d = float((ya.mean() - yc.mean()) / spb) if spb > 1e-12 else 0.0
                if spb > 1e-12:
                    _, pb_p = stats.ttest_ind(ya, yc, equal_var=False)
                    pb_p = float(pb_p) if math.isfinite(float(pb_p)) else 1.0
                else:
                    pb_p = 1.0
            ct_g[g] = {
                "mean_ad": float(xa.mean()),
                "mean_ctrl": float(xc.mean()),
                "diff": float(xa.mean() - xc.mean()),
                "pct_expr_ad": float((xa > 0).mean() * 100.0),
                "pct_expr_ctrl": float((xc > 0).mean() * 100.0),
                "d_singlecell": d_sc,
                "p_singlecell_mw": float(p_mw),
                "pb_n_ad_donors": int(len(pb_ad)),
                "pb_n_ctrl_donors": int(len(pb_ct)),
                "pb_d": pb_d,
                "pb_p": pb_p,
            }
        gene_stats[ct] = ct_g

    donor_summary = (
        expr.groupby(["donor", "is_ad"])
        .size()
        .reset_index(name="n_cells")
        .to_dict(orient="records")
    )
    # Exact sex x donor summary if available
    if "sex" in expr.columns:
        donor_sex = expr.groupby(["donor", "is_ad", "sex"]).size().reset_index(name="n_cells").to_dict(orient="records")
    else:
        donor_sex = []

    out = {
        "accession": "GSE138852",
        "source": "Grubman et al., Nature Neuroscience 2019 (human entorhinal cortex snRNA-seq)",
        "sha256_covariates_gz": sha_cov,
        "sha256_counts_gz": sha_cnt,
        "n_genes_total": n_genes_total,
        "n_cells_total": int(len(cell_cols)),
        "n_ad_cells": int((expr["is_ad"] == 1).sum()),
        "n_ctrl_cells": int((expr["is_ad"] == 0).sum()),
        "n_donors_total": int(expr["donor"].nunique()),
        "n_panel_requested": len(PANEL_GENES),
        "n_panel_matched": len(matched_rows),
        "matched_genes": sorted(matched_rows.keys()),
        "missing_genes": sorted(set(PANEL_GENES) - set(matched_rows.keys())),
        "donor_summary": donor_summary,
        "donor_sex": donor_sex,
        "celltype_counts": celltype_counts,
        "gene_stats_by_celltype": gene_stats,
    }
    (DATA / "gse138852_celltype_stats.json").write_text(json.dumps(out, indent=2) + "\n")
    shutil.rmtree(tmp, ignore_errors=True)
    return out


def fetch_chembl_panel() -> Dict[str, object]:
    """Query live ChEMBL REST API for real AD mechanistic panel molecules & activities."""
    records = []
    for name, role, target_hint in CHEMBL_PANEL:
        q = urllib.parse.quote(name)
        url = f"https://www.ebi.ac.uk/chembl/api/data/molecule/search.json?q={q}&limit=3"
        entry = {
            "query_name": name,
            "role": role,
            "target_hint": target_hint,
            "found": False,
        }
        try:
            # Prefer exact pref_name filter, then search fallback
            q_exact = f"https://www.ebi.ac.uk/chembl/api/data/molecule.json?pref_name__iexact={q}&limit=2"
            chosen = None
            try:
                with urllib.request.urlopen(urllib.request.Request(q_exact, headers=UA), timeout=20) as r:
                    mols_ex = json.loads(r.read()).get("molecules", [])
                    if mols_ex:
                        chosen = mols_ex[0]
            except Exception:
                pass
            if chosen is None:
                with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=20) as r:
                    mols = json.loads(r.read()).get("molecules", [])
                for m in mols:
                    if (m.get("pref_name") or "").upper() == name.upper():
                        chosen = m
                        break
                if chosen is None and mols:
                    chosen = mols[0]
            if chosen:
                props = chosen.get("molecule_properties") or {}
                structs = chosen.get("molecule_structures") or {}
                cid = chosen.get("molecule_chembl_id")
                def _f(v):
                    try:
                        return float(v) if v is not None else None
                    except Exception:
                        return None
                entry.update({
                    "found": True,
                    "chembl_id": cid,
                    "pref_name": chosen.get("pref_name") or name,
                    "max_phase": chosen.get("max_phase"),
                    "smiles": structs.get("canonical_smiles"),
                    "mw_freebase": _f(props.get("mw_freebase")),
                    "alogp": _f(props.get("alogp")),
                    "psa": _f(props.get("psa")),
                    "hbd": _f(props.get("hbd")),
                    "hba": _f(props.get("hba")),
                    "cx_most_bpka": _f(props.get("cx_most_bpka")),
                    "cx_most_apka": _f(props.get("cx_most_apka")),
                    "cx_logd": _f(props.get("cx_logd")),
                    "hba_lipinski": _f(props.get("hba_lipinski")),
                    "hbd_lipinski": _f(props.get("hbd_lipinski")),
                    "rtb": _f(props.get("rtb")),
                    "aromatic_rings": _f(props.get("aromatic_rings")),
                    "qed_weighted": _f(props.get("qed_weighted")),
                    "ro5_violations": props.get("num_ro5_violations"),
                    "best_ic50_nm": None,
                    "n_activities_fetched": 0,
                })
                # Query top potency activities (IC50 / EC50 / Ki) in nM
                act_url = (
                    f"https://www.ebi.ac.uk/chembl/api/data/activity.json?"
                    f"molecule_chembl_id={cid}&standard_type__in=IC50,EC50,Ki&standard_units=nM&limit=30"
                )
                try:
                    req2 = urllib.request.Request(act_url, headers=UA)
                    with urllib.request.urlopen(req2, timeout=15) as r2:
                        adata = json.loads(r2.read())
                    vals = []
                    for a in adata.get("activities", []):
                        sv = _f(a.get("standard_value"))
                        if sv is not None and 0.01 <= sv <= 1e6:
                            vals.append((sv, a.get("standard_type"), a.get("target_pref_name")))
                    vals.sort(key=lambda x: x[0])
                    entry["n_activities_fetched"] = len(vals)
                    if vals:
                        entry["best_ic50_nm"] = vals[0][0]
                        entry["best_activity_type"] = vals[0][1]
                        entry["best_activity_target"] = vals[0][2]
                        entry["median_activity_nm"] = float(np.median([x[0] for x in vals]))
                except Exception as e:
                    entry["activity_error"] = str(e)
        except Exception as e:
            entry["error"] = str(e)
        records.append(entry)

    out = {
        "source": "EMBL-EBI ChEMBL REST API (live query)",
        "n_queried": len(CHEMBL_PANEL),
        "n_found": sum(1 for r in records if r["found"]),
        "n_with_props": sum(1 for r in records if r.get("mw_freebase") is not None and r.get("alogp") is not None),
        "molecules": records,
    }
    (DATA / "chembl_ad_panel.json").write_text(json.dumps(out, indent=2) + "\n")
    return out


def main() -> None:
    DATA.mkdir(parents=True, exist_ok=True)
    print("==> Fetching full-length APOE and cryo-EM cross-seeding structures")
    sm = fetch_structures()
    print("   APOE 2L7B models:", sm["apoe"]["2L7B"]["n_nmr_models"], "R61-E255 CA mean:", round(sm["apoe"]["2L7B"]["r61_e255_ca_mean_A"], 2))
    print("   Cryo-EM slabs:", list(sm["cryoem"].keys()))

    print("==> Fetching GSE138852 real human AD snRNA-seq")
    gs = fetch_gse138852()
    print("   Matched genes:", gs["n_panel_matched"], "/", gs["n_panel_requested"], "Cells:", gs["n_cells_total"], "Donors:", gs["n_donors_total"])

    print("==> Querying live ChEMBL REST API panel")
    ch = fetch_chembl_panel()
    print("   Found:", ch["n_found"], "/", ch["n_queried"], "with props:", ch["n_with_props"])


if __name__ == "__main__":
    main()
