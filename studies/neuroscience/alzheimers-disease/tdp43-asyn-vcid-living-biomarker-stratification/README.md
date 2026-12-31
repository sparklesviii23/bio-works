# Living-Human TDP-43 (LATE-NC), α-Synuclein (LB) & VCID Co-Pathology Biomarker Stratification

**Epistemic status:** `[CONDITIONAL MATH + EXPLORATORY SIMULATION]`  
**Run ID:** `run_06bb2f983d` · **Seed:** `42` · **Ensemble:** `500` Monte Carlo / bootstrap draws (`±35%` parameter jitter) · **Epistemic provenance check:** `0` violations (`395` verified `{{json:...}}` tags)

> **Scope & Honesty Note:** This study grounds kinetic, prevalence, assay-censoring, and clinical effect parameters in published human literature (`50` retrieved references), structural wild-type audits (`PDB 7KWZ`/`Q13148`, `6CU7`/`P37840`), and mass-conserving ODEs. Because no living-human autopsy-linked Phase 3 IP-NULISA `HDGFL2` + `αSyn-SAA` + `VCID` cohort currently exists publicly, donor-level screening and blind-vault holdout tables are **literature-calibrated synthetic cohorts** — not newly drawn wet-lab patient measurements. Nothing here is medical advice or clinical dosing guidance.

Read the **[Rendered Report (SUMMARY_RENDERED.md)](paper/SUMMARY_RENDERED.md)** (or the raw provenance-tagged **[SUMMARY.md](paper/SUMMARY.md)**) and the frozen pre-registration **[FROZEN_PROTOCOL.md](protocol/FROZEN_PROTOCOL.md)**.

---

## Five Workstreams at a Glance

| Workstream | Core Question | Key Quantitative Result (95% MC / CI) | Output JSON |
| :--- | :--- | :--- | :--- |
| **A — Human Cryptic-Exon Proteome Screen** | Can any of `45` curated human TDP-43 cryptic neo-peptides (inside `165` genes) beat or complement `HDGFL2`? | **`0/45`** reach `1.0 fM` in unenriched free plasma during Stage 1 amygdala-only LATE-NC. `NPTX2` (`1.77 fM`), `IGLON5` (`1.99 fM`), and `SYT7` (`1.42 fM`) complement `HDGFL2` (`1.84 fM`) in a 4-plex limbic CSF panel (`3.82×` Stage 2 molar gain, `[2.58, 5.95]`; pushes Stage 1 CSF sum above `1.0 fM`). | [workstream_a](results/workstream_a_cryptic_proteome.json) |
| **B — Stage 1 Amygdala Blind Spot** | How much do `MRI` amygdala/hippocampus ratio, `FDG-PET` IMT ratio, and olfactory `UPSIT` cut Stage 1 focal leakage? | Discovery focal OOF AUC rises from `0.727` (fluid-only `M2`) to **`0.947`** (triad `M3`, `[0.921, 0.972]`), cutting focal leakage `21.9% → 2.7%` and full 8-stratum leakage `35.4% → 29.8%`. Blind site-shifted stress test (`H2`): **`AUC = 0.722`** (`[0.658, 0.782]`). | [workstream_b](results/workstream_b_stage1_blindspot.json) |
| **C — 8-Stratum AD + LATE-NC + LB + VCID + ARIA** | How does adding VCID (`WMH`, `PlGF`) reshape efficacy dilution and anti-amyloid `ARIA` risk? | Effect dilution drops to **`0.54×`** (`[0.47, 0.61]`; implied Pure-AD CDR-SB Δ `0.84` vs. Clarity AD `0.45`). VCID+ strata carry **`2.03×`** lecanemab ARIA-E risk (`18.2%` vs. `9.1%`), driving **`57.2%`** of ARIA-E and **`58.3%`** of ARIA-H (peaking near `50.0%` in `APOE4` homozygotes + VCID). | [workstream_c](results/workstream_c_8stratum_vcid_aria.json) |
| **D — Blood-First → Reflex-CSF 2-Stage Funnel** | How many lumbar punctures can be avoided while preserving trial power? | Non-invasive blood + MRI + `UPSIT` triage sends **`24.9%`** gray-zone patients to reflex CSF — cutting lumbar punctures by **`75.5%`** (`[67.0%, 83.3%]`: `297` vs. `1,075` LPs) while keeping power (`N_rand = 327` vs. `317` all-CSF, `865` unstratified) and `29.6%` leakage. | [workstream_d](results/workstream_d_reflex_funnel.json) |
| **E — Longitudinal PD Schedule & Cross-Seeding ODE** | What serial sampling beats Trial 1's regression-to-the-mean (RTM) kill? | Minimum schedule surviving `rtm`: **`4` visits over `24` months at `≤5%` CV** (slope reliability `0.84`, **`66`/arm** for `30%` slowing, **`24`/arm** for `50%` slowing). Tobit MLE cuts `8%`-censoring bias (`-18.9% → +0.9%`). Distinguishing amyloid-clearing cross-seeding (`~18%` Stage 1 slowing) vs. independent TDP-43 requires `~93`/arm. | [workstream_e](results/workstream_e_longitudinal_pd_schedule.json) |

