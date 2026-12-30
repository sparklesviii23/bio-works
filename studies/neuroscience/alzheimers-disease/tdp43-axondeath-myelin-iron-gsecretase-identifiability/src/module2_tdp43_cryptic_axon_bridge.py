"""Module 2 — TDP-43 Cryptic-Splicing and Axonal Transport Hysteresis Bridge (STMN2 / UNC13A).

Links Study 11 H4B (shared proteostasis collapse across TDP-43/tau/alpha-syn) to Study 11 P3
(NMNAT2/SARM1 critical axon length L_crit):
  1. Coupled biophysical ODE + 1D advection-decay axon model:
     - Nuclear TDP-43 fraction n_TDP(t) responds to proteostasis/ATP stress AND cryptic-exon
       feedback (positive hysteresis loop once nuclear TDP-43 crosses threshold).
     - Cooperative Hill cryptic splicing yields full-length STMN2 (microtubule/regeneration
       maintenance) and UNC13A (presynaptic vesicle release), modulated by intronic risk alleles
       (rs12973192, rs12608932; verified GRCh38 inside UNC13A via Ensembl REST).
     - 1D steady-state NMNAT2 advection-decay yields exact critical axon length L_crit(tau, STMN2_FL).
     - Compares H2_0 (tau-only), H2_A (reversible linear co-pathology), and H2_B (bistable cryptic-exon
       hysteresis trap) across a 500-draw +/-35% seeded Monte Carlo uncertainty ensemble, testing
       100% amyloid+tau clearance vs targeted STMN2/splicing restoration.
  2. Real human brain multi-omics audit & rival pan-synaptic loss null:
     - GSE138852 entorhinal neurons: single-cell vs 3-vs-3 donor-pool pseudobulk tests.
     - GSE5281 (36 inferred donors, 161 samples) and GSE48350 (137 inferred donors, 253 samples):
       donor-level aggregated AD vs Control + paired regional gradient (EC/HIP vs VCX in GSE5281).
     - Rival Null R2_pan_synaptic_loss: residualizes STMN2 and UNC13A against pan-synaptic
       SNAP25+SYP+SYT1 score to quantify what 3'-biased arrays CANNOT separate from generic synapse loss.
  3. Exact Phase 3 partial-identification bounds [lower, upper] under unobserved TDP-43/cryptic-exon
     prevalence (35%-55% in late-onset AD), bounding trial slowing with vs without cryptic stratification.
"""

from __future__ import annotations

import json
import math
from typing import Dict, List

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import stats

from src.common import DATA, PALETTE, cohens_d, save_fig, setup_mpl, write_json


def _nmnat2_lcrit_mm(
    tau_load: float,
    stmn2_fl: float,
    v0_mm_d: float = 200.0,
    k_tau_block: float = 0.72,
    k_stmn2_loss: float = 1.35,
    t_half_hr: float = 4.0,
    n_crit_ratio: float = 0.25,
) -> float:
    """Closed-form 1D advection-decay critical axon length where NMNAT2 drops below N_crit."""
    # Microtubule stability factor degrades when full-length STMN2 drops
    v_eff = v0_mm_d * max(0.08, 1.0 - 0.55 * (1.0 - stmn2_fl)) / (1.0 + k_tau_block * tau_load)
    k_deg_d = (math.log(2.0) / (t_half_hr / 24.0)) * (1.0 + k_stmn2_loss * (1.0 - stmn2_fl))
    return float((v_eff / k_deg_d) * math.log(1.0 / n_crit_ratio))


def _hill_cryptic_fraction(n_tdp: float, k_half: float, hill_n: float, snp_mult: float = 1.0) -> float:
    """Fraction of transcripts spliced into cryptic/non-functional isoform."""
    eff_k = min(0.99, k_half * snp_mult)
    x = max(0.0, 1.0 - n_tdp)
    x_thr = max(1e-4, 1.0 - eff_k)
    return float((x ** hill_n) / (x ** hill_n + x_thr ** hill_n))


