"""Reproduce the microglia sensitivity analysis with Python's standard library."""
import argparse
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
import csv
from hashlib import sha256
from io import BytesIO, StringIO
from pathlib import Path
from statistics import mean, median
import tempfile
from urllib.request import Request, urlopen
import xml.etree.ElementTree as ET
from zipfile import ZipFile

BASE = Path(__file__).resolve().parent
URL = "https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/"
EX = "[OBSERVED NEURON/PRECLINICAL]"
HUM = "[OBSERVED HUMAN TISSUE]"
INF = "[INFERRED BOUND]"
CULTURE = ["neurons", "microglia", "microglia_AnnV"]
MICE = ["WT_CV", "NL-F_CV", "WT_R47H", "NL-F_R47H"]


def read(name):
    with (BASE / name).open(encoding="utf-8", newline="") as stream:
        return list(csv.DictReader(stream))


def serialize(rows):
    buf = StringIO()
    writer = csv.DictWriter(buf, list(rows[0]), lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    return buf.getvalue()


def download_group(items):
    """Fetch ZIP directory and selected XLSX entries, without extracting paths."""
    url = URL + items[0]["archive"]
    total = int(items[0]["archive_bytes"])
    if url.endswith(".xlsx"):
        url = url.replace("PMC10548173.1", "PMC11377753.1")
        with urlopen(url, timeout=60) as response:
            return {items[0]["workbook"]: response.read()}

    def part(a, b):
        req = Request(url, headers={"Range": f"bytes={a}-{b}"})
        with urlopen(req, timeout=60) as response:
            if response.status != 206:
                raise ValueError(f"{url} requires a server supporting byte ranges")
            raw = response.read()
        if len(raw) != b - a + 1:
            raise ValueError("Truncated public archive")
        return raw

    scratch = BASE / ".work"
    scratch.mkdir(exist_ok=True)
    found = {}
    with tempfile.TemporaryFile(dir=scratch) as outer:
        outer.seek(total - 65536)
        outer.write(part(total - 65536, total - 1))
        with ZipFile(outer) as folder:
            for item in items:
                entry = folder.getinfo(item["member"])
                off = entry.header_offset
                outer.seek(off)
                outer.write(part(off, min(total - 1, off + entry.compress_size + 1200)))
                outer.flush()
                found[item["workbook"]] = folder.read(entry)
    return found


def source_books(directory=None):
    rows = read("manifest.csv")
    if directory:
        books = {r["workbook"]: (directory / (r["workbook"] + ".xlsx")).read_bytes()
                 for r in rows}
    else:
        grouped = defaultdict(list)
        for row in rows:
            grouped[row["archive"]].append(row)
        with ThreadPoolExecutor(max_workers=4) as pool:
            books = {k: v for group in pool.map(download_group, grouped.values())
                     for k, v in group.items()}
    for row in rows:
        key = row["workbook"]
        if sha256(books[key]).hexdigest() != row["member_sha256"]:
            raise ValueError(f"Unverified workbook {key}")
    return books


def sheet_cells(data):
    """Numeric cell values only. Ignore graphics, formulas without results and formatting."""
    result = {}
    with ZipFile(BytesIO(data)) as book:
        root = ET.fromstring(book.read("xl/workbook.xml"))
        rels = ET.fromstring(book.read("xl/_rels/workbook.xml.rels"))
        targets = {node.get("Id"): node.get("Target") for node in rels}
        for sheet in root.findall(".//{*}sheet"):
            rid = sheet.get("{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id")
            target = targets[rid]
            path = target[1:] if target.startswith("/") else "xl/" + target
            xml = ET.fromstring(book.read(path))
            result[sheet.get("name")] = {
                c.get("r"): float(c.findtext("{*}v")) for c in xml.findall(".//{*}c")
                if c.get("t", "n") == "n" and c.findtext("{*}v") not in (None, "")
            }
    return result


def extract(books):
    """Generate an offline numerical subset. Each original cell has a unique address."""
    tables = {name: sheet_cells(data) for name, data in books.items()}
    rows = []

    def take(wb, panel, group, col, start, end, unit, time, level, block="", sheet=None,
             summary_cell=None, scale=1, digits=None):
        sheet = sheet or next(iter(tables[wb]))
        cells = tables[wb][sheet]
        found = []
        for i in range(start, end + 1):
            loc = f"{col}{i}"
            if loc not in cells:
                continue
            v = cells[loc]
            found.append(v)
            rows.append(dict(label=HUM if panel == "4H" else EX, workbook=wb, sheet=sheet,
                             cell=loc, panel=panel, group=group, time=time,
                             level=level, block=block, raw=v, scale=scale, unit=unit))
        if not found:
            raise ValueError((wb, sheet, col, group))
        if summary_cell:
            calc = mean(found) if level == "region_mean" else median(found)
            tol = 1e-6 if digits is None else 0.501 * 10**(-digits)
            if abs(calc - cells[summary_cell]) > tol:
                raise ValueError((wb, sheet, col, "summary discrepancy", calc, cells[summary_cell]))

    for panel, groups, level, n in [
        ("1A", ["control", "AD", "AD_AnnV"], "donor", 6),
        ("1E", ["control", "oligomer", "oligomer_AnnV"], "experiment", 3),
    ]:
        for col, group in zip("GHI", groups):
            take(panel, panel, group, col, 2, n+1, "uptake AUC relative to control", "3h", level)
    for rep, start in enumerate((5, 16, 28), 1):
        for j, t in enumerate((0, 15, 30, 45)):
            for cols, group in [("BCD", "control"), ("EFG", "oligomer")]:
                for col in cols[:2 if rep == 1 else 3]:
                    take("1G", "1G", group, col, start+j, start+j, "PSVue-Homer1 fold",
                         f"{t}min", "region_mean", rep)
    for rep, (a, b) in enumerate([("B","C"), ("E","F"), ("H","I")], 1):
        for col, group in [(a, "PS-"), (b, "PS+")]:
            take("2E-F", "2F", group, col, 3, 82, "transients/min", "48h", "spine_median",
                 rep, "Figure 2F", col+"83")
        for col, group in [(a, "PS+"), (b, "PS-")]:
            take("2B", "2B", group, col, 4, 31, "% of mobilized Homer1", "10min window",
                 "region_mean", rep, summary_cell=col+"32")
        for group, cols, density_col in zip(CULTURE, ["BCD", "FGH", "JKL"],
                                            ["BCD", "GHI", "LMN"][rep-1]):
            for col, t in zip(cols, ["0h", "24h", "48h"]):
                take("2G-H", "2G", group, col, 5, 255, "transients/min", t, "spine_median",
                     rep, f"frequency #{rep}", col+"3")
            take("2J-K", "2J", group, density_col, 4, 19, "PSVue puncta/100 um2",
                 "48h", "region_median", rep, "Figure 2J", density_col+"21", digits=3)
    for col, group in zip("HIJK", ["control_R47H", "oligomer_R47H", "control_CV", "oligomer_CV"]):
        take("3B", "3B", group, col, 2, 5, "uptake AUC", "3h", "experiment",
             sheet="Figure 3B Corrected")
    for panel, columns, start, end, unit in [
        ("3C", "BCDE", 3, 6, "C1qa area / WT"),
        ("3F", "GHIJ", 4, 9, "lysosomal Homer1 / microglial volume x 100"),
        ("3H", "GHIJ", 4, 9, "paired density / matched control"),
    ]:
        for col, group in zip(columns, MICE):
            take(panel, panel, group, col, start, end, unit, "age 6mo", "mouse")
    # Correction workbook contains raw fields in six-row blocks separated by borders.
    # Check that all normalized records use the saved WT mean B30 as denominator.
    cells = tables["4E"]["RawData Bassoon Fig4E"]
    for raw, norm, group in zip("BCDE", "GHIJ", MICE):
        for i in range(4,28):
            if raw+str(i) in cells:
                assert abs(cells[raw+str(i)]/cells["B30"] - cells[norm+str(i)]) < 1e-10
        for rep in range(4):
            take("4E", "4E", group, raw, 4+6*rep, 9+6*rep, "Bassoon relative density",
                 "age 6mo", "field_mean", rep+1, scale=1/cells["B30"])
    for col, group in zip("EF", MICE[1::2]):
        take("4B", "4B", group, col, 4, 7, "% Homer1 with PSVue", "age 6mo", "mouse", scale=100)
    for col, group in zip("FGH", ["neurons", "CV", "R47H"]):
        take("4D", "4D", group, col, 4, 7, "transients/min", "48h", "experiment_median")
    for col, group in zip("CDEF", ["control", "AD", "control_TREM2", "AD_TREM2"]):
        take("4H", "4H", group, col, 3, 13, "cleaved / procaspase-3", "autopsy", "donor")
    return rows


def analyze(rows):
    """Calculate within-block statistics before contrasts. Never pool spines across blocks."""
    blocks = defaultdict(list)
    units = []
    summaries = {}
    for r in rows:
        key = (r["label"], r["panel"], r["group"], r["time"], r["unit"], r["level"],
               r["block"] or r["cell"])
        blocks[key].append(float(r["raw"]) * float(r["scale"]))
    for (label, panel, group, t, unit, level, block), vs in blocks.items():
        value = median(vs) if level.endswith("_median") else mean(vs)
        for tag, outcome, name in [(panel, value, unit)] + ([
            ("2G_zero", 100*vs.count(0)/len(vs), "% zero transients"),
            ("2G_mean", mean(vs), "transients/min"),
        ] if panel == "2G" else []):
            units.append(dict(label=label, panel=tag, group=group, time=t, unit=name, block=block,
                              n_records=len(vs), value=outcome))
            summaries.setdefault((tag, t, group), []).append(outcome)
    contrasts = []

    def emit(tag, t, left, right, unit, xs, ys, paired=False, panel=None):
        diff = mean(xs) - mean(ys)
        if tag in ("3H","4E"):
            # No mouse pair IDs. Try every possible matched-pair deletion.
            alt = [mean(xs[:i]+xs[i+1:])-mean(ys[:j]+ys[j+1:])
                   for i in range(len(xs)) for j in range(len(ys))]
        elif paired:
            assert len(xs) == len(ys)
            gaps = [x-y for x, y in zip(xs, ys)]
            alt = [mean(gaps[:i]+gaps[i+1:]) for i in range(len(xs))]
        else:
            alt = [mean(xs[:i]+xs[i+1:])-mean(ys) for i in range(len(xs))]
            alt += [mean(xs)-mean(ys[:i]+ys[i+1:]) for i in range(len(ys))]
        contrasts.append(dict(label=INF, origin=HUM if tag=="4H" else EX, panel=panel or tag,
                              time=t, lhs=left, rhs=right, unit=unit, n_left=len(xs),
                              n_right=len(ys), mean_left=mean(xs), mean_right=mean(ys),
                              left_minus_right=diff, deletion=("any_possible_pair" if tag in ("3H","4E") else
                                        "block" if paired else "single_unit"),
                              omit_one_min=min(alt), omit_one_max=max(alt)))

    for tag, t in dict.fromkeys((u["panel"], u["time"]) for u in units):
        unit = next(u["unit"] for u in units if u["panel"]==tag)
        comparisons = {
            "1A": [("AD", "control"), ("AD_AnnV", "AD")],
            "1E": [("oligomer", "control"), ("oligomer_AnnV", "oligomer")],
            "1G": [("oligomer", "control")], "2B": [("PS+", "PS-")],
            "2F": [("PS+", "PS-")],
            "3B": [("oligomer_R47H", "control_R47H"), ("oligomer_CV", "control_CV")],
            "4B": [("NL-F_R47H", "NL-F_CV")],
            "4D": [("R47H","CV"), ("neurons","CV")],
            "4H": [("AD","control"), ("AD_TREM2","AD"), ("control_TREM2","control"),
                   ("AD_TREM2","control_TREM2")],
        }
        if tag in ["2G","2G_zero","2G_mean","2J"]:
            pairs = [("neurons","microglia"), ("microglia_AnnV","microglia")]
        elif tag in ["3C","3F","3H","4E"]:
            pairs = [("NL-F_CV","WT_CV"), ("NL-F_R47H","WT_R47H")]
            if tag in ("3C","3F"):
                pairs.append(("NL-F_R47H","NL-F_CV"))
        else:
            pairs = comparisons[tag]
        for a,b in pairs:
            xs = summaries[tag,t,a]
            ys = summaries[tag,t,b]
            emit(tag,t,a,b,unit,xs,ys,tag.startswith("2") or tag=="1G")
            if tag.startswith("2G") and t=="48h":
                for ref in ["0h","24h"]:
                    xa = [x-y for x,y in zip(xs,summaries[tag,ref,a])]
                    xb = [x-y for x,y in zip(ys,summaries[tag,ref,b])]
                    emit(tag, t+" minus "+ref, a, b, unit, xa, xb, True)
        if tag in ["3C","3F"]:
            # Four unlinked samples. Omit one animal at a time across all four.
            arms = [summaries[tag,t,g] for g in MICE]
            def effect(vals):
                return mean(vals[3])-mean(vals[2])-mean(vals[1])+mean(vals[0])
            deleted = []
            for j, arm in enumerate(arms):
                for i in range(len(arm)):
                    sample = list(arms)
                    sample[j] = arm[:i]+arm[i+1:]
                    deleted.append(effect(sample))
            common, risk = [mean(arms[j+1])-mean(arms[j]) for j in (0,2)]
            contrasts.append(dict(label=INF, origin=EX, panel=tag, time=t,
                                  lhs="NL-F minus WT, R47H", rhs="NL-F minus WT, CV",
                                  unit=unit, n_left=len(arms[2])+len(arms[3]),
                                  n_right=len(arms[0])+len(arms[1]), mean_left=risk,
                                  mean_right=common,left_minus_right=effect(arms),
                                  deletion="single_mouse",omit_one_min=min(deleted),
                                  omit_one_max=max(deleted)))
    return units, contrasts


def silence_bounds(units):
    """Frechet bounds in an artificial fixed cohort, block by block."""
    zero = {(u["group"], u["time"], str(u["block"])): float(u["value"])
            for u in units if u["panel"] == "2G_zero"}
    result = []
    for arm in CULTURE:
        for start in ["0h", "24h"]:
            margins = [(zero[arm,start,i], zero[arm,"48h",i]) for i in ("1","2","3")]
            pairs = [(max(0.,x-y),min(x,100.-y)) for x,y in margins]
            values = [(*margin,*pair) for margin,pair in zip(margins,pairs)]
            values.append(tuple(mean(col) for col in zip(*values)))
            for block,(x,y,lo,hi) in zip(["1","2","3","average"],values):
                result.append(dict(label=INF,panel="2G",group=arm,start=start,end="48h",
                                   block=block,zero_start_pct=x,zero_end_pct=y,
                                   zero_to_positive_min_pct=lo,zero_to_positive_max_pct=hi))
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group()
    source.add_argument("--fetch", action="store_true", help="recheck numeric cells against PMC")
    source.add_argument("--books", type=Path, help="directory with workbook IDs as filenames")
    parser.add_argument("--rebuild", action="store_true", help="replace observations after verification")
    args = parser.parse_args()
    if args.fetch or args.books:
        data = serialize(extract(source_books(args.books)))
        if args.rebuild:
            (BASE/"observations.csv").write_text(data, encoding="utf-8")
        elif data != (BASE/"observations.csv").read_text(encoding="utf-8"):
            raise ValueError("Offline data do not match archived cells")
        print("Verified 15 public workbooks")
    observations = read("observations.csv")
    units, contrasts = analyze(observations)
    for fn, items in [("units.csv", units), ("contrasts.csv", contrasts),
                      ("silence_bounds.csv", silence_bounds(units))]:
        (BASE/fn).write_text(serialize(items), encoding="utf-8")
        print(fn, len(items))
