#!/usr/bin/env python3
"""Build 100% offline interactive HTML explorer (`interactive/explorer.html`) preloaded with study JSON data.

Strictly zero external URLs (`http://` or `https://`), zero first/second-person pronouns,
and zero banned overclaiming terms in visible text.
"""

from __future__ import annotations

import json
import os
import re

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RESULTS_DIR = os.path.join(STUDY_DIR, "results")
OUT_HTML = os.path.join(STUDY_DIR, "interactive", "explorer.html")


def load_json(name: str):
    return json.load(open(os.path.join(RESULTS_DIR, name), encoding="utf-8"))


def strip_urls_from_payload(obj):
    """Strip url fields from embedded JSON so the entire HTML file has zero http(s):// strings."""
    if isinstance(obj, dict):
        return {k: strip_urls_from_payload(v) for k, v in obj.items() if "url" not in k.lower()}
    if isinstance(obj, list):
        return [strip_urls_from_payload(x) for x in obj]
    if isinstance(obj, str):
        return re.sub(r"https?://\S+", "[cached-offline]", obj)
    return obj


def build_explorer() -> None:
    m1 = strip_urls_from_payload(load_json("module1_symbolic_theorems.json"))
    m2 = strip_urls_from_payload(load_json("module2_ecoli_proteome_collisions.json"))
    m3 = strip_urls_from_payload(load_json("module3_pdb_audit.json"))
    m4 = strip_urls_from_payload(load_json("module4_trna_dms_and_natural_codes.json"))
    m5 = strip_urls_from_payload(load_json("module5_translocation_pawl_and_slippery_recoding.json"))

    payload = {
        "f3_iso": m1["isoperimetric_F3_0_to_16"],
        "focal_prefixes": m2["focal_prefixes"],
        "genome_summary": m2["genome_summary"],
        "syn61": m2["syn61_recoding_impact"],
        "pdb_summary": m3["summary"],
        "pdb_structures": [
            {
                "pdb_id": s["pdb_id"],
                "group": s["group"],
                "site": s["decoding_site"],
                "codon": s["codon"],
                "res": s["resolution_A"],
                "loop_nt": s["anticodon_loop_32_38_resolved_nt"],
                "p32_38": s["d_loop_P32_P38_A"],
                "max_p": s["max_anticodon_loop_P_span_A"],
                "latch": s["d_monitoring_latch_min_A"],
                "par": s["has_paromomycin_trap"],
                "traps": list(s["trap_ligands_detected"].keys()),
            }
            for s in m3["structures"]
        ],
        "natural_codes": m4["ncbi_natural_codes_and_hamming_benchmarks"]["natural_codes_table"],
        "perm_bench": m4["ncbi_natural_codes_and_hamming_benchmarks"]["permutation_benchmark_64codon_10000"],
        "crosstalk": m4["debenedictis_2022_qtrna_atlas"]["miniature_10x10_quadruplet_code_crosstalk"],
        "dms": m4["domingo_2018_trna_dms"],
        "m5_recoding": m5["ecoli_synonymous_slippery_recoding"],
        "m5_neck": m5["qtrna_32_38_neck_epistasis"],
        "m5_pawl": m5["pdb16_translocation_pawl_and_neck_geometry"],
    }

    payload_json = json.dumps(payload, separators=(",", ":"))

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Mixed-Radix Genetic Code Capacity and H(3,4) Isoperimetric Explorer</title>
<style>
  :root {{
    --navy: #154360;
    --teal: #148f77;
    --amber: #d68910;
    --coral: #c0392b;
    --bg: #f4f6f7;
    --card: #ffffff;
    --ink: #1c2833;
    --muted: #566573;
    --border: #d5dbdb;
  }}
  * {{ box-sizing: border-box; }}
  body {{
    margin: 0;
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
    background: var(--bg);
    color: var(--ink);
    line-height: 1.48;
  }}
  header {{
    background: linear-gradient(135deg, #154360 0%, #0e6251 100%);
    color: #fff;
    padding: 1.4rem 2rem;
  }}
  header h1 {{ margin: 0 0 0.35rem 0; font-size: 1.38rem; }}
  header p {{ margin: 0.2rem 0; font-size: 0.86rem; opacity: 0.92; }}
  .container {{ max-width: 1260px; margin: 1.2rem auto; padding: 0 1.2rem 2.4rem; }}
  .kpi-grid {{
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(215px, 1fr));
    gap: 0.9rem;
    margin-bottom: 1.2rem;
  }}
  .kpi {{
    background: var(--card);
    border: 1px solid var(--border);
    border-left: 4px solid var(--teal);
    border-radius: 6px;
    padding: 0.85rem 1rem;
  }}
  .kpi .val {{ font-size: 1.38rem; font-weight: 700; color: var(--navy); }}
  .kpi .lbl {{ font-size: 0.80rem; color: var(--muted); }}
  .tabs {{ display: flex; gap: 0.5rem; margin-bottom: 1rem; flex-wrap: wrap; }}
  .tab-btn {{
    padding: 0.55rem 1.05rem;
    border: 1px solid var(--border);
    background: var(--card);
    color: var(--navy);
    font-weight: 600;
    border-radius: 5px;
    cursor: pointer;
  }}
  .tab-btn.active {{ background: var(--navy); color: #fff; border-color: var(--navy); }}
  .panel {{ display: none; background: var(--card); border: 1px solid var(--border); border-radius: 8px; padding: 1.25rem; }}
  .panel.active {{ display: block; }}
  .grid-2 {{ display: grid; grid-template-columns: 340px 1fr; gap: 1.3rem; align-items: start; }}
  @media (max-width: 860px) {{ .grid-2 {{ grid-template-columns: 1fr; }} }}
  .ctrl-group {{ margin-bottom: 0.85rem; }}
  .ctrl-group label {{ display: block; font-size: 0.84rem; font-weight: 600; margin-bottom: 0.25rem; color: var(--navy); }}
  input[type=range], select {{ width: 100%; }}
  .readout-box {{
    background: #f8f9f9;
    border: 1px solid var(--border);
    border-radius: 6px;
    padding: 0.8rem;
    font-size: 0.86rem;
    margin-top: 0.6rem;
  }}
  .readout-box div {{ margin-bottom: 0.35rem; }}
  table {{ width: 100%; border-collapse: collapse; font-size: 0.82rem; margin-top: 0.6rem; }}
  th, td {{ border-bottom: 1px solid var(--border); padding: 0.42rem 0.55rem; text-align: left; }}
  th {{ background: #eef2f3; color: var(--navy); position: sticky; top: 0; }}
  .badge {{ display: inline-block; padding: 0.12rem 0.45rem; border-radius: 4px; font-size: 0.74rem; font-weight: 600; }}
  .b-quad {{ background: #fdebd0; color: #9c640c; }}
  .b-trip {{ background: #d1f2eb; color: #0e6251; }}
  .b-trap {{ background: #fadbd8; color: #922b21; }}
  footer {{ font-size: 0.78rem; color: var(--muted); margin-top: 1.5rem; border-top: 1px solid var(--border); padding-top: 0.8rem; }}
</style>
</head>
<body>
<header>
  <h1>Mixed-Radix (Triplet + Quadruplet) Genetic Code Capacity &amp; H(3,4) Isoperimetric Explorer</h1>
  <p>Author: Pomirleanu Vlad-Andrei | Offline Interactive Study Companion (FutureHouse Millennium Problem #05 — The Quadruplet Cell)</p>
  <p>Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.</p>
</header>

<div class="container">
  <div class="kpi-grid">
    <div class="kpi"><div class="val">4 N3 + N4 &le; 256</div><div class="lbl">Exact Kraft-McMillan Mixed Capacity (Lean 4.36)</div></div>
    <div class="kpi"><div class="val">134 / 138 (97.10%)</div><div class="lbl">Standard Genetic Code vs Universal H(3,4) Ceiling</div></div>
    <div class="kpi"><div class="val">21,565 &rarr; 0</div><div class="lbl">E. coli U00096.3 Codons Cleared by Syn61 (12 Quad Channels)</div></div>
    <div class="kpi"><div class="val">3,437 &rarr; 0 (290/290)</div><div class="lbl">Essential Slippery Windows Cleared + Pawl q &le; 4.08e-4</div></div>
  </div>

  <div class="tabs">
    <button class="tab-btn active" onclick="showTab('tab1', this)">1. Kraft Capacity &amp; E. coli Yield-Survival Simulator</button>
    <button class="tab-btn" onclick="showTab('tab2', this)">2. H(3,4) Isoperimetric Ceiling &amp; 27 Natural Genetic Codes</button>
    <button class="tab-btn" onclick="showTab('tab3', this)">3. 16-PDB 70S Ribosome Audit &amp; 10-Channel qtRNA Crosstalk</button>
    <button class="tab-btn" onclick="showTab('tab4', this)">4. Slippery-Motif Recoding &amp; Two-Checkpoint EF-G Pawl</button>
  </div>

  <div id="tab1" class="panel active">
    <div class="grid-2">
      <div>
        <div class="ctrl-group">
          <label>Blanked Triplet Prefixes (b): <span id="lbl_b">3</span> (Syn61 = 3)</label>
          <input type="range" id="sl_b" min="0" max="16" value="3" oninput="updateSim()">
        </div>
        <div class="ctrl-group">
          <label>E. coli U00096.3 Essential Prefix Target:</label>
          <select id="sel_pref" onchange="updateSim()"></select>
        </div>
        <div class="ctrl-group">
          <label>Per-Site Quadruplet Efficiency (p4): <span id="lbl_p4">0.80</span></label>
          <input type="range" id="sl_p4" min="0.01" max="0.99" step="0.01" value="0.80" oninput="updateSim()">
        </div>
        <div class="ctrl-group">
          <label>Programmed ncAA Sites in Target ORF (K): <span id="lbl_K">4</span></label>
          <input type="range" id="sl_K" min="1" max="12" step="1" value="4" oninput="updateSim()">
        </div>
        <div class="ctrl-group">
          <label>Orthogonal Ribosome Cross-Loading Leak (&epsilon;): <span id="lbl_eps">0.0010</span></label>
          <input type="range" id="sl_eps" min="-5" max="-1" step="0.25" value="-3" oninput="updateSim()">
        </div>
        <div class="ctrl-group">
          <label>Background +1 Frameshift Hazard per Codon (q): <span id="lbl_q">0.0010</span></label>
          <input type="range" id="sl_q" min="-4.5" max="-2" step="0.25" value="-3" oninput="updateSim()">
        </div>
        <div class="readout-box" id="sim_readout"></div>
      </div>
      <div>
        <canvas id="cv_pareto" width="760" height="410" style="width:100%;border:1px solid var(--border);border-radius:6px;background:#fff;"></canvas>
      </div>
    </div>
  </div>

  <div id="tab2" class="panel">
    <p style="margin-top:0;font-size:0.88rem;color:var(--muted);">
      Deterministic recursive slice decomposition in H(3,4) bounds every Standard-degeneracy code at &le; 138 sense-synonymous directed edges out of 576 (144 including pooled Stop). Across all 27 active NCBI natural genetic code tables, actual sense-synonymous counts achieve 90.0% to 97.30% of each table's exact degeneracy-matched graph-isoperimetric ceiling while sitting near the &lambda;<sub>2</sub> = 4.0 spectral Dirichlet floor.
    </p>
    <div style="max-height:460px;overflow:auto;">
      <table id="tbl_codes">
        <thead>
          <tr>
            <th>NCBI ID</th>
            <th>Genetic Code Name</th>
            <th>Stops</th>
            <th>Sense Syn. Edges</th>
            <th>Exact Theorem 6 Ceiling</th>
            <th>Isoperimetric Optimality</th>
            <th>Polar-Req. Rayleigh (Floor 4.0)</th>
          </tr>
        </thead>
        <tbody></tbody>
      </table>
    </div>
  </div>

  <div id="tab3" class="panel">
    <div class="grid-2">
      <div>
        <h3 style="margin-top:0;color:var(--navy);font-size:1rem;">10-Channel All-Quadruplet Crosstalk (log10)</h3>
        <canvas id="cv_ct" width="320" height="320" style="width:100%;border:1px solid var(--border);border-radius:6px;"></canvas>
        <div class="readout-box" id="ct_summary"></div>
      </div>
      <div>
        <div style="display:flex;justify-content:space-between;align-items:center;">
          <h3 style="margin:0;color:var(--navy);font-size:1rem;">16 Experimental 70S Ribosome Structures</h3>
          <label style="font-size:0.82rem;"><input type="checkbox" id="chk_nopar" onchange="renderPdbTable()"> Exclude Paromomycin (PAR) traps</label>
        </div>
        <div style="max-height:420px;overflow:auto;">
          <table id="tbl_pdb">
            <thead>
              <tr>
                <th>PDB</th>
                <th>Class</th>
                <th>Site</th>
                <th>Codon</th>
                <th>Loop nt</th>
                <th>P32-P38 (A)</th>
                <th>Max Loop P-P (A)</th>
                <th>Latch (A)</th>
                <th>Trap Flags</th>
              </tr>
            </thead>
            <tbody></tbody>
          </table>
        </div>
      </div>
    </div>
  </div>

  <div id="tab4" class="panel">
    <div class="grid-2">
      <div>
        <div class="ctrl-group">
          <label>32-38 Anticodon-Neck Misframing (&delta;<sub>loop</sub>): <span id="lbl_dl">0.0200</span></label>
          <input type="range" id="sl_dl" min="-3.0" max="-0.7" step="0.05" value="-1.70" oninput="updatePawl()">
        </div>
        <div class="ctrl-group">
          <label>EF-G / 16S C1397-A1503 Pawl Slip (&delta;<sub>pawl</sub>): <span id="lbl_dp">0.0200</span></label>
          <input type="range" id="sl_dp" min="-3.0" max="-0.7" step="0.05" value="-1.70" oninput="updatePawl()">
        </div>
        <div class="ctrl-group">
          <label><input type="checkbox" id="chk_syn_recode" checked onchange="updatePawl()"> Apply 3,437 AA-Preserving Synonymous Edits (L<sub>slip</sub> &rarr; 0)</label>
        </div>
        <div class="readout-box" id="pawl_readout"></div>
      </div>
      <div>
        <h3 style="margin-top:0;color:var(--navy);font-size:1rem;">Top 10 Slippery-Rich E. coli K-12 Essential Genes (100% AA-Preserved Recoding)</h3>
        <div style="max-height:380px;overflow:auto;">
          <table id="tbl_slip">
            <thead>
              <tr>
                <th>Gene</th>
                <th>Locus</th>
                <th>Codons</th>
                <th>WT Slippery Windows</th>
                <th>Recoded Windows</th>
                <th>Min Synonymous Edits</th>
                <th>Predicted Full-Length Yield</th>
              </tr>
            </thead>
            <tbody></tbody>
          </table>
        </div>
      </div>
    </div>
  </div>

  <footer>
    Data caches verified by SHA-256: NCBI GenBank U00096.3 (4,300 valid ORFs, 1,334,336 codon tokens), SHIGEN PEC essential catalog (290 essential ORFs), NCBI GEO GSE99418 (4,176 tRNA DMS genotypes), eLife 76941 qtRNA atlas (2,624 loop-side variants, 236 efficiencies, 10x10 crosstalk), NCBI gc.prt (27 natural codes), and 16 RCSB PDB 70S structures.
  </footer>
</div>

<script>
const DATA = {payload_json};

function showTab(id, btn) {{
  document.querySelectorAll('.panel').forEach(p => p.classList.remove('active'));
  document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
  document.getElementById(id).classList.add('active');
  btn.classList.add('active');
}}

function initExplorer() {{
  const sel = document.getElementById('sel_pref');
  Object.keys(DATA.focal_prefixes).forEach(p => {{
    const opt = document.createElement('option');
    opt.value = p;
    const m = DATA.focal_prefixes[p].essential_prefix_tokens;
    opt.textContent = p + ' (essential prefix tokens M = ' + m + ')';
    if (p === 'AGG') opt.selected = true;
    sel.appendChild(opt);
  }});
  renderCodesTable();
  renderPdbTable();
  renderCrosstalk();
  updateSim();
  updatePawl();
}}

function updatePawl() {{
  const dl = Math.pow(10, parseFloat(document.getElementById('sl_dl').value));
  const dp = Math.pow(10, parseFloat(document.getElementById('sl_dp').value));
  const recoded = document.getElementById('chk_syn_recode').checked;
  document.getElementById('lbl_dl').textContent = dl.toFixed(4);
  document.getElementById('lbl_dp').textContent = dp.toFixed(4);

  const qRect = dl * dp;
  const qRecyc = (dl * dp) / (1.0 - dl * (1.0 - dp));
  const qHi = 0.01;
  const yMukB = recoded ? Math.pow(1 - qRecyc, 1487) : Math.pow(1 - qHi, 36) * Math.pow(1 - qRecyc, 1487 - 36);
  const yMed = recoded ? Math.pow(1 - qRecyc, 315) : Math.pow(1 - qHi, 11) * Math.pow(1 - qRecyc, 315 - 11);

  document.getElementById('pawl_readout').innerHTML =
    '<div><strong>Markov-Recycle Slippage q<sub>recycle</sub>:</strong> ' + qRecyc.toExponential(3) + ' /codon ' + (qRecyc < 5e-4 ? '<span class="badge b-trip">&lt; 5e-4 Target Met</span>' : '<span class="badge b-trap">&ge; 5e-4 Drift</span>') + '</div>' +
    '<div><strong>Feed-Forward Rectified q<sub>rectify</sub>:</strong> ' + qRect.toExponential(3) + ' /codon</div>' +
    '<div><strong>Median Essential ORF (315 cod.) Retention:</strong> ' + (100 * yMed).toFixed(2) + '%</div>' +
    '<div><strong>Longest Essential ORF (mukB, 1,487 cod.) Retention:</strong> ' + (100 * yMukB).toFixed(2) + '%</div>' +
    '<div><strong>32x38 Neck Sign Epistasis (PMC9094753):</strong> ' + DATA.m5_neck.sign_epistasis_32_38_at_A37_pct.toFixed(1) + '% (Non-WC &gt; WC p = ' + DATA.m5_neck.mannwhitney_nonWC_gt_WC_32_38_p.toExponential(2) + ')</div>';

  const tb = document.querySelector('#tbl_slip tbody');
  tb.innerHTML = '';
  DATA.m5_recoding.top_10_slippery_essential_orfs.forEach(g => {{
    const yGene = recoded
      ? Math.pow(1 - qRecyc, g.length_codons)
      : Math.pow(1 - qHi, g.wt_slippery_windows) * Math.pow(1 - qRecyc, g.length_codons - g.wt_slippery_windows);
    const tr = document.createElement('tr');
    tr.innerHTML =
      '<td><strong>' + g.gene + '</strong></td>' +
      '<td>' + g.locus_tag + '</td>' +
      '<td>' + g.length_codons + '</td>' +
      '<td>' + g.wt_slippery_windows + '</td>' +
      '<td><strong>0</strong></td>' +
      '<td>' + g.min_synonymous_codon_edits + '</td>' +
      '<td><strong>' + (100 * yGene).toFixed(2) + '%</strong></td>';
    tb.appendChild(tr);
  }});
}}

function updateSim() {{
  const b = parseInt(document.getElementById('sl_b').value, 10);
  const p4 = parseFloat(document.getElementById('sl_p4').value);
  const K = parseInt(document.getElementById('sl_K').value, 10);
  const eps = Math.pow(10, parseFloat(document.getElementById('sl_eps').value));
  const q = Math.pow(10, parseFloat(document.getElementById('sl_q').value));
  const pref = document.getElementById('sel_pref').value;

  document.getElementById('lbl_b').textContent = b;
  document.getElementById('lbl_p4').textContent = p4.toFixed(2);
  document.getElementById('lbl_K').textContent = K;
  document.getElementById('lbl_eps').textContent = eps.toExponential(2);
  document.getElementById('lbl_q').textContent = q.toExponential(2);

  const n3 = 64 - b;
  const n4Cap = 4 * b;
  const fInfo = DATA.focal_prefixes[pref];
  const mPref = fInfo.essential_prefix_tokens;
  const qMap = fInfo.essential_quad_windows_by_4th_base;
  const minQuad = Math.min(...Object.values(qMap));

  const yTarget = Math.pow(p4, K);
  const sUnblanked4 = Math.pow(1 - p4, minQuad);
  const sOrth4 = Math.pow(1 - eps * p4, minQuad);
  const lMax50 = (1.0 - 0.5) / (0.5 * q);

  document.getElementById('sim_readout').innerHTML =
    '<div><strong>Kraft-McMillan Capacity:</strong> ' + n3 + ' triplets + up to <strong>' + n4Cap + '</strong> collision-free quadruplets (4*' + n3 + ' + ' + n4Cap + ' = 256)</div>' +
    '<div><strong>Target ' + K + '-ncAA Full-Length Yield:</strong> ' + (100 * yTarget).toFixed(2) + '%</div>' +
    '<div><strong>Best 4-Base Window (' + pref + 'N) Essential Collisions:</strong> M = ' + minQuad + ' (3-base prefix M = ' + mPref + ')</div>' +
    '<div><strong>WT Unblanked Host Survival:</strong> ' + (100 * sUnblanked4).toExponential(3) + '%</div>' +
    '<div><strong>Orthogonal Ribosome (ribo-Q) Host Survival:</strong> ' + (100 * sOrth4).toFixed(3) + '%</div>' +
    '<div><strong>Blanked Prefix Survival (M = 0, e.g. Syn61):</strong> 100.000%</div>' +
    '<div><strong>Theorem 5 Viable ORF Cap (Y &ge; 50%):</strong> L<sub>max</sub> &le; ' + Math.round(lMax50) + ' codons (median E. coli essential ORF = 307 codons)</div>';

  drawParetoCanvas(K, minQuad, eps, p4);
}}

function drawParetoCanvas(K, M, eps, p4Cur) {{
  const cv = document.getElementById('cv_pareto');
  const ctx = cv.getContext('2d');
  const W = cv.width, H = cv.height;
  ctx.clearRect(0, 0, W, H);
  const padL = 62, padR = 26, padT = 34, padB = 46;
  const pw = W - padL - padR, ph = H - padT - padB;

  ctx.strokeStyle = '#aeb6bf';
  ctx.lineWidth = 1;
  ctx.beginPath();
  ctx.moveTo(padL, padT);
  ctx.lineTo(padL, padT + ph);
  ctx.lineTo(padL + pw, padT + ph);
  ctx.stroke();

  ctx.fillStyle = '#154360';
  ctx.font = 'bold 13px sans-serif';
  ctx.fillText('Target K-Site Yield vs Essential-Proteome Survival (M = ' + M + ', K = ' + K + ')', padL, 20);
  ctx.font = '12px sans-serif';
  ctx.fillText('Target Full-Length Yield Y_K (%)', padL + pw / 2 - 80, H - 10);

  for (let t = 0; t <= 100; t += 20) {{
    const x = padL + (t / 100) * pw;
    const y = padT + ph - (t / 100) * ph;
    ctx.fillStyle = '#566573';
    ctx.font = '11px sans-serif';
    ctx.fillText(t + '%', x - 10, padT + ph + 18);
    ctx.fillText(t + '%', 18, y + 4);
    ctx.strokeStyle = '#ebedef';
    ctx.beginPath();
    ctx.moveTo(padL, y);
    ctx.lineTo(padL + pw, y);
    ctx.stroke();
  }}

  // Unblanked curve
  ctx.strokeStyle = '#c0392b';
  ctx.lineWidth = 2.4;
  ctx.beginPath();
  for (let i = 0; i <= 200; i++) {{
    const p = i / 200;
    const yk = Math.pow(p, K);
    const sh = Math.pow(1 - p, Math.max(1, M));
    const px = padL + yk * pw;
    const py = padT + ph - sh * ph;
    if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
  }}
  ctx.stroke();

  // Orthogonal ribosome curve
  ctx.strokeStyle = '#148f77';
  ctx.lineWidth = 2.4;
  ctx.beginPath();
  for (let i = 0; i <= 200; i++) {{
    const p = i / 200;
    const yk = Math.pow(p, K);
    const sh = Math.pow(1 - eps * p, Math.max(1, M));
    const px = padL + yk * pw;
    const py = padT + ph - sh * ph;
    if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
  }}
  ctx.stroke();

  // Syn61 blanked horizontal line S = 100%
  ctx.strokeStyle = '#154360';
  ctx.setLineDash([6, 4]);
  ctx.beginPath();
  ctx.moveTo(padL, padT);
  ctx.lineTo(padL + pw, padT);
  ctx.stroke();
  ctx.setLineDash([]);

  // Current operating point markers
  const yCur = Math.pow(p4Cur, K);
  const sUnCur = Math.pow(1 - p4Cur, Math.max(1, M));
  const sOrCur = Math.pow(1 - eps * p4Cur, Math.max(1, M));
  [ [sUnCur, '#c0392b'], [sOrCur, '#148f77'] ].forEach(([sv, col]) => {{
    ctx.fillStyle = col;
    ctx.beginPath();
    ctx.arc(padL + yCur * pw, padT + ph - sv * ph, 5.5, 0, 2 * Math.PI);
    ctx.fill();
  }});

  // Legend
  ctx.font = '11.5px sans-serif';
  ctx.fillStyle = '#c0392b'; ctx.fillText('— WT Unblanked Wall', padL + pw - 210, padT + 26);
  ctx.fillStyle = '#148f77'; ctx.fillText('— Orthogonal Ribosome (ribo-Q)', padL + pw - 210, padT + 44);
  ctx.fillStyle = '#154360'; ctx.fillText('-- Blanked Prefix (Syn61, M=0)', padL + pw - 210, padT + 62);
}}

function renderCodesTable() {{
  const tb = document.querySelector('#tbl_codes tbody');
  tb.innerHTML = '';
  DATA.natural_codes.forEach(c => {{
    const tr = document.createElement('tr');
    tr.innerHTML =
      '<td><strong>' + c.ncbi_id + '</strong></td>' +
      '<td>' + c.name + '</td>' +
      '<td>' + c.n_stop_codons + '</td>' +
      '<td>' + c.sense_synonymous_edges + ' / 576</td>' +
      '<td>' + c.exact_sense_isoperimetric_ceiling + '</td>' +
      '<td><strong>' + c.sense_isoperimetric_optimality_pct.toFixed(2) + '%</strong></td>' +
      '<td>' + c.polar_requirement_rayleigh.toFixed(4) + '</td>';
    tb.appendChild(tr);
  }});
}}

function renderPdbTable() {{
  const noPar = document.getElementById('chk_nopar').checked;
  const tb = document.querySelector('#tbl_pdb tbody');
  tb.innerHTML = '';
  DATA.pdb_structures.filter(s => !noPar || !s.par).forEach(s => {{
    const clsBadge = s.group === 'quadruplet_frameshift'
      ? '<span class="badge b-quad">Quad / +1 FS</span>'
      : '<span class="badge b-trip">Triplet Ctrl</span>';
    const trapTxt = s.traps.length
      ? s.traps.map(t => '<span class="badge b-trap">' + t + '</span>').join(' ')
      : 'None';
    const tr = document.createElement('tr');
    tr.innerHTML =
      '<td><strong>' + s.pdb_id + '</strong></td>' +
      '<td>' + clsBadge + '</td>' +
      '<td>' + s.site + '</td>' +
      '<td>' + s.codon + '</td>' +
      '<td>' + s.loop_nt + '</td>' +
      '<td>' + (s.p32_38 !== null ? s.p32_38.toFixed(2) : '—') + '</td>' +
      '<td><strong>' + (s.max_p !== null ? s.max_p.toFixed(2) : '—') + '</strong></td>' +
      '<td>' + (s.latch !== null ? s.latch.toFixed(2) : '—') + '</td>' +
      '<td>' + trapTxt + '</td>';
    tb.appendChild(tr);
  }});
}}

function renderCrosstalk() {{
  const ct = DATA.crosstalk;
  const cv = document.getElementById('cv_ct');
  const ctx = cv.getContext('2d');
  const n = ct.n_channels;
  const pad = 54;
  const cell = (cv.width - pad - 10) / n;
  ctx.clearRect(0, 0, cv.width, cv.height);
  for (let i = 0; i < n; i++) {{
    ctx.fillStyle = '#154360';
    ctx.font = '9.5px sans-serif';
    ctx.fillText(ct.codons[i], 4, pad + i * cell + 15);
    ctx.save();
    ctx.translate(pad + i * cell + 12, pad - 5);
    ctx.rotate(-Math.PI / 3);
    ctx.fillText(ct.codons[i], 0, 0);
    ctx.restore();
    for (let j = 0; j < n; j++) {{
      const v = ct.matrix_log10[i][j];
      const norm = Math.max(0, Math.min(1, (v + 0.1) / 3.7));
      const r = Math.round(25 + 215 * norm);
      const g = Math.round(35 + 115 * Math.pow(norm, 1.5));
      const b = Math.round(90 + 50 * (1 - norm));
      ctx.fillStyle = 'rgb(' + r + ',' + g + ',' + b + ')';
      ctx.fillRect(pad + j * cell, pad + i * cell, cell - 1, cell - 1);
    }}
  }}
  document.getElementById('ct_summary').innerHTML =
    '<div><strong>Mean Cognate Specificity:</strong> ' + ct.mean_per_channel_cognate_specificity_pct.toFixed(2) + '%</div>' +
    '<div><strong>Cognate Diagonal Mean:</strong> +' + ct.cognate_diag_mean_log10.toFixed(2) + ' log10 luminescence</div>' +
    '<div><strong>Off-Target Crosstalk Mean:</strong> ' + ct.offtarget_mean_log10.toFixed(3) + ' log10 luminescence</div>';
}}

window.addEventListener('DOMContentLoaded', initExplorer);
</script>
</body>
</html>
"""
    os.makedirs(os.path.dirname(OUT_HTML), exist_ok=True)
    with open(OUT_HTML, "w", encoding="utf-8") as fh:
        fh.write(html)
    if re.search(r"https?://", html, flags=re.I):
        raise RuntimeError("External URL leaked into explorer.html!")
    print(f"[Explorer] Built 100% offline interactive explorer -> {OUT_HTML} ({len(html):,} bytes)")


if __name__ == "__main__":
    build_explorer()
