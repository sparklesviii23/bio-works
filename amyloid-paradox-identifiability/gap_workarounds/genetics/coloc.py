"""One causal variant per trait sensitivity model. Wakefield approximate Bayes factors."""

import numpy as np
import pandas as pd


def log_abf(beta, se, w):
    r = w * w / (w * w + se**2)
    return 0.5 * (np.log1p(-r) + r * (beta / se) ** 2)


def posterior(x, y, px, py, pxy):
    a = np.exp(x)
    b = np.exp(y)
    same = np.sum(a * b)
    weights = np.array(
        [1.0, px * a.sum(), py * b.sum(), px * py * (a.sum() * b.sum() - same), pxy * same]
    )
    return weights / weights.sum()


def study(v):
    results = []
    for endpoint, beta, se in [
        ("Bellenguez", "beta_Bell", "standard_error"),
        ("G6_ALZHEIMER", "beta_FG", "sebeta"),
    ]:
        for radius in [25000, 50000, 100000]:
            window = v[(v.base_pair_location - 26339669).abs() <= radius]
            x = window.dropna(subset=["nes", "error", beta, se])
            top_eq = x.loc[(x.nes / x.error).abs().idxmax()]
            top_ad = x.loc[(x[beta] / x[se]).abs().idxmax()]
            for wx in [0.10, 0.15, 0.25]:
                for wy in [0.05, 0.20]:
                    for prior in [1e-6, 1e-5, 5e-5]:
                        p = posterior(
                            log_abf(x.nes, x.error, wx),
                            log_abf(x[beta], x[se], wy),
                            1e-4,
                            1e-4,
                            prior,
                        )
                        results.append(
                            dict(
                                endpoint=endpoint,
                                radius=radius,
                                candidates=len(window),
                                shared=len(x),
                                top_qtl=top_eq.variant_id,
                                top_ad=top_ad.variant_id,
                                ad_lead_qtl_p=top_ad.pValue,
                                expression_sd=wx,
                                outcome_sd=wy,
                                prior_shared=prior,
                                **dict(
                                    zip(
                                        [
                                            "neither",
                                            "expression_only",
                                            "outcome_only",
                                            "distinct",
                                            "same",
                                        ],
                                        p,
                                    )
                                ),
                                conditional_same=p[-1] / p[-2:].sum(),
                            )
                        )
    return pd.DataFrame(results)