def _simulate_tdp_trajectory(
    model: str,
    tau_profile: np.ndarray,
    dt_yr: float,
    params: Dict[str, float],
    snp_mult: float = 1.0,
    stmn2_rescue_idx: int | None = None,
) -> Dict[str, np.ndarray]:
    """Euler-stable integration of nuclear TDP-43, STMN2_FL, UNC13A_FL, and L_crit."""
    T = len(tau_profile)
    n_tdp = np.ones(T, dtype=float)
    stmn2_fl = np.ones(T, dtype=float)
    unc13a_fl = np.ones(T, dtype=float)
    l_crit = np.zeros(T, dtype=float)
    rel_cap = np.ones(T, dtype=float)

    rate_loss = params["rate_loss"]
    rate_rec = params["rate_rec"]
    k_half = params["k_half"]
    hill_n = params["hill_n"]
    k_fb = params["k_fb"]
    k_tau_block = params["k_tau_block"]
    k_stmn2_loss = params["k_stmn2_loss"]
    v0 = params["v0_mm_d"]
    t_half_hr = params["t_half_hr"]

    for i in range(T):
        tau = float(tau_profile[i])
        if model == "H2_0_tau_only":
            st = 1.0
            un = 1.0
        elif model == "H2_A_linear_rev":
            # Pure reversible linear co-pathology tied directly to tau/proteostasis stress
            c_st = float(np.clip(0.55 * tau / 1.4, 0.0, 0.90))
            st = 1.0 - c_st
            un = 1.0 - 0.85 * c_st
        else:
            # H2_B: bistable cryptic-exon hysteresis trap
            c_st = _hill_cryptic_fraction(n_tdp[i], k_half, hill_n, snp_mult=1.0)
            c_un = _hill_cryptic_fraction(n_tdp[i], k_half, hill_n, snp_mult=snp_mult)
            st = 1.0 - 0.92 * c_st
            un = 1.0 - 0.88 * c_un
            if stmn2_rescue_idx is not None and i >= stmn2_rescue_idx:
                st = max(st, 0.90)

        stmn2_fl[i] = st
        unc13a_fl[i] = un
        l_crit[i] = _nmnat2_lcrit_mm(tau, st, v0_mm_d=v0, k_tau_block=k_tau_block, k_stmn2_loss=k_stmn2_loss, t_half_hr=t_half_hr)
        rel_cap[i] = un * (0.4 + 0.6 * st)

        if i + 1 < T:
            if model == "H2_B_hysteresis":
                # Loss driven by proteostasis/tau + self-sustaining feedback from cryptic STMN2/UNC13A collapse
                drive = rate_loss * (tau + k_fb * (1.0 - st) * (1.0 - n_tdp[i] + 0.15))
                rec = rate_rec * (1.0 - n_tdp[i]) * (0.25 + 0.75 * st)
                dn = rec - drive * n_tdp[i]
                n_tdp[i + 1] = float(np.clip(n_tdp[i] + dt_yr * dn, 0.05, 1.0))
            else:
                n_tdp[i + 1] = float(np.clip(1.0 - 0.65 * tau / 1.4, 0.05, 1.0))

    return {
        "n_tdp": n_tdp, "stmn2_fl": stmn2_fl, "unc13a_fl": unc13a_fl,
        "l_crit_mm": l_crit, "presyn_release_cap": rel_cap,
    }


