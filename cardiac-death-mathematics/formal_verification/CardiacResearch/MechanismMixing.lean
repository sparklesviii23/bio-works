import CardiacResearch.MechanismCalibrationFree

/-! B15–B16. Breaking the B14 mixing-matrix impossibility via the 6×6 quadratic-cone
moment matrix (4 bivariate visits) and recovering the unknown biophysical mixing
matrix M via selective perturbations or quadratic nullspace factorization. -/
noncomputable section
namespace CardiacResearch.Mech

/-! ## B15: 6×6 quadratic-cone moment matrix H₆ (breaks B14a + B14b) -/

/-- Degree-≤2 monomial basis φ(a, r) = (1, a, r, a², a·r, r²) on ℝ × ℝ. -/
def quadBasis (z : ℝ × ℝ) : Fin 6 → ℝ
| 0 => 1
| 1 => z.1
| 2 => z.2
| 3 => z.1^2
| 4 => z.1 * z.2
| 5 => z.2^2

/-- Quadratic form qᵀ H₆(p) q = E[(∑ᵢ qᵢ φᵢ(z))²] of the 6×6 moment matrix. -/
def h6QuadForm (p : Lottery (ℝ × ℝ)) (q : Fin 6 → ℝ) : ℝ :=
  E p (fun z => (∑ i : Fin 6, q i * quadBasis z i)^2)

theorem h6QuadForm_nonneg (p : Lottery (ℝ × ℝ)) (q : Fin 6 → ℝ) :
    0 ≤ h6QuadForm p q :=
  (e_const p 0).symm.le.trans (e_mono p (fun _ => sq_nonneg _))

theorem h6QuadForm_eq_zero_iff (p : Lottery (ℝ × ℝ)) (q : Fin 6 → ℝ) :
    h6QuadForm p q = 0 ↔ ∀ z, inSupport p z → ∑ i : Fin 6, q i * quadBasis z i = 0 := by
  unfold h6QuadForm
  rw [e_eq_zero_iff_support p _ (fun _ _ => sq_nonneg _)]
  constructor <;> intro h z hz
  · exact sq_eq_zero_iff.mp (h z hz)
  · rw [h z hz]; ring

