#!/usr/bin/env python3
"""
Build 100% offline interactive HTML explorer (zero external URLs or CDNs)
for Study #36 (Solid-Tumor Immunometabolism Cold-Wall Bounds).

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
    m2 = json.load(open(os.path.join(RES_DIR, "module2_geo4_human_ici_cohorts.json"), encoding="utf-8"))
    m3 = json.load(open(os.path.join(RES_DIR, "module3_pdb12_tme_biochemistry_audit.json"), encoding="utf-8"))
    g91 = [c for c in m2["cohorts"] if c["cohort"] == "GSE91061"][0]["extra"]["paired_pre_to_on_remodeling"]

    payload = {
        "cohorts": [
            {
                "id": c["cohort"], "cancer": c["cancer_type"], "n": c["n_samples_scored"],
                "meri": round(c["composite_comparison"]["MERI_frozen_resistance"]["auroc_predict_nonresp"], 3),
                "pd1": round(c["composite_comparison"]["Neg_PD1_PDL1"]["auroc_predict_nonresp"], 3),
                "cyto": round(c["composite_comparison"]["Neg_Tpex_Cytolytic"]["auroc_predict_nonresp"], 3),
                "rho": round(c["IDO1_vs_IFNG_inducible_feedback"]["spearman_rho"], 2),
                "tdo": round(c["TDO2_parallel_bypass_fraction"]["median_TDO2_fraction"], 2),
            }
            for c in m2["cohorts"]
        ],
        "paired": g91,
        "pdbs": [
            {"pdb": r["pdb_id"], "tgt": r["target"], "lbl": r["label"], "meth": r["method"], "res": r["resolution_A"], "mut": r["engineered_mutations_annotated"]}
            for r in m3["records"]
        ],
    }
    data_json = json.dumps(payload, separators=(",", ":"), allow_nan=False)

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Solid-Tumor Immunometabolism Cold-Wall Explorer</title>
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
  svg {{ width: 100%; height: 170px; background: #fafcfe; border: 1px solid #e1e6eb; border-radius: 6px; margin-top: 8px; }}
  footer {{ font-size: 11.5px; color: #52606d; text-align: center; padding: 12px 18px 24px; }}
</style>
</head>
<body>
<header>
  <h1>Solid-Tumor Immunometabolism &amp; Checkpoint Resistance Explorer</h1>
  <p>Author: Pomirleanu Vlad-Andrei &nbsp;|&nbsp; Offline interactive companion (zero external requests) &nbsp;|&nbsp; Theoretical modeling and public-data reanalysis, not medical advice.</p>
</header>
<main>
  <div class="grid">
    <div class="card">
      <h2>MCT1 Lactate Stall &amp; Adenosine Ceiling (Theorems 1 &amp; 4)</h2>
      <label><span>Interstitial pH<sub>out</sub></span><span id="l-ph">6.50</span></label>
      <input id="s-ph" type="range" min="6.2" max="7.4" step="0.05" value="6.5">
      <label><span>Extracellular lactate L<sub>out</sub> (mM)</span><span id="l-lo">15</span></label>
      <input id="s-lo" type="range" min="1" max="30" step="1" value="15">
      <label><span>Extracellular adenosine [Ado] (&mu;M)</span><span id="l-ad">5.0</span></label>
      <input id="s-ad" type="range" min="0.1" max="20" step="0.1" value="5.0">
      <div class="metrics">
        <div class="mbox"><div class="val" id="m-lc">--</div><div class="lbl">L_crit (mM)</div></div>
        <div class="mbox"><div class="val" id="m-st">--</div><div class="lbl">MCT1 State</div></div>
        <div class="mbox"><div class="val" id="m-as">--</div><div class="lbl">A2AR Suppression</div></div>
      </div>
      <svg id="svg-mct" viewBox="0 0 420 170"></svg>
    </div>

    <div class="card">
      <h2>ECHO-301 TDO2 Bypass &amp; TOX Lock (Theorems 3 &amp; 6)</h2>
      <label><span>TDO2 / (IDO1 + TDO2) fraction</span><span id="l-td">0.40</span></label>
      <input id="s-td" type="range" min="0" max="1" step="0.05" value="0.40">
      <label><span>Epacadostat dose ([Inh]/K<sub>i</sub>)</span><span id="l-ep">100</span></label>
      <input id="s-ep" type="range" min="0" max="200" step="5" value="100">
      <label><span>Metabolic TOX-lock rate &lambda;/&delta;</span><span id="l-tx">2.0</span></label>
      <input id="s-tx" type="range" min="0.2" max="10" step="0.2" value="2.0">
      <div class="metrics">
        <div class="mbox"><div class="val" id="m-rk">--</div><div class="lbl">Residual Kyn</div></div>
        <div class="mbox"><div class="val" id="m-fp">--</div><div class="lbl">Tpex Rescue (%)</div></div>
        <div class="mbox"><div class="val" id="m-fl">--</div><div class="lbl">Bypass Floor</div></div>
      </div>
      <svg id="svg-tox" viewBox="0 0 420 170"></svg>
    </div>
  </div>

  <div class="card">
    <h2>Empirical Audit Tables [OBSERVED DATA]</h2>
    <div class="tabs">
      <button class="tab active" onclick="showTab('coh', this)">4 GEO ICI Cohorts</button>
      <button class="tab" onclick="showTab('pair', this)">GSE91061 Paired Pre&rarr;On</button>
      <button class="tab" onclick="showTab('pdb', this)">12-PDB Structural Audit</button>
    </div>
    <div id="tbl-wrap"></div>
  </div>
</main>
<footer>Machine verification checks that mathematical bounds follow logically from stated assumptions; it does not verify that those assumptions hold in living biology.</footer>
<script>
const DATA = {data_json};
function updateMct() {{
  const ph = parseFloat(document.getElementById('s-ph').value);
  const lo = parseFloat(document.getElementById('s-lo').value);
  const ad = parseFloat(document.getElementById('s-ad').value);
  document.getElementById('l-ph').textContent = ph.toFixed(2);
  document.getElementById('l-lo').textContent = lo.toFixed(0);
  document.getElementById('l-ad').textContent = ad.toFixed(1);
  const lc = 4.0 * Math.pow(10, ph - 7.2);
  const asup = 0.72 * ad / (0.70 + ad);
  document.getElementById('m-lc').textContent = lc.toFixed(2);
  document.getElementById('m-st').textContent = lo > lc ? 'STALLED' : 'ACTIVE';
  document.getElementById('m-as').textContent = (100 * asup).toFixed(1) + '%';
  const svg = document.getElementById('svg-mct');
  let pts = [];
  for (let i = 0; i <= 48; i++) {{
    const p = 6.2 + i * 0.025;
    const l = 4.0 * Math.pow(10, p - 7.2);
    const sx = 35 + ((p - 6.2) / 1.2) * 365;
    const sy = 150 - Math.min(125, l * 16);
    pts.push(sx.toFixed(1) + ',' + sy.toFixed(1));
  }}
  const cx = 35 + ((ph - 6.2) / 1.2) * 365;
  const cy = 150 - Math.min(125, lc * 16);
  svg.innerHTML = '<polyline fill="none" stroke="#b03a2e" stroke-width="2.2" points="' + pts.join(' ') + '"/>'
    + '<circle cx="' + cx.toFixed(1) + '" cy="' + cy.toFixed(1) + '" r="6" fill="#154360" stroke="#fff" stroke-width="1.5"/>'
    + '<text x="215" y="165" font-size="10" text-anchor="middle" fill="#52606d">Interstitial pH_out (6.2 to 7.4)</text>'
    + '<text x="12" y="84" font-size="10" transform="rotate(-90 12 84)" text-anchor="middle" fill="#52606d">L_crit (mM)</text>';
}}
function updateTox() {{
  const td = parseFloat(document.getElementById('s-td').value);
  const ep = parseFloat(document.getElementById('s-ep').value);
  const tx = parseFloat(document.getElementById('s-tx').value);
  document.getElementById('l-td').textContent = td.toFixed(2);
  document.getElementById('l-ep').textContent = ep.toFixed(0);
  document.getElementById('l-tx').textContent = tx.toFixed(1);
  const vi = (1 - td) * 0.75;
  const vt = td * 0.24;
  const res = (vi / (1 + ep) + vt) / (vi + vt);
  const flr = vt / (vi + vt);
  const fp = 1 / (1 + tx);
  document.getElementById('m-rk').textContent = (100 * res).toFixed(1) + '%';
  document.getElementById('m-fp').textContent = (100 * fp).toFixed(1) + '%';
  document.getElementById('m-fl').textContent = (100 * flr).toFixed(1) + '%';
  const svg = document.getElementById('svg-tox');
  let pts = [];
  for (let i = 0; i <= 50; i++) {{
    const l = 0.2 + i * 0.196;
    const f = 1 / (1 + l);
    const sx = 35 + (l / 10) * 365;
    const sy = 150 - f * 125;
    pts.push(sx.toFixed(1) + ',' + sy.toFixed(1));
  }}
  const cx = 35 + (tx / 10) * 365;
  const cy = 150 - fp * 125;
  svg.innerHTML = '<polyline fill="none" stroke="#148f77" stroke-width="2.2" points="' + pts.join(' ') + '"/>'
    + '<circle cx="' + cx.toFixed(1) + '" cy="' + cy.toFixed(1) + '" r="6" fill="#6c3483" stroke="#fff" stroke-width="1.5"/>'
    + '<text x="215" y="165" font-size="10" text-anchor="middle" fill="#52606d">TOX exhaustion pressure &lambda;/&delta;</text>'
    + '<text x="12" y="84" font-size="10" transform="rotate(-90 12 84)" text-anchor="middle" fill="#52606d">Tpex fraction</text>';
}}
function showTab(kind, btn) {{
  document.querySelectorAll('.tab').forEach(b => b.classList.remove('active'));
  if (btn) btn.classList.add('active');
  let h = '<table><thead><tr>';
  if (kind === 'coh') {{
    h += '<th>Cohort</th><th>Cancer</th><th>n</th><th>MERI</th><th>-PD1/PDL1</th><th>-Tpex/Cyto</th><th>IDO1-IFNG &rho;</th><th>TDO2 Frac</th></tr></thead><tbody>';
    DATA.cohorts.forEach(r => {{ h += `<tr><td>${{r.id}}</td><td>${{r.cancer}}</td><td>${{r.n}}</td><td>${{r.meri}}</td><td>${{r.pd1}}</td><td>${{r.cyto}}</td><td>${{r.rho}}</td><td>${{r.tdo}}</td></tr>`; }});
  }} else if (kind === 'pair') {{
    h += '<th>Gene</th><th>Pairs</th><th>Median &Delta;log2</th><th>Mean &Delta;log2</th><th>Wilcoxon p</th></tr></thead><tbody>';
    DATA.paired.forEach(r => {{ h += `<tr><td>${{r.gene}}</td><td>${{r.n_pairs}}</td><td>${{r.median_delta_log2.toFixed(3)}}</td><td>${{r.mean_delta_log2.toFixed(3)}}</td><td>${{r.wilcoxon_p.toExponential(2)}}</td></tr>`; }});
  }} else {{
    h += '<th>PDB</th><th>Target</th><th>Complex</th><th>Method</th><th>Res (&Aring;)</th><th>Mut</th></tr></thead><tbody>';
    DATA.pdbs.forEach(r => {{ h += `<tr><td>${{r.pdb}}</td><td>${{r.tgt}}</td><td>${{r.lbl}}</td><td>${{r.meth}}</td><td>${{r.res}}</td><td>${{r.mut}}</td></tr>`; }});
  }}
  h += '</tbody></table>';
  document.getElementById('tbl-wrap').innerHTML = h;
}}
['s-ph','s-lo','s-ad'].forEach(id => document.getElementById(id).addEventListener('input', updateMct));
['s-td','s-ep','s-tx'].forEach(id => document.getElementById(id).addEventListener('input', updateTox));
updateMct(); updateTox(); showTab('coh');
</script>
</body>
</html>
"""
    with open(OUT_PATH, "w", encoding="utf-8") as fh:
        fh.write(html)
    print(f"OK: Offline explorer saved ({len(html):,} bytes) -> {OUT_PATH}")


if __name__ == "__main__":
    main()
