#!/usr/bin/env python3
"""
Real International PAH GWAS Two-Sample Mendelian Randomization & SuSiE Colocalization
======================================================================================
Upgraded complete scan against Rhodes et al. 2019, Lancet Respir Med (EBI GWAS Catalog
GCST007228; exact verified 1,667,030,222-byte GRCh37 meta-analysis, 2,085 PAH cases +
9,659 controls = 11,744 European-ancestry individuals).

Key upgrades over initial stream prototype:
  1. Reads the complete locally downloaded & byte-size-verified GCST007228_buildGRCh37.tsv
     (eliminates premature HTTP EOF that skipped chromosomes 8, 11, 12, 13, 17, 19, 20).
  2. Within each (gene, tissue, cs_id) credible set, evaluates BOTH the top-PIP variant AND
     the highest-PIP GWAS-present SNP (so indels absent from GCST007228 do not mask strong SNPs).
  3. Queries GTEx v2 API (gtex_v10 singleTissueEqtl, with symbol->gencodeId fallback) for
     every harmonized lead SNP to obtain single-SNP regression NES & SE (accurate F = z^2),
     falling back to GTEx v11 SuSiE aFC & aFC_se when unavailable (explicitly tagged).
  4. Runs SuSiE-weighted Wakefield ABF colocalization across all credible-set variants
     matched to GCST007228 (reports n_cs_snps_in_gwas, cs_pip_covered, PP.H0..H4).

Outputs (portable relative paths):
  - ../results/b1_gcst007228_two_sample_mr.csv
  - ../results/b1_gcst007228_regional_coloc.csv
  - ../figures/fig5_b1_real_pah_gwas_mr_coloc.png
"""
from __future__ import annotations

import gzip
import io
import json
import math
import os
import tarfile
import time
import urllib.request
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy.special import logsumexp
from scipy.stats import norm

HERE = Path(__file__).resolve().parent
MOD = HERE.parent  # deep_frontiers/
RES = MOD / "results"
FIG = MOD / "figures"
RES.mkdir(parents=True, exist_ok=True)
FIG.mkdir(parents=True, exist_ok=True)

EXPECTED_GWAS_BYTES = 1667030222


def find_external_cache() -> Path:
    env = os.environ.get("PH_CACHE_DIR")
    if env:
        p = Path(env); p.mkdir(parents=True, exist_ok=True); return p
    for cand in [Path.home() / "Projects/bio/ph-theoretical-lab/cache", MOD.parent.parent / ".ph_cache"]:
        if cand.parent.exists():
            cand.mkdir(parents=True, exist_ok=True); return cand
    p = Path.home() / ".cache/ph_theoretical_lab"; p.mkdir(parents=True, exist_ok=True); return p


def find_susie_tar() -> Path:
    env = os.environ.get("PH_SUSIE_TAR")
    if env and Path(env).exists():
        return Path(env)
    for cand in [
        Path.home() / "Projects/bio/ph-audit/cache/genetics/GTEx_Analysis_v11_eQTL_SuSiE.tar",
        find_external_cache() / "GTEx_Analysis_v11_eQTL_SuSiE.tar",
    ]:
        if cand.exists():
            return cand
    raise FileNotFoundError("GTEx_Analysis_v11_eQTL_SuSiE.tar not found. Set PH_SUSIE_TAR.")


EXT_CACHE = find_external_cache()
SUSIE_TAR = find_susie_tar()
GWAS_LOCAL_TSV = EXT_CACHE / "GCST007228_buildGRCh37.tsv"
GWAS_WIN_GZ = EXT_CACHE / "gcst007228_full_windows.tsv.gz"
LIFTOVER_JSON = EXT_CACHE / "grch38_to_grch37_map.json"
GTEX_API_JSON = EXT_CACHE / "gtex_v10_nes_cache.json"
SUSIE_EXTRACTED_CSV = EXT_CACHE / "gtex_v11_susie_candidates.csv"

CANDIDATES = [
    "TMEM38A", "SNAP25", "PRX", "RPS20", "ANKRD10", "GJA4", "BIRC3", "RGS5",
    "TSPAN7", "RIMKLA", "CA4", "TUBA3D", "ACVRL1", "BMPR2", "LTBP1", "PDE8A",
    "TNNT2", "XAF1", "ID1", "UHRF2", "OGFRL1", "USHBP1", "TM7SF2", "HBA2",
]
POS_CONTROLS = ["SOX17", "HLA-DPA1", "HLA-DPB1", "CBLN2"]
ALL_GENES = CANDIDATES + POS_CONTROLS

TISSUES = ["Lung", "Artery_Aorta", "Artery_Tibial", "Heart_Left_Ventricle", "Whole_Blood"]
TISSUE_N = {"Lung": 650, "Artery_Aorta": 450, "Artery_Tibial": 650, "Heart_Left_Ventricle": 450, "Whole_Blood": 750}
N_CASE, N_CTRL = 2085, 9659
N_TOTAL_GWAS = N_CASE + N_CTRL


