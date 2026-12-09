/-
Two-state and masked-region designability in the Full Turner 2004 model (dangles -d2, 37 °C).

* `TwoStateMFE w T₁ T₂ bal gap`: the two structures are balanced up to `bal`, and every third structure costs at least `gap ≥ 1` more than both.
* `Bistable w T₁ T₂ p₁ p₂ B`: equilibrium probabilities at least `p₁` and `p₂`, and every path of single-pair steps between the two structures, in
  both directions, reaches an energy at least `B` above both.
* `MaskedSwitch w Ta Tb mask pa pb`: the free word folds into `Ta`; if all sites of `mask` are forced to be unpaired, it folds into `Tb`.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Barrier
import FullTurner.McCaskillCheck
namespace Switches
open Turner (Base SS site)
open FullTurner

/-! ## Incompatible structures -/

/-- Two pairs that exclude each other: they are different, and they share a site or cross. -/
def Conflict (p q : Nat × Nat) : Prop :=
  p ≠ q ∧ (p.1 = q.1 ∨ p.1 = q.2 ∨ p.2 = q.1 ∨ p.2 = q.2 ∨ (p.1 < q.1 ∧ q.1 < p.2 ∧ p.2 < q.2) ∨ (q.1 < p.1 ∧ p.1 < q.2 ∧ q.2 < p.2))

instance (p q : Nat × Nat) : Decidable (Conflict p q) := inferInstanceAs (Decidable (_ ∧ _))

/-- No structure contains two pairs that exclude each other. -/
theorem no_conflict (S : SS) {p q : Nat × Nat} : ∀ i, p ∈ S.arcs i → q ∈ S.arcs i → ¬ Conflict p q := by
  induction S with
  | nil => intro i h; simp [SS.arcs] at h
  | dot r ih => intro i h1 h2; exact ih (i + 1) h1 h2
  | arc x r ihx ihr =>
    intro i h1 h2
    simp only [SS.arcs, List.mem_cons, List.mem_append] at h1 h2
    have rx := arcs_range x (i + 1)
    have rr := arcs_range r (i + x.size + 2)
    rcases h1 with rfl | h1 | h1 <;> rcases h2 with rfl | h2 | h2
    · exact fun h => h.1 rfl
    · have := rx _ h2; rintro ⟨_, h⟩; simp only at h; omega
    · have := rr _ h2; rintro ⟨_, h⟩; simp only at h; omega
    · have := rx _ h1; rintro ⟨_, h⟩; simp only at h; omega
    · exact ihx _ h1 h2
    · have := rx _ h1; have := rr _ h2; rintro ⟨_, h⟩; omega
    · have := rr _ h1; rintro ⟨_, h⟩; simp only at h; omega
    · have := rr _ h1; have := rx _ h2; rintro ⟨_, h⟩; omega
    · exact ihr _ h1 h2

/-- Some pair of `T₁` excludes some pair of `T₂`: the two structures cannot be present at the same time. -/
def Incompatible (T₁ T₂ : SS) : Prop := ∃ p ∈ T₁.arcs 0, ∃ q ∈ T₂.arcs 0, Conflict p q

instance (T₁ T₂ : SS) : Decidable (Incompatible T₁ T₂) := inferInstanceAs (Decidable (∃ p ∈ T₁.arcs 0, _))

theorem Incompatible.ne {T₁ T₂ : SS} (h : Incompatible T₁ T₂) : T₁ ≠ T₂ := by
  rintro rfl
  obtain ⟨p, hp, q, hq, hc⟩ := h
  exact no_conflict T₁ 0 hp hq hc

/-! ## Models with fewer pairs -/

/-- The same energies, but only pairs `(i, j)` with `q i j` are allowed. -/
def restrict (L : Loops) (q : Nat → Nat → Bool) : Loops := { L with pair := fun i j => L.pair i j && q i j }

section
variable {L : Loops} {q : Nat → Nat → Bool}

theorem restrict_ok (S : SS) : ∀ i, (restrict L q).ok i S = true ↔ L.ok i S = true ∧ ∀ p ∈ S.arcs i, q p.1 p.2 = true := by
  induction S with
  | nil => intro i; simp [Loops.ok, SS.arcs]
  | dot r ih => intro i; simpa [Loops.ok, SS.arcs] using ih (i + 1)
  | arc x r ihx ihr =>
    intro i
    simp only [Loops.ok, Bool.and_eq_true, ihx, ihr, SS.arcs, List.mem_cons, List.mem_append, forall_eq_or_imp]
    have : (restrict L q).pair i (i + x.size + 1) = (L.pair i (i + x.size + 1) && q i (i + x.size + 1)) := rfl
    rw [this, Bool.and_eq_true]
    constructor
    · rintro ⟨⟨⟨h1, h2⟩, h3, h4⟩, h5, h6⟩
      exact ⟨⟨⟨h1, h3⟩, h5⟩, h2, fun p hp => hp.elim (h4 p) (h6 p)⟩
    · rintro ⟨⟨⟨h1, h3⟩, h5⟩, h2, h⟩
      exact ⟨⟨⟨h1, h2⟩, h3, fun p hp => h p (Or.inl hp)⟩, h5, fun p hp => h p (Or.inr hp)⟩

