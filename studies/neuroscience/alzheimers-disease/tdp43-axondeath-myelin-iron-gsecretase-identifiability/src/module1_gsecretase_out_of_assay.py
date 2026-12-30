"""Module 1 — Out-of-Assay Biochemical Identifiability of Gamma-Secretase Processivity.

Reanalysis of eLife 102274 (MALDI-TOF Fig 1 + LC-MS/MS Fig 2 -> locked-box ELISA Fig 3):
  1. Verifies two-pathway mass balance, boundary limits (p=0, p=1), rate-scale non-identifiability
     (k_cut / (k_cut + k_release) invariant under alpha * (k_cut, k_release)), and noisy synthetic
     parameter recovery.
  2. Extracts Fig 1 AICD initial cleavage fluxes and Fig 2 (2x undiluted) tri/tetrapeptide fluxes,
     preserving raw negative differences (e.g. E14 = -53.09 nM) and tracking silently zeroed missing
     LC-MS cells separately under both raw-mean and constrained nonnegative flux estimators.
  3. Freezes predictions for Model 0 (reference ratio), Model A (epsilon-split only), and Model B
     (epsilon-split + variant Fig 2 trimming probabilities) into results/module1_frozen_predictions.json
     BEFORE reading Fig 3 ELISA outcomes.
  4. Scores locked-box Fig 3 ELISA (variant-equal-weighted MAE in log(Aβ42/Aβ40), absolute Aβ40/Aβ42
     fold-errors, 1,000-draw bootstrap CIs, leave-one-variant-out sensitivity, censored A431E/A434T,
     and stalled-Aβ43 cross-reactivity diagnostic for F386S).
"""

from __future__ import annotations

import json
import math
from typing import Dict, List, Tuple

import matplotlib.pyplot as plt
import numpy as np
import openpyxl
from scipy import stats

from src.common import ELIFE_DIR, PALETTE, RESULTS, save_fig, setup_mpl, write_json

VARIANTS = ["WTL", "WTH", "S169L", "S170F", "G378E", "F386S", "A431E", "A434T"]
QUANT_MUTANTS = ["S169L", "S170F", "G378E", "F386S"]

# Row mapping in 'Fig 1' (AICD 50-99 cols B-E, AICD 49-99 cols F-I)
FIG1_ROWS = {
    "WTL": 35, "WTH": 36, "S169L": 37, "S170F": 38,
    "G378E": 39, "F386S": 40, "A431E": 41, "A434T": 42,
}

# Undiluted 2x LC-MS peptide concentrations in 'Fig 2 calculations'
# Each entry maps peptide -> (row, col_start_1idx, n_reps)
FIG2_PEPTIDE_BLOCKS: Dict[str, Tuple[int, int]] = {
    "WTL": (45, 14), "WTH": (45, 18),
    "S169L": (49, 6), "S170F": (57, 6),
    "G378E": (65, 6), "F386S": (73, 6),
    "A431E": (81, 6), "A434T": (89, 6),
}
PEPTIDE_ORDER = ["ITL", "VIV", "IAT", "VIT", "TVI", "VVIA"]

# Raw 1:1 missing-value audit starts 4 columns left of the 2x block (for mutants) or 4 left for WT
FIG2_RAW_1TO1_OFFSETS = {
    "WTL": (39, 14), "WTH": (39, 18),
    "S169L": (49, 2), "S170F": (57, 2),
    "G378E": (65, 2), "F386S": (73, 2),
    "A431E": (81, 2), "A434T": (89, 2),
}


def forward_two_pathway(
    j49: float,
    j48: float,
    p49_46: float,
    p46_43: float,
    p43_40: float,
    p48_45: float,
    p45_42: float,
    p42_38: float,
) -> Dict[str, float]:
    """Exact mass-conserved absorbing Markov two-pathway gamma-secretase cascade."""
    a49 = j49 * (1.0 - p49_46)
    f46 = j49 * p49_46
    a46 = f46 * (1.0 - p46_43)
    f43 = f46 * p46_43
    a43 = f43 * (1.0 - p43_40)
    a40 = f43 * p43_40

    a48 = j48 * (1.0 - p48_45)
    f45 = j48 * p48_45
    a45 = f45 * (1.0 - p45_42)
    f42 = f45 * p45_42
    a42 = f42 * (1.0 - p42_38)
    a38 = f42 * p42_38

    sum49 = a49 + a46 + a43 + a40
    sum48 = a48 + a45 + a42 + a38
    return {
        "Ab49": a49, "Ab46": a46, "Ab43": a43, "Ab40": a40,
        "Ab48": a48, "Ab45": a45, "Ab42": a42, "Ab38": a38,
        "sum_49_line": sum49, "sum_48_line": sum48,
        "mass_err_49": sum49 - j49, "mass_err_48": sum48 - j48,
        "ratio_42_40": a42 / a40 if a40 > 0 else float("nan"),
    }