def _run_mc_hysteresis_ensemble() -> Dict[str, object]:
    """500-draw +/-35% seeded Monte Carlo comparing pre-clearance, post-clearance, and rescue."""
    rng = np.random.default_rng(20261230)
    dt_yr = 0.05
    t = np.arange(0.0, 12.0 + dt_yr / 2, dt_yr)
    t_clear_idx = int(round(6.0 / dt_yr))

    # Build tau profile: ramps 0 -> 1.35 over years 0..6, then cleared to 0.0 instantaneously at year 6
    tau_clear = np.where(t < 6.0, 1.35 * (t / 6.0), 0.0)
    base = {
        "rate_loss": 0.42,
        "rate_rec": 0.30,
        "k_half": 0.56,
        "hill_n": 4.2,
        "k_fb": 2.35,
        "k_tau_block": 0.72,
        "k_stmn2_loss": 1.35,
        "v0_mm_d": 200.0,
        "t_half_hr": 4.0,
    }

    draws = {k: [] for k in (
        "H2_0_base", "H2_0_yr6", "H2_0_yr12",
        "H2_A_yr6", "H2_A_yr12",
        "H2_B_yr6", "H2_B_yr12", "H2_B_rescue_yr12",
        "H2_B_snp_yr6", "H2_B_snp_yr12",
        "H2_B_unc13a_yr12", "H2_B_snp_unc13a_yr12",
    )}
    n_hysteresis_locked = 0
    for _ in range(500):
        p = {k: float(v * rng.uniform(0.65, 1.35)) for k, v in base.items()}
        r0 = _simulate_tdp_trajectory("H2_0_tau_only", tau_clear, dt_yr, p)
        rA = _simulate_tdp_trajectory("H2_A_linear_rev", tau_clear, dt_yr, p)
        rB = _simulate_tdp_trajectory("H2_B_hysteresis", tau_clear, dt_yr, p, snp_mult=1.0)
        rB_res = _simulate_tdp_trajectory("H2_B_hysteresis", tau_clear, dt_yr, p, snp_mult=1.0, stmn2_rescue_idx=t_clear_idx)
        rB_snp = _simulate_tdp_trajectory("H2_B_hysteresis", tau_clear, dt_yr, p, snp_mult=1.24)

        draws["H2_0_base"].append(r0["l_crit_mm"][0])
        draws["H2_0_yr6"].append(r0["l_crit_mm"][t_clear_idx - 1])
        draws["H2_0_yr12"].append(r0["l_crit_mm"][-1])
        draws["H2_A_yr6"].append(rA["l_crit_mm"][t_clear_idx - 1])
        draws["H2_A_yr12"].append(rA["l_crit_mm"][-1])
        draws["H2_B_yr6"].append(rB["l_crit_mm"][t_clear_idx - 1])
        draws["H2_B_yr12"].append(rB["l_crit_mm"][-1])
        draws["H2_B_rescue_yr12"].append(rB_res["l_crit_mm"][-1])
        draws["H2_B_snp_yr6"].append(rB_snp["l_crit_mm"][t_clear_idx - 1])
        draws["H2_B_snp_yr12"].append(rB_snp["l_crit_mm"][-1])
        draws["H2_B_unc13a_yr12"].append(rB["unc13a_fl"][-1])
        draws["H2_B_snp_unc13a_yr12"].append(rB_snp["unc13a_fl"][-1])
        if rB["l_crit_mm"][-1] < 0.70 * r0["l_crit_mm"][0]:
            n_hysteresis_locked += 1

    def summ(vals: List[float]) -> Dict[str, float]:
        a = np.asarray(vals, dtype=float)
        return {
            "median": float(np.median(a)),
            "p05": float(np.percentile(a, 5.0)),
            "p95": float(np.percentile(a, 95.0)),
        }

    # Representative nominal traces for plotting
    nom_0 = _simulate_tdp_trajectory("H2_0_tau_only", tau_clear, dt_yr, base)
    nom_A = _simulate_tdp_trajectory("H2_A_linear_rev", tau_clear, dt_yr, base)
    nom_B = _simulate_tdp_trajectory("H2_B_hysteresis", tau_clear, dt_yr, base, snp_mult=1.0)
    nom_B_res = _simulate_tdp_trajectory("H2_B_hysteresis", tau_clear, dt_yr, base, snp_mult=1.0, stmn2_rescue_idx=t_clear_idx)

    # Phase diagram: steady-state hysteresis across TDP-43 stress parameter
    tau_sweep = np.linspace(0.0, 1.4, 45)
    ss_fwd, ss_bwd = [], []
    for direction, arr in ((ss_fwd, tau_sweep), (ss_bwd, tau_sweep[::-1])):
        n_cur = 1.0 if direction is ss_fwd else 0.12
        for tv in arr:
            for _ in range(400):
                st = 1.0 - 0.92 * _hill_cryptic_fraction(n_cur, base["k_half"], base["hill_n"])
                drive = base["rate_loss"] * (tv + base["k_fb"] * (1.0 - st) * (1.0 - n_cur + 0.15))
                rec = base["rate_rec"] * (1.0 - n_cur) * (0.25 + 0.75 * st)
                n_cur = float(np.clip(n_cur + 0.05 * (rec - drive * n_cur), 0.05, 1.0))
            direction.append(n_cur)
    ss_bwd = ss_bwd[::-1]

    return {
        "n_draws": 500,
        "jitter_pct": 35,
        "frac_draws_hysteresis_locked_below_70pct": float(n_hysteresis_locked / 500.0),
        "mc_summary_mm": {k: summ(v) for k, v in draws.items()},
        "nominal_curves": {
            "t_yr": t[::4].tolist(),
            "H2_0_lcrit": nom_0["l_crit_mm"][::4].tolist(),
            "H2_A_lcrit": nom_A["l_crit_mm"][::4].tolist(),
            "H2_B_lcrit": nom_B["l_crit_mm"][::4].tolist(),
            "H2_B_rescue_lcrit": nom_B_res["l_crit_mm"][::4].tolist(),
            "H2_B_stmn2_fl": nom_B["stmn2_fl"][::4].tolist(),
        },
        "hysteresis_loop": {
            "tau_stress": tau_sweep.tolist(),
            "nuclear_tdp_forward": ss_fwd,
            "nuclear_tdp_backward": ss_bwd,
        },
    }


