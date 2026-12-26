"""Re-estimate the 4-trial aggregate comparison from archived integrated exposures.
No individual dose, toxicity prediction or selection of a regimen."""

from common import *
from scipy.optimize import minimize_scalar
from scipy.special import ndtr
from scipy.stats import qmc, norm
from itertools import product

p = PR / "p3/results"
d = pd.read_csv(PR / "p3/data/clinical.csv").iloc[:4].copy()
prev = pd.read_csv(p / "loto.csv")
prev = prev.loc[~prev.include_extension & prev.trial.isin(d.trial)]
t = prev.loc[prev.method == "BMP"].set_index("trial").loc[d.trial]
# This inversion recovers a deterministic feature from the saved model, not individual-level data.
base = -np.log1p(-t.pred.to_numpy()) / t.beta.to_numpy()
n = d.n.to_numpy()
y = d.events.to_numpy()
q = y / n
assert np.allclose(t.obs, q)


def cop(rho=0.5, unknown=0.5):
    u = norm.ppf(qmc.Sobol(6, scramble=True, seed=764).random_base2(13))
    z = ndtr(np.sqrt(rho) * u[:, 0, None] + np.sqrt(1 - rho) * u[:, 1:])
    a = np.stack(
        [
            (z[:, 0, None] > 1 - d.fc34.to_numpy()) * 1.0,
            (z[:, 1, None] > 1 - d.infusion.to_numpy()) * 1.0,
            (z[:, 2, None] > 1 - unknown) * np.ones((1, 4)),
            np.tile(z[:, 3, None], (1, 4)),
            np.tile(z[:, 4, None], (1, 4)),
        ]
    ).mean(axis=0)
    return (base * 2 * a**2 / (0.25 + a**2)).T


def fitpredict(x, train):
    def pp(k):
        return -np.expm1(-np.exp(k) * x).mean(axis=1)

    def loss(k):
        a = np.clip(pp(k), 1e-12, 1 - 1e-12)
        return -(y * np.log(a) + (n - y) * np.log1p(-a))[train].sum()

    o = minimize_scalar(loss, bounds=(-20, 0), method="bounded")
    assert o.success
    return pp(o.x), np.exp(o.x)


def loto(x):
    return np.array([fitpredict(x, np.arange(4) != j)[0][j] for j in range(4)])


def metrics(name, a):
    return dict(
        model=name,
        MAE_pp=100 * np.abs(a - q).mean(),
        weighted_MAE_pp=100 * np.average(np.abs(a - q), weights=n),
        Brier=np.average(q * (1 - a) ** 2 + (1 - q) * a**2, weights=n),
        logloss=-np.average(q * np.log(a) + (1 - q) * np.log1p(-a), weights=n),
        OE=y.sum() / (n @ a),
    )


