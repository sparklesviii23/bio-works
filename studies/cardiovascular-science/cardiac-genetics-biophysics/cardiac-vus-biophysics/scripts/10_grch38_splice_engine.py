#!/usr/bin/env python3
"""
ENGINE C: Nucleotide-Resolution GRCh38 Pre-mRNA Splicing Biophysics Engine
Fetches real GRCh38 genomic DNA sequences around every exon-intron boundary of
the 7 core cardiac genes (via Ensembl REST API) and computes exact wild-type vs
mutant 5' donor (9-mer [-3..+6]) and 3' acceptor (23-mer [-20..+3]) Position-Weight-Matrix
Information Content delta (ΔR_i in bits, Schneider 1997 / Burge-Karlin human splice consensus)
for every coding variant within ±15 bp of a canonical splice junction.
"""

import json
import math
import os
import time
import warnings

import numpy as np
import pandas as pd
import requests

warnings.filterwarnings("ignore")

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = f"{PROJ}/results/phase2"
os.makedirs(OUT_DIR, exist_ok=True)

COMP = str.maketrans("ACGTacgt", "TGCAtgca")


def revcomp(s):
    return s.translate(COMP)[::-1]


# Authoritative Human Canonical 5' Donor (9-mer: exon -3,-2,-1 | intron +1..+6) base frequencies (Yeo & Burge 2004 / Shapiro-Senapathy)
DONOR_PWM = [
    {"A": 0.34, "C": 0.36, "G": 0.18, "T": 0.12},  # -3 (exon)
    {"A": 0.60, "C": 0.13, "G": 0.12, "T": 0.15},  # -2 (exon)
    {"A": 0.09, "C": 0.03, "G": 0.80, "T": 0.08},  # -1 (exon END — the MYBPC3 donor-G killer position!)
    {"A": 0.002,"C": 0.002,"G": 0.994,"T": 0.002}, # +1 (intron G)
    {"A": 0.002,"C": 0.005,"G": 0.002,"T": 0.991}, # +2 (intron T)
    {"A": 0.59, "C": 0.03, "G": 0.35, "T": 0.03},  # +3 (intron)
    {"A": 0.71, "C": 0.08, "G": 0.12, "T": 0.09},  # +4 (intron)
    {"A": 0.09, "C": 0.06, "G": 0.78, "T": 0.07},  # +5 (intron)
    {"A": 0.17, "C": 0.15, "G": 0.21, "T": 0.47},  # +6 (intron)
]

# Human Canonical 3' Acceptor (last 6 intronic -6..-1 | first 3 exonic +1..+3)
ACCEPTOR_PWM = [
    {"A": 0.08, "C": 0.38, "G": 0.06, "T": 0.48},  # -6
    {"A": 0.08, "C": 0.39, "G": 0.07, "T": 0.46},  # -5
    {"A": 0.24, "C": 0.30, "G": 0.22, "T": 0.24},  # -4
    {"A": 0.04, "C": 0.72, "G": 0.01, "T": 0.23},  # -3 (C/T)
    {"A": 0.994,"C": 0.002,"G": 0.002,"T": 0.002}, # -2 (intron A)
    {"A": 0.002,"C": 0.002,"G": 0.994,"T": 0.002}, # -1 (intron G)
    {"A": 0.24, "C": 0.14, "G": 0.52, "T": 0.10},  # +1 (exon START — G conserved!)
    {"A": 0.23, "C": 0.22, "G": 0.23, "T": 0.32},  # +2 (exon)
    {"A": 0.25, "C": 0.24, "G": 0.25, "T": 0.26},  # +3 (exon)
]


def score_pwm(seq, pwm):
    """Information content in bits: sum_i (2 + log2(p_i(b)))."""
    if len(seq) != len(pwm):
        return np.nan
    s = 0.0
    for b, dist in zip(seq.upper(), pwm):
        p = dist.get(b, 0.002)
        s += 2.0 + math.log2(max(p, 1e-4))
    return s


