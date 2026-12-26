import HairpinMinimum.BottomAU
import HairpinMinimum.MarkedExpansion
namespace RNA.Hairpin.Locality.BottomRun
open Forest Forest.BandControl

theorem append_len (f g : Forest) : (f.append g).symbols.length = f.symbols.length + g.symbols.length := by
  induction f <;> simp_all [Forest.append,symbols] <;> omega
theorem append_ep (f g : Forest) (p : Nat) :
    (f.append g).endpoints p = f.endpoints p ++ g.endpoints (p+f.symbols.length) := by
  induction f generalizing p with
  | nil => simp [Forest.append,symbols,endpoints]
  | dot r ih | blocked r ih =>
    simpa [Forest.append,endpoints,symbols,Nat.add_assoc,Nat.add_comm,Nat.add_left_comm] using ih (p+1)
  | pair i r _ ih =>
    simp [Forest.append,endpoints,symbols,ih,List.append_assoc,Nat.add_assoc,Nat.add_comm,Nat.add_left_comm]
    congr 1; omega

private theorem step_ep (d p : Nat) : (chain (d+1)).endpoints p =
    (p,p+7*d+17) :: (p+2,p+4) :: (chain d).endpoints (p+5) := by
  simp [chain,middle,endpoints,symbols,append_len,chain_length,append_ep]
  omega

private theorem base_ep (p : Nat) : (chain 0).endpoints p =
    [(p,p+10),(p+2,p+4),(p+7,p+9)] := by
  simp [chain,bottom,hairpin,endpoints,symbols]

private def Shape (d p : Nat) (v : Nat × Nat) :=
  (∃ k ≤ d, v = (p+5*k,p+7*d+10-2*k)) ∨
  (∃ k ≤ d, v = (p+5*k+2,p+5*k+4)) ∨ v = (p+5*d+7,p+5*d+9)

private theorem classify (d p : Nat) {v} (h : v ∈ (chain d).endpoints p) : Shape d p v := by
  induction d generalizing p with
  | zero =>
    rw [base_ep] at h
    simp only [List.mem_cons,List.mem_nil_iff,or_false] at h
    simpa [Shape] using h
  | succ d ih =>
    rw [step_ep] at h
    rcases List.mem_cons.mp h with e|h
    · exact .inl ⟨0,by omega,by rw [e]; congr 1⟩
    rcases List.mem_cons.mp h with e|h
    · exact .inr (.inl ⟨0,by omega,by simp [e]⟩)
    rcases ih (p+5) h with ⟨k,hk,e⟩|⟨k,hk,e⟩|e
    · exact .inl ⟨k+1,by omega,by rw [e]; congr 1 <;> omega⟩
    · exact .inr (.inl ⟨k+1,by omega,by rw [e]; congr 1 <;> omega⟩)
    · exact .inr (.inr (by rw [e]; congr 1 <;> omega))

private theorem size_list (d p : Nat) : ((chain d).endpoints p).length = 2*d+3 ∧
    ((chain d).endpoints p).Nodup := by
  induction d generalizing p with
  | zero => simp [base_ep]
  | succ d ih =>
    obtain ⟨len,nd⟩ := ih (p+5)
    have lower {v} (h : v ∈ (chain d).endpoints (p+5)) : p+5 ≤ v.1 := by
      rcases classify _ _ h with ⟨_,_,rfl⟩|⟨_,_,rfl⟩|rfl <;> dsimp <;> omega
    rw [step_ep]
    simp only [List.length_cons,len,List.nodup_cons,List.mem_cons,not_or]
    exact ⟨by omega,⟨by rintro eq; have := congrArg Prod.fst eq; simp at this,
      fun h => by have := lower h; dsimp at this; omega⟩,fun h => by have := lower h; dsimp at this; omega,nd⟩

theorem geom_card {n} (T : SecondaryStructure n) : (geometry T).card = pairCount T := by
  apply Finset.card_image_of_injOn
  intro a _ b _ eq
  exact Arc.ext (Fin.ext (congrArg Prod.fst eq)) (Fin.ext (congrArg Prod.snd eq))

theorem target_size (d) : pairCount (chain d).target = 2*d+3 := by
  rw [← geom_card,target_geometry,List.toFinset_card_of_nodup (size_list d 0).2]
  exact (size_list d 0).1

