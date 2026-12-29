"""Static figures are regenerated from the numeric outputs without manual drawing."""

from common import ROOT, data, BOUND, SIM
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

C = ["#087966", "#c74d2f", "#415ea1", "#935291", "#658080"]
ink = "#183341"
S = "[OBSERVED 3D STRUCTURE]"
P = "[OBSERVED BIOCHEMISTRY/PRECLINICAL]"
H = "[OBSERVED HUMAN TRIAL]"
plt.rcParams.update(
    {
        "font.family": "DejaVu Sans",
        "font.size": 10,
        "axes.spines.right": False,
        "axes.spines.top": False,
        "text.color": ink,
        "axes.labelcolor": ink,
        "xtick.color": ink,
        "ytick.color": ink,
        "axes.edgecolor": "#9db0b2",
        "legend.frameon": False,
        "pdf.fonttype": 42,
        "axes.axisbelow": True,
        "lines.linewidth": 2.2,
        "axes.labelpad": 6,
    }
)


def tab(n, sub=""):
    return pd.read_csv(ROOT / sub / "results" / (n + ".csv"))


def new(index, title):
    fig, ax = plt.subplots(2, 2, figsize=(12, 8.5))
    fig.subplots_adjust(left=0.107, right=0.965, top=0.796, bottom=0.112, wspace=0.31, hspace=0.69)
    fig.text(
        0.055,
        0.949,
        f"ALZHEIMER’S DISEASE     /     MECHANISM LABORATORY                                      {index:02}   —   05",
        color=C[0],
        size=10,
        weight="bold",
    )
    fig.text(0.055, 0.888, title, size=20, weight="bold")
    return fig, ax.flatten()


def head(a, title, i, tag=SIM, grid="y"):
    a.text(0, 1.14, chr(i + 65) + "   " + title, transform=a.transAxes, weight="bold", size=12)
    a.text(0, 1.045, tag, transform=a.transAxes, color="#5a777e", size=8, weight="bold")
    if grid:
        a.grid(axis=grid, color="#e1e9e9", lw=0.8)


def save(f, name, msg, tag=BOUND):
    f.text(0.055, 0.028, tag + "  " + msg, size=9, color="#36565c")
    for ext in ["png", "pdf"]:
        f.savefig(
            ROOT / "figures" / (name + "." + ext),
            dpi=250,
            metadata={"CreationDate": None, "ModDate": None} if ext == "pdf" else {},
        )
    plt.close(f)


def bars(a, x, y, colors=C, d=1):
    a.bar(x, y, color=colors, width=0.68)
    a.set_ylim(0, max(y) * 1.24)
    for i, v in enumerate(y):
        a.text(i, v + max(y) * 0.045, f"{v:.{d}f}", ha="center", size=10)


def structure():
    f, (a, b, c, d) = new(1, "Structural contacts constrain possible mechanisms")
    t = tab("channels", "channel").set_index("model")
    head(a, "Gate span changes with state", 0, S)
    bars(
        a,
        ["Closed\n9O1M", "Active\n9O1N", "Apo\n9O1I", "Channel\n5OYB"],
        t.loc[["9O1M", "9O1N", "9O1I", "5OYB"]].gate_A.values,
        d=2,
    )
    a.set_ylabel("Side-chain gap  (Å)")
    t = tab("ps_patch", "interfaces").set_index("n")
    head(b, "TREM2 and the PS head group", 1, S)
    bars(
        b,
        ["His67", "Asn68", "Arg47", "Lys48", "Arg62"],
        t.loc[[67, 68, 47, 48, 62]].min_head_A.values,
        [C[0]] * 2 + [C[4]] * 3,
        2,
    )
    b.axhline(4, xmin=0.39, xmax=1, ls="--", lw=1, c=ink)
    b.set_ylabel("Nearest heavy atom  (Å)")
    t = tab("filament_summary", "interfaces")
    head(c, "Amyloid surface · Lys16 through Val24", 2, BOUND)
    y = t.groupby(["form", "layer"]).k16_v24_ratio.mean()
    bars(
        c,
        ["I · inner", "II · inner", "I · end", "II · end"],
        [100 * y[i, j] for j in ("interior", "end") for i in ["I", "II"]],
        [C[0], C[2]] * 2,
    )
    c.set_ylabel("Exposed vs isolated chain  (%)")
    head(d, "APOE · charge and assay disagreement", 3)
    t = tab("apo_assay_challenges", "interfaces").query("site=='helix' and salt_scenario_M==.15")
    vals = np.log2([t.monoanion_ratio.iat[0], *t.ratio_Ch_E3])
    d.bar(["Charge proxy", *t.method], vals, color=[C[2], C[1], C[0]], width=0.56)
    d.set_ylabel("log₂ (Christchurch / E3 Kd)")
    d.axhline(0, c=ink, lw=0.8)
    d.set_ylim(-1.3, 3.8)
    for i, v in enumerate(vals):
        d.text(i, v + (0.14 if v > 0 else -0.34), f"{2**v:.2f}×", ha="center")
    save(
        f,
        "01_structure",
        "Panel D compares a one-charge approximation with two heparin assays. Neither assay measures neuronal tau uptake.",
    )