def _run_human_omics_and_rival_null() -> Dict[str, object]:
    """Audit GSE138852 neurons + GSE5281/GSE48350 donor-level + pan-synaptic loss rival null."""
    sn = json.loads((DATA / "gse138852_expanded_stats.json").read_text())
    df_sn = pd.read_csv(DATA / "gse138852_expanded_cells.csv.gz")
    bulk = pd.read_csv(DATA / "geo_expanded_bulk_panel.csv")

    # 1. GSE138852 entorhinal neuron nuclei (single-cell + 3-vs-3 pool pseudobulk)
    panel = ["STMN2", "UNC13A", "KALRN", "ELAVL3", "ELAVL4", "NMNAT2", "SARM1", "KIF5A", "KIF5B", "SNAP25", "SYP", "SYT1", "NPTX2", "MAPT"]
    neuron_sn = {}
    for g in panel:
        if g in sn["gene_stats_by_celltype"]["neuron"]:
            neuron_sn[g] = sn["gene_stats_by_celltype"]["neuron"][g]

    # Single-cell rival null: residualize STMN2 & UNC13A against pan-synaptic score in neurons
    neu = df_sn[df_sn["celltype"] == "neuron"].copy()
    syn_cols = [c for c in ("SNAP25", "SYP", "SYT1") if c in neu.columns]
    neu["pan_syn"] = neu[syn_cols].mean(axis=1)
    sn_rival = {}
    for g in ("STMN2", "UNC13A", "NMNAT2"):
        if g not in neu.columns:
            continue
        slope, intercept, r_val, p_val, _ = stats.linregress(neu["pan_syn"], neu[g])
        neu[f"{g}_resid"] = neu[g] - (slope * neu["pan_syn"] + intercept)
        xa = neu[neu["is_ad"] == 1][f"{g}_resid"].to_numpy()
        xc = neu[neu["is_ad"] == 0][f"{g}_resid"].to_numpy()
        _, p_mw_res = stats.mannwhitneyu(xa, xc, alternative="two-sided")
        # 3-vs-3 pool pseudobulk of residual
        pb = neu.groupby(["pool_id", "is_ad"], as_index=False)[f"{g}_resid"].mean()
        ya = pb[pb["is_ad"] == 1][f"{g}_resid"].to_numpy()
        yc = pb[pb["is_ad"] == 0][f"{g}_resid"].to_numpy()
        _, p_pb_res = stats.ttest_ind(ya, yc, equal_var=False)
        sn_rival[g] = {
            "corr_with_pan_syn_r": float(r_val),
            "raw_d_sc": float(neuron_sn[g]["d_singlecell"]),
            "resid_d_sc": cohens_d(xa, xc),
            "resid_p_sc_mw": float(p_mw_res),
            "resid_pb_d": cohens_d(ya, yc),
            "resid_pb_p": float(p_pb_res) if math.isfinite(float(p_pb_res)) else 1.0,
        }

    # 2. Bulk donor-level AD vs Control + Rival pan-synaptic null (GSE5281 & GSE48350)
    bulk_results = {}
    for ds in ("GSE5281", "GSE48350"):
        sub = bulk[bulk["dataset"] == ds].copy()
        syn_b = [c for c in ("SNAP25", "SYP", "SYT1") if c in sub.columns]
        # Aggregate multiple brain regions to ONE mean row per inferred unique donor!
        gcols = [c for c in ("TARDBP", "STMN2", "UNC13A", "HDGFL2", "KALRN", "NMNAT2", "SARM1", "KIF5A", "SNAP25", "SYP", "SYT1", "NPTX2") if c in sub.columns]
        donor_df = sub.groupby(["donor_id", "is_ad"], as_index=False)[gcols].mean()
        donor_df["pan_syn"] = donor_df[syn_b].mean(axis=1)
        g_out = {}
        for g in ("TARDBP", "STMN2", "UNC13A", "HDGFL2", "NMNAT2", "SARM1"):
            if g not in donor_df.columns:
                continue
            xa = donor_df[donor_df["is_ad"] == 1][g].to_numpy()
            xc = donor_df[donor_df["is_ad"] == 0][g].to_numpy()
            _, p_mw = stats.mannwhitneyu(xa, xc, alternative="two-sided")
            # Sample-level comparison (to expose inflation relative to donor-level!)
            sa = sub[sub["is_ad"] == 1][g].to_numpy()
            sc = sub[sub["is_ad"] == 0][g].to_numpy()
            # Rival pan-synaptic residualization at donor level
            sl, ic, rv, _, _ = stats.linregress(donor_df["pan_syn"], donor_df[g])
            resid = donor_df[g] - (sl * donor_df["pan_syn"] + ic)
            ra = resid[donor_df["is_ad"] == 1].to_numpy()
            rc = resid[donor_df["is_ad"] == 0].to_numpy()
            _, p_res = stats.mannwhitneyu(ra, rc, alternative="two-sided")
            g_out[g] = {
                "sample_d": cohens_d(sa, sc),
                "donor_d": cohens_d(xa, xc),
                "donor_p_mw": float(p_mw),
                "corr_with_pan_syn_r": float(rv),
                "donor_resid_d": cohens_d(ra, rc),
                "donor_resid_p_mw": float(p_res),
            }
        bulk_results[ds] = {
            "n_samples": int(len(sub)),
            "n_unique_donors": int(len(donor_df)),
            "n_ad_donors": int((donor_df["is_ad"] == 1).sum()),
            "n_ctrl_donors": int((donor_df["is_ad"] == 0).sum()),
            "genes": g_out,
        }

    # 3. GSE5281 region gradient (vulnerable EC/HIP vs spared primary visual cortex VCX) in AD donors
    g5 = bulk[(bulk["dataset"] == "GSE5281") & (bulk["is_ad"] == 1)].copy()
    ec_hip = g5[g5["region"].isin(["EC", "HIP"])]
    vcx = g5[g5["region"] == "VCX"]
    reg_grad = {}
    for g in ("STMN2", "UNC13A", "NMNAT2", "TARDBP", "SARM1"):
        if g in g5.columns:
            _, p_rg = stats.mannwhitneyu(ec_hip[g].dropna(), vcx[g].dropna(), alternative="two-sided")
            reg_grad[g] = {
                "ec_hip_mean": float(ec_hip[g].mean()),
                "vcx_mean": float(vcx[g].mean()),
                "d_ec_hip_vs_vcx": cohens_d(ec_hip[g].to_numpy(), vcx[g].to_numpy()),
                "p_mw": float(p_rg),
            }

    return {
        "gse138852_neuron_stats": neuron_sn,
        "gse138852_neuron_pan_syn_rival_null": sn_rival,
        "bulk_donor_level_and_rival_null": bulk_results,
        "gse5281_ad_ec_hip_vs_vcx": reg_grad,
    }


