"""Generate vector PDF and 300 dpi PNG from identical plotting calls."""

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from shared import ROOT, read, BOUND, NEURO, TRIAL, SIM
from bioenergy import outer, P, rel

INK = "#133649"
TEAL = "#05776D"
ORANGE = "#BF492B"
BLUE = "#3F6CA2"
GOLD = "#DA9024"
LITE = "#dce7e6"
FADE = "#5b737d"
plt.rcParams.update(
    {
        "font.size": 10,
        "axes.spines.right": False,
        "axes.spines.top": False,
        "axes.edgecolor": LITE,
        "axes.titlelocation": "left",
        "axes.labelcolor": INK,
        "text.color": INK,
        "axes.labelsize": 10,
        "ytick.color": INK,
        "xtick.color": INK,
        "xtick.major.size": 0,
        "ytick.major.size": 0,
        "legend.frameon": False,
        "legend.fontsize": 9,
        "pdf.fonttype": 42,
        "axes.axisbelow": True,
    }
)


def page(num, name, title):
    f, ax = plt.subplots(2, 2, figsize=(12, 8.5))
    f.subplots_adjust(left=0.095, right=0.968, bottom=0.12, top=0.81, hspace=0.64, wspace=0.31)
    f.text(
        0.048,
        0.951,
        "HUMAN EVIDENCE     ·       " + num + "     " + name.upper(),
        fontsize=10,
        color=TEAL,
        fontweight="bold",
    )
    f.text(0.048, 0.895, title, fontsize=21, fontfamily="serif")
    return f, ax.ravel()


def head(a, n, txt, evidence):
    a.text(0, 1.14, evidence, transform=a.transAxes, fontsize=7.6, fontweight="bold", color=FADE)
    a.set_title(n + "   " + txt, fontsize=12, weight="bold", pad=6)
    a.grid(axis="y", color=LITE, lw=0.7)


def save(f, name, footer):
    f.text(0.047, 0.026, footer, size=9, color=FADE)
    for ext in ["png", "pdf"]:
        f.savefig(
            ROOT / "figures" / (name + "." + ext),
            dpi=300,
            metadata={"CreationDate": None, "ModDate": None} if ext == "pdf" else {},
        )
    plt.close(f)


colors = [TEAL, ORANGE, BLUE, GOLD]


def genetics():
    f, (a, b, c, d) = page(
        "01", "Genes and membrane transport", "One genetic lead and two ways to move the same lipid"
    )
    head(a, "A", "Alzheimer odds per expression unit", BOUND)
    q = read("genetics/results/primary")
    genes = ["ANO3 ↓", "ATP11A ↑", "ATP11C ↑", "ANO6 ↓"]
    a.axvline(1, color=FADE, lw=0.9)
    for i, st in enumerate(["Bellenguez", "G6_ALZHEIMER"]):
        h = q[q.endpoint == st].set_index("gene").reindex([g.split()[0] for g in genes])
        a.errorbar(
            h.OR,
            np.arange(4)[::-1] + 0.12 - 0.24 * i,
            xerr=np.array([h.OR - h.lower, h.upper - h.OR]),
            fmt="o",
            ms=5,
            color=colors[i],
            label=["Bellenguez", "FinnGen"][i],
        )
    a.set_yticks(range(4), genes[::-1])
    a.set_xscale("log")
    a.set_xticks([0.75, 1, 1.25, 1.5, 2], ["0.75", "1", "1.25", "1.50", "2"])
    a.minorticks_off()
    a.set_ylim(-0.35, 3.55)
    a.legend(loc="upper right")
    a.set_xlabel("Wald estimate with nominal 95% interval")
    head(b, "B", "ATP-dependent return capacity", BOUND)
    x = np.geomspace(0.01, P.A0, 200)
    for r, col in zip(read("energy/data/kinetics").itertuples(), [TEAL, BLUE, ORANGE, GOLD, INK]):
        b.plot(x, 100 * rel(x, r.km_mM), label=r.protein, color=col)
    b.axvline(0.5066, color=FADE, ls="--", lw=1)
    b.set(
        xscale="log",
        xlabel="ATP (mM)   ·   dashed line at rat stress proxy",
        ylabel="% of baseline rate",
        ylim=(0, 105),
    )
    b.legend(ncol=1, fontsize=8, loc="upper left")
    head(c, "C", "Equal steady states, different paths", SIM)
    t = np.linspace(0, 30, 400)
    rate = np.log(2) / P.WT
    c.plot(t, 100 * outer(P.b * P.k, rate, t), color=TEAL, label="Less outward flow")
    c.plot(t, 100 * outer(P.k, rate / P.b, t), color=ORANGE, label="Faster return")
    c.set(
        xlabel="Minutes since start   ·   ATP 1.4 mM",
        ylabel="Outer lipid fraction (%)",
        ylim=(0, 14),
    )
    c.legend(loc="lower right")
    head(d, "D", "A calcium change can reverse the test", SIM)
    v = read("energy/results/uncertainty").query("x0==0")
    d.axhline(0, color=FADE, lw=1)
    for i, (name, desc) in enumerate(
        zip(
            ["matched", "Ca collapse", "return failure"],
            ["Matched", "Less scrambling", "Return fails"],
        )
    ):
        u = v[v.model == name]
        d.errorbar(
            np.arange(3) + 0.19 * (i - 1),
            u.med,
            yerr=[u.med - u.q05, u.q95 - u.med],
            color=colors[i],
            fmt="o",
            capsize=3,
            label=desc,
        )
    d.set_xticks(range(3), ["1 min", "5 min", "60 min"])
    d.set(ylabel="Fast minus slow model (pp)", xlabel="ATP stress scenarios   ·   central 90%")
    d.legend(loc="upper left", ncol=1, fontsize=8)
    save(
        f,
        "01_transport",
        BOUND
        + "  Missing genetic estimates are left blank. ATP8A1 had no matched lead. Kinetics use cell and animal priors.",
    )


