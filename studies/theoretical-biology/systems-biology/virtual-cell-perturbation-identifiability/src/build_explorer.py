"""Generate an offline explorer of conditional risks and observed outcomes."""

from __future__ import annotations

import json

from src.common import INTERACTIVE, RESULTS, read_json


def screen_comparisons(pilot, static, compact):
    """Keep the offline payload limited to the matched losses displayed below."""
    screens = []
    for key, name in (("wessels23", "Wessels · THP‑1"), ("replogle20", "Replogle · K562")):
        runs = pilot[key]
        scores = static[key]["primary"]["scores"]
        if any(run["controls"] != 15 for run in runs.values()):
            raise ValueError("Expected the frozen 15-control pilot")
        def fixed(task):
            return [scores[task][arm]["loss"] for arm in ("scgpt", "random", "measured")]
        screens.append(dict(
            name=name, pairs=static[key]["n_pairs"], full=fixed("sum_full"),
            residual=fixed("sum_calibrated"),
            addition=fixed("mixed")[:2]+[scores["sum_calibrated"]["measured"]["loss"]],
            tuned=[runs[k]["loss"]["tuned"] for k in ("pretrained","random")]
                  + [scores["sum_full"]["measured"]["loss"]],
            pilot=[runs[k]["loss"]["gf_calibrated"] for k in ("pretrained", "random")]
                  + [runs["pretrained"]["loss"]["measured"]]))
    panels = []
    for key, name in (("dixit_dc_0h", "Dixit · 0 h"), ("dixit_dc_3h", "Dixit · 3 h"),
                      ("adamson_epistasis", "Adamson")):
        cohort = compact["datasets"][key]["primary"]
        experiment = cohort["cross_fit"]
        arms = experiment["arms"]
        panels.append(dict(
            name=name, pairs=cohort["matched_pairs"],
            additive=experiment["baselines"]["additive"]["loss"],
            **{power: [arms[visibility+"_"+power]["loss"] for visibility in ("masked", "retained")]
               for power in ("l2", "l4")}))
    return dict(screens=screens, panels=panels)


