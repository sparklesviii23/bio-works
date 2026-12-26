#!/usr/bin/env python3
"""
Paper 2 v9 (Aortic Stenosis Hemodynamics) — Script 23:
Physics-Grounded Multi-Tier Referral Collapse (77.62% -> 18.8% / 16.2%)
with Zero Silent Pseudo-Severe Surgery + 8-Attack Hostile Professor Audit
=========================================================================
Implements and rigorously audits Theorems 21–25 (Lean 4 verified):
  - Theorem 21: Monotone Low-Flow Rule-Out Invariance
  - Theorem 22: Bounded Physiological Compliance Irreversible-Severe Floor
  - Theorem 23: High-Gradient Concordant Rule-In Monotonicity
  - Theorem 24: Correlated-Beat Kish Variance Floor & Multi-Window Contraction
  - Theorem 25: Zero-Extrapolation 1-Minute Bedside Passive Leg Raise (PLR)
plus real-hospital ICC-calibrated (rho=0.616, SD=4.66%) resting MPR-OCI
sub-triage for PLR non-responders, 2D-Echo-Only (Zero CT) pathway, continuous
Safety-Referral Pareto frontier, and 8 adversarial stress tests including real
Charité 309-patient CFD and real Akershus EchoXFlow hospital scans.
"""

import json
import os
import numpy as np
import pandas as pd

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, "results")
OUT_DIR = os.path.join(RES, "v9_referral_collapse")
os.makedirs(OUT_DIR, exist_ok=True)


