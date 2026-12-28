"""Crosswalk human semantic decisions with checked declarations and actual kernel references."""
from pathlib import Path
import csv,json,collections,re
from verify_lean import signature
R=Path(__file__).resolve().parents[1]
F=R/'formal_verification'
def write(name,rows):
    (F/(name+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2)+'\n')
    with (F/(name+'.csv')).open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=rows[0]); w.writeheader()
        for row in rows:w.writerow({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(dict,list)) else v for k,v in row.items()})
claims="""A1 majority_ratio share_formula majority empty_first empty_second no_events integrated_majority finite_majority
A2 ppv_bound bayes test_domain law_margins
A3 auc_mono calibrated_then_not
A4 slope_error slope_sign slope_independent differential_inflation
A5 missing_sharp case_only missing_none missing_complete selection_sharp missing_decomposition above_sharp
A6 cif_finite cause_hazards cif_infinite cif_total cif_nonnegative cif_reversal_finite competing_risk_ranking_reversal
A7 potential_reversal untreated_not_benefit
A8 sharp robust cliff midpointOptimal
A9 joint_sensitivity sensitivity_laws robust_above critical_odds
A10 sharp_completion monotone
B1 point_law_iff observational_equivalence_iff
B2 trace_equal scalar_distinct unit_states brugada_non_identifiability_counterexample
B3 strip_iff
B4 mixture_law unequal_second_moment
B5 rank_mod_nuisance rank_two_iff noise_bound inverse_error nonlinear_fold
B6 causal_laws
B7 interval_repeats sharp_moments sharp_repeats
B8 full_overlap_iff pure_coupled_iff no_uniform_test
B9 relabel_bound split_auc attained_groups
B10 panel_iff
B11 affine_panel_iff icc_excludes_constant min_repeats_persistence
B12 delta4_four_repeats_recovery delta4_eq_zero_iff_two_point delta4_affine_invariant delta4_nonneg delta4_refutes_two_subgroups
B13 bivariate_cross_visit_cancellation single_mechanism_det_zero pure_subgroups_cov_nonpos cross_visit_coexistence_witness
B14 unknown_crosstalk_cov_equivalence severity_mimics_any_law
B15 h6_singular_of_pure_subgroups h6_four_visits_recovery h6QuadForm_nonneg h6QuadForm_eq_zero_iff
B16 perturbation_identifies_mixing_columns nullvector_recovers_mixing_slopes
U1 target_iff half_gap law_gap"""
refs={i:names for i,*names in map(str.split,claims.splitlines())}
reviews={r['claim_id']:r for r in csv.DictReader((R/'independent_reviews/semantic.csv').open())}
spec={l.split(' | ')[0]:(idx,l.split(' | ')[1]) for idx,l in enumerate((R/'mathematics/specification.md').read_text().splitlines(),1) if ' | ' in l}
assert spec.keys()==refs.keys() and set(refs)-set(reviews)=={'A10','B10','B11','B12','B13','B14','B15','B16'}
log=(F/'audits/clean_build.log').read_text()
assert 'Build completed successfully' in log and log.strip().endswith('exit 0') and 'warning:' not in log and 'error:' not in log
rows=json.loads((F/'audits/axioms.json').read_text())
D={r['name'].split('.')[-1]:r for r in rows}
assert len(rows)==len(D)==log.count('depends on axioms:')+log.count('does not depend on any axioms')
names={r['name'] for r in rows}
edges={l.split()[1]:l.split()[2:] for l in log.splitlines() if l.startswith('EDGE ')}
def deps(name):
    todo=list(edges[name]); seen=set(); result=set()
    while todo:
        key=todo.pop()
        if key in seen:continue
        seen.add(key)
        if key in names:result.add(key)
        else:todo.extend(edges.get(key,[]))
    return sorted(result)
