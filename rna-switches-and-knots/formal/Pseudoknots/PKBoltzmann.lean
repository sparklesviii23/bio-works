/-
Partition function and equilibrium probabilities with H-type pseudoknots at 37 °C, and the soundness of integer certificates.

* `KLoops.ensemblePK`: the finite set of all structures of a word, noncrossing or with H-type pseudoknots (`mem_ensemblePK`).
* `partition_le_pk`: McCaskill tables that also satisfy the inequalities for pseudoknots bound the partition function from above.
* `pkProb_of_check`: a finite integer certificate proves `P(T | w) ≥ p / q` in the ensemble with pseudoknots.
Author: Pomirleanu Vlad-Andrei
-/
import Pseudoknots.PKZukerSound
import FullTurner.McCaskillCheck
namespace Pseudoknots
open Turner (Base SS site allFrom allFrom_spec)
open FullTurner

/-! ## All structures of a word -/

/-- All structures with `s` sites whose first site is `i`. -/
def listPK (K : KLoops) (i : Nat) : Nat → List PS
  | 0 => [.nil]
  | s + 1 => (listPK K (i + 1) s).map .dot ++
      ((sitesFrom s (i + 1)).flatMap (fun k => if _h : i < k ∧ K.pair i k = true then
        ((listSS (k - (i + 1))).filter fun x => K.ok (i + 1) x).flatMap fun x => (listPK K (k + 1) (i + s - k)).map (.arc x) else []) ++
      (knotsAt K (i + (s + 1)) i).flatMap (fun k => if h : 1 ≤ k.size ∧ k.size ≤ s + 1 then (listPK K (i + k.size) (s + 1 - k.size)).map (.knot k) else []))
termination_by s => s
decreasing_by all_goals omega

/-- Every structure is in the list. -/
theorem mem_listPK {K : KLoops} (S : PS) : ∀ i, K.okPK i S = true → S ∈ listPK K i S.size := by
  induction S with
  | nil => intro i _; simp [PS.size, listPK]
  | dot r ih =>
    intro i h
    simp only [PS.size]
    rw [listPK]
    exact List.mem_append_left _ (List.mem_map.2 ⟨r, ih (i + 1) h, rfl⟩)
  | arc x r ih =>
    intro i h
    simp only [KLoops.okPK, Bool.and_eq_true] at h
    simp only [PS.size, show x.size + r.size + 2 = (x.size + r.size + 1) + 1 by omega]
    rw [listPK]
    refine List.mem_append_right _ (List.mem_append_left _ (List.mem_flatMap.2 ⟨i + x.size + 1, mem_sitesFrom (by omega) (by omega), ?_⟩))
    rw [dite_eq_ite, ite_eq_left ⟨by omega, h.1.1⟩]
    refine List.mem_flatMap.2 ⟨x, List.mem_filter.2 ⟨(mem_listSS x _).2 (by omega), h.1.2⟩, List.mem_map.2 ⟨r, ?_, rfl⟩⟩
    have := ih (i + x.size + 2) h.2
    rwa [show i + x.size + 1 + 1 = i + x.size + 2 by omega, show i + (x.size + r.size + 1) - (i + x.size + 1) = r.size by omega]
  | knot k r ih =>
    intro i h
    simp only [KLoops.okPK, Bool.and_eq_true] at h
    have hp := knot_pos h.1
    obtain ⟨s, hs⟩ : ∃ s, k.size + r.size = s + 1 := ⟨k.size + r.size - 1, by omega⟩
    simp only [PS.size, hs]
    rw [listPK]
    refine List.mem_append_right _ (List.mem_append_right _ (List.mem_flatMap.2 ⟨k, mem_knotsAt h.1 (by omega), ?_⟩))
    rw [dite_eq_ite, ite_eq_left ⟨by omega, by omega⟩]
    refine List.mem_map.2 ⟨r, ?_, rfl⟩
    have := ih (i + k.size) h.2
    rwa [show s + 1 - k.size = r.size by omega]

namespace KLoops
variable (K : KLoops) (n : Nat)

/-- The finite set of all structures of the word. -/
def ensemblePK : Finset PS := (listPK K 0 n).toFinset.filter fun S => K.CompatPK n S

@[simp] theorem mem_ensemblePK {S : PS} : S ∈ K.ensemblePK n ↔ K.CompatPK n S := by
  simp only [ensemblePK, Finset.mem_filter, List.mem_toFinset, and_iff_right_iff_imp]
  intro h
  have := mem_listPK S 0 h.2
  rwa [h.1] at this

