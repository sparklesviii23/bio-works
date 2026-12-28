"""Scale-free, 4-day calibration-free, and bivariate cross-visit panel analysis
on the serial automated Brugada ECG workbook (Tse et al., Zenodo 10.5281/zenodo.3465811).
Research use only; outputs aggregate statistics only (zero subject IDs or rows)."""
from pathlib import Path
import argparse
import collections
import datetime as dt
import hashlib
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
OUT_JSON = ROOT / 'results/brugada_panel_analysis.json'
OUT_PDF = ROOT / 'figures/brugada_panel_identifiability.pdf'
OUT_PNG = ROOT / 'figures/brugada_panel_identifiability.png'
EXPECTED_SHA = '7925b1af83cf2aff38370c854d5eb4fb65c5dedb39a551920c5aec493cb9e083'
EXPECTED_MD5 = 'ac50d71ef791c744e63cbd74ff75861b'
SEED = 62493
B_BOOT = 10000

B11_FEATURES = [
    ('qrs_mean', 'Mean QRS'),
    ('st80_v1v3', 'ST80 (V1−V3)'),
    ('st80_v1', 'ST80 (V1)'),
    ('tamp_v1v3', 'T-amp (V1−V3)'),
    ('qrs_v1', 'QRS (V1)'),
    ('qrs_v1v3', 'QRS (V1−V3)'),
    ('vat_v1v3', 'VAT (V1−V3)'),
    ('qtc', 'Mean QTc'),
    ('jt_mean', 'Mean JT'),
]

B12_FEATURES = [
    ('qrs_mean', 'Mean QRS'),
    ('st80_v1v3', 'ST80 (V1−V3)'),
    ('st80_v1', 'ST80 (V1)'),
    ('tamp_v1v3', 'T-amp (V1−V3)'),
    ('qrs_v1', 'QRS (V1)'),
    ('qtc', 'Mean QTc'),
    ('jt_mean', 'Mean JT'),
]

B13_PAIRS = [
    ('qrs_mean', 'st80_v1v3', 'QRS vs ST80\n(V1−V3)'),
    ('qrs_v1', 'st80_v1', 'QRS(V1) vs\nST80(V1)'),
    ('vat_v1v3', 'st80_v1v3', 'VAT vs ST80\n(V1−V3)'),
    ('qrs_mean', 'tamp_v1v3', 'QRS vs T-amp\n(V1−V3)'),
    ('qrs_mean', 'jt_mean', 'Mean QRS vs\nMean JT'),
    ('qrs_mean', 'qtc', 'Mean QRS vs\nMean QTc'),
    ('qrs_v1v3', 'jt_v1v3', 'QRS vs JT\n(V1−V3)'),
    ('vat_v1v3', 'jt_v1v3', 'VAT vs JT\n(V1−V3)'),
]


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
    assert len(rows) == 1254 and len(rows[0]) == 510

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
        assert j == k
        for i in range(a + 1, b + 1):
            merged[i, j] = rows[a - 1][j - 1]

    def g(r, grp, ld):
        return r[col_map[(grp, ld)]]

    def extract_feats(r):
        q1, q3 = g(r, 'qrsdur', 'V1'), g(r, 'qrsdur', 'V3')
        v1, v3 = g(r, 'vat', 'V1'), g(r, 'vat', 'V3')
        qt1, qt3 = g(r, 'qtint', 'V1'), g(r, 'qtint', 'V3')
        s1, s3 = g(r, 'st80', 'V1'), g(r, 'st80', 'V3')
        t1, t3 = g(r, 'tamp', 'V1'), g(r, 'tamp', 'V3')
        qm = g(r, 'META', 'meanqrsdur')
        qtm = g(r, 'META', 'meanqtint')
        qtc = g(r, 'META', 'meanqtc')
        hr = g(r, 'META', 'meanventrate')
        return {
            'st80_v1v3': float(s1 - s3),
            'st80_v1': float(s1),
            'tamp_v1v3': float(t1 - t3),
            'qrs_v1v3': float(q1 - q3) if (q1 > 0 and q3 > 0) else np.nan,
            'qrs_v1': float(q1) if q1 > 0 else np.nan,
            'qrs_mean': float(qm) if qm > 0 else np.nan,
            'vat_v1v3': float(v1 - v3) if (v1 > 0 and v3 > 0) else np.nan,
            'jt_v1v3': float((qt1 - q1) - (qt3 - q3)) if (qt1 > 0 and qt3 > 0 and q1 > 0 and q3 > 0) else np.nan,
            'jt_mean': float(qtm - qm) if (qtm > 0 and qm > 0) else np.nan,
            'qtc': float(qtc) if qtc > 0 else np.nan,
            'hr': float(hr) if hr > 0 else np.nan,
        }

    # Hash-ordered keys for deterministic bootstrap independent of integer IDs
    obs = collections.defaultdict(lambda: collections.defaultdict(list))
    for i, r in enumerate(rows[3:], 4):
        code = merged.get((i, 1), r[0])
        date = merged.get((i, 2), r[1])
        assert isinstance(code, int)
        when = dt.datetime.fromisoformat(date + 'T' + r[29])
        key = hashlib.sha256(f'cardiac-PANEL-v3/{code}'.encode()).hexdigest()
        obs[key][when.date()].append(extract_feats(r))

    ordered = [obs[k] for k in sorted(obs)]
    return ordered, dict(sha256=sha, md5=md5, bytes=len(raw))


