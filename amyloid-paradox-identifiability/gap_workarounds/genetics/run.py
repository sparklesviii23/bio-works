"""Frozen GTEx to FinnGen/Bellenguez two-sample analysis."""

from pathlib import Path
from coloc import study
import math
import numpy as np
import pandas as pd
from scipy.stats import norm, t, chi2, false_discovery_control
from scipy.optimize import brentq

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
OUT = ROOT / "results"
OUT.mkdir(exist_ok=True)
OBS = "[OBSERVED HUMAN GENETICS]"
BOUND = "[INFERRED PHYSICAL BOUND]"
SIM = "[IN-SILICO SIMULATION]"
GENES = "ANO3 ATP11A ATP11C ATP8A1 ANO6".split()
PRIMARY = "G6_ALZHEIMER"
OTHER = "Bellenguez"
KEYS = ["gene", "tissue", "version"]


def read(name):
    return pd.read_csv(DATA / (name + ".csv.gz"), low_memory=False)


def write(name, d, tag=BOUND):
    z = pd.DataFrame(d).copy()
    z["evidence"] = tag
    z.to_csv(OUT / (name + ".csv"), index=False, float_format="%.10g")
    return z


def bh(d, col="p"):
    # Missing slots stay missing after reserving them as p=1 for multiplicity.
    return pd.Series(false_discovery_control(d[col].fillna(1).to_numpy()), index=d.index).where(
        d[col].notna()
    )


def inputs():
    z = (
        read("eqtls")
        .query("kind=='singleTissueEqtl'")
        .rename(
            columns={
                "snpId": "rsid",
                "tissueSiteDetailId": "tissue",
                "nes": "exposure",
                "pValue": "p_x",
            }
        )
    )
    h = read("dynamic").rename(
        columns={
            "tissueSiteDetailId": "tissue",
            "nes": "dynamic_nes",
            "error": "exposure_se",
            "pValue": "dynamic_p",
        }
    )
    cols = ["gencodeId", "datasetId", "variantId", "tissue"]
    z = z.drop(columns=["maf"]).merge(
        h[
            cols
            + [
                "dynamic_nes",
                "dynamic_p",
                "exposure_se",
                "hetCount",
                "homoAltCount",
                "homoRefCount",
                "maf",
                "tStatistic",
                "pValueThreshold",
            ]
        ],
        on=cols,
        how="left",
        validate="one_to_one",
    )
    z["n"] = z.hetCount + z.homoAltCount + z.homoRefCount
    z["minor_carriers"] = z.hetCount + np.minimum(z.homoRefCount, z.homoAltCount)
    z["F"] = (z.dynamic_nes / z.exposure_se) ** 2
    z["direction"] = np.where(z.gene.isin(["ANO3", "ANO6"]), -1, 1)
    z["gx"] = z.direction * z.exposure
    z["gw_significant"] = z.p_x < 5e-8
    z[["chr", "pos", "ref", "alt", "build"]] = z.variantId.str.split("_", expand=True)
    z["chrom"] = z.chr.str.slice(3).replace("X", "23").astype(int)
    z["pos"] = z.pos.astype(int)
    z["snp"] = z.ref.str.fullmatch("[ACGT]") & z.alt.str.fullmatch("[ACGT]")
    z["palindrome"] = (z.ref + z.alt).isin(["AT", "TA", "CG", "GC"])
    z = z.sort_values(["p_x", "variantId", "tissue"]).reset_index(drop=True)
    z["within_lead"] = z.snp & ~z.where(z.snp).duplicated(KEYS)
    z["primary"] = z.snp & (z.version == "v10") & ~z.where(z.snp).duplicated(["version", "gene"])
    neigh = read("neighbors")
    multi = []
    for r in z.query("within_lead").itertuples():
        other = neigh[
            (neigh.variantId == r.variantId)
            & (neigh.datasetId == r.datasetId)
            & (neigh.geneSymbol != r.gene)
        ]
        other_brain = other[other.tissueSiteDetailId.str.startswith("Brain_")]
        multi.append(
            dict(
                variantId=r.variantId,
                datasetId=r.datasetId,
                other_genes=other.geneSymbol.nunique(),
                other_brain=other_brain.geneSymbol.nunique(),
                neighbors="|".join(sorted(other.geneSymbol.unique())),
            )
        )
    m = pd.DataFrame(multi).drop_duplicates()
    return z.merge(m, on=["variantId", "datasetId"], how="left", validate="many_to_one")


