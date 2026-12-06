import WobbleModels.WeightedTransport
namespace WeightedGap
open RNA

-- Gap g starts immediately after the preceding skeleton boundary.
def start (d : Nat → Nat) : Nat → Nat
  | 0 => 0
  | g + 1 => start d g + d g + 1

def length (b : Nat) (d : Nat → Nat) := start d b + d b

def index (d : Nat → Nat) : Site → Nat
  | .dot g t => start d g + t
  | .boundary g => start d g + d g

theorem start_mono (d : Nat → Nat) : StrictMono (start d) := by
  apply strictMono_nat_of_lt_succ
  intro g
  simp [start]
  omega

theorem index_interval {b d x} (h : InLayout b d x) :
    start d (gap x) ≤ index d x ∧ index d x < start d (gap x + 1) := by
  cases x <;> simp [InLayout, index, gap, start] at *
  omega

theorem index_before {b d x y} (hx : InLayout b d x) (hy : InLayout b d y)
    (h : Before x y) : index d x < index d y := by
  rcases h with hg | ⟨hg, k⟩
  · exact lt_of_lt_of_le (index_interval hx).2
      ((start_mono d).monotone (Nat.succ_le_of_lt hg) |>.trans (index_interval hy).1)
  · cases x <;> cases y <;> simp_all [gap, index, InLayout]

private theorem site_tri (x y : Site) : Before x y ∨ x = y ∨ Before y x := by
  cases x <;> cases y <;> simp [Before, gap] <;> omega

theorem index_inj {b d x y} (hx : InLayout b d x) (hy : InLayout b d y)
    (h : index d x = index d y) : x = y := by
  rcases site_tri x y with hxy | he | hyx
  · exact False.elim ((index_before hx hy hxy).ne h)
  · exact he
  · exact False.elim ((index_before hy hx hyx).ne h.symm)

theorem index_lt_length {b d x} (hx : InLayout b d x) : index d x < length b d := by
  have early (g : Nat) (hg : g < b) : start d (g+1) ≤ start d b :=
    (start_mono d).monotone hg
  have hi := (index_interval hx).2
  cases x with
  | boundary g =>
    have := early g hx
    simp [gap, index, length] at *
    omega
  | dot g t =>
    obtain ⟨hg,ht⟩ := hx
    rcases lt_or_eq_of_le hg with h | rfl
    · have := early g h
      simp [gap, index, length] at *
      omega
    · simp [index, length, ht]

theorem index_surj (b : Nat) (d : Nat → Nat) (i : Nat) (hi : i < length b d) :
    ∃ x, InLayout b d x ∧ index d x = i := by
  induction b with
  | zero =>
    exact ⟨.dot 0 i, ⟨by decide, by simpa [length, start] using hi⟩, by simp [index, start]⟩
  | succ b ih =>
    by_cases h : i < length b d
    · obtain ⟨x,hx,he⟩ := ih h
      refine ⟨x, ?_, he⟩
      cases x <;> simp [InLayout] at * <;> omega
    · by_cases he : i = length b d
      · exact ⟨.boundary b, Nat.lt_succ_self _, he.symm⟩
      · refine ⟨.dot (b+1) (i-start d (b+1)), ⟨le_rfl, ?_⟩, ?_⟩ <;>
          simp [length, start, index] at * <;> omega

noncomputable def chart (b : Nat) (d : Nat → Nat) (i : Fin (length b d)) : Site :=
  (index_surj b d i i.isLt).choose

theorem chart_spec {b d} (i : Fin (length b d)) :
    InLayout b d (chart b d i) ∧ index d (chart b d i) = i :=
  (index_surj b d i i.isLt).choose_spec

theorem chart_at {b d x} (hx : InLayout b d x) :
    chart b d ⟨index d x, index_lt_length hx⟩ = x :=
  index_inj (chart_spec _).1 hx (chart_spec _).2

theorem chart_covers {b d x} (hx : InLayout b d x) : ∃ i, chart b d i = x :=
  ⟨_, chart_at hx⟩

theorem chart_order {b d} (i j : Fin (length b d)) :
    Before (chart b d i) (chart b d j) ↔ i < j := by
  have hi := chart_spec i
  have hj := chart_spec j
  constructor
  · intro h
    have := index_before hi.1 hj.1 h
    exact show i.val < j.val by omega
  · intro h
    rcases site_tri (chart b d i) (chart b d j) with hh | he | hh
    · exact hh
    · rw [he] at hi
      have := Fin.lt_def.mp h
      omega
    · have := index_before hj.1 hi.1 hh
      have := Fin.lt_def.mp h
      omega

def boundaries (b : Nat) (d : Nat → Nat) : Fin b ↪o Fin (length b d) :=
  OrderEmbedding.ofStrictMono
    (fun i => ⟨index d (.boundary i), index_lt_length (x := .boundary i) i.isLt⟩)
    (fun i j h => index_before (b := b) (x := .boundary i) (y := .boundary j)
      i.isLt j.isLt (Or.inl h))