def _phase3_partial_id_bounds() -> Dict[str, object]:
    """Partial-identification bounds for anti-amyloid slowing under unobserved cryptic TDP-43."""
    # Unstratified observed CLARITY AD 18-month slowing = 27.1%
    obs_slowing = 0.271
    # Published autopsy late-AD TDP-43/LATE prevalence band: 35% to 55%
    rows = []
    for prev in (0.35, 0.45, 0.55):
        # Assume cryptic-exon-positive stratum attains slowed fraction s_pos in [0.0, 0.15]
        # Solving obs = prev * s_pos + (1 - prev) * s_neg => s_neg = (obs - prev * s_pos) / (1 - prev)
        s_neg_low = (obs_slowing - prev * 0.15) / (1.0 - prev)
        s_neg_high = (obs_slowing - prev * 0.00) / (1.0 - prev)
        rows.append({
            "tdp43_prevalence": float(prev),
            "assumed_s_pos_range": [0.0, 0.15],
            "s_neg_lower": float(s_neg_low),
            "s_neg_upper": float(s_neg_high),
            "midpoint_gain_pp": float(100.0 * (0.5 * (s_neg_low + s_neg_high) - obs_slowing)),
        })
    return {
        "clarity_unstratified_slowing": obs_slowing,
        "bounds_by_prevalence": rows,
        "note": "Exact algebraic partial-identification bounds; requires live CSF cryptic-neoepitope (HDGFL2/UNC13A) assay to verify stratum rates.",
    }


