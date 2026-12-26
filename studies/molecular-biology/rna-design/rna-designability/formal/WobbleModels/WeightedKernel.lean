import WobbleModels.FixedLabelKernel
import Mathlib.Tactic.Ring
namespace WeightedGap
open RNA
variable {n : Nat}

private def inside (a : Arc n) (x : Fin n) := a.left < x ∧ x < a.right

private theorem sym_weight (x y : Nucleotide) : weight x y = weight y x := by
  cases x <;> cases y <;> rfl

-- A positive edge between free sites on the same side of each retained arc
-- gives an admissible competitor with exactly the specified increase in score.
private theorem gain {T : SecondaryStructure n} {w : Sequence n} (hw : Designs w T)
    (U : Finset (Arc n)) (sub : U ⊆ T.arcs) (x y : Fin n)
    (hx : ¬ T.positionPaired x) (hxy : x ≠ y)
    (vis : ∀ a ∈ U, ¬ a.Incident x ∧ ¬ a.Incident y ∧ (inside a x ↔ inside a y))
    (pos : 0 < weight (w x) (w y)) :
    weight (w x) (w y) + ∑ a ∈ U, edge w a < score w T := by
  obtain ⟨e, ends⟩ : ∃ e : Arc n,
      (e.left = x ∧ e.right = y) ∨ (e.left = y ∧ e.right = x) := by
    rcases lt_or_gt_of_ne hxy with h | h
    · exact ⟨⟨x,y,h⟩, Or.inl ⟨rfl,rfl⟩⟩
    · exact ⟨⟨y,x,h⟩, Or.inr ⟨rfl,rfl⟩⟩
  have ew : edge w e = weight (w x) (w y) := by
    rcases ends with ⟨hl,hr⟩ | ⟨hl,hr⟩ <;> simp only [edge, hl, hr]
    exact sym_weight _ _
  have outside : e ∉ T.arcs := by
    intro he
    apply hx
    refine ⟨e, he, ?_⟩
    rcases ends with h | h
    · exact Or.inl h.1.symm
    · exact Or.inr h.2.symm
  have clear (a) (ha : a ∈ U) : ¬ e.ShareEndpoint a ∧ ¬ e.Crosses a := by
    obtain ⟨h₁,h₂,h₃⟩ := vis a ha
    unfold Arc.ShareEndpoint Arc.Incident Arc.Crosses inside at *
    rcases ends with ⟨hl,hr⟩ | ⟨hl,hr⟩ <;> rw [hl,hr] <;> constructor
    all_goals first | (rintro ⟨p,hp,hq⟩; rcases hp with rfl | rfl <;> tauto) | omega
  let R : SecondaryStructure n := {
    arcs := insert e U
    isPartialMatching := by
      intro a ha b hb hs
      rcases Finset.mem_insert.mp ha with h₁ | haU <;>
        rcases Finset.mem_insert.mp hb with h₂ | hbU
      · exact h₁.trans h₂.symm
      · subst a; exact False.elim ((clear b hbU).1 hs)
      · subst b; exact False.elim ((clear a haU).1 (Arc.shareEndpoint_symm.mp hs))
      · exact T.isPartialMatching (sub haU) (sub hbU) hs
    isNoncrossing := by
      intro a ha b hb
      rcases Finset.mem_insert.mp ha with h₁ | haU <;>
        rcases Finset.mem_insert.mp hb with h₂ | hbU
      · subst a; subst b; exact Arc.not_crosses_self _
      · subst a; exact (clear b hbU).2
      · subst b; exact fun h => (clear a haU).2 (Arc.crosses_symm.mp h)
      · exact T.isNoncrossing (sub haU) (sub hbU) }
  have hr : legal w R := by
    intro a ha
    rcases Finset.mem_insert.mp ha with rfl | ha
    · simpa only [ew] using pos
    · exact hw.1 _ (sub ha)
  have he : e ∈ R.arcs := Finset.mem_insert_self _ _
  have low := hw.2 R hr (fun h => outside (h ▸ he))
  change (∑ a ∈ insert e U, edge w a) < _ at low
  rwa [Finset.sum_insert (fun h => outside (sub h)), ew] at low

private theorem free_dot {b d g t} (K : SecondaryStructure b) {x : Fin (length b d)}
    (hx : chart b d x = .dot g t) : ¬ (transport (boundaries b d) K).positionPaired x := by
  rintro ⟨a,ha,hi⟩
  obtain ⟨e,_,rfl⟩ := Finset.mem_map.mp ha
  rcases hi with rfl | rfl <;> simp at hx

-- Boundary k lies before every dot in gap g iff k < g.
private theorem boundary_dot {b d g t} {x : Fin (length b d)} (hx : chart b d x = .dot g t)
    (k : Fin b) : boundaries b d k < x ↔ k.val < g := by
  rw [← chart_order, chart_boundary, hx]
  simp [Before, gap]

