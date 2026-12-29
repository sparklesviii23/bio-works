"""Independent PS, calcium, and receptor analyses. Preserve study-specific units."""

import hashlib
from pathlib import Path

import numpy as np
import openpyxl
import pandas as pd
from PIL import Image
from scipy import ndimage
from scipy.stats import wasserstein_distance

BASE = Path(__file__).resolve().parent
DATA, OUT = BASE / "data", BASE / "results"
OBS = "[OBSERVED NEURON/PRECLINICAL]"
INF = "[INFERRED BOUND]"
ARMS = ["neurons", "microglia", "microglia_AnnV"]
HOURS = [0, 24, 48]


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def write(rows, name, label=INF):
    df = pd.DataFrame(rows).copy()
    df.insert(0, "evidence", label)
    df.to_csv(OUT / (name + ".csv"), index=False, float_format="%.10g")
    return df


def get_source(part):
    manifest = pd.read_csv(BASE.parent / "microglia/manifest.csv").set_index("workbook")
    f = DATA / (part + ".xlsx")
    assert digest(f) == manifest.loc[part, "member_sha256"]
    return openpyxl.load_workbook(f, data_only=True, read_only=True)


def ps_survival():
    manifest = pd.read_csv(BASE.parent / "data/manifest.csv").set_index("file")
    f = BASE.parent / "data/Fig5Data_PsVue_changes.csv"
    assert digest(f) == manifest.loc[f.name, "sha256"]
    raw = pd.read_csv(f)
    assert not raw.duplicated(["Animal_ID", "Slice_ID", "ROI"]).any()
    assert set(raw.Survived_at_24h) == {"Y", "N"}
    d = raw.assign(
        change=raw.PSVue_2h_mean / raw.PSVue_PRE_mean - 1,
        alive=raw.Survived_at_24h.eq("Y"),
    )
    assert np.allclose(d.change, d.DelPsVue_Pre)
    arms = []
    bounds = []
    mice = []
    for q in [0.75, 0.9, 0.95]:
        cut = d.loc[d.Abeta == "-"].groupby("Brain_homogenate").change.quantile(q)
        y = d[d.Abeta == "+"].copy()
        y["cut"] = y.Brain_homogenate.map(cut)
        y["high"] = y.change > y.cut
        assert y.cut.notna().all()
        if q == 0.9:
            write(
                y[
                    [
                        "Animal_ID",
                        "Slice_ID",
                        "ROI",
                        "Brain_homogenate",
                        "PSVue_PRE_mean",
                        "PSVue_2h_mean",
                        "change",
                        "cut",
                        "high",
                        "Survived_at_24h",
                    ]
                ],
                "ps_sites",
                OBS,
            )
        for group, x in [("combined", y), *y.groupby("Brain_homogenate")]:
            for high, z in x.groupby("high"):
                arms.append(
                    {
                        "batch": group,
                        "quantile": q,
                        "high": high,
                        "threshold": cut.get(group, np.nan),
                        "n": len(z),
                        "mice": z.Animal_ID.nunique(),
                        "retained": z.alive.sum(),
                        "retention": z.alive.mean(),
                        "possible_functional_and_retained_lower": 0,
                        "possible_functional_and_retained_upper": z.alive.mean(),
                    }
                )
        for animal, z in y.groupby("Animal_ID"):
            a = z.loc[z.high, "alive"]
            b = z.loc[~z.high, "alive"]
            mice.append(
                {
                    "quantile": q,
                    "animal": animal,
                    "n_high": len(a),
                    "retained_high": a.sum(),
                    "n_other": len(b),
                    "retained_other": b.sum(),
                    "frac_high": a.mean(),
                    "frac_other": b.mean(),
                }
            )
        # Match within slice before averaging, only if both strata occur.
        by_slice = (
            y.groupby(["Animal_ID", "Slice_ID", "high"]).alive.mean().unstack().dropna()
        )
        matched = by_slice.groupby("Animal_ID").mean()
        diffs = (matched[True] - matched[False]).to_numpy() * 100
        loo = (diffs.sum() - diffs) / (len(diffs) - 1)
        bounds.append(
            {
                "quantile": q,
                "paired_mice": len(diffs),
                "paired_slices": len(by_slice),
                "retention_diff_pp": diffs.mean(),
                "negative": sum(diffs < 0),
                "omit_min": loo.min(),
                "omit_max": loo.max(),
            }
        )
    write(arms, "ps_survival")
    write(mice, "ps_animals")
    write(bounds, "ps_matched")


