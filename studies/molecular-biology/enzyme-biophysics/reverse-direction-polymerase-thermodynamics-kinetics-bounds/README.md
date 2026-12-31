# Reverse-Direction (3'→5') Polymerase Thermodynamics, Proofreading, and Active-Site Reprogrammability Bounds

**Author:** Pomirleanu Vlad-Andrei  
**Scope Note:** Theoretical modeling, symbolic mathematics, and public-data reanalysis. Nothing in this repository constitutes medical advice, clinical dosing guidance, or wet-lab construction verification.  
**Verification Note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

---

## Live Target Problem

FutureHouse / Edison Scientific Millennium Problem #11 (`https://millenniumproblems.bio`, verified live: `True`) requests reverse-direction (`3'→5'`) polymerases matching four `5'→3'` benchmark classes: `Taq DNAP`, `T7 RNA pol`, `M-MLV RT`, and `Phi 6 RDRP`.

---

## Main Findings by Epistemic Tier

### 1. Exact Symbolic Theorems (`[CONDITIONAL MATH]`)
Ten closed-form theorems in [src/module1_symbolic_theorems.py](src/module1_symbolic_theorems.py) passed `SymPy` symbolic verification with `all_symbolic_residuals_zero = true` across **5,000 random numerical draws** (`500` draws per theorem).

| Theorem | Symbolic Residual | Draws | Max Numerical Error |
|---|---:|---:|---:|
| Theorem 1 — Unreactivated Head-Growth Proofreading-Processivity Catastrophe | `0` | 500 | `2.70e-15` |
| Theorem 2 — Two-Step ATP Adenylylation Rescue Cycle | `0` | 500 | `5.40e-13` |
| Theorem 3 — Distributive Pause-Hydrolysis Theorem (q=0) | `0` | 500 | `4.16e-16` |
| Theorem 4 — Net Equilibrium Symmetry vs Kinetic Pyrophosphorolysis Sink | `0` | 500 | `9.95e-14` |
| Theorem 5 — Monomer-Activated 3'-NTP Tail-Growth & Bronsted/Cyclization Barriers | `0` | 500 | `1.11e-16` |
| Theorem 6 — Two-Metal-Ion Role-Swap Symmetry & Translocation Factor | `0` | 500 | `2.22e-16` |
| Theorem 7 — Sugar-Gate Steric Exclusion Bound (DNAP / RT) | `0` | 500 | `1.67e-16` |
| Theorem 8 — Radial Catalytic-Shell Mutational Tolerance Law | `0` | 500 | `8.88e-15` |
| Theorem 9 — Four-Class Millennium Problem #11 Joint Feasibility Polytope | `0` | 500 | `3.45e-16` |
| Theorem 10 — Library Sample Complexity & 3'-Block Artifact Exclusion | `0` | 500 | `3.33e-16` |

Key mathematical insight: **pure `3'→5'` head growth is not thermodynamically uphill** (Theorem 4: `K_eq(3'→5') == K_eq(5'→3')`). Instead, leaving an exposed `5'-PPP` terminus creates two kinetic failure modes absent from `3'-OH` tail growth:
- **Proofreading-processivity catastrophe (Theorem 1):** for any `exo+` enzyme (`q > 0`) lacking an external reactivation cycle, mean processivity is strictly capped at `(1 - η₀q)/(η₀q)` regardless of clamp affinity (`k_off → 0`).
- **Off-pathway pyrophosphorolysis and pause hydrolysis (Theorems 3–4):** even when `q = 0`, hydrolysis of the exposed `5'-PPP` drops the kinetic stall ratio below `K_eq` and yields exponential survival decay across pauses. Two-step ATP adenylylation rescue (Theorem 2, modeled on Thg1/TLP) lifts the ceiling at a bounded ATP cost `C_NTP = 1 + k_pyro/k_p + 2η₀q/(1 - η₀q)`.

![Thermodynamic and proofreading bounds](figures/fig1_thermodynamic_proofreading_processivity_bounds.png)

### 2. Live-Parsed Thg1/TLP Kinetics vs Four-Class `5'→3'` Benchmarks (`[OBSERVED DATA]`)
Four EuropePMC JATS XML datasets (`PMC11404450`, `PMC3985462`, `PMC3061083`, `PMC3701042`) were parsed live and combined with four-class benchmarks (12 total entries).

