"""Visual checks of the primary source contrasts."""

from pathlib import Path

import matplotlib as mpl
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parent
BLUE = "#142E48"
TEAL = "#007570"
RUST = "#AE4D1A"
SLATE = "#50667B"
LINE = "#DBE3EA"
OBS = "[OBSERVED NEURON/PRECLINICAL]"
INF = "[INFERRED BOUND]"
mpl.rcParams.update(
    {
        "font.family": "DejaVu Sans",
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.spines.left": False,
        "axes.edgecolor": LINE,
        "text.color": BLUE,
        "axes.labelcolor": SLATE,
        "ytick.color": SLATE,
        "xtick.color": SLATE,
        "ytick.labelsize": 9,
        "xtick.labelsize": 10,
        "svg.hashsalt": "ps",
        "svg.fonttype": "none",
    }
)


def read(name):
    return pd.read_csv(ROOT / "results" / (name + ".csv"))


def label(fig, x, y, s, size=10, color=BLUE, bold=False, **kw):
    fig.text(
        x,
        y,
        s,
        fontsize=size,
        weight="bold" if bold else "normal",
        color=color,
        va="center",
        **kw,
    )


def write(fig, name):
    out = ROOT / "figures"
    out.mkdir(exist_ok=True)
    fig.savefig(out / (name + ".png"), dpi=186)
    fig.savefig(out / (name + ".svg"), metadata={"Date": None})
    plt.close(fig)


def style(ax):
    ax.yaxis.grid(True, lw=0.8, c=LINE)
    ax.set_axisbelow(True)
    ax.tick_params(axis="both", length=0, pad=6)


def culture():
    d = read("mask_cells")
    fig = plt.figure(figsize=(12, 6.45))
    label(
        fig,
        0.045,
        0.953,
        OBS + "    /    MOUSE HIPPOCAMPAL CULTURES    •    SCOTT-HEWITT ET AL. 2020",
        10,
        TEAL,
        True,
    )
    label(
        fig,
        0.045,
        0.872,
        "PS masking increased spine density and electrical activity",
        20,
        BLUE,
        True,
    )
    label(
        fig,
        0.045,
        0.797,
        "The same pattern was absent with TREM2-deficient microglia. Masking preceded the 24-hour coculture. No amyloid was added.",
        10.6,
        SLATE,
    )
    rng = np.random.default_rng(42)
    for i, (k, title, unit) in enumerate(
        [
            ("spines_per_um", "Spines per µm of dendrite", "dendrites"),
            ("mEPSC_Hz", "Miniature excitatory currents per second", "neurons"),
        ]
    ):
        x0 = 0.082 + 0.482 * i
        ax = fig.add_axes([x0, 0.291, 0.388, 0.385])
        label(fig, x0, 0.724, title, 12.2, BLUE, True)
        ax.set(
            xlim=(-0.6, 3.8),
            ylim=(0, 1.34 if not i else 5.3),
            xticks=[0.48, 2.77],
            xticklabels=["Wild type", "TREM2 deficient"],
        )
        style(ax)
        sub = d[d.metric == k]
        ymax = max(1.34 if i == 0 else 5.3, 1.1 * sub.value.max())
        ax.set_ylim(0, ymax)
        for j, arm in enumerate(["WT", "KO"]):
            for mask, c in [(0, SLATE), (1, TEAL)]:
                x = j * 2.3 + mask * 0.94
                y = sub[(sub.arm == arm) & (sub.masked == mask)].value.to_numpy()
                ax.scatter(
                    x + rng.uniform(-0.24, 0.24, len(y)),
                    y,
                    c=c,
                    s=25,
                    alpha=0.61,
                    edgecolors="white",
                    linewidth=0.45,
                )
                ax.plot([x - 0.31, x + 0.31], [y.mean()] * 2, lw=3.0, c=BLUE, zorder=3)
                ax.text(
                    x,
                    ymax * 0.99,
                    f"{y.mean():.3f}" if i == 0 else f"{y.mean():.2f}",
                    color=c,
                    weight="bold",
                    ha="center",
                    va="top",
                    fontsize=11,
                )
        label(
            fig,
            x0,
            0.204,
            "Points represent " + unit + ". Dark bars show group means.",
            9.6,
            SLATE,
        )
    label(fig, 0.046, 0.138, "●   Unmasked", 10.4, SLATE, True)
    label(fig, 0.202, 0.138, "●   PS masked with annexin V", 10.4, TEAL, True)
    label(
        fig,
        0.046,
        0.064,
        INF
        + "  The outcomes lack shared spine identifiers. Neither measurement follows a previously impaired spine.",
        10,
        BLUE,
    )
    write(fig, "culture")