def tissue():
    f, (a, b, c, d) = new(2, "The two genes tell different stories across cell types")
    t = tab("regions", "tissue")
    t = t[t.r.notna()]
    for i, (ax, key) in enumerate([(a, "ANO3"), (b, "ITPR1")]):
        v = t[t.feature == key].sort_values("region")
        head(ax, key + " and relative subtype decline", i, BOUND)
        ax.axhline(0, color=ink, lw=0.8)
        ax.vlines(v.region, v.boot_lo, v.boot_hi, color=C[i], lw=1.5)
        ax.scatter(v.region, v.r, color=C[i], s=35)
        ax.set_ylim(-1, 1)
        ax.set_ylabel("Rank correlation + donor interval")
        ax.tick_params(axis="x", labelsize=9)
    head(c, "ROSMAP · donor-split prefrontal test", 2, BOUND)
    t = tab("pfc", "tissue")
    for i, key in enumerate(["ANO3", "ITPR1", "joint"]):
        v = t[t.feature == key]
        c.bar(np.arange(3) + 0.22 * (i - 1), v.r, width=0.21, color=C[i], label=key)
    c.set_xticks(range(3), t[t.feature == "ANO3"].pool)
    c.set_ylim(-0.86, 0.94)
    c.axhline(0, c=ink, lw=0.8)
    c.legend(ncol=3, loc="upper center", fontsize=9)
    c.set_ylabel("Rank correlation")
    head(d, "Braak V · no dementia vs dementia", 3, BOUND, "x")
    t = tab("resilience", "tissue")
    keys = ["SLC1A2", "SLC1A3", "C3", "GFAP", "APOE"]
    for i, pool in enumerate(["Astrocyte", "Micro-PVM"]):
        z = t[t.pool == pool].set_index("feature").loc[keys]
        y = np.arange(5) + 0.12 * (i - 0.5) * 2
        d.errorbar(
            z.ratio,
            y,
            xerr=[z.ratio - z.lower, z.upper - z.ratio],
            fmt="o",
            ms=4,
            c=C[i],
            label=pool,
            lw=1.5,
        )
    d.set_yticks(range(5), keys)
    d.axvline(1, c=ink, lw=1)
    d.set_xscale("log", base=2)
    d.set_xticks([0.25, 0.5, 1, 2, 4], ["¼", "½", "1", "2", "4"])
    d.set_ylim(-0.7, 5.75)
    d.legend(loc="upper center", ncol=2, fontsize=9)
    d.set_xlabel("Adjusted RNA ratio and 95% interval")
    save(
        f,
        "02_tissue",
        "The hippocampus had too few qualifying subtypes. Regions share donors. Tissue RNA cannot measure engulfment.",
    )


def circuit():
    f, (a, b, c, d) = new(3, "Local calcium, lipid exposure and network activity")
    t = tab("pulses")
    head(a, "Local calcium under repeated input", 0)
    head(b, "Exposure of phosphatidylserine", 1)
    for i, (key, name) in enumerate(
        [("reference", "Reference"), ("M146L", "M146L proxy"), ("no_ano_lipid", "No direct ANO3")]
    ):
        z = t[t.arm == key]
        if i != 2:
            q = z[z.sec <= 480]
            a.plot(q.sec / 60, q.ca, label=name, color=C[i])
        b.plot(z.sec / 60, 100 * z.ps, label=name, color=C[i], lw=1.25)
    a.set(xlabel="Time  (min)", ylabel="Excess calcium  (µM)", ylim=(0, 2.85))
    b.set(xlabel="Time  (min)", ylabel="PS outside  (%)", ylim=(0, 22))
    a.legend(ncol=2, loc="upper center", fontsize=9)
    b.legend(ncol=3, loc="upper center", fontsize=8)
    head(c, "PS recognition · effect of ambient APOE", 2)
    z = tab("competition").query("apo=='E4' and ab_nM==24 and apo_nM>0 and (penalty==2 or r47==0)")
    for i, (k, o, n) in enumerate(
        [(0, 0, "Independent"), (0, 1, "Exclusive"), (1, 1, "Exclusive + R47H")]
    ):
        r = z[(z.r47 == k) & (z.overlap == o)]
        c.semilogx(r.apo_nM, 100 * r.ps_occ, "o-", label=n, c=C[i])
    c.legend(fontsize=9)
    c.set_ylim(0, 115)
    c.set(xlabel="Free APOE4 scenario  (nM)", ylabel="PS occupancy  (%)")
    head(d, "What happens after recognition is blocked?", 3)
    v = tab("circuit")
    for i, (k, n) in enumerate(
        [
            ("reference", "Reference"),
            ("block", "Blocked"),
            ("astro_both", "EAAT2 + lower C3"),
            ("combination", "Clearance + brake"),
        ]
    ):
        r = v[v.arm == k]
        d.plot(r.hour - 0.5, r.activity_start, label=n, c=C[i])
    d.set(xlabel="Hours", ylabel="Excess activity index", ylim=(0, 2.9))
    d.legend(ncol=2, fontsize=8.5, loc="upper center")
    save(
        f,
        "03_circuit",
        "The familial channel proxy comes from lymphoblasts. The PS response and circuit rates are hypothetical.",
        SIM,
    )


