#!/usr/bin/env python3
"""Independent verification and epistemic hygiene audit gate for quadruplet-code-capacity-hamming-bounds."""

from __future__ import annotations

import json
import math
import os
import re
import subprocess
import sys

STUDY = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
LEAN_BIN = os.environ.get(
    "LEAN_BIN",
    "/Users/vii/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean",
)

REQUIRED_VERIFICATION_STATEMENT = (
    "Theoretical work, machine-verified. Machine verification checks that mathematical bounds "
    "follow logically from their stated assumptions; it does not verify that those assumptions "
    "hold in living biology."
)
REQUIRED_SCOPE_STATEMENT = (
    "Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance."
)

BANNED_OVERCLAIM = [
    r"\bsolv(?:e|ed|es|ing)\b",
    r"\bdisprov(?:e|ed|es|ing)\b",
    r"\bdisproofs?\b",
    r"\bestablish(?:ed|es|ing)?\b",
    r"\bprov(?:e|ed|es|ing|en)\b",
    r"\brefut(?:e|ed|es|ing)\b",
    r"\bfalsif(?:y|ied|ies|ying|iable|ication)\b",
]

FORBIDDEN_LABELS = [
    r"biorxiv",
    r"medrxiv",
    r"preprint",
    r"peer[\s-]+review",
    r"\bpublisher\b",
    r"master\s+complete",
    r"plain\s+english",
    r"plain-language",
    r"for\s+dummies",
]

PRONOUNS = [
    r"\bwe\b",
    r"\bour\b",
    r"\bus\b",
    r"\bI\b",
    r"\byou\b",
    r"\byour\b",
]


def strip_lean_comments(src: str) -> str:
    # Remove nested or non-nested block comments /- ... -/ and line comments -- ...
    src = re.sub(r"/-.*?-/", " ", src, flags=re.S)
    src = re.sub(r"--[^\n]*", " ", src)
    return src


def strip_math_and_code(text: str, is_tex: bool = False) -> str:
    text = re.sub(r"```.*?```", " ", text, flags=re.S)
    text = re.sub(r"`[^`]*`", " ", text)
    text = re.sub(r"\$\$.*?\$\$", " ", text, flags=re.S)
    text = re.sub(r"\$[^$]*\$", " ", text)
    if is_tex:
        text = re.sub(r"%[^\n]*", " ", text)
        for env in ("equation", "equation*", "align", "align*", "thebibliography", "lstlisting", "verbatim"):
            text = re.sub(rf"\\begin\{{{re.escape(env)}\}}.*?\\end\{{{re.escape(env)}\}}", " ", text, flags=re.S)
        text = re.sub(r"\\texttt\{[^}]*\}", " ", text)
        text = re.sub(r"\\path\{[^}]*\}", " ", text)
        text = re.sub(r"\\url\{[^}]*\}", " ", text)
        text = re.sub(r"\\href\{[^}]*\}\{([^}]*)\}", r" \1 ", text)
        text = re.sub(r"\\label\{[^}]*\}", " ", text)
        text = re.sub(r"\\ref\{[^}]*\}", " ", text)
        text = re.sub(r"\\cite\{[^}]*\}", " ", text)
        text = re.sub(r"\\includegraphics(?:\[[^\]]*\])?\{[^}]*\}", " ", text)
        text = re.sub(r"\\[a-zA-Z]+\*?", " ", text)
    return text


def check_json_finite(obj, path: str, issues: list[str]) -> None:
    if isinstance(obj, dict):
        for k, v in obj.items():
            check_json_finite(v, f"{path}.{k}", issues)
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            check_json_finite(v, f"{path}[{i}]", issues)
    elif isinstance(obj, float) and not math.isfinite(obj):
        issues.append(f"Non-finite JSON float at {path}: {obj}")


