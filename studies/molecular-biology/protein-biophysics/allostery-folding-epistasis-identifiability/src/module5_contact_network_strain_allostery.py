#!/usr/bin/env python3
"""Module 5: Zero-Fit 3D Atomic Contact-Graph Laplacian & Effective-Resistance Strain Allostery Audit.

Tests Lean Theorems 10 & 11 (`series_spring_strain_coupling_paradox` and
`parallel_vs_bottleneck_conductance_sensitivity`) directly on experimental 3D crystal coordinates
and deconvolved allosteric free-energy landscapes across:
  - KRAS (6GOD active R-state & 4OBE inactive T-state) across all 6 signaling/DARPin partners
    from Weng et al. Nature 2024 (RAF1, PIK3CG, RALGDS, SOS1, DARPin K27, DARPin K55)
  - PSD95-PDZ3 (1BE9, construct 311..394), GRB2-SH3 (2VWF), and GB1 (1FCC) from Faure et al. Nature 2022

Compares zero-refit predictions of distal deconvolved allosteric magnitude from:
  (i)   Static backbone displacement Delta-Calpha (surface-loop excursion negative test),
  (ii)  Simple 3D Euclidean interface proximity (-d_Euc),
  (iii) 3D Heavy-Atom Contact-Graph Laplacian Current Flow (I_flow), and
  (iv)  3D Heavy-Atom Contact-Graph Series-Parallel Effective Conductance (G_eff = mean(1 / R_eff)),
evaluated against 200x degree-preserving Maslov-Sneppen edge-swap network nulls,
200x node-permutation nulls, and cross-effector specificity matrices.

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json
import sys
from pathlib import Path
import numpy as np
import pandas as pd
from scipy.stats import spearmanr
from sklearn.metrics import roc_auc_score

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "src"))
import module3_pdb_audit as m3

CACHE_DMS = ROOT / ".cache_data" / "dms"
PDB_JSON = ROOT / "results" / "module3_pdb_audit.json"
OUT_JSON = ROOT / "results" / "module5_contact_network_strain_allostery.json"

KRAS_PARTNER_INTERFACES = {
    "RAF1": [21, 25, 29, 31, 33, 36, 37, 38, 39, 40, 41],
    "PIK3CG": [3, 21, 24, 25, 33, 36, 37, 38, 39, 40, 41, 63, 64],
    "RALGDS": [24, 25, 31, 33, 36, 37, 38, 39, 40, 41, 56, 64, 67],
    "SOS1": [24, 25, 31, 33, 36, 37, 38, 39, 41, 56, 59, 61, 62, 63, 64, 65, 66, 67, 70, 73, 102, 103],
    "DARPin K27": [24, 25, 36, 38, 39, 40, 56, 62, 63, 64, 65, 66, 67, 70, 71, 74],
    "DARPin K55": [24, 33, 36, 37, 38, 39, 40, 60, 61, 62, 63, 64, 65, 66, 67, 68, 70],
}


def build_heavy_atom_contact_network(
    pdb_id: str,
    chain_id: str,
    uniprot_id: str,
    uniprot_window: list[int] | None = None,
    auth_filter_range: tuple[int, int] | None = None,
    heavy_cutoff_A: float = 4.5,
) -> dict:
    """Construct weighted 3D heavy-atom contact adjacency W (zero free parameters) from mmCIF."""
    parsed = m3.parse_cif_structure(pdb_id)
    useq, _ = m3.fetch_uniprot_seq(uniprot_id)
    mapped = m3.align_chain_to_uniprot(parsed["ca_by_chain"][chain_id], useq, uniprot_window)

    if auth_filter_range is not None:
        lo, hi = auth_filter_range
        mapped = {u: r for u, r in mapped.items() if lo <= int(r["auth_seq_id"]) <= hi}

    upos = sorted(mapped.keys())
    auth_pos = [int(mapped[u]["auth_seq_id"]) for u in upos]
    n = len(upos)
    heavy = parsed["heavy_by_chain"][chain_id]
    atoms = [np.vstack(heavy[mapped[u]["auth_seq_id"]]) for u in upos]
    ca_xyz = np.vstack([mapped[u]["ca"] for u in upos])

    W = np.zeros((n, n), dtype=float)
    W_tert = np.zeros((n, n), dtype=float)
    for i in range(n):
        ai = atoms[i]
        for j in range(i + 1, n):
            if float(np.linalg.norm(ca_xyz[i] - ca_xyz[j])) > 15.0:
                continue
            aj = atoms[j]
            d2 = np.sum((ai[:, None, :] - aj[None, :, :]) ** 2, axis=2)
            cnt = float(np.sum(d2 < heavy_cutoff_A**2))
            if cnt > 0.0:
                W[i, j] = W[j, i] = cnt
                if abs(upos[i] - upos[j]) >= 2:
                    W_tert[i, j] = W_tert[j, i] = cnt

    return {
        "pdb_id": pdb_id,
        "uniprot_pos": upos,
        "auth_pos": auth_pos,
        "ca_xyz": ca_xyz,
        "W": W,
        "W_tert": W_tert,
        "tertiary_stiffness_degree": W_tert.sum(axis=1),
        "total_contact_degree": W.sum(axis=1),
    }


def laplacian_conductance_and_flow(W: np.ndarray, src_indices: list[int]) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Compute zero-fit Laplacian effective conductance G_eff, current flow I_flow, and pairwise R_eff."""
    n = W.shape[0]
    L = np.diag(W.sum(axis=1)) - W
    L_pinv = np.linalg.pinv(L)
    diagL = np.diag(L_pinv)

    # Pairwise effective resistance matrix R_eff(i, j) = L^+_ii + L^+_jj - 2 L^+_ij
    R_mat = np.maximum(diagL[:, None] + diagL[None, :] - 2.0 * L_pinv, 1e-8)

    # Series-parallel effective conductance from residue i to orthosteric patch S_ortho
    R_to_src = R_mat[:, src_indices]
    G_eff = np.mean(1.0 / np.maximum(R_to_src, 1e-6), axis=1)

    # Source-to-domain current-flow throughput I_flow(i) = 0.5 * sum_j W_ij |v_i - v_j|
    sink_indices = [idx for idx in range(n) if idx not in set(src_indices)]
    b = np.zeros(n, dtype=float)
    b[src_indices] = 1.0 / max(len(src_indices), 1)
    b[sink_indices] = -1.0 / max(len(sink_indices), 1)
    v = L_pinv @ b
    dv = np.abs(v[:, None] - v[None, :])
    I_flow = 0.5 * np.sum(W * dv, axis=1)

    return G_eff, I_flow, R_mat


