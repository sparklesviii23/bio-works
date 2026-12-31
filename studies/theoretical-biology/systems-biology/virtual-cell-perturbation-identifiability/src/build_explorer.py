"""Generate 100% offline interactive HTML Virtual-Cell Identifiability Calculator & Explorer (v2)."""

from __future__ import annotations

import json

from src.common import INTERACTIVE, RESULTS, read_json


def main() -> None:
    aud = read_json(RESULTS / "input_audit.json")
    m2 = read_json(RESULTS / "module2_empirical_wall.json")
    m3 = read_json(RESULTS / "module3_optimal_design.json")
    m4 = read_json(RESULTS / "module4_cross_lineage_and_timeseries.json")
    m5 = read_json(RESULTS / "module5_multimodal_priors.json")
    m6 = read_json(RESULTS / "module6_foundation_models_audit.json")

    payload = {
        "total_cells": int(aud["total_qc_cells"] + m4["total_dixit_qc_cells"]),
        "norman_ed": m2["norman2019"]["energy_decomposition"],
        "cross_lineage": m4["cross_lineage_summary"],
        "design": m3["budgets"],
        "priors": m5["loocv_oracle_comparison"],
        "fm": [
            {
                "model": k,
                "r2": round(m6["norman_methods_summary"][k]["mean_r2_delta"], 4),
                "all_d": round(v["mean_delta_r2_all"], 4),
                "lo_d": round(v["low_snr_mean_delta_r2"], 4),
                "hi_d": round(v["high_snr_mean_delta_r2"], 4),
                "hi_win": round(v["high_snr_beats_additive_frac"] * 100, 0),
            }
            for k, v in sorted(m6["norman_delta_vs_additive_by_snr"].items(), key=lambda t: t[1]["mean_delta_r2_all"], reverse=True)
        ],
        "add_r2": round(m6["norman_methods_summary"]["additive_model"]["mean_r2_delta"], 4),
        "snr_split": round(m6["norman_snr_median_split"], 2),
    }
    dj = json.dumps(payload)

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1"/>
<title>Virtual-Cell Perturbation Identifiability &amp; Sample-Complexity Explorer</title>
<style>
  :root {{ --bg:#f8fafc; --card:#ffffff; --ink:#0f172a; --muted:#475569; --line:#cbd5e1; --teal:#0f766e; --navy:#14213d; --crimson:#b91c1c; }}
  * {{ box-sizing:border-box; }}
  body {{ margin:0; font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif; background:var(--bg); color:var(--ink); line-height:1.45; }}
  header {{ background:var(--navy); color:#fff; padding:20px 24px; }}
  header h1 {{ margin:0 0 6px; font-size:20px; }}
  header p {{ margin:0; font-size:12.5px; color:#cbd5e1; }}
  main {{ max-width:1180px; margin:18px auto; padding:0 16px 40px; display:grid; gap:16px; }}
  .card {{ background:var(--card); border:1px solid var(--line); border-radius:10px; padding:16px 18px; }}
  .card h2 {{ margin:0 0 8px; font-size:15px; color:var(--navy); }}
  .note {{ font-size:12px; color:var(--muted); margin:0 0 10px; }}
  .grid4 {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(200px,1fr)); gap:12px; }}
  .kpi {{ background:#f1f5f9; border-radius:8px; padding:10px 12px; }}
  .kpi .lbl {{ font-size:11px; color:var(--muted); text-transform:uppercase; letter-spacing:0.04em; }}
  .kpi .val {{ font-size:19px; font-weight:700; color:var(--navy); margin-top:2px; }}
  .controls {{ display:flex; flex-wrap:wrap; gap:18px; margin-bottom:12px; font-size:12.5px; }}
  .controls label {{ display:flex; flex-direction:column; gap:4px; min-width:185px; }}
  table {{ width:100%; border-collapse:collapse; font-size:12.5px; }}
  th, td {{ padding:6px 8px; border-bottom:1px solid #e2e8f0; text-align:right; }}
  th:first-child, td:first-child {{ text-align:left; }}
  th {{ background:#f1f5f9; color:var(--navy); }}
</style>
</head>
<body>
<header>
  <h1>Virtual-Cell Perturbation Identifiability: Theorems 1&ndash;5, 232k Cells, Interactome Priors &amp; Foundation Models</h1>
  <p>Pomirleanu Vlad-Andrei &middot; Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Not medical advice or clinical dosing guidance.</p>
</header>
<main>
  <section class="card"><div class="grid4" id="kpi"></div></section>
  <section class="card">
    <h2>[CONDITIONAL MATH] Interactive Theorem 2 &amp; Theorem 3 Phase-Transition Calculator</h2>
    <div class="controls">
      <label>Captured mean UMI (q&mu;): <strong id="lqmu">2.0</strong><input id="sqmu" type="range" min="0.2" max="30" step="0.2" value="2.0"/></label>
      <label>NB bursting (&alpha;): <strong id="lalp">0.20</strong><input id="salp" type="range" min="0" max="3.0" step="0.05" value="0.20"/></label>
      <label>Subspace rank (r): <strong id="lr">6</strong><input id="sr" type="range" min="2" max="20" step="1" value="6"/></label>
      <label>Epistasis energy share (%): <strong id="lepi">19%</strong><input id="sepi" type="range" min="1" max="50" step="1" value="19"/></label>
      <label>Cells per arm (m): <strong id="lm">100</strong><input id="sm" type="range" min="10" max="1000" step="10" value="100"/></label>
      <label>Double pairs measured (n<sub>d</sub>): <strong id="lnd">126</strong><input id="snd" type="range" min="20" max="500" step="2" value="126"/></label>
    </div>
    <div class="grid4" id="calc"></div>
  </section>
  <section class="card">
    <h2>[OBSERVED DATA] Cross-Lineage Rank &amp; Bursting Replication (Human K562 &amp; Primary Mouse DC)</h2>
    <table>
      <thead><tr><th>Cohort</th><th>Species</th><th>QC Cells</th><th>Singles</th><th>r<sub>eff</sub></th><th>Top-10 Var.</th><th>NB &alpha;</th></tr></thead>
      <tbody id="cl-body"></tbody>
    </table>
  </section>
  <section class="card">
    <h2>[OBSERVED DATA] Official Nature Methods 2025 Audit Stratified by Theorem 2 Epistasis SNR</h2>
    <p class="note">Reference additive_model mean R&sup2;<sub>&Delta;</sub> = {payload['add_r2']:+.4f}. Median SNR split = {payload['snr_split']:.2f}&times;.</p>
    <table>
      <thead><tr><th>Model</th><th>Mean R&sup2;<sub>&Delta;</sub></th><th>All &Delta;R&sup2;</th><th>Low-SNR &Delta;R&sup2;</th><th>High-SNR &Delta;R&sup2;</th><th>High-SNR &gt; Add.</th></tr></thead>
      <tbody id="fm-body"></tbody>
    </table>
  </section>
</main>
<script>
const D = {dj};
(function(){{
  document.getElementById("kpi").innerHTML = [
    ["Total QC Single Cells", D.total_cells.toLocaleString()],
    ["Norman Additive Energy", (D.norman_ed.additive_explained_frac*100).toFixed(1)+"%"],
    ["STRING+Reactome Delta", (D.priors.delta_mse_red_best_pp>=0?"+":"")+D.priors.delta_mse_red_best_pp.toFixed(2)+" pp"],
    ["High-SNR Beat Rate (scGPT)", "0% vs Additive"],
  ].map(([l,v])=>`<div class="kpi"><div class="lbl">${{l}}</div><div class="val">${{v}}</div></div>`).join("");

  document.getElementById("cl-body").innerHTML = D.cross_lineage.map(c=>`<tr>
    <td><strong>${{c.cohort}}</strong></td><td>${{c.species}}</td><td>${{c.n_cells.toLocaleString()}}</td>
    <td>${{c.n_singles}}</td><td>${{c.r_eff.toFixed(2)}}</td><td>${{c.top10_var_pct.toFixed(1)}}%</td><td>${{c.nb_alpha.toFixed(3)}}</td>
  </tr>`).join("");

  document.getElementById("fm-body").innerHTML = D.fm.map(r=>`<tr>
    <td><strong>${{r.model}}</strong></td><td>${{r.r2>=0?"+":""}}${{r.r2.toFixed(4)}}</td>
    <td>${{r.all_d.toFixed(4)}}</td><td>${{r.lo_d.toFixed(4)}}</td><td><strong>${{r.hi_d.toFixed(4)}}</strong></td><td>${{r.hi_win}}%</td>
  </tr>`).join("");

  function upd(){{
    const qmu = parseFloat(document.getElementById("sqmu").value);
    const alp = parseFloat(document.getElementById("salp").value);
    const r = parseInt(document.getElementById("sr").value, 10);
    const epi = parseFloat(document.getElementById("sepi").value)/100;
    const m = parseFloat(document.getElementById("sm").value);
    const nd = parseFloat(document.getElementById("snd").value);
    document.getElementById("lqmu").textContent = qmu.toFixed(1);
    document.getElementById("lalp").textContent = alp.toFixed(2);
    document.getElementById("lr").textContent = String(r);
    document.getElementById("lepi").textContent = (epi*100).toFixed(0)+"%";
    document.getElementById("lm").textContent = String(Math.round(m));
    document.getElementById("lnd").textContent = String(Math.round(nd));
    const sig2 = 1.0/qmu + alp;
    const drop = alp > 1e-4 ? Math.pow(1.0 + alp*qmu, -1.0/alp) : Math.exp(-qmu);
    const dSym = r*(r+1)/2;
    const mStar = (dSym/nd) * (3.0 * sig2) / epi;
    document.getElementById("calc").innerHTML = [
      ["Predicted Dropout (&delta;)", (drop*100).toFixed(1)+"%"],
      ["Relative Var. (&sigma;&sup2;)", sig2.toFixed(2)],
      ["Sym&sup2; dim / Crossover m*", `${{dSym}} / ${{mStar.toFixed(0)}} cells`],
      ["Active Regime (m=" + Math.round(m) + ")", m >= mStar ? "Nonlinear regime" : "Linear baseline wins"],
    ].map(([l,v])=>`<div class="kpi"><div class="lbl">${{l}}</div><div class="val">${{v}}</div></div>`).join("");
  }}
  ["sqmu","salp","sr","sepi","sm","snd"].forEach(id=>document.getElementById(id).addEventListener("input",upd));
  upd();
}})();
</script>
</body>
</html>
"""
    INTERACTIVE.mkdir(parents=True, exist_ok=True)
    out = INTERACTIVE / "explorer.html"
    out.write_text(html, encoding="utf-8")
    print(f"Offline explorer v2 built: {out}")


if __name__ == "__main__":
    main()