def _plot(mc: Dict[str, object], omics: Dict[str, object], pid: Dict[str, object]) -> None:
    setup_mpl()
    fig, axes = plt.subplots(2, 2, figsize=(10.2, 7.6))

    # Panel A: L_crit trajectory before & after 100% tau clearance at year 6
    ax = axes[0, 0]
    nc = mc["nominal_curves"]
    t = np.array(nc["t_yr"])
    ax.plot(t, nc["H2_0_lcrit"], color=PALETTE["muted"], lw=1.8, ls="--", label="H2_0: Tau-only")
    ax.plot(t, nc["H2_A_lcrit"], color=PALETTE["amber"], lw=1.8, label="H2_A: Linear reversible")
    ax.plot(t, nc["H2_B_lcrit"], color=PALETTE["crimson"], lw=2.2, label="H2_B: Cryptic-exon trap")
    ax.plot(t, nc["H2_B_rescue_lcrit"], color=PALETTE["teal"], lw=2.0, ls="-.", label="H2_B + STMN2 rescue")
    ax.axvline(6.0, color=PALETTE["slate"], ls=":", lw=1.1)
    ax.text(6.15, max(nc["H2_0_lcrit"]) * 0.92, "100% τ\nclearance", fontsize=7.1, color=PALETTE["slate"])
    ax.set_xlabel("Time (years)")
    ax.set_ylabel("NMNAT2 critical axon length L_crit (mm)")
    ax.set_title("A. Post-Clearance Axon Hysteresis (Nominal Trace)")
    ax.legend(fontsize=7.2, loc="lower left")

    # Panel B: 500-draw MC Hysteresis Loop & Yr-12 Intervals
    ax = axes[0, 1]
    hl = mc["hysteresis_loop"]
    ax.plot(hl["tau_stress"], hl["nuclear_tdp_forward"], color=PALETTE["teal"], lw=2.1, label="Forward (rising stress)")
    ax.plot(hl["tau_stress"], hl["nuclear_tdp_backward"], color=PALETTE["crimson"], lw=2.1, ls="--", label="Backward (stress removed)")
    ax.fill_between(hl["tau_stress"], hl["nuclear_tdp_backward"], hl["nuclear_tdp_forward"], color=PALETTE["crimson"], alpha=0.10, label="Hysteresis bistability")
    ax.set_xlabel("Proteostasis / tau stress driver (a.u.)")
    ax.set_ylabel("Steady-state nuclear TDP-43 fraction")
    ax.set_ylim(0.0, 1.08)
    ax.set_title(f"B. Bistable Loop ({100*mc['frac_draws_hysteresis_locked_below_70pct']:.0f}% MC draws locked yr 12)")
    ax.legend(fontsize=6.8, loc="upper right")

    # Panel C: Real Human Data — Raw vs Pan-Synaptic-Residualized Effect Size (d)
    ax = axes[1, 0]
    genes_p = ["STMN2", "UNC13A", "NMNAT2"]
    x = np.arange(len(genes_p))
    w = 0.20
    sn_r = omics["gse138852_neuron_pan_syn_rival_null"]
    g5_r = omics["bulk_donor_level_and_rival_null"]["GSE5281"]["genes"]
    g4_r = omics["bulk_donor_level_and_rival_null"]["GSE48350"]["genes"]
    ax.bar(x - 1.5 * w, [sn_r[g]["raw_d_sc"] for g in genes_p], w, color=PALETTE["navy"], label="GSE138852 raw (SC)")
    ax.bar(x - 0.5 * w, [sn_r[g]["resid_d_sc"] for g in genes_p], w, color=PALETTE["sky"], label="GSE138852 resid.")
    ax.bar(x + 0.5 * w, [g5_r[g]["donor_resid_d"] for g in genes_p], w, color=PALETTE["amber"], label="GSE5281 donor resid.")
    ax.bar(x + 1.5 * w, [g4_r[g]["donor_resid_d"] for g in genes_p], w, color=PALETTE["teal"], label="GSE48350 donor resid.")
    ax.axhline(0.0, color=PALETTE["slate"], lw=0.8)
    ax.set_xticks(x)
    ax.set_xticklabels(genes_p)
    ax.set_ylabel("Cohen's d (AD vs Control)")
    ax.set_title("C. Human Transcripts vs Pan-Synaptic Rival Null")
    ax.legend(fontsize=6.9, loc="lower left", ncol=2)

    # Panel D: Phase 3 Partial-Identification Bounds Under Unobserved TDP-43
    ax = axes[1, 1]
    rows = pid["bounds_by_prevalence"]
    xp = np.arange(len(rows))
    lo = [100.0 * r["s_neg_lower"] for r in rows]
    hi = [100.0 * r["s_neg_upper"] for r in rows]
    for i in range(len(rows)):
        ax.plot([i, i], [lo[i], hi[i]], color=PALETTE["indigo"], lw=7.0, solid_capstyle="butt", alpha=0.75)
        ax.text(i, hi[i] + 1.8, f"{lo[i]:.1f}–{hi[i]:.1f}%", ha="center", va="bottom", fontsize=7.6, color=PALETTE["navy"])
    ax.axhline(27.1, color=PALETTE["crimson"], ls="--", lw=1.3, label="Unstratified CLARITY AD (27.1%)")
    ax.set_xticks(xp)
    ax.set_xticklabels([f"{int(100*r['tdp43_prevalence'])}% TDP-43+" for r in rows])
    ax.set_ylim(20, 72)
    ax.set_ylabel("Bounded 18-mo slowing in cryptic-negative (%)")
    ax.set_title("D. Phase 3 Stratification Partial-ID Bounds")
    ax.legend(fontsize=7.3, loc="upper left")

    fig.suptitle(
        "Module 2: TDP-43 Cryptic-Splicing (STMN2/UNC13A) & Axonal Transport Hysteresis Bridge",
        fontsize=10.8, fontweight="bold", y=1.01,
    )
    fig.tight_layout()
    save_fig(fig, "M2_tdp43_cryptic_axon_bridge")


