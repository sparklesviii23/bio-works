"""Integration tests for inference, falsification and the offline artifacts."""

import re
import numpy as np
import pandas as pd
from scipy.integrate import solve_ivp
from physiology import ROOT, OUT, run
from study import ps, need
from bridges import r0
from verify_inputs import verify


def df(name):
    return pd.read_csv(OUT / (name + ".csv"))


def test_sources_and_coverage():
    verify()
    m = pd.read_csv(ROOT / "structure/results/variants.csv")
    g = pd.read_csv(ROOT / "variants/results/catalog.csv")
    assert set(m.key) == set(g.key) and len(m) == 330
    assert m.interface_A.isna().all()
    assert m.plddt.lt(70).sum() == 102 and m.plddt.lt(50).sum() == 73


def test_screen():
    x = df("synaptosomes").set_index("gene_name")
    assert x.loc["Ano3", "logFC"] > x.loc["Kcnt1", "logFC"] > 0 > x.loc["Ano6", "logFC"]
    assert np.allclose(x.dropna(subset=["FDR"]).FDR, x.dropna(subset=["FDR"]).own_q, rtol=0.0002)
    assert "KCNT1" not in set(df("screen").gene)
    assert 0.54 < df("synapse").query("gene=='ANO3'").relative.mean() < 0.58


def test_forms():
    b = df("form_bounds").query("target=='primary'").set_index("relative_error")
    assert b.loc[0.2, "worst_case_1_3"] > 1 > b.loc[0.25, "worst_case_1_3"]
    assert np.isclose(b.loc[0, "per_surface_1_3"], 2.410831506)
    z = df("isoform_requirements").query("form==1").set_index("model")
    assert z.loc["M2", "equal_sensor_prediction"] < 11
    assert np.isclose(z.loc["M3", "equal_sensor_prediction"], 23.5)


def test_active_and_delayed():
    assert df("mouse_activity").n.sum() == 2524
    z = df("ps_active").query("ps=='positive'")
    assert (z.active.sum(), z.n.sum()) == (97, 157)
    q = df("mask_contrasts").query("feature=='mean' and h==48").iloc[0]
    assert np.isclose(q.adjusted, 15.08641661) and q.low > 0 and q.sign_p == 0.25
    d = df("delayed")
    assert np.allclose(d.predicted_heldout, (3 * q.adjusted - d.observed) / 2)


def test_reference_and_negative_controls():
    r = df("reference").drop(columns="evidence").iloc[0].to_dict()
    e = run([r, dict(r, a=0), dict(r, block=1)], end=90)[0]
    assert np.allclose(e.clamp, [68.78, 24.36, 0])
    c = df("challenges").set_index("case")
    for s, k in [("WT", "sham"), ("loss", "parallel_effector")]:
        assert np.allclose(
            c.loc[s, "clamp":"ps"].astype(float), c.loc[k, "clamp":"ps"].astype(float)
        )
    assert c.loc["opposed", "ps"] > c.loc["WT", "ps"] > c.loc["loss", "ps"]
    assert c.loc["loss", "width"] < 5.3 and c.loc["activation_compensation", "width"] > 6


def test_numerics():
    a = df("convergence")
    b = a.query("dt==.025").reset_index(drop=True)
    c = a.query("dt==.00625").reset_index(drop=True)
    for k, tol in [("rate", 1e-8), ("occ", 0.001), ("width", 0.002), ("threshold", 0.45)]:
        assert np.abs(b[k] - c[k]).max() < tol
    tr = np.load(OUT / "traces.npz")["state"]
    assert tr.shape == (2400, 72, 6)
    assert np.isfinite(tr).all() and tr[:, :, 2:].min() >= 0 and tr[:, :, 3].max() <= 1


def test_leaflet_dynamics():
    for k, h in [(0.1, 4), (0.05, 16), (0, 1), (0.4, 2)]:
        t = np.linspace(0, 60, 55)
        sol = solve_ivp(
            lambda t, x: k * (1 - 2 * x) - np.log(2) * x / h,
            (0, 60),
            [0.0],
            rtol=1e-10,
            atol=1e-11,
            t_eval=t,
        )
        assert np.allclose(ps(k, h, t), sol.y[0], atol=1e-9)
        assert np.all((sol.y[0] >= 0) & (sol.y[0] <= 0.5))
    assert np.isclose(ps(0.12 * (1 - need(0.05, 0.12)), 4, 1000), 0.5 * ps(0.05, 4, 1000))


def test_direction_challenge():
    a = df("ensemble")
    assert len(a) == 348 and a.M3_valid.all() and a.M2_ratio.min() > 1
    assert df("calibration").accepted.sum() == 116
    assert (a.rate_ko > a.rate).sum() < len(a)
    assert df("withdrawal").ratio.min() > 1
    assert np.isclose(df("inverted").iloc[-1].M2_ratio, 0.5)


def test_factorial_observations_and_fits():
    a = df("signatures")
    x = a[a.block == 1].set_index("model")
    assert np.allclose(x.current_interaction, [0, 44.42, 44.42, 0])
    assert np.allclose(x.ps_ratio, [0.59457, 1, 0.36445, 0.67033], atol=1e-4)
    assert x.loc["M4", "delta_rate"] > 0
    assert df("model_comparison").lipid_fitted.sum() == 3
    k = df("counterfeit")
    assert np.allclose(k.ps, k.ps_flip_only, atol=2e-6)
    assert (k[k.a == 0].flip_1 > 3 * k[k.a == 0].direct_1).all()


def test_tau_and_uncertainty():
    assert np.isclose(r0(0), 0.8860553119) and np.isclose(r0(0.452175714), 1.094766744)
    assert r0(0, release=0.54) > 1 > r0(0.452175714, release=0.18)
    assert not df("clinical_limit").identifies_R0.any()
    z = df("design")
    assert np.allclose(z.correct + z.uncertain + z.wrong, 1)
    assert z.query("model=='M1' and donors==24").correct.min() < 0.1


def test_report_artefacts():
    s = (ROOT / "lab.html").read_text()
    assert "___DATA___" not in s and "default-src 'none'" in s
    assert not re.search(r"https?://|fetch\(|XMLHttpRequest|new WebSocket", s)
    for ext in ["png", "pdf"]:
        assert (
            len([p for p in (ROOT / "figures").glob("*." + ext) if p.stat().st_size > 10000]) == 4
        )


def test_persistent_sodium_and_sham():
    u = df("challenges").set_index("case")
    assert u.loc["persistent_loss", "ps"] > u.loc["persistent_control", "ps"]
    assert u.loc["no_drive_control", "rate"] == u.loc["no_drive_loss", "rate"] == 0
    assert u.loc["no_drive_loss", "ps"] < 0.005
