import WobbleModels.IntervalSplit
import Mathlib.Tactic.FinCases
namespace CommonGap
open RNA WeightedGap

set_option maxRecDepth 8192
-- Finite data and certificate clauses are generated from the saved positional witness.
set_option linter.style.longLine false


private def arcs : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
def target : SecondaryStructure 26 := ⟨arcs,by decide,by decide⟩
def mixed : Sequence 26 := fun i => (#[.A,.C,.A,.G,.G,.A,.C,.U,.U,.U,.C,.A,.C,.A,.G,.A,.C,.U,.U,.C,.A,.C,.A,.G,.A,.G] : Array Nucleotide)[i.val]?.getD .A
private def fromOld (i j : Nat) : Bool :=
  (#[7,3,99,99,6,99,99,99,15,11,99,99,14,99,99,99,25,24,20,99,99,23,99,99,99,99] : Array Nat)[i]?.getD 99 == j
private def bounds : Nat → Array Nat
  | 0 => #[0,0,0,0,11,12,12,22,33,36,47,47,47,47,56,59,66,68,80,84,84,91,91,93,102,104,110]
  | 1 => #[0,0,0,0,11,12,12,22,24,35,36,36,46,47,47,59,59,68,72,83,83,83,84,92,96,102,108]
  | 2 => #[0,0,0,0,0,0,0,12,24,35,36,36,46,47,47,57,59,60,72,83,83,83,84,84,95,96,106]
  | 3 => #[0,0,0,0,0,0,0,12,23,24,36,36,36,47,47,48,56,60,71,72,72,82,84,84,93,95,100]
  | 4 => #[0,0,0,0,0,0,0,11,12,24,24,24,35,36,36,46,48,57,60,60,72,72,72,81,83,91,95]
  | 5 => #[0,0,0,0,0,0,0,0,12,12,12,12,24,24,35,36,45,47,48,60,60,60,70,72,82,83,92]
  | 6 => #[0,0,0,0,0,0,0,0,0,0,0,0,12,12,24,36,36,36,48,48,48,59,59,70,82,82,92]
  | 7 => #[0,0,0,0,0,0,0,0,0,0,0,0,12,12,24,35,36,36,47,48,48,59,59,70,72,80,83]
  | 8 => #[0,0,0,0,0,0,0,0,0,0,0,0,12,12,23,24,33,35,36,47,47,48,58,60,68,71,77]
  | 9 => #[0,0,0,0,0,0,0,0,0,0,0,0,11,11,12,22,24,24,35,36,36,48,48,48,59,60,71]
  | 10 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,12,12,12,24,36,36,36,36,36,48,48,60]
  | 11 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,11,11,12,24,36,36,36,36,36,48,48,60]
  | 12 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,11,11,12,24,24,24,35,35,36,48,48,60]
  | 13 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,12,24,24,24,35,35,36,46,48,48]
  | 14 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,12,12,24,24,24,35,35,36,45,48]
  | 15 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,12,12,12,23,23,24,35,36,44]
  | 16 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,12,12,23,35,35,44]
  | 17 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,12,12,23,24,33,36]
  | 18 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,11,11,12,22,24,24]
  | 19 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,12,12,23]
  | 20 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,11,11,12]
  | 21 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,11,11,12]
  | 22 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
  | 23 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
  | 24 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
  | 25 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
  | 26 => #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
  | _ => #[]
private def bound (l r : Nat) : Nat := (bounds l)[r]?.getD 0


private def cost (e : Arc 26) : Nat := 11 + if fromOld e.left.val e.right.val then 0 else 1

private theorem id_old : ∀ i j : Fin 26, ∀ h : i < j,
    fromOld i.val j.val = true ↔ (⟨i,j,h⟩ : Arc 26) ∈ target.arcs := by decide

private theorem skip : ∀ l r : Fin 27, l < r → bound (l.val+1) r.val ≤ bound l.val r.val := by
  intro l
  fin_cases l <;> decide

set_option maxHeartbeats 4000000 in
-- Check each interval split against the supplied table.
private theorem splice : ∀ i j : Fin 26, ∀ r : Fin 27, i < j → j.val < r.val →
    0 < weight (mixed i) (mixed j) →
    (11 + (if fromOld i.val j.val then 0 else 1)) + (bound (i.val+1) j.val +
      bound (j.val+1) r.val) ≤ bound i.val r.val := by
  intro i
  fin_cases i <;> decide +kernel

private theorem upper (l r v : Nat) (cap : r ≤ 26)
    (att : IntervalSplit.Attains (fun a => 0 < edge mixed a) cost l r v) : v ≤ bound l r := by
  rcases (IntervalSplit.step _ _ _ _ _).mp att with hz|⟨lt,sub⟩|⟨e,hl,hr,ok,x,y,hx,hy,rfl⟩
  · omega
  · exact (upper (l+1) r v cap sub).trans
      (skip ⟨l,by omega⟩ ⟨r,by omega⟩ lt)
  · have eo : e.left.val < e.right.val := e.ordered
    have hu := upper (l+1) e.right.val x (by omega) hx
    have hv := upper (e.right.val+1) r y cap hy
    have hs := splice e.left e.right ⟨r,by omega⟩ e.ordered hr ok
    rw [hl] at hs
    exact (Nat.add_le_add_left (Nat.add_le_add hu hv) _).trans (by simpa [cost,hl] using hs)
termination_by r-l
decreasing_by all_goals omega