def outcomes():
    fg = read("finngen").rename(
        columns={
            "outcome": "endpoint",
            "sebeta": "se_y",
            "beta": "beta_y",
            "pval": "p_y",
            "rsids": "outcome_rsid",
        }
    )
    fg["align"] = "ALT"
    fg["n_y"] = fg.endpoint.map(read("samples").set_index("phenocode").num_cases)
    fg["ctrl_y"] = fg.endpoint.map(read("samples").set_index("phenocode").num_controls)
    b = read("bellenguez").rename(
        columns={
            "chromosome": "chrom",
            "base_pair_location": "pos",
            "p_value": "p_y",
            "standard_error": "se_y",
            "variant_id": "outcome_rsid",
            "n_cases": "n_y",
            "n_controls": "ctrl_y",
        }
    )
    b["endpoint"] = OTHER
    # Bellenguez reports effect on effect_allele. Coordinate and both alleles must match.
    b[["cc", "pp", "ref", "alt"]] = b.variant_alternate_id.str.split(":", expand=True)
    plus = (b.effect_allele == b.alt) & (b.other_allele == b.ref)
    minus = (b.effect_allele == b.ref) & (b.other_allele == b.alt)
    assert (plus | minus).all()
    b["align"] = np.where(plus, "ALT", "REF")
    b["beta_y"] = b.beta * np.where(plus, 1, -1)
    b["af_alt"] = np.where(plus, b.effect_allele_frequency, 1 - b.effect_allele_frequency)
    cols = "chrom pos ref alt endpoint outcome_rsid af_alt beta_y se_y p_y align n_y ctrl_y".split()
    y = pd.concat([fg[cols], b[cols]], ignore_index=True)
    assert not y.duplicated(["endpoint", "chrom", "pos", "ref", "alt"]).any()
    return y


def wald_pwr(d, sd):
    cut = norm.ppf(0.975)
    return norm.cdf(-cut - d / sd) + norm.sf(cut - d / sd)


MDE = brentq(lambda z: wald_pwr(z, 1) - 0.80, 0, 6)


def wald(x, y):
    z = x.merge(pd.DataFrame({"endpoint": list(y.endpoint.unique())}), how="cross").merge(
        y, on=["endpoint", "chrom", "pos", "ref", "alt"], how="left", validate="many_to_one"
    )
    z["beta"] = z.beta_y / z.gx
    z["se"] = z.se_y / z.gx.abs()
    z["se_delta"] = np.sqrt(z.se**2 + (z.beta * z.exposure_se / z.gx) ** 2)
    z["OR"] = np.exp(z.beta)
    z["lower"] = np.exp(z.beta - 1.959964 * z.se)
    z["upper"] = np.exp(z.beta + 1.959964 * z.se)
    z["p"] = 2 * norm.sf(np.abs(z.beta / z.se))
    z["power90"] = wald_pwr(np.log(0.90), z.se)
    z["mde80"] = np.exp(-MDE * z.se)
    h = norm.ppf(0.975) ** 2
    u = z.gx**2 - h * z.exposure_se**2
    v = z.gx * z.beta_y
    r = np.sqrt(v**2 - u * (z.beta_y**2 - h * z.se_y**2))
    z["fieller_lower"] = np.exp((v - r) / u).where(u > 0)
    z["fieller_upper"] = np.exp((v + r) / u).where(u > 0)
    z["pleiotropy_to_null"] = z.beta_y.abs()
    z["adj_lo_002"] = np.exp(z.beta - 0.02 / z.gx.abs())
    z["adj_hi_002"] = np.exp(z.beta + 0.02 / z.gx.abs())
    return z


