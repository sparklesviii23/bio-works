"""Build 100% offline interactive HTML explorer for Millennium Problem #08 (zero external URLs).

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json

from src.common import INTERACTIVE, RESULTS, read_json


def main() -> None:
    INTERACTIVE.mkdir(parents=True, exist_ok=True)
    m0 = read_json(RESULTS / "module0_millennium12_scout.json")
    m1 = read_json(RESULTS / "module1_symbolic_theorems.json")
    m3 = read_json(RESULTS / "module3_pdb_geometry_and_zeroshot.json")
    m4 = read_json(RESULTS / "module4_specificity_epistasis_holdouts.json")
    m5 = read_json(RESULTS / "module5_human_proteome_and_blueprint.json")

    payload = {
        "scout": m0["problems"],
        "t1": m1["theorems"]["T1"]["mc_500_37C"],
        "t3_gain": m1["theorems"]["T3"]["gain_alpha050_over_alpha100"],
        "t6": {
            "p1_50": m1["theorems"]["T6"]["p1_for_Ppass_50pct"],
            "p1_90": m1["theorems"]["T6"]["p1_for_Ppass_90pct"],
        },
        "pdbs": m3["pdb_geometry"],
        "rama_beta": [m3["rama_P4_P1_in_beta_basin"], m3["rama_P4_P1_total_residues"]],
        "lvb_lvm": m3["tev_1LVB_vs_1LVM_product_retention"],
        "s8": m3["table_s8_prospective_19_audit"],
        "h4a": m4["Holdout_4A_HCV_NS3_4A"],
        "h4b_bc": m4["Holdout_4B_TEV_LOGO"]["broadening_wt_to_l2f_shannon_core"],
        "h4b_logo": m4["Holdout_4B_TEV_LOGO"]["logo_results"],
        "prot": m5["human_proteome_scan"]["canonical_motif_scan"],
        "prot_n": m5["human_proteome_scan"]["n_proteins_scanned"],
        "tev_haz": m5["human_proteome_scan"]["tev_wt_vs_l2f_near_consensus_scan"],
        "cov": m5["human_proteome_scan"]["endogenous_target_accessibility_coverage_1000"],
        "kin": m5["kinetics_specificity_frontier"]["rows"],
        "sim": m5["futurehouse_20target_simulation"]["strategies"],
        "k8": m5["futurehouse_20target_simulation"]["recommended_k8_basis_scaffolds"],
    }
    data_js = json.dumps(payload, separators=(",", ":"))

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Programmable Proteases: Specificity, Catalysis &amp; Zero-Shot Design Bounds</title>
<style>
:root {{ --bg:#f8fafc; --card:#fff; --ink:#0f172a; --muted:#475569; --line:#e2e8f0; --teal:#0f766e; --navy:#14213d; --amber:#d97706; --crimson:#b91c1c; }}
* {{ box-sizing:border-box; }}
body {{ margin:0; font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif; background:var(--bg); color:var(--ink); line-height:1.45; }}
header {{ background:var(--navy); color:#fff; padding:18px 24px; border-bottom:3px solid var(--teal); }}
header h1 {{ margin:0 0 6px; font-size:1.22rem; }}
header p {{ margin:0; font-size:0.84rem; color:#cbd5e1; }}
main {{ max-width:1180px; margin:18px auto; padding:0 16px 36px; }}
.tabs {{ display:flex; flex-wrap:wrap; gap:8px; margin-bottom:14px; }}
.tab {{ border:1px solid var(--line); background:var(--card); color:var(--ink); padding:8px 13px; border-radius:6px; cursor:pointer; font-size:0.84rem; font-weight:600; }}
.tab.active {{ background:var(--teal); color:#fff; border-color:var(--teal); }}
.panel {{ display:none; background:var(--card); border:1px solid var(--line); border-radius:8px; padding:18px; }}
.panel.active {{ display:block; }}
.grid {{ display:grid; grid-template-columns:repeat(auto-fit, minmax(210px,1fr)); gap:12px; margin-bottom:12px; }}
.kpi {{ border:1px solid var(--line); border-radius:6px; padding:12px; background:#f8fafc; }}
.kpi .lbl {{ font-size:0.72rem; color:var(--muted); text-transform:uppercase; }}
.kpi .val {{ font-size:1.15rem; font-weight:700; margin-top:2px; }}
table {{ width:100%; border-collapse:collapse; margin-top:10px; font-size:0.80rem; }}
th, td {{ border-bottom:1px solid var(--line); padding:6px 8px; text-align:left; }}
th {{ background:#f1f5f9; }}
.slider-row {{ display:flex; flex-wrap:wrap; gap:18px; align-items:center; margin:12px 0; padding:12px; background:#f1f5f9; border-radius:6px; }}
.slider-row label {{ font-size:0.82rem; font-weight:600; }}
footer {{ margin-top:18px; font-size:0.78rem; color:var(--muted); border-top:1px solid var(--line); padding-top:10px; }}
</style>
</head>
<body>
<header>
  <h1>Programmable Proteases: Specificity, Catalysis &amp; Zero-Shot Design Bounds</h1>
  <p>Pomirleanu Vlad-Andrei &mdash; FutureHouse Millennium Problem #08 &mdash; 100% offline explorer. Not medical advice or experimental validation.</p>
</header>
<main>
  <div class="tabs">
    <button class="tab active" onclick="showTab('t1', this)">1. 12-Problem Scout &amp; Theorems</button>
    <button class="tab" onclick="showTab('t2', this)">2. 14-PDB Geometry &amp; Table-S8</button>
    <button class="tab" onclick="showTab('t3', this)">3. 44,673-Substrate Holdouts</button>
    <button class="tab" onclick="showTab('t4', this)">4. 20,429-Protein Human Proteome</button>
    <button class="tab" onclick="showTab('t5', this)">5. 20-Target Zero-Shot Simulator</button>
  </div>

  <section id="t1" class="panel active">
    <div id="kpi_t1" class="grid"></div>
    <p><strong>[CONDITIONAL MATH]</strong> Objective tractability audit across all 12 FutureHouse Millennium Problems (0&ndash;3 per axis, max 12).</p>
    <table id="tbl_scout"></table>
  </section>

  <section id="t2" class="panel">
    <div id="kpi_t2" class="grid"></div>
    <h3>14 RCSB PDB Active-Site Complexes (UniProt-Audited)</h3>
    <table id="tbl_pdb"></table>
    <h3>19 Prospective Zero-Shot TEV Designs (Table-S8)</h3>
    <table id="tbl_s8"></table>
  </section>

  <section id="t3" class="panel">
    <div id="kpi_t3" class="grid"></div>
    <h3>Holdout 4A: HCV NS3/4A Unseen Triple Mutant (R170K_A171T_D183A, Zero-Refit)</h3>
    <table id="tbl_hcv"></table>
    <h3>Holdout 4B: TEV 10-Genotype Leave-One-Genotype-Out (3D Pocket vs Sequence-Only)</h3>
    <table id="tbl_tev"></table>
  </section>

  <section id="t4" class="panel">
    <div id="kpi_t4" class="grid"></div>
    <h3>Canonical Motif Off-Target Counts vs i.i.d. Composition-Matched Null</h3>
    <table id="tbl_prot"></table>
    <h3>16-Protease Steady-State Kinetics Atlas</h3>
    <table id="tbl_kin"></table>
  </section>

  <section id="t5" class="panel">
    <p><strong>[EXPLORATORY SIMULATION]</strong> Adjust per-site zero-shot design parameters to inspect the exact Theorem 6 binomial pass probability P(&ge;17/20 &gt;80%).</p>
    <div class="slider-row">
      <label>Basis coverage: <span id="lbl_cov">0.99</span><br><input id="sl_cov" type="range" min="0.50" max="1.00" step="0.01" value="0.99" oninput="updateSim()"></label>
      <label>Catalytic intact p_cat: <span id="lbl_cat">0.94</span><br><input id="sl_cat" type="range" min="0.30" max="0.99" step="0.01" value="0.94" oninput="updateSim()"></label>
      <label>Specificity p_spec: <span id="lbl_spec">0.92</span><br><input id="sl_spec" type="range" min="0.30" max="0.99" step="0.01" value="0.92" oninput="updateSim()"></label>
      <label>Fold-extension p_fold: <span id="lbl_fold">0.94</span><br><input id="sl_fold" type="range" min="0.30" max="0.99" step="0.01" value="0.94" oninput="updateSim()"></label>
    </div>
    <div id="kpi_sim" class="grid"></div>
    <h3>Simulated Strategies (1,000 Trials, &plusmn;35% Parameter Uncertainty)</h3>
    <table id="tbl_sim"></table>
    <h3>Recommended Pre-Indexed K=8 P1-Orthogonal Basis Library</h3>
    <table id="tbl_k8"></table>
  </section>

  <footer>
    Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Zero external network resources loaded.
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
function binomSF16(p) {{
  function comb(n, k) {{
    let r = 1;
    for (let i = 1; i <= k; i++) r = r * (n - i + 1) / i;
    return r;
  }}
  let s = 0;
  for (let k = 17; k <= 20; k++) s += comb(20, k) * Math.pow(p, k) * Math.pow(1 - p, 20 - k);
  return s;
}}
function updateSim() {{
  const cov = parseFloat(document.getElementById('sl_cov').value);
  const cat = parseFloat(document.getElementById('sl_cat').value);
  const spc = parseFloat(document.getElementById('sl_spec').value);
  const fld = parseFloat(document.getElementById('sl_fold').value);
  document.getElementById('lbl_cov').textContent = cov.toFixed(2);
  document.getElementById('lbl_cat').textContent = cat.toFixed(2);
  document.getElementById('lbl_spec').textContent = spc.toFixed(2);
  document.getElementById('lbl_fold').textContent = fld.toFixed(2);
  const p1 = cov * cat * spc * fld;
  const ppass = binomSF16(p1);
  document.getElementById('kpi_sim').innerHTML = `
    <div class="kpi"><div class="lbl">Effective Per-Site p1</div><div class="val">${{(p1*100).toFixed(1)}}%</div></div>
    <div class="kpi"><div class="lbl">Expected Hits (of 20)</div><div class="val">${{(20*p1).toFixed(1)}} / 20</div></div>
    <div class="kpi"><div class="lbl">Exact P(&ge;17/20 Pass)</div><div class="val">${{(100*ppass).toFixed(1)}}%</div></div>
    <div class="kpi"><div class="lbl">Thm. 6 Target p1 (50% / 90%)</div><div class="val">${{(100*D.t6.p1_50).toFixed(1)}}% / ${{(100*D.t6.p1_90).toFixed(1)}}%</div></div>
  `;
}}
function init() {{
  document.getElementById('kpi_t1').innerHTML = `
    <div class="kpi"><div class="lbl">Selected Target</div><div class="val">#08 Programmable proteases</div></div>
    <div class="kpi"><div class="lbl">Thm. 1 Min Barrier (37&deg;C)</div><div class="val">${{D.t1.ddG_min_kJ_mol_p50.toFixed(2)}} kJ/mol</div></div>
    <div class="kpi"><div class="lbl">Thm. 3 Sabatier Gain (&alpha;=0.5 vs 1)</div><div class="val">${{D.t3_gain.toFixed(1)}}&times;</div></div>
    <div class="kpi"><div class="lbl">Thm. 6 p1 for 50% / 90% Pass</div><div class="val">${{D.t6.p1_50.toFixed(3)}} / ${{D.t6.p1_90.toFixed(3)}}</div></div>
  `;
  let hs = '<tr><th>#</th><th>Problem</th><th>Math</th><th>3D PDB</th><th>&gt;10k DMS</th><th>Zero-Shot</th><th>Total</th><th>Status</th></tr>';
  D.scout.forEach(r => {{
    hs += `<tr><td>${{r.id}}</td><td>${{r.title}}</td><td>${{r.closed_form_math}}</td><td>${{r.atomic_3d_structures}}</td><td>${{r.high_throughput_sequence_function_gt_10k}}</td><td>${{r.zero_shot_engineered_benchmark}}</td><td><strong>${{r.total_score_out_of_12}}/12</strong></td><td>${{r.status_in_repo}}</td></tr>`;
  }});
  document.getElementById('tbl_scout').innerHTML = hs;

  document.getElementById('kpi_t2').innerHTML = `
    <div class="kpi"><div class="lbl">P4&ndash;P1 &beta;-Strand Basin (14 PDBs)</div><div class="val">${{D.rama_beta[0]}}/${{D.rama_beta[1]}} (${{(100*D.rama_beta[0]/D.rama_beta[1]).toFixed(1)}}%)</div></div>
    <div class="kpi"><div class="lbl">1LVB &alpha;_N Contact Fraction</div><div class="val">${{D.lvb_lvm.empirical_alpha_N_contact_fraction.toFixed(3)}}</div></div>
    <div class="kpi"><div class="lbl">Table-S8 PGCN AUC</div><div class="val">${{D.s8.roc_auc_pgcn_p_cleaved.auc.toFixed(3)}}</div></div>
    <div class="kpi"><div class="lbl">Table-S8 d_min_oxy Zero-Fit AUC</div><div class="val">${{D.s8.roc_auc_d_min_oxyanion_zero_fit.auc.toFixed(3)}}</div></div>
  `;
  let hp = '<tr><th>PDB</th><th>Family</th><th>Trap / State</th><th>Nuc&ndash;C(P1) &Aring;</th><th>&theta;_BD deg</th><th>Oxyanion &Aring;</th><th>&beta;-Frac</th></tr>';
  D.pdbs.forEach(r => {{
    hp += `<tr><td>${{r.pdb}}</td><td>${{r.family}}</td><td>${{r.trap_flag}}</td><td>${{r.d_nuc_C_P1_A.toFixed(2)}}</td><td>${{r.burgi_dunitz_deg.toFixed(1)}}</td><td>${{r.mean_oxyanion_O_A.toFixed(2)}}</td><td>${{(100*r.frac_beta_P4_P1).toFixed(0)}}%</td></tr>`;
  }});
  document.getElementById('tbl_pdb').innerHTML = hp;

  let h8 = '<tr><th>Mutation</th><th>Pos.</th><th>Yeast</th><th>PGCN</th><th>P(clv)</th><th>d_min_oxy (&Aring;)</th></tr>';
  D.s8.designs.forEach(r => {{
    h8 += `<tr><td>${{r.mutation}}</td><td>${{r.targeted_position}}</td><td>${{r.yeast_cleaved ? 'CLEAVED' : 'UNCLEAVED'}}</td><td>${{r.pgcn_pred_cleaved ? 'CLEAVED' : 'UNCLEAVED'}}</td><td>${{r.pgcn_p_cleaved.toFixed(3)}}</td><td>${{r.d_min_oxyanion_strand_A.toFixed(2)}}</td></tr>`;
  }});
  document.getElementById('tbl_s8').innerHTML = h8;

  const ms = D.h4a.models_on_unseen_triple_mutant;
  document.getElementById('kpi_t3').innerHTML = `
    <div class="kpi"><div class="lbl">HCV Triple Holdout M2 AUC</div><div class="val">${{ms.M2_SubPotts_3DContact.roc_auc.toFixed(3)}}</div></div>
    <div class="kpi"><div class="lbl">HCV Non-Add. Epistasis Var.</div><div class="val">${{(100*D.h4a.triple_mutant_shift_epistasis.non_additive_residual_variance_ratio).toFixed(1)}}%</div></div>
    <div class="kpi"><div class="lbl">TEV Core IC (WT &rarr; L2F)</div><div class="val">${{D.h4b_bc.WT_bits.toFixed(2)}} &rarr; ${{D.h4b_bc.L2F_bits.toFixed(2)}} bits</div></div>
    <div class="kpi"><div class="lbl">TEV L2F Seq. Vol. Expansion</div><div class="val">${{D.h4b_bc.volume_expansion_ratio.toFixed(2)}}&times;</div></div>
  `;
  let hh = '<tr><th>Model (Zero-Refit on Triple Mutant)</th><th>ROC-AUC</th><th>PR-AUC</th><th>Brier</th><th>Cal. Slope</th></tr>';
  [['M0_WT_PWM', ms.M0_WT_PWM], ['M1_Additive_MutPWM', ms.M1_Additive_MutPWM], ['M2_Linear_3DContact_ablation', ms.M2_Linear_3DContact_ablation], ['M2_SubPotts_3DContact', ms.M2_SubPotts_3DContact]].forEach(([nm, v]) => {{
    hh += `<tr><td>${{nm}}</td><td>${{v.roc_auc.toFixed(4)}}</td><td>${{v.pr_auc.toFixed(4)}}</td><td>${{v.brier.toFixed(4)}}</td><td>${{v.cal_slope.toFixed(3)}}</td></tr>`;
  }});
  hh += `<tr><td>Null_Permuted3D_200x (95th pct)</td><td>${{ms.Null_Permuted3D_200x.null_p95_auc.toFixed(4)}}</td><td>&mdash;</td><td>&mdash;</td><td>p=${{ms.Null_Permuted3D_200x.emp_p_m2np_vs_null.toFixed(3)}}</td></tr>`;
  document.getElementById('tbl_hcv').innerHTML = hh;

  let ht = '<tr><th>Held-Out TEV Genotype</th><th>n</th><th>3D Pocket AUC</th><th>Seq-Only AUC</th><th>&Delta;AUC</th></tr>';
  D.h4b_logo.forEach(r => {{
    ht += `<tr><td>${{r.held_out_genotype}}</td><td>${{r.n_test}}</td><td>${{r.pocket_3d_auc.toFixed(3)}}</td><td>${{r.seq_only_auc.toFixed(3)}}</td><td>${{r.delta_auc_3d_minus_seq >= 0 ? '+' : ''}}${{r.delta_auc_3d_minus_seq.toFixed(3)}}</td></tr>`;
  }});
  document.getElementById('tbl_tev').innerHTML = ht;

  document.getElementById('kpi_t4').innerHTML = `
    <div class="kpi"><div class="lbl">Human Proteins Scanned</div><div class="val">${{D.prot_n.toLocaleString()}}</div></div>
    <div class="kpi"><div class="lbl">TEV L2F / WT Hazard Ratio</div><div class="val">${{D.tev_haz.l2f_to_wt_hazard_ratio.toFixed(2)}}&times;</div></div>
    <div class="kpi"><div class="lbl">K=1 Q|[GSA] Coverage</div><div class="val">${{(100*D.cov.strategy_B_K1_Q_GSA_cov).toFixed(1)}}%</div></div>
    <div class="kpi"><div class="lbl">K=8 Basis Coverage</div><div class="val">${{(100*D.cov.strategy_C_K8_basis_cov).toFixed(1)}}%</div></div>
  `;
  let hpr = '<tr><th>Motif</th><th>Real Hits</th><th>i.i.d. Exp.</th><th>Inflation</th><th>Accessible</th><th>Ess. Acc.</th></tr>';
  D.prot.forEach(r => {{
    hpr += `<tr><td>${{r.motif}}</td><td>${{r.real_hits}}</td><td>${{r.iid_expected_hits.toFixed(1)}}</td><td>${{r.repeat_inflation_ratio.toFixed(2)}}&times;</td><td>${{r.accessible_loop_hits}}</td><td>${{r.essential_accessible_hits}}</td></tr>`;
  }});
  document.getElementById('tbl_prot').innerHTML = hpr;

  let hk = '<tr><th>Protease</th><th>Class</th><th>I_seq (bits)</th><th>k_cat (s&minus;1)</th><th>K_M (&mu;M)</th><th>k_cat/K_M (M&minus;1s&minus;1)</th></tr>';
  D.kin.forEach(r => {{
    hk += `<tr><td>${{r.protease}}</td><td>${{r.class}}</td><td>${{r.I_seq_bits.toFixed(1)}}</td><td>${{r.kcat_s_inv.toFixed(2)}}</td><td>${{r.Km_uM.toFixed(1)}}</td><td>${{r.kcat_Km_M_s.toLocaleString()}}</td></tr>`;
  }});
  document.getElementById('tbl_kin').innerHTML = hk;

  let hsm = '<tr><th>Strategy</th><th>p1 Med [5&ndash;95%]</th><th>Hits/20 Med [5&ndash;95%]</th><th>P(&ge;12/20)</th><th>P(&ge;17/20)</th></tr>';
  Object.entries(D.sim).forEach(([k, v]) => {{
    hsm += `<tr><td>${{k}}</td><td>${{v.p1_eff_p50.toFixed(3)}} [${{v.p1_eff_p05.toFixed(3)}}, ${{v.p1_eff_p95.toFixed(3)}}]</td><td>${{v.hits_of_20_p50.toFixed(0)}} [${{v.hits_of_20_p05.toFixed(0)}}, ${{v.hits_of_20_p95.toFixed(0)}}]</td><td>${{(100*v.prob_pass_ge_12_of_20).toFixed(1)}}%</td><td>${{(100*v.prob_pass_ge_17_of_20).toFixed(1)}}%</td></tr>`;
  }});
  document.getElementById('tbl_sim').innerHTML = hsm;

  let hk8 = '<tr><th>P1</th><th>P1&prime;</th><th>Catalytic Scaffold Basis</th></tr>';
  D.k8.forEach(r => {{ hk8 += `<tr><td>${{r.p1}}</td><td>${{r.p1_prime}}</td><td>${{r.family}}</td></tr>`; }});
  document.getElementById('tbl_k8').innerHTML = hk8;

  updateSim();
}}
init();
</script>
</body>
</html>
"""
    out = INTERACTIVE / "explorer.html"
    out.write_text(html, encoding="utf-8")
    print(f"Explorer written: {out} ({out.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
