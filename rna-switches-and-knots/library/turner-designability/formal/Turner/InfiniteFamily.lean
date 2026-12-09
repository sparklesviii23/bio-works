/-
All-size theorems for hairpins in the integer Turner 2004 model.

`hairpin p L` is a stem of `p` pairs closing a loop of `L` sites; its word is `Gᵖ Aᴸ Cᵖ`.
* `hairpin_unique`: for all `p`, `L ≥ 3` and every gap below two explicit bounds, the word folds
  uniquely into the hairpin.
* `hairpin_exact_gap`: for all `p ≥ 4` the gap of `Gᵖ AAA Cᵖ` is exactly 326 dcal/mol.
* `triloop_designable_iff`: the hairpin with `p` pairs and three loop sites is designable
  exactly for `p = 0` and `p ≥ 3`.
Author: Pomirleanu Vlad-Andrei
-/
import Turner.ZukerSound
import Turner.Refute
namespace Turner

/-! ## Structures without pairs, stems -/

def dots : Nat → SS
  | 0 => .nil
  | n + 1 => .dot (dots n)

/-- `p` stacked pairs around `x`. -/
def stem : Nat → SS → SS
  | 0, x => x
  | p + 1, x => .arc (stem p x) .nil

@[simp] theorem size_dots (n : Nat) : (dots n).size = n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [dots, SS.size, ih]

@[simp] theorem tops_dots (n : Nat) : ∀ i, (dots n).tops i = [] := by
  induction n with
  | zero => intro i; rfl
  | succ n ih => intro i; exact ih (i + 1)

@[simp] theorem size_stem (p : Nat) (x : SS) : (stem p x).size = 2 * p + x.size := by
  induction p with
  | zero => simp [stem]
  | succ p ih => simp only [stem, SS.size, ih]; omega

theorem eq_dots {x : SS} {i : Nat} (h : x.tops i = []) : x = dots x.size :=
  SS.eq_of_tops x (dots x.size) i (by simp) (by simp [h])

/-- Outermost pairs are ordered from left to right. -/
theorem SS.tops_ordered (S : SS) : ∀ i k y k' y' t, S.tops i = (k, y) :: (k', y') :: t →
    k + y.size + 2 ≤ k' := by
  induction S with
  | nil => intro i k y k' y' t h; simp [SS.tops] at h
  | dot r ih => intro i k y k' y' t h; exact ih (i + 1) k y k' y' t h
  | arc x r _ _ =>
    intro i k y k' y' t h
    simp only [SS.tops, List.cons.injEq, Prod.mk.injEq] at h
    obtain ⟨⟨rfl, rfl⟩, h⟩ := h
    exact (r.tops_range _ k' y' (by rw [h]; exact List.mem_cons_self ..)).1

/-! ## Bounds on loop energies -/

theorem logExt_nonneg (l : Nat) : 0 ≤ logExt l := Int.natCast_nonneg _

theorem logExt_mono {a b : Nat} (ha : 30 < a) (h : a ≤ b) : logExt a ≤ logExt b := by
  have hp : 0 < 30 ^ 75 := Nat.pow_pos (by omega)
  have h1 : a ^ 75 / 30 ^ 75 ≤ b ^ 75 / 30 ^ 75 := Nat.div_le_div_right (Nat.pow_le_pow_left h 75)
  have h0 : a ^ 75 / 30 ^ 75 ≠ 0 := by
    have : 30 ^ 75 ≤ a ^ 75 := Nat.pow_le_pow_left (by omega) 75
    exact Nat.ne_of_gt (Nat.div_pos this hp)
  have h2 : 2 ^ Nat.log2 (a ^ 75 / 30 ^ 75) ≤ b ^ 75 / 30 ^ 75 := Nat.le_trans (Nat.log2_self_le h0) h1
  unfold logExt
  exact Int.ofNat_le.mpr ((Nat.le_log2 (by omega)).mpr h2)

