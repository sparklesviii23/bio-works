"""Independent integrity, JSON-purity, zero-CDN, PDF, and disk-budget audit."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main():
    errs = []
    jsons = [
        "module1_apoe2_dynamics.json",
        "module2_sleep_glymphatic.json",
        "module3_antimicrobial_trap.json",
        "module4_human_multiomics.json",
        "deep_verdicts.json",
    ]
    for fn in jsons:
        p = ROOT / "results" / fn
        if not p.exists():
            errs.append(f"Missing {fn}")
        else:
            raw = p.read_text()
            if "NaN" in raw or "Infinity" in raw:
                errs.append(f"Non-finite token in {fn}")
            json.loads(raw)

    for stem in ("M1_apoe2_dynamics", "M2_sleep_glymphatic", "M3_antimicrobial_trap", "M4_human_multiomics", "M5_deep_synthesis"):
        for ext in ("svg", "pdf"):
            if not (ROOT / "figures" / f"{stem}.{ext}").exists():
                errs.append(f"Missing figure {stem}.{ext}")

    hp = ROOT / "interactive" / "deep_mechanisms_lab.html"
    if not hp.exists():
        errs.append("Missing interactive/deep_mechanisms_lab.html")
    else:
        ht = hp.read_text().replace("http://www.w3.org/2000/svg", "")
        if "http://" in ht or "https://" in ht:
            errs.append("External URL found in HTML explorer!")
        if hp.stat().st_size > 400_000:
            errs.append(f"HTML explorer too large: {hp.stat().st_size}")

    for rel in (
        "paper/alzheimer_deep_mechanisms.pdf",
        "paper/unified_theoretical_manuscript.pdf",
        "paper/PLAIN_ENGLISH_SUMMARY.md",
        "README.md",
    ):
        p = ROOT / rel
        if not p.exists() or p.stat().st_size < 1000:
            errs.append(f"Missing or too small: {rel}")

    for fn in (
        "paper/PLAIN_ENGLISH_SUMMARY.md",
        "paper/alzheimer_deep_mechanisms.tex",
        "paper/unified_theoretical_manuscript.tex",
        "README.md",
    ):
        p = ROOT / fn
        if p.exists():
            t = p.read_text()
            if "Lean 4" in t or "machine-checked" in t:
                errs.append(f"Forbidden Lean wording in {fn}")
            low = t.lower()
            for bad in ("biorxiv", "medrxiv", "preprint", "submission_checklist", "peer review", "peer-review"):
                if bad in low:
                    errs.append(f"Forbidden term '{bad}' in {fn}")

    tot = sum(f.stat().st_size for f in ROOT.rglob("*") if f.is_file())
    if tot > 30 * 1024 * 1024:
        errs.append(f"Exceeds 30 MB budget: {tot}")

    if errs:
        print("AUDIT FAILED:")
        for e in errs:
            print(" -", e)
        sys.exit(1)
    print(f"AUDIT PASSED — {len(jsons)} JSONs, 10 figure files (5 SVG + 5 PDF), 2 PDFs, HTML {hp.stat().st_size:,} bytes (zero CDNs), total {tot/(1024*1024):.2f} MB (< 30 MB).")


if __name__ == "__main__":
    main()
