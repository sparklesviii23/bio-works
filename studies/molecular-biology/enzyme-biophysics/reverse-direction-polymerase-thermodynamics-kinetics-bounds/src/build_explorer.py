#!/usr/bin/env python3
"""
Build 100% offline interactive HTML explorer (zero external URLs or CDNs)
for Study #33 (Millennium Problem #11: 3'->5' Polymerases).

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
    m2 = json.load(open(os.path.join(RES_DIR, "module2_thg1_tlp_vs_5to3_kinetics.json"), encoding="utf-8"))
    m3 = json.load(open(os.path.join(RES_DIR, "module3_pdb16_twometal_audit.json"), encoding="utf-8"))
    m4 = json.load(open(os.path.join(RES_DIR, "module4_polymerase_dms_landscape.json"), encoding="utf-8"))
    m5 = json.load(open(os.path.join(RES_DIR, "module5_four_class_design_blueprint.json"), encoding="utf-8"))

    payload = {
        "kinetics": [
            {"label": e["label"], "dir": e["direction"], "T": e["temp_C"], "v": round(e["speed_nt_s"], 4), "L": e["processivity_nt"], "err": e["error_rate"], "kpy": e["kpyro_over_kpol"]}
            for e in m2["comparison_atlas"]
        ],
        "ppr": m2["live_parsed_thg1_tlp"]["PMC3985462_ppr_vs_addition_switch"],
        "pdbs": [
            {"pdb": r["pdb_id"], "dir": r["direction"], "label": r["label"], "res": r["resolution_A"], "dMe": r["metal_pair_dist_A"], "acid": r["n_coordinating_acid_residues"], "mut": r["engineered_mutations"], "ca": r["ca_trap_flag"]}
            for r in m3["records"]
        ],
        "shells": m4["radial_shells_theorem8"],
        "arch": [
            {"cls": r["target"]["class"], "A": round(100 * r["A_Native_TLP"]["p_pass_joint"], 1), "B": round(100 * r["B_3pNTP_TailGrowth"]["p_pass_joint"], 1), "C": round(100 * r["C_Engineered_TLP_Clamp_Rescue"]["p_pass_joint"], 1)}
            for r in m5["architecture_simulations"]
        ],
    }
    data_json = json.dumps(payload, separators=(",", ":"), allow_nan=False)
    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>3'-to-5' Polymerase Thermodynamics and Kinetics Explorer</title>
<style>
  body {{ font-family: system-ui, -apple-system, sans-serif; margin: 0; background: #f4f6f9; color: #1f2933; }}
  header {{ background: #154360; color: #fff; padding: 18px 28px; }}
  header h1 {{ margin: 0 0 6px; font-size: 20px; }}
  header p {{ margin: 0; font-size: 12.5px; opacity: 0.9; }}
  main {{ max-width: 1120px; margin: 20px auto; padding: 0 18px 40px; }}
  .grid {{ display: grid; grid-template-columns: 1fr 1fr; gap: 18px; margin-bottom: 18px; }}
  .card {{ background: #fff; border-radius: 10px; padding: 16px 18px; box-shadow: 0 2px 8px rgba(0,0,0,0.06); }}
  .card h2 {{ margin: 0 0 10px; font-size: 15px; color: #154360; border-bottom: 1px solid #e1e6eb; padding-bottom: 6px; }}
  label {{ display: flex; justify-content: space-between; font-size: 12.5px; margin: 7px 0 2px; font-weight: 600; }}
  input[type=range] {{ width: 100%; accent-color: #154360; }}
  .metrics {{ display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; margin-top: 10px; }}
  .mbox {{ background: #ebf5fb; border-radius: 6px; padding: 8px; text-align: center; }}
  .mbox .val {{ font-size: 16px; font-weight: 700; color: #154360; }}
  .mbox .lbl {{ font-size: 11px; color: #52606d; }}
  table {{ width: 100%; border-collapse: collapse; font-size: 12px; }}
  th, td {{ padding: 6px 8px; border-bottom: 1px solid #e6eaee; text-align: left; }}
  th {{ background: #f0f4f8; font-weight: 600; color: #243b53; }}
  .tabs {{ display: flex; gap: 8px; margin-bottom: 10px; flex-wrap: wrap; }}
  .tab {{ border: 1px solid #bcccdc; background: #fff; border-radius: 6px; padding: 5px 11px; cursor: pointer; font-size: 12px; font-weight: 600; }}
  .tab.active {{ background: #154360; color: #fff; border-color: #154360; }}
  footer {{ font-size: 11.5px; color: #52606d; text-align: center; padding: 12px 18px 24px; }}
  svg {{ width: 100%; height: 185px; background: #fafcfe; border: 1px solid #e1e6eb; border-radius: 6px; margin-top: 8px; }}
</style>
</head>
<body>
<header>
  <h1>3'&rarr;5' Polymerase Thermodynamics, Proofreading &amp; Processivity Explorer</h1>
  <p>Author: Pomirleanu Vlad-Andrei &nbsp;|&nbsp; Offline interactive companion (zero external requests) &nbsp;|&nbsp; Theoretical work, machine-verified; not medical advice.</p>
</header>
<main>
  <div class="grid">
    <div class="card">
      <h2>Head-Growth Processivity &amp; ATP Rescue Simulator (Theorems 1–2)</h2>
      <label><span>Extension rate k<sub>p</sub> (nt/s)</span><span id="l-kp">60</span></label>
      <input id="s-kp" type="range" min="1" max="300" step="1" value="60">
      <label><span>Hydrolysis ratio k<sub>pyro</sub>/k<sub>p</sub> (log10)</span><span id="l-kpy">-3.0</span></label>
      <input id="s-kpy" type="range" min="-5" max="0" step="0.1" value="-3">
      <label><span>ATP adenylylation rescue &Pi;<sub>rescue</sub></span><span id="l-pi">0.90</span></label>
      <input id="s-pi" type="range" min="0" max="0.99" step="0.01" value="0.90">
      <label><span>Raw error log<sub>10</sub>(&eta;<sub>0</sub>)</span><span id="l-e0">-3.0</span></label>
      <input id="s-e0" type="range" min="-5" max="-1.5" step="0.1" value="-3">
      <div class="metrics">
        <div class="mbox"><div class="val" id="m-l0">--</div><div class="lbl">&langle;L&rangle; (&Pi;=0)</div></div>
        <div class="mbox"><div class="val" id="m-lr">--</div><div class="lbl">&langle;L&rangle; (rescued)</div></div>
        <div class="mbox"><div class="val" id="m-cn">--</div><div class="lbl">NTP / nt</div></div>
      </div>
      <svg id="svg-proc" viewBox="0 0 420 185"></svg>
    </div>

    <div class="card">
      <h2>Sugar-Gate Steric Exclusion Designer (Theorem 7)</h2>
      <label><span>Cytosolic [rNTP]/[dNTP] ratio</span><span id="l-rd">100</span></label>
      <input id="s-rd" type="range" min="1" max="200" step="1" value="100">
      <label><span>Steric gate &Delta;&Delta;G (kJ/mol)</span><span id="l-dg">20</span></label>
      <input id="s-dg" type="range" min="0" max="40" step="0.5" value="20">
      <div class="metrics">
        <div class="val mbox" id="m-er" style="font-size:15px;font-weight:700;color:#154360">--</div>
        <div class="val mbox" id="m-req" style="font-size:15px;font-weight:700;color:#154360">--</div>
        <div class="val mbox" id="m-pur" style="font-size:15px;font-weight:700;color:#154360">--</div>
      </div>
      <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px;text-align:center;font-size:11px;color:#52606d;margin-top:4px">
        <span>rNTP error rate</span><span>&Delta;&Delta;G for 0.1% err</span><span>DNA purity (%)</span>
      </div>
      <svg id="svg-gate" viewBox="0 0 420 185"></svg>
    </div>
  </div>

  <div class="card">
    <h2>Empirical Audit Tables [OBSERVED DATA]</h2>
    <div class="tabs">
      <button class="tab active" onclick="showTab('kin', this)">Thg1/TLP vs 5'&rarr;3'</button>
      <button class="tab" onclick="showTab('ppr', this)">PMC3985462 k_ppr Switch</button>
      <button class="tab" onclick="showTab('pdb', this)">16-PDB Active Sites</button>
      <button class="tab" onclick="showTab('dms', this)">PB1 DMS Radial Shells</button>
      <button class="tab" onclick="showTab('arch', this)">4-Class Pass Rates</button>
    </div>
    <div id="tbl-wrap"></div>
  </div>
</main>
<footer>Machine verification checks that mathematical bounds follow logically from stated assumptions; it does not verify that those assumptions hold in living biology.</footer>
<script>
const DATA = {data_json};
function updateProc() {{
  const kp = parseFloat(document.getElementById('s-kp').value);
  const kpy = kp * Math.pow(10, parseFloat(document.getElementById('s-kpy').value));
  const pi = parseFloat(document.getElementById('s-pi').value);
  const e0 = Math.pow(10, parseFloat(document.getElementById('s-e0').value));
  const koff = 0.02, q = 0.90;
  document.getElementById('l-kp').textContent = kp.toFixed(0);
  document.getElementById('l-kpy').textContent = parseFloat(document.getElementById('s-kpy').value).toFixed(1);
  document.getElementById('l-pi').textContent = pi.toFixed(2);
  document.getElementById('l-e0').textContent = parseFloat(document.getElementById('s-e0').value).toFixed(1);
  const L0 = kp * (1 - e0*q) / (koff + kpy + kp*e0*q);
  const Lr = kp * (1 - e0*q) / (koff + kpy + kp*e0*q*(1 - pi));
  const CN = 1 + kpy/kp + 2*e0*q/(1 - e0*q);
  document.getElementById('m-l0').textContent = L0 >= 1000 ? L0.toExponential(1) : L0.toFixed(1);
  document.getElementById('m-lr').textContent = Lr >= 1000 ? Lr.toExponential(1) : Lr.toFixed(1);
  document.getElementById('m-cn').textContent = CN.toFixed(3);
  const svg = document.getElementById('svg-proc');
  let pts = [];
  const maxL = Math.max(10, kp * (1 - e0*q) / (koff + kpy));
  for (let i = 0; i <= 50; i++) {{
    const pii = i / 50 * 0.99;
    const Li = kp * (1 - e0*q) / (koff + kpy + kp*e0*q*(1 - pii));
    const sx = 35 + pii * 365;
    const sy = 165 - (Math.log10(Math.max(1, Li)) / Math.log10(Math.max(10, maxL))) * 140;
    pts.push(sx.toFixed(1)+','+sy.toFixed(1));
  }}
  const cx = 35 + pi * 365;
  const cy = 165 - (Math.log10(Math.max(1, Lr)) / Math.log10(Math.max(10, maxL))) * 140;
  svg.innerHTML = '<polyline fill="none" stroke="#154360" stroke-width="2.2" points="'+pts.join(' ')+'"/>'
    + '<circle cx="'+cx.toFixed(1)+'" cy="'+cy.toFixed(1)+'" r="6" fill="#c0392b" stroke="#fff" stroke-width="1.5"/>'
    + '<text x="215" y="180" font-size="10" text-anchor="middle" fill="#52606d">ATP rescue probability &Pi;_rescue</text>'
    + '<text x="12" y="92" font-size="10" transform="rotate(-90 12 92)" text-anchor="middle" fill="#52606d">log10 &langle;L&rangle;</text>';
}}
function updateGate() {{
  const rd = parseFloat(document.getElementById('s-rd').value);
  const dg = parseFloat(document.getElementById('s-dg').value);
  const RT = 2.5787;
  document.getElementById('l-rd').textContent = rd.toFixed(0);
  document.getElementById('l-dg').textContent = dg.toFixed(1);
  const er = 1 / (1 + (1/rd) * Math.exp(dg / RT));
  const req = RT * Math.log(rd * 999);
  document.getElementById('m-er').textContent = er.toExponential(2);
  document.getElementById('m-req').textContent = req.toFixed(1) + ' kJ';
  document.getElementById('m-pur').textContent = (100*(1-er)).toFixed(2) + '%';
  const svg = document.getElementById('svg-gate');
  let pts = [];
  for (let i = 0; i <= 50; i++) {{
    const dgi = i * 40 / 50;
    const ei = 1 / (1 + (1/rd) * Math.exp(dgi / RT));
    const sx = 35 + (dgi/40)*365;
    const sy = 165 - Math.max(-6, Math.min(0, Math.log10(Math.max(1e-6, ei)))) * (-23);
    pts.push(sx.toFixed(1)+','+(27 + (165 - sy)).toFixed(1));
  }}
  svg.innerHTML = '<polyline fill="none" stroke="#16a085" stroke-width="2.2" points="'+pts.join(' ')+'"/>'
    + '<text x="215" y="180" font-size="10" text-anchor="middle" fill="#52606d">Steric gate &Delta;&Delta;G (0 to 40 kJ/mol)</text>'
    + '<text x="12" y="92" font-size="10" transform="rotate(-90 12 92)" text-anchor="middle" fill="#52606d">rNTP error (log)</text>';
}}
function showTab(kind, btn) {{
  document.querySelectorAll('.tab').forEach(b => b.classList.remove('active'));
  if (btn) btn.classList.add('active');
  const w = document.getElementById('tbl-wrap');
  let h = '<table><thead><tr>';
  if (kind === 'kin') {{
    h += '<th>Enzyme</th><th>Dir</th><th>T (°C)</th><th>Speed (nt/s)</th><th>Proc. (nt)</th><th>Error rate</th></tr></thead><tbody>';
    DATA.kinetics.forEach(r => {{ h += `<tr><td>${{r.label}}</td><td>${{r.dir}}</td><td>${{r.T}}</td><td>${{r.v}}</td><td>${{r.L}}</td><td>${{r.err.toExponential(1)}}</td></tr>`; }});
  }} else if (kind === 'ppr') {{
    h += '<th>Base Pair</th><th>WC?</th><th>k_ppr (min⁻¹)</th><th>k_add (min⁻¹)</th><th>k_ppr / k_add</th></tr></thead><tbody>';
    DATA.ppr.forEach(r => {{ h += `<tr><td>${{r.base_pair}}</td><td>${{r.is_watson_crick ? 'Yes' : 'No'}}</td><td>${{r.k_ppr_1mM_GTP_min1}}</td><td>${{r.k_add_G2_1mM_GTP_min1}}</td><td>${{r.termination_ratio_kppr_over_kadd === null ? '-' : r.termination_ratio_kppr_over_kadd.toFixed(2)}}</td></tr>`; }});
  }} else if (kind === 'pdb') {{
    h += '<th>PDB</th><th>Dir</th><th>Complex</th><th>Res (Å)</th><th>d(MeA-MeB) Å</th><th>Acids</th><th>Mut</th></tr></thead><tbody>';
    DATA.pdbs.forEach(r => {{ h += `<tr><td>${{r.pdb}}</td><td>${{r.dir}}</td><td>${{r.label}}</td><td>${{r.res}}</td><td>${{r.dMe === null ? '-' : r.dMe.toFixed(2)}}</td><td>${{r.acid}}</td><td>${{r.mut}}</td></tr>`; }});
  }} else if (kind === 'dms') {{
    h += '<th>Radial Shell</th><th>n variants</th><th>Median fit</th><th>Viable (%)</th><th>Buried (%)</th></tr></thead><tbody>';
    DATA.shells.forEach(r => {{ h += `<tr><td>${{r.shell}}</td><td>${{r.n_variants}}</td><td>${{r.median_fitness.toFixed(3)}}</td><td>${{(100*r.viable_fraction_ge_neg0p5).toFixed(1)}}%</td><td>${{(100*r.buried_fraction).toFixed(1)}}%</td></tr>`; }});
  }} else {{
    h += '<th>FH Target Class</th><th>Arch A (Native)</th><th>Arch B (3\'-NTP)</th><th>Arch C (Engineered)</th></tr></thead><tbody>';
    DATA.arch.forEach(r => {{ h += `<tr><td>${{r.cls}}</td><td>${{r.A}}%</td><td>${{r.B}}%</td><td>${{r.C}}%</td></tr>`; }});
  }}
  h += '</tbody></table>';
  w.innerHTML = h;
}}
['s-kp','s-kpy','s-pi','s-e0'].forEach(id => document.getElementById(id).addEventListener('input', updateProc));
['s-rd','s-dg'].forEach(id => document.getElementById(id).addEventListener('input', updateGate));
updateProc(); updateGate(); showTab('kin');
</script>
</body>
</html>
"""
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        fh.write(html)
    print(f"OK: Offline explorer saved ({len(html):,} bytes) -> {OUT_PATH}")


if __name__ == "__main__":
    main()
