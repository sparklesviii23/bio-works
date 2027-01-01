#!/usr/bin/env python3
"""Module 3: Real 16-Structure RCSB PDB 70S Ribosome Triplet vs Quadruplet Decoding Audit.

Downloads and caches 16 real experimental 70S ribosome mmCIF structures from RCSB PDB
(with SHA-256 hashes), auditing:
  - 10 quadruplet / +1 frameshift-suppressor tRNA 70S complexes:
      2UXB, 2UXD (SufJ extended 8-nt ASL), 4L47 (+PAR), 4LFZ (-PAR matched control),
      4L71, 4LEL, 1VVJ (SufA6 on CCC-U/CCC-A/CCG-G/CCC-G), 6NDK (ASL-SufA6 A37.5),
      7K53 (pre-translocation +1-frameshifting CCC-A), 8UX8 (slippery P-site CCC-C).
  - 6 canonical triplet-decoding & translocation benchmark 70S complexes:
      7K00, 8B0X, 5IBB, 4V5D (+PAR triplet control), 7K51, 7K52 (non-frameshifting CCA-A controls).

Measures 3D 16S rRNA decoding-center monitoring triad (G530, A1492, A1493) geometry,
anticodon-loop phosphate widths (P32-P38, P33-P37, P31-P39, loop P-P span, and loop nucleotide count
including 37A/37.5 insertions), A/P-site contact distances, and automated antibiotic/GTP-analog trap flags.
"""

from __future__ import annotations

import gzip
import hashlib
import json
import math
import os
import re
from typing import Any, Dict, List, Optional, Tuple

import numpy as np
import requests
from scipy import stats

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CACHE_DIR = os.path.join(STUDY_DIR, ".cache_data", "pdb")
RESULTS_DIR = os.path.join(STUDY_DIR, "results")

PDB_PANEL: List[Dict[str, str]] = [
    # 10 Quadruplet / +1 Frameshift-Suppressor 70S Structures
    {"pdb_id": "2UXB", "group": "quadruplet_frameshift", "tRNA_label": "ASL-SufJ (Thr, +1 quad)", "codon": "ACCU"},
    {"pdb_id": "2UXD", "group": "quadruplet_frameshift", "tRNA_label": "ASL-SufJ var (+1 quad)", "codon": "ACCU"},
    {"pdb_id": "4L47", "group": "quadruplet_frameshift", "tRNA_label": "tRNA-SufA6 (+PAR)", "codon": "CCCU"},
    {"pdb_id": "4LFZ", "group": "quadruplet_frameshift", "tRNA_label": "tRNA-SufA6 (-PAR control)", "codon": "CCCU"},
    {"pdb_id": "4L71", "group": "quadruplet_frameshift", "tRNA_label": "tRNA-SufA6", "codon": "CCCA"},
    {"pdb_id": "4LEL", "group": "quadruplet_frameshift", "tRNA_label": "tRNA-SufA6", "codon": "CCGG"},
    {"pdb_id": "1VVJ", "group": "quadruplet_frameshift", "tRNA_label": "tRNA-SufA6", "codon": "CCCG"},
    {"pdb_id": "6NDK", "group": "quadruplet_frameshift", "tRNA_label": "ASL-SufA6 A37.5", "codon": "CCCU"},
    {"pdb_id": "7K53", "group": "quadruplet_frameshift", "tRNA_label": "tRNA-Pro (+1 FS I-FS)", "codon": "CCCA"},
    {"pdb_id": "8UX8", "group": "quadruplet_frameshift", "tRNA_label": "tRNA-Pro unmodified P-site", "codon": "CCCC"},
    # 6 Canonical Triplet-Decoding & Non-Frameshifting Controls
    {"pdb_id": "7K00", "group": "triplet_control", "tRNA_label": "Native E. coli 70S triplet", "codon": "triplet"},
    {"pdb_id": "8B0X", "group": "triplet_control", "tRNA_label": "Unrotated 70S P/E triplet", "codon": "triplet"},
    {"pdb_id": "5IBB", "group": "triplet_control", "tRNA_label": "Cognate triplet (-PAR)", "codon": "UUC"},
    {"pdb_id": "4V5D", "group": "triplet_control", "tRNA_label": "Cognate triplet (+PAR)", "codon": "UUC"},
    {"pdb_id": "7K51", "group": "triplet_control", "tRNA_label": "Non-FS CCA-A + EF-G.GDPCP (I)", "codon": "CCA"},
    {"pdb_id": "7K52", "group": "triplet_control", "tRNA_label": "Non-FS CCA-A + EF-G.GDPCP (II)", "codon": "CCA"},
]

