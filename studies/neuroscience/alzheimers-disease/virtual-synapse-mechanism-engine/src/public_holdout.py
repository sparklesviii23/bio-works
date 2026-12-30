"""Tier 2. Early indicators of disappearance in the Edinburgh mouse slice data.

Reads public files only with an explicit --check-public. No raw files or
per-spine predictions are persisted. Importing this module needs no network.
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import io
import json
from dataclasses import dataclass, fields
from pathlib import Path
from urllib.request import urlopen

import numpy as np
from scipy.optimize import linear_sum_assignment
from scipy.special import expit
from scipy.stats import rankdata

from .biological_sources import PUBLIC_SPINE_CHECK, PUBLIC_SPINE_FILES, public_spine_check

OUT = Path(__file__).resolve().parents[1] / "results/public_holdout.json"
PAPER = "https://pmc.ncbi.nlm.nih.gov/articles/PMC13032744/"
DATASET = "https://doi.org/10.7488/ds/8077"
RIDGE = 0.01
# b, h and r are log baseline, log 2 h intensity and their log ratio.
# near means overlap or proximity in the pre-treatment imaging session.
FEATURES = {
    "prior": (),
    "baseline": ("b",),
    "near": ("near",),
    "baseline_near": ("b", "near"),
    "two_hour": ("h",),
    "rise": ("r",),
    "rise_near": ("r", "near"),
    "both_ps": ("b", "r"),
    "full": ("b", "r", "near"),
    "interaction": ("b", "r", "near", "near_r"),
    "raw_scale": ("pre", "delta", "near"),
}
COMPARISONS = {
    "all_vs_prior": ("full", "prior"),
    "proximity_after_ps": ("full", "both_ps"),
    "rise_after_baseline_and_proximity": ("full", "baseline_near"),
    "baseline_after_rise_and_proximity": ("full", "rise_near"),
    "interaction_after_full": ("interaction", "full"),
}
METRICS = ("auc", "balanced", "brier", "logloss")
DELETION_MODELS = ("prior", "baseline_near", "rise_near", "both_ps", "full")


def retrieve():
    """Only these three hash-pinned tables from the public archive are read."""
    def read(record):
        name, code, digest = record
        url = f"https://datashare.ed.ac.uk/bitstreams/{code}/download"
        with urlopen(url, timeout=30) as reply:
            raw = reply.read(475_000)
        if hashlib.sha256(raw).hexdigest() != digest:
            raise ValueError(f"{name} has changed or could not be retrieved")
        return list(csv.DictReader(io.StringIO(raw.decode("utf-8-sig"))))
    tables = [read(item) for item in PUBLIC_SPINE_FILES]
    if public_spine_check(*tables) != PUBLIC_SPINE_CHECK:
        raise ValueError("The public data do not reproduce the source ledger")
    return tables[1]


@dataclass(frozen=True)
class Readings:
    animal: np.ndarray
    section: np.ndarray
    batch: np.ndarray
    pre: np.ndarray
    early: np.ndarray
    near: np.ndarray
    lost: np.ndarray

    def select(self, mask):
        return Readings(*(getattr(self, f.name)[mask] for f in fields(self)))

    def __len__(self):
        return len(self.animal)


def extract(rows, arm):
    """Whitelist inputs. Group identifiers are never features."""
    def codes(key, label):
        return {v: f"{label}{i:02d}" for i, v in
                enumerate(sorted(set(row[key] for row in rows)), 1)}
    animals, slices = codes("Animal_ID", "M"), codes("Slice_ID", "S")
    subset = sorted([r for r in rows if r["Abeta"] == arm],
                    key=lambda r: (r["Animal_ID"], r["Slice_ID"], int(r["ROI"])))

    def values(field, convert):
        return np.array([convert(row[field]) for row in subset])

    x = Readings(values("Animal_ID", animals.__getitem__),
                 values("Slice_ID", slices.__getitem__),
                 values("Brain_homogenate", str),
                 values("PSVue_PRE_mean", float),
                 values("PSVue_2h_mean", float),
                 values("Astrocyte_contact", {"Y": 1., "N": 0.}.__getitem__),
                 values("Survived_at_24h", {"Y": 0., "N": 1.}.__getitem__))
    for v in x.pre, x.early:
        if not (np.isfinite(v).all() and (v > 0).all()):
            raise ValueError("Every log-transformed intensity must be positive and finite")
    if len(set((r["Slice_ID"], r["ROI"]) for r in subset)) != len(x):
        raise ValueError("Repeated region in a slice")
    return x


def covariates(pre, early, near):
    # All transformations here are row-local. Location and scale are fitted later.
    b, h = np.log(pre), np.log(early)
    r = h - b
    return dict(b=b, h=h, r=r, near=near, near_r=near*r, pre=pre, delta=early-pre)


def weights(mouse, equal_mouse=True):
    if not equal_mouse:
        return np.full(len(mouse), 1. / len(mouse))
    groups, idx, counts = np.unique(mouse, return_inverse=True, return_counts=True)
    return 1. / (counts[idx] * len(groups))


def fit(X, y, w, penalty=RIDGE):
    """Weighted ridge logistic regression, unpenalized intercept.

    Returns slopes and intercept in original predictor units. The balanced
    decision cutoff is the weighted training loss rate, fixed before scoring.
    """
    if penalty <= 0 or not np.isclose(w.sum(), 1.) or not np.all(w > 0):
        raise ValueError("Invalid training weights or penalty")
    rate = float(w @ y)
    if not 0 < rate < 1:
        raise ValueError("Training fold needs both outcomes")
    mu = w @ X
    sd = np.sqrt(w @ (X - mu)**2)
    sd = np.where(sd > 1e-10, sd, 1.)
    z = np.column_stack((np.ones(len(y)), (X - mu) / sd))
    beta = np.zeros(z.shape[1])
    beta[0] = np.log(rate / (1. - rate))
    regularizer = np.diag([0.] + [penalty] * X.shape[1])
    for _ in range(60):
        prob = expit(z @ beta)
        gradient = z.T @ (w * (prob - y)) + regularizer @ beta
        if np.max(np.abs(gradient)) < 1.e-11:
            break
        hessian = z.T @ (z * (w * prob * (1.-prob))[:, None]) + regularizer
        beta -= np.linalg.solve(hessian, gradient)
    else:
        raise ArithmeticError("Logistic solve failed to converge")
    coef = beta[1:] / sd
    return np.r_[beta[0] - mu @ coef, coef], rate


def auc(y, p):
    """Probability that a lost spine outranks a retained one, half for ties."""
    n1 = int(y.sum())
    n0 = len(y) - n1
    if min(n0, n1) == 0:
        raise ValueError("Ranking needs both outcomes")
    return float((rankdata(p)[y == 1].sum() - n1*(n1+1)/2) / (n1*n0))


def metrics(y, prob, threshold):
    chosen = prob > threshold
    loss = np.clip(prob, 1.e-14, 1.-1.e-14)
    return np.array([auc(y, prob),
                     .5*(chosen[y == 1].mean() + (~chosen[y == 0]).mean()),
                     np.mean((y - prob)**2),
                     -np.mean(y*np.log(loss) + (1.-y)*np.log1p(-loss))])


def fold_predictions(x, train, test, models, penalty=RIDGE, equal_mouse=True):
    """Retain the entire test animal outside normalization and fitting."""
    if np.intersect1d(x.animal[train], x.animal[test]).size:
        raise ValueError("An animal crossed a training boundary")
    w = weights(x.animal[train], equal_mouse)
    data = covariates(x.pre, x.early, x.near)
    out = {}
    for model in models:
        terms = FEATURES[model]
        X = np.column_stack([data[k] for k in terms]) if terms else np.empty((len(x), 0))
        beta, cut = fit(X[train], x.lost[train], w, penalty)
        z = beta[0] + X[test] @ beta[1:]
        pred = expit(z)
        contrast = None
        if model == "full":
            near_slope = beta[1 + terms.index("near")]
            base = z - near_slope * x.near[test]
            # Summarize the association in each fold at the observed early
            # intensities. This is a risk-score contrast, not a causal effect.
            contrast = float(np.mean(expit(base + near_slope) - expit(base)))
        out[model] = (pred, cut, beta, contrast)
    return out


def evaluate(x, models=tuple(FEATURES), *, between_batches=False, penalty=RIDGE,
             equal_mouse=True, details=False):
    """Score each mouse separately. Within-slice ranking never mixes slices."""
    split = x.batch if between_batches else x.animal
    per_mouse, per_slice, slopes = {}, {}, {}
    held = {m: np.full(len(x), np.nan) for m in models}
    for key in np.unique(split):
        test = split == key
        predictions = fold_predictions(x, ~test, test, models, penalty, equal_mouse)
        if details:
            p, cut, beta, contrast = predictions["full"]
            slopes[str(key)] = [cut, *beta[1:], contrast]
        for m, (pred, cut, beta, _) in predictions.items():
            held[m][test] = pred
        for animal in np.unique(x.animal[test]):
            part = x.animal[test] == animal
            y = x.lost[test][part]
            per_mouse[str(animal)] = np.stack([
                metrics(y, predictions[m][0][part], predictions[m][1]) for m in models])
        if details:
            for section in np.unique(x.section[test]):
                part = x.section[test] == section
                y = x.lost[test][part]
                per_slice[str(section)] = [auc(y, predictions[m][0][part]) for m in models]
    assert all(np.isfinite(v).all() for v in held.values())
    per_mouse = dict(sorted(per_mouse.items()))
    averages = np.mean(list(per_mouse.values()), axis=0)
    return averages, per_mouse, per_slice, held, slopes


def paired_differences(models, unit_values):
    """Positive gains always favor the larger model, including loss metrics."""
    values = np.asarray(list(unit_values.values()))
    out = {}
    for key, (plus, minus) in COMPARISONS.items():
        if plus not in models or minus not in models:
            continue
        d = values[:, models.index(plus)] - values[:, models.index(minus)]
        d[:, 2:] *= -1
        out[key] = dict(mean_gain=d.mean(axis=0),
                        improved=(d > 1.e-10).sum(axis=0),
                        worsened=(d < -1.e-10).sum(axis=0))
    return out


def delete_one(x):
    """Rebuild the entire cross-validation after excluding each animal."""
    gains, held = [], []
    for animal in np.unique(x.animal):
        avg, mice, *_ = evaluate(x.select(x.animal != animal), DELETION_MODELS)
        gains.append(paired_differences(DELETION_MODELS, mice))
        held.append(avg[-1])
    ans = {k: {"minimum": np.min([g[k]["mean_gain"] for g in gains], axis=0),
               "maximum": np.max([g[k]["mean_gain"] for g in gains], axis=0)}
           for k in gains[0]}
    return dict(full_minimum=np.min(held, axis=0), full_maximum=np.max(held, axis=0),
                contrasts=ans)


def calibration(x, p):
    """Fixed bins, each animal receiving equal total weight."""
    w, y = weights(x.animal), x.lost
    records = []
    for lo, hi in zip((0, .2, .4, .6, .8), (.2, .4, .6, .8, 1.00001)):
        k = (p >= lo) & (p < hi)
        if k.any():
            records.append([lo, min(1., hi), k.sum(), len(np.unique(x.animal[k])),
                            w[k].sum(), np.average(p[k], weights=w[k]),
                            np.average(y[k], weights=w[k])])
    return records

def stratum_pairs(section, pre, early, near, target="near", factor=1.25,
                  doubled=None):
    """Match without outcomes. Maximum count, then minimum squared distance.

    For astrocyte comparisons enforce the same doubled-signal category.
    For signal comparisons hold astrocyte proximity fixed. Distances are
    calculated in log units. All matches are within one original slice.
    """
    if factor <= 1 or target not in ("near", "doubled"):
        raise ValueError("Invalid matching settings")
    high = early >= 2 * pre
    allowed = np.ones(len(section), bool) if doubled is None else high == doubled
    case, fixed = (near == 1, high) if target == "near" else (high, near == 1)
    z = [np.log(pre)]
    if target == "near":
        z.append(np.log(early / pre))
    z = np.column_stack(z) / np.log(factor)
    left, right = [], []
    for sl in np.unique(section):
        for state in (False, True):
            ok = allowed & (section == sl) & (fixed == state)
            a, b = np.flatnonzero(case & ok), np.flatnonzero(~case & ok)
            if not len(a) or not len(b):
                continue
            d = z[a, None, :] - z[None, b, :]
            use = (np.abs(d) <= 1.).all(axis=-1)
            # Every valid edge costs <= 2. This penalty exceeds the total
            # cost of all valid edges in a maximum-cardinality assignment.
            miss = 2 * min(len(a), len(b)) + 1
            cost = np.where(use, (d*d).sum(axis=-1), miss)
            ii, jj = linear_sum_assignment(cost)
            good = use[ii, jj]
            left.extend(a[ii[good]])
            right.extend(b[jj[good]])
    return np.array(left, int), np.array(right, int)


def matched(x, held, target, factor=1.25, doubled=None, details=False):
    a, b = stratum_pairs(x.section, x.pre, x.early, x.near, target, factor, doubled)
    if len(a) == 0:
        return {"pairs": 0}
    assert (x.animal[a] == x.animal[b]).all()
    assert len(set(np.r_[a,b].tolist())) == 2*len(a)
    y = x.lost
    dif = y[a] - y[b]
    cols = ("both_ps", "full") if target == "near" else ("baseline_near", "full")
    risks = np.column_stack([held[k][a] - held[k][b] for k in cols])
    mouse_ids = x.animal[a]
    stats, rank = {}, []
    for ident in np.unique(mouse_ids):
        k = mouse_ids == ident
        stats[str(ident)] = [k.sum(), y[a[k]].sum(), y[b[k]].sum(), dif[k].mean(),
                             (dif[k] == 1).sum(), (dif[k] == -1).sum(),
                             *risks[k].mean(axis=0)]
        discordant = k & (dif != 0)
        if discordant.any():
            # Positive values mean higher held-out risk for the lost spine.
            signs = risks[discordant] * dif[discordant, None]
            rank.append(((signs > 1.e-12) + .5*(np.abs(signs) <= 1.e-12)).mean(axis=0))
    arr = np.asarray(list(stats.values()))
    actual = arr[:, 3]
    loo = [(actual.sum() - z) / (len(actual) - 1) for z in actual] if len(actual)>1 else []
    by_slice = [dif[x.section[a] == key].mean() for key in np.unique(x.section[a])]
    rr = np.log(x.early / x.pre)
    res = dict(pairs=len(a), mice=len(actual), slices=len(by_slice),
               lost_left=y[a].sum(), lost_right=y[b].sum(),
               only_left_lost=(dif == 1).sum(), only_right_lost=(dif == -1).sum(),
               mean_mouse_gap=actual.mean(), pooled_gap=dif.mean(),
               mice_positive=(actual > 0).sum(), mice_negative=(actual < 0).sum(),
               slices_positive=sum(1 for g in by_slice if g > 0),
               slices_negative=sum(1 for g in by_slice if g < 0),
               delete_mouse_range=[min(loo), max(loo)] if loo else [],
               mean_logpre_difference=np.log(x.pre[a] / x.pre[b]).mean(),
               mean_logratio_difference=(rr[a]-rr[b]).mean(),
               held_model_comparison=list(cols),
               held_mean_mouse_gaps=arr[:, -2:].mean(axis=0),
               mice_discordant=len(rank),
               discordant_held_concordance=np.mean(rank, axis=0) if rank else [])
    if details:
        res["per_mouse"] = stats
    return res


def counts(x):
    answer = {}
    high = x.early >= 2 * x.pre
    for level in ("all", "lower", "doubled"):
        for contact in ("near", "far"):
            use = (x.near == int(contact == "near"))
            if level != "all":
                use &= high == (level == "doubled")
            answer[level + "_" + contact] = [
                x.lost[use].sum(), use.sum(), len(np.unique(x.animal[use]))]
    return answer


def section_summary(x, section_aucs, models):
    by_animal, describe = {}, {}
    for key in np.unique(x.section):
        v = x.section == key
        animal = str(x.animal[v][0])
        assert (x.animal[v] == animal).all()
        scores = section_aucs[str(key)]
        by_animal.setdefault(animal, []).append(scores)
        describe[str(key)] = [animal, str(x.batch[v][0]), v.sum(), x.lost[v].sum(),
                              np.median(x.pre[v]), np.median(x.early[v] / x.pre[v]),
                              x.near[v].mean(), *scores]
    mean_by_animal = np.array([np.mean(a, axis=0) for a in by_animal.values()])
    gains = {}
    for k, (m1, m2) in COMPARISONS.items():
        diff = mean_by_animal[:, models.index(m1)] - mean_by_animal[:, models.index(m2)]
        gains[k] = [diff.mean(), (diff > 1e-10).sum(), (diff < -1e-10).sum()]
    return dict(records=describe, macro_auc=mean_by_animal.mean(axis=0),
                contrasts=gains)


def confounding(x):
    u = np.log(x.pre)
    v = np.log(x.early / x.pre)
    def center(z):
        out = z.copy()
        for sl in np.unique(x.section):
            keep = x.section == sl
            out[keep] -= z[keep].mean()
        return out
    def ranges(z):
        a = [z[x.section == sl].mean() for sl in np.unique(x.section)]
        return [min(a), max(a)]
    return dict(log_pre_rise_pearson=np.corrcoef(u,v)[0,1],
                within_slice_log_pre_rise_pearson=np.corrcoef(center(u),center(v))[0,1],
                slice_mean_pre_range=ranges(x.pre), slice_loss_fraction_range=ranges(x.lost),
                slice_doubling_fraction_range=ranges(x.early >= 2*x.pre),
                slice_near_fraction_range=ranges(x.near))


def pair_training(x, terms):
    """Within-slice positive-negative pairs, weighted by slice then animal.

    This is a pairwise logistic loss. The pairs are not independent replicates.
    A slice-specific additive logit cancels in each difference. All estimation,
    including scaling by the root mean square of differences, uses training mice.
    """
    data = covariates(x.pre, x.early, x.near)
    X = np.column_stack([data[k] for k in terms])
    diffs, shares = [], []
    animals = np.unique(x.animal)
    for animal in animals:
        sub = x.animal == animal
        sections = np.unique(x.section[sub])
        for sl in sections:
            keep = sub & (x.section == sl)
            pos, neg = X[keep & (x.lost == 1)], X[keep & (x.lost == 0)]
            d = (pos[:,None,:] - neg[None,:,:]).reshape(-1,len(terms))
            if not len(d):
                raise ValueError("Both outcomes needed for a slice contrast")
            diffs.append(d)
            shares.append(np.full(len(d), 1. / (len(animals)*len(sections)*len(d))))
    X, w = np.concatenate(diffs), np.concatenate(shares)
    rms = np.sqrt(w @ X**2)
    rms = np.where(rms > 1e-10, rms, 1.)
    z = X / rms
    beta = np.zeros(len(terms))
    for _ in range(60):
        prob = expit(z @ beta)
        gradient = z.T @ (w * (prob - 1.)) + RIDGE * beta
        if np.max(np.abs(gradient)) < 1.e-11:
            break
        hessian = z.T @ (z * (w * prob * (1.-prob))[:,None]) + RIDGE*np.eye(len(terms))
        beta -= np.linalg.solve(hessian, gradient)
    else:
        raise ArithmeticError("Pairwise solve failed to converge")
    return beta / rms


def pair_evaluate(x):
    """Predict rankings within each held-out animal without a fitted slice offset."""
    models = DELETION_MODELS[1:]
    per_mouse, slopes, matched_order = {}, {}, {}
    for mouse in np.unique(x.animal):
        test = x.select(x.animal == mouse)
        train = x.select(x.animal != mouse)
        designs = covariates(test.pre, test.early, test.near)
        values, matched_scores = [], []
        left, right = stratum_pairs(test.section, test.pre, test.early, test.near)
        discord = test.lost[left] != test.lost[right]
        for name in models:
            cols = FEATURES[name]
            b = pair_training(train, cols)
            if name == "full":
                slopes[str(mouse)] = b
            z = np.column_stack([designs[k] for k in cols]) @ b
            # The outcome determines which member of a pair disappeared.
            # No test-slice outcome is used to calculate z.
            scores = []
            for sl in np.unique(test.section):
                k = test.section == sl
                pos = z[k & (test.lost == 1)]
                neg = z[k & (test.lost == 0)]
                loss = np.logaddexp(0.,neg[None,:] - pos[:,None]).mean()
                scores.append([auc(test.lost[k],z[k]), loss])
            values.append(np.mean(scores, axis=0))
            if discord.any():
                d = ((z[left]-z[right]) * (test.lost[left]-test.lost[right]))[discord]
                matched_scores.append([((d > 1.e-12)+.5*(np.abs(d)<=1.e-12)).mean(),
                                       np.logaddexp(0., -d).mean()])
        per_mouse[str(mouse)] = values
        if matched_scores:
            matched_order[str(mouse)] = matched_scores
    return dict(models=models, fields=["within_slice_auc", "conditional_pair_logloss"],
                mouse_mean=np.mean(list(per_mouse.values()),axis=0),
                matched_discordant_mice=len(matched_order),
                matched_discordant_mean=np.mean(list(matched_order.values()),axis=0),
                per_mouse=per_mouse, full_slopes=slopes)


def run_arm(x):
    models = tuple(FEATURES)
    avg, mice, sz, p, slopes = evaluate(x, details=True)
    by_batch, split, *_ = evaluate(x, DELETION_MODELS, between_batches=True)
    batch_results = {}
    for batch in np.unique(x.batch):
        group = np.unique(x.animal[x.batch == batch])
        batch_results[str(batch)] = dict(mice=len(group),
            mean=np.mean([split[str(z)] for z in group], axis=0))
    sens = {}
    for label, penalty, equal in (("weak", .001, True), ("strong", .1, True),
                                  ("equal_spines", RIDGE, False)):
        sens[label] = evaluate(x, DELETION_MODELS, penalty=penalty, equal_mouse=equal)[0]
    matching = {}
    for target in ("near", "doubled"):
        for percent in (10,25,50):
            matching[f"{target}_{percent}"] = matched(x, p, target, 1+percent/100.,
                                                      details=percent == 25)
    for high in (True, False):
        name = "high" if high else "lower"
        matching["near_25_"+name] = matched(x, p, "near", 1.25, high)
    return dict(records=len(x), mice=len(mice), slices=len(sz), lost=x.lost.sum(),
                counts=counts(x), intensity=confounding(x), averages=avg,
                per_mouse=mice, section=section_summary(x,sz,models),
                model_gains=paired_differences(models,mice), full_fold_slopes=slopes,
                fit_sensitivity=sens, delete_one=delete_one(x), matched=matching,
                pairwise=pair_evaluate(x),
                full_calibration=calibration(x,p["full"]),
                separate_batches=dict(mean=by_batch, held_out=batch_results))


def compact(obj):
    if isinstance(obj, dict):
        return {str(k): compact(v) for k, v in obj.items()}
    if isinstance(obj, (tuple, list, np.ndarray)):
        return [compact(v) for v in obj]
    if isinstance(obj, (np.int64, np.int32)):
        return int(obj)
    if isinstance(obj, (float, np.floating)):
        return int(obj) if float(obj).is_integer() else round(float(obj), 7)
    return obj


def analyze(rows):
    manifest = dict(tier=2, modality="descriptive public reanalysis",
         publication=PAPER, methods=PAPER+"#ejn70480-sec-0022", dataset=DATASET,
         sources_sha256={k:h for k,_,h in PUBLIC_SPINE_FILES},
         outcome="disappearance at 24 h", predictor_cutoff="2 h",
         contact_time="pre-treatment by section 2.9.3, comparable BFP registration in 2.9.4",
         threshold="training loss proportion, weighted as in fit",
         ridge=RIDGE, model_order=list(FEATURES), features=FEATURES,
         sensitivity_order=DELETION_MODELS, metric_order=METRICS,
         gain_orientation="positive favors first model, including Brier and log loss",
         count_fields=["lost", "total", "animals"],
         full_fold_slopes_fields=["training_cut", "log_baseline", "log_ratio", "near",
                                  "mean_risk_near_minus_far"],
         section_fields=["mouse", "batch", "size", "lost", "median_pre", "median_ratio",
                         "fraction_near", "then each model AUC in model_order"],
         section_contrast_fields=["mean_gain", "mice_improved", "mice_worsened"],
         calibration_fields=["low", "high", "n", "animals", "weight", "predicted", "observed"],
         match_mouse_fields=["pairs", "left_lost", "right_lost", "difference", "only_left",
                             "only_right", "then each held model gap in held_model_comparison"])
    return compact(dict(**manifest, amyloid=run_arm(extract(rows, "+")),
                        depleted=run_arm(extract(rows, "-"))))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check-public", action="store_true",
                        help="retrieve the three hash-verified public files in memory and replay")
    parser.add_argument("--write", action="store_true",
                        help="save a new aggregate after --check-public")
    args = parser.parse_args()
    if args.write and not args.check_public:
        parser.error("--write requires --check-public")
    if args.check_public:
        obj = analyze(retrieve())
        text = json.dumps(obj, sort_keys=True, ensure_ascii=False, allow_nan=False,
                          separators=(",",":")) + "\n"
        if args.write:
            OUT.write_text(text, encoding="utf-8")
        elif obj != json.loads(OUT.read_text(encoding="utf-8")):
            raise ValueError("Replayed numbers differ from the saved aggregate")
        print("Verified three table hashes, source counts and both animal holdouts.")
    else:
        obj = json.loads(OUT.read_text(encoding="utf-8"))
    print(*obj["metric_order"])
    for model, result in zip(obj["model_order"], obj["amyloid"]["averages"]):
        print(model, *result)


if __name__ == "__main__":
    main()