theorem le_initiation {t : List Int} {last c : Int} {lo : Nat} (hl : c ≤ last)
    (ht : ∀ l, l ≤ 30 → lo ≤ l → c ≤ t.getD l 0) {l : Nat} (h : lo ≤ l) : c ≤ initiation t last l := by
  unfold initiation
  split
  · exact ht l ‹_› h
  · have := logExt_nonneg l; omega

theorem hairpinInit_ge {l : Nat} (h : 3 ≤ l) : 540 ≤ hairpinInit l :=
  le_initiation (by decide) (by decide) h

theorem bulgeInit_ge {l : Nat} (h : 2 ≤ l) : 280 ≤ bulgeInit l :=
  le_initiation (by decide) (by decide) h

theorem internalInit_ge {l : Nat} (h : 2 ≤ l) : 100 ≤ internalInit l :=
  le_initiation (by decide) (by decide) h

/-- A longer hairpin loop is at most 50 dcal/mol cheaper than a shorter one. -/
theorem hairpinInit_drop {L l : Nat} (h3 : 3 ≤ L) (h : L ≤ l) : hairpinInit L - 50 ≤ hairpinInit l := by
  by_cases hl : l ≤ 30
  · have key : ∀ l, l ≤ 30 → ∀ L, L ≤ l → 3 ≤ L → hairpinInit L - 50 ≤ hairpinInit l := by decide
    exact key l hl L h h3
  · by_cases hL : L ≤ 30
    · have key : ∀ L, L ≤ 30 → 3 ≤ L → hairpinInit L ≤ 770 := by decide
      have h1 := key L hL h3
      have h2 := logExt_nonneg l
      have h3 : hairpinInit l = 770 + logExt l := by simp [hairpinInit, initiation, hl]
      omega
    · have h1 := logExt_mono (a := L) (b := l) (by omega) h
      have h2 : hairpinInit l = 770 + logExt l := by simp [hairpinInit, initiation, hl]
      have h3 : hairpinInit L = 770 + logExt L := by simp [hairpinInit, initiation, hL]
      omega

theorem interior_GC {a b : Nat} (h : a + b ≠ 0) : 55 ≤ interiorEnergy a b .G .C .G .C := by
  match a, b with
  | 0, 0 => exact absurd rfl h
  | 0, b + 1 =>
    simp only [interiorEnergy]
    split
    · decide
    · have := bulgeInit_ge (l := b + 1) (by omega)
      have e : terminal .G .C = 0 := rfl
      omega
  | a + 1, 0 =>
    simp only [interiorEnergy]
    split
    · decide
    · have := bulgeInit_ge (l := a + 1) (by omega)
      have e : terminal .G .C = 0 := rfl
      omega
  | a + 1, b + 1 =>
    have := internalInit_ge (l := a + b + 2) (by omega)
    have e : internalClosure .G .C = 0 := rfl
    have e2 : (0 : Int) ≤ Int.ofNat ((a - b) + (b - a)) := Int.natCast_nonneg _
    simp only [interiorEnergy, e]
    omega

/-! ## Structures on words `Gᵖ Aᴸ Cᵖ` -/

def hairpin (p L : Nat) : SS := stem p (dots L)

def hairpinWord (p L : Nat) : List Base :=
  List.replicate p .G ++ (List.replicate L .A ++ List.replicate p .C)

theorem site_hairpinWord {p L i : Nat} (h : i < 2 * p + L) :
    site (hairpinWord p L) i = if i < p then .G else if i < p + L then .A else .C := by
  unfold site hairpinWord
  rw [List.getD_eq_getElem?_getD]
  split
  · rw [List.getElem?_append_left (by simpa), List.getElem?_replicate]
    simp [*]
  · rw [List.getElem?_append_right (by simp; omega)]
    split
    · rw [List.getElem?_append_left (by simp; omega), List.getElem?_replicate]
      split <;> rfl
    · rw [List.getElem?_append_right (by simp; omega), List.getElem?_replicate]
      simp only [List.length_replicate]
      rw [ite_eq_left (by omega)]; rfl

