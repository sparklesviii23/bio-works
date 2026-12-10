/-
Theorems M1 and M2: unmodified versus modified designability.

* `m1_global_m1Psi`: (a) a word with a certified unique optimum (P ≥ 95.83 %) whose global substitution U ↦ m1Ψ breaks the
  target: another structure becomes the unique optimum (P ≥ 96.28 %), with the old target as its best rival; (b) a word whose
  unique optimum with U is the open chain (P ≥ 95.85 %), while global U ↦ m1Ψ makes a hairpin of six pairs the unique
  optimum (P ≥ 97.81 %).  Both directions hold with probability at least 95 % on both sides.
* `m2_inosine_switch`: a single A ↦ I at site 2 switches the unique optimum between two incompatible structures, each with
  P ≥ 96 % in its own word.
* `m2_m6A_switch`: a single A ↦ m6A switch with unique optima and certified P ≥ 79.37 % on both sides.
  (One m6A site changes the energy difference of two structures by at most 3.70 kcal/mol, by the exact ranges of its
  corrections per loop (MODIFIED_KNOTS_NONCANON_RESULTS.md); a switch with 95 % on both sides needs at least
  2 RT ln 19 ≈ 3.63 kcal/mol, so this accounting does not exclude it, but no search found one.)
Author: Pomirleanu Vlad-Andrei
-/
import Modified.CertsDesigns
namespace Modified
open Turner (Base SS)
set_option maxRecDepth 100000

/-! ## M1: global substitution U ↦ m1Ψ -/

def m1aWord : List MBase := mrna! "CGUGUCAGUAGAUAUGGUGCUAAG"
def m1aTarget : SS := ss! "((((((....))))))........"
def m1aRival : SS := ss! ".((((((.......))))))...."
def m1bWord : List MBase := mrna! "UGGUGUGUUUUUGUGUCU"
def m1bTarget : SS := ss! ".((((((....))))))."
def m1bOpen : SS := ss! ".................."

theorem m1a_subst : subst .U .M m1aWord = mrna! "CGMGMCAGMAGAMAMGGMGCMAAG" := by decide
theorem m1b_subst : subst .U .M m1bWord = mrna! "MGGMGMGMMMMMGMGMCM" := by decide

theorem m1a_unmodified : m1aWord = unmodified (rna! "CGUGUCAGUAGAUAUGGUGCUAAG") := by decide
theorem m1b_unmodified : m1bWord = unmodified (rna! "UGGUGUGUUUUUGUGUCU") := by decide

/-- (a) with U: the target is the unique optimum, `E = −4.80` kcal/mol, gap 2.40 kcal/mol, `P ≥ 95.83 %`. -/
theorem m1a_U : CertifiedMod m1aWord m1aTarget (ss! ".(((((....))))).........") (-480) 240 9583 10000 :=
  certifiedMod Certs.m1a_U_dp Certs.m1a_U_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- (a) after U ↦ m1Ψ: a different structure is the unique optimum (`E = −7.05` kcal/mol, gap 2.45 kcal/mol,
`P ≥ 96.28 %`); its best rival is the old target. -/
theorem m1a_M : CertifiedMod (subst .U .M m1aWord) m1aRival m1aTarget (-705) 245 9628 10000 := by
  rw [m1a_subst]
  exact certifiedMod Certs.m1a_M_dp Certs.m1a_M_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- (b) with U: the open chain is the unique optimum (gap 3.40 kcal/mol, `P ≥ 95.85 %`). -/
theorem m1b_U : CertifiedMod m1bWord m1bOpen (ss! ".((.............))") 0 340 9585 10000 :=
  certifiedMod Certs.m1b_U_dp Certs.m1b_U_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- (b) after U ↦ m1Ψ: certified design, `E = −4.51` kcal/mol, gap 3.03 kcal/mol, `P ≥ 97.81 %`. -/
theorem m1b_M : CertifiedMod (subst .U .M m1bWord) m1bTarget (ss! ".(((((......)))))." ) (-451) 303 9781 10000 := by
  rw [m1b_subst]
  exact certifiedMod Certs.m1b_M_dp Certs.m1b_M_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- A unique optimum excludes every other structure from being the unique optimum. -/
theorem not_unique_of_certified {w : List MBase} {T S R : SS} {E gap : Int} {p q : Nat} (h : CertifiedMod w S R E gap p q)
    (hne : T ≠ S) : ∀ g, ¬ MUniqueMFE w T g := by
  intro g hT
  have h1 := h.unique.2.2 T hT.2.1 hne
  have h2 := hT.2.2 S h.unique.2.1 (Ne.symm hne)
  have := h.unique.1; have := hT.1
  omega

