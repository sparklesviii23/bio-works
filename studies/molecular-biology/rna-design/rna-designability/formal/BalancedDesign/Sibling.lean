import BalancedDesign.HairpinDesign
/-!
# Two sibling hairpins: unique balanced bounded-run designs

Target (strict Watson–Crick, adjacent pairs allowed): two hairpins side by side in the
exterior loop, `hairpin p m` on positions `[0, P)` and `hairpin q k` on `[P, P+Q)` where
`P = p+m+p`, `Q = q+k+q`.

Word: the first hairpin uses `hairpinWord p m`; the second is the *reversal* of
`hairpinWord q k`, so its U/G strand is the opening strand.  The U/G sites form the single
interval `I = [p+m, P+q)`, of size `p+q` = number of target pairs, and every compatible arc
joins an `I` site to a non-`I` site.  Uniqueness is proved with `unique_of_ranked_cover`,
slot = the `I`-endpoint.
-/
namespace RNA.Balanced.Cover
open RNA

def sibWord (p m q k : Nat) (i : Fin (p+m+p+(q+k+q))) : Nucleotide :=
  if i.val < p then opening i.val
  else if i.val < p+m then opening p
  else if i.val < p+m+p then (opening (p+m+p-1-i.val)).comp
  else if i.val < p+m+p+q then (opening (i.val-(p+m+p))).comp
  else if i.val < p+m+p+q+k then opening q
  else opening (p+m+p+(q+k+q)-1-i.val)

section letters
variable {p m q k : Nat} (i : Fin (p+m+p+(q+k+q)))

theorem sw_open₁ (h : i.val < p) : sibWord p m q k i = opening i.val := by
  unfold sibWord; split_ifs <;> first | rfl | omega
theorem sw_loop₁ (h1 : p ≤ i.val) (h2 : i.val < p+m) : sibWord p m q k i = opening p := by
  unfold sibWord; split_ifs <;> first | rfl | omega
theorem sw_close₁ (h1 : p+m ≤ i.val) (h2 : i.val < p+m+p) :
    sibWord p m q k i = (opening (p+m+p-1-i.val)).comp := by
  unfold sibWord; split_ifs <;> first | rfl | omega
theorem sw_open₂ (h1 : p+m+p ≤ i.val) (h2 : i.val < p+m+p+q) :
    sibWord p m q k i = (opening (i.val-(p+m+p))).comp := by
  unfold sibWord; split_ifs <;> first | rfl | omega
theorem sw_loop₂ (h1 : p+m+p+q ≤ i.val) (h2 : i.val < p+m+p+q+k) :
    sibWord p m q k i = opening q := by
  unfold sibWord; split_ifs <;> first | rfl | omega
theorem sw_close₂ (h1 : p+m+p+q+k ≤ i.val) :
    sibWord p m q k i = opening (p+m+p+(q+k+q)-1-i.val) := by
  unfold sibWord; split_ifs <;> first | rfl | omega
end letters

/-- U/G letter class. -/
def isR : Nucleotide → Bool
  | .U | .G => true
  | _ => false

theorem isR_comp (x : Nucleotide) : isR x.comp = !isR x := by cases x <;> rfl
theorem isR_opening (i : Nat) : isR (opening i) = false := by unfold opening; split_ifs <;> rfl
theorem opening_ne_succ (i : Nat) : opening i ≠ opening (i+1) := by
  unfold opening; split_ifs <;> first | decide | omega
theorem comp_inj {x y : Nucleotide} (h : x.comp = y.comp) : x = y := by
  have := congrArg Nucleotide.comp h
  rwa [Nucleotide.comp_comp, Nucleotide.comp_comp] at this

theorem sib_class {p m q k : Nat} (i : Fin (p+m+p+(q+k+q))) :
    isR (sibWord p m q k i) = decide (p+m ≤ i.val ∧ i.val < p+m+p+q) := by
  unfold sibWord
  split_ifs <;> simp only [isR_comp, isR_opening, Bool.not_false] <;> symm <;>
    simp only [decide_eq_true_eq, decide_eq_false_iff_not] <;> omega

