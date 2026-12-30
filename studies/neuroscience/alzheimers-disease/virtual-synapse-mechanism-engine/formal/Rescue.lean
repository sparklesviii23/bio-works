import Std

/- Tier 2. A tagged contact below the barrier relaxes by one unit under
sustained negative drive. At the barrier the same contact is absorbed.
This is a discrete abstraction, independent of the nonlinear rate solver. -/
namespace Rescue

def relax (H z : Nat) := if H ≤ z then H else z - 1

def wash (H z : Nat) : Nat → Nat
  | 0 => z
  | t+1 => relax H (wash H z t)

theorem absorbing (H : Nat) : relax H H = H := by simp [relax]

theorem fixed_iff (H z : Nat) (bounded : z ≤ H) :
    relax H z = z ↔ z = 0 ∨ z = H := by
  unfold relax
  split <;> omega

theorem absorbed_every_time (H t : Nat) : wash H H t = H := by
  induction t with
  | zero => rfl
  | succ t ih => simp only [wash, ih, absorbing]

theorem recoverable_path (H z t : Nat) (safe : z < H) : wash H z t = z - t := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [wash, ih]
    unfold relax
    split <;> omega

theorem recovery_iff (H z : Nat) (barrier : 0 < H) (bounded : z ≤ H) :
    (∃ t, wash H z t = 0) ↔ z < H := by
  constructor
  · intro h
    obtain ⟨t, h⟩ := h
    by_cases c : z = H
    · rw [c, absorbed_every_time] at h
      omega
    omega
  · intro h
    exact ⟨z, by rw [recoverable_path H z z h, Nat.sub_self]⟩

theorem two_basins (H : Nat) (barrier : 0 < H) :
    relax H 0 = 0 ∧ relax H H = H ∧ (0 : Nat) ≠ H := by
  have zero := (fixed_iff H 0 (Nat.zero_le H)).mpr (Or.inl rfl)
  exact ⟨zero, absorbing H, by omega⟩

/- One unit below is 0.001 of the removal coordinate. Recorded margins
are rounded outwards. A negative step means the immune brake buys time,
and the positive step is the residual drive during a circuit intervention. -/
def down (d z : Nat) := if 1000 ≤ z then 1000 else z - d
def up (a z : Nat) := min 1000 (z+a)
def follow (m z : Nat) := wash 1000 (up m z) 1000

theorem down_cannot_restore_removed (d : Nat) : down d 1000 = 1000 := by simp [down]
theorem up_cannot_restore_removed (a : Nat) : up a 1000 = 1000 := by
  simp [up]

theorem late_basin (z : Nat) (closed : 1000 ≤ z) (d a m : Nat) :
    follow m (down d (up a z)) = 1000 := by
  have h : up a z = 1000 := by unfold up; omega
  rw [h, down_cannot_restore_removed]
  unfold follow
  rw [up_cannot_restore_removed, absorbed_every_time]

theorem robust_reversal (z d first second peak : Nat)
    (start : 850 ≤ z ∧ z ≤ 853)
    (brake : 103 ≤ d ∧ d ≤ 105)
    (unprotected : 156 ≤ first ∧ first ≤ 160)
    (later : 157 ≤ second ∧ second ≤ 160)
    (overshoot : peak ≤ 85) :
    follow peak (up second (down d z)) = 0 ∧
    follow peak (down d (up first z)) = 1000 := by
  have wall : up first z = 1000 := by unfold up; omega
  have safe : up peak (up second (down d z)) < 1000 := by
    unfold down up
    split <;> omega
  constructor
  · unfold follow
    rw [recoverable_path _ _ _ safe]
    omega
  · rw [wall, down_cannot_restore_removed]
    unfold follow
    rw [up_cannot_restore_removed, absorbed_every_time]

theorem concrete_witness :
    follow 84 (up 159 (down 104 852)) = 0 ∧
    follow 84 (down 104 (up 157 852)) = 1000 := by
  exact robust_reversal 852 104 157 159 84 (by decide) (by decide)
    (by decide) (by decide) (by decide)

theorem noncommuting_actions :
    (fun z => down 104 (up 158 z)) ≠ (fun z => up 158 (down 104 z)) := by
  intro h
  have bad := congrFun h 852
  exact (by decide : down 104 (up 158 852) ≠ up 158 (down 104 852)) bad

theorem no_barrier_commutation (z a b : Int) :
    z + a + b = z + b + a := by omega

end Rescue