def _verify_math_and_recovery() -> Dict[str, object]:
    """Hand check on WTH, boundary limits, rate-scale invariance, and synthetic noisy recovery."""
    # Boundary checks
    no_cut = forward_two_pathway(100.0, 100.0, 0, 0, 0, 0, 0, 0)
    full_cut = forward_two_pathway(100.0, 100.0, 1, 1, 1, 1, 1, 1)
    assert math.isclose(no_cut["Ab49"], 100.0) and math.isclose(no_cut["Ab40"], 0.0)
    assert math.isclose(full_cut["Ab40"], 100.0) and math.isclose(full_cut["Ab38"], 100.0)
    assert abs(no_cut["mass_err_49"]) < 1e-12 and abs(full_cut["mass_err_48"]) < 1e-12

    # Rate-scale non-identifiability check: doubling/scaling k_cut and k_rel leaves p unchanged
    k_cut, k_rel = 1.7, 0.9
    p_base = k_cut / (k_cut + k_rel)
    p_scaled = [(alpha * k_cut) / (alpha * k_cut + alpha * k_rel) for alpha in (0.25, 1.0, 2.0, 10.0)]
    max_invariance_err = max(abs(x - p_base) for x in p_scaled)

    # Synthetic noisy recovery (seed fixed)
    rng = np.random.default_rng(20261230)
    true_j49, true_j48 = 500.0, 500.0
    true_ps = [0.85, 0.60, 0.62, 0.80, 0.58, 0.12]
    true_flux_49 = [true_j49 * true_ps[0], true_j49 * true_ps[0] * true_ps[1], true_j49 * true_ps[0] * true_ps[1] * true_ps[2]]
    true_flux_48 = [true_j48 * true_ps[3], true_j48 * true_ps[3] * true_ps[4], true_j48 * true_ps[3] * true_ps[4] * true_ps[5]]
    rec_errs = []
    for _ in range(300):
        obs49 = np.maximum(1e-3, true_j49 * (1.0 + rng.normal(0, 0.05)))
        obs48 = np.maximum(1e-3, true_j48 * (1.0 + rng.normal(0, 0.05)))
        o_itl, o_viv, o_iat = [max(1e-3, v * (1.0 + rng.normal(0, 0.08))) for v in true_flux_49]
        o_vit, o_tvi, o_vvia = [max(1e-3, v * (1.0 + rng.normal(0, 0.08))) for v in true_flux_48]
        # Monotone constrained probabilities
        e_p = [
            min(1.0, o_itl / obs49),
            min(1.0, o_viv / o_itl),
            min(1.0, o_iat / o_viv),
            min(1.0, o_vit / obs48),
            min(1.0, o_tvi / o_vit),
            min(1.0, o_vvia / o_tvi),
        ]
        rec_errs.append(np.abs(np.array(e_p) - np.array(true_ps)))
    mean_rec_err = np.mean(np.vstack(rec_errs), axis=0)
    return {
        "no_cut_mass_err": float(abs(no_cut["mass_err_49"]) + abs(no_cut["mass_err_48"])),
        "full_cut_mass_err": float(abs(full_cut["mass_err_49"]) + abs(full_cut["mass_err_48"])),
        "rate_scale_invariance_max_err": float(max_invariance_err),
        "synthetic_recovery_mae_by_step": {
            "p49_46": float(mean_rec_err[0]), "p46_43": float(mean_rec_err[1]), "p43_40": float(mean_rec_err[2]),
            "p48_45": float(mean_rec_err[3]), "p45_42": float(mean_rec_err[4]), "p42_38": float(mean_rec_err[5]),
        },
        "synthetic_recovery_overall_mae": float(np.mean(mean_rec_err)),
    }


def _load_fig1_fig2_inputs() -> Tuple[Dict[str, dict], Dict[str, dict]]:
    """Read Fig 1 and Fig 2 ONLY — Fig 3 is never opened in this function."""
    wb1 = openpyxl.load_workbook(ELIFE_DIR / "elife-102274-fig1-data1-v1.xlsx", data_only=True)
    ws1 = wb1["Fig 1"]
    wb2 = openpyxl.load_workbook(ELIFE_DIR / "elife-102274-fig2-data1-v1.xlsx", data_only=True)
    ws2 = wb2["Fig 2 calculations"]

    fig1_data: Dict[str, dict] = {}
    for v in VARIANTS:
        r = FIG1_ROWS[v]
        a50 = [ws1.cell(r, c).value for c in range(2, 6)]
        a49 = [ws1.cell(r, c).value for c in range(6, 10)]
        is_nd = any(isinstance(x, str) and x.upper() == "ND" for x in a50 + a49)
        if is_nd:
            fig1_data[v] = {"is_nd": True, "AICD50_99": None, "AICD49_99": None}
        else:
            fig1_data[v] = {
                "is_nd": False,
                "AICD50_99": [float(x) for x in a50],
                "AICD49_99": [float(x) for x in a49],
            }

    fig2_data: Dict[str, dict] = {}
    for v in VARIANTS:
        r0, c0 = FIG2_PEPTIDE_BLOCKS[v]
        rr0, rc0 = FIG2_RAW_1TO1_OFFSETS[v]
        pep_2x: Dict[str, List[float]] = {}
        pep_missing_mask: Dict[str, List[bool]] = {}
        for idx, p in enumerate(PEPTIDE_ORDER):
            vals_2x = [float(ws2.cell(r0 + idx, c0 + dc).value or 0.0) for dc in range(4)]
            raw_1to1 = [ws2.cell(rr0 + idx, rc0 + dc).value for dc in range(4)]
            miss = [x is None for x in raw_1to1]
            pep_2x[p] = vals_2x
            pep_missing_mask[p] = miss
        fig2_data[v] = {"peptides_2x_nM": pep_2x, "raw_missing_mask": pep_missing_mask}

    wb1.close()
    wb2.close()
    return fig1_data, fig2_data


def _estimate_probs(
    j49: float, j48: float, pep: Dict[str, float], clamp_unit: bool = True
) -> Dict[str, float]:
    def div(num: float, den: float) -> float:
        if den <= 1e-9:
            return 0.0
        val = num / den
        return float(np.clip(val, 0.0, 1.0)) if clamp_unit else float(val)

    return {
        "p49_46": div(pep["ITL"], j49),
        "p46_43": div(pep["VIV"], pep["ITL"]),
        "p43_40": div(pep["IAT"], pep["VIV"]),
        "p48_45": div(pep["VIT"], j48),
        "p45_42": div(pep["TVI"], pep["VIT"]),
        "p42_38": div(pep["VVIA"], pep["TVI"]),
    }


