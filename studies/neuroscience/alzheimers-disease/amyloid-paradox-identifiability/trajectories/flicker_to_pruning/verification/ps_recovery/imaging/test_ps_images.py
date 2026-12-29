"""Offline checks for source alignment, channel order, and temporal analyses."""
from collections import Counter
import csv
import importlib.util
from pathlib import Path

import numpy as np
import pytest


ROOT = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("ps_images", ROOT / "ps_images.py")
ps = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ps)


def read(path):
    with (ROOT / path).open(newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


@pytest.fixture(scope="module")
def outputs():
    return ps.tables()


def test_archive_coverage_and_dimensions():
    supplements = read("data/supplements.csv")
    members = read("data/members.csv")
    assert len(supplements) == 19 and len(members) == 101
    counts = Counter(r["archive"] for r in members)
    assert all(counts[Path(r["url"]).name] == int(r["members"] or 0) for r in supplements)
    assert len([r for r in members if r["member"].endswith(".avi")]) == 6
    for r in members:
        if "/2I/" in r["member"] or "/2D/" in r["member"]:
            assert r["imagej_images"] == r["imagej_channels"] == "2"
        if "/1F/" in r["member"]:
            expected = "ff00ff 00ff00" if "control" in r["member"] else "00ff00 ff00ff"
            assert r["lut_rgb_hex"] == expected


def test_inputs_and_movie_pixels():
    with np.load(ROOT / "data/images.npz", allow_pickle=False) as d:
        assert d["sums"].shape == (3,601,182,3)
        assert d["challenge"].shape == d["control"].shape == (4,2,147,107)
        assert d["centers"].shape == (182,2)
        assert np.array_equal(d["counts"], [13,29,49])
        assert len(set(d["marked"])) == 5
        x,y = d["centers"].T
        yy, xx = np.indices((9,9))-4
        for radius in (2,3,4):
            keep = xx**2 + yy**2 <= radius**2
            for name, pos in [("first",0),("last",-1)]:
                raw = d[name][y[:,None]+yy[keep], x[:,None]+xx[keep]].sum(axis=1)
                np.testing.assert_array_equal(raw,d["sums"][radius-2,pos])


def test_alignment_both_endpoints(outputs):
    for r in outputs["alignment"]:
        if (r["raw"], r["movie"]) in [("ps","magenta"),("gfp","green")]:
            assert r["best_dx"] == r["best_dy"] == 0
            assert r["zero_shift"] > .74 and r["best_shift_ge_10px"] < .43
        else:
            assert r["zero_shift"] < .25


def test_motion_and_locality_controls(outputs):
    marked = [r for r in outputs["movie_regions"] if r["marked"] and r["radius"] == 3]
    assert [r["seconds_50"] for r in marked] == [16,30,14,18,32]
    main = [r for r in outputs["movie_contrasts"] if r["metric"] == "seconds_50"
            and r["subset"] == "brightness_matched"]
    assert [r["n_high"] for r in main] == [30,35,34]
    assert main[1]["difference"] == pytest.approx(13.7142857)
    shifts = outputs["ps_shifts"]
    assert shifts[4]["difference"] > 15
    assert max(abs(r["difference"]) for i,r in enumerate(shifts) if i!=4) < 6


def test_structure_tracks_and_tolerance(outputs):
    rows = [r for r in outputs["homer_sensitivity"] if r["field"] == "challenge"
            and r["ps_cut"] == 95 and r["group"] == "bright"]
    assert [r["n"] for r in rows] == [2,4,7]
    assert [r["homer_bright_both_followups"] for r in rows] == [2,3,7]
    assert rows[-1]["ps_bright_final"] == 5
    peaks = {(r["id"],r["file_min"]):r["ps_peak"] for r in outputs["homer_tracking"]
             if r["tolerance"] == 2 and r["field"] == "challenge"}
    assert len(peaks) == 37*4


def test_outputs_reproduce(outputs):
    for key, records in outputs.items():
        saved = read(f"results/{key}.csv")
        for a,b in zip(saved,records,strict=True):
            assert a.keys() == b.keys()
            for field, value in b.items():
                if isinstance(value,str):
                    assert a[field] == value
                else:
                    assert float(a[field]) == pytest.approx(value, abs=1e-8)
