import HairpinMinimum.SpanExchange
namespace RNA.Hairpin.Blocks
open Finset SpanExchange

variable {m n θ : Nat}

/-- The cut lies between two residual positions, including either end. -/
def skip (h : m ≤ n) (c : Fin (m+1)) : Fin m ↪o Fin n :=
  OrderEmbedding.ofStrictMono (fun i => (⟨if i.val < c.val then i.val else i.val + (n-m), by
    have := i.isLt
    split <;> omega⟩ : Fin n)) (by
      intro i j hij
      change i.val < j.val at hij
      change (if i.val < c.val then i.val else i.val + (n-m)) < (if j.val < c.val then j.val else j.val + (n-m))
      split <;> split <;> omega)

def inside (c d : Nat) (a : Arc n) : Prop :=
  c ≤ a.left.val ∧ a.right.val < c+d

instance (c d : Nat) (a : Arc n) : Decidable (inside c d a) := by
  unfold inside
  infer_instance

def internal (T : SecondaryStructure n) (c d : Nat) := T.arcs.filter (inside c d)

private theorem separate (h : m ≤ n) (c : Fin (m+1)) (a : Arc m) (b : Arc n)
    (hb : inside c (n-m) b) :
    ¬ (a.mapOrderEmbedding (skip h c)).ShareEndpoint b ∧
    ¬ (a.mapOrderEmbedding (skip h c)).Crosses b := by
  have side (i : Fin m) : ((skip h c) i).val < c.val ∨ c.val + (n-m) ≤ ((skip h c) i).val := by
    change (if i.val < c.val then i.val else i.val + (n-m)) < c.val ∨ c.val + (n-m) ≤ (if i.val < c.val then i.val else i.val + (n-m))
    split <;> omega
  have hl := side a.left
  have hr := side a.right
  obtain ⟨hb1,hb2⟩ := hb
  have ho : b.left.val < b.right.val := b.ordered
  constructor
  · rintro ⟨p,hp,hq⟩
    rcases hp with rfl | rfl <;> rcases hq with e | e <;>
      have := congrArg Fin.val e <;> simp only [Arc.mapOrderEmbedding_left, Arc.mapOrderEmbedding_right] at * <;> omega
  · simp only [Arc.Crosses, Arc.mapOrderEmbedding_left, Arc.mapOrderEmbedding_right, Fin.lt_def]
    omega

private def restore (h : m ≤ n) (c : Fin (m+1)) (T : SecondaryStructure n)
    (S : SecondaryStructure m) : SecondaryStructure n := by
  let P := S.mapOrderEmbedding (skip h c)
  let K := internal T c (n-m)
  have sep {a b} (ha : a ∈ P.arcs) (hb : b ∈ K) : ¬ a.ShareEndpoint b ∧ ¬ a.Crosses b := by
    obtain ⟨a,_,rfl⟩ := (S.mem_mapOrderEmbedding_iff _ _).mp ha
    exact separate h c a b (mem_filter.mp hb).2
  exact {
    arcs := P.arcs ∪ K
    isPartialMatching := by
      intro a ha b hb hit
      rcases mem_union.mp ha with ha | ha <;> rcases mem_union.mp hb with hb | hb
      · exact P.isPartialMatching ha hb hit
      · exact ((sep ha hb).1 hit).elim
      · exact ((sep hb ha).1 (Arc.shareEndpoint_symm.mp hit)).elim
      · exact T.isPartialMatching (mem_filter.mp ha).1 (mem_filter.mp hb).1 hit
    isNoncrossing := by
      intro a ha b hb hit
      rcases mem_union.mp ha with ha | ha <;> rcases mem_union.mp hb with hb | hb
      · exact P.isNoncrossing ha hb hit
      · exact (sep ha hb).2 hit
      · exact (sep hb ha).2 (Arc.crosses_symm.mp hit)
      · exact T.isNoncrossing (mem_filter.mp ha).1 (mem_filter.mp hb).1 hit }

private theorem outside (h : m ≤ n) (c : Fin (m+1)) (T : SecondaryStructure n) (a : Arc m) :
    a.mapOrderEmbedding (skip h c) ∉ internal T c (n-m) := by
  intro hi
  exact (separate h c a _ (mem_filter.mp hi).2).1 (Arc.shareEndpoint_self _)

