/-
Theorem M5: a hairpin family of all sizes, with uridine and with N1-methylpseudouridine.

The words `Uᵖ C⁸ Aᵖ C` and `m1Ψᵖ C⁸ Aᵖ C` with the target of `p` stacked pairs around a loop of eight C's and one unpaired
site at the 3' end (`FullTurner.hp p`).

* `m5_U`: for every `p ≥ 8` the target is the unique optimum of `Uᵖ C⁸ Aᵖ C` in Full Turner 2004, energy `630 − 90 p`,
  and every other structure costs at least 40 dcal/mol more; the structure without the outer pair costs exactly 40 more.
* `m5_m1Psi`: for every `p ≥ 6` the target is the unique optimum of `m1Ψᵖ C⁸ Aᵖ C`, energy `633 − 123 p`, gap exactly
  73 dcal/mol, attained by the same structure.
* `m5_ddG`: `ΔG(m1Ψ) − ΔG(U) = 3 − 33 p` for every `p ≥ 1`: each m1Ψ·A stack is 0.33 kcal/mol more stable than the U·A
  stack, and the loop and the exterior contexts add 0.36 kcal/mol in total.

The two families are instances of one argument (`HFam`): pairs only between the first and the third block, interior loops
that depend only on their numbers of unpaired sites, four hairpin cases and four exterior cases.  The conditions of the
argument are linear inequalities between eleven numbers, checked by `decide` for each instance.
Author: Pomirleanu Vlad-Andrei
-/
import Modified.Energy
import FullTurner.InfiniteFamily
namespace Modified
open Turner (Base SS site legalGU dots stem size_dots tops_dots size_stem)
open FullTurner (Loops ptype initiation mismatch terminal table1 interiorT le_initiation terminal_nonneg)
open FullTurner.Params (mismatchH)

/-! ## The abstract family -/

/-- A family of hairpins: pairs exactly between the sites `i < p` and `p + 8 ≤ j < 2 p + 8` of a word of length
`2 p + 9`; interior loops given by a function `F` of the numbers of unpaired sites; hairpins with `a` extra sites of the
first block and `b` of the third block in the loop; four values of the exterior loop. -/
structure HFam (L : Loops) (p : Nat) where
  F : Nat → Nat → Int
  σ : Int
  X : Int
  H00 : Int
  Hu : Int
  Ha : Int
  Hab : Int
  e00 : Int
  e01 : Int
  e10 : Int
  e11 : Int
  pair_iff : ∀ {i j}, j < 2 * p + 9 → (L.pair i j = true ↔ i < p ∧ p + 8 ≤ j ∧ j < 2 * p + 8)
  interior : ∀ {i j k l}, j < 2 * p + 9 → L.pair i j = true → L.pair k l = true → i < k → l < j →
    L.interior i j k l = F (k - (i + 1)) (j - (l + 1))
  F00 : F 0 0 = σ
  Fge : ∀ {s t}, ¬ (s = 0 ∧ t = 0) → X ≤ F s t
  hairpin : ∀ {i j a b}, L.pair i j = true → i + a + 1 = p → j = p + 8 + b → b < p →
    (a = 0 → b = 0 → L.hairpin i j = H00) ∧ (0 < a → b = 0 → Hu ≤ L.hairpin i j) ∧
    (a = 0 → 0 < b → Ha ≤ L.hairpin i j) ∧ (0 < a → 0 < b → Hab ≤ L.hairpin i j)
  ext : ∀ {i j}, j < 2 * p + 9 → L.pair i j = true →
    L.ext i j = if i = 0 then (if j = 2 * p + 7 then e00 else e01) else if j = 2 * p + 7 then e10 else e11

theorem st_nonpos {σ : Int} (hσ : σ ≤ 0) (a : Nat) : σ * (a : Int) ≤ 0 := by
  have := Int.mul_le_mul_of_nonpos_left hσ (show (0 : Int) ≤ a by omega)
  simpa using this

theorem st_le {σ : Int} (hσ : σ ≤ 0) {a b : Nat} (hab : b < a) : σ * (a : Int) ≤ σ * (b : Int) + σ := by
  have := Int.mul_le_mul_of_nonpos_left hσ (show (b : Int) + 1 ≤ a by omega)
  rw [Int.mul_add, Int.mul_one] at this; exact this

theorem st_succ (σ : Int) {a b : Nat} (hab : a = b + 1) : σ * (a : Int) = σ * (b : Int) + σ := by
  subst hab; push_cast; rw [Int.mul_add, Int.mul_one]

namespace HFam
variable {L : Loops} {p : Nat} (h : HFam L p)
include h

/-- The conditions of the lower bounds. -/
def Lower : Prop :=
  h.σ ≤ 0 ∧ h.σ ≤ h.X ∧ h.H00 ≤ h.Hab ∧ h.Hu ≤ h.Hab ∧ h.Ha ≤ h.Hab ∧ h.H00 + h.σ ≤ h.X + h.Ha ∧ h.H00 + h.σ ≤ h.X + h.Hu ∧
  h.Hu + h.σ ≤ h.X + h.Ha ∧ h.Hu + h.σ ≤ h.X + h.H00 ∧ h.Ha + h.σ ≤ h.X + h.H00 ∧ h.Ha + h.σ ≤ h.X + h.Hu

/-- The conditions of the gap `γ`. -/
def Gap (γ : Int) : Prop :=
  1 ≤ γ ∧ h.H00 + h.σ + γ ≤ h.Hab ∧ h.H00 + h.σ + γ ≤ h.X + h.Ha ∧ h.σ + γ ≤ h.X ∧ h.H00 + h.σ + γ ≤ h.X + h.Hu ∧
  h.e00 + h.H00 + h.σ + γ ≤ h.e01 + h.Hu ∧ h.e00 + h.H00 + h.σ + γ ≤ h.e10 + h.Ha ∧ h.e00 + h.σ + γ ≤ h.e11 ∧
  h.e00 + h.H00 + h.σ + γ ≤ h.e11 + h.Hu ∧ h.e00 + h.H00 + h.σ + γ ≤ h.e11 + h.Ha

theorem tops_le {S : SS} {i : Nat} (hs : i + S.size ≤ 2 * p + 9) (hok : L.ok i S = true) : (S.tops i).length ≤ 1 := by
  match ht : S.tops i with
  | [] => simp
  | [_] => simp
  | (k, y) :: (k', y') :: t =>
    exfalso
    have h1 := Turner.SS.tops_ordered S i k y k' y' t ht
    have m1 : (k, y) ∈ S.tops i := by rw [ht]; simp
    have m2 : (k', y') ∈ S.tops i := by rw [ht]; simp
    have r1 := S.tops_range _ _ _ m1
    have r2 := S.tops_range _ _ _ m2
    have := (h.pair_iff (by omega)).1 (L.ok_tops S i hok k y m1).1
    have := (h.pair_iff (by omega)).1 (L.ok_tops S i hok k' y' m2).1
    omega