/-- **Theorem M1 (two-way separation by global U ↦ m1Ψ, P ≥ 95 % on both sides in both directions).** -/
theorem m1_global_m1Psi :
    (CertifiedMod m1aWord m1aTarget (ss! ".(((((....))))).........") (-480) 240 9583 10000 ∧
      CertifiedMod (subst .U .M m1aWord) m1aRival m1aTarget (-705) 245 9628 10000 ∧
      ∀ g, ¬ MUniqueMFE (subst .U .M m1aWord) m1aTarget g) ∧
    (CertifiedMod m1bWord m1bOpen (ss! ".((.............))") 0 340 9585 10000 ∧
      (∀ g, ¬ MUniqueMFE m1bWord m1bTarget g) ∧
      CertifiedMod (subst .U .M m1bWord) m1bTarget (ss! ".(((((......)))))." ) (-451) 303 9781 10000) :=
  ⟨⟨m1a_U, m1a_M, not_unique_of_certified m1a_M (by decide)⟩, ⟨m1b_U, not_unique_of_certified m1b_U (by decide), m1b_M⟩⟩

/-- The same statements for the unmodified words read in Full Turner 2004 (conservativity). -/
theorem m1a_turner : FullTurner.UniqueMFE (rna! "CGUGUCAGUAGAUAUGGUGCUAAG") m1aTarget 240 := by
  rw [← munique_unmodified, ← m1a_unmodified]; exact m1a_U.unique

theorem m1b_turner : ∀ g, ¬ FullTurner.UniqueMFE (rna! "UGGUGUGUUUUUGUGUCU") m1bTarget g := by
  intro g; rw [← munique_unmodified, ← m1b_unmodified]; exact m1_global_m1Psi.2.2.1 g

/-! ## M2: one site -/

def m2Word : List MBase := mrna! "GAAUGCCGGGGGGCGCUCUGGC"
def m2T1 : SS := ss! "....(((((((....)))))))"
def m2T2 : SS := ss! "(((((((....)))))))...."

theorem m2_set : setAt m2Word 2 .I = mrna! "GAIUGCCGGGGGGCGCUCUGGC" := by decide

/-- **Theorem M2 (inosine switch).**  Before the edit `T1` is the unique optimum (`P ≥ 96.53 %`) and `T2` is not even a
structure of the word (the pair of site 2 with site 15 is A·C); after A ↦ I at site 2, `T2` is the unique optimum
(`P ≥ 96.29 %`) and the best other structure is `T1`. -/
theorem m2_inosine_switch :
    CertifiedMod m2Word m2T1 (ss! ".....((((((....))))))." ) (-1040) 230 9653 10000 ∧ ¬ MCompat m2Word m2T2 ∧
    CertifiedMod (setAt m2Word 2 .I) m2T2 m2T1 (-1257) 217 9629 10000 := by
  refine ⟨certifiedMod Certs.m2_A_dp Certs.m2_A_mc (by decide +kernel) (by decide +kernel) (by decide +kernel), by decide +kernel, ?_⟩
  rw [m2_set]
  exact certifiedMod Certs.m2_I_dp Certs.m2_I_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

def m2sWord : List MBase := mrna! "CCUCGCAUUCGCGGGGGUGAGUGC"

theorem m2s_set : setAt m2sWord 6 .S = mrna! "CCUCGCSUUCGCGGGGGUGAGUGC" := by decide

/-- A ↦ m6A at zero-based site 6 switches the unique optimum. Each target is the other's best rival;
    the certified probabilities are at least 81.71 % before substitution and 79.37 % after. -/
theorem m2_m6A_switch :
    CertifiedMod m2sWord (ss! "....((((((((....))))))))") (ss! "((((((....))))))........") (-1090) 100 8171 10000 ∧
    CertifiedMod (setAt m2sWord 6 .S) (ss! "((((((....))))))........") (ss! "....((((((((....))))))))") (-1025) 92 7937 10000 := by
  refine ⟨certifiedMod Certs.m2s_A_dp Certs.m2s_A_mc (by decide +kernel) (by decide +kernel) (by decide +kernel), ?_⟩
  rw [m2s_set]
  exact certifiedMod Certs.m2s_S_dp Certs.m2s_S_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

end Modified