- **Termination-switch evidence (`PMC3985462`, `ScThg1`):** mean `k_ppr / k_add` equals **3.68** on mismatched ends versus **0.088** on Watson–Crick ends — a **42.0× switch** (one-sided Mann–Whitney `p = 0.067`, small `n = 4` vs `2` reported transparently).
- **Specificity discrimination (`PMC3061083`, `BtTLP`):** Watson–Crick `C73→G` (`5,500 M⁻¹s⁻¹`) vs mismatched `A73→G` (`108 M⁻¹s⁻¹`) yields a **50.9×** ratio.
- **Required fold improvements from the best natural `3'→5'` TLP (`0.082 nt/s`, `6 nt`, error `0.01`):**

| Target Class | Speed Gap | Processivity Gap | Fidelity Gap |
|---|---:|---:|---:|
| `DNAP` (`Taq_DNAP_5to3`) | 735× | 8× | 333× |
| `RNAP` (`T7_RNAP_5to3`) | 2449× | 500× | 200× |
| `RT` (`MMLV_RT_5to3`) | 367× | 250× | 333× |
| `RdRP` (`Phi6_RdRP_5to3`) | 1469× | 1000× | 100× |

- **Rival hypothesis evaluation:** Hypothesis H1 (proofreading-only catastrophe) applies strictly to `exo+` enzymes (`q > 0`); Hypothesis H2 (net thermodynamic uphill penalty) is challenged as a negative test by Theorem 4 and multi-nucleotide TLP extension in `PMC11404450`; Hypothesis H3 (kinetic `5'-PPP` hydrolysis + distributive death + translocation/clamp gap) is supported across both `exo+` and `exo−` regimes.

![Live Thg1/TLP kinetics vs four-class benchmarks](figures/fig2_thg1_tlp_vs_four_class_kinetics.png)

### 3. 16-PDB Two-Metal-Ion Active-Site and Sugar-Gate Audit (`[OBSERVED DATA]`)
Eight `3'→5'` Thg1/TLP structures (`3OTB`, `3WBZ`, `3WC0`, `5XOX`, `4KGK`, `4KGM`, `5AXL`, `5AXN`) and eight `5'→3'` four-class structures (`3KTQ`, `1T7P`, `3IAY`, `1S76`, `1RTD`, `4MH8`, `1HI0`, `6T0V`) were audited directly from RCSB coordinates with UniProt ID tracking and mutation/metal-trap flags.

- **Two-metal-ion role-swap invariance (Theorem 6 test):** `3'→5'` Thg1/TLP inter-metal distance `d(MeA–MeB)` averages **3.58 ± 0.62 Å** (`n = 8`) versus **3.52 ± 0.57 Å** (`n = 7`, `4MH8` is apo) in `5'→3'` polymerases — difference **`+0.06 Å`**, Mann–Whitney **`p = 0.867`**.
- **Automated hygiene flags:** engineered mutations flagged on `1RTD, 4MH8`; non-catalytic `Ca²⁺` trap flagged on `3IAY`.
- **Sugar-gate structural contrast:** natural TLPs keep `C2'` spacious (e.g., `5AXN` `GLU133` at `5.27 Å`), whereas `5'→3'` DNAPs and RTs pack steric gate residues within `2.99–3.14 Å` (`1RTD` `GLN151` `2.99 Å`, `3KTQ` `GLU615` `3.01 Å`, `1T7P` `GLU480` `3.14 Å`).

![16-PDB active-site and sugar-gate audit](figures/fig3_pdb16_twometal_roleswap_geometry.png)

### 4. Polymerase DMS Radial Tolerance Landscape (`[OBSERVED DATA]`)
Combined analysis of **`31,098` DMS rows** (`15,918` Flu A `PB1DMS` + `15,180` `PB2-DMS` control) aligned to `7NHX` chain `B` (**714/726 = 98.35%** exact wild-type identity).

| Radial Shell | Variants | Sites | Median Fitness | Viable (≥ −0.5) | Buried Fraction |
|---|---:|---:|---:|---:|---:|
| `inner_core_lt_8A` | 632 | 41 | -1.747 | 2.1% | 23.4% |
| `reprog_shell_8_to_15A` | 1,425 | 89 | -1.704 | 7.4% | 32.9% |
| `mid_scaffold_15_to_25A` | 3,667 | 228 | -1.590 | 10.4% | 17.4% |
| `peripheral_gt_25A` | 5,833 | 368 | -1.493 | 14.0% | 9.1% |

