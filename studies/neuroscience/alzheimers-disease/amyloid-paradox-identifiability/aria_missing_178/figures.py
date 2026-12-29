"""[IN-SILICO SIMULATION] Rebuild the five figures from local tables."""

import csv
from pathlib import Path

import matplotlib
import numpy as np

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
from matplotlib.ticker import PercentFormatter

ROOT = Path(__file__).resolve().parent
FIG = ROOT / "figures"
FIG.mkdir(exist_ok=True)
ink, mid, grid = "#142E43", "#485E70", "#DDE4E7"
blue, teal, orange, violet, light = "#1467B1", "#007766", "#C34F12", "#784C95", "#8C99A2"
observed = "[OBSERVED HUMAN TRIAL]"
bound = "[INFERRED BOUND]"
sim = "[IN-SILICO SIMULATION]"
colors = {"M1": blue, "M2": orange, "M3": teal, "M4": violet, "M4x": light}
marks = dict(zip(colors, "s^DvP"))
plt.rcParams.update(
    {
        "font.family": "DejaVu Sans",
        "font.size": 10,
        "axes.labelsize": 10,
        "text.color": ink,
        "axes.labelcolor": mid,
        "ytick.color": mid,
        "xtick.color": mid,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.spines.left": False,
        "axes.edgecolor": grid,
        "axes.axisbelow": True,
        "xtick.major.size": 0,
        "ytick.major.size": 0,
        "xtick.major.pad": 7,
        "ytick.major.pad": 6,
        "axes.labelpad": 8,
        "axes.titleweight": "bold",
        "legend.frameon": False,
        "pdf.fonttype": 42,
        "axes.titlepad": 13,
        "legend.fontsize": 9,
    }
)


def data(name, folder="results"):
    with (ROOT / folder / (name + ".csv")).open() as f:
        return list(csv.DictReader(f))


def vals(rows, field):
    return np.array([float(r[field]) for r in rows])


def setup(number, title, subtitle, height=6.05):
    f = plt.figure(figsize=(12, height), facecolor="white")
    f.text(
        0.037,
        1 - 0.30 / height,
        f"FIG. {number:02}     /     ARIA-E     •     DONANEMAB AND RELATED ANTIBODIES",
        size=9,
        weight="bold",
        color=teal,
    )
    f.text(0.037, 1 - 0.68 / height, title, size=18.5, weight="bold")
    f.text(0.037, 1 - 0.96 / height, subtitle, size=9.6, color=mid)
    return f


def title(ax, letter, t):
    ax.set_title(letter + "    " + t, fontsize=12, loc="left")
    ax.grid(axis="y", color=grid, linewidth=0.7)


def export(f, file, foot):
    for i, line in enumerate(foot[::-1]):
        f.text(0.038, (0.17 + 0.19 * i) / f.get_figheight(), line, fontsize=8.65, color=mid)
    f.savefig(FIG / (file + ".pdf"), metadata={"CreationDate": None, "ModDate": None})
    f.savefig(FIG / (file + ".png"), dpi=240)
    (ROOT / "tmp").mkdir(exist_ok=True)
    f.savefig(ROOT / "tmp" / (file + ".png"), dpi=106)
    plt.close(f)


def wilson(p, n):
    d = 1 + 1.96**2 / n
    ctr = (p + 1.96**2 / (2 * n)) / d
    width = 1.96 / d * np.sqrt(p * (1 - p) / n + 1.96**2 / (4 * n * n))
    return np.array([p - ctr + width, ctr + width - p])