def main():
    variants = {
        "pooled": np.array([(y.sum() - i) / (n.sum() - v) for i, v in zip(y, n)]),
        "constant hazard": loto(d.days.values[:, None]),
        "BMP": loto(base[:, None]),
        "Copula": loto(cop()),
        "Copula zero correlation": loto(cop(0)),
        "Copula .8": loto(cop(0.8)),
        "Independent": prev[prev.method == "Independent"]
        .set_index("trial")
        .loc[d.trial, "pred"]
        .values,
    }
    for name in ["Copula", "BMP"]:
        tmp = prev[prev.method == name].set_index("trial").loc[d.trial, "pred"]
        assert np.allclose(variants[name], tmp.values, atol=2e-6), (
            variants[name],
            tmp.values,
        )
    # Sensitivity comparators known after the original results, one scale only.
    for name, v in [
        ("time times FC", d.days * d.fc34),
        ("time times infusion modifier", d.days * (1 + d.infusion)),
        ("time and two margins", d.days * (1 + d.fc34 + d.infusion)),
    ]:
        variants[name] = loto(v.to_numpy()[:, None])
    result = pd.DataFrame([metrics(name, a) for name, a in variants.items()])
    save(result, "safety_comparison")
    save(d[["trial", "events", "n", "days"]].assign(obs=q, **variants), "safety_folds")
    print(result.round(5).to_string(index=False), flush=True)
    # Fixed-prediction diagnostic under binomial uncertainty only, ignoring refitting.
    rng = np.random.default_rng(34907)
    sim = rng.beta(y + 0.5, n - y + 0.5, size=(50000, 4))
    gain = np.abs(variants["Independent"] - sim) - np.abs(variants["Copula"] - sim)
    gain2 = np.abs(variants["constant hazard"] - sim) - np.abs(variants["Copula"] - sim)
    stress = []
    for name, gg in [("Independent", gain), ("constant hazard", gain2)]:
        v = gg.mean(axis=1) * 100
        dif = np.abs(variants[name] - q) - np.abs(variants["Copula"] - q)
        stress.append(
            dict(
                comparator=name,
                gain_pp=dif.mean() * 100,
                folds_improved=(dif > 0).sum(),
                low=np.quantile(v, 0.025),
                high=np.quantile(v, 0.975),
                p_improvement_conditional=(v > 0).mean(),
                min_omit_trial_gain_pp=min(
                    np.delete(dif, j).mean() * 100 for j in range(4)
                ),
            )
        )
    save(stress, "safety_uncertainty")
    # Given trial margins and a baseline subgroup share w, sharp bounds for subgroup risks.
    witness = []
    for k, row in d.iterrows():
        w = row.infusion
        low = max(0, (q[k] + w - 1) / w)
        high = min(1, q[k] / w)
        for tag, u in [("lowest", low), ("equal", q[k]), ("highest", high)]:
            v = (q[k] - w * u) / (1 - w)
            assert np.isclose(u * w + v * (1 - w), q[k]) and -1e-9 < v < 1 + 1e-9
            witness.append(
                dict(
                    trial=row.trial,
                    scenario=tag,
                    share=w,
                    rate=q[k],
                    subgroup=u,
                    other=v,
                    difference=u - v,
                )
            )
    save(witness, "safety_bounds")
    # Two distinct observational series. Exposure is a follow-up proxy only.
    _, b = fitpredict(d.days.values[:, None], np.ones(4, bool))
    real = []
    for study, days, reported in [
        ("Treated EHR group PMC13209685", 10.3 * 365.25 / 12, 0.072),
        ("PH RISE-ME follow-up PMC13689535", 235, 1 / 32),
    ]:
        pred = 1 - np.exp(-b * days)
        real.append(
            dict(
                source=study,
                proxy_days=days,
                reported=reported,
                trial_time_scenario=pred,
                ratio=reported / pred,
                base_rate_per_day=b,
            )
        )
    save(real, "safety_ascertainment")
    # Four one-scalar rows versus additional aggregate covariate patterns (logistic design).
    x = np.array(
        [
            [1, 0, 0, 0, 0, 0],
            [1, 1, 0, 0, 0, 0],
            [1, 0, 1, 0, 0, 0],
            [1, 0, 0, 1, 0, 0],
            [1, 0, 0, 0, 1, 0],
            [1, 0, 0, 0, 0, 1],
        ],
        float,
    )
    design = []
    for label, v in [
        ("4 trial risks", x[:4]),
        ("400 repeated risks", np.tile(x[:4], (100, 1))),
        ("6 distinct strata", x),
        ("4 trials x 2 distinct strata", np.vstack([x, x[1:3]])),
    ]:
        eig = np.linalg.eigvalsh(v.T @ v * 0.25)
        design.append(
            dict(
                model=label,
                rank=int(np.linalg.matrix_rank(v)),
                nullity=int(6 - np.linalg.matrix_rank(v)),
                min_eig=eig.min(),
            )
        )
    save(design, "information_rank")


if __name__ == "__main__":
    main()
