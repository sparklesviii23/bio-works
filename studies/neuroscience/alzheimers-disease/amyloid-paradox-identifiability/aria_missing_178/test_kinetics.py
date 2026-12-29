"""[IN-SILICO SIMULATION] Algebra, source linkage and out-of-sample safeguards."""

import csv

import numpy as np
import pytest

import challenges as ch
import kinetics as k


def get(f):
    with (k.OUT / (f + ".csv")).open() as io:
        return list(csv.DictReader(io))


def test_trial_partitions():
    assert k.N.sum() == 842
    assert k.Y.sum(axis=0).tolist() == [156, 162, 163]
    assert k.ARMS == [r["arm"] for r in k.PROTOCOL]
    np.testing.assert_allclose(k.W.sum(1), k.N)
    assert (k.COUNTS >= 0).all()
    np.testing.assert_array_equal(k.COUNTS.sum(1), k.N)
    assert [int(r["e76"]) - sum(int(r["e" + str(g)]) for g in range(3)) for r in k.TB] == [
        0,
        0,
        2,
        0,
    ]


def test_nominal_schedule_equality():
    assert len(set(map(tuple, k.U[:, :6]))) == 4
    for end, mass in [(12, 1.5), (16, 2.5), (24, 4.5), (76, 17.5)]:
        np.testing.assert_allclose(k.U[:, k.T < end].sum(1), mass)


def test_scan_operator_is_causal_and_conservative():
    for s in ["pooled", "tb6"]:
        mat = k.observe(s)
        assert np.all(mat >= 0) and mat.sum(axis=1).max() <= 1
        assert np.tril(mat, -1).sum() == 0
        np.testing.assert_allclose(k.observe(s, prompt=1, stop=False), np.eye(len(k.T)))
        assert (k.observe(s, prompt=0, week4=0)[:, :5] == 0).all()
    assert k.observe("tb6", prompt=0)[26:, :].sum() == 0


@pytest.mark.parametrize("model", k.DEFAULT)
def test_primary_models(model):
    q, r = k.DEFAULT[model]
    param, x = k.clocks(model, q, r)
    assert np.all(np.diff(x, axis=1) >= -1e-12)
    assert x[0, -1] == pytest.approx(1)
    np.testing.assert_allclose(k.cell_risk(x[0, -1]) * k.C, k.K)
    if model == "M4":
        assert k.C @ k.cell_risk(x[0, 5]) == pytest.approx(70.42322456)
    else:
        assert k.C @ k.cell_risk(x[0, 5]) == pytest.approx(259)
    if model == "M4x":
        assert param == pytest.approx(0.134390693)
    assert k.deviance(k.stat(x[1:][:, [11, 25, 37]]), slice(None)) >= 0


def test_multinomial_saturated_deviance():
    assert abs(k.deviance(k.Y / k.N[:, None], slice(None))) < 1e-9


def test_release_conservation_and_carry():
    for lam in (0.01, 0.5, 2):
        burden = k.hazard(k.U, "M3", lam, 1, 0.6)
        impulse = burden - 0.6 * np.c_[np.zeros(4), burden[:, :-1]]
        assert (impulse >= -1e-12).all()
        np.testing.assert_allclose(impulse.sum(1), 1 - np.exp(-lam * k.U.sum(1)))


def test_monotone_stationary_pulse_bound():
    rng = np.random.default_rng(411)
    low, mid, high, full = np.cumsum(rng.exponential(0.3, size=(4, 2000)), axis=0)
    for n in (6, 13, 19):
        standard = 3 * mid + (n - 3) * full
        other = low + mid + high + (n - 3) * full
        assert np.all(other >= standard * (n - 1) / n)
        assert np.all(-np.expm1(-other) >= (-np.expm1(-standard)) * (n - 1) / n)


def test_repeat_margins_and_conditional_laplace():
    d = k.read("recurrence")
    for r in d:
        g = k.G == r["copies"]
        assert k.K[g].sum() == int(r["first"])
        assert k.C[g].sum() == int(r["n"])
    assert ch.REC.sum() == 99 and ch.RET.sum() == 315
    assert sum(int(x["symptomatic_second"]) for x in d) == 14
    s = k.read("recurrence_symptoms")
    assert sum(int(t["symptomatic_second"]) + int(t["asymptomatic_second"]) for t in s) == 99
    np.testing.assert_allclose(ch.replay_risk(0, 1), k.K / k.C)
    for D in [0.01, 1, 60]:
        np.testing.assert_allclose(ch.replay_risk(D, 0), 0, atol=2e-15)
        assert (ch.replay_risk(D, 1) > k.K / k.C).all()
        assert np.all(np.diff(ch.selection_envelope(D, 0.3), axis=1) >= -1e-12)


def test_fixed_risk_selection_ceiling_and_repeat_fit():
    assert ch.selection_envelope(0, 1)[0, -1] == pytest.approx(0.15038401)
    d = get("return")
    for i in range(0, len(d), 3):
        assert ch.RET @ [float(r["calibrated"]) for r in d[i : i + 3]] == pytest.approx(99)


def test_mixed_model_contains_m1_and_m2():
    d1, f1 = k.clocks("M1")
    np.testing.assert_allclose(ch.hybrid_raw(d1, 0, 1, 0)[1], f1, atol=1e-10)
    _r2, f2 = k.clocks("M2", 1.5, 0.4)
    np.testing.assert_allclose(ch.hybrid_raw(0, 0, 1.5, 0.4)[1], f2, atol=1e-10)


def test_late_schedule_error_despite_pooled_fit():
    raw = get("model_grid")
    target = k.Y[1, 0] / k.N[1] - k.Y[0, 0] / k.N[0]
    row = min((r for r in raw if r["model"] == "M2"), key=lambda r: abs(float(r["rd24"]) - target))
    assert abs(float(row["rd24"]) - target) < 0.003
    assert abs(float(row["cmax24"]) - k.Y[3, 0] / k.N[3]) > 0.14
    assert len(get("surveillance_grid")) == 960


def test_held_arm_scores_reconstructed_from_predictions():
    for f in get("model_loo") + get("hybrid_loo"):
        a = k.ARMS.index(f["held"])
        p = k.Y / k.N[:, None]
        p[a, :] = [float(f["p" + w]) for w in ("24", "52", "76")]
        assert k.deviance(p, [a]) == pytest.approx(float(f["test_deviance"]))


def test_cooccurrence_bounds_and_labels():
    for t, b in zip(k.TB, get("cooccurrence")):
        assert int(b["concurrent_mri"]) <= int(b["both_any_time"])
        assert int(b["e_and_css_lower"]) <= int(b["e_and_css_upper"]) <= int(t["css76"])
        assert int(t["h76"]) - int(t["css76"]) >= int(b["both_any_time"]) - int(
            b["e_and_css_lower"]
        )
    for file in list(k.OUT.glob("*.csv")) + list((k.ROOT / "data").glob("*.csv")):
        with file.open() as f:
            for row in csv.DictReader(f):
                assert set(row.values()) & {k.SIM, k.BOUND, k.HUMAN}, file


def test_common_observation_profile():
    rows = get("shared_observation")
    assert [int(r["recorded_H"]) for r in rows[2:6:3]] == [129, 215]
    assert int(rows[-1]["recorded_H"]) == 303
    assert float(rows[-1]["expected_E_from_H"]) == pytest.approx(236)
    assert float(rows[2]["expected_E_from_H"]) < 100
