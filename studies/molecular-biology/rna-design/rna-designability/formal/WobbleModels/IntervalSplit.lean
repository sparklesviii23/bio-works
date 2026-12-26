import WobbleModels.SkeletonBudgets
namespace IntervalSplit
open RNA WeightedGap

variable {n : Nat}
abbrev Arcs (n : Nat) := Finset (Arc n)

def Within (l r : Nat) (a : Arc n) := l ≤ a.left.val ∧ a.right.val < r

def Fits (ok : Arc n → Prop) (l r : Nat) (s : Arcs n) :=
  IsPartialMatching s ∧ IsNoncrossing s ∧ ∀ a ∈ s, Within l r a ∧ ok a

private theorem restrict {ok : Arc n → Prop} {l r l' r' s t}
    (hs : Fits ok l r s) (sub : t ⊆ s) (bounds : ∀ a ∈ t, Within l' r' a) :
    Fits ok l' r' t :=
  ⟨fun {_} ha {_} hb => hs.1 (sub ha) (sub hb),
   fun {_} ha {_} hb => hs.2.1 (sub ha) (sub hb),
   fun a ha => ⟨bounds a ha,(hs.2.2 a (sub ha)).2⟩⟩

private theorem alternative {ok : Arc n → Prop} {l r s} (hs : Fits ok l r s)
    {e a} (he : e ∈ s) (ha : a ∈ s) (ne : a ≠ e) (first : e.left.val = l) :
    Within (l+1) e.right.val a ∨ Within (e.right.val+1) r a := by
  obtain ⟨al,ar⟩ := (hs.2.2 a ha).1
  have ord := a.ordered
  have nc := hs.2.1 he ha
  have sep : ¬a.ShareEndpoint e := fun h => ne (hs.1 ha he h)
  have ll : a.left ≠ e.left := fun h => sep ⟨_,Or.inl rfl,Or.inl h⟩
  have lr : a.left ≠ e.right := fun h => sep ⟨_,Or.inl rfl,Or.inr h⟩
  have rr : a.right ≠ e.right := fun h => sep ⟨_,Or.inr rfl,Or.inr h⟩
  simp only [Arc.Crosses,Fin.lt_def] at nc ord
  simp only [← Fin.val_ne_iff] at ll lr rr
  unfold Within
  omega

private def Apart (a b : Arc n) :=
  a.right.val < b.left.val ∨ b.right.val < a.left.val ∨
  (a.left.val < b.left.val ∧ b.right.val < a.right.val) ∨
  (b.left.val < a.left.val ∧ a.right.val < b.right.val)

private theorem apart_ok {a b : Arc n} (h : Apart a b) :
    ¬ a.ShareEndpoint b ∧ ¬ a.Crosses b := by
  have ao := a.ordered
  have bo := b.ordered
  simp only [Fin.lt_def] at ao bo
  unfold Apart at h
  constructor
  · rintro ⟨i,hi,hj⟩
    rcases hi with hi|hi <;> rcases hj with hj|hj <;>
      have eq := congrArg Fin.val (hi.symm.trans hj) <;> omega
  · unfold Arc.Crosses
    simp only [Fin.lt_def]
    omega

private theorem combine {ok : Arc n → Prop} {l r s t}
    (hs : Fits ok l r s) (ht : Fits ok l r t)
    (apart : ∀ a ∈ s, ∀ b ∈ t, Apart a b) : Fits ok l r (s ∪ t) := by
  refine ⟨?_,?_,?_⟩
  · intro a ha b hb he
    rcases Finset.mem_union.mp ha with ha|ha <;> rcases Finset.mem_union.mp hb with hb|hb
    · exact hs.1 ha hb he
    · exact False.elim ((apart_ok (apart _ ha _ hb)).1 he)
    · obtain ⟨i,ia,ib⟩ := he
      exact False.elim ((apart_ok (apart _ hb _ ha)).1 ⟨i,ib,ia⟩)
    · exact ht.1 ha hb he
  · intro a ha b hb he
    rcases Finset.mem_union.mp ha with ha|ha <;> rcases Finset.mem_union.mp hb with hb|hb
    · exact hs.2.1 ha hb he
    · exact (apart_ok (apart _ ha _ hb)).2 he
    · exact (apart_ok (apart _ hb _ ha)).2 (he.elim Or.inr Or.inl)
    · exact ht.2.1 ha hb he
  · intro a ha
    exact (Finset.mem_union.mp ha).elim (hs.2.2 a) (ht.2.2 a)

