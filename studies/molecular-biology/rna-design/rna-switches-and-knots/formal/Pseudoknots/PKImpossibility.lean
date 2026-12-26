/-
H-type pseudoknots without a design in the integer model of PK_MODEL.md.

* `short_stem_undesignable` (`PKShort.lean`): no design if one stem has at most two pairs, for all sizes and all surroundings.  `short23_spec` is an instance in which
  a word gives the target the energy -16.3 kcal/mol.
* `tight15_undesignable`: `((([[[...)))]]]`, both stems with three pairs, 15 sites.
* `frustrated18_spec`: `(((...[[[)))...]]]`, both stems with three pairs, 18 sites.  Some word makes it strictly better than everything that arises from it by deleting
  pairs, and still every word has another structure that is at least as good.
* `three_is_sharp`: with three pairs in both stems designs exist, so "at most two" in the first theorem is sharp.
Author: Pomirleanu Vlad-Andrei
-/
import Pseudoknots.PKTrees
import Pseudoknots.PKShort
import Pseudoknots.PKDesigns
namespace Pseudoknots
open Turner (Base SS site)
open FullTurner
set_option maxRecDepth 100000

/-! ## Structures with a part of the pairs -/

/-- The same energies, but only pairs `(i, j)` with `q i j` are allowed. -/
def KLoops.only (K : KLoops) (q : Nat → Nat → Bool) : KLoops := { K with pair := fun i j => K.pair i j && q i j }

section
variable {K : KLoops} {q : Nat → Nat → Bool}

theorem only_ok (S : SS) : ∀ i, (K.only q).ok i S = true ↔ K.ok i S = true ∧ ∀ p ∈ S.arcs i, q p.1 p.2 = true :=
  Switches.restrict_ok (L := K.toLoops) (q := q) S

theorem only_stemOK {m i j : Nat} : (K.only q).stemOK m i j = true ↔ K.stemOK m i j = true ∧ ∀ p ∈ stemArcs m i j, q p.1 p.2 = true := by
  rw [KLoops.stemOK_iff, KLoops.stemOK_iff]
  have e : ∀ i j, (K.only q).pair i j = (K.pair i j && q i j) := fun _ _ => rfl
  simp only [e, Bool.and_eq_true]
  constructor
  · intro h
    refine ⟨fun t ht => (h t ht).1, fun p hp => ?_⟩
    obtain ⟨t, ht, rfl⟩ := mem_stemArcs.1 hp
    exact (h t ht).2
  · rintro ⟨h1, h2⟩ t ht
    exact ⟨h1 t ht, h2 _ (mem_stemArcs.2 ⟨t, ht, rfl⟩)⟩

theorem only_okPK (S : PS) : ∀ i, (K.only q).okPK i S = true ↔ K.okPK i S = true ∧ ∀ p ∈ S.arcs i, q p.1 p.2 = true := by
  induction S with
  | nil => intro i; simp [KLoops.okPK, PS.arcs]
  | dot r ih => intro i; simpa [KLoops.okPK, PS.arcs] using ih (i + 1)
  | arc x r ih =>
    intro i
    have e : (K.only q).pair i (i + x.size + 1) = (K.pair i (i + x.size + 1) && q i (i + x.size + 1)) := rfl
    simp only [KLoops.okPK, PS.arcs, Bool.and_eq_true, ih, only_ok, e, List.mem_cons, List.mem_append]
    constructor
    · rintro ⟨⟨⟨h1, h2⟩, h3, h4⟩, h5, h6⟩
      refine ⟨⟨⟨h1, h3⟩, h5⟩, ?_⟩
      rintro p (rfl | hp | hp)
      · exact h2
      · exact h4 p hp
      · exact h6 p hp
    · rintro ⟨⟨⟨h1, h3⟩, h5⟩, h⟩
      exact ⟨⟨⟨h1, h _ (Or.inl rfl)⟩, h3, fun p hp => h p (Or.inr (Or.inl hp))⟩, h5, fun p hp => h p (Or.inr (Or.inr hp))⟩
  | knot k r ih =>
    intro i
    simp only [KLoops.okPK, KLoops.knotOK, PS.arcs, Bool.and_eq_true, ih, only_stemOK, List.mem_append]
    constructor
    · rintro ⟨⟨⟨h1, h2, h3⟩, h4, h5⟩, h6, h7⟩
      refine ⟨⟨⟨⟨h1, h2⟩, h4⟩, h6⟩, ?_⟩
      rintro p (hp | hp | hp)
      · exact h3 p hp
      · exact h5 p hp
      · exact h7 p hp
    · rintro ⟨⟨⟨⟨h1, h2⟩, h4⟩, h6⟩, h⟩
      exact ⟨⟨⟨h1, h2, fun p hp => h p (Or.inl hp)⟩, h4, fun p hp => h p (Or.inr (Or.inl hp))⟩, h6, fun p hp => h p (Or.inr (Or.inr hp))⟩

theorem only_stackE : ∀ m i j, (K.only q).stackE m i j = K.stackE m i j
  | 0, _, _ => rfl
  | 1, _, _ => rfl
  | m + 2, i, j => by simp only [KLoops.stackE, only_stackE (m + 1)]; rfl

