"""Generate self-contained offline interactive HTML lab (zero CDNs, < 350 KB) for Problems 1-8."""

from __future__ import annotations

import json
from pathlib import Path

from src.common import INTERACTIVE, RESULTS


def build() -> Path:
    p1 = json.loads((RESULTS / "problem1_fl_apoe_domain.json").read_text())
    p2 = json.loads((RESULTS / "problem2_sex_biology.json").read_text())
    p3 = json.loads((RESULTS / "problem3_axon_transport_death.json").read_text())
    p4 = json.loads((RESULTS / "problem4_copathology_crossseeding.json").read_text())
    p5 = json.loads((RESULTS / "problem5_brain_body_axis.json").read_text())
    p6 = json.loads((RESULTS / "problem6_epigenetic_dna_clock.json").read_text())
    p7 = json.loads((RESULTS / "problem7_singlecell_validation.json").read_text())
    p8 = json.loads((RESULTS / "problem8_multitarget_pkpd.json").read_text())

    payload = {
        "p1": {
            "eps_sweep": p1["dielectric_sweep"],
            "contrasts": p1["key_contrasts_eps12"],
            "muts_2l7b": p1["nmr_2l7b_engineered_mutations"],
        },
        "p2": {
            "demo": {k: p2["demographic_longevity_H2A"][k] for k in ("h2a_expected_female_case_share_pct", "observed_us_female_case_share_pct", "pct_of_excess_above_50pct_explained_by_longevity", "residual_female_to_male_bio_RR_needed")},
            "dlbs_tau_w3": p2["dlbs_real_imaging"]["tau_ec_w3_ols"],
        },
        "p3": {
            "l_crits": p3["critical_lengths_mm"],
            "archetypes": [{"name": a["name"], "winner": a["winner"], "nmnat2": a["steady_state"]["nmnat2_distal_frac"]} for a in p3["archetype_neurons"]],
        },
        "p4": {
            "order": p4["epitaxy_matrix_order"],
            "matrix": p4["epitaxy_matrix"],
            "obs": p4["autopsy_observed_prevalences"],
            "fits": {k: {"rmse": v["rmse"], "aic": v["aic"], "pred": v["predictions"]} for k, v in p4["model_fits"].items()},
        },
        "p5": {
            "tcell_rescue": p5["sub5a_tcell_infiltration"]["atrophy_rescue_by_tcell_depletion_pct"],
            "gsk3b_fold": p5["sub5b_insulin_gsk3b"]["tau_phosphorylation_fold_jump_ir_02_vs_10"],
            "bbb_drop": p5["sub5c_vascular_pulsatility"]["bbb_leak_reduction_at_80_pct"],
            "dlbs": p5["dlbs_real_vascular_links"],
        },
        "p6": {
            "obs_c": p6["observed_gompertz_curvature"]["curvature_c"],
            "h6a_k": p6["H6A_armitage_doll"]["k_hits_fitted"],
            "h6a_c": p6["H6A_armitage_doll"]["predicted_curvature_c_at_84p5"],
            "h6a_aic": p6["H6A_armitage_doll"]["aic"],
            "h6b_aic": p6["H6B_and_H6C"]["H6B_epigenetic_line1"]["aic"],
            "h6c_aic": p6["H6B_and_H6C"]["H6C_coupled_prot_chromatin"]["aic"],
        },
        "p7": {
            "summary": p7["cohort_summary"],
            "audit": p7["pseudoreplication_audit"],
            "comp": p7["composition_shifts"],
            "mg_pb": p7["microglia_lipid_chokepoint"]["pool_pseudobulk_3v3"],
        },
        "p8": {
            "molecules": [{"name": m["name"], "id": m["chembl_id"], "role": m["role"], "mpo": round(m["cns_mpo_total"], 2), "mw": round(m["mw"], 1), "logp": round(m["alogp"], 2)} for m in p8["scored_molecules"]],
            "tfr_opt": p8["tfr_shuttle_model"]["optimal_kd_nM"],
            "tfr_peak": p8["tfr_shuttle_model"]["peak_brain_fold_vs_IgG"],
        },
    }

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Alzheimer's Systemic &amp; Cellular Biophysics Explorer</title>
<style>
  :root {{ --bg:#0b1120; --card:#111a2e; --border:#233252; --fg:#e5eefb; --muted:#93a4c3; --teal:#2dd4bf; --crimson:#f87171; --amber:#fbbf24; --indigo:#818cf8; }}
  * {{ box-sizing:border-box; }}
  body {{ margin:0; font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif; background:var(--bg); color:var(--fg); line-height:1.45; }}
  header {{ padding:20px 24px; border-bottom:1px solid var(--border); background:#0d1527; }}
  header h1 {{ margin:0 0 6px; font-size:20px; }}
  header p {{ margin:0; color:var(--muted); font-size:13px; }}
  .tabs {{ display:flex; flex-wrap:wrap; gap:6px; padding:12px 24px; border-bottom:1px solid var(--border); background:#0d1527; }}
  .tab {{ padding:7px 12px; border-radius:6px; border:1px solid var(--border); background:#16223b; color:var(--fg); cursor:pointer; font-size:12px; }}
  .tab.active {{ background:var(--teal); color:#052e2b; border-color:var(--teal); font-weight:700; }}
  main {{ max-width:1080px; margin:0 auto; padding:20px 24px 40px; }}
  .panel {{ display:none; background:var(--card); border:1px solid var(--border); border-radius:10px; padding:20px; }}
  .panel.active {{ display:block; }}
  h2 {{ margin:0 0 12px; font-size:17px; color:var(--teal); }}
  .grid {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(260px,1fr)); gap:16px; }}
  .box {{ background:#0d1527; border:1px solid var(--border); border-radius:8px; padding:14px; }}
  label {{ display:block; font-size:12px; color:var(--muted); margin-bottom:4px; }}
  input[type=range] {{ width:100%; accent-color:var(--teal); }}
  .val {{ font-weight:700; color:var(--amber); }}
  .kpi {{ font-size:22px; font-weight:700; color:var(--fg); margin:4px 0; }}
  .sub {{ font-size:12px; color:var(--muted); }}
  table {{ width:100%; border-collapse:collapse; font-size:12px; margin-top:8px; }}
  th, td {{ text-align:left; padding:6px 8px; border-bottom:1px solid var(--border); }}
  th {{ color:var(--muted); }}
  svg {{ width:100%; height:auto; background:#090f1d; border-radius:6px; border:1px solid var(--border); }}
  .note {{ margin-top:14px; padding:10px 12px; border-left:3px solid var(--amber); background:#172033; font-size:12px; color:var(--muted); }}
</style>
</head>
<body>
<header>
  <h1>Alzheimer's Systemic &amp; Cellular Biophysics Explorer</h1>
  <p>Theoretical work, machine-verified &mdash; offline interactive parameter lab covering Problems 1&ndash;8 (no external assets).</p>
</header>
<div class="tabs" id="tabs"></div>
<main id="main">
  <section class="panel active" id="p1">
    <h2>P1 &mdash; Full-Length APOE4 Domain Interaction (Arg61&ndash;Glu255)</h2>
    <div class="grid">
      <div class="box">
        <label>Internal dielectric &epsilon;: <span class="val" id="p1-eps-v">12</span></label>
        <input type="range" id="p1-eps" min="4" max="20" step="2" value="12">
        <div class="kpi" id="p1-kpi"></div>
        <div class="sub" id="p1-sub"></div>
      </div>
      <div class="box">
        <div class="sub">2L7B NMR engineered C-terminal mutations detected</div>
        <div id="p1-muts" style="font-size:13px;margin-top:6px;"></div>
      </div>
    </div>
    <svg id="p1-svg" viewBox="0 0 640 200" style="margin-top:14px;"></svg>
  </section>

  <section class="panel" id="p2">
    <h2>P2 &mdash; Female Alzheimer's Risk: Longevity vs. Biological Mechanisms</h2>
    <div class="grid">
      <div class="box">
        <label>Observed female share of AD cases (%): <span class="val" id="p2-obs-v">66.7</span>%</label>
        <input type="range" id="p2-obs" min="58" max="72" step="0.5" value="66.7">
        <div class="kpi" id="p2-rr"></div>
        <div class="sub" id="p2-sub"></div>
      </div>
      <div class="box">
        <div class="sub">Real DLBS Wave 3 Entorhinal Tau ~ Amyloid + Sex + Age</div>
        <div class="kpi" id="p2-dlbs"></div>
        <div class="sub" id="p2-dlbs-sub"></div>
      </div>
    </div>
  </section>

  <section class="panel" id="p3">
    <h2>P3 &mdash; Axonal Traffic Jams &amp; Cell-Death Switches</h2>
    <div class="grid">
      <div class="box">
        <label>Axon length L (mm): <span class="val" id="p3-L-v">25</span> mm</label>
        <input type="range" id="p3-L" min="1" max="80" step="1" value="25">
        <label style="margin-top:10px;">Tau roadblock density &tau;: <span class="val" id="p3-tau-v">1.0</span></label>
        <input type="range" id="p3-tau" min="0" max="1.8" step="0.1" value="1.0">
        <label style="margin-top:10px;">NMNAT2 half-life (h): <span class="val" id="p3-th-v">4.0</span> h</label>
        <input type="range" id="p3-th" min="1" max="12" step="0.5" value="4.0">
      </div>
      <div class="box">
        <div class="sub">Distal NMNAT2 survival fraction</div>
        <div class="kpi" id="p3-nmnat"></div>
        <div class="sub" id="p3-sarm"></div>
        <div class="sub" style="margin-top:8px;" id="p3-lcrit"></div>
      </div>
    </div>
  </section>

  <section class="panel" id="p4">
    <h2>P4 &mdash; Cryo-EM Cross-Seeding vs. Shared Proteostasis Collapse</h2>
    <div class="grid">
      <div class="box">
        <div class="sub">Model fit comparison vs. 7 human autopsy prevalence anchors</div>
        <table id="p4-tbl"></table>
      </div>
      <div class="box">
        <div class="sub">Epitaxial compatibility matrix (7Q4B, 5O3L, 7PY2, 8A9L, 6XYO)</div>
        <table id="p4-mat"></table>
      </div>
    </div>
  </section>

  <section class="panel" id="p5">
    <h2>P5 &mdash; Brain&ndash;Body &amp; Immune-Infiltration Axis</h2>
    <div class="grid">
      <div class="box"><div class="sub">CD8+ T-cell depletion @yr 3 atrophy reduction</div><div class="kpi" id="p5-tc"></div></div>
      <div class="box"><div class="sub">Insulin resistance GSK-3&beta; tau-phosphorylation fold jump</div><div class="kpi" id="p5-ir"></div></div>
      <div class="box"><div class="sub">&minus;14 mmHg SBP BBB leak reduction at age 80</div><div class="kpi" id="p5-bp"></div></div>
    </div>
    <div class="box" style="margin-top:14px;">
      <div class="sub">Real DLBS age-adjusted partial correlations with log10(WMH)</div>
      <table id="p5-dlbs"></table>
    </div>
  </section>

  <section class="panel" id="p6">
    <h2>P6 &mdash; Epigenetic Erosion &amp; Somatic DNA-Damage Aging Clocks</h2>
    <div class="grid">
      <div class="box">
        <div class="sub">Observed human late-life curvature c (ages 67&ndash;102)</div>
        <div class="kpi" id="p6-obs"></div>
      </div>
      <div class="box">
        <div class="sub">H6A Armitage&ndash;Doll multi-hit clock</div>
        <div class="kpi" id="p6-h6a"></div>
        <div class="sub" id="p6-aic"></div>
      </div>
    </div>
  </section>

  <section class="panel" id="p7">
    <h2>P7 &mdash; Real Human AD Single-Nucleus Validation (GSE138852)</h2>
    <div class="grid">
      <div class="box">
        <div class="sub">13,214 real entorhinal cortex nuclei &bull; 6 pooled libraries (3 AD vs 3 Ctrl)</div>
        <div class="kpi" id="p7-audit"></div>
        <table id="p7-mg"></table>
      </div>
      <div class="box">
        <div class="sub">Cell-type composition shifts (AD vs. Control)</div>
        <table id="p7-comp"></table>
      </div>
    </div>
  </section>

  <section class="panel" id="p8">
    <h2>P8 &mdash; Multi-Target PK/PD, ChEMBL CNS MPO &amp; TfR1 Brain Shuttle</h2>
    <div class="grid">
      <div class="box">
        <label>Monovalent TfR1 affinity K<sub>d</sub> (nM): <span class="val" id="p8-kd-v">120</span> nM</label>
        <input type="range" id="p8-kd" min="0" max="100" step="1" value="58">
        <div class="kpi" id="p8-boost"></div>
        <div class="sub" id="p8-risk"></div>
        <svg id="p8-svg" viewBox="0 0 420 150" style="margin-top:10px;"></svg>
      </div>
      <div class="box" style="max-height:360px;overflow:auto;">
        <div class="sub">Real ChEMBL Panel &mdash; Wager (2016) CNS MPO Score (0&ndash;6)</div>
        <table id="p8-tbl"></table>
      </div>
    </div>
    <div class="note">Scope note: Theoretical computational PK/PD modeling only; not medical advice or clinical dosing guidance.</div>
  </section>
</main>
<script>
const D = {json.dumps(payload, separators=(",", ":"))};
const tabSpecs = [
  ["p1","P1 APOE4"],["p2","P2 Sex Risk"],["p3","P3 Axon Death"],["p4","P4 Co-Path"],
  ["p5","P5 Brain-Body"],["p6","P6 Epi Clock"],["p7","P7 snRNA-seq"],["p8","P8 PK/PD + TfR"]
];
const tabsEl = document.getElementById("tabs");
tabSpecs.forEach(([id, lbl], i) => {{
  const b = document.createElement("button");
  b.className = "tab" + (i===0?" active":"");
  b.textContent = lbl;
  b.onclick = () => {{
    document.querySelectorAll(".tab").forEach(x=>x.classList.remove("active"));
    document.querySelectorAll(".panel").forEach(x=>x.classList.remove("active"));
    b.classList.add("active");
    document.getElementById(id).classList.add("active");
  }};
  tabsEl.appendChild(b);
}});

// P1
function renderP1() {{
  const eps = Number(document.getElementById("p1-eps").value);
  document.getElementById("p1-eps-v").textContent = eps;
  const rows = D.p1.eps_sweep;
  const nearest = rows.reduce((a,b)=>Math.abs(b.eps-eps)<Math.abs(a.eps-eps)?b:a);
  document.getElementById("p1-kpi").textContent = (nearest.full_E4_minus_E3>=0?"+":"") + nearest.full_E4_minus_E3.toFixed(2) + " kBT";
  document.getElementById("p1-sub").textContent = `Full-length E4−E3 vs. R61T−E3 (${{nearest.full_R61T_minus_E3.toFixed(2)}} kBT) · N-term only (${{nearest.nterm_E4_minus_E3.toFixed(2)}} kBT)`;
  document.getElementById("p1-muts").textContent = D.p1.muts_2l7b.map(m=>`${{m.wt_P02649}}${{m.pos}}${{m.nmr_2L7B}}`).join(", ");
  const svg = document.getElementById("p1-svg");
  const maxY = Math.max(...rows.map(r=>Math.max(Math.abs(r.full_E4_minus_E3), 1)));
  const px = e => 50 + (e-4)/16 * 560;
  const py = v => 105 - (v/maxY)*75;
  const pathOf = key => rows.map((r,i)=>(i?"L":"M")+px(r.eps).toFixed(1)+","+py(r[key]).toFixed(1)).join(" ");
  svg.innerHTML = `<line x1="50" y1="105" x2="610" y2="105" stroke="#475569" stroke-dasharray="4"/>`+
    `<path d="${{pathOf("full_E4_minus_E3")}}" fill="none" stroke="#f87171" stroke-width="2.5"/>`+
    `<path d="${{pathOf("full_R61T_minus_E3")}}" fill="none" stroke="#fbbf24" stroke-width="2" stroke-dasharray="5,3"/>`+
    `<path d="${{pathOf("nterm_E4_minus_E3")}}" fill="none" stroke="#94a3b8" stroke-width="1.8" stroke-dasharray="2,3"/>`+
    `<circle cx="${{px(nearest.eps)}}" cy="${{py(nearest.full_E4_minus_E3)}}" r="5" fill="#2dd4bf"/>`+
    `<text x="58" y="20" fill="#e5eefb" font-size="11">Red: Full-length E4−E3 · Amber: R61T rescue · Gray: N-term only</text>`+
    `<text x="300" y="190" fill="#93a4c3" font-size="11" text-anchor="middle">Effective dielectric ε (4 → 20)</text>`;
}}
document.getElementById("p1-eps").oninput = renderP1; renderP1();

// P2
function renderP2() {{
  const obs = Number(document.getElementById("p2-obs").value)/100.0;
  document.getElementById("p2-obs-v").textContent = (obs*100).toFixed(1);
  const h2a = D.p2.demo.h2a_expected_female_case_share_pct/100.0;
  const rr = (obs/(1-obs))/(h2a/(1-h2a));
  const expl = Math.min(100, Math.max(0, 100*(h2a-0.5)/(obs-0.5)));
  document.getElementById("p2-rr").textContent = "Residual bio RR = " + rr.toFixed(2) + "×";
  document.getElementById("p2-sub").textContent = `Longevity alone (H2A) yields ${{(h2a*100).toFixed(1)}}% female share (${{expl.toFixed(0)}}% of excess above 50%).`;
  const w3 = D.p2.dlbs_tau_w3;
  document.getElementById("p2-dlbs").textContent = `n=${{w3.n}} · p(sex)=${{w3.p_female.toFixed(3)}}`;
  document.getElementById("p2-dlbs-sub").textContent = `Amyloid×Sex interaction b=${{w3.b_amyloid_x_female.toFixed(3)}}, p=${{w3.p_inter.toFixed(3)}}`;
}}
document.getElementById("p2-obs").oninput = renderP2; renderP2();

// P3
function renderP3() {{
  const L = Number(document.getElementById("p3-L").value);
  const tau = Number(document.getElementById("p3-tau").value);
  const th = Number(document.getElementById("p3-th").value);
  document.getElementById("p3-L-v").textContent = L;
  document.getElementById("p3-tau-v").textContent = tau.toFixed(1);
  document.getElementById("p3-th-v").textContent = th.toFixed(1);
  const vEff = 0.8 / (1 + 3.2*tau*tau);
  const kd = Math.log(2) / (th*3600);
  const nm = Math.exp(-kd * (L*1000) / vEff);
  const ratio = 0.08 / Math.max(nm, 0.05);
  const sarm = Math.pow(ratio,4)/(Math.pow(0.35,4)+Math.pow(ratio,4));
  const lcrit = (-Math.log(0.23)*vEff/kd)/1000.0;
  document.getElementById("p3-nmnat").textContent = (nm*100).toFixed(1) + "%";
  document.getElementById("p3-sarm").textContent = `NMN/NAD+ = ${{ratio.toFixed(2)}} · SARM1 activation = ${{(sarm*100).toFixed(1)}}%`;
  document.getElementById("p3-lcrit").textContent = `Critical axon length L_crit = ${{lcrit.toFixed(1)}} mm (v_eff = ${{vEff.toFixed(2)}} μm/s)`;
}}
["p3-L","p3-tau","p3-th"].forEach(id=>document.getElementById(id).oninput=renderP3); renderP3();

// P4
document.getElementById("p4-tbl").innerHTML = "<tr><th>Model</th><th>RMSE</th><th>AIC</th></tr>" +
  Object.entries(D.p4.fits).map(([k,v])=>`<tr><td>${{k}}</td><td>${{(v.rmse*100).toFixed(2)}}%</td><td>${{v.aic.toFixed(1)}}</td></tr>`).join("");
const hdr4 = ["", "Aβ42", "Tau", "TDP43", "Lewy", "MSA"];
document.getElementById("p4-mat").innerHTML = "<tr>"+hdr4.map(h=>`<th>${{h}}</th>`).join("")+"</tr>" +
  D.p4.matrix.map((r,i)=>`<tr><th>${{hdr4[i+1]}}</th>`+r.map(v=>`<td>${{v.toFixed(2)}}</td>`).join("")+"</tr>").join("");

// P5
document.getElementById("p5-tc").textContent = "−" + D.p5.tcell_rescue.toFixed(1) + "%";
document.getElementById("p5-ir").textContent = D.p5.gsk3b_fold.toFixed(2) + "×";
document.getElementById("p5-bp").textContent = "−" + D.p5.bbb_drop.toFixed(1) + "%";
document.getElementById("p5-dlbs").innerHTML = "<tr><th>Metric vs log10(WMH)</th><th>n</th><th>Partial r</th><th>p</th></tr>" +
  Object.entries(D.p5.dlbs).map(([k,v])=>`<tr><td>${{k}}</td><td>${{v.n}}</td><td>${{v.r_partial.toFixed(3)}}</td><td>${{v.p.toExponential(2)}}</td></tr>`).join("");

// P6
document.getElementById("p6-obs").textContent = (D.p6.obs_c*1e4).toFixed(2) + " ×10⁻⁴ yr⁻²";
document.getElementById("p6-h6a").textContent = `k ≈ ${{D.p6.h6a_k.toFixed(1)}} hits (c=${{(D.p6.h6a_c*1e4).toFixed(2)}})`;
document.getElementById("p6-aic").textContent = `AIC — H6A: ${{D.p6.h6a_aic.toFixed(1)}} · H6B: ${{D.p6.h6b_aic.toFixed(1)}} · H6C: ${{D.p6.h6c_aic.toFixed(1)}}`;

// P7
document.getElementById("p7-audit").textContent = `${{D.p7.audit.n_surviving_pool_pseudobulk_p05}}/${{D.p7.audit.n_singlecell_hits_p01_d015}} survive 3v3 PB`;
document.getElementById("p7-mg").innerHTML = "<tr><th>Microglia score</th><th>AD mean</th><th>Ctrl mean</th><th>3v3 d</th><th>p</th></tr>" +
  Object.entries(D.p7.mg_pb).map(([k,v])=>`<tr><td>${{k}}</td><td>${{v.mean_ad.toFixed(2)}}</td><td>${{v.mean_ctrl.toFixed(2)}}</td><td>${{v.pb_d.toFixed(2)}}</td><td>${{v.pb_p.toFixed(3)}}</td></tr>`).join("");
document.getElementById("p7-comp").innerHTML = "<tr><th>Cell type</th><th>AD %</th><th>Ctrl %</th><th>Fisher p</th></tr>" +
  D.p7.comp.map(r=>`<tr><td>${{r.celltype}}</td><td>${{r.pct_ad.toFixed(1)}}%</td><td>${{r.pct_ctrl.toFixed(1)}}%</td><td>${{r.fisher_p.toExponential(1)}}</td></tr>`).join("");

// P8
function renderP8() {{
  const s = Number(document.getElementById("p8-kd").value);
  const kd = 0.5 * Math.pow(10000, s/100);
  document.getElementById("p8-kd-v").textContent = kd<10?kd.toFixed(1):Math.round(kd);
  const fCap = 150/(kd+150);
  const kdEnd = kd*4.0;
  const fRel = kdEnd/(kdEnd+45);
  const boost = 1 + 24*fCap*fRel;
  const risk = 100*(80/(kd+80))*(0.4+0.6*(1-fRel));
  document.getElementById("p8-boost").textContent = boost.toFixed(2) + "× passive IgG";
  document.getElementById("p8-risk").textContent = `Reticulocyte sink risk: ${{risk.toFixed(1)}}% · Opt K_d ≈ ${{Math.round(D.p8.tfr_opt)}} nM (${{D.p8.tfr_peak.toFixed(1)}}×)`;
  const pts = [];
  for(let i=0;i<=50;i++){{
    const k = 0.5*Math.pow(10000, i/50);
    const b = 1 + 24*(150/(k+150))*((k*4)/(k*4+45));
    pts.push((i?"L":"M")+(30+i/50*365).toFixed(1)+","+(125 - (b/16)*105).toFixed(1));
  }}
  const cx = 30 + s/100*365;
  const cy = 125 - (boost/16)*105;
  document.getElementById("p8-svg").innerHTML =
    `<path d="${{pts.join(" ")}}" fill="none" stroke="#818cf8" stroke-width="2.3"/>`+
    `<circle cx="${{cx}}" cy="${{cy}}" r="5" fill="#2dd4bf"/>`+
    `<text x="210" y="143" fill="#93a4c3" font-size="10" text-anchor="middle">log10(TfR1 K_d): 0.5 nM → 5000 nM</text>`;
}}
document.getElementById("p8-kd").oninput = renderP8; renderP8();
document.getElementById("p8-tbl").innerHTML = "<tr><th>Compound</th><th>ChEMBL</th><th>Role</th><th>MPO</th></tr>" +
  D.p8.molecules.map(m=>`<tr><td>${{m.name}}</td><td>${{m.id}}</td><td>${{m.role.replaceAll("_"," ")}}</td><td><b>${{m.mpo.toFixed(2)}}</b></td></tr>`).join("");
</script>
</body>
</html>
"""
    INTERACTIVE.mkdir(parents=True, exist_ok=True)
    out = INTERACTIVE / "systemic_biophysics_lab.html"
    out.write_text(html)
    return out


if __name__ == "__main__":
    p = build()
    print(f"Wrote {p} ({p.stat().st_size:,} bytes)")
