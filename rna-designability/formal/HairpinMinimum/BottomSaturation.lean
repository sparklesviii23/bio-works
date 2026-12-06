import HairpinMinimum.BottomPartners
namespace RNA.Hairpin.Locality.BottomRun
open Forest Forest.BandControl

private theorem append_symbols (l r : Forest) : (l.append r).symbols = l.symbols ++ r.symbols := by
  induction l <;> simp_all [Forest.append,symbols,List.append_assoc]

private theorem prefix_block (d k : Nat) (hk : k ≤ d) :
    (chain d).symbols[5*k+3]? = some 'x' := by
  induction d generalizing k with
  | zero =>
    have : k = 0 := by omega
    subst k
    decide
  | succ d ih =>
    have eq : (chain (d+1)).symbols = ['(','.','(','x',')'] ++ (chain d).symbols ++ ['.',')'] := by
      simp [chain,middle,symbols,append_symbols]
    rw [eq,List.append_assoc]
    cases k with
    | zero => rfl
    | succ k =>
      rw [show 5*(k+1)+3 = 5+(5*k+3) by omega,List.getElem?_append_right (by simp)]
      simp only [List.length_cons,List.length_nil,Nat.reduceAdd,Nat.add_sub_cancel_left]
      rw [List.getElem?_append_left (by rw [chain_length]; omega)]
      exact ih k (by omega)

/-- A second cover of size 2d+3, comprising all A sites and every available
C before the alternating run. The two exceptional C sites occur last. -/
def coverSite (d : Nat) (j : Fin (2*d+3)) : Fin (7*d+11) :=
  ⟨if j.val = 0 then 0 else if j.val ≤ d then 5*(j.val-1)+2
    else if j.val ≤ 2*d then 5*(j.val-d) else if j.val = 2*d+1 then 5*d+2 else 5*d+9,
    by have := j.isLt; split <;> (try split) <;> (try split) <;> (try split) <;> omega⟩

private theorem covers_A (d) (i : Fin (7*d+11)) (w : word d i = .A) :
    ∃ j, coverSite d j = i := by
  unfold word at w
  split at w
  · rename_i h
    rcases h with z|⟨lt,r⟩
    · exact ⟨⟨0,by omega⟩,Fin.ext (by simpa [coverSite] using z.symm)⟩
    · refine ⟨⟨i.val/5+1,by omega⟩,Fin.ext ?_⟩
      simp [coverSite,show i.val/5+1 ≤ d by omega]
      omega
  · split at w <;> (try split at w) <;> contradiction

private theorem covers_left_C (d) (hd : 0 < d) (i : Fin (7*d+11)) (w : word d i = .C)
    (op : chainMask d i = false) (lt : i.val < 5*d+10) : ∃ j, coverSite d j = i := by
  have nb (k) (hk : k ≤ d) : i.val ≠ 5*k+3 := by
    intro eq
    have hh : (chain d).symbols[i.val]? = some 'x' := eq ▸ prefix_block d k hk
    rw [List.getElem?_eq_getElem (by rw [chain_length]; exact i.isLt)] at hh
    simp [chainMask,mask,Option.some.inj hh] at op
  have never (t) (ht : t = 6 ∨ t = 8) : i.val ≠ 5*d+t := by
    intro eq
    have hh : chainMask d i = true := by
      apply closed_at
      rcases ht with rfl|rfl <;> omega
    simp_all
  unfold word at w
  split at w <;> try contradiction
  split at w <;> try contradiction
  split at w <;> try contradiction
  rename_i na ng nu
  by_cases regular : i.val ≤ 5*d
  · have neq := nb (i.val/5) (by omega)
    have rem : i.val % 5 = 0 := by omega
    refine ⟨⟨d+i.val/5,by omega⟩,Fin.ext ?_⟩
    simp [coverSite,Nat.ne_of_gt hd,show ¬d+i.val/5 ≤ d by omega,
      show d+i.val/5 ≤ 2*d by omega]
    omega
  · have n3' := nb d (le_refl _)
    have n6 := never 6 (Or.inl rfl)
    have n8 := never 8 (Or.inr rfl)
    have e : i.val = 5*d+2 ∨ i.val = 5*d+9 := by omega
    rcases e with e|e
    · exact ⟨⟨2*d+1,by omega⟩,Fin.ext (by simpa [coverSite,show ¬2*d+1 ≤ d by omega,show ¬2*d+1 ≤ 2*d by omega] using e.symm)⟩
    · exact ⟨⟨2*d+2,by omega⟩,Fin.ext (by simpa [coverSite,show ¬2*d+2 ≤ d by omega,show ¬2*d+2 ≤ 2*d by omega] using e.symm)⟩

