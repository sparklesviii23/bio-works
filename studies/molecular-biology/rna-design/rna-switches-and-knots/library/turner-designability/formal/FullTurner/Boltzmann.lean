/-
Boltzmann weights at 37 °C, the partition function over all secondary structures, equilibrium probabilities and
the ensemble defect; rational bounds for Boltzmann weights from Taylor's formula.
Author: Pomirleanu Vlad-Andrei
-/
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import FullTurner.ZukerSound
namespace FullTurner
open Turner (Base SS site)

/-! ## Boltzmann weights -/

/-- `RT` at 310.15 K in dcal/mol: `310.15 · 1.98717 / 10`, the constants of ViennaRNA. -/
noncomputable def RT : ℝ := 61.63207755

theorem RT_eq : RT = 310.15 * 1.98717 / 10 := by unfold RT; norm_num

theorem RT_pos : 0 < RT := by unfold RT; norm_num

/-- Boltzmann weight of the energy `e` (dcal/mol). -/
noncomputable def boltz (e : Int) : ℝ := Real.exp (-(e : ℝ) / RT)

theorem boltz_pos (e : Int) : 0 < boltz e := Real.exp_pos _

theorem boltz_nonneg (e : Int) : 0 ≤ boltz e := (boltz_pos e).le

@[simp] theorem boltz_zero : boltz 0 = 1 := by simp [boltz]

theorem boltz_add (a b : Int) : boltz (a + b) = boltz a * boltz b := by
  unfold boltz; rw [← Real.exp_add]; congr 1; push_cast; ring

theorem boltz_sub (a b : Int) : boltz (a - b) = boltz a / boltz b := by
  rw [eq_div_iff (boltz_pos b).ne', ← boltz_add]; congr 1; omega

theorem boltz_le_iff {a b : Int} : boltz a ≤ boltz b ↔ b ≤ a := by
  unfold boltz
  rw [Real.exp_le_exp, div_le_div_iff_of_pos_right RT_pos, neg_le_neg_iff, Int.cast_le]

theorem boltz_lt_iff {a b : Int} : boltz a < boltz b ↔ b < a := by
  rw [← not_le, boltz_le_iff, not_le]

theorem boltz_mul_nat (a : Int) (k : Nat) : boltz (a * k) = boltz a ^ k := by
  induction k with
  | zero => simp
  | succ k ih => rw [pow_succ, ← ih, ← boltz_add]; congr 1; push_cast; ring

/-! ## Rational bounds

`e^(1/RT)` lies between two rationals with denominator `2^100`.  The lower bound is a Taylor polynomial of the
exponential function rounded down, the upper bound a Taylor polynomial with remainder rounded up.  Powers of the two
numbers bound the Boltzmann weight of every integer energy. -/

/-- Numerator of the bounds for `e^(1/RT)`. -/
def stepNum : Nat := 1288386400712620341909075216461

/-- `stepNum / 2^100 ≤ e^(1/RT)` -/
def stepLo : ℚ := stepNum / 2 ^ 100

/-- `e^(1/RT) ≤ (stepNum + 1) / 2^100` -/
def stepHi : ℚ := (stepNum + 1) / 2 ^ 100

theorem stepLo_le : (stepLo : ℝ) ≤ boltz (-1) := by
  have h := Real.sum_le_exp_of_nonneg (x := 1 / RT) (by unfold RT; norm_num) 14
  have e : boltz (-1) = Real.exp (1 / RT) := by unfold boltz; norm_num
  rw [e]
  refine le_trans ?_ h
  unfold stepLo stepNum RT
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.factorial]
  norm_num

theorem le_stepHi : boltz (-1) ≤ (stepHi : ℝ) := by
  have h := Real.exp_bound' (x := 1 / RT) (by unfold RT; norm_num) (by unfold RT; norm_num) (n := 14) (by norm_num)
  have e : boltz (-1) = Real.exp (1 / RT) := by unfold boltz; norm_num
  rw [e]
  refine le_trans h ?_
  unfold stepHi stepNum RT
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.factorial]
  norm_num

theorem stepLo_pos : (0 : ℝ) < stepLo := by unfold stepLo stepNum; norm_num
theorem stepHi_pos : (0 : ℝ) < stepHi := by unfold stepHi stepNum; norm_num

/-- Rational upper bound for the Boltzmann weight of the energy `d`. -/
def boltzUB (d : Int) : ℚ := if 0 ≤ d then (stepLo ^ d.toNat)⁻¹ else stepHi ^ (-d).toNat

