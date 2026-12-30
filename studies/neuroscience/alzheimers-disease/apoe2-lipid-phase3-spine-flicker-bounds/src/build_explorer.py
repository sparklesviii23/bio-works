"""Build single-file zero-CDN interactive HTML lab embedding all 5 theoretical bypasses."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"
OUT_HTML = ROOT / "interactive" / "theoretical_bypasses_lab.html"


def main():
    b1 = json.loads((RESULTS / "bypass1_aging_tiebreaker.json").read_text())
    b2 = json.loads((RESULTS / "bypass2_apoe2_lipid_physics.json").read_text())
    b3 = json.loads((RESULTS / "bypass3_phase3_deconvolution.json").read_text())
    b4 = json.loads((RESULTS / "bypass4_optical_vs_death.json").read_text())
    b5 = json.loads((RESULTS / "bypass5_premci_flicker.json").read_text())

    payload = json.dumps({"b1": b1, "b2": b2, "b3": b3, "b4": b4, "b5": b5})

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Alzheimer's Five Theoretical Bypasses — Offline Lab</title>
<style>
  :root {{ --bg:#f8fafc; --card:#ffffff; --ink:#0f172a; --muted:#475569; --line:#cbd5e1; --navy:#14213d; --teal:#0f766e; --crimson:#b91c1c; --amber:#d97706; --indigo:#4338ca; }}
  * {{ box-sizing:border-box; }}
  body {{ margin:0; font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif; background:var(--bg); color:var(--ink); line-height:1.45; }}
  header {{ background:var(--navy); color:#fff; padding:18px 24px; }}
  header h1 {{ margin:0; font-size:20px; }}
  header p {{ margin:4px 0 0; opacity:.85; font-size:13px; }}
  nav {{ display:flex; flex-wrap:wrap; gap:8px; padding:12px 24px; background:#e2e8f0; border-bottom:1px solid var(--line); }}
  nav button {{ border:1px solid #94a3b8; background:#fff; color:var(--ink); padding:8px 14px; border-radius:8px; cursor:pointer; font-weight:600; font-size:13px; }}
  nav button.active {{ background:var(--navy); color:#fff; border-color:var(--navy); }}
  main {{ max-width:1100px; margin:18px auto; padding:0 18px 40px; }}
  .panel {{ display:none; }}
  .panel.active {{ display:block; }}
  .grid {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(240px,1fr)); gap:12px; margin-bottom:14px; }}
  .card {{ background:var(--card); border:1px solid var(--line); border-radius:10px; padding:14px 16px; margin-bottom:14px; }}
  .kpi {{ font-size:24px; font-weight:800; color:var(--navy); margin:4px 0; }}
  .kpi.teal {{ color:var(--teal); }} .kpi.crimson {{ color:var(--crimson); }} .kpi.indigo {{ color:var(--indigo); }}
  .lbl {{ font-size:12px; color:var(--muted); text-transform:uppercase; letter-spacing:.04em; }}
  table {{ width:100%; border-collapse:collapse; font-size:13px; margin-top:8px; }}
  th,td {{ padding:7px 9px; border-bottom:1px solid #e2e8f0; text-align:left; }}
  th {{ background:#f1f5f9; font-weight:700; }}
  .bar-wrap {{ display:flex; align-items:center; gap:8px; margin:5px 0; font-size:12.5px; }}
  .bar-lbl {{ width:165px; flex-shrink:0; font-weight:600; }}
  .bar-track {{ flex:1; background:#e2e8f0; height:14px; border-radius:7px; overflow:hidden; position:relative; }}
  .bar-fill {{ height:100%; border-radius:7px; }}
  .note {{ background:#fefce8; border-left:4px solid var(--amber); padding:10px 12px; border-radius:4px; font-size:12.5px; margin-top:10px; }}
  input[type=range] {{ width:220px; vertical-align:middle; }}
</style>
</head>
<body>
<header>
  <h1>Alzheimer's Five Theoretical Bypasses — Interactive Offline Lab</h1>
  <p>Zero external dependencies · Every value loaded directly from verified JSON outputs · Exploratory computational research only</p>
</header>
<nav id="tabs"></nav>
<main id="content"></main>
<script>
const DATA = {payload};
const tabs = [
  ["b1", "1. Aging-Clock Tie-Breaker"],
  ["b2", "2. APOE2 Lipid Paradox Analyzed"],
  ["b3", "3. Phase 3 LP Bounds"],
  ["b4", "4. Optical vs Real Death"],
  ["b5", "5. Pre-MCI Flicker & Power"],
];
const nav = document.getElementById("tabs");
const main = document.getElementById("content");

function makePanels() {{
  tabs.forEach(([id, label], idx) => {{
    const btn = document.createElement("button");
    btn.textContent = label;
    btn.className = idx === 0 ? "active" : "";
    btn.onclick = () => {{
      document.querySelectorAll("nav button").forEach(b => b.classList.remove("active"));
      document.querySelectorAll(".panel").forEach(p => p.classList.remove("active"));
      btn.classList.add("active");
      document.getElementById("panel-" + id).classList.add("active");
    }};
    nav.appendChild(btn);
    const div = document.createElement("div");
    div.id = "panel-" + id;
    div.className = "panel" + (idx === 0 ? " active" : "");
    main.appendChild(div);
  }});
}}

function renderB1() {{
  const d = DATA.b1;
  const ch = d.extreme_age_curvature.human_jorm_corrada;
  const cs = d.extreme_age_curvature.clock2_sr_sde;
  const wf = d.real_dlbs_longitudinal_feedback.wmh_feedback;
  const tf = d.real_dlbs_longitudinal_feedback.thinning_feedback;
  const pt = d.pulse_reset_theorem;
  document.getElementById("panel-b1").innerHTML = `
    <div class="grid">
      <div class="card"><div class="lbl">Human Log-Hazard Curvature c</div><div class="kpi crimson">${{ch.curvature_c.toFixed(5)}}</div><div>p = ${{ch.p_c.toFixed(3)}} · SR SDE = ${{cs.curvature_c.toFixed(5)}}</div></div>
      <div class="card"><div class="lbl">DLBS WMH RTM-Safe Feedback</div><div class="kpi teal">r = +${{wf.r_w1_vs_dw23_rtm_safe_age_adj.toFixed(3)}}</div><div>p = ${{wf.p_w1_vs_dw23_rtm_safe_age_adj.toExponential(2)}} (W1→Δ23, n=${{d.real_dlbs_longitudinal_feedback.n_longitudinal_w1_w2_w3}})</div></div>
      <div class="card"><div class="lbl">WMH Fano Explosion (Old/Young)</div><div class="kpi indigo">×${{d.real_dlbs_longitudinal_feedback.wmh_fano_fold_old_vs_young.toFixed(1)}}</div><div>Self-amplifying variance growth</div></div>
      <div class="card"><div class="lbl">Sustained 20% η Cut @70</div><div class="kpi">+${{pt.clock2_sr_sde_eta20pct_drop_delay_yr.toFixed(2)}} yr</div><div>vs 1× 50% pulse: +${{pt.clock2_sr_sde_median_delay_yr.toFixed(2)}} yr</div></div>
    </div>
    <div class="card">
      <strong>Verdict:</strong> ${{d.verdicts.hybrid_synthesis}}
      <table><tr><th>Real DLBS Test</th><th>Age-adj W1→Δ13 r</th><th>RTM-safe W1→Δ23 r</th><th>RTM-safe p</th></tr>
      <tr><td>WMH/TIV (vascular/barrier)</td><td>+${{wf.r_w1_vs_dw13_age_adj.toFixed(3)}}</td><td><strong>+${{wf.r_w1_vs_dw23_rtm_safe_age_adj.toFixed(3)}}</strong></td><td>${{wf.p_w1_vs_dw23_rtm_safe_age_adj.toExponential(2)}}</td></tr>
      <tr><td>Cortical Thinning (global)</td><td>${{tf.r_t1_vs_dt13_age_adj.toFixed(3)}}</td><td>${{tf.r_t1_vs_dt23_rtm_safe_age_adj.toFixed(3)}}</td><td>${{tf.p_t1_vs_dt23_rtm_safe_age_adj.toFixed(3)}}</td></tr></table>
      <div class="note"><strong>Honest limit:</strong> ${{d.verdicts.honest_limit}}</div>
    </div>`;
}}

function renderB2() {{
  const d = DATA.b2;
  const rows = d.structures.slice(0,9).map(s => {{
    const kd4 = d.multivalent_kd_fold_weaker_lipid_q05["z=4"][s.label].toFixed(2);
    const d150 = s.distances_A["150-154"] ? s.distances_A["150-154"].toFixed(2) + " Å" : "No SB (A154)";
    return `<tr><td><strong>${{s.label}}</strong></td><td>${{s.verified_identity["112"]}}/${{s.verified_identity["154"]}}/${{s.verified_identity["158"]}}</td><td>${{d150}}</td><td>${{s.psi_aqueous_mean_kbt_e.toFixed(3)}}</td><td><strong>${{s.psi_lipid_mean_kbt_e.toFixed(3)}}</strong></td><td>${{kd4}}×</td></tr>`;
  }}).join("");
  document.getElementById("panel-b2").innerHTML = `
    <div class="card">
      <strong>Major Discovery — 1NFO Crystal Paradox Analyzed:</strong> ${{d.major_pdb_correction}}
      <table><tr><th>Structure</th><th>112/154/158</th><th>Arg150–Asp154 (polar)</th><th>ψ Aqueous</th><th>ψ Lipid-Disc</th><th>Kd / Kd(E3) @ z=4</th></tr>${{rows}}</table>
      <div style="margin-top:12px;">
        <strong>Interactive Salt-Bridge / SPR Explorer:</strong> NaCl = <span id="salt-val">150</span> mM
        <input id="salt-slider" type="range" min="0" max="${{d.salt_dependence_spr_prediction.nacl_mM.length-1}}" value="4" oninput="updateSalt(this.value)">
        <div id="salt-out" style="margin-top:8px;font-size:13px;"></div>
      </div>
      <div class="note"><strong>Honest limit:</strong> ${{d.verdicts.honest_limit}}</div>
    </div>`;
  window.updateSalt = (idx) => {{
    const s = d.salt_dependence_spr_prediction;
    document.getElementById("salt-val").textContent = s.nacl_mM[idx];
    const items = ["APOE2_WT_1LE2","APOE2_D154A_1NFO","APOE3_WT_1NFN","APOE3ch_R136S_1NFN","APOE4_WT_1LE4"];
    document.getElementById("salt-out").innerHTML = items.map(k => {{
      const v = s.curves[k].psi_lipid[idx];
      const w = Math.max(5, Math.min(100, v / 2.2 * 100));
      const col = k.includes("1LE2") ? "var(--teal)" : k.includes("1NFO") ? "var(--amber)" : k.includes("3ch") ? "var(--crimson)" : "var(--slate)";
      return `<div class="bar-wrap"><div class="bar-lbl">${{k}}</div><div class="bar-track"><div class="bar-fill" style="width:${{w}}%;background:${{col}}"></div></div><div style="width:65px;text-align:right">${{v.toFixed(3)}}</div></div>`;
    }}).join("") + `<div style="color:var(--muted);margin-top:4px;">Debye length l_D = ${{s.debye_length_A[idx].toFixed(2)}} Å · Arg150–Asp154 ΔG_lock = ${{s.arg150_asp154_dG_lock_kcal_mol[idx].toFixed(3)}} kcal/mol</div>`;
  }};
  window.updateSalt(4);
}}

function renderB3() {{
  const d = DATA.b3;
  const h = d.heterogeneity_falsification;
  const lp = d.lp_partial_identification;
  const eRows = lp.efficacy_lp_bounds.map((b,i) => `<tr><td>${{b.subtype}}</td><td>[${{b.lp_min_pct.toFixed(1)}}%, ${{b.lp_max_pct.toFixed(1)}}%]</td><td>${{lp.ridge_illustrative_efficacy_pct[i].toFixed(1)}}%</td><td>[${{lp.aria_e_lp_bounds[i].lp_min_pct.toFixed(1)}}%, ${{lp.aria_e_lp_bounds[i].lp_max_pct.toFixed(1)}}%]</td></tr>`).join("");
  document.getElementById("panel-b3").innerHTML = `
    <div class="grid">
      <div class="card"><div class="lbl">Clarity E4 Efficacy Rejects Null</div><div class="kpi teal">p = ${{h.clarity_apoe4_efficacy.p_value_reject_homogeneity.toFixed(4)}}</div><div>Cochran Q = ${{h.clarity_apoe4_efficacy.cochran_Q.toFixed(2)}}</div></div>
      <div class="card"><div class="lbl">Clarity ARIA-E Rejects Null</div><div class="kpi crimson">χ² = ${{h.clarity_apoe4_aria_e.chi2.toFixed(1)}}</div><div>p = ${{h.clarity_apoe4_aria_e.p_value_reject_homogeneity.toExponential(2)}}</div></div>
      <div class="card"><div class="lbl">TRAILBLAZER Implied High-Tau</div><div class="kpi indigo">${{h.trailblazer_tau_deconvolution.implied_high_tau_slowing_equal_weight_pct.toFixed(1)}}%</div><div>1.35× faster: ${{h.trailblazer_tau_deconvolution.implied_high_tau_slowing_1p35x_faster_pct.toFixed(1)}}%</div></div>
      <div class="card"><div class="lbl">Banked N for 56 pp S1 vs S5</div><div class="kpi">${{d.banked_sample_power.n_banked_80pct_power.contrast_56pp_S1_vs_S5.toLocaleString()}}</div><div>Clarity AD already has 1,734!</div></div>
    </div>
    <div class="card">
      <strong>Data-Forced LP Envelopes (95% CI across Tijms-constrained mixing matrices):</strong>
      <table><tr><th>Subtype</th><th>Efficacy [min, max]</th><th>Reg. Center</th><th>ARIA-E [min, max] (2.8× S5 only)</th></tr>${{eRows}}</table>
      <div class="note"><strong>Impossibility Finding:</strong> ${{lp.aria_impossibility_note}}</div>
    </div>`;
}}

function renderB4() {{
  const d = DATA.b4;
  const ap = d.sign_reversal_tests.Abeta_pos;
  const bl = d.negative_control_astrocyte_shielding.bright_and_large_top50.Abeta_pos;
  const vb = d.negative_control_astrocyte_shielding.very_bright_top25.Abeta_pos;
  const dc = d.slice_drift_and_decomposition;
  document.getElementById("panel-b4").innerHTML = `
    <div class="grid">
      <div class="card"><div class="lbl">Q4 Bright vs Q1 Dim (Aβ+)</div><div class="kpi crimson">+${{ap.q4_vs_q1_pp.toFixed(1)}} pp</div><div>p = ${{ap.fisher_q4_vs_q1_p.toExponential(2)}} (opposite of fading!)</div></div>
      <div class="card"><div class="lbl">2-h Brightening Within Slice</div><div class="kpi crimson">OR = ${{ap.cmh_within_slice_brightened.common_or.toFixed(2)}}</div><div>CMH p = ${{ap.cmh_within_slice_brightened.p.toExponential(2)}}</div></div>
      <div class="card"><div class="lbl">Astrocyte Rescue (Top 50%)</div><div class="kpi teal">−${{bl.reduction_pp.toFixed(1)}} pp</div><div>p = ${{bl.fisher_p.toExponential(2)}} (bright & large!)</div></div>
      <div class="card"><div class="lbl">Core Bright+Brightening Loss</div><div class="kpi indigo">${{dc.core_bright_and_brightening_loss_pct.toFixed(1)}}%</div><div>n = ${{dc.core_n}} Aβ+ spines</div></div>
    </div>
    <div class="card">
      <strong>Verdict:</strong> ${{d.verdicts.what_bypassed_wetlab}}
      <div class="note"><strong>Honest limit:</strong> ${{d.verdicts.honest_limit}} (Top-25% very bright rescue: −${{vb.reduction_pp.toFixed(1)}} pp, p=${{vb.fisher_p.toExponential(2)}}; slice ICC=${{dc.slice_icc_loss.toFixed(3)}}.)</div>
    </div>`;
}}

function renderB5() {{
  const d = DATA.b5;
  const cf = d.connectome_flicker_sim;
  const dl = d.real_dlbs_instability;
  const pw = d.scan_duration_power_theorem;
  const rois = cf.ad_tau_degradation.top5_sentinel_rois.map(r => `<tr><td><strong>${{r.label}}</strong></td><td>+${{r.delta_ac1_at_15pct_loss.toFixed(4)}}</td><td>${{r.degree_strength.toFixed(0)}}</td></tr>`).join("");
  document.getElementById("panel-b5").innerHTML = `
    <div class="grid">
      <div class="card"><div class="lbl">ENIGMA 68-ROI FC Match</div><div class="kpi teal">r = ${{cf.r_lyapunov_fc_vs_real_enigma.toFixed(3)}}</div><div>Optimal g = ${{cf.best_coupling_g.toFixed(2)}}</div></div>
      <div class="card"><div class="lbl">Sentinel AC(1) Amplification</div><div class="kpi indigo">×${{cf.ad_tau_degradation.sentinel_amplification_ratio.toFixed(2)}}</div><div>Top-5 ROIs vs whole-brain</div></div>
      <div class="card"><div class="lbl">Legacy 6-min TR=2.0s Power</div><div class="kpi crimson">N = ${{pw.legacy_6min_tr2_n_per_arm}}/arm</div><div>For 80% power</div></div>
      <div class="card"><div class="lbl">Fast 20-min TR=0.8s Power</div><div class="kpi teal">N = ${{pw.fast_20min_tr08_n_per_arm}}/arm</div><div>${{(pw.legacy_6min_tr2_n_per_arm/pw.fast_20min_tr08_n_per_arm).toFixed(1)}}× smaller cohort!</div></div>
    </div>
    <div class="card">
      <strong>Top-5 Pre-MCI Sentinel ROIs (AD-tau order, 15% degraded):</strong>
      <table><tr><th>ROI</th><th>Early ΔAC(1)</th><th>Structural Strength</th></tr>${{rois}}</table>
      <div class="note"><strong>Honest real DLBS nulls:</strong> ${{d.verdicts.real_dlbs_result}}</div>
    </div>`;
}}

makePanels();
renderB1(); renderB2(); renderB3(); renderB4(); renderB5();
</script>
</body>
</html>"""
    OUT_HTML.parent.mkdir(parents=True, exist_ok=True)
    OUT_HTML.write_text(html)
    print(f"Built {OUT_HTML} ({OUT_HTML.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