- Site-level radial Spearman **`ρ = +0.1653`** (`p = 7.54e-06`, `n = 726`).
- **Burial-residualized Spearman** **`ρ = +0.1209`** (`p = 1.0943e-03`), exceeding the `200×` permuted-coordinate 3D null (`p95 = 0.0569`, empirical **`p = 0.0050`**).
- 5-fold cross-validated `R²` increases monotonically from `M0` hydrophobicity (`0.0180`) to `M1` `+burial` (`0.0271`) to `M2` `+r_min` (`0.0359`).
- Notably, the `8–15 Å` reprogramming shell shows **3.6× higher viability** than the `< 8 Å` core despite being *more* buried (`32.9%` vs `23.4%`), supporting Theorem 8 design targeting outside the rigid catalytic core.

![Polymerase DMS radial tolerance](figures/fig4_polymerase_dms_radial_reprogrammability.png)

### 5. Four-Class Engineering Blueprint (`[EXPLORATORY SIMULATION]`)
A `2,000`-draw Monte Carlo feasibility ensemble compares three candidate architectures across all four Millennium Problem #11 targets under parameter uncertainty (not wet-lab yield guarantees):

| Target Class | Arch A (Native TLP) | Arch B (`3'-NTP` Tail) | Arch C (Engineered TLP + Clamp + Rescue) |
|---|---:|---:|---:|
| `3'->5' DNAP (Taq)` | 0.0% | 0.0% | **63.1%** |
| `3'->5' RNAP (T7)` | 0.0% | 0.0% | **13.1%** |
| `3'->5' RT (M-MLV)` | 0.0% | 0.0% | **62.6%** |
| `3'->5' RdRP (Phi6)` | 0.0% | 0.0% | **68.0%** |

**Theorem 7 minimum steric sugar-gate burden (37 °C):**

| Environment | Max rNTP Error | Minimum `ΔΔG_steric` |
|---|---:|---:|
| Pure dNTP in vitro (1:1) | `1e-02` | 11.85 kJ/mol |
| Pure dNTP in vitro (1:1) | `1e-03` | 17.81 kJ/mol |
| Pure dNTP in vitro (1:1) | `1e-04` | 23.75 kJ/mol |
| Typical cytosol (100:1 rNTP:dNTP) | `1e-02` | 23.73 kJ/mol |
| Typical cytosol (100:1 rNTP:dNTP) | `1e-03` | 29.69 kJ/mol |
| Typical cytosol (100:1 rNTP:dNTP) | `1e-04` | 35.63 kJ/mol |

**Theorem 10 screening complexity (all four classes simultaneously):**

| Per-Variant Hit Rate `p_hit` | `M_min` (90% Confidence) | `M_min` (95% Confidence) |
|---|---:|---:|
| `1e-02` | 364 | 435 |
| `1e-03` | 3,648 | 4,361 |
| `1e-04` | 36,497 | 43,627 |
| `1e-05` | 364,979 | 436,288 |
| `1e-06` | 3,649,802 | 4,362,893 |

![Four-class blueprint and controls](figures/fig5_millennium11_four_class_blueprint.png)

---

## Key Open Empirical Limits
- Zero new wet-lab enzymes were expressed or assayed; joint pass rates under Architecture C represent exploratory simulation bounds conditioned on achieving clamp and rescue rates in protein engineering.
- Public `ScThg1` termination-switch data (`PMC3985462`) include small sample sizes (`n = 4` mismatched vs `n = 2` Watson–Crick), giving a large effect size (`42.0×`) with modest non-parametric significance (`p = 0.067`).
- Monomer-activated `3'-rNTP` tail growth avoids `5'-PPP` hydrolysis conceptually (Theorem 5) but faces RNA `2',3'-`cyclization and lower nucleophilicity relative to `5'-NTP` chemistry.

---

## Reproducibility and Files

```bash
bash run.sh
```

- Manuscript: [paper/reverse_direction_polymerase_bounds.pdf](paper/reverse_direction_polymerase_bounds.pdf) ([LaTeX source](paper/reverse_direction_polymerase_bounds.tex))
- Interactive offline explorer: [interactive/explorer.html](interactive/explorer.html) (zero external requests)
- Protocol & design choices: [PROTOCOL.md](PROTOCOL.md) · [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md)
- Audit gate & tests: [audit/independent_verify.py](audit/independent_verify.py) · [tests/test_study.py](tests/test_study.py)
- Machine-readable outputs: `results/module1_symbolic_theorems.json` through `results/module5_four_class_design_blueprint.json`