def degree_preserving_rewire(W: np.ndarray, rng: np.random.Generator, swaps_factor: int = 4) -> np.ndarray:
    """Maslov-Sneppen degree-sequence-preserving edge-swap randomization of weighted graph W."""
    W_new = W.copy()
    u_idx, v_idx = np.where(np.triu(W_new, k=1) > 0)
    edges = list(zip(u_idx.tolist(), v_idx.tolist()))
    m = len(edges)
    if m < 4:
        return W_new
    n_trials = swaps_factor * m
    for _ in range(n_trials):
        e1, e2 = rng.choice(m, size=2, replace=False)
        a, b = edges[e1]
        c, d = edges[e2]
        if len({a, b, c, d}) < 4:
            continue
        if rng.random() < 0.5:
            c, d = d, c
        # Proposed new edges: (a, c) with weight W(a,b), and (b, d) with weight W(c,d)
        if W_new[a, c] == 0.0 and W_new[b, d] == 0.0:
            w1 = W_new[a, b]
            w2 = W_new[c, d]
            W_new[a, b] = W_new[b, a] = 0.0
            W_new[c, d] = W_new[d, c] = 0.0
            W_new[a, c] = W_new[c, a] = w1
            W_new[b, d] = W_new[d, b] = w2
            edges[e1] = (min(a, c), max(a, c))
            edges[e2] = (min(b, d), max(b, d))
    return W_new


