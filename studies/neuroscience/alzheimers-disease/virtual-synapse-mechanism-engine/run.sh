#!/bin/sh
# No network unless the public command is explicitly selected. No installs.
set -eu
cd "$(dirname "$0")"
df -h .
available=$(df -Pk . | awk 'END{print $4}')
if [ "$available" -lt 512000 ]; then
    echo "Under 500 MiB available. Stopping before creating scratch files." >&2
    exit 1
fi
sibling="../bio-works-alzheimer/amyloid-paradox-identifiability/trajectories/.venv/bin/python"
if [ -z "${PYTHON:-}" ]; then
    if [ -x "$sibling" ]; then PYTHON=$sibling; else PYTHON=python3; fi
fi
export SLICE_JOBS="${SLICE_JOBS:-6}" PYTHONDONTWRITEBYTECODE=1 PYTHONNOUSERSITE=1
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1
export PYTEST_DISABLE_PLUGIN_AUTOLOAD=1
mkdir -p .work
export TMPDIR="$PWD/.work" CLANG_MODULE_CACHE_PATH="$PWD/.work/clang"
export XDG_CACHE_HOME="$TMPDIR/cache" MPLCONFIGDIR="$TMPDIR/mpl" PYTHONPYCACHEPREFIX="$TMPDIR/pycache"
export PYTHONHASHSEED=0
run_module() {
    printf '\n[ %s ]\n' "$*"
    "$PYTHON" -B -u -m "$@"
}
test_slice() {
    run_module pytest -q -p no:cacheprovider --basetemp="$TMPDIR/test-$$" "$@"
}
phase_done() {
    printf '\nPhase %s completed\n' "$1"
    du -sh .
}
render_slice() {
    run_module src.view
    run_module audit.browser
    run_module src.figures
    run_module src.reporting
    run_module audit.independent_verify --seal
    phase_done 5
}
case "${1:-verify}" in
  rebuild)
    run_module src.verify_physics
    test_slice tests/test_physics_invariants.py
    phase_done 1
    run_module src.empirical_constraints
    run_module src.landscape
    test_slice tests/test_mechanisms.py
    phase_done 2
    run_module src.neptune_discovery
    run_module src.locked
    run_module src.neptune_challenges
    run_module src.atlas
    test_slice tests/test_neptune.py tests/test_public_holdout.py tests/test_public_activity.py
    phase_done 3
    run_module src.sensitivity
    run_module src.order_window
    run_module src.rechallenge
    run_module src.spiking
    run_module src.strict_orders
    run_module src.memory
    run_module src.structural_challenge
    run_module src.separate
    run_module src.discriminate
    run_module src.challenge_rule
    run_module src.rate_challenge
    run_module src.matched_readings
    run_module src.two_readings
    run_module src.redesign
    run_module src.kinetic_bound
    run_module src.periodic
    run_module src.energy_bridge
    run_module src.energy_limits
    run_module src.residual_bounds
    run_module src.ordinal_challenge
    run_module src.crossing
    run_module src.history_limit
    run_module src.stationary
    run_module src.binding_evidence
    run_module src.pulse_order
    run_module src.optical_bridge
    run_module src.optical_search
    run_module src.coherence
    run_module src.joint_check
    run_module audit.independent_verify --science
    test_slice tests
    phase_done 4
    render_slice
    ;;
  verify)
    test_slice tests
    run_module audit.independent_verify
    du -sh .
    ;;
  hashes)
    run_module audit.independent_verify --hashes
    du -sh .
    ;;
  public)
    run_module src.biological_sources --check-public
    run_module src.public_holdout --check-public
    run_module src.public_activity --check-public
    du -sh .
    ;;
  render)
    render_slice
    ;;
  *)
    echo 'Usage: ./run.sh [verify|hashes|rebuild|public|render]' >&2
    exit 2
    ;;
esac
rmdir .work 2>/dev/null || true
