"""[OBSERVED HUMAN TRIAL] Optional independent checks on retrieved public source tables.

Provide XML for PMC12413699 and API v2 JSON for NCT05738486, plus the two
pdftotext -layout files described in METHODS.md inside tmp/. No network calls.
"""

import csv
import hashlib
import json
import re
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SOURCES = ROOT / "tmp"


def read(name):
    with (ROOT / "data" / (name + ".csv")).open() as f:
        return list(csv.DictReader(f))


def verify():
    arms = read("tb6")
    tables = list(ET.parse(SOURCES / "12413699.xml").iter("table-wrap"))

    def rows(t):
        return [["".join(cell.itertext()).strip() for cell in row] for row in t.iter("tr")]

    one, two = map(rows, tables[:2])

    def check(field, values):
        assert [float(a[field]) for a in arms] == values, (field, values)

    check("n", [float(x.split("=")[1].strip(" )")) for x in one[0][1:]])

    def numbers(r):
        return [float(x.split()[0].replace("−", "-")) for x in r[1:]]

    for field, head in [("e", "ARIA-E"), ("h", "ARIA-H"), ("cl", "Amyloid adjusted")]:
        start = next(i for i, r in enumerate(two) if r[0].startswith(head))
        for i, w in enumerate(["24", "52", "76"], 1):
            r = two[start + i]
            assert r[0].startswith(w + " weeks")
            check(field + w, numbers(r))
    for field, head in [
        ("concurrent76", "Concurrent ARIA-E"),
        ("css76", "Cortical superficial"),
        ("mch76", "Microhemorrhage"),
        ("union76", "Any ARIA"),
    ]:
        check(field, numbers(next(r for r in one if r[0].startswith(head))))
    for g, tag in enumerate(["Non-carrier", "Heterozygous", "Homozygous"]):
        ginfo = next(r for r in one if r[0] == tag)
        check("g" + str(g), [float(x.split(";")[0]) for x in ginfo[1:]])
        check("e" + str(g), [float(x.split(";")[1].split()[0]) for x in ginfo[1:]])
    registry = json.loads((SOURCES / "TB6.json").read_text())
    assert registry["protocolSection"]["identificationModule"]["nctId"] == "NCT05738486"
    outcomes = registry["resultsSection"]["outcomeMeasuresModule"]["outcomeMeasures"]
    for index, key in [(0, "e24"), (3, "h24")]:
        m = outcomes[index]
        assert m["timeFrame"] == "24 Weeks" and ("ARIA-" + key[0].upper()) in m["title"]
        den = {r["groupId"]: int(r["value"]) for r in m["denoms"][0]["counts"]}
        num = {
            r["groupId"]: float(r["value"])
            for r in m["classes"][0]["categories"][0]["measurements"]
        }
        for a, label in zip(arms, ["Standard", "Titration", "Skipping", "Cmax"]):
            g = next(t["id"] for t in m["groups"] if label in t["title"])
            assert den[g] == int(a["n"]) and round(100 * int(a[key]) / den[g], 2) == num[g]
    fda = (
        (SOURCES / "FDA.txt")
        .read_text()
        .split("Table 7 Timing of first ARIA-E events")[-1]
        .split("Dr. Branagan")[0]
    )
    lookup = {int(i): int(y) for i, y in re.findall(r"(?m)^\s*(\d+)\s+(\d+)\s+\d+\s+\(", fda)}
    assert sum(lookup.values()) == 201
    assert [lookup.get(i, 0) for i in range(1, 20)] == [
        int(r["aaci"]) for r in read("baseline_fda")
    ]
    supp = (
        (SOURCES / "don.txt")
        .read_text()
        .split("eTable 13. Symptomatic")[-1]
        .split("Includes participant with questionable")[0]
    )
    pattern = r"\(N=(\d+), Nj=(\d+), Nx=(\d+)\)\s+(\d+) \([^)]+\)\s+(\d+) \([^)]+\)\s+(\d+) \("
    found = re.findall(pattern, supp)
    assert len(found) == 4
    for series, r in zip(found, read("recurrence")[:3]):
        n, first, ret, absent, mild, sym = map(int, series)
        assert [n, first, ret, mild + sym, sym] == [
            int(r[k]) for k in ("n", "first", "returned", "recurrence", "symptomatic_second")
        ]
        assert ret == absent + mild + sym
    assert list(map(int, found[-1])) == [2031, 444, 315, 216, 85, 14]
    print(
        "[OBSERVED HUMAN TRIAL] Verified ALZ 6 Tables 1 and 2, registry E/H, FDA Table 7 and eTable 13."
    )
    for path in ("12413699.xml", "TB6.json", "FDA.pdf", "don-sup.pdf"):
        print(path, hashlib.sha256((SOURCES / path).read_bytes()).hexdigest())


if __name__ == "__main__":
    verify()
