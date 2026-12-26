import IsolatedPairs.ChainFamily
import Mathlib.Tactic.FinCases
open RNA
namespace ChainArcs
open ChainFamily

/-- Four left exterior arcs, three arcs per repeat shell, the heavy tip
and the right exterior hairpin. -/
abbrev Slot (r : Nat) := Fin 4 ⊕ ((Fin r × Fin 3) ⊕ Bool)

def left (r : Nat) : Slot r → Nat
  | .inl k => match k.val with | 0 => 0 | 1 => 3 | 2 => 5 | _ => 6
  | .inr (.inl (i,d)) => 9 + 5*i.val + d.val
  | .inr (.inr false) => 9 + 5*r
  | .inr (.inr true) => 15 + 8*r

def right (r : Nat) : Slot r → Nat
  | .inl k => match k.val with | 0 => 2 | 1 => 14+8*r | 2 => 13+8*r | _ => 8
  | .inr (.inl (i,d)) => if d.val = 2 then 13+5*i.val else 12+8*r-3*i.val-2*d.val
  | .inr (.inr false) => 12+5*r
  | .inr (.inr true) => 17+8*r

theorem leaf_in_shell (X : SecondaryStructure n) :
    HasPair (rightShell X) 2 4 := by
  unfold rightShell
  apply resize_pair
  exact wrap_pair (append_left dot (wrap_pair (append_left X (outer_pair dot))))

theorem shell_leaf (X : SecondaryStructure n) (r i : Nat) (h : i < r) :
    HasPair (shells X r) (5*i+2) (5*i+4) := by
  induction r generalizing i with
  | zero => omega
  | succ r ih =>
    change HasPair (resize _ (rightShell (shells X r))) _ _
    apply resize_pair
    cases i with
    | zero => exact leaf_in_shell _
    | succ i =>
      convert rightShell_lift (ih i (by omega)) using 1 <;> omega

theorem shells_lift {X : SecondaryStructure n} {i j : Nat} (h : HasPair X i j) (r : Nat) :
    HasPair (shells X r) (5*r+i) (5*r+j) := by
  induction r with
  | zero => simpa [shells] using h
  | succ r ih =>
    change HasPair (resize _ (rightShell (shells X r))) _ _
    apply resize_pair
    convert rightShell_lift ih using 1 <;> omega

theorem leftShell_outer (X : SecondaryStructure n) :
    HasPair (leftShell X) 0 (n+7) := by
  unfold leftShell
  apply resize_pair
  convert outer_pair (dot.appendConsecutive (light.appendConsecutive X).wrapOuter) using 1 <;> omega

theorem leftShell_inner (X : SecondaryStructure n) :
    HasPair (leftShell X) 2 (n+6) := by
  unfold leftShell
  apply resize_pair
  convert wrap_pair (append_right dot (outer_pair (light.appendConsecutive X))) using 1 <;> omega

theorem leftShell_leaf (X : SecondaryStructure n) :
    HasPair (leftShell X) 3 5 := by
  unfold leftShell
  apply resize_pair
  exact wrap_pair (append_right dot (wrap_pair (append_left X (outer_pair dot))))

theorem surround_left (X : SecondaryStructure n) :
    HasPair (surround X) 0 2 := by
  unfold surround
  exact resize_pair _ (append_left light (append_left (leftShell X) (outer_pair dot)))

theorem surround_middle {X : SecondaryStructure n} {i j : Nat}
    (h : HasPair (leftShell X) i j) : HasPair (surround X) (3+i) (3+j) := by
  unfold surround
  exact resize_pair _ (append_left light (append_right light h))

theorem surround_right (X : SecondaryStructure n) :
    HasPair (surround X) (n+11) (n+13) := by
  unfold surround
  apply resize_pair
  have h := append_right (light.appendConsecutive (leftShell X)) (outer_pair dot)
  change HasPair _ ((3+(n+8))+0) ((3+(n+8))+2) at h
  rw [show 3+(n+8)+0 = n+11 by omega, show 3+(n+8)+2 = n+13 by omega] at h
  exact h