def amyloid():
    fig = plt.figure(figsize=(12, 7.15))
    label(
        fig,
        0.047,
        0.954,
        OBS
        + "    /    AMYLOID-EXPOSED MOUSE CULTURES    •    RUEDA-CARRASCO ET AL. 2023",
        10,
        TEAL,
        True,
    )
    label(
        fig,
        0.047,
        0.879,
        "Calcium activity remained high when PS was masked",
        20,
        BLUE,
        True,
    )
    label(
        fig,
        0.047,
        0.814,
        "Each thin line represents an experimental block. Thick lines show the mean of three block medians at each time.",
        10.8,
        SLATE,
    )
    b = read("calcium_blocks")
    arms = ["microglia", "microglia_AnnV"]
    for i, (arm, title, c) in enumerate(
        zip(arms, ["Microglia present", "Microglia present, PS masked"], [TEAL, RUST])
    ):
        left = 0.08 + 0.32 * i
        ax = fig.add_axes([left, 0.316, 0.25, 0.36])
        label(fig, left, 0.72, title, 11.3, c, True)
        style(ax)
        ax.set(
            xlim=(-0.22, 2.22),
            ylim=(-1.5, 39.5),
            xticks=[0, 1, 2],
            xticklabels=["0 h", "24 h", "48 h"],
            yticks=range(0, 40, 5),
        )
        v = b[b.arm == arm][["median0", "median24", "median48"]].to_numpy()
        if not i:
            ax.set_ylabel("Calcium transients per minute", labelpad=7)
        for row in v:
            ax.plot(row, lw=1.5, color=c, alpha=0.42, marker="o", ms=4)
        ax.plot(v.mean(0), color=c, marker="o", lw=3.0, ms=7)
        for j, m in enumerate(v.mean(0)):
            ax.text(
                j,
                m + 2.35,
                f"{m:.1f}",
                fontsize=10,
                color=BLUE,
                weight="bold",
                ha="center",
                bbox={
                    "facecolor": "white",
                    "edgecolor": "none",
                    "pad": 0.35,
                    "alpha": 0.85,
                },
            )
    label(fig, 0.714, 0.72, "PS-labeled puncta at 48 h", 11.3, BLUE, True)
    ax = fig.add_axes([0.734, 0.316, 0.217, 0.36])
    ax.set(
        ylim=(0, 6.5),
        xticks=[0, 1],
        xticklabels=["Unmasked", "Masked"],
        xlim=(-0.36, 1.36),
        ylabel="Puncta per 100 µm²",
    )
    style(ax)
    for j, (arm, c) in enumerate(zip(arms, [TEAL, RUST])):
        v = b[b.arm == arm].field_median_2J.to_numpy()
        ax.scatter(
            j + np.array([-0.075, 0, 0.075]),
            v,
            s=40,
            facecolor=c,
            edgecolor="white",
            alpha=0.92,
            zorder=3,
        )
        ax.plot([j - 0.2, j + 0.2], [v.mean()] * 2, lw=2.7, c=BLUE)
        ax.text(
            j, v.max() + 0.28, f"{v.mean():.2f}", weight="bold", ha="center", color=c
        )
    label(
        fig,
        0.046,
        0.218,
        "PS masking began with amyloid exposure. The recording samples changed across visits. The separate puncta counts come from fixed cells.",
        10.2,
        SLATE,
    )
    fig.add_artist(
        plt.Line2D(
            [0.046, 0.952], [0.171, 0.171], transform=fig.transFigure, c=LINE, lw=1
        )
    )
    label(
        fig,
        0.046,
        0.124,
        INF
        + "  The masked group started higher. At 48 h, activity also differed more from its own baseline in all three blocks.",
        9.9,
        BLUE,
    )
    label(
        fig,
        0.046,
        0.065,
        "Calcium fluctuations can reflect dysregulation. They cannot establish restored electrical transmission at a surviving contact.",
        10.2,
        BLUE,
        True,
    )
    write(fig, "amyloid")


