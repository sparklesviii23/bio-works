/-
McCaskill's algorithm in Lean is exact.

* `mccaskill_Z_exact`: the cubic program over the real numbers with the weights `e^(-E/RT)` returns the partition function,
  the sum of `e^(-E(S)/RT)` over all secondary structures `S` of the word (Full Turner 2004, `-d2`, 37 °C).
* `density_exact`, `density_count`: the same program, executed with lists of integers, returns the number of structures
  for every energy; `Z_density` is the partition function as a finite sum of these exact numbers.
* `mccaskill_bounds`: the same program, executed with 64-bit intervals, returns rigorous bounds for the partition function.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Zuker
import Tier1.Boltz
import Mathlib.Algebra.MonoidAlgebra.Basic
import Mathlib.Algebra.Order.Field.Power
namespace Tier1
open Turner (Base SS site)
open FullTurner Finset

/-! ## Real weights -/

theorem hom_boltz : Hom boltz := ⟨boltz_zero, boltz_add⟩

/-- **McCaskill's algorithm** with exact real Boltzmann weights. -/
noncomputable def mccaskillZ (w : List Base) : ℝ := (total (Ops.ofR ℝ) (turnerW boltz true w) w.length w.length).val

/-- **McCaskill's algorithm is exact**: it returns the sum of the Boltzmann weights of all secondary structures. -/
theorem mccaskill_Z_exact (w : List Base) :
    mccaskillZ w = ∑ S ∈ (full w).ensemble w.length, Real.exp (-(energy w S : ℝ) / RT) := by
  have := turner_exact (Ops.of_repr ℝ) hom_boltz (g := boltz) (fun _ => rfl) true w w.length
  rw [ensembleB_eq le_rfl] at this
  exact this

theorem mccaskill_Z (w : List Base) : mccaskillZ w = Z w := mccaskill_Z_exact w

/-- The running time is cubic, for all interior loops. -/
theorem mccaskill_steps (w : List Base) :
    (total (Ops.ofR ℝ) (turnerW boltz true w) w.length w.length).steps ≤ 240 * (w.length + 1) ^ 3 := total_steps le_rfl

/-! ## Density of states -/

section Density
variable {R : Type} [CommSemiring R] {h : Int → R}

/-- The value of a density of states for the weights `h`. -/
def Dos.ev (h : Int → R) (p : Dos) : R := (p.map fun x => (x.2 : R) * h x.1).sum

theorem Dos.ev_merge : ∀ (f : Nat) (p q : Dos), Dos.ev h (Dos.merge f p q) = Dos.ev h p + Dos.ev h q
  | 0, p, q => by simp [Dos.merge, Dos.ev]
  | f + 1, [], q => by simp [Dos.merge, Dos.ev]
  | f + 1, x :: p, [] => by simp [Dos.merge, Dos.ev]
  | f + 1, (a, c) :: p, (b, d) :: q => by
    have e1 := Dos.ev_merge f p ((b, d) :: q)
    have e2 := Dos.ev_merge f ((a, c) :: p) q
    have e3 := Dos.ev_merge f p q
    unfold Dos.merge
    split
    · simp only [Dos.ev, List.map_cons, List.sum_cons] at e1 ⊢; rw [e1]; ring
    · split
      · simp only [Dos.ev, List.map_cons, List.sum_cons] at e2 ⊢; rw [e2]; ring
      · obtain rfl : a = b := by omega
        simp only [Dos.ev, List.map_cons, List.sum_cons] at e3 ⊢; rw [e3]; push_cast; ring

theorem Dos.ev_scale (hh : Hom h) (a : Int) (c : Nat) (q : Dos) : Dos.ev h (Dos.scale a c q) = c * h a * Dos.ev h q := by
  unfold Dos.ev Dos.scale
  rw [List.map_map, ← List.sum_map_mul_left]
  congr 1
  refine List.map_congr_left fun x _ => ?_
  simp only [Function.comp, hh.add]; push_cast; ring

theorem Dos.ev_mul (hh : Hom h) (q : Dos) : ∀ p : Dos, Dos.ev h (Dos.mul p q) = Dos.ev h p * Dos.ev h q
  | [] => by simp [Dos.mul, Dos.ev]
  | (a, c) :: p => by
    rw [Dos.mul, Dos.add, Dos.ev_merge, Dos.ev_scale hh, Dos.ev_mul hh q p]
    simp only [Dos.ev, List.map_cons, List.sum_cons]; ring

