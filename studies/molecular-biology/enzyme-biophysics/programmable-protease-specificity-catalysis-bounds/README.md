# Programmable Site-Specific Proteases: Specificity, Catalysis & Zero-Shot Design Bounds

**Author:** Pomirleanu Vlad-Andrei  
**Target:** FutureHouse / Edison Scientific Millennium Problem #08 (*Programmable proteases*, `https://millenniumproblems.bio`)  
**Paper:** [programmable_protease_specificity_catalysis_bounds.pdf](paper/programmable_protease_specificity_catalysis_bounds.pdf)  
**Interactive Explorer (100% offline):** [explorer.html](interactive/explorer.html)  
**Mathematical proofs:** [Proofs and exact checks](paper/proofs/README.md)

**Protocol:** [PROTOCOL.md](PROTOCOL.md) · **Design Decisions:** [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)

> **Verification Statement & Scope:** Symbolic checks test the stated identities. The revised manuscript pairs analytic proofs with exact arithmetic certificates. Neither verifies the biological assumptions. This work represents theoretical modeling and public-data reanalysis, not experimental engineering validation, medical advice, or clinical guidance.

---

## 1. Live 12-Problem Tractability Scout (`millenniumproblems.bio`)

All 12 FutureHouse Millennium Problems were fetched live (`fetched_live = True`) and ranked across four objective tractability axes (0–3 each, maximum 12). Problem #04 (*Improve Rubisco*) is already documented in [rubisco-activity-specificity-pareto-identifiability](../rubisco-activity-specificity-pareto-identifiability/README.md). Among the 11 open challenges, **#08 *Programmable proteases*** ranks first (**`12/12`**), ahead of `#11 5′ polymerases` (`8/12`) and `#09 Cell-penetrating protein binders` (`7/12`).

| # | Problem | Math | 3D PDB | >10k DMS | Zero-Shot | Total | Repo Status |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| `01` | Origins of life | 1 | 0 | 0 | 0 | **1/12** | `not_started` |
| `02` | Cryopreservation | 2 | 0 | 0 | 0 | **2/12** | `not_started` |
| `03` | The reverse translatase | 2 | 1 | 0 | 0 | **3/12** | `not_started` |
| `04` | Improve Rubisco | 3 | 3 | 3 | 2 | **11/12** | `completed_in_bio_works` |
| `05` | The quadruplet cell | 2 | 2 | 1 | 1 | **6/12** | `not_started` |
| `06` | Somatic limb regeneration | 1 | 0 | 0 | 0 | **1/12** | `not_started` |
| `07` | Bacterial production of gene therapies | 1 | 2 | 1 | 1 | **5/12** | `not_started` |
| `08` | Programmable proteases | 3 | 3 | 3 | 3 | **12/12** | `selected_current_study` |
| `09` | Cell-penetrating protein binders | 2 | 2 | 2 | 1 | **7/12** | `not_started` |
| `10` | Protein amplification chain reaction | 2 | 0 | 0 | 0 | **2/12** | `not_started` |
| `11` | 5′ polymerases | 3 | 3 | 1 | 1 | **8/12** | `not_started` |
| `12` | New nitrogenases | 2 | 2 | 1 | 1 | **6/12** | `not_started` |

---

## 2. Core Findings Across Three Evidence Tiers

1. **Six conditional statements (`[CONDITIONAL MATH]`, `SymPy` residual `= 0` across `14` checks):**
   - **Theorem 1 (Necessary condition in the model):** Clearing `≥80%` cleavage of a single intracellular target while keeping essential-proteome off-target survival `≥95%` at `37 °C` requires median **`43.13 kJ/mol`** (`5–95%: [41.52, 44.83]`), corresponding to **`24.1 bits`** (`5.6` strict subsites).
   - **Theorem 2 (Partial derivative):** In the specified model `∂ ln k_cat / ∂ ln K_S,off = 0` with the other parameters fixed. It gives no universal derivative along a joint change.
   - **Theorem 3 (Stationarity):** The scalar special case has an interior maximum only if its stationary point lies in the prescribed domain. The reported model comparison gives `14.5×`.
   - **Theorem 4 (β-strand extension gate):** The illustrative model gives a median bound of `≤ 10.3 kJ/mol` (`[5.6, 14.7]`) for `80%` 24-hour cleavage at `100 nM` intracellular enzyme. The inverse requires a feasible input.
   - **Theorem 5 (Epistasis regret bound):** The best additive approximation has MSE equal to the interaction variance when both conditional means are constant under the evaluation law. The uniform centered tests satisfy this condition (`0/500` numeric violations).
   - **Theorem 6 (FutureHouse `≥17/20` binomial gate):** With a fixed common probability and independent trials, the 50% and 90% pass thresholds are approximately **`0.81945002`** and **`0.90978654`** respectively.

