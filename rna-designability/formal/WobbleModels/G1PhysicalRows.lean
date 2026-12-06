import WobbleModels.G1Guard
import WobbleModels.G1Backbone
namespace SixPair.BackboneGuard
open RNA

/-- Coordinates may coincide inside an excursion at one vertex. Only the
order between distinct coordinates is used. -/
structure Rows (p : PathHeight) (k n : Nat) where
  cut : Nat
  edge : Fin k → Nat
  fixed : ∀ i, Flat p (edge i)
  covers : ∀ e, Flat p e → ∃ j, edge j = e
  order : StrictMono edge
  C : Fin k → Fin n
  G : Fin k → Fin n
  first : ∀ i, (C i).val < cut
  last : ∀ i, cut ≤ (G i).val
  coord : Fin n → Nat
  atC : ∀ i, coord (C i) = 2*edge i+1
  atG : ∀ i, coord (G i) = 2*edge i+1
  fwd : ∀ {x y : Fin n}, x.val < cut → y.val < cut → coord x < coord y → x < y
  rev : ∀ {x y : Fin n}, cut ≤ x.val → cut ≤ y.val → coord x < coord y → y < x

/-- Classification of the physical partner of a saturated path G. A side
partner is at a different height from its attachment face. A real path dot
would have to lie on the same plateau as the path G. -/
def Eligible {p : PathHeight} (s : Rows p k n) (i : Fin k) (y : Fin n) : Prop :=
  (∃ j, y = s.C j) ∨ ∃ v, s.coord y = 2*v ∧
    ((Guarded p v ∧ p.height (s.edge i) ≠ p.height v) ∨
     (v ≤ p.length ∧ Clear p v ∧ p.height (s.edge i) = p.height v))

private theorem locate {p : PathHeight} (s : Rows p k n) {i : Fin k} {y : Fin n}
    (h : Eligible s i y) : (∃ j, y = s.C j) ∨ ∃ j,
      (s.edge i < s.edge j ∧ 2*s.edge j+1 < s.coord y) ∨
      (s.edge j < s.edge i ∧ s.coord y < 2*s.edge j+1) := by
  rcases h with fixed | ⟨v,coord,⟨guard,diff⟩ | ⟨hv,clear,eq⟩⟩
  · exact Or.inl fixed
  · obtain ⟨e,he,dir⟩ := attachment_guard p (s.fixed i) guard diff
    obtain ⟨j,rfl⟩ := s.covers e he
    exact Or.inr ⟨j,by omega⟩
  · exact (dot_height_ne p (s.fixed i) hv clear eq).elim