def gap():
    f = setup(
        1,
        "How many first episodes fall in the first three infusions?",
        observed
        + "   259 of 444 MRI cases among 2,031 treated participants were recorded by infusion three.",
    )
    a = f.add_axes([0.208, 0.228, 0.319, 0.492])
    b = f.add_axes([0.615, 0.228, 0.349, 0.492])
    x = data("baseline_encodings")
    profiles = [r for r in data("baseline_profiles") if r["profile"] == "MAP+PET+antihypertensive"]
    s = data("surveillance")
    v = [
        259,
        float(x[3]["early"]),
        float(x[4]["early"]),
        float(profiles[0]["expected"]),
        float(profiles[1]["expected"]),
        float(s[1]["expected_cases"]),
        float(s[4]["expected_cases"]),
        float(s[5]["expected_cases"]),
    ]
    labels = [
        "Recorded • pooled",
        "Original 13 groups",
        "Full siderosis crossing",
        "PET + BP + BP medication",
        "Assumed odds cap",
        "Scheduled mass",
        "Mass + both proxies",
        "Equal + both proxies",
    ]
    title(a, "A", "Pooled counts by assumption")
    a.grid(False)
    a.grid(axis="x", color=grid)
    for i, x in enumerate(v):
        c = ink if i == 0 else orange if i == 4 else blue
        a.hlines(-i, 0, x, color=c, lw=2, alpha=0.27)
        a.scatter(x, -i, marker="D" if i == 4 else "o", s=54, c=c, zorder=3)
        a.text(
            x + 10,
            -i,
            f"{x:.0f}" if i == 0 else f"{x:.1f}",
            va="center",
            color=c,
            weight="bold",
            size=9.5,
        )
    a.set(
        yticks=-np.arange(8),
        yticklabels=labels,
        xlim=(0, 310),
        xticks=[0, 50, 100, 150, 200, 250, 300],
        ylim=(-7.55, 0.55),
        xlabel="First MRI cases by infusion 3",
    )
    title(b, "B", "FDA controlled cohort  •  236 cases")
    x = data("baseline_fda", "data")
    y = vals(x, "controlled")
    i = np.arange(1, 20)
    b.bar(i, y, color=[ink if n in [3, 6, 13, 19] else "#7795AD" for n in i], width=0.76)
    for j in [1, 2, 3, 6, 7, 13, 19]:
        b.text(j, y[j - 1] + 2.5, str(int(y[j - 1])), ha="center", size=9, weight="bold")
    b.set(
        xlim=(0.25, 19.75),
        xticks=[1, 3, 6, 9, 13, 16, 19],
        ylim=(0, 117),
        yticks=np.arange(0, 101, 20),
        ylabel="First detected episodes",
        xlabel="Number of prior infusions",
    )
    b.text(
        0.40,
        0.985,
        observed + "\nFDA review, Table 108",
        transform=b.transAxes,
        va="top",
        size=9,
        color=mid,
    )
    export(
        f,
        "01_gap",
        [
            sim
            + "   Blue points show expectations. The two proxies represent scan visibility and treatment stopping.",
            bound
            + "   Orange shows the ceiling with a 3.91-fold odds cap. The FDA controlled cohort overlaps the pooled cohort.",
            observed
            + "   Zimmer et al., Supplement 2, eTables 3 and 10. FDA clinical review, Table 108. Dark bars mark indices 3, 6, 13 and 19.",
        ],
    )


