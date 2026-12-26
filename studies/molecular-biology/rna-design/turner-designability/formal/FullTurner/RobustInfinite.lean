/-
A family of all sizes that tolerates errors of every loop energy.

For the words `Gᵖ A⁸ Cᵖ A` and the hairpins with `p` stacked pairs and a loop of eight sites:

* `hp_robust`: for every `p ≥ 3`, every `δ ≤ 73` and every table in `TurnerBall δ` the hairpin is the unique optimum, with gap at least `370 - 5 δ`.
* `hp_fails_74`: for every `p ≥ 3` there is a table in `TurnerBall 74` for which another structure has the same energy.
* `hp_radius`: the exact robustness radius is 73 dcal/mol (0.73 kcal/mol) for all sizes at the same time.

All stacks of the family are the same loop `GG/CC`, so a table has one value for all of them; this makes a radius possible that does not depend on the
length.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Robust
import FullTurner.InfiniteFamily
namespace FullTurner
open Turner (Base SS site legalGU dots stem size_dots tops_dots size_stem Item)

/-- The stack `GG/CC`. -/
def stackGC : LoopKind := .interior [.G, .G] [.C, .C]

theorem turner_stackGC : Turner2004 stackGC = -330 := by decide +kernel

section
variable {p : Nat} {δ : Int} {θ : ParamVector}

theorem stack_hp {i j k l : Nat} (h1 : (full (hpWord p)).pair i j = true) (h2 : (full (hpWord p)).pair k l = true) (hk : k = i + 1) (hl : j = l + 1) :
    (onWord θ (hpWord p)).interior i j k l = θ stackGC := by
  obtain ⟨a1, a2, a3⟩ := pair_hp.1 h1
  obtain ⟨b1, b2, b3⟩ := pair_hp.1 h2
  subst hk hl
  change θ (kind _ _ _) = _
  simp only [kind, show i + 1 + 1 - i = 2 by omega, show l + 1 + 1 - l = 2 by omega, letters, site_G a1, site_G b1, site_C a2 a3, site_C b2 b3]
  rfl

theorem stackGC_bounds (hθ : θ ∈ TurnerBall δ) : -330 - δ ≤ θ stackGC ∧ θ stackGC ≤ -330 + δ := by
  have := abs_le.1 (hθ stackGC); rw [turner_stackGC] at this; omega

theorem mul_step {σ : Int} (hσ : σ ≤ 0) {m m' d : Nat} (h : m' + d ≤ m) : (m : Int) * σ - d * σ ≤ m' * σ := by
  have h1 : (0 : Int) ≤ (m : Int) - d - m' := by omega
  nlinarith [mul_nonneg h1 (show 0 ≤ -σ by omega)]

