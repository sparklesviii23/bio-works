/-
Integer certificates for equilibrium probabilities over all structures with complex pseudoknots.

The tables (`KNCert`, units of 2^-64) contain McCaskill tables of the noncrossing model (for the helices in gaps), gap rows,
pseudoknot cores, helices with arbitrary content, multiloop and exterior rows.  `upperCheckK` evaluates all inequalities with
Boltzmann weights rounded up (`FullTurner.wUB`); `probK_ge_of_check` turns a passing check into `P(T | w) ≥ p / q`.
Author: Pomirleanu Vlad-Andrei
-/
import ComplexKnots.Boltzmann
namespace ComplexKnots
open Turner (Base SS allFrom allFrom_spec)
open FullTurner (Loops Ctx boltz boltz_nonneg boltz_add sumR sumR_le listSS mem_listSS NCert unit unit_pos wUB wUB_spec
  real real_nonneg pairSum rowSum sumN sumN_cast upperCheck upper_of_check Upper RowUpper pair_upper row_upper probGE probGE_spec
  forestZ_le arcZ_le)

/-- McCaskill tables for the class. -/
structure KNCert where
  ss : NCert
  G : Nat → Nat → Nat
  N : Nat → Nat → Nat
  V : Nat → Nat → Nat
  R : Nat → Nat → Nat → Nat
  W : Nat → Nat

/-- The tables of the class as tables of a noncrossing model (for the pair inequality). -/
def KNCert.asN (d : KNCert) : NCert := ⟨d.V, d.R, d.W⟩

namespace KM
section Check
variable (K : KM) (n : Nat) (d : KNCert)

def toCtx (c : KCtx) : Ctx := ⟨c.u, c.br⟩

/-- `f a` summed over the lengths `a₀ ≤ a < a₀ + c` of the stems from the pair `(i, j)`; the sum stops at the first length
without a stem. -/
def stemSum (i j : Nat) (f : Nat → Nat) : Nat → Nat → Nat
  | 0, _ => 0
  | c + 1, a => bif K.stemOK a i j then f a + stemSum i j f c (a + 1) else 0

/-- Gap rows: `G i e` bounds the gap contents on `[i, e)`. -/
def gapUpperCheck : Bool :=
  allFrom (fun e => Nat.ble unit (d.G e e) && allFrom (fun i =>
    Nat.ble (rowSum wUB K.toLoops d.ss.V K.gapCtx (fun _ i => d.G i e) e 0 i) (d.G i e * (unit * unit))) e 0) (n + 1) 0

/-- H-types on `i .. q`, in units of `unit⁻⁶`. -/
def hSumN (i q : Nat) : Nat :=
  sumN (fun e => bif K.pair i e then
  sumN (fun s => bif K.pair s q then
  K.stemSum i e (fun a => bif decide (i + a ≤ s) then
  K.stemSum s q (fun b => bif decide (s + b ≤ e - a + 1) && decide (e + 1 ≤ q - b + 1) then
    wUB (beta₂ * 2 + (K.stemE a i e + K.stemE b s q)) * (d.G (i + a) s * (d.G (s + b) (e - a + 1) * d.G (e + 1) (q - b + 1))) * (unit * unit)
  else 0) (n + 1) 1 else 0) (n + 1) 1 else 0) (e - (i + 1)) (i + 1) else 0) (q - (i + 1)) (i + 1)

/-- Kissing hairpins on `i .. q`, in units of `unit⁻⁶`. -/
def kSumN (i q : Nat) : Nat :=
  sumN (fun e => bif K.pair i e then
  sumN (fun u => bif K.pair u q then
  sumN (fun s => sumN (fun t => bif K.pair s t then
  K.stemSum i e (fun a => bif decide (i + a ≤ s) then
  K.stemSum s t (fun b => bif decide (s + b ≤ e - a + 1) then
  K.stemSum u q (fun c => bif decide (u + c ≤ t - b + 1) && decide (t + 1 ≤ q - c + 1) then
    wUB (beta₂ * 3 + (K.stemE a i e + (K.stemE b s t + K.stemE c u q))) *
      (d.G (i + a) s * (d.G (s + b) (e - a + 1) * (d.G (e + 1) u * (d.G (u + c) (t - b + 1) * d.G (t + 1) (q - c + 1)))))
  else 0) (n + 1) 1 else 0) (n + 1) 1 else 0) (n + 1) 1 else 0) (q - (u + 1)) (u + 1)) (e - (i + 1)) (i + 1) else 0)
    (q - (e + 1)) (e + 1) else 0) (q - (i + 1)) (i + 1)

/-- The pseudoknots on `[i, q]`. -/
def knotUpperIQ (i q : Nat) : Bool := Nat.ble (K.hSumN n d i q + K.kSumN n d i q) (d.N i q * (unit * unit * unit * unit * unit))

def knotUpperCheck : Bool :=
  allFrom (fun i => allFrom (fun q => K.knotUpperIQ n d i q) (n - (i + 1)) (i + 1)) n 0

/-- One row inequality with pseudoknots, in units of `unit⁻³`. -/
def rowCheckU (c : KCtx) (t : Nat → Nat → Nat) (e m i : Nat) : Bool :=
  Nat.ble (rowSum wUB K.toLoops d.V (toCtx c) t e m i + sumN (fun q => wUB c.kn * d.N i q * t (m - 2) (q + 1)) (e - (i + 1)) (i + 1))
    (t m i * (unit * unit))

