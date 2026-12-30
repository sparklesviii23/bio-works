"""Independent audit: JSON purity, zero-CDN HTML, PDF/SVG pack, forbidden wording, impersonal prose, disk budget."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

FORBIDDEN_TERMS = (
    "biorxiv",
    "medrxiv",
    "preprint",
    "peer review",
    "peer-review",
    "publisher",
    "master complete",
    "plain english",
    "plain-english",
    "plain-language",
    "for dummies",
    "lean 4",
    "machine-checked",
)

FIRST_SECOND_PERSON_RE = re.compile(r"\b(We|we|Our|our|us|I|you|your)\b")


def main() -> None:
    errs = []
    jsons = [
        "problem1_fl_apoe_domain.json",
        "problem2_sex_biology.json",
        "problem3_axon_transport_death.json",
        "problem4_copathology_crossseeding.json",
        "problem5_brain_body_axis.json",
        "problem6_epigenetic_dna_clock.json",
        "problem7_singlecell_validation.json",
        "problem8_multitarget_pkpd.json",
        "synthesis_verdicts.json",
    ]
    for fn in jsons:
        p = ROOT / "results" / fn
        if not p.exists():
            errs.append(f"Missing results/{fn}")
        else:
            raw = p.read_text()
            if "NaN" in raw or "Infinity" in raw:
                errs.append(f"Non-finite token in results/{fn}")
            json.loads(raw)

    stems = [
        "P1_fl_apoe_domain",
        "P2_sex_biology",
        "P3_axon_transport_death",
        "P4_copathology_crossseeding",
        "P5_brain_body_axis",
        "P6_epigenetic_dna_clock",
        "P7_singlecell_validation",
        "P8_multitarget_pkpd",
        "P9_synthesis",
    ]
    for s in stems:
        for ext in ("svg", "pdf"):
            if not (ROOT / "figures" / f"{s}.{ext}").exists():
                errs.append(f"Missing figures/{s}.{ext}")

    hp = ROOT / "interactive" / "systemic_biophysics_lab.html"
    if not hp.exists():
        errs.append("Missing interactive/systemic_biophysics_lab.html")
    else:
        ht = hp.read_text().replace("http://www.w3.org/2000/svg", "")
        if "http://" in ht or "https://" in ht:
            errs.append("External URL detected inside offline HTML explorer!")
        if hp.stat().st_size > 400_000:
            errs.append(f"HTML explorer exceeds 400 KB: {hp.stat().st_size}")

    docs = (
        "paper/alzheimer_systemic_cellular_biophysics.pdf",
        "paper/alzheimer_systemic_cellular_biophysics.tex",
        "paper/SUMMARY.md",
        "DESIGN_DECISIONS.md",
        "README.md",
    )
    for rel in docs:
        p = ROOT / rel
        if not p.exists() or p.stat().st_size < 500:
            errs.append(f"Missing or too small: {rel}")

    prose_docs = (
        "paper/SUMMARY.md",
        "paper/alzheimer_systemic_cellular_biophysics.tex",
        "README.md",
        "DESIGN_DECISIONS.md",
    )
    for rel in prose_docs:
        p = ROOT / rel
        if not p.exists():
            continue
        t = p.read_text()
        low = t.lower()
        for bad in FORBIDDEN_TERMS:
            if bad in low:
                errs.append(f"Forbidden term '{bad}' in {rel}")
        # Enforce impersonal prose on README, SUMMARY, and LaTeX manuscript (DESIGN_DECISIONS notes prompt options)
        if rel != "DESIGN_DECISIONS.md":
            # Strip URLs and LaTeX commands before pronoun scan
            cleaned = re.sub(r"https?://\S+", "", t)
            cleaned = re.sub(r"\\[a-zA-Z]+", " ", cleaned)
            hits = FIRST_SECOND_PERSON_RE.findall(cleaned)
            if hits:
                errs.append(f"First/second-person pronouns {sorted(set(hits))} in {rel}")

    tot = sum(f.stat().st_size for f in ROOT.rglob("*") if f.is_file())
    if tot > 30 * 1024 * 1024:
        errs.append(f"Folder exceeds 30 MB budget: {tot}")

    if errs:
        print("AUDIT FAILED:")
        for e in errs:
            print(" -", e)
        sys.exit(1)
    print(
        f"AUDIT PASSED — {len(jsons)} JSONs, {len(stems)*2} figure files ({len(stems)} SVG + {len(stems)} PDF), "
        f"PDF + LaTeX + SUMMARY + DESIGN_DECISIONS, HTML {hp.stat().st_size:,} bytes (zero CDNs), "
        f"total {tot/(1024*1024):.2f} MB (< 30 MB)."
    )


if __name__ == "__main__":
    main()