def gls(x, y, sy, R):
    # Orient all SNPs toward higher target exposure before intercept regression.
    x = np.asarray(x)
    y = np.asarray(y)
    sy = np.asarray(sy)
    orient = np.sign(x)
    V = R * np.outer(orient * sy, orient * sy)
    W = np.linalg.inv(V)
    a = np.abs(x)
    b = orient * y
    est = (a @ W @ b) / (a @ W @ a)
    se = 1 / math.sqrt(a @ W @ a)
    q = (b - a * est) @ W @ (b - a * est)
    out = dict(
        k=len(x),
        beta=est,
        se=se,
        OR=np.exp(est),
        lower=np.exp(est - 1.96 * se),
        upper=np.exp(est + 1.96 * se),
        p=2 * norm.sf(abs(est / se)),
        Q=q,
        Qp=chi2.sf(q, len(x) - 1),
    )
    if len(x) >= 3 and np.ptp(a) > 1e-8:
        X = np.c_[np.ones(len(a)), a]
        C = np.linalg.inv(X.T @ W @ X)
        pars = C @ X.T @ W @ b
        e = b - X @ pars
        ses = np.sqrt(C.diagonal() * max(1, e @ W @ e / (len(a) - 2)))
        for j, k in enumerate(["intercept", "egger"]):
            out[k] = pars[j]
            out[k + "_se"] = ses[j]
            out[k + "_p"] = 2 * t.sf(abs(pars[j] / ses[j]), len(a) - 2)
    return out


def ivw(full):
    loc = read("ld")
    r = {(row.left, row.right): row.r for row in loc.itertuples()}
    cover = set(read("ld_coverage").query("partners>0").variantId)
    rows = []
    for (gene, tissue, v), z in (
        full.query("snp and endpoint==@PRIMARY").dropna(subset=["se_y"]).groupby(KEYS)
    ):
        for limit in [0.01, 0.1]:
            chosen = []
            for vid in z.sort_values(["p_x", "variantId"]).variantId:
                if vid in cover and all(r.get((vid, j), 0) ** 2 < limit for j in chosen):
                    chosen.append(vid)
            if len(chosen) < 2:
                continue
            u = z.set_index("variantId").loc[chosen]
            R = np.array([[1.0 if i == j else r.get((i, j), 0) for i in chosen] for j in chosen])
            # PLINK --r-unphased LD reports correlations relative to major alleles.
            orientation = np.where(u.af_alt > 0.5, -1.0, 1.0)
            R = R * np.outer(orientation, orientation)
            assert np.allclose(R, R.T)
            out = gls(u.gx, u.beta_y, u.se_y, R)
            vals = np.array(
                [
                    gls(u.gx.iloc[k], u.beta_y.iloc[k], u.se_y.iloc[k], R[np.ix_(k, k)])["OR"]
                    for k in [np.delete(np.arange(len(u)), i) for i in range(len(u))]
                ]
            )
            rows.append(
                dict(
                    gene=gene,
                    tissue=tissue,
                    version=v,
                    r2_lt=limit,
                    instruments="|".join(u.rsid),
                    min_F=u.F.min(),
                    max_abs_r=np.max(abs(R - np.eye(len(u)))),
                    loo_low=vals.min(),
                    loo_high=vals.max(),
                    **out,
                )
            )
    out = pd.DataFrame(rows)
    out["q"] = out.groupby("r2_lt")["p"].transform(lambda p: false_discovery_control(p))
    return write("ivw", out)


def code_tests(y):
    candidate = read("candidate")
    vep = read("vep")
    z = vep.query("canonical==1").copy()
    z = z[
        z.consequences.str.contains(
            "missense_variant|stop_gained|stop_lost|start_lost|splice_acceptor_variant|splice_donor_variant"
        )
    ]
    z = z.drop_duplicates(["gene", "rs"])
    z = z.merge(
        candidate[["gene", "rs", "pos", "chrom"]], on=["gene", "rs", "pos"], validate="one_to_one"
    )
    z = z.merge(
        y[y.endpoint.isin([PRIMARY, OTHER])],
        on=["chrom", "pos", "ref", "alt"],
        validate="one_to_many",
    )
    z["rare"] = np.minimum(z.af_alt, 1 - z.af_alt) < 0.01
    z["OR"] = np.exp(z.beta_y)
    z["lower"] = np.exp(z.beta_y - 1.96 * z.se_y)
    z["upper"] = np.exp(z.beta_y + 1.96 * z.se_y)
    z["q"] = z.groupby("endpoint")["p_y"].transform(lambda p: false_discovery_control(p))
    return write("coding", z.sort_values(["endpoint", "p_y"]))


