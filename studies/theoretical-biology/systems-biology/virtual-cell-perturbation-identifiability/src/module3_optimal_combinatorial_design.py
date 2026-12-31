"""Module 3: Zero-refit, unbiased common-test-set Theorem 4 D-optimal design benchmark on Norman 2019.

Strictly zero leakage AND zero shifting-test-set selection bias:
  - Single-gene shift matrix Y1 is decomposed via SVD to obtain rank-r embeddings v_a in R^r.
  - Across 50 independent random splits, 40 double perturbations are SEALED as a COMMON unseen test set.
  - Each policy selects B training pairs from the remaining pool using ONLY single-gene vectors Y1:
      1. Linear additive baseline (B = 0 doubles, predicts Delta_ab = 0)
      2. Uniform random pairs (1 draw per split -> 50 paired comparisons)
      3. Top-magnitude single-shift heuristic (largest ||Delta_a|| + ||Delta_b|| in pool)
      4. Unit-normalized D-optimal ablation (phi_ab / ||phi_ab|| — tests norm weighting)
      5. Theorem 4 greedy D-optimal bilinear tensor design (maximizing log det(lam*I + Phi^T Phi))
  - Models are fit on the B selected pool pairs and evaluated on the IDENTICAL 40 sealed test pairs.
  - Also runs a seeded 500-draw +/-35% MC sensitivity ensemble for A-optimal covariance/cell savings.
"""

from __future__ import annotations

import math
from typing import Dict, List

import matplotlib.pyplot as plt
import numpy as np
from scipy import stats

from src.common import DATA, PALETTE, RESULTS, pearson_r_safe, read_json, save_fig, setup_mpl, write_json


def _sym2_vec(va: np.ndarray, vb: np.ndarray) -> np.ndarray:
    """Isometric symmetric outer product phi_ab in Sym^2(R^r) of dim r*(r+1)/2."""
    r = len(va)
    M = 0.5 * (np.outer(va, vb) + np.outer(vb, va))
    idx = np.triu_indices(r)
    v = M[idx].copy()
    v[idx[0] != idx[1]] *= math.sqrt(2.0)
    return v


def _greedy_d_optimal(Phi_pool: np.ndarray, budget: int, lam: float = 0.5) -> List[int]:
    """Greedy maximization of log det(lam*I + sum phi phi^T) via rank-1 Sherman-Morrison updates."""
    N, D = Phi_pool.shape
    chosen: List[int] = []
    avail = np.ones(N, dtype=bool)
    G_inv = (1.0 / lam) * np.eye(D, dtype=float)
    for _ in range(min(budget, N)):
        scores = np.sum((Phi_pool @ G_inv) * Phi_pool, axis=1)
        scores[~avail] = -1.0
        best = int(np.argmax(scores))
        chosen.append(best)
        avail[best] = False
        p = Phi_pool[best : best + 1].T
        Gp = G_inv @ p
        denom = float(1.0 + (p.T @ Gp).item())
        G_inv = G_inv - (Gp @ Gp.T) / max(denom, 1e-12)
    return chosen


def _eval_split(
    Phi_all: np.ndarray,
    E_all: np.ndarray,
    train_idx: List[int],
    test_idx: List[int],
    lam_ridge: float = 2.0,
) -> Dict[str, float]:
    Phi_tr = Phi_all[train_idx]
    E_tr = E_all[train_idx]
    Phi_te = Phi_all[test_idx]
    E_te = E_all[test_idx]
    D = Phi_all.shape[1]
    G = lam_ridge * np.eye(D) + Phi_tr.T @ Phi_tr
    W = np.linalg.solve(G, Phi_tr.T @ E_tr)
    pred_te = Phi_te @ W
    mse_lin = float(np.mean(E_te ** 2))
    mse_pred = float(np.mean((E_te - pred_te) ** 2))
    red_pct = float((1.0 - mse_pred / max(mse_lin, 1e-12)) * 100.0)
    r_flat = pearson_r_safe(E_te.ravel(), pred_te.ravel())
    svals = np.linalg.svd(G, compute_uv=False)
    cond = float(svals[0] / max(svals[-1], 1e-12))
    tr_inv = float(np.trace(np.linalg.inv(G)))
    return {
        "mse_lin": mse_lin,
        "mse_model": mse_pred,
        "mse_reduction_pct": red_pct,
        "r_flat": r_flat,
        "cond_num": cond,
        "trace_inv": tr_inv,
    }


