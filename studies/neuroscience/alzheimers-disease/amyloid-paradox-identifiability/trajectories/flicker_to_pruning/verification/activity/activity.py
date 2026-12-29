"""Reanalyse longitudinal mouse cortical spine observations from Zenodo 20301802."""
from __future__ import annotations

import csv
from hashlib import sha256
from io import BytesIO
from pathlib import Path
import re
from xml.etree import ElementTree as ET
from zipfile import ZipFile

import numpy as np

HERE = Path(__file__).resolve().parent
DIGEST = "0c6727cc9e12c5591170b523d0ac23e7b4a487e661f4ed75901ab5d28494cd40"
OBS = "[OBSERVED NEURON/PRECLINICAL]"
INF = "[INFERRED BOUND]"
LABELS = ["Base", "FC", "TR1", "TR2"]
DAYS = (0, 1, 3, 5)
BOOKS = ("Paired", "Ext", "Unpaired")
SAMPLES = "IJKLMNOPQRSTUVWX"


def read_book(data):
    """Parse only the cells used here. No macros, formulas or external links run."""
    with ZipFile(BytesIO(data)) as book:
        strings = ["".join(t.text or "" for t in s.iterfind(".//{*}t"))
                   for s in ET.fromstring(book.read("xl/sharedStrings.xml"))]
        rels = {e.get("Id"): e.get("Target") for e in
                ET.fromstring(book.read("xl/_rels/workbook.xml.rels"))}
        tabs = ET.fromstring(book.read("xl/workbook.xml")).find("{*}sheets")
        rel = "{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id"
        assert len(tabs) == 8
        for index, tab in enumerate(tabs):
            name = tab.get("name")
            assert LABELS[index % 4].upper() in name.upper()
            body = ET.fromstring(book.read("xl/" + rels[tab.get(rel)]))
            segment = 0
            records = {}
            blocks = []
            for row in body.find("{*}sheetData"):
                lineno = int(row.get("r"))
                if lineno < 2:
                    continue
                cells = {}
                for c in row.findall("{*}c"):
                    letter = c.get("r").rstrip("0123456789")
                    val = c.findtext("{*}v")
                    if val is not None and val != "":
                        cells[letter] = strings[int(val)] if c.get("t") == "s" else val
                if cells.get("A"):
                    m = re.search(r"(X\d+_\w+?_[FM])_.*?(ROI\d+)", cells["A"], re.I)
                    assert m, cells["A"]
                    blocks.append(m.groups())
                    segment += 1
                if "F" not in cells:
                    continue
                key = segment, int(cells["F"])
                assert key not in records and segment > 0
                # D5 is used only to score presence at the location.
                trace = [] if index % 4 == 3 else [float(cells[x]) for x in SAMPLES]
                records[key] = (lineno, cells.get("G", ""), trace)
            yield name, blocks, records


