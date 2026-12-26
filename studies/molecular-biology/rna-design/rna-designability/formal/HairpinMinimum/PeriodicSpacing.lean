import HairpinMinimum.BlockedRun
namespace RNA.Hairpin.Locality.PeriodicSpacing

def position (h t i : Nat) := i + (i / h)*t

theorem strict (h t : Nat) : StrictMono (position h t) := by
  intro i j hij
  exact Nat.add_lt_add_of_lt_of_le hij
    (Nat.mul_le_mul_right t (Nat.div_le_div_right (Nat.le_of_lt hij)))

def embed (h t n : Nat) : Fin n ↪o Fin (position h t n) :=
  OrderEmbedding.ofStrictMono (fun i => ⟨position h t i.val, strict h t i.isLt⟩)
    (fun _ _ hij => strict h t hij)

theorem span_iff {h : Nat} (hh : 0 < h) (t i j : Nat) :
    position h t i + (h+t) < position h t j ↔ i+h < j := by
  have step : position h t (i+h) = position h t i + (h+t) := by
    simp [position,Nat.add_div_right _ hh,Nat.add_mul]
    omega
  rw [← step]
  exact (strict h t).lt_iff_lt

/-- Availability at newly inserted positions is harmless for this word:
every such position carries C and G occurs nowhere. -/
theorem lift_design {h n : Nat} (hh : 0 < h) (t : Nat) (T : SecondaryStructure n)
    (w : Sequence n) (ng : ∀ i, w i ≠ .G) (d : UniqueAt h w T) :
    ∃ v, (∀ i, v i ≠ .G) ∧ v ∘ embed h t n = w ∧
      UniqueAt (h+t) v (T.mapOrderEmbedding (embed h t n)) := by
  classical
  let e := embed h t n
  let v : Sequence _ := fun j => if hj : ∃ i, e i = j then w hj.choose else .C
  let M : Fin (position h t n) → Bool := fun j => decide (¬ ∃ i, e i = j)
  have agree : v ∘ e = w := by
    funext i
    simp only [Function.comp_apply,v]
    split
    · rename_i he
      exact congrArg w (e.injective he.choose_spec)
    · rename_i he
      exact (he ⟨i,rfl⟩).elim
  have ng' (j) : v j ≠ .G := by
    dsimp only [v]
    split <;> first | apply ng | decide
  have openSite (i) : M (e i) = false := by simp [M]
  have small : MarkedUnique h (M ∘ e) (v ∘ e) T := by
    rw [agree]
    exact ⟨⟨d.1,fun a _ => ⟨openSite _,openSite _⟩⟩,fun S hs => d.2 S hs.1⟩
  have large := (marked_equiv_of_range e M v T (fun a => (span_iff hh t _ _).mpr)
    (fun a _ => (span_iff hh t _ _).mp) (by intro i hi; simpa [M] using hi)).mpr small
  have inserted (j) (hj : M j = true) : v j = .C := by
    have := of_decide_eq_true hj
    simp [v,this]
  refine ⟨v,ng',agree,large.1.1,fun S hs => large.2 S ⟨hs,?_⟩⟩
  intro a ha
  have cp := hs.2 a ha
  constructor
  · apply Bool.eq_false_iff.mpr
    intro hm
    rw [inserted _ hm] at cp
    exact ng' _ cp
  · apply Bool.eq_false_iff.mpr
    intro hm
    rw [inserted _ hm] at cp
    have := ng' a.left
    revert cp this
    cases v a.left <;> decide

theorem lift_obstruction {h n : Nat} (hh : 0 < h) (t : Nat) (T : SecondaryStructure n)
    (valid : SpanValid h T) (bad : ¬ ∃ w, UniqueAt h w T) :
    ¬ ∃ v, UniqueAt (h+t) v (T.mapOrderEmbedding (embed h t n)) := by
  rintro ⟨v,hv⟩
  exact bad ⟨_,restrict_designer _ T valid (fun a => (span_iff hh t _ _).mpr) v hv⟩

#print axioms lift_design
#print axioms lift_obstruction
end RNA.Hairpin.Locality.PeriodicSpacing
