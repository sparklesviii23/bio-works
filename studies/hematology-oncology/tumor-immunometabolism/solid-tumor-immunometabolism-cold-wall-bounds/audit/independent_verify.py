#!/usr/bin/env python3
"""Automated pre-push audit gate for solid-tumor-immunometabolism-cold-wall-bounds."""

import json
import math
import os
import re
import sys

STUDY = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))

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
    r"\blean\s*4\b",
    r"machine-checked",
]
PRONOUNS = [r"\bwe\b", r"\bour\b", r"\bus\b", r"\bI\b", r"\byou\b", r"\byour\b"]


def strip_math_and_code(text, is_tex=False):
    text = re.sub(r"```.*?```", " ", text, flags=re.S)
    text = re.sub(r"`[^`]*`", " ", text)
    text = re.sub(r"\$\$.*?\$\$", " ", text, flags=re.S)
    text = re.sub(r"\$[^$]*\$", " ", text)
    if is_tex:
        text = re.sub(r"\\begin\{equation\}.*?\\end\{equation\}", " ", text, flags=re.S)
        text = re.sub(r"\\begin\{thebibliography\}.*?\\end\{thebibliography\}", " ", text, flags=re.S)
        text = re.sub(r"\\texttt\{[^}]*\}", " ", text)
        text = re.sub(r"\\path\{[^}]*\}", " ", text)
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
    docs = ["README.md", "PROTOCOL.md", "DESIGN_DECISIONS.md", "paper/solid_tumor_immunometabolism_cold_wall_bounds.tex"]
    for rel in docs:
        p = os.path.join(STUDY, rel)
        if not os.path.exists(p):
            issues.append(f"Missing document: {rel}")
            continue
        raw = open(p, encoding="utf-8").read()
        body = strip_math_and_code(raw, is_tex=rel.endswith(".tex"))
        for pat in FORBIDDEN_LABELS:
            for m in re.finditer(pat, raw, flags=re.I):
                issues.append(f"Forbidden label '{m.group(0)}' in {rel}")
        for pat in BANNED_OVERCLAIM:
            for m in re.finditer(pat, body, flags=re.I):
                issues.append(f"Banned overclaiming word '{m.group(0)}' in {rel}")
        for pat in PRONOUNS:
            for m in re.finditer(pat, body):
                ctx = body[max(0, m.start() - 20):m.end() + 20].replace("\n", " ")
                issues.append(f"Pronoun '{m.group(0)}' in {rel}: ...{ctx}...")
        if rel.endswith(".md"):
            for m in re.finditer(r"\[[^\]]+\]\(([^)#]+)(?:#[^)]+)?\)", raw):
                tgt = m.group(1)
                if tgt.startswith("http") or tgt.startswith("mailto:"):
                    continue
                if not os.path.exists(os.path.join(os.path.dirname(p), tgt)):
                    issues.append(f"Broken relative link '{tgt}' in {rel}")

    for root, dirs, files in os.walk(STUDY):
        dirs[:] = [d for d in dirs if d not in (".cache_data", "__pycache__", ".pytest_cache")]
        for nm in files + dirs:
            for pat in FORBIDDEN_LABELS:
                if re.search(pat, nm, flags=re.I):
                    issues.append(f"Forbidden label in filename: {nm}")

    res_dir = os.path.join(STUDY, "results")
    for fn in sorted(os.listdir(res_dir)):
        if fn.endswith(".json"):
            check_json_finite(json.load(open(os.path.join(res_dir, fn), encoding="utf-8")), fn, issues)

    html_p = os.path.join(STUDY, "interactive", "explorer.html")
    if not os.path.exists(html_p):
        issues.append("Missing interactive/explorer.html")
    else:
        html = open(html_p, encoding="utf-8").read()
        if re.search(r"https?://", html):
            issues.append("External URL detected in interactive/explorer.html")
        vis = re.sub(r"<script.*?</script>|<style.*?</style>|<[^>]+>", " ", html, flags=re.S)
        for pat in BANNED_OVERCLAIM + FORBIDDEN_LABELS:
            for m in re.finditer(pat, vis, flags=re.I):
                issues.append(f"Banned/forbidden term '{m.group(0)}' in explorer.html visible text")
        for pat in PRONOUNS:
            for m in re.finditer(pat, vis):
                issues.append(f"Pronoun '{m.group(0)}' in explorer.html visible text")

    pdf_p = os.path.join(STUDY, "paper", "solid_tumor_immunometabolism_cold_wall_bounds.pdf")
    if not os.path.exists(pdf_p) or os.path.getsize(pdf_p) < 50000:
        issues.append("Missing or empty compiled PDF")
    for i in range(1, 7):
        if not [f for f in os.listdir(os.path.join(STUDY, "figures")) if f.startswith(f"fig{i}_") and f.endswith(".png")]:
            issues.append(f"Missing figure fig{i}_*.png")

    readme_raw = open(os.path.join(STUDY, "README.md"), encoding="utf-8").read()
    if "Pomirleanu Vlad-Andrei" not in readme_raw:
        issues.append("Missing author Pomirleanu Vlad-Andrei in README.md")
    if "Cioban" in readme_raw:
        issues.append("Unexpected co-author name in README.md")

    total_bytes = 0
    for root, dirs, files in os.walk(STUDY):
        dirs[:] = [d for d in dirs if d not in (".cache_data", "__pycache__", ".pytest_cache")]
        for fn in files:
            total_bytes += os.path.getsize(os.path.join(root, fn))
    size_mb = total_bytes / (1024 * 1024)
    if size_mb > 30.0:
        issues.append(f"Study directory exceeds 30 MB: {size_mb:.2f} MB")

    if issues:
        print(f"AUDIT FAILED ({len(issues)} issues):")
        for it in issues:
            print(f"  - {it}")
        sys.exit(1)
    print(f"AUDIT PASSED (0 issues, committed size = {size_mb:.2f} MB)")


if __name__ == "__main__":
    main()
