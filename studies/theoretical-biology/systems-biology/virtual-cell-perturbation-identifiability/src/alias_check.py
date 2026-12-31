"""Observational check of Geneformer background alias filtering on the Norman archive.

First average split appearances of each held-out pair. The predictive check
estimates error trends on validation pairs within each split, then tests
those predictions on its disjoint test pairs. No encoder or decoder is trained.
"""
from collections import Counter

import numpy as np
import pandas as pd

from src.common import DATA, RESULTS, read_json, sha256_file, write_json
from src.composition_trial import DATAFILE, substitution
from src.full_inputs import META
from src.geneformer_trial import HASHES, REV
from src.module9_readout_interventions import make_design, sq
from src.prepare_readouts import BUNDLE, MANIFEST, N, V

OUTPUT = RESULTS / "module11_alias.json"
REPS, SEED = 20000, 20261231
# Offline copy of src.full_inputs.match_symbols' January 2025 audit. The
# full-input preparation can independently verify it against the dictionaries.
MISSING = frozenset("""
ARID1A ATL1 BAK1 BCORL1 BPGM CBFA2T3 CBL CDKN1B CEBPA CEBPE CELF2 CKS1B CNN1
COL1A1 COL2A1 CSRNP1 EGR1 ETS2 FEV FOSB FOXA1 FOXA3 FOXL2 GLB1L2 HK2 HNF4A
HOXA13 HOXB9 IKZF3 JUN KIF2C KLF1 KMT2A LHX1 MAML2 MAP2K3 MAP2K6 MAP4K3
MAP4K5 MAP7D1 MAPK1 NCL PLK4 POU3F2 PTPN1 PTPN12 PTPN13 PTPN9 RHOXF2 RUNX1T1
S1PR2 SET SLC38A2 SLC4A1 SNAI1 TGFBR2 TMSB4X TP73 TSC22D1 UBASH3A UBASH3B
ZBTB1 ZBTB25
""".split())
OUTCOMES = ("excess", "recomposition_gain")
ADJUST = ("single_signal", "pair_cells", "single_cells", "degree")


def count(pair):
    return sum(g in MISSING for g in pair.split("+"))


def diagnostic(val_x, val_y, test_x, test_y):
    """Can alias count forecast the next pair's loss difference?"""
    dx = val_x-val_x.mean()
    slope = dx @ (val_y-val_y.mean()) / (dx @ dx)
    null = test_y-val_y.mean()
    adjusted = null-slope*(test_x-val_x.mean())
    return slope, null**2, adjusted**2


def observations(b, cells, archived, panel):
    names, models = b["conditions"], list(b["models"])
    degrees = Counter(g for key in names if "+" in key for g in key.split("+"))
    frames, checks = [], []
    for split, order in enumerate(b["order"]):
        keys = names[order]
        truth = b["truth"][order][:,panel].astype(float)
        y = truth[:N]
        ctrl, _, additive, base, _, _ = make_design(keys, y)
        a = b["operators"][split]
        gram = np.linalg.solve((np.eye(N)-a[:N]).T, a.T).T
        matrix, _, _ = substitution(keys, (gram[:N]+gram[:N].T)/2)
        direct = (a+1/N) @ y
        # Apply the training-only feature substitution through the exact
        # original linear decoder, preserving its original penalty/intercept.
        recomposed = matrix @ direct[:N]
        primary = truth.shape[1]==1000
        actual = sq(direct[N:]-truth[N:])
        repaired = sq(recomposed[N:]-truth[N:])
        calibrated = sq(base[N:]-truth[N:])
        if primary:
            recorded = archived[split]["fixed_penalty"]
            if not (np.allclose(actual, b["squared_errors"][split, models.index("geneformer"), N:],
                                atol=1e-8, rtol=0)
                    and np.allclose(actual[V:], recorded["direct"], atol=1e-8, rtol=0)
                    and np.allclose(repaired[V:], recorded["recombined"], atol=1e-8, rtol=0)):
                raise ArithmeticError("Archived losses did not reproduce")
        x = np.array([count(k) for k in keys[N:]])
        data = dict(pair=keys[-V:], split=split+1, missing=x[V:], direct=actual[V:],
                    recomposed=repaired[V:], calibrated=calibrated[V:],
                    single_signal=np.log1p(sq(additive[-V:]-ctrl)),
                    pair_cells=np.log([cells[k] for k in keys[-V:]]),
                    single_cells=[sum(np.log(cells[g]) for g in k.split("+")) for k in keys[-V:]],
                    degree=[sum(np.log(degrees[g]) for g in k.split("+")) for k in keys[-V:]])
        if primary:
            for k in ("gears", "scgpt"):
                data[k+"_excess"] = b["squared_errors"][split, models.index(k),-V:]-calibrated[V:]
        slopes = {}
        for tag,outcome in zip(OUTCOMES, (actual-calibrated,actual-repaired)):
            slope, null, adjusted = diagnostic(x[:V], outcome[:V], x[V:], outcome[V:])
            data[tag] = outcome[V:]
            data[tag+"_null"] = null
            data[tag+"_forecast"] = adjusted
            slopes[tag] = slope
        checks.append(slopes)
        frames.append(pd.DataFrame(data))
    return pd.concat(frames, ignore_index=True), checks


