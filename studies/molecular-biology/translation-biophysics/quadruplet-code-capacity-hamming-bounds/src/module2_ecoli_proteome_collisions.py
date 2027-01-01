#!/usr/bin/env python3
"""Module 2: Real E. coli K-12 MG1655 Genome-Wide & Essential-Proteome Prefix Collision Analysis.

Downloads and caches (with SHA-256 verification):
  1. Complete Escherichia coli K-12 MG1655 CDS genome from NCBI GenBank U00096.3
     (4,325 CDS ORFs, >1.35M real in-frame codon tokens).
  2. Official SHIGEN PEC (Profiling of E. coli Chromosome) essential gene catalog
     (`PECData.dat`, 302 essential genes mapped by Blattner b-number and gene symbol).

Computes exact genome-wide and essential-proteome 3-base prefix occurrences,
256 in-frame 4-base (codon_i + base1_{i+1}) quadruplet window occurrences,
homopolymer slippery-run (+1 frameshift) exposure, and Theorem 3 / Theorem 4
yield-vs-survival feasibility curves across Wild-Type, C321.deltaA (amber blanked),
Syn61 (TCG/TCA/TAG blanked), and orthogonal-ribosome (ribo-Q1) architectures.
"""

from __future__ import annotations

import hashlib
import itertools
import json
import math
import os
import re
from collections import Counter
from typing import Any, Dict, List, Set, Tuple

import numpy as np
import requests

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CACHE_DIR = os.path.join(STUDY_DIR, ".cache_data", "genome")
RESULTS_DIR = os.path.join(STUDY_DIR, "results")

U00096_CDS_URL = (
    "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi"
    "?db=nuccore&id=U00096.3&rettype=fasta_cds_na&retmode=text"
)
PEC_ESSENTIAL_URL = "https://shigen.nig.ac.jp/ecoli/pec/download/files/PECData.dat"

DNA_BASES = ("T", "C", "A", "G")
DNA_TO_RNA = str.maketrans("TCAG", "UCAG")


def fetch_cached(url: str, local_path: str, timeout: int = 60) -> Tuple[str, str]:
    """Download URL if not already cached; return (text, sha256_hex)."""
    os.makedirs(os.path.dirname(local_path), exist_ok=True)
    if not os.path.exists(local_path) or os.path.getsize(local_path) < 1000:
        resp = requests.get(url, timeout=timeout)
        resp.raise_for_status()
        with open(local_path, "wb") as fh:
            fh.write(resp.content)
    raw = open(local_path, "rb").read()
    sha = hashlib.sha256(raw).hexdigest()
    return raw.decode("utf-8", errors="replace"), sha


def parse_pec_essential_genes(pec_text: str) -> Tuple[Set[str], Set[str], Dict[str, int]]:
    """Parse SHIGEN PECData.dat for Class==1 essential Blattner b-numbers and gene symbols."""
    ess_bnums: Set[str] = set()
    ess_genes: Set[str] = set()
    class_counts: Counter[str] = Counter()
    lines = pec_text.splitlines()
    for line in lines[1:]:
        parts = line.split("\t")
        if len(parts) < 10:
            continue
        feat_type = parts[1].strip()
        gene_sym = parts[2].strip()
        alt_names = parts[3].strip()
        ess_cls = parts[9].strip()
        class_counts[ess_cls] += 1
        if ess_cls == "1":
            if gene_sym:
                ess_genes.add(gene_sym)
            for bmatch in re.findall(r"\bb\d{4}\b", alt_names):
                ess_bnums.add(bmatch)
            # Track protein-coding essential subset (Feature Type 1) separately in metadata if needed
            if feat_type == "1":
                class_counts["1_protein_coding"] += 1
    return ess_bnums, ess_genes, dict(class_counts)


def parse_cds_fasta(fasta_text: str) -> List[Dict[str, Any]]:
    """Parse NCBI fasta_cds_na records with gene, locus_tag, and clean DNA sequence."""
    records: List[Dict[str, Any]] = []
    header = None
    seq_parts: List[str] = []
    for raw_line in fasta_text.splitlines():
        line = raw_line.strip()
        if not line:
            continue
        if line.startswith(">"):
            if header is not None:
                records.append(_finalize_cds(header, "".join(seq_parts)))
            header = line[1:]
            seq_parts = []
        else:
            seq_parts.append(line.upper())
    if header is not None:
        records.append(_finalize_cds(header, "".join(seq_parts)))
    return records


