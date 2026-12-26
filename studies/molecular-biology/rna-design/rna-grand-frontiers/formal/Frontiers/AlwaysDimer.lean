/-
Every hairpin loop of the Full Turner 2004 model is improved by a domain swap.

* `plain_gain`: for a hairpin loop without special energy the two copies of the loop as an internal loop are better by at least 60 dcal/mol than two hairpin loops, after the
  initiation 410 of the dimer is paid.  This holds for all sizes and all letters.
* `special_gain`: for the 22 special hairpin loops, pairs between the two copies of the loop give the same.
* `always_dimer`: for **every** word and **every** structure with a pair there is a structure of two copies with a pair between the strands that has at least 60 dcal/mol less
  energy than two separate copies.  `no_antidimer`: a positive dimer gap at the standard concentration is impossible.
Author: Pomirleanu Vlad-Andrei
-/
import Frontiers.DomainSwap
namespace Frontiers
open FullTurner
open Turner (Base SS site legalGU dots size_dots allFrom allFrom_spec)

/-! ## Loops without special energy -/

set_option exponentiation.threshold 2000 in
private theorem logExt_double {l : Nat} (hl : 31 ≤ l) : logExt (2 * l) ≤ logExt l + 75 := by
  unfold logExt
  have key : ∀ e b : Nat, 0 < b → b ≤ l ^ e → Nat.log2 ((2 * l) ^ e / b) ≤ e + 1 + Nat.log2 (l ^ e / b) := by
    intro e b hb hle
    have hA : 1 ≤ l ^ e / b := (Nat.one_le_div_iff hb).2 hle
    have h1 : l ^ e / b < 2 ^ (Nat.log2 (l ^ e / b) + 1) := (Nat.log2_lt (by omega)).1 (Nat.lt_succ_self _)
    have h2 : (2 * l) ^ e / b < 2 ^ (e + 1 + Nat.log2 (l ^ e / b) + 1) := by
      rw [Nat.div_lt_iff_lt_mul hb, Nat.mul_pow]
      have h3 : l ^ e < (l ^ e / b + 1) * b := Nat.lt_mul_of_div_lt (Nat.lt_succ_self _) hb
      have h4 : l ^ e / b + 1 ≤ 2 ^ (Nat.log2 (l ^ e / b) + 1) := h1
      calc 2 ^ e * l ^ e < 2 ^ e * ((l ^ e / b + 1) * b) := Nat.mul_lt_mul_of_pos_left h3 (Nat.pow_pos (by decide))
        _ ≤ 2 ^ e * (2 ^ (Nat.log2 (l ^ e / b) + 1) * b) := Nat.mul_le_mul_left _ (Nat.mul_le_mul_right _ h4)
        _ = 2 ^ (e + (Nat.log2 (l ^ e / b) + 1)) * b := by rw [Nat.pow_add 2 e, Nat.mul_assoc]
        _ ≤ 2 ^ (e + 1 + Nat.log2 (l ^ e / b) + 1) * b := Nat.mul_le_mul_right _ (Nat.pow_le_pow_right (by decide) (by omega))
    by_cases h0 : (2 * l) ^ e / b = 0
    · rw [h0]; simp
    · have := (Nat.log2_lt h0).2 h2; omega
  have h := key 1869 (30 ^ 1869) (Nat.pow_pos (by decide)) (Nat.pow_le_pow_left (by omega) _)
  generalize Nat.log2 ((2 * l) ^ 1869 / 30 ^ 1869) = u at *
  generalize Nat.log2 (l ^ 1869 / 30 ^ 1869) = v at *
  simp only [Int.ofNat_eq_natCast]
  omega

/-- An internal loop of twice the size costs at least 770 less than two hairpin loops. -/
theorem init_gain {l : Nat} (hl : 4 ≤ l) : initiation Params.internal (2 * l) + 770 ≤ 2 * initiation Params.hairpin l := by
  by_cases h : l ≤ 30
  · have key : allFrom (fun l => decide (initiation Params.internal (2 * l) + 770 ≤ 2 * initiation Params.hairpin l)) 27 4 = true := by decide +kernel
    exact of_decide_eq_true (allFrom_spec key l hl (by omega))
  · have h1 := logExt_double (l := l) (by omega)
    have h2 := logExt_nonneg l
    have e1 : Params.internal.getD 30 0 = 370 := by decide
    have e2 : Params.hairpin.getD 30 0 = 770 := by decide
    unfold initiation
    rw [ite_eq_right (by omega), ite_eq_right h, e1, e2]; omega

