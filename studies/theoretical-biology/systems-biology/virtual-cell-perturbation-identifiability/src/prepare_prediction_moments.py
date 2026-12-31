"""Reproduce the published scores, then retain compact within-pair dot products."""

from __future__ import annotations

import hashlib
from pathlib import Path
import subprocess
import tempfile

import numpy as np
import pandas as pd

from src.decoder_diagnostics import decoder_check, GRID
from src.common import DATA, ROOT, sha256_file, write_json
from src.module6_foundation_model_benchmark_audit import _canon_pair, ADDITIVE, MODELS

ARCHIVE = "double_perturbation_results_predictions.RDS"
ARCHIVE_URL = f"https://zenodo.org/api/records/16092690/files/{ARCHIVE}/content"
SCORES_URL = "https://pmc-oa-opendata.s3.amazonaws.com/PMC12328236.1/41592_2025_2772_MOESM3_ESM.xlsx"
MD5 = "8d37871d0a442f721e2c3c7d22efffbe"
SCORES_SHA256 = "c9bd4d688b8ca8a3d3846593da3bab80cc2e65dbdbdc251a96b2bdcd05b75081"
PARAMS = "double_perturbation_results_parameters.RDS"
PARAMS_MD5 = "16a800b188229f8457571a416c35921c"
PARAMS_URL = ARCHIVE_URL.replace(ARCHIVE, PARAMS)
DECODER_DATA = DATA / "norman_decoder_paths.json"
CACHE = ROOT / ".cache" / "questions"
METADATA = DATA / "norman_prediction_sources.json"
MOMENTS = DATA / "norman_prediction_moments.npz"


def verified_download(url, dest, algo, expected):
    def ok(path):
        if not path.exists():
            return False
        with path.open("rb") as f:
            return hashlib.file_digest(f, algo).hexdigest() == expected
    if not ok(dest):
        part = dest.with_suffix(".partial")
        subprocess.run(["curl", "-fsSL", "--retry", "5", "--retry-delay", "12",
                        "--max-time", "1800", "-o", str(part), url], check=True)
        if not ok(part):
            raise ValueError(f"Data checksum mismatch for {dest.name}")
        part.replace(dest)


def read_vectors(directory, seed, model):
    path = directory / f"{seed}-{model}"
    labels = path.with_suffix(".txt").read_text().splitlines()
    values = np.fromfile(path.with_suffix(".bin"), dtype="<f8").reshape(len(labels), -1)
    if len(set(labels)) != len(labels) or not np.isfinite(values).all():
        raise ValueError("Invalid exported predictions")
    return dict(zip(labels, values))


def source_scores(book):
    frame = pd.read_excel(book, sheet_name="Panel A", engine="openpyxl")
    frame = frame[frame.method.isin([ADDITIVE, *MODELS])].copy()
    frame["pair"] = frame.perturbation.map(_canon_pair)
    frame = frame.set_index(["seed", "train", "pair", "method"]).sort_index()
    if not frame.index.is_unique:
        raise ValueError("Duplicate scores")
    return frame