/-- Rational lower bound for the Boltzmann weight of the energy `d`. -/
def boltzLB (d : Int) : ℚ := if 0 ≤ d then (stepHi ^ d.toNat)⁻¹ else stepLo ^ (-d).toNat

theorem boltz_neg_nat (k : Nat) : boltz (-(k : Int)) = boltz (-1) ^ k := by
  rw [← boltz_mul_nat]; congr 1; omega

theorem boltz_nat (k : Nat) : boltz k = (boltz (-1) ^ k)⁻¹ := by
  rw [← boltz_neg_nat]; exact eq_inv_of_mul_eq_one_left (by rw [← boltz_add]; simp)

/-- **Upper bound for Boltzmann weights**: `e^(-d/RT) ≤ boltzUB d`. -/
theorem boltz_le_UB (d : Int) : Real.exp (-(d : ℝ) / RT) ≤ (boltzUB d : ℝ) := by
  change boltz d ≤ _
  unfold boltzUB
  split
  · rename_i h
    obtain ⟨k, rfl⟩ := Int.eq_ofNat_of_zero_le h
    rw [boltz_nat]; push_cast
    simp only [Int.toNat_natCast]
    exact inv_anti₀ (pow_pos stepLo_pos _) (pow_le_pow_left₀ stepLo_pos.le stepLo_le _)
  · rename_i h
    obtain ⟨k, hk⟩ := Int.eq_ofNat_of_zero_le (show 0 ≤ -d by omega)
    obtain rfl : d = -(k : Int) := by omega
    rw [boltz_neg_nat]; push_cast
    simp only [neg_neg, Int.toNat_natCast]
    exact pow_le_pow_left₀ (boltz_nonneg _) le_stepHi _

/-- **Lower bound for Boltzmann weights**: `boltzLB d ≤ e^(-d/RT)`. -/
theorem boltz_ge_LB (d : Int) : (boltzLB d : ℝ) ≤ Real.exp (-(d : ℝ) / RT) := by
  change _ ≤ boltz d
  unfold boltzLB
  split
  · rename_i h
    obtain ⟨k, rfl⟩ := Int.eq_ofNat_of_zero_le h
    rw [boltz_nat]; push_cast
    simp only [Int.toNat_natCast]
    exact inv_anti₀ (pow_pos (boltz_pos _) _) (pow_le_pow_left₀ (boltz_nonneg _) le_stepHi _)
  · rename_i h
    obtain ⟨k, hk⟩ := Int.eq_ofNat_of_zero_le (show 0 ≤ -d by omega)
    obtain rfl : d = -(k : Int) := by omega
    rw [boltz_neg_nat]; push_cast
    simp only [neg_neg, Int.toNat_natCast]
    exact pow_le_pow_left₀ stepLo_pos.le stepLo_le _

/-! ## The set of all structures on `n` sites -/

/-- All secondary structures with `n` sites: the first site is unpaired, or it is paired and encloses `a` sites. -/
def listSS : Nat → List SS
  | 0 => [.nil]
  | n + 1 => (listSS n).map .dot ++
      (List.finRange n).flatMap fun (a : Fin n) => (listSS a).flatMap fun x => (listSS (n - 1 - a)).map (.arc x)
termination_by n => n
decreasing_by all_goals omega

theorem mem_listSS (S : SS) : ∀ n, S ∈ listSS n ↔ S.size = n := by
  induction S with
  | nil => intro n; cases n <;> simp [listSS, SS.size]
  | dot r ih => intro n; cases n <;> simp [listSS, SS.size, ih]
  | arc x r ihx ihr =>
    intro n
    cases n with
    | zero => simp [listSS, SS.size]
    | succ n =>
      simp only [listSS, List.mem_append, List.mem_map, reduceCtorEq, and_false, exists_false, false_or,
        List.mem_flatMap, List.mem_finRange, true_and, SS.arc.injEq, SS.size]
      constructor
      · rintro ⟨a, y, hy, z, hz, rfl, rfl⟩
        have := (ihx _).1 hy
        have := (ihr _).1 hz
        have := a.isLt
        omega
      · intro h
        exact ⟨⟨x.size, by omega⟩, x, (ihx _).2 rfl, r, (ihr _).2 (by simp only; omega), rfl, rfl⟩