theorem mixed_designs : SixPair.Designs mixed target := by
  refine ⟨by unfold legal; decide,?_⟩
  intro R ok ne
  have att : IntervalSplit.Attains (fun a => 0 < edge mixed a) cost 0 26
      (∑ e ∈ R.arcs, cost e) :=
    ⟨R.arcs,⟨R.isPartialMatching,R.isNoncrossing,fun a ha =>
      ⟨⟨Nat.zero_le _,a.right.isLt⟩,ok a ha⟩⟩,rfl⟩
  have ub := upper _ _ _ le_rfl att
  have ub0 : bound 0 26 = 110 := by decide
  have card : target.arcs.card = 10 := by decide
  by_cases sub : R.arcs ⊆ target.arcs
  · exact Finset.card_lt_card (Finset.ssubset_iff_subset_ne.mpr
      ⟨sub,fun eq => ne (SecondaryStructure.ext eq)⟩)
  · obtain ⟨e,he,hn⟩ := Finset.not_subset.mp sub
    have hcost : fromOld e.left.val e.right.val ≠ true :=
      fun h => hn ((id_old _ _ e.ordered).mp h)
    have less : (∑ _a ∈ R.arcs, 11) < ∑ a ∈ R.arcs, cost a :=
      Finset.sum_lt_sum (fun a _ => by unfold cost; omega) ⟨e,he,by simp [cost,hcost]⟩
    simp only [Finset.sum_const, nsmul_eq_mul] at less
    change R.arcs.card * 11 < _ at less
    omega

private theorem removeOld (w : Sequence 26) (hd : SixPair.Designs w target)
    (s extra : Finset (Arc 26)) (hm : IsPartialMatching s) (hn : IsNoncrossing s)
    (size : target.arcs.card ≤ s.card) (diff : s ≠ target.arcs) (outside : s \ target.arcs = extra)
    (ok : ∀ a ∈ extra, 0 < edge w a) : False := by
  let R : SecondaryStructure 26 := ⟨s,hm,hn⟩
  apply (Nat.not_lt_of_ge size) (hd.2 R ?_ (fun eq => diff (congrArg SecondaryStructure.arcs eq)))
  intro a ha
  by_cases old : a ∈ target.arcs
  · exact hd.1 a old
  · exact ok a (outside ▸ Finset.mem_sdiff.mpr ⟨ha,old⟩)

private theorem all_letters (x : Nucleotide) : x ∈ [.A,.C,.G,.U] := by cases x <;> decide
private theorem right_of_two : ∀ x y : Nucleotide, weight x y = 2 → y = x.comp := by decide

private def row0 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨2,3,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra0 : Finset (Arc 26) := {⟨2,3,by decide⟩}
private theorem forbidden0 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 2) (w 3)) := by
  intro he0
  apply removeOld w hd row0 extra0 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra0,Finset.mem_singleton] at ha
  rcases ha with rfl
  exact he0
private def row1 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨5,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra1 : Finset (Arc 26) := {⟨5,6,by decide⟩}
private theorem forbidden1 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 5) (w 6)) := by
  intro he0
  apply removeOld w hd row1 extra1 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra1,Finset.mem_singleton] at ha
  rcases ha with rfl
  exact he0
private def row2 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨10,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra2 : Finset (Arc 26) := {⟨10,11,by decide⟩}
private theorem forbidden2 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 10) (w 11)) := by
  intro he0
  apply removeOld w hd row2 extra2 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra2,Finset.mem_singleton] at ha
  rcases ha with rfl
  exact he0
private def row3 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨13,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra3 : Finset (Arc 26) := {⟨13,14,by decide⟩}
private theorem forbidden3 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 13) (w 14)) := by
  intro he0
  apply removeOld w hd row3 extra3 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra3,Finset.mem_singleton] at ha
  rcases ha with rfl
  exact he0
private def row4 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨19,20,by decide⟩,⟨21,23,by decide⟩}
private def extra4 : Finset (Arc 26) := {⟨19,20,by decide⟩}
private theorem forbidden4 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 19) (w 20)) := by
  intro he0
  apply removeOld w hd row4 extra4 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra4,Finset.mem_singleton] at ha
  rcases ha with rfl
  exact he0
private def row5 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨22,23,by decide⟩}
private def extra5 : Finset (Arc 26) := {⟨22,23,by decide⟩}
private theorem forbidden5 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 22) (w 23)) := by
  intro he0
  apply removeOld w hd row5 extra5 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra5,Finset.mem_singleton] at ha
  rcases ha with rfl
  exact he0
private def row6 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,23,by decide⟩,⟨20,21,by decide⟩}
private def extra6 : Finset (Arc 26) := {⟨18,23,by decide⟩,⟨20,21,by decide⟩}
private theorem forbidden6 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 18) (w 23) ∧ 0 < weight (w 20) (w 21)) := by
  intro ⟨he0,he1⟩
  apply removeOld w hd row6 extra6 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra6,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl
  · exact he0
  · exact he1
private def row7 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,14,by decide⟩,⟨11,12,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra7 : Finset (Arc 26) := {⟨9,14,by decide⟩,⟨11,12,by decide⟩}
private theorem forbidden7 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 9) (w 14) ∧ 0 < weight (w 11) (w 12)) := by
  intro ⟨he0,he1⟩
  apply removeOld w hd row7 extra7 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra7,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl
  · exact he0
  · exact he1
private def row8 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,25,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨15,16,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra8 : Finset (Arc 26) := {⟨8,25,by decide⟩,⟨15,16,by decide⟩}
private theorem forbidden8 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 8) (w 25) ∧ 0 < weight (w 15) (w 16)) := by
  intro ⟨he0,he1⟩
  apply removeOld w hd row8 extra8 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra8,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl
  · exact he0
  · exact he1
private def row9 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,9,by decide⟩,⟨11,15,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra9 : Finset (Arc 26) := {⟨8,9,by decide⟩,⟨11,15,by decide⟩}
private theorem forbidden9 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 8) (w 9) ∧ 0 < weight (w 11) (w 15)) := by
  intro ⟨he0,he1⟩
  apply removeOld w hd row9 extra9 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra9,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl
  · exact he0
  · exact he1