private theorem dot_boundary {b d g t} {x : Fin (length b d)} (hx : chart b d x = .dot g t)
    (k : Fin b) : x < boundaries b d k ↔ g ≤ k.val := by
  rw [← chart_order, chart_boundary, hx]
  simp [Before, gap]
  omega

private theorem dot_inside {b d g t} {x : Fin (length b d)} (hx : chart b d x = .dot g t)
    (a : Arc b) : inside (arcMap (boundaries b d) a) x ↔ a.left.val < g ∧ g ≤ a.right.val := by
  simp only [inside, mapped_left, mapped_right, boundary_dot hx, dot_boundary hx]

private theorem dot_pair_zero {b d g s t} (K : SecondaryStructure b)
    {w : Sequence (length b d)} (hw : Designs w (transport (boundaries b d) K))
    {x y : Fin (length b d)} (hx : chart b d x = .dot g s) (hy : chart b d y = .dot g t) :
    weight (w x) (w y) = 0 := by
  by_cases hxy : x = y
  · subst y
    cases w x <;> rfl
  by_contra! pos
  have free := free_dot K hx
  have free' := free_dot K hy
  let T := transport (boundaries b d) K
  have low := gain hw T.arcs (fun _ h => h) x y free hxy (by
    intro a ha
    refine ⟨fun h => free ⟨_,ha,h⟩, fun h => free' ⟨_,ha,h⟩, ?_⟩
    obtain ⟨e,_,rfl⟩ := Finset.mem_map.mp ha
    exact (dot_inside hx e).trans (dot_inside hy e).symm) (Nat.pos_of_ne_zero pos)
  change _ + score w T < score w T at low
  omega

-- For an arc other than the incident target edge, the adjacent boundary and
-- the dot are both interior or both exterior. At g=b the adjacent boundary is b-1.
private theorem beside {b d g t} {x : Fin (length b d)} (hx : chart b d x = .dot g t)
    (j : Fin b) (near : j.val = min g (b - 1)) (a : Arc b)
    (disj : ¬ a.Incident j) :
    inside (arcMap (boundaries b d) a) x ↔
      inside (arcMap (boundaries b d) a) (boundaries b d j) := by
  rw [dot_inside hx]
  simp only [inside, mapped_left, mapped_right, OrderEmbedding.lt_iff_lt]
  have hl : j.val ≠ a.left.val := fun h => disj (Or.inl (Fin.ext h))
  have hr : j.val ≠ a.right.val := fun h => disj (Or.inr (Fin.ext h))
  change _ ↔ a.left.val < j.val ∧ j.val < a.right.val
  have := a.left.isLt
  have := a.right.isLt
  omega

private theorem exchange_lt {b d g t} (K : SecondaryStructure b)
    {w : Sequence (length b d)} (hw : Designs w (transport (boundaries b d) K))
    {x : Fin (length b d)} (hx : chart b d x = .dot g t)
    (j : Fin b) (near : j.val = min g (b - 1))
    (e : Arc b) (he : e ∈ K.arcs) (hj : e.Incident j) (k : Fin b) (hk : e.Incident k) :
    weight (w x) (w (boundaries b d k)) < edge w (arcMap (boundaries b d) e) := by
  let f := boundaries b d
  let T := transport f K
  let E := arcMap f e
  have hE : E ∈ T.arcs := (target_mem f K e).mpr he
  have ep := hw.1 E hE
  by_cases pos : 0 < weight (w x) (w (f k))
  · have free := free_dot K hx
    have hxy : x ≠ f k := by
      rintro rfl
      simp [f] at hx
    have low := gain hw (T.arcs.erase E) (Finset.erase_subset _ _) x (f k) free hxy (by
      intro a ha
      obtain ⟨hne,ham⟩ := Finset.mem_erase.mp ha
      refine ⟨fun h => free ⟨a,ham,h⟩, ?_, ?_⟩
      · obtain ⟨q,hq,rfl⟩ := Finset.mem_map.mp ham
        intro h
        have hki : q.Incident k := by simpa [Arc.Incident] using h
        have eqe := K.eq_of_mem_of_incident hq he hki hk
        exact hne (congrArg (arcMap f) eqe)
      · obtain ⟨q,hq,rfl⟩ := Finset.mem_map.mp ham
        have dis (z : Fin b) (hz : e.Incident z) : ¬ q.Incident z := by
          intro h
          exact hne (congrArg (arcMap f) (K.eq_of_mem_of_incident hq he h hz))
        apply (beside hx j near q (dis j hj)).trans
        simp only [inside, mapped_left, mapped_right, OrderEmbedding.lt_iff_lt, f]
        have nc := K.isNoncrossing he hq
        have dl := dis e.left e.incident_left
        have dr := dis e.right e.incident_right
        have ord := e.ordered
        unfold Arc.Incident Arc.Crosses at *
        rcases hj with rfl | rfl <;> rcases hk with rfl | rfl <;> omega) pos
    have sum := Finset.sum_erase_add _ (edge w) hE
    change _ + ∑ a ∈ T.arcs.erase E, edge w a < ∑ a ∈ T.arcs, edge w a at low
    change weight (w x) (w (f k)) < edge w E
    omega
  · change weight (w x) (w (f k)) < edge w E
    omega