theorem only_forest (S : PS) : ∀ i, (K.only q).forestPK i S = K.forestPK i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r ih =>
    intro i
    have e : (K.only q).arcE i x = K.arcE i x := by
      have h1 : (K.only q).loops (i + 1) x = K.loops (i + 1) x := Switches.restrict_loops (L := K.toLoops) (q := q) x (i + 1)
      have h2 : (K.only q).mlLoop (i + 1) x = K.mlLoop (i + 1) x := Switches.restrict_mlLoop (L := K.toLoops) (q := q) x (i + 1)
      simp only [Loops.arcE, h1, Loops.loop, h2]; rfl
    simp only [KLoops.forestPK, ih, e]; rfl
  | knot k r ih =>
    intro i
    simp only [KLoops.forestPK, ih, KLoops.knotE, KLoops.stemE, only_stackE]; rfl
end

/-- On the word `w` the structure `T` is better by `gap` than every other structure whose pairs are pairs of `T`. -/
def BeatsParts (w : List Base) (T : PS) (gap : Int) : Prop :=
  1 ≤ gap ∧ PKCompat w T ∧ ∀ S, PKCompat w S → (∀ p ∈ S.arcs 0, p ∈ T.arcs 0) → S ≠ T → pkEnergy w T + gap ≤ pkEnergy w S

theorem beatsParts_of_check {w : List Base} {T : PS} {gap : Int} {l : List (Nat × Nat)} {c : Cert} (hl : T.arcs 0 = l)
    (h : pkUniqueCheck ((pkFull w).only (inList l)) w.length c T gap = true) : BeatsParts w T gap := by
  obtain ⟨h1, ⟨h2, h3⟩, h4⟩ := pkUnique_of_check h
  refine ⟨h1, ⟨h2, ((only_okPK T 0).1 h3).1⟩, fun S hS hp hne => ?_⟩
  have := h4 S ⟨hS.1, (only_okPK S 0).2 ⟨hS.2, fun p hm => ?_⟩⟩ hne
  · simp only [KLoops.energyPK, only_forest] at this; exact this
  · have hm := hp p hm
    rw [hl] at hm
    have hb : ∀ a : Nat, Nat.beq a a = true := fun a => Nat.beq_refl a
    simp only [inList, List.any_eq_true, Bool.and_eq_true]
    exact ⟨p, hm, hb _, hb _⟩

/-! ## A stem with two pairs -/

/-- **An instance of the general theorem**: stems with eight and two pairs.  A word gives the target the energy -16.3 kcal/mol, and no word makes it the unique optimum. -/
theorem short23_spec : PKCompat (rna! "GGGGGGGGACCACCCCCCCCAGG") (pk! "((((((((.[[.)))))))).]]") ∧
    pkEnergy (rna! "GGGGGGGGACCACCCCCCCCAGG") (pk! "((((((((.[[.)))))))).]]") = -1630 ∧ ¬ PKDesignable (pk! "((((((((.[[.)))))))).]]") :=
  ⟨by decide +kernel, by decide +kernel, short_stem_undesignable .nil .nil ⟨8, 1, 2, 1, 1⟩ (Or.inr (by decide))⟩

/-! ## Stems with three pairs -/

/-- **15 sites**: both stems have three pairs, a word reaches -3.3 kcal/mol, and there is no design. -/
theorem tight15_undesignable : pkEnergy (rna! "GCCGCCGAAGGCGGC") (pk! "((([[[...)))]]]") = -330 ∧ PKCompat (rna! "GCCGCCGAAGGCGGC") (pk! "((([[[...)))]]]") ∧
    ¬ PKDesignable (pk! "((([[[...)))]]]") := ⟨by decide +kernel, by decide +kernel, Trees.tight15⟩

/-- **18 sites, frustrated**: both stems have three pairs.  A word reaches -3.0 kcal/mol, another word makes the target better by 20 dcal/mol than everything with a part of
its pairs, so that no deletion of pairs explains the failure; and still there is no design. -/
theorem frustrated18_spec :
    (PKCompat (rna! "GCCAAAGCCGGCAAAGGC") (pk! "(((...[[[)))...]]]") ∧ pkEnergy (rna! "GCCAAAGCCGGCAAAGGC") (pk! "(((...[[[)))...]]]") = -300) ∧
    BeatsParts (rna! "GGGCUGGGCCCCCGAGCC") (pk! "(((...[[[)))...]]]") 20 ∧ ¬ PKDesignable (pk! "(((...[[[)))...]]]") :=
  ⟨by decide +kernel, beatsParts_of_check (l := [(0, 11), (1, 10), (2, 9), (6, 17), (7, 16), (8, 15)]) (c := Certs.parts18_dp) (by decide) (by decide +kernel), Trees.frustrated18⟩

/-- **Three pairs are the exact threshold.**  Every H-type pseudoknot with a stem of at most two pairs is undesignable, in all surroundings; with three pairs in both stems
designs exist. -/
theorem three_is_sharp : (∀ (X Y : PS) (k : Knot), k.a ≤ 2 ∨ k.b ≤ 2 → ¬ PKDesignable (X.append (.knot k Y))) ∧ PKDesignable (.knot ⟨3, 0, 3, 0, 0⟩ .nil) :=
  ⟨short_stem_undesignable, _, _, knot12.unique⟩

/-- A designable H-type pseudoknot has at least 12 sites, and 12 is attained. -/
theorem smallest_knot : (∀ k : Knot, PKDesignable (.knot k .nil) → 12 ≤ k.size) ∧ PKDesignable (pk! "((([[[)))]]]") := by
  refine ⟨fun k h => ?_, _, _, knot12.unique⟩
  by_contra hk
  refine short_stem_undesignable .nil .nil k ?_ h
  simp only [Knot.size] at hk
  omega

end Pseudoknots