/-- Pairs `(i, j)`, `j > i`. -/
def pairUpperI (i : Nat) : Bool :=
  allFrom (fun j => !K.pair i j || Nat.ble (pairSum wUB K.toLoops d.asN i j) (d.V i j * unit)) (n - (i + 1)) (i + 1)

/-- Multiloop rows ending at `e`. -/
def rowUpperE (e : Nat) : Bool :=
  Nat.ble unit (d.R 0 e e) && allFrom (fun i => allFrom (fun m => K.rowCheckU d K.mlK (fun m i => d.R m i e) e m i) 3 0) e 0

/-- Exterior-loop rows. -/
def extUpper : Bool := Nat.ble unit (d.W n) && allFrom (fun i => K.rowCheckU d K.extK (fun _ i => d.W i) n 0 i) n 0

def upperCheckK : Bool :=
  upperCheck K.toLoops n d.ss && K.gapUpperCheck n d && K.knotUpperCheck n d &&
  allFrom (fun i => K.pairUpperI n d i) n 0 && allFrom (fun e => K.rowUpperE d e) (n + 1) 0 && K.extUpper n d

def probCheckK (T : KS) (p q : Nat) : Bool :=
  decide (K.CompatK n T) && probGE (K.energyK T) (d.W 0) p q && K.upperCheckK n d

end Check
end KM

/-! ## Soundness -/

section Sound
variable {K : KM} {n : Nat} {d : KNCert}

theorem sumR_div (f : Nat → ℝ) (D : ℝ) (c s : Nat) : sumR f c s / D = sumR (fun k => f k / D) c s := by
  rw [div_eq_mul_inv, mul_comm, FullTurner.sumR_mul]
  exact FullTurner.sumR_congr fun k _ _ => by ring

theorem sum_filter_ite {α : Type} (p : α → Bool) (f : α → ℝ) : ∀ l : List α,
    ((l.filter p).map f).sum = (l.map fun a => if p a = true then f a else 0).sum
  | [] => rfl
  | a :: l => by
    by_cases ha : p a = true
    · rw [List.filter_cons_of_pos ha, List.map_cons, List.map_cons, List.sum_cons, List.sum_cons, if_pos ha, sum_filter_ite p f l]
    · rw [List.filter_cons_of_neg ha, List.map_cons, List.sum_cons, if_neg ha, zero_add, sum_filter_ite p f l]

theorem gap_upper (h : K.gapUpperCheck n d = true) : ∀ e, e ≤ n →
    RowUpper K.toLoops (fun i j => real (d.ss.V i j)) K.gapCtx 0 (fun _ i => real (d.G i e)) e := by
  intro e he
  have h1 := allFrom_spec h e (by omega) (by omega)
  simp only [Bool.and_eq_true] at h1
  refine ⟨?_, fun m i _ _ => real_nonneg _, fun m i hm hi => ?_⟩
  · unfold real; rw [le_div_iff₀ unit_pos, one_mul]; exact_mod_cast Nat.le_of_ble_eq_true h1.1
  · obtain rfl : m = 0 := by omega
    exact row_upper (t := fun _ i => d.G i e) (Nat.le_of_ble_eq_true (allFrom_spec h1.2 i (by omega) (by omega)))

/-- Gap contents are bounded by the gap rows. -/
theorem gapsL_le (hss : upperCheck K.toLoops n d.ss = true) (hg : K.gapUpperCheck n d = true) {x l : Nat} (hn : x + l ≤ n) :
    ((K.gapsL x l).map fun g => boltz (K.gapE x g)).sum ≤ real (d.G x (x + l)) := by
  have hu := upper_of_check hss
  have e1 : ((K.gapsL x l).map fun g => boltz (K.gapE x g)).sum = K.forestZ K.gapCtx 0 x l := by
    rw [KM.gapsL, sum_filter_ite]
    unfold Loops.forestZ FullTurner.sumSS
    refine sum_congrR _ fun g _ => ?_
    simp only [Loops.forestW, KM.gapE, Nat.zero_le, and_true]
  rw [e1]
  exact forestZ_le (gap_upper hg (x + l) hn) l x 0 le_rfl rfl fun i' a _ h2 hq => arcZ_le hu a i' (by omega) hq

theorem wUB_le (e : Int) : boltz e ≤ (wUB e : ℝ) / unit := (le_div_iff₀ unit_pos).2 (wUB_spec e)

theorem sum3 {α : Type} (L1 L2 L3 : List α) (c : ℝ) (f1 f2 f3 : α → ℝ) :
    (L1.map fun g1 => (L2.map fun g2 => (L3.map fun g3 => c * f1 g1 * f2 g2 * f3 g3).sum).sum).sum =
      c * (L1.map f1).sum * (L2.map f2).sum * (L3.map f3).sum := by
  have h3 : ∀ g1 g2, (L3.map fun g3 => c * f1 g1 * f2 g2 * f3 g3).sum = c * f1 g1 * f2 g2 * (L3.map f3).sum :=
    fun g1 g2 => sum_mulR _ _ _
  simp only [h3]
  have h2 : ∀ g1, (L2.map fun g2 => c * f1 g1 * f2 g2 * (L3.map f3).sum).sum = c * f1 g1 * (L2.map f2).sum * (L3.map f3).sum := by
    intro g1
    rw [show (fun g2 => c * f1 g1 * f2 g2 * (L3.map f3).sum) = fun g2 => (c * f1 g1 * (L3.map f3).sum) * f2 g2 from
      funext fun _ => by ring, sum_mulR]; ring
  simp only [h2]
  rw [show (fun g1 => c * f1 g1 * (L2.map f2).sum * (L3.map f3).sum) = fun g1 => (c * (L2.map f2).sum * (L3.map f3).sum) * f1 g1 from
    funext fun _ => by ring, sum_mulR]; ring