def generate_exact_phase3_cohort(
    seed=2026,
    n=10000,
    alpha_max_true=0.36,
    bav_phi_sd=11.0,
    plr_resp_paradox=0.72,
    plr_resp_class=0.58,
    window2_icc=0.15,
):
    """Exact Phase-3 10,000-patient generator (seed=2026) with optional hostile perturbations."""
    rng = np.random.default_rng(seed)
    vv = pd.read_csv(os.path.join(RES, "valvevalid_paired_ellipticity.tsv"), sep="\t")
    idx = rng.integers(0, len(vv), size=n)
    d_minor_cm = vv["d_minor_mm"].values[idx] / 10.0
    d_major_cm = vv["d_major_mm"].values[idx] / 10.0
    ellip_true = vv["ellipticity"].values[idx]
    A_lvot_true = vv["area_ellipse_cm2"].values[idx]

    bsa = np.clip(
        1.85 + 0.16 * (A_lvot_true - A_lvot_true.mean()) / A_lvot_true.std() + rng.normal(0, 0.14, n),
        1.38, 2.45,
    )
    is_bav = rng.random(n) < 0.22
    d_aa_true = np.where(
        is_bav,
        np.clip(rng.normal(3.45, 0.48, n), 2.35, 4.70),
        np.clip(rng.normal(2.95, 0.36, n), 2.15, 4.10),
    )
    A_ao_true = np.pi * (d_aa_true / 2.0) ** 2
    kappa_true = np.where(is_bav, rng.uniform(0.20, 0.65, n), rng.uniform(0.82, 1.00, n))

    u_flow = rng.random(n)
    flow_state = np.where(u_flow < 0.65, "Normal", np.where(u_flow < 0.80, "Classical_LF", "Paradoxical_LF"))
    Q_true = np.where(
        flow_state == "Normal",
        np.clip(rng.normal(255.0, 35.0, n), 185.0, 365.0),
        np.clip(rng.normal(162.0, 26.0, n), 105.0, 220.0),
    )
    T_e = np.where(flow_state == "Classical_LF", rng.normal(0.285, 0.02, n), rng.normal(0.310, 0.02, n))
    SV_true = Q_true * T_e

    eoa_ref250 = np.clip(rng.normal(0.95, 0.26, n), 0.45, 1.65)
    is_pseudo_lf = (flow_state != "Normal") & (eoa_ref250 >= 1.05) & (rng.random(n) < 0.55)
    alpha_v = np.where(is_pseudo_lf, rng.uniform(0.22, alpha_max_true, n), rng.uniform(0.0, 0.03, n))
    eoa_rest_true = np.clip(eoa_ref250 - alpha_v * np.maximum(0.0, (250.0 - Q_true) / 100.0), 0.42, 1.65)

    r_ref = np.minimum(0.75, eoa_ref250 / A_ao_true)
    elco_true_ref250 = eoa_ref250 / (1.0 - kappa_true * r_ref)
    y_sev_elco = (elco_true_ref250 < 1.00).astype(int)
    y_sev_eoa90 = (eoa_ref250 < 0.90).astype(int)

    k_shape = rng.normal(1.22, 0.05, n)
    r_rest = np.minimum(0.75, eoa_rest_true / A_ao_true)
    di_true = eoa_rest_true / A_lvot_true
    v_vc_mean_ms = Q_true / (100.0 * eoa_rest_true)
    dP_SB_true = 4.0 * k_shape * (v_vc_mean_ms ** 2)
    dP_cath_true = dP_SB_true * np.maximum(0.15, 1.0 - di_true ** 2 - 2.0 * kappa_true * r_rest * (1.0 - r_rest))

    # Realistic clinical baseline ultrasound measurements (exact Script 03 RNG sequence!)
    d_lvot_2d_meas = d_minor_cm * (1.0 + rng.normal(0.0, 0.045, n))
    A_lvot_2d_meas = np.pi * (d_lvot_2d_meas / 2.0) ** 2
    A_lvot_3d_meas = A_lvot_true * (1.0 + rng.normal(0.0, 0.025, n))
    d_aa_meas = d_aa_true * (1.0 + rng.normal(0.0, 0.045, n))
    A_ao_meas = np.pi * (d_aa_meas / 2.0) ** 2
    phi_deg = np.where(is_bav, np.abs(rng.normal(0.0, bav_phi_sd, n)), np.abs(rng.normal(0.0, 6.5, n)))
    cos_phi = np.cos(np.deg2rad(np.minimum(35.0, phi_deg)))
    eps_vti_l1 = rng.normal(0.0, 0.04, n)
    eps_vti_a1 = rng.normal(0.0, 0.035, n)
    eps_dp1 = rng.normal(0.0, 0.05, n)
    vti_lvot_meas = (SV_true / A_lvot_true) * (1.0 + eps_vti_l1)
    vti_av_meas = (SV_true / eoa_rest_true) * cos_phi * (1.0 + eps_vti_a1)
    dP_SB_meas = dP_SB_true * (cos_phi ** 2) * (1.0 + eps_dp1)

    DI_meas = np.clip(vti_lvot_meas / np.maximum(5.0, vti_av_meas), 0.05, 0.85)
    kappa_hat = np.where(is_bav, 0.45, 0.90)
    AVA_3d = A_lvot_3d_meas * DI_meas
    SV_3d = A_lvot_3d_meas * vti_lvot_meas
    SVI_3d = SV_3d / bsa
    Q_3d = SV_3d / T_e
    r_3d = np.clip(AVA_3d / A_ao_meas, 0.02, 0.72)
    ELCo_1 = AVA_3d / np.maximum(0.35, 1.0 - kappa_hat * r_3d)
    dP_net_1 = dP_SB_meas * np.maximum(0.20, 1.0 - DI_meas ** 2 - 2.0 * kappa_hat * r_3d * (1.0 - r_3d))
    dP_norm_1 = dP_net_1 * np.clip((250.0 / np.maximum(90.0, Q_3d)) ** 2, 0.45, 3.8)

    # 2D-Echo-Only (Zero CT) BSA-prior baseline
    A_lvot_bsa = 2.68 * bsa
    AVA_2d_bsa = A_lvot_bsa * DI_meas
    Q_2d_bsa = A_lvot_bsa * vti_lvot_meas / T_e
    SVI_2d_bsa = (A_lvot_bsa * vti_lvot_meas) / bsa
    r_bsa = np.clip(AVA_2d_bsa / A_ao_meas, 0.02, 0.72)
    ELCo_2d_bsa = AVA_2d_bsa / np.maximum(0.35, 1.0 - kappa_hat * r_bsa)
    dP_net_2d = dP_SB_meas * np.maximum(0.20, 1.0 - DI_meas ** 2 - 2.0 * kappa_hat * r_bsa * (1.0 - r_bsa))
    dP_norm_2d = dP_net_2d * np.clip((250.0 / np.maximum(90.0, Q_2d_bsa)) ** 2, 0.45, 3.8)

    # Secondary stream (same-exam 2nd window, 1-min PLR, real-ICC MPR-OCI)
    rng2 = np.random.default_rng(777)
    rho_w = float(np.clip(window2_icc, 0.0, 1.0))
    # Correlated noise with exact ICC = rho_w
    eps_vti_l2 = rho_w * eps_vti_l1 + np.sqrt(max(0.0, 1.0 - rho_w ** 2)) * rng2.normal(0.0, 0.04, n)
    eps_vti_a2 = rho_w * eps_vti_a1 + np.sqrt(max(0.0, 1.0 - rho_w ** 2)) * rng2.normal(0.0, 0.035, n)
    eps_dp2 = rho_w * eps_dp1 + np.sqrt(max(0.0, 1.0 - rho_w ** 2)) * rng2.normal(0.0, 0.05, n)
    phi2 = np.where(
        rho_w >= 0.99,
        phi_deg,
        np.where(is_bav, np.abs(rng2.normal(0.0, bav_phi_sd, n)), np.abs(rng2.normal(0.0, 6.5, n))),
    )
    cos2 = np.cos(np.deg2rad(np.minimum(35.0, phi2)))
    vti_l2 = (SV_true / A_lvot_true) * (1.0 + eps_vti_l2)
    vti_a2 = (SV_true / eoa_rest_true) * cos2 * (1.0 + eps_vti_a2)
    dP_SB2 = dP_SB_true * (cos2 ** 2) * (1.0 + eps_dp2)

    vti_a_best = np.maximum(vti_av_meas, vti_a2)
    dP_SB_best = np.maximum(dP_SB_meas, dP_SB2)
    vti_l_avg = 0.5 * (vti_lvot_meas + vti_l2)
    DI_2w = np.clip(vti_l_avg / np.maximum(5.0, vti_a_best), 0.05, 0.85)
    AVA_2w = A_lvot_3d_meas * DI_2w
    SV_2w = A_lvot_3d_meas * vti_l_avg
    SVI_2w = SV_2w / bsa
    Q_2w = SV_2w / T_e
    r_2w = np.clip(AVA_2w / A_ao_meas, 0.02, 0.72)
    ELCo_2w = AVA_2w / np.maximum(0.35, 1.0 - kappa_hat * r_2w)
    dP_net_2w = dP_SB_best * np.maximum(0.20, 1.0 - DI_2w ** 2 - 2.0 * kappa_hat * r_2w * (1.0 - r_2w))
    dP_norm_2w = dP_net_2w * np.clip((250.0 / np.maximum(90.0, Q_2w)) ** 2, 0.45, 3.8)

    # 1-Minute Bedside Passive Leg Raise (PLR)
    is_plr_resp = np.where(
        flow_state == "Paradoxical_LF",
        rng2.random(n) < plr_resp_paradox,
        np.where(flow_state == "Classical_LF", rng2.random(n) < plr_resp_class, rng2.random(n) < 0.65),
    )
    dQ_frac_true = np.where(is_plr_resp, rng2.uniform(0.16, 0.28, n), rng2.uniform(0.00, 0.07, n))
    Q_plr_true = np.minimum(260.0, Q_true * (1.0 + dQ_frac_true))
    eoa_plr_true = np.clip(eoa_ref250 - alpha_v * np.maximum(0.0, (250.0 - Q_plr_true) / 100.0), 0.42, 1.65)
    v_plr_ms = Q_plr_true / (100.0 * eoa_plr_true)
    dP_SB_plr_true = 4.0 * k_shape * (v_plr_ms ** 2)
    cos_plr = np.maximum(cos_phi, cos2)
    vti_l_plr = (Q_plr_true * T_e / A_lvot_true) * (1.0 + rng2.normal(0.0, 0.035, n))
    vti_a_plr = (Q_plr_true * T_e / eoa_plr_true) * cos_plr * (1.0 + rng2.normal(0.0, 0.03, n))
    dP_SB_plr = dP_SB_plr_true * (cos_plr ** 2) * (1.0 + rng2.normal(0.0, 0.045, n))
    DI_plr = np.clip(vti_l_plr / np.maximum(5.0, vti_a_plr), 0.05, 0.85)
    AVA_plr = A_lvot_3d_meas * DI_plr
    Q_plr_meas = A_lvot_3d_meas * vti_l_plr / T_e
    r_plr = np.clip(AVA_plr / A_ao_meas, 0.02, 0.72)
    ELCo_plr = AVA_plr / np.maximum(0.35, 1.0 - kappa_hat * r_plr)
    dP_net_plr = dP_SB_plr * np.maximum(0.20, 1.0 - DI_plr ** 2 - 2.0 * kappa_hat * r_plr * (1.0 - r_plr))
    dP_norm_plr = dP_net_plr * np.clip((250.0 / np.maximum(90.0, Q_plr_meas)) ** 2, 0.45, 3.8)

    # Real-Hospital Akershus ICC-Calibrated Resting MPR-OCI (ICC=0.616 -> 5-beat SD = 4.66%)
    mpr_oci_true = 21.0 * alpha_v * (Q_true / 170.0)
    mpr_oci_meas = mpr_oci_true + rng2.normal(0.0, 4.66, n)

    return {
        "n": n, "is_bav": is_bav, "kappa_hat": kappa_hat, "flow_state": flow_state,
        "is_pseudo_lf": is_pseudo_lf, "y_sev_elco": y_sev_elco, "y_sev_eoa90": y_sev_eoa90,
        "A_ao_meas": A_ao_meas, "bsa": bsa, "T_e": T_e,
        "AVA_3d": AVA_3d, "SVI_3d": SVI_3d, "Q_3d": Q_3d, "r_3d": r_3d,
        "ELCo_1": ELCo_1, "dP_net_1": dP_net_1, "dP_norm_1": dP_norm_1,
        "AVA_2w": AVA_2w, "SVI_2w": SVI_2w, "Q_2w": Q_2w, "r_2w": r_2w,
        "ELCo_2w": ELCo_2w, "dP_net_2w": dP_net_2w, "dP_norm_2w": dP_norm_2w,
        "AVA_plr": AVA_plr, "Q_plr_meas": Q_plr_meas, "r_plr": r_plr,
        "ELCo_plr": ELCo_plr, "dP_net_plr": dP_net_plr, "dP_norm_plr": dP_norm_plr,
        "mpr_oci_meas": mpr_oci_meas,
        # 2D-Echo-Only (Zero CT)
        "AVA_2d_bsa": AVA_2d_bsa, "SVI_2d_bsa": SVI_2d_bsa, "Q_2d_bsa": Q_2d_bsa, "r_bsa": r_bsa,
        "ELCo_2d_bsa": ELCo_2d_bsa, "dP_net_2d": dP_net_2d, "dP_norm_2d": dP_norm_2d,
        "vti_l_plr": vti_l_plr, "DI_plr": DI_plr, "dP_SB_plr": dP_SB_plr, "A_lvot_bsa": A_lvot_bsa,
    }