private theorem satisfies {d} (hd : 0 < d) {S : SecondaryStructure (7*d+11)}
    (legal : Legal 1 (chainMask d) (word d) S) (size : pairCount S = 2*d+3)
    {v} (h : v ∈ (chain d).endpoints 0) : v ∈ geometry S := by
  have add {x y : Nat} (hit : ∃ a ∈ S.arcs, a.left.val = x ∧ a.right.val = y) :
      (x,y) ∈ geometry S := by
    obtain ⟨a,ha,l,r⟩ := hit
    exact Finset.mem_image.mpr ⟨a,ha,Prod.ext l r⟩
  rcases classify _ _ h with ⟨k,hk,rfl⟩|⟨k,hk,rfl⟩|rfl <;> simp only [Nat.zero_add]
  · by_cases z : k = 0
    · simpa [z] using add (outer_AU d hd S legal size).1
    have hit := nested_CG d hd S legal size ⟨k-1,by omega⟩
    convert add hit using 2 <;> simp [leftC,rightG,show k-1 < d by omega] <;> omega
  · by_cases eq : k = d
    · subst k
      simpa [leftC,rightG] using add (nested_CG d hd S legal size ⟨d,by omega⟩)
    by_cases z : k = 0
    · simpa [z] using add (outer_AU d hd S legal size).2
    exact add (middle_AU d hd S legal size k (by omega) (by omega))
  · exact add (forced_inner_pair d hd S legal size)

theorem full_geometry {d} (hd : 0 < d) {S : SecondaryStructure (7*d+11)}
    (legal : Legal 1 (chainMask d) (word d) S) (size : pairCount S = 2*d+3) :
    geometry S = ((chain d).endpoints 0).toFinset := by
  symm
  apply Finset.eq_of_subset_of_card_le
  · exact fun _ mem => satisfies hd legal size (List.mem_toFinset.mp mem)
  · rw [geom_card,size,List.toFinset_card_of_nodup (size_list d 0).2,(size_list d 0).1]

theorem target_letters {d} (hd : 0 < d) {a : Arc (7*d+11)}
    (mem : (a.left.val,a.right.val) ∈ (chain d).endpoints 0) :
    a.left.val+1 < a.right.val ∧ Compatible (word d a.left) (word d a.right) := by
  have letters {x y : Nucleotide} (hl : word d a.left = x) (hr : word d a.right = y)
      (cp : Compatible x y) : Compatible (word d a.left) (word d a.right) := by rwa [hl,hr]
  rcases classify _ _ mem with ⟨k,hk,h⟩|⟨k,hk,h⟩|h <;>
    simp only [Prod.mk.injEq,Nat.zero_add] at h <;> obtain ⟨l,r⟩ := h <;> refine ⟨by omega,?_⟩
  · by_cases z : k = 0
    · apply letters (x := .A) (y := .U) _ _ (by decide)
      all_goals unfold word; first | rw [l] | rw [r]
      all_goals simp (disch := omega) only [ite_eq_left, ite_eq_right]
    · apply letters (x := .C) (y := .G) _ _ (by decide)
      all_goals unfold word; first | rw [l] | rw [r]
      all_goals simp (disch := omega) only [ite_eq_left, ite_eq_right]
  · by_cases z : k = d
    · apply letters (x := .C) (y := .G) _ _ (by decide)
      all_goals unfold word; first | rw [l] | rw [r]
      all_goals simp (disch := omega) only [ite_eq_left, ite_eq_right]
    · apply letters (x := .A) (y := .U) _ _ (by decide)
      all_goals unfold word; first | rw [l] | rw [r]
      all_goals simp (disch := omega) only [ite_eq_left, ite_eq_right]
  · apply letters (x := .G) (y := .C) _ _ (by decide)
    · simp [word,l,show ¬5*d+7 < 5*d by omega]
    · simp [word,r,show ¬5*d+9 < 5*d by omega]
      omega

theorem transport_design {n m} (h : n = m) (A : Fin n → Bool)
    (T : SecondaryStructure n) (op : ∀ a ∈ T.arcs, OpenEnds A a) (w : Sequence m)
    (test : ∀ U : SecondaryStructure m, geometry U = geometry T →
      (∀ a ∈ U.arcs, OpenEnds (fun i => A (Fin.cast h.symm i)) a) →
      MarkedUnique 1 (fun i => A (Fin.cast h.symm i)) w U) :
    ∃ v, MarkedUnique 1 A v T := by
  subst m
  exact ⟨w,test T rfl op⟩

theorem bottom_designable (d) (hd : 0 < d) : (chain d).Designable 1 := by
  apply (design_iff_word _ _).mpr
  apply transport_design (chain_length d) _ _ (target_open _) (word d)
  intro U geom op
  change MarkedUnique 1 (chainMask d) (word d) U
  rw [target_geometry] at geom
  have admiss (a) (ha : a ∈ U.arcs) := by
    have mem : (a.left.val,a.right.val) ∈ geometry U := Finset.mem_image_of_mem _ ha
    rw [geom,List.mem_toFinset] at mem
    exact target_letters hd mem
  have count : pairCount U = 2*d+3 := by
    rw [← geom_card,geom,List.toFinset_card_of_nodup (size_list d 0).2,(size_list d 0).1]
  refine ⟨⟨⟨fun a h => (admiss a h).1,fun a h => (admiss a h).2⟩,op⟩,?_⟩
  intro S hs ne
  have le := score_bound d S hs.1
  by_contra! ge
  exact ne (geometry_injective ((full_geometry hd hs (by omega)).trans geom.symm))

#print axioms bottom_designable
#print axioms full_geometry
end RNA.Hairpin.Locality.BottomRun
