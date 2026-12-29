"""Optional extraction from source archives. Offline computations require only data/.
PyMuPDF and Pillow are needed here. Source paths and checksums are recorded explicitly.
"""

from pathlib import Path
import json, csv, hashlib, subprocess, re, xml.etree.ElementTree as ET
import numpy as np
from PIL import Image
import pymupdf as pdf

R = Path(__file__).resolve().parent
D = R / "data"
TMP = R / ".tmp"
TRIAL = "[OBSERVED HUMAN TRIAL]"
ARMS = ["Standard", "Modified", "Skipping", "Cmax"]


def dump(name, rows):
    with open(D / (name + ".csv"), "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=(*rows[0].keys(), "evidence"))
        writer.writeheader()
        for row in rows:
            writer.writerow(dict(row, evidence=TRIAL))


def get():
    TMP.mkdir(exist_ok=True)
    pmc = "https://pmc-oa-opendata.s3.amazonaws.com/"
    fda = "https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761248Orig1s000"
    urls = {
        "StatR.pdf": fda + "StatR.pdf",
        "ClinPharmR.pdf": fda + "ClinPharmR.pdf",
        "trial.json": "https://clinicaltrials.gov/api/v2/studies/NCT05738486",
        "Sims.json": "https://www.ebi.ac.uk/europepmc/webservices/rest/search?query=EXT_ID:37459141%20AND%20SRC:MED&format=json&resultType=core",
        "pk.docx": pmc + "PMC13845715.1/ALZ-22-e72066-s002.docx",
    }
    for pmid in ["12413699", "11963282", "12687091", "13845715", "13830904"]:
        stem = "PMC" + pmid
        for ext in ["xml"] if pmid == "12687091" else ["xml", "pdf"]:
            urls[stem + "." + ext] = pmc + stem + ".1/" + stem + ".1." + ext
    for pmid, f in [
        ("11963282", "ALZ-21-e70062-s002.pdf"),
        ("12687091", "jamaneurol-e253869-g002.jpg"),
        ("12687091", "jamaneurol-e253869-g003.jpg"),
    ]:
        urls[f] = pmc + "PMC" + pmid + ".1/" + f
    rows = []
    for name, url in urls.items():
        dest = TMP / name
        if not dest.exists():
            subprocess.run(["curl", "-fsSL", url, "-o", str(dest)], check=True)
        rows.append(dict(file=name, url=url, sha256=hashlib.sha256(dest.read_bytes()).hexdigest()))
    manifest = D / "sources.csv"
    if manifest.exists():
        with manifest.open() as f:
            old = {r["file"]: r["sha256"] for r in csv.DictReader(f)}
        for entry in rows:
            key = entry["file"]
            if key in old and old[key] != entry["sha256"]:
                raise RuntimeError(
                    f"Different source version for {key}. Inspect before replacing frozen extraction."
                )
    dump("sources", rows)
    abstract = json.loads((TMP / "Sims.json").read_text())["resultList"]["result"][0][
        "abstractText"
    ]
    assert "-0.7 [95% CI, -0.95 to -0.45]" in abstract
    assert "2.92 [95% CI, 1.51-4.33]" in abstract


def registry():
    s = json.loads((TMP / "trial.json").read_text())
    rows = [
        dict(
            updated=s["protocolSection"]["statusModule"]["lastUpdatePostDateStruct"]["date"],
            title=x["title"],
            time=x["timeFrame"],
            status=x.get("reportingStatus"),
        )
        for x in s["resultsSection"]["outcomeMeasuresModule"]["outcomeMeasures"]
    ]
    dump("outcomes", rows)


def measures():
    nodes = ET.parse(TMP / "PMC12413699.xml").findall(".//tr")
    rows = [["".join(c.itertext()).strip().replace("−", "-") for c in r] for r in nodes]
    q = next(i for i, r in enumerate(rows) if r[0].startswith("Amyloid adjusted mean"))
    data = []
    for j, k in enumerate(["cl", "ptau", "gfap"]):
        for i in range(3):
            x = rows[q + 4 * j + i + 1]
            for arm, v in zip(ARMS, x[1:]):
                m, se = map(float, re.findall(r"-?[0-9.]+", v))
                data.append(
                    dict(
                        arm=arm,
                        week=int(x[0].split()[0]),
                        outcome=k,
                        mean=m,
                        se=se,
                        table="Wang 76 Table 2",
                    )
                )
    dump("table2", data)
    data = []
    for f, pg, nodes, times in [
        ("PMC12413699.pdf", 3, [170, 120, 145, 95], [4, 8, 12, 24, 36, 52, 64, 76]),
        ("ALZ-21-e70062-s002.pdf", 24, [60, 26, 43, 9], [4, 8, 12, 24]),
    ]:
        doc = pdf.open(TMP / f)
        x = doc[pg].get_drawings()
        y0, yt, step = (
            (x[94]["rect"].y0, x[87]["rect"].y0, 0.3)
            if pg == 3
            else (x[0]["rect"].y0, x[1]["rect"].y0, 0.2)
        )
        for arm, n in zip(ARMS, nodes):
            y = [k[-1].y for k in x[n]["items"]][-len(times) :]
            for i, (w, mean) in enumerate(zip(times, y)):
                if pg == 3:
                    rect = x[n + 1 + 3 * i]["rect"]
                    low, high = rect.y0, rect.y1
                else:
                    low, high = x[n + 1 + 4 * i]["rect"].y0, x[n + 2 + 4 * i]["rect"].y1
                assert abs((low + high) / 2 - mean) < 0.015
                data.append(
                    dict(
                        arm=arm,
                        week=w,
                        lock="final" if pg == 3 else "interim",
                        path=n,
                        y=round(mean, 5),
                        ylo=round(low, 5),
                        yhi=round(high, 5),
                        zero=round(y0, 5),
                        end=round(yt, 5),
                        unit=step,
                    )
                )
    dump("vectors", data)


def deciles():
    # Calibrated centers of orange components. Merge small fragments where the regression line cuts a symbol.
    images = []
    for j in [2, 3]:
        x = np.asarray(Image.open(TMP / ("jamaneurol-e253869-g00" + str(j) + ".jpg"))).astype(float)
        assert x.shape[1] == 3892
        r, g, b = x[:, :, :3].transpose(2, 0, 1)
        images.append((r > 160) & (r > 1.6 * g) & (g < 110) & (b < 70))
    ys = [
        [315, 374, 544, 351, 638, 944, 827, 581, 873, 1082],
        [541, 424, 507, 578, 722, 845, 927, 744, 923, 1115],
        [432, 411, 437, 551, 837, 955, 1036, 1066, 997, 1063],
    ]
    centers = [284, 399, 477, 602, 780, 938, 1076, 1201, 1358, 1583]
    table = ET.parse(TMP / "PMC12687091.xml").findall(".//tr")[3:13]
    data = []
    for idx, rx in enumerate(table):
        vals = ["".join(c.itertext()).split()[0] for c in rx]
        assert int(vals[0]) == idx + 1
        row = dict(decile=idx + 1, n=vals[1], treated=vals[8], cl0=vals[7], drop=vals[9])
        for k, ext in enumerate(["iadrs", "cdr", "ptau"]):
            xc, yc = centers[idx] + [0, 2000, 75][k], ys[k][idx]
            yy, xx = np.nonzero(images[int(k == 2)][yc - 50 : yc + 51, xc - 50 : xc + 51])
            assert len(xx) > 100
            row[ext + "_x"] = round(xx.mean() + xc - 50, 3)
            row[ext + "_y"] = round(yy.mean() + yc - 50, 3)
        data.append(row)
    dump("decile_pixels", data)


if __name__ == "__main__":
    get()
    registry()
    measures()
    deciles()
