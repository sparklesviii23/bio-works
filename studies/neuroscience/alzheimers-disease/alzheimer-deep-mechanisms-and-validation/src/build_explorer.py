"""Build single-file zero-CDN interactive HTML lab for Modules 1-4."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"
OUT_HTML = ROOT / "interactive" / "deep_mechanisms_lab.html"


def main():
    m1 = json.loads((RESULTS / "module1_apoe2_dynamics.json").read_text())
    m2 = json.loads((RESULTS / "module2_sleep_glymphatic.json").read_text())
    m3 = json.loads((RESULTS / "module3_antimicrobial_trap.json").read_text())
    m4 = json.loads((RESULTS / "module4_human_multiomics.json").read_text())
    payload = json.dumps({"m1": m1, "m2": m2, "m3": m3, "m4": m4})

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Alzheimer's Deep Mechanisms & Real Human Multi-Omics — Offline Lab</title>
<style>
  :root {{ --bg:#f8fafc; --card:#fff; --ink:#0f172a; --muted:#475569; --line:#cbd5e1; --navy:#14213d; --teal:#0f766e; --crimson:#b91c1c; --amber:#d97706; --indigo:#4338ca; }}
  * {{ box-sizing:border-box; }}
  body {{ margin:0; font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif; background:var(--bg); color:var(--ink); line-height:1.45; }}
  header {{ background:var(--navy); color:#fff; padding:18px 24px; }}
  header h1 {{ margin:0; font-size:20px; }}
  header p {{ margin:4px 0 0; opacity:.85; font-size:13px; }}
  nav {{ display:flex; flex-wrap:wrap; gap:8px; padding:12px 24px; background:#e2e8f0; border-bottom:1px solid var(--line); }}
  nav button {{ border:1px solid #94a3b8; background:#fff; color:var(--ink); padding:8px 14px; border-radius:8px; cursor:pointer; font-weight:600; font-size:13px; }}
  nav button.active {{ background:var(--navy); color:#fff; border-color:var(--navy); }}
  main {{ max-width:1100px; margin:18px auto; padding:0 18px 40px; }}
  .panel {{ display:none; }} .panel.active {{ display:block; }}
  .grid {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(230px,1fr)); gap:12px; margin-bottom:14px; }}
  .card {{ background:var(--card); border:1px solid var(--line); border-radius:10px; padding:14px 16px; margin-bottom:14px; }}
  .kpi {{ font-size:23px; font-weight:800; color:var(--navy); margin:4px 0; }}
  .kpi.teal {{ color:var(--teal); }} .kpi.crimson {{ color:var(--crimson); }} .kpi.indigo {{ color:var(--indigo); }}
  .lbl {{ font-size:11.5px; color:var(--muted); text-transform:uppercase; letter-spacing:.04em; }}
  table {{ width:100%; border-collapse:collapse; font-size:13px; margin-top:8px; }}
  th,td {{ padding:7px 9px; border-bottom:1px solid #e2e8f0; text-align:left; }}
  th {{ background:#f1f5f9; }}
  .note {{ background:#fefce8; border-left:4px solid var(--amber); padding:10px 12px; border-radius:4px; font-size:12.5px; margin-top:10px; }}
</style>
</head>
<body>
<header>
  <h1>Alzheimer's Deep Mechanisms & Real Human Multi-Omics — Offline Lab</h1>
  <p>Zero external dependencies · Lipidated APOE2 310 K dynamics · Sleep/Glymphatics · Viral Trap · 414 Real Human Brain Samples</p>
</header>
<nav id="tabs"></nav>
<main id="content"></main>
<script>
const D = {payload};
const tabs = [["m1","1. APOE2 3D Dynamics"],["m2","2. Sleep & Glymphatics"],["m3","3. Antimicrobial Trap"],["m4","4. 414 Human Brain Samples"]];
const nav = document.getElementById("tabs"), main = document.getElementById("content");
tabs.forEach(([id,lbl],i)=>{{
  const b=document.createElement("button"); b.textContent=lbl; b.className=i===0?"active":"";
  b.onclick=()=>{{ document.querySelectorAll("nav button").forEach(x=>x.classList.remove("active")); document.querySelectorAll(".panel").forEach(x=>x.classList.remove("active")); b.classList.add("active"); document.getElementById("p-"+id).classList.add("active"); }};
  nav.appendChild(b);
  const d=document.createElement("div"); d.id="p-"+id; d.className="panel"+(i===0?" active":""); main.appendChild(d);
}});

// M1
(function(){{
  const m=D.m1, kd=m.boltzmann_kd_fold_weaker_vs_apoe3_q05["z=4"];
  const rows=m.ensembles.map(e=>`<tr><td><strong>${{e.label}}</strong></td><td>${{e.d150_154_mean_A?e.d150_154_mean_A.toFixed(2)+" Å":"No D154"}}</td><td>${{(e.sb150_154_occupancy_5p5A*100).toFixed(1)}}%</td><td>${{e.psi_lipid_mean_kbt_e.toFixed(3)}} ± ${{e.psi_lipid_sd_kbt_e.toFixed(3)}}</td><td><strong>${{kd[e.label].toFixed(2)}}×</strong></td></tr>`).join("");
  document.getElementById("p-m1").innerHTML=`<div class="card"><strong>310 K Boltzmann Side-Chain Ensemble (z_lipid=3.5 Å):</strong><table><tr><th>Variant</th><th>⟨Arg150–Asp154⟩</th><th>Occupancy ≤5.5 Å</th><th>⟨ψ_lipid⟩ ± SD</th><th>Boltzmann Kd/Kd(E3) @ z=4</th></tr>${{rows}}</table><div class="note">${{m.verdict.summary}}<br><em>Limit:</em> ${{m.verdict.honest_limit}}</div></div>`;
}})();

// M2
(function(){{
  const m=D.m2, sc=m.sleep_clock_sde.scenarios;
  const rows=Object.entries(sc).map(([k,v])=>`<tr><td><strong>${{k}}</strong></td><td>${{v.median_onset_age_yr.toFixed(2)}} yr</td><td><strong>${{v.shift_vs_natural_yr>=0?"+":""}}${{v.shift_vs_natural_yr.toFixed(2)}} yr</strong></td><td>${{(v.frac_crossed_by_90*100).toFixed(1)}}%</td></tr>`).join("");
  document.getElementById("p-m2").innerHTML=`<div class="grid"><div class="card"><div class="lbl">Kozeny–Carman Jump</div><div class="kpi teal">${{m.glymphatic_physics.kozeny_carman_perm_ratio_sws_over_wake.toFixed(2)}}×</div><div>φ: 0.14 → 0.23 (Xie 2013)</div></div><div class="card"><div class="lbl">Optimal 2 h SWS</div><div class="kpi teal">+${{sc.Optimal_SWS_2h.shift_vs_natural_yr.toFixed(1)}} yr</div><div>vs natural aging SWS</div></div><div class="card"><div class="lbl">Severe Apnea + AQP4</div><div class="kpi crimson">${{sc.Severe_Apnea_Fragmented.shift_vs_natural_yr.toFixed(1)}} yr</div><div>vs APOE ε3/ε4 (−9.0 yr)</div></div></div><div class="card"><table><tr><th>Sleep Phenotype</th><th>Median Onset</th><th>Shift vs Natural</th><th>Crossed by 90</th></tr>${{rows}}</table><div class="note">${{m.verdict.summary}}<br><em>Limit:</em> ${{m.verdict.honest_limit}}</div></div>`;
}})();

// M3
(function(){{
  const m=D.m3, dt=m.phase_diagram.demo_traces, af=m.wales_2025_calibration.implied_viral_attributable_fraction_pct;
  document.getElementById("p-m3").innerHTML=`<div class="grid"><div class="card"><div class="lbl">Youth Viral Peak (No Aβ)</div><div class="kpi crimson">${{dt.youth_peak_V_no_AMP.toFixed(2)}}</div><div>Lethal (>4.5)</div></div><div class="card"><div class="lbl">Youth Viral Peak (Aβ Trap)</div><div class="kpi teal">${{dt.youth_peak_V_with_AMP.toFixed(2)}}</div><div>Protected!</div></div><div class="card"><div class="lbl">Wales 2025 Implied Viral Share</div><div class="kpi indigo">${{af.at_VE_65pct.toFixed(1)}}–${{af.at_VE_51pct.toFixed(1)}}%</div><div>Midpoint ${{af.at_VE_58pct_mid.toFixed(1)}}% (VE 58%)</div></div></div><div class="card"><strong>Verdict:</strong> ${{m.verdict.summary}}<div class="note"><em>Caveat:</em> ${{m.verdict.honest_limit}}</div></div>`;
}})();

// M4
(function(){{
  const m=D.m4, c52=m.cohorts.GSE5281, c48=m.cohorts.GSE48350;
  const rows=Object.keys(c52.module_effects).map(k=>{{
    const a=c52.module_effects[k], b=c48.module_effects[k];
    const ok=(a.d_ad_minus_ctrl*b.d_ad_minus_ctrl>0 && a.p<0.05 && b.p<0.05)?"✓ YES":"—";
    return `<tr><td><strong>${{k}}</strong></td><td>${{a.d_ad_minus_ctrl.toFixed(2)}} (p=${{a.p.toExponential(1)}})</td><td>${{b.d_ad_minus_ctrl.toFixed(2)}} (p=${{b.p.toExponential(1)}})</td><td>${{ok}}</td></tr>`;
  }}).join("");
  document.getElementById("p-m4").innerHTML=`<div class="grid"><div class="card"><div class="lbl">GSE5281 Samples</div><div class="kpi">${{c52.n_total}}</div><div>S1–S5 PR = ${{c52.s1_s5_pca_participation_ratio.toFixed(2)}}/5.0</div></div><div class="card"><div class="lbl">GSE48350 Samples</div><div class="kpi teal">${{c48.n_total}}</div><div>S1–S5 PR = ${{c48.s1_s5_pca_participation_ratio.toFixed(2)}}/5.0</div></div><div class="card"><div class="lbl">Replicated Modules</div><div class="kpi indigo">${{m.replicated_modules_both_cohorts_p05.length}}/9</div><div>Same direction, p&lt;0.05 in BOTH</div></div></div><div class="card"><table><tr><th>Module</th><th>GSE5281 (d, p)</th><th>GSE48350 (d, p)</th><th>Replicated?</th></tr>${{rows}}</table><div class="note"><em>Limit:</em> ${{m.verdict.honest_limit}}</div></div>`;
}})();
</script>
</body>
</html>"""
    OUT_HTML.parent.mkdir(parents=True, exist_ok=True)
    OUT_HTML.write_text(html)
    print(f"Built {OUT_HTML} ({OUT_HTML.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
