"""[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] Independent reported EC categories in Wälchli et al., Nature 2024."""

import csv
import hashlib
import io
import urllib.request
import zipfile

from markers import DATA, OBS, ROOT, TARGETS

WSRC = "https://pmc-oa-opendata.s3.amazonaws.com/PMC11324530.1/41586_2024_7493_MOESM6_ESM.zip"


def table():
    import openpyxl

    f = ROOT / "tmp" / "w.zip"
    if not f.exists():
        f.parent.mkdir(exist_ok=True)
        f.write_bytes(urllib.request.urlopen(WSRC, timeout=180).read())
    sha = hashlib.sha256(f.read_bytes()).hexdigest()
    if (DATA / "walchli.csv").exists():
        with (DATA / "walchli.csv").open() as h:
            assert {r["sha256"] for r in csv.DictReader(h)} == {sha}, (
                "Wälchli source archive changed"
            )
    with zipfile.ZipFile(f) as z:
        wb = openpyxl.load_workbook(
            io.BytesIO(z.read("Supplementary Table 19.xlsx")), read_only=True, data_only=True
        )
        out = []
        for j, row in enumerate(wb.active.values, 1):
            if j == 1:
                assert row[0] == "feature" and row[8] == "pct_in"
            if row[0] in TARGETS and row[1] in (
                "Arteriole",
                "Artery",
                "Large artery",
                "Capillary",
                "Venule",
                "Vein",
                "Large vein",
            ):
                out.append(
                    dict(
                        label=OBS,
                        table=19,
                        row=j,
                        gene=row[0],
                        group=row[1],
                        avgExpr=row[2],
                        logFC=row[3],
                        auc=row[5],
                        pct_in=row[8],
                        pct_out=row[9],
                        sha256=sha,
                        source=WSRC,
                    )
                )
        with (DATA / "walchli.csv").open("w", newline="") as h:
            w = csv.DictWriter(h, fieldnames=out[0].keys())
            w.writeheader()
            w.writerows(out)


if __name__ == "__main__":
    table()
