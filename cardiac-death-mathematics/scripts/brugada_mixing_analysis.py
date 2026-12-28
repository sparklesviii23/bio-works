"""Empirical human B15/B16a evaluation on auto.xlsx plus explicitly labeled
synthetic biophysical calibration and power benchmark for B15 (H_6 ray-vs-interior)
and B16b (algebraic mixing-slope recovery). Research use only."""
from pathlib import Path
import argparse
import collections
import datetime as dt
import hashlib
import itertools
import json
import xml.etree.ElementTree as ET
import zipfile

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
import openpyxl
from openpyxl.utils import range_boundaries

ROOT = Path(__file__).resolve().parents[1]
FILE = ROOT / 'data/zenodo/raw/auto.xlsx'
OUT_JSON = ROOT / 'results/brugada_mixing_analysis.json'
OUT_PDF = ROOT / 'figures/brugada_mixing_calibration.pdf'
OUT_PNG = ROOT / 'figures/brugada_mixing_calibration.png'
EXPECTED_SHA = '7925b1af83cf2aff38370c854d5eb4fb65c5dedb39a551920c5aec493cb9e083'
EXPECTED_MD5 = 'ac50d71ef791c744e63cbd74ff75861b'
SEED = 62493
BASIS = [(0, 0), (1, 0), (0, 1), (2, 0), (1, 1), (0, 2)]


def load_obs():
    if not FILE.exists():
        raise SystemExit(f'Missing research workbook: {FILE}')
    raw = FILE.read_bytes()
    sha = hashlib.sha256(raw).hexdigest()
    md5 = hashlib.md5(raw).hexdigest()
    if sha != EXPECTED_SHA or md5 != EXPECTED_MD5:
        raise ValueError(f'Checksum mismatch: sha={sha}, md5={md5}')
    with zipfile.ZipFile(FILE) as z:
        tree = ET.fromstring(z.read('xl/worksheets/sheet1.xml'))
    wb = openpyxl.load_workbook(FILE, read_only=True, data_only=True).worksheets[0]
    rows = list(wb.values)
    col_map = {}
    cur_g = None
    for j in range(len(rows[0])):
        if rows[0][j] is not None:
            cur_g = rows[0][j]
        if j < 30:
            col_map[('META', rows[2][j])] = j
        else:
            col_map[(cur_g, rows[1][j])] = j
    merged = {}
    for m in tree.iter():
        if not m.tag.endswith('mergeCell'):
            continue
        j, a, k, b = range_boundaries(m.attrib['ref'])
        if j > 2:
            continue
        for i in range(a + 1, b + 1):
            merged[i, j] = rows[a - 1][j - 1]

    def g(r, grp, ld):
        return r[col_map[(grp, ld)]]

    obs = collections.defaultdict(lambda: collections.defaultdict(list))
    for i, r in enumerate(rows[3:], 4):
        code = merged.get((i, 1), r[0])
        date = merged.get((i, 2), r[1])
        when = dt.datetime.fromisoformat(date + 'T' + r[29])
        qm, qtm, hr = g(r, 'META', 'meanqrsdur'), g(r, 'META', 'meanqtint'), g(r, 'META', 'meanventrate')
        s1, s3 = g(r, 'st80', 'V1'), g(r, 'st80', 'V3')
        t1, t3 = g(r, 'tamp', 'V1'), g(r, 'tamp', 'V3')
        key = hashlib.sha256(f'cardiac-MIX-v3/{code}'.encode()).hexdigest()
        obs[key][when.date()].append({
            'qrs_mean': float(qm) if qm > 0 else np.nan,
            'jt_mean': float(qtm - qm) if (qtm > 0 and qm > 0) else np.nan,
            'st80_v1v3': float(s1 - s3),
            'tamp_v1v3': float(t1 - t3),
            'hr': float(hr) if hr > 0 else np.nan,
        })
    return [obs[k] for k in sorted(obs)], dict(sha256=sha, md5=md5)