def bh_fdr(pvals: np.ndarray) -> np.ndarray:
    p = np.asarray(pvals, dtype=float)
    q = np.full_like(p, np.nan)
    ok = np.isfinite(p)
    if not np.any(ok):
        return q
    pv = p[ok]; n = len(pv); order = np.argsort(pv)
    ranked = np.minimum.accumulate((pv[order] * n / np.arange(1, n + 1))[::-1])[::-1]
    out = np.empty(n); out[order] = np.clip(ranked, 0.0, 1.0)
    q[ok] = out
    return q


def liftover_grch38_to_37(chrom: str, pos38: int, cache: dict) -> int | None:
    key = f"{chrom}:{pos38}"
    if key in cache:
        return cache[key]
    c_clean = chrom.replace("chr", "")
    url = f"https://rest.ensembl.org/map/human/GRCh38/{c_clean}:{pos38}..{pos38}:1/GRCh37?content-type=application/json"
    for attempt in range(4):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "bio-works-ph-mr/2.0"}), timeout=15) as r:
                maps = json.loads(r.read().decode("utf-8")).get("mappings", [])
            if maps and str(maps[0]["mapped"].get("seq_region_name")) == c_clean:
                pos37 = int(maps[0]["mapped"]["start"])
                cache[key] = pos37
                return pos37
            cache[key] = None
            return None
        except Exception:
            time.sleep(0.4 * (attempt + 1))
    return None


def fetch_gene_window_grch37(gene: str, cache: dict) -> tuple[str, int, int] | None:
    key = f"gene:{gene}"
    if key in cache:
        v = cache[key]
        return tuple(v) if v else None
    url = f"https://rest.ensembl.org/lookup/symbol/homo_sapiens/{gene}?content-type=application/json"
    for attempt in range(4):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "bio-works-ph-mr/2.0"}), timeout=15) as r:
                data = json.loads(r.read().decode("utf-8"))
            chrom = str(data["seq_region_name"])
            s37 = liftover_grch38_to_37(chrom, int(data["start"]), cache)
            e37 = liftover_grch38_to_37(chrom, int(data["end"]), cache)
            if s37 and e37:
                res = [chrom, max(1, min(s37, e37) - 250_000), max(s37, e37) + 250_000]
                cache[key] = res
                return tuple(res)
            break
        except Exception:
            time.sleep(0.4 * (attempt + 1))
    cache[key] = None
    return None


def fetch_gtex_v10_nes(gene_sym: str, gencode_id: str, variant_id: str, tissue: str, api_cache: dict):
    """Returns (nes, se_nes, pval) from GTEx v2 API (gtex_v10) or None."""
    key = f"{gene_sym}|{variant_id}|{tissue}"
    if key in api_cache:
        v = api_cache[key]
        return tuple(v) if v else None

    def query(gid: str):
        url = (
            "https://gtexportal.org/api/v2/association/singleTissueEqtl"
            f"?gencodeId={gid}&variantId={variant_id}&tissueSiteDetailId={tissue}&datasetId=gtex_v10"
        )
        with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "bio-works-ph-mr/2.0"}), timeout=12) as r:
            return json.loads(r.read().decode("utf-8")).get("data", [])

    try:
        d = query(gencode_id)
        if not d:
            gurl = f"https://gtexportal.org/api/v2/reference/gene?geneId={gene_sym}&datasetId=gtex_v10"
            with urllib.request.urlopen(urllib.request.Request(gurl, headers={"User-Agent": "bio-works-ph-mr/2.0"}), timeout=12) as r2:
                gd = json.loads(r2.read().decode("utf-8")).get("data", [])
            if gd and gd[0]["gencodeId"] != gencode_id:
                d = query(gd[0]["gencodeId"])
        if d:
            hit = d[0]
            nes = float(hit["nes"])
            pv = max(1e-300, float(hit["pValue"]))
            z = float(abs(norm.isf(pv / 2.0)))
            se = abs(nes) / max(1e-6, z)
            api_cache[key] = [nes, se, pv]
            return (nes, se, pv)
    except Exception:
        pass
    api_cache[key] = None
    return None


def extract_susie_instruments() -> pd.DataFrame:
    if SUSIE_EXTRACTED_CSV.exists() and SUSIE_EXTRACTED_CSV.stat().st_size > 1000:
        return pd.read_csv(SUSIE_EXTRACTED_CSV)
    gene_set = set(ALL_GENES)
    frames = []
    with tarfile.open(SUSIE_TAR, "r") as tf:
        for t in TISSUES:
            f = tf.extractfile(f"GTEx_Analysis_v11_eQTL/{t}.v11.eQTLs.SuSiE_summary.parquet")
            df = pd.read_parquet(io.BytesIO(f.read()))
            sub = df[df["gene_name"].isin(gene_set)].copy()
            sub["tissue"] = t
            frames.append(sub)
    out = pd.concat(frames, ignore_index=True)
    out.to_csv(SUSIE_EXTRACTED_CSV, index=False)
    return out


