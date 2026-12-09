/-
Decidable checks for the dimer tables, and strand concentrations.

* `dvalid_of_checks`: the inequalities of `DValid` from evaluations, in several parts.
* `antidimer_of_checks`: a lower bound for all structures of two copies of `w` with a pair between the strands.
* `dilution c`: the free energy that a dimer loses at the strand concentration `c` (mol/l) relative to the standard concentration, `RT ln (1 / c)`.  With the law of mass action
  `[dimer] / [monomer]² = e^(-(E_dimer - 2 E_monomer) / RT)` a dimer structure is rarer than the monomer structure at the monomer concentration `c` exactly if
  `E_dimer + dilution c > 2 E_monomer` (`ratio_lt_one`).
Author: Pomirleanu Vlad-Andrei
-/
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Frontiers.Dimer
import Frontiers.Parts
import FullTurner.McCaskillCheck
namespace Frontiers
open FullTurner
open Turner (Base SS site legalGU allFrom allFrom_spec)

/-! ## Large interior loops

The logarithmic extension beyond 30 sites is expensive for the kernel.  In the checks a constant lower bound replaces the energy of these loops. -/

/-- Every interior loop with more than 30 unpaired sites costs at least 170. -/
theorem interior_large {f : Nat → Base} {i j k l : Nat} (h : 30 < (k - (i + 1)) + (j - (l + 1))) (h1 : legalGU (f i) (f j) = true) (h2 : legalGU (f k) (f l) = true) :
    170 ≤ interiorE f i j k l := by
  have h2' : legalGU (f l) (f k) = true := by revert h2; cases f k <;> cases f l <;> decide
  have mm : ∀ m ∈ [Params.mismatchI, Params.mismatch1nI], ∀ x y u v : Base, legalGU x y = true → -100 ≤ mismatch m (ptype x y) u v := by
    intro m hm x y u v hl
    have key : ∀ m ∈ [Params.mismatchI, Params.mismatch1nI], allPair (fun x y => allB fun u => allB fun v => decide (-100 ≤ mismatch m (ptype x y) u v)) = true := by decide +kernel
    exact of_decide_eq_true (allB_spec (allB_spec (allPair_spec (key m hm) hl) u) v)
  have big : ∀ {l : Nat}, 30 < l → 370 ≤ initiation Params.internal l ∧ 610 ≤ initiation Params.bulge l := by
    intro l hl
    have e1 : Params.internal.getD 30 0 = 370 := by decide
    have e2 : Params.bulge.getD 30 0 = 610 := by decide
    have h0 := logExt_nonneg l
    unfold initiation
    rw [ite_eq_right (by omega), ite_eq_right (by omega), e1, e2]; omega
  have hmix : ∀ m ∈ [Params.mismatchI, Params.mismatch1nI], ∀ (a b : Nat) (x y x' y' : Base), 30 < a + b →
      170 ≤ mixed m a b (ptype (f i) (f j)) (ptype (f l) (f k)) x y x' y' := by
    intro m hm a b x y x' y' hab
    have a1 := mm m hm _ _ x y h1
    have a2 := mm m hm _ _ x' y' h2'
    have a3 := (big hab).1
    have a4 : 0 ≤ min Params.ninioMax (Int.ofNat ((a - b) + (b - a)) * Params.ninio) := by
      have e1 : Params.ninioMax = 300 := rfl
      have e2 : Params.ninio = 60 := rfl
      rw [e1, e2]; have := Int.natCast_nonneg ((a - b) + (b - a)); simp only [Int.ofNat_eq_natCast]; omega
    unfold mixed; omega
  have t1 := terminal_nonneg (ptype (f i) (f j))
  have t2 := terminal_nonneg (ptype (f l) (f k))
  unfold interiorE
  generalize k - (i + 1) = a at *
  generalize j - (l + 1) = b at *
  match a, b, h with
  | 0, b + 31, h => have := (big (l := b + 31) (by omega)).2; change 170 ≤ initiation Params.bulge (b + 31) + terminal _ + terminal _; omega
  | a + 31, 0, h => have := (big (l := a + 31) (by omega)).2; change 170 ≤ initiation Params.bulge (a + 31) + terminal _ + terminal _; omega
  | 1, b + 30, h => exact hmix Params.mismatch1nI (by simp) 1 (b + 30) _ _ _ _ (by omega)
  | a + 30, 1, h => exact hmix Params.mismatch1nI (by simp) (a + 30) 1 _ _ _ _ (by omega)
  | 2, b + 29, h => exact hmix Params.mismatchI (by simp) 2 (b + 29) _ _ _ _ (by omega)
  | a + 29, 2, h => exact hmix Params.mismatchI (by simp) (a + 29) 2 _ _ _ _ (by omega)
  | 3, b + 28, h => exact hmix Params.mismatchI (by simp) 3 (b + 28) _ _ _ _ (by omega)
  | a + 4, 3, h => exact hmix Params.mismatchI (by simp) (a + 4) 3 _ _ _ _ (by omega)
  | a + 4, b + 4, h => exact hmix Params.mismatchI (by simp) (a + 4) (b + 4) _ _ _ _ (by omega)