2. **14-PDB active-site invariants & zero-refit audit of 19 prospective zero-shot TEV designs (`[OBSERVED DATA]`):**
   - Across `14` UniProt-audited crystal complexes (`1.20–3.08 Å`, separating `C->A`/`H->A` active-site traps from catalytically active states), **`34/47` (`72.3%`)** of bound `P4–P1` backbone positions occupy the extended β-sheet basin (`φ ∈ [-170°, -55°]`, `ψ ∈ [85°, 180°]`).
   - Structural observations related to Theorem 3. in `1LVB`, the `P6–P1` half contributes **`α_N = 0.824`** of all `4.5 Å` substrate contacts; in cleaved active product complex `1LVM`, the retained N-terminal fragment keeps **`75.3%`** of intact contacts.
   - On `19` prospectively tested zero-shot TEV designs (`Table-S8`, `0` unresolved sites on `1LVB`), success declines monotonically with proximity to the catalytic triad / oxyanion-hole strand (`T146–C151`): distal **`P6` (`mean 7.34 Å`) = `6/9` (`66.7%`)**, intermediate **`P2` (`3.56 Å`) = `3/7` (`42.9%`)**, and oxyanion-strand **`P3` (`1.53 Å`) = `0/3` (`0.0%`)**. Zero-parameter `d_min_oxyanion` alone reaches **ROC-AUC `0.744`** versus `PGCN` **`0.878`**.

3. **Out-of-genotype zero-refit epistasis holdouts (`44,673` unique measurements, `[OBSERVED DATA]`):**
   - **HCV NS3/4A (`39,248` clean rows; `2` conflicting pairs removed):** Trained strictly on `WT + A171T + D183A` and tested zero-refit on the unseen triple mutant `R170K_A171T_D183A` (`n = 6,838`): `M0_WT_PWM` **`0.930`**, `M1_Additive_MutPWM` **`0.945`**, `M2_Linear_3DContact` **`0.970`** (beating `200×` permuted-3D null 95th pct `0.968`, **`p = 0.010`**), and pairwise Potts + 3D `M2_SubPotts_3DContact` **`0.975`**. Non-additive residual variance accounts for **`64.0%`** of triple-mutant shift variance.
   - **TEV (`5,425` rows, `10` genotypes):** Across the variable `P6–P1'` core (removing focused `T...GT` library-rate saturation), 20-mutation PACE reprogramming drops Shannon IC from **`15.73` bits (`WT`)** to **`13.34` bits (`L2F`)**, expanding effective sequence volume **`5.25×`**. In strict Leave-One-Genotype-Out (LOGO), 3D pocket features improve `L2F` (`n = 3,139`) zero-refit AUC by **`+0.124`** over sequence-only (`0.708` vs `0.584`), while average LOGO stays comparable (`0.683` vs `0.681`).

4. **Human proteome off-target scan (`20,429` Swiss-Prot proteins, `[OBSERVED DATA]`) & 20-target blueprint (`[EXPLORATORY SIMULATION]`):**
   - Low-complexity acidic repeats inflate real human `Enteropeptidase (DDDDK)` hits **`3.06×`** (`10` vs `3.3` i.i.d.; `10/10` in accessible loops) and `Caspase-3 (DEVD[GS])` **`1.56×`** (`25` vs `16.0`; `2` in essential accessible loops), while `HRV 3C (LEVLFQGP)` has **`0` hits** and `TEV WT (ENLYFQ[GS])` has **`1` hit** (`0` essential).
   - Over `4,000` sampled human proteins (`2,191,843` 7-mers), `TEV L2F` exceeds `TEV WT` in strong proteome-background-enriched hits (`≥7 nats`, `>1,097×` bg) by **`1.46×`**.
   - Accessible, locally unique 6-mer target coverage: **`K = 1` (`Q|[GSA]`) = `81.0%`** versus **`K = 8` orthogonal `P1` basis library = `99.3%`**.
   - Simulated batch counts and pass frequencies in 1,000 trials:
     - **Strategy A (`Single-Scaffold Full-Cleft Zero-Shot`):** median `1/20` (`[0, 3]`), `P(≥17/20) = 0.0%`.
     - **Strategy B (`Oxyanion-Shielded K=1 Q|[GSA]`):** median `6/20` (`[2, 10]`), `P(≥17/20) = 0.0%`.
     - **Strategy C (`Pre-Indexed K=8 Basis + Distal Exosite`):** median `13/20` (`[8, 18]`), `P(≥12/20) = 71.2%`, **`P(≥17/20) = 16.5%`**. Exact integration of the batch mixture gives 16.5484%. A median does not determine the mean or a fixed-probability threshold.

---

## 3. Canonical Human Proteome Off-Target Summary (`20,429` Proteins)

