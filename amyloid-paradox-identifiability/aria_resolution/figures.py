"""Static figures for the nonlinear experiments and transport tests."""

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.lines import Line2D

from common import BOUND, FIG, OBS, OUT, ROOT, SIM, read
from dynamics import fit_pet, serial, upstream
from routes import PET, drive, n, names, y

ink, muted, grid = "#132f41", "#466172", "#d8e2e7"
blue, rust, green = "#21679D", "#C04D26", "#08796B"
plt.rcParams.update(
    {
        "font.family": "DejaVu Sans",
        "font.size": 10,
        "axes.labelcolor": ink,
        "text.color": ink,
        "axes.edgecolor": grid,
        "axes.titleweight": "bold",
        "axes.titlepad": 13,
        "axes.spines.top": False,
        "axes.spines.left": False,
        "axes.spines.right": False,
        "xtick.color": muted,
        "ytick.color": muted,
        "xtick.major.size": 0,
        "ytick.major.size": 0,
        "axes.axisbelow": True,
        "pdf.fonttype": 42,
        "axes.labelpad": 8,
    }
)


def page(top, title, subtitle):
    fig = plt.figure(figsize=(12, 6.45), facecolor="white")
    fig.text(0.05, 0.935, top, fontsize=9, fontweight="bold", color=green)
    fig.text(0.05, 0.86, title, fontsize=19, weight="bold")
    fig.text(0.05, 0.805, subtitle, fontsize=11, color=muted)
    return fig


def save(fig, name, a, b):
    fig.add_artist(Line2D([0.05, 0.95], [0.12, 0.12], color=grid, transform=fig.transFigure))
    fig.text(0.05, 0.074, a, fontsize=9, color=muted)
    fig.text(0.05, 0.035, b, fontsize=9, color=muted)
    for fmt in ["png", "pdf"]:
        fig.savefig(FIG / f"{name}.{fmt}", dpi=215, metadata={"Creator": "Matplotlib"})
    (ROOT / "tmp").mkdir(exist_ok=True)
    fig.savefig(ROOT / "tmp" / f"{name}.png", dpi=90)
    plt.close(fig)


def order_plot():
    f = page(
        "01    /    ORDER OF RESPONSE           " + SIM,
        "Different curves can still give an unstable ranking",
        "M2 activates the immune response first. M3 impairs drainage first. Both use the same two local sources.",
    )
    a = f.add_axes([0.09, 0.24, 0.355, 0.45])
    a.set_title("One shared stimulus  •  Standard arm", loc="left")
    a.grid(axis="y", color=grid)
    v, p = upstream(fit_pet(np.ones(4, bool))[1])
    for m, c, ls in [("M2", blue, "-"), ("M3", rust, "--")]:
        h = serial(0.5 * v + 0.5 * p, 1, 1, 0.3, 0.45, m)[1][0]
        a.plot(np.arange(1, 76, 2), h, color=c, label=m, lw=2.5, ls=ls)
    a.set_xlim(0, 76)
    a.set_ylim(bottom=0)
    a.set_xticks([0, 12, 24, 36, 52, 64, 76])
    a.set_xlabel("Week of model course")
    a.set_ylabel("Leakage driver (relative units)")
    a.legend(frameon=False)
    b = f.add_axes([0.59, 0.24, 0.36, 0.45])
    b.set_title("Held-out ALZ 6 trial predictions", loc="left")
    rows = [z for z in read("scores", OUT) if z["source"] == "both" and z["test"] == "heldout"]
    val = np.array([float(z["difference"]) for z in rows])
    b.axvline(0, color=ink, lw=1)
    for j, k in enumerate(val):
        b.barh(5 - j, k, color=blue if k < 0 else rust, height=0.53)
        b.text(
            k + np.sign(k) * 0.25,
            5 - j,
            f"{k:+.1f}",
            va="center",
            ha="left" if k > 0 else "right",
            fontsize=9,
        )
    b.set_yticks(
        range(5, -1, -1),
        [
            "Reference",
            "Short visibility",
            "Long visibility",
            "5% prompt",
            "50% prompt",
            "Last scan",
        ],
    )
    b.set_xlim(-10.2, 10.2)
    b.set_xticks([-10, -5, 0, 5, 10])
    b.grid(axis="x", color=grid)
    b.set_xlabel("← M2 fits better       Deviance M2 − M3       M3 fits better →")
    save(
        f,
        "order",
        SIM
        + "  Left uses fixed unit thresholds, immune memory 0.30 and drainage memory 0.45. Right refits each model and leaves one arm out.",
        OBS
        + "  Wang et al., ALZ 6, 842 safety participants. Composite first-event counts through 24, 52 and 76 weeks. See METHODS.md.",
    )


