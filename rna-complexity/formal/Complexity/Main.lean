import Complexity.Compile

/-!
# Main theorems

For each design problem the file proves that satisfiability of a 3-CNF formula
is equivalent to designability of an explicit target (`completeness` and
`soundness`), bounds the size of the target and the running time of the
reduction, and combines this with membership in NP.

NP-completeness of 3-SAT itself is the classical theorem of Cook, Levin and
Karp; it is not formalized here.  `NPComplete v` contains exactly the data that
turn it into NP-completeness of the design problem `v`.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA Tick

attribute [-simp] RNA.Nucleotide.comp

/-- Parameters for `θ = 0`: clusters of three sites. -/
def P0 : Par := ⟨3, 0, false⟩

/-- Parameters for `θ ≥ 1`: spaced clusters on both sides and filler hairpins. -/
def Pθ (θ : ℕ) : Par := ⟨clen θ (θ + 3), θ, true⟩

/-! ### Not-all-equal formulas -/

theorem nae_soundness {v : Variant} {P : Par} {k : ℕ} (h : Base v.model P.fill)
    (hl : P.l = clen v.model.θ k) (hk : 3 ≤ k) (hkθ : v.model.θ ≤ k) (hr : v.model.θ ≤ P.r) (p : ℕ)
    (φ : NAE3) (hy : Yes v (reduce P p φ)) : φ.Sat := by
  obtain ⟨w, _, hd⟩ := (yes_iff v _).1 hy
  exact sound h hl hk hkθ hr p φ hd

theorem nae_completeness {m : Model} {ω : ℕ} (hm : Adm m ω) {P : Par} (hl : m.θ ≤ P.l)
    (hf : P.fill = true → 1 ≤ m.θ) (φ : NAE3) (hs : φ.Sat) : Yes (free m) (reduce P 0 φ) := by
  obtain ⟨a, ha⟩ := hs
  exact (yes_iff _ _).2 ⟨_, trivial, complete hm hl hf (Or.inr rfl) φ ha⟩

/-- Strict Watson--Crick model with isolated pairs. -/
theorem nae_wc (φ : NAE3) : φ.Sat ↔ Yes (free (wc 0)) (reduce P0 0 φ) :=
  ⟨nae_completeness (adm_wc 0) (Nat.zero_le _) (by simp [P0]) φ,
    nae_soundness (k := 3) (Or.inl ⟨rfl, rfl, by simp [W0, free, wc]⟩) rfl le_rfl (Nat.zero_le _)
      le_rfl 0 φ⟩

/-- Unit wobble model. -/
theorem nae_unit (φ : NAE3) : φ.Sat ↔ Yes (free unitGU) (reduce P0 0 φ) :=
  ⟨nae_completeness adm_unit (Nat.zero_le _) (by simp [P0]) φ,
    nae_soundness (k := 3) (Or.inl ⟨rfl, rfl, by simp [W0, free, unitGU]⟩) rfl le_rfl (Nat.zero_le _)
      le_rfl 0 φ⟩

/-- Weighted wobble model. -/
theorem nae_weighted (φ : NAE3) : φ.Sat ↔ Yes (free weightedGU) (reduce P0 0 φ) :=
  ⟨nae_completeness adm_weighted (Nat.zero_le _) (by simp [P0]) φ,
    nae_soundness (k := 3) (Or.inl ⟨rfl, rfl, by simp [W0, free, weightedGU]⟩) rfl le_rfl
      (Nat.zero_le _) le_rfl 0 φ⟩

/-- Watson--Crick model with minimum span `θ ≥ 1`. -/
theorem nae_hairpin (θ : ℕ) (hθ : 1 ≤ θ) (φ : NAE3) :
    φ.Sat ↔ Yes (free (wc θ)) (reduce (Pθ θ) 0 φ) :=
  ⟨nae_completeness (adm_wc θ) (by show θ ≤ clen θ (θ + 3); unfold clen; omega) (fun _ => hθ) φ,
    nae_soundness (k := θ + 3) (Or.inr ⟨rfl, rfl⟩) rfl (by omega) (by show θ ≤ θ + 3; omega) le_rfl 0 φ⟩

