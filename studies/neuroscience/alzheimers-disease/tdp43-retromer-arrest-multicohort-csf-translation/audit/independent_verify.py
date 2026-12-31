"""Automated Pre-Push Audit Gate for Study 17 (exits with code 1 on any violation)."""

from __future__ import annotations

import json
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

BANNED_WORDS = re.compile(
    r"\b(solve|solved|solves|solving|disprove|disproved|disproves|disproving|disproof|disproofs|"
    r"establish|established|establishes|establishing|prove|proved|proven|proves|proving|"
    r"refute|refuted|refutes|refuting|falsify|falsified|falsifies|falsifying)\b",
    re.IGNORECASE,
)

FORBIDDEN_LABELS = re.compile(
    r"\b(bioRxiv|medRxiv|preprint|peer review|publisher|Master Complete|plain English|"
    r"plain-language|for dummies|Lean 4|machine-checked)\b",
    re.IGNORECASE,
)

PRONOUNS_RE = re.compile(r"\b(we|our|ours|us|I|you|your|yours)\b")
PRONOUNS_CI_RE = re.compile(r"\b(we|our|ours|us|you|your|yours)\b", re.IGNORECASE)


def _check_finite(obj, src: str, errors: list[str]) -> None:
    if isinstance(obj, float) and not math.isfinite(obj):
        errors.append(f"Non-finite float in {src}: {obj}")
    elif isinstance(obj, dict):
        for v in obj.values():
            _check_finite(v, src, errors)
    elif isinstance(obj, list):
        for v in obj:
            _check_finite(v, src, errors)


def main() -> int:
    errors: list[str] = []

    # 1. Check JSON purity
    for jp in (ROOT / "results").glob("*.json"):
        raw = jp.read_text(encoding="utf-8")
        if "NaN" in raw or "Infinity" in raw:
            errors.append(f"Non-finite token in {jp.name}")
        _check_finite(json.loads(raw), jp.name, errors)

    # 2. Check required outputs
    required_files = [
        ROOT / "README.md",
        ROOT / "PROTOCOL.md",
        ROOT / "DESIGN_DECISIONS.md",
        ROOT / "paper" / "tdp43_retromer_arrest_multicohort_csf.tex",
        ROOT / "paper" / "tdp43_retromer_arrest_multicohort_csf.pdf",
        ROOT / "interactive" / "explorer.html",
        ROOT / "figures" / "F1_causal_tardbp_regulon_and_human_positive_control.pdf",
        ROOT / "figures" / "F2_multicohort_ad_vs_hd_residualized.pdf",
        ROOT / "figures" / "F3_occult_stratum_gmm_and_retromer_coupling.pdf",
        ROOT / "figures" / "F4_csf_proteomics_and_trial_ceiling.pdf",
    ]
    for rf in required_files:
        if not rf.exists() or rf.stat().st_size == 0:
            errors.append(f"Missing or empty artifact: {rf.relative_to(ROOT)}")

    # 3. Check prose rules on Markdown, LaTeX, HTML
    prose_files = [
        ROOT / "README.md",
        ROOT / "PROTOCOL.md",
        ROOT / "DESIGN_DECISIONS.md",
        ROOT / "paper" / "tdp43_retromer_arrest_multicohort_csf.tex",
        ROOT / "interactive" / "explorer.html",
    ]
    for pf in prose_files:
        if not pf.exists():
            continue
        text = pf.read_text(encoding="utf-8")
        # For HTML, strip embedded <script> JSON/JS tokens before pronoun scan, check banned words across ALL text
        scan_text = text
        if pf.suffix == ".html":
            scan_text = re.sub(r"<script\b[^>]*>.*?</script>", " ", text, flags=re.DOTALL | re.IGNORECASE)
            scan_text = re.sub(r"<style\b[^>]*>.*?</style>", " ", scan_text, flags=re.DOTALL | re.IGNORECASE)
            if re.search(r"https?://", text):
                errors.append(f"External URL found in offline HTML: {pf.relative_to(ROOT)}")
        if pf.suffix == ".tex":
            # Strip LaTeX comments and math-only tokens like \texttt{...}
            scan_text = re.sub(r"%.*", " ", scan_text)
        m_ban = BANNED_WORDS.findall(scan_text)
        if m_ban:
            errors.append(f"Banned overclaiming word(s) in {pf.relative_to(ROOT)}: {sorted(set(m_ban))}")
        m_forb = FORBIDDEN_LABELS.findall(scan_text)
        if m_forb:
            errors.append(f"Forbidden label(s) in {pf.relative_to(ROOT)}: {sorted(set(m_forb))}")
        m_p1 = PRONOUNS_CI_RE.findall(scan_text)
        m_p2 = PRONOUNS_RE.findall(scan_text)
        pron_hits = sorted(set(m_p1) | {x for x in m_p2 if x == "I"})
        if pron_hits:
            errors.append(f"First/second-person pronoun(s) in {pf.relative_to(ROOT)}: {pron_hits}")

    # 4. Check relative markdown links in README.md
    readme_text = (ROOT / "README.md").read_text(encoding="utf-8")
    for target in re.findall(r"\]\(([^)#]+)\)", readme_text):
        if target.startswith(("http://", "https://", "mailto:")):
            continue
        if not (ROOT / target).exists():
            errors.append(f"Broken relative markdown link in README.md: {target}")

    # 5. Check compact folder size (< 30 MB)
    total_bytes = sum(p.stat().st_size for p in ROOT.rglob("*") if p.is_file() and ".pytest_cache" not in str(p) and "__pycache__" not in str(p))
    total_mb = total_bytes / (1024 * 1024)
    if total_mb >= 30.0:
        errors.append(f"Study folder exceeds 30 MB limit: {total_mb:.2f} MB")

    if errors:
        print(f"AUDIT FAILED ({len(errors)} issue(s)):")
        for e in errors:
            print(f"  - {e}")
        return 1
    print(f"AUDIT PASSED (0 issues | folder size: {total_mb:.2f} MB).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
