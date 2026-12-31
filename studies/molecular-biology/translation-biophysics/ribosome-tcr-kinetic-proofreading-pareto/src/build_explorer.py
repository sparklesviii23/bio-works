#!/usr/bin/env python3
"""
Build 100% offline interactive HTML explorer (zero external URLs or CDNs).

Author: Pomirleanu Vlad-Andrei
Run with PY_DATA.
Outputs: interactive/explorer.html
"""

import json
import os

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RES_DIR = os.path.join(STUDY_DIR, "results")
OUT_PATH = os.path.join(STUDY_DIR, "interactive", "explorer.html")
os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)


def main():
    with open(os.path.join(RES_DIR, "module2_ribosome_kinetics_pareto.json"), encoding="utf-8") as fh:
        m2 = json.load(fh)
    with open(os.path.join(RES_DIR, "module3_tcr_proofreading_audit.json"), encoding="utf-8") as fh:
        m3 = json.load(fh)
    with open(os.path.join(RES_DIR, "module4_dms_landscape_epistasis.json"), encoding="utf-8") as fh:
        m4 = json.load(fh)
    with open(os.path.join(RES_DIR, "module5_structural_decoding_audit.json"), encoding="utf-8") as fh:
        m5 = json.load(fh)
    with open(os.path.join(RES_DIR, "module6_deep_mechanistic_v2.json"), encoding="utf-8") as fh:
        m6 = json.load(fh)

    payload = {
        "ribosome": [
            {
                "label": e["label"], "T": e["temperature_C"],
                "I": round(e["I_initial_selection"], 2), "F": round(e["F_proofreading"], 2),
                "A": round(e["A_total_accuracy"], 1), "C_R": round(e["C_GTP_R"], 3),
                "v": round(e["v_eff_s"], 2), "E": round(100.0 * e["E_KPR_efficiency"], 2),
                "stratum": e["stratum"],
            }
            for e in m2["atlas_entries"]
        ],
        "families": [
            {"family": k, "n": v["n"], "median": round(v["median"], 3), "lo": round(v["iqr_low"], 3), "hi": round(v["iqr_high"], 3)}
            for k, v in m3["pettmann2021_multireceptor"]["families_powered_sig"].items()
        ],
        "tcr_1g4": [
            {"panel": k, "n": v["fit"]["n_pairs"], "alpha": round(v["fit"]["alpha"], 3), "lo": round(v["fit"]["alpha_ci95_low"], 3), "hi": round(v["fit"]["alpha_ci95_high"], 3), "daic": round(v["fit"]["delta_aic_kpr_minus_eq"], 2)}
            for k, v in m3["pettmann2021_raw_1g4_a6"]["panels"].items() if v["fit"]
        ],
        "trna_pairs": m4["background_all_4176_wc_stem_effects"]["per_pair"],
        "tcr_struct": [
            {"pdb": x["pdb_id"], "label": x["label"], "tot4A": x["tcr_pmhc_contacts_4A"], "hb": x["tcr_pmhc_hbonds_3p5A"], "pep_tcr": x["peptide_tcr_contacts_4A"], "pep_mhc": x["peptide_mhc_contacts_4A"]}
            for x in m5["tcr_pmhc_interface_audit"]
        ],
        "adhesion3": m6["part_a_three_readout_adhesion"]["three_readout_table"],
        "trna_ladder": m6["part_b_trna_variance_ladder"]["variance_ladder_5fold_cv"],
        "cart_bench": m6["part_d_cart_engineering_blueprint"]["published_car_benchmarks"],
    }

    data_json = json.dumps(payload, separators=(",", ":"), allow_nan=False)
    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Ribosome and TCR Kinetic Proofreading Pareto Explorer</title>