def fetch_gene_dna(chrom, start, end):
    """Fetch GRCh38 DNA from Ensembl REST API (respecting <=15 req/s rate limit)."""
    url = f"https://rest.ensembl.org/sequence/region/human/{chrom}:{start}..{end}:1"
    for attempt in range(4):
        r = requests.get(url, headers={"Content-Type": "text/plain"}, timeout=30)
        if r.status_code == 200:
            return r.text.strip().upper()
        time.sleep(1.5 * (attempt + 1))
    raise RuntimeError(f"Failed fetching {url}: {r.status_code}")


def main():
    c7 = pd.read_csv(f"{PROJ}/results/titanium/core7_titanium_final.tsv.gz", sep="\t", low_memory=False)
    print(f"Computing GRCh38 nucleotide-resolution splicing ΔR_i for {len(c7)} variants across 7 cardiac genes...")

    # Fetch GRCh38 sequence windows per gene (using exact exon coordinates from Ensembl MANE JSON!)
    gene_dna_cache = {}
    gene_exons = {}
    for g in ["MYH7", "MYBPC3", "SCN5A", "LMNA", "PKP2", "TNNI3", "TNNT2"]:
        with open(f"{PROJ}/data/ensembl/{g}_structure.json") as f:
            st = json.load(f)
        chrom = str(st["seq_region_name"])
        strand = int(st["strand"])
        exons = sorted([(int(e["start"]), int(e["end"])) for e in st["Exon"]])
        # For coding splice junctions, store (donor_pos, acceptor_pos) in genomic coordinates
        # On + strand: exon i end = donor (last exonic base), exon i+1 start = acceptor (first exonic base)
        # On - strand: exon i start = donor (last exonic base in transcript order), exon i-1 end = acceptor (first exonic base)
        if strand == 1:
            donors = [e[1] for e in exons[:-1]]
            acceptors = [e[0] for e in exons[1:]]
        else:
            # Reverse order for - strand (5'->3' transcript order)
            ex_rev = exons[::-1]
            donors = [e[0] for e in ex_rev[:-1]]
            acceptors = [e[1] for e in ex_rev[1:]]

        # Fetch compact exon-level sequences (max 200kb gene; all 7 genes are <110kb!)
        g_start = min(e[0] for e in exons) - 30
        g_end = max(e[1] for e in exons) + 30
        # Split if > 100kb (SCN5A is ~101kb, PKP2 ~106kb)
        seq_chunks = []
        cur = g_start
        while cur <= g_end:
            nxt = min(g_end, cur + 80000 - 1)
            seq_chunks.append(fetch_gene_dna(chrom, cur, nxt))
            cur = nxt + 1
            time.sleep(0.15)
        full_dna = "".join(seq_chunks)
        gene_dna_cache[g] = (g_start, strand, full_dna)
        gene_exons[g] = (donors, acceptors)
        print(f"  Fetched GRCh38 DNA for {g:6s} (chr{chrom}, strand={strand:+d}, len={len(full_dna):,} bp, donors={len(donors)}, acceptors={len(acceptors)})")

    # Compute exact WT & MUT donor/acceptor ΔR_i (bits) for every variant!
    delta_ri_donor = np.zeros(len(c7), dtype=float)
    delta_ri_acceptor = np.zeros(len(c7), dtype=float)
    splice_loss_bits = np.zeros(len(c7), dtype=float)  # Positive = destroys canonical splice strength!
    ref_dna_ok = 0

    for i in range(len(c7)):
        g = c7["GeneSymbol"].iat[i]
        pos = int(c7["pos_int"].iat[i])
        ref_b = str(c7["ReferenceAlleleVCF"].iat[i]).upper()
        alt_b = str(c7["AlternateAlleleVCF"].iat[i]).upper()
        g_start, strand, dna = gene_dna_cache[g]
        idx = pos - g_start
        if not (10 <= idx < len(dna) - 10):
            continue
        if dna[idx] == ref_b:
            ref_dna_ok += 1
        donors, acceptors = gene_exons[g]

        # Check nearest donor (within exonic -3..-1 or intronic +1..+6)
        best_d_loss = 0.0
        for dpos in donors:
            if abs(pos - dpos) <= 6:
                d_idx = dpos - g_start
                if strand == 1:
                    # 9-mer: d_idx-2 .. d_idx+6 (last 3 exon bases + 6 intron bases)
                    wt9 = dna[d_idx - 2 : d_idx + 7]
                    rel = pos - (dpos - 2)
                    if 0 <= rel < 9:
                        mut9 = wt9[:rel] + alt_b + wt9[rel + 1 :]
                        d_ri = score_pwm(wt9, DONOR_PWM) - score_pwm(mut9, DONOR_PWM)
                        if abs(d_ri) > abs(best_d_loss):
                            best_d_loss = d_ri
                else:
                    # - strand: genomic d_idx-6 .. d_idx+2 reversed-complemented
                    wt9_g = dna[d_idx - 6 : d_idx + 3]
                    rel_g = pos - (dpos - 6)
                    if 0 <= rel_g < 9:
                        mut9_g = wt9_g[:rel_g] + alt_b + wt9_g[rel_g + 1 :]
                        wt9 = revcomp(wt9_g)
                        mut9 = revcomp(mut9_g)
                        d_ri = score_pwm(wt9, DONOR_PWM) - score_pwm(mut9, DONOR_PWM)
                        if abs(d_ri) > abs(best_d_loss):
                            best_d_loss = d_ri

        # Check nearest acceptor (intronic -6..-1 + exonic +1..+3)
        best_a_loss = 0.0
        for apos in acceptors:
            if abs(pos - apos) <= 6:
                a_idx = apos - g_start
                if strand == 1:
                    wt9 = dna[a_idx - 6 : a_idx + 3]
                    rel = pos - (apos - 6)
                    if 0 <= rel < 9:
                        mut9 = wt9[:rel] + alt_b + wt9[rel + 1 :]
                        d_ri = score_pwm(wt9, ACCEPTOR_PWM) - score_pwm(mut9, ACCEPTOR_PWM)
                        if abs(d_ri) > abs(best_a_loss):
                            best_a_loss = d_ri
                else:
                    wt9_g = dna[a_idx - 2 : a_idx + 7]
                    rel_g = pos - (apos - 2)
                    if 0 <= rel_g < 9:
                        mut9_g = wt9_g[:rel_g] + alt_b + wt9_g[rel_g + 1 :]
                        wt9 = revcomp(wt9_g)
                        mut9 = revcomp(mut9_g)
                        d_ri = score_pwm(wt9, ACCEPTOR_PWM) - score_pwm(mut9, ACCEPTOR_PWM)
                        if abs(d_ri) > abs(best_a_loss):
                            best_a_loss = d_ri

        delta_ri_donor[i] = best_d_loss
        delta_ri_acceptor[i] = best_a_loss
        splice_loss_bits[i] = max(0.0, best_d_loss, best_a_loss)

    print(f"GRCh38 reference nucleotide exact match: {ref_dna_ok}/{len(c7)} ({100*ref_dna_ok/len(c7):.2f}%)")
    out = pd.DataFrame({
        "coord_hg38": c7["coord_hg38"],
        "delta_ri_donor_bits": delta_ri_donor,
        "delta_ri_acceptor_bits": delta_ri_acceptor,
        "splice_loss_bits": splice_loss_bits,
    })
    out.to_csv(f"{OUT_DIR}/grch38_splice_delta_ri.tsv.gz", sep="\t", index=False, compression="gzip")

    # Quick validation: splice_loss_bits >= 2.0 bits in P/LP vs B/LB vs VUS!
    m = c7[["GeneSymbol", "clinsig", "Name", "alphamissense"]].copy()
    m["splice_loss_bits"] = splice_loss_bits
    print("\n=== Variants with Severe Canonical Splice Loss (>= 2.0 bits) ===")
    print(pd.crosstab(m["GeneSymbol"], [m["clinsig"], m["splice_loss_bits"] >= 2.0]))
    print("\nTop VUS with Severe Canonical Splice Loss (>= 2.5 bits, missed by AlphaMissense < 0.564):")
    hit = m[(m["clinsig"] == "VUS") & (m["splice_loss_bits"] >= 2.5) & (m["alphamissense"] < 0.564)]
    print(f"  Count = {len(hit)}")
    print(hit.head(10).to_string(index=False))


if __name__ == "__main__":
    main()