theorem pair (r : Nat) (q : Slot r) : HasPair (full r) (left r q) (right r q) := by
  unfold full
  apply resize_pair
  rcases q with k | ⟨i,d⟩ | b
  · fin_cases k
    · exact surround_left _
    · convert surround_middle (leftShell_outer (shells heavy r)) using 1 <;>
        simp [left,right] <;> omega
    · convert surround_middle (leftShell_inner (shells heavy r)) using 1 <;>
        simp [left,right] <;> omega
    · exact surround_middle (leftShell_leaf (shells heavy r))
  · have hi := i.isLt
    by_cases hd : d.val = 2
    · convert surround_lift (shell_leaf heavy r i.val hi) using 1 <;> simp [left,right,hd] <;> omega
    · have hsmall : d.val ≤ 1 := by have := d.isLt; omega
      convert surround_lift (shell_wall heavy r i.val d.val hi hsmall) using 1 <;>
        simp [left,right,hd] <;> omega
  · cases b
    · convert surround_lift (shells_lift (outer_pair (SecondaryStructure.empty 2)) r) using 1 <;>
        simp [left,right,heavy] <;> omega
    · convert surround_right (shells heavy r) using 1 <;> simp [left,right] <;> omega

theorem left_injective (r : Nat) : Function.Injective (left r) := by
  intro p q eq
  rcases p with i | ⟨i,d⟩ | b <;> rcases q with j | ⟨j,e⟩ | c
  · fin_cases i <;> fin_cases j <;> simp_all [left]
  · have hi := j.isLt
    fin_cases i <;> simp [left] at eq <;> omega
  · fin_cases i <;> cases c <;> simp [left] at eq <;> omega
  · have hi := i.isLt
    fin_cases j <;> simp [left] at eq <;> omega
  · have hd := d.isLt
    have he := e.isLt
    have ij : i.val = j.val := by simp [left] at eq; omega
    have de : d.val = e.val := by simp [left] at eq; omega
    rw [Fin.ext ij, Fin.ext de]
  · have hi := i.isLt
    have hd := d.isLt
    cases c <;> simp [left] at eq <;> omega
  · cases b <;> fin_cases j <;> simp [left] at eq <;> omega
  · have hj := j.isLt
    have he := e.isLt
    cases b <;> simp [left] at eq <;> omega
  · cases b <;> cases c <;> simp_all [left] <;> omega

def arc (r : Nat) (q : Slot r) : Arc (ChainCoordinates.length r) :=
  ⟨⟨left r q, by obtain ⟨a,_,h,_⟩ := pair r q; rw [← h]; exact a.left.isLt⟩,
   ⟨right r q, by obtain ⟨a,_,_,h⟩ := pair r q; rw [← h]; exact a.right.isLt⟩,
   by obtain ⟨a,_,hl,hr⟩ := pair r q
      change left r q < right r q
      rw [← hl, ← hr]
      exact a.ordered⟩

theorem arc_mem (r : Nat) (q : Slot r) : arc r q ∈ (full r).arcs := by
  obtain ⟨a,ha,hl,hr⟩ := pair r q
  have h : a = arc r q := Arc.ext (Fin.ext hl) (Fin.ext hr)
  exact h ▸ ha

theorem arc_injective (r : Nat) : Function.Injective (arc r) :=
  fun _ _ h => left_injective r (congrArg (fun a => a.left.val) h)

theorem arcs_eq (r : Nat) : (full r).arcs = Finset.univ.image (arc r) := by
  symm
  apply Finset.eq_of_subset_of_card_le
  · intro a ha
    obtain ⟨q,_,rfl⟩ := Finset.mem_image.mp ha
    exact arc_mem r q
  · rw [Finset.card_image_of_injective _ (arc_injective r), Finset.card_univ]
    change pairCount (full r) ≤ _
    simp [full]
    omega

theorem arc_cases {r : Nat} {a : Arc (ChainCoordinates.length r)} (h : a ∈ (full r).arcs) :
    ∃ q, arc r q = a := by
  rw [arcs_eq] at h
  obtain ⟨q,_,eq⟩ := Finset.mem_image.mp h
  exact ⟨q,eq⟩

#print axioms arcs_eq
end ChainArcs