def summarize(frame, checks, genes):
    # First average repeated appearances, including their squared forecast errors.
    table = frame.groupby("pair").mean(numeric_only=True)
    by_name = {g:i for i,g in enumerate(genes)}
    edges = np.array([[by_name[g] for g in k.split("+")] for k in table.index])
    x = table.missing.to_numpy()
    known = np.array([g in MISSING for g in genes],dtype=int)
    if not np.array_equal(known[edges].sum(axis=1),x):
        raise ValueError("Inconsistent missing-gene count")
    measures = ["direct","calibrated","recomposed",*OUTCOMES]
    controls = [k for k in ("gears_excess","scgpt_excess") if k in table]
    groups = {}
    for value,group in table.groupby("missing"):
        groups[str(int(value))] = dict(pairs=len(group),
            pair_splits=(frame.missing==value).sum(),
            means=group[measures+controls].mean().to_dict(),
            medians=group[list(OUTCOMES)].median().to_dict(),
            recomposition_better=(group.recomposition_gain>0).sum())
    # One permutation per gene, shared across every occurrence of that gene.
    # This preserves pair membership and the count of flagged targets.
    rng = np.random.default_rng(SEED)
    perm = rng.permuted(np.broadcast_to(known, (REPS,len(known))), axis=1)
    draws = perm[:,edges[:,0]] + perm[:,edges[:,1]]
    draws = draws - draws.mean(axis=1,keepdims=True)
    def slope(a,v):
        c = a-a.mean()
        return c @ (v-v.mean())/(c @ c)
    analyses = {}
    for tag in [*OUTCOMES,*controls]:
        y = table[tag].to_numpy()
        point = slope(x,y)
        design = np.column_stack([np.ones(len(x)),x,table[list(ADJUST)]])
        adj = np.linalg.lstsq(design,y,rcond=None)[0][1]
        null = (draws @ y)/np.einsum("ij,ij->i", draws, draws)
        loo, matched = [], []
        for j in np.unique(edges):
            keep = (edges!=j).all(axis=1)
            loo.append(slope(x[keep],y[keep]))
            # Compare partners with different flags at fixed first target.
            if np.ptp(x[~keep])>0:
                matched.append(slope(x[~keep],y[~keep]))
        result = dict(per_missing_target=point, adjusted=adj, leave_one_gene_range=[min(loo),max(loo)],
                      one_vs_two_slope=slope(x[x>0],y[x>0]),
                      shared_target_count=len(matched), shared_target_mean_slope=np.mean(matched),
                      shared_target_median_slope=np.median(matched),
                      shuffled_gene_slope_95pct=np.quantile(null,[.025,.975]),
                      two_sided_shuffle_fraction=(1+(abs(null)>=abs(point)).sum())/(1+REPS))
        if tag in OUTCOMES:
            naive, forecast = table[tag+"_null"].mean(), table[tag+"_forecast"].mean()
            result.update(validation_slopes=[r[tag] for r in checks], test_mse_intercept=naive,
                          test_mse_with_alias_count=forecast, fractional_mse_gain=1-forecast/naive)
        analyses[tag] = result
    return dict(pairs=len(table), pair_splits=len(frame), represented_genes=len(np.unique(edges)),
                group=groups, equal_pair_means=table[measures].mean().to_dict(), trends=analyses)


def main():
    manifest = read_json(MANIFEST)
    if sha256_file(BUNDLE)!=manifest["sha256"]:
        raise ValueError("Unverified readout bundle")
    if META.exists():
        generated = read_json(META)
        if (generated["revision"]!=REV or set(generated["mapping"]["lost_symbols"])!=MISSING
                or generated["benchmark_sha256"]!=manifest["sha256"]):
            raise ValueError("Rerun the background mapping audit")
    archived = read_json(DATAFILE)["runs"]["archived"]
    inputs = DATA / "norman_input_checks.json"
    cells = read_json(inputs)["cells_per_condition"]
    out = dict(
        scope="Post hoc observational check of the January 2025 mapping reconstruction in archived Norman predictions.",
        caveat="Mapping flags are fixed gene attributes. Pairs share genes and folds. Relabeling is descriptive and cannot identify the effect of restoring a token.",
        expectation="If lost background targets explain the failure, excess loss should rise with their count. A larger recomposition gain would implicate the pair representation.",
        metric="Squared L2. Excess is direct minus train-calibrated additive loss. Gain is direct minus recomposed loss at fixed decoder and penalty.",
        weighting="Mean test outcomes within each distinct pair, then one vote per pair.",
        forecast="Each fold fits a linear loss-difference trend on 31 validation pairs. Positive fractional MSE gain beats the validation mean on 31 test pairs.",
        adjustments="OLS includes log1p squared additive shift, log pair cell count, summed log single counts and summed log target frequencies across all 124 pairs.",
        shared_target="Fix a target and compare partners by their alias flag. Average over targets with both types of partner.",
        controls="GEARS and scGPT use other input pipelines. Their excess losses provide comparison trends for pair difficulty.",
        gene_shuffle=dict(repetitions=REPS,seed=SEED,scheme="Permute the 63 flags over 100 targets, preserving the pair graph"),
        sources=dict(geneformer_revision=REV,dictionary=HASHES["geneformer/ensembl_mapping_dict_gc95M.pkl"],
                     readout_sha256=manifest["sha256"],composition_sha256=sha256_file(DATAFILE),
                     input_checks_sha256=sha256_file(inputs)),
        background_absent=sorted(MISSING))
    with np.load(BUNDLE,allow_pickle=False) as b:
        genes = sorted(g for g in b["conditions"] if g!="ctrl" and "+" not in g)
        if len(genes)!=100 or len(MISSING)!=63 or not MISSING<=set(genes):
            raise ValueError("Unexpected aliases")
        for key,panel in [("primary",np.arange(1000)),
                          ("exclude_targets",np.flatnonzero(~np.isin(b["genes"][:1000],genes)))]:
            frame,checks = observations(b,cells,archived,panel)
            out[key] = dict(n_genes=len(panel), **summarize(frame,checks,genes))
    write_json(OUTPUT,out)
    return out


if __name__=="__main__":
    main()