private def row10 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,12,by decide⟩,⟨9,11,by decide⟩,⟨14,15,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra10 : Finset (Arc 26) := {⟨8,12,by decide⟩,⟨14,15,by decide⟩}
private theorem forbidden10 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 8) (w 12) ∧ 0 < weight (w 14) (w 15)) := by
  intro ⟨he0,he1⟩
  apply removeOld w hd row10 extra10 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra10,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl
  · exact he0
  · exact he1
private def row11 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,6,by decide⟩,⟨3,4,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra11 : Finset (Arc 26) := {⟨1,6,by decide⟩,⟨3,4,by decide⟩}
private theorem forbidden11 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 1) (w 6) ∧ 0 < weight (w 3) (w 4)) := by
  intro ⟨he0,he1⟩
  apply removeOld w hd row11 extra11 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra11,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl
  · exact he0
  · exact he1
private def row12 : Finset (Arc 26) := {⟨0,25,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨7,16,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra12 : Finset (Arc 26) := {⟨0,25,by decide⟩,⟨7,16,by decide⟩}
private theorem forbidden12 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 0) (w 25) ∧ 0 < weight (w 7) (w 16)) := by
  intro ⟨he0,he1⟩
  apply removeOld w hd row12 extra12 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra12,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl
  · exact he0
  · exact he1
private def row13 : Finset (Arc 26) := {⟨0,1,by decide⟩,⟨3,7,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra13 : Finset (Arc 26) := {⟨0,1,by decide⟩,⟨3,7,by decide⟩}
private theorem forbidden13 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 0) (w 1) ∧ 0 < weight (w 3) (w 7)) := by
  intro ⟨he0,he1⟩
  apply removeOld w hd row13 extra13 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra13,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl
  · exact he0
  · exact he1
private def row14 : Finset (Arc 26) := {⟨0,4,by decide⟩,⟨1,3,by decide⟩,⟨6,7,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra14 : Finset (Arc 26) := {⟨0,4,by decide⟩,⟨6,7,by decide⟩}
private theorem forbidden14 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 0) (w 4) ∧ 0 < weight (w 6) (w 7)) := by
  intro ⟨he0,he1⟩
  apply removeOld w hd row14 extra14 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra14,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl
  · exact he0
  · exact he1
private def row15 : Finset (Arc 26) := {⟨0,15,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨7,8,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra15 : Finset (Arc 26) := {⟨0,15,by decide⟩,⟨7,8,by decide⟩}
private theorem forbidden15 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 0) (w 15) ∧ 0 < weight (w 7) (w 8)) := by
  intro ⟨he0,he1⟩
  apply removeOld w hd row15 extra15 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra15,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl
  · exact he0
  · exact he1
private def row16 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,2,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra16 : Finset (Arc 26) := {⟨1,2,by decide⟩}
private theorem forbidden16 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 1) (w 2)) := by
  intro he0
  apply removeOld w hd row16 extra16 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra16,Finset.mem_singleton] at ha
  rcases ha with rfl
  exact he0
private def row17 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,5,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra17 : Finset (Arc 26) := {⟨4,5,by decide⟩}
private theorem forbidden17 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 4) (w 5)) := by
  intro he0
  apply removeOld w hd row17 extra17 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra17,Finset.mem_singleton] at ha
  rcases ha with rfl
  exact he0
private def row18 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,10,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra18 : Finset (Arc 26) := {⟨9,10,by decide⟩}
private theorem forbidden18 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 9) (w 10)) := by
  intro he0
  apply removeOld w hd row18 extra18 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra18,Finset.mem_singleton] at ha
  rcases ha with rfl
  exact he0
private def row19 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,13,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩}
private def extra19 : Finset (Arc 26) := {⟨12,13,by decide⟩}
private theorem forbidden19 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 12) (w 13)) := by
  intro he0
  apply removeOld w hd row19 extra19 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra19,Finset.mem_singleton] at ha
  rcases ha with rfl
  exact he0
