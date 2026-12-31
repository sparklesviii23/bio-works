"""Stream and audit single-nucleus human cohorts H4A (ROSMAP 427) and H4B (Allen SEA-AD 84).

Uses temporary directories exclusively and deletes every raw .h5ad immediately after slicing
the ~275 target genes (75 mechanistic panel genes + 200 expressed background genes).
Saves compact donor-by-cell-type pseudobulk tables (< 3 MB combined):
  - data/rosmap427_snrna_pseudobulk.csv.gz  (427 PFC donors, 2,327,742 nuclei, 6 strata + Bulk_All)
  - data/seaad84_snrna_pseudobulk.csv.gz    (84 multiregion donors, ~5 cell strata across 3 region groups)
Updates results/source_inventory.json cleanly without modifying existing cohort entries.
"""

from __future__ import annotations

import concurrent.futures as cf
import gzip
import io
import json
import struct
import subprocess
import tempfile
import zlib
from pathlib import Path
from typing import Dict, List, Set, Tuple

import numpy as np
import pandas as pd

from src.common import ALL_PANEL_GENES, DATA, LEGACY_TO_HGNC, RESULTS, ROOT, read_json, sha256_file, write_json

UCSC_BASE = "https://cells.ucsc.edu/rosmap-ad-aging-brain/ad-aging-brain/"
BROAD_META = "https://personal.broadinstitute.org/cboix/ad427_data/Data/Metadata/individual_metadata_deidentified.tsv"
MATHYS24_ZIP = "https://pmc-oa-opendata.s3.amazonaws.com/PMC11338834.1/41586_2024_7606_MOESM3_ESM.zip"
MATHYS24_T1_OFF = 66292
MATHYS24_T1_COMP = 2661

SEAAD_S3 = "https://sea-ad-single-cell-profiling.s3.amazonaws.com/"
ADULT_DATA = ROOT.parent / "amyloid-paradox-identifiability" / "full_mechanism_lab" / "adult" / "data"

ASSOC_REGIONS = {"MTG", "DFC", "ITG", "STG", "AnG", "FI"}
HIPP_EC_REGIONS = {"HIP", "MEC", "LEC"}
OCCIP_REGIONS = {"V1C"}


def _curl_bytes(url: str, byte_range: str | None = None, timeout: int = 120) -> bytes:
    cmd = ["curl", "-fsSL", "--retry", "4", "--retry-delay", "1", "--max-time", str(timeout)]
    if byte_range is not None:
        cmd += ["--range", byte_range]
    cmd.append(url)
    res = subprocess.run(cmd, check=True, capture_output=True)
    return res.stdout


def _curl_file(url: str, dest: Path, timeout: int = 420) -> Path:
    tmp = dest.with_suffix(dest.suffix + ".part")
    subprocess.run(
        ["curl", "-fsSL", "--retry", "4", "--retry-delay", "2", "--max-time", str(timeout), "-o", str(tmp), url],
        check=True,
    )
    tmp.rename(dest)
    return dest


def _reverse_legacy_map() -> Dict[str, List[str]]:
    rev: Dict[str, List[str]] = {}
    for old_sym, new_sym in LEGACY_TO_HGNC.items():
        rev.setdefault(new_sym, []).append(old_sym)
    return rev


def _resolve_gene_keys(keep_genes: List[str], available_keys: Set[str]) -> Dict[str, str]:
    """Return mapping {canonical_gene: raw_key_in_matrix}."""
    rev = _reverse_legacy_map()
    resolved: Dict[str, str] = {}
    avail_upper: Dict[str, str] = {}
    for k in available_keys:
        avail_upper.setdefault(k.upper(), k)
    for g in keep_genes:
        if g in available_keys:
            resolved[g] = g
        elif g.upper() in avail_upper:
            resolved[g] = avail_upper[g.upper()]
        else:
            for alt in rev.get(g, []):
                if alt in available_keys:
                    resolved[g] = alt
                    break
                if alt.upper() in avail_upper:
                    resolved[g] = avail_upper[alt.upper()]
                    break
    return resolved