head={v[0]:k for k,v in refs.items()}
proofs=[];matrix=[];graph=['digraph Claims {','rankdir=LR;']
for k,r in D.items():
    cert=k.endswith('_certificate') or k in ['oregon','finland','profid','ppv_example']
    kind='principal' if k in head else ('certificate' if cert else 'supporting')
    path=F/r['file']
    assert (str(path.relative_to(F)) in log and __import__('hashlib').sha256(path.read_bytes()).hexdigest() in log)
    assert r['name'] in edges and set(r['axioms'])<={'propext','Classical.choice','Quot.sound'}
    # Extract the declaration header even for term-style proofs.
    header=signature(path,r['line'])
    r['statement']=header
    proofs.append(dict(id=head.get(k,'Lean.'+r['name']),role=kind,**r,dependencies=deps(r['name']),build='exit 0',review='kernel, scripts/verify_lean.py and scripts/matrix.py',status='verified as stated'))
    graph.append('"'+r['name']+'";')
    for d in deps(r['name']):graph.append(f'"{r["name"]}" -> "{d}";')
for i,need in refs.items():
    rev=reviews.get(i,{}); loc,claim=spec[i]
    report='independent_reviews/final_'+('A' if i.startswith('A') else 'B')+'.md'
    assert i in (R/report).read_text() or rev['v2_semantic']=='match'
    if rev:assert rev['v2_semantic']=='match'
    paper=next((R/'manuscripts').glob('paper_'+('A' if i.startswith('A') else 'B')+'_*.tex'))
    markers={'A3':'A3--A4','A4':'A3--A4','A6':'A6--A7','A7':'A6--A7','B1':'B1--B2','B2':'B1--B2','B3':'B3--B4','B4':'B3--B4'}
    line=next(j for j,l in enumerate(paper.read_text().splitlines(),1) if re.search(r'[({]'+markers.get(i,i)+r'[)}]',l))
    decl=[D[n]['name'] for n in need]
    for name in decl:graph.append(f'"{i}" -> "{name}" [color=blue];')
    matrix.append(dict(claim_id=i,source=f'{paper.relative_to(R)}:{line}',spec=f'mathematics/specification.md:{loc}',informal_statement=claim,
        exact_scope=rev.get('v2_scope',claim),declarations=decl,locations=[D[n]['file']+':'+str(D[n]['line']) for n in need],
        formal_dependencies=sorted({d for name in decl for d in deps(name)}),axiom_audit=sorted({a for n in need for a in D[n]['axioms']}),
        reviewer=report+(' + independent_reviews/semantic.csv' if rev else ''),revision=rev.get('revision','new'),build='clean exit 0',status='fully verified',missing_work='none within specification',limitation=rev.get('risk_or_fix','See '+report),v1_source=rev.get('v1_tex','NA'),v1_scope=rev.get('v1_assessment','NA'),v1_declarations=rev.get('v1_lean','NA'),v1_status=rev.get('v1_semantic','new')))
write('formal_verification_matrix',matrix);write('audits/declarations',proofs)
(R/'mathematics/dependencies.dot').write_text('\n'.join(graph+['}'])+'\n')
def breakdown(n,p=0):return dict(total=n,fully_verified=n-p,partial=p,unformalized=0,withdrawn=0)
v1=collections.Counter(r['v1_status'] for r in matrix)
roles=collections.Counter(r['role'] for r in proofs)
assert v1=={'match':4,'partial':10,'new':13} and roles['principal']==len(matrix)
summary=dict(original_at_baseline=breakdown(v1['match']+v1['partial'],v1['partial']),final=breakdown(len(matrix)),supporting=breakdown(roles['supporting']),certificates=breakdown(roles['certificate']),policy='Baseline frozen. Revisions never repair historical scores. One anchor per final unit. Other declarations, including legacy specializations, counted once as support or arithmetic. No clinical or originality claims scored.',declarations=len(rows),modules=len(set(r['file'] for r in rows)))
(R/'results/theorem_status_table.json').write_text(json.dumps(summary,indent=2)+'\n')
print(summary)