private def row20 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨9,11,by decide⟩,⟨12,25,by decide⟩,⟨13,24,by decide⟩,⟨14,20,by decide⟩,⟨15,19,by decide⟩,⟨16,18,by decide⟩,⟨21,23,by decide⟩}
private def extra20 : Finset (Arc 26) := {⟨12,25,by decide⟩,⟨13,24,by decide⟩,⟨14,20,by decide⟩,⟨15,19,by decide⟩,⟨16,18,by decide⟩}
private theorem forbidden20 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 12) (w 25) ∧ 0 < weight (w 13) (w 24) ∧ 0 < weight (w 14) (w 20) ∧ 0 < weight (w 15) (w 19) ∧ 0 < weight (w 16) (w 18)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row20 extra20 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra20,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row21 : Finset (Arc 26) := {⟨1,3,by decide⟩,⟨4,25,by decide⟩,⟨5,24,by decide⟩,⟨6,20,by decide⟩,⟨7,19,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,18,by decide⟩,⟨21,23,by decide⟩}
private def extra21 : Finset (Arc 26) := {⟨4,25,by decide⟩,⟨5,24,by decide⟩,⟨6,20,by decide⟩,⟨7,19,by decide⟩,⟨16,18,by decide⟩}
private theorem forbidden21 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 4) (w 25) ∧ 0 < weight (w 5) (w 24) ∧ 0 < weight (w 6) (w 20) ∧ 0 < weight (w 7) (w 19) ∧ 0 < weight (w 16) (w 18)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row21 extra21 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra21,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row22 : Finset (Arc 26) := {⟨1,25,by decide⟩,⟨2,24,by decide⟩,⟨3,20,by decide⟩,⟨4,6,by decide⟩,⟨7,19,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,18,by decide⟩,⟨21,23,by decide⟩}
private def extra22 : Finset (Arc 26) := {⟨1,25,by decide⟩,⟨2,24,by decide⟩,⟨3,20,by decide⟩,⟨7,19,by decide⟩,⟨16,18,by decide⟩}
private theorem forbidden22 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 1) (w 25) ∧ 0 < weight (w 2) (w 24) ∧ 0 < weight (w 3) (w 20) ∧ 0 < weight (w 7) (w 19) ∧ 0 < weight (w 16) (w 18)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row22 extra22 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra22,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row23 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨9,25,by decide⟩,⟨10,24,by decide⟩,⟨11,20,by decide⟩,⟨12,14,by decide⟩,⟨15,19,by decide⟩,⟨16,18,by decide⟩,⟨21,23,by decide⟩}
private def extra23 : Finset (Arc 26) := {⟨9,25,by decide⟩,⟨10,24,by decide⟩,⟨11,20,by decide⟩,⟨15,19,by decide⟩,⟨16,18,by decide⟩}
private theorem forbidden23 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 9) (w 25) ∧ 0 < weight (w 10) (w 24) ∧ 0 < weight (w 11) (w 20) ∧ 0 < weight (w 15) (w 19) ∧ 0 < weight (w 16) (w 18)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row23 extra23 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra23,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row24 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨9,25,by decide⟩,⟨10,24,by decide⟩,⟨11,23,by decide⟩,⟨12,14,by decide⟩,⟨15,22,by decide⟩,⟨16,21,by decide⟩,⟨18,20,by decide⟩}
private def extra24 : Finset (Arc 26) := {⟨9,25,by decide⟩,⟨10,24,by decide⟩,⟨11,23,by decide⟩,⟨15,22,by decide⟩,⟨16,21,by decide⟩}
private theorem forbidden24 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 9) (w 25) ∧ 0 < weight (w 10) (w 24) ∧ 0 < weight (w 11) (w 23) ∧ 0 < weight (w 15) (w 22) ∧ 0 < weight (w 16) (w 21)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row24 extra24 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra24,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row25 : Finset (Arc 26) := {⟨1,25,by decide⟩,⟨2,24,by decide⟩,⟨3,23,by decide⟩,⟨4,6,by decide⟩,⟨7,22,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,21,by decide⟩,⟨18,20,by decide⟩}
private def extra25 : Finset (Arc 26) := {⟨1,25,by decide⟩,⟨2,24,by decide⟩,⟨3,23,by decide⟩,⟨7,22,by decide⟩,⟨16,21,by decide⟩}
private theorem forbidden25 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 1) (w 25) ∧ 0 < weight (w 2) (w 24) ∧ 0 < weight (w 3) (w 23) ∧ 0 < weight (w 7) (w 22) ∧ 0 < weight (w 16) (w 21)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row25 extra25 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra25,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row26 : Finset (Arc 26) := {⟨1,3,by decide⟩,⟨4,25,by decide⟩,⟨5,24,by decide⟩,⟨6,23,by decide⟩,⟨7,22,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,21,by decide⟩,⟨18,20,by decide⟩}
private def extra26 : Finset (Arc 26) := {⟨4,25,by decide⟩,⟨5,24,by decide⟩,⟨6,23,by decide⟩,⟨7,22,by decide⟩,⟨16,21,by decide⟩}
private theorem forbidden26 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 4) (w 25) ∧ 0 < weight (w 5) (w 24) ∧ 0 < weight (w 6) (w 23) ∧ 0 < weight (w 7) (w 22) ∧ 0 < weight (w 16) (w 21)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row26 extra26 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra26,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row27 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨9,11,by decide⟩,⟨12,25,by decide⟩,⟨13,24,by decide⟩,⟨14,23,by decide⟩,⟨15,22,by decide⟩,⟨16,21,by decide⟩,⟨18,20,by decide⟩}
private def extra27 : Finset (Arc 26) := {⟨12,25,by decide⟩,⟨13,24,by decide⟩,⟨14,23,by decide⟩,⟨15,22,by decide⟩,⟨16,21,by decide⟩}
private theorem forbidden27 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 12) (w 25) ∧ 0 < weight (w 13) (w 24) ∧ 0 < weight (w 14) (w 23) ∧ 0 < weight (w 15) (w 22) ∧ 0 < weight (w 16) (w 21)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row27 extra27 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra27,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row28 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,18,by decide⟩,⟨20,24,by decide⟩,⟨21,23,by decide⟩}
private def extra28 : Finset (Arc 26) := {⟨17,18,by decide⟩,⟨20,24,by decide⟩}
private theorem forbidden28 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 17) (w 18) ∧ 0 < weight (w 20) (w 24)) := by
  intro ⟨he0,he1⟩
  apply removeOld w hd row28 extra28 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra28,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl
  · exact he0
  · exact he1
private def row29 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,17,by decide⟩,⟨18,20,by decide⟩,⟨21,23,by decide⟩,⟨24,25,by decide⟩}
private def extra29 : Finset (Arc 26) := {⟨16,17,by decide⟩,⟨24,25,by decide⟩}
private theorem forbidden29 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 16) (w 17) ∧ 0 < weight (w 24) (w 25)) := by
  intro ⟨he0,he1⟩
  apply removeOld w hd row29 extra29 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra29,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl
  · exact he0
  · exact he1
private def row30 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,21,by decide⟩,⟨18,20,by decide⟩,⟨23,24,by decide⟩}
private def extra30 : Finset (Arc 26) := {⟨17,21,by decide⟩,⟨23,24,by decide⟩}
private theorem forbidden30 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 17) (w 21) ∧ 0 < weight (w 23) (w 24)) := by
  intro ⟨he0,he1⟩
  apply removeOld w hd row30 extra30 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra30,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl
  · exact he0
  · exact he1
