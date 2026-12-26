import HairpinMinimum.NativeHostGeometry
import HairpinMinimum.PlainSpace
namespace RNA.Hairpin.Locality.Windows.Native
open Forest

def inner (k x : Nat) := decide (8+k ≤ x ∧ x<8+k+15)
def outer (k x : Nat) := decide (x<8 ∨ 8+9*k+15 ≤ x)

def lowerShape (k : Nat) (a : Nat × Nat) :=
  (∃ j ≤ k, a=spinePair k 8 j) ∨ a=centerPair k 8 ∨ (∃ j ≤ k, a=sidePair k 8 j)
def upperShape (k : Nat) (a : Nat × Nat) :=
  a=(0,9*k+25) ∨ a=(3,6) ∨ (∃ j < k, a=spinePair k 8 j) ∨ (∃ j < k, a=sidePair k 8 (j+1))

private theorem lower_filter (k) (a : Nat × Nat) :
    (a ∈ (host k).endpoints 0 ∧ outer k a.1=false ∧ outer k a.2=false) ↔ lowerShape k a := by
  rw [host_iff]; unfold lowerShape
  simp only [outer,decide_eq_false_iff_not]
  constructor
  · rintro ⟨eq|eq|h,l,_⟩
    · subst a; simp at l
    · subst a; simp at l
    · exact h
  · intro h
    refine ⟨.inr (.inr h),?_⟩
    rcases h with ⟨j,hj,rfl⟩|rfl|⟨j,hj,rfl⟩ <;> dsimp [spinePair,centerPair,sidePair] <;> omega

private theorem upper_filter (k) (a : Nat × Nat) :
    (a ∈ (host k).endpoints 0 ∧ inner k a.1=false ∧ inner k a.2=false) ↔ upperShape k a := by
  rw [host_iff]; unfold upperShape
  simp only [inner,decide_eq_false_iff_not]
  constructor
  · rintro ⟨eq|eq|⟨j,hj,rfl⟩|rfl|⟨j,hj,rfl⟩,l,_⟩
    · exact .inl eq
    · exact .inr (.inl eq)
    · exact .inr (.inr (.inl ⟨j,by dsimp [spinePair] at l; omega,rfl⟩))
    · dsimp [centerPair] at l; omega
    · cases j with
      | zero => dsimp [sidePair] at l; omega
      | succ j => exact .inr (.inr (.inr ⟨j,by omega,rfl⟩))
  · rintro (rfl|rfl|⟨j,hj,rfl⟩|⟨j,hj,rfl⟩)
    · exact ⟨.inl rfl,by dsimp; omega⟩
    · exact ⟨.inr (.inl rfl),by dsimp; omega⟩
    · exact ⟨.inr (.inr (.inl ⟨j,by omega,rfl⟩)),by dsimp [spinePair]; omega⟩
    · exact ⟨.inr (.inr (.inr (.inr ⟨j+1,by omega,rfl⟩))),by dsimp [sidePair]; omega⟩

def lowerEmb (k) : Fin (NativeBottom.Len (k+1)) ↪o Fin (host k).symbols.length :=
  OrderEmbedding.ofStrictMono (fun i => ⟨8+i.val,by rw [host_length]; have := i.isLt; unfold NativeBottom.Len at this; omega⟩)
    (fun _ _ lt => Nat.add_lt_add_left lt 8)
def castTop (k) : Fin (NativeTop.Len k+13) ↪o Fin (host k).symbols.length :=
  OrderEmbedding.ofStrictMono (fun i => ⟨i.val,by rw [host_length]; have := i.isLt; unfold NativeTop.Len at this; omega⟩)
    (fun _ _ lt => lt)
def upperEmb (k) := (NativeTop.expand k 13).trans (castTop k)

private theorem lower_index (k) (a : Nat × Nat) : lowerShape k a ↔
    ∃ i : Fin (NativeBottom.Count (k+1)), a=(8+NativeBottom.left (k+1) i,8+NativeBottom.right (k+1) i) := by
  constructor
  · rintro (⟨j,h,rfl⟩|rfl|⟨j,h,rfl⟩)
    · refine ⟨⟨j,by unfold NativeBottom.Count; omega⟩,?_⟩
      simp [spinePair,NativeBottom.left,NativeBottom.right,show j<k+1 by omega]; omega
    · refine ⟨⟨k+1,by unfold NativeBottom.Count; omega⟩,?_⟩
      simp [centerPair,NativeBottom.left,NativeBottom.right]; omega
    · refine ⟨⟨k+2+j,by unfold NativeBottom.Count; omega⟩,?_⟩
      simp only [sidePair,NativeBottom.left,NativeBottom.right,Prod.mk.injEq]; split_ifs <;> omega
  · rintro ⟨i,rfl⟩
    have b : i.val < 2*(k+1)+1 := i.isLt
    by_cases h : i.val < k+1
    · refine .inl ⟨i.val,by omega,?_⟩
      simp [spinePair,NativeBottom.left,NativeBottom.right,h]; omega
    by_cases eq : i.val=k+1
    · exact .inr (.inl (by simp [eq,centerPair,NativeBottom.left,NativeBottom.right]; omega))
    refine .inr (.inr ⟨i.val-k-2,by omega,?_⟩)
    simp only [sidePair,NativeBottom.left,NativeBottom.right,Prod.mk.injEq]; split_ifs; omega

