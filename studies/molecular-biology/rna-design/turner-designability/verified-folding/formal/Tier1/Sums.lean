/-
Sums over derivation trees satisfy the recurrences `Rec`, and they are sums over secondary structures.

`sum_structures`: for an algebra homomorphism `h` from energies to a commutative semiring, the value `zW n` of the
recurrence is the sum of `h (energy S)` over all secondary structures `S` of the word with at most `B` unpaired sites in
every interior loop.  `total_exact` combines this with the correctness of the program.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Grammar
import Tier1.Spec
import FullTurner.Boltzmann
import Mathlib.Data.Finset.Preimage
import Mathlib.Data.Finset.Sigma
namespace Tier1
open Turner (Base SS site)
open FullTurner Finset

/-! ## Finite sets of derivation trees -/

/-- All derivation trees of kind `k` and size `s`. -/
noncomputable def trees (k : Kind) (s : Nat) : Finset (D k) :=
  (structures s).preimage D.toSS (Function.Injective.injOn fun a b h => D.toSS_inj a b h)

@[simp] theorem mem_trees {k : Kind} {s : Nat} {t : D k} : t ∈ trees k s ↔ t.size = s := by
  rw [trees, Finset.mem_preimage, mem_structures, D.size_toSS]

section Split
variable {α β γ δ R : Type} [CommSemiring R]

/-- A sum over a set that is the disjoint union of two images. -/
theorem sum_split2 {S : Finset γ} {A : Finset α} {C : Finset β} (F : γ → R) (f : α → γ) (g : β → γ)
    (hf : ∀ a ∈ A, ∀ a' ∈ A, f a = f a' → a = a') (hg : ∀ a ∈ C, ∀ a' ∈ C, g a = g a' → a = a')
    (hfg : ∀ a ∈ A, ∀ b ∈ C, f a ≠ g b) (h1 : ∀ a ∈ A, f a ∈ S) (h2 : ∀ b ∈ C, g b ∈ S)
    (h3 : ∀ t ∈ S, (∃ a ∈ A, f a = t) ∨ (∃ b ∈ C, g b = t)) :
    ∑ t ∈ S, F t = ∑ a ∈ A, F (f a) + ∑ b ∈ C, F (g b) := by
  classical
  have e : S = A.image f ∪ C.image g := by
    ext t
    simp only [mem_union, mem_image]
    constructor
    · exact h3 t
    · rintro (⟨a, ha, rfl⟩ | ⟨b, hb, rfl⟩)
      exacts [h1 a ha, h2 b hb]
  rw [e, Finset.sum_union, Finset.sum_image hf, Finset.sum_image hg]
  rw [Finset.disjoint_left]
  simp only [mem_image, not_exists, not_and]
  rintro _ ⟨a, ha, rfl⟩ b hb h
  exact hfg a ha b hb h.symm

end Split

/-! ## Weights of derivation trees -/

section Weights
variable {R : Type} [CommSemiring R] (A : Weights R) (B : Nat)

/-- Product of the loop weights along a derivation; `i` is the first site, for `V` the site of the closing pair. -/
def D.wt : {k : Kind} → Nat → D k → R
  | _, _, .eps => 1
  | _, i, .unp w => D.wt i w
  | _, i, .branch w v => D.wt i w * (A.ext (i + w.size) (i + w.size + v.size + 1) * D.wt (i + w.size) v)
  | _, i, .hairpin m => if A.pair i (i + m + 1) = true then A.hairpin i (i + m + 1) else 0
  | _, i, .interior a v b =>
      if A.pair i (i + (a + (v.size + 2) + b) + 1) = true ∧ a + b ≤ B then
        A.inter i (i + (a + (v.size + 2) + b) + 1) a b * D.wt (i + 1 + a) v else 0
  | _, i, .multi m x =>
      if A.pair i (i + (m.size + x.size) + 1) = true then
        A.mlClose i (i + (m.size + x.size) + 1) * (D.wt (i + 1) m * D.wt (i + 1 + m.size) x) else 0
  | _, i, .stem v u => A.mlBranch i (i + v.size + 1) * D.wt i v * A.mlUnp ^ u
  | _, i, .first u x => A.mlUnp ^ u * D.wt (i + u) x
  | _, i, .snoc m x => D.wt i m * D.wt (i + m.size) x