/-- Lower bounds for the content `x` of the pair `(i, p + 8 + b)` with `i + a + 1 = p`, for all tables within `±δ`. -/
theorem arc_lower_robust (hθ : θ ∈ TurnerBall δ) (h0 : 0 ≤ δ) (hd : δ ≤ 73) : ∀ n (x : SS), x.size ≤ n → ∀ i a b, i + a + 1 = p →
    i + x.size + 1 = p + 8 + b → b < p → (full (hpWord p)).ok (i + 1) x = true →
    (a = b → 440 - δ + a * θ stackGC ≤ (onWord θ (hpWord p)).arcE i x) ∧
    (b < a → 390 - δ + b * θ stackGC ≤ (onWord θ (hpWord p)).arcE i x) ∧
    (a < b → 490 - δ + a * θ stackGC ≤ (onWord θ (hpWord p)).arcE i x) := by
  have hσ := stackGC_bounds hθ
  have hN := near_of_ball hθ (hpWord p)
  have hlen := length_hpWord p
  intro n
  induction n with
  | zero => intro x hx i a b ha hb; omega
  | succ n ih =>
    intro x hx i a b ha hb hbp hok
    have hp : (full (hpWord p)).pair i (i + x.size + 1) = true := pair_hp.2 ⟨by omega, by omega, by omega⟩
    have hl := tops_hp hok
    match ht : x.tops (i + 1) with
    | [] =>
      rw [Loops.arcE_hairpin _ ht]
      have hh := hairpin_ge hp ha hb
      have hn := (hN.item (.hairpin i (i + x.size + 1)) ⟨by omega, by omega⟩).1
      simp only [Loops.item] at hn
      have s1 := mul_step (σ := θ stackGC) (by omega) (m := a) (m' := 0) (d := min a 1) (by omega)
      have s2 := mul_step (σ := θ stackGC) (by omega) (m := b) (m' := 0) (d := min b 1) (by omega)
      refine ⟨fun e => ?_, fun e => ?_, fun e => ?_⟩
      · rcases Nat.eq_zero_or_pos a with h0 | h0
        · have := hh.1 h0 (by omega); subst h0; simp only [Nat.cast_zero, zero_mul]; omega
        · have := hh.2.2.2 h0 (by omega)
          rw [show min a 1 = 1 by omega] at s1; simp only [Nat.cast_zero, zero_mul, Nat.cast_one, one_mul] at s1; omega
      · rcases Nat.eq_zero_or_pos b with h0 | h0
        · have := hh.2.1 (by omega) h0; subst h0; simp only [Nat.cast_zero, zero_mul]; omega
        · have := hh.2.2.2 (by omega) h0
          rw [show min b 1 = 1 by omega] at s2; simp only [Nat.cast_zero, zero_mul, Nat.cast_one, one_mul] at s2; omega
      · rcases Nat.eq_zero_or_pos a with h0 | h0
        · have := hh.2.2.1 h0 (by omega); subst h0; simp only [Nat.cast_zero, zero_mul]; omega
        · have := hh.2.2.2 h0 (by omega)
          rw [show min a 1 = 1 by omega] at s1; simp only [Nat.cast_zero, zero_mul, Nat.cast_one, one_mul] at s1; omega
    | _ :: _ :: _ => rw [ht] at hl; simp at hl
    | [(k, y)] =>
      rw [Loops.arcE_interior _ ht]
      have hm : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hr := x.tops_range _ _ _ hm
      obtain ⟨hq, hy⟩ := (full (hpWord p)).ok_tops x _ hok _ _ hm
      obtain ⟨q1, q2, q3⟩ := pair_hp.1 hq
      obtain ⟨a', ha'⟩ : ∃ a', k + a' + 1 = p := ⟨p - 1 - k, by omega⟩
      obtain ⟨b', hb'⟩ : ∃ b', k + y.size + 1 = p + 8 + b' := ⟨k + y.size + 1 - (p + 8), by omega⟩
      have h := ih y (by omega) k a' b' ha' hb' (by omega) hy
      by_cases hs : k - (i + 1) = 0 ∧ i + x.size + 1 - (k + y.size + 1 + 1) = 0
      · rw [stack_hp hp hq (by omega) (by omega)]
        obtain rfl : a = a' + 1 := by omega
        obtain rfl : b = b' + 1 := by omega
        push_cast
        refine ⟨fun e => ?_, fun e => ?_, fun e => ?_⟩
        · have := h.1 (by omega); rw [add_mul, one_mul]; omega
        · have := h.2.1 (by omega); rw [add_mul, one_mul]; omega
        · have := h.2.2 (by omega); rw [add_mul, one_mul]; omega
      · have hI := famI_ge hs
        have hn := (hN.item (.interior i (i + x.size + 1) k (k + y.size + 1)) ⟨by omega, by omega, by omega, by omega⟩).1
        simp only [Loops.item] at hn
        rw [interior_hp hp hq (by omega) (by omega)] at hn
        refine ⟨fun e => ?_, fun e => ?_, fun e => ?_⟩
        · rcases Nat.lt_trichotomy a' b' with h0 | h0 | h0
          · have := h.2.2 h0
            have := mul_step (σ := θ stackGC) (by omega) (m := a) (m' := a') (d := 1) (by omega)
            push_cast at this; omega
          · have := h.1 h0
            have := mul_step (σ := θ stackGC) (by omega) (m := a) (m' := a') (d := 1) (by omega)
            push_cast at this; omega
          · have := h.2.1 h0
            have := mul_step (σ := θ stackGC) (by omega) (m := a) (m' := b') (d := 1) (by omega)
            push_cast at this; omega
        · rcases Nat.lt_trichotomy a' b' with h0 | h0 | h0
          · have := h.2.2 h0
            have := mul_step (σ := θ stackGC) (by omega) (m := b) (m' := a') (d := 1) (by omega)
            push_cast at this; omega
          · have := h.1 h0
            have := mul_step (σ := θ stackGC) (by omega) (m := b) (m' := a') (d := 1) (by omega)
            push_cast at this; omega
          · have := h.2.1 h0
            have := mul_step (σ := θ stackGC) (by omega) (m := b) (m' := b') (d := 1) (by omega)
            push_cast at this; omega
        · rcases Nat.lt_trichotomy a' b' with h0 | h0 | h0
          · have := h.2.2 h0
            have := mul_step (σ := θ stackGC) (by omega) (m := a) (m' := a') (d := 1) (by omega)
            push_cast at this; omega
          · have := h.1 h0
            have := mul_step (σ := θ stackGC) (by omega) (m := a) (m' := a') (d := 1) (by omega)
            push_cast at this; omega
          · have := h.2.1 h0
            have := mul_step (σ := θ stackGC) (by omega) (m := a) (m' := b') (d := 1) (by omega)
            push_cast at this; omega

/-- Contents of a pair on the diagonal that differ from the stem. -/
theorem arc_avoid_robust (hθ : θ ∈ TurnerBall δ) (h0 : 0 ≤ δ) (hd : δ ≤ 73) : ∀ a (x : SS) i, i + a + 1 = p → x.size = 2 * a + 8 →
    (full (hpWord p)).ok (i + 1) x = true → x ≠ stem a (dots 8) → 830 - 4 * δ + a * θ stackGC ≤ (onWord θ (hpWord p)).arcE i x := by
  have hσ := stackGC_bounds hθ
  have hN := near_of_ball hθ (hpWord p)
  have hlen := length_hpWord p
  intro a
  induction a with
  | zero =>
    intro x i ha hx hok hne
    exfalso
    refine hne ?_
    have ht : x.tops (i + 1) = [] := by
      match ht : x.tops (i + 1) with
      | [] => rfl
      | (k, y) :: t =>
        have hm : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
        have hr := x.tops_range _ _ _ hm
        have := pair_hp.1 ((full (hpWord p)).ok_tops x _ hok _ _ hm).1
        omega
    have := Turner.eq_dots ht
    rw [hx] at this; exact this
  | succ a ih =>
    intro x i ha hx hok hne
    have hp : (full (hpWord p)).pair i (i + x.size + 1) = true := pair_hp.2 ⟨by omega, by omega, by omega⟩
    have hl := tops_hp hok
    match ht : x.tops (i + 1) with
    | [] =>
      rw [Loops.arcE_hairpin _ ht]
      have := (hairpin_ge (a := a + 1) (b := a + 1) hp (by omega) (by omega)).2.2.2 (by omega) (by omega)
      have hn := (hN.item (.hairpin i (i + x.size + 1)) ⟨by omega, by omega⟩).1
      simp only [Loops.item] at hn
      have s1 := mul_step (σ := θ stackGC) (by omega) (m := a + 1) (m' := 0) (d := 1) (by omega)
      simp only [Nat.cast_zero, zero_mul, Nat.cast_one, one_mul] at s1
      omega
    | _ :: _ :: _ => rw [ht] at hl; simp at hl
    | [(k, y)] =>
      rw [Loops.arcE_interior _ ht]
      have hm : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hr := x.tops_range _ _ _ hm
      obtain ⟨hq, hy⟩ := (full (hpWord p)).ok_tops x _ hok _ _ hm
      obtain ⟨q1, q2, q3⟩ := pair_hp.1 hq
      obtain ⟨a', ha'⟩ : ∃ a', k + a' + 1 = p := ⟨p - 1 - k, by omega⟩
      obtain ⟨b', hb'⟩ : ∃ b', k + y.size + 1 = p + 8 + b' := ⟨k + y.size + 1 - (p + 8), by omega⟩
      by_cases hs : k - (i + 1) = 0 ∧ i + x.size + 1 - (k + y.size + 1 + 1) = 0
      · rw [stack_hp hp hq (by omega) (by omega)]
        have hk : k = i + 1 := by omega
        have hy' : y ≠ stem a (dots 8) := by
          rintro rfl
          refine hne (SS.eq_of_tops x _ (i + 1) (by simp [hx]) ?_)
          rw [ht, hk]; simp [stem, SS.tops]
        have := ih y k (by omega) (by omega) hy hy'
        push_cast; rw [add_mul, one_mul]; omega
      · have hI := famI_ge hs
        have hn := (hN.item (.interior i (i + x.size + 1) k (k + y.size + 1)) ⟨by omega, by omega, by omega, by omega⟩).1
        simp only [Loops.item] at hn
        rw [interior_hp hp hq (by omega) (by omega)] at hn
        have h := arc_lower_robust hθ h0 hd _ y (Nat.le_refl _) k a' b' ha' hb' (by omega) hy
        rcases Nat.lt_trichotomy a' b' with h0 | h0 | h0
        · have := h.2.2 h0
          have := mul_step (σ := θ stackGC) (by omega) (m := a + 1) (m' := a') (d := 2) (by omega)
          push_cast at this ⊢; omega
        · have := h.1 h0
          have := mul_step (σ := θ stackGC) (by omega) (m := a + 1) (m' := a') (d := 2) (by omega)
          push_cast at this ⊢; omega
        · have := h.2.1 h0
          have := mul_step (σ := θ stackGC) (by omega) (m := a + 1) (m' := b') (d := 2) (by omega)
          push_cast at this ⊢; omega

/-- A stem of `m + 1` pairs around a loop. -/
theorem stem_energy_robust (L : Nat) : ∀ m i, (full (hpWord p)).pair i (i + (2 * m + L) + 1) = true →
    (full (hpWord p)).pair (i + m) (i + m + L + 1) = true →
    (onWord θ (hpWord p)).arcE i (stem m (dots L)) = (onWord θ (hpWord p)).hairpin (i + m) (i + m + L + 1) + m * θ stackGC := by
  intro m
  induction m with
  | zero => intro i _ _; simp only [stem]; rw [Loops.arcE_hairpin _ (by simp)]; simp
  | succ m ih =>
    intro i h1 h2
    obtain ⟨a1, a2, a3⟩ := pair_hp.1 h1
    obtain ⟨b1, b2, b3⟩ := pair_hp.1 h2
    have h3 : (full (hpWord p)).pair (i + 1) (i + 1 + (2 * m + L) + 1) = true := pair_hp.2 ⟨by omega, by omega, by omega⟩
    simp only [stem, Loops.arcE_stack, size_stem, size_dots]
    have e : i + (2 * m + L) + 2 = i + 1 + (2 * m + L) + 1 := by omega
    rw [show i + (2 * (m + 1) + L) + 1 = i + (2 * m + L) + 3 by omega] at h1
    rw [stack_hp h1 (by rw [e]; exact h3) rfl (by omega), ih (i + 1) h3 (by rw [show i + 1 + m = i + (m + 1) by omega]; exact h2),
      show i + 1 + m = i + (m + 1) by omega]
    push_cast; ring

/-- Energy of one hairpin with the 5' end at the first site, for every table. -/
theorem energy_stem_robust (L m r : Nat) (h1 : m + 1 ≤ p) (h2 : p + 8 ≤ m + 1 + L) (h3 : 2 * (m + 1) + L ≤ 2 * p + 8) :
    PerturbedEnergy θ (hpWord p) ((stem (m + 1) (dots L)).append (dots r)) =
      (onWord θ (hpWord p)).ext 0 (2 * m + L + 1) + (onWord θ (hpWord p)).hairpin m (m + L + 1) + m * θ stackGC := by
  have p1 : (full (hpWord p)).pair 0 (0 + (2 * m + L) + 1) = true := pair_hp.2 ⟨by omega, by omega, by omega⟩
  have p2 : (full (hpWord p)).pair (0 + m) (0 + m + L + 1) = true := pair_hp.2 ⟨by omega, by omega, by omega⟩
  have hu : (onWord θ (hpWord p)).extCtx.u = 0 := rfl
  rw [PerturbedEnergy, Loops.energy_forest, Loops.forestE_append, Loops.forestE_dots _ _ hu]
  simp only [stem, Loops.forestE, size_stem, size_dots, stem_energy_robust L m 0 p1 p2, Nat.zero_add, Loops.extCtx]
  omega

theorem compat_hp_robust : (onWord θ (hpWord p)).Compat (hpWord p).length (hp p) := (compat_congr (L := full (hpWord p)) (L' := onWord θ (hpWord p)) rfl).2 (compat_hp p)

/-- **All sizes, all tables within `±δ`.**  For every `p ≥ 3` and every `δ ≤ 73` the hairpin with `p` pairs is the unique optimum of `Gᵖ A⁸ Cᵖ A` for every
table in `TurnerBall δ`, and every other structure costs at least `370 - 5 δ` more. -/
theorem hp_robust (hp3 : 3 ≤ p) (h0 : 0 ≤ δ) (hd : δ ≤ 73) : ∀ θ ∈ TurnerBall δ, PerturbedMFE θ (hpWord p) (hp p) (370 - 5 * δ) := by
  intro θ hθ
  refine ⟨by omega, compat_hp_robust, fun S hS hne => ?_⟩
  have hσ := stackGC_bounds hθ
  have hN := near_of_ball hθ (hpWord p)
  have hlen := length_hpWord p
  have hS' : (full (hpWord p)).Compat (hpWord p).length S := (compat_congr (L := full (hpWord p)) (L' := onWord θ (hpWord p)) rfl).1 hS
  obtain ⟨m, rfl⟩ : ∃ m, p = m + 1 := ⟨p - 1, by omega⟩
  have hE := energy_stem_robust (θ := θ) (p := m + 1) 8 m 1 (by omega) (by omega) (by omega)
  have hE' : (onWord θ (hpWord (m + 1))).energy (hp (m + 1)) = _ := hE
  have n1 := (hN.item (.ext 0 (2 * m + 8 + 1)) ⟨by omega, by omega⟩).2
  have n2 := (hN.item (.hairpin m (m + 8 + 1)) ⟨by omega, by omega⟩).2
  simp only [Loops.item] at n1 n2
  rw [(hairpin_ge (p := m + 1) (a := 0) (b := 0) (pair_hp.2 ⟨by omega, by omega, by omega⟩) (by omega) (by omega)).1 rfl rfl] at n2
  rw [ext_hp (pair_hp.2 ⟨by omega, by omega, by omega⟩), ite_eq_left rfl, ite_eq_left (by omega)] at n1
  rw [hE', Loops.energy_forest]
  have hn : S.size = 2 * (m + 1) + 9 := by rw [hS.1, length_hpWord]
  have hl := tops_hp hS'.2
  have hf : ∀ S : SS, ∀ i, (onWord θ (hpWord (m + 1))).forestE (onWord θ (hpWord (m + 1))).extCtx i S =
      ((S.tops i).map fun q => (onWord θ (hpWord (m + 1))).ext q.1 (q.1 + q.2.size + 1) + (onWord θ (hpWord (m + 1))).arcE q.1 q.2).sum := by
    intro S
    induction S with
    | nil => intro i; rfl
    | dot r ih =>
      intro i
      have := ih (i + 1)
      simp only [Loops.forestE, SS.tops]
      rw [this]; exact Int.zero_add _
    | arc x r _ ihr => intro i; simp only [Loops.forestE, SS.tops, List.map_cons, List.sum_cons, ihr]; rfl
  rw [hf]
  match ht : S.tops 0 with
  | [] =>
    simp only [List.map_nil, List.sum_nil]
    have := mul_step (σ := θ stackGC) (by omega) (m := m) (m' := 0) (d := 2) (by omega)
    push_cast at this; omega
  | _ :: _ :: _ => rw [ht] at hl; simp at hl
  | [(k, y)] =>
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Int.add_zero]
    have hm : (k, y) ∈ S.tops 0 := by rw [ht]; exact List.mem_cons_self ..
    have hr := S.tops_range _ _ _ hm
    obtain ⟨hq, hy⟩ := (full (hpWord (m + 1))).ok_tops S _ hS'.2 _ _ hm
    obtain ⟨q1, q2, q3⟩ := pair_hp.1 hq
    obtain ⟨a, ha⟩ : ∃ a, k + a + 1 = m + 1 := ⟨m - k, by omega⟩
    obtain ⟨b, hb⟩ : ∃ b, k + y.size + 1 = m + 1 + 8 + b := ⟨k + y.size + 1 - (m + 1 + 8), by omega⟩
    have h := arc_lower_robust hθ h0 hd _ y (Nat.le_refl _) k a b ha hb (by omega) hy
    have n3 := (hN.item (.ext k (k + y.size + 1)) ⟨by omega, by omega⟩).1
    simp only [Loops.item] at n3
    rw [ext_hp hq] at n3
    by_cases hk : k = 0
    · rw [ite_eq_left hk] at n3
      by_cases hj : k + y.size + 1 = 2 * (m + 1) + 7
      · have hy' : y ≠ stem a (dots 8) := by
          rintro rfl
          refine hne (SS.eq_of_tops S (hp (m + 1)) 0 (by rw [hn, size_hp]) ?_)
          rw [ht, hk, show m = a by omega]
          simp [hp, stem, SS.append, SS.tops]
        have := arc_avoid_robust hθ h0 hd a y k ha (by omega) hy hy'
        obtain rfl : a = m := by omega
        rw [hj, hk] at *
        rw [show 2 * a + 8 + 1 = 2 * (a + 1) + 7 by omega]
        omega
      · rw [ite_eq_right hj] at n3
        have := h.2.1 (by omega)
        have := mul_step (σ := θ stackGC) (by omega) (m := m) (m' := b) (d := 1) (by omega)
        push_cast at this; omega
    · rw [ite_eq_right hk] at n3
      by_cases hj : k + y.size + 1 = 2 * (m + 1) + 7
      · rw [ite_eq_left hj] at n3
        have := h.2.2 (by omega)
        have := mul_step (σ := θ stackGC) (by omega) (m := m) (m' := a) (d := 1) (by omega)
        push_cast at this; omega
      · rw [ite_eq_right hj] at n3
        rcases Nat.lt_trichotomy a b with h1 | h1 | h1
        · have := h.2.2 h1
          have := mul_step (σ := θ stackGC) (by omega) (m := m) (m' := a) (d := 1) (by omega)
          push_cast at this; omega
        · have := h.1 h1
          have := mul_step (σ := θ stackGC) (by omega) (m := m) (m' := a) (d := 1) (by omega)
          push_cast at this; omega
        · have := h.2.1 h1
          have := mul_step (σ := θ stackGC) (by omega) (m := m) (m' := b) (d := 2) (by omega)
          push_cast at this; omega

/-- The loops of the target that occur once. -/
def hpPlus : List LoopKind :=
  [.ext none .G .C (some .A), .hairpin [.G, .A, .A, .A, .A, .A, .A, .A, .A, .C], stackGC, stackGC.flip]

/-- **The radius cannot be larger.**  For every `p ≥ 3` there is a table in `TurnerBall 74` for which the hairpin is not the unique optimum. -/
theorem hp_fails_74 (hp3 : 3 ≤ p) : tilt 74 hpPlus ∈ TurnerBall 74 ∧ RespectsRotation (tilt 74 hpPlus) ∧
    ∀ g, ¬ PerturbedMFE (tilt 74 hpPlus) (hpWord p) (hp p) g := by
  refine ⟨tilt_mem (by decide) _, tilt_rotation (by decide), fun g h => ?_⟩
  obtain ⟨m, rfl⟩ : ∃ m, p = m + 2 := ⟨p - 2, by omega⟩
  have hc : (onWord (tilt 74 hpPlus) (hpWord (m + 2))).Compat (hpWord (m + 2)).length ((stem (m + 1) (dots 9)).append (dots 2)) := by
    refine (compat_congr (L := full (hpWord (m + 2))) (L' := onWord (tilt 74 hpPlus) (hpWord (m + 2))) rfl).2 ⟨by rw [length_hpWord]; simp; omega, ?_⟩
    simp only [Loops.ok_append, Loops.ok_dots, Bool.and_true]
    exact ok_stem 9 (m + 1) 0 (by omega) (by omega) (by omega)
  have hne : (stem (m + 1) (dots 9)).append (dots 2) ≠ hp (m + 2) := by
    intro e
    have e1 : (stem (m + 1) (dots 9)).size = (stem (m + 1) (dots 8)).size := by
      simp only [hp, stem, SS.append, SS.arc.injEq] at e
      have := congrArg SS.size e.1
      simp only [size_stem, size_dots, SS.size] at this
      omega
    simp at e1
  have h1 := h.2.2 _ hc hne
  have hT : (onWord (tilt 74 hpPlus) (hpWord (m + 2))).energy (hp (m + 2)) = (onWord (tilt 74 hpPlus) (hpWord (m + 2))).ext 0 (2 * (m + 1) + 8 + 1) +
      (onWord (tilt 74 hpPlus) (hpWord (m + 2))).hairpin (m + 1) (m + 1 + 8 + 1) + (m + 1 : Nat) * tilt 74 hpPlus stackGC :=
    energy_stem_robust (θ := tilt 74 hpPlus) (p := m + 2) 8 (m + 1) 1 (by omega) (by omega) (by omega)
  have hS := energy_stem_robust (θ := tilt 74 hpPlus) (p := m + 2) 9 m 2 (by omega) (by omega) (by omega)
  rw [PerturbedEnergy] at hS
  rw [hT, hS] at h1
  have hlen := length_hpWord (m + 2)
  -- the four loops
  have k1 : (onWord (tilt 74 hpPlus) (hpWord (m + 2))).ext 0 (2 * (m + 1) + 8 + 1) = tilt 74 hpPlus (.ext none .G .C (some .A)) := by
    change tilt 74 hpPlus (kind _ _ _) = _
    simp only [kind, hlen]
    rw [ite_eq_right (by omega), ite_eq_left (by omega), site_G (by omega), site_C (by omega) (by omega),
      show 2 * (m + 1) + 8 + 1 + 1 = 2 * (m + 2) + 8 by omega, site_end]
  have k2 : (onWord (tilt 74 hpPlus) (hpWord (m + 2))).ext 0 (2 * m + 9 + 1) = tilt 74 hpPlus (.ext none .G .C (some .C)) := by
    change tilt 74 hpPlus (kind _ _ _) = _
    simp only [kind, hlen]
    rw [ite_eq_right (by omega), ite_eq_left (by omega), site_G (by omega), site_C (by omega) (by omega), site_C (by omega) (by omega)]
  have k3 : (onWord (tilt 74 hpPlus) (hpWord (m + 2))).hairpin (m + 1) (m + 1 + 8 + 1) =
      tilt 74 hpPlus (.hairpin [.G, .A, .A, .A, .A, .A, .A, .A, .A, .C]) := by
    change tilt 74 hpPlus (kind _ _ _) = _
    simp only [kind, show m + 1 + 8 + 1 + 1 - (m + 1) = 10 by omega, letters]
    rw [site_G (by omega), site_loop (by omega) (by omega), site_loop (by omega) (by omega), site_loop (by omega) (by omega),
      site_loop (by omega) (by omega), site_loop (by omega) (by omega), site_loop (by omega) (by omega), site_loop (by omega) (by omega),
      site_loop (by omega) (by omega), site_C (by omega) (by omega)]
  have k4 : (onWord (tilt 74 hpPlus) (hpWord (m + 2))).hairpin m (m + 9 + 1) =
      tilt 74 hpPlus (.hairpin [.G, .G, .A, .A, .A, .A, .A, .A, .A, .A, .C]) := by
    change tilt 74 hpPlus (kind _ _ _) = _
    simp only [kind, show m + 9 + 1 + 1 - m = 11 by omega, letters]
    rw [site_G (by omega), site_G (by omega), site_loop (by omega) (by omega), site_loop (by omega) (by omega), site_loop (by omega) (by omega),
      site_loop (by omega) (by omega), site_loop (by omega) (by omega), site_loop (by omega) (by omega), site_loop (by omega) (by omega),
      site_loop (by omega) (by omega), site_C (by omega) (by omega)]
  have v : tilt 74 hpPlus (.ext none .G .C (some .A)) = -96 ∧ tilt 74 hpPlus (.ext none .G .C (some .C)) = -154 ∧
      tilt 74 hpPlus (.hairpin [.G, .A, .A, .A, .A, .A, .A, .A, .A, .C]) = 514 ∧
      tilt 74 hpPlus (.hairpin [.G, .G, .A, .A, .A, .A, .A, .A, .A, .A, .C]) = 316 ∧ tilt 74 hpPlus stackGC = -256 := by decide +kernel
  rw [k1, k2, k3, k4, v.1, v.2.1, v.2.2.1, v.2.2.2.1, v.2.2.2.2] at h1
  have := h.1
  push_cast at h1
  omega

/-- **Exact robustness radius for all sizes**: the hairpin with `p ≥ 3` pairs is the unique optimum for all tables in `TurnerBall δ` if and only if
`δ ≤ 73`. -/
theorem hp_radius (hp3 : 3 ≤ p) (h0 : 0 ≤ δ) : (∀ θ ∈ TurnerBall δ, ∃ g, PerturbedMFE θ (hpWord p) (hp p) g) ↔ δ ≤ 73 := by
  constructor
  · intro h
    by_contra hd
    obtain ⟨h1, _, h2⟩ := hp_fails_74 hp3
    obtain ⟨g, hg⟩ := h _ (ball_mono (by omega) h1)
    exact h2 g hg
  · exact fun hd θ hθ => ⟨_, hp_robust hp3 h0 hd θ hθ⟩

end

end FullTurner
