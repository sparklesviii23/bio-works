/-
Certificate checks in several parts.  The memory of the kernel grows with the length of a single evaluation; long checks are therefore split into several theorems.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.ZukerSound
namespace Frontiers
open FullTurner
open Turner (Base SS site allFrom)

theorem allFrom_append {p : Nat → Bool} {b : Nat} : ∀ {m a m' : Nat}, allFrom p m a = true → b = a + m → allFrom p m' b = true → allFrom p (m + m') a = true
  | 0, a, m', _, hb, h2 => by subst hb; rw [Nat.zero_add]; exact h2
  | m + 1, a, m', h1, hb, h2 => by
    rw [show m + 1 + m' = (m + m') + 1 by omega]
    simp only [allFrom, Bool.and_eq_true] at h1 ⊢
    exact ⟨h1.1, allFrom_append (m := m) (a := a + 1) h1.2 (by omega) h2⟩

/-! ## Packed words

The kernel reads a letter of a long list slowly.  A word as one number with two bits for each letter is faster. -/

/-- The word as a number: A C G U = 0 1 2 3, first letter in the lowest bits. -/
def encode : List Base → Nat
  | [] => 0
  | b :: r => letter b + 4 * encode r

/-- Letter `s` of a packed word. -/
def unpack (c s : Nat) : Base :=
  match (c >>> (2 * s)) % 4 with
  | 0 => .A
  | 1 => .C
  | 2 => .G
  | _ => .U

theorem unpack_encode (w : List Base) : unpack (encode w) = site w := by
  funext s
  induction w generalizing s with
  | nil => simp [encode, unpack, site]
  | cons b r ih =>
    cases s with
    | zero =>
      unfold unpack encode site
      rw [Nat.mul_zero, Nat.shiftRight_zero, Nat.add_mul_mod_self_left]
      cases b <;> rfl
    | succ s =>
      have h : (letter b + 4 * encode r) >>> (2 * (s + 1)) = encode r >>> (2 * s) := by
        rw [show 2 * (s + 1) = 2 + 2 * s by omega, Nat.shiftRight_add]
        congr 1
        rw [Nat.shiftRight_eq_div_pow]
        have : letter b < 4 := by cases b <;> decide
        omega
      have h2 : site (b :: r) (s + 1) = site r s := rfl
      rw [h2, ← ih s]
      have e : encode (b :: r) = letter b + 4 * encode r := rfl
      unfold unpack
      rw [e, h]

/-! ## Parts of the optimality check -/

/-- All conditions of `validCheck` without those for pairs. -/
def validHead (L : Loops) (n : Nat) (c : Cert) : Bool :=
  decide (c.W n ≤ 0) &&
  allFrom (fun e => decide (c.R 0 e e ≤ 0)) (n + 1) 0 &&
  allFrom (fun i => decide (c.W i ≤ c.W (i + 1)) &&
    allFrom (fun e => allFrom (fun m => decide (c.R m i e ≤ L.mlUnp + c.R m (i + 1) e)) 3 0) (n - i) (i + 1)) n 0

/-- The conditions for the pairs with 5' sites `a, …, a + m - 1`. -/
def validPairs (L : Loops) (n : Nat) (c : Cert) (a m : Nat) : Bool :=
  allFrom (fun i => allFrom (fun j => pairCheck L n c i j) (n - (i + 1)) (i + 1)) m a

theorem pairs_append {L : Loops} {n : Nat} {c : Cert} {a m b m' : Nat} (h1 : validPairs L n c a m = true) (hb : b = a + m) (h2 : validPairs L n c b m' = true) :
    validPairs L n c a (m + m') = true := allFrom_append h1 hb h2

theorem valid_of_parts {L : Loops} {n : Nat} {c : Cert} (h1 : validHead L n c = true) (h2 : validPairs L n c 0 n = true) : validCheck L n c = true := by
  unfold validCheck; unfold validHead at h1; unfold validPairs at h2; rw [h1, h2]; rfl

/-- Unique optimality from the parts. -/
theorem unique_of_parts {L : Loops} {n s : Nat} {T : SS} {gap : Int} {c : Cert} (h0 : (decide (1 ≤ gap) && decide (L.Compat n T)) = true) (h1 : validHead L n c = true)
    (h2 : validPairs L n c 0 n = true) (h3 : avoidForest L c s L.extCtx (fun _ i => c.W i) 0 0 T (L.energy T + gap) = true) : L.Unique n T gap := by
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h0
  exact unique_of_valid h0.1 h0.2 (valid_of_check (valid_of_parts h1 h2)) h3

end Frontiers
