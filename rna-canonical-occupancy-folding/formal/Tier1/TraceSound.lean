/-
The traceback returns an optimal structure, in cubic time.

* `zuker_fold_exact`: `zukerFold w` is a secondary structure of `w` with free energy `zukerMFE w`.
* `zukerFoldB_exact`: the same for a bound `B` on interior loops.
* `zukerFold_steps`: tables and traceback together make at most `1130 (n + 1) ^ 3` steps.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Zuker
import Tier1.Trace
set_option linter.unusedSectionVars false
namespace Tier1
open Turner (Base SS site)
open FullTurner Finset Tick

/-! ## Search loops -/

theorem findM_some {p : Nat → Bool} : ∀ {c k m : Nat}, (findM p c k).val = some m → k ≤ m ∧ m < k + c ∧ p m = true
  | 0, k, m, h => by simp [findM] at h
  | c + 1, k, m, h => by
    simp only [findM, val_bind] at h
    split at h
    · rename_i hp
      simp only [val_pure, Option.some.injEq] at h
      subst h; exact ⟨le_rfl, by omega, hp⟩
    · have := findM_some h; exact ⟨by omega, by omega, this.2.2⟩

theorem findM_none {p : Nat → Bool} : ∀ {c k : Nat}, (findM p c k).val = none → ∀ m, k ≤ m → m < k + c → p m = false
  | 0, k, _, m, h1, h2 => by omega
  | c + 1, k, h, m, h1, h2 => by
    simp only [findM, val_bind] at h
    split at h
    · simp at h
    · rename_i hp
      rcases Nat.eq_or_lt_of_le h1 with rfl | h3
      · simpa using hp
      · exact findM_none h m h3 (by omega)