def main() -> None:
    aud = read_json(RESULTS / "input_audit.json")
    m1 = read_json(RESULTS / "module1_theorems_verified.json")
    nm = read_json(RESULTS / "module2_empirical_wall.json")["norman2019"]
    m3 = read_json(RESULTS / "module3_optimal_design.json")
    m4 = read_json(RESULTS / "module4_cross_lineage_and_timeseries.json")
    m5 = read_json(RESULTS / "module5_multimodal_priors.json")
    m6 = read_json(RESULTS / "module6_foundation_models_audit.json")
    errors = read_json(RESULTS / "module8_prediction_errors.json")
    diag = read_json(RESULTS / "module9_readout_interventions.json")
    trial = read_json(RESULTS / "module10_pretraining.json")
    archived = read_json(RESULTS / "module10_composition.json")["results"]["archived"]
    factorial = read_json(RESULTS / "module10_factorial.json")["summary"]["arms"]
    pilot = read_json(RESULTS / "module11_frozen_pilot.json")
    static = read_json(RESULTS / "module11_external_static.json")
    compact = read_json(RESULTS / "module11_external_factorial.json")
    schedule = read_json(RESULTS / "module11_inputs.json")
    status = read_json(RESULTS / "module11_training_snapshot.json")
    planned = len(schedule["arms"])*sum(len(d["folds"]) for d in schedule["datasets"].values())
    alias = read_json(RESULTS / "module11_alias.json")["primary"]
    t1 = m1["theorem_1_rank_and_gauge"]
    sub = nm["subsampling_curves"]
    sim = m1["theorem_3_conditional_crossover"]["numeric_check"]
    metrics = m6["matched_metrics"]
    tests = [v for metric in metrics.values() for v in metric["models"].values()]
    payload = {
        "external": screen_comparisons(pilot, static, compact),
        "losses": {key: {"n": errors[key]["n_genes"], "methods": [
            [method, d["raw"]["loss"], d["raw"]["residual"],
             d["squared_l2"]["measured_main_plus_interaction"], d["with_validation_intercept"]["both"]]
            for method,d in errors[key]["models"].items()],
            "additive": errors[key]["models"]["scgpt"]["additive"]["loss"],
            "calibrated": errors[key]["models"]["scgpt"]["with_validation_intercept"]["additive"]}
            for key in errors["check"]["panels"]},
        "decoders": {key:diag[key]["scores"] for key in errors["check"]["panels"]},
        "trials": {regime:{task:{name:[r["loss"],r["extended_loss"],r["common_loss"]]
                       for name,r in d["arms"].items()} for task,d in trial[regime].items()}
                     for regime in ("tuned_128","frozen_128","frozen_512")},
        "cohorts": m4["cross_lineage_summary"],
        "curves": sub["curves"],
        "design": m3["budgets"],
        "metrics": metrics,
        "high": m6["n_high"],
        "low": m6["n_low"],
        "sim": sim,
    }
    html = f"""<!doctype html>
<html lang="en"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Virtual-cell perturbation identifiability</title>
<style>
* {{box-sizing:border-box}}
body {{margin:0;background:#f4f6f7;color:#172840;font:15px/1.53 system-ui,sans-serif}}
header {{background:#14213d;color:white;padding:28px 0}}
main,header div {{width:min(94%,1080px);margin:auto}}
h1,h2,p {{margin:0 0 10px}}
h1 {{font-size:clamp(23px,3vw,34px);line-height:1.2}}
header p {{color:#c6d9e8;margin:0}}
h2 {{font-size:20px;line-height:1.3}}
section {{background:white;border:1px solid #dce2e5;border-radius:12px;margin:18px 0;padding:clamp(15px,3vw,26px)}}
p {{color:#42556a;max-width:95ch}}
small {{font-weight:700;color:#0f7269;text-transform:uppercase;letter-spacing:.08em;font-size:11px}}
.grid {{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(185px,100%),1fr));gap:12px;margin:12px 0 0}}
.grid div {{background:#eef5f5;padding:12px;border-radius:7px;color:#42556a;font-size:13px}}
strong {{display:block;font-size:21px;color:#0b655e;font-variant-numeric:tabular-nums}}
label {{font-weight:600;font-size:14px}}
input {{width:100%;margin:12px 0;accent-color:#0f766e}}
output {{float:right;color:#0b655e}}
select {{font:inherit;padding:5px;border:1px solid #92a4b7;border-radius:5px;color:#14213d;margin:6px}}
.scroll {{overflow:auto}}
table {{width:100%;border-collapse:collapse;font:14px/1.5 system-ui,sans-serif;font-variant-numeric:tabular-nums;white-space:nowrap}}
td, th {{text-align:right;padding:8px;border-bottom:1px solid #e1e6eb}}
th {{background:#edf1f6}}
td:first-child,th:first-child {{text-align:left;position:sticky;left:0;background:#eef5f5;font-weight:600}}
tr:hover td {{background:#e8f4f2}}
.comparison {{margin:6px 0 12px}}
.comparison select {{max-width:calc(100% - 12px)}}
.comparison .grid {{margin-bottom:14px}}
.comparison table {{white-space:normal}}
.comparison td:first-child span {{display:block;font-weight:400;font-size:12px;color:#42556a}}
.comparison .better {{color:#0b655e;font-weight:700;background:#eef8f6}}
@media(max-width:650px){{
.decoder-table {{font-size:12px;white-space:normal}}
.decoder-table th,.decoder-table td {{padding:7px 4px;line-height:1.35}}
.decoder-table th:first-child,.decoder-table td:first-child {{width:28%}}
#decodeScore,#regime,#task,#search {{max-width:100%}}
.comparison table {{font-size:clamp(11px,3.2vw,13px);line-height:1.35}}
.comparison th,.comparison td {{padding:8px 3px}}
.comparison td:first-child span {{font-size:11px}}
}}
</style></head>
<body>
<header><div><h1>Virtual-cell perturbation identifiability</h1>
<p>Pomirleanu Vlad-Andrei · December 2026 · Post hoc reanalysis</p></div></header>
<main>
<section>
<small>01 &nbsp; Stable systems</small>
<h2>Identical single responses can hide different dynamics</h2>
<p>The initial construction gave {t1['initial_unstable']} unstable second matrices. Shrinking those updates preserved every trial. Both matrices in each pair now pass the stability check. A separate example shows how an interaction can disappear from every single-input measurement.</p>
<div class="grid">
<div>Cells across screens<strong>{aud['total_qc_cells'] + m4['total_dixit_qc_cells']:,}</strong></div>
<div>Stable matrix pairs<strong>{len(t1['trials'])} / {t1['n_adversarial_hurwitz_pairs']}</strong></div>
<div>Largest single discrepancy<strong>{t1['max_single_response_diff']:.2e}</strong></div>
<div>Norman additive energy<strong>{nm['energy_decomposition']['additive_explained_frac']:.1%}</strong></div>
</div></section>
<section>
<small>02 &nbsp; Simulation</small>
<h2>When does the larger model win?</h2>
<p>Each coefficient has estimation variance 1/m. Risk equals squared bias plus the coefficient count divided by m. The original settings gave a simulated crossover at {sim['empirical_m_star_inverse_m_interpolation']:.2f} replicates per coefficient. This example does not predict cells per arm.</p>
<div class="grid">
<label>Small model bias² <output id="le"></output><input type="range" id="e" min="0" max="1" step=".01" value="{sim['E_epi_sq']}"></label>
<label>Large model bias² <output id="lb"></output><input type="range" id="b" min="0" max="1" step=".01" value="{sim['B_ood_sq']}"></label>
<label>Replicates (m) <output id="lm"></output><input type="range" id="m" min="1" max="400" value="44"></label>
</div><div class="grid" id="risk" aria-live="polite"></div></section>
<section>
<small>02B &nbsp; A counterexample</small>
<h2>Same training data, different answers</h2>
<p>Keep the training measurements, noise and interaction strength fixed. Change the direction of the unseen interaction. Alignment ranges from opposite (−1) to identical (+1). Negative loss differences favor the learned correction.</p>
<div class="grid">
<label>Alignment c <output id="lc"></output><input id="c" type="range" min="-1" max="1" step=".005" value=".55"></label>
<label>Replicates m <output id="lt"></output><input id="t" type="range" min="1" max="500" step="1" value="25"></label>
</div><div class="grid" id="counter" aria-live="polite"></div></section>
<section>
<small>03 &nbsp; Observed cells</small>
<h2>No switch near the historical {nm['legacy_m_star_heuristic']['m_star_cells_per_arm']:.1f}-cell estimate</h2>
<p>Both predictions target the same held-out joint expression shift. The correction learns from other pairs. Each of {sub['curves'][0]['n_draws']} repeats uses {sub['n_folds']} folds over {sub['n_doubles_evaluated']} fixed pairs and {sub['n_readouts']:,} readouts. Lower mean squared error wins. The old estimate came from a different panel.</p>
<div class="scroll"><table><thead><tr><th>Cells per arm</th><th>Additive MSE</th><th>Bilinear MSE</th><th>Difference</th><th>Bilinear wins by repeat</th></tr></thead><tbody id="curves"></tbody></table></div></section>
<section>
<small>04 &nbsp; Published predictions</small>
<h2>Who beats the additive baseline?</h2>
<p>The Ahlmann-Eltze et al. benchmark contributes {m6['n_matched_pair_seeds']} matched pair–seed combinations. Results average seeds per pair. A median split at {m6['norman_snr_median_split']:.3f} gives {m6['n_low']} lower- and {m6['n_high']} higher-signal pairs. Positive gains favor the candidate.</p>
<label>Metric <select id="metric"><option value="pearson_delta">Pearson Δ</option><option value="l2">L2 error</option></select></label>
<p id="baseline" aria-live="polite"></p>
<div class="scroll"><table><thead><tr><th>Model</th><th>Mean</th><th>Low gain</th><th>High gain</th><th>High wins</th><th>High − low</th><th>95% interval</th><th>Holm p</th></tr></thead><tbody id="models"></tbody></table></div>
<p>At 5%, {sum(t['high_minus_low_holm_p'] < .05 for t in tests)} of {len(tests)} two-sided high-minus-low tests survived adjustment across both metrics. Intervals are pointwise. Shared genes and controls limit the independence of these exploratory comparisons.</p></section>
<section>
<small>04B &nbsp; Prediction errors</small>
<h2>Which changes close the gap?</h2>
<p>Mean squared L2 loss across 155 test rows and 97 distinct pairs. Smaller values are better within a gene panel. Best affine fits one slope and gene offsets to test outcomes as an optimistic bound. Replacing singles preserves each model’s interaction. The last column adds the model to a calibrated additive predictor fitted on validation pairs.</p>
<label>Gene panel <select id="panel"><option value="primary">Original</option><option value="exclude_targets">Exclude targets</option><option value="top5000">Expanded</option></select></label>
<p id="panel-baseline" aria-live="polite"></p>
<div class="scroll"><table><thead><tr><th>Model</th><th>Raw</th><th>Best affine</th><th>Replace singles</th><th>Calibrated + model</th></tr></thead><tbody id="errors"></tbody></table></div>
<p>These output changes leave the roles of the training data and model architecture open.</p></section>
<section>
<small>04C &nbsp; Geneformer and two simple controls</small>
<h2>How much does the prediction task matter?</h2>
<p>Keep the representation fixed and fit the last linear layer. It can predict the full response or start with measured single effects and predict the remaining error. Calibration here uses only the 62 training doubles. Each column uses the same validation procedure to select its penalty. The gene panel above applies here too.</p>
<label>Score <select id="decodeScore"><option value="loss">Squared L2</option><option value="mean_l2">L2</option><option value="pearson">Pearson Δ</option><option value="equal_pair_loss">Squared L2 · equal pair weights</option></select></label>
<p id="direction" aria-live="polite"></p>
<div class="grid" id="references"></div><br>
<div class="scroll"><table class="decoder-table"><thead><tr><th>Features</th><th>Full response</th><th>From sum</th><th>From calibrated sum</th></tr></thead><tbody id="readouts"></tbody></table></div>
<p>The original Geneformer value uses the published penalty. The table uses validation choices. Comparisons describe one benchmark with five overlapping splits. These readout comparisons leave neural weights unchanged.</p></section>
<section>
<small>04D &nbsp; Matched neural comparisons</small>
<h2>Does a pretrained checkpoint help?</h2>
<p>These new Geneformer runs use the same 1,000 genes and five overlapping splits. Each initialization gets the same cells and training budget. Classification accuracy was low under the shortened training schedule. Frozen runs omit that step.</p>
<label>Encoder <select id="regime"><option value="tuned_128">Short fine-tuning · 128 tokens</option><option value="frozen_128">Frozen · 128 tokens</option><option value="frozen_512">Frozen · 512 tokens</option></select></label><br>
<label>Readout <select id="task"><option value="cls_full">CLS · full response</option><option value="cls_calibrated">CLS · calibrated residual</option><option value="target_full">Target states · full response</option><option value="target_calibrated">Target states · residual</option></select></label><br>
<label>Penalty <select id="search"><option value="0">Initial validation grid</option><option value="1">Wider validation grid</option><option value="2">Shared validation choice</option></select></label>
<p id="weight-result" aria-live="polite"></p>
<div class="grid" id="weight-card"></div>
<p>Lower squared L2 is better. The wider search adds weaker penalties after all 15 randomly initialized fits in the main comparison hit the initial lower limit. CLS summarizes the sequence. Target states average only the affected gene positions.</p>
<h2>What happens with the archived model?</h2>
<p>Keep the original output layer fixed and give it a combination of the two single representations. The combination is fitted on training pairs. The model’s mean loss falls from {archived['fixed_penalty']['direct']:.3f} to {archived['fixed_penalty']['recombined']:.3f}. Recombining features during both training and prediction and retuning the final regression gives {archived['primary']['loss']['both']:.3f}.</p>
<p>Across {alias['pairs']} distinct Norman pairs, the error gap to calibrated addition was smaller when more target names were missing from the reconstructed background vocabulary. This association leaves the effect of restoring a name uncertain.</p>
<h2>Does the model see which genes changed?</h2>
<p>A separate compact network tests the effect of hiding gene labels and changing the training loss. It shares the same initialization, cells and supervised genes across these four conditions. Each number averages 15 paired runs.</p>
<div class="scroll"><table><thead><tr><th>Training loss</th><th>Masked labels</th><th>Visible labels</th></tr></thead><tbody>
<tr><td>Squared</td><td>{factorial['masked_l2']['test']['loss']:.3f}</td><td>{factorial['retained_l2']['test']['loss']:.3f}</td></tr>
<tr><td>Fourth power</td><td>{factorial['masked_l4']['test']['loss']:.3f}</td><td>{factorial['retained_l4']['test']['loss']:.3f}</td></tr>
</tbody></table></div>
<p>The size of each effect applies to this small network. The original scGPT and scFoundation fits used other architectures.</p></section>
<section class="comparison">
<small>04E &nbsp; Other screens</small>
<h2>Does keeping gene labels visible still help?</h2>
<p>The same small network trained separately on each dataset. Every pair had at least 40 cells. The two Dixit time points share some pairs, giving {compact['distinct_pair_labels']} distinct pairs across {compact['pair_contexts']} tests. Each score averages three initializations.</p>
<label>Training loss <select id="crossLoss"><option value="l2">Squared</option><option value="l4">Fourth power</option></select></label>
<p id="crossFinding" aria-live="polite"></p>
<div class="scroll"><table aria-label="Compact network and additive test losses"><thead><tr><th>Screen</th><th>Masked</th><th>Visible</th><th>Additive</th></tr></thead><tbody id="crossRows"></tbody></table></div>
<p>Lower squared L2 wins within each row. The additional-feature test compares measured effects alone with the same model allowing an extra product of pretrained or random gene vectors. Fourth-power training raised test error at both visibility levels in all three panels. Adamson has only three pairs, and the two Dixit panels come from the same experiment.</p></section>
<section class="comparison">
<small>04F &nbsp; Frozen models</small>
<h2>How do pretrained features compare with measured effects?</h2>
<p>The Wessels and Replogle screens each used five folds. A linear model learned from one set of pairs and predicted new pairs. The measured features came from single-gene responses in the same screen.</p>
<div class="grid">
<div>Control cells per screen in the frozen Geneformer pilot<strong>15 of {schedule['datasets']['wessels23']['controls']}</strong></div>
<div>Full training stopped after {status['completed_updates']} updates. Fits completed<strong>{status['completed_fits']} of {planned}</strong></div>
</div>
<label>Comparison <select id="screenModel"><option value="tuned">Geneformer · tuned regression</option><option value="pilot">Geneformer · residual</option><option value="addition">Static scGPT · added to measured effects</option><option value="full">Static scGPT · full response</option><option value="residual">Static scGPT · residual</option></select></label>
<p id="screenFinding" aria-live="polite"></p>
<div class="scroll"><table aria-label="Held-out squared L2 by feature source"><thead><tr><th>Screen</th><th>Pretrained</th><th>Random</th><th>Measured</th></tr></thead><tbody id="screenRows"></tbody></table></div>
<p>Lower squared L2 wins within each row. The additional-feature test compares measured effects alone with the same model allowing an extra product of pretrained or random gene vectors. The pilot kept Geneformer weights fixed. The separate scGPT test used fixed gene vectors. Neither comparison isolates the effect of full model training.</p></section>
<section>
<small>05 &nbsp; Count noise</small><h2>Dispersion and dropout</h2>
<p>Under a negative binomial model, relative variance equals 1/(qμ) + α. These controls affect only the count calculation.</p>
<div class="grid"><label>Captured mean qμ <output id="lmu"></output><input id="mu" type="range" min=".2" max="30" step=".2" value="2"></label>
<label>Dispersion α <output id="la"></output><input type="range" id="a" min="0" max="3" step=".05" value=".2"></label>
</div><div class="grid" id="noise" aria-live="polite"></div><br>
<div class="scroll"><table><thead><tr><th>Cohort</th><th>Species</th><th>Cells</th><th>Singles</th><th>Effective rank</th><th>Top 10</th><th>Dispersion</th></tr></thead><tbody id="cohorts"></tbody></table></div>
<p>The Adamson interaction panel adds {aud['datasets']['adamson2016_epistasis']['n_cells_retained']:,} cells to these cohorts.</p></section>
<section>
<small>06 &nbsp; Pair selection</small><h2>How much does design reduce interaction error?</h2>
<p>Each split uses a common test set of {m3['n_sealed_test_per_split']} pairs. Columns report mean MSE reduction over {m3['n_splits']} overlapping splits. In a separate leave-one-pair-out comparison, adding STRING and Reactome features changed the reduction by {m5['loocv_oracle_comparison']['delta_mse_red_best_pp']:+.2f} percentage points.</p>
<div class="scroll"><table><thead><tr><th>Budget</th><th>D-optimal</th><th>Top magnitude</th><th>Unit norm</th><th>Random</th></tr></thead><tbody id="design"></tbody></table></div>
</section></main>
<script>
const data = {json.dumps(payload, allow_nan=False)};
""" + """
const byId = id => document.getElementById(id);
const fmt = x => x.toFixed(3);
const render = (id, rows) => byId(id).innerHTML = rows.map(row =>
  '<tr>' + row.map(value => '<td>'+value+'</td>').join('') + '</tr>').join('');
const cards = (id, cells) => byId(id).innerHTML = cells.map(([name, value]) =>
  '<div>'+name+'<strong>'+value+'</strong></div>').join('');
function calculate(){
  const [e,b,m,mu,a] = ['e','b','m','mu','a'].map(id=>{
    const v = Number(byId(id).value);
    byId('l'+id).value = id === 'm' ? v : v.toFixed(2);
    return v;
  });
  const d1 = data.sim.d_lin, d2 = data.sim.d_nl;
  const r1 = e + d1/m, r2 = b + d2/m;
  cards('risk', [['Risk · '+d1+' coefficients',fmt(r1)],['Risk · '+d2+' coefficients',fmt(r2)],
    ['Theoretical crossover',e>b ? ((d2-d1)/(e-b)).toFixed(2) : 'None finite'],
    ['Lower risk at m = '+m,Math.abs(r1-r2)<1e-10 ? 'Tie' : r1<r2 ? 'Small model' : 'Large model']]);
  const c = +byId('c').value, t = +byId('t').value;
  byId('lc').value = c.toFixed(3);
  byId('lt').value = t;
  const gap = 1/t+1-2*c;
  cards('counter',[['Expected loss difference',gap.toFixed(4)],
    ['Theoretical crossover',c>.5 ? (1/(2*c-1)).toFixed(2) : 'None finite'],
    ['Lower loss at m = '+t,Math.abs(gap)<1e-10 ? 'Tie' : gap<0 ? 'Transfer' : 'Additive']]);
  const dropout = a ? (1+a*mu)**(-1/a) : Math.exp(-mu);
  cards('noise',[['Relative variance',fmt(1/mu+a)],['Predicted dropout',(100*dropout).toFixed(2)+'%']]);
}
const names = {geneformer:'Geneformer',scgpt:'scGPT',gears:'GEARS',scbert:'scBERT',scfoundation:'scFoundation',uce:'UCE',cpa:'CPA'};
function readoutTable(){
  const score = byId('decodeScore').value, panel = byId('panel').value;
  const get = k=>fmt(data.decoders[panel][k][score]);
  byId('direction').textContent = data.losses[panel].n+' genes · '+(score==='pearson'?'Higher is better':'Lower is better');
  cards('references',[['Original Geneformer',get('geneformer_full_original')],['Measured sum',get('additive')],['Calibrated sum',get('calibrated')]]);
  render('readouts',[['Geneformer','geneformer'],['Gene identities','identity'],['Measured effects','measured']].map(
    ([name,key])=>[name,get(key+'_full'),get(key+'_additive'),get(key+'_calibrated')]));
}
byId('decodeScore').addEventListener('change',readoutTable);
function errorTable(){
  readoutTable();
  const p = data.losses[byId('panel').value];
  byId('panel-baseline').textContent = p.n+' genes · Raw additive '+fmt(p.additive)+' · Calibrated additive '+fmt(p.calibrated);
  render('errors',p.methods.map(([name,...values])=>[names[name],...values.map(fmt)]));
}
byId('panel').addEventListener('change',errorTable);
errorTable();
function weightTable(){
  const group = data.trials[byId('regime').value][byId('task').value], k=Number(byId('search').value);
  const a=group.pretrained[k], b=group.random[k];
  const cells=[['Pretrained',fmt(a)],['Fresh initialization',fmt(b)]];
  if(group.permuted && k!==2) cells.push(['Shuffled pretrained IDs',fmt(group.permuted[k])]);
  cards('weight-card',cells);
  byId('weight-result').textContent=(a<b?'Pretrained':'Fresh initialization')+' has lower average loss by '+fmt(Math.abs(a-b))+'.';
}
['regime','task','search'].forEach(id=>byId(id).addEventListener('change',weightTable));
weightTable();
function comparisonTable(id,rows){
  render(id,rows.map(([screen,values])=>[
    screen.name+'<span>'+screen.pairs+' pairs</span>',...values.map(x=>id==='screenRows'?x.toFixed(4):fmt(x))
  ]));
  Array.from(byId(id).rows).forEach((row,i)=>{
    const values=rows[i][1];
    row.cells[1+values.indexOf(Math.min(...values))].classList.add('better');
  });
}
function crossTable(){
  const key=byId('crossLoss').value;
  comparisonTable('crossRows',data.external.panels.map(s=>[s,[...s[key],s.additive]]));
  byId('crossFinding').textContent=key==='l2'
    ? 'Visible labels lowered error in all three panels. Simple addition performed best in Adamson.'
    : 'Masking lowered error at both Dixit time points. Visible labels helped in Adamson. Simple addition beat both versions in all three panels.';
}
function screenTable(){
  const key=byId('screenModel').value;
  const headers=byId('screenRows').closest('table').tHead.rows[0].cells;
  (key==='addition'?['+ scGPT','+ Random','Measured alone']:['Pretrained','Random','Measured']).forEach((label,i)=>headers[i+1].textContent=label);
  comparisonTable('screenRows',data.external.screens.map(s=>[s,s[key]]));
  byId('screenFinding').textContent={
    addition:'Adding static scGPT products gave no gain on either primary partition. Across 20 alternative partitions of the same pairs, K562 improved 16 times and THP-1 improved three times.',
    tuned:'With the regression penalty selected on validation pairs, pretrained weights beat random weights in THP-1 only. Measured singles are a separate direct regression reference.',
    pilot:'The pilot predicted the remaining error after calibrating the sum of single effects. Pretrained features beat random features in Wessels. The order reversed in Replogle.',
    full:'For the full response, measured features gave the lowest error in both screens. Random scores average 99 fresh initializations.',
    residual:'After calibrating the sum of single effects, measured features still led in both screens. Random scores average 99 fresh initializations.'
  }[key];
}
byId('crossLoss').addEventListener('change',crossTable);
byId('screenModel').addEventListener('change',screenTable);
crossTable();
screenTable();
function modelTable(){
  const key = byId('metric').value, tab = data.metrics[key];
  byId('baseline').textContent = 'Additive mean '+tab.baseline_mean.toFixed(4)+
    (key==='l2' ? ' · Gain is additive error minus model error.' : ' · Gain is model correlation minus additive correlation.');
  render('models',Object.entries(tab.models).map(([k,v])=>[names[k],fmt(v.mean),fmt(v.low_gain),
    fmt(v.high_gain),v.high_wins+'/'+data.high,fmt(v.high_minus_low),
    v.high_minus_low_ci95.map(fmt).join(' to '),fmt(v.high_minus_low_holm_p)]));
}
render('curves',data.curves.map(c=>[c.m_cells_per_arm,c.lin_mse_mean.toFixed(6),c.bilinear_mse_mean.toFixed(6),
  c.paired_difference_mean.toFixed(6),c.bilinear_wins_draws+'/'+c.n_draws]));
render('cohorts',data.cohorts.map(c=>[c.cohort,c.species,c.n_cells.toLocaleString('en-US'),c.n_singles,
 c.r_eff.toFixed(2),c.top10_var_pct.toFixed(1)+'%',fmt(c.nb_alpha)]));
render('design',data.design.map(d=>[d.budget_B,...['d_opt','top_mag_heur','unit_norm_d_opt','random']
  .map(k=>d[k+'_mse_red_mean'].toFixed(2)+'%')]));
document.querySelectorAll('input').forEach(el=>el.addEventListener('input',calculate));
byId('metric').addEventListener('change',modelTable);
calculate();
modelTable();
</script></body></html>
"""
    INTERACTIVE.mkdir(parents=True, exist_ok=True)
    (INTERACTIVE / "explorer.html").write_text(html, encoding="utf-8")


if __name__ == "__main__":
    main()
