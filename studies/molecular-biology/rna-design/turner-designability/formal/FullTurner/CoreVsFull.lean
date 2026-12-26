/-
The core model of phase 1 against the Full Turner 2004 model.

* `phase1_survive`: the hairpin, bulge, internal-loop and Y-junction designs of phase 1 are unique optima in the full model, with gap 230
  (322 in the core model) and probability at least 97.4, 96.7, 97.1 and 94.1 percent.  Five adjacent hairpins survive with gap 100.
* `word_separation13`, `word_separation21`: words whose core gap is the largest that any word can have, and whose target is not even an
  optimum in the full model.
* `target_separation`: the two sets of designable targets are incomparable.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.BoltzmannDesigns
import FullTurner.CertsAudit
import FullTurner.CertsCore
import FullTurner.Impossibility
import FullTurner.McCaskillLowerSound
import Turner.Designs
namespace FullTurner
open Turner (Base SS dots stem)
set_option maxRecDepth 100000

/-! ## The designs of phase 1 in the full model -/

theorem phase1_hairpin16 : CertifiedDesign Turner.hairpin16_word Turner.hairpin16 (ss! ".(((((....))))).") (-880) 230 974 1000 :=
  certified Certs.phase1_hairpin16_dp Certs.phase1_hairpin16_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem phase1_bulge21 : CertifiedDesign Turner.bulge21_word Turner.bulge21 (ss! ".(((.((((....))))))).") (-1290) 230 967 1000 :=
  certified Certs.phase1_bulge21_dp Certs.phase1_bulge21_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem phase1_internal24 : CertifiedDesign Turner.internal24_word Turner.internal24 (ss! ".(((..((((....))))..))).") (-1190) 230 971 1000 :=
  certified Certs.phase1_internal24_dp Certs.phase1_internal24_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

private theorem junction41_unique : uniqueCheck (full Turner.junction41_word) Turner.junction41_word.length Turner.junction41 230
    Certs.phase1_junction41_dp = true := by decide +kernel

private theorem junction41_prob : probCheck (full Turner.junction41_word) Turner.junction41_word.length Turner.junction41 941 1000
    Certs.phase1_junction41_mc = true := by decide +kernel

theorem phase1_junction41 : CertifiedDesign Turner.junction41_word Turner.junction41
    (ss! ".((((.(((((....))))).(((((....))))).)))).") (-2360) 230 941 1000 :=
  certified Certs.phase1_junction41_dp Certs.phase1_junction41_mc (by decide +kernel) junction41_unique junction41_prob

/-- Five adjacent hairpins: the gap drops from 326 to exactly 100. -/
theorem phase1_five55 : UniqueMFE Turner.five55_word Turner.five55 100 ∧ ¬ UniqueMFE Turner.five55_word Turner.five55 101 := by
  have h : uniqueCheck (full Turner.five55_word) Turner.five55_word.length Turner.five55 100 Certs.phase1_five55_dp = true := by decide +kernel
  refine ⟨unique_of_check h, fun h => ?_⟩
  have hS : Compat Turner.five55_word (ss! "((((...))))(((....))).((((...))))((((...))))((((...))))") ∧
      ss! "((((...))))(((....))).((((...))))((((...))))((((...))))" ≠ Turner.five55 ∧
      energy Turner.five55_word (ss! "((((...))))(((....))).((((...))))((((...))))((((...))))") = energy Turner.five55_word Turner.five55 + 100 := by
    decide +kernel
  have h1 := h.2.2 _ hS.1 hS.2.1
  have h2 := hS.2.2
  simp only [energy] at h2
  omega

/-- **Audit of phase 1**: which gaps and probabilities remain. -/
theorem phase1_survive :
    CertifiedDesign Turner.hairpin16_word Turner.hairpin16 (ss! ".(((((....))))).") (-880) 230 974 1000 ∧
    CertifiedDesign Turner.bulge21_word Turner.bulge21 (ss! ".(((.((((....))))))).") (-1290) 230 967 1000 ∧
    CertifiedDesign Turner.internal24_word Turner.internal24 (ss! ".(((..((((....))))..))).") (-1190) 230 971 1000 ∧
    CertifiedDesign Turner.junction41_word Turner.junction41 (ss! ".((((.(((((....))))).(((((....))))).)))).") (-2360) 230 941 1000 ∧
    UniqueMFE Turner.five55_word Turner.five55 100 :=
  ⟨phase1_hairpin16, phase1_bulge21, phase1_internal24, phase1_junction41, phase1_five55.1⟩

/-! ## Words that separate the models -/

/-- A better structure excludes unique optimality for every gap. -/
theorem not_unique_of_rival {w : List Base} {T S : SS} (h : Compat w S ∧ energy w S < energy w T) (g : Int) : ¬ UniqueMFE w T g := by
  intro hu
  have hne : S ≠ T := by rintro rfl; exact absurd h.2 (by omega)
  have h1 := hu.2.2 S h.1 hne
  have h2 := hu.1
  have h3 := h.2
  simp only [energy] at h3
  omega

