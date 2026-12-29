"""Recompute the [OBSERVED NEURON/PRECLINICAL] archive summaries in PRUNING.md.

Uses Python's standard library only.  By default it checks the saved CSVs.
Run with --write to regenerate them. Archives are read in memory.
"""

import csv
import xml.etree.ElementTree as ET
from argparse import ArgumentParser
from collections import defaultdict
from hashlib import sha256
from io import BytesIO, StringIO
from pathlib import Path
from statistics import mean, median, stdev
from urllib.request import urlopen
from zipfile import ZipFile

BASE = Path(__file__).resolve().parent
LABEL = "[OBSERVED NEURON/PRECLINICAL]"
FILES = {
    "tz": (
        "https://datashare.ed.ac.uk/bitstreams/196b995c-7014-4e2c-9c29-9cb49ea5e1d5/download",
        "eac367de1c278fe0c2f6461da2fbffac4590f6f2881ac1f35615f6491cd9d7ae",
    ),
    "casp": (
        "https://pmc-oa-opendata.s3.amazonaws.com/PMC11754728.1/41467_2025_56342_MOESM9_ESM.zip",
        "3f2207a963465297e903d96d223d93f2a22860b2c3780585dbc719b71bf7beac",
    ),
}


def get_archive(name, local):
    link, digest = FILES[name]
    if local is None:
        with urlopen(link, timeout=60) as response:
            raw = response.read()
    else:
        raw = (local / (name + ".zip")).read_bytes()
    if sha256(raw).hexdigest() != digest:
        raise ValueError(f"{name} source archive differs from verified release")
    return ZipFile(BytesIO(raw))


def uptake(archive):
    """Match AD vs control material within glial donor/plate and time."""
    for cell, id_key, time_key, units in [
        ("Microglia", "CaseID", "Time_mins", "minutes"),
        ("Astro", "Plate", "Time_hrs", "hours"),
    ]:
        name = f"Human{cell}CultureDataCurves.csv"
        by_time = defaultdict(lambda: defaultdict(dict))
        baseline_repeats = 0
        for row in csv.DictReader(archive.read(name).decode("utf-8-sig").splitlines()):
            if row["Treatment"] != "none":
                continue
            t = int(row[time_key])
            group = row["SNS_type"].upper()
            x = by_time[t][row[id_key]]
            value = (float(row["Phag_norm_max_con"]), float(row["Phagocytosis_index"]))
            if group in x:
                assert t == 0 and value == x[group] == (0, 0)
                baseline_repeats += 1
            x[group] = value
        assert baseline_repeats == (3 if cell == "Microglia" else 0)
        assert len(by_time[0]) == (11 if cell == "Microglia" else 9)
        for t, pairs in sorted(by_time.items()):
            assert all(set(p) == {"AD", "CONTROL"} for p in pairs.values())
            for j, unit in enumerate(["% final control index", "raw index"]):
                ad = [p["AD"][j] for p in pairs.values()]
                ctr = [p["CONTROL"][j] for p in pairs.values()]
                delta = [a - c for a, c in zip(ad, ctr)]
                loo = [mean(delta[:i] + delta[i + 1 :]) for i in range(len(delta))]
                yield {
                    "label": LABEL,
                    "source": "10.7488/ds/7492",
                    "glia": cell,
                    "time": t,
                    "time_unit": units,
                    "unit": unit,
                    "n_pairs": len(ad),
                    "ad_mean": mean(ad),
                    "ad_sd": stdev(ad),
                    "control_mean": mean(ctr),
                    "control_sd": stdev(ctr),
                    "paired_mean": mean(delta),
                    "paired_median": median(delta),
                    "paired_sd": stdev(delta),
                    "positive_pairs": sum(x > 0 for x in delta),
                    "omit_one_min": min(loo),
                    "omit_one_max": max(loo),
                }


def complement(archive):
    """Read the selected numeric columns without using Excel's display values."""
    with ZipFile(BytesIO(archive.read("Source data_Andoh_Raw data.xlsx"))) as book:
        strings = [
            "".join(el.itertext()) for el in ET.fromstring(book.read("xl/sharedStrings.xml"))
        ]
        xml = ET.fromstring(book.read("xl/workbook.xml"))
        names = {
            node.attrib["name"].split()[-1]: int(
                node.get("{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id")[
                    3:
                ]
            )
            for node in xml.findall(".//{*}sheet")
        }
        # Observation types and units from the corresponding figure axes.
        for panel, metric, columns, sizes in [
            ("5i", "VGAT+ PS+ C1q+ per mm2", "ABC", [5, 5, 5]),
            ("5j", "VGAT+ PS+ C3+ per mm2", "ABC", [5, 5, 5]),
            ("6e", "VGLUT1 uptake % control", "AB", [5, 5]),
            ("6f", "VGAT uptake % control", "AB", [5, 5]),
            ("6k", "VGAT + gephyrin thousands per mm2", "AB", [5, 5]),
            ("6l", "VGAT + gephyrin thousands per mm2", "AB", [5, 5]),
            ("6m", "VGLUT1 + Homer1 thousands per mm2", "AB", [5, 5]),
            ("6n", "VGLUT1 + Homer1 thousands per mm2", "AB", [5, 5]),
            ("6o", "CR3 KO VGAT uptake % control", "AB", [3, 3]),
            ("6p", "CR3 KO VGAT + gephyrin thousands per mm2", "AB", [3, 3]),
            ("S9f", "synaptophysin signal volume index", "AB", [94, 96]),
            ("S10c", "observed event latency in minutes", "BE", [13, 6]),
        ]:
            root = ET.fromstring(book.read(f"xl/worksheets/sheet{names[panel]}.xml"))
            cells = {}
            for c in root.findall(".//{*}c"):
                v = c.findtext("{*}v")
                if v is not None:
                    cells[c.get("r")] = strings[int(v)] if c.get("t") == "s" else float(v)
            for letter, n in zip(columns, sizes):
                vals = [
                    value
                    for key, value in cells.items()
                    if key[0] == letter and key[1:].isdigit() and isinstance(value, float)
                ]
                assert len(vals) == n, (panel, letter, len(vals))
                group = cells[letter + "1"]
                if panel == "S10c":
                    g, flag = ("A", "C") if letter == "B" else ("D", "F")
                    group = cells[g + "2"]
                    assert all(cells[flag + str(i)] == 1 for i in range(2, n + 2))
                yield {
                    "label": LABEL,
                    "source": "PMC11754728 (Source Data)",
                    "panel": panel,
                    "group": group,
                    "metric": metric,
                    "n": n,
                    "mean": mean(vals),
                    "sd": stdev(vals),
                    "median": median(vals),
                    "minimum": min(vals),
                    "maximum": max(vals),
                }


def as_csv(rows):
    buf = StringIO()
    writer = csv.DictWriter(buf, list(rows[0]), lineterminator="\n")
    writer.writeheader()
    for row in rows:
        writer.writerow({k: round(v, 7) if isinstance(v, float) else v for k, v in row.items()})
    return buf.getvalue()


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--archives", type=Path, help="directory containing tz.zip and casp.zip")
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    for key, make in [("tz", uptake), ("casp", complement)]:
        path = BASE / "data" / (make.__name__ + ".csv")
        with get_archive(key, args.archives) as archive:
            rows = list(make(archive))
        body = as_csv(rows)
        if args.write:
            path.write_text(body, encoding="utf-8")
        elif path.read_text(encoding="utf-8") != body:
            raise ValueError(f"Mismatch in {path.name}")
        print(f"{LABEL} {len(rows)} rows verified in {path.name}")


if __name__ == "__main__":
    main()
