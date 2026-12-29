"""Generate print-resolution PNG and scalable SVG figures from study tables."""

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.lines import Line2D

from fit import CLIN, DAYS, NG, REF, ROOT, fit, observed, read
from model import paired

INK = "#182B40"
GRAY = "#476074"
TEAL = "#007970"
RUST = "#BD522C"
PURPLE = "#75539C"
BLUE = "#23629B"
GRID = "#DFE6EB"
plt.rcParams.update(
    {
        "font.family": "DejaVu Sans",
        "font.size": 10,
        "axes.titleweight": "bold",
        "text.color": INK,
        "axes.labelcolor": GRAY,
        "xtick.color": GRAY,
        "ytick.color": GRAY,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.spines.left": False,
        "axes.edgecolor": GRID,
        "axes.axisbelow": True,
        "lines.linewidth": 2.4,
        "xtick.major.size": 0,
        "ytick.major.size": 0,
        "legend.frameon": False,
        "svg.hashsalt": "flicker-pruning",
        "svg.fonttype": "none",
    }
)


def frame(title, nrows=1, ncols=3, h=5.1):
    f, axs = plt.subplots(nrows, ncols, figsize=(13, h))
    f.subplots_adjust(
        left=0.064, right=0.978, bottom=0.97 / h, top=1 - 1.28 / h, wspace=0.31, hspace=0.52
    )
    f.text(0.037, 1 - 0.38 / h, title, fontsize=17, weight="bold")
    for ax in axs.flat:
        ax.grid(axis="y", color=GRID, lw=0.8)
        ax.tick_params(pad=6)
    return f, axs


def panel(ax, letter, title, ylabel, xlabel=""):
    ax.set_title(f"{letter}   {title}", loc="left", pad=12, fontsize=11.6)
    ax.set_ylabel(ylabel, labelpad=7)
    ax.set_xlabel(xlabel, labelpad=7)


def key(f, items):
    handles = []
    for label, color, ls in items:
        p = (
            {"color": color, "ls": ls, "label": label}
            if ls
            else {"color": color, "ls": "none", "marker": "o", "label": label}
        )
        handles.append(Line2D([], [], **p))
    f.legend(
        handles=handles,
        ncols=len(items),
        loc="upper left",
        bbox_to_anchor=(0.03, 1 - 0.475 / f.get_figheight()),
        columnspacing=2,
        fontsize=10,
        handlelength=2.65,
        borderaxespad=0,
    )


def footer(f, name, note):
    f.text(0.037, 0.15 / f.get_figheight(), note, fontsize=9, color=GRAY)
    for ext in ("svg", "png"):
        f.savefig(
            ROOT / "figures" / f"{name}.{ext}",
            dpi=235,
            metadata={"Date": None} if ext == "svg" else {},
        )
    plt.close(f)


def col(rows, name):
    return np.array([float(r[name]) for r in rows])


