/-
The program makes at most `240 (n + 1) ^ 3` steps, for every bound `B ≤ n` on interior loops; in particular without a
restriction of interior loops (`B = n`).  The cost model is described in `Core.lean`.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Core
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
namespace Tier1
open Tick

variable {P : Type} {O : Ops P} {A : Weights P} {n B : Nat}

theorem sumM_steps {f : Nat → Tick P} {b : Nat} : ∀ c k acc, (∀ m, k ≤ m → m < k + c → (f m).steps ≤ b) →
    (sumM O f c k acc).steps ≤ c * (b + 3)
  | 0, _, _, _ => by simp [sumM]
  | c + 1, k, acc, h => by
    simp only [sumM, steps_bind, steps_tick]
    have h1 := h k le_rfl (by omega)
    have h2 := sumM_steps c (k + 1) (O.add acc (f k).val) fun m a b => h m (by omega) (by omega)
    rw [Nat.add_mul]; omega

theorem build_steps {α : Type} {f : Nat → Array α → Tick α} {b : Nat} : ∀ c k acc,
    (∀ m acc, m < k + c → (f m acc).steps ≤ b) → (build f c k acc).steps ≤ c * (b + 3)
  | 0, _, _, _ => by simp [build]
  | c + 1, k, acc, h => by
    simp only [build, steps_bind, steps_tick]
    have h1 := h k acc (by omega)
    have h2 := build_steps c (k + 1) (acc.push (f k acc).val) fun m acc a => h m acc (by omega)
    rw [Nat.add_mul]; omega

theorem sizeCell_steps (V g : Array (Array P)) (i j s : Nat) : (sizeCell O A n V g i j s).steps ≤ 91 := by
  unfold sizeCell
  split
  · simp only [steps_bind, steps_tick]
    have := sumM_steps (O := O) (f := fun a => do tick 12; pure (smallTerm O A n V i j a (s - a))) (b := 12)
      (s + 1) 0 O.zero fun m _ _ => by simp
    omega
  · simp

theorem multiCell_steps (T : Array (Array P)) (m : Array P) (i e : Nat) (he : e ≤ n) :
    (multiCell O n T m i e).steps ≤ 9 * n := by
  have := sumM_steps (O := O) (f := fun k => do tick 6; pure (O.mul (m.getD k O.zero) (look O n T k e))) (b := 6)
    (e - (i + 1)) (i + 1) O.zero fun m _ _ => by simp
  unfold multiCell; omega

