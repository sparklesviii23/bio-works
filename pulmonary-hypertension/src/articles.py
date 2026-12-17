"""Look up data links in public open articles. Keep article text local only."""

import re, sys, xml.etree.ElementTree as ET, urllib.request, urllib.parse, json, concurrent.futures
from pathlib import Path

C = Path("cache/literature")
C.mkdir(exist_ok=True)


def pmc(i):
    i = "PMC" + str(i).removeprefix("PMC")
    p = C / (i + ".xml")
    if not p.exists():
        url = "https://pmc-oa-opendata.s3.amazonaws.com/"
        rr = ET.fromstring(
            urllib.request.urlopen(
                url + "?list-type=2&prefix=" + i + ".", timeout=18
            ).read()
        )
        keys = [j.text for j in rr.findall(".//{*}Key") if j.text.endswith(".xml")]
        urls = [url + k for k in keys[::-1]] + [
            "https://www.ebi.ac.uk/europepmc/webservices/rest/" + i + "/fullTextXML"
        ]
        for target in urls:
            try:
                raw = urllib.request.urlopen(target, timeout=18).read()
                doc = ET.fromstring(raw)
                assert doc.tag == "article"
                p.write_bytes(raw)
                break
            except Exception:
                continue
    return ET.parse(p).getroot()


def desc(i):
    try:
        doc = pmc(i)
        text = " ".join(doc.itertext())
        d = set(re.findall(r"(?:GSE|PRJNA|EGAS|E-MTAB-)\d+", text))
        print(
            i,
            doc.findtext(".//article-title")[:52],
            sorted(d)[:25],
            [
                " ".join("".join(j.itertext()).split())[:110]
                for j in doc.findall(".//sec")
                if "availability" in str(j.findtext("title")).lower()
            ][:2],
            flush=True,
        )
    except Exception as e:
        print(i, str(e)[:100])


if __name__ == "__main__":
    with concurrent.futures.ThreadPoolExecutor(3) as pool:
        list(pool.map(desc, sys.argv[1:]))
