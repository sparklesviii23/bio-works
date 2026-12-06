import RNA.Structure
import Mathlib.Tactic
namespace RNA.Balanced.Cover
open RNA
variable {n p : Nat}

def coexist (a b : Arc n) : Prop := a = b ∨ (¬ a.ShareEndpoint b ∧ ¬ a.Crosses b)
instance (a b : Arc n) : Decidable (coexist a b) := by unfold coexist; infer_instance

/-- Each compatible arc uses a resource; coexisting distinct arcs use distinct resources.
A false arc excludes a resource unless a lower-ranked false arc uses it. -/
theorem unique_of_ranked_cover {w : Sequence n} {T : SecondaryStructure n}
    (ht : StructureCompatible w T) (size : pairCount T = p)
    (slot : Arc n → Fin p) (rank : Arc n → Nat)
    (exclusive : ∀ a b, Compatible (w a.left) (w a.right) →
      Compatible (w b.left) (w b.right) → coexist a b → slot a = slot b → a = b)
    (prune : ∀ a, Compatible (w a.left) (w a.right) → a ∉ T.arcs →
      ∃ s, ∀ b, Compatible (w b.left) (w b.right) → slot b = s → coexist a b →
        b ∉ T.arcs ∧ rank b < rank a) : UniqueDesigns w T := by
  refine ⟨ht, ?_⟩
  intro S hs ne
  by_contra! h
  have co {a b} (ha : a ∈ S.arcs) (hb : b ∈ S.arcs) : coexist a b := by
    by_cases e : a = b
    · exact Or.inl e
    · exact Or.inr ⟨fun hit => e (S.isPartialMatching ha hb hit), S.isNoncrossing ha hb⟩
  have inj : Set.InjOn slot S.arcs := fun a ha b hb => exclusive a b (hs a ha) (hs b hb) (co ha hb)
  have full : S.arcs.image slot = Finset.univ := by
    apply Finset.eq_of_subset_of_card_le (Finset.subset_univ _)
    rw [Finset.card_image_of_injOn inj, Finset.card_univ, Fintype.card_fin, ← size]
    exact h
  have allgood : ∀ k a, rank a = k → a ∈ S.arcs → a ∈ T.arcs := by
    intro k
    induction k using Nat.strong_induction_on with
    | h k ih =>
      intro a eq ha
      by_contra bad
      obtain ⟨s, lower⟩ := prune a (hs a ha) bad
      have mem : s ∈ S.arcs.image slot := by simp [full]
      obtain ⟨b, hb, bs⟩ := Finset.mem_image.mp mem
      obtain ⟨badb, lt⟩ := lower b (hs b hb) bs (co ha hb)
      exact badb (ih _ (lt.trans_eq eq) b rfl hb)
  exact ne (SecondaryStructure.ext (Finset.eq_of_subset_of_card_le (fun a ha => allgood _ a rfl ha) h))

def gc : Nucleotide → Nat
  | .C | .G => 1
  | _ => 0
def balanced (w : Sequence n) : Prop :=
  2*n ≤ 5*(∑ i, gc (w i)) ∧ 5*(∑ i, gc (w i)) ≤ 3*n
def runOne (w : Sequence n) : Prop :=
  ∀ i j, i.val + 1 = j.val → w i ≠ w j

def sixArcs : Finset (Arc 6) := {⟨1,5,by decide⟩, ⟨2,4,by decide⟩}

def six : SecondaryStructure 6 where
  arcs := sixArcs
  isPartialMatching := by decide
  isNoncrossing := by decide

def sixWord : Sequence 6 := ![.A,.C,.A,.C,.U,.G]

theorem six_designed : UniqueDesigns sixWord six ∧ balanced sixWord ∧ runOne sixWord := by
  refine ⟨unique_of_ranked_cover (p := 2) (by decide) (by decide)
    (fun a => if a.right = 5 then 1 else 0) (fun _ => 0) (by decide) (by decide), ?_, ?_⟩
  · unfold balanced
    decide
  · unfold runOne
    decide

theorem six_dot_classes {w : Sequence 6} (hc : StructureCompatible w six)
    (hb : balanced w) : gc (w 0) ≠ gc (w 3) := by
  have h₁ := hc ⟨1,5,by decide⟩ (by decide)
  have h₂ := hc ⟨2,4,by decide⟩ (by decide)
  change w 5 = (w 1).comp at h₁
  change w 4 = (w 2).comp at h₂
  have hg (x : Nucleotide) : gc x.comp = gc x := by cases x <;> rfl
  let total := gc (w 0) + (gc (w 1) + (gc (w 2) + (gc (w 3) + (gc (w 4) + (gc (w 5) + 0)))))
  have e : (∑ i, gc (w i)) = total := by simp [total, Fin.sum_univ_succ]
  rw [balanced, e] at hb
  dsimp only [total] at hb
  rw [h₁,h₂,hg,hg] at hb
  omega

#print axioms unique_of_ranked_cover
#print axioms six_designed
#print axioms six_dot_classes
end RNA.Balanced.Cover