def person_cross_moments(A, R):
    """Precompute per-person raw cross-visit products for all (a,b) with 0<=a+b<=4.
    Shape: dict[(a,b)] -> 1D array of length n."""
    # Distinct-visit U-statistic per person for raw (A, R)
    n = A.shape[0]
    moms = {(0, 0): np.ones(n)}
    for a in range(5):
        for b in range(5 - a):
            if a == 0 and b == 0:
                continue
            k = a + b
            acc = np.zeros(n)
            cnt = 0
            for tup in itertools.permutations(range(4), k):
                prod = np.ones(n)
                for idx in tup[:a]:
                    prod *= A[:, idx]
                for idx in tup[a:]:
                    prod *= R[:, idx]
                acc += prod
                cnt += 1
            moms[(a, b)] = acc / cnt
    return moms


def h6_from_raw_means(raw):
    """Build standardized 6x6 H6 from dict of raw cross-visit expectations E[A^a R^b]."""
    mA, mR = raw[(1, 0)], raw[(0, 1)]
    # Central cross-moments E[(A-mA)^a (R-mR)^b] via binomial expansion
    # Only need a+b <= 4
    comb = {(0, 0): 1, (1, 0): 1, (1, 1): 1, (2, 0): 1, (2, 1): 2, (2, 2): 1,
            (3, 0): 1, (3, 1): 3, (3, 2): 3, (3, 3): 1,
            (4, 0): 1, (4, 1): 4, (4, 2): 6, (4, 3): 4, (4, 4): 1}
    cent = {}
    for a in range(5):
        for b in range(5 - a):
            val = 0.0
            for i in range(a + 1):
                ca = comb[(a, i)] * ((-mA) ** (a - i))
                for j in range(b + 1):
                    val += ca * comb[(b, j)] * ((-mR) ** (b - j)) * raw[(i, j)]
            cent[(a, b)] = val
    vA, vR = cent[(2, 0)], cent[(0, 2)]
    if vA <= 0 or vR <= 0:
        return None
    sA, sR = np.sqrt(vA), np.sqrt(vR)
    H = np.zeros((6, 6))
    for i, (a1, b1) in enumerate(BASIS):
        for j, (a2, b2) in enumerate(BASIS):
            a, b = a1 + a2, b1 + b2
            H[i, j] = cent[(a, b)] / ((sA ** a) * (sR ** b))
    vals, vecs = np.linalg.eigh(H)
    return H, vals, vecs, sA, sR


def compute_h6(A, R):
    """Compute standardized 6x6 cross-visit quadratic moment matrix H6 from (n,4) arrays."""
    pm = person_cross_moments(A, R)
    raw = {k: float(v.mean()) for k, v in pm.items()}
    res = h6_from_raw_means(raw)
    if res is None:
        return None
    return res[0], res[1], res[2]


def boot_lmin_h6(A, R, rng, n_boot):
    """Fast vectorized bootstrap of lambda_min(H6) using precomputed per-person moments."""
    pm = person_cross_moments(A, R)
    keys = list(pm.keys())
    mat = np.column_stack([pm[k] for k in keys])  # (n, 15)
    n = mat.shape[0]
    ix = rng.integers(n, size=(n_boot, n))
    means = mat[ix].mean(axis=1)  # (n_boot, 15)
    out = []
    for row in means:
        raw = dict(zip(keys, row))
        res = h6_from_raw_means(raw)
        if res is not None:
            out.append(float(res[1][0]))
    return np.array(out)


def recover_slopes_from_nullvec(q):
    """B16b: Recover the two column ratios (dR/dA for col 1, dA/dR for col 2) from q3,q4,q5."""
    q3, q4, q5 = float(q[3]), float(q[4]), float(q[5])
    disc = q4 * q4 - 4.0 * q3 * q5
    if disc < 0 or abs(q5) < 1e-12:
        return None
    # Roots of q5 * s^2 + q4 * s + q3 = 0 are the two ray slopes dR/dA
    sd = np.sqrt(disc)
    s_a = (-q4 - sd) / (2.0 * q5)
    s_b = (-q4 + sd) / (2.0 * q5)
    return sorted([float(s_a), float(s_b)])