def upperPos (k i : Nat) := NativeTop.position k i + (if i < NativeTop.cut k then 0 else 13)
private theorem upper_coords (k) (i : Fin (NativeTop.Count k)) :
    (upperPos k (NativeTop.left k i),upperPos k (NativeTop.right k i)) =
    if i.val=0 then (0,9*k+25) else if i.val=1 then (3,6) else
    if i.val<k+2 then spinePair k 8 (i.val-2) else sidePair k 8 (i.val-k-2+1) := by
  have b : i.val < 2*k+2 := i.isLt
  simp only [NativeTop.left,NativeTop.right]; split_ifs <;>
    simp only [upperPos,NativeTop.position,NativeTop.spacing,NativeTop.size,NativeTop.cut,spinePair,sidePair,Prod.mk.injEq] <;>
    split_ifs <;> first | contradiction | omega

private theorem upper_index (k) (a : Nat × Nat) : upperShape k a ↔
    ∃ i : Fin (NativeTop.Count k), a=(upperPos k (NativeTop.left k i),upperPos k (NativeTop.right k i)) := by
  simp_rw [upper_coords]; constructor
  · rintro (rfl|rfl|⟨j,hj,rfl⟩|⟨j,hj,rfl⟩)
    · exact ⟨⟨0,by unfold NativeTop.Count; omega⟩,rfl⟩
    · exact ⟨⟨1,by unfold NativeTop.Count; omega⟩,rfl⟩
    · refine ⟨⟨j+2,by unfold NativeTop.Count; omega⟩,?_⟩
      change spinePair k 8 j = if j+2=0 then _ else if j+2=1 then _ else if j+2<k+2 then _ else _
      simp [show j+2≠1 by omega,show j+2<k+2 by omega]
    · refine ⟨⟨k+2+j,by unfold NativeTop.Count; omega⟩,?_⟩
      dsimp only
      split_ifs <;> first | rfl | omega | (congr 1; omega)
  · rintro ⟨i,rfl⟩
    have b : i.val < 2*k+2 := i.isLt
    split_ifs
    · exact .inl rfl
    · exact .inr (.inl rfl)
    · exact .inr (.inr (.inl ⟨i.val-2,by omega,rfl⟩))
    · exact .inr (.inr (.inr ⟨i.val-k-2,by omega,rfl⟩))

private theorem projected_mem {f : Forest} (D : Nat → Bool) (a : Arc f.symbols.length) :
    a ∈ (Trace.maskedTarget f.target (fun i => D i.val)).arcs ↔
      (a.left.val,a.right.val) ∈ f.endpoints 0 ∧ D a.left.val=false ∧ D a.right.val=false := by
  simp [Trace.maskedTarget,Forest.target]
  intros; rfl

theorem lower_projection (k) :
    Trace.maskedTarget (host k).target (fun i => outer k i.val) =
      (NativeBottom.target (k+1)).mapOrderEmbedding (lowerEmb k) := by
  apply SecondaryStructure.ext
  ext a
  rw [projected_mem,lower_filter,lower_index,SecondaryStructure.mem_mapOrderEmbedding_iff]
  constructor
  · rintro ⟨i,eq⟩
    refine ⟨NativeBottom.arc _ i,Finset.mem_image_of_mem _ (Finset.mem_univ _),?_⟩
    exact Arc.ext (Fin.ext (congrArg Prod.fst eq.symm)) (Fin.ext (congrArg Prod.snd eq.symm))
  · rintro ⟨b,hb,rfl⟩
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp hb
    exact ⟨i,rfl⟩

theorem upper_projection (k) :
    Trace.maskedTarget (host k).target (fun i => inner k i.val) =
      (NativeTop.compressed k).mapOrderEmbedding (upperEmb k) := by
  apply SecondaryStructure.ext
  ext a
  rw [projected_mem,upper_filter,upper_index,SecondaryStructure.mem_mapOrderEmbedding_iff]
  constructor
  · rintro ⟨i,eq⟩
    refine ⟨NativeTop.arc _ i,Finset.mem_image_of_mem _ (Finset.mem_univ _),?_⟩
    exact Arc.ext (Fin.ext (congrArg Prod.fst eq.symm)) (Fin.ext (congrArg Prod.snd eq.symm))
  · rintro ⟨b,hb,rfl⟩
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp hb
    exact ⟨i,rfl⟩

#print axioms upper_projection
#print axioms lower_projection
end RNA.Hairpin.Locality.Windows.Native
