import HairpinMinimum.PeriodicSpacing
namespace RNA.Hairpin.Locality.PeriodicSpacing

/-- Legality across a slot is unaffected by the phase of its first site. -/
theorem slot_span_iff {h : Nat} (hh : 0 < h) (t b i j : Nat) :
    position h t (b+i) - position h t b + (h+t) <
    position h t (b+j) - position h t b ↔ i+h < j := by
  have bi := (strict h t).monotone (show b ≤ b+i by omega)
  have bj := (strict h t).monotone (show b ≤ b+j by omega)
  have s := span_iff hh t (b+i) (b+j)
  omega

/-- On the enlarged backbone any subset of the inserted C sites may be
available, provided the old-site comparison mask agrees exactly. -/
theorem lift_comparison {h q m n : Nat} (e : Fin m ↪o Fin n)
    (span : ∀ a : Arc m, a.left.val + h < a.right.val ↔
      (e a.left).val + q < (e a.right).val)
    (M : Fin n → Bool) (w : Sequence m) (ng : ∀ i, w i ≠ .G)
    (T : SecondaryStructure m) (d : MarkedUnique h (M ∘ e) w T) :
    ∃ v, (∀ i, v i ≠ .G) ∧ v ∘ e = w ∧ MarkedUnique q M v (T.mapOrderEmbedding e) := by
  classical
  let v : Sequence n := fun j => if hj : ∃ i, e i = j then w hj.choose else .C
  let B : Fin n → Bool := fun j => M j || decide (¬ ∃ i, e i = j)
  have agree : v ∘ e = w := by
    funext i
    dsimp only [v,Function.comp_apply]
    split
    · rename_i he
      exact congrArg w (e.injective he.choose_spec)
    · rename_i he
      exact (he ⟨i,rfl⟩).elim
  have ng' (j) : v j ≠ .G := by dsimp only [v]; split <;> first | apply ng | decide
  have mask_eq : B ∘ e = M ∘ e := by funext i; simp [B]
  have range (j) (hj : B j = false) : ∃ i, e i = j := by simpa [B] using (Bool.or_eq_false_iff.mp hj).2
  have big := (marked_equiv_of_range e B v T (fun a => (span a).mp)
    (fun a _ => (span a).mpr) range).mpr (by rw [agree,mask_eq]; exact d)
  have matched_range (a : Arc n) (cp : Compatible (v a.left) (v a.right)) :
      (∃ i, e i = a.left) ∧ ∃ i, e i = a.right := by
    constructor
    · by_contra hm
      have l : v a.left = .C := by simp [v,hm]
      rw [l] at cp
      exact ng' _ cp
    · by_contra hm
      have r : v a.right = .C := by simp [v,hm]
      rw [r] at cp
      have := ng' a.left
      revert cp this
      cases v a.left <;> decide
  refine ⟨v,ng',agree,⟨big.1.1,fun a ha => ?_⟩,fun S hs => big.2 S ⟨hs.1,fun a ha => ?_⟩⟩
  · have op := big.1.2 a ha
    exact ⟨(Bool.or_eq_false_iff.mp op.1).1,(Bool.or_eq_false_iff.mp op.2).1⟩
  · have ⟨l,r⟩ := matched_range a (hs.1.2 a ha)
    have op := hs.2 a ha
    exact ⟨by simp [B,l,op.1],by simp [B,r,op.2]⟩

#print axioms lift_comparison
#print axioms slot_span_iff
end RNA.Hairpin.Locality.PeriodicSpacing