def get_measurements():
    f = get_source("2E-F")["Figure 2F"]
    g = get_source("2G-H")
    j = get_source("2J-K")
    records = []

    def add(ws, col, first, last, panel, arm, block, hour):
        seen = []
        idx = openpyxl.utils.column_index_from_string(col)
        for (cell,) in ws.iter_rows(
            min_row=first, max_row=last, min_col=idx, max_col=idx
        ):
            if cell.value is None:
                continue
            val = float(cell.value)
            assert val >= 0
            seen.append(val)
            records.append(
                {
                    "panel": panel,
                    "block": block,
                    "sheet": ws.title,
                    "cell": cell.coordinate,
                    "arm": arm,
                    "hour": hour,
                    "value": val,
                }
            )
        return np.array(seen)

    for k, cols in enumerate(["BC", "EF", "HI"], 1):
        for c, arm in zip(cols, ["PS-", "PS+"]):
            v = add(f, c, 3, 82, "2F", arm, k, 48)
            assert np.median(v) == f[c + "83"].value
        ws = g[f"frequency #{k}"]
        for arm, triplet, c in zip(
            ARMS, ["BCD", "FGH", "JKL"], ["BCD", "GHI", "LMN"][k - 1]
        ):
            for h, col in zip(HOURS, triplet):
                v = add(ws, col, 5, ws.max_row, "2G", arm, k, h)
                assert np.median(v) == ws[col + "3"].value
            for panel in ["2J", "2K"]:
                add(j["Figure " + panel], c, 4, 19, panel, arm, k, 48)
    df = write(records, "rueda_cells", OBS)
    # Independent check against the earlier extract. Same spreadsheet cell, never across sheets.
    ref = pd.read_csv(BASE.parent / "microglia/observations.csv")
    keys = ["panel", "sheet", "cell"]
    panels = ["2F", "2G", "2J"]
    a = df[df.panel.isin(panels)].set_index(keys).sort_index()
    b = ref[ref.panel.isin(panels)].set_index(keys).sort_index()
    assert a.index.equals(b.index) and a.index.is_unique and np.allclose(a.value, b.raw)
    assert (a.arm == b.group).all() and (a.block == b.block).all()
    return df, g["Figure 2H"]


def calcium():
    df, sheet = get_measurements()
    p = df[df.panel == "2F"]
    rec = []
    for (block, arm), x in p.groupby(["block", "arm"]):
        v = x.value.to_numpy()
        rec.append(
            {
                "block": block,
                "arm": arm,
                "n": len(v),
                "nonzero": sum(v > 0),
                "p_nonzero": np.mean(v > 0),
                "median": np.median(v),
                "mean": v.mean(),
            }
        )
    write(rec, "ps_activity", OBS)
    g = df[df.panel == "2G"]
    pooled = []
    blocks = []
    snapshot = []
    order = []
    for i, arm in enumerate(ARMS):
        x = g[g.arm == arm]
        baseline = x[x.hour == 0].value
        cutoff = baseline.mean() + 2 * baseline.std(ddof=1)
        for t, h in enumerate(HOURS):
            v = x.loc[x.hour == h, "value"].to_numpy()
            reported = sheet.cell(4, 2 + 4 * t + i).value
            pooled.append(
                {
                    "arm": arm,
                    "hour": h,
                    "n": len(v),
                    "threshold": cutoff,
                    "high_count": (v > cutoff).sum(),
                    "pct_high": 100 * np.mean(v > cutoff),
                    "source_pct": reported,
                    "gap_pp": 100 * np.mean(v > cutoff) - reported,
                }
            )
        for b, y in x.groupby("block"):
            v0, v24, v48 = [y.loc[y.hour == h, "value"].to_numpy() for h in HOURS]
            for h, v in zip(HOURS, [v0, v24, v48]):
                order.append(
                    {
                        "arm": arm,
                        "block": b,
                        "hour": h,
                        "n": len(v),
                        "down_steps": (np.diff(v) < 0).sum(),
                    }
                )
            blockcut = v0.mean() + 2 * v0.std(ddof=1)
            rec = {"arm": arm, "block": b}
            for h, v in zip(HOURS, [v0, v24, v48]):
                rec.update(
                    {
                        f"n{h}": len(v),
                        f"median{h}": np.median(v),
                        f"mean{h}": v.mean(),
                        f"high_pooled_cut{h}": np.mean(v > cutoff),
                        f"high_block_cut{h}": np.mean(v > blockcut),
                        f"w1_{h}": wasserstein_distance(v0, v),
                    }
                )
            for panel in ["2J", "2K"]:
                vals = df.loc[
                    (df.panel == panel) & (df.arm == arm) & (df.block == b), "value"
                ]
                rec["field_median_" + panel] = vals.median()
            blocks.append(rec)
        bs = [v for v in blocks if v["arm"] == arm]
        m = {
            k: float(np.mean([r[k] for r in bs]))
            for k in bs[0]
            if k not in ["block", "arm"] and not k.startswith("n")
        }
        snapshot.append(dict(arm=arm, **m))
    write(pooled, "high_activity_audit")
    write(order, "row_order", OBS)
    bs = write(blocks, "calcium_blocks")
    write(snapshot, "calcium_summary")
    control = bs[bs.arm == "microglia"].set_index("block")
    mask = bs[bs.arm == "microglia_AnnV"].set_index("block")
    stats = []
    for k in [
        "median48",
        "high_block_cut48",
        "high_pooled_cut48",
        "w1_48",
        "field_median_2J",
        "field_median_2K",
    ]:
        delta = (mask[k] - control[k]).to_numpy()
        other = (delta.sum() - delta) / 2
        stats.append(
            {
                "outcome": k,
                "mean_mask_minus_control": delta.mean(),
                "block1": delta[0],
                "block2": delta[1],
                "block3": delta[2],
                "min_loo": other.min(),
                "max_loo": other.max(),
            }
        )
    write(stats, "calcium_comparison")


