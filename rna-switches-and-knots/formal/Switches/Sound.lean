/-
Soundness of the certificates for two-state designs.

* `twoState_of_cut`: choose a pair `p` of `T₁` and a pair `q` of `T₂` that exclude each other.  Every structure lacks `p` or `q`.  If `T₁` is the unique
  optimum without `q` and `T₂` the unique optimum without `p`, then `{T₁, T₂}` is a strict two-state pair.  This reduces the two-state problem to two
  ordinary Zuker certificates.
* `bistable_of_check`: one McCaskill certificate for both probabilities, one graded Zuker certificate for the barrier.
* `crosses_reverse`: barriers do not depend on the direction.
* `maskedSwitch_of_check`: two McCaskill certificates, one with a restricted set of pairs.
Author: Pomirleanu Vlad-Andrei
-/
import Switches.Defs
namespace Switches
open Turner (Base SS site)
open FullTurner

/-! ## Two states from two unique optima -/

/-- **Two-state certificate.** -/
theorem twoState_of_cut {w : List Base} {T₁ T₂ : SS} {p q : Nat × Nat} {bal gap g₁ g₂ : Int} (hc : Conflict p q) (hp : p ∈ T₁.arcs 0) (hq : q ∈ T₂.arcs 0)
    (h1 : (without (full w) q).Unique w.length T₁ g₁) (h2 : (without (full w) p).Unique w.length T₂ g₂) (hb : |energy w T₁ - energy w T₂| ≤ bal)
    (hg : 1 ≤ gap) (hg1 : max (energy w T₁) (energy w T₂) + gap ≤ energy w T₁ + g₁) (hg2 : max (energy w T₁) (energy w T₂) + gap ≤ energy w T₂ + g₂) :
    TwoStateMFE w T₁ T₂ bal gap := by
  have c1 := without_compat.1 h1.2.1
  have c2 := without_compat.1 h2.2.1
  refine ⟨?_, hg, c1.1, c2.1, hb, fun S hS n1 n2 => ?_⟩
  · rintro rfl; exact no_conflict T₁ 0 hp hq hc
  · by_cases hm : p ∈ S.arcs 0
    · have hm' : q ∉ S.arcs 0 := fun h => no_conflict S 0 hm h hc
      have := h1.2.2 S (without_compat.2 ⟨hS, hm'⟩) n1
      rw [without, restrict_energy, restrict_energy] at this
      change energy w T₁ + g₁ ≤ energy w S at this
      omega
    · have := h2.2.2 S (without_compat.2 ⟨hS, hm⟩) n2
      rw [without, restrict_energy, restrict_energy] at this
      change energy w T₂ + g₂ ≤ energy w S at this
      omega

/-- The numbers in the statement are checked by evaluation. -/
def balanceCheck (w : List Base) (T₁ T₂ : SS) (p q : Nat × Nat) (E₁ E₂ bal gap g₁ g₂ : Int) : Bool :=
  decide (energy w T₁ = E₁) && decide (energy w T₂ = E₂) && decide (Conflict p q) && (T₁.arcs 0).contains p && (T₂.arcs 0).contains q &&
  decide (-bal ≤ E₁ - E₂) && decide (E₁ - E₂ ≤ bal) && decide (1 ≤ gap) && decide (max E₁ E₂ + gap ≤ E₁ + g₁) && decide (max E₁ E₂ + gap ≤ E₂ + g₂)

/-- Complete two-state certificate: the numbers, and two Zuker certificates. -/
theorem twoState_of_check {w : List Base} {T₁ T₂ : SS} {p q : Nat × Nat} {E₁ E₂ bal gap g₁ g₂ : Int} {c d : Cert}
    (h0 : balanceCheck w T₁ T₂ p q E₁ E₂ bal gap g₁ g₂ = true) (h1 : uniqueCheck (without (full w) q) w.length T₁ g₁ c = true)
    (h2 : uniqueCheck (without (full w) p) w.length T₂ g₂ d = true) : energy w T₁ = E₁ ∧ energy w T₂ = E₂ ∧ TwoStateMFE w T₁ T₂ bal gap := by
  simp only [balanceCheck, Bool.and_eq_true, decide_eq_true_eq, List.contains_iff_mem] at h0
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨e1, e2⟩, hc⟩, hp⟩, hq⟩, b1⟩, b2⟩, hg⟩, g1⟩, g2⟩ := h0
  refine ⟨e1, e2, twoState_of_cut hc hp hq (unique_of_check h1) (unique_of_check h2) ?_ hg ?_ ?_⟩
  · rw [e1, e2]; exact abs_le.2 ⟨b1, b2⟩
  · rw [e1, e2]; exact g1
  · rw [e1, e2]; exact g2

/-! ## Barriers -/

theorem path_reverse {L : Loops} {n N : Nat} {S T : SS} {γ : Nat → SS} (h : FoldingPath L n S T N γ) : FoldingPath L n T S N fun t => γ (N - t) := by
  refine ⟨h.last, by simpa using h.first, fun t _ => h.compat _ (by omega), fun t ht => ?_⟩
  have := h.move (N - (t + 1)) (by omega)
  rw [show N - (t + 1) + 1 = N - t by omega] at this
  exact this.symm

/-- The barrier is the same in both directions. -/
theorem crosses_reverse {L : Loops} {n : Nat} {T₁ T₂ : SS} {H : Int} (h : Crosses L n T₁ T₂ H) : Crosses L n T₂ T₁ H := fun N γ hγ => by
  obtain ⟨t, ht, e⟩ := h N _ (path_reverse hγ)
  exact ⟨N - t, by omega, e⟩

/-- Graded tables from a list of packed certificates; entry `q` belongs to the structures with exactly `q` marked pairs. -/
def graded (cs : List Cert) : GCert :=
  let none : Cert := ⟨fun _ _ => 0, fun _ _ _ => 0, fun _ => 0⟩
  ⟨fun q => (cs.getD q none).V, fun q => (cs.getD q none).R, fun q => (cs.getD q none).W⟩

/-! ## Bistable words -/

/-- Both probabilities from one McCaskill certificate. -/
def bothCheck (w : List Base) (T₁ T₂ : SS) (p₁ p₂ q : Nat) (c : NCert) : Bool :=
  decide (Incompatible T₁ T₂) && decide (Compat w T₁) && decide (Compat w T₂) && probGE (energy w T₁) (c.W 0) p₁ q && probGE (energy w T₂) (c.W 0) p₂ q &&
  upperCheck (full w) w.length c

theorem prob_of_W {L : Loops} {n : Nat} {T : SS} {p q W : Nat} (hT : L.Compat n T) (hZ : L.partition n ≤ real W) (h : probGE (L.energy T) W p q = true) :
    (p : ℝ) / q ≤ L.prob n T := by
  have h2 := probGE_spec h
  have h3 : L.shifted n T ≤ (q : ℝ) / p := by
    rw [Loops.shifted_eq]
    exact (div_le_div_of_nonneg_right hZ (boltz_nonneg _)).trans h2.1
  have h4 := Loops.prob_ge hT h3
  rwa [one_div_div] at h4

/-- **Bistability certificate.**  The barrier may be proved in either direction. -/
theorem bistable_of_check {w : List Base} {T₁ T₂ : SS} {p₁ p₂ q : Nat} {B : Int} {c : NCert} (h1 : bothCheck w T₁ T₂ p₁ p₂ q c = true)
    (h2 : Crosses (full w) w.length T₁ T₂ (max (energy w T₁) (energy w T₂) + B) ∨ Crosses (full w) w.length T₂ T₁ (max (energy w T₁) (energy w T₂) + B)) :
    Bistable w T₁ T₂ ((p₁ : ℝ) / q) ((p₂ : ℝ) / q) B := by
  simp only [bothCheck, Bool.and_eq_true, decide_eq_true_eq] at h1
  obtain ⟨⟨⟨⟨⟨hi, c1⟩, c2⟩, g1⟩, g2⟩, hu⟩ := h1
  have hZ := partition_le_of_upper (upper_of_check hu)
  have h2' := h2.elim (fun h => And.intro h (crosses_reverse h)) fun h => And.intro (crosses_reverse h) h
  exact ⟨hi, c1, c2, prob_of_W c1 hZ g1, prob_of_W c2 hZ g2, h2'.1, h2'.2⟩

theorem crosses_of_check {L : Loops} {n : Nat} {S T : SS} {mk : Nat → Nat → Bool} {Q : Nat} {H : Int} {c : GCert}
    (h : barrierCheck L n S T mk Q H c = true) : Crosses L n S T H := fun _ _ hγ => escape_barrier h hγ

/-! ## Masked switches -/

/-- The mask consists of the sites `a, …, b - 1`. -/
def outside (a b i : Nat) : Bool := !(Nat.ble a i && Nat.blt i b)

/-- The model with the sites `a, …, b - 1` unpaired, in a form that is evaluated quickly. -/
def windowed (w : List Base) (a b : Nat) : Loops := restrict (full w) fun i j => outside a b i && outside a b j

theorem windowed_eq (w : List Base) (a b : Nat) : windowed w a b = masked w (Finset.Ico a b) := by
  have h : ∀ i, outside a b i = !decide (i ∈ Finset.Ico a b) := by
    intro i
    simp only [outside, Finset.mem_Ico, Bool.decide_and]
    congr 2
    · rw [Bool.eq_iff_iff, decide_eq_true_eq]; simp
    · rw [Bool.eq_iff_iff, decide_eq_true_eq]; simp
  unfold windowed masked
  congr 1
  funext i j
  rw [h, h]

/-- **Certificate for a masked switch** with the mask `[a, b)`. -/
theorem maskedSwitch_of_check {w : List Base} {Ta Tb : SS} {a b p q p' q' : Nat} {c d : NCert} (hab : b ≤ w.length) (hi : Incompatible Ta Tb)
    (h1 : probCheck (full w) w.length Ta p q c = true) (h2 : probCheck (windowed w a b) w.length Tb p' q' d = true) :
    MaskedSwitch w Ta Tb (Finset.Ico a b) ((p : ℝ) / q) ((p' : ℝ) / q') := by
  refine ⟨fun i hi => ?_, hi, (prob_ge_of_check h1).2.1, ?_⟩
  · simp only [Finset.mem_Ico, Finset.mem_range] at *; omega
  · unfold maskedP; rw [← windowed_eq]; exact (prob_ge_of_check h2).2.1

end Switches
