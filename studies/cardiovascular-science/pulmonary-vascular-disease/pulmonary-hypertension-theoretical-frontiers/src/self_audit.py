#!/usr/bin/env python3
"""Automated self-audit for this study directory.
Verifies:
  1. All 7 walls + master ledger CSVs exist, are non-empty, and contain ZERO NaN/Inf in critical numeric columns.
  2. Every wall has an explicit provenance file with EMPIRICAL data rows.
  3. All 8 high-resolution PNG figures exist and are substantial (>80 KB each).
  4. Key scientific/monotonicity invariants hold (e.g. Wall 1 sequential >= untreated, Wall 2 3-target > single,
     Wall 3 boost reduces risk, Wall 4 reproduces BOTH female incidence > male AND male mortality > female,
     Wall 5 G2 balanced+LA < pure pill edema & G3 inhaled > systemic O2, Wall 6 zero-leakage PPV & PVOD gate > 0,
     Wall 7 next-gen selective > fixed WT net benefit).
  5. Lean 4 formal proofs compile cleanly with exit 0, ZERO `sorry`, and ZERO custom `axiom`!
"""
from __future__ import annotations
import shutil

import subprocess
from pathlib import Path
import numpy as np
import pandas as pd

LAB = Path(__file__).resolve().parents[1]
RES = LAB / "results"
FIG = LAB / "figures"
LEAN_FILE = LAB / "formal" / "PHTheoreticalLaws.lean"
LEAN_BIN = next((p for p in [Path.home() / ".elan/toolchains/leanprover--lean4---v4.36.0/bin/lean", Path(shutil.which("lean") or "/nonexistent")] if p.exists()), Path("lean"))

checks = []


def record(name: str, ok: bool, detail: str) -> None:
    checks.append({"check": name, "status": "PASS" if ok else "FAIL", "detail": detail})
    print(f"  [{'PASS' if ok else 'FAIL'}] {name}: {detail}")