def route_plot():
    f = page(
        "02    /    CROSS-ANTIBODY TEST           " + SIM,
        "The two-source fit misses the shuttle cohort",
        "The first four antibodies have both wall-binding measurements and plaque scans. The shuttle is a separate prediction test.",
    )
    a = f.add_axes([0.16, 0.24, 0.31, 0.45])
    a.set_title("Conventional studies", loc="left")
    a.set_yticks(range(4, 0, -1), names[:4])
    a.scatter(
        100 * y[:4] / n[:4],
        np.arange(4, 0, -1),
        c=ink,
        marker="D",
        label="Recorded",
        s=46,
        zorder=4,
    )
    for m, c, marker, dy in [("M2", blue, "o", 0.17), ("M3", rust, "s", -0.17)]:
        q = [
            float(r["heldout"]) * 100
            for r in read("cross_predictions", OUT)
            if r["model"] == m and r["source"] == "mixed"
        ]
        a.scatter(q, np.arange(4, 0, -1) + dy, color=c, s=45, marker=marker, label=m)
    a.legend(ncol=3, loc="upper left", frameon=False, handlelength=1, fontsize=9)
    a.set_ylim(0.55, 4.92)
    a.grid(axis="x", color=grid)
    a.set_xlim(0, 40)
    a.set_xlabel("ARIA-E by study end (%)")
    b = f.add_axes([0.59, 0.24, 0.36, 0.45])
    b.set_title("Shuttle cohort 4  •  Conditional limits", loc="left")
    x = np.linspace(0, 1, 201)
    for m, c, ls in [("M2", blue, "-"), ("M3", rust, "--")]:
        v = next(r for r in read("cross_scores", OUT) if r["source"] == "mixed" and r["order"] == m)
        k, d, s = [float(v[key]) for key in ["kI", "kD", "scale"]]
        curve = -np.expm1(-s * drive((0.2 + x * PET[-1] / 60) / 2, m, k, d)) * 100
        b.plot(x * 100, curve, c=c, ls=ls, lw=2.5, label=m)
    b.axhspan(0, 100 / 61, color=green, alpha=0.16)
    b.axhline(100 / 61, color=green, lw=1.5)
    b.text(97, 2.6, "At most 1 of 61", ha="right", fontsize=9, color=green, weight="bold")
    b.axhline(8.7988, color=muted, lw=1, ls=":")
    b.text(97, 9.65, "Upper sampling limit", ha="right", fontsize=9, color=muted)
    b.set_xlim(0, 100)
    b.set_ylim(0, 27)
    b.set_xlabel("Tissue signal reaching wall (% of reference)")
    b.set_ylabel("Predicted ARIA-E (%)")
    b.legend(frameon=False, loc="upper left")
    save(
        f,
        "routes",
        SIM
        + "  Left holds out each antibody in turn. Right assumes 20% wall exposure relative to gantenerumab and zero background risk.",
        BOUND
        + "  CTAD 2025 slides 9, 14–15. The ceiling assigns the sole blinded case to active treatment. The exact two-sided 95% upper limit is 8.8%.",
    )


if __name__ == "__main__":
    order_plot()
    route_plot()