/-- Partition function over all noncrossing structures and all structures with H-type pseudoknots. -/
noncomputable def partitionPK : ℝ := ∑ S ∈ K.ensemblePK n, Real.exp (-(K.energyPK S : ℝ) / RT)

/-- Equilibrium probability of `T`. -/
noncomputable def probPK (T : PS) : ℝ := Real.exp (-(K.energyPK T : ℝ) / RT) / K.partitionPK n

variable {K n}

theorem partitionPK_pos {T : PS} (hT : K.CompatPK n T) : 0 < K.partitionPK n :=
  Finset.sum_pos (fun _ _ => Real.exp_pos _) ⟨T, (K.mem_ensemblePK n).2 hT⟩

/-- The probabilities of all structures sum to 1. -/
theorem sum_probPK {T : PS} (hT : K.CompatPK n T) : ∑ S ∈ K.ensemblePK n, K.probPK n S = 1 := by
  unfold probPK
  rw [← Finset.sum_div]
  exact div_self (partitionPK_pos hT).ne'

/-- The ensemble with pseudoknots contains all secondary structures, so a probability can only become smaller. -/
theorem partition_le_partitionPK : K.partition n ≤ K.partitionPK n := by
  unfold partitionPK Loops.partition
  have hi : Function.Injective PS.ofSS := fun _ _ h => PS.ofSS_injective h
  have e : ∑ S ∈ K.ensemble n, Real.exp (-(K.energy S : ℝ) / RT) = ∑ S ∈ (K.ensemble n).image PS.ofSS, Real.exp (-(K.energyPK S : ℝ) / RT) := by
    rw [Finset.sum_image hi.injOn]
    exact Finset.sum_congr rfl fun S _ => by rw [energy_ofSS]
  rw [e]
  refine Finset.sum_le_sum_of_subset_of_nonneg (fun S hS => ?_) fun _ _ _ => (Real.exp_pos _).le
  obtain ⟨T, hT, rfl⟩ := Finset.mem_image.1 hS
  exact (K.mem_ensemblePK n).2 (K.compat_ofSS.2 ((Loops.mem_ensemble _ _).1 hT))

end KLoops

/-! ## Upper bound for the partition function -/

