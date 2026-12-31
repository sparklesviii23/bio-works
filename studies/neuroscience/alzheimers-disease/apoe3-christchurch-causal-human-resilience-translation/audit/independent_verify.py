"""Strict independent audit gate for Study 16."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

BANNED_OVERCLAIM_RE = re.compile(
    r"\b(solved|solves|solving|disproved|disprove|disproves|disproving|disproof|disproofs|"
    r"established|establishes|establishing|proved|prove|proves|proving|proven|"
    r"refuted|refute|refutes|refuting|falsified|falsify|falsifies|falsifying)\b",
    re.IGNORECASE,
)
FORBIDDEN_LABELS = (
    "biorxiv", "medrxiv", "preprint", "peer review", "peer-review", "publisher",
    "master complete", "plain english", "plain-english", "plain-language",
    "for dummies", "lean 4", "machine-checked",
)
PRONOUN_RE = re.compile(r"\b(We|we|Our|our|us|I|you|your)\b")
MD_LINK_RE = re.compile(r"\]\(([^)#]+)(?:#[^)]*)?\)")


def _strip_code(text: str, is_tex: bool = False) -> str:
    s = re.sub(r"https?://\S+", " ", text)
    if is_tex:
        s = re.sub(r"\\[a-zA-Z]+", " ", s)
        s = re.sub(r"\$[^$]*\$", " ", s)
    else:
        s = re.sub(r"```.*?```", " ", s, flags=re.DOTALL)
        s = re.sub(r"`[^`]*`", " ", s)
    return s


def main() -> None:
    errs: list[str] = []
    for fn in (
        "source_inventory.json",
        "module1_frozen_christchurch_axes.json",
        "module2_apoech_and_asymad.json",
        "module3_multicohort_ad_hd.json",
        "module4_single_nucleus_511donors.json",
    ):
        p = ROOT / "results" / fn
        if not p.exists():
            errs.append(f"Missing results/{fn}")
        else:
            raw = p.read_text(encoding="utf-8")
            if "NaN" in raw or "Infinity" in raw:
                errs.append(f"Non-finite token in results/{fn}")
            json.loads(raw)
    for st in (
        "F1_isogenic_christchurch_causal_axes",
        "F2_apoech_patient_and_asymad_holdout",
        "F3_819brain_ad_vs_huntington_specificity",
        "F4_random_null_permutation_and_therapeutic_tradeoff",
        "F5_single_nucleus_511brain_celltype_resolution",
    ):
        for ext in ("svg", "pdf"):
            if not (ROOT / "figures" / f"{st}.{ext}").exists():
                errs.append(f"Missing figures/{st}.{ext}")
    pdf_p = ROOT / "paper" / "apoe3_christchurch_causal_human_resilience.pdf"
    if not pdf_p.exists():
        errs.append("Missing compiled PDF")
    hp = ROOT / "interactive" / "christchurch_resilience_translation_explorer.html"
    ht = hp.read_text(encoding="utf-8")
    ht_no_ns = ht.replace("http://www.w3.org/2000/svg", "")
    if "http://" in ht_no_ns or "https://" in ht_no_ns:
        errs.append("External URL inside offline HTML")
    vis = re.sub(r"<script.*?</script>|<style.*?</style>|<[^>]+>", " ", ht, flags=re.DOTALL | re.IGNORECASE)
    if BANNED_OVERCLAIM_RE.findall(vis):
        errs.append(f"Banned words in HTML: {sorted(set(BANNED_OVERCLAIM_RE.findall(vis)))}")
    if PRONOUN_RE.findall(vis):
        errs.append(f"Pronouns in HTML: {sorted(set(PRONOUN_RE.findall(vis)))}")
    for rel in ("README.md", "PROTOCOL.md", "DESIGN_DECISIONS.md", "paper/SUMMARY.md", "paper/apoe3_christchurch_causal_human_resilience.tex"):
        raw = (ROOT / rel).read_text(encoding="utf-8")
        low = raw.lower()
        for bad in FORBIDDEN_LABELS:
            if bad in low:
                errs.append(f"Forbidden label '{bad}' in {rel}")
        cl = _strip_code(raw, is_tex=rel.endswith(".tex"))
        if BANNED_OVERCLAIM_RE.findall(cl):
            errs.append(f"Banned words {sorted(set(BANNED_OVERCLAIM_RE.findall(cl)))} in {rel}")
        if PRONOUN_RE.findall(cl):
            errs.append(f"Pronouns {sorted(set(PRONOUN_RE.findall(cl)))} in {rel}")
        if rel.endswith(".md"):
            for tgt in MD_LINK_RE.findall(raw):
                if not tgt.startswith(("http://", "https://", "mailto:")) and not ((ROOT / rel).parent / tgt).resolve().exists():
                    errs.append(f"Broken link '{tgt}' in {rel}")
    tot = sum(f.stat().st_size for f in ROOT.rglob("*") if f.is_file())
    if tot >= 30 * 1024 * 1024:
        errs.append(f"Exceeds 30 MB: {tot}")
    if errs:
        print("AUDIT FAILED:\n" + "\n".join(" - " + e for e in errs))
        sys.exit(1)
    print(f"STUDY 16 AUDIT PASSED — HTML {hp.stat().st_size:,} B (zero CDNs), total {tot/(1024*1024):.2f} MB (< 30 MB).")


if __name__ == "__main__":
    main()