# Native raster embedded in Wu et al. PDF p. 7. Coordinates below are panel-crop offsets.
# (x0,y0,left,right,top,bottom,axis bottom,axis top,max value,bar centers,unit)
PANELS = {
    "C": (
        120,
        490,
        79,
        394,
        46,
        386,
        403,
        23,
        15,
        [100, 188, 275, 363],
        "engulfment_pct",
    ),
    "E": (
        120,
        490,
        628,
        969,
        101,
        361,
        403,
        23,
        150,
        [658, 746, 833, 921],
        "paired_pct_WT",
    ),
    "I": (165, 2295, 60, 393, 127, 244, 425, 27, 12, [96, 188, 280, 372], "mEPSC_pA"),
    "J": (165, 2295, 662, 995, 36, 350, 425, 29, 6, [689, 781, 873, 964], "mEPSC_Hz"),
}
GROUPS = ["WT", "KO", "WT_Abeta", "KO_Abeta"]


def dots(thresh=108):
    path = DATA / "wu_fig4.jpg"
    assert (
        digest(path)
        == "517d63c0cd8dacadbade337ca643cdb666c7e31df4f146a99ace8d934dc8c9e1"
    )
    pic = np.asarray(Image.open(path))
    assert pic.shape == (3627, 2151, 3)
    records = []
    for panel, (x0, y0, l, r, t, b, low, top, mx, centers, unit) in PANELS.items():
        crop = pic[y0 + t : y0 + b, x0 + l : x0 + r]
        labels, _ = ndimage.label(crop.max(axis=2) < thresh)
        for ys, xs in ndimage.find_objects(labels):
            h, w = ys.stop - ys.start, xs.stop - xs.start
            if h * w <= 16:
                continue
            x = l + (xs.start + xs.stop - 1) / 2
            y = t + (ys.start + ys.stop - 1) / 2
            assert 5 <= w <= 11 and 5 <= h <= 17
            group = GROUPS[np.argmin(abs(np.array(centers) - x))]
            # Two tangent disks in 4C KO + Aβ have one connected component.
            if h >= 13:
                assert panel == "C" and group == "KO_Abeta" and abs(y - 205) < 2
                mids = [y - 4, y + 4]
            else:
                mids = [y]
            for mid in mids:
                records.append(
                    {
                        "panel": panel,
                        "unit": unit,
                        "arm": group,
                        "x_px": x + x0,
                        "y_px": mid + y0,
                        "split": len(mids) > 1,
                        "value": mx * (low - mid) / (low - top),
                    }
                )
    d = pd.DataFrame(records)
    for k, f in d.groupby("panel"):
        n = 7 if k in ["C", "E"] else 6
        assert f.groupby("arm").size().tolist() == [n] * 4, (k, thresh)
    return d


def wu():
    d = dots()
    write(d, "wu_coordinates")
    rows = []
    for panel, g in d.groupby("panel"):
        v = g.groupby("arm").value.mean()
        unit = g.unit.iloc[0]
        vals = [g[g.arm == a].value.to_numpy() for a in GROUPS]
        contrasts = {
            "KO_vs_WT_no_Abeta": [-1, 1, 0, 0],
            "KO_vs_WT_Abeta": [0, 0, -1, 1],
            "genotype_x_Abeta": [1, -1, -1, 1],
        }
        spec = PANELS[panel]
        step = spec[8] / (spec[6] - spec[7])
        for name, coefs in contrasts.items():
            value = sum(v[a] * c for a, c in zip(GROUPS, coefs))
            loo = [
                value + c * (q.mean() - xi) / (len(q) - 1)
                for c, q in zip(coefs, vals)
                if c
                for xi in q
            ]
            rows.append(
                dict(
                    panel=panel,
                    outcome=unit,
                    comparison=name,
                    **v.to_dict(),
                    contrast=value,
                    omit_one_min=min(loo),
                    omit_one_max=max(loo),
                    pixel_error=step * sum(map(abs, coefs)),
                )
            )
    write(rows, "wu_contrasts")


