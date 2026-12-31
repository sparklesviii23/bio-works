#!/usr/bin/env python3
"""Independent pre-push epistemic, reproducibility, and packaging audit gate.

Exits with status 1 on ANY violation.
Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

BANNED_WORDS = [
    r"\bsolved\b", r"\bsolve\b", r"\bsolves\b", r"\bsolving\b",
    r"\bdisproved\b", r"\bdisprove\b", r"\bdisproves\b", r"\bdisproofs?\b",
    r"\bestablished\b", r"\bestablish\b", r"\bestablishes\b",
    r"\bproved\b", r"\bprove\b", r"\bproves\b", r"\bproving\b", r"\bproven\b",
    r"\brefuted\b", r"\brefute\b", r"\brefutes\b", r"\brefuting\b",
    r"\bfalsified\b", r"\bfalsify\b", r"\bfalsifies\b", r"\bfalsifiable\b", r"\bfalsification\b",
]
FORBIDDEN_LABELS = [
    r"biorxiv", r"medrxiv", r"\bpreprint\b", r"\bpeer review\b", r"\bpublisher\b",
    r"master complete", r"plain english", r"plain-language", r"for dummies",
    r"\blean 4\b", r"machine-checked",
]
PRONOUN_PAT = re.compile(r"\b(we|our|ours|us|I|you|your|yours)\b")
PRONOUN_CI = re.compile(r"\b(we|our|ours|us|you|your|yours)\b", re.IGNORECASE)


def strip_math_and_code(text: str, is_tex: bool = False) -> str:
    if is_tex:
        text = re.sub(r"\$\$.*?\$\$", " ", text, flags=re.S)
        text = re.sub(r"\$.*?\$", " ", text, flags=re.S)
        text = re.sub(r"\\texttt\{.*?\}", " ", text, flags=re.S)
        text = re.sub(r"\\begin\{equation\}.*?\\end\{equation\}", " ", text, flags=re.S)
        text = re.sub(r"\\[a-zA-Z]+", " ", text)
    else:
        text = re.sub(r"```.*?```", " ", text, flags=re.S)
        text = re.sub(r"`[^`]*`", " ", text)
        text = re.sub(r"\$\$.*?\$\$", " ", text, flags=re.S)
        text = re.sub(r"\$.*?\$", " ", text, flags=re.S)
    return text


def check_json_finite(obj, path: str, issues: list[str]) -> None:
    if isinstance(obj, dict):
        for k, v in obj.items():
            check_json_finite(v, f"{path}.{k}", issues)
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            check_json_finite(v, f"{path}[{i}]", issues)
    elif isinstance(obj, float) and not math.isfinite(obj):
        issues.append(f"Non-finite JSON value at {path}: {obj}")


def main() -> int:
    issues: list[str] = []

    # 1. Check text docs (.md, .tex) for banned words, forbidden labels, pronouns
    doc_files = [
        ROOT / "README.md",
        ROOT / "PROTOCOL.md",
        ROOT / "DESIGN_DECISIONS.md",
        ROOT / "paper" / "rubisco_activity_specificity_pareto.tex",
    ]
    for p in doc_files:
        if not p.exists():
            issues.append(f"Missing required doc: {p.relative_to(ROOT)}")
            continue
        raw = p.read_text(encoding="utf-8")
        is_tex = p.suffix == ".tex"
        cleaned = strip_math_and_code(raw, is_tex=is_tex)
        low = raw.lower()
        for pat in BANNED_WORDS:
            if re.search(pat, cleaned, flags=re.IGNORECASE):
                m = re.search(pat, cleaned, flags=re.IGNORECASE)
                issues.append(f"Banned word '{m.group(0)}' in {p.relative_to(ROOT)}")
        for pat in FORBIDDEN_LABELS:
            if re.search(pat, low, flags=re.IGNORECASE):
                m = re.search(pat, low, flags=re.IGNORECASE)
                issues.append(f"Forbidden label '{m.group(0)}' in {p.relative_to(ROOT)}")
        # Strip LaTeX Roman numerals ("Form I", "Form~I", "Form II") before uppercase 'I' pronoun check
        no_forms = re.sub(r"\b(Form|Forms|World|Part|Section|Table|Figure|Millennium)[\s~]+I+\b", " ", cleaned)
        no_forms = re.sub(r"\bI\s*(?:/|–|-|,|\)|\]|$)", " ", no_forms)
        for m in PRONOUN_PAT.finditer(no_forms):
            issues.append(f"Pronoun '{m.group(0)}' in {p.relative_to(ROOT)}")
        for m in PRONOUN_CI.finditer(no_forms):
            issues.append(f"Pronoun '{m.group(0)}' in {p.relative_to(ROOT)}")

    # 2. Check markdown relative links
    for p in [ROOT / "README.md", ROOT / "PROTOCOL.md", ROOT / "DESIGN_DECISIONS.md"]:
        if not p.exists():
            continue
        txt = p.read_text(encoding="utf-8")
        for m in re.finditer(r"\[[^\]]+\]\(([^)]+)\)", txt):
            tgt = m.group(1)
            if tgt.startswith(("http://", "https://", "#", "mailto:")):
                continue
            target_path = (p.parent / tgt.split("#")[0]).resolve()
            if not target_path.exists():
                issues.append(f"Broken markdown link '{tgt}' in {p.relative_to(ROOT)}")

    # 3. Check offline HTML for zero external URLs & banned words
    html_p = ROOT / "interactive" / "explorer.html"
    if not html_p.exists():
        issues.append("Missing interactive/explorer.html")
    else:
        htxt = html_p.read_text(encoding="utf-8")
        if re.search(r"https?://", htxt, flags=re.IGNORECASE):
            issues.append("External URL found in offline interactive/explorer.html")
        # Strip JSON payload and script for prose word checks
        prose = re.sub(r"<script.*?</script>", " ", htxt, flags=re.S)
        prose = re.sub(r"<[^>]+>", " ", prose)
        for pat in BANNED_WORDS + FORBIDDEN_LABELS:
            m = re.search(pat, prose, flags=re.IGNORECASE)
            if m:
                issues.append(f"Banned term '{m.group(0)}' in interactive/explorer.html")

    # 4. Check all JSON files in results/ and data/ are finite
    for folder in [ROOT / "results", ROOT / "data"]:
        for jp in sorted(folder.glob("*.json")):
            try:
                d = json.loads(jp.read_text(encoding="utf-8"))
                check_json_finite(d, str(jp.relative_to(ROOT)), issues)
            except Exception as exc:
                issues.append(f"Invalid JSON {jp.relative_to(ROOT)}: {exc}")

    # 5. Check required figures & compiled PDF
    pdf = ROOT / "paper" / "rubisco_activity_specificity_pareto.pdf"
    if not pdf.exists() or pdf.stat().st_size < 10_000:
        issues.append("Missing or empty compiled PDF paper/rubisco_activity_specificity_pareto.pdf")
    for i in range(1, 9):
        if not list((ROOT / "figures").glob(f"F{i}_*.svg")):
            issues.append(f"Missing SVG figure F{i}")
        if not list((ROOT / "figures").glob(f"F{i}_*.pdf")):
            issues.append(f"Missing PDF figure F{i}")

    # 6. Check folder size (< 30 MB excluding caches)
    total_bytes = 0
    for f in ROOT.rglob("*"):
        if f.is_file() and not any(part.startswith(".cache") or part in ("__pycache__", ".pytest_cache") for part in f.parts):
            total_bytes += f.stat().st_size
    mb = total_bytes / (1024 * 1024)
    if mb >= 30.0:
        issues.append(f"Folder size {mb:.2f} MB exceeds 30 MB budget")

    issues = sorted(set(issues))
    if issues:
        print(f"AUDIT FAILED ({len(issues)} issues | folder size: {mb:.2f} MB):")
        for it in issues:
            print(f"  - {it}")
        return 1
    print(f"AUDIT PASSED (0 issues | folder size: {mb:.2f} MB)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
