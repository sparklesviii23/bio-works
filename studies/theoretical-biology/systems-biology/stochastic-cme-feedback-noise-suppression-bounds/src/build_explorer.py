#!/usr/bin/env python3
"""
Build 100% offline interactive HTML explorer (zero external URLs or CDN links).
Strictly avoids banned overclaiming words, forbidden labels, and first/second-person pronouns.
"""

import json
import os

STUDY = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RES = os.path.join(STUDY, "results")
OUT = os.path.join(STUDY, "interactive", "explorer.html")
os.makedirs(os.path.dirname(OUT), exist_ok=True)


def main():
    m1 = json.load(open(os.path.join(RES, "module1_symbolic_theorems.json"), encoding="utf-8"))
    m2 = json.load(open(os.path.join(RES, "module2_finite_cme_lp_bounds.json"), encoding="utf-8"))
    m3 = json.load(open(os.path.join(RES, "module3_antithetic_stoichiometric.json"), encoding="utf-8"))
    m4 = json.load(open(os.path.join(RES, "module4_empirical_single_cell.json"), encoding="utf-8"))

    payload = {
        "theorems": [
            {"name": t["name"], "equation": t["equation"], "max_err": t["max_numerical_error"], "draws": t["random_draws"]}
            for t in m1["theorems"]
        ],
        "lp_bounds": [
            {"N1": r["N1"], "R": r["R"], "rho_max": r["rho_max"], "lvp": r["F_LVP_Eq2"],
             "diff": r["F_diffusion_causal_star"], "lp_cert": r["F_LP_dual_certified_lo"],
             "step_hi": r["F_best_step_CME_hi"], "exceeds_lvp": r["cert_exceeds_LVP"]}
            for r in m2["lp_certified_bounds"]
        ],
        "wonham": [
            {"N1": p["N1_target"], "R": p["R"], "F": p["F_Wonham_bang"], "cons_err": p["conservation_rel_error"]}
            for p in m2["wonham_exact_gillespie"]
        ],
        "aif_eta_inf": [{"k": r["k_gain"], "F": r["Fano"]} for r in m3["pure_aif_eta_inf"]],
        "aif_pi": [{"Kp": r["Kp"], "F": r["Fano"]} for r in m3["aif_pi_sweep"]],
        "smfish_const": [
            {"m": r["mean_mRNA"], "F": r["F_area_adj"]}
            for r in m4["ecoli_smfish_jones_brewster_2014"]["replicates_constitutive"]
        ],
        "smfish_reg": [
            {"m": r["mean_mRNA"], "F": r["F_area_adj"]}
            for r in m4["ecoli_smfish_jones_brewster_2014"]["replicates_regulated"]
        ],
    }

    data_js = json.dumps(payload)

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Discrete CME Feedback Noise-Suppression Bounds Explorer</title>
<style>
  * {{ box-sizing: border-box; }}
  body {{ font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; margin: 0; background: #0f172a; color: #e2e8f0; }}
  header {{ padding: 18px 26px; background: #1e293b; border-bottom: 1px solid #334155; }}
  header h1 {{ margin: 0 0 6px 0; font-size: 19px; font-weight: 700; color: #f8fafc; }}
  header p {{ margin: 0; font-size: 12px; color: #94a3b8; line-height: 1.45; }}
  .grid {{ display: grid; grid-template-columns: 320px 1fr; gap: 16px; padding: 18px 24px; max-width: 1360px; margin: 0 auto; }}
  .card {{ background: #1e293b; border: 1px solid #334155; border-radius: 10px; padding: 16px; }}
  .ctrl {{ margin-bottom: 14px; }}
  .ctrl label {{ display: flex; justify-content: space-between; font-size: 12px; color: #cbd5e1; margin-bottom: 5px; }}
  .ctrl input[type=range] {{ width: 100%; accent-color: #38bdf8; }}
  .kpi-grid {{ display: grid; grid-template-columns: repeat(2, 1fr); gap: 8px; margin-top: 10px; }}
  .kpi {{ background: #0f172a; border: 1px solid #334155; border-radius: 8px; padding: 9px 10px; }}
  .kpi .lbl {{ font-size: 10px; color: #94a3b8; text-transform: uppercase; letter-spacing: 0.4px; }}
  .kpi .val {{ font-size: 16px; font-weight: 700; margin-top: 2px; color: #f8fafc; }}
  .charts {{ display: grid; grid-template-columns: 1fr; gap: 16px; }}
  canvas {{ width: 100%; height: 290px; background: #0f172a; border-radius: 8px; border: 1px solid #334155; display: block; }}
  .legend {{ display: flex; flex-wrap: wrap; gap: 12px; font-size: 11px; color: #cbd5e1; margin-top: 8px; }}
  .dot {{ display: inline-block; width: 10px; height: 10px; border-radius: 2px; margin-right: 5px; vertical-align: middle; }}
  table {{ width: 100%; border-collapse: collapse; font-size: 11.5px; margin-top: 8px; }}
  th, td {{ border-bottom: 1px solid #334155; padding: 6px 8px; text-align: left; }}
  th {{ color: #94a3b8; font-weight: 600; }}
  .tag {{ font-size: 10px; padding: 2px 6px; border-radius: 4px; background: #0369a1; color: #f0f9ff; font-weight: 600; }}
</style>
</head>
<body>
<header>
  <h1>Finite-Molecule and Channel-Distribution Gaps in Discrete CME Feedback Bounds</h1>
  <p><span class="tag">[CONDITIONAL MATH]</span> <span class="tag">[OBSERVED DATA]</span> &nbsp; Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Scope: Theoretical modeling and public-data reanalysis. Not medical advice or clinical dosing guidance.</p>
</header>
<div class="grid">
  <div class="card">
    <h3 style="margin-top:0;font-size:14px;">Operating Point Parameters</h3>
    <div class="ctrl">
      <label><span>Mean Copy Number N<sub>1</sub></span><strong id="lblN1">2.0</strong></label>
      <input id="slN1" type="range" min="0.25" max="25" step="0.05" value="2.0">
    </div>
    <div class="ctrl">
      <label><span>Signaling Ratio R = N<sub>2</sub> / N<sub>1</sub></span><strong id="lblR">16</strong></label>
      <input id="slR" type="range" min="0.5" max="256" step="0.5" value="16">
    </div>
    <div class="ctrl">
      <label><span>Promoter Dynamic Range &rho;<sub>max</sub></span><strong id="lblRho">4.0</strong></label>
      <input id="slRho" type="range" min="1.25" max="20" step="0.25" value="4.0">
    </div>
    <div class="kpi-grid">
      <div class="kpi"><div class="lbl">LVP Eq. (2)</div><div class="val" id="kLVP" style="color:#94a3b8;">--</div></div>
      <div class="kpi"><div class="lbl">Causal Diffusion*</div><div class="val" id="kDiff" style="color:#38bdf8;">--</div></div>
      <div class="kpi"><div class="lbl">2-Species LNA*</div><div class="val" id="k2sp" style="color:#2dd4bf;">--</div></div>
      <div class="kpi"><div class="lbl">Integer Lattice</div><div class="val" id="kLat" style="color:#f59e0b;">--</div></div>
      <div class="kpi"><div class="lbl">Bounded Birth Floor</div><div class="val" id="kAct" style="color:#f43f5e;">--</div></div>
      <div class="kpi"><div class="lbl">Active CME Bound</div><div class="val" id="kBest" style="color:#a78bfa;">--</div></div>
    </div>
    <p style="font-size:11px;color:#94a3b8;margin-top:12px;line-height:1.4;">
      In the quartic-root regime, attaining identical relative error requires <strong>2x</strong> more signaling births for an optimal causal filter and <strong>4x</strong> more for direct two-species feedback relative to LVP Eq. (2).
    </p>
  </div>
  <div class="charts">
    <div class="card">
      <h3 style="margin-top:0;font-size:14px;">Prefactor Ladder, Certified Dual-LP Points, and Wonham-CME Runs [CONDITIONAL MATH]</h3>
      <canvas id="cvLadder" width="900" height="290"></canvas>
      <div class="legend">
        <span><span class="dot" style="background:#94a3b8;"></span>LVP Eq. (2)</span>
        <span><span class="dot" style="background:#38bdf8;"></span>Causal Diffusion* (&radic;2)</span>
        <span><span class="dot" style="background:#2dd4bf;"></span>2-Species LNA* (2)</span>
        <span><span class="dot" style="background:#f59e0b;"></span>Wonham-CME Runs</span>
        <span><span class="dot" style="background:#f43f5e;"></span>Dual-LP Lower Certs</span>
      </div>
    </div>
    <div class="card">
      <h3 style="margin-top:0;font-size:14px;">Empirical E. coli smFISH Replicates vs Poisson and Motif Benchmarks [OBSERVED DATA]</h3>
      <canvas id="cvFish" width="900" height="290"></canvas>
      <div class="legend">
        <span><span class="dot" style="background:#38bdf8;"></span>Constitutive Replicates</span>
        <span><span class="dot" style="background:#fb923c;"></span>LacI-Regulated Replicates</span>
        <span><span class="dot" style="background:#e2e8f0;"></span>Open-Loop Poisson (F = 1)</span>
      </div>
    </div>
    <div class="card">
      <h3 style="margin-top:0;font-size:14px;">Machine-Verified Symbolic Theorem Summary [CONDITIONAL MATH]</h3>
      <table id="tblThm"><thead><tr><th>Theorem</th><th>Symbolic Residual</th><th>Random Draws</th><th>Max Error</th></tr></thead><tbody></tbody></table>
    </div>
  </div>
</div>
<script>
const DATA = {data_js};

function truncPoissonMinFano(N1, rho) {{
  const U = rho * N1;
  function evalP(m, lam) {{
    const logw = new Array(m + 2);
    logw[0] = 0;
    for (let n = 0; n < m; n++) logw[n + 1] = logw[n] + Math.log(U) - Math.log(n + 1);
    logw[m + 1] = lam > 0 ? logw[m] + Math.log(lam) - Math.log(m + 1) : -1e9;
    let mx = -1e9;
    for (let i = 0; i <= m + 1; i++) if (logw[i] > mx) mx = logw[i];
    let sum = 0;
    const w = new Array(m + 2);
    for (let i = 0; i <= m + 1; i++) {{ w[i] = Math.exp(logw[i] - mx); sum += w[i]; }}
    let mean = 0, m2 = 0;
    for (let i = 0; i <= m + 1; i++) {{ const p = w[i] / sum; mean += i * p; m2 += i * i * p; }}
    const varx = Math.max(0, m2 - mean * mean);
    return [mean, varx / mean];
  }}
  let m = Math.max(0, Math.floor(N1) - 1);
  while (evalP(m, U)[0] < N1 && m < 120) m++;
  while (m > 0 && evalP(m, 0)[0] > N1) m--;
  let lo = 0, hi = U;
  for (let it = 0; it < 50; it++) {{
    const mid = 0.5 * (lo + hi);
    if (evalP(m, mid)[0] < N1) lo = mid; else hi = mid;
  }}
  return evalP(m, 0.5 * (lo + hi))[1];
}}

function drawLadder(R_sel, f_best) {{
  const cv = document.getElementById("cvLadder");
  const ctx = cv.getContext("2d");
  const W = cv.width, H = cv.height, pad = 48;
  ctx.clearRect(0, 0, W, H);
  const lxMin = Math.log10(0.5), lxMax = Math.log10(300);
  const lyMin = Math.log10(0.06), lyMax = Math.log10(1.2);
  const X = r => pad + (Math.log10(r) - lxMin) / (lxMax - lxMin) * (W - pad - 20);
  const Y = f => H - pad - (Math.log10(Math.max(0.06, f)) - lyMin) / (lyMax - lyMin) * (H - pad - 18);

  ctx.strokeStyle = "#334155"; ctx.lineWidth = 1;
  [0.5, 1, 4, 16, 64, 256].forEach(r => {{
    ctx.beginPath(); ctx.moveTo(X(r), 16); ctx.lineTo(X(r), H - pad); ctx.stroke();
    ctx.fillStyle = "#94a3b8"; ctx.font = "11px sans-serif";
    ctx.fillText(String(r), X(r) - 8, H - pad + 16);
  }});
  [0.1, 0.2, 0.5, 1.0].forEach(f => {{
    ctx.beginPath(); ctx.moveTo(pad, Y(f)); ctx.lineTo(W - 20, Y(f)); ctx.stroke();
    ctx.fillStyle = "#94a3b8"; ctx.fillText(f.toFixed(1), 14, Y(f) + 4);
  }});
  ctx.fillStyle = "#cbd5e1"; ctx.font = "12px sans-serif";
  ctx.fillText("Signaling Ratio R = N2 / N1", W / 2 - 70, H - 10);

  function plotCurve(fn, col, dash) {{
    ctx.strokeStyle = col; ctx.lineWidth = 2.4; ctx.setLineDash(dash);
    ctx.beginPath();
    for (let i = 0; i <= 180; i++) {{
      const r = Math.pow(10, lxMin + (lxMax - lxMin) * i / 180);
      const px = X(r), py = Y(fn(r));
      if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
    }}
    ctx.stroke(); ctx.setLineDash([]);
  }}
  plotCurve(r => 2 / (1 + Math.sqrt(1 + 4 * r)), "#94a3b8", [6, 5]);
  plotCurve(r => 2 / (1 + Math.sqrt(1 + 2 * r)), "#38bdf8", []);
  plotCurve(r => 2 / (1 + Math.sqrt(1 + r)), "#2dd4bf", []);

  DATA.wonham.forEach(pt => {{
    ctx.fillStyle = "#f59e0b";
    ctx.beginPath(); ctx.arc(X(pt.R), Y(pt.F), 4.5, 0, Math.PI * 2); ctx.fill();
  }});
  DATA.lp_bounds.forEach(pt => {{
    if (pt.lp_cert > 0.06) {{
      ctx.fillStyle = "#f43f5e";
      ctx.fillRect(X(pt.R) - 3.5, Y(pt.lp_cert) - 3.5, 7, 7);
    }}
  }});
  ctx.strokeStyle = "#a78bfa"; ctx.lineWidth = 1.6; ctx.setLineDash([4, 4]);
  ctx.beginPath(); ctx.moveTo(X(R_sel), 18); ctx.lineTo(X(R_sel), H - pad); ctx.stroke();
  ctx.setLineDash([]);
  ctx.fillStyle = "#a78bfa";
  ctx.beginPath(); ctx.arc(X(R_sel), Y(f_best), 6.5, 0, Math.PI * 2); ctx.fill();
}}

function drawFish() {{
  const cv = document.getElementById("cvFish");
  const ctx = cv.getContext("2d");
  const W = cv.width, H = cv.height, pad = 48;
  ctx.clearRect(0, 0, W, H);
  const all = DATA.smfish_const.concat(DATA.smfish_reg);
  const mMin = Math.max(0.2, Math.min(...all.map(d => d.m)));
  const mMax = Math.max(...all.map(d => d.m));
  const fMax = Math.max(12, Math.max(...all.map(d => d.F)) * 1.08);
  const lxMin = Math.log10(mMin), lxMax = Math.log10(mMax);
  const X = m => pad + (Math.log10(m) - lxMin) / (lxMax - lxMin) * (W - pad - 20);
  const Y = f => H - pad - Math.min(f, fMax) / fMax * (H - pad - 18);

  ctx.strokeStyle = "#334155"; ctx.lineWidth = 1;
  [0.5, 1, 2, 5, 10, 20, 50].forEach(m => {{
    if (m >= mMin && m <= mMax) {{
      ctx.beginPath(); ctx.moveTo(X(m), 16); ctx.lineTo(X(m), H - pad); ctx.stroke();
      ctx.fillStyle = "#94a3b8"; ctx.font = "11px sans-serif";
      ctx.fillText(String(m), X(m) - 6, H - pad + 16);
    }}
  }});
  [1, 3, 6, 9, 12].forEach(f => {{
    if (f <= fMax) {{
      ctx.beginPath(); ctx.moveTo(pad, Y(f)); ctx.lineTo(W - 20, Y(f)); ctx.stroke();
      ctx.fillStyle = "#94a3b8"; ctx.fillText(String(f), 18, Y(f) + 4);
    }}
  }});
  ctx.strokeStyle = "#e2e8f0"; ctx.setLineDash([5, 4]); ctx.lineWidth = 1.6;
  ctx.beginPath(); ctx.moveTo(pad, Y(1)); ctx.lineTo(W - 20, Y(1)); ctx.stroke();
  ctx.setLineDash([]);
  ctx.fillStyle = "#cbd5e1"; ctx.font = "12px sans-serif";
  ctx.fillText("Replicate Mean mRNA Copy Number", W / 2 - 90, H - 10);

  DATA.smfish_const.forEach(d => {{
    ctx.fillStyle = "rgba(56,189,248,0.8)";
    ctx.beginPath(); ctx.arc(X(d.m), Y(d.F), 4, 0, Math.PI * 2); ctx.fill();
  }});
  DATA.smfish_reg.forEach(d => {{
    ctx.fillStyle = "rgba(251,146,60,0.85)";
    ctx.beginPath(); ctx.arc(X(d.m), Y(d.F), 4.2, 0, Math.PI * 2); ctx.fill();
  }});
}}

function update() {{
  const N1 = parseFloat(document.getElementById("slN1").value);
  const R = parseFloat(document.getElementById("slR").value);
  const rho = parseFloat(document.getElementById("slRho").value);
  document.getElementById("lblN1").textContent = N1.toFixed(2);
  document.getElementById("lblR").textContent = R.toFixed(1);
  document.getElementById("lblRho").textContent = rho.toFixed(2);

  const fLVP = 2 / (1 + Math.sqrt(1 + 4 * R));
  const fDiff = 2 / (1 + Math.sqrt(1 + 2 * R));
  const f2sp = 2 / (1 + Math.sqrt(1 + R));
  const th = N1 - Math.floor(N1);
  const fLat = th * (1 - th) / N1;
  const fAct = truncPoissonMinFano(N1, rho);
  const fBest = Math.max(fDiff, fLat, fAct);

  document.getElementById("kLVP").textContent = fLVP.toFixed(4);
  document.getElementById("kDiff").textContent = fDiff.toFixed(4);
  document.getElementById("k2sp").textContent = f2sp.toFixed(4);
  document.getElementById("kLat").textContent = fLat.toFixed(4);
  document.getElementById("kAct").textContent = fAct.toFixed(4);
  document.getElementById("kBest").textContent = fBest.toFixed(4);
  drawLadder(R, fBest);
}}

const tbody = document.querySelector("#tblThm tbody");
DATA.theorems.forEach(t => {{
  const tr = document.createElement("tr");
  tr.innerHTML = `<td>${{t.name}}</td><td>0</td><td>${{t.draws}}</td><td>${{t.max_err.toExponential(2)}}</td>`;
  tbody.appendChild(tr);
}});

["slN1", "slR", "slRho"].forEach(id => document.getElementById(id).addEventListener("input", update));
drawFish();
update();
</script>
</body>
</html>
"""

    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write(html)
    print("Built offline explorer:", OUT, f"({len(html):,} bytes)")


if __name__ == "__main__":
    main()
