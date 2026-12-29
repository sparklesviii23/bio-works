"""Optional online checks of original data. Requires PyMuPDF for Wu Figure 4."""

import csv
import hashlib
import importlib.util
import tempfile
from pathlib import Path
from urllib.request import urlopen

import pymupdf

BASE = Path(__file__).resolve().parent


def module(name, source):
    spec = importlib.util.spec_from_file_location(name, BASE / source)
    obj = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(obj)
    return obj


def get(url):
    with urlopen(url, timeout=60) as response:
        return response.read()


def verify():
    micro = module("micro", "../microglia/reanalyze.py")
    files = [
        r
        for r in micro.read("manifest.csv")
        if r["workbook"] in ["2E-F", "2G-H", "2J-K"]
    ]
    micro.BASE = BASE
    books = micro.download_group(files)
    assert len(books) == 3
    for name, blob in books.items():
        assert blob == (BASE / "data" / (name + ".xlsx")).read_bytes()
    print("Three Rueda-Carrasco source workbooks match.")
    with (BASE.parent / "data/manifest.csv").open() as f:
        (record,) = [
            r for r in csv.DictReader(f) if r["file"] == "Fig5Data_PsVue_changes.csv"
        ]
    assert get(record["url"]) == (BASE.parent / "data" / record["file"]).read_bytes()
    print("Gobbo probe data match.")
    dev = module("dev", "development/ps_development.py")
    for f in dev.FILES:
        if not f.endswith(".pdf"):
            assert dev.checked(f) == dev.checked(f, fetch=True)
    print("Scott-Hewitt workbooks match.")
    wu = get("https://www.thno.org/v16p1238.pdf")
    assert (
        hashlib.sha256(wu).hexdigest()
        == "3e387f750ca491b8b68f5361f157cc8ace898f120bed10d7f754102644c606af"
    )
    with pymupdf.open(stream=wu, filetype="pdf") as pdf:
        assert pdf[6].get_images()[0][0] == 23
        assert (
            pdf.extract_image(23)["image"] == (BASE / "data/wu_fig4.jpg").read_bytes()
        )
    print("Wu embedded figure matches.")
    shi = module("shi", "injury/injury.py")
    with tempfile.TemporaryDirectory(dir=BASE / ".work") as tmp:
        f = Path(tmp) / "source.xlsx"
        f.write_bytes(
            get(
                "https://pmc-oa-opendata.s3.amazonaws.com/PMC8626497.1/41467_2021_27248_MOESM4_ESM.xlsx"
            )
        )
        assert hashlib.sha256(f.read_bytes()).hexdigest() == shi.DIGEST
        a = shi.extract(f)
        original = (shi.HERE / "observations.csv").read_bytes()
        shi.HERE = Path(tmp)
        shi.save("observations.csv", a, shi.OBS)
        assert original == (shi.HERE / "observations.csv").read_bytes()
    print("Shi cell extraction matches.")


if __name__ == "__main__":
    verify()
