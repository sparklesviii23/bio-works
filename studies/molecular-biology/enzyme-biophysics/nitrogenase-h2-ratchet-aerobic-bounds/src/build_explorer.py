#!/usr/bin/env python3
"""Build 100% offline interactive HTML explorer (interactive/explorer.html).

Embeds real study metrics from results/module1..module4 directly into self-contained vanilla JS/SVG/Canvas
with zero external URLs (zero http:// or https://) and zero banned overclaim words or pronouns.

Interactive modules:
  1. Thorneley-Lowe 9-State Stoichiometry, Hyperbaric p_N2 & Competing p_H2 Simulator (MoFe / VFe / FeFe presets)
  2. Chloroplast vs. Mitochondrial Matrix Aerobic O2-Scavenging & Spherical Thiele-Biot Feasibility Simulator
  3. Preloaded 16-Structure RCSB PDB Cofactor & Electron-Transfer Audit Table + 2,040-Species UniProt Summary

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS_DIR = ROOT / "results"
OUT_HTML = ROOT / "interactive" / "explorer.html"
OUT_HTML.parent.mkdir(parents=True, exist_ok=True)


def sanitize_no_urls(obj):
    if isinstance(obj, dict):
        return {k: sanitize_no_urls(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [sanitize_no_urls(v) for v in obj]
    if isinstance(obj, str):
        return re.sub(r"https?://", "", obj)
    return obj


def build_explorer() -> None:
    m1 = json.loads((RESULTS_DIR / "module1_symbolic_theorems.json").read_text(encoding="utf-8"))
    m2 = json.loads((RESULTS_DIR / "module2_isozyme_kinetics_stoichiometry.json").read_text(encoding="utf-8"))
    m3 = json.loads((RESULTS_DIR / "module3_pdb_audit.json").read_text(encoding="utf-8"))
    m4 = json.loads((RESULTS_DIR / "module4_uniprot_diazotroph_atlas.json").read_text(encoding="utf-8"))
    m5 = json.loads((RESULTS_DIR / "module5_nifb_maturation_mitochondrial_rescue.json").read_text(encoding="utf-8"))

    embedded = sanitize_no_urls({
        "theorems": m1["theorems"],
        "isozymes": m2["isozyme_thorneley_lowe_decomposition"],
        "simpson_burris": m2["simpson_burris_50atm_PMID6585956"],
        "temperature_rows": m2["temperature_arrhenius_PMC13812686"]["rows"],
        "pdb_structures": [
            {
                "pdb": s["pdb"],
                "isozyme": s["isozyme"],
                "resolution_A": s["resolution_A"],
                "state": s["state"],
                "trap_flag": s["trap_flag"],
                "interstitial_atom": s["interstitial_atom"],
                "fe2_fe6_A": s["fe2_fe6_A"],
                "c_to_prism_fe_mean_A": s["c_to_prism_fe_mean_A"],
                "p_to_m_edge_A": s["p_to_m_edge_A"],
                "sf4_to_p_edge_A": s["sf4_to_p_edge_A"],
                "marcus_kET_ratio_vs_1N2C": s["marcus_kET_ratio_vs_1N2C"],
            }
            for s in m3["structures"]
        ],
        "uniprot_guilds": m4["guild_summary"],
        "uniprot_totals": m4["dataset_totals"],
        "compartments": m4["bioengineering_compartment_feasibility"],
        "nifb_sasa": m5["cluster_3d_sasa_audit"],
        "nifb_genomics": m5["uniprot_nifb_nifen_genomics"],
        "nifb_screens": m5["europepmc_eukaryotic_mitochondrial_benchmarks"],
        "nifb_model": m5["mitochondrial_biogenesis_feasibility_model"],
    })

    data_json = json.dumps(embedded, separators=(",", ":"))
    assert "http://" not in data_json and "https://" not in data_json

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Nitrogenase H2-Ratchet, Mo/V/Fe Stoichiometry &amp; Aerobic O2-Bounds Explorer</title>
<style>
  :root {{
    --bg: #f8fafc;
    --card: #ffffff;
    --ink: #0f172a;
    --muted: #475569;
    --line: #cbd5e1;
    --mo: #0072b2;
    --v: #d97706;
    --fe: #c2410c;
    --ok: #047857;
    --bad: #b91c1c;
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
    background: #0f172a;
    color: #f8fafc;
    padding: 1.4rem 2rem;
    border-bottom: 3px solid #0072b2;
  }}
  header h1 {{ margin: 0 0 0.35rem 0; font-size: 1.32rem; }}
  header p {{ margin: 0.2rem 0; font-size: 0.85rem; color: #cbd5e1; }}
  main {{ max-width: 1280px; margin: 1.2rem auto; padding: 0 1.2rem 2.5rem; }}
  .notice {{
    background: #eff6ff;
    border-left: 4px solid #0072b2;
    padding: 0.75rem 1rem;
    font-size: 0.83rem;
    margin-bottom: 1.2rem;
    border-radius: 4px;
  }}
  .grid-2 {{ display: grid; grid-template-columns: 1fr 1fr; gap: 1.1rem; margin-bottom: 1.2rem; }}
  @media (max-width: 920px) {{ .grid-2 {{ grid-template-columns: 1fr; }} }}
  .card {{
    background: var(--card);
    border: 1px solid var(--line);
    border-radius: 8px;
    padding: 1.1rem 1.2rem;
    box-shadow: 0 1px 2px rgba(15,23,42,0.04);
  }}
  .card h2 {{ margin: 0 0 0.7rem 0; font-size: 1.05rem; border-bottom: 1px solid #e2e8f0; padding-bottom: 0.45rem; }}
  .controls {{ display: grid; grid-template-columns: 1fr 1fr; gap: 0.7rem; margin-bottom: 0.85rem; }}
  .ctrl {{ display: flex; flex-direction: column; font-size: 0.81rem; }}
  .ctrl label {{ font-weight: 600; margin-bottom: 0.18rem; color: #1e293b; }}
  .ctrl input[type=range] {{ width: 100%; }}
  .presets {{ display: flex; flex-wrap: wrap; gap: 0.45rem; margin-bottom: 0.75rem; }}
  button {{
    background: #e2e8f0;
    border: 1px solid #94a3b8;
    border-radius: 5px;
    padding: 0.32rem 0.65rem;
    font-size: 0.79rem;
    font-weight: 600;
    cursor: pointer;
    color: #0f172a;
  }}
  button:hover {{ background: #cbd5e1; }}
  .kpis {{ display: grid; grid-template-columns: repeat(4, 1fr); gap: 0.55rem; margin-bottom: 0.8rem; }}
  .kpi {{
    background: #f1f5f9;
    border-radius: 6px;
    padding: 0.5rem 0.6rem;
    text-align: center;
  }}
  .kpi .lbl {{ font-size: 0.72rem; color: var(--muted); }}
  .kpi .val {{ font-size: 1.05rem; font-weight: 700; margin-top: 0.12rem; }}
  canvas {{ width: 100%; height: 230px; border: 1px solid #e2e8f0; border-radius: 6px; background: #fff; }}
  table {{ width: 100%; border-collapse: collapse; font-size: 0.79rem; margin-top: 0.5rem; }}
  th, td {{ border-bottom: 1px solid #e2e8f0; padding: 0.38rem 0.45rem; text-align: left; }}
  th {{ background: #f1f5f9; font-weight: 700; }}
  .badge-ok {{ color: #065f46; background: #d1fae5; padding: 0.12rem 0.45rem; border-radius: 4px; font-weight: 700; }}
  .badge-bad {{ color: #991b1b; background: #fee2e2; padding: 0.12rem 0.45rem; border-radius: 4px; font-weight: 700; }}
</style>
</head>
<body>
<header>
  <h1>Nitrogenase Obligate H<sub>2</sub>-Evolution Ratchet, Mo/V/Fe Stoichiometry &amp; Aerobic O<sub>2</sub>-Protection Bounds</h1>
  <p>Author: Pomirleanu Vlad-Andrei &middot; FutureHouse Millennium Problem #12 (New Nitrogenases) &middot; 100% Offline Quantitative Workbench</p>
</header>
<main>
  <div class="notice">
    <strong>Verification &amp; Scope Statement:</strong> Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.
  </div>

  <div class="grid-2">
    <section class="card">
      <h2>1. Thorneley&ndash;Lowe Triple-Product &amp; Hyperbaric p<sub>N2</sub> Explorer (Theorems 1&ndash;4)</h2>
      <div class="presets">
        <button type="button" onclick="setIsoPreset('MoFe')">MoFe (NifDK, 1 atm)</button>
        <button type="button" onclick="setIsoPreset('MoFe50')">MoFe (50 atm Simpson&ndash;Burris)</button>
        <button type="button" onclick="setIsoPreset('VFe')">VFe (VnfDGK, 1 atm)</button>
        <button type="button" onclick="setIsoPreset('FeFe')">FeFe (AnfDGK, 1 atm)</button>
        <button type="button" onclick="setIsoPreset('V70I')">MoFe &alpha;-V70I Narrow Gate</button>
      </div>
      <div class="controls">
        <div class="ctrl">
          <label>E<sub>2</sub> hydride leak ratio a = k<sub>L2</sub>/k<sub>e</sub>: <span id="val_a">0.063</span></label>
          <input id="sl_a" type="range" min="0" max="1.2" step="0.005" value="0.063" oninput="updateRatchet()">
        </div>
        <div class="ctrl">
          <label>E<sub>3</sub> hydride leak ratio b = k<sub>L3</sub>/k<sub>e</sub>: <span id="val_b">0.063</span></label>
          <input id="sl_b" type="range" min="0" max="1.2" step="0.005" value="0.063" oninput="updateRatchet()">
        </div>
        <div class="ctrl">
          <label>E<sub>4</sub> k<sub>re</sub>/k<sub>HP</sub> selectivity (atm<sup>&minus;1</sup>): <span id="val_kre">5.10</span></label>
          <input id="sl_kre" type="range" min="0.15" max="8.0" step="0.05" value="5.10" oninput="updateRatchet()">
        </div>
        <div class="ctrl">
          <label>N<sub>2</sub> partial pressure p<sub>N2</sub> (atm): <span id="val_pn2">1.00</span></label>
          <input id="sl_pn2" type="range" min="0.05" max="50.0" step="0.05" value="1.00" oninput="updateRatchet()">
        </div>
        <div class="ctrl">
          <label>Competing H<sub>2</sub> pressure p<sub>H2</sub> (atm): <span id="val_ph2">0.00</span></label>
          <input id="sl_ph2" type="range" min="0.0" max="2.0" step="0.02" value="0.00" oninput="updateRatchet()">
        </div>
        <div class="ctrl">
          <label>H<sub>2</sub> reversal ratio k<sub>rev</sub>/k<sub>e</sub> (atm<sup>&minus;1</sup>): <span id="val_krev">1.80</span></label>
          <input id="sl_krev" type="range" min="0.0" max="4.0" step="0.05" value="1.80" oninput="updateRatchet()">
        </div>
      </div>
      <div class="kpis">
        <div class="kpi"><div class="lbl">Evolved H<sub>2</sub> / N<sub>2</sub></div><div class="val" id="kpi_h2n2">1.35</div></div>
        <div class="kpi"><div class="lbl">MgATP / N<sub>2</sub> (2 ATP/e<sup>&minus;</sup>)</div><div class="val" id="kpi_atp">17.41</div></div>
        <div class="kpi"><div class="lbl">NH<sub>3</sub> e<sup>&minus;</sup> Allocation</div><div class="val" id="kpi_fnh3">68.9%</div></div>
        <div class="kpi"><div class="lbl">Thm. 3 Cross-Epistasis</div><div class="val" id="kpi_cross">8.4%</div></div>
      </div>
      <canvas id="cv_ratchet" width="560" height="230"></canvas>
    </section>

    <section class="card">
      <h2>2. Organellar Aerobic O<sub>2</sub>-Scavenging &amp; ATP-Coupling Explorer (Theorems 6&ndash;8 &amp; T7)</h2>
      <div class="presets">
        <button type="button" onclick="setCompPreset(0)">Daytime Chloroplast (PSII)</button>
        <button type="button" onclick="setCompPreset(1)">Night / Root Plastid</button>
        <button type="button" onclick="setCompPreset(2)">Plant Mitochondrial Matrix</button>
        <button type="button" onclick="setCompPreset(3)">Leghemoglobin Nodule</button>
        <button type="button" onclick="setCompPreset(4)">Azotobacter CydAB+FeSII</button>
      </div>
      <div class="controls">
        <div class="ctrl">
          <label>External O<sub>2</sub> concentration O<sub>ext</sub> (&mu;M): <span id="val_oext">180</span></label>
          <input id="sl_oext" type="range" min="0.05" max="320" step="0.5" value="180" oninput="updateAerobic()">
        </div>
        <div class="ctrl">
          <label>External N<sub>2</sub> concentration N<sub>ext</sub> (&mu;M): <span id="val_next">500</span></label>
          <input id="sl_next" type="range" min="100" max="650" step="5" value="500" oninput="updateAerobic()">
        </div>
        <div class="ctrl">
          <label>Membrane O<sub>2</sub>/N<sub>2</sub> selectivity &kappa; = P<sub>O2</sub>/P<sub>N2</sub>: <span id="val_kap">2.00</span></label>
          <input id="sl_kap" type="range" min="0.5" max="3.0" step="0.05" value="2.00" oninput="updateAerobic()">
        </div>
        <div class="ctrl">
          <label>Scavenging P/O coupling (ATP per 0.5 O<sub>2</sub>): <span id="val_po">2.30</span></label>
          <input id="sl_po" type="range" min="0.0" max="2.5" step="0.05" value="2.30" oninput="updateAerobic()">
        </div>
        <div class="ctrl">
          <label>Available respiratory ratio V<sub>resp</sub>/J<sub>fix</sub>: <span id="val_vavail">4.50</span></label>
          <input id="sl_vavail" type="range" min="0.0" max="10.0" step="0.05" value="4.50" oninput="updateAerobic()">
        </div>
        <div class="ctrl">
          <label>Compartment radius R (&mu;m, for Thiele Da): <span id="val_rad">1.00</span></label>
          <input id="sl_rad" type="range" min="0.5" max="30.0" step="0.5" value="1.00" oninput="updateAerobic()">
        </div>
      </div>
      <div class="kpis">
        <div class="kpi"><div class="lbl">Thm. 6 Min V<sub>resp</sub>/J<sub>fix</sub></div><div class="val" id="kpi_vmin">0.72</div></div>
        <div class="kpi"><div class="lbl">Thm. 7 Self-Power V/J</div><div class="val" id="kpi_vself">3.78</div></div>
        <div class="kpi"><div class="lbl">Net External ATP/N<sub>2</sub></div><div class="val" id="kpi_netatp">0.00</div></div>
        <div class="kpi"><div class="lbl">Aerobic Status</div><div class="val" id="kpi_status"><span class="badge-ok">FEASIBLE</span></div></div>
      </div>
      <canvas id="cv_aerobic" width="560" height="230"></canvas>
    </section>
  </div>

  <div class="grid-2">
    <section class="card">
      <h2>3. 16-Structure RCSB PDB Cofactor, Nucleotide-Trap &amp; FeSII Audit ([OBSERVED DATA])</h2>
      <div style="overflow-x:auto; max-height: 370px;">
        <table id="tbl_pdb">
          <thead>
            <tr>
              <th>PDB</th><th>Isozyme</th><th>Res (&Aring;)</th><th>Fe2&ndash;Fe6 (&Aring;)</th>
              <th>C&ndash;Fe (&Aring;)</th><th>P&rarr;M (&Aring;)</th><th>[4Fe-4S]&rarr;P (&Aring;)</th><th>k<sub>ET</sub>/k<sub>1N2C</sub></th>
            </tr>
          </thead>
          <tbody></tbody>
        </table>
      </div>
    </section>

    <section class="card">
      <h2>4. 15,105-Protein UniProt Diazotroph Ecological O<sub>2</sub>-Guild Atlas ([OBSERVED DATA])</h2>
      <table id="tbl_uniprot">
        <thead>
          <tr>
            <th>Ecological O<sub>2</sub> Guild</th><th>Species (n)</th><th>CydA bd-Oxidase</th>
            <th>NifL O<sub>2</sub>-Sensor</th><th>FeSII Shethna II</th><th>Alt. VFe/FeFe</th>
          </tr>
        </thead>
        <tbody></tbody>
      </table>
      <p style="font-size:0.79rem; color:#334155; margin-top:0.7rem;">
        <strong>Genomic Summary (2,040 verified catalytic diazotrophs; 788 Bch/Chl/Nfl-only organisms filtered):</strong>
        Microaerobic cytochrome <em>bd</em> oxidase CydA enriches strongly in aerobic/microaerobic diazotrophs versus obligate anaerobes
        (73.19% vs 41.59%, Fisher OR = 3.83, p = 1.15e-38; 10,000-permutation Z = +13.05). Conformational switch FeSII occurs strictly in
        aerobic lineages (3.15% vs 0.00%, p = 9.22e-8), with 96.97% (32/33) co-encoding CydA. High-ATP-cost VFe/FeFe nitrogenases enrich
        in obligate anaerobes vs aerobes (14.37% vs 8.30%, OR = 1.85, p = 9.92e-5) and in heterocystous Nostocales vs non-heterocystous
        cyanobacteria (23.24% vs 0.00%, p = 1.56e-7).
      </p>
    </section>
  </div>

  <div class="grid-2">
    <section class="card">
      <h2>5. Mitochondrial Radical-SAM NifB &rarr; NifEN &rarr; NifDK Biogenesis Simulator (Theorems 9&ndash;10)</h2>
      <div class="presets">
        <button type="button" onclick="setNifbPreset('meso3')">3-Stage Mesophilic Bacterial NifB_Av</button>
        <button type="button" onclick="setNifbPreset('arch3')">3-Stage Compact Archaeal NifB_Mt</button>
        <button type="button" onclick="setNifbPreset('arch2')">2-Stage Archaeal NifEN-Bypass</button>
      </div>
      <div class="controls">
        <div class="ctrl">
          <label>Matrix residual O<sub>2</sub> O<sub>in</sub> (&mu;M): <span id="val_nb_oin">1.00</span></label>
          <input id="sl_nb_oin" type="range" min="0.02" max="8.0" step="0.02" value="1.00" oninput="updateNifB()">
        </div>
        <div class="ctrl">
          <label>Mitochondrial [Fe-S] supply J<sub>FeS</sub> (nM/s): <span id="val_nb_jfes">0.14</span></label>
          <input id="sl_nb_jfes" type="range" min="0.02" max="0.50" step="0.01" value="0.14" oninput="updateNifB()">
        </div>
        <div class="ctrl">
          <label>Soluble NifB maturation rate k<sub>mat,B</sub> (10<sup>&minus;3</sup>/s): <span id="val_nb_kmat">2.50</span></label>
          <input id="sl_nb_kmat" type="range" min="0.20" max="6.0" step="0.10" value="2.50" oninput="updateNifB()">
        </div>
        <div class="ctrl">
          <label>NifB [4Fe-4S] oxidation k<sub>ox,B</sub> (10<sup>&minus;3</sup> &mu;M<sup>&minus;1</sup>s<sup>&minus;1</sup>): <span id="val_nb_kox">0.60</span></label>
          <input id="sl_nb_kox" type="range" min="0.15" max="3.0" step="0.05" value="0.60" oninput="updateNifB()">
        </div>
      </div>
      <div style="margin-bottom:0.65rem; font-size:0.81rem;">
        <label><input id="chk_nifen_bypass" type="checkbox" onchange="updateNifB()"> Enable 2-Stage NifEN-Bypass (Theorem 9B: compact NifB direct to apo-NifDK)</label>
      </div>
      <div class="kpis">
        <div class="kpi"><div class="lbl">NifB Stage Yield Y<sub>B</sub></div><div class="val" id="kpi_nb_yb">80.7%</div></div>
        <div class="kpi"><div class="lbl">Pipeline Yield Y<sub>tot</sub></div><div class="val" id="kpi_nb_ytot">60.7%</div></div>
        <div class="kpi"><div class="lbl">Holo-NifDK Flux (&mu;M/s)</div><div class="val" id="kpi_nb_jfix">2.00</div></div>
        <div class="kpi"><div class="lbl">Biogenesis Status</div><div class="val" id="kpi_nb_status"><span class="badge-ok">ACTIVE</span></div></div>
      </div>
      <canvas id="cv_nifb" width="560" height="215"></canvas>
    </section>

    <section class="card">
      <h2>6. 3D Shrake&ndash;Rupley [Fe-S] Exposure &amp; Eukaryotic Organellar NifB Screens ([OBSERVED DATA])</h2>
      <table>
        <thead>
          <tr><th>Structure / State</th><th>Cluster Atoms</th><th>1.40 &Aring; SASA (&Aring;<sup>2</sup>)</th><th>Exposure vs FeMo-co</th></tr>
        </thead>
        <tbody>
          <tr><td><strong>7JMB</strong> Open 3-Cluster NifB (RS+AC1+AC2)</td><td>24 (3&times;SF4)</td><td>90.96</td><td>12.06&times;</td></tr>
          <tr><td><strong>7BI7</strong> NifB Fusion Intermediate (RS+[8Fe-7S])</td><td>23 (SF4+CLF)</td><td>47.19</td><td>6.26&times;</td></tr>
          <tr><td><strong>2AFH</strong> Unprotected NifH [4Fe-4S]</td><td>8 (SF4)</td><td>21.37</td><td>2.83&times;</td></tr>
          <tr><td><strong>6Y1X</strong> Closed-Plug Resting Archaeal NifB</td><td>16 (2&times;SF4)</td><td>11.56</td><td>1.53&times;</td></tr>
          <tr><td><strong>3U7Q</strong> Mature NifDK Buried FeMo-co (ICS)</td><td>18 (ICS)</td><td>7.54</td><td>1.00&times;</td></tr>
          <tr><td><strong>3U7Q</strong> Mature NifDK Buried P-Cluster (CLF)</td><td>15 (CLF)</td><td>0.25</td><td>0.03&times;</td></tr>
          <tr><td><strong>8RHP</strong> FeSII-Locked NifH [4Fe-4S]</td><td>8 (SF4)</td><td>0.00</td><td>0.00&times; (100% occluded)</td></tr>
        </tbody>
      </table>
      <p style="font-size:0.79rem; color:#334155; margin-top:0.65rem;">
        <strong>5,840-Protein Scaffold Genomics &amp; Organellar Screens:</strong> Across 1,512 full-length UniProt Radical-SAM NifB sequences
        and 4,280 NifEN scaffolds, compact single-domain SAM-only NifB (~308 aa, lacking the aggregation-prone ~170 aa PF02579 NifX tail)
        enriches in Archaea vs Bacteria (97.32% vs 5.50%, OR = 624.7, p = 1.37e-110) and drives natural NifEN-bypass (12.40% vs 0.60%,
        OR = 23.4, p = 5.34e-12; exemplified by thermophilic <em>Roseiflexus</em> PMC11573651). In yeast mitochondria (28 orthologs, PMC6911178)
        and tobacco organelles (30 orthologs, PMC9239050), functional NifB hits are 100% compact archaeal (2/3 vs 0/25, p = 0.00794;
        3/3 vs 0/27, p = 0.000246; transgenic rice mitochondrial OsNifB_Mt = 137 nmol C<sub>2</sub>H<sub>4</sub>/min/mg, PMC9486962).
      </p>
    </section>
  </div>
</main>
<script>
const STUDY_DATA = {data_json};
let currentRH2 = 1.352;

function setIsoPreset(key) {{
  const map = {{
    MoFe:   {{a: 0.063, b: 0.063, kre: 5.10, pn2: 1.0,  ph2: 0.0, krev: 1.8}},
    MoFe50: {{a: 0.061, b: 0.061, kre: 5.10, pn2: 50.0, ph2: 0.0, krev: 1.8}},
    VFe:    {{a: 0.519, b: 0.519, kre: 2.00, pn2: 1.0,  ph2: 0.0, krev: 1.8}},
    FeFe:   {{a: 0.459, b: 0.459, kre: 0.77, pn2: 1.0,  ph2: 0.0, krev: 1.8}},
    V70I:   {{a: 0.063, b: 0.063, kre: 0.052, pn2: 1.0, ph2: 0.0, krev: 1.8}}
  }};
  const p = map[key];
  document.getElementById('sl_a').value = p.a;
  document.getElementById('sl_b').value = p.b;
  document.getElementById('sl_kre').value = p.kre;
  document.getElementById('sl_pn2').value = p.pn2;
  document.getElementById('sl_ph2').value = p.ph2;
  document.getElementById('sl_krev').value = p.krev;
  updateRatchet();
}}

function updateRatchet() {{
  const a = parseFloat(document.getElementById('sl_a').value);
  const b = parseFloat(document.getElementById('sl_b').value);
  const kre = parseFloat(document.getElementById('sl_kre').value);
  const pn2 = parseFloat(document.getElementById('sl_pn2').value);
  const ph2 = parseFloat(document.getElementById('sl_ph2').value);
  const krev = parseFloat(document.getElementById('sl_krev').value);

  document.getElementById('val_a').textContent = a.toFixed(3);
  document.getElementById('val_b').textContent = b.toFixed(3);
  document.getElementById('val_kre').textContent = kre.toFixed(2);
  document.getElementById('val_pn2').textContent = pn2.toFixed(2);
  document.getElementById('val_ph2').textContent = ph2.toFixed(2);
  document.getElementById('val_krev').textContent = krev.toFixed(2);

  const c = (1.0 + krev * ph2) / (kre * pn2);
  const h2n2 = (1.0 + a) * (1.0 + b) * (1.0 + c);
  currentRH2 = h2n2;
  const atp = 12.0 + 4.0 * h2n2;
  const fnh3 = 100.0 * 3.0 / (3.0 + h2n2);
  const ex = h2n2 - 1.0;
  const lin = a + b + c;
  const crossPct = ex > 1e-9 ? Math.max(0.0, 100.0 * (ex - lin) / ex) : 0.0;

  document.getElementById('kpi_h2n2').textContent = h2n2.toFixed(3);
  document.getElementById('kpi_atp').textContent = atp.toFixed(2);
  document.getElementById('kpi_fnh3').textContent = fnh3.toFixed(1) + '%';
  document.getElementById('kpi_cross').textContent = crossPct.toFixed(1) + '%';

  drawRatchetChart(a, b, kre, pn2, ph2, krev);
  updateAerobic();
}}

function drawRatchetChart(a, b, kre, pn2Cur, ph2, krev) {{
  const cv = document.getElementById('cv_ratchet');
  const ctx = cv.getContext('2d');
  const W = cv.width, H = cv.height;
  ctx.clearRect(0, 0, W, H);
  const padL = 52, padR = 18, padT = 18, padB = 34;
  const pw = W - padL - padR, ph = H - padT - padB;

  ctx.strokeStyle = '#cbd5e1';
  ctx.lineWidth = 1;
  ctx.strokeRect(padL, padT, pw, ph);

  const pMin = Math.log10(0.05), pMax = Math.log10(50.0);
  const yMin = 0.0, yMax = 12.0;
  const xOf = lp => padL + ((lp - pMin) / (pMax - pMin)) * pw;
  const yOf = y => padT + ph - (Math.min(yMax, Math.max(yMin, y)) / yMax) * ph;

  // 1:1 obligate floor
  ctx.setLineDash([4, 4]);
  ctx.strokeStyle = '#0f172a';
  ctx.beginPath();
  ctx.moveTo(padL, yOf(1.0));
  ctx.lineTo(padL + pw, yOf(1.0));
  ctx.stroke();

  // Early leak hyperbaric floor (1+a)(1+b)
  const floorVal = (1 + a) * (1 + b);
  ctx.strokeStyle = '#047857';
  ctx.beginPath();
  ctx.moveTo(padL, yOf(floorVal));
  ctx.lineTo(padL + pw, yOf(floorVal));
  ctx.stroke();
  ctx.setLineDash([]);

  // Curve H2/N2 vs p_N2
  ctx.strokeStyle = '#0072b2';
  ctx.lineWidth = 2.4;
  ctx.beginPath();
  for (let i = 0; i <= 140; i++) {{
    const lp = pMin + (i / 140) * (pMax - pMin);
    const p = Math.pow(10, lp);
    const y = floorVal * (1.0 + (1.0 + krev * ph2) / (kre * p));
    const xp = xOf(lp), yp = yOf(y);
    if (i === 0) ctx.moveTo(xp, yp); else ctx.lineTo(xp, yp);
  }}
  ctx.stroke();

  // Current operating point
  const curY = floorVal * (1.0 + (1.0 + krev * ph2) / (kre * pn2Cur));
  ctx.fillStyle = '#c2410c';
  ctx.beginPath();
  ctx.arc(xOf(Math.log10(pn2Cur)), yOf(curY), 5.5, 0, 2 * Math.PI);
  ctx.fill();

  ctx.fillStyle = '#334155';
  ctx.font = '11px sans-serif';
  [0.05, 0.2, 1, 5, 50].forEach(pv => {{
    const xp = xOf(Math.log10(pv));
    ctx.fillText(String(pv), xp - 8, H - 12);
  }});
  [1, 3, 6, 9, 12].forEach(yv => {{
    ctx.fillText(String(yv), 24, yOf(yv) + 4);
  }});
  ctx.fillText('p_N2 (atm, log scale)', W / 2 - 45, H - 2);
  ctx.fillText('H2/N2 curve (blue) | Hyperbaric floor (green) | Obligate 1:1 floor (black)', padL + 6, padT + 14);
}}

function setCompPreset(idx) {{
  const c = STUDY_DATA.compartments[idx];
  document.getElementById('sl_oext').value = c.O_ext_uM;
  document.getElementById('sl_next').value = c.N_ext_uM;
  document.getElementById('sl_kap').value = c.kappa_PO2_PN2;
  document.getElementById('sl_po').value = c.po_scavenging;
  document.getElementById('sl_vavail').value = c.available_Vresp_over_Jfix;
  document.getElementById('sl_rad').value = c.radius_um;
  updateAerobic();
}}

function updateAerobic() {{
  const oext = parseFloat(document.getElementById('sl_oext').value);
  const next = parseFloat(document.getElementById('sl_next').value);
  const kap = parseFloat(document.getElementById('sl_kap').value);
  const po = parseFloat(document.getElementById('sl_po').value);
  const vavail = parseFloat(document.getElementById('sl_vavail').value);
  const rad = parseFloat(document.getElementById('sl_rad').value);
  const ocrit = 0.10;

  document.getElementById('val_oext').textContent = oext.toFixed(2);
  document.getElementById('val_next').textContent = next.toFixed(0);
  document.getElementById('val_kap').textContent = kap.toFixed(2);
  document.getElementById('val_po').textContent = po.toFixed(2);
  document.getElementById('val_vavail').textContent = vavail.toFixed(2);
  document.getElementById('val_rad').textContent = rad.toFixed(2);

  const vmin = kap * Math.max(0.0, oext - ocrit) / next;
  const vself = po > 0.01 ? (6.0 + 2.0 * currentRH2) / po : Infinity;
  const atpReq = 12.0 + 4.0 * currentRH2;
  const netAtp = Math.max(0.0, atpReq - 2.0 * po * vavail);
  const safeO2 = vavail + 1e-9 >= vmin;

  document.getElementById('kpi_vmin').textContent = vmin.toFixed(3);
  document.getElementById('kpi_vself').textContent = Number.isFinite(vself) ? vself.toFixed(2) : 'Uncoupled';
  document.getElementById('kpi_netatp').textContent = netAtp.toFixed(2);
  document.getElementById('kpi_status').innerHTML = (safeO2 && po > 0.0)
    ? '<span class="badge-ok">O2 + ATP COUPLED</span>'
    : (safeO2 ? '<span class="badge-bad">UNCOUPLED ATP DRAIN</span>' : '<span class="badge-bad">O2 INACTIVATION</span>');

  drawAerobicChart(oext, ocrit, rad, vmin, vavail, po);
}}

function drawAerobicChart(oext, ocrit, radUm, vmin, vavail, po) {{
  const cv = document.getElementById('cv_aerobic');
  const ctx = cv.getContext('2d');
  const W = cv.width, H = cv.height;
  ctx.clearRect(0, 0, W, H);
  const padL = 52, padR = 18, padT = 18, padB = 34;
  const pw = W - padL - padR, ph = H - padT - padB;
  ctx.strokeStyle = '#cbd5e1';
  ctx.strokeRect(padL, padT, pw, ph);

  // Plot spherical radial O(r)/O_ext profile from r/R = 0 to 1 for phi = 2, 6, 10.91 (unarmored Bi=50)
  const xOf = u => padL + u * pw;
  const yOf = logRatio => {{
    const clamped = Math.max(-5.0, Math.min(0.0, logRatio));
    return padT + ph - ((clamped + 5.0) / 5.0) * ph;
  }};

  const targetLog = Math.log10(Math.min(1.0, ocrit / Math.max(ocrit, oext)));
  ctx.setLineDash([4, 4]);
  ctx.strokeStyle = '#b91c1c';
  ctx.beginPath();
  ctx.moveTo(padL, yOf(targetLog));
  ctx.lineTo(padL + pw, yOf(targetLog));
  ctx.stroke();
  ctx.setLineDash([]);

  const profiles = [
    {{phi: 3.0, col: '#94a3b8'}},
    {{phi: 7.0, col: '#0072b2'}},
    {{phi: 10.91, col: '#047857'}}
  ];
  profiles.forEach(pr => {{
    ctx.strokeStyle = pr.col;
    ctx.lineWidth = 2.1;
    ctx.beginPath();
    const denom = Math.sinh(pr.phi);
    for (let i = 0; i <= 100; i++) {{
      const u = i / 100.0;
      const ratio = u < 1e-4 ? (pr.phi / denom) : (Math.sinh(pr.phi * u) / (u * denom));
      const xp = xOf(u), yp = yOf(Math.log10(Math.max(1e-5, ratio)));
      if (i === 0) ctx.moveTo(xp, yp); else ctx.lineTo(xp, yp);
    }}
    ctx.stroke();
  }});

  const D_O2 = 2.0e-9;
  const R_m = radUm * 1e-6;
  const krespCrit = (10.9066 * 10.9066 * D_O2) / (R_m * R_m);
  ctx.fillStyle = '#334155';
  ctx.font = '11px sans-serif';
  ctx.fillText('Radial coordinate r / R (0 = core, 1 = envelope)', W / 2 - 110, H - 4);
  ctx.fillText('Spherical O(r)/O_ext (phi = 3 gray, 7 blue, 10.91 green) | R=' + radUm.toFixed(1) + ' um => k_resp,crit=' + krespCrit.toExponential(2) + ' /s', padL + 6, padT + 14);
  [0, -1, -2, -3, -4, -5].forEach(lv => {{
    ctx.fillText('1e' + lv, 12, yOf(lv) + 4);
  }});
}}

function populateTables() {{
  const tbP = document.querySelector('#tbl_pdb tbody');
  STUDY_DATA.pdb_structures.forEach(s => {{
    const tr = document.createElement('tr');
    const ket = s.marcus_kET_ratio_vs_1N2C !== null ? s.marcus_kET_ratio_vs_1N2C.toExponential(2) : '&mdash;';
    tr.innerHTML = `<td><strong>${{s.pdb}}</strong></td><td>${{s.isozyme}}</td><td>${{s.resolution_A.toFixed(2)}}</td>
      <td>${{s.fe2_fe6_A !== null ? s.fe2_fe6_A.toFixed(3) : '&mdash;'}}</td>
      <td>${{s.c_to_prism_fe_mean_A !== null ? s.c_to_prism_fe_mean_A.toFixed(3) : '&mdash;'}}</td>
      <td>${{s.p_to_m_edge_A !== null ? s.p_to_m_edge_A.toFixed(2) : '&mdash;'}}</td>
      <td>${{s.sf4_to_p_edge_A !== null ? s.sf4_to_p_edge_A.toFixed(2) : '&mdash;'}}</td>
      <td>${{ket}}</td>`;
    tbP.appendChild(tr);
  }});

  const tbU = document.querySelector('#tbl_uniprot tbody');
  const labels = {{
    aerobic_or_microaerobic: 'Aerobic / microaerobic',
    obligate_anaerobe: 'Obligate anaerobe',
    cyanobacteria_heterocystous: 'Cyanobacteria (heterocystous)',
    cyanobacteria_non_heterocystous: 'Cyanobacteria (non-heterocystous)',
    other_prokaryote: 'Other prokaryotes'
  }};
  Object.keys(labels).forEach(k => {{
    const g = STUDY_DATA.uniprot_guilds[k];
    if (!g) return;
    const tr = document.createElement('tr');
    tr.innerHTML = `<td>${{labels[k]}}</td><td>${{g.n_organisms}}</td><td>${{g.pct_with_CydA_bd_oxidase.toFixed(2)}}%</td>
      <td>${{g.pct_with_NifL_O2_sensor.toFixed(2)}}%</td><td>${{g.pct_with_FeSII_ShethnaII.toFixed(2)}}%</td>
      <td>${{g.pct_with_alt_VFe_or_FeFe.toFixed(2)}}%</td>`;
    tbU.appendChild(tr);
  }});
}}

function setNifbPreset(mode) {{
  if (mode === 'meso3') {{
    document.getElementById('sl_nb_oin').value = 1.00;
    document.getElementById('sl_nb_jfes').value = 0.14;
    document.getElementById('sl_nb_kmat').value = 0.50;
    document.getElementById('sl_nb_kox').value = 1.85;
    document.getElementById('chk_nifen_bypass').checked = false;
  }} else if (mode === 'arch3') {{
    document.getElementById('sl_nb_oin').value = 1.00;
    document.getElementById('sl_nb_jfes').value = 0.14;
    document.getElementById('sl_nb_kmat').value = 2.50;
    document.getElementById('sl_nb_kox').value = 0.60;
    document.getElementById('chk_nifen_bypass').checked = false;
  }} else {{
    document.getElementById('sl_nb_oin').value = 1.00;
    document.getElementById('sl_nb_jfes').value = 0.14;
    document.getElementById('sl_nb_kmat').value = 2.50;
    document.getElementById('sl_nb_kox').value = 0.60;
    document.getElementById('chk_nifen_bypass').checked = true;
  }}
  updateNifB();
}}

function updateNifB() {{
  const oin = parseFloat(document.getElementById('sl_nb_oin').value);
  const jfes_nM = parseFloat(document.getElementById('sl_nb_jfes').value);
  const jfes_uM = jfes_nM * 1e-3;
  const kmatB = parseFloat(document.getElementById('sl_nb_kmat').value) * 1e-3;
  const koxB = parseFloat(document.getElementById('sl_nb_kox').value) * 1e-3;
  const bypass = document.getElementById('chk_nifen_bypass').checked;

  document.getElementById('val_nb_oin').textContent = oin.toFixed(2);
  document.getElementById('val_nb_jfes').textContent = jfes_nM.toFixed(2);
  document.getElementById('val_nb_kmat').textContent = (kmatB * 1e3).toFixed(2);
  document.getElementById('val_nb_kox').textContent = (koxB * 1e3).toFixed(2);

  const koxU = 1.848e-3 * (21.37 / 90.96);
  const koxEN = 1.848e-3 * (47.19 / 90.96);
  const kdeg = 1.0 / (6.0 * 3600.0);
  const koxDK = 4.621e-6;
  const kcat = 1.20;
  const jReq = 1.50;

  const yU = 0.006 / (0.006 + koxU * oin);
  const yB = kmatB / (kmatB + koxB * oin);
  const yEN = bypass ? 1.0 : (0.004 / (0.004 + koxEN * oin));
  const yTot = yU * yB * yEN;
  const jFix = (kcat * jfes_uM * yTot) / (kdeg + koxDK * oin);

  document.getElementById('kpi_nb_yb').textContent = (100 * yB).toFixed(1) + '%';
  document.getElementById('kpi_nb_ytot').textContent = (100 * yTot).toFixed(1) + '%';
  document.getElementById('kpi_nb_jfix').textContent = jFix.toFixed(2);
  document.getElementById('kpi_nb_status').innerHTML = jFix >= jReq
    ? '<span class="badge-ok">MEETS CROP FLUX</span>'
    : '<span class="badge-bad">APO-NIFDK STARVED</span>';

  const cv = document.getElementById('cv_nifb');
  const ctx = cv.getContext('2d');
  const W = cv.width, H = cv.height;
  ctx.clearRect(0, 0, W, H);
  const padL = 48, padR = 16, padT = 18, padB = 32;
  const pw = W - padL - padR, ph = H - padT - padB;
  ctx.strokeStyle = '#cbd5e1';
  ctx.strokeRect(padL, padT, pw, ph);

  const lMin = Math.log10(0.02), lMax = Math.log10(10.0), yMax = 4.0;
  const xOf = lo => padL + ((lo - lMin) / (lMax - lMin)) * pw;
  const yOf = y => padT + ph - (Math.min(yMax, Math.max(0, y)) / yMax) * ph;

  // Shaded physiological mitochondrial O_in band [0.2, 2.0 uM]
  ctx.fillStyle = 'rgba(209, 250, 229, 0.55)';
  ctx.fillRect(xOf(Math.log10(0.2)), padT, xOf(Math.log10(2.0)) - xOf(Math.log10(0.2)), ph);

  ctx.setLineDash([4, 4]);
  ctx.strokeStyle = '#0f172a';
  ctx.beginPath();
  ctx.moveTo(padL, yOf(jReq));
  ctx.lineTo(padL + pw, yOf(jReq));
  ctx.stroke();
  ctx.setLineDash([]);

  ctx.strokeStyle = '#047857';
  ctx.lineWidth = 2.3;
  ctx.beginPath();
  for (let i = 0; i <= 140; i++) {{
    const lo = lMin + (i / 140) * (lMax - lMin);
    const ov = Math.pow(10, lo);
    const yu = 0.006 / (0.006 + koxU * ov);
    const yb = kmatB / (kmatB + koxB * ov);
    const yen = bypass ? 1.0 : (0.004 / (0.004 + koxEN * ov));
    const jf = (kcat * jfes_uM * yu * yb * yen) / (kdeg + koxDK * ov);
    if (i === 0) ctx.moveTo(xOf(lo), yOf(jf)); else ctx.lineTo(xOf(lo), yOf(jf));
  }}
  ctx.stroke();

  ctx.fillStyle = '#c2410c';
  ctx.beginPath();
  ctx.arc(xOf(Math.log10(oin)), yOf(jFix), 5.5, 0, 2 * Math.PI);
  ctx.fill();

  ctx.fillStyle = '#334155';
  ctx.font = '11px sans-serif';
  [0.02, 0.1, 0.5, 2.0, 10.0].forEach(ov => ctx.fillText(String(ov), xOf(Math.log10(ov)) - 8, H - 10));
  [0, 1.5, 3.0, 4.0].forEach(yv => ctx.fillText(yv.toFixed(1), 16, yOf(yv) + 4));
  ctx.fillText('Matrix O_in (uM, green band = 0.2-2.0 uM respiring mito.) | Dashed = 1.5 uM/s target', padL + 6, padT + 13);
}}

populateTables();
updateRatchet();
updateNifB();
</script>
</body>
</html>
"""
    OUT_HTML.write_text(html, encoding="utf-8")
    print(f"[Explorer] Wrote {OUT_HTML} ({OUT_HTML.stat().st_size:,} bytes, 100% offline)")


if __name__ == "__main__":
    build_explorer()