ANTIBIOTIC_AND_TRAP_CODES: Dict[str, str] = {
    "PAR": "paromomycin (decoding-center A1492/A1493 flip-out trap)",
    "VIO": "viomycin (translocation trap)",
    "SPC": "spectinomycin (30S head-swivel trap)",
    "KIR": "kirromycin (EF-Tu stall trap)",
    "GCP": "GDPCP (non-hydrolyzable GTP analog)",
    "GNP": "GMPPNP (non-hydrolyzable GTP analog)",
    "GSP": "GTPgammaS (slowly hydrolyzable GTP analog)",
    "FUS": "fusidic acid (EF-G release trap)",
    "PPU": "puromycin derivative (peptidyl-transferase analog)",
}

CIF_TOKEN_RE = re.compile(r"""'(?:[^']*)'|"(?:[^"]*)"|\S+""")


def tokenize_cif_line(line: str) -> List[str]:
    out = []
    for m in CIF_TOKEN_RE.finditer(line):
        tok = m.group(0)
        if len(tok) >= 2 and ((tok[0] == "'" and tok[-1] == "'") or (tok[0] == '"' and tok[-1] == '"')):
            tok = tok[1:-1]
        out.append(tok)
    return out


def fetch_pdb_cif_gz(pdb_id: str) -> Tuple[str, str, Dict[str, Any]]:
    os.makedirs(CACHE_DIR, exist_ok=True)
    cif_path = os.path.join(CACHE_DIR, f"{pdb_id}.cif.gz")
    meta_path = os.path.join(CACHE_DIR, f"{pdb_id}_meta.json")
    if not os.path.exists(cif_path) or os.path.getsize(cif_path) < 5000:
        url = f"https://files.rcsb.org/download/{pdb_id}.cif.gz"
        r = requests.get(url, timeout=90)
        r.raise_for_status()
        with open(cif_path, "wb") as fh:
            fh.write(r.content)
    if not os.path.exists(meta_path):
        rm = requests.get(f"https://data.rcsb.org/rest/v1/core/entry/{pdb_id}", timeout=20)
        meta = rm.json() if rm.status_code == 200 else {}
        with open(meta_path, "w", encoding="utf-8") as fh:
            json.dump(meta, fh)
    else:
        meta = json.load(open(meta_path, encoding="utf-8"))
    sha = hashlib.sha256(open(cif_path, "rb").read()).hexdigest()
    return cif_path, sha, meta


def dist3d(a: np.ndarray, b: np.ndarray) -> float:
    return float(np.linalg.norm(a - b))


def min_atom_dist(atoms_a: List[np.ndarray], atoms_b: List[np.ndarray]) -> Optional[float]:
    if not atoms_a or not atoms_b:
        return None
    A = np.vstack(atoms_a)
    B = np.vstack(atoms_b)
    diff = A[:, None, :] - B[None, :, :]
    return float(np.sqrt(np.min(np.sum(diff * diff, axis=-1))))


