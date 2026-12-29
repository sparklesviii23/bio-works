"""Offline regression and design checks for the contact reanalysis."""
import ast
import csv
import hashlib
import importlib.util
from pathlib import Path

import numpy as np
import pytest


ROOT = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("analyze_contact", ROOT / "analyze_contact.py")
model = importlib.util.module_from_spec(spec)
spec.loader.exec_module(model)


def test_pinned_sources():
    # Digest check without requiring the optional PDF/Excel extraction packages.
    code = ast.parse((ROOT / "extract_contact.py").read_text())
    refs = next(ast.literal_eval(s.value) for s in code.body if isinstance(s, ast.Assign)
                and isinstance(s.targets[0], ast.Name) and s.targets[0].id == "SOURCES")
    assert len(refs) == 6
    for _, name, digest in refs.values():
        assert hashlib.sha256((ROOT / "sources" / name).read_bytes()).hexdigest() == digest


def test_timeline_coverage_and_marker_ambiguity():
    rows, intervals = model.read("spines"), model.read("contacts")
    ends = {r["plot_row"]: int(r["bar_end_min"]) for r in rows}
    assert len(ends) == 31 and len(intervals) == 174
    assert {r["plot_row"] for r in intervals} == set(ends)
    for r in intervals:
        assert 0 <= float(r["start_min"]) < float(r["end_min"]) <= ends[r["plot_row"]]
    lost = {int(r["plot_row"]) for r in rows if r["loss_marker_min"]}
    new = {int(r["plot_row"]) for r in rows if r["gain_marker_min"]}
    assert lost == {4, 7, 10, 17, 19, 20, 25} and new == {10, 19, 20, 27}
    assert sum(bool(r["censored_min"]) for r in model.timing()) == 24
    by_window = [r for r in model.counts() if r["subset"] == "all"]
    assert [r["n_in_window"] for r in by_window] == [0, 1, 2, 4, 6]
    assert by_window[0]["median_min"] == pytest.approx(29.972)
    assert by_window[3]["n_gap_plus_1p5"] == 3


def test_in_vivo_graph_readings():
    r = model.next_day()[0]
    assert r["n_pairings"] == 120 and r["min_positive_mice_1px"] == 5
    assert r["mean_difference_pp"] == pytest.approx(27.63, abs=.01)
    assert r["min_difference_pp"] - r["one_px_difference_error_pp"] > 15.9
    assert [(r["n_marked"], r["n_absent"]) for r in model.two_days()] == [(2, 0), (3, 1)]


def test_pair_within_mouse_and_injury():
    rows = model.read("injury_contacts")
    assert len(rows) == len({(r["injury"], r["mouse"], r["fate"]) for r in rows}) == 119
    rows = [r for r in model.match_fates() if r["metric"] == "contacted_pct"]
    assert sorted(r["n_paired"] for r in rows) == [5, 13, 14, 14, 14, 15]
    assert all(r["positive"] == r["n_paired"] for r in rows)
    assert all(r["mean_difference"] > 78 for r in rows if r["injury"] == "Spine-PD")


def test_complete_depletion_design_and_randomization():
    rows = model.read("depletion")
    assert len(rows) == len({(r["injury"], r["mouse"], r["visit"]) for r in rows}) == 72
    assert len({r["mouse"] for r in rows}) == len({(r["mouse"], r["arm"]) for r in rows}) == 12
    assert all(abs(float(r["gain_pct"]) + float(r["loss_pct"]) - float(r["turnover_pct"])) < 1e-8
               for r in rows)
    estimates = model.depletion()
    assert len(estimates) == 12 and all(r["total"] == 924 for r in estimates)
    direct = {r["endpoint"]: r for r in estimates if r["injury"] == "Spine-PD"}
    assert direct["gain_pct"]["extreme"] == 2 and direct["loss_pct"]["extreme"] == 6
    assert direct["loss_pct"]["diff_change_pp"] == pytest.approx(-6.5582, abs=1e-4)
    assert direct["loss_pct"]["p_holm"] == pytest.approx(54 / 924)
    assert direct["loss_minus_gain"]["p_exact"] == pytest.approx(270 / 924)
    assert model.exact_test(np.zeros(4), np.array([True, True, False, False])) == (6, 6)


def test_activity_control_and_pairs():
    a, b = [model.read("calcium_" + k) for k in ("duration", "scrambled")]
    for col in ("duration_s", "frequency_hz"):
        assert sorted(float(r[col]) for r in a) == sorted(float(r[col]) for r in b)
    assert [r["pearson"] for r in model.correlations()] == pytest.approx([.3031, -.09917], abs=5e-5)
    assert [(r["n_spines"], r["positive"]) for r in model.activity()] == [(68, 40), (58, 29), (58, 36)]
    np.testing.assert_array_equal(model.ranks(np.array([4, 2, 2])), [3, 1.5, 1.5])


def test_saved_results_match_recomputation():
    for name, records in model.tables().items():
        with (ROOT / "results" / (name + ".csv")).open(newline="", encoding="utf-8") as f:
            saved = list(csv.DictReader(f))
        for observed, expected in zip(saved, records, strict=True):
            assert observed.keys() == expected.keys()
            for field, value in expected.items():
                if isinstance(value, str):
                    assert observed[field] == value
                else:
                    assert float(observed[field]) == pytest.approx(value, abs=1e-9)
