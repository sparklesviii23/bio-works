import HairpinMinimum.TopMatching
import HairpinMinimum.BottomGeometry
import HairpinMinimum.BandConclusion
namespace RNA.Hairpin.Locality.Height
open Forest Forest.BandControl
open BottomRun (append_len append_ep geom_card transport_design)

private theorem inner_length (d) : (topInner d).symbols.length = 7*d+1 := by
  induction d with
  | zero => rfl
  | succ d ih => simp [topInner,middle,symbols,append_len,ih]; omega

theorem top_length (d) : (topChain d).symbols.length = Len d := by
  simp [topChain_eq,symbols,append_len,inner_length,Len]

private theorem inner_step (d p) : (topInner (d+1)).endpoints p =
    (p,p+7*d+7) :: (p+2,p+4) :: (topInner d).endpoints (p+5) := by
  simp [topInner,middle,endpoints,symbols,append_len,inner_length,append_ep]; omega

private theorem top_list (d) : (topChain d).endpoints 0 =
    (0,7*d+8) :: ((topInner d).endpoints 1 ++ [(7*d+3,7*d+5)]) := by
  simp [topChain_eq,endpoints,symbols,append_len,inner_length,append_ep]
  omega

private theorem inner_shape (d p) {v} (h : v ∈ (topInner d).endpoints p) :
    ∃ k < d, v = (p+5*k,p+7*d-2*k) ∨ v = (p+5*k+2,p+5*k+4) := by
  induction d generalizing p with
  | zero => simp [topInner,blocks,endpoints] at h
  | succ d ih =>
    rw [inner_step] at h
    rcases List.mem_cons.mp h with e|h
    · exact ⟨0,by omega,.inl (by rw [e]; congr 1)⟩
    rcases List.mem_cons.mp h with e|h
    · exact ⟨0,by omega,.inr (by simp [e])⟩
    obtain ⟨k,hk,e|e⟩ := ih (p+5) h
    · exact ⟨k+1,by omega,.inl (by rw [e]; congr 1 <;> omega)⟩
    · exact ⟨k+1,by omega,.inr (by rw [e]; congr 1 <;> omega)⟩

private theorem inner_count (d p) : ((topInner d).endpoints p).length = 2*d ∧
    ((topInner d).endpoints p).Nodup := by
  induction d generalizing p with
  | zero => simp [topInner,blocks,endpoints]
  | succ d ih =>
    obtain ⟨len,nd⟩ := ih (p+5)
    have lower {v} (h : v ∈ (topInner d).endpoints (p+5)) : p+5 ≤ v.1 := by
      obtain ⟨k,hk,rfl|rfl⟩ := inner_shape _ _ h <;> dsimp <;> omega
    rw [inner_step]
    simp only [List.length_cons,len,List.nodup_cons,List.mem_cons,not_or]
    exact ⟨by omega,⟨by rintro eq; have := congrArg Prod.fst eq; simp at this,
      fun h => by have := lower h; dsimp at this; omega⟩,
      fun h => by have := lower h; dsimp at this; omega,nd⟩

private theorem top_count (d) : ((topChain d).endpoints 0).toFinset.card = Count d := by
  obtain ⟨len,nd⟩ := inner_count d 1
  have bounds {v} (h : v ∈ (topInner d).endpoints 1) : 0 < v.1 ∧ v.1 < 7*d+3 := by
    obtain ⟨k,hk,rfl|rfl⟩ := inner_shape _ _ h <;> dsimp <;> omega
  rw [List.toFinset_card_of_nodup]
  · simp [top_list,len,Count]
  · rw [top_list,List.nodup_cons,List.mem_append,List.nodup_append]
    simp only [List.mem_cons,List.mem_nil_iff,or_false,List.nodup_cons,List.nodup_nil,
      not_false_eq_true,and_self,nd,true_and,not_or]
    refine ⟨⟨fun h => by have := (bounds h).1; dsimp at this; omega,by intro eq; have := congrArg Prod.fst eq; dsimp at this; omega⟩,?_⟩
    intro x h
    have := (bounds h).2
    simpa [List.mem_cons,List.mem_nil_iff] using (show x ≠ (7*d+3,7*d+5) by rintro rfl; omega)

