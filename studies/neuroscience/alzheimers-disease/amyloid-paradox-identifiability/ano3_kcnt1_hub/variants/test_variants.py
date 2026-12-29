"""Checks on identities, protein variants, control samples and image calibration."""

from pathlib import Path
import csv, importlib.util
import numpy as np

root = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("variants_runner", root / "run.py")
v = importlib.util.module_from_spec(spec)
spec.loader.exec_module(v)


def result(name):
    with (v.O / (name + ".csv")).open() as fp:
        return list(csv.DictReader(fp))


def test_snapshot():
    v.validate()
    assert len(v.clinvar()) == len(result("clinvar")) == 776
    assert len(v.read("pmid_scan.csv")) == 131
    assert len(v.read("figure_sources.csv")) == 8


def test_sequence():
    seq = v.accession()["sequence"]["value"]
    assert len(seq) == 981
    rows = result("catalog")
    assert len(rows) == len(set(r["key"] for r in rows)) == 330
    for r in rows:
        assert (
            seq[int(r["position"]) - 1] == r["ref"]
            and r["key"] == r["ref"] + r["position"] + r["alt"]
        )
    assert sum(r["change"] == "missense" for r in rows) == 306
    assert sum(r["P_LP"] == "1" for r in rows) == 12
    assert sum(r["reported"] == "1" for r in rows) == 64


def test_clinvar_specificity():
    rows = result("clinvar")
    assert sum(bool(r["key"]) for r in rows) == 295
    assert all(not r["key"] for r in rows if "MUC15" in r["title"])
    assert all("(ANO3)" in r["title"] for r in rows if r["key"])
    assert sum(r["key"] == "G567R" for r in rows) == 2
    assert sum(r["map"] == "alternative N terminus" for r in rows) == 6
    assert sum(r["grade"] in v.POSITIVE and bool(r["key"]) for r in rows) == 13


def test_constructs():
    p = {r["key"]: r for r in result("ps")}
    c = {r["key"] for r in result("catalog")}
    assert set(p) - c == {"mock", "WT"}
    assert set(p) & c == {"S116L", "S651N", "V561L", "A599D"}
    for r in v.read("ps_pixels.csv"):
        for name, base, span in [("basal", 611, 30), ("siANO6", 953, 80), ("control", 953, 80)]:
            assert (
                abs(float(p[r["key"]][name]) - (base - float(r[name + "_y"])) * span / 222) < 0.0001
            )
    assert min(float(p[k]["basal"]) for k in ["V561L", "S651N"]) > 20
    assert max(float(p[k]["basal"]) for k in ["WT", "S116L"]) < 5


def test_paired_assay_ranks():
    r = result("paired_ranks")
    assert len(r) == 8
    assert min(float(row["permutation_p"]) for row in r) > 0.08
    assert (
        float(
            next(row for row in r if row["feature"] == "SOCE_nM" and row["response"] == "basal_ps")[
                "rho"
            ]
        )
        < -0.94
    )
    assert all(
        np.isclose(
            float(row["permutation_p"]) * 24, round(float(row["permutation_p"]) * 24), atol=0.00002
        )
        for row in r
    )


def test_current_axes():
    r = result("summary_check")[0]
    assert float(r["lower_if_others_nonnegative_2px"]) > float(r["bar"]) + 30
    c = result("currents")
    assert all(r["v"] != "WT" for r in c if r["figure"] == "4B")
    assert all(r["units"] == "nA" for r in c if r["figure"] == "4B")
    assert all(r["units"] == "pA_per_pF" for r in c if r["figure"] == "3C")
