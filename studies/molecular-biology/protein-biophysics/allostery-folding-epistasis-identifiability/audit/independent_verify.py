#!/usr/bin/env python3
"""Independent epistemic, formal-verification, and reproducibility audit gate.

Verifies:
  1. Pure Lean 4.36.0 compilation of formal/AllosteryEpistasisIdentifiability.lean
     with exit code 0, zero warnings, zero Mathlib imports, and zero sorry/admit/native_decide/axiom.
  2. Required author, machine-verification statement, and scope note across documentation.
  3. Zero banned overclaim words, zero forbidden labels, and zero first/second-person pronouns
     across .md, .tex, and visible HTML prose.
  4. Valid relative markdown links, 100% offline interactive/explorer.html (zero http/https URLs),
     strictly finite JSON outputs, all 5 figures (PDF/SVG/PNG), compiled manuscript PDF, and <30 MB repo size.

Exits with code 1 on ANY violation.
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

REQUIRED_AUTHOR = "Pomirleanu Vlad-Andrei"
REQUIRED_MV_NOTE = (
    "Theoretical work, machine-verified. Machine verification checks that mathematical bounds "
    "follow logically from their stated assumptions; it does not verify that those assumptions "
    "hold in living biology."
)
REQUIRED_SCOPE_SUBSTR = "theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance."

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
    r"plain\s+english",
    r"plain-language",
    r"for\s+dummies",
    r"machine-checked",
]

PRONOUNS_CS = [r"\bI\b"]
PRONOUNS_CI = [r"\bwe\b", r"\bour\b", r"\bours\b", r"\bus\b", r"\byou\b", r"\byour\b", r"\byours\b"]


def strip_math_and_code(text: str, is_tex: bool = False) -> str:
    text = re.sub(r"```.*?```", " ", text, flags=re.S)
    text = re.sub(r"`[^`]*`", " ", text)
    text = re.sub(r"\$\$.*?\$\$", " ", text, flags=re.S)
    text = re.sub(r"\$[^$]*\$", " ", text)
    if is_tex:
        text = re.sub(r"\\begin\{equation\}.*?\\end\{equation\}", " ", text, flags=re.S)
        text = re.sub(r"\\begin\{thebibliography\}.*?\\end\{thebibliography\}", " ", text, flags=re.S)
        text = re.sub(r"\\texttt\{[^}]*\}", " ", text)
        text = re.sub(r"\\path\{[^}]*\}", " ", text)
        text = re.sub(r"\\includegraphics(?:\[[^\]]*\])?\{[^}]*\}", " ", text)
        text = re.sub(r"\\(?:cite|ref|label)\{[^}]*\}", " ", text)
        text = re.sub(r"\\[a-zA-Z]+", " ", text)
    return text


def check_json_finite(obj, path: str, issues: list[str]) -> None:
    if isinstance(obj, dict):
        for k, v in obj.items():
            check_json_finite(v, f"{path}.{k}", issues)
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            check_json_finite(v, f"{path}[{i}]", issues)
    elif isinstance(obj, float) and not math.isfinite(obj):
        issues.append(f"Non-finite float at {path}: {obj}")


def main() -> int:
    issues: list[str] = []

    # 1. Pure Lean 4.36.0 verification
    lean_file = ROOT / "formal" / "AllosteryEpistasisIdentifiability.lean"
    toolchain_file = ROOT / "formal" / "lean-toolchain"
    if not toolchain_file.exists() or toolchain_file.read_text(encoding="utf-8").strip() != "leanprover/lean4:v4.36.0":
        issues.append("Missing or mismatched formal/lean-toolchain (expected leanprover/lean4:v4.36.0)")
    if not lean_file.exists():
        issues.append("Missing formal/AllosteryEpistasisIdentifiability.lean")
    else:
        ltxt = lean_file.read_text(encoding="utf-8")
        if "import Mathlib" in ltxt:
            issues.append("Mathlib import detected in formal/AllosteryEpistasisIdentifiability.lean")
        for tok in ("sorry", "admit", "native_decide", "axiom "):
            if tok in ltxt:
                issues.append(f"Forbidden token '{tok}' in formal/AllosteryEpistasisIdentifiability.lean")
        proc = subprocess.run(
            [str(LEAN_BIN), str(lean_file)],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
            timeout=60,
        )
        if proc.returncode != 0:
            issues.append(f"Lean 4.36.0 compiler exited with {proc.returncode}: {proc.stdout} {proc.stderr}")
        elif proc.stdout.strip() or proc.stderr.strip():
            issues.append(f"Lean 4.36.0 emitted warnings/output: {proc.stdout} {proc.stderr}")

    # 2. Text documents (.md, .tex): required disclaimers, banned words, pronouns, links
    docs = [
        ROOT / "README.md",
        ROOT / "PROTOCOL.md",
        ROOT / "DESIGN_DECISIONS.md",
        ROOT / "paper" / "allostery_folding_epistasis_identifiability.tex",
    ]
    for p in docs:
        if not p.exists():
            issues.append(f"Missing document: {p.relative_to(ROOT)}")
            continue
        raw = p.read_text(encoding="utf-8")
        rel = str(p.relative_to(ROOT))
        if REQUIRED_AUTHOR not in raw:
            issues.append(f"Missing author '{REQUIRED_AUTHOR}' in {rel}")
        if REQUIRED_MV_NOTE not in " ".join(raw.split()):
            issues.append(f"Missing required machine-verification statement in {rel}")
        if REQUIRED_SCOPE_SUBSTR not in " ".join(raw.split()):
            issues.append(f"Missing required scope note in {rel}")

        cleaned = strip_math_and_code(raw, is_tex=(p.suffix == ".tex"))
        for pat in FORBIDDEN_LABELS:
            m = re.search(pat, raw, flags=re.I)
            if m:
                issues.append(f"Forbidden label '{m.group(0)}' in {rel}")
        for pat in BANNED_OVERCLAIM:
            m = re.search(pat, cleaned, flags=re.I)
            if m:
                issues.append(f"Banned overclaim word '{m.group(0)}' in {rel}")
        for pat in PRONOUNS_CS:
            m = re.search(pat, cleaned)
            if m:
                ctx = cleaned[max(0, m.start() - 20) : m.end() + 20].replace("\n", " ")
                issues.append(f"Pronoun '{m.group(0)}' in {rel}: ...{ctx}...")
        for pat in PRONOUNS_CI:
            m = re.search(pat, cleaned, flags=re.I)
            if m:
                ctx = cleaned[max(0, m.start() - 20) : m.end() + 20].replace("\n", " ")
                issues.append(f"Pronoun '{m.group(0)}' in {rel}: ...{ctx}...")

        if p.suffix == ".md":
            for m in re.finditer(r"\[[^\]]+\]\(([^)#]+)(?:#[^)]+)?\)", raw):
                tgt = m.group(1)
                if tgt.startswith(("http://", "https://", "mailto:")):
                    continue
                if not (p.parent / tgt).resolve().exists():
                    issues.append(f"Broken relative markdown link '{tgt}' in {rel}")

    # 3. Offline Interactive HTML Explorer
    html_p = ROOT / "interactive" / "explorer.html"
    if not html_p.exists():
        issues.append("Missing interactive/explorer.html")
    else:
        htxt = html_p.read_text(encoding="utf-8")
        if re.search(r"https?://", htxt, flags=re.I):
            issues.append("External http/https URL detected in offline interactive/explorer.html")
        if REQUIRED_AUTHOR not in htxt:
            issues.append("Missing author in interactive/explorer.html")
        if REQUIRED_MV_NOTE not in " ".join(htxt.split()):
            issues.append("Missing machine-verification note in interactive/explorer.html")
        if REQUIRED_SCOPE_SUBSTR not in " ".join(htxt.split()):
            issues.append("Missing scope note in interactive/explorer.html")
        vis = re.sub(r"<script.*?</script>|<style.*?</style>|<[^>]+>", " ", htxt, flags=re.S)
        for pat in BANNED_OVERCLAIM + FORBIDDEN_LABELS:
            m = re.search(pat, vis, flags=re.I)
            if m:
                issues.append(f"Banned/forbidden term '{m.group(0)}' in explorer.html visible prose")
        for pat in PRONOUNS_CS:
            m = re.search(pat, vis)
            if m:
                issues.append(f"Pronoun '{m.group(0)}' in explorer.html visible prose")
        for pat in PRONOUNS_CI:
            m = re.search(pat, vis, flags=re.I)
            if m:
                issues.append(f"Pronoun '{m.group(0)}' in explorer.html visible prose")

    # 4. Results JSON finiteness
    res_dir = ROOT / "results"
    json_files = sorted(res_dir.glob("*.json"))
    if len(json_files) < 4:
        issues.append(f"Expected >=4 JSON files in results/, found {len(json_files)}")
    for jp in json_files:
        try:
            data = json.loads(jp.read_text(encoding="utf-8"))
            check_json_finite(data, str(jp.relative_to(ROOT)), issues)
        except Exception as exc:
            issues.append(f"Invalid JSON {jp.relative_to(ROOT)}: {exc}")

    # 5. Figures F1..F5 (PDF, SVG, PNG) & compiled manuscript PDF
    pdf_p = ROOT / "paper" / "allostery_folding_epistasis_identifiability.pdf"
    if not pdf_p.exists() or pdf_p.stat().st_size < 50_000:
        issues.append("Missing or undersized paper/allostery_folding_epistasis_identifiability.pdf")
    for idx in range(1, 7):
        for ext in ("pdf", "svg", "png"):
            matches = list((ROOT / "figures").glob(f"F{idx}_*.{ext}"))
            if not matches or matches[0].stat().st_size < 5_000:
                issues.append(f"Missing or empty figure F{idx}_*.{ext}")

    # 6. Repository committed size (< 30 MB excluding .cache_data and Python caches)
    total_bytes = 0
    for f in ROOT.rglob("*"):
        if f.is_file() and not any(
            part in (".cache_data", "__pycache__", ".pytest_cache") for part in f.parts
        ):
            total_bytes += f.stat().st_size
    size_mb = total_bytes / (1024 * 1024)
    if size_mb >= 30.0:
        issues.append(f"Committed repository size {size_mb:.2f} MB exceeds 30.0 MB limit")

    if issues:
        print(f"AUDIT FAILED ({len(issues)} issues | committed size = {size_mb:.2f} MB):")
        for it in issues:
            print(f"  - {it}")
        return 1
    print(f"AUDIT PASSED (0 issues | Lean 4.36.0 verified | committed size = {size_mb:.2f} MB)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
