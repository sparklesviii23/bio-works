"""Generate publication figures from the public input and calculated CSV files."""

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.lines import Line2D

from common import BOUND, OBS, OUT, PATH, ROOT, SIM, read

ink, muted, grid = "#142E43", "#425B6C", "#D8E2E7"
blue, orange, teal = "#2659A4", "#BF5424", "#08786E"
plt.rcParams.update(
    {
        "font.family": "DejaVu Sans",
        "font.size": 10,
        "axes.labelcolor": ink,
        "text.color": ink,
        "axes.edgecolor": grid,
        "axes.titleweight": "bold",
        "axes.titlepad": 14,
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
        "axes.grid": False,
    }
)


def page(top, title, subtitle):
    fig = plt.figure(figsize=(12, 6.4), facecolor="white")
    fig.text(0.046, 0.935, top, fontsize=9, fontweight="bold", color=teal)
    fig.text(0.046, 0.861, title, fontsize=19, weight="bold")
    fig.text(0.046, 0.804, subtitle, fontsize=11, color=muted)
    return fig


def save(fig, f, footer):
    fig.add_artist(Line2D([0.046, 0.956], [0.12, 0.12], color=grid, transform=fig.transFigure))
    fig.text(0.046, 0.073, footer[0], fontsize=9.1, color=muted)
    fig.text(0.046, 0.036, footer[1], fontsize=9.1, color=muted)
    for fmt in ["png", "pdf"]:
        fig.savefig(ROOT / "figures" / f"{f}.{fmt}", dpi=220, metadata={"Creator": "Matplotlib"})
    fig.savefig(ROOT / "tmp" / f"{f}.png", dpi=92)
    plt.close(fig)


def proxies():
    fig = page(
        "01    /    TRIAL CONTRASTS          " + BOUND,
        "What do plaque loss and infusion reactions tell us?",
        "The answer depends on how closely these measurements track the biological process at an injured vessel.",
    )
    ax = fig.add_axes([0.177, 0.245, 0.288, 0.435])
    ax.set_title("ALZ 4    •    First MRI edema", loc="left")
    p = next(x for x in read("pet_gain", OUT) if x["day"] == "168" and x["reading"] == "center")
    vals = [float(p[k]) * 100 for k in ["aducanumab", "donanemab", "equal_gain_predicted_d"]]
    ax.barh(
        [2, 1, 0], vals, 0.5, color=[blue, teal, "white"], edgecolor=[blue, teal, orange], lw=1.6
    )
    for i, x in enumerate(vals):
        ax.text(
            x + 1.6, 2 - i, f"{x:.1f}%", va="center", weight="bold", color=[blue, teal, orange][i]
        )
    ax.set_yticks(
        [2, 1, 0],
        [
            "Aducanumab\ncurve estimate",
            "Donanemab\ncurve estimate",
            "Donanemab if hazard\nscales with plaque loss",
        ],
    )
    ax.set_xlim(0, 77)
    ax.set_xticks([0, 20, 40, 60])
    ax.grid(axis="x", color=grid, lw=0.8)
    ax.set_xlabel("Day 168 cumulative incidence (%)")
    ax = fig.add_axes([0.624, 0.245, 0.325, 0.435])
    ax.set_title("ALZ 6    •    Conditional immune share", loc="left")
    cases = [(1, 1), (0.9, 0.9), (0.8, 0.8), (0.7, 0.7), (0.6, 0.5)]
    for j, (c, s) in enumerate(cases):
        item = next(
            z
            for z in read("proxy_sets", OUT)
            if z["endpoint"] == "mri24"
            and float(z["relative_gain_floor"]) == c
            and float(z["reaction_sensitivity_floor"]) == s
        )
        l, h = [100 * float(item[k]) for k in ["lower", "upper"]]
        y = 4 - j
        ax.plot([l, h], [y, y], color=teal, lw=3, marker="o", ms=6)
        ax.text((l + h) / 2, y + 0.21, f"{l:.0f}–{h:.0f}%", ha="center", weight="bold", fontsize=9)
    ax.set_xlim(-2, 102)
    ax.set_ylim(-0.45, 4.76)
    ax.set_yticks(range(4, -1, -1), [f"c = {c:.1f},  s = {s:.1f}" for c, s in cases])
    ax.grid(axis="x", color=grid, lw=0.8)
    ax.set_xlabel("Standard arm, share of MRI events at 24 weeks (%)")
    save(
        fig,
        "proxies",
        [
            OBS
            + "  ALZ 4 Fig. 5 and registry PET means. ALZ 6 supplement Tables S9 and S12, Fig. S2. Curve readings are approximate.",
            BOUND
            + "  c bounds relative risk per CL and s is minimum reaction sensitivity. Lines use point inputs. Sampling uncertainty can allow 0–100%.",
        ],
    )


