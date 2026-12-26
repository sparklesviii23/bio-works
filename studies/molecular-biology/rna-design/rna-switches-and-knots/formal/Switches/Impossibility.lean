/-
Pairs of structures that are designable one by one, but not together.

* `shift9_impossible`: `.((....))` and `((....)).`, the same hairpin in two registers, 9 sites.  Both are designable, they are jointly compatible, and no word
  of any of the `4^9` has them as its strict two best structures.  9 is the smallest length of such a pair (computed, `tools/pair_scan.cpp`).
* `shift13_impossible`: `.((.(....).))` and `((.(....).)).`, 13 sites.  Both have designs with gaps of at least 2.6 kcal/mol.
* `exchange_impossible`: for all sizes.  If `T₁ = A B` and `T₂ = A' B'` differ on two consecutive intervals independently, then `{T₁, T₂}` is never a strict
  two-state pair: one of the mixed structures `A B'`, `A' B` is at least as good as the worse of the two.  The loops of two intervals do not interact.
Author: Pomirleanu Vlad-Andrei
-/
import Switches.PairTrees
import FullTurner.Local
namespace Switches
open Turner (Base SS site legalGU)
open FullTurner
set_option maxRecDepth 100000

/-! ## Joint compatibility -/

/-- Some word is compatible with both structures. -/
def JointlyCompatible (T₁ T₂ : SS) : Prop := ∃ w, Compat w T₁ ∧ Compat w T₂

/-- The union of the two pairings is a bipartite graph. -/
def UnionBipartite (T₁ T₂ : SS) : Prop := ∃ c : Nat → Bool, ∀ p ∈ T₁.arcs 0 ++ T₂.arcs 0, c p.1 ≠ c p.2

/-- Purines and pyrimidines are a two-colouring of the union. -/
theorem JointlyCompatible.bipartite {T₁ T₂ : SS} (h : JointlyCompatible T₁ T₂) : UnionBipartite T₁ T₂ := by
  obtain ⟨w, h1, h2⟩ := h
  have hl : ∀ x y, legalGU x y = true → decide (x = .A ∨ x = .G) ≠ decide (y = .A ∨ y = .G) := by intro x y; cases x <;> cases y <;> decide
  refine ⟨fun i => decide (site w i = .A ∨ site w i = .G), fun p hp he => ?_⟩
  have : legalGU (site w p.1) (site w p.2) = true := by
    rcases List.mem_append.1 hp with hp | hp
    · exact ((ok_iff_arcs true w T₁ 0).1 h1.2 p hp).2
    · exact ((ok_iff_arcs true w T₂ 0).1 h2.2 p hp).2
  exact hl _ _ this he

/-- The two structures exclude each other, each of them is designable, some word is compatible with both (so the union of the pairings is bipartite), and no
word has them as its strict two best structures. -/
structure ImpossiblePair (T₁ T₂ : SS) : Prop where
  incompatible : Incompatible T₁ T₂
  designable₁ : Designable T₁
  designable₂ : Designable T₂
  joint : JointlyCompatible T₁ T₂
  bipartite : UnionBipartite T₁ T₂
  impossible : ¬ TwoStateDesignable T₁ T₂

theorem impossiblePair {T₁ T₂ : SS} (h1 : Incompatible T₁ T₂) (h2 : Designable T₁) (h3 : Designable T₂) (h4 : JointlyCompatible T₁ T₂)
    (h5 : ¬ TwoStateDesignable T₁ T₂) : ImpossiblePair T₁ T₂ := ⟨h1, h2, h3, h4, h4.bipartite, h5⟩

/-! ## The same motif in two registers -/

/-- **9 sites**, gaps 130 and 260 for the single designs. -/
theorem shift9_impossible : ImpossiblePair (ss! ".((....))") (ss! "((....)).") :=
  impossiblePair (by decide)
    ⟨rna! "ACCCUCGGG", 130, unique_of_check (c := Trees.shift9a_dp) (by decide +kernel)⟩
    ⟨rna! "GCCUCGGCA", 260, unique_of_check (c := Trees.shift9b_dp) (by decide +kernel)⟩
    ⟨rna! "GGGAAACCC", by decide +kernel, by decide +kernel⟩ Trees.shift9

