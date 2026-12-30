"""Re-elaborate all Lean declarations and inspect every theorem's dependencies.

No project build, network access, package resolution or external write is needed.
"""
from pathlib import Path
import math
import os
import re
import subprocess

ROOT = Path(__file__).resolve().parent
TEMP = ROOT / ".tmp"
TOOLCHAIN = "leanprover/lean4:v4.34.0-rc1"
PACKAGES = Path(
    "/Users/vii/Projects/bio-works/amyloid-paradox-identifiability/"
    "formal_verification/.lake/packages"
)
FILES = ("Hysteresis.lean", "Steps.lean", "Frequency.lean", "Control.lean", "Restart.lean", "Matched.lean", "Bracket.lean", "Calendar.lean")
KERNEL = {"propext", "Classical.choice", "Quot.sound"}


def environment():
    TEMP.mkdir(exist_ok=True)
    env = dict(os.environ, TMPDIR=str(TEMP), ELAN_TOOLCHAIN=TOOLCHAIN)
    # Use a direct toolchain path if available, so no download can be triggered.
    home = Path(env.get("ELAN_HOME", str(Path.home() / ".elan")))
    directory = TOOLCHAIN.replace("/", "--").replace(":", "---")
    lean = home / "toolchains" / directory / "bin" / "lean"
    override = env.get("SEPARATOR_LEAN")
    if override:
        lean = Path(override).expanduser().resolve()
    if not lean.is_file():
        raise SystemExit("Set SEPARATOR_LEAN to the installed Lean 4.34.0-rc1 binary.")
    packages = Path(env.get("SEPARATOR_PACKAGES", str(PACKAGES))).expanduser()
    libs = sorted(p.resolve() for p in packages.glob("*/.lake/build/lib/lean") if p.is_dir())
    if not any((p / "Mathlib" / "Analysis" / "SpecialFunctions" /
                "ExpDeriv.olean").is_file() for p in libs):
        raise SystemExit("Set SEPARATOR_PACKAGES to a compatible prebuilt Mathlib package directory.")
    env["LEAN_PATH"] = os.pathsep.join(map(str, libs))
    version = subprocess.check_output(
        [lean, "--version"], env=env, cwd=ROOT, text=True
    ).strip()
    if "version 4.34.0-rc1," not in version:
        raise SystemExit("Unexpected Lean version: " + version)
    print(version, flush=True)
    return lean, env


def verify(file, lean, env):
    source = (ROOT / file).read_text(encoding="utf-8")
    forbidden = re.search(r"\b(?:sorry|admit|axiom|axioms|unsafe|native_decide)\b", source)
    if forbidden:
        raise RuntimeError(f"{file}: disallowed token {forbidden[0]}")
    names = re.findall(r"^theorem\s+(\w+)", source, re.MULTILINE)
    if not names or len(set(names)) != len(names):
        raise RuntimeError(f"{file}: unexpected theorem inventory")
    # Elaborate the intact source, with dependency queries appended in memory.
    queries = "".join(f"#print axioms Separator.{name}\n" for name in names)
    p = subprocess.run(
        [lean, "-DwarningAsError=true", "--stdin"], env=env, cwd=ROOT,
        text=True, input=source+"\n"+queries, stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT, timeout=300
    )
    if p.returncode:
        raise SystemExit(f"{file}: Lean failed.\n{p.stdout}")
    for name in names:
        key = "'Separator." + name + "'"
        if key + " does not depend on any axioms" in p.stdout:
            continue
        match = re.search(re.escape(key) + r" depends on axioms:\s*\[([^]]*)\]", p.stdout)
        if not match:
            raise RuntimeError(f"{file}: missing dependency report for {name}.\n{p.stdout}")
        dependencies = {x.strip() for x in match[1].split(",")}
        if not dependencies <= KERNEL:
            raise RuntimeError(f"{file}: unexpected dependencies for {name}: {dependencies}")
    print(f"{file}  {len(names)} theorems checked", flush=True)
    return len(names)


def numerical_checks():
    # Dimensionless equal-window curvature, independent of subject gain.
    lo, hi = 1.0, 3.0
    for _ in range(60):
        z = (lo + hi) / 2
        if math.expm1(z) < 3*z:
            lo = z
        else:
            hi = z
    z = (lo+hi)/2
    if not (1.903 < z < 1.904 and 2.746 < z/math.log(2) < 2.747):
        raise RuntimeError("Equal-window optimum check failed.")
    print(f"Equal-window optimum for fixed contrast noise  d/h = {z/math.log(2):.7f}")
    # Dimensionless sinusoidal peak period.
    print(f"Sinusoidal maximum area per cycle  P/h = {2*math.pi/math.log(2):.7f}")


def control_checks():
    # A nontrivial common transfer and a different stable sensor chain.
    k = math.log(2)/14
    omega = k
    h = k/complex(k, -omega)
    z = complex(.7, -.2)
    f = complex(.25, .6)
    g = complex(.9, -.1)
    p = z*f
    y = z*f*h
    trial = z*g*h / p
    calibration = g/f
    swap = f*h/g
    if max(abs(y/p-h), abs(trial/calibration-h), abs(trial*swap-h*h)) > 1e-12:
        raise RuntimeError("Two-channel cancellation check failed.")
    # Phase convention: positive quadrature corresponds to lag.
    if abs(h-complex(.5,.5)) > 1e-12:
        raise RuntimeError("Unexpected coefficient sign.")
    delta = abs(h-1)/(1+abs(h))
    n = 1 + (h-1)/(1+abs(h))
    m = n/h
    if max(abs(abs(m-1)-delta), abs(abs(n-1)-delta), abs(m*h-n)) > 1e-12:
        raise RuntimeError("Sharp mismatch boundary check failed.")
    h_min, h_max = 3.5, 90.
    period = 2*math.pi/math.log(2)*math.sqrt(h_min*h_max)
    gap = math.sqrt(h_min/(h_min+h_max))
    for half_time in (h_min, 7., 14., 30., h_max):
        speed = math.log(2)/half_time
        center = speed/complex(speed, -2*math.pi/period)
        if min(abs(center), abs(center-1)) < gap-1e-12:
            raise RuntimeError("Unknown-speed distance check failed.")
    print(f"Tuned relative mismatch boundary  {delta:.7f}")
    print(f"3.5–90 day band  period = {period:.5f} days, half-gap = {gap/2:.7f}")


def restart_check():
    # Dimensionless illustration with one half-time as the unit.
    k = math.log(2)
    X, E, U = .25, .75, 1.
    point = math.log((U-X)/(U-E))/k
    width = 1.
    phi = -math.expm1(-k*width)/(k*width)
    start = math.log((U-X)*phi/(U-E))/k
    value = U-(U-X)*math.exp(-k*point)
    mean = U-(U-X)*(math.exp(-k*start)-math.exp(-k*(start+width)))/(k*width)
    if not (0 < start < point and max(abs(value-E), abs(mean-E)) < 1e-12):
        raise RuntimeError("Return sign boundary check failed.")
    print(f"Return illustration in half-times  point = {point:.6f}, window start = {start:.6f}")


def main():
    lean, env = environment()
    count = sum(verify(name, lean, env) for name in FILES)
    print(f"Verified {count} theorems with only standard kernel dependencies.")
    numerical_checks()
    control_checks()
    restart_check()


if __name__ == "__main__":
    main()
