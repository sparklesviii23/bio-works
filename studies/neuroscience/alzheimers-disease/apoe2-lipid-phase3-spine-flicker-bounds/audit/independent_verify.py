"""Independent integrity, JSON-purity, zero-CDN, and disk-budget audit."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main():
    errs = []
    jsons = [
        "bypass1_aging_tiebreaker.json",
        "bypass2_apoe2_lipid_physics.json",
        "bypass3_phase3_deconvolution.json",
        "bypass4_optical_vs_death.json",
        "bypass5_premci_flicker.json",
        "bypasses_verdicts.json",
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

    for stem in ("B1_aging_tiebreaker", "B2_apoe2_lipid_physics", "B3_phase3_deconvolution",
                 "B4_optical_vs_death", "B5_premci_flicker", "B6_bypasses_synthesis"):
        for ext in ("svg", "pdf"):
            if not (ROOT / "figures" / f"{stem}.{ext}").exists():
                errs.append(f"Missing figure {stem}.{ext}")

    hp = ROOT / "interactive" / "theoretical_bypasses_lab.html"
    if not hp.exists():
        errs.append("Missing interactive/theoretical_bypasses_lab.html")
    else:
        ht = hp.read_text().replace("http://www.w3.org/2000/svg", "")
        if "http://" in ht or "https://" in ht:
            errs.append("External URL found in HTML explorer!")
        if hp.stat().st_size > 400_000:
            errs.append(f"HTML explorer too large: {hp.stat().st_size}")

    for rel in ("paper/alzheimer_theoretical_bypasses.pdf", "paper/PLAIN_ENGLISH_BYPASS_GUIDE.md", "README.md"):
        p = ROOT / rel
        if not p.exists() or p.stat().st_size < 1000:
            errs.append(f"Missing or too small: {rel}")

    for fn in ("paper/PLAIN_ENGLISH_BYPASS_GUIDE.md", "paper/alzheimer_theoretical_bypasses.tex", "README.md"):
        p = ROOT / fn
        if p.exists():
            t = p.read_text()
            if "Lean 4" in t or "machine-checked" in t:
                errs.append(f"Forbidden Lean wording in {fn}")

    tot = sum(f.stat().st_size for f in ROOT.rglob("*") if f.is_file())
    if tot > 30 * 1024 * 1024:
        errs.append(f"Exceeds 30 MB budget: {tot}")

    if errs:
        print("AUDIT FAILED:")
        for e in errs:
            print(" -", e)
        sys.exit(1)
    print(f"AUDIT PASSED — {len(jsons)} JSONs, 12 figure files (6 SVG + 6 PDF), HTML {hp.stat().st_size:,} bytes (zero CDNs), total {tot/(1024*1024):.2f} MB (< 30 MB).")


if __name__ == "__main__":
    main()