def extract(path=HERE / "raw_data.zip"):
    raw = Path(path).read_bytes()
    if sha256(raw).hexdigest() != DIGEST:
        raise ValueError("Unexpected archive. Use the specified version 1.")
    panel, audits = [], []
    with ZipFile(BytesIO(raw)) as archive:
        for book in BOOKS:
            sheets = list(read_book(archive.read("raw_data/" + book + "_spine.xlsx")))
            ref = sheets[0][1]
            for i, (name, blocks, records) in enumerate(sheets):
                assert len(ref) == len(blocks)
                assert records.keys() == sheets[i % 4][2].keys()
                diffs = [(j, x, y) for j, (x, y) in enumerate(zip(ref, blocks), 1) if x != y]
                for j, x, y in diffs:
                    assert (book == "Unpaired" and i in (1, 5) and 6 <= j <= 10
                            and x[0] == "X125_05LE_F" and y[0] == "X125_05RE_F"
                            and x[1] == y[1]) or (book == "Paired" and i == 7 and j == 10)
                audits.append(dict(book=book, sheet=name, tone_khz=4 if i < 4 else 12,
                                    day=DAYS[i % 4], segments=len(blocks), n=len(records),
                                    blocks_with_name_change=len(diffs)))
            for (segment, site), (lineno, annotation, _) in sheets[1][2].items():
                key = segment, site
                mouse, roi = ref[segment-1]
                row = dict(book=book, mouse=mouse, segment=segment, roi=roi, site=site,
                           d1_G=annotation, tagged_3e=int("3e" in annotation.lower()))
                for i, (_, _, d) in enumerate(sheets):
                    day, tone = DAYS[i % 4], 4 if i < 4 else 12
                    r, _, signal = d.get(key, ("", "", []))
                    row[f"row_{tone}k_d{day}"] = r
                    if day == 5:
                        continue
                    pre = sum(signal[:5]) / 5 if r else None
                    row[f"pre_{tone}k_d{day}"] = pre
                    row[f"tone_{tone}k_d{day}"] = sum(signal[5:])/11 if r else None
                    for framecount in (10, 11):
                        net = sum(signal[5:5+framecount])/framecount - pre if r else None
                        row[f"net{framecount}_{tone}k_d{day}"] = net
                panel.append(row)
    return panel, audits


def summarize(rows, tone=4, frames=11, metric="switch", threshold=0., reps=10000, seed=427):
    """Landmark is D1. Never select by future response or D3 survival."""
    def array(key):
        return np.asarray([r[key] for r in rows], float)

    def signal(day):
        return array(f"net{frames}_{tone}k_d{day}")

    base, d1, d3 = map(signal, (0, 1, 3))
    risk = np.ones(len(d1), bool)
    weak = d1 <= threshold
    if metric == "switch":
        risk = base > threshold
    elif metric in ("absolute", "pretone", "existing", "new", "joint"):
        if metric == "existing":
            risk = np.isfinite(base)
        elif metric == "new":
            risk = np.isnan(base)
        kind = "pre" if metric == "pretone" else "tone"
        intensity = array(f"{kind}_{tone}k_d1")
        threshold = float(np.quantile(intensity, .25))
        weak = intensity <= threshold
        if metric == "joint":
            weak &= array(f"tone_12k_d1") <= np.quantile(array("tone_12k_d1"), .25)
    elif metric == "large_switch":
        risk = (base > threshold) & ((d1 <= 0) | (d1 > threshold))
        weak = d1 <= 0
    elif metric != "all":
        raise ValueError("Unknown metric")
    # Keep D3 absence separate from retained sites with a weak signal.
    absent = np.isnan(d3)
    present5 = np.array([bool(r["row_4k_d5"]) for r in rows])
    positive = d3 > (threshold if metric in ("switch", "large_switch") else 0)
    lost5 = absent & ~present5
    _, mouse = np.unique([r["mouse"] for r in rows], return_inverse=True)
    total = np.max(mouse)+1
    counts, result = [], dict(metric=metric, threshold=threshold, tone_khz=tone,
                              tone_samples=frames, n_d1=len(rows), animal_codes=total)
    for name, grp in [("weak", risk & weak), ("strong", risk & ~weak)]:
        outcomes = [grp, grp & absent, grp & positive, grp & ~absent & ~positive,
                    grp & lost5, grp & absent & present5]
        table = np.stack([np.bincount(mouse, weights=s, minlength=total)
                          for s in outcomes], axis=1)
        counts.append(table)
        for k, s in zip(("n", "absent", "positive", "low", "absent_both", "reoccupied"), outcomes):
            result[name+"_"+k] = int(s.sum())
    counts = np.stack(counts, axis=1)
    rng = np.random.default_rng(seed)
    draws = rng.multinomial(total, np.full(total, 1 / total), size=reps)
    boot = np.einsum("ib,bjk->ijk", draws, counts)
    leaves = counts.sum(axis=0) - counts
    def loss_contrast(a, endpoint=1):
        with np.errstate(divide="ignore", invalid="ignore"):
            return a[..., 0, endpoint]/a[..., 0, 0] - a[..., 1, endpoint]/a[..., 1, 0]
    for prefix, endpoint in [("loss", 1), ("both_absent", 4)]:
        di = loss_contrast(boot, endpoint)
        loo = loss_contrast(leaves, endpoint)
        lo, hi = np.nanquantile(di, [.025, .975])
        result.update({prefix+"_difference": float(loss_contrast(counts.sum(axis=0), endpoint)),
                       prefix+"_lo": float(lo), prefix+"_hi": float(hi),
                       prefix+"_leave_one_min": float(np.nanmin(loo)),
                       prefix+"_leave_one_max": float(np.nanmax(loo)),
                       prefix+"_valid_boot": int(np.isfinite(di).sum())})
    return result


