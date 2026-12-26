#!/usr/bin/env python3
"""
Paper 3 (HFpEF Diastolic Filling-Pressure Physics) — Script 01:
1. Extracts structured invasive right-heart catheterization vs. simultaneous echo
   benchmarks from four landmark open-access Mayo Clinic / Sharifov meta-analysis
   Europe PMC full-text XMLs (PMC4859370, PMC5330848, PMC5501170, PMC7455760).
2. Harvests real clinical multi-modality diastolic echocardiography exams from
   Akershus University Hospital EchoXFlow (zeahub/echoxflow, CC-BY-NC-SA 4.0):
   paired Mitral PW (E, A, DT), Septal & Lateral Spectral Tissue Doppler (e', s'),
   and CW Tricuspid Regurgitation (TR Vmax), using exact wall-filter calibrated
   velocity axes (`spectral_row_baseline_frac`) and co-registered 600 Hz ECG QRS.
"""

import os
import re
import json
import glob
import urllib.request
import xml.etree.ElementTree as ET
from concurrent.futures import ThreadPoolExecutor, as_completed
import numpy as np
import pandas as pd
import hdf5plugin  # noqa: F401
import h5py

ROOT = "/Users/vii/Documents/papers/project 1/hfpef-diastolic-filling-physics"
LIT_DIR = os.path.join(ROOT, "data", "literature")
H5_CACHE = os.path.join(ROOT, "data", "echoxflow_diastolic_h5")
P2_ECHO_DIR = "/Users/vii/Documents/papers/project 1/aortic-stenosis-hemodynamics/data/echoxflow"
OUT_DIR = os.path.join(ROOT, "results")
os.makedirs(H5_CACHE, exist_ok=True)
os.makedirs(OUT_DIR, exist_ok=True)

HF_BASE = "https://huggingface.co/datasets/zeahub/echoxflow/resolve/main/"


def parse_xml_tables():
    """Dump all tables from the 4 landmark open-access HFpEF XMLs to JSON + summary."""
    parsed = {}
    for pmc in ["PMC4859370", "PMC5330848", "PMC5501170", "PMC7455760"]:
        fp = os.path.join(LIT_DIR, f"{pmc}.xml")
        if not os.path.exists(fp):
            continue
        root = ET.fromstring(open(fp, encoding="utf-8").read())
        title = "".join(root.find(".//article-title").itertext()).strip().replace("\n", " ")
        tables = []
        for tw in root.findall(".//table-wrap"):
            lbl = "".join(tw.find("label").itertext()).strip() if tw.find("label") is not None else ""
            cap = "".join(tw.find("caption").itertext()).strip().replace("\n", " ") if tw.find("caption") is not None else ""
            rows = []
            for tr in tw.findall(".//tr"):
                cells = [re.sub(r"\s+", " ", "".join(c.itertext()).strip()) for c in tr.findall("./*")]
                if any(cells):
                    rows.append(cells)
            tables.append({"label": lbl, "caption": cap, "rows": rows})
        parsed[pmc] = {"title": title, "tables": tables}
    out_fp = os.path.join(OUT_DIR, "invasive_hfpef_literature_tables.json")
    with open(out_fp, "w", encoding="utf-8") as f:
        json.dump(parsed, f, indent=2)
    return parsed


def decode_str(val):
    if isinstance(val, bytes):
        return val.decode("utf-8", errors="replace")
    if isinstance(val, np.ndarray) and val.ndim == 0:
        return decode_str(val.item())
    return str(val)


def download_h5(file_path):
    import subprocess
    rel = file_path.replace("/", "__")
    local = os.path.join(H5_CACHE, rel)
    if os.path.exists(local) and os.path.getsize(local) > 2000:
        return local, True
    bn = os.path.basename(file_path)
    p2_hits = glob.glob(os.path.join(P2_ECHO_DIR, "cohort_h5", "*", bn))
    if p2_hits and os.path.getsize(p2_hits[0]) > 2000:
        return p2_hits[0], True
    try:
        tmp = local + ".part"
        r = subprocess.run(
            ["curl", "-sSL", "--max-time", "18", "-o", tmp, HF_BASE + file_path],
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        )
        if r.returncode == 0 and os.path.exists(tmp) and os.path.getsize(tmp) > 2000:
            os.replace(tmp, local)
            return local, True
        if os.path.exists(tmp):
            os.remove(tmp)
        return local, False
    except Exception:
        return local, False


