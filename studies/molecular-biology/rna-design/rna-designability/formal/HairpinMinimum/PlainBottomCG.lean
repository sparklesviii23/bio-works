import HairpinMinimum.Hybrid
import Mathlib.Tactic.IntervalCases
namespace RNA.Hairpin.Locality.BottomRun
open Forest Forest.BandControl Hybrid

private theorem append_symbols (l r : Forest) : (l.append r).symbols = l.symbols ++ r.symbols := by
  induction l <;> simp_all [Forest.append,symbols,List.append_assoc]

private theorem blocked_sites (d i : Nat) (bound : i < 7*d+11) :
    (chain d).symbols[i]? = some 'x' ↔
      (i < 5*d ∧ i%5 = 3) ∨ i = 5*d+3 ∨ i = 5*d+6 ∨ i = 5*d+8 := by
  induction d generalizing i with
  | zero =>
    have : i < 11 := by omega
    interval_cases i <;> decide
  | succ d ih =>
    have eq : (chain (d+1)).symbols = ['(','.','(','x',')'] ++ (chain d).symbols ++ ['.',')'] := by
      simp [chain,middle,symbols,append_symbols]
    rw [eq,List.append_assoc]
    by_cases small : i < 5
    · interval_cases i <;> simp; omega
    rw [List.getElem?_append_right (by simp; omega)]
    simp only [List.length_cons,List.length_nil,Nat.reduceAdd]
    by_cases mid : i-5 < 7*d+11
    · rw [List.getElem?_append_left (by rw [chain_length]; omega),ih _ mid]
      omega
    rw [List.getElem?_append_right (by rw [chain_length]; omega),chain_length]
    have tail : i-5-(7*d+11) = 0 ∨ i-5-(7*d+11) = 1 := by omega
    rcases tail with h|h <;> rw [h] <;> simp <;> omega

theorem mask_sites (d) (i : Fin (7*d+11)) : chainMask d i = true ↔
    (i.val < 5*d ∧ i.val%5 = 3) ∨ i.val = 5*d+3 ∨ i.val = 5*d+6 ∨ i.val = 5*d+8 := by
  have b := blocked_sites d i.val i.isLt
  rw [List.getElem?_eq_getElem (by rw [chain_length]; exact i.isLt)] at b
  simpa [chainMask,mask] using b

abbrev plainWord (d) := fillU (chainMask d) (word d)

theorem plain_A {d} {i : Fin (7*d+11)} : plainWord d i = .A ↔ word d i = .A := by
  unfold plainWord fillU
  split
  · rename_i h
    have := (mask_sites _ _).mp h
    unfold word; split <;> (try split) <;> (try split) <;> first | decide | omega
  · rfl

theorem plain_G {d} {i : Fin (7*d+11)} : plainWord d i = .G ↔ word d i = .G := by
  unfold plainWord fillU
  split
  · rename_i h
    have := (mask_sites _ _).mp h
    unfold word; split <;> (try split) <;> (try split) <;> first | decide | omega
  · rfl

theorem old_A_sites (d) (i : Fin (7*d+11)) (h : word d i = .A) :
    i.val = 0 ∨ ∃ k < d, i.val = 5*k+2 := by
  unfold word at h
  split at h
  · rename_i n
    rcases n with z|⟨lt,rem⟩
    · exact .inl z
    · exact .inr ⟨i.val/5,by omega,by omega⟩
  · split at h <;> (try split at h) <;> contradiction

theorem bottom_cg {d} (hd : 0 < d) {T S : SecondaryStructure (7*d+11)}
    (old : MarkedUnique 1 (chainMask d) (word d) T) (sz : pairCount T = 2*d+3)
    (legal : AdmissibleWord 1 (plainWord d) S) (score : pairCount S = pairCount T) :
    ∀ a, ¬ usesA (plainWord d) a → (a ∈ S.arcs ↔ a ∈ T.arcs) := by
  apply cg_rigidity old legal score.ge
  · exact fun i hi => saturated d T old.1.1 sz i (.inl (plain_A.mp hi))
  intro t ht use a ha no cross
  obtain ⟨i,hi,wi⟩ := use
  have ord : a.left.val < a.right.val := a.ordered
  have rb := a.right.isLt
  have pos := old_A_sites _ _ (plain_A.mp wi)
  rcases pos with z|⟨k,hk,pk⟩
  · obtain ⟨b,hb,bl,br⟩ := (outer_AU d hd T old.1 sz).1
    have eq := T.isPartialMatching ht hb ⟨i,hi,.inl (Fin.ext (z.trans bl.symm))⟩
    subst t
    simp only [Arc.Crosses,Fin.lt_def] at cross
    omega
  · have pick : ∃ b ∈ T.arcs, b.left.val = 5*k+2 ∧ b.right.val = 5*k+4 := by
      by_cases zero : k = 0
      · simpa [zero] using (outer_AU d hd T old.1 sz).2
      · exact middle_AU d hd T old.1 sz k hk (by omega)
    obtain ⟨b,hb,bl,br⟩ := pick
    have eq := T.isPartialMatching ht hb ⟨i,hi,.inl (Fin.ext (pk.trans bl.symm))⟩
    subst t
    have gap (j : Fin (7*d+11)) (hit : a.Incident j) : j.val ≠ 5*k+3 := by
      intro q
      have m := (mask_sites d j).mpr (.inl ⟨by omega,by omega⟩)
      exact not_U (legal.2 a ha) no hit (by simp [plainWord,fillU,m])
    have l := gap _ a.incident_left
    have r := gap _ a.incident_right
    simp only [Arc.Crosses,Fin.lt_def] at cross
    omega

#print axioms bottom_cg
end RNA.Hairpin.Locality.BottomRun
