import WobbleModels.G1UniformFamily
namespace SixPair.UniformY
open RNA ShortLiteral ShortLiteral.Fragment GapRestriction WeightedGap

private def At (s : Fragment) (i j : Nat) :=
  ∃ e ∈ s.structureOf.arcs, e.left.val=i ∧ e.right.val=j

private theorem bounds (h : At s i j) : i<s.width ∧ j<s.width := by
  obtain ⟨e,_,rfl,rfl⟩ := h
  exact ⟨e.left.isLt,e.right.isLt⟩

private theorem cat_iff : At (cat a b) i j ↔ At a i j ∨
    ∃ x y, At b x y ∧ a.width+x=i ∧ a.width+y=j := by
  constructor
  · rintro ⟨e,he,rfl,rfl⟩
    rcases (SecondaryStructure.mem_appendConsecutive_iff _ _ _).mp he with
      ⟨v,hv,rfl⟩|⟨v,hv,rfl⟩
    · exact Or.inl ⟨v,hv,rfl,rfl⟩
    · exact Or.inr ⟨_,_,⟨v,hv,rfl,rfl⟩,rfl,rfl⟩
  · rintro (⟨e,he,rfl,rfl⟩|⟨x,y,⟨e,he,rfl,rfl⟩,rfl,rfl⟩)
    · exact ⟨_,(SecondaryStructure.left_mem_appendConsecutive_iff _ _ _).mpr he,rfl,rfl⟩
    · exact ⟨_,(SecondaryStructure.right_mem_appendConsecutive_iff _ _ _).mpr he,rfl,rfl⟩

private theorem wrap_iff : At (wrap a) i j ↔
    (i=0 ∧ j=a.width+1) ∨ ∃ x y, At a x y ∧ x+1=i ∧ y+1=j := by
  constructor
  · rintro ⟨e,he,rfl,rfl⟩
    rcases (SecondaryStructure.mem_wrapOuter_iff _ _).mp he with rfl|⟨v,hv,rfl⟩
    · exact Or.inl ⟨rfl,rfl⟩
    · exact Or.inr ⟨_,_,⟨v,hv,rfl,rfl⟩,rfl,rfl⟩
  · rintro (⟨rfl,rfl⟩|⟨x,y,⟨e,he,rfl,rfl⟩,rfl,rfl⟩)
    · exact ⟨_,SecondaryStructure.outer_mem_wrapOuter _,rfl,rfl⟩
    · exact ⟨_,(SecondaryStructure.interior_mem_wrapOuter_iff _ _).mpr he,rfl,rfl⟩

private structure MapData (a b : Fragment) where
  pos : Nat → Nat
  inc : StrictMono pos
  tail : ∀ x, pos (a.width+x)=b.width+x
  carry : ∀ {i j}, At a i j → At b (pos i) (pos j)
  cover : ∀ {i j}, At b i j →
    (∃ x y, At a x y ∧ pos x=i ∧ pos y=j) ∨
      ∀ k, k<a.width → pos k < i ∨ j < pos k

private theorem MapData.stop (d : MapData a b) : d.pos a.width=b.width := by simpa using d.tail 0
private theorem MapData.before (d : MapData a b) {i} (h : i<a.width) : d.pos i<b.width :=
  d.stop ▸ d.inc h

private def identity (a : Fragment) : MapData a a where
  pos := id
  inc := strictMono_id
  tail := fun _ => rfl
  carry := id
  cover := fun h => Or.inl ⟨_,_,h,rfl,rfl⟩