def conditional_permutation(rows, reps=10000, seed=27):
    """Shuffle D3 outcomes among baseline-positive D1 sites within each dendrite."""
    by_branch = {}
    for r in rows:
        if (r["net11_4k_d0"] or 0.) > 0:
            k = r["book"], r["segment"]
            by_branch.setdefault(k, []).append(r)
    rng = np.random.default_rng(seed)
    samples = np.zeros((reps, 3), int)
    total = np.zeros(3, int)
    for branch in by_branch.values():
        # One draw preserves the exact three-way margins in each dendrite.
        def outcome(r):
            v = r["net11_4k_d3"]
            return 0 if v is None else 1 if v > 0 else 2
        a = np.array([outcome(r) for r in branch])
        weak = np.array([r["net11_4k_d1"] <= 0 for r in branch])
        total += np.bincount(a[weak], minlength=3)
        samples += rng.multivariate_hypergeometric(np.bincount(a, minlength=3),
                                                  weak.sum(), size=reps)
    rows = []
    for name, obs, sim in zip(["absent", "positive", "nonpositive"], total, samples.T):
        lo, hi = np.quantile(sim, [.025, .975])
        rows.append(dict(d3=name, observed=obs, shuffled_mean=sim.mean(),
                         shuffled_low=lo, shuffled_high=hi, n_shuffles=reps))
    return rows


def save(name, rows, label):
    path = HERE / name
    with path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=["label", *rows[0]], lineterminator="\n")
        writer.writeheader()
        writer.writerows(dict(label=label, **row) for row in rows)


def main():
    panel, audits = extract()
    save("observations.csv", panel, OBS)
    save("source_checks.csv", audits, OBS)
    summaries = []
    for group in ("paired", "unpaired"):
        selected = [r for r in panel if (r["book"] == "Unpaired") == (group == "unpaired")]
        if group == "paired":
            save("permutation.csv", conditional_permutation(selected), INF)
        for tone in (4, 12):
            for frames, metric, threshold in [(11,"switch",0.), (10,"switch",0.),
                                               (11,"switch",.1), (11,"large_switch",.1),
                                               (11,"all",0.), (11,"absolute",0.)]:
                summaries.append(dict(group=group, subset="all",
                                      **summarize(selected, tone, frames, metric, threshold)))
            for metric in ("pretone", "existing", "new", "joint"):
                if metric == "joint" and tone == 12:
                    continue
                summaries.append(dict(group=group, subset="all",
                                      **summarize(selected, tone, metric=metric)))
        clean = [r for r in selected if
                 r["tagged_3e"] == int(r["net11_4k_d3"] is None)]
        summaries.append(dict(group=group, subset="annotation_concordant", **summarize(clean)))
        if group == "unpaired":
            clean = [r for r in selected if not r["mouse"].startswith("X125_")]
            summaries.append(dict(group=group, subset="exact_mouse", **summarize(clean)))
    save("contrasts.csv", summaries, INF)


if __name__ == "__main__":
    main()