theorem physical_path_forced {p : PathHeight} (s : Rows p k n) (R : SecondaryStructure n)
    (sat : ∀ i, R.positionPaired (s.G i))
    (eligible : ∀ i y, PositionPartner R (s.G i) y → Eligible s i y) :
    ∀ i, PositionPartner R (s.G i) (s.C i) := by
  classical
  have cm : StrictMono s.C := fun i j h => s.fwd (s.first i) (s.first j)
    (by rw [s.atC,s.atC]; have := s.order h; omega)
  have gm : StrictAnti s.G := fun i j h => s.rev (s.last i) (s.last j)
    (by rw [s.atG,s.atG]; have := s.order h; omega)
  have between {i : Fin k} {y : Fin n} (ret : s.cut ≤ y.val)
      (partner : PositionPartner R (s.G i) y) :
      ∃ j, (s.G i < s.G j ∧ s.G j < y) ∨ (y < s.G j ∧ s.G j < s.G i) := by
    rcases locate s (eligible i y partner) with ⟨j,rfl⟩ | ⟨j,⟨a,b⟩ | ⟨a,b⟩⟩
    · have := s.first j; omega
    · exact ⟨j,Or.inr ⟨s.rev (s.last j) ret (by rw [s.atG]; exact b),
                           gm (s.order.lt_iff_lt.mp a)⟩⟩
    · exact ⟨j,Or.inl ⟨gm (s.order.lt_iff_lt.mp a),
                        s.rev ret (s.last j) (by rw [s.atG]; exact b)⟩⟩
  let isG := fun x => ∃ j, x = s.G j
  have exc := Backbone.excludes_return R s.cut isG
    (by rintro x ⟨j,rfl⟩; exact sat j) (by
      intro a ha hc inc
      rcases inc with ⟨i,hi⟩ | ⟨i,hi⟩
      · obtain ⟨j,h⟩ := between (i := i) (y := a.right) (by have := a.ordered; omega)
          ⟨a,ha,Or.inl ⟨hi.symm,rfl⟩⟩
        exact ⟨s.G j,⟨j,rfl⟩,by rw [← hi] at h; rcases h with h | h <;> have := a.ordered <;> constructor <;> omega⟩
      · obtain ⟨j,h⟩ := between (i := i) (y := a.left) hc ⟨a,ha,Or.inr ⟨hi.symm,rfl⟩⟩
        exact ⟨s.G j,⟨j,rfl⟩,by rw [← hi] at h; rcases h with h | h <;> have := a.ordered <;> constructor <;> omega⟩)
  let m := fun i => partnerOf R (s.G i) (sat i)
  have hp (i) : PositionPartner R (s.G i) (m i) := partnerOf_spec _ _ _
  have fm (i) : (m i).val < s.cut := by
    by_contra! h
    obtain ⟨a,ha,h₁,h₂⟩ := positionPartner_has_ordered_arc (hp i)
    rcases le_total (s.G i) (m i) with le | le
    · rw [min_eq_left le] at h₁
      exact exc a ha (h₁ ▸ s.last i) (Or.inl ⟨i,h₁⟩)
    · rw [min_eq_right le] at h₁
      rw [max_eq_left le] at h₂
      exact exc a ha (h₁ ▸ h) (Or.inr ⟨i,h₂⟩)
  have boundary (i j) : m i < s.G j := by have := fm i; have := s.last j; omega
  have mm : StrictMono m := by
    intro i j hij
    rcases lt_trichotomy (m i) (m j) with lt | eq | gt
    · exact lt
    · have a := positionPartner_symm (hp i)
      rw [eq] at a
      exact ((gm hij).ne (positionPartner_unique a (positionPartner_symm (hp j))).symm).elim
    · obtain ⟨a,ha,al,ar⟩ := positionPartner_has_ordered_arc (hp i)
      obtain ⟨b,hb,bl,br⟩ := positionPartner_has_ordered_arc (hp j)
      simp only [min_eq_right (boundary _ _).le,max_eq_left (boundary _ _).le] at al ar bl br
      exact (R.not_crossing hb ha (Or.inl (by rw [bl,al,br,ar]; exact ⟨gt,boundary i j,gm hij⟩))).elim
  have gap (i) := locate s (eligible i (m i) (hp i))
  have liftRight {i j : Fin k} (h : 2*s.edge j+1 < s.coord (m i)) : s.C j < m i :=
    s.fwd (s.first j) (fm i) (by rw [s.atC]; exact h)
  have liftLeft {i j : Fin k} (h : s.coord (m i) < 2*s.edge j+1) : m i < s.C j :=
    s.fwd (fm i) (s.first j) (by rw [s.atC]; exact h)
  have rigid := Backbone.ordered_rigid s.C m mm (by
    intro i h
    rcases gap i with ⟨j,eq⟩ | ⟨j,⟨a,b⟩ | ⟨a,b⟩⟩
    · exact ⟨j,cm.lt_iff_lt.mp (eq ▸ h),eq.ge⟩
    · exact ⟨j,s.order.lt_iff_lt.mp a,(liftRight b).le⟩
    · exact (lt_asymm h ((liftLeft b).trans (cm (s.order.lt_iff_lt.mp a)))).elim) (by
    intro i h
    rcases gap i with ⟨j,eq⟩ | ⟨j,⟨a,b⟩ | ⟨a,b⟩⟩
    · exact ⟨j,cm.lt_iff_lt.mp (eq ▸ h),eq.le⟩
    · exact (lt_asymm h ((cm (s.order.lt_iff_lt.mp a)).trans (liftRight b))).elim
    · exact ⟨j,s.order.lt_iff_lt.mp a,(liftLeft b).le⟩)
  exact rigid ▸ hp

#print axioms physical_path_forced
end SixPair.BackboneGuard
