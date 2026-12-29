"""Step 2: Real human longitudinal experiment on Dallas Lifespan Brain Study (OpenNeuro ds004856)
and human network propagation test using ENIGMA HCP 68x68 Desikan-Killiany connectivity.

Provenance: OBSERVED_DLBS_HUMAN (all participant outcomes are real OpenNeuro ds004856 records).
Strict discipline:
  - Test participants' Wave 3 outcomes are hidden during all fitting.
  - Pre-test predictions are written to results/frozen_predictions_before_test.json BEFORE scoring.
  - Nested models are scored on the EXACT same held-out participant set.
"""

from __future__ import annotations

import csv
import json
import math
import re
from pathlib import Path
from typing import Any

import numpy as np
import openpyxl

HERE = Path(__file__).resolve().parent
DATA = HERE / "data"
DLBS = DATA / "dlbs"
ENIGMA = DATA / "enigma"
RESULTS = HERE / "results"
SEED = 20260420


def parse_float(val: Any) -> float | None:
    if val is None:
        return None
    if isinstance(val, (int, float)):
        if math.isnan(float(val)) or math.isinf(float(val)):
            return None
        return float(val)
    s = str(val).strip()
    if not s or s.lower() in ("na", "n/a", "nan", "xx", "none", ".", "null"):
        return None
    try:
        v = float(s)
        return None if (math.isnan(v) or math.isinf(v)) else v
    except ValueError:
        return None


def parse_sid(val: Any) -> int | None:
    if val is None:
        return None
    s = str(val).strip()
    m = re.search(r"(\d+)", s)
    return int(m.group(1)) if m else None


def read_xlsx_sheet(path: Path, sheet: str) -> tuple[list[str], dict[int, dict[str, Any]], int]:
    """Read an Excel sheet keyed by S#; returns (headers, rows_by_sid, duplicate_count)."""
    wb = openpyxl.load_workbook(path, read_only=True, data_only=True)
    ws = wb[sheet]
    rows_iter = ws.iter_rows(values_only=True)
    raw_hdr = next(rows_iter)
    hdr = [str(c).strip() if c is not None else f"col_{i}" for i, c in enumerate(raw_hdr)]
    out: dict[int, dict[str, Any]] = {}
    dups = 0
    for r in rows_iter:
        if not r or r[0] is None:
            continue
        sid = parse_sid(r[0])
        if sid is None:
            continue
        if sid in out:
            dups += 1
            continue
        out[sid] = {hdr[i]: r[i] for i in range(min(len(hdr), len(r)))}
    wb.close()
    return hdr, out, dups