/-- Domain swap of a hairpin loop without special energy. -/
theorem plain_gain {l : Nat} (hl : 3 ≤ l) (a b x y : Base) (h : legalGU a b = true) :
    duplexInit + interiorT l l (ptype a b) (ptype a b) x y x y -
      2 * (initiation Params.hairpin l + if l = 3 then terminal (ptype a b) else mismatch Params.mismatchH (ptype a b) x y) ≤ -60 := by
  by_cases h3 : l = 3
  · subst h3
    have key : allPair (fun a b => allB fun x => allB fun y => decide (duplexInit + interiorT 3 3 (ptype a b) (ptype a b) x y x y -
      2 * (initiation Params.hairpin 3 + if 3 = 3 then terminal (ptype a b) else mismatch Params.mismatchH (ptype a b) x y) ≤ -60)) = true := by decide +kernel
    exact of_decide_eq_true (allB_spec (allB_spec (allPair_spec key h) x) y)
  · have key : allPair (fun a b => allB fun x => allB fun y =>
      decide (mismatch Params.mismatchI (ptype a b) x y ≤ mismatch Params.mismatchH (ptype a b) x y + 150)) = true := by decide +kernel
    have h1 := of_decide_eq_true (allB_spec (allB_spec (allPair_spec key h) x) y)
    have h2 := init_gain (l := l) (by omega)
    obtain ⟨q, rfl⟩ : ∃ q, l = q + 4 := ⟨l - 4, by omega⟩
    have e : interiorT (q + 4) (q + 4) (ptype a b) (ptype a b) x y x y = mixed Params.mismatchI (q + 4) (q + 4) (ptype a b) (ptype a b) x y x y := rfl
    rw [ite_eq_right h3, e]
    unfold mixed
    rw [show q + 4 + (q + 4) = 2 * (q + 4) by omega, Nat.sub_self]
    have e0 : min Params.ninioMax (Int.ofNat (0 + 0) * Params.ninio) = 0 := by decide
    have e1 : duplexInit = 410 := rfl
    rw [e0, e1]; omega

/-! ## Special loops -/

/-- Chains of pairs between two copies of the special hairpin loops. -/
def specialGaps : List (List Base × List (Nat × Nat)) := [
  ([.C, .A, .A, .C, .G], [(3, 3)]),
  ([.G, .U, .U, .A, .C], [(0, 0), (1, 1), (0, 0)]),
  ([.C, .A, .A, .C, .G, .G], [(4, 4)]),
  ([.C, .C, .A, .A, .G, .G], [(0, 0), (2, 2), (0, 0)]),
  ([.C, .C, .A, .C, .G, .G], [(0, 0), (2, 2), (0, 0)]),
  ([.C, .C, .C, .A, .G, .G], [(0, 0), (2, 2), (0, 0)]),
  ([.C, .C, .G, .A, .G, .G], [(0, 0), (2, 2), (0, 0)]),
  ([.C, .C, .G, .C, .G, .G], [(0, 0), (0, 0), (0, 0), (0, 0), (0, 0)]),
  ([.C, .C, .U, .A, .G, .G], [(0, 0), (0, 0), (0, 0), (0, 0), (0, 0)]),
  ([.C, .C, .U, .C, .G, .G], [(0, 0), (2, 2), (0, 0)]),
  ([.C, .U, .A, .A, .G, .G], [(0, 0), (2, 2), (0, 0)]),
  ([.C, .U, .A, .C, .G, .G], [(0, 0), (2, 2), (0, 0)]),
  ([.C, .U, .C, .A, .G, .G], [(0, 0), (2, 2), (0, 0)]),
  ([.C, .U, .C, .C, .G, .G], [(0, 0), (2, 2), (0, 0)]),
  ([.C, .U, .G, .C, .G, .G], [(0, 0), (0, 0), (0, 0), (0, 0), (0, 0)]),
  ([.C, .U, .U, .A, .G, .G], [(0, 0), (0, 0), (0, 0), (0, 0), (0, 0)]),
  ([.C, .U, .U, .C, .G, .G], [(0, 0), (2, 2), (0, 0)]),
  ([.C, .U, .U, .U, .G, .G], [(0, 0), (2, 2), (0, 0)]),
  ([.A, .C, .A, .G, .U, .A, .C, .U], [(2, 0), (0, 0), (0, 0), (0, 0), (0, 2)]),
  ([.A, .C, .A, .G, .U, .G, .A, .U], [(0, 1), (0, 0), (1, 1), (0, 0), (1, 0)]),
  ([.A, .C, .A, .G, .U, .G, .C, .U], [(0, 1), (0, 0), (1, 1), (0, 0), (1, 0)]),
  ([.A, .C, .A, .G, .U, .G, .U, .U], [(0, 1), (0, 0), (1, 1), (0, 0), (1, 0)])]

