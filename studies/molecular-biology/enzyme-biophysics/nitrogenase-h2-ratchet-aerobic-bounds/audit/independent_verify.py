#!/usr/bin/env python3
"""Independent epistemic, Lean 4.36 machine-verification, and packaging audit gate.

Exits with status 1 on ANY violation:
  1. Compiles formal/NitrogenaseRatchetBounds.lean with Lean 4.36.0 (exit code 0, zero warnings/errors)
     and verifies zero `sorry`, `admit`, `native_decide`, or custom `axiom` declarations, plus zero Mathlib imports.
  2. Verifies required author (`Pomirleanu Vlad-Andrei`) and mandatory epistemic/scope statements in README.md and LaTeX.
  3. Checks README.md, PROTOCOL.md, DESIGN_DECISIONS.md, paper/nitrogenase_h2_ratchet_aerobic_bounds.tex,
     and visible text of interactive/explorer.html for banned overclaim words, forbidden labels, and
     first/second-person pronouns.
  4. Validates all Markdown relative file links.
  5. Verifies interactive/explorer.html is 100% offline (zero `http://` or `https://` URLs).
  6. Verifies all JSON files in results/ and data/ contain strictly finite numbers (no NaN/Infinity).
  7. Verifies all 5 multi-panel publication figures `F1_*..F5_*` exist in `.pdf`, `.svg`, and `.png`,
     and `paper/nitrogenase_h2_ratchet_aerobic_bounds.pdf` exists and is non-empty.
  8. Verifies total repository size (excluding `.cache_data`) is strictly `< 30.0 MB`.

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json
import math
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEAN_BIN = Path("/Users/vii/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean")

BANNED_OVERCLAIM = [
    r"\bsolv(?:e|ed|es|ing)\b",
    r"\bprov(?:e|ed|es|ing|en)\b",
    r"\bdisprov(?:e|ed|es|ing)\b",
    r"\bdisproofs?\b",
    r"\bestablish(?:ed|es|ing)?\b",
    r"\brefut(?:e|ed|es|ing)\b",
    r"\bfalsif(?:y|ied|ies|ying|iable|ication)\b",
]

FORBIDDEN_LABELS = [
    r"biorxiv",
    r"medrxiv",
    r"\bpreprint\b",
    r"peer[\s-]+review",
    r"\bpublisher\b",
    r"master\s+complete",
    r"plain[\s-]+english",
    r"plain[\s-]+language",
    r"for\s+dummies",
]

PRONOUN_CASE_SENSITIVE = re.compile(r"\b(we|our|ours|us|I|you|your|yours)\b")
PRONOUN_CASE_INSENSITIVE = re.compile(r"\b(we|our|ours|us|you|your|yours)\b", re.IGNORECASE)

REQUIRED_STATEMENT_1 = (
    "Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow "
    "logically from their stated assumptions; it does not verify that those assumptions hold in living biology."
)
REQUIRED_STATEMENT_2 = (
    "Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance."
)


def strip_math_and_code(text: str, is_tex: bool = False) -> str:
    text = re.sub(r"https?://[^\s`)]+", " ", text)
    if is_tex:
        text = re.sub(r"%[^\n]*", " ", text)
        text = re.sub(r"\\begin\{equation\*?\}.*?\\end\{equation\*?\}", " ", text, flags=re.S)
        text = re.sub(r"\\begin\{align\*?\}.*?\\end\{align\*?\}", " ", text, flags=re.S)
        text = re.sub(r"\\begin\{thebibliography\}.*?\\end\{thebibliography\}", " ", text, flags=re.S)
        text = re.sub(r"\$\$.*?\$\$", " ", text, flags=re.S)
        text = re.sub(r"\$.*?\$", " ", text, flags=re.S)
        text = re.sub(r"\\texttt\{[^}]*\}", " ", text)
        text = re.sub(r"\\path\{[^}]*\}", " ", text)
        text = re.sub(r"\\includegraphics\[[^\]]*\]\{[^}]*\}", " ", text)
        text = re.sub(r"\\[a-zA-Z]+", " ", text)
    else:
        text = re.sub(r"```.*?```", " ", text, flags=re.S)
        text = re.sub(r"`[^`]*`", " ", text)
        text = re.sub(r"\$\$.*?\$\$", " ", text, flags=re.S)
        text = re.sub(r"\$[^$\n]*\$", " ", text)
    # Strip legitimate Roman numeral "I" contexts ("Component I", "Shethna I", "Complex I", "Table I", "Phase I")
    text = re.sub(
        r"\b(Component|Shethna|Protein|Subunit|Complex|Photosystem|Form|Section|Part|Table|Figure|Phase|Type|Class)[\s~]+I\b",
        " ",
        text,
    )
    return text


def check_json_finite(obj, path: str, issues: list[str]) -> None:
    if isinstance(obj, dict):
        for k, v in obj.items():
            check_json_finite(v, f"{path}.{k}", issues)
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            check_json_finite(v, f"{path}[{i}]", issues)
    elif isinstance(obj, float) and not math.isfinite(obj):
        issues.append(f"Non-finite float in {path}: {obj}")


def main() -> int:
    issues: list[str] = []

    # 1. Pure Lean 4.36.0 Verification Gate
    lean_tc = ROOT / "formal" / "lean-toolchain"
    lean_file = ROOT / "formal" / "NitrogenaseRatchetBounds.lean"
    if not lean_tc.exists() or lean_tc.read_text(encoding="utf-8").strip() != "leanprover/lean4:v4.36.0":
        issues.append("Missing or mismatched formal/lean-toolchain (must be leanprover/lean4:v4.36.0)")
    if not lean_file.exists():
        issues.append("Missing formal/NitrogenaseRatchetBounds.lean")
    else:
        lraw = lean_file.read_text(encoding="utf-8")
        # Strip comments before scanning for forbidden Lean tokens
        lcode = re.sub(r"/-.*?-/", " ", lraw, flags=re.S)
        lcode = re.sub(r"--[^\n]*", " ", lcode)
        for bad_tok in (r"\bsorry\b", r"\badmit\b", r"\bnative_decide\b", r"\baxiom\s+", r"\bimport\s+Mathlib"):
            m = re.search(bad_tok, lcode)
            if m:
                issues.append(f"Forbidden token '{m.group(0)}' in formal/NitrogenaseRatchetBounds.lean")
        proc = subprocess.run(
            [str(LEAN_BIN), str(lean_file)],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
            timeout=120,
        )
        if proc.returncode != 0:
            issues.append(f"Lean 4.36 compilation failed (exit {proc.returncode}): {proc.stdout} {proc.stderr}")
        elif proc.stdout.strip() or proc.stderr.strip():
            issues.append(f"Lean 4.36 emitted warnings/output: {proc.stdout.strip()} {proc.stderr.strip()}")

    # 2. Epistemic & Pronoun Gate across Markdown and LaTeX Documents
    docs = [
        ROOT / "README.md",
        ROOT / "PROTOCOL.md",
        ROOT / "DESIGN_DECISIONS.md",
        ROOT / "paper" / "nitrogenase_h2_ratchet_aerobic_bounds.tex",
    ]
    for p in docs:
        if not p.exists():
            issues.append(f"Missing required document: {p.relative_to(ROOT)}")
            continue
        raw = p.read_text(encoding="utf-8")
        cleaned = strip_math_and_code(raw, is_tex=(p.suffix == ".tex"))
        for pat in FORBIDDEN_LABELS:
            for m in re.finditer(pat, raw, flags=re.IGNORECASE):
                issues.append(f"Forbidden label '{m.group(0)}' in {p.relative_to(ROOT)}")
        for pat in BANNED_OVERCLAIM:
            for m in re.finditer(pat, cleaned, flags=re.IGNORECASE):
                ctx = cleaned[max(0, m.start() - 25):min(len(cleaned), m.end() + 25)].replace("\n", " ")
                issues.append(f"Banned overclaim '{m.group(0)}' in {p.relative_to(ROOT)}: ...{ctx}...")
        for m in PRONOUN_CASE_SENSITIVE.finditer(cleaned):
            ctx = cleaned[max(0, m.start() - 25):min(len(cleaned), m.end() + 25)].replace("\n", " ")
            issues.append(f"Pronoun '{m.group(0)}' in {p.relative_to(ROOT)}: ...{ctx}...")
        for m in PRONOUN_CASE_INSENSITIVE.finditer(cleaned):
            ctx = cleaned[max(0, m.start() - 25):min(len(cleaned), m.end() + 25)].replace("\n", " ")
            issues.append(f"Pronoun '{m.group(0)}' in {p.relative_to(ROOT)}: ...{ctx}...")

    readme_p = ROOT / "README.md"
    if readme_p.exists():
        rtxt = readme_p.read_text(encoding="utf-8")
        if "Pomirleanu Vlad-Andrei" not in rtxt:
            issues.append("Missing author 'Pomirleanu Vlad-Andrei' in README.md")
        if REQUIRED_STATEMENT_1 not in rtxt:
            issues.append("Missing exact machine-verification epistemic statement in README.md")
        if REQUIRED_STATEMENT_2 not in rtxt:
            issues.append("Missing exact scope note in README.md")

    # 3. Markdown Relative Link Validation
    for p in [ROOT / "README.md", ROOT / "PROTOCOL.md", ROOT / "DESIGN_DECISIONS.md"]:
        if not p.exists():
            continue
        raw = p.read_text(encoding="utf-8")
        for m in re.finditer(r"\[[^\]]+\]\(([^)]+)\)", raw):
            tgt = m.group(1).strip()
            if tgt.startswith(("http://", "https://", "mailto:", "#")):
                continue
            resolved = (p.parent / tgt.split("#")[0]).resolve()
            if not resolved.exists():
                issues.append(f"Broken relative link '{tgt}' in {p.relative_to(ROOT)}")

    # 4. Offline Interactive HTML Explorer Check
    html_p = ROOT / "interactive" / "explorer.html"
    if not html_p.exists():
        issues.append("Missing interactive/explorer.html")
    else:
        htxt = html_p.read_text(encoding="utf-8")
        if re.search(r"https?://", htxt, flags=re.IGNORECASE):
            issues.append("External http(s):// URL detected in offline interactive/explorer.html")
        vis = re.sub(r"<script.*?</script>|<style.*?</style>|<[^>]+>", " ", htxt, flags=re.S | re.I)
        vis = re.sub(r"\b(Component|Shethna|Protein|Subunit|Complex|Photosystem|Phase)[\s~]+I\b", " ", vis)
        for pat in BANNED_OVERCLAIM + FORBIDDEN_LABELS:
            for m in re.finditer(pat, vis, flags=re.IGNORECASE):
                issues.append(f"Banned/forbidden term '{m.group(0)}' in interactive/explorer.html")
        for m in PRONOUN_CASE_SENSITIVE.finditer(vis):
            issues.append(f"Pronoun '{m.group(0)}' in interactive/explorer.html")
        for m in PRONOUN_CASE_INSENSITIVE.finditer(vis):
            issues.append(f"Pronoun '{m.group(0)}' in interactive/explorer.html")

    # 5. Finite JSON Gate across results/ and data/
    for sub in ("results", "data"):
        folder = ROOT / sub
        if not folder.exists():
            continue
        for jp in sorted(folder.glob("*.json")):
            raw = jp.read_text(encoding="utf-8")
            if "NaN" in raw or "Infinity" in raw:
                issues.append(f"Non-finite token in {jp.relative_to(ROOT)}")
            check_json_finite(json.loads(raw), str(jp.relative_to(ROOT)), issues)

    # 6. Figures F1..F6 (.pdf, .svg, .png) & Compiled Manuscript PDF
    fig_dir = ROOT / "figures"
    for idx in range(1, 7):
        for ext in ("pdf", "svg", "png"):
            if not list(fig_dir.glob(f"F{idx}_*.{ext}")):
                issues.append(f"Missing figure F{idx}_*.{ext}")
    pdf_p = ROOT / "paper" / "nitrogenase_h2_ratchet_aerobic_bounds.pdf"
    if not pdf_p.exists() or pdf_p.stat().st_size < 50_000:
        issues.append("Missing or too-small paper/nitrogenase_h2_ratchet_aerobic_bounds.pdf")

    # 7. Repository Size Budget (< 30.0 MB excluding caches)
    total_bytes = 0
    for f in ROOT.rglob("*"):
        if f.is_file() and not any(part in (".cache_data", "__pycache__", ".pytest_cache") for part in f.parts):
            total_bytes += f.stat().st_size
    size_mb = total_bytes / (1024 * 1024)
    if size_mb >= 30.0:
        issues.append(f"Repository size {size_mb:.2f} MB exceeds 30.0 MB limit")

    issues = sorted(set(issues))
    if issues:
        print(f"AUDIT FAILED ({len(issues)} issues | size={size_mb:.2f} MB):")
        for it in issues:
            print(f"  - {it}")
        return 1
    print(f"AUDIT PASSED (0 issues | Lean 4.36 verified | size={size_mb:.2f} MB)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