variable {M : Type*} [AddCommMonoid M]

def Attains (ok : Arc n → Prop) (cost : Arc n → M) (l r : Nat) (v : M) :=
  ∃ s : Arcs n, Fits ok l r s ∧ ∑ a ∈ s, cost a = v

theorem step (ok : Arc n → Prop) (cost : Arc n → M) (l r : Nat) (v : M) :
    Attains ok cost l r v ↔
      (v = 0 ∨ (l < r ∧ Attains ok cost (l+1) r v) ∨
        ∃ e : Arc n, e.left.val = l ∧ e.right.val < r ∧ ok e ∧
          ∃ x y, Attains ok cost (l+1) e.right.val x ∧
            Attains ok cost (e.right.val+1) r y ∧ cost e + (x+y) = v) := by
  constructor
  · rintro ⟨s,hs,rfl⟩
    by_cases empty : s = ∅
    · simp [empty]
    by_cases first : ∃ e ∈ s, e.left.val = l
    · obtain ⟨e,he,el⟩ := first
      classical
      let inside := s.filter (Within (l+1) e.right.val)
      let after := s.filter (Within (e.right.val+1) r)
      have er := (hs.2.2 e he).1.2
      have ih (a) (ha : a ∈ inside) := (Finset.mem_filter.mp ha).2
      have ah (a) (ha : a ∈ after) := (Finset.mem_filter.mp ha).2
      have part : insert e (inside ∪ after) = s := by
        ext a
        simp only [Finset.mem_insert,Finset.mem_union]
        constructor
        · rintro (rfl|hi|ht)
          · exact he
          · exact (Finset.mem_filter.mp hi).1
          · exact (Finset.mem_filter.mp ht).1
        · intro ha
          by_cases eq : a = e
          · exact Or.inl eq
          · exact Or.inr ((alternative hs he ha eq el).imp
              (fun h => Finset.mem_filter.mpr ⟨ha,h⟩) (fun h => Finset.mem_filter.mpr ⟨ha,h⟩))
      have sep : Disjoint inside after := Finset.disjoint_left.mpr (by
        intro a hi ht
        have h := (ih a hi).2
        have k := (ah a ht).1
        have ord := a.ordered
        simp only [Fin.lt_def] at ord
        omega)
      have fresh : e ∉ inside ∪ after := by
        intro h
        rcases Finset.mem_union.mp h with h|h
        · have := (ih e h).1
          omega
        · have := (ah e h).1
          have ord := e.ordered
          simp only [Fin.lt_def] at ord
          omega
      refine Or.inr (Or.inr ⟨e,el,er,(hs.2.2 e he).2,_,_,
        ⟨inside,restrict hs (Finset.filter_subset _ _) ih,rfl⟩,
        ⟨after,restrict hs (Finset.filter_subset _ _) ah,rfl⟩,?_⟩)
      conv_rhs => rw [← part,Finset.sum_insert fresh,Finset.sum_union sep]
    · obtain ⟨a,ha⟩ := Finset.nonempty_iff_ne_empty.mpr empty
      have h := (hs.2.2 a ha).1
      have ao := a.ordered
      simp only [Fin.lt_def] at ao
      refine Or.inr (Or.inl ⟨by obtain ⟨_,_⟩ := h; omega,s,restrict hs (by rfl) ?_,rfl⟩)
      intro u hu
      obtain ⟨ul,ur⟩ := (hs.2.2 u hu).1
      have ne : u.left.val ≠ l := fun eq => first ⟨u,hu,eq⟩
      exact ⟨by omega,ur⟩
  · rintro (rfl|⟨_,s,hs,rfl⟩|⟨e,el,er,legal,x,y,⟨s,hs,rfl⟩,⟨t,ht,rfl⟩,rfl⟩)
    · exact ⟨∅,by simp [Fits,IsPartialMatching,IsNoncrossing],by simp⟩
    · refine ⟨s,restrict hs (by rfl) ?_,rfl⟩
      intro a ha
      obtain ⟨al,ar⟩ := (hs.2.2 a ha).1
      exact ⟨by omega,ar⟩
    · have sep (a) (ha : a ∈ s) (b) (hb : b ∈ t) : Apart a b := by
        have ar := (hs.2.2 a ha).1.2
        have bl := (ht.2.2 b hb).1.1
        exact Or.inl (by omega)
      have disj : Disjoint s t := Finset.disjoint_left.mpr (by
        intro a ha hb
        exact (apart_ok (sep a ha a hb)).1 ⟨_,Or.inl rfl,Or.inl rfl⟩)
      have eo := e.ordered
      simp only [Fin.lt_def] at eo
      have both : Fits ok l r (s ∪ t) := by
        apply combine (restrict hs (by rfl) ?_) (restrict ht (by rfl) ?_) sep <;>
          intro a ha
        · obtain ⟨al,ar⟩ := (hs.2.2 a ha).1
          exact ⟨by omega,by omega⟩
        · obtain ⟨al,ar⟩ := (ht.2.2 a ha).1
          exact ⟨by omega,ar⟩
      have outer : Fits ok l r {e} := by
        refine ⟨?_,?_,?_⟩
        · intro a ha b hb _
          exact (Finset.mem_singleton.mp ha).trans (Finset.mem_singleton.mp hb).symm
        · intro a ha b hb
          simp_all [Arc.Crosses]
        · simpa using And.intro (show Within l r e from ⟨by omega,er⟩) legal
      have edgeSep (a) (ha : a ∈ s ∪ t) : Apart e a := by
        rcases Finset.mem_union.mp ha with h|h
        · obtain ⟨al,ar⟩ := (hs.2.2 a h).1
          exact Or.inr (Or.inr (Or.inl ⟨by omega,ar⟩))
        · have al := (ht.2.2 a h).1.1
          exact Or.inl (by omega)
      have fresh : e ∉ s ∪ t := fun h =>
        (apart_ok (edgeSep e h)).1 ⟨_,Or.inl rfl,Or.inl rfl⟩
      refine ⟨{e} ∪ (s ∪ t),combine outer both (by simpa using edgeSep),?_⟩
      simp [Finset.sum_insert fresh,Finset.sum_union disj]