def qci(est, arr):
    lo, hi = np.nanquantile(arr, [0.025, 0.975])
    return dict(estimate=float(est), ci95=[float(lo), float(hi)])


def delta4_stats(X):
    # X has shape (n, 4): four distinct day medians per person
    mu = float(np.mean(X))
    W = X - mu
    m2 = float(np.mean([np.mean(W[:, i] * W[:, j]) for i in range(4) for j in range(i + 1, 4)]))
    m3 = float(np.mean([np.mean(W[:, i] * W[:, j] * W[:, k])
                        for i in range(4) for j in range(i + 1, 4) for k in range(j + 1, 4)]))
    m4 = float(np.mean(W[:, 0] * W[:, 1] * W[:, 2] * W[:, 3]))
    d4 = m4 * m2 - m3 * m3 - m2 * m2 * m2
    nd4 = d4 / (m2 ** 3) if m2 > 0 else np.nan
    return m2, m3, m4, d4, nd4


def delta4_vec_boot(X, idx):
    # Vectorized bootstrap over (B, n, 4) using pair/triple/quadruple person sums
    n = X.shape[0]
    B = idx.shape[0]
    s1 = np.mean(X, axis=1)
    # Use identity for centered moments via raw cross-moments per person:
    # For each person p, compute average over pairs, triples, quad of X_p
    p_m1 = s1
    p_p2 = (X[:, 0]*X[:, 1] + X[:, 0]*X[:, 2] + X[:, 0]*X[:, 3] +
            X[:, 1]*X[:, 2] + X[:, 1]*X[:, 3] + X[:, 2]*X[:, 3]) / 6.0
    p_p3 = (X[:, 0]*X[:, 1]*X[:, 2] + X[:, 0]*X[:, 1]*X[:, 3] +
            X[:, 0]*X[:, 2]*X[:, 3] + X[:, 1]*X[:, 2]*X[:, 3]) / 4.0
    p_p4 = X[:, 0] * X[:, 1] * X[:, 2] * X[:, 3]

    # Exact expansion: for each bootstrap draw, E[W_i W_j] = E[X_i X_j] - mu^2, etc.
    mu = p_m1[idx].mean(axis=1)
    r2 = p_p2[idx].mean(axis=1)
    r3 = p_p3[idx].mean(axis=1)
    r4 = p_p4[idx].mean(axis=1)
    m2 = r2 - mu * mu
    m3 = r3 - 3.0 * mu * r2 + 2.0 * mu ** 3
    m4 = r4 - 4.0 * mu * r3 + 6.0 * mu * mu * r2 - 3.0 * mu ** 4
    d4 = m4 * m2 - m3 * m3 - m2 ** 3
    with np.errstate(divide='ignore', invalid='ignore'):
        nd4 = np.where(m2 > 0, d4 / (m2 ** 3), np.nan)
    return m2, d4, nd4


