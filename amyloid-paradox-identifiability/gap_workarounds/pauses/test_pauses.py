"""Regression and adversarial checks on the frozen trial aggregate compendium."""

from pathlib import Path
from importlib.util import module_from_spec, spec_from_file_location
import numpy as np
from scipy.stats import norm

spec = spec_from_file_location("pause_analysis", Path(__file__).with_name("run.py"))
pauses = module_from_spec(spec)
spec.loader.exec_module(pauses)
obs = pauses.build()
idx = obs.set_index(["study", "endpoint", "visit"]).sort_index()


def test_study_scope_and_precision():
    assert len(obs) == 217 and idx.index.is_unique
    assert set(obs.family) == {"study201", "donanemab", "bace", "clarity"}
    assert np.isfinite(obs.gap).all() and (obs.se > 0).all()
    assert set(obs.evidence) == {pauses.TRIAL}
    interval = obs.dropna(subset=["lo", "hi"])
    assert interval.gap.between(interval.lo, interval.hi).all()
    assert np.allclose(
        interval.se, (interval.hi - interval.lo) / (2 * norm.ppf((1 + interval.confidence) / 2))
    )
    assert np.allclose(obs.loc[obs.source.isin(["APECS T2", "EPOCH T2"]), "confidence"], 0.9751)
    assert set(obs.source.str.split().str[0]) <= set(pauses.read("sources").source)


def test_arm_signs_except_rounding():
    x = obs.dropna(subset=["placebo", "treated"])
    direction = np.where(x.endpoint.isin(["RBANS", "PACC", "APCC", "Ab42/40"]), 1, -1)
    tol = np.where(x.study == "TB1_all", 0.0101, 0.00101)
    assert (abs(x.gap - direction * (x.treated - x.placebo)) <= tol).all()


def test_biomarker_schedule_no_synthetic_week_13():
    q = obs[obs.study == "CLARITY"]
    assert set(q[q.week == 13].endpoint) == {"CDR-SB", "ADAS-Cog14"}
    assert set(q[q.endpoint == "p-tau181"].week) == {27, 53, 77}
    assert set(q[q.endpoint == "CSF_p-tau181"].week) == {53, 77}
    assert idx.loc[("CLARITY", "Ab42/40", "W27"), "gap"] == 0.004
    assert idx.loc[("CLARITY", "GFAP", "W27"), "method"] == "digitized"
    assert idx.loc[("CLARITY", "p-tau181", "W27"), "gap"] == 0.448


def test_missingness_and_restart():
    assert idx.loc[("S201", "PET", "M18"), "n_treated"] == 10
    assert idx.loc[("S201_bio", "PET", "M18"), "n_treated"] == 13
    assert idx.loc[("S201_adj", "CDR-SB", "R18"), "n_treated"] == 24
    assert idx.loc[("S201_bio", "p-tau181", "R12"), "gap"] < 0
    assert idx.loc[("S201", "p-tau181", "OLE"), "gap"] > idx.loc[("S201", "p-tau181", "M18"), "gap"]
    assert (
        idx.loc[("S201", "p-tau181", "OLE"), "treated"]
        > idx.loc[("S201", "p-tau181", "M18"), "treated"]
    )


def test_early_stop_and_external_cohorts():
    q = pauses.read("donanemab")
    assert np.allclose(q.t - q.c, q.tvc, atol=0.00011)
    assert idx.loc[("TB1_stop", "p-tau217", "W76"), "gap"] == 0.143
    assert idx.loc[("TB1_stop", "p-tau217", "W76"), "month"] == 12
    assert idx.loc[("TB1_stop_noE", "p-tau217", "W76"), "gap"] == 0.1406
    assert idx.loc[("TB1_all", "GFAP", "W12"), "gap"] == 0.04
    assert set(obs[obs.study == "TB2_early"].comparison) == {"weighted ADNI"}
    assert set(obs[obs.study == "TB1_all"].week) == {12, 24, 36, 52, 64, 76}


def test_distinguish_within_arm_from_washout_contrast():
    paired = idx.loc[("GENERATION", "RBANS", "paired")]
    assert np.isclose(paired.gap, 2.3)
    assert np.isclose(paired.se**2, 8.6**2 / 364 + 8.2**2 / 241)
    assert idx.loc[("EARLY_hi", "PACC", "paired"), "comparison"] == "within treated"
    assert set(obs[obs.study.str.startswith(("APECS", "EPOCH"))].phase) == {"on"}


def test_fieller_inversion_and_sham():
    d = pauses.retention(obs)
    q = d[(d.endpoint == "CDR-SB") & (d.visit == "F90") & (d.rho == 0.5)].iloc[0]
    assert np.isclose(q.ratio, 0.83 / 0.86)
    assert q.lower > 0 > q.lower_if_SE_up_10pct
    assert np.all(d[d.unit == "points"].p_bonf_6 > 0.05)
    for r in d.itertuples():
        x = idx.loc[("S201", r.endpoint, "M18")]
        y = idx.loc[("S201", r.endpoint, r.visit)]
        for t in (r.ratio_lower, r.ratio_upper):
            v = x.se**2 * t * t - 2 * r.rho * x.se * y.se * t + y.se**2
            assert np.isclose((y.gap - t * x.gap) ** 2, norm.ppf(0.975) ** 2 * v)