theorem find2_some {p : Nat → Nat → Bool} : ∀ {c k s a : Nat}, (find2 p c k).val = some (s, a) →
    k ≤ s ∧ s < k + c ∧ a ≤ s ∧ p s a = true
  | 0, k, s, a, h => by simp [find2] at h
  | c + 1, k, s, a, h => by
    simp only [find2, val_bind] at h
    split at h
    · rename_i m hm
      simp only [val_pure, Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl⟩ := h
      have := findM_some hm
      exact ⟨le_rfl, by omega, by omega, this.2.2⟩
    · have := find2_some h; exact ⟨by omega, by omega, this.2.2⟩

theorem find2_none {p : Nat → Nat → Bool} : ∀ {c k : Nat}, (find2 p c k).val = none →
    ∀ s a, k ≤ s → s < k + c → a ≤ s → p s a = false
  | 0, k, _, s, a, h1, h2, _ => by omega
  | c + 1, k, h, s, a, h1, h2, h3 => by
    simp only [find2, val_bind] at h
    split at h
    · simp at h
    · rename_i hm
      rcases Nat.eq_or_lt_of_le h1 with rfl | h4
      · exact findM_none hm a (by omega) (by omega)
      · exact find2_none h s a h4 (by omega) h3

/-! ## Correctness -/

section Sound
variable {R : Type} [CommSemiring R] [DecidableEq R]

/-- A sum is one of its terms, or zero. -/
theorem sel_sum (sel : ∀ x y : R, x + y = x ∨ x + y = y) {ι : Type} [DecidableEq ι] (s : Finset ι) (f : ι → R) :
    ∑ a ∈ s, f a = 0 ∨ ∃ a ∈ s, ∑ b ∈ s, f b = f a := by
  induction s using Finset.induction_on with
  | empty => left; simp
  | insert a s ha ih =>
    rw [Finset.sum_insert ha]
    rcases sel (f a) (∑ b ∈ s, f b) with h | h
    · right; exact ⟨a, mem_insert_self a s, h⟩
    · rcases ih with h0 | ⟨b, hb, h1⟩
      · left; rw [h, h0]
      · right; exact ⟨b, mem_insert_of_mem hb, by rw [h, h1]⟩

theorem D.size_bump (x : D .M1) : x.bump.size = x.size + 1 := by cases x; simp only [D.bump, D.size]; omega
theorem D.size_mDot : (m : D .M) → m.mDot.size = m.size + 1
  | .first u x => by simp only [D.mDot, D.size]; omega
  | .snoc m x => by simp only [D.mDot, D.size, D.size_mDot m]; omega

variable {A : Weights R} {B : Nat}

theorem D.wt_bump (x : D .M1) (i : Nat) : x.bump.wt A B i = A.mlUnp * x.wt A B i := by
  cases x; simp only [D.bump, D.wt, pow_succ]; ring

theorem D.wt_mDot : (m : D .M) → (i : Nat) → m.mDot.wt A B i = A.mlUnp * m.wt A B (i + 1)
  | .first u x, i => by
    simp only [D.mDot, D.wt, pow_succ]; rw [show i + (u + 1) = i + 1 + u by omega]; ring
  | .snoc m x, i => by
    simp only [D.mDot, D.wt, D.size_mDot, D.wt_mDot m i]; rw [show i + (m.size + 1) = i + 1 + m.size by omega]; ring

theorem interP_eq (i j a b : Nat) : interP (Ops.ofR R) A i j a b = A.inter i j a b := rfl

variable {n : Nat} {T : Tab R}

/-- The tables contain the exact values. -/
structure Exact (A : Weights R) (n B : Nat) (T : Tab R) : Prop where
  V : ∀ i j, i ≤ n → j ≤ n → look (Ops.ofR R) n T.V i j = zV A B i j
  M1 : ∀ i j, i ≤ n → j ≤ n → look (Ops.ofR R) n T.M1 i j = zM1 A B i j
  M0 : ∀ i j, i ≤ n → j ≤ n → look (Ops.ofR R) n T.M0 i j = zM0 A B i j
  M : ∀ i j, i ≤ n → j ≤ n → look (Ops.ofR R) n T.M i j = zM A B i j

theorem trace_spec (sel : ∀ x y : R, x + y = x ∨ x + y = y) (hT : Exact A n B T) : ∀ f,
    (∀ i j, i < j → j ≤ n → 4 * (j - i) < f + 1 → zV A B i j ≠ 0 →
      (traceV (Ops.ofR R) A n B T f i j).val.size = j - i - 1 ∧ (traceV (Ops.ofR R) A n B T f i j).val.wt A B i = zV A B i j) ∧
    (∀ i e, i ≤ n → e ≤ n → 4 * (e - i) + 1 < f + 1 → zM1 A B i e ≠ 0 →
      (traceM1 (Ops.ofR R) A n B T f i e).val.size = e - i ∧ (traceM1 (Ops.ofR R) A n B T f i e).val.wt A B i = zM1 A B i e) ∧
    (∀ i e, i ≤ n → e ≤ n → 4 * (e - i) + 2 < f + 1 → zM0 A B i e ≠ 0 →
      (traceM0 (Ops.ofR R) A n B T f i e).val.size = e - i ∧ (traceM0 (Ops.ofR R) A n B T f i e).val.wt A B i = zM0 A B i e) ∧
    (∀ i e, i ≤ n → e ≤ n → 4 * (e - i) + 3 < f + 1 → zM A B i e ≠ 0 →
      (traceM (Ops.ofR R) A n B T f i e).val.size = e - i ∧ (traceM (Ops.ofR R) A n B T f i e).val.wt A B i = zM A B i e) := by
  intro f
  have hR := rec_trees A B
  induction f with
  | zero => exact ⟨fun _ _ _ _ h => by omega, fun _ _ _ _ h => by omega, fun _ _ _ _ h => by omega, fun _ _ _ _ h => by omega⟩
  | succ f ih =>
    obtain ⟨ihV, ihM1, ihM0, ihM⟩ := ih
    refine ⟨?_, ?_, ?_, ?_⟩
    · intro i j hij hj hf hne
      have hp : A.pair i j = true := by
        by_contra hp
        exact hne (hR.V_zero i j fun h => hp h.2)
      simp only [traceV, val_bind]
      rw [hT.V i j (by omega) hj]
      split
      · rename_i hh
        simp only [val_pure, D.size, D.wt, true_and]
        rw [show i + (j - i - 1) + 1 = j by omega, ite_eq_left hp, hh]
      · rename_i hh
        simp only [val_bind]
        split
        · rename_i s a hs
          obtain ⟨_, h1, h2, h3⟩ := find2_some hs
          have hk : look (Ops.ofR R) n T.V (i + 1 + a) (j - 1 - (s - a)) = zV A B (i + 1 + a) (j - 1 - (s - a)) :=
            hT.V _ _ (by omega) (by omega)
          have h3 := of_decide_eq_true h3
          rw [hk, interP_eq] at h3
          have h3 : zV A B i j = A.inter i j a (s - a) * zV A B (i + 1 + a) (j - 1 - (s - a)) := h3
          obtain ⟨h4, h5⟩ := ihV (i + 1 + a) (j - 1 - (s - a)) (by omega) (by omega) (by omega) (by
            intro h0; rw [h0, mul_zero] at h3; exact hne h3)
          simp only [val_bind, val_pure, D.size, D.wt, h4, h5]
          refine ⟨by omega, ?_⟩
          rw [show i + (a + (j - 1 - (s - a) - (i + 1 + a) - 1 + 2) + (s - a)) + 1 = j by omega,
            ite_eq_left ⟨hp, by omega⟩, ← h3]
        · rename_i hs
          have hnone := find2_none hs
          simp only [val_bind]
          have hV := hR.V_pair i j hij hp
          have e1 : ∀ s ∈ range (min (B + 1) (j - i - 2)), ∀ a ∈ range (s + 1),
              zV A B i j ≠ A.inter i j a (s - a) * zV A B (i + 1 + a) (j - 1 - (s - a)) := by
            intro s hs a ha h
            rw [mem_range] at hs ha
            have := hnone s a (by omega) (by omega) (by omega)
            rw [hT.V _ _ (by omega) (by omega), interP_eq] at this
            exact of_decide_eq_false this h
          have key : zV A B i j = A.mlClose i j * ∑ k ∈ Ico (i + 1 + 1) j, zM A B (i + 1) k * zM1 A B k j := by
            rcases sel (A.hairpin i j + ∑ s ∈ range (min (B + 1) (j - i - 2)), ∑ a ∈ range (s + 1),
              A.inter i j a (s - a) * zV A B (i + 1 + a) (j - 1 - (s - a)))
              (A.mlClose i j * ∑ k ∈ Ico (i + 1 + 1) j, zM A B (i + 1) k * zM1 A B k j) with h | h
            · rw [h] at hV
              rcases sel (A.hairpin i j) (∑ s ∈ range (min (B + 1) (j - i - 2)), ∑ a ∈ range (s + 1),
                A.inter i j a (s - a) * zV A B (i + 1 + a) (j - 1 - (s - a))) with h' | h'
              · rw [h'] at hV; exact absurd hV hh
              · rw [h'] at hV
                rcases sel_sum sel (range (min (B + 1) (j - i - 2))) (fun s => ∑ a ∈ range (s + 1),
                  A.inter i j a (s - a) * zV A B (i + 1 + a) (j - 1 - (s - a))) with h0 | ⟨s, hs, h1⟩
                · rw [h0] at hV; exact absurd hV hne
                · rw [h1] at hV
                  rcases sel_sum sel (range (s + 1)) (fun a =>
                    A.inter i j a (s - a) * zV A B (i + 1 + a) (j - 1 - (s - a))) with h0 | ⟨a, ha, h2⟩
                  · rw [h0] at hV; exact absurd hV hne
                  · rw [h2] at hV; exact absurd hV (e1 s hs a ha)
            · rw [h] at hV; exact hV
          rw [Finset.mul_sum] at key
          obtain ⟨k, hk, hkey⟩ : ∃ k ∈ Ico (i + 1 + 1) j, zV A B i j = A.mlClose i j * (zM A B (i + 1) k * zM1 A B k j) := by
            rcases sel_sum sel (Ico (i + 1 + 1) j) (fun k => A.mlClose i j * (zM A B (i + 1) k * zM1 A B k j)) with h0 | ⟨k, hk, h1⟩
            · rw [h0] at key; exact absurd key hne
            · exact ⟨k, hk, key.trans h1⟩
          rw [mem_Ico] at hk
          split
          · rename_i m hm
            obtain ⟨g1, g2, g3⟩ := findM_some hm
            have g3 := of_decide_eq_true g3
            rw [hT.M _ _ (by omega) (by omega), hT.M1 _ _ (by omega) (by omega)] at g3
            have g3 : zV A B i j = A.mlClose i j * (zM A B (i + 1) m * zM1 A B m j) := g3
            obtain ⟨a1, a2⟩ := ihM (i + 1) m (by omega) (by omega) (by omega) (by
              intro h0; rw [h0, zero_mul, mul_zero] at g3; exact hne g3)
            obtain ⟨b1, b2⟩ := ihM1 m j (by omega) (by omega) (by omega) (by
              intro h0; rw [h0, mul_zero, mul_zero] at g3; exact hne g3)
            simp only [val_bind, val_pure, D.size, D.wt, a1, a2, b1]
            refine ⟨by omega, ?_⟩
            rw [show i + 1 + (m - (i + 1)) = m by omega, b2,
              show i + (m - (i + 1) + (j - m)) + 1 = j by omega, ite_eq_left hp, ← g3]
          · rename_i hm
            have := findM_none hm k (by omega) (by omega)
            rw [hT.M _ _ (by omega) (by omega), hT.M1 _ _ (by omega) (by omega)] at this
            exact absurd hkey (of_decide_eq_false this)
    · intro i e hi he hf hne
      have hie : i + 1 < e := by
        by_contra h
        exact hne (hR.M1_zero i e (by omega))
      obtain ⟨e, rfl⟩ : ∃ e', e = e' + 1 := ⟨e - 1, by omega⟩
      have hs := hR.M1_step i e (by omega)
      simp only [traceM1, val_bind, Nat.add_sub_cancel]
      rw [ite_eq_right (by omega), hT.M1 _ _ hi he, hT.V _ _ hi (by omega)]
      split
      · rename_i h
        have h : zM1 A B i (e + 1) = A.mlBranch i e * zV A B i e := h
        obtain ⟨a1, a2⟩ := ihV i e (by omega) (by omega) (by omega) (by
          intro h0; rw [h0, mul_zero] at h; exact hne h)
        simp only [val_bind, val_pure, D.size, D.wt, a1, a2, pow_zero, mul_one]
        refine ⟨by omega, ?_⟩
        rw [show i + (e - i - 1) + 1 = e by omega, ← h]
      · rename_i h
        have h' : zM1 A B i (e + 1) = A.mlUnp * zM1 A B i e := by
          rcases sel (A.mlBranch i e * zV A B i e) (A.mlUnp * zM1 A B i e) with g | g
          · rw [g] at hs; exact absurd hs h
          · rw [g] at hs; exact hs
        obtain ⟨a1, a2⟩ := ihM1 i e hi (by omega) (by omega) (by
          intro h0; rw [h0, mul_zero] at h'; exact hne h')
        simp only [val_bind, val_pure, D.size_bump, D.wt_bump, a1, a2, ← h', and_true]
        omega
    · intro i e hi he hf hne
      have hie : i < e := by
        by_contra h
        exact hne (hR.M0_zero i e (by omega))
      have hs := hR.M0_step i e hie
      simp only [traceM0, val_bind]
      rw [ite_eq_right (by omega), hT.M0 _ _ hi he, hT.M1 _ _ hi he]
      split
      · rename_i h
        obtain ⟨a1, a2⟩ := ihM1 i e hi he (by omega) (by rw [← h]; exact hne)
        simp only [val_bind, val_pure, D.size, D.wt, a1, pow_zero, one_mul, Nat.add_zero, a2, h, Nat.zero_add, and_self]
      · rename_i h
        have h' : zM0 A B i e = A.mlUnp * zM0 A B (i + 1) e := by
          rcases sel (zM1 A B i e) (A.mlUnp * zM0 A B (i + 1) e) with g | g
          · rw [g] at hs; exact absurd hs h
          · rw [g] at hs; exact hs
        obtain ⟨a1, a2⟩ := ihM0 (i + 1) e (by omega) he (by omega) (by
          intro h0; rw [h0, mul_zero] at h'; exact hne h')
        simp only [val_bind, val_pure, D.size_mDot, D.wt_mDot, a1, a2, ← h', and_true]
        omega
    · intro i e hi he hf hne
      have hie : i < e := by
        by_contra h
        exact hne (hR.M_zero i e (by omega))
      have hs := hR.M_step i e hie
      simp only [traceM, val_bind]
      rw [hT.M _ _ hi he, hT.M0 _ _ hi he]
      split
      · rename_i h
        obtain ⟨a1, a2⟩ := ihM0 i e hi he (by omega) (by rw [← h]; exact hne)
        exact ⟨a1, a2.trans h.symm⟩
      · rename_i h
        have h' : zM A B i e = ∑ k ∈ Ico (i + 1) e, zM A B i k * zM1 A B k e := by
          rcases sel (zM0 A B i e) (∑ k ∈ Ico (i + 1) e, zM A B i k * zM1 A B k e) with g | g
          · rw [g] at hs; exact absurd hs h
          · rw [g] at hs; exact hs
        obtain ⟨k, hk, hkey⟩ : ∃ k ∈ Ico (i + 1) e, zM A B i e = zM A B i k * zM1 A B k e := by
          rcases sel_sum sel (Ico (i + 1) e) (fun k => zM A B i k * zM1 A B k e) with h0 | ⟨k, hk, h1⟩
          · rw [h0] at h'; exact absurd h' hne
          · exact ⟨k, hk, h'.trans h1⟩
        rw [mem_Ico] at hk
        simp only [val_bind]
        split
        · rename_i m hm
          obtain ⟨g1, g2, g3⟩ := findM_some hm
          have g3 := of_decide_eq_true g3
          rw [hT.M _ _ (by omega) (by omega), hT.M1 _ _ (by omega) (by omega)] at g3
          have g3 : zM A B i e = zM A B i m * zM1 A B m e := g3
          obtain ⟨a1, a2⟩ := ihM i m (by omega) (by omega) (by omega) (by
            intro h0; rw [h0, zero_mul] at g3; exact hne g3)
          obtain ⟨b1, b2⟩ := ihM1 m e (by omega) (by omega) (by omega) (by
            intro h0; rw [h0, mul_zero] at g3; exact hne g3)
          simp only [val_bind, val_pure, D.size, D.wt, a1, a2, b1]
          refine ⟨by omega, ?_⟩
          rw [show i + (m - i) = m by omega, b2, ← g3]
        · rename_i hm
          have := findM_none hm k (by omega) (by omega)
          rw [hT.M _ _ (by omega) (by omega), hT.M1 _ _ (by omega) (by omega)] at this
          exact absurd hkey (of_decide_eq_false this)

theorem traceW_spec (sel : ∀ x y : R, x + y = x ∨ x + y = y) (hT : Exact A n B T) {W : Array R}
    (hW : ∀ e, e ≤ n → W.getD e (Ops.ofR R).zero = zW A B e) {g : Nat} (hg : 4 * n < g + 1) : ∀ f e, e ≤ n → e < f →
    zW A B e ≠ 0 → (traceW (Ops.ofR R) A n B T W g f e).val.size = e ∧
      (traceW (Ops.ofR R) A n B T W g f e).val.wt A B 0 = zW A B e
  | 0, e, _, h, _ => by omega
  | f + 1, 0, _, _, _ => by
    simp only [traceW, val_bind, val_pure, D.size, D.wt, true_and]
    exact zW_zero.symm
  | f + 1, e + 1, he, hf, hne => by
    have hs := zW_step (A := A) (B := B) e
    simp only [traceW, val_bind]
    rw [hW (e + 1) he, hW e (by omega)]
    split
    · rename_i h
      obtain ⟨a1, a2⟩ := traceW_spec sel hT hW hg f e (by omega) (by omega) (by rw [← h]; exact hne)
      simp only [val_bind, val_pure, D.size, D.wt, a1, a2, h, and_self]
    · rename_i h
      have h' : zW A B (e + 1) = ∑ i ∈ range e, zW A B i * (A.ext i e * zV A B i e) := by
        rcases sel (zW A B e) (∑ i ∈ range e, zW A B i * (A.ext i e * zV A B i e)) with g | g
        · rw [g] at hs; exact absurd hs h
        · rw [g] at hs; exact hs
      obtain ⟨k, hk, hkey⟩ : ∃ k ∈ range e, zW A B (e + 1) = zW A B k * (A.ext k e * zV A B k e) := by
        rcases sel_sum sel (range e) (fun i => zW A B i * (A.ext i e * zV A B i e)) with h0 | ⟨k, hk, h1⟩
        · rw [h0] at h'; exact absurd h' hne
        · exact ⟨k, hk, h'.trans h1⟩
      rw [mem_range] at hk
      simp only [val_bind]
      split
      · rename_i i hi
        obtain ⟨_, g2, g3⟩ := findM_some hi
        have g3 := of_decide_eq_true g3
        rw [hW i (by omega), hT.V _ _ (by omega) (by omega)] at g3
        have g3 : zW A B (e + 1) = zW A B i * (A.ext i e * zV A B i e) := g3
        obtain ⟨a1, a2⟩ := traceW_spec sel hT hW hg f i (by omega) (by omega) (by
          intro h0; rw [h0, zero_mul] at g3; exact hne g3)
        obtain ⟨b1, b2⟩ := (trace_spec sel hT g).1 i e (by omega) (by omega) (by omega) (by
          intro h0; rw [h0, mul_zero, mul_zero] at g3; exact hne g3)
        simp only [val_bind, val_pure, D.size, D.wt, a1, a2, b1, Nat.zero_add]
        refine ⟨by omega, ?_⟩
        rw [b2, show i + (e - i - 1) + 1 = e by omega, ← g3]
      · rename_i hi
        have := findM_none hi k (by omega) (by omega)
        rw [hW k (by omega), hT.V _ _ (by omega) (by omega)] at this
        exact absurd hkey (of_decide_eq_false this)

variable (A n B) in
/-- **The traceback finds a derivation that attains the value of the recurrence.** -/
theorem foldM_spec (sel : ∀ x y : R, x + y = x ∨ x + y = y) (hne : zW A B n ≠ 0) :
    (foldM (Ops.ofR R) A n B).val.1 = zW A B n ∧ (foldM (Ops.ofR R) A n B).val.2.size = n ∧
      (foldM (Ops.ofR R) A n B).val.2.wt A B 0 = zW A B n := by
  have hA : WRepr (fun (p x : R) => p = x) A A :=
    ⟨fun _ _ => rfl, fun _ _ => rfl, fun _ _ _ _ => rfl, fun _ => rfl, fun _ => rfl, fun _ _ => rfl, fun _ _ => rfl,
      fun _ _ => rfl, fun _ _ => rfl, rfl, fun _ _ => rfl⟩
  obtain ⟨h1, h2⟩ := fill_rel (n := n) (Ops.of_repr R) hA (rec_trees A B)
  have hT : Exact A n B (fill (Ops.ofR R) A n B).val.1 :=
    ⟨fun i j a b => h1.tV.look (by omega) a b, fun i j a b => h1.t1.look (by omega) a b,
      fun i j a b => h1.t0.look (by omega) a b, fun i j a b => h1.tM.look (by omega) a b⟩
  have hW : ∀ e, e ≤ n → (fill (Ops.ofR R) A n B).val.2.getD e (Ops.ofR R).zero = zW A B e := fun e he => h2 e (by omega)
  have := traceW_spec sel hT hW (g := 4 * n + 4) (by omega) (n + 1) n le_rfl (by omega) hne
  simp only [foldM, val_bind, val_pure]
  exact ⟨hW n le_rfl, this⟩

end Sound

/-! ## Zuker's algorithm with traceback -/

theorem MinPlus.sel (x y : MinPlus) : x + y = x ∨ x + y = y := by
  show Cost.add x y = x ∨ Cost.add x y = y
  rcases x with _ | a
  · right; rfl
  · rcases y with _ | b
    · left; rfl
    · rcases le_total a b with h | h
      · left; simp [Cost.add, min_eq_left h]
      · right; simp [Cost.add, min_eq_right h]

instance : DecidableEq MinPlus := inferInstanceAs (DecidableEq (Option Int))

/-- **Correctness of the traceback for a bound on interior loops.** -/
theorem zukerFoldB_exact (B : Nat) (w : List Base) :
    Compat w (zukerFoldB B w).val.2 ∧ loopsLe B (zukerFoldB B w).val.2 = true ∧
    (zukerFoldB B w).val.1 = some (energy w (zukerFoldB B w).val.2) ∧
    ∀ S, Compat w S → loopsLe B S = true → energy w (zukerFoldB B w).val.2 ≤ energy w S := by
  let A : Weights MinPlus := turnerW MinPlus.of true w
  have hL : FromLoops MinPlus.of (full w) A := turnerW_fromLoops MinPlus.hom_of true w
  have hsum := sum_structures (B := B) MinPlus.hom_of hL w.length
  obtain ⟨S, hS, h1, h2⟩ := MinPlus.sum_of ⟨_, loopsLe_open w B⟩ (energy w)
  have hv : zW A B w.length = MinPlus.of (energy w S) := hsum.trans h1
  have hne : zW A B w.length ≠ 0 := by rw [hv]; exact Option.some_ne_none _
  obtain ⟨a1, a2, a3⟩ := foldM_spec A B w.length MinPlus.sel hne
  have e : (zukerFoldB B w).val = ((foldM (Ops.ofR MinPlus) A w.length B).val.1,
      (foldM (Ops.ofR MinPlus) A w.length B).val.2.toSS) := rfl
  generalize (foldM (Ops.ofR MinPlus) A w.length B).val = r at a1 a2 a3 e
  rw [wt_eq MinPlus.hom_of hL, D.goodSpec (k := .W) r.2 0, D.cost_W, D.valid_W] at a3
  split at a3
  · rename_i hg
    rw [Bool.and_eq_true] at hg
    rw [hv] at a3 a1
    have hE : energy w r.2.toSS = energy w S := Option.some.inj a3
    rw [e]
    refine ⟨⟨by rw [D.size_toSS, a2], hg.1⟩, hg.2, ?_, fun S' b1 b2 => ?_⟩
    · show r.1 = some (energy w r.2.toSS)
      rw [a1, hE]; rfl
    · show energy w r.2.toSS ≤ _
      rw [hE]; exact h2 S' (mem_ensembleB.2 ⟨b1, b2⟩)
  · exact absurd a3.symm hne

/-- **The traceback produces an optimal structure**: `zukerFold w` is a secondary structure of `w`, and its free energy is the
minimum free energy. -/
theorem zuker_fold_exact (w : List Base) : Compat w (zukerFold w) ∧ energy w (zukerFold w) = zukerMFE w := by
  obtain ⟨h1, h2, h3, h4⟩ := zukerFoldB_exact w.length w
  refine ⟨h1, ?_⟩
  obtain ⟨⟨S, g1, g2⟩, g3⟩ := zuker_mfe_exact w
  refine le_antisymm ?_ (g3 ⟨_, h1, rfl⟩)
  rw [← g2]
  exact h4 S g1 (loopsLe_of_size S (le_of_eq g1.1))

/-! ## Running time -/

section Time
variable {P : Type} [DecidableEq P] {O : Ops P} {A : Weights P} {n B : Nat} {T : Tab P}

theorem findM_steps (p : Nat → Bool) : ∀ c k, (findM p c k).steps ≤ 40 * c
  | 0, _ => by simp [findM]
  | c + 1, k => by
    simp only [findM, steps_bind, steps_tick]
    split
    · simp only [steps_pure]; omega
    · have := findM_steps p c (k + 1); omega

theorem find2_steps (p : Nat → Nat → Bool) {m : Nat} : ∀ c k, k + c ≤ m → (find2 p c k).steps ≤ c * (40 * m + 5)
  | 0, _, _ => by simp [find2]
  | c + 1, k, h => by
    simp only [find2, steps_bind, steps_tick]
    have h1 := findM_steps (p k) (k + 1) 0
    rw [Nat.add_mul]
    split
    · simp only [steps_pure]; omega
    · have := find2_steps p (m := m) c (k + 1) (by omega); omega

/-- Cost of one node of the traceback. -/
def nodeCost (n : Nat) : Nat := 110 * (n + 1) ^ 2

theorem node_bound (n : Nat) : 20 + n * (40 * n + 5) + 40 * n ≤ nodeCost n := by
  unfold nodeCost; nlinarith

private theorem node1 {K x y a b : Nat} (hx : x ≤ K) (hy : y ≤ K * a) (h : a + 1 ≤ b) : x + y ≤ K * b := by
  have := Nat.mul_le_mul_left K h
  rw [Nat.mul_add, Nat.mul_one] at this; omega

private theorem node2 {K x y z a b c : Nat} (hx : x ≤ K) (hy : y ≤ K * a) (hz : z ≤ K * b) (h : a + b + 1 ≤ c) :
    x + (y + z) ≤ K * c := node1 hx (by rw [Nat.mul_add]; omega) h

/-- Every node removes at least one site, so the number of nodes is linear. -/
theorem trace_steps : ∀ f,
    (∀ i j, j ≤ n → (traceV O A n B T f i j).steps ≤ nodeCost n * (8 * (j - i) + 1)) ∧
    (∀ i e, i < e → e ≤ n → (traceM1 O A n B T f i e).steps ≤ nodeCost n * (8 * (e - i) - 3)) ∧
    (∀ i e, e ≤ n → (traceM0 O A n B T f i e).steps ≤ nodeCost n * (8 * (e - i) + 1)) ∧
    (∀ i e, e ≤ n → (traceM O A n B T f i e).steps ≤ nodeCost n * (8 * (e - i) + 2)) := by
  have hK := node_bound n
  have hK1 : ∀ {x b : Nat}, x ≤ nodeCost n → 1 ≤ b → x ≤ nodeCost n * b := fun hx hb =>
    hx.trans (by simpa using Nat.mul_le_mul_left (nodeCost n) hb)
  intro f
  induction f with
  | zero =>
    refine ⟨fun i j _ => ?_, fun i e _ _ => ?_, fun i e _ => ?_, fun i e _ => ?_⟩
    · simp [traceV]
    · simp [traceM1]
    · simp [traceM0]
    · simp [traceM]
  | succ f ih =>
    obtain ⟨ihV, ihM1, ihM0, ihM⟩ := ih
    refine ⟨fun i j hj => ?_, fun i e hi he => ?_, fun i e he => ?_, fun i e he => ?_⟩
    · simp only [traceV, steps_bind, steps_tick]
      split
      · simp only [steps_pure]; exact hK1 (by omega) (by omega)
      · simp only [steps_bind]
        generalize hq : find2 _ (min (B + 1) (j - i - 2)) 0 = q
        have c2 : q.steps ≤ n * (40 * n + 5) := by
          rw [← hq]
          exact (find2_steps _ (m := n) _ _ (by omega)).trans (Nat.mul_le_mul_right _ (by omega))
        split
        · rename_i s a hs
          rw [← hq] at hs
          obtain ⟨_, h1, h2, _⟩ := find2_some hs
          simp only [steps_bind, steps_pure, Nat.add_zero]
          rw [← Nat.add_assoc]
          exact node1 (by omega) (ihV _ _ (by omega)) (by omega)
        · simp only [steps_bind]
          generalize hr : findM _ (j - (i + 1 + 1)) (i + 1 + 1) = r
          have c1 : r.steps ≤ 40 * n := by rw [← hr]; exact (findM_steps _ _ _).trans (by omega)
          split
          · rename_i k hk
            rw [← hr] at hk
            obtain ⟨h1, h2, _⟩ := findM_some hk
            simp only [steps_bind, steps_pure, Nat.add_zero]
            rw [← Nat.add_assoc, ← Nat.add_assoc]
            exact node2 (by omega) (ihM _ _ (by omega)) (ihM1 _ _ (by omega) (by omega)) (by omega)
          · simp only [steps_pure]; exact hK1 (by omega) (by omega)
    · simp only [traceM1, steps_bind, steps_tick]
      split
      · simp only [steps_pure]; exact hK1 (by omega) (by omega)
      · split
        · simp only [steps_bind, steps_pure, Nat.add_zero]
          exact node1 (by omega) (ihV _ _ (by omega)) (by omega)
        · simp only [steps_bind, steps_pure, Nat.add_zero]
          exact node1 (by omega) (ihM1 _ _ (by omega) (by omega)) (by omega)
    · simp only [traceM0, steps_bind, steps_tick]
      split
      · simp only [steps_pure]; exact hK1 (by omega) (by omega)
      · split
        · simp only [steps_bind, steps_pure, Nat.add_zero]
          exact node1 (by omega) (ihM1 _ _ (by omega) (by omega)) (by omega)
        · simp only [steps_bind, steps_pure, Nat.add_zero]
          exact node1 (by omega) (ihM0 _ _ (by omega)) (by omega)
    · simp only [traceM, steps_bind, steps_tick]
      split
      · exact node1 (by omega) (ihM0 _ _ (by omega)) (by omega)
      · simp only [steps_bind]
        generalize hr : findM _ (e - (i + 1)) (i + 1) = r
        have c1 : r.steps ≤ 40 * n := by rw [← hr]; exact (findM_steps _ _ _).trans (by omega)
        split
        · rename_i k hk
          rw [← hr] at hk
          obtain ⟨h1, h2, _⟩ := findM_some hk
          simp only [steps_bind, steps_pure, Nat.add_zero]
          rw [← Nat.add_assoc]
          exact node2 (by omega) (ihM _ _ (by omega)) (ihM1 _ _ (by omega) (by omega)) (by omega)
        · simp only [steps_pure]; exact hK1 (by omega) (by omega)

theorem traceW_steps (W : Array P) (g : Nat) : ∀ f e, e ≤ n →
    (traceW O A n B T W g f e).steps ≤ nodeCost n * (8 * e + 1)
  | 0, e, _ => by simp [traceW]
  | f + 1, 0, _ => by
    have hK := node_bound n
    simp only [traceW, steps_bind, steps_tick, steps_pure]; omega
  | f + 1, e + 1, he => by
    have hK := node_bound n
    simp only [traceW, steps_bind, steps_tick]
    split
    · simp only [steps_bind, steps_pure, Nat.add_zero]
      exact node1 (by omega) (traceW_steps W g f e (by omega)) (by omega)
    · simp only [steps_bind]
      generalize hr : findM _ e 0 = r
      have c1 : r.steps ≤ 40 * n := by rw [← hr]; exact (findM_steps _ _ _).trans (by omega)
      split
      · rename_i i hi
        rw [← hr] at hi
        obtain ⟨_, h2, _⟩ := findM_some hi
        simp only [steps_bind, steps_pure, Nat.add_zero]
        rw [← Nat.add_assoc]
        exact node2 (by omega) (traceW_steps W g f i (by omega)) ((trace_steps g).1 i e (by omega)) (by omega)
      · simp only [steps_pure]
        refine (show _ ≤ nodeCost n by omega).trans ?_
        simpa using Nat.mul_le_mul_left (nodeCost n) (show 1 ≤ 8 * (e + 1) + 1 by omega)

/-- Tables and traceback take cubic time. -/
theorem foldM_steps (hB : B ≤ n) : (foldM O A n B).steps ≤ 1120 * (n + 1) ^ 3 := by
  simp only [foldM, steps_bind, steps_tick, steps_pure]
  have h1 := fill_steps (O := O) (A := A) hB
  have h2 := traceW_steps (O := O) (A := A) (B := B) (T := (fill O A n B).val.1) (n := n) (fill O A n B).val.2 (4 * n + 4)
    (n + 1) n le_rfl
  have h3 : nodeCost n * (8 * n + 1) ≤ 880 * (n + 1) ^ 3 := by
    have : nodeCost n * (8 * n + 1) ≤ nodeCost n * (8 * (n + 1)) := Nat.mul_le_mul_left _ (by omega)
    refine this.trans (le_of_eq ?_)
    unfold nodeCost; ring
  omega

end Time

/-- **Zuker's algorithm with traceback makes at most `1130 (n + 1) ^ 3` steps**, without a restriction of interior loops. -/
theorem zukerFold_steps (w : List Base) : (zukerFoldB w.length w).steps ≤ 1130 * (w.length + 1) ^ 3 := by
  simp only [zukerFoldB, steps_bind, steps_tick, steps_pure]
  have h1 := foldM_steps (O := Cost.ops) (A := turnerW some true w) (n := w.length) (B := w.length) le_rfl
  have h2 : (w.length + 1) ^ 2 ≤ (w.length + 1) ^ 3 := Nat.pow_le_pow_right (by omega) (by omega)
  omega

end Tier1