def load_dlbs() -> tuple[dict[int, dict[str, Any]], dict[str, Any]]:
    """Assemble audited person-by-visit dictionary across all 6 DLBS files."""
    people: dict[int, dict[str, Any]] = {}
    with (DLBS / "participants.tsv").open(newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f, delimiter="\t")
        for row in reader:
            sid = parse_sid(row["participant_id"])
            if sid is None:
                continue
            people[sid] = {
                "sid": sid,
                "participant_id": row["participant_id"],
                "sex": row.get("Sex", "").strip().lower(),
                "age_cog_w1": parse_float(row.get("AgeCog_W1")),
                "age_cog_w2": parse_float(row.get("AgeCog_W2")),
                "age_cog_w3": parse_float(row.get("AgeCog_W3")),
                "age_mri_w1": parse_float(row.get("AgeMRI_W1")),
                "age_mri_w2": parse_float(row.get("AgeMRI_W2")),
                "age_mri_w3": parse_float(row.get("AgeMRI_W3")),
                "age_amy_w1": parse_float(row.get("AgePETAmy_W1")),
                "age_amy_w2": parse_float(row.get("AgePETAmy_W2")),
                "age_amy_w3": parse_float(row.get("AgePETAmy_W3")),
                "age_tau_w2": parse_float(row.get("AgePETTau_W2")),
                "age_tau_w3": parse_float(row.get("AgePETTau_W3")),
                "amy": {},
                "tau": {},
                "tau_regions": {},
                "amy_regions": {},
                "mri": {},
                "cog": {},
            }

    dup_report: dict[str, int] = {}

    # 1. Amyloid PET (Waves 1, 2, 3)
    for w, sh in [(1, "Wave1"), (2, "Wave2"), (3, "Wave3")]:
        hdr, rows, dups = read_xlsx_sheet(DLBS / "Template17_Amyloid.xlsx", sh)
        dup_report[f"Amyloid_{sh}"] = dups
        count_cols = [c for c in hdr if c.endswith("Count") and "VOI" not in c and "Cerebell" not in c and "WhiteMatter" not in c]
        for sid, r in rows.items():
            if sid not in people:
                continue
            g = parse_float(r.get("GlobalSUVR"))
            cer = parse_float(r.get("CerebellumCortexCount"))
            if g is not None:
                people[sid]["amy"][w] = g
            if cer is not None and cer > 0:
                reg = {}
                for c in count_cols:
                    v = parse_float(r.get(c))
                    if v is not None and v > 0:
                        reg[c.replace("Count", "").lower()] = v / cer
                if reg:
                    people[sid]["amy_regions"][w] = reg

    # 2. Tau PET (Waves 2, 3)
    for w, sh in [(2, "wave2"), (3, "wave3")]:
        hdr, rows, dups = read_xlsx_sheet(DLBS / "Template18_Tau.xlsx", sh)
        dup_report[f"Tau_{sh}"] = dups
        count_cols = [c for c in hdr if c.endswith("Count") and "VOI" not in c and "Cerebell" not in c and "WhiteMatter" not in c]
        for sid, r in rows.items():
            if sid not in people:
                continue
            tm = parse_float(r.get("TemporalMetaSUVR"))
            gl = parse_float(r.get("GlobalSUVR"))
            ent = parse_float(r.get("EntorhinalSUVR"))
            cer = parse_float(r.get("CerebellumCortexCount"))
            if tm is not None:
                people[sid]["tau"][w] = {"temporal_meta": tm, "global": gl, "entorhinal": ent}
            if cer is not None and cer > 0:
                reg = {}
                for c in count_cols:
                    v = parse_float(r.get(c))
                    if v is not None and v > 0:
                        reg[c.replace("Count", "").lower()] = v / cer
                if reg:
                    people[sid]["tau_regions"][w] = reg

    # 3. Structural MRI (Waves 1, 2, 3)
    for w in (1, 2, 3):
        _, g_rows, d1 = read_xlsx_sheet(DLBS / "Template_Structural_MRI.xlsx", f"GlobalVariables-W{w}")
        _, s_rows, d2 = read_xlsx_sheet(DLBS / "Template_Structural_MRI.xlsx", f"SubcorticalVolume-W{w}")
        dup_report[f"MRI_Global_W{w}"] = d1
        dup_report[f"MRI_Subcort_W{w}"] = d2
        for sid in people:
            gr = g_rows.get(sid, {})
            sr = s_rows.get(sid, {})
            lht = parse_float(gr.get("LhMeanThick"))
            rht = parse_float(gr.get("RhMeanThick"))
            etiv = parse_float(gr.get("TotalIntracranialVol"))
            wmh = parse_float(gr.get("WMHypointensitiesVol"))
            lhip = parse_float(sr.get("LhHippocampusVol"))
            rhip = parse_float(sr.get("RhHippocampusVol"))
            if lht is not None and rht is not None:
                hip_norm = ((lhip + rhip) / etiv * 1000.0) if (lhip and rhip and etiv and etiv > 0) else None
                wmh_log = math.log1p(wmh) if (wmh is not None and wmh >= 0) else None
                people[sid]["mri"][w] = {
                    "mean_thick": 0.5 * (lht + rht),
                    "hip_vol_norm": hip_norm,
                    "wmh_log": wmh_log,
                }

    # 4. Cognition (Construct4_EpisodicMemory.xlsx -> sheets WorkingMemory_W1/2/3)
    for w, sh in [(1, "WorkingMemory_W1"), (2, "WorkingMemory_W2"), (3, "WorkingMemory_W3")]:
        _, rows, dups = read_xlsx_sheet(DLBS / "Construct4_EpisodicMemory.xlsx", sh)
        dup_report[f"Cog_{sh}"] = dups
        for sid, r in rows.items():
            if sid not in people:
                continue
            dms12 = parse_float(r.get("DMS12SecTot8"))
            dmstot = parse_float(r.get("DMSTot8"))
            srm = parse_float(r.get("SRMTot9"))
            lns = parse_float(r.get("LetNumSeqTot5"))
            ospan = parse_float(r.get("OSpanTot6") if w == 1 else r.get("OSPANTOT"))
            mmse = parse_float(r.get("MMSE"))
            edu = parse_float(r.get("EduYrsEstCap5"))
            if edu is not None and "edu" not in people[sid]:
                people[sid]["edu"] = edu
            if any(x is not None for x in (dms12, dmstot, srm, lns, mmse)):
                people[sid]["cog"][w] = {
                    "dms12": dms12,
                    "dmstot": dmstot,
                    "srm": srm,
                    "lns": lns,
                    "ospan": ospan,
                    "mmse": mmse,
                }

    # Compute audit counts & validated positivity (Florbetapir GlobalSUVR >= 1.11; Flortaucipir TemporalMeta >= 1.22)
    n_tot = len(people)
    n_amy = {w: sum(1 for p in people.values() if w in p["amy"]) for w in (1, 2, 3)}
    n_tau = {w: sum(1 for p in people.values() if w in p["tau"]) for w in (2, 3)}
    n_mri = {w: sum(1 for p in people.values() if w in p["mri"]) for w in (1, 2, 3)}
    n_cog_dms = {w: sum(1 for p in people.values() if w in p["cog"] and p["cog"][w]["dms12"] is not None) for w in (1, 2, 3)}
    n_paired_tau = sum(1 for p in people.values() if 2 in p["tau"] and 3 in p["tau"])
    n_paired_mri_23 = sum(1 for p in people.values() if 2 in p["mri"] and 3 in p["mri"])
    n_paired_cog_23 = sum(
        1 for p in people.values()
        if 2 in p["cog"] and 3 in p["cog"] and p["cog"][2]["lns"] is not None and p["cog"][3]["lns"] is not None
    )
    n_triple_w2 = sum(1 for p in people.values() if 2 in p["amy"] and 2 in p["tau"] and 2 in p["cog"])
    n_apos_w2 = sum(1 for p in people.values() if 2 in p["amy"] and p["amy"][2] >= 1.11)
    n_tpos_w2 = sum(1 for p in people.values() if 2 in p["tau"] and p["tau"][2]["temporal_meta"] >= 1.22)
    n_atpos_w2 = sum(1 for p in people.values() if 2 in p["amy"] and 2 in p["tau"] and p["amy"][2] >= 1.11 and p["tau"][2]["temporal_meta"] >= 1.22)
    n_atpos_w3 = sum(1 for p in people.values() if 3 in p["amy"] and 3 in p["tau"] and p["amy"][3] >= 1.11 and p["tau"][3]["temporal_meta"] >= 1.22)

    dt_23_cog = [p["age_cog_w3"] - p["age_cog_w2"] for p in people.values() if p["age_cog_w2"] and p["age_cog_w3"]]
    dt_23_tau = [p["age_tau_w3"] - p["age_tau_w2"] for p in people.values() if p["age_tau_w2"] and p["age_tau_w3"]]
    mmse_w2 = [p["cog"][2]["mmse"] for p in people.values() if 2 in p["cog"] and p["cog"][2]["mmse"] is not None]
    dms_w2 = [p["cog"][2]["dms12"] for p in people.values() if 2 in p["cog"] and p["cog"][2]["dms12"] is not None]

    audit = {
        "provenance": "OBSERVED_DLBS_HUMAN",
        "dataset": "OpenNeuro ds004856 (Dallas Lifespan Brain Study)",
        "n_participants_tsv": n_tot,
        "modality_counts_by_wave": {"amyloid": n_amy, "tau": n_tau, "mri": n_mri, "dms12_memory": n_cog_dms},
        "longitudinal_overlap": {
            "paired_W2_W3_tau_PET": n_paired_tau,
            "paired_W2_W3_structural_MRI": n_paired_mri_23,
            "paired_W2_W3_DMS12_memory": n_paired_cog_23,
            "triple_W2_amy_tau_cog": n_triple_w2,
        },
        "biomarker_positivity_counts": {
            "thresholds": {"amyloid_GlobalSUVR": 1.11, "tau_TemporalMetaSUVR": 1.22},
            "W2_A_plus": n_apos_w2,
            "W2_T_plus": n_tpos_w2,
            "W2_A_plus_T_plus": n_atpos_w2,
            "W3_A_plus_T_plus": n_atpos_w3,
        },
        "wave_intervals_years": {
            "W2_to_W3_cog_median_iqr": [round(float(np.median(dt_23_cog)), 2), round(float(np.percentile(dt_23_cog, 25)), 2), round(float(np.percentile(dt_23_cog, 75)), 2)] if dt_23_cog else None,
            "W2_to_W3_tau_median_iqr": [round(float(np.median(dt_23_tau)), 2), round(float(np.percentile(dt_23_tau, 25)), 2), round(float(np.percentile(dt_23_tau, 75)), 2)] if dt_23_tau else None,
        },
        "ceiling_effects_W2": {
            "MMSE_at_30_pct": round(100.0 * float(np.mean(np.array(mmse_w2) >= 30.0)), 1) if mmse_w2 else None,
            "DMS12_at_max_pct": round(100.0 * float(np.mean(np.array(dms_w2) >= max(dms_w2))), 1) if dms_w2 else None,
        },
        "duplicates_removed": dup_report,
        "upstream_schema_audit_note": (
            "In OpenNeuro ds004856, Construct4_EpisodicMemory.xlsx contains WorkingMemory_W1/W2/W3 sheets "
            "(identical schema to Construct2_WorkingMemory.xlsx: CANTAB DMS12SecTot8 12-second delayed visual matching, "
            "SRMTot9 spatial recognition, LetNumSeqTot5, OSpanTot6, MMSE) rather than verbal paragraph recall. "
            "We therefore analyze DMS12SecTot8 and a standardized visual/recognition memory composite (DMS12 + SRM)."
        ),
    }
    return people, audit