def raw_scott():
    path = BASE / "development/sources/EMBJ-39-e105380-s003.xlsx"
    assert (
        digest(path)
        == "47dee90ce29ad106c3557bdc15643a174c5747d7103e6ca0b59e5ebec80850df"
    )
    ws = openpyxl.load_workbook(path, data_only=True, read_only=True)["Fig2"]
    columns = list(zip(*ws.values))
    rows = []
    for arm, panel, measure, letters, start in [
        ("WT", "2A", "spines_per_um", "BC", 4),
        ("KO", "2C", "spines_per_um", "PQ", 4),
        ("WT", "2B", "mEPSC_Hz", "JK", 3),
        ("KO", "2D", "mEPSC_Hz", "YZ", 3),
    ]:
        for i, col in enumerate(letters):
            for j, value in enumerate(columns[ord(col) - 65][start - 1 :], start):
                if value is not None:
                    rows.append(
                        {
                            "panel": panel,
                            "arm": arm,
                            "metric": measure,
                            "masked": i,
                            "cell": f"{col}{j}",
                            "value": float(value),
                        }
                    )
    return pd.DataFrame(rows)


def joint():
    df = raw_scott()
    write(df, "mask_cells", OBS)
    effects = []
    for (arm, k), g in df.groupby(["arm", "metric"]):
        a, b = [g.loc[g.masked == j, "value"].to_numpy() for j in [0, 1]]
        dif = b.mean() - a.mean()
        deletions = np.r_[
            dif + (a - a.mean()) / (len(a) - 1), dif + (b.mean() - b) / (len(b) - 1)
        ]
        effects.append(
            {
                "arm": arm,
                "outcome": k,
                "n_bare": len(a),
                "n_masked": len(b),
                "bare": a.mean(),
                "masked": b.mean(),
                "diff": dif,
                "relative_percent": 100 * dif / a.mean(),
                "loo_min": deletions.min(),
                "loo_max": deletions.max(),
            }
        )
    write(effects, "mask_effects")
    wt = df[df.arm == "WT"].groupby(["metric", "masked"]).value.mean().unstack()
    density = wt.loc["spines_per_um", 1] / wt.loc["spines_per_um", 0]
    freq = wt.loc["mEPSC_Hz", 1] / wt.loc["mEPSC_Hz", 0]
    # Scale the unmasked arm to one density unit and one event unit.
    rows = []
    for name, extra, initial in [
        ("extra_silent", 0, freq),
        ("equal_rates", freq / density, freq / density),
        ("initial_unchanged", (freq - 1) / (density - 1), 1),
    ]:
        rows.append(
            {
                "example": name,
                "density_ratio": density,
                "frequency_ratio": freq,
                "original_rate_relative": initial,
                "extra_rate_relative": extra,
                "predicted_frequency_ratio": initial + (density - 1) * extra,
            }
        )
    write(rows, "same_means", "[IN-SILICO SIMULATION]")


def ps_robustness():
    d = pd.read_csv(BASE.parent / "data/Fig5Data_PsVue_changes.csv")
    d["alive"] = d.Survived_at_24h.eq("Y")
    out = []
    for omit in ["none", *sorted(d.Animal_ID.unique())]:
        x = d[d.Animal_ID != omit]
        cutoff = (
            x[x.Abeta == "-"].groupby("Brain_homogenate").DelPsVue_Pre.quantile(0.9)
        )
        u = x[x.Abeta == "+"].copy()
        u["high"] = u.DelPsVue_Pre > u.Brain_homogenate.map(cutoff)
        byslice = (
            u.groupby(["Animal_ID", "Slice_ID", "high"]).alive.mean().unstack().dropna()
        )
        matched = byslice.groupby("Animal_ID").mean()
        high = u[u.high]
        out.append(
            {
                "omitted": omit,
                "high_n": len(high),
                "high_retained": high.alive.sum(),
                "high_frac": high.alive.mean(),
                "matched_mice": len(matched),
                "within_mouse_gap_pp": 100 * (matched[True] - matched[False]).mean(),
            }
        )
    write(out, "ps_reclassify")


def main():
    OUT.mkdir(exist_ok=True)
    ps_survival()
    ps_robustness()
    joint()
    calcium()
    wu()


if __name__ == "__main__":
    main()
