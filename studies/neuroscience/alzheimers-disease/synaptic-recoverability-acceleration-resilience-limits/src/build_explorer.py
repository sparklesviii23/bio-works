"""Build zero-CDN offline interactive HTML explorer from finite results/*.json."""

from __future__ import annotations

import json
from pathlib import Path

from src.common import INTERACTIVE, read_json


def run() -> Path:
    inv = read_json("source_inventory.json")
    m1 = read_json("module1_flagship_acceleration.json")
    m2 = read_json("module2_irreversibility_synaptic.json")
    m3 = read_json("module3_resilience_failure_subtypes.json")
    m4 = read_json("module4_memory_and_synthesis.json")

    compact = {
        "m1": {
            "dlbs_cv": m1["dlbs_discovery_5fold_cv"],
            "oasis": m1["oasis2_zero_refit_external"],
            "noise": m1["noise_floor"]["modalities"],
            "verdict": m1["verdict"],
        },
        "m2": {
            "sv2a": m2["sv2a_braak_test"],
            "stages": m2["stage1_to_5_mc_recovery"]["stages"],
            "dims": m2["stage1_to_5_mc_recovery"]["dimensions"],
        },
        "m3": {
            "sys": m3["area3_resilience"]["gse118553_systems_donor_level"],
            "top_g": m3["area3_resilience"]["gse118553_top10_genes_asym_vs_ad"],
            "sea": m3["area3_resilience"]["sea_ad_pathology_confound_check"],
            "sub": m3["area6_patient_subtypes"]["dlbs_matched_mmse_ge27"],
            "fail": m3["area4_amyloid_failure"]["stage_mechanism_bounds"],
        },
        "m4": {
            "f_crit": m4["fano_erasure_curve"]["f_crit_erasure_threshold"],
            "clf": m4["four_state_classifier"],
            "table": m4["seven_area_synthesis_table"],
        },
        "inv": {
            "oasis_n": inv["oasis2_audit"]["n_unique_subjects"],
            "gse_n": inv["gse118553_audit"]["n_unique_donors"],
            "gse_g": inv["gse118553_audit"]["n_genes_found"],
        },
    }
    data_js = json.dumps(compact, allow_nan=False)

    html = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Synaptic Recoverability, Acceleration Holdout &amp; Resilience Explorer</title>
