"""Build single-file offline zero-CDN interactive lab for all 5 Frontiers."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"
OUT = ROOT / "interactive" / "five_frontiers_lab.html"


def _load(name: str):
    return json.loads((RESULTS / name).read_text())


def run() -> Path:
    f1 = _load("frontier1_aging_clock.json")
    f2 = _load("frontier2_apoe_atomic.json")
    f3 = _load("frontier3_subtypes.json")
    f4 = _load("frontier4_ground_zero.json")
    f5 = _load("frontier5_percolation.json")

    payload = {
        "f1": {
            "ages": f1["human_incidence_anchors"]["ages"],
            "rates": f1["human_incidence_anchors"]["rate_per_1000_py"],
            "gomp": [round(x, 2) for x in f1["epidemiology_fits"]["gompertz"]["pred_per_1000"]],
            "sr": [round(x, 2) for x in f1["physical_clocks"]["Clock2_SR_senescence_SDE"]["pred_at_target_ages"]],
            "td": round(f1["epidemiology_fits"]["gompertz"]["doubling_time_yr"], 2),
            "clocks": {k: round(v["rmse_log"], 3) for k, v in f1["physical_clocks"].items()},
            "wmhDaic": round(f1["real_dlbs_age_acceleration"]["WMH_volume_norm"]["delta_aic_lin_minus_exp"], 1),
        },
        "f2": {
            "elec": {k: round(v["mean_psi_kbt_e"], 3) for k, v in f2["debye_huckel_patch_potential_136_150"].items()},
            "kd": f2["multivalent_kd_fold_weaker_vs_apoe3"],
            "drugs": f2["fda_generic_drug_screen_pubchem"],
        },
        "f3": {
            "subtypes": f3["anchors"]["subtypes"],
            "therapies": f3["therapies"],
            "mat": f3["efficacy_matrix_hypothesis_pct"],
            "aria": f3["aria_risk_multiplier_hypothesis"],
            "pr": round(f3["real_dlbs_multiaxis"]["effective_dimensionality_participation_ratio"], 2),
            "oracle": round(f3["mixing_theorem"]["precision_matched_oracle_pct"], 1),
            "oneSize": round(f3["mixing_theorem"]["best_one_size_fits_all_pct"], 1),
        },
        "f4": {
            "neurons": f4["ground_zero_neurons"]["neurons"],
            "rho": round(f4["ground_zero_neurons"]["spearman_fragility_vs_braak_vuln"]["rho"], 3),
            "day1": f4["edinburgh_day1_arena"],
        },
        "f5": {
            "fracs": f5["connectome_attack_curves"]["fracs"],
            "rand": [round(x, 3) for x in f5["connectome_attack_curves"]["A1_random"]["eff"]],
            "tau": [round(x, 3) for x in f5["connectome_attack_curves"]["A2_AD_tau_order"]["eff"]],
            "hub": [round(x, 3) for x in f5["connectome_attack_curves"]["A3_hub_attack"]["eff"]],
            "ar1": [round(x, 3) for x in f5["connectome_attack_curves"]["A2_AD_tau_order"]["csd_ar1"]],
            "cascF": f5["connectome_attack_curves"]["A4b_hub_cascade"]["seed_fracs"],
            "cascE": [round(x, 3) for x in f5["connectome_attack_curves"]["A4b_hub_cascade"]["eff"]],
            "hinge": round(f5["real_dlbs_cliff_test"]["hinge_cliff_thick_to_mem"]["xc"], 2),
            "daic": round(f5["real_dlbs_cliff_test"]["delta_aic_lin_minus_hinge"], 2),
        },
    }

    js = json.dumps(payload, separators=(",", ":"))
    html = f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>The 5 Uncharted Frontiers of Alzheimer's — Offline Lab</title>
<style>
  :root{{--bg:#f8fafc;--card:#fff;--ink:#0f172a;--muted:#475569;--line:#cbd5e1;--navy:#14213d;--teal:#0f766e;--amber:#d97706;--red:#b91c1c;--ind:#4338ca}}
  *{{box-sizing:border-box}} body{{margin:0;font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif;background:var(--bg);color:var(--ink)}}
  header{{background:var(--navy);color:#fff;padding:15px 22px;display:flex;flex-wrap:wrap;justify-content:space-between;align-items:center;gap:8px}}
  header h1{{margin:0;font-size:1.14rem}} header span{{font-size:.8rem;opacity:.85}}
  nav{{display:flex;flex-wrap:wrap;gap:6px;padding:10px 18px;background:#fff;border-bottom:1px solid var(--line);position:sticky;top:0;z-index:10}}
  nav button{{border:1px solid var(--line);background:#fff;padding:6px 12px;border-radius:8px;cursor:pointer;font-weight:600;font-size:.83rem}}
  nav button.active{{background:var(--navy);color:#fff;border-color:var(--navy)}}
  main{{max-width:1160px;margin:16px auto;padding:0 14px 40px}}
  .panel{{display:none}} .panel.active{{display:block}}
  .card{{background:var(--card);border:1px solid var(--line);border-radius:12px;padding:14px 16px;margin-bottom:12px}}
  .grid{{display:grid;grid-template-columns:1.1fr 1fr;gap:14px;margin-top:10px}}
  @media(max-width:860px){{.grid{{grid-template-columns:1fr}}}}
  .badge{{display:inline-block;padding:2px 8px;border-radius:99px;font-size:.72rem;font-weight:700;margin-right:5px}}
  .ok{{background:#dcfce7;color:#166534}} .no{{background:#fee2e2;color:#991b1b}} .real{{background:#e0e7ff;color:#3730a3}}
  .kpi{{display:grid;grid-template-columns:repeat(auto-fit,minmax(145px,1fr));gap:8px;margin-top:10px}}
  .kpi div{{background:var(--bg);border:1px solid var(--line);border-radius:8px;padding:8px 10px}}
  .kpi b{{display:block;font-size:1.06rem;color:var(--navy)}} .kpi small{{font-size:.72rem;color:var(--muted)}}
  svg.plot{{width:100%;height:auto;display:block;background:#fff}}
  table{{width:100%;border-collapse:collapse;font-size:.8rem}} th,td{{text-align:left;padding:5px 7px;border-bottom:1px solid #e2e8f0}}
  .ctrl{{display:flex;flex-wrap:wrap;align-items:center;gap:12px;font-size:.84rem;margin:8px 0}}
  .ctrl input[type=range]{{accent-color:var(--teal);width:170px}}
</style></head><body>
<header><h1>The 5 Uncharted Frontiers of Alzheimer's — Interactive Offline Lab</h1><span>Real RCSB PDB · Live PubChem · DLBS · ENIGMA HCP · Edinburgh Slices</span></header>
<nav id="tabs">
  <button class="active" data-tab="f1">1. Aging Clock</button>
  <button data-tab="f2">2. 3D APOE & Drugs</button>
  <button data-tab="f3">3. Five Subtypes</button>
  <button data-tab="f4">4. Ground Zero & Day-1</button>
  <button data-tab="f5">5. Brain Percolation</button>
</nav>
<main>
<section id="tab-f1" class="panel active"><div class="card">
  <span class="badge ok">MODEL FINDING: Kramers & SR Senescence (R²=0.995–0.998)</span><span class="badge no">INCONSISTENT: Linear / Neutral mtDNA / PWV²</span><span class="badge real">DLBS WMH ΔAIC=+{payload["f1"]["wmhDaic"]}</span>
  <div class="ctrl"><label>Doubling time T<sub>d</sub>: <b id="f1-td-lbl">{payload["f1"]["td"]} yr</b> <input id="f1-td" type="range" min="3.5" max="10" step="0.1" value="{payload["f1"]["td"]}"></label><span id="f1-shift"></span></div>
  <div class="grid"><svg id="s-f1-a" class="plot" viewBox="0 0 540 270"></svg><svg id="s-f1-b" class="plot" viewBox="0 0 500 270"></svg></div>
</div></section>
<section id="tab-f2" class="panel"><div class="card">
  <span class="badge ok">REAL 3D PDBs: 1NFO, 1NFN, 1GS9, 2L7B</span><span class="badge no">INCONSISTENT: Global Charge Alone & Polyanion BBB Access</span><span class="badge real">LIVE PUBCHEM (n=18)</span>
  <div class="grid"><svg id="s-f2-a" class="plot" viewBox="0 0 540 270"></svg><div id="f2-tbl" style="max-height:270px;overflow:auto"></div></div>
</div></section>
<section id="tab-f3" class="panel"><div class="card">
  <span class="badge ok">MODEL FINDING: Precision Matching +{round(payload["f3"]["oracle"]-payload["f3"]["oneSize"],1)} pp</span><span class="badge real">DLBS 4-Axis PR = {payload["f3"]["pr"]}/4.00</span>
  <div class="ctrl"><label>Pick Subtype: <select id="f3-sel"><option value="0">S1 Hyperplasticity (32.7%)</option><option value="1">S2 Innate Immune (29.6%)</option><option value="2">S3 RNA Dysreg. (5.7%)</option><option value="3">S4 Choroid Plexus (18.6%)</option><option value="4">S5 BBB Impairment (13.4%)</option></select></label></div>
  <div class="grid"><svg id="s-f3-a" class="plot" viewBox="0 0 540 270"></svg><svg id="s-f3-b" class="plot" viewBox="0 0 500 270"></svg></div>
</div></section>
<section id="tab-f4" class="panel"><div class="card">
  <span class="badge ok">MODEL FINDING: Unmyelinated Energy Trap (ρ=+{payload["f4"]["rho"]})</span><span class="badge real">REAL EDINBURGH DAY-1 GAP ANALYZED</span>
  <div class="grid"><svg id="s-f4-a" class="plot" viewBox="0 0 540 270"></svg><svg id="s-f4-b" class="plot" viewBox="0 0 500 270"></svg></div>
</div></section>
<section id="tab-f5" class="panel"><div class="card">
  <span class="badge ok">MODEL FINDING: Hub Cliff vs Peripheral Buffer</span><span class="badge real">REAL DLBS HINGE x_c={payload["f5"]["hinge"]} mm (ΔAIC=+{payload["f5"]["daic"]})</span>
  <div class="grid"><svg id="s-f5-a" class="plot" viewBox="0 0 540 270"></svg><svg id="s-f5-b" class="plot" viewBox="0 0 500 270"></svg></div>
</div></section>
</main>
<script>
const D={js};
const el=(t,a={{}},tx='')=>{{const n=document.createElementNS('http://www.w3.org/2000/svg',t);for(const[k,v]of Object.entries(a))n.setAttribute(k,v);if(tx)n.textContent=tx;return n;}};
const clr=s=>{{while(s.firstChild)s.removeChild(s.firstChild);}};
const lin=(x,a,b,p,q)=>p+(x-a)/(b-a||1)*(q-p);
function axes(s,W,H,m,ti,xl,yl){{clr(s);s.appendChild(el('line',{{x1:m.l,y1:H-m.b,x2:W-m.r,y2:H-m.b,stroke:'#94a3b8'}}));s.appendChild(el('line',{{x1:m.l,y1:m.t,x2:m.l,y2:H-m.b,stroke:'#94a3b8'}}));s.appendChild(el('text',{{x:W/2,y:16,'text-anchor':'middle','font-size':12,'font-weight':700,fill:'#14213d'}},ti));s.appendChild(el('text',{{x:(m.l+W-m.r)/2,y:H-6,'text-anchor':'middle','font-size':10,fill:'#475569'}},xl));s.appendChild(el('text',{{x:14,y:(m.t+H-m.b)/2,'text-anchor':'middle','font-size':10,fill:'#475569',transform:`rotate(-90 14 ${{(m.t+H-m.b)/2}})`}},yl));}}
function poly(s,xs,ys,x0,x1,y0,y1,W,H,m,c,w=2.2,da=''){{const pts=xs.map((x,i)=>`${{lin(x,x0,x1,m.l,W-m.r).toFixed(1)}},${{lin(ys[i],y0,y1,H-m.b,m.t).toFixed(1)}}`).join(' ');const a={{points:pts,fill:'none',stroke:c,'stroke-width':w}};if(da)a['stroke-dasharray']=da;s.appendChild(el('polyline',a));}}
function bars(s,lbl,val,ymax,cols,ti,yl,suf=''){{const W=500,H=270,m={{l:52,r:16,t:30,b:46}};axes(s,W,H,m,ti,'',yl);const bw=(W-m.l-m.r)/lbl.length*0.6,st=(W-m.l-m.r)/lbl.length;val.forEach((v,i)=>{{const x=m.l+i*st+(st-bw)/2,y=lin(Math.max(0,v),0,ymax,H-m.b,m.t),h=H-m.b-y;s.appendChild(el('rect',{{x,y,width:bw,height:h,rx:4,fill:cols[i%cols.length]}}));s.appendChild(el('text',{{x:x+bw/2,y:y-4,'text-anchor':'middle','font-size':9,'font-weight':700}},v.toFixed(1)+suf));s.appendChild(el('text',{{x:x+bw/2,y:H-m.b+14,'text-anchor':'middle','font-size':8.2,fill:'#475569'}},lbl[i]));}});}}

function drawF1(){{
  const td=+document.getElementById('f1-td').value;
  document.getElementById('f1-td-lbl').textContent=td.toFixed(1)+' yr';
  const alpha=Math.log(2)/td;
  document.getElementById('f1-shift').innerHTML=`Implied APOE4/4 shift (OR 14.9): <b>${{(-Math.log(14.9)/alpha).toFixed(1)}} yr</b>`;
  const s=document.getElementById('s-f1-a'),W=540,H=270,m={{l:54,r:18,t:30,b:38}};
  axes(s,W,H,m,'Human Incidence vs SR Senescence & Gompertz','Age (yr)','log10(rate/1000 py)');
  const ly=D.f1.rates.map(Math.log10), gy=D.f1.ages.map(a=>Math.log10(4.0*Math.exp(alpha*(a-67))));
  poly(s,D.f1.ages,gy,65,105,0,3,W,H,m,'#0f766e',2.3);
  poly(s,D.f1.ages,D.f1.sr.map(Math.log10),65,105,0,3,W,H,m,'#4338ca',2,'5,3');
  D.f1.ages.forEach((a,i)=>s.appendChild(el('circle',{{cx:lin(a,65,105,m.l,W-m.r),cy:lin(ly[i],0,3,H-m.b,m.t),r:5,fill:'#14213d'}})));
  bars(document.getElementById('s-f1-b'),['Kramers','SR SDE','PWV⁴','mtDNA','PWV²'],
    [D.f1.clocks.Clock1_lysosomal_Kramers,D.f1.clocks.Clock2_SR_senescence_SDE,D.f1.clocks.Clock4b_arterial_PWV_quartic,D.f1.clocks.Clock3a_mtDNA_neutral_drift,D.f1.clocks.Clock4a_arterial_PWV_quadratic],
    1.2,['#0f766e','#4338ca','#d97706','#b91c1c','#b91c1c'],'Aging Clock Log-RMSE (lower = better)','RMSE');
}}
function drawF2(){{
  const ks=['APOE4_1GS9_WT','APOE3_1NFN_WT','APOE2_1NFO_WT','APOE3_distal_charge_ctrl','APOE3ch_R136S_1NFN','APOE2ch_R136S_1NFO'];
  bars(document.getElementById('s-f2-a'),['E4','E3','E2','Dist−1','E3ch','E2ch'],ks.map(k=>D.f2.elec[k]),1.55,['#b91c1c','#14213d','#0f766e','#94a3b8','#4338ca','#15803d'],'Real 3D HSPG Patch Potential (kBT/e)','kBT/e');
  let h='<table><tr><th>FDA Generic</th><th>MPO</th><th>TPSA</th><th>BBB</th><th>Score</th></tr>';
  D.f2.drugs.forEach(r=>h+=`<tr><td>${{r.name}}</td><td>${{r.cns_mpo_4param_proxy.toFixed(1)}}</td><td>${{r.tpsa.toFixed(0)}}</td><td style="color:${{r.bbb_oral_pass?'#166534':'#991b1b'}}">${{r.bbb_oral_pass?'YES':'NO'}}</td><td>${{r.composite_score.toFixed(2)}}</td></tr>`);
  document.getElementById('f2-tbl').innerHTML=h+'</table>';
}}
function drawF3(){{
  const i=+document.getElementById('f3-sel').value;
  const tl=['IgG1','Shuttle','TauBrk','MG/C1q','BBBStb','CSFClr'];
  const s=document.getElementById('s-f3-a'),W=540,H=270,m={{l:52,r:16,t:30,b:44}};
  axes(s,W,H,m,`${{D.f3.subtypes[i].id}} ${{D.f3.subtypes[i].name}} — Predicted Slowing (%)`,'','% Slowing');
  const y0=lin(0,-20,60,H-m.b,m.t); s.appendChild(el('line',{{x1:m.l,y1:y0,x2:W-m.r,y2:y0,stroke:'#64748b'}}));
  D.f3.mat[i].forEach((v,j)=>{{const x=m.l+18+j*76,y=v>=0?lin(v,-20,60,H-m.b,m.t):y0,h=Math.abs(lin(v,-20,60,H-m.b,m.t)-y0);s.appendChild(el('rect',{{x,y,width:52,height:h,rx:4,fill:v<0?'#b91c1c':(v>35?'#0f766e':'#4338ca')}}));s.appendChild(el('text',{{x:x+26,y:v>=0?y-4:y+h+11,'text-anchor':'middle','font-size':9,'font-weight':700}},v+'%'));s.appendChild(el('text',{{x:x+26,y:H-m.b+15,'text-anchor':'middle','font-size':8.5,fill:'#475569'}},tl[j]));}});
  bars(document.getElementById('s-f3-b'),tl,D.f3.aria[i],3.5,['#b91c1c','#0f766e','#94a3b8','#d97706','#0f766e','#94a3b8'],'Relative ARIA-E Risk Multiplier','×');
}}
function drawF4(){{
  const top=D.f4.neurons.slice(0,5);
  bars(document.getElementById('s-f4-a'),top.map(n=>n.name.split(' ')[0]),top.map(n=>n.fragility_rel_L23),30,['#b91c1c','#b91c1c','#d97706','#4338ca','#0f766e'],'Top Fragile Human Neurons (vs L2/3)','×');
  const d1=D.f4.day1;
  bars(document.getElementById('s-f4-b'),['Depleted','Aβ+ Astro','Aβ+ NoAst','Aβ+ All'],[100*d1.day1_loss_depleted_churn,100*d1.astrocyte_rescue_in_abeta_pos.loss_with_astro,100*d1.astrocyte_rescue_in_abeta_pos.loss_without_astro,100*d1.day1_loss_abeta_pos],48,['#94a3b8','#0f766e','#b91c1c','#d97706'],'Real Edinburgh Day-1 Spine Loss (%)','%','%');
}}
function drawF5(){{
  const s=document.getElementById('s-f5-a'),W=540,H=270,m={{l:50,r:18,t:30,b:38}};
  axes(s,W,H,m,'Real 68-Region Connectome Cliffs','Fraction Removed (f)','Efficiency E/E0');
  poly(s,D.f5.fracs,D.f5.rand,0,1,0,1.05,W,H,m,'#0f766e',2.2);
  poly(s,D.f5.fracs,D.f5.tau,0,1,0,1.05,W,H,m,'#d97706',2.2);
  poly(s,D.f5.fracs,D.f5.hub,0,1,0,1.05,W,H,m,'#4338ca',2.2,'5,3');
  poly(s,D.f5.cascF,D.f5.cascE,0,1,0,1.05,W,H,m,'#b91c1c',2.4);
  const s2=document.getElementById('s-f5-b'),W2=500,H2=270,m2={{l:50,r:18,t:30,b:38}};
  axes(s2,W2,H2,m2,'Critical Slowing-Down AR(1) Flicker','Fraction Removed (f)','Metric');
  poly(s2,D.f5.fracs,D.f5.tau,0,1,0,1.05,W2,H2,m2,'#14213d',2.2);
  poly(s2,D.f5.fracs,D.f5.ar1,0,1,0,1.05,W2,H2,m2,'#b91c1c',2.2,'5,3');
}}
document.querySelectorAll('#tabs button').forEach(b=>b.onclick=()=>{{document.querySelectorAll('#tabs button').forEach(x=>x.classList.remove('active'));document.querySelectorAll('.panel').forEach(p=>p.classList.remove('active'));b.classList.add('active');document.getElementById('tab-'+b.dataset.tab).classList.add('active');}});
document.getElementById('f1-td').oninput=drawF1; document.getElementById('f3-sel').onchange=drawF3;
drawF1(); drawF2(); drawF3(); drawF4(); drawF5();
</script></body></html>"""
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(html)
    print(f"Built {OUT} ({OUT.stat().st_size:,} bytes)")
    return OUT


if __name__ == "__main__":
    run()