private theorem G_lower (d) (i : Fin (7*d+11)) (w : word d i = .G) : 5*d+4 ≤ i.val := by
  unfold word at w
  split at w <;> try contradiction
  split at w
  · rename_i h
    omega
  · split at w <;> contradiction

theorem cover_saturated (d) (hd : 0 < d) (S : SecondaryStructure (7*d+11))
    (legal : Legal 1 (chainMask d) (word d) S) (size : pairCount S = 2*d+3) :
    ∀ j, ∃ a ∈ S.arcs, a.Incident (coverSite d j) := by
  have terminal (i : Fin (7*d+11)) (h : i.val = 7*d+10) : word d i = .U := by
    simp [word,h,show ¬7*d+10 < 5*d by omega,show 7*d+10 ≠ 5*d+4 by omega,show 7*d+10 ≠ 5*d+7 by omega]
  have first (i : Fin (7*d+11)) (h : i.val = 5*d+10) : word d i = .G := by
    simp [word,h,show 5*d+10 < 7*d+10 by omega]
  have cover (a) (ha : a ∈ S.arcs) : ∃ j, a.Incident (coverSite d j) := by
    have comp := legal.1.2 a ha
    have op := legal.2 a ha
    have asLeft {j} (eq : coverSite d j = a.left) : a.Incident (coverSite d j) := .inl eq
    have asRight {j} (eq : coverSite d j = a.right) : a.Incident (coverSite d j) := .inr eq
    have cases' (l r : Nucleotide) (h : Compatible l r) :
        l = .A ∨ r = .A ∨ (l = .C ∧ r = .G) ∨ (l = .G ∧ r = .C) := by
      revert h; cases l <;> cases r <;> decide
    rcases cases' _ _ comp with l|r|⟨c,g⟩|⟨g,c⟩
    · obtain ⟨j,e⟩ := covers_A _ _ l
      exact ⟨j,asLeft e⟩
    · obtain ⟨j,e⟩ := covers_A _ _ r
      exact ⟨j,asRight e⟩
    · have bound : a.right.val < 7*d+10 := by
        have ne : a.right.val ≠ 7*d+10 := fun h => by rw [terminal _ h] at g; contradiction
        have := a.right.isLt
        omega
      have lt : a.left.val < 5*d+10 := by
        by_contra! h
        exact right_run d S legal.1 size a ha h bound
      obtain ⟨j,e⟩ := covers_left_C _ hd _ c op.1 lt
      exact ⟨j,asLeft e⟩
    · have bound : a.right.val < 7*d+10 := by
        have ne : a.right.val ≠ 7*d+10 := fun h => by rw [terminal _ h] at c; contradiction
        have := a.right.isLt
        omega
      have lo := G_lower _ _ g
      have lt : a.right.val < 5*d+10 := by
        by_contra! h
        have ne : a.right.val ≠ 5*d+10 := fun h => by rw [first _ h] at c; contradiction
        by_cases q : 5*d+10 ≤ a.left.val
        · exact right_run d S legal.1 size a ha q bound
        · exact no_inner_to_run d hd S legal size a ha lo (by omega) (by omega)
      obtain ⟨j,e⟩ := covers_left_C _ hd _ c op.2 lt
      exact ⟨j,asRight e⟩
  obtain ⟨idx,inc⟩ := index_by_positions S (coverSite d) cover size
  exact fun j => ⟨(idx j).val,(idx j).property,inc j⟩

theorem forced_inner_pair (d) (hd : 0 < d) (S : SecondaryStructure (7*d+11))
    (legal : Legal 1 (chainMask d) (word d) S) (size : pairCount S = 2*d+3) :
    ∃ a ∈ S.arcs, a.left.val = 5*d+7 ∧ a.right.val = 5*d+9 := by
  let j : Fin (2*d+3) := ⟨2*d+2,by omega⟩
  have pos : (coverSite d j).val = 5*d+9 := by
    simp [j,coverSite,show ¬2*d+2 ≤ d by omega,show ¬2*d+2 ≤ 2*d by omega]
  obtain ⟨a,ha,hit⟩ := cover_saturated d hd S legal size j
  apply Exists.intro a
  refine ⟨ha,last_inner_pair d hd S legal size a ha ?_⟩
  rcases hit with h|h
  · exact .inl (h ▸ pos)
  · exact .inr (h ▸ pos)

#print axioms cover_saturated
#print axioms forced_inner_pair
end RNA.Hairpin.Locality.BottomRun
