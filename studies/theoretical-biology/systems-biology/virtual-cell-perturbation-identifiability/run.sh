#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
python_bin="${PYTHON:-python3}"
export PYTHONUNBUFFERED=1
geo=false
predictions=false
neural=false
for arg in "$@"; do
    case "$arg" in
        --refresh-geo) geo=true ;;
        --refresh-predictions) predictions=true ;;
        --refresh-neural) neural=true ;;
        *) echo "Usage: ./run.sh [--refresh-geo] [--refresh-predictions] [--refresh-neural]" >&2; exit 2 ;;
    esac
done
"$python_bin" -m src.module1_theorems_symbolic_verify
if "$geo"; then
    "$python_bin" -m src.fetch_and_audit_perturbseq
fi
"$python_bin" -m src.module2_empirical_perturbseq_wall
"$python_bin" -m src.module3_optimal_combinatorial_design
if "$geo"; then
    "$python_bin" -m src.module4_cross_lineage_and_timeseries_thm5 --refresh-geo
else
    "$python_bin" -m src.module4_cross_lineage_and_timeseries_thm5
fi
"$python_bin" -m src.module5_multimodal_priors_off_manifold
"$python_bin" -m src.module6_foundation_model_benchmark_audit
"$python_bin" -m src.module7_threshold
if "$predictions"; then
    "$python_bin" -m src.prepare_prediction_moments
fi
"$python_bin" -m src.module8_prediction_errors
"$python_bin" -m src.module9_readout_interventions
if "$neural"; then
    "$python_bin" -m src.refresh_neural
fi
"$python_bin" -m src.adapter_experiments
"$python_bin" -m src.scbert_frozen
"$python_bin" -m src.incremental_features
"$python_bin" -m src.static_gene_trial
"$python_bin" -m src.module10_pretraining
"$python_bin" -m src.composition_trial
"$python_bin" -m src.alias_check
"$python_bin" -m src.build_reports
"$python_bin" -m src.build_followup
"$python_bin" -m src.build_diagnostics
"$python_bin" -m src.build_pretraining
"$python_bin" -m src.build_external
"$python_bin" -m src.build_explorer
"$python_bin" -m pytest -q
"$python_bin" audit/independent_verify.py
