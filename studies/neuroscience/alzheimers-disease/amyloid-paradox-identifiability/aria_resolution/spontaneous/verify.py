"""Re-read every count driving the 17 comparisons from open human-study records."""

import csv
import hashlib
import json
import re
import xml.etree.ElementTree as ET
from urllib.parse import urlencode
from urllib.request import urlopen

if __package__:
    from .analysis import HERE, calculate, evidence, totals
else:
    from analysis import HERE, calculate, evidence, totals


def get(url):
    with urlopen(url, timeout=30) as resp:
        return resp.read()


def table(document, index):
    tab = list(document.iter("table-wrap"))[index]
    return [[" ".join("".join(y.itertext()).split()) for y in row] for row in tab.iter("tr")]


def pair(entry):
    match = re.match(r"(\d+)/\s*(\d+)", entry)
    return tuple(map(int, match.groups()))


def main():
    rows = []
    ledger = evidence()

    def confirm(k, count, n, eligible, url, data):
        if totals(ledger, k) != (count, n, eligible):
            raise ValueError(f"{k} differs in {url}")
        rows.append(
            dict(
                label=ledger[k]["label"],
                key=k,
                value=count,
                denominator=n,
                eligible=eligible,
                url=url,
                sha256=hashlib.sha256(data).hexdigest(),
            )
        )

    prefix = "https://pmc-oa-opendata.s3.amazonaws.com/"
    url = prefix + "PMC13823922.1/PMC13823922.1.xml"
    raw = get(url)
    doc = ET.fromstring(raw)
    demographics = table(doc, 0)
    pathology = table(doc, 1)
    groups = ["control1", "control2", "ri"]
    assert pathology[0][1:4] == ["CAA (ICH−)", "CAA (ICH+)", "CAA-ri"]
    for i, group in enumerate(groups, 1):
        n = int(re.search(r"n = (\d+)", demographics[0][i])[1])
        genotypes = next(r[i] for r in demographics if r[0].startswith("APOE genotype"))
        homo = int(re.search(r"ε4/4, (\d+)", genotypes)[1])
        missing = int(re.search(r"Unknown, (\d+)", genotypes)[1])
        confirm(group + "_e44", homo, n - missing, n, url, raw)
        for key, description in [
            ("cap", "Capillary angiopathy"),
            ("clear", "Any feature of plaque removal"),
            ("vessel", "Any feature of vasculopathy"),
            ("throm", "Luminal thrombosis"),
            ("phago", "Phagocytosis of Aβ"),
        ]:
            x, d = pair(next(r[i] for r in pathology if r[0].startswith(description)))
            confirm(group + "_" + key, x, d, n, url, raw)

    url = prefix + "PMC11894547.1/PMC11894547.1.xml"
    raw = get(url)
    trial = table(ET.fromstring(raw), 1)
    assert trial[6][0].startswith("ARIA-E")
    for j, key in enumerate(["placebo", "don"], 1):
        for i, term in enumerate(["Noncarrier", "Heterozygote", "Homozygote"]):
            assert trial[8 + i][0] == term
            x, d = pair(trial[8 + i][j])
            confirm(key + str(i), x, d, d, url, raw)

    url = "https://www.ebi.ac.uk/europepmc/webservices/rest/search?" + urlencode(
        dict(query="EXT_ID:32568365 AND SRC:MED", format="json", resultType="core", pageSize=3)
    )
    record = json.loads(get(url))["resultList"]["result"][0]
    assert record["id"] == "32568365"
    abstract = record["abstractText"]
    matches = re.findall(r"(\d+) of (\d+) \[\d+%\] vs (\d+) of (\d+) \[\d+%\]", abstract)
    assert len(matches) == 3
    for outcome, values in zip(["clinical", "mri", "recur"], matches):
        for j, key in enumerate(["given", "none"]):
            x, d = map(int, values[2 * j : 2 * j + 2])
            confirm(key + "_" + outcome, x, d, int(matches[0][2 * j + 1]), url, abstract.encode())
    required = {k for b in calculate() for k in b["inputs"].split()}
    assert required.issubset({r["key"] for r in rows})
    with (HERE / "source_checks.csv").open("w", encoding="utf-8", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=rows[0])
        writer.writeheader()
        writer.writerows(rows)
    print("[INFERRED PHYSICAL BOUND]", len(rows), "published rows verified")


if __name__ == "__main__":
    main()