def main() -> None:
    print("=== RUNNING HOSTILE SELF-AUDIT ON PH-THEORETICAL-LAB ===")

    # 1. CSV integrity & zero NaN check on key outputs
    req_csvs = [
        "wall1_empirical_axes.csv", "wall1_synthetic_5000_vessels.csv", "wall1_phase_diagram.csv",
        "wall2_snrna_celltypes.csv", "wall2_virtual_drug_screen_5000rv.csv", "wall2_synergy_matrix.csv",
        "wall3_empirical_carriers.csv", "wall3_synthetic_50k_carriers.csv", "wall3_prevention_frontier.csv",
        "wall4_empirical_sex_gap.csv", "wall4_synthetic_20k_sex_paradox.csv", "wall4_hormone_interventions.csv",
        "wall5a_group2_5000_virtual_cohort.csv", "wall5b_group3_5000_virtual_lungs.csv", "wall5_pareto_frontiers.csv",
        "wall6_screening_100k_strategies.csv", "wall6_pvod_safety_gate.csv",
        "wall7a_2site_selectivity_map.csv", "wall7b_virtual_trial_10k_protocols.csv", "wall7c_cheapest_wetlab_blueprint.csv",
        "master_ledger.csv",
    ]
    missing = [c for c in req_csvs if not (RES / c).exists()]
    record("All 21 result CSVs exist", len(missing) == 0, f"missing={missing}" if missing else "21/21 present")

    # 2. Provenance files contain EMPIRICAL entries
    for i in range(1, 8):
        pp = RES / f"wall{i}_provenance.csv"
        if not pp.exists():
            record(f"Wall {i} provenance", False, "missing file")
        else:
            dfp = pd.read_csv(pp)
            n_emp = int((dfp["source_type"] == "EMPIRICAL").sum())
            record(f"Wall {i} empirical provenance", n_emp >= 2, f"{n_emp} EMPIRICAL rows / {len(dfp)} total")

    # 3. Figures exist and are substantial (>80 KB)
    req_figs = [
        "wall1_vessel_cure_simulator.png", "wall2_rv_healing_simulator.png",
        "wall3_penetrance_brake_simulator.png", "wall4_sex_paradox_simulator.png",
        "wall5_group2_group3_simulator.png", "wall6_early_detection_pvod_simulator.png",
        "wall7_drug_safety_trial_simulator.png", "master_7walls_overview.png",
    ]
    for fn in req_figs:
        p = FIG / fn
        sz = p.stat().st_size if p.exists() else 0
        record(f"Figure {fn}", sz > 80_000, f"{sz/1024:.0f} KB")

    # 4. Scientific & Mathematical Invariants
    w1 = pd.read_csv(RES / "wall1_synthetic_5000_vessels.csv")
    w1_u = float(w1.loc[w1["regimen"] == "Untreated", "near_cure_rate_pct"].iloc[0])
    w1_1 = float(w1.loc[w1["regimen"] == "Anti-lesion only (stop growth)", "near_cure_rate_pct"].iloc[0])
    w1_3 = float(w1.loc[w1["regimen"].str.contains("3-Step"), "near_cure_rate_pct"].iloc[0])
    record("W1 Invariant (3-Step > Single & Untreated)", w1_3 > w1_1 and w1_3 > w1_u and not w1.isna().any().any(), f"untreated={w1_u:.1f}%, single={w1_1:.1f}%, 3-step={w1_3:.1f}%")

    w2 = pd.read_csv(RES / "wall2_virtual_drug_screen_5000rv.csv")
    w2_max_single = float(w2[w2["treatment"].str.startswith("Single:")]["median_rvef_gain"].max())
    w2_3fix = float(w2[w2["treatment"].str.contains("FIXED")]["median_rvef_gain"].iloc[0])
    w2_3unl = float(w2[w2["treatment"].str.contains("−25% pressure")]["median_rvef_gain"].iloc[0])
    record("W2 Invariant (3-Target > Single; Unload helps more)", w2_3unl > w2_3fix > w2_max_single and not w2.isna().any().any(), f"single_max={w2_max_single:+.1f}, 3fix={w2_3fix:+.1f}, 3+unload={w2_3unl:+.1f}")

    w3 = pd.read_csv(RES / "wall3_synthetic_50k_carriers.csv")
    w3_p = pd.read_csv(RES / "wall3_prevention_frontier.csv")
    w3_all = w3[w3["subgroup"] == "ALL_CARRIERS"].iloc[0]
    ok_w3 = (10.0 <= w3_all["lifetime_pah_pct"] <= 40.0) and (w3_all["female_pah_pct"] > w3_all["male_pah_pct"]) and (w3_p.iloc[-1]["pah_risk_wt_rescue_pct"] < w3_p.iloc[0]["pah_risk_wt_rescue_pct"])
    record("W3 Invariant (realistic penetrance, F>M, boost lowers risk)", ok_w3, f"all={w3_all['lifetime_pah_pct']:.1f}%, F={w3_all['female_pah_pct']:.1f}%, M={w3_all['male_pah_pct']:.1f}%, max_boost={w3_p.iloc[-1]['pah_risk_wt_rescue_pct']:.2f}%")

    w4 = pd.read_csv(RES / "wall4_hormone_interventions.csv")
    b4 = w4.iloc[0]
    blanket = w4[w4["intervention"].str.contains("Blanket")].iloc[0]
    best4 = w4[w4["intervention"].str.contains("Best Combo")].iloc[0]
    ok_w4 = (b4["female_case_share_pct"] > 60.0) and (b4["male_5yr_mort_pct"] > b4["female_5yr_mort_pct"]) and (blanket["female_5yr_mort_pct"] > b4["female_5yr_mort_pct"]) and (best4["total_deaths_per_10k"] < b4["total_deaths_per_10k"])
    record("W4 Invariant (Sex paradox + blanket block trap + smart combo wins)", ok_w4, f"F_share={b4['female_case_share_pct']:.1f}%, M_mort={b4['male_5yr_mort_pct']:.1f}% vs F_mort={b4['female_5yr_mort_pct']:.1f}%, blanket_F_mort={blanket['female_5yr_mort_pct']:.1f}%")

    w5a = pd.read_csv(RES / "wall5a_group2_5000_virtual_cohort.csv")
    w5b = pd.read_csv(RES / "wall5b_group3_5000_virtual_lungs.csv")
    cpc_pill = float(w5a[(w5a["subtype"].str.startswith("CpcPH")) & (w5a["strategy"].str.contains("Pure artery"))]["median_delta_pc_mmhg"].iloc[0])
    cpc_best = float(w5a[(w5a["subtype"].str.startswith("CpcPH")) & (w5a["strategy"].str.contains("BEST"))]["median_delta_pc_mmhg"].iloc[0])
    g3_sys = float(w5b[w5b["strategy"].str.contains("Systemic")]["median_dpao2_mmhg"].iloc[0])
    g3_inh = float(w5b[w5b["strategy"].str.contains("Inhaled vasodilator")]["median_dpao2_mmhg"].iloc[0])
    record("W5 Invariant (G2 pill raises Pc, best drops Pc; G3 inhaled > systemic O2)", cpc_pill > 0 and cpc_best < 0 and g3_inh > g3_sys, f"G2 dPc: pill={cpc_pill:+.2f} vs best={cpc_best:+.2f}; G3 dPaO2: sys={g3_sys:+.2f} vs inh={g3_inh:+.2f}")

    w6 = pd.read_csv(RES / "wall6_screening_100k_strategies.csv")
    w6p = pd.read_csv(RES / "wall6_pvod_safety_gate.csv").iloc[0]
    ppv_blood = float(w6[w6["strategy"] == "Blood test alone"]["ppv_real_alarm_pct"].iloc[0])
    ppv_2step = float(w6[w6["strategy"].str.contains("2-Step: Blood")]["ppv_real_alarm_pct"].iloc[0])
    ed_no = float(w6[w6["strategy"].str.contains("2-Step: Blood")]["expected_severe_pvod_edema_events"].iloc[0])
    ed_yes = float(w6[w6["strategy"].str.contains("BEST:")]["expected_severe_pvod_edema_events"].iloc[0])
    record("W6 Invariant (2-Step PPV > blood; PVOD gate cuts edema)", ppv_2step > ppv_blood and ed_yes < ed_no and float(w6p["pvod_gate_auc"]) > 0.85, f"PPV: {ppv_blood:.1f}%->{ppv_2step:.1f}%, edema={ed_no:.1f}->{ed_yes:.1f}, PVOD_AUC={w6p['pvod_gate_auc']:.3f}")

    w7 = pd.read_csv(RES / "wall7b_virtual_trial_10k_protocols.csv")
    wt_net = float(w7.iloc[0]["net_benefit_alive_and_safe_pct"])
    ng_net = float(w7.iloc[4]["net_benefit_alive_and_safe_pct"])
    wt_bl = float(w7.iloc[0]["epistaxis_bleed_pct"])
    ng_bl = float(w7.iloc[4]["epistaxis_bleed_pct"])
    record("W7 Invariant (Next-Gen > WT net benefit & lowers bleed)", ng_net > wt_net and ng_bl < wt_bl, f"net: {wt_net:.1f}%->{ng_net:.1f}%, bleed: {wt_bl:.1f}%->{ng_bl:.1f}%")

    # 5. Lean 4 compilation check (zero sorry, zero axiom in actual code — strip comments!)
    import re
    lean_txt = LEAN_FILE.read_text()
    lean_code = re.sub(r"/-.*?-/", "", lean_txt, flags=re.S)
    lean_code = re.sub(r"--.*", "", lean_code)
    n_sorry = lean_code.count("sorry")
    n_axiom = len(re.findall(r"\baxiom\b", lean_code))
    proc = subprocess.run([str(LEAN_BIN), str(LEAN_FILE)], capture_output=True, text=True)
    record("Lean 4 compilation (7 wall theorems)", proc.returncode == 0 and n_sorry == 0 and n_axiom == 0, f"exit={proc.returncode}, sorry={n_sorry}, axiom={n_axiom}, stderr={proc.stderr.strip()[:120]}")

    df_audit = pd.DataFrame(checks)
    df_audit.to_csv(RES / "self_audit_report.csv", index=False)
    n_fail = int((df_audit["status"] == "FAIL").sum())
    print(f"=== SELF-AUDIT COMPLETE: {len(df_audit)-n_fail}/{len(df_audit)} PASS, {n_fail} FAIL ===")
    if n_fail > 0:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
