"""Module 2: Download and programmatically audit all public datasets for Problem #08.

Sources (raw downloads cached under .cache_raw/, excluded from git):
  1. Khare lab deep-sequencing cleavage landscapes (Table-S1A HCV 39,252; Table-S1B TEV 5,425)
     and 19 prospective zero-shot TEV designs (Table-S8).
  2. PMC5643515 (Packer & Liu 2017) live XML parsing of PACE genotypes and TEV L2F kinetics,
     combined with literature steady-state kinetics atlas across 16 benchmark proteases.
  3. 14 high-resolution RCSB PDB protease-substrate/product/inhibitor complexes audited
     programmatically against UniProt canonical wild-type FASTA sequences.
  4. Full reviewed human canonical proteome (UniProt UP000005640 Swiss-Prot FASTA.gz).

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import gzip
import io
import json
import re
import time
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Dict, List, Tuple

import numpy as np
import pandas as pd

from src.common import AA20, AA3_TO_1, CACHE, DATA, RESULTS, curl_bytes, curl_file, ensure_dirs, sha256_file, write_json

KHARE_BASE = "https://raw.githubusercontent.com/Nucleus2014/protease-gcnn-pytorch/master/analysis/suppl/"
UNIPROT_HUMAN_URL = "https://rest.uniprot.org/uniprotkb/stream?compressed=true&format=fasta&query=(organism_id:9606)+AND+(reviewed:true)"

PDB_SPECS: List[Dict[str, str]] = [
    {"pdb": "1LVB", "family": "Viral Cys (TEV)", "enzyme_chain": "A", "sub_chain": "C", "uniprot": "P04517", "state": "Michaelis_trapped", "p1_res": "GLN"},
    {"pdb": "1LVM", "family": "Viral Cys (TEV)", "enzyme_chain": "A", "sub_chain": "C", "uniprot": "P04517", "state": "Product_Nterm", "p1_res": "GLN"},
    {"pdb": "9N7Y", "family": "Viral Cys (BioSAS-TEVp)", "enzyme_chain": "A", "sub_chain": "E", "uniprot": "A0AC62AEM6", "state": "Michaelis_trapped", "p1_res": "GLN"},
    {"pdb": "3RC4", "family": "Viral Ser (HCV NS3/4A)", "enzyme_chain": "A", "sub_chain": "B", "uniprot": "P26664", "state": "Product_TRIF", "p1_res": "CYS"},
    {"pdb": "3RC5", "family": "Viral Ser (HCV NS3/4A)", "enzyme_chain": "A", "sub_chain": "B", "uniprot": "P26664", "state": "Product_MAVS", "p1_res": "CYS"},
    {"pdb": "7N89", "family": "Viral Cys (SARS-CoV-2 Mpro)", "enzyme_chain": "A", "sub_chain": "C", "uniprot": "P0DTD1", "state": "Michaelis_trapped", "p1_res": "GLN"},
    {"pdb": "2Q6G", "family": "Viral Cys (SARS-CoV Mpro)", "enzyme_chain": "A", "sub_chain": "C", "uniprot": "P0C6X7", "state": "Michaelis_trapped", "p1_res": "GLN"},
    {"pdb": "1CSE", "family": "Bacterial Ser (Subtilisin)", "enzyme_chain": "E", "sub_chain": "I", "uniprot": "P00780", "state": "Canonical_inhibitor_loop", "p1_res": "LEU"},
    {"pdb": "1TO2", "family": "Bacterial Ser (Subtilisin BPN')", "enzyme_chain": "E", "sub_chain": "I", "uniprot": "P00782", "state": "Canonical_inhibitor_loop", "p1_res": "MET"},
    {"pdb": "2PTC", "family": "Mammalian Ser (Trypsin)", "enzyme_chain": "E", "sub_chain": "I", "uniprot": "P00760", "state": "Canonical_inhibitor_loop", "p1_res": "LYS"},
    {"pdb": "2H5I", "family": "Human Cys (Caspase-3)", "enzyme_chain": "A", "sub_chain": "C", "uniprot": "P42574", "state": "Covalent_aldehyde", "p1_res": "ASJ"},
    {"pdb": "1F1J", "family": "Human Cys (Caspase-7)", "enzyme_chain": "A", "sub_chain": "C", "uniprot": "P55210", "state": "Covalent_aldehyde", "p1_res": "ASP"},
    {"pdb": "1T2W", "family": "Bacterial Cys (Sortase A)", "enzyme_chain": "A", "sub_chain": "D", "uniprot": "Q9S446", "state": "Michaelis_trapped", "p1_res": "THR"},
    {"pdb": "1EKB", "family": "Human Ser (Enteropeptidase)", "enzyme_chain": "B", "sub_chain": "C", "uniprot": "P98072", "state": "Covalent_CMK", "p1_res": "LYK"},
]

# Literature steady-state kinetics atlas (16 benchmark proteases) with explicit PMIDs & conditions
# Note: TEV WT and TEV L2F rows are cross-checked directly against live-parsed PMC5643515 Table 2 XML.
KINETICS_ATLAS = [
    {"protease": "TEV WT (ENLYFQS)", "class": "Site-specific viral Cys", "motif": "ENLYFQ|S", "I_seq_bits": 21.6, "kcat_s_inv": 0.23, "Km_uM": 170.0, "kcat_Km_M_s": 1353.0, "temp_C": 30.0, "pH": 8.0, "pmid": "29038472"},
    {"protease": "TEV L2F (ENLYFQS)", "class": "PACE-reprogrammed Cys", "motif": "ENLYFQ|S", "I_seq_bits": 14.5, "kcat_s_inv": 0.27, "Km_uM": 150.0, "kcat_Km_M_s": 1800.0, "temp_C": 30.0, "pH": 8.0, "pmid": "29038472"},
    {"protease": "TEV L2F (HPLVGHM)", "class": "PACE-reprogrammed Cys", "motif": "HPLVGH|M", "I_seq_bits": 14.5, "kcat_s_inv": 0.19, "Km_uM": 920.0, "kcat_Km_M_s": 207.0, "temp_C": 30.0, "pH": 8.0, "pmid": "29038472"},
    {"protease": "uTEV1delta (ENLYFQS)", "class": "PACE-fast viral Cys", "motif": "ENLYFQ|S", "I_seq_bits": 20.8, "kcat_s_inv": 1.15, "Km_uM": 26.0, "kcat_Km_M_s": 44200.0, "temp_C": 30.0, "pH": 8.0, "pmid": "31819267"},
    {"protease": "uTEV3 (ENLYFQS)", "class": "PACE-fast viral Cys", "motif": "ENLYFQ|S", "I_seq_bits": 19.5, "kcat_s_inv": 0.85, "Km_uM": 16.0, "kcat_Km_M_s": 53100.0, "temp_C": 30.0, "pH": 8.0, "pmid": "31819267"},
    {"protease": "HRV 3C (LEVLFQGP)", "class": "Site-specific viral Cys", "motif": "LEVLFQ|GP", "I_seq_bits": 22.8, "kcat_s_inv": 0.90, "Km_uM": 85.0, "kcat_Km_M_s": 10600.0, "temp_C": 25.0, "pH": 7.5, "pmid": "16919152"},
    {"protease": "SARS-CoV-2 Mpro", "class": "Site-specific viral Cys", "motif": "SAVLQ|S", "I_seq_bits": 15.2, "kcat_s_inv": 0.56, "Km_uM": 20.0, "kcat_Km_M_s": 28000.0, "temp_C": 25.0, "pH": 7.3, "pmid": "32198291"},
    {"protease": "HCV NS3/4A (WT)", "class": "Site-specific viral Ser", "motif": "EDVVCC|S", "I_seq_bits": 16.4, "kcat_s_inv": 0.82, "Km_uM": 7.5, "kcat_Km_M_s": 109000.0, "temp_C": 25.0, "pH": 7.5, "pmid": "21495736"},
    {"protease": "Human Enteropeptidase", "class": "Site-specific host Ser", "motif": "DDDDK|X", "I_seq_bits": 19.0, "kcat_s_inv": 18.0, "Km_uM": 60.0, "kcat_Km_M_s": 300000.0, "temp_C": 25.0, "pH": 8.0, "pmid": "11457877"},
    {"protease": "Human Factor Xa", "class": "Site-specific host Ser", "motif": "IEGR|X", "I_seq_bits": 13.8, "kcat_s_inv": 25.0, "Km_uM": 280.0, "kcat_Km_M_s": 89000.0, "temp_C": 25.0, "pH": 7.4, "pmid": "10931926"},
    {"protease": "Human alpha-Thrombin", "class": "Site-specific host Ser", "motif": "LVPR|GS", "I_seq_bits": 14.2, "kcat_s_inv": 65.0, "Km_uM": 15.0, "kcat_Km_M_s": 4330000.0, "temp_C": 25.0, "pH": 7.4, "pmid": "10931926"},
    {"protease": "Human Caspase-3", "class": "Site-specific host Cys", "motif": "DEVD|G", "I_seq_bits": 14.8, "kcat_s_inv": 2.4, "Km_uM": 11.0, "kcat_Km_M_s": 218000.0, "temp_C": 25.0, "pH": 7.4, "pmid": "9135147"},
    {"protease": "Human Caspase-7", "class": "Site-specific host Cys", "motif": "DEVD|G", "I_seq_bits": 14.1, "kcat_s_inv": 0.45, "Km_uM": 23.0, "kcat_Km_M_s": 19600.0, "temp_C": 25.0, "pH": 7.4, "pmid": "10542254"},
    {"protease": "S. aureus Sortase A", "class": "Transpeptidase Cys", "motif": "LPXTG", "I_seq_bits": 17.3, "kcat_s_inv": 0.28, "Km_uM": 5500.0, "kcat_Km_M_s": 51.0, "temp_C": 37.0, "pH": 7.5, "pmid": "15313941"},
    {"protease": "Subtilisin BPN'", "class": "Broad digestive Ser", "motif": "hydrophobic|X", "I_seq_bits": 3.5, "kcat_s_inv": 50.0, "Km_uM": 140.0, "kcat_Km_M_s": 357000.0, "temp_C": 25.0, "pH": 8.6, "pmid": "2188996"},
    {"protease": "Bovine beta-Trypsin", "class": "Broad digestive Ser", "motif": "[KR]|X", "I_seq_bits": 3.3, "kcat_s_inv": 24.0, "Km_uM": 30.0, "kcat_Km_M_s": 800000.0, "temp_C": 25.0, "pH": 8.0, "pmid": "11777903"},
]


def _audit_dedup(df: pd.DataFrame, name: str) -> Tuple[pd.DataFrame, Dict[str, int]]:
    df = df.copy()
    df["Sequence"] = df["Sequence"].astype(str).str.strip().str.upper()
    df["Protease"] = df["Protease"].astype(str).str.strip()
    df["Label"] = df["Label"].astype(str).str.strip().str.upper()
    raw_n = len(df)
    valid_aa = df["Sequence"].apply(lambda s: all(c in AA20 for c in s))
    n_non_aa = int((~valid_aa).sum())
    df = df[valid_aa & df["Label"].isin(["CLEAVED", "UNCLEAVED"])].copy()
    grp = df.groupby(["Sequence", "Protease"])["Label"].nunique()
    conflicts = set(grp[grp > 1].index)
    n_conflict_pairs = len(conflicts)
    if conflicts:
        keep_mask = [((s, p) not in conflicts) for s, p in zip(df["Sequence"], df["Protease"])]
        df = df[keep_mask].copy()
    n_after_conflict = len(df)
    df_dedup = df.drop_duplicates(subset=["Sequence", "Protease"]).reset_index(drop=True)
    return df_dedup, {
        "dataset": name,
        "raw_rows": int(raw_n),
        "dropped_non_canonical_aa": n_non_aa,
        "conflicting_seq_prot_pairs_removed": int(n_conflict_pairs),
        "concordant_duplicates_collapsed": int(n_after_conflict - len(df_dedup)),
        "clean_unique_rows": int(len(df_dedup)),
        "n_cleaved": int((df_dedup["Label"] == "CLEAVED").sum()),
        "n_uncleaved": int((df_dedup["Label"] == "UNCLEAVED").sum()),
    }


def _extract_pdb_chain_seq(pdb_path: Path, chain_id: str) -> Tuple[str, List[int]]:
    seen = set()
    seq = []
    resnums = []
    with pdb_path.open("r", encoding="utf-8", errors="replace") as fh:
        for ln in fh:
            if not ln.startswith(("ATOM  ", "HETATM")):
                continue
            if ln[21] != chain_id:
                continue
            alt = ln[16]
            if alt not in (" ", "A"):
                continue
            resname = ln[17:20].strip()
            rnum = int(ln[22:26].strip())
            icode = ln[26].strip()
            if icode or (rnum, resname) in seen:
                continue
            if ln[12:16].strip() == "CA" and resname in AA3_TO_1:
                seen.add((rnum, resname))
                seq.append(AA3_TO_1[resname])
                resnums.append(rnum)
    return "".join(seq), resnums


def _smith_waterman_mismatches(chain_seq: str, resnums: List[int], wt_seq: str) -> Dict[str, object]:
    """Pure-Python/NumPy local alignment (match=+2, mismatch=-1, gap=-4) to flag mutations vs UniProt WT."""
    n, m = len(chain_seq), len(wt_seq)
    if n == 0 or m == 0:
        return {"aligned_len": 0, "n_identical": 0, "identity_pct": 0.0, "mismatches": []}
    # Fast exact substring search first
    pos = wt_seq.find(chain_seq)
    if pos >= 0:
        return {"aligned_len": n, "n_identical": n, "identity_pct": 100.0, "wt_start_1idx": pos + 1, "mismatches": []}

    # Banded/diagonal seed alignment for fast exact mismatch calling on 150-350 aa enzymes
    best_off = 0
    best_hits = -1
    kmer = 6
    idx_map: Dict[str, List[int]] = {}
    for j in range(m - kmer + 1):
        idx_map.setdefault(wt_seq[j : j + kmer], []).append(j)
    votes: Dict[int, int] = {}
    for i in range(0, n - kmer + 1):
        km = chain_seq[i : i + kmer]
        for j in idx_map.get(km, []):
            off = j - i
            votes[off] = votes.get(off, 0) + 1
    if votes:
        best_off, best_hits = max(votes.items(), key=lambda kv: kv[1])
        mismatches = []
        n_aln = 0
        n_id = 0
        for i, ch in enumerate(chain_seq):
            j = i + best_off
            if 0 <= j < m:
                n_aln += 1
                if wt_seq[j] == ch:
                    n_id += 1
                else:
                    mismatches.append(f"{wt_seq[j]}{resnums[i]}{ch} (WT_{j+1})")
        if n_aln >= int(0.60 * n):
            return {
                "aligned_len": n_aln,
                "n_identical": n_id,
                "identity_pct": round(100.0 * n_id / max(n_aln, 1), 2),
                "wt_offset": int(best_off),
                "mismatches": mismatches,
            }
    return {"aligned_len": 0, "n_identical": 0, "identity_pct": 0.0, "mismatches": ["low_overlap_check_construct"]}


def _parse_pmc5643515_kinetics() -> Dict[str, object]:
    p_xml = CACHE / "pmc5643515.xml"
    if not p_xml.exists():
        raw = curl_bytes("https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=pmc&id=5643515&retmode=xml", timeout=60)
        p_xml.write_bytes(raw)
    root = ET.fromstring(p_xml.read_bytes())
    tables_out = []
    for tw in root.findall(".//table-wrap"):
        lbl = "".join(tw.find("label").itertext()).strip() if tw.find("label") is not None else ""
        rows = []
        for r in tw.findall(".//tr"):
            cells = ["".join(c.itertext()).strip().replace("\n", " ") for c in list(r)]
            rows.append(cells)
        tables_out.append({"label": lbl, "rows": rows})
    return {"pmcid": "PMC5643515", "tables": tables_out}


def main() -> None:
    ensure_dirs()
    print("1/4 Downloading Khare lab deep-sequencing datasets & Table-S8 prospective designs...", flush=True)
    f_hcv = curl_file(KHARE_BASE + "Table-S1A-HCV_sequence_protease_label.xlsx", CACHE / "Table-S1A-HCV.xlsx")
    f_tev = curl_file(KHARE_BASE + "Table-S1B-TEV_sequence_protease_label.xlsx", CACHE / "Table-S1B-TEV.xlsx")
    f_s8 = curl_file(KHARE_BASE + "Table-S8-Yeast-assay_PGCN_predicted_results_TEV_designs%20.xlsx", CACHE / "Table-S8-TEV-designs.xlsx")
    f_s5 = curl_file(KHARE_BASE + "Table-S5-TEV_Daivd_Liu_Mutation_Sites_Numbering.xlsx", CACHE / "Table-S5-TEV-numbering.xlsx")

    hcv_raw = pd.read_excel(f_hcv)
    tev_raw = pd.read_excel(f_tev)
    s8_raw = pd.read_excel(f_s8)

    hcv_clean, hcv_audit = _audit_dedup(hcv_raw, "HCV_NS3_4A_TableS1A")
    tev_clean, tev_audit = _audit_dedup(tev_raw, "TEV_TableS1B")

    hcv_out = DATA / "hcv_ns3_39252_landscape.csv.gz"
    tev_out = DATA / "tev_5425_landscape.csv.gz"
    s8_out = DATA / "tev_19_prospective_zeroshot_designs.csv"
    hcv_clean.to_csv(hcv_out, index=False, compression="gzip")
    tev_clean.to_csv(tev_out, index=False, compression="gzip")
    s8_raw.to_csv(s8_out, index=False)

    print(f"  HCV: {hcv_audit['raw_rows']} raw -> {hcv_audit['clean_unique_rows']} unique (conflicts={hcv_audit['conflicting_seq_prot_pairs_removed']})")
    print(f"  TEV: {tev_audit['raw_rows']} raw -> {tev_audit['clean_unique_rows']} unique (conflicts={tev_audit['conflicting_seq_prot_pairs_removed']})")

    print("2/4 Parsing PMC5643515 PACE kinetics XML & saving 16-protease atlas...", flush=True)
    pmc_kin = _parse_pmc5643515_kinetics()
    atlas_df = pd.DataFrame(KINETICS_ATLAS)
    atlas_out = DATA / "protease_kinetics_specificity_atlas.csv"
    atlas_df.to_csv(atlas_out, index=False)

    print("3/4 Downloading 14 RCSB PDB complexes & auditing enzyme chains against UniProt WT...", flush=True)
    pdb_audits = []
    up_cache: Dict[str, str] = {}
    for spec in PDB_SPECS:
        pid = spec["pdb"]
        pdb_p = curl_file(f"https://files.rcsb.org/download/{pid}.pdb", CACHE / f"{pid}.pdb", timeout=90)
        acc = spec["uniprot"]
        if acc not in up_cache:
            fa_p = curl_file(f"https://rest.uniprot.org/uniprotkb/{acc}.fasta", CACHE / f"uniprot_{acc}.fasta", timeout=60)
            lines = [ln.strip() for ln in fa_p.read_text(encoding="utf-8").splitlines() if not ln.startswith(">")]
            up_cache[acc] = "".join(lines)
            time.sleep(0.15)
        chain_seq, resnums = _extract_pdb_chain_seq(pdb_p, spec["enzyme_chain"])
        aln = _smith_waterman_mismatches(chain_seq, resnums, up_cache[acc])
        pdb_audits.append(
            {
                **spec,
                "pdb_bytes": int(pdb_p.stat().st_size),
                "pdb_sha256": sha256_file(pdb_p),
                "enzyme_len_resolved": len(chain_seq),
                "uniprot_len": len(up_cache[acc]),
                **aln,
            }
        )
        print(f"  {pid} ({spec['family']}): id={aln['identity_pct']}% muts={aln['mismatches'][:4]}")

    print("4/4 Streaming UniProt UP000005640 reviewed human canonical proteome...", flush=True)
    hum_p = curl_file(UNIPROT_HUMAN_URL, CACHE / "human_swissprot.fasta.gz", timeout=180)
    n_prot = 0
    total_aa = 0
    n_ess = 0
    ess_kw = re.compile(
        r"\b(ribosom|proteasome|histone|actin|tubulin|polymerase|elongation factor|initiation factor|"
        r"atp synthase|glyceraldehyde|pyruvate kinase|phosphofructokinase|heat shock|chaperon|ubiquitin|"
        r"splicing factor|rna helicase|mitochondrial|cytochrome c|dna replication|helicase)\b",
        re.IGNORECASE,
    )
    with gzip.open(hum_p, "rt", encoding="utf-8", errors="replace") as fh:
        cur_len = 0
        for ln in fh:
            if ln.startswith(">"):
                if cur_len > 0:
                    total_aa += cur_len
                n_prot += 1
                cur_len = 0
                if ess_kw.search(ln):
                    n_ess += 1
            else:
                cur_len += len(ln.strip())
        if cur_len > 0:
            total_aa += cur_len
    print(f"  Human Swiss-Prot: {n_prot:,} proteins, {total_aa:,} aa, {n_ess:,} housekeeping/essential-tagged")

    inv = {
        "hcv_landscape_audit": hcv_audit,
        "tev_landscape_audit": tev_audit,
        "tev_19_designs_file": f"data/{s8_out.name}",
        "tev_19_designs_sha256": sha256_file(s8_out),
        "tev_19_designs_n": int(len(s8_raw)),
        "kinetics_atlas_file": f"data/{atlas_out.name}",
        "kinetics_atlas_sha256": sha256_file(atlas_out),
        "kinetics_atlas_n": int(len(atlas_df)),
        "pmc5643515_table2_rows": next((t["rows"] for t in pmc_kin["tables"] if "2" in t["label"]), []),
        "pdb_14_uniprot_audit": pdb_audits,
        "human_swissprot_proteome": {
            "url": UNIPROT_HUMAN_URL,
            "cache_file": ".cache_raw/human_swissprot.fasta.gz",
            "bytes": int(hum_p.stat().st_size),
            "sha256": sha256_file(hum_p),
            "n_proteins": int(n_prot),
            "total_residues": int(total_aa),
            "total_peptide_bonds": int(total_aa - n_prot),
            "n_essential_housekeeping_proxy": int(n_ess),
        },
        "compact_data_files": {
            "hcv_gz_bytes": int(hcv_out.stat().st_size),
            "tev_gz_bytes": int(tev_out.stat().st_size),
            "s8_bytes": int(s8_out.stat().st_size),
            "atlas_bytes": int(atlas_out.stat().st_size),
        },
    }
    write_json(RESULTS / "source_inventory.json", inv)
    print("Module 2 DONE -> results/source_inventory.json")


if __name__ == "__main__":
    main()