theorem vCell_steps (V M1 M g : Array (Array P)) (i j : Nat) (hj : j ≤ n) :
    (vCell O A n B V M1 M g i j).steps ≤ 20 + 94 * (B + 1) + 9 * n := by
  unfold vCell
  split
  · simp only [steps_bind, steps_tick, steps_pure]
    have h1 := sumM_steps (O := O) (f := sizeCell O A n V g i j) (min (B + 1) (j - i - 2)) 0 (A.hairpin i j)
      fun s _ _ => sizeCell_steps V g i j s
    have h2 := multiCell_steps (O := O) (n := n) M1 (M.getD (n - (i + 1)) #[]) (i + 1) j hj
    omega
  · simp; omega

theorem rowM_steps (i : Nat) (T : Tab P) :
    (rowM O A n B i T).steps ≤ (n + 1) * (127 * (B + 1) + 18 * n + 60) + 10 := by
  simp only [rowM, steps_bind, steps_tick, steps_pure]
  have h1 := build_steps (f := fun j _ => build (fun s _ => genCell O A n T.V T.g i j s) (B + 1) 0 #[])
    (b := (B + 1) * 33) (n + 1) 0 #[] fun j _ _ => build_steps (B + 1) 0 #[] fun s _ _ => by simp [genCell]
  generalize (build (fun j _ => build (fun s _ => genCell O A n T.V T.g i j s) (B + 1) 0 #[]) (n + 1) 0 #[]) = g at h1 ⊢
  have h2 := build_steps (f := fun j _ => vCell O A n B T.V T.M1 T.M g.val i j) (n + 1) 0 #[]
    fun j _ hj => vCell_steps T.V T.M1 T.M g.val i j (by omega)
  generalize (build (fun j _ => vCell O A n B T.V T.M1 T.M g.val i j) (n + 1) 0 #[]) = v at h2 ⊢
  have h3 := build_steps (f := fun e acc => m1Cell O A v.val i e acc) (b := 12) (n + 1) 0 #[] fun e _ _ => by simp [m1Cell]
  generalize (build (fun e acc => m1Cell O A v.val i e acc) (n + 1) 0 #[]) = m1 at h3 ⊢
  have h4 := build_steps (f := fun e _ => m0Cell O A n T.M0 m1.val i e) (b := 8) (n + 1) 0 #[] fun e _ _ => by simp [m0Cell]
  generalize (build (fun e _ => m0Cell O A n T.M0 m1.val i e) (n + 1) 0 #[]) = m0 at h4 ⊢
  have h5 := build_steps (f := fun e acc => mCell O n T.M1 m0.val i e acc) (b := 4 + 9 * n) (n + 1) 0 #[] (by
    intro e acc he
    unfold mCell
    split
    · simp only [steps_bind, steps_tick, steps_pure]
      have := multiCell_steps (O := O) (n := n) T.M1 acc i e (by omega)
      omega
    · simp; omega)
  have e : (n + 1) * (127 * (B + 1) + 18 * n + 60) = (n + 1) * ((B + 1) * 33 + 3) +
      (n + 1) * (20 + 94 * (B + 1) + 9 * n + 3) + (n + 1) * (12 + 3) + (n + 1) * (8 + 3) + (n + 1) * (4 + 9 * n + 3) +
      (n + 1) := by ring
  omega

theorem rowsM_steps : ∀ c, (rowsM O A n B c).steps ≤ c * ((n + 1) * (127 * (B + 1) + 18 * n + 60) + 13)
  | 0 => by simp [rowsM]
  | c + 1 => by
    simp only [rowsM, steps_bind, steps_tick]
    have h1 := rowsM_steps c
    have h2 := rowM_steps (O := O) (A := A) (B := B) (n := n) (n - c) (rowsM O A n B c).val
    rw [Nat.add_mul]; omega

theorem wRow_steps (V : Array (Array P)) : (wRow O A n V).steps ≤ (n + 1) * (13 * n + 7) := by
  refine (build_steps (f := wCell O A n V) (b := 13 * n + 4) (n + 1) 0 #[] ?_).trans (le_of_eq rfl)
  intro e acc he
  cases e with
  | zero => simp [wCell]
  | succ e =>
    simp only [wCell, steps_bind, steps_tick]
    have := sumM_steps (O := O) (f := fun i => do tick 10; pure (O.mul (acc.getD i O.zero) (O.mul (A.ext i e) (look O n V i e))))
      (b := 10) e 0 (acc.getD e O.zero) fun m _ _ => by simp
    omega

theorem fill_steps (hB : B ≤ n) : (fill O A n B).steps + 2 ≤ 240 * (n + 1) ^ 3 := by
  simp only [fill, steps_bind, steps_pure]
  have h1 := rowsM_steps (O := O) (A := A) (B := B) (n := n) (n + 1)
  have h2 := wRow_steps (O := O) (A := A) (n := n) (rowsM O A n B (n + 1)).val.V
  have h3 : 127 * (B + 1) + 18 * n + 60 ≤ 205 * (n + 1) := by omega
  have h4 := Nat.mul_le_mul_left (n + 1) h3
  have h5 := Nat.mul_le_mul_left (n + 1) (Nat.add_le_add_right h4 13)
  have h6 : (n + 1) ^ 3 = (n + 1) * ((n + 1) * (n + 1)) := by ring
  have h7 : 1 ≤ (n + 1) * (n + 1) := Nat.mul_pos (by omega) (by omega)
  have h8 : (n + 1) * (13 * n + 7) ≤ 13 * ((n + 1) * ((n + 1) * (n + 1))) := by nlinarith
  have h9 : (n + 1) * 1 ≤ (n + 1) * ((n + 1) * (n + 1)) := Nat.mul_le_mul_left _ h7
  rw [h6]
  nlinarith

/-- **Cubic running time**, for every algebra of scores and every bound `B ≤ n` on interior loops. -/
theorem total_steps (hB : B ≤ n) : (total O A n B).steps ≤ 240 * (n + 1) ^ 3 := by
  simp only [total, steps_bind, steps_tick, steps_pure]
  exact fill_steps hB

end Tier1