def _fetch_mathys24_subcohort_map() -> Dict[str, str]:
    """Read 48-donor multiregion clinicalDiag+pathAD map from PMC11338834 ZIP via HTTP byte-range."""
    chunk = _curl_bytes(MATHYS24_ZIP, f"{MATHYS24_T1_OFF}-{MATHYS24_T1_OFF + MATHYS24_T1_COMP + 256}", timeout=60)
    lfn_len, lex_len = struct.unpack_from("<HH", chunk, 26)
    comp_method, = struct.unpack_from("<H", chunk, 8)
    raw_comp = chunk[30 + lfn_len + lex_len : 30 + lfn_len + lex_len + MATHYS24_T1_COMP]
    txt = zlib.decompress(raw_comp, -15) if comp_method == 8 else raw_comp
    t1 = pd.read_csv(io.BytesIO(txt), sep="\t")
    u = t1[["subject", "pathAD", "clinicalDiag"]].drop_duplicates()
    assert len(u) == 48, f"Expected 48 unique donors in Mathys 2024 Table 1, got {len(u)}"
    out: Dict[str, str] = {}
    for _, row in u.iterrows():
        pa = str(row["pathAD"]).strip()
        cd = str(row["clinicalDiag"]).strip()
        if pa == "AD" and cd == "no dementia":
            grp = "AsymAD"
        elif pa == "AD" and cd == "AD dementia":
            grp = "Symptomatic_AD"
        elif pa == "non-AD" and cd == "no dementia":
            grp = "Control"
        else:
            grp = "Other_NonAD_Dementia"
        out[str(row["subject"]).strip()] = grp
    return out