def pauses():
    f, (a, b, c, d) = page(
        "02", "Withdrawal and restart", "A lasting score difference admits several explanations"
    )
    head(a, "A", "CLARITY AD and Study 201", TRIAL)
    q = read("pauses/results/observations")
    for i, (label, n) in enumerate([("CLARITY", "CLARITY"), ("S201", "201 returnees")]):
        v = q[(q.study == label) & (q.endpoint == "CDR-SB")]
        x = v.month.to_numpy() if i == 0 else [18, 21, 42]
        a.errorbar(x, v.gap, yerr=v.se, fmt="o-", color=colors[i], capsize=3, label=n)
    a.axvline(18, ls=":", color=FADE, ymax=0.83)
    a.set(
        xticks=[0, 6, 12, 18, 24, 30, 36, 42],
        xlabel="Month   ·   dotted line at start of Study 201 gap",
        ylabel="CDR-SB advantage ±1 SE",
        ylim=(-0.06, 1.7),
    )
    a.legend(ncol=2, loc="upper left")
    head(b, "B", "GENERATION cognitive disadvantage", TRIAL)
    v = q.query("study=='GENERATION' & endpoint=='RBANS' & visit!='paired'")
    b.axhline(0, color=FADE, lw=0.8)
    b.bar(range(4), v.gap, color=[BLUE, BLUE, BLUE, TEAL], width=0.57, yerr=v.se, capsize=3)
    b.set_xticks(range(4), ["Week 13", "Week 26", "Last on", "Washout"])
    b.set(ylabel="RBANS difference ±1 SE", xlabel="Cross-sectional contrasts   ·   varying samples")
    head(c, "C", "Reversible share at month 18", SIM)
    q = read("dynamics/results/profile")
    for i, (m, n) in enumerate(
        [
            ("linked", "Shared timing"),
            ("separate", "Separate timing"),
            ("no_external", "No external control"),
            ("fast_reset", "Fast reversal"),
        ]
    ):
        z = q[q.model == m]
        c.plot(z.f18 * 100, z.delta, label=n, color=colors[i])
    c.axhline(3.84, ls=":", color=FADE)
    c.set(
        ylim=(-0.5, 25),
        xlim=(0, 100),
        xlabel="Reversible share (%)   ·   cutoff at 3.84",
        ylabel="Excess weighted error",
    )
    c.legend(fontsize=8, loc="upper center", bbox_to_anchor=(0.629, 1.015))
    head(d, "D", "How the assumed timing changes support", SIM)
    v = (
        read("dynamics/results/best")
        .set_index("model")
        .loc[["linked", "separate", "no_external", "fast_reset"]]
    )
    for i, m in enumerate(["f6", "f18"]):
        y = np.arange(4)[::-1] + 0.10 - 0.2 * i
        d.hlines(y, v[m + "_lo"] * 100, v[m + "_hi"] * 100, color=colors[i], lw=3)
        d.scatter(v[m] * 100, y, color=colors[i], label=["Month 6", "Month 18"][i])
    d.set(
        yticks=range(4),
        yticklabels=["Fast", "No external", "Separate", "Shared"],
        xlabel="Reversible share (%)   ·   dots minimize error",
        ylim=(-0.35, 4),
    )
    d.legend(loc="upper left", ncol=2)
    save(
        f,
        "02_pause",
        SIM
        + "  Study 201 return is shown at the mean gap. Model ranges are sensitivity sets. No withdrawal was randomized here.",
    )