/-- Every compatible arc joins the U/G interval `I = [p+m, P+q)` to its complement. -/
theorem sib_cls {p m q k : Nat} (a : Arc (p+m+p+(q+k+q)))
    (h : Compatible (sibWord p m q k a.left) (sibWord p m q k a.right)) :
    (a.left.val < p+m ∧ p+m ≤ a.right.val ∧ a.right.val < p+m+p+q) ∨
    (p+m ≤ a.left.val ∧ a.left.val < p+m+p+q ∧ p+m+p+q ≤ a.right.val) := by
  have ord := a.ordered
  change a.left.val < a.right.val at ord
  have e := congrArg isR h
  rw [isR_comp, sib_class, sib_class] at e
  by_cases hl : p+m ≤ a.left.val ∧ a.left.val < p+m+p+q <;>
    by_cases hr : p+m ≤ a.right.val ∧ a.right.val < p+m+p+q <;>
    simp only [hl, hr, decide_true, decide_false, Bool.not_true, Bool.not_false] at e <;>
    first | exact absurd e (by decide) | omega

def sibArc₁ (p m q k : Nat) (i : Fin p) : Arc (p+m+p+(q+k+q)) :=
  ⟨⟨i.val, by omega⟩, ⟨p+m+p-1-i.val, by omega⟩, by change i.val < p+m+p-1-i.val; omega⟩

def sibArc₂ (p m q k : Nat) (j : Fin q) : Arc (p+m+p+(q+k+q)) :=
  ⟨⟨p+m+p+j.val, by omega⟩, ⟨p+m+p+(q+k+q)-1-j.val, by omega⟩,
    by change p+m+p+j.val < p+m+p+(q+k+q)-1-j.val; omega⟩

/-- Arithmetic description of the target arcs. -/
def sibTarget (p m q k : Nat) (a : Arc (p+m+p+(q+k+q))) : Prop :=
  (a.left.val < p ∧ a.left.val + a.right.val + 1 = p+m+p) ∨
  (p+m+p ≤ a.left.val ∧ a.left.val < p+m+p+q ∧
    a.left.val + a.right.val + 1 = p+m+p+(p+m+p+(q+k+q)))

theorem sibArcs_iff (p m q k : Nat) (a : Arc (p+m+p+(q+k+q))) :
    a ∈ (Finset.univ.image (sibArc₁ p m q k) ∪ Finset.univ.image (sibArc₂ p m q k)) ↔
      sibTarget p m q k a := by
  have ord := a.ordered
  change a.left.val < a.right.val at ord
  have rlt := a.right.isLt
  constructor
  · intro h
    rcases Finset.mem_union.mp h with h|h
    · obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp h
      left; simp only [sibArc₁]; omega
    · obtain ⟨j,_,rfl⟩ := Finset.mem_image.mp h
      right; simp only [sibArc₂]; omega
  · rintro (⟨h1,h2⟩|⟨h1,h2,h3⟩)
    · refine Finset.mem_union_left _ (Finset.mem_image.mpr ⟨⟨a.left.val,h1⟩, Finset.mem_univ _, ?_⟩)
      apply Arc.ext <;> apply Fin.ext <;> (try simp only [sibArc₁]) <;> omega
    · refine Finset.mem_union_right _
        (Finset.mem_image.mpr ⟨⟨a.left.val-(p+m+p),by omega⟩, Finset.mem_univ _, ?_⟩)
      apply Arc.ext <;> apply Fin.ext <;> (try simp only [sibArc₂]) <;> omega

/-- Value-level consequences of `coexist` for two arcs. -/
theorem coexist_vals {n : Nat} {a b : Arc n} (co : coexist a b) :
    a = b ∨ (a.left.val ≠ b.left.val ∧ a.left.val ≠ b.right.val ∧
      a.right.val ≠ b.left.val ∧ a.right.val ≠ b.right.val ∧
      ¬ (a.left.val < b.left.val ∧ b.left.val < a.right.val ∧ a.right.val < b.right.val) ∧
      ¬ (b.left.val < a.left.val ∧ a.left.val < b.right.val ∧ b.right.val < a.right.val)) := by
  rcases co with e|⟨dis,cross⟩
  · exact Or.inl e
  right
  have d1 : a.left.val ≠ b.left.val := fun e => dis ⟨a.left, Or.inl rfl, Or.inl (Fin.ext e)⟩
  have d2 : a.left.val ≠ b.right.val := fun e => dis ⟨a.left, Or.inl rfl, Or.inr (Fin.ext e)⟩
  have d3 : a.right.val ≠ b.left.val := fun e => dis ⟨a.right, Or.inr rfl, Or.inl (Fin.ext e)⟩
  have d4 : a.right.val ≠ b.right.val := fun e => dis ⟨a.right, Or.inr rfl, Or.inr (Fin.ext e)⟩
  simp only [Arc.Crosses, Fin.lt_def, not_or] at cross
  exact ⟨d1,d2,d3,d4,cross.1,cross.2⟩