def verify_lean_formalization(issues: list[str]) -> None:
    tc_path = os.path.join(STUDY, "formal", "lean-toolchain")
    lean_path = os.path.join(STUDY, "formal", "QuadrupletHammingCodeBounds.lean")
    if not os.path.exists(tc_path):
        issues.append("Missing formal/lean-toolchain")
    else:
        tc = open(tc_path, encoding="utf-8").read().strip()
        if tc != "leanprover/lean4:v4.36.0":
            issues.append(f"Unexpected formal/lean-toolchain: '{tc}'")

    if not os.path.exists(lean_path):
        issues.append("Missing formal/QuadrupletHammingCodeBounds.lean")
        return

    raw_lean = open(lean_path, encoding="utf-8").read()
    code_only = strip_lean_comments(raw_lean)
    for bad_pat, label in [
        (r"\bsorry\b", "sorry"),
        (r"\badmit\b", "admit"),
        (r"\bnative_decide\b", "native_decide"),
        (r"\baxiom\s+", "axiom "),
        (r"\bimport\s+Mathlib", "Mathlib import"),
    ]:
        if re.search(bad_pat, code_only):
            issues.append(f"Forbidden token '{label}' found in formal/QuadrupletHammingCodeBounds.lean")

    if not os.path.exists(LEAN_BIN):
        issues.append(f"Lean 4.36.0 compiler not found at {LEAN_BIN}")
        return

    proc = subprocess.run(
        [LEAN_BIN, lean_path],
        cwd=STUDY,
        capture_output=True,
        text=True,
        timeout=120,
    )
    combined_out = (proc.stdout + "\n" + proc.stderr).strip()
    if proc.returncode != 0:
        issues.append(f"Lean 4 compilation failed (exit {proc.returncode}): {combined_out[:500]}")
    elif combined_out:
        issues.append(f"Lean 4 emitted non-empty diagnostics/warnings: {combined_out[:500]}")


