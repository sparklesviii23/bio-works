/-
The isolated-pair gadgets do not exist in the Full Turner 2004 model.

* `loose_energy`: a structure without stacks and without the four smallest internal loops, whose multiloops have at most seven inner
  helices, has positive energy for **every** word.
* `designable_openings`: a target with `p` pairs that has a design has more than `p / 38` independent openings in the sense of `Variants.lean`.
* `gadget_collapse`: no line target with clusters of at least three sites has a design in the Full Turner 2004 model.
* `reduce_collapse`: the targets of the reduction in `rna-complexity` are line targets, so none of them has a design there, for satisfiable and for
  unsatisfiable formulas.  `gadget_contrast` puts this next to the equivalence that proves NP-completeness in the maximum-pair model: that reduction says
  nothing about the Turner model.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Unique
import Tier1.Ceiling
import Complexity.Main
namespace Tier1
open Turner (Base SS site legalGU)
open FullTurner

/-! ## Structures with positive energy -/

/-- Shapes of interior loops that never have negative energy. -/
def shapeOK (a b : Nat) : Bool := !(decide (a = b) && decide (a ≤ 2)) && !(decide (a + b = 3) && decide (1 ≤ a) && decide (1 ≤ b))

/-- The loop with the content `x`: no stack, no small internal loop, at most seven inner helices. -/
def loopOK (x : SS) : Bool :=
  match x.tops 0 with
  | [] => true
  | [(k, y)] => shapeOK k (x.size - (k + y.size + 2))
  | l => decide (l.length ≤ 7)

/-- All loops of the structure. -/
def loose : SS → Bool
  | .nil => true
  | .dot r => loose r
  | .arc x r => loopOK x && loose x && loose r

theorem shape_ge {a b : Nat} (h : shapeOK a b = true) : 0 ≤ low a b + asy a b := by
  have ha := asy_nonneg a b
  by_cases h6 : 6 ≤ a + b
  · have : low a b = ini (a + b) - 200 := by unfold low; rw [ite_eq_left h6]
    have := ini_ge h6; omega
  · have key : Turner.allFrom (fun a => Turner.allFrom (fun b => decide (6 ≤ a + b) || !shapeOK a b || decide (0 ≤ low a b + asy a b)) 6 0) 6 0 = true := by
      decide +kernel
    have := Turner.allFrom_spec (Turner.allFrom_spec key a (by omega) (by omega)) b (by omega) (by omega)
    simp only [Bool.or_eq_true, decide_eq_true_eq, h, Bool.not_true, Bool.false_eq_true, or_false] at this
    omega

/-- Moving a structure moves its outermost pairs. -/
theorem tops_shift (S : SS) : ∀ i j, S.tops (i + j) = (S.tops i).map fun p => (p.1 + j, p.2) := by
  induction S with
  | nil => intro i j; rfl
  | dot r ih => intro i j; simp only [SS.tops]; rw [show i + j + 1 = i + 1 + j by omega, ih]
  | arc x r _ ih =>
    intro i j
    simp only [SS.tops, List.map_cons]
    rw [show i + j + x.size + 2 = i + x.size + 2 + j by omega, ih]

theorem loose_tops (S : SS) : ∀ i, loose S = true → ∀ p ∈ S.tops i, loopOK p.2 = true ∧ loose p.2 = true := by
  induction S with
  | nil => intro i _ p hp; simp [SS.tops] at hp
  | dot r ih => intro i h p hp; exact ih (i + 1) h p hp
  | arc x r _ ih =>
    intro i h p hp
    simp only [loose, Bool.and_eq_true] at h
    simp only [SS.tops, List.mem_cons] at hp
    rcases hp with rfl | hp
    · exact h.1
    · exact ih _ h.2 p hp

/-- Energy in a surrounding loop as a sum over the outermost pairs. -/
theorem forestE_tops {L : Loops} {c : Ctx} (h : c.u = 0) (S : SS) : ∀ i, L.forestE c i S =
    ((S.tops i).map fun q => c.br q.1 (q.1 + q.2.size + 1) + L.arcE q.1 q.2).sum := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [Loops.forestE, SS.tops, ih, h, zero_add]
  | arc x r _ ih => intro i; simp only [Loops.forestE, SS.tops, List.map_cons, List.sum_cons, ih]