theorem Dos.repr (hh : Hom h) : Repr Dos.ops (fun p x => Dos.ev h p = x) :=
  ⟨by simp [Dos.ops, Dos.ev], by simp [Dos.ops, Dos.ev, hh.zero],
    fun h1 h2 => by rw [← h1, ← h2]; exact Dos.ev_merge _ _ _,
    fun h1 h2 => by rw [← h1, ← h2]; exact Dos.ev_mul hh _ _⟩

/-- **The density of states is exact for all weights.** -/
theorem density_exact (hh : Hom h) (w : List Base) :
    Dos.ev h (densityOfStates w) = ∑ S ∈ (full w).ensemble w.length, h (energy w S) := by
  have := turner_exact (Dos.repr hh) hh (g := fun e => [(e, 1)]) (fun e => by simp [Dos.ev]) true w w.length
  rw [ensembleB_eq le_rfl] at this
  exact this

end Density

/-- **Partition function from exact integers.** -/
theorem Z_density (w : List Base) : Z w = ((densityOfStates w).map fun x => (x.2 : ℝ) * Real.exp (-(x.1 : ℝ) / RT)).sum :=
  (density_exact hom_boltz w).symm

/-- **The entries of the density of states count structures**: the numbers listed for the energy `e` add up to the number of
secondary structures with free energy `e`. -/
theorem density_count (w : List Base) (e : Int) : (((densityOfStates w).filter fun x => x.1 = e).map Prod.snd).sum =
    (((full w).ensemble w.length).filter fun S => energy w S = e).card := by
  let h : Int → AddMonoidAlgebra ℕ ℤ := fun e => AddMonoidAlgebra.single e 1
  have hh : Hom h := ⟨rfl, fun a b => by simp [h, AddMonoidAlgebra.single_mul_single]⟩
  have key := congrArg (fun x : AddMonoidAlgebra ℕ ℤ => x.coeff e) (density_exact hh w)
  have hc : ∀ (c : ℕ) (a : ℤ), ((c : AddMonoidAlgebra ℕ ℤ) * h a).coeff e = if a = e then c else 0 := by
    intro c a
    have : ((c : AddMonoidAlgebra ℕ ℤ) * h a).coeff = c • (h a).coeff := by
      rw [← nsmul_eq_mul]; exact map_nsmul AddMonoidAlgebra.coeffAddEquiv c (h a)
    rw [this]
    simp [h, Finsupp.single_apply]
  have h1 : ∀ p : Dos, (Dos.ev h p).coeff e = ((p.filter fun x => x.1 = e).map Prod.snd).sum := by
    intro p
    induction p with
    | nil => simp [Dos.ev]
    | cons x p ih =>
      have e1 : Dos.ev h (x :: p) = (x.2 : AddMonoidAlgebra ℕ ℤ) * h x.1 + Dos.ev h p := by simp [Dos.ev]
      rw [e1, AddMonoidAlgebra.coeff_add, Finsupp.add_apply, hc, ih, List.filter_cons]
      by_cases hx : x.1 = e <;> simp [hx]
  simp only [h1] at key
  rw [key, AddMonoidAlgebra.coeff_sum, Finsupp.finsetSum_apply, Finset.card_filter]
  refine Finset.sum_congr rfl fun S _ => ?_
  simp [h, Finsupp.single_apply]

/-! ## Intervals -/

/-- The real number of a floating-point number. -/
noncomputable def Fl.val (x : Fl) : ℝ := x.m * (2 : ℝ) ^ x.e

theorem Fl.val_nonneg (x : Fl) : 0 ≤ x.val := by unfold Fl.val; positivity

private theorem two_shift (e : Int) (k : Nat) : (2 : ℝ) ^ (e + k) = 2 ^ k * 2 ^ e := by
  rw [zpow_add₀ (by norm_num), zpow_natCast, mul_comm]

theorem Fl.val_down (x : Fl) : x.down.val ≤ x.val := by
  unfold Fl.val Fl.down
  simp only
  rw [two_shift, ← mul_assoc]
  refine mul_le_mul_of_nonneg_right ?_ (by positivity)
  exact_mod_cast Nat.div_mul_le_self x.m (2 ^ x.cut)

