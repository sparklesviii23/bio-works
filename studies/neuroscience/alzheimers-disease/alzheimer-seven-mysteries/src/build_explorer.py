"""Build a single-file, zero-CDN, offline interactive HTML5 Explorer for all 7 Mysteries.

Embeds compact real-data summaries directly from `results/*.json` and runs live
SVG/Canvas physics simulations right in the browser matching the Python solvers.
"""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"
OUT = ROOT / "interactive" / "seven_mysteries_lab.html"


def _load(name: str):
    return json.loads((RESULTS / name).read_text())


def run() -> Path:
    m1 = _load("mystery1_trigger.json")
    m2 = _load("mystery2_apoe4.json")
    m3 = _load("mystery3_vulnerability.json")
    m4 = _load("mystery4_tau_spread.json")
    m5 = _load("mystery5_resilience.json")
    m6 = _load("mystery6_copathology.json")
    m7 = _load("mystery7_wildcards.json")
    syn = _load("unified_synthesis.json")

    payload = {
        "m1": {
            "vc": round(m1["saddle_node_theorem"]["V_c"], 4),
            "ac": round(m1["saddle_node_theorem"]["A_c"], 4),
            "km": m1["parameters"]["K_m"],
            "ki": m1["parameters"]["K_i"],
            "kenz": m1["parameters"]["k_enz"],
            "p": m1["parameters"]["P_base"],
            "ghostSlope": round(m1["ghost_scaling_and_arena"]["loglog_slope_small_eps"], 4),
            "low": [[round(a, 3), round(b, 3)] for a, b in m1["bifurcation_diagram"]["low_branch"][::2]],
            "sep": [[round(a, 3), round(b, 3)] for a, b in m1["bifurcation_diagram"]["separatrix_branch"][::2]],
            "high": [[round(a, 3), round(b, 3)] for a, b in m1["bifurcation_diagram"]["high_branch"][::2]],
            "dlbsDec": m1["real_dlbs_test"]["by_decade"],
            "varRatio": round(m1["real_dlbs_test"]["bifurcation_variance_surge"]["var_ratio_65plus_vs_under55"], 2),
        },
        "m2": {
            "genos": ["e2/e2", "e2/e3", "e3/e3", "e3/e4", "e4/e4"],
            "realOr": [m2["anchors"][g]["reiman_2020_or"] for g in ("e2/e2", "e2/e3", "e3/e3", "e3/e4", "e4/e4")],
            "symOr": [round(m2["full_4arm_synergy"]["pred_or"][g], 3) for g in ("e2/e2", "e2/e3", "e3/e3", "e3/e4", "e4/e4")],
            "asymOr": [round(m2["full_4arm_asymmetric_e2"]["pred_or"][g], 3) for g in ("e2/e2", "e2/e3", "e3/e3", "e3/e4", "e4/e4")],
            "shapley": m2["stage_shapley_attribution"],
            "aria": m2["real_human_aria_e4_gradient"]["pooled_rates"],
        },
        "m3": {
            "regions": [
                {
                    "r": r["region"],
                    "u": round(r["unified_tau_score"], 3),
                    "t": round(r["tau_w3"], 3) if r["tau_w3"] is not None else None,
                    "ax": round(r["amy_excess"], 3) if r["amy_excess"] is not None else None,
                    "tx": round(r["tau_excess"], 3) if r["tau_excess"] is not None else None,
                    "fh": round(r["func_hub"], 3),
                    "im": round(r["inv_myelin"], 3),
                }
                for r in m3["bilateral_34_regions"]
            ],
            "rhoTau": round(m3["law_evaluation_real_dlbs"]["V5_unified_tau_law"]["DLBS_tau_W3_raw_suvr"]["rho"], 3),
            "rhoOrtho": round(m3["spatial_orthogonality"]["real_dlbs_amy_excess_vs_tau_excess"]["rho"], 3),
        },
        "m4": {
            "ag": m4["amyloid_grid"],
            "rho": {k: [round(x, 3) for x in v] for k, v in m4["spectral_radius_curves"].items()},
            "aStar": round(m4["critical_amyloid_A_star"]["T2_synaptic"], 3),
            "mayo": m4["real_mayo_part_vs_ad"]["by_thal"],
            "partSim": m4["part_vs_ad_simulation"],
        },
        "m5": {
            "dlbsMasked": m5["real_dlbs_resilience"],
            "ext": m5["mortality_and_reserve_theory"]["extreme_genetic_resilience_proof"],
        },
        "m6": {
            "wAt": round(m6["normalized_measured_pathology_shares"]["amyloid_plus_tau"], 4),
            "wOth": round(m6["normalized_measured_pathology_shares"]["total_non_ad_copathology"], 4),
            "combos": m6["intervention_combinations"],
        },
        "m7": {
            "trap": {
                "ages": m7["temporal_lead_inversion_trap"]["no_clearance"]["C3_pure_bystander_fast_sensor"]["ages"],
                "A": [round(x, 4) for x in m7["temporal_lead_inversion_trap"]["no_clearance"]["C3_pure_bystander_fast_sensor"]["A_traj"]],
                "W": [round(x, 4) for x in m7["temporal_lead_inversion_trap"]["no_clearance"]["C3_pure_bystander_fast_sensor"]["W_traj"]],
                "leadYr": round(m7["temporal_lead_inversion_trap"]["no_clearance"]["C3_pure_bystander_fast_sensor"]["W_leads_A_by_yr"], 1),
            },
            "rec": m7["temporal_lead_inversion_trap"]["post_clearance_W_reduction_frac_10yr"],
            "dlbs": m7["real_dlbs_abeta_negative"],
        },
        "syn": {
            "gt": {k: {"ages": v["ages"], "D": [round(x, 3) for x in v["D_cog"]], "onset": v["age_dementia_15SD"]} for k, v in syn["genotype_trajectories"].items()},
            "mat": syn["intervention_matrix_e3e4"],
        },
    }

    data_js = json.dumps(payload, separators=(",", ":"))
    html = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>The 7 Grand Mysteries of Alzheimer's — Interactive Lab</title>