private theorem sum_ge {α : Type} (f : α → Int) (c : Int) : ∀ l : List α, (∀ a ∈ l, c ≤ f a) → c * l.length ≤ (l.map f).sum
  | [], _ => by simp
  | a :: l, h => by
    have h1 := h a (by simp)
    have h2 := sum_ge f c l fun b hb => h b (by simp [hb])
    simp only [List.length_cons, List.map_cons, List.sum_cons]
    push_cast; rw [mul_add, mul_one]; omega

section Energy
variable {w : List Base}

/-- Every pair of a loose structure, with everything inside it, has energy at least 180. -/
theorem loose_arc : ∀ (s : Nat) (x : SS) (i : Nat), x.size ≤ s → loopOK x = true → loose x = true →
    (full w).pair i (i + x.size + 1) = true → (full w).ok (i + 1) x = true → 180 ≤ (full w).arcE i x := by
  intro s
  induction s with
  | zero =>
    intro x i hs _ _ hp _
    obtain ⟨h4, _⟩ := pair_iff.1 hp
    omega
  | succ s ih =>
    intro x i hs hl hlo hp hok
    obtain ⟨h4, hpp⟩ := pair_iff.1 hp
    have hsh : x.tops (i + 1) = (x.tops 0).map fun p => (p.1 + (i + 1), p.2) := by
      rw [← tops_shift x 0 (i + 1), Nat.zero_add]
    have hsub : ∀ p ∈ x.tops (i + 1), 180 ≤ (full w).arcE p.1 p.2 ∧
        legalGU (site w p.1) (site w (p.1 + p.2.size + 1)) = true := by
      intro p hm
      obtain ⟨a1, a2⟩ := (full w).ok_tops x _ hok p.1 p.2 hm
      obtain ⟨b1, b2⟩ := loose_tops x (i + 1) hlo p hm
      have hr := x.tops_range _ _ _ hm
      exact ⟨ih p.2 p.1 (by omega) b1 b2 a1 a2, (pair_iff.1 a1).2⟩
    match ht : x.tops (i + 1) with
    | [] =>
      rw [(full w).arcE_hairpin ht]
      have h1 := (hairpin_bound (f := site w) h4 hpp).1
      have h2 := weak_le (ptype (site w i) (site w (i + x.size + 1)))
      show 180 ≤ hairpinE (site w) i (i + x.size + 1)
      omega
    | [(k, y)] =>
      rw [(full w).arcE_interior ht]
      have hm : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hr := x.tops_range _ _ _ hm
      obtain ⟨c1, c2⟩ := hsub _ hm
      have c1 : 180 ≤ (full w).arcE k y := c1
      have c2 : legalGU (site w k) (site w (k + y.size + 1)) = true := c2
      have h0 : shapeOK (k - (i + 1)) (i + x.size + 1 - (k + y.size + 1 + 1)) = true := by
        rw [ht] at hsh
        match h0 : x.tops 0, hsh with
        | [(k0, y0)], hsh =>
          simp only [List.map_cons, List.map_nil, List.cons.injEq, Prod.mk.injEq, and_true] at hsh
          obtain ⟨e1, e2⟩ := hsh
          unfold loopOK at hl
          rw [h0] at hl
          simp only at hl
          subst e2
          rw [show k - (i + 1) = k0 by omega, show i + x.size + 1 - (k + y.size + 1 + 1) = x.size - (k0 + y.size + 2) by omega]
          exact hl
      have h1 := shape_ge h0
      have h2 := inter_ge hpp (legal_swap c2) (k - (i + 1)) (i + x.size + 1 - (k + y.size + 1 + 1)) (site w (i + 1))
        (site w (i + x.size + 1 - 1)) (site w (k + y.size + 1 + 1)) (site w (k - 1))
      have w1 := weak_nonneg (ptype (site w i) (site w (i + x.size + 1)))
      have w2 := weak_nonneg (ptype (site w (k + y.size + 1)) (site w k))
      have h3 : 0 ≤ interiorE (site w) i (i + x.size + 1) k (k + y.size + 1) := by unfold interiorE; omega
      show 180 ≤ interiorE (site w) i (i + x.size + 1) k (k + y.size + 1) + _
      omega
    | a :: b :: t =>
      have hl2 : 2 ≤ (x.tops (i + 1)).length := by rw [ht]; simp
      rw [(full w).arcE_multi hl2, forestE_tops (by rfl)]
      have hlen : (x.tops (i + 1)).length ≤ 7 := by
        rw [hsh, List.length_map]
        rw [hsh, List.length_map] at hl2
        unfold loopOK at hl
        match h0 : x.tops 0 with
        | [] => simp
        | [_] => simp
        | a :: b :: t => rw [h0] at hl; simpa using hl
      have hs := sum_ge (fun q : Nat × SS => (full w).mlCtx.br q.1 (q.1 + q.2.size + 1) + (full w).arcE q.1 q.2) (-70)
        (x.tops (i + 1)) (by
          intro q hq
          obtain ⟨c1, c2⟩ := hsub q hq
          have h1 := D.stem_ge (d2 := true) c2 (site w (q.1 - 1)) (site w (q.1 + q.2.size + 1 + 1))
          have h2 := weak_nonneg (ptype (site w q.1) (site w (q.1 + q.2.size + 1)))
          show -70 ≤ stemE true _ (site w (q.1 - 1)) (site w (q.1 + q.2.size + 1 + 1)) + _
          omega)
      have h5 := D.stem_ge (d2 := true) (legal_swap hpp) (site w (i + x.size + 1 - 1)) (site w (i + 1))
      have h6 := weak_nonneg (ptype (site w (i + x.size + 1)) (site w i))
      have e : (full w).mlClose i (i + x.size + 1) = 930 + stemE true (ptype (site w (i + x.size + 1)) (site w i))
        (site w (i + x.size + 1 - 1)) (site w (i + 1)) := rfl
      rw [e]; omega

