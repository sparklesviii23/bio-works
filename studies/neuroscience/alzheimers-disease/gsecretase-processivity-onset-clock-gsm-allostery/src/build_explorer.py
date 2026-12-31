"""Build 100% offline interactive HTML explorer for Study 14 (< 180 KB, zero external URLs)."""

from __future__ import annotations

import json
from pathlib import Path

from src.common import INTERACTIVE, RESULTS, read_json


def main() -> None:
    INTERACTIVE.mkdir(parents=True, exist_ok=True)
    m1 = read_json(RESULTS / "module1_discovery_diagnostics.json")
    m2 = read_json(RESULTS / "module2_blind_holdouts.json")
    m3 = read_json(RESULTS / "module3_gsm_allostery_rg6289.json")
    inv = read_json(RESULTS / "source_inventory.json")

    payload = {
        "m1_core": {
            k: {
                "n": m1["models_all_lod_imputed"][k]["n"],
                "r2": round(m1["models_all_lod_imputed"][k]["r2"], 4),
                "r": round(m1["models_all_lod_imputed"][k]["pearson_r"], 4),
                "rho": round(m1["models_all_lod_imputed"][k]["spearman_rho"], 4),
                "mae": round(m1["models_all_lod_imputed"][k]["mae"], 2),
                "aic": round(m1["models_all_lod_imputed"][k]["aic"], 1),
                "slope": round(m1["models_all_lod_imputed"][k]["slope"], 4),
                "intercept": round(m1["models_all_lod_imputed"][k]["intercept"], 4),
            }
            for k in ("T0", "T1", "T2a", "T2b")
        },
        "h1_all": m2["H1_petit2022_mef"]["all_matched"],
        "h1_disjoint": m2["H1_petit2022_mef"]["strictly_disjoint"],
        "h1_repro": m2["H1_petit2022_mef"]["cross_lab_reproducibility"],
        "h2_dilution": {
            k: {
                "w": round(v["w_weight"], 3),
                "t2a_mae": round(v["T2a"]["mae"], 2),
                "t2a_r2": round(v["T2a"]["r2_vs_ref"], 3),
                "t0_mae": round(v["T0"]["mae"], 2),
                "t0_r2": round(v["T0"]["r2_vs_ref"], 3),
            }
            for k, v in m2["H2_psen2_homology"]["zero_refit_dilution_models"].items()
        },
        "h2_pairs_summary": {
            "n": m2["H2_psen2_homology"]["homologous_pairs"]["n_pairs"],
            "mean_d": round(m2["H2_psen2_homology"]["homologous_pairs"]["mean_delta_aao_psen2_minus_psen1_yr"], 1),
            "med_d": round(m2["H2_psen2_homology"]["homologous_pairs"]["median_delta_aao_yr"], 1),
            "p": m2["H2_psen2_homology"]["homologous_pairs"]["ttest_p"],
        },
        "h2_pairs": m2["H2_psen2_homology"]["homologous_pairs"]["pairs_records"],
        "h3_veps": {
            k: {"n": v["n"], "r": round(v["r"], 3), "rho": round(v["rho"], 3)}
            for k, v in m2["H3_liposome_and_veps"]["vep_and_structural_nulls_vs_psen1_aao"].items()
        },
        "h3_sun": m2["H3_liposome_and_veps"]["sun2017_vs_liu2023_overlap"],
        "h3_am_sat": m2["H3_liposome_and_veps"]["alphamissense_saturation"],
        "h4_ad": {
            k: {"auc": round(v["auc"], 3), "pr": round(v["pr_auc"], 3)}
            for k, v in m2["H4_human_csf"]["ad_vs_cn"].items()
            if isinstance(v, dict) and "auc" in v
        },
        "h4_mci": {
            k: {"auc": round(v["auc"], 3), "pr": round(v["pr_auc"], 3)}
            for k, v in m2["H4_human_csf"]["mci_vs_cn"].items()
            if isinstance(v, dict) and "auc" in v
        },
        "h4_delta_ad": m2["H4_human_csf"]["ad_vs_cn"]["delta_auc_T2a_minus_T0"],
        "mwc": m3["mwc_allosteric_decomposition"],
        "tier_counts": m3["variant_stratification"]["tier_counts_all"],
        "tier1": m3["variant_stratification"]["tier1_direct_contact_variants"],
        "hill37": m3["rg6289_monte_carlo"]["hill_fits"]["r37_42"],
        "gsi": m3["rg6289_monte_carlo"]["gsi_30mgkg_comparator"],
        "slope_t2a": m1["models_all_lod_imputed"]["T2a"]["slope"],
        "cryo_audit": inv["cryoem_7d8x_6iyc_audit"]["structure_audits"],
    }

    data_js = json.dumps(payload, separators=(",", ":"))

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Gamma-Secretase Processivity Clock &amp; GSM Allostery Explorer</title>
<style>
:root {{
  --bg: #f8fafc; --card: #ffffff; --ink: #0f172a; --muted: #475569;
  --line: #e2e8f0; --teal: #0f766e; --navy: #14213d; --amber: #d97706;
  --crimson: #b91c1c; --indigo: #4338ca;
}}
* {{ box-sizing: border-box; }}
body {{
  margin: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
  background: var(--bg); color: var(--ink); line-height: 1.45;
}}
header {{
  background: var(--navy); color: #fff; padding: 18px 24px;
  border-bottom: 3px solid var(--teal);
}}
header h1 {{ margin: 0 0 6px; font-size: 1.25rem; font-weight: 700; }}
header p {{ margin: 0; font-size: 0.86rem; color: #cbd5e1; }}
main {{ max-width: 1120px; margin: 18px auto; padding: 0 16px 36px; }}
.tabs {{ display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 14px; }}
.tab {{
  border: 1px solid var(--line); background: var(--card); color: var(--ink);
  padding: 8px 14px; border-radius: 6px; cursor: pointer; font-size: 0.88rem; font-weight: 600;
}}
.tab.active {{ background: var(--teal); color: #fff; border-color: var(--teal); }}
.panel {{ display: none; background: var(--card); border: 1px solid var(--line); border-radius: 8px; padding: 18px; }}
.panel.active {{ display: block; }}
.grid2 {{ display: grid; grid-template-columns: repeat(auto-fit, minmax(290px, 1fr)); gap: 14px; }}
.kpi {{ border: 1px solid var(--line); border-radius: 6px; padding: 12px; background: #f8fafc; }}
.kpi .label {{ font-size: 0.78rem; color: var(--muted); text-transform: uppercase; letter-spacing: 0.03em; }}
.kpi .val {{ font-size: 1.25rem; font-weight: 700; margin-top: 3px; }}
table {{ width: 100%; border-collapse: collapse; margin-top: 10px; font-size: 0.84rem; }}
th, td {{ border-bottom: 1px solid var(--line); padding: 6px 8px; text-align: left; }}
th {{ background: #f1f5f9; font-weight: 600; }}
.tag {{ display: inline-block; font-size: 0.72rem; font-weight: 700; padding: 2px 6px; border-radius: 4px; background: #e0f2fe; color: #0369a1; margin-right: 4px; }}
.tag-math {{ background: #fef3c7; color: #92400e; }}
.tag-sim {{ background: #ede9fe; color: #5b21b6; }}
.controls {{ display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 12px; margin-bottom: 14px; }}
label {{ display: block; font-size: 0.82rem; font-weight: 600; color: var(--muted); margin-bottom: 4px; }}
input[type=range], select {{ width: 100%; }}
footer {{ margin-top: 20px; font-size: 0.78rem; color: var(--muted); border-top: 1px solid var(--line); padding-top: 10px; }}
.bar-bg {{ background: #e2e8f0; height: 10px; border-radius: 5px; overflow: hidden; margin-top: 4px; }}
.bar-fg {{ height: 10px; background: var(--teal); }}
</style>
</head>
<body>
<header>
  <h1>Gamma-Secretase Processivity Clock &amp; Cryo-EM Allosteric Stratification</h1>
  <p>Offline interactive explorer — theoretical work, machine-verified. Not medical advice or clinical dosing guidance.</p>
</header>
<main>
  <div class="tabs">
    <button class="tab active" onclick="showTab('t1', this)">1. Multi-Cohort Human AAO</button>
    <button class="tab" onclick="showTab('t2', this)">2. Nivegacetor vs GSI Calculator</button>
    <button class="tab" onclick="showTab('t3', this)">3. 7D8X Cryo-EM Pocket Tiers</button>
    <button class="tab" onclick="showTab('t4', this)">4. Living CSF &amp; Negative Ledger</button>
  </div>

  <section id="t1" class="panel active">
    <p><span class="tag">[OBSERVED DATA]</span> Cohort 1 discovery fit (Liu 2023 HEK293 dKO PSEN1, n=131) frozen prior to zero-refit evaluation on Petit 2022 MEF (H1) and PSEN2 homology (H2).</p>
    <div id="kpi_m1" class="grid2"></div>
    <h3>Zero-Refit Out-of-Sample Summary (H1 &amp; H2)</h3>
    <table id="tbl_oos"></table>
    <h3>21 Homologous PSEN2–PSEN1 Residue Pairs (+16.7 yr Mean Delay)</h3>
    <table id="tbl_pairs"></table>
  </section>

  <section id="t2" class="panel">
    <p><span class="tag tag-sim">[EXPLORATORY SIMULATION]</span> <span class="tag tag-math">[CONDITIONAL MATH]</span> Conditional onset-shift projection using frozen T2a slope and 7D8X/Table 6 IC50 penalties (not a clinical prediction or dosing guide).</p>
    <div class="controls">
      <div>
        <label>Structural GSM Tier</label>
        <select id="sel_tier" onchange="calcGsm()">
          <option value="1.27">Tier 3: PSEN1 E280A measured (1.27x IC50)</option>
          <option value="1180.2">Tier 2: PSEN2 N141I measured (1,180x IC50)</option>
          <option value="60">Tier 1: Representative steric clash (60x IC50)</option>
        </select>
      </div>
      <div>
        <label>Brain nivegacetor exposure: <span id="lbl_exp">346</span> ng/g</label>
        <input id="rng_exp" type="range" min="10" max="1500" step="10" value="346" oninput="calcGsm()" />
      </div>
      <div>
        <label>Start age fraction &tau;<sub>start</sub>: <span id="lbl_tau">0.0</span></label>
        <input id="rng_tau" type="range" min="0" max="0.95" step="0.05" value="0.0" oninput="calcGsm()" />
      </div>
    </div>
    <div id="gsm_out" class="grid2"></div>
    <p style="font-size:0.82rem;color:#475569;margin-top:12px;">
      Comparator: In vivo GSI 30 mg/kg collapses total A&beta; to <strong id="gsi_tot"></strong>% while lowering A&beta;37/A&beta;42 to <strong id="gsi_r37"></strong>x WT and raising A&beta;42/A&beta;40 to <strong id="gsi_r42"></strong>x WT (conditional T2a shift <strong id="gsi_dt"></strong> yr).
    </p>
  </section>

  <section id="t3" class="panel">
    <p><span class="tag">[OBSERVED DATA]</span> RCSB cryo-EM 7D8X (GZR = E2012 GSM; zero mismatches vs UniProt P49768) and 6IYC (Q112C crosslink detected) mapped across 220 unique human PSEN1/PSEN2 variants.</p>
    <div id="kpi_tiers" class="grid2"></div>
    <h3>Direct Contact Shell Paralog Differences (&lt; 8.0 &Aring; to 7D8X GZR)</h3>
    <table id="tbl_diffs"></table>
    <h3>Tier 1 Human Variants Requiring Pre-Trial GSM Screening (&lt; 8.0 &Aring;)</h3>
    <table id="tbl_tier1"></table>
  </section>

  <section id="t4" class="panel">
    <p><span class="tag">[OBSERVED DATA]</span> Living human sporadic CSF (PMC9464800 Table 3: 38 CN, 25 MCI, 16 AD) and negative-test ledger (cell-free liposome and sequence VEP saturation).</p>
    <h3>Living Human CSF Discrimination (AD vs CN &amp; MCI vs CN)</h3>
    <table id="tbl_csf"></table>
    <h3>Cell-Free Liposome &amp; Variant-Effect-Predictor Benchmark vs PSEN1 AAO</h3>
    <table id="tbl_veps"></table>
  </section>

  <footer>
    Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Zero external network resources loaded.
  </footer>
</main>
<script>
const DATA = {data_js};

function showTab(id, btn) {{
  document.querySelectorAll('.panel').forEach(p => p.classList.remove('active'));
  document.querySelectorAll('.tab').forEach(b => b.classList.remove('active'));
  document.getElementById(id).classList.add('active');
  btn.classList.add('active');
}}

function init() {{
  // Tab 1 KPIs
  const m1k = document.getElementById('kpi_m1');
  ['T0','T1','T2a','T2b'].forEach(k => {{
    const d = DATA.m1_core[k];
    m1k.innerHTML += `<div class="kpi"><div class="label">Liu 2023 ${{k}} (n=${{d.n}})</div><div class="val">R&sup2;=${{d.r2.toFixed(3)}} &middot; MAE=${{d.mae.toFixed(2)}} yr</div><div style="font-size:0.78rem;color:#475569">r=${{d.r.toFixed(3)}}, &rho;=${{d.rho.toFixed(3)}}, AIC=${{d.aic.toFixed(1)}}</div></div>`;
  }});

  // OOS table
  let oosHtml = '<tr><th>Holdout</th><th>Model</th><th>n</th><th>MAE (yr)</th><th>r</th><th>R&sup2;<sub>ref</sub></th></tr>';
  ['T0','T1','T2a','T2b'].forEach(m => {{
    const r = DATA.h1_all[m];
    oosHtml += `<tr><td>H1 Petit MEF (all)</td><td>${{m}}</td><td>${{r.n}}</td><td>${{r.mae.toFixed(2)}}</td><td>${{r.pearson_r.toFixed(3)}}</td><td>${{r.r2_vs_ref.toFixed(3)}}</td></tr>`;
  }});
  Object.entries(DATA.h2_dilution).forEach(([k,v]) => {{
    oosHtml += `<tr><td>H2 PSEN2 (${{k}}, w=${{v.w}})</td><td>T2a / T0</td><td>67</td><td>${{v.t2a_mae}} / ${{v.t0_mae}}</td><td>-</td><td>${{v.t2a_r2}} / ${{v.t0_r2}}</td></tr>`;
  }});
  document.getElementById('tbl_oos').innerHTML = oosHtml;

  let prHtml = '<tr><th>PSEN2</th><th>PSEN1</th><th>PSEN2 AAO</th><th>PSEN1 AAO</th><th>&Delta;AAO (yr)</th></tr>';
  DATA.h2_pairs.forEach(p => {{
    prHtml += `<tr><td>${{p.psen2_variant}}</td><td>${{p.psen1_variant}}</td><td>${{p.psen2_aao}}</td><td>${{p.psen1_aao}}</td><td>+${{p.delta_aao_p2_minus_p1.toFixed(1)}}</td></tr>`;
  }});
  document.getElementById('tbl_pairs').innerHTML = prHtml;

  // Tab 3 Tiers
  const kt = document.getElementById('kpi_tiers');
  Object.entries(DATA.tier_counts).forEach(([k,v]) => {{
    kt.innerHTML += `<div class="kpi"><div class="label">${{k}}</div><div class="val">${{v}} variants</div></div>`;
  }});
  let dfHtml = '<tr><th>PSEN1</th><th>PSEN2</th><th>Dist to GZR (&Aring;)</th></tr>';
  DATA.mwc.direct_shell_lt8A_paralog_diffs.forEach(r => {{
    dfHtml += `<tr><td>${{r.psen1_aa}}${{r.psen1_resnum}}</td><td>${{r.psen2_aa}}${{Math.round(r.psen2_resnum)}}</td><td>${{r.dist_7d8x_gzr_gsm_A.toFixed(2)}}</td></tr>`;
  }});
  document.getElementById('tbl_diffs').innerHTML = dfHtml;
  let t1Html = '<tr><th>Gene</th><th>Variant</th><th>AAO</th><th>Dist GZR (&Aring;)</th><th>Dist Dyad (&Aring;)</th></tr>';
  DATA.tier1.forEach(r => {{
    t1Html += `<tr><td>${{r.gene}}</td><td>${{r.variant}}</td><td>${{r.aao === null ? '-' : r.aao}}</td><td>${{r.dist_gzr_A.toFixed(2)}}</td><td>${{r.dist_dyad_A.toFixed(2)}}</td></tr>`;
  }});
  document.getElementById('tbl_tier1').innerHTML = t1Html;

  // Tab 4 CSF + VEPs
  let csfHtml = '<tr><th>Marker</th><th>AD vs CN AUC</th><th>AD PR-AUC</th><th>MCI vs CN AUC</th><th>MCI PR-AUC</th></tr>';
  Object.keys(DATA.h4_ad).forEach(k => {{
    csfHtml += `<tr><td>${{k}}</td><td>${{DATA.h4_ad[k].auc.toFixed(3)}}</td><td>${{DATA.h4_ad[k].pr.toFixed(3)}}</td><td>${{DATA.h4_mci[k].auc.toFixed(3)}}</td><td>${{DATA.h4_mci[k].pr.toFixed(3)}}</td></tr>`;
  }});
  document.getElementById('tbl_csf').innerHTML = csfHtml;

  let vHtml = '<tr><th>Predictor</th><th>n</th><th>Pearson r</th><th>Spearman &rho;</th></tr>';
  Object.entries(DATA.h3_veps).forEach(([k,v]) => {{
    vHtml += `<tr><td>${{k}}</td><td>${{v.n}}</td><td>${{v.r.toFixed(3)}}</td><td>${{v.rho.toFixed(3)}}</td></tr>`;
  }});
  document.getElementById('tbl_veps').innerHTML = vHtml;

  document.getElementById('gsi_tot').textContent = DATA.gsi.ab_total_pct.toFixed(1);
  document.getElementById('gsi_r37').textContent = DATA.gsi.r37_42_rel_wt.toFixed(2);
  document.getElementById('gsi_r42').textContent = DATA.gsi.r42_40_rel_wt.toFixed(2);
  document.getElementById('gsi_dt').textContent = DATA.gsi.T2a_full_delta_aao_yr.p50.toFixed(1);

  calcGsm();
}}

function calcGsm() {{
  const fold = parseFloat(document.getElementById('sel_tier').value);
  const exp = parseFloat(document.getElementById('rng_exp').value);
  const tau = parseFloat(document.getElementById('rng_tau').value);
  document.getElementById('lbl_exp').textContent = exp.toFixed(0);
  document.getElementById('lbl_tau').textContent = tau.toFixed(2);

  const eff = exp / fold;
  const h = DATA.hill37;
  const r37 = 1 + (h.emax_fold - 1) * Math.pow(eff, h.hill_h) / (Math.pow(h.ec50_ng_g, h.hill_h) + Math.pow(eff, h.hill_h));
  const med = DATA.slope_t2a * Math.log(r37) * (1 - tau);
  const lo = med * 0.65;
  const hi = med * 1.35;
  const pct = Math.min(100, Math.max(0, (med / 30) * 100));
  document.getElementById('gsm_out').innerHTML = `
    <div class="kpi"><div class="label">Effective A&beta;37/A&beta;42 Fold</div><div class="val">${{r37.toFixed(2)}}x WT</div><div style="font-size:0.78rem;color:#475569">Effective exposure: ${{eff.toFixed(1)}} ng/g</div></div>
    <div class="kpi"><div class="label">Conditional &Delta;AAO Shift (T2a)</div><div class="val">+${{med.toFixed(2)}} yr</div><div style="font-size:0.78rem;color:#475569">&plusmn;35% band: [${{lo.toFixed(2)}}, ${{hi.toFixed(2)}}] yr</div><div class="bar-bg"><div class="bar-fg" style="width:${{pct}}%"></div></div></div>
  `;
}}
init();
</script>
</body>
</html>
"""
    out = INTERACTIVE / "processivity_onset_gsm_explorer.html"
    out.write_text(html, encoding="utf-8")
    print(f"Explorer written: {out} ({out.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
