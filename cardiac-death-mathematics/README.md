# Mathematical Foundations of Sudden Cardiac Death Risk and Mechanistic Identifiability in Brugada Syndrome

A reproducible mathematical, statistical, and formal-verification research repository comprising two companion manuscripts, a machine-checked **Lean 4 + Mathlib** theorem library (`17` modules, `204` proved declarations, `27/27` principal theorems verified with zero warnings and only standard axioms), empirical reanalyses of public human cohorts, and explicitly labeled synthetic biophysical benchmarks.

- **Paper A — Population Burden and Sudden Cardiac Death:** [paper_A_lvef_mathematics.pdf](manuscripts/paper_A_lvef_mathematics.pdf)
- **Paper B — Brugada Syndrome and Mechanistic Inference:** [paper_B_brugada_identifiability.pdf](manuscripts/paper_B_brugada_identifiability.pdf)
- **Ten-Minute Presentation:** [ten_minutes.pdf](presentation/ten_minutes.pdf) · [Speaker notes](presentation/speaker_notes.md)

---

## Principal Scientific Findings

### Paper A: When do most sudden cardiac deaths occur above 35% LVEF?
- **Exact composition law (`A1`):** For baseline low-LVEF prevalence $\pi$ and same-horizon competing-risk cumulative incidences $r_H, r_L$, the event share above 35% is $F_L = (1-\pi)r_L / (\pi r_H + (1-\pi)r_L)$, exceeding $50\%$ iff $(1-\pi)r_L > \pi r_H$.
- **Population dependence:** Baseline community echocardiography cohorts (ARIC $\ge 36/44$, CHS $\ge 208/275$) support an above-threshold majority, whereas the prospective MUSIC heart-failure cohort ($N=992$) yields **27.61%** (95% bootstrap CI `17.99–37.92%`) at 36 months, with an exact unrestricted full-census upper bound of **34.09%** (`15/44`, `A10`).
- **Missingness, horizon, and prediction limits (`A2–A9`):** High pre-event missingness in case registries (Oregon SUDS, Fingesture) leaves the complete-series majority sensitive to selection (`A5`, `A8`, `A9`). Equal-horizon reconstruction in PROFID moves from `47.0%` (12m) to `52.3%` (36m) for a composite arrhythmic endpoint, leaving a fatal-only majority unresolved. Rare-event PPV ceilings (`A2`), AUROC–calibration decoupling (`A3`), measurement-error attenuation and differential-error inflation (`A4`), competing-risk ranking reversal (`A6`), and untreated-risk vs. treatment-benefit reversal (`A7`) bound clinical inference.

### Paper B: What human Brugada observations can and cannot distinguish
- **Endpoint-specific human evidence:** Regional conduction delay is the most consistent substrate finding; abnormal recovery helps explain ECG morphology and selected early organized VF activity; structural change is plausible in a subset. No single mechanism is established as universally necessary, sufficient, or unique.
- **Label sensitivity (`B9`):** On 363 unchanged Brugada-HUCA recordings, a fixed surface-voltage score shifted in tie-adjusted AUROC by **+0.140** (`+0.079 to +0.202`) solely after reference diagnostic relabeling, matching the sharp one-way relabeling pair decomposition.
- **Repeated-measurement identifiability (`B1–B16`, `U1`):**
  - `B7–B11`: Sharp coexistence moment bounds, complete-law overlap criteria, and exact scale-free panel boundaries ($\eta \le 2r$ and $\eta + (n-1)\max(0,\eta-r) \le 1$).
  - `B12–B13`: Calibration-free 4-repeat Hankel discriminant $\Delta_4 = m_4 m_2 - m_3^2 - m_2^3 \ge 0$ ($\Delta_4 = 0 \iff$ at most two support points) and bivariate cross-visit covariance cancellation of same-visit fiducial cross-talk. On real human serial ECGs (`n=59` four-day records; `n=84` paired records), $\hat{\Delta}_4 / \hat{M}_2^3$ refutes a constant-severity binary subgroup law on mean QRS (`2.080`), T-amp (`2.637`), and mean JT (`2.050`), and cross-visit rank tests refute a single scalar mechanism ($1 - \hat{r}_{\mathrm{lat}}^2 = 0.967$ for mean QRS vs. mean JT).
  - `B14`: Exact observational impossibility theorems proving that unbounded severity (single channel) and unknown $2\times2$ linear cross-talk (second-order bivariate covariances) allow pure disjoint subgroups ($uv \equiv 0$) to mimic coexistence identically.
  - `B15–B16`: Fourth-order $6\times6$ quadratic-cone moment geometry ($H_6$, recoverable from four conditionally independent visits) breaks both `B14a` and `B14b` mathematically; selective axis perturbations (`B16a`) and $H_6$ nullvector factorization (`B16b`) recover the unknown mixing slopes directly. In an explicitly labeled synthetic benchmark ($M = [[1, 0.25], [0.35, 1]]$), `B15` reaches `91%` power at $n=60$ and `100%` for $n \ge 150$. In real human serial ECGs, within-person heart-rate variation pins the JT-to-QRS cross-talk ratio at `0.016`, while `n=59` four-day records remain underpowered for fourth-order $H_6$ separation (95% CIs cross zero).

