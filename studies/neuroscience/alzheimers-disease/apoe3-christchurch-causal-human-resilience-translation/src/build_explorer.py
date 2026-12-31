"""Build 100% offline interactive HTML explorer for Study 16 (< 220 KB, zero external URLs)."""

from __future__ import annotations

import json

from src.common import INTERACTIVE, RESULTS, read_json


def main() -> None:
    INTERACTIVE.mkdir(parents=True, exist_ok=True)
    m1 = read_json(RESULTS / "module1_frozen_christchurch_axes.json")
    m2 = read_json(RESULTS / "module2_apoech_and_asymad.json")
    m3 = read_json(RESULTS / "module3_multicohort_ad_hd.json")
    m4 = read_json(RESULTS / "module4_single_nucleus_511donors.json")

    # Compact ROSMAP & SEA-AD subsets for Tab 4
    ros_compact = {}
    for st, sd in m4["ROSMAP_427"]["by_stratum"].items():
        ros_compact[st] = {
            "n_donors": sd["n_donors"],
            "counts_path": sd["counts_path"],
            "counts_48subcohort": sd["counts_48subcohort"],
            "W_main": {
                ak: {
                    "raw_g": av["nonad_vs_ad_raw"]["hedges_g"],
                    "res_g": av["nonad_vs_ad_resid"]["hedges_g"],
                    "perm_p": av["random_22gene_perm"]["emp_p"],
                    "sub48_g": av["subcohort48_asymad_vs_sym_raw"]["hedges_g"],
                }
                for ak, av in sd["weights"]["W_main"].items()
            },
            "W_did": {
                ak: {
                    "raw_g": av["nonad_vs_ad_raw"]["hedges_g"],
                    "res_g": av["nonad_vs_ad_resid"]["hedges_g"],
                    "perm_p": av["random_22gene_perm"]["emp_p"],
                    "sub48_g": av["subcohort48_asymad_vs_sym_raw"]["hedges_g"],
                }
                for ak, av in sd["weights"]["W_did"].items()
            },
        }

    sea_compact = {}
    for rg in ("Assoc_Cortex", "V1C_Occipital"):
        rg_d = {}
        for st, sd in m4["SEAAD_84"]["by_region_group"][rg].items():
            rg_d[st] = {
                "n_donors": sd["n_donors"],
                "counts_adnc_high": sd["counts_adnc_high"],
                "counts_braak_V": sd["counts_braak_V"],
                "W_main": {
                    ak: {
                        "hi_g": av["adnc_high_raw"]["hedges_g"],
                        "hi_perm": av["perm_adnc_high"]["emp_p"],
                        "bv_g": av["braak_V_raw"]["hedges_g"],
                        "bv_perm": av["perm_braak_V"]["emp_p"],
                        "ih_res_g": av["adnc_ih_cps_age_sex_nuc_resid"]["hedges_g"],
                    }
                    for ak, av in sd["weights"]["W_main"].items()
                },
                "W_did": {
                    ak: {
                        "hi_g": av["adnc_high_raw"]["hedges_g"],
                        "hi_perm": av["perm_adnc_high"]["emp_p"],
                        "bv_g": av["braak_V_raw"]["hedges_g"],
                        "bv_perm": av["perm_braak_V"]["emp_p"],
                        "ih_res_g": av["adnc_ih_cps_age_sex_nuc_resid"]["hedges_g"],
                    }
                    for ak, av in sd["weights"]["W_did"].items()
                },
            }
        sea_compact[rg] = rg_d

    payload = {
        "m1_summary": m1["discovery_summary"],
        "m1_did": m1["did_summary"],
        "hb_paradox": m1["hb_ifn_baseline_vs_induction_paradox"],
        "h1_by_ct": m2["H1_gse206744_patient_apoech"]["by_cell_type"],
        "h1_by_ct_did": m2["H1_gse206744_patient_apoech"]["by_cell_type_W_did"],
        "h2_assoc": m2["H2_gse118553_association_cortex"],
        "h2_assoc_did": m2["H2_gse118553_association_cortex_W_did"],
        "h2_cereb": m2["H2_gse118553_cerebellum_control"],
        "h3_132": m3["GSE132903_mtg"],
        "h3_330": m3["GSE33000_pfc_ad_hd_ctrl"],
        "tot_bulk": m3["total_sporadic_donors_H2_plus_H3"],
        "tot_snrna": m4["total_snrna_donors"],
        "tot_all": m4["total_sporadic_donors_all_cohorts"],
        "tradeoff": m3["therapeutic_tradeoff_mc"],
        "rosmap": ros_compact,
        "rosmap_opp": m4["ROSMAP_427"]["neuron_glia_sign_opposition"],
        "seaad": sea_compact,
        "snrna_hits": m4["permutation_p_lt_005_hits"],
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
main {{ max-width:1180px; margin:18px auto; padding:0 16px 36px; }}
.tabs {{ display:flex; flex-wrap:wrap; gap:8px; margin-bottom:14px; }}
.tab {{ border:1px solid var(--line); background:var(--card); color:var(--ink); padding:8px 14px; border-radius:6px; cursor:pointer; font-size:0.86rem; font-weight:600; }}
.tab.active {{ background:var(--teal); color:#fff; border-color:var(--teal); }}
.panel {{ display:none; background:var(--card); border:1px solid var(--line); border-radius:8px; padding:18px; }}
.panel.active {{ display:block; }}
.grid {{ display:grid; grid-template-columns:repeat(auto-fit, minmax(220px,1fr)); gap:12px; margin-bottom:12px; }}
.kpi {{ border:1px solid var(--line); border-radius:6px; padding:12px; background:#f8fafc; }}
.kpi .lbl {{ font-size:0.74rem; color:var(--muted); text-transform:uppercase; }}
.kpi .val {{ font-size:1.15rem; font-weight:700; margin-top:2px; }}
table {{ width:100%; border-collapse:collapse; margin-top:10px; font-size:0.81rem; }}
th, td {{ border-bottom:1px solid var(--line); padding:6px 8px; text-align:left; }}
th {{ background:#f1f5f9; }}
.controls {{ margin:10px 0; display:flex; gap:10px; align-items:center; flex-wrap:wrap; }}
select {{ padding:5px 8px; border:1px solid var(--line); border-radius:4px; font-size:0.84rem; }}
footer {{ margin-top:18px; font-size:0.78rem; color:var(--muted); border-top:1px solid var(--line); padding-top:10px; }}
</style>
</head>
<body>
<header>
  <h1>APOE3 Christchurch (R136S) Causal-to-Human Resilience Translation</h1>
  <p>Offline explorer &mdash; theoretical work, machine-verified. Not medical advice or clinical dosing guidance.</p>
</header>
<main>
  <div class="tabs">
    <button class="tab active" onclick="showTab('t1', this)">1. Isogenic Discovery &amp; DiD</button>
    <button class="tab" onclick="showTab('t2', this)">2. APOE3ch Patient &amp; AsymAD</button>
    <button class="tab" onclick="showTab('t3', this)">3. 819-Brain AD vs HD</button>
    <button class="tab" onclick="showTab('t4', this)">4. 511-Brain Single-Nucleus Resolution</button>
  </div>
  <section id="t1" class="panel active">
    <p><strong>[OBSERVED DATA]</strong> Causal R136S knock-in discovery axes frozen prior to human holdouts: static post-challenge weights (W_main) and 2&times;2 factorial difference-in-differences interaction weights (W_did).</p>
    <table id="tbl_m1"></table>
    <h3>H_B (cGAS&ndash;STING / Type-1 IFN) Baseline-vs-Induction Breakdown in GSE297743 Tau (2 Batches)</h3>
    <table id="tbl_hb"></table>
  </section>
  <section id="t2" class="panel">
    <p><strong>[OBSERVED DATA]</strong> Zero-refit projection onto Colombian E280A/APOE3ch patient brain (GSE206744, N=1) and 112 sporadic GSE118553 donors.</p>
    <h3>Sporadic AsymAD vs Symptomatic AD (W_main vs W_did, Association Cortex vs Cerebellum Control)</h3>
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
  <section id="t4" class="panel">
    <p><strong>[OBSERVED DATA]</strong> Zero-refit single-nucleus cell-type-resolved holdout across 511 human brains (ROSMAP PFC n=427, 2.33M nuclei; Allen SEA-AD n=84 multiregion donors).</p>
    <div class="controls">
      <label for="sel_w"><strong>Weight set:</strong></label>
      <select id="sel_w" onchange="renderTab4()">
        <option value="W_did">W_did (2&times;2 Factorial R136S &times; Challenge)</option>
        <option value="W_main">W_main (Static Post-Challenge Level)</option>
      </select>
      <label for="sel_ax"><strong>Axis:</strong></label>
      <select id="sel_ax" onchange="renderTab4()">
        <option value="H_B_cGAS_STING_IFN">H_B (cGAS-STING / Type-1 IFN)</option>
        <option value="H_C_Lipid_OXPHOS_Synapse">H_C (Lipid / OXPHOS / Synapse)</option>
        <option value="H_A_HSPG_Endolysosomal">H_A (HSPG / Endolysosomal)</option>
      </select>
    </div>
    <div id="kpi_sn" class="grid"></div>
    <h3>ROSMAP 427: Cell-Type vs Synthetic Whole-Donor Bulk_All (Non-AD minus Pathologic AD)</h3>
    <table id="tbl_ros"></table>
    <h3>Allen SEA-AD 84: Pathology-Matched Resilience (Assoc. Cortex vs V1C Occipital Control)</h3>
    <table id="tbl_sea"></table>
    <div id="sn_hits"></div>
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
function renderTab4() {{
  const wn = document.getElementById('sel_w').value;
  const ak = document.getElementById('sel_ax').value;
  const opp = D.rosmap_opp[wn][ak];
  document.getElementById('kpi_sn').innerHTML = `
    <div class="kpi"><div class="lbl">Total Sporadic Human Brains</div><div class="val">${{D.tot_all}} (${{D.tot_bulk}} bulk + ${{D.tot_snrna}} snRNA)</div></div>
    <div class="kpi"><div class="lbl">ROSMAP RORB+ vs Mic Opposite Sign?</div><div class="val">${{opp.rorb_vs_mic_opposite_sign ? 'Yes' : 'No'}}</div></div>
    <div class="kpi"><div class="lbl">Bulk Attenuation vs Max Cell Type</div><div class="val">${{opp.bulk_attenuation_vs_max_ct.toFixed(3)}} g</div></div>
    <div class="kpi"><div class="lbl">Perm p &lt; 0.05 Hits (All Strata)</div><div class="val">${{D.snrna_hits.length}}</div></div>
  `;
  let hr = '<tr><th>Stratum</th><th>Donors</th><th>Raw Non-AD&minus;AD g</th><th>Resid. g</th><th>Perm p (1,000x)</th><th>48-Donor AsymAD&minus;Sym g</th></tr>';
  Object.entries(D.rosmap).forEach(([st, sd]) => {{
    const v = sd[wn][ak];
    hr += `<tr><td>${{st}}</td><td>${{sd.n_donors}}</td><td>${{v.raw_g.toFixed(3)}}</td><td>${{v.res_g.toFixed(3)}}</td><td>${{v.perm_p.toFixed(3)}}</td><td>${{v.sub48_g.toFixed(3)}}</td></tr>`;
  }});
  document.getElementById('tbl_ros').innerHTML = hr;

  let hs = '<tr><th>Stratum (Assoc. Cortex)</th><th>ADNC High g (perm p)</th><th>Braak V g (perm p)</th><th>IH CPS-Resid g</th><th>V1C Ctrl High g</th></tr>';
  Object.entries(D.seaad.Assoc_Cortex).forEach(([st, sd]) => {{
    const v = sd[wn][ak];
    const v1 = D.seaad.V1C_Occipital[st] ? D.seaad.V1C_Occipital[st][wn][ak].hi_g.toFixed(3) : 'n/a';
    hs += `<tr><td>${{st}}</td><td>${{v.hi_g.toFixed(3)}} (${{v.hi_perm.toFixed(3)}})</td><td>${{v.bv_g.toFixed(3)}} (${{v.bv_perm.toFixed(3)}})</td><td>${{v.ih_res_g.toFixed(3)}}</td><td>${{v1}}</td></tr>`;
  }});
  document.getElementById('tbl_sea').innerHTML = hs;

  let hh = '';
  if (D.snrna_hits.length > 0) {{
    hh = '<h3>Strata Clearing 1,000&times; Random 22-Gene Permutation (p &lt; 0.05)</h3><table><tr><th>Cohort</th><th>Stratum</th><th>Contrast</th><th>Weights</th><th>Axis</th><th>g</th><th>perm p</th></tr>';
    D.snrna_hits.forEach(x => {{
      hh += `<tr><td>${{x.cohort}}</td><td>${{x.stratum}}</td><td>${{x.contrast}}</td><td>${{x.weights}}</td><td>${{x.axis}}</td><td>${{x.g.toFixed(3)}}</td><td>${{x.perm_p.toFixed(3)}}</td></tr>`;
    }});
    hh += '</table>';
  }} else {{
    hh = '<p><em>Zero stratum &times; axis &times; weight combinations cleared p &lt; 0.05 against 1,000 random 22-gene permutations.</em></p>';
  }}
  document.getElementById('sn_hits').innerHTML = hh;
}}
function init() {{
  let h1 = '<tr><th>Axis</th><th>hiPSC 3v3 g</th><th>MG Amyloid g</th><th>MG Tau g</th><th>DiD Tau &beta; (t)</th><th>DiD B1 / B2</th><th>DiD Amyl &beta;</th></tr>';
  Object.keys(D.m1_summary).forEach(k => {{
    const s = D.m1_summary[k];
    const d = D.m1_did[k];
    h1 += `<tr><td>${{k}}</td><td>${{s.hipsc_clone_3v3_mean_g.toFixed(3)}}</td><td>${{s.microglia_amyloid_mean_g.toFixed(3)}}</td><td>${{s.microglia_tau_mean_g.toFixed(3)}}</td><td>${{d.mean_beta_did_tau.toFixed(3)}} (${{d.mean_t_did_tau.toFixed(2)}})</td><td>${{d.mean_dd_batch1.toFixed(2)}} / ${{d.mean_dd_batch2.toFixed(2)}}</td><td>${{d.mean_beta_did_amyl.toFixed(3)}}</td></tr>`;
  }});
  document.getElementById('tbl_m1').innerHTML = h1;

  let hbp = '<tr><th>Batch</th><th>WT Ctrl</th><th>WT Tau</th><th>Ch Ctrl</th><th>Ch Tau</th><th>WT Jump</th><th>Ch Jump</th><th>DiD (&Delta;&Delta;)</th></tr>';
  ['batch1', 'batch2'].forEach(b => {{
    const t = D.hb_paradox.trajectories[b];
    hbp += `<tr><td>${{b}}</td><td>${{t.WT_Ctrl.toFixed(2)}}</td><td>${{t.WT_Tau.toFixed(2)}}</td><td>${{t.Ch_Ctrl.toFixed(2)}}</td><td>${{t.Ch_Tau.toFixed(2)}}</td><td>${{t.wt_tau_jump.toFixed(2)}}</td><td>${{t.ch_tau_jump.toFixed(2)}}</td><td>${{t.did_interaction.toFixed(2)}}</td></tr>`;
  }});
  document.getElementById('tbl_hb').innerHTML = hbp;

  let h2 = '<tr><th>Axis</th><th>W_main g (perm p)</th><th>W_main Resid g</th><th>W_did g (perm p)</th><th>Cerebellum g</th></tr>';
  Object.entries(D.h2_assoc.axes).forEach(([k,v]) => {{
    const vd = D.h2_assoc_did.axes[k];
    const cer = D.h2_cereb.axes[k].asymad_vs_ad_raw.hedges_g;
    h2 += `<tr><td>${{k}}</td><td>${{v.asymad_vs_ad_raw.hedges_g.toFixed(3)}} (${{v.random_22gene_perm.emp_p.toFixed(3)}})</td><td>${{v.asymad_vs_ad_resid_neuron_age_sex.hedges_g.toFixed(3)}}</td><td>${{vd.asymad_vs_ad_raw.hedges_g.toFixed(3)}} (${{vd.random_22gene_perm.emp_p.toFixed(3)}})</td><td>${{cer.toFixed(3)}}</td></tr>`;
  }});
  document.getElementById('tbl_h2').innerHTML = h2;

  let p1 = '<tr><th>Cell Type</th><th>H_A W_main</th><th>H_B W_main</th><th>H_B W_did</th><th>H_C W_main</th></tr>';
  Object.entries(D.h1_by_ct).forEach(([ct,v]) => {{
    const vd = D.h1_by_ct_did[ct];
    p1 += `<tr><td>${{ct}}</td><td>${{v.H_A_HSPG_Endolysosomal.delta_spared_minus_occipital.toFixed(3)}}</td><td>${{v.H_B_cGAS_STING_IFN.delta_spared_minus_occipital.toFixed(3)}}</td><td>${{vd.H_B_cGAS_STING_IFN.delta_spared_minus_occipital.toFixed(3)}}</td><td>${{v.H_C_Lipid_OXPHOS_Synapse.delta_spared_minus_occipital.toFixed(3)}}</td></tr>`;
  }});
  document.getElementById('tbl_h1').innerHTML = p1;

  document.getElementById('kpi_tot').innerHTML = `
    <div class="kpi"><div class="lbl">Total Sporadic Donors (All Cohorts)</div><div class="val">${{D.tot_all}}</div></div>
    <div class="kpi"><div class="lbl">Bulk Cohorts (H2+H3)</div><div class="val">${{D.tot_bulk}}</div></div>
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

  let tr = '<tr><th>Axis</th><th>Net Score Median</th><th>5th&ndash;95th Interval</th><th>Systemic Penalty</th></tr>';
  Object.entries(D.tradeoff).forEach(([k,v]) => {{
    tr += `<tr><td>${{k}}</td><td>${{v.net_score_p50.toFixed(3)}}</td><td>[${{v.net_score_p05.toFixed(3)}}, ${{v.net_score_p95.toFixed(3)}}]</td><td>${{v.systemic_risk_penalty_base.toFixed(2)}}</td></tr>`;
  }});
  document.getElementById('tbl_tr').innerHTML = tr;

  renderTab4();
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