def sib (p m q k : Nat) : SecondaryStructure (p+m+p+(q+k+q)) where
  arcs := Finset.univ.image (sibArc₁ p m q k) ∪ Finset.univ.image (sibArc₂ p m q k)
  isPartialMatching := by
    intro a ha b hb hit
    rw [sibArcs_iff] at ha hb
    obtain ⟨x,hx,hy⟩ := hit
    have oa := a.ordered; have ob := b.ordered
    change a.left.val < a.right.val at oa
    change b.left.val < b.right.val at ob
    have hx' : x.val = a.left.val ∨ x.val = a.right.val := by
      rcases hx with h|h <;> simp [h]
    have hy' : x.val = b.left.val ∨ x.val = b.right.val := by
      rcases hy with h|h <;> simp [h]
    unfold sibTarget at ha hb
    apply Arc.ext <;> apply Fin.ext <;> omega
  isNoncrossing := by
    intro a ha b hb
    rw [sibArcs_iff] at ha hb
    have oa := a.ordered; have ob := b.ordered
    change a.left.val < a.right.val at oa
    change b.left.val < b.right.val at ob
    simp only [Arc.Crosses, Fin.lt_def]
    unfold sibTarget at ha hb
    omega

theorem mem_sib (p m q k : Nat) (a : Arc (p+m+p+(q+k+q))) :
    a ∈ (sib p m q k).arcs ↔ sibTarget p m q k a := sibArcs_iff p m q k a

theorem sib_compatible (p m q k : Nat) : StructureCompatible (sibWord p m q k) (sib p m q k) := by
  intro a ha
  rw [mem_sib] at ha
  have oa := a.ordered
  change a.left.val < a.right.val at oa
  have rlt := a.right.isLt
  unfold Compatible
  rcases ha with ⟨h1,h2⟩|⟨h1,h2,h3⟩
  · rw [sw_open₁ a.left h1, sw_close₁ a.right (by omega) (by omega),
      show p+m+p-1-a.right.val = a.left.val by omega]
  · rw [sw_open₂ a.left h1 h2, sw_close₂ a.right (by omega), Nucleotide.comp_comp,
      show p+m+p+(q+k+q)-1-a.right.val = a.left.val-(p+m+p) by omega]

theorem sib_pairCount (p m q k : Nat) : pairCount (sib p m q k) = p+q := by
  unfold pairCount sib
  rw [Finset.card_union_of_disjoint, Finset.card_image_of_injective,
    Finset.card_image_of_injective]
  · simp
  · intro a b e
    have := congrArg (fun x => x.left.val) e
    simp only [sibArc₂] at this
    exact Fin.ext (by omega)
  · intro a b e
    exact Fin.ext (congrArg (fun x => x.left.val) e)
  · rw [Finset.disjoint_left]
    intro a h1 h2
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp h1
    obtain ⟨j,_,e⟩ := Finset.mem_image.mp h2
    have := congrArg (fun x => x.left.val) e
    simp only [sibArc₁, sibArc₂] at this
    omega

/-- The `I`-endpoint (U/G endpoint) of an arc. -/
def sibR (p m q k : Nat) (a : Arc (p+m+p+(q+k+q))) : Nat :=
  if p+m ≤ a.left.val ∧ a.left.val < p+m+p+q then a.left.val else a.right.val

def sibSlot (p m q k : Nat) (h : 0 < p+q) (a : Arc (p+m+p+(q+k+q))) : Fin (p+q) :=
  ⟨(sibR p m q k a - (p+m)) % (p+q), Nat.mod_lt _ h⟩