def extract_spectral_diastolic(fp, mode="pulsed_wave_doppler", is_tdi=False):
    """
    Extract both cardiologist manual annotations AND calibrated native-pixel
    multi-beat envelope metrics from an EchoXFlow spectral Doppler HDF5.
    """
    res = {
        "file": os.path.basename(fp),
        "mode": mode,
        "is_tdi": is_tdi,
        "annotations": [],
        "pixel_beats": [],
    }
    try:
        with h5py.File(fp, "r") as f:
            if f"metadata/{mode}/samples" not in f:
                return None
            img = f[f"metadata/{mode}/samples"][()].astype(np.float32)
            T, V = img.shape
            if f"metadata/{mode}/timestamps" in f:
                t_axis = f[f"metadata/{mode}/timestamps"][()].astype(np.float64)
                t0 = float(t_axis[0])
                fs = float(1.0 / max(np.median(np.diff(t_axis)), 1e-6)) if len(t_axis) >= 2 else 500.0
            else:
                fs = float(f[f"metadata/{mode}/sampling_frequency"][()])
                t0 = float(f[f"metadata/{mode}/start_time_offset"][()]) if f"metadata/{mode}/start_time_offset" in f else 0.0
                t_axis = t0 + np.arange(T, dtype=np.float64) / fs
            nyq = float(f[f"custom/{mode}/nyquist_mps"][()])
            bf = float(f[f"custom/{mode}/baseline_frac"][()])
            sbf = float(f[f"custom/{mode}/spectral_row_baseline_frac"][()])
            hr = float(f["custom/heart_rate_bpm"][()]) if "custom/heart_rate_bpm" in f else np.nan
            qrs = f["custom/qrs_trigger_times"][()].astype(float) if "custom/qrs_trigger_times" in f else np.array([])
            v_shift_sbf = 2.0 * nyq * (sbf - bf)

            res.update({
                "T": int(T),
                "V": int(V),
                "fs_hz": round(fs, 2),
                "duration_s": round(T / fs, 3),
                "nyq_mps": round(nyq, 4),
                "bf": round(bf, 4),
                "sbf": round(sbf, 4),
                "v_shift_sbf": round(v_shift_sbf, 4),
                "hr_bpm": round(hr, 2) if np.isfinite(hr) else None,
                "n_qrs": int(len(qrs)),
                "rr_intervals_s": [round(float(x), 4) for x in np.diff(qrs)] if len(qrs) >= 2 else [],
            })

            # 1) Extract cardiologist manual annotations (points, lines, polylines)
            if "custom/spectral_annotations" in f:
                for item in sorted(f["custom/spectral_annotations"].keys()):
                    g = f[f"custom/spectral_annotations/{item}"]
                    lbl = decode_str(g["label"][()])
                    kind = decode_str(g["geometry_kind"][()])
                    pts = g["points"][()].astype(float)
                    if pts.ndim != 2 or pts.shape[0] == 0:
                        continue
                    t_pts = pts[:, 0]
                    v_raw = pts[:, 1]
                    # Apply exact sbf-bf calibration if bf != sbf
                    # Check whether annotation is a point/segment or polyline
                    # In EchoXFlow, point/line annotations on MV E/A and TDI e' are stored
                    # on the display axis (bf); verify via sign/magnitude against nyq
                    v_corr = v_raw + v_shift_sbf if abs(v_shift_sbf) > 0.02 else v_raw
                    res["annotations"].append({
                        "label": lbl,
                        "kind": kind,
                        "n_pts": int(len(pts)),
                        "t_pts": [round(float(x), 4) for x in t_pts[:10]],
                        "v_raw": [round(float(x), 4) for x in v_raw[:10]],
                        "v_corr": [round(float(x), 4) for x in v_corr[:10]],
                        "vmax_raw": round(float(np.max(np.abs(v_raw))), 4),
                        "vmax_corr": round(float(np.max(np.abs(v_corr))), 4),
                    })

            # 2) Native pixel calibrated velocity envelope per cardiac beat
            # True physical velocity at pixel row r: v(r) = 2 * nyq * (sbf - (r + 0.5)/V)
            rows = np.arange(V, dtype=np.float32)
            v_axis = 2.0 * nyq * (sbf - (rows + 0.5) / V)
            # Zero-velocity wall-filter band mask
            wf_band = np.abs(v_axis) < (0.04 * nyq if not is_tdi else 0.06 * nyq)

            # Robust background floor per frame
            bg = np.percentile(img, 25)
            mad = np.median(np.abs(img - np.median(img))) + 1e-3
            thr = bg + max(3.2 * mad, 18.0)

            # Determine dominant diastolic polarity:
            # Mitral inflow (PW) is POSITIVE (toward apex); TDI e' is NEGATIVE (annulus away from apex)
            # We extract BOTH positive and negative peak envelopes per beat
            pos_mask = (v_axis > (0.05 * nyq)) & (~wf_band)
            neg_mask = (v_axis < (-0.05 * nyq)) & (~wf_band)

            # Smooth slightly in time (7 samples ~ 14 ms)
            from scipy.ndimage import uniform_filter
            img_s = uniform_filter(img, size=(7, 3))

            pos_env = np.zeros(T, dtype=np.float32)
            neg_env = np.zeros(T, dtype=np.float32)
            v_pos = v_axis[pos_mask]
            v_neg = -v_axis[neg_mask]  # positive magnitude

            sub_pos = img_s[:, pos_mask]
            sub_neg = img_s[:, neg_mask]
            for ti in range(T):
                ap = np.where(sub_pos[ti] > thr)[0]
                if len(ap) >= 3:
                    pos_env[ti] = float(np.percentile(v_pos[ap], 92))
                an = np.where(sub_neg[ti] > thr)[0]
                if len(an) >= 3:
                    neg_env[ti] = float(np.percentile(v_neg[an], 92))

            # Segment by ECG QRS triggers into diastolic beats
            qrs_in = qrs[(qrs >= t_axis[0] - 0.1) & (qrs <= t_axis[-1] + 0.1)]
            for bi in range(len(qrs_in) - 1):
                t_start = float(qrs_in[bi])
                t_end = float(qrs_in[bi + 1])
                rr = t_end - t_start
                if rr < 0.35 or rr > 1.8:
                    continue
                # Diastole begins ~32% of RR after QRS (after systole/IVRT)
                m_dia = (t_axis >= t_start + 0.32 * rr) & (t_axis <= t_end - 0.02)
                m_sys = (t_axis >= t_start + 0.04) & (t_axis <= t_start + 0.34 * rr)
                if m_dia.sum() < 20:
                    continue
                td = t_axis[m_dia] - t_start
                if is_tdi:
                    # TDI: e' is negative velocity in early diastole (32% to 72% of RR),
                    # a' is negative velocity in late diastole (72% to 98% of RR),
                    # s' is positive velocity in systole
                    ed_sig = neg_env[m_dia]
                    mid_cut = 0.72 * rr
                    m_early = td <= mid_cut
                    m_late = td > mid_cut
                    e_prime = float(np.max(ed_sig[m_early])) if m_early.any() else 0.0
                    a_prime = float(np.max(ed_sig[m_late])) if m_late.any() else 0.0
                    s_prime = float(np.max(pos_env[m_sys])) if m_sys.any() else 0.0
                    t_ep = float(td[m_early][int(np.argmax(ed_sig[m_early]))]) if m_early.any() else np.nan
                    if 0.02 <= e_prime <= 0.30:
                        res["pixel_beats"].append({
                            "beat": bi, "rr_s": round(rr, 4),
                            "e_prime_mps": round(e_prime, 4),
                            "a_prime_mps": round(a_prime, 4),
                            "s_prime_mps": round(s_prime, 4),
                            "t_ep_rel_s": round(t_ep, 4),
                        })
                else:
                    # Mitral PW inflow: positive E wave (32% to 72% RR), A wave (72% to 98% RR)
                    sig = pos_env[m_dia]
                    mid_cut = 0.72 * rr
                    m_early = td <= mid_cut
                    m_late = td > mid_cut
                    e_vel = float(np.max(sig[m_early])) if m_early.any() else 0.0
                    a_vel = float(np.max(sig[m_late])) if m_late.any() else 0.0
                    # Estimate Deceleration Time (DT) from E peak downslope (80% to 25% of E peak)
                    dt_ms = np.nan
                    t_e = np.nan
                    if m_early.any() and e_vel >= 0.25:
                        idx_pk = int(np.argmax(sig[m_early]))
                        t_e = float(td[m_early][idx_pk])
                        post = sig[m_early][idx_pk:]
                        t_post = td[m_early][idx_pk:]
                        # Find crossing of 0.80*E and 0.30*E
                        i80 = np.where(post <= 0.80 * e_vel)[0]
                        i30 = np.where(post <= 0.30 * e_vel)[0]
                        if len(i80) > 0 and len(i30) > 0 and i30[0] > i80[0]:
                            slope = (0.80 * e_vel - 0.30 * e_vel) / max(t_post[i30[0]] - t_post[i80[0]], 1e-4)
                            if slope > 0.5:
                                dt_ms = (e_vel / slope) * 1000.0
                    # Check it is genuinely mitral inflow (predominantly positive diastolic, not negative LVOT systolic!)
                    sys_neg = float(np.max(neg_env[m_sys])) if m_sys.any() else 0.0
                    if 0.25 <= e_vel <= 2.20 and e_vel > 0.65 * sys_neg:
                        res["pixel_beats"].append({
                            "beat": bi, "rr_s": round(rr, 4),
                            "e_mps": round(e_vel, 4),
                            "a_mps": round(a_vel, 4),
                            "ea_ratio": round(e_vel / max(a_vel, 0.05), 3),
                            "dt_ms": round(float(dt_ms), 1) if np.isfinite(dt_ms) and 60 <= dt_ms <= 450 else None,
                            "t_e_rel_s": round(t_e, 4) if np.isfinite(t_e) else None,
                            "sys_neg_mps": round(sys_neg, 4),
                        })
        return res
    except Exception as e:
        return {"file": os.path.basename(fp), "error": str(e)}