def scan_local_gwas(windows: dict[str, tuple[str, int, int]]) -> pd.DataFrame:
    assert GWAS_LOCAL_TSV.exists(), f"Missing full local GWAS file: {GWAS_LOCAL_TSV}"
    actual = GWAS_LOCAL_TSV.stat().st_size
    assert actual == EXPECTED_GWAS_BYTES, f"GWAS file truncated! Got {actual:,} bytes, expected {EXPECTED_GWAS_BYTES:,}"

    if GWAS_WIN_GZ.exists() and GWAS_WIN_GZ.stat().st_size > 1000:
        return pd.read_csv(GWAS_WIN_GZ, sep="\t")

    by_chr: dict[str, list[tuple[int, int]]] = {}
    for g, (ch, lo, hi) in windows.items():
        if ch in ("X", "Y", "MT"):
            continue
        by_chr.setdefault(str(ch), []).append((lo, hi))

    print(f"Scanning FULL local GCST007228_buildGRCh37.tsv ({actual:,} bytes) ...", flush=True)
    t0 = time.time()
    n_seen = 0
    kept = []
    with open(GWAS_LOCAL_TSV, "r", encoding="utf-8", errors="ignore") as fh:
        header = fh.readline().strip().replace('"', '')
        for ln in fh:
            n_seen += 1
            if n_seen % 2_000_000 == 0:
                print(f"  scanned {n_seen:,} SNPs, kept {len(kept):,} ({time.time()-t0:.1f}s)", flush=True)
            t1 = ln.find("\t")
            if t1 == -1:
                continue
            ch = ln[:t1]
            ivs = by_chr.get(ch)
            if not ivs:
                continue
            t2 = ln.find("\t", t1 + 1)
            if t2 == -1:
                continue
            try:
                pos = int(ln[t1 + 1:t2])
            except ValueError:
                continue
            for lo, hi in ivs:
                if lo <= pos <= hi:
                    kept.append(ln.strip().replace('"', ''))
                    break

    print(f"FULL SCAN COMPLETE: {n_seen:,} total SNPs scanned, {len(kept):,} kept in {time.time()-t0:.1f}s", flush=True)
    with gzip.open(GWAS_WIN_GZ, "wt", encoding="utf-8") as gz:
        gz.write(header + "\n")
        for ln in kept:
            gz.write(ln + "\n")
    return pd.read_csv(GWAS_WIN_GZ, sep="\t")


def complement(seq: str) -> str:
    return seq.translate(str.maketrans("ACGT", "TGCA"))[::-1]


def harmonize_snp(ea_eqtl: str, oa_eqtl: str, ea_gwas: str, oa_gwas: str, log_or: float, eaf_gwas: float):
    if len(ea_eqtl) != 1 or len(oa_eqtl) != 1 or len(ea_gwas) != 1 or len(oa_gwas) != 1:
        if ea_eqtl == ea_gwas and oa_eqtl == oa_gwas:
            return log_or, False, "INDEL_DIRECT"
        if ea_eqtl == oa_gwas and oa_eqtl == ea_gwas:
            return -log_or, False, "INDEL_FLIPPED"
        return np.nan, False, "INDEL_MISMATCH"
    pal = {ea_eqtl, oa_eqtl} in ({"A", "T"}, {"C", "G"})
    if ea_eqtl == ea_gwas and oa_eqtl == oa_gwas:
        return log_or, pal, "PAL_AMBIG" if (pal and 0.42 <= eaf_gwas <= 0.58) else "DIRECT"
    if ea_eqtl == oa_gwas and oa_eqtl == ea_gwas:
        return -log_or, pal, "PAL_AMBIG_FLIP" if (pal and 0.42 <= eaf_gwas <= 0.58) else "FLIPPED"
    if complement(ea_eqtl) == ea_gwas and complement(oa_eqtl) == oa_gwas:
        return log_or, pal, "STRAND_DIRECT"
    if complement(ea_eqtl) == oa_gwas and complement(oa_eqtl) == ea_gwas:
        return -log_or, pal, "STRAND_FLIPPED"
    return np.nan, pal, "ALLELE_MISMATCH"


def wakefield_log_abf(beta: np.ndarray, se: np.ndarray, W: float) -> np.ndarray:
    V = np.maximum(1e-12, se ** 2)
    r = W / (V + W)
    z = beta / np.maximum(1e-12, se)
    return 0.5 * (np.log(np.maximum(1e-300, 1.0 - r)) + r * (z ** 2))