def run_synthetic_benchmark(rng):
    """Explicitly labeled synthetic biophysical benchmark (NOT human data).
    Mixing matrix M = [[1.0, 0.25], [0.35, 1.0]] (det = 0.9125, slopes dR/dA = 0.35 and 4.0)."""
    M = np.array([[1.0, 0.25], [0.35, 1.0]])
    true_ray_slopes = sorted([M[1, 0] / M[0, 0], M[1, 1] / M[0, 1]])  # [0.35, 4.0]
    noise_sd = 0.30  # realistic ~10-15% noise-to-signal per visit + shared same-visit error
    n_grid = [60, 150, 300, 600, 1200]
    n_trials = 200
    n_boot = 250

    def sim_panel(n, mode):
        if mode == 'pure':
            # Continuous-severity disjoint subgroups: u*v == 0 everywhere
            grp = rng.integers(0, 2, size=n)
            sev = rng.gamma(shape=2.0, scale=0.8, size=n)
            u = np.where(grp == 0, sev, 0.0)
            v = np.where(grp == 1, sev, 0.0)
        else:
            # Independent 2D coexistence: u > 0 and v > 0 everywhere
            u = rng.gamma(shape=2.0, scale=0.8, size=n)
            v = rng.gamma(shape=2.0, scale=0.8, size=n)
        zA = M[0, 0] * u + M[0, 1] * v
        zR = M[1, 0] * u + M[1, 1] * v
        # 4 conditionally independent visits with strong shared same-visit fiducial error
        shared = rng.normal(0.0, noise_sd, size=(n, 4))
        A = zA[:, None] + shared + rng.normal(0.0, noise_sd, size=(n, 4))
        R = zR[:, None] - 0.8 * shared + rng.normal(0.0, noise_sd, size=(n, 4))
        return A, R

    power_rows = []
    slope_recovery_rows = []
    for n in n_grid:
        fp_count = 0
        tp_count = 0
        lmin_pure_list = []
        lmin_coex_list = []
        slope_errs = []
        for _ in range(n_trials):
            # Coexistence trial: reject pure null if 95% lower bootstrap bound of lambda_min > 0
            Ac, Rc = sim_panel(n, 'coex')
            res_c = compute_h6(Ac, Rc)
            if res_c is not None:
                lmin_coex_list.append(float(res_c[1][0]))
                if res_c[1][0] > 0:
                    bl = boot_lmin_h6(Ac, Rc, rng, n_boot)
                    if len(bl) and np.quantile(bl, 0.05) > 0:
                        tp_count += 1
            # Pure-subgroup trial: check false positive rate AND B16b slope recovery!
            Ap, Rp = sim_panel(n, 'pure')
            res_p = compute_h6(Ap, Rp)
            if res_p is not None:
                lmin_pure_list.append(float(res_p[1][0]))
                if res_p[1][0] > 0:
                    bl = boot_lmin_h6(Ap, Rp, rng, n_boot)
                    if len(bl) and np.quantile(bl, 0.05) > 0:
                        fp_count += 1
                # Recover mixing slopes in original (unstandardized) coordinates
                muA, muR = float(Ap.mean()), float(Rp.mean())
                WA, WR = Ap - muA, Rp - muR
                sA = np.sqrt(float(np.mean([np.mean(WA[:, i] * WA[:, j]) for i in range(4) for j in range(i + 1, 4)])))
                sR = np.sqrt(float(np.mean([np.mean(WR[:, i] * WR[:, j]) for i in range(4) for j in range(i + 1, 4)])))
                q_std = res_p[2][:, 0]
                # Rescale standardized quadratic coefficients back to raw (A, R) slopes
                q_raw = np.array([q_std[0], q_std[1] / sA, q_std[2] / sR,
                                  q_std[3] / (sA * sA), q_std[4] / (sA * sR), q_std[5] / (sR * sR)])
                sl = recover_slopes_from_nullvec(q_raw)
                if sl is not None:
                    # Relative error on the cross-talk ratio s1 = gammaR/betaA (0.35) and s2 = gammaA/betaR (0.25 = 1/4.0)
                    err1 = abs(sl[0] - 0.35)
                    err2 = abs((1.0 / sl[1]) - 0.25) if abs(sl[1]) > 1e-6 else np.nan
                    if np.isfinite(err2):
                        slope_errs.append(0.5 * (err1 + err2))
        power_rows.append(dict(
            n=n,
            coex_power_alpha05=float(tp_count / n_trials),
            pure_fpr_alpha05=float(fp_count / n_trials),
            median_lmin_coex=float(np.median(lmin_coex_list)),
            median_lmin_pure=float(np.median(lmin_pure_list)),
        ))
        slope_recovery_rows.append(dict(
            n=n,
            valid_recoveries=int(len(slope_errs)),
            median_crosstalk_abs_err=float(np.median(slope_errs)) if slope_errs else np.nan,
            iqr_crosstalk_abs_err=[float(np.quantile(slope_errs, 0.25)),
                                   float(np.quantile(slope_errs, 0.75))] if slope_errs else [np.nan, np.nan],
        ))
    return dict(
        label='SYNTHETIC_BIOPHYSICAL_BENCHMARK_NOT_HUMAN_DATA',
        true_mixing_matrix=M.tolist(),
        true_crosstalk_ratios=dict(gammaR_over_betaA=0.35, gammaA_over_betaR=0.25),
        true_ray_slopes=true_ray_slopes,
        visit_noise_sd=noise_sd,
        n_trials=n_trials,
        n_boot=n_boot,
        power_curve=power_rows,
        b16b_slope_recovery=slope_recovery_rows,
    )


