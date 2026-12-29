"""Generate vector PDF and 300 dpi PNG from identical plotting calls."""

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from physiology import ROOT, OUT, DATA, T, BOUND, SIM, PRE, HUM
from study import ps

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
        "ANO3   /   KCNT1       +       " + num + "     " + name.upper(),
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


def read(s, folder="results"):
    return pd.read_csv(ROOT / folder / (s + ".csv"))


def molecules():
    f, (a, b, c, d) = page(
        "01", "Molecular evidence", "Similar surface abundance can hide a large lipid difference"
    )
    head(a, "A", "Three forms with a shared groove", PRE)
    q = pd.read_csv(DATA / "forms.csv")
    for r in q.dropna().itertuples():
        color = TEAL if r.tag == "none" else ORANGE
        a.scatter(
            r.surface,
            r.ps_percent,
            s=77,
            color=color,
            marker="o" if color == TEAL else "D",
            zorder=4,
        )
        a.annotate(
            "Form " + str(r.protein) + (" + GFP" if r.tag == "GFP" else ""),
            (r.surface, r.ps_percent),
            xytext=(7, 5),
            textcoords="offset points",
            size=9,
        )
    slope = read("form_fits").iloc[1].one / q.iloc[0].surface
    a.plot(
        [0, 0.60],
        [0, 0.60 * slope],
        ls="--",
        color=FADE,
        label="Fit assuming proportional delivery",
    )
    a.set(
        xlim=(0, 2.1),
        ylim=(0, 27),
        xlabel="Relative surface signal",
        ylabel="PS-positive cells (%)",
    )
    a.legend(loc="upper right")
    head(b, "B", "Four substitutions with a PS readout", PRE)
    z = read("ps", "variants/results").iloc[1:]
    ids = np.arange(len(z))
    b.bar(ids - 0.18, z.basal, width=0.36, color=TEAL, label="Basal")
    b.bar(ids + 0.18, z.siANO6, width=0.36, color=BLUE, label="Stimulated after ANO6 reduction")
    b.set_xticks(ids, z.key)
    b.set(ylabel="PS-positive cells (%)", ylim=(0, 80))
    b.legend(ncol=2, loc="upper center", columnspacing=0.7, handlelength=1)
    head(c, "C", "Distances in the ANO3 prediction", SIM)
    z = read("ps_positions", "structure/results")
    for j, (k, col, n) in enumerate(
        [
            ("gate_A", ORANGE, "Gate"),
            ("acid_A", TEAL, "Acidic site"),
            ("motif_A", BLUE, "Candidate motifs"),
        ]
    ):
        c.scatter(np.arange(4) + 0.14 * (j - 1), z[k], s=56, color=col, label=n, zorder=4)
    c.set_xticks(range(4), [s + (" *" if s == "S116L" else "") for s in z.key])
    c.set(ylabel="Nearest WT heavy atoms (Å)", ylim=(0, 57))
    c.legend(ncol=3, loc="upper center", columnspacing=0.8, handletextpad=0.2)
    head(d, "D", "KCNT1 pore landmarks", "[OBSERVED 3D STRUCTURE]")
    k = read("kcnt1", "structure/results").query("aa=='M'")
    for j, r in enumerate(k.itertuples()):
        col = TEAL if r.pdb.startswith("8") else ORANGE
        d.plot([j] * 2, [r.opposite_CA_A, r.opposite_side_A], color=col, lw=2)
        d.scatter(j, r.opposite_CA_A, s=55, c=col, zorder=4)
        d.scatter(j, r.opposite_side_A, s=46, edgecolors=col, facecolors="white", zorder=4)
    d.set_xticks(range(len(k)), k.pdb, rotation=25)
    d.set(ylabel="Opposite chains (Å)", ylim=(5, 34))
    d.text(
        0.98,
        0.97,
        "Human M354 in teal  /  Chicken M333 in rust\nFilled Cα  ·  Open side chain",
        ha="right",
        va="top",
        transform=d.transAxes,
        fontsize=9,
    )
    save(
        f,
        "01_molecules",
        BOUND
        + "  * S116 has low local confidence. Distances describe separate proteins. Panels A and B use different cell assays.",
    )