private def row31 : Finset (Arc 26) := {⟨0,19,by decide⟩,⟨1,3,by decide⟩,⟨4,18,by decide⟩,⟨5,17,by decide⟩,⟨6,16,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨20,25,by decide⟩,⟨21,23,by decide⟩}
private def extra31 : Finset (Arc 26) := {⟨0,19,by decide⟩,⟨4,18,by decide⟩,⟨5,17,by decide⟩,⟨6,16,by decide⟩,⟨20,25,by decide⟩}
private theorem forbidden31 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 0) (w 19) ∧ 0 < weight (w 4) (w 18) ∧ 0 < weight (w 5) (w 17) ∧ 0 < weight (w 6) (w 16) ∧ 0 < weight (w 20) (w 25)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row31 extra31 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra31,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row32 : Finset (Arc 26) := {⟨0,19,by decide⟩,⟨1,18,by decide⟩,⟨2,17,by decide⟩,⟨3,16,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨20,25,by decide⟩,⟨21,23,by decide⟩}
private def extra32 : Finset (Arc 26) := {⟨0,19,by decide⟩,⟨1,18,by decide⟩,⟨2,17,by decide⟩,⟨3,16,by decide⟩,⟨20,25,by decide⟩}
private theorem forbidden32 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 0) (w 19) ∧ 0 < weight (w 1) (w 18) ∧ 0 < weight (w 2) (w 17) ∧ 0 < weight (w 3) (w 16) ∧ 0 < weight (w 20) (w 25)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row32 extra32 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra32,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row33 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,19,by decide⟩,⟨9,11,by decide⟩,⟨12,18,by decide⟩,⟨13,17,by decide⟩,⟨14,16,by decide⟩,⟨20,25,by decide⟩,⟨21,23,by decide⟩}
private def extra33 : Finset (Arc 26) := {⟨8,19,by decide⟩,⟨12,18,by decide⟩,⟨13,17,by decide⟩,⟨14,16,by decide⟩,⟨20,25,by decide⟩}
private theorem forbidden33 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 8) (w 19) ∧ 0 < weight (w 12) (w 18) ∧ 0 < weight (w 13) (w 17) ∧ 0 < weight (w 14) (w 16) ∧ 0 < weight (w 20) (w 25)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row33 extra33 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra33,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row34 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,19,by decide⟩,⟨9,18,by decide⟩,⟨10,17,by decide⟩,⟨11,16,by decide⟩,⟨12,14,by decide⟩,⟨20,25,by decide⟩,⟨21,23,by decide⟩}
private def extra34 : Finset (Arc 26) := {⟨8,19,by decide⟩,⟨9,18,by decide⟩,⟨10,17,by decide⟩,⟨11,16,by decide⟩,⟨20,25,by decide⟩}
private theorem forbidden34 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 8) (w 19) ∧ 0 < weight (w 9) (w 18) ∧ 0 < weight (w 10) (w 17) ∧ 0 < weight (w 11) (w 16) ∧ 0 < weight (w 20) (w 25)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row34 extra34 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra34,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row35 : Finset (Arc 26) := {⟨0,22,by decide⟩,⟨1,21,by decide⟩,⟨2,17,by decide⟩,⟨3,16,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨18,20,by decide⟩,⟨23,25,by decide⟩}
private def extra35 : Finset (Arc 26) := {⟨0,22,by decide⟩,⟨1,21,by decide⟩,⟨2,17,by decide⟩,⟨3,16,by decide⟩,⟨23,25,by decide⟩}
private theorem forbidden35 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 0) (w 22) ∧ 0 < weight (w 1) (w 21) ∧ 0 < weight (w 2) (w 17) ∧ 0 < weight (w 3) (w 16) ∧ 0 < weight (w 23) (w 25)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row35 extra35 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra35,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row36 : Finset (Arc 26) := {⟨0,22,by decide⟩,⟨1,3,by decide⟩,⟨4,21,by decide⟩,⟨5,17,by decide⟩,⟨6,16,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨18,20,by decide⟩,⟨23,25,by decide⟩}
private def extra36 : Finset (Arc 26) := {⟨0,22,by decide⟩,⟨4,21,by decide⟩,⟨5,17,by decide⟩,⟨6,16,by decide⟩,⟨23,25,by decide⟩}
private theorem forbidden36 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 0) (w 22) ∧ 0 < weight (w 4) (w 21) ∧ 0 < weight (w 5) (w 17) ∧ 0 < weight (w 6) (w 16) ∧ 0 < weight (w 23) (w 25)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row36 extra36 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra36,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row37 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,22,by decide⟩,⟨9,21,by decide⟩,⟨10,17,by decide⟩,⟨11,16,by decide⟩,⟨12,14,by decide⟩,⟨18,20,by decide⟩,⟨23,25,by decide⟩}
private def extra37 : Finset (Arc 26) := {⟨8,22,by decide⟩,⟨9,21,by decide⟩,⟨10,17,by decide⟩,⟨11,16,by decide⟩,⟨23,25,by decide⟩}
private theorem forbidden37 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 8) (w 22) ∧ 0 < weight (w 9) (w 21) ∧ 0 < weight (w 10) (w 17) ∧ 0 < weight (w 11) (w 16) ∧ 0 < weight (w 23) (w 25)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row37 extra37 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra37,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row38 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,22,by decide⟩,⟨9,11,by decide⟩,⟨12,21,by decide⟩,⟨13,17,by decide⟩,⟨14,16,by decide⟩,⟨18,20,by decide⟩,⟨23,25,by decide⟩}
private def extra38 : Finset (Arc 26) := {⟨8,22,by decide⟩,⟨12,21,by decide⟩,⟨13,17,by decide⟩,⟨14,16,by decide⟩,⟨23,25,by decide⟩}
private theorem forbidden38 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 8) (w 22) ∧ 0 < weight (w 12) (w 21) ∧ 0 < weight (w 13) (w 17) ∧ 0 < weight (w 14) (w 16) ∧ 0 < weight (w 23) (w 25)) := by
  intro ⟨he0,he1,he2,he3,he4⟩
  apply removeOld w hd row38 extra38 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra38,Finset.mem_insert,Finset.mem_singleton] at ha
  rcases ha with rfl|rfl|rfl|rfl|rfl
  · exact he0
  · exact he1
  · exact he2
  · exact he3
  · exact he4