def _complete_case_mean(vals: List[float], missing_mask: List[bool]) -> float:
    kept = [v for v, m in zip(vals, missing_mask) if not m]
    if kept:
        return float(np.mean(kept))
    return float(np.mean(vals))


def _build_frozen_predictions(fig1: Dict[str, dict], fig2: Dict[str, dict]) -> Dict[str, object]:
    """Generate Model 0, Model A, and Model B predictions strictly from Fig 1 & Fig 2."""
    # Hand-check reference means for WT-H (heavy isotope matched reference for mutants)
    wth_j49 = float(np.mean(fig1["WTH"]["AICD50_99"]))
    wth_j48 = float(np.mean(fig1["WTH"]["AICD49_99"]))
    wth_pep = {p: float(np.mean(fig2["WTH"]["peptides_2x_nM"][p])) for p in PEPTIDE_ORDER}
    wth_probs = _estimate_probs(wth_j49, wth_j48, wth_pep, clamp_unit=True)
    wth_raw_probs = _estimate_probs(wth_j49, wth_j48, wth_pep, clamp_unit=False)
    wth_out = forward_two_pathway(
        wth_j49, wth_j48,
        wth_probs["p49_46"], wth_probs["p46_43"], wth_probs["p43_40"],
        wth_probs["p48_45"], wth_probs["p45_42"], wth_probs["p42_38"],
    )
    # Check exact hand calculation agreement:
    # Aβ40 = IAT, Aβ42 = TVI - VVIA (since TVI > VVIA and j48 > VIT > TVI > VVIA on WT-H mean)
    hand_ab40 = wth_pep["IAT"]
    hand_ab42 = wth_pep["TVI"] - wth_pep["VVIA"]
    assert abs(wth_out["Ab40"] - hand_ab40) < 1e-9
    assert abs(wth_out["Ab42"] - hand_ab42) < 1e-9

    # WT-L internal isotope comparison
    wtl_j49 = float(np.mean(fig1["WTL"]["AICD50_99"]))
    wtl_j48 = float(np.mean(fig1["WTL"]["AICD49_99"]))
    wtl_pep = {p: float(np.mean(fig2["WTL"]["peptides_2x_nM"][p])) for p in PEPTIDE_ORDER}
    wtl_probs = _estimate_probs(wtl_j49, wtl_j48, wtl_pep, clamp_unit=True)
    wtl_out = forward_two_pathway(
        wtl_j49, wtl_j48,
        wtl_probs["p49_46"], wtl_probs["p46_43"], wtl_probs["p43_40"],
        wtl_probs["p48_45"], wtl_probs["p45_42"], wtl_probs["p42_38"],
    )

    predictions: Dict[str, dict] = {}
    variant_flux_params: Dict[str, dict] = {}
    for v in VARIANTS:
        pep_raw = {p: float(np.mean(fig2[v]["peptides_2x_nM"][p])) for p in PEPTIDE_ORDER}
        pep_cc = {
            p: _complete_case_mean(fig2[v]["peptides_2x_nM"][p], fig2[v]["raw_missing_mask"][p])
            for p in PEPTIDE_ORDER
        }
        n_miss = {p: int(sum(fig2[v]["raw_missing_mask"][p])) for p in PEPTIDE_ORDER}

        if fig1[v]["is_nd"]:
            predictions[v] = {
                "status": "ND_IN_FIG1",
                "ms_stalled_ab43_nM": float(pep_raw["VIV"] - pep_raw["IAT"]),
                "ms_direct_ab40_nM": float(pep_raw["IAT"]),
                "ms_direct_ab42_nM": float(max(0.0, pep_raw["TVI"] - pep_raw["VVIA"])),
                "ms_direct_ab42_unclamped_nM": float(pep_raw["TVI"] - pep_raw["VVIA"]),
                "n_missing_raw_1to1": n_miss,
            }
            continue

        j49 = float(np.mean(fig1[v]["AICD50_99"]))
        j48 = float(np.mean(fig1[v]["AICD49_99"]))
        f48 = j48 / (j49 + j48)
        tot = j49 + j48
        wth_tot = wth_j49 + wth_j48

        # Model 0: fixed WT-H ratio, scaled only by total AICD flux
        m0_40 = wth_out["Ab40"] * (tot / wth_tot)
        m0_42 = wth_out["Ab42"] * (tot / wth_tot)

        # Model A: variant epsilon-split (j49, j48), WT-H fixed trimming probabilities
        ma = forward_two_pathway(
            j49, j48,
            wth_probs["p49_46"], wth_probs["p46_43"], wth_probs["p43_40"],
            wth_probs["p48_45"], wth_probs["p45_42"], wth_probs["p42_38"],
        )

        # Model B (constrained nonnegative flux, spreadsheet-mean peptides)
        pb_raw = _estimate_probs(j49, j48, pep_raw, clamp_unit=True)
        mb = forward_two_pathway(
            j49, j48,
            pb_raw["p49_46"], pb_raw["p46_43"], pb_raw["p43_40"],
            pb_raw["p48_45"], pb_raw["p45_42"], pb_raw["p42_38"],
        )

        # Model B_cc (sensitivity: complete-case mean excluding silently zeroed missing LC-MS cells)
        pb_cc = _estimate_probs(j49, j48, pep_cc, clamp_unit=True)
        mb_cc = forward_two_pathway(
            j49, j48,
            pb_cc["p49_46"], pb_cc["p46_43"], pb_cc["p43_40"],
            pb_cc["p48_45"], pb_cc["p45_42"], pb_cc["p42_38"],
        )

        # Raw unclamped mass-balance check (preserving negative differences like E14 / A431E)
        unclamped_ab49 = j49 - pep_raw["ITL"]
        unclamped_ab46 = pep_raw["ITL"] - pep_raw["VIV"]
        unclamped_ab43 = pep_raw["VIV"] - pep_raw["IAT"]
        unclamped_ab48 = j48 - pep_raw["VIT"]
        unclamped_ab45 = pep_raw["VIT"] - pep_raw["TVI"]
        unclamped_ab42 = pep_raw["TVI"] - pep_raw["VVIA"]

        variant_flux_params[v] = {
            "j49_nM": j49, "j48_nM": j48, "f48": f48,
            "peptides_2x_raw_mean_nM": pep_raw,
            "peptides_2x_cc_mean_nM": pep_cc,
            "n_missing_raw_1to1": n_miss,
            "probs_constrained": pb_raw,
            "probs_cc_constrained": pb_cc,
            "probs_unclamped": _estimate_probs(j49, j48, pep_raw, clamp_unit=False),
            "unclamped_residuals_nM": {
                "Ab49": unclamped_ab49, "Ab46": unclamped_ab46, "Ab43": unclamped_ab43,
                "Ab48": unclamped_ab48, "Ab45": unclamped_ab45, "Ab42": unclamped_ab42,
            },
        }
        predictions[v] = {
            "status": "QUANTIFIABLE",
            "Model0_ref": {"Ab40_nM": m0_40, "Ab42_nM": m0_42, "ratio_42_40": m0_42 / m0_40},
            "ModelA_eps_only": {"Ab40_nM": ma["Ab40"], "Ab42_nM": ma["Ab42"], "ratio_42_40": ma["ratio_42_40"]},
            "ModelB_eps_plus_proc": {"Ab40_nM": mb["Ab40"], "Ab42_nM": mb["Ab42"], "ratio_42_40": mb["ratio_42_40"], "Ab43_nM": mb["Ab43"]},
            "ModelB_cc_sensitivity": {"Ab40_nM": mb_cc["Ab40"], "Ab42_nM": mb_cc["Ab42"], "ratio_42_40": mb_cc["ratio_42_40"], "Ab43_nM": mb_cc["Ab43"]},
            "ms_direct_unclamped_Ab40_nM": float(pep_raw["IAT"]),
            "ms_direct_unclamped_Ab42_nM": float(unclamped_ab42),
            "ms_stalled_Ab43_unclamped_nM": float(unclamped_ab43),
            "ms_stalled_Ab43_cc_nM": float(pep_cc["VIV"] - pep_cc["IAT"]),
        }

    # Verify WT-H reference prediction agrees with exact hand check
    assert abs(predictions["WTH"]["ModelB_eps_plus_proc"]["Ab40_nM"] - hand_ab40) < 1e-9
    assert abs(predictions["WTH"]["ModelB_eps_plus_proc"]["Ab42_nM"] - hand_ab42) < 1e-9

    frozen = {
        "frozen_before_fig3": True,
        "protocol_date": "2026-12-30",
        "matched_reference": "WTH",
        "wth_hand_check": {
            "j49_nM": wth_j49, "j48_nM": wth_j48,
            "Ab40_hand_nM": hand_ab40, "Ab42_hand_nM": hand_ab42,
            "ratio_hand": hand_ab42 / hand_ab40,
            "probs_constrained": wth_probs,
            "probs_unclamped": wth_raw_probs,
        },
        "wtl_vs_wth_isotope_ms_ratio": {
            "WTL_ratio_42_40": wtl_out["ratio_42_40"],
            "WTH_ratio_42_40": wth_out["ratio_42_40"],
            "log_ratio_diff_WTL_minus_WTH": math.log(wtl_out["ratio_42_40"] / wth_out["ratio_42_40"]),
        },
        "variant_flux_params": variant_flux_params,
        "predictions_nM": predictions,
    }
    write_json("module1_frozen_predictions.json", frozen)
    return frozen