private def concat (d : MapData a b) (e : MapData c t) : MapData (cat a c) (cat b t) := by
  let f (i : Nat) := if i<a.width then d.pos i else b.width+e.pos (i-a.width)
  have left {i} (h : i<a.width) : f i=d.pos i := by simp [f,h]
  have right (i) : f (a.width+i)=b.width+e.pos i := by simp [f]
  refine ⟨f,?_,?_,?_,?_⟩
  · intro i j ij
    by_cases hj : j<a.width
    · rw [left (lt_trans ij hj),left hj]; exact d.inc ij
    by_cases hi : i<a.width
    · rw [left hi]; simp only [f,ite_eq_right hj]; have := d.before hi; omega
    · simp only [f,ite_eq_right hi,ite_eq_right hj]; exact Nat.add_lt_add_left (e.inc (by omega)) _
  · intro x
    change f (a.width+c.width+x) = b.width+t.width+x
    rw [Nat.add_assoc,right,e.tail,Nat.add_assoc]
  · intro i j h
    rcases cat_iff.mp h with h|⟨x,y,inside,rfl,rfl⟩
    · rw [left (bounds h).1,left (bounds h).2]
      exact cat_iff.mpr (Or.inl (d.carry h))
    · rw [right,right]
      exact cat_iff.mpr (Or.inr ⟨_,_,e.carry inside,rfl,rfl⟩)
  · intro i j h
    rcases cat_iff.mp h with h|⟨x,y,inside,rfl,rfl⟩
    · rcases d.cover h with ⟨x,y,old,rfl,rfl⟩|gap
      · exact Or.inl ⟨x,y,cat_iff.mpr (Or.inl old),left (bounds old).1,left (bounds old).2⟩
      · right; intro k _
        by_cases hk : k<a.width
        · rw [left hk]; exact gap k hk
        · have := (bounds h).2; simp only [f,ite_eq_right hk]; omega
    · rcases e.cover inside with ⟨u,v,old,rfl,rfl⟩|gap
      · exact Or.inl ⟨a.width+u,a.width+v,cat_iff.mpr (Or.inr ⟨_,_,old,rfl,rfl⟩),right _,right _⟩
      · right; intro k hk
        change k<a.width+c.width at hk
        by_cases hl : k<a.width
        · rw [left hl]; have := d.before hl; omega
        · have := gap (k-a.width) (by omega)
          simp only [f,ite_eq_right hl]; omega

private def enclose (d : MapData a b) : MapData (wrap a) (wrap b) := by
  let f : Nat → Nat := fun i => match i with
    | 0 => 0
    | x+1 => d.pos x+1
  refine ⟨f,?_,?_,?_,?_⟩
  · intro i j ij
    cases i <;> cases j <;> simp_all [f]
    exact d.inc (by omega)
  · intro x
    change f (a.width+2+x)=b.width+2+x
    rw [show a.width+2+x = (a.width+(x+1))+1 by omega]
    simp only [f,d.tail]; omega
  · intro i j h
    rcases wrap_iff.mp h with ⟨rfl,rfl⟩|⟨x,y,inside,rfl,rfl⟩
    · exact wrap_iff.mpr (Or.inl ⟨rfl,by simp [f,d.stop]⟩)
    · exact wrap_iff.mpr (Or.inr ⟨_,_,d.carry inside,rfl,rfl⟩)
  · intro i j h
    rcases wrap_iff.mp h with ⟨rfl,rfl⟩|⟨x,y,inside,rfl,rfl⟩
    · exact Or.inl ⟨_,_,wrap_iff.mpr (Or.inl ⟨rfl,rfl⟩),rfl,by simp [f,d.stop]⟩
    · rcases d.cover inside with ⟨u,v,old,rfl,rfl⟩|gap
      · exact Or.inl ⟨_,_,wrap_iff.mpr (Or.inr ⟨_,_,old,rfl,rfl⟩),rfl,rfl⟩
      · right; intro k hk
        change k<a.width+2 at hk
        cases k with
        | zero => exact Or.inl (Nat.zero_lt_succ _)
        | succ k =>
          change d.pos k+1<x+1 ∨ y+1<d.pos k+1
          by_cases lt : k<a.width
          · have := gap k lt; omega
          · have eq : k=a.width := by omega
            rw [eq,d.stop]; have := (bounds inside).2; omega

private def fromRestoration {a b : Fragment} (f : Fin a.width ↪o Fin b.width)
    (B : SecondaryStructure b.width) (inside : Internal f B)
    (eq : restore f B inside a.structureOf=b.structureOf) : MapData a b := by
  let pos (k : Nat) := if h : k<a.width then (f ⟨k,h⟩).val else b.width+(k-a.width)
  have old (k : Fin a.width) : pos k=(f k).val := by simp [pos,k.isLt]
  refine ⟨pos,?_,?_,?_,?_⟩
  · intro i j ij
    by_cases hj : j<a.width
    · have hi := lt_trans ij hj
      simpa only [pos,dite_eq_left hi,dite_eq_left hj] using
        (show (f ⟨i,hi⟩).val < (f ⟨j,hj⟩).val from f.strictMono ij)
    by_cases hi : i<a.width
    · simp only [pos,dite_eq_left hi,dite_eq_right hj]
      have := (f ⟨i,hi⟩).isLt; omega
    · simp only [pos,dite_eq_right hi,dite_eq_right hj]; omega
  · intro x; simp [pos]
  · rintro i j ⟨arc,mem,rfl,rfl⟩
    refine ⟨arcMap f arc,?_,(old _).symm,(old _).symm⟩
    rw [← eq]
    exact Finset.mem_union_left _ ((target_mem f a.structureOf arc).mpr mem)
  · rintro i j ⟨arc,mem,rfl,rfl⟩
    rw [← eq] at mem
    rcases Finset.mem_union.mp mem with mapped|added
    · obtain ⟨e,he,rfl⟩ := Finset.mem_map.mp mapped
      exact Or.inl ⟨_,_,⟨e,he,rfl,rfl⟩,old _,old _⟩
    · right; intro k hk
      simpa only [pos,dite_eq_left hk,Fin.lt_def] using inside arc added ⟨k,hk⟩