/-- **Positive energy for every word.** -/
theorem loose_energy {T : SS} (h : loose T = true) (hne : T.tops 0 ≠ []) (hT : Compat w T) : 10 ≤ energy w T := by
  rw [energy, Loops.energy_forest, forestE_tops (by rfl)]
  have hs := sum_ge (fun q : Nat × SS => (full w).extCtx.br q.1 (q.1 + q.2.size + 1) + (full w).arcE q.1 q.2) 10 (T.tops 0) (by
    intro q hq
    obtain ⟨a1, a2⟩ := (full w).ok_tops T 0 hT.2 q.1 q.2 hq
    obtain ⟨b1, b2⟩ := loose_tops T 0 h q hq
    obtain ⟨_, hp⟩ := pair_iff.1 a1
    have h1 := loose_arc q.2.size q.2 q.1 le_rfl b1 b2 a1 a2
    have h2 := D.ext_ge hp w.length q.1 (q.1 + q.2.size + 1) (site w) rfl rfl
    have h3 := weak_nonneg (ptype (site w q.1) (site w (q.1 + q.2.size + 1)))
    show 10 ≤ extE true w.length (site w) q.1 (q.1 + q.2.size + 1) + _
    omega)
  have : 1 ≤ (T.tops 0).length := List.length_pos_iff.2 hne
  omega

end Energy

/-- **Loose structures are undesignable**: the open chain is better for every word. -/
theorem loose_undesignable {T : SS} (h : loose T = true) (hne : T.tops 0 ≠ []) : ¬ Designable T := by
  rintro ⟨w, gap, hg, hT, hu⟩
  have h1 := loose_energy h hne hT
  have hd : dots w.length ≠ T := by rintro rfl; simp at hne
  have h2 := hu _ (compat_dots w) hd
  have e : (full w).energy (dots w.length) = 0 := by
    rw [Loops.energy_forest, forestE_dots]; exact zero_mul _
  have h1 : 10 ≤ (full w).energy T := h1
  omega

/-- **Designable targets have many openings**: more than `p / 38` places where a pair between two neighbouring loops can be opened. -/
theorem designable_openings {T : SS} (hd : Designable T) (hp : 0 < T.pairs) : T.pairs < 38 * openings T := by
  obtain ⟨w, gap, hg, hT, hu⟩ := hd
  have hne : dots w.length ≠ T := by
    rintro rfl; rw [D.pairs_dots] at hp; omega
  have h1 := hu _ (compat_dots w) hne
  have e : (full w).energy (dots w.length) = 0 := by
    rw [Loops.energy_forest, forestE_dots]; exact zero_mul _
  have h2 : 22 * (T.pairs : Int) - 816 * openings T ≤ (full w).energy T := energy_ge w hT
  omega

/-! ## The targets of the combinatorial reduction -/

open RNAComplexity (FT Ln LLn Par Br Alt fr hp whole tgt)

/-- The tree of a target as a secondary structure. -/
def ofFT : FT → SS
  | .nil => .nil
  | .dot r => .dot (ofFT r)
  | .node _ c r => .arc (ofFT c) (ofFT r)

/-- The symbols of dot-bracket strings. -/
def brChar : Br → Char
  | .op => '('
  | .cl => ')'
  | .dot => '.'