/-- Lower bounds for the content `x` of the pair `(i, p + 8 + b)` with `i + a + 1 = p`. -/
theorem arc_lower (hg : h.Lower) : ∀ n (x : SS), x.size ≤ n → ∀ i a b, i + a + 1 = p → i + x.size + 1 = p + 8 + b →
    b < p → L.ok (i + 1) x = true →
    (a = b → h.H00 + h.σ * (a : Int) ≤ L.arcE i x) ∧ (b < a → h.Hu + h.σ * (b : Int) ≤ L.arcE i x) ∧
    (a < b → h.Ha + h.σ * (a : Int) ≤ L.arcE i x) := by
  obtain ⟨g0, g1, g2, g3, g4, g5, g6, g7, g8, g9, g10⟩ := hg
  intro n
  induction n with
  | zero => intro x hx i a b ha hb; omega
  | succ n ih =>
    intro x hx i a b ha hb hbp hok
    have hp : L.pair i (i + x.size + 1) = true := (h.pair_iff (by omega)).2 ⟨by omega, by omega, by omega⟩
    have hl := h.tops_le (S := x) (i := i + 1) (by omega) hok
    have sa := st_nonpos g0 a
    have sb := st_nonpos g0 b
    match ht : x.tops (i + 1) with
    | [] =>
      rw [Loops.arcE_hairpin _ ht]
      have hh := h.hairpin hp ha hb hbp
      refine ⟨fun e => ?_, fun e => ?_, fun e => ?_⟩
      · rcases Nat.eq_zero_or_pos a with h0 | h0
        · have := hh.1 h0 (by omega); omega
        · have := hh.2.2.2 h0 (by omega); omega
      · rcases Nat.eq_zero_or_pos b with h0 | h0
        · have := hh.2.1 (by omega) h0; omega
        · have := hh.2.2.2 (by omega) h0; omega
      · rcases Nat.eq_zero_or_pos a with h0 | h0
        · have := hh.2.2.1 h0 (by omega); omega
        · have := hh.2.2.2 h0 (by omega); omega
    | _ :: _ :: _ => rw [ht] at hl; simp at hl
    | [(k, y)] =>
      rw [Loops.arcE_interior _ ht]
      have hm : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hr := x.tops_range _ _ _ hm
      obtain ⟨hq, hy⟩ := L.ok_tops x _ hok _ _ hm
      obtain ⟨q1, q2, q3⟩ := (h.pair_iff (by omega)).1 hq
      rw [h.interior (by omega) hp hq (by omega) (by omega)]
      obtain ⟨a', ha'⟩ : ∃ a', k + a' + 1 = p := ⟨p - 1 - k, by omega⟩
      obtain ⟨b', hb'⟩ : ∃ b', k + y.size + 1 = p + 8 + b' := ⟨k + y.size + 1 - (p + 8), by omega⟩
      have hin := ih y (by omega) k a' b' ha' hb' (by omega) hy
      by_cases hs : k - (i + 1) = 0 ∧ i + x.size + 1 - (k + y.size + 1 + 1) = 0
      · rw [hs.1, hs.2, h.F00]
        have ea := st_succ h.σ (show a = a' + 1 by omega)
        have eb := st_succ h.σ (show b = b' + 1 by omega)
        refine ⟨fun e => ?_, fun e => ?_, fun e => ?_⟩
        · have := hin.1 (by omega); omega
        · have := hin.2.1 (by omega); omega
        · have := hin.2.2 (by omega); omega
      · have hI := h.Fge hs
        have l1 := st_le g0 (show a' < a by omega)
        have l2 := st_le g0 (show b' < b by omega)
        refine ⟨fun e => ?_, fun e => ?_, fun e => ?_⟩
        · subst e
          rcases Nat.lt_trichotomy a' b' with h0 | h0 | h0
          · have := hin.2.2 h0; omega
          · have := hin.1 h0; omega
          · have := hin.2.1 h0; omega
        · rcases Nat.lt_trichotomy a' b' with h0 | h0 | h0
          · have := hin.2.2 h0; have := st_le g0 (show a' < b by omega); omega
          · subst h0; have := hin.1 rfl; omega
          · have := hin.2.1 h0; omega
        · rcases Nat.lt_trichotomy a' b' with h0 | h0 | h0
          · have := hin.2.2 h0; omega
          · have := hin.1 h0; omega
          · have := hin.2.1 h0; have := st_le g0 (show b' < a by omega); omega

/-- Contents of a pair on the diagonal that differ from the stem cost at least `γ` more. -/
theorem arc_avoid (hg : h.Lower) {γ : Int} (hγ : h.Gap γ) : ∀ a (x : SS) i, i + a + 1 = p → x.size = 2 * a + 8 →
    L.ok (i + 1) x = true → x ≠ stem a (dots 8) → h.H00 + h.σ * (a : Int) + γ ≤ L.arcE i x := by
  have g0 := hg.1
  obtain ⟨_, a1, a2, a3, a4, _⟩ := hγ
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
        have := (h.pair_iff (by omega)).1 (L.ok_tops x _ hok _ _ hm).1
        omega
    have := Turner.eq_dots ht
    rw [hx] at this; exact this
  | succ a ih =>
    intro x i ha hx hok hne
    have hp : L.pair i (i + x.size + 1) = true := (h.pair_iff (by omega)).2 ⟨by omega, by omega, by omega⟩
    have hl := h.tops_le (S := x) (i := i + 1) (by omega) hok
    have l0 := st_le g0 (show 0 < a + 1 by omega)
    have z : h.σ * ((0 : Nat) : Int) = 0 := by simp
    match ht : x.tops (i + 1) with
    | [] =>
      rw [Loops.arcE_hairpin _ ht]
      have := (h.hairpin (a := a + 1) (b := a + 1) hp (by omega) (by omega) (by omega)).2.2.2 (by omega) (by omega)
      omega
    | _ :: _ :: _ => rw [ht] at hl; simp at hl
    | [(k, y)] =>
      rw [Loops.arcE_interior _ ht]
      have hm : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hr := x.tops_range _ _ _ hm
      obtain ⟨hq, hy⟩ := L.ok_tops x _ hok _ _ hm
      obtain ⟨q1, q2, q3⟩ := (h.pair_iff (by omega)).1 hq
      rw [h.interior (by omega) hp hq (by omega) (by omega)]
      obtain ⟨a', ha'⟩ : ∃ a', k + a' + 1 = p := ⟨p - 1 - k, by omega⟩
      obtain ⟨b', hb'⟩ : ∃ b', k + y.size + 1 = p + 8 + b' := ⟨k + y.size + 1 - (p + 8), by omega⟩
      by_cases hs : k - (i + 1) = 0 ∧ i + x.size + 1 - (k + y.size + 1 + 1) = 0
      · rw [hs.1, hs.2, h.F00]
        have hk : k = i + 1 := by omega
        have hy' : y ≠ stem a (dots 8) := by
          rintro rfl
          refine hne (Turner.SS.eq_of_tops x _ (i + 1) (by simp [hx]) ?_)
          rw [ht, hk]; simp [stem, Turner.SS.tops]
        have := ih y k (by omega) (by omega) hy hy'
        have ea := st_succ h.σ (show a + 1 = a + 1 by rfl)
        omega
      · have hI := h.Fge hs
        have hin := h.arc_lower hg _ y (Nat.le_refl _) k a' b' ha' hb' (by omega) hy
        have l1 := st_le g0 (show a' < a + 1 by omega)
        have l2 := st_le g0 (show b' < a + 1 by omega)
        rcases Nat.lt_trichotomy a' b' with h0 | h0 | h0
        · have := hin.2.2 h0; omega
        · subst h0; have := hin.1 rfl; omega
        · have := hin.2.1 h0; omega

/-! ### Energies of stems -/

theorem stem_energy (Lp : Nat) : ∀ m i, L.pair i (i + (2 * m + Lp) + 1) = true → i + (2 * m + Lp) + 1 < 2 * p + 9 →
    L.pair (i + m) (i + m + Lp + 1) = true →
    L.arcE i (stem m (dots Lp)) = L.hairpin (i + m) (i + m + Lp + 1) + h.σ * (m : Int) := by
  intro m
  induction m with
  | zero =>
    intro i _ _ _
    simp only [stem]
    rw [Loops.arcE_hairpin _ (by simp)]
    simp
  | succ m ih =>
    intro i h1 hn h2
    obtain ⟨a1, a2, a3⟩ := (h.pair_iff hn).1 h1
    obtain ⟨b1, b2, b3⟩ := (h.pair_iff (by omega)).1 h2
    have h3 : L.pair (i + 1) (i + 1 + (2 * m + Lp) + 1) = true := (h.pair_iff (by omega)).2 ⟨by omega, by omega, by omega⟩
    simp only [stem, Loops.arcE_stack, size_stem, size_dots]
    have e : i + (2 * m + Lp) + 2 = i + 1 + (2 * m + Lp) + 1 := by omega
    rw [show i + (2 * (m + 1) + Lp) + 1 = i + (2 * m + Lp) + 3 by omega] at h1 hn
    rw [h.interior hn h1 (by rw [e]; exact h3) (by omega) (by omega), show i + 1 - (i + 1) = 0 by omega,
      show i + (2 * m + Lp) + 3 - (i + (2 * m + Lp) + 2 + 1) = 0 by omega, h.F00,
      ih (i + 1) h3 (by omega) (by rw [show i + 1 + m = i + (m + 1) by omega]; exact h2), show i + 1 + m = i + (m + 1) by omega]
    have := st_succ h.σ (show m + 1 = m + 1 by rfl)
    push_cast at this ⊢
    omega

theorem ok_stem (Lp : Nat) : ∀ m i, i + m ≤ p → p + 8 ≤ i + m + Lp → i + 2 * m + Lp ≤ 2 * p + 8 →
    L.ok i (stem m (dots Lp)) = true := by
  intro m
  induction m with
  | zero => intro i _ _ _; exact Loops.ok_dots _ _ _
  | succ m ih =>
    intro i h1 h2 h3
    simp only [stem, Loops.ok, size_stem, size_dots, Bool.and_true, Bool.and_eq_true]
    exact ⟨(h.pair_iff (by omega)).2 ⟨by omega, by omega, by omega⟩, ih (i + 1) (by omega) (by omega) (by omega)⟩

omit h in
theorem forestE_tops (S : SS) : ∀ i, L.forestE L.extCtx i S =
    ((S.tops i).map fun q => L.ext q.1 (q.1 + q.2.size + 1) + L.arcE q.1 q.2).sum := by
  induction S with
  | nil => intro i; rfl
  | dot r ih =>
    intro i
    have := ih (i + 1)
    simp only [Loops.forestE, Turner.SS.tops]
    rw [this]; exact Int.zero_add _
  | arc x r _ ihr => intro i; simp only [Loops.forestE, Turner.SS.tops, List.map_cons, List.sum_cons, ihr]; rfl

/-- The target: `p` pairs around eight sites, one site at the 3' end. -/
theorem energy_target (hp1 : 1 ≤ p) : L.energy (FullTurner.hp p) = h.e00 + h.H00 + h.σ * ((p - 1 : Nat) : Int) := by
  obtain ⟨m, rfl⟩ : ∃ m, p = m + 1 := ⟨p - 1, by omega⟩
  have p1 : L.pair 0 (0 + (2 * m + 8) + 1) = true := (h.pair_iff (by omega)).2 ⟨by omega, by omega, by omega⟩
  have p2 : L.pair (0 + m) (0 + m + 8 + 1) = true := (h.pair_iff (by omega)).2 ⟨by omega, by omega, by omega⟩
  rw [Loops.energy_forest, forestE_tops]
  simp only [FullTurner.hp, stem, Turner.SS.append, Turner.SS.tops, List.map_cons, List.map_nil, List.sum_cons,
    List.sum_nil, Int.add_zero, size_stem, size_dots]
  rw [h.stem_energy 8 m 0 p1 (by omega) p2, h.ext (by omega) p1, ite_eq_left rfl, ite_eq_left (by omega),
    (h.hairpin (a := 0) (b := 0) p2 (by omega) (by omega) (by omega)).1 rfl rfl, Nat.add_sub_cancel]
  omega

omit h in
/-- The best other structure: the target without its outer pair (`m + 1` pairs for `p = m + 2`). -/
def rival (m : Nat) : SS := .dot ((stem (m + 1) (dots 8)).append (dots 2))

theorem energy_rival (m : Nat) (hp : p = m + 2) : L.energy (rival m) = h.e11 + h.H00 + h.σ * (m : Int) := by
  subst hp
  have p1 : L.pair 1 (1 + (2 * m + 8) + 1) = true := (h.pair_iff (by omega)).2 ⟨by omega, by omega, by omega⟩
  have p2 : L.pair (1 + m) (1 + m + 8 + 1) = true := (h.pair_iff (by omega)).2 ⟨by omega, by omega, by omega⟩
  rw [Loops.energy_forest, forestE_tops]
  simp only [rival, stem, Turner.SS.append, Turner.SS.tops, tops_dots, List.map_cons, List.map_nil, List.sum_cons,
    List.sum_nil, Int.add_zero, size_stem, size_dots]
  rw [h.stem_energy 8 m 1 p1 (by omega) p2, h.ext (by omega) p1, ite_eq_right (by omega), ite_eq_right (by omega),
    (h.hairpin (a := 0) (b := 0) p2 (by omega) (by omega) (by omega)).1 rfl rfl]
  omega

/-- **The abstract family has a unique optimum** with gap `γ`, as soon as the empty structure is `γ` above the target. -/
theorem unique (hg : h.Lower) {γ : Int} (hγ : h.Gap γ) (hp2 : 2 ≤ p)
    (hE : h.e00 + h.H00 + h.σ * ((p - 1 : Nat) : Int) + γ ≤ 0) (hc : L.Compat (2 * p + 9) (FullTurner.hp p)) :
    L.Unique (2 * p + 9) (FullTurner.hp p) γ := by
  have g0 := hg.1
  obtain ⟨c0, a1, a2, a3, a4, t1, t2, t3, t4, t5⟩ := hγ
  refine ⟨c0, hc, fun S hS hne => ?_⟩
  rw [h.energy_target (by omega), Loops.energy_forest, forestE_tops]
  have hn : S.size = 2 * p + 9 := hS.1
  have hl := h.tops_le (S := S) (i := 0) (by omega) hS.2
  match ht : S.tops 0 with
  | [] => simp only [List.map_nil, List.sum_nil]; omega
  | _ :: _ :: _ => rw [ht] at hl; simp at hl
  | [(k, y)] =>
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Int.add_zero]
    have hm : (k, y) ∈ S.tops 0 := by rw [ht]; exact List.mem_cons_self ..
    have hr := S.tops_range _ _ _ hm
    obtain ⟨hq, hy⟩ := L.ok_tops S _ hS.2 _ _ hm
    obtain ⟨q1, q2, q3⟩ := (h.pair_iff (by omega)).1 hq
    rw [h.ext (by omega) hq]
    obtain ⟨a, ha⟩ : ∃ a, k + a + 1 = p := ⟨p - 1 - k, by omega⟩
    obtain ⟨b, hb⟩ : ∃ b, k + y.size + 1 = p + 8 + b := ⟨k + y.size + 1 - (p + 8), by omega⟩
    have hin := h.arc_lower hg _ y (Nat.le_refl _) k a b ha hb (by omega) hy
    by_cases hk : k = 0
    · rw [ite_eq_left hk]
      by_cases hj : k + y.size + 1 = 2 * p + 7
      · rw [ite_eq_left hj]
        have hy' : y ≠ stem a (dots 8) := by
          rintro rfl
          refine hne (Turner.SS.eq_of_tops S (FullTurner.hp p) 0 (by rw [hn, FullTurner.size_hp]) ?_)
          rw [ht, hk, show p = a + 1 by omega]
          simp [FullTurner.hp, stem, Turner.SS.append, Turner.SS.tops]
        have := h.arc_avoid hg ⟨c0, a1, a2, a3, a4, t1, t2, t3, t4, t5⟩ a y k ha (by omega) hy hy'
        rw [show p - 1 = a by omega]
        omega
      · rw [ite_eq_right hj]
        have := hin.2.1 (by omega)
        have := st_le g0 (show b < p - 1 by omega)
        omega
    · rw [ite_eq_right hk]
      by_cases hj : k + y.size + 1 = 2 * p + 7
      · rw [ite_eq_left hj]
        have := hin.2.2 (by omega)
        have := st_le g0 (show a < p - 1 by omega)
        omega
      · rw [ite_eq_right hj]
        rcases Nat.lt_trichotomy a b with h0 | h0 | h0
        · have := hin.2.2 h0; have := st_le g0 (show a < p - 1 by omega); omega
        · have := hin.1 h0; have := st_le g0 (show a < p - 1 by omega); omega
        · have := hin.2.1 h0; have := st_le g0 (show b < p - 1 by omega); omega

omit h in
theorem rival_ne (m : Nat) : rival m ≠ FullTurner.hp (m + 2) := by
  intro e
  have := congrArg (fun S : SS => S.tops 0) e
  simp [rival, FullTurner.hp, stem, Turner.SS.append, Turner.SS.tops] at this

theorem rival_ok (m : Nat) (hp : p = m + 2) : L.ok 0 (rival m) = true := by
  subst hp
  simp only [rival, Loops.ok, Loops.ok_append, Loops.ok_dots, Bool.and_true]
  exact h.ok_stem 8 (m + 1) 1 (by omega) (by omega) (by omega)

end HFam

/-! ## The target and the rival are structures -/

theorem HFam.compat {L : Loops} {p : Nat} (h : HFam L p) : L.Compat (2 * p + 9) (FullTurner.hp p) := by
  refine ⟨by rw [FullTurner.size_hp], ?_⟩
  simp only [FullTurner.hp, Loops.ok_append, Loops.ok, Bool.and_true]
  exact h.ok_stem 8 p 0 (by omega) (by omega) (by omega)

theorem HFam.rival_compat {L : Loops} {p m : Nat} (h : HFam L p) (hp : p = m + 2) : L.Compat (2 * p + 9) (HFam.rival m) := by
  refine ⟨?_, h.rival_ok m hp⟩
  subst hp; simp [HFam.rival, Turner.SS.size, size_stem, size_dots, Turner.SS.size_append]; omega

/-! ## Uridine: `Uᵖ C⁸ Aᵖ C` in Full Turner 2004 -/

/-- `Uᵖ C⁸ Aᵖ C` -/
def uWord (p : Nat) : List Base := List.replicate p .U ++ (List.replicate 8 .C ++ (List.replicate p .A ++ [.C]))

theorem length_uWord (p : Nat) : (uWord p).length = 2 * p + 9 := by simp [uWord]; omega

theorem getD_block {α : Type} (x y z e d : α) (p i : Nat) (hi : i < 2 * p + 9) :
    (List.replicate p x ++ (List.replicate 8 y ++ (List.replicate p z ++ [e]))).getD i d =
      if i < p then x else if i < p + 8 then y else if i < 2 * p + 8 then z else e := by
  rw [List.getD_eq_getElem?_getD]
  by_cases h1 : i < p
  · rw [List.getElem?_append_left (by simpa using h1), List.getElem?_replicate]; simp [h1]
  · rw [List.getElem?_append_right (by simpa using h1), List.length_replicate]
    by_cases h2 : i < p + 8
    · rw [List.getElem?_append_left (by simp only [List.length_replicate]; omega), List.getElem?_replicate]
      simp [h1, h2, show i - p < 8 by omega]
    · rw [List.getElem?_append_right (by simp only [List.length_replicate]; omega), List.length_replicate]
      by_cases h3 : i < 2 * p + 8
      · rw [List.getElem?_append_left (by simp only [List.length_replicate]; omega), List.getElem?_replicate]
        simp only [h1, h2, h3, ite_true, ite_false, show i - p - 8 < p by omega, Option.getD_some, decide_true]
      · rw [List.getElem?_append_right (by simp only [List.length_replicate]; omega), List.length_replicate,
          show i - p - 8 - p = 0 by omega]
        simp [h1, h2, h3]

section U
variable {p : Nat}

theorem site_u {i : Nat} (hi : i < 2 * p + 9) : site (uWord p) i =
    if i < p then .U else if i < p + 8 then .C else if i < 2 * p + 8 then .A else .C := getD_block _ _ _ _ _ p i hi

theorem su_U {i : Nat} (h : i < p) : site (uWord p) i = .U := by rw [site_u (by omega), if_pos h]
theorem su_C {i : Nat} (h1 : p ≤ i) (h2 : i < p + 8) : site (uWord p) i = .C := by
  rw [site_u (by omega), if_neg (by omega), if_pos h2]
theorem su_A {i : Nat} (h1 : p + 8 ≤ i) (h2 : i < 2 * p + 8) : site (uWord p) i = .A := by
  rw [site_u (by omega), if_neg (by omega), if_neg (by omega), if_pos h2]
theorem su_end : site (uWord p) (2 * p + 8) = .C := by
  rw [site_u (by omega), if_neg (by omega), if_neg (by omega), if_neg (by omega)]

/-- Every pair joins a U of the first block and an A of the third block. -/
theorem pair_u {i j : Nat} (hj : j < 2 * p + 9) :
    (FullTurner.full (uWord p)).pair i j = true ↔ i < p ∧ p + 8 ≤ j ∧ j < 2 * p + 8 := by
  have h0 : (FullTurner.full (uWord p)).pair i j = true ↔ i + 4 ≤ j ∧ legalGU (site (uWord p) i) (site (uWord p) j) = true := by
    simp [FullTurner.loopsOf]
  rw [h0]
  constructor
  · rintro ⟨h1, h2⟩
    rw [site_u (show i < 2 * p + 9 by omega), site_u hj] at h2
    split_ifs at h2 <;> first | omega | simp [legalGU] at h2
  · rintro ⟨h1, h2, h3⟩
    exact ⟨by omega, by rw [su_U h1, su_A h2 h3]; rfl⟩

/-- Interior loops between two pairs of the family. -/
def famU (s t : Nat) : Int := interiorT s t (ptype .U .A) (ptype .A .U) .U .A .A .U

theorem interior_u {i j k l : Nat} (hj : j < 2 * p + 9) (h1 : (FullTurner.full (uWord p)).pair i j = true)
    (h2 : (FullTurner.full (uWord p)).pair k l = true) (hik : i < k) (hlj : l < j) :
    (FullTurner.full (uWord p)).interior i j k l = famU (k - (i + 1)) (j - (l + 1)) := by
  obtain ⟨a1, a2, a3⟩ := (pair_u hj).1 h1
  obtain ⟨b1, b2, b3⟩ := (pair_u (show l < 2 * p + 9 by omega)).1 h2
  change FullTurner.interiorE (site (uWord p)) i j k l = _
  unfold FullTurner.interiorE famU
  rw [su_U a1, su_A a2 a3, su_U b1, su_A b2 b3, su_U (show i + 1 < p by omega), su_A (show p + 8 ≤ j - 1 by omega) (by omega),
    su_A (show p + 8 ≤ l + 1 by omega) (by omega), su_U (show k - 1 < p by omega)]

theorem famU_stack : famU 0 0 = -90 := by decide +kernel

theorem famU_ge {s t : Nat} (h : ¬ (s = 0 ∧ t = 0)) : 0 ≤ famU s t := by
  unfold famU interiorT
  split
  · omega
  · decide +kernel
  · decide +kernel
  · rename_i b
    have := FullTurner.bulge_ge (l := b + 2) (by omega)
    have := terminal_nonneg (ptype .U .A); have := terminal_nonneg (ptype .A .U); omega
  · rename_i a
    have := FullTurner.bulge_ge (l := a + 2) (by omega)
    have := terminal_nonneg (ptype .U .A); have := terminal_nonneg (ptype .A .U); omega
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · rename_i b; exact Int.le_trans (by decide) (FullTurner.mixed_ge (by omega) (by decide +kernel))
  · rename_i a; exact Int.le_trans (by decide) (FullTurner.mixed_ge (by omega) (by decide +kernel))
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · have hs : 2 ≤ s + t := by
      rcases s with _ | _ | s <;> rcases t with _ | _ | t <;> first | omega | simp_all
    exact Int.le_trans (by decide) (FullTurner.mixed_ge hs (by decide +kernel))

theorem hairpin_u {i j : Nat} (h : (FullTurner.full (uWord p)).pair i j = true) (hj : j < 2 * p + 9) :
    (FullTurner.full (uWord p)).hairpin i j = initiation FullTurner.Params.hairpin (j - (i + 1)) +
      mismatch FullTurner.Params.mismatchH (ptype .U .A) (site (uWord p) (i + 1)) (site (uWord p) (j - 1)) := by
  obtain ⟨a1, a2, a3⟩ := (pair_u hj).1 h
  change FullTurner.hairpinE (site (uWord p)) i j = _
  unfold FullTurner.hairpinE FullTurner.special
  rw [if_neg (by omega), su_U a1, su_A a2 a3, if_neg (show ¬ j = i + 4 by omega)]

theorem hairpin_ge_u {i j a b : Nat} (h : (FullTurner.full (uWord p)).pair i j = true) (ha : i + a + 1 = p)
    (hb : j = p + 8 + b) (hbp : b < p) :
    (a = 0 → b = 0 → (FullTurner.full (uWord p)).hairpin i j = 540) ∧ (0 < a → b = 0 → 630 ≤ (FullTurner.full (uWord p)).hairpin i j) ∧
    (a = 0 → 0 < b → 620 ≤ (FullTurner.full (uWord p)).hairpin i j) ∧
    (0 < a → 0 < b → 630 ≤ (FullTurner.full (uWord p)).hairpin i j) := by
  have e := hairpin_u h (by omega)
  have h9 : ∀ {l}, 9 ≤ l → 640 ≤ initiation FullTurner.Params.hairpin l := fun hl => le_initiation (lo := 9) (by decide +kernel) (by decide) hl
  have h10 : ∀ {l}, 10 ≤ l → 650 ≤ initiation FullTurner.Params.hairpin l := fun hl => le_initiation (lo := 10) (by decide +kernel) (by decide) hl
  have mCC : mismatch FullTurner.Params.mismatchH (ptype .U .A) .C .C = -10 := by decide +kernel
  have mUC : mismatch FullTurner.Params.mismatchH (ptype .U .A) .U .C = -10 := by decide +kernel
  have mCA : mismatch FullTurner.Params.mismatchH (ptype .U .A) .C .A = -20 := by decide +kernel
  have mUA : mismatch FullTurner.Params.mismatchH (ptype .U .A) .U .A = -20 := by decide +kernel
  refine ⟨fun h1 h2 => ?_, fun h1 h2 => ?_, fun h1 h2 => ?_, fun h1 h2 => ?_⟩
  · rw [e, su_C (by omega) (by omega), su_C (by omega) (by omega), mCC, show j - (i + 1) = 8 by omega]; decide +kernel
  · rw [e, su_U (by omega), su_C (by omega) (by omega), mUC]
    have := h9 (l := j - (i + 1)) (by omega); omega
  · rw [e, su_C (by omega) (by omega), su_A (by omega) (by omega), mCA]
    have := h9 (l := j - (i + 1)) (by omega); omega
  · rw [e, su_U (by omega), su_A (by omega) (by omega), mUA]
    have := h10 (l := j - (i + 1)) (by omega); omega

theorem ext_u {i j : Nat} (hj : j < 2 * p + 9) (h : (FullTurner.full (uWord p)).pair i j = true) :
    (FullTurner.full (uWord p)).ext i j = if i = 0 then (if j = 2 * p + 7 then 0 else -30) else if j = 2 * p + 7 then -20 else -50 := by
  obtain ⟨a1, a2, a3⟩ := (pair_u hj).1 h
  change FullTurner.extE true (uWord p).length (site (uWord p)) i j = _
  rw [FullTurner.extE_eq, length_uWord, su_U a1, su_A a2 a3, decide_eq_true (show j + 1 < 2 * p + 9 by omega)]
  by_cases hi : i = 0
  · subst hi
    rw [if_pos rfl]
    by_cases hj' : j = 2 * p + 7
    · rw [if_pos hj', show j + 1 = 2 * p + 8 by omega, su_end]
      have : ∀ x, FullTurner.extV false true (ptype .U .A) x .C = 0 := by intro x; cases x <;> decide +kernel
      simpa using this _
    · rw [if_neg hj', su_A (show p + 8 ≤ j + 1 by omega) (by omega)]
      have : ∀ x, FullTurner.extV false true (ptype .U .A) x .A = -30 := by intro x; cases x <;> decide +kernel
      simpa using this _
  · rw [if_neg hi, decide_eq_true (show 0 < i by omega), su_U (show i - 1 < p by omega)]
    by_cases hj' : j = 2 * p + 7
    · rw [if_pos hj', show j + 1 = 2 * p + 8 by omega, su_end]; decide +kernel
    · rw [if_neg hj', su_A (show p + 8 ≤ j + 1 by omega) (by omega)]; decide +kernel

/-- The family with U. -/
def uFam (p : Nat) : HFam (FullTurner.full (uWord p)) p where
  F := famU
  σ := -90
  X := 0
  H00 := 540
  Hu := 630
  Ha := 620
  Hab := 630
  e00 := 0
  e01 := -30
  e10 := -20
  e11 := -50
  pair_iff := pair_u
  interior := interior_u
  F00 := famU_stack
  Fge := famU_ge
  hairpin := hairpin_ge_u
  ext := ext_u

end U

/-- **Theorem M5 with uridine.**  For every `p ≥ 8` the hairpin of `p` pairs is the unique optimum of `Uᵖ C⁸ Aᵖ C`, with
energy `630 − 90 p`; every other structure costs at least 40 dcal/mol more, and the structure without the outer pair costs
exactly 40 more. -/
theorem m5_U {p : Nat} (hp : 8 ≤ p) :
    FullTurner.UniqueMFE (uWord p) (FullTurner.hp p) 40 ∧ FullTurner.energy (uWord p) (FullTurner.hp p) = 630 - 90 * (p : Int) ∧
    FullTurner.Compat (uWord p) (HFam.rival (p - 2)) ∧ HFam.rival (p - 2) ≠ FullTurner.hp p ∧
    FullTurner.energy (uWord p) (HFam.rival (p - 2)) = FullTurner.energy (uWord p) (FullTurner.hp p) + 40 := by
  have hE := (uFam p).energy_target (by omega)
  have hR := (uFam p).energy_rival (p - 2) (by omega)
  simp only [uFam] at hE hR
  have hpc : ((p - 1 : Nat) : Int) = (p : Int) - 1 := by omega
  have hpc2 : ((p - 2 : Nat) : Int) = (p : Int) - 2 := by omega
  rw [hpc] at hE; rw [hpc2] at hR
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · unfold FullTurner.UniqueMFE; rw [length_uWord]
    exact (uFam p).unique (by simp only [HFam.Lower, uFam]; decide) (by simp only [HFam.Gap, uFam]; decide) (by omega)
      (by simp only [uFam]; omega) (uFam p).compat
  · change (FullTurner.full (uWord p)).energy _ = _; rw [hE]; ring
  · unfold FullTurner.Compat; rw [length_uWord]; exact (uFam p).rival_compat (by omega)
  · have := HFam.rival_ne (p - 2); rwa [show p - 2 + 2 = p by omega] at this
  · change (FullTurner.full (uWord p)).energy _ = (FullTurner.full (uWord p)).energy _ + 40; rw [hE, hR]; ring

/-! ## N1-methylpseudouridine: `m1Ψᵖ C⁸ Aᵖ C` -/

/-- `m1Ψᵖ C⁸ Aᵖ C` -/
def mWord (p : Nat) : List MBase := List.replicate p .M ++ (List.replicate 8 .C ++ (List.replicate p .A ++ [.C]))

theorem length_mWord (p : Nat) : (mWord p).length = 2 * p + 9 := by simp [mWord]; omega

theorem fallback_mWord (p : Nat) : fallbackWord (mWord p) = uWord p := by
  simp [fallbackWord, mWord, uWord, List.map_replicate, MBase.fallback]

theorem mWord_subst (p : Nat) : mWord p = subst .U .M (unmodified (uWord p)) := by
  simp [mWord, uWord, subst, unmodified, List.map_replicate, MBase.ofBase]

section M
variable {p : Nat}

theorem msite_m {i : Nat} (hi : i < 2 * p + 9) : msite (mWord p) i =
    if i < p then .M else if i < p + 8 then .C else if i < 2 * p + 8 then .A else .C := getD_block _ _ _ _ _ p i hi

theorem sm_M {i : Nat} (h : i < p) : msite (mWord p) i = .M := by rw [msite_m (by omega), if_pos h]
theorem sm_C {i : Nat} (h1 : p ≤ i) (h2 : i < p + 8) : msite (mWord p) i = .C := by
  rw [msite_m (by omega), if_neg (by omega), if_pos h2]
theorem sm_A {i : Nat} (h1 : p + 8 ≤ i) (h2 : i < 2 * p + 8) : msite (mWord p) i = .A := by
  rw [msite_m (by omega), if_neg (by omega), if_neg (by omega), if_pos h2]
theorem sm_end : msite (mWord p) (2 * p + 8) = .C := by
  rw [msite_m (by omega), if_neg (by omega), if_neg (by omega), if_neg (by omega)]

theorem pair_m {i j : Nat} (hj : j < 2 * p + 9) :
    (modLoops (mWord p)).pair i j = true ↔ i < p ∧ p + 8 ≤ j ∧ j < 2 * p + 8 := by
  change (FullTurner.full (fallbackWord (mWord p))).pair i j = true ↔ _
  rw [fallback_mWord]; exact pair_u hj

/-- Corrections of an interior loop between two pairs of the family. -/
def cM (s t : Nat) : Int := (mods.map fun x =>
    (if hasStack x && Nat.ble (s + t) 1 then stackL x .M .A .M .A else 0) +
    (if hasMM x && Nat.blt 0 s && Nat.blt 0 t then mmL x true true .A .A .M .M + mmL x true true .M .M .A .A else 0) +
    (if hasTerm x && (Nat.blt 1 s || Nat.blt 1 t) then termL x .M .A + termL x .A .M else 0)).sum

def famM (s t : Nat) : Int := famU s t + cM s t

theorem blt_sub (a b c : Nat) : Nat.blt (a + c) b = Nat.blt c (b - a) := by
  rw [Bool.eq_iff_iff, Nat.blt_eq, Nat.blt_eq]; omega

theorem interior_m {i j k l : Nat} (hj : j < 2 * p + 9) (h1 : (modLoops (mWord p)).pair i j = true)
    (h2 : (modLoops (mWord p)).pair k l = true) (hik : i < k) (hlj : l < j) :
    (modLoops (mWord p)).interior i j k l = famM (k - (i + 1)) (j - (l + 1)) := by
  obtain ⟨a1, a2, a3⟩ := (pair_m hj).1 h1
  obtain ⟨b1, b2, b3⟩ := (pair_m (show l < 2 * p + 9 by omega)).1 h2
  have u1 : (FullTurner.full (uWord p)).pair i j = true := (pair_u hj).2 ⟨a1, a2, a3⟩
  have u2 : (FullTurner.full (uWord p)).pair k l = true := (pair_u (by omega)).2 ⟨b1, b2, b3⟩
  change (FullTurner.full (fallbackWord (mWord p))).interior i j k l + ilC (mWord p) (mWord p).length i j k l = _
  rw [fallback_mWord, interior_u hj u1 u2 hik hlj, famM]
  congr 1
  unfold ilC stackC mmC termC cM
  rw [length_mWord, sm_M a1, sm_A a2 a3, sm_M b1, sm_A b2 b3, sm_M (show i + 1 < p by omega),
    sm_A (show p + 8 ≤ j - 1 by omega) (by omega), sm_A (show p + 8 ≤ l + 1 by omega) (by omega),
    sm_M (show k - 1 < p by omega), decide_eq_true (show 0 < j by omega), decide_eq_true (show i + 1 < 2 * p + 9 by omega),
    decide_eq_true (show 0 < k by omega), decide_eq_true (show l + 1 < 2 * p + 9 by omega),
    show Nat.blt (i + 1) k = Nat.blt 0 (k - (i + 1)) by rw [Bool.eq_iff_iff, Nat.blt_eq, Nat.blt_eq]; omega,
    show Nat.blt (l + 1) j = Nat.blt 0 (j - (l + 1)) by rw [Bool.eq_iff_iff, Nat.blt_eq, Nat.blt_eq]; omega,
    show Nat.blt (i + 2) k = Nat.blt 1 (k - (i + 1)) by rw [Bool.eq_iff_iff, Nat.blt_eq, Nat.blt_eq]; omega,
    show Nat.blt (l + 2) j = Nat.blt 1 (j - (l + 1)) by rw [Bool.eq_iff_iff, Nat.blt_eq, Nat.blt_eq]; omega]

theorem famM_stack : famM 0 0 = -123 := by decide +kernel

theorem cM_big {s t : Nat} (h : 2 ≤ s + t) : cM s t = 0 := by
  have hb : Nat.ble (s + t) 1 = false := by
    cases hb : Nat.ble (s + t) 1
    · rfl
    · exact absurd (Nat.le_of_ble_eq_true hb) (by omega)
  unfold cM
  rw [hb]
  generalize Nat.blt 0 s = b1
  generalize Nat.blt 0 t = b2
  generalize (Nat.blt 1 s || Nat.blt 1 t) = b3
  revert b1 b2 b3
  decide

theorem famM_ge {s t : Nat} (h : ¬ (s = 0 ∧ t = 0)) : 0 ≤ famM s t := by
  unfold famM
  by_cases h2 : 2 ≤ s + t
  · rw [cM_big h2]; have := famU_ge h; omega
  · rcases s with _ | _ | s <;> rcases t with _ | _ | t <;> first | omega | decide +kernel

/-- Corrections of a hairpin closed by an m1Ψ·A pair with the neighbours `cx` (5' side, inside) and `cy` (3' side). -/
def cH (cx cy : MBase) : Int :=
  (mods.map fun x => (if hasMM x then mmL x true true cy .A .M cx else 0) + (if hasTerm x then termL x .M .A else 0)).sum

theorem hairpin_ge_m {i j a b : Nat} (h : (modLoops (mWord p)).pair i j = true) (ha : i + a + 1 = p)
    (hb : j = p + 8 + b) (hbp : b < p) :
    (a = 0 → b = 0 → (modLoops (mWord p)).hairpin i j = 510) ∧ (0 < a → b = 0 → 588 ≤ (modLoops (mWord p)).hairpin i j) ∧
    (a = 0 → 0 < b → 599 ≤ (modLoops (mWord p)).hairpin i j) ∧
    (0 < a → 0 < b → 630 ≤ (modLoops (mWord p)).hairpin i j) := by
  obtain ⟨a1, a2, a3⟩ := (pair_m (by omega)).1 h
  have u := (pair_u (p := p) (show j < 2 * p + 9 by omega)).2 ⟨a1, a2, a3⟩
  have hu := hairpin_ge_u u ha hb hbp
  have e : (modLoops (mWord p)).hairpin i j = (FullTurner.full (uWord p)).hairpin i j +
      cH (msite (mWord p) (i + 1)) (msite (mWord p) (j - 1)) := by
    change (FullTurner.full (fallbackWord (mWord p))).hairpin i j + hpC (mWord p) (mWord p).length i j = _
    rw [fallback_mWord]
    congr 1
    unfold hpC mmC termC cH
    rw [length_mWord, sm_M a1, sm_A a2 a3, decide_eq_true (show 0 < j by omega),
      decide_eq_true (show i + 1 < 2 * p + 9 by omega)]
  have cCC : cH .C .C = -30 := by decide +kernel
  have cMC : cH .M .C = -42 := by decide +kernel
  have cCA : cH .C .A = -21 := by decide +kernel
  have cMA : cH .M .A = 0 := by decide +kernel
  refine ⟨fun h1 h2 => ?_, fun h1 h2 => ?_, fun h1 h2 => ?_, fun h1 h2 => ?_⟩
  · rw [e, hu.1 h1 h2, sm_C (by omega) (by omega), sm_C (by omega) (by omega), cCC]; rfl
  · rw [e, sm_M (by omega), sm_C (by omega) (by omega), cMC]; have := hu.2.1 h1 h2; omega
  · rw [e, sm_C (by omega) (by omega), sm_A (by omega) (by omega), cCA]; have := hu.2.2.1 h1 h2; omega
  · rw [e, sm_M (by omega), sm_A (by omega) (by omega), cMA]; have := hu.2.2.2 h1 h2; omega

/-- Corrections of an m1Ψ·A helix in the exterior loop: `l` a 5' neighbour exists, `cr` the 3' neighbour. -/
def cE (l : Bool) (cr : MBase) : Int :=
  (mods.map fun x => (if hasMM x then mmL x l true .M .M .A cr else 0) + (if hasTerm x then termL x .M .A else 0)).sum

theorem ext_m {i j : Nat} (hj : j < 2 * p + 9) (h : (modLoops (mWord p)).pair i j = true) :
    (modLoops (mWord p)).ext i j = if i = 0 then (if j = 2 * p + 7 then 0 else -30) else if j = 2 * p + 7 then -40 else -50 := by
  obtain ⟨a1, a2, a3⟩ := (pair_m hj).1 h
  have u := (pair_u (p := p) hj).2 ⟨a1, a2, a3⟩
  have e : (modLoops (mWord p)).ext i j = (FullTurner.full (uWord p)).ext i j + cE (decide (0 < i)) (msite (mWord p) (j + 1)) := by
    change (FullTurner.full (fallbackWord (mWord p))).ext i j + stemC (mWord p) (mWord p).length i j = _
    rw [fallback_mWord]
    congr 1
    unfold stemC mmC termC cE
    rw [length_mWord, sm_M a1, sm_A a2 a3, sm_M (show i - 1 < p by omega), decide_eq_true (show j + 1 < 2 * p + 9 by omega)]
  rw [e, ext_u hj u]
  have c1 : cE false .C = 0 := by decide +kernel
  have c2 : cE false .A = 0 := by decide +kernel
  have c3 : cE true .C = -20 := by decide +kernel
  have c4 : cE true .A = 0 := by decide +kernel
  by_cases hi : i = 0 <;> by_cases hj' : j = 2 * p + 7
  · subst hi; rw [show j + 1 = 2 * p + 8 by omega, sm_end]; simp [hj', c1]
  · subst hi; rw [sm_A (show p + 8 ≤ j + 1 by omega) (by omega)]; simp [hj', c2]
  · rw [show j + 1 = 2 * p + 8 by omega, sm_end, decide_eq_true (show 0 < i by omega)]; simp [hi, hj', c3]
  · rw [sm_A (show p + 8 ≤ j + 1 by omega) (by omega), decide_eq_true (show 0 < i by omega)]; simp [hi, hj', c4]

/-- The family with m1Ψ. -/
def mFam (p : Nat) : HFam (modLoops (mWord p)) p where
  F := famM
  σ := -123
  X := 0
  H00 := 510
  Hu := 588
  Ha := 599
  Hab := 630
  e00 := 0
  e01 := -30
  e10 := -40
  e11 := -50
  pair_iff := pair_m
  interior := interior_m
  F00 := famM_stack
  Fge := famM_ge
  hairpin := hairpin_ge_m
  ext := ext_m

end M

/-- **Theorem M5 with N1-methylpseudouridine.**  For every `p ≥ 6` the hairpin of `p` pairs is the unique optimum of
`m1Ψᵖ C⁸ Aᵖ C` (the word `Uᵖ C⁸ Aᵖ C` after global U ↦ m1Ψ), with energy `633 − 123 p`; every other structure costs at
least 73 dcal/mol more, and the structure without the outer pair costs exactly 73 more. -/
theorem m5_m1Psi {p : Nat} (hp : 6 ≤ p) :
    MUniqueMFE (mWord p) (FullTurner.hp p) 73 ∧ menergy (mWord p) (FullTurner.hp p) = 633 - 123 * (p : Int) ∧
    MCompat (mWord p) (HFam.rival (p - 2)) ∧ HFam.rival (p - 2) ≠ FullTurner.hp p ∧
    menergy (mWord p) (HFam.rival (p - 2)) = menergy (mWord p) (FullTurner.hp p) + 73 := by
  have hE := (mFam p).energy_target (by omega)
  have hR := (mFam p).energy_rival (p - 2) (by omega)
  simp only [mFam] at hE hR
  have hpc : ((p - 1 : Nat) : Int) = (p : Int) - 1 := by omega
  have hpc2 : ((p - 2 : Nat) : Int) = (p : Int) - 2 := by omega
  rw [hpc] at hE; rw [hpc2] at hR
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · unfold MUniqueMFE; rw [length_mWord]
    exact (mFam p).unique (by simp only [HFam.Lower, mFam]; decide) (by simp only [HFam.Gap, mFam]; decide) (by omega)
      (by simp only [mFam]; omega) (mFam p).compat
  · unfold menergy; rw [hE]; ring
  · unfold MCompat; rw [length_mWord]; exact (mFam p).rival_compat (by omega)
  · have := HFam.rival_ne (p - 2); rwa [show p - 2 + 2 = p by omega] at this
  · unfold menergy; rw [hE, hR]; ring

/-- **Theorem M5, the energy shift.**  For every `p ≥ 1`, global U ↦ m1Ψ lowers the energy of the hairpin by
`33 p − 3` dcal/mol: `ΔG(m1Ψ) − ΔG(U) = 3 − 33 p`. -/
theorem m5_ddG {p : Nat} (hp : 1 ≤ p) :
    menergy (subst .U .M (unmodified (uWord p))) (FullTurner.hp p) - FullTurner.energy (uWord p) (FullTurner.hp p) =
      3 - 33 * (p : Int) := by
  rw [← mWord_subst]
  have hU := (uFam p).energy_target hp
  have hM := (mFam p).energy_target hp
  simp only [uFam, mFam] at hU hM
  have hpc : ((p - 1 : Nat) : Int) = (p : Int) - 1 := by omega
  rw [hpc] at hU hM
  change (modLoops (mWord p)).energy _ - (FullTurner.full (uWord p)).energy _ = _
  rw [hU, hM]; ring

end Modified