theorem restrict_compat {n : Nat} {S : SS} : (restrict L q).Compat n S ↔ L.Compat n S ∧ ∀ p ∈ S.arcs 0, q p.1 p.2 = true := by
  simp only [Loops.Compat, restrict_ok, and_assoc]

theorem restrict_mlLoop (S : SS) : ∀ i, (restrict L q).mlLoop i S = L.mlLoop i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [Loops.mlLoop, ih]; rfl
  | arc x r _ ihr => intro i; simp only [Loops.mlLoop, ihr]; rfl

theorem restrict_extLoop (S : SS) : ∀ i, (restrict L q).extLoop i S = L.extLoop i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [Loops.extLoop, ih]
  | arc x r _ ihr => intro i; simp only [Loops.extLoop, ihr]; rfl

theorem restrict_loops (S : SS) : ∀ i, (restrict L q).loops i S = L.loops i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [Loops.loops, ih]
  | arc x r ihx ihr => intro i; simp only [Loops.loops, ihx, ihr, Loops.loop, restrict_mlLoop]; rfl

/-- The energies do not change. -/
theorem restrict_energy (S : SS) : (restrict L q).energy S = L.energy S := by
  simp only [Loops.energy, restrict_extLoop, restrict_loops]
end

/-- All pairs except the pair `p`. -/
def without (L : Loops) (p : Nat × Nat) : Loops := restrict L fun i j => !(Nat.beq i p.1 && Nat.beq j p.2)

