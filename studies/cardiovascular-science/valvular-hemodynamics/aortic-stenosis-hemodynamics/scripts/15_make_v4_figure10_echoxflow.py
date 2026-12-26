#!/usr/bin/env python3
"""
Generate DeepMind-styled Light & Dark Figure 10:
Real Clinical Ultrasound Machine Pixel Validation (Akershus University Hospital
EchoXFlow, 209 Exhaustive Exams, 311 Cardiologist Traces, 1,905 Real Heartbeats).
"""

import os
import json
import numpy as np
import pandas as pd
import hdf5plugin  # noqa: F401
import h5py
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from scipy.ndimage import gaussian_filter, median_filter, label
from scipy.signal import savgol_filter

ROOT = "/Users/vii/Documents/papers/project 1/aortic-stenosis-hemodynamics"
REPO = "/Users/vii/Projects/bio/bio-works/studies/cardiovascular-science/valvular-hemodynamics/aortic-stenosis-hemodynamics"
H5_DIR = os.path.join(ROOT, "data", "echoxflow", "cohort_h5")
RES_DIR = os.path.join(ROOT, "results", "real_echo_echoxflow")


def decode_str(val):
    if isinstance(val, bytes):
        return val.decode("utf-8", errors="replace")
    if isinstance(val, np.ndarray) and val.ndim == 0:
        return decode_str(val.item())
    return str(val)


def get_true_v_axis(V, nyq, sbf):
    return 2.0 * nyq * (sbf - (np.arange(V) + 0.5) / V)


def trace_connected_envelope(img, t_ax, v_ax, t_start, t_end, sign=-1, mode="cw", alpha=0.179):
    mask_t = (t_ax >= t_start) & (t_ax <= t_end)
    sub_t = t_ax[mask_t]
    sub_img = img[mask_t, :].astype(np.float64)
    nT = len(sub_t)
    clutter = 0.12 if mode == "pw" else 0.22
    idx_valid = np.where(v_ax < -clutter)[0] if sign < 0 else np.where(v_ax > clutter)[0]
    order = np.argsort(-v_ax[idx_valid]) if sign < 0 else np.argsort(v_ax[idx_valid])
    idx_ord = idx_valid[order]
    v_ord = np.abs(v_ax[idx_ord])
    sm = gaussian_filter(median_filter(sub_img[:, idx_ord], size=(3, 3)), sigma=(2.2, 1.2))
    dark = sm[sm <= np.percentile(sm, 40)]
    bg_med = float(np.median(dark))
    bg_std = max(float(np.median(np.abs(dark - bg_med)) * 1.4826), 2.5)
    p96 = float(np.percentile(sm[int(0.2 * nT):int(0.8 * nT), :], 96))
    k_cfar = 3.2 if mode == "pw" else 2.8
    thr = max(bg_med + k_cfar * bg_std, bg_med + alpha * max(p96 - bg_med, 12.0))
    bw = sm >= thr
    lbl, ncomp = label(bw)
    if ncomp > 0:
        best_c, best_score = 0, -1.0
        for c in range(1, ncomp + 1):
            pts = np.argwhere(lbl == c)
            if int(pts[:, 1].min()) < max(6, int(0.20 * len(v_ord))) and int(pts[:, 0].max() - pts[:, 0].min()) > 0.22 * nT:
                if len(pts) > best_score:
                    best_score, best_c = len(pts), c
        if best_c > 0:
            bw = (lbl == best_c)
    env = np.zeros(nT)
    for i in range(nT):
        trues = np.where(bw[i, :])[0]
        if len(trues) > 0:
            env[i] = v_ord[trues[-1]]
    nz = np.where(env > 0)[0]
    if len(nz) >= 6:
        env_i = np.interp(np.arange(nT), nz, env[nz])
        env_i[:nz[0]] = 0.0
        env_i[nz[-1] + 1:] = 0.0
        env = median_filter(env_i, size=7)
        win = min(15, nT if nT % 2 == 1 else nT - 1)
        if win >= 5:
            env = np.maximum(0.0, savgol_filter(env, win, 2))
    return sub_t, env * (sign)


