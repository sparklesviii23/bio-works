from pathlib import Path
from importlib.util import module_from_spec, spec_from_file_location
import numpy as np
import pandas as pd

spec = spec_from_file_location("vascular_analysis", Path(__file__).with_name("run.py"))
v = module_from_spec(spec)
spec.loader.exec_module(v)


def test_count_witnesses():
    for path in [v.OUT / "pulse.csv", v.OUT / "lag.csv"]:
        for _, r in pd.read_csv(path).iterrows():
            for kind in ["min", "max"]:
                d = np.fromstring(r["witness_" + kind], sep=" ")
                assert d.size == 14 and d.sum() == 157 and np.median(d) == 11.5
                assert d.min() >= 0 and d.max() <= 30
                assert 8.65 <= d.std(ddof=1) < 8.75
                assert ((d >= r.lag) & (d <= r.lag + r.days)).sum() == r["n_" + kind]


def test_recompute_sharp_and_shift():
    w = v.solve(7)
    assert (w["n_min"], w["n_max"]) == (3, 7)
    assert v.solve(7, 3)["n_min"] == 0
    assert v.solve(7, 31)["n_max"] == 0


def test_clocks_and_signs():
    s = v.grouped()
    assert len(s) == 49 and not s.aligned_to_ARIA.any()
    g = s[s.endpoint == "GFAP"]
    assert g[g.study == "CLARITY"].value.iloc[0] == -56
    assert g[g.study == "TB1_all"].value.iloc[0] == -0.04
    assert g[g.study == "TB4"].value.iloc[0] == -0.073
    a = g[g.study == "Trontinemab"].value.to_numpy()
    assert 18 < a[0] < 20 and a[1] < 0 and a[-1] == -27
    assert np.allclose(v.stratification().p, [0.055, 0.023, 0.014], atol=0.0005)


def test_pulse_negative_control():
    power = v.sensitivity(pd.read_csv(v.OUT / "pulse.csv"))
    assert np.allclose(power[power.shift_sd == 0].power_max, 0.05)
    assert (power.power_min <= power.power_max).all()
    assert np.isclose(
        power.loc[(power.days == 30) & (power.shift_sd == 1.0), "power_min"].iloc[0],
        0.962,
        atol=0.002,
    )
