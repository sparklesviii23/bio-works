"""Offline contact and fate comparisons. All input paths are relative to this file."""
from pathlib import Path
import csv
from itertools import combinations, permutations

import numpy as np

BASE = Path(__file__).resolve().parent
OBS = "[OBSERVED NEURON/PRECLINICAL]"
SIM = "[IN-SILICO SIMULATION]"
INF = "[INFERRED BOUND]"


def write_table(relative, rows):
    path = BASE / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="", encoding="utf-8") as handle:
        out = csv.DictWriter(handle, fieldnames=list(rows[0]), lineterminator="\n")
        out.writeheader()
        out.writerows(rows)


def read(name):
    with (BASE / "data" / (name + ".csv")).open(newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def timing():
    """End of last plotted contact to center of loss mark. Blank means censored."""
    episodes = read("contacts")
    out = []
    for row in read("spines"):
        idx = row["plot_row"]
        intervals = [(float(r["start_min"]), float(r["end_min"]))
                     for r in episodes if r["plot_row"] == idx]
        last = max(b for a, b in intervals)
        loss = row["loss_marker_min"]
        out.append(dict(evidence=INF, plot_row=int(idx), n_red_segments=len(intervals),
                        sum_red_min=round(sum(b - a for a, b in intervals), 3),
                        last_contact_end_min=last, disappearance_min=loss,
                        gap_min=round(float(loss) - last, 3) if loss else "",
                        censored_min="" if loss else row["bar_end_min"]))
    return out


def counts():
    out = []
    for subset in ["all", "omit_row_25"]:
        gaps = np.array([r["gap_min"] for r in timing() if r["gap_min"] != ""
                         and (subset == "all" or r["plot_row"] != 25)])
        for threshold in (0, 5, 15, 30, 60):
            out.append(dict(evidence=INF, subset=subset, n_markers=len(gaps),
                            min_min=gaps.min(), median_min=np.median(gaps), max_min=gaps.max(),
                            window_min=threshold, n_in_window=sum(gaps <= threshold),
                            n_gap_plus_1p5=sum(gaps + 1.5 <= threshold),
                            n_gap_minus_1p5=sum(gaps - 1.5 <= threshold)))
    return out


def match_fates():
    raw = read("injury_contacts")
    results = []
    for injury in sorted({r["injury"] for r in raw}):
        rows = [r for r in raw if r["injury"] == injury]
        def subset(fate):
            return {r["mouse"]: r for r in rows if r["fate"] == fate}

        stable = subset("stable")
        for fate in ("transient", "new"):
            other = subset(fate)
            matched = sorted(stable.keys() & other.keys())
            for name in ("contacted_pct", "duration_min", "distance_um"):
                a = np.array([float(stable[k][name]) for k in matched])
                b = np.array([float(other[k][name]) for k in matched])
                diff = b - a
                results.append(dict(evidence=INF, injury=injury, fate=fate, metric=name,
                                    n_stable=len(stable), n_group=len(other), n_paired=len(a),
                                    stable_mean=a.mean(), group_mean=b.mean(), mean_difference=diff.mean(),
                                    positive=sum(diff > 0), tied=sum(diff == 0), negative=sum(diff < 0)))
    return results


def contrast(changes, arm):
    """Difference in mean within-mouse changes."""
    return changes[arm].mean() - changes[~arm].mean()


def exact_test(changes, arm):
    """Enumerate all fixed-size label assignments under the sharp null."""
    obs = abs(contrast(changes, arm))
    perms = list(combinations(range(len(arm)), int(arm.sum())))
    indices = np.asarray(perms)
    sums = changes[indices].sum(axis=1)
    diffs = sums / arm.sum() - (changes.sum() - sums) / (~arm).sum()
    return int(np.count_nonzero(abs(diffs) >= obs - 1e-10)), len(perms)


def depletion():
    rows = read("depletion")
    estimates = []
    for injury in sorted({r["injury"] for r in rows}):
        visit = {(r["mouse"], r["visit"]): r for r in rows if r["injury"] == injury}
        mice = sorted({key[0] for key in visit})
        arm = np.array([visit[m, "Pre"]["arm"] == "PLX" for m in mice])
        for endpoint in ("loss_pct", "gain_pct", "loss_minus_gain", "turnover_pct"):
            def value(r):
                if endpoint == "loss_minus_gain":
                    return float(r["loss_pct"]) - float(r["gain_pct"])
                return float(r[endpoint])

            before, after = [np.array([value(visit[m, v]) for m in mice]) for v in ("Pre", "Post")]
            changes = after - before
            extreme, total = exact_test(changes, arm)
            loo = [contrast(np.delete(changes, i), np.delete(arm, i)) for i in range(len(arm))]
            estimates.append(dict(evidence=INF, injury=injury, endpoint=endpoint,
                                  plx_pre=before[arm].mean(), plx_post=after[arm].mean(),
                                  ctrl_pre=before[~arm].mean(), ctrl_post=after[~arm].mean(),
                                  diff_change_pp=contrast(changes, arm),
                                  omit_mouse_min=min(loo), omit_mouse_max=max(loo),
                                  extreme=extreme, total=total, p_exact=extreme / total))
    # Family includes all three lesion types and all four outcomes.
    adjusted = 0.
    for i, item in enumerate(sorted(estimates, key=lambda x: x["p_exact"])):
        adjusted = max(adjusted, min(1., (len(estimates) - i) * item["p_exact"]))
        item["p_holm"] = adjusted
    return estimates


def ranks(array):
    return np.array([1 + sum(array < x) + (sum(array == x) - 1) / 2 for x in array])


def correlations():
    out = []
    for name in ("duration", "scrambled"):
        data = read("calcium_" + name)
        x = np.array([float(r["duration_s"]) for r in data])
        y = np.array([float(r["frequency_hz"]) for r in data])
        loo = [np.corrcoef(np.delete(x, i), np.delete(y, i))[0, 1] for i in range(len(x))]
        out.append(dict(evidence=INF if name == "duration" else SIM, sample=name, n_spines=len(x),
                        pearson=np.corrcoef(x, y)[0, 1],
                        spearman=np.corrcoef(ranks(x), ranks(y))[0, 1],
                        omit_spine_min=min(loo), omit_spine_max=max(loo)))
    return out


def activity():
    out = []
    for name, prefix in [("paired", ""), ("state", "wake_"), ("state", "sleep_")]:
        data = read("calcium_" + name)
        off, on = [np.array([float(r[prefix + column]) for r in data])
                   for column in ("off_hz", "on_hz")]
        d = on - off
        out.append(dict(evidence=INF, subset=prefix.rstrip("_") or "all", n_spines=len(off),
                        off_hz=off.mean(), on_hz=on.mean(), mean_on_minus_off_hz=d.mean(),
                        median_on_minus_off_hz=np.median(d), positive=sum(d > 0),
                        tied=sum(d == 0), negative=sum(d < 0)))
    return out


def next_day():
    rows = read("liu_5e")
    touched, other = [np.array([float(r["elimination_pct"]) for r in rows if r["group"] == g])
                      for g in ("touch", "no_touch")]
    diffs = np.array([touched - np.array(perm) for perm in permutations(other)])
    err = 2 * 50 / (466 - 272)  # one pixel in opposite directions, fixed tick calibration
    return [dict(evidence=INF, n_mice=len(touched), n_pairings=len(diffs),
                 mean_touch_pct=touched.mean(), mean_no_touch_pct=other.mean(),
                 mean_difference_pp=diffs[0].mean(), min_difference_pp=diffs.min(),
                 max_difference_pp=diffs.max(), one_px_difference_error_pp=err,
                 min_positive_mice_1px=int((diffs > err).sum(axis=1).min()))]


def two_days():
    rows = read("tremblay_3g")
    return [dict(evidence=INF, selected_panel="3G", apparent_contact=g,
                 n_marked=sum(int(r["apparent_contact"]) == g for r in rows),
                 n_absent=sum(int(r["absent_day2"]) for r in rows if int(r["apparent_contact"]) == g))
            for g in (0, 1)]


def tables():
    return {"liu_day1": next_day(), "tremblay_examples": two_days(), "timing": timing(), "timing_sensitivity": counts(), "fate_pairs": match_fates(),
            "depletion_effects": depletion(), "duration_association": correlations(),
            "activity_pairs": activity()}


if __name__ == "__main__":
    for key, records in tables().items():
        write_table(f"results/{key}.csv", records)