def _score_against_locked_fig3(
    frozen: Dict[str, object],
    fig1: Dict[str, dict],
    fig2: Dict[str, dict],
) -> Dict[str, object]:
    """Unlock Fig 3 ELISA strictly AFTER module1_frozen_predictions.json is written."""
    wb3 = openpyxl.load_workbook(ELIFE_DIR / "elife-102274-fig3-data1-v1.xlsx", data_only=True)
    ws3 = wb3["Fig 3"]
    label_map = {
        "WT-L": "WTL", "WT-H": "WTH", "S169L": "S169L", "S170F": "S170F",
        "G378E": "G378E", "F386S": "F386S", "A431E": "A431E", "A434T": "A434T",
    }
    elisa_wells: Dict[str, Dict[str, List[float]]] = {}
    elisa_censored: Dict[str, Dict[str, bool]] = {}
    for r in range(113, 121):
        lbl = str(ws3.cell(r, 1).value).strip()
        v = label_map[lbl]
        a40_raw = [ws3.cell(r, c).value for c in range(2, 6)]
        a42_raw = [ws3.cell(r, c).value for c in range(6, 10)]
        a40_vals = [float(x) for x in a40_raw if isinstance(x, (int, float))]
        a42_vals = [float(x) for x in a42_raw if isinstance(x, (int, float))]
        cens40 = any(isinstance(x, str) and "<" in x for x in a40_raw) or len(a40_vals) == 0 or (np.mean(a40_vals) <= 0)
        cens42 = any(isinstance(x, str) and "<" in x for x in a42_raw) or len(a42_vals) == 0 or (np.mean(a42_vals) <= 0)
        elisa_wells[v] = {"Ab40": a40_vals, "Ab42": a42_vals}
        elisa_censored[v] = {"Ab40_below_lod": bool(cens40), "Ab42_below_lod": bool(cens42)}
    wb3.close()

    # Non-circular assay scale alignment strictly from WT-H (never mutant outcomes!)
    wth_elisa_40 = float(np.mean(elisa_wells["WTH"]["Ab40"]))
    wth_elisa_42 = float(np.mean(elisa_wells["WTH"]["Ab42"]))
    wth_ms_40 = float(frozen["wth_hand_check"]["Ab40_hand_nM"])
    wth_ms_42 = float(frozen["wth_hand_check"]["Ab42_hand_nM"])
    scale_40 = wth_elisa_40 / wth_ms_40
    scale_42 = wth_elisa_42 / wth_ms_42

    # Also test single shared scale (geometric mean) to expose assay-specific antibody offset
    scale_shared = math.sqrt(scale_40 * scale_42)

    preds = frozen["predictions_nM"]
    per_variant = {}
    for v in VARIANTS:
        vals40 = elisa_wells[v]["Ab40"]
        vals42 = elisa_wells[v]["Ab42"]
        obs40 = float(np.mean(vals40)) if vals40 else 0.0
        obs42 = float(np.mean(vals42)) if vals42 else 0.0
        sd40 = float(np.std(vals40, ddof=1)) if len(vals40) > 1 else 0.0
        sd42 = float(np.std(vals42, ddof=1)) if len(vals42) > 1 else 0.0
        quant_elisa = (obs40 > 0) and (obs42 > 0) and (not elisa_censored[v]["Ab40_below_lod"]) and (not elisa_censored[v]["Ab42_below_lod"])
        obs_ratio = obs42 / obs40 if quant_elisa else None

        entry = {
            "elisa_n_wells_40": len(vals40),
            "elisa_n_wells_42": len(vals42),
            "elisa_Ab40_mean": obs40,
            "elisa_Ab40_sd": sd40,
            "elisa_Ab42_mean": obs42,
            "elisa_Ab42_sd": sd42,
            "elisa_ratio_42_40": obs_ratio,
            "censored": elisa_censored[v],
            "fig1_nd": bool(preds[v]["status"] == "ND_IN_FIG1"),
        }
        if preds[v]["status"] == "QUANTIFIABLE" and quant_elisa:
            for mkey in ("Model0_ref", "ModelA_eps_only", "ModelB_eps_plus_proc", "ModelB_cc_sensitivity"):
                pm = preds[v][mkey]
                p40_s = pm["Ab40_nM"] * scale_40
                p42_s = pm["Ab42_nM"] * scale_42
                p_ratio_s = p42_s / p40_s if p40_s > 0 else float("nan")
                p_ratio_unaligned = pm["ratio_42_40"]
                entry[mkey] = {
                    "pred_Ab40_raw_nM": float(pm["Ab40_nM"]),
                    "pred_Ab42_raw_nM": float(pm["Ab42_nM"]),
                    "pred_Ab40_wth_aligned": float(p40_s),
                    "pred_Ab42_wth_aligned": float(p42_s),
                    "pred_ratio_wth_aligned": float(p_ratio_s),
                    "pred_ratio_unaligned_ms": float(p_ratio_unaligned),
                    "log_err_ratio_aligned": float(math.log(p_ratio_s / obs_ratio)) if (p_ratio_s > 0 and obs_ratio > 0) else 0.0,
                    "abs_log_err_ratio_aligned": float(abs(math.log(p_ratio_s / obs_ratio))) if (p_ratio_s > 0 and obs_ratio > 0) else 0.0,
                    "abs_log_err_ratio_unaligned": float(abs(math.log(p_ratio_unaligned / obs_ratio))) if (p_ratio_unaligned > 0 and obs_ratio > 0) else 0.0,
                    "fold_err_Ab40_aligned": float(obs40 / p40_s) if p40_s > 0 else 0.0,
                    "fold_err_Ab42_aligned": float(obs42 / p42_s) if p42_s > 0 else 0.0,
                }
            # Direct absolute residuals (ELISA - MS_aligned)
            entry["elisa_minus_msB_Ab40"] = float(obs40 - entry["ModelB_eps_plus_proc"]["pred_Ab40_wth_aligned"])
            entry["elisa_minus_msB_Ab42"] = float(obs42 - entry["ModelB_eps_plus_proc"]["pred_Ab42_wth_aligned"])
            entry["ms_stalled_Ab43_nM"] = float(preds[v]["ms_stalled_Ab43_unclamped_nM"])
            entry["ms_stalled_Ab43_cc_nM"] = float(preds[v]["ms_stalled_Ab43_cc_nM"])
        else:
            entry["ms_stalled_Ab43_nM"] = float(preds[v]["ms_stalled_Ab43_unclamped_nM"] if "ms_stalled_Ab43_unclamped_nM" in preds[v] else preds[v]["ms_stalled_ab43_nM"])
        per_variant[v] = entry

    # Variant-equal-weighted primary score across QUANT_MUTANTS (S169L, S170F, G378E, F386S)
    def mae_log(model_key: str, vlist: List[str], field: str = "abs_log_err_ratio_aligned") -> float:
        return float(np.mean([per_variant[v][model_key][field] for v in vlist]))

    primary_mae = {
        m: mae_log(m, QUANT_MUTANTS, "abs_log_err_ratio_aligned")
        for m in ("Model0_ref", "ModelA_eps_only", "ModelB_eps_plus_proc", "ModelB_cc_sensitivity")
    }
    unaligned_mae = {
        m: mae_log(m, QUANT_MUTANTS, "abs_log_err_ratio_unaligned")
        for m in ("Model0_ref", "ModelA_eps_only", "ModelB_eps_plus_proc", "ModelB_cc_sensitivity")
    }
    abs_peptide_mae_log = {
        m: {
            "Ab40_abs_log_mae": float(np.mean([abs(math.log(per_variant[v][m]["fold_err_Ab40_aligned"])) for v in QUANT_MUTANTS])),
            "Ab42_abs_log_mae": float(np.mean([abs(math.log(per_variant[v][m]["fold_err_Ab42_aligned"])) for v in QUANT_MUTANTS])),
        }
        for m in ("Model0_ref", "ModelA_eps_only", "ModelB_eps_plus_proc", "ModelB_cc_sensitivity")
    }

    # LOVO sensitivity
    lovo = {}
    for drop in QUANT_MUTANTS:
        sub = [v for v in QUANT_MUTANTS if v != drop]
        lovo[drop] = {
            "Model0_mae": mae_log("Model0_ref", sub),
            "ModelA_mae": mae_log("ModelA_eps_only", sub),
            "ModelB_mae": mae_log("ModelB_eps_plus_proc", sub),
            "ModelB_cc_mae": mae_log("ModelB_cc_sensitivity", sub),
            "B_minus_A": mae_log("ModelB_eps_plus_proc", sub) - mae_log("ModelA_eps_only", sub),
            "B_minus_0": mae_log("ModelB_eps_plus_proc", sub) - mae_log("Model0_ref", sub),
        }

    # 1,000-draw replicate bootstrap (resampling Fig 1, Fig 2, and Fig 3 replicates within each variant!)
    rng = np.random.default_rng(20261230)
    boot_dBA = []
    boot_dB0 = []
    boot_m0, boot_mA, boot_mB = [], [], []
    for _ in range(1000):
        # Resample WT-H reference
        idx_w = rng.integers(0, 4, size=4)
        wj49 = float(np.mean(np.array(fig1["WTH"]["AICD50_99"])[idx_w]))
        wj48 = float(np.mean(np.array(fig1["WTH"]["AICD49_99"])[idx_w]))
        wpep = {p: float(np.mean(np.array(fig2["WTH"]["peptides_2x_nM"][p])[idx_w])) for p in PEPTIDE_ORDER}
        wp = _estimate_probs(wj49, wj48, wpep, clamp_unit=True)
        wout = forward_two_pathway(wj49, wj48, wp["p49_46"], wp["p46_43"], wp["p43_40"], wp["p48_45"], wp["p45_42"], wp["p42_38"])
        w40e = float(np.mean(rng.choice(elisa_wells["WTH"]["Ab40"], size=len(elisa_wells["WTH"]["Ab40"]), replace=True)))
        w42e = float(np.mean(rng.choice(elisa_wells["WTH"]["Ab42"], size=len(elisa_wells["WTH"]["Ab42"]), replace=True)))
        s40 = w40e / max(wout["Ab40"], 1e-6)
        s42 = w42e / max(wout["Ab42"], 1e-6)

        e0, eA, eB = [], [], []
        for v in QUANT_MUTANTS:
            im = rng.integers(0, 4, size=4)
            mj49 = float(np.mean(np.array(fig1[v]["AICD50_99"])[im]))
            mj48 = float(np.mean(np.array(fig1[v]["AICD49_99"])[im]))
            mpep = {p: float(np.mean(np.array(fig2[v]["peptides_2x_nM"][p])[im])) for p in PEPTIDE_ORDER}
            mp = _estimate_probs(mj49, mj48, mpep, clamp_unit=True)
            ma_o = forward_two_pathway(mj49, mj48, wp["p49_46"], wp["p46_43"], wp["p43_40"], wp["p48_45"], wp["p45_42"], wp["p42_38"])
            mb_o = forward_two_pathway(mj49, mj48, mp["p49_46"], mp["p46_43"], mp["p43_40"], mp["p48_45"], mp["p45_42"], mp["p42_38"])
            o40 = float(np.mean(rng.choice(elisa_wells[v]["Ab40"], size=len(elisa_wells[v]["Ab40"]), replace=True)))
            o42 = float(np.mean(rng.choice(elisa_wells[v]["Ab42"], size=len(elisa_wells[v]["Ab42"]), replace=True)))
            if o40 <= 0 or o42 <= 0:
                continue
            oratio = o42 / o40
            r0 = (wout["Ab42"] * s42) / max(wout["Ab40"] * s40, 1e-9)
            rA = (ma_o["Ab42"] * s42) / max(ma_o["Ab40"] * s40, 1e-9)
            rB = (mb_o["Ab42"] * s42) / max(mb_o["Ab40"] * s40, 1e-9)
            if r0 <= 0 or rA <= 0 or rB <= 0:
                continue
            e0.append(abs(math.log(r0 / oratio)))
            eA.append(abs(math.log(rA / oratio)))
            eB.append(abs(math.log(rB / oratio)))
        if len(e0) == len(QUANT_MUTANTS):
            m0v, mAv, mBv = float(np.mean(e0)), float(np.mean(eA)), float(np.mean(eB))
            boot_m0.append(m0v); boot_mA.append(mAv); boot_mB.append(mBv)
            boot_dBA.append(mBv - mAv); boot_dB0.append(mBv - m0v)

    def ci95(arr: List[float]) -> Dict[str, float]:
        a = np.asarray(arr, dtype=float)
        return {"median": float(np.median(a)), "p025": float(np.percentile(a, 2.5)), "p975": float(np.percentile(a, 97.5))}

    # Stalled Ab43 cross-reactivity diagnostic across all 5 quantifiable non-WTH heavy-isotope + WTL conditions
    diag_vars = ["WTL", "WTH", "S169L", "S170F", "G378E", "F386S"]
    ab43_vec = np.array([per_variant[v]["ms_stalled_Ab43_nM"] for v in diag_vars])
    res40_vec = np.array([per_variant[v]["elisa_minus_msB_Ab40"] for v in diag_vars])
    res42_vec = np.array([per_variant[v]["elisa_minus_msB_Ab42"] for v in diag_vars])
    r40_43, p40_43 = stats.pearsonr(ab43_vec, res40_vec)
    r42_43, p42_43 = stats.pearsonr(ab43_vec, res42_vec)

    # Verdict logic strictly per PROTOCOL.md
    b_beats_all_lovo = all(lovo[d]["B_minus_A"] < 0 and lovo[d]["B_minus_0"] < 0 for d in QUANT_MUTANTS)
    ci_ba = ci95(boot_dBA)
    ci_b0 = ci95(boot_dB0)
    if b_beats_all_lovo and ci_ba["p975"] < 0 and ci_b0["p975"] < 0:
        verdict = "SUPPORTS_DOWNSTREAM_PROCESSIVITY_IN_ASSAY"
    elif primary_mae["ModelB_eps_plus_proc"] < min(primary_mae["Model0_ref"], primary_mae["ModelA_eps_only"]):
        verdict = "INCONCLUSIVE_DIRECTIONAL_TREND_BOOTSTRAP_OR_LOVO_CROSSES_ZERO"
    else:
        verdict = "NO_ADVANTAGE_OVER_SIMPLER_MODELS"

    return {
        "scale_alignment_from_WTH_only": {
            "scale_Ab40_elisa_per_nM": float(scale_40),
            "scale_Ab42_elisa_per_nM": float(scale_42),
            "ratio_scale_42_over_40": float(scale_42 / scale_40),
            "scale_shared_geom_mean": float(scale_shared),
        },
        "primary_log_ratio_mae_4mutants": primary_mae,
        "unaligned_ms_ratio_mae_4mutants": unaligned_mae,
        "abs_peptide_log_mae_4mutants": abs_peptide_mae_log,
        "bootstrap_1000_ci95": {
            "Model0_mae": ci95(boot_m0),
            "ModelA_mae": ci95(boot_mA),
            "ModelB_mae": ci95(boot_mB),
            "ModelB_minus_ModelA": ci95(boot_dBA),
            "ModelB_minus_Model0": ci95(boot_dB0),
            "frac_draws_B_beats_A": float(np.mean(np.array(boot_dBA) < 0)),
            "frac_draws_B_beats_0": float(np.mean(np.array(boot_dB0) < 0)),
        },
        "lovo_sensitivity": lovo,
        "ab43_cross_reactivity_diagnostic": {
            "variants": diag_vars,
            "ms_stalled_Ab43_nM": ab43_vec.tolist(),
            "elisa_minus_msB_Ab40": res40_vec.tolist(),
            "elisa_minus_msB_Ab42": res42_vec.tolist(),
            "pearson_r_Ab43_vs_res40": float(r40_43),
            "pearson_p_Ab43_vs_res40": float(p40_43),
            "pearson_r_Ab43_vs_res42": float(r42_43),
            "pearson_p_Ab43_vs_res42": float(p42_43),
            "F386S_fold_obs_over_pred_Ab40": float(per_variant["F386S"]["ModelB_eps_plus_proc"]["fold_err_Ab40_aligned"]),
            "F386S_fold_obs_over_pred_Ab42": float(per_variant["F386S"]["ModelB_eps_plus_proc"]["fold_err_Ab42_aligned"]),
        },
        "per_variant": per_variant,
        "verdict": verdict,
        "b_beats_all_lovo": bool(b_beats_all_lovo),
    }


