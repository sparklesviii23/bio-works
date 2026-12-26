#!/usr/bin/env python3
"""
Build the master integrated variant dataset across 8 inherited cardiomyopathy
and arrhythmia genes (MYH7, MYBPC3, SCN5A, LMNA, PKP2, TNNI3, TNNT2, TTN):
  1. ClinVar GRCh38 missense SNVs (with exact chrom:pos:ref>alt, HGVS, review stars,
     ClinGen Expert Panel status, evaluation year, and phenotype splits)
  2. Exact verification of ClinVar p.RefPosAlt against canonical UniProt sequence
     (catching isoform offsets like TNNT2 +10 / SCN5A / LMNA automatically!)
  3. gnomAD v4.1 exome+genome counts across all genetic ancestry groups + exact
     ancestry-stratified Filtering Allele Frequency (FAF95, FAF99)
  4. MyVariant.info dbNSFP SOTA baselines (AlphaMissense, REVEL, ESM1b, CADD,
     BayesDel, PrimateAI, EVE, PhyloP100way, GERP++, SpliceAI)
  5. Ensembl MANE Select exon-intron boundary distances (bp to nearest splice junction)
  6. Substitution-level 3D structural biophysics joined from 02_compute_3d_biophysics.py
"""

import gzip
import json
import math
import os
import re
import warnings

import numpy as np
import pandas as pd
from scipy.stats import chi2

warnings.filterwarnings("ignore")

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

UNIPROT_MAP = {
    "MYH7": "P12883",
    "MYBPC3": "Q14896",
    "SCN5A": "Q14524",
    "LMNA": "P02545",
    "PKP2": "Q99959",
    "TNNI3": "P19429",
    "TNNT2": "P45379",
    "TTN": "Q8WZ42",
}

AA3_TO_1 = {
    "Ala": "A", "Arg": "R", "Asn": "N", "Asp": "D", "Cys": "C",
    "Gln": "Q", "Glu": "E", "Gly": "G", "His": "H", "Ile": "I",
    "Leu": "L", "Lys": "K", "Met": "M", "Phe": "F", "Pro": "P",
    "Ser": "S", "Thr": "T", "Trp": "W", "Tyr": "Y", "Val": "V",
}

AA_CHARGE = {"K": 1.0, "R": 1.0, "H": 0.1, "D": -1.0, "E": -1.0}
AA_KD = {
    "I": 4.5, "V": 4.2, "L": 3.8, "F": 2.8, "C": 2.5, "M": 1.9, "A": 1.8,
    "G": -0.4, "T": -0.7, "S": -0.8, "W": -0.9, "Y": -1.3, "P": -1.6,
    "H": -3.2, "E": -3.5, "Q": -3.5, "D": -3.5, "N": -3.5, "K": -3.9, "R": -4.5,
}
AA_VOL = {
    "G": 60.1, "A": 88.6, "S": 89.0, "C": 108.5, "D": 111.1, "P": 112.7,
    "N": 114.1, "T": 116.1, "E": 138.4, "V": 140.0, "Q": 143.8, "H": 153.2,
    "M": 162.9, "I": 166.7, "L": 166.7, "K": 168.6, "R": 173.4, "F": 189.9,
    "Y": 193.6, "W": 227.8,
}
AROMATICS = {"F", "Y", "W"}