def load_real_discordant_cw():
    """Load real discordant LG-AS exam_318aed29ac1eea01 CW spectrogram + manual & auto traces."""
    cdf = pd.read_csv(os.path.join(RES_DIR, "echoxflow_paired_aortic_cohort.tsv"), sep="\t")
    r = cdf[cdf["exam_id"] == "exam_318aed29ac1eea01"].iloc[0]
    fp = os.path.join(H5_DIR, r.exam_id, f"{r.cw_recording_id}.hdf5")
    with h5py.File(fp, "r") as f:
        img = f["metadata/continuous_wave_doppler/samples"][()]
        fs = float(f["metadata/continuous_wave_doppler/sampling_frequency"][()])
        t0 = float(f["metadata/continuous_wave_doppler/start_time_offset"][()])
        nyq = float(f["custom/continuous_wave_doppler/nyquist_mps"][()])
        bf = float(f["custom/continuous_wave_doppler/baseline_frac"][()])
        sbf = float(f["custom/continuous_wave_doppler/spectral_row_baseline_frac"][()])
        qrs = f["custom/qrs_trigger_times"][()].astype(float)
        T, V = img.shape
        t_ax = t0 + np.arange(T) / fs
        v_ax = get_true_v_axis(V, nyq, sbf)
        v_shift = 2.0 * nyq * (sbf - bf)
        best = None
        for k in f["custom/spectral_annotations"]:
            g = f[f"custom/spectral_annotations/{k}"]
            lbl = decode_str(g["label"][()])
            pts = g["points"][()].astype(float)
            if "AV" in lbl and len(pts) >= 15:
                o = np.argsort(pts[:, 0])
                tp, vp = pts[o, 0], pts[o, 1]
                ev = 0.5 * (vp[0] + vp[-1])
                if abs(v_shift) > 0.15 and abs(ev + v_shift) < 0.30 and abs(ev + v_shift) < abs(ev):
                    vp = vp + v_shift
                if best is None or np.max(np.abs(vp)) > np.max(np.abs(best[1])):
                    best = (tp, vp)
        tp, vp = best
        ta, va = trace_connected_envelope(img, t_ax, v_ax, tp[0], tp[-1], sign=-1, mode="cw", alpha=0.179)
        return img, t_ax, v_ax, qrs, tp, vp, ta, va


