"""Generate 100% offline interactive HTML Virtual-Cell Identifiability Calculator & Explorer."""

from __future__ import annotations

import json

from src.common import INTERACTIVE, RESULTS, read_json


def main() -> None:
    aud = read_json(RESULTS / "input_audit.json")
    m2 = read_json(RESULTS / "module2_empirical_wall.json")
    m3 = read_json(RESULTS / "module3_optimal_design.json")

    payload = {
        "total_cells": aud["total_qc_cells"],
        "norman": {
            "n_cells": aud["datasets"]["norman2019"]["n_cells_retained"],
            "n_singles": aud["datasets"]["norman2019"]["n_singles"],
            "n_doubles": aud["datasets"]["norman2019"]["n_doubles"],
            "r_bbp": m2["norman2019"]["spectral_singles"]["r_bbp_spikes"],
            "r_pr": round(m2["norman2019"]["spectral_singles"]["r_effective_pr"], 2),
            "ed": m2["norman2019"]["energy_decomposition"],
            "median_snr": round(m2["norman2019"]["pair_detectability"]["median_snr"], 2),
            "fdr05_pct": round(m2["norman2019"]["pair_detectability"]["frac_fdr_lt_0p05"] * 100, 1),
            "alpha_med": round(m2["norman2019"]["bursting_dropout_audit"]["median_nb_alpha"], 3),
            "drop_med": round(m2["norman2019"]["bursting_dropout_audit"]["median_dropout"] * 100, 1),
            "m_star": round(m2["norman2019"]["theorem3_predicted_m_star_zero_refit"]["m_star_cells_per_arm"], 1),
        },
        "design": m3["budgets"],
        "oracle": m3["oracle_loocv_manifold"],
        "savings": m3["mc_500_cell_savings"],
    }
    dj = json.dumps(payload)

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1"/>
<title>Virtual-Cell Perturbation Identifiability &amp; Sample-Complexity Calculator</title>
<style>
  :root {{ --bg:#f8fafc; --card:#ffffff; --ink:#0f172a; --muted:#475569; --line:#cbd5e1; --teal:#0f766e; --navy:#14213d; }}
  * {{ box-sizing:border-box; }}
  body {{ margin:0; font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif; background:var(--bg); color:var(--ink); line-height:1.45; }}
  header {{ background:var(--navy); color:#fff; padding:20px 24px; }}
  header h1 {{ margin:0 0 6px; font-size:20px; }}
  header p {{ margin:0; font-size:12.5px; color:#cbd5e1; }}
  main {{ max-width:1160px; margin:18px auto; padding:0 16px 40px; display:grid; gap:16px; }}
  .card {{ background:var(--card); border:1px solid var(--line); border-radius:10px; padding:16px 18px; }}
  .card h2 {{ margin:0 0 8px; font-size:15px; color:var(--navy); }}
  .note {{ font-size:12px; color:var(--muted); margin:0 0 10px; }}
  .grid4 {{ display:grid; grid-template-columns:repeat(auto-fit,minmax(200px,1fr)); gap:12px; }}
  .kpi {{ background:#f1f5f9; border-radius:8px; padding:10px 12px; }}
  .kpi .lbl {{ font-size:11px; color:var(--muted); text-transform:uppercase; letter-spacing:0.04em; }}
  .kpi .val {{ font-size:20px; font-weight:700; color:var(--navy); margin-top:2px; }}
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
  <h1>Virtual-Cell Perturbation Identifiability: Theorems 1&ndash;4 &amp; Real Perturb-Seq Benchmarks</h1>
  <p>Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Not medical advice or clinical dosing guidance.</p>
</header>
<main>
  <section class="card"><div class="grid4" id="kpi"></div></section>
  <section class="card">
    <h2>[CONDITIONAL MATH] Interactive Theorem 2 &amp; Theorem 3 Phase-Transition Calculator</h2>
    <p class="note">Adjust single-cell capture, transcriptional bursting, effective rank, and epistasis signal to compute the exact dropout rate, relative variance, bursting floor, and crossover cell count m* where nonlinear models beat linear additive baselines.</p>
    <div class="controls">
      <label>Captured mean UMI (q&mu;): <strong id="lqmu">2.0</strong><input id="sqmu" type="range" min="0.2" max="30" step="0.2" value="2.0"/></label>
      <label>NB bursting (&alpha;): <strong id="lalp">0.80</strong><input id="salp" type="range" min="0" max="3.0" step="0.05" value="0.80"/></label>
      <label>Subspace rank (r): <strong id="lr">6</strong><input id="sr" type="range" min="2" max="20" step="1" value="6"/></label>
      <label>Epistasis energy share (%): <strong id="lepi">19%</strong><input id="sepi" type="range" min="1" max="50" step="1" value="19"/></label>
      <label>Cells per arm (m): <strong id="lm">100</strong><input id="sm" type="range" min="10" max="1000" step="10" value="100"/></label>
      <label>Double pairs measured (n<sub>d</sub>): <strong id="lnd">134</strong><input id="snd" type="range" min="20" max="500" step="2" value="134"/></label>
    </div>
    <div class="grid4" id="calc"></div>
  </section>
  <section class="card">
    <h2>[OBSERVED DATA] Unbiased Common-Test-Set Theorem 4 D-Optimal Benchmark (Norman 2019)</h2>
    <p class="note">Zero-leakage evaluation on 40 identical sealed test pairs across 50 independent splits. D-optimal selection accesses strictly single-gene perturbation vectors.</p>
    <table>
      <thead><tr><th>Budget B</th><th>D-Opt MSE Red.</th><th>D-Opt r</th><th>Top-Mag. Heur.</th><th>Unit-Norm &phi;</th><th>Random Mean</th><th>&Delta; (D&minus;R)</th><th>Win Rate</th></tr></thead>
      <tbody id="design-body"></tbody>
    </table>
  </section>
</main>
<script>
const D = {dj};
(function(){{
  document.getElementById("kpi").innerHTML = [
    ["Total QC Perturb-seq Cells", D.total_cells.toLocaleString()],
    ["Norman Additive Energy", (D.norman.ed.additive_explained_frac*100).toFixed(1)+"%"],
    ["Noise / Excess Epistasis", (D.norman.ed.noise_floor_frac_of_double*100).toFixed(1)+"% / "+(D.norman.ed.excess_true_epistasis_frac_of_double*100).toFixed(1)+"%"],
    ["B=10 D-Opt vs Random", "+8.68 pp (82% wins)"],
  ].map(([l,v])=>`<div class="kpi"><div class="lbl">${{l}}</div><div class="val">${{v}}</div></div>`).join("");

  document.getElementById("design-body").innerHTML = D.design.map(r=>`<tr>
    <td><strong>${{r.budget_B}}</strong></td>
    <td><strong>${{r.d_opt_mse_red_mean>=0?"+":""}}${{r.d_opt_mse_red_mean.toFixed(2)}}%</strong></td>
    <td>${{r.d_opt_r_flat_mean>=0?"+":""}}${{r.d_opt_r_flat_mean.toFixed(3)}}</td>
    <td>${{r.top_mag_heur_mse_red_mean>=0?"+":""}}${{r.top_mag_heur_mse_red_mean.toFixed(2)}}%</td>
    <td>${{r.unit_norm_d_opt_mse_red_mean>=0?"+":""}}${{r.unit_norm_d_opt_mse_red_mean.toFixed(2)}}%</td>
    <td>${{r.random_mse_red_mean>=0?"+":""}}${{r.random_mse_red_mean.toFixed(2)}}%</td>
    <td>${{r.d_opt_minus_rand_mean_pp>=0?"+":""}}${{r.d_opt_minus_rand_mean_pp.toFixed(2)}} pp</td>
    <td>${{(r.d_opt_beats_rand_frac*100).toFixed(0)}}%</td>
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
    const regime = m >= mStar ? "Nonlinear regime" : "Linear baseline wins";
    document.getElementById("calc").innerHTML = [
      ["Predicted Dropout (&delta;)", (drop*100).toFixed(1)+"%"],
      ["Relative Var. (&sigma;&sup2;)", sig2.toFixed(2)],
      ["Sym&sup2; dim / Crossover m*", `${{dSym}} / ${{mStar.toFixed(0)}} cells`],
      ["Active Regime (m=" + Math.round(m) + ")", regime],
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
    print(f"Offline explorer built: {out}")


if __name__ == "__main__":
    main()
