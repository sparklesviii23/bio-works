#!/usr/bin/env python3
"""
Build 100% offline interactive HTML explorer (zero external URLs or CDNs)
for Study #36 v2 (Solid-Tumor Immunometabolism Cold-Wall Bounds).

Author: Pomirleanu Vlad-Andrei
Run with PY_DATA.
Outputs: interactive/explorer.html
"""

import json
import os

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RES_DIR = os.path.join(STUDY_DIR, "results")
OUT_PATH = os.path.join(STUDY_DIR, "interactive", "explorer.html")
os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)


def main():
    m2 = json.load(open(os.path.join(RES_DIR, "module2_geo7_human_ici_cohorts.json"), encoding="utf-8"))
    m3 = json.load(open(os.path.join(RES_DIR, "module3_pdb12_tme_biochemistry_audit.json"), encoding="utf-8"))
    m6 = json.load(open(os.path.join(RES_DIR, "module6_sc_tif_spatial_validation.json"), encoding="utf-8"))
    g91 = next(c for c in m2["cohorts"] if c["cohort"] == "GSE91061")["extra"]["paired_pre_to_on_remodeling"]
    g165 = next(c for c in m2["cohorts"] if c["cohort"] == "GSE165252")["extra"]["paired_pre_to_on_remodeling"]
    pa = m6["part_a_scrna_gse120575"]
    cc = m6["part_b_tif_metabolomics"]["human_ccRCC_eLife_95652"]
    pc = m6["part_c_spatial_gse240531"]

    sc_rows = []
    for k, lbl in [
        ("tex_minus_tpex_mean", "Tex - Tpex score"),
        ("frac_tex_TOXpos_CD39pos", "TOX+CD39+ Tex frac"),
        ("frac_tpex_TCF7pos_CD39neg", "TCF7+CD39- Tpex frac"),
        ("mean_ENTPD1", "ENTPD1 (CD39)"),
        ("mean_LDHA", "LDHA (glycolysis)"),
        ("mean_ADORA2A", "ADORA2A (A2AR)"),
    ]:
        da = pa["donor_level_all_biopsies_NR_vs_R"][k]
        dp = pa["donor_level_pre_biopsies_NR_vs_R"][k]
        do = pa["donor_level_post_biopsies_NR_vs_R"][k]
        sc_rows.append({
            "metric": lbl,
            "all_auc": round(da["auroc"], 3), "all_p": round(da["mannwhitney_p"], 4),
            "pre_auc": round(dp["auroc"], 3), "pre_p": round(dp["mannwhitney_p"], 4),
            "post_auc": round(do["auroc"], 3), "post_p": round(do["mannwhitney_p"], 4),
        })

    sp_rows = []
    for k in ["Stroma_TGFB", "Exhaustion_TOX_TIGIT", "Immune_Tcell_Cytolytic", "Adenosine_CD39_CD73", "Warburg_Glycolysis"]:
        rr = pc["stroma_vs_panck_roi_level"][k]
        rs = pc["stroma_vs_panck_scan_level"][k]
        tt = pc["TIM_margin_vs_TC_core_all_aois"][k]
        sp_rows.append({
            "module": k,
            "roi_auc": round(rr["auroc"], 3), "roi_p": f"{rr['mannwhitney_p']:.2e}",
            "scan_auc": round(rs["auroc"], 3), "scan_p": round(rs["mannwhitney_p"], 4),
            "tim_tc_auc": round(tt["auroc"], 3), "tim_tc_p": round(tt["mannwhitney_p"], 4),
        })

    payload = {
        "cohorts": [
            {
                "id": c["cohort"], "cancer": c["cancer_type"], "n": c["n_samples_scored"],
                "meri": round(c["composite_comparison"]["MERI_frozen_resistance"]["auroc_predict_nonresp"], 3),
                "pd1": round(c["composite_comparison"]["Neg_PD1_PDL1"]["auroc_predict_nonresp"], 3),
                "cyto": round(c["composite_comparison"]["Neg_Tpex_Cytolytic"]["auroc_predict_nonresp"], 3),
                "rho": round(c["IDO1_vs_IFNG_inducible_feedback"]["spearman_rho"], 2),
                "tdo": round(c["TDO2_parallel_bypass_fraction"]["median_TDO2_fraction"], 2),
            }
            for c in m2["cohorts"]
        ],
        "sc": sc_rows,
        "tif": [
            {
                "met": r["metabolite"], "unit": r["unit"],
                "tif": round(r["tif_median"], 2), "pla": round(r["plasma_median"], 2),
                "ratio": round(r["tif_over_plasma_ratio"], 2),
            }
            for r in cc["metabolites"]
        ],
        "spatial": sp_rows,
        "paired91": g91,
        "paired165": g165,
        "pdbs": [
            {"pdb": r["pdb_id"], "tgt": r["target"], "lbl": r["label"], "meth": r["method"], "res": r["resolution_A"], "mut": r["engineered_mutations_annotated"]}
            for r in m3["records"]
        ],
    }
    data_json = json.dumps(payload, separators=(",", ":"), allow_nan=False)

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Solid-Tumor Immunometabolism Cold-Wall Explorer (v2)</title>
<style>
  body {{ font-family: system-ui, -apple-system, sans-serif; margin: 0; background: #f4f6f9; color: #1f2933; }}
  header {{ background: #154360; color: #fff; padding: 16px 26px; }}
  header h1 {{ margin: 0 0 4px; font-size: 19px; }}
  header p {{ margin: 0; font-size: 12px; opacity: 0.92; }}
  main {{ max-width: 1180px; margin: 18px auto; padding: 0 16px 36px; }}
  .grid {{ display: grid; grid-template-columns: repeat(3, 1fr); gap: 14px; margin-bottom: 16px; }}
  .card {{ background: #fff; border-radius: 10px; padding: 14px 16px; box-shadow: 0 2px 8px rgba(0,0,0,0.06); }}
  .card h2 {{ margin: 0 0 8px; font-size: 14px; color: #154360; border-bottom: 1px solid #e1e6eb; padding-bottom: 5px; }}
  label {{ display: flex; justify-content: space-between; font-size: 11.8px; margin: 6px 0 2px; font-weight: 600; }}
  input[type=range] {{ width: 100%; accent-color: #154360; }}
  .metrics {{ display: grid; grid-template-columns: repeat(2, 1fr); gap: 7px; margin-top: 9px; }}
  .mbox {{ background: #ebf5fb; border-radius: 6px; padding: 7px; text-align: center; }}
  .mbox .val {{ font-size: 15px; font-weight: 700; color: #154360; }}
  .mbox .lbl {{ font-size: 10.5px; color: #52606d; }}
  table {{ width: 100%; border-collapse: collapse; font-size: 11.8px; }}
  th, td {{ padding: 6px 8px; border-bottom: 1px solid #e6eaee; text-align: left; }}
  th {{ background: #f0f4f8; font-weight: 600; color: #243b53; }}
  .tabs {{ display: flex; gap: 6px; margin-bottom: 10px; flex-wrap: wrap; }}
  .tab {{ border: 1px solid #bcccdc; background: #fff; border-radius: 6px; padding: 5px 10px; cursor: pointer; font-size: 11.6px; font-weight: 600; }}
  .tab.active {{ background: #154360; color: #fff; border-color: #154360; }}
  footer {{ font-size: 11px; color: #52606d; text-align: center; padding: 10px 16px 22px; }}
</style>
</head>
<body>
<header>
  <h1>Solid-Tumor Immunometabolism &amp; Checkpoint Resistance Explorer (v2)</h1>
  <p>Author: Pomirleanu Vlad-Andrei &nbsp;|&nbsp; Offline interactive companion (zero external requests) &nbsp;|&nbsp; Theoretical modeling and public-data reanalysis, not medical advice.</p>
</header>
<main>
  <div class="grid">
    <div class="card">
      <h2>MCT1 Stall &amp; Human ccRCC TIF Overlay</h2>
      <label><span>Interstitial pH<sub>out</sub></span><span id="l-ph">6.50</span></label>
      <input id="s-ph" type="range" min="6.2" max="7.4" step="0.05" value="6.5">
      <label><span>Extracellular lactate L<sub>out</sub> (mM)</span><span id="l-lo">10.3</span></label>
      <input id="s-lo" type="range" min="1" max="25" step="0.5" value="10.3">
      <label><span>Adenosine [Ado] (&mu;M)</span><span id="l-ad">5.0</span></label>
      <input id="s-ad" type="range" min="0.1" max="20" step="0.1" value="5.0">
      <div class="metrics">
        <div class="mbox"><div class="val" id="m-lc">--</div><div class="lbl">L_crit (mM)</div></div>
        <div class="mbox"><div class="val" id="m-st">--</div><div class="lbl">MCT1 State</div></div>
        <div class="mbox"><div class="val" id="m-as">--</div><div class="lbl">A2AR Suppression</div></div>
        <div class="mbox"><div class="val">10.26 mM</div><div class="lbl">ccRCC TIF median</div></div>
      </div>
    </div>

    <div class="card">
      <h2>ECHO-301 Bypass &amp; TOX Lock</h2>
      <label><span>TDO2 / (IDO1 + TDO2) fraction</span><span id="l-td">0.40</span></label>
      <input id="s-td" type="range" min="0" max="1" step="0.05" value="0.40">
      <label><span>Epacadostat dose ([Inh]/K<sub>i</sub>)</span><span id="l-ep">100</span></label>
      <input id="s-ep" type="range" min="0" max="200" step="5" value="100">
      <label><span>Metabolic TOX-lock &lambda;/&delta;</span><span id="l-tx">2.0</span></label>
      <input id="s-tx" type="range" min="0.2" max="10" step="0.2" value="2.0">
      <div class="metrics">
        <div class="mbox"><div class="val" id="m-rk">--</div><div class="lbl">Residual Kyn</div></div>
        <div class="mbox"><div class="val" id="m-fp">--</div><div class="lbl">Tpex Rescue (%)</div></div>
        <div class="mbox"><div class="val" id="m-fl">--</div><div class="lbl">Bypass Floor</div></div>
        <div class="mbox"><div class="val">7 / 7</div><div class="lbl">IDO1-IFNG Cohorts</div></div>
      </div>
    </div>

    <div class="card">
      <h2>Thm 11/12: Toxicity Cap &amp; Armored CAR-T</h2>
      <label><span>Toxicity cap &tau;<sub>max</sub> / f<sub>norm</sub></span><span id="l-tm">0.40</span></label>
      <input id="s-tm" type="range" min="0.15" max="0.80" step="0.05" value="0.40">
      <label><span>Tumor selectivity &kappa;</span><span id="l-kp">1.0</span></label>
      <input id="s-kp" type="range" min="1.0" max="20.0" step="0.5" value="1.0">
      <label><span>Stroma barrier b<sub>stroma</sub></span><span id="l-bs">0.62</span></label>
      <input id="s-bs" type="range" min="0.0" max="0.85" step="0.02" value="0.62">
      <div class="metrics">
        <div class="mbox"><div class="val" id="m-um">--</div><div class="lbl">Max Tumor Block</div></div>
        <div class="mbox"><div class="val" id="m-eu">--</div><div class="lbl">E_min TOX-locked</div></div>
        <div class="mbox"><div class="val" id="m-ea">--</div><div class="lbl">E_min Armored+Str</div></div>
        <div class="mbox"><div class="val" id="m-fd">--</div><div class="lbl">Dose Reduction</div></div>
      </div>
    </div>
  </div>

  <div class="card">
    <h2>Multi-Modal Empirical Audit Tables [OBSERVED DATA]</h2>
    <div class="tabs">
      <button class="tab active" onclick="showTab('coh', this)">7 GEO Cohorts</button>
      <button class="tab" onclick="showTab('sc', this)">GSE120575 Single-Cell CD8+</button>
      <button class="tab" onclick="showTab('tif', this)">Human ccRCC TIF LC-MS</button>
      <button class="tab" onclick="showTab('sp', this)">GSE240531 Spatial GeoMx</button>
      <button class="tab" onclick="showTab('p91', this)">GSE91061 Paired</button>
      <button class="tab" onclick="showTab('p165', this)">GSE165252 Paired</button>
      <button class="tab" onclick="showTab('pdb', this)">12-PDB Audit</button>
    </div>
    <div id="tbl-wrap"></div>
  </div>
</main>
<footer>Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from stated assumptions; it does not verify that those assumptions hold in living biology.</footer>
<script>
const DATA = {data_json};
function upd() {{
  const ph = parseFloat(document.getElementById('s-ph').value);
  const lo = parseFloat(document.getElementById('s-lo').value);
  const ad = parseFloat(document.getElementById('s-ad').value);
  document.getElementById('l-ph').textContent = ph.toFixed(2);
  document.getElementById('l-lo').textContent = lo.toFixed(1);
  document.getElementById('l-ad').textContent = ad.toFixed(1);
  const lc = 4.0 * Math.pow(10, ph - 7.2);
  document.getElementById('m-lc').textContent = lc.toFixed(2);
  document.getElementById('m-st').textContent = lo > lc ? 'REVERSED' : 'EXPORT';
  document.getElementById('m-st').style.color = lo > lc ? '#B03A2E' : '#148F77';
  const asup = 0.72 * ad / (0.7 + ad);
  document.getElementById('m-as').textContent = (100 * asup).toFixed(1) + '%';

  const td = parseFloat(document.getElementById('s-td').value);
  const ep = parseFloat(document.getElementById('s-ep').value);
  const tx = parseFloat(document.getElementById('s-tx').value);
  document.getElementById('l-td').textContent = td.toFixed(2);
  document.getElementById('l-ep').textContent = ep.toFixed(0);
  document.getElementById('l-tx').textContent = tx.toFixed(1);
  const rflux = (1 - td) / (1 + ep) + td;
  document.getElementById('m-rk').textContent = (100 * rflux).toFixed(1) + '%';
  document.getElementById('m-fl').textContent = (100 * td).toFixed(0) + '%';
  document.getElementById('m-fp').textContent = (100 / (1 + tx)).toFixed(1) + '%';

  const tm = parseFloat(document.getElementById('s-tm').value);
  const kp = parseFloat(document.getElementById('s-kp').value);
  const bs = parseFloat(document.getElementById('s-bs').value);
  document.getElementById('l-tm').textContent = tm.toFixed(2);
  document.getElementById('l-kp').textContent = kp.toFixed(1);
  document.getElementById('l-bs').textContent = bs.toFixed(2);
  const umax = (kp * tm) / (1 + (kp - 1) * tm);
  document.getElementById('m-um').textContent = (100 * umax).toFixed(1) + '%';
  const bnum = 0.085 * 0.9 * 1.18 / 0.65;
  const phiU = (1 - 0.55) * (1 - 0.58) * (1 - bs) * (1 - 0.78) * (1 - 0.45);
  const phiA = (1 - 0.066) * (1 - 0.046) * (1 - bs * 0.25) * (1 - 0.12);
  const eu = bnum / phiU;
  const ea = bnum / phiA;
  document.getElementById('m-eu').textContent = eu.toFixed(2);
  document.getElementById('m-ea').textContent = ea.toFixed(2);
  document.getElementById('m-fd').textContent = (eu / ea).toFixed(1) + 'x';
}}
function showTab(kind, btn) {{
  document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
  btn.classList.add('active');
  let h = '';
  if (kind === 'coh') {{
    h = '<table><tr><th>Cohort</th><th>Cancer &amp; Therapy</th><th>n</th><th>MERI AUROC</th><th>-PD1/PDL1</th><th>-Tpex/Cyto</th><th>IDO1-IFNG &rho;</th><th>Med TDO2</th></tr>';
    DATA.cohorts.forEach(r => {{ h += `<tr><td>${{r.id}}</td><td>${{r.cancer}}</td><td>${{r.n}}</td><td><b>${{r.meri.toFixed(3)}}</b></td><td>${{r.pd1.toFixed(3)}}</td><td>${{r.cyto.toFixed(3)}}</td><td>${{r.rho.toFixed(2)}}</td><td>${{r.tdo.toFixed(2)}}</td></tr>`; }});
    h += '</table>';
  }} else if (kind === 'sc') {{
    h = '<table><tr><th>Intrinsic CD8+ Metric</th><th>All 48 AUC (p)</th><th>Pre 19 AUC (p)</th><th>Post 29 AUC (p)</th></tr>';
    DATA.sc.forEach(r => {{ h += `<tr><td>${{r.metric}}</td><td><b>${{r.all_auc.toFixed(3)}}</b> (${{r.all_p.toFixed(4)}})</td><td><b>${{r.pre_auc.toFixed(3)}}</b> (${{r.pre_p.toFixed(4)}})</td><td>${{r.post_auc.toFixed(3)}} (${{r.post_p.toFixed(4)}})</td></tr>`; }});
    h += '</table>';
  }} else if (kind === 'tif') {{
    h = '<table><tr><th>Metabolite</th><th>Unit</th><th>Tumor IF med</th><th>Plasma med</th><th>TIF / Plasma</th></tr>';
    DATA.tif.forEach(r => {{ h += `<tr><td>${{r.met}}</td><td>${{r.unit}}</td><td><b>${{r.tif}}</b></td><td>${{r.pla}}</td><td>${{r.ratio}}x</td></tr>`; }});
    h += '</table>';
  }} else if (kind === 'sp') {{
    h = '<table><tr><th>Spatial Module</th><th>ROI Stroma vs PanCK (p)</th><th>Scan Stroma vs PanCK (p)</th><th>TIM Margin vs TC Core (p)</th></tr>';
    DATA.spatial.forEach(r => {{ h += `<tr><td>${{r.module}}</td><td><b>${{r.roi_auc.toFixed(3)}}</b> (${{r.roi_p}})</td><td>${{r.scan_auc.toFixed(3)}} (${{r.scan_p.toFixed(4)}})</td><td>${{r.tim_tc_auc.toFixed(3)}} (${{r.tim_tc_p.toFixed(4)}})</td></tr>`; }});
    h += '</table>';
  }} else if (kind === 'p91' || kind === 'p165') {{
    const arr = kind === 'p91' ? DATA.paired91 : DATA.paired165;
    h = '<table><tr><th>Gene</th><th>Pairs</th><th>Median &Delta;log2 (On-Pre)</th><th>Mean &Delta;log2</th><th>Wilcoxon p</th></tr>';
    arr.forEach(r => {{ h += `<tr><td>${{r.gene}}</td><td>${{r.n_pairs}}</td><td>${{r.median_delta_log2.toFixed(3)}}</td><td>${{r.mean_delta_log2.toFixed(3)}}</td><td>${{r.wilcoxon_p.toExponential(2)}}</td></tr>`; }});
    h += '</table>';
  }} else {{
    h = '<table><tr><th>PDB</th><th>Target</th><th>Annotation</th><th>Method</th><th>Res (&Aring;)</th><th>Eng. Mut.</th></tr>';
    DATA.pdbs.forEach(r => {{ h += `<tr><td><b>${{r.pdb}}</b></td><td>${{r.tgt}}</td><td>${{r.lbl}}</td><td>${{r.meth}}</td><td>${{r.res.toFixed(2)}}</td><td>${{r.mut}}</td></tr>`; }});
    h += '</table>';
  }}
  document.getElementById('tbl-wrap').innerHTML = h;
}}
document.querySelectorAll('input[type=range]').forEach(el => el.addEventListener('input', upd));
upd();
showTab('coh', document.querySelector('.tab'));
</script>
</body>
</html>
"""
    open(OUT_PATH, "w", encoding="utf-8").write(html)
    print(f"OK: Offline v2 explorer written ({len(html):,} bytes) -> {OUT_PATH}")


if __name__ == "__main__":
    main()