private theorem letters {d} {a : Arc (Len d)} (h : (a.left.val,a.right.val) ∈ (topChain d).endpoints 0) :
    a.left.val+1 < a.right.val ∧ Compatible (word d a.left) (word d a.right) := by
  have solveAU (i j : Fin (Count d)) (l : a.left.val = (apos d i).val) (r : a.right.val = (upos d j).val) :
      Compatible (word d a.left) (word d a.right) := by rw [Fin.ext l,Fin.ext r,at_A,at_U]; decide
  have solveUA (i j : Fin (Count d)) (l : a.left.val = (upos d j).val) (r : a.right.val = (apos d i).val) :
      Compatible (word d a.left) (word d a.right) := by rw [Fin.ext l,Fin.ext r,at_A,at_U]; decide
  rw [top_list] at h
  rcases List.mem_cons.mp h with e|h
  · obtain ⟨l,r⟩ := Prod.mk.inj e
    refine ⟨by omega,solveAU ⟨0,by unfold Count; omega⟩ ⟨2*d+1,by unfold Count; omega⟩ ?_ ?_⟩
    · simpa [apos] using l
    · simpa [upos,show ¬2*d+1 < 2*d by omega] using r
  rcases List.mem_append.mp h with h | h
  · obtain ⟨k,hk,e|e⟩ := inner_shape _ _ h
    · obtain ⟨l,r⟩ := Prod.mk.inj e
      refine ⟨by omega,solveUA ⟨2*d-k,by unfold Count; omega⟩ ⟨2*k,by unfold Count; omega⟩ ?_ ?_⟩
      · simp [upos,show 2*k < 2*d by omega,l]
      · simp [apos,show ¬2*d-k ≤ d by omega,r]; omega
    · obtain ⟨l,r⟩ := Prod.mk.inj e
      refine ⟨by omega,solveUA ⟨k+1,by unfold Count; omega⟩ ⟨2*k+1,by unfold Count; omega⟩ ?_ ?_⟩
      · simp [upos,show 2*k+1 < 2*d by omega,l]; omega
      · simp [apos,show k+1 ≤ d by omega,r]; omega
  · obtain ⟨l,r⟩ := Prod.mk.inj (List.mem_singleton.mp h)
    refine ⟨by omega,solveAU ⟨2*d+1,by unfold Count; omega⟩ ⟨2*d,by unfold Count; omega⟩ ?_ ?_⟩
    · simp [apos,show ¬2*d+1 ≤ d by omega,l]; omega
    · simp [upos,r]

/-- Every length, including the empty middle chain. The physical word uses
C at every unpaired site; no G is present. -/
theorem top_unique (d) (U : SecondaryStructure (Len d))
    (geom : geometry U = ((topChain d).endpoints 0).toFinset) : UniqueAt 1 (word d) U := by
  have legal (a) (ha : a ∈ U.arcs) := by
    have mem : (a.left.val,a.right.val) ∈ geometry U := Finset.mem_image_of_mem _ ha
    rw [geom,List.mem_toFinset] at mem
    exact letters mem
  apply unique_of_full d U ⟨fun a h => (legal a h).1,fun a h => (legal a h).2⟩
  rw [← geom_card,geom,top_count]

theorem top_designable (d) : (topChain d).Designable 1 := by
  apply (design_iff_word _ _).mpr
  apply transport_design (top_length d) _ _ (target_open _) (word d)
  intro U geom op
  have uniq := top_unique d U (geom.trans (target_geometry _))
  exact ⟨⟨uniq.1,op⟩,fun S h ne => uniq.2 S h.1 ne⟩

#print axioms top_unique
#print axioms top_designable
end RNA.Hairpin.Locality.Height
