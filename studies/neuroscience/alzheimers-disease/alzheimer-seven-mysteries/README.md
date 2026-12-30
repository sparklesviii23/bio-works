# The Seven Grand Mysteries of Alzheimer's Disease

**Theoretical Proofs, Disproofs, Real Human Data Validation, and Unified Lifespan Synthesis**

[Open Offline Interactive Lab](interactive/seven_mysteries_lab.html) · [Paper (PDF)](paper/alzheimer_seven_mysteries.pdf) · [Plain-English Scorecard](paper/PLAIN_ENGLISH_SCORECARD.md) · [Technical Manuscript](paper/TECHNICAL_MANUSCRIPT.md)

Attacks the seven biggest field-wide unresolved questions in Alzheimer's disease using conservation-law dynamical models, explicit impossibility/disproof tests, and direct checks against real human datasets (`DLBS N=464`, `ENIGMA HCP 68×68 connectome`, `Mayo Clinic N=248 autopsies`, and pooled Phase 3 trial records).

## Highlights

- **1. 15–20 Year Trigger:** Saddle-node clearance cliff yields $T_{\mathrm{ghost}}\propto (V_c-V)^{-1/2}$ (fit `−0.501`, `16.6-yr` delay); disproves mild isolated infection pulses in healthy brains; matches real DLBS **`23.7×`** amyloid variance surge (`65+` vs `<55`, `p < 10⁻¹⁰`).
- **2. `APOE4` Kill Switch & `APOE2` Shield:** Disproves all 1-arm (`0/4`), 2-arm (`0/6`), 3-arm (`0/4`), and symmetric 4-arm linear models; requires a **stage-switching 4-arm mechanism + nonlinear `ε2/ε2` protective shield** (pooled Phase 3 ARIA-E jumps **`3.67×`** by `ε4` dose).
- **3. Selective Vulnerability:** Hubness vs inverse-myelin gradients oppose (`ρ = −0.538`); unified tau law predicts real 68-region DLBS W3 tau (`ρ = +0.587`, excess `+0.401`); real amyloid vs tau excess is orthogonal (`ρ = +0.155`).
- **4. Tau Spread & PART → AD:** Spectral radius crosses 1 at $A^*\approx 0.29$ (PART `0.001` vs AD `0.448`); real Mayo autopsies confirm **`18.1×`** jump (`3.8%` vs `68.8%` Braak ≥ 5).
- **5. Resilient Brains Shield:** Disproves pure baseline reserve (`APOE3ch` needs `+7.84 SD`); requires **`σ ≥ 73.7%`** (`APOE3ch`) and **`≥ 69.7%`** (`RELN-COLBOS`). Real DLBS 3-wave data shows **`44/145` (`30.3%`)** of Wave-2 "stable" adults declined by Wave 3.
- **6. Co-Pathologies:** Dual ceiling caps symptomatic 100%-effective anti-amyloid monotherapy (`D = 1 yr`) at **`31.1%`** (`38.0%` w/ 25% cross-seeding); CLARITY AD's un-slowed `72.9%` splits into **`45.5%` tau lag + `27.4%` non-AD co-pathologies**.
- **7. Sleep, BBB & Myelin Wildcards:** Disproves "abnormal first ⇒ cause" (pure bystander leads amyloid by **`+11.2 yr`**); 10-yr post-clearance drops separate C1 (`0%`), C2 (`38.4%`), C3 (`68.5%`). Real Aβ− DLBS adults show steep age-related WMH rise (`ρ = +0.604`) and cortical WM drop (`ρ = −0.407`).

## Reproduce

```sh
./run.sh
```

Reads sibling `../amyloid-paradox-identifiability/` data read-only, rebuilds all JSON results, 8 vector SVG/PDF figures, offline HTML lab, Markdown reports, runs `pytest` (`8/8`), and executes `audit/independent_verify.py`. Total footprint: ~2.4 MB.