instance decCoreOK (f : Nat → Base) (b a : Nat) : ∀ i j g, Decidable (coreOK f b a i j g)
  | i, j, [] => inferInstanceAs (Decidable (i = b ∧ j = a))
  | i, j, g :: gs =>
    have := decCoreOK f b a (i + 1 + g.1) (j - 1 - g.2) gs
    inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ coreOK f b a (i + 1 + g.1) (j - 1 - g.2) gs))

/-- The chain for a loop with the letters `s` (with the closing pair). -/
def gapsFor (s : List Base) : List (Nat × Nat) := (specialGaps.lookup s).getD []

/-- **Domain swap of the 22 special hairpin loops**, computed on two copies of the loop. -/
theorem special_gain : ∀ e ∈ Params.special, coreOK (chain e.1) (e.1.length - 1) e.1.length 0 (2 * e.1.length - 1) (gapsFor e.1) ∧
    duplexInit + coreE (chain e.1) 0 (2 * e.1.length - 1) (gapsFor e.1) - 2 * e.2 ≤ -60 := by decide +kernel

/-- Energies along a chain depend only on the letters of the two copies of the loop. -/
theorem core_transfer {F G : Nat → Base} {i c m : Nat} (hF : ∀ u, u ≤ m → F (i + u) = G u) (hF' : ∀ u, u ≤ m → F (c + u) = G (m + 1 + u)) :
    ∀ (gs : List (Nat × Nat)) (u v : Nat), v ≤ m → coreOK G m (m + 1) u (m + 1 + v) gs →
      coreOK F (i + m) c (i + u) (c + v) gs ∧ coreE F (i + u) (c + v) gs = coreE G u (m + 1 + v) gs
  | [], u, v, hv, h => by
    obtain ⟨h1, h2⟩ := h
    exact ⟨⟨by omega, by omega⟩, rfl⟩
  | g :: gs, u, v, hv, h => by
    obtain ⟨h1, h2, h3, h4⟩ := h
    rw [show m + 1 + v - 1 - g.2 = m + 1 + (v - 1 - g.2) by omega] at h3 h4
    have ih := core_transfer hF hF' gs (u + 1 + g.1) (v - 1 - g.2) (by omega) h4
    have p1 : i + u + 1 + g.1 = i + (u + 1 + g.1) := by omega
    have p2 : c + v - 1 - g.2 = c + (v - 1 - g.2) := by omega
    refine ⟨⟨by omega, by omega, ?_, ?_⟩, ?_⟩
    · rw [p1, p2, hF _ h1, hF' _ (by omega)]; exact h3
    · rw [p1, p2]; exact ih.1
    · simp only [coreE]
      rw [p1, p2, ih.2, show m + 1 + v - 1 - g.2 = m + 1 + (v - 1 - g.2) by omega]
      congr 1
      unfold interiorE
      rw [show i + (u + 1 + g.1) - (i + u + 1) = u + 1 + g.1 - (u + 1) by omega, show c + v - (c + (v - 1 - g.2) + 1) = m + 1 + v - (m + 1 + (v - 1 - g.2) + 1) by omega,
        show i + u + 1 = i + (u + 1) by omega, show c + v - 1 = c + (v - 1) by omega, show c + (v - 1 - g.2) + 1 = c + (v - 1 - g.2 + 1) by omega,
        show i + (u + 1 + g.1) - 1 = i + (u + g.1) by omega, hF u (by omega), hF' v hv, hF (u + 1 + g.1) h1, hF' (v - 1 - g.2) (by omega), hF (u + 1) (by omega), hF' (v - 1) (by omega),
        hF' (v - 1 - g.2 + 1) (by omega), hF (u + g.1) (by omega), show m + 1 + v - 1 = m + 1 + (v - 1) by omega, show m + 1 + (v - 1 - g.2) + 1 = m + 1 + (v - 1 - g.2 + 1) by omega,
        show u + 1 + g.1 - 1 = u + g.1 by omega]

/-! ## All hairpin loops -/

theorem lookup_mem {α β : Type} [BEq α] [LawfulBEq α] : ∀ {l : List (α × β)} {a : α} {b : β}, l.lookup a = some b → (a, b) ∈ l
  | [], _, _, h => by simp at h
  | e :: l, a, b, h => by
    simp only [List.lookup] at h
    split at h
    · rename_i he
      have he : a = e.1 := by simpa using he
      obtain rfl : e.2 = b := by simpa using h
      rw [he]; exact List.mem_cons_self ..
    · exact List.mem_cons_of_mem _ (lookup_mem h)

/-- The chain that is used for the hairpin loop with closing site `i` and content `d`. -/
def gaps (w : List Base) (i : Nat) (d : SS) : List (Nat × Nat) :=
  match special (site w) i (i + d.size + 1) with
  | some _ => gapsFor (letters (site w) (d.size + 2) i)
  | none => [(d.size, d.size)]

theorem site_letters' (f : Nat → Base) : ∀ c i u, u < c → site (letters f c i) u = f (i + u)
  | c + 1, i, 0, _ => rfl
  | c + 1, i, u + 1, h => by
    have := site_letters' f c (i + 1) u (by omega)
    rw [show i + (u + 1) = i + 1 + u by omega, ← this]; rfl

theorem length_letters' (f : Nat → Base) : ∀ c i, (letters f c i).length = c
  | 0, _ => rfl
  | c + 1, i => by simp only [letters, List.length_cons, length_letters' f c (i + 1)]

private theorem legal_symm {x y : Base} (h : legalGU x y = true) : legalGU y x = true := by revert h; cases x <;> cases y <;> decide

/-- **Every hairpin loop gains by the swap**, whatever its size and its letters. -/
theorem swap_gain {w : List Base} {i p : Nat} (hn : i + p + 1 < w.length) (hp : (full w).pair i (i + p + 1) = true) :
    GoodAt w (gaps w) (i, p) ∧ duplexInit + tipE w (gaps w) (i, p) ≤ -60 := by
  have hl : 3 ≤ p ∧ legalGU (site w i) (site w (i + p + 1)) = true := by
    simp only [loopsOf, Bool.and_eq_true, decide_eq_true_eq] at hp; exact ⟨by omega, hp.2⟩
  have fL : ∀ s, s < w.length → chain w s = site w s := fun s hs => chain_left hs
  have fR : ∀ s, chain w (w.length + s) = site w s := chain_right w
  unfold GoodAt tipE gaps
  simp only [size_dots]
  cases hs : special (site w) i (i + p + 1) with
  | none =>
    simp only
    have hh : hairpinE (site w) i (i + p + 1) = initiation Params.hairpin p +
        if p = 3 then terminal (ptype (site w i) (site w (i + p + 1))) else mismatch Params.mismatchH (ptype (site w i) (site w (i + p + 1))) (site w (i + 1)) (site w (i + p)) := by
      unfold hairpinE
      rw [hs]
      simp only
      rw [show i + p + 1 - (i + 1) = p by omega, show i + p + 1 - 1 = i + p by omega]
      by_cases h3 : p = 3
      · rw [ite_eq_left h3, ite_eq_left (by omega)]
      · rw [ite_eq_right h3, ite_eq_right (by omega)]
    refine ⟨⟨by omega, by omega, ?_, by omega, by omega⟩, ?_⟩
    · rw [show i + 1 + p = i + p + 1 by omega, show w.length + (i + p + 1) - 1 - p = w.length + i by omega, fL _ hn, fR]; exact legal_symm hl.2
    · have hc : coreE (chain w) i (w.length + (i + p + 1)) [(p, p)] =
          interiorT p p (ptype (site w i) (site w (i + p + 1))) (ptype (site w i) (site w (i + p + 1))) (site w (i + 1)) (site w (i + p)) (site w (i + 1)) (site w (i + p)) := by
        simp only [coreE]
        unfold interiorE
        rw [show i + 1 + p - (i + 1) = p by omega, show w.length + (i + p + 1) - 1 - p = w.length + i by omega, show w.length + (i + p + 1) - (w.length + i + 1) = p by omega,
          show w.length + (i + p + 1) - 1 = w.length + (i + p) by omega, show w.length + i + 1 = w.length + (i + 1) by omega, show i + 1 + p - 1 = i + p by omega,
          show i + 1 + p = i + p + 1 by omega, fL i (by omega), fR, fR, fL (i + p + 1) hn, fL (i + 1) (by omega), fR, fR, fL (i + p) (by omega)]
        omega
      have := plain_gain hl.1 (site w i) (site w (i + p + 1)) (site w (i + 1)) (site w (i + p)) hl.2
      rw [hc, hh]; omega
  | some e =>
    simp only
    obtain ⟨s, hsdef⟩ : ∃ s, s = letters (site w) (p + 2) i := ⟨_, rfl⟩
    have hmem : (s, e) ∈ Params.special := by
      unfold special at hs
      split at hs
      · rw [show i + p + 1 + 1 - i = p + 2 by omega, ← hsdef] at hs; exact lookup_mem hs
      · simp at hs
    have hlen : s.length = p + 2 := by rw [hsdef]; exact length_letters' _ _ _
    obtain ⟨g1, g2⟩ := special_gain _ hmem
    simp only [hlen] at g1 g2
    rw [show p + 2 - 1 = p + 1 by omega, show 2 * (p + 2) - 1 = p + 1 + 1 + (p + 1) by omega] at g1
    rw [show 2 * (p + 2) - 1 = p + 1 + 1 + (p + 1) by omega] at g2
    have cs : ∀ u, u ≤ p + 1 → site s u = site w (i + u) := fun u hu => by rw [hsdef]; exact site_letters' _ _ _ _ (by omega)
    have tr := core_transfer (F := chain w) (G := chain s) (i := i) (c := w.length + i) (m := p + 1)
      (fun u hu => by rw [fL _ (by omega), chain_left (by omega), cs u hu])
      (fun u hu => by rw [show w.length + i + u = w.length + (i + u) by omega, fR, show p + 1 + 1 + u = s.length + u by omega, chain_right, cs u hu])
      (gapsFor s) 0 (p + 1) (Nat.le_refl _) g1
    simp only [Nat.add_zero] at tr
    rw [show i + (p + 1) = i + p + 1 by omega, show w.length + i + (p + 1) = w.length + (i + p + 1) by omega] at tr
    have hh : hairpinE (site w) i (i + p + 1) = e := by unfold hairpinE; rw [hs]
    rw [← hsdef]
    refine ⟨tr.1, ?_⟩
    rw [tr.2, hh]; omega

/-! ## No word avoids its dimer -/

private theorem tip_pair {w : List Base} (z : SS) : ∀ i p, i + p + z.size + 1 < w.length → (full w).pair i (i + p + z.size + 1) = true → (full w).ok (i + 1 + p) z = true →
    (tip i p z).1 + (tip i p z).2 + 1 < w.length ∧ (full w).pair (tip i p z).1 ((tip i p z).1 + (tip i p z).2 + 1) = true := by
  induction z with
  | nil => intro i p h1 h2 _; simp only [SS.size, Nat.add_zero] at h1 h2; exact ⟨h1, h2⟩
  | dot r ih =>
    intro i p h1 h2 h3
    simp only [SS.size] at h1 h2
    exact ih i (p + 1) (by omega) (by rw [show i + (p + 1) + r.size + 1 = i + p + (r.size + 1) + 1 by omega]; exact h2) (by simpa [Loops.ok, show i + 1 + (p + 1) = i + 1 + p + 1 by omega] using h3)
  | arc y r ihy _ =>
    intro i p h1 _ h3
    simp only [SS.size] at h1
    simp only [Loops.ok, Bool.and_eq_true] at h3
    exact ihy (i + 1 + p) 0 (by omega) (by rw [Nat.add_zero]; exact h3.1.1) (by rw [Nat.add_zero]; exact h3.1.2)

private theorem tipTop_pair {w : List Base} (z : SS) : ∀ a, a + z.size = w.length → (full w).ok a z = true → z.tops a ≠ [] →
    (tipTop a z).1 + (tipTop a z).2 + 1 < w.length ∧ (full w).pair (tipTop a z).1 ((tipTop a z).1 + (tipTop a z).2 + 1) = true := by
  induction z with
  | nil => intro a _ _ h; simp [SS.tops] at h
  | dot r ih => intro a h1 h2 h3; simp only [SS.size] at h1; exact ih (a + 1) (by omega) (by simpa [Loops.ok] using h2) h3
  | arc x B _ _ =>
    intro a h1 h2 _
    simp only [SS.size] at h1
    simp only [Loops.ok, Bool.and_eq_true] at h2
    exact tip_pair x a 0 (by omega) (by rw [Nat.add_zero]; exact h2.1.1) (by rw [Nat.add_zero]; exact h2.1.2)

theorem tops_of_arcs (T : SS) : ∀ i, T.arcs i ≠ [] → T.tops i ≠ [] := by
  induction T with
  | nil => intro i h; simp [SS.arcs] at h
  | dot r ih => intro i h; exact ih (i + 1) h
  | arc x r _ _ => intro i _; simp [SS.tops]

/-- The swapped dimer of a structure. -/
def swapped (w : List Base) (T : SS) : SS := swapTop (gaps w) 0 T

/-- **Dimerisation is unavoidable at the standard concentration.**  For every word `w` and every structure `T` of `w` with at least one pair, two copies of `w` have a structure with
a pair between the strands whose energy is at least 60 dcal/mol below `2 E(T)`. -/
theorem always_dimer {w : List Base} {T : SS} (hT : Compat w T) (hp : T.arcs 0 ≠ []) :
    Intermolecular w (swapped w T) ∧ dimerEnergy w (swapped w T) + 60 ≤ 2 * energy w T := by
  have h1 := tops_of_arcs T 0 hp
  have hs : 0 + T.size = w.length := by rw [Nat.zero_add]; exact hT.1
  obtain ⟨t1, t2⟩ := tipTop_pair T 0 hs hT.2 h1
  obtain ⟨g1, g2⟩ := swap_gain t1 t2
  obtain ⟨h2, h3⟩ := swap_energy (gaps w) T 0 hs hT.2 h1 g1
  have e : (dots 0).append T = T := rfl
  rw [e] at h3
  refine ⟨h2, ?_⟩
  unfold swapped
  rw [h3]
  have g2' : duplexInit + tipE w (gaps w) (tipTop 0 T) ≤ -60 := g2
  omega

/-- **No anti-dimer design at 1 mol/l.**  If all structures with a pair between the strands cost at least `2 E(T) + gap`, and `T` has a pair, then `gap ≤ -60`.  A positive gap is
impossible for every word and every target with a pair. -/
theorem no_antidimer {w : List Base} {T : SS} {gap : Int} (hT : Compat w T) (hp : T.arcs 0 ≠ [])
    (h : ∀ S, Intermolecular w S → 2 * energy w T + gap ≤ dimerEnergy w S) : gap ≤ -60 := by
  obtain ⟨h1, h2⟩ := always_dimer hT hp
  have := h _ h1
  omega

end Frontiers