private theorem count_restore (h : m ≤ n) (c : Fin (m+1)) (T : SecondaryStructure n)
    (S : SecondaryStructure m) : pairCount (restore h c T S) =
      pairCount S + (internal T c (n-m)).card := by
  change ((S.mapOrderEmbedding (skip h c)).arcs ∪ internal T c (n-m)).card = _
  rw [card_union_of_disjoint]
  · simp [SecondaryStructure.mapOrderEmbedding, pairCount]
  · apply disjoint_left.mpr
    intro b hb
    obtain ⟨a,_,rfl⟩ := (S.mem_mapOrderEmbedding_iff _ _).mp hb
    exact outside h c T a

/-- Equality says exactly that each target arc either survives reindexing
or has both endpoints in the deleted interval. -/
def ClosedAt (h : m ≤ n) (c : Fin (m+1)) (T : SecondaryStructure n)
    (U : SecondaryStructure m) : Prop := T = restore h c T U

/-- The gap has precisely the missing positions of the reindexing map. -/
theorem range_skip (h : m ≤ n) (c : Fin (m+1)) (p : Fin n) :
    (∃ i, skip h c i = p) ↔ ¬ (c.val ≤ p.val ∧ p.val < c.val + (n-m)) := by
  constructor
  · rintro ⟨i,rfl⟩
    change ¬ (_ ≤ (if i.val < c.val then i.val else i.val + (n-m)) ∧
      (if i.val < c.val then i.val else i.val + (n-m)) < _)
    split <;> omega
  · intro hout
    have hc := c.isLt
    have hp := p.isLt
    by_cases hl : p.val < c.val
    · refine ⟨⟨p.val,by omega⟩, Fin.ext ?_⟩
      change (if p.val < c.val then p.val else p.val + (n-m)) = p.val
      simp [hl]
    · refine ⟨⟨p.val-(n-m),by omega⟩, Fin.ext ?_⟩
      change (if p.val-(n-m) < c.val then p.val-(n-m) else (p.val-(n-m)) + (n-m)) = p.val
      split <;> omega

/-- Check the paper definition directly on endpoints. -/
theorem closed_pullback_iff (h : m ≤ n) (c : Fin (m+1)) (T : SecondaryStructure n) :
    ClosedAt h c T (T.pullbackOrderEmbedding (skip h c)) ↔
      ∀ a ∈ T.arcs, (c.val ≤ a.left.val ∧ a.left.val < c.val + (n-m)) ↔
        (c.val ≤ a.right.val ∧ a.right.val < c.val + (n-m)) := by
  let e := skip h c
  constructor
  · intro cl a ha
    rw [congrArg SecondaryStructure.arcs cl] at ha
    rcases mem_union.mp ha with hm | hi
    · obtain ⟨b,_,rfl⟩ := (SecondaryStructure.mem_mapOrderEmbedding_iff _ _ _).mp hm
      exact iff_of_false ((range_skip h c _).mp ⟨b.left,rfl⟩)
        ((range_skip h c _).mp ⟨b.right,rfl⟩)
    · obtain ⟨hl,hr⟩ := (mem_filter.mp hi).2
      have ho : a.left.val < a.right.val := a.ordered
      omega
  · intro closed
    apply SecondaryStructure.ext
    apply Finset.ext
    intro a
    constructor
    · intro ha
      have iffIn := closed a ha
      by_cases hl : c.val ≤ a.left.val ∧ a.left.val < c.val + (n-m)
      · exact mem_union_right _ (mem_filter.mpr ⟨ha,hl.1,(iffIn.mp hl).2⟩)
      · obtain ⟨l,el⟩ := (range_skip h c _).mpr hl
        obtain ⟨r,er⟩ := (range_skip h c _).mpr (hl ∘ iffIn.mpr)
        have ord : e l < e r := el.symm ▸ er.symm ▸ a.ordered
        let b : Arc m := ⟨l,r,e.lt_iff_lt.mp ord⟩
        have eb : b.mapOrderEmbedding e = a := Arc.ext el er
        apply mem_union_left
        apply (SecondaryStructure.mem_mapOrderEmbedding_iff _ _ _).mpr
        exact ⟨b,(T.mem_pullbackOrderEmbedding_iff e b).mpr (eb.symm ▸ ha),eb⟩
    · intro ha
      rcases mem_union.mp ha with hm | hi
      · obtain ⟨b,hb,rfl⟩ := (SecondaryStructure.mem_mapOrderEmbedding_iff _ _ _).mp hm
        exact (T.mem_pullbackOrderEmbedding_iff _ b).mp hb
      · exact (mem_filter.mp hi).1