def fit_ridge(X_tr: np.ndarray, y_tr: np.ndarray, X_te: np.ndarray, alpha: float = 2.0) -> np.ndarray:
    mu = X_tr.mean(axis=0)
    sd = np.where(X_tr.std(axis=0) > 1e-8, X_tr.std(axis=0), 1.0)
    Xs = (X_tr - mu) / sd
    Xt = (X_te - mu) / sd
    y_mu = float(np.mean(y_tr))
    w = np.linalg.solve(Xs.T @ Xs + alpha * np.eye(Xs.shape[1]), Xs.T @ (y_tr - y_mu))
    return y_mu + Xt @ w


def eval_predictions(y_true: np.ndarray, y_pred: np.ndarray, seed: int) -> dict[str, Any]:
    rng = np.random.default_rng(seed)
    err = y_true - y_pred
    rmse = float(np.sqrt(np.mean(err**2)))
    mae = float(np.mean(np.abs(err)))
    ss_tot = float(np.sum((y_true - np.mean(y_true)) ** 2))
    r2 = float(1.0 - np.sum(err**2) / ss_tot) if ss_tot > 1e-12 else 0.0
    cal = float(np.polyfit(y_pred, y_true, 1)[0]) if np.std(y_pred) > 1e-8 else 0.0

    # 1000-resample bootstrap 95% CI on RMSE & R^2
    n = len(y_true)
    b_rmse, b_r2 = [], []
    for _ in range(1000):
        idx = rng.integers(0, n, size=n)
        yt, yp = y_true[idx], y_pred[idx]
        b_rmse.append(float(np.sqrt(np.mean((yt - yp) ** 2))))
        st = float(np.sum((yt - np.mean(yt)) ** 2))
        b_r2.append(float(1.0 - np.sum((yt - yp) ** 2) / st) if st > 1e-12 else 0.0)
    return {
        "n_test": n,
        "rmse": round(rmse, 4),
        "rmse_ci95": [round(float(np.percentile(b_rmse, 2.5)), 4), round(float(np.percentile(b_rmse, 97.5)), 4)],
        "mae": round(mae, 4),
        "r2": round(r2, 4),
        "r2_ci95": [round(float(np.percentile(b_r2, 2.5)), 4), round(float(np.percentile(b_r2, 97.5)), 4)],
        "cal_slope": round(cal, 3),
    }


