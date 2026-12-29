"""Cross-timescale tests, including implied calibrations and nonidentifiability."""

from itertools import product
import numpy as np
import pandas as pd
from scipy.stats import t
from scipy.optimize import brentq
from physiology import T, OUT, DATA, run, write, BOUND
from study import ps, MODELS, PARAMS, run_case


def delayed(x):
    obs = pd.read_csv(OUT / "mask_contrasts.csv").query("feature=='mean'").set_index("h")
    cols = ["block1", "block2", "block3"]
    early = obs.loc[24, cols].values.astype(float)
    late = obs.loc[48, cols].values.astype(float)
    rows = []
    for m in MODELS:
        w, l = x.query("model==@m and block==0").ps
        for mechanism in ["selection", "silencing"]:
            # Same aggregate readout for selective removal and within-contact dampening.
            for i, h in enumerate(late):
                scale = np.delete(late, i).mean() / w
                rows.append(
                    dict(
                        model=m,
                        mechanism=mechanism,
                        block=i + 1,
                        observed=h,
                        predicted_linear=2 * early[i],
                        predicted_heldout=scale * w,
                        adjusted_ko_forecast=scale * l,
                        scale=scale,
                    )
                )
    write("delayed", rows)
    # A saturating time-invariant effect starting at zero has 1 <= effect48/effect24 <= 2.
    write(
        "delay_limits",
        [
            dict(
                delta24=early.mean(),
                delta48=late.mean(),
                max_from_24=2 * early.mean(),
                unexplained=late.mean() - 2 * early.mean(),
                loo_mae=np.mean(np.abs(1.5 * (late - late.mean()))),
            )
        ],
        BOUND,
    )


def r0(excess, release=0.36, half=11, copy=0.17):
    return (
        copy + 22 * release * (1 + 0.8 * excess) * 0.96 / (np.log(2) * 365 / half + 0.96)
    ) / 0.55


def tau(ref):
    grid = []
    for half, release in product([6, 11, 18], [0.18, 0.36, 0.54]):
        threshold = (
            (0.55 - 0.17) * (np.log(2) * 365 / half + 0.96) / (22 * release * 0.96) - 1
        ) / 0.8
        for f in [0, 0.25, 0.5, 0.75, 1]:
            e = 0.452175714 * (1 - f)
            grid.append(
                dict(
                    suppression=f,
                    excess=e,
                    half=half,
                    release=release,
                    R0=r0(e, release, half),
                    threshold=threshold,
                    suppression_to_unity=1 - threshold / 0.452175714,
                )
            )
    write("tau", grid)
    # Main readout uses spikes per fixed window relative to no synchronized drive.
    # Actual transfer from any clinical treatment is unknown.
    meta = [
        dict(model=m, a=a, brake=b) for m in MODELS for a in [1, 0] for b in [0, 0.25, 0.5, 0.75, 1]
    ]
    cases = [run_case(ref, **p) for p in meta]
    y = pd.concat([pd.DataFrame(meta), run(cases)[0]], axis=1)
    y["r_fixed"] = r0(0.452175714)
    for label, metric in [("event", "rate"), ("calcium", "ca")]:
        high = y.groupby(["model", "a"])[metric].transform("first")
        low = y.groupby(["model", "a"])[metric].transform("last")
        y["r_" + label] = r0(0.452175714 * (y[metric] - low) / (high - low).replace(0, np.nan))
    write("virtual_brake", y)
    lev = pd.read_csv(DATA / "lev.csv")
    primary = lev.iloc[0]
    spikes = lev.iloc[2]
    no = lev.iloc[3]
    write(
        "clinical_limit",
        [
            dict(
                primary_excludes_zero=not (primary.lo <= 0 <= primary.hi),
                subgroup_difference=spikes.estimate - no.estimate,
                published_interaction=lev.iloc[-1].p,
                identifies_KCNT1=False,
                identifies_R0=False,
            )
        ],
        BOUND,
    )


def adversary(x, ref):
    # Allow inhibitory circuitry to reverse the sign. Use only a scalar calcium transfer.
    w, l = x.query("model=='M2' and block==0").to_dict("records")
    target = w["ps"] / 2
    new_occ = brentq(lambda o: ps(0.16 * o) - target, 0, 1)
    rows = []
    for case, z in [
        ("unchanged", l["occ"]),
        ("calcium_matched", w["occ"]),
        ("inverted_network", new_occ),
    ]:
        rows.append(
            dict(
                case=case,
                calcium_occupancy=z,
                required_transfer=z / l["occ"],
                M2_ratio=ps(0.16 * z) / w["ps"],
            )
        )
    write("inverted", rows)
    # Same HH equations, different synaptic input strength. Can simply withdrawing drive suffice?
    params = [dict(ref, a=0, brake=f) for f in np.linspace(0, 1, 21)]
    y = run(params)[0]
    y["withdrawal"] = [p["brake"] for p in params]
    y["ratio"] = ps(0.16 * y.occ) / w["ps"]
    write("withdrawal", y)
    # Unmeasured flippase modulation can counterfeit direct scrambling even in the block.
    m = x.query("model=='M3'").copy()
    m["flip_counterfeit"] = 4 * (1 - m.direct * (1 - m.a))
    m["ps_flip_only"] = ps(0.16 * m.occ, m.flip_counterfeit)
    for minute in [1, 5, 15]:
        m["direct_" + str(minute)] = ps(m.k, 4, minute)
        m["flip_" + str(minute)] = ps(0.16 * m.occ, m.flip_counterfeit, minute)
    write("counterfeit", m)


