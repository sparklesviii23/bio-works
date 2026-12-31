"""Build 100% offline interactive HTML explorer for Study 16 (< 180 KB, zero external URLs)."""

from __future__ import annotations

import json

from src.common import INTERACTIVE, RESULTS, read_json


def main() -> None:
    INTERACTIVE.mkdir(parents=True, exist_ok=True)
    m1 = read_json(RESULTS / "module1_frozen_christchurch_axes.json")
    m2 = read_json(RESULTS / "module2_apoech_and_asymad.json")
    m3 = read_json(RESULTS / "module3_multicohort_ad_hd.json")
    inv = read_json(RESULTS / "source_inventory.json")

    payload = {
        "m1_summary": m1["discovery_summary"],
        "h1_by_ct": m2["H1_gse206744_patient_apoech"]["by_cell_type"],
        "h2_assoc": m2["H2_gse118553_association_cortex"],
        "h2_cereb": m2["H2_gse118553_cerebellum_control"],
        "h3_132": m3["GSE132903_mtg"],
        "h3_330": m3["GSE33000_pfc_ad_hd_ctrl"],
        "tot_donors": m3["total_sporadic_donors_H2_plus_H3"],
        "tradeoff": m3["therapeutic_tradeoff_mc"],
    }
    data_js = json.dumps(payload, separators=(",", ":"))

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>APOE3 Christchurch Causal-to-Human Translation Explorer</title>
<style>
:root {{ --bg:#f8fafc; --card:#fff; --ink:#0f172a; --muted:#475569; --line:#e2e8f0; --teal:#0f766e; --navy:#14213d; }}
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
.grid {{ display:grid; grid-template-columns:repeat(auto-fit, minmax(240px,1fr)); gap:12px; margin-bottom:12px; }}
.kpi {{ border:1px solid var(--line); border-radius:6px; padding:12px; background:#f8fafc; }}
.kpi .lbl {{ font-size:0.76rem; color:var(--muted); text-transform:uppercase; }}
.kpi .val {{ font-size:1.2rem; font-weight:700; margin-top:2px; }}
table {{ width:100%; border-collapse:collapse; margin-top:10px; font-size:0.83rem; }}
th, td {{ border-bottom:1px solid var(--line); padding:6px 8px; text-align:left; }}
th {{ background:#f1f5f9; }}
footer {{ margin-top:18px; font-size:0.78rem; color:var(--muted); border-top:1px solid var(--line); padding-top:10px; }}
</style>
</head>
<body>
<header>
  <h1>APOE3 Christchurch (R136S) Causal-to-Human Resilience Translation</h1>
  <p>Offline explorer — theoretical work, machine-verified. Not medical advice or clinical dosing guidance.</p>
</header>
<main>
  <div class="tabs">
    <button class="tab active" onclick="showTab('t1', this)">1. Isogenic Discovery</button>
    <button class="tab" onclick="showTab('t2', this)">2. APOE3ch Patient &amp; AsymAD</button>
    <button class="tab" onclick="showTab('t3', this)">3. 819-Brain AD vs HD</button>
  </div>
  <section id="t1" class="panel active">
    <p><strong>[OBSERVED DATA]</strong> Causal R136S knock-in discovery axes frozen prior to human holdouts (GSE338592 strict 3-vs-3 clones + GSE297743 microglia).</p>
    <table id="tbl_m1"></table>
  </section>
  <section id="t2" class="panel">
    <p><strong>[OBSERVED DATA]</strong> Zero-refit projection onto Colombian E280A/APOE3ch patient brain (GSE206744, N=1) and 112 sporadic GSE118553 donors.</p>
    <h3>Sporadic AsymAD vs Symptomatic AD (Association Cortex Donor Mean vs Cerebellum Control)</h3>
    <table id="tbl_h2"></table>
    <h3>Colombian APOE3ch Patient: Spared (Frontal Pole + Hipp) minus Occipital Breakthrough</h3>
    <table id="tbl_h1"></table>
  </section>
  <section id="t3" class="panel">
    <p><strong>[OBSERVED DATA]</strong> Zero-refit replication across GSE132903 MTG (n=195) and GSE33000 PFC (n=624: AD, Huntington's Disease, Controls).</p>
    <div id="kpi_tot" class="grid"></div>
    <table id="tbl_h3"></table>
    <h3>Exploratory Target Mimicry vs Systemic-Risk Trade-Off (500 MC Draws, &plusmn;35%)</h3>
    <table id="tbl_tr"></table>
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
function init() {{
  let h1 = '<tr><th>Axis</th><th>hiPSC 3v3 mean g</th><th>Microglia Amyloid g</th><th>Microglia Tau g</th><th>Up/Down (Tau)</th></tr>';
  Object.entries(D.m1_summary).forEach(([k,v]) => {{
    h1 += `<tr><td>${{k}}</td><td>${{v.hipsc_clone_3v3_mean_g.toFixed(3)}}</td><td>${{v.microglia_amyloid_mean_g.toFixed(3)}}</td><td>${{v.microglia_tau_mean_g.toFixed(3)}}</td><td>${{v.n_up_tau}}/${{v.n_down_tau}}</td></tr>`;
  }});
  document.getElementById('tbl_m1').innerHTML = h1;

  let h2 = '<tr><th>Axis</th><th>Raw AsymAD&minus;AD g (p)</th><th>Resid. (neuron+age+sex) g</th><th>Perm p (1,000x)</th><th>Cerebellum g</th></tr>';
  Object.entries(D.h2_assoc.axes).forEach(([k,v]) => {{
    const cer = D.h2_cereb.axes[k].asymad_vs_ad_raw.hedges_g;
    h2 += `<tr><td>${{k}}</td><td>${{v.asymad_vs_ad_raw.hedges_g.toFixed(3)}} (${{v.asymad_vs_ad_raw.welch_p.toExponential(2)}})</td><td>${{v.asymad_vs_ad_resid_neuron_age_sex.hedges_g.toFixed(3)}}</td><td>${{v.random_22gene_perm.emp_p.toFixed(3)}}</td><td>${{cer.toFixed(3)}}</td></tr>`;
  }});
  document.getElementById('tbl_h2').innerHTML = h2;

  let p1 = '<tr><th>Cell Type</th><th>H_A &Delta;</th><th>H_B &Delta;</th><th>H_C &Delta;</th></tr>';
  Object.entries(D.h1_by_ct).forEach(([ct,v]) => {{
    p1 += `<tr><td>${{ct}}</td><td>${{v.H_A_HSPG_Endolysosomal.delta_spared_minus_occipital.toFixed(3)}}</td><td>${{v.H_B_cGAS_STING_IFN.delta_spared_minus_occipital.toFixed(3)}}</td><td>${{v.H_C_Lipid_OXPHOS_Synapse.delta_spared_minus_occipital.toFixed(3)}}</td></tr>`;
  }});
  document.getElementById('tbl_h1').innerHTML = p1;

  document.getElementById('kpi_tot').innerHTML = `
    <div class="kpi"><div class="lbl">Total Sporadic Donors (H2+H3)</div><div class="val">${{D.tot_donors}}</div></div>
    <div class="kpi"><div class="lbl">GSE132903 MTG</div><div class="val">${{D.h3_132.n_total}} (ND=${{D.h3_132.counts.ND}}, AD=${{D.h3_132.counts.AD}})</div></div>
    <div class="kpi"><div class="lbl">GSE33000 PFC</div><div class="val">${{D.h3_330.n_total}} (AD=${{D.h3_330.counts.AD}}, HD=${{D.h3_330.counts.HD}}, Ctrl=${{D.h3_330.counts.Ctrl}})</div></div>
  `;
  let h3 = '<tr><th>Axis</th><th>MTG ND&minus;AD g (resid)</th><th>PFC Ctrl&minus;AD g</th><th>PFC Ctrl&minus;HD g</th><th>PFC HD&minus;AD resid g (p)</th><th>HD vs AD AUC</th></tr>';
  Object.keys(D.h3_132.axes).forEach(k => {{
    const a1 = D.h3_132.axes[k];
    const a3 = D.h3_330.axes[k];
    h3 += `<tr><td>${{k}}</td><td>${{a1.ctrl_vs_ad_raw.hedges_g.toFixed(3)}} (${{a1.ctrl_vs_ad_resid.hedges_g.toFixed(3)}})</td><td>${{a3.ctrl_vs_ad_raw.hedges_g.toFixed(3)}}</td><td>${{a3.ctrl_vs_hd_raw.hedges_g.toFixed(3)}}</td><td>${{a3.hd_vs_ad_specificity_resid.hedges_g.toFixed(3)}} (${{a3.hd_vs_ad_specificity_resid.welch_p.toExponential(2)}})</td><td>${{a3.hd_vs_ad_specificity_raw.auc.toFixed(3)}}</td></tr>`;
  }});
  document.getElementById('tbl_h3').innerHTML = h3;

  let tr = '<tr><th>Axis</th><th>Net Score Median</th><th>5th–95th Interval</th><th>Systemic Penalty</th></tr>';
  Object.entries(D.tradeoff).forEach(([k,v]) => {{
    tr += `<tr><td>${{k}}</td><td>${{v.net_score_p50.toFixed(3)}}</td><td>[${{v.net_score_p05.toFixed(3)}}, ${{v.net_score_p95.toFixed(3)}}]</td><td>${{v.systemic_risk_penalty_base.toFixed(2)}}</td></tr>`;
  }});
  document.getElementById('tbl_tr').innerHTML = tr;
}}
init();
</script>
</body>
</html>
"""
    out = INTERACTIVE / "christchurch_resilience_translation_explorer.html"
    out.write_text(html, encoding="utf-8")
    print(f"Study 16 explorer written: {out} ({out.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
