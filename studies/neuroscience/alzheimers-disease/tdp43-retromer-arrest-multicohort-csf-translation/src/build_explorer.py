"""Generate 100% offline interactive HTML explorer (zero external URLs/CDNs, impersonal prose)."""

from __future__ import annotations

import json

from src.common import INTERACTIVE, RESULTS, read_json


def main() -> None:
    m1 = read_json(RESULTS / "module1_frozen_tardbp_regulon.json")
    m2 = read_json(RESULTS / "module2_multicohort_ad_hd.json")
    m3 = read_json(RESULTS / "module3_csf_and_trial_ceiling.json")

    payload = {
        "m1_summary": {
            "tardbp_qc": m1["tardbp_kd_qc_hedges_g"],
            "genes": {
                g: {
                    "group": v["group"],
                    "meta_g": round(v["meta_g_kd_minus_ctrl"], 3),
                    "g252": round(v["g_GSE252892"], 2) if v["g_GSE252892"] is not None else None,
                    "g121": round(v["g_GSE121569"], 2) if v["g_GSE121569"] is not None else None,
                    "g122": round(v["g_GSE122069"], 2) if v["g_GSE122069"] is not None else None,
                }
                for g, v in m1["per_gene_meta"].items()
            },
            "facs": {
                k: {
                    "n_ok": v["n_correct_direction"],
                    "n": v["n_paired_donors"],
                    "p": v["paired_p"],
                    "g": round(v["hedges_g"], 3),
                    "auc": round(v["auc"], 3),
                }
                for k, v in m1["positive_control_gse126542_facs_nuclei"].items()
            },
        },
        "m2_cohorts": {
            cname: {
                "region": c["region"],
                "counts": c["counts"],
                "raw_g": round(c["scores"]["S_core_depleted"]["ad_vs_ctrl_raw"]["hedges_g"], 3),
                "resid_g": round(c["scores"]["S_core_depleted"]["ad_vs_ctrl_resid"]["hedges_g"], 3),
                "p_resid": c["scores"]["S_core_depleted"]["ad_vs_ctrl_resid"]["welch_p"],
                "bg_p": round(c["permutations_S_core_depleted"]["random_bg_perm"]["emp_p"], 3),
                "neu_p": round(c["permutations_S_core_depleted"]["neuron_enriched_bg_perm"]["emp_p"], 3),
                "ad_p95": round(c["scores"]["S_core_depleted"]["ad_frac_gt_ctrl_p95"] * 100, 1),
                "dbic": round(c["scores"]["S_core_depleted"]["gmm_ad_resid"]["delta_bic_2_minus_1"], 1),
                "hd_resid_g": round(c["scores"]["S_core_depleted"]["hd_vs_ctrl_resid"]["hedges_g"], 3)
                if "hd_vs_ctrl_resid" in c["scores"]["S_core_depleted"]
                else None,
                "hd_p95": round(c["scores"]["S_core_depleted"]["hd_frac_gt_ctrl_p95"] * 100, 1)
                if "hd_frac_gt_ctrl_p95" in c["scores"]["S_core_depleted"]
                else None,
            }
            for cname, c in m2["cohorts"].items()
        },
        "dedup": m2["deduplicated_pool_S_core_depleted"],
        "banner": m2["banner_technical_reproducibility"],
        "csf_detect": m3["direct_tdp43_retromer_csf_detectability"],
        "adni": {
            g: {
                "asym": round(v["asym_ad_vs_atneg_std_coef"], 3),
                "sym": round(v["sym_ad_vs_atneg_std_coef"], 3),
                "sym_p": v["sym_ad_vs_atneg_p"],
            }
            for g, v in m3["pmc13846432_adni"]["by_gene"].items()
            if g in ("NPTX2", "VGF", "SCG2", "CHGB", "PCSK1N", "CTSL", "CTSD", "SORT1", "VPS29", "SYT1", "NRGN", "GAP43", "MAPT", "NEFL", "YWHAG")
        },
    }

    data_json = json.dumps(payload)

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1"/>
<title>TDP-43 &amp; Retromer Arrest Across 1,136 Human Donors and CSF MS</title>
<style>
  :root {{ --bg:#f8fafc; --card:#ffffff; --ink:#0f172a; --muted:#475569; --line:#cbd5e1; --teal:#0f766e; --crimson:#b91c1c; --navy:#14213d; --amber:#b45309; }}
  * {{ box-sizing: border-box; }}
  body {{ margin:0; font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif; background:var(--bg); color:var(--ink); line-height:1.45; }}
  header {{ background:var(--navy); color:#fff; padding:20px 24px; }}
  header h1 {{ margin:0 0 6px; font-size:20px; }}
  header p {{ margin:0; font-size:12.5px; color:#cbd5e1; }}
  main {{ max-width:1180px; margin:18px auto; padding:0 16px 40px; display:grid; gap:16px; }}
  .card {{ background:var(--card); border:1px solid var(--line); border-radius:10px; padding:16px 18px; }}
  .card h2 {{ margin:0 0 8px; font-size:15px; color:var(--navy); }}
  .note {{ font-size:12px; color:var(--muted); margin:0 0 10px; }}
  .grid4 {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(210px,1fr)); gap:12px; }}
  .kpi {{ background:#f1f5f9; border-radius:8px; padding:10px 12px; }}
  .kpi .lbl {{ font-size:11px; color:var(--muted); text-transform:uppercase; letter-spacing:0.04em; }}
  .kpi .val {{ font-size:20px; font-weight:700; color:var(--navy); margin-top:2px; }}
  table {{ width:100%; border-collapse:collapse; font-size:12.5px; }}
  th, td {{ padding:6px 8px; border-bottom:1px solid #e2e8f0; text-align:right; }}
  th:first-child, td:first-child {{ text-align:left; }}
  th {{ background:#f1f5f9; color:var(--navy); font-weight:600; }}
  .controls {{ display:flex; flex-wrap:wrap; gap:18px; align-items:center; margin-bottom:10px; font-size:12.5px; }}
  .controls label {{ display:flex; flex-direction:column; gap:4px; min-width:185px; }}
  .bar-row {{ display:grid; grid-template-columns:92px 1fr 78px; gap:8px; align-items:center; margin:4px 0; font-size:12px; }}
  .bar-track {{ position:relative; height:14px; background:#e2e8f0; border-radius:4px; overflow:hidden; }}
  .bar-fill {{ position:absolute; top:0; height:100%; }}
  .tag {{ display:inline-block; font-size:10.5px; padding:2px 6px; border-radius:4px; font-weight:600; background:#e0f2fe; color:#075985; margin-right:6px; }}
  .tag.warn {{ background:#fef3c7; color:#92400e; }}
</style>
</head>
<body>
<header>
  <h1>TDP-43 (LATE) &amp; Retromer (VPS35/VPS29) Arrest: 1,225 Profiles (1,136 Unique Donors) &amp; Living CSF Proteomics</h1>
  <p>Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Not medical advice or clinical dosing guidance.</p>
</header>
<main>
  <section class="card">
    <div class="grid4" id="kpi-grid"></div>
  </section>
  <section class="card">
    <h2><span class="tag">[OBSERVED DATA]</span>Multi-Cohort Holdout: Raw vs Neuron-Residualized S_core_depleted</h2>
    <p class="note">Frozen weights trained strictly on GSE252892, GSE121569, and GSE122069 (zero AD/HD exposure). Pan-neuronal residualization removes RBFOX3, ENO2, MAP2, SNAP25, SYP, age, and sex.</p>
    <table>
      <thead><tr><th>Cohort (Region)</th><th>AD / HD / Ctrl</th><th>Raw g</th><th>Resid g</th><th>Welch p</th><th>Rand-bg p</th><th>Neuron-bg p</th><th>AD &gt; Ctrl p95</th><th>GMM &Delta;BIC</th><th>HD Resid g</th></tr></thead>
      <tbody id="cohort-body"></tbody>
    </table>
  </section>
  <section class="card">
    <h2><span class="tag">[OBSERVED DATA]</span>ADNI Living CSF TMT-MS (n = 1,104, PMC13846432): Asymptomatic vs Symptomatic AD</h2>
    <p class="note">Direct intracellular TDP-43/retromer effectors (VPS35, STMN2, UNC13A, TARDBP) are 0.0&ndash;1.3% detectable in untargeted CSF MS (PMC13071172). Bars show standardized TMT-MS coefficient in symptomatic MCI/AD vs AT&minus; controls.</p>
    <div id="csf-bars"></div>
  </section>
  <section class="card">
    <h2><span class="tag warn">[CONDITIONAL MATH]</span>Interactive Phase 3 Anti-Amyloid Efficacy Ceiling Explorer</h2>
    <p class="note">Algebraic identity: E_obs = rho_pure &times; [1 &minus; pi_TDP &times; (1 &minus; alpha_res)]. Parameters are adjusted independently without calibrating to clinical trial outcomes.</p>
    <div class="controls">
      <label>Occult TDP-43 fraction (&pi;<sub>TDP</sub>): <strong id="lbl-pi">32.5%</strong>
        <input id="sl-pi" type="range" min="0" max="55" step="0.5" value="32.5"/></label>
      <label>Pure A&beta;+tau efficacy (&rho;<sub>pure</sub>): <strong id="lbl-rho">45%</strong>
        <input id="sl-rho" type="range" min="20" max="70" step="1" value="45"/></label>
      <label>Residual response (&alpha;<sub>res</sub>): <strong id="lbl-alpha">15%</strong>
        <input id="sl-alpha" type="range" min="0" max="60" step="1" value="15"/></label>
      <label>Assay Sensitivity (Se): <strong id="lbl-se">75%</strong>
        <input id="sl-se" type="range" min="40" max="98" step="1" value="75"/></label>
      <label>Assay Specificity (Sp): <strong id="lbl-sp">85%</strong>
        <input id="sl-sp" type="range" min="60" max="99" step="1" value="85"/></label>
    </div>
    <div class="grid4" id="sim-out"></div>
  </section>
</main>
<script>
const D = {data_json};
(function(){{
  const kpi = document.getElementById("kpi-grid");
  const cards = [
    ["Deduplicated AD > Ctrl p95", `${{D.dedup.n_ad_gt_ctrl_p95}}/${{D.dedup.n_ad_unique}} (${{(D.dedup.ad_frac_gt_ctrl_p95*100).toFixed(1)}}%)`],
    ["Excess Above 5% Baseline", `${{(D.dedup.excess_above_ctrl_p95*100 >= 0 ? "+" : "") + (D.dedup.excess_above_ctrl_p95*100).toFixed(1)}}%`],
    ["Banner Dup. r_raw / r_resid", `${{D.banner[0].pearson_r_raw.toFixed(2)}} / ${{D.banner[0].pearson_r_resid.toFixed(2)}}`],
    ["Banner p95 Kappa", `${{D.banner[0].cohens_kappa_p95.toFixed(3)}}`],
  ];
  kpi.innerHTML = cards.map(([l,v])=>`<div class="kpi"><div class="lbl">${{l}}</div><div class="val">${{v}}</div></div>`).join("");

  const tb = document.getElementById("cohort-body");
  tb.innerHTML = Object.entries(D.m2_cohorts).map(([k,c])=>`<tr>
    <td><strong>${{k}}</strong> (${{c.region}})</td>
    <td>${{c.counts.AD}} / ${{c.counts.HD}} / ${{c.counts.Ctrl}}</td>
    <td>${{c.raw_g>=0?"+":""}}${{c.raw_g.toFixed(2)}}</td>
    <td><strong>${{c.resid_g>=0?"+":""}}${{c.resid_g.toFixed(2)}}</strong></td>
    <td>${{c.p_resid<0.001?c.p_resid.toExponential(1):c.p_resid.toFixed(3)}}</td>
    <td>${{c.bg_p.toFixed(3)}}</td>
    <td>${{c.neu_p.toFixed(3)}}</td>
    <td>${{c.ad_p95.toFixed(1)}}%</td>
    <td>${{c.dbic>=0?"+":""}}${{c.dbic.toFixed(1)}}</td>
    <td>${{c.hd_resid_g===null?"&mdash;":(c.hd_resid_g>=0?"+":"")+c.hd_resid_g.toFixed(2)+" ("+c.hd_p95.toFixed(1)+"%)"}}</td>
  </tr>`).join("");

  const cb = document.getElementById("csf-bars");
  const keys = ["NPTX2","VGF","SCG2","CHGB","PCSK1N","CTSL","CTSD","SORT1","VPS29","SYT1","NRGN","GAP43","MAPT","NEFL","YWHAG"].filter(k=>D.adni[k]);
  cb.innerHTML = keys.map(g=>{{
    const v = D.adni[g].sym;
    const pct = Math.min(48, Math.abs(v)/0.65*48);
    const left = v>=0 ? 50 : 50 - pct;
    const col = v>=0 ? "#b91c1c" : "#0f766e";
    return `<div class="bar-row"><div><strong>${{g}}</strong></div><div class="bar-track"><div class="bar-fill" style="left:${{left}}%;width:${{pct}}%;background:${{col}}"></div></div><div>${{v>=0?"+":""}}${{v.toFixed(3)}}</div></div>`;
  }}).join("");

  function upd(){{
    const pi = parseFloat(document.getElementById("sl-pi").value)/100;
    const rho = parseFloat(document.getElementById("sl-rho").value)/100;
    const alpha = parseFloat(document.getElementById("sl-alpha").value)/100;
    const se = parseFloat(document.getElementById("sl-se").value)/100;
    const sp = parseFloat(document.getElementById("sl-sp").value)/100;
    document.getElementById("lbl-pi").textContent = (pi*100).toFixed(1)+"%";
    document.getElementById("lbl-rho").textContent = (rho*100).toFixed(0)+"%";
    document.getElementById("lbl-alpha").textContent = (alpha*100).toFixed(0)+"%";
    document.getElementById("lbl-se").textContent = (se*100).toFixed(0)+"%";
    document.getElementById("lbl-sp").textContent = (sp*100).toFixed(0)+"%";
    const eUn = rho * (1 - pi * (1 - alpha));
    const num = pi * (1 - se);
    const piPost = num / Math.max(num + (1 - pi) * sp, 1e-9);
    const eEn = rho * (1 - piPost * (1 - alpha));
    const ss = Math.pow(eUn / Math.max(eEn, 1e-6), 2);
    document.getElementById("sim-out").innerHTML = [
      ["Unscreened E_obs", (eUn*100).toFixed(1)+"%"],
      ["Post-Screen &pi;_TDP", (piPost*100).toFixed(1)+"%"],
      ["Enriched E_obs", (eEn*100).toFixed(1)+"%"],
      ["Sample-Size Ratio", ss.toFixed(2)+"x"],
    ].map(([l,v])=>`<div class="kpi"><div class="lbl">${{l}}</div><div class="val">${{v}}</div></div>`).join("");
  }}
  ["sl-pi","sl-rho","sl-alpha","sl-se","sl-sp"].forEach(id=>document.getElementById(id).addEventListener("input",upd));
  upd();
}})();
</script>
</body>
</html>
"""
    INTERACTIVE.mkdir(parents=True, exist_ok=True)
    out = INTERACTIVE / "explorer.html"
    out.write_text(html, encoding="utf-8")
    print(f"Offline explorer built: {out}")


if __name__ == "__main__":
    main()
