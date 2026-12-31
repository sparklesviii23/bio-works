#!/usr/bin/env python3
"""
Module 3: 12-PDB Cryo-EM & X-Ray Tumor-Biochemistry Structural & Hygiene Audit.
Panel: 4ZQK, 5GGS, 5WT9 (PD-1), 1I10 (LDHA), 6LZ0, 7CKO (MCT1 cryo-EM),
5WN8, 6E40 (IDO1), 4H2I (CD73), 2YDO, 5IU4 (A2AR), 6TXZ (TIM-3).

Author: Pomirleanu Vlad-Andrei
Run with PY_DATA.
Outputs: results/module3_pdb12_tme_biochemistry_audit.json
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
OUT_PATH = os.path.join(STUDY_DIR, "results", "module3_pdb12_tme_biochemistry_audit.json")
os.makedirs(PDB_CACHE, exist_ok=True)
os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)

WATER_BUF = {
    "HOH", "WAT", "GOL", "EDO", "PEG", "PGE", "SO4", "PO4", "CL", "NA", "K",
    "MG", "CA", "ZN", "MN", "FE", "ACE", "ACT", "DMS", "MES", "EPE", "TRS",
    "CIT", "MPD", "FMT", "BME", "CLR", "CHS", "PLM", "OLE", "LMT", "DDM", "GDN",
}

TARGETS = [
    {"pdb": "4ZQK", "target": "PD-1/PD-L1", "label": "Human PD-1 + PD-L1", "uniprot": "Q15116"},
    {"pdb": "5GGS", "target": "PD-1/Pembro", "label": "Human PD-1 + Pembrolizumab Fab", "uniprot": "Q15116"},
    {"pdb": "5WT9", "target": "PD-1/Nivo", "label": "Human PD-1 + Nivolumab Fab", "uniprot": "Q15116"},
    {"pdb": "1I10", "target": "LDHA", "label": "Human LDHA + NADH + oxamate", "uniprot": "P00338"},
    {"pdb": "6LZ0", "target": "MCT1", "label": "Human MCT1/CD147 + lactate", "uniprot": "P53985"},
    {"pdb": "7CKO", "target": "MCT1", "label": "Human MCT1/CD147 + AZD3965", "uniprot": "P53985"},
    {"pdb": "5WN8", "target": "IDO1", "label": "Human IDO1 + epacadostat", "uniprot": "P14902"},
    {"pdb": "6E40", "target": "IDO1", "label": "Human IDO1 + BMS-986205", "uniprot": "P14902"},
    {"pdb": "4H2I", "target": "CD73", "label": "Human CD73 + AMPCP (Zn2+)", "uniprot": "P21589"},
    {"pdb": "2YDO", "target": "A2AR", "label": "Human A2AR + adenosine", "uniprot": "P29274"},
    {"pdb": "5IU4", "target": "A2AR", "label": "Human A2AR + ZM241385", "uniprot": "P29274"},
    {"pdb": "6TXZ", "target": "TIM-3", "label": "Human TIM-3 IgV domain", "uniprot": "Q8TDQ0"},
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


def _dl(url, dest, min_bytes=5000):
    if os.path.exists(dest) and os.path.getsize(dest) >= min_bytes:
        return dest
    for attempt in range(4):
        r = subprocess.run(["curl", "-sfL", "--max-time", "60", url, "-o", dest], capture_output=True, text=True)
        if r.returncode == 0 and os.path.exists(dest) and os.path.getsize(dest) >= min_bytes:
            return dest
        time.sleep(2 ** attempt)
    raise RuntimeError(f"Failed downloading {url}")


def _split_cif(line):
    toks, i, n = [], 0, len(line)
    while i < n:
        c = line[i]
        if c in " \t\r\n":
            i += 1
        elif c in ("'", '"'):
            q = c
            j = i + 1
            while j < n and not (line[j] == q and (j + 1 == n or line[j + 1] in " \t\r\n")):
                j += 1
            toks.append(line[i + 1:j])
            i = j + 1
        else:
            j = i
            while j < n and line[j] not in " \t\r\n":
                j += 1
            toks.append(line[i:j])
            i = j
    return toks


def parse_cif(path):
    method = None
    resolution = None
    uniprots = set()
    mut_count = 0
    fusion_flag = False
    atoms, hets = [], []
    lines = open(path, encoding="utf-8", errors="ignore").readlines()
    i, n = 0, len(lines)
    while i < n:
        s = lines[i].strip()
        if s.startswith("_exptl.method "):
            t = _split_cif(s)
            if len(t) >= 2:
                method = t[1]
        elif s.startswith("_refine.ls_d_res_high "):
            t = _split_cif(s)
            if len(t) >= 2 and t[1] not in ("?", "."):
                try:
                    resolution = float(t[1])
                except ValueError:
                    pass
        elif s.startswith("_em_3d_reconstruction.resolution ") and resolution is None:
            t = _split_cif(s)
            if len(t) >= 2 and t[1] not in ("?", "."):
                try:
                    resolution = float(t[1])
                except ValueError:
                    pass
        elif s.startswith("_entity.pdbx_mutation ") and "loop_" not in lines[max(0, i - 4)]:
            t = _split_cif(s)
            if len(t) >= 2 and t[1] not in ("?", ".", "NO", "no", "NONE"):
                mut_count += len([x for x in re.split(r"[,;\s]+", t[1]) if re.match(r"^[A-Z]\d+[A-Z]$", x)])
        elif s == "loop_":
            i += 1
            hdrs = []
            while i < n and lines[i].strip().startswith("_"):
                hdrs.append(lines[i].strip())
                i += 1
            if not hdrs:
                continue
            pref = hdrs[0].split(".")[0]
            if pref == "_struct_ref":
                ia = hdrs.index("_struct_ref.pdbx_db_accession") if "_struct_ref.pdbx_db_accession" in hdrs else -1
                idb = hdrs.index("_struct_ref.db_name") if "_struct_ref.db_name" in hdrs else -1
                while i < n and not lines[i].strip().startswith(("#", "loop_", "_")):
                    raw = lines[i].strip()
                    if raw:
                        t = _split_cif(raw)
                        if len(t) >= len(hdrs) and ia >= 0 and (idb < 0 or t[idb] == "UNP") and t[ia] not in ("?", "."):
                            uniprots.add(t[ia])
                    i += 1
                continue
            elif pref == "_entity":
                im = hdrs.index("_entity.pdbx_mutation") if "_entity.pdbx_mutation" in hdrs else -1
                id_desc = hdrs.index("_entity.pdbx_description") if "_entity.pdbx_description" in hdrs else -1
                while i < n and not lines[i].strip().startswith(("#", "loop_", "_")):
                    raw = lines[i].strip()
                    if raw:
                        t = _split_cif(raw)
                        if len(t) >= len(hdrs):
                            if im >= 0 and t[im] not in ("?", ".", "NO", "no", "NONE"):
                                mut_count += len([x for x in re.split(r"[,;\s]+", t[im]) if re.match(r"^[A-Z]\d+[A-Z]$", x)])
                            if id_desc >= 0 and any(k in t[id_desc].upper() for k in ("APOCYTOCHROME", "BRIL", "T4 LYSOZYME", "ENDOLYSON")):
                                fusion_flag = True
                    i += 1
                continue
            elif pref == "_atom_site":
                h = {k: idx for idx, k in enumerate(hdrs)}
                ig, ie, ia = h.get("_atom_site.group_PDB", -1), h.get("_atom_site.type_symbol", -1), h.get("_atom_site.label_atom_id", -1)
                ir = h.get("_atom_site.auth_comp_id", h.get("_atom_site.label_comp_id", -1))
                ic = h.get("_atom_site.auth_asym_id", h.get("_atom_site.label_asym_id", -1))
                isq = h.get("_atom_site.auth_seq_id", h.get("_atom_site.label_seq_id", -1))
                ix, iy, iz = h.get("_atom_site.Cartn_x", -1), h.get("_atom_site.Cartn_y", -1), h.get("_atom_site.Cartn_z", -1)
                imod = h.get("_atom_site.pdbx_PDB_model_num", -1)
                while i < n and not lines[i].strip().startswith(("#", "loop_", "_")):
                    raw = lines[i].strip()
                    if raw:
                        t = _split_cif(raw)
                        if len(t) >= len(hdrs) and (imod < 0 or t[imod] in ("1", "?", ".")):
                            try:
                                r = (t[ig], t[ie], t[ia].strip('"'), t[ir], t[ic], t[isq], float(t[ix]), float(t[iy]), float(t[iz]))
                                (atoms if t[ig] == "ATOM" else hets).append(r)
                            except (ValueError, IndexError):
                                pass
                    i += 1
                continue
            else:
                while i < n and not lines[i].strip().startswith(("#", "loop_", "_")):
                    i += 1
                continue
        i += 1
    ligs = sorted({x[3] for x in hets if x[3] not in WATER_BUF})
    return {
        "method": method or "?",
        "resolution_A": resolution,
        "uniprots": sorted(uniprots),
        "mut_count": mut_count,
        "fusion_flag": fusion_flag,
        "ligs": ligs,
        "atoms": atoms,
        "hets": hets,
    }


def _pts(recs, cond):
    p = [[r[6], r[7], r[8]] for r in recs if cond(r)]
    return np.array(p, dtype=float) if p else np.zeros((0, 3), dtype=float)


def _min_d(a, b):
    if len(a) == 0 or len(b) == 0:
        return None
    d = a[:, None, :] - b[None, :, :]
    return float(np.sqrt(np.min(np.sum(d * d, axis=-1))))


def analyze(t, p):
    atoms, hets = p["atoms"], p["hets"]
    pdb = t["pdb"]
    metrics = {}

    if pdb in ("4ZQK", "5GGS", "5WT9"):
        # Count interface contacts <= 4.5 A between chain pairs
        chains = sorted({r[4] for r in atoms})
        # Use chain B vs A for 4ZQK, or smallest-residue PD-1 chain vs partner
        ch_counts = {c: len({r[5] for r in atoms if r[4] == c}) for c in chains}
        pd1_ch = "B" if pdb == "4ZQK" and "B" in chains else min(chains, key=lambda c: abs(ch_counts[c] - 120))
        pd1_pts = _pts(atoms, lambda r: r[4] == pd1_ch and r[1] != "H")
        other_pts = _pts(atoms, lambda r: r[4] != pd1_ch and r[1] != "H")
        # Count PD-1 residues within 4.5 A of partner
        near_res = 0
        for sq in {r[5] for r in atoms if r[4] == pd1_ch}:
            rp = _pts(atoms, lambda r, s=sq: r[4] == pd1_ch and r[5] == s and r[1] != "H")
            d = _min_d(rp, other_pts)
            if d is not None and d <= 4.5:
                near_res += 1
        metrics = {"pd1_chain": pd1_ch, "n_pd1_interface_residues_le_4p5A": near_res, "min_interface_dist_A": _min_d(pd1_pts, other_pts)}

    elif pdb == "1I10":
        his = _pts(atoms, lambda r: r[3] == "HIS" and r[5] in ("192", "193") and r[1] != "H")
        nai = _pts(hets, lambda r: r[3] in ("NAI", "NAD") and r[1] != "H")
        oxm = _pts(hets, lambda r: r[3] == "OXM" and r[1] != "H")
        metrics = {"dist_His193_to_NADH_A": _min_d(his, nai), "dist_His193_to_oxamate_A": _min_d(his, oxm), "dist_NADH_to_oxamate_A": _min_d(nai, oxm)}

    elif pdb in ("6LZ0", "7CKO"):
        ligs = [l for l in p["ligs"] if l not in ("NAG", "BMA")]
        lig_pts = _pts(hets, lambda r: r[3] in ligs and r[1] != "H")
        k38 = _pts(atoms, lambda r: r[5] in ("38", "309", "313") and r[1] != "H")
        n_near = 0
        if len(lig_pts) > 0:
            for r in atoms:
                if r[1] != "H" and _min_d(np.array([[r[6], r[7], r[8]]]), lig_pts) <= 4.5:
                    n_near += 1
        metrics = {"primary_ligand": ligs[0] if ligs else None, "n_pocket_atoms_le_4p5A": n_near, "dist_ligand_to_Lys38_Asp309_Arg313_A": _min_d(lig_pts, k38)}

    elif pdb in ("5WN8", "6E40"):
        hem_fe = _pts(hets, lambda r: r[3] == "HEM" and (r[1] == "FE" or r[2] == "FE"))
        ligs = [l for l in p["ligs"] if l != "HEM"]
        lig_pts = _pts(hets, lambda r: r[3] in ligs and r[1] != "H")
        metrics = {"primary_ligand": ligs[0] if ligs else None, "dist_heme_Fe_to_ligand_A": _min_d(hem_fe, lig_pts)}

    elif pdb == "4H2I":
        zns = _pts(hets, lambda r: r[3] == "ZN")
        d_zn = None
        if len(zns) >= 2:
            dists = [float(np.linalg.norm(zns[i] - zns[j])) for i in range(len(zns)) for j in range(i + 1, len(zns))]
            d_zn = min(dists)
        acp = _pts(hets, lambda r: r[3] in ("ACP", "AOP", "AMP", "A12") and r[1] != "H")
        metrics = {"n_Zn_ions": int(len(zns)), "min_Zn_Zn_dist_A": d_zn, "dist_Zn_to_AMPCP_A": _min_d(zns, acp)}

    elif pdb in ("2YDO", "5IU4"):
        lig_id = "ADN" if pdb == "2YDO" else "ZMA"
        lp = _pts(hets, lambda r: r[3] == lig_id and r[1] != "H")
        n253 = _pts(atoms, lambda r: r[5] == "253" and r[1] != "H")
        f168 = _pts(atoms, lambda r: r[5] == "168" and r[1] != "H")
        metrics = {"primary_ligand": lig_id, "dist_Asn253_to_ligand_A": _min_d(n253, lp), "dist_Phe168_to_ligand_A": _min_d(f168, lp)}

    elif pdb == "6TXZ":
        ca = _pts(hets, lambda r: r[3] == "CA")
        fg = _pts(atoms, lambda r: r[5] in ("114", "115", "116") and r[1] != "H")
        cc = _pts(atoms, lambda r: r[5] in ("61", "62", "63") and r[1] != "H")
        metrics = {"n_Ca_ions": int(len(ca)), "FG_CC_cleft_width_A": _min_d(fg, cc)}

    return {
        "pdb_id": pdb,
        "target": t["target"],
        "label": t["label"],
        "expected_uniprot": t["uniprot"],
        "uniprot_ids_in_cif": p["uniprots"],
        "exact_uniprot_present": t["uniprot"] in p["uniprots"],
        "method": p["method"],
        "resolution_A": p["resolution_A"],
        "ligands_nonbuffer": p["ligs"],
        "engineered_mutations_annotated": p["mut_count"],
        "fusion_protein_flag": p["fusion_flag"],
        "metrics": metrics,
    }


def main():
    recs = []
    for t in TARGETS:
        path = os.path.join(PDB_CACHE, f"{t['pdb']}.cif")
        _dl(f"https://files.rcsb.org/download/{t['pdb']}.cif", path)
        recs.append(analyze(t, parse_cif(path)))

    payload = {
        "module": "module3_pdb12_tme_biochemistry_audit",
        "author": "Pomirleanu Vlad-Andrei",
        "epistemic_tier": "[OBSERVED DATA]",
        "n_structures": len(recs),
        "hygiene_summary": {
            "engineered_mutation_pdbs": [r["pdb_id"] for r in recs if r["engineered_mutations_annotated"] > 0],
            "fusion_protein_pdbs": [r["pdb_id"] for r in recs if r["fusion_protein_flag"]],
        },
        "records": recs,
    }
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        json.dump(_clean(payload), fh, indent=2, allow_nan=False)
    print(f"OK: Module 3 saved ({len(recs)} PDBs) -> {OUT_PATH}")
    print(f"  Flags: mut={payload['hygiene_summary']['engineered_mutation_pdbs']} | fusion={payload['hygiene_summary']['fusion_protein_pdbs']}")
    for r in recs:
        print(f"  {r['pdb_id']} ({r['method']}, {r['resolution_A']}A) mut={r['engineered_mutations_annotated']} fus={r['fusion_protein_flag']} metrics={r['metrics']}")


if __name__ == "__main__":
    main()
