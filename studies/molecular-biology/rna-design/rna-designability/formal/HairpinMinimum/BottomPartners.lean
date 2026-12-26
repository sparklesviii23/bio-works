import HairpinMinimum.BottomRun
import HairpinMinimum.SpineDepth
namespace RNA.Hairpin.Locality.BottomRun
open Forest Forest.BandControl

private theorem append_symbols (l r : Forest) : (l.append r).symbols = l.symbols ++ r.symbols := by
  induction l <;> simp_all [Forest.append,symbols,List.append_assoc]

private theorem inner_blocked (d t : Nat) (ht : t = 6 ∨ t = 8) :
    (chain d).symbols[5*d+t]? = some 'x' := by
  induction d with
  | zero => rcases ht with rfl | rfl <;> decide
  | succ d ih =>
    have eq : (chain (d+1)).symbols = ['(','.','(','x',')'] ++ (chain d).symbols ++ ['.',')'] := by
      simp [chain,middle,symbols,append_symbols]
    rw [eq,List.append_assoc,show 5*(d+1)+t = 5+(5*d+t) by omega]
    rw [List.getElem?_append_right (by simp)]
    simp only [List.length_cons,List.length_nil,Nat.reduceAdd,Nat.add_sub_cancel_left]
    rw [List.getElem?_append_left (by rw [chain_length]; omega)]
    exact ih

def chainMask (d : Nat) (i : Fin (7*d+11)) : Bool :=
  (chain d).mask ⟨i.val,by rw [chain_length]; exact i.isLt⟩

theorem closed_at (d : Nat) (i : Fin (7*d+11))
    (h : i.val = 5*d+6 ∨ i.val = 5*d+8) : chainMask d i = true := by
  have hh : (chain d).symbols[i.val]? = some 'x' := by
    rcases h with h | h <;> rw [h] <;> apply inner_blocked <;> simp
  rw [List.getElem?_eq_getElem (by rw [chain_length]; exact i.isLt)] at hh
  simp [chainMask,mask,Option.some.inj hh]

/-- Every equal-score rival sends the first right-run G to the left of the
two inner G sites. A crossing from either inner G into the right run would
enclose this distinguished G, but exclude its partner. -/
theorem first_run_partner (d : Nat) (hd : 0 < d) (S : SecondaryStructure (7*d+11))
    (legal : Legal 1 (chainMask d) (word d) S) (size : pairCount S = 2*d+3) :
    ∃ b ∈ S.arcs, b.left.val < 5*d+4 ∧ b.right.val = 5*d+10 := by
  let i : Fin (7*d+11) := ⟨5*d+10,by omega⟩
  have wi : word d i = .G := by simp [i,word,show 5*d+10 < 7*d+10 by omega]
  obtain ⟨b,hb,hit⟩ := saturated d S legal.1 size i (.inr wi)
  have span := legal.1.1 b hb
  have comp := legal.1.2 b hb
  have op := legal.2 b hb
  have rb := b.right.isLt
  have exclude := right_run d S legal.1 size b hb
  rcases hit with h | h
  · have l : b.left.val = 5*d+10 := by simpa [i] using (congrArg Fin.val h).symm
    have no : ¬ b.right.val < 7*d+10 := exclude (Nat.le_of_eq l.symm)
    have r : b.right.val = 7*d+10 := by omega
    rw [← h,wi] at comp
    have wr : word d b.right = .U := by simp [word,r,show ¬7*d+10 < 5*d by omega,show 7*d+10 ≠ 5*d+4 by omega,show 7*d+10 ≠ 5*d+7 by omega]
    rw [wr] at comp
    contradiction
  · have r : b.right.val = 5*d+10 := by simpa [i] using (congrArg Fin.val h).symm
    refine ⟨b,hb,?_,r⟩
    rw [← h,wi] at comp
    by_contra! lo
    have hi : b.left.val+1 < 5*d+10 := by simpa [r] using span
    have cases' : b.left.val = 5*d+4 ∨ b.left.val = 5*d+5 ∨ b.left.val = 5*d+7 ∨
        (b.left.val = 5*d+6 ∨ b.left.val = 5*d+8) := by omega
    rcases cases' with e|e|e|e
    · simp [word,e,Compatible] at comp
    · simp [word,e,Compatible] at comp
    · simp [word,e,Compatible,show ¬5*d+7 < 5*d by omega] at comp
    · have blocked := closed_at _ _ e
      rw [op.1] at blocked
      contradiction

