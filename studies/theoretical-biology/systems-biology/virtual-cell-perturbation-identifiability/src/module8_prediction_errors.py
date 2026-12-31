"""Accounting and validation-only output interventions on archived Norman predictions."""

from __future__ import annotations

import numpy as np
import pandas as pd

from src.common import DATA, RESULTS, read_json, sha256_file, write_json
from src.prepare_prediction_moments import METADATA, MOMENTS, DECODER_DATA
from src.decoder_diagnostics import evaluate_decoder_checks

Y, A, P, I = np.eye(4)  # observed, additive, model, model second difference
METHODS = {"geneformer": "Geneformer", "scgpt": "scGPT", "scfoundation": "scFoundation",
           "scbert": "scBERT", "uce": "UCE", "gears": "GEARS", "cpa": "CPA"}


def sq(g, d):
    """Mean squared Euclidean norm from raw second moments."""
    return d @ g @ d


def decompose(g, mean, pred, centered=None):
    """Exact split of test loss for one fixed predictor. No predictive fitting."""
    if centered is None:
        centered = g-mean
    bias = sq(mean, pred-Y)
    variance, signal = sq(centered, pred), sq(centered, Y)
    cross = pred @ centered @ Y
    scale = cross/variance if variance > 0 else 0.
    residual = sq(centered, scale*pred-Y)
    scale_cost = sq(centered, (1-scale)*pred)
    loss = sq(g, pred-Y)
    if not np.isclose(loss, bias+residual+scale_cost, atol=1e-8, rtol=1e-10):
        raise ArithmeticError("Error decomposition failed")
    return dict(loss=loss, mean_offset=bias, scale_cost=scale_cost, residual=residual,
                centered_variance_ratio=variance/signal, optimal_scale=scale,
                centered_correlation=cross/np.sqrt(variance*signal) if variance > 0 else 0.)


def fit(g, *directions):
    x = np.stack(directions, axis=1)
    # Normalize units before rank decisions. Some predictors vary very little.
    norms = np.sqrt(np.maximum(np.diag(x.T @ g @ x), 0.))
    x = x / np.where(norms > 0, norms, 1.)
    return x @ np.linalg.pinv(x.T @ g @ x, rcond=1e-12) @ (x.T @ g @ Y)


def validation_rules(val):
    # Every estimated coefficient depends only on the matching validation split.
    d = P - A
    lam = np.clip((d @ val @ (Y-A))/sq(val, d), 0, 1) if sq(val, d) > 1e-14 else 0.
    return dict(additive=A, raw=P, model_main_only=P-I, measured_main_plus_interaction=A+I,
                blend=A+lam*d, scaled_additive=fit(val, A), scaled_model=fit(val, P),
                additive_and_model=fit(val, A, P), additive_and_interaction=fit(val, A, I))


def profile_rule(centered, joint_mean, *directions):
    """Validation-fitted per-gene intercept and global slopes, applied to held-out pairs."""
    coeff = fit(centered[0], *directions)
    # Error = centered test error + (mean test error - mean validation error).
    diff = coeff-Y
    return sq(centered[1], diff) + sq(joint_mean, np.r_[-diff, diff])


def evaluate(val_rows, test_rows, joint_mean, centered):
    val, test = val_rows.mean(axis=0), test_rows.mean(axis=0)
    t_mean = joint_mean[4:, 4:]
    additive, raw = (decompose(test, t_mean, p, centered[1]) for p in (A, P))
    costs = {k: raw[k]-additive[k] for k in ("loss", "mean_offset", "scale_cost", "residual")}
    rules = validation_rules(val)
    rows = {name: sq(test_rows, rule-Y) for name, rule in rules.items()}
    contrast = dict(cost=sq(test, I), alignment=2*I @ test @ (Y-A),
                    gain=sq(test, A-Y)-sq(test, A+I-Y))
    if not np.isclose(contrast["alignment"]-contrast["cost"], contrast["gain"], atol=1e-8):
        raise ArithmeticError("Incorrect second difference")
    calibrated = {name: profile_rule(centered, joint_mean, *directions) for name, directions in
                  {"model": (P,), "additive": (A,), "both": (A, P), "additive_interaction": (A, I)}.items()}
    output = dict(raw=raw, additive=additive, excess=costs, contrast=contrast,
                  coefficients=rules, squared_l2={k: x.mean() for k, x in rows.items()},
                  mean_l2={k: np.sqrt(np.maximum(x, 0)).mean() for k, x in rows.items()},
                  with_validation_intercept=calibrated)
    return output, rows