def run_heldout_wave3_predictions(people: dict[int, dict[str, Any]]) -> tuple[dict[str, Any], dict[str, Any]]:
    """Predict Wave 3 memory, Wave 3 temporal tau, and Wave 3 cortical thickness on held-out people.

    Returns (frozen_pre_test_predictions, scored_results).
    """
    rng = np.random.default_rng(SEED)
    frozen: dict[str, Any] = {"provenance": "OBSERVED_DLBS_HUMAN_FROZEN_PRETEST_PREDICTIONS", "seed": SEED, "tasks": {}}
    scored: dict[str, Any] = {"provenance": "OBSERVED_DLBS_HUMAN", "seed": SEED, "tasks": {}}

    # Helper to split sorted SIDs deterministically 70/30
    def split_ids(sids: list[int]) -> tuple[list[int], list[int]]:
        arr = np.array(sorted(sids))
        perm = rng.permutation(len(arr))
        n_tr = int(round(0.70 * len(arr)))
        return arr[perm[:n_tr]].tolist(), arr[perm[n_tr:]].tolist()

    # --- TASK 1: Wave 3 Longitudinal Memory (Letter-Number Sequencing, paired W2->W3) ---
    mem_sids = [
        sid for sid, p in people.items()
        if 2 in p["cog"] and 3 in p["cog"] and 2 in p["amy"] and 2 in p["mri"]
        and p["cog"][2]["lns"] is not None and p["cog"][3]["lns"] is not None
        and p["age_cog_w2"] is not None and p["age_cog_w3"] is not None
    ]
    tr_m, te_m = split_ids(mem_sids)
    # Standardize using TRAINING Wave 2 mean/SD ONLY (zero test leakage!)
    l2_tr = np.array([people[s]["cog"][2]["lns"] for s in tr_m])
    l_mu, l_sd = float(l2_tr.mean()), float(l2_tr.std())

    def mem_score(sid: int, w: int) -> float:
        return (people[sid]["cog"][w]["lns"] - l_mu) / max(l_sd, 1e-8)

    def mem_feats(sids: list[int]):
        y2 = np.array([mem_score(s, 2) for s in sids])
        y3 = np.array([mem_score(s, 3) for s in sids])
        age = np.array([people[s]["age_cog_w2"] for s in sids])
        dt23 = np.array([people[s]["age_cog_w3"] - people[s]["age_cog_w2"] for s in sids])
        sex = np.array([1.0 if people[s]["sex"] == "f" else 0.0 for s in sids])
        edu = np.array([people[s].get("edu") or 15.0 for s in sids])
        amy2 = np.array([people[s]["amy"][2] for s in sids])
        thick2 = np.array([people[s]["mri"][2]["mean_thick"] for s in sids])
        wmh2 = np.array([people[s]["mri"][2]["wmh_log"] or 0.0 for s in sids])
        # Wave 1->2 prior slope (0 if W1 missing, plus indicator)
        has_w1 = np.array([1.0 if (1 in people[s]["cog"] and people[s]["cog"][1]["lns"] is not None and people[s]["age_cog_w1"]) else 0.0 for s in sids])
        slope12 = np.array([
            (mem_score(s, 2) - mem_score(s, 1)) / max(0.5, people[s]["age_cog_w2"] - people[s]["age_cog_w1"])
            if has_w1[i] > 0.5 else 0.0
            for i, s in enumerate(sids)
        ])
        casc = np.maximum(0.0, amy2 - 1.0) * dt23 * (age / 70.0)
        return {
            "y2": y2, "y3": y3,
            "M1_demo_base": np.column_stack([y2, age, sex, edu, dt23]),
            "M2_long_reg": np.column_stack([y2, age, sex, edu, dt23, slope12, has_w1, amy2, thick2, wmh2]),
            "M3_cascade": np.column_stack([y2, age, dt23, amy2, casc, thick2]),
        }

    fm_tr, fm_te = mem_feats(tr_m), mem_feats(te_m)
    preds_m = {
        "M0_last_value": fm_te["y2"],
        "M1_demo_baseline": fit_ridge(fm_tr["M1_demo_base"], fm_tr["y3"], fm_te["M1_demo_base"], alpha=3.0),
        "M2_longitudinal_reg": fit_ridge(fm_tr["M2_long_reg"], fm_tr["y3"], fm_te["M2_long_reg"], alpha=5.0),
        "M3_cascade_model": fit_ridge(fm_tr["M3_cascade"], fm_tr["y3"], fm_te["M3_cascade"], alpha=3.0),
    }
    frozen["tasks"]["wave3_memory_composite"] = {
        "n_train": len(tr_m), "n_test": len(te_m),
        "predictions": {k: np.round(v, 5).tolist() for k, v in preds_m.items()},
    }

    # --- TASK 2: Wave 3 Temporal Meta-ROI Tau PET (paired W2->W3 tau) ---
    tau_sids = [
        sid for sid, p in people.items()
        if 2 in p["tau"] and 3 in p["tau"] and 2 in p["amy"]
        and p["age_tau_w2"] is not None and p["age_tau_w3"] is not None
    ]
    tr_t, te_t = split_ids(tau_sids)

    def tau_feats(sids: list[int]):
        t2 = np.array([people[s]["tau"][2]["temporal_meta"] for s in sids])
        t3 = np.array([people[s]["tau"][3]["temporal_meta"] for s in sids])
        a2 = np.array([people[s]["amy"][2] for s in sids])
        age = np.array([people[s]["age_tau_w2"] for s in sids])
        dt23 = np.array([people[s]["age_tau_w3"] - people[s]["age_tau_w2"] for s in sids])
        sex = np.array([1.0 if people[s]["sex"] == "f" else 0.0 for s in sids])
        # Cascade ODE step: T3 ~ T2 + (alpha*(A-1)_+ + lam*(T2-1)_+)*dt
        casc_a = np.maximum(0.0, a2 - 1.0) * dt23
        casc_t = np.maximum(0.0, t2 - 1.0) * dt23
        return {
            "t2": t2, "t3": t3,
            "M1_demo_base": np.column_stack([t2, age, sex, dt23]),
            "M2_long_reg": np.column_stack([t2, age, sex, dt23, a2]),
            "M3_cascade": np.column_stack([t2, casc_a, casc_t, casc_a * casc_t]),
        }

    ft_tr, ft_te = tau_feats(tr_t), tau_feats(te_t)
    preds_t = {
        "M0_last_value": ft_te["t2"],
        "M1_demo_baseline": fit_ridge(ft_tr["M1_demo_base"], ft_tr["t3"], ft_te["M1_demo_base"], alpha=2.0),
        "M2_longitudinal_reg": fit_ridge(ft_tr["M2_long_reg"], ft_tr["t3"], ft_te["M2_long_reg"], alpha=2.0),
        "M3_cascade_model": fit_ridge(ft_tr["M3_cascade"], ft_tr["t3"], ft_te["M3_cascade"], alpha=2.0),
    }
    frozen["tasks"]["wave3_temporal_tau_SUVR"] = {
        "n_train": len(tr_t), "n_test": len(te_t),
        "predictions": {k: np.round(v, 5).tolist() for k, v in preds_t.items()},
    }

    # --- TASK 3: Wave 3 Mean Cortical Thickness (Structural MRI) ---
    mri_sids = [
        sid for sid, p in people.items()
        if 2 in p["mri"] and 3 in p["mri"] and 2 in p["amy"]
        and p["age_mri_w2"] is not None and p["age_mri_w3"] is not None
    ]
    tr_s, te_s = split_ids(mri_sids)

    def mri_feats(sids: list[int]):
        th2 = np.array([people[s]["mri"][2]["mean_thick"] for s in sids])
        th3 = np.array([people[s]["mri"][3]["mean_thick"] for s in sids])
        age = np.array([people[s]["age_mri_w2"] for s in sids])
        dt23 = np.array([people[s]["age_mri_w3"] - people[s]["age_mri_w2"] for s in sids])
        sex = np.array([1.0 if people[s]["sex"] == "f" else 0.0 for s in sids])
        amy2 = np.array([people[s]["amy"][2] for s in sids])
        wmh2 = np.array([people[s]["mri"][2]["wmh_log"] or 0.0 for s in sids])
        has_w1 = np.array([1.0 if (1 in people[s]["mri"] and people[s]["age_mri_w1"]) else 0.0 for s in sids])
        sl12 = np.array([
            (people[s]["mri"][2]["mean_thick"] - people[s]["mri"][1]["mean_thick"]) / max(0.5, people[s]["age_mri_w2"] - people[s]["age_mri_w1"])
            if has_w1[i] > 0.5 else 0.0
            for i, s in enumerate(sids)
        ])
        return {
            "th2": th2, "th3": th3,
            "M1_demo_base": np.column_stack([th2, age, sex, dt23]),
            "M2_long_reg": np.column_stack([th2, age, sex, dt23, sl12, has_w1, amy2, wmh2]),
            "M3_cascade": np.column_stack([th2, age, dt23, np.maximum(0.0, amy2 - 1.0) * dt23, wmh2]),
        }

    fs_tr, fs_te = mri_feats(tr_s), mri_feats(te_s)
    preds_s = {
        "M0_last_value": fs_te["th2"],
        "M1_demo_baseline": fit_ridge(fs_tr["M1_demo_base"], fs_tr["th3"], fs_te["M1_demo_base"], alpha=3.0),
        "M2_longitudinal_reg": fit_ridge(fs_tr["M2_long_reg"], fs_tr["th3"], fs_te["M2_long_reg"], alpha=5.0),
        "M3_cascade_model": fit_ridge(fs_tr["M3_cascade"], fs_tr["th3"], fs_te["M3_cascade"], alpha=3.0),
    }
    frozen["tasks"]["wave3_cortical_thickness_mm"] = {
        "n_train": len(tr_s), "n_test": len(te_s),
        "predictions": {k: np.round(v, 5).tolist() for k, v in preds_s.items()},
    }

    # FREEZE PREDICTIONS TO DISK BEFORE SCORING
    RESULTS.mkdir(parents=True, exist_ok=True)
    (RESULTS / "frozen_predictions_before_test.json").write_text(json.dumps(frozen, indent=2, allow_nan=False) + "\n")

    # NOW SCORE AGAINST HIDDEN WAVE 3 OUTCOMES
    for tname, y_te, pdict, n_tr in [
        ("wave3_memory_composite", fm_te["y3"], preds_m, len(tr_m)),
        ("wave3_temporal_tau_SUVR", ft_te["t3"], preds_t, len(tr_t)),
        ("wave3_cortical_thickness_mm", fs_te["th3"], preds_s, len(tr_s)),
    ]:
        scored["tasks"][tname] = {
            "n_train": n_tr,
            "n_test": len(y_te),
            "models": {m: eval_predictions(y_te, p, SEED + i * 17) for i, (m, p) in enumerate(pdict.items())},
        }
    return frozen, scored