<style>
  body {{ font-family: system-ui, -apple-system, sans-serif; margin: 0; background: #f4f6f9; color: #1f2933; }}
  header {{ background: #1b4f72; color: #fff; padding: 18px 28px; }}
  header h1 {{ margin: 0 0 6px 0; font-size: 20px; }}
  header p {{ margin: 0; font-size: 12.5px; opacity: 0.9; }}
  main {{ max-width: 1120px; margin: 20px auto; padding: 0 18px 40px; }}
  .grid {{ display: grid; grid-template-columns: 1fr 1fr; gap: 18px; margin-bottom: 18px; }}
  .card {{ background: #fff; border-radius: 10px; padding: 16px 18px; box-shadow: 0 2px 8px rgba(0,0,0,0.06); }}
  .card h2 {{ margin: 0 0 10px 0; font-size: 15px; color: #1b4f72; border-bottom: 1px solid #e1e6eb; padding-bottom: 6px; }}
  label {{ display: flex; justify-content: space-between; font-size: 12.5px; margin: 8px 0 2px; font-weight: 600; }}
  input[type=range] {{ width: 100%; accent-color: #1b4f72; }}
  .metrics {{ display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; margin-top: 10px; }}
  .mbox {{ background: #ebf5fb; border-radius: 6px; padding: 8px; text-align: center; }}
  .mbox .val {{ font-size: 16px; font-weight: 700; color: #1b4f72; }}
  .mbox .lbl {{ font-size: 11px; color: #52606d; }}
  table {{ width: 100%; border-collapse: collapse; font-size: 12px; }}
  th, td {{ padding: 6px 8px; border-bottom: 1px solid #e6eaee; text-align: left; }}
  th {{ background: #f0f4f8; font-weight: 600; color: #243b53; }}
  .tabs {{ display: flex; gap: 8px; margin-bottom: 10px; }}
  .tab {{ border: 1px solid #bcccdc; background: #fff; border-radius: 6px; padding: 5px 11px; cursor: pointer; font-size: 12px; font-weight: 600; }}
  .tab.active {{ background: #1b4f72; color: #fff; border-color: #1b4f72; }}
  footer {{ font-size: 11.5px; color: #52606d; text-align: center; padding: 12px 18px 24px; }}
  svg {{ width: 100%; height: 190px; background: #fafcfe; border: 1px solid #e1e6eb; border-radius: 6px; margin-top: 8px; }}
</style>
</head>
<body>
<header>
  <h1>Thermodynamic Speed–Accuracy–Dissipation Pareto Explorer</h1>
  <p>Author: Pomirleanu Vlad-Andrei &nbsp;|&nbsp; Offline interactive companion (zero external requests) &nbsp;|&nbsp; Theoretical work, machine-verified; not medical advice.</p>
</header>
<main>
  <div class="grid">
    <div class="card">
      <h2>Ribosome Proofreading Simulator (Theorems 1–2)</h2>
      <label><span>Chemical drive &Delta;&mu; / k<sub>B</sub>T</span><span id="lbl-dmu">20.0</span></label>
      <input id="sl-dmu" type="range" min="1" max="24" step="0.5" value="20">
      <label><span>Binding discrimination d</span><span id="lbl-d">100</span></label>
      <input id="sl-d" type="range" min="5" max="300" step="5" value="100">
      <label><span>Proofreading ratio f<sub>3</sub></span><span id="lbl-f3">120</span></label>
      <input id="sl-f3" type="range" min="5" max="300" step="5" value="120">
      <label><span>Futile exit ratio u = k<sub>3,R</sub> / k<sub>p</sub></span><span id="lbl-u">0.07</span></label>
      <input id="sl-u" type="range" min="0.01" max="2.5" step="0.01" value="0.07">
      <div class="metrics">
        <div class="mbox"><div class="val" id="m-eta">--</div><div class="lbl">&eta;<sub>min</sub>(d,&gamma;)</div></div>
        <div class="mbox"><div class="val" id="m-gtp">--</div><div class="lbl">GTP / aa</div></div>
        <div class="mbox"><div class="val" id="m-eff">--</div><div class="lbl">E<sub>KPR</sub> (%)</div></div>
      </div>
      <svg id="svg-ribo" viewBox="0 0 420 190"></svg>
    </div>

    <div class="card">
      <h2>TCR Cascade Simulator (Theorems 4–5)</h2>
      <label><span>Proofreading depth N</span><span id="lbl-n">3</span></label>
      <input id="sl-n" type="range" min="0" max="8" step="1" value="3">
      <label><span>Ratio x = k<sub>off,R</sub> / k<sub>p</sub></span><span id="lbl-x">0.30</span></label>
      <input id="sl-x" type="range" min="0.05" max="2.0" step="0.05" value="0.30">
      <label><span>Self / foreign ratio &rho;</span><span id="lbl-rho">10</span></label>
      <input id="sl-rho" type="range" min="2" max="50" step="1" value="10">
      <div class="metrics">
        <div class="mbox"><div class="val" id="m-alpha">--</div><div class="lbl">Local &alpha;</div></div>
        <div class="mbox"><div class="val" id="m-D">--</div><div class="lbl">Specificity D(N)</div></div>
        <div class="mbox"><div class="val" id="m-P">--</div><div class="lbl">EC<sub>50</sub> Penalty P(N)</div></div>
      </div>
      <svg id="svg-tcr" viewBox="0 0 420 190"></svg>
    </div>
  </div>

  <div class="card">
    <h2>Empirical Audit Tables [OBSERVED DATA]</h2>
    <div class="tabs">
      <button class="tab active" onclick="showTab('ribo', this)">Ribosome Atlas</button>
      <button class="tab" onclick="showTab('fam', this)">Receptor Families</button>
      <button class="tab" onclick="showTab('g4', this)">1G4 Raw Panels</button>
      <button class="tab" onclick="showTab('trna', this)">tRNA Stem Pairs</button>
      <button class="tab" onclick="showTab('struct', this)">TCR Structures</button>
      <button class="tab" onclick="showTab('adh3', this)">3-Readout Adhesion</button>
      <button class="tab" onclick="showTab('ladder', this)">tRNA CV Ladder</button>
      <button class="tab" onclick="showTab('cart', this)">CAR-T Benchmarks</button>
    </div>
    <div id="tbl-wrap"></div>
  </div>
</main>
<footer>Machine verification checks that mathematical bounds follow logically from stated assumptions; it does not verify that those assumptions hold in living biology.</footer>
<script>
const DATA = {data_json};
function updateRibo() {{
  const dmu = parseFloat(document.getElementById('sl-dmu').value);
  const d = parseFloat(document.getElementById('sl-d').value);
  const f3 = parseFloat(document.getElementById('sl-f3').value);
  const u = parseFloat(document.getElementById('sl-u').value);
  document.getElementById('lbl-dmu').textContent = dmu.toFixed(1);
  document.getElementById('lbl-d').textContent = d.toFixed(0);
  document.getElementById('lbl-f3').textContent = f3.toFixed(0);
  document.getElementById('lbl-u').textContent = u.toFixed(2);
  const g = Math.exp(dmu);
  const etaMin = (1/d) * Math.pow((Math.sqrt(d)+Math.sqrt(g))/(1+Math.sqrt(d*g)), 2);
  const F = (1 + f3*u) / (1 + u);
  const CR = 1 + u;
  const eff = 100 * Math.log(Math.max(1, F)) / (CR * dmu);
  document.getElementById('m-eta').textContent = etaMin.toExponential(2);
  document.getElementById('m-gtp').textContent = CR.toFixed(2);
  document.getElementById('m-eff').textContent = eff.toFixed(1) + '%';
  const svg = document.getElementById('svg-ribo');
  let pts = [];
  for (let i = 0; i <= 60; i++) {{
    const ui = 0.01 * Math.pow(300, i/60);
    const vn = 1 / (1 + ui);
    const Fi = (1 + f3*ui)/(1 + ui);
    const x = 35 + vn * 365;
    const y = 170 - (Math.log(Fi) / Math.log(f3)) * 145;
    pts.push(x.toFixed(1)+','+y.toFixed(1));
  }}
  const cx = 35 + (1/(1+u))*365;
  const cy = 170 - (Math.log(F)/Math.log(f3))*145;
  svg.innerHTML = '<polyline fill="none" stroke="#1b4f72" stroke-width="2.2" points="'+pts.join(' ')+'"/>'
    + '<circle cx="'+cx.toFixed(1)+'" cy="'+cy.toFixed(1)+'" r="6" fill="#e74c3c" stroke="#fff" stroke-width="1.5"/>'
    + '<text x="215" y="185" font-size="10" text-anchor="middle" fill="#52606d">Normalized speed v_norm</text>'
    + '<text x="12" y="95" font-size="10" transform="rotate(-90 12 95)" text-anchor="middle" fill="#52606d">log F / log f3</text>';
}}
function updateTcr() {{
  const N = parseFloat(document.getElementById('sl-n').value);
  const x = parseFloat(document.getElementById('sl-x').value);
  const rho = parseFloat(document.getElementById('sl-rho').value);
  document.getElementById('lbl-n').textContent = N.toFixed(0);
  document.getElementById('lbl-x').textContent = x.toFixed(2);
  document.getElementById('lbl-rho').textContent = rho.toFixed(0);
  const alpha = 1 + N * x / (1 + x);
  const D = rho * Math.pow((1 + rho*x)/(1 + x), N);
  const P = Math.pow(1 + x, N);
  document.getElementById('m-alpha').textContent = alpha.toFixed(2);
  document.getElementById('m-D').textContent = D >= 1000 ? D.toExponential(1) : D.toFixed(1);
  document.getElementById('m-P').textContent = P.toFixed(2) + 'x';
  const svg = document.getElementById('svg-tcr');
  let ptsD = [], maxLogD = Math.log(rho * Math.pow((1+rho*x)/(1+x), 8));
  for (let ni = 0; ni <= 8; ni++) {{
    const Di = rho * Math.pow((1+rho*x)/(1+x), ni);
    const sx = 35 + (ni/8)*365;
    const sy = 165 - (Math.log(Di)/maxLogD)*140;
    ptsD.push(sx.toFixed(1)+','+sy.toFixed(1));
  }}
  const cx = 35 + (N/8)*365;
  const cy = 165 - (Math.log(D)/maxLogD)*140;
  svg.innerHTML = '<polyline fill="none" stroke="#d35400" stroke-width="2.2" points="'+ptsD.join(' ')+'"/>'
    + '<circle cx="'+cx.toFixed(1)+'" cy="'+cy.toFixed(1)+'" r="6" fill="#1b4f72" stroke="#fff" stroke-width="1.5"/>'
    + '<text x="215" y="185" font-size="10" text-anchor="middle" fill="#52606d">Proofreading steps N (0 to 8)</text>'
    + '<text x="12" y="95" font-size="10" transform="rotate(-90 12 95)" text-anchor="middle" fill="#52606d">ln D(N)</text>';
}}
function showTab(kind, btn) {{
  document.querySelectorAll('.tab').forEach(b => b.classList.remove('active'));
  if (btn) btn.classList.add('active');
  const w = document.getElementById('tbl-wrap');
  let h = '<table><thead><tr>';
  if (kind === 'ribo') {{
    h += '<th>Condition</th><th>T (°C)</th><th>I</th><th>F</th><th>A</th><th>GTP/aa</th><th>v (s⁻¹)</th><th>E_KPR (%)</th></tr></thead><tbody>';
    DATA.ribosome.forEach(r => {{ h += `<tr><td>${{r.label}}</td><td>${{r.T}}</td><td>${{r.I}}</td><td>${{r.F}}</td><td>${{r.A}}</td><td>${{r.C_R}}</td><td>${{r.v}}</td><td>${{r.E}}</td></tr>`; }});
  }} else if (kind === 'fam') {{
    h += '<th>Receptor Family</th><th>n</th><th>Median &alpha;</th><th>IQR</th></tr></thead><tbody>';
    DATA.families.forEach(r => {{ h += `<tr><td>${{r.family}}</td><td>${{r.n}}</td><td>${{r.median}}</td><td>[${{r.lo}}, ${{r.hi}}]</td></tr>`; }});
  }} else if (kind === 'g4') {{
    h += '<th>1G4 Panel</th><th>n pairs</th><th>&alpha; [95% CI]</th><th>&Delta;AIC vs &alpha;=1</th></tr></thead><tbody>';
    DATA.tcr_1g4.forEach(r => {{ h += `<tr><td>${{r.panel}}</td><td>${{r.n}}</td><td>${{r.alpha}} [${{r.lo}}, ${{r.hi}}]</td><td>${{r.daic}}</td></tr>`; }});
  }} else if (kind === 'trna') {{
    h += '<th>Stem Pair</th><th>WT Bases</th><th>n (WC / MM)</th><th>&Delta; median ln(fit)</th><th>p-value</th></tr></thead><tbody>';
    DATA.trna_pairs.forEach(r => {{ h += `<tr><td>${{r.pair[0]}}–${{r.pair[1]}}</td><td>${{r.wt_bases}}</td><td>${{r.n_wc}} / ${{r.n_mismatch}}</td><td>${{r.delta_median_fitness.toFixed(4)}}</td><td>${{r.mannwhitney_p.toExponential(2)}}</td></tr>`; }});
  }} else if (kind === 'struct') {{
    h += '<th>PDB</th><th>Complex</th><th>TCR–pMHC (&le;4 Å)</th><th>H-bonds</th><th>Pep–TCR</th><th>Pep–MHC</th></tr></thead><tbody>';
    DATA.tcr_struct.forEach(r => {{ h += `<tr><td>${{r.pdb}}</td><td>${{r.label}}</td><td>${{r.tot4A}}</td><td>${{r.hb}}</td><td>${{r.pep_tcr}}</td><td>${{r.pep_mhc}}</td></tr>`; }});
  }} else if (kind === 'adh3') {{
    h += '<th>Readout</th><th>Condition</th><th>n</th><th>&alpha;</th><th>Gain vs pMHC</th></tr></thead><tbody>';
    DATA.adhesion3.forEach(r => {{ h += `<tr><td>${{r.readout}}</td><td>${{r.condition}}</td><td>${{r.n_peptides}}</td><td>${{r.alpha === null ? '-' : r.alpha.toFixed(2)}}</td><td>${{r.fold_potency_gain_vs_pMHC === null ? '1.0x' : r.fold_potency_gain_vs_pMHC.toFixed(1) + 'x'}}</td></tr>`; }});
  }} else if (kind === 'ladder') {{
    h += '<th>Model Level</th><th>Features</th><th>CV R&sup2;</th><th>% SE Ceiling</th><th>% BioRep Ceiling</th></tr></thead><tbody>';
    DATA.trna_ladder.forEach(r => {{ h += `<tr><td>${{r.level}}</td><td>${{r.n_features}}</td><td>${{r.cv_r2.toFixed(4)}}</td><td>${{r.pct_of_SE_ceiling.toFixed(1)}}%</td><td>${{r.pct_of_rep_ceiling.toFixed(1)}}%</td></tr>`; }});
  }} else {{
    h += '<th>CAR Benchmark</th><th>&alpha;</th><th>Gap to &alpha;=2.0</th><th>Source</th></tr></thead><tbody>';
    DATA.cart_bench.forEach(r => {{ h += `<tr><td>${{r.name}}</td><td>${{r.alpha.toFixed(3)}}</td><td>${{r.gap_to_alpha2.toFixed(3)}}</td><td>${{r.source}}</td></tr>`; }});
  }}
  h += '</tbody></table>';
  w.innerHTML = h;
}}
['sl-dmu','sl-d','sl-f3','sl-u'].forEach(id => document.getElementById(id).addEventListener('input', updateRibo));
['sl-n','sl-x','sl-rho'].forEach(id => document.getElementById(id).addEventListener('input', updateTcr));
updateRibo(); updateTcr(); showTab('ribo');
</script>
</body>
</html>
"""
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        fh.write(html)
    print(f"OK: Offline explorer saved ({len(html):,} bytes) -> {OUT_PATH}")


if __name__ == "__main__":
    main()