def sham_and_checks(x, y, lead):
    checks = y[y.pos.isin([44908684, 44908822, 26173988])].copy()
    checks["OR"] = np.exp(checks.beta_y)
    write("positive_and_acd", checks, OBS)
    c = read("crossbrain")
    c["q"] = false_discovery_control(c.pValue)
    c["F"] = c.tStatistic**2
    write("crossbrain", c)
    # Conditional randomization under the sharp null, fixed strength; selected outcome versus prechosen lead.
    g = np.random.default_rng(31240)
    null = []
    for gene, z in (
        x.query("version=='v10' and snp and endpoint==@PRIMARY")
        .dropna(subset=["se_y"])
        .groupby("gene")
    ):
        n = z.variantId.nunique()
        u = g.normal(size=(25000, n))
        null.append(
            dict(
                gene=gene,
                available=n,
                lead_false=(np.abs(u[:, 0]) > 1.959964).mean(),
                best_false=(np.max(np.abs(u), axis=1) > 1.959964).mean(),
                analytic_independent=1 - 0.95**n,
            )
        )
    write("null_stress", null, SIM)
    sens = []
    for r in lead.dropna(subset=["se_y"]).itertuples():
        for shrink in [1, 0.75, 0.50]:
            for delta in [0, 0.01, 0.02]:
                span = 1.959964 * r.se_y + delta
                lo, hi = sorted((r.beta_y + y) / (r.gx * shrink) for y in [-span, span])
                sens.append(
                    dict(
                        gene=r.gene,
                        endpoint=r.endpoint,
                        observed_fraction=shrink,
                        direct_log_OR_bound=delta,
                        lower=math.exp(lo),
                        upper=math.exp(hi),
                        F_shrunk=r.F * shrink**2,
                    )
                )
    write("sensitivity", sens, SIM)


def main():
    x = inputs()
    y = outcomes()
    write("exposures", x, OBS)
    write("outcomes", y, OBS)
    z = wald(x, y)
    lead = z.query("primary").copy()
    lead["q"] = (
        lead.groupby("endpoint")
        .p.transform(lambda p: false_discovery_control(p.fillna(1)))
        .where(lead.p.notna())
    )
    lead["q_all"] = bh(lead)
    active = lead[lead.endpoint.isin([PRIMARY, OTHER])]
    lead["q_two"] = bh(active)
    tt = z[z.within_lead].copy()
    tt["q"] = (
        tt.groupby(["version", "endpoint"])
        .p.transform(lambda p: false_discovery_control(p.fillna(1)))
        .where(tt.p.notna())
    )
    cols = "gene tissue rsid variantId version F exposure exposure_se p_x maf n minor_carriers endpoint beta se OR lower upper p q power90 mde80 other_genes other_brain neighbors se_delta fieller_lower fieller_upper pleiotropy_to_null adj_lo_002 adj_hi_002 beta_y se_y p_y af_alt align ref alt direction gw_significant palindrome outcome_rsid n_y ctrl_y".split()
    write("primary", lead[cols + ["q_all", "q_two"]].sort_values(["endpoint", "gene"]))
    tt["q_all"] = (
        tt.groupby("version")
        .p.transform(lambda p: false_discovery_control(p.fillna(1)))
        .where(tt.p.notna())
    )
    write(
        "tissue_leads", tt[cols + ["q_all"]].sort_values(["version", "endpoint", "gene", "tissue"])
    )
    ivw(z)
    code_tests(y)
    sham_and_checks(z, y, lead)
    write("coloc", study(read("local")), SIM)


if __name__ == "__main__":
    main()