def trial():
    arms = data("tb6", "data")
    loo = data("model_loo")
    f = setup(
        2,
        "Can a model predict an entire trial arm left out of the fit?",
        observed
        + "   TRAILBLAZER-ALZ 6   /   Cumulative ARIA-E in each safety group at weeks 24, 52 and 76.",
        7.55,
    )
    figax = f.subplots(2, 2)
    f.subplots_adjust(left=0.085, right=0.96, top=0.72, bottom=0.17, wspace=0.21, hspace=0.50)
    weeks = [24, 52, 76]
    for j, (ax, r) in enumerate(zip(figax.ravel(), arms)):
        title(
            ax,
            "ABCD"[j],
            ["Standard", "Modified titration", "Dose skipping", "Cmax"][j] + f"   ·   n = {r['n']}",
        )
        n = int(r["n"])
        p = np.array([int(r["e" + str(w)]) for w in weeks]) / n
        err = wilson(p, n)
        ax.errorbar(
            weeks,
            p,
            yerr=err,
            fmt="o-",
            ms=6.5,
            color=ink,
            elinewidth=1.1,
            capsize=3,
            lw=2.3,
            zorder=5,
        )
        for k, m in enumerate(colors):
            row = next(z for z in loo if z["model"] == m and z["held"] == r["arm"])
            pp = np.array([float(row["p" + str(w)]) for w in weeks])
            ax.plot(
                np.array(weeks) + (k - 2) * 1.25,
                pp,
                marker=marks[m],
                lw=1.25,
                ms=5.2,
                color=colors[m],
                ls=["--", "-.", "-", ":", "--"][k],
                alpha=0.94,
            )
        ax.set(
            ylim=(0.05, 0.323),
            xlim=(16, 84),
            xticks=weeks,
            xticklabels=["Week " + str(w) for w in weeks],
            yticks=np.arange(0.05, 0.301, 0.05),
        )
        ax.yaxis.set_major_formatter(PercentFormatter(1, decimals=0))
        if j % 2 == 0:
            ax.set_ylabel("Cumulative ARIA-E")
    handles = [Line2D([], [], marker="o", color=ink, label="Trial")]
    for m, t in zip(colors, ["Frailty", "Immune", "Drainage", "Observation", "Forced late loss"]):
        handles.append(Line2D([], [], marker=marks[m], color=colors[m], label=m + "  " + t))
    f.legend(
        handles=handles,
        ncols=6,
        loc="upper center",
        bbox_to_anchor=(0.50, 0.847),
        columnspacing=1.85,
    )
    export(
        f,
        "02_held_arms",
        [
            sim
            + "   Each colored series predicts an arm using the other three. Horizontal offsets separate overlapping points.",
            bound
            + "   Vertical bars are 95% Wilson intervals for observed proportions. Lines connect landmarks only.",
            observed
            + "   Wang et al., 18-month results, Table 2. Composite MRI or adverse-event outcome.",
        ],
    )


def transport():
    f = setup(
        3,
        "How much does genotype tell us about a second episode?",
        observed
        + "   Connected points in A and circles in B show observed risks. The left panel uses first episodes. The right uses only selected returners.",
    )
    a = f.add_axes([0.085, 0.232, 0.39, 0.49])
    b = f.add_axes([0.589, 0.232, 0.376, 0.49])
    title(a, "A", "Five IgG1 antibody datasets")
    title(b, "B", "Donanemab after resolution")
    x = data("cross_genotype")
    for j, (drug, c, m) in enumerate(
        zip(dict.fromkeys(r["antibody"] for r in x), [orange, blue, teal, violet, mid], "oDs^v")
    ):
        rows = [r for r in x if r["antibody"] == drug]
        xp = np.arange(3) + 0.053 * (j - 2)
        obs = vals(rows, "risk")
        a.plot(xp, obs, color=c, lw=1, alpha=0.55)
        a.scatter(xp, obs, s=39, c=c, marker=m, label=drug, zorder=4)
        a.scatter(
            xp[1:] + 0.015,
            vals(rows, "predicted")[1:],
            marker=m,
            s=44,
            facecolors="white",
            edgecolors=c,
            lw=1.5,
            zorder=3,
        )
    a.legend(loc="upper left", labelspacing=0.32, handletextpad=0.3, borderpad=0.24, fontsize=8.8)
    d = data("recurrence", "data")[:3]
    ret, rec = vals(d, "returned"), vals(d, "recurrence")
    p = rec / ret
    b.errorbar(
        np.arange(3),
        p,
        yerr=wilson(p, ret),
        color=ink,
        capsize=4,
        marker="o",
        ms=7,
        lw=1.25,
        ls="none",
        label="Recorded recurrence",
    )
    rows = data("return")
    b.scatter(
        np.arange(3) - 0.12,
        vals(rows[:3], "full_max"),
        c=orange,
        s=55,
        marker="^",
        label="MRI selection ceiling",
    )
    b.scatter(
        np.arange(3) + 0.12,
        vals(rows[-3:], "held_prediction"),
        facecolors="white",
        edgecolors=blue,
        lw=1.7,
        s=45,
        marker="s",
        label="M1 held-group fit",
    )
    for z in range(3):
        b.text(z, 0.06, f"{rec[z]:.0f}/{ret[z]:.0f}", ha="center", weight="bold", size=9)
    b.legend(loc="upper left", labelspacing=0.34, handletextpad=0.3, borderpad=0.24, fontsize=8.8)
    for ax in [a, b]:
        ax.set(xlim=(-0.28, 2.28), xticks=range(3), ylim=(0, 0.76), xlabel="APOE ε4 copies")
        ax.yaxis.set_major_formatter(PercentFormatter(1, decimals=0))
    a.set_ylabel("Participants with ARIA-E")
    b.set_ylabel("Returners with another ARIA-E episode")
    export(
        f,
        "03_recurrence",
        [
            sim
            + "   Open symbols use each drug’s noncarrier anchor (A) or omit one genotype when fitting repeat exposure (B).",
            bound
            + "   Triangles in B assume full repeat exposure, fixed cell risks and selection only between MRI groups. Bars are 95% Wilson intervals.",
            observed
            + "   Sources in ANTIBODIES.md and Zimmer et al., Supplement 2, eTable 13. Observation periods differ across studies.",
        ],
    )