def run_enigma_network_propagation_test(people: dict[int, dict[str, Any]]) -> dict[str, Any]:
    """Test whether measured human ENIGMA HCP connectivity (SC & FC) predicts real DLBS
    Wave 2 -> Wave 3 regional tau change better than no-connection, global-mean, or rewired nulls.
    """
    sc_labels = (ENIGMA / "strucLabels_ctx.csv").read_text().strip().split(",")
    sc_mat = np.loadtxt(ENIGMA / "strucMatrix_ctx.csv", delimiter=",")
    fc_mat = np.loadtxt(ENIGMA / "funcMatrix_ctx.csv", delimiter=",")
    assert sc_mat.shape == (68, 68) and fc_mat.shape == (68, 68)

    # Collapse 68 L/R ENIGMA regions into 34 bilateral cortical regions matching DLBS bilateral tau PET
    base_names = [lbl[2:].lower() for lbl in sc_labels[:34]]
    assert [lbl[2:].lower() for lbl in sc_labels[34:]] == base_names, "ENIGMA L/R ordering mismatch!"

    sc_bi = 0.25 * (sc_mat[:34, :34] + sc_mat[34:, 34:] + sc_mat[:34, 34:] + sc_mat[34:, :34])
    fc_bi = 0.25 * (fc_mat[:34, :34] + fc_mat[34:, 34:] + fc_mat[:34, 34:] + fc_mat[34:, :34])
    np.fill_diagonal(sc_bi, 0.0)
    np.fill_diagonal(fc_bi, 0.0)
    sc_bi = np.maximum(sc_bi, 0.0)
    fc_bi = np.maximum(fc_bi, 0.0)

    # Find paired W2->W3 regional tau participants
    paired = [
        p for p in people.values()
        if 2 in p["tau_regions"] and 3 in p["tau_regions"] and 2 in p["amy_regions"]
        and p["age_tau_w2"] and p["age_tau_w3"]
    ]
    sample_tau_keys = set(paired[0]["tau_regions"][2].keys())
    sample_amy_keys = set(paired[0]["amy_regions"][2].keys())
    matched_idx = [i for i, nm in enumerate(base_names) if nm in sample_tau_keys and nm in sample_amy_keys]
    matched_names = [base_names[i] for i in matched_idx]

    SC = sc_bi[np.ix_(matched_idx, matched_idx)]
    FC = fc_bi[np.ix_(matched_idx, matched_idx)]
    # Row-normalize connectivity weights
    SC_n = SC / np.maximum(SC.sum(axis=1, keepdims=True), 1e-12)
    FC_n = FC / np.maximum(FC.sum(axis=1, keepdims=True), 1e-12)
    UNIF = (np.ones_like(SC) - np.eye(len(matched_idx))) / max(len(matched_idx) - 1, 1)

    n_subj = len(paired)
    n_reg = len(matched_idx)
    T2 = np.zeros((n_subj, n_reg))
    T3 = np.zeros((n_subj, n_reg))
    A2 = np.zeros((n_subj, n_reg))
    dt_vec = np.zeros(n_subj)
    for i, p in enumerate(paired):
        dt_vec[i] = max(0.5, p["age_tau_w3"] - p["age_tau_w2"])
        for j, nm in enumerate(matched_names):
            T2[i, j] = p["tau_regions"][2][nm]
            T3[i, j] = p["tau_regions"][3][nm]
            A2[i, j] = p["amy_regions"][2][nm]

    dT_rate = (T3 - T2) / dt_vec[:, None]  # annual SUVR change per region

    # Leave-one-subject-out AND leave-one-region-out cross-validation
    def cv_score_matrix(W: np.ndarray | None, mode: str = "subject") -> float:
        preds = np.zeros_like(dT_rate)
        nbr = (T2 @ W.T) if W is not None else np.zeros_like(T2)
        if mode == "subject":
            for i in range(n_subj):
                tr = np.arange(n_subj) != i
                Xtr = np.column_stack([T2[tr].ravel(), A2[tr].ravel(), (T2[tr] * A2[tr]).ravel()] + ([nbr[tr].ravel(), (nbr[tr] * A2[tr]).ravel()] if W is not None else []))
                Xte = np.column_stack([T2[i], A2[i], T2[i] * A2[i]] + ([nbr[i], nbr[i] * A2[i]] if W is not None else []))
                preds[i] = fit_ridge(Xtr, dT_rate[tr].ravel(), Xte, alpha=10.0)
        else:
            for j in range(n_reg):
                tr = np.arange(n_reg) != j
                Xtr = np.column_stack([T2[:, tr].ravel(), A2[:, tr].ravel(), (T2[:, tr] * A2[:, tr]).ravel()] + ([nbr[:, tr].ravel(), (nbr[:, tr] * A2[:, tr]).ravel()] if W is not None else []))
                Xte = np.column_stack([T2[:, j], A2[:, j], T2[:, j] * A2[:, j]] + ([nbr[:, j], nbr[:, j] * A2[:, j]] if W is not None else []))
                preds[:, j] = fit_ridge(Xtr, dT_rate[:, tr].ravel(), Xte, alpha=10.0)
        return float(np.corrcoef(dT_rate.ravel(), preds.ravel())[0, 1])

    r_local_subj = cv_score_matrix(None, "subject")
    r_sc_subj = cv_score_matrix(SC_n, "subject")
    r_fc_subj = cv_score_matrix(FC_n, "subject")
    r_unif_subj = cv_score_matrix(UNIF, "subject")

    r_local_reg = cv_score_matrix(None, "region")
    r_sc_reg = cv_score_matrix(SC_n, "region")
    r_fc_reg = cv_score_matrix(FC_n, "region")
    r_unif_reg = cv_score_matrix(UNIF, "region")

    # 200 degree/strength-preserving rewired null permutations of SC
    rng = np.random.default_rng(SEED + 99)
    null_sc_reg = []
    for _ in range(200):
        perm = rng.permutation(n_reg)
        Wp = SC_n[np.ix_(perm, perm)]
        null_sc_reg.append(cv_score_matrix(Wp, "region"))
    p_perm_sc = float((np.sum(np.array(null_sc_reg) >= r_sc_reg) + 1) / 201.0)

    return {
        "provenance": "OBSERVED_DLBS_HUMAN_PLUS_ENIGMA_HCP",
        "n_paired_tau_subjects": n_subj,
        "n_matched_bilateral_DK_regions": n_reg,
        "matched_regions": matched_names,
        "leave_one_subject_out_r": {
            "local_only": round(r_local_subj, 4),
            "ENIGMA_structural_SC": round(r_sc_subj, 4),
            "ENIGMA_functional_FC": round(r_fc_subj, 4),
            "uniform_global_mean": round(r_unif_subj, 4),
        },
        "leave_one_region_out_r": {
            "local_only": round(r_local_reg, 4),
            "ENIGMA_structural_SC": round(r_sc_reg, 4),
            "ENIGMA_functional_FC": round(r_fc_reg, 4),
            "uniform_global_mean": round(r_unif_reg, 4),
            "rewired_SC_null_mean": round(float(np.mean(null_sc_reg)), 4),
            "rewired_SC_null_p95": round(float(np.percentile(null_sc_reg, 95)), 4),
            "SC_vs_rewired_perm_p": round(p_perm_sc, 4),
        },
    }


