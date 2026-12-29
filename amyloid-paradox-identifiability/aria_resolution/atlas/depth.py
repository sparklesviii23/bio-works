"""[INFERRED PHYSICAL BOUND] Expected detection in exact uniform molecular subsamples."""

import numpy as np
from scipy.special import gammaln

from markers import INFER


def hit(total, counts, size=200):
    total = np.asarray(total, dtype=float)
    counts = np.asarray(counts, dtype=float)
    assert np.all(total >= size) and np.all(counts >= 0) and np.all(total >= counts)
    other = total - counts

    def base(n):
        return gammaln(n + 1) - gammaln(n - size + 1)

    return np.clip(-np.expm1(base(other) - base(total)), 0, 1)


def standardized(s, lib, metadata, masks, labels, values, min_n):
    rows = []
    for region in ["HPC", "SFC"]:
        for k, g, h in [
            ("TFRC", "capillary_EC", "arterial_EC"),
            ("TFRC", "capillary_EC", "arteriole_like_EC"),
        ] + [
            (k, "PVM_like", h)
            for k in ["any_C1Q", "any_FCGR", "CD163_or_MRC1"]
            for h in ["arterial_EC", "capillary_EC", "microglia_like"]
        ]:
            pairs = []
            for i, rec in enumerate(metadata):
                if rec["region"] != region:
                    continue
                selected = [masks[c] & (s == i) for c in (g, h)]
                if min(c.sum() for c in selected) < min_n:
                    continue
                pairs.append(
                    [100 * hit(lib[m, 0], values[m, labels.index(k)]).mean() for m in selected]
                )
            p, q = np.asarray(pairs).T
            rows.append(
                dict(
                    label=INFER,
                    region=region,
                    gene=k,
                    numerator=g,
                    comparator=h,
                    n_pairs=len(pairs),
                    standardized_umi=200,
                    expected_pct_a=p.mean(),
                    expected_pct_b=q.mean(),
                    diff=(p - q).mean(),
                    n_greater=(p > q).sum(),
                )
            )
    return rows
