"""Build single-file zero-CDN interactive HTML lab covering all 8 problems + Design Decisions."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"
OUT_HTML = ROOT / "interactive" / "nanoscale_biophysics_lab.html"


def main():
    data = {
        "p1": json.loads((RESULTS / "p1_tau_strain_selection.json").read_text()),
        "p2": json.loads((RESULTS / "p2_tau_llps_cliff.json").read_text()),
        "p3": json.loads((RESULTS / "p3_endosomal_apoe4_ph.json").read_text()),
        "p4": json.loads((RESULTS / "p4_microglial_chokepoint.json").read_text()),
        "p5": json.loads((RESULTS / "p5_mam_collision.json").read_text()),
        "p6": json.loads((RESULTS / "p6_gsecretase_markov.json").read_text()),
        "p7": json.loads((RESULTS / "p7_tripartite_astrocyte.json").read_text()),
        "p8": json.loads((RESULTS / "p8_tau_endosomal_escape.json").read_text()),
        "dec": json.loads((RESULTS / "design_decisions_log.json").read_text()),
    }
    payload = json.dumps(data)

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Alzheimer's Nanoscale Biophysics Lab (8 Open Problems)</title>
<style>
  :root {{ --bg:#f8fafc; --card:#fff; --ink:#0f172a; --muted:#475569; --line:#cbd5e1; --navy:#14213d; --teal:#0f766e; --crimson:#b91c1c; --amber:#d97706; --indigo:#4338ca; }}
  * {{ box-sizing:border-box; }}
  body {{ margin:0; font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif; background:var(--bg); color:var(--ink); line-height:1.45; }}
  header {{ background:var(--navy); color:#fff; padding:16px 24px; }}
  header h1 {{ margin:0; font-size:19px; }} header p {{ margin:4px 0 0; opacity:.85; font-size:12.5px; }}
  nav {{ display:flex; flex-wrap:wrap; gap:6px; padding:10px 20px; background:#e2e8f0; border-bottom:1px solid var(--line); }}
  nav button {{ border:1px solid #94a3b8; background:#fff; color:var(--ink); padding:6px 11px; border-radius:7px; cursor:pointer; font-weight:600; font-size:12px; }}
  nav button.active {{ background:var(--navy); color:#fff; border-color:var(--navy); }}
  main {{ max-width:1120px; margin:16px auto; padding:0 16px 36px; }}
  .panel {{ display:none; }} .panel.active {{ display:block; }}
  .card {{ background:var(--card); border:1px solid var(--line); border-radius:10px; padding:14px 16px; margin-bottom:12px; }}
  table {{ width:100%; border-collapse:collapse; font-size:12.5px; margin-top:8px; }}
  th,td {{ padding:6px 8px; border-bottom:1px solid #e2e8f0; text-align:left; vertical-align:top; }}
  th {{ background:#f1f5f9; }}
  .note {{ background:#fefce8; border-left:4px solid var(--amber); padding:9px 12px; border-radius:4px; font-size:12.3px; margin-top:10px; }}
</style>
</head>
<body>
<header>
  <h1>Alzheimer's Nanoscale Biophysics Lab — All 8 Open Problems</h1>
  <p>Zero external dependencies · Real cryo-EM tau PDBs (5O3L/6GX5/6NWP/6TJO) · 7 APOE PDBs · Edinburgh spines · 414 human brain samples</p>
</header>
<nav id="tabs"></nav>
<main id="content"></main>
<script>
const D = {payload};
const tabs = [["p1","1. Tau Strains"],["p2","2. LLPS Cliff"],["p3","3. APOE4 pH"],["p4","4. Microglia"],["p5","5. MAM 20nm"],["p6","6. γ-Secretase"],["p7","7. Astrocyte"],["p8","8. Tau Escape"],["dec","Design Decisions"]];
const nav = document.getElementById("tabs"), main = document.getElementById("content");
tabs.forEach(([id,lbl],i)=>{{
  const b=document.createElement("button"); b.textContent=lbl; b.className=i===0?"active":"";
  b.onclick=()=>{{ document.querySelectorAll("nav button").forEach(x=>x.classList.remove("active")); document.querySelectorAll(".panel").forEach(x=>x.classList.remove("active")); b.classList.add("active"); document.getElementById("p-"+id).classList.add("active"); }};
  nav.appendChild(b);
  const d=document.createElement("div"); d.id="p-"+id; d.className="panel"+(i===0?" active":""); main.appendChild(d);
}});
document.getElementById("p-p1").innerHTML = `<div class="card"><strong>${{D.p1.title}}</strong><table><tr><th>Fold</th><th>netQ</th><th>E_total (kBT)</th><th>Axial Stack (kBT)</th><th>K311/317/321 ΔΔG</th><th>Hydro/res</th></tr>${{Object.values(D.p1.strains).map(s=>`<tr><td><strong>${{s.label}}</strong></td><td>${{s.naked.net_charge_per_layer}}</td><td>${{s.naked.e_elec_total_kbt.toFixed(2)}}</td><td>${{s.naked.e_elec_axial_like_kbt.toFixed(2)}}</td><td>${{s.ddg_ptm_kbt.toFixed(2)}}</td><td>${{s.naked.hydro_contacts_per_res.toFixed(2)}}</td></tr>`).join("")}}</table><div class="note">${{D.p1.verdict.summary}}<br><em>Limit:</em> ${{D.p1.verdict.honest_limit}}</div></div>`;
document.getElementById("p-p2").innerHTML = `<div class="card"><strong>${{D.p2.title}}</strong><table><tr><th>Nucleation Order</th><th>Fold Jump (5 mM → 0.5 mM ATP)</th></tr>${{Object.entries(D.p2.atp_nucleation_cliff_by_nc).map(([k,v])=>`<tr><td><strong>${{k}}</strong></td><td>×${{v.fold_jump_5mM_to_0p5mM.toFixed(1)}}</td></tr>`).join("")}}</table><div class="note">${{D.p2.verdict.summary}}<br><em>Limit:</em> ${{D.p2.verdict.honest_limit}}</div></div>`;
document.getElementById("p-p3").innerHTML = `<div class="card"><strong>${{D.p3.title}}</strong><table><tr><th>Crystal</th><th>ψ pH 7.4</th><th>ψ pH 5.5</th><th>ΔE_internal (7.4→5.0)</th><th>Trap Score</th></tr>${{D.p3.structures.slice(0,7).map(s=>`<tr><td><strong>${{s.label}}</strong></td><td>${{s.psi_7p4.toFixed(2)}}</td><td>${{s.psi_5p5.toFixed(2)}}</td><td>+${{s.delta_e_int_7p4_to_5p0.toFixed(2)}}</td><td>${{s.trap_score_5p5.toFixed(2)}}</td></tr>`).join("")}}</table><div class="note">${{D.p3.verdict.summary}}<br><em>Limit:</em> ${{D.p3.verdict.honest_limit}}</div></div>`;
document.getElementById("p-p4").innerHTML = `<div class="card"><strong>${{D.p4.title}}</strong><table><tr><th>Strategy (J_in=0.60)</th><th>Lipid L*</th><th>LDAM I*</th><th>Net Benefit</th><th>State</th></tr>${{Object.entries(D.p4.high_load_J0p60).map(([k,v])=>`<tr><td><strong>${{k}}</strong></td><td>${{v.L.toFixed(2)}}</td><td>${{v.I.toFixed(2)}}</td><td>${{v.net_benefit.toFixed(2)}}</td><td>${{v.state}}</td></tr>`).join("")}}</table><div class="note">${{D.p4.verdict.summary}}<br><em>Limit:</em> ${{D.p4.verdict.honest_limit}}</div></div>`;
document.getElementById("p-p5").innerHTML = `<div class="card"><strong>${{D.p5.title}}</strong><table><tr><th>State</th><th>ATP</th><th>mPTP</th><th>PS+ out</th><th>Aβ42/40</th></tr>${{Object.entries(D.p5.states).map(([k,v])=>`<tr><td><strong>${{k}}</strong></td><td>${{v.atp.toFixed(2)}}</td><td>${{v.mptp_open.toFixed(2)}}</td><td>${{v.ps_outer.toFixed(2)}}</td><td>${{v.ab42_40.toFixed(3)}}</td></tr>`).join("")}}</table><div class="note">${{D.p5.verdict.summary}}<br><em>Limit:</em> ${{D.p5.verdict.honest_limit}}</div></div>`;
document.getElementById("p-p6").innerHTML = `<div class="card"><strong>${{D.p6.title}}</strong><table><tr><th>Hypothesis</th><th>k</th><th>RMSE (log)</th><th>AIC</th></tr>${{Object.values(D.p6.hypotheses).map(h=>`<tr><td><strong>${{h.mode}}</strong></td><td>${{h.k_params}}</td><td>${{h.rmse_log.toFixed(3)}}</td><td>${{h.aic.toFixed(2)}}</td></tr>`).join("")}}</table><div class="note">${{D.p6.verdict.summary}}<br><em>Limit:</em> ${{D.p6.verdict.honest_limit}}</div></div>`;
document.getElementById("p-p7").innerHTML = `<div class="card"><strong>${{D.p7.title}}</strong><table><tr><th>Condition</th><th>Glu_ext</th><th>Astro ATP</th><th>AQP4</th><th>C3+</th><th>PS+ flip</th><th>Role</th></tr><tr><td>Baseline s=0.3</td><td>${{D.p7.baseline_s0p3.glu_ext.toFixed(2)}}</td><td>${{D.p7.baseline_s0p3.astro_atp.toFixed(2)}}</td><td>${{D.p7.baseline_s0p3.aqp4_pol.toFixed(2)}}</td><td>${{D.p7.baseline_s0p3.c3_reactive.toFixed(2)}}</td><td>${{D.p7.baseline_s0p3.spine_ps_flip.toFixed(2)}}</td><td>${{D.p7.baseline_s0p3.role}}</td></tr><tr><td>TBOA EAAT1/2 block</td><td>${{D.p7.tboa_s0p3.glu_ext.toFixed(2)}}</td><td>${{D.p7.tboa_s0p3.astro_atp.toFixed(2)}}</td><td>${{D.p7.tboa_s0p3.aqp4_pol.toFixed(2)}}</td><td>${{D.p7.tboa_s0p3.c3_reactive.toFixed(2)}}</td><td>${{D.p7.tboa_s0p3.spine_ps_flip.toFixed(2)}}</td><td>${{D.p7.tboa_s0p3.role}}</td></tr><tr><td>High Stress s=1.0</td><td>${{D.p7.high_stress_s1p0.glu_ext.toFixed(2)}}</td><td>${{D.p7.high_stress_s1p0.astro_atp.toFixed(2)}}</td><td>${{D.p7.high_stress_s1p0.aqp4_pol.toFixed(2)}}</td><td>${{D.p7.high_stress_s1p0.c3_reactive.toFixed(2)}}</td><td>${{D.p7.high_stress_s1p0.spine_ps_flip.toFixed(2)}}</td><td>${{D.p7.high_stress_s1p0.role}}</td></tr></table><div class="note">${{D.p7.verdict.summary}}<br><em>Limit:</em> ${{D.p7.verdict.honest_limit}}</div></div>`;
document.getElementById("p-p8").innerHTML = `<div class="card"><strong>${{D.p8.title}}</strong><p>Peak escape length: Young <strong>${{D.p8.young_peak_L_nm.toFixed(0)}} nm</strong> · Aged <strong>${{D.p8.aged_peak_L_nm.toFixed(0)}} nm</strong> · Monomer escape <strong>${{D.p8.aged_monomer_escape_pct.toFixed(2)}}%</strong> vs peak <strong>${{D.p8.aged_peak_escape_pct.toFixed(1)}}%</strong> · Adversarial sweep: <strong>${{D.p8.n_pairs_in_40_to_260nm_window}}/25</strong> pairs in 40–260 nm.</p><div class="note">${{D.p8.verdict.summary}}<br><em>Limit:</em> ${{D.p8.verdict.honest_limit}}</div></div>`;
document.getElementById("p-dec").innerHTML = `<div class="card"><strong>Running List of Taste & Design Decisions (${{D.dec.length}} logged)</strong><table><tr><th>Problem</th><th>Topic</th><th>Choice Made</th><th>Alternatives Considered</th><th>Rationale</th></tr>${{D.dec.map(x=>`<tr><td><strong>${{x.problem}}</strong></td><td>${{x.topic}}</td><td>${{x.choice}}</td><td>${{x.alternatives_considered.join("; ")}}</td><td>${{x.rationale}}</td></tr>`).join("")}}</table></div>`;
</script>
</body>
</html>"""
    OUT_HTML.parent.mkdir(parents=True, exist_ok=True)
    OUT_HTML.write_text(html)
    print(f"Built {OUT_HTML} ({OUT_HTML.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