def spread():
    f, (a, b, c, d) = new(4, "A tau threshold in the model and a clinical stress test")
    u = tab("threshold").query("apo=='E3'")
    head(a, "Self-amplification at fixed activity", 0)
    for i, (act, t) in enumerate(u.groupby("activity")):
        a.plot(t.release, t.r0, c=C[i], label=f"Excess {act:.1f}")
    a.axhline(1, ls="--", lw=1, c=ink)
    a.legend(fontsize=9)
    a.set(xlabel="Release multiplier", ylabel="Tau reproduction number")
    head(b, "After external seeding stops", 1)
    u = tab("withdrawal").query("graph=='structural' and source==0")
    for i, (r, t) in enumerate(u.groupby("r0")):
        b.semilogy(t.year, t.total / 0.01, label=f"R₀ = {r:g}", c=C[i])
    b.legend(fontsize=9, loc="upper left")
    b.set(xlabel="Model years", ylabel="Burden / initial burden")
    head(c, "E/I braking · HOPE4MCI", 2, H, "x")
    t = data("trials").query("study=='HOPE4MCI'")
    c.errorbar(
        t.estimate,
        [2, 1, 0],
        xerr=[t.estimate - t.lo, t.hi - t.estimate],
        fmt="o",
        c=C[0],
        capsize=4,
        ms=7,
    )
    c.set_yticks([2, 1, 0], ["All", "ε4−", "ε4+"])
    c.axvline(0, c=ink, lw=1)
    c.set_ylim(-0.7, 2.7)
    c.set_xlabel("CDR-SB difference and 95% interval")
    head(d, "CLARITY · one endpoint calibration", 3)
    t = tab("time_test")
    d.fill_between(t.week, t.lo, t.hi, color="#e0eeed", label="Trial interval")
    d.scatter(t.week, t.observed, c=ink, zorder=4, label="Observed")
    d.plot(t.week, t.coupled, color=C[1], label="Coupled")
    d.plot(t.week, t.delayed, color=C[2], ls="--", label="Delayed")
    d.set(xlabel="Weeks", ylabel="Placebo minus treated  (CDR-SB)", ylim=(-0.08, 0.75))
    d.legend(fontsize=8.6, ncol=2, loc="upper left")
    save(
        f,
        "04_spread",
        "Panel D uses the week 79 contrast and the observed placebo course. Both models fit the six marginal intervals.",
    )


def diagnostic():
    f, (a, b, c, d) = new(5, "What a high simulated AUROC can hide")
    t = tab("curves")
    v = tab("roc")
    for i, (task, panel, ax, left, title) in enumerate(
        [
            ("A", "dMRI+PET+NfL", a, c, "Neural contribution to MRI loss"),
            ("B", "PET+ratio+FC", b, d, "Erased versus silent memory"),
        ]
    ):
        head(ax, title, i)
        z = v[(v.task == task) & (v.panel == panel)].set_index("scenario")
        q = t[(t.task == task) & (t.panel == panel)]
        for j, (s, name) in enumerate([("reference", "Reference"), ("twins", "Hidden difference")]):
            r = q[q.scenario == s]
            ax.plot(r.fpr, r.tpr, c=C[j], label=f"{name}   {z.loc[s, 'auc']:.3f}")
        ax.plot([0, 1], [0, 1], c=ink, ls=":", lw=1)
        ax.set(xlabel="False positive rate", ylabel="True positive rate")
        ax.legend(loc="lower right", fontsize=9)
        head(left, "Stress tests · " + panel.replace("+", " + "), i + 2)
        names = ["reference", "weak", "noisy", "occupancy", "reverse", "twins"]
        z = z.loc[names]
        g = np.arange(len(names))
        left.scatter(g, z.auc, c=C[0], s=46, label="AUROC")
        left.scatter(g, z.fpr, c=C[1], s=44, marker="D", label="False positives")
        left.set_ylim(0, 1.14)
        left.set_xticks(g, ["Ref.", "Weak", "Noise", "Binding", "Shift", "Twins"], fontsize=9)
        left.axhline(0.5, ls=":", color=ink, lw=1)
        left.legend(ncol=2, fontsize=9, loc="upper center")
    save(
        f,
        "05_diagnostics",
        "Thresholds were frozen before testing. Twins share measurement distributions across classes. No human labels were used.",
        SIM,
    )


def build():
    for fun in [structure, tissue, circuit, spread, diagnostic]:
        fun()


if __name__ == "__main__":
    build()