def stress():
    f = setup(
        4,
        "What makes an apparent mechanism hard to distinguish?",
        sim + "   Two stress tests challenge the four-arm fit and the proposed marker panel.",
    )
    a = f.add_axes([0.085, 0.239, 0.39, 0.486])
    b = f.add_axes([0.588, 0.239, 0.374, 0.486])
    title(a, "A", "Schedule contrast and model error")
    x = data("model_grid")
    diff = 100 * float(data("schedule_bounds")[0]["absolute_rd"])
    a.axvline(diff, ls="--", color=ink, lw=1.3)
    a.text(diff + 0.16, 18, "Trial  −10.0", rotation=90, color=ink, va="bottom", fontsize=9)
    for m, l in zip(["M2", "M3"], ["M2   Immune", "M3   Drainage"]):
        rows = [r for r in x if r["model"] == m]
        a.scatter(
            100 * vals(rows, "rd24"),
            vals(rows, "deviance"),
            label=l,
            s=35,
            c=colors[m],
            edgecolor="white",
            linewidths=0.4,
            marker=marks[m],
            alpha=0.8,
        )
    a.legend(loc="upper left", bbox_to_anchor=(0.14, 0.99))
    a.set(
        xlim=(-11, 4),
        xticks=np.arange(-10, 5, 2),
        ylim=(10, 146),
        ylabel="Four-arm deviance  •  lower is better",
        xlabel="Modified minus standard risk at 24 weeks (points)",
    )
    title(b, "B", "When markers track both pathways")
    x = data("panel_noise")
    for s, c, m in zip([0.02, 0.05, 0.1, 0.2], [blue, teal, orange, violet], "oDs^"):
        rows = [
            r
            for r in x
            if r["scenario"] == "known" and float(r["rho"]) < 1 and float(r["sigma"]) == s
        ]
        b.plot(
            vals(rows, "rho"),
            vals(rows, "dominant_accuracy"),
            marker=m,
            c=c,
            ms=5,
            lw=1.8,
            label=f"Noise σ = {s:.2f}",
        )
    b.set(
        xlim=(-0.03, 1.025),
        ylim=(0.22, 1.025),
        yticks=[0.25, 0.4, 0.55, 0.7, 0.85, 1],
        xlabel="Cross-response coefficient  ρ",
        ylabel="Correctly identified largest amplitude",
    )
    b.legend(loc="lower left", fontsize=8.9)
    b.yaxis.set_major_formatter(PercentFormatter(1, decimals=0))
    export(
        f,
        "04_stress",
        [
            observed
            + "   Dashed line in A shows the observed risk difference in TRAILBLAZER-ALZ 6, Table 2.",
            sim
            + "   Each symbol in A is a feasible pooled timing fit. In B, 10,000 synthetic mixtures per point assume known marker calibration.",
            bound
            + "   At ρ = 1 the response matrix is singular. Values at that boundary are omitted.",
        ],
    )


