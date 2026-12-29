"""Reanalyse selected MERTK cohorts in Shi et al. (2021)."""
from __future__ import annotations

import argparse
import csv
from collections import defaultdict
from hashlib import sha256
from pathlib import Path
from xml.etree import ElementTree as ET
from zipfile import ZipFile

import numpy as np

HERE = Path(__file__).resolve().parent
DIGEST = "01fb05a9bf1d00c066020f31d17807c92a4f970dfe437809b5278249fc9183ea"
OBS = "[OBSERVED NEURON/PRECLINICAL]"
INF = "[INFERRED BOUND]"
ARMS = {"MERTKWT": "WT", "C-MERTKKO": "C", "A-MERTKKO": "A"}
LIMIT = {"mNSS": 14., "rotarod": 300.}


def save(name, rows, label):
    with (HERE/name).open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=["label", *rows[0]], lineterminator="\n")
        writer.writeheader()
        writer.writerows(dict(label=label, **r) for r in rows)


def parse(filename, papers):
    """Read cached scalar values directly from the selected workbook sheets."""
    if sha256(Path(filename).read_bytes()).hexdigest() != DIGEST:
        raise ValueError("Workbook changed. Check the source before extraction.")
    out = {}
    with ZipFile(filename) as book:
        strings = ["".join(t.text or "" for t in s.iterfind(".//{*}t"))
                   for s in ET.fromstring(book.read("xl/sharedStrings.xml"))]
        rels = {el.get("Id"): el.get("Target") for el in
                ET.fromstring(book.read("xl/_rels/workbook.xml.rels"))}
        tabs = ET.fromstring(book.read("xl/workbook.xml")).find("{*}sheets")
        rel = "{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id"
        for tab in tabs:
            key = tab.get("name")
            if key not in papers:
                continue
            root = ET.fromstring(book.read("xl/" + rels[tab.get(rel)]))
            sheet = {}
            for c in root.iterfind(".//{*}c"):
                v = c.findtext("{*}v")
                if v not in (None, ""):
                    sheet[c.get("r")] = strings[int(v)] if c.get("t") == "s" else v
            out[key] = sheet
    assert set(out) == papers
    return out


def extract(filename):
    panels = ("5b 5d 5k 5m 5o 5v 7e 7f 7g 7j 7k 7l 8d 8h 9b 9d 9i 9k").split()
    data = parse(filename, {"Fig." + p for p in panels})
    rows = []
    def add(panel, cell, kind, measure, units, unit, arm, day=14):
        values = data["Fig." + panel]
        if cell in values:
            rows.append(dict(sheet="Fig." + panel, cell=cell, stroke=kind, measure=measure,
                             units=units, unit=unit, arm=ARMS[arm.strip()], day=day,
                             value=float(values[cell])))
    for kind, panels in [("ischemic", ("5b","5d","5k","7e","7f","7g","8d","9b","9d")),
                         ("hemorrhagic", ("5m","5o","5v","7j","7k","7l","8h","9i","9k"))]:
        for panel, celltype in zip(panels[:2], ("myeloid","astrocyte")):
            sheet = data["Fig."+panel]
            for col, marker in zip("DEHI", ("SYP", "SYP", "Homer1", "Homer1")):
                for i in range(4, 24):
                    add(panel, f"{col}{i}", kind, f"{celltype}_{marker}",
                        "engulfed puncta AU", "slice", sheet[col+"3"])
        for panel, cols, name, scale in [
                (panels[2], "HIJ", "SYP_PSD95", "relative density %"),
                (panels[3], "EFG", "total", "spines per 100 um"),
                (panels[4], "EFG", "mature", "spines per 100 um"),
                (panels[5], "EFG", "filopodia", "spines per 100 um"),
                (panels[6], "BCD", "atrophy" if kind=="ischemic" else "ventricles",
                 "mm3" if kind=="ischemic" else "ipsi/contra")]:
            sheet = data["Fig."+panel]
            header = 2 if name in {"atrophy","ventricles"} else 3
            for col in cols:
                for i in range(header+1, 17):
                    add(panel, f"{col}{i}", kind, name, scale,
                        "mouse" if header == 2 else "slice", sheet[f"{col}{header}"])
        for panel, name in zip(panels[-2:], ("mNSS","rotarod")):
            sheet = data["Fig."+panel]
            for i in range(2, 25):
                if sheet.get("B"+str(i)) in ARMS:
                    arm = sheet["B"+str(i)]
                day = sheet.get("A"+str(i))
                if day in ("0","1","3","7","14"):
                    for col in "BCDEFGHIJKLMNOPQRSTUVWXY":
                        add(panel, f"{col}{i}", kind, name, "points" if name=="mNSS" else "s",
                            "mouse", arm, int(day))
    return rows


def read():
    with (HERE/"observations.csv").open(encoding="utf-8") as f:
        return list(csv.DictReader(f))


def groups(rows):
    by_key = defaultdict(list)
    for r in rows:
        key = r["stroke"], r["measure"], int(r["day"]), r["arm"]
        by_key[key].append(float(r["value"]))
    return {k:np.asarray(v) for k,v in by_key.items()}


