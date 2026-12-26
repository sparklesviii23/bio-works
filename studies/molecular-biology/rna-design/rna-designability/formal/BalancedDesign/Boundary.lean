import BalancedDesign.NormalizedSearch
namespace RNA.Balanced.FaceSearch
open IsolatedPairs
variable {n : Nat} {T : SecondaryStructure n}

/-- An arc bounding a face is either its enclosing pair or a paired child. -/
def Bounds (f : PairedOrRootNode T) (a : PairedNode T) : Prop :=
  f = some a ∨ parent T (.inl a) = f

instance (f : PairedOrRootNode T) (a : PairedNode T) : Decidable (Bounds f a) := by
  unfold Bounds
  infer_instance

private def above (q : PairedNode T) : PairedOrRootNode T → Prop
  | none => False
  | some a => q = a ∨ q.StrictlyContains T (.inl a)

private theorem encloses_iff (q : PairedNode T) (c : NonRootNode T) :
    q.StrictlyContains T c ↔ above q (parent T c) := by
  cases h : parent T c with
  | none => exact iff_of_false ((parent_eq_root_iff T c).mp h q) id
  | some a =>
    have inner := parent_pair_smallest T h
    refine ⟨inner.2 q,?_⟩
    rintro (rfl | contains)
    · exact inner.1
    · have h' := inner.1
      cases c <;> simp only [PairedNode.StrictlyContains] at h' contains ⊢ <;> omega

private def inside (q : PairedNode T) (y : Fin n) : Prop :=
  q.val.left < y ∧ y < q.val.right

private theorem endpoint_inside (q a : PairedNode T) (ne : q ≠ a) {y : Fin n}
    (hy : a.val.Incident y) : inside q y ↔ q.StrictlyContains T (.inl a) := by
  have lam := pairedNode_laminar T q a
  have ord := a.val.ordered
  unfold inside PairedNode.StrictlyContains
  rcases hy with rfl | rfl <;> rcases lam with eq | dis | dis | sub | sub <;> first | contradiction | omega

/-- All other target arcs see either endpoint of a boundary edge on the face's side. -/
theorem boundary_side {f : PairedOrRootNode T} {a q : PairedNode T}
    (ha : Bounds f a) (ne : q ≠ a) {y : Fin n} (hit : a.val.Incident y) :
    (q.val.left < y ∧ y < q.val.right) ↔ above q f := by
  change inside q y ↔ _
  rw [endpoint_inside q a ne hit]
  rcases ha with rfl | child
  · exact ⟨Or.inr, fun h => h.resolve_left ne⟩
  · rw [← child]
    exact encloses_iff q (.inl a)

/-- The exchange budget for a new fold is the set of old edges which can hit it. -/
private theorem excludes_exchange {w : Sequence n} (hu : UniqueDesigns w T)
    (R : SecondaryStructure n) (nonempty : R.arcs.Nonempty) (noOld : Disjoint R.arcs T.arcs)
    (budget : Finset (Arc n)) (small : budget.card ≤ R.arcs.card)
    (hit : ∀ q ∈ T.arcs, ∀ b ∈ R.arcs, Hits q b → q ∈ budget) :
    ¬ StructureCompatible w R := by
  classical
  apply ((uniqueDesigns_iff_no_exchange _ _).mp hu).2 R
  refine ⟨nonempty,noOld,?_⟩
  apply le_trans (Finset.card_le_card ?_) small
  intro q hq
  obtain ⟨hq,b,hb,hits⟩ := Finset.mem_filter.mp hq
  exact hit q hq b hb hits

private def joinEnds (i j : Fin n) (ne : i ≠ j) : Arc n :=
  if h : i < j then ⟨i,j,h⟩ else ⟨j,i,lt_of_le_of_ne (le_of_not_gt h) ne.symm⟩

private theorem join_hit {i j y : Fin n} {ne : i ≠ j} :
    (joinEnds i j ne).Incident y ↔ y = i ∨ y = j := by
  unfold joinEnds Arc.Incident
  split <;> simp [or_comm]

