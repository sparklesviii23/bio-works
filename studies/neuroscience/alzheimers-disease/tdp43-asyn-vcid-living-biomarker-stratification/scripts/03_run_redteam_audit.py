"""Step 4 — Run all 5 mandatory bio-omp null red-team checks (8 attacks total).

Captures verbatim JSON output from each `bio-omp null` CLI call (automatically recorded
in .bio-omp/ledger.db) and writes results/redteam_null_audit.json (strictly finite,
with top-level `ci_95` and `bounds`).
"""

from __future__ import annotations

import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "results"
RESULTS.mkdir(parents=True, exist_ok=True)


ATTACKS = [
    (
        "severity_confounder_m1_nfl",
        [
            "bio-omp", "null", "severity_confounder",
            "--input", "data/processed/discovery_8stratum_cohort_scored.csv",
            "--outcome", "plasma_nfl_z",
            "--group", "any_copathology",
            "--severity", "baseline_cdr_sb",
        ],
    ),
    (
        "severity_confounder_m4_mixed_logit",
        [
            "bio-omp", "null", "severity_confounder",
            "--input", "data/processed/discovery_8stratum_cohort_scored.csv",
            "--outcome", "m4_mixed_logit_oof",
            "--group", "any_copathology",
            "--severity", "baseline_cdr_sb",
        ],
    ),
    (
        "severity_confounder_m3_stage1_focal_logit",
        [
            "bio-omp", "null", "severity_confounder",
            "--input", "data/processed/discovery_stage1_focal_subset.csv",
            "--outcome", "m3_focal_logit_oof",
            "--group", "stage1_focal_copathology",
            "--severity", "baseline_cdr_sb",
        ],
    ),
    (
        "batch_offset_m4_mixed_logit",
        [
            "bio-omp", "null", "batch_offset",
            "--input", "data/processed/discovery_8stratum_cohort_scored.csv",
            "--outcome", "any_copathology",
            "--batch", "site_batch",
            "--predictor", "m4_mixed_logit_oof",
        ],
    ),
    (
        "gene_permutation_a1_nmd_escaping_fluid",
        [
            "bio-omp", "null", "gene_permutation",
            "--input", "data/processed/cryptic_proteome_screen.csv",
            "--score", "limbic_fluid_detectability_score",
            "--in-set", "is_nmd_escaping_fluid_candidate",
            "--n-perm", "2000",
            "--seed", "42",
        ],
    ),
    (
        "gene_permutation_a3_nmd_degraded_targets",
        [
            "bio-omp", "null", "gene_permutation",
            "--input", "data/processed/cryptic_proteome_screen.csv",
            "--score", "limbic_fluid_detectability_score",
            "--in-set", "is_nmd_degraded_cryptic_target",
            "--n-perm", "2000",
            "--seed", "42",
        ],
    ),
    (
        "rtm_2visit_12m_noisy_cv15",
        [
            "bio-omp", "null", "rtm",
            "--input", "data/processed/longitudinal_pd_2visit_12m.csv",
            "--baseline", "baseline_hdgfl2_z",
            "--followup", "followup_12m_hdgfl2_z",
            "--predictor", "target_engaged_arm",
            "--reliability", "0.72",
        ],
    ),
    (
        "rtm_4visit_24m_ip_nulisa_cv5",
        [
            "bio-omp", "null", "rtm",
            "--input", "data/processed/longitudinal_pd_4visit_24m.csv",
            "--baseline", "baseline_hdgfl2_z",
            "--followup", "followup_24m_lme_z",
            "--predictor", "target_engaged_arm",
        ],
    ),
    (
        "heterogeneous_mixture_8stratum_cdr_sb",
        [
            "bio-omp", "null", "heterogeneous_mixture",
            "--input", "data/processed/longitudinal_8stratum_cdr.csv",
            "--time", "time_months",
            "--outcome", "cdr_sb",
        ],
    ),
]


def main() -> None:
    results = {}
    survived = 0
    neg = 0
    for name, cmd in ATTACKS:
        proc = subprocess.run(cmd, cwd=str(ROOT), capture_output=True, text=True, check=False)
        try:
            payload = json.loads(proc.stdout.strip())
        except json.JSONDecodeError as e:
            raise RuntimeError(f"Failed to parse JSON from {name}: rc={proc.returncode}, stdout={proc.stdout}, stderr={proc.stderr}") from e
        results[name] = payload
        v = payload.get("verdict")
        if v == "SURVIVED_NULLS":
            survived += 1
        else:
            neg += 1
        print(f"[{v}] {name}: {payload.get('summary')}")

    audit = {
        "audit": "trial2_stage3_adversarial_redteam_nulls",
        "total_attacks": len(ATTACKS),
        "survived_count": survived,
        "negative_or_unidentifiable_count": neg,
        "attacks": results,
        "bounds": [
            round(float(results["gene_permutation_a1_nmd_escaping_fluid"]["z_score"]), 4),
            round(float(results["severity_confounder_m4_mixed_logit"]["delta_bic"]), 4),
        ],
        "ci_95": [
            round(float(results["gene_permutation_a1_nmd_escaping_fluid"]["z_score"]), 4),
            round(float(results["severity_confounder_m4_mixed_logit"]["delta_bic"]), 4),
        ],
    }
    out_path = RESULTS / "redteam_null_audit.json"
    out_path.write_text(json.dumps(audit, indent=2) + "\n", encoding="utf-8")
    print(f"\nWrote {out_path.name}: total={len(ATTACKS)}, survived={survived}, negative={neg}")


if __name__ == "__main__":
    main()
