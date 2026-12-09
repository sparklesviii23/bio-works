"""Axiom audit: every headline declaration may use only propext, Classical.choice, Quot.sound."""
import json, os, re, subprocess, sys, tempfile
OK = {"propext", "Classical.choice", "Quot.sound"}
spec = json.load(open("audit/headline.json"))
log = open("audit/headline-axioms.txt", "w")
total = 0
for module, names in spec.items():
    fd, path = tempfile.mkstemp(suffix=".lean", dir=".")
    with os.fdopen(fd, "w") as f:
        f.write(f"import {module}\n" + "".join(f"#print axioms {n}\n" for n in names))
    r = subprocess.run(["lake", "env", "lean", path], capture_output=True, text=True)
    os.unlink(path)
    out = " ".join((r.stdout + r.stderr).split())
    log.write(f"-- {module}\n{out}\n")
    if r.returncode != 0 or "error" in out:
        sys.exit(f"Lean error in {module}: {out[:400]}")
    for n in names:
        m = re.search(re.escape(f"'{n}'") + r" (does not depend on any axioms|depends on axioms: \[([^\]]*)\])", out)
        if not m:
            sys.exit(f"no axiom report for {n}")
        used = {a.strip() for a in (m.group(2) or "").split(",") if a.strip()}
        if not used <= OK:
            sys.exit(f"non-standard axioms in {n}: {sorted(used - OK)}")
        total += 1
print(f"axiom audit: {total} headline declarations, standard axioms only")
