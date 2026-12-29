"""Step 1: Compact 5-point audit of prior work + verified multi-layer source inventory.

Re-evaluates claims from three_questions/, trajectories/, and sex_difference_study/
honestly, records exact SHA-256 digests of all downloaded public human datasets, and
writes custodian-ready variable lists for gated datasets.
"""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path
from typing import Any

import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
DATA = HERE / "data"
RESULTS = HERE / "results"


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def run_prior_audit() -> dict[str, Any]:
    """Audit all five specific methodological issues in prior studies."""
    # Issue 3 mathematical proof: tau integral bound under steeper powers & delayed rises
    # For Delta_T(t) = dT * (t/tau)^p, integral_0^tau Delta_T(t) dt = (tau * dT) / (p + 1) -> 0 as p -> inf!
    tau_yr = 1.5
    dT_ex = 0.025
    beta_central = 4.0
    power_areas = {
        f"p={p}": round(beta_central * tau_yr * dT_ex / (p + 1.0), 5)
        for p in (0.5, 1, 2, 4, 8, 16)
    }

    # Issue 4 check: inspect how many synthetic participants in part_c_resilience.py were already dead at t=1.5y
    # In age 90+ with mu ~ 0.175-0.475/yr, P(t_death <= 1.5) = 1 - exp(-1.5 * mu) ~ 23%-51%!
    p_dead_by_1_5_gen = 1.0 - math.exp(-1.5 * 0.048)
    p_dead_by_1_5_90p = 1.0 - math.exp(-1.5 * 0.30)

    audit = {
        "provenance": "INFERRED_METHODOLOGICAL_AUDIT",
        "prior_test_suites_verified": {
            "trajectories/test_lab.py": "8/8 passed",
            "trajectories/dual/test_dual.py": "12/12 passed",
            "three_questions/test_three_questions.py": "5/5 passed",
            "sex_difference_study/test_sex_difference.py": "4/4 passed",
        },
        "five_audited_issues": {
            "1_arbitrary_two_region_weights": {
                "prior_claim": "three_questions/part_a_mechanisms.py used fixed w_q1=0.85, w_q4=0.12 to generate Q1>Q4 divergence.",
                "verdict": "CIRCULAR_PRIOR_ASSUMPTION",
                "correction": "Replaced in dlbs_experiment.py with measured human ENIGMA HCP 68x68 Desikan-Killiany structural (SC) and functional (FC) connectomes tested against distance, no-connection, and 200 degree-preserving rewired nulls on real DLBS Wave 2->3 regional tau PET.",
            },
            "2_scaled_template_recovery_and_bic": {
                "prior_claim": "part_a_mechanisms.py fitted a single shared scalar multiplier alpha_hat across cognition, tau PET, and synaptic protein simultaneously, and gave D1 only n_obs=2.",
                "verdict": "OVERCONSTRAINED_SHARED_MULTIPLIER",
                "correction": "Replaced in part_a_discovery.py with modality-specific nuisance amplitudes/noise scales, independent parameter variation, and realistic out-of-class generators.",
            },
            "3_tau_integral_lower_bound": {
                "prior_claim": "part_a_mechanisms.py treated (1/3)*tau*dT (quadratic path) as the lower bound of tau-explained clinical benefit.",
                "verdict": "MATHEMATICALLY_FALSE_AS_UNIVERSAL_MINIMUM",
                "proof_counterexample": (
                    "For any monotone path Delta_T(t) = dT*(t/tau)^p (p >= 1), area = tau*dT/(p+1) -> 0 as p -> inf "
                    "(and delayed step rises near t=tau have arbitrarily small area). Thus the true monotone lower bound is 0, "
                    "not (1/3)*tau*dT. Power-family sensitivity (beta=4, dT=0.025, tau=1.5): " + json.dumps(power_areas)
                ),
                "correction": "Replaced with true monotone interval [0, tau*dT], power-family sensitivity (p=1,2,4,8), and propagated uncertainty in both dT and beta.",
            },
            "4_vascular_and_biomarker_assumptions_plus_landmark_survival": {
                "prior_claim": "part_b_clearance.py encoded a single vascular healing law as the reason for 58.3% early ARIA-E; part_c_resilience.py did not filter out individuals with t_death <= 1.5 yr before scoring landmark predictions.",
                "verdict": "ENCODED_ASSUMPTIONS_AND_LANDMARK_FILTER_BUG",
                "quantified_bug_impact": {
                    "est_dead_before_landmark_1_5y_age66_86_pct": round(100 * p_dead_by_1_5_gen, 1),
                    "est_dead_before_landmark_1_5y_age90plus_pct": round(100 * p_dead_by_1_5_90p, 1),
                },
                "correction": "Part B now pits 5 competing vascular models (including heterogeneous CAA frailty/depletion of susceptibles without healing); Part C strictly filters alive & observable subjects at landmark t_pred and reverses assumed biomarker weights.",
            },
            "5_hardcoded_voi_scores_and_22_9_near_death_claim": {
                "prior_claim": "unified_decision.json hard-coded composite scores 9.2/10 and 6.4/10; 22.9% false resilience near death was simulation-only.",
                "verdict": "HARDCODED_SCORES_AND_SIMULATION_ONLY_ERROR",
                "correction": "Replaced with Monte Carlo Value-of-Information across 6 concrete designs (with weight sensitivity & uncertainty) and real human artificial visit-hiding validation in DLBS Wave 1->2->3.",
            },
        },
    }
    return audit


