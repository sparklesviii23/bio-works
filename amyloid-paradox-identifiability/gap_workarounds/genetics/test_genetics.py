"""Numerical, extraction and source checks for the genetics module."""

import hashlib
from pathlib import Path
import numpy as np
import pandas as pd
from scipy.stats import norm

HERE = Path(__file__).resolve().parent


def table(k):
    return pd.read_csv(HERE / "results" / (k + ".csv"))


def raw(k):
    return pd.read_csv(HERE / "data" / (k + ".csv.gz"))


def test_records():
    d = raw("eqtls")
    assert len(d.query("version=='v10' and kind=='singleTissueEqtl'")) == 378
    z = table("exposures")
    assert len(z) == 428 and z.exposure_se.notna().all()
    assert np.max(abs(z.exposure - z.dynamic_nes)) < 0.000005
    assert np.allclose(z.F, z.tStatistic**2, rtol=1e-5)
    assert np.max(abs(z.dynamic_p / z.p_x - 1)) < 0.0001
    assert raw("samples").set_index("phenocode").loc["G6_ALZHEIMER", "num_cases"] == 13964
    assert np.all(z.n == z.hetCount + z.homoRefCount + z.homoAltCount)


def test_primary_selects_before_outcome():
    z = table("primary")
    assert z.groupby("endpoint").size().eq(5).all()
    m = z.query("endpoint=='G6_ALZHEIMER'").set_index("gene")
    assert m.loc["ATP8A1", "rsid"] == "rs16855009" and pd.isna(m.loc["ATP8A1", "OR"])
    assert m.loc["ANO3", "rsid"] == "rs1015267"
    assert m.loc["ANO3", "exposure"] < 0 and m.loc["ANO3", "direction"] == -1
    assert m.loc["ATP11A", "direction"] == 1 and m.loc["ATP11A", "other_brain"] >= 1
    assert m.loc["ATP11C", "minor_carriers"] == 3
    an = z.query("gene=='ANO3' and endpoint=='Bellenguez'").iloc[0]
    assert np.isclose(an.beta_y, -0.0232) and np.isclose(an.se_y, 0.0087)
    assert np.isclose(an.OR, np.exp(an.beta_y / abs(an.exposure)))
    assert an.q < 0.05 < an.q_two < an.q_all
    assert an.fieller_lower < an.lower < an.upper < an.fieller_upper
    assert m.loc["ANO3", "power90"] < 0.2
    assert np.isclose(
        norm.cdf(-norm.ppf(0.975) - np.log(an.mde80) / an.se)
        + norm.sf(norm.ppf(0.975) - np.log(an.mde80) / an.se),
        0.8,
    )


def test_controls_and_aligned_alleles():
    z = table("positive_and_acd")
    u = z.query("endpoint=='G6_ALZHEIMER'").set_index("outcome_rsid")
    assert u.loc["rs429358", "OR"] > 2 and u.loc["rs7412", "OR"] < 1
    b = z.query("outcome_rsid=='rs7118826' and endpoint=='Bellenguez'").iloc[0]
    assert b.alt == "G" and b["align"] == "REF" and b.beta_y == 0.0226
    n = table("null_stress").set_index("gene").loc["ANO3"]
    assert 0.04 < n.lead_false < 0.06 and n.best_false > 0.6
    assert len(table("crossbrain")) == 36


def test_ld_egger_and_variants():
    z = table("ivw")
    assert (z.max_abs_r**2 <= z.r2_lt).all()
    assert z.query("r2_lt<.02").intercept.isna().all()
    assert z.query("r2_lt>.02 and k>=3").intercept.notna().all()
    b = z.query("gene=='ANO3' and k==2").iloc[0]
    assert b.loo_low < 1 < b.loo_high and b.Qp < 0.01
    ld = raw("ld")
    r = ld[(ld.left == "chr11_26339669_G_A_b38") & (ld.right == "chr11_26344732_G_A_b38")].iloc[0]
    assert abs(r.r2 - 0.7911) < 1e-6
    v = table("coding")
    assert v.q.min() > 0.05 and v.canonical.eq(1).all()
    k = v.query("rs=='rs199739001'").iloc[0]
    assert k.aa == "I/V" and k.position == 605 and k.rare


def test_local():
    z = table("coloc")
    assert np.allclose(
        z[["neither", "expression_only", "outcome_only", "distinct", "same"]].sum(axis=1), 1
    )
    assert len(z) == 108 and z.shared.min() > 40
    assert z.top_qtl.eq("rs1015267").all()
    assert z.same.between(0, 1).all()


def test_plan_and_sources():
    assert (
        hashlib.sha256((HERE / "PLAN.md").read_bytes()).hexdigest()
        == (HERE / "PLAN.sha256").read_text().split()[0]
    )
    z = pd.read_csv(HERE / "data/sources.csv")
    assert z.key.is_unique and z.sha256.str.len().eq(64).all() and (z.bytes > 0).all()
    assert z.loc[z.key == "bellfull", "bytes"].item() == 755201909