theorem no_inner_to_run (d : Nat) (hd : 0 < d) (S : SecondaryStructure (7*d+11))
    (legal : Legal 1 (chainMask d) (word d) S) (size : pairCount S = 2*d+3)
    (a : Arc (7*d+11)) (ha : a ∈ S.arcs) (l : 5*d+4 ≤ a.left.val)
    (lr : a.left.val < 5*d+10) (r : 5*d+10 < a.right.val) : False := by
  obtain ⟨b,hb,bl,br⟩ := first_run_partner d hd S legal size
  have within : Interior a b.right := by change _ < b.right.val ∧ b.right.val < _; omega
  have inside := (Segment.inside_arc ha hb within b.incident_right).1.1
  change a.left.val < b.left.val at inside
  omega

/-- Once saturation of the last available inner C is known, its partner
is forced. The statement exposes exactly the counting premise still needed. -/
theorem last_inner_pair (d : Nat) (hd : 0 < d) (S : SecondaryStructure (7*d+11))
    (legal : Legal 1 (chainMask d) (word d) S) (size : pairCount S = 2*d+3)
    (a : Arc (7*d+11)) (ha : a ∈ S.arcs)
    (touch : a.left.val = 5*d+9 ∨ a.right.val = 5*d+9) :
    a.left.val = 5*d+7 ∧ a.right.val = 5*d+9 := by
  have sp := legal.1.1 a ha
  have cp := legal.1.2 a ha
  rcases touch with h | h
  · exact (no_inner_to_run d hd S legal size a ha (by omega) (by omega) (by omega)).elim
  · refine ⟨?_,h⟩
    have wc : word d a.right = .C := by
      simp [word,h,show ¬5*d+9 < 5*d by omega]
      omega
    have wg : word d a.left = .G := by
      rw [wc] at cp
      revert cp
      cases word d a.left <;> decide
    have choices : a.left.val = 5*d+4 ∨ a.left.val = 5*d+7 := by
      by_contra! no
      unfold word at wg
      split at wg <;> try contradiction
      split at wg
      · rename_i inner
        omega
      · split at wg <;> contradiction
    rcases choices with h4 | h7
    · let i : Fin (7*d+11) := ⟨5*d+7,by omega⟩
      have wi : word d i = .G := by simp [i,word,show ¬5*d+7 < 5*d by omega]
      obtain ⟨b,hb,hit⟩ := saturated d S legal.1 size i (.inr wi)
      have within : Interior a i := by change _ < 5*d+7 ∧ 5*d+7 < _; omega
      obtain ⟨⟨bl,_⟩,⟨_,br⟩⟩ := Segment.inside_arc ha hb within hit
      change a.left.val < b.left.val at bl
      change b.right.val < a.right.val at br
      have spb := legal.1.1 b hb
      have cpb := legal.1.2 b hb
      rcases hit with e | e
      · have : b.left.val = 5*d+7 := (congrArg Fin.val e).symm
        omega
      · have : b.right.val = 5*d+7 := (congrArg Fin.val e).symm
        have left : b.left.val = 5*d+5 := by omega
        have wu : word d b.left = .U := by simp [word,left,show ¬5*d+5 < 5*d by omega]
        rw [wu,← e,wi] at cpb
        contradiction
    · exact h7

#print axioms last_inner_pair
#print axioms no_inner_to_run
end RNA.Hairpin.Locality.BottomRun