def main() -> None:
    issues: list[str] = []

    # 1. Lean 4 formal verification check
    verify_lean_formalization(issues)

    # 2. Markdown & LaTeX document checks
    docs = [
        "README.md",
        "PROTOCOL.md",
        "DESIGN_DECISIONS.md",
        "paper/quadruplet_code_capacity_hamming_bounds.tex",
    ]
    for rel in docs:
        p = os.path.join(STUDY, rel)
        if not os.path.exists(p):
            issues.append(f"Missing required document: {rel}")
            continue
        raw = open(p, encoding="utf-8").read()
        body = strip_math_and_code(raw, is_tex=rel.endswith(".tex"))

        for pat in FORBIDDEN_LABELS:
            for m in re.finditer(pat, body, flags=re.I):
                issues.append(f"Forbidden label '{m.group(0)}' in {rel}")
        for pat in BANNED_OVERCLAIM:
            for m in re.finditer(pat, body, flags=re.I):
                ctx = body[max(0, m.start() - 25) : m.end() + 25].replace("\n", " ")
                issues.append(f"Banned overclaim word '{m.group(0)}' in {rel}: ...{ctx}...")
        for pat in PRONOUNS:
            for m in re.finditer(pat, body):
                ctx = body[max(0, m.start() - 25) : m.end() + 25].replace("\n", " ")
                issues.append(f"Pronoun '{m.group(0)}' in {rel}: ...{ctx}...")

        if rel.endswith(".md"):
            for m in re.finditer(r"\[[^\]]+\]\(([^)#]+)(?:#[^)]+)?\)", raw):
                tgt = m.group(1).strip()
                if tgt.startswith(("http://", "https://", "mailto:")):
                    continue
                if not os.path.exists(os.path.join(os.path.dirname(p), tgt)):
                    issues.append(f"Broken relative link '{tgt}' in {rel}")

    for must_doc in ("README.md", "paper/quadruplet_code_capacity_hamming_bounds.tex"):
        p = os.path.join(STUDY, must_doc)
        if os.path.exists(p):
            raw = open(p, encoding="utf-8").read()
            norm = re.sub(r"\s+", " ", raw)
            if "Pomirleanu Vlad-Andrei" not in raw:
                issues.append(f"Missing author 'Pomirleanu Vlad-Andrei' in {must_doc}")
            if "Cioban" in raw:
                issues.append(f"Unexpected co-author name in {must_doc}")
            if REQUIRED_VERIFICATION_STATEMENT not in norm:
                issues.append(f"Missing verbatim machine-verification disclaimer in {must_doc}")
            if REQUIRED_SCOPE_STATEMENT not in norm:
                issues.append(f"Missing verbatim scope note in {must_doc}")

    # 3. Filename hygiene
    for root, dirs, files in os.walk(STUDY):
        dirs[:] = [d for d in dirs if d not in (".cache_data", "__pycache__", ".pytest_cache")]
        for nm in files + dirs:
            for pat in FORBIDDEN_LABELS:
                if re.search(pat, nm, flags=re.I):
                    issues.append(f"Forbidden label in filename: {nm}")

    # 4. JSON results finiteness & presence
    expected_jsons = [
        "module1_symbolic_theorems.json",
        "module2_ecoli_proteome_collisions.json",
        "module3_pdb_audit.json",
        "module4_trna_dms_and_natural_codes.json",
        "module5_translocation_pawl_and_slippery_recoding.json",
    ]
    res_dir = os.path.join(STUDY, "results")
    for fn in expected_jsons:
        fp = os.path.join(res_dir, fn)
        if not os.path.exists(fp):
            issues.append(f"Missing results JSON: results/{fn}")
        else:
            data = json.load(open(fp, encoding="utf-8"))
            check_json_finite(data, fn, issues)
            if fn == "module1_symbolic_theorems.json" and not data.get("all_symbolic_residuals_zero"):
                issues.append("module1_symbolic_theorems.json: all_symbolic_residuals_zero is not True")

    # 5. Offline HTML explorer
    html_p = os.path.join(STUDY, "interactive", "explorer.html")
    if not os.path.exists(html_p):
        issues.append("Missing interactive/explorer.html")
    else:
        html = open(html_p, encoding="utf-8").read()
        if re.search(r"https?://", html, flags=re.I):
            issues.append("External http(s):// URL detected in interactive/explorer.html")
        vis = re.sub(r"<script.*?</script>|<style.*?</style>|<code>.*?</code>|<[^>]+>", " ", html, flags=re.S | re.I)
        for pat in BANNED_OVERCLAIM + FORBIDDEN_LABELS:
            for m in re.finditer(pat, vis, flags=re.I):
                issues.append(f"Banned/forbidden term '{m.group(0)}' in explorer.html visible text")
        for pat in PRONOUNS:
            for m in re.finditer(pat, vis):
                ctx = vis[max(0, m.start() - 20) : m.end() + 20].replace("\n", " ")
                issues.append(f"Pronoun '{m.group(0)}' in explorer.html visible text: ...{ctx}...")

    # 6. Figures F1..F6 in pdf, svg, png & compiled manuscript PDF
    fig_dir = os.path.join(STUDY, "figures")
    if not os.path.exists(fig_dir):
        issues.append("Missing figures/ directory")
    else:
        fig_files = os.listdir(fig_dir)
        for idx in range(1, 7):
            for ext in (".pdf", ".svg", ".png"):
                matches = [f for f in fig_files if f.startswith(f"F{idx}_") and f.endswith(ext)]
                if not matches:
                    issues.append(f"Missing figure F{idx}_*{ext}")
                else:
                    for mf in matches:
                        if os.path.getsize(os.path.join(fig_dir, mf)) < 5000:
                            issues.append(f"Figure file suspiciously small: figures/{mf}")

    pdf_p = os.path.join(STUDY, "paper", "quadruplet_code_capacity_hamming_bounds.pdf")
    if not os.path.exists(pdf_p) or os.path.getsize(pdf_p) < 50000:
        issues.append("Missing or undersized paper/quadruplet_code_capacity_hamming_bounds.pdf")

    # 7. Repository size (< 30 MB excluding .cache_data)
    total_bytes = 0
    for root, dirs, files in os.walk(STUDY):
        dirs[:] = [d for d in dirs if d not in (".cache_data", "__pycache__", ".pytest_cache")]
        for fn in files:
            total_bytes += os.path.getsize(os.path.join(root, fn))
    size_mb = total_bytes / (1024.0 * 1024.0)
    if size_mb >= 30.0:
        issues.append(f"Repository size exceeds 30.0 MB limit: {size_mb:.2f} MB")

    if issues:
        print(f"AUDIT FAILED ({len(issues)} issues):")
        for it in issues:
            print(f"  - {it}")
        sys.exit(1)

    print(
        f"AUDIT PASSED (0 issues | Lean 4.36.0 clean | 5 JSONs finite | F1..F6 pdf/svg/png verified | "
        f"offline explorer verified | committed repo size = {size_mb:.2f} MB < 30.0 MB)"
    )


if __name__ == "__main__":
    main()