/-- Sum over all derivations of the pair `(i, j)`. -/
noncomputable def zV (i j : Nat) : R := if i < j then ∑ t ∈ trees .V (j - i - 1), t.wt A B i else 0
/-- Sum over all derivations of `M1` on `[i, e)`. -/
noncomputable def zM1 (i e : Nat) : R := ∑ t ∈ trees .M1 (e - i), t.wt A B i
/-- Sum over all derivations of `M` on `[i, e)`. -/
noncomputable def zM (i e : Nat) : R := ∑ t ∈ trees .M (e - i), t.wt A B i
/-- Sum over all derivations of `M` on `[i, e)` with one branch. -/
noncomputable def zM0 (i e : Nat) : R := ∑ u ∈ range (e - i), A.mlUnp ^ u * zM1 A B (i + u) e
/-- Sum over all derivations of the prefix of length `e`. -/
noncomputable def zW (e : Nat) : R := ∑ t ∈ trees .W e, t.wt A B 0

theorem D.size_M1 (x : D .M1) : 2 ≤ x.size := by cases x; simp only [D.size]; omega
theorem D.size_M : (m : D .M) → 2 ≤ m.size
  | .first u x => by have := x.size_M1; simp only [D.size]; omega
  | .snoc m x => by have := x.size_M1; simp only [D.size]; omega

variable {A B}

theorem zM1_zero (i e : Nat) (h : e ≤ i + 1) : zM1 A B i e = 0 := by
  refine Finset.sum_eq_zero fun t ht => ?_
  rw [mem_trees] at ht
  have := t.size_M1; omega

theorem zM_zero (i e : Nat) (h : e ≤ i) : zM A B i e = 0 := by
  refine Finset.sum_eq_zero fun t ht => ?_
  rw [mem_trees] at ht
  have := t.size_M; omega

theorem zM1_step (i e : Nat) (h : i < e) :
    zM1 A B i (e + 1) = A.mlBranch i e * zV A B i e + A.mlUnp * zM1 A B i e := by
  unfold zM1 zV
  rw [ite_eq_left h, Finset.mul_sum, Finset.mul_sum]
  rw [sum_split2 (A := trees .V (e - i - 1)) (C := trees .M1 (e - i)) (fun t => t.wt A B i) (fun v => D.stem v 0) D.bump]
  · congr 1
    · refine Finset.sum_congr rfl fun v hv => ?_
      rw [mem_trees] at hv
      simp only [D.wt, pow_zero, mul_one]
      rw [show i + v.size + 1 = e by omega]
    · refine Finset.sum_congr rfl fun t _ => ?_
      cases t with
      | stem v u => simp only [D.bump, D.wt, pow_succ]; ring
  · intro a _ a' _ h; exact (D.stem.inj h).1
  · intro a _ a' _ h
    cases a; cases a'
    simp only [D.bump, D.stem.injEq, Nat.add_right_cancel_iff] at h
    rw [h.1, h.2]
  · intro a _ b _ h
    cases b
    simp [D.bump] at h
  · intro v hv; rw [mem_trees] at hv ⊢; simp only [D.size]; omega
  · intro t ht
    cases t with
    | stem v u => rw [mem_trees] at ht ⊢; simp only [D.size, D.bump] at ht ⊢; omega
  · intro t ht
    rw [mem_trees] at ht
    cases t with
    | stem v u =>
      simp only [D.size] at ht
      cases u with
      | zero => exact Or.inl ⟨v, by rw [mem_trees]; omega, rfl⟩
      | succ u => exact Or.inr ⟨.stem v u, by rw [mem_trees]; simp only [D.size]; omega, rfl⟩