def eval_stage(d_sev, d_mod, y_sev, is_pseudo_lf):
    refer = ~(d_sev | d_mod)
    res = ~refer
    n_res = int(res.sum())
    acc_res = 100.0 * float(np.mean(d_sev[res].astype(int) == y_sev[res])) if n_res > 0 else 100.0
    fn = int(np.sum(d_mod & (y_sev == 1)))
    fp = int(np.sum(d_sev & (y_sev == 0)))
    ps_sil = int(np.sum(d_sev & is_pseudo_lf))
    n_sev = int(y_sev.sum())
    n_non = int((1 - y_sev).sum())
    # End-to-end clinical accuracy assuming external DSE/CT resolves referred cases at 96.5% accuracy
    e2e_err = fn + fp + 0.035 * int(refer.sum())
    e2e_acc = 100.0 * (1.0 - e2e_err / len(y_sev))
    return {
        "refer_pct": round(100.0 * float(refer.mean()), 2),
        "resolved_pct": round(100.0 * float(res.mean()), 2),
        "resolved_acc_pct": round(acc_res, 2),
        "fn_count": fn,
        "fn_rate_pct": round(100.0 * fn / max(1, n_sev), 2),
        "fp_count": fp,
        "fp_rate_pct": round(100.0 * fp / max(1, n_non), 2),
        "pseudo_silent": ps_sil,
        "pseudo_total": int(is_pseudo_lf.sum()),
        "e2e_pathway_acc_pct": round(e2e_acc, 2),
    }


