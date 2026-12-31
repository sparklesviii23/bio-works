#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
PY_SYM="${PY_SYM:-/Users/vii/Projects/bio/ph-audit/.venv/bin/python}"
PY_DATA="${PY_DATA:-/Users/vii/Projects/bio/bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python}"

"$PY_SYM" "$ROOT/src/module1_symbolic_theorems.py"
"$PY_DATA" "$ROOT/src/module2_global_kinetics_pareto_audit.py"
"$PY_DATA" "$ROOT/src/module3_kie_cabp_thermodynamic_probes.py"
"$PY_DATA" "$ROOT/src/module4_pdb_active_site_electrostatics.py"
"$PY_DATA" "$ROOT/src/module5_mutational_escape_and_design_map.py"
"$PY_SYM" "$ROOT/src/module6_spin_loop6_leaf_theorems.py"
"$PY_DATA" "$ROOT/src/module7_dms_8760_and_loop6_dynamics.py"
"$PY_DATA" "$ROOT/src/module8_sequence_design_blueprint.py"
"$PY_DATA" "$ROOT/src/build_reports.py"
"$PY_DATA" "$ROOT/src/build_explorer.py"
"$PY_DATA" -m pytest -q "$ROOT/tests/test_rubisco_pareto.py"
"$PY_DATA" "$ROOT/audit/independent_verify.py"