<style>
  :root {{ --navy:#14213d; --teal:#0f766e; --amber:#d97706; --crimson:#b91c1c; --slate:#475569; --bg:#f8fafc; --line:#e2e8f0; }}
  * {{ box-sizing:border-box; }}
  body {{ margin:0; font-family: system-ui, -apple-system, Segoe UI, sans-serif; background:var(--bg); color:#0f172a; line-height:1.48; }}
  header {{ background:var(--navy); color:#fff; padding:18px 24px; }}
  header h1 {{ margin:0 0 4px 0; font-size:1.22rem; }}
  header p {{ margin:0; font-size:0.84rem; color:#cbd5e1; }}
  .tabs {{ display:flex; flex-wrap:wrap; gap:8px; padding:12px 24px; background:#fff; border-bottom:1px solid var(--line); }}
  .tab {{ border:1px solid var(--line); background:#fff; color:var(--navy); padding:8px 13px; border-radius:6px; cursor:pointer; font-weight:600; font-size:0.84rem; }}
  .tab.active {{ background:var(--navy); color:#fff; border-color:var(--navy); }}
  main {{ max-width:1160px; margin:18px auto; padding:0 18px 36px; }}
  .panel {{ display:none; }}
  .panel.active {{ display:block; }}
  .grid {{ display:grid; grid-template-columns:repeat(auto-fit, minmax(300px, 1fr)); gap:14px; margin-bottom:14px; }}
  .card {{ background:#fff; border:1px solid var(--line); border-radius:8px; padding:14px 16px; margin-bottom:14px; }}
  .card h3 {{ margin:0 0 8px 0; font-size:0.95rem; color:var(--navy); }}
  .tag {{ display:inline-block; font-size:0.68rem; font-weight:700; padding:2px 6px; border-radius:4px; margin-right:5px; }}
  .t-obs {{ background:#dcfce7; color:#166534; }}
  .t-math {{ background:#e0e7ff; color:#3730a3; }}
  .t-sim {{ background:#fef3c7; color:#92400e; }}
  table {{ width:100%; border-collapse:collapse; font-size:0.81rem; margin-top:6px; }}
  th, td {{ padding:6px 8px; border-bottom:1px solid var(--line); text-align:left; }}
  th {{ color:var(--slate); background:#f8fafc; }}
  .num {{ text-align:right; font-variant-numeric:tabular-nums; }}
  .sub {{ font-size:0.80rem; color:var(--slate); }}
  svg {{ width:100%; height:auto; display:block; }}
  footer {{ max-width:1160px; margin:0 auto 24px; padding:0 18px; font-size:0.76rem; color:var(--slate); }}
</style>
</head>
<body>
<header>
  <h1>Synaptic Recoverability, Pre-Symptomatic Acceleration Holdout, Dementia Resistance &amp; Memory Erasure</h1>
  <p>Theoretical work, machine-verified &amp; public-data reanalysis — zero external CDNs, 100% offline. Not medical advice or clinical dosing guidance.</p>
</header>
<nav class="tabs">
  <button class="tab active" data-tab="p1">Area 5: Flagship Acceleration Holdout</button>
  <button class="tab" data-tab="p2">Areas 1–2: Irreversibility &amp; Synapses</button>
  <button class="tab" data-tab="p3">Areas 3, 4 &amp; 6: Resilience &amp; Subtypes</button>
  <button class="tab" data-tab="p4">Area 7: Memory &amp; 7-Area Table</button>
</nav>
<main>
  <section id="p1" class="panel active"></section>
  <section id="p2" class="panel"></section>
  <section id="p3" class="panel"></section>
  <section id="p4" class="panel"></section>
</main>
<footer>Machine verification checks that mathematical bounds follow logically from stated assumptions; it does not verify that those assumptions hold in living biology.</footer>
<script>
const D = {data_js};
document.querySelectorAll('.tab').forEach(b => b.addEventListener('click', () => {{
  document.querySelectorAll('.tab').forEach(x => x.classList.remove('active'));
  document.querySelectorAll('.panel').forEach(x => x.classList.remove('active'));
  b.classList.add('active');
  document.getElementById(b.dataset.tab).classList.add('active');
}}));

function svgBars(items, maxV=1.0, signed=false) {{
  const W=460, H=190, pL=44, pB=32, pT=18, pR=12;
  const minV = signed ? -maxV : 0, span = maxV - minV;
  const y0 = pT + (maxV / span) * (H - pT - pB);
  const gap = (W - pL - pR) / items.length, bw = gap * 0.62;
  let s = `<svg viewBox="0 0 ${{W}} ${{H}}" xmlns="http://www.w3.org/2000/svg">`;
  s += `<line x1="${{pL}}" y1="${{y0}}" x2="${{W-pR}}" y2="${{y0}}" stroke="#64748b" stroke-width="1"/>`;
  items.forEach((it, idx) => {{
    const x = pL + idx * gap + (gap - bw) / 2;
    const yv = pT + ((maxV - it.v) / span) * (H - pT - pB);
    const top = Math.min(y0, yv), h = Math.max(1, Math.abs(y0 - yv));
    s += `<rect x="${{x.toFixed(1)}}" y="${{top.toFixed(1)}}" width="${{bw.toFixed(1)}}" height="${{h.toFixed(1)}}" fill="${{it.c}}" rx="2"/>`;
    s += `<text x="${{(x+bw/2).toFixed(1)}}" y="${{(it.v>=0?top-4:top+h+11).toFixed(1)}}" font-size="10" text-anchor="middle" fill="#0f172a">${{it.txt||it.v.toFixed(2)}}</text>`;
    s += `<text x="${{(x+bw/2).toFixed(1)}}" y="${{H-10}}" font-size="9.5" text-anchor="middle" fill="#334155">${{it.lbl}}</text>`;
  }});
  return s + '</svg>';
}}

// P1
(() => {{
  const o = D.m1.oasis, c = D.m1.dlbs_cv;
  const bO = svgBars([
    {{lbl:'M0 static', v:o.metrics.M0_static.auroc, c:'#64748b', txt:o.metrics.M0_static.auroc.toFixed(3)}},
    {{lbl:'M1 +vel', v:o.metrics.M1_velocity.auroc, c:'#d97706', txt:o.metrics.M1_velocity.auroc.toFixed(3)}},
    {{lbl:'M2 +accel', v:o.metrics.M2_nonlinear_accel.auroc, c:'#0f766e', txt:o.metrics.M2_nonlinear_accel.auroc.toFixed(3)}},
  ], 1.0);
  const nRows = D.m1.noise.map(r => `<tr><td><b>${{r.name}}</b></td><td class="num">${{r.sigma_eps}}</td><td class="num">${{r.sigma_v_per_yr}}</td><td class="num">${{r.delta_t_crit_yr_snr1.toFixed(2)}} yr</td></tr>`).join('');
  document.getElementById('p1').innerHTML = `
    <div class="grid">
      <div class="card"><span class="tag t-obs">OBSERVED DATA</span><h3>OASIS-2 Zero-Refit External AUROC (n=${{o.n_oasis2_eval_subjects}}, ev=${{o.n_oasis2_progressors}})</h3>${{bO}}<p class="sub">Verdict: <b>${{D.m1.verdict}}</b>. Frozen strictly on DLBS Waves 1→2→3 before reading OASIS-2.</p></div>
      <div class="card"><span class="tag t-math">CONDITIONAL MATH</span><h3>Analytical Velocity Noise Floor (Δt_crit = √2 σ_ε / σ_v)</h3>
        <table><thead><tr><th>Modality</th><th class="num">σ_ε</th><th class="num">σ_v/yr</th><th class="num">Δt_crit</th></tr></thead><tbody>${{nRows}}</tbody></table>
      </div>
    </div>`;
}})();

// P2
(() => {{
  const sRows = Object.entries(D.m2.stages).map(([k, v]) => `<tr><td><b>${{k.replace(/_/g,' ')}}</b></td><td class="num">${{v.dimensions_median.AMPA_resp.toFixed(2)}}</td><td class="num">${{v.dimensions_median.P_rel.toFixed(2)}}</td><td class="num">${{v.dimensions_median.ATP_ATP11.toFixed(2)}}</td><td class="num">${{v.dimensions_median.LTP_plasticity.toFixed(2)}}</td><td class="num">${{v.dimensions_median.Partner_corr.toFixed(2)}}</td></tr>`).join('');
  document.getElementById('p2').innerHTML = `
    <div class="card"><span class="tag t-sim">EXPLORATORY SIMULATION</span><h3>5-Dimension Post-Rescue Recovery Across Stages 1–5 (500 ±35% Draws)</h3>
      <table><thead><tr><th>Stage</th><th class="num">AMPA</th><th class="num">P_rel</th><th class="num">ATP</th><th class="num">LTP</th><th class="num">Partner r</th></tr></thead><tbody>${{sRows}}</tbody></table>
      <p class="sub">Original functional partner correlation declines steepest once structural damage reaches Stage 4.</p>
    </div>
    <div class="card"><span class="tag t-obs">OBSERVED DATA</span><h3>Human Longitudinal SV2A PET vs Tau Braak 1–6 (PMC11848342)</h3>
      <p class="sub">Braak 1–2 tau 2-yr change: <b>-8% (p=0.70, plateau)</b> vs Braak 3–6: <b>+9% to +16% (p ≤ 0.001)</b>. Yet SV2A drops significantly across <b>all Braak 1–6 (p ≤ 0.005)</b>, linked to baseline Braak 1/2 tau (r_s = -0.51 / -0.52).</p>
    </div>`;
}})();

// P3
(() => {{
  const maxD = Math.max(...Object.values(D.m3.sys).map(v => Math.abs(v.d_asym_vs_ad_ctx)), 0.4) * 1.25;
  const sBar = svgBars(Object.entries(D.m3.sys).map(([k, v]) => ({{
    lbl: k.split('_')[0], v: v.d_asym_vs_ad_ctx, c: v.d_asym_vs_ad_ctx >= 0 ? '#0f766e' : '#b91c1c'
  }})), maxD, true);
  const gRows = D.m3.top_g.map(g => `<tr><td><b>${{g.gene}}</b></td><td>${{g.system}}</td><td class="num">${{g.d_asym_vs_ad.toFixed(2)}}</td><td class="num">${{g.p_asym_vs_ad.toExponential(2)}}</td></tr>`).join('');
  document.getElementById('p3').innerHTML = `
    <div class="grid">
      <div class="card"><span class="tag t-obs">OBSERVED DATA</span><h3>GSE118553 6-System Donor-Level AsymAD vs AD (n=${{D.inv.gse_n}} donors)</h3>${{sBar}}</div>
      <div class="card"><span class="tag t-obs">OBSERVED DATA</span><h3>Top Divergent Genes (AsymAD vs AD, Cortex Donor Mean)</h3>
        <table><thead><tr><th>Gene</th><th>System</th><th class="num">d</th><th class="num">p</th></tr></thead><tbody>${{gRows}}</tbody></table>
      </div>
    </div>
    <div class="card"><span class="tag t-obs">OBSERVED DATA</span><h3>SEA-AD High-ADNC Pathology Confound &amp; DLBS Matched-Cognition Subtypes</h3>
      <p class="sub">High-ADNC No-Dementia (n=${{D.m3.sea.n_high_no_dementia}}) vs Dementia (n=${{D.m3.sea.n_high_dementia}}): continuous pTau d = <b>${{D.m3.sea.d_ptau.toFixed(2)}}</b> (p = ${{D.m3.sea.p_ptau.toExponential(2)}}). DLBS MMSE ≥ 27 discrete subtypes R² = <b>${{D.m3.sub.r2_discrete_subtypes.toFixed(3)}}</b> vs 1D severity rival R² = <b>${{D.m3.sub.r2_1d_continuous_severity_rival.toFixed(3)}}</b>.</p>
    </div>`;
}})();

// P4
(() => {{
  const rows = D.m4.table.map(r => `<tr><td><b>${{r.area}}</b></td><td>${{r.tag}}</td><td>${{r.status}}</td></tr>`).join('');
  document.getElementById('p4').innerHTML = `
    <div class="card"><span class="tag t-math">CONDITIONAL MATH</span><h3>Fano–Shannon Erasure Limit &amp; 3-Observable Classifier</h3>
      <p class="sub">Redundancy r = 3 critical erasure threshold: <b>f_crit = ${{D.m4.f_crit.toFixed(3)}}</b>. Synthetic 4-way accuracy (500 ±35% draws): <b>${{(100*D.m4.clf.overall_4way_accuracy).toFixed(1)}}%</b>.</p>
    </div>
    <div class="card"><h3>Unified 7-Area Recoverability &amp; Irreversibility Table</h3>
      <table><thead><tr><th>Area</th><th>Epistemic Tag</th><th>Status / Finding</th></tr></thead><tbody>${{rows}}</tbody></table>
    </div>`;
}})();
</script>
</body>
</html>
"""
    INTERACTIVE.mkdir(parents=True, exist_ok=True)
    out = INTERACTIVE / "recoverability_acceleration_lab.html"
    out.write_text(html)
    print(f"  [HTML] Wrote {out.name} ({out.stat().st_size:,} bytes, zero CDNs)")
    return out


if __name__ == "__main__":
    run()
