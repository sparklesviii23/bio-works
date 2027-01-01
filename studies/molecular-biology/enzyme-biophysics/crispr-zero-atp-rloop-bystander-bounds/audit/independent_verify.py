#!/usr/bin/env python3
"""
Independent Automated Audit Gate for crispr-zero-atp-rloop-bystander-bounds.

Verifies:
  (a) Pure Lean 4.36.0 compilation of formal/CrisprZeroAtpBounds.lean exits 0
      with zero warnings, zero `sorry`, zero `admit`, zero `native_decide`,
      and zero `axiom ` across formal/*.lean.
  (b) Zero non-finite values (NaN, Inf, -Inf) across all results/*.json files.
  (c) Zero broken relative links in Markdown documentation.
  (d) Zero external URLs (http:// or https://) anywhere in interactive/explorer.html.
  (e) Zero banned overclaiming words, forbidden hype/venue labels, or first/second-person
      pronouns in prose of README.md, PROTOCOL.md, DESIGN_DECISIONS.md, paper/*.tex,
      and visible text of interactive/explorer.html, plus presence of required author
      and epistemic scope statements.
  (f) Compiled PDF and all 5 figures (figures/F1_*.{pdf,svg,png} .. F5_*.{pdf,svg,png}) exist.
  (g) Non-cache repository size < 30 MB.
"""

import glob
import json
import math
import os
import re
import subprocess
import sys