theorem sum_flatMap' {α β : Type} (f : α → List β) (g : β → ℝ) : ∀ l : List α, ((l.flatMap f).map g).sum = (l.map fun a => ((f a).map g).sum).sum
  | [] => rfl
  | a :: l => by rw [List.flatMap_cons, List.map_append, List.sum_append, sum_flatMap' f g l]; rfl

theorem sum_sitesFrom (f : Nat → ℝ) : ∀ c s, ((sitesFrom c s).map f).sum = sumR f c s
  | 0, _ => rfl
  | c + 1, s => by simp only [sitesFrom, List.map_cons, List.sum_cons, sumR, sum_sitesFrom f c (s + 1)]

theorem sum_mul_left (c : ℝ) {α : Type} (f : α → ℝ) : ∀ l : List α, (l.map fun a => c * f a).sum = c * (l.map f).sum
  | [] => by simp
  | a :: l => by simp only [List.map_cons, List.sum_cons, sum_mul_left c f l, mul_add]

theorem sum_nonneg' {α : Type} {f : α → ℝ} (h : ∀ a, 0 ≤ f a) : ∀ l : List α, 0 ≤ (l.map f).sum
  | [] => by simp
  | a :: l => by simp only [List.map_cons, List.sum_cons]; exact add_nonneg (h a) (sum_nonneg' h l)

theorem sum_toFinset_le {f : PS → ℝ} (h : ∀ S, 0 ≤ f S) : ∀ l : List PS, ∑ S ∈ l.toFinset, f S ≤ (l.map f).sum
  | [] => by simp
  | a :: l => by
    have ih := sum_toFinset_le h l
    rw [List.toFinset_cons, List.map_cons, List.sum_cons]
    by_cases ha : a ∈ l.toFinset
    · rw [Finset.insert_eq_of_mem ha]; have := h a; linarith
    · rw [Finset.sum_insert ha]; linarith

/-- The inequality of the exterior table `W` with pseudoknots. -/
def KnotUpper (K : KLoops) (n : Nat) (V : Nat → Nat → ℝ) (W : Nat → ℝ) : Prop := ∀ i, i < n → W (i + 1) +
  sumR (fun k => if K.pair i k = true then boltz (K.ext i k) * V i k * W (k + 1) else 0) (n - (i + 1)) (i + 1) +
  ((knotsAt K n i).map fun k => boltz (K.knotE i k) * W (i + k.size)).sum ≤ W i

section
variable {K : KLoops} {n : Nat} {V : Nat → Nat → ℝ} {R : Nat → Nat → Nat → ℝ} {W : Nat → ℝ}

theorem listPK_le (h : Upper K.toLoops n V R W) (hk : KnotUpper K n V W) (hW : ∀ i, 0 ≤ W i) : ∀ s i, i + s = n →
    ((listPK K i s).map fun S => boltz (K.forestPK i S)).sum ≤ W i := by
  intro s
  induction s using Nat.strong_induction_on with
  | _ s ih =>
    intro i he
    cases s with
    | zero =>
      obtain rfl : i = n := by omega
      simp only [listPK, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, KLoops.forestPK, boltz_zero, add_zero]
      exact h.outer.stop
    | succ s =>
      rw [listPK, List.map_append, List.map_append, List.sum_append, List.sum_append, List.map_map, ← add_assoc]
      refine le_trans (add_le_add (add_le_add ?_ ?_) ?_) (hk i (by omega))
      · exact ih s (by omega) (i + 1) (by omega)
      · rw [sum_flatMap', sum_sitesFrom, show n - (i + 1) = s by omega]
        refine sumR_le fun k h1 h2 => ?_
        by_cases hp : K.pair i k = true
        · rw [dite_eq_ite, ite_eq_left ⟨by omega, hp⟩, ite_eq_left hp, sum_flatMap']
          have hsz : ∀ x ∈ (listSS (k - (i + 1))).filter fun x => K.ok (i + 1) x, x.size = k - (i + 1) := fun x hx =>
            (mem_listSS x _).1 (List.mem_filter.1 hx).1
          have e1 : (((listSS (k - (i + 1))).filter fun x => K.ok (i + 1) x).map fun x =>
              (((listPK K (k + 1) (i + s - k)).map (.arc x)).map fun S => boltz (K.forestPK i S)).sum) =
              ((listSS (k - (i + 1))).filter fun x => K.ok (i + 1) x).map fun x =>
                (boltz (K.ext i k) * ((listPK K (k + 1) (i + s - k)).map fun S => boltz (K.forestPK (k + 1) S)).sum) * boltz (K.arcE i x) := by
            refine List.map_congr_left fun x hx => ?_
            have := hsz x hx
            rw [List.map_map, mul_right_comm, ← sum_mul_left]
            congr 1
            refine List.map_congr_left fun r _ => ?_
            simp only [Function.comp, KLoops.forestPK]
            rw [show i + x.size + 1 = k by omega, show i + x.size + 2 = k + 1 by omega, boltz_add, boltz_add]
          rw [e1, sum_mul_left]
          have e2 : (((listSS (k - (i + 1))).filter fun x => K.ok (i + 1) x).map fun x => boltz (K.arcE i x)).sum = K.arcZ i (k - (i + 1)) := by
            have : ∀ l : List SS, ((l.filter fun x => K.ok (i + 1) x).map fun x => boltz (K.arcE i x)).sum = (l.map (K.arcW i)).sum := by
              intro l
              induction l with
              | nil => rfl
              | cons x l ih =>
                rw [List.map_cons, List.sum_cons, ← ih, Loops.arcW]
                by_cases hx : K.ok (i + 1) x = true
                · rw [List.filter_cons_of_pos hx, List.map_cons, List.sum_cons, ite_eq_left hx]
                · rw [List.filter_cons_of_neg hx, ite_eq_right hx, zero_add]
            exact this _
          rw [e2]
          have e3 : i + (k - (i + 1)) + 1 = k := by omega
          have b1 := arcZ_le h (k - (i + 1)) i (by omega) (by rw [e3]; exact hp)
          rw [e3] at b1
          have b2 := ih (i + s - k) (by omega) (k + 1) (by omega)
          have z1 : 0 ≤ K.arcZ i (k - (i + 1)) := Loops.arcZ_nonneg _ _
          calc boltz (K.ext i k) * ((listPK K (k + 1) (i + s - k)).map fun S => boltz (K.forestPK (k + 1) S)).sum * K.arcZ i (k - (i + 1))
              ≤ boltz (K.ext i k) * W (k + 1) * K.arcZ i (k - (i + 1)) := mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left b2 (boltz_nonneg _)) z1
            _ ≤ boltz (K.ext i k) * W (k + 1) * V i k := mul_le_mul_of_nonneg_left b1 (mul_nonneg (boltz_nonneg _) (hW _))
            _ = boltz (K.ext i k) * V i k * W (k + 1) := by ring
        · rw [dite_eq_ite, ite_eq_right fun h => hp h.2, ite_eq_right hp]; simp
      · rw [sum_flatMap', show i + (s + 1) = n by omega]
        refine List.sum_le_sum fun k _ => ?_
        by_cases hs : 1 ≤ k.size ∧ k.size ≤ s + 1
        · rw [dite_eq_ite, ite_eq_left hs, List.map_map]
          have e : ((listPK K (i + k.size) (s + 1 - k.size)).map ((fun S => boltz (K.forestPK i S)) ∘ PS.knot k)).sum =
              boltz (K.knotE i k) * ((listPK K (i + k.size) (s + 1 - k.size)).map fun S => boltz (K.forestPK (i + k.size) S)).sum := by
            rw [← sum_mul_left]
            congr 1
            refine List.map_congr_left fun r _ => ?_
            simp only [Function.comp, KLoops.forestPK, boltz_add]
          rw [e]
          exact mul_le_mul_of_nonneg_left (ih (s + 1 - k.size) (by omega) (i + k.size) (by omega)) (boltz_nonneg _)
        · rw [dite_eq_ite, ite_eq_right hs]
          simp only [List.map_nil, List.sum_nil]
          exact mul_nonneg (boltz_nonneg _) (hW _)

/-- **Soundness for the partition function with pseudoknots**: `Z ≤ W 0`. -/
theorem partition_le_pk (h : Upper K.toLoops n V R W) (hk : KnotUpper K n V W) (hW : ∀ i, 0 ≤ W i) : K.partitionPK n ≤ W 0 := by
  refine le_trans ?_ (listPK_le h hk hW n 0 (by omega))
  refine le_trans (Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _) fun _ _ _ => (Real.exp_pos _).le) ?_
  exact sum_toFinset_le (f := fun S => boltz (K.forestPK 0 S)) (fun _ => boltz_nonneg _) _
end

/-! ## Integer certificates -/

/-- Weights of all pseudoknots with first site `i`, in units of `1 / unit²`. -/
def knotSum (K : KLoops) (c : NCert) (i : Nat) : List Knot → Nat
  | [] => 0
  | k :: l => wUB (K.knotE i k) * c.W (i + k.size) + knotSum K c i l

/-- McCaskill inequalities for upper bounds, with the pseudoknots in the exterior loop. -/
def pkUpperCheck (K : KLoops) (n : Nat) (c : NCert) : Bool :=
  upperCheck K.toLoops n c && allFrom (fun i =>
    Nat.ble (rowSum wUB K.toLoops c.V K.extCtx (fun _ i => c.W i) n 0 i + knotSum K c i (knotsAt K n i) * unit) (c.W i * (unit * unit))) n 0

section
variable {K : KLoops} {n : Nat} {c : NCert}

theorem knotSum_le (i : Nat) : ∀ l : List Knot, (l.map fun k => boltz (K.knotE i k) * real (c.W (i + k.size))).sum ≤ (knotSum K c i l : ℝ) / (unit * unit)
  | [] => by simp [knotSum]
  | k :: l => by
    have hu := unit_pos
    simp only [List.map_cons, List.sum_cons, knotSum, Nat.cast_add, Nat.cast_mul, add_div]
    refine add_le_add ?_ (knotSum_le i l)
    have h := wUB_spec (K.knotE i k)
    have e : boltz (K.knotE i k) * real (c.W (i + k.size)) = boltz (K.knotE i k) * unit * (c.W (i + k.size) : ℝ) / (unit * unit) := by
      unfold real; field_simp [hu.ne']
    rw [e]
    exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right h (Nat.cast_nonneg _)) (mul_nonneg hu.le hu.le)

theorem rowSum_ge (i : Nat) : real (c.W (i + 1)) + sumR (fun k => if K.pair i k = true then boltz (K.ext i k) * real (c.V i k) * real (c.W (k + 1)) else 0)
    (n - (i + 1)) (i + 1) ≤ (rowSum wUB K.toLoops c.V K.extCtx (fun _ i => c.W i) n 0 i : ℝ) / (unit * unit * unit) := by
  have hu := unit_pos
  have hb : ∀ e, boltz e ≤ (wUB e : ℝ) / unit := fun e => (le_div_iff₀ hu).2 (wUB_spec e)
  unfold rowSum
  push_cast
  rw [sumN_cast, add_div]
  refine add_le_add ?_ ?_
  · have h0 := hb 0
    rw [boltz_zero] at h0
    have e : (wUB K.extCtx.u : ℝ) * (c.W (i + 1) : ℝ) * unit / (unit * unit * unit) = (wUB 0 : ℝ) / unit * real (c.W (i + 1)) := by
      change (wUB 0 : ℝ) * (c.W (i + 1) : ℝ) * unit / (unit * unit * unit) = _
      unfold real; field_simp [hu.ne']
    rw [e]
    exact le_mul_of_one_le_left (real_nonneg _) h0
  · rw [div_eq_inv_mul, sumR_mul]
    refine sumR_le fun k _ _ => ?_
    by_cases hp : K.pair i k = true
    · simp only [hp, ite_true, Bool.cond_true]
      have e : ((unit : ℝ) * unit * unit)⁻¹ * ((wUB (K.extCtx.br i k) * c.V i k * c.W (k + 1) : Nat) : ℝ) =
          (wUB (K.ext i k) : ℝ) / unit * real (c.V i k) * real (c.W (k + 1)) := by
        change ((unit : ℝ) * unit * unit)⁻¹ * ((wUB (K.ext i k) * c.V i k * c.W (k + 1) : Nat) : ℝ) = _
        unfold real; push_cast; field_simp [hu.ne']
      rw [e]
      exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right (hb _) (real_nonneg _)) (real_nonneg _)
    · simp [hp]

theorem partition_le_of_pkCheck (h : pkUpperCheck K n c = true) : K.partitionPK n ≤ real (c.W 0) := by
  simp only [pkUpperCheck, Bool.and_eq_true] at h
  have hu := unit_pos
  refine partition_le_pk (upper_of_check h.1) (fun i hi => ?_) fun i => real_nonneg _
  have h1 : (rowSum wUB K.toLoops c.V K.extCtx (fun _ i => c.W i) n 0 i : ℝ) + (knotSum K c i (knotsAt K n i) : ℝ) * unit ≤ (c.W i : ℝ) * (unit * unit) := by
    exact_mod_cast Nat.le_of_ble_eq_true (allFrom_spec h.2 i (by omega) (by omega))
  refine le_trans (add_le_add (rowSum_ge i) (knotSum_le i _)) ?_
  have e1 : (knotSum K c i (knotsAt K n i) : ℝ) / (unit * unit) = (knotSum K c i (knotsAt K n i) : ℝ) * unit / (unit * unit * unit) := by
    field_simp [hu.ne']
  have e2 : real (c.W i) = (c.W i : ℝ) * (unit * unit) / (unit * unit * unit) := by unfold real; field_simp [hu.ne']
  change _ ≤ real (c.W i)
  rw [e1, e2, ← add_div]
  exact div_le_div_of_nonneg_right h1 (by positivity)

/-- The complete check for `P(T) ≥ p / q` in the ensemble with pseudoknots. -/
def pkProbCheck (K : KLoops) (n : Nat) (T : PS) (p q : Nat) (c : NCert) : Bool :=
  decide (K.CompatPK n T) && probGE (K.energyPK T) (c.W 0) p q && pkUpperCheck K n c

/-- **Certified probability in the ensemble of all noncrossing structures and all structures with H-type pseudoknots.** -/
theorem pkProb_of_check {T : PS} {p q : Nat} (h : pkProbCheck K n T p q c = true) : (p : ℝ) / q ≤ K.probPK n T := by
  simp only [pkProbCheck, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨hT, hE⟩, hU⟩ := h
  have hZ := partition_le_of_pkCheck hU
  have h0 := KLoops.partitionPK_pos hT
  obtain ⟨h1, hp⟩ := probGE_spec hE
  have hp' : (0 : ℝ) < p := by exact_mod_cast hp
  have hb := boltz_pos (K.energyPK T)
  change (p : ℝ) / q ≤ boltz (K.energyPK T) / K.partitionPK n
  have h2 : K.partitionPK n / boltz (K.energyPK T) ≤ (q : ℝ) / p := (div_le_div_of_nonneg_right hZ hb.le).trans h1
  have h3 := one_div_le_one_div_of_le (div_pos h0 hb) h2
  rwa [one_div_div, one_div_div] at h3
end

/-- Equilibrium probability of `T` for the word `w` at 37 °C, with H-type pseudoknots in the ensemble. -/
noncomputable abbrev PKP (T : PS) (w : List Base) : ℝ := (pkFull w).probPK w.length T

end Pseudoknots