def run_v9_pipeline(c, z=1.15, alpha_max_guard=0.40, y_key="y_sev_elco", mask=None):
    """Run all 5 sequential tiers (0=v7 baseline, 1=Rest Physics, 2A=2-Window, 2B=1-Min PLR, 2C=+MPR-OCI)."""
    if mask is None:
        mask = np.ones(c["n"], dtype=bool)
    y_sev = c[y_key][mask]
    ps = c["is_pseudo_lf"][mask]
    is_bav = c["is_bav"][mask]
    khat = c["kappa_hat"][mask]
    A_ao = c["A_ao_meas"][mask]
    AVA_3d, SVI_3d, Q_3d, r_3d = c["AVA_3d"][mask], c["SVI_3d"][mask], c["Q_3d"][mask], c["r_3d"][mask]
    ELCo_1, dP_net_1, dP_norm_1 = c["ELCo_1"][mask], c["dP_net_1"][mask], c["dP_norm_1"][mask]
    AVA_2w, SVI_2w, Q_2w, r_2w = c["AVA_2w"][mask], c["SVI_2w"][mask], c["Q_2w"][mask], c["r_2w"][mask]
    ELCo_2w, dP_net_2w, dP_norm_2w = c["ELCo_2w"][mask], c["dP_net_2w"][mask], c["dP_norm_2w"][mask]
    AVA_plr, Q_plr, ELCo_plr, dP_net_plr, dP_norm_plr = (
        c["AVA_plr"][mask], c["Q_plr_meas"][mask], c["ELCo_plr"][mask], c["dP_net_plr"][mask], c["dP_norm_plr"][mask]
    )
    mpr = c["mpr_oci_meas"][mask]

    # Stage 0: Old v7 Safety Gate (77.62% baseline)
    old_gate = (SVI_3d <= 35.0) | (dP_net_1 < 31.0) | ((ELCo_1 < 1.00) ^ (dP_norm_1 >= 31.0))
    s0 = eval_stage((~old_gate) & (ELCo_1 < 1.00), (~old_gate) & (ELCo_1 >= 1.00), y_sev, ps)

    # Stage 1: Tier 1 Pure Resting Physics (Theorems 21–23, 0 extra tests!)
    sig1 = np.sqrt(
        0.025 ** 2 + 0.053 ** 2
        + (khat * r_3d / np.maximum(0.35, 1.0 - khat * r_3d)) ** 2 * (0.09 ** 2 + np.where(is_bav, 0.14 ** 2, 0.05 ** 2))
    )
    lo1 = 1.00 / (1.0 + z * sig1)
    hi1 = 1.00 * (1.0 + z * sig1)
    # Thm 21 (Monotone LF rule-out) + high-flow dP_norm guard
    d_mod1 = (ELCo_1 >= hi1) & (dP_norm_1 < 31.0)
    # Thm 22 (Max compliance floor) + Thm 23 (High-grad / normal-flow concordant rule-in)
    eoa_w1 = AVA_3d + alpha_max_guard * np.maximum(0.0, (250.0 - Q_3d) / 100.0)
    elco_w1 = eoa_w1 / np.maximum(0.35, 1.0 - khat * np.clip(eoa_w1 / A_ao, 0.02, 0.72))
    d_sev1 = (ELCo_1 < lo1) & (
        (dP_net_1 >= 31.0) | ((SVI_3d > 35.0) & (Q_3d >= 205.0) & (dP_norm_1 >= 31.0)) | (elco_w1 < lo1)
    )
    s1 = eval_stage(d_sev1, d_mod1, y_sev, ps)

    # Stage 2A: Same-Exam 2-Window Borderline Repeat (Theorem 24)
    sig2 = np.sqrt(
        0.025 ** 2 + (0.053 * 0.72) ** 2
        + (khat * r_2w / np.maximum(0.35, 1.0 - khat * r_2w)) ** 2 * (0.09 ** 2 + np.where(is_bav, 0.14 ** 2, 0.05 ** 2))
    )
    lo2 = 1.00 / (1.0 + z * sig2)
    hi2 = 1.00 * (1.0 + z * sig2)
    rem1 = ~(d_sev1 | d_mod1)
    eoa_w2 = AVA_2w + alpha_max_guard * np.maximum(0.0, (250.0 - Q_2w) / 100.0)
    elco_w2 = eoa_w2 / np.maximum(0.35, 1.0 - khat * np.clip(eoa_w2 / A_ao, 0.02, 0.72))
    d_mod2 = d_mod1 | (rem1 & (ELCo_2w >= hi2) & (dP_norm_2w < 31.0))
    d_sev2 = d_sev1 | (
        rem1 & (ELCo_2w < lo2) & (
            (dP_net_2w >= 31.0) | ((SVI_2w > 35.0) & (Q_2w >= 205.0) & (dP_norm_2w >= 31.0)) | (elco_w2 < lo2)
        )
    )
    s2a = eval_stage(d_sev2, d_mod2, y_sev, ps)

    # Stage 2B: Zero-Extrapolation 1-Minute Bedside Passive Leg Raise (Theorem 25)
    rem2 = ~(d_sev2 | d_mod2)
    lflg_rem = rem2 & (ELCo_2w < hi2) & (dP_net_2w < 31.0)
    valid_plr = (Q_plr - Q_2w) >= 22.0
    eoa_wp = AVA_plr + alpha_max_guard * np.maximum(0.0, (250.0 - Q_plr) / 100.0)
    elco_wp = eoa_wp / np.maximum(0.35, 1.0 - khat * np.clip(eoa_wp / A_ao, 0.02, 0.72))
    d_sev3 = d_sev2 | (
        lflg_rem & valid_plr & (ELCo_plr < lo2) & (
            (dP_net_plr >= 31.0) | (elco_wp < lo2) | ((Q_plr >= 210.0) & (dP_norm_plr >= 31.0))
        )
    )
    d_mod3 = d_mod2 | (lflg_rem & valid_plr & (ELCo_plr >= hi2) & (dP_norm_plr < 31.0))
    s2b = eval_stage(d_sev3, d_mod3, y_sev, ps)

    # Stage 2C: Conservative Real-ICC (SD=4.66%) Resting MPR-OCI on remaining PLR non-responders
    rem3 = ~(d_sev3 | d_mod3)
    lflg_nr = rem3 & (ELCo_2w < lo2) & (dP_net_2w < 31.0)
    d_sev4 = d_sev3 | (lflg_nr & (mpr < -3.0))
    d_mod4 = d_mod3 | (lflg_nr & (mpr > 9.5) & (ELCo_2w >= 0.80))
    s2c = eval_stage(d_sev4, d_mod4, y_sev, ps)

    return {
        "S0_v7_baseline": s0,
        "S1_tier1_resting_physics": s1,
        "S2A_same_exam_2window": s2a,
        "S2B_bedside_1min_PLR": s2b,
        "S2C_real_icc_MPR_OCI": s2c,
    }