def exposure():
    with np.load(ROOT / "imaging/data/images.npz") as data:
        ps = data["ps"]
        ids = data["marked"]
        positions = data["centers"][ids]
        display = data["sums"][1].astype(float) / data["counts"][1]
    fig = plt.figure(figsize=(12, 7.3))
    label(
        fig,
        0.044,
        0.956,
        OBS
        + "    /    MOUSE NEURONS AFTER AMYLOID EXPOSURE    •    RUEDA-CARRASCO ET AL. 2023",
        10,
        TEAL,
        True,
    )
    label(
        fig,
        0.044,
        0.887,
        "PS-marked sites still showed calcium fluctuations",
        20,
        BLUE,
        True,
    )
    label(
        fig,
        0.044,
        0.821,
        "Five locations marked by the authors in a single recording. The same coordinates link the microscopy field and the movie.",
        11,
        SLATE,
    )
    ax = fig.add_axes([0.045, 0.217, 0.316, 0.514])
    ax.imshow(
        ps,
        cmap="gray",
        vmin=np.percentile(ps, 5),
        vmax=np.percentile(ps, 99.8),
        interpolation="nearest",
    )
    ax.axis("off")
    label(fig, 0.045, 0.760, "PSVue intensity  ·  raw field", 11, BLUE, True)
    label(
        fig,
        0.425,
        0.760,
        "Green display intensity  ·  one minute of Movie EV5",
        11,
        BLUE,
        True,
    )
    for i, ((x, y), idx) in enumerate(zip(positions, ids)):
        ax.add_patch(plt.Circle((x, y), 9.5, lw=1.35, fill=False, color="#F9CF57"))
        ax.text(
            x + 14,
            y - 14,
            str(i + 1),
            ha="center",
            va="center",
            weight="bold",
            fontsize=9,
            color="#F9CF57",
            bbox={
                "facecolor": "#0C1928",
                "alpha": 0.9,
                "edgecolor": "none",
                "pad": 1.6,
            },
        )
        a = fig.add_axes([0.448, 0.64 - i * 0.105, 0.501, 0.089])
        a.set(xlim=(0, 60), ylim=(0, 255), yticks=[], xticks=range(0, 61, 10))
        a.tick_params(axis="x", length=0, labelsize=9, pad=3, labelbottom=i == 4)
        a.xaxis.grid(True, lw=0.6, c=LINE)
        a.text(
            -0.046,
            0.48,
            str(i + 1),
            va="center",
            ha="center",
            transform=a.transAxes,
            weight="bold",
            color=BLUE,
        )
        a.plot(np.arange(display.shape[0]) / 10, display[:, idx, 1], lw=0.95, c=TEAL)
    label(fig, 0.70, 0.159, "Time (seconds)", 9.2, SLATE, ha="center")
    label(
        fig,
        0.046,
        0.102,
        "Traces use the same 0–255 display scale and three-pixel-radius regions. The grayscale map clips at the 5th and 99.8th percentiles.",
        9.8,
        SLATE,
    )
    label(
        fig,
        0.046,
        0.05,
        INF
        + "  This field has no documented blockade or later fate. Fluctuations alone cannot establish recovery.",
        10,
        BLUE,
        True,
    )
    write(fig, "live_field")


if __name__ == "__main__":
    exposure()
    culture()
    amyloid()
