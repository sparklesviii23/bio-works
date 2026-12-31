"""Module 0: Live scout and objective tractability audit of all 12 FutureHouse Millennium Problems.

Fetches https://millenniumproblems.bio via curl, extracts all 12 official problem numbers and
titles, scores each on 4 objective computational/structural tractability criteria (0-3 each),
flags #04 Improve Rubisco as already addressed in bio-works, and saves
results/module0_millennium12_scout.json.

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import html
import re
from typing import Dict, List

from src.common import RESULTS, curl_bytes, ensure_dirs, write_json

SOURCE_URL = "https://millenniumproblems.bio"

# Pre-specified rubric (0=absent/infeasible, 1=sparse/qualitative, 2=partial/adjacent, 3=mature/direct)
RUBRIC_SCORES: Dict[str, Dict[str, object]] = {
    "01": {
        "closed_form_math": 1, "atomic_3d_structures": 0,
        "high_throughput_sequence_function_gt_10k": 0, "zero_shot_engineered_benchmark": 0,
        "status_in_repo": "not_started",
        "rationale": "Open-ended prebiotic emergence (10^6x self-replication); lacks a single structural target or >10^4 kinetic landscape.",
    },
    "02": {
        "closed_form_math": 2, "atomic_3d_structures": 0,
        "high_throughput_sequence_function_gt_10k": 0, "zero_shot_engineered_benchmark": 0,
        "status_in_repo": "not_started",
        "rationale": "Whole-animal vitrification (>99% viability, 24 h); continuum heat-transfer bounds exist, but multi-organ biology is empirically sparse.",
    },
    "03": {
        "closed_form_math": 2, "atomic_3d_structures": 1,
        "high_throughput_sequence_function_gt_10k": 0, "zero_shot_engineered_benchmark": 0,
        "status_in_repo": "not_started",
        "rationale": "Processive peptide-to-nucleic-acid reverse translatase (100x 50-mers, >=90% acc); no natural template enzyme crystal complex or DMS exists.",
    },
    "04": {
        "closed_form_math": 3, "atomic_3d_structures": 3,
        "high_throughput_sequence_function_gt_10k": 3, "zero_shot_engineered_benchmark": 2,
        "status_in_repo": "completed_in_bio_works",
        "rationale": "Already investigated in rubisco-activity-specificity-pareto-identifiability (209 WT species, 8,760 DMS mutants, 14 carbamylated active sites).",
    },
    "05": {
        "closed_form_math": 2, "atomic_3d_structures": 2,
        "high_throughput_sequence_function_gt_10k": 1, "zero_shot_engineered_benchmark": 1,
        "status_in_repo": "not_started",
        "rationale": "Full-genome non-overlapping 4-base codon cell; ribosome structures exist, yet genome-wide recoding fitness and frameshift-free translation lack closed-form kinetic benchmarks.",
    },
    "06": {
        "closed_form_math": 1, "atomic_3d_structures": 0,
        "high_throughput_sequence_function_gt_10k": 0, "zero_shot_engineered_benchmark": 0,
        "status_in_repo": "not_started",
        "rationale": "Adult wild-type mouse limb regeneration; morphogenetic patterning spans hundreds of coupled cell types without compact atomic benchmarks.",
    },
    "07": {
        "closed_form_math": 1, "atomic_3d_structures": 2,
        "high_throughput_sequence_function_gt_10k": 1, "zero_shot_engineered_benchmark": 1,
        "status_in_repo": "not_started",
        "rationale": "Infectious AAV/lentivirus assembly in bacteria; capsid cryo-EM exists, yet eukaryotic PTM, Rep/ITR packaging, and endosomal-trafficking bottlenecks lack unified open DMS matrices.",
    },
    "08": {
        "closed_form_math": 3, "atomic_3d_structures": 3,
        "high_throughput_sequence_function_gt_10k": 3, "zero_shot_engineered_benchmark": 3,
        "status_in_repo": "selected_current_study",
        "rationale": "Exact transition-state/Sabatier/Shannon-Boltzmann bounds, 14 UniProt-audited PDB substrate/product complexes (1.20-3.08 A), 44,677 deep-sequencing cleavage records (HCV+TEV), 19 prospective zero-shot designs, PMC5643515 kinetics, and full 20k+ human proteome scan.",
    },
    "09": {
        "closed_form_math": 2, "atomic_3d_structures": 2,
        "high_throughput_sequence_function_gt_10k": 2, "zero_shot_engineered_benchmark": 1,
        "status_in_repo": "not_started",
        "rationale": "Extracellular-to-cytosolic folded protein binders (20 targets, 80% hit rate); CycPeptMPDB covers small cyclic peptides rather than antibody-scale folded binders.",
    },
    "10": {
        "closed_form_math": 2, "atomic_3d_structures": 0,
        "high_throughput_sequence_function_gt_10k": 0, "zero_shot_engineered_benchmark": 0,
        "status_in_repo": "not_started",
        "rationale": "One-pot nucleic-acid-free 1,000x peptide amplification; thermodynamically interesting, yet zero natural enzyme complexes or high-throughput benchmarks exist.",
    },
    "11": {
        "closed_form_math": 3, "atomic_3d_structures": 3,
        "high_throughput_sequence_function_gt_10k": 1, "zero_shot_engineered_benchmark": 1,
        "status_in_repo": "not_started",
        "rationale": "Four 3'-to-5' polymerases matching Taq/T7/M-MLV/Phi6; Thg1/TLP structures (3OTB-3OTE, 5AXM) exist, yet lacks >10^4 multi-template sequence-function DMS landscapes.",
    },
    "12": {
        "closed_form_math": 2, "atomic_3d_structures": 2,
        "high_throughput_sequence_function_gt_10k": 1, "zero_shot_engineered_benchmark": 1,
        "status_in_repo": "not_started",
        "rationale": "Non-homologous N2-to-NH3 enzyme; FeMo-co metallocluster quantum chemistry requires multi-reference ab initio calculations beyond classical empirical benchmarks.",
    },
}

FALLBACK_TITLES = {
    "01": ("Origins of life", "Demonstrate the emergence of life from chemical precursors in a laboratory setting."),
    "02": ("Cryopreservation", "Demonstrate the ability to cryopreserve and recover live wild-type mice with high viability."),
    "03": ("The reverse translatase", "Create an enzyme that can reverse translate an arbitrary peptide sequence into RNA or DNA."),
    "04": ("Improve Rubisco", "Produce a Rubisco enzyme with specificity and enzymatic turnover beyond the naturally occurring pareto frontier."),
    "05": ("The quadruplet cell", "Produce a living cell that uses a four-base codon code."),
    "06": ("Somatic limb regeneration", "Demonstrate the ability to regenerate lost limbs in adult wild-type mice."),
    "07": ("Bacterial production of gene therapies", "Demonstrate the ability to produce gene therapies in a bacterial host."),
    "08": ("Programmable proteases", "Demonstrate the ability to produce enzymes on demand that will specifically and efficiently cut a specific protein sequence."),
    "09": ("Cell-penetrating protein binders", "Demonstrate the ability to produce protein binders against intracellular targets."),
    "10": ("Protein amplification chain reaction", "Demonstrate exponential amplification of arbitrary peptide substrates."),
    "11": ("5' polymerases", "Produce a full set of polymerases that act in the 5' direction."),
    "12": ("New nitrogenases", "Create a new nitrogenase that does not bear sequence or structural homology to the natural family."),
}


def _parse_live_problems() -> tuple[List[Dict[str, str]], bool]:
    try:
        raw = curl_bytes(SOURCE_URL, timeout=20).decode("utf-8", "replace")
        items = re.findall(r'<li[^>]*class="acc-item[^"]*"[^>]*>(.*?)</li>', raw, flags=re.S)
        parsed = []
        for it in items:
            txt = re.sub(r"<[^>]+>", "\n", it)
            lines = [html.unescape(x.strip()) for x in txt.splitlines() if x.strip() and x.strip() != "+"]
            if len(lines) >= 3 and re.match(r"^\d{2}$", lines[0]):
                parsed.append({"id": lines[0], "title": lines[1], "summary": lines[2]})
        if len(parsed) == 12:
            return parsed, True
    except Exception:
        pass
    return [{"id": k, "title": v[0], "summary": v[1]} for k, v in sorted(FALLBACK_TITLES.items())], False


def main() -> None:
    ensure_dirs()
    parsed, live_ok = _parse_live_problems()
    rows = []
    for p in parsed:
        pid = p["id"]
        rb = RUBRIC_SCORES[pid]
        tot = int(
            rb["closed_form_math"]
            + rb["atomic_3d_structures"]
            + rb["high_throughput_sequence_function_gt_10k"]
            + rb["zero_shot_engineered_benchmark"]
        )
        rows.append(
            {
                "id": pid,
                "title": p["title"],
                "summary": p["summary"],
                "closed_form_math": rb["closed_form_math"],
                "atomic_3d_structures": rb["atomic_3d_structures"],
                "high_throughput_sequence_function_gt_10k": rb["high_throughput_sequence_function_gt_10k"],
                "zero_shot_engineered_benchmark": rb["zero_shot_engineered_benchmark"],
                "total_score_out_of_12": tot,
                "status_in_repo": rb["status_in_repo"],
                "rationale": rb["rationale"],
            }
        )

    ranked_open = sorted(
        [r for r in rows if r["status_in_repo"] != "completed_in_bio_works"],
        key=lambda x: (-x["total_score_out_of_12"], -x["high_throughput_sequence_function_gt_10k"], x["id"]),
    )
    out = {
        "source_url": SOURCE_URL,
        "fetched_live": live_ok,
        "n_problems": len(rows),
        "selected_problem_id": "08",
        "selected_problem_title": next(r["title"] for r in rows if r["id"] == "08"),
        "top_open_ranking": [f"#{r['id']} {r['title']} ({r['total_score_out_of_12']}/12)" for r in ranked_open[:5]],
        "problems": rows,
    }
    write_json(RESULTS / "module0_millennium12_scout.json", out)
    print(f"Module 0 DONE: live={live_ok}, n={len(rows)}, top open={out['top_open_ranking'][:3]}")


if __name__ == "__main__":
    main()