theorem zM0_step (i e : Nat) (h : i < e) : zM0 A B i e = zM1 A B i e + A.mlUnp * zM0 A B (i + 1) e := by
  unfold zM0
  obtain ⟨d, hd⟩ : ∃ d, e - i = d + 1 := ⟨e - i - 1, by omega⟩
  rw [hd, Finset.sum_range_succ', pow_zero, one_mul, Nat.add_zero, add_comm, show e - (i + 1) = d by omega, Finset.mul_sum]
  congr 1
  refine Finset.sum_congr rfl fun u _ => ?_
  rw [pow_succ, show i + (u + 1) = i + 1 + u by omega]; ring

/-- Products of sums over trees of two consecutive stretches. -/
private theorem sum_pair {k l : Kind} (f : D k → R) (g : D l → R) (s t : Nat) :
    (∑ a ∈ trees k s, f a) * ∑ b ∈ trees l t, g b = ∑ p ∈ trees k s ×ˢ trees l t, f p.1 * g p.2 := by
  rw [Finset.sum_mul_sum, Finset.sum_product]

theorem zM_step (i e : Nat) (_ : i < e) :
    zM A B i e = zM0 A B i e + ∑ k ∈ Ico (i + 1) e, zM A B i k * zM1 A B k e := by
  have e1 : zM0 A B i e = ∑ p ∈ (range (e - i)).sigma fun u => trees .M1 (e - (i + u)), (D.first p.1 p.2).wt A B i := by
    unfold zM0 zM1
    rw [Finset.sum_sigma]
    refine Finset.sum_congr rfl fun u _ => ?_
    rw [Finset.mul_sum]; rfl
  have e2 : ∑ k ∈ Ico (i + 1) e, zM A B i k * zM1 A B k e =
      ∑ p ∈ (Ico (i + 1) e).sigma fun k => trees .M (k - i) ×ˢ trees .M1 (e - k), (D.snoc p.2.1 p.2.2).wt A B i := by
    unfold zM zM1
    rw [Finset.sum_sigma]
    refine Finset.sum_congr rfl fun k hk => ?_
    rw [mem_Ico] at hk
    rw [sum_pair]
    refine Finset.sum_congr rfl fun p hp => ?_
    rw [mem_product, mem_trees] at hp
    simp only [D.wt]
    rw [hp.1, show i + (k - i) = k by omega]
  rw [e1, e2]
  unfold zM
  refine sum_split2 (fun t => t.wt A B i) (fun p : (_ : Nat) × D .M1 => D.first p.1 p.2)
    (fun p : (_ : Nat) × (D .M × D .M1) => D.snoc p.2.1 p.2.2) ?_ ?_ ?_ ?_ ?_ ?_
  · rintro ⟨u, x⟩ _ ⟨u', x'⟩ _ h
    obtain ⟨rfl, rfl⟩ := D.first.inj h; rfl
  · rintro ⟨k, m, x⟩ hk ⟨k', m', x'⟩ hk' h
    obtain ⟨rfl, rfl⟩ := D.snoc.inj h
    simp only [mem_sigma, mem_Ico, mem_product, mem_trees] at hk hk'
    obtain rfl : k = k' := by omega
    rfl
  · rintro _ _ _ _ h; cases h
  · rintro ⟨u, x⟩ h
    simp only [mem_sigma, mem_range, mem_trees] at h ⊢
    simp only [D.size]; omega
  · rintro ⟨k, m, x⟩ h
    simp only [mem_sigma, mem_Ico, mem_product, mem_trees] at h ⊢
    simp only [D.size]; omega
  · intro t ht
    rw [mem_trees] at ht
    cases t with
    | first u x =>
      have := x.size_M1
      simp only [D.size] at ht
      exact Or.inl ⟨⟨u, x⟩, by simp only [mem_sigma, mem_range, mem_trees]; omega, rfl⟩
    | snoc m x =>
      have := x.size_M1; have := m.size_M
      simp only [D.size] at ht
      exact Or.inr ⟨⟨i + m.size, m, x⟩, by simp only [mem_sigma, mem_Ico, mem_product, mem_trees]; omega, rfl⟩

theorem zW_step (e : Nat) : zW A B (e + 1) = zW A B e + ∑ i ∈ range e, zW A B i * (A.ext i e * zV A B i e) := by
  have e2 : ∑ i ∈ range e, zW A B i * (A.ext i e * zV A B i e) =
      ∑ p ∈ (range e).sigma fun i => trees .W i ×ˢ trees .V (e - i - 1), (D.branch p.2.1 p.2.2).wt A B 0 := by
    unfold zW zV
    rw [Finset.sum_sigma]
    refine Finset.sum_congr rfl fun i hi => ?_
    rw [mem_range] at hi
    rw [ite_eq_left hi, Finset.mul_sum, sum_pair]
    refine Finset.sum_congr rfl fun p hp => ?_
    rw [mem_product, mem_trees, mem_trees] at hp
    simp only [D.wt]
    rw [hp.1, hp.2, Nat.zero_add, show i + (e - i - 1) + 1 = e by omega]
  rw [e2]
  unfold zW
  refine sum_split2 (A := trees .W e) (fun t => t.wt A B 0) D.unp
    (fun p : (_ : Nat) × (D .W × D .V) => D.branch p.2.1 p.2.2) ?_ ?_ ?_ ?_ ?_ ?_
  · intro a _ a' _ h; exact D.unp.inj h
  · rintro ⟨k, m, x⟩ hk ⟨k', m', x'⟩ hk' h
    obtain ⟨rfl, rfl⟩ := D.branch.inj h
    simp only [mem_sigma, mem_range, mem_product, mem_trees] at hk hk'
    obtain rfl : k = k' := by omega
    rfl
  · rintro _ _ _ _ h; cases h
  · intro w hw; rw [mem_trees] at hw ⊢; simp only [D.size, hw]
  · rintro ⟨k, w, v⟩ h
    simp only [mem_sigma, mem_range, mem_product, mem_trees] at h ⊢
    simp only [D.size]; omega
  · intro t ht
    rw [mem_trees] at ht
    cases t with
    | eps => simp [D.size] at ht
    | unp w => simp only [D.size] at ht; exact Or.inl ⟨w, by rw [mem_trees]; omega, rfl⟩
    | branch w v =>
      simp only [D.size] at ht
      refine Or.inr ⟨⟨w.size, w, v⟩, ?_, rfl⟩
      rw [mem_sigma, mem_range, mem_product, mem_trees, mem_trees]
      exact ⟨by show w.size < e; omega, rfl, by show v.size = e - w.size - 1; omega⟩

theorem zW_zero : zW A B 0 = 1 := by
  have : trees .W 0 = {D.eps} := by
    ext t
    rw [mem_trees, mem_singleton]
    cases t <;> simp [D.size]
  unfold zW
  rw [this, Finset.sum_singleton]; rfl

theorem zV_zero (i j : Nat) (h : ¬ (i < j ∧ A.pair i j = true)) : zV A B i j = 0 := by
  unfold zV
  split
  · rename_i hij
    have hp : ¬ A.pair i j = true := fun hp => h ⟨hij, hp⟩
    refine Finset.sum_eq_zero fun t ht => ?_
    rw [mem_trees] at ht
    cases t with
    | hairpin m => simp only [D.size] at ht; simp only [D.wt]; rw [ite_eq_right]; rwa [show i + m + 1 = j by omega]
    | interior a v b =>
      simp only [D.size] at ht; simp only [D.wt]
      rw [ite_eq_right]; rw [show i + (a + (v.size + 2) + b) + 1 = j by omega]; exact fun h' => hp h'.1
    | multi m x =>
      simp only [D.size] at ht; simp only [D.wt]
      rw [ite_eq_right]; rwa [show i + (m.size + x.size) + 1 = j by omega]
  · rfl

/-- Content of a pair: the trees that are not hairpin loops. -/
private def inner : ((_ : Nat) × (_ : Nat) × D .V) ⊕ ((_ : Nat) × (D .M × D .M1)) → D .V
  | .inl p => .interior p.2.1 p.2.2 (p.1 - p.2.1)
  | .inr p => .multi p.2.1 p.2.2

theorem zV_pair (i j : Nat) (hij : i < j) (hp : A.pair i j = true) : zV A B i j = A.hairpin i j +
    ∑ s ∈ range (min (B + 1) (j - i - 2)), ∑ a ∈ range (s + 1),
      A.inter i j a (s - a) * zV A B (i + 1 + a) (j - 1 - (s - a)) +
    A.mlClose i j * ∑ k ∈ Ico (i + 1 + 1) j, zM A B (i + 1) k * zM1 A B k j := by
  classical
  -- the three parts as sums over trees
  have e1 : ∑ s ∈ range (min (B + 1) (j - i - 2)), ∑ a ∈ range (s + 1),
      A.inter i j a (s - a) * zV A B (i + 1 + a) (j - 1 - (s - a)) =
      ∑ p ∈ (range (j - i - 2)).sigma fun s => (range (s + 1)).sigma fun _ => trees .V (j - i - 1 - (s + 2)),
        (D.interior p.2.1 p.2.2 (p.1 - p.2.1)).wt A B i := by
    rw [Finset.sum_sigma]
    have hsub : range (min (B + 1) (j - i - 2)) ⊆ range (j - i - 2) := by
      intro s; simp only [mem_range]; omega
    rw [← Finset.sum_subset hsub]
    · refine Finset.sum_congr rfl fun s hs => ?_
      rw [mem_range] at hs
      rw [Finset.sum_sigma]
      refine Finset.sum_congr rfl fun a ha => ?_
      rw [mem_range] at ha
      unfold zV
      rw [ite_eq_left (by omega), show j - 1 - (s - a) - (i + 1 + a) - 1 = j - i - 1 - (s + 2) by omega, Finset.mul_sum]
      refine Finset.sum_congr rfl fun v hv => ?_
      rw [mem_trees] at hv
      simp only [D.wt]
      rw [show i + (a + (v.size + 2) + (s - a)) + 1 = j by omega, ite_eq_left ⟨hp, by omega⟩]
    · intro s hs hs'
      rw [mem_range] at hs hs'
      refine Finset.sum_eq_zero ?_
      rintro ⟨a, v⟩ ha
      simp only [mem_sigma, mem_range] at ha
      simp only [D.wt]
      rw [ite_eq_right]; rintro ⟨_, h⟩; omega
  have e2 : A.mlClose i j * ∑ k ∈ Ico (i + 1 + 1) j, zM A B (i + 1) k * zM1 A B k j =
      ∑ p ∈ (Ico (i + 1 + 1) j).sigma fun k => trees .M (k - (i + 1)) ×ˢ trees .M1 (j - k),
        (D.multi p.2.1 p.2.2).wt A B i := by
    rw [Finset.sum_sigma, Finset.mul_sum]
    refine Finset.sum_congr rfl fun k hk => ?_
    rw [mem_Ico] at hk
    unfold zM zM1
    rw [sum_pair, Finset.mul_sum]
    refine Finset.sum_congr rfl fun p h => ?_
    rw [mem_product, mem_trees, mem_trees] at h
    simp only [D.wt]
    rw [h.1, h.2, show i + (k - (i + 1) + (j - k)) + 1 = j by omega, ite_eq_left hp, show i + 1 + (k - (i + 1)) = k by omega]
  rw [e1, e2, add_assoc]
  have e3 : A.hairpin i j = ∑ t ∈ ({D.hairpin (j - i - 1)} : Finset (D .V)), t.wt A B i := by
    rw [Finset.sum_singleton]; simp only [D.wt]
    rw [show i + (j - i - 1) + 1 = j by omega, ite_eq_left hp]
  rw [e3]
  have e4 := Finset.sum_disjSum
    ((range (j - i - 2)).sigma fun s => (range (s + 1)).sigma fun _ => trees .V (j - i - 1 - (s + 2)))
    ((Ico (i + 1 + 1) j).sigma fun k => trees .M (k - (i + 1)) ×ˢ trees .M1 (j - k)) (fun q => (inner q).wt A B i)
  simp only [inner] at e4
  rw [← e4]
  unfold zV
  rw [ite_eq_left hij]
  refine sum_split2 (fun t => t.wt A B i) id inner ?_ ?_ ?_ ?_ ?_ ?_
  · intro a _ a' _ h; exact h
  · rintro (⟨s, a, v⟩ | ⟨k, m, x⟩) h (⟨s', a', v'⟩ | ⟨k', m', x'⟩) h' e
    · simp only [inl_mem_disjSum, mem_sigma, mem_range, mem_trees] at h h'
      simp only [inner, D.interior.injEq] at e
      obtain ⟨rfl, rfl, e⟩ := e
      obtain rfl : s = s' := by omega
      rfl
    · simp [inner] at e
    · simp [inner] at e
    · simp only [inr_mem_disjSum, mem_sigma, mem_Ico, mem_product, mem_trees] at h h'
      simp only [inner, D.multi.injEq] at e
      obtain ⟨rfl, rfl⟩ := e
      obtain rfl : k = k' := by omega
      rfl
  · rintro a ha (⟨s, a, v⟩ | ⟨k, m, x⟩) _ <;> rw [mem_singleton] at ha <;> subst ha <;> simp [inner]
  · intro a ha; rw [mem_singleton] at ha; subst ha; rw [id, mem_trees]; rfl
  · rintro (⟨s, a, v⟩ | ⟨k, m, x⟩) h
    · simp only [inl_mem_disjSum, mem_sigma, mem_range, mem_trees] at h
      rw [mem_trees]; simp only [inner, D.size]; omega
    · simp only [inr_mem_disjSum, mem_sigma, mem_Ico, mem_product, mem_trees] at h
      rw [mem_trees]; simp only [inner, D.size]; omega
  · intro t ht
    rw [mem_trees] at ht
    cases t with
    | hairpin m => exact Or.inl ⟨_, mem_singleton_self _, by simp only [D.size] at ht; rw [← ht]; rfl⟩
    | interior a v b =>
      simp only [D.size] at ht
      refine Or.inr ⟨.inl ⟨a + b, a, v⟩, ?_, ?_⟩
      · simp only [inl_mem_disjSum, mem_sigma, mem_range, mem_trees]; omega
      · simp only [inner, D.interior.injEq, true_and]; omega
    | multi m x =>
      have := x.size_M1; have := m.size_M
      simp only [D.size] at ht
      refine Or.inr ⟨.inr ⟨i + 1 + m.size, m, x⟩, ?_, rfl⟩
      simp only [inr_mem_disjSum, mem_sigma, mem_Ico, mem_product, mem_trees]; omega

variable (A B) in
/-- **The sums over derivation trees satisfy the recurrences.** -/
theorem rec_trees : Rec A B (zV A B) (zM1 A B) (zM0 A B) (zM A B) (zW A B) where
  V_pair := zV_pair
  V_zero := zV_zero
  M1_step := zM1_step
  M1_zero := zM1_zero
  M0_step := zM0_step
  M0_zero i e h := by simp [zM0, Nat.sub_eq_zero_of_le h]
  M_step := zM_step
  M_zero := zM_zero
  W_zero := zW_zero
  W_step := zW_step

end Weights

/-! ## Structures with a bound on interior loops -/

/-- Every interior loop has at most `B` unpaired sites. -/
def loopsLe (B : Nat) : SS → Bool
  | .nil => true
  | .dot r => loopsLe B r
  | .arc x r =>
    (match x.tops 0 with
      | [(_, y)] => decide (x.size ≤ y.size + 2 + B)
      | _ => true) && loopsLe B x && loopsLe B r

theorem loopsLe_append (B : Nat) (S T : SS) : loopsLe B (S.append T) = (loopsLe B S && loopsLe B T) := by
  induction S with
  | nil => simp [SS.append, loopsLe]
  | dot r ih => simp [SS.append, loopsLe, ih]
  | arc x r _ ih => simp [SS.append, loopsLe, ih, Bool.and_assoc]

@[simp] theorem loopsLe_dots (B : Nat) : ∀ m, loopsLe B (dots m) = true
  | 0 => rfl
  | m + 1 => by simp [dots, loopsLe, loopsLe_dots B m]

theorem tops_size (S : SS) : ∀ i, ((S.tops i).map fun p => p.2.size + 2).sum ≤ S.size := by
  induction S with
  | nil => intro i; simp [SS.tops]
  | dot r ih => intro i; have := ih (i + 1); simp only [SS.tops, SS.size]; omega
  | arc x r _ ih => intro i; have := ih (i + x.size + 2); simp only [SS.tops, SS.size, List.map_cons, List.sum_cons]; omega

/-- A large bound is no restriction. -/
theorem loopsLe_of_size {B : Nat} (S : SS) (h : S.size ≤ B) : loopsLe B S = true := by
  induction S with
  | nil => rfl
  | dot r ih => exact ih (by simp only [SS.size] at h; omega)
  | arc x r ihx ihr =>
    simp only [SS.size] at h
    simp only [loopsLe, ihx (by omega), ihr (by omega), Bool.and_true]
    split
    · exact decide_eq_true (by omega)
    · rfl

/-! ## From weights to energies -/

section Hom
variable {R : Type} [CommSemiring R]

/-- `h` turns sums of energies into products. -/
structure Hom (h : Int → R) : Prop where
  zero : h 0 = 1
  add : ∀ a b, h (a + b) = h a * h b

theorem Hom.nsmul {h : Int → R} (hh : Hom h) (a : Int) : ∀ u : Nat, h (a * u) = h a ^ u
  | 0 => by simp [hh.zero]
  | u + 1 => by rw [pow_succ, ← hh.nsmul a u, ← hh.add]; congr 1; push_cast; ring

/-- The weights `A` are the images of the loop energies `L`. -/
structure FromLoops (h : Int → R) (L : Loops) (A : Weights R) : Prop where
  pair : ∀ i j, A.pair i j = L.pair i j
  hairpin : ∀ i j, A.hairpin i j = h (L.hairpin i j)
  inter : ∀ i j a b, a + b + 2 < j - i → A.inter i j a b = h (L.interior i j (i + 1 + a) (j - 1 - b))
  mlClose : ∀ i j, A.mlClose i j = h (L.mlClose i j)
  mlBranch : ∀ i j, A.mlBranch i j = h (L.mlBranch i j)
  mlUnp : A.mlUnp = h L.mlUnp
  ext : ∀ i j, A.ext i j = h (L.ext i j)

variable (L : Loops) (B : Nat)

/-- All pairs are allowed, the closing pair of `V` included, and interior loops have at most `B` unpaired sites. -/
def D.good : {k : Kind} → Nat → D k → Bool
  | _, _, .eps => true
  | _, i, .unp w => D.good i w
  | _, i, .branch w v => D.good i w && D.good (i + w.size) v
  | _, i, .hairpin m => L.pair i (i + m + 1)
  | _, i, .interior a v b => L.pair i (i + (a + (v.size + 2) + b) + 1) && decide (a + b ≤ B) && D.good (i + 1 + a) v
  | _, i, .multi m x => L.pair i (i + (m.size + x.size) + 1) && (D.good (i + 1) m && D.good (i + 1 + m.size) x)
  | _, i, .stem v _ => D.good i v
  | _, i, .first u x => D.good (i + u) x
  | _, i, .snoc m x => D.good i m && D.good (i + m.size) x

variable {L B}

theorem wt_eq {h : Int → R} (hh : Hom h) {A : Weights R} (hA : FromLoops h L A) {k : Kind} (t : D k) : ∀ i,
    t.wt A B i = if t.good L B i = true then h (t.cost L i) else 0 := by
  have mulIte : ∀ (p q : Bool) (x y : R), (if p = true then x else 0) * (if q = true then y else 0) =
      if (p && q) = true then x * y else 0 := by
    intro p q x y; cases p <;> cases q <;> simp
  induction t with
  | eps => intro i; simp [D.wt, D.good, D.cost, hh.zero]
  | unp w ih => intro i; exact ih i
  | branch w v ihw ihv =>
    intro i
    simp only [D.wt, D.good, D.cost, ihw, ihv, hA.ext, hh.add, mul_ite, mul_zero, ← mulIte]
  | hairpin m => intro i; rw [D.wt, hA.pair, hA.hairpin]; rfl
  | interior a v b ih =>
    intro i
    simp only [D.wt, D.good, D.cost, ih, hA.pair]
    rw [hA.inter _ _ _ _ (by omega), show i + (a + (v.size + 2) + b) + 1 - 1 - b = i + 1 + a + v.size + 1 by omega]
    by_cases h1 : L.pair i (i + (a + (v.size + 2) + b) + 1) = true <;> by_cases hB : a + b ≤ B <;>
      by_cases h2 : v.good L B (i + 1 + a) = true <;> simp [h1, hB, h2, hh.add]
  | multi m x ihm ihx =>
    intro i
    simp only [D.wt, D.good, D.cost, ihm, ihx, hA.pair, hA.mlClose, mulIte, hh.add]
    by_cases h1 : L.pair i (i + (m.size + x.size) + 1) = true <;> simp [h1]
  | stem v u ih =>
    intro i
    simp only [D.wt, D.good, D.cost, ih, hA.mlBranch, hA.mlUnp, hh.add, hh.nsmul]
    split <;> simp
  | first u x ih =>
    intro i
    simp only [D.wt, D.good, D.cost, ih, hA.mlUnp, hh.add, hh.nsmul]
    split <;> simp
  | snoc m x ihm ihx => intro i; simp only [D.wt, D.good, D.cost, ihm, ihx, mulIte, hh.add]

/-- The meaning of `good` for each nonterminal. -/
def D.GoodSpec (L : Loops) (B : Nat) : {k : Kind} → D k → Prop
  | .W, t => ∀ i, t.good L B i = (t.valid L i && loopsLe B t.toSS)
  | .V, t => ∀ i, t.good L B i = (L.pair i (i + t.size + 1) && t.valid L i && loopsLe B (.arc t.toSS .nil))
  | .M1, t => ∀ i, t.good L B i = (t.valid L i && loopsLe B t.toSS)
  | .M, t => ∀ i, t.good L B i = (t.valid L i && loopsLe B t.toSS)

theorem loopsLe_arc (x r : SS) : loopsLe B (.arc x r) = (loopsLe B (.arc x .nil) && loopsLe B r) := by
  simp [loopsLe]

theorem D.goodSpec {k : Kind} (t : D k) : t.GoodSpec L B := by
  induction t with
  | eps => intro i; simp [D.good, D.valid, D.toSS, loopsLe]
  | unp w ih => intro i; simp [D.good, D.valid, D.toSS, loopsLe_append, loopsLe, ih i]
  | branch w v ihw ihv =>
    intro i
    simp only [D.good, D.valid, D.toSS, loopsLe_append, ihw i, ihv (i + w.size)]
    ac_rfl
  | hairpin m =>
    intro i
    simp [D.good, D.valid, D.toSS, D.size, loopsLe]
  | interior a v b ih =>
    intro i
    have e : loopsLe B (.arc (D.interior a v b).toSS .nil) = (decide (a + b ≤ B) && loopsLe B (.arc v.toSS .nil)) := by
      have ht : (D.interior a v b).toSS.tops 0 = [(0 + a, v.toSS)] := by simp [D.toSS, tops_append, SS.tops]
      rw [loopsLe, ht]
      simp only [D.size_toSS, D.size]
      simp only [D.toSS, loopsLe_append, loopsLe_dots, Bool.true_and]
      rw [loopsLe_arc v.toSS (dots b), loopsLe_dots, Bool.and_true]
      simp only [loopsLe, Bool.and_true]
      congr 1
      exact decide_eq_decide.2 (by omega)
    rw [e]
    simp only [D.good, D.valid, D.size, ih (i + 1 + a)]
    ac_rfl
  | multi m x ihm ihx =>
    intro i
    have e : loopsLe B (.arc (D.multi m x).toSS .nil) = (loopsLe B m.toSS && loopsLe B x.toSS) := by
      have h2 := D.tops_multi m x 0
      rw [loopsLe]
      match ht : (D.multi m x).toSS.tops 0 with
      | [] => rw [ht] at h2; simp at h2
      | [_] => rw [ht] at h2; simp at h2
      | _ :: _ :: _ => simp [D.toSS, loopsLe_append, loopsLe]
    rw [e]
    simp only [D.good, D.valid, D.size, ihm (i + 1), ihx (i + 1 + m.size)]
    ac_rfl
  | stem v u ih =>
    intro i
    simp only [D.good, D.valid, D.toSS, ih i]
    rw [loopsLe_arc v.toSS (dots u), loopsLe_dots, Bool.and_true]
  | first u x ih => intro i; simp [D.good, D.valid, D.toSS, loopsLe_append, ih (i + u)]
  | snoc m x ihm ihx =>
    intro i
    simp only [D.good, D.valid, D.toSS, loopsLe_append, ihm i, ihx (i + m.size)]
    ac_rfl

/-- The structures of the word whose interior loops have at most `B` unpaired sites. -/
def ensembleB (L : Loops) (n B : Nat) : Finset SS := (L.ensemble n).filter fun S => loopsLe B S = true

@[simp] theorem mem_ensembleB {n : Nat} {S : SS} : S ∈ ensembleB L n B ↔ L.Compat n S ∧ loopsLe B S = true := by
  simp [ensembleB]

theorem ensembleB_eq {n : Nat} (h : n ≤ B) : ensembleB L n B = L.ensemble n := by
  refine Finset.filter_true_of_mem fun S hS => loopsLe_of_size S ?_
  rw [Loops.mem_ensemble] at hS
  rw [hS.1]; exact h

/-- **The value of the recurrence is the sum over all secondary structures.** -/
theorem sum_structures {h : Int → R} (hh : Hom h) {A : Weights R} (hA : FromLoops h L A) (n : Nat) :
    zW A B n = ∑ S ∈ ensembleB L n B, h (L.energy S) := by
  unfold zW ensembleB Loops.ensemble
  rw [Finset.filter_filter, Finset.sum_filter]
  refine Finset.sum_bij' (fun t _ => t.toSS) (fun S _ => D.parseW S) ?_ ?_ ?_ ?_ ?_
  · intro t ht; rw [mem_trees] at ht; rw [mem_structures, D.size_toSS, ht]
  · intro S hS; rw [mem_structures] at hS; rw [mem_trees, ← D.size_toSS, D.toSS_parseW, hS]
  · intro t _; exact derivW.left_inv t
  · intro S _; exact D.toSS_parseW S
  · intro t ht
    rw [mem_trees] at ht
    rw [wt_eq hh hA, t.goodSpec 0, D.cost_W, D.valid_W]
    simp only [Loops.Compat, D.size_toSS, ht, true_and, Bool.and_eq_true]

/-- **Exactness of the program.**  If the operations and weights of the program represent a semiring and the images of
the loop energies, the program returns a representation of the sum of `h (energy S)` over all structures `S`. -/
theorem total_exact {P : Type} {O : Ops P} {ρ : P → R → Prop} (hO : Repr O ρ) {h : Int → R} (hh : Hom h) {A : Weights P}
    {A' : Weights R} (hA : WRepr ρ A A') (hL : FromLoops h L A') (n : Nat) :
    ρ (total O A n B).val (∑ S ∈ ensembleB L n B, h (L.energy S)) := by
  rw [← sum_structures hh hL]
  exact total_rel hO hA (rec_trees A' B)

end Hom
end Tier1