def timing():
    fig = page(
        "02    /    HELD-OUT MRI TIMING          " + SIM,
        "Which mechanism predicts the timing of edema?",
        "A positive difference favors M3. The direction can change when detection is assigned to scheduled visits.",
    )
    ax = fig.add_axes([0.155, 0.24, 0.392, 0.45])
    ax.set_title("ALZ 6    •    Four arms combined", loc="left")
    table = read("timing_scores", OUT)
    for time, co, sym, dy in [("calendar", blue, "o", 0.13), ("visit", orange, "s", -0.13)]:
        rows = [z for z in table if z["versus_M3"] == "M2" and z["time"] == time]
        y = np.arange(7, -1, -1) + dy
        for a, z in zip(y, rows):
            ax.plot([float(z["wide_min"]), float(z["wide_max"])], [a, a], lw=1.7, color=co)
        ax.scatter(
            [float(z["difference"]) for z in rows],
            y,
            c=co,
            s=26,
            marker=sym,
            label="Calendar" if dy > 0 else "Visits",
            zorder=5,
        )
    ax.set_yticks(
        range(7, -1, -1),
        [
            "Reference",
            "4-week visibility",
            "16-week visibility",
            "5% prompt",
            "50% prompt",
            "No PET switch",
            "Final MRI",
            "Extra loss",
        ],
    )
    ax.set_xlim(-4.4, 14.4)
    ax.set_xticks([-4, 0, 4, 8, 12, 14])
    ax.grid(axis="x", color=grid)
    ax.axvline(0, color=ink, lw=1)
    ax.set_xlabel("Timing deviance difference  (M2 − M3)")
    ax.legend(loc="lower right", frameon=False, fontsize=9)
    ax = fig.add_axes([0.634, 0.24, 0.316, 0.45])
    ax.set_title("Standard arm    •    49 MRI cases", loc="left")
    data = [
        z
        for z in read("early_predictions", OUT)
        if z["first"] == "M2" and z["time"] == "calendar" and z["arm"] == "Standard"
    ]
    for i, r in enumerate(data):
        ax.plot(
            [i - 0.22] * 2,
            [float(r[k]) for k in ["count_min", "count_max"]],
            lw=3,
            color=ink,
            marker="_",
            ms=10,
        )
    for j, (field, co, mark, label) in enumerate(
        [
            ("midpoint", ink, "D", "Curve"),
            ("prediction_first", blue, "o", "M2"),
            ("prediction_M3", orange, "s", "M3"),
        ]
    ):
        ax.scatter(
            np.arange(3) + 0.22 * (j - 1),
            [float(z[field]) for z in data],
            marker=mark,
            color=co,
            s=43,
            label=label,
        )
    ax.set_xticks(range(3), ["Through\nday 40", "Days\n41–120", "Later to\nweek 24"])
    ax.set_ylabel("Cases in window")
    ax.set_ylim(0, 30)
    ax.set_xlim(-0.48, 2.48)
    ax.grid(axis="y", color=grid)
    ax.legend(
        loc="upper left", ncol=3, fontsize=9, frameon=False, handlelength=0.9, columnspacing=1.2
    )
    save(
        fig,
        "timing",
        [
            BOUND
            + "  Curve counts use Fig. S2. Black marks give central ranges. Colored lines at left span wider reading and scale assumptions.",
            SIM
            + "  Predictions condition on the MRI total. Lines show sensitivity to digitization. They exclude sampling and fitting uncertainty.",
        ],
    )


def paired():
    fig = page(
        "03    /    MATCHED HUMAN BLOOD SAMPLES          " + BOUND,
        "The CD8 result changes with the denominator",
        "Each line connects one control to one case. The four CD8 subsets are naïve, tissue resident, effector memory and TEMRA.",
    )
    data = read("cd8")
    for j, (field, den, ttl, ylab) in enumerate(
        [
            ("tem", None, "Effector memory", "Recovered cells"),
            ("tem", "cd8_subsets", "Effector memory", "Share of four CD8 subsets (%)"),
            ("temra", "cd8_subsets", "TEMRA", "Share of four CD8 subsets (%)"),
        ]
    ):
        ax = fig.add_axes([0.101 + 0.319 * j, 0.245, 0.208, 0.443])
        ax.set_title(ttl, loc="left")
        ax.set_ylabel(ylab)
        for i, col in enumerate([teal, orange, blue]):
            v = [int(r[field]) * (100 / int(r[den]) if den else 1) for r in data[2 * i : 2 * i + 2]]
            ax.plot([0, 1], v, color=col, lw=2, marker=["o", "s", "^"][i], ms=7)
            offset = ([42, -42, 0] if j == 0 else [-1.7, 1.7, 0] if j == 1 else [0] * 3)[i]
            ax.text(
                1.09,
                v[-1] + offset,
                ["E", "H", "E + H"][i],
                va="center",
                ha="left",
                color=col,
                weight="bold",
            )
        ax.set_ylim(0, 1400 if not den else 70)
        ax.set_xlim(-0.18, 1.56)
        ax.set_xticks([0, 1], ["Control", "Case"])
        ax.grid(axis="y", color=grid)
    save(
        fig,
        "paired",
        [
            PATH
            + "  Johnson et al., Fig. 1 source workbook. E = edema, H = hemorrhagic imaging abnormality. Six donors, three pairs.",
            BOUND
            + "  The smallest possible two-sided exact sign-flip p with three pairs is 0.25. Cell recovery does not measure cells per blood volume.",
        ],
    )


if __name__ == "__main__":
    for d in ("tmp", "figures"):
        (ROOT / d).mkdir(exist_ok=True)
    proxies()
    timing()
    paired()