def experiments():
    f, (a, b, c) = frame(
        "Activity, uptake and internalization were measured in different experiments", h=5.35
    )
    f.text(
        0.037,
        0.862,
        "[OBSERVED NEURON/PRECLINICAL]   A–B     •     [OBSERVED HUMAN TISSUE]   C",
        color=GRAY,
        fontsize=10,
    )
    panel(a, "A", "Calcium activity", "Active neurons (%)")
    for i, (fig, group, tag, color) in enumerate(
        [
            ("B4E", "WT", "Wild type", TEAL),
            ("B4E", "KO", "Tau KO", RUST),
            ("B5BC", "1N4R", "1N4R add-back", PURPLE),
        ]
    ):
        rows = [r for r in read("activity") if r["figure"] == fig and r["state"] == group]
        a.errorbar(
            np.arange(2) + 0.048 * (i - 1),
            col(rows, "mean"),
            yerr=col(rows, "sem"),
            color=color,
            label=tag,
            marker="o",
            capsize=3,
            elinewidth=1.3,
        )
    a.set(xticks=[0, 1], xticklabels=["Control", "Aβ oligomers"], xlim=(-0.28, 1.3), ylim=(41, 75))
    a.legend(loc="upper left", fontsize=8.2, ncol=2, columnspacing=1.2)
    a.set_xlabel("One-hour exposure", labelpad=7)
    panel(b, "B", "Microglial uptake", "Phagocytosis index", "Minutes with synaptic material")
    rows = [r for r in read("uptake") if r["unit"] == "raw index" and r["glia"] == "Microglia"]
    for group, color, label in [("ad", TEAL, "AD material"), ("control", RUST, "Control material")]:
        x = col(rows, "time")
        y = col(rows, group + "_mean")
        se = col(rows, group + "_sd") / np.sqrt(col(rows, "n_pairs"))
        b.fill_between(x, y - se, y + se, color=color, alpha=0.12, lw=0)
        b.plot(x, y, color=color, label=label)
    b.set(xlim=(0, 120), xticks=[0, 30, 60, 90, 120], ylim=(0, 80))
    b.legend(fontsize=9, loc="upper left")
    panel(
        c,
        "C",
        "Visual cortex at autopsy",
        "Normalized internalization index (%)",
        "Glial compartment",
    )
    data = read("pruning")
    for j, (group, color) in enumerate([("resilient", TEAL), ("dementia", RUST)]):
        rows = [
            next(r for r in data if r["id"] == iden and r["group"] == group)
            for iden in ["micro_mature", "astro_mature"]
        ]
        c.errorbar(
            np.arange(2) + 0.18 * (j - 0.5),
            col(rows, "value"),
            yerr=col(rows, "spread"),
            fmt="o",
            color=color,
            label=group.capitalize(),
            capsize=4,
            elinewidth=1.6,
            ms=7,
        )
    c.set(xlim=(-0.45, 1.45), ylim=(-1, 32), xticks=[0, 1], xticklabels=["Microglia", "Astrocytes"])
    c.legend(fontsize=9, loc="upper left")
    footer(
        f,
        "evidence",
        "A  Buchholz et al., Figs. 4–5, mean ± SEM.     B  Tzioras archive, donor means ± SEM.     C  Taddei et al., Fig. 2, mean ± SD. Internalization indices are snapshots.",
    )


def trial():
    f, axes = frame("Three routes to a clinical gap in CLARITY AD", h=5.4)
    key(
        f,
        [
            ("[OBSERVED HUMAN TRIAL]   Mean and interval", INK, ""),
            ("[IN-SILICO SIMULATION]   B1 or B3", TEAL, "-"),
            ("B2", RUST, "--"),
            ("B1, cumulative marker", PURPLE, ":"),
        ],
    )
    days = np.union1d(np.arange(0, 554, 3), DAYS)
    d = paired(REF, days)
    main = paired(REF, DAYS)
    _, r = fit(REF, main)
    _, s = fit(REF, main, "structural")
    for ax, letter, ep in zip(axes, "ABC", CLIN + [NG]):
        yname = "Difference (pg/mL)" if ep == NG else "Difference (points)"
        panel(ax, letter, ep if ep != NG else "CSF neurogranin", yname, "Study week")
        for i, color, ls in [(0, TEAL, "-"), (1, RUST, "--")]:
            y = d["injury" if ep == NG else "active"][i] * r[ep]["beta"][i]
            ax.plot(days / 7, y, ls=ls, color=color)
        if ep == NG:
            ax.plot(days / 7, d["structural"][0] * s[ep]["beta"][0], ls=":", color=PURPLE, lw=2.9)
            ax.text(
                22,
                122,
                "No scheduled repeat\nCSF before week 53",
                fontsize=9.4,
                color=GRAY,
                ha="center",
                va="top",
            )
        obs = observed(ep)
        ax.errorbar(
            obs["weeks"],
            obs["y"],
            yerr=1.96 * obs["se"],
            fmt="o",
            color=INK,
            ms=5.4,
            elinewidth=1.25,
            capsize=3.4,
            markeredgecolor="white",
            markeredgewidth=0.8,
            zorder=4,
        )
        ax.set(xlim=(-1, 83), xticks=[0, 13, 27, 39, 53, 65, 79])
        ax.axhline(0, color=GRAY, lw=0.7)
    axes[2].set_ylim(-4, 138)
    footer(
        f,
        "trial",
        "Placebo minus treated change. Bars show approximate 95% intervals. Weeks 13–65 of ADAS-Cog14 use digitized arm means and independent-arm errors. Reference fits use all visits.",
    )