def parse_70s_structure(pdb_id: str, cif_path: str) -> Dict[str, Any]:
    cols: List[str] = []
    in_atom_loop = False

    # Per-chain residue P atoms and C1' atoms: chain -> list of (seq_num_int, ins_code, comp_id, atom_dict)
    # Use ordered dict keyed by (seq_num_int, ins_code)
    chain_residues: Dict[str, Dict[Tuple[int, str], Dict[str, Any]]] = {}
    het_comp_ids: set[str] = set()

    idx_group = idx_atom = idx_alt = idx_comp = idx_x = idx_y = idx_z = -1
    idx_auth_seq = idx_auth_asym = idx_ins = idx_model = -1

    with gzip.open(cif_path, "rt", encoding="utf-8", errors="replace") as fh:
        for raw_line in fh:
            s = raw_line.strip()
            if not s:
                continue
            if s.startswith("loop_"):
                if in_atom_loop and cols:
                    # Finished atom_site loop
                    break
                cols = []
                in_atom_loop = False
                continue
            if s.startswith("_atom_site."):
                in_atom_loop = True
                cols.append(s.split(".", 1)[1])
                continue
            if in_atom_loop:
                if s.startswith("_") or s.startswith("#"):
                    if chain_residues:
                        break
                    continue
                if idx_group < 0:
                    idx_group = cols.index("group_PDB")
                    idx_atom = cols.index("label_atom_id")
                    idx_alt = cols.index("label_alt_id") if "label_alt_id" in cols else -1
                    idx_comp = cols.index("label_comp_id")
                    idx_x = cols.index("Cartn_x")
                    idx_y = cols.index("Cartn_y")
                    idx_z = cols.index("Cartn_z")
                    idx_auth_seq = cols.index("auth_seq_id") if "auth_seq_id" in cols else cols.index("label_seq_id")
                    idx_auth_asym = cols.index("auth_asym_id") if "auth_asym_id" in cols else cols.index("label_asym_id")
                    idx_ins = cols.index("pdbx_PDB_ins_code") if "pdbx_PDB_ins_code" in cols else -1
                    idx_model = cols.index("pdbx_PDB_model_num") if "pdbx_PDB_model_num" in cols else -1

                if not (s.startswith("ATOM") or s.startswith("HETATM")):
                    continue
                parts = tokenize_cif_line(s)
                if len(parts) < len(cols):
                    continue
                if idx_model >= 0 and parts[idx_model] not in ("1", ".", "?"):
                    continue
                if idx_alt >= 0 and parts[idx_alt] not in (".", "?", "A", "1"):
                    continue

                grp = parts[idx_group]
                comp = parts[idx_comp]
                if comp in ("HOH", "DOD", "MG", "K", "ZN", "NA", "CL", "SR", "MN", "CA", "NH4", "SO4", "PO4"):
                    continue
                if grp == "HETATM":
                    het_comp_ids.add(comp)

                seq_str = parts[idx_auth_seq]
                try:
                    seq_int = int(seq_str)
                except ValueError:
                    continue
                ins = parts[idx_ins] if idx_ins >= 0 else "."
                if ins in (".", "?"):
                    ins = ""
                asym = parts[idx_auth_asym]
                atom_name = parts[idx_atom]
                try:
                    xyz = np.array([float(parts[idx_x]), float(parts[idx_y]), float(parts[idx_z])], dtype=float)
                except ValueError:
                    continue

                cdict = chain_residues.setdefault(asym, {})
                rkey = (seq_int, ins)
                rinfo = cdict.get(rkey)
                if rinfo is None:
                    rinfo = {"comp": comp, "atoms": {}, "heavy": []}
                    cdict[rkey] = rinfo
                rinfo["atoms"][atom_name] = xyz
                if not atom_name.startswith("H"):
                    rinfo["heavy"].append(xyz)

    # 1. Identify primary 16S rRNA chain: ~1400-1650 residues containing 530, 1492, 1493 (and C1400 for P-site)
    c16s_candidates = []
    for ch, resmap in chain_residues.items():
        if 1200 <= len(resmap) <= 1700:
            if (530, "") in resmap and (1492, "") in resmap and (1493, "") in resmap:
                c16s_candidates.append(ch)
    if not c16s_candidates:
        raise RuntimeError(f"Could not locate 16S rRNA monitoring bases 530/1492/1493 in {pdb_id}")
    c16s = sorted(c16s_candidates)[0]
    r16 = chain_residues[c16s]

    g530 = r16[(530, "")]
    a1492 = r16[(1492, "")]
    a1493 = r16[(1493, "")]
    c1400 = r16.get((1400, ""))

    dc_center = np.mean(
        np.vstack(g530["heavy"] + a1492["heavy"] + a1493["heavy"]),
        axis=0,
    )
    psite_center = np.mean(np.vstack(c1400["heavy"]), axis=0) if c1400 else dc_center

    d_1492_1493_c1p = dist3d(a1492["atoms"]["C1'"], a1493["atoms"]["C1'"])
    d_1492_530_c1p = dist3d(a1492["atoms"]["C1'"], g530["atoms"]["C1'"])
    d_1493_530_c1p = dist3d(a1493["atoms"]["C1'"], g530["atoms"]["C1'"])
    d_latch_min = min_atom_dist(a1492["heavy"] + a1493["heavy"], g530["heavy"])

    # 2. Identify small RNA chains (tRNA / ASL / mRNA) associated with THIS 30S subunit
    # Filter nucleic acid chains (having C1' or P atoms) of length 3..95 within 45 A of dc_center or psite_center
    trna_candidates = []
    for ch, resmap in chain_residues.items():
        if ch == c16s or not (5 <= len(resmap) <= 95):
            continue
        n_c1p = sum(1 for v in resmap.values() if "C1'" in v["atoms"] or "P" in v["atoms"])
        if n_c1p < max(4, len(resmap) // 2):
            continue
        # Check if chain has anticodon-numbered residues in 33..38
        ac_keys = [k for k in resmap.keys() if 32 <= k[0] <= 38]
        if len(ac_keys) >= 4:
            ac_atoms = [xyz for k in ac_keys for xyz in resmap[k]["heavy"]]
            d_asite = min_atom_dist(ac_atoms, g530["heavy"] + a1492["heavy"] + a1493["heavy"]) or 999.0
            d_psite = min_atom_dist(ac_atoms, c1400["heavy"]) if c1400 else 999.0
            trna_candidates.append((min(d_asite, d_psite), d_asite, d_psite, ch, ac_keys))

    # Pick the tRNA/ASL closest to the A-site decoding center (when closer to A-site than P-site and < 12 A),
    # otherwise closest to P-site C1400 (e.g. 8UX8, 8B0X where A-site is vacant).
    asite_trnas = [t for t in trna_candidates if t[1] < 12.0 and t[1] <= t[2]]
    if asite_trnas:
        asite_trnas.sort(key=lambda x: x[1])
        _, d_asite, d_psite, best_ch, _ = asite_trnas[0]
        site_assigned = "A-site"
    elif trna_candidates:
        trna_candidates.sort(key=lambda x: x[0])
        _, d_asite, d_psite, best_ch, _ = trna_candidates[0]
        site_assigned = "P-site"
    else:
        raise RuntimeError(f"No decoding tRNA/ASL chain detected in {pdb_id}")

    tmap = chain_residues[best_ch]
    loop_keys = sorted([k for k in tmap.keys() if 32 <= k[0] <= 38])
    loop_labels = [f"{k[0]}{k[1]}:{tmap[k]['comp']}" for k in loop_keys]

    def get_p(seq_no: int) -> Optional[np.ndarray]:
        if (seq_no, "") in tmap and "P" in tmap[(seq_no, "")]["atoms"]:
            return tmap[(seq_no, "")]["atoms"]["P"]
        return None

    p31, p32, p33, p37, p38, p39 = get_p(31), get_p(32), get_p(33), get_p(37), get_p(38), get_p(39)
    d_p31_p39 = dist3d(p31, p39) if (p31 is not None and p39 is not None) else None
    d_p32_p38 = dist3d(p32, p38) if (p32 is not None and p38 is not None) else None
    d_p33_p37 = dist3d(p33, p37) if (p33 is not None and p37 is not None) else None

    # Max intra-loop P-P span across all resolved phosphates in 32..38 (including 37A!)
    loop_ps = [tmap[k]["atoms"]["P"] for k in loop_keys if "P" in tmap[k]["atoms"]]
    max_loop_p_span = None
    if len(loop_ps) >= 2:
        max_loop_p_span = max(
            dist3d(loop_ps[i], loop_ps[j])
            for i in range(len(loop_ps))
            for j in range(i + 1, len(loop_ps))
        )

    # Flag chemical/antibiotic traps
    active_traps = {
        code: ANTIBIOTIC_AND_TRAP_CODES[code]
        for code in sorted(het_comp_ids)
        if code in ANTIBIOTIC_AND_TRAP_CODES
    }

    return {
        "c16s_chain": c16s,
        "trna_chain": best_ch,
        "decoding_site": site_assigned,
        "trna_resolved_nt": len(tmap),
        "anticodon_loop_32_38_resolved_nt": len(loop_keys),
        "has_insertion_37A_or_extra_nt": any(k[1] != "" for k in loop_keys) or len(loop_keys) >= 8,
        "anticodon_loop_residues": loop_labels,
        "d_A1492_A1493_C1p_A": round(d_1492_1493_c1p, 3),
        "d_A1492_G530_C1p_A": round(d_1492_530_c1p, 3),
        "d_A1493_G530_C1p_A": round(d_1493_530_c1p, 3),
        "d_monitoring_latch_min_A": round(d_latch_min, 3) if d_latch_min is not None else None,
        "d_asite_dc_to_anticodon_A": round(d_asite, 3),
        "d_psite_C1400_to_anticodon_A": round(d_psite, 3),
        "d_stem_P31_P39_A": round(d_p31_p39, 3) if d_p31_p39 is not None else None,
        "d_loop_P32_P38_A": round(d_p32_p38, 3) if d_p32_p38 is not None else None,
        "d_turn_P33_P37_A": round(d_p33_p37, 3) if d_p33_p37 is not None else None,
        "max_anticodon_loop_P_span_A": round(max_loop_p_span, 3) if max_loop_p_span is not None else None,
        "trap_ligands_detected": active_traps,
        "has_paromomycin_trap": "PAR" in active_traps,
        "has_gtp_analog_trap": any(k in active_traps for k in ("GCP", "GNP", "GSP")),
        "all_non_ion_hetatm": sorted(het_comp_ids),
    }


def run_pdb16_audit() -> Dict[str, Any]:
    entries: List[Dict[str, Any]] = []
    for item in PDB_PANEL:
        pid = item["pdb_id"]
        cif_path, sha, meta = fetch_pdb_cif_gz(pid)
        res_arr = meta.get("rcsb_entry_info", {}).get("resolution_combined", [None])
        resolution = float(res_arr[0]) if res_arr and res_arr[0] is not None else None
        method = meta.get("exptl", [{}])[0].get("method", "UNKNOWN")
        title = meta.get("struct", {}).get("title", "")

        geom = parse_70s_structure(pid, cif_path)
        rec = {
            "pdb_id": pid,
            "group": item["group"],
            "tRNA_label": item["tRNA_label"],
            "codon": item["codon"],
            "method": method,
            "resolution_A": round(resolution, 2) if resolution is not None else None,
            "title": title,
            "mmcif_sha256": sha,
            **geom,
        }
        entries.append(rec)
        print(
            f"  [{pid}] {item['group'][:10]} | {geom['decoding_site']} ch={geom['trna_chain']} "
            f"(loop_nt={geom['anticodon_loop_32_38_resolved_nt']}, P32-P38={geom['d_loop_P32_P38_A']}, "
            f"maxP={geom['max_anticodon_loop_P_span_A']}, latch={geom['d_monitoring_latch_min_A']}) | "
            f"traps={list(geom['trap_ligands_detected'].keys())}"
        )

    # Comparative statistics across complete-loop A-site quadruplet vs canonical triplet tRNAs
    quad_p32_38 = [e["d_loop_P32_P38_A"] for e in entries if e["group"] == "quadruplet_frameshift" and e["d_loop_P32_P38_A"] is not None]
    trip_p32_38 = [e["d_loop_P32_P38_A"] for e in entries if e["group"] == "triplet_control" and e["d_loop_P32_P38_A"] is not None]

    quad_maxp = [e["max_anticodon_loop_P_span_A"] for e in entries if e["group"] == "quadruplet_frameshift" and e["max_anticodon_loop_P_span_A"] is not None and e["anticodon_loop_32_38_resolved_nt"] >= 7]
    trip_maxp = [e["max_anticodon_loop_P_span_A"] for e in entries if e["group"] == "triplet_control" and e["max_anticodon_loop_P_span_A"] is not None and e["anticodon_loop_32_38_resolved_nt"] >= 7]

    quad_asite_latch = [e["d_monitoring_latch_min_A"] for e in entries if e["group"] == "quadruplet_frameshift" and e["decoding_site"] == "A-site" and e["d_monitoring_latch_min_A"] is not None]
    trip_asite_latch = [e["d_monitoring_latch_min_A"] for e in entries if e["group"] == "triplet_control" and e["decoding_site"] == "A-site" and e["d_monitoring_latch_min_A"] is not None]

    mw_p32_38 = stats.mannwhitneyu(quad_p32_38, trip_p32_38, alternative="two-sided")
    mw_maxp = stats.mannwhitneyu(quad_maxp, trip_maxp, alternative="two-sided")
    mw_latch = stats.mannwhitneyu(quad_asite_latch, trip_asite_latch, alternative="two-sided")

    # Matched antibiotic-trap pair audit: 4L47 (+PAR) vs 4LFZ (-PAR) on SufA6 + CCC-U
    e_4l47 = next(e for e in entries if e["pdb_id"] == "4L47")
    e_4lfz = next(e for e in entries if e["pdb_id"] == "4LFZ")

    summary = {
        "n_structures_total": len(entries),
        "n_quadruplet_frameshift": sum(1 for e in entries if e["group"] == "quadruplet_frameshift"),
        "n_triplet_controls": sum(1 for e in entries if e["group"] == "triplet_control"),
        "n_structures_with_chemical_traps": sum(1 for e in entries if len(e["trap_ligands_detected"]) > 0),
        "n_paromomycin_trapped": sum(1 for e in entries if e["has_paromomycin_trap"]),
        "n_8nt_extended_loop_detected": sum(1 for e in entries if e["has_insertion_37A_or_extra_nt"]),
        "P32_P38_neck_width_A": {
            "quadruplet_mean": round(float(np.mean(quad_p32_38)), 3),
            "quadruplet_sd": round(float(np.std(quad_p32_38, ddof=1)), 3),
            "quadruplet_n": len(quad_p32_38),
            "triplet_mean": round(float(np.mean(trip_p32_38)), 3),
            "triplet_sd": round(float(np.std(trip_p32_38, ddof=1)), 3),
            "triplet_n": len(trip_p32_38),
            "mannwhitney_p": round(float(mw_p32_38.pvalue), 5),
        },
        "max_loop_P_span_A_full_loops": {
            "quadruplet_mean": round(float(np.mean(quad_maxp)), 3),
            "quadruplet_sd": round(float(np.std(quad_maxp, ddof=1)), 3),
            "quadruplet_n": len(quad_maxp),
            "triplet_mean": round(float(np.mean(trip_maxp)), 3),
            "triplet_sd": round(float(np.std(trip_maxp, ddof=1)), 3),
            "triplet_n": len(trip_maxp),
            "mannwhitney_p": round(float(mw_maxp.pvalue), 5),
        },
        "asite_monitoring_latch_A1492_G530_min_A": {
            "quadruplet_mean": round(float(np.mean(quad_asite_latch)), 3),
            "quadruplet_sd": round(float(np.std(quad_asite_latch, ddof=1)), 3),
            "triplet_mean": round(float(np.mean(trip_asite_latch)), 3),
            "triplet_sd": round(float(np.std(trip_asite_latch, ddof=1)), 3),
            "mannwhitney_p": round(float(mw_latch.pvalue), 5),
        },
        "matched_paromomycin_control_4L47_vs_4LFZ": {
            "4L47_plus_PAR_latch_min_A": e_4l47["d_monitoring_latch_min_A"],
            "4LFZ_minus_PAR_latch_min_A": e_4lfz["d_monitoring_latch_min_A"],
            "4L47_plus_PAR_P32_P38_A": e_4l47["d_loop_P32_P38_A"],
            "4LFZ_minus_PAR_P32_P38_A": e_4lfz["d_loop_P32_P38_A"],
            "4L47_plus_PAR_dc_to_tRNA_A": e_4l47["d_asite_dc_to_anticodon_A"],
            "4LFZ_minus_PAR_dc_to_tRNA_A": e_4lfz["d_asite_dc_to_anticodon_A"],
        },
    }

    out = {
        "module": "module3_pdb_audit",
        "epistemic_tag": "[OBSERVED DATA]",
        "summary": summary,
        "structures": entries,
    }
    os.makedirs(RESULTS_DIR, exist_ok=True)
    out_path = os.path.join(RESULTS_DIR, "module3_pdb_audit.json")
    with open(out_path, "w", encoding="utf-8") as fh:
        json.dump(out, fh, indent=2)
    print(f"[Module 3] Completed 16-PDB 70S structural audit -> {out_path}")
    return out


if __name__ == "__main__":
    run_pdb16_audit()