/-- B15 (part 1): Under ANY unknown baseline (αA, αR), ANY arbitrary continuous
severity distribution, and ANY invertible 2×2 biophysical mixing matrix M,
pure disjoint subgroups (u·v = 0) force H₆ to be singular: there exists a
nonzero q ∈ ℝ⁶ with qᵀ H₆ q = 0 and strictly positive quadratic discriminant
q₄² - 4 q₃ q₅ = (det M⁻¹)² > 0. -/
theorem h6_singular_of_pure_subgroups (p : Lottery (ℝ × ℝ))
    (αA αR βA γA γR βR : ℝ) (hdet : βA * βR - γA * γR ≠ 0)
    (hpure : ∀ uv, inSupport p uv → uv.1 * uv.2 = 0) :
    let fwd : ℝ × ℝ → ℝ × ℝ := fun uv =>
      (αA + βA * uv.1 + γA * uv.2, αR + γR * uv.1 + βR * uv.2)
    ∃ q : Fin 6 → ℝ,
      0 < (q 4)^2 - 4 * q 3 * q 5 ∧
      h6QuadForm (mapLottery fwd p) q = 0 := by
  dsimp only
  set d := βA * βR - γA * γR
  -- Inverse matrix rows: u = c10 + c11*a + c12*r, v = c20 + c21*a + c22*r
  let c11 := βR / d
  let c12 := -γA / d
  let c10 := -(c11 * αA + c12 * αR)
  let c21 := -γR / d
  let c22 := βA / d
  let c20 := -(c21 * αA + c22 * αR)
  let q : Fin 6 → ℝ := ![c10 * c20, c10 * c21 + c11 * c20, c10 * c22 + c12 * c20,
                         c11 * c21, c11 * c22 + c12 * c21, c12 * c22]
  refine ⟨q, ?_, ?_⟩
  · have hq : (q 4)^2 - 4 * q 3 * q 5 = (c11 * c22 - c12 * c21)^2 := by
      simp only [q, Matrix.cons_val]
      ring
    have hinv : c11 * c22 - c12 * c21 = 1 / d := by
      dsimp only [c11, c12, c21, c22]
      field_simp [hdet]
      simp only [d]; ring
    rw [hq, hinv]
    positivity
  · rw [h6QuadForm_eq_zero_iff]
    intro z hz
    obtain ⟨uv, huv, rfl⟩ := (inSupport_mapLottery _ p z).mp hz
    have hu : c10 + c11 * (αA + βA * uv.1 + γA * uv.2) + c12 * (αR + γR * uv.1 + βR * uv.2) = uv.1 := by
      dsimp only [c10, c11, c12]; field_simp [hdet]; simp only [d]; ring
    have hv : c20 + c21 * (αA + βA * uv.1 + γA * uv.2) + c22 * (αR + γR * uv.1 + βR * uv.2) = uv.2 := by
      dsimp only [c20, c21, c22]; field_simp [hdet]; simp only [d]; ring
    have hsum : ∑ i : Fin 6, q i * quadBasis (αA + βA * uv.1 + γA * uv.2, αR + γR * uv.1 + βR * uv.2) i =
        (c10 + c11 * (αA + βA * uv.1 + γA * uv.2) + c12 * (αR + γR * uv.1 + βR * uv.2)) *
        (c20 + c21 * (αA + βA * uv.1 + γA * uv.2) + c22 * (αR + γR * uv.1 + βR * uv.2)) := by
      simp only [Fin.sum_univ_six, q, quadBasis, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
      ring
    rw [hsum, hu, hv, hpure uv huv]

/-- Four conditionally independent bivariate visits with arbitrary same-visit error
variances and arbitrary same-visit fiducial cross-talk between channels A and R. -/
def bivarPanel4 (p : Lottery (ℝ × ℝ))
    (e0 e1 e2 e3 : (ℝ × ℝ) → Lottery (ℝ × ℝ)) : Lottery (Fin 4 → ℝ × ℝ) :=
  mapLottery
    (fun ⟨z, ⟨ε0, ⟨ε1, ⟨ε2, ε3⟩⟩⟩⟩ =>
      ![(z.1 + ε0.1, z.2 + ε0.2), (z.1 + ε1.1, z.2 + ε1.2),
        (z.1 + ε2.1, z.2 + ε2.2), (z.1 + ε3.1, z.2 + ε3.2)])
    (prodLottery p (fun z =>
      prodLottery (e0 z) (fun _ =>
        prodLottery (e1 z) (fun _ =>
          prodLottery (e2 z) (fun _ => e3 z)))))

private theorem bivarPanel4_eval (p : Lottery (ℝ × ℝ))
    (e0 e1 e2 e3 : (ℝ × ℝ) → Lottery (ℝ × ℝ)) (f : (Fin 4 → ℝ × ℝ) → ℝ) :
    E (bivarPanel4 p e0 e1 e2 e3) f =
      E p (fun z => E (e0 z) (fun ε0 => E (e1 z) (fun ε1 => E (e2 z) (fun ε2 =>
        E (e3 z) (fun ε3 =>
          f ![(z.1 + ε0.1, z.2 + ε0.2), (z.1 + ε1.1, z.2 + ε1.2),
              (z.1 + ε2.1, z.2 + ε2.2), (z.1 + ε3.1, z.2 + ε3.2)]))))) := by
  unfold bivarPanel4
  simp only [e_mapLottery, e_prodLottery]

private theorem e_pair_zero_fst (r : Lottery (ℝ × ℝ)) (hr : E r Prod.fst = 0) (a c : ℝ) :
    E r (fun ε => c * (a + ε.1)) = c * a := by
  have he : (fun ε : ℝ × ℝ => c * (a + ε.1)) = (fun ε => c * ε.1 + (c * a) * (1 : ℝ)) := by
    funext ε; ring
  rw [he, e_lin r c (c * a) Prod.fst (fun _ => 1), hr, e_const]; ring

private theorem e_pair_zero_snd (r : Lottery (ℝ × ℝ)) (hr : E r Prod.snd = 0) (b c : ℝ) :
    E r (fun ε => c * (b + ε.2)) = c * b := by
  have he : (fun ε : ℝ × ℝ => c * (b + ε.2)) = (fun ε => c * ε.2 + (c * b) * (1 : ℝ)) := by
    funext ε; ring
  rw [he, e_lin r c (c * b) Prod.snd (fun _ => 1), hr, e_const]; ring

/-- B15 (part 2): Every degree-4 cross-moment (e.g. E[A₀ A₁ R₂ R₃] = E[z₁² z₂²])
is recovered identically from 4 conditionally independent visits despite arbitrary
same-visit error variances and arbitrary same-visit fiducial covariance. -/
theorem h6_four_visits_recovery (p : Lottery (ℝ × ℝ))
    (e0 e1 e2 e3 : (ℝ × ℝ) → Lottery (ℝ × ℝ))
    (h0a : ∀ z, E (e0 z) Prod.fst = 0) (h0b : ∀ z, E (e0 z) Prod.snd = 0)
    (h1a : ∀ z, E (e1 z) Prod.fst = 0) (h1b : ∀ z, E (e1 z) Prod.snd = 0)
    (h2a : ∀ z, E (e2 z) Prod.fst = 0) (h2b : ∀ z, E (e2 z) Prod.snd = 0)
    (h3a : ∀ z, E (e3 z) Prod.fst = 0) (h3b : ∀ z, E (e3 z) Prod.snd = 0)
    (s0 s1 s2 s3 : Bool) :
    let pick := fun (b : Bool) (xy : ℝ × ℝ) => if b then xy.1 else xy.2
    E (bivarPanel4 p e0 e1 e2 e3)
      (fun y => pick s0 (y 0) * pick s1 (y 1) * pick s2 (y 2) * pick s3 (y 3)) =
    E p (fun z => pick s0 z * pick s1 z * pick s2 z * pick s3 z) := by
  dsimp only
  rw [bivarPanel4_eval]
  congr 1; funext z
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
  have hstep : ∀ (r : Lottery (ℝ × ℝ)) (ha : E r Prod.fst = 0) (hb : E r Prod.snd = 0)
      (b : Bool) (c : ℝ),
      E r (fun ε => c * (if b then z.1 + ε.1 else z.2 + ε.2)) =
      c * (if b then z.1 else z.2) := by
    intro r ha hb b c
    cases b
    · exact e_pair_zero_snd r hb z.2 c
    · exact e_pair_zero_fst r ha z.1 c
  simp_rw [hstep (e3 z) (h3a z) (h3b z) s3]
  have h2' : ∀ (ε0 ε1 : ℝ × ℝ), E (e2 z) (fun ε2 =>
      (if s0 then z.1 + ε0.1 else z.2 + ε0.2) * (if s1 then z.1 + ε1.1 else z.2 + ε1.2) *
      (if s2 then z.1 + ε2.1 else z.2 + ε2.2) * (if s3 then z.1 else z.2)) =
      (if s0 then z.1 + ε0.1 else z.2 + ε0.2) * (if s1 then z.1 + ε1.1 else z.2 + ε1.2) *
      (if s2 then z.1 else z.2) * (if s3 then z.1 else z.2) := by
    intro ε0 ε1
    rw [show (fun ε2 : ℝ × ℝ =>
        (if s0 then z.1 + ε0.1 else z.2 + ε0.2) * (if s1 then z.1 + ε1.1 else z.2 + ε1.2) *
        (if s2 then z.1 + ε2.1 else z.2 + ε2.2) * (if s3 then z.1 else z.2)) =
      (fun ε2 => ((if s0 then z.1 + ε0.1 else z.2 + ε0.2) * (if s1 then z.1 + ε1.1 else z.2 + ε1.2) *
        (if s3 then z.1 else z.2)) * (if s2 then z.1 + ε2.1 else z.2 + ε2.2)) by funext; ring,
      hstep (e2 z) (h2a z) (h2b z) s2]; ring
  simp_rw [h2']
  have h1' : ∀ (ε0 : ℝ × ℝ), E (e1 z) (fun ε1 =>
      (if s0 then z.1 + ε0.1 else z.2 + ε0.2) * (if s1 then z.1 + ε1.1 else z.2 + ε1.2) *
      (if s2 then z.1 else z.2) * (if s3 then z.1 else z.2)) =
      (if s0 then z.1 + ε0.1 else z.2 + ε0.2) * (if s1 then z.1 else z.2) *
      (if s2 then z.1 else z.2) * (if s3 then z.1 else z.2) := by
    intro ε0
    rw [show (fun ε1 : ℝ × ℝ =>
        (if s0 then z.1 + ε0.1 else z.2 + ε0.2) * (if s1 then z.1 + ε1.1 else z.2 + ε1.2) *
        (if s2 then z.1 else z.2) * (if s3 then z.1 else z.2)) =
      (fun ε1 => ((if s0 then z.1 + ε0.1 else z.2 + ε0.2) * (if s2 then z.1 else z.2) *
        (if s3 then z.1 else z.2)) * (if s1 then z.1 + ε1.1 else z.2 + ε1.2)) by funext; ring,
      hstep (e1 z) (h1a z) (h1b z) s1]; ring
  simp_rw [h1']
  rw [show (fun ε0 : ℝ × ℝ =>
      (if s0 then z.1 + ε0.1 else z.2 + ε0.2) * (if s1 then z.1 else z.2) *
      (if s2 then z.1 else z.2) * (if s3 then z.1 else z.2)) =
    (fun ε0 => ((if s1 then z.1 else z.2) * (if s2 then z.1 else z.2) *
      (if s3 then z.1 else z.2)) * (if s0 then z.1 + ε0.1 else z.2 + ε0.2)) by funext; ring,
    hstep (e0 z) (h0a z) (h0b z) s0]; ring

/-- B15 (part 3 / certificate): A 6-point strictly coexistent law (u > 0, v > 0)
on {(1,1),(2,1),(3,1),(1,2),(2,2),(1,3)} has strictly positive-definite H₆
(qᵀ H₆ q > 0 for every nonzero q ∈ ℝ⁶), proving B15 strictly separates
coexistence from every pure-subgroup model under unknown M. -/
theorem b15_coexistence_certificate :
    ∃ p : Lottery (ℝ × ℝ),
      (∀ uv, inSupport p uv → 0 < uv.1 ∧ 0 < uv.2) ∧
      ∀ q : Fin 6 → ℝ, q ≠ 0 → 0 < h6QuadForm p q := by
  let p6 : Lottery (ℝ × ℝ) :=
    .mix halfS
      (.mix halfS (.point (1, 1)) (.mix halfS (.point (2, 1)) (.point (3, 1))))
      (.mix halfS (.point (1, 2)) (.mix halfS (.point (2, 2)) (.point (1, 3))))
  refine ⟨p6, ?_, ?_⟩
  · intro uv huv
    rcases huv with ⟨_, ⟨_, rfl⟩ | ⟨_, ⟨_, rfl⟩ | ⟨_, rfl⟩⟩⟩ |
                    ⟨_, ⟨_, rfl⟩ | ⟨_, ⟨_, rfl⟩ | ⟨_, rfl⟩⟩⟩ <;> norm_num
  · intro q hq
    rcases lt_or_eq_of_le (h6QuadForm_nonneg p6 q) with hpos | h0
    · exact hpos
    · exfalso
      have hsup := (h6QuadForm_eq_zero_iff p6 q).mp h0.symm
      have e11 : q 0 + q 1 + q 2 + q 3 + q 4 + q 5 = 0 := by
        have := hsup (1, 1) (Or.inl ⟨by norm_num [halfS], Or.inl ⟨by norm_num [halfS], rfl⟩⟩)
        simp only [Fin.sum_univ_six, quadBasis] at this; linarith
      have e21 : q 0 + 2 * q 1 + q 2 + 4 * q 3 + 2 * q 4 + q 5 = 0 := by
        have := hsup (2, 1) (Or.inl ⟨by norm_num [halfS], Or.inr ⟨by norm_num [halfS], Or.inl ⟨by norm_num [halfS], rfl⟩⟩⟩)
        simp only [Fin.sum_univ_six, quadBasis] at this; linarith
      have e31 : q 0 + 3 * q 1 + q 2 + 9 * q 3 + 3 * q 4 + q 5 = 0 := by
        have := hsup (3, 1) (Or.inl ⟨by norm_num [halfS], Or.inr ⟨by norm_num [halfS], Or.inr ⟨by norm_num [halfS], rfl⟩⟩⟩)
        simp only [Fin.sum_univ_six, quadBasis] at this; linarith
      have e12 : q 0 + q 1 + 2 * q 2 + q 3 + 2 * q 4 + 4 * q 5 = 0 := by
        have := hsup (1, 2) (Or.inr ⟨by norm_num [halfS], Or.inl ⟨by norm_num [halfS], rfl⟩⟩)
        simp only [Fin.sum_univ_six, quadBasis] at this; linarith
      have e22 : q 0 + 2 * q 1 + 2 * q 2 + 4 * q 3 + 4 * q 4 + 4 * q 5 = 0 := by
        have := hsup (2, 2) (Or.inr ⟨by norm_num [halfS], Or.inr ⟨by norm_num [halfS], Or.inl ⟨by norm_num [halfS], rfl⟩⟩⟩)
        simp only [Fin.sum_univ_six, quadBasis] at this; linarith
      have e13 : q 0 + q 1 + 3 * q 2 + q 3 + 3 * q 4 + 9 * q 5 = 0 := by
        have := hsup (1, 3) (Or.inr ⟨by norm_num [halfS], Or.inr ⟨by norm_num [halfS], Or.inr ⟨by norm_num [halfS], rfl⟩⟩⟩)
        simp only [Fin.sum_univ_six, quadBasis] at this; linarith
      apply hq; funext i
      match i with
      | ⟨0, _⟩ => dsimp; linarith
      | ⟨1, _⟩ => dsimp; linarith
      | ⟨2, _⟩ => dsimp; linarith
      | ⟨3, _⟩ => dsimp; linarith
      | ⟨4, _⟩ => dsimp; linarith
      | ⟨5, _⟩ => dsimp; linarith

/-! ## B16: Directly identifying the unknown biophysical mixing matrix M -/

/-- B16a (Perturbation calibration): Two selective perturbations shifting latent
states by (Δu₁, 0) and (0, Δv₂) uniquely recover the exact cross-talk ratios
γR/βA and γA/βR of M, and inverting the resulting normalized matrix restores
unmixed latent coordinates up to positive scaling. -/
theorem perturbation_identifies_mixing_columns
    (βA γA γR βR Δu₁ Δv₂ : ℝ)
    (hβA : βA ≠ 0) (hβR : βR ≠ 0) (hdu : Δu₁ ≠ 0) (hdv : Δv₂ ≠ 0)
    (hdet : βA * βR - γA * γR ≠ 0) :
    let dA1 := βA * Δu₁
    let dR1 := γR * Δu₁
    let dA2 := γA * Δv₂
    let dR2 := βR * Δv₂
    let kR := dR1 / dA1
    let kA := dA2 / dR2
    kR = γR / βA ∧
    kA = γA / βR ∧
    1 - kA * kR ≠ 0 ∧
    ∀ u v : ℝ,
      let a := βA * u + γA * v
      let r := γR * u + βR * v
      (a - kA * r) / (1 - kA * kR) = βA * u ∧
      (r - kR * a) / (1 - kA * kR) = βR * v := by
  dsimp only
  have hkR : γR * Δu₁ / (βA * Δu₁) = γR / βA := by field_simp [hβA, hdu]
  have hkA : γA * Δv₂ / (βR * Δv₂) = γA / βR := by field_simp [hβR, hdv]
  have h1 : 1 - (γA * Δv₂ / (βR * Δv₂)) * (γR * Δu₁ / (βA * Δu₁)) ≠ 0 := by
    rw [hkR, hkA]
    have hprod : 1 - γA / βR * (γR / βA) = (βA * βR - γA * γR) / (βA * βR) := by
      field_simp [hβA, hβR]
    rw [hprod]
    exact div_ne_zero hdet (mul_ne_zero hβA hβR)
  refine ⟨hkR, hkA, h1, fun u v => ?_⟩
  rw [hkR, hkA]
  have h1' : 1 - γA / βR * (γR / βA) ≠ 0 := by rw [← hkR, ← hkA]; exact h1
  constructor
  · rw [div_eq_iff h1']; field_simp [hβA, hβR]; ring
  · rw [div_eq_iff h1']; field_simp [hβA, hβR]; ring

/-- B16b (Algebraic ray recovery of M from the H₆ nullvector): For the quadratic
part (q₃, q₄, q₅) of the H₆ nullvector induced by an invertible mixing matrix M
with βA ≠ 0 and βR ≠ 0, the two column slopes s₁ = γR / βA and s₂ = γA / βR
are the EXACT roots of the reciprocal quadratic forms q₅ s₁² + q₄ s₁ + q₃ = 0
and q₃ s₂² + q₄ s₂ + q₅ = 0. -/
theorem nullvector_recovers_mixing_slopes
    (βA γA γR βR : ℝ) (hβA : βA ≠ 0) (hβR : βR ≠ 0) (hdet : βA * βR - γA * γR ≠ 0) :
    let d := βA * βR - γA * γR
    let q3 := (βR / d) * (-γR / d)
    let q4 := (βR / d) * (βA / d) + (-γA / d) * (-γR / d)
    let q5 := (-γA / d) * (βA / d)
    q5 * (γR / βA)^2 + q4 * (γR / βA) + q3 = 0 ∧
    q3 * (γA / βR)^2 + q4 * (γA / βR) + q5 = 0 ∧
    q4^2 - 4 * q3 * q5 = 1 / d^2 := by
  dsimp only
  set d := βA * βR - γA * γR
  have hd : d ≠ 0 := hdet
  refine ⟨?_, ?_, ?_⟩
  · field_simp [hβA, hd]; ring
  · field_simp [hβR, hd]; ring
  · have hq : ((βR / d) * (βA / d) + (-γA / d) * (-γR / d))^2 -
        4 * ((βR / d) * (-γR / d)) * ((-γA / d) * (βA / d)) =
        (βA * βR - γA * γR)^2 / d^4 := by field_simp [hd]; ring
    rw [hq, show βA * βR - γA * γR = d from rfl]
    field_simp [hd]

end CardiacResearch.Mech
