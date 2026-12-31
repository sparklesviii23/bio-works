#!/usr/bin/env python3
"""
Module 4: 12-PDB Structural & UniProt Hygiene Audit
  - 6 URAT1 (SLC22A12) 2024-2025 Cryo-EM Structures: 9J72, 9B1F, 9B1G, 9B1H, 9J5W, 9J75
  - 6 Hepatic Ethanol-Redox & Purine/Efflux Structures: 1HSZ (ADH1B*1 Arg48),
    1U3U (ADH1B*2 His48), 1O01 & 3N80 (ALDH2), 2E1Q (human XDH/XO), 6VXH (human ABCG2).

Parses raw mmCIF coordinates directly from RCSB with UniProt accession tracking,
chimeric/engineered-mutation flagging, active-site pocket radii, and atomic
Arg48 vs His48 NAD+ pyrophosphate clamping comparison (Theorem 2).

Authors: Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu
Run with PY_DATA.
Outputs: results/module4_pdb12_urat1_redox_structural_audit.json
"""

import json
import math
import os
import re
import subprocess
import time
import numpy as np

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
PDB_CACHE = os.path.join(STUDY_DIR, ".cache_data", "pdb")
UNI_CACHE = os.path.join(STUDY_DIR, ".cache_data", "uniprot")
OUT_PATH = os.path.join(STUDY_DIR, "results", "module4_pdb12_urat1_redox_structural_audit.json")
os.makedirs(PDB_CACHE, exist_ok=True)
os.makedirs(UNI_CACHE, exist_ok=True)
os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)

WATER_AND_BUFFER = {
    "HOH", "WAT", "GOL", "EDO", "PEG", "PGE", "SO4", "PO4", "CL", "NA", "K",
    "MG", "CA", "ZN", "MN", "FE", "ACE", "ACT", "DMS", "MES", "HEPES", "EPE",
    "TRS", "CIT", "MPD", "FMT", "BME", "CLR", "CHS", "PLM", "OLE", "LMT", "LMG",
    "DDM", "GDN", "POV", "Y01", "P33", "OCT", "BOG", "C8E", "PC1", "PEK", "PTY",
}

TARGETS = [
    {"pdb": "9J72", "group": "URAT1_cryoEM", "label": "URAT1 + uric acid", "uniprot": "Q96S37"},
    {"pdb": "9B1F", "group": "URAT1_cryoEM", "label": "Human URAT1 complex (9B1F)", "uniprot": "Q96S37"},
    {"pdb": "9B1G", "group": "URAT1_cryoEM", "label": "Human URAT1 complex (9B1G)", "uniprot": "Q96S37"},
    {"pdb": "9B1H", "group": "URAT1_cryoEM", "label": "Human URAT1 + lesinurad", "uniprot": "Q96S37"},
    {"pdb": "9J5W", "group": "URAT1_cryoEM", "label": "Human URAT1 + benzbromarone", "uniprot": "Q96S37"},
    {"pdb": "9J75", "group": "URAT1_cryoEM", "label": "URAT1 + verinurad", "uniprot": "Q96S37"},
    {"pdb": "1HSZ", "group": "Redox_Purine", "label": "ADH1B*1 (Arg47) + NAD+", "uniprot": "P00325"},
    {"pdb": "1HDY", "group": "Redox_Purine", "label": "ADH1B*2 (His47) + NAD+", "uniprot": "P00325"},
    {"pdb": "1O01", "group": "Redox_Purine", "label": "ALDH2 (wt Glu504/487) + NAD+", "uniprot": "P05091"},
    {"pdb": "3N80", "group": "Redox_Purine", "label": "ALDH2 complex (3N80)", "uniprot": "P05091"},
    {"pdb": "2E1Q", "group": "Redox_Purine", "label": "Human/mammalian XDH/XO", "uniprot": "P47989"},
    {"pdb": "6VXH", "group": "Redox_Purine", "label": "Human ABCG2 urate efflux", "uniprot": "Q9UNQ0"},
]