theorem nodup_listSS (n : Nat) : (listSS n).Nodup := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    cases n with
    | zero => simp [listSS]
    | succ n =>
      simp only [listSS]
      refine List.Nodup.append ((ih n (by omega)).map fun a b h => SS.dot.inj h) ?_ ?_
      · rw [List.nodup_flatMap]
        refine ⟨fun a _ => ?_, (List.nodup_finRange n).pairwise_of_forall_ne fun a _ b _ hab => ?_⟩
        · rw [List.nodup_flatMap]
          refine ⟨fun x _ => (ih _ (by omega)).map fun a b h => (SS.arc.inj h).2,
            (ih a (by omega)).pairwise_of_forall_ne fun x _ y _ hxy => ?_⟩
          intro S h1 h2
          simp only [List.mem_map] at h1 h2
          obtain ⟨r, _, rfl⟩ := h1
          obtain ⟨r', _, h⟩ := h2
          exact hxy (SS.arc.inj h).1.symm
        · intro S h1 h2
          simp only [List.mem_flatMap, List.mem_map] at h1 h2
          obtain ⟨x, hx, r, _, rfl⟩ := h1
          obtain ⟨y, hy, r', _, h⟩ := h2
          have := (SS.arc.inj h).1
          subst this
          exact hab (Fin.ext (((mem_listSS _ _).1 hx).symm.trans ((mem_listSS _ _).1 hy)))
      · intro S h1 h2
        simp only [List.mem_map, List.mem_flatMap] at h1 h2
        obtain ⟨r, _, rfl⟩ := h1
        obtain ⟨_, _, _, _, _, _, h⟩ := h2
        simp at h

/-- The finite set of all secondary structures with `n` sites. -/
def structures (n : Nat) : Finset SS := ⟨listSS n, nodup_listSS n⟩

@[simp] theorem mem_structures {n : Nat} {S : SS} : S ∈ structures n ↔ S.size = n := mem_listSS S n

/-! ## Partition function, equilibrium probability, ensemble defect -/

namespace Loops
variable (L : Loops) (n : Nat)

/-- All structures compatible with the word. -/
def ensemble : Finset SS := (structures n).filter fun S => L.Compat n S

@[simp] theorem mem_ensemble {S : SS} : S ∈ L.ensemble n ↔ L.Compat n S := by
  simp only [ensemble, Finset.mem_filter, mem_structures, and_iff_right_iff_imp]
  exact fun h => h.1

/-- The partition function `Z = ∑ e^(-E(S)/RT)` over all compatible structures. -/
noncomputable def partition : ℝ := ∑ S ∈ L.ensemble n, Real.exp (-(L.energy S : ℝ) / RT)

/-- Equilibrium probability of the structure `T`. -/
noncomputable def prob (T : SS) : ℝ := Real.exp (-(L.energy T : ℝ) / RT) / L.partition n

/-- The partition function relative to `T`: every structure is weighted by its energy above `T`. -/
noncomputable def shifted (T : SS) : ℝ := ∑ S ∈ L.ensemble n, Real.exp (-((L.energy S - L.energy T : Int) : ℝ) / RT)

end Loops

/-- The partner of every site (`none` for unpaired sites); the first site has number `i`. -/
def partners : Nat → SS → List (Option Nat)
  | _, .nil => []
  | i, .dot r => none :: partners (i + 1) r
  | i, .arc x r => some (i + x.size + 1) :: (partners (i + 1) x ++ some i :: partners (i + x.size + 2) r)

/-- Number of sites among the first `n` whose state in `S` differs from the state in `T`: another partner, or paired
in one structure and unpaired in the other. -/
def wrongSites (n : Nat) (S T : SS) : Nat :=
  ((List.range n).filter fun i => (partners 0 S)[i]? ≠ (partners 0 T)[i]?).length

theorem wrongSites_self (n : Nat) (T : SS) : wrongSites n T T = 0 := by simp [wrongSites]

theorem wrongSites_le (n : Nat) (S T : SS) : wrongSites n S T ≤ n := by
  simpa [wrongSites] using List.length_filter_le (fun i => (partners 0 S)[i]? ≠ (partners 0 T)[i]?) (List.range n)

/-- The ensemble defect: the expected number of sites whose state differs from the state in `T`. -/
noncomputable def Loops.defect (L : Loops) (n : Nat) (T : SS) : ℝ :=
  ∑ S ∈ L.ensemble n, L.prob n S * wrongSites n S T

namespace Loops
variable {L : Loops} {n : Nat}

theorem partition_pos {T : SS} (hT : L.Compat n T) : 0 < L.partition n :=
  Finset.sum_pos (fun _ _ => Real.exp_pos _) ⟨T, (L.mem_ensemble n).2 hT⟩

theorem shifted_eq (T : SS) : L.shifted n T = L.partition n / boltz (L.energy T) := by
  unfold shifted partition
  rw [Finset.sum_div]
  exact Finset.sum_congr rfl fun S _ => boltz_sub _ _