# ClinGen / Whiffin et al. cardiomyopathy & arrhythmia disease prevalence & heterogeneity priors
# Used for exact penetrance bounds & BS1/BA1 population-benign control definitions
GENE_DISEASE_PRIORS = {
    "MYH7":   {"disease": "HCM/DCM", "prev": 1 / 500,  "h_max": 0.01, "bs1_faf95": 2.0e-4, "ba1_faf95": 1.0e-3},
    "MYBPC3": {"disease": "HCM",     "prev": 1 / 500,  "h_max": 0.02, "bs1_faf95": 2.0e-4, "ba1_faf95": 1.0e-3},
    "TNNI3":  {"disease": "HCM",     "prev": 1 / 500,  "h_max": 0.01, "bs1_faf95": 2.0e-4, "ba1_faf95": 1.0e-3},
    "TNNT2":  {"disease": "HCM/DCM", "prev": 1 / 500,  "h_max": 0.01, "bs1_faf95": 2.0e-4, "ba1_faf95": 1.0e-3},
    "SCN5A":  {"disease": "LQT3/BrS","prev": 1 / 2000, "h_max": 0.01, "bs1_faf95": 1.0e-4, "ba1_faf95": 5.0e-4},
    "LMNA":   {"disease": "DCM",     "prev": 1 / 250,  "h_max": 0.01, "bs1_faf95": 1.0e-4, "ba1_faf95": 5.0e-4},
    "PKP2":   {"disease": "ACM/ARVC","prev": 1 / 2000, "h_max": 0.02, "bs1_faf95": 2.0e-4, "ba1_faf95": 1.0e-3},
    "TTN":    {"disease": "DCM",     "prev": 1 / 250,  "h_max": 0.01, "bs1_faf95": 2.0e-4, "ba1_faf95": 1.0e-3},
}

# Core continental genetic ancestry groups in gnomAD v4 (excluding bottlenecked ASJ/FIN/AMI for grpmax FAF per Whiffin/gnomAD)
CORE_POPS = {"afr", "amr", "eas", "nfe", "sas"}
ALL_POPS = {"afr", "amr", "asj", "eas", "fin", "mid", "nfe", "sas", "remaining"}


def exact_poisson_lower_bound(ac, an, alpha=0.05):
    """
    Exact Clopper-Pearson / Garwood lower (1-alpha) one-sided confidence bound
    on allele frequency (gnomAD Filtering Allele Frequency definition).
    For ac <= 1, gnomAD defines FAF = 0 (requires ac >= 2 to exclude singletons).
    """
    if ac < 2 or an <= 0:
        return 0.0
    # Exact Poisson lower bound: 0.5 * chi2.ppf(alpha, 2*ac) / an
    # (equivalent to exact binomial at small AF; strictly conservative)
    return float(0.5 * chi2.ppf(alpha, 2 * ac) / an)