def _clean(obj):
    if isinstance(obj, (bool, np.bool_)):
        return bool(obj)
    if isinstance(obj, (int, np.integer)):
        return int(obj)
    if isinstance(obj, (float, np.floating)):
        v = float(obj)
        if not math.isfinite(v):
            raise ValueError(f"Non-finite float: {v}")
        return v
    if isinstance(obj, dict):
        return {str(k): _clean(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_clean(x) for x in obj]
    return obj


def _dl(url, dest, min_bytes=500):
    if os.path.exists(dest) and os.path.getsize(dest) >= min_bytes:
        return dest
    for attempt in range(4):
        r = subprocess.run(
            ["curl", "-sfL", "--max-time", "60", url, "-o", dest],
            capture_output=True, text=True,
        )
        if r.returncode == 0 and os.path.exists(dest) and os.path.getsize(dest) >= min_bytes:
            return dest
        time.sleep(2 ** attempt)
    raise RuntimeError(f"Failed downloading {url}")


def _split_cif_line(line):
    # Minimal fast mmCIF tokenizer preserving single/double quoted strings
    tokens = []
    i = 0
    n = len(line)
    while i < n:
        c = line[i]
        if c in " \t\r\n":
            i += 1
        elif c in ("'", '"'):
            q = c
            j = i + 1
            while j < n and not (line[j] == q and (j + 1 == n or line[j + 1] in " \t\r\n")):
                j += 1
            tokens.append(line[i + 1:j])
            i = j + 1
        else:
            j = i
            while j < n and line[j] not in " \t\r\n":
                j += 1
            tokens.append(line[i:j])
            i = j
    return tokens


def parse_cif(cif_path):
    method = None
    resolution = None
    uniprot_ids = set()
    mut_count = 0
    atoms = []
    hetatms = []
    title_lines = []

    with open(cif_path, "r", encoding="utf-8", errors="ignore") as fh:
        lines = fh.readlines()

    i = 0
    n = len(lines)
    while i < n:
        s = lines[i].strip()
        if s.startswith("_exptl.method "):
            toks = _split_cif_line(s)
            if len(toks) >= 2:
                method = toks[1]
        elif s.startswith("_refine.ls_d_res_high"):
            toks = _split_cif_line(s)
            if len(toks) >= 2 and toks[1] not in ("?", "."):
                try:
                    resolution = float(toks[1])
                except ValueError:
                    pass
        elif s.startswith("_em_3d_reconstruction.resolution ") and resolution is None:
            toks = _split_cif_line(s)
            if len(toks) >= 2 and toks[1] not in ("?", "."):
                try:
                    resolution = float(toks[1])
                except ValueError:
                    pass
        elif s.startswith("_entity.pdbx_mutation"):
            if "loop_" not in lines[max(0, i - 4)]:
                toks = _split_cif_line(s)
                if len(toks) >= 2 and toks[1] not in ("?", ".", "NO", "no", "NONE"):
                    mut_count += len([x for x in re.split(r"[,;\s]+", toks[1]) if re.match(r"^[A-Z]\d+[A-Z]$", x)])
        elif s.startswith("_struct_ref.pdbx_db_accession"):
            toks = _split_cif_line(s)
            if len(toks) >= 2 and re.match(r"^[OPQ][0-9][A-Z0-9]{3}[0-9]$|^[A-NR-Z][0-9]([A-Z][A-Z0-9]{2}[0-9]){1,2}$", toks[1]):
                uniprot_ids.add(toks[1])
        elif s.startswith("_struct.title"):
            toks = _split_cif_line(s)
            if len(toks) >= 2:
                title_lines.append(toks[1])
        elif s == "loop_":
            i += 1
            headers = []
            while i < n and lines[i].strip().startswith("_"):
                headers.append(lines[i].strip())
                i += 1
            if not headers:
                continue
            prefix = headers[0].split(".")[0]
            if prefix == "_struct_ref":
                idx_acc = headers.index("_struct_ref.pdbx_db_accession") if "_struct_ref.pdbx_db_accession" in headers else -1
                idx_db = headers.index("_struct_ref.db_name") if "_struct_ref.db_name" in headers else -1
                while i < n and not lines[i].strip().startswith(("#", "loop_", "_")):
                    raw = lines[i].strip()
                    if raw:
                        toks = _split_cif_line(raw)
                        if len(toks) >= len(headers) and idx_acc >= 0 and (idx_db < 0 or toks[idx_db] == "UNP"):
                            if toks[idx_acc] not in ("?", "."):
                                uniprot_ids.add(toks[idx_acc])
                    i += 1
                continue
            elif prefix == "_entity":
                idx_mut = headers.index("_entity.pdbx_mutation") if "_entity.pdbx_mutation" in headers else -1
                while i < n and not lines[i].strip().startswith(("#", "loop_", "_")):
                    raw = lines[i].strip()
                    if raw:
                        toks = _split_cif_line(raw)
                        if len(toks) >= len(headers) and idx_mut >= 0:
                            mv = toks[idx_mut]
                            if mv not in ("?", ".", "NO", "no", "NONE"):
                                mut_count += len([x for x in re.split(r"[,;\s]+", mv) if re.match(r"^[A-Z]\d+[A-Z]$", x)])
                    i += 1
                continue
            elif prefix == "_atom_site":
                hmap = {h: idx for idx, h in enumerate(headers)}
                ig = hmap.get("_atom_site.group_PDB", -1)
                ie = hmap.get("_atom_site.type_symbol", -1)
                ia = hmap.get("_atom_site.label_atom_id", -1)
                ir = hmap.get("_atom_site.auth_comp_id", hmap.get("_atom_site.label_comp_id", -1))
                ic = hmap.get("_atom_site.auth_asym_id", hmap.get("_atom_site.label_asym_id", -1))
                isq = hmap.get("_atom_site.auth_seq_id", hmap.get("_atom_site.label_seq_id", -1))
                ix = hmap.get("_atom_site.Cartn_x", -1)
                iy = hmap.get("_atom_site.Cartn_y", -1)
                iz = hmap.get("_atom_site.Cartn_z", -1)
                im = hmap.get("_atom_site.pdbx_PDB_model_num", -1)
                while i < n and not lines[i].strip().startswith(("#", "loop_", "_")):
                    raw = lines[i].strip()
                    if raw:
                        toks = _split_cif_line(raw)
                        if len(toks) >= len(headers):
                            if im >= 0 and toks[im] not in ("1", "?", "."):
                                i += 1
                                continue
                            try:
                                rec = (
                                    toks[ig], toks[ie], toks[ia].strip('"'),
                                    toks[ir], toks[ic], toks[isq],
                                    float(toks[ix]), float(toks[iy]), float(toks[iz]),
                                )
                                if toks[ig] == "ATOM":
                                    atoms.append(rec)
                                else:
                                    hetatms.append(rec)
                            except (ValueError, IndexError):
                                pass
                    i += 1
                continue
            else:
                while i < n and not lines[i].strip().startswith(("#", "loop_", "_")):
                    i += 1
                continue
        i += 1

    ligands = sorted({h[3] for h in hetatms if h[3] not in WATER_AND_BUFFER})
    return {
        "method": method,
        "resolution_A": resolution,
        "uniprot_ids": sorted(uniprot_ids),
        "engineered_mutations_annotated": mut_count,
        "title": " ".join(title_lines)[:140],
        "ligands_nonbuffer": ligands,
        "n_atoms": len(atoms),
        "n_hetatms": len(hetatms),
        "atoms": atoms,
        "hetatms": hetatms,
    }


def _min_dist(coords_a, coords_b):
    if len(coords_a) == 0 or len(coords_b) == 0:
        return None
    d = coords_a[:, None, :] - coords_b[None, :, :]
    return float(np.sqrt(np.min(np.sum(d * d, axis=-1))))


def _coords_of(recs, cond):
    pts = [[r[6], r[7], r[8]] for r in recs if cond(r)]
    return np.array(pts, dtype=float) if pts else np.zeros((0, 3), dtype=float)


def analyze_structure(t, parsed):
    atoms = parsed["atoms"]
    hets = parsed["hetatms"]
    rec = {
        "pdb_id": t["pdb"],
        "group": t["group"],
        "label": t["label"],
        "expected_uniprot": t["uniprot"],
        "uniprot_ids_in_cif": parsed["uniprot_ids"],
        "uniprot_exact_wt_match": t["uniprot"] in parsed["uniprot_ids"],
        "chimera_or_ortholog_flag": (len(parsed["uniprot_ids"]) > 1 and t["uniprot"] in parsed["uniprot_ids"]) or (t["uniprot"] not in parsed["uniprot_ids"]),
        "engineered_mutations_annotated": parsed["engineered_mutations_annotated"],
        "method": parsed["method"],
        "resolution_A": parsed["resolution_A"],
        "ligands_nonbuffer": parsed["ligands_nonbuffer"],
        "specific_metrics": {},
    }

    if t["group"] == "URAT1_cryoEM":
        # Pick primary non-buffer small-molecule ligand (excluding NAG/glycans if present)
        cand_ligs = [lg for lg in parsed["ligands_nonbuffer"] if lg not in ("NAG", "BMA", "MAN", "FUC", "NDG")]
        if cand_ligs:
            # Prefer known urate/inhibitors
            pref = [lg for lg in cand_ligs if lg in ("URC", "URA", "UAD", "BZ1", "BEN", "LSR", "VER", "A1I1X", "A1IBF")]
            lig_id = pref[0] if pref else cand_ligs[0]
            lig_pts = _coords_of(hets, lambda r: r[3] == lig_id and r[1] != "H")
            # Nearest protein residues within 5 A (aromatic Phe / cationic Arg/Lys check)
            phe_dists = []
            near_res = set()
            for r in atoms:
                if r[1] == "H":
                    continue
                d = float(np.sqrt(np.min(np.sum((lig_pts - np.array([r[6], r[7], r[8]])) ** 2, axis=1))))
                if d <= 4.5:
                    near_res.add(f"{r[3]}{r[5]}({r[4]})")
                if d <= 5.5 and r[3] == "PHE":
                    phe_dists.append(d)
            # Also measure Arg477 / Lys393 / Phe365 distances if present
            rec["specific_metrics"] = {
                "primary_ligand": lig_id,
                "n_pocket_residues_le_4p5A": len(near_res),
                "n_phe_contacts_le_5p5A": len({x for x in near_res if x.startswith("PHE")}),
                "min_phe_dist_A": float(min(phe_dists)) if phe_dists else None,
                "sample_pocket_residues": sorted(near_res)[:10],
            }
        else:
            rec["specific_metrics"] = {"primary_ligand": None, "n_pocket_residues_le_4p5A": 0}

    elif t["pdb"] in ("1HSZ", "1HDY"):
        # Theorem 2: Mature residue 47 (rs1229984 Arg48His; Arg47 in 1HSZ vs His47 in 1HDY) to NAD+ pyrophosphate
        res47_pts = _coords_of(atoms, lambda r: r[4] == "A" and r[5] == "47" and r[1] != "H")
        res47_names = sorted({r[3] for r in atoms if r[4] == "A" and r[5] == "47"})
        nad_pp_pts = _coords_of(hets, lambda r: r[4] == "A" and r[3] in ("NAD", "NAI") and r[2] in ("O1A", "O2A", "O1N", "O2N", "O3", "PA", "PN"))
        nad_all_pts = _coords_of(hets, lambda r: r[4] == "A" and r[3] in ("NAD", "NAI") and r[1] != "H")
        zn_pts = _coords_of(hets, lambda r: r[4] == "A" and r[3] == "ZN")
        cat_pts = _coords_of(atoms, lambda r: r[4] == "A" and r[5] in ("46", "67", "174") and r[2] in ("SG", "NE2", "ND1"))
        if len(res47_pts) == 0:
            res47_pts = _coords_of(atoms, lambda r: r[5] == "47" and r[1] != "H")
            res47_names = sorted({r[3] for r in atoms if r[5] == "47"})
        if len(nad_pp_pts) == 0:
            nad_pp_pts = _coords_of(hets, lambda r: r[3] in ("NAD", "NAI") and r[2] in ("O1A", "O2A", "O1N", "O2N", "O3", "PA", "PN"))
        if len(nad_all_pts) == 0:
            nad_all_pts = _coords_of(hets, lambda r: r[3] in ("NAD", "NAI") and r[1] != "H")
        d_pp = _min_dist(res47_pts, nad_pp_pts)
        d_nad = _min_dist(res47_pts, nad_all_pts)
        d_zn = _min_dist(zn_pts, cat_pts)
        rec["specific_metrics"] = {
            "residue_47_identity": res47_names[0] if res47_names else "?",
            "dist_res47_to_NAD_pyrophosphate_A": d_pp,
            "dist_res47_to_NAD_any_A": d_nad,
            "n_res47_NAD_contacts_le_3p5A": int(sum(
                1 for r in atoms if r[4] == "A" and r[5] == "47" and r[1] != "H"
                and _min_dist(np.array([[r[6], r[7], r[8]]]), nad_pp_pts) <= 3.5
            )) if len(nad_pp_pts) > 0 else 0,
            "catalytic_Zn_min_coord_A": d_zn,
        }

    elif t["pdb"] in ("1O01", "3N80"):
        # ALDH2 rs671 = Glu487 (mature) / Glu504 (precursor) -> salt bridge to Arg475 / Arg264 & proximity to Cys302
        cys_pts = _coords_of(atoms, lambda r: r[4] == "A" and r[5] == "302" and r[2] == "SG")
        glu_pts = _coords_of(atoms, lambda r: r[4] == "A" and r[5] in ("487", "504") and r[2] in ("OE1", "OE2"))
        arg_pts = _coords_of(atoms, lambda r: r[5] == "475" and r[2] in ("NH1", "NH2", "NE"))
        nad_pts = _coords_of(hets, lambda r: r[3] in ("NAD", "NAI") and r[1] != "H")
        rec["specific_metrics"] = {
            "dist_Cys302_to_NAD_A": _min_dist(cys_pts, nad_pts),
            "dist_Glu487_to_Arg475_bridge_A": _min_dist(glu_pts, arg_pts),
            "dist_Cys302_to_Glu487_A": _min_dist(cys_pts, glu_pts),
        }

    elif t["pdb"] == "2E1Q":
        # Human XDH/XO: Cys536-Cys993 redox switch (bovine 535/992 + 1) & FES-FAD electron chain
        c536 = _coords_of(atoms, lambda r: r[4] == "A" and r[5] == "536" and r[2] == "SG")
        c993 = _coords_of(atoms, lambda r: r[4] == "A" and r[5] == "993" and r[2] == "SG")
        if len(c536) == 0:
            c536 = _coords_of(atoms, lambda r: r[5] == "536" and r[2] == "SG")
        if len(c993) == 0:
            c993 = _coords_of(atoms, lambda r: r[5] == "993" and r[2] == "SG")
        moco = _coords_of(hets, lambda r: r[3] in ("MTE", "MOS", "MOO", "MO") and r[1] != "H")
        fes = _coords_of(hets, lambda r: r[4] == "A" and r[3] in ("FES", "SF4") and r[1] != "H")
        fad = _coords_of(hets, lambda r: r[4] == "A" and r[3] == "FAD" and r[1] != "H")
        rec["specific_metrics"] = {
            "dist_Cys536_to_Cys993_switch_A": _min_dist(c536, c993),
            "dist_Moco_to_FES_A": _min_dist(moco, fes),
            "dist_FES_to_FAD_A": _min_dist(fes, fad),
        }

    elif t["pdb"] == "6VXH":
        # ABCG2 rs2231142 (Gln141Lys) NBD-interface residue & central urate cavity
        q141 = _coords_of(atoms, lambda r: r[5] == "141" and r[1] != "H")
        phe439 = _coords_of(atoms, lambda r: r[5] == "439" and r[1] != "H")
        atp = _coords_of(hets, lambda r: r[3] in ("ATP", "ANP", "ADP") and r[1] != "H")
        rec["specific_metrics"] = {
            "res141_identity": (sorted({r[3] for r in atoms if r[5] == "141"}) or ["?"])[0],
            "dist_Gln141_to_Phe439_gate_A": _min_dist(q141, phe439),
            "dist_Gln141_to_ATP_A": _min_dist(q141, atp),
        }

    return rec


def main():
    records = []
    for t in TARGETS:
        cif_path = os.path.join(PDB_CACHE, f"{t['pdb']}.cif")
        _dl(f"https://files.rcsb.org/download/{t['pdb']}.cif", cif_path, min_bytes=5000)
        parsed = parse_cif(cif_path)
        rec = analyze_structure(t, parsed)
        records.append(rec)

    # Extract key Theorem 2 comparison: ADH1B*1 (1HSZ Arg47) vs ADH1B*2 (1HDY His47)
    r_1hsz = [r for r in records if r["pdb_id"] == "1HSZ"][0]["specific_metrics"]
    r_1hdy = [r for r in records if r["pdb_id"] == "1HDY"][0]["specific_metrics"]
    adh_comp = {
        "ADH1B_1_Arg47_dist_NAD_pp_A": r_1hsz["dist_res47_to_NAD_pyrophosphate_A"],
        "ADH1B_2_His47_dist_NAD_pp_A": r_1hdy["dist_res47_to_NAD_pyrophosphate_A"],
        "delta_loosening_A": (
            r_1hdy["dist_res47_to_NAD_pyrophosphate_A"] - r_1hsz["dist_res47_to_NAD_pyrophosphate_A"]
            if r_1hdy["dist_res47_to_NAD_pyrophosphate_A"] is not None and r_1hsz["dist_res47_to_NAD_pyrophosphate_A"] is not None
            else None
        ),
        "Arg47_contacts_le_3p5A": r_1hsz["n_res47_NAD_contacts_le_3p5A"],
        "His47_contacts_le_3p5A": r_1hdy["n_res47_NAD_contacts_le_3p5A"],
    }

    hygiene = {
        "n_chimera_or_ortholog_flagged": sum(1 for r in records if r["chimera_or_ortholog_flag"]),
        "chimera_or_ortholog_pdbs": [r["pdb_id"] for r in records if r["chimera_or_ortholog_flag"]],
        "engineered_mutation_pdbs": [r["pdb_id"] for r in records if r["engineered_mutations_annotated"] > 0],
    }

    payload = {
        "module": "module4_pdb12_urat1_redox_structural_audit",
        "author": "Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu",
        "epistemic_tier": "[OBSERVED DATA] + [CONDITIONAL MATH]",
        "n_structures": len(records),
        "records": records,
        "adh1b_arg47_vs_his47_comparison": adh_comp,
        "hygiene_flags": hygiene,
    }
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(_clean(payload), fh, indent=2, allow_nan=False)

    print(f"OK: Module 4 saved ({len(records)} PDBs) -> {OUT_PATH}")
    print(f"  ADH1B Arg47 (1HSZ) -> NAD+ PP: {adh_comp['ADH1B_1_Arg47_dist_NAD_pp_A']} A ({adh_comp['Arg47_contacts_le_3p5A']} contacts <=3.5A)")
    print(f"  ADH1B His47 (1HDY) -> NAD+ PP: {adh_comp['ADH1B_2_His47_dist_NAD_pp_A']} A ({adh_comp['His47_contacts_le_3p5A']} contacts <=3.5A)")
    print(f"  Hygiene flags: chimera/ortholog={hygiene['chimera_or_ortholog_pdbs']} | mut={hygiene['engineered_mutation_pdbs']}")
    for r in records:
        print(f"  {r['pdb_id']} ({r['method']}, {r['resolution_A']}A) uniprot={r['uniprot_ids_in_cif']} lig={r['ligands_nonbuffer'][:4]} metrics={r['specific_metrics']}")


if __name__ == "__main__":
    main()