| Motif | Real Hits | i.i.d. Exp. | Inflation | Accessible Loops | Essential Accessible |
| :--- | ---: | ---: | ---: | ---: | ---: |
| `TEV WT (ENLYFQ|GS)` | `1` | `0.0` | `50.61×` | `1` | `0` |
| `TEV Relaxed (E.LYFQ|GSA)` | `1` | `0.8` | `1.23×` | `1` | `0` |
| `HRV 3C (LEVLFQ|GP)` | `0` | `0.0` | `0.00×` | `0` | `0` |
| `Enteropeptidase (DDDDK)` | `10` | `3.3` | `3.06×` | `10` | `0` |
| `Factor Xa (I[ED]GR)` | `138` | `215.7` | `0.64×` | `104` | `8` |
| `Thrombin (LVPR|GS)` | `1` | `1.3` | `0.76×` | `1` | `0` |
| `Caspase-3 (DEVD|GS)` | `25` | `16.0` | `1.56×` | `21` | `2` |
| `Sortase A (LP.TG)` | `194` | `251.9` | `0.77×` | `173` | `12` |

## 4. 14-PDB Active-Site Audit Summary

| PDB | Family | Trap / State | Nuc–C(P1) Å | θ_BD deg | Oxyanion Å | β-Basin | UniProt ID % |
| :--- | :--- | :--- | ---: | ---: | ---: | :---: | ---: |
| `1LVB` | Viral Cys (TEV) | `C151A` | `3.31` | `97.1` | `2.88` | `3/4` | `99.5%` |
| `1LVM` | Viral Cys (TEV) | `none (active C151, product)` | `3.49` | `74.6` | `4.64` | `3/3` | `96.1%` |
| `9N7Y` | Viral Cys (BioSAS-TEVp) | `C151A` | `3.20` | `67.5` | `4.13` | `3/3` | `100.0%` |
| `3RC4` | Viral Ser (HCV NS3/4A) | `none (product TRIF)` | `2.98` | `99.8` | `3.06` | `2/3` | `83.4%` |
| `3RC5` | Viral Ser (HCV NS3/4A) | `none (product MAVS)` | `2.90` | `58.4` | `4.57` | `3/3` | `83.8%` |
| `7N89` | Viral Cys (SARS-CoV-2 Mpro) | `C145A` | `3.41` | `87.5` | `2.90` | `3/4` | `99.7%` |
| `2Q6G` | Viral Cys (SARS-CoV Mpro) | `H41A` | `4.26` | `79.1` | `2.94` | `3/4` | `99.7%` |
| `1CSE` | Bacterial Ser (Subtilisin) | `none (inhibitor loop)` | `2.79` | `95.4` | `2.85` | `3/4` | `98.9%` |
| `1TO2` | Bacterial Ser (Subtilisin BPN') | `none (inhibitor loop)` | `2.67` | `93.5` | `2.85` | `3/4` | `100.0%` |
| `2PTC` | Mammalian Ser (Trypsin) | `none (BPTI loop)` | `2.67` | `94.0` | `2.78` | `1/4` | `74.5%` |
| `2H5I` | Human Cys (Caspase-3) | `covalent_aldehyde` | `1.82` | `110.5` | `3.29` | `3/3` | `100.0%` |
| `1F1J` | Human Cys (Caspase-7) | `covalent_aldehyde` | `1.80` | `114.6` | `3.02` | `3/3` | `61.3%` |
| `1T2W` | Bacterial Cys (Sortase A) | `C184A` | `3.60` | `126.8` | `-1.00` | `0/3` | `99.3%` |
| `1EKB` | Human Ser (Enteropeptidase) | `covalent_CMK` | `1.30` | `106.2` | `3.49` | `1/2` | `47.1%` |

## 5. Figures & Reproducibility

Run the independent arithmetic checks with `python3 paper/proofs/check.py`. The [new mathematical figure](paper/bounds-figure.pdf) compares the count laws, feasible region and additive error bounds. The report generator rebuilds the paper from the saved results and checks the certificates.

- [F1: Six Symbolic Bounds](figures/F1_symbolic_protease_specificity_and_sabatier_bounds.pdf) · [F2: 14-PDB Geometry & Table-S8](figures/F2_pdb14_active_site_geometry_and_zeroshot_cliff.pdf) · [F3: 44,673-Substrate Epistasis Holdouts](figures/F3_epistasis_holdouts_and_broadening_trap.pdf) · [F4: Human Proteome & Kinetics Frontier](figures/F4_human_proteome_offtarget_and_kinetics_frontier.pdf) · [F5: 20-Target Zero-Shot Blueprint](figures/F5_futurehouse20_zeroshot_architectural_blueprint.pdf)

```bash
bash run.sh
```