private def row39 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,19,by decide⟩,⟨21,23,by decide⟩}
private def extra39 : Finset (Arc 26) := {⟨18,19,by decide⟩}
private theorem forbidden39 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 18) (w 19)) := by
  intro he0
  apply removeOld w hd row39 extra39 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra39,Finset.mem_singleton] at ha
  rcases ha with rfl
  exact he0
private def row40 : Finset (Arc 26) := {⟨0,7,by decide⟩,⟨1,3,by decide⟩,⟨4,6,by decide⟩,⟨8,15,by decide⟩,⟨9,11,by decide⟩,⟨12,14,by decide⟩,⟨16,25,by decide⟩,⟨17,24,by decide⟩,⟨18,20,by decide⟩,⟨21,22,by decide⟩}
private def extra40 : Finset (Arc 26) := {⟨21,22,by decide⟩}
private theorem forbidden40 (w : Sequence 26) (hd : SixPair.Designs w target) :
    ¬ (0 < weight (w 21) (w 22)) := by
  intro he0
  apply removeOld w hd row40 extra40 (by decide) (by decide)
    (by decide) (by decide) (by decide)
  intro a ha
  simp only [extra40,Finset.mem_singleton] at ha
  rcases ha with rfl
  exact he0

private def stage9 (d x8 x9 x1 x2 x0 x7 x6 x3 x4 : Nucleotide) : Bool :=
  [.A,.C,.G,.U].all fun x5 =>
    decide (0 < weight d x5.comp) ||
    decide (0 < weight x4 x5.comp ∧ 0 < weight x4.comp x5) ||
    decide (0 < weight x3 x5 ∧ 0 < weight x5.comp x3.comp) ||
    decide (0 < weight x5 d) ||
    decide (0 < weight x5 x6.comp ∧ 0 < weight d x7.comp ∧ 0 < weight x5.comp x8.comp ∧ 0 < weight x3.comp d ∧ 0 < weight x6 x8) ||
    decide (0 < weight x5 x6.comp ∧ 0 < weight d x7.comp ∧ 0 < weight x5.comp x9.comp ∧ 0 < weight x3.comp d ∧ 0 < weight x6 x9) ||
    decide (0 < weight x3 d ∧ 0 < weight x5 x8 ∧ 0 < weight d x7 ∧ 0 < weight x5.comp x6 ∧ 0 < weight x8.comp x6.comp) ||
    decide (0 < weight x3 d ∧ 0 < weight x5 x9 ∧ 0 < weight d x7 ∧ 0 < weight x5.comp x6 ∧ 0 < weight x9.comp x6.comp) ||
    false

private def stage8 (d x8 x9 x1 x2 x0 x7 x6 x3 : Nucleotide) : Bool :=
  [.A,.C,.G,.U].all fun x4 =>
    decide (0 < weight d x4.comp) ||
    decide (0 < weight x3 x4 ∧ 0 < weight x4.comp x3.comp) ||
    decide (0 < weight x4 d) ||
    decide (0 < weight x4 x6.comp ∧ 0 < weight d x7.comp ∧ 0 < weight x4.comp x8.comp ∧ 0 < weight x3.comp d ∧ 0 < weight x6 x8) ||
    decide (0 < weight x4 x6.comp ∧ 0 < weight d x7.comp ∧ 0 < weight x4.comp x9.comp ∧ 0 < weight x3.comp d ∧ 0 < weight x6 x9) ||
    decide (0 < weight x3 d ∧ 0 < weight x4 x8 ∧ 0 < weight d x7 ∧ 0 < weight x4.comp x6 ∧ 0 < weight x8.comp x6.comp) ||
    decide (0 < weight x3 d ∧ 0 < weight x4 x9 ∧ 0 < weight d x7 ∧ 0 < weight x4.comp x6 ∧ 0 < weight x9.comp x6.comp) ||
    stage9 d x8 x9 x1 x2 x0 x7 x6 x3 x4

private def stage7 (d x8 x9 x1 x2 x0 x7 x6 : Nucleotide) : Bool :=
  [.A,.C,.G,.U].all fun x3 =>
    decide (0 < weight x3 x6.comp ∧ 0 < weight x3.comp x6) ||
    decide (0 < weight x0 x3.comp ∧ 0 < weight x0.comp x3) ||
    stage8 d x8 x9 x1 x2 x0 x7 x6 x3

