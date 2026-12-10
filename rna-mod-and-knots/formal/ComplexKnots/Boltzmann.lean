/-
Partition function and equilibrium probabilities over all structures with complex pseudoknots, and the soundness of integer
upper-bound certificates.

* `genF K n i s`: a list that contains every structure of the class on the sites `i .. i + s - 1` (`mem_genF`);
* `ensembleK`, `partitionK`, `probK`: the ensemble, its partition function at 37 °C, the equilibrium probability;
* `partitionK_le`: tables that satisfy the McCaskill inequalities of the class (`UpperK`) bound the partition function.
Author: Pomirleanu Vlad-Andrei
-/
import ComplexKnots.Unique
import FullTurner.McCaskillCheck
namespace ComplexKnots
open Turner (Base SS allFrom allFrom_spec)
open FullTurner (Loops Ctx boltz boltz_nonneg boltz_add sumR sumR_le listSS mem_listSS)

/-! ## Lists -/

/-- `s, s + 1, …, s + c - 1`. -/
def range' : Nat → Nat → List Nat
  | 0, _ => []
  | c + 1, s => s :: range' c (s + 1)

theorem mem_range' : ∀ {c s k : Nat}, k ∈ range' c s ↔ s ≤ k ∧ k < s + c
  | 0, s, k => by simp [range']
  | c + 1, s, k => by
    simp only [range', List.mem_cons, mem_range']
    omega

theorem sum_range' (f : Nat → ℝ) : ∀ c s, ((range' c s).map f).sum = sumR f c s
  | 0, _ => rfl
  | c + 1, s => by simp only [range', List.map_cons, List.sum_cons, sumR, sum_range' f c (s + 1)]

/-! ## All pseudoknots with a given span -/

namespace KM
section Lists
variable (K : KM) (n : Nat)

/-- Gap contents of length `l` with first site `x`. -/
def gapsL (x l : Nat) : List SS := (listSS l).filter fun g => K.ok x g