def compute(directory: Path, scores, seeds):
    models = [ADDITIVE, *MODELS]
    panels = {"primary": [], "exclude_targets": [], "top5000": []}
    identifiers, decoders = [], []
    max_corr_error = max_l2_error = max_anchor_error = 0.
    for seed in seeds:
        raw = {k: read_vectors(directory, seed, k) for k in ["ground_truth", *models]}
        reference = raw["ground_truth"]
        control = reference["ctrl"]
        seed_splits, keys = [], []
        genes = (directory / f"genes{seed}.txt").read_text().splitlines()
        targets = {part for name in reference for part in name.split("+") if part != "ctrl"}
        exclude_targets = np.array([i for i, g in enumerate(genes[:1000]) if g not in targets])
        for split in ("val", "test"):
            table = scores.loc[(seed, split)]
            pairs = sorted(set(table.index.get_level_values("pair")))
            if len(pairs) != 31 or len(table) != 31 * len(models):
                raise ValueError("Incomplete seed or split")
            keys.append(pairs)
            def stack(source, labels=pairs):
                return np.stack([source[x] for x in labels])

            left, right = zip(*(p.split("+") for p in pairs))
            truth = stack(reference) - control
            additive = stack(raw[ADDITIVE]) - control
            expected = stack(reference, left) + stack(reference, right) - 2*control
            max_anchor_error = max(max_anchor_error, np.abs(additive-expected).max())
            rows = []
            for name in models:
                vec = raw[name]
                p = stack(vec) - control
                observed = table.xs(name, level="method").loc[pairs]
                l2 = np.linalg.norm((p-truth)[:, :1000], axis=1)
                corr = np.array([np.corrcoef(u[:1000], v[:1000])[0, 1] for u, v in zip(truth, p)])
                if not np.isfinite(np.r_[corr, l2, observed.l2, observed.r2_delta]).all():
                    raise ValueError("A published score is missing")
                max_l2_error = max(max_l2_error, np.abs(observed.l2.values-l2).max())
                max_corr_error = max(max_corr_error, np.abs(observed.r2_delta.values-corr).max())
                if name != ADDITIVE:
                    # Second difference of model outputs, invariant to a common offset.
                    contrast = stack(vec) - stack(vec, left) - stack(vec, right) + vec["ctrl"]
                    rows.append(np.stack([truth, additive, p, contrast], axis=1))
            seed_splits.append(np.stack(rows))  # method, pair, vector, gene
        if set(keys[0]) & set(keys[1]):
            raise ValueError("Validation/test overlap within a split")
        expected_keys = [*keys, sorted(set(reference)-set(keys[0])-set(keys[1]))]
        for tag, names in zip(("val", "test", "train"), expected_keys):
            official = (directory / f"split-{seed}-{tag}.txt").read_text().splitlines()
            if sorted(official) != names:
                raise ValueError("Archive and workbook disagree on data split")
        decoders.append(decoder_check(raw, keys))
        both = np.stack(seed_splits)
        for key, selected in [("primary", slice(1000)), ("exclude_targets", exclude_targets),
                              ("top5000", slice(5000))]:
            x = np.ascontiguousarray(both[..., selected])
            average = x.mean(axis=2)
            centered = x-average[:, :, None]
            stacked = np.concatenate(average, axis=1)
            panels[key].append(dict(
                gram=x @ x.swapaxes(-1, -2), means=stacked @ stacked.swapaxes(-1, -2),
                centered=(centered @ centered.swapaxes(-1, -2)).mean(axis=2),
                n_genes=x.shape[-1]))
        identifiers.append(keys)
    checks = dict(n_model_scores=len(seeds)*2*31*len(models), max_abs_pearson_error=max_corr_error,
                  max_abs_l2_error=max_l2_error, max_abs_additive_reconstruction_error=max_anchor_error)
    print("Checks:", checks)
    if max(max_corr_error, max_l2_error, max_anchor_error) > 1e-5:
        raise ValueError("Unreconciled benchmark values")
    arrays = dict(pairs=np.asarray(identifiers),
                  models=np.array(MODELS), seeds=np.array(seeds), splits=np.array(["val", "test"]))
    for key, results in panels.items():
        for name in results[0]:
            arrays[key+"_"+name] = np.asarray([r[name] for r in results])
    return arrays, checks, decoders


def main():
    CACHE.mkdir(parents=True, exist_ok=True)
    archive, book = CACHE / ARCHIVE, CACHE / "scores.xlsx"
    verified_download(ARCHIVE_URL, archive, "md5", MD5)
    verified_download(SCORES_URL, book, "sha256", SCORES_SHA256)
    verified_download(PARAMS_URL, CACHE / PARAMS, "md5", PARAMS_MD5)
    with tempfile.TemporaryDirectory(dir=CACHE) as directory:
        subprocess.run(["Rscript", "--vanilla", str(ROOT / "src/extract_predictions.R"),
                        str(archive), directory, str(CACHE / PARAMS)], check=True)
        arrays, checks, decoders = compute(Path(directory), source_scores(book), range(1, 6))
        from src.prepare_readouts import prepare_readouts
        from src.input_audit import prepare_inputs, CACHE as CELL_CACHE, MEMBER
        from src.objective_audit import prepare_objective
        prepare_readouts(Path(directory))
        prepare_inputs(Path(directory))
        prepare_objective(CELL_CACHE / Path(MEMBER).name, Path(directory))
    np.savez_compressed(MOMENTS, **arrays)
    write_json(DECODER_DATA, {"penalty_ratios": GRID, "columns": ["validation", "test"], "folds": decoders})
    write_json(METADATA, {
        "parameters_url": PARAMS_URL, "parameters_md5": PARAMS_MD5,
        "decoder_sha256": sha256_file(DECODER_DATA),
        "archive": ARCHIVE_URL, "archive_md5": MD5, "archive_sha256": sha256_file(archive),
        "workbook": SCORES_URL, "workbook_sha256": SCORES_SHA256,
        "sheet": "Panel A", "n_genes": 1000, "selection": "Highest expression in observed controls per seed",
        "panels": ["primary", "exclude_targets", "top5000"],
        "centered": "Mean inner products after directly centering each gene across pairs within each split",
        "gram_dimensions": "seed, split, method, pair, vector, vector",
        "vectors": ["observed change", "additive change", "model change", "model second difference"],
        "means": "Dot products of mean profiles, validation vectors followed by test vectors",
        "moments_sha256": sha256_file(MOMENTS), **checks,
    })


if __name__ == "__main__":
    main()
