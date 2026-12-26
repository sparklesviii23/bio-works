/-
A sharp ceiling for stems: all sets of pairwise non-neighbouring openings.

* `stem_sharp`: a stem with `p + 1` pairs and arbitrary stacks, bulges and internal loops has `P ≤ (1 + δ - δ²)^(-p)` for every word.
* `stem_half`, `stem_ninety`: `P ≥ 1/2` implies at most 82,140 pairs, `P ≥ 9/10` at most 12,486 pairs.
The C++ program finds a word with 8,600 pairs and `P = 0.901` (see `CANONICAL_OCCUPANCY_FOLDING_RESULTS.md`), so the second number is sharp up to a factor
of 1.5.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Families
namespace Tier1
open Turner (Base SS site legalGU)
open FullTurner

/-- Variants of a stem with the interior loops `l` (from outside to inside).  First component: all variants; second component: the variants that
leave the outermost of these loops unchanged. -/
def stemVars (m : Nat) : List (Nat × Nat) → List (D .V × Nat) × List (D .V × Nat)
  | [] => ([(.hairpin m, 0)], [(.hairpin m, 0)])
  | (a, b) :: l =>
    let r := stemVars m l
    let keep := r.1.map fun p => (D.interior a p.1 b, p.2)
    (keep ++ r.2.map (fun p => (D.open1 a b p.1, p.2 + 1)), keep)

/-- The weights of the variants: `g₀ = 1`, `g₁ = 1 + d`, `gₖ = gₖ₋₁ + d gₖ₋₂`. -/
noncomputable def fibo (d : ℝ) : Nat → ℝ × ℝ
  | 0 => (1, 1)
  | k + 1 => ((fibo d k).1 + d * (fibo d k).2, (fibo d k).1)

theorem stemVars_sum (d : ℝ) (m : Nat) : ∀ l, ((stemVars m l).1.map fun p => d ^ p.2).sum = (fibo d l.length).1 ∧
    ((stemVars m l).2.map fun p => d ^ p.2).sum = (fibo d l.length).2
  | [] => by simp [stemVars, fibo]
  | (a, b) :: l => by
    obtain ⟨h1, h2⟩ := stemVars_sum d m l
    have e1 : (((stemVars m l).1.map fun p => (D.interior a p.1 b, p.2)).map fun p => d ^ p.2).sum = (fibo d l.length).1 := by
      rw [List.map_map, ← h1]; rfl
    have e2 : (((stemVars m l).2.map fun p => (D.open1 a b p.1, p.2 + 1)).map fun p => d ^ p.2).sum = d * (fibo d l.length).2 := by
      rw [List.map_map, ← h2, ← List.sum_map_mul_left]
      congr 1
      refine List.map_congr_left fun q _ => ?_
      simp only [Function.comp, pow_succ]; ring
    simp only [stemVars, List.map_append, List.sum_append, e1, e2, List.length_cons, fibo, and_self]