STUDY = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
LEAN_BIN = os.environ.get(
    "LEAN_BIN", "/Users/vii/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean"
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

PRONOUNS = [r"\bwe\b", r"\bour\b", r"\bus\b", r"\bI\b", r"\byou\b", r"\byour\b"]

REQUIRED_EPISTEMIC = (
    "Theoretical work, machine-verified. Machine verification checks that mathematical bounds "
    "follow logically from their stated assumptions; it does not verify that those assumptions "
    "hold in living biology."
)
REQUIRED_SCOPE = (
    "Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance."
)


def strip_math_and_code(text: str, is_tex: bool = False) -> str:
    text = re.sub(r"```.*?```", " ", text, flags=re.S)
    text = re.sub(r"`[^`]*`", " ", text)
    text = re.sub(r"\$\$.*?\$\$", " ", text, flags=re.S)
    text = re.sub(r"\$[^$]*\$", " ", text)
    if is_tex:
        text = re.sub(r"%[^\n]*", " ", text)
        text = re.sub(r"\\begin\{(?:equation|align|align\*|equation\*|gather|gather\*)\}.*?\\end\{(?:equation|align|align\*|equation\*|gather|gather\*)\}", " ", text, flags=re.S)
        text = re.sub(r"\\begin\{lstlisting\}.*?\\end\{lstlisting\}", " ", text, flags=re.S)
        text = re.sub(r"\\begin\{verbatim\}.*?\\end\{verbatim\}", " ", text, flags=re.S)
        text = re.sub(r"\\begin\{thebibliography\}.*?\\end\{thebibliography\}", " ", text, flags=re.S)
        text = re.sub(r"\\texttt\{[^}]*\}", " ", text)
        text = re.sub(r"\\url\{[^}]*\}", " ", text)
        text = re.sub(r"\\path\{[^}]*\}", " ", text)
        text = re.sub(r"\\cite\{[^}]*\}", " ", text)
        text = re.sub(r"\\label\{[^}]*\}", " ", text)
        text = re.sub(r"\\ref\{[^}]*\}", " ", text)
        text = re.sub(r"\\includegraphics(?:\[[^\]]*\])?\{[^}]*\}", " ", text)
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
        issues.append(f"Non-finite JSON float at {path}: {obj}")


def main() -> None:
    issues: list[str] = []

    # (a) Pure Lean 4.36.0 Verification
    lean_files = sorted(glob.glob(os.path.join(STUDY, "formal", "*.lean")))
    if not lean_files:
        issues.append("No Lean 4 files found in formal/*.lean")
    toolchain_p = os.path.join(STUDY, "formal", "lean-toolchain")
    if not os.path.exists(toolchain_p):
        issues.append("Missing formal/lean-toolchain")
    else:
        tc = open(toolchain_p, encoding="utf-8").read().strip()
        if tc != "leanprover/lean4:v4.36.0":
            issues.append(f"Unexpected lean-toolchain '{tc}' (expected leanprover/lean4:v4.36.0)")

    for lf in lean_files:
        src = open(lf, encoding="utf-8").read()
        rel_lf = os.path.relpath(lf, STUDY)
        for forbidden_tok, label in [
            (r"\bsorry\b", "sorry"),
            (r"\badmit\b", "admit"),
            (r"\bnative_decide\b", "native_decide"),
            (r"axiom\s+", "axiom "),
            (r"^\s*import\s+Mathlib", "Mathlib import"),
        ]:
            if re.search(forbidden_tok, src, flags=re.M):
                issues.append(f"Forbidden Lean construct '{label}' found in {rel_lf}")

        proc = subprocess.run(
            [LEAN_BIN, lf],
            cwd=STUDY,
            capture_output=True,
            text=True,
            timeout=120,
        )
        if proc.returncode != 0:
            issues.append(f"Lean compiler failed on {rel_lf} (exit {proc.returncode}): {proc.stdout} {proc.stderr}")
        combined_out = (proc.stdout + "\n" + proc.stderr).strip()
        if "warning:" in combined_out.lower() or "error:" in combined_out.lower():
            issues.append(f"Lean compiler emitted warning/error on {rel_lf}: {combined_out}")

    # (b) JSON Finiteness Check
    res_dir = os.path.join(STUDY, "results")
    json_files = sorted(glob.glob(os.path.join(res_dir, "*.json")))
    if len(json_files) < 5:
        issues.append(f"Expected >= 5 JSON result artifacts in results/, found {len(json_files)}")
    for jf in json_files:
        try:
            data = json.load(open(jf, encoding="utf-8"))
            check_json_finite(data, os.path.basename(jf), issues)
        except Exception as exc:
            issues.append(f"Invalid JSON in {os.path.basename(jf)}: {exc}")

    # (c) & (e) Prose, Epistemic Rules, Author, and Relative Link Checks
    docs = [
        "README.md",
        "PROTOCOL.md",
        "DESIGN_DECISIONS.md",
        "paper/crispr_zero_atp_rloop_bystander_bounds.tex",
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
                ctx = body[max(0, m.start() - 25):m.end() + 25].replace("\n", " ")
                issues.append(f"Banned overclaiming word '{m.group(0)}' in {rel}: ...{ctx}...")
        for pat in PRONOUNS:
            for m in re.finditer(pat, body):
                ctx = body[max(0, m.start() - 25):m.end() + 25].replace("\n", " ")
                issues.append(f"Banned pronoun '{m.group(0)}' in {rel}: ...{ctx}...")

        if rel.endswith(".md"):
            for m in re.finditer(r"\[[^\]]+\]\(([^)#]+)(?:#[^)]+)?\)", raw):
                tgt = m.group(1).strip()
                if tgt.startswith("http") or tgt.startswith("mailto:"):
                    continue
                if not os.path.exists(os.path.join(os.path.dirname(p), tgt)):
                    issues.append(f"Broken relative link '{tgt}' in {rel}")

    readme_p = os.path.join(STUDY, "README.md")
    if os.path.exists(readme_p):
        readme_raw = open(readme_p, encoding="utf-8").read()
        if "Pomirleanu Vlad-Andrei" not in readme_raw:
            issues.append("Missing author 'Pomirleanu Vlad-Andrei' in README.md")
        if REQUIRED_EPISTEMIC not in readme_raw:
            issues.append("Missing mandatory machine-verification epistemic statement in README.md")
        if REQUIRED_SCOPE not in readme_raw:
            issues.append("Missing mandatory scope note in README.md")

    tex_p = os.path.join(STUDY, "paper", "crispr_zero_atp_rloop_bystander_bounds.tex")
    if os.path.exists(tex_p):
        tex_raw = open(tex_p, encoding="utf-8").read()
        if "Pomirleanu Vlad-Andrei" not in tex_raw:
            issues.append("Missing author 'Pomirleanu Vlad-Andrei' in manuscript .tex")
        if REQUIRED_EPISTEMIC not in tex_raw:
            issues.append("Missing mandatory machine-verification epistemic statement in manuscript .tex")
        if REQUIRED_SCOPE not in tex_raw:
            issues.append("Missing mandatory scope note in manuscript .tex")

    # (d) Offline Interactive HTML Explorer Check
    html_p = os.path.join(STUDY, "interactive", "explorer.html")
    if not os.path.exists(html_p):
        issues.append("Missing interactive/explorer.html")
    else:
        html = open(html_p, encoding="utf-8").read()
        if re.search(r"https?://", html, flags=re.I):
            issues.append("External http(s):// URL detected in interactive/explorer.html")
        vis = re.sub(r"<script.*?</script>|<style.*?</style>|<code>.*?</code>|<[^>]+>", " ", html, flags=re.S)
        for pat in BANNED_OVERCLAIM + FORBIDDEN_LABELS:
            for m in re.finditer(pat, vis, flags=re.I):
                ctx = vis[max(0, m.start() - 25):m.end() + 25].replace("\n", " ")
                issues.append(f"Banned/forbidden term '{m.group(0)}' in explorer.html visible text: ...{ctx}...")
        for pat in PRONOUNS:
            for m in re.finditer(pat, vis):
                ctx = vis[max(0, m.start() - 25):m.end() + 25].replace("\n", " ")
                issues.append(f"Banned pronoun '{m.group(0)}' in explorer.html visible text: ...{ctx}...")
        if REQUIRED_SCOPE not in html or REQUIRED_EPISTEMIC not in html:
            issues.append("Missing required epistemic or scope statement in interactive/explorer.html")

    # (f) Compiled PDF & All 5 Multi-Format Figures (F1..F5 in pdf, svg, png)
    pdf_p = os.path.join(STUDY, "paper", "crispr_zero_atp_rloop_bystander_bounds.pdf")
    if not os.path.exists(pdf_p) or os.path.getsize(pdf_p) < 50000:
        issues.append("Missing or suspiciously small compiled PDF paper/crispr_zero_atp_rloop_bystander_bounds.pdf")

    fig_dir = os.path.join(STUDY, "figures")
    for idx in range(1, 7):
        for ext in ("pdf", "svg", "png"):
            matches = glob.glob(os.path.join(fig_dir, f"F{idx}_*.{ext}"))
            if not matches or os.path.getsize(matches[0]) < 2000:
                issues.append(f"Missing or empty figure figures/F{idx}_*.{ext}")

    # (g) Non-Cache Repository Size < 30 MB
    total_bytes = 0
    for root, dirs, files in os.walk(STUDY):
        dirs[:] = [d for d in dirs if d not in (".cache_data", "__pycache__", ".pytest_cache", ".git")]
        for fn in files:
            total_bytes += os.path.getsize(os.path.join(root, fn))
    size_mb = total_bytes / (1024.0 * 1024.0)
    if size_mb >= 30.0:
        issues.append(f"Non-cache repository size {size_mb:.2f} MB exceeds 30.0 MB cap")

    if issues:
        print(f"INDEPENDENT AUDIT FAILED ({len(issues)} issues):")
        for issue in issues:
            print(f"  - {issue}")
        sys.exit(1)

    print(
        f"INDEPENDENT AUDIT PASSED (0 issues | Lean 4.36.0 clean | "
        f"{len(json_files)} finite JSONs | 6x3 figures | PDF OK | non-cache size = {size_mb:.2f} MB)"
    )


if __name__ == "__main__":
    main()