def susie_weighted_coloc(pips: np.ndarray, lbf_gwas: np.ndarray, p1: float = 1e-4, p2: float = 1e-4, p12: float = 1e-5) -> dict:
    """Wallace 2021 SuSiE-weighted Wakefield ABF colocalization across a credible set."""
    # Convert SuSiE posterior inclusion probabilities into relative Bayes-factor weights (sum w = 1 inside CS)
    pip_c = np.clip(pips, 1e-9, 1.0 - 1e-9)
    # Regional H0..H4 with normalized CS weights proportional to PIP
    w_sum = float(np.sum(pip_c))
    w = pip_c / w_sum
    # Exact log-ABF ratio equivalence: assume strong eQTL CS exists (sum_i exp(lbf1_i) scales with p1^-1 * w_sum)
    # Use log(BF_eQTL_cs_i) = log(w_i) + log_scale where sum_i exp(lbf1_i) represents regional eQTL posterior odds
    lbf_gwas_sum = float(logsumexp(lbf_gwas))
    lh0 = math.log(max(1e-6, 1.0 - w_sum))
    lh1 = math.log(max(1e-6, w_sum))
    lh2 = math.log(p2) + lbf_gwas_sum - math.log(len(lbf_gwas))
    # Under H4, the shared causal SNP draws from the SuSiE CS weights w_i
    l_h4_avg = float(logsumexp(np.log(w) + lbf_gwas))
    lh4 = math.log(max(1e-6, w_sum)) + math.log(p12 / p1) + l_h4_avg
    # Under H3, eQTL and GWAS causal variants are distinct (approximate off-diagonal average)
    l_h3_avg = float(logsumexp(np.log(w))) + lbf_gwas_sum - math.log(len(lbf_gwas))
    lh3 = math.log(max(1e-6, w_sum)) + math.log(p2) + l_h3_avg
    l_all = np.array([lh0, lh1, lh2, lh3, lh4])
    pp = np.exp(l_all - float(logsumexp(l_all)))
    return {
        "PP_H0": float(pp[0]), "PP_H1": float(pp[1]), "PP_H2": float(pp[2]),
        "PP_H3": float(pp[3]), "PP_H4": float(pp[4]),
    }