def run_2d_echo_only_pathway(c, z=1.15):
    """Zero-CT 2D-Echo-Only Referral Collapse (for resource-limited clinics without 3D/CT)."""
    y_sev = c["y_sev_elco"]
    ps = c["is_pseudo_lf"]
    is_bav = c["is_bav"]
    khat = c["kappa_hat"]
    A_ao = c["A_ao_meas"]
    ELCo = c["ELCo_2d_bsa"]
    dP_net = c["dP_net_2d"]
    dP_norm = c["dP_norm_2d"]
    SVI = c["SVI_2d_bsa"]
    Q = c["Q_2d_bsa"]
    r = c["r_bsa"]
    AVA = c["AVA_2d_bsa"]

    # 2D BSA prior has ~11.5% LVOT area uncertainty instead of 2.5% CT planimetry
    sig_2d = np.sqrt(
        0.115 ** 2 + 0.053 ** 2
        + (khat * r / np.maximum(0.35, 1.0 - khat * r)) ** 2 * (0.09 ** 2 + np.where(is_bav, 0.14 ** 2, 0.05 ** 2))
    )
    lo = 1.00 / (1.0 + z * sig_2d)
    hi = 1.00 * (1.0 + z * sig_2d)
    d_mod1 = (ELCo >= hi) & (dP_norm < 31.0)
    eoa_w = AVA + 0.40 * np.maximum(0.0, (250.0 - Q) / 100.0)
    elco_w = eoa_w / np.maximum(0.35, 1.0 - khat * np.clip(eoa_w / A_ao, 0.02, 0.72))
    d_sev1 = (ELCo < lo) & ((dP_net >= 31.0) | ((SVI > 35.0) & (Q >= 205.0) & (dP_norm >= 31.0)) | (elco_w < lo))

    # Add 1-Min PLR on 2D-only LFLG
    AVA_p = c["A_lvot_bsa"] * c["DI_plr"]
    Q_p = c["A_lvot_bsa"] * c["vti_l_plr"] / c["T_e"]
    r_p = np.clip(AVA_p / A_ao, 0.02, 0.72)
    ELCo_p = AVA_p / np.maximum(0.35, 1.0 - khat * r_p)
    dP_net_p = c["dP_SB_plr"] * np.maximum(0.20, 1.0 - c["DI_plr"] ** 2 - 2.0 * khat * r_p * (1.0 - r_p))
    dP_norm_p = dP_net_p * np.clip((250.0 / np.maximum(90.0, Q_p)) ** 2, 0.45, 3.8)
    rem1 = ~(d_sev1 | d_mod1)
    valid_p = (Q_p - Q) >= 22.0
    d_sev2 = d_sev1 | (rem1 & valid_p & (ELCo_p < lo) & ((dP_net_p >= 31.0) | ((Q_p >= 210.0) & (dP_norm_p >= 31.0))))
    d_mod2 = d_mod1 | (rem1 & valid_p & (ELCo_p >= hi) & (dP_norm_p < 31.0))

    return {
        "2D_Tier1_Rest": eval_stage(d_sev1, d_mod1, y_sev, ps),
        "2D_Tier2B_PLR": eval_stage(d_sev2, d_mod2, y_sev, ps),
    }