/-- The second component keeps the outermost loop. -/
theorem stemVars_snd (m : Nat) (l : List (Nat × Nat)) {v : D .V} {c : Nat} (h : (v, c) ∈ (stemVars m l).2) :
    (l = [] ∧ v = .hairpin m) ∨ ∃ a b l' u, l = (a, b) :: l' ∧ v = .interior a u b ∧ (u, c) ∈ (stemVars m l').1 := by
  match l with
  | [] => simp only [stemVars, List.mem_singleton, Prod.mk.injEq] at h; exact Or.inl ⟨rfl, h.1⟩
  | (a, b) :: l' =>
    simp only [stemVars, List.mem_map, Prod.mk.injEq] at h
    obtain ⟨p, hp, h1, h2⟩ := h
    exact Or.inr ⟨a, b, l', p.1, rfl, h1.symm, by rw [← h2]; exact hp⟩

theorem stemVars_sub (m : Nat) (l : List (Nat × Nat)) : ∀ p ∈ (stemVars m l).2, p ∈ (stemVars m l).1 := by
  intro p hp
  match l with
  | [] => exact hp
  | (a, b) :: l' => exact List.mem_append_left _ hp

theorem stemVars_size (m : Nat) : ∀ l, ∀ p ∈ (stemVars m l).1, p.1.size = (stemV m l).size
  | [], p, hp => by simp only [stemVars, List.mem_singleton] at hp; subst hp; rfl
  | (a, b) :: l, p', hp' => by
    simp only [stemVars, List.mem_append, List.mem_map] at hp'
    rcases hp' with ⟨p, hp, rfl⟩ | ⟨p, hp, rfl⟩
    · simp only [stemV, D.size, stemVars_size m l p hp]
    · have hs := stemVars_size m l p (stemVars_sub m l p hp)
      rcases stemVars_snd m l (c := p.2) hp with ⟨rfl, e⟩ | ⟨a', b', l', u, rfl, e, _⟩
      · rw [e]; rfl
      · rw [e] at hs ⊢
        simp only [stemV, D.open1, D.size] at hs ⊢; omega

theorem stemVars_nodup (m : Nat) : ∀ l, ((stemVars m l).1.map Prod.fst).Nodup ∧ ((stemVars m l).2.map Prod.fst).Nodup
  | [] => by simp [stemVars]
  | (a, b) :: l => by
    obtain ⟨h1, h2⟩ := stemVars_nodup m l
    have k1 : (((stemVars m l).1.map fun p => (D.interior a p.1 b, p.2)).map Prod.fst).Nodup := by
      rw [List.map_map, show (Prod.fst ∘ fun p : D .V × Nat => (D.interior a p.1 b, p.2)) = (fun v => D.interior a v b) ∘ Prod.fst from rfl,
        ← List.map_map]
      exact h1.map fun x y h => (D.interior.inj h).2.1
    refine ⟨?_, k1⟩
    simp only [stemVars, List.map_append]
    refine List.Nodup.append k1 ?_ ?_
    · rw [List.map_map, show (Prod.fst ∘ fun p : D .V × Nat => (D.open1 a b p.1, p.2 + 1)) = D.open1 a b ∘ Prod.fst from rfl, ← List.map_map]
      refine List.Nodup.map_on ?_ h2
      intro v1 g1 v2 g2 e
      simp only [List.mem_map, Prod.exists, exists_and_right, exists_eq_right] at g1 g2
      obtain ⟨c1, g1⟩ := g1
      obtain ⟨c2, g2⟩ := g2
      rcases stemVars_snd m l g1 with ⟨_, e1⟩ | ⟨a1, b1, l1, u1, hl1, e1, _⟩ <;>
        rcases stemVars_snd m l g2 with ⟨_, e2⟩ | ⟨a2, b2, l2, u2, hl2, e2, _⟩
      · rw [e1, e2]
      · subst hl2; simp at *
      · subst hl1; simp at *
      · rw [hl1] at hl2
        simp only [List.cons.injEq, Prod.mk.injEq] at hl2
        obtain ⟨⟨rfl, rfl⟩, rfl⟩ := hl2
        rw [e1, e2] at e ⊢
        simp only [D.open1, D.interior.injEq] at e
        rw [e.2.1]
    · intro t g1 g2
      simp only [List.mem_map] at g1 g2
      obtain ⟨_, ⟨p, _, rfl⟩, rfl⟩ := g1
      obtain ⟨_, ⟨q, hq, rfl⟩, e⟩ := g2
      rcases stemVars_snd m l (c := q.2) hq with ⟨_, e1⟩ | ⟨a', b', l', u, _, e1, _⟩
      · rw [e1] at e; simp [D.open1] at e
      · rw [e1] at e; simp only [D.open1, D.interior.injEq] at e; omega

section Cost
variable {d2 : Bool} {w : List Base} {B : Nat}

/-- Opening the pair between two loops, for an arbitrary content of the inner loop. -/
theorem open1_spec {a b i : Nat} {v : D .V} (hm : ∀ m x, v ≠ .multi m x) (hB : a + (v.size + 2) + b ≤ B)
    (hg : (D.interior a v b).good (loopsOf d2 w) B i = true) : (D.open1 a b v).good (loopsOf d2 w) B i = true ∧
    (D.open1 a b v).cost (loopsOf d2 w) i ≤ (D.interior a v b).cost (loopsOf d2 w) i + 720 := by
  simp only [D.good, Bool.and_eq_true, decide_eq_true_eq] at hg
  obtain ⟨⟨g1, g2⟩, g3⟩ := hg
  obtain ⟨_, q1⟩ := pair_iff.1 g1
  obtain ⟨q4, q2⟩ := pair_iff.1 (D.good_pair g3)
  have e1 : (loopsOf d2 w).hairpin = hairpinE (site w) := rfl
  have e2 : (loopsOf d2 w).interior = interiorE (site w) := rfl
  cases v with
  | hairpin m =>
    simp only [D.size] at g1 q1 q2 q4
    have key := merge_hairpin (site w) (i := i) (j := i + (a + (m + 2) + b) + 1) (k := i + 1 + a) (l := i + 1 + a + m + 1)
      (by omega) (by omega) (by omega) q1 q2
    simp only [D.open1, D.good, D.cost, D.size, g1, true_and, e1, e2]
    omega
  | interior a' u b' =>
    simp only [D.size] at g1 q1 q2 q4 hB
    simp only [D.good, Bool.and_eq_true, decide_eq_true_eq] at g3
    obtain ⟨⟨r1, r2⟩, r3⟩ := g3
    obtain ⟨_, q3⟩ := pair_iff.1 (D.good_pair r3)
    have key := merge_interior (site w) (i := i) (j := i + (a + (a' + (u.size + 2) + b' + 2) + b) + 1) (k := i + 1 + a)
      (l := i + 1 + a + (a' + (u.size + 2) + b') + 1) (k' := i + 1 + a + 1 + a') (l' := i + 1 + a + 1 + a' + u.size + 1)
      (by omega) (by omega) (by omega) (by omega) (by omega) q1 q2 q3
    simp only [D.open1, D.good, D.cost, D.size]
    have i1 : i + 1 + (a + 1 + a') = i + 1 + a + 1 + a' := by omega
    have i2 : i + (a + 1 + a' + (u.size + 2) + (b' + 1 + b)) + 1 = i + (a + (a' + (u.size + 2) + b' + 2) + b) + 1 := by omega
    rw [i1, i2, e2]
    refine ⟨?_, by omega⟩
    simp only [g1, r3, Bool.and_true, Bool.true_and, decide_eq_true_eq]
    omega
  | multi m x => exact absurd rfl (hm m x)

theorem stemVars_spec (m : Nat) : ∀ (l : List (Nat × Nat)) (i : Nat), (stemV m l).size ≤ B → (stemV m l).good (loopsOf d2 w) B i = true →
    ∀ p ∈ (stemVars m l).1, p.1.good (loopsOf d2 w) B i = true ∧
      p.1.cost (loopsOf d2 w) i ≤ (stemV m l).cost (loopsOf d2 w) i + 720 * p.2
  | [], i, _, hg, p, hp => by simp only [stemVars, List.mem_singleton] at hp; subst hp; exact ⟨hg, by simp [stemV]⟩
  | (a, b) :: l, i, hB, hg, p', hp' => by
    simp only [stemV, D.size] at hB
    simp only [stemV, D.good, Bool.and_eq_true, decide_eq_true_eq] at hg
    obtain ⟨⟨g1, g2⟩, g3⟩ := hg
    have keep : ∀ p ∈ (stemVars m l).1, (D.interior a p.1 b).good (loopsOf d2 w) B i = true ∧
        (D.interior a p.1 b).cost (loopsOf d2 w) i ≤ (stemV m ((a, b) :: l)).cost (loopsOf d2 w) i + 720 * p.2 := by
      intro p hp
      obtain ⟨b1, b2⟩ := stemVars_spec m l (i + 1 + a) (by omega) g3 p hp
      have hs := stemVars_size m l p hp
      simp only [stemV, D.good, D.cost, hs, b1, g1, g2, decide_true, Bool.and_self, true_and]
      omega
    simp only [stemVars, List.mem_append, List.mem_map] at hp'
    rcases hp' with ⟨p, hp, rfl⟩ | ⟨p, hp, rfl⟩
    · exact keep p hp
    · have hp1 := stemVars_sub m l p hp
      obtain ⟨b1, b2⟩ := keep p hp1
      have hs := stemVars_size m l p hp1
      have hm : ∀ m' x, p.1 ≠ .multi m' x := by
        intro m' x
        rcases stemVars_snd m l (c := p.2) hp with ⟨_, e1⟩ | ⟨a', b', l', u, _, e1, _⟩ <;> rw [e1] <;> simp
      obtain ⟨c1, c2⟩ := open1_spec hm (by rw [hs]; exact hB) b1
      refine ⟨c1, ?_⟩
      push_cast; omega

end Cost

theorem fibo_ge {d : ℝ} (hd : 0 ≤ d) (hd1 : d ≤ 1) : ∀ k, (1 + d - d ^ 2) ^ k ≤ (fibo d k).1 ∧ (1 + d - d ^ 2) ^ k ≤ (1 + d - d ^ 2) * (fibo d k).2
  | 0 => by simp only [pow_zero, fibo]; constructor <;> nlinarith
  | k + 1 => by
    obtain ⟨h1, h2⟩ := fibo_ge hd hd1 k
    have h0 : 1 ≤ 1 + d - d ^ 2 := by nlinarith
    have h3 : 0 ≤ (fibo d k).2 := by
      have : 0 ≤ (1 + d - d ^ 2) ^ k := by positivity
      by_contra h; nlinarith
    simp only [fibo]
    refine ⟨?_, by rw [pow_succ]; nlinarith⟩
    -- λ² ≤ λ + d
    have h4 : (1 + d - d ^ 2) ^ 2 ≤ (1 + d - d ^ 2) + d := by nlinarith [mul_nonneg hd hd, mul_nonneg (mul_nonneg hd hd) hd, sq_nonneg d]
    have h5 : d * (fibo d k).2 * (1 + d - d ^ 2) ≥ d * (1 + d - d ^ 2) ^ k := by nlinarith
    have h6 : (1 + d - d ^ 2) ^ (k + 1) * (1 + d - d ^ 2) ≤ ((fibo d k).1 + d * (fibo d k).2) * (1 + d - d ^ 2) := by
      calc (1 + d - d ^ 2) ^ (k + 1) * (1 + d - d ^ 2) = (1 + d - d ^ 2) ^ k * (1 + d - d ^ 2) ^ 2 := by ring
        _ ≤ (1 + d - d ^ 2) ^ k * ((1 + d - d ^ 2) + d) := mul_le_mul_of_nonneg_left h4 (by positivity)
        _ ≤ ((fibo d k).1 + d * (fibo d k).2) * (1 + d - d ^ 2) := by nlinarith
    exact le_of_mul_le_mul_right h6 (by linarith)

/-- **Sharp ceiling for stems.**  A stem with `p + 1` pairs (`p = l.length`), separated by arbitrary stacks, bulges and internal loops, has
probability at most `(1 + δ - δ²)^(-p)` for every word, whatever unpaired sites stand before and after it. -/
theorem stem_sharp (c e m : Nat) (l : List (Nat × Nat)) (w : List Base) (hT : Compat w (single c (stemV m l) e)) :
    P (single c (stemV m l) e) w ≤ 1 / (1 + δ - δ ^ 2) ^ l.length := by
  set T := single c (stemV m l) e with hTdef
  have hδ := δ_pos
  have hδ1 : δ ≤ 1 := δ_bounds.2.trans (by norm_num)
  have hsz : T.size = w.length := hT.1
  -- the pair of the stem
  have hsize : T.size = c + ((stemV m l).size + 2) + e := by
    rw [hTdef, single, size_append, size_dots]; simp only [SS.size, size_dots, D.size_toSS]; omega
  have hok := hT.2
  rw [hTdef, single, ok_append, ok_dots, Bool.true_and, size_dots, Nat.zero_add] at hok
  simp only [Loops.ok, ok_dots, Bool.and_true, D.size_toSS, Bool.and_eq_true] at hok
  have hgood : (stemV m l).good (full w) w.length c = true := by
    rw [D.goodSpec (k := .V) (stemV m l) c, hok.1, ((stemV m l).spec (full w) c).2, hok.2]
    rw [loopsLe_of_size _ (by simp only [SS.size, D.size_toSS]; omega)]; rfl
  have hv := stemVars_spec (d2 := true) (w := w) (B := w.length) m l c (by omega) hgood
  let Rs := (stemVars m l).1.map fun p => single c p.1 e
  have hsingle : ∀ v : D .V, v.size = (stemV m l).size → (full w).energy (single c v e) =
      (full w).ext c (c + (stemV m l).size + 1) + v.cost (full w) c := by
    intro v hs
    have h0 : (full w).extCtx.u = 0 := rfl
    rw [Loops.energy_forest, single, forestE_append, forestE_dots, h0, zero_mul, zero_add, size_dots, Nat.zero_add]
    simp only [Loops.forestE, forestE_dots, h0, zero_mul, add_zero, D.size_toSS, hs]
    rw [(v.spec (full w) c).1]; rfl
  have hd : Rs.Nodup := by
    show ((stemVars m l).1.map ((fun v => single c v e) ∘ Prod.fst)).Nodup
    rw [← List.map_map]
    refine (stemVars_nodup m l).1.map fun v v' h => ?_
    obtain ⟨_, h2, _⟩ := dots_append_arc_inj h
    exact D.toSS_inj _ _ h2
  have hc : ∀ S ∈ Rs, (full w).Compat w.length S := by
    intro S hS
    obtain ⟨p, hp, rfl⟩ := List.mem_map.1 hS
    have h1 := (hv p hp).1
    have h2 := stemVars_size m l p hp
    rw [D.goodSpec (k := .V) p.1 c, Bool.and_eq_true, Bool.and_eq_true] at h1
    refine ⟨?_, ?_⟩
    · rw [← hsz, hsize, single, size_append, size_dots]; simp only [SS.size, size_dots, D.size_toSS, h2]; omega
    · rw [single, ok_append, ok_dots, Bool.true_and, size_dots, Nat.zero_add]
      simp only [Loops.ok, ok_dots, Bool.and_true, D.size_toSS]
      rw [h1.1.1, ← (p.1.spec (full w) c).2, h1.1.2]; rfl
  have h1 := Loops.shifted_ge_of_list (T := T) hd hc
  have hl : 0 < 1 + δ - δ ^ 2 := by nlinarith
  refine Loops.prob_le (by positivity) (le_trans ?_ h1)
  refine le_trans (fibo_ge hδ.le hδ1 l.length).1 ?_
  rw [← (stemVars_sum δ m l).1, List.map_map]
  refine List.sum_le_sum fun p hp => ?_
  have h2 : p.1.cost (full w) c ≤ (stemV m l).cost (full w) c + 720 * p.2 := (hv p hp).2
  show boltz 720 ^ p.2 ≤ boltz ((full w).energy (single c p.1 e) - (full w).energy T)
  rw [← boltz_mul_nat, hsingle p.1 (stemVars_size m l p hp), hTdef, hsingle (stemV m l) rfl]
  exact boltz_le_iff.2 (by omega)

set_option exponentiation.threshold 2000 in
/-- A sharper lower bound for `δ`; the value is `8.4425… · 10⁻⁶`. -/
theorem δ_sharp : (1 / 118500 : ℝ) ≤ δ := by
  have e : δ = (boltz (-1) ^ 720)⁻¹ := boltz_nat 720
  rw [e, one_div]
  refine inv_anti₀ (pow_pos (boltz_pos _) _) ?_
  refine le_trans (pow_le_pow_left₀ (boltz_nonneg _) (le_stepHi.trans (?_ : (stepHi : ℝ) ≤ 10163577 / 10000000)) _) ?_
  · unfold stepHi stepNum; norm_num
  · norm_num

/-- The decay per pair. -/
theorem log_sharp : (8.43866 / 1000000 : ℝ) ≤ Real.log (1 + δ - δ ^ 2) := by
  have h1 := δ_bounds.2
  have h0 := δ_sharp
  have h2 : 1 + δ - δ ^ 2 ≥ 1 + 8.43874 / 1000000 := by nlinarith
  rw [Real.le_log_iff_exp_le (by linarith)]
  have h := Real.exp_bound' (x := 8.43866 / 1000000) (by norm_num) (by norm_num) (n := 2) (by norm_num)
  refine h.trans (le_trans ?_ h2)
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.factorial]
  norm_num