theorem designer_homogeneous {b d} (K : SecondaryStructure b) (perfect : ∀ j, K.positionPaired j)
    (nonempty : K.arcs.Nonempty) (w : Sequence (length b d))
    (hw : Designs w (transport (boundaries b d) K)) : Homogeneous w := by
  intro g
  by_cases has : ∃ x t, chart b d x = .dot g t
  · obtain ⟨x,t,hx⟩ := has
    refine ⟨w x, ?_⟩
    intro y s hy
    obtain ⟨a,_⟩ := nonempty
    have hb := a.left.isLt
    let j : Fin b := ⟨min g (b - 1), by omega⟩
    obtain ⟨e,he,hj⟩ := perfect j
    let f := boundaries b d
    apply equal_dots_of_no_exchanges (w (f e.left)) (w (f e.right))
    · exact exchange_lt K hw hy j rfl e he hj _ e.incident_left
    · exact exchange_lt K hw hy j rfl e he hj _ e.incident_right
    · exact exchange_lt K hw hx j rfl e he hj _ e.incident_left
    · exact exchange_lt K hw hx j rfl e he hj _ e.incident_right
    · exact dot_pair_zero K hw hy hx
  · exact ⟨.A, fun i t hi => False.elim (has ⟨i,t,hi⟩)⟩

theorem weighted_gap_kernel {b} (K : SecondaryStructure b) (perfect : ∀ j, K.positionPaired j)
    (d : Nat → Nat) :
    (∃ w, Designs w (transport (boundaries b d) K)) ↔
    ∃ v, Designs v (transport (boundaries b (clipped d (2 * K.arcs.card))) K) :=
  existential_kernel_of_homogeneity d K (fun hk => designer_homogeneous K perfect hk)

private theorem count_endpoints {b} (K : SecondaryStructure b) (perfect : ∀ j, K.positionPaired j) :
    b = 2 * K.arcs.card := by
  let endpoint : ↥K.arcs × Bool → Fin b := fun (a,k) => if k then a.val.right else a.val.left
  have inc (z : ↥K.arcs × Bool) : z.1.val.Incident (endpoint z) := by
    rcases z with ⟨a, k⟩
    cases k <;> simp [endpoint]
  have bij : Function.Bijective endpoint := by
    constructor
    · rintro ⟨a,k⟩ ⟨a',k'⟩ he
      have hi := inc (a,k)
      rw [he] at hi
      have ha := K.eq_of_mem_of_incident a.property a'.property hi (inc (a',k'))
      obtain rfl : a = a' := Subtype.ext ha
      cases k <;> cases k' <;> simp_all [endpoint]
    · intro j
      obtain ⟨a,ha,hl | hr⟩ := perfect j
      · exact ⟨(⟨a,ha⟩,false), hl.symm⟩
      · exact ⟨(⟨a,ha⟩,true), hr.symm⟩
  have eqn := Fintype.card_congr (Equiv.ofBijective endpoint bij)
  simpa [Nat.mul_comm] using eqn.symm

theorem clipped_length_bound {b} (K : SecondaryStructure b) (perfect : ∀ j, K.positionPaired j)
    (d : Nat → Nat) : length b (clipped d (2 * K.arcs.card)) ≤
      4 * K.arcs.card ^ 2 + 4 * K.arcs.card := by
  let s := 2 * K.arcs.card
  have hs (g : Nat) : start (clipped d s) g ≤ g * (s+1) := by
    induction g with
    | zero => simp [start]
    | succ g ih =>
      rw [start, Nat.succ_mul]
      have hcap : clipped d s g ≤ s := min_le_right _ _
      omega
  calc
    length b (clipped d s) ≤ b * (s+1) + s :=
      Nat.add_le_add (hs b) (min_le_right _ _)
    _ = s * (s+1) + s := congrArg (fun z => z * (s+1) + s) (count_endpoints K perfect)
    _ = _ := by dsimp [s]; ring

-- Using an inner boundary for the final gap of (()). leaves an outer crossing.
example : ¬ Arc.Crosses (n := 5) ⟨0,3,by decide⟩ ⟨1,2,by decide⟩ ∧
    Arc.Crosses (n := 5) ⟨0,3,by decide⟩ ⟨1,4,by decide⟩ := by decide

#print axioms clipped_length_bound
#print axioms designer_homogeneous
#print axioms weighted_gap_kernel
end WeightedGap