section Chain
variable {p L : Nat} {f : Nat → Base}
  (hf : ∀ i, i < 2 * p + L → f i = if i < p then .G else if i < p + L then .A else .C)
include hf

/-- Only the G-block and the C-block pair. -/
theorem pair_range {i j : Nat} (hj : j < 2 * p + L) (h : turner2004.canPair f i j = true) :
    i < p ∧ p + L ≤ j ∧ f i = .G ∧ f j = .C := by
  simp only [Model.canPair, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨h1, h2⟩ := h
  have hi := hf i (by omega)
  have hj' := hf j hj
  rw [hi, hj'] at h1
  by_cases c1 : i < p
  · by_cases c2 : p + L ≤ j
    · refine ⟨c1, c2, by simp [hi, c1], ?_⟩
      rw [hj', ite_eq_right (by omega), ite_eq_right (by omega)]
    · exfalso
      by_cases c3 : j < p
      · simp [c1, c3, turner2004, legalGU] at h1
      · simp [c1, c3, turner2004, legalGU, show j < p + L by omega] at h1
  · exfalso
    have c3 : ¬ j < p := by omega
    by_cases c4 : i < p + L <;> by_cases c5 : j < p + L <;> simp [c1, c3, c4, c5, turner2004, legalGU] at h1

variable {δ : Int} (hL : 3 ≤ L) (hδ : ∀ l, L ≤ l → hairpinInit L - δ ≤ hairpinInit l)
include hL hδ

/-- A pair with room for at most `m` further nested pairs. -/
theorem chain_bound : ∀ n x, x.size ≤ n → ∀ i m, i + x.size + 1 < 2 * p + L →
    turner2004.canPair f i (i + x.size + 1) = true → turner2004.ok f (i + 1) x = true →
    (p ≤ i + 1 + m ∨ i + x.size + 1 ≤ p + L + m) → hairpinInit L - δ - 326 * (m : Int) ≤ turner2004.arcE f i x := by
  intro n
  induction n with
  | zero =>
    intro x hx i m hn hp _ _
    have := pair_range hf hn hp
    omega
  | succ n ih =>
    intro x hx i m hn hp hok hm
    obtain ⟨hi, hj, ei, ej⟩ := pair_range hf hn hp
    match ht : x.tops (i + 1) with
    | [] =>
      rw [turner2004.arcE_hairpin f ht, ei, ej]
      have h1 := hδ x.size (by omega)
      have h2 : turner2004.hairpin x.size .G .C = hairpinInit x.size := by simp [turner2004, terminal, weak]
      rw [h2]; omega
    | [(k, y)] =>
      have hm' : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hr := x.tops_range _ _ _ hm'
      have hk := turner2004.ok_tops f x _ hok _ _ hm'
      obtain ⟨hk1, hk2, ek, el⟩ := pair_range hf (by omega) hk.1
      have h1 := ih y (by omega) k (m - 1) (by omega) hk.1 hk.2 (by omega)
      rw [turner2004.arcE_interior f ht, ei, ej, ek, el]
      have h2 : -326 ≤ turner2004.interior (k - (i + 1)) (i + x.size + 1 - (k + y.size + 2)) .G .C .G .C := by
        by_cases h0 : k - (i + 1) + (i + x.size + 1 - (k + y.size + 2)) = 0
        · rw [show k - (i + 1) = 0 by omega, show i + x.size + 1 - (k + y.size + 2) = 0 by omega]; decide
        · have := interior_GC h0; simp only [turner2004]; omega
      have h3 : ((m - 1 : Nat) : Int) = (m : Int) - 1 := by omega
      rw [h3] at h1
      omega
    | (k, y) :: (k', y') :: t =>
      exfalso
      have ho := x.tops_ordered _ _ _ _ _ _ ht
      have hm1 : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hm2 : (k', y') ∈ x.tops (i + 1) := by rw [ht]; simp
      have hr1 := x.tops_range _ _ _ hm1
      have hr2 := x.tops_range _ _ _ hm2
      have h1 := pair_range hf (by omega) (turner2004.ok_tops f x _ hok _ _ hm1).1
      have h2 := pair_range hf (by omega) (turner2004.ok_tops f x _ hok _ _ hm2).1
      omega

/-- A pair of the full stem whose content is not the rest of the stem. -/
theorem aligned_bound : ∀ m x i, i + m + 1 = p → x.size = 2 * m + L →
    turner2004.canPair f i (i + x.size + 1) = true → turner2004.ok f (i + 1) x = true →
    x ≠ stem m (dots L) → hairpinInit L - 326 * (m : Int) + (326 - δ) ≤ turner2004.arcE f i x := by
  intro m
  induction m with
  | zero =>
    intro x i hi hx _ hok hne
    exfalso
    match ht : x.tops (i + 1) with
    | [] => exact hne (by rw [eq_dots ht, hx]; simp [stem])
    | (k, y) :: t =>
      have hm' : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hr := x.tops_range _ _ _ hm'
      have := pair_range hf (by omega) (turner2004.ok_tops f x _ hok _ _ hm').1
      omega
  | succ m ih =>
    intro x i hi hx hp hok hne
    obtain ⟨_, hj, ei, ej⟩ := pair_range hf (by omega) hp
    match ht : x.tops (i + 1) with
    | [] =>
      rw [turner2004.arcE_hairpin f ht, ei, ej]
      have h1 := hδ x.size (by omega)
      have h2 : turner2004.hairpin x.size .G .C = hairpinInit x.size := by simp [turner2004, terminal, weak]
      rw [h2]; omega
    | [(k, y)] =>
      have hm' : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hr := x.tops_range _ _ _ hm'
      have hk := turner2004.ok_tops f x _ hok _ _ hm'
      obtain ⟨hk1, hk2, ek, el⟩ := pair_range hf (by omega) hk.1
      rw [turner2004.arcE_interior f ht, ei, ej, ek, el]
      by_cases h0 : k - (i + 1) + (i + x.size + 1 - (k + y.size + 2)) = 0
      · have e1 : k = i + 1 := by omega
        subst e1
        have hy : y ≠ stem m (dots L) := by
          rintro rfl
          apply hne
          refine SS.eq_of_tops _ _ (i + 1) (by simp [hx]) ?_
          rw [ht]; simp [stem, SS.tops]
        have h1 := ih y (i + 1) (by omega) (by omega) hk.1 hk.2 hy
        rw [show i + 1 - (i + 1) = 0 by omega, show i + x.size + 1 - (i + 1 + y.size + 2) = 0 by omega]
        have h2 : turner2004.interior 0 0 .G .C .G .C = -326 := rfl
        rw [h2]; omega
      · have h1 := chain_bound hf hL hδ y.size y (Nat.le_refl _) k m (by omega) hk.1 hk.2 (by omega)
        have h2 := interior_GC h0
        simp only [turner2004] at h1 ⊢
        omega
    | (k, y) :: (k', y') :: t =>
      exfalso
      have ho := x.tops_ordered _ _ _ _ _ _ ht
      have hm1 : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hm2 : (k', y') ∈ x.tops (i + 1) := by rw [ht]; simp
      have hr1 := x.tops_range _ _ _ hm1
      have hr2 := x.tops_range _ _ _ hm2
      have h1 := pair_range hf (by omega) (turner2004.ok_tops f x _ hok _ _ hm1).1
      have h2 := pair_range hf (by omega) (turner2004.ok_tops f x _ hok _ _ hm2).1
      omega

omit hδ in
/-- The stem itself is compatible, with energy `hairpinInit L - 326 m` above the pair at `i`. -/
theorem stem_energy : ∀ m i, i + m + 1 = p →
    turner2004.ok f (i + 1) (stem m (dots L)) = true ∧
    turner2004.arcE f i (stem m (dots L)) = hairpinInit L - 326 * (m : Int) := by
  intro m
  induction m with
  | zero =>
    intro i hi
    have e1 : f i = .G := by rw [hf i (by omega), ite_eq_left (by omega)]
    have e2 : f (i + L + 1) = .C := by rw [hf _ (by omega), ite_eq_right (by omega), ite_eq_right (by omega)]
    have hd : ∀ n j, turner2004.ok f j (dots n) = true := by
      intro n; induction n with
      | zero => intro j; rfl
      | succ n ih => intro j; exact ih (j + 1)
    refine ⟨hd _ _, ?_⟩
    rw [turner2004.arcE_hairpin f (by simp [stem])]
    simp [stem, e1, e2, turner2004, terminal, weak]
  | succ m ih =>
    intro i hi
    obtain ⟨h1, h2⟩ := ih (i + 1) (by omega)
    have e1 : f i = .G := by rw [hf i (by omega), ite_eq_left (by omega)]
    have e2 : f (i + 1) = .G := by rw [hf _ (by omega), ite_eq_left (by omega)]
    have e3 : f (i + 1 + (2 * m + L) + 1) = .C := by rw [hf _ (by omega), ite_eq_right (by omega), ite_eq_right (by omega)]
    have e4 : f (i + (2 * (m + 1) + L) + 1) = .C := by rw [hf _ (by omega), ite_eq_right (by omega), ite_eq_right (by omega)]
    constructor
    · simp only [stem, Model.ok, size_stem, size_dots, e2, e3, h1, Bool.and_true, Bool.and_eq_true, decide_eq_true_eq]
      exact ⟨rfl, by simp only [turner2004]; omega⟩
    · rw [turner2004.arcE_interior f (k := i + 1) (y := stem m (dots L)) (by simp [stem, SS.tops]), h2]
      simp only [size_stem, size_dots, e1, e2, e3, e4]
      rw [show i + 1 - (i + 1) = 0 by omega, show i + (2 * (m + 1) + L) + 1 - (i + 1 + (2 * m + L) + 2) = 0 by omega]
      have h2 : turner2004.interior 0 0 .G .C .G .C = -326 := rfl
      rw [h2]; omega

end Chain

theorem length_hairpinWord (p L : Nat) : (hairpinWord p L).length = 2 * p + L := by
  simp [hairpinWord]; omega

/-- General form: `δ` bounds how much cheaper a longer hairpin loop can be. -/
theorem hairpin_unique_aux {p L : Nat} {δ g : Int} (hp : 1 ≤ p) (hL : 3 ≤ L)
    (hδ : ∀ l, L ≤ l → hairpinInit L - δ ≤ hairpinInit l) (hδ0 : 0 ≤ δ) (hg : 1 ≤ g) (hg1 : g ≤ 326 - δ)
    (hg2 : hairpinInit L + g ≤ 326 * ((p : Int) - 1)) :
    UniqueMFE (hairpinWord p L) (hairpin p L) g ∧
    energy (hairpinWord p L) (hairpin p L) = hairpinInit L - 326 * ((p : Int) - 1) := by
  have hf := fun i (h : i < 2 * p + L) => site_hairpinWord h
  obtain ⟨q, rfl⟩ : ∃ q, p = q + 1 := ⟨p - 1, by omega⟩
  have hH := hairpinInit_ge hL
  obtain ⟨ho, he⟩ := stem_energy hf hL q 0 (by omega)
  have e0 : site (hairpinWord (q + 1) L) 0 = .G := by rw [hf 0 (by omega), ite_eq_left (by omega)]
  have e1 : site (hairpinWord (q + 1) L) (0 + (2 * q + L) + 1) = .C := by
    rw [hf _ (by omega), ite_eq_right (by omega), ite_eq_right (by omega)]
  have hE : energy (hairpinWord (q + 1) L) (hairpin (q + 1) L) = hairpinInit L - 326 * (((q + 1 : Nat) : Int) - 1) := by
    have h1 := turner2004.ext_split (site (hairpinWord (q + 1) L)) (hairpin (q + 1) L) 0
    simp only [energy, Model.energy]
    rw [h1]
    simp only [hairpin, stem, Model.forestE, he, size_stem, size_dots, e0, e1]
    have e2 : turner2004.extCtx.br .G .C = 0 := rfl
    rw [e2]; omega
  refine ⟨⟨hg, ⟨?_, ?_⟩, ?_⟩, hE⟩
  · rw [length_hairpinWord]; simp [hairpin]
  · simp only [hairpin, stem, Model.ok, size_stem, size_dots, e0, e1, ho, Bool.and_true, Bool.and_eq_true,
      decide_eq_true_eq]
    exact ⟨rfl, by simp only [turner2004]; omega⟩
  · rintro S ⟨hS, hok⟩ hne
    rw [length_hairpinWord] at hS
    change energy _ _ + g ≤ _
    rw [hE]
    simp only [Model.energy, turner2004.ext_split]
    -- the exterior loop is free, so the energy is the sum over the outermost pairs
    have hsum : ∀ S i, i + S.size ≤ 2 * (q + 1) + L → turner2004.ok (site (hairpinWord (q + 1) L)) i S = true →
        turner2004.forestE (site (hairpinWord (q + 1) L)) turner2004.extCtx i S =
          ((S.tops i).map fun p => turner2004.arcE (site (hairpinWord (q + 1) L)) p.1 p.2).sum := by
      intro S
      induction S with
      | nil => intro i _ _; rfl
      | dot r ih =>
        intro i hi h
        simp only [SS.size] at hi
        have := ih (i + 1) (by omega) (by simpa [Model.ok] using h)
        simp only [Model.forestE, SS.tops, this]
        simp [Model.extCtx]
      | arc x r _ ihr =>
        intro i hi h
        have hk := turner2004.ok_tops _ (.arc x r) i h i x (by simp [SS.tops])
        simp only [SS.size] at hi
        obtain ⟨_, _, a, b⟩ := pair_range hf (by omega) hk.1
        simp only [Model.ok, Bool.and_eq_true] at h
        have := ihr (i + x.size + 2) (by omega) h.2
        simp only [Model.forestE, SS.tops, this, List.map_cons, List.sum_cons, a, b]
        have e2 : turner2004.extCtx.br .G .C = 0 := rfl
        rw [e2]; omega
    rw [hsum S 0 (by omega) hok]
    match ht : S.tops 0 with
    | [] => simp only [List.map_nil, List.sum_nil]; omega
    | [(k, y)] =>
      have hm' : (k, y) ∈ S.tops 0 := by rw [ht]; exact List.mem_cons_self ..
      have hr := S.tops_range _ _ _ hm'
      have hk := turner2004.ok_tops _ S _ hok _ _ hm'
      obtain ⟨hk1, hk2, _, _⟩ := pair_range hf (by omega) hk.1
      simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Int.add_zero]
      by_cases h0 : k = 0 ∧ y.size = 2 * q + L
      · obtain ⟨rfl, hy⟩ := h0
        have hy' : y ≠ stem q (dots L) := by
          rintro rfl
          exact hne (SS.eq_of_tops _ _ 0 (by simp [hairpin]; omega) (by rw [ht]; simp [hairpin, stem, SS.tops]))
        have := aligned_bound hf hL hδ q y 0 (by omega) hy hk.1 hk.2 hy'
        omega
      · by_cases hk0 : k = 0
        · -- the 3' end is shifted: read the bound from the other strand
          subst hk0
          have hlt : y.size < 2 * q + L := by omega
          have := chain_bound hf hL hδ y.size y (Nat.le_refl _) 0 (q - 1) (by omega) hk.1 hk.2 (by omega)
          omega
        · have := chain_bound hf hL hδ y.size y (Nat.le_refl _) k (q - 1) (by omega) hk.1 hk.2 (by omega)
          omega
    | (k, y) :: (k', y') :: t =>
      exfalso
      have ho := S.tops_ordered _ _ _ _ _ _ ht
      have hm1 : (k, y) ∈ S.tops 0 := by rw [ht]; exact List.mem_cons_self ..
      have hm2 : (k', y') ∈ S.tops 0 := by rw [ht]; simp
      have hr1 := S.tops_range _ _ _ hm1
      have hr2 := S.tops_range _ _ _ hm2
      have h1 := pair_range hf (by omega) (turner2004.ok_tops _ S _ hok _ _ hm1).1
      have h2 := pair_range hf (by omega) (turner2004.ok_tops _ S _ hok _ _ hm2).1
      omega

/-- **Hairpins of all sizes.**  For every stem length `p` and every loop length `L ≥ 3`, the word
`Gᵖ Aᴸ Cᵖ` folds uniquely into the hairpin as soon as the stacks pay for the loop, with every gap
up to 276 dcal/mol that the energy allows. -/
theorem hairpin_unique {p L : Nat} {g : Int} (hp : 1 ≤ p) (hL : 3 ≤ L) (hg : 1 ≤ g) (hg1 : g ≤ 276)
    (hg2 : hairpinInit L + g ≤ 326 * ((p : Int) - 1)) :
    UniqueMFE (hairpinWord p L) (hairpin p L) g ∧
    energy (hairpinWord p L) (hairpin p L) = hairpinInit L - 326 * ((p : Int) - 1) :=
  hairpin_unique_aux (δ := 50) hp hL (fun _ h => hairpinInit_drop hL h) (by omega) hg (by omega) hg2

/-- The triloop case with the sharp constant. -/
theorem triloop_unique {p : Nat} {g : Int} (hp : 1 ≤ p) (hg : 1 ≤ g) (hg1 : g ≤ 326)
    (hg2 : 540 + g ≤ 326 * ((p : Int) - 1)) :
    UniqueMFE (hairpinWord p 3) (hairpin p 3) g ∧
    energy (hairpinWord p 3) (hairpin p 3) = 540 - 326 * ((p : Int) - 1) := by
  have h3 : hairpinInit 3 = 540 := rfl
  have := hairpin_unique_aux (p := p) (L := 3) (δ := 0) (g := g) hp (by omega)
    (fun l h => by have := hairpinInit_ge h; omega) (by omega) hg (by omega) (by omega)
  rwa [h3] at this

/-- **Exact gap for all sizes.**  For every `p ≥ 4` the word `Gᵖ AAA Cᵖ` folds uniquely into its
hairpin with gap 326 dcal/mol, and no larger gap holds. -/
theorem hairpin_exact_gap {p : Nat} (hp : 4 ≤ p) :
    UniqueMFE (hairpinWord p 3) (hairpin p 3) 326 ∧
    energy (hairpinWord p 3) (hairpin p 3) = 540 - 326 * ((p : Int) - 1) ∧
    ¬ UniqueMFE (hairpinWord p 3) (hairpin p 3) 327 := by
  obtain ⟨h1, h2⟩ := triloop_unique (p := p) (g := 326) (by omega) (by omega) (by omega) (by omega)
  refine ⟨h1, h2, fun h => ?_⟩
  -- the rival: open the outermost pair
  obtain ⟨q, rfl⟩ : ∃ q, p = q + 2 := ⟨p - 2, by omega⟩
  have hf := fun i (h : i < 2 * (q + 2) + 3) => site_hairpinWord (p := q + 2) (L := 3) h
  obtain ⟨ho, he⟩ := stem_energy hf (by omega) q 1 (by omega)
  have e1 : site (hairpinWord (q + 2) 3) 1 = .G := by rw [hf 1 (by omega), ite_eq_left (by omega)]
  have e2 : site (hairpinWord (q + 2) 3) (1 + (2 * q + 3) + 1) = .C := by
    rw [hf _ (by omega), ite_eq_right (by omega), ite_eq_right (by omega)]
  let R : SS := .dot (.arc (stem q (dots 3)) (.dot .nil))
  have hc : turner2004.Compat (hairpinWord (q + 2) 3) R := by
    refine ⟨by rw [length_hairpinWord]; simp only [R, SS.size, size_stem, size_dots]; omega, ?_⟩
    simp only [R, Model.ok, size_stem, size_dots, Nat.zero_add, e1, e2, ho, Bool.and_true, Bool.and_eq_true,
      decide_eq_true_eq]
    exact ⟨rfl, by simp only [turner2004]; omega⟩
  have hne : R ≠ hairpin (q + 2) 3 := by simp [R, hairpin, stem]
  have hE : energy (hairpinWord (q + 2) 3) R = 540 - 326 * (q : Int) := by
    have h1 := turner2004.ext_split (site (hairpinWord (q + 2) 3)) R 0
    simp only [energy, Model.energy]
    rw [h1]
    simp only [R, Model.forestE, Nat.zero_add, he, size_stem, size_dots, e1, e2]
    have e3 : turner2004.extCtx.br .G .C = 0 := rfl
    have e4 : turner2004.extCtx.u = 0 := rfl
    have e5 : hairpinInit 3 = 540 := rfl
    rw [e3, e4, e5]; omega
  have : energy _ _ + 327 ≤ energy _ _ := h.2.2 R hc hne
  omega

/-! ## The exact threshold for triloop hairpins -/

/-- One pair on three sites costs at least 540. -/
theorem not_designable_one : ¬ TurnerDesignable (hairpin 1 3) := by
  let z : Tree := .leaf 0
  exact undesignable_of_check (free := false) (Ss := [ss! "....."]) (t := .pair 0 4 z z z z z z)
    standard_turner (by simp) (by decide +kernel)

/-- Two pairs on three sites cost at least `540 - 342`. -/
theorem not_designable_two : ¬ TurnerDesignable (hairpin 2 3) := by
  let z : Tree := .leaf 0
  let t : Tree := .pair 1 5 z z z z z z
  exact undesignable_of_check (free := false) (Ss := [ss! "......."]) (t := .pair 0 6 t t t t t t)
    standard_turner (by simp) (by decide +kernel)

/-- **Designability threshold for all stem lengths.**  In base-pair counting every stem length is
designable; in the Turner model the triloop hairpin needs three pairs (or none). -/
theorem triloop_designable_iff (p : Nat) : TurnerDesignable (hairpin p 3) ↔ p = 0 ∨ 3 ≤ p := by
  constructor
  · intro h
    match p with
    | 0 => exact Or.inl rfl
    | 1 => exact absurd h not_designable_one
    | 2 => exact absurd h not_designable_two
    | p + 3 => exact Or.inr (by omega)
  · rintro (rfl | h)
    · refine ⟨rna! "AAA", 1, by decide, by decide, ?_⟩
      rintro S ⟨hS, hok⟩ hne
      exfalso
      apply hne
      have ht : S.tops 0 = [] := by
        match ht : S.tops 0 with
        | [] => rfl
        | (k, y) :: t =>
          have hm : (k, y) ∈ S.tops 0 := by rw [ht]; exact List.mem_cons_self ..
          have hr := S.tops_range _ _ _ hm
          have hk := (turner2004.ok_tops _ S _ hok _ _ hm).1
          have h3 : turner2004.theta = 3 := rfl
          simp only [Model.canPair, Bool.and_eq_true, decide_eq_true_eq, h3] at hk
          simp only [List.length_cons, List.length_nil] at hS
          omega
      rw [eq_dots ht, hS]; rfl
    · exact ⟨_, 112, (triloop_unique (p := p) (g := 112) (by omega) (by omega) (by omega) (by omega)).1⟩

end Turner