def main():
    print("=== Step 1: Parsing 4 Landmark Open-Access HFpEF Invasive Cath-Echo XMLs ===")
    lit = parse_xml_tables()
    for pmc, d in lit.items():
        print(f"  {pmc}: {len(d['tables'])} tables — {d['title'][:80]}")

    # Print key Mayo Clinic Obokata PMC5330848 Table 2 & 3 rows for verification
    for pmc in ["PMC5330848", "PMC5501170", "PMC7455760"]:
        if pmc in lit:
            print(f"\n--- Key quantitative rows from {pmc} ---")
            for tb in lit[pmc]["tables"]:
                if any(k in tb["caption"].lower() for k in ["hemodynamic", "diagnosis", "structure", "atrial"]):
                    print(f"  [{tb['label']}] {tb['caption'][:90]}")
                    for r in tb["rows"]:
                        line = " | ".join(r[:6])
                        if any(k in line.lower() for k in ["pcwp", "e/e", "e'", "e’", "e velocity", "e/a", "ra ", "rap", "la ", "strain", "stiff", "tr ", "bmi", "decel", "sensitiv", "specific", "auc", "heart rate", "v-wave", "v wave", "controls", "hfpef"]):
                            print("    ", line[:125])

    print("\n=== Step 2: Selecting Real Akershus University Hospital EchoXFlow Diastolic Exams ===")
    rec = pd.read_csv(os.path.join(P2_ECHO_DIR, "recordings.csv"), low_memory=False)
    ct = rec["content_types"].fillna("")
    tl = rec["track_labels"].fillna("")

    is_pw = ct.str.contains("1d_pulsed_wave_doppler")
    is_tdi_pw = is_pw & tl.str.contains("tissue_doppler")
    is_mv_pw_cand = is_pw & (~tl.str.contains("tissue_doppler"))
    is_cw = ct.str.contains("1d_continuous_wave_doppler")

    # Find exams that have >=2 TDI PW recordings (septal + lateral!) AND >=2 non-TDI PW (includes MV inflow) AND CW
    tdi_cnt = rec[is_tdi_pw].groupby("exam_id").size()
    pw_cnt = rec[is_mv_pw_cand].groupby("exam_id").size()
    cw_cnt = rec[is_cw].groupby("exam_id").size()

    elig = sorted(set(tdi_cnt[tdi_cnt >= 2].index) & set(pw_cnt[pw_cnt >= 2].index) & set(cw_cnt[cw_cnt >= 1].index))
    print(f"Eligible exams with >=2 Spectral TDI + >=2 PW + >=1 CW: {len(elig)} / {rec['exam_id'].nunique()}")

    # Check locally cached files FIRST (zero network wait for already-downloaded exams!)
    cached_map = {}
    for p in glob.glob(os.path.join(P2_ECHO_DIR, "cohort_h5", "*", "*.hdf5")):
        cached_map[os.path.basename(p)] = p
    for p in glob.glob(os.path.join(H5_CACHE, "*.hdf5")):
        if os.path.getsize(p) > 2000:
            cached_map[os.path.basename(p).split("__")[-1]] = p
    rec["bn"] = rec["file_path"].apply(os.path.basename)
    rec["local_path"] = rec["bn"].map(cached_map)
    rec_c = rec[rec["local_path"].notna()].copy()
    ct_c = rec_c["content_types"].fillna("")
    tl_c = rec_c["track_labels"].fillna("")
    c_tdi = rec_c[ct_c.str.contains("1d_pulsed_wave_doppler") & tl_c.str.contains("tissue_doppler")]
    c_pw = rec_c[ct_c.str.contains("1d_pulsed_wave_doppler") & (~tl_c.str.contains("tissue_doppler"))]
    paired_exams = sorted(set(c_tdi["exam_id"]) & set(c_pw["exam_id"]))
    print(f"Locally cached paired real hospital exams (PW + Spectral TDI): {len(paired_exams)}")

    local_map = {}
    for _, r in pd.concat([c_tdi[c_tdi["exam_id"].isin(paired_exams)], c_pw[c_pw["exam_id"].isin(paired_exams)]]).iterrows():
        local_map[r["recording_id"]] = (r["exam_id"], r["local_path"], bool("tissue_doppler" in str(r["track_labels"])))
    print(f"Total cached spectral HDF5 recordings to parse immediately: {len(local_map)}")

    # Parse all downloaded spectral HDF5 files
    exam_records = {}
    ann_summary = {"mv_ea": 0, "ep_lat": 0, "ep_sep": 0, "tr": 0}
    for rec_id, (ex, lp, is_tdi) in local_map.items():
        parsed = extract_spectral_diastolic(lp, mode="pulsed_wave_doppler", is_tdi=is_tdi)
        if not parsed or "error" in parsed:
            continue
        exam_records.setdefault(ex, {"exam_id": ex, "tdi": [], "pw": []})
        if is_tdi:
            exam_records[ex]["tdi"].append(parsed)
        else:
            exam_records[ex]["pw"].append(parsed)
        for a in parsed.get("annotations", []):
            l = a["label"].lower()
            if "mv e/a" in l:
                ann_summary["mv_ea"] += 1
            elif "eprime lateral" in l:
                ann_summary["ep_lat"] += 1
            elif "eprime septal" in l:
                ann_summary["ep_sep"] += 1
            elif "tr vmax" in l:
                ann_summary["tr"] += 1

    print(f"Cardiologist manual diastolic annotations found: {ann_summary}")

    # Assemble per-exam clinical diastolic table from BOTH cardiologist annotations and native pixel multi-beat traces
    rows_out = []
    for ex, d in sorted(exam_records.items()):
        # Cardiologist manual values if present
        man_E, man_A, man_ep_sep, man_ep_lat = np.nan, np.nan, np.nan, np.nan
        for p in d["pw"]:
            for a in p["annotations"]:
                if "mv e/a" in a["label"].lower() and len(a["v_corr"]) >= 2:
                    # MV E/A annotation typically has E peak then A peak
                    vs = [abs(x) for x in a["v_corr"] if abs(x) > 0.15]
                    if len(vs) >= 2:
                        man_E, man_A = vs[0], vs[1]
                    elif len(vs) == 1:
                        man_E = vs[0]
        for p in d["tdi"]:
            for a in p["annotations"]:
                if "eprime septal" in a["label"].lower():
                    man_ep_sep = a["vmax_corr"]
                elif "eprime lateral" in a["label"].lower():
                    man_ep_lat = a["vmax_corr"]

        # Native pixel multi-beat Mitral PW: pick the PW recording with strongest positive diastolic E wave
        best_mv = None
        best_mv_score = -1.0
        for p in d["pw"]:
            beats = p["pixel_beats"]
            if len(beats) >= 2:
                med_e = float(np.median([b["e_mps"] for b in beats]))
                med_sneg = float(np.median([b["sys_neg_mps"] for b in beats]))
                # Mitral inflow has clean E wave (0.4 - 1.6 m/s) and small systolic negative outflow
                score = med_e - 0.5 * med_sneg + (1.0 if any("mv e/a" in a["label"].lower() for a in p["annotations"]) else 0.0)
                if score > best_mv_score:
                    best_mv_score = score
                    best_mv = p

        # Native pixel TDI recordings (septal and lateral): collect all valid TDI recordings with >=2 beats
        valid_tdi = []
        for p in d["tdi"]:
            beats = p["pixel_beats"]
            if len(beats) >= 2:
                med_ep = float(np.median([b["e_prime_mps"] for b in beats]))
                med_sp = float(np.median([b["s_prime_mps"] for b in beats]))
                # Check if annotated septal or lateral
                site = "unknown"
                for a in p["annotations"]:
                    if "septal" in a["label"].lower():
                        site = "septal"
                    elif "lateral" in a["label"].lower():
                        site = "lateral"
                valid_tdi.append({
                    "site": site,
                    "med_ep_cms": med_ep * 100.0,
                    "sd_ep_cms": float(np.std([b["e_prime_mps"] * 100.0 for b in beats])),
                    "med_sp_cms": med_sp * 100.0,
                    "hr_bpm": p["hr_bpm"],
                    "rr_cv": float(np.std(p["rr_intervals_s"]) / max(np.mean(p["rr_intervals_s"]), 0.1)) if len(p["rr_intervals_s"]) >= 2 else np.nan,
                    "n_beats": len(beats),
                    "beats": beats,
                })

        if best_mv is None or len(valid_tdi) == 0:
            continue

        # Sort TDI by e' velocity (physiologically septal e' < lateral e' in most hearts when unlabeled)
        valid_tdi_sorted = sorted(valid_tdi, key=lambda x: x["med_ep_cms"])
        ep_low = valid_tdi_sorted[0]["med_ep_cms"]
        ep_high = valid_tdi_sorted[-1]["med_ep_cms"]
        ep_mean = float(np.mean([x["med_ep_cms"] for x in valid_tdi]))
        ep_div_pct = (ep_high - ep_low) / max(ep_mean, 1.0) * 100.0 if len(valid_tdi) >= 2 else np.nan

        mv_beats = best_mv["pixel_beats"]
        e_vals = [b["e_mps"] * 100.0 for b in mv_beats]
        a_vals = [b["a_mps"] * 100.0 for b in mv_beats]
        dt_vals = [b["dt_ms"] for b in mv_beats if b["dt_ms"] is not None]
        rr_mv = [b["rr_s"] for b in mv_beats]

        e_med = float(np.median(e_vals))
        e_sd = float(np.std(e_vals))
        a_med = float(np.median(a_vals))
        ea_med = e_med / max(a_med, 5.0)
        dt_med = float(np.median(dt_vals)) if dt_vals else np.nan
        hr_mv = best_mv["hr_bpm"]
        hr_tdi = valid_tdi[0]["hr_bpm"]
        d_hr = abs(hr_mv - hr_tdi) if (hr_mv is not None and hr_tdi is not None) else np.nan
        rr_cv_mv = float(np.std(rr_mv) / max(np.mean(rr_mv), 0.1)) if len(rr_mv) >= 2 else np.nan

        # Beat-to-beat E/e' dispersion across all single-beat (E_i, e'_j) pairs vs multi-beat median
        ep_all_beats = [b["e_prime_mps"] * 100.0 for t in valid_tdi for b in t["beats"]]
        ee_med = e_med / max(ep_mean, 1.5)
        ee_pairs = [ev / max(epv, 1.5) for ev in e_vals for epv in ep_all_beats]
        ee_pair_sd = float(np.std(ee_pairs))
        ee_pair_iqr = float(np.percentile(ee_pairs, 75) - np.percentile(ee_pairs, 25))
        ee_pair_range = float(np.max(ee_pairs) - np.min(ee_pairs))

        # Check if single-beat pairs cross the ASE/EACVI E/e' = 14 or 8 boundaries!
        crosses_14 = (np.min(ee_pairs) < 14.0) and (np.max(ee_pairs) >= 14.0)
        crosses_8 = (np.min(ee_pairs) < 8.0) and (np.max(ee_pairs) >= 8.0)
        in_gray_8_14 = (8.0 <= ee_med <= 14.0)

        rows_out.append({
            "exam_id": ex,
            "n_mv_beats": len(mv_beats),
            "n_tdi_recs": len(valid_tdi),
            "n_tdi_beats": len(ep_all_beats),
            "E_med_cms": round(e_med, 2),
            "E_sd_cms": round(e_sd, 2),
            "A_med_cms": round(a_med, 2),
            "EA_ratio": round(ea_med, 3),
            "DT_med_ms": round(dt_med, 1) if np.isfinite(dt_med) else None,
            "ep_mean_cms": round(ep_mean, 2),
            "ep_low_cms": round(ep_low, 2),
            "ep_high_cms": round(ep_high, 2),
            "ep_div_pct": round(ep_div_pct, 1) if np.isfinite(ep_div_pct) else None,
            "Ee_med": round(ee_med, 2),
            "Ee_pair_sd": round(ee_pair_sd, 2),
            "Ee_pair_iqr": round(ee_pair_iqr, 2),
            "Ee_pair_range": round(ee_pair_range, 2),
            "crosses_14": bool(crosses_14),
            "crosses_8": bool(crosses_8),
            "in_gray_8_14": bool(in_gray_8_14),
            "hr_mv_bpm": hr_mv,
            "hr_tdi_bpm": hr_tdi,
            "delta_hr_bpm": round(d_hr, 2) if np.isfinite(d_hr) else None,
            "rr_cv_mv": round(rr_cv_mv, 4) if np.isfinite(rr_cv_mv) else None,
            "afib_suspect": bool(np.isfinite(rr_cv_mv) and rr_cv_mv > 0.12),
            "man_E_cms": round(man_E * 100.0, 2) if np.isfinite(man_E) else None,
            "man_A_cms": round(man_A * 100.0, 2) if np.isfinite(man_A) else None,
            "man_ep_sep_cms": round(man_ep_sep * 100.0, 2) if np.isfinite(man_ep_sep) else None,
            "man_ep_lat_cms": round(man_ep_lat * 100.0, 2) if np.isfinite(man_ep_lat) else None,
        })

    df = pd.DataFrame(rows_out)
    csv_fp = os.path.join(OUT_DIR, "echoxflow_real_diastolic_cohort.csv")
    df.to_csv(csv_fp, index=False)

    summary = {
        "n_exams_parsed": int(len(df)),
        "total_mv_beats": int(df["n_mv_beats"].sum()),
        "total_tdi_beats": int(df["n_tdi_beats"].sum()),
        "cardiologist_annotations": ann_summary,
        "Ee_median": round(float(df["Ee_med"].median()), 2),
        "Ee_iqr": [round(float(df["Ee_med"].quantile(0.25)), 2), round(float(df["Ee_med"].quantile(0.75)), 2)],
        "pct_in_gray_zone_8_14": round(float(df["in_gray_8_14"].mean() * 100.0), 1),
        "pct_high_Ee_gt14": round(float((df["Ee_med"] > 14.0).mean() * 100.0), 1),
        "pct_low_Ee_lt8": round(float((df["Ee_med"] < 8.0).mean() * 100.0), 1),
        "pct_single_beat_crosses_14": round(float(df["crosses_14"].mean() * 100.0), 1),
        "pct_single_beat_crosses_8": round(float(df["crosses_8"].mean() * 100.0), 1),
        "median_Ee_pair_range": round(float(df["Ee_pair_range"].median()), 2),
        "median_Ee_pair_sd": round(float(df["Ee_pair_sd"].median()), 2),
        "median_ep_septal_lateral_div_pct": round(float(df["ep_div_pct"].dropna().median()), 1),
        "median_delta_hr_between_MV_and_TDI_bpm": round(float(df["delta_hr_bpm"].dropna().median()), 2),
        "pct_delta_hr_gt_5bpm": round(float((df["delta_hr_bpm"].dropna() > 5.0).mean() * 100.0), 1),
        "n_afib_irregular_rr_gt12pct": int(df["afib_suspect"].sum()),
        "median_DT_ms": round(float(df["DT_med_ms"].dropna().median()), 1),
    }
    with open(os.path.join(OUT_DIR, "echoxflow_real_diastolic_summary.json"), "w") as f:
        json.dump(summary, f, indent=2)
    print("\n=== REAL AKERSHUS UNIVERSITY HOSPITAL ECHOXFLOW DIASTOLIC SUMMARY ===")
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
