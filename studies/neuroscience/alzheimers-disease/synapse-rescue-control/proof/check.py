"""[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]
Check the local model in memory, without a package build or network access.
"""
from pathlib import Path
import os
import re
import subprocess

HERE = Path(__file__).resolve().parent
LEAN = Path(os.environ.get("RESCUE_LEAN", Path.home() /
            ".elan/toolchains/leanprover--lean4---v4.34.0-rc1/bin/lean")).resolve()
PACKAGES = Path(os.environ.get("RESCUE_PACKAGES", Path.home() /
                "Projects/bio-works/amyloid-paradox-identifiability/formal_verification/.lake/packages")).resolve()
STANDARD = {"propext", "Classical.choice", "Quot.sound"}


def environment():
    if not LEAN.is_file():
        raise SystemExit("Set RESCUE_LEAN to the direct Lean binary (4.34.0-rc1).")
    libs = sorted(p for p in PACKAGES.glob("*/.lake/build/lib/lean") if p.is_dir())
    if not any((p / "Mathlib/Analysis/SpecialFunctions/ExpDeriv.olean").is_file() for p in libs):
        raise SystemExit("Set RESCUE_PACKAGES to the prebuilt Mathlib .lake/packages directory.")
    scratch = HERE / ".tmp"
    scratch.mkdir(exist_ok=True)
    return dict(os.environ, LEAN_PATH=os.pathsep.join(map(str, libs)), TMPDIR=str(scratch))


def check(source, strict=True):
    env = environment()
    proc = subprocess.run([LEAN, "-DwarningAsError=true", "--stdin"], input=source, cwd=HERE,
                          env=env, text=True, capture_output=True, timeout=300)
    out = proc.stdout + proc.stderr
    if proc.returncode or (strict and "warning:" in out):
        raise SystemExit(out)
    return out


def main():
    print(__doc__, flush=True)
    print(subprocess.check_output([LEAN, "--version"], env=environment(), cwd=HERE, text=True).strip(),
          flush=True)
    source = (HERE / "Rescue.lean").read_text()
    forbidden = re.search(r"\b(?:sorry|admit|axioms?|unsafe|native_decide|set_option)\b", source)
    if forbidden:
        raise SystemExit(f"Rejected declaration or option: {forbidden[0]}")
    names = re.findall(r"^theorem\s+(\w+)", source, re.MULTILINE)
    if not names or len(set(names)) != len(names):
        raise SystemExit("Empty or duplicate inventory")
    queries = "".join(f"#print axioms Rescue.{n}\n" for n in names)
    out = check(source + "\n" + queries)
    for name in names:
        key = re.escape(f"'Rescue.{name}'")
        result = re.search(key + r" (?:does not depend on any axioms|depends on axioms:\s*\[([^]]*)\])", out)
        if not result:
            raise SystemExit(f"Missing dependency record for {name}\n{out}")
        used = {s.strip() for s in (result[1] or "").split(",") if s.strip()}
        if used - STANDARD:
            raise SystemExit(f"Unexpected dependencies for {name}: {used - STANDARD}")
        print(f"{name}: {', '.join(sorted(used)) or 'none'}")
    print(f"{len(names)} theorems checked. Zero warnings. Standard dependencies only.")


if __name__ == "__main__":
    main()