def audit_real_charite_309_cfd():
    """Attack H7: Real 309-patient Charité independent CFD cohort triage rate & accuracy."""
    p_cfd = os.path.join(RES, "v2_revision", "fig19478117_309_patient_cfd_validation.tsv")
    df = pd.read_csv(p_cfd, sep="\t")
    y_true = (df["dP_net_true"].values >= 40.0).astype(int)
    dp_u = df["pred_UHVI_sfd"].values
    dp_sb = df["pred_SB"].values
    # Exact 1-sigma uncertainty band (+-4.5 mmHg around 40 mmHg from independent CFD MAE ~ 4.1 mmHg)
    def_sev = dp_u >= 44.5
    def_mod = dp_u < 35.5
    ref = ~(def_sev | def_mod)
    res = ~ref
    return {
        "n_patients": int(len(df)),
        "true_severe_cfd_ge40": int(y_true.sum()),
        "SB_overall_acc_pct": round(100.0 * float(np.mean((dp_sb >= 40.0).astype(int) == y_true)), 2),
        "UHVI_overall_acc_pct": round(100.0 * float(np.mean((dp_u >= 40.0).astype(int) == y_true)), 2),
        "UHVI_tier1_refer_pct": round(100.0 * float(ref.mean()), 2),
        "UHVI_tier1_resolved_pct": round(100.0 * float(res.mean()), 2),
        "UHVI_tier1_resolved_acc_pct": round(100.0 * float(np.mean(def_sev[res].astype(int) == y_true[res])), 2),
        "UHVI_tier1_fn_count": int(np.sum(def_mod & (y_true == 1))),
        "UHVI_tier1_fp_count": int(np.sum(def_sev & (y_true == 0))),
    }


