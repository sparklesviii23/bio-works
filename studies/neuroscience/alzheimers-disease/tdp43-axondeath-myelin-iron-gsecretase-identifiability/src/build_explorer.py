"""Build zero-CDN offline interactive HTML explorer from saved finite JSON results."""

from __future__ import annotations

import json
from pathlib import Path

from src.common import INTERACTIVE, read_json


def run() -> Path:
    inv = read_json("source_inventory.json")
    m1 = read_json("module1_gsecretase_out_of_assay.json")
    m2 = read_json("module2_tdp43_cryptic_axon_bridge.json")
    m3 = read_json("module3_myelin_iron_ferroptosis_triad.json")
    m4 = read_json("module4_synthesis_provenance.json")

    compact = {
        "m1": {
            "primary_mae": m1["primary_log_ratio_mae_4mutants"],
            "unaligned_mae": m1["unaligned_ms_ratio_mae_4mutants"],
            "abs_mae": m1["abs_peptide_log_mae_4mutants"],
            "lovo": m1["lovo_sensitivity"],
            "verdict": m1["verdict"],
            "per_variant": {
                v: {
                    "obs40": round(m1["per_variant"][v]["elisa_Ab40_mean"], 2),
                    "obs42": round(m1["per_variant"][v]["elisa_Ab42_mean"], 2),
                    "obs_r": round(m1["per_variant"][v]["elisa_ratio_42_40"], 3) if m1["per_variant"][v]["elisa_ratio_42_40"] is not None else None,
                    "b40": round(m1["per_variant"][v]["ModelB_eps_plus_proc"]["pred_Ab40_wth_aligned"], 2) if "ModelB_eps_plus_proc" in m1["per_variant"][v] else None,
                    "b42": round(m1["per_variant"][v]["ModelB_eps_plus_proc"]["pred_Ab42_wth_aligned"], 2) if "ModelB_eps_plus_proc" in m1["per_variant"][v] else None,
                    "b_r": round(m1["per_variant"][v]["ModelB_eps_plus_proc"]["pred_ratio_wth_aligned"], 3) if "ModelB_eps_plus_proc" in m1["per_variant"][v] else None,
                    "a_r": round(m1["per_variant"][v]["ModelA_eps_only"]["pred_ratio_wth_aligned"], 3) if "ModelA_eps_only" in m1["per_variant"][v] else None,
                    "ab43": round(m1["per_variant"][v]["ms_stalled_Ab43_nM"], 2),
                    "censored": bool(m1["per_variant"][v]["censored"]["Ab40_below_lod"] or m1["per_variant"][v]["fig1_nd"]),
                }
                for v in ("WTL", "WTH", "S169L", "S170F", "G378E", "F386S", "A431E", "A434T")
            },
            "ab43_diag": m1["ab43_cross_reactivity_diagnostic"],
            "elife_audit": {
                "e14": round(inv["elife102274_audit"]["E14_audit"]["value_nM"], 2),
                "g117": inv["elife102274_audit"]["label_audit"]["G117"],
                "n_neg": inv["elife102274_audit"]["n_negative_cells"],
                "n_zero": inv["elife102274_audit"]["n_exact_zero_cells"],
                "psen1_mismatch": inv["structure_audits"]["gamma_secretase_6IYC"]["sequence_mismatches_vs_wt"],
            },
        },
        "m2": {
            "mc_mm": m2["mc_hysteresis"]["mc_summary_mm"],
            "locked_pct": round(100.0 * m2["mc_hysteresis"]["frac_draws_hysteresis_locked_below_70pct"], 1),
            "curves": m2["mc_hysteresis"]["nominal_curves"],
            "sn_rival": m2["human_omics_and_rival_null"]["gse138852_neuron_pan_syn_rival_null"],
            "bulk": m2["human_omics_and_rival_null"]["bulk_donor_level_and_rival_null"],
            "pid": m2["phase3_partial_id_bounds"]["bounds_by_prevalence"],
            "ensembl": inv["ensembl_grch38"]["variants"],
        },
        "m3": {
            "mc": m3["mc_triad"]["mc_summary_yr30"],
            "triad_win_pct": round(100.0 * m3["mc_triad"]["frac_draws_triad_beats_singles"], 1),
            "dlbs_abn": m3["dlbs_and_enigma"]["dlbs_ab_neg_cross_sectional"],
            "dlbs_long": m3["dlbs_and_enigma"]["dlbs_ab_neg_longitudinal_w1_w3"],
            "dlbs_mem": m3["dlbs_and_enigma"]["dlbs_w3_memory_holdout_repro"],
            "enigma": m3["dlbs_and_enigma"]["enigma_spatial_lobe_rival_null"],
            "ferritin": m3["human_myelin_iron_omics"]["gse138852_ferritin_by_celltype"],
            "aging": m3["human_myelin_iron_omics"]["gse48350_ctrl_aging_vs_random_geneset"],
            "oligo": {k: m3["human_myelin_iron_omics"]["gse138852_oligo_shifts"][k] for k in ("MBP", "PLP1", "MOG", "MOBP", "FTH1", "FTL") if k in m3["human_myelin_iron_omics"]["gse138852_oligo_shifts"]},
            "mg": {k: m3["human_myelin_iron_omics"]["gse138852_mg_shifts"][k] for k in ("ACSL1", "PLIN2", "ABCA1", "ABCG1", "FTH1") if k in m3["human_myelin_iron_omics"]["gse138852_mg_shifts"]},
            "bulk_ad": m3["human_myelin_iron_omics"]["bulk_donor_ad_vs_ctrl"],
        },
        "m4": m4,
    }
    data_js = json.dumps(compact, allow_nan=False)

    html = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Out-of-Assay Processivity, Cryptic-Exon Hysteresis &amp; Myelin-Iron Triad Explorer</title>