/-- The energy of an interior loop, or the bound 170 for a large one. -/
def interiorLow (f : Nat → Base) (i j k l : Nat) : Int :=
  bif Nat.ble ((k - (i + 1)) + (j - (l + 1))) 30 then interiorE f i j k l else 170

theorem interiorLow_le {f : Nat → Base} {i j k l : Nat} (h1 : legalGU (f i) (f j) = true) (h2 : legalGU (f k) (f l) = true) : interiorLow f i j k l ≤ interiorE f i j k l := by
  unfold interiorLow
  cases h : Nat.ble ((k - (i + 1)) + (j - (l + 1))) 30 with
  | true => exact le_rfl
  | false => exact interior_large (by by_contra hc; have := Nat.ble_eq_true_of_le (Nat.le_of_not_lt hc); rw [this] at h; simp at h) h1 h2

section
variable (w : List Base) (g f : Nat → Base) (n : Nat) (d : DCert)

/-- Exterior structures on intervals of one strand. -/
def extRows : Bool :=
  allFrom (fun e => decide (d.X e e ≤ 0) && allFrom (fun i => decide (d.X i e ≤ d.X (i + 1) e) &&
    allFrom (fun k => !(full w).pair i k || decide (d.X i e ≤ (full w).ext i k + d.c.V i k + d.X (k + 1) e)) (e - (i + 1)) (i + 1)) e 0) (n + 1) 0

/-- The pairs between the strands whose site on the first strand is `a, …, a + m - 1`.  `g` and `f` are the letters of the strand and of the chain. -/
def crossPairs (a m : Nat) : Bool :=
  allFrom (fun i => allFrom (fun j => !legalGU (g i) (g j) ||
    (decide (d.D i j ≤ endIn f n i (n + j) + d.c.W (i + 1) + d.X 0 j) &&
     decide (d.D i j ≤ (nicked f n).mlClose i (n + j) + d.Q 1 (i + 1) j) &&
     decide (d.B i ≤ endOut f n i (n + j) + d.D i j + d.c.W (j + 1)) &&
     allFrom (fun k => allFrom (fun l => !legalGU (g k) (g l) || decide (d.D i j ≤ interiorLow f i (n + j) k (n + l) + d.D k l)) j 0)
       (n - (i + 1)) (i + 1))) n 0) m a

/-- The exterior loop. -/
def crossOuter : Bool :=
  allFrom (fun i => decide (d.B i ≤ d.B (i + 1)) &&
    allFrom (fun k => !(full w).pair i k || decide (d.B i ≤ (full w).ext i k + d.c.V i k + d.B (k + 1))) (n - (i + 1)) (i + 1)) n 0