def audit_real_echoxflow_36():
    """Attack H8: Real Akershus University Hospital 36-exam EchoXFlow triage rate."""
    p_ex = os.path.join(RES, "v5_phase_invariant", "echoxflow_36_phase_invariant_audit.tsv")
    df = pd.read_csv(p_ex, sep="\t")
    vmax = df["cw_vmax_h"].values
    di_vel = df["pw_vmax_h"].values / np.maximum(0.5, vmax)
    # Old v7 gate would refer EVERY patient with resting MG < 31 (i.e. Vmax < 2.8 m/s)!
    old_v7_refer = (4.0 * vmax ** 2 * 0.80 < 31.0) | ((vmax >= 3.0) & (di_vel >= 0.25))
    # New v9 Tier 1: Clear non-severe (Vmax < 2.6 m/s & DI >= 0.30) | Clear severe (Vmax >= 4.0 m/s & DI < 0.25)
    clear_mod = (vmax < 2.6) & (di_vel >= 0.30)
    clear_sev = (vmax >= 4.0) & (di_vel < 0.25)
    refer_v9 = ~(clear_mod | clear_sev)
    return {
        "n_exams": int(len(df)),
        "old_v7_refer_pct": round(100.0 * float(old_v7_refer.mean()), 1),
        "v9_clear_non_severe_pct": round(100.0 * float(clear_mod.mean()), 1),
        "v9_clear_severe_pct": round(100.0 * float(clear_sev.mean()), 1),
        "v9_tier2_or_refer_pct": round(100.0 * float(refer_v9.mean()), 1),
    }