private def stage6 (d x8 x9 x1 x2 x0 x7 : Nucleotide) : Bool :=
  [.A,.C,.G,.U].all fun x6 =>
    decide (0 < weight x0 x6.comp ∧ 0 < weight x0.comp x6) ||
    decide (0 < weight x2 x6.comp ∧ 0 < weight d x7.comp ∧ 0 < weight x2.comp x8.comp ∧ 0 < weight x0.comp d ∧ 0 < weight x6 x8) ||
    decide (0 < weight x1 x6.comp ∧ 0 < weight d x7.comp ∧ 0 < weight x1.comp x8.comp ∧ 0 < weight x0.comp d ∧ 0 < weight x6 x8) ||
    decide (0 < weight x1 x6.comp ∧ 0 < weight d x7.comp ∧ 0 < weight x1.comp x9.comp ∧ 0 < weight x0.comp d ∧ 0 < weight x6 x9) ||
    decide (0 < weight x2 x6.comp ∧ 0 < weight d x7.comp ∧ 0 < weight x2.comp x9.comp ∧ 0 < weight x0.comp d ∧ 0 < weight x6 x9) ||
    decide (0 < weight x6 x7 ∧ 0 < weight x7.comp x6.comp) ||
    decide (0 < weight x0 d ∧ 0 < weight x2 x8 ∧ 0 < weight d x7 ∧ 0 < weight x2.comp x6 ∧ 0 < weight x8.comp x6.comp) ||
    decide (0 < weight x0 d ∧ 0 < weight x1 x8 ∧ 0 < weight d x7 ∧ 0 < weight x1.comp x6 ∧ 0 < weight x8.comp x6.comp) ||
    decide (0 < weight x0 d ∧ 0 < weight x1 x9 ∧ 0 < weight d x7 ∧ 0 < weight x1.comp x6 ∧ 0 < weight x9.comp x6.comp) ||
    decide (0 < weight x0 d ∧ 0 < weight x2 x9 ∧ 0 < weight d x7 ∧ 0 < weight x2.comp x6 ∧ 0 < weight x9.comp x6.comp) ||
    stage7 d x8 x9 x1 x2 x0 x7 x6

private def stage5 (d x8 x9 x1 x2 x0 : Nucleotide) : Bool :=
  [.A,.C,.G,.U].all fun x7 =>
    decide (0 < weight x7 x8 ∧ 0 < weight x8.comp x7.comp) ||
    decide (0 < weight x7 x9 ∧ 0 < weight x9.comp x7.comp) ||
    stage6 d x8 x9 x1 x2 x0 x7

private def stage4 (d x8 x9 x1 x2 : Nucleotide) : Bool :=
  [.A,.C,.G,.U].all fun x0 =>
    decide (0 < weight x0 x1 ∧ 0 < weight x1.comp x0.comp) ||
    decide (0 < weight x0 x2 ∧ 0 < weight x2.comp x0.comp) ||
    stage5 d x8 x9 x1 x2 x0

private def stage3 (d x8 x9 x1 : Nucleotide) : Bool :=
  [.A,.C,.G,.U].all fun x2 =>
    decide (0 < weight d x2.comp) ||
    decide (0 < weight x1 x2.comp ∧ 0 < weight x1.comp x2) ||
    decide (0 < weight x2 d) ||
    stage4 d x8 x9 x1 x2

private def stage2 (d x8 x9 : Nucleotide) : Bool :=
  [.A,.C,.G,.U].all fun x1 =>
    decide (0 < weight d x1.comp) ||
    decide (0 < weight x1 d) ||
    stage3 d x8 x9 x1

private def stage1 (d x8 : Nucleotide) : Bool :=
  [.A,.C,.G,.U].all fun x9 =>
    decide (0 < weight d x9.comp) ||
    decide (0 < weight x8 x9.comp ∧ 0 < weight x8.comp x9) ||
    decide (0 < weight x9 d) ||
    stage2 d x8 x9

private def stage0 (d : Nucleotide) : Bool :=
  [.A,.C,.G,.U].all fun x8 =>
    decide (0 < weight d x8.comp) ||
    decide (0 < weight x8 d) ||
    stage1 d  x8

set_option maxHeartbeats 4000000 in
-- The staged test prunes an orientation as soon as a complete rival is legal.
private theorem covered : ∀ d, stage0 d = true := by decide

