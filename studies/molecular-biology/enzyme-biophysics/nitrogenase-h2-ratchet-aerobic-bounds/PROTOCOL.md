# Pre-Specified Analytical & Empirical Protocol

**Author:** Pomirleanu Vlad-Andrei  
**Study:** Nitrogenase Obligate $\text{H}_2$-Evolution Ratchet, Mo/V/Fe Isozyme Stoichiometry & Aerobic $\text{O}_2$-Protection Impossibility Bounds (FutureHouse Millennium Problem #12)

> Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

---

## 1. Mathematical Formalization Gate (`[CONDITIONAL MATH]`)

1. **Pure Core `Lean 4.36.0` Verification ([formal/NitrogenaseRatchetBounds.lean](formal/NitrogenaseRatchetBounds.lean)):**
   - Toolchain pinned via [formal/lean-toolchain](formal/lean-toolchain) to `leanprover/lean4:v4.36.0`.
   - Zero `Mathlib` or external package dependencies; zero `sorry`, `admit`, `native_decide`, or custom `axiom` declarations; zero compiler warnings.
   - Eight rational bounds formalized from explicit conservation laws:
     - *Theorem 1:* 9-node Thorneley–Lowe stationary flux balance ($E_0 \dots E_7$, $E_4(\text{N}_2\cdot 2\text{H})$) yielding $J_{\text{H}_2}/J_{\text{N}_2} = (1+a)(1+b)(1+c)$ and microscopic 8-step electron sum $J_e = 6 J_{\text{N}_2} + 2 J_{\text{H}_2} \implies \text{MgATP}/\text{N}_2 = 12 + 4(1+a)(1+b)(1+c)$.
     - *Theorem 2:* Hyperbaric $p_{\text{N}_2}$ monotonicity of $c(p_{\text{N}_2})$ and strict pre-$E_4$ floor $J_{\text{H}_2}/J_{\text{N}_2} \ge (1+a)(1+b) > 1$ whenever $a>0$ or $b>0$.
     - *Theorem 3:* Multilinear expansion $(1+a)(1+b)(1+c)-1 = (a+b+c) + (ab+ac+bc+abc) > a+b+c$ whenever at least two leak ratios are positive.
     - *Theorem 4:* Strict $p_{\text{H}_2}$ competitive elevation of $c(p_{\text{H}_2})$, $E_2$-intercepted $\text{C}_2\text{H}_2$ invariance, and $\text{N}_2$-gated $2:1$ `HD` stoichiometry.
     - *Theorem 5:* Constant-charge reductive-elimination thermodynamic trigger ($\gamma_{\text{HH}} K_{\text{direct}} > 1 \iff \gamma_{\text{HH}} > 1/K_{\text{direct}}$).
     - *Theorem 6:* Conductance-$G$-invariant passive-membrane lower bound $V_{\text{resp}} \ge \kappa \frac{O_{\text{ext}}-O_{\text{crit}}}{N_{\text{ext}}} J_{\text{fix}}$ and $V_{\text{resp}}=0 \implies O_{\text{in}} > O_{\text{crit}}$.
     - *Theorem 7:* Uncoupled electron-overload threshold versus ATP-coupled respiratory self-powering ($V_{\text{resp}}/J_{\text{fix}} \ge (6+2r_{\text{H}_2})/\text{PO}_{\text{scav}}$).
     - *Theorem 8:* `FeSII` steady-state resynthesis ceiling $< k_{\text{cat}}k_{\text{syn}}/(k_{\text{ox}}O_{\text{burst}})$ and transient burst-recovery bifurcation $1 < k_{\text{ox}}O_{\text{burst}}T_{\text{rec}}$.
     - *Theorem 9:* General $m$-stage sequential metallocofactor biogenesis weakest-link bound $Y_{\text{tot}}(O_{\text{in}}) = \prod_i \frac{k_{\text{mat},i}}{k_{\text{mat},i}+k_{\text{ox},i}O_{\text{in}}} \le \min_i Y_i$ plus strict yield dominance across all $O_{\text{in}}>0$ from compact archaeal `NifB` replacement ($k_{\text{ox,arch}} < k_{\text{ox,meso}}$) and `NifEN`-bypass compression ($3 \to 2$ stages).
     - *Theorem 10:* Exact joint $(O_{\text{in}}, J_{\text{FeS}})$ mitochondrial `[Fe-S]` precursor supply and `NifB` radical-SAM matrix $\text{O}_2$ ceiling required to maintain steady-state `holo-NifDK` above target agronomic fixation flux $J_{\text{fix,req}}$.
2. **Computer-Algebra & Monte Carlo Verification ([src/module1_symbolic_theorems.py](src/module1_symbolic_theorems.py)):**
   - Extend the ten rational theorems with full $9\times 9$ symbolic CTMC nullspace inversion, 3D spherical radial reaction-diffusion boundary-value solutions (`T7`), and Dutton–Moser–Marcus tunneling attenuation (`T10`), requiring `all_symbolic_residuals_zero = true` and `0 / 6,000` random-draw violations.

---

## 2. Empirical Data-Hygiene & Null-Control Protocol (`[OBSERVED DATA]`)

1. **EuropePMC JATS XML & Core Benchmark Extraction ([src/module2_isozyme_kinetics_stoichiometry.py](src/module2_isozyme_kinetics_stoichiometry.py)):**
   - Cache all raw JATS XMLs and EuropePMC REST responses in `.cache_data/epmc/` with SHA-256 checksums.
   - Separate clean low-vanadium `FeFe` preparations (`< 0.2 mol V / mol protein`, `n = 5` in `PMC9310841`) from V-misincorporated `+5 μM V` controls (`DJ2241+V`, `DJ2290+V`).
   - Test Theorem 1 & 2 predictions with zero refitted kinetic parameters by combining hyperbaric floors (`PMID:6585956`, `8424785`) directly with independent $E_4$ $k_{\text{re}}/k_{\text{HP}}$ ratios (`PMID:30183278`).
2. **16-Structure RCSB PDB Coordinate & Sequence Hygiene ([src/module3_pdb_audit.py](src/module3_pdb_audit.py)):**
   - Cache all 16 mmCIF files and 19 referenced canonical UniProt FASTAs in `.cache_data/pdb/` with SHA-256 checksums.
   - Deduplicate alternate conformers by retaining the highest-occupancy atom record per `(label_asym_id, label_comp_id, auth_seq_id, label_atom_id)` tuple (preventing missed `label_alt_id = B` full-occupancy clusters in cryo-EM entry `8RHP`).
   - Explicitly annotate nucleotide/mutant traps (`ADP·AlF4-` in `1N2C`, `ADP·AlF3` in `8OIE`, `MgAMPPCP` in `4WZB`, `Leu127Δ` in `1G21`, historical `NX` nitride label in `1M1N`, pre-2002 unmodeled interstitial atom in `1QGU/1N2C/1G21`).
3. **15,105-Protein UniProt Superfamily & Ontology Hygiene ([src/module4_uniprot_diazotroph_atlas.py](src/module4_uniprot_diazotroph_atlas.py)):**
   - Filter non-diazotrophic `PF00148` dark-operative protochlorophyllide, chlorophyllide, and $\text{F}_{430}$ reductases (`IPR005969`, `IPR005970`, `IPR013580`, `IPR010244`, `IPR010245`, `IPR005979`) and `NifEN` assembly scaffolds (`IPR005973`, `IPR005975`, `IPR049939`) prior to diazotroph species aggregation.
   - Pair exact Fisher tests with `10,000`-iteration label-permutation null controls.
4. **Radical-SAM `NifB` 3D SASA, Scaffold Genomics & Mitochondrial Screen Protocol ([src/module5_nifb_maturation_mitochondrial_rescue.py](src/module5_nifb_maturation_mitochondrial_rescue.py)):**
   - Compute exact 256-ray Fibonacci-sphere Shrake–Rupley `1.40 Å` water/$\text{O}_2$-probe SASA across `NifB` crystal structures (`7JMB`, `7BI7`, `6Y1X`), mature `NifDK` (`3U7Q`), unprotected `NifH` (`2AFH`), and `FeSII`-locked `NifH` (`8RHP`), excluding crystallographic buffer ions and solvent molecules.
   - Audit `1,560` UniProt `NifB` entries (`IPR005980` / `gene:nifB`, filtering `<220 aa` fragments) alongside `4,280` `NifEN` scaffolds (`5,840` total biogenesis entries) and live-parsed EuropePMC eukaryotic mitochondrial screen XMLs (`PMC4855529`, `PMC5601070`, `PMC6911178`, `PMC9239050`, `PMC9486962`, `PMC11573651`).
5. **Automated Pre-Push Verification ([audit/independent_verify.py](audit/independent_verify.py)):**
   - Re-run `Lean 4.36.0`, validate finite JSONs, verify links, confirm zero external URLs in [interactive/explorer.html](interactive/explorer.html), check epistemic prose compliance, and enforce `< 30 MB` repository size.
