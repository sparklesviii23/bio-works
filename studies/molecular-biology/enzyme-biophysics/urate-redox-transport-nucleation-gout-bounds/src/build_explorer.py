#!/usr/bin/env python3
"""
Build 100% offline interactive HTML explorer (zero external URLs or CDNs)
for Study #35 (Urate Redox-Transport Coupling & MSU Nucleation in Gout).

Authors: Dr. Ovidiu Cioban and Vlad-Andrei Pomirleanu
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
    m2 = json.load(open(os.path.join(RES_DIR, "module2_adh1b_aldh2_genetics_kinetics.json"), encoding="utf-8"))
    m3 = json.load(open(os.path.join(RES_DIR, "module3_nhanes_paradox_and_alcohol_cohort.json"), encoding="utf-8"))
    m4 = json.load(open(os.path.join(RES_DIR, "module4_pdb12_urat1_redox_structural_audit.json"), encoding="utf-8"))
    m5 = json.load(open(os.path.join(RES_DIR, "module5_msu_nucleation_flare_phase_diagram.json"), encoding="utf-8"))

    payload = {
        "vh": {"intercept": m5["vant_hoff_calibration"]["ln_intercept"], "slope": m5["vant_hoff_calibration"]["slope_K"]},
        "t4": m2["live_pmc5451470"]["table4_combined_matrix"],
        "nhanes": m3["pooled_paradox_and_ult_bounds"]["sua_strata"],
        "pdbs": [
            {
                "pdb": r["pdb_id"],
                "group": r["group"],
                "label": r["label"],
                "res": r["resolution_A"],
                "unp": ",".join(r["uniprot_ids_in_cif"]),
                "flag": "Flag" if (r["chimera_or_ortholog_flag"] or r["engineered_mutations_annotated"] > 0) else "Clean",
            }
            for r in m4["records"]
        ],
    }
    data_json = json.dumps(payload, separators=(",", ":"), allow_nan=False)

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Urate Redox-Transport and MSU Nucleation Explorer</title>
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
  input[type=range], select {{ width: 100%; accent-color: #154360; }}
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
  svg {{ width: 100%; height: 175px; background: #fafcfe; border: 1px solid #e1e6eb; border-radius: 6px; margin-top: 8px; }}
  footer {{ font-size: 11.5px; color: #52606d; text-align: center; padding: 12px 18px 24px; }}
</style>
</head>
<body>
<header>
  <h1>Urate Redox-Transport Coupling &amp; MSU Nucleation Explorer</h1>
  <p>Authors: Dr. Ovidiu Cioban &amp; Vlad-Andrei Pomirleanu &nbsp;|&nbsp; Offline interactive companion (zero external requests) &nbsp;|&nbsp; Theoretical modeling and public-data reanalysis, not medical advice.</p>
</header>
<main>
  <div class="grid">
    <div class="card">
      <h2>Ethanol Dose, ADH1B/ALDH2 &amp; URAT1 Blockade (Theorems 1–4)</h2>
      <label><span>Ethanol intake (g)</span><span id="l-et">35</span></label>
      <input id="s-et" type="range" min="0" max="100" step="5" value="35">
      <label><span>Genotype (ADH1B / ALDH2)</span></label>
      <select id="s-gen">
        <option value="0.45">Arg/Arg + Lys+ (slow ADH, low ALDH)</option>
        <option value="0.80">Arg/Arg + Glu/Glu (slow ADH, active ALDH)</option>
        <option value="0.58">His+ + Lys+ (fast ADH, low ALDH)</option>
        <option value="1.00" selected>His+ + Glu/Glu (fast ADH, active ALDH)</option>
      </select>
      <label><span>URAT1 blockade [Inh]/K<sub>i</sub></span><span id="l-inh">0.0</span></label>
      <input id="s-inh" type="range" min="0" max="3" step="0.1" value="0">
      <div class="metrics">
        <div class="mbox"><div class="val" id="m-lac">--</div><div class="lbl">&Delta;Lactate (mM)</div></div>
        <div class="mbox"><div class="val" id="m-du">--</div><div class="lbl">&Delta;Urate (mg/dL)</div></div>
        <div class="mbox"><div class="val" id="m-cl">--</div><div class="lbl">Clearance factor</div></div>
      </div>
      <svg id="svg-redox" viewBox="0 0 420 175"></svg>
    </div>

    <div class="card">
      <h2>MSU Thermal-Cartilage Nucleation Calculator (Theorems 6–7)</h2>
      <label><span>Serum urate (mg/dL)</span><span id="l-su">8.2</span></label>
      <input id="s-su" type="range" min="4.0" max="13.0" step="0.1" value="8.2">
      <label><span>Joint temperature (&deg;C)</span><span id="l-tc">30.0</span></label>
      <input id="s-tc" type="range" min="25.0" max="38.0" step="0.5" value="30.0">
      <label><span>Cartilage wetting angle &theta; (&deg;)</span><span id="l-th">75</span></label>
      <input id="s-th" type="range" min="25" max="155" step="5" value="75">
      <div class="metrics">
        <div class="mbox"><div class="val" id="m-cs">--</div><div class="lbl">C_sat (mg/dL)</div></div>
        <div class="mbox"><div class="val" id="m-sr">--</div><div class="lbl">Supersat. S</div></div>
        <div class="mbox"><div class="val" id="m-pn">--</div><div class="lbl">8-h P_nuc (%)</div></div>
      </div>
      <svg id="svg-nuc" viewBox="0 0 420 175"></svg>
    </div>
  </div>

  <div class="card">
    <h2>Empirical Audit Tables [OBSERVED DATA]</h2>
    <div class="tabs">
      <button class="tab active" onclick="showTab('pmc', this)">PMC5451470 ADH1B&times;ALDH2</button>
      <button class="tab" onclick="showTab('nhanes', this)">NHANES 2015–2018 Strata</button>
      <button class="tab" onclick="showTab('pdb', this)">12-PDB Structural Audit</button>
    </div>
    <div id="tbl-wrap"></div>
  </div>
</main>
<footer>Machine verification checks that mathematical bounds follow logically from stated assumptions; it does not verify that those assumptions hold in living biology.</footer>
<script>
const DATA = {data_json};
function updateRedox() {{
  const et = parseFloat(document.getElementById('s-et').value);
  const gf = parseFloat(document.getElementById('s-gen').value);
  const inh = parseFloat(document.getElementById('s-inh').value);
  document.getElementById('l-et').textContent = et.toFixed(0);
  document.getElementById('l-inh').textContent = inh.toFixed(1);
  const lac = 0.042 * et * gf;
  const clFac = (1 + 0.35 * lac) / (1 + 0.55 * inh);
  const dU = 0.018 * et * gf * clFac;
  document.getElementById('m-lac').textContent = lac.toFixed(2);
  document.getElementById('m-du').textContent = (dU >= 0 ? '+' : '') + dU.toFixed(2);
  document.getElementById('m-cl').textContent = (1 / Math.max(0.2, clFac)).toFixed(2) + 'x';
  const svg = document.getElementById('svg-redox');
  let pts = [];
  for (let i = 0; i <= 50; i++) {{
    const ei = i * 2;
    const li = 0.042 * ei * gf;
    const ui = 0.018 * ei * gf * (1 + 0.35 * li) / (1 + 0.55 * inh);
    const sx = 35 + (ei / 100) * 365;
    const sy = 155 - Math.min(130, ui * 26);
    pts.push(sx.toFixed(1) + ',' + sy.toFixed(1));
  }}
  const cx = 35 + (et / 100) * 365;
  const cy = 155 - Math.min(130, dU * 26);
  svg.innerHTML = '<polyline fill="none" stroke="#b03a2e" stroke-width="2.2" points="' + pts.join(' ') + '"/>'
    + '<circle cx="' + cx.toFixed(1) + '" cy="' + cy.toFixed(1) + '" r="6" fill="#154360" stroke="#fff" stroke-width="1.5"/>'
    + '<text x="215" y="170" font-size="10" text-anchor="middle" fill="#52606d">Ethanol dose (0 to 100 g)</text>'
    + '<text x="12" y="88" font-size="10" transform="rotate(-90 12 88)" text-anchor="middle" fill="#52606d">&Delta;Urate (mg/dL)</text>';
}}
function pNuc(su, tc, thd) {{
  const csat = Math.exp(DATA.vh.intercept + DATA.vh.slope / (tc + 273.15));
  const S = su / csat;
  if (S <= 1.0001) return [0, S, csat];
  const th = thd * Math.PI / 180;
  const fw = (2 + Math.cos(th)) * Math.pow(1 - Math.cos(th), 2) / 4;
  const tk = tc + 273.15;
  const dG = fw * 1.05e8 / (Math.pow(tk, 3) * Math.pow(Math.log(S), 2));
  const lr = Math.min(50, 14.0 - dG);
  return [lr < -40 ? 0 : 1 - Math.exp(-Math.exp(lr)), S, csat];
}}
function updateNuc() {{
  const su = parseFloat(document.getElementById('s-su').value);
  const tc = parseFloat(document.getElementById('s-tc').value);
  const thd = parseFloat(document.getElementById('s-th').value);
  document.getElementById('l-su').textContent = su.toFixed(1);
  document.getElementById('l-tc').textContent = tc.toFixed(1);
  document.getElementById('l-th').textContent = thd.toFixed(0);
  const [pn, S, csat] = pNuc(su, tc, thd);
  document.getElementById('m-cs').textContent = csat.toFixed(2);
  document.getElementById('m-sr').textContent = S.toFixed(2);
  document.getElementById('m-pn').textContent = (100 * pn).toFixed(1) + '%';
  const svg = document.getElementById('svg-nuc');
  let pts = [];
  for (let i = 0; i <= 45; i++) {{
    const si = 4.0 + i * 0.2;
    const [pi] = pNuc(si, tc, thd);
    const sx = 35 + ((si - 4.0) / 9.0) * 365;
    const sy = 155 - pi * 130;
    pts.push(sx.toFixed(1) + ',' + sy.toFixed(1));
  }}
  const cx = 35 + ((su - 4.0) / 9.0) * 365;
  const cy = 155 - pn * 130;
  svg.innerHTML = '<polyline fill="none" stroke="#148f77" stroke-width="2.2" points="' + pts.join(' ') + '"/>'
    + '<circle cx="' + cx.toFixed(1) + '" cy="' + cy.toFixed(1) + '" r="6" fill="#b03a2e" stroke="#fff" stroke-width="1.5"/>'
    + '<text x="215" y="170" font-size="10" text-anchor="middle" fill="#52606d">Serum urate (4 to 13 mg/dL)</text>'
    + '<text x="12" y="88" font-size="10" transform="rotate(-90 12 88)" text-anchor="middle" fill="#52606d">8-h P_nuc</text>';
}}
function showTab(kind, btn) {{
  document.querySelectorAll('.tab').forEach(b => b.classList.remove('active'));
  if (btn) btn.classList.add('active');
  let h = '<table><thead><tr>';
  if (kind === 'pmc') {{
    h += '<th>ADH1B</th><th>ALDH2</th><th>Cases</th><th>Controls</th><th>Case Share</th><th>OR (vs His+/Lys-)</th></tr></thead><tbody>';
    DATA.t4.forEach(r => {{ h += `<tr><td>${{r.ADH1B_His}}</td><td>${{r.ALDH2_Lys}}</td><td>${{r.gout_cases}}</td><td>${{r.controls}}</td><td>${{(100*r.case_fraction).toFixed(1)}}%</td><td>${{r.reported_OR_vs_HisPlus_LysMinus.toFixed(2)}}</td></tr>`; }});
  }} else if (kind === 'nhanes') {{
    h += '<th>SUA Bin (mg/dL)</th><th>n</th><th>Gout Cases</th><th>Weighted Gout (%)</th><th>Asymptomatic (%)</th></tr></thead><tbody>';
    DATA.nhanes.forEach(r => {{ h += `<tr><td>${{r.sua_bin_mgdl}}</td><td>${{r.n_unweighted}}</td><td>${{r.n_gout}}</td><td>${{(100*r.gout_prev_weighted).toFixed(1)}}%</td><td>${{(100*r.asymptomatic_frac_weighted).toFixed(1)}}%</td></tr>`; }});
  }} else {{
    h += '<th>PDB</th><th>Group</th><th>Complex</th><th>Res (&Aring;)</th><th>UniProt</th><th>Hygiene</th></tr></thead><tbody>';
    DATA.pdbs.forEach(r => {{ h += `<tr><td>${{r.pdb}}</td><td>${{r.group}}</td><td>${{r.label}}</td><td>${{r.res}}</td><td>${{r.unp}}</td><td>${{r.flag}}</td></tr>`; }});
  }}
  h += '</tbody></table>';
  document.getElementById('tbl-wrap').innerHTML = h;
}}
['s-et','s-gen','s-inh'].forEach(id => document.getElementById(id).addEventListener('input', updateRedox));
['s-su','s-tc','s-th'].forEach(id => document.getElementById(id).addEventListener('input', updateNuc));
updateRedox(); updateNuc(); showTab('pmc');
</script>
</body>
</html>
"""
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        fh.write(html)
    print(f"OK: Offline explorer saved ({len(html):,} bytes) -> {OUT_PATH}")


if __name__ == "__main__":
    main()
