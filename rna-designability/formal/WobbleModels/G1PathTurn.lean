import WobbleModels.G1PathRows
namespace SixPair.Planted
open BackbonePath
def Light (ks : List Tree) := ∀ a ∈ ks, wt a ≤ 2

theorem ray_slice {t c : Tree} {ls rs : List Tree} (h : children t = ls ++ c :: rs)
    (ray : Ray c) (small : Light (ls ++ rs)) : Ray t := by
  cases t <;> rcases ls with _ | ⟨x,_ | ⟨y,_ | ⟨z,ls⟩⟩⟩ <;>
    simp [children] at h <;>
    (repeat' first | contradiction | rcases h with ⟨_,h⟩) <;> subst_vars <;>
    simp_all [Light] <;>
    grind only [Ray.one,Ray.twoL,Ray.twoR,Ray.threeL,Ray.threeM,Ray.threeR]

theorem ray_choice {t : Tree} (h : Ray t) :
    t = .tip ∨ ∃ ls c rs, children t = ls ++ c :: rs ∧ Ray c ∧ Light (ls ++ rs) := by
  cases h with
  | tip => exact Or.inl rfl
  | one ray => exact Or.inr ⟨[],_,[],rfl,ray,by simp [Light]⟩
  | twoL ray sm => exact Or.inr ⟨[],_,[_],rfl,ray,by simpa [Light] using sm⟩
  | twoR sm ray => exact Or.inr ⟨[_],_,[],rfl,ray,by simpa [Light] using sm⟩
  | threeL ray u v => exact Or.inr ⟨[],_,[_,_],rfl,ray,by simpa [Light] using And.intro u v⟩
  | threeM u ray v => exact Or.inr ⟨[_],_,[_],rfl,ray,by simpa [Light] using And.intro u v⟩
  | threeR u v ray => exact Or.inr ⟨[_,_],_,[],rfl,ray,by simpa [Light] using And.intro u v⟩

theorem child_decreases {t c : Tree} (h : c ∈ children t) : sizeOf c < sizeOf t := by
  cases t <;> simp [children] at h <;> rcases h with rfl | rfl | rfl <;> simp +arith

theorem turn_choice {t outside : Tree} (h : Inside (wt outside) t) :
    ∃ ls c rs, children t = ls ++ c :: rs ∧
      (Inside (nodeWeight (rs ++ outside :: ls)) c ∨
       (Ray c ∧ ∀ e, children e = rs ++ outside :: ls → Ray e)) := by
  generalize eq : wt outside = k at h
  cases h with
  | one sub => exact ⟨[],_,[],rfl,Or.inl (by simpa [nodeWeight,load,eq] using sub)⟩
  | twoL sub =>
    refine ⟨[],_,[_],rfl,Or.inl ?_⟩
    convert sub using 1 <;> simp [nodeWeight,load,eq] <;> omega
  | twoR sub =>
    refine ⟨[_],_,[],rfl,Or.inl ?_⟩
    convert sub using 1 <;> simp [nodeWeight,load,eq] <;> omega
  | threeL sub =>
    refine ⟨[],_,[_,_],rfl,Or.inl ?_⟩
    convert sub using 1 <;> simp [nodeWeight,load,eq] <;> omega
  | threeM sub =>
    refine ⟨[_],_,[_],rfl,Or.inl ?_⟩
    convert sub using 1 <;> simp [nodeWeight,load,eq] <;> omega
  | threeR sub =>
    refine ⟨[_,_],_,[],rfl,Or.inl ?_⟩
    convert sub using 1 <;> simp [nodeWeight,load,eq] <;> omega
  | turn₂ small a b =>
    refine ⟨[],_,[_],rfl,Or.inr ⟨a,fun e h => ?_⟩⟩
    exact ray_slice (ls := []) (rs := [outside]) h b (by simpa [Light,eq] using small)
  | turnLM small a b hc =>
    refine ⟨[],_,[_,_],rfl,Or.inr ⟨a,fun e h => ?_⟩⟩
    exact ray_slice (ls := []) (rs := [_,outside]) h b (by simpa [Light,eq] using And.intro hc small)
  | turnLR small a hb c =>
    refine ⟨[],_,[_,_],rfl,Or.inr ⟨a,fun e h => ?_⟩⟩
    exact ray_slice (ls := [_]) (rs := [outside]) h c (by simpa [Light,eq] using And.intro hb small)
  | turnMR small ha b c =>
    refine ⟨[_],_,[_],rfl,Or.inr ⟨b,fun e h => ?_⟩⟩
    exact ray_slice (ls := []) (rs := [outside,_]) h c (by simpa [Light,eq] using And.intro small ha)

#print axioms turn_choice
end SixPair.Planted
