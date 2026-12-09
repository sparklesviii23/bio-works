/-
Certified unique minimum-free-energy designs (gaps in dcal/mol) and the optimality of their gaps.
Author: Pomirleanu Vlad-Andrei
-/
import Turner.Certs
import Turner.Obstruction
namespace Turner
set_option maxRecDepth 100000

/-- Split on two neighbouring target pairs; one rival serves all 36 cases. -/
private def twoPairs (i j : Nat) : Tree :=
  let z : Tree := .leaf 0
  let t : Tree := .pair (i + 1) (j - 1) z z z z z z
  .pair i j t t t t t t

/-! ## Hairpin, 16 nt -/

def hairpin16 : SS := ss! "((((((....))))))"
def hairpin16_word : List Base := rna! "GGUAGCUAAUGCUACC"

theorem hairpin16_design : UniqueMFE hairpin16_word hairpin16 322 ∧ energy hairpin16_word hairpin16 = -673 :=
  ⟨unique_of_check (c := Certs.hairpin16_dp) (by decide +kernel), by decide +kernel⟩

/-- No word does better: opening the innermost pair costs at most `342 - 20`. -/
theorem hairpin16_gap_optimal (w : List Base) : ¬ UniqueMFE w hairpin16 323 :=
  no_gap_of_check (free := false) (Ss := [ss! "(((((......)))))"]) (t := twoPairs 4 11) standard_turner (by simp)
    (by decide +kernel) w

/-! ## Bulged stem, 21 nt -/

def bulge21 : SS := ss! "((((.((((....))))))))"
def bulge21_word : List Base := rna! "GGGCGCAGCAAAGGCUGGCCC"

theorem bulge21_design : UniqueMFE bulge21_word bulge21 322 ∧ energy bulge21_word bulge21 = -1140 :=
  ⟨unique_of_check (c := Certs.bulge21_dp) (by decide +kernel), by decide +kernel⟩

theorem bulge21_gap_optimal (w : List Base) : ¬ UniqueMFE w bulge21 323 :=
  no_gap_of_check (free := false) (Ss := [ss! "((((.(((......)))))))"]) (t := twoPairs 7 14) standard_turner (by simp)
    (by decide +kernel) w

/-! ## Internal loop, 24 nt -/

def internal24 : SS := ss! "((((..((((....))))..))))"
def internal24_word : List Base := rna! "GCUGAACAGCAAUAGCUGGCCAGC"

theorem internal24_design : UniqueMFE internal24_word internal24 322 ∧ energy internal24_word internal24 = -852 :=
  ⟨unique_of_check (c := Certs.internal24_dp) (by decide +kernel), by decide +kernel⟩

theorem internal24_gap_optimal (w : List Base) : ¬ UniqueMFE w internal24 323 :=
  no_gap_of_check (free := false) (Ss := [ss! "((((..(((......)))..))))"]) (t := twoPairs 8 15) standard_turner (by simp)
    (by decide +kernel) w

/-! ## Three-way junction, 41 nt -/

def junction41 : SS := ss! "(((((.(((((....))))).(((((....))))).)))))"
def junction41_word : List Base := rna! "GGUGCCGGUGCACAAGCGCCACCCGCGAAAGCGGGAGCACC"

theorem junction41_design :
    UniqueMFE junction41_word junction41 322 ∧ energy junction41_word junction41 = -1537 :=
  ⟨unique_of_check (c := Certs.junction41_dp) (by decide +kernel), by decide +kernel⟩

theorem junction41_gap_optimal (w : List Base) : ¬ UniqueMFE w junction41 323 :=
  no_gap_of_check (free := false) (Ss := [ss! "(((((.((((......)))).(((((....))))).)))))"]) (t := twoPairs 9 16)
    standard_turner (by simp) (by decide +kernel) w

/-! ## Five adjacent hairpins, 55 nt: a root of paired degree five -/

def five55 : SS := ss! "((((...))))((((...))))((((...))))((((...))))((((...))))"
def five55_word : List Base := rna! "GGGGAAACCCCGGGGAAACCCCCCGCAAAGCGGGCGCAAAGCGCGGGCAAAGCCC"

theorem five55_design : UniqueMFE five55_word five55 326 ∧ energy five55_word five55 = -2074 :=
  ⟨unique_of_check (c := Certs.five55_dp) (by decide +kernel), by decide +kernel⟩

end Turner
