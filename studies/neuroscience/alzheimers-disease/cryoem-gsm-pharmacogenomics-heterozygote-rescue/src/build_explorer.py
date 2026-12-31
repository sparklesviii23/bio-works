"""Build 100% offline interactive HTML explorer for Study 15 (< 180 KB, zero external URLs)."""

from __future__ import annotations

import json

from src.common import INTERACTIVE, RESULTS, read_json


def main() -> None:
    INTERACTIVE.mkdir(parents=True, exist_ok=True)
    m1 = read_json(RESULTS / "module1_frozen_mwc_kernel.json")
    m2 = read_json(RESULTS / "module2_blind_multiscaffold.json")
    m3 = read_json(RESULTS / "module3_heterozygote_rescue.json")
    inv = read_json(RESULTS / "source_inventory.json")

    payload = {
        "kabsch_rmsd": round(inv["unified_cryoem_atlas"]["kabsch_rmsd_A"], 3),
        "app_closest": inv["unified_cryoem_atlas"]["app_closest_to_gzr"],
        "tier_by_gene": m1["tier_counts_by_gene"],
        "m2_chembl": m2["chembl1156480_ps1_panel"],
        "m2_ro": m2["pmc6945062_ro7019009_10mut"],
        "rg_check": m2["rg6289_two_variant_check"],
        "sub_comp": m3["subunit_competition_theorem"],
        "five_scaf": m3["five_scaffold_l166p_pmc11837686"],
        "class_by_gene": m3["mc_3gene_decision_map"]["class_counts_by_gene"],
        "at_risk": m3["mc_3gene_decision_map"]["top_at_risk_variants"],
        "all_vars": m3["mc_3gene_decision_map"]["all_compact"],
    }
    data_js = json.dumps(payload, separators=(",", ":"))

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Cryo-EM GSM Pharmacogenomics &amp; Heterozygote Rescue Explorer</title>
<style>
:root {{ --bg:#f8fafc; --card:#fff; --ink:#0f172a; --muted:#475569; --line:#e2e8f0; --teal:#0f766e; --navy:#14213d; --crimson:#b91c1c; }}
* {{ box-sizing:border-box; }}
body {{ margin:0; font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif; background:var(--bg); color:var(--ink); line-height:1.45; }}
header {{ background:var(--navy); color:#fff; padding:18px 24px; border-bottom:3px solid var(--teal); }}
header h1 {{ margin:0 0 6px; font-size:1.22rem; }}
header p {{ margin:0; font-size:0.85rem; color:#cbd5e1; }}
main {{ max-width:1120px; margin:18px auto; padding:0 16px 36px; }}
.tabs {{ display:flex; flex-wrap:wrap; gap:8px; margin-bottom:14px; }}
.tab {{ border:1px solid var(--line); background:var(--card); color:var(--ink); padding:8px 14px; border-radius:6px; cursor:pointer; font-size:0.88rem; font-weight:600; }}
.tab.active {{ background:var(--teal); color:#fff; border-color:var(--teal); }}
.panel {{ display:none; background:var(--card); border:1px solid var(--line); border-radius:8px; padding:18px; }}
.panel.active {{ display:block; }}
.grid {{ display:grid; grid-template-columns:repeat(auto-fit, minmax(230px,1fr)); gap:12px; margin-bottom:12px; }}
.kpi {{ border:1px solid var(--line); border-radius:6px; padding:12px; background:#f8fafc; }}
.kpi .lbl {{ font-size:0.76rem; color:var(--muted); text-transform:uppercase; }}
.kpi .val {{ font-size:1.2rem; font-weight:700; margin-top:2px; }}
table {{ width:100%; border-collapse:collapse; margin-top:10px; font-size:0.83rem; }}
th, td {{ border-bottom:1px solid var(--line); padding:6px 8px; text-align:left; }}
th {{ background:#f1f5f9; }}
input[type=text], select {{ padding:6px 8px; border:1px solid #cbd5e1; border-radius:5px; font-size:0.88rem; }}
footer {{ margin-top:18px; font-size:0.78rem; color:var(--muted); border-top:1px solid var(--line); padding-top:10px; }}
</style>
</head>
<body>
<header>
  <h1>Cryo-EM GSM Pharmacogenomics &amp; Heterozygote Allelic Rescue Explorer</h1>
  <p>Offline explorer — theoretical work, machine-verified. Not medical advice or clinical dosing guidance.</p>
</header>
<main>
  <div class="tabs">
    <button class="tab active" onclick="showTab('t1', this)">1. 239-Variant Rescue Map</button>
    <button class="tab" onclick="showTab('t2', this)">2. Multi-Scaffold Holdouts</button>
    <button class="tab" onclick="showTab('t3', this)">3. Heterozygote &amp; Subunit Theorem</button>
  </div>

  <section id="t1" class="panel active">
    <div id="kpis" class="grid"></div>
    <div style="margin:10px 0;">
      <label>Filter gene: <select id="flt_gene" onchange="renderVars()"><option value="ALL">All (239)</option><option value="PSEN1">PSEN1</option><option value="PSEN2">PSEN2</option><option value="APP">APP TMD</option></select></label>
      <label style="margin-left:10px;">Class: <select id="flt_cls" onchange="renderVars()"><option value="ALL">All</option><option value="At_Risk_Resistant">At-Risk Resistant</option><option value="Heterozygote_Rescuable">Het-Rescuable</option><option value="Homozygote_Sensitive">Hom-Sensitive</option></select></label>
      <label style="margin-left:10px;">Search: <input type="text" id="flt_q" placeholder="e.g. L705V, F177S" oninput="renderVars()" /></label>
    </div>
    <table id="tbl_vars"></table>
  </section>

  <section id="t2" class="panel">
    <p><strong>[OBSERVED DATA]</strong> Zero-refit comparison on ChEMBL1156480 acidic GSMs (n=9 mutants, 46 rows) and PMC6945062 RO7019009 (10 mutants).</p>
    <h3>ChEMBL1156480 Acidic GSM Panel</h3>
    <table id="tbl_ch"></table>
    <h3>PMC6945062 RO7019009 10-Mutant Panel</h3>
    <table id="tbl_ro"></table>
  </section>

  <section id="t3" class="panel">
    <p><strong>[CONDITIONAL MATH]</strong> Subunit-competition displacement matches transfected H4+PSEN2 N141I IC50 while physiological heterozygosity retains WT PSEN1 compensation.</p>
    <div id="sub_kpis" class="grid"></div>
    <h3>Five-Scaffold PS1 L166P Rescue (PMC11837686)</h3>
    <table id="tbl_scaf"></table>
  </section>

  <footer>
    Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Zero external network resources loaded.
  </footer>
</main>
<script>
const D = {data_js};
function showTab(id, btn) {{
  document.querySelectorAll('.panel').forEach(p => p.classList.remove('active'));
  document.querySelectorAll('.tab').forEach(b => b.classList.remove('active'));
  document.getElementById(id).classList.add('active');
  btn.classList.add('active');
}}
function renderVars() {{
  const g = document.getElementById('flt_gene').value;
  const c = document.getElementById('flt_cls').value;
  const q = document.getElementById('flt_q').value.trim().toUpperCase();
  const rows = D.all_vars.filter(r =>
    (g === 'ALL' || r.gene === g) &&
    (c === 'ALL' || r.rescue_class === c) &&
    (!q || r.variant.toUpperCase().includes(q))
  ).sort((a,b) => a.hom_ab42_drop_p50 - b.hom_ab42_drop_p50);
  let h = '<tr><th>Gene</th><th>Variant</th><th>Tier</th><th>Dist GZR (&Aring;)</th><th>Hom A&beta;42 Drop (%)</th><th>Het A&beta;42 Drop (%)</th><th>Class</th></tr>';
  rows.slice(0, 80).forEach(r => {{
    h += `<tr><td>${{r.gene}}</td><td>${{r.variant}}</td><td>${{r.gsm_tier}}</td><td>${{r.dist_gzr_A === null ? '-' : r.dist_gzr_A.toFixed(2)}}</td><td>${{r.hom_ab42_drop_p50.toFixed(1)}} [${{r.hom_ab42_drop_p05.toFixed(1)}}, ${{r.hom_ab42_drop_p95.toFixed(1)}}]</td><td>${{r.het_ab42_drop_p50.toFixed(1)}}</td><td>${{r.rescue_class}}</td></tr>`;
  }});
  document.getElementById('tbl_vars').innerHTML = h;
}}
function init() {{
  const tot = D.all_vars.length;
  const nAt = D.all_vars.filter(r => r.rescue_class === 'At_Risk_Resistant').length;
  const nHet = D.all_vars.filter(r => r.rescue_class === 'Heterozygote_Rescuable').length;
  document.getElementById('kpis').innerHTML = `
    <div class="kpi"><div class="lbl">6IYC to 7D8X Kabsch RMSD</div><div class="val">${{D.kabsch_rmsd}} &Aring;</div></div>
    <div class="kpi"><div class="lbl">Closest APP Residue to GZR</div><div class="val">${{D.app_closest.aa}}${{D.app_closest.resnum}} (${{D.app_closest.dist_A.toFixed(2)}} &Aring;)</div></div>
    <div class="kpi"><div class="lbl">Het-Rescuable / Total</div><div class="val">${{nHet}} / ${{tot}}</div></div>
    <div class="kpi"><div class="lbl">At-Risk Resistant / Total</div><div class="val">${{nAt}} / ${{tot}}</div></div>
  `;
  renderVars();

  let ch = '<tr><th>Mutant</th><th>n</th><th>Mean A&beta;42 (%)</th><th>Dist GZR (&Aring;)</th><th>M2 Barrier (kcal/mol)</th></tr>';
  D.m2_chembl.mutant_records.forEach(r => {{
    ch += `<tr><td>${{r.mutation}}</td><td>${{r.n_obs}}</td><td>${{r.mean_ab42_pct_val.toFixed(1)}}</td><td>${{r.dist_gzr_A.toFixed(1)}}</td><td>${{r.m2_barrier.toFixed(2)}}</td></tr>`;
  }});
  document.getElementById('tbl_ch').innerHTML = ch;

  let ro = '<tr><th>Variant</th><th>Refractory</th><th>Dist GZR (&Aring;)</th><th>ddG E-S</th><th>M2 Barrier</th><th>AlphaMissense</th></tr>';
  D.m2_ro.records.forEach(r => {{
    ro += `<tr><td>${{r.variant}}</td><td>${{r.is_refractory ? 'Yes (partial)' : 'No'}}</td><td>${{r.dist_gzr_A.toFixed(1)}}</td><td>${{r.ddg_es.toFixed(2)}}</td><td>${{r.m2.toFixed(2)}}</td><td>${{r.m0 === null ? 'missing' : r.m0.toFixed(3)}}</td></tr>`;
  }});
  document.getElementById('tbl_ro').innerHTML = ro;

  const sc = D.sub_comp;
  document.getElementById('sub_kpis').innerHTML = `
    <div class="kpi"><div class="lbl">Cofactor Displacement &theta;</div><div class="val">${{(sc.theta_overexpression_matching_endog_ic50*100).toFixed(1)}}%</div></div>
    <div class="kpi"><div class="lbl">KO N141I Lowering (200 nM)</div><div class="val">${{(100 - sc.ko_n141i_ab42_pct_remaining).toFixed(1)}}%</div></div>
    <div class="kpi"><div class="lbl">Physiological Het N141I/+</div><div class="val">${{sc.physiological_het_n141i_ab42_pct_lowering.toFixed(1)}}%</div></div>
  `;
  let sh = '<tr><th>Scaffold</th><th>Class</th><th>WT IC50 (nM)</th><th>Dose (nM)</th><th>Hom Drop (%)</th><th>Het Drop (%)</th></tr>';
  D.five_scaf.forEach(r => {{
    sh += `<tr><td>${{r.name}}</td><td>${{r.chem_class}}</td><td>${{r.wt_ic50_nm}}</td><td>${{r.test_dose_nm}}</td><td>${{((1-r.model_ab42_rem_hom_l166p)*100).toFixed(1)}}</td><td>${{((1-r.model_ab42_rem_het_l166p)*100).toFixed(1)}}</td></tr>`;
  }});
  document.getElementById('tbl_scaf').innerHTML = sh;
}}
init();
</script>
</body>
</html>
"""
    out = INTERACTIVE / "gsm_pharmacogenomics_rescue_explorer.html"
    out.write_text(html, encoding="utf-8")
    print(f"Study 15 explorer written: {out} ({out.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