/-- Watson--Crick model with GC content and run constraints. -/
theorem nae_balanced (φ : NAE3) : φ.Sat ↔ Yes balancedWC (reduceBal φ) := by
  constructor
  · rintro ⟨a, ha⟩
    have hd := complete (p := padNum (reduce P4 0 φ).length) (adm_wc 0) (P := P4) (Nat.zero_le _)
      (by simp [P4]) (Or.inl rfl) φ ha
    obtain ⟨R, hR⟩ := φ.spine_dot
    have he := φ.spineL_erase a
    have hL : ∃ R', φ.spineL a = .dot R' := by
      rw [hR] at he
      cases h : φ.spineL a with
      | nil => rw [h] at he; simp [LLn.erase] at he
      | dot R' => exact ⟨R', rfl⟩
      | br o s u d R' => rw [h] at he; simp [LLn.erase] at he
    obtain ⟨R', hR'⟩ := hL
    have hb := balanced_final hR' (by rw [he]; exact φ.alt_spine)
    have hn : (whole P4 .C (φ.spineL a)).word.length = (reduce P4 0 φ).length := by
      rw [← FT.length_str, ← final_str P4 0 he]; rfl
    rw [hn] at hb
    exact (yes_iff _ _).2 ⟨_, hb, hd⟩
  · exact nae_soundness (v := balancedWC) (P := P4) (k := 3)
      (Or.inl ⟨rfl, rfl, by simp [W0, balancedWC, wc]⟩) rfl le_rfl (Nat.zero_le _) (Nat.zero_le _) _ φ

/-! ### 3-SAT -/

/-- **Completeness and soundness, isolated pairs.** -/
theorem completeness_isolated (φ : SAT3) (h : φ.Sat) : Yes (free (wc 0)) (φ.redM P0).val := by
  rw [φ.redM_val]; exact (nae_wc _).1 (φ.sat_iff_nae.1 h)

theorem soundness_isolated (φ : SAT3) (h : Yes (free (wc 0)) (φ.redM P0).val) : φ.Sat := by
  rw [φ.redM_val] at h; exact φ.sat_iff_nae.2 ((nae_wc _).2 h)

/-- **Completeness and soundness, minimum span `θ ≥ 1`.** -/
theorem completeness_hairpin (θ : ℕ) (hθ : 1 ≤ θ) (φ : SAT3) (h : φ.Sat) :
    Yes (free (wc θ)) (φ.redM (Pθ θ)).val := by
  rw [φ.redM_val]; exact (nae_hairpin θ hθ _).1 (φ.sat_iff_nae.1 h)

theorem soundness_hairpin (θ : ℕ) (hθ : 1 ≤ θ) (φ : SAT3)
    (h : Yes (free (wc θ)) (φ.redM (Pθ θ)).val) : φ.Sat := by
  rw [φ.redM_val] at h; exact φ.sat_iff_nae.2 ((nae_hairpin θ hθ _).2 h)

/-- **Completeness and soundness, unit wobble model.** -/
theorem completeness_unit (φ : SAT3) (h : φ.Sat) : Yes (free unitGU) (φ.redM P0).val := by
  rw [φ.redM_val]; exact (nae_unit _).1 (φ.sat_iff_nae.1 h)

theorem soundness_unit (φ : SAT3) (h : Yes (free unitGU) (φ.redM P0).val) : φ.Sat := by
  rw [φ.redM_val] at h; exact φ.sat_iff_nae.2 ((nae_unit _).2 h)

/-- **Completeness and soundness, weighted wobble model.** -/
theorem completeness_weighted (φ : SAT3) (h : φ.Sat) : Yes (free weightedGU) (φ.redM P0).val := by
  rw [φ.redM_val]; exact (nae_weighted _).1 (φ.sat_iff_nae.1 h)

theorem soundness_weighted (φ : SAT3) (h : Yes (free weightedGU) (φ.redM P0).val) : φ.Sat := by
  rw [φ.redM_val] at h; exact φ.sat_iff_nae.2 ((nae_weighted _).2 h)

/-- **Completeness and soundness, balanced composition.** -/
theorem completeness_balanced (φ : SAT3) (h : φ.Sat) : Yes balancedWC φ.redBalM.val := by
  rw [φ.redBalM_val]; exact (nae_balanced _).1 (φ.sat_iff_nae.1 h)