def make_figure(theme="light"):
    with open(os.path.join(RES_DIR, "echoxflow_real_pixel_validation_summary.json")) as f:
        summ = json.load(f)
    cw_oof = pd.read_csv(os.path.join(RES_DIR, "oof_pixel_tracing_cw.tsv"), sep="\t")
    pw_oof = pd.read_csv(os.path.join(RES_DIR, "oof_pixel_tracing_pw.tsv"), sep="\t")
    paired = pd.read_csv(os.path.join(RES_DIR, "real_paired_uhvi_and_symiboci.tsv"), sep="\t")
    img, t_ax, v_ax, qrs, tp, vp, ta, va = load_real_discordant_cw()

    if theme == "dark":
        bg = "#0d1117"
        panel_bg = "#161b22"
        fg = "#e6edf3"
        muted = "#8b949e"
        grid = "#30363d"
        c_teal = "#2dd4bf"
        c_blue = "#58a6ff"
        c_orange = "#f0883e"
        c_red = "#f85149"
        c_purple = "#bc8cff"
    else:
        bg = "#ffffff"
        panel_bg = "#f8fafc"
        fg = "#0f172a"
        muted = "#475569"
        grid = "#e2e8f0"
        c_teal = "#0d9488"
        c_blue = "#1d4ed8"
        c_orange = "#d97706"
        c_red = "#dc2626"
        c_purple = "#7c3aed"

    plt.rcParams.update({
        "font.family": "DejaVu Sans",
        "axes.edgecolor": grid,
        "axes.linewidth": 0.9,
        "xtick.color": muted,
        "ytick.color": muted,
        "text.color": fg,
    })

    fig, axes = plt.subplots(2, 2, figsize=(13.6, 9.2), dpi=220, facecolor=bg)
    fig.suptitle(
        "Figure 10. Real Clinical Ultrasound Machine Pixel Validation (EchoXFlow: 209 Exams, 311 Traces, 1,905 Beats)",
        fontsize=12.6, fontweight="bold", color=fg, y=0.975,
    )

    # ---------------- Panel A: Actual Real Discordant AS CW Spectrogram ----------------
    ax = axes[0, 0]
    ax.set_facecolor("#090c10")
    # Crop vertically to [0.5, -4.5] m/s for crisp view of real jet & wall filter
    vm = (v_ax <= 0.6) & (v_ax >= -4.4)
    sub_v = v_ax[vm]
    sub_img = img[:, vm]
    ax.imshow(
        sub_img.T, aspect="auto", origin="upper", cmap="gray",
        extent=[t_ax[0], t_ax[-1], sub_v[-1], sub_v[0]], vmin=0, vmax=210,
    )
    ax.axhline(0.0, color="#38bdf8", lw=0.8, ls="--", alpha=0.65)
    for q in qrs:
        ax.axvline(q, color="#fb7185", lw=0.9, ls=":", alpha=0.8)
    ax.plot(tp, vp, color="#22c55e", lw=2.2, label="Cardiologist Manual (3.27 m/s, AVA 0.82 cm²)")
    ax.plot(ta, va, color="#38bdf8", lw=2.0, ls="--", label="Raw-Pixel Auto Tracer (3.49 m/s, UHVI 20.2 mmHg)")
    ax.set_title("A. Real Hospital Discordant LG-AS CW Pixels (exam_318a)", fontsize=10.5, fontweight="bold", color=fg, pad=8)
    ax.set_xlabel("Scanner Time Relative to Frame 0 (s)", fontsize=9.2, color=fg)
    ax.set_ylabel("True Velocity Relative to Wall Filter (m/s)", fontsize=9.2, color=fg)
    ax.set_xlim(t_ax[0], t_ax[-1])
    ax.set_ylim(-4.35, 0.55)
    leg = ax.legend(loc="lower left", fontsize=7.8, frameon=True, facecolor="#0d1117", edgecolor="#30363d", labelcolor="#e6edf3")

    # ---------------- Panel B: 5-Fold OOF Raw-Pixel vs 311 Cardiologist Traces + UHVI ----------------
    ax = axes[0, 1]
    ax.set_facecolor(panel_bg)
    ax.grid(True, color=grid, lw=0.6, ls="--", alpha=0.7)
    ax.scatter(cw_oof["vti_human"], cw_oof["vti_auto"], s=28, alpha=0.78, color=c_teal, edgecolors="none",
               label=f"CW AV VTI (n=140, r={summ['attack18_oof_pixel_tracing_vs_cardiologist']['cw']['vti_pearson_r']:.3f}, med err 5.1%)")
    ax.scatter(pw_oof["vti_human"], pw_oof["vti_auto"], s=24, alpha=0.70, color=c_blue, marker="^", edgecolors="none",
               label=f"PW LVOT VTI (n=171, r={summ['attack18_oof_pixel_tracing_vs_cardiologist']['pw']['vti_pearson_r']:.3f}, med err 8.7%)")
    lim_v = max(cw_oof["vti_human"].max(), cw_oof["vti_auto"].max()) * 1.05
    ax.plot([0, lim_v], [0, lim_v], color=fg, lw=1.1, ls="--", alpha=0.7, label="Identity (y = x)")
    ax.set_title("B. 5-Fold Patient-Disjoint OOF Pixel Tracer vs. 311 Manual Traces", fontsize=10.5, fontweight="bold", color=fg, pad=8)
    ax.set_xlabel("Cardiologist Manual Trace VTI (cm)", fontsize=9.2, color=fg)
    ax.set_ylabel("Automated Raw-Pixel Edge-Tracer VTI (cm)", fontsize=9.2, color=fg)
    ax.set_xlim(0, lim_v)
    ax.set_ylim(0, lim_v)
    ax.legend(loc="upper left", fontsize=7.9, frameon=True, facecolor=bg, edgecolor=grid)
    # Inset annotation box with real paired UHVI agreement
    u = summ["attack21a_real_patient_uhvi_pixel_agreement"]
    box_txt = (
        f"Paired Real Hospital UHVI (N={u['n_paired_patients']}):\n"
        f"• UHVI Net MG: MAE {u['mg_uhvi_mae_mmhg']:.2f} mmHg (med {u['mg_uhvi_med_ae_mmhg']:.2f}), r={u['mg_uhvi_pearson_r']:.3f}\n"
        f"• DI: MAE {u['di_mae']:.3f}, r={u['di_pearson_r']:.3f}  |  WSS: MAE {u['uhvi_wss_mae_Pa']:.2f} Pa"
    )
    ax.text(0.97, 0.05, box_txt, transform=ax.transAxes, ha="right", va="bottom", fontsize=7.6,
            color=fg, bbox=dict(boxstyle="round,pad=0.4", facecolor=bg, edgecolor=c_teal, alpha=0.92))

    # ---------------- Panel C: Hostile Audit #20 — Peak-Timing Confounder on Routine Scans ----------------
    ax = axes[1, 0]
    ax.set_facecolor(panel_bg)
    ax.grid(True, color=grid, lw=0.6, ls="--", alpha=0.7)
    is_as = paired["cw_vmax_h"] >= 2.5
    ax.scatter(paired.loc[~is_as, "atet_diff_cw_minus_pw"], paired.loc[~is_as, "sym_tau_h"],
               s=46, alpha=0.82, color=c_blue, label=f"Normal / Mild (n={(~is_as).sum()})")
    ax.scatter(paired.loc[is_as, "atet_diff_cw_minus_pw"], paired.loc[is_as, "sym_tau_h"],
               s=62, alpha=0.92, color=c_red, marker="D", label=f"Stenotic AS ≥2.5 m/s (n={is_as.sum()})")
    # Fit trendline
    x_c = paired["atet_diff_cw_minus_pw"].values
    y_c = paired["sym_tau_h"].values
    m_fit, b_fit = np.polyfit(x_c, y_c, 1)
    xs = np.linspace(x_c.min() - 0.02, x_c.max() + 0.02, 50)
    ax.plot(xs, m_fit * xs + b_fit, color=c_orange, lw=1.8, ls="--",
            label="Confounder Trend (ρ = −0.549, p = 0.00053)")
    ax.axhline(0, color=muted, lw=0.8, ls=":")
    ax.axvline(0, color=muted, lw=0.8, ls=":")
    ax.set_title("C. Hostile Audit #20: Non-Simultaneous Phase Confounder (N=36)", fontsize=10.5, fontweight="bold", color=fg, pad=8)
    ax.set_xlabel("PW-vs-CW Peak-Timing Mismatch Δ(AT/ET = CW − PW)", fontsize=9.2, color=fg)
    ax.set_ylabel("Observed Routine Non-Simultaneous Sym-IB-OCI (%)", fontsize=9.2, color=fg)
    ax.set_ylim(-21, 38)
    ax.legend(loc="upper right", fontsize=7.8, frameon=True, facecolor=bg, edgecolor=grid)
    ax.text(0.97, 0.04,
            "Honest Real-Scanner Catch (Attack #20):\nNon-simultaneous ET mismatch (med 65.5 ms) & Δ(AT/ET)\nconfound single-beat routine Sym-IB-OCI (p=0.56 peak-aligned)",
            transform=ax.transAxes, ha="right", va="bottom", fontsize=7.4, color=fg,
            bbox=dict(boxstyle="round,pad=0.38", facecolor=bg, edgecolor=c_red, alpha=0.92))

    # ---------------- Panel D: Attack #21B — Real EchoXFlow Speckle Residual Bootstrap ----------------
    ax = axes[1, 1]
    ax.set_facecolor(panel_bg)
    ax.grid(True, axis="y", color=grid, lw=0.6, ls="--", alpha=0.7)
    hb = summ["attack21b_real_pixel_residual_fsi_symiboci_bootstrap"]
    labels = [
        "Routine 1-Beat\nR-Wave\n[UNSAFE]",
        "Routine 1-Beat\nτ-Aligned\n[MARGINAL]",
        "EchoXFlow 3-Beat\nFree-Breathing\nτ-Aligned",
        "Proposed 5-Beat\nBreath-Hold\nτ-Aligned",
        "Simultaneous\n5-Beat Dual-Gate\n(Optimal)",
    ]
    keys = [
        "Routine_1Beat_Rwave_RealPixels",
        "Routine_1Beat_TauAligned_RealPixels",
        "EchoXFlow_3Beat_FreeBreathing_TauAligned",
        "Proposed_5Beat_BreathHold_TauAligned",
        "Simultaneous_5Beat_DualGate_RealPixels",
    ]
    vals = [hb[k]["auroc"] for k in keys]
    sds = [hb[k]["rigid_sd_pct"] for k in keys]
    colors = [c_red, c_orange, c_purple, c_blue, c_teal]
    bars = ax.bar(range(len(labels)), vals, color=colors, width=0.58, edgecolor="none", alpha=0.92)
    for bar, v, sd in zip(bars, vals, sds):
        ax.text(bar.get_x() + bar.get_width() / 2, v + 0.008, f"{v:.3f}\n(SD {sd:.1f}%)",
                ha="center", va="bottom", fontsize=8.0, fontweight="bold", color=fg)
    ax.axhline(0.95, color=c_teal, lw=1.0, ls=":", alpha=0.8, label="Clinical Target (0.95)")
    ax.set_xticks(range(len(labels)))
    ax.set_xticklabels(labels, fontsize=7.8, color=fg)
    ax.set_ylim(0.74, 1.055)
    ax.set_ylabel("FSI Rigid vs. Flexible LF-LG AUROC (Real Pixels)", fontsize=9.2, color=fg)
    ax.set_title("D. Attack #21B: Real EchoXFlow Speckle Residual Bootstrap (311 Curves)", fontsize=10.5, fontweight="bold", color=fg, pad=8)
    ax.legend(loc="lower right", fontsize=8.0, frameon=True, facecolor=bg, edgecolor=grid)

    plt.tight_layout(rect=[0, 0, 1, 0.945])
    for base in [ROOT, REPO]:
        out_dir = os.path.join(base, "figures", theme)
        os.makedirs(out_dir, exist_ok=True)
        out_fp = os.path.join(out_dir, "Fig10_v4_echoxflow_real_ultrasound_validation.png")
        fig.savefig(out_fp, dpi=220, facecolor=bg)
        print("Saved:", out_fp)
    plt.close(fig)


if __name__ == "__main__":
    make_figure("light")
    make_figure("dark")