def analyze():
    ordered, src = load_obs()
    rng = np.random.default_rng(SEED)

    # 1. Human B16a: within-person heart-rate perturbation slopes (cluster bootstrap over people)
    hr_rows = []
    for feat, label in [('qrs_mean', 'Mean QRS'), ('jt_mean', 'Mean JT'),
                        ('st80_v1v3', 'ST80 (V1−V3)'), ('tamp_v1v3', 'T-amp (V1−V3)')]:
        per_person = []
        for dmap in ordered:
            pts = []
            for d in sorted(dmap):
                vh = [f['hr'] for f in dmap[d] if np.isfinite(f['hr']) and np.isfinite(f[feat])]
                vf = [f[feat] for f in dmap[d] if np.isfinite(f['hr']) and np.isfinite(f[feat])]
                if vh:
                    pts.append((float(np.median(vh)), float(np.median(vf))))
            if len(pts) >= 2:
                arr = np.array(pts)
                per_person.append((arr[:, 0] - arr[:, 0].mean(), arr[:, 1] - arr[:, 1].mean()))

        def slope_r(plist):
            dh = np.concatenate([x[0] for x in plist])
            df = np.concatenate([x[1] for x in plist])
            sl = float(np.sum(dh * df) / np.sum(dh * dh))
            rw = float(np.corrcoef(dh, df)[0, 1])
            return sl, rw, len(dh)

        sl, rw, n_obs = slope_r(per_person)
        b_sl, b_rw = [], []
        for _ in range(2000):
            ix = rng.integers(len(per_person), size=len(per_person))
            bs, br, _ = slope_r([per_person[k] for k in ix])
            b_sl.append(bs)
            b_rw.append(br)
        hr_rows.append(dict(
            feature=feat,
            label=label,
            n_people=len(per_person),
            n_day_obs=n_obs,
            slope_per_bpm=dict(estimate=sl, ci95=[float(np.quantile(b_sl, 0.025)), float(np.quantile(b_sl, 0.975))]),
            within_r=dict(estimate=rw, ci95=[float(np.quantile(b_rw, 0.025)), float(np.quantile(b_rw, 0.975))]),
        ))
    # Cross-talk ratio from HR perturbation: delta(QRS)/delta(JT)
    hr_by = {r['feature']: r for r in hr_rows}
    hr_crosstalk_qrs_over_jt = hr_by['qrs_mean']['slope_per_bpm']['estimate'] / hr_by['jt_mean']['slope_per_bpm']['estimate']

    # 2. Human B15: 6x6 quadratic-cone moment matrix H6 on n=59 four-day patients
    h6_rows = []
    for fA, fR, label in [('qrs_mean', 'jt_mean', 'Mean QRS vs\nMean JT'),
                          ('qrs_mean', 'tamp_v1v3', 'Mean QRS vs\nT-amp (V1−V3)'),
                          ('qrs_mean', 'st80_v1v3', 'Mean QRS vs\nST80 (V1−V3)')]:
        A4, R4 = [], []
        for dmap in ordered:
            ds = sorted(dmap)
            meds = []
            for d in ds:
                vA = [f[fA] for f in dmap[d] if np.isfinite(f[fA])]
                vR = [f[fR] for f in dmap[d] if np.isfinite(f[fR])]
                if vA and vR:
                    meds.append((float(np.median(vA)), float(np.median(vR))))
            if len(meds) >= 4:
                idx = np.linspace(0, len(meds) - 1, 4).round().astype(int)
                A4.append([meds[k][0] for k in idx])
                R4.append([meds[k][1] for k in idx])
        A4, R4 = np.array(A4), np.array(R4)
        _, eigs, _ = compute_h6(A4, R4)
        b_lmin = boot_lmin_h6(A4, R4, rng, 2000)
        h6_rows.append(dict(
            fA=fA,
            fR=fR,
            label=label,
            n4=int(len(A4)),
            eigenvalues=[float(x) for x in eigs],
            lambda_min=dict(
                estimate=float(eigs[0]),
                ci95=[float(np.quantile(b_lmin, 0.025)), float(np.quantile(b_lmin, 0.975))],
            ),
            p_boot_pos=float(np.mean(np.array(b_lmin) > 0)),
        ))

    # 3. Synthetic biophysical benchmark (explicitly labeled synthetic)
    synth = run_synthetic_benchmark(np.random.default_rng(SEED + 1))

    report = dict(
        kind='brugada_mixing_matrix_and_h6_analysis',
        human_source=dict(doi='10.5281/zenodo.3465811', version='v2', **src),
        seed=SEED,
        human_b16a_hr_perturbation=dict(
            features=hr_rows,
            implied_qrs_to_jt_crosstalk_ratio=float(hr_crosstalk_qrs_over_jt),
        ),
        human_b15_h6=h6_rows,
        synthetic_benchmark=synth,
    )
    OUT_JSON.write_text(json.dumps(report, indent=2, allow_nan=False) + '\n')
    print(f'Wrote {OUT_JSON}')
    return report