/-- Multiloops between the strands, from the sites `a, …, a + m - 1` on. -/
def crossLoops (a m : Nat) : Bool :=
  allFrom (fun i => allFrom (fun e => allFrom (fun m =>
    decide (d.Q m i e ≤ Params.mlUnpaired + d.Q m (i + 1) e) &&
    allFrom (fun k => !(full w).pair i k || decide (d.Q m i e ≤ (nicked f n).mlBranch i k + d.c.V i k + d.Q (m - 1) (k + 1) e)) (n - (i + 1)) (i + 1) &&
    allFrom (fun l => !legalGU (g i) (g l) || decide (d.Q m i e ≤ (nicked f n).mlBranch i (n + l) + d.D i l + d.c.R m (l + 1) e)) e 0) 2 0) n 0) m a
end

theorem cross_append {g f : Nat → Base} {n : Nat} {d : DCert} {a m b m' : Nat} (h1 : crossPairs g f n d a m = true) (hb : b = a + m)
    (h2 : crossPairs g f n d b m' = true) : crossPairs g f n d a (m + m') = true := allFrom_append h1 hb h2

theorem loops_append {w : List Base} {g f : Nat → Base} {n : Nat} {d : DCert} {a m b m' : Nat} (h1 : crossLoops w g f n d a m = true) (hb : b = a + m)
    (h2 : crossLoops w g f n d b m' = true) : crossLoops w g f n d a (m + m') = true := allFrom_append h1 hb h2

theorem dvalid_of_checks {w : List Base} {g f : Nat → Base} {d : DCert} (hg : g = site w) (hf : f = chain w) (h0 : validCheck (full w) w.length d.c = true) (h1 : extRows w w.length d = true)
    (h2 : crossPairs g f w.length d 0 w.length = true) (hB : crossOuter w w.length d = true) (hQ : crossLoops w g f w.length d 1 (w.length - 1) = true) : DValid w d := by
  subst hg hf
  have px : ∀ {p : Bool} {a b : Int}, p = true → (!p || decide (a ≤ b)) = true → a ≤ b := fun hp h => by rw [hp] at h; simpa using h
  have pc : ∀ i j, i < w.length → j < w.length → legalGU (site w i) (site w j) = true → _ := fun i j hi hj hl => by
    have h := allFrom_spec (allFrom_spec h2 i (by omega) (by omega)) j (by omega) (by omega)
    simp only [hl, Bool.not_true, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq] at h
    exact h
  have qc : ∀ m i e, m ≤ 1 → 1 ≤ i → i < w.length → e < w.length → _ := fun m i e hm h1 hi he => by
    have h := allFrom_spec (allFrom_spec (allFrom_spec hQ i (by omega) (by omega)) e (by omega) (by omega)) m (by omega) (by omega)
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h
    exact h
  refine ⟨valid_of_check h0, fun e he => ?_, fun i j hi hj hl => (pc i j hi hj hl).1.1.1, fun i j k l hik hk hlj hj hl hl' => ?_, fun i j hi hj hl => (pc i j hi hj hl).1.1.2,
    fun m i e hm h1 hi he => (qc m i e hm h1 hi he).1.1, fun m i k e hm h1 hik hk he hp => ?_, fun m i l e hm h1 hi hl he hp => ?_, fun i hi => ?_, fun i k hik hk hp => ?_,
    fun i l hi hl hp => (pc i l hi hl hp).1.2⟩
  · have h := allFrom_spec h1 e (by omega) (by omega)
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h
    refine ⟨h.1, fun m i _ hi => ?_, fun m i k _ hik hk hp => ?_⟩
    · have h' := allFrom_spec h.2 i (by omega) (by omega)
      simp only [Bool.and_eq_true, decide_eq_true_eq] at h'
      simp only [Loops.extCtx]; omega
    · have h' := allFrom_spec h.2 i (by omega) (by omega)
      simp only [Bool.and_eq_true, decide_eq_true_eq] at h'
      exact px hp (allFrom_spec h'.2 k (by omega) (by omega))
  · refine (px hl' (allFrom_spec (allFrom_spec (pc i j (by omega) hj hl).2 k (by omega) (by omega)) l (by omega) (by omega))).trans (Int.add_le_add_right (interiorLow_le ?_ ?_) _)
    · rw [chain_left (by omega), chain_right]; exact hl
    · rw [chain_left hk, chain_right]; exact hl'
  · exact px hp (allFrom_spec (qc m i e hm h1 (by omega) he).1.2 k (by omega) (by omega))
  · exact px hp (allFrom_spec (qc m i e hm h1 hi he).2 l (by omega) (by omega))
  · have h := allFrom_spec hB i (by omega) (by omega)
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h
    exact h.1
  · have h := allFrom_spec hB i (by omega) (by omega)
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h
    exact px hp (allFrom_spec h.2 k (by omega) (by omega))

/-- All structures with a pair between the strands cost at least `2 E(T) + gap` (dcal/mol, standard concentration 1 mol/l). -/
def DimerGap (w : List Base) (T : SS) (gap : Int) : Prop := ∀ S, Intermolecular w S → 2 * energy w T + gap ≤ dimerEnergy w S

theorem gap_of_checks {w : List Base} {c c' : Nat} {d : DCert} {T : SS} {gap : Int} (hc : encode w = c) (hc' : encode (w ++ w) = c')
    (h0 : validCheck (full w) w.length d.c = true) (h1 : extRows w w.length d = true) (h2 : crossPairs (unpack c) (unpack c') w.length d 0 w.length = true)
    (h3 : crossOuter w w.length d = true) (h4 : crossLoops w (unpack c) (unpack c') w.length d 1 (w.length - 1) = true)
    (h5 : 2 * energy w T + gap ≤ duplexInit + d.B 0) : DimerGap w T gap :=
  fun _ hS => h5.trans (dimer_bound (dvalid_of_checks (by rw [← hc, unpack_encode]) (by rw [← hc', unpack_encode]; rfl) h0 h1 h2 h3 h4) hS)

/-! ## Probabilities in parts -/

/-- The pairs with 5' sites `a, …, a + m - 1` in the check of a partition function. -/
def upperPairs (L : Loops) (n : Nat) (c : NCert) (a m : Nat) : Bool :=
  allFrom (fun i => allFrom (fun j => !L.pair i j || Nat.ble (pairSum wUB L c i j) (c.V i j * unit)) (n - (i + 1)) (i + 1)) m a

/-- All other conditions. -/
def upperRows (L : Loops) (n : Nat) (c : NCert) : Bool :=
  allFrom (fun e => Nat.ble unit (c.R 0 e e) && allFrom (fun i => allFrom (fun m =>
    Nat.ble (rowSum wUB L c.V L.mlCtx (fun m i => c.R m i e) e m i) (c.R m i e * (unit * unit))) 3 0) e 0) (n + 1) 0 &&
  (Nat.ble unit (c.W n) && allFrom (fun i => Nat.ble (rowSum wUB L c.V L.extCtx (fun _ i => c.W i) n 0 i) (c.W i * (unit * unit))) n 0)

theorem upper_append {L : Loops} {n : Nat} {c : NCert} {a m b m' : Nat} (h1 : upperPairs L n c a m = true) (hb : b = a + m) (h2 : upperPairs L n c b m' = true) :
    upperPairs L n c a (m + m') = true := allFrom_append h1 hb h2

theorem prob_of_parts {L : Loops} {n : Nat} {T : SS} {p q : Nat} {c : NCert} (h0 : (decide (L.Compat n T) && probGE (L.energy T) (c.W 0) p q) = true)
    (h1 : upperPairs L n c 0 n = true) (h2 : upperRows L n c = true) : (p : ℝ) / q ≤ L.prob n T := by
  have h : probCheck L n T p q c = true := by
    have e : upperCheck L n c = (upperPairs L n c 0 n && upperRows L n c) := rfl
    unfold probCheck
    rw [e, h0, h1, h2]; rfl
  exact (prob_ge_of_check h).2.1

/-! ## Packed tables -/

/-- The tables of the dimer from packed rows (16 bits per entry, offset 32768). -/
def dpacked (c : Cert) (X D Q0 Q1 : List Nat) (B : Nat) : DCert where
  c := c
  X := cell X
  D := cell D
  Q m := match m with
    | 0 => cell Q0
    | _ => cell Q1
  B i := Int.ofNat (B >>> (16 * i) % 65536) - 32768

/-! ## Strand concentration -/

/-- Free energy (dcal/mol) that a dimer loses at the strand concentration `c` in mol/l, relative to 1 mol/l. -/
noncomputable def dilution (c : ℝ) : ℝ := RT * Real.log (1 / c)

/-- `[S] / [T]` for a dimer structure `S` and the monomer structure `T` in equilibrium, when `T` has the concentration `c`. -/
noncomputable def dimerRatio (w : List Base) (T S : SS) (c : ℝ) : ℝ := c * Real.exp (-((dimerEnergy w S : ℝ) - 2 * (energy w T : ℝ)) / RT)

theorem ratio_eq {w : List Base} {T S : SS} {c : ℝ} (hc : 0 < c) :
    dimerRatio w T S c = Real.exp (-((dimerEnergy w S : ℝ) + dilution c - 2 * (energy w T : ℝ)) / RT) := by
  unfold dimerRatio dilution
  have h : c = Real.exp (-(Real.log (1 / c))) := by rw [one_div, Real.log_inv, neg_neg, Real.exp_log hc]
  conv_lhs => rw [h]
  rw [← Real.exp_add]
  congr 1
  field_simp [RT_pos.ne']
  ring

/-- The dimer structure is rarer than the monomer structure exactly if its energy at this concentration is above `2 E(T)`. -/
theorem ratio_lt_one {w : List Base} {T S : SS} {c : ℝ} (hc : 0 < c) :
    dimerRatio w T S c < 1 ↔ 2 * (energy w T : ℝ) < (dimerEnergy w S : ℝ) + dilution c := by
  rw [ratio_eq hc, Real.exp_lt_one_iff, div_neg_iff]
  constructor
  · rintro (⟨_, h⟩ | ⟨h, _⟩)
    · exact absurd h (not_lt.2 RT_pos.le)
    · linarith
  · intro h; exact Or.inr ⟨by linarith, RT_pos⟩

/-- `c ≤ e^(-d / RT)` gives a dilution energy of at least `d`. -/
theorem dilution_ge {c : ℝ} {d : Int} (hc : 0 < c) (h : c ≤ boltz d) : (d : ℝ) ≤ dilution c := by
  unfold dilution
  have h1 : Real.log c ≤ -(d : ℝ) / RT := by
    have := Real.log_le_log hc h
    unfold boltz at this
    rwa [Real.log_exp] at this
  rw [one_div, Real.log_inv]
  have h2 := mul_le_mul_of_nonneg_left h1 RT_pos.le
  rw [mul_div_cancel₀ _ RT_pos.ne'] at h2
  linarith

theorem dilution_le {c : ℝ} {d : Int} (h : boltz d ≤ c) : dilution c ≤ (d : ℝ) := by
  unfold dilution
  have h1 : -(d : ℝ) / RT ≤ Real.log c := by
    have := Real.log_le_log (boltz_pos d) h
    unfold boltz at this
    rwa [Real.log_exp] at this
  rw [one_div, Real.log_inv]
  have h2 := mul_le_mul_of_nonneg_left h1 RT_pos.le
  rw [mul_div_cancel₀ _ RT_pos.ne'] at h2
  linarith

end Frontiers