private theorem join_compatible {w : Sequence n} {i j : Fin n} {ne : i ≠ j}
    (h : Compatible (w i) (w j)) :
    Compatible (w (joinEnds i j ne).left) (w (joinEnds i j ne).right) := by
  unfold joinEnds
  split
  · exact h
  · exact compatible_symm h

private theorem join_no_cross {q : Arc n} {i j : Fin n} {ne : i ≠ j}
    (h : (q.left < i ∧ i < q.right) ↔ (q.left < j ∧ j < q.right)) :
    ¬ q.Crosses (joinEnds i j ne) := by
  unfold joinEnds Arc.Crosses
  split <;> dsimp <;> omega

private def single (b : Arc n) : SecondaryStructure n where
  arcs := {b}
  isPartialMatching := by intro a ha c hc _; simp_all
  isNoncrossing := by intro a ha c hc; simp_all

theorem boundary_endpoint_excluded {w : Sequence n} (hu : UniqueDesigns w T)
    (u : UnpairedPosition T) (a : PairedNode T) (ha : Bounds (parent T (.inr u)) a)
    {y : Fin n} (hy : a.val.Incident y) : ¬ Compatible (w u.val) (w y) := by
  intro hc
  have ne : u.val ≠ y := fun e => u.property ⟨a.val,a.property,e ▸ hy⟩
  let b := joinEnds u.val y ne
  have dotHit : b.Incident u.val := join_hit.mpr (Or.inl rfl)
  have noOld : b ∉ T.arcs := fun h => u.property ⟨b,h,dotHit⟩
  apply excludes_exchange hu (single b) ⟨b,Finset.mem_singleton_self _⟩
    (Finset.disjoint_singleton_left.mpr noOld) {a.val} (by simp [single])
  · intro q hq c hc' hit
    have eq : c = b := Finset.mem_singleton.mp hc'
    subst c
    by_contra hn
    have ne' : (⟨q,hq⟩ : PairedNode T) ≠ a := fun e => hn (Finset.mem_singleton.mpr (congrArg Subtype.val e))
    rcases hit with ⟨v,qv,bv⟩ | cross
    · rcases join_hit.mp bv with e | e
      · exact u.property ⟨q,hq,e ▸ qv⟩
      · exact hn (Finset.mem_singleton.mpr (T.eq_of_mem_of_incident hq a.property qv (e ▸ hy)))
    · have side := (encloses_iff (⟨q,hq⟩ : PairedNode T) (.inr u)).trans
            (boundary_side ha ne' hy).symm
      exact join_no_cross side cross
  · intro c hc'
    have eq : c = b := Finset.mem_singleton.mp hc'
    subst c
    exact join_compatible hc

/-- A dot has the opposite WC class to every incident boundary pair. -/
theorem boundary_opposite {w : Sequence n} (hu : UniqueDesigns w T) (u : UnpairedPosition T)
    (a : PairedNode T) (ha : Bounds (parent T (.inr u)) a) :
    isGC (w u.val) ≠ isGC (w a.val.left) := by
  have L := boundary_endpoint_excluded hu u a ha a.val.incident_left
  have R := boundary_endpoint_excluded hu u a ha a.val.incident_right
  have comp : w a.val.right = (w a.val.left).comp := hu.1 _ a.property
  rw [comp] at R
  have rule (x y : Nucleotide) (l : ¬ Compatible x y) (r : ¬ Compatible x y.comp) :
      isGC x ≠ isGC y := by
    cases x <;> cases y <;> first | decide | exact absurd rfl l | exact absurd rfl r
  exact rule _ _ L R

/-- Outward and opposite endpoints as seen by a face. -/
def outward (f : PairedOrRootNode T) (a : PairedNode T) :=
  if f = some a then a.val.right else a.val.left
def inward (f : PairedOrRootNode T) (a : PairedNode T) :=
  if f = some a then a.val.left else a.val.right

private theorem outer_hit (f : PairedOrRootNode T) (a : PairedNode T) :
    a.val.Incident (outward f a) := by
  unfold outward; split <;> first | exact a.val.incident_right | exact a.val.incident_left

private theorem inner_hit (f : PairedOrRootNode T) (a : PairedNode T) :
    a.val.Incident (inward f a) := by
  unfold inward; split <;> first | exact a.val.incident_right | exact a.val.incident_left

private theorem different_ends {a b : PairedNode T} (ne : a ≠ b) {i j : Fin n}
    (hi : a.val.Incident i) (hj : b.val.Incident j) : i ≠ j := by
  rintro rfl
  exact ne (Subtype.ext (T.eq_of_mem_of_incident a.property b.property hi hj))

private theorem out_ne_in (f : PairedOrRootNode T) (a : PairedNode T) :
    outward f a ≠ inward f a := by
  unfold outward inward
  split <;> first | exact a.val.right_ne_left | exact a.val.left_ne_right

private theorem join_left {i j : Fin n} {h : i ≠ j} :
    (joinEnds i j h).left = min i j := by
  unfold joinEnds
  split <;> simp [min_def] <;> omega

private theorem join_right {i j : Fin n} {h : i ≠ j} :
    (joinEnds i j h).right = max i j := by
  unfold joinEnds
  split <;> simp [max_def] <;> omega

private theorem swap_planar {f : PairedOrRootNode T} {a b : PairedNode T}
    (ha : Bounds f a) (hb : Bounds f b) (ne : a ≠ b)
    {h₁ : outward f a ≠ inward f b} {h₂ : inward f a ≠ outward f b} :
    ¬ (joinEnds _ _ h₁).Crosses (joinEnds _ _ h₂) := by
  have ao := a.val.ordered
  have bo := b.val.ordered
  by_cases ea : f = some a
  · have eb : f ≠ some b := fun eq => ne (Option.some.inj (ea.symm.trans eq))
    have nest := parent_pair_contains T ((hb.resolve_left eb).trans ea)
    simp only [PairedNode.StrictlyContains] at nest
    simp only [Arc.Crosses,join_left,join_right,outward,inward]
    simp only [ite_eq_left ea, ite_eq_right eb]
    simp only [min_def,max_def]
    split_ifs <;> omega
  by_cases eb : f = some b
  · have nest := parent_pair_contains T ((ha.resolve_left ea).trans eb)
    simp only [PairedNode.StrictlyContains] at nest
    simp only [Arc.Crosses,join_left,join_right,outward,inward]
    simp only [ite_eq_right ea, ite_eq_left eb]
    simp only [min_def,max_def]
    split_ifs <;> omega
  · have parents := (ha.resolve_left ea).trans (hb.resolve_left eb).symm
    have excludes (q r : PairedNode T) (eq : parent T (.inl q) = parent T (.inl r)) :
        ¬ q.StrictlyContains T (.inl r) := by
      rw [encloses_iff,← eq,← encloses_iff]
      simp [PairedNode.StrictlyContains]
    have ab := excludes a b parents
    have ba := excludes b a parents.symm
    simp only [PairedNode.StrictlyContains] at ab ba
    have lam := pairedNode_laminar T a b
    simp only [Arc.Crosses,join_left,join_right,outward,inward]
    simp only [ite_eq_right ea, ite_eq_right eb]
    simp only [min_def,max_def]
    split_ifs <;> omega

private def twoFold (c d : Arc n) (disj : ¬ c.ShareEndpoint d) (planar : ¬ c.Crosses d) :
    SecondaryStructure n where
  arcs := {c,d}
  isPartialMatching := by
    intro x hx y hy share
    simp only [Finset.mem_insert,Finset.mem_singleton] at hx hy
    rcases hx with rfl | rfl <;> rcases hy with eq | eq <;> subst_vars <;>
      first | rfl | exact False.elim (disj share) | exact False.elim (disj (Arc.shareEndpoint_symm.mp share))
  isNoncrossing := by
    intro x hx y hy
    simp only [Finset.mem_insert,Finset.mem_singleton] at hx hy
    rcases hx with rfl | rfl <;> rcases hy with eq | eq <;> subst_vars <;>
      first | exact Arc.not_crosses_self _ | exact planar | exact fun h => planar (Arc.crosses_symm.mp h)

/-- Distinct boundary arcs have distinct outward letters in every unique design. -/
theorem boundary_distinct {w : Sequence n} (hu : UniqueDesigns w T) {f : PairedOrRootNode T}
    {a b : PairedNode T} (ha : Bounds f a) (hb : Bounds f b) (ne : a ≠ b) :
    w (outward f a) ≠ w (outward f b) := by
  intro same
  have crossNe {i j : Fin n} (hi : a.val.Incident i) (hj : b.val.Incident j) :=
    different_ends ne hi hj
  let c := joinEnds _ _ (crossNe (outer_hit f a) (inner_hit f b))
  let d := joinEnds _ _ (crossNe (inner_hit f a) (outer_hit f b))
  have disj : ¬ c.ShareEndpoint d := by
    rintro ⟨i,ci,di⟩
    rcases join_hit.mp ci with h | h <;> rcases join_hit.mp di with k | k
    · exact out_ne_in f a (h.symm.trans k)
    · exact crossNe (outer_hit f a) (outer_hit f b) (h.symm.trans k)
    · exact crossNe (inner_hit f a) (inner_hit f b) (k.symm.trans h)
    · exact out_ne_in f b (k.symm.trans h)
  let R := twoFold c d disj (swap_planar ha hb ne)
  have cd : c ≠ d := fun eq => disj (eq ▸ Arc.shareEndpoint_self _)
  have joinFresh {i j : Fin n} (hi : a.val.Incident i) (hj : b.val.Incident j) :
      joinEnds i j (crossNe hi hj) ∉ T.arcs := by
    intro old
    have l := T.eq_of_mem_of_incident a.property old hi (join_hit.mpr (Or.inl rfl))
    have r := T.eq_of_mem_of_incident b.property old hj (join_hit.mpr (Or.inr rfl))
    exact ne (Subtype.ext (l.trans r.symm))
  have both {x : Arc n} : x ∈ R.arcs ↔ x = c ∨ x = d := by simp [R,twoFold]
  have noOld : Disjoint R.arcs T.arcs := by
    apply Finset.disjoint_left.mpr
    intro x hx
    rcases both.mp hx with rfl | rfl
    · exact joinFresh (outer_hit f a) (inner_hit f b)
    · exact joinFresh (inner_hit f a) (outer_hit f b)
  apply excludes_exchange hu R ⟨c,both.mpr (Or.inl rfl)⟩ noOld {a.val,b.val}
    (by simp [R,twoFold,cd,show a.val ≠ b.val from fun e => ne (Subtype.ext e)])
  · intro q hq x hx hit
    by_contra hn
    simp only [Finset.mem_insert,Finset.mem_singleton,not_or] at hn
    let Q : PairedNode T := ⟨q,hq⟩
    have qa : Q ≠ a := fun e => hn.1 (congrArg Subtype.val e)
    have qb : Q ≠ b := fun e => hn.2 (congrArg Subtype.val e)
    have clear {i j : Fin n} (hi : a.val.Incident i) (hj : b.val.Incident j) :
        ¬ Hits q (joinEnds i j (crossNe hi hj)) := by
      rintro (⟨k,qk,jk⟩ | cross)
      · rcases join_hit.mp jk with h | h
        · exact hn.1 (T.eq_of_mem_of_incident hq a.property qk (h ▸ hi))
        · exact hn.2 (T.eq_of_mem_of_incident hq b.property qk (h ▸ hj))
      · exact join_no_cross ((boundary_side ha qa hi).trans (boundary_side hb qb hj).symm) cross
    rcases both.mp hx with rfl | rfl
    · exact clear (outer_hit f a) (inner_hit f b) hit
    · exact clear (inner_hit f a) (outer_hit f b) hit
  · have paired (v : PairedNode T) : Compatible (w (outward f v)) (w (inward f v)) := by
      unfold outward inward
      split <;> first | exact hu.1 _ v.property | exact compatible_symm (hu.1 _ v.property)
    intro x hx
    rcases both.mp hx with rfl | rfl
    · exact join_compatible (same ▸ paired b)
    · exact join_compatible (compatible_symm (same ▸ paired a))

#print axioms boundary_opposite
#print axioms boundary_distinct
end RNA.Balanced.FaceSearch