def summary(folds, rows, subset):
    def average(key):
        return {k: np.mean([fold[key][k] for fold in folds]) for k in folds[0][key]}
    output = {key: average(key) for key in ["raw", "additive", "excess", "contrast", "squared_l2",
                                            "mean_l2", "with_validation_intercept"]}
    for key, group in (("equal_pair", rows), ("signal_matched", rows[rows.pair.isin(subset)])):
        x = group.drop(columns="seed").set_index("pair")
        output[key] = {"n_pairs": x.index.nunique(), "n_rows": len(x),
                       "squared_l2": x.groupby(level=0).mean().mean().to_dict(),
                       "mean_l2": np.sqrt(x.clip(lower=0)).groupby(level=0).mean().mean().to_dict()}
    output["split_wins"] = {
        "best_affine_model_beats_raw_additive": sum(f["raw"]["residual"] < f["additive"]["loss"]
                                                   for f in folds)}
    for key, lhs, rhs in [
        ("squared_l2", "measured_main_plus_interaction", "raw"),
        ("squared_l2", "measured_main_plus_interaction", "additive"),
        ("squared_l2", "scaled_additive", "additive"),
        ("squared_l2", "additive_and_model", "scaled_additive"),
        ("squared_l2", "additive_and_interaction", "scaled_additive"),
        ("with_validation_intercept", "both", "additive"),
        ("with_validation_intercept", "additive_interaction", "additive"),
    ]:
        output["split_wins"][key+"_"+lhs+"_beats_"+rhs] = sum(
            f[key][lhs] < f[key][rhs] for f in folds)
    output["splits"] = folds
    return output


def evaluate_panel(panel):
    subset = set(pd.read_csv(DATA / "norman_matched_benchmark.csv").pair_canon)
    benchmark = read_json(RESULTS / "module6_foundation_models_audit.json")["matched_metrics"]["l2"]
    models, pair_outputs = {}, []
    with np.load(MOMENTS, allow_pickle=False) as data:
        gram, means, keys = data[panel+"_gram"], data[panel+"_means"], data["pairs"]
        centered = data[panel+"_centered"]
        counts = data[panel+"_n_genes"]
        if len(set(counts)) != 1:
            raise ValueError("Mismatched panel sizes")
        if (gram.shape != (5, 2, 7, 31, 4, 4) or list(data["splits"]) != ["val", "test"]
                or set(data["models"]) != set(METHODS)):
            raise ValueError("Unexpected benchmark structure")
        for j, model in enumerate(data["models"].tolist()):
            parts, tables = [], []
            for s, seed in enumerate(data["seeds"]):
                if set(keys[s, 0]) & set(keys[s, 1]):
                    raise ValueError("Overlap between validation and test")
                part, errors = evaluate(gram[s, 0, j], gram[s, 1, j], means[s, j], centered[s, :, j])
                parts.append(dict(seed=seed, **part))
                tables.append(pd.DataFrame(dict(pair=keys[s, 1], seed=seed, **errors)))
            rows = pd.concat(tables, ignore_index=True)
            out = summary(parts, rows, subset)
            match = out["signal_matched"]["mean_l2"]
            if panel == "primary" and not (np.isclose(match["raw"], benchmark["models"][model]["mean"], atol=1e-8, rtol=0)
                    and np.isclose(match["additive"], benchmark["baseline_mean"], atol=1e-8, rtol=0)):
                raise ArithmeticError("Reconstructed errors disagree with the matched audit")
            models[model] = out
            pair_outputs.append(rows.assign(model=model))
            print(f"{model:13} raw {out['raw']['loss']:.3f} | additive {out['additive']['loss']:.3f} | "
                  f"best affine {out['raw']['residual']:.3f} | "
                  f"measured singles + contrast {out['squared_l2']['measured_main_plus_interaction']:.3f}")
    if panel == "primary":
        pd.concat(pair_outputs).to_csv(DATA / "norman_output_interventions.csv", index=False,
                                       float_format="%.12g")
    else:
        for record in models.values():
            record.pop("splits")
    return {"n_rows": len(rows), "n_pairs": rows.pair.nunique(), "n_seeds": len(parts),
            "n_genes": counts[0], "models": models}


def main():
    source = read_json(METADATA)
    if sha256_file(MOMENTS) != source["moments_sha256"]:
        raise ValueError("Prediction moment checksum mismatch")
    if sha256_file(DECODER_DATA) != source["decoder_sha256"]:
        raise ValueError("Decoder sensitivity checksum mismatch")
    decoder = evaluate_decoder_checks(read_json(DECODER_DATA))
    panels = {}
    for panel in source["panels"]:
        print("Module 8.", panel)
        panels[panel] = evaluate_panel(panel)
    write_json(RESULTS / "module8_prediction_errors.json", {
        "units": "squared Euclidean loss on the indicated gene panel unless labeled mean_l2",
        "primary_weighting": "equal test pair-seed rows (31 per seed)",
        "check": source, "decoder_sensitivity": decoder, **panels})


if __name__ == "__main__":
    main()