theorem Fl.val_up (x : Fl) : x.val ≤ x.up.val := by
  unfold Fl.up
  split
  · exact le_rfl
  · unfold Fl.val
    simp only
    rw [two_shift, ← mul_assoc]
    refine mul_le_mul_of_nonneg_right ?_ (by positivity)
    have : x.m ≤ (x.m / 2 ^ x.cut + 1) * 2 ^ x.cut := (Nat.lt_div_mul_add (Nat.two_pow_pos _)).le.trans_eq (by ring)
    exact_mod_cast this

theorem Fl.val_add (x y : Fl) : (x.add y).val = x.val + y.val := by
  have key : ∀ (a e : Int) (m : Nat), e ≤ a → ((m * 2 ^ (a - e).toNat : ℕ) : ℝ) * (2 : ℝ) ^ e = m * (2 : ℝ) ^ a := by
    intro a e m h
    obtain ⟨k, hk⟩ := Int.eq_ofNat_of_zero_le (sub_nonneg.2 h)
    rw [hk, Int.toNat_natCast, show a = e + (k : Int) by omega, two_shift]; push_cast; ring
  unfold Fl.add Fl.val
  simp only
  rw [Nat.cast_add, add_mul, key _ _ _ (min_le_left _ _), key _ _ _ (min_le_right _ _)]

theorem Fl.val_mul (x y : Fl) : (x.mul y).val = x.val * y.val := by
  unfold Fl.mul Fl.val
  simp only
  rw [zpow_add₀ (by norm_num)]; push_cast; ring

/-- The interval contains the number. -/
def Ival.Has (p : Ival) (x : ℝ) : Prop := p.lo.val ≤ x ∧ x ≤ p.hi.val

theorem Ival.Has.nonneg {p : Ival} {x : ℝ} (h : p.Has x) : 0 ≤ x := p.lo.val_nonneg.trans h.1

theorem Ival.has_zero : Ival.zero.Has 0 := by simp [Ival.Has, Ival.zero, Fl.val]
theorem Ival.has_one : Ival.one.Has 1 := by simp [Ival.Has, Ival.one, Fl.val]

theorem Ival.has_add {p q : Ival} {x y : ℝ} (h1 : p.Has x) (h2 : q.Has y) : (p.add q).Has (x + y) := by
  have hz : ∀ {p : Ival} {x : ℝ}, p.Has x → p.hi.m = 0 → x = 0 := by
    intro p x h h0
    have := h.2
    rw [Fl.val, h0] at this
    exact le_antisymm (by simpa using this) h.nonneg
  unfold Ival.add
  split
  · rename_i h; rw [hz h1 h, zero_add]; exact h2
  · split
    · rename_i h; rw [hz h2 h, add_zero]; exact h1
    · refine ⟨(Fl.val_down _).trans ?_, le_trans ?_ (Fl.val_up _)⟩
      · rw [Fl.val_add]; exact add_le_add h1.1 h2.1
      · rw [Fl.val_add]; exact add_le_add h1.2 h2.2

theorem Ival.has_mul {p q : Ival} {x y : ℝ} (h1 : p.Has x) (h2 : q.Has y) : (p.mul q).Has (x * y) := by
  refine ⟨(Fl.val_down _).trans ?_, le_trans ?_ (Fl.val_up _)⟩
  · rw [Fl.val_mul]; exact mul_le_mul h1.1 h2.1 (Fl.val_nonneg _) h1.nonneg
  · rw [Fl.val_mul]; exact mul_le_mul h1.2 h2.2 h2.nonneg (Fl.val_nonneg _)

theorem Ival.repr : Repr Ival.ops Ival.Has := ⟨Ival.has_zero, Ival.has_one, Ival.has_add, Ival.has_mul⟩

theorem Ival.has_pow {b : Ival} {x : ℝ} (hb : b.Has x) : ∀ f k, k < 2 ^ f → (b.pow f k).Has (x ^ k)
  | 0, k, h => by
    obtain rfl : k = 0 := by simpa using h
    simpa [Ival.pow] using Ival.has_one
  | f + 1, k, h => by
    unfold Ival.pow
    split
    · rename_i h0; subst h0; simpa using Ival.has_one
    · have ih := Ival.has_pow hb f (k / 2) (by rw [pow_succ] at h; omega)
      have h2 := Ival.has_mul ih ih
      rw [← pow_add] at h2
      simp only
      split
      · rename_i h1
        have := Ival.has_mul h2 hb
        rwa [← pow_succ, show k / 2 + k / 2 + 1 = k by omega] at this
      · rwa [show k / 2 + k / 2 = k by omega] at h2

