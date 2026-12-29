"""[OBSERVED HUMAN SINGLE-CELL/TISSUE] Independent public ROSMAP statistics from Supplementary Tables 8 and 9."""

import gzip
import io
import tarfile
import zipfile

import openpyxl
import pandas as pd

from fetch import DATA, GENES, get, ledger, save


def main():
    archive = get(
        "mathys.zip",
        "https://pmc-oa-opendata.s3.amazonaws.com/PMC11338834.1/41586_2024_7606_MOESM3_ESM.zip",
    )
    z = zipfile.ZipFile(archive)
    w = openpyxl.load_workbook(
        io.BytesIO(z.read(next(i for i in z.namelist() if "_8_" in i))), read_only=True
    )
    records = []
    for k, sheet in enumerate(w.worksheets):
        lines = iter(sheet.values)
        print(sheet.title, next(lines))
        n = 0
        for line in lines:
            if not line[0]:
                continue
            n += 1
            if line[0] in GENES + [
                "RELN",
                "DAB1",
                "HS6ST3",
                "XYLT1",
                "NDST3",
                "LRP8",
                "NRP1",
                "LRP1",
            ]:
                records.append(
                    dict(
                        population=["Exc", "Inh"][k],
                        sheet=sheet.title,
                        gene=line[0],
                        effect=line[1],
                        t=line[3],
                        raw_p=line[4],
                        source_adj=line[5],
                    )
                )
        print(n)
    save(pd.DataFrame(records), "mathys8")
    tables = []
    with z.open(next(i for i in z.namelist() if "_9_" in i)) as stream:
        t = tarfile.open(fileobj=stream, mode="r|gz")
        for f in t:
            if not f.name.endswith(".tsv.gz"):
                continue
            name = f.name.split("fullset.")[-1].split(".tsv")[0]
            if not name.startswith(("Inh", "Exc")):
                continue
            raw = io.BytesIO(gzip.decompress(t.extractfile(f).read()))
            if not raw.getvalue().strip():
                print("Empty member", name)
                continue
            data = pd.read_csv(raw, sep="\t")
            print(name, len(data), flush=True)
            keep = data.gene.isin(GENES)
            tables.append(data[keep].assign(group=name))
    save(pd.concat(tables, ignore_index=True), "mathys9")
    pd.DataFrame(ledger).to_csv(DATA / "rosmap_sources.csv", index=False)


if __name__ == "__main__":
    main()
