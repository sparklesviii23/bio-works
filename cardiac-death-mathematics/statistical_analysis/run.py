"""Public analysis entry point. Run from any directory, including project root."""

import hashlib
import json
import platform
import unittest
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import aggregate
import checks
import matplotlib.pyplot as plt
import music
import numpy as np
import scipy
from matplotlib.ticker import PercentFormatter

HERE = Path(__file__).resolve().parent
dark = "#18344a"
red = "#a43e27"
blue = "#076d75"
gray = "#53677a"
plt.rcParams.update(
    {
        "font.size": 10,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.labelcolor": dark,
        "text.color": dark,
        "axes.edgecolor": gray,
        "xtick.color": gray,
        "ytick.color": gray,
        "pdf.fonttype": 42,
    }
)


def save(fig, name):
    fig.savefig(
        HERE / (name + ".pdf"),
        bbox_inches="tight",
        metadata={"CreationDate": None, "ModDate": None},
    )
    fig.savefig(HERE / (name + ".png"), dpi=160, bbox_inches="tight")
    plt.close(fig)


def base(titles):
    fig, axes = plt.subplots(1, 2, figsize=(11.7, 4.0), layout="constrained")
    for ax, title in zip(axes, titles):
        ax.set_title(title, loc="left", size=11, pad=12, fontweight="bold")
        ax.grid(axis="y", color="#dbe4e7", lw=0.6)
        ax.set_axisbelow(True)
    return fig, axes


def figures(a, m):
    fig, (ax, bx) = base(
        [
            "A    Recorded strata and reconstructed bounds",
            "B    Selection sensitivity  /  illustrative",
        ]
    )
    for i, ((key, v), color) in enumerate(zip(a["cases"].items(), [blue, red])):
        y = 1 - i
        ax.hlines(y, *v["L"], color=color, lw=6, alpha=0.27)
        ax.hlines(y, *v["measured_L_CI"], color=color, lw=2.2)
        ax.scatter(v["measured_L"], y, color=color, s=50)
        ax.text(
            v["measured_L"],
            y + 0.14,
            f"{v['measured_L']:.1%}",
            ha="center",
            color=color,
        )
        for x in v["L"]:
            ax.text(x, y - 0.22, f"{x:.1%}", ha="center", size=9)
        x = np.geomspace(0.25, 16, 301)
        z = v["measured_H"]
        bx.plot(
            x,
            1 - v["q"] * z - (1 - v["q"]) * x * z / (1 - z + x * z),
            label=key,
            color=color,
            lw=2,
        )
        q = v["odds_tipping"]
        bx.scatter(q, 0.5, color=color)
        bx.annotate(
            f"{q:.2f}×",
            (q, 0.5),
            xytext=(0, -18 if i == 0 else 9),
            textcoords="offset points",
            ha="center",
            color=color,
        )
    ax.set(
        yticks=[0, 1],
        yticklabels=["Fingesture", "Oregon"],
        ylim=(-0.52, 1.52),
        xlim=(0, 1),
        xlabel="Share above 35% LVEF\nPale = possible in all cases   •   Dot and 95% CI = measured",
    )
    ax.xaxis.set_major_formatter(PercentFormatter(1))
    ax.axvline(0.5, lw=1, ls="--", color=gray)
    bx.set_xscale("log", base=2)
    bx.set(
        xlabel="Odds of LVEF ≤35% in unmeasured vs measured cases",
        ylabel="Share above 35% LVEF",
        ylim=(0, 1),
        xlim=(0.25, 16),
    )
    bx.set_xticks([0.25, 0.5, 1, 2, 4, 8, 16], ["¼", "½", "1", "2", "4", "8", "16"])
    bx.yaxis.set_major_formatter(PercentFormatter(1))
    bx.axhline(0.5, lw=1, ls="--", color=gray)
    bx.legend(frameon=False, loc="lower left")
    save(fig, "selection")
    fig, (ax, bx) = base(
        [
            "A    MUSIC  /  estimated pre-transplant SCD risk",
            "B    Share above 35% LVEF  /  reconstructed",
        ]
    )
    for i, (g, label, c) in enumerate([("H", "≤35%", red), ("L", ">35%", blue)]):
        for j, h in enumerate(["12m", "36m"]):
            x = j + (0.13 if i else -0.13)
            z, l, u = m[h]["bootstrap"][g]
            ax.errorbar(
                x,
                z,
                yerr=[[z - l], [u - z]],
                color=c,
                fmt="o",
                ms=7,
                lw=2,
                capsize=4,
                label=label if not j else None,
            )
            ax.text(x, u + 0.006, f"{z:.2%}", ha="center", color=c)
    ax.set_xticks([0, 1], ["12 months", "36 months"])
    ax.set(
        xlim=(-0.48, 1.48),
        ylim=(0, 0.16),
        ylabel="Aalen–Johansen incidence, 95% bootstrap CI",
    )
    ax.yaxis.set_major_formatter(PercentFormatter(1, decimals=0))
    ax.legend(frameon=False, loc="upper left")
    for i in range(4):
        h = ["12", "36"][i % 2]
        if i < 2:
            z, l, u = m[h + "m"]["bootstrap"]["share_L"]
            c = blue
        else:
            p = a["PROFID"]["conditional_reconstructions"]["phase1_" + h]
            z = p["conditional_share"]
            l, u = p["by_correlation"][2]["share_approx95"]
            c = red
        bx.errorbar(
            z, 3 - i, xerr=[[z - l], [u - z]], fmt="o", color=c, capsize=4, ms=7, lw=2
        )
        bx.text(u + 0.018, 3 - i, f"{z:.1%}", ha="left", va="center", color=c)
    bx.set_yticks(
        range(4), ["PROFID 36 mo", "PROFID 12 mo", "MUSIC 36 mo", "MUSIC 12 mo"]
    )
    bx.set(
        ylim=(-0.55, 3.55),
        xlim=(0, 0.72),
        xlabel="MUSIC SCD, bootstrap 95% CI\nPROFID composite, conditional, approximate 95% at ρ = 0",
    )
    bx.xaxis.set_major_formatter(PercentFormatter(1, decimals=0))
    bx.axvline(0.5, lw=1, ls="--", color=gray)
    save(fig, "horizons")


def main():
    a = aggregate.run()
    m = music.run()
    if (
        not unittest.TextTestRunner(verbosity=2)
        .run(unittest.defaultTestLoader.loadTestsFromModule(checks))
        .wasSuccessful()
    ):
        raise SystemExit(1)
    figures(a, m)
    paths = [
        aggregate.SRC,
        *sorted(HERE.glob("*.py")),
        HERE / "aggregates.json",
        HERE / "music.json",
        HERE / "horizons.pdf",
        HERE / "selection.pdf",
    ]
    info = dict(
        python=platform.python_version(),
        scipy=scipy.__version__,
        numpy=np.__version__,
        matplotlib=matplotlib.__version__,
        sha256={
            str(x.relative_to(HERE.parent)): hashlib.sha256(x.read_bytes()).hexdigest()
            for x in paths
        },
    )
    (HERE / "environment.json").write_text(json.dumps(info, indent=2) + "\n")


if __name__ == "__main__":
    main()