/-- All H-types on the sites `i .. j`. -/
def knotsH (i j : Nat) : List Knot :=
  (range' (j - (i + 1)) (i + 1)).flatMap fun e => if K.pair i e then
  (range' (e - (i + 1)) (i + 1)).flatMap fun s => if K.pair s j then
  (range' (n + 1) 1).flatMap fun a => if i + a ≤ s ∧ K.stemOK a i e = true then
  (range' (n + 1) 1).flatMap fun b => if s + b ≤ e - a + 1 ∧ e + 1 ≤ j - b + 1 ∧ K.stemOK b s j = true then
    (K.gapsL (i + a) (s - (i + a))).flatMap fun g₁ => (K.gapsL (s + b) (e - a + 1 - (s + b))).flatMap fun g₂ =>
      (K.gapsL (e + 1) (j - b + 1 - (e + 1))).map fun g₃ => Knot.H a b g₁ g₂ g₃
  else [] else [] else [] else []

/-- All kissing hairpins on the sites `i .. j`. -/
def knotsKK (i j : Nat) : List Knot :=
  (range' (j - (i + 1)) (i + 1)).flatMap fun e => if K.pair i e then
  (range' (j - (e + 1)) (e + 1)).flatMap fun u => if K.pair u j then
  (range' (e - (i + 1)) (i + 1)).flatMap fun s => (range' (j - (u + 1)) (u + 1)).flatMap fun t => if K.pair s t then
  (range' (n + 1) 1).flatMap fun a => if i + a ≤ s ∧ K.stemOK a i e = true then
  (range' (n + 1) 1).flatMap fun b => if s + b ≤ e - a + 1 ∧ K.stemOK b s t = true then
  (range' (n + 1) 1).flatMap fun c => if u + c ≤ t - b + 1 ∧ t + 1 ≤ j - c + 1 ∧ K.stemOK c u j = true then
    (K.gapsL (i + a) (s - (i + a))).flatMap fun g₁ => (K.gapsL (s + b) (e - a + 1 - (s + b))).flatMap fun g₂ =>
    (K.gapsL (e + 1) (u - (e + 1))).flatMap fun g₃ => (K.gapsL (u + c) (t - b + 1 - (u + c))).flatMap fun g₄ =>
      (K.gapsL (t + 1) (j - c + 1 - (t + 1))).map fun g₅ => Knot.K a b c g₁ g₂ g₃ g₄ g₅
  else [] else [] else [] else [] else [] else []

def knotsOn (i j : Nat) : List Knot := K.knotsH n i j ++ K.knotsKK n i j

/-- A list of structures on the sites `i .. i + s - 1` that contains every structure of the class. -/
def genF (i : Nat) : Nat → List KS
  | 0 => [.nil]
  | s + 1 => (genF (i + 1) s).map .dot ++
      ((range' s (i + 1)).flatMap fun k => if h : i < k ∧ k ≤ i + s ∧ K.pair i k = true then
        (genF (i + 1) (k - (i + 1))).flatMap fun x => (genF (k + 1) (i + s - k)).map (.arc x) else []) ++
      ((range' s (i + 1)).flatMap fun q => if h : i < q ∧ q ≤ i + s then
        (K.knotsOn n i q).flatMap fun kn => (genF (q + 1) (i + s - q)).map (.knot kn) else [])
termination_by s => s
decreasing_by all_goals omega

end Lists
end KM

/-! ## Completeness -/

section Complete
variable {K : KM} {n : Nat}

theorem mem_gapsL {x : Nat} {g : SS} (h : K.ok x g = true) : g ∈ K.gapsL x g.size := by
  simp only [KM.gapsL, List.mem_filter, mem_listSS, h, and_true]

theorem mem_knotsOn {i : Nat} {k : Knot} (hok : K.knotOK i k = true) (hn : i + k.size ≤ n) : k ∈ K.knotsOn n i (i + k.size - 1) := by
  have hs := stemOK_of_knot hok
  have hg := gapOK_of_knot hok
  have hpr : k.proper = true := by simp only [KM.knotOK, Bool.and_eq_true] at hok; exact hok.1.1
  simp only [KM.knotsOn, List.mem_append]
  cases k with
  | H a b g₁ g₂ g₃ =>
    left
    simp only [Knot.proper, Bool.and_eq_true, Nat.ble_eq] at hpr
    simp only [Knot.stems, Knot.gaps, List.mem_cons, List.mem_nil_iff, or_false, forall_eq_or_imp, forall_eq] at hs hg
    simp only [Knot.size] at hn ⊢
    have p1 := stemOK_pair hs.1 hpr.1
    have p2 := stemOK_pair hs.2 hpr.2
    rw [show i + a + g₁.size + b + g₂.size + a - 1 + g₃.size + b = i + (2 * a + 2 * b + g₁.size + g₂.size + g₃.size) - 1 by omega] at hs p2
    unfold KM.knotsH
    refine List.mem_flatMap.2 ⟨i + a + g₁.size + b + g₂.size + a - 1, mem_range'.2 ⟨by omega, by omega⟩, ?_⟩
    rw [if_pos p1]
    refine List.mem_flatMap.2 ⟨i + a + g₁.size, mem_range'.2 ⟨by omega, by omega⟩, ?_⟩
    rw [if_pos p2]
    refine List.mem_flatMap.2 ⟨a, mem_range'.2 ⟨by omega, by omega⟩, ?_⟩
    rw [if_pos ⟨by omega, hs.1⟩]
    refine List.mem_flatMap.2 ⟨b, mem_range'.2 ⟨by omega, by omega⟩, ?_⟩
    rw [if_pos ⟨by omega, by omega, hs.2⟩]
    refine List.mem_flatMap.2 ⟨g₁, ?_, List.mem_flatMap.2 ⟨g₂, ?_, List.mem_map.2 ⟨g₃, ?_, rfl⟩⟩⟩
    · rw [show i + a + g₁.size - (i + a) = g₁.size by omega]; exact mem_gapsL hg.1
    · rw [show i + a + g₁.size + b + g₂.size + a - 1 - a + 1 - (i + a + g₁.size + b) = g₂.size by omega]; exact mem_gapsL hg.2.1
    · rw [show i + (2 * a + 2 * b + g₁.size + g₂.size + g₃.size) - 1 - b + 1 - (i + a + g₁.size + b + g₂.size + a - 1 + 1) = g₃.size by omega]
      exact mem_gapsL hg.2.2
  | K a b c g₁ g₂ g₃ g₄ g₅ =>
    right
    simp only [Knot.proper, Bool.and_eq_true, Nat.ble_eq] at hpr
    simp only [Knot.stems, Knot.gaps, List.mem_cons, List.mem_nil_iff, or_false, forall_eq_or_imp, forall_eq] at hs hg
    simp only [Knot.size] at hn ⊢
    have p1 := stemOK_pair hs.1 hpr.1.1
    have p2 := stemOK_pair hs.2.1 hpr.1.2
    have p3 := stemOK_pair hs.2.2 hpr.2
    rw [show i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1 + g₅.size + c =
      i + (2 * a + 2 * b + 2 * c + g₁.size + g₂.size + g₃.size + g₄.size + g₅.size) - 1 by omega] at hs p3
    unfold KM.knotsKK
    refine List.mem_flatMap.2 ⟨i + a + g₁.size + b + g₂.size + a - 1, mem_range'.2 ⟨by omega, by omega⟩, ?_⟩
    rw [if_pos p1]
    refine List.mem_flatMap.2 ⟨i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size, mem_range'.2 ⟨by omega, by omega⟩, ?_⟩
    rw [if_pos p3]
    refine List.mem_flatMap.2 ⟨i + a + g₁.size, mem_range'.2 ⟨by omega, by omega⟩, ?_⟩
    refine List.mem_flatMap.2 ⟨i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1, mem_range'.2 ⟨by omega, by omega⟩, ?_⟩
    rw [if_pos p2]
    refine List.mem_flatMap.2 ⟨a, mem_range'.2 ⟨by omega, by omega⟩, ?_⟩
    rw [if_pos ⟨by omega, hs.1⟩]
    refine List.mem_flatMap.2 ⟨b, mem_range'.2 ⟨by omega, by omega⟩, ?_⟩
    rw [if_pos ⟨by omega, hs.2.1⟩]
    refine List.mem_flatMap.2 ⟨c, mem_range'.2 ⟨by omega, by omega⟩, ?_⟩
    rw [if_pos ⟨by omega, by omega, hs.2.2⟩]
    refine List.mem_flatMap.2 ⟨g₁, ?_, List.mem_flatMap.2 ⟨g₂, ?_, List.mem_flatMap.2 ⟨g₃, ?_, List.mem_flatMap.2 ⟨g₄, ?_,
      List.mem_map.2 ⟨g₅, ?_, rfl⟩⟩⟩⟩⟩
    · rw [show i + a + g₁.size - (i + a) = g₁.size by omega]; exact mem_gapsL hg.1
    · rw [show i + a + g₁.size + b + g₂.size + a - 1 - a + 1 - (i + a + g₁.size + b) = g₂.size by omega]; exact mem_gapsL hg.2.1
    · rw [show i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size - (i + a + g₁.size + b + g₂.size + a - 1 + 1) = g₃.size by omega]
      exact mem_gapsL hg.2.2.1
    · rw [show i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1 - b + 1 -
        (i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c) = g₄.size by omega]
      exact mem_gapsL hg.2.2.2.1
    · rw [show i + (2 * a + 2 * b + 2 * c + g₁.size + g₂.size + g₃.size + g₄.size + g₅.size) - 1 - c + 1 -
        (i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1 + 1) = g₅.size by omega]
      exact mem_gapsL hg.2.2.2.2

/-- **Every structure of the class is in the list.** -/
theorem mem_genF (S : KS) : ∀ i, K.okK i S = true → i + S.size ≤ n → S ∈ K.genF n i S.size := by
  induction S with
  | nil => intro i _ _; simp [KS.size, KM.genF]
  | dot r ih =>
    intro i h hn
    simp only [KS.size] at hn ⊢
    rw [KM.genF]
    exact List.mem_append_left _ (List.mem_append_left _ (List.mem_map.2 ⟨r, ih (i + 1) (by simpa [KM.okK] using h) (by omega), rfl⟩))
  | arc x r ihx ihr =>
    intro i h hn
    simp only [KM.okK, Bool.and_eq_true] at h
    simp only [KS.size] at hn ⊢
    rw [show x.size + r.size + 2 = (x.size + r.size + 1) + 1 by omega, KM.genF]
    refine List.mem_append_left _ (List.mem_append_right _ ?_)
    simp only [List.mem_flatMap, mem_range']
    refine ⟨i + x.size + 1, ⟨by omega, by omega⟩, ?_⟩
    rw [dif_pos ⟨by omega, by omega, h.1.1⟩]
    refine List.mem_flatMap.2 ⟨x, ?_, List.mem_map.2 ⟨r, ?_, rfl⟩⟩
    · rw [show i + x.size + 1 - (i + 1) = x.size by omega]; exact ihx (i + 1) h.1.2 (by omega)
    · rw [show i + (x.size + r.size + 1) - (i + x.size + 1) = r.size by omega]; exact ihr _ h.2 (by omega)
  | knot k r ih =>
    intro i h hn
    simp only [KM.okK, Bool.and_eq_true] at h
    simp only [KS.size] at hn ⊢
    have hs := Knot.size_ge (by simp only [KM.knotOK, Bool.and_eq_true] at h; exact h.1.1.1)
    rw [show k.size + r.size = (k.size + r.size - 1) + 1 by omega, KM.genF]
    refine List.mem_append_right _ ?_
    simp only [List.mem_flatMap, mem_range']
    refine ⟨i + k.size - 1, ⟨by omega, by omega⟩, ?_⟩
    rw [dif_pos ⟨by omega, by omega⟩]
    refine List.mem_flatMap.2 ⟨k, mem_knotsOn h.1 (by omega), List.mem_map.2 ⟨r, ?_, rfl⟩⟩
    rw [show i + (k.size + r.size - 1) - (i + k.size - 1) = r.size by omega, show i + k.size - 1 + 1 = i + k.size by omega]
    exact ih _ h.2 (by omega)

end Complete

/-! ## The ensemble -/

namespace KM
variable (K : KM) (n : Nat)

def ensembleK : Finset KS := (K.genF n 0 n).toFinset.filter fun S => K.CompatK n S

noncomputable def partitionK : ℝ := ∑ S ∈ K.ensembleK n, boltz (K.energyK S)

noncomputable def probK (T : KS) : ℝ := boltz (K.energyK T) / K.partitionK n

theorem mem_ensembleK {S : KS} : S ∈ K.ensembleK n ↔ K.CompatK n S := by
  simp only [ensembleK, Finset.mem_filter, List.mem_toFinset, and_iff_right_iff_imp]
  intro h
  have := mem_genF (K := K) (n := n) S 0 h.2 (by rw [Nat.zero_add, h.1])
  rwa [h.1] at this

theorem partitionK_pos {T : KS} (hT : K.CompatK n T) : 0 < K.partitionK n :=
  Finset.sum_pos' (fun _ _ => boltz_nonneg _) ⟨T, (K.mem_ensembleK n).2 hT, FullTurner.boltz_pos _⟩

theorem probK_nonneg (T : KS) : 0 ≤ K.probK n T := div_nonneg (boltz_nonneg _) (Finset.sum_nonneg fun _ _ => boltz_nonneg _)

end KM

/-! ## Sizes -/

theorem gapsL_size {K : KM} {x l : Nat} {g : SS} (h : g ∈ K.gapsL x l) : g.size = l :=
  (mem_listSS g l).1 (List.mem_filter.1 h).1

theorem knotsOn_size {K : KM} {n i q : Nat} {kn : Knot} (h : kn ∈ K.knotsOn n i q) : kn.size = q + 1 - i := by
  simp only [KM.knotsOn, List.mem_append] at h
  rcases h with h | h
  · simp only [KM.knotsH, List.mem_flatMap, mem_range'] at h
    obtain ⟨e, he, h⟩ := h
    split at h
    · obtain ⟨s, hs, h⟩ := List.mem_flatMap.1 h
      split at h
      · obtain ⟨a, ha, h⟩ := List.mem_flatMap.1 h
        split at h
        · rename_i ga
          obtain ⟨b, hb, h⟩ := List.mem_flatMap.1 h
          split at h
          · rename_i gb
            obtain ⟨g₁, h1, h⟩ := List.mem_flatMap.1 h
            obtain ⟨g₂, h2, h⟩ := List.mem_flatMap.1 h
            obtain ⟨g₃, h3, rfl⟩ := List.mem_map.1 h
            have := gapsL_size h1; have := gapsL_size h2; have := gapsL_size h3
            rw [mem_range'] at hs ha hb
            simp only [Knot.size]; omega
          · simp at h
        · simp at h
      · simp at h
    · simp at h
  · simp only [KM.knotsKK, List.mem_flatMap, mem_range'] at h
    obtain ⟨e, he, h⟩ := h
    split at h
    · obtain ⟨u, hu, h⟩ := List.mem_flatMap.1 h
      split at h
      · obtain ⟨s, hs, h⟩ := List.mem_flatMap.1 h
        obtain ⟨t, ht, h⟩ := List.mem_flatMap.1 h
        split at h
        · obtain ⟨a, ha, h⟩ := List.mem_flatMap.1 h
          split at h
          · rename_i ga
            obtain ⟨b, hb, h⟩ := List.mem_flatMap.1 h
            split at h
            · rename_i gb
              obtain ⟨c, hc, h⟩ := List.mem_flatMap.1 h
              split at h
              · rename_i gc
                obtain ⟨g₁, h1, h⟩ := List.mem_flatMap.1 h
                obtain ⟨g₂, h2, h⟩ := List.mem_flatMap.1 h
                obtain ⟨g₃, h3, h⟩ := List.mem_flatMap.1 h
                obtain ⟨g₄, h4, h⟩ := List.mem_flatMap.1 h
                obtain ⟨g₅, h5, rfl⟩ := List.mem_map.1 h
                have := gapsL_size h1; have := gapsL_size h2; have := gapsL_size h3; have := gapsL_size h4; have := gapsL_size h5
                rw [mem_range'] at hu hs ht ha hb hc
                simp only [Knot.size]; omega
              · simp at h
            · simp at h
          · simp at h
        · simp at h
      · simp at h
    · simp at h

theorem genF_size {K : KM} {n : Nat} : ∀ {s i : Nat} {S : KS}, S ∈ K.genF n i s → S.size = s := by
  intro s
  induction s using Nat.strong_induction_on with
  | _ s ih =>
    intro i S h
    cases s with
    | zero => simp only [KM.genF, List.mem_singleton] at h; subst h; rfl
    | succ s =>
      rw [KM.genF] at h
      simp only [List.mem_append, List.mem_map, List.mem_flatMap, mem_range'] at h
      rcases h with (⟨r, hr, rfl⟩ | ⟨k, hk, h⟩) | ⟨q, hq, h⟩
      · simp only [KS.size]; rw [ih s (by omega) hr]
      · split at h
        · rename_i hk'
          obtain ⟨x, hx, h⟩ := List.mem_flatMap.1 h
          obtain ⟨r, hr, rfl⟩ := List.mem_map.1 h
          have := ih _ (by omega) hx; have := ih _ (by omega) hr
          simp only [KS.size]; omega
        · simp at h
      · split at h
        · rename_i hq'
          obtain ⟨kn, hkn, h⟩ := List.mem_flatMap.1 h
          obtain ⟨r, hr, rfl⟩ := List.mem_map.1 h
          have := knotsOn_size hkn; have := ih _ (by omega) hr
          simp only [KS.size]; omega
        · simp at h

/-! ## Sums -/

theorem sum_flatMapR {α β : Type} (f : α → List β) (g : β → ℝ) : ∀ l : List α, ((l.flatMap f).map g).sum = (l.map fun a => ((f a).map g).sum).sum
  | [] => rfl
  | a :: l => by rw [List.flatMap_cons, List.map_append, List.sum_append, sum_flatMapR f g l]; rfl

theorem sum_mulR (c : ℝ) {α : Type} (f : α → ℝ) : ∀ l : List α, (l.map fun a => c * f a).sum = c * (l.map f).sum
  | [] => by simp
  | a :: l => by simp only [List.map_cons, List.sum_cons, sum_mulR c f l, mul_add]

theorem sum_mulR' (c : ℝ) {α : Type} (f : α → ℝ) : ∀ l : List α, (l.map f).sum * c = (l.map fun a => f a * c).sum
  | [] => by simp
  | a :: l => by simp only [List.map_cons, List.sum_cons, ← sum_mulR' c f l, add_mul]

theorem sum_nonnegR {α : Type} {f : α → ℝ} (h : ∀ a, 0 ≤ f a) : ∀ l : List α, 0 ≤ (l.map f).sum
  | [] => by simp
  | a :: l => by simp only [List.map_cons, List.sum_cons]; exact add_nonneg (h a) (sum_nonnegR h l)

theorem sum_leR {α : Type} {f g : α → ℝ} : ∀ l : List α, (∀ a ∈ l, f a ≤ g a) → (l.map f).sum ≤ (l.map g).sum
  | [], _ => le_rfl
  | a :: l, h => by
    simp only [List.map_cons, List.sum_cons]
    exact add_le_add (h a (List.mem_cons_self ..)) (sum_leR l fun b hb => h b (List.mem_cons_of_mem _ hb))

theorem sum_congrR {α : Type} {f g : α → ℝ} : ∀ l : List α, (∀ a ∈ l, f a = g a) → (l.map f).sum = (l.map g).sum
  | [], _ => rfl
  | a :: l, h => by
    simp only [List.map_cons, List.sum_cons]
    rw [h a (List.mem_cons_self ..), sum_congrR l fun b hb => h b (List.mem_cons_of_mem _ hb)]

theorem sum_toFinset_leK {f : KS → ℝ} (h : ∀ S, 0 ≤ f S) : ∀ l : List KS, ∑ S ∈ l.toFinset, f S ≤ (l.map f).sum
  | [] => by simp
  | a :: l => by
    have ih := sum_toFinset_leK h l
    rw [List.toFinset_cons, List.map_cons, List.sum_cons]
    by_cases ha : a ∈ l.toFinset
    · rw [Finset.insert_eq_of_mem ha]; have := h a; linarith
    · rw [Finset.sum_insert ha]; linarith

namespace KM
variable (K : KM) (n : Nat)

/-- Weight of a forest with at least `m` branches. -/
noncomputable def FW (c : KCtx) (m i : Nat) (S : KS) : ℝ := if m ≤ S.branches then boltz (K.forestK c i S) else 0

/-- Sum over all forests on `i .. i + s - 1` with at least `m` branches. -/
noncomputable def FZ (c : KCtx) (m i s : Nat) : ℝ := ((K.genF n i s).map (K.FW c m i)).sum

/-- Sum over all contents of the helix at site `i` with `a` inner sites. -/
noncomputable def AZ (i a : Nat) : ℝ := ((K.genF n (i + 1) a).map fun x => boltz (K.arcEK i x)).sum

/-- Sum over all pseudoknots on the sites `i .. q`. -/
noncomputable def KZ (i q : Nat) : ℝ := ((K.knotsOn n i q).map fun k => boltz (K.coreE i k)).sum

theorem FW_nonneg (c : KCtx) (m i : Nat) (S : KS) : 0 ≤ K.FW c m i S := by unfold FW; split <;> simp [boltz_nonneg]
theorem FZ_nonneg (c : KCtx) (m i s : Nat) : 0 ≤ K.FZ n c m i s := sum_nonnegR (K.FW_nonneg c m i) _
theorem AZ_nonneg (i a : Nat) : 0 ≤ K.AZ n i a := sum_nonnegR (fun _ => boltz_nonneg _) _
theorem KZ_nonneg (i q : Nat) : 0 ≤ K.KZ n i q := sum_nonnegR (fun _ => boltz_nonneg _) _

theorem FZ_zero (c : KCtx) (m i : Nat) : K.FZ n c m i 0 = if m = 0 then 1 else 0 := by
  simp only [FZ, genF, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero, FW, KS.branches, forestK]
  rcases Nat.eq_zero_or_pos m with rfl | hm
  · simp [FullTurner.boltz_zero]
  · simp [show ¬ m ≤ 0 by omega, show m ≠ 0 by omega]

/-- **Decomposition by the first element.** -/
theorem FZ_succ (c : KCtx) (m i s : Nat) : K.FZ n c m i (s + 1) = boltz c.u * K.FZ n c m (i + 1) s +
    ((range' s (i + 1)).map fun k => if i < k ∧ k ≤ i + s ∧ K.pair i k = true then
      boltz (c.br i k) * K.AZ n i (k - (i + 1)) * K.FZ n c (m - 1) (k + 1) (i + s - k) else 0).sum +
    ((range' s (i + 1)).map fun q => if i < q ∧ q ≤ i + s then
      boltz c.kn * K.KZ n i q * K.FZ n c (m - 2) (q + 1) (i + s - q) else 0).sum := by
  rw [FZ, genF, List.map_append, List.map_append, List.sum_append, List.sum_append]
  congr 1
  congr 1
  · rw [List.map_map, FZ, ← sum_mulR]
    refine sum_congrR _ fun r _ => ?_
    simp only [Function.comp, FW, KS.branches, forestK, boltz_add]
    by_cases hm : m ≤ r.branches
    · simp only [hm, ite_true]
    · simp only [hm, ite_false, mul_zero]
  · rw [sum_flatMapR]
    refine sum_congrR _ fun k _ => ?_
    by_cases hk : i < k ∧ k ≤ i + s ∧ K.pair i k = true
    · rw [dif_pos hk, if_pos hk, sum_flatMapR, AZ, FZ]
      rw [mul_comm (boltz (c.br i k)), mul_assoc, ← sum_mulR, mul_comm, ← sum_mulR]
      refine sum_congrR _ fun x hx => ?_
      have hxs : x.size = k - (i + 1) := genF_size hx
      rw [List.map_map, mul_comm, ← sum_mulR]
      refine sum_congrR _ fun r _ => ?_
      simp only [Function.comp, FW, KS.branches, forestK]
      rw [show i + x.size + 1 = k by omega, show i + x.size + 2 = k + 1 by omega]
      by_cases hm : m ≤ r.branches + 1
      · have hm' : m - 1 ≤ r.branches := by omega
        simp only [hm, hm', ite_true, boltz_add]; try ring
      · have hm' : ¬ m - 1 ≤ r.branches := by omega
        simp only [hm, hm', ite_false]; ring
    · rw [dif_neg hk, if_neg hk]; rfl
  · rw [sum_flatMapR]
    refine sum_congrR _ fun q _ => ?_
    by_cases hq : i < q ∧ q ≤ i + s
    · rw [dif_pos hq, if_pos hq, sum_flatMapR, KZ, ← sum_mulR (boltz c.kn) (fun k => boltz (K.coreE i k)), sum_mulR', FZ]
      refine sum_congrR _ fun kn hkn => ?_
      have hks : kn.size = q + 1 - i := knotsOn_size hkn
      rw [List.map_map, ← sum_mulR]
      refine sum_congrR _ fun r _ => ?_
      simp only [Function.comp, FW, KS.branches, forestK]
      rw [show i + kn.size = q + 1 by omega]
      by_cases hm : m ≤ r.branches + 2
      · have hm' : m - 2 ≤ r.branches := by omega
        simp only [hm, hm', ite_true, boltz_add]; try ring
      · have hm' : ¬ m - 2 ≤ r.branches := by omega
        simp only [hm, hm', ite_false, mul_zero]
    · rw [dif_neg hq, if_neg hq]; rfl

/-- The single forest without branches. -/
theorem count0 : ∀ s p, ((K.genF n p s).map fun x => if x.branches = 0 then (1 : ℝ) else 0).sum = 1 := by
  intro s
  induction s with
  | zero => intro p; simp [genF, KS.branches]
  | succ s ih =>
    intro p
    rw [genF, List.map_append, List.map_append, List.sum_append, List.sum_append, List.map_map]
    have h1 : ((K.genF n (p + 1) s).map ((fun x => if x.branches = 0 then (1 : ℝ) else 0) ∘ KS.dot)).sum = 1 := by
      have e : ((K.genF n (p + 1) s).map ((fun x => if x.branches = 0 then (1 : ℝ) else 0) ∘ KS.dot)) =
          (K.genF n (p + 1) s).map (fun x => if x.branches = 0 then (1 : ℝ) else 0) := rfl
      rw [e]; exact ih (p + 1)
    have h2 : (((range' s (p + 1)).flatMap fun k => if h : p < k ∧ k ≤ p + s ∧ K.pair p k = true then
        (K.genF n (p + 1) (k - (p + 1))).flatMap fun x => (K.genF n (k + 1) (p + s - k)).map (KS.arc x) else []).map
        fun x => if x.branches = 0 then (1 : ℝ) else 0).sum = 0 := by
      refine le_antisymm ?_ (sum_nonnegR (fun _ => by split <;> norm_num) _)
      calc _ ≤ ((((range' s (p + 1)).flatMap fun k => if h : p < k ∧ k ≤ p + s ∧ K.pair p k = true then
            (K.genF n (p + 1) (k - (p + 1))).flatMap fun x => (K.genF n (k + 1) (p + s - k)).map (KS.arc x) else []).map
            fun _ => (0 : ℝ))).sum := by
            refine sum_leR _ fun x hx => ?_
            simp only [List.mem_flatMap] at hx
            obtain ⟨k, -, hx⟩ := hx
            split at hx
            · obtain ⟨y, -, hx⟩ := List.mem_flatMap.1 hx
              obtain ⟨r, -, rfl⟩ := List.mem_map.1 hx
              simp [KS.branches]
            · simp at hx
        _ = 0 := by simp
    have h3 : (((range' s (p + 1)).flatMap fun q => if h : p < q ∧ q ≤ p + s then
        (K.knotsOn n p q).flatMap fun kn => (K.genF n (q + 1) (p + s - q)).map (KS.knot kn) else []).map
        fun x => if x.branches = 0 then (1 : ℝ) else 0).sum = 0 := by
      refine le_antisymm ?_ (sum_nonnegR (fun _ => by split <;> norm_num) _)
      calc _ ≤ ((((range' s (p + 1)).flatMap fun q => if h : p < q ∧ q ≤ p + s then
            (K.knotsOn n p q).flatMap fun kn => (K.genF n (q + 1) (p + s - q)).map (KS.knot kn) else []).map
            fun _ => (0 : ℝ))).sum := by
            refine sum_leR _ fun x hx => ?_
            simp only [List.mem_flatMap] at hx
            obtain ⟨q, -, hx⟩ := hx
            split at hx
            · obtain ⟨kn, -, hx⟩ := List.mem_flatMap.1 hx
              obtain ⟨r, -, rfl⟩ := List.mem_map.1 hx
              simp [KS.branches]
            · simp at hx
        _ = 0 := by simp
    rw [h1, h2, h3]; ring

end KM

/-! ## Upper tables -/

/-- Row inequalities for forests with pseudoknots. -/
structure RowUpperK (K : KM) (V N : Nat → Nat → ℝ) (c : KM.KCtx) (M : Nat) (t : Nat → Nat → ℝ) (e : Nat) : Prop where
  stop : 1 ≤ t 0 e
  nonneg : ∀ m i, m ≤ M → i ≤ e → 0 ≤ t m i
  step : ∀ m i, m ≤ M → i < e → boltz c.u * t m (i + 1) +
    sumR (fun k => if K.pair i k = true then boltz (c.br i k) * V i k * t (m - 1) (k + 1) else 0) (e - (i + 1)) (i + 1) +
    sumR (fun q => boltz c.kn * N i q * t (m - 2) (q + 1)) (e - (i + 1)) (i + 1) ≤ t m i

section Bounds
variable {K : KM} {n : Nat} {V N : Nat → Nat → ℝ}

theorem FZ_le {c : KM.KCtx} {M e : Nat} {t : Nat → Nat → ℝ} (h : RowUpperK K V N c M t e)
    (hV0 : ∀ i j, 0 ≤ V i j) (hN0 : ∀ i j, 0 ≤ N i j) : ∀ s i m, m ≤ M → i + s = e →
    (∀ i' a, i ≤ i' → i' + a + 1 < e → K.pair i' (i' + a + 1) = true → K.AZ n i' a ≤ V i' (i' + a + 1)) →
    (∀ i' q, i ≤ i' → i' < q → q < e → K.KZ n i' q ≤ N i' q) → K.FZ n c m i s ≤ t m i := by
  intro s
  induction s using Nat.strong_induction_on with
  | _ s ih =>
    intro i m hm he hA hK
    cases s with
    | zero =>
      obtain rfl : i = e := by omega
      rw [KM.FZ_zero]
      split
      · rename_i h0; subst h0; exact h.stop
      · exact h.nonneg m i hm le_rfl
    | succ s =>
      rw [KM.FZ_succ]
      refine le_trans (add_le_add (add_le_add (mul_le_mul_of_nonneg_left (ih s (by omega) (i + 1) m hm (by omega)
        (fun i' a h1 => hA i' a (by omega)) (fun i' q h1 => hK i' q (by omega))) (boltz_nonneg _)) ?_) ?_) (h.step m i hm (by omega))
      · rw [sum_range', show e - (i + 1) = s by omega]
        refine sumR_le fun k h1 h2 => ?_
        by_cases hk : i < k ∧ k ≤ i + s ∧ K.pair i k = true
        · rw [if_pos hk, if_pos hk.2.2]
          have e1 : i + (k - (i + 1)) + 1 = k := by omega
          have h3 := hA i (k - (i + 1)) le_rfl (by omega) (by rw [e1]; exact hk.2.2)
          rw [e1] at h3
          have h4 := ih (i + s - k) (by omega) (k + 1) (m - 1) (by omega) (by omega)
            (fun i' a h1 => hA i' a (by omega)) (fun i' q h1 => hK i' q (by omega))
          exact mul_le_mul (mul_le_mul_of_nonneg_left h3 (boltz_nonneg _)) h4 (KM.FZ_nonneg _ _ _ _ _ _)
            (mul_nonneg (boltz_nonneg _) (hV0 _ _))
        · rw [if_neg hk]
          split
          · exact mul_nonneg (mul_nonneg (boltz_nonneg _) (hV0 _ _)) (h.nonneg _ _ (by omega) (by omega))
          · exact le_rfl
      · rw [sum_range', show e - (i + 1) = s by omega]
        refine sumR_le fun q h1 h2 => ?_
        by_cases hq : i < q ∧ q ≤ i + s
        · rw [if_pos hq]
          have h3 := hK i q le_rfl hq.1 (by omega)
          have h4 := ih (i + s - q) (by omega) (q + 1) (m - 2) (by omega) (by omega)
            (fun i' a h1 => hA i' a (by omega)) (fun i' q' h1 => hK i' q' (by omega))
          exact mul_le_mul (mul_le_mul_of_nonneg_left h3 (boltz_nonneg _)) h4 (KM.FZ_nonneg _ _ _ _ _ _)
            (mul_nonneg (boltz_nonneg _) (hN0 _ _))
        · rw [if_neg hq]
          exact mul_nonneg (mul_nonneg (boltz_nonneg _) (hN0 _ _)) (h.nonneg _ _ (by omega) (by omega))

theorem branches_zero {x : KS} (h : x.branches = 0) (q : Nat) : x.hasKnot = false ∧ x.tops q = [] := by
  have hk : x.hasKnot = false := by
    by_contra hc; have := KS.two_le_branches (by simpa using hc); omega
  refine ⟨hk, ?_⟩
  have := KS.branches_eq hk q
  exact List.eq_nil_of_length_eq_zero (by omega)

theorem branches_one {x : KS} (h : x.branches = 1) (q : Nat) : x.hasKnot = false ∧ (x.tops q).length = 1 := by
  have hk : x.hasKnot = false := by
    by_contra hc; have := KS.two_le_branches (by simpa using hc); omega
  exact ⟨hk, by have := KS.branches_eq hk q; omega⟩

/-- Weight of a forest with a single helix `(k, y)`, as the content of an internal loop closed by `(i, j)`. -/
noncomputable def oneW (K : KM) (i j p : Nat) (x : KS) : ℝ :=
  match x.tops p with
  | [(k, y)] => boltz (K.interior i j k (k + y.size + 1)) * boltz (K.arcEK k y)
  | _ => 0

theorem oneW_nonneg (i j p : Nat) (x : KS) : 0 ≤ oneW K i j p x := by
  unfold oneW; split
  · exact mul_nonneg (boltz_nonneg _) (boltz_nonneg _)
  · exact le_rfl

/-- Contents with exactly one helix: bounded by the internal-loop sum of the pair inequality. -/
theorem one_le {i j : Nat} (hV0 : ∀ i j, 0 ≤ V i j)
    (hA : ∀ k l, i < k → l < j → k < l → K.pair k l = true → K.AZ n k (l - (k + 1)) ≤ V k l) :
    ∀ s p, i < p → p + s ≤ j → ((K.genF n p s).map fun x => if x.branches = 1 then oneW K i j p x else 0).sum ≤
      sumR (fun k => sumR (fun l => if K.pair k l = true then boltz (K.interior i j k l) * V k l else 0) (p + s - (k + 1)) (k + 1)) s p := by
  intro s
  induction s with
  | zero => intro p _ _; simp [KM.genF, KS.branches, sumR]
  | succ s ih =>
    intro p hp hj
    rw [KM.genF, List.map_append, List.map_append, List.sum_append, List.sum_append, sumR]
    have hrest : 0 ≤ sumR (fun k => sumR (fun l => if K.pair k l = true then boltz (K.interior i j k l) * V k l else 0)
        (p + (s + 1) - (k + 1)) (k + 1)) s (p + 1) :=
      FullTurner.sumR_nonneg fun k _ _ => FullTurner.sumR_nonneg fun l _ _ => by
        split
        · exact mul_nonneg (boltz_nonneg _) (hV0 _ _)
        · exact le_rfl
    -- the forests that start with an unpaired site
    have h1 : ((K.genF n (p + 1) s).map ((fun x => if x.branches = 1 then oneW K i j p x else 0) ∘ KS.dot)).sum ≤
        sumR (fun k => sumR (fun l => if K.pair k l = true then boltz (K.interior i j k l) * V k l else 0) (p + (s + 1) - (k + 1)) (k + 1)) s (p + 1) := by
      have e : ((K.genF n (p + 1) s).map ((fun x => if x.branches = 1 then oneW K i j p x else 0) ∘ KS.dot)) =
          (K.genF n (p + 1) s).map (fun x => if x.branches = 1 then oneW K i j (p + 1) x else 0) := by
        refine List.map_congr_left fun x _ => ?_
        rfl
      rw [e, show p + (s + 1) = p + 1 + s by omega]
      exact ih (p + 1) (by omega) (by omega)
    -- the forests that start with a helix: only those with nothing else
    have h2 : (((range' s (p + 1)).flatMap fun k => if h : p < k ∧ k ≤ p + s ∧ K.pair p k = true then
        (K.genF n (p + 1) (k - (p + 1))).flatMap fun x => (K.genF n (k + 1) (p + s - k)).map (KS.arc x) else []).map
        fun x => if x.branches = 1 then oneW K i j p x else 0).sum ≤
        sumR (fun l => if K.pair p l = true then boltz (K.interior i j p l) * V p l else 0) (p + (s + 1) - (p + 1)) (p + 1) := by
      rw [sum_flatMapR, sum_range', show p + (s + 1) - (p + 1) = s by omega]
      refine sumR_le fun l h1 h2 => ?_
      by_cases hl : p < l ∧ l ≤ p + s ∧ K.pair p l = true
      · rw [dif_pos hl, if_pos hl.2.2, sum_flatMapR]
        have e : ((K.genF n (p + 1) (l - (p + 1))).map fun x => (((K.genF n (l + 1) (p + s - l)).map (KS.arc x)).map
            fun x => if x.branches = 1 then oneW K i j p x else 0).sum) =
            (K.genF n (p + 1) (l - (p + 1))).map fun x => boltz (K.interior i j p l) * boltz (K.arcEK p x) := by
          refine List.map_congr_left fun x hx => ?_
          have hxs : x.size = l - (p + 1) := genF_size hx
          rw [List.map_map]
          have e2 : ((K.genF n (l + 1) (p + s - l)).map ((fun x => if x.branches = 1 then oneW K i j p x else 0) ∘ KS.arc x)) =
              (K.genF n (l + 1) (p + s - l)).map fun r => boltz (K.interior i j p l) * boltz (K.arcEK p x) *
                (if r.branches = 0 then (1 : ℝ) else 0) := by
            refine List.map_congr_left fun r _ => ?_
            simp only [Function.comp, KS.branches]
            by_cases hr : r.branches = 0
            · have := (branches_zero hr (p + x.size + 2)).2
              simp only [hr, ite_true, oneW, KS.tops, this, mul_one]
              rw [show p + x.size + 1 = l by omega]
            · simp only [show ¬ r.branches + 1 = 1 by omega, hr, ite_false, mul_zero]
          rw [e2, sum_mulR, KM.count0, mul_one]
        rw [e, sum_mulR]
        refine mul_le_mul_of_nonneg_left ?_ (boltz_nonneg _)
        exact hA p l hp (by omega) (by omega) hl.2.2
      · rw [dif_neg hl]
        simp only [List.map_nil, List.sum_nil]
        split
        · exact mul_nonneg (boltz_nonneg _) (hV0 _ _)
        · exact le_rfl
    -- the forests that start with a pseudoknot have at least two branches
    have h3 : (((range' s (p + 1)).flatMap fun q => if h : p < q ∧ q ≤ p + s then
        (K.knotsOn n p q).flatMap fun kn => (K.genF n (q + 1) (p + s - q)).map (KS.knot kn) else []).map
        fun x => if x.branches = 1 then oneW K i j p x else 0).sum = 0 := by
      have : ∀ x ∈ ((range' s (p + 1)).flatMap fun q => if h : p < q ∧ q ≤ p + s then
          (K.knotsOn n p q).flatMap fun kn => (K.genF n (q + 1) (p + s - q)).map (KS.knot kn) else []),
          (if x.branches = 1 then oneW K i j p x else 0) = (fun _ => (0 : ℝ)) x := by
        intro x hx
        simp only [List.mem_flatMap] at hx
        obtain ⟨q, -, hx⟩ := hx
        split at hx
        · obtain ⟨kn, -, hx⟩ := List.mem_flatMap.1 hx
          obtain ⟨r, -, rfl⟩ := List.mem_map.1 hx
          simp [KS.branches]
        · simp at hx
      rw [sum_congrR _ this]; simp
    rw [List.map_map]
    have := add_le_add (add_le_add h1 h2) (le_of_eq h3)
    rw [show p + (s + 1) - (p + 1) = s by omega] at this
    rw [show p + (s + 1) - (p + 1) = s by omega]
    linarith

/-- The McCaskill inequalities of the class: helices, multiloop rows, exterior rows, pseudoknot cores. -/
structure UpperK (K : KM) (n : Nat) (V N : Nat → Nat → ℝ) (R : Nat → Nat → Nat → ℝ) (W : Nat → ℝ) : Prop where
  V0 : ∀ i j, 0 ≤ V i j
  N0 : ∀ i j, 0 ≤ N i j
  pair : ∀ i j, i < j → j < n → K.pair i j = true → boltz (K.hairpin i j) +
    sumR (fun k => sumR (fun l => if K.pair k l = true then boltz (K.interior i j k l) * V k l else 0) (j - (k + 1)) (k + 1))
      (j - (i + 1)) (i + 1) + boltz (K.mlClose i j) * R 2 (i + 1) j ≤ V i j
  knot : ∀ i q, i < q → q < n → K.KZ n i q ≤ N i q
  inner : ∀ e, e ≤ n → RowUpperK K V N K.mlK 2 (fun m i => R m i e) e
  outer : RowUpperK K V N K.extK 0 (fun _ i => W i) n

theorem AZ_le {R : Nat → Nat → Nat → ℝ} {W : Nat → ℝ} (h : UpperK K n V N R W) : ∀ a i, i + a + 1 < n → K.pair i (i + a + 1) = true →
    K.AZ n i a ≤ V i (i + a + 1) := by
  intro a
  induction a using Nat.strong_induction_on with
  | _ a ih =>
    intro i hn hp
    set j := i + a + 1 with hj
    -- the three classes of contents
    have split : ∀ x ∈ K.genF n (i + 1) a, boltz (K.arcEK i x) =
        (if x.branches = 0 then boltz (K.hairpin i j) else 0) + (if x.branches = 1 then oneW K i j (i + 1) x else 0) +
        boltz (K.mlClose i j) * K.FW K.mlK 2 (i + 1) x := by
      intro x hx
      have hxs : x.size = a := genF_size hx
      rcases Nat.lt_trichotomy x.branches 1 with h0 | h1 | h2
      · have h0' : x.branches = 0 := by omega
        obtain ⟨hk, ht⟩ := branches_zero h0' (i + 1)
        rw [K.arcEK_hairpin hk ht, if_pos h0', if_neg (by omega)]
        simp only [KM.FW, show ¬ 2 ≤ x.branches by omega, ite_false, mul_zero, add_zero, hj, hxs]
      · obtain ⟨hk, hl⟩ := branches_one h1 (i + 1)
        match ht : x.tops (i + 1), hl with
        | [(k, y)], _ =>
          rw [K.arcEK_interior hk ht, if_neg (by omega), if_pos h1]
          simp only [KM.FW, show ¬ 2 ≤ x.branches by omega, ite_false, mul_zero, add_zero, zero_add, oneW, ht, boltz_add, hj, hxs]
      · have hb : 2 ≤ x.branches := by omega
        have hm : x.hasKnot = true ∨ 2 ≤ (x.tops (i + 1)).length := by
          by_cases hk : x.hasKnot = true
          · exact Or.inl hk
          · right; rw [← KS.branches_eq (by simpa using hk) (i + 1)]; exact hb
        rw [K.arcEK_multi hm, if_neg (by omega), if_neg (by omega)]
        simp only [KM.FW, hb, ite_true, boltz_add, zero_add, hj, hxs]
    rw [KM.AZ, sum_congrR _ split, List.map_congr_left (fun _ _ => rfl)]
    have e0 : ((K.genF n (i + 1) a).map fun x => (if x.branches = 0 then boltz (K.hairpin i j) else 0) +
        (if x.branches = 1 then oneW K i j (i + 1) x else 0) + boltz (K.mlClose i j) * K.FW K.mlK 2 (i + 1) x).sum =
        boltz (K.hairpin i j) * ((K.genF n (i + 1) a).map fun x => if x.branches = 0 then (1 : ℝ) else 0).sum +
        ((K.genF n (i + 1) a).map fun x => if x.branches = 1 then oneW K i j (i + 1) x else 0).sum +
        boltz (K.mlClose i j) * K.FZ n K.mlK 2 (i + 1) a := by
      rw [KM.FZ, ← sum_mulR, ← sum_mulR]
      induction (K.genF n (i + 1) a) with
      | nil => simp
      | cons x l ihl =>
        simp only [List.map_cons, List.sum_cons]
        rw [ihl]
        split <;> ring
    rw [e0, KM.count0, mul_one]
    have b1 := one_le (K := K) (n := n) (i := i) (j := j) h.V0 (fun k l h1 h2 h3 hq => by
        have e1 : k + (l - (k + 1)) + 1 = l := by omega
        have := ih (l - (k + 1)) (by omega) k (by omega) (by rw [e1]; exact hq)
        rwa [e1] at this) a (i + 1) (by omega) (by omega)
    have b2 := FZ_le (h.inner j (by omega)) h.V0 h.N0 a (i + 1) 2 le_rfl (by omega)
      (fun i' a' h1 h2 hq => ih a' (by omega) i' (by omega) hq) (fun i' q h1 h2 h3 => h.knot i' q h2 (by omega))
    have h0 := h.pair i j (by omega) hn hp
    rw [show j - (i + 1) = a by omega] at h0
    rw [show i + 1 + a = j by omega] at b1
    have b3 := mul_le_mul_of_nonneg_left b2 (boltz_nonneg (K.mlClose i j))
    linarith

/-- **McCaskill soundness for the class: `Z ≤ W 0`.** -/
theorem partitionK_le {R : Nat → Nat → Nat → ℝ} {W : Nat → ℝ} (h : UpperK K n V N R W) : K.partitionK n ≤ W 0 := by
  have b := FZ_le h.outer h.V0 h.N0 n 0 0 le_rfl (by omega) (fun i' a _ h2 hq => AZ_le h a i' h2 hq)
    (fun i' q _ h2 h3 => h.knot i' q h2 h3)
  refine le_trans ?_ b
  unfold KM.partitionK KM.ensembleK KM.FZ
  refine le_trans (Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _) fun _ _ _ => boltz_nonneg _) ?_
  refine le_trans (le_of_eq (Finset.sum_congr rfl fun S _ => ?_)) (sum_toFinset_leK (f := fun S => K.FW K.extK 0 0 S) (K.FW_nonneg _ _ _) _)
  simp [KM.FW, K.energy_forestK]

end Bounds

end ComplexKnots