/-- Narrow arcs: distance to the loop terminal; wide arcs: offset `p+q` plus distance to the
end of their block. -/
def sibRank (p m q k : Nat) (a : Arc (p+m+p+(q+k+q))) : Nat :=
  if p+m ≤ a.left.val ∧ a.left.val < p+m+p+q then
    (if p+m+p+(p+m+p+(q+k+q)) < a.left.val + a.right.val + 1
      then (p+q) + (a.left.val - (p+m)) else p+m+p+q-1-a.left.val)
  else
    (if a.left.val + a.right.val + 1 < p+m+p
      then (p+q) + (p+m+p+q-1-a.right.val) else a.right.val - (p+m))

theorem sib_slot_val {p m q k : Nat} (h : 0 < p+q) (a : Arc (p+m+p+(q+k+q)))
    (ha : Compatible (sibWord p m q k a.left) (sibWord p m q k a.right)) :
    (sibSlot p m q k h a).val + (p+m) = sibR p m q k a := by
  have c := sib_cls a ha
  change (sibR p m q k a - (p+m)) % (p+q) + (p+m) = sibR p m q k a
  unfold sibR
  split_ifs with hl
  · rw [Nat.mod_eq_of_lt (by omega)]; omega
  · rw [Nat.mod_eq_of_lt (by omega)]; omega