theorem residual_unique (h : m ≤ n) (c : Fin (m+1)) {T : SecondaryStructure n}
    {U : SecondaryStructure m} (cl : ClosedAt h c T U) :
    T.pullbackOrderEmbedding (skip h c) = U := by
  apply SecondaryStructure.ext
  apply Finset.ext
  intro a
  rw [SecondaryStructure.mem_pullbackOrderEmbedding_iff, congrArg SecondaryStructure.arcs cl]
  change _ ∈ _ ∪ _ ↔ _
  simp only [mem_union, SecondaryStructure.mapOrderEmbedding_mem_iff, outside, or_false]

theorem restrict_closed (h : m ≤ n) (c : Fin (m+1)) {T : SecondaryStructure n}
    {U : SecondaryStructure m} (cl : ClosedAt h c T U) (hu : SpanValid θ U)
    {w : Sequence n} (hw : UniqueAt θ w T) : UniqueAt θ (fun i => w (skip h c i)) U := by
  have eq := congrArg SecondaryStructure.arcs cl
  have retain (a : Arc m) (ha : a ∈ U.arcs) : a.mapOrderEmbedding (skip h c) ∈ T.arcs := by
    rw [eq]
    exact mem_union_left _ ((U.mapOrderEmbedding_mem_iff _ _).mpr ha)
  refine ⟨⟨hu, fun a ha => hw.1.2 _ (retain a ha)⟩, ?_⟩
  intro S hs ne
  have adm : AdmissibleWord θ w (restore h c T S) := by
    constructor
    · intro a ha
      rcases mem_union.mp ha with hm | hi
      · obtain ⟨b,hb,rfl⟩ := (S.mem_mapOrderEmbedding_iff _ _).mp hm
        have sp := hs.1 b hb
        change (if b.left.val < c.val then _ else _) + θ < (if b.right.val < c.val then _ else _)
        split <;> split <;> omega
      · exact hw.1.1 _ (mem_filter.mp hi).1
    · intro a ha
      rcases mem_union.mp ha with hm | hi
      · exact ((S.structureCompatible_mapOrderEmbedding_iff _ _).mpr hs.2) a hm
      · exact hw.1.2 _ (mem_filter.mp hi).1
  have diff : restore h c T S ≠ T := by
    intro he
    apply ne
    apply SecondaryStructure.ext
    ext a
    have e := congrArg SecondaryStructure.arcs (he.trans cl)
    have memEq := congrArg (fun p : Finset (Arc n) => a.mapOrderEmbedding (skip h c) ∈ p) e
    simpa only [restore, mem_union, outside, or_false, SecondaryStructure.mapOrderEmbedding_mem_iff] using (Iff.of_eq memEq)
  have lt := hw.2 _ adm diff
  have ct := congrArg pairCount cl
  rw [count_restore] at ct lt
  omega

/-- A target packages the backbone length with its matching. -/
structure Target where
  len : Nat
  fold : SecondaryStructure len

def Good (θ : Nat) (X : Target) := ∃ w, UniqueAt θ w X.fold

instance (θ : Nat) (X : Target) : Decidable (Good θ X) := by
  unfold Good UniqueAt AdmissibleWord
  infer_instance

/-- Child length ranges over Fin n, ensuring a nonempty deleted interval. -/
def Safe (θ : Nat) (X : Target) (m : Fin X.len) (c : Fin (m.val+1))
    (U : SecondaryStructure m.val) :=
  ClosedAt m.isLt.le c X.fold U ∧ SpanValid θ U

instance (θ : Nat) (X : Target) (m : Fin X.len) (c : Fin (m.val+1))
    (U : SecondaryStructure m.val) : Decidable (Safe θ X m c U) := by
  unfold Safe ClosedAt
  infer_instance

inductive Minor (θ : Nat) : Target → Target → Prop
  | refl (X) : Minor θ X X
  | cons {X m c U Y} : Safe θ X m c U → Minor θ ⟨m.val,U⟩ Y → Minor θ X Y