def _plot(res: Dict[str, object]) -> None:
    setup_mpl()
    fig, axes = plt.subplots(2, 2, figsize=(10.2, 7.6))
    pv = res["per_variant"]

    # Panel A: Observed ELISA vs Predicted Ab42/Ab40 Ratio (log scale)
    ax = axes[0, 0]
    vlist = ["WTL", "WTH"] + QUANT_MUTANTS
    x = np.arange(len(vlist))
    w = 0.20
    obs_r = [pv[v]["elisa_ratio_42_40"] for v in vlist]
    m0_r = [pv[v]["Model0_ref"]["pred_ratio_wth_aligned"] for v in vlist]
    ma_r = [pv[v]["ModelA_eps_only"]["pred_ratio_wth_aligned"] for v in vlist]
    mb_r = [pv[v]["ModelB_eps_plus_proc"]["pred_ratio_wth_aligned"] for v in vlist]
    ax.bar(x - 1.5 * w, obs_r, w, color=PALETTE["navy"], label="ELISA Fig 3 (obs)")
    ax.bar(x - 0.5 * w, m0_r, w, color=PALETTE["muted"], label="Model 0 (ref)")
    ax.bar(x + 0.5 * w, ma_r, w, color=PALETTE["amber"], label="Model A (ε-split)")
    ax.bar(x + 1.5 * w, mb_r, w, color=PALETTE["teal"], label="Model B (ε + proc.)")
    ax.set_yscale("log")
    ax.set_xticks(x)
    ax.set_xticklabels(vlist)
    ax.set_ylabel("Aβ42 / Aβ40 ratio (log scale)")
    ax.set_title("A. Blind Out-of-Assay Ratio Prediction (WT-H Aligned)")
    ax.legend(fontsize=7.2, loc="upper left", ncol=2)

    # Panel B: Primary Log-Ratio MAE + 1,000-draw Bootstrap 95% CI & LOVO
    ax = axes[0, 1]
    labels = ["Model 0\n(ref ratio)", "Model A\n(ε-split)", "Model B\n(ε + proc.)", "Model B-CC\n(no-zero miss.)"]
    keys = ["Model0_ref", "ModelA_eps_only", "ModelB_eps_plus_proc", "ModelB_cc_sensitivity"]
    vals = [res["primary_log_ratio_mae_4mutants"][k] for k in keys]
    cols = [PALETTE["muted"], PALETTE["amber"], PALETTE["teal"], PALETTE["sky"]]
    bars = ax.bar(np.arange(4), vals, color=cols, width=0.58)
    # Overlay bootstrap 95% CIs on first three
    ci = res["bootstrap_1000_ci95"]
    for i, ck in enumerate(("Model0_mae", "ModelA_mae", "ModelB_mae")):
        lo = vals[i] - ci[ck]["p025"]
        hi = ci[ck]["p975"] - vals[i]
        ax.errorbar(i, vals[i], yerr=[[max(0.0, lo)], [max(0.0, hi)]], fmt="none", ecolor=PALETTE["navy"], capsize=4, lw=1.2)
    for b, val in zip(bars, vals):
        ax.text(b.get_x() + b.get_width() / 2 + 0.08, val + 0.06, f"{val:.3f}", ha="left", va="bottom", fontsize=7.0, bbox={"facecolor": "white", "edgecolor": "none", "alpha": 0.78, "pad": 0.6})
    ax.set_xticks(np.arange(4))
    ax.set_xticklabels(labels, fontsize=7.8)
    ax.set_ylabel("MAE in log(Aβ42 / Aβ40) across 4 mutants")
    ax.set_title("B. Out-of-Assay Log-Ratio Error (95% Bootstrap CI)")

    # Panel C: Absolute Ab40 & Ab42 Fold Errors (ELISA / Model B aligned)
    ax = axes[1, 0]
    xm = np.arange(len(QUANT_MUTANTS))
    f40 = [pv[v]["ModelB_eps_plus_proc"]["fold_err_Ab40_aligned"] for v in QUANT_MUTANTS]
    f42 = [pv[v]["ModelB_eps_plus_proc"]["fold_err_Ab42_aligned"] for v in QUANT_MUTANTS]
    ax.bar(xm - 0.18, f40, 0.34, color=PALETTE["indigo"], label="Aβ40 (ELISA / pred)")
    ax.bar(xm + 0.18, f42, 0.34, color=PALETTE["crimson"], label="Aβ42 (ELISA / pred)")
    ax.axhline(1.0, color=PALETTE["slate"], ls="--", lw=1.0, label="Perfect match (1.0×)")
    ax.set_xticks(xm)
    ax.set_xticklabels(QUANT_MUTANTS)
    ax.set_ylabel("Observed / Predicted (fold)")
    ax.set_title("C. Absolute Peptide Audit Exposes F386S Excess")
    ax.legend(fontsize=7.3, loc="upper left")

    # Panel D: Stalled Aβ43 Pool vs Absolute ELISA Residual (Cross-Reactivity Test)
    ax = axes[1, 1]
    diag = res["ab43_cross_reactivity_diagnostic"]
    a43 = np.array(diag["ms_stalled_Ab43_nM"])
    r40 = np.array(diag["elisa_minus_msB_Ab40"])
    r42 = np.array(diag["elisa_minus_msB_Ab42"])
    ax.scatter(a43, r40, s=46, color=PALETTE["indigo"], label=f"Aβ40 resid (r={diag['pearson_r_Ab43_vs_res40']:.2f})")
    ax.scatter(a43, r42, s=46, marker="s", color=PALETTE["crimson"], label=f"Aβ42 resid (r={diag['pearson_r_Ab43_vs_res42']:.2f})")
    for lbl, xv, yv in zip(diag["variants"], a43, r42):
        ax.annotate(lbl, (xv, yv), xytext=(4, 4), textcoords="offset points", fontsize=6.9, color=PALETTE["navy"])
    ax.axhline(0.0, color=PALETTE["slate"], ls="--", lw=0.9)
    ax.set_xlabel("MS-derived stalled Aβ43 = [VIV] − [IAT] (nM)")
    ax.set_ylabel("ELISA observed − Model B aligned")
    ax.set_title("D. Stalled Aβ43 Cross-Reactivity Residual Check")
    ax.legend(fontsize=7.3, loc="upper left")

    fig.suptitle(
        "Module 1: Gamma-Secretase Out-of-Assay Identifiability (eLife 102274, Fig 1+2 → Fig 3 ELISA)",
        fontsize=10.8, fontweight="bold", y=1.01,
    )
    fig.tight_layout()
    save_fig(fig, "M1_gsecretase_out_of_assay")