theorem sib_unique (p m q k : Nat) (hp : 0 < p) (hq : 0 < q) :
    UniqueDesigns (sibWord p m q k) (sib p m q k) := by
  have hpq : 0 < p+q := by omega
  apply unique_of_ranked_cover (p := p+q) (slot := sibSlot p m q k hpq) (rank := sibRank p m q k)
    (sib_compatible p m q k) (sib_pairCount p m q k)
  · -- exclusivity
    intro a b ha hb co eq
    have sa := sib_slot_val hpq a ha
    have sb := sib_slot_val hpq b hb
    have e := congrArg Fin.val eq
    rcases coexist_vals co with h|⟨d1,d2,d3,d4,_,_⟩
    · exact h
    · exfalso
      have ca := sib_cls a ha
      have cb := sib_cls b hb
      unfold sibR at sa sb
      split_ifs at sa sb <;> omega
  · -- pruning
    intro a ha bad
    rw [mem_sib] at bad
    unfold sibTarget at bad
    have ca := sib_cls a ha
    have oa := a.ordered
    change a.left.val < a.right.val at oa
    have nl := a.right.isLt
    rcases ca with ⟨l1,l2,l3⟩|⟨l1,l2,l3⟩
    · -- left-going: the U/G endpoint is a.right
      have notI : ¬ (p+m ≤ a.left.val ∧ a.left.val < p+m+p+q) := by omega
      by_cases wide : a.left.val + a.right.val + 1 < p+m+p
      · refine ⟨⟨a.right.val + 1 - (p+m), by omega⟩, ?_⟩
        intro b hb sb co
        have sv := sib_slot_val hpq b hb
        rw [sb] at sv
        change a.right.val + 1 - (p+m) + (p+m) = sibR p m q k b at sv
        have cb := sib_cls b hb
        have ob := b.ordered
        change b.left.val < b.right.val at ob
        rcases coexist_vals co with rfl|⟨d1,d2,d3,d4,x1,x2⟩
        · unfold sibR at sv; rw [if_neg notI] at sv; omega
        unfold sibR at sv
        constructor
        · rw [mem_sib]; unfold sibTarget
          split_ifs at sv <;> omega
        · unfold sibRank
          rw [if_neg notI, if_pos wide]
          split_ifs at sv ⊢ <;> omega
      · have notfirst : p+m < a.right.val := by
          by_contra! first
          have hc : sibWord p m q k a.right = (sibWord p m q k a.left).comp := ha
          rw [sw_close₁ a.right (by omega) (by omega), sw_loop₁ a.left (by omega) (by omega)] at hc
          have o := opening_ne_succ (p-1)
          rw [show p-1+1 = p by omega] at o
          rw [show p+m+p-1-a.right.val = p-1 by omega] at hc
          exact o (comp_inj hc)
        refine ⟨⟨a.right.val - 1 - (p+m), by omega⟩, ?_⟩
        intro b hb sb co
        have sv := sib_slot_val hpq b hb
        rw [sb] at sv
        change a.right.val - 1 - (p+m) + (p+m) = sibR p m q k b at sv
        have cb := sib_cls b hb
        have ob := b.ordered
        change b.left.val < b.right.val at ob
        rcases coexist_vals co with rfl|⟨d1,d2,d3,d4,x1,x2⟩
        · unfold sibR at sv; rw [if_neg notI] at sv; omega
        unfold sibR at sv
        constructor
        · rw [mem_sib]; unfold sibTarget
          split_ifs at sv <;> omega
        · unfold sibRank
          rw [if_neg notI, if_neg wide]
          split_ifs at sv ⊢ <;> omega
    · -- right-going: the U/G endpoint is a.left
      have isI : p+m ≤ a.left.val ∧ a.left.val < p+m+p+q := ⟨l1,l2⟩
      by_cases wide : p+m+p+(p+m+p+(q+k+q)) < a.left.val + a.right.val + 1
      · refine ⟨⟨a.left.val - 1 - (p+m), by omega⟩, ?_⟩
        intro b hb sb co
        have sv := sib_slot_val hpq b hb
        rw [sb] at sv
        change a.left.val - 1 - (p+m) + (p+m) = sibR p m q k b at sv
        have cb := sib_cls b hb
        have ob := b.ordered
        change b.left.val < b.right.val at ob
        rcases coexist_vals co with rfl|⟨d1,d2,d3,d4,x1,x2⟩
        · unfold sibR at sv; rw [if_pos isI] at sv; omega
        unfold sibR at sv
        constructor
        · rw [mem_sib]; unfold sibTarget
          split_ifs at sv <;> omega
        · unfold sibRank
          rw [if_pos isI, if_pos wide]
          split_ifs at sv ⊢ <;> omega
      · have notlast : a.left.val + 1 < p+m+p+q := by
          by_contra! last
          have hc : sibWord p m q k a.right = (sibWord p m q k a.left).comp := ha
          have narrow : a.left.val + a.right.val + 1 < p+m+p+(p+m+p+(q+k+q)) := by
            by_contra! h; apply bad; right; omega
          rw [sw_loop₂ a.right (by omega) (by omega), sw_open₂ a.left (by omega) (by omega),
            Nucleotide.comp_comp, show a.left.val-(p+m+p) = q-1 by omega] at hc
          have o := opening_ne_succ (q-1)
          rw [show q-1+1 = q by omega] at o
          exact o hc.symm
        refine ⟨⟨a.left.val + 1 - (p+m), by omega⟩, ?_⟩
        intro b hb sb co
        have sv := sib_slot_val hpq b hb
        rw [sb] at sv
        change a.left.val + 1 - (p+m) + (p+m) = sibR p m q k b at sv
        have cb := sib_cls b hb
        have ob := b.ordered
        change b.left.val < b.right.val at ob
        rcases coexist_vals co with rfl|⟨d1,d2,d3,d4,x1,x2⟩
        · unfold sibR at sv; rw [if_pos isI] at sv; omega
        unfold sibR at sv
        constructor
        · rw [mem_sib]; unfold sibTarget
          split_ifs at sv <;> omega
        · unfold sibRank
          rw [if_pos isI, if_neg wide]
          split_ifs at sv ⊢ <;> omega

/-! ## GC content -/

theorem sib_left_part (p m q k : Nat) (i : Fin (p+m+p)) :
    sibWord p m q k (Fin.castAdd (q+k+q) i) = hairpinWord p m i := by
  have hi := i.isLt
  unfold sibWord hairpinWord
  simp only [Fin.coe_castAdd]
  split_ifs <;> first | rfl | omega

theorem sib_right_part (p m q k : Nat) (j : Fin (q+k+q)) :
    sibWord p m q k (Fin.natAdd (p+m+p) j) = hairpinWord q k (Fin.revPerm j) := by
  have hj := j.isLt
  unfold sibWord hairpinWord
  simp only [Fin.coe_natAdd, Fin.revPerm_apply, Fin.val_rev]
  split_ifs <;> first | rfl | omega | (congr 2; omega) | (congr 1; omega)

