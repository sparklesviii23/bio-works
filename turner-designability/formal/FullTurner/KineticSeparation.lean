/-
Equilibrium does not see kinetic traps.

* `bulge_trap`: for the bulged stem with 23 sites the word `AGCCGCGGUGGCGGCACCCGGCA` has `P(T | w) ≥ 99 %` at full length.  After 16 of the 23 letters a hairpin
  without a single pair of the target has probability `≥ 99.7 %`, and every folding path out of it crosses a barrier of at least 11.2 kcal/mol.  Even with all
  letters present every path from the trap to the target crosses at least 8.0 kcal/mol.
* `junction_trap`: for the three-way junction with 43 sites the word `AGCGCCAGGGCCCUCGGGCCCAGCGGCGCAGGCCGCAGGCGCA` has `P(T | w) ≥ 99 %`, and after 30 letters a wrong
  closing helix has probability `≥ 99.4 %`, with a barrier of at least 9.9 kcal/mol.
* `bulge_separation`, `junction_separation`: for the same targets there are words without such traps, see `PrefixSafeDesigns.lean`.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.CertsTraps
import FullTurner.PrefixSafeDesigns
namespace FullTurner
open Turner (Base SS site dots)
set_option maxRecDepth 100000

/-- The word `w` reaches the target `T` at full length with probability at least `pfull`.  Already after `k` letters it is caught in the structure `S`
with probability at least `ptrap`.  `S` has pairs that do not belong to `T`, and every path of single-pair steps from `S` to the prefix target climbs at least
`barrier` dcal/mol. -/
structure TranscriptionTrap (w : List Base) (T S : SS) (k : Nat) (pfull ptrap : ℝ) (barrier : Int) : Prop where
  equilibrium : pfull ≤ P T w
  early : k < w.length
  trapped : ptrap ≤ P S (w.take k)
  wrong : ¬ Native T S
  native : nativeP T w k ≤ 1 - ptrap
  escape : ∀ N γ, FoldingPath (full (w.take k)) (w.take k).length S (prefixSS k T) N γ →
    ∃ t, t ≤ N ∧ energy (w.take k) S + barrier ≤ energy (w.take k) (γ t)