def Minimal (θ : Nat) (X : Target) :=
  SpanValid θ X.fold ∧ ¬ Good θ X ∧
  ∀ m c U, Safe θ X m c U → Good θ ⟨m.val,U⟩

instance (θ : Nat) (X : Target) : Decidable (Minimal θ X) := by
  unfold Minimal
  infer_instance

theorem good_minor {X Y : Target} (hm : Minor θ X Y) : Good θ X → Good θ Y := by
  induction hm with
  | refl => exact id
  | cons hs _ ih =>
    rintro ⟨w,hw⟩
    exact ih ⟨_, restrict_closed _ _ hs.1 hs.2 hw⟩

private theorem descend (X : Target) (hv : SpanValid θ X.fold) (bad : ¬ Good θ X) :
    ∃ Y, Minor θ X Y ∧ Minimal θ Y := by
  classical
  by_cases hall : ∀ m c U, Safe θ X m c U → Good θ ⟨m.val,U⟩
  · exact ⟨X,.refl X,hv,bad,hall⟩
  · push Not at hall
    obtain ⟨m,c,U,hs,hu⟩ := hall
    obtain ⟨Y,hm,hmin⟩ := descend ⟨m.val,U⟩ hs.2 hu
    exact ⟨Y,.cons hs hm,hmin⟩
termination_by X.len
decreasing_by exact m.isLt

theorem designable_iff_avoid (X : Target) (hv : SpanValid θ X.fold) :
    Good θ X ↔ ∀ Y, Minor θ X Y → ¬ Minimal θ Y := by
  constructor
  · exact fun hg _ hm hmin => hmin.2.1 (good_minor hm hg)
  · intro h
    by_contra hb
    obtain ⟨Y,hm,hy⟩ := descend X hv hb
    exact h Y hm hy

/-- The executable finite predicate coincides with the paper's index definition. -/
theorem minimal_iff_index (X : Target) :
    Minimal θ X ↔ SpanValid θ X.fold ∧ designIndex θ X.fold = 0 ∧
      ∀ m c U, Safe θ X m c U → 0 < designIndex θ U := by
  constructor
  · rintro ⟨hv,hbad,hall⟩
    have nonneg : 0 ≤ designIndex θ X.fold := by
      rw [designIndex_eq_card _ _ hv]
      exact Int.natCast_nonneg _
    have hn : ¬ 0 < designIndex θ X.fold := fun (hp : 0 < designIndex θ X.fold) =>
      hbad ((designable_iff_designIndex_pos _ _ hv).mpr hp)
    exact ⟨hv,by omega,fun m c U hs =>
      (designable_iff_designIndex_pos _ _ hs.2).mp (hall m c U hs)⟩
  · rintro ⟨hv,hz,hall⟩
    refine ⟨hv,fun hg => ?_,fun m c U hs =>
      (designable_iff_designIndex_pos _ _ hs.2).mpr (hall m c U hs)⟩
    have := (designable_iff_designIndex_pos _ _ hv).mp hg
    omega

section Controls

private def nestedArcs : Finset (Arc 9) := {⟨0,8,by decide⟩, ⟨2,6,by decide⟩}

private abbrev nested : Target :=
  ⟨9, ⟨nestedArcs, by decide, by decide⟩⟩

private def outer : SecondaryStructure 4 :=
  ⟨{(⟨0,3,by decide⟩ : Arc 4)}, by decide, by decide⟩

-- Removing [2,7) preserves both endpoints of the outer pair and restores
-- the inner pair on reinsertion. Its residual span is exactly three.
example : Safe 2 nested 4 2 outer := by decide
example : SpanValid 3 nested.fold ∧ ¬ Safe 3 nested 4 2 outer := by decide

-- Deleting [2,6) cuts the inner pair. Deleting [0,9) leaves length zero.
example : ¬ Safe 0 nested 5 2 (nested.fold.pullbackOrderEmbedding (skip (by decide : 5 ≤ 9) 2)) := by
  decide
example : Safe 3 nested 0 0 ⟨∅, by decide, by decide⟩ := by decide

end Controls

#print axioms closed_pullback_iff
#print axioms residual_unique
#print axioms restrict_closed
#print axioms designable_iff_avoid
#print axioms minimal_iff_index
end RNA.Hairpin.Blocks
