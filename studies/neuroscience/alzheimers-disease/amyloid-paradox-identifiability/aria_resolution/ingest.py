"""Reproduce the curated extracts from public registry and human binding measurements."""

import hashlib
import json
from urllib.request import urlopen
from xml.etree import ElementTree as ET

from common import BIO, OBS, read, save


def binding(raw):
    t = ET.fromstring(raw).find(".//table-wrap[@id='Tab3']")
    rows = [[c for c in r] for r in t.iter("tr")]
    donors = [cell.text for cell in rows[0][1:]]
    out = []
    for row in rows[2:]:
        name = row[0].text
        if name == "Solanezumab":
            continue
        vals = []
        for cell in row[1:]:
            if cell.text == "No binding":
                assert cell.attrib["colspan"] == "2"
                vals.extend(["", ""])
            else:
                vals.append(cell.text)
        assert len(vals) == 8
        for i, sample in enumerate(donors):
            ru, pct = vals[i * 2 : i * 2 + 2]
            out.append(
                dict(
                    drug=name,
                    sample=sample,
                    bound_RU=ru,
                    remaining_pct=pct,
                    detected=int(bool(ru)),
                    table="PMC11091209 Table 3",
                )
            )
    return out


SOURCES = dict(binding="https://pmc-oa-opendata.s3.amazonaws.com/PMC11091209.1/PMC11091209.1.xml")
for i in ["04639050", "04437511", "05738486", "05108922", "03444870", "03443973"]:
    SOURCES[i] = "https://clinicaltrials.gov/api/v2/studies/NCT" + i


def check(raw):
    out = []
    for k, v in raw.items():
        values = []
        if k == "binding":
            matches = binding(v)
            for a, b in zip(matches, read("binding"), strict=True):
                assert all(str(t) == b[j] for j, t in a.items())
            message = "24 antibody by donor SPR rows"
        else:
            d = json.loads(v)
            for m in (
                d.get("resultsSection", {})
                .get("outcomeMeasuresModule", {})
                .get("outcomeMeasures", [])
            ):
                values.extend(
                    [
                        c.get("value")
                        for a in m.get("classes", [])
                        for b in a["categories"]
                        for c in b["measurements"]
                    ]
                )
            expected = {
                "04437511": [-87.03, -0.67],
                "05738486": [23.67, 18.57, 13.68, 18.31],
                "05108922": [-62.104, -16.413],
                "03444870": [9.06, -57.38],
                "03443973": [8.46, -48.00],
                "04639050": [],
            }
            for x in expected[k]:
                assert any(
                    str(t).lstrip("-").replace(".", "", 1).isnumeric() and float(t) == x
                    for t in values
                ), (k, x)
            message = (
                "registry outcome cell values " + " ".join(map(str, expected[k]))
                if expected[k]
                else "registry results present = " + str(d["hasResults"])
            )
        out.append(
            dict(
                label=BIO if k == "binding" else OBS,
                source=SOURCES[k],
                sha256=hashlib.sha256(v).hexdigest(),
                check=message,
            )
        )
    save("source_log", out)


if __name__ == "__main__":
    check({k: urlopen(url, timeout=45).read() for k, url in SOURCES.items()})
