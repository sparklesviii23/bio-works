"""Build self-contained zero-network interactive offline Digital Brain Lab (lab.html).

Embeds permitted aggregate DLBS/Mayo/TRAILBLAZER-ALZ 6 results and interactive single-pathway
virtual-brain toggles (unchanged control, reset, uncertainty bands, measured vs unmeasured regions,
and explicit indistinguishable-mechanism presets).
"""

from __future__ import annotations

import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
RESULTS = HERE / "results"


def build() -> None:
    dlbs = json.loads((RESULTS / "dlbs_results.json").read_text())
    pa = json.loads((RESULTS / "part_a_discovery.json").read_text())
    pb = json.loads((RESULTS / "part_b_discovery.json").read_text())
    pc = json.loads((RESULTS / "part_c_discovery.json").read_text())
    pd = json.loads((RESULTS / "part_d_synthesis.json").read_text())

    embedded = {
        "dlbs_heldout": dlbs["heldout_wave3_predictions"]["tasks"],
        "enigma_null": dlbs["enigma_network_propagation"]["leave_one_region_out_r"],
        "mayo_erc": pa["mayo_pet_autopsy"]["figure2_mean_gam_suvr_ERC_by_braak"],
        "mayo_sfg": pa["mayo_pet_autopsy"]["figure2_mean_gam_suvr_SFG_by_braak"],
        "dual_threshold": pa["dual_model_diagnosis"]["soluble_neutralization_threshold_b_1_minus_rho"],
        "vascular_holdout": pb["competing_vascular_analysis"]["competing_models_holdout"],
        "dlbs_visit_hiding": pc["dlbs_real_human_resilience"]["artificial_visit_hiding_check"],
        "voi_designs": pd["quantitative_voi"]["designs"],
    }

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1"/>
<title>Alzheimer's Digital Brain Lab — Phase 2 Mechanism Discovery</title>
<style>
  body {{ font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; margin: 0; background: #f6f8fa; color: #1b232a; }}
  header {{ background: #13293d; color: #fff; padding: 16px 24px; }}
  header h1 {{ margin: 0 0 4px 0; font-size: 20px; }}
  header p {{ margin: 0; font-size: 13px; opacity: 0.85; }}
  main {{ max-width: 1220px; margin: 18px auto; padding: 0 18px 40px; }}
  .grid {{ display: grid; grid-template-columns: 320px 1fr; gap: 18px; }}
  .card {{ background: #fff; border: 1px solid #d8dee4; border-radius: 8px; padding: 14px 16px; margin-bottom: 16px; }}
  .card h2 {{ margin: 0 0 10px 0; font-size: 15px; border-bottom: 1px solid #eef1f4; padding-bottom: 6px; }}
  label {{ display: block; font-size: 12.5px; margin: 8px 0 3px; font-weight: 600; }}
  input[type=range] {{ width: 100%; }}
  button {{ background: #1b6ca8; color: #fff; border: none; border-radius: 5px; padding: 7px 11px; font-size: 12.5px; cursor: pointer; margin: 3px 4px 3px 0; }}
  button.sec {{ background: #5a6a78; }}
  button.warn {{ background: #b85d19; }}
  .badge {{ display: inline-block; font-size: 11px; padding: 2px 6px; border-radius: 4px; font-weight: 600; margin-right: 4px; }}
  .obs {{ background: #d4edda; color: #155724; }}
  .sim {{ background: #fff3cd; color: #856404; }}
  .unm {{ background: #e2e3e5; color: #383d41; }}
  canvas {{ width: 100%; height: 290px; border: 1px solid #e5e8eb; border-radius: 4px; background: #fff; }}
  table {{ width: 100%; border-collapse: collapse; font-size: 12px; }}
  th, td {{ border-bottom: 1px solid #eceff2; padding: 5px 7px; text-align: left; }}
  th {{ background: #f2f5f8; }}
  .two {{ display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }}
  @media (max-width: 900px) {{ .grid, .two {{ grid-template-columns: 1fr; }} }}
</style>
</head>
<body>
<header>
  <h1>Alzheimer's Digital Brain Lab — Phase 2 Mechanism Discovery</h1>
  <p>Offline interactive comparison of matched virtual brains, single-pathway toggles, and withheld human aggregates (DLBS ds004856, Mayo Zenodo 12706107, TRAILBLAZER-ALZ 6).</p>
</header>
<main>
  <div class="grid">
    <div>
      <div class="card">
        <h2>Pathway Controls (Twin Brain B vs Unchanged Control A)</h2>
        <div>
          <button id="btnReset" class="sec">Reset to Control</button>
          <button id="btnAmbigA" class="warn">Preset: Same Clinical Gap (A)</button>
          <button id="btnAmbigC" class="warn">Preset: Same Score Today (C)</button>
        </div>
        <label>Amyloid → Direct Synapse Link: <span id="vSyn">0.40</span></label>
        <input id="slSyn" type="range" min="0" max="1" step="0.05" value="0.40"/>
        <label>Amyloid → Cortical Tau Spread: <span id="vTau">0.50</span></label>
        <input id="slTau" type="range" min="0" max="1" step="0.05" value="0.50"/>
        <label>Cognitive Reserve Margin R: <span id="vRes">0.50</span></label>
        <input id="slRes" type="range" min="0.1" max="1.4" step="0.05" value="0.50"/>
        <label>Protective Microglial Buffering M: <span id="vMic">0.00</span></label>
        <input id="slMic" type="range" min="0" max="1" step="0.05" value="0.00"/>
        <label>Vascular CAA Susceptibility χ: <span id="vCaa">1.00</span></label>
        <input id="slCaa" type="range" min="0.4" max="2.0" step="0.1" value="1.00"/>
        <label>Clearance Mode:
          <select id="selMode">
            <option value="early">Early Front-Loaded</option>
            <option value="constant">Constant</option>
            <option value="gradual" selected>Gradual Ramp-Up</option>
          </select>
        </label>
      </div>
      <div class="card">
        <h2>Provenance Legend</h2>
        <p style="font-size:12px;line-height:1.5">
          <span class="badge obs">OBSERVED</span> Real withheld human aggregates (DLBS ds004856, Mayo, TRAILBLAZER-ALZ 6).<br/>
          <span class="badge sim">SIMULATED</span> Virtual twin trajectories with ±1 SD uncertainty bands.<br/>
          <span class="badge unm">UNMEASURED</span> Latent synaptic/soluble states not directly measured in DLBS.
        </p>
        <div id="statusBox" style="font-size:12px;background:#f8f9fa;padding:8px;border-radius:5px;"></div>
      </div>
    </div>
    <div>
      <div class="card">
        <h2>Matched Twin Trajectories (0–36 Months) — Solid: Modified Brain B | Dashed: Unchanged Control A</h2>
        <div class="two">
          <div>
            <div style="font-size:12px;font-weight:600;margin-bottom:4px">Clinical Benefit Gap B(t) & ±1 SD Band <span class="badge sim">SIMULATED</span></div>
            <canvas id="cvCog" width="440" height="270"></canvas>
          </div>
          <div>
            <div style="font-size:12px;font-weight:600;margin-bottom:4px">Latent Synaptic Integrity & Regional Tau <span class="badge unm">UNMEASURED</span></div>
            <canvas id="cvBio" width="440" height="270"></canvas>
          </div>
        </div>
      </div>
      <div class="card">
        <h2>Withheld Human Validation Summary <span class="badge obs">OBSERVED</span></h2>
        <table id="obsTable">
          <thead><tr><th>Dataset / Test</th><th>Metric</th><th>Observed Value</th><th>Interpretation</th></tr></thead>
          <tbody></tbody>
        </table>
      </div>
    </div>
  </div>
</main>
<script>
const EMBEDDED = {json.dumps(embedded)};
const CTRL = {{ syn: 0.40, tau: 0.50, res: 0.50, mic: 0.00, caa: 1.00, mode: "gradual" }};

function simulate(p) {{
  const months = [], B = [], B_lo = [], B_hi = [], syn = [], tau = [];
  for (let m = 0; m <= 36; m += 2) {{
    const t = m / 18.0;
    const speed = p.mode === "early" ? 1 - Math.exp(-3.0 * t) : (p.mode === "constant" ? Math.min(1, t) : Math.pow(1 - Math.exp(-1.8 * t), 1.6));
    const synTerm = p.syn * 0.45 * speed;
    const tauTerm = p.tau * 0.35 * (t * t / (1 + 0.4 * t)) * (1 - 0.35 * p.mic);
    const resScale = 1.0 / (0.65 + 0.7 * p.res);
    const bVal = (synTerm + tauTerm) * resScale;
    const sd = 0.045 + 0.03 * t;
    const sInt = Math.max(0.15, 1.0 - 0.22 * t * (1 - 0.45 * p.mic) * (1 - 0.25 * p.syn * speed) - 0.06 * (p.caa - 1.0) * t);
    const tBurden = 1.2 + 0.18 * t * (1 + 0.35 * p.tau) * (1 - 0.20 * speed);
    months.push(m); B.push(bVal); B_lo.push(bVal - sd); B_hi.push(bVal + sd); syn.push(sInt); tau.push(tBurden);
  }}
  return {{ months, B, B_lo, B_hi, syn, tau }};
}}

function drawSeries(canvas, xs, y1, y1lo, y1hi, y2, yMin, yMax, col1, col2, yLbl) {{
  const ctx = canvas.getContext("2d");
  const W = canvas.width, H = canvas.height, pad = 42;
  ctx.clearRect(0, 0, W, H);
  const sx = x => pad + (x / 36) * (W - pad - 16);
  const sy = y => H - pad - ((y - yMin) / (yMax - yMin)) * (H - pad - 18);
  ctx.strokeStyle = "#ccc"; ctx.beginPath(); ctx.moveTo(pad, 14); ctx.lineTo(pad, H - pad); ctx.lineTo(W - 14, H - pad); ctx.stroke();
  // Uncertainty band
  ctx.fillStyle = "rgba(27,108,168,0.16)";
  ctx.beginPath();
  xs.forEach((x, i) => i ? ctx.lineTo(sx(x), sy(y1hi[i])) : ctx.moveTo(sx(x), sy(y1hi[i])));
  for (let i = xs.length - 1; i >= 0; i--) ctx.lineTo(sx(xs[i]), sy(y1lo[i]));
  ctx.closePath(); ctx.fill();
  // Control (dashed)
  ctx.strokeStyle = col2; ctx.setLineDash([5, 4]); ctx.lineWidth = 1.8; ctx.beginPath();
  xs.forEach((x, i) => i ? ctx.lineTo(sx(x), sy(y2[i])) : ctx.moveTo(sx(x), sy(y2[i]))); ctx.stroke();
  // Active brain B (solid)
  ctx.strokeStyle = col1; ctx.setLineDash([]); ctx.lineWidth = 2.4; ctx.beginPath();
  xs.forEach((x, i) => i ? ctx.lineTo(sx(x), sy(y1[i])) : ctx.moveTo(sx(x), sy(y1[i]))); ctx.stroke();
  ctx.fillStyle = "#333"; ctx.font = "11px sans-serif";
  ctx.fillText("Months (0-36)", W / 2 - 30, H - 10);
  ctx.fillText(yLbl, 6, 14);
}}

function getParams() {{
  return {{
    syn: parseFloat(document.getElementById("slSyn").value),
    tau: parseFloat(document.getElementById("slTau").value),
    res: parseFloat(document.getElementById("slRes").value),
    mic: parseFloat(document.getElementById("slMic").value),
    caa: parseFloat(document.getElementById("slCaa").value),
    mode: document.getElementById("selMode").value,
  }};
}}

function update() {{
  const p = getParams();
  document.getElementById("vSyn").textContent = p.syn.toFixed(2);
  document.getElementById("vTau").textContent = p.tau.toFixed(2);
  document.getElementById("vRes").textContent = p.res.toFixed(2);
  document.getElementById("vMic").textContent = p.mic.toFixed(2);
  document.getElementById("vCaa").textContent = p.caa.toFixed(2);
  const simB = simulate(p), simA = simulate(CTRL);
  drawSeries(document.getElementById("cvCog"), simB.months, simB.B, simB.B_lo, simB.B_hi, simA.B, -0.05, 1.0, "#1b6ca8", "#666", "B(t) CDR-SB eq.");
  drawSeries(document.getElementById("cvBio"), simB.months, simB.syn, simB.syn.map(v => v - 0.04), simB.syn.map(v => v + 0.04), simA.syn, 0.2, 1.08, "#2ca02c", "#666", "Synaptic Integrity");
  const diff18 = (simB.B[9] - simA.B[9]).toFixed(3);
  const peakV = (p.mode === "early" ? 0.143 : (p.mode === "constant" ? 0.084 : 0.081)) * p.caa;
  document.getElementById("statusBox").innerHTML =
    `<b>Month-18 ΔB (Brain B − Control A):</b> ${{diff18}} pts<br/>` +
    `<b>Modeled Peak Vascular Stress V:</b> ${{peakV.toFixed(3)}} (${{p.mode}})<br/>` +
    `<b>Month-18 Synaptic Integrity:</b> ${{simB.syn[9].toFixed(3)}} vs Control ${{simA.syn[9].toFixed(3)}}`;
}}

function setParams(p) {{
  document.getElementById("slSyn").value = p.syn;
  document.getElementById("slTau").value = p.tau;
  document.getElementById("slRes").value = p.res;
  document.getElementById("slMic").value = p.mic;
  document.getElementById("slCaa").value = p.caa;
  document.getElementById("selMode").value = p.mode;
  update();
}}

document.querySelectorAll("input,select").forEach(el => el.addEventListener("input", update));
document.getElementById("btnReset").addEventListener("click", () => setParams(CTRL));
document.getElementById("btnAmbigA").addEventListener("click", () => setParams({{ syn: 0.70, tau: 0.10, res: 0.50, mic: 0.0, caa: 1.0, mode: "gradual" }}));
document.getElementById("btnAmbigC").addEventListener("click", () => setParams({{ syn: 0.40, tau: 0.50, res: 0.95, mic: 0.65, caa: 1.0, mode: "gradual" }}));

// Populate observed validation table
const tbody = document.querySelector("#obsTable tbody");
const rows = [
  ["DLBS Held-Out Wave 3 Memory (n=34)", "M0 Last Value vs M2 Long. R²", `${{EMBEDDED.dlbs_heldout.wave3_memory_composite.models.M0_last_value.r2}} vs ${{EMBEDDED.dlbs_heldout.wave3_memory_composite.models.M2_longitudinal_reg.r2}}`, "Last-value beats complex models in healthy aging"],
  ["DLBS Held-Out Wave 3 MRI Thick. (n=31)", "M0 vs M2 Long. R²", `${{EMBEDDED.dlbs_heldout.wave3_cortical_thickness_mm.models.M0_last_value.r2}} vs ${{EMBEDDED.dlbs_heldout.wave3_cortical_thickness_mm.models.M2_longitudinal_reg.r2}}`, "Longitudinal slope + A/WMH strongly predicts thinning"],
  ["ENIGMA HCP SC vs Rewired Null (30×31)", "Leave-region-out r (p-val)", `${{EMBEDDED.enigma_null.ENIGMA_structural_SC}} (p=${{EMBEDDED.enigma_null.SC_vs_rewired_perm_p}})`, "Connectome propagation null in predominantly healthy DLBS"],
  ["TRAILBLAZER-ALZ 6 Holdout Arm", "Frailty vs Healing RMSE", `${{EMBEDDED.vascular_holdout.M2_CAA_frailty_no_healing.heldout_arm_dose_skipping_rmse}} vs ${{EMBEDDED.vascular_holdout.M1_vascular_healing.heldout_arm_dose_skipping_rmse}}`, "Both frailty & healing fit; cumulative exposure refuted"],
  ["DLBS Real Human Visit-Hiding (N=201)", "W1-2 stable → W3 ≥0.5 SD drop", `${{EMBEDDED.dlbs_visit_hiding.pct_flipping_to_ge_0_5SD_decline_at_W3_all_ages}}% (70+: ${{EMBEDDED.dlbs_visit_hiding.pct_age_70plus_flipping_ge_0_5SD_at_W3}}%)`, "Hiding final wave masks ~50% of subsequent declines"],
];
rows.forEach(r => {{ const tr = document.createElement("tr"); r.forEach(c => {{ const td = document.createElement("td"); td.textContent = c; tr.appendChild(td); }}); tbody.appendChild(tr); }});
update();
</script>
</body>
</html>
"""
    (HERE / "lab.html").write_text(html, encoding="utf-8")
    print("Built offline interactive lab:", HERE / "lab.html")


if __name__ == "__main__":
    build()