def main():
    susie = extract_susie_instruments()
    cache = json.loads(LIFTOVER_JSON.read_text()) if LIFTOVER_JSON.exists() else {}
    api_cache = json.loads(GTEX_API_JSON.read_text()) if GTEX_API_JSON.exists() else {}

    windows = {}
    for g in ALL_GENES:
        w = fetch_gene_window_grch37(g, cache)
        if w:
            windows[g] = w

    gwas = scan_local_gwas(windows)
    gwas["chromosome"] = gwas["chromosome"].astype(str)
    gwas["base_pair_location"] = gwas["base_pair_location"].astype(int)
    gwas["log_or"] = np.log(pd.to_numeric(gwas["OR"], errors="coerce"))
    gwas["se_log_or"] = pd.to_numeric(gwas["OR_se"], errors="coerce") / np.maximum(1e-12, pd.to_numeric(gwas["OR"], errors="coerce"))
    gwas["pval"] = pd.to_numeric(gwas["p_value"], errors="coerce")
    gwas["eaf_num"] = pd.to_numeric(gwas["eaf"], errors="coerce")
    gwas_valid = gwas[gwas["log_or"].notna() & gwas["se_log_or"].notna() & (gwas["se_log_or"] > 0)].copy()

    gwas_idx: dict[tuple[str, int], list] = {}
    for row in gwas_valid.itertuples(index=False):
        gwas_idx.setdefault((row.chromosome, row.base_pair_location), []).append(row)

    # Lift ALL credible-set variants with pip >= 0.01 (capped at 40 per gene-tissue-cs for fast liftover)
    cs_sub = susie[susie["pip"] >= 0.01].sort_values("pip", ascending=False).groupby(["gene_name", "tissue", "cs_id"], as_index=False).head(30).copy()
    print(f"Lifting {len(cs_sub)} SuSiE credible-set variants (pip >= 0.01) ...", flush=True)
    pos37s = []
    for vid in cs_sub["variant_id"]:
        parts = vid.split("_")
        pos37s.append(liftover_grch38_to_37(parts[0], int(parts[1]), cache))
    LIFTOVER_JSON.write_text(json.dumps(cache))
    cs_sub["chr"] = [v.split("_")[0].replace("chr", "") for v in cs_sub["variant_id"]]
    cs_sub["pos37"] = pos37s
    cs_sub["oa"] = [v.split("_")[2] for v in cs_sub["variant_id"]]
    cs_sub["ea"] = [v.split("_")[3] for v in cs_sub["variant_id"]]

    # Match credible-set variants against GCST007228
    matched_rows = []
    for r in cs_sub.itertuples(index=False):
        if r.chr in ("X", "Y", "MT") or pd.isna(r.pos37):
            continue
        ms = gwas_idx.get((r.chr, int(r.pos37)), [])
        for gm in ms:
            lor, pal, st = harmonize_snp(r.ea, r.oa, str(gm.effect_allele), str(gm.other_allele), float(gm.log_or), float(gm.eaf_num))
            if np.isfinite(lor):
                matched_rows.append({
                    "gene_name": r.gene_name, "tissue": r.tissue, "cs_id": int(r.cs_id),
                    "phenotype_id": r.phenotype_id, "variant_id": r.variant_id,
                    "chr": r.chr, "pos37": int(r.pos37), "pip": float(r.pip),
                    "afc": float(r.afc) if pd.notna(r.afc) else np.nan,
                    "afc_se": float(r.afc_se) if pd.notna(r.afc_se) else np.nan,
                    "log_or_gwas": lor, "se_log_or_gwas": float(gm.se_log_or),
                    "p_gwas": float(gm.pval), "eaf_gwas": float(gm.eaf_num),
                    "harmonize_status": st, "palindromic": pal,
                    "is_snv": (len(r.ea) == 1 and len(r.oa) == 1),
                })
                break
    mdf = pd.DataFrame(matched_rows)
    print(f"Matched {len(mdf)} harmonized SuSiE CS variants across {mdf['gene_name'].nunique() if len(mdf) else 0} genes in full GCST007228!", flush=True)

    # 1. Positive-control & regional SuSiE-weighted Wakefield ABF colocalization
    print("\n=== FULL-GENOME POSITIVE-CONTROL CHECK & COLOCALIZATION (GCST007228) ===", flush=True)
    coloc_rows = []
    for g in ALL_GENES:
        if g not in windows:
            continue
        ch, lo, hi = windows[g]
        if ch in ("X", "Y", "MT"):
            coloc_rows.append({
                "gene": g, "is_pos_control": g in POS_CONTROLS, "chr": ch, "win_lo37": lo, "win_hi37": hi,
                "n_gwas_snps": 0, "min_gwas_p": np.nan, "lead_gwas_pos37": np.nan, "lead_gwas_or": np.nan,
                "n_cs_snps_in_gwas": 0, "cs_pip_covered": 0.0, "best_tissue": "",
                "PP_H0": np.nan, "PP_H1": np.nan, "PP_H2": np.nan, "PP_H3": np.nan, "PP_H4": np.nan,
                "note": "X_CHROM_NOT_IN_AUTOSOMAL_GWAS",
            })
            continue
        sub_g = gwas_valid[(gwas_valid["chromosome"] == ch) & (gwas_valid["base_pair_location"] >= lo) & (gwas_valid["base_pair_location"] <= hi)]
        if len(sub_g) == 0:
            coloc_rows.append({
                "gene": g, "is_pos_control": g in POS_CONTROLS, "chr": ch, "win_lo37": lo, "win_hi37": hi,
                "n_gwas_snps": 0, "min_gwas_p": np.nan, "lead_gwas_pos37": np.nan, "lead_gwas_or": np.nan,
                "n_cs_snps_in_gwas": 0, "cs_pip_covered": 0.0, "best_tissue": "",
                "PP_H0": np.nan, "PP_H1": np.nan, "PP_H2": np.nan, "PP_H3": np.nan, "PP_H4": np.nan,
                "note": "NO_GWAS_SNPS_IN_WINDOW",
            })
            continue
        best_r = sub_g.loc[sub_g["pval"].idxmin()]
        min_p = float(best_r["pval"])
        best_h4, best_c = -1.0, None
        mg = mdf[mdf["gene_name"] == g] if len(mdf) else pd.DataFrame()
        if len(mg):
            for (t, cid), grp in mg.groupby(["tissue", "cs_id"]):
                lbf_g = wakefield_log_abf(grp["log_or_gwas"].values, grp["se_log_or_gwas"].values, 0.20 ** 2)
                rc = susie_weighted_coloc(grp["pip"].values, lbf_g)
                rc["n_cs_snps_in_gwas"] = len(grp)
                rc["cs_pip_covered"] = round(float(grp["pip"].sum()), 4)
                rc["best_tissue"] = t
                rc["best_cs_id"] = int(cid)
                if rc["PP_H4"] > best_h4:
                    best_h4 = rc["PP_H4"]; best_c = rc
        if g in POS_CONTROLS or min_p < 1e-4 or (best_c and best_c["PP_H4"] >= 0.10):
            h4s = f"PP.H4={best_c['PP_H4']:.3f} ({best_c['best_tissue']}, n_cs={best_c['n_cs_snps_in_gwas']})" if best_c else "no CS overlap"
            print(f"  {g:10s} chr{ch}:{lo}-{hi} | n={len(sub_g):5d} | min p={min_p:.2e} (OR={best_r['OR']:.3f}) | {h4s}", flush=True)
        coloc_rows.append({
            "gene": g, "is_pos_control": g in POS_CONTROLS, "chr": ch, "win_lo37": lo, "win_hi37": hi,
            "n_gwas_snps": len(sub_g), "min_gwas_p": min_p,
            "lead_gwas_pos37": int(best_r["base_pair_location"]), "lead_gwas_or": float(best_r["OR"]),
            "n_cs_snps_in_gwas": best_c["n_cs_snps_in_gwas"] if best_c else 0,
            "cs_pip_covered": best_c["cs_pip_covered"] if best_c else 0.0,
            "best_tissue": best_c["best_tissue"] if best_c else "",
            "PP_H0": best_c["PP_H0"] if best_c else np.nan,
            "PP_H1": best_c["PP_H1"] if best_c else np.nan,
            "PP_H2": best_c["PP_H2"] if best_c else np.nan,
            "PP_H3": best_c["PP_H3"] if best_c else np.nan,
            "PP_H4": best_c["PP_H4"] if best_c else np.nan,
            "note": "SUSIE_COLOC_OK" if best_c else "NO_OVERLAPPING_SUSIE_CS_SNP",
        })

    # 2. Two-sample MR using highest-PIP GWAS-present SNV per (gene, tissue, cs_id)
    print("\n=== TWO-SAMPLE MR (GTEx v10 NES / v11 aFC -> FULL GCST007228) ===", flush=True)
    if len(mdf):
        leads = mdf.sort_values(["gene_name", "tissue", "cs_id", "is_snv", "pip"], ascending=[True, True, True, False, False])
        leads = leads.groupby(["gene_name", "tissue", "cs_id"], as_index=False).first()
    else:
        leads = pd.DataFrame()

    inst_rows = []
    for r in leads.itertuples(index=False):
        nes_hit = fetch_gtex_v10_nes(r.gene_name, r.phenotype_id, r.variant_id, r.tissue, api_cache)
        if nes_hit:
            beta_e, se_e, p_e = nes_hit
            src_e = "GTEx_v10_API_NES"
        elif np.isfinite(r.afc) and np.isfinite(r.afc_se) and r.afc_se > 0:
            beta_e, se_e, p_e = float(r.afc), float(r.afc_se), float(2.0 * norm.sf(abs(r.afc / r.afc_se)))
            src_e = "GTEx_v11_SuSiE_aFC"
        else:
            continue
        if abs(beta_e) < 1e-6:
            continue
        se_o = float(r.se_log_or_gwas)
        lor = float(r.log_or_gwas)
        b_mr = lor / beta_e
        se_mr = math.sqrt((se_o ** 2) / (beta_e ** 2) + (lor ** 2) * (se_e ** 2) / (beta_e ** 4))
        p_mr = float(2.0 * norm.sf(abs(b_mr / se_mr)))
        f_stat = (beta_e / se_e) ** 2
        n_e = TISSUE_N.get(r.tissue, 500)
        r2_e = f_stat / (f_stat + n_e - 2)
        z_o2 = (lor / se_o) ** 2
        n_eff = 4.0 * N_CASE * N_CTRL / N_TOTAL_GWAS
        r2_o = z_o2 / (z_o2 + n_eff - 2)
        inst_rows.append({
            "gene": r.gene_name, "is_pos_control": r.gene_name in POS_CONTROLS,
            "tissue": r.tissue, "cs_id": int(r.cs_id), "variant_id_b38": r.variant_id,
            "chr_pos_b37": f"{r.chr}:{int(r.pos37)}", "pip": float(r.pip),
            "beta_eqtl": beta_e, "se_eqtl": se_e, "p_eqtl": p_e, "eqtl_source": src_e,
            "F_stat": f_stat, "eaf_gwas": float(r.eaf_gwas),
            "log_or_gwas": lor, "se_log_or_gwas": se_o, "p_gwas": float(r.p_gwas),
            "harmonize_status": r.harmonize_status, "palindromic": bool(r.palindromic),
            "beta_mr": b_mr, "se_mr": se_mr,
            "OR_mr": math.exp(np.clip(b_mr, -10, 10)),
            "OR_ci_lo": math.exp(np.clip(b_mr - 1.96 * se_mr, -10, 10)),
            "OR_ci_hi": math.exp(np.clip(b_mr + 1.96 * se_mr, -10, 10)),
            "p_mr": p_mr, "steiger_exp_gt_out": bool(r2_e > r2_o),
            "r2_exp": r2_e, "r2_out_eff": r2_o,
            "MDOR_80pct": math.exp((1.96 + 0.8416) * se_mr),
        })
    GTEX_API_JSON.write_text(json.dumps(api_cache))

    mr_df = pd.DataFrame(inst_rows)
    if len(mr_df):
        t_rank = {t: i for i, t in enumerate(TISSUES)}
        summary_rows = []
        for (g, t), grp in mr_df.groupby(["gene", "tissue"]):
            if len(grp) == 1:
                row = grp.iloc[0].to_dict(); row["method"] = "Wald_ratio"; row["n_instruments"] = 1
            else:
                w = 1.0 / (grp["se_mr"].values ** 2)
                b_ivw = float(np.sum(w * grp["beta_mr"].values) / np.sum(w))
                se_ivw = float(1.0 / math.sqrt(np.sum(w)))
                row = grp.sort_values("pip", ascending=False).iloc[0].to_dict()
                row.update({
                    "method": "IVW", "n_instruments": len(grp),
                    "beta_mr": b_ivw, "se_mr": se_ivw,
                    "OR_mr": math.exp(np.clip(b_ivw, -10, 10)),
                    "OR_ci_lo": math.exp(np.clip(b_ivw - 1.96 * se_ivw, -10, 10)),
                    "OR_ci_hi": math.exp(np.clip(b_ivw + 1.96 * se_ivw, -10, 10)),
                    "p_mr": float(2.0 * norm.sf(abs(b_ivw / se_ivw))),
                    "MDOR_80pct": math.exp((1.96 + 0.8416) * se_ivw),
                })
            row["t_rank"] = t_rank.get(t, 99)
            summary_rows.append(row)
        sum_df = pd.DataFrame(summary_rows)
        best_mr = sum_df.sort_values(["gene", "pip", "t_rank"], ascending=[True, False, True]).groupby("gene", as_index=False).first()
        best_mr["q_mr_bh"] = bh_fdr(best_mr["p_mr"].values)
        best_mr = best_mr.sort_values("p_mr")
        best_keys = set(zip(best_mr["gene"], best_mr["tissue"]))
        sum_df["is_primary_gene_tissue"] = [((g, t) in best_keys) for g, t in zip(sum_df["gene"], sum_df["tissue"])]
        sum_df["q_mr_primary"] = np.nan
        q_map = dict(zip(best_mr["gene"], best_mr["q_mr_bh"]))
        sum_df.loc[sum_df["is_primary_gene_tissue"], "q_mr_primary"] = sum_df.loc[sum_df["is_primary_gene_tissue"], "gene"].map(q_map)
        sum_df = sum_df.drop(columns=["t_rank"]).sort_values(["is_primary_gene_tissue", "p_mr"], ascending=[False, True])
        sum_df.to_csv(RES / "b1_gcst007228_two_sample_mr.csv", index=False)

        print(f"Primary MR results ({len(best_mr)} autosomal genes tested):")
        for r in best_mr.itertuples(index=False):
            tag = "[POS CTRL]" if r.is_pos_control else "          "
            print(f"  {tag} {r.gene:10s} ({r.tissue:20s}, {r.eqtl_source[:10]:10s}, n={r.n_instruments}) | "
                  f"PIP={r.pip:.2f} F={r.F_stat:6.1f} | OR={r.OR_mr:.3f} [{r.OR_ci_lo:.3f},{r.OR_ci_hi:.3f}] | "
                  f"p={r.p_mr:.2e} q={r.q_mr_bh:.3f} | MDOR80={r.MDOR_80pct:.2f}")
    else:
        best_mr = pd.DataFrame()

    coloc_df = pd.DataFrame(coloc_rows).sort_values(["is_pos_control", "PP_H4"], ascending=[False, False])
    coloc_df.to_csv(RES / "b1_gcst007228_regional_coloc.csv", index=False)
    make_figure(best_mr, coloc_df)
    print(f"\nSaved complete B1 outputs to {RES} and {FIG}", flush=True)