/-- All parts are checked by evaluation; `u` is the prefix with `k` letters. -/
theorem trap_of_check {w u : List Base} {T S : SS} {k p q p' q' Q : Nat} {B : Int} {mk : Nat → Nat → Bool} {c d : NCert} {g : GCert}
    (hu : w.take k = u) (hk : k < w.length) (h1 : probCheck (full w) w.length T p q c = true) (h2 : probCheck (full u) u.length S p' q' d = true)
    (h3 : ¬ Native T S) (h4 : barrierCheck (full u) u.length S (prefixSS k T) mk Q (energy u S + B) g = true) :
    TranscriptionTrap w T S k ((p : ℝ) / q) ((p' : ℝ) / q') B := by
  subst hu
  have hT : Compat w T := by
    simp only [probCheck, Bool.and_eq_true] at h1; exact of_decide_eq_true h1.1.1
  have hS : Compat (w.take k) S := by
    simp only [probCheck, Bool.and_eq_true] at h2; exact of_decide_eq_true h2.1.1
  have h5 := (prob_ge_of_check h2).2.1
  exact ⟨(prob_ge_of_check h1).2.1, hk, h5, h3, native_le_of_trap hT hk.le hS h3 h5, fun N γ hγ => escape_barrier h4 hγ⟩

/-! ## The bulged stem -/

def bulgeTrap_word : List Base := rna! "AGCCGCGGUGGCGGCACCCGGCA"
def bulgeTrap_fold : SS := ss! ".(((((....)))))."

/-- `P(T | w) ≥ 99.02 %` at full length; `P(S | w[0..15]) ≥ 99.70 %` for a wrong hairpin after 16 letters; barrier at least 11.2 kcal/mol. -/
theorem bulge_trap : TranscriptionTrap bulgeTrap_word bulge23 bulgeTrap_fold 16 ((9902 : Nat) / (10000 : Nat)) ((9970 : Nat) / (10000 : Nat)) 1120 :=
  trap_of_check (u := rna! "AGCCGCGGUGGCGGCA") (c := Certs.bulgeTrap_mc) (d := Certs.bulgeTrap_mck) (g := Certs.bulgeTrap_cut)
    (mk := inList [(1, 14), (2, 13), (3, 12), (4, 11), (5, 10)]) (Q := 1) rfl (by decide) (by decide +kernel) (by decide +kernel) (by decide) (by decide +kernel)

/-- The trap has no pair of the target. -/
theorem bulge_trap_disjoint : ∀ p ∈ bulgeTrap_fold.arcs 0, p ∉ bulge23.arcs 0 := by decide

/-- With all 23 letters present, every path from the trap to the target still climbs at least 8.0 kcal/mol. -/
theorem bulge_trap_full_length : ∀ N γ, FoldingPath (full bulgeTrap_word) bulgeTrap_word.length (bulgeTrap_fold.append (dots 7)) bulge23 N γ →
    ∃ t, t ≤ N ∧ energy bulgeTrap_word (bulgeTrap_fold.append (dots 7)) + 800 ≤ energy bulgeTrap_word (γ t) := fun N γ hγ =>
  escape_barrier (mk := inList [(1, 14), (2, 13), (3, 12), (4, 11), (5, 10)]) (Q := 1) (c := Certs.bulgeTrap_cutn) (by decide +kernel) hγ

/-- There is a path out of the trap that climbs 12.9 kcal/mol, so the barrier lies between 11.2 and 12.9 kcal/mol. -/
theorem bulge_trap_path : ∃ N γ, FoldingPath (full (rna! "AGCCGCGGUGGCGGCA")) 16 bulgeTrap_fold (prefixSS 16 bulge23) N γ ∧
    ∀ t, t ≤ N → energy (rna! "AGCCGCGGUGGCGGCA") (γ t) ≤ energy (rna! "AGCCGCGGUGGCGGCA") bulgeTrap_fold + 1290 :=
  path_of_check (X := bulgeTrap_fold) (l := [ss! "..((((....))))..", ss! "...(((....)))...", ss! "....((....))....", ss! ".....(....).....", ss! "................",
    ss! ".........(....).", ss! "........((....))"]) (by decide +kernel)

/-- **Equilibrium against kinetics, 23 sites.**  Two words for the same target, both with probability at least 99 percent at full length.  The first one is caught in a
wrong hairpin after 16 letters with probability 99.7 percent.  The second one never has more than 4.6 percent in wrong structures. -/
theorem bulge_separation :
    TranscriptionTrap bulgeTrap_word bulge23 bulgeTrap_fold 16 ((9902 : Nat) / (10000 : Nat)) ((9970 : Nat) / (10000 : Nat)) 1120 ∧
    PrefixSafe bulge23_word bulge23 ((9948 : Nat) / (10000 : Nat)) ((954 : Nat) / (1000 : Nat)) := ⟨bulge_trap, bulge23_safe⟩

/-! ## The three-way junction -/

def junctionTrap_word : List Base := rna! "AGCGCCAGGGCCCUCGGGCCCAGCGGCGCAGGCCGCAGGCGCA"
def junctionTrap_fold : SS := ss! ".(((((.(((((....)))))...)))))."

private theorem junctionTrap_full : probCheck (full junctionTrap_word) junctionTrap_word.length junction43 9901 10000 Certs.junctionTrap_mc = true := by
  decide +kernel

private theorem junctionTrap_prefix : probCheck (full (rna! "AGCGCCAGGGCCCUCGGGCCCAGCGGCGCA")) (rna! "AGCGCCAGGGCCCUCGGGCCCAGCGGCGCA").length junctionTrap_fold 9944 10000
    Certs.junctionTrap_mck = true := by decide +kernel

private theorem junctionTrap_cut : barrierCheck (full (rna! "AGCGCCAGGGCCCUCGGGCCCAGCGGCGCA")) (rna! "AGCGCCAGGGCCCUCGGGCCCAGCGGCGCA").length junctionTrap_fold
    (prefixSS 30 junction43) (inList [(1, 28), (2, 27), (3, 26), (4, 25), (5, 24)]) 1 (energy (rna! "AGCGCCAGGGCCCUCGGGCCCAGCGGCGCA") junctionTrap_fold + 990)
    Certs.junctionTrap_cut = true := by decide +kernel

/-- `P(T | w) ≥ 99.01 %` at full length; `P(S | w[0..29]) ≥ 99.44 %` for a wrong closing helix after 30 letters; barrier at least 9.9 kcal/mol. -/
theorem junction_trap : TranscriptionTrap junctionTrap_word junction43 junctionTrap_fold 30 ((9901 : Nat) / (10000 : Nat)) ((9944 : Nat) / (10000 : Nat)) 990 :=
  trap_of_check rfl (by decide) junctionTrap_full junctionTrap_prefix (by decide) junctionTrap_cut

/-- There is a path out of the trap that climbs 12.5 kcal/mol. -/
theorem junction_trap_path : ∃ N γ, FoldingPath (full (rna! "AGCGCCAGGGCCCUCGGGCCCAGCGGCGCA")) 30 junctionTrap_fold (prefixSS 30 junction43) N γ ∧
    ∀ t, t ≤ N → energy (rna! "AGCGCCAGGGCCCUCGGGCCCAGCGGCGCA") (γ t) ≤ energy (rna! "AGCGCCAGGGCCCUCGGGCCCAGCGGCGCA") junctionTrap_fold + 1250 :=
  path_of_check (X := junctionTrap_fold) (l := [ss! "..((((.(((((....)))))...))))..", ss! "...(((.(((((....)))))...)))...", ss! "....((.(((((....)))))...))....",
    ss! ".....(.(((((....)))))...).....", ss! ".......(((((....)))))........."]) (by decide +kernel)

/-- **Equilibrium against kinetics, 43 sites.** -/
theorem junction_separation :
    TranscriptionTrap junctionTrap_word junction43 junctionTrap_fold 30 ((9901 : Nat) / (10000 : Nat)) ((9944 : Nat) / (10000 : Nat)) 990 ∧
    PrefixSafe junction_word junction43 ((9853 : Nat) / (10000 : Nat)) ((911 : Nat) / (1000 : Nat)) := ⟨junction_trap, junction_safe⟩

end FullTurner
