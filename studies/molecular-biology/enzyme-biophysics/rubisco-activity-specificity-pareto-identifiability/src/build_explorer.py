#!/usr/bin/env python3
"""Build 100% offline interactive HTML explorer (zero external CDN or HTTP URLs).

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"
OUT = ROOT / "interactive" / "explorer.html"
OUT.parent.mkdir(parents=True, exist_ok=True)


def main() -> None:
    m1 = json.loads((RESULTS / "module1_symbolic_theorems.json").read_text(encoding="utf-8"))
    m2 = json.loads((RESULTS / "module2_global_kinetics_pareto.json").read_text(encoding="utf-8"))
    m3 = json.loads((RESULTS / "module3_kie_cabp_thermodynamics.json").read_text(encoding="utf-8"))
    m4 = json.loads((RESULTS / "module4_pdb_active_site_electrostatics.json").read_text(encoding="utf-8"))
    m5 = json.loads((RESULTS / "module5_mutational_escape_and_design.json").read_text(encoding="utf-8"))

    payload = {
        "m1_prets": m1["theorem_3_multipole_electrostatics"]["preTS_summary"],
        "pareto_nd": m2["pareto_nondominated_species"],
        "benchmarks": m2["benchmarks"],
        "m2_fit": m2["models_species_level"],
        "q95": m2["quantile_frontiers_species_level"]["q95"],
        "gws": m2["post2019_GWS1B_check"],
        "kie": m3["in_vitro_13C_KIE"]["species_table"],
        "cabp": {
            "ddG_CABP": m3["CABP_release_LFER"]["ddG_CABP_kJ_mol"],
            "alpha": m3["CABP_release_LFER"]["empirical_alpha_S_over_CABP"],
            "beta": m3["CABP_release_LFER"]["empirical_beta_kcat_over_CABP"],
            "gamma": m3["CABP_release_LFER"]["implied_gamma_beta_over_alpha"],
        },
        "pdb_rows": m4["per_structure_summary"],
        "mut_quads": m5["mutants_dataset_s4"]["quadrant_counts"],
        "second_shell": {
            pdb: info["top10_orthogonal_sites"][:6]
            for pdb, info in m5["second_shell_mc_ranking"].items()
        },
    }
    blob = json.dumps(payload)

    html = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Rubisco Activity–Specificity Pareto Explorer</title>
<style>
  :root {{ --bg:#0b1220; --card:#131c2e; --ink:#e5edf7; --mut:#94a3b8; --acc:#38bdf8; --ok:#22c55e; --warn:#f59e0b; --bad:#ef4444; }}
  * {{ box-sizing:border-box; }}
  body {{ margin:0; font-family:system-ui,-apple-system,sans-serif; background:var(--bg); color:var(--ink); padding:22px; line-height:1.45; }}
  h1 {{ margin:0 0 4px; font-size:22px; }}
  .sub {{ color:var(--mut); font-size:13px; margin-bottom:18px; }}
  .grid {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(320px,1fr)); gap:16px; }}
  .card {{ background:var(--card); border:1px solid #24324d; border-radius:12px; padding:16px; }}
  .kpi {{ display:grid; grid-template-columns:repeat(4,1fr); gap:10px; margin-bottom:16px; }}
  .kbox {{ background:#0f172a; border:1px solid #24324d; border-radius:10px; padding:12px; }}
  .kval {{ font-size:20px; font-weight:700; color:var(--acc); }}
  .klbl {{ font-size:11px; color:var(--mut); }}
  label {{ font-size:12px; color:var(--mut); display:flex; justify-content:space-between; margin-top:8px; }}
  input[type=range] {{ width:100%; accent-color:var(--acc); }}
  table {{ width:100%; border-collapse:collapse; font-size:12px; }}
  th,td {{ padding:6px 8px; border-bottom:1px solid #1e293b; text-align:left; }}
  th {{ color:var(--mut); font-weight:600; }}
  svg {{ width:100%; height:auto; background:#0f172a; border-radius:8px; }}
  .pill {{ display:inline-block; padding:2px 8px; border-radius:99px; font-size:11px; background:#1e293b; color:var(--ok); }}
  .note {{ font-size:11px; color:var(--mut); margin-top:18px; }}
  @media (max-width:720px) {{ .kpi {{ grid-template-columns:repeat(2,1fr); }} }}
</style>
</head>
<body>
<h1>Rubisco Activity–Specificity Pareto &amp; Electrostatic Explorer</h1>
<div class="sub">Author: Pomirleanu Vlad-Andrei · Offline interactive viewer (zero external requests) · Theoretical work, machine-verified</div>

<div class="kpi">
  <div class="kbox"><div class="kval" id="k-sp">—</div><div class="klbl">WT Species Audited</div></div>
  <div class="kbox"><div class="kval" id="k-daic">—</div><div class="klbl">Thm. 2 ΔAIC vs Savir</div></div>
  <div class="kbox"><div class="kval" id="k-gap">—</div><div class="klbl">q95 Gap at S=238 (kJ/mol)</div></div>
  <div class="kbox"><div class="kval" id="k-pdb">—</div><div class="klbl">WT CABP Assemblies</div></div>
</div>

<div class="grid">
  <div class="card">
    <h3 style="margin:0 0 8px">Theorem 2 Interactive Pareto Frontier</h3>
    <svg id="pareto-svg" viewBox="0 0 520 310"></svg>
    <label>Enolization ceiling k<sub>ceil</sub> (s⁻¹) <span id="v-kceil"></span></label>
    <input id="s-kceil" type="range" min="3" max="30" step="0.5" value="8.0">
    <label>Transition knee S* <span id="v-sstar"></span></label>
    <input id="s-sstar" type="range" min="20" max="260" step="5" value="114">
    <label>Coupling ratio γ = β/α <span id="v-gamma"></span></label>
    <input id="s-gamma" type="range" min="0" max="2.5" step="0.05" value="1.15">
    <div style="margin-top:8px;font-size:12px" id="sim-readout"></div>
  </div>

  <div class="card">
    <h3 style="margin:0 0 8px">Biological-Assembly Active-Site Electrostatics</h3>
    <div style="max-height:360px;overflow:auto">
      <table id="pdb-table">
        <thead><tr><th>PDB</th><th>Form</th><th>|E|</th><th>E∥<sub>COO</sub></th><th>d(Mg–O)</th><th>S<sub>C/O</sub></th></tr></thead>
        <tbody></tbody>
      </table>
    </div>
  </div>

  <div class="card">
    <h3 style="margin:0 0 8px">Top Orthogonal Second-Shell Design Sites</h3>
    <label>Scaffold
      <select id="sel-pdb" style="background:#0f172a;color:#e5edf7;border:1px solid #334155;border-radius:6px;padding:2px 6px">
        <option value="5C2G">5C2G (GWS1B, Form II)</option>
        <option value="8RUC">8RUC (Spinach, Form IB)</option>
        <option value="8BDB">8BDB (G. monilis, Form ID)</option>
        <option value="1BWV">1BWV (G. partita, Form ID)</option>
      </select>
    </label>
    <table id="ss-table" style="margin-top:10px">
      <thead><tr><th>Residue</th><th>Dist (Å)</th><th>Score</th><th>Sign</th><th>Top-15</th></tr></thead>
      <tbody></tbody>
    </table>
  </div>

  <div class="card">
    <h3 style="margin:0 0 8px">Purified In Vitro ¹³C KIE &amp; Mutant Quadrants</h3>
    <table id="kie-table">
      <thead><tr><th>Species</th><th>S<sub>C/O</sub></th><th>k<sub>cat</sub></th><th>Δ¹³C (‰)</th></tr></thead>
      <tbody></tbody>
    </table>
    <div style="margin-top:12px;font-size:12px" id="mut-box"></div>
  </div>
</div>

<div class="note">Verification Statement &amp; Scope: Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. This work represents theoretical modeling and public-data reanalysis, not experimental engineering validation, medical advice, or clinical guidance.</div>

<script>
const D = {blob};
document.getElementById('k-sp').textContent = D.m2_fit.n;
document.getElementById('k-daic').textContent = D.m2_fit.M2_theorem2_saturating.delta_aic_vs_M1.toFixed(1);
document.getElementById('k-gap').textContent = '+' + D.q95.linear_powerlaw.ddG_excess_kJ_mol.toFixed(2) + ' to +' + D.q95.theorem2_saturating.ddG_excess_kJ_mol.toFixed(2);
document.getElementById('k-pdb').textContent = D.pdb_rows.length;

function drawPareto() {{
  const kc = parseFloat(document.getElementById('s-kceil').value);
  const ss = parseFloat(document.getElementById('s-sstar').value);
  const g = parseFloat(document.getElementById('s-gamma').value);
  document.getElementById('v-kceil').textContent = kc.toFixed(1);
  document.getElementById('v-sstar').textContent = ss.toFixed(0);
  document.getElementById('v-gamma').textContent = g.toFixed(2);

  const svg = document.getElementById('pareto-svg');
  const W=520, H=310, ml=48, mr=16, mt=16, mb=34;
  const xMin=Math.log10(1), xMax=Math.log10(350);
  const yMin=Math.log10(0.4), yMax=Math.log10(38);
  const sx = s => ml + (Math.log10(s)-xMin)/(xMax-xMin)*(W-ml-mr);
  const sy = k => H-mb - (Math.log10(k)-yMin)/(yMax-yMin)*(H-mt-mb);

  let out = '';
  [1,3,10,30,100,300].forEach(t => {{
    const x=sx(t);
    out += `<line x1="${{x}}" y1="${{mt}}" x2="${{x}}" y2="${{H-mb}}" stroke="#1e293b"/>`;
    out += `<text x="${{x}}" y="${{H-mb+15}}" fill="#94a3b8" font-size="10" text-anchor="middle">${{t}}</text>`;
  }});
  [0.5,1,2,4,10,25].forEach(t => {{
    const y=sy(t);
    out += `<line x1="${{ml}}" y1="${{y}}" x2="${{W-mr}}" y2="${{y}}" stroke="#1e293b"/>`;
    out += `<text x="${{ml-6}}" y="${{y+3}}" fill="#94a3b8" font-size="10" text-anchor="end">${{t}}</text>`;
  }});
  out += `<text x="${{W/2}}" y="${{H-5}}" fill="#94a3b8" font-size="11" text-anchor="middle">Specificity S (log scale)</text>`;
  out += `<text x="13" y="${{H/2}}" fill="#94a3b8" font-size="11" text-anchor="middle" transform="rotate(-90 13 ${{H/2}})">kcat,C (s⁻¹)</text>`;

  // Curve
  let pts = [];
  for (let i=0;i<=120;i++) {{
    const s = Math.pow(10, xMin + (xMax-xMin)*i/120);
    const k = kc / (1 + Math.pow(s/ss, g));
    if (k >= 0.4 && k <= 38) pts.push(`${{sx(s).toFixed(1)}},${{sy(k).toFixed(1)}}`);
  }}
  out += `<polyline fill="none" stroke="#38bdf8" stroke-width="2.5" points="${{pts.join(' ')}}"/>`;

  // Empirical non-dominated points
  D.pareto_nd.forEach(p => {{
    out += `<circle cx="${{sx(p.S)}}" cy="${{sy(p.kcat_C)}}" r="4" fill="#94a3b8" stroke="#0f172a"/>`;
  }});
  // GWS1B 2025
  out += `<circle cx="${{sx(10)}}" cy="${{sy(25.8)}}" r="5.5" fill="#ef4444" stroke="#fff"/>`;
  out += `<text x="${{sx(10)+8}}" y="${{sy(25.8)+4}}" fill="#fca5a5" font-size="9">GWS1B</text>`;
  // Millennium #4 target
  const tx = sx(D.benchmarks.target_millennium4.S_CO), ty = sy(D.benchmarks.target_millennium4.kcat_C);
  out += `<circle cx="${{tx}}" cy="${{ty}}" r="6.5" fill="#facc15" stroke="#000"/>`;
  out += `<text x="${{tx-6}}" y="${{ty-9}}" fill="#fde047" font-size="9" text-anchor="end">Target (238, 4.1)</text>`;
  svg.innerHTML = out;

  const pred238 = kc / (1 + Math.pow(238/ss, g));
  const ok = pred238 >= D.benchmarks.target_millennium4.kcat_C;
  document.getElementById('sim-readout').innerHTML =
    `Curve k<sub>cat</sub>(238) = <b>${{pred238.toFixed(2)}} s⁻¹</b> · ` +
    `<span class="pill" style="color:${{ok?'#22c55e':'#f59e0b'}}">${{ok?'Meets target':'Below target'}}</span>`;
}}
['s-kceil','s-sstar','s-gamma'].forEach(id => document.getElementById(id).addEventListener('input', drawPareto));
drawPareto();

const pdbBody = document.querySelector('#pdb-table tbody');
D.pdb_rows.forEach(r => {{
  const tr = document.createElement('tr');
  tr.innerHTML = `<td><b>${{r.pdb}}</b></td><td>${{r.form}}</td><td>${{r.E_mag_MV_cm.toFixed(1)}}</td>`+
    `<td>${{r.E_par_COO_MV_cm.toFixed(1)}}</td><td>${{r.d_Mg_Ocarb_A.toFixed(2)}}</td><td>${{r.S_CO===null?'—':r.S_CO.toFixed(1)}}</td>`;
  pdbBody.appendChild(tr);
}});

function drawSS() {{
  const k = document.getElementById('sel-pdb').value;
  const tb = document.querySelector('#ss-table tbody');
  tb.innerHTML = '';
  (D.second_shell[k] || []).forEach(r => {{
    const tr = document.createElement('tr');
    tr.innerHTML = `<td><code>${{r.label}}</code></td><td>${{r.min_dist_A.toFixed(2)}}</td>`+
      `<td>${{r.median_orth_score.toFixed(2)}}</td><td>${{r.opp_sign_decoupling?'Opposite':'Same'}}</td>`+
      `<td>${{(r.top15_stability_frac*100).toFixed(0)}}%</td>`;
    tb.appendChild(tr);
  }});
}}
document.getElementById('sel-pdb').addEventListener('change', drawSS);
drawSS();

const kieBody = document.querySelector('#kie-table tbody');
D.kie.slice(0, 12).forEach(r => {{
  const tr = document.createElement('tr');
  tr.innerHTML = `<td>${{r.species}}</td><td>${{r.S_CO==null?'—':Number(r.S_CO).toFixed(1)}}</td>`+
    `<td>${{r.kcat_C==null?'—':Number(r.kcat_C).toFixed(1)}}</td><td>${{Number(r.d13C_permil).toFixed(1)}}</td>`;
  kieBody.appendChild(tr);
}});
document.getElementById('mut-box').innerHTML =
  `<b>Lab mutant quadrants:</b> ` + Object.entries(D.mut_quads).map(([k,v]) => `${{k}}: <b>${{v}}</b>`).join(' · ');
</script>
</body>
</html>
"""
    OUT.write_text(html, encoding="utf-8")
    print(f"Offline explorer written: {OUT} ({OUT.stat().st_size/1024:.1f} KiB)")


if __name__ == "__main__":
    main()