theorem without_compat {L : Loops} {p : Nat × Nat} {n : Nat} {S : SS} : (without L p).Compat n S ↔ L.Compat n S ∧ p ∉ S.arcs 0 := by
  have hb : ∀ a b : Nat, Nat.beq a b = decide (a = b) := fun a b => by
    by_cases h : a = b
    · subst h; simp
    · simp only [h, decide_false]; exact Bool.eq_false_iff.2 fun e => h (Nat.eq_of_beq_eq_true e)
  rw [without, restrict_compat]
  refine and_congr_right fun _ => ⟨fun h hp => ?_, fun h r hr => ?_⟩
  · have := h p hp; simp at this
  · simp only [hb, Bool.not_eq_true', Bool.and_eq_false_iff, decide_eq_false_iff_not]
    by_cases h1 : r.1 = p.1
    · exact Or.inr fun h2 => h (by rwa [show r = p from Prod.ext h1 h2] at hr)
    · exact Or.inl h1

/-- The sites of the set `mask` have to be unpaired. -/
def masked (w : List Base) (mask : Finset Nat) : Loops := restrict (full w) fun i j => !decide (i ∈ mask) && !decide (j ∈ mask)

theorem masked_compat {w : List Base} {mask : Finset Nat} {S : SS} :
    (masked w mask).Compat w.length S ↔ Compat w S ∧ ∀ p ∈ S.arcs 0, p.1 ∉ mask ∧ p.2 ∉ mask := by
  simp [masked, restrict_compat]

/-! ## Two-state minimum-free-energy pairs -/

/-- `T₁` and `T₂` are structures of `w` with energies that differ by at most `bal`, and every third structure costs at least `gap ≥ 1` more than
both. -/
structure TwoStateMFE (w : List Base) (T₁ T₂ : SS) (bal gap : Int) : Prop where
  distinct : T₁ ≠ T₂
  gap_pos : 1 ≤ gap
  compat₁ : Compat w T₁
  compat₂ : Compat w T₂
  balance : |energy w T₁ - energy w T₂| ≤ bal
  third : ∀ S, Compat w S → S ≠ T₁ → S ≠ T₂ → max (energy w T₁) (energy w T₂) + gap ≤ energy w S

/-- Some word has `{T₁, T₂}` as its two best structures, strictly separated from all others. -/
def TwoStateDesignable (T₁ T₂ : SS) : Prop := ∃ w bal gap, TwoStateMFE w T₁ T₂ bal gap

/-! ## Probabilities of both states, and the barrier between them -/

/-- Every path of single-pair steps from `T₁` to `T₂`, of any length and through any structures, reaches the energy `H`. -/
def Crosses (L : Loops) (n : Nat) (T₁ T₂ : SS) (H : Int) : Prop := ∀ N γ, FoldingPath L n T₁ T₂ N γ → ∃ t, t ≤ N ∧ H ≤ L.energy (γ t)

/-- **Bistability** at 37 °C: both structures have the stated equilibrium probabilities in the ensemble of all secondary structures, and all paths between
them, in both directions, climb at least `B` dcal/mol above both. -/
structure Bistable (w : List Base) (T₁ T₂ : SS) (p₁ p₂ : ℝ) (B : Int) : Prop where
  incompatible : Incompatible T₁ T₂
  compat₁ : Compat w T₁
  compat₂ : Compat w T₂
  prob₁ : p₁ ≤ P T₁ w
  prob₂ : p₂ ≤ P T₂ w
  forth : Crosses (full w) w.length T₁ T₂ (max (energy w T₁) (energy w T₂) + B)
  back : Crosses (full w) w.length T₂ T₁ (max (energy w T₁) (energy w T₂) + B)

/-- Equilibrium probability of everything except the two states. -/
noncomputable def restP (w : List Base) (T₁ T₂ : SS) : ℝ := ∑ S ∈ (((full w).ensemble w.length).erase T₁).erase T₂, P S w

theorem rest_eq {w : List Base} {T₁ T₂ : SS} (h1 : Compat w T₁) (h2 : Compat w T₂) (hne : T₁ ≠ T₂) : restP w T₁ T₂ = 1 - P T₁ w - P T₂ w := by
  have h := Loops.sum_prob h1
  have m1 := (Loops.mem_ensemble (L := full w) w.length).2 h1
  have m2 : T₂ ∈ ((full w).ensemble w.length).erase T₁ := Finset.mem_erase.2 ⟨hne.symm, (Loops.mem_ensemble _ _).2 h2⟩
  rw [← Finset.add_sum_erase _ _ m1, ← Finset.add_sum_erase _ _ m2] at h
  unfold restP
  linarith

/-- All other structures together have at most the probability `1 - p₁ - p₂`. -/
theorem Bistable.rest_le {w : List Base} {T₁ T₂ : SS} {p₁ p₂ : ℝ} {B : Int} (h : Bistable w T₁ T₂ p₁ p₂ B) : restP w T₁ T₂ ≤ 1 - p₁ - p₂ := by
  rw [rest_eq h.compat₁ h.compat₂ h.incompatible.ne]
  have := h.prob₁; have := h.prob₂
  linarith

/-! ## Masked switches -/

/-- Equilibrium probability of `T` if the sites of `mask` are forced to be unpaired. -/
noncomputable def maskedP (T : SS) (w : List Base) (mask : Finset Nat) : ℝ := (masked w mask).prob w.length T

/-- **Masked switch**: without a mask the word folds into `Ta`, with the sites of `mask` unpaired it folds into the incompatible structure `Tb`. -/
structure MaskedSwitch (w : List Base) (Ta Tb : SS) (mask : Finset Nat) (pa pb : ℝ) : Prop where
  sites : mask ⊆ Finset.range w.length
  incompatible : Incompatible Ta Tb
  free : pa ≤ P Ta w
  bound : pb ≤ maskedP Tb w mask

/-- The structures that leave the sites of `mask` unpaired. -/
def unpairedOn (w : List Base) (mask : Finset Nat) : Finset SS :=
  ((full w).ensemble w.length).filter fun S => ∀ p ∈ S.arcs 0, p.1 ∉ mask ∧ p.2 ∉ mask

/-- The probability under a mask is the conditional probability, given that the sites of the mask are unpaired. -/
theorem maskedP_eq {w : List Base} {mask : Finset Nat} {T : SS} (hT : (masked w mask).Compat w.length T) :
    maskedP T w mask = P T w / ∑ S ∈ unpairedOn w mask, P S w := by
  have he : (masked w mask).ensemble w.length = unpairedOn w mask := by
    ext S
    rw [Loops.mem_ensemble, masked_compat, unpairedOn, Finset.mem_filter, Loops.mem_ensemble]
  have hZ : (0 : ℝ) < (full w).partition w.length := Loops.partition_pos (masked_compat.1 hT).1
  have hs : ∑ S ∈ unpairedOn w mask, P S w = (masked w mask).partition w.length / (full w).partition w.length := by
    unfold P Loops.prob
    rw [← Finset.sum_div]
    congr 1
    rw [Loops.partition, he]
    exact Finset.sum_congr rfl fun S _ => by rw [masked, restrict_energy]
  rw [hs]
  unfold maskedP P Loops.prob
  rw [div_div_div_cancel_right₀ hZ.ne', masked, restrict_energy]

end Switches