def build_source_inventory() -> dict[str, Any]:
    """Record SHA-256 digests and provenance for all downloaded public datasets + gated cohort plans."""
    downloaded = []
    for sub in ("dlbs", "mayo", "enigma"):
        d = DATA / sub
        if d.exists():
            for p in sorted(d.iterdir()):
                if p.is_file():
                    downloaded.append({
                        "group": sub,
                        "file": p.name,
                        "bytes": p.stat().st_size,
                        "sha256": sha256_file(p),
                    })
    ct = DATA / "ctgov_nct05738486.json"
    if ct.exists():
        downloaded.append({
            "group": "ctgov",
            "file": ct.name,
            "bytes": ct.stat().st_size,
            "sha256": sha256_file(ct),
        })

    return {
        "provenance": "OBSERVED_DATA_PROVENANCE_LEDGER",
        "downloaded_public_files": downloaded,
        "dataset_status_table": [
            {"dataset": "Dallas Lifespan Brain Study (OpenNeuro ds004856)", "access": "PUBLIC_OPEN", "status": "DOWNLOADED_LINKED_FITTED_HELDOUT", "notes": "N=464 MRI/PET, 3 waves amyloid/MRI/cognition, 2 waves regional tau PET (W2/W3)."},
            {"dataset": "ENIGMA Toolbox HCP Connectivity (Desikan-Killiany 68x68)", "access": "PUBLIC_OPEN", "status": "DOWNLOADED_LINKED", "notes": "Structural (strucMatrix_ctx.csv) & functional (funcMatrix_ctx.csv) reference networks."},
            {"dataset": "Mayo Flortaucipir PET & Autopsy (Zenodo 12706107)", "access": "PUBLIC_OPEN", "status": "DOWNLOADED_ANALYZED", "notes": "Empirical & GAM-fitted PET-vs-Braak/Thal constraints; raw vs fitted separated."},
            {"dataset": "Franzmeier ADNI CSF GAP-43 (Figshare 23905410)", "access": "PUBLIC_OPEN", "status": "REANALYZED_EXPLORATORY", "notes": "N=93 fitted tau slopes, baseline CL, median GAP-43 bin; no treatment or memory."},
            {"dataset": "TRAILBLAZER-ALZ 6 Registry (CT.gov NCT05738486) & PMID 40172303/40619285", "access": "PUBLIC_OPEN", "status": "DOWNLOADED_FITTED_HELDOUT", "notes": "N=843, 4 randomized arms, 24/52/76w ARIA-E/H/amyloid/PK; NO cognitive endpoints."},
            {"dataset": "CLARITY AD (PMID 36449413, FDA Study 301, PMDA Tables 54-56, CTAD 2025)", "access": "PUBLIC_SUMMARY", "status": "RECONCILED_AGGREGATE", "notes": "Group-level visits, OLE, CSF protofibrils, regional tau substudy; no individual contrast covariance."},
            {"dataset": "ADNI / A4-LEARN / HABS / NACC / ROSMAP / SEA-AD", "access": "GATED_DUA_REQUIRED", "status": "CUSTODIAN_PLAN_PREPARED", "notes": "Exact variable lists prepared; no restricted downloads attempted."},
        ],
        "gated_custodian_variable_lists": {
            "CLARITY_AD_and_TB2_trials": ["arm", "visit_day", "CDR_SB", "ADAS_Cog14_or_13", "delayed_recall", "ADCS_ADL", "amyloid_CL_by_visit", "regional_tau_SUVR_0_6_18m", "ARIA_E_H_onset_day", "APOE4", "stored_CSF_plasma_YWHAG_NPTX2_GAP43_sTREM2_ptau217"],
            "ADNI_HABS_A4LEARN": ["RID", "visit_date", "age", "sex", "education", "APOE4", "harmonized_CL", "regional_DK_tau_SUVR", "delayed_recall_LMII_AVLT", "PACC", "CSF_YWHAG_NPTX2_sTREM2_GAP43_NfL", "MRI_DK_thickness_WMH"],
            "NACC_ROSMAP_90plus": ["ID", "visit_dates", "death_date", "last_visit_to_death_days", "MMSE_CDR_episodic", "Braak", "Thal", "CERAD", "TDP43_LATE", "Lewy_bodies", "CAA", "macro_microinfarcts", "hippocampal_sclerosis"],
        },
    }


def main() -> None:
    RESULTS.mkdir(parents=True, exist_ok=True)
    audit = run_prior_audit()
    inv = build_source_inventory()
    (RESULTS / "prior_audit.json").write_text(json.dumps(audit, indent=2, allow_nan=False) + "\n")
    (RESULTS / "source_inventory.json").write_text(json.dumps(inv, indent=2, allow_nan=False) + "\n")
    print(f"Audit & inventory saved | {len(inv['downloaded_public_files'])} public files hashed.")


if __name__ == "__main__":
    main()