---

## Formal Verification Summary (Lean 4 + Mathlib)

| Category | Verified | Warnings / `sorry` | Permitted Axioms |
|---|---:|---:|---|
| Principal theorems (`A1–A10`, `B1–B16`, `U1`) | **27 / 27** | `0` | `propext`, `Classical.choice`, `Quot.sound` |
| Supporting lemmas & theorems | **158 / 158** | `0` | `propext`, `Classical.choice`, `Quot.sound` |
| Exact arithmetic certificates | **19 / 19** | `0` | `propext`, `Classical.choice`, `Quot.sound` |
| **Total (`17` modules)** | **204 / 204** | **`0`** | Standard Lean/Mathlib axioms only |

Key verification files: [CardiacResearch.lean](formal_verification/CardiacResearch.lean) · [formal_verification_matrix.csv](formal_verification/formal_verification_matrix.csv) · [axioms.json](formal_verification/audits/axioms.json) · [specification.md](mathematics/specification.md) · [A_proofs.md](mathematics/A_proofs.md) · [B_proofs.md](mathematics/B_proofs.md).

Formal proofs verify logical deduction within their explicit mathematical models; they do not validate clinical adjudication, measurement calibration, or biological causation.

---

## Reproduction

Run the public workflow from the repository root:

```sh
./reproduce_all.sh public
```

This verifies archived checksums and analysis locks, checks frozen aggregate JSON snapshots of research-only Zenodo workbooks without opening raw patient files, analyzes public MUSIC (`doi:10.13026/z3m7-rf58`) and Brugada-HUCA (`doi:10.13026/9gvk-m592`) data, runs the Mitchell–Schaeffer cable and synthetic mixing benchmarks, compiles all 17 Lean 4 + Mathlib modules from fresh project sources, runs all 26 `pytest` regression tests, and compiles both manuscripts and slides via `tectonic` with zero warnings.

For authorized local research with checksum-matched Zenodo workbooks (`10.5281/zenodo.3266179`, `10.5281/zenodo.3465811`) stored under `data/zenodo/raw/` (excluded from Git), run `./reproduce_all.sh research`.

### Requirements
- Python 3.13 (`uv`, packages pinned in [environment/requirements.txt](environment/requirements.txt))
- Lean `v4.34.0-rc1` + pinned Mathlib (`elan` / `lake`)
- `Rscript` (base R), `c++` (C++17), `tectonic`, `pdfinfo`, `shasum`

---

## Data Provenance & Scope
- **Public datasets:** MUSIC 1.0.1 (PhysioNet, ODbL), Brugada-HUCA v1.0.0 & v2.0.0 (PhysioNet, CC BY-SA 4.0), and verified published clinical aggregates (all PubMed citations attributed under NCBI/PubMed terms of use).
- **Research-only datasets:** Raw Hong Kong Brugada workbooks (`10.5281/zenodo.3266179`, `10.5281/zenodo.3465811`) are **never committed or distributed** in this repository; only checksummed aggregate summaries (`results/*.json`) are included.
- **Scope:** Strictly retrospective, observational, mathematical, and synthetic-benchmark research. No patient-specific clinical guidance or device-implantation rules are proposed.

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../README.md#study-index)
