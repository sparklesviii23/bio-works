#!/usr/bin/env python3
"""Build 100% offline interactive HTML explorer preloaded with verified study metrics.

Zero external URLs (no http:// or https:// anywhere in output HTML), zero banned words,
and zero first/second-person pronouns in visible prose.

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RES_DIR = ROOT / "results"
OUT_HTML = ROOT / "interactive" / "explorer.html"


def strip_urls(obj):
    if isinstance(obj, dict):
        return {k: strip_urls(v) for k, v in obj.items() if k != "source_url"}
    if isinstance(obj, list):
        return [strip_urls(v) for v in obj]
    if isinstance(obj, str):
        return re.sub(r"https?://\S+", "[cached-offline-archive]", obj)
    return obj


def build_html() -> None:
    m1 = strip_urls(json.loads((RES_DIR / "module1_symbolic_theorems.json").read_text(encoding="utf-8")))
    m2 = strip_urls(json.loads((RES_DIR / "module2_dms_allostery_deconvolution.json").read_text(encoding="utf-8")))
    m3 = strip_urls(json.loads((RES_DIR / "module3_pdb_audit.json").read_text(encoding="utf-8")))
    m5 = strip_urls(json.loads((RES_DIR / "module5_contact_network_strain_allostery.json").read_text(encoding="utf-8")))

    m3_compact = {k: v for k, v in m3.items() if k != "dms_domain_residue_maps"}
    payload_json = json.dumps({"m1": m1, "m2": m2, "m3": m3_compact, "m5": m5}, separators=(",", ":"))

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Allosteric Networks vs. Folding-Destabilization Epistasis Explorer</title>
<style>
  :root {{
    --bg: #f6f8fb;
    --card: #ffffff;
    --ink: #1b2430;
    --muted: #556270;
    --blue: #0072B2;
    --orange: #D55E00;
    --green: #009E73;
    --purple: #CC79A7;
    --border: #dde3ec;
  }}
  * {{ box-sizing: border-box; }}
  body {{
    margin: 0;
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
    background: var(--bg);
    color: var(--ink);
    line-height: 1.5;
  }}
  header {{
    background: #122033;
    color: #ffffff;
    padding: 1.5rem 2rem;
    border-bottom: 4px solid var(--blue);
  }}
  header h1 {{ margin: 0 0 0.4rem 0; font-size: 1.35rem; }}
  header p {{ margin: 0.25rem 0; font-size: 0.86rem; color: #cfd8e3; }}
  .notice {{
    background: #eef4fa;
    border-left: 4px solid var(--blue);
    padding: 0.7rem 1rem;
    margin: 1rem 2rem 0 2rem;
    font-size: 0.83rem;
    color: #243447;
    border-radius: 4px;
  }}
  .tabs {{
    display: flex;
    gap: 0.5rem;
    padding: 1rem 2rem 0 2rem;
    flex-wrap: wrap;
  }}
  .tab-btn {{
    padding: 0.55rem 1.05rem;
    border: 1px solid var(--border);
    background: var(--card);
    color: var(--ink);
    border-radius: 6px 6px 0 0;
    cursor: pointer;
    font-weight: 600;
    font-size: 0.88rem;
  }}
  .tab-btn.active {{
    background: var(--blue);
    color: #ffffff;
    border-color: var(--blue);
  }}
  main {{ padding: 0 2rem 2.5rem 2rem; }}
  .panel {{
    display: none;
    background: var(--card);
    border: 1px solid var(--border);
    border-radius: 0 8px 8px 8px;
    padding: 1.4rem;
    box-shadow: 0 2px 8px rgba(0,0,0,0.04);
  }}
  .panel.active {{ display: block; }}
  .grid-2 {{
    display: grid;
    grid-template-columns: 330px 1fr;
    gap: 1.4rem;
    align-items: start;
  }}
  @media (max-width: 900px) {{
    .grid-2 {{ grid-template-columns: 1fr; }}
  }}
  .controls {{
    background: #f9fbfd;
    border: 1px solid var(--border);
    border-radius: 6px;
    padding: 1rem;
  }}
  .ctrl {{ margin-bottom: 0.85rem; }}
  .ctrl label {{
    display: flex;
    justify-content: space-between;
    font-size: 0.84rem;
    font-weight: 600;
    margin-bottom: 0.2rem;
  }}
  .ctrl input[type=range] {{ width: 100%; }}
  .kpi-row {{
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(175px, 1fr));
    gap: 0.8rem;
    margin-bottom: 1rem;
  }}
  .kpi {{
    background: #f8fafd;
    border: 1px solid var(--border);
    border-radius: 6px;
    padding: 0.7rem 0.9rem;
  }}
  .kpi .lbl {{ font-size: 0.76rem; color: var(--muted); text-transform: uppercase; letter-spacing: 0.03em; }}
  .kpi .val {{ font-size: 1.18rem; font-weight: 700; color: var(--ink); margin-top: 0.15rem; }}
  canvas {{
    width: 100%;
    height: 340px;
    border: 1px solid var(--border);
    border-radius: 6px;
    background: #ffffff;
  }}
  table {{
    width: 100%;
    border-collapse: collapse;
    font-size: 0.83rem;
    margin-top: 0.7rem;
  }}
  th, td {{
    border-bottom: 1px solid var(--border);
    padding: 0.48rem 0.6rem;
    text-align: left;
  }}
  th {{ background: #f2f5f9; font-weight: 700; }}
  .tag {{
    display: inline-block;
    padding: 0.12rem 0.45rem;
    border-radius: 4px;
    font-size: 0.74rem;
    font-weight: 600;
    background: #e6f2fa;
    color: var(--blue);
  }}
</style>
</head>
<body>
<header>
  <h1>Allosteric Networks vs. Folding-Destabilization Epistasis: Sign-Inversion, Dual-Assay &amp; 3D Contact-Graph Explorer</h1>
  <p><strong>Author:</strong> Pomirleanu Vlad-Andrei &nbsp;|&nbsp; Offline Interactive Biophysical Workbench (18 Lean Theorems + 564,534 Real Variant Observations + 16 RCSB PDB Structures)</p>
</header>

<div class="notice">
  <div><strong>Verification disclosure:</strong> Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.</div>
  <div style="margin-top:0.25rem;"><strong>Scope note:</strong> theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.</div>
</div>

<div class="tabs">
  <button class="tab-btn active" onclick="switchTab('tab1', this)">1. MWC Sign-Inversion vs. Unfolding (Thms 1-6)</button>
  <button class="tab-btn" onclick="switchTab('tab2', this)">2. Dual-Readout &amp; Thermometer Rescue (Thms 7-8)</button>
  <button class="tab-btn" onclick="switchTab('tab4', this)">3. 3D Contact-Graph Strain &amp; Struts (Thms 10-11)</button>
  <button class="tab-btn" onclick="switchTab('tab3', this)">4. Multi-Domain DMS &amp; 16-PDB Tables</button>
</div>

<main>
  <section id="tab1" class="panel active">
    <div class="grid-2">
      <div class="controls">
        <h3 style="margin-top:0;font-size:0.98rem;">Double-Mutant Cycle Parameters</h3>
        <div class="ctrl">
          <label><span>Mutant A shift factor (a)</span><span id="lbl_a">5.0</span></label>
          <input type="range" id="sl_a" min="1.2" max="15.0" step="0.1" value="5.0" oninput="drawTab1()">
        </div>
        <div class="ctrl">
          <label><span>Mutant B shift factor (b)</span><span id="lbl_b">6.0</span></label>
          <input type="range" id="sl_b" min="1.2" max="15.0" step="0.1" value="6.0" oninput="drawTab1()">
        </div>
        <div class="ctrl">
          <label><span>MWC selectivity c = Kr / Kt</span><span id="lbl_c">0.020</span></label>
          <input type="range" id="sl_c" min="0.005" max="0.300" step="0.005" value="0.020" oninput="drawTab1()">
        </div>
        <div class="ctrl">
          <label><span>Oligomer subunit count (n)</span><span id="lbl_n">4</span></label>
          <input type="range" id="sl_n" min="1" max="6" step="1" value="4" oninput="drawTab1()">
        </div>
        <p style="font-size:0.80rem;color:var(--muted);margin-bottom:0;">
          Orange curve: 3-state independent folding destabilization (ln Omega_fold &gt; 0 everywhere in Q_&gt;0, zero sign inversion).
          Blue curve: 4-state MWC conformational switch (exact sign inversion across L_crit = (c * a * b)^(-1/2)).
        </p>
      </div>
      <div>
        <div class="kpi-row">
          <div class="kpi"><div class="lbl">MWC Inversion L_crit</div><div class="val" id="kpi_lcrit">1.291</div></div>
          <div class="kpi"><div class="lbl">Monomer Affinity Ceiling (1/c)</div><div class="val" id="kpi_ceil">50.0x</div></div>
          <div class="kpi"><div class="lbl">Max Switch Amplitude (n=1)</div><div class="val" id="kpi_amp">0.753</div></div>
          <div class="kpi"><div class="lbl">Rubin-Changeux Hill Max n_H</div><div class="val" id="kpi_hill">2.700</div></div>
        </div>
        <canvas id="cv_mwc" width="820" height="340"></canvas>
      </div>
    </div>
  </section>

  <section id="tab2" class="panel">
    <div class="grid-2">
      <div class="controls">
        <h3 style="margin-top:0;font-size:0.98rem;">Deconvolution Decoder Inputs</h3>
        <div class="ctrl">
          <label><span>Basal unfolded ratio (x0)</span><span id="lbl_x0">0.25</span></label>
          <input type="range" id="sl_x0" min="0.02" max="3.00" step="0.02" value="0.25" oninput="drawTab2()">
        </div>
        <div class="ctrl">
          <label><span>Intrinsic Kd / [L]</span><span id="lbl_kd">0.60</span></label>
          <input type="range" id="sl_kd" min="0.05" max="4.00" step="0.05" value="0.60" oninput="drawTab2()">
        </div>
        <div class="ctrl">
          <label><span>True folding factor (a)</span><span id="lbl_ta">6.0</span></label>
          <input type="range" id="sl_ta" min="0.3" max="15.0" step="0.1" value="6.0" oninput="drawTab2()">
        </div>
        <div class="ctrl">
          <label><span>True intrinsic binding factor (beta)</span><span id="lbl_tb">1.8</span></label>
          <input type="range" id="sl_tb" min="0.3" max="8.0" step="0.1" value="1.8" oninput="drawTab2()">
        </div>
        <div class="ctrl">
          <label><span>Thermometer bg shift (alpha_bg)</span><span id="lbl_bg">10.0</span></label>
          <input type="range" id="sl_bg" min="1.5" max="25.0" step="0.5" value="10.0" oninput="drawTab2()">
        </div>
      </div>
      <div>
        <div class="kpi-row">
          <div class="kpi"><div class="lbl">1-Bg Apparent Kd Ratio (r0)</div><div class="val" id="kpi_r0">--</div></div>
          <div class="kpi"><div class="lbl">Thermometer Bg Ratio (r1)</div><div class="val" id="kpi_r1">--</div></div>
          <div class="kpi"><div class="lbl">Thm 7 Dual-Decoded (Kd_mut, x_mut)</div><div class="val" id="kpi_dual">--</div></div>
          <div class="kpi"><div class="lbl">Thm 8 2-Bg Decoded (beta, a)</div><div class="val" id="kpi_th8">--</div></div>
        </div>
        <canvas id="cv_gauge" width="820" height="340"></canvas>
      </div>
    </div>
  </section>

  <section id="tab4" class="panel">
    <div class="grid-2">
      <div class="controls">
        <h3 style="margin-top:0;font-size:0.98rem;">Series-Parallel Strut Relay (Thms 10-11)</h3>
        <div class="ctrl">
          <label><span>Effector switch stiffness (k_switch)</span><span id="lbl_ks">1.50</span></label>
          <input type="range" id="sl_ks" min="0.20" max="5.00" step="0.10" value="1.50" oninput="drawTab4()">
        </div>
        <div class="ctrl">
          <label><span>Buried bottleneck bridge (G_bridge)</span><span id="lbl_gb">1.20</span></label>
          <input type="range" id="sl_gb" min="0.20" max="3.50" step="0.05" value="1.20" oninput="drawTab4()">
        </div>
        <div class="ctrl">
          <label><span>Parallel surface loop 1 (G_loop1)</span><span id="lbl_gl1">1.00</span></label>
          <input type="range" id="sl_gl1" min="0.20" max="3.00" step="0.05" value="1.00" oninput="drawTab4()">
        </div>
        <div class="ctrl">
          <label><span>Parallel surface loop 2 (G_loop2)</span><span id="lbl_gl2">1.00</span></label>
          <input type="range" id="sl_gl2" min="0.20" max="3.00" step="0.05" value="1.00" oninput="drawTab4()">
        </div>
        <div class="ctrl">
          <label><span>Mutational knockdown factor (theta)</span><span id="lbl_th">0.25</span></label>
          <input type="range" id="sl_th" min="0.05" max="0.90" step="0.05" value="0.25" oninput="drawTab4()">
        </div>
      </div>
      <div>
        <div class="kpi-row">
          <div class="kpi"><div class="lbl">Bottleneck Sensitivity S_bridge</div><div class="val" id="kpi_sb">--</div></div>
          <div class="kpi"><div class="lbl">Surface Loop Sensitivity S_loop1</div><div class="val" id="kpi_sl1">--</div></div>
          <div class="kpi"><div class="lbl">G_eff After Bridge vs Loop Hit</div><div class="val" id="kpi_ghit">--</div></div>
          <div class="kpi"><div class="lbl">9-Track Mean Zero-Fit Spearman</div><div class="val" id="kpi_9tr">-0.28 -> +0.51</div></div>
        </div>
        <canvas id="cv_strain" width="820" height="235"></canvas>
        <h3 style="font-size:0.95rem;margin:0.9rem 0 0.3rem 0;">Zero-Fit 3D Heavy-Atom Contact-Graph Laplacian Benchmark Across 9 Tracks <span class="tag">[OBSERVED DATA]</span></h3>
        <table id="tbl_net">
          <thead>
            <tr>
              <th>Protein-Partner Track</th>
              <th>Distal Sites</th>
              <th>Static dCA rho</th>
              <th>Euclidean rho</th>
              <th>Zero-Fit G_eff rho</th>
              <th>Hotspot AUROC</th>
              <th>200x Rewire / Node Null</th>
            </tr>
          </thead>
          <tbody></tbody>
        </table>
      </div>
    </div>
  </section>

  <section id="tab3" class="panel">
    <div class="kpi-row" id="emp_kpis"></div>
    <h3 style="font-size:0.98rem;margin:0.8rem 0 0.3rem 0;">Paired ddPCA &amp; Multi-Background Holdout Benchmarks <span class="tag">[OBSERVED DATA]</span></h3>
    <table id="tbl_dms">
      <thead>
        <tr>
          <th>Dataset / Domain</th>
          <th>Raw Observations</th>
          <th>Baseline Linear / 1-Bg R2</th>
          <th>Biophysical Deconvolved R2</th>
          <th>Distal Fake-Epistasis Collapse</th>
          <th>200x Spatial Null</th>
        </tr>
      </thead>
      <tbody></tbody>
    </table>

    <h3 style="font-size:0.98rem;margin:1.2rem 0 0.3rem 0;">16-Structure Paired Active (R) vs. Inactive (T) RCSB PDB Audit <span class="tag">[OBSERVED DATA]</span></h3>
    <table id="tbl_pdb">
      <thead>
        <tr>
          <th>System</th>
          <th>UniProt</th>
          <th>Active / Bound (R)</th>
          <th>Inactive / Apo (T)</th>
          <th>Shared C-alpha</th>
          <th>Global RMSD (A)</th>
          <th>Core RMSD (A)</th>
          <th>Max Delta-C-alpha</th>
        </tr>
      </thead>
      <tbody></tbody>
    </table>
  </section>
</main>

<script>
const STUDY_DATA = {payload_json};

function switchTab(id, btn) {{
  document.querySelectorAll('.panel').forEach(p => p.classList.remove('active'));
  document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
  document.getElementById(id).classList.add('active');
  btn.classList.add('active');
  if (id === 'tab1') drawTab1();
  if (id === 'tab2') drawTab2();
  if (id === 'tab4') drawTab4();
}}

function drawTab1() {{
  const a = parseFloat(document.getElementById('sl_a').value);
  const b = parseFloat(document.getElementById('sl_b').value);
  const c = parseFloat(document.getElementById('sl_c').value);
  const n = parseInt(document.getElementById('sl_n').value, 10);
  document.getElementById('lbl_a').textContent = a.toFixed(1);
  document.getElementById('lbl_b').textContent = b.toFixed(1);
  document.getElementById('lbl_c').textContent = c.toFixed(3);
  document.getElementById('lbl_n').textContent = String(n);

  const lcrit = 1.0 / Math.sqrt(c * a * b);
  const sc = Math.sqrt(c);
  const amp1 = (1.0 - sc) / (1.0 + sc);
  const hillMax = 1.0 + (n - 1) * amp1 * amp1;

  document.getElementById('kpi_lcrit').textContent = lcrit.toFixed(3);
  document.getElementById('kpi_ceil').textContent = (1.0 / c).toFixed(1) + 'x';
  document.getElementById('kpi_amp').textContent = amp1.toFixed(3);
  document.getElementById('kpi_hill').textContent = hillMax.toFixed(3);

  const cv = document.getElementById('cv_mwc');
  const ctx = cv.getContext('2d');
  const W = cv.width, H = cv.height;
  ctx.clearRect(0, 0, W, H);

  const padL = 62, padR = 24, padT = 24, padB = 42;
  const N = 260;
  const logMin = -2.5, logMax = 2.5;
  const xs = [], yFold = [], yMwc = [];
  let yMin = -0.5, yMax = 0.5;
  for (let i = 0; i <= N; i++) {{
    const lg = logMin + (logMax - logMin) * (i / N);
    const u = Math.pow(10, lg);
    const ofold = ((1 + a * b * u) * (1 + u)) / ((1 + a * u) * (1 + b * u));
    const omwc = ((1 + a * b * u) * (1 + u) * (1 + c * a * u) * (1 + c * b * u)) /
                 ((1 + a * u) * (1 + b * u) * (1 + c * a * b * u) * (1 + c * u));
    const lf = Math.log(ofold), lm = Math.log(omwc);
    xs.push(lg);
    yFold.push(lf);
    yMwc.push(lm);
    if (lf > yMax) yMax = lf;
    if (lm > yMax) yMax = lm;
    if (lm < yMin) yMin = lm;
  }}
  yMax *= 1.15;
  yMin *= 1.15;

  const mapX = lg => padL + ((lg - logMin) / (logMax - logMin)) * (W - padL - padR);
  const mapY = yv => padT + ((yMax - yv) / (yMax - yMin)) * (H - padT - padB);

  ctx.strokeStyle = '#444444';
  ctx.setLineDash([5, 4]);
  ctx.beginPath();
  ctx.moveTo(padL, mapY(0));
  ctx.lineTo(W - padR, mapY(0));
  ctx.stroke();

  const lgCrit = Math.log10(lcrit);
  if (lgCrit >= logMin && lgCrit <= logMax) {{
    ctx.strokeStyle = '#009E73';
    ctx.lineWidth = 1.6;
    ctx.beginPath();
    ctx.moveTo(mapX(lgCrit), padT);
    ctx.lineTo(mapX(lgCrit), H - padB);
    ctx.stroke();
  }}
  ctx.setLineDash([]);

  ctx.strokeStyle = '#222222';
  ctx.lineWidth = 1.1;
  ctx.beginPath();
  ctx.moveTo(padL, padT);
  ctx.lineTo(padL, H - padB);
  ctx.lineTo(W - padR, H - padB);
  ctx.stroke();

  ctx.strokeStyle = '#D55E00';
  ctx.lineWidth = 2.6;
  ctx.beginPath();
  for (let i = 0; i <= N; i++) {{
    const px = mapX(xs[i]), py = mapY(yFold[i]);
    if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
  }}
  ctx.stroke();

  ctx.strokeStyle = '#0072B2';
  ctx.lineWidth = 2.6;
  ctx.beginPath();
  for (let i = 0; i <= N; i++) {{
    const px = mapX(xs[i]), py = mapY(yMwc[i]);
    if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
  }}
  ctx.stroke();

  ctx.fillStyle = '#222222';
  ctx.font = '12px sans-serif';
  for (let e = -2; e <= 2; e++) {{
    const px = mapX(e);
    ctx.fillText('10^' + e, px - 14, H - 18);
  }}
  ctx.fillText('log10(x or L)', W / 2 - 30, H - 4);
  ctx.fillStyle = '#D55E00';
  ctx.fillText('3-State Unfolding: ln(Omega_fold) > 0 everywhere', padL + 14, padT + 18);
  ctx.fillStyle = '#0072B2';
  ctx.fillText('4-State MWC Switch: ln(Omega_MWC) inverts at L_crit', padL + 14, padT + 36);
}}

function drawTab2() {{
  const x0 = parseFloat(document.getElementById('sl_x0').value);
  const kd = parseFloat(document.getElementById('sl_kd').value);
  const a = parseFloat(document.getElementById('sl_ta').value);
  const beta = parseFloat(document.getElementById('sl_tb').value);
  const abg = parseFloat(document.getElementById('sl_bg').value);

  document.getElementById('lbl_x0').textContent = x0.toFixed(2);
  document.getElementById('lbl_kd').textContent = kd.toFixed(2);
  document.getElementById('lbl_ta').textContent = a.toFixed(1);
  document.getElementById('lbl_tb').textContent = beta.toFixed(1);
  document.getElementById('lbl_bg').textContent = abg.toFixed(1);

  const r0 = beta * (1 + a * x0) / (1 + x0);
  const r1 = beta * (1 + a * abg * x0) / (1 + abg * x0);
  const u0 = r0 * (1 + x0);
  const u1 = r1 * (1 + abg * x0);
  const betaHat = (abg * u0 - u1) / (abg - 1);
  const aHat = (u1 - u0) / (x0 * (abg * u0 - u1));

  const xMut = a * x0;
  const kdMut = beta * kd;
  const pF = 1.0 / (1.0 + xMut);
  const pB = 1.0 / (1.0 + kdMut * (1.0 + xMut));
  const xDec = (1.0 - pF) / pF;
  const kdDec = 1.0 * pF * (1.0 - pB) / pB;

  document.getElementById('kpi_r0').textContent = r0.toFixed(3) + 'x';
  document.getElementById('kpi_r1').textContent = r1.toFixed(3) + 'x';
  document.getElementById('kpi_dual').textContent = '(' + kdDec.toFixed(2) + ', ' + xDec.toFixed(2) + ')';
  document.getElementById('kpi_th8').textContent = '(' + betaHat.toFixed(2) + ', ' + aHat.toFixed(2) + ')';

  const cv = document.getElementById('cv_gauge');
  const ctx = cv.getContext('2d');
  const W = cv.width, H = cv.height;
  ctx.clearRect(0, 0, W, H);
  const padL = 62, padR = 24, padT = 24, padB = 42;
  const logMin = -2.5, logMax = 2.5, N = 220;
  const mapX = lg => padL + ((lg - logMin) / (logMax - logMin)) * (W - padL - padR);
  const mapY = pv => padT + (1.0 - pv) * (H - padT - padB);

  ctx.strokeStyle = '#222222';
  ctx.lineWidth = 1.1;
  ctx.beginPath();
  ctx.moveTo(padL, padT);
  ctx.lineTo(padL, H - padB);
  ctx.lineTo(W - padR, H - padB);
  ctx.stroke();

  const drawIso = (kdEff, col, lw, dashed) => {{
    ctx.strokeStyle = col;
    ctx.lineWidth = lw;
    ctx.setLineDash(dashed ? [6, 5] : []);
    ctx.beginPath();
    for (let i = 0; i <= N; i++) {{
      const lg = logMin + (logMax - logMin) * (i / N);
      const L = Math.pow(10, lg);
      const p = L / (L + kdEff);
      const px = mapX(lg), py = mapY(p);
      if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
    }}
    ctx.stroke();
    ctx.setLineDash([]);
  }};

  drawIso(kd * (1 + x0), '#333333', 2.0, false);
  drawIso(kdMut * (1 + xMut), '#D55E00', 3.0, false);
  drawIso((kd * r0) * (1 + x0), '#0072B2', 2.0, true);
  drawIso(kdMut * (1 + abg * xMut), '#009E73', 2.2, false);
  drawIso((kd * r0) * (1 + abg * x0), '#CC79A7', 2.2, true);

  ctx.fillStyle = '#222222';
  ctx.font = '12px sans-serif';
  ctx.fillText('Bg0 (x0): True pleiotropic mutant (orange) overlaps pure-binding twin (blue dashed)', padL + 12, padT + 18);
  ctx.fillStyle = '#009E73';
  ctx.fillText('Thermometer Bg1 (alpha_bg * x0): True mutant (green) separates from twin (purple dashed)', padL + 12, padT + 36);
}}

function drawTab4() {{
  const ks = parseFloat(document.getElementById('sl_ks').value);
  const gb = parseFloat(document.getElementById('sl_gb').value);
  const gl1 = parseFloat(document.getElementById('sl_gl1').value);
  const gl2 = parseFloat(document.getElementById('sl_gl2').value);
  const th = parseFloat(document.getElementById('sl_th').value);

  document.getElementById('lbl_ks').textContent = ks.toFixed(2);
  document.getElementById('lbl_gb').textContent = gb.toFixed(2);
  document.getElementById('lbl_gl1').textContent = gl1.toFixed(2);
  document.getElementById('lbl_gl2').textContent = gl2.toFixed(2);
  document.getElementById('lbl_th').textContent = th.toFixed(2);

  const sLoop = gl1 + gl2;
  const sBridge = sLoop / (gb + sLoop);
  const sLoop1 = (gl1 * gb) / (sLoop * (gb + sLoop));
  const gHitB = (th * gb * sLoop) / (th * gb + sLoop);
  const gHitL1 = (gb * (th * gl1 + gl2)) / (gb + th * gl1 + gl2);

  document.getElementById('kpi_sb').textContent = sBridge.toFixed(3);
  document.getElementById('kpi_sl1').textContent = sLoop1.toFixed(3);
  document.getElementById('kpi_ghit').textContent = gHitB.toFixed(2) + ' vs ' + gHitL1.toFixed(2);

  const cv = document.getElementById('cv_strain');
  const ctx = cv.getContext('2d');
  const W = cv.width, H = cv.height;
  ctx.clearRect(0, 0, W, H);
  const padL = 58, padR = 24, padT = 20, padB = 34;
  const logMin = -1.5, logMax = 1.5, N = 200;
  const mapX = lg => padL + ((lg - logMin) / (logMax - logMin)) * (W - padL - padR);
  const mapY = yv => padT + (1.0 - yv) * (H - padT - padB);

  ctx.strokeStyle = '#222222';
  ctx.lineWidth = 1.1;
  ctx.beginPath();
  ctx.moveTo(padL, padT);
  ctx.lineTo(padL, H - padB);
  ctx.lineTo(W - padR, H - padB);
  ctx.stroke();

  // Blue: E_trans / ks, Orange: normalized compliance 1 / (1 + k_local)
  ctx.strokeStyle = '#0072B2';
  ctx.lineWidth = 2.5;
  ctx.beginPath();
  for (let i = 0; i <= N; i++) {{
    const lg = logMin + (logMax - logMin) * (i / N);
    const kl = Math.pow(10, lg);
    const et = kl / (kl + ks);
    const px = mapX(lg), py = mapY(et);
    if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
  }}
  ctx.stroke();

  ctx.strokeStyle = '#D55E00';
  ctx.lineWidth = 2.2;
  ctx.setLineDash([6, 4]);
  ctx.beginPath();
  for (let i = 0; i <= N; i++) {{
    const lg = logMin + (logMax - logMin) * (i / N);
    const kl = Math.pow(10, lg);
    const comp = 1.0 / (1.0 + kl);
    const px = mapX(lg), py = mapY(comp);
    if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
  }}
  ctx.stroke();
  ctx.setLineDash([]);

  ctx.fillStyle = '#0072B2';
  ctx.font = '12px sans-serif';
  ctx.fillText('Transmitted strain E_trans / (k_switch * d^2) rises monotonically with stiffness k_local', padL + 12, padT + 16);
  ctx.fillStyle = '#D55E00';
  ctx.fillText('Normalized local compliance 1 / (1 + k_local) falls monotonically with stiffness k_local', padL + 12, padT + 34);
}}

function populateTables() {{
  const m1 = STUDY_DATA.m1;
  const m2 = STUDY_DATA.m2;
  const m3 = STUDY_DATA.m3;
  const m5 = STUDY_DATA.m5;

  const s9 = m5.summary_across_9_tracks;
  document.getElementById('kpi_9tr').textContent = s9.mean_spearman_static_dca.toFixed(2) + ' -> +' + s9.mean_spearman_laplacian_geff.toFixed(2);

  const netRows = [];
  m5.kras_6partner_distal_gt10A_tracks.forEach(t => {{
    netRows.push([
      'KRAS - ' + t.partner,
      t.n_distal_gt_10A_residues + ' (>10 A)',
      t.spearman_rho_static_delta_ca.toFixed(3),
      '+' + t.spearman_rho_euclidean_proximity.toFixed(3),
      '<strong>+' + t.spearman_rho_laplacian_effective_conductance_6GOD.toFixed(3) + '</strong> (4OBE +' + t.spearman_rho_laplacian_effective_conductance_4OBE_inactive.toFixed(3) + ')',
      t.hotspot_top25pct_auroc_laplacian_geff.toFixed(3),
      'Rewire z=+' + t.degree_preserving_rewire_200x_z_score.toFixed(2) + ' (p=' + t.degree_preserving_rewire_200x_p_value + ')'
    ]);
  }});
  m5.faure2022_domain_non_orthosteric_gt5A_tracks.forEach(t => {{
    netRows.push([
      t.domain + ' (' + t.pdb_id + ')',
      t.n_non_orthosteric_gt_5A_residues + ' (>5 A)',
      t.spearman_rho_static_delta_ca.toFixed(3),
      '+' + t.spearman_rho_euclidean_proximity.toFixed(3),
      '<strong>+' + t.spearman_rho_laplacian_effective_conductance.toFixed(3) + '</strong>',
      t.hotspot_top25pct_auroc_laplacian_geff.toFixed(3),
      'Node p=' + t.node_permutation_200x_p_value + ' (Rewire z=' + t.degree_preserving_rewire_200x_z_score.toFixed(2) + ')'
    ]);
  }});
  document.querySelector('#tbl_net tbody').innerHTML = netRows.map(r => '<tr>' + r.map(c => `<td>${{c}}</td>`).join('') + '</tr>').join('');

  const kpis = [
    ['Total Real Observations', m2.total_experimental_observations_audited.toLocaleString()],
    ['Symbolic Theorems (Residual=0)', m1.n_theorems + ' / ' + m1.n_theorems + ' (6,000 draws)'],
    ['PSD95-PDZ3 Zero-Refit R2', '-0.080 -> ' + m2.ddpca_double_mutant_deconvolution.PSD95_PDZ3.zero_refit_double_mutant_holdout.r2_3state_thermodynamic_zero_refit.toFixed(3)],
    ['GRB2-SH3 Zero-Refit R2', '0.571 -> ' + m2.ddpca_double_mutant_deconvolution.GRB2_SH3.zero_refit_double_mutant_holdout.r2_3state_thermodynamic_zero_refit.toFixed(3)],
    ['GB1 147,193-Holdout R2', '0.035 -> ' + m2.gb1_multi_background_thermometer_holdout.holdout_all_147193_multi_mutants.rung4_two_bg_global_boltzmann_plus_contact_r2.toFixed(3)],
    ['Zero-Fit KRAS-RAF1 G_eff', 'rho=+0.605 (AUROC 0.841)'],
  ];
  document.getElementById('emp_kpis').innerHTML = kpis.map(k => `<div class="kpi"><div class="lbl">${{k[0]}}</div><div class="val">${{k[1]}}</div></div>`).join('');

  const g = m2.ddpca_double_mutant_deconvolution.GRB2_SH3;
  const p = m2.ddpca_double_mutant_deconvolution.PSD95_PDZ3;
  const k = m2.kras_multi_effector_allostery_atlas;
  const gb = m2.gb1_multi_background_thermometer_holdout;
  const ts = m2.tsuboyama_cell_free_proteolysis_double_mutants;

  const dmsRows = [
    ['GRB2-SH3 (GSE184042 + 2VWF)', (g.n_abundance_variants_raw + g.n_binding_variants_raw).toLocaleString(), g.zero_refit_double_mutant_holdout.r2_linear_additive_unclipped.toFixed(3), g.zero_refit_double_mutant_holdout.r2_3state_thermodynamic_zero_refit.toFixed(3), (100 * g.spatial_epistasis_deconvolution_tiers.distal_destabilizing_gt_8A.fake_folding_collapse_fraction_of_sig).toFixed(1) + '% (destab.)', 'z=' + g.adversarial_200x_permuted_3d_distance_null.null_z_score + ' (p=' + g.adversarial_200x_permuted_3d_distance_null.empirical_p_value + ')'],
    ['PSD95-PDZ3 (GSE184042 + 1BE9)', (p.n_abundance_variants_raw + p.n_binding_variants_raw).toLocaleString(), p.zero_refit_double_mutant_holdout.r2_linear_additive_unclipped.toFixed(3), p.zero_refit_double_mutant_holdout.r2_3state_thermodynamic_zero_refit.toFixed(3), (100 * p.spatial_epistasis_deconvolution_tiers.distal_destabilizing_gt_8A.fake_folding_collapse_fraction_of_sig).toFixed(1) + '% (destab.)', 'z=' + p.adversarial_200x_permuted_3d_distance_null.null_z_score + ' (p=' + p.adversarial_200x_permuted_3d_distance_null.empirical_p_value + ', sector tail)'],
    ['KRAS 8-Assay Atlas (Weng 2024)', k.n_total_table_rows.toLocaleString(), 'Confounded 1-assay', '7-effector MoCHI ddG', '49.8% - 67.2% (>10 A)', 'z=' + k.spatial_distance_decay_200x_null.null_z_score + ' (p=' + k.spatial_distance_decay_200x_null.empirical_p_value + ')'],
    ['GB1 4-Site Multi-Bg (Wu 2016)', gb.n_total_variants.toLocaleString(), gb.holdout_all_147193_multi_mutants.rung1_wt_single_bg_multiplicative_r2.toFixed(3) + ' (LinPair -6.82)', gb.holdout_all_147193_multi_mutants.rung4_two_bg_global_boltzmann_plus_contact_r2.toFixed(3) + ' (Triples 0.725)', 'V39M 0.30x / D40G 0.33x in V54G', 'Cross-study Doubles R2=0.665'],
    ['Cell-Free Proteolysis (Tsuboyama 2023)', ts.n_double_mutant_proteolysis_measurements.toLocaleString(), '--', ts.r2_additive_dG_fold.toFixed(4) + ' (r=' + ts.pearson_r_additive_dG_fold.toFixed(4) + ')', '91.1% |dddG_fold| < 0.5 kcal/mol', '725 domain-pair grids'],
  ];
  document.querySelector('#tbl_dms tbody').innerHTML = dmsRows.map(r => '<tr>' + r.map(c => `<td>${{c}}</td>`).join('') + '</tr>').join('');

  document.querySelector('#tbl_pdb tbody').innerHTML = m3.paired_conformational_systems.map(s => `
    <tr>
      <td><strong>${{s.system_id}}</strong></td>
      <td>${{s.uniprot_id}}</td>
      <td>${{s.r_pdb_id}} (${{s.r_state_label}})</td>
      <td>${{s.t_pdb_id}} (${{s.t_state_label}})</td>
      <td>${{s.n_shared_ca_residues}}</td>
      <td>${{s.global_ca_rmsd_A.toFixed(2)}}</td>
      <td>${{s.core_ca_rmsd_A.toFixed(2)}}</td>
      <td>${{s.max_delta_ca_A.toFixed(2)}} A @ ${{s.max_delta_ca_residue}}</td>
    </tr>
  `).join('');
}}

populateTables();
drawTab1();
</script>
</body>
</html>
"""
    OUT_HTML.parent.mkdir(parents=True, exist_ok=True)
    OUT_HTML.write_text(html, encoding="utf-8")
    print(f"[Explorer] Wrote offline interactive explorer ({OUT_HTML.stat().st_size / 1024:.1f} KB)")


if __name__ == "__main__":
    build_html()