def _fetch_rosmap427(keep_genes: List[str]) -> Dict[str, object]:
    print("H4A [ROSMAP 427]: downloading UCSC dataset metadata and cell-level arrays...", flush=True)
    conf = json.loads(_curl_bytes(UCSC_BASE + "dataset.json", timeout=60))
    offsets = json.loads(_curl_bytes(UCSC_BASE + "exprMatrix.json", timeout=90))
    assert conf["matrixArrType"] == "Uint32" and conf["unit"] == "UMI counts"
    n_cells = int(conf["sampleCount"])

    def _read_meta_field(name: str) -> np.ndarray | pd.Categorical:
        mf = next(r for r in conf["metaFields"] if r["name"] == name)
        b = _curl_bytes(UCSC_BASE + "metaFields/" + name + ".bin.gz", timeout=120)
        v = np.frombuffer(gzip.decompress(b), dtype=mf["arrType"].lower())
        assert len(v) == n_cells, f"{name}: len {len(v)} != {n_cells}"
        if "valCounts" in mf:
            cats = [t[0] for t in mf["valCounts"]]
            assert np.array_equal(np.bincount(v, minlength=len(cats)), [t[1] for t in mf["valCounts"]])
            return pd.Categorical.from_codes(v, categories=cats)
        return v

    indiv = _read_meta_field("Individual")
    cell_type = _read_meta_field("Cell_Type")
    major_type = _read_meta_field("Major_Cell_Type")
    n_counts = _read_meta_field("n_counts").astype(np.float64)
    assert np.isfinite(n_counts).all() and np.min(n_counts) >= 0

    donors_sorted = sorted(str(x) for x in indiv.categories)
    assert len(donors_sorted) == 427, f"Expected 427 donors, got {len(donors_sorted)}"
    donor_map = {d: i for i, d in enumerate(donors_sorted)}
    donor_codes = np.array([donor_map[str(c)] for c in indiv.categories], dtype=np.int32)[indiv.codes]

    strata = ["RORB_Exc", "Other_Exc", "Inh", "Mic", "Ast", "Oli"]
    n_strata = len(strata)
    ct_cats = [str(c) for c in cell_type.categories]
    mj_cats = [str(c) for c in major_type.categories]
    ct_is_rorb = np.array(["RORB" in c for c in ct_cats], dtype=bool)
    rorb_mask = ct_is_rorb[cell_type.codes]

    mj_code_to_stratum = np.full(len(mj_cats), -1, dtype=np.int32)
    for i, m in enumerate(mj_cats):
        if m == "Inh":
            mj_code_to_stratum[i] = 2
        elif m == "Mic":
            mj_code_to_stratum[i] = 3
        elif m == "Ast":
            mj_code_to_stratum[i] = 4
        elif m == "Oli":
            mj_code_to_stratum[i] = 5
        elif m == "Exc":
            mj_code_to_stratum[i] = 1  # default Other_Exc, overridden by rorb_mask below

    stratum_idx = mj_code_to_stratum[major_type.codes].copy()
    stratum_idx[(stratum_idx == 1) & rorb_mask] = 0

    valid_st = stratum_idx >= 0
    ds_idx = np.where(valid_st, donor_codes * n_strata + stratum_idx, -1).astype(np.int32)
    n_ds = len(donors_sorted) * n_strata

    # Precompute true genome-wide UMI & nuclei counts per (donor, stratum) and per Bulk_All
    ds_nuclei = np.bincount(ds_idx[valid_st], minlength=n_ds).astype(np.int64)
    ds_umi = np.bincount(ds_idx[valid_st], weights=n_counts[valid_st], minlength=n_ds).astype(np.float64)
    bulk_nuclei = np.bincount(donor_codes, minlength=len(donors_sorted)).astype(np.int64)
    bulk_umi = np.bincount(donor_codes, weights=n_counts, minlength=len(donors_sorted)).astype(np.float64)

    resolved = _resolve_gene_keys(keep_genes, set(offsets.keys()))
    panel_found = sorted(set(resolved.keys()) & set(ALL_PANEL_GENES))
    print(f"H4A [ROSMAP 427]: resolved {len(resolved)}/{len(keep_genes)} genes ({len(panel_found)}/75 panel). Streaming byte ranges...", flush=True)
    if len(panel_found) < 60:
        raise RuntimeError(f"Too few panel genes resolved in ROSMAP: {len(panel_found)}/75")

    gene_list = sorted(resolved.keys())
    ds_mat = np.zeros((n_ds, len(gene_list)), dtype=np.float64)
    bulk_mat = np.zeros((len(donors_sorted), len(gene_list)), dtype=np.float64)

    valid_pos = np.where(valid_st)[0]
    ds_valid = ds_idx[valid_pos]
    expr_url = UCSC_BASE + "exprMatrix.bin"

    def _fetch_one_gene(args: Tuple[int, str, str]) -> Tuple[int, np.ndarray, np.ndarray]:
        gi, canon, raw_key = args
        pos, length = offsets[raw_key]
        raw = _curl_bytes(expr_url, f"{pos}-{pos + length - 1}", timeout=90)
        if len(raw) != length:
            raise RuntimeError(f"Byte length mismatch for {raw_key}: {len(raw)} != {length}")
        dec = zlib.decompress(raw)
        w = int.from_bytes(dec[:2], "little")
        emb = dec[2 : 2 + w].decode("utf-8")
        if emb != raw_key:
            raise RuntimeError(f"Embedded gene name mismatch: {emb} != {raw_key}")
        vals = np.frombuffer(dec, dtype="<u4", offset=w + 2)
        if len(vals) != n_cells:
            raise RuntimeError(f"Vector length mismatch for {raw_key}: {len(vals)} != {n_cells}")
        vf = vals.astype(np.float64)
        s_ds = np.bincount(ds_valid, weights=vf[valid_pos], minlength=n_ds)
        s_bulk = np.bincount(donor_codes, weights=vf, minlength=len(donors_sorted))
        return gi, s_ds, s_bulk

    tasks = [(i, g, resolved[g]) for i, g in enumerate(gene_list)]
    done = 0
    with cf.ThreadPoolExecutor(max_workers=10) as ex:
        for gi, s_ds, s_bulk in ex.map(_fetch_one_gene, tasks):
            ds_mat[:, gi] = s_ds
            bulk_mat[:, gi] = s_bulk
            done += 1
            if done % 50 == 0 or done == len(tasks):
                print(f"  ROSMAP genes fetched: {done}/{len(tasks)}", flush=True)

    # Donor metadata + 48-donor clinical subcohort labels
    clin = pd.read_csv(io.BytesIO(_curl_bytes(BROAD_META, timeout=60)), sep="\t")
    assert set(donors_sorted) == set(clin["subject"].astype(str)), "Donor mismatch with Broad metadata"
    sub_map = _fetch_mathys24_subcohort_map()
    clin["age_bin"] = clin["age_death"].map({"(70,75]": 1, "(75,80]": 2, "(80,85]": 3, "(85,90]": 4, "90+": 5})
    clin["path_ad"] = (clin["Pathologic_diagnosis_of_AD"].astype(str).str.lower() == "yes").astype(int)
    clin["donor"] = clin["subject"].astype(str).map({s: f"P{i:03d}" for i, s in enumerate(donors_sorted)})
    clin["clinical_subcohort_group"] = clin["subject"].astype(str).map(lambda s: sub_map.get(s, "not_in_48donor_subcohort"))
    meta_by_d = clin.set_index("subject").loc[donors_sorted]

    # Build filtered normalized table: require nuclei >= 10 and total_umi >= 5000
    rows_meta: List[Dict[str, object]] = []
    rows_expr: List[np.ndarray] = []
    for di, subj in enumerate(donors_sorted):
        mr = meta_by_d.loc[subj]
        base_m = {
            "donor": str(mr["donor"]),
            "msex": int(mr["msex"]),
            "age_bin": int(mr["age_bin"]),
            "pmi": float(mr["pmi"]) if pd.notna(mr["pmi"]) else -1.0,
            "path_ad": int(mr["path_ad"]),
            "clinical_subcohort_group": str(mr["clinical_subcohort_group"]),
        }
        for si, sname in enumerate(strata):
            k = di * n_strata + si
            nuc = int(ds_nuclei[k])
            umi = float(ds_umi[k])
            if nuc >= 10 and umi >= 5000.0:
                rows_meta.append({**base_m, "stratum": sname, "nuclei": nuc, "total_umi": round(umi, 1)})
                rows_expr.append(np.log2((ds_mat[k] / umi) * 1e6 + 1.0))
        bnuc = int(bulk_nuclei[di])
        bumi = float(bulk_umi[di])
        if bnuc >= 10 and bumi >= 5000.0:
            rows_meta.append({**base_m, "stratum": "Bulk_All", "nuclei": bnuc, "total_umi": round(bumi, 1)})
            rows_expr.append(np.log2((bulk_mat[di] / bumi) * 1e6 + 1.0))

    meta_df = pd.DataFrame(rows_meta)
    expr_df = pd.DataFrame(np.vstack(rows_expr), columns=gene_list)
    full_df = pd.concat([meta_df, expr_df], axis=1)
    out_p = DATA / "rosmap427_snrna_pseudobulk.csv.gz"
    full_df.to_csv(out_p, index=False, compression="gzip", float_format="%.4f")

    stratum_nuclei = {
        s: int(np.sum(stratum_idx == si)) for si, s in enumerate(strata)
    }
    stratum_nuclei["Bulk_All"] = int(n_cells)
    sub_counts = meta_by_d["clinical_subcohort_group"].value_counts().to_dict()

    return {
        "file": f"data/{out_p.name}",
        "sha256": sha256_file(out_p),
        "n_unique_donors": int(len(donors_sorted)),
        "n_total_nuclei": int(n_cells),
        "n_rows_retained": int(len(full_df)),
        "n_genes_extracted": int(len(gene_list)),
        "n_panel_found": int(len(panel_found)),
        "missing_panel_genes": sorted(set(ALL_PANEL_GENES) - set(panel_found)),
        "stratum_nuclei_total": stratum_nuclei,
        "stratum_donors_retained": full_df["stratum"].value_counts().to_dict(),
        "path_ad_counts": {"AD": int(meta_by_d["path_ad"].sum()), "NonAD": int((meta_by_d["path_ad"] == 0).sum())},
        "mathys24_subcohort_counts": {str(k): int(v) for k, v in sub_counts.items()},
        "size_bytes": int(out_p.stat().st_size),
    }


