import IsolatedPairs.ChainObstructions
open RNA IsolatedGap GapBasis
namespace GapMotif

variable {m n : Nat} (e : Fin m ↪o Fin n) (F : SecondaryStructure n)
  (g : GapCondition e F) (S : SecondaryStructure m)

local notation "T" => glue e F g S

def liftPair (a : PairedNode S) : PairedNode T :=
  ⟨a.val.mapOrderEmbedding e, Finset.mem_union_left _
    ((SecondaryStructure.mapOrderEmbedding_mem_iff e S a.val).mpr a.property)⟩

def liftDot (i : UnpairedPosition S) : UnpairedPosition T :=
  ⟨e i.val, by
    rintro ⟨a,ha,incident⟩
    rcases Finset.mem_union.mp ha with mapped | fixed
    · obtain ⟨b,hb,rfl⟩ := (SecondaryStructure.mem_mapOrderEmbedding_iff e S a).mp mapped
      exact i.property ⟨b,hb,(Arc.mapOrderEmbedding_incident_iff e b i.val).mp incident⟩
    · change e i.val = a.left ∨ e i.val = a.right at incident
      have ord := a.ordered
      rcases g a fixed with inside | outside
      · have := inside i.val
        rcases incident with h | h <;> omega
      · rcases outside i.val with h | h <;> rcases incident with eq | eq <;> omega⟩

def liftNode : NonRootNode S → NonRootNode T
  | .inl a => .inl (liftPair e F g S a)
  | .inr i => .inr (liftDot e F g S i)

theorem liftPair_injective : Function.Injective (liftPair e F g S) := by
  intro a b eq
  apply Subtype.ext
  exact Arc.mapOrderEmbedding_injective e (congrArg Subtype.val eq)

theorem contains_lift_iff (a : PairedNode S) (x : NonRootNode S) :
    PairedNode.StrictlyContains T (liftPair e F g S a) (liftNode e F g S x) ↔
      PairedNode.StrictlyContains S a x := by
  cases x <;> simp [liftPair,liftNode,liftDot,PairedNode.StrictlyContains,e.lt_iff_lt]

theorem fixed_contains_iff (a : PairedNode T) (fixed : a.val ∈ F.arcs) (x : NonRootNode S) :
    PairedNode.StrictlyContains T a (liftNode e F g S x) ↔
      ∀ p : Fin m, a.val.left < e p ∧ e p < a.val.right := by
  rcases g a.val fixed with inside | outside
  · refine ⟨fun _ => inside,fun _ => ?_⟩
    rcases x with b | i
    · exact ⟨(inside b.val.left).1,(inside b.val.right).2⟩
    · exact inside i.val
  · refine ⟨fun h => ?_,fun h => ?_⟩
    · rcases x with b | i
      · change a.val.left < e b.val.left ∧ e b.val.right < a.val.right at h
        have ord := e.strictMono b.val.ordered
        rcases outside b.val.left with neg | neg <;> omega
      · change a.val.left < e i.val ∧ e i.val < a.val.right at h
        rcases outside i.val with neg | neg <;> omega
    · rcases x with b | i
      · have good := h b.val.left
        rcases outside b.val.left with neg | neg <;> omega
      · have good := h i.val
        rcases outside i.val with neg | neg <;> omega

private theorem pair_cases (a : PairedNode T) :
    (∃ b, liftPair e F g S b = a) ∨ a.val ∈ F.arcs := by
  rcases Finset.mem_union.mp a.property with mapped | fixed
  · obtain ⟨b,hb,eq⟩ := (SecondaryStructure.mem_mapOrderEmbedding_iff e S a.val).mp mapped
    exact .inl ⟨⟨b,hb⟩,Subtype.ext eq⟩
  · exact .inr fixed

theorem lift_parent (a : PairedNode S) (c : NonRootNode S)
    (p : IsParent S (.some a) c) : IsParent T (.some (liftPair e F g S a)) (liftNode e F g S c) := by
  refine ⟨(contains_lift_iff e F g S a c).mpr p.1,?_⟩
  intro q hq
  rcases pair_cases e F g S q with ⟨b,rfl⟩ | fixed
  · rcases p.2 b ((contains_lift_iff e F g S b c).mp hq) with rfl | encloses
    · exact .inl rfl
    · exact .inr ((contains_lift_iff e F g S b (.inl a)).mpr encloses)
  · have all := (fixed_contains_iff e F g S q fixed c).mp hq
    exact .inr ((fixed_contains_iff e F g S q fixed (.inl a)).mpr all)