<style>
  :root {{
    --navy:#14213d; --teal:#0f766e; --amber:#d97706; --crimson:#b91c1c;
    --slate:#475569; --bg:#f8fafc; --card:#ffffff; --line:#e2e8f0;
  }}
  * {{ box-sizing:border-box; }}
  body {{ margin:0; font-family: system-ui, -apple-system, Segoe UI, sans-serif; background:var(--bg); color:#0f172a; line-height:1.48; }}
  header {{ background:var(--navy); color:#fff; padding:18px 24px; }}
  header h1 {{ margin:0 0 4px 0; font-size:1.25rem; }}
  header p {{ margin:0; font-size:0.86rem; color:#cbd5e1; }}
  .tabs {{ display:flex; flex-wrap:wrap; gap:8px; padding:12px 24px; background:#fff; border-bottom:1px solid var(--line); }}
  .tab {{ border:1px solid var(--line); background:#fff; color:var(--navy); padding:8px 14px; border-radius:6px; cursor:pointer; font-weight:600; font-size:0.86rem; }}
  .tab.active {{ background:var(--navy); color:#fff; border-color:var(--navy); }}
  main {{ max-width:1160px; margin:18px auto; padding:0 18px 36px; }}
  .panel {{ display:none; }}
  .panel.active {{ display:block; }}
  .grid {{ display:grid; grid-template-columns:repeat(auto-fit, minmax(290px, 1fr)); gap:14px; margin-bottom:14px; }}
  .card {{ background:var(--card); border:1px solid var(--line); border-radius:8px; padding:14px 16px; }}
  .card h3 {{ margin:0 0 8px 0; font-size:0.96rem; color:var(--navy); }}
  .tag {{ display:inline-block; font-size:0.70rem; font-weight:700; padding:2px 7px; border-radius:4px; margin-right:6px; letter-spacing:0.02em; }}
  .tag-obs {{ background:#dcfce7; color:#166534; }}
  .tag-math {{ background:#e0e7ff; color:#3730a3; }}
  .tag-sim {{ background:#fef3c7; color:#92400e; }}
  table {{ width:100%; border-collapse:collapse; font-size:0.82rem; margin-top:6px; }}
  th, td {{ padding:6px 8px; border-bottom:1px solid var(--line); text-align:left; }}
  th {{ color:var(--slate); font-weight:700; background:#f8fafc; }}
  .num {{ text-align:right; font-variant-numeric:tabular-nums; }}
  .kpi {{ font-size:1.45rem; font-weight:700; color:var(--navy); }}
  .sub {{ font-size:0.80rem; color:var(--slate); }}
  svg {{ width:100%; height:auto; display:block; }}
  footer {{ max-width:1160px; margin:0 auto 24px; padding:0 18px; font-size:0.76rem; color:var(--slate); }}
  label {{ font-size:0.82rem; font-weight:600; color:var(--navy); }}
  input[type=range] {{ width:180px; vertical-align:middle; }}
</style>
</head>
<body>
<header>
  <h1>Out-of-Assay Gamma-Secretase Processivity, TDP-43 Cryptic-Exon Hysteresis &amp; Myelin-Iron-Cholesterol Triad</h1>
  <p>Theoretical work, machine-verified &amp; public-data reanalysis — zero external CDNs, 100% offline. Not medical advice or clinical dosing guidance.</p>
</header>
<nav class="tabs" id="navTabs">
  <button class="tab active" data-tab="t1">M1: Gamma-Secretase (eLife 102274)</button>
  <button class="tab" data-tab="t2">M2: TDP-43 Axon Bridge</button>
  <button class="tab" data-tab="t3">M3: Myelin-Iron-Cholesterol Triad</button>
  <button class="tab" data-tab="t4">Provenance &amp; Scope Limits</button>
</nav>
<main>
  <section id="t1" class="panel active"></section>
  <section id="t2" class="panel"></section>
  <section id="t3" class="panel"></section>
  <section id="t4" class="panel"></section>
</main>
<footer>Machine verification checks that mathematical bounds follow logically from stated assumptions; it does not verify that those assumptions hold in living biology.</footer>
<script>
const D = {data_js};

document.querySelectorAll('.tab').forEach(btn => {{
  btn.addEventListener('click', () => {{
    document.querySelectorAll('.tab').forEach(b => b.classList.remove('active'));
    document.querySelectorAll('.panel').forEach(p => p.classList.remove('active'));
    btn.classList.add('active');
    document.getElementById(btn.dataset.tab).classList.add('active');
  }});
}});

function svgBar(items, opts) {{
  const W = opts.w || 460, H = opts.h || 200, padL = 48, padB = 34, padT = 18, padR = 14;
  const maxV = opts.maxV || Math.max(...items.map(i => Math.abs(i.v)), 0.1) * 1.18;
  const minV = opts.signed ? -maxV : 0;
  const span = maxV - minV;
  const y0 = padT + ((maxV - 0) / span) * (H - padT - padB);
  const bw = (W - padL - padR) / items.length * 0.62;
  const gap = (W - padL - padR) / items.length;
  let s = `<svg viewBox="0 0 ${{W}} ${{H}}" xmlns="http://www.w3.org/2000/svg">`;
  s += `<line x1="${{padL}}" y1="${{y0}}" x2="${{W-padR}}" y2="${{y0}}" stroke="#64748b" stroke-width="1"/>`;
  items.forEach((it, idx) => {{
    const x = padL + idx * gap + (gap - bw) / 2;
    const yv = padT + ((maxV - it.v) / span) * (H - padT - padB);
    const top = Math.min(y0, yv);
    const h = Math.max(1, Math.abs(y0 - yv));
    s += `<rect x="${{x.toFixed(1)}}" y="${{top.toFixed(1)}}" width="${{bw.toFixed(1)}}" height="${{h.toFixed(1)}}" fill="${{it.c}}" rx="2"/>`;
    const ly = it.v >= 0 ? top - 4 : top + h + 11;
    s += `<text x="${{(x+bw/2).toFixed(1)}}" y="${{ly.toFixed(1)}}" font-size="10" text-anchor="middle" fill="#0f172a">${{it.txt || it.v.toFixed(2)}}</text>`;
    s += `<text x="${{(x+bw/2).toFixed(1)}}" y="${{H-12}}" font-size="10" text-anchor="middle" fill="#334155">${{it.lbl}}</text>`;
  }});
  s += `</svg>`;
  return s;
}}

// Render M1
(() => {{
  const m1 = D.m1;
  const rows = Object.entries(m1.per_variant).map(([k, v]) => `
    <tr>
      <td><b>${{k}}</b></td>
      <td class="num">${{v.obs40}}</td>
      <td class="num">${{v.obs42}}</td>
      <td class="num">${{v.obs_r !== null ? v.obs_r : 'censored'}}</td>
      <td class="num">${{v.b40 !== null ? v.b40 : 'ND'}}</td>
      <td class="num">${{v.b42 !== null ? v.b42 : 'ND'}}</td>
      <td class="num">${{v.b_r !== null ? v.b_r : 'ND'}}</td>
      <td class="num">${{v.ab43}}</td>
    </tr>`).join('');
  const ratioBars = svgBar([
    {{lbl:'Model 0', v:m1.primary_mae.Model0_ref, c:'#94a3b8', txt:m1.primary_mae.Model0_ref.toFixed(3)}},
    {{lbl:'Model A', v:m1.primary_mae.ModelA_eps_only, c:'#d97706', txt:m1.primary_mae.ModelA_eps_only.toFixed(3)}},
    {{lbl:'Model B', v:m1.primary_mae.ModelB_eps_plus_proc, c:'#0f766e', txt:m1.primary_mae.ModelB_eps_plus_proc.toFixed(3)}},
    {{lbl:'Model B-CC', v:m1.primary_mae.ModelB_cc_sensitivity, c:'#0284c7', txt:m1.primary_mae.ModelB_cc_sensitivity.toFixed(3)}},
  ], {{w:460, h:190}});
  const absBars = svgBar([
    {{lbl:'M0 Aβ40', v:m1.abs_mae.Model0_ref.Ab40_abs_log_mae, c:'#94a3b8', txt:m1.abs_mae.Model0_ref.Ab40_abs_log_mae.toFixed(3)}},
    {{lbl:'MB Aβ40', v:m1.abs_mae.ModelB_eps_plus_proc.Ab40_abs_log_mae, c:'#0f766e', txt:m1.abs_mae.ModelB_eps_plus_proc.Ab40_abs_log_mae.toFixed(3)}},
    {{lbl:'M0 Aβ42', v:m1.abs_mae.Model0_ref.Ab42_abs_log_mae, c:'#94a3b8', txt:m1.abs_mae.Model0_ref.Ab42_abs_log_mae.toFixed(3)}},
    {{lbl:'MB Aβ42', v:m1.abs_mae.ModelB_eps_plus_proc.Ab42_abs_log_mae, c:'#b91c1c', txt:m1.abs_mae.ModelB_eps_plus_proc.Ab42_abs_log_mae.toFixed(3)}},
  ], {{w:460, h:190}});
  document.getElementById('t1').innerHTML = `
    <div class="grid">
      <div class="card">
        <span class="tag tag-obs">OBSERVED DATA</span><span class="tag tag-math">CONDITIONAL MATH</span>
        <h3>Primary Out-of-Assay Log-Ratio MAE (WT-H Aligned)</h3>
        ${{ratioBars}}
        <p class="sub">Verdict: <b>${{m1.verdict}}</b>. Ratio-only prediction does not outperform Model 0 across the 4 quantifiable PSEN1 mutants.</p>
      </div>
      <div class="card">
        <span class="tag tag-obs">OBSERVED DATA</span>
        <h3>Absolute Peptide Log-MAE: Aβ40 Gain vs Aβ42 Excess</h3>
        ${{absBars}}
        <p class="sub">Model B halves absolute Aβ40 log error vs Model 0 while exposing systematic 1.56–4.18× ELISA Aβ42 excess (peak F386S, stalled Aβ43 = 140.9 nM).</p>
      </div>
    </div>
    <div class="card">
      <h3>Per-Variant Locked-Box ELISA (Fig 3) vs Frozen Model B Predictions</h3>
      <table>
        <thead><tr><th>Variant</th><th class="num">ELISA Aβ40</th><th class="num">ELISA Aβ42</th><th class="num">ELISA 42/40</th><th class="num">Pred B Aβ40</th><th class="num">Pred B Aβ42</th><th class="num">Pred B 42/40</th><th class="num">MS Aβ43 (nM)</th></tr></thead>
        <tbody>${{rows}}</tbody>
      </table>
      <p class="sub">Raw workbook audit: E14 = ${{m1.elife_audit.e14}} nM (S169L rep 4), G117 = "${{m1.elife_audit.g117}}" (label conflict vs G7 Aβ38), ${{m1.elife_audit.n_neg}} negative cells, ${{m1.elife_audit.n_zero}} exact zero cells, PSEN1 6IYC mismatch = Q112C crosslink engineered in cryo-EM.</p>
    </div>`;
}})();

// Render M2
(() => {{
  const m2 = D.m2;
  const ms = m2.mc_mm;
  const lcritSvg = svgBar([
    {{lbl:'H2_0 τ-only', v:ms.H2_0_yr12.median, c:'#94a3b8', txt:ms.H2_0_yr12.median.toFixed(1)}},
    {{lbl:'H2_A linear', v:ms.H2_A_yr12.median, c:'#d97706', txt:ms.H2_A_yr12.median.toFixed(1)}},
    {{lbl:'H2_B trap', v:ms.H2_B_yr12.median, c:'#b91c1c', txt:ms.H2_B_yr12.median.toFixed(1)}},
    {{lbl:'H2_B+STMN2', v:ms.H2_B_rescue_yr12.median, c:'#0f766e', txt:ms.H2_B_rescue_yr12.median.toFixed(1)}},
  ], {{w:460, h:190}});
  const snRows = ['STMN2', 'UNC13A', 'NMNAT2'].map(g => {{
    const s = m2.sn_rival[g];
    return `<tr><td><b>${{g}}</b></td><td class="num">${{s.raw_d_sc.toFixed(3)}}</td><td class="num">${{s.resid_d_sc.toFixed(3)}}</td><td class="num">${{s.resid_pb_d.toFixed(2)}}</td><td class="num">${{s.resid_pb_p.toFixed(4)}}</td></tr>`;
  }}).join('');
  document.getElementById('t2').innerHTML = `
    <div class="grid">
      <div class="card">
        <span class="tag tag-sim">EXPLORATORY SIMULATION</span>
        <h3>Year-12 Critical Axon Length L_crit After 100% τ Clearance (mm)</h3>
        ${{lcritSvg}}
        <p class="sub"><b>${{m2.locked_pct}}%</b> of 500 ±35% MC draws remain locked below 70% baseline L_crit under H2_B hysteresis.</p>
      </div>
      <div class="card">
        <span class="tag tag-math">CONDITIONAL MATH</span>
        <h3>Interactive Phase 3 Stratification Bound Calculator</h3>
        <div style="margin:8px 0">
          <label for="tdpPrev">Late-AD TDP-43+ prevalence: <span id="tdpPrevLbl">45%</span></label><br>
          <input id="tdpPrev" type="range" min="25" max="65" value="45">
        </div>
        <div class="kpi" id="pidOut">--</div>
        <p class="sub">Assuming cryptic-positive stratum slows by 0–15% under anti-amyloid monotherapy while unstratified CLARITY AD slows by 27.1%.</p>
      </div>
    </div>
    <div class="card">
      <span class="tag tag-obs">OBSERVED DATA</span>
      <h3>GSE138852 Entorhinal Neurons: Raw vs Pan-Synaptic-Residualized Effect Size</h3>
      <table>
        <thead><tr><th>Gene</th><th class="num">Raw SC d</th><th class="num">Resid SC d</th><th class="num">Resid 3v3 Pool d</th><th class="num">Resid 3v3 Pool p</th></tr></thead>
        <tbody>${{snRows}}</tbody>
      </table>
      <p class="sub">Ensembl GRCh38 verified UNC13A cryptic-exon SNPs: rs12608932 (${{m2.ensembl.rs12608932.location_grch38}}, MAF ${{m2.ensembl.rs12608932.maf.toFixed(3)}}) and rs12973192 (${{m2.ensembl.rs12973192.location_grch38}}, MAF ${{m2.ensembl.rs12973192.maf.toFixed(3)}}).</p>
    </div>`;
  const sl = document.getElementById('tdpPrev');
  const upd = () => {{
    const p = parseFloat(sl.value) / 100.0;
    document.getElementById('tdpPrevLbl').textContent = `${{sl.value}}%`;
    const lo = 100 * (0.271 - p * 0.15) / (1 - p);
    const hi = 100 * (0.271) / (1 - p);
    document.getElementById('pidOut').textContent = `${{lo.toFixed(1)}}% – ${{hi.toFixed(1)}}%`;
  }};
  sl.addEventListener('input', upd);
  upd();
}})();

// Render M3
(() => {{
  const m3 = D.m3;
  const ferSvg = svgBar(['oligo','astro','endo','OPC','mg','neuron'].map(c => ({{
    lbl:c, v:m3.ferritin[c].FTH1, c: c === 'oligo' ? '#b91c1c' : '#475569'
  }})), {{w:460, h:190}});
  const mcSvg = svgBar([
    {{lbl:'H3_0 Aβ', v:m3.mc.H3_0_m.median, c:'#94a3b8'}},
    {{lbl:'H3_A chol', v:m3.mc.H3_A_m.median, c:'#d97706'}},
    {{lbl:'H3_B triad', v:m3.mc.H3_B_m.median, c:'#b91c1c'}},
    {{lbl:'+efflux', v:m3.mc.H3_B_efflux_m.median, c:'#0284c7'}},
    {{lbl:'+iron', v:m3.mc.H3_B_iron_m.median, c:'#6d28d9'}},
    {{lbl:'+triad', v:m3.mc.H3_B_triad_m.median, c:'#0f766e'}},
  ], {{w:460, h:190, maxV:1.0}});
  const agRows = Object.entries(m3.aging).map(([k, v]) => `
    <tr><td><b>${{k}}</b></td><td class="num">${{v.spearman_rho_vs_age.toFixed(3)}}</td><td class="num">${{v.p_asymptotic.toExponential(2)}}</td><td class="num">${{v.p_perm_vs_random_geneset.toFixed(3)}}</td></tr>`).join('');
  document.getElementById('t3').innerHTML = `
    <div class="grid">
      <div class="card">
        <span class="tag tag-obs">OBSERVED DATA</span>
        <h3>Human Entorhinal Heavy Ferritin (FTH1) by Cell Type</h3>
        ${{ferSvg}}
        <p class="sub">Oligodendrocytes show the highest FTH1 expression (3.16 log1p CP10K) alongside pool-surviving PLP1/MOBP loss.</p>
      </div>
      <div class="card">
        <span class="tag tag-sim">EXPLORATORY SIMULATION</span>
        <h3>Year-30 Intact Myelin Fraction (500-Draw ±35% MC)</h3>
        ${{mcSvg}}
        <p class="sub">Combined triad rescue exceeds every single-arm intervention in <b>${{m3.triad_win_pct}}%</b> of draws.</p>
      </div>
    </div>
    <div class="card">
      <span class="tag tag-obs">OBSERVED DATA</span>
      <h3>DLBS Aβ− MRI, ENIGMA Spatial Null &amp; GSE48350 Aging vs 1,000 Random Gene Sets</h3>
      <p class="sub">DLBS Aβ− (n=${{m3.dlbs_abn.n_ab_neg_total}}): age vs WM/TIV ρ = <b>${{m3.dlbs_abn.rho_age_wm_frac.toFixed(3)}}</b>, age vs log10(WMH) ρ = <b>+${{m3.dlbs_abn.rho_age_log_wmh.toFixed(3)}}</b>, ENIGMA SC-vs-FC partial ρ beyond lobe = <b>+${{m3.enigma.partial_spearman_beyond_lobe.toFixed(3)}}</b> (ΔR² = +${{m3.enigma.delta_r2_beyond_lobe.toFixed(3)}}).</p>
      <table>
        <thead><tr><th>GSE48350 Control Signature (n=57 donors)</th><th class="num">Spearman ρ vs age</th><th class="num">Asymptotic p</th><th class="num">Perm p vs random set</th></tr></thead>
        <tbody>${{agRows}}</tbody>
      </table>
    </div>`;
}})();

// Render M4
(() => {{
  const pRows = D.m4.provenance_audit_table.map(r => `
    <tr><td><b>${{r.claim}}</b></td><td><code>${{r.source_file}}</code></td><td>${{r.traced_value}}</td><td>${{r.decisive_check}}</td></tr>`).join('');
  const lims = D.m4.limitations.map(x => `<li>${{x}}</li>`).join('');
  document.getElementById('t4').innerHTML = `
    <div class="card" style="margin-bottom:14px">
      <h3>Programmatic Provenance Audit Table</h3>
      <table>
        <thead><tr><th>Claim</th><th>Source Artifact</th><th>Traced Value</th><th>Decisive Check</th></tr></thead>
        <tbody>${{pRows}}</tbody>
      </table>
    </div>
    <div class="card">
      <h3>Explicit Limitations &amp; Scope Boundaries</h3>
      <ul class="sub" style="font-size:0.86rem; margin:6px 0 0 18px">${{lims}}</ul>
    </div>`;
}})();
</script>
</body>
</html>
"""
    INTERACTIVE.mkdir(parents=True, exist_ok=True)
    out = INTERACTIVE / "tdp43_myelin_gsecretase_lab.html"
    out.write_text(html)
    print(f"  [HTML] Wrote {out.name} ({out.stat().st_size:,} bytes, zero CDNs)")
    return out


if __name__ == "__main__":
    run()