def run() -> Dict[str, object]:
    math_check = _verify_math_and_recovery()
    fig1, fig2 = _load_fig1_fig2_inputs()
    frozen = _build_frozen_predictions(fig1, fig2)
    scored = _score_against_locked_fig3(frozen, fig1, fig2)
    payload = {
        "module": "M1_gsecretase_out_of_assay",
        "epistemic_tags": {
            "elife_measurements": "OBSERVED DATA",
            "markov_conservation_and_invariance": "CONDITIONAL MATH",
            "synthetic_recovery": "EXPLORATORY SIMULATION",
        },
        "verification_checks": math_check,
        "wth_hand_check": frozen["wth_hand_check"],
        "wtl_vs_wth_isotope_ms_ratio": frozen["wtl_vs_wth_isotope_ms_ratio"],
        "variant_flux_params": frozen["variant_flux_params"],
        **scored,
    }
    write_json("module1_gsecretase_out_of_assay.json", payload)
    _plot(payload)
    print(
        f"  [M1] MAE log(Aβ42/Aβ40): M0={payload['primary_log_ratio_mae_4mutants']['Model0_ref']:.3f}, "
        f"MA={payload['primary_log_ratio_mae_4mutants']['ModelA_eps_only']:.3f}, "
        f"MB={payload['primary_log_ratio_mae_4mutants']['ModelB_eps_plus_proc']:.3f} | "
        f"Verdict={payload['verdict']}"
    )
    return payload


if __name__ == "__main__":
    run()