<style>
  :root{{--bg:#f8fafc;--card:#fff;--ink:#0f172a;--muted:#475569;--line:#cbd5e1;--teal:#0f766e;--navy:#14213d;--amber:#d97706;--red:#b91c1c;--indigo:#4338ca}}
  *{{box-sizing:border-box}}
  body{{margin:0;font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif;background:var(--bg);color:var(--ink);line-height:1.45}}
  header{{background:var(--navy);color:#fff;padding:16px 22px;display:flex;flex-wrap:wrap;justify-content:space-between;align-items:center;gap:8px}}
  header h1{{margin:0;font-size:1.18rem;font-weight:700}}
  header span{{font-size:.82rem;opacity:.85}}
  nav{{display:flex;flex-wrap:wrap;gap:6px;padding:10px 18px;background:#fff;border-bottom:1px solid var(--line);position:sticky;top:0;z-index:10}}
  nav button{{border:1px solid var(--line);background:#fff;color:var(--ink);padding:6px 12px;border-radius:8px;cursor:pointer;font-size:.84rem;font-weight:600}}
  nav button.active{{background:var(--navy);color:#fff;border-color:var(--navy)}}
  main{{max-width:1160px;margin:18px auto;padding:0 16px 40px}}
  .panel{{display:none}} .panel.active{{display:block}}
  .grid{{display:grid;grid-template-columns:1.15fr 1fr;gap:14px;margin-top:12px}}
  @media(max-width:860px){{.grid{{grid-template-columns:1fr}}}}
  .card{{background:var(--card);border:1px solid var(--line);border-radius:12px;padding:14px 16px;box-shadow:0 1px 2px rgba(15,23,42,.04)}}
  .badge{{display:inline-block;padding:2px 8px;border-radius:99px;font-size:.72rem;font-weight:700;margin-right:5px}}
  .b-ok{{background:#dcfce7;color:#166534}} .b-no{{background:#fee2e2;color:#991b1b}} .b-real{{background:#e0e7ff;color:#3730a3}}
  .verdict{{font-size:.92rem;margin:6px 0}}
  .ctrl{{display:flex;flex-wrap:wrap;align-items:center;gap:10px;margin:8px 0;font-size:.85rem}}
  .ctrl input[type=range]{{accent-color:var(--teal);width:170px}}
  .kpi{{display:grid;grid-template-columns:repeat(auto-fit,minmax(130px,1fr));gap:8px;margin-top:8px}}
  .kpi div{{background:var(--bg);border:1px solid var(--line);border-radius:8px;padding:8px 10px}}
  .kpi b{{display:block;font-size:1.08rem;color:var(--navy)}}
  .kpi small{{font-size:.73rem;color:var(--muted)}}
  svg.plot{{width:100%;height:auto;display:block;background:#fff}}
  table{{width:100%;border-collapse:collapse;font-size:.82rem;margin-top:6px}}
  th,td{{text-align:left;padding:5px 7px;border-bottom:1px solid #e2e8f0}}
  th{{color:var(--muted);font-weight:600}}
</style>
</head>
<body>
<header>
  <h1>The 7 Grand Mysteries of Alzheimer's — Interactive Offline Lab</h1>
  <span>Zero external dependencies · Real human data (DLBS, ENIGMA HCP, Mayo) + exact theory</span>
</header>
<nav id="tabs">
  <button class="active" data-tab="m0">Overview</button>
  <button data-tab="m1">1. Trigger</button>
  <button data-tab="m2">2. APOE4/2</button>
  <button data-tab="m3">3. Vulnerability</button>
  <button data-tab="m4">4. Tau Wave</button>
  <button data-tab="m5">5. Resilience</button>
  <button data-tab="m6">6. Co-Pathology</button>
  <button data-tab="m7">7. Wildcards</button>
</nav>
<main>
  <section id="tab-m0" class="panel active">
    <div class="card">
      <h2 style="margin:0 0 8px">Unified Lifespan & Multi-Target Intervention Map</h2>
      <div class="grid">
        <div><svg id="svg-syn-life" class="plot" viewBox="0 0 540 270"></svg></div>
        <div><svg id="svg-syn-mat" class="plot" viewBox="0 0 500 270"></svg></div>
      </div>
      <div class="kpi">
        <div><b>23.7×</b><small>Real DLBS amyloid variance surge (65+ vs &lt;55)</small></div>
        <div><b>0 / 14</b><small>1-, 2-, or 3-arm APOE4 models that fit human data</small></div>
        <div><b>ρ = +0.587</b><small>V5 unified tau law vs real 68-region DLBS tau</small></div>
        <div><b>18.1×</b><small>Real Mayo autopsy Braak≥5 jump (Thal≥3 vs ≤1)</small></div>
        <div><b>σ ≥ 73.7%</b><small>Slope shield required for APOE3ch (+28 yr)</small></div>
        <div><b>31.1%</b><small>Max symptomatic monotherapy slowing (D=1 yr)</small></div>
      </div>
    </div>
  </section>

  <section id="tab-m1" class="panel">
    <div class="card">
      <span class="badge b-ok">MODEL FINDING</span><span class="badge b-no">INCONSISTENT: Mild Pulse Trigger</span><span class="badge b-real">REAL DLBS N=295</span>
      <p class="verdict">Gradual midlife clearance decline pushes soluble Aβ across a saddle-node cliff with universal <b>T ~ (V<sub>c</sub> − V)<sup>−1/2</sup></b> silent buildup (15–20 yr). Test your own clearance decline rate below:</p>
      <div class="ctrl">
        <label>Clearance decline/yr: <b id="m1-rate-lbl">1.5%</b> <input id="m1-rate" type="range" min="0.5" max="2.8" step="0.1" value="1.5"></label>
        <label>Acute pulse at age 45: <b id="m1-pulse-lbl">0×</b> <input id="m1-pulse" type="range" min="0" max="14" step="1" value="0"></label>
        <span id="m1-out"></span>
      </div>
      <div class="grid">
        <div><svg id="svg-m1-sim" class="plot" viewBox="0 0 540 270"></svg></div>
        <div><svg id="svg-m1-dlbs" class="plot" viewBox="0 0 500 270"></svg></div>
      </div>
    </div>
  </section>

  <section id="tab-m2" class="panel">
    <div class="card">
      <span class="badge b-no">INCONSISTENT: Any 1-, 2-, or 3-arm APOE4 Model</span><span class="badge b-ok">MODEL FINDING: 4-Arm + Nonlinear e2 Shield</span>
      <p class="verdict">Symmetric allele shifts stall at ε2/ε2 OR = 0.44 (real = 0.13). Adding a nonlinear ε2 protective shield passes every human constraint. Switch stage below to see which arm drives APOE4 damage:</p>
      <div class="grid">
        <div><svg id="svg-m2-or" class="plot" viewBox="0 0 540 270"></svg></div>
        <div><svg id="svg-m2-sh" class="plot" viewBox="0 0 500 270"></svg></div>
      </div>
    </div>
  </section>

  <section id="tab-m3" class="panel">
    <div class="card">
      <span class="badge b-ok">MODEL FINDING: Amyloid–Tau Spatial Orthogonality</span><span class="badge b-real">REAL DLBS 68 REGIONS</span>
      <p class="verdict">Real human cortical amyloid excess and tau excess are nearly orthogonal (<b>ρ = +0.155</b>), while V5 (inverse-myelin plasticity + ERC proximity) predicts real W3 tau (<b>ρ = +0.587</b>).</p>
      <div class="grid">
        <div><svg id="svg-m3-sc" class="plot" viewBox="0 0 540 270"></svg></div>
        <div id="m3-tbl" style="max-height:270px;overflow:auto"></div>
      </div>
    </div>
  </section>

  <section id="tab-m4" class="panel">
    <div class="card">
      <span class="badge b-ok">MODEL FINDING: Spectral-Radius Phase Transition</span><span class="badge b-real">REAL MAYO N=248</span>
      <p class="verdict">Slide cortical amyloid <b>A</b> across the critical threshold <b>A* ≈ 0.29</b> to watch the spectral radius ρ(M(A)) cross 1.0 — separating benign <b>PART</b> (trapped in MTL) from exploding neocortical <b>AD</b>:</p>
      <div class="ctrl">
        <label>Cortical Amyloid A: <b id="m4-a-lbl">0.00 (PART)</b> <input id="m4-a" type="range" min="0" max="1" step="0.05" value="0.0"></label>
        <span id="m4-out"></span>
      </div>
      <div class="grid">
        <div><svg id="svg-m4-rho" class="plot" viewBox="0 0 540 270"></svg></div>
        <div><svg id="svg-m4-mayo" class="plot" viewBox="0 0 500 270"></svg></div>
      </div>
    </div>
  </section>

  <section id="tab-m5" class="panel">
    <div class="card">
      <span class="badge b-no">INCONSISTENT: Pure Reserve Explains APOE3ch</span><span class="badge b-ok">MODEL FINDING: Slope Shield σ ≥ 73.7%</span><span class="badge b-real">REAL DLBS 3-WAVE</span>
      <p class="verdict">Adjust the biological decoupling shield <b>σ</b> to compare baseline reserve vs. slope reduction on the 28-year APOE3ch delay — alongside real DLBS sparse follow-up masking (44/145 = 30.3%).</p>
      <div class="ctrl">
        <label>Biological Slope Shield σ: <b id="m5-s-lbl">74%</b> <input id="m5-s" type="range" min="0" max="0.85" step="0.02" value="0.74"></label>
        <span id="m5-out"></span>
      </div>
      <div class="grid">
        <div><svg id="svg-m5-ex" class="plot" viewBox="0 0 540 270"></svg></div>
        <div><svg id="svg-m5-dlbs" class="plot" viewBox="0 0 500 270"></svg></div>
      </div>
    </div>
  </section>

  <section id="tab-m6" class="panel">
    <div class="card">
      <span class="badge b-ok">MODEL FINDING: Dual Trial-Slowing Ceiling</span><span class="badge b-no">INCONSISTENT: &gt;50% Mixed Monotherapy</span>
      <p class="verdict">Live calculator — adjust tau burn-in delay <b>D</b>, co-pathology share, and multi-drug target efficacy:</p>
      <div class="ctrl">
        <label>Tau burn-in D: <b id="m6-d-lbl">1.5 yr</b> <input id="m6-d" type="range" min="0" max="4" step="0.1" value="1.5"></label>
        <label>Direct Tau Halt: <b id="m6-t-lbl">0%</b> <input id="m6-t" type="range" min="0" max="100" step="5" value="0"></label>
        <label>Co-Path Halt: <b id="m6-c-lbl">0%</b> <input id="m6-c" type="range" min="0" max="100" step="5" value="0"></label>
        <span id="m6-out"></span>
      </div>
      <div class="grid">
        <div><svg id="svg-m6-cur" class="plot" viewBox="0 0 540 270"></svg></div>
        <div><svg id="svg-m6-bar" class="plot" viewBox="0 0 500 270"></svg></div>
      </div>
    </div>
  </section>

  <section id="tab-m7" class="panel">
    <div class="card">
      <span class="badge b-no">INCONSISTENT: Temporal-Lead = Cause</span><span class="badge b-ok">MODEL FINDING: Clearance Recovery Split</span><span class="badge b-real">REAL DLBS Aβ−</span>
      <p class="verdict">A pure downstream bystander with <b>zero backward causal arrow</b> (k<sub>W→A</sub> = 0) crosses threshold <b>{payload["m7"]["trap"]["leadYr"]} years BEFORE amyloid PET</b>. Real Aβ− DLBS brains show strong age-related WMH rise (ρ=+0.604) and cortical WM drop (ρ=−0.407).</p>
      <div class="grid">
        <div><svg id="svg-m7-trap" class="plot" viewBox="0 0 540 270"></svg></div>
        <div><svg id="svg-m7-rec" class="plot" viewBox="0 0 500 270"></svg></div>
      </div>
    </div>
  </section>
</main>
<script>
const D = {data_js};
const el = (tag, attrs={{}}, text='') => {{
  const n = document.createElementNS('http://www.w3.org/2000/svg', tag);
  for (const [k,v] of Object.entries(attrs)) n.setAttribute(k, v);
  if (text) n.textContent = text;
  return n;
}};
const clear = s => {{ while (s.firstChild) s.removeChild(s.firstChild); }};
const lin = (x, a, b, p, q) => p + (x - a) / (b - a || 1) * (q - p);

function drawAxes(svg, W, H, m, title, xl, yl) {{
  clear(svg);
  svg.appendChild(el('line', {{x1:m.l,y1:H-m.b,x2:W-m.r,y2:H-m.b,stroke:'#94a3b8'}}));
  svg.appendChild(el('line', {{x1:m.l,y1:m.t,x2:m.l,y2:H-m.b,stroke:'#94a3b8'}}));
  svg.appendChild(el('text', {{x:W/2,y:16,'text-anchor':'middle','font-size':12,'font-weight':700,fill:'#14213d'}}, title));
  svg.appendChild(el('text', {{x:(m.l+W-m.r)/2,y:H-6,'text-anchor':'middle','font-size':10,fill:'#475569'}}, xl));
  svg.appendChild(el('text', {{x:14,y:(m.t+H-m.b)/2,'text-anchor':'middle','font-size':10,fill:'#475569',transform:`rotate(-90 14 ${{(m.t+H-m.b)/2}})`}}, yl));
}}
function drawPolyline(svg, xs, ys, x0, x1, y0, y1, W, H, m, color, width=2.2, dash='') {{
  const pts = xs.map((x,i) => `${{lin(x,x0,x1,m.l,W-m.r).toFixed(1)}},${{lin(ys[i],y0,y1,H-m.b,m.t).toFixed(1)}}`).join(' ');
  const attrs = {{points:pts,fill:'none',stroke:color,'stroke-width':width}};
  if (dash) attrs['stroke-dasharray'] = dash;
  svg.appendChild(el('polyline', attrs));
}}
function drawBars(svg, labels, vals, ymax, colors, title, yl) {{
  const W=500,H=270,m={{l:52,r:16,t:32,b:44}};
  drawAxes(svg,W,H,m,title,'',yl);
  const bw=(W-m.l-m.r)/labels.length*0.62, step=(W-m.l-m.r)/labels.length;
  vals.forEach((v,i)=>{{
    const x=m.l+i*step+(step-bw)/2, y=lin(Math.max(0,v),0,ymax,H-m.b,m.t), h=H-m.b-y;
    svg.appendChild(el('rect',{{x,y,width:bw,height:h,rx:4,fill:colors[i%colors.length]}}));
    svg.appendChild(el('text',{{x:x+bw/2,y:y-5,'text-anchor':'middle','font-size':10,'font-weight':700,fill:'#0f172a'}},v.toFixed(1)+'%'));
    svg.appendChild(el('text',{{x:x+bw/2,y:H-m.b+15,'text-anchor':'middle','font-size':9,fill:'#475569'}},labels[i]));
  }});
}}

// Overview
function renderOverview() {{
  const s = document.getElementById('svg-syn-life'), W=540,H=270,m={{l:50,r:18,t:30,b:38}};
  drawAxes(s,W,H,m,'Unified Lifespan Trajectories (Ages 40–95)','Age (years)','Cognitive Loss (SD)');
  const styles = [['e2/e2','#15803d',''],['APOE3ch_hom','#0f766e','5,4'],['e3/e3','#14213d',''],['e3/e4','#d97706',''],['e4/e4','#b91c1c','']];
  styles.forEach(([k,c,da])=> drawPolyline(s,D.syn.gt[k].ages,D.syn.gt[k].D,40,95,0,9.5,W,H,m,c,2.2,da));
  const y15=lin(1.5,0,9.5,H-m.b,m.t);
  s.appendChild(el('line',{{x1:m.l,y1:y15,x2:W-m.r,y2:y15,stroke:'#64748b','stroke-dasharray':'3,3'}}));
  s.appendChild(el('text',{{x:m.l+6,y:y15-5,'font-size':9,fill:'#475569'}},'1.5 SD impairment'));
  styles.forEach(([k,c],i)=>{{
    s.appendChild(el('rect',{{x:m.l+8,y:m.t+6+i*14,width:10,height:3,fill:c}}));
    s.appendChild(el('text',{{x:m.l+22,y:m.t+10+i*14,'font-size':9,fill:'#0f172a'}},`${{k}} (${{D.syn.gt[k].onset}} yr)`));
  }});

  const ms = document.getElementById('svg-syn-mat');
  clear(ms);
  const strats=['anti_amyloid','sleep_bbb_myelin','tau_brake','copath_shield','amyloid_plus_tau','triple_combo'];
  const sl=['Anti-Aβ','Sleep/BBB','Tau Brake','Co-Path','Aβ+Tau','3-Pillar'];
  const eas=[55,65,75];
  ms.appendChild(el('text',{{x:250,y:18,'text-anchor':'middle','font-size':12,'font-weight':700,fill:'#14213d'}},'ε3/ε4 Dementia Delay (yr, cap 95)'));
  eas.forEach((ea,j)=> ms.appendChild(el('text',{{x:150+j*105,y:40,'text-anchor':'middle','font-size':10,fill:'#475569'}},'Age '+ea)));
  strats.forEach((st,i)=>{{
    ms.appendChild(el('text',{{x:88,y:68+i*32,'text-anchor':'end','font-size':10,fill:'#0f172a'}},sl[i]));
    eas.forEach((ea,j)=>{{
      const row=D.syn.mat.find(r=>r.strategy===st && r.start_age===ea);
      const v=row?row.dementia_delay_yr_capped95:0;
      const t=Math.min(1,v/24);
      const r=Math.round(235-t*200), g=Math.round(244-t*120), b=Math.round(250-t*120);
      ms.appendChild(el('rect',{{x:100+j*105,y:48+i*32,width:98,height:27,rx:4,fill:`rgb(${{r}},${{g}},${{b}})`}}));
      ms.appendChild(el('text',{{x:149+j*105,y:66+i*32,'text-anchor':'middle','font-size':10,'font-weight':700,fill:t>0.55?'#fff':'#0f172a'}},`+${{v.toFixed(1)}} yr`));
    }});
  }});
}}

// Mystery 1 live ODE
function updateM1() {{
  const rate=+document.getElementById('m1-rate').value/100;
  const pulse=+document.getElementById('m1-pulse').value;
  document.getElementById('m1-rate-lbl').textContent=(rate*100).toFixed(1)+'%';
  document.getElementById('m1-pulse-lbl').textContent=pulse+'×';
  const V0=1.42*D.m1.vc, dt=0.05; let A=0.35;
  const ages=[], As=[];
  let crossed=null;
  for(let age=40; age<=95; age+=dt) {{
    const V=Math.max(0.35*D.m1.vc, V0*Math.exp(-rate*(age-40)));
    const P=D.m1.p*(1+(age>=45 && age<45.4?pulse:0));
    const cl=V*A/(D.m1.km+A+A*A/D.m1.ki)+D.m1.kenz*A;
    A=Math.max(0.01, A+(P-cl)*dt);
    if(Math.abs((age*10)%5)<0.3){{ages.push(age);As.push(A);}}
    if(crossed===null && A>=3.0) crossed=age.toFixed(1);
  }}
  document.getElementById('m1-out').innerHTML = crossed?`<b style="color:#b91c1c">Tipped at age ${{crossed}}</b>`:`<b style="color:#0f766e">Stayed healthy!</b>`;
  const s=document.getElementById('svg-m1-sim'), W=540,H=270,m={{l:50,r:18,t:30,b:38}};
  drawAxes(s,W,H,m,'Live Amyloid Trigger Simulation','Age (years)','Soluble Aβ');
  drawPolyline(s,ages,As,40,95,0,15,W,H,m,'#0f766e',2.4);
  const yt=lin(3.0,0,15,H-m.b,m.t);
  s.appendChild(el('line',{{x1:m.l,y1:yt,x2:W-m.r,y2:yt,stroke:'#b91c1c','stroke-dasharray':'4,3'}}));
  drawBars(document.getElementById('svg-m1-dlbs'),D.m1.dlbsDec.map(r=>r.bin),D.m1.dlbsDec.map(r=>100*r.frac_pos_111),45,['#94a3b8','#94a3b8','#0f766e','#0f766e','#d97706','#b91c1c'],'Real DLBS Aβ+ by Decade (23.7× var surge)','% Aβ+');
}}

function renderM2() {{
  const s=document.getElementById('svg-m2-or'), W=540,H=270,m={{l:54,r:18,t:30,b:38}};
  drawAxes(s,W,H,m,'Log Odds Ratios: Real vs. Symmetric vs. e2 Shield','Genotype','log10(OR)');
  const xs=[0,1,2,3,4];
  drawPolyline(s,xs,D.m2.realOr.map(Math.log10),0,4,-1,1.4,W,H,m,'#14213d',2.5);
  drawPolyline(s,xs,D.m2.symOr.map(Math.log10),0,4,-1,1.4,W,H,m,'#d97706',2,'5,3');
  drawPolyline(s,xs,D.m2.asymOr.map(Math.log10),0,4,-1,1.4,W,H,m,'#0f766e',2.2);
  D.m2.genos.forEach((g,i)=> s.appendChild(el('text',{{x:lin(i,0,4,m.l,W-m.r),y:H-m.b+15,'text-anchor':'middle','font-size':9,fill:'#475569'}},g)));
  drawBars(document.getElementById('svg-m2-sh'),['0 ε4','1 ε4','2 ε4'],[100*D.m2.aria.e4_0,100*D.m2.aria.e4_1,100*D.m2.aria.e4_2],50,['#0f766e','#d97706','#b91c1c'],'Real Phase 3 Trial ARIA-E Fragility','% ARIA-E');
}}

function renderM3() {{
  const s=document.getElementById('svg-m3-sc'), W=540,H=270,m={{l:50,r:18,t:30,b:38}};
  drawAxes(s,W,H,m,`V5 Tau Score vs Real DLBS Tau (ρ = +${{D.m3.rhoTau}})`,'V5 Unified Tau Score','DLBS W3 Tau SUVR');
  const rs=D.m3.regions.filter(r=>r.t!==null);
  const ty=rs.map(r=>r.t), ymin=Math.min(...ty)-0.05, ymax=Math.max(...ty)+0.05;
  rs.forEach(r=>{{
    const cx=lin(r.u,0,1,m.l,W-m.r), cy=lin(r.t,ymin,ymax,H-m.b,m.t);
    s.appendChild(el('circle',{{cx,cy,r:4.5,fill:['entorhinal','inferiortemporal','parahippocampal'].includes(r.r)?'#b91c1c':(['precentral','pericalcarine'].includes(r.r)?'#0f766e':'#4338ca'),opacity:.85}}));
    if(['entorhinal','precentral','pericalcarine','precuneus'].includes(r.r))
      s.appendChild(el('text',{{x:cx+6,y:cy+3,'font-size':8.5,fill:'#14213d'}},r.r));
  }});
  let h='<table><tr><th>Region</th><th>V5 Tau</th><th>DLBS Tau</th><th>Amy Ex.</th><th>Tau Ex.</th></tr>';
  D.m3.regions.slice().sort((a,b)=>(b.t||0)-(a.t||0)).forEach(r=>{{
    h+=`<tr><td>${{r.r}}</td><td>${{r.u}}</td><td>${{r.t??'—'}}</td><td>${{r.ax??'—'}}</td><td>${{r.tx??'—'}}</td></tr>`;
  }});
  document.getElementById('m3-tbl').innerHTML=h+'</table>';
}}

function updateM4() {{
  const A=+document.getElementById('m4-a').value;
  const lbl=A<D.m4.aStar?' (PART: trapped)':' (AD: neocortical wave)';
  document.getElementById('m4-a-lbl').textContent=A.toFixed(2)+lbl;
  const s=document.getElementById('svg-m4-rho'), W=540,H=270,m={{l:50,r:18,t:30,b:38}};
  drawAxes(s,W,H,m,'Spectral Radius ρ(M(A)) vs Cortical Amyloid','Cortical Amyloid A','ρ(M(A))');
  drawPolyline(s,D.m4.ag,D.m4.rho.T2_synaptic,0,1,0.5,2.2,W,H,m,'#14213d',2.4);
  drawPolyline(s,D.m4.ag,D.m4.rho.T3_microglial,0,1,0.5,2.2,W,H,m,'#d97706',2,'5,3');
  const y1=lin(1,0.5,2.2,H-m.b,m.t), xa=lin(A,0,1,m.l,W-m.r);
  s.appendChild(el('line',{{x1:m.l,y1:y1,x2:W-m.r,y2:y1,stroke:'#b91c1c','stroke-dasharray':'4,3'}}));
  s.appendChild(el('line',{{x1:xa,y1:m.t,x2:xa,y2:H-m.b,stroke:'#0f766e','stroke-width':2}}));
  drawBars(document.getElementById('svg-m4-mayo'),D.m4.mayo.map(r=>'Thal '+r.thal),D.m4.mayo.map(r=>100*r.frac_braak_ge5),95,['#0f766e','#0f766e','#d97706','#b91c1c','#b91c1c','#b91c1c'],'Real Mayo Autopsies: % Braak ≥ 5','% Braak ≥ 5');
}}

function updateM5() {{
  const sig=+document.getElementById('m5-s').value;
  document.getElementById('m5-s-lbl').textContent=Math.round(sig*100)+'%';
  const delay=10/(1-sig)-10;
  document.getElementById('m5-out').innerHTML=`Delay past typical PSEN1 E280A (age 44): <b>+${{delay.toFixed(1)}} yr</b>`;
  const s=document.getElementById('svg-m5-ex'), W=540,H=270,m={{l:54,r:18,t:30,b:38}};
  drawAxes(s,W,H,m,'Pure-Reserve SD Required (Human Ceiling = +3 SD)','','SD');
  const ks=['APOE3ch_heterozygote','RELN_COLBOS','APOE3ch_homozygote'];
  const lbl=['e3ch het','RELN-COLBOS','e3ch hom'];
  const vals=ks.map(k=>D.m5.ext[k].required_pure_reserve_SD_if_no_shield);
  vals.forEach((v,i)=>{{
    const x=m.l+40+i*145, y=lin(v,0,9.2,H-m.b,m.t), h=H-m.b-y;
    s.appendChild(el('rect',{{x,y,width:80,height:h,rx:4,fill:v>3?'#b91c1c':'#0f766e'}}));
    s.appendChild(el('text',{{x:x+40,y:y-5,'text-anchor':'middle','font-size':10,'font-weight':700}},'+'+v.toFixed(1)+' SD'));
    s.appendChild(el('text',{{x:x+40,y:H-m.b+15,'text-anchor':'middle','font-size':9,fill:'#475569'}},lbl[i]));
  }});
  const y3=lin(3,0,9.2,H-m.b,m.t);
  s.appendChild(el('line',{{x1:m.l,y1:y3,x2:W-m.r,y2:y3,stroke:'#14213d','stroke-dasharray':'4,3'}}));
  const dl=D.m5.dlbsMasked, mk=100*dl.n_masked_decliners_at_w3/dl.n_stable_at_w2;
  drawBars(document.getElementById('svg-m5-dlbs'),['Stayed Stable','Masked Decline'],[100-mk,mk],85,['#0f766e','#b91c1c'],'Real DLBS Wave-2 "Stable" Followed to Wave 3','% of n='+dl.n_stable_at_w2);
}}

function updateM6() {{
  const Dv=+document.getElementById('m6-d').value, th=+document.getElementById('m6-t').value/100, ch=+document.getElementById('m6-c').value/100;
  document.getElementById('m6-d-lbl').textContent=Dv.toFixed(1)+' yr';
  document.getElementById('m6-t-lbl').textContent=Math.round(th*100)+'%';
  document.getElementById('m6-c-lbl').textContent=Math.round(ch*100)+'%';
  const lag=1.5/(2*Dv+1.5), effAd=lag+th*(1-lag), slow=100*(D.m6.wAt*effAd+D.m6.wOth*ch);
  document.getElementById('m6-out').innerHTML=`Max 18-mo slowing: <b style="color:#0f766e">${{slow.toFixed(1)}}%</b>`;
  const s=document.getElementById('svg-m6-cur'), W=540,H=270,m={{l:50,r:18,t:30,b:38}};
  drawAxes(s,W,H,m,'Max 18-Month Slowing vs. Tau Burn-In D','Tau Burn-In D (yr)','Slowing (%)');
  const ds=[], ys=[], yp=[];
  for(let d=0;d<=4;d+=0.2){{ const l=1.5/(2*d+1.5); ds.push(d); yp.push(100*l); ys.push(100*(D.m6.wAt*(l+th*(1-l))+D.m6.wOth*ch)); }}
  drawPolyline(s,ds,yp,0,4,0,100,W,H,m,'#94a3b8',1.8,'4,3');
  drawPolyline(s,ds,ys,0,4,0,100,W,H,m,'#0f766e',2.5);
  s.appendChild(el('circle',{{cx:lin(Dv,0,4,m.l,W-m.r),cy:lin(slow,0,100,H-m.b,m.t),r:6,fill:'#b91c1c'}}));
  drawBars(document.getElementById('svg-m6-bar'),['Slowed','Tau Lag','Co-Path'],[27.1,45.5,27.4],60,['#0f766e','#d97706','#b91c1c'],'CLARITY AD Pathology Decline Split','%');
}}

function renderM7() {{
  const s=document.getElementById('svg-m7-trap'), W=540,H=270,m={{l:50,r:18,t:30,b:38}};
  drawAxes(s,W,H,m,`Temporal-Lead Trap: Bystander Leads by +${{D.m7.trap.leadYr}} yr`,'Age (years)','Normalized Burden');
  drawPolyline(s,D.m7.trap.ages,D.m7.trap.A,40,90,0,0.85,W,H,m,'#14213d',2.4);
  drawPolyline(s,D.m7.trap.ages,D.m7.trap.W,40,90,0,0.85,W,H,m,'#b91c1c',2.4,'5,3');
  drawBars(document.getElementById('svg-m7-rec'),['C1 Driver','C2 Amplifier','C3 Bystander'],[100*D.m7.rec.C1_upstream_driver,100*D.m7.rec.C2_bidirectional_amplifier,100*D.m7.rec.C3_pure_bystander],80,['#14213d','#d97706','#0f766e'],'10-Yr Post-Clearance Wildcard Drop','% Drop');
}}

document.querySelectorAll('#tabs button').forEach(btn=>{{
  btn.onclick=()=>{{
    document.querySelectorAll('#tabs button').forEach(b=>b.classList.remove('active'));
    document.querySelectorAll('.panel').forEach(p=>p.classList.remove('active'));
    btn.classList.add('active');
    document.getElementById('tab-'+btn.dataset.tab).classList.add('active');
  }};
}});
['m1-rate','m1-pulse'].forEach(id=>document.getElementById(id).oninput=updateM1);
document.getElementById('m4-a').oninput=updateM4;
document.getElementById('m5-s').oninput=updateM5;
['m6-d','m6-t','m6-c'].forEach(id=>document.getElementById(id).oninput=updateM6);
renderOverview(); updateM1(); renderM2(); renderM3(); updateM4(); updateM5(); updateM6(); renderM7();
</script>
</body>
</html>
"""
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(html)
    print(f"Built {OUT} ({OUT.stat().st_size:,} bytes)")
    return OUT


if __name__ == "__main__":
    run()