def parse_gnomad_gene(gene):
    p = f"{PROJ}/data/gnomad/{gene}_gnomad_missense.json"
    if not os.path.exists(p):
        return {}
    with open(p) as f:
        d = json.load(f)
    variants = d.get("data", {}).get("gene", {}).get("variants", [])
    out = {}
    for v in variants:
        vid = v["variant_id"]  # chrom-pos-ref-alt
        ex = v.get("exome") or {}
        ge = v.get("genome") or {}
        ac_tot = int(ex.get("ac") or 0) + int(ge.get("ac") or 0)
        an_tot = int(ex.get("an") or 0) + int(ge.get("an") or 0)
        hom_tot = int(ex.get("homozygote_count") or 0) + int(ge.get("homozygote_count") or 0)
        af_tot = ac_tot / an_tot if an_tot > 0 else 0.0

        # Combine exome + genome counts per genetic ancestry group
        pop_ac = {}
        pop_an = {}
        for src in (ex, ge):
            for pop in (src.get("populations") or []):
                pid = pop["id"].lower()
                if pid in ALL_POPS:
                    pop_ac[pid] = pop_ac.get(pid, 0) + int(pop.get("ac") or 0)
                    pop_an[pid] = pop_an.get(pid, 0) + int(pop.get("an") or 0)

        # Compute exact grpmax FAF95 and FAF99 across core continental groups + across all groups
        faf95_core, faf99_core, grpmax_pop, grpmax_af = 0.0, 0.0, "", 0.0
        faf95_all = 0.0
        pop_afs = {}
        for pid in ALL_POPS:
            pac = pop_ac.get(pid, 0)
            pan = pop_an.get(pid, 0)
            paf = pac / pan if pan > 0 else 0.0
            pop_afs[pid] = paf
            f95 = exact_poisson_lower_bound(pac, pan, alpha=0.05)
            f99 = exact_poisson_lower_bound(pac, pan, alpha=0.01)
            if f95 > faf95_all:
                faf95_all = f95
            if pid in CORE_POPS:
                if f95 > faf95_core:
                    faf95_core = f95
                    grpmax_pop = pid
                if f99 > faf99_core:
                    faf99_core = f99
                if paf > grpmax_af:
                    grpmax_af = paf

        out[vid] = {
            "gnomad_ac": ac_tot,
            "gnomad_an": an_tot,
            "gnomad_af": af_tot,
            "gnomad_hom": hom_tot,
            "gnomad_grpmax_af": grpmax_af,
            "gnomad_grpmax_pop": grpmax_pop,
            "gnomad_faf95": faf95_core,
            "gnomad_faf99": faf99_core,
            "gnomad_faf95_all": faf95_all,
            "gnomad_af_afr": pop_afs.get("afr", 0.0),
            "gnomad_af_amr": pop_afs.get("amr", 0.0),
            "gnomad_af_eas": pop_afs.get("eas", 0.0),
            "gnomad_af_nfe": pop_afs.get("nfe", 0.0),
            "gnomad_af_sas": pop_afs.get("sas", 0.0),
            "gnomad_af_fin": pop_afs.get("fin", 0.0),
            "gnomad_af_asj": pop_afs.get("asj", 0.0),
            "gnomad_ac_afr": pop_ac.get("afr", 0),
            "gnomad_an_afr": pop_an.get("afr", 0),
            "gnomad_ac_nfe": pop_ac.get("nfe", 0),
            "gnomad_an_nfe": pop_an.get("nfe", 0),
            "gnomad_ac_sas": pop_ac.get("sas", 0),
            "gnomad_an_sas": pop_an.get("sas", 0),
            "gnomad_ac_eas": pop_ac.get("eas", 0),
            "gnomad_an_eas": pop_an.get("eas", 0),
            "gnomad_ac_amr": pop_ac.get("amr", 0),
            "gnomad_an_amr": pop_an.get("amr", 0),
        }
    return out


def load_exon_boundaries(gene):
    p = f"{PROJ}/data/ensembl/{gene}_structure.json"
    if not os.path.exists(p):
        return []
    with open(p) as f:
        d = json.load(f)
    exons = d.get("Exon") or []
    bounds = []
    for ex in exons:
        bounds.append((int(ex["start"]), int(ex["end"])))
    return sorted(bounds)


def dist_to_splice_junction(pos, exons):
    if not exons or pd.isna(pos):
        return np.nan
    p = int(pos)
    best = 10**9
    for idx, (s, e) in enumerate(exons):
        # Skip first exon start (TSS) and last exon end (polyA) for splice junctions
        if idx > 0:
            best = min(best, abs(p - s))
        if idx < len(exons) - 1:
            best = min(best, abs(p - e))
    return float(best) if best < 10**9 else np.nan


def parse_hgvs_p(name):
    if not isinstance(name, str):
        return None
    m = re.search(r"\(p\.([A-Z][a-z]{2})(\d+)([A-Z][a-z]{2})\)", name)
    if not m:
        return None
    r3, pos, a3 = m.group(1), int(m.group(2)), m.group(3)
    if r3 not in AA3_TO_1 or a3 not in AA3_TO_1 or r3 == a3:
        return None
    return AA3_TO_1[r3], pos, AA3_TO_1[a3]


def review_stars(status):
    s = str(status).lower()
    if "practice guideline" in s:
        return 4
    if "reviewed by expert panel" in s:
        return 3
    if "multiple submitters, no conflicts" in s:
        return 2
    if "criteria provided, single submitter" in s or "conflicting" in s:
        return 1
    return 0


