#!/usr/bin/env python3
"""Build 100% offline v2 interactive HTML explorer (zero external URLs).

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
    m2 = json.loads((RESULTS / "module2_global_kinetics_pareto.json").read_text(encoding="utf-8"))
    m4 = json.loads((RESULTS / "module4_pdb_active_site_electrostatics.json").read_text(encoding="utf-8"))
    m6 = json.loads((RESULTS / "module6_spin_loop6_leaf_theorems.json").read_text(encoding="utf-8"))
    m7 = json.loads((RESULTS / "module7_dms_loop6_and_monopole.json").read_text(encoding="utf-8"))
    m8 = json.loads((RESULTS / "module8_sequence_design_blueprint.json").read_text(encoding="utf-8"))

    payload = {
        "pareto_nd": m2["pareto_nondominated_species"],
        "benchmarks": m2["benchmarks"],
        "m2_fit": m2["models_species_level"],
        "q95": m2["quantile_frontiers_species_level"]["q95"],
        "pdb_rows": m4["per_structure_summary"],
        "dms_shells": m7["prywes2025_dms_validation"]["shell_stats"],
        "dms_align": m7["prywes2025_dms_validation"]["alignment_9I27"],
        "leaf_ref": m6["theorem_8_farquhar_leaf_bound"]["by_reference"]["Spinacia_oleracea_C3"],
        "blueprints": {
            pdb: {
                "form": info["form"],
                "doubles": info["top8_double_mutants"][:5],
            }
            for pdb, info in m8["scaffolds"].items()
        },
    }
    blob = json.dumps(payload, allow_nan=False)

    html = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Rubisco Pareto &amp; Design Explorer (v2)</title>
<style>
  :root {{ --bg:#0b1220; --card:#131c2e; --ink:#e5edf7; --mut:#94a3b8; --acc:#38bdf8; --ok:#22c55e; --warn:#f59e0b; }}
  * {{ box-sizing:border-box; }}
  body {{ margin:0; font-family:system-ui,-apple-system,sans-serif; background:var(--bg); color:var(--ink); padding:22px; line-height:1.45; }}
  h1 {{ margin:0 0 4px; font-size:21px; }}
  .sub {{ color:var(--mut); font-size:13px; margin-bottom:16px; }}
  .kpi {{ display:grid; grid-template-columns:repeat(4,1fr); gap:10px; margin-bottom:16px; }}
  .kbox {{ background:#0f172a; border:1px solid #24324d; border-radius:10px; padding:12px; }}
  .kval {{ font-size:19px; font-weight:700; color:var(--acc); }}
  .klbl {{ font-size:11px; color:var(--mut); }}
  .grid {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(320px,1fr)); gap:16px; }}
  .card {{ background:var(--card); border:1px solid #24324d; border-radius:12px; padding:16px; }}
  label {{ font-size:12px; color:var(--mut); display:flex; justify-content:space-between; margin-top:8px; }}
  input[type=range] {{ width:100%; accent-color:var(--acc); }}
  table {{ width:100%; border-collapse:collapse; font-size:12px; }}
  th,td {{ padding:6px 8px; border-bottom:1px solid #1e293b; text-align:left; }}
  th {{ color:var(--mut); font-weight:600; }}
  svg {{ width:100%; height:auto; background:#0f172a; border-radius:8px; }}
  .note {{ font-size:11px; color:var(--mut); margin-top:18px; }}
  @media (max-width:720px) {{ .kpi {{ grid-template-columns:repeat(2,1fr); }} }}
</style>
</head>
<body>
<h1>Rubisco Activity–Specificity Pareto &amp; Sequence Design Explorer (v2)</h1>
<div class="sub">Author: Pomirleanu Vlad-Andrei · 8 Machine-Verified Theorems · Offline viewer (zero external requests)</div>

<div class="kpi">
  <div class="kbox"><div class="kval" id="k-sp">—</div><div class="klbl">WT Species Audited</div></div>
  <div class="kbox"><div class="kval" id="k-dms">8,760</div><div class="klbl">Nature 2025 DMS Mutants</div></div>
  <div class="kbox"><div class="kval" id="k-kc">—</div><div class="klbl">Max K<sub>C</sub> vs C3 Spinach (μM)</div></div>
  <div class="kbox"><div class="kval" id="k-gap">—</div><div class="klbl">q95 Gap at S=238 (kJ/mol)</div></div>
</div>

<div class="grid">
  <div class="card">
    <h3 style="margin:0 0 8px">Theorem 2 Pareto Frontier</h3>
    <svg id="pareto-svg" viewBox="0 0 520 300"></svg>
    <label>k<sub>ceil</sub> (s⁻¹) <span id="v-kc"></span></label>
    <input id="s-kc" type="range" min="3" max="30" step="0.5" value="8">
    <label>S* <span id="v-ss"></span></label>
    <input id="s-ss" type="range" min="20" max="260" step="5" value="114">
    <label>γ = β/α <span id="v-g"></span></label>
    <input id="s-g" type="range" min="0" max="2.5" step="0.05" value="1.15">
  </div>

  <div class="card">
    <h3 style="margin:0 0 8px">Theorem 8 Farquhar Leaf K<sub>C</sub> Simulator</h3>
    <label>Candidate K<sub>C</sub> (μM) <span id="v-leaf-kc"></span></label>
    <input id="s-leaf-kc" type="range" min="3" max="40" step="0.5" value="12">
    <label>Chloroplastic C<sub>c</sub> (μM) <span id="v-leaf-cc"></span></label>
    <input id="s-leaf-cc" type="range" min="5" max="15" step="0.5" value="8">
    <div id="leaf-out" style="margin-top:14px;font-size:14px"></div>
    <h4 style="margin:18px 0 6px;font-size:13px">Prywes 2025 DMS by 3D Shell (9I27: 100% align)</h4>
    <table id="dms-table"><thead><tr><th>Shell</th><th>n</th><th>Fit Med.</th><th>Q1%</th></tr></thead><tbody></tbody></table>
  </div>

  <div class="card">
    <h3 style="margin:0 0 8px">Charge-Balanced Dipole-Pair Blueprint</h3>
    <label>Scaffold
      <select id="sel-bp" style="background:#0f172a;color:#e5edf7;border:1px solid #334155;border-radius:6px;padding:2px 6px">
        <option value="1BWV">1BWV (G. partita, Form ID)</option>
        <option value="8BDB">8BDB (G. monilis, Form ID)</option>
        <option value="8RUC">8RUC (Spinach, Form IB)</option>
        <option value="5C2G">5C2G (GWS1B, Form II)</option>
      </select>
    </label>
    <table id="bp-table" style="margin-top:10px"><thead><tr><th>Pair</th><th>ΔΔG‡<sub>S</sub></th><th>ΔΔG‡<sub>k</sub></th><th>Net ΔΦ</th></tr></thead><tbody></tbody></table>
  </div>

  <div class="card">
    <h3 style="margin:0 0 8px">Biological-Assembly Electrostatics (18 CAP)</h3>
    <div style="max-height:300px;overflow:auto">
      <table id="pdb-table"><thead><tr><th>PDB</th><th>Form</th><th>|E|</th><th>E∥<sub>COO</sub></th><th>S<sub>C/O</sub></th></tr></thead><tbody></tbody></table>
    </div>
  </div>
</div>

<div class="note">Verification Statement &amp; Scope: Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. This work represents theoretical modeling and public-data reanalysis, not experimental engineering validation, medical advice, or clinical guidance.</div>

<script>
const D = {blob};
document.getElementById('k-sp').textContent = D.m2_fit.n;
document.getElementById('k-kc').textContent = D.leaf_ref.KC_max_median_uM.toFixed(1);
document.getElementById('k-gap').textContent = '+' + D.q95.linear_powerlaw.ddG_excess_kJ_mol.toFixed(2) + ' to +' + D.q95.theorem2_saturating.ddG_excess_kJ_mol.toFixed(2);

function drawP() {{
  const kc = +document.getElementById('s-kc').value, ss = +document.getElementById('s-ss').value, g = +document.getElementById('s-g').value;
  document.getElementById('v-kc').textContent = kc.toFixed(1);
  document.getElementById('v-ss').textContent = ss.toFixed(0);
  document.getElementById('v-g').textContent = g.toFixed(2);
  const svg = document.getElementById('pareto-svg');
  const W=520,H=300,ml=44,mr=14,mt=14,mb=30,xmin=0,xmax=Math.log10(350),ymin=Math.log10(0.4),ymax=Math.log10(38);
  const sx = s => ml+(Math.log10(s)-xmin)/(xmax-xmin)*(W-ml-mr);
  const sy = k => H-mb-(Math.log10(k)-ymin)/(ymax-ymin)*(H-mt-mb);
  let out = '';
  [1,3,10,30,100,300].forEach(t=>{{ out+=`<line x1="${{sx(t)}}" y1="${{mt}}" x2="${{sx(t)}}" y2="${{H-mb}}" stroke="#1e293b"/><text x="${{sx(t)}}" y="${{H-mb+14}}" fill="#94a3b8" font-size="10" text-anchor="middle">${{t}}</text>`; }});
  [0.5,1,2,4,10,25].forEach(t=>{{ out+=`<line x1="${{ml}}" y1="${{sy(t)}}" x2="${{W-mr}}" y2="${{sy(t)}}" stroke="#1e293b"/><text x="${{ml-5}}" y="${{sy(t)+3}}" fill="#94a3b8" font-size="10" text-anchor="end">${{t}}</text>`; }});
  let pts=[]; for(let i=0;i<=120;i++){{ const s=Math.pow(10,xmin+(xmax-xmin)*i/120); const k=kc/(1+Math.pow(s/ss,g)); if(k>=0.4&&k<=38) pts.push(`${{sx(s).toFixed(1)}},${{sy(k).toFixed(1)}}`); }}
  out+=`<polyline fill="none" stroke="#38bdf8" stroke-width="2.5" points="${{pts.join(' ')}}"/>`;
  D.pareto_nd.forEach(p=>{{ out+=`<circle cx="${{sx(p.S)}}" cy="${{sy(p.kcat_C)}}" r="3.8" fill="#94a3b8"/>`; }});
  out+=`<circle cx="${{sx(10)}}" cy="${{sy(25.8)}}" r="5" fill="#ef4444"/><circle cx="${{sx(238)}}" cy="${{sy(4.1)}}" r="6" fill="#facc15" stroke="#000"/>`;
  svg.innerHTML = out;
}}
['s-kc','s-ss','s-g'].forEach(id=>document.getElementById(id).addEventListener('input', drawP)); drawP();

function drawLeaf() {{
  const kc = +document.getElementById('s-leaf-kc').value, cc = +document.getElementById('s-leaf-cc').value;
  document.getElementById('v-leaf-kc').textContent = kc.toFixed(1);
  document.getElementById('v-leaf-cc').textContent = cc.toFixed(1);
  const A_ref = 3.0*(cc-250/(2*93.4))/(cc+14*(1+250/500));
  const A_tgt = 4.1*(cc-250/(2*238))/(cc+kc*(1+250/500));
  const pct = (A_tgt/A_ref - 1)*100;
  document.getElementById('leaf-out').innerHTML = `Net leaf gain vs Spinach C3: <b style="color:${{pct>=0?'#22c55e':'#f59e0b'}}">${{pct>=0?'+':''}}${{pct.toFixed(1)}}%</b>`;
}}
['s-leaf-kc','s-leaf-cc'].forEach(id=>document.getElementById(id).addEventListener('input', drawLeaf)); drawLeaf();

const dtb = document.querySelector('#dms-table tbody');
Object.entries(D.dms_shells).forEach(([sh,v])=>{{ dtb.innerHTML += `<tr><td>${{sh}}</td><td>${{v.n_mutants}}</td><td>${{v.fitness_median.toFixed(3)}}</td><td>${{(v.frac_q1_vmax_km*100).toFixed(1)}}%</td></tr>`; }});

function drawBP() {{
  const k = document.getElementById('sel-bp').value;
  const tb = document.querySelector('#bp-table tbody'); tb.innerHTML = '';
  (D.blueprints[k].doubles||[]).forEach(d=>{{ tb.innerHTML += `<tr><td><code>${{d.pair}}</code></td><td>${{d.additive_ddG_S_gain_kJ.toFixed(2)}}</td><td>${{d.additive_ddG_k_gain_kJ.toFixed(2)}}</td><td>${{d.net_dPhi_C2_kJ_mol.toFixed(1)}}</td></tr>`; }});
}}
document.getElementById('sel-bp').addEventListener('change', drawBP); drawBP();

const ptb = document.querySelector('#pdb-table tbody');
D.pdb_rows.forEach(r=>{{ ptb.innerHTML += `<tr><td><b>${{r.pdb}}</b></td><td>${{r.form}}</td><td>${{r.E_mag_MV_cm.toFixed(1)}}</td><td>${{r.E_par_COO_MV_cm.toFixed(1)}}</td><td>${{r.S_CO===null?'—':r.S_CO.toFixed(1)}}</td></tr>`; }});
</script>
</body>
</html>
"""
    OUT.write_text(html, encoding="utf-8")
    print(f"v2 Offline explorer written: {OUT} ({OUT.stat().st_size/1024:.1f} KiB)")


if __name__ == "__main__":
    main()
