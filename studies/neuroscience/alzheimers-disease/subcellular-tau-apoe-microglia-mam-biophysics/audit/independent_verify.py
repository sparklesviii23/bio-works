"""Independent integrity, JSON-purity, zero-CDN, PDF, decisions-log, and disk-budget audit."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main():
    errs = []
    jsons = [
        "p1_tau_strain_selection.json", "p2_tau_llps_cliff.json", "p3_endosomal_apoe4_ph.json",
        "p4_microglial_chokepoint.json", "p5_mam_collision.json", "p6_gsecretase_markov.json",
        "p7_tripartite_astrocyte.json", "p8_tau_endosomal_escape.json",
        "nanoscale_verdicts.json", "design_decisions_log.json",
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

    for stem in (
        "P1_tau_strain_selection", "P2_tau_llps_cliff", "P3_endosomal_apoe4_ph", "P4_microglial_chokepoint",
        "P5_mam_collision", "P6_gsecretase_markov", "P7_tripartite_astrocyte", "P8_tau_endosomal_escape",
        "P9_nanoscale_synthesis",
    ):
        for ext in ("svg", "pdf"):
            if not (ROOT / "figures" / f"{stem}.{ext}").exists():
                errs.append(f"Missing figure {stem}.{ext}")

    hp = ROOT / "interactive" / "nanoscale_biophysics_lab.html"
    if not hp.exists():
        errs.append("Missing interactive HTML lab")
    else:
        ht = hp.read_text().replace("http://www.w3.org/2000/svg", "")
        if "http://" in ht or "https://" in ht:
            errs.append("External URL in HTML explorer!")
        if hp.stat().st_size > 400_000:
            errs.append(f"HTML too large: {hp.stat().st_size}")

    for rel in (
        "paper/alzheimer_nanoscale_biophysics.pdf",
        "paper/PLAIN_ENGLISH_LAB_NOTEBOOK.md",
        "DESIGN_DECISIONS.md",
        "README.md",
    ):
        p = ROOT / rel
        if not p.exists() or p.stat().st_size < 1000:
            errs.append(f"Missing or too small: {rel}")

    for fn in ("paper/PLAIN_ENGLISH_LAB_NOTEBOOK.md", "paper/alzheimer_nanoscale_biophysics.tex", "DESIGN_DECISIONS.md", "README.md"):
        p = ROOT / fn
        if p.exists():
            t = p.read_text()
            if "Lean 4" in t or "machine-checked" in t:
                errs.append(f"Forbidden Lean wording in {fn}")

    tot = sum(f.stat().st_size for f in ROOT.rglob("*") if f.is_file())
    if tot > 30 * 1024 * 1024:
        errs.append(f"Exceeds 30 MB: {tot}")

    if errs:
        print("AUDIT FAILED:")
        for e in errs:
            print(" -", e)
        sys.exit(1)
    print(f"AUDIT PASSED — {len(jsons)} JSONs, 18 figure files (9 SVG + 9 PDF), HTML {hp.stat().st_size:,} bytes (zero CDNs), total {tot/(1024*1024):.2f} MB (< 30 MB).")


if __name__ == "__main__":
    main()