def main() -> None:
    dn = np.load(DATA / "norman2019_summary.npz", allow_pickle=True)
    m2 = read_json(RESULTS / "module2_empirical_wall.json")

    perts = [str(x) for x in dn["perts"]]
    p2i = {p: i for i, p in enumerate(perts)}
    lmean = dn["log_mean"].astype(float)
    ctrl_i = p2i["ctrl"]
    mu0 = lmean[ctrl_i]

    singles = sorted([p for p in perts if p != "ctrl" and "+" not in p])
    s2i = {s: i for i, s in enumerate(singles)}
    Y1 = np.array([lmean[p2i[s]] - mu0 for s in singles], dtype=float)
    U1, s1, _ = np.linalg.svd(Y1, full_matrices=False)

    r_emb = 6
    V_single = U1[:, :r_emb] * s1[:r_emb][None, :]
    V_single = V_single / max(float(np.sqrt(np.mean(np.sum(V_single ** 2, axis=1)))), 1e-8)

    valid_pairs = []
    Phi_list = []
    E_list = []
    heur_scores = []
    for p in sorted([x for x in perts if x.count("+") == 1]):
        a, b = p.split("+")
        if a not in s2i or b not in s2i:
            continue
        ia, ib, iab = p2i[a], p2i[b], p2i[p]
        d_a = lmean[ia] - mu0
        d_b = lmean[ib] - mu0
        d_ab = lmean[iab] - mu0
        valid_pairs.append(p)
        Phi_list.append(_sym2_vec(V_single[s2i[a]], V_single[s2i[b]]))
        E_list.append(d_ab - (d_a + d_b))
        heur_scores.append(float(np.linalg.norm(d_a) + np.linalg.norm(d_b)))

    Phi_all = np.vstack(Phi_list)
    norms_phi = np.linalg.norm(Phi_all, axis=1)
    Phi_unit = Phi_all / np.maximum(norms_phi[:, None], 1e-8)
    E_all = np.vstack(E_list)
    heur_arr = np.asarray(heur_scores, dtype=float)
    N_pairs, D_sym = Phi_all.shape

    lam_eval = 2.0
    loo_errs, loo_lin_errs, loo_preds = [], [], []
    for i in range(N_pairs):
        tr = [j for j in range(N_pairs) if j != i]
        G_loo = lam_eval * np.eye(D_sym) + Phi_all[tr].T @ Phi_all[tr]
        W_loo = np.linalg.solve(G_loo, Phi_all[tr].T @ E_all[tr])
        pr = Phi_all[i] @ W_loo
        loo_preds.append(pr)
        loo_errs.append(float(np.mean((E_all[i] - pr) ** 2)))
        loo_lin_errs.append(float(np.mean(E_all[i] ** 2)))
    loo_preds_arr = np.vstack(loo_preds)
    oracle_mse_red_pct = float((1.0 - np.mean(loo_errs) / max(np.mean(loo_lin_errs), 1e-12)) * 100.0)
    oracle_r_flat = pearson_r_safe(E_all.ravel(), loo_preds_arr.ravel())

    n_splits = 50
    n_test = 40
    budgets = [b for b in (10, 15, 20, 25, 35, 50, 65) if b <= N_pairs - n_test - 5]
    rng = np.random.default_rng(1903)
    splits = []
    for _ in range(n_splits):
        perm = rng.permutation(N_pairs)
        splits.append((perm[: N_pairs - n_test].tolist(), perm[N_pairs - n_test :].tolist()))

    split_dopt = [[pool[i] for i in _greedy_d_optimal(Phi_all[pool], max(budgets), lam=0.5)] for pool, _ in splits]
    split_dunit = [[pool[i] for i in _greedy_d_optimal(Phi_unit[pool], max(budgets), lam=0.5)] for pool, _ in splits]
    split_heur = [[pool[i] for i in np.argsort(heur_arr[pool])[::-1][: max(budgets)]] for pool, _ in splits]
    split_rand = [rng.choice(pool, size=max(budgets), replace=False).tolist() for pool, _ in splits]

    policy_results = []
    for B in budgets:
        d_red, d_r, d_c, d_tr = [], [], [], []
        u_red, h_red, r_red, r_r, r_c, r_tr = [], [], [], [], [], []
        for s_i, (_, test) in enumerate(splits):
            rd = _eval_split(Phi_all, E_all, split_dopt[s_i][:B], test, lam_ridge=lam_eval)
            ru = _eval_split(Phi_unit, E_all, split_dunit[s_i][:B], test, lam_ridge=lam_eval)
            rh = _eval_split(Phi_all, E_all, split_heur[s_i][:B], test, lam_ridge=lam_eval)
            rr = _eval_split(Phi_all, E_all, split_rand[s_i][:B], test, lam_ridge=lam_eval)
            d_red.append(rd["mse_reduction_pct"]); d_r.append(rd["r_flat"]); d_c.append(rd["cond_num"]); d_tr.append(rd["trace_inv"])
            u_red.append(ru["mse_reduction_pct"])
            h_red.append(rh["mse_reduction_pct"])
            r_red.append(rr["mse_reduction_pct"]); r_r.append(rr["r_flat"]); r_c.append(rr["cond_num"]); r_tr.append(rr["trace_inv"])
        diffs = np.asarray(d_red) - np.asarray(r_red)
        _, p_pair = stats.ttest_rel(d_red, r_red)
        policy_results.append({
            "budget_B": int(B),
            "n_splits": int(n_splits),
            "n_sealed_test": int(n_test),
            "d_opt_mse_red_mean": float(np.mean(d_red)),
            "d_opt_mse_red_p05_p50_p95": [float(x) for x in np.percentile(d_red, [5, 50, 95])],
            "d_opt_r_flat_mean": float(np.mean(d_r)),
            "d_opt_cond_median": float(np.median(d_c)),
            "d_opt_trace_inv_median": float(np.median(d_tr)),
            "unit_norm_d_opt_mse_red_mean": float(np.mean(u_red)),
            "top_mag_heur_mse_red_mean": float(np.mean(h_red)),
            "random_mse_red_mean": float(np.mean(r_red)),
            "random_mse_red_p05_p50_p95": [float(x) for x in np.percentile(r_red, [5, 50, 95])],
            "random_r_flat_mean": float(np.mean(r_r)),
            "random_cond_median": float(np.median(r_c)),
            "random_trace_inv_median": float(np.median(r_tr)),
            "d_opt_minus_rand_mean_pp": float(np.mean(diffs)),
            "d_opt_beats_rand_frac": float(np.mean(diffs > 0)),
            "paired_ttest_p_d_vs_rand": float(p_pair),
        })

    b_ref = 25 if 25 in budgets else budgets[len(budgets) // 2]
    d_tr_ref = [_eval_split(Phi_all, E_all, split_dopt[s_i][:b_ref], splits[s_i][1], lam_ridge=lam_eval)["trace_inv"] for s_i in range(n_splits)]
    r_tr_ref = [_eval_split(Phi_all, E_all, split_rand[s_i][:b_ref], splits[s_i][1], lam_ridge=lam_eval)["trace_inv"] for s_i in range(n_splits)]
    ratio_splits = np.asarray(r_tr_ref) / np.maximum(np.asarray(d_tr_ref), 1e-12)

    rng_mc = np.random.default_rng(1904)
    n_mc = 500
    sig2_base = float(m2["norman2019"]["theorem3_predicted_m_star_zero_refit"]["bar_sigma2_ctrl"])
    epi_base = float(m2["norman2019"]["theorem3_predicted_m_star_zero_refit"]["mean_excess_epi_per_gene"])
    sig2_mc = sig2_base * rng_mc.uniform(0.65, 1.35, size=n_mc)
    epi_mc = epi_base * rng_mc.uniform(0.65, 1.35, size=n_mc)
    ratio_mc = rng_mc.choice(ratio_splits, size=n_mc, replace=True)
    d_tr_mc = rng_mc.choice(d_tr_ref, size=n_mc, replace=True)
    cells_d_mc = b_ref * (3.0 * sig2_mc / np.maximum(epi_mc, 1e-8)) * (d_tr_mc / D_sym)
    cells_r_mc = cells_d_mc * ratio_mc

    out = {
        "frozen_design_zero_leakage": True,
        "common_fixed_test_set_unbiased": True,
        "n_splits": int(n_splits),
        "n_sealed_test_per_split": int(n_test),
        "r_embedding": int(r_emb),
        "sym2_feature_dim": int(D_sym),
        "n_valid_doubles": int(N_pairs),
        "lam_ridge": float(lam_eval),
        "d_opt_top20_mean_phi_norm": float(np.mean(norms_phi[split_dopt[0][:20]])),
        "rest_mean_phi_norm": float(np.mean(norms_phi[np.setdiff1d(splits[0][0], split_dopt[0][:20])])),
        "oracle_loocv_manifold": {
            "mse_reduction_pct": oracle_mse_red_pct,
            "r_flat": oracle_r_flat,
            "off_manifold_residual_pct": float(100.0 - max(0.0, oracle_mse_red_pct)),
        },
        "budgets": policy_results,
        "mc_500_cell_savings": {
            "reference_budget_B": int(b_ref),
            "trace_inv_d_opt_median": float(np.median(d_tr_ref)),
            "trace_inv_random_median": float(np.median(r_tr_ref)),
            "a_opt_variance_reduction_factor": float(np.median(ratio_splits)),
            "d_opt_cells_p05_p50_p95": [float(x) for x in np.percentile(cells_d_mc, [5, 50, 95])],
            "random_cells_p05_p50_p95": [float(x) for x in np.percentile(cells_r_mc, [5, 50, 95])],
            "savings_ratio_p05_p50_p95": [float(x) for x in np.percentile(ratio_mc, [5, 50, 95])],
        },
    }
    write_json(RESULTS / "module3_optimal_design.json", out)

    setup_mpl()
    fig, axes = plt.subplots(1, 3, figsize=(12.8, 4.15))

    bs = np.array([p["budget_B"] for p in policy_results], dtype=float)
    d_mean = [p["d_opt_mse_red_mean"] for p in policy_results]
    h_mean = [p["top_mag_heur_mse_red_mean"] for p in policy_results]
    u_mean = [p["unit_norm_d_opt_mse_red_mean"] for p in policy_results]
    r_mean = [p["random_mse_red_mean"] for p in policy_results]

    ax = axes[0]
    ax.plot(bs, d_mean, "o-", color=PALETTE["teal"], linewidth=2.1, markersize=5, label="Thm. 4 D-optimal (exact φ)")
    ax.plot(bs, h_mean, "s-", color=PALETTE["amber"], linewidth=1.6, markersize=4.2, label="Top-magnitude heuristic")
    ax.plot(bs, r_mean, "^--", color=PALETTE["slate"], linewidth=1.6, markersize=4.2, label="Uniform random (50 splits)")
    ax.plot(bs, u_mean, "x:", color=PALETTE["crimson"], linewidth=1.5, markersize=5, label="Unit-norm φ ablation")
    ax.axhline(oracle_mse_red_pct, color=PALETTE["indigo"], linewidth=1.2, linestyle="-.", label=f"LOOCV manifold ({oracle_mse_red_pct:+.1f}%)")
    ax.set_xlabel("Training doubles selected from pool (B)")
    ax.set_ylabel("Sealed-test epistasis MSE reduction (%)")
    ax.set_title("A. Unbiased Common-Test-Set Gain (50 Splits)", loc="left")
    ax.legend(loc="lower right", fontsize=5.7)
    ax.grid(alpha=0.22, linestyle="--")

    ax = axes[1]
    wr = [p["d_opt_beats_rand_frac"] * 100.0 for p in policy_results]
    ax.bar(np.arange(len(bs)), wr, width=0.62, color=PALETTE["teal"], alpha=0.88)
    ax.axhline(50.0, color="#0f172a", linestyle="--", linewidth=1.1)
    ax.text(len(bs) - 0.55, 51.8, "50% parity", ha="right", va="bottom", fontsize=5.8, color="#0f172a",
            bbox=dict(boxstyle="round,pad=0.1", facecolor="white", edgecolor="none", alpha=0.88))
    for i, wv in enumerate(wr):
        ax.text(i, wv + 1.8, f"{wv:.0f}%", ha="center", va="bottom", fontsize=6.6, fontweight="bold")
    ax.set_xticks(np.arange(len(bs)))
    ax.set_xticklabels([f"{int(b)}" for b in bs], fontsize=7.2)
    ax.set_xlabel("Training double budget (B)")
    ax.set_ylabel("Splits where D-opt beats Random (%)")
    ax.set_ylim(0, 114)
    ax.set_title("B. Paired Win Rate & A-Opt Savings", loc="left")
    ax.text(
        0.5, 0.96,
        f"B={b_ref} A-opt savings: {np.median(ratio_splits):.2f}× [{np.percentile(ratio_mc,5):.2f}×, {np.percentile(ratio_mc,95):.2f}×]",
        transform=ax.transAxes, ha="center", va="top", fontsize=6.0,
        bbox=dict(boxstyle="round,pad=0.22", facecolor="#f0fdfa", edgecolor=PALETTE["teal"]),
    )
    ax.grid(axis="y", alpha=0.22, linestyle="--")

    ax = axes[2]
    dr = [p["d_opt_r_flat_mean"] for p in policy_results]
    rr = [p["random_r_flat_mean"] for p in policy_results]
    ax.plot(bs, dr, "o-", color=PALETTE["teal"], linewidth=2.1, markersize=5, label="Thm. 4 D-optimal")
    ax.plot(bs, rr, "^--", color=PALETTE["slate"], linewidth=1.6, markersize=4.5, label="Uniform random")
    ax.axhline(oracle_r_flat, color=PALETTE["indigo"], linewidth=1.2, linestyle="-.", label=f"LOOCV manifold r={oracle_r_flat:.2f}")
    ax.set_xlabel("Training double budget (B)")
    ax.set_ylabel("Sealed-test epistasis Pearson r")
    ax.set_title("C. Epistasis Correlation & Manifold Limit", loc="left")
    ax.legend(loc="lower right", fontsize=6.1)
    ax.grid(alpha=0.22, linestyle="--")

    fig.suptitle(f"Unbiased Theorem 4 D-Optimal Bilinear Design on Real Norman 2019 (50 Splits, {n_test} Sealed Test Pairs)", fontsize=10.0, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F4_d_optimal_combinatorial_design_benchmark")

    print("Module 3 DONE (unbiased common fixed test set).")
    print(f"  Oracle LOOCV manifold: MSE red={oracle_mse_red_pct:+.2f}%, r_flat={oracle_r_flat:+.3f} (off-manifold={100-max(0,oracle_mse_red_pct):.1f}%)")
    print(f"  B={b_ref} A-opt variance/cell savings factor={np.median(ratio_splits):.2f}x (95% [{np.percentile(ratio_mc,5):.2f}, {np.percentile(ratio_mc,95):.2f}])")
    for p in policy_results:
        print(f"  B={p['budget_B']:2d}: D-opt={p['d_opt_mse_red_mean']:+5.2f}% (r={p['d_opt_r_flat_mean']:+.3f}) "
              f"| Heur={p['top_mag_heur_mse_red_mean']:+5.2f}% | Unit={p['unit_norm_d_opt_mse_red_mean']:+5.2f}% "
              f"| Rand={p['random_mse_red_mean']:+5.2f}% | Δ={p['d_opt_minus_rand_mean_pp']:+5.2f}pp (win={p['d_opt_beats_rand_frac']*100:.0f}%, p={p['paired_ttest_p_d_vs_rand']:.2e})")


if __name__ == "__main__":
    main()
