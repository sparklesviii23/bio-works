/-
Theorems K1 and K2: certified designs of complex pseudoknots in the class of `ComplexKnots.Structures`
(Full Turner 2004 with the pseudoknot energies of Dirks and Pierce).

* K1: a kissing-hairpin (K-type) target, all three stems of length 3, is the unique minimum-free-energy structure of
  a 22-nt word with probability at least 95 %.
* K2: two nested H-type targets with probability at least 95 %: an H-type knot enclosed in an outer stem of six pairs,
  and an H-type knot whose first gap holds an inner hairpin.

Every statement is checked by the kernel from the tables and the part-by-part checks of `ComplexKnots.CertKiss22`,
`ComplexKnots.CertNested41` and `ComplexKnots.CertGaphp39`.
Author: Pomirleanu Vlad-Andrei
-/
import ComplexKnots.CertKiss22
import ComplexKnots.CertNested41
import ComplexKnots.CertGaphp39
namespace ComplexKnots
open Turner (Base)

/-- A certified design of a pseudoknotted target: exact energy, unique optimum with the given gap, and a lower bound on
its Boltzmann probability in the class. -/
structure CertifiedKnot (w : List Base) (T : KS) (E gap : Int) (p q : Nat) : Prop where
  energy_eq : kenergy w T = E
  unique : KUniqueMFE w T gap
  prob : (p : ℝ) / q ≤ (kfull w).probK w.length T

theorem certifiedKnot {w : List Base} {T : KS} {E gap : Int} {p q : Nat} (c : KCert) (d : KNCert)
    (hE : kenergy w T = E) (hu : (kfull w).uniqueCheckK w.length c T gap = true)
    (hp : (kfull w).probCheckK w.length d T p q = true) : CertifiedKnot w T E gap p q :=
  ⟨hE, uniqueK_of_check hu, probK_ge_of_check hp⟩

/-! ## K1: kissing hairpins -/

/-- `GGCAGCCAGCCCCGAGGCACGG` -/
def kiss22Word : List Base := Certs.kiss22_w

/-- The target `(((.[[[.)))(((.]]].)))` is a K-type knot with three stems of three pairs. -/
theorem kiss22_shape : Certs.kiss22_T = .knot (.K 3 3 3 (ss! ".") (ss! ".") (ss! "") (ss! ".") (ss! ".")) .nil := rfl

theorem kiss22_energy : kenergy kiss22Word Certs.kiss22_T = -880 := by decide +kernel

theorem kiss22_unique : KUniqueMFE kiss22Word Certs.kiss22_T 260 :=
  uniqueK_of_check Certs.kiss22_unique_check

theorem kiss22_prob : ((9656 : Nat) : ℝ) / (10000 : Nat) ≤ (kfull kiss22Word).probK kiss22Word.length Certs.kiss22_T :=
  probK_ge_of_check Certs.kiss22_prob_check

/-- **Theorem K1.** The kissing-hairpin target is the unique optimum of `GGCAGCCAGCCCCGAGGCACGG`,
`E = −8.80` kcal/mol, gap 2.60 kcal/mol, `P ≥ 96.56 %`. -/
theorem k1_kissing : CertifiedKnot kiss22Word Certs.kiss22_T (-880) 260 9656 10000 :=
  ⟨kiss22_energy, kiss22_unique, kiss22_prob⟩

/-! ## K2: nested H-type knots -/

/-- `GGCCGCAGGGCGGACCCCGGACCGCCCACCGGGGAGCGGCC` -/
def nested41Word : List Base := Certs.nested41_w

/-- The target `((((((.((((((.[[[[[[.)))))).]]]]]].))))))`: an H-type knot with stems of six pairs, enclosed in an
outer stem of six pairs. -/
theorem nested41_shape : Certs.nested41_T =
    (.arc (.arc (.arc (.arc (.arc (.arc (.dot (.knot (.H 6 6 (ss! ".") (ss! ".") (ss! ".")) (.dot .nil)))
      .nil) .nil) .nil) .nil) .nil) .nil) := rfl

theorem nested41_energy : kenergy nested41Word Certs.nested41_T = -2650 := by decide +kernel

theorem nested41_unique : KUniqueMFE nested41Word Certs.nested41_T 230 :=
  uniqueK_of_check Certs.nested41_unique_check

theorem nested41_prob :
    ((9585 : Nat) : ℝ) / (10000 : Nat) ≤ (kfull nested41Word).probK nested41Word.length Certs.nested41_T :=
  probK_ge_of_check Certs.nested41_prob_check

/-- **Theorem K2 (a), knot inside a stem.** `E = −26.50` kcal/mol, gap 2.30 kcal/mol, `P ≥ 95.85 %`. -/
theorem k2_enclosed : CertifiedKnot nested41Word Certs.nested41_T (-2650) 230 9585 10000 :=
  ⟨nested41_energy, nested41_unique, nested41_prob⟩

/-- `CCAGGGCUGCCCAAAGGGCUGCCGGUGCCCUGGCCCGGC` -/
def gaphp39Word : List Base := Certs.gaphp39_w

/-- The target `(((((((.((((...)))).[[[[[.))))))).]]]]]`: an H-type knot with stems of seven and five pairs whose
first gap holds the hairpin `((((...))))`. -/
theorem gaphp39_shape : Certs.gaphp39_T = .knot (.H 7 5 (ss! ".((((...)))).") (ss! ".") (ss! ".")) .nil := rfl

theorem gaphp39_energy : kenergy gaphp39Word Certs.gaphp39_T = -2420 := by decide +kernel

theorem gaphp39_unique : KUniqueMFE gaphp39Word Certs.gaphp39_T 260 :=
  uniqueK_of_check Certs.gaphp39_unique_check

theorem gaphp39_prob :
    ((9681 : Nat) : ℝ) / (10000 : Nat) ≤ (kfull gaphp39Word).probK gaphp39Word.length Certs.gaphp39_T :=
  probK_ge_of_check Certs.gaphp39_prob_check

/-- **Theorem K2 (b), knot containing a hairpin.** `E = −24.20` kcal/mol, gap 2.60 kcal/mol, `P ≥ 96.81 %`. -/
theorem k2_inner_hairpin : CertifiedKnot gaphp39Word Certs.gaphp39_T (-2420) 260 9681 10000 :=
  ⟨gaphp39_energy, gaphp39_unique, gaphp39_prob⟩

/-- Both kinds of nesting are designable in the class. -/
theorem k2_designable : KDesignable Certs.nested41_T ∧ KDesignable Certs.gaphp39_T :=
  ⟨⟨_, _, nested41_unique⟩, ⟨_, _, gaphp39_unique⟩⟩

end ComplexKnots