theorem sib_gc (p m q k : Nat) :
    (∑ i, gc (sibWord p m q k i)) = (2*(p/2) + m*(p%2)) + (2*(q/2) + k*(q%2)) := by
  rw [Fin.sum_univ_add]
  simp only [sib_left_part, sib_right_part]
  rw [Equiv.sum_comp Fin.revPerm (fun j => gc (hairpinWord q k j)), hairpin_gc, hairpin_gc]

theorem sib_balance_iff (p m q k : Nat) :
    balanced (sibWord p m q k) ↔
      2*(p+m+p+(q+k+q)) ≤ 5*((2*(p/2) + m*(p%2)) + (2*(q/2) + k*(q%2))) ∧
      5*((2*(p/2) + m*(p%2)) + (2*(q/2) + k*(q%2))) ≤ 3*(p+m+p+(q+k+q)) := by
  rw [balanced, sib_gc]

/-! ## Homopolymer runs -/

/-- Adjacent equal letters occur only inside a loop or at the U-U junction `(P-1, P)`. -/
theorem sib_adjacent_equal {p m q k : Nat} (hp : 0 < p) (hq : 0 < q)
    {i j : Fin (p+m+p+(q+k+q))} (adj : i.val + 1 = j.val)
    (eq : sibWord p m q k i = sibWord p m q k j) :
    (p ≤ i.val ∧ j.val < p+m) ∨ j.val = p+m+p ∨ (p+m+p+q ≤ i.val ∧ j.val < p+m+p+q+k) := by
  have cls := congrArg isR eq
  rw [sib_class, sib_class] at cls
  have hj := j.isLt
  by_contra! bad
  -- both sites lie on the same side of the U/G interval
  have same : (p+m ≤ i.val ∧ i.val < p+m+p+q) ↔ (p+m ≤ j.val ∧ j.val < p+m+p+q) := by
    by_cases h1 : p+m ≤ i.val ∧ i.val < p+m+p+q <;>
      by_cases h2 : p+m ≤ j.val ∧ j.val < p+m+p+q <;>
      simp only [h1, h2, decide_true, decide_false] at cls <;>
      first | exact absurd cls (by decide) | tauto
  have ne := opening_ne_succ
  by_cases r1 : j.val < p
  · rw [sw_open₁ i (by omega), sw_open₁ j r1, ← adj] at eq; exact ne _ eq
  by_cases r2 : j.val = p
  · by_cases hm : 0 < m
    · rw [sw_open₁ i (by omega), sw_loop₁ j (by omega) (by omega), show i.val = p-1 by omega] at eq
      exact ne (p-1) (by rw [show p-1+1 = p by omega]; exact eq)
    · omega
  by_cases r3 : j.val < p+m
  · omega
  by_cases r4 : j.val < p+m+p
  · have il : p+m ≤ i.val := by omega
    rw [sw_close₁ i il (by omega), sw_close₁ j (by omega) r4] at eq
    have e := comp_inj eq
    rw [show p+m+p-1-i.val = (p+m+p-1-j.val)+1 by omega] at e
    exact ne _ e.symm
  by_cases r5 : j.val < p+m+p+q
  · rw [sw_open₂ i (by omega) (by omega), sw_open₂ j (by omega) r5] at eq
    have e := comp_inj eq
    rw [show j.val-(p+m+p) = (i.val-(p+m+p))+1 by omega] at e
    exact ne _ e
  by_cases r6 : j.val < p+m+p+q+k
  · omega
  by_cases r7 : j.val = p+m+p+q+k
  · by_cases hk : 0 < k
    · rw [sw_loop₂ i (by omega) (by omega), sw_close₂ j (by omega),
        show p+m+p+(q+k+q)-1-j.val = q-1 by omega] at eq
      exact ne (q-1) (by rw [show q-1+1 = q by omega]; exact eq.symm)
    · omega
  · rw [sw_close₂ i (by omega), sw_close₂ j (by omega),
      show p+m+p+(q+k+q)-1-i.val = (p+m+p+(q+k+q)-1-j.val)+1 by omega] at eq
    exact ne _ eq.symm