def bootstrap(a, b, seed=17, n=20000):
    """Independent mouse resampling within two arms, at one visit."""
    rng = np.random.default_rng(seed)
    def means(v):
        return rng.choice(v, size=(n,len(v))).mean(axis=1)
    return np.quantile(means(a)-means(b), [.025, .975])


def possible(y, start_n, max_score):
    """Finite worst-case bounds when every baseline mouse remains in the target."""
    if start_n < len(y) or np.any(y < 0) or np.any(y > max_score):
        raise ValueError("Invalid range or denominator")
    return y.sum()/start_n, (y.sum()+(start_n-len(y))*max_score)/start_n


def analyze(rows):
    values = groups(rows)
    averages, checks = [], []
    for (stroke, endpoint, day, arm), a in values.items():
        if arm == "WT":
            continue
        def value(d, grp):
            return values[stroke,endpoint,d,grp]
        b = value(day, "WT")
        avg = dict(stroke=stroke, endpoint=endpoint, day=day, arm=arm,
                   n_WT=len(b), n_KO=len(a), mean_WT=b.mean(), mean_KO=a.mean(),
                   KO_minus_WT=a.mean()-b.mean(), pct_relative=100*(a.mean()/b.mean()-1)
                   if b.mean() and endpoint not in LIMIT else "")
        averages.append(avg)
        if endpoint not in LIMIT or day != 14:
            continue
        direction = -1 if endpoint == "mNSS" else 1
        effect = direction*(a.mean()-b.mean())
        lo, hi = bootstrap(direction*a, direction*b)
        na, nb = len(value(0,arm)), len(value(0,"WT"))
        amin, amax = possible(direction*a+(direction<0)*LIMIT[endpoint],na,LIMIT[endpoint])
        bmin, bmax = possible(direction*b+(direction<0)*LIMIT[endpoint],nb,LIMIT[endpoint])
        early = direction*(value(3,arm).mean()-value(3,"WT").mean())
        checks.append(dict(stroke=stroke,endpoint=endpoint,arm=arm,n_WT0=nb,n_KO0=na,
                           n_WT14=len(b),n_KO14=len(a),advantage_day3=early,
                           advantage_day14=effect,bootstrap_low=lo,bootstrap_high=hi,
                           change_in_advantage=effect-early,
                           missing_low=amin-bmax,missing_high=amax-bmin))
    return averages, checks


def improvement_limits(early, late, minimum):
    """Sharp count bounds over all complete pairings for an ordinal improvement."""
    if len(early) != len(late):
        raise ValueError("Both visits need a complete cohort")
    # Sort, then maximize each event or complement by greedy matching.
    def max_matching(xs, ys, qualifies):
        ys = sorted(ys)
        i = 0
        for x in sorted(xs):
            if i < len(ys) and qualifies(x, ys[i]):
                i += 1
        return i
    good = max_matching(early, late, lambda x,y: x-y >= minimum)
    other = max_matching(late, early, lambda y,x: x-y < minimum)
    return len(early)-other, good


def longitudinal(rows):
    # Match the Fig. 9b mouse columns explicitly within each arm and sheet.
    columns = defaultdict(dict)
    for r in rows:
        if r["sheet"] == "Fig.9b" and r["arm"] in {"WT","C"}:
            visit = columns[r["arm"], int(r["day"])]
            mouse = r["cell"].rstrip("0123456789")
            if mouse in visit:
                raise ValueError("Duplicated mouse column")
            visit[mouse] = float(r["value"])

    out = []
    for first in (1, 3):
        for size in (1, 2):
            proportions = {}
            gains = {}
            for arm in ("WT", "C"):
                ids = sorted(columns[arm, 0])
                if not ids or any(sorted(columns[arm,d]) != ids for d in (1,3,7,14)):
                    raise ValueError("Inconsistent mouse columns")
                early, late = [np.array([columns[arm,d][i] for i in ids]) for d in (first,14)]
                gain = early - late
                gains[arm] = gain
                lower, upper = improvement_limits(early,late,size)
                proportions[arm] = (lower/len(gain),upper/len(gain))
                out.append(dict(first_day=first,min_points=size,arm=arm,n=len(gain),
                                first_mean=early.mean(),final_mean=late.mean(),
                                gain=gain.mean(),improved_if_aligned=int(sum(gain>=size)),
                                min_improved=lower,max_improved=upper))
            advantage = gains["C"].mean()-gains["WT"].mean()
            low,high = bootstrap(gains["C"],gains["WT"],seed=19)
            for row in out[-2:]:
                row.update(advantage=advantage,gain_low_if_aligned=low,gain_high_if_aligned=high,
                           rate_gap_min=proportions["C"][0]-proportions["WT"][1],
                           rate_gap_max=proportions["C"][1]-proportions["WT"][0])
    return out


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--extract", type=Path, help="Re-extract from the verified source workbook")
    args = parser.parse_args()
    if args.extract:
        save("observations.csv", extract(args.extract), OBS)
    averages, checks = analyze(read())
    save("means.csv", averages, OBS)
    save("recovery.csv", checks, INF)
    save("longitudinal.csv", longitudinal(read()), INF)


if __name__ == "__main__":
    main()
