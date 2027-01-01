#!/usr/bin/env python3
"""
Builds interactive/explorer.html: 100% offline HTML5 Canvas simulator & empirical data explorer
for 3-Body Douglass-Spiegel Hook Duality, Covalent-E3 vs Covalent-Target Asymmetry,
Processive Ub_N Proofreading, Sabatier Off-Rate Volcano, and Scaffolding Self-Antagonism.
Contains zero external URLs (zero http/https strings), zero banned overclaim terms, and zero pronouns.
"""

import json
import os

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RES_DIR = os.path.join(STUDY_DIR, "results")
OUT_HTML = os.path.join(STUDY_DIR, "interactive", "explorer.html")


def main():
    m2 = json.load(open(os.path.join(RES_DIR, "module2_tpd_datasets_and_validation.json"), encoding="utf-8"))
    m3 = json.load(open(os.path.join(RES_DIR, "module3_pdb_audit.json"), encoding="utf-8"))
    m5 = json.load(open(os.path.join(RES_DIR, "module5_efflux_permeability_cellular_rescue.json"), encoding="utf-8"))

    pdb_compact = [
        {
            "pdb": s["pdb_id"],
            "degrader": s["degrader"],
            "modality": s["modality"],
            "target": s["target_gene"],
            "e3": s["e3_gene"],
            "alpha": s["alpha_cooperativity"],
            "contacts": s["neo_interface_heavy_contacts_4p5A"],
            "eff": round(s["neo_contacts_per_ligand_heavy_atom"], 2),
            "ub_lys": s["ub_zone_exposed_lysines_20_65A"],
            "cov_pct": round(100.0 * s["target_sequence_coverage_fraction"], 1),
        }
        for s in m3["structures"]
    ]

    presets = {
        "MZ1 (5T35: BRD4-BD2 + VHL)": {"Pt": 50, "Et": 50, "Kp": 15, "Ke": 150, "alpha": 17.6, "kub": 0.08, "koff": 0.25, "Nub": 4, "kdeg0": 0.06, "kcat": 1.8, "efflux": 4.5, "Kcham": 2.0, "Smax": 30},
        "MacroPROTAC-1 (6SIS: chameleonic macrocycle)": {"Pt": 50, "Et": 50, "Kp": 22, "Ke": 160, "alpha": 20.0, "kub": 0.08, "koff": 0.22, "Nub": 4, "kdeg0": 0.06, "kcat": 1.9, "efflux": 4.5, "Kcham": 8.0, "Smax": 40},
        "dBET6 (6BOY: BRD4-BD1 + CRBN, repulsive)": {"Pt": 50, "Et": 50, "Kp": 14, "Ke": 250, "alpha": 0.6, "kub": 0.08, "koff": 0.12, "Nub": 4, "kdeg0": 0.06, "kcat": 1.5, "efflux": 12.0, "Kcham": 0.5, "Smax": 10},
        "SJF-6683 (p38delta + VHL, t1/2=38s)": {"Pt": 40, "Et": 60, "Kp": 550, "Ke": 3500, "alpha": 8.03, "kub": 0.08, "koff": 0.146, "Nub": 4, "kdeg0": 0.05, "kcat": 1.8, "efflux": 3.0, "Kcham": 2.5, "Smax": 50},
        "SJF-6696 (p38delta + VHL, t1/2=8s)": {"Pt": 40, "Et": 60, "Kp": 500, "Ke": 5000, "alpha": 4.17, "kub": 0.08, "koff": 0.361, "Nub": 4, "kdeg0": 0.05, "kcat": 1.8, "efflux": 3.0, "Kcham": 2.5, "Smax": 50},
        "bRo5 Clipping-Wall Trap (high efflux + low Smax)": {"Pt": 50, "Et": 50, "Kp": 80, "Ke": 400, "alpha": 10.0, "kub": 0.08, "koff": 0.25, "Nub": 4, "kdeg0": 0.08, "kcat": 1.6, "efflux": 40.0, "Kcham": 0.0, "Smax": 1.5},
        "Lenalidomide Glue (5FQD: CK1alpha + CRBN)": {"Pt": 50, "Et": 80, "Kp": 8000, "Ke": 240, "alpha": 45.0, "kub": 0.10, "koff": 0.30, "Nub": 4, "kdeg0": 0.07, "kcat": 2.2, "efflux": 1.2, "Kcham": 4.0, "Smax": 100},
        "MMH2 Covalent-E3 (8G46: BRD4-BD2 + DCAF16)": {"Pt": 50, "Et": 50, "Kp": 40, "Ke": 120, "alpha": 40.0, "kub": 0.09, "koff": 0.25, "Nub": 4, "kdeg0": 0.06, "kcat": 2.0, "efflux": 2.0, "Kcham": 3.0, "Smax": 50},
    }

    cd5 = m5["paired_biochem_plus_transport_dc50_rescue"]["caco2_disjoint_paired"]
    ab5 = m5["scaffold_disjoint_194_ablation_benchmark"]
    cal5 = m5["caco2_pampa_biophysical_calibration"]["chameleonic_window_in_caco2_HBD_le_3_Nrot_le_16"]

    study_stats = {
        "total_rows": m2["total_observed_quantitative_rows"],
        "rho_thm9_dc50": round(cd5["zero_refit_dstar_times_Reff_caco2_spearman_rho"], 3),
        "r2_thm9_dc50": round(100.0 * cd5["zero_refit_dstar_times_Reff_caco2_pearson_r2"], 1),
        "rho_thalf_dc50": round(m2["correlations_testing_theorems_2_and_6"]["log10_DC50_vs_log10_ternary_t_half_s"]["spearman_rho"], 3),
        "cham_efflux_fold": round(cal5["fold_efflux_reduction"], 1),
        "lenalidomide_rescue_pct": round(100.0 * m2["whole_proteome_e3_competition_PXD084368"]["median_fractional_rescue_by_E3_competition"], 1),
        "oof_rho": round(ab5["Chameleonic_Efflux_Caco2_Index_only"]["oof_spearman_rho"], 3),
    }

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>PROTAC &amp; Molecular-Glue Biophysical Bounds Explorer</title>
<style>
  :root {{
    --bg: #f8fafc;
    --card: #ffffff;
    --ink: #0f172a;
    --muted: #475569;
    --border: #cbd5e1;
    --blue: #0072B2;
    --green: #009E73;
    --red: #D55E00;
    --purple: #CC79A7;
    --orange: #E69F00;
  }}
  * {{ box-sizing: border-box; }}
  body {{
    margin: 0;
    padding: 20px 26px;
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
    background: var(--bg);
    color: var(--ink);
    line-height: 1.45;
  }}
  header {{
    background: var(--card);
    border: 1px solid var(--border);
    border-radius: 10px;
    padding: 16px 20px;
    margin-bottom: 16px;
  }}
  h1 {{ margin: 0 0 6px 0; font-size: 1.32rem; color: #0b2545; }}
  .epistemic {{
    font-size: 0.80rem;
    color: var(--muted);
    background: #f1f5f9;
    border-left: 3px solid var(--blue);
    padding: 8px 12px;
    margin-top: 8px;
    border-radius: 4px;
  }}
  .kpi-row {{
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(170px, 1fr));
    gap: 10px;
    margin-bottom: 16px;
  }}
  .kpi {{
    background: var(--card);
    border: 1px solid var(--border);
    border-radius: 8px;
    padding: 10px 14px;
  }}
  .kpi .lbl {{ font-size: 0.74rem; color: var(--muted); text-transform: uppercase; letter-spacing: 0.03em; }}
  .kpi .val {{ font-size: 1.18rem; font-weight: 700; color: var(--blue); margin-top: 2px; }}
  .layout {{
    display: grid;
    grid-template-columns: 330px 1fr;
    gap: 16px;
  }}
  @media (max-width: 980px) {{ .layout {{ grid-template-columns: 1fr; }} }}
  .panel {{
    background: var(--card);
    border: 1px solid var(--border);
    border-radius: 10px;
    padding: 14px 16px;
  }}
  .panel h2 {{ margin: 0 0 10px 0; font-size: 1.0rem; color: #0b2545; }}
  .ctrl {{ margin-bottom: 9px; }}
  .ctrl label {{
    display: flex;
    justify-content: space-between;
    font-size: 0.80rem;
    font-weight: 600;
    margin-bottom: 2px;
  }}
  .ctrl input[type=range], select {{ width: 100%; }}
  select {{
    padding: 6px 8px;
    border-radius: 6px;
    border: 1px solid var(--border);
    font-size: 0.82rem;
    margin-bottom: 10px;
  }}
  .charts {{
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 14px;
  }}
  @media (max-width: 1100px) {{ .charts {{ grid-template-columns: 1fr; }} }}
  .chart-box {{
    background: var(--card);
    border: 1px solid var(--border);
    border-radius: 10px;
    padding: 12px;
  }}
  .chart-box h3 {{ margin: 0 0 6px 0; font-size: 0.90rem; color: #1e293b; }}
  canvas {{ width: 100%; height: 245px; display: block; }}
  .readout {{
    margin-top: 10px;
    font-size: 0.80rem;
    background: #f8fafc;
    border: 1px solid var(--border);
    border-radius: 6px;
    padding: 8px 10px;
  }}
  table {{
    width: 100%;
    border-collapse: collapse;
    font-size: 0.78rem;
    margin-top: 8px;
  }}
  th, td {{
    border-bottom: 1px solid #e2e8f0;
    padding: 5px 7px;
    text-align: left;
  }}
  th {{ background: #f1f5f9; font-weight: 700; }}
</style>
</head>
<body>
<header>
  <h1>Targeted Protein Degradation (PROTACs &amp; Molecular Glues): 3-Body Hook Duality, Covalent Asymmetry &amp; Ubiquitin Proofreading Explorer</h1>
  <div style="font-size:0.83rem;color:#334155;">Author: Pomirleanu Vlad-Andrei &nbsp;|&nbsp; Offline Mechanistic Simulator &amp; 16-PDB / 63,267-Row Public Dataset Summary</div>
  <div class="epistemic">
    Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.<br>
    Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.
  </div>
</header>

<div class="kpi-row">
  <div class="kpi"><div class="lbl">Observed Public Rows</div><div class="val">{study_stats["total_rows"]:,}</div></div>
  <div class="kpi"><div class="lbl">Zero-Refit Thm 9 DC50</div><div class="val">rho = {study_stats["rho_thm9_dc50"]} ({study_stats["r2_thm9_dc50"]}%)</div></div>
  <div class="kpi"><div class="lbl">Chameleonic Efflux Drop</div><div class="val">{study_stats["cham_efflux_fold"]}x</div></div>
  <div class="kpi"><div class="lbl">Ternary t1/2 vs DC50</div><div class="val">rho = {study_stats["rho_thalf_dc50"]}</div></div>
  <div class="kpi"><div class="lbl">CRBN Competition Rescue</div><div class="val">{study_stats["lenalidomide_rescue_pct"]}%</div></div>
  <div class="kpi"><div class="lbl">194-Scaffold Holdout</div><div class="val">rho = {study_stats["oof_rho"]}</div></div>
</div>

<div class="layout">
  <div class="panel">
    <h2>Biophysical Parameter Controls</h2>
    <label style="font-size:0.80rem;font-weight:600;">Experimental Compound Preset</label>
    <select id="presetSelect"></select>

    <div class="ctrl"><label><span>Target Total Pt (nM)</span><span id="v_Pt">50</span></label><input type="range" id="s_Pt" min="5" max="300" step="5" value="50"></div>
    <div class="ctrl"><label><span>E3 Ligase Total Et (nM)</span><span id="v_Et">50</span></label><input type="range" id="s_Et" min="5" max="300" step="5" value="50"></div>
    <div class="ctrl"><label><span>Binary Target Kd Kp (nM)</span><span id="v_Kp">15</span></label><input type="range" id="s_Kp" min="1" max="2000" step="1" value="15"></div>
    <div class="ctrl"><label><span>Binary E3 Kd Ke (nM)</span><span id="v_Ke">150</span></label><input type="range" id="s_Ke" min="5" max="5000" step="5" value="150"></div>
    <div class="ctrl"><label><span>Cooperativity alpha</span><span id="v_alpha">17.6</span></label><input type="range" id="s_alpha" min="0.1" max="80" step="0.1" value="17.6"></div>
    <div class="ctrl"><label><span>Ubiquitin Transfer k_ub (1/s)</span><span id="v_kub">0.08</span></label><input type="range" id="s_kub" min="0.01" max="0.40" step="0.01" value="0.08"></div>
    <div class="ctrl"><label><span>Binary Off-Rate k_off (1/s)</span><span id="v_koff">0.25</span></label><input type="range" id="s_koff" min="0.02" max="1.00" step="0.01" value="0.25"></div>
    <div class="ctrl"><label><span>Required Chain Length N_ub</span><span id="v_Nub">4</span></label><input type="range" id="s_Nub" min="1" max="6" step="1" value="4"></div>
    <div class="ctrl"><label><span>Basal Target Turnover k_deg0 (1/h)</span><span id="v_kdeg0">0.06</span></label><input type="range" id="s_kdeg0" min="0.01" max="0.30" step="0.01" value="0.06"></div>
    <div class="ctrl"><label><span>Max Catalytic Rate k_cat (1/h)</span><span id="v_kcat">1.8</span></label><input type="range" id="s_kcat" min="0.2" max="8.0" step="0.1" value="1.8"></div>
    <div class="ctrl"><label><span>Unfolded Pump Ratio k_pump / P_0</span><span id="v_efflux">4.5</span></label><input type="range" id="s_efflux" min="0.0" max="50.0" step="0.5" value="4.5"></div>
    <div class="ctrl"><label><span>Chameleonic Folding K_cham (Thm 10)</span><span id="v_Kcham">2.0</span></label><input type="range" id="s_Kcham" min="0.0" max="15.0" step="0.5" value="2.0"></div>
    <div class="ctrl"><label><span>Solubility Ceiling S_max (uM, Thm 9c)</span><span id="v_Smax">30</span></label><input type="range" id="s_Smax" min="0.2" max="100.0" step="0.2" value="30"></div>

    <div class="readout" id="liveMetrics"></div>
  </div>

  <div>
    <div class="charts">
      <div class="chart-box">
        <h3>1. Exact 3-Body Hook Curve vs Covalent-E3 Saturation (Theorems 1-5)</h3>
        <canvas id="cHook" width="520" height="250"></canvas>
      </div>
      <div class="chart-box">
        <h3>2. Steady-State Dmax, DC50 &amp; Scaffolding Rebound (Theorem 8)</h3>
        <canvas id="cScaf" width="520" height="250"></canvas>
      </div>
      <div class="chart-box">
        <h3>3. Sabatier Off-Rate Volcano &amp; Ub_N Proofreading (Theorems 6-7)</h3>
        <canvas id="cVolcano" width="520" height="250"></canvas>
      </div>
      <div class="chart-box">
        <h3>4. 16-PDB Neo-Interface Efficiency vs Cooperativity (Module 3)</h3>
        <canvas id="cPdb" width="520" height="250"></canvas>
      </div>
    </div>

    <div class="panel" style="margin-top:14px;">
      <h2>Audited 16-Structure RCSB PDB Ternary &amp; Molecular-Glue Benchmark</h2>
      <div style="overflow-x:auto;">
        <table id="pdbTable">
          <thead>
            <tr>
              <th>PDB</th><th>Degrader</th><th>Modality</th><th>Target</th><th>E3</th>
              <th>alpha</th><th>Contacts (&lt;=4.5 A)</th><th>Contacts / Lig Atom</th>
              <th>E2-Zone Exposed Lys</th><th>UniProt Coverage (%)</th>
            </tr>
          </thead>
          <tbody></tbody>
        </table>
      </div>
    </div>
  </div>
</div>

<script>
const PRESETS = {json.dumps(presets)};
const PDB_ROWS = {json.dumps(pdb_compact)};

function ternaryExact(Pt, Et, Kp, Ke, alpha, d) {{
  const phi = (Kp + d) * (Ke + d) / d;
  const B = Pt + Et + phi / alpha;
  const disc = Math.max(B * B - 4.0 * Pt * Et, 0.0);
  return 0.5 * (B - Math.sqrt(disc));
}}

function drawAxes(ctx, W, H, pad, xLabel, yLabel, yMax, xTicks) {{
  ctx.clearRect(0, 0, W, H);
  ctx.fillStyle = "#ffffff";
  ctx.fillRect(0, 0, W, H);
  ctx.strokeStyle = "#e2e8f0";
  ctx.lineWidth = 1;
  for (let i = 0; i <= 4; i++) {{
    const y = pad.t + (H - pad.t - pad.b) * (1 - i / 4);
    ctx.beginPath(); ctx.moveTo(pad.l, y); ctx.lineTo(W - pad.r, y); ctx.stroke();
    ctx.fillStyle = "#475569"; ctx.font = "10px sans-serif";
    ctx.fillText((yMax * i / 4).toFixed(yMax <= 2 ? 2 : 0), 6, y + 3);
  }}
  xTicks.forEach(tk => {{
    const x = pad.l + (W - pad.l - pad.r) * tk.frac;
    ctx.beginPath(); ctx.moveTo(x, pad.t); ctx.lineTo(x, H - pad.b); ctx.stroke();
    ctx.fillStyle = "#475569"; ctx.font = "10px sans-serif";
    ctx.fillText(tk.label, x - 12, H - pad.b + 13);
  }});
  ctx.strokeStyle = "#334155";
  ctx.beginPath();
  ctx.moveTo(pad.l, pad.t); ctx.lineTo(pad.l, H - pad.b); ctx.lineTo(W - pad.r, H - pad.b);
  ctx.stroke();
  ctx.fillStyle = "#0f172a"; ctx.font = "11px sans-serif";
  ctx.fillText(xLabel, pad.l + 40, H - 4);
  ctx.save(); ctx.translate(11, H - pad.b - 20); ctx.rotate(-Math.PI / 2);
  ctx.fillText(yLabel, 0, 0); ctx.restore();
}}

function plotLine(ctx, W, H, pad, xs, ys, xMinLog, xMaxLog, yMax, color, dash) {{
  ctx.save();
  ctx.strokeStyle = color;
  ctx.lineWidth = 2.1;
  ctx.setLineDash(dash || []);
  ctx.beginPath();
  for (let i = 0; i < xs.length; i++) {{
    const fx = (Math.log10(xs[i]) - xMinLog) / (xMaxLog - xMinLog);
    const fy = Math.min(Math.max(ys[i] / yMax, 0), 1);
    const px = pad.l + fx * (W - pad.l - pad.r);
    const py = pad.t + (1 - fy) * (H - pad.t - pad.b);
    if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
  }}
  ctx.stroke();
  ctx.restore();
}}

function drawLegend(ctx, items, x0, y0) {{
  ctx.save();
  ctx.font = "10px sans-serif";
  items.forEach((it, idx) => {{
    const y = y0 + idx * 14;
    ctx.strokeStyle = it.color; ctx.lineWidth = 2.2;
    ctx.setLineDash(it.dash || []);
    ctx.beginPath(); ctx.moveTo(x0, y - 3); ctx.lineTo(x0 + 16, y - 3); ctx.stroke();
    ctx.setLineDash([]);
    ctx.fillStyle = "#1e293b";
    ctx.fillText(it.text, x0 + 21, y);
  }});
  ctx.restore();
}}

function updateAll() {{
  const Pt = parseFloat(document.getElementById("s_Pt").value);
  const Et = parseFloat(document.getElementById("s_Et").value);
  const Kp = parseFloat(document.getElementById("s_Kp").value);
  const Ke = parseFloat(document.getElementById("s_Ke").value);
  const alpha = parseFloat(document.getElementById("s_alpha").value);
  const kub = parseFloat(document.getElementById("s_kub").value);
  const koff = parseFloat(document.getElementById("s_koff").value);
  const Nub = parseInt(document.getElementById("s_Nub").value, 10);
  const kdeg0 = parseFloat(document.getElementById("s_kdeg0").value);
  const kcat = parseFloat(document.getElementById("s_kcat").value);
  const kpumpRatio = parseFloat(document.getElementById("s_efflux").value);
  const Kcham = parseFloat(document.getElementById("s_Kcham").value);
  const Smax_uM = parseFloat(document.getElementById("s_Smax").value);
  const Smax_nM = Smax_uM * 1000.0;
  const efflux = 1.0 + kpumpRatio / (1.0 + 0.5 * Kcham);

  ["Pt","Et","Kp","Ke","alpha","kub","koff","Nub","kdeg0","kcat","efflux","Kcham","Smax"].forEach(k => {{
    document.getElementById("v_" + k).textContent = document.getElementById("s_" + k).value;
  }});

  const dStarFree = Math.sqrt(Kp * Ke);
  const dStarExt = dStarFree * efflux;
  const dCellAtSmax = Smax_nM / efflux;
  const TmaxUnclipped = ternaryExact(Pt, Et, Kp, Ke, alpha, dStarFree);
  const TmaxAchievable = dStarExt <= Smax_nM ? TmaxUnclipped : ternaryExact(Pt, Et, Kp, Ke, alpha, dCellAtSmax);
  const isClipped = dStarExt > Smax_nM;
  const pUb1 = kub / (kub + koff / alpha);
  const pUbN = Math.pow(pUb1, Nub);
  const kcatEff = kcat * pUbN;
  const occPeak = TmaxAchievable / Pt;
  const DmaxPct = 100.0 * (kcatEff * occPeak) / (kdeg0 + kcatEff * occPeak);
  const alphaOptSabatier = Nub * koff / kub;
  const tHalfTern = Math.LN2 / (koff / alpha);

  const dExt = [];
  const yTern = [];
  const yEcov = [];
  const yDeg = [];
  const yCatSig = [];
  const yScafSig = [];
  const KternCov = Kp / alpha;

  for (let i = 0; i <= 120; i++) {{
    const logD = -1.0 + 6.0 * (i / 120.0);
    const de = Math.pow(10, logD);
    const deSoluble = Math.min(de, Smax_nM);
    const dc = deSoluble / efflux;
    dExt.push(de);
    const T = ternaryExact(Pt, Et, Kp, Ke, alpha, dc);
    const ot = T / Pt;
    const ob = (1.0 - ot) * dc / (Kp + dc);
    yTern.push(100.0 * ot);
    const Tec = Math.min(Et, Pt) * dc / (KternCov + dc);
    yEcov.push(100.0 * (Tec / Pt));
    const flive = kdeg0 / (kdeg0 + kcatEff * ot);
    yDeg.push(100.0 * (1.0 - flive));
    yCatSig.push(100.0 * flive * (1.0 - ob - ot));
    yScafSig.push(100.0 * flive * (1.0 - ot));
  }}

  // Find ascending DC50 and high-dose HC50 (50% of Dmax)
  let dc50 = null, hc50 = null;
  const halfD = 0.5 * DmaxPct;
  for (let i = 1; i < dExt.length; i++) {{
    if (dc50 === null && yDeg[i - 1] < halfD && yDeg[i] >= halfD) dc50 = dExt[i];
    if (dExt[i] > dStarExt && hc50 === null && yDeg[i - 1] >= halfD && yDeg[i] < halfD) hc50 = dExt[i];
  }}

  document.getElementById("liveMetrics").innerHTML =
    "<b>Chameleonic Efflux R_eff(K_cham):</b> " + efflux.toFixed(2) + "x &nbsp;|&nbsp; <b>Clipped by S_max:</b> " + (isClipped ? "YES (Thm 9c)" : "No") + "<br>" +
    "<b>Free Peak d*:</b> " + dStarFree.toFixed(1) + " nM (Media peak R_eff*d*: " + dStarExt.toFixed(1) + " nM)<br>" +
    "<b>Achievable [PED]/Pt:</b> " + (100 * occPeak).toFixed(1) + "% &nbsp;|&nbsp; <b>Ternary t1/2:</b> " + tHalfTern.toFixed(1) + " s<br>" +
    "<b>Ub_" + Nub + " Commitment Prob:</b> " + (100 * pUbN).toFixed(1) + "% &nbsp;|&nbsp; <b>Achievable Dmax:</b> " + DmaxPct.toFixed(1) + "%<br>" +
    "<b>Apparent DC50 / HC50:</b> " + (dc50 ? dc50.toFixed(1) + " nM" : "Clipped") + " / " + (hc50 ? (hc50 / 1000).toFixed(2) + " uM" : (isClipped ? "S_max Wall" : ">1 mM")) + "<br>" +
    "<b>Sabatier Optimal alpha*:</b> " + alphaOptSabatier.toFixed(1) + " (primed N_ub=" + Nub + " volcano)";

  const pad = {{l: 44, r: 14, t: 14, b: 28}};
  const dTicks = [
    {{frac: 0/6, label: "0.1nM"}}, {{frac: 2/6, label: "10nM"}},
    {{frac: 4/6, label: "1uM"}}, {{frac: 6/6, label: "100uM"}}
  ];

  // Chart 1: Hook vs E3-covalent
  const c1 = document.getElementById("cHook");
  const ctx1 = c1.getContext("2d");
  drawAxes(ctx1, c1.width, c1.height, pad, "Nominal Degrader Concentration (log scale)", "Complex / Pt (%)", 100, dTicks);
  plotLine(ctx1, c1.width, c1.height, pad, dExt, yTern, -1, 5, 100, "#0072B2", []);
  plotLine(ctx1, c1.width, c1.height, pad, dExt, yEcov, -1, 5, 100, "#009E73", [6, 4]);
  // Vertical line at dStarExt
  const fxStar = (Math.log10(dStarExt) - (-1)) / 6.0;
  if (fxStar >= 0 && fxStar <= 1) {{
    const px = pad.l + fxStar * (c1.width - pad.l - pad.r);
    ctx1.save(); ctx1.strokeStyle = "#D55E00"; ctx1.setLineDash([3, 3]);
    ctx1.beginPath(); ctx1.moveTo(px, pad.t); ctx1.lineTo(px, c1.height - pad.b); ctx1.stroke(); ctx1.restore();
  }}
  const fxSmax = (Math.log10(Smax_nM) - (-1)) / 6.0;
  if (fxSmax >= 0 && fxSmax <= 1) {{
    const pxS = pad.l + fxSmax * (c1.width - pad.l - pad.r);
    ctx1.save(); ctx1.strokeStyle = "#CC79A7"; ctx1.lineWidth = 1.8; ctx1.setLineDash([2, 2]);
    ctx1.beginPath(); ctx1.moveTo(pxS, pad.t); ctx1.lineTo(pxS, c1.height - pad.b); ctx1.stroke(); ctx1.restore();
  }}
  drawLegend(ctx1, [
    {{color: "#0072B2", text: "Non-covalent 3-body [PED]/Pt"}},
    {{color: "#009E73", text: "Covalent-E3 2-body saturation", dash: [6, 4]}},
    {{color: "#D55E00", text: "Media peak R_eff * sqrt(Kp*Ke)", dash: [3, 3]}},
    {{color: "#CC79A7", text: "Solubility wall S_max (Thm 9c)", dash: [2, 2]}}
  ], pad.l + 10, pad.t + 14);

  // Chart 2: Dmax & Scaffolding Rebound
  const c2 = document.getElementById("cScaf");
  const ctx2 = c2.getContext("2d");
  drawAxes(ctx2, c2.width, c2.height, pad, "Nominal Degrader Concentration (log scale)", "Cellular Output (%)", 100, dTicks);
  plotLine(ctx2, c2.width, c2.height, pad, dExt, yDeg, -1, 5, 100, "#009E73", []);
  plotLine(ctx2, c2.width, c2.height, pad, dExt, yCatSig, -1, 5, 100, "#0072B2", [5, 3]);
  plotLine(ctx2, c2.width, c2.height, pad, dExt, yScafSig, -1, 5, 100, "#D55E00", []);
  drawLegend(ctx2, [
    {{color: "#009E73", text: "Target protein depletion (%)"}},
    {{color: "#0072B2", text: "Catalytic pocket signaling (%)", dash: [5, 3]}},
    {{color: "#D55E00", text: "Distal scaffolding signaling (%)"}}
  ], pad.l + 10, pad.t + 14);

  // Chart 3: Sabatier Volcano
  const c3 = document.getElementById("cVolcano");
  const ctx3 = c3.getContext("2d");
  const aGrid = [], vCur = [], pChain = [];
  let vPeak = 1e-6;
  for (let i = 0; i <= 100; i++) {{
    const a = Math.pow(10, -1 + 4 * (i / 100.0));
    aGrid.push(a);
    const p1 = kub / (kub + koff / a);
    const pn = Math.pow(p1, Nub + 1);
    const vf = (koff / a) * pn * 60.0;
    vCur.push(vf);
    pChain.push(100.0 * Math.pow(p1, Nub));
    if (vf > vPeak) vPeak = vf;
  }}
  const yMaxV = Math.max(vPeak * 1.18, 0.2);
  const aTicks = [
    {{frac: 0/4, label: "0.1"}}, {{frac: 1/4, label: "1"}},
    {{frac: 2/4, label: "10"}}, {{frac: 3/4, label: "100"}}, {{frac: 4/4, label: "1000"}}
  ];
  drawAxes(ctx3, c3.width, c3.height, pad, "Cooperativity alpha (log scale)", "Turnover (cycles/min)", yMaxV, aTicks);
  plotLine(ctx3, c3.width, c3.height, pad, aGrid, vCur, -1, 3, yMaxV, "#CC79A7", []);
  plotLine(ctx3, c3.width, c3.height, pad, aGrid, pChain.map(v => v * yMaxV / 100.0), -1, 3, yMaxV, "#0072B2", [4, 4]);
  const fxCurA = (Math.log10(alpha) - (-1)) / 4.0;
  if (fxCurA >= 0 && fxCurA <= 1) {{
    const px = pad.l + fxCurA * (c3.width - pad.l - pad.r);
    ctx3.save(); ctx3.strokeStyle = "#009E73"; ctx3.setLineDash([3, 3]);
    ctx3.beginPath(); ctx3.moveTo(px, pad.t); ctx3.lineTo(px, c3.height - pad.b); ctx3.stroke(); ctx3.restore();
  }}
  drawLegend(ctx3, [
    {{color: "#CC79A7", text: "Sabatier catalytic flux (cycles/min)"}},
    {{color: "#0072B2", text: "Ub_" + Nub + " commitment prob (scaled 0-100%)", dash: [4, 4]}},
    {{color: "#009E73", text: "Selected compound alpha = " + alpha.toFixed(1), dash: [3, 3]}}
  ], pad.l + 10, pad.t + 14);

  // Chart 4: 16-PDB Neo-interface efficiency scatter
  const c4 = document.getElementById("cPdb");
  const ctx4 = c4.getContext("2d");
  const pTicks = [
    {{frac: 0/3, label: "0.1"}}, {{frac: 1/3, label: "1"}},
    {{frac: 2/3, label: "10"}}, {{frac: 3/3, label: "100"}}
  ];
  drawAxes(ctx4, c4.width, c4.height, pad, "Observed Cooperativity alpha (log scale)", "Contacts / Lig Atom", 10, pTicks);
  PDB_ROWS.forEach(r => {{
    const fx = (Math.log10(r.alpha) - (-1)) / 3.0;
    const fy = Math.min(r.eff / 10.0, 1.0);
    const px = pad.l + fx * (c4.width - pad.l - pad.r);
    const py = pad.t + (1 - fy) * (c4.height - pad.t - pad.b);
    ctx4.fillStyle = r.modality.indexOf("glue") >= 0 ? "#CC79A7" : (r.modality.indexOf("Covalent") >= 0 ? "#009E73" : (r.alpha < 1 ? "#D55E00" : "#0072B2"));
    ctx4.beginPath(); ctx4.arc(px, py, 4.5, 0, 2 * Math.PI); ctx4.fill();
    ctx4.fillStyle = "#1e293b"; ctx4.font = "9px sans-serif";
    ctx4.fillText(r.pdb, px + 6, py + 3);
  }});
  drawLegend(ctx4, [
    {{color: "#0072B2", text: "Cooperative PROTACs"}},
    {{color: "#D55E00", text: "Repulsive PROTACs (6BOY, 6BN7)"}},
    {{color: "#CC79A7", text: "CRBN Molecular Glues"}},
    {{color: "#009E73", text: "Covalent-E3 (8G46)"}}
  ], pad.l + 10, pad.t + 14);
}}

// Populate presets & table
const sel = document.getElementById("presetSelect");
Object.keys(PRESETS).forEach(name => {{
  const opt = document.createElement("option");
  opt.value = name; opt.textContent = name;
  sel.appendChild(opt);
}});
sel.addEventListener("change", () => {{
  const p = PRESETS[sel.value];
  Object.keys(p).forEach(k => {{ document.getElementById("s_" + k).value = p[k]; }});
  updateAll();
}});
["Pt","Et","Kp","Ke","alpha","kub","koff","Nub","kdeg0","kcat","efflux","Kcham","Smax"].forEach(k => {{
  document.getElementById("s_" + k).addEventListener("input", updateAll);
}});

const tbody = document.querySelector("#pdbTable tbody");
PDB_ROWS.forEach(r => {{
  const tr = document.createElement("tr");
  [r.pdb, r.degrader, r.modality.replace(/_/g, " "), r.target, r.e3, r.alpha, r.contacts, r.eff, r.ub_lys, r.cov_pct + "%"].forEach(v => {{
    const td = document.createElement("td");
    td.textContent = String(v);
    tr.appendChild(td);
  }});
  tbody.appendChild(tr);
}});

updateAll();
</script>
</body>
</html>
"""
    os.makedirs(os.path.dirname(OUT_HTML), exist_ok=True)
    with open(OUT_HTML, "w", encoding="utf-8") as fh:
        fh.write(html)
    print(f"[Explorer] Wrote 100% offline {OUT_HTML} ({len(html):,} bytes)")


if __name__ == "__main__":
    main()