/-- **13 sites**, gaps 260 and 280 for the single designs. -/
theorem shift13_impossible : ImpossiblePair (ss! ".((.(....).))") (ss! "((.(....).)).") :=
  impossiblePair (by decide)
    ⟨rna! "CGCGCUCCGGGGC", 260, unique_of_check (c := Trees.shift13a_dp) (by decide +kernel)⟩
    ⟨rna! "GAGCUCCGGGUCA", 280, unique_of_check (c := Trees.shift13b_dp) (by decide +kernel)⟩
    ⟨rna! "GGGGGAAACCCCC", by decide +kernel, by decide +kernel⟩ Trees.shift13

/-! ## Independent changes on two intervals, all sizes -/

theorem append_inj {A A' B B' : SS} (hs : A.size = A'.size) (h : A.append B = A'.append B') : A = A' ∧ B = B' := by
  induction A generalizing A' with
  | nil => cases A' with
    | nil => exact ⟨rfl, h⟩
    | dot r => simp [SS.size] at hs
    | arc x r => simp [SS.size] at hs
  | dot r ih => cases A' with
    | nil => simp [SS.size] at hs
    | dot r' =>
      simp only [SS.append, SS.dot.injEq] at h
      obtain ⟨e1, e2⟩ := ih (by simpa [SS.size] using hs) h
      exact ⟨by rw [e1], e2⟩
    | arc x r' => simp [SS.append] at h
  | arc x r _ ih => cases A' with
    | nil => simp [SS.size] at hs
    | dot r' => simp [SS.append] at h
    | arc x' r' =>
      simp only [SS.append, SS.arc.injEq] at h
      obtain ⟨rfl, h⟩ := h
      obtain ⟨e1, e2⟩ := ih (by simpa [SS.size] using hs) h
      exact ⟨by rw [e1], e2⟩

/-- **Exchange obstruction, all sizes.**  Two structures that differ on two consecutive intervals are never the strict two best structures of a word. -/
theorem exchange_impossible {A A' B B' : SS} (hs : A.size = A'.size) (hA : A ≠ A') (hB : B ≠ B') : ¬ TwoStateDesignable (A.append B) (A'.append B') := by
  rintro ⟨w, bal, gap, h⟩
  have k1 := h.compat₁
  have k2 := h.compat₂
  have n1 := k1.1
  have n2 := k2.1
  rw [Turner.SS.size_append] at n1 n2
  have o1 := k1.2
  have o2 := k2.2
  rw [Loops.ok_append, Bool.and_eq_true] at o1 o2
  have c1 : Compat w (A.append B') := ⟨by rw [Turner.SS.size_append]; omega, by rw [Loops.ok_append, hs, Bool.and_eq_true]; exact ⟨o1.1, o2.2⟩⟩
  have c2 : Compat w (A'.append B) := ⟨by rw [Turner.SS.size_append]; omega, by rw [Loops.ok_append, ← hs, Bool.and_eq_true]; exact ⟨o2.1, o1.2⟩⟩
  have e1 := h.third _ c1 (fun e => hB (append_inj rfl e).2.symm) (fun e => hA (append_inj hs e).1)
  have e2 := h.third _ c2 (fun e => hA (append_inj hs.symm e).1.symm) (fun e => hB (append_inj rfl e).2)
  have hE : ∀ S : SS, energy w S = (full w).forestE (full w).extCtx 0 S := fun S => (full w).energy_forest S
  have := h.gap_pos
  simp only [hE, Loops.forestE_append, hs] at e1 e2
  omega

/-- **An instance with 26 sites.**  Two hairpins in one register or both shifted by one site.  Each of the two targets has a design with probability above
96 % (computed), but the pair is impossible. -/
theorem twice26_impossible : ImpossiblePair (ss! "((((....)))).((((....)))).") (ss! ".((((....)))).((((....))))") :=
  impossiblePair (by decide)
    ⟨rna! "GGCCCUCGGGCCGGCGCCUCGGCGCG", 390, unique_of_check (c := Trees.twice26a_dp) (by decide +kernel)⟩
    ⟨rna! "ACCGCGAAAGCGGCGUACCUCGGUGC", 270, unique_of_check (c := Trees.twice26b_dp) (by decide +kernel)⟩
    ⟨rna! "GGGGGAAACCCCCGGGGGAAACCCCC", by decide +kernel, by decide +kernel⟩
    (exchange_impossible (A := ss! "((((....)))).") (A' := ss! ".((((....))))") (B := ss! "((((....)))).") (B' := ss! ".((((....))))") rfl (by decide) (by decide))

end Switches