theorem render_ofFT (t : FT) : (ofFT t).render = t.str.map brChar := by
  induction t with
  | nil => rfl
  | dot r ih => simp [ofFT, SS.render, FT.str, brChar, ih]
  | node x c r ihc ihr => simp [ofFT, SS.render, FT.str, brChar, ihc, ihr]

theorem ofFT_dots (n : Nat) (r : FT) : ofFT (.dots n r) = (dots n).append (ofFT r) := by
  induction n with
  | zero => rfl
  | succ n ih => show SS.dot (ofFT (.dots n r)) = _; rw [ih]; rfl

theorem loose_append (S T : SS) : loose (S.append T) = (loose S && loose T) := by
  induction S with
  | nil => simp [SS.append, loose]
  | dot r ih => simpa [SS.append, loose] using ih
  | arc x r _ ih => simp [SS.append, loose, ih, Bool.and_assoc]

@[simp] theorem loose_dots : ∀ n, loose (dots n) = true
  | 0 => rfl
  | n + 1 => loose_dots n

/-- Number of outermost pairs. -/
def width (S : SS) : Nat := (S.tops 0).length

theorem width_tops (S : SS) (i : Nat) : (S.tops i).length = width S := tops_length S i 0

/-- A loop with a number of inner helices between two and seven. -/
theorem loopOK_multi {x : SS} (h1 : 2 ≤ width x) (h2 : width x ≤ 7) : loopOK x = true := by
  unfold loopOK
  unfold width at h1 h2
  match h : x.tops 0 with
  | [] => rfl
  | [_] => rw [h] at h1; simp at h1
  | a :: b :: t => rw [h] at h2; simpa using h2

section Lines
variable {P : Par}

/-- One pair at the front of a structure. -/
theorem width_arc (x r : SS) : width (.arc x r) = width r + 1 := by
  unfold width; simp only [SS.tops, List.length_cons]; rw [tops_length r _ 0]

theorem width_hp (z : RNA.Nucleotide) (k : FT) : width (ofFT (hp P z k)) ≤ width (ofFT k) + 1 ∧ width (ofFT k) ≤ width (ofFT (hp P z k)) := by
  unfold hp; split
  · rw [ofFT, width_arc]; omega
  · omega

theorem loose_hp (z : RNA.Nucleotide) (k : FT) (h : loose (ofFT k) = true) : loose (ofFT (hp P z k)) = true := by
  unfold hp; split
  · have e : ofFT (.dots P.l .nil) = dots P.l := by rw [ofFT_dots]; exact append_nil _
    simp only [ofFT, loose, e, loose_dots, h, Bool.and_true]
    unfold loopOK; simp
  · exact h

/-- A line that starts with a pair has exactly one outermost pair. -/
theorem width_fr_dot (x : RNA.Nucleotide) (R : LLn) (k : FT) : width (ofFT (fr P x (.dot R) k)) = width (ofFT k) + 1 := by
  rw [fr, ofFT, width_arc]