def run_contact_network_audit() -> dict:
    rng = np.random.default_rng(20260401)
    pdb_j = json.loads(PDB_JSON.read_text(encoding="utf-8"))

    # -------------------------------------------------------------------------
    # 1. KRAS 6-Partner Distal (>10 A) Allostery Benchmark on Active (6GOD) & Inactive (4OBE)
    # -------------------------------------------------------------------------
    net_6god = build_heavy_atom_contact_network("6GOD", "A", "P01116")
    net_4obe = build_heavy_atom_contact_network("4OBE", "A", "P01116")
    dca_kras = {
        int(r["uniprot_pos"]): float(r["delta_ca_RT_A"])
        for r in pdb_j["dms_domain_residue_maps"]["KRAS"]["residues"]
    }

    # Direct empirical test of Theorem 10 on KRAS crystal coordinates:
    # Do high-excursion Delta-Calpha residues have low tertiary 3D packing stiffness k_tert?
    upos_k = net_6god["uniprot_pos"]
    k_tert_k = net_6god["tertiary_stiffness_degree"]
    dca_vec_k = np.array([dca_kras.get(u, 0.0) for u in upos_k])
    rho_stiff_vs_dca_kras, p_stiff_dca_kras = spearmanr(k_tert_k, dca_vec_k)

    dfw = pd.read_excel(CACHE_DMS / "Weng2024_TableS5.xlsx", sheet_name="TableS5", engine="openpyxl")
    muts_k = dfw[dfw["id"] != "WT"].dropna(subset=["mean_kcal/mol"]).copy()
    muts_k["pos"] = muts_k["Pos_real"].astype(int)

    # Precompute 200 Maslov-Sneppen degree-preserving rewired graphs of 6GOD once for speed
    rewired_6god = [degree_preserving_rewire(net_6god["W"], rng, swaps_factor=3) for _ in range(200)]

    kras_tracks = []
    geff_by_partner: dict[str, dict[int, float]] = {}
    ddg_by_partner: dict[str, dict[int, float]] = {}

    upos_4obe = net_4obe["uniprot_pos"]
    u4_idx_map = {u: idx for idx, u in enumerate(upos_4obe)}

    for partner, iface_res in KRAS_PARTNER_INTERFACES.items():
        src_6 = [i for i, u in enumerate(upos_k) if u in iface_res]
        geff_6, iflow_6, _ = laplacian_conductance_and_flow(net_6god["W"], src_6)
        geff_by_partner[partner] = {upos_k[i]: float(geff_6[i]) for i in range(len(upos_k))}

        src_4 = [i for i, u in enumerate(upos_4obe) if u in iface_res]
        geff_4, _, _ = laplacian_conductance_and_flow(net_4obe["W"], src_4)

        ca_k = net_6god["ca_xyz"]
        d_euc = np.min(np.linalg.norm(ca_k[:, None, :] - ca_k[src_6][None, :, :], axis=2), axis=1)

        sub_p = muts_k[muts_k["assay"] == partner]
        pos_ddg = sub_p.groupby("pos")["mean_kcal/mol"].apply(lambda s: float(np.mean(np.abs(s)))).to_dict()
        ddg_by_partner[partner] = pos_ddg

        dist_idx = [i for i, u in enumerate(upos_k) if d_euc[i] > 10.0 and u in pos_ddg and u in u4_idx_map]
        y_ddg = np.array([pos_ddg[upos_k[i]] for i in dist_idx])
        dca_d = np.array([dca_kras.get(upos_k[i], 0.0) for i in dist_idx])
        euc_prox = -d_euc[dist_idx]
        iflow_d = iflow_6[dist_idx]
        geff_d = geff_6[dist_idx]
        geff_4_d = np.array([geff_4[u4_idx_map[upos_k[i]]] for i in dist_idx])

        rho_dca = float(spearmanr(dca_d, y_ddg)[0])
        rho_euc = float(spearmanr(euc_prox, y_ddg)[0])
        rho_iflow = float(spearmanr(iflow_d, y_ddg)[0])
        rho_geff = float(spearmanr(geff_d, y_ddg)[0])
        rho_geff_4obe = float(spearmanr(geff_4_d, y_ddg)[0])

        # Hotspot classification AUROC (top quartile distal allosteric sites)
        hot_thresh = float(np.percentile(y_ddg, 75.0))
        y_hot = (y_ddg >= hot_thresh).astype(int)
        auroc_dca = float(roc_auc_score(y_hot, dca_d))
        auroc_euc = float(roc_auc_score(y_hot, euc_prox))
        auroc_geff = float(roc_auc_score(y_hot, geff_d))

        # 200x Node-permutation null & 200x Maslov-Sneppen degree-preserving rewiring null
        null_node = np.array([
            float(spearmanr(geff_d[rng.permutation(len(geff_d))], y_ddg)[0]) for _ in range(200)
        ])
        p_node = float((1 + np.sum(null_node >= rho_geff)) / 201.0)

        null_rewire = np.empty(200, dtype=float)
        for r_i, W_rw in enumerate(rewired_6god):
            g_rw, _, _ = laplacian_conductance_and_flow(W_rw, src_6)
            null_rewire[r_i] = float(spearmanr(g_rw[dist_idx], y_ddg)[0])
        p_rewire = float((1 + np.sum(null_rewire >= rho_geff)) / 201.0)
        z_rewire = float((rho_geff - np.mean(null_rewire)) / max(float(np.std(null_rewire)), 1e-9))

        kras_tracks.append({
            "partner": partner,
            "n_distal_gt_10A_residues": len(dist_idx),
            "spearman_rho_static_delta_ca": round(rho_dca, 4),
            "spearman_rho_euclidean_proximity": round(rho_euc, 4),
            "spearman_rho_laplacian_current_flow": round(rho_iflow, 4),
            "spearman_rho_laplacian_effective_conductance_6GOD": round(rho_geff, 4),
            "spearman_rho_laplacian_effective_conductance_4OBE_inactive": round(rho_geff_4obe, 4),
            "gain_geff_over_euclidean": round(rho_geff - rho_euc, 4),
            "gain_geff_over_static_dca": round(rho_geff - rho_dca, 4),
            "hotspot_top25pct_auroc_static_dca": round(auroc_dca, 4),
            "hotspot_top25pct_auroc_euclidean": round(auroc_euc, 4),
            "hotspot_top25pct_auroc_laplacian_geff": round(auroc_geff, 4),
            "node_permutation_200x_p_value": round(p_node, 5),
            "degree_preserving_rewire_200x_null_mean": round(float(np.mean(null_rewire)), 4),
            "degree_preserving_rewire_200x_z_score": round(z_rewire, 3),
            "degree_preserving_rewire_200x_p_value": round(p_rewire, 5),
        })

    # Cross-effector topological specificity check: Switch-1 (RAF1) vs Switch-2/Helix (DARPin K27)
    shared_non_iface = sorted(
        set(upos_k)
        - set(KRAS_PARTNER_INTERFACES["RAF1"])
        - set(KRAS_PARTNER_INTERFACES["DARPin K27"])
    )
    shared_non_iface = [
        u for u in shared_non_iface
        if u in ddg_by_partner["RAF1"] and u in ddg_by_partner["DARPin K27"]
    ]
    g_raf_vec = np.array([geff_by_partner["RAF1"][u] for u in shared_non_iface])
    g_k27_vec = np.array([geff_by_partner["DARPin K27"][u] for u in shared_non_iface])
    y_raf_vec = np.array([ddg_by_partner["RAF1"][u] for u in shared_non_iface])
    y_k27_vec = np.array([ddg_by_partner["DARPin K27"][u] for u in shared_non_iface])
    # Differential conductance log(G_RAF1 / G_K27) vs differential allosteric sensitivity |ddG_RAF1| - |ddG_K27|
    diff_g = np.log(g_raf_vec / np.maximum(g_k27_vec, 1e-8))
    diff_y = y_raf_vec - y_k27_vec
    rho_cross_spec, p_cross_spec = spearmanr(diff_g, diff_y)

    # -------------------------------------------------------------------------
    # 2. Faure et al. Nature 2022 Domains: PSD95-PDZ3 (1BE9), GRB2-SH3 (2VWF), GB1 (1FCC)
    # -------------------------------------------------------------------------
    dfs7 = pd.read_excel(CACHE_DMS / "Faure2022_TableS7.xlsx", sheet_name="TableS7", engine="openpyxl")
    domain_configs = [
        ("PSD95-PDZ3", "PSD95_PDZ3", "1BE9", "A", "P31016", [300, 420], (311, 394)),
        ("GRB2-SH3", "GRB2_SH3", "2VWF", "A", "P62993", [158, 217], (1, 56)),
        ("GB1", "GB1", "1FCC", "B", "P06654", [226, 285], (2, 56)),
    ]

    faure_tracks = []
    for dom_name, sys_k, pdb_id, ch, uid, win, auth_rng in domain_configs:
        net_d = build_heavy_atom_contact_network(pdb_id, ch, uid, win, auth_filter_range=auth_rng)
        res_j = {int(r["pdb_auth_pos"]): r for r in pdb_j["dms_domain_residue_maps"][sys_k]["residues"]}
        auths = net_d["auth_pos"]
        od = np.array([float(res_j.get(a, {}).get("ortho_dist_A", 99.9)) for a in auths])
        dca_v = np.array([float(res_j.get(a, {}).get("delta_ca_RT_A", 0.0)) for a in auths])
        src_d = [i for i in range(len(auths)) if od[i] < 5.0]
        geff_d, iflow_d, _ = laplacian_conductance_and_flow(net_d["W"], src_d)

        sub = dfs7[(dfs7["protein"] == dom_name) & (dfs7["mut_order"] == 1)].dropna(subset=["b_ddg_pred", "Pos_ref"])
        pos_b = sub.groupby(sub["Pos_ref"].astype(int))["b_ddg_pred"].apply(lambda s: float(np.mean(np.abs(s)))).to_dict()

        idx_non_ortho = [i for i, a in enumerate(auths) if od[i] > 5.0 and a in pos_b]
        yb = np.array([pos_b[auths[i]] for i in idx_non_ortho])
        rho_dca_d = float(spearmanr(dca_v[idx_non_ortho], yb)[0])
        rho_euc_d = float(spearmanr(-od[idx_non_ortho], yb)[0])
        rho_iflow_d = float(spearmanr(iflow_d[idx_non_ortho], yb)[0])
        rho_geff_d = float(spearmanr(geff_d[idx_non_ortho], yb)[0])

        hot_t = float(np.percentile(yb, 75.0))
        yh = (yb >= hot_t).astype(int)
        auroc_geff_d = float(roc_auc_score(yh, geff_d[idx_non_ortho]))
        auroc_euc_d = float(roc_auc_score(yh, -od[idx_non_ortho]))
        auroc_dca_d = float(roc_auc_score(yh, dca_v[idx_non_ortho]))

        geff_no = geff_d[idx_non_ortho]
        null_node_d = np.array([
            float(spearmanr(geff_no[rng.permutation(len(geff_no))], yb)[0]) for _ in range(200)
        ])
        p_node_d = float((1 + np.sum(null_node_d >= rho_geff_d)) / 201.0)

        null_rw_d = np.empty(200, dtype=float)
        for r_i in range(200):
            W_rw = degree_preserving_rewire(net_d["W"], rng, swaps_factor=3)
            g_rw, _, _ = laplacian_conductance_and_flow(W_rw, src_d)
            null_rw_d[r_i] = float(spearmanr(g_rw[idx_non_ortho], yb)[0])
        p_rw_d = float((1 + np.sum(null_rw_d >= rho_geff_d)) / 201.0)
        z_rw_d = float((rho_geff_d - np.mean(null_rw_d)) / max(float(np.std(null_rw_d)), 1e-9))

        rho_stiff_dca_d = float(spearmanr(net_d["tertiary_stiffness_degree"], dca_v)[0])

        faure_tracks.append({
            "domain": dom_name,
            "pdb_id": pdb_id,
            "n_non_orthosteric_gt_5A_residues": len(idx_non_ortho),
            "spearman_rho_stiffness_vs_static_dca": round(rho_stiff_dca_d, 4),
            "spearman_rho_static_delta_ca": round(rho_dca_d, 4),
            "spearman_rho_euclidean_proximity": round(rho_euc_d, 4),
            "spearman_rho_laplacian_current_flow": round(rho_iflow_d, 4),
            "spearman_rho_laplacian_effective_conductance": round(rho_geff_d, 4),
            "gain_geff_over_euclidean": round(rho_geff_d - rho_euc_d, 4),
            "hotspot_top25pct_auroc_static_dca": round(auroc_dca_d, 4),
            "hotspot_top25pct_auroc_euclidean": round(auroc_euc_d, 4),
            "hotspot_top25pct_auroc_laplacian_geff": round(auroc_geff_d, 4),
            "node_permutation_200x_p_value": round(p_node_d, 5),
            "degree_preserving_rewire_200x_z_score": round(z_rw_d, 3),
            "degree_preserving_rewire_200x_p_value": round(p_rw_d, 5),
        })

    all_9_dca = [t["spearman_rho_static_delta_ca"] for t in kras_tracks] + [
        t["spearman_rho_static_delta_ca"] for t in faure_tracks
    ]
    all_9_euc = [t["spearman_rho_euclidean_proximity"] for t in kras_tracks] + [
        t["spearman_rho_euclidean_proximity"] for t in faure_tracks
    ]
    all_9_geff = [t["spearman_rho_laplacian_effective_conductance_6GOD"] for t in kras_tracks] + [
        t["spearman_rho_laplacian_effective_conductance"] for t in faure_tracks
    ]

    payload = {
        "module": "module5_contact_network_strain_allostery",
        "epistemic_tag": "[OBSERVED DATA]",
        "model_free_parameters": 0,
        "heavy_atom_contact_cutoff_A": 4.5,
        "n_benchmark_tracks": 9,
        "summary_across_9_tracks": {
            "tracks_with_negative_static_dca_correlation": int(sum(1 for v in all_9_dca if v < 0.0)),
            "tracks_with_positive_laplacian_geff_correlation": int(sum(1 for v in all_9_geff if v > 0.0)),
            "tracks_where_laplacian_geff_beats_euclidean": int(
                sum(1 for g, e in zip(all_9_geff, all_9_euc) if g > e)
            ),
            "mean_spearman_static_dca": round(float(np.mean(all_9_dca)), 4),
            "mean_spearman_euclidean_proximity": round(float(np.mean(all_9_euc)), 4),
            "mean_spearman_laplacian_geff": round(float(np.mean(all_9_geff)), 4),
        },
        "theorem10_crystal_stiffness_vs_excursion_verification": {
            "kras_6GOD_vs_4OBE_spearman_k_tert_vs_delta_ca": round(float(rho_stiff_vs_dca_kras), 4),
            "kras_two_sided_p_value": round(float(p_stiff_dca_kras), 6),
        },
        "kras_cross_effector_topological_specificity": {
            "n_shared_non_interface_residues_RAF1_vs_K27": len(shared_non_iface),
            "spearman_rho_log_conductance_ratio_vs_differential_ddG": round(float(rho_cross_spec), 4),
            "two_sided_p_value": round(float(p_cross_spec), 6),
        },
        "kras_6partner_distal_gt10A_tracks": kras_tracks,
        "faure2022_domain_non_orthosteric_gt5A_tracks": faure_tracks,
    }
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    s9 = payload["summary_across_9_tracks"]
    print(
        f"[Module 5] Zero-fit 3D Contact-Graph Laplacian audit across 9 tracks: "
        f"static dCA negative={s9['tracks_with_negative_static_dca_correlation']}/9 (mean rho={s9['mean_spearman_static_dca']:+.3f}) -> "
        f"Euclidean mean rho={s9['mean_spearman_euclidean_proximity']:+.3f} -> "
        f"Laplacian G_eff positive={s9['tracks_with_positive_laplacian_geff_correlation']}/9 "
        f"(beats Euclidean on {s9['tracks_where_laplacian_geff_beats_euclidean']}/9, mean rho={s9['mean_spearman_laplacian_geff']:+.3f})"
    )
    print(
        f"  - Theorem 10 crystal verification (KRAS k_tert vs dCA): rho={rho_stiff_vs_dca_kras:+.3f} (p={p_stiff_dca_kras:.2e}) | "
        f"Cross-effector specificity (RAF1 vs K27): rho={rho_cross_spec:+.3f} (p={p_cross_spec:.2e})"
    )
    for t in kras_tracks:
        print(
            f"  - KRAS {t['partner']:10s} (n={t['n_distal_gt_10A_residues']:3d}): "
            f"dCA={t['spearman_rho_static_delta_ca']:+.3f} | Euc={t['spearman_rho_euclidean_proximity']:+.3f} | "
            f"G_eff(6GOD)={t['spearman_rho_laplacian_effective_conductance_6GOD']:+.3f} "
            f"[4OBE={t['spearman_rho_laplacian_effective_conductance_4OBE_inactive']:+.3f}, "
            f"AUROC={t['hotspot_top25pct_auroc_laplacian_geff']:.3f}, rewire z={t['degree_preserving_rewire_200x_z_score']:+.2f}, p={t['degree_preserving_rewire_200x_p_value']:.4f}]"
        )
    for t in faure_tracks:
        print(
            f"  - {t['domain']:11s} (n={t['n_non_orthosteric_gt_5A_residues']:3d}): "
            f"dCA={t['spearman_rho_static_delta_ca']:+.3f} | Euc={t['spearman_rho_euclidean_proximity']:+.3f} | "
            f"G_eff={t['spearman_rho_laplacian_effective_conductance']:+.3f} "
            f"[AUROC={t['hotspot_top25pct_auroc_laplacian_geff']:.3f}, rewire z={t['degree_preserving_rewire_200x_z_score']:+.2f}, p={t['degree_preserving_rewire_200x_p_value']:.4f}]"
        )
    return payload


if __name__ == "__main__":
    run_contact_network_audit()
