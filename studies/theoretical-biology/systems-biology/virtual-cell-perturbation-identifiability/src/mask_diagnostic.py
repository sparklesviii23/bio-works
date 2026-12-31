"""Finite-panel negative control for label masking, without neural training."""
import numpy as np


def visible(n, k):
    """Probabilities that a particular single or both members of a pair are sampled."""
    if not 2 <= k <= n:
        raise ValueError("Invalid sample size")
    return k/n, k*(k-1)/(n*(n-1))


def masked_ols(x, y, query, q, both, weights):
    """Minimize the exact mask-averaged squared error of a linear flag predictor."""
    mass = weights/weights.sum()
    mu_x, mu_y = q*(mass @ x), mass @ y
    xx = (x.T*mass) @ x
    # Distinct and identical features have different inclusion probabilities.
    gram = both*xx + (q-both)*np.diag(xx.diagonal()) - np.outer(mu_x, mu_x)
    cross = q*(x.T*mass) @ (y-mu_y)
    return mu_y + (query-mu_x) @ np.linalg.solve(gram, cross)


def mask_check(bundle, inputs, selected, design, n_train, n_test):
    n, k = inputs["alignment"]["h5ad_genes"], 1536
    q, both = visible(n, k)
    # Condition on observing the supervised, non-target output gene.
    q_out, both_out = visible(n-1, k-1)
    output = dict(n_genes=n, k=k, single=q, both=both, one=2*(q-both), neither=1-2*q+both,
                  both_and_distinct_readout=both*(k-2)/(n-2), n_readouts=len(selected),
                  conditional_one_specific=q_out, conditional_both=both_out)
    t = bundle["truth"][:, selected].astype(float)
    names = bundle["conditions"]
    scores = {}
    for scheme in ["equal_conditions", "cell_counts"]:
        table = {}
        for mode, probs in [("masked", (q_out,both_out)), ("always_visible",(1.,1.))]:
            losses, ratios = [], []
            for ix in bundle["order"]:
                keys, y, test = names[ix], t[ix[:n_train]], t[ix[-n_test:]]
                _, x, *_ = design(keys, y)
                weights = (np.ones(n_train) if scheme == "equal_conditions" else
                           np.asarray([inputs["cells_per_condition"][key] for key in keys[:n_train]]))
                p = masked_ols(x[:n_train], y, x[-n_test:], *probs, weights)
                losses.append(np.sum((p-test)**2)/n_test)
                ratios.append(np.sum((p-p.mean(0))**2)/np.sum((test-test.mean(0))**2))
            table[mode] = dict(loss=np.mean(losses), by_seed=losses,
                               variance_ratio=np.mean(ratios))
        scores[scheme] = table
    output["linear_control"] = scores
    return output
