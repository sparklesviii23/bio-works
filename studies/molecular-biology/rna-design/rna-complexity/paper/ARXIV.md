# arXiv submission data

**Title:** A Complexity Dichotomy for Combinatorial RNA Designability: Unified NP-Completeness and Canonical Collapse in Lean 4

**Authors:** Pomirleanu Vlad-Andrei

**Primary category:** cs.CC (Computational Complexity)

**Cross-lists:** q-bio.BM (Biomolecules), cs.DS (Data Structures and Algorithms), cs.LO (Logic in Computer Science)

**MSC 2020:** 68Q17 (primary); 92D20, 68V15, 05C70

**ACM CCS:** F.2.2; J.3

**License:** CC BY 4.0

**Comments:** 21 pages, 5 figures, 8 tables. Lean 4 proofs, C++ tests and LaTeX source: https://github.com/sparklesviii23/bio-works/tree/main/studies/molecular-biology/rna-design/rna-complexity

**Source:** `sh paper/make_arxiv.sh` writes `paper/arxiv-source.tar.gz` (main.tex, main.bbl, references.bib, figures/*.tex). The bundle compiles without BibTeX; it uses only standard packages (TikZ, natbib, hyperref, cleveref, placeins, alltt).

**Abstract (plain text for the submission form):**

A word over {A,C,G,U} designs a secondary structure when that structure is the unique maximum-score fold of the word. This study determines the complexity of the design question when the target structure is the only input and no letter is prescribed. The problem is NP-complete in four maximum-pair models: Watson–Crick pairs with isolated pairs allowed; Watson–Crick pairs with a minimum span θ, for every fixed θ ≥ 1; G–U wobble pairs with unit or with weighted scores; and Watson–Crick pairs with a GC content of 40–60% and runs of at most three equal letters. A single reduction from 3-SAT, through not-all-equal 3-SAT, covers all of them. Its long-range constraint is a rival fold that exchanges two isolated base pairs and re-pairs an arbitrarily long stretch of stem between them. Both directions of the reduction, a quadratic size bound, a cubic step bound and a cubic verifier are checked by the Lean 4 kernel with the standard axioms only; the NP-completeness of 3-SAT is cited, not formalized. For the Watson–Crick model with zero span, the same statement was announced earlier and independently by Foote (Zenodo, 30 November 2026) with a different proof. The hardness depends on isolated pairs. When the target and all rivals must be canonical (every pair stacked), every canonical target with at most four helices per loop is designable, and with a minimum span θ ≥ 1 the same holds for five helices with one excluded loop shape. Without the composition constraint, the stacked version of every target of the reduction is designable, for satisfiable and unsatisfiable formulas. A loop with more than 504 inner helices is never designable. Between these bounds the complexity remains open. NP-hardness in the full Turner 2004 model also remains open; there, the same targets of the reduction are undesignable for every formula.