def _hread(z):
    import h5py

    if isinstance(z, h5py.Dataset):
        return z.asstr()[:] if z.dtype.kind == "O" else z[:]
    c = z["categories"]
    return np.array(pd.Categorical.from_codes(z["codes"][:], categories=c.asstr()[:] if c.dtype.kind == "O" else c[:]))


def _region_group(r: str) -> str | None:
    if r in ASSOC_REGIONS:
        return "Assoc_Cortex"
    if r in HIPP_EC_REGIONS:
        return "Hipp_EC"
    if r in OCCIP_REGIONS:
        return "V1C_Occipital"
    return None


def _fetch_seaad84(keep_genes: List[str]) -> Dict[str, object]:
    import h5py

    so = pd.read_csv(ADULT_DATA / "source_objects.csv")
    donors_meta = pd.read_csv(ADULT_DATA / "donors.csv.gz").drop(columns=["evidence"])
    path_meta = pd.read_csv(ADULT_DATA / "pathology.csv.gz").drop(columns=["evidence"])

    target_classes = ["L4-IT", "L5-IT", "L23-IT", "Immune", "Astrocyte"]
    sub_so = so[so["class_name"].isin(target_classes)].copy()
    assert len(sub_so) == len(target_classes), f"Missing SEA-AD classes: {sub_so['class_name'].tolist()}"

    # Aggregated raw UMI sums across (raw_donor, region_group, cell_stratum)
    agg_counts: Dict[Tuple[str, str, str], np.ndarray] = {}
    agg_umi: Dict[Tuple[str, str, str], float] = {}
    agg_nuc: Dict[Tuple[str, str, str], int] = {}

    gene_list: List[str] = []
    panel_found: List[str] = []
    raw_donors_all: Set[str] = set()
    class_nuclei_summary: Dict[str, int] = {}

    with tempfile.TemporaryDirectory(prefix="seaad_s16_") as tmpd:
        tmp = Path(tmpd)
        for _, row in sub_so.iterrows():
            cname = str(row["class_name"])
            key = str(row["key"])
            exp_bytes = int(row["bytes"])
            h5_path = tmp / f"{cname}.h5ad"
            print(f"H4B [SEA-AD 84]: streaming {cname} ({exp_bytes/1e6:.1f} MB)...", flush=True)
            _curl_file(SEAAD_S3 + key, h5_path, timeout=420)
            actual_bytes = h5_path.stat().st_size
            if actual_bytes != exp_bytes:
                raise RuntimeError(f"SEA-AD {cname} size mismatch: {actual_bytes} != {exp_bytes}")

            with h5py.File(h5_path, "r") as f:
                obs_donor = _hread(f["obs"]["Donor ID"])
                obs_region = _hread(f["obs"]["Brain Region"])
                obs_type = _hread(f["obs"]["Supertype"])
                obs_nuc = _hread(f["obs"]["Number of nuclei"]).astype(np.int64)
                raw_donors_all.update(str(d) for d in np.unique(obs_donor))

                var_idx = [str(x) for x in _hread(f["var"]["index"])]
                if not gene_list:
                    resolved = _resolve_gene_keys(keep_genes, set(var_idx))
                    panel_found = sorted(set(resolved.keys()) & set(ALL_PANEL_GENES))
                    if len(panel_found) < 60:
                        raise RuntimeError(f"Too few panel genes resolved in SEA-AD: {len(panel_found)}/75")
                    gene_list = sorted(resolved.keys())
                    var_pos = {g: i for i, g in enumerate(var_idx)}
                    sel_idx = np.array([var_pos[resolved[g]] for g in gene_list], dtype=np.int64)

                n_rows = len(obs_donor)
                X = f["X"]
                step = max(1, (X.chunks[0] if X.chunks else 64) * 2)
                row_umi = np.empty(n_rows, dtype=np.float64)
                row_mat = np.empty((n_rows, len(gene_list)), dtype=np.float64)
                for st in range(0, n_rows, step):
                    en = min(n_rows, st + step)
                    blk = X[st:en, :]
                    if not np.all(blk >= 0):
                        raise RuntimeError(f"Negative counts in SEA-AD {cname}")
                    row_umi[st:en] = blk.sum(axis=1, dtype=np.float64)
                    row_mat[st:en, :] = blk[:, sel_idx].astype(np.float64)

                # Filter Immune to Micro-PVM supertypes
                if cname == "Immune":
                    keep_mask = np.array([str(t).startswith("Micro-PVM") for t in obs_type], dtype=bool)
                    stratum_name = "Micro-PVM"
                else:
                    keep_mask = np.ones(n_rows, dtype=bool)
                    stratum_name = cname

                kept_nuc_total = int(np.sum(obs_nuc[keep_mask]))
                class_nuclei_summary[stratum_name] = kept_nuc_total

                for i in np.where(keep_mask)[0]:
                    rg = _region_group(str(obs_region[i]))
                    if rg is None:
                        continue
                    d_raw = str(obs_donor[i])
                    tk = (d_raw, rg, stratum_name)
                    if tk in agg_counts:
                        agg_counts[tk] += row_mat[i]
                        agg_umi[tk] += float(row_umi[i])
                        agg_nuc[tk] += int(obs_nuc[i])
                    else:
                        agg_counts[tk] = row_mat[i].copy()
                        agg_umi[tk] = float(row_umi[i])
                        agg_nuc[tk] = int(obs_nuc[i])

            # Delete raw h5ad immediately to keep disk footprint tiny
            h5_path.unlink()
            print(f"  done {cname} ({stratum_name}: {kept_nuc_total:,} nuclei, file deleted)", flush=True)

    sorted_raw_donors = sorted(raw_donors_all)
    assert len(sorted_raw_donors) == 84, f"Expected 84 SEA-AD donors, got {len(sorted_raw_donors)}"
    donor_key = {d: f"S{i + 1:03d}" for i, d in enumerate(sorted_raw_donors)}

    # Build combined RORB_L4_L5_IT stratum by summing L4-IT + L5-IT raw UMIs before log2(CPM+1)
    rgs = sorted({k[1] for k in agg_counts})
    for d_raw in sorted_raw_donors:
        for rg in rgs:
            k4 = (d_raw, rg, "L4-IT")
            k5 = (d_raw, rg, "L5-IT")
            if k4 in agg_counts or k5 in agg_counts:
                c_sum = np.zeros(len(gene_list), dtype=np.float64)
                u_sum = 0.0
                n_sum = 0
                for kk in (k4, k5):
                    if kk in agg_counts:
                        c_sum += agg_counts[kk]
                        u_sum += agg_umi[kk]
                        n_sum += agg_nuc[kk]
                agg_counts[(d_raw, rg, "RORB_L4_L5_IT")] = c_sum
                agg_umi[(d_raw, rg, "RORB_L4_L5_IT")] = u_sum
                agg_nuc[(d_raw, rg, "RORB_L4_L5_IT")] = n_sum

    # Average CPS pathology metrics per (donor, region_group)
    path_meta = path_meta.copy()
    path_meta["region_group"] = path_meta["region"].astype(str).map(_region_group)
    cps_cols = ["CPS_Global", "CPS_Global_ABeta", "CPS_Global_pTau", "CPS_Local", "CPS_Local_ABeta", "CPS_Local_pTau"]
    cps_rg = path_meta.dropna(subset=["region_group"]).groupby(["donor", "region_group"], as_index=False)[cps_cols].mean()

    rows_meta: List[Dict[str, object]] = []
    rows_expr: List[np.ndarray] = []
    for (d_raw, rg, st), cvec in sorted(agg_counts.items()):
        nuc = agg_nuc[(d_raw, rg, st)]
        umi = agg_umi[(d_raw, rg, st)]
        if nuc >= 10 and umi >= 5000.0:
            rows_meta.append(
                {
                    "donor": donor_key[d_raw],
                    "region_group": rg,
                    "stratum": st,
                    "nuclei": int(nuc),
                    "total_umi": round(float(umi), 1),
                }
            )
            rows_expr.append(np.log2((cvec / umi) * 1e6 + 1.0))

    meta_df = pd.DataFrame(rows_meta)
    meta_df = meta_df.merge(donors_meta, on="donor", how="left")
    meta_df = meta_df.merge(cps_rg, on=["donor", "region_group"], how="left")
    expr_df = pd.DataFrame(np.vstack(rows_expr), columns=gene_list)
    full_df = pd.concat([meta_df, expr_df], axis=1)

    out_p = DATA / "seaad84_snrna_pseudobulk.csv.gz"
    full_df.to_csv(out_p, index=False, compression="gzip", float_format="%.4f")

    return {
        "file": f"data/{out_p.name}",
        "sha256": sha256_file(out_p),
        "n_unique_donors": int(len(sorted_raw_donors)),
        "n_rows_retained": int(len(full_df)),
        "n_genes_extracted": int(len(gene_list)),
        "n_panel_found": int(len(panel_found)),
        "missing_panel_genes": sorted(set(ALL_PANEL_GENES) - set(panel_found)),
        "class_nuclei_total": class_nuclei_summary,
        "region_groups": sorted(rgs),
        "strata_retained": sorted(full_df["stratum"].unique().tolist()),
        "assoc_cortex_donors_by_stratum": full_df[full_df["region_group"] == "Assoc_Cortex"]["stratum"].value_counts().to_dict(),
        "size_bytes": int(out_p.stat().st_size),
    }


def main() -> None:
    bg_genes = json.loads((DATA / "background_genes_200.json").read_text(encoding="utf-8"))
    keep_genes = sorted(set(ALL_PANEL_GENES) | set(bg_genes))

    info_rosmap = _fetch_rosmap427(keep_genes)
    info_seaad = _fetch_seaad84(keep_genes)

    inv_path = RESULTS / "source_inventory.json"
    inv = read_json(inv_path)
    inv["ROSMAP_427_snRNA"] = info_rosmap
    inv["SEAAD_84_snRNA"] = info_seaad
    write_json(inv_path, inv)

    print("Single-nucleus holdout streaming DONE:", flush=True)
    print(f"  ROSMAP 427: {info_rosmap['n_panel_found']}/75 panel genes, {info_rosmap['n_rows_retained']} rows, {info_rosmap['size_bytes']/1e6:.2f} MB", flush=True)
    print(f"  SEA-AD 84 : {info_seaad['n_panel_found']}/75 panel genes, {info_seaad['n_rows_retained']} rows, {info_seaad['size_bytes']/1e6:.2f} MB", flush=True)


if __name__ == "__main__":
    main()
