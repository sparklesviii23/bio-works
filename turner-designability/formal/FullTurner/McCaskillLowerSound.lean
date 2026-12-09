/-
Upper bounds for equilibrium probabilities from explicit lists of rivals.

Every finite list of distinct compatible structures `S₁, …, S_m` gives the lower bound `∑ e^(-(E(S_k) - E(T))/RT)` for the
shifted partition function, and therefore an upper bound for `P(T)` (`prob_le_of_rivals`).  The check is done in integer
arithmetic: energies are computed by the kernel, weights are rounded down, and distinctness follows from strictly
increasing code numbers.  (Lower bounds from a dynamic program are in `McCaskillCheck.lean`, `prob_le_of_check`.)
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.McCaskillCheck
namespace FullTurner
open Turner (Base SS site)

namespace Loops
variable {L : Loops} {n : Nat}

/-- **Lower bound for the shifted partition function** from distinct compatible structures. -/
theorem shifted_ge_of_list {T : SS} {Rs : List SS} (hd : Rs.Nodup) (hc : ∀ S ∈ Rs, L.Compat n S) :
    (Rs.map fun S => boltz (L.energy S - L.energy T)).sum ≤ L.shifted n T := by
  rw [← List.sum_toFinset _ hd]
  exact Finset.sum_le_sum_of_subset_of_nonneg
    (fun S hS => (L.mem_ensemble n).2 (hc S (List.mem_toFinset.1 hS))) fun _ _ _ => (Real.exp_pos _).le

/-- If every rival costs at least `gap` more than `T`, then more than half of the equilibrium mass can only be lost to at
least `e^(gap/RT)` rivals. -/
theorem card_rivals_ge {T : SS} {gap : Int} (hu : L.Unique n T gap) (hp : L.prob n T ≤ 1 / 2) :
    1 ≤ ((L.ensemble n).erase T).card * boltz gap := by
  have hT := hu.2.1
  have hm := (L.mem_ensemble n).2 hT
  have h1 : 2 ≤ L.shifted n T := by
    rw [prob_eq] at hp
    have := (one_div_le_one_div (shifted_pos hT) (by norm_num : (0 : ℝ) < 2)).1 hp
    exact this
  unfold shifted at h1
  rw [← Finset.add_sum_erase _ _ hm] at h1
  have h2 : ∑ S ∈ (L.ensemble n).erase T, Real.exp (-((L.energy S - L.energy T : Int) : ℝ) / RT) ≤
      ∑ S ∈ (L.ensemble n).erase T, boltz gap := by
    refine Finset.sum_le_sum fun S hS => ?_
    have hS' := Finset.mem_erase.1 hS
    have := hu.2.2 S ((L.mem_ensemble n).1 hS'.2) hS'.1
    exact boltz_le_iff.2 (by omega)
  rw [Finset.sum_const, nsmul_eq_mul] at h2
  have h3 : Real.exp (-((L.energy T - L.energy T : Int) : ℝ) / RT) = 1 := by simp
  linarith

end Loops

/-! ## The integer check -/

/-- A number that determines the position in lexicographic order of the dot-bracket strings; only used to see that the
structures of a list are distinct. -/
def codeAux : SS → Nat → Nat
  | .nil, a => a
  | .dot r, a => codeAux r (3 * a)
  | .arc x r, a => codeAux r (3 * codeAux x (3 * a + 1) + 2)

def code (S : SS) : Nat := codeAux S 1

/-- The codes of the list increase strictly, starting above `a`. -/
def increasing : Nat → List SS → Bool
  | _, [] => true
  | a, S :: Rs => Nat.blt a (code S) && increasing (code S) Rs

theorem increasing_spec : ∀ {Rs : List SS} {a : Nat}, increasing a Rs = true → (∀ S ∈ Rs, a < code S) ∧ Rs.Nodup
  | [], _, _ => by simp
  | S :: Rs, a, h => by
    simp only [increasing, Bool.and_eq_true, Nat.blt_eq] at h
    obtain ⟨h1, h2⟩ := increasing_spec h.2
    refine ⟨fun S' hS' => ?_, List.nodup_cons.2 ⟨fun hm => lt_irrefl _ (h1 S hm), h2⟩⟩
    rcases List.mem_cons.1 hS' with rfl | hm
    · exact h.1
    · exact h.1.trans (h1 S' hm)

/-- Sum of the weights relative to the energy `E`, rounded down, in units of `1 / unit`. -/
def rivalSum (L : Loops) (E : Int) : List SS → Nat
  | [] => 0
  | S :: Rs => wLB (L.energy S - E) + rivalSum L E Rs

theorem rivalSum_le (L : Loops) (E : Int) : ∀ Rs : List SS,
    (rivalSum L E Rs : ℝ) ≤ (Rs.map fun S => boltz (L.energy S - E)).sum * unit
  | [] => by simp [rivalSum]
  | S :: Rs => by
    simp only [rivalSum, Nat.cast_add, List.map_cons, List.sum_cons, add_mul]
    exact add_le_add (wLB_spec _) (rivalSum_le L E Rs)

/-- The list consists of distinct compatible structures, and their weights prove `P(T) ≤ p / q`. -/
def rivalCheck (L : Loops) (n : Nat) (T : SS) (p q : Nat) (Rs : List SS) : Bool :=
  Nat.ble 1 p && Nat.ble 1 q && increasing 0 Rs && Rs.all (fun S => decide (L.Compat n S)) &&
  Nat.ble (q * unit) (p * rivalSum L (L.energy T) Rs)

/-- **Upper bound for `P(T)` from explicit rivals.**  (The list may contain `T` itself, with weight 1.) -/
theorem prob_le_of_rivals {L : Loops} {n : Nat} {T : SS} {p q : Nat} {Rs : List SS}
    (h : rivalCheck L n T p q Rs = true) : L.prob n T ≤ (p : ℝ) / q := by
  simp only [rivalCheck, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨hp, hq⟩, hi⟩, hc⟩, hs⟩ := h
  have hp : (0 : ℝ) < p := by exact_mod_cast Nat.le_of_ble_eq_true hp
  have hq : (0 : ℝ) < q := by exact_mod_cast Nat.le_of_ble_eq_true hq
  have h1 := Loops.shifted_ge_of_list (T := T) (increasing_spec hi).2 hc
  have h2 := rivalSum_le L (L.energy T) Rs
  have h3 : (q : ℝ) * unit ≤ p * rivalSum L (L.energy T) Rs := by exact_mod_cast Nat.le_of_ble_eq_true hs
  have h4 : (q : ℝ) / p ≤ L.shifted n T := by
    refine le_trans ?_ h1
    rw [div_le_iff₀ hp]
    refine le_of_mul_le_mul_right ?_ unit_pos
    calc (q : ℝ) * unit ≤ p * rivalSum L (L.energy T) Rs := h3
      _ ≤ p * ((Rs.map fun S => boltz (L.energy S - L.energy T)).sum * unit) := mul_le_mul_of_nonneg_left h2 hp.le
      _ = _ := by ring
  have h5 := Loops.prob_le (div_pos hq hp) h4
  rwa [one_div_div] at h5

end FullTurner