def biv_stats(Z):
    a1, r1, a2, r2 = Z.T
    cAA = float(np.cov(a1, a2, ddof=1)[0, 1])
    cRR = float(np.cov(r1, r2, ddof=1)[0, 1])
    cAR_same = float(0.5 * (np.cov(a1, r1, ddof=1)[0, 1] + np.cov(a2, r2, ddof=1)[0, 1]))
    cAR_cross = float(0.5 * (np.cov(a1, r2, ddof=1)[0, 1] + np.cov(a2, r1, ddof=1)[0, 1]))
    r_same = float(0.5 * (np.corrcoef(a1, r1)[0, 1] + np.corrcoef(a2, r2)[0, 1]))
    r_cross = float(0.5 * (np.corrcoef(a1, r2)[0, 1] + np.corrcoef(a2, r1)[0, 1]))
    det = cAA * cRR - cAR_cross ** 2
    r_lat = cAR_cross / np.sqrt(cAA * cRR) if (cAA > 0 and cRR > 0) else np.nan
    orth = 1.0 - r_lat ** 2 if np.isfinite(r_lat) else np.nan
    return dict(cAA=cAA, cRR=cRR, cAR_same=cAR_same, cAR_cross=cAR_cross,
                r_same=r_same, r_cross=r_cross, r_lat=r_lat, orth=orth, det=det)


def biv_vec_boot(Z, idx):
    # Vectorized sample covariance across bootstrap draws (B, n)
    n = Z.shape[0]
    a1, r1, a2, r2 = Z[idx, 0], Z[idx, 1], Z[idx, 2], Z[idx, 3]
    da1 = a1 - a1.mean(axis=1, keepdims=True)
    da2 = a2 - a2.mean(axis=1, keepdims=True)
    dr1 = r1 - r1.mean(axis=1, keepdims=True)
    dr2 = r2 - r2.mean(axis=1, keepdims=True)
    denom = float(n - 1)
    cAA = (da1 * da2).sum(axis=1) / denom
    cRR = (dr1 * dr2).sum(axis=1) / denom
    cAR = 0.5 * ((da1 * dr2).sum(axis=1) + (da2 * dr1).sum(axis=1)) / denom
    det = cAA * cRR - cAR * cAR
    with np.errstate(divide='ignore', invalid='ignore'):
        ok = (cAA > 0) & (cRR > 0)
        rlat = np.where(ok, cAR / np.sqrt(np.where(ok, cAA * cRR, 1.0)), np.nan)
        orth = np.where(ok, 1.0 - rlat * rlat, np.nan)
    return cAA, cRR, cAR, rlat, orth, det


def resid(y, h):
    vh = np.var(h, ddof=1)
    b = np.cov(y, h, ddof=1)[0, 1] / vh if vh > 0 else 0.0
    return y - b * (h - h.mean())