theorem sum5 {α : Type} (L1 L2 L3 L4 L5 : List α) (c : ℝ) (f1 f2 f3 f4 f5 : α → ℝ) :
    (L1.map fun g1 => (L2.map fun g2 => (L3.map fun g3 => (L4.map fun g4 => (L5.map fun g5 =>
      c * f1 g1 * f2 g2 * f3 g3 * f4 g4 * f5 g5).sum).sum).sum).sum).sum =
      c * (L1.map f1).sum * (L2.map f2).sum * (L3.map f3).sum * (L4.map f4).sum * (L5.map f5).sum := by
  have h5 : ∀ g1 g2 g3 g4, (L5.map fun g5 => c * f1 g1 * f2 g2 * f3 g3 * f4 g4 * f5 g5).sum =
      c * f1 g1 * f2 g2 * f3 g3 * f4 g4 * (L5.map f5).sum := fun _ _ _ _ => sum_mulR _ _ _
  simp only [h5]
  have h4 : ∀ g1 g2 g3, (L4.map fun g4 => c * f1 g1 * f2 g2 * f3 g3 * f4 g4 * (L5.map f5).sum).sum =
      c * f1 g1 * f2 g2 * f3 g3 * (L4.map f4).sum * (L5.map f5).sum := by
    intro g1 g2 g3
    rw [show (fun g4 => c * f1 g1 * f2 g2 * f3 g3 * f4 g4 * (L5.map f5).sum) = fun g4 => (c * f1 g1 * f2 g2 * f3 g3 * (L5.map f5).sum) * f4 g4 from
      funext fun _ => by ring, sum_mulR]; ring
  simp only [h4]
  have e := sum3 L1 L2 L3 c f1 f2 f3
  have h3 : ∀ g1 g2, (L3.map fun g3 => c * f1 g1 * f2 g2 * f3 g3 * (L4.map f4).sum * (L5.map f5).sum).sum =
      (L3.map fun g3 => c * f1 g1 * f2 g2 * f3 g3).sum * ((L4.map f4).sum * (L5.map f5).sum) := by
    intro g1 g2; rw [sum_mulR']; exact sum_congrR _ fun _ _ => by ring
  simp only [h3]
  have h2 : ∀ g1, (L2.map fun g2 => (L3.map fun g3 => c * f1 g1 * f2 g2 * f3 g3).sum * ((L4.map f4).sum * (L5.map f5).sum)).sum =
      (L2.map fun g2 => (L3.map fun g3 => c * f1 g1 * f2 g2 * f3 g3).sum).sum * ((L4.map f4).sum * (L5.map f5).sum) := fun _ => (sum_mulR' _ _ _).symm
  simp only [h2]
  rw [← sum_mulR', e]; ring

theorem cast_cond (b : Bool) (x : Nat) : ((cond b x 0 : Nat) : ℝ) = if b = true then (x : ℝ) else 0 := by cases b <;> simp

theorem real_le_div (a : Nat) : real a = (a : ℝ) / unit := rfl

theorem sumN_zero {f : Nat → Nat} : ∀ {c s : Nat}, (∀ k, s ≤ k → k < s + c → f k = 0) → sumN f c s = 0
  | 0, _, _ => rfl
  | c + 1, s, h => by
    simp only [sumN, h s (Nat.le_refl _) (by omega), Nat.zero_add]
    exact sumN_zero fun k h1 h2 => h k (by omega) (by omega)

/-- The early-stopping sum over stem lengths equals the plain sum. -/
theorem stemSum_eq (P : Nat → Bool) (g : Nat → Nat) (i j : Nat) : ∀ c a,
    K.stemSum i j (fun a => bif P a then g a else 0) c a = sumN (fun a => bif P a && K.stemOK a i j then g a else 0) c a
  | 0, _ => rfl
  | c + 1, a => by
    simp only [KM.stemSum, sumN]
    cases hs : K.stemOK a i j
    · have : sumN (fun a => bif P a && K.stemOK a i j then g a else 0) c (a + 1) = 0 :=
        sumN_zero fun k h1 _ => by simp [K.stemOK_false (show a ≤ k by omega) hs]
      rw [this]; simp
    · simp only [Bool.cond_true, Bool.and_true, stemSum_eq P g i j c (a + 1)]

/-- **H-types are bounded by their shapes and the gap rows.** -/
theorem knotsH_le (hss : upperCheck K.toLoops n d.ss = true) (hg : K.gapUpperCheck n d = true) {i q : Nat} (hq : q < n) :
    ((K.knotsH n i q).map fun k => boltz (K.coreE i k)).sum ≤
      ((K.hSumN n d i q : Nat) : ℝ) / (unit * unit * unit * unit * unit * unit) := by
  have hu := unit_pos
  unfold KM.knotsH KM.hSumN
  simp only [stemSum_eq]
  rw [sum_flatMapR, sum_range', sumN_cast, sumR_div]
  refine sumR_le fun e he1 he2 => ?_
  rw [cast_cond]
  by_cases hpe : K.pair i e = true
  · rw [if_pos hpe, if_pos hpe, sum_flatMapR, sum_range', sumN_cast, sumR_div]
    refine sumR_le fun s hs1 hs2 => ?_
    rw [cast_cond]
    by_cases hps : K.pair s q = true
    · rw [if_pos hps, if_pos hps, sum_flatMapR, sum_range', sumN_cast, sumR_div]
      refine sumR_le fun a ha1 ha2 => ?_
      rw [cast_cond]
      by_cases hga : i + a ≤ s ∧ K.stemOK a i e = true
      · rw [if_pos hga, if_pos (by simp [hga.1, hga.2]), sum_flatMapR, sum_range', sumN_cast, sumR_div]
        refine sumR_le fun b hb1 hb2 => ?_
        rw [cast_cond]
        by_cases hgb : s + b ≤ e - a + 1 ∧ e + 1 ≤ q - b + 1 ∧ K.stemOK b s q = true
        · rw [if_pos hgb, if_pos (by simp [hgb.1, hgb.2.1, hgb.2.2])]
          -- the gap contents factor
          have fac : (((K.gapsL (i + a) (s - (i + a))).flatMap fun g₁ => (K.gapsL (s + b) (e - a + 1 - (s + b))).flatMap fun g₂ =>
              (K.gapsL (e + 1) (q - b + 1 - (e + 1))).map fun g₃ => Knot.H a b g₁ g₂ g₃).map fun k => boltz (K.coreE i k)).sum =
              boltz (beta₂ * 2 + (K.stemE a i e + K.stemE b s q)) *
                ((K.gapsL (i + a) (s - (i + a))).map fun g => boltz (K.gapE (i + a) g)).sum *
                ((K.gapsL (s + b) (e - a + 1 - (s + b))).map fun g => boltz (K.gapE (s + b) g)).sum *
                ((K.gapsL (e + 1) (q - b + 1 - (e + 1))).map fun g => boltz (K.gapE (e + 1) g)).sum := by
            rw [sum_flatMapR]
            have e1 : ∀ g₁ ∈ K.gapsL (i + a) (s - (i + a)), (((K.gapsL (s + b) (e - a + 1 - (s + b))).flatMap fun g₂ =>
                (K.gapsL (e + 1) (q - b + 1 - (e + 1))).map fun g₃ => Knot.H a b g₁ g₂ g₃).map fun k => boltz (K.coreE i k)).sum =
                ((K.gapsL (s + b) (e - a + 1 - (s + b))).map fun g₂ => ((K.gapsL (e + 1) (q - b + 1 - (e + 1))).map fun g₃ =>
                  boltz (beta₂ * 2 + (K.stemE a i e + K.stemE b s q)) * boltz (K.gapE (i + a) g₁) * boltz (K.gapE (s + b) g₂) *
                    boltz (K.gapE (e + 1) g₃)).sum).sum := by
              intro g₁ h1
              have z1 := gapsL_size h1
              rw [sum_flatMapR]
              refine sum_congrR _ fun g₂ h2 => ?_
              have z2 := gapsL_size h2
              rw [List.map_map]
              refine sum_congrR _ fun g₃ h3 => ?_
              have z3 := gapsL_size h3
              simp only [Function.comp, KM.coreE, Knot.nstems, Knot.stems, Knot.gaps, List.map_cons, List.map_nil, List.sum_cons,
                List.sum_nil, add_zero]
              have hs' : i + a + g₁.size = s := by omega
              have he' : s + b + g₂.size + a - 1 = e := by omega
              have hq' : e + g₃.size + b = q := by omega
              rw [hs', he', hq']
              push_cast
              simp only [boltz_add]
              ring
            rw [sum_congrR _ e1, sum3]
          rw [fac]
          have b1 := gapsL_le hss hg (x := i + a) (l := s - (i + a)) (by omega)
          have b2 := gapsL_le hss hg (x := s + b) (l := e - a + 1 - (s + b)) (by omega)
          have b3 := gapsL_le hss hg (x := e + 1) (l := q - b + 1 - (e + 1)) (by omega)
          rw [show i + a + (s - (i + a)) = s by omega] at b1
          rw [show s + b + (e - a + 1 - (s + b)) = e - a + 1 by omega] at b2
          rw [show e + 1 + (q - b + 1 - (e + 1)) = q - b + 1 by omega] at b3
          have b0 := wUB_le (beta₂ * 2 + (K.stemE a i e + K.stemE b s q))
          have n1 := sum_nonnegR (fun g => boltz_nonneg (K.gapE (i + a) g)) (K.gapsL (i + a) (s - (i + a)))
          have n2 := sum_nonnegR (fun g => boltz_nonneg (K.gapE (s + b) g)) (K.gapsL (s + b) (e - a + 1 - (s + b)))
          have n3 := sum_nonnegR (fun g => boltz_nonneg (K.gapE (e + 1) g)) (K.gapsL (e + 1) (q - b + 1 - (e + 1)))
          calc _ ≤ (wUB (beta₂ * 2 + (K.stemE a i e + K.stemE b s q)) : ℝ) / unit * real (d.G (i + a) s) *
                real (d.G (s + b) (e - a + 1)) * real (d.G (e + 1) (q - b + 1)) := by
                have w0 : (0 : ℝ) ≤ (wUB (beta₂ * 2 + (K.stemE a i e + K.stemE b s q)) : ℝ) / unit := div_nonneg (Nat.cast_nonneg _) hu.le
                refine mul_le_mul (mul_le_mul (mul_le_mul b0 b1 n1 w0) b2 n2 (mul_nonneg w0 (real_nonneg _))) b3 n3 ?_
                exact mul_nonneg (mul_nonneg w0 (real_nonneg _)) (real_nonneg _)
            _ = _ := by
                unfold real; push_cast; field_simp
        · rw [if_neg hgb]
          have : ¬ ((decide (s + b ≤ e - a + 1) && decide (e + 1 ≤ q - b + 1) && K.stemOK b s q) = true) := by
            simp only [Bool.and_eq_true, decide_eq_true_eq]; tauto
          rw [if_neg this]; simp
      · rw [if_neg hga]
        have : ¬ ((decide (i + a ≤ s) && K.stemOK a i e) = true) := by simp only [Bool.and_eq_true, decide_eq_true_eq]; tauto
        rw [if_neg this]; simp
    · rw [if_neg hps]; simp [hps]
  · rw [if_neg hpe]; simp [hpe]

/-- **Kissing hairpins are bounded by their shapes and the gap rows.** -/
theorem knotsKK_le (hss : upperCheck K.toLoops n d.ss = true) (hg : K.gapUpperCheck n d = true) {i q : Nat} (hq : q < n) :
    ((K.knotsKK n i q).map fun k => boltz (K.coreE i k)).sum ≤
      ((K.kSumN n d i q : Nat) : ℝ) / (unit * unit * unit * unit * unit * unit) := by
  have hu := unit_pos
  unfold KM.knotsKK KM.kSumN
  simp only [stemSum_eq]
  rw [sum_flatMapR, sum_range', sumN_cast, sumR_div]
  refine sumR_le fun e he1 he2 => ?_
  rw [cast_cond]
  by_cases hpe : K.pair i e = true
  · rw [if_pos hpe, if_pos hpe, sum_flatMapR, sum_range', sumN_cast, sumR_div]
    refine sumR_le fun u hu1 hu2 => ?_
    rw [cast_cond]
    by_cases hpu : K.pair u q = true
    · rw [if_pos hpu, if_pos hpu, sum_flatMapR, sum_range', sumN_cast, sumR_div]
      refine sumR_le fun s hs1 hs2 => ?_
      rw [sum_flatMapR, sum_range', sumN_cast, sumR_div]
      refine sumR_le fun t ht1 ht2 => ?_
      rw [cast_cond]
      by_cases hpt : K.pair s t = true
      · rw [if_pos hpt, if_pos hpt, sum_flatMapR, sum_range', sumN_cast, sumR_div]
        refine sumR_le fun a ha1 ha2 => ?_
        rw [cast_cond]
        by_cases hga : i + a ≤ s ∧ K.stemOK a i e = true
        · rw [if_pos hga, if_pos (by simp [hga.1, hga.2]), sum_flatMapR, sum_range', sumN_cast, sumR_div]
          refine sumR_le fun b hb1 hb2 => ?_
          rw [cast_cond]
          by_cases hgb : s + b ≤ e - a + 1 ∧ K.stemOK b s t = true
          · rw [if_pos hgb, if_pos (by simp [hgb.1, hgb.2]), sum_flatMapR, sum_range', sumN_cast, sumR_div]
            refine sumR_le fun c hc1 hc2 => ?_
            rw [cast_cond]
            by_cases hgc : u + c ≤ t - b + 1 ∧ t + 1 ≤ q - c + 1 ∧ K.stemOK c u q = true
            · rw [if_pos hgc, if_pos (by simp [hgc.1, hgc.2.1, hgc.2.2])]
              have fac : (((K.gapsL (i + a) (s - (i + a))).flatMap fun g₁ => (K.gapsL (s + b) (e - a + 1 - (s + b))).flatMap fun g₂ =>
                  (K.gapsL (e + 1) (u - (e + 1))).flatMap fun g₃ => (K.gapsL (u + c) (t - b + 1 - (u + c))).flatMap fun g₄ =>
                  (K.gapsL (t + 1) (q - c + 1 - (t + 1))).map fun g₅ => Knot.K a b c g₁ g₂ g₃ g₄ g₅).map fun k => boltz (K.coreE i k)).sum =
                  boltz (beta₂ * 3 + (K.stemE a i e + (K.stemE b s t + K.stemE c u q))) *
                    ((K.gapsL (i + a) (s - (i + a))).map fun g => boltz (K.gapE (i + a) g)).sum *
                    ((K.gapsL (s + b) (e - a + 1 - (s + b))).map fun g => boltz (K.gapE (s + b) g)).sum *
                    ((K.gapsL (e + 1) (u - (e + 1))).map fun g => boltz (K.gapE (e + 1) g)).sum *
                    ((K.gapsL (u + c) (t - b + 1 - (u + c))).map fun g => boltz (K.gapE (u + c) g)).sum *
                    ((K.gapsL (t + 1) (q - c + 1 - (t + 1))).map fun g => boltz (K.gapE (t + 1) g)).sum := by
                rw [sum_flatMapR]
                have e1 : ∀ g₁ ∈ K.gapsL (i + a) (s - (i + a)), (((K.gapsL (s + b) (e - a + 1 - (s + b))).flatMap fun g₂ =>
                    (K.gapsL (e + 1) (u - (e + 1))).flatMap fun g₃ => (K.gapsL (u + c) (t - b + 1 - (u + c))).flatMap fun g₄ =>
                    (K.gapsL (t + 1) (q - c + 1 - (t + 1))).map fun g₅ => Knot.K a b c g₁ g₂ g₃ g₄ g₅).map fun k => boltz (K.coreE i k)).sum =
                    ((K.gapsL (s + b) (e - a + 1 - (s + b))).map fun g₂ => ((K.gapsL (e + 1) (u - (e + 1))).map fun g₃ =>
                      ((K.gapsL (u + c) (t - b + 1 - (u + c))).map fun g₄ => ((K.gapsL (t + 1) (q - c + 1 - (t + 1))).map fun g₅ =>
                      boltz (beta₂ * 3 + (K.stemE a i e + (K.stemE b s t + K.stemE c u q))) * boltz (K.gapE (i + a) g₁) *
                        boltz (K.gapE (s + b) g₂) * boltz (K.gapE (e + 1) g₃) * boltz (K.gapE (u + c) g₄) * boltz (K.gapE (t + 1) g₅)).sum).sum).sum).sum := by
                  intro g₁ h1
                  have z1 := gapsL_size h1
                  rw [sum_flatMapR]
                  refine sum_congrR _ fun g₂ h2 => ?_
                  have z2 := gapsL_size h2
                  rw [sum_flatMapR]
                  refine sum_congrR _ fun g₃ h3 => ?_
                  have z3 := gapsL_size h3
                  rw [sum_flatMapR]
                  refine sum_congrR _ fun g₄ h4 => ?_
                  have z4 := gapsL_size h4
                  rw [List.map_map]
                  refine sum_congrR _ fun g₅ h5 => ?_
                  have z5 := gapsL_size h5
                  simp only [Function.comp, KM.coreE, Knot.nstems, Knot.stems, Knot.gaps, List.map_cons, List.map_nil, List.sum_cons,
                    List.sum_nil, add_zero]
                  have hs' : i + a + g₁.size = s := by omega
                  have he' : s + b + g₂.size + a - 1 = e := by omega
                  have hu' : e + 1 + g₃.size = u := by omega
                  have ht' : u + c + g₄.size + b - 1 = t := by omega
                  have hq' : t + g₅.size + c = q := by omega
                  rw [hs', he', hu', ht', hq']
                  push_cast
                  simp only [boltz_add]
                  ring
                rw [sum_congrR _ e1, sum5]
              rw [fac]
              have b1 := gapsL_le hss hg (x := i + a) (l := s - (i + a)) (by omega)
              have b2 := gapsL_le hss hg (x := s + b) (l := e - a + 1 - (s + b)) (by omega)
              have b3 := gapsL_le hss hg (x := e + 1) (l := u - (e + 1)) (by omega)
              have b4 := gapsL_le hss hg (x := u + c) (l := t - b + 1 - (u + c)) (by omega)
              have b5 := gapsL_le hss hg (x := t + 1) (l := q - c + 1 - (t + 1)) (by omega)
              rw [show i + a + (s - (i + a)) = s by omega] at b1
              rw [show s + b + (e - a + 1 - (s + b)) = e - a + 1 by omega] at b2
              rw [show e + 1 + (u - (e + 1)) = u by omega] at b3
              rw [show u + c + (t - b + 1 - (u + c)) = t - b + 1 by omega] at b4
              rw [show t + 1 + (q - c + 1 - (t + 1)) = q - c + 1 by omega] at b5
              have b0 := wUB_le (beta₂ * 3 + (K.stemE a i e + (K.stemE b s t + K.stemE c u q)))
              have n1 := sum_nonnegR (fun g => boltz_nonneg (K.gapE (i + a) g)) (K.gapsL (i + a) (s - (i + a)))
              have n2 := sum_nonnegR (fun g => boltz_nonneg (K.gapE (s + b) g)) (K.gapsL (s + b) (e - a + 1 - (s + b)))
              have n3 := sum_nonnegR (fun g => boltz_nonneg (K.gapE (e + 1) g)) (K.gapsL (e + 1) (u - (e + 1)))
              have n4 := sum_nonnegR (fun g => boltz_nonneg (K.gapE (u + c) g)) (K.gapsL (u + c) (t - b + 1 - (u + c)))
              have n5 := sum_nonnegR (fun g => boltz_nonneg (K.gapE (t + 1) g)) (K.gapsL (t + 1) (q - c + 1 - (t + 1)))
              have w0 : (0 : ℝ) ≤ (wUB (beta₂ * 3 + (K.stemE a i e + (K.stemE b s t + K.stemE c u q))) : ℝ) / unit :=
                div_nonneg (Nat.cast_nonneg _) hu.le
              have r1 := real_nonneg (d.G (i + a) s)
              have r2 := real_nonneg (d.G (s + b) (e - a + 1))
              have r3 := real_nonneg (d.G (e + 1) u)
              have r4 := real_nonneg (d.G (u + c) (t - b + 1))
              calc _ ≤ (wUB (beta₂ * 3 + (K.stemE a i e + (K.stemE b s t + K.stemE c u q))) : ℝ) / unit * real (d.G (i + a) s) *
                    real (d.G (s + b) (e - a + 1)) * real (d.G (e + 1) u) * real (d.G (u + c) (t - b + 1)) * real (d.G (t + 1) (q - c + 1)) := by
                    refine mul_le_mul (mul_le_mul (mul_le_mul (mul_le_mul (mul_le_mul b0 b1 n1 w0) b2 n2 (mul_nonneg w0 r1)) b3 n3
                      (mul_nonneg (mul_nonneg w0 r1) r2)) b4 n4 (mul_nonneg (mul_nonneg (mul_nonneg w0 r1) r2) r3)) b5 n5 ?_
                    exact mul_nonneg (mul_nonneg (mul_nonneg (mul_nonneg w0 r1) r2) r3) r4
                _ = _ := by
                    unfold real; push_cast; field_simp
            · rw [if_neg hgc]
              have : ¬ ((decide (u + c ≤ t - b + 1) && decide (t + 1 ≤ q - c + 1) && K.stemOK c u q) = true) := by
                simp only [Bool.and_eq_true, decide_eq_true_eq]; tauto
              rw [if_neg this]; simp
          · rw [if_neg hgb]
            have : ¬ ((decide (s + b ≤ e - a + 1) && K.stemOK b s t) = true) := by simp only [Bool.and_eq_true, decide_eq_true_eq]; tauto
            rw [if_neg this]; simp
        · rw [if_neg hga]
          have : ¬ ((decide (i + a ≤ s) && K.stemOK a i e) = true) := by simp only [Bool.and_eq_true, decide_eq_true_eq]; tauto
          rw [if_neg this]; simp
      · rw [if_neg hpt]; simp [hpt]
    · rw [if_neg hpu]; simp [hpu]
  · rw [if_neg hpe]; simp [hpe]

/-- **Pseudoknot sums are bounded by the core table.** -/
theorem KZ_le (hss : upperCheck K.toLoops n d.ss = true) (hg : K.gapUpperCheck n d = true) (hk : K.knotUpperCheck n d = true)
    {i q : Nat} (hiq : i < q) (hq : q < n) : K.KZ n i q ≤ real (d.N i q) := by
  have hu := unit_pos
  have h1 := knotsH_le hss hg (i := i) hq
  have h2 := knotsKK_le hss hg (i := i) hq
  have h3 := Nat.le_of_ble_eq_true (allFrom_spec (allFrom_spec hk i (by omega) (by omega)) q (by omega) (by omega))
  have h3' : ((K.hSumN n d i q : Nat) : ℝ) + (K.kSumN n d i q : Nat) ≤ (d.N i q : ℝ) * (unit * unit * unit * unit * unit) := by
    exact_mod_cast h3
  unfold KM.KZ KM.knotsOn
  rw [List.map_append, List.sum_append]
  have : ((K.hSumN n d i q : Nat) : ℝ) / (unit * unit * unit * unit * unit * unit) +
      ((K.kSumN n d i q : Nat) : ℝ) / (unit * unit * unit * unit * unit * unit) ≤ real (d.N i q) := by
    rw [← add_div, div_le_iff₀ (by positivity)]
    unfold real
    calc _ ≤ (d.N i q : ℝ) * (unit * unit * unit * unit * unit) := h3'
      _ = _ := by field_simp
  linarith

theorem row_castK (w : Int → Nat) (V : Nat → Nat → Nat) (c : Ctx) (t : Nat → Nat → Nat) (e m i : Nat) :
    ((rowSum w K.toLoops V c t e m i : Nat) : ℝ) / (unit * unit * unit) =
    (w c.u : ℝ) / unit * real (t m (i + 1)) + sumR (fun k => if K.pair i k = true then
      (w (c.br i k) : ℝ) / unit * real (V i k) * real (t (m - 1) (k + 1)) else 0) (e - (i + 1)) (i + 1) := by
  have hu := unit_pos
  unfold rowSum
  push_cast
  rw [sumN_cast, add_div]
  congr 1
  · unfold real; field_simp
  · rw [div_eq_inv_mul, FullTurner.sumR_mul]
    refine FullTurner.sumR_congr fun k _ _ => ?_
    by_cases hp : K.pair i k = true
    · simp only [hp, ite_true, Bool.cond_true]; unfold real; push_cast; field_simp
    · simp [hp]

theorem row_upperK {c : KM.KCtx} {t : Nat → Nat → Nat} {e m i : Nat} (h : K.rowCheckU d c t e m i = true) :
    boltz c.u * real (t m (i + 1)) +
    sumR (fun k => if K.pair i k = true then boltz (c.br i k) * real (d.V i k) * real (t (m - 1) (k + 1)) else 0) (e - (i + 1)) (i + 1) +
    sumR (fun q => boltz c.kn * real (d.N i q) * real (t (m - 2) (q + 1))) (e - (i + 1)) (i + 1) ≤ real (t m i) := by
  have hu := unit_pos
  have h' := Nat.le_of_ble_eq_true h
  have hr : ((rowSum wUB K.toLoops d.V (KM.toCtx c) t e m i : Nat) : ℝ) +
      ((sumN (fun q => wUB c.kn * d.N i q * t (m - 2) (q + 1)) (e - (i + 1)) (i + 1) : Nat) : ℝ) ≤ (t m i : ℝ) * (unit * unit) := by
    exact_mod_cast h'
  have a1 : boltz c.u * real (t m (i + 1)) +
      sumR (fun k => if K.pair i k = true then boltz (c.br i k) * real (d.V i k) * real (t (m - 1) (k + 1)) else 0) (e - (i + 1)) (i + 1) ≤
      ((rowSum wUB K.toLoops d.V (KM.toCtx c) t e m i : Nat) : ℝ) / (unit * unit * unit) := by
    rw [row_castK]
    refine add_le_add (mul_le_mul_of_nonneg_right (wUB_le _) (real_nonneg _)) (sumR_le fun k _ _ => ?_)
    split
    · exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right (wUB_le _) (real_nonneg _)) (real_nonneg _)
    · exact le_rfl
  have a2 : sumR (fun q => boltz c.kn * real (d.N i q) * real (t (m - 2) (q + 1))) (e - (i + 1)) (i + 1) ≤
      ((sumN (fun q => wUB c.kn * d.N i q * t (m - 2) (q + 1)) (e - (i + 1)) (i + 1) : Nat) : ℝ) / (unit * unit * unit) := by
    rw [sumN_cast, sumR_div]
    refine sumR_le fun q _ _ => ?_
    have := wUB_le c.kn
    have r1 := real_nonneg (d.N i q)
    have r2 := real_nonneg (t (m - 2) (q + 1))
    calc boltz c.kn * real (d.N i q) * real (t (m - 2) (q + 1)) ≤ (wUB c.kn : ℝ) / unit * real (d.N i q) * real (t (m - 2) (q + 1)) :=
          mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right this r1) r2
      _ = _ := by unfold real; push_cast; field_simp
  have a3 : (((rowSum wUB K.toLoops d.V (KM.toCtx c) t e m i : Nat) : ℝ) +
      ((sumN (fun q => wUB c.kn * d.N i q * t (m - 2) (q + 1)) (e - (i + 1)) (i + 1) : Nat) : ℝ)) / (unit * unit * unit) ≤ real (t m i) := by
    rw [div_le_iff₀ (by positivity)]
    unfold real
    calc _ ≤ (t m i : ℝ) * (unit * unit) := hr
      _ = _ := by field_simp
  rw [add_div] at a3
  have : KM.toCtx c = ⟨c.u, c.br⟩ := rfl
  linarith

/-- **A passing check gives the McCaskill inequalities of the class.** -/
theorem upperK_of_check (h : K.upperCheckK n d = true) :
    UpperK K n (fun i j => real (d.V i j)) (fun i j => real (d.N i j)) (fun m i e => real (d.R m i e)) (fun i => real (d.W i)) := by
  simp only [KM.upperCheckK, KM.extUpper, Bool.and_eq_true] at h
  obtain ⟨⟨⟨⟨⟨hss, hg⟩, hk⟩, hp⟩, hr⟩, hw, ho⟩ := h
  have one_le_real : ∀ {a : Nat}, unit ≤ a → (1 : ℝ) ≤ real a := fun ha => by
    unfold real; rw [le_div_iff₀ unit_pos, one_mul]; exact_mod_cast ha
  refine ⟨fun _ _ => real_nonneg _, fun _ _ => real_nonneg _, fun i j hij hj hq => ?_, fun i q h1 h2 => KZ_le hss hg hk h1 h2,
    fun e he => ⟨?_, fun _ _ _ _ => real_nonneg _, fun m i hm hi => ?_⟩, ⟨one_le_real (Nat.le_of_ble_eq_true hw), fun _ _ _ _ => real_nonneg _,
      fun m i hm hi => ?_⟩⟩
  · have h1 := allFrom_spec (allFrom_spec hp i (by omega) (by omega)) j (by omega) (by omega)
    simp only [hq, Bool.not_true, Bool.false_or] at h1
    exact pair_upper (c := d.asN) (Nat.le_of_ble_eq_true h1)
  · have h1 := allFrom_spec hr e (by omega) (by omega)
    simp only [KM.rowUpperE, Bool.and_eq_true] at h1
    exact one_le_real (Nat.le_of_ble_eq_true h1.1)
  · have h1 := allFrom_spec hr e (by omega) (by omega)
    simp only [KM.rowUpperE, Bool.and_eq_true] at h1
    exact row_upperK (t := fun m i => d.R m i e) (allFrom_spec (allFrom_spec h1.2 i (by omega) (by omega)) m (by omega) (by omega))
  · obtain rfl : m = 0 := by omega
    exact row_upperK (t := fun _ i => d.W i) (allFrom_spec ho i (by omega) (by omega))

/-- **Certified equilibrium probability over all structures with complex pseudoknots.** -/
theorem probK_ge_of_check {T : KS} {p q : Nat} (h : K.probCheckK n d T p q = true) : (p : ℝ) / q ≤ K.probK n T := by
  simp only [KM.probCheckK, Bool.and_eq_true] at h
  obtain ⟨⟨hT, hE⟩, hU⟩ := h
  have hT := of_decide_eq_true hT
  have hZ := partitionK_le (upperK_of_check hU)
  have hZ0 := K.partitionK_pos n hT
  obtain ⟨h2, hp⟩ := probGE_spec hE
  have hb := FullTurner.boltz_pos (K.energyK T)
  have hW : 0 < real (d.W 0) := lt_of_lt_of_le hZ0 hZ
  have hp' : (0 : ℝ) < p := by exact_mod_cast hp
  have hq' : (0 : ℝ) < q := by
    rcases Nat.eq_zero_or_pos q with h0 | h0
    · subst h0; simp at h2; exact absurd h2 (not_le.2 (div_pos hW hb))
    · exact_mod_cast h0
  unfold KM.probK
  have k1 : (p : ℝ) / q ≤ boltz (K.energyK T) / real (d.W 0) := by
    rw [div_le_div_iff₀ hq' hW]
    rw [div_le_div_iff₀ hb hp'] at h2
    linarith
  exact k1.trans (div_le_div_of_nonneg_left hb.le hZ0 hZ)

end Sound

end ComplexKnots

namespace ComplexKnots

/-- McCaskill tables from packed rows (`b` bits per entry, relative column). -/
def knpacked (b : Nat) (ss : FullTurner.NCert) (G N V R0 R1 R2 : List Nat) (W : Nat) : KNCert where
  ss := ss
  G := FullTurner.bigCell b G
  N := FullTurner.bigCell b N
  V := FullTurner.bigCell b V
  R m := match m with
    | 0 => FullTurner.bigCell b R0
    | 1 => FullTurner.bigCell b R1
    | _ => FullTurner.bigCell b R2
  W i := W >>> (b * i) % 2 ^ b

end ComplexKnots