/-- `P(T) = 1 / Z_shifted`. -/
theorem prob_eq (T : SS) : L.prob n T = 1 / L.shifted n T := by
  rw [shifted_eq, one_div_div]; rfl

theorem shifted_pos {T : SS} (hT : L.Compat n T) : 0 < L.shifted n T := by
  rw [shifted_eq]; exact div_pos (partition_pos hT) (boltz_pos _)

/-- An upper bound for the shifted partition function is a lower bound for the probability. -/
theorem prob_ge {T : SS} (hT : L.Compat n T) {Q : ℝ} (h : L.shifted n T ≤ Q) : 1 / Q ≤ L.prob n T := by
  rw [prob_eq]; exact one_div_le_one_div_of_le (shifted_pos hT) h

/-- A lower bound for the shifted partition function is an upper bound for the probability. -/
theorem prob_le {T : SS} {Q : ℝ} (hQ : 0 < Q) (h : Q ≤ L.shifted n T) : L.prob n T ≤ 1 / Q := by
  rw [prob_eq]; exact one_div_le_one_div_of_le hQ h

theorem prob_nonneg (S : SS) : 0 ≤ L.prob n S :=
  div_nonneg (Real.exp_pos _).le (Finset.sum_nonneg fun _ _ => (Real.exp_pos _).le)

theorem sum_prob {T : SS} (hT : L.Compat n T) : ∑ S ∈ L.ensemble n, L.prob n S = 1 := by
  unfold prob
  rw [← Finset.sum_div]
  exact div_self (partition_pos hT).ne'

/-- **Ensemble defect and probability**: the defect is at most `n (1 - P(T))`. -/
theorem defect_le {T : SS} (hT : L.Compat n T) : L.defect n T ≤ n * (1 - L.prob n T) := by
  have hm := (L.mem_ensemble n).2 hT
  have h1 := sum_prob hT
  rw [← Finset.add_sum_erase _ _ hm] at h1
  unfold defect
  rw [← Finset.add_sum_erase _ _ hm, wrongSites_self]
  have h2 : ∑ S ∈ (L.ensemble n).erase T, L.prob n S * wrongSites n S T ≤
      ∑ S ∈ (L.ensemble n).erase T, L.prob n S * n :=
    Finset.sum_le_sum fun S _ => mul_le_mul_of_nonneg_left (by exact_mod_cast wrongSites_le n S T) (prob_nonneg S)
  rw [← Finset.sum_mul] at h2
  have h3 : ∑ S ∈ (L.ensemble n).erase T, L.prob n S = 1 - L.prob n T := by linarith
  rw [h3] at h2
  simp only [Nat.cast_zero, mul_zero, zero_add]
  linarith

/-- **Every structure with more than half of the equilibrium mass is the unique optimum.**  The converse is false, see
`EnsembleSeparation.lean`. -/
theorem unique_of_prob {T : SS} (hT : L.Compat n T) (h : 1 / 2 < L.prob n T) : L.Unique n T 1 := by
  refine ⟨le_rfl, hT, fun S hS hne => ?_⟩
  have hZ := partition_pos hT
  have hm := (L.mem_ensemble n).2 hT
  have hm' : S ∈ (L.ensemble n).erase T := Finset.mem_erase.2 ⟨hne, (L.mem_ensemble n).2 hS⟩
  have h1 := sum_prob hT
  rw [← Finset.add_sum_erase _ _ hm, ← Finset.add_sum_erase _ _ hm'] at h1
  have h2 : 0 ≤ ∑ S ∈ ((L.ensemble n).erase T).erase S, L.prob n S := Finset.sum_nonneg fun S _ => prob_nonneg S
  have h3 : L.prob n S < L.prob n T := by linarith
  have h4 : boltz (L.energy S) < boltz (L.energy T) := (div_lt_div_iff_of_pos_right hZ).1 h3
  have := boltz_lt_iff.1 h4
  omega

end Loops

/-! ## The Full Turner 2004 ensemble of a word -/

/-- Partition function of the word `w` at 37 °C. -/
noncomputable abbrev Z (w : List Base) : ℝ := (full w).partition w.length

/-- Equilibrium probability of `T` for the word `w` at 37 °C. -/
noncomputable abbrev P (T : SS) (w : List Base) : ℝ := (full w).prob w.length T

/-- Ensemble defect of `w` with respect to the target `T` at 37 °C: expected number of wrong sites. -/
noncomputable abbrev ED (T : SS) (w : List Base) : ℝ := (full w).defect w.length T

end FullTurner