theorem Ival.has_stepNeg : Ival.stepNeg.Has (FullTurner.boltz (-1)) := by
  constructor
  · refine le_trans (le_of_eq ?_) stepLo_le
    simp [Ival.stepNeg, Fl.val, stepLo, stepNum, div_eq_mul_inv]
  · refine le_trans le_stepHi (le_of_eq ?_)
    simp only [Ival.stepNeg, Fl.val, stepHi, stepNum, div_eq_mul_inv]
    push_cast
    rw [zpow_neg]; norm_num

theorem Ival.has_stepPos : Ival.stepPos.Has (FullTurner.boltz 1) := by
  have e : FullTurner.boltz 1 = (FullTurner.boltz (-1))⁻¹ := by simpa using boltz_nat 1
  have h := Ival.has_stepNeg
  have hp := boltz_pos (-1)
  have v1 : Ival.stepNeg.lo.val = 1288386400712620341909075216461 / 2 ^ 100 := by
    simp [Ival.stepNeg, Fl.val, div_eq_mul_inv]
  have v2 : Ival.stepNeg.hi.val = 1288386400712620341909075216462 / 2 ^ 100 := by
    simp [Ival.stepNeg, Fl.val, div_eq_mul_inv]
  rw [e]
  constructor
  · refine le_trans ?_ (inv_anti₀ hp h.2)
    rw [v2]
    simp only [Ival.stepPos, Fl.val]
    norm_num
  · refine le_trans (inv_anti₀ (by rw [v1]; norm_num) h.1) ?_
    rw [v1]
    simp only [Ival.stepPos, Fl.val]
    norm_num

theorem Ival.has_boltz (e : Int) : (Ival.boltz e).Has (FullTurner.boltz e) := by
  unfold Ival.boltz
  split
  · rename_i h
    obtain ⟨k, rfl⟩ := Int.eq_ofNat_of_zero_le h
    have := Ival.has_pow Ival.has_stepPos (Nat.log2 k + 1) k Nat.lt_log2_self
    rw [Int.toNat_natCast]
    rwa [← boltz_mul_nat, one_mul] at this
  · rename_i h
    obtain ⟨k, hk⟩ := Int.eq_ofNat_of_zero_le (show 0 ≤ -e by omega)
    obtain rfl : e = -(k : Int) := by omega
    have := Ival.has_pow Ival.has_stepNeg (Nat.log2 k + 1) k Nat.lt_log2_self
    rw [neg_neg, Int.toNat_natCast]
    rwa [← boltz_neg_nat] at this

theorem Ival.has_boltzT (e : Int) : (Ival.boltzT Ival.table e).Has (FullTurner.boltz e) := by
  unfold Ival.boltzT
  split
  · rename_i h
    have hk : (e + 2048).toNat < 4096 := by omega
    have : Ival.table.getD (e + 2048).toNat Ival.zero = Ival.boltz e := by
      unfold Ival.table
      rw [Array.getD_eq_getD_getElem?, Array.getElem?_map, Array.getElem?_range]
      simp only [hk, ite_true, Option.map_some, Option.getD_some]
      congr 1; rw [Int.ofNat_eq_natCast]; omega
    rw [this]; exact Ival.has_boltz e
  · exact Ival.has_boltz e

/-- Bounds for both dangle conventions and every bound on interior loops. -/
theorem mccaskillI_has (d2 : Bool) (B : Nat) (w : List Base) : (mccaskillI d2 B w).Has
    (∑ S ∈ ensembleB (loopsOf d2 w) w.length B, boltz ((loopsOf d2 w).energy S)) :=
  turner_exact Ival.repr hom_boltz Ival.has_boltzT d2 w B

/-- **Rigorous bounds for the partition function**, computed in cubic time. -/
theorem mccaskill_bounds (w : List Base) :
    (mccaskillI true w.length w).lo.val ≤ Z w ∧ Z w ≤ (mccaskillI true w.length w).hi.val := by
  have := mccaskillI_has true w.length w
  rw [ensembleB_eq le_rfl] at this
  exact this

end Tier1