def design():
    # Simulated donor-level errors for two primary paired contrasts. Thresholds set in protocol.
    z = pd.read_csv(OUT / "signatures.csv").query("block==1").set_index("model")
    g = np.random.default_rng(815)
    rows = []
    for n in [8, 12, 16, 24, 32, 48]:
        crit = t.ppf(0.9875, n - 1)
        for sd_i, sd_log in [(12, 0.24), (24, 0.40)]:
            err = g.normal(size=(12000, n, 2)) * [sd_i, sd_log]
            se = err.std(axis=1, ddof=1) / np.sqrt(n)
            for m in ["M1", "M2", "M3", "sham"]:
                effect = (
                    [z.loc[m, "current_interaction"], np.log(z.loc[m, "ps_ratio"])]
                    if m != "sham"
                    else [0, 0]
                )
                center = err.mean(axis=1) + effect
                lo = center - crit * se
                hi = center + crit * se
                eplus = lo[:, 0] > 10
                enull = (lo[:, 0] > -10) & (hi[:, 0] < 10)
                pplus = hi[:, 1] < np.log(0.8)
                pnull = (lo[:, 1] > np.log(0.8)) & (hi[:, 1] < np.log(1.25))
                labels = np.select(
                    [enull & pplus, eplus & pnull, eplus & pplus, enull & pnull],
                    ["M1", "M2", "M3", "sham"],
                    default="uncertain",
                )
                rows.append(
                    dict(
                        model=m,
                        donors=n,
                        sd_current=sd_i,
                        sd_logps=sd_log,
                        correct=np.mean(labels == m),
                        uncertain=np.mean(labels == "uncertain"),
                        wrong=np.mean((labels != "uncertain") & (labels != m)),
                    )
                )
    write("design", rows)


def compare_models(x):
    # A shared calcium stimulus is a counterfactual for the exposed-cell proxy.
    forms = pd.read_csv(DATA / "forms.csv").iloc[:3]
    surf = forms.surface.to_numpy()
    y = forms.ps_percent.to_numpy()
    yield0 = -np.log1p(-y / 100) / surf
    source = pd.read_csv(OUT / "synapse.csv").groupby("gene").relative.mean()
    kd = source.ANO3 / source.NTC
    scores = []
    form_test = []
    for m in MODELS:
        w, l = x.query("model==@m and block==0").to_dict("records")
        fits = m != "M2"
        # Identical shared-groove null with measured delivery. Free residual per form in M1/M3/M4.
        for j in range(3):
            eff = yield0[j] / yield0[2] if fits else 1.0
            form_test.append(
                dict(
                    model=m,
                    form=j + 1,
                    source_percent=y[j],
                    effective_multiplier=eff,
                    equal_sensor_prediction=-100 * np.expm1(-yield0[2] * eff * surf[j]),
                    required_sensor_ratio_if_no_gate=yield0[j] / yield0[2],
                    max_sensor3_if_no_gate=min(1.0, yield0[2] / yield0[j]),
                )
            )
        scores.append(
            dict(
                model=m,
                lipid_fitted=fits,
                lipid_ratio=l["ps"] / w["ps"],
                digitized=kd,
                residual=l["ps"] / w["ps"] - kd,
                clamp_input_change=l["clamp"] - w["clamp"],
                predicted_width_delta=l["width"] - w["width"],
                predicted_threshold_delta=l["threshold"] - w["threshold"],
                observed_width_delta=T.loc["width", "loss"] - T.loc["width", "control"],
                observed_threshold_delta=T.loc["threshold", "loss"] - T.loc["threshold", "control"],
                mask_mae=pd.read_csv(OUT / "delay_limits.csv").loo_mae[0],
                lev_identifies=False,
            )
        )
    write("model_comparison", scores)
    write("isoform_requirements", form_test)


if __name__ == "__main__":
    ref = pd.read_csv(OUT / "reference.csv")[PARAMS].to_dict("records")[0]
    x = pd.read_csv(OUT / "factorial.csv").query("drive==7")
    delayed(x)
    compare_models(x)
    tau(ref)
    adversary(x, ref)
    design()