def washout():
    f, axes = frame("What could change in the first 90 days off treatment?", 2, 2, h=8.4)
    f.subplots_adjust(left=0.079, right=0.965, wspace=0.26, hspace=0.52)
    key(
        f,
        [
            ("[IN-SILICO SIMULATION]   B1 or B3", TEAL, "-"),
            ("B2", RUST, "--"),
            ("B1, slower return of toxicity", BLUE, ":"),
            ("B1, cumulative marker", PURPLE, "-."),
        ],
    )
    a, b, c, e = axes.flat
    panel(a, "A", "Clinical gap", "CDR-SB points")
    panel(b, "B", "Structural proxy", "SV2A gap (percentage points)")
    panel(c, "C", "Fluid marker", "Neurogranin gap (pg/mL)")
    panel(
        e,
        "D",
        "Functional share versus persistence",
        "Clinical gap retained at day 90 (%)",
        "Month 18 gap from fewer stalls (%)",
    )
    all_rows = read("withdrawal", "results")
    for bridge, wash, color, style in [
        (1, 0.5, TEAL, "-"),
        (2, 0.5, RUST, "--"),
        (1, 3, BLUE, ":"),
    ]:
        rows = [
            r
            for r in all_rows
            if r["model"] == "reference"
            and r["arm"] == "stop"
            and int(r["bridge"]) == bridge
            and float(r["half_months"]) == wash
            and r["residual"] == "0"
            and 0 <= int(r["days_from_stop"]) <= 90
        ]
        x = col(rows, "days_from_stop")
        for ax, field in [(a, "cdr"), (b, "sv2a_pp"), (c, "ng_rate")]:
            ax.plot(x, col(rows, field), color=color, ls=style)
        if bridge == 1 and wash == 0.5:
            c.plot(x, col(rows, "ng_stock"), color=PURPLE, ls="-.")
    a.axhline(0.451, lw=0.8, color=GRAY)
    a.set_ylim(0.31, 0.50)
    b.set_ylim(1.50, 1.81)
    c.axhline(0, lw=0.8, color=GRAY)
    for ax in (a, b, c):
        ax.set(xlim=(0, 90), xticks=[0, 15, 30, 45, 60, 75, 90])
        ax.set_xlabel("Days after week 79", labelpad=6)
    grid = read("persistence", "results")
    for bridge, wash, color, marker in [
        (1, 0.5, TEAL, "o"),
        (1, 3, BLUE, "o"),
        (2, 0.5, RUST, "s"),
    ]:
        rows = [r for r in grid if int(r["bridge"]) == bridge and float(r["wash"]) == wash]
        e.scatter(
            100 * col(rows, "composition"),
            100 * col(rows, "day90"),
            s=13,
            c=color,
            marker=marker,
            alpha=0.44,
            linewidths=0,
        )
    e.axhline(100, lw=0.8, color=GRAY)
    e.set(xlim=(-3, 95), ylim=(0, 126))
    footer(
        f,
        "withdrawal",
        "A–C  Reference cases with 0.5- or 3-month relief half-life. D  Grid cases within 1.96 working errors at each visit, injury-rate marker. Clinical curves anchored at week 79, CSF at week 77.",
    )


if __name__ == "__main__":
    experiments()
    trial()
    washout()