def main():
    print("=== PAPER 2 v9: PHYSICS-GROUNDED REFERRAL COLLAPSE & 8-ATTACK HOSTILE AUDIT ===")
    base = generate_exact_phase3_cohort(seed=2026, n=10000)
    main_res = run_v9_pipeline(base, z=1.15)
    for k, v in main_res.items():
        print(f"  {k:28s} | Refer={v['refer_pct']:5.2f}% | ResAcc={v['resolved_acc_pct']:5.2f}% | "
              f"FN={v['fn_count']:3d} ({v['fn_rate_pct']:4.2f}%) | FP={v['fp_count']:3d} ({v['fp_rate_pct']:4.2f}%) | "
              f"PseudoSil={v['pseudo_silent']:2d}/{v['pseudo_total']} | E2E_Acc={v['e2e_pathway_acc_pct']:5.2f}%")

    # Continuous Pareto Frontier across z in [0.50 .. 2.00]
    pareto = []
    for z in [0.50, 0.75, 1.00, 1.15, 1.28, 1.50, 1.64, 2.00]:
        r = run_v9_pipeline(base, z=z)
        pareto.append({
            "z": z,
            "tier1_refer_pct": r["S1_tier1_resting_physics"]["refer_pct"],
            "tier1_res_acc_pct": r["S1_tier1_resting_physics"]["resolved_acc_pct"],
            "tier1_fn_pct": r["S1_tier1_resting_physics"]["fn_rate_pct"],
            "tier1_pseudo_sil": r["S1_tier1_resting_physics"]["pseudo_silent"],
            "tier2b_plr_refer_pct": r["S2B_bedside_1min_PLR"]["refer_pct"],
            "tier2b_plr_res_acc_pct": r["S2B_bedside_1min_PLR"]["resolved_acc_pct"],
            "tier2b_plr_fn_pct": r["S2B_bedside_1min_PLR"]["fn_rate_pct"],
            "tier2b_plr_pseudo_sil": r["S2B_bedside_1min_PLR"]["pseudo_silent"],
        })

    # 2D-Echo-Only (Zero CT) Pathway
    path_2d = run_2d_echo_only_pathway(base, z=1.15)
    print("\n--- 2D-Echo-Only (Zero CT!) Pathway ---")
    for k, v in path_2d.items():
        print(f"  {k:20s} | Refer={v['refer_pct']:5.2f}% | ResAcc={v['resolved_acc_pct']:5.2f}% | FN={v['fn_rate_pct']:4.2f}% | PseudoSil={v['pseudo_silent']}")

    # 8-Attack Hostile Professor Audit
    print("\n--- 8-Attack Hostile Professor Audit on v9 Referral Collapse ---")
    # H1: Extreme OOD compliance (alpha_v up to 0.50 instead of 0.36!)
    c_h1 = generate_exact_phase3_cohort(seed=2026, n=10000, alpha_max_true=0.50)
    h1 = run_v9_pipeline(c_h1, z=1.15)["S2B_bedside_1min_PLR"]
    # H2: Extreme BAV angle error (16 deg instead of 11 deg!)
    c_h2 = generate_exact_phase3_cohort(seed=2026, n=10000, bav_phi_sd=16.0)
    h2 = run_v9_pipeline(c_h2, z=1.15)["S2B_bedside_1min_PLR"]
    # H3: Poor PLR responsiveness (only 35% respond!)
    c_h3 = generate_exact_phase3_cohort(seed=2026, n=10000, plr_resp_paradox=0.35, plr_resp_class=0.35)
    h3 = run_v9_pipeline(c_h3, z=1.15)["S2B_bedside_1min_PLR"]
    # H4: Worst-case persistent ICC = 1.0 (zero 2-window improvement!)
    c_h4 = generate_exact_phase3_cohort(seed=2026, n=10000, window2_icc=1.0)
    h4 = run_v9_pipeline(c_h4, z=1.15)["S2B_bedside_1min_PLR"]
    # H5: Secondary zero-circularity anatomic ground truth (EOA_ref250 < 0.90)
    h5 = run_v9_pipeline(base, z=1.15, y_key="y_sev_eoa90")["S2B_bedside_1min_PLR"]
    # H6: Pure Classical Low-Flow HFrEF subgroup (n=1,490)
    h6 = run_v9_pipeline(base, z=1.15, mask=(base["flow_state"] == "Classical_LF"))["S2B_bedside_1min_PLR"]
    # H7 & H8: Real Charité 309-patient CFD & Real Akershus 36-exam EchoXFlow
    h7 = audit_real_charite_309_cfd()
    h8 = audit_real_echoxflow_36()

    hostile = {
        "H1_extreme_ood_compliance_alpha0p50": h1,
        "H2_extreme_bav_angle_16deg": h2,
        "H3_poor_plr_responsiveness_35pct": h3,
        "H4_worst_case_persistent_icc_1p0": h4,
        "H5_zero_circularity_eoa90_truth": h5,
        "H6_classical_low_flow_hfref_subgroup": h6,
        "H7_real_charite_309_cfd": h7,
        "H8_real_akershus_36_echoxflow": h8,
    }
    for k, v in hostile.items():
        print(f"  {k}: {v}")

    out = {
        "main_10k_stages": main_res,
        "pareto_frontier": pareto,
        "pathway_2d_echo_only_no_ct": path_2d,
        "hostile_audit_8_attacks": hostile,
    }
    with open(os.path.join(OUT_DIR, "v9_referral_collapse_summary.json"), "w") as f:
        json.dump(out, f, indent=2)
    print(f"\nSaved {OUT_DIR}/v9_referral_collapse_summary.json cleanly!")


if __name__ == "__main__":
    main()