/-- Number of pairs of a stem with a given occupancy. -/
theorem stem_pairs (c e m : Nat) (l : List (Nat × Nat)) (w : List Base) (hT : Compat w (single c (stemV m l) e)) {q : ℝ} (hq : 0 < q)
    (h : q ≤ P (single c (stemV m l) e) w) : (((single c (stemV m l) e).pairs : ℝ) - 1) * (8.43866 / 1000000) ≤ Real.log (1 / q) := by
  rw [(single_spec c (stemV m l) e).2, stemV_npairs]
  have h1 := h.trans (stem_sharp c e m l w hT)
  have h2 := Real.log_le_log hq h1
  rw [one_div, Real.log_inv, Real.log_pow] at h2
  rw [one_div, Real.log_inv]
  have h3 := mul_le_mul_of_nonneg_left log_sharp (Nat.cast_nonneg (α := ℝ) l.length)
  push_cast; linarith

/-- **`P ≥ 1/2` implies at most 82,140 pairs** in a stem. -/
theorem stem_half (c e m : Nat) (l : List (Nat × Nat)) (w : List Base) (hT : Compat w (single c (stemV m l) e))
    (h : 1 / 2 ≤ P (single c (stemV m l) e) w) : (single c (stemV m l) e).pairs ≤ 82140 := by
  have h1 := stem_pairs c e m l w hT (by norm_num) h
  rw [one_div_one_div] at h1
  have h2 := Real.log_two_lt_d9
  have h3 : ((single c (stemV m l) e).pairs : ℝ) < 82141 := by linarith
  have : (single c (stemV m l) e).pairs < 82141 := by exact_mod_cast h3
  omega

/-- **`P ≥ 9/10` implies at most 12,486 pairs** in a stem. -/
theorem stem_ninety (c e m : Nat) (l : List (Nat × Nat)) (w : List Base) (hT : Compat w (single c (stemV m l) e))
    (h : 9 / 10 ≤ P (single c (stemV m l) e) w) : (single c (stemV m l) e).pairs ≤ 12486 := by
  have h1 := stem_pairs c e m l w hT (by norm_num) h
  have h2 : Real.log (1 / (9 / 10)) ≤ 0.10536052 := by
    rw [Real.log_le_iff_le_exp (by norm_num)]
    refine le_trans ?_ (Real.sum_le_exp_of_nonneg (x := 0.10536052) (by norm_num) 8)
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.factorial]
    norm_num
  have h3 : ((single c (stemV m l) e).pairs : ℝ) < 12487 := by linarith
  have : (single c (stemV m l) e).pairs < 12487 := by exact_mod_cast h3
  omega

end Tier1