def analyze():
    ordered, src = load_obs()
    rng = np.random.default_rng(SEED)

    # 1. B11: scale-free variance decomposition & ICC
    b11 = []
    for feat, label in B11_FEATURES:
        sd_vars = []
        pairs = []
        for dmap in ordered:
            ds = sorted(dmap)
            meds = []
            for d in ds:
                vals = [f[feat] for f in dmap[d] if np.isfinite(f[feat])]
                if len(vals) >= 2:
                    sd_vars.append(float(np.var(vals, ddof=1)))
                if vals:
                    meds.append(float(np.median(vals)))
            if len(meds) >= 2:
                pairs.append((meds[0], meds[-1]))
        P = np.array(pairs)
        x, y = P[:, 0], P[:, 1]
        tot_v = float(0.5 * (np.var(x, ddof=1) + np.var(y, ddof=1)))
        cc = float(np.cov(x, y, ddof=1)[0, 1])
        icc = cc / tot_v if tot_v > 0 else np.nan
        ix = rng.integers(len(P), size=(B_BOOT, len(P)))
        bx, by = x[ix], y[ix]
        dx = bx - bx.mean(axis=1, keepdims=True)
        dy = by - by.mean(axis=1, keepdims=True)
        btot = 0.5 * ((dx * dx).sum(axis=1) + (dy * dy).sum(axis=1)) / (len(P) - 1)
        bcc = (dx * dy).sum(axis=1) / (len(P) - 1)
        bicc = np.where(btot > 0, bcc / btot, np.nan)
        sd_v = float(np.mean(sd_vars)) if sd_vars else np.nan
        b11.append(dict(
            feature=feat,
            label=label,
            n_paired=int(len(P)),
            n_same_day_sessions=int(len(sd_vars)),
            total_var=tot_v,
            cross_day_cov=cc,
            same_day_var=sd_v,
            same_day_to_total=float(sd_v / tot_v) if (tot_v > 0 and np.isfinite(sd_v)) else np.nan,
            icc=qci(icc, bicc),
            min_const_error_corr_r=float(icc),
        ))

    # 2. B12: 4-day calibration-free discriminant Delta_4 / M_2^3
    b12 = []
    for feat, label in B12_FEATURES:
        p4_even = []
        p4_first = []
        for dmap in ordered:
            ds = sorted(dmap)
            meds = []
            for d in ds:
                vals = [f[feat] for f in dmap[d] if np.isfinite(f[feat])]
                if vals:
                    meds.append(float(np.median(vals)))
            if len(meds) >= 4:
                idx4 = np.linspace(0, len(meds) - 1, 4).round().astype(int)
                p4_even.append([meds[k] for k in idx4])
                p4_first.append(meds[:4])
        X = np.array(p4_even)
        Xf = np.array(p4_first)
        m2, m3, m4, d4, nd4 = delta4_stats(X)
        ix = rng.integers(len(X), size=(B_BOOT, len(X)))
        bm2, bd4, bnd4 = delta4_vec_boot(X, ix)
        # Check exact identity on original sample vs vectorized formula
        _, d4_chk, nd4_chk = delta4_vec_boot(X, np.arange(len(X))[None, :])
        assert np.isclose(d4, d4_chk[0], rtol=1e-9, atol=1e-12), (feat, d4, d4_chk[0])

        # First-4 chronological days sensitivity
        _, _, _, d4_f, nd4_f = delta4_stats(Xf)
        # Winsorized 5% sensitivity (clipping each day column at 5th/95th percentile)
        lo_w, hi_w = np.quantile(X, [0.05, 0.95])
        Xw = np.clip(X, lo_w, hi_w)
        _, _, _, d4_w, nd4_w = delta4_stats(Xw)
        # Leave-one-person-out range of nd4
        loo_nd4 = [delta4_stats(np.delete(X, i, axis=0))[4] for i in range(len(X))]
        loo_pos = sum(np.isfinite(v) and v > 0 for v in loo_nd4)

        b12.append(dict(
            feature=feat,
            label=label,
            n4=int(len(X)),
            M2=qci(m2, bm2),
            M3=float(m3),
            M4=float(m4),
            delta4=qci(d4, bd4),
            norm_delta4=qci(nd4, bnd4),
            p_boot_pos=float(np.mean(bd4 > 0)),
            first4_norm_delta4=float(nd4_f),
            winsor5_norm_delta4=float(nd4_w),
            loo_norm_delta4_range=[float(np.nanmin(loo_nd4)), float(np.nanmax(loo_nd4))],
            loo_positive_count=int(loo_pos),
        ))

    # 3. B13: Bivariate cross-visit covariance & rank test
    b13 = []
    for fA, fR, label in B13_PAIRS:
        rows_pair = []
        rows_hr = []
        for dmap in ordered:
            ds = sorted(dmap)
            meds = []
            meds_hr = []
            for d in ds:
                vA = [f[fA] for f in dmap[d] if np.isfinite(f[fA])]
                vR = [f[fR] for f in dmap[d] if np.isfinite(f[fR])]
                if vA and vR:
                    meds.append((float(np.median(vA)), float(np.median(vR))))
                paired_h = [(f[fA], f[fR], f['hr']) for f in dmap[d]
                            if np.isfinite(f[fA]) and np.isfinite(f[fR]) and np.isfinite(f['hr'])]
                if paired_h:
                    arrh = np.array(paired_h)
                    meds_hr.append(tuple(np.median(arrh, axis=0)))
            if len(meds) >= 2:
                rows_pair.append((*meds[0], *meds[-1]))
            if len(meds_hr) >= 2:
                rows_hr.append((*meds_hr[0], *meds_hr[-1]))
        Z = np.array(rows_pair)
        st = biv_stats(Z)
        ix = rng.integers(len(Z), size=(B_BOOT, len(Z)))
        bcAA, bcRR, bcAR, brlat, borth, bdet = biv_vec_boot(Z, ix)
        # Sanity check vectorized formula matches scalar formula
        _, _, bcAR0, _, _, bdet0 = biv_vec_boot(Z, np.arange(len(Z))[None, :])
        assert np.isclose(st['cAR_cross'], bcAR0[0], rtol=1e-9, atol=1e-12)
        assert np.isclose(st['det'], bdet0[0], rtol=1e-9, atol=1e-12)

        # Leave-one-person-out on orth and cAR
        loo_orth = [biv_stats(np.delete(Z, i, axis=0))['orth'] for i in range(len(Z))]
        loo_det_pos = sum(biv_stats(np.delete(Z, i, axis=0))['det'] > 0 for i in range(len(Z)))

        # HR-adjusted sensitivity
        Zh = np.array(rows_hr)
        a1h = resid(Zh[:, 0], Zh[:, 2])
        r1h = resid(Zh[:, 1], Zh[:, 2])
        a2h = resid(Zh[:, 3], Zh[:, 5])
        r2h = resid(Zh[:, 4], Zh[:, 5])
        sth = biv_stats(np.column_stack([a1h, r1h, a2h, r2h]))

        b13.append(dict(
            fA=fA,
            fR=fR,
            label=label,
            n=int(len(Z)),
            cAA=qci(st['cAA'], bcAA),
            cRR=qci(st['cRR'], bcRR),
            r_same=st['r_same'],
            cAR_same=st['cAR_same'],
            r_cross=st['r_cross'],
            cAR_cross=qci(st['cAR_cross'], bcAR),
            r_lat=qci(st['r_lat'], brlat),
            orth=qci(st['orth'], borth),
            det=qci(st['det'], bdet),
            p_boot_det_pos=float(np.mean(bdet > 0)),
            p_boot_cAR_pos=float(np.mean(bcAR > 0)),
            p_boot_cAR_neg=float(np.mean(bcAR < 0)),
            loo_orth_range=[float(np.nanmin(loo_orth)), float(np.nanmax(loo_orth))],
            loo_det_positive_count=int(loo_det_pos),
            hr_adjusted=dict(
                n=int(len(Zh)),
                cAA=sth['cAA'],
                cRR=sth['cRR'],
                cAR_cross=sth['cAR_cross'],
                r_lat=sth['r_lat'],
                orth=sth['orth'],
                det=sth['det'],
            ),
        ))

    report = dict(
        kind='human_automated_ecg_panel_identifiability',
        source=dict(
            doi='10.5281/zenodo.3465811',
            version='v2',
            file='Brugada ECG analysis.xlsx',
            **src,
            note='Research use only; aggregates only; zero subject IDs or rows emitted.',
        ),
        seed=SEED,
        bootstrap_n=B_BOOT,
        counts=dict(
            nominal_people=len(ordered),
            people_ge2_days=sum(len(d) >= 2 for d in ordered),
            people_ge4_days=sum(len(d) >= 4 for d in ordered),
        ),
        b11_variance_decomposition=b11,
        b12_four_day_delta4=b12,
        b13_bivariate_cross_visit=b13,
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
    fig, axes = plt.subplots(1, 3, figsize=(11.2, 3.65), dpi=300)
    fig.subplots_adjust(left=0.06, right=0.985, top=0.84, bottom=0.22, wspace=0.40)

    # Panel A: B11 scale-free phase diagram in (eta, r)
    ax = axes[0]
    eta = np.linspace(0, 1, 300)
    ax.fill_between(eta, eta, 1, color='#e6eaee', alpha=0.85, label='All $n\\geq 2$ overlap')
    colors = {2: '#1f77b4', 3: '#ff7f0e', 4: '#2ca02c', 8: '#9467bd'}
    for n, col in colors.items():
        # Boundary: eta + (n-1)*(eta - r) = 1  =>  r = (n*eta - 1)/(n-1)
        r_bound = np.maximum(eta / 2.0, (n * eta - 1.0) / (n - 1.0))
        valid = (eta <= 1.0) & (r_bound <= eta)
        ax.plot(eta[valid], r_bound[valid], color=col, lw=1.6, label=f'$n={n}$')
    ax.plot(eta, eta / 2.0, color='#222222', lw=1.2, ls='--', label='$n\\to\\infty$ ($r=\\eta/2$)')
    ax.plot([2/3], [1/3], 'o', color='#d62728', ms=5.5, zorder=5)
    ax.annotate('B11 cert.\n($n=2$ ok,\n$n=3$ sep.)', xy=(2/3, 1/3), xytext=(0.44, 0.08),
                fontsize=6.5, color='#a01818',
                arrowprops=dict(arrowstyle='->', color='#a01818', lw=0.8))
    ax.set_xlim(0, 1)
    ax.set_ylim(0, 1)
    ax.set_xlabel(r'Signal-to-variance ratio $\eta = \beta^2 v / V_Y$')
    ax.set_ylabel(r'Error-corr. bound $r = \rho_Y / V_Y$')
    ax.set_title('A. Scale-free panel boundary (B11)')
    ax.legend(loc='upper left', fontsize=6.4, frameon=True, framealpha=0.9, edgecolor='#cccccc')

    # Panel B: B12 4-day normalized Delta_4 / M_2^3
    ax = axes[1]
    b12 = report['b12_four_day_delta4']
    y_pos = np.arange(len(b12))[::-1]
    ax.axvline(0.0, color='#222222', ls='--', lw=1.0)
    for yp, row in zip(y_pos, b12):
        est = row['norm_delta4']['estimate']
        lo, hi = row['norm_delta4']['ci95']
        col = '#1b6ca8' if lo > 0 else '#7a8694'
        ax.plot([lo, hi], [yp, yp], color=col, lw=1.8, solid_capstyle='round')
        ax.plot(est, yp, 'o', color=col, ms=4.8, zorder=4)
        ax.plot(row['winsor5_norm_delta4'], yp, 's', color='#e07a22', ms=3.2, zorder=5,
                label='5% winsorized' if yp == y_pos[0] else None)
    ax.set_yticks(y_pos)
    ax.set_yticklabels([r['label'] for r in b12], fontsize=7)
    ax.set_xlim(-6.5, 6.5)
    ax.set_ylim(-0.75, len(b12) - 0.35)
    ax.set_xlabel(r'4-day discriminant $\hat{\Delta}_4 / \hat{M}_2^3$ (95% boot CI)')
    ax.set_title('B. 4-day subgroup test ($n=59$, B12)')
    ax.text(0.18, len(b12) - 0.42, '0 = pure 2-subgroup null', fontsize=6.1, color='#333333', va='top')
    ax.legend(loc='lower left', fontsize=6.2, frameon=True, framealpha=0.9, edgecolor='#cccccc')

    # Panel C: B13 bivariate cross-visit orthogonal fraction 1 - r_lat^2
    ax = axes[2]
    # Keep the 6 well-conditioned pairs (omit degenerate V1-V3 JT pairs in main axis? No, clip & annotate!)
    b13 = report['b13_bivariate_cross_visit'][:6]
    y_pos = np.arange(len(b13))[::-1]
    ax.axvline(0.0, color='#222222', ls='--', lw=1.0)
    for yp, row in zip(y_pos, b13):
        est = row['orth']['estimate']
        lo, hi = row['orth']['ci95']
        col = '#2a7b4f' if lo > 0 else '#7a8694'
        ax.plot([lo, hi], [yp, yp], color=col, lw=1.8, solid_capstyle='round')
        ax.plot(est, yp, 'o', color=col, ms=4.8, zorder=4)
        hr_o = row['hr_adjusted']['orth']
        ax.plot(hr_o, yp, '^', color='#c0392b', ms=3.5, zorder=5,
                label='HR-adjusted' if yp == y_pos[0] else None)
    ax.set_yticks(y_pos)
    ax.set_yticklabels([r['label'] for r in b13], fontsize=6.6)
    ax.set_xlim(-0.38, 1.08)
    ax.set_xlabel(r'Orthogonal fraction $1 - \hat{r}_{\mathrm{lat}}^2$ (95% boot CI)')
    ax.set_title('C. Cross-visit rank ($n=81$–$84$, B13)')
    ax.legend(loc='lower left', fontsize=6.2, frameon=True, framealpha=0.9, edgecolor='#cccccc')

    OUT_PDF.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(OUT_PDF)
    fig.savefig(OUT_PNG, dpi=300)
    plt.close(fig)
    print(f'Wrote {OUT_PDF} and {OUT_PNG}')


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--plot-only', action='store_true',
                   help='Regenerate figure from existing aggregate JSON without opening raw workbook.')
    args = p.parse_args()
    if args.plot_only:
        report = json.loads(OUT_JSON.read_text())
    else:
        report = analyze()
    make_figure(report)


if __name__ == '__main__':
    main()