/-- **All loops of a line are loose**, if clusters have at least three sites. -/
theorem loose_fr (hl : 3 ≤ P.l) : ∀ (L : LLn), Alt L.erase → ∀ (x : RNA.Nucleotide) (k : FT), loose (ofFT k) = true →
    loose (ofFT (fr P x L k)) = true := by
  intro L
  induction L with
  | nil => intro _ x k hk; exact hk
  | dot R ih =>
    intro hA x k hk
    have hR := ih hA.dot_inv x (.dots (R.rc P) .nil) (by rw [ofFT_dots, loose_append]; simp [ofFT, loose])
    rw [fr, ofFT]
    have hc : loose (ofFT (.dots P.l (fr P x R (.dots (R.rc P) .nil)))) = true := by
      rw [ofFT_dots, loose_append, loose_dots, hR]; rfl
    have hloop : loopOK (ofFT (.dots P.l (fr P x R (.dots (R.rc P) .nil)))) = true := by
      rw [ofFT_dots]
      unfold loopOK
      have hw : (((dots P.l).append (ofFT (fr P x R (.dots (R.rc P) .nil)))).tops 0) =
          (ofFT (fr P x R (.dots (R.rc P) .nil))).tops P.l := by
        rw [tops_append]; simp
      rw [hw]
      have hd : ∀ i, (ofFT (.dots (R.rc P) .nil)).tops i = [] := by
        intro i; rw [ofFT_dots, tops_append]; simp [ofFT, SS.tops]
      have one : ∀ (c : SS) (s : Nat), shapeOK P.l s = true := by
        intro _ s
        unfold shapeOK
        simp only [Bool.and_eq_true, Bool.not_eq_true', Bool.and_eq_false_iff, decide_eq_false_iff_not]
        omega
      cases R with
      | nil => rw [fr, hd]
      | dot R' =>
        rw [fr, ofFT]
        simp only [SS.tops, hd]
        exact one .nil _
      | br o s u d R' =>
        rw [fr, ofFT]
        simp only [SS.tops, hd]
        exact one .nil _
    simp only [loose, hc, hloop, hk, Bool.and_self]
  | br o s u d R ihu ihd ihR =>
    intro hA x k hk
    cases hue : u with
    | nil => rw [hue] at hA; simp only [LLn.erase] at hA; cases hA
    | br _ _ _ _ _ => rw [hue] at hA; simp only [LLn.erase] at hA; cases hA
    | dot u' =>
    cases hde : d with
    | nil => rw [hue, hde] at hA; simp only [LLn.erase] at hA; cases hA
    | br _ _ _ _ _ => rw [hue, hde] at hA; simp only [LLn.erase] at hA; cases hA
    | dot d' =>
    cases hRe : R with
    | nil => rw [hue, hde, hRe] at hA; simp only [LLn.erase] at hA; cases hA
    | br _ _ _ _ _ => rw [hue, hde, hRe] at hA; simp only [LLn.erase] at hA; cases hA
    | dot R' =>
    rw [hue, hde, hRe] at hA
    simp only [LLn.erase] at hA
    obtain ⟨a1, a2, a3⟩ : Alt (.dot u'.erase) ∧ Alt (.dot d'.erase) ∧ Alt (.dot R'.erase) := by cases hA; exact ⟨by assumption, by assumption, by assumption⟩
    rw [hue] at ihu; rw [hde] at ihd; rw [hRe] at ihR
    -- the inside of the bridge
    have b1 : loose (ofFT (hp P (RNAComplexity.dir x s).comp .nil)) = true := loose_hp _ _ rfl
    have b2 := ihd a2 (RNAComplexity.dir x s).comp _ b1
    have b3 := ihu a1 (RNAComplexity.dir x s) _ b2
    have b4 := loose_hp (P := P) (RNAComplexity.dir x s) _ b3
    have w1 := width_hp (P := P) (RNAComplexity.dir x s).comp .nil
    have w2 := width_fr_dot (P := P) (RNAComplexity.dir x s).comp d' (hp P (RNAComplexity.dir x s).comp .nil)
    have w3 := width_fr_dot (P := P) (RNAComplexity.dir x s) u' (fr P (RNAComplexity.dir x s).comp (.dot d') (hp P (RNAComplexity.dir x s).comp .nil))
    have w4 := width_hp (P := P) (RNAComplexity.dir x s) (fr P (RNAComplexity.dir x s) (.dot u') (fr P (RNAComplexity.dir x s).comp (.dot d')
      (hp P (RNAComplexity.dir x s).comp .nil)))
    have w0 : width (ofFT .nil) = 0 := rfl
    have b5 := loopOK_multi (x := ofFT (hp P (RNAComplexity.dir x s) (fr P (RNAComplexity.dir x s) (.dot u') (fr P (RNAComplexity.dir x s).comp (.dot d')
      (hp P (RNAComplexity.dir x s).comp .nil))))) (by omega) (by omega)
    -- the loop around the bridge
    have c1 := ihR a3 x .nil rfl
    have c2 := loose_hp (P := P) x _ c1
    have v1 := width_fr_dot (P := P) x R' .nil
    have v2 := width_hp (P := P) x (fr P x (.dot R') .nil)
    have c3 : loose (ofFT (.node (RNAComplexity.bl o) (hp P (RNAComplexity.dir x s) (fr P (RNAComplexity.dir x s) (.dot u')
        (fr P (RNAComplexity.dir x s).comp (.dot d') (hp P (RNAComplexity.dir x s).comp .nil)))) (hp P x (fr P x (.dot R') .nil)))) = true := by
      rw [ofFT]; simp only [loose, b5, b4, c2, Bool.and_self]
    have c4 := loose_hp (P := P) x.comp _ c3
    have v3 := width_hp (P := P) x.comp (.node (RNAComplexity.bl o) (hp P (RNAComplexity.dir x s) (fr P (RNAComplexity.dir x s) (.dot u')
        (fr P (RNAComplexity.dir x s).comp (.dot d') (hp P (RNAComplexity.dir x s).comp .nil)))) (hp P x (fr P x (.dot R') .nil)))
    have v4 : width (ofFT (.node (RNAComplexity.bl o) (hp P (RNAComplexity.dir x s) (fr P (RNAComplexity.dir x s) (.dot u')
        (fr P (RNAComplexity.dir x s).comp (.dot d') (hp P (RNAComplexity.dir x s).comp .nil)))) (hp P x (fr P x (.dot R') .nil)))) =
        width (ofFT (hp P x (fr P x (.dot R') .nil))) + 1 := by rw [ofFT, width_arc]
    have c5 := loopOK_multi (x := ofFT (hp P x.comp (.node (RNAComplexity.bl o) (hp P (RNAComplexity.dir x s) (fr P (RNAComplexity.dir x s) (.dot u')
        (fr P (RNAComplexity.dir x s).comp (.dot d') (hp P (RNAComplexity.dir x s).comp .nil)))) (hp P x (fr P x (.dot R') .nil))))) (by omega) (by omega)
    rw [fr, ofFT]
    simp only [loose, c4, c5, hk, Bool.and_self]

end Lines

/-- **The gadgets of the maximum-pair models do not exist in the Full Turner 2004 model**: no line target with clusters of at least three
sites is designable.  This covers the targets of all not-all-equal formulas, satisfiable or not, for `θ = 0` and for every `θ ≥ 1`. -/
theorem gadget_collapse {P : Par} (hl : 3 ≤ P.l) {R : Ln} (hA : Alt (.dot R)) : ¬ TurnerYes ((tgt P (.dot R)).map brChar) := by
  rintro ⟨T, hT, hd⟩
  have e : T = ofFT (whole P .C (Ln.dot R).lab) := by
    refine Turner.render_injective ?_
    rw [hT, render_ofFT]; rfl
  have hA' : Alt (Ln.dot R).lab.erase := by rw [Ln.erase_lab]; exact hA
  have h1 : loose T = true := by
    rw [e, whole, ofFT_dots, loose_append, loose_dots, loose_fr hl _ hA' _ _ rfl]; rfl
  refine loose_undesignable h1 ?_ hd
  rw [e, whole, ofFT_dots, tops_append]
  simp [Ln.lab, fr, ofFT, SS.tops]

/-- **The reduction of `rna-complexity` has only undesignable targets in the Full Turner 2004 model**, for every formula. -/
theorem reduce_collapse {P : Par} (hl : 3 ≤ P.l) (φ : RNAComplexity.NAE3) : ¬ TurnerYes ((RNAComplexity.reduce P 0 φ).map brChar) := by
  obtain ⟨R, hR⟩ := φ.spine_dot
  have e : RNAComplexity.reduce P 0 φ = tgt P (.dot R) := by rw [← hR, RNAComplexity.tgt_sl]; rfl
  rw [e]
  exact gadget_collapse hl (by rw [← hR]; exact φ.alt_spine)

/-- **Maximum-pair model against Turner model**: for every formula, the target with minimum span `θ` is designable in the Watson-Crick model exactly if
the formula is satisfiable, and it is never designable in the Full Turner 2004 model. -/
theorem gadget_contrast (θ : ℕ) (hθ : 1 ≤ θ) (φ : RNAComplexity.NAE3) :
    (φ.Sat ↔ RNAComplexity.Yes (RNAComplexity.free (RNAComplexity.wc θ)) (RNAComplexity.reduce (RNAComplexity.Pθ θ) 0 φ)) ∧
    ¬ TurnerYes ((RNAComplexity.reduce (RNAComplexity.Pθ θ) 0 φ).map brChar) :=
  ⟨RNAComplexity.nae_hairpin θ hθ φ, reduce_collapse (by show 3 ≤ RNAComplexity.clen θ (θ + 3); unfold RNAComplexity.clen; nlinarith) φ⟩

/-- The same for the targets of isolated pairs (`θ = 0`). -/
theorem gadget_contrast_zero (φ : RNAComplexity.NAE3) :
    (φ.Sat ↔ RNAComplexity.Yes (RNAComplexity.free (RNAComplexity.wc 0)) (RNAComplexity.reduce RNAComplexity.P0 0 φ)) ∧
    ¬ TurnerYes ((RNAComplexity.reduce RNAComplexity.P0 0 φ).map brChar) :=
  ⟨RNAComplexity.nae_wc φ, reduce_collapse (by decide) φ⟩

end Tier1