def atlas():
    f, (a, b, c, d) = page(
        "02", "Adult brain", "The RNA pattern changes with the scale of the comparison"
    )
    p = read("primary", "atlas/results")
    q = p[p.contrast == "ANO3_KCNT1"].set_index("region")
    order = q.index
    head(a, "A", "Excitatory subtype ranks", BOUND)
    for k, color, title, dx in [
        ("ANO3_KCNT1", TEAL, "ANO3 vs KCNT1", -0.15),
        ("decline_KCNT1", ORANGE, "KCNT1 vs decline", 0.15),
    ]:
        sub = p[p.contrast == k].set_index("region").loc[order]
        a.scatter(
            np.arange(len(order)) + dx, sub.estimate, s=44, color=color, label=title, zorder=3
        )
    a.set_xticks(range(len(order)), order, rotation=34)
    a.set(ylim=(-0.76, 0.66), ylabel="Rank correlation")
    a.axhline(0, color=FADE, lw=0.8)
    a.text(3, -0.25, "n/a", ha="center", color=FADE, size=9)
    a.legend(loc="upper left", ncol=2, columnspacing=0.5)
    head(b, "B", "KCNT1 change with pathology", BOUND)
    z = p[p.contrast == "disease_KCNT1"].set_index("region").loc[order]
    b.errorbar(
        range(len(z)),
        z.ratio,
        yerr=[z.ratio - z.lower, z.upper - z.ratio],
        fmt="o",
        color=BLUE,
        capsize=3,
    )
    b.axhline(1, color=FADE, lw=0.9)
    b.set_xticks(range(len(order)), order, rotation=34)
    b.set(ylabel="RNA fold change (95% interval)")
    head(c, "C", "Pooled SEA-AD by neuronal class", BOUND)
    z = read("pooled", "atlas/results").query("model=='base'")
    genes = ["ANO3", "KCNT1", "KCNT2", "ATP11A", "ATP11C", "SV2A", "ITPR1"]
    for i, (name, col) in enumerate([("Exc", TEAL), ("Pvalb", ORANGE), ("Sst", BLUE)]):
        u = z[z.pool == name].set_index("feature").loc[genes]
        c.errorbar(
            np.arange(7) + (i - 1) * 0.21,
            u.ratio,
            yerr=[u.ratio - u.lower, u.upper - u.ratio],
            fmt="o",
            ms=4.5,
            color=col,
            lw=1.3,
            capsize=2,
            label=name,
        )
    c.axhline(1, color=FADE, lw=0.8)
    c.set_xticks(range(7), genes, rotation=26)
    c.set(ylabel="Fold change per 0.5 CPS", ylim=(0.75, 1.49))
    c.legend(ncol=3, loc="upper left")
    head(d, "D", "Excess detection with ANO3 in ROSMAP", BOUND)
    z = read("codetection", "atlas/results").query("pool=='Exc' and subset=='all'")
    names = ["KCNT1", "KCNT2", "ITPR1", "SV2A", "ANO6", "GAPDH"]
    for i, col in enumerate([ORANGE, TEAL]):
        u = z[z.depth_bins == i * 8].set_index("partner").loc[names]
        d.errorbar(
            np.arange(6) + (i - 0.5) * 0.23,
            u.beta,
            yerr=[u.beta - u.lo, u.hi - u.beta],
            fmt="o",
            capsize=3,
            color=col,
            label=["Basic", "Depth matched"][i],
        )
    d.set_xticks(range(6), names, rotation=26)
    d.axhline(0, color=FADE, lw=0.8)
    d.set(ylabel="Excess (percentage points)", ylim=(-0.42, 3.55))
    d.legend(ncol=2, loc="upper left")
    save(
        f,
        "02_atlas",
        BOUND
        + "  SEA-AD uses a 0.5-unit pathology increment. PFC uses ROSMAP diagnosis. HIP lacks sufficient subtype variation. Intervals are pointwise.",
    )


def signals():
    f, (a, b, c, d) = page(
        "03",
        "Electrical test",
        "Less braking raises the modeled lipid signal unless another route acts",
    )
    head(a, "A", "Control fit and knockout prediction", SIM + "   " + PRE)
    z = read("calibration").query("accepted")
    a.scatter(
        z.width_ko - z.width,
        z.threshold_ko - z.threshold,
        s=16,
        alpha=0.64,
        color=TEAL,
        label="Control-compatible models",
    )
    dx = T.loss - T.control
    se = np.hypot(T.control_se, T.loss_se)
    a.errorbar(
        dx.width,
        dx.threshold,
        xerr=se.width,
        yerr=se.threshold,
        fmt="D",
        ms=7,
        lw=1.6,
        capsize=4,
        color=ORANGE,
        label="Rat sensory neurons ± 1 SE",
    )
    a.axhline(0, color=FADE, lw=0.8)
    a.legend(loc="lower left", bbox_to_anchor=(0, 0.06))
    a.set(
        xlim=(-0.05, 1.8),
        ylim=(-5.8, 1.5),
        xlabel="Change in spike width (ms)",
        ylabel="Change in threshold (mV)",
    )
    head(b, "B", "Reference spine calcium", SIM)
    z = read("factorial").query("model=='M3' and drive==7 and block==0")
    arr = np.load(OUT / "traces.npz")["state"]
    for i, ix in enumerate(z.index):
        b.plot(
            np.arange(len(arr)) * 0.2 + 0.025,
            arr[:, ix, 5],
            color=[TEAL, ORANGE][i],
            lw=1.7,
            label=["Control", "ANO3 loss"][i],
        )
    b.axvline(100, ls="--", color=FADE, lw=1)
    b.set(xlabel="Time (ms)", ylabel="Calcium (µM)", ylim=(-0.1, 5.4), xlim=(0, 480))
    b.legend(ncol=2, loc="upper right")
    head(c, "C", "Electrical-only model under uncertainty", SIM)
    q = read("ensemble")
    c.hist(q.M2_ratio, bins=32, color=BLUE)
    c.axvline(0.5, ls="--", c=ORANGE, label="Target ≈ 0.5")
    c.axvline(1, c=INK, label="Unchanged")
    c.set(
        xlim=(0.25, max(2.5, q.M2_ratio.max() + 0.1)),
        xlabel="Outer PS ratio, loss / control",
        ylabel="Parameter draws",
    )
    c.legend(loc="upper right")
    head(d, "D", "Two tests after removing KCNT1", SIM)
    z = read("signatures").query("block==1")
    d.axvspan(-10, 10, color=TEAL, alpha=0.08)
    d.axhspan(0.8, 1.25, color=BLUE, alpha=0.09)
    for r, col, name in zip(
        z.itertuples(),
        [TEAL, ORANGE, BLUE, GOLD],
        ["M1   Lipid", "M2   Electrical", "M3   Both", "M4   Other current"],
    ):
        d.scatter(r.current_interaction, r.ps_ratio, color=col, s=65, zorder=3)
        d.annotate(
            name,
            (r.current_interaction, r.ps_ratio),
            xytext=(7, -2),
            textcoords="offset points",
            color=INK,
            fontsize=9,
        )
    d.set(
        xlim=(-13, 72),
        ylim=(0.15, 1.24),
        xlabel="Current interaction (pA/pF)",
        ylabel="Blocked PS ratio",
    )
    save(
        f,
        "03_electric",
        SIM
        + "  C uses 348 draws. D shows proposed equivalence bands. M1, M3 and M4 use the same calibration target with KCNT1 intact.",
    )