@[simp] theorem chart_boundary {b d} (i : Fin b) :
    chart b d (boundaries b d i) = .boundary i := chart_at (x := .boundary i) i.isLt

def skeletonEdge {b} (K : SecondaryStructure b) (i j : Nat) : Prop :=
  ∃ a ∈ K.arcs, a.left.val = i ∧ a.right.val = j

theorem layout_target {b d} (K : SecondaryStructure b) (a : Arc (length b d)) :
    a ∈ (transport (boundaries b d) K).arcs ↔
      TargetEdge (skeletonEdge K) (chart b d a.left) (chart b d a.right) := by
  constructor
  · intro ha
    obtain ⟨e,he,rfl⟩ := Finset.mem_map.mp ha
    simp only [mapped_left, mapped_right, chart_boundary, TargetEdge]
    exact ⟨e, he, rfl, rfl⟩
  · intro h
    cases hl : chart b d a.left with
    | dot => simp [hl, TargetEdge] at h
    | boundary i =>
      cases hr : chart b d a.right with
      | dot => simp [hl, hr, TargetEdge] at h
      | boundary j =>
        rw [hl, hr] at h
        obtain ⟨e,he,rfl,rfl⟩ := h
        apply Finset.mem_map.mpr
        refine ⟨e, he, Arc.ext (Fin.ext ?_) (Fin.ext ?_)⟩
        · change index d (.boundary e.left) = a.left.val
          simpa only [hl] using (chart_spec a.left).2
        · change index d (.boundary e.right) = a.right.val
          simpa only [hr] using (chart_spec a.right).2

-- Inclusion of the shorter layout without changing any retained gap slot.
noncomputable def inclusion {b : Nat} (d e : Nat → Nat) (h : ∀ g ≤ b, d g ≤ e g) :
    Fin (length b d) ↪o Fin (length b e) := by
  have valid (i : Fin (length b d)) : InLayout b e (chart b d i) := by
    have hv := (chart_spec i).1
    cases hz : chart b d i with
    | boundary => rwa [hz] at hv
    | dot g t => rw [hz] at hv; exact ⟨hv.1, lt_of_lt_of_le hv.2 (h g hv.1)⟩
  exact OrderEmbedding.ofStrictMono
    (fun i => ⟨_, index_lt_length (valid i)⟩)
    (fun i j hij => index_before (valid i) (valid j) ((chart_order i j).mpr hij))

@[simp] theorem chart_inclusion {b : Nat} {d e : Nat → Nat}
    (h : ∀ g ≤ b, d g ≤ e g) (i : Fin (length b d)) :
    chart b e (inclusion d e h i) = chart b d i := by
  apply index_inj (chart_spec _).1 (b := b) (d := e)
  · have hv := (chart_spec i).1
    cases hz : chart b d i with
    | boundary => rwa [hz] at hv
    | dot g t => rw [hz] at hv; exact ⟨hv.1, lt_of_lt_of_le hv.2 (h g hv.1)⟩
  · exact (chart_spec (inclusion d e h i)).2

theorem inclusion_target {b : Nat} {d e : Nat → Nat}
    (h : ∀ g ≤ b, d g ≤ e g) (K : SecondaryStructure b) :
    transport (inclusion d e h) (transport (boundaries b d) K) = transport (boundaries b e) K := by
  have hb (i : Fin b) : inclusion d e h (boundaries b d i) = boundaries b e i := by
    apply Fin.ext
    change index e (chart b d (boundaries b d i)) = index e (.boundary i)
    rw [chart_boundary]
  have arc (a : Arc b) : arcMap (inclusion d e h) (arcMap (boundaries b d) a) =
      arcMap (boundaries b e) a := Arc.ext (hb _) (hb _)
  apply SecondaryStructure.ext
  ext a
  change a ∈ ((K.arcs.map _).map _) ↔ a ∈ K.arcs.map _
  simp [Finset.mem_map, arc]

theorem layout_deletion {b : Nat} {d e : Nat → Nat}
    (h : ∀ g ≤ b, d g ≤ e g) (K : SecondaryStructure b)
    (w : Sequence (length b e)) (hw : Designs w (transport (boundaries b e) K)) :
    Designs (fun i => w (inclusion d e h i)) (transport (boundaries b d) K) := by
  rw [← inclusion_target h] at hw
  exact delete_dots _ _ _ hw

-- Empty layout, one all-dot gap, and an empty middle gap between asymmetric exteriors.
example : length 0 (fun _ => 0) = 0 := rfl
example : length 0 (fun _ => 3) = 3 := rfl
private def sample : Nat → Nat | 0 => 2 | 2 => 1 | _ => 0
example : length 2 sample = 5 ∧ index sample (.boundary 0) = 2 ∧
    index sample (.boundary 1) = 3 ∧ index sample (.dot 2 0) = 4 := by decide
example : ¬ InLayout 2 sample (.boundary 2) ∧ ¬ InLayout 2 sample (.dot 1 0) := by
  simp [InLayout, sample]

#print axioms layout_deletion
#print axioms chart_spec
#print axioms chart_covers
#print axioms chart_order
#print axioms layout_target
end WeightedGap
