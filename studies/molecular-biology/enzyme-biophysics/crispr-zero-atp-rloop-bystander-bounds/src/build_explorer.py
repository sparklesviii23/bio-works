#!/usr/bin/env python3
"""
Build 100% Offline Interactive HTML Explorer (interactive/explorer.html)
Preloaded with sanitized real study JSON summaries (zero external URLs, zero CDN fetches,
zero banned overclaiming words or first/second-person pronouns in visible text).
"""

import json
import os
import re

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RES_DIR = os.path.join(STUDY_DIR, "results")
OUT_HTML = os.path.join(STUDY_DIR, "interactive", "explorer.html")


def scrub_urls(obj):
    if isinstance(obj, dict):
        return {k: scrub_urls(v) for k, v in obj.items() if "url" not in k.lower()}
    if isinstance(obj, list):
        return [scrub_urls(x) for x in obj]
    if isinstance(obj, str):
        return re.sub(r"https?://\S+", "[cached-public-archive]", obj)
    return obj


def build_explorer() -> None:
    m1 = scrub_urls(json.load(open(os.path.join(RES_DIR, "module1_symbolic_theorems.json"), encoding="utf-8")))
    m2 = scrub_urls(json.load(open(os.path.join(RES_DIR, "module2_crispr_rloop_kinetics.json"), encoding="utf-8")))
    m3 = scrub_urls(json.load(open(os.path.join(RES_DIR, "module3_pdb_audit.json"), encoding="utf-8")))
    m4 = scrub_urls(json.load(open(os.path.join(RES_DIR, "module4_base_editor_bystanders.json"), encoding="utf-8")))
    m5 = scrub_urls(json.load(open(os.path.join(RES_DIR, "module5_repair_and_chromatin_rescue.json"), encoding="utf-8")))

    payload = {
        "m1_table": m1["bystander_reference_table_r_eq_1"],
        "m2_pareto": m2["hifi_checkpoint_pareto_table"],
        "m2_profiles": m2["positional_profiles_spcas9"],
        "m3_docking": m3["hnh_docking_geometry_comparison"],
        "m3_structures": [
            {
                "pdb_id": s["pdb_id"],
                "state_class": s["state_class"],
                "res": s["resolution_A"],
                "dist": s["min_catalytic_ca_to_dna_P_A"],
                "rec3": s["rec3_domain_na_contacts_lt_8p5A"],
                "traps": ", ".join(s["catalytic_trap_flags"]) if s["catalytic_trap_flags"] else "WT active",
            }
            for s in m3["structures"]
        ],
        "m4_editors": m4["by_editor_and_bystander_count"],
        "m4_narrow": m4["narrow_vs_wide_window_matched_comparison_HEK293T"],
        "m4_sample": m4["scatter_sample"][:280],
        "m5_ugi": m5["cellular_repair_partitioning"]["causal_ugi_perturbation_HEK293T_eA3A"],
        "m5_snf2h": m5["chromatin_breathing_and_atp_remodeling"]["snf2h_atp_remodeler_rescue"],
        "m5_horlbeck": m5["chromatin_breathing_and_atp_remodeling"]["horlbeck2016_in_vivo_human_chromatin"],
    }

    payload_json = json.dumps(payload, separators=(",", ":"))
    assert "http://" not in payload_json.lower() and "https://" not in payload_json.lower()

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Zero-ATP CRISPR R-Loop &amp; Base-Editor Bystander Purity Explorer</title>
<style>
  :root {{
    --bg: #f6f8fa;
    --card: #ffffff;
    --ink: #172230;
    --muted: #526173;
    --navy: #1B365D;
    --blue: #0072B2;
    --teal: #009E73;
    --amber: #D98200;
    --verm: #D55E00;
    --border: #dce3ec;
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
    background: linear-gradient(135deg, #13294B 0%, #005A8D 100%);
    color: #fff;
    padding: 1.6rem 2rem;
  }}
  header h1 {{ margin: 0 0 0.35rem 0; font-size: 1.45rem; }}
  header p {{ margin: 0.25rem 0; font-size: 0.88rem; opacity: 0.92; max-width: 1050px; }}
  .epistemic-banner {{
    background: #eef4fb;
    border-bottom: 1px solid var(--border);
    padding: 0.75rem 2rem;
    font-size: 0.82rem;
    color: #24374d;
  }}
  main {{
    max-width: 1280px;
    margin: 1.4rem auto;
    padding: 0 1.4rem 2.5rem;
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(560px, 1fr));
    gap: 1.25rem;
  }}
  .card {{
    background: var(--card);
    border: 1px solid var(--border);
    border-radius: 10px;
    padding: 1.2rem 1.35rem;
    box-shadow: 0 2px 6px rgba(19, 41, 75, 0.04);
  }}
  .card h2 {{
    margin: 0 0 0.65rem 0;
    font-size: 1.08rem;
    color: var(--navy);
    border-bottom: 1px solid var(--border);
    padding-bottom: 0.45rem;
  }}
  .controls {{
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 0.7rem 1rem;
    margin-bottom: 0.9rem;
  }}
  .ctrl {{ font-size: 0.83rem; }}
  .ctrl label {{ display: flex; justify-content: space-between; font-weight: 600; margin-bottom: 0.2rem; }}
  .ctrl input[type=range], .ctrl select {{ width: 100%; }}
  .metrics {{
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 0.6rem;
    margin: 0.75rem 0;
  }}
  .metric {{
    background: #f3f7fb;
    border-radius: 7px;
    padding: 0.55rem 0.7rem;
    text-align: center;
  }}
  .metric .k {{ font-size: 0.74rem; color: var(--muted); }}
  .metric .v {{ font-size: 1.12rem; font-weight: 700; color: var(--navy); margin-top: 0.15rem; }}
  svg {{
    width: 100%;
    height: 255px;
    background: #fbfcfe;
    border: 1px solid #e6ecf3;
    border-radius: 6px;
  }}
  table {{
    width: 100%;
    border-collapse: collapse;
    font-size: 0.80rem;
    margin-top: 0.6rem;
  }}
  th, td {{
    padding: 0.38rem 0.5rem;
    border-bottom: 1px solid #eaeff5;
    text-align: left;
  }}
  th {{ background: #f2f6fa; color: var(--navy); font-weight: 600; }}
  footer {{
    text-align: center;
    font-size: 0.79rem;
    color: var(--muted);
    padding: 1.2rem;
    border-top: 1px solid var(--border);
  }}
</style>
</head>
<body>
<header>
  <h1>Zero-ATP CRISPR R-Loop Proofreading &amp; Base-Editor Bystander Purity Explorer</h1>
  <p>Author: Pomirleanu Vlad-Andrei | Offline interactive calculator coupled to 29,964 NucleaSeq cleavage kinetics variants, 16 RCSB PDB structures, and BE-Hive single-molecule editing outcomes.</p>
</header>
<div class="epistemic-banner">
  <div><strong>Epistemic status:</strong> Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.</div>
  <div><strong>Scope:</strong> Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.</div>
</div>

<main>
  <section class="card">
    <h2>1. Zero-ATP R-Loop Speed-Specificity &amp; HNH Checkpoint Calculator (Theorems 1-4)</h2>
    <div class="controls">
      <div class="ctrl">
        <label><span>Mismatch Free-Energy Penalty &lambda;</span><span id="lbl-lam">40</span></label>
        <input type="range" id="sl-lam" min="2" max="200" step="1" value="40">
      </div>
      <div class="ctrl">
        <label><span>HNH Checkpoint Scaling Factor c</span><span id="lbl-c">1.0</span></label>
        <input type="range" id="sl-c" min="0.5" max="40" step="0.5" value="1.0">
      </div>
      <div class="ctrl">
        <label><span>Early Pre-Checkpoint Resistance R_pre</span><span id="lbl-rpre">0.30</span></label>
        <input type="range" id="sl-rpre" min="0.05" max="3.0" step="0.05" value="0.30">
      </div>
      <div class="ctrl">
        <label><span>Baseline Terminal Resistance R_term</span><span id="lbl-rterm">0.03</span></label>
        <input type="range" id="sl-rterm" min="0.005" max="0.50" step="0.005" value="0.03">
      </div>
    </div>
    <div class="metrics">
      <div class="metric"><div class="k">On-Target Commitment p_clv</div><div class="v" id="m-pclv">-</div></div>
      <div class="metric"><div class="k">Distal Specificity S(c)</div><div class="v" id="m-sdist">-</div></div>
      <div class="metric"><div class="k">Thm 2 Ceiling 1 + (&lambda;-1)(1-p_clv)</div><div class="v" id="m-sceil">-</div></div>
    </div>
    <svg id="svg-rloop" viewBox="0 0 540 245"></svg>
  </section>

  <section class="card">
    <h2>2. Base-Editor Single-Edit Bystander Purity Calculator (Theorems 6-8 &amp; T10)</h2>
    <div class="controls">
      <div class="ctrl">
        <label><span>Active-Window Bystander Count B</span><span id="lbl-B">1</span></label>
        <input type="range" id="sl-B" min="1" max="5" step="1" value="1">
      </div>
      <div class="ctrl">
        <label><span>Target-to-Bystander Motif Selectivity r</span><span id="lbl-r">1.0</span></label>
        <input type="range" id="sl-r" min="0.4" max="5.0" step="0.1" value="1.0">
      </div>
      <div class="ctrl">
        <label><span>Empirical BE-Hive Overlay Filter</span><span id="lbl-ed">All</span></label>
        <select id="sel-ed">
          <option value="ALL">All 4 Deaminases (HEK293T + U2OS)</option>
          <option value="eA3A-BE4">eA3A-BE4 (Narrow Selective)</option>
          <option value="ABE">ABE (Adenine Base Editor)</option>
          <option value="BE4">BE4 (Standard APOBEC1)</option>
          <option value="evoAPOBEC1-BE4">evoAPOBEC1-BE4 (Hyperwide)</option>
        </select>
      </div>
      <div class="ctrl">
        <label><span>Effective Rate Ratio &rho; = B / r</span><span id="lbl-rho">1.00</span></label>
        <input type="range" id="sl-u" min="0.01" max="0.99" step="0.01" value="0.50">
      </div>
    </div>
    <div class="metrics">
      <div class="metric"><div class="k">Deterministic Ceiling C(&rho;)</div><div class="v" id="m-ymax">-</div></div>
      <div class="metric"><div class="k">Optimal Target Edit (1 - u*)</div><div class="v" id="m-uopt">-</div></div>
      <div class="metric"><div class="k">1-Visit R-Loop Dwell Ceiling</div><div class="v" id="m-yvis">-</div></div>
    </div>
    <svg id="svg-byst" viewBox="0 0 540 245"></svg>
  </section>

  <section class="card">
    <h2>3. NucleaSeq Positional Profiles &amp; HiFi Checkpoint Summary (29,964 Variants)</h2>
    <div class="controls">
      <div class="ctrl">
        <label><span>Select SpCas9 Variant</span></label>
        <select id="sel-cas">
          <option value="wtCas9">WT SpCas9</option>
          <option value="SpCas9_HF1">SpCas9-HF1</option>
          <option value="HypaCas9">HypaCas9</option>
          <option value="eSpCas9_1_1">eSpCas9(1.1)</option>
        </select>
      </div>
    </div>
    <svg id="svg-nuc" viewBox="0 0 540 220"></svg>
    <table id="tbl-pareto">
      <thead><tr><th>Variant</th><th>Relative On-Target Speed</th><th>Seed (1-8) Mean S</th><th>Distal (17-20) Mean S</th><th>Distal Unmasking</th></tr></thead>
      <tbody></tbody>
    </table>
  </section>

  <section class="card">
    <h2>4. 16-Structure RCSB PDB 3D Docking &amp; Catalytic Trap Hygiene Summary</h2>
    <div style="max-height: 365px; overflow-y: auto;">
      <table id="tbl-pdb">
        <thead><tr><th>PDB</th><th>Conformational Class</th><th>Res (&Aring;)</th><th>His840-DNA P (&Aring;)</th><th>REC3 Contacts</th><th>Catalytic Status</th></tr></thead>
        <tbody></tbody>
      </table>
    </div>
  </section>

  <section class="card" style="grid-column: 1 / -1;">
    <h2>5. Cellular BER/UNG Repair Partitioning &amp; Active ATP Chromatin Remodeling Calculator (Theorems 9-10)</h2>
    <div class="controls">
      <div class="ctrl">
        <label><span>Target Transition Retention q_t</span><span id="lbl-qt">0.90</span></label>
        <input type="range" id="sl-qt" min="0.50" max="1.00" step="0.02" value="0.90">
      </div>
      <div class="ctrl">
        <label><span>Bystander Transition Retention q_b</span><span id="lbl-qb">0.45</span></label>
        <input type="range" id="sl-qb" min="0.05" max="1.00" step="0.02" value="0.45">
      </div>
      <div class="ctrl">
        <label><span>Stage-1 R-Loop Resistance R_1</span><span id="lbl-r1">1.50</span></label>
        <input type="range" id="sl-r1" min="0.10" max="10.0" step="0.10" value="1.50">
      </div>
      <div class="ctrl">
        <label><span>ATP Remodeler Eviction Ratio r_ev</span><span id="lbl-rev">2.00</span></label>
        <input type="range" id="sl-rev" min="0.00" max="15.0" step="0.20" value="2.00">
      </div>
    </div>
    <div class="metrics">
      <div class="metric"><div class="k">Selective BER B=1 Purity (u_sel)</div><div class="v" id="m-bersel">-</div></div>
      <div class="metric"><div class="k">2-Stage ATP Specificity S_ATP (&lambda;=25)</div><div class="v" id="m-satp">-</div></div>
      <div class="metric"><div class="k">Matched Zero-ATP Ceiling (&lambda;=25)</div><div class="v" id="m-szero2">-</div></div>
    </div>
    <p id="txt-m5-emp" style="font-size:0.82rem; color:#24374d; margin:0.4rem 0 0 0;"></p>
  </section>
</main>

<footer>
  Offline research artifact for Zero-ATP CRISPR R-Loop Proofreading, Speed-Specificity Ceiling &amp; Base-Editor Bystander Purity Bounds. Zero external network requests.
</footer>

<script>
const STUDY_DATA = {payload_json};

function renderRloop() {{
  const lam = parseFloat(document.getElementById("sl-lam").value);
  const c = parseFloat(document.getElementById("sl-c").value);
  const rpre = parseFloat(document.getElementById("sl-rpre").value);
  const rterm = parseFloat(document.getElementById("sl-rterm").value);
  document.getElementById("lbl-lam").textContent = lam.toFixed(0);
  document.getElementById("lbl-c").textContent = c.toFixed(1);
  document.getElementById("lbl-rpre").textContent = rpre.toFixed(2);
  document.getElementById("lbl-rterm").textContent = rterm.toFixed(3);

  const ron = rpre + c * rterm;
  const roff = rpre + lam * c * rterm;
  const pclv = 1.0 / (1.0 + ron);
  const sdist = (1.0 + roff) / (1.0 + ron);
  const sceil = 1.0 + (lam - 1.0) * (1.0 - pclv);

  document.getElementById("m-pclv").textContent = (pclv * 100).toFixed(1) + "%";
  document.getElementById("m-sdist").textContent = sdist.toFixed(2) + "x";
  document.getElementById("m-sceil").textContent = sceil.toFixed(2) + "x";

  const svg = document.getElementById("svg-rloop");
  const W = 540, H = 245, padL = 52, padR = 20, padT = 18, padB = 34;
  const xMap = p => padL + p * (W - padL - padR);
  const yMax = Math.max(lam, 5);
  const yMap = s => H - padB - (Math.log10(Math.max(s, 1)) / Math.log10(yMax)) * (H - padT - padB);

  let ptsCeil = [];
  for (let i = 0; i <= 100; i++) {{
    const p = i / 100.0;
    const sc = 1.0 + (lam - 1.0) * (1.0 - p);
    ptsCeil.push(`${{xMap(p).toFixed(1)}},${{yMap(sc).toFixed(1)}}`);
  }}
  let ptsTraj = [];
  for (let k = 0; k <= 80; k++) {{
    const ck = Math.pow(10, -1 + 3.0 * (k / 80.0));
    const rk = rpre + ck * rterm;
    const pk = 1.0 / (1.0 + rk);
    const sk = (1.0 + rpre + lam * ck * rterm) / (1.0 + rk);
    ptsTraj.push(`${{xMap(pk).toFixed(1)}},${{yMap(sk).toFixed(1)}}`);
  }}

  svg.innerHTML = `
    <line x1="${{padL}}" y1="${{H - padB}}" x2="${{W - padR}}" y2="${{H - padB}}" stroke="#99a8b8"/>
    <line x1="${{padL}}" y1="${{padT}}" x2="${{padL}}" y2="${{H - padB}}" stroke="#99a8b8"/>
    <polyline fill="none" stroke="#1B365D" stroke-width="2.4" points="${{ptsCeil.join(" ")}}"/>
    <polyline fill="none" stroke="#009E73" stroke-width="2.0" stroke-dasharray="5,3" points="${{ptsTraj.join(" ")}}"/>
    <circle cx="${{xMap(pclv).toFixed(1)}}" cy="${{yMap(sdist).toFixed(1)}}" r="6" fill="#D55E00" stroke="#fff" stroke-width="1.5"/>
    <text x="${{W / 2}}" y="${{H - 7}}" text-anchor="middle" font-size="11" fill="#324356">On-Target Cleavage Commitment p_clv</text>
    <text x="15" y="${{H / 2}}" transform="rotate(-90 15,${{H / 2}})" text-anchor="middle" font-size="11" fill="#324356">log10 Specificity S</text>
    <text x="${{padL + 10}}" y="${{padT + 14}}" font-size="10.5" fill="#1B365D" font-weight="bold">Solid: Thm 2 Ceiling | Dashed: Thm 4 HNH Trajectory | Dot: Active State</text>
  `;
}}

function renderBystander() {{
  const B = parseInt(document.getElementById("sl-B").value, 10);
  const r = parseFloat(document.getElementById("sl-r").value);
  const uSel = parseFloat(document.getElementById("sl-u").value);
  const edFilter = document.getElementById("sel-ed").value;

  const rho = B / r;
  document.getElementById("lbl-B").textContent = B;
  document.getElementById("lbl-r").textContent = r.toFixed(1);
  document.getElementById("lbl-ed").textContent = edFilter;
  document.getElementById("lbl-rho").textContent = rho.toFixed(2);

  const uStar = rho / (1.0 + rho);
  const yMax = (1.0 / (1.0 + rho)) * Math.pow(uStar, rho);
  const yVisit = r / Math.pow(Math.sqrt(B + r) + Math.sqrt(B), 2);

  document.getElementById("m-ymax").textContent = (yMax * 100).toFixed(2) + "%";
  document.getElementById("m-uopt").textContent = ((1.0 - uStar) * 100).toFixed(1) + "%";
  document.getElementById("m-yvis").textContent = (yVisit * 100).toFixed(2) + "%";

  const svg = document.getElementById("svg-byst");
  const W = 540, H = 245, padL = 52, padR = 20, padT = 18, padB = 34;
  const xMap = u => padL + u * (W - padL - padR);
  const yScaleMax = Math.max(0.32, yMax * 1.18);
  const yMap = y => H - padB - (Math.min(y, yScaleMax) / yScaleMax) * (H - padT - padB);

  let curvePts = [];
  for (let i = 0; i <= 100; i++) {{
    const u = i / 100.0;
    const y = (1.0 - u) * Math.pow(u, rho);
    curvePts.push(`${{xMap(u).toFixed(1)}},${{yMap(y).toFixed(1)}}`);
  }}
  const yAtU = (1.0 - uSel) * Math.pow(uSel, rho);

  let dots = "";
  for (const pt of STUDY_DATA.m4_sample) {{
    if (pt.B_window !== B) continue;
    if (edFilter !== "ALL" && pt.editor !== edFilter) continue;
    dots += `<circle cx="${{xMap(pt.u_focal_survival).toFixed(1)}}" cy="${{yMap(pt.Y_pure).toFixed(1)}}" r="3" fill="#0072B2" fill-opacity="0.45"/>`;
  }}

  svg.innerHTML = `
    <line x1="${{padL}}" y1="${{H - padB}}" x2="${{W - padR}}" y2="${{H - padB}}" stroke="#99a8b8"/>
    <line x1="${{padL}}" y1="${{padT}}" x2="${{padL}}" y2="${{H - padB}}" stroke="#99a8b8"/>
    ${{dots}}
    <polyline fill="none" stroke="#1B365D" stroke-width="2.4" points="${{curvePts.join(" ")}}"/>
    <circle cx="${{xMap(uStar).toFixed(1)}}" cy="${{yMap(yMax).toFixed(1)}}" r="5.5" fill="#009E73" stroke="#fff" stroke-width="1.3"/>
    <circle cx="${{xMap(uSel).toFixed(1)}}" cy="${{yMap(yAtU).toFixed(1)}}" r="5" fill="#D55E00" stroke="#fff" stroke-width="1.3"/>
    <text x="${{W / 2}}" y="${{H - 7}}" text-anchor="middle" font-size="11" fill="#324356">Focal Target Survival u = 1 - p_focal</text>
    <text x="15" y="${{H / 2}}" transform="rotate(-90 15,${{H / 2}})" text-anchor="middle" font-size="11" fill="#324356">Pure Single-Edit Yield Y_pure</text>
    <text x="${{padL + 8}}" y="${{padT + 14}}" font-size="10.3" fill="#1B365D" font-weight="bold">Curve: (1-u)u^(B/r) | Green: Optimum u* | Blue dots: Observed BE-Hive Loci</text>
  `;
}}

function renderNucleaSeq() {{
  const vk = document.getElementById("sel-cas").value;
  const rows = STUDY_DATA.m2_profiles[vk];
  const svg = document.getElementById("svg-nuc");
  const W = 540, H = 220, padL = 50, padR = 18, padT = 16, padB = 32;
  const xMap = pos => padL + ((pos - 1) / 19.0) * (W - padL - padR);
  const yMap = v => H - padB - ((v + 0.25) / 2.65) * (H - padT - padB);

  let pts = rows.map(r => `${{xMap(r.position).toFixed(1)}},${{yMap(r.mean_log10_S).toFixed(1)}}`).join(" ");
  let circles = rows.map(r => `<circle cx="${{xMap(r.position).toFixed(1)}}" cy="${{yMap(r.mean_log10_S).toFixed(1)}}" r="3.6" fill="#0072B2"/>`).join("");

  svg.innerHTML = `
    <line x1="${{padL}}" y1="${{yMap(0).toFixed(1)}}" x2="${{W - padR}}" y2="${{yMap(0).toFixed(1)}}" stroke="#c8d2de" stroke-dasharray="4,3"/>
    <line x1="${{padL}}" y1="${{H - padB}}" x2="${{W - padR}}" y2="${{H - padB}}" stroke="#99a8b8"/>
    <line x1="${{padL}}" y1="${{padT}}" x2="${{padL}}" y2="${{H - padB}}" stroke="#99a8b8"/>
    <polyline fill="none" stroke="#1B365D" stroke-width="2.2" points="${{pts}}"/>
    ${{circles}}
    <text x="${{W / 2}}" y="${{H - 6}}" text-anchor="middle" font-size="11" fill="#324356">Protospacer Position from PAM (bp 1..20)</text>
    <text x="15" y="${{H / 2}}" transform="rotate(-90 15,${{H / 2}})" text-anchor="middle" font-size="11" fill="#324356">Mean log10 Specificity S</text>
  `;
}}

function populateTables() {{
  const tbP = document.querySelector("#tbl-pareto tbody");
  tbP.innerHTML = STUDY_DATA.m2_pareto.map(r => `
    <tr>
      <td><strong>${{r.variant}}</strong></td>
      <td>${{r.on_target_speed_ratio_vs_wt.toFixed(3)}}x</td>
      <td>${{r.seed_1_8_geometric_mean_S.toFixed(2)}}x</td>
      <td>${{r.distal_17_20_geometric_mean_S.toFixed(2)}}x</td>
      <td>${{r.distal_unmasking_gain_vs_wt.toFixed(2)}}x</td>
    </tr>
  `).join("");

  const tbS = document.querySelector("#tbl-pdb tbody");
  tbS.innerHTML = STUDY_DATA.m3_structures.map(s => `
    <tr>
      <td><strong>${{s.pdb_id}}</strong></td>
      <td>${{s.state_class}}</td>
      <td>${{s.res !== null ? s.res.toFixed(2) : "N/A"}}</td>
      <td>${{s.dist !== null ? s.dist.toFixed(2) : "Apo"}}</td>
      <td>${{s.rec3}}</td>
      <td>${{s.traps}}</td>
    </tr>
  `).join("");
}}

["sl-lam", "sl-c", "sl-rpre", "sl-rterm"].forEach(id => document.getElementById(id).addEventListener("input", renderRloop));
["sl-B", "sl-r", "sl-u", "sel-ed"].forEach(id => document.getElementById(id).addEventListener("input", renderBystander));
["sl-qt", "sl-qb", "sl-r1", "sl-rev"].forEach(id => document.getElementById(id).addEventListener("input", renderRepairChromatin));
document.getElementById("sel-cas").addEventListener("change", renderNucleaSeq);

function renderRepairChromatin() {{
  const qt = parseFloat(document.getElementById("sl-qt").value);
  const qb = parseFloat(document.getElementById("sl-qb").value);
  const r1 = parseFloat(document.getElementById("sl-r1").value);
  const rev = parseFloat(document.getElementById("sl-rev").value);
  document.getElementById("lbl-qt").textContent = qt.toFixed(2);
  document.getElementById("lbl-qb").textContent = qb.toFixed(2);
  document.getElementById("lbl-r1").textContent = r1.toFixed(2);
  document.getElementById("lbl-rev").textContent = rev.toFixed(2);

  const uSel = 1.0 - 1.0 / (2.0 * qt);
  const ySel = qt * (1.0 - uSel) * (1.0 - qb * (1.0 - uSel));
  const lam = 25.0;
  const pOn = 1.0 / ((1.0 + r1) * (1.0 + rev));
  const sAtp = ((1.0 + lam * r1) * (1.0 + lam * rev)) / ((1.0 + r1) * (1.0 + rev));
  const sZero = 1.0 + (lam - 1.0) * (1.0 - pOn);

  document.getElementById("m-bersel").textContent = (ySel * 100).toFixed(2) + "% (vs 25.00%)";
  document.getElementById("m-satp").textContent = sAtp.toFixed(1) + "x";
  document.getElementById("m-szero2").textContent = sZero.toFixed(1) + "x";

  const ugi = STUDY_DATA.m5_ugi;
  const snf = STUDY_DATA.m5_snf2h;
  const hor = STUDY_DATA.m5_horlbeck;
  document.getElementById("txt-m5-emp").textContent =
    `Observed public data benchmarks: Removing UGI across ${{ugi.n_matched_targets}} matched HEK293T eA3A targets elevates UNG C-to-G/A transversions ${{ugi.transversion_fold_surge_without_UGI.toFixed(2)}}x; active SNF2h + ATP accelerates buried nucleosomal SpCas9 cleavage ${{snf.atp_remodeler_rate_acceleration_fold.toFixed(1)}}x (${{(snf.nucleosome_minus_Snf2h_120min_cleaved*100).toFixed(1)}}% to ${{(snf.nucleosome_plus_Snf2h_ATP_120min_cleaved*100).toFixed(1)}}% at 120 min); across ${{hor.total_human_sgrnas_evaluated}} in vivo human chromosomal targets, MNase nucleosome occupancy correlates negatively with activity (Spearman rho = ${{hor.spearman_mnase_vs_activity.toFixed(3)}}).`;
}}

populateTables();
renderRloop();
renderBystander();
renderNucleaSeq();
renderRepairChromatin();
</script>
</body>
</html>
"""
    os.makedirs(os.path.dirname(OUT_HTML), exist_ok=True)
    with open(OUT_HTML, "w", encoding="utf-8") as fh:
        fh.write(html)
    print(f"[Explorer] Built 100% offline interactive explorer at {OUT_HTML} ({len(html)} bytes)")


if __name__ == "__main__":
    build_explorer()