private theorem insertionMap {a b : Fragment} (h : TipInsertion n a b) : Nonempty (MapData a b) := by
  induction h with
  | keep => exact ⟨identity _⟩
  | tip => exact ⟨fromRestoration tipMap addedTip tip_internal tip_restore⟩
  | enclose _ ih => exact ih.elim fun d => ⟨enclose d⟩
  | append _ _ ih₁ ih₂ => exact ih₁.elim fun d => ih₂.elim fun e => ⟨concat d e⟩

theorem insertion_restore {a b : Fragment} (ins : TipInsertion n a b) :
    ∃ (f : Fin a.width ↪o Fin b.width) (B : SecondaryStructure b.width)
      (h : Internal f B), restore f B h a.structureOf = b.structureOf := by
  classical
  obtain ⟨d⟩ := insertionMap ins
  let f : Fin a.width ↪o Fin b.width := OrderEmbedding.ofStrictMono
    (fun i => (⟨d.pos i,d.before i.isLt⟩ : Fin b.width)) (fun _ _ lt => d.inc lt)
  let gap (e : Arc b.width) := ∀ i : Fin a.width, f i < e.left ∨ e.right < f i
  let B : SecondaryStructure b.width := {
    arcs := b.structureOf.arcs.filter gap
    isPartialMatching := fun {_} ha {_} hb => b.structureOf.isPartialMatching
      (Finset.mem_filter.mp ha).1 (Finset.mem_filter.mp hb).1
    isNoncrossing := fun {_} ha {_} hb => b.structureOf.isNoncrossing
      (Finset.mem_filter.mp ha).1 (Finset.mem_filter.mp hb).1 }
  have inside : Internal f B := fun _ he => (Finset.mem_filter.mp he).2
  refine ⟨f,B,inside,SecondaryStructure.ext ?_⟩
  ext e
  constructor
  · intro he
    rcases Finset.mem_union.mp he with mapped|added
    · obtain ⟨u,hu,rfl⟩ := Finset.mem_map.mp mapped
      obtain ⟨v,hv,hl,hr⟩ := d.carry (show At a u.left u.right from ⟨u,hu,rfl,rfl⟩)
      have eq : v=arcMap f u := Arc.ext (Fin.ext hl) (Fin.ext hr)
      exact eq ▸ hv
    · exact (Finset.mem_filter.mp added).1
  · intro he
    rcases d.cover (show At b e.left e.right from ⟨e,he,rfl,rfl⟩) with
      ⟨x,y,⟨u,hu,rfl,rfl⟩,hl,hr⟩ | all
    · have eq : arcMap f u=e := Arc.ext (Fin.ext hl) (Fin.ext hr)
      exact Finset.mem_union_left _ (Finset.mem_map.mpr ⟨u,hu,eq⟩)
    · exact Finset.mem_union_right _ (Finset.mem_filter.mpr ⟨he,fun i => all i i.isLt⟩)

theorem weighted_step (k) (design : ∃ w, WeightedGap.Designs w (shape (k+1)).structureOf) :
    ∃ v, WeightedGap.Designs v (shape k).structureOf := by
  obtain ⟨f,B,h,eq⟩ := insertion_restore (grow k)
  obtain ⟨w,hw⟩ := design
  exact ⟨_,restrict_weighted f B h (eq.symm ▸ hw)⟩

theorem unweighted_step (k) (design : ∃ w, SixPair.Designs w (shape (k+1)).structureOf) :
    ∃ v, SixPair.Designs v (shape k).structureOf := by
  obtain ⟨f,B,h,eq⟩ := insertion_restore (grow k)
  obtain ⟨w,hw⟩ := design
  exact ⟨_,restrict_unweighted f B h (eq.symm ▸ hw)⟩

#print axioms weighted_step
#print axioms unweighted_step
end SixPair.UniformY