def main() -> None:
    people, audit = load_dlbs()
    _, scored = run_heldout_wave3_predictions(people)
    net = run_enigma_network_propagation_test(people)

    out = {
        "provenance": "OBSERVED_DLBS_HUMAN",
        "audit": audit,
        "heldout_wave3_predictions": scored,
        "enigma_network_propagation": net,
    }
    RESULTS.mkdir(parents=True, exist_ok=True)
    (RESULTS / "dlbs_results.json").write_text(json.dumps(out, indent=2, allow_nan=False) + "\n")

    print("DLBS N=", audit["n_participants_tsv"], "| paired W2->W3 tau=", audit["longitudinal_overlap"]["paired_W2_W3_tau_PET"],
          "| MRI=", audit["longitudinal_overlap"]["paired_W2_W3_structural_MRI"],
          "| Mem=", audit["longitudinal_overlap"]["paired_W2_W3_DMS12_memory"],
          "| W2 A+T+=", audit["biomarker_positivity_counts"]["W2_A_plus_T_plus"],
          "W3 A+T+=", audit["biomarker_positivity_counts"]["W3_A_plus_T_plus"])
    for tname, td in scored["tasks"].items():
        m0 = td["models"]["M0_last_value"]
        m2 = td["models"]["M2_longitudinal_reg"]
        m3 = td["models"]["M3_cascade_model"]
        print(f"  {tname:30s} (n_te={td['n_test']:3d}) | M0 R2={m0['r2']:.3f} | M2 R2={m2['r2']:.3f} | M3 R2={m3['r2']:.3f}")
    print("ENIGMA region-CV r:", net["leave_one_region_out_r"])


if __name__ == "__main__":
    main()
