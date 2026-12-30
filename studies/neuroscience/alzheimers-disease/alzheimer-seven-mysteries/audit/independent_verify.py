"""Independent integrity, artifact, disk-budget, and zero-CDN audit."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main():
    errors = []

    # 1. Required deliverables
    expected_json = [f"mystery{i}_{s}.json" for i, s in [
        (1, "trigger"), (2, "apoe4"), (3, "vulnerability"), (4, "tau_spread"),
        (5, "resilience"), (6, "copathology"), (7, "wildcards"),
    ]] + ["unified_synthesis.json", "master_verdicts.json"]
    for fn in expected_json:
        p = ROOT / "results" / fn
        if not p.exists():
            errors.append(f"Missing result JSON: {fn}")
        else:
            raw = p.read_text()
            if "NaN" in raw or "Infinity" in raw:
                errors.append(f"Non-finite token in {fn}")
            json.loads(raw)

    # 2. Eight valid SVG figures
    expected_svg = [
        "Fig1_trigger.svg", "Fig2_apoe4.svg", "Fig3_vulnerability.svg", "Fig4_tau_spread.svg",
        "Fig5_resilience.svg", "Fig6_copathology.svg", "Fig7_wildcards.svg", "Fig8_master_synthesis.svg",
    ]
    for fn in expected_svg:
        p = ROOT / "figures" / fn
        if not p.exists():
            errors.append(f"Missing SVG: {fn}")
        else:
            txt = p.read_text()
            if "<svg" not in txt or "</svg>" not in txt:
                errors.append(f"Invalid SVG markup: {fn}")

    # 3. Single-file offline HTML explorer (< 400 KB, zero external CDN links)
    html_path = ROOT / "interactive" / "seven_mysteries_lab.html"
    if not html_path.exists():
        errors.append("Missing interactive/seven_mysteries_lab.html")
    else:
        ht = html_path.read_text()
        sz = html_path.stat().st_size
        if sz > 400_000:
            errors.append(f"HTML explorer too large: {sz} bytes")
        ht_no_ns = ht.replace("http://www.w3.org/2000/svg", "")
        if "http://" in ht_no_ns or "https://" in ht_no_ns:
            errors.append("HTML explorer contains external URL reference!")

    # 4. Written reports exist & do not mention Lean/machine-checked proofs (per user request)
    for fn in ("PLAIN_ENGLISH_SCORECARD.md", "TECHNICAL_MANUSCRIPT.md"):
        p = ROOT / "paper" / fn
        if not p.exists() or p.stat().st_size < 1000:
            errors.append(f"Missing or too-short report: {fn}")
        else:
            txt = p.read_text()
            if "Lean 4" in txt or "machine-checked" in txt:
                errors.append(f"Forbidden Lean/machine-checked phrasing in {fn}")

    # 5. Total directory footprint < 30 MB
    total_bytes = sum(f.stat().st_size for f in ROOT.rglob("*") if f.is_file())
    if total_bytes > 30 * 1024 * 1024:
        errors.append(f"Project exceeds 30 MB budget: {total_bytes} bytes")

    if errors:
        print("AUDIT FAILED:")
        for e in errors:
            print(" -", e)
        sys.exit(1)

    print(f"AUDIT PASSED — {len(expected_json)} JSONs, {len(expected_svg)} SVGs, "
          f"HTML {html_path.stat().st_size:,} bytes (offline, zero CDNs), "
          f"total project {total_bytes / (1024*1024):.2f} MB (< 30 MB).")


if __name__ == "__main__":
    main()