def obstacles():
    f, (a, b, c, d) = page(
        "04",
        "Discriminating measurements",
        "An early reading distinguishes two nearly identical late signals",
    )
    head(a, "A", "Outer PS after ANO3 loss and full block", SIM)
    z = read("counterfeit").query("block==1 and a==0").iloc[0]
    t = np.linspace(0, 20, 401)
    for k, h, col, name in [
        (z.k, 4, TEAL, "Slower outward"),
        (0.16 * z.occ, z.flip_counterfeit, ORANGE, "Faster return"),
    ]:
        a.plot(t, 100 * ps(k, h, t), color=col, label=name, lw=2.3)
        a.scatter([1, 5], 100 * ps(k, h, np.array([1, 5])), color=col, s=44, zorder=3)
    a.set(ylim=(0, 14.7), xlabel="Time from matched start (min)", ylabel="Outer PS (%)")
    a.legend(loc="upper left", ncol=2)
    head(b, "B", "Synaptic PS in human neurons", HUM)
    z = read("synapse")
    for i, (name, w) in enumerate(z.groupby("gene", sort=False)):
        col = TEAL if name == "ANO3" else BLUE
        b.scatter(i + np.array([-0.10, 0.10]), w.relative, color=col, s=46, zorder=3)
        b.hlines(w.relative.mean(), i - 0.28, i + 0.28, color=col, lw=2)
    b.set_xticks(range(5), z.gene.unique())
    b.axhline(1, color=FADE, ls="--", lw=1)
    b.set(
        ylim=(0, 1.52),
        ylabel="Relative Annexin signal",
        xlabel="Perturbation · two charted bars per group",
    )
    head(c, "C", "Mouse cultures with PS masked", PRE)
    z = read("mask_contrasts").query("feature=='mean'")
    for i, color in enumerate([BLUE, TEAL, GOLD]):
        c.plot(
            [0, 24, 48],
            [0] + z["block" + str(i + 1)].tolist(),
            "o-",
            color=color,
            alpha=0.77,
            label="Block " + str(i + 1),
        )
    c.plot([0, 24, 48], [0] + z.adjusted.tolist(), "D-", lw=2.1, color=INK, label="Mean")
    c.axhline(0, color=FADE, lw=0.8)
    c.set(xticks=[0, 24, 48], ylim=(-15, 28), xlabel="Hours", ylabel="Adjusted gap (events/min)")
    c.legend(loc="upper left", ncol=4, handlelength=1.1, columnspacing=0.8)
    head(d, "D", "Threshold depends on release assumptions", SIM)
    z = read("tau").query("half==11")
    for rel, color in zip([0.18, 0.36, 0.54], [BLUE, TEAL, ORANGE]):
        q = z[z.release == rel]
        d.plot(100 * q.suppression, q.R0, color=color, lw=2.3, label="Release " + str(rel))
    d.axhline(1, color=INK, ls="--", lw=1)
    d.set(
        ylim=(0.42, 1.95),
        xlabel="Assumed suppression of excess activity (%)",
        ylabel="Tau reproduction number",
    )
    d.legend(ncol=3, loc="upper left", columnspacing=0.9, handlelength=1.3)
    save(
        f,
        "04_timing",
        BOUND
        + "  B uses digitized group summaries. C compares masking with microglia alone after baseline adjustment. D has no clinical calibration.",
    )


if __name__ == "__main__":
    molecules()
    atlas()
    signals()
    obstacles()