variable [DecidableEq M]

def states (ok : Arc n → Prop) [DecidablePred ok] (cost : Arc n → M) :
    Nat → Nat → Nat → Finset M
  | 0, _, _ => {0}
  | fuel+1, l, r =>
    {0} ∪ (if l < r then states ok cost fuel (l+1) r else ∅) ∪
      (Finset.univ.filter (fun e : Arc n => e.left.val = l ∧ e.right.val < r ∧ ok e)).biUnion
        (fun e => (states ok cost fuel (l+1) e.right.val).biUnion fun x =>
          (states ok cost fuel (e.right.val+1) r).image fun y => cost e + (x+y))

theorem mem_states (ok : Arc n → Prop) [DecidablePred ok] (cost : Arc n → M)
    (fuel l r : Nat) (bound : r - l ≤ fuel) (v : M) :
    v ∈ states ok cost fuel l r ↔ Attains ok cost l r v := by
  induction fuel generalizing l r v with
  | zero =>
    rw [step]
    simp only [states,Finset.mem_singleton]
    constructor
    · exact Or.inl
    · rintro (h|⟨h,_⟩|⟨e,el,er,_⟩)
      · exact h
      · omega
      · have eo := e.ordered
        simp only [Fin.lt_def] at eo
        omega
  | succ fuel ih =>
    rw [step,states]
    simp only [Finset.mem_union,Finset.mem_singleton,Finset.mem_biUnion,Finset.mem_image,
      Finset.mem_filter,Finset.mem_univ,true_and]
    have skip : v ∈ (if l < r then states ok cost fuel (l+1) r else ∅) ↔
        l < r ∧ Attains ok cost (l+1) r v := by
      split <;> rename_i h
      · simpa only [h,true_and] using ih (l+1) r (by omega) v
      · simp [h]
    rw [skip,or_assoc]
    apply or_congr_right
    apply or_congr_right
    apply exists_congr
    intro e
    constructor
    · rintro ⟨⟨el,er,legal⟩,x,hx,y,hy,eq⟩
      have eo := e.ordered
      simp only [Fin.lt_def] at eo
      exact ⟨el,er,legal,x,y,(ih _ _ (by omega) _).mp hx,(ih _ _ (by omega) _).mp hy,eq⟩
    · rintro ⟨el,er,legal,x,y,hx,hy,eq⟩
      have eo := e.ordered
      simp only [Fin.lt_def] at eo
      exact ⟨⟨el,er,legal⟩,x,(ih _ _ (by omega) _).mpr hx,y,(ih _ _ (by omega) _).mpr hy,eq⟩