def repeat():
    from repeat_bound import E, F, N, Q, R, upper_no_second

    f = setup(
        5,
        "What would persistent susceptibility imply for recurrence?",
        bound
        + "   Both exposure clocks allow arbitrary selection of the 315 returners. The minimum effective repeat challenge is unknown.",
    )
    a = f.add_axes([0.09, 0.24, 0.385, 0.48])
    b = f.add_axes([0.593, 0.24, 0.367, 0.48])
    title(a, "A", "Lower limits on expected recurrence")
    title(b, "B", "Sensitivity to missing joint counts")
    a.axhline(1 - Q / R, c=ink, ls="--", lw=1.6)
    a.text(0.52, 0.306, "Recorded  99 / 315", va="top", size=9.4)
    for alpha, label, c, m in [
        (3 / 19, "Equal opportunities", blue, "o"),
        (1.5 / 17.5, "Scheduled mass", teal, "s"),
    ]:
        u = np.linspace(alpha, 1, 100)
        floor = [1 - upper_no_second(N, F, E, alpha, t) / R for t in u]
        a.plot(u, floor, color=c, lw=2.2, label=label)
        a.scatter(u[[0, -1]], np.array(floor)[[0, -1]], marker=m, color=c)
    a.legend(loc="upper left", fontsize=9)
    a.set(
        xlim=(0, 1.05),
        ylim=(0.268, 0.46),
        xlabel="Minimum repeat challenge relative to first course",
        yticks=np.arange(0.28, 0.461, 0.04),
        ylabel="Expected fraction among returners",
    )
    a.yaxis.set_major_formatter(PercentFormatter(1, decimals=0))
    b.axhline(0, color=ink, ls="--", lw=1.3)
    for i, (clock, label, c, m) in enumerate(
        [("equal", "Equal opportunities", blue, "o"), ("mass", "Scheduled mass", teal, "s")]
    ):
        r = [
            x for x in data("repeat_bound_resampling") if x["clock"] == clock and float(x["b"]) == 1
        ]
        y = vals(r, "median")
        b.errorbar(
            np.arange(3) + 0.15 * (i - 0.5),
            y,
            yerr=[y - vals(r, "low"), vals(r, "high") - y],
            fmt=m,
            ms=6,
            lw=1.5,
            capsize=4,
            color=c,
            label=label,
        )
    b.set(
        xlim=(-0.48, 2.48),
        ylim=(-24, 100),
        xticks=[0, 1, 2],
        xticklabels=["31", "126", "216"],
        ylabel="Minimum minus recorded recurrences",
        xlabel="Early cases returning without recurrence",
    )
    b.legend(loc="upper left", fontsize=9, ncols=2, columnspacing=0.8, handletextpad=0.3)
    export(
        f,
        "05_repeat_bound",
        [
            observed
            + "   Zimmer et al., eTable 13. Further exposure after resolution varied. The dashed line in A is a descriptive benchmark.",
            bound
            + "   A assumes unchanged frailty, independent episodes given frailty and comparable detection. Each curve starts at its early share.",
            sim
            + "   B assumes full repeat challenge. Points and bars show medians and central 95% of resamples for three hypothetical overlaps.",
        ],
    )


if __name__ == "__main__":
    gap()
    trial()
    transport()
    stress()
    repeat()
