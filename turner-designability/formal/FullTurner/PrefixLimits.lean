/-
Limits for co-transcriptional safety that hold for all words and all targets.

When the first pair of the target closes, the prefix target consists of this single pair.  Its hairpin loop costs at least 190 dcal/mol more than the
open chain, for every loop and all letters (`first_pair_energy`).  Hence the prefix target has probability below 5 percent at that moment
(`nucleation_lag`), and no word satisfies `P(T|_k | w[0..k-1]) ≥ 5 %` for all `k`, if the target has a pair (`literal_safety_impossible`).
This is why `PrefixSafe` counts all native structures of a prefix, the open chain included.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.PrefixCert
import FullTurner.Robust
namespace FullTurner
open Turner (Base SS site legalGU dots size_dots tops_dots)

/-- The first pair that closes: some prefix target is a single pair. -/
theorem first_pair (T : SS) : T ≠ dots T.size → ∃ a b, a + b + 2 ≤ T.size ∧ prefixSS (a + b + 2) T = (dots a).append (.arc (dots b) .nil) := by
  induction T with
  | nil => intro h; exact absurd rfl h
  | dot r ih =>
    intro h
    obtain ⟨a, b, h1, h2⟩ := ih fun e => h (by simp only [SS.size, dots]; rw [← e])
    refine ⟨a + 1, b, by simp only [SS.size]; omega, ?_⟩
    rw [show a + 1 + b + 2 = (a + b + 2) + 1 by omega]
    simp only [prefixSS, h2, dots, SS.append]
  | arc x r ihx _ =>
    intro _
    by_cases hx : x = dots x.size
    · refine ⟨0, x.size, by simp only [SS.size]; omega, ?_⟩
      rw [show 0 + x.size + 2 = (x.size + 1) + 1 by omega]
      simp only [prefixSS]
      rw [ite_eq_left (by omega), show x.size + 1 - (x.size + 1) = 0 by omega]
      simp only [dots, SS.append]
      rw [← hx]
      cases r <;> rfl
    · obtain ⟨a, b, h1, h2⟩ := ihx hx
      refine ⟨a + 1, b, by simp only [SS.size]; omega, ?_⟩
      rw [show a + 1 + b + 2 = (a + b + 2) + 1 by omega]
      simp only [prefixSS]
      rw [ite_eq_right (by omega), h2]
      simp only [dots, SS.append]

/-! ## A single pair costs at least 190 -/

/-- The exterior loop of a pair at the 3' end of the word. -/
def endExt (l : Bool) (x y a : Base) : Int := extV l false (ptype x y) a .A

theorem special_energy : ∀ s ∈ Params.special, ∀ l a, 190 ≤ endExt l (s.1.getD 0 .A) (s.1.getD (s.1.length - 1) .A) a + s.2 := by
  have h : Params.special.all (fun s => allB fun a => decide (190 ≤ endExt true (s.1.getD 0 .A) (s.1.getD (s.1.length - 1) .A) a + s.2) &&
      decide (190 ≤ endExt false (s.1.getD 0 .A) (s.1.getD (s.1.length - 1) .A) a + s.2)) = true := by decide +kernel
  intro s hs l a
  have := allB_spec (List.all_eq_true.1 h s hs) a
  simp only [Bool.and_eq_true, decide_eq_true_eq] at this
  cases l
  · exact this.2
  · exact this.1

theorem hairpin_init_ge {l : Nat} (h : 3 ≤ l) : 540 ≤ initiation Params.hairpin l := le_initiation (lo := 3) (by decide +kernel) (by decide) h

theorem endExt_mismatch (l : Bool) (a x y u v : Base) (h : legalGU x y = true) :
    -350 ≤ endExt l x y a + mismatch Params.mismatchH (ptype x y) u v ∧ -350 ≤ endExt l x y a + terminal (ptype x y) := by
  have key : allPair (fun x y => allB fun a => allB fun u => allB fun v =>
      decide (-350 ≤ endExt true x y a + mismatch Params.mismatchH (ptype x y) u v) && decide (-350 ≤ endExt true x y a + terminal (ptype x y)) &&
      decide (-350 ≤ endExt false x y a + mismatch Params.mismatchH (ptype x y) u v) && decide (-350 ≤ endExt false x y a + terminal (ptype x y))) = true := by
    decide +kernel
  have := allB_spec (allB_spec (allB_spec (allPair_spec key h) a) u) v
  simp only [Bool.and_eq_true, decide_eq_true_eq] at this
  cases l <;> simp only [this, and_self]

theorem lookup_mem {α β : Type} [BEq α] [LawfulBEq α] : ∀ {l : List (α × β)} {a : α} {b : β}, l.lookup a = some b → (a, b) ∈ l
  | [], _, _, h => by simp at h
  | (x, y) :: l, a, b, h => by
    rw [List.lookup_cons] at h
    split at h
    · rename_i e
      obtain rfl := beq_iff_eq.1 e
      simp only [Option.some.injEq] at h
      subst h; exact List.mem_cons_self ..
    · exact List.mem_cons_of_mem _ (lookup_mem h)