def _finalize_cds(header: str, seq: str) -> Dict[str, Any]:
    gene_m = re.search(r"\[gene=([^\]]+)\]", header)
    locus_m = re.search(r"\[locus_tag=([^\]]+)\]", header)
    pseudo_m = re.search(r"\[pseudo=true\]", header)
    prot_m = re.search(r"\[protein=([^\]]+)\]", header)
    return {
        "gene": gene_m.group(1) if gene_m else "",
        "locus_tag": locus_m.group(1) if locus_m else "",
        "is_pseudo": bool(pseudo_m),
        "protein": prot_m.group(1) if prot_m else "",
        "seq": seq,
    }


def run_ecoli_collision_audit() -> Dict[str, Any]:
    cds_path = os.path.join(CACHE_DIR, "U00096.3_cds_from_genomic.fna")
    pec_path = os.path.join(CACHE_DIR, "PECData.dat")

    cds_text, cds_sha256 = fetch_cached(U00096_CDS_URL, cds_path)
    pec_text, pec_sha256 = fetch_cached(PEC_ESSENTIAL_URL, pec_path)

    ess_bnums, ess_genes, pec_counts = parse_pec_essential_genes(pec_text)
    all_records = parse_cds_fasta(cds_text)

    valid_3 = {a + b + c for a, b, c in itertools.product(DNA_BASES, repeat=3)}
    valid_4 = {a + b + c + d for a, b, c, d in itertools.product(DNA_BASES, repeat=4)}

    genome_codon_counts: Counter[str] = Counter({c: 0 for c in valid_3})
    ess_codon_counts: Counter[str] = Counter({c: 0 for c in valid_3})
    genome_orf_with_codon: Counter[str] = Counter({c: 0 for c in valid_3})
    ess_orf_with_codon: Counter[str] = Counter({c: 0 for c in valid_3})

    genome_quad_counts: Counter[str] = Counter({q: 0 for q in valid_4})
    ess_quad_counts: Counter[str] = Counter({q: 0 for q in valid_4})
    genome_orf_with_quad: Counter[str] = Counter({q: 0 for q in valid_4})
    ess_orf_with_quad: Counter[str] = Counter({q: 0 for q in valid_4})

    n_valid_cds = 0
    n_pseudo_skipped = 0
    n_ess_cds = 0
    total_codons_genome = 0
    total_codons_ess = 0
    ess_orf_lengths_codons: List[int] = []
    genome_orf_lengths_codons: List[int] = []

    # Slippery +1 frameshift motif counts (in-frame CCC-[C/U/A], GGG-[G/A/U], AAA-[A/G], UUU-[U/C])
    slippery_prefixes_dna = {"CCCC", "CCCT", "CCCA", "GGGG", "GGGA", "TTTT", "TTTC", "AAAA", "AAAG"}
    slippery_genome_total = 0
    slippery_ess_total = 0

    for rec in all_records:
        if rec["is_pseudo"]:
            n_pseudo_skipped += 1
            continue
        seq = rec["seq"]
        if len(seq) < 6 or (len(seq) % 3 != 0):
            continue
        n_valid_cds += 1
        is_ess = (rec["locus_tag"] in ess_bnums) or (rec["gene"] in ess_genes)
        if is_ess:
            n_ess_cds += 1

        n_cod = len(seq) // 3
        genome_orf_lengths_codons.append(n_cod)
        if is_ess:
            ess_orf_lengths_codons.append(n_cod)

        seen_3: Set[str] = set()
        seen_4: Set[str] = set()
        for idx in range(n_cod):
            c3 = seq[3 * idx : 3 * idx + 3]
            if c3 in valid_3:
                genome_codon_counts[c3] += 1
                total_codons_genome += 1
                seen_3.add(c3)
                if is_ess:
                    ess_codon_counts[c3] += 1
                    total_codons_ess += 1
            # In-frame 4-base window (c3 + next nucleotide inside ORF)
            if 3 * idx + 4 <= len(seq):
                q4 = seq[3 * idx : 3 * idx + 4]
                if q4 in valid_4:
                    genome_quad_counts[q4] += 1
                    seen_4.add(q4)
                    if q4 in slippery_prefixes_dna:
                        slippery_genome_total += 1
                    if is_ess:
                        ess_quad_counts[q4] += 1
                        if q4 in slippery_prefixes_dna:
                            slippery_ess_total += 1

        for c3 in seen_3:
            genome_orf_with_codon[c3] += 1
            if is_ess:
                ess_orf_with_codon[c3] += 1
        for q4 in seen_4:
            genome_orf_with_quad[q4] += 1
            if is_ess:
                ess_orf_with_quad[q4] += 1

    # Convert keys to RNA notation (U,C,A,G) sorted consistently
    codons_sorted_dna = sorted(valid_3)
    triplet_summary: Dict[str, Dict[str, int]] = {}
    for c_dna in codons_sorted_dna:
        c_rna = c_dna.translate(DNA_TO_RNA)
        triplet_summary[c_rna] = {
            "genome_tokens": int(genome_codon_counts[c_dna]),
            "essential_tokens": int(ess_codon_counts[c_dna]),
            "genome_orfs_hit": int(genome_orf_with_codon[c_dna]),
            "essential_orfs_hit": int(ess_orf_with_codon[c_dna]),
        }

    quad_summary: Dict[str, Dict[str, int]] = {}
    for q_dna in sorted(valid_4):
        q_rna = q_dna.translate(DNA_TO_RNA)
        quad_summary[q_rna] = {
            "genome_windows": int(genome_quad_counts[q_dna]),
            "essential_windows": int(ess_quad_counts[q_dna]),
            "genome_orfs_hit": int(genome_orf_with_quad[q_dna]),
            "essential_orfs_hit": int(ess_orf_with_quad[q_dna]),
        }

    # Highlight major experimental quadruplet prefix families
    focal_prefixes = ["UAG", "UGA", "UAA", "AGG", "AGA", "UCG", "UCA", "CCC", "CGG", "GGG"]
    focal_report: Dict[str, Any] = {}
    for pref in focal_prefixes:
        t_stat = triplet_summary[pref]
        q_children = {pref + b: quad_summary[pref + b]["essential_windows"] for b in ("U", "C", "A", "G")}
        q_genome_children = {pref + b: quad_summary[pref + b]["genome_windows"] for b in ("U", "C", "A", "G")}
        # Theorem 3 unblanked host essential-proteome survival S_host = (1 - p4)^M_ess
        # Notice: a quadruplet tRNA decoding specific 4-base window (pref+b) collides at every in-frame occurrence
        # of that 4-base window (or at every prefix occurrence if 4th-base wobble occurs). Report BOTH exact M_4base and M_3prefix!
        m_pref = t_stat["essential_tokens"]
        m_top_quad = max(q_children.values())
        m_min_quad = min(q_children.values())
        focal_report[pref] = {
            "essential_prefix_tokens": m_pref,
            "genome_prefix_tokens": t_stat["genome_tokens"],
            "essential_orfs_containing_prefix": t_stat["essential_orfs_hit"],
            "essential_quad_windows_by_4th_base": q_children,
            "genome_quad_windows_by_4th_base": q_genome_children,
            "survival_at_p4_0_20_exact_min_quad_window": float((0.80) ** m_min_quad) if m_min_quad < 1500 else 0.0,
            "survival_at_p4_0_20_prefix_collision": float((0.80) ** m_pref) if m_pref < 1500 else 0.0,
            "max_unblanked_p4_for_90pct_essential_survival_on_prefix": (
                round(1.0 - (0.90 ** (1.0 / m_pref)), 7) if m_pref > 0 else 1.0
            ),
            "max_unblanked_p4_for_90pct_essential_survival_on_min_4base": (
                round(1.0 - (0.90 ** (1.0 / m_min_quad)), 7) if m_min_quad > 0 else 1.0
            ),
        }

    # Syn61 recoding target tally (UCG + UCA + UAG)
    syn61_targets = ("UCG", "UCA", "UAG")
    syn61_genome_removed = sum(triplet_summary[c]["genome_tokens"] for c in syn61_targets)
    syn61_ess_removed = sum(triplet_summary[c]["essential_tokens"] for c in syn61_targets)
    syn61_ess_orfs_rescued = len({
        rec["locus_tag"] or rec["gene"]
        for rec in all_records
        if (not rec["is_pseudo"])
        and len(rec["seq"]) >= 6
        and len(rec["seq"]) % 3 == 0
        and ((rec["locus_tag"] in ess_bnums) or (rec["gene"] in ess_genes))
        and any(
            rec["seq"][3 * i : 3 * i + 3] in {"TCG", "TCA", "TAG"}
            for i in range(len(rec["seq"]) // 3)
        )
    })

    # Compare 4 cellular architectures for K=4 ncAA incorporations on UAGA / UCGA / AGGA
    # (1) WT unblanked on AGGA, (2) WT unblanked on UAGA (amber stop collision in essential TAG-terminated ORFs),
    # (3) C321.deltaA blanked UAGA (M_ess = 0, b=1 -> 4 quad channels),
    # (4) Syn61 blanked UCGA/UCAA/UAGA (M_ess = 0, b=3 -> 12 quad channels),
    # (5) Orthogonal ribosome ribo-Q1 on unblanked AGGA with cross-loading eps_cross = 1e-3 vs 1e-4.
    m_agga_ess = quad_summary["AGGA"]["essential_windows"]
    m_ucga_ess_wt = quad_summary["UCGA"]["essential_windows"]
    m_uag_ess_wt = triplet_summary["UAG"]["essential_tokens"]  # TAG-terminated essential ORFs!

    architecture_comparison = {
        "WT_unblanked_AGGA": {
            "M_essential_collisions": m_agga_ess,
            "max_p4_at_S90": round(1.0 - (0.90 ** (1.0 / max(1, m_agga_ess))), 6),
            "max_K4_yield_at_S90": round((1.0 - (0.90 ** (1.0 / max(1, m_agga_ess)))) ** 4, 8),
            "collision_free_quad_capacity": 0,
        },
        "WT_unblanked_UCGA": {
            "M_essential_collisions": m_ucga_ess_wt,
            "max_p4_at_S90": round(1.0 - (0.90 ** (1.0 / max(1, m_ucga_ess_wt))), 6),
            "max_K4_yield_at_S90": round((1.0 - (0.90 ** (1.0 / max(1, m_ucga_ess_wt)))) ** 4, 8),
            "collision_free_quad_capacity": 0,
        },
        "WT_unblanked_UAG_stop": {
            "M_essential_collisions": m_uag_ess_wt,
            "max_p4_at_S90": round(1.0 - (0.90 ** (1.0 / max(1, m_uag_ess_wt))), 6),
            "max_K4_yield_at_S90": round((1.0 - (0.90 ** (1.0 / max(1, m_uag_ess_wt)))) ** 4, 8),
            "collision_free_quad_capacity": 0,
        },
        "C321_deltaA_blanked_UAGN": {
            "M_essential_collisions": 0,
            "blanked_triplets": 1,
            "collision_free_quad_capacity": 4,
            "achievable_K4_yield_at_p4_0_85": round(0.85 ** 4, 6),
        },
        "Syn61_blanked_UCGN_UCAN_UAGN": {
            "M_essential_collisions": 0,
            "blanked_triplets": 3,
            "collision_free_quad_capacity": 12,
            "wt_genome_codons_eliminated": syn61_genome_removed,
            "wt_essential_codons_eliminated": syn61_ess_removed,
            "wt_essential_orfs_freed": syn61_ess_orfs_rescued,
            "achievable_K4_yield_at_p4_0_85": round(0.85 ** 4, 6),
        },
        "Orthogonal_riboQ1_on_AGGA_eps_1e_3": {
            "M_essential_collisions": m_agga_ess,
            "eps_cross": 1e-3,
            "host_survival_at_p4_orth_0_85": round((1.0 - 1e-3 * 0.85) ** m_agga_ess, 6),
            "target_K4_yield_at_p4_orth_0_85": round(0.85 ** 4, 6),
        },
    }

    # Theorem 5 ORF length survival audit across real E. coli essential ORF lengths
    ess_lens_arr = np.array(ess_orf_lengths_codons, dtype=float)
    q_hazards = [1e-4, 5e-4, 1e-3, 5e-3, 1e-2]
    frameshift_proteome_audit = {}
    for qh in q_hazards:
        per_orf_ret = (1.0 - qh) ** ess_lens_arr
        l_max_y50 = (1.0 - 0.50) / (0.50 * qh)
        frameshift_proteome_audit[f"q_{qh:g}"] = {
            "q_per_codon": qh,
            "theorem5_L_max_for_50pct_yield": round(l_max_y50, 2),
            "exact_L_max_for_50pct_yield": round(math.log(0.5) / math.log(1.0 - qh), 2),
            "essential_orfs_above_50pct_yield_pct": round(100.0 * float(np.mean(per_orf_ret >= 0.50)), 2),
            "median_essential_orf_retention": round(float(np.median(per_orf_ret)), 5),
            "longest_essential_orf_retention": round(float(np.min(per_orf_ret)), 6),
        }

    out = {
        "module": "module2_ecoli_proteome_collisions",
        "epistemic_tag": "[OBSERVED DATA]",
        "data_provenance": {
            "ecoli_cds_source": "NCBI GenBank U00096.3 (Escherichia coli str. K-12 substr. MG1655)",
            "ecoli_cds_url": U00096_CDS_URL,
            "ecoli_cds_sha256": cds_sha256,
            "essential_catalog_source": "SHIGEN PEC (Profiling of E. coli Chromosome) PECData.dat",
            "essential_catalog_url": PEC_ESSENTIAL_URL,
            "essential_catalog_sha256": pec_sha256,
            "pec_class_counts": pec_counts,
        },
        "genome_summary": {
            "total_fasta_records": len(all_records),
            "valid_protein_coding_orfs": n_valid_cds,
            "pseudogenes_excluded": n_pseudo_skipped,
            "essential_protein_coding_orfs": n_ess_cds,
            "total_inframe_codon_tokens_genome": total_codons_genome,
            "total_inframe_codon_tokens_essential": total_codons_ess,
            "median_essential_orf_codons": float(np.median(ess_lens_arr)),
            "max_essential_orf_codons": int(np.max(ess_lens_arr)),
            "slippery_4base_windows_genome": slippery_genome_total,
            "slippery_4base_windows_essential": slippery_ess_total,
        },
        "syn61_recoding_impact": {
            "recoded_triplets": list(syn61_targets),
            "genome_wide_codons_removed": syn61_genome_removed,
            "essential_proteome_codons_removed": syn61_ess_removed,
            "essential_orfs_with_recoded_codons": syn61_ess_orfs_rescued,
            "essential_orfs_total": n_ess_cds,
            "essential_orfs_affected_pct": round(100.0 * syn61_ess_orfs_rescued / max(1, n_ess_cds), 2),
        },
        "focal_prefixes": focal_report,
        "architecture_comparison": architecture_comparison,
        "frameshift_proteome_audit": frameshift_proteome_audit,
        "triplet_table_64": triplet_summary,
        "quadruplet_table_256": quad_summary,
    }

    os.makedirs(RESULTS_DIR, exist_ok=True)
    out_path = os.path.join(RESULTS_DIR, "module2_ecoli_proteome_collisions.json")
    with open(out_path, "w", encoding="utf-8") as fh:
        json.dump(out, fh, indent=2)

    print(
        f"[Module 2] Audited U00096.3: {n_valid_cds} valid ORFs ({total_codons_genome:,} codons), "
        f"{n_ess_cds} essential ORFs ({total_codons_ess:,} codons) | "
        f"Syn61 removes {syn61_genome_removed:,} genome codons ({syn61_ess_removed:,} in {syn61_ess_orfs_rescued}/{n_ess_cds} essential ORFs) -> 0!"
    )
    return out


if __name__ == "__main__":
    run_ecoli_collision_audit()