theorem excludes_normal (w : Sequence 26) (d : Nucleotide) (hd : SixPair.Designs w target)
    (hn : SixPair.Normal w target) (uniform : ∀ i, ¬ target.positionPaired i → w i = d) : False := by
  have right0 : w 7 = (w 0).comp := right_of_two _ _ (hn.1 ⟨0,7,by decide⟩ (by decide))
  have right1 : w 3 = (w 1).comp := right_of_two _ _ (hn.1 ⟨1,3,by decide⟩ (by decide))
  have right2 : w 6 = (w 4).comp := right_of_two _ _ (hn.1 ⟨4,6,by decide⟩ (by decide))
  have right3 : w 15 = (w 8).comp := right_of_two _ _ (hn.1 ⟨8,15,by decide⟩ (by decide))
  have right4 : w 11 = (w 9).comp := right_of_two _ _ (hn.1 ⟨9,11,by decide⟩ (by decide))
  have right5 : w 14 = (w 12).comp := right_of_two _ _ (hn.1 ⟨12,14,by decide⟩ (by decide))
  have right6 : w 25 = (w 16).comp := right_of_two _ _ (hn.1 ⟨16,25,by decide⟩ (by decide))
  have right7 : w 24 = (w 17).comp := right_of_two _ _ (hn.1 ⟨17,24,by decide⟩ (by decide))
  have right8 : w 20 = (w 18).comp := right_of_two _ _ (hn.1 ⟨18,20,by decide⟩ (by decide))
  have right9 : w 23 = (w 21).comp := right_of_two _ _ (hn.1 ⟨21,23,by decide⟩ (by decide))
  have dot2 := uniform (2 : Fin 26) (by decide)
  have dot5 := uniform (5 : Fin 26) (by decide)
  have dot10 := uniform (10 : Fin 26) (by decide)
  have dot13 := uniform (13 : Fin 26) (by decide)
  have dot19 := uniform (19 : Fin 26) (by decide)
  have dot22 := uniform (22 : Fin 26) (by decide)
  have pass0 := covered d
  have block4 := forbidden4 w hd
  simp only [dot19,right8] at block4
  have block39 := forbidden39 w hd
  simp only [dot19] at block39
  have pass1 := List.all_eq_true.mp pass0 (w 18) (all_letters _)
  simp only [block4,block39,decide_false,Bool.false_or] at pass1
  have block5 := forbidden5 w hd
  simp only [dot22,right9] at block5
  have block6 := forbidden6 w hd
  simp only [right8,right9] at block6
  have block40 := forbidden40 w hd
  simp only [dot22] at block40
  have pass2 := List.all_eq_true.mp pass1 (w 21) (all_letters _)
  simp only [block5,block6,block40,decide_false,Bool.false_or] at pass2
  have block0 := forbidden0 w hd
  simp only [dot2,right1] at block0
  have block16 := forbidden16 w hd
  simp only [dot2] at block16
  have pass3 := List.all_eq_true.mp pass2 (w 1) (all_letters _)
  simp only [block0,block16,decide_false,Bool.false_or] at pass3
  have block1 := forbidden1 w hd
  simp only [dot5,right2] at block1
  have block11 := forbidden11 w hd
  simp only [right1,right2] at block11
  have block17 := forbidden17 w hd
  simp only [dot5] at block17
  have pass4 := List.all_eq_true.mp pass3 (w 4) (all_letters _)
  simp only [block1,block11,block17,decide_false,Bool.false_or] at pass4
  have block13 := forbidden13 w hd
  simp only [right0,right1] at block13
  have block14 := forbidden14 w hd
  simp only [right0,right2] at block14
  have pass5 := List.all_eq_true.mp pass4 (w 0) (all_letters _)
  simp only [block13,block14,decide_false,Bool.false_or] at pass5
  have block28 := forbidden28 w hd
  simp only [right7,right8] at block28
  have block30 := forbidden30 w hd
  simp only [right7,right9] at block30
  have pass6 := List.all_eq_true.mp pass5 (w 17) (all_letters _)
  simp only [block28,block30,decide_false,Bool.false_or] at pass6
  have block12 := forbidden12 w hd
  simp only [right0,right6] at block12
  have block21 := forbidden21 w hd
  simp only [dot5,dot19,right0,right2,right6,right7,right8] at block21
  have block22 := forbidden22 w hd
  simp only [dot2,dot19,right0,right1,right6,right7,right8] at block22
  have block25 := forbidden25 w hd
  simp only [dot2,dot22,right0,right1,right6,right7,right9] at block25
  have block26 := forbidden26 w hd
  simp only [dot5,dot22,right0,right2,right6,right7,right9] at block26
  have block29 := forbidden29 w hd
  simp only [right6,right7] at block29
  have block31 := forbidden31 w hd
  simp only [dot5,dot19,right2,right6,right8] at block31
  have block32 := forbidden32 w hd
  simp only [dot2,dot19,right1,right6,right8] at block32
  have block35 := forbidden35 w hd
  simp only [dot2,dot22,right1,right6,right9] at block35
  have block36 := forbidden36 w hd
  simp only [dot5,dot22,right2,right6,right9] at block36
  have pass7 := List.all_eq_true.mp pass6 (w 16) (all_letters _)
  simp only [block12,block21,block22,block25,block26,block29,block31,block32,block35,block36,decide_false,Bool.false_or] at pass7
  have block8 := forbidden8 w hd
  simp only [right3,right6] at block8
  have block15 := forbidden15 w hd
  simp only [right0,right3] at block15
  have pass8 := List.all_eq_true.mp pass7 (w 8) (all_letters _)
  simp only [block8,block15,decide_false,Bool.false_or] at pass8
  have block2 := forbidden2 w hd
  simp only [dot10,right4] at block2
  have block9 := forbidden9 w hd
  simp only [right3,right4] at block9
  have block18 := forbidden18 w hd
  simp only [dot10] at block18
  have block23 := forbidden23 w hd
  simp only [dot10,dot19,right3,right4,right6,right7,right8] at block23
  have block24 := forbidden24 w hd
  simp only [dot10,dot22,right3,right4,right6,right7,right9] at block24
  have block34 := forbidden34 w hd
  simp only [dot10,dot19,right4,right6,right8] at block34
  have block37 := forbidden37 w hd
  simp only [dot10,dot22,right4,right6,right9] at block37
  have pass9 := List.all_eq_true.mp pass8 (w 9) (all_letters _)
  simp only [block2,block9,block18,block23,block24,block34,block37,decide_false,Bool.false_or] at pass9
  have block3 := forbidden3 w hd
  simp only [dot13,right5] at block3
  have block7 := forbidden7 w hd
  simp only [right4,right5] at block7
  have block10 := forbidden10 w hd
  simp only [right3,right5] at block10
  have block19 := forbidden19 w hd
  simp only [dot13] at block19
  have block20 := forbidden20 w hd
  simp only [dot13,dot19,right3,right5,right6,right7,right8] at block20
  have block27 := forbidden27 w hd
  simp only [dot13,dot22,right3,right5,right6,right7,right9] at block27
  have block33 := forbidden33 w hd
  simp only [dot13,dot19,right5,right6,right8] at block33
  have block38 := forbidden38 w hd
  simp only [dot13,dot22,right5,right6,right9] at block38
  have pass10 := List.all_eq_true.mp pass9 (w 12) (all_letters _)
  simp only [block3,block7,block10,block19,block20,block27,block33,block38,decide_false,Bool.false_or] at pass10
  contradiction

theorem excludes_uniform (w : Sequence 26) (d : Nucleotide)
    (uniform : ∀ i, ¬ target.positionPaired i → w i = d) : ¬ SixPair.Designs w target := by
  intro hd
  obtain ⟨design,normal⟩ := SixPair.normalize_design _ _ hd
  apply excludes_normal _ (SixPair.heavy d) design normal
  intro i hi
  simp [SixPair.normalize,hi,uniform i hi]

theorem separation : (∃ w, SixPair.Designs w target) ∧
    ¬ ∃ (w : Sequence 26) (d : Nucleotide), SixPair.Designs w target ∧
      ∀ i, ¬ target.positionPaired i → w i = d :=
  ⟨⟨mixed,mixed_designs⟩,fun ⟨w,d,hd,hu⟩ => excludes_uniform w d hu hd⟩

#print axioms separation

end CommonGap