---

## Single-Shot Blind Vault Scoreboard (`α_eff = 0.05`, `0` Peeks)

Both declarative logistic models were hash-locked in `models/` + `protocol/FROZEN_PROTOCOL.md` and evaluated once in memory against encrypted external synthetic holdout cohorts (ciphertexts and keys excluded from git):

| Locked Model | Holdout Cohort | `N` | Blind AUC | 95% CI | Accuracy | Mann-Whitney `p` | Result |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `lock_mixed_copath_v1` | `H1_external_mixed_ad` (8-stratum mixed) | `420` | **`0.872`** | `[0.836, 0.909]` | `77.9%` | `5.69e-28` | **PASS** |
| `lock_stage1_focal_v1` | `H2_stage1_focal_stress` (Pure AD vs. Stage 1 focal) | `220` | **`0.722`** | `[0.658, 0.782]` | `61.8%` | `1.25e-08` | **PASS** |

*Domain-shift takeaway:* The drop from discovery AUC (`0.95–0.96`) to blind multi-site holdout AUC (`0.872` mixed, `0.722` Stage 1 focal) highlights how strongly site offsets and weak focal signal attenuate early detection — real human calibration remains essential.

---

## Adversarial Red-Team Null Audit (`5` Survived / `4` Killed)

All negative verdicts from [redteam_null_audit.json](results/redteam_null_audit.json) are reported without override:

- **`UNIDENTIFIABLE / NEGATIVE` — `plasma NfL` (`M1`)** killed by `severity_confounder` (`severity_only_R² = 0.531`, `ΔR² = 0.003`).
- **`UNIDENTIFIABLE / NEGATIVE` — NMD-degraded cryptic targets (`A3`, incl. `STMN2`/`UNC13A`)** killed by `gene_permutation` (`z = -1.34`, `p = 0.107`).
- **`UNIDENTIFIABLE / NEGATIVE` — 2-visit / 12-month / 15% CV `HDGFL2`** killed by `rtm` (`added_p = 0.365`).
- **`UNIDENTIFIABLE / NEGATIVE` — unstratified 8-stratum CDR-SB threshold** killed by `heterogeneous_mixture` (`BIC advantage = -294.3`).
- **`SURVIVED_NULLS`** — `M4` mixed logit (`severity_confounder` & `batch_offset`), `M3` Stage 1 triad (`severity_confounder`), `A1` NMD-escaping 16-gene set (`gene_permutation` `z = +9.73`), and 4-visit/24-mo/5%-CV `HDGFL2` (`rtm` `added_p = 3.55e-35`).

---

## Reproduce

```sh
chmod +x run.sh
./run.sh
```
