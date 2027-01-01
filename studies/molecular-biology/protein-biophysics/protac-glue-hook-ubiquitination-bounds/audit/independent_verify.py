#!/usr/bin/env python3
"""
Automated pre-push audit gate for protac-glue-hook-ubiquitination-bounds.
Verifies:
  1. Pure Lean 4.36.0 compilation (exit code 0, zero warnings/errors, zero sorry/admit/native_decide/axiom, zero sorryAx).
  2. Required epistemic & scope disclaimers and sole author attribution (Pomirleanu Vlad-Andrei).
  3. Zero banned overclaim words, zero first/second-person pronouns, and zero forbidden venue/hype labels
     across README.md, PROTOCOL.md, DESIGN_DECISIONS.md, paper/*.tex, and visible prose of interactive/explorer.html.
  4. Valid relative markdown links, finite numerical values in all results/*.json, 100% offline explorer.html.
  5. Complete publication figure suite F1_*.{pdf,svg,png} .. F5_*.{pdf,svg,png} and compiled PDF.
  6. Committed study size < 30.0 MB (excluding .cache_data and Python caches).
"""

import json
import math
import os
import re
import subprocess
import sys

STUDY = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
LEAN_BIN = "/Users/vii/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean"

REQUIRED_EPISTEMIC = (
    "Theoretical work, machine-verified. Machine verification checks that mathematical bounds "
    "follow logically from their stated assumptions; it does not verify that those assumptions "
    "hold in living biology."
)
REQUIRED_SCOPE = (
    "Scope note: theoretical modeling and public-data reanalysis, not medical advice or "
    "clinical dosing guidance."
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


def strip_lean_comments(src):
    src = re.sub(r"/-.*?-/", " ", src, flags=re.S)
    src = re.sub(r"--[^\n]*", " ", src)
    return src


def strip_math_and_code(text, is_tex=False):
    text = re.sub(r"```.*?```", " ", text, flags=re.S)
    text = re.sub(r"`[^`]*`", " ", text)
    text = re.sub(r"\$\$.*?\$\$", " ", text, flags=re.S)
    text = re.sub(r"\$[^$]*\$", " ", text)
    if is_tex:
        text = re.sub(r"%[^\n]*", " ", text)
        text = re.sub(r"\\begin\{equation\*?\}.*?\\end\{equation\*?\}", " ", text, flags=re.S)
        text = re.sub(r"\\begin\{align\*?\}.*?\\end\{align\*?\}", " ", text, flags=re.S)
        text = re.sub(r"\\begin\{thebibliography\}.*?\\end\{thebibliography\}", " ", text, flags=re.S)
        text = re.sub(r"\\texttt\{[^}]*\}", " ", text)
        text = re.sub(r"\\path\{[^}]*\}", " ", text)
        text = re.sub(r"\\url\{[^}]*\}", " ", text)
        text = re.sub(r"\\href\{[^}]*\}\{([^}]*)\}", r" \1 ", text)
        text = re.sub(r"\\(?:label|ref|eqref|cite)\{[^}]*\}", " ", text)
        text = re.sub(r"\\includegraphics\[[^\]]*\]\{[^}]*\}", " ", text)
        text = re.sub(r"\\[a-zA-Z]+", " ", text)
    return text


def check_json_finite(obj, path, issues):
    if isinstance(obj, dict):
        for k, v in obj.items():
            check_json_finite(v, f"{path}.{k}", issues)
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            check_json_finite(v, f"{path}[{i}]", issues)
    elif isinstance(obj, float) and not math.isfinite(obj):
        issues.append(f"Non-finite JSON value at {path}: {obj}")


def main():
    issues = []

    # 1. Lean 4.36.0 toolchain & formal verification check
    tc_path = os.path.join(STUDY, "formal", "lean-toolchain")
    lean_path = os.path.join(STUDY, "formal", "ProtacHookUbiquitinationBounds.lean")
    if not os.path.exists(tc_path):
        issues.append("Missing formal/lean-toolchain")
    else:
        tc_val = open(tc_path, encoding="utf-8").read().strip()
        if tc_val != "leanprover/lean4:v4.36.0":
            issues.append(f"Unexpected lean-toolchain '{tc_val}'")

    if not os.path.exists(lean_path):
        issues.append("Missing formal/ProtacHookUbiquitinationBounds.lean")
    else:
        lean_raw = open(lean_path, encoding="utf-8").read()
        lean_code = strip_lean_comments(lean_raw)
        for pat, label in [
            (r"\bsorry\b", "sorry"),
            (r"\badmit\b", "admit"),
            (r"\bnative_decide\b", "native_decide"),
            (r"\baxiom\s+", "axiom"),
            (r"\bimport\s+Mathlib", "Mathlib import"),
        ]:
            if re.search(pat, lean_code):
                issues.append(f"Forbidden token '{label}' found in ProtacHookUbiquitinationBounds.lean")
        proc = subprocess.run(
            [LEAN_BIN, lean_path],
            capture_output=True,
            text=True,
            timeout=120,
        )
        if proc.returncode != 0:
            issues.append(f"Lean 4 compilation failed (exit {proc.returncode}): {proc.stdout} {proc.stderr}")
        combined_out = (proc.stdout or "") + "\n" + (proc.stderr or "")
        if "sorryAx" in combined_out:
            issues.append("Lean 4 axiom check detected sorryAx")
        if re.search(r"\bwarning:", combined_out, flags=re.I) or re.search(r"\berror:", combined_out, flags=re.I):
            issues.append(f"Lean 4 emitted warning/error: {combined_out.strip()}")

    # 2. Documentation & LaTeX prose epistemic audit
    docs = [
        "README.md",
        "PROTOCOL.md",
        "DESIGN_DECISIONS.md",
        "paper/protac_glue_hook_ubiquitination_bounds.tex",
    ]
    for rel in docs:
        p = os.path.join(STUDY, rel)
        if not os.path.exists(p):
            issues.append(f"Missing document: {rel}")
            continue
        raw = open(p, encoding="utf-8").read()
        is_tex = rel.endswith(".tex")
        body = strip_math_and_code(raw, is_tex=is_tex)

        for pat in FORBIDDEN_LABELS:
            for m in re.finditer(pat, raw, flags=re.I):
                issues.append(f"Forbidden label '{m.group(0)}' in {rel}")
        for pat in BANNED_OVERCLAIM:
            for m in re.finditer(pat, body, flags=re.I):
                ctx = body[max(0, m.start() - 20) : m.end() + 20].replace("\n", " ")
                issues.append(f"Banned overclaim word '{m.group(0)}' in {rel}: ...{ctx}...")
        for pat in PRONOUNS:
            flags = 0 if pat == r"\bI\b" else re.I
            for m in re.finditer(pat, body, flags=flags):
                ctx = body[max(0, m.start() - 20) : m.end() + 20].replace("\n", " ")
                issues.append(f"Pronoun '{m.group(0)}' in {rel}: ...{ctx}...")

        if rel in ("README.md", "paper/protac_glue_hook_ubiquitination_bounds.tex"):
            norm_raw = re.sub(r"\s+", " ", raw)
            if REQUIRED_EPISTEMIC not in norm_raw:
                issues.append(f"Missing exact epistemic statement in {rel}")
            if REQUIRED_SCOPE not in norm_raw:
                issues.append(f"Missing exact scope statement in {rel}")
            if "Pomirleanu Vlad-Andrei" not in raw:
                issues.append(f"Missing author Pomirleanu Vlad-Andrei in {rel}")

        if rel.endswith(".md"):
            for m in re.finditer(r"\[[^\]]+\]\(([^)#]+)(?:#[^)]+)?\)", raw):
                tgt = m.group(1).strip()
                if tgt.startswith("http") or tgt.startswith("mailto:"):
                    continue
                if not os.path.exists(os.path.join(os.path.dirname(p), tgt)):
                    issues.append(f"Broken relative link '{tgt}' in {rel}")

    # 3. Filename audit
    for root, dirs, files in os.walk(STUDY):
        dirs[:] = [d for d in dirs if d not in (".cache_data", "__pycache__", ".pytest_cache")]
        for nm in files + dirs:
            for pat in FORBIDDEN_LABELS:
                if re.search(pat, nm, flags=re.I):
                    issues.append(f"Forbidden label in filename: {nm}")

    # 4. Results JSON finiteness audit
    res_dir = os.path.join(STUDY, "results")
    json_files = [f for f in sorted(os.listdir(res_dir)) if f.endswith(".json")] if os.path.exists(res_dir) else []
    if len(json_files) < 5:
        issues.append(f"Expected >=5 JSON result files in results/, found {len(json_files)}")
    for fn in json_files:
        check_json_finite(json.load(open(os.path.join(res_dir, fn), encoding="utf-8")), fn, issues)

    # 5. Offline interactive explorer audit
    html_p = os.path.join(STUDY, "interactive", "explorer.html")
    if not os.path.exists(html_p):
        issues.append("Missing interactive/explorer.html")
    else:
        html = open(html_p, encoding="utf-8").read()
        if re.search(r"https?://", html, flags=re.I):
            issues.append("External http/https URL detected in interactive/explorer.html")
        vis = re.sub(r"<script.*?</script>", " ", html, flags=re.S | re.I)
        vis = re.sub(r"<style.*?</style>", " ", vis, flags=re.S | re.I)
        vis = re.sub(r"<[^>]+>", " ", vis)
        for pat in BANNED_OVERCLAIM + FORBIDDEN_LABELS:
            for m in re.finditer(pat, vis, flags=re.I):
                ctx = vis[max(0, m.start() - 20) : m.end() + 20].replace("\n", " ")
                issues.append(f"Banned/forbidden term '{m.group(0)}' in explorer.html visible prose: ...{ctx}...")
        for pat in PRONOUNS:
            flags = 0 if pat == r"\bI\b" else re.I
            for m in re.finditer(pat, vis, flags=flags):
                ctx = vis[max(0, m.start() - 20) : m.end() + 20].replace("\n", " ")
                issues.append(f"Pronoun '{m.group(0)}' in explorer.html visible prose: ...{ctx}...")

    # 6. Figures F1..F6 (.pdf, .svg, .png) & compiled PDF audit
    fig_dir = os.path.join(STUDY, "figures")
    for i in range(1, 7):
        for ext in (".pdf", ".svg", ".png"):
            matches = [
                f for f in os.listdir(fig_dir)
                if f.startswith(f"F{i}_") and f.endswith(ext)
                and os.path.getsize(os.path.join(fig_dir, f)) > 2000
            ] if os.path.exists(fig_dir) else []
            if not matches:
                issues.append(f"Missing or empty figure F{i}_*{ext}")

    pdf_p = os.path.join(STUDY, "paper", "protac_glue_hook_ubiquitination_bounds.pdf")
    if not os.path.exists(pdf_p) or os.path.getsize(pdf_p) < 50000:
        issues.append("Missing or too-small paper/protac_glue_hook_ubiquitination_bounds.pdf")

    # 7. Repository size budget (< 30 MB excluding .cache_data)
    total_bytes = 0
    for root, dirs, files in os.walk(STUDY):
        dirs[:] = [d for d in dirs if d not in (".cache_data", "__pycache__", ".pytest_cache")]
        for fn in files:
            total_bytes += os.path.getsize(os.path.join(root, fn))
    size_mb = total_bytes / (1024 * 1024)
    if size_mb >= 30.0:
        issues.append(f"Study directory exceeds 30 MB budget: {size_mb:.2f} MB")

    if issues:
        print(f"AUDIT FAILED ({len(issues)} issues):")
        for it in issues:
            print(f"  - {it}")
        sys.exit(1)
    print(f"AUDIT PASSED (0 issues, Lean 4.36.0 certified, committed size = {size_mb:.2f} MB)")


if __name__ == "__main__":
    main()