def make_figure(report):
    plt.rcParams.update({
        'font.family': 'sans-serif',
        'font.size': 8,
        'axes.titlesize': 9,
        'axes.titleweight': 'bold',
        'axes.labelsize': 8,
        'axes.spines.top': False,
        'axes.spines.right': False,
    })
    fig, axes = plt.subplots(1, 3, figsize=(11.2, 3.55), dpi=300)
    fig.subplots_adjust(left=0.06, right=0.985, top=0.83, bottom=0.21, wspace=0.38)

    # Panel A: Synthetic B15 power curve vs sample size n
    ax = axes[0]
    pw = report['synthetic_benchmark']['power_curve']
    ns = [r['n'] for r in pw]
    tp = [100 * r['coex_power_alpha05'] for r in pw]
    fp = [100 * r['pure_fpr_alpha05'] for r in pw]
    ax.plot(ns, tp, 'o-', color='#1b6ca8', lw=1.8, ms=5, label='Coexistence power (B15)')
    ax.plot(ns, fp, 's--', color='#c0392b', lw=1.4, ms=4.5, label='Pure-subgroup FPR')
    ax.axhline(80, color='#555555', ls=':', lw=0.9)
    ax.axvline(59, color='#888888', ls='--', lw=0.9)
    ax.text(78, 82, '80% power', fontsize=6.5, color='#555555')
    ax.text(75, 16, 'Human $n=59$', fontsize=6.5, color='#666666')
    ax.set_xscale('log')
    ax.set_xticks(ns)
    ax.set_xticklabels([str(x) for x in ns])
    ax.set_ylim(-4, 105)
    ax.set_xlabel('4-visit cohort size $n$ (synthetic)')
    ax.set_ylabel('Rejection rate at $\\alpha=0.05$ (%)')
    ax.set_title('A. Synthetic B15 power vs. $n$')
    ax.legend(loc='center right', fontsize=6.4, frameon=True, framealpha=0.9, edgecolor='#cccccc')

    # Panel B: Synthetic B16b algebraic mixing-slope recovery error vs n
    ax = axes[1]
    sr = report['synthetic_benchmark']['b16b_slope_recovery']
    ns2 = [r['n'] for r in sr]
    med = [r['median_crosstalk_abs_err'] for r in sr]
    lo = [r['iqr_crosstalk_abs_err'][0] for r in sr]
    hi = [r['iqr_crosstalk_abs_err'][1] for r in sr]
    ax.fill_between(ns2, lo, hi, color='#2a7b4f', alpha=0.20, label='IQR across trials')
    ax.plot(ns2, med, 'o-', color='#2a7b4f', lw=1.8, ms=5, label='Median $|\\hat{\\kappa} - \\kappa|$')
    ax.set_xscale('log')
    ax.set_xticks(ns2)
    ax.set_xticklabels([str(x) for x in ns2])
    ax.set_ylim(0, max(hi) * 1.15)
    ax.set_xlabel('4-visit cohort size $n$ (synthetic pure)')
    ax.set_ylabel('Abs. cross-talk ratio error')
    ax.set_title('B. Synthetic B16b $M$-slope recovery')
    ax.legend(loc='upper right', fontsize=6.5, frameon=True, framealpha=0.9, edgecolor='#cccccc')

    # Panel C: Real human B15 lambda_min(H6) with 95% bootstrap CIs (n=59)
    ax = axes[2]
    h6 = report['human_b15_h6']
    yp = np.arange(len(h6))[::-1]
    ax.axvline(0.0, color='#222222', ls='--', lw=1.0)
    for y, r in zip(yp, h6):
        est = r['lambda_min']['estimate']
        l95, h95 = r['lambda_min']['ci95']
        ax.plot([l95, h95], [y, y], color='#7a8694', lw=2.0, solid_capstyle='round')
        ax.plot(est, y, 'o', color='#1b6ca8', ms=5.5, zorder=4)
        ax.text(0.45, y, f"P(>0)={r['p_boot_pos']:.2f}", fontsize=6.6, va='center', color='#333333')
    ax.set_yticks(yp)
    ax.set_yticklabels([r['label'] for r in h6], fontsize=7)
    ax.set_xlim(-1.75, 0.92)
    ax.set_ylim(-0.6, len(h6) - 0.4)
    ax.set_xlabel(r'Human $\hat{\lambda}_{\min}(H_6)$ (95% boot CI)')
    ax.set_title('C. Real human B15 ($n=59$, underpowered)')

    OUT_PDF.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(OUT_PDF)
    fig.savefig(OUT_PNG, dpi=300)
    plt.close(fig)
    print(f'Wrote {OUT_PDF} and {OUT_PNG}')


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--plot-only', action='store_true')
    args = p.parse_args()
    if args.plot_only:
        report = json.loads(OUT_JSON.read_text())
    else:
        report = analyze()
    make_figure(report)


if __name__ == '__main__':
    main()