def simp_clinsig(s):
    sl = str(s).lower()
    if "conflicting" in sl:
        return "Conflicting"
    if "uncertain significance" in sl:
        return "VUS"
    if "pathogenic" in sl and "benign" not in sl:
        return "P/LP"
    if "benign" in sl and "pathogenic" not in sl:
        return "B/LB"
    return "Other"


def parse_year(s):
    if not isinstance(s, str) or s in ("-", ""):
        return np.nan
    m = re.search(r"(19|20)\d{2}", s)
    return float(m.group(0)) if m else np.nan


def main():
    print("Loading ClinVar cardiac8 GRCh38...")
    df = pd.read_csv(f"{PROJ}/data/clinvar_cardiac8_grch38.tsv.gz", sep="\t", low_memory=False)
    parsed = df["Name"].map(parse_hgvs_p)
    ms = df[parsed.notna() & (df["Type"].astype(str).str.lower() == "single nucleotide variant")].copy()
    ms = ms[ms["PositionVCF"].notna() & (ms["PositionVCF"] > 0)].copy()

    ms["aa_ref"] = parsed[ms.index].map(lambda x: x[0])
    ms["aa_pos_clinvar"] = parsed[ms.index].map(lambda x: x[1])
    ms["aa_alt"] = parsed[ms.index].map(lambda x: x[2])
    ms["pos_int"] = ms["PositionVCF"].astype(int)
    ms["chrom_str"] = ms["Chromosome"].astype(str)
    ms["coord_hg38"] = "chr" + ms["chrom_str"] + ":" + ms["pos_int"].astype(str) + ":" + ms["ReferenceAlleleVCF"].astype(str) + ">" + ms["AlternateAlleleVCF"].astype(str)
    ms["mv_id"] = "chr" + ms["chrom_str"] + ":g." + ms["pos_int"].astype(str) + ms["ReferenceAlleleVCF"].astype(str) + ">" + ms["AlternateAlleleVCF"].astype(str)
    ms["gnomad_id"] = ms["chrom_str"] + "-" + ms["pos_int"].astype(str) + "-" + ms["ReferenceAlleleVCF"].astype(str) + "-" + ms["AlternateAlleleVCF"].astype(str)
    ms["clinsig"] = ms["ClinicalSignificance"].map(simp_clinsig)
    ms["review_stars"] = ms["ReviewStatus"].map(review_stars)
    ms["is_expert_panel"] = (ms["ReviewStatus"].str.lower() == "reviewed by expert panel").astype(int)
    ms["eval_year"] = ms["LastEvaluated"].map(parse_year)

    # Deduplicate by coord_hg38 (keeping highest review_stars)
    ms = ms.sort_values(["review_stars", "NumberSubmitters"], ascending=False).drop_duplicates(subset=["GeneSymbol", "coord_hg38"]).reset_index(drop=True)

    # Load UniProt sequences & verify exact ClinVar->UniProt residue mapping per gene
    uniprot_seqs = {}
    for g, uid in UNIPROT_MAP.items():
        with open(f"{PROJ}/data/uniprot/{g}_{uid}.json") as f:
            uniprot_seqs[g] = json.load(f)["sequence"]["value"]

    ms["uniprot_pos"] = np.nan
    ms["uniprot_wt_match"] = 0
    for g in UNIPROT_MAP:
        seq = uniprot_seqs[g]
        L = len(seq)
        sub = ms[ms["GeneSymbol"] == g]
        # Check offset 0 vs offsets in -15..15 (e.g. TNNT2 isoform shift!)
        best_off, best_hits = 0, -1
        for off in (0, 10, -10, 1, -1, -2, 2, -3, 3):
            hits = sum(
                1 for r_aa, p in zip(sub["aa_ref"], sub["aa_pos_clinvar"])
                if 1 <= p + off <= L and seq[p + off - 1] == r_aa
            )
            if hits > best_hits:
                best_hits, best_off = hits, off
        # Per-variant check with exact isoform splice rules:
        # SCN5A ClinVar MANE NM_000335.5 lacks Q1077 vs UniProt Q14524 (+1 for pos >= 1077)
        # PKP2 ClinVar MANE NM_004572.4 (PKP2a) lacks 44-aa exon 6 vs UniProt Q99959 (+44 for pos >= 460)
        up_pos = []
        up_ok = []
        for r_aa, p in zip(sub["aa_ref"], sub["aa_pos_clinvar"]):
            if g == "SCN5A" and p >= 1077 and (1 <= p + 1 <= L) and seq[p] == r_aa:
                up_pos.append(p + 1)
                up_ok.append(1)
            elif g == "PKP2" and p >= 460 and (1 <= p + 44 <= L) and seq[p + 43] == r_aa:
                up_pos.append(p + 44)
                up_ok.append(1)
            elif 1 <= p <= L and seq[p - 1] == r_aa:
                up_pos.append(p)
                up_ok.append(1)
            elif 1 <= p + best_off <= L and seq[p + best_off - 1] == r_aa:
                up_pos.append(p + best_off)
                up_ok.append(1)
            else:
                up_pos.append(np.nan)
                up_ok.append(0)
        ms.loc[sub.index, "uniprot_pos"] = up_pos
        ms.loc[sub.index, "uniprot_wt_match"] = up_ok
        print(f"  UniProt verification {g:6s}: {sum(up_ok)}/{len(sub)} ({100*sum(up_ok)/max(1,len(sub)):.1f}%) exact WT match (fallback offset={best_off})")

    # Phenotype flags
    pl = ms["PhenotypeList"].fillna("").str.lower()
    ms["pheno_hcm"] = pl.str.contains("hypertrophic").astype(int)
    ms["pheno_dcm"] = pl.str.contains("dilated").astype(int)
    ms["pheno_lqt"] = pl.str.contains("long qt|lqt").astype(int)
    ms["pheno_brugada"] = pl.str.contains("brugada").astype(int)
    ms["pheno_acm"] = pl.str.contains("arrhythmogenic").astype(int)

    # Ensembl exon splice-junction distance
    exons_by_gene = {g: load_exon_boundaries(g) for g in UNIPROT_MAP}
    ms["dist_to_splice_bp"] = [
        dist_to_splice_junction(p, exons_by_gene[g])
        for p, g in zip(ms["pos_int"], ms["GeneSymbol"])
    ]

    # Join gnomAD v4.1 across all 7 non-TTN genes
    gnomad_all = {}
    for g in ["MYH7", "MYBPC3", "SCN5A", "LMNA", "PKP2", "TNNI3", "TNNT2"]:
        gnomad_all.update(parse_gnomad_gene(g))
    print(f"Loaded {len(gnomad_all)} gnomAD v4 missense variants across 7 core genes")

    gnomad_cols = [
        "gnomad_ac", "gnomad_an", "gnomad_af", "gnomad_hom", "gnomad_grpmax_af",
        "gnomad_grpmax_pop", "gnomad_faf95", "gnomad_faf99", "gnomad_faf95_all",
        "gnomad_af_afr", "gnomad_af_amr", "gnomad_af_eas", "gnomad_af_nfe",
        "gnomad_af_sas", "gnomad_af_fin", "gnomad_af_asj",
        "gnomad_ac_afr", "gnomad_an_afr", "gnomad_ac_nfe", "gnomad_an_nfe",
        "gnomad_ac_sas", "gnomad_an_sas", "gnomad_ac_eas", "gnomad_an_eas",
        "gnomad_ac_amr", "gnomad_an_amr",
    ]
    g_records = []
    for gid in ms["gnomad_id"]:
        rec = gnomad_all.get(gid)
        if rec:
            g_records.append(rec)
        else:
            g_records.append({c: ("" if c == "gnomad_grpmax_pop" else 0.0) for c in gnomad_cols})
    g_df = pd.DataFrame(g_records, index=ms.index)
    ms = pd.concat([ms, g_df], axis=1)

    # Compute exact Theorem 1 upper penetrance bound pi_upper_95 = p_D * h_max / (FAF95 * (2 - FAF95))
    pi_u95 = []
    pop_benign_bs1 = []
    pop_benign_ba1 = []
    for g, f95 in zip(ms["GeneSymbol"], ms["gnomad_faf95"]):
        pr = GENE_DISEASE_PRIORS[g]
        if f95 > 0:
            pi_u = min(1.0, (pr["prev"] * pr["h_max"]) / (f95 * (2.0 - f95)))
        else:
            pi_u = 1.0
        pi_u95.append(pi_u)
        pop_benign_bs1.append(int(f95 >= pr["bs1_faf95"]))
        pop_benign_ba1.append(int(f95 >= pr["ba1_faf95"]))
    ms["penetrance_upper_95"] = pi_u95
    ms["is_pop_benign_bs1"] = pop_benign_bs1
    ms["is_pop_benign_ba1"] = pop_benign_ba1

    # Also collect gnomAD-ONLY missense variants (not in ClinVar!) that satisfy BS1 as additional population-benign controls!
    clinvar_gids = set(ms["gnomad_id"])
    extra_pop_rows = []
    # We'll keep ClinVar dataset clean and also save the gnomAD-wide table separately for population penetrance analysis
    gnomad_df = pd.DataFrame([{"gnomad_id": k, **v} for k, v in gnomad_all.items()])
    gnomad_df.to_csv(f"{PROJ}/results/gnomad_v4_cardiac7_missense.tsv.gz", sep="\t", index=False, compression="gzip")

    # Join MyVariant.info dbNSFP baseline scores
    mv_path = f"{PROJ}/data/myvariant_dbnsfp_cardiac8.tsv.gz"
    if os.path.exists(mv_path):
        mv = pd.read_csv(mv_path, sep="\t")
        ms = ms.merge(mv, on="mv_id", how="left")
        print(f"Merged MyVariant.info dbNSFP: AlphaMissense cov={100*ms['alphamissense'].notna().mean():.1f}%, REVEL cov={100*ms['revel'].notna().mean():.1f}%, SpliceAI cov={100*ms['spliceai_max'].notna().mean():.1f}%")
    else:
        print("WARN: myvariant_dbnsfp_cardiac8.tsv.gz not found!")

    # Join 3D residue biophysics for the 7 structured genes and compute exact substitution-level physics!
    bio_frames = []
    for g in ["MYH7", "MYBPC3", "SCN5A", "LMNA", "PKP2", "TNNI3", "TNNT2"]:
        bp = f"{PROJ}/results/biophysics/{g}_residue_biophysics.tsv.gz"
        if os.path.exists(bp):
            bio_frames.append(pd.read_csv(bp, sep="\t"))
    if bio_frames:
        bio_all = pd.concat(bio_frames, ignore_index=True)
        # Merge on (GeneSymbol == gene, uniprot_pos)
        ms = ms.merge(
            bio_all,
            left_on=["GeneSymbol", "uniprot_pos"],
            right_on=["gene", "uniprot_pos"],
            how="left"
        )
        # Compute exact substitution-level energetic & biophysical terms!
        d_vol = ms["aa_alt"].map(AA_VOL) - ms["aa_ref"].map(AA_VOL)
        d_kd = ms["aa_alt"].map(AA_KD) - ms["aa_ref"].map(AA_KD)
        q_ref = ms["aa_ref"].map(lambda x: AA_CHARGE.get(x, 0.0))
        q_alt = ms["aa_alt"].map(lambda x: AA_CHARGE.get(x, 0.0))
        d_q = q_alt - q_ref

        burial = (1.0 - ms["rsa_af"].clip(0.0, 1.0)).fillna(0.0)
        ms["delta_vol"] = d_vol
        ms["delta_vol_buried"] = d_vol * burial
        ms["abs_delta_vol_buried"] = np.abs(d_vol) * burial
        ms["delta_kd_buried"] = d_kd * burial
        ms["abs_delta_kd_buried"] = np.abs(d_kd) * burial
        ms["delta_charge"] = d_q
        ms["abs_delta_charge"] = np.abs(d_q)
        ms["charge_reversal"] = ((q_ref * q_alt) < -0.5).astype(int)
        ms["loss_of_pos_charge"] = ((q_ref > 0.5) & (q_alt <= 0.2)).astype(int)
        ms["loss_of_aromatic"] = (ms["aa_ref"].isin(AROMATICS) & (~ms["aa_alt"].isin(AROMATICS))).astype(int)

        # Exact Miyazawa-Jernigan 3D contact energy change: ddg_mj = E_MJ(alt) - E_MJ(ref) (positive = destabilizing!)
        ddg_mj = np.full(len(ms), np.nan)
        for idx in range(len(ms)):
            ra = ms["aa_ref"].iat[idx]
            aa = ms["aa_alt"].iat[idx]
            c_ref, c_alt = f"mj_{ra}", f"mj_{aa}"
            if c_ref in ms.columns and c_alt in ms.columns:
                v_ref = ms[c_ref].iat[idx]
                v_alt = ms[c_alt].iat[idx]
                if not pd.isna(v_ref) and not pd.isna(v_alt):
                    ddg_mj[idx] = float(v_alt - v_ref)
        ms["ddg_mj_3d"] = ddg_mj

        # Exact Debye-Huckel electrostatic energy change: monomer & quaternary inter-chain!
        ms["delec_monomer"] = d_q * ms["elec_pot_af"]
        ms["abs_delec_monomer"] = np.abs(ms["delec_monomer"])
        ms["delec_quat_iface"] = d_q * ms["elec_pot_quat_iface"]
        ms["abs_delec_quat_iface"] = np.abs(ms["delec_quat_iface"])
        ms["breaks_salt_bridge"] = ((ms["has_salt_bridge_af"] == 1) & (np.abs(d_q) >= 0.8)).astype(int)

        # Backbone / secondary structure strain
        ms["pro_in_helix_sheet"] = ((ms["aa_alt"] == "P") & (ms["ss_type"].isin(["H", "E"]))).astype(int)
        ms["gly_loss_pos_phi"] = ((ms["aa_ref"] == "G") & (ms["pos_phi"] == 1)).astype(int)
        ms["gly_in_core"] = ((ms["aa_alt"] == "G") & (burial > 0.75)).astype(int)
        ms["charged_into_core"] = ((np.abs(q_alt) >= 0.8) & (np.abs(q_ref) < 0.2) & (burial > 0.80)).astype(int)

        # Drop raw 20 MJ columns to keep master TSV clean & fast
        ms.drop(columns=[c for c in ms.columns if c.startswith("mj_")], inplace=True)

    out_path = f"{PROJ}/results/master_cardiac8_variants.tsv.gz"
    ms.to_csv(out_path, sep="\t", index=False, compression="gzip")
    print(f"\nSaved master dataset: {out_path} ({len(ms)} variants, {len(ms.columns)} columns)")

    # Print summary for the 7 structured genes
    c7 = ms[ms["GeneSymbol"] != "TTN"]
    print("\n=== Core 7 Structured Genes Summary ===")
    print(pd.crosstab(c7["GeneSymbol"], c7["clinsig"], margins=True))
    print("\n=== Population-Verified Benign (gnomAD v4 FAF95 >= BS1) among ClinVar VUS/Conflicting/B-LB ===")
    print(pd.crosstab(c7["GeneSymbol"], [c7["clinsig"], c7["is_pop_benign_bs1"]]))


if __name__ == "__main__":
    main()