def bridge():
    f, (a, b, c, d) = page(
        "03",
        "Donanemab and vascular timing",
        "Similar final scans leave the early response unresolved",
    )
    x = read("bridge/results/curves")
    for ax, col, lab, title, n in [
        (a, "cl", "Change (Centiloids)", "ALZ 6 plaque scans", "A"),
        (b, "ptau", "Change (log₁₀ pg/mL)", "ALZ 6 plasma p-tau217", "B"),
    ]:
        head(ax, n, title, TRIAL)
        for i, (arm, g) in enumerate(x.groupby("arm", sort=False)):
            v = g.dropna(subset=[col])
            ax.errorbar(
                v.week,
                v[col],
                yerr=v[col + "_se"],
                fmt=["o-", "s-", "^-", "d-"][i],
                ms=4,
                capsize=2,
                color=colors[i],
                label=arm,
            )
        ax.set(xticks=[0, 12, 24, 36, 52, 64, 76], xlabel="Week   ·   ±1 SE", ylabel=lab)
    a.legend(loc="upper right", ncol=2, fontsize=8)
    a.axvline(12, color=FADE, lw=0.8, ls=":")
    a.text(15, -13, "No PET at week 12", fontsize=8)
    head(c, "C", "Estimated clinical retention at week 76", SIM)
    t = read("bridge/results/retention").query("arm=='Modified'")
    c.axvline(100, color=FADE, ls="--")
    y = np.arange(4)[::-1]
    c.hlines(y, t.lo * 100, t.hi * 100, color=TEAL, lw=3)
    c.scatter(t.ratio * 100, y, color=INK, zorder=3)
    c.set(
        yticks=y,
        yticklabels=["PK gate", "Cascade", "Soluble", "3 states"],
        xlabel="Modified / standard (%)   ·   central 95% per law",
        ylim=(-0.4, 3.45),
    )
    head(d, "D", "Blood draws within the pre-MRI window", BOUND)
    v = read("vascular/results/pulse")
    d.vlines(v.days, v.n_min, v.n_max, color=BLUE, lw=4)
    for k in ["n_min", "n_max"]:
        d.scatter(v.days, v[k], color=INK, s=15)
    d.set(
        xticks=v.days,
        yticks=range(0, 15, 2),
        xlabel="Days up to MRI detection, inclusive",
        ylabel="Possible number of 14 draws",
    )
    save(
        f,
        "03_bridge",
        BOUND
        + "  Lines between observations guide the eye. ALZ 6 lacks clinical outcomes. MRI detection time cannot date the vascular event.",
    )


def circuits():
    f, (a, b, c, d) = page(
        "04", "Living circuits", "Clinical responses and the limits of a stimulation test"
    )
    head(a, "A", "Symptomatic benefit by baseline MMSE", BOUND)
    q = read("circuits/results/strata")
    for i, (drug, g) in enumerate(q.groupby("drug")):
        a.errorbar(
            np.arange(3) + (i - 1) * 0.12,
            g["mean"],
            yerr=1.96 * g.se,
            capsize=3,
            color=colors[i],
            fmt="o",
            label=drug.capitalize(),
        )
    a.set_xticks(range(3), ["21+", "10–20", "10–14 subset"])
    a.set(
        ylabel="ADAS-Cog advantage (points)",
        ylim=(-0.25, 9.5),
        xlabel="Separate contrasts   ·   nominal 95% intervals",
    )
    a.legend(ncol=3, fontsize=8, loc="upper left")
    head(b, "B", "Prior network model under repair", SIM)
    v = read("circuits/results/restoration").query("regime=='different_infer' and loss<100")
    b.axhline(0, color=FADE)
    b.errorbar(v.loss, v.lift, yerr=v.hi - v.lift, capsize=3, fmt="o-", color=ORANGE)
    b.set(
        xticks=v.loss,
        xlabel="Deleted connections (%)   ·   192 networks",
        ylabel="Change in recall (pp)",
    )
    head(c, "C", "Motor cortex P30 responses", NEURO)
    q = read("circuits/results/amplitudes")
    for i, (name, u) in enumerate(q.groupby("group", sort=False)):
        c.scatter(i + np.linspace(-0.08, 0.08, len(u)), u.uv, color=colors[i], s=40)
        c.hlines(u.uv.mean(), i - 0.28, i + 0.28, color=INK)
    c.set(
        xticks=range(3),
        xticklabels=["Control", "MCI", "AD"],
        xlabel="Digitized participants   ·   bars show means",
        ylabel="Amplitude (µV)",
        ylim=(0, 50),
    )
    head(d, "D", "What if part of the contrast transfers?", SIM)
    q = read("circuits/results/roc").query("target=='memory' & repeats==1 & noise==1")
    d.axhline(0.5, color=FADE, ls="--")
    for i, (k, u) in enumerate(q.groupby("probe", sort=False)):
        d.plot(100 * u.fraction, u.auc, "o-", color=colors[i], label=k, ms=4)
    d.set(ylim=(0.3, 1), xlabel="Assumed transfer to hidden states (%)", ylabel="Theoretical AUROC")
    d.legend(loc="upper left", ncol=3, fontsize=8)
    save(
        f,
        "04_circuits",
        BOUND
        + "  MMSE has no calibrated mapping to deleted connections. The two hidden-state tasks share an assumed scale. Neither has truth labels.",
    )


if __name__ == "__main__":
    genetics()
    pauses()
    bridge()
    circuits()