/-- **Word separation, 13 nt.**  `GCGGCAACGCUGC` folds into `(((((...)))))` with core gap 342, the largest gap that any word can have for this target.
In the full model the target is not optimal: the triloop `C(AAC)G` has a special penalty, and `(((....)))...` is better by 40. -/
theorem word_separation13 :
    Turner.UniqueMFE (rna! "GCGGCAACGCUGC") (ss! "(((((...)))))") 342 ∧
    (∀ w, ¬ Turner.UniqueMFE w (ss! "(((((...)))))") 343) ∧
    (∀ g, ¬ UniqueMFE (rna! "GCGGCAACGCUGC") (ss! "(((((...)))))") g) ∧
    Compat (rna! "GCGGCAACGCUGC") (ss! "(((....)))...") ∧
    energy (rna! "GCGGCAACGCUGC") (ss! "(((....)))...") = -390 ∧ energy (rna! "GCGGCAACGCUGC") (ss! "(((((...)))))") = -350 := by
  refine ⟨Turner.unique_of_check (c := Certs.core13_dp) (by decide +kernel), fun w h => ?_,
    not_unique_of_rival (S := ss! "(((....)))...") (by decide +kernel), by decide +kernel, by decide +kernel, by decide +kernel⟩
  have := Turner.gap_ceiling .nil .nil (stem 3 (dots 3)) (w := w) (g := 343) h
  omega

/-- **Word separation, 21 nt.**  For the bulge target of phase 1 the word `GGGGUGGGCAACGGCUCCUCC` has the optimal core gap 322, like the design of
phase 1.  In the full model the tetraloop `C(AACG)G` is penalized; the target loses 100 to a rival and has probability below 17 percent. -/
theorem word_separation21 :
    Turner.UniqueMFE (rna! "GGGGUGGGCAACGGCUCCUCC") Turner.bulge21 322 ∧ (∀ w, ¬ Turner.UniqueMFE w Turner.bulge21 323) ∧
    (∀ g, ¬ UniqueMFE (rna! "GGGGUGGGCAACGGCUCCUCC") Turner.bulge21 g) ∧ P Turner.bulge21 (rna! "GGGGUGGGCAACGGCUCCUCC") ≤ 17 / 100 := by
  refine ⟨Turner.unique_of_check (c := Certs.core21_dp) (by decide +kernel), Turner.bulge21_gap_optimal,
    not_unique_of_rival (S := ss! "(((((.(....).)))))...") (by decide +kernel), ?_⟩
  have := prob_le_of_rivals (L := full (rna! "GGGGUGGGCAACGGCUCCUCC")) (n := (rna! "GGGGUGGGCAACGGCUCCUCC").length) (T := Turner.bulge21) (p := 17) (q := 100)
    (Rs := [ss! "((((.((((....))))))))", ss! "(((((.(....).)))))..."]) (by decide +kernel)
  exact_mod_cast this

/-! ## Targets that separate the models -/

/-- Two stacked pairs around a tetraloop. -/
def short8 : SS := ss! "((....))"

/-- The special tetraloop `C(CUCG)G` makes a hairpin with two pairs stable; in the core model no hairpin with two pairs has a design. -/
theorem short8_separation : UniqueMFE (rna! "GCCUCGGC") short8 90 ∧ ¬ Turner.TurnerDesignable short8 :=
  ⟨unique_of_check (c := Certs.short8_dp) (by decide +kernel), Turner.short_hairpin_undesignable .nil .nil 4 2 (Or.inr rfl)⟩

/-- Two pairs, a bulge of two sites on the 3' side, and a triloop hairpin. -/
def bulge15 : SS := ss! "(((((...)))..))"

theorem bulge15_separation : Turner.UniqueMFE (rna! "GCCGCAAAGCGAAGC") bulge15 62 ∧ ¬ Designable bulge15 :=
  ⟨Turner.unique_of_check (c := Certs.core15_dp) (by decide +kernel), blunt_bulge_undesignable_mirror (stem 2 (dots 3)) 2 (by omega)⟩

/-- The other two targets with 15 sites that only the core model designs. -/
theorem coreOnly15_undesignable : ¬ Designable (ss! "((.(((...)).)))") ∧ ¬ Designable (ss! "(((.((...))).))") :=
  ⟨Trees.coreOnly15a, Trees.coreOnly15b⟩

/-- **The two models are incomparable on targets**: `((....))` has a design only in the full model, `(((((...)))..))` only in the core model. -/
theorem target_separation :
    (Designable short8 ∧ ¬ Turner.TurnerDesignable short8) ∧ (Turner.TurnerDesignable bulge15 ∧ ¬ Designable bulge15) :=
  ⟨⟨⟨_, _, short8_separation.1⟩, short8_separation.2⟩, ⟨_, _, bulge15_separation.1⟩, bulge15_separation.2⟩

end FullTurner