theorem soundness_balanced (φ : SAT3) (h : Yes balancedWC φ.redBalM.val) : φ.Sat := by
  rw [φ.redBalM_val] at h; exact φ.sat_iff_nae.2 ((nae_balanced _).2 h)

/-! ### NP-completeness -/

/-- A verifier with a polynomial step bound, and a polynomial-time many-one reduction from 3-SAT. -/
structure NPComplete (v : Variant) where
  /-- The verifier: input `t`, witness `w`. -/
  ver : List Nucleotide → List Br → Tick Bool
  ver_correct : ∀ t, Yes v t ↔ ∃ w, w.length = t.length ∧ (ver w t).val = true
  ver_steps : ∀ t w, w.length = t.length → (ver w t).steps ≤ 100 * (t.length + 1) ^ 3
  /-- The reduction. -/
  red : SAT3 → Tick (List Br)
  red_correct : ∀ φ, φ.Sat ↔ Yes v (red φ).val
  /-- Constants of the polynomial bounds. -/
  c : ℕ
  red_steps : ∀ φ, (red φ).steps ≤ c * (φ.size + 1) ^ 3
  red_length : ∀ φ, (red φ).val.length ≤ c * (φ.size + 1) ^ 2

/-- Constructor from the parts proved above. -/
def NPComplete.mk' {v : Variant} (T : Test v.ok) (P : Par)
    (h : ∀ φ : SAT3, φ.Sat ↔ Yes v (φ.redM P).val) : NPComplete v where
  ver := verify v T
  ver_correct t := (in_NP v T t).1
  ver_steps t := (in_NP v T t).2
  red φ := φ.redM P
  red_correct := h
  c := 16000000 * P.cst
  red_steps φ := φ.redM_steps P
  red_length φ := by
    rw [φ.redM_val]
    refine (φ.red_len P).trans (Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ (by omega)))

/-- **Isolated pairs** (Watson--Crick, `θ = 0`). -/
def isolated_NPComplete : NPComplete (free (wc 0)) :=
  .mk' (freeTest _) P0 fun φ => ⟨completeness_isolated φ, soundness_isolated φ⟩

/-- **Minimum hairpin span** (Watson--Crick, every `θ ≥ 1`). -/
def hairpin_NPComplete (θ : ℕ) (hθ : 1 ≤ θ) : NPComplete (free (wc θ)) :=
  .mk' (freeTest _) (Pθ θ) fun φ => ⟨completeness_hairpin θ hθ φ, soundness_hairpin θ hθ φ⟩

/-- **Unit wobble model.** -/
def unit_NPComplete : NPComplete (free unitGU) :=
  .mk' (freeTest _) P0 fun φ => ⟨completeness_unit φ, soundness_unit φ⟩

/-- **Weighted wobble model.** -/
def weighted_NPComplete : NPComplete (free weightedGU) :=
  .mk' (freeTest _) P0 fun φ => ⟨completeness_weighted φ, soundness_weighted φ⟩

/-- **Balanced composition.** -/
def balanced_NPComplete : NPComplete balancedWC where
  ver := verify balancedWC balancedTest
  ver_correct t := (in_NP _ balancedTest t).1
  ver_steps t := (in_NP _ balancedTest t).2
  red φ := φ.redBalM
  red_correct φ := ⟨completeness_balanced φ, soundness_balanced φ⟩
  c := 600000000
  red_steps φ := φ.redBalM_steps
  red_length φ := by
    rw [φ.redBalM_val]
    exact φ.redBal_len.trans (Nat.mul_le_mul_right _ (by omega))

/-- The isolated-pair problem in terms of `RNA.Designable`. -/
theorem isolated_designable (φ : SAT3) : φ.Sat ↔
    ∃ T : SecondaryStructure (φ.redM P0).val.length, str T = (φ.redM P0).val ∧ RNA.Designable T := by
  rw [isolated_NPComplete.red_correct φ]
  show Yes (free (wc 0)) (φ.redM P0).val ↔ _
  constructor
  · rintro ⟨T, hT, w, _, hd⟩
    exact ⟨T, hT, w, (designs_wc_iff w T).1 hd⟩
  · rintro ⟨T, hT, w, hd⟩
    exact ⟨T, hT, w, trivial, (designs_wc_iff w T).2 hd⟩

end RNAComplexity