theorem full_states (w : Sequence n) (cost : Arc n → M) (v : M) :
    v ∈ states (fun e => 0 < edge w e) cost n 0 n ↔
      ∃ R : SecondaryStructure n, legal w R ∧ ∑ e ∈ R.arcs, cost e = v := by
  rw [mem_states _ _ _ _ _ (by omega)]
  constructor
  · rintro ⟨s,⟨hm,hn,h⟩,hv⟩
    exact ⟨⟨s,hm,hn⟩,fun e he => (h e he).2,hv⟩
  · rintro ⟨R,h,hv⟩
    exact ⟨R.arcs,⟨R.isPartialMatching,R.isNoncrossing,
      fun e he => ⟨⟨Nat.zero_le _,e.right.isLt⟩,h e he⟩⟩,hv⟩

def profile {k} (T : SecondaryStructure n) (dot : Fin n → Option (Fin k)) (e : Arc n) :
    Nat × Nat × (Fin k → Nat) :=
  (1,if e ∈ T.arcs then 0 else 1,fun g =>
    (if dot e.left = some g then 1 else 0) + (if dot e.right = some g then 1 else 0))

theorem sum_profile {k} (T : SecondaryStructure n) (dot : Fin n → Option (Fin k)) (s : Arcs n) :
    ∑ e ∈ s, profile T dot e =
      (s.card,(s.filter (· ∉ T.arcs)).card,∑ e ∈ s, (profile T dot e).2.2) := by
  induction s using Finset.induction_on with
  | empty => simp; rfl
  | @insert e s he ih =>
    rw [Finset.sum_insert he,ih,Finset.sum_insert he,Finset.card_insert_of_notMem he]
    by_cases h : e ∈ T.arcs
    · simp [profile,h,Finset.filter_insert,Nat.add_comm,Prod.mk_add_mk]
    · have h' : e ∉ s.filter (· ∉ T.arcs) := fun hm => he (Finset.mem_filter.mp hm).1
      simp [profile,h,Finset.filter_insert,h',Nat.add_comm,Prod.mk_add_mk]

theorem saturated_profiles {k} (w : Sequence n) (T : SecondaryStructure n)
    (ht : SixPair.Normal w T) (dot : Fin n → Option (Fin k)) (v : Fin k → Nat) :
    (∃ p o, (p,o,v) ∈ states (fun e => 0 < edge w e) (profile T dot) n 0 n ∧
      T.arcs.card ≤ p ∧ 0 < o) ↔
    ∃ R : SecondaryStructure n, legal w R ∧ SixPair.Normal w R ∧
      (∃ e ∈ R.arcs, e ∉ T.arcs) ∧ ∑ e ∈ R.arcs, (profile T dot e).2.2 = v := by
  constructor
  · rintro ⟨p,o,mem,big,pos⟩
    obtain ⟨R,hr,eq⟩ := (full_states _ _ _).mp mem
    rw [sum_profile,Prod.mk.injEq,Prod.mk.injEq] at eq
    obtain ⟨rfl,rfl,last⟩ := eq
    obtain ⟨e,he⟩ := Finset.card_pos.mp pos
    exact ⟨R,hr,(SixPair.saturated_iff ht hr).mp big,⟨e,Finset.mem_filter.mp he⟩,last⟩
  · rintro ⟨R,hr,normal,⟨e,he,out⟩,rfl⟩
    exact ⟨_,_,(full_states _ _ _).mpr ⟨R,hr,sum_profile _ _ _⟩,
      (SixPair.saturated_iff ht hr).mpr normal,
      Finset.card_pos.mpr ⟨e,Finset.mem_filter.mpr ⟨he,out⟩⟩⟩

def budgets {k} (w : Sequence n) (T : SecondaryStructure n) (dot : Fin n → Option (Fin k)) :=
  ((states (fun e => 0 < edge w e) (profile T dot) n 0 n).filter
    (fun s => T.arcs.card ≤ s.1 ∧ 0 < s.2.1)).image (fun s => s.2.2)

def RivalUse {k} (w : Sequence n) (T : SecondaryStructure n)
    (dot : Fin n → Option (Fin k)) (v : Fin k → Nat) :=
  ∃ R : SecondaryStructure n, legal w R ∧ SixPair.Normal w R ∧
    (∃ e ∈ R.arcs, e ∉ T.arcs) ∧ ∑ e ∈ R.arcs, (profile T dot e).2.2 = v

theorem mem_budgets {k} (w : Sequence n) (T : SecondaryStructure n)
    (ht : SixPair.Normal w T) (dot : Fin n → Option (Fin k)) (v : Fin k → Nat) :
    v ∈ budgets w T dot ↔ RivalUse w T dot v := by
  rw [RivalUse,← saturated_profiles w T ht dot v]
  constructor
  · intro hv
    obtain ⟨⟨p,o,t⟩,hm,rfl⟩ := Finset.mem_image.mp hv
    exact ⟨p,o,Finset.mem_filter.mp hm⟩
  · rintro ⟨p,o,hm⟩
    exact Finset.mem_image.mpr ⟨(p,o,v),Finset.mem_filter.mpr hm,rfl⟩

def minimalBudgets {k} (w : Sequence n) (T : SecondaryStructure n)
    (dot : Fin n → Option (Fin k)) :=
  let vs := budgets w T dot
  vs.filter fun v => ¬ ∃ u ∈ vs, (∀ i, u i ≤ v i) ∧ u ≠ v

theorem minimal_correct {k} (w : Sequence n) (T : SecondaryStructure n)
    (ht : SixPair.Normal w T) (dot : Fin n → Option (Fin k)) (v : Fin k → Nat) :
    v ∈ minimalBudgets w T dot ↔ RivalUse w T dot v ∧
      ¬ ∃ u, RivalUse w T dot u ∧ u < v := by
  simp only [minimalBudgets,Finset.mem_filter,mem_budgets w T ht dot,lt_iff_le_and_ne]
  rfl

private def sampleWord : Sequence 9 := ![.U,.U,.A,.A,.A,.U,.A,.A,.A]
private def sampleArcs : Finset (Arc 9) :=
  {⟨0,8,by decide⟩,⟨1,7,by decide⟩,⟨5,6,by decide⟩}
private def sample : SecondaryStructure 9 := ⟨sampleArcs,by decide,by decide⟩

private def sampleDot (i : Fin 9) : Option (Fin 1) :=
  if 2 ≤ i.val ∧ i.val ≤ 4 then some 0 else none

private def sampleTable : Finset (Nat × Nat × Nat) :=
  ((states (fun e => 0 < edge sampleWord e) (profile sample sampleDot) 9 0 9).filter
    (fun s => s.1 = 3)).image fun s => (s.1,s.2.1,s.2.2 0)

set_option linter.hashCommand false in
#guard sampleTable == {(3,0,0),(3,1,1),(3,2,1),(3,2,2),(3,3,1),(3,3,2),(3,3,3)}

example : SixPair.Normal sampleWord sample := by
  unfold SixPair.Normal
  decide

set_option linter.hashCommand false in
#guard (minimalBudgets sampleWord sample sampleDot).image (fun v => v 0) == {1}

#print axioms minimal_correct
#print axioms step
#print axioms full_states
#print axioms saturated_profiles
end IntervalSplit
