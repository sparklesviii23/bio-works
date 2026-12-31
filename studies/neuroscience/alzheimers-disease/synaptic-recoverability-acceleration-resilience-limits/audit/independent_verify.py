"""Strict independent audit gate enforcing scientific writing, anti-overclaiming, JSON purity, zero-CDN HTML, link integrity, and disk budget."""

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

PRONOUN_RE = re.compile(r"\b(We|we|Our|our|us|I|you|your)\b")
MD_LINK_RE = re.compile(r"\]\(([^)#]+)(?:#[^)]*)?\)")


def _strip_code_and_urls(text: str, is_tex: bool = False) -> str:
    s = re.sub(r"https?://\S+", " ", text)
    if is_tex:
        s = re.sub(r"\\[a-zA-Z]+", " ", s)
        s = re.sub(r"\$[^$]*\$", " ", s)
    else:
        s = re.sub(r"```.*?```", " ", s, flags=re.DOTALL)
        s = re.sub(r"`[^`]*`", " ", s)
    return s


def _strip_html_visible(html: str) -> str:
    s = re.sub(r"<script.*?</script>", " ", html, flags=re.DOTALL | re.IGNORECASE)
    s = re.sub(r"<style.*?</style>", " ", s, flags=re.DOTALL | re.IGNORECASE)
    s = re.sub(r"<[^>]+>", " ", s)
    return s


def main() -> None:
    errs: list[str] = []

    req_jsons = (
        "source_inventory.json",
        "module1_frozen_dlbs_model.json",
        "module1_flagship_acceleration.json",
        "module2_irreversibility_synaptic.json",
        "module3_resilience_failure_subtypes.json",
        "module4_memory_and_synthesis.json",
    )
    for fn in req_jsons:
        p = ROOT / "results" / fn
        if not p.exists():
            errs.append(f"Missing results/{fn}")
        else:
            raw = p.read_text()
            if "NaN" in raw or "Infinity" in raw:
                errs.append(f"Non-finite token in results/{fn}")
            json.loads(raw)

    stems = (
        "F1_flagship_acceleration_holdout",
        "F2_irreversibility_synaptic_restoration",
        "F3_resilience_failure_subtypes",
        "F4_memory_erasure_and_synthesis",
    )
    for st in stems:
        for ext in ("svg", "pdf"):
            if not (ROOT / "figures" / f"{st}.{ext}").exists():
                errs.append(f"Missing figures/{st}.{ext}")

    hp = ROOT / "interactive" / "recoverability_acceleration_lab.html"
    if not hp.exists():
        errs.append("Missing interactive HTML explorer")
    else:
        ht = hp.read_text()
        ht_no_ns = ht.replace("http://www.w3.org/2000/svg", "")
        if "http://" in ht_no_ns or "https://" in ht_no_ns:
            errs.append("External URL detected inside offline HTML explorer")
        if hp.stat().st_size > 350_000:
            errs.append(f"Offline HTML exceeds 350 KB: {hp.stat().st_size}")
        vis = _strip_html_visible(ht)
        bad_w = BANNED_OVERCLAIM_RE.findall(vis)
        if bad_w:
            errs.append(f"Banned overclaim words in HTML: {sorted(set(bad_w))}")
        bad_p = PRONOUN_RE.findall(vis)
        if bad_p:
            errs.append(f"Pronouns in HTML: {sorted(set(bad_p))}")

    docs = (
        "README.md",
        "PROTOCOL.md",
        "DESIGN_DECISIONS.md",
        "paper/SUMMARY.md",
        "paper/synaptic_recoverability_acceleration_limits.tex",
        "paper/synaptic_recoverability_acceleration_limits.pdf",
    )
    for rel in docs:
        p = ROOT / rel
        if not p.exists() or p.stat().st_size < 500:
            errs.append(f"Missing or too small: {rel}")

    prose_docs = (
        "README.md",
        "PROTOCOL.md",
        "DESIGN_DECISIONS.md",
        "paper/SUMMARY.md",
        "paper/synaptic_recoverability_acceleration_limits.tex",
    )
    for rel in prose_docs:
        p = ROOT / rel
        if not p.exists():
            continue
        raw = p.read_text()
        low = raw.lower()
        for bad_lbl in FORBIDDEN_LABELS:
            if bad_lbl in low:
                errs.append(f"Forbidden label '{bad_lbl}' in {rel}")
        cleaned = _strip_code_and_urls(raw, is_tex=rel.endswith(".tex"))
        bad_w = BANNED_OVERCLAIM_RE.findall(cleaned)
        if bad_w:
            errs.append(f"Banned overclaim words {sorted(set(bad_w))} in {rel}")
        bad_p = PRONOUN_RE.findall(cleaned)
        if bad_p:
            errs.append(f"First/second-person pronouns {sorted(set(bad_p))} in {rel}")
        if rel.endswith(".md"):
            for target in MD_LINK_RE.findall(raw):
                if target.startswith(("http://", "https://", "mailto:")):
                    continue
                tp = (p.parent / target).resolve()
                if not tp.exists():
                    errs.append(f"Broken relative markdown link '{target}' in {rel}")

    tot = sum(f.stat().st_size for f in ROOT.rglob("*") if f.is_file())
    if tot >= 30 * 1024 * 1024:
        errs.append(f"Study folder exceeds 30 MB budget: {tot / (1024 * 1024):.2f} MB")

    if errs:
        print("AUDIT FAILED:")
        for e in errs:
            print(" -", e)
        sys.exit(1)

    print(
        f"AUDIT PASSED — {len(req_jsons)} finite JSONs, {len(stems)*2} vector figures, "
        f"PDF/LaTeX/PROTOCOL/SUMMARY/DESIGN_DECISIONS, HTML {hp.stat().st_size:,} bytes (zero CDNs), "
        f"total {tot / (1024 * 1024):.2f} MB (< 30 MB)."
    )


if __name__ == "__main__":
    main()