def run() -> Dict[str, object]:
    mc = _run_mc_hysteresis_ensemble()
    omics = _run_human_omics_and_rival_null()
    pid = _phase3_partial_id_bounds()
    payload = {
        "module": "M2_tdp43_cryptic_axon_bridge",
        "epistemic_tags": {
            "hysteresis_mc_ensemble": "EXPLORATORY SIMULATION",
            "gse_donor_and_singlecell_audits": "OBSERVED DATA",
            "phase3_partial_id_bounds": "CONDITIONAL MATH",
        },
        "mc_hysteresis": mc,
        "human_omics_and_rival_null": omics,
        "phase3_partial_id_bounds": pid,
    }
    write_json("module2_tdp43_cryptic_axon_bridge.json", payload)
    _plot(mc, omics, pid)
    ms = mc["mc_summary_mm"]
    print(
        f"  [M2] Yr-12 post-clearance L_crit (mm): H2_0={ms['H2_0_yr12']['median']:.1f}, "
        f"H2_B={ms['H2_B_yr12']['median']:.1f} [{ms['H2_B_yr12']['p05']:.1f},{ms['H2_B_yr12']['p95']:.1f}], "
        f"H2_B+STMN2_rescue={ms['H2_B_rescue_yr12']['median']:.1f} | "
        f"Locked={100*mc['frac_draws_hysteresis_locked_below_70pct']:.1f}%"
    )
    return payload


if __name__ == "__main__":
    run()