theorem sib_run (p m q k : Nat) (hp : 0 < p) (hq : 0 < q) :
    runBound (sibWord p m q k) (max 2 (max m k)) := by
  intro i j le eq
  change i.val ≤ j.val at le
  have hj := j.isLt
  by_cases e : i.val = j.val
  · have := Nat.le_max_left 2 (max m k); omega
  have zone : ∀ t, i.val ≤ t → t + 1 ≤ j.val →
      (p ≤ t ∧ t+1 < p+m) ∨ t+1 = p+m+p ∨ (p+m+p+q ≤ t ∧ t+1 < p+m+p+q+k) := by
    intro t h1 h2
    have e1 := eq ⟨t, by omega⟩ (by change i.val ≤ t; omega) (by change t ≤ j.val; omega)
    have e2 := eq ⟨t+1, by omega⟩ (by change i.val ≤ t+1; omega) (by change t+1 ≤ j.val; omega)
    exact sib_adjacent_equal hp hq (i := ⟨t, by omega⟩) (j := ⟨t+1, by omega⟩) rfl (e1.trans e2.symm)
  have zi := zone i.val le_rfl (by omega)
  have zj := zone (j.val-1) (by omega) (by omega)
  have s1 : i.val ≤ p+m-1 → p+m-1+1 ≤ j.val →
      (p ≤ p+m-1 ∧ p+m-1+1 < p+m) ∨ p+m-1+1 = p+m+p ∨
        (p+m+p+q ≤ p+m-1 ∧ p+m-1+1 < p+m+p+q+k) := zone (p+m-1)
  have s2 : i.val ≤ p+m+p → p+m+p+1 ≤ j.val →
      (p ≤ p+m+p ∧ p+m+p+1 < p+m) ∨ p+m+p+1 = p+m+p ∨
        (p+m+p+q ≤ p+m+p ∧ p+m+p+1 < p+m+p+q+k) := zone (p+m+p)
  have h : j.val + 1 ≤ i.val + 2 ∨ j.val + 1 ≤ i.val + m ∨ j.val + 1 ≤ i.val + k := by
    by_cases c1 : i.val ≤ p+m-1 ∧ p+m-1+1 ≤ j.val
    · have := s1 c1.1 c1.2; omega
    by_cases c2 : i.val ≤ p+m+p ∧ p+m+p+1 ≤ j.val
    · have := s2 c2.1 c2.2; omega
    omega
  have m1 := Nat.le_max_left 2 (max m k)
  have m2 := Nat.le_max_left m k
  have m3 := Nat.le_max_right m k
  have m4 := Nat.le_max_right 2 (max m k)
  omega

/-! ## Balanced, run-three designs for sibling hairpins -/

theorem sib_balanced_design (p m q k : Nat) (lm : 1 ≤ m) (hm : 2*m ≤ p)
    (lk : 1 ≤ k) (hk : 2*k ≤ q) :
    UniqueDesigns (sibWord p m q k) (sib p m q k) ∧ balanced (sibWord p m q k) ∧
      runBound (sibWord p m q k) (max 2 (max m k)) := by
  refine ⟨sib_unique p m q k (by omega) (by omega), ?_, sib_run p m q k (by omega) (by omega)⟩
  rw [sib_balance_iff]
  rcases Nat.mod_two_eq_zero_or_one p with h|h <;>
    rcases Nat.mod_two_eq_zero_or_one q with h'|h' <;> simp [h, h'] <;> omega

theorem sib_run_three_design (p m q k : Nat) (lm : 1 ≤ m) (cm : m ≤ 3) (hm : 2*m ≤ p)
    (lk : 1 ≤ k) (ck : k ≤ 3) (hk : 2*k ≤ q) :
    UniqueDesigns (sibWord p m q k) (sib p m q k) ∧ balanced (sibWord p m q k) ∧
      runBound (sibWord p m q k) 3 := by
  obtain ⟨hu, hb, hr⟩ := sib_balanced_design p m q k lm hm lk hk
  refine ⟨hu, hb, fun i j le eq => ?_⟩
  have bound := hr i j le eq
  have : max 2 (max m k) ≤ 3 := by
    apply max_le (by omega) (max_le cm ck)
  omega

#print axioms sib_unique
#print axioms sib_gc
#print axioms sib_balance_iff
#print axioms sib_run
#print axioms sib_balanced_design
#print axioms sib_run_three_design
end RNA.Balanced.Cover