/-- **A single pair costs at least 190 dcal/mol**, for every hairpin loop, when its 3' site is the last site of the word. -/
theorem first_pair_energy {w : List Base} {a b : Nat} (hw : w.length = a + b + 2) (hc : Compat w ((dots a).append (.arc (dots b) .nil))) :
    190 ≤ energy w ((dots a).append (.arc (dots b) .nil)) := by
  have hok := hc.2
  simp only [Loops.ok_append, Loops.ok_dots, Bool.true_and, size_dots, Loops.ok, Bool.and_true, Nat.zero_add] at hok
  obtain ⟨h4, hl⟩ := pair_spec hok
  have hu : (full w).extCtx.u = 0 := rfl
  have e : energy w ((dots a).append (.arc (dots b) .nil)) = extE true w.length (site w) a (a + b + 1) + hairpinE (site w) a (a + b + 1) := by
    rw [energy, Loops.energy_forest, Loops.forestE_append, Loops.forestE_dots _ _ hu]
    simp only [Loops.forestE, size_dots, Nat.zero_add]
    rw [Loops.arcE_hairpin _ (tops_dots _ _), size_dots]
    simp only [Loops.extCtx, loopsOf]; omega
  have ex : extE true w.length (site w) a (a + b + 1) = endExt (decide (0 < a)) (site w a) (site w (a + b + 1)) (site w (a - 1)) := by
    rw [extE_eq, hw, decide_eq_false (show ¬ a + b + 1 + 1 < a + b + 2 by omega)]
    unfold endExt extV
    cases decide (0 < a) <;> rfl
  rw [e, ex]
  unfold hairpinE
  split
  · rename_i v hv
    unfold special at hv
    split at hv
    · have hm := special_energy _ (lookup_mem hv) (decide (0 < a)) (site w (a - 1))
      have e1 : (letters (site w) (a + b + 1 + 1 - a) a).getD 0 .A = site w a := by
        have := site_letters (site w) (a + b + 1 + 1 - a) a 0 (by omega); simpa [site] using this
      have e2 : (letters (site w) (a + b + 1 + 1 - a) a).getD ((letters (site w) (a + b + 1 + 1 - a) a).length - 1) .A = site w (a + b + 1) := by
        rw [length_letters]
        have := site_letters (site w) (a + b + 1 + 1 - a) a (a + b + 1 + 1 - a - 1) (by omega)
        rw [show a + (a + b + 1 + 1 - a - 1) = a + b + 1 by omega] at this
        simpa [site] using this
      simp only [e1, e2] at hm
      exact hm
    · simp at hv
  · have hi := hairpin_init_ge (l := a + b + 1 - (a + 1)) (by omega)
    have hm := endExt_mismatch (decide (0 < a)) (site w (a - 1)) _ _ (site w (a + 1)) (site w (a + b + 1 - 1)) hl
    split <;> omega

theorem boltz_190 : boltz 190 < 1 / 20 := by
  have h := wUB_spec 190
  have h2 : ((wUB 190 : Nat) : ℝ) * 20 < unit := by exact_mod_cast (by decide +kernel : wUB 190 * 20 < unit)
  have hu := unit_pos
  by_contra hc
  rw [not_lt] at hc
  nlinarith [mul_le_mul_of_nonneg_right hc hu.le]

/-- **Nucleation lag.**  For every word and every target with at least one pair there is a moment during transcription at which the prefix target has
probability below 5 percent: the moment when the first pair of the target can close. -/
theorem nucleation_lag {w : List Base} {T : SS} (hT : Compat w T) (hne : T ≠ dots T.size) : ∃ k, k ≤ w.length ∧ prefixP T w k < 1 / 20 := by
  obtain ⟨a, b, h1, h2⟩ := first_pair T hne
  have hk : a + b + 2 ≤ w.length := by rw [← hT.1]; exact h1
  refine ⟨a + b + 2, hk, ?_⟩
  have hc := compat_prefix hT hk
  have hl : (w.take (a + b + 2)).length = a + b + 2 := by rw [List.length_take]; omega
  unfold prefixP
  rw [h2] at hc ⊢
  have hE := first_pair_energy hl hc
  have hZ : 1 ≤ (full (w.take (a + b + 2))).partition (w.take (a + b + 2)).length := by
    have hd : (full (w.take (a + b + 2))).Compat (w.take (a + b + 2)).length (dots (w.take (a + b + 2)).length) :=
      ⟨size_dots _, Loops.ok_dots _ _ _⟩
    have h0 : (full (w.take (a + b + 2))).energy (dots (w.take (a + b + 2)).length) = 0 := by
      rw [Loops.energy_forest, Loops.forestE_dots _ _ rfl]
    have := Finset.single_le_sum (f := fun S => Real.exp (-((full (w.take (a + b + 2))).energy S : ℝ) / RT)) (fun S _ => (Real.exp_pos _).le)
      ((Loops.mem_ensemble _ _).2 hd)
    simp only [h0] at this
    simpa [Loops.partition] using this
  have h3 : P ((dots a).append (.arc (dots b) .nil)) (w.take (a + b + 2)) ≤ boltz (energy (w.take (a + b + 2)) ((dots a).append (.arc (dots b) .nil))) :=
    div_le_self (boltz_nonneg _) hZ
  exact lt_of_le_of_lt (h3.trans (boltz_le_iff.2 hE)) boltz_190

/-- **The literal demand is impossible.**  No word gives every prefix target of a target with a pair probability 5 percent or more. -/
theorem literal_safety_impossible {w : List Base} {T : SS} (hT : Compat w T) (hne : T ≠ dots T.size) {p : ℝ} (hp : 1 / 20 ≤ p) :
    ¬ ∀ k, k ≤ w.length → p ≤ prefixP T w k := by
  intro h
  obtain ⟨k, hk, h1⟩ := nucleation_lag hT hne
  have := h k hk
  linarith

end FullTurner
