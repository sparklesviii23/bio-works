#!/bin/sh
# Build the four libraries one module at a time, in dependency order.
#
# This Lake version has no job-limit flag, and a plain `lake build` compiles
# many modules in parallel, which can exhaust memory on small machines.
# Here every `lake build <module>` call finds all imports already built, so at
# most one `lean` process runs at any moment.
#
# Usage: sh build_sequential.sh
set -eu
cd "$(dirname "$0")"
libs="IsolatedPairs HairpinMinimum WobbleModels BalancedDesign"
export LEAN_NUM_THREADS="${LEAN_NUM_THREADS:-1}"

order=$(python3 - $libs <<'PY'
import os, re, sys
libs = sys.argv[1:]
mods = {}
for lib in libs:
    for f in sorted(os.listdir(lib)):
        if f.endswith(".lean"):
            m = f"{lib}.{f[:-5]}"
            text = open(os.path.join(lib, f), encoding="utf-8").read()
            deps = re.findall(r"^\s*(?:public\s+)?import\s+(\S+)", text, re.M)
            mods[m] = [d for d in deps if d.split(".")[0] in libs]
done, out = set(), []
def visit(m, stack=()):
    if m in done:
        return
    if m in stack:
        sys.exit(f"import cycle at {m}")
    for d in mods.get(m, []):
        visit(d, stack + (m,))
    done.add(m)
    out.append(m)
for m in sorted(mods):
    visit(m)
print("\n".join(out))
PY
)

total=$(echo "$order" | wc -l | tr -d ' ')
i=0
for m in $order; do
  i=$((i+1))
  printf '[%s/%s] %s\n' "$i" "$total" "$m"
  if out=$(lake build "$m" 2>&1); then
    echo "$out" | grep -E '✔ .*Built [A-Z]' | sed 's/^/    /' || true
  else
    echo "$out" | grep -E '^error' | head -20
    echo "build FAILED at $m"
    exit 1
  fi
done
echo "sequential build complete: $total modules"