theorem lifted_root_parent (c d : NonRootNode S)
    (hc : parent S c = none) (hd : parent S d = none) :
    parent T (liftNode e F g S c) = parent T (liftNode e F g S d) := by
  have hc' := (parent_eq_root_iff S c).mp hc
  have hd' := (parent_eq_root_iff S d).mp hd
  have same : enclosingPairs T (liftNode e F g S c) = enclosingPairs T (liftNode e F g S d) := by
    ext a
    simp only [enclosingPairs, Finset.mem_filter, Finset.mem_univ, true_and]
    rcases pair_cases e F g S a with ⟨b,rfl⟩ | fixed
    · rw [contains_lift_iff,contains_lift_iff]
      exact ⟨fun h => (hc' b h).elim,fun h => (hd' b h).elim⟩
    · rw [fixed_contains_iff e F g S a fixed c,fixed_contains_iff e F g S a fixed d]
  unfold parent
  simp only [same]

private theorem counts (p : PairedOrRootNode S) (P : PairedOrRootNode T)
    (same : ∀ c : NonRootNode S, parent S c = p → parent T (liftNode e F g S c) = P) :
    pairedChildCount S p ≤ pairedChildCount T P ∧
      (HasUnpairedChild S p → HasUnpairedChild T P) := by
  constructor
  · classical
    let lift : (pairedChildren S p) → (pairedChildren T P) := fun c =>
      ⟨liftPair e F g S c.val,
        Finset.mem_filter.mpr ⟨Finset.mem_univ _,same (.inl c.val) (Finset.mem_filter.mp c.property).2⟩⟩
    have inj : Function.Injective lift := by
      intro c d h
      apply Subtype.ext
      exact liftPair_injective e F g S (congrArg Subtype.val h)
    simpa [pairedChildCount] using Fintype.card_le_of_injective lift inj
  · rintro ⟨i,hi⟩
    exact ⟨liftDot e F g S i,
      Finset.mem_filter.mpr ⟨Finset.mem_univ _,same (.inr i) (Finset.mem_filter.mp hi).2⟩⟩

theorem motif_free (mf : MotifFree T) : MotifFree S := by
  have pointwise (p : PairedOrRootNode S) :
      pairedDegree S p ≤ 4 ∧ (HasUnpairedChild S p → pairedDegree S p ≤ 2) := by
    cases p with
    | none =>
      by_cases children : (pairedChildren S none).Nonempty
      · obtain ⟨c,hc⟩ := children
        have hc' : parent S (.inl c) = none := (Finset.mem_filter.mp hc).2
        let P := parent T (liftNode e F g S (.inl c))
        have cs := counts e F g S none P (fun d hd => lifted_root_parent e F g S d (.inl c) hd hc')
        have deg : pairedChildCount S none ≤ pairedDegree T P := by
          have pg : pairedChildCount T P ≤ pairedDegree T P := by
            cases P <;> simp [pairedDegree]
          exact cs.1.trans pg
        exact ⟨deg.trans (pairedDegree_le_four T mf _),fun dots =>
          deg.trans (pairedDegree_le_two_of_unpaired T mf _ (cs.2 dots))⟩
      · have empty := Finset.not_nonempty_iff_eq_empty.mp children
        simp [pairedDegree,pairedChildCount,empty]
    | some a =>
      let P := some (liftPair e F g S a)
      have cs := counts e F g S (.some a) P (fun c hc =>
        (parent_eq_iff_isParent T _ _).mpr
          (lift_parent e F g S a c ((parent_eq_iff_isParent S _ _).mp hc)))
      have deg : pairedDegree S (.some a) ≤ pairedDegree T P := by
        simpa [pairedDegree,P] using cs.1
      exact ⟨deg.trans (pairedDegree_le_four T mf _),fun dots =>
        deg.trans (pairedDegree_le_two_of_unpaired T mf _ (cs.2 dots))⟩
  exact ⟨fun ⟨p,h⟩ => (not_lt_of_ge (pointwise p).1) h,
    fun ⟨p,d,h⟩ => (not_lt_of_ge ((pointwise p).2 d)) h⟩

theorem occurs_motif_free {S : SecondaryStructure m} {U : SecondaryStructure n}
    (inside : Occurs S U) (mf : MotifFree U) : MotifFree S := by
  cases inside with
  | refl => exact mf
  | embed e F g => exact motif_free e F g _ mf

#print axioms occurs_motif_free
end GapMotif