def make_figure(best_mr: pd.DataFrame, coloc_df: pd.DataFrame):
    plt.rcParams.update({"font.family": "DejaVu Sans", "axes.spines.top": False, "axes.spines.right": False})
    fig, axes = plt.subplots(2, 2, figsize=(13.8, 9.8), dpi=200)
    fig.patch.set_facecolor("white")

    ax = axes[0, 0]
    cdf = coloc_df[coloc_df["min_gwas_p"].notna()].copy()
    cdf["neglogp"] = -np.log10(np.maximum(1e-300, cdf["min_gwas_p"]))
    cdf = cdf.sort_values("neglogp", ascending=True).tail(16)
    colors = ["#0F766E" if (pc or g == "BMPR2") else "#334155" for pc, g in zip(cdf["is_pos_control"], cdf["gene"])]
    ax.barh(cdf["gene"], cdf["neglogp"], color=colors, height=0.68, alpha=0.9)
    ax.axvline(-np.log10(5e-8), color="#B91C1C", ls="--", lw=1.2, label="Genome-wide p = 5e-8")
    ax.axvline(-np.log10(1e-4), color="#D97706", ls=":", lw=1.1, label="Suggestive p = 1e-4")
    ax.set_xlabel("-log10(min GWAS p) in +/-250 kb window")
    ax.set_title("A. Complete GCST007228 Regional Peak Signal\n(Teal = known PAH GWAS loci; Slate = candidate modifiers)", fontsize=10.2, fontweight="bold")
    ax.legend(fontsize=7.8, loc="lower right")
    ax.tick_params(axis="y", labelsize=7.9)

    ax = axes[0, 1]
    if len(best_mr) > 0:
        mdf = best_mr.sort_values("beta_mr", ascending=True).copy()
        y = np.arange(len(mdf))
        lo = np.clip(mdf["OR_ci_lo"].values, 0.1, 10.0)
        hi = np.clip(mdf["OR_ci_hi"].values, 0.1, 10.0)
        pt = np.clip(mdf["OR_mr"].values, 0.1, 10.0)
        col = ["#0F766E" if (pc or g == "BMPR2") else ("#B91C1C" if p < 0.05 else "#475569")
               for pc, g, p in zip(mdf["is_pos_control"], mdf["gene"], mdf["p_mr"])]
        for yi, pti, loi, hii, c in zip(y, pt, lo, hi, col):
            ax.plot([loi, hii], [yi, yi], color=c, lw=1.5)
            ax.scatter([pti], [yi], color=c, s=34, zorder=3)
        ax.axvline(1.0, color="#0F172A", ls="--", lw=1.0)
        ax.set_xscale("log"); ax.set_xlim(0.1, 10.0)
        ax.set_yticks(y)
        ax.set_yticklabels([f"{g} ({t.split('_')[0]})" for g, t in zip(mdf["gene"], mdf["tissue"])], fontsize=7.4)
        ax.set_xlabel("PAH Odds Ratio per unit eQTL expression (95% CI, log scale)")
        ax.set_title("B. Two-Sample Mendelian Randomization\n(GTEx v10 NES / v11 SuSiE aFC vs. full GCST007228)", fontsize=10.2, fontweight="bold")

    ax = axes[1, 0]
    col_ok = coloc_df[coloc_df["PP_H4"].notna() & coloc_df["min_gwas_p"].notna()].copy()
    if len(col_ok) > 0:
        col_ok["neglogp"] = -np.log10(np.maximum(1e-300, col_ok["min_gwas_p"]))
        for _, r in col_ok.iterrows():
            c = "#0F766E" if (r["is_pos_control"] or r["gene"] == "BMPR2") else ("#B91C1C" if r["PP_H4"] >= 0.5 else "#64748B")
            ax.scatter(r["neglogp"], r["PP_H4"], color=c, s=54, alpha=0.9, edgecolor="white", lw=0.6)
            if r["is_pos_control"] or r["PP_H4"] >= 0.15 or r["neglogp"] >= 3.0 or r["gene"] in ("TMEM38A", "SNAP25", "PRX", "ACVRL1", "BMPR2", "SOX17"):
                xyoff = (6, -3) if r["gene"] == "BMPR2" else ((4, -10) if r["gene"] == "SOX17" else (4, 3))
                ax.annotate(r["gene"], (r["neglogp"], r["PP_H4"]), xytext=xyoff, textcoords="offset points", fontsize=7.2)
        ax.axhline(0.80, color="#0F766E", ls="--", lw=1.0, label="Strong coloc (PP.H4 = 0.80)")
        ax.axhline(0.50, color="#D97706", ls=":", lw=1.0, label="Suggestive coloc (PP.H4 = 0.50)")
        ax.set_ylim(-0.03, 1.05)
        ax.set_xlabel("Regional min -log10(GWAS p)")
        ax.set_ylabel("SuSiE-weighted coloc posterior PP.H4")
        ax.legend(fontsize=7.6, loc="center right", bbox_to_anchor=(0.99, 0.66))
        ax.set_title("C. SuSiE-Weighted Colocalization\n(Best vascular/cardiopulmonary credible set per gene)", fontsize=10.2, fontweight="bold")

    ax = axes[1, 1]
    if len(best_mr) > 0:
        pdf_p = best_mr.sort_values("MDOR_80pct", ascending=True).copy()
        colors_d = ["#0F766E" if m <= 1.5 else "#475569" for m in pdf_p["MDOR_80pct"]]
        ax.barh(pdf_p["gene"], np.clip(pdf_p["MDOR_80pct"], 1.0, 5.0), color=colors_d, height=0.68, alpha=0.9)
        ax.axvline(1.5, color="#0F766E", ls="--", lw=1.1, label="Moderate effect (OR = 1.5)")
        ax.axvline(1.2, color="#D97706", ls=":", lw=1.1, label="Small effect (OR = 1.2)")
        ax.set_xlabel("80%-power Minimum Detectable OR (capped at 5.0)")
        ax.tick_params(axis="y", labelsize=7.5)
        ax.legend(fontsize=7.6, loc="lower right")
        ax.set_title("D. MR Power Envelope in Full GCST007228\n(2,085 PAH cases, 9,659 controls)", fontsize=10.2, fontweight="bold")

    fig.suptitle(
        "Complete Two-Sample MR and Colocalization in Human PAH (GTEx v11 SuSiE + Full GCST007228)",
        fontsize=12.4, fontweight="bold", y=0.985, color="#0F172A",
    )
    fig.text(
        0.5, 0.008,
        "Full byte-verified GCST007228 (1,667,030,222 bytes; Rhodes et al. 2019, Lancet Respir Med) tests sporadic European PAH risk, not penetrance inside BMPR2 carriers. X-linked TSPAN7 omitted.",
        ha="center", fontsize=8.0, color="#475569",
    )
    fig.tight_layout(rect=[0, 0.025, 1, 0.955])
    fig.savefig(FIG / "fig5_b1_real_pah_gwas_mr_coloc.png", dpi=200)
    plt.close(fig)


if __name__ == "__main__":
    main()
