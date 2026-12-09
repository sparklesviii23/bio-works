/-
Decision-tree certificates for H-type pseudoknots without a design.

As in `FullTurner/Refute.lean`, a tree splits on the letters of target pairs and of single sites, and every leaf names a rival that is compatible with all words
reaching the leaf and costs at most as much as the target on all of them.  Rivals and target may contain H-type pseudoknots: their energy is a constant, a list of
loop terms, and a list of helix ends with terminal penalties (`pkEnergy_terms`).
Author: Pomirleanu Vlad-Andrei
-/
import Pseudoknots.PKTurner
import Switches.PairRefute
namespace Pseudoknots
open Turner (Base SS site legalGU Item Tree cancel)
open FullTurner
open Switches (costs_bound)

/-! ## The energy as a list of terms -/

/-- The stacks of a stem. -/
def stackItems : Nat → Nat → Nat → List Item
  | 0, _, _ => []
  | 1, _, _ => []
  | m + 2, i, j => .interior i j (i + 1) (j - 1) :: stackItems (m + 1) (i + 1) (j - 1)

namespace PS
/-- Loop terms. -/
def items : Nat → PS → List Item
  | _, nil => []
  | i, dot r => items (i + 1) r
  | i, arc x r => .ext i (i + x.size + 1) :: (SS.loopItems i x ++ (x.arcItems (i + 1) ++ items (i + x.size + 2) r))
  | i, knot k r => stackItems k.a i (k.e i) ++ (stackItems k.b (k.s i) (k.j i) ++ items (i + k.size) r)

/-- The ends of the stems of pseudoknots. -/
def ends : Nat → PS → List (Nat × Nat)
  | _, nil => []
  | i, dot r => ends (i + 1) r
  | i, arc x r => ends (i + x.size + 2) r
  | i, knot k r => (i, k.e i) :: (i + (k.a - 1), k.e i - (k.a - 1)) :: (k.s i, k.j i) :: (k.s i + (k.b - 1), k.j i - (k.b - 1)) :: ends (i + k.size) r

/-- The part of the energy that does not depend on letters. -/
def const : PS → Int
  | nil => 0
  | dot r => const r
  | arc _ r => const r
  | knot k r => beta₁ + 2 * beta₂ + beta₃ * Int.ofNat (k.l₁ + k.l₂ + k.l₃) + const r

/-- Both stems of every pseudoknot have at least one pair. -/
def proper : PS → Bool
  | nil => true
  | dot r => proper r
  | arc _ r => proper r
  | knot k r => Nat.ble 1 k.a && Nat.ble 1 k.b && proper r
end PS

/-- Sum of terminal penalties. -/
def endsE (f : Nat → Base) : List (Nat × Nat) → Int
  | [] => 0
  | p :: l => terminal (ptype (f p.1) (f p.2)) + endsE f l

theorem endsE_append (f : Nat → Base) (a b : List (Nat × Nat)) : endsE f (a ++ b) = endsE f a + endsE f b := by
  induction a with
  | nil => simp [endsE]
  | cons p a ih => simp only [List.cons_append, endsE, ih]; omega

section
variable (w : List Base)

theorem total_stack : ∀ m i j, total true w.length (site w) (stackItems m i j) = (pkFull w).stackE m i j
  | 0, _, _ => rfl
  | 1, _, _ => rfl
  | m + 2, i, j => by simp only [stackItems, total, total_stack (m + 1), KLoops.stackE]; rfl

/-- **The energy of a structure with pseudoknots as a sum of terms.** -/
theorem forest_terms (S : PS) : ∀ i, (pkFull w).forestPK i S = S.const + total true w.length (site w) (S.items i) + endsE (site w) (S.ends i) := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r ih =>
    intro i
    have e1 : total true w.length (site w) (SS.loopItems i x) = (full w).loop i x := total_loopItems true w i x
    have e2 : total true w.length (site w) (x.arcItems (i + 1)) = (full w).loops (i + 1) x := total_arcItems true w x (i + 1)
    have e3 : (pkFull w).arcE i x = (full w).loop i x + (full w).loops (i + 1) x := rfl
    have e4 : evalF true w.length (site w) (.ext i (i + x.size + 1)) = (pkFull w).ext i (i + x.size + 1) := rfl
    simp only [KLoops.forestPK, PS.const, PS.items, PS.ends, total, total_append, ih, e1, e2, e3, e4]
    omega
  | knot k r ih =>
    intro i
    have e1 : ∀ i j, (pkFull w).term i j = terminal (ptype (site w i) (site w j)) := fun _ _ => rfl
    have e2 : (pkFull w).knotInit = beta₁ + 2 * beta₂ := rfl
    have e3 : (pkFull w).knotUnp = beta₃ := rfl
    simp only [KLoops.forestPK, PS.const, PS.items, PS.ends, total_append, total_stack, ih, KLoops.knotE, KLoops.stemE, endsE, e1, e2, e3]
    omega

theorem pkEnergy_terms (S : PS) : pkEnergy w S = S.const + total true w.length (site w) (S.items 0) + endsE (site w) (S.ends 0) := forest_terms w S 0

theorem mem_stemArcs {m i j : Nat} {p : Nat × Nat} : p ∈ stemArcs m i j ↔ ∃ t, t < m ∧ p = (i + t, j - t) := by
  induction m generalizing i j with
  | zero => simp [stemArcs]
  | succ m ih =>
    simp only [stemArcs, List.mem_cons, ih]
    constructor
    · rintro (rfl | ⟨t, ht, rfl⟩)
      · exact ⟨0, by omega, by simp⟩
      · exact ⟨t + 1, by omega, by rw [show i + 1 + t = i + (t + 1) by omega, show j - 1 - t = j - (t + 1) by omega]⟩
    · rintro ⟨t, ht, rfl⟩
      cases t with
      | zero => exact Or.inl (by simp)
      | succ t => exact Or.inr ⟨t, by omega, by rw [show i + 1 + t = i + (t + 1) by omega, show j - 1 - t = j - (t + 1) by omega]⟩

/-- A structure is compatible with the word if its pairs are legal and at distance at least 4. -/
theorem okPK_iff (S : PS) : ∀ i, (pkFull w).okPK i S = true ↔
    S.proper = true ∧ ∀ p ∈ S.arcs i, p.1 + 4 ≤ p.2 ∧ legalGU (site w p.1) (site w p.2) = true := by
  induction S with
  | nil => intro i; simp [KLoops.okPK, PS.arcs, PS.proper]
  | dot r ih => intro i; simpa [KLoops.okPK, PS.arcs, PS.proper] using ih (i + 1)
  | arc x r ih =>
    intro i
    have e : (pkFull w).ok (i + 1) x = true ↔ _ := ok_iff_arcs true w x (i + 1)
    simp only [KLoops.okPK, PS.arcs, PS.proper, Bool.and_eq_true, ih, e, List.mem_cons, List.mem_append, pair_pk]
    constructor
    · rintro ⟨⟨h1, h2⟩, h3, h4⟩
      refine ⟨h3, ?_⟩
      rintro p (rfl | hp | hp)
      · exact h1
      · exact h2 p hp
      · exact h4 p hp
    · rintro ⟨h3, h⟩
      exact ⟨⟨h _ (Or.inl rfl), fun p hp => h p (Or.inr (Or.inl hp))⟩, h3, fun p hp => h p (Or.inr (Or.inr hp))⟩
  | knot k r ih =>
    intro i
    have e : ∀ m i j, (pkFull w).stemOK m i j = true ↔ ∀ p ∈ stemArcs m i j, p.1 + 4 ≤ p.2 ∧ legalGU (site w p.1) (site w p.2) = true := by
      intro m i j
      rw [KLoops.stemOK_iff]
      constructor
      · intro h p hp
        obtain ⟨t, ht, rfl⟩ := mem_stemArcs.1 hp
        exact pair_pk.1 (h t ht)
      · exact fun h t ht => pair_pk.2 (h _ (mem_stemArcs.2 ⟨t, ht, rfl⟩))
    simp only [KLoops.okPK, KLoops.knotOK, PS.arcs, PS.proper, Bool.and_eq_true, ih, e, List.mem_append]
    constructor
    · rintro ⟨⟨⟨h1, h2⟩, h3⟩, h4, h5⟩
      refine ⟨⟨h1, h4⟩, ?_⟩
      rintro p (hp | hp | hp)
      · exact h2 p hp
      · exact h3 p hp
      · exact h5 p hp
    · rintro ⟨⟨h1, h4⟩, h⟩
      exact ⟨⟨⟨h1, fun p hp => h p (Or.inl hp)⟩, fun p hp => h p (Or.inr (Or.inl hp))⟩, h4, fun p hp => h p (Or.inr (Or.inr hp))⟩
end

/-! ## Helix ends with open letters -/

/-- Remove common entries from two lists of pairs. -/
def cancelEnds : List (Nat × Nat) → List (Nat × Nat) → List (Nat × Nat) × List (Nat × Nat)
  | [], b => ([], b)
  | t :: a, b => if b.contains t then cancelEnds a (b.erase t) else ((t :: (cancelEnds a b).1), (cancelEnds a b).2)

theorem endsE_erase (f : Nat → Base) {t : Nat × Nat} : ∀ {b : List (Nat × Nat)}, t ∈ b → endsE f b = terminal (ptype (f t.1) (f t.2)) + endsE f (b.erase t)
  | [], h => by simp at h
  | s :: b, h => by
    by_cases hs : s = t
    · subst hs; simp [endsE]
    · have hb : t ∈ b := by
        rcases List.mem_cons.mp h with rfl | h
        · exact absurd rfl hs
        · exact h
      have := endsE_erase f hb
      rw [List.erase_cons_tail (by simpa using hs)]
      simp only [endsE]; omega

theorem endsE_cancel (f : Nat → Base) : ∀ a b : List (Nat × Nat), endsE f a - endsE f b = endsE f (cancelEnds a b).1 - endsE f (cancelEnds a b).2
  | [], b => by simp [cancelEnds, endsE]
  | t :: a, b => by
    unfold cancelEnds
    split
    · rename_i h
      have h1 := endsE_erase f (t := t) (b := b) (by simpa using h)
      have h2 := endsE_cancel f a (b.erase t)
      simp only [endsE]; omega
    · have h2 := endsE_cancel f a b
      simp only [endsE]; omega

theorem terminal_range (t : Nat) : 0 ≤ terminal t ∧ terminal t ≤ 50 := by unfold terminal Params.terminalAU; split <;> decide

/-- Upper (`50`) or lower (`0`) bound for a terminal penalty; the exact value if both letters are decided. -/
def endB (open_ : Int) (a : Nat) (p : Nat × Nat) : Int := if decided a p.1 && decided a p.2 then terminal (ptype (fill a p.1) (fill a p.2)) else open_

def endsB (open_ : Int) (a : Nat) : List (Nat × Nat) → Int
  | [] => 0
  | p :: l => endB open_ a p + endsB open_ a l

theorem endsB_spec {a : Nat} {w : List Base} (ha : Agrees a w) : ∀ l, endsE (site w) l ≤ endsB 50 a l ∧ endsB 0 a l ≤ endsE (site w) l
  | [] => by simp [endsE, endsB]
  | p :: l => by
    have ih := endsB_spec ha l
    have hr := terminal_range (ptype (site w p.1) (site w p.2))
    simp only [endsE, endsB, endB]
    split
    · rename_i h
      simp only [Bool.and_eq_true] at h
      rw [← ha.eq h.1, ← ha.eq h.2]; omega
    · omega

/-! ## Rivals and trees -/

/-- A rival with its new pairs and the terms that do not cancel against the target. -/
structure KRival where
  S : PS
  new : List (Nat × Nat)
  gain : List Item
  loss : List Item
  endsGain : List (Nat × Nat)
  endsLoss : List (Nat × Nat)

/-- The data of a rival are correct. -/
def krivalOK (T : PS) (r : KRival) : Bool :=
  decide (r.S ≠ T) && r.S.size == T.size && r.S.proper && ((r.S.arcs 0).all fun p => decide (p.1 + 4 ≤ p.2)) &&
  decide (cancel (r.S.items 0) (T.items 0) = (r.gain, r.loss)) && decide (cancelEnds (r.S.ends 0) (T.ends 0) = (r.endsGain, r.endsLoss)) &&
  ((r.S.arcs 0).all fun p => (T.arcs 0).contains p || r.new.contains p) &&
  (r.gain.all fun t => (pairsOf t).all fun p => (r.S.arcs 0).contains p && (sitesOf T.size t).contains p.1 && (sitesOf T.size t).contains p.2) &&
  (r.loss.all fun t => (pairsOf t).all fun p => (T.arcs 0).contains p && (sitesOf T.size t).contains p.1 && (sitesOf T.size t).contains p.2)

/-- The rival is compatible with all words that agree with `a`, and costs at most as much as the target on all of them. -/
def kleafOK (T : PS) (a : Nat) (r : KRival) : Bool :=
  (r.new.all fun p => decided a p.1 && decided a p.2 && legalGU (fill a p.1) (fill a p.2)) &&
  decide (Int.ofNat (costs true T.size true a r.gain + costs true T.size false a r.loss) + endsB 50 a r.endsGain + r.S.const ≤
    Int.ofNat ((r.gain.length + r.loss.length) * 10000) + endsB 0 a r.endsLoss + T.const)

def checkKTree (T : PS) (rs : List KRival) : Nat → Tree → Bool
  | a, .leaf k =>
    match rs[k]? with
    | some r => kleafOK T a r
    | none => false
  | a, .pair i j au ua cg gc gu ug =>
    ((T.arcs 0).contains (i, j) && freePair a i j) &&
    (checkKTree T rs (put (put a i .A) j .U) au && (checkKTree T rs (put (put a i .U) j .A) ua &&
    (checkKTree T rs (put (put a i .C) j .G) cg && (checkKTree T rs (put (put a i .G) j .C) gc &&
    (checkKTree T rs (put (put a i .G) j .U) gu && checkKTree T rs (put (put a i .U) j .G) ug)))))
  | a, .base i ta tc tg tu =>
    Nat.beq (digit a i) 0 && (checkKTree T rs (put a i .A) ta && (checkKTree T rs (put a i .C) tc &&
    (checkKTree T rs (put a i .G) tg && checkKTree T rs (put a i .U) tu)))

theorem checkKTree_sound {T : PS} {rs : List KRival} (hr : rs.all (krivalOK T) = true) {w : List Base} (hT : PKCompat w T)
    (hw : ∀ S, PKCompat w S → S ≠ T → pkEnergy w T + 1 ≤ pkEnergy w S) (t : Tree) : ∀ a : Nat, Agrees a w → checkKTree T rs a t = true → False := by
  have h1 := ((okPK_iff w T 0).1 hT.2).2
  have hn : T.size = w.length := hT.1
  induction t with
  | leaf k =>
    intro a ha h
    simp only [checkKTree] at h
    cases hk : rs[k]? with
    | none => rw [hk] at h; simp at h
    | some r =>
      rw [hk] at h
      simp only [kleafOK, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
      obtain ⟨hnew, hle⟩ := h
      have hS := List.all_eq_true.mp hr r (List.mem_of_getElem? hk)
      simp only [krivalOK, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hS
      obtain ⟨⟨⟨⟨⟨⟨⟨⟨hne, hsz⟩, hprop⟩, hspan⟩, hcan⟩, hends⟩, harc⟩, hgain⟩, hloss⟩ := hS
      have hSl : ∀ p ∈ r.S.arcs 0, legalGU (site w p.1) (site w p.2) = true := by
        intro p hp
        have := List.all_eq_true.1 harc p hp
        simp only [Bool.or_eq_true, List.contains_iff_mem] at this
        rcases this with hm | hm
        · exact (h1 p hm).2
        · have := hnew p hm
          rw [ha.eq this.1.1, ha.eq this.1.2]
          exact this.2
      have hc : PKCompat w r.S := ⟨by rw [hsz, hn], (okPK_iff w r.S 0).2 ⟨hprop, fun p hp => ⟨by simpa using List.all_eq_true.1 hspan p hp, hSl p hp⟩⟩⟩
      have h3 := hw r.S hc hne
      rw [pkEnergy_terms, pkEnergy_terms] at h3
      have h5 := total_cancel true w.length (site w) (r.S.items 0) (T.items 0)
      rw [hcan] at h5
      have h8 := endsE_cancel (site w) (r.S.ends 0) (T.ends 0)
      rw [hends] at h8
      simp only at h5 h8
      rw [hn] at hgain hloss hle
      have h6 := costs_bound ha hSl r.gain hgain
      have h7 := costs_bound ha (fun p hp => (h1 p hp).2) r.loss hloss
      have h9 := (endsB_spec ha r.endsGain).1
      have h10 := (endsB_spec ha r.endsLoss).2
      simp only [shift] at h6 h7
      simp only [Int.ofNat_eq_natCast] at hle
      push_cast at hle
      omega
  | pair i j au ua cg gc gu ug g1 g2 g3 g4 g5 g6 =>
    intro a ha h
    simp only [checkKTree, Bool.and_eq_true] at h
    obtain ⟨⟨harc, hf⟩, c1, c2, c3, c4, c5, c6⟩ := h
    simp only [freePair, Bool.and_eq_true, Bool.not_eq_true'] at hf
    have hi := Nat.eq_of_beq_eq_true hf.1.1
    have hj := Nat.eq_of_beq_eq_true hf.1.2
    have hji : j ≠ i := fun e => by have := hf.2; rw [e] at this; simp at this
    have go : ∀ x y, site w i = x → site w j = y → Agrees (put (put a i x) j y) w := fun x y hx hy =>
      (ha.put hi hx).put (by rw [digit_put hi, ite_eq_right hji]; exact hj) hy
    have hs := (h1 (i, j) (by simpa using harc)).2
    simp only at hs
    match hx : site w i, hy : site w j with
    | .A, .U => exact g1 _ (go _ _ hx hy) c1
    | .U, .A => exact g2 _ (go _ _ hx hy) c2
    | .C, .G => exact g3 _ (go _ _ hx hy) c3
    | .G, .C => exact g4 _ (go _ _ hx hy) c4
    | .G, .U => exact g5 _ (go _ _ hx hy) c5
    | .U, .G => exact g6 _ (go _ _ hx hy) c6
    | .A, .A | .A, .C | .A, .G | .C, .A | .C, .C | .C, .U | .G, .A | .G, .G | .U, .C | .U, .U =>
      rw [hx, hy] at hs; simp [legalGU] at hs
  | base i ta tc tg tu g1 g2 g3 g4 =>
    intro a ha h
    simp only [checkKTree, Bool.and_eq_true] at h
    obtain ⟨hf, c1, c2, c3, c4⟩ := h
    have hi := Nat.eq_of_beq_eq_true hf
    match hx : site w i with
    | .A => exact g1 _ (ha.put hi hx) c1
    | .C => exact g2 _ (ha.put hi hx) c2
    | .G => exact g3 _ (ha.put hi hx) c3
    | .U => exact g4 _ (ha.put hi hx) c4

/-- A split on a target pair, from the six subtrees.  Large trees are checked in parts. -/
theorem checkKTree_pair {T : PS} {rs : List KRival} {a i j : Nat} {t1 t2 t3 t4 t5 t6 : Tree} (h0 : ((T.arcs 0).contains (i, j) && freePair a i j) = true)
    (h1 : checkKTree T rs (put (put a i .A) j .U) t1 = true) (h2 : checkKTree T rs (put (put a i .U) j .A) t2 = true)
    (h3 : checkKTree T rs (put (put a i .C) j .G) t3 = true) (h4 : checkKTree T rs (put (put a i .G) j .C) t4 = true)
    (h5 : checkKTree T rs (put (put a i .G) j .U) t5 = true) (h6 : checkKTree T rs (put (put a i .U) j .G) t6 = true) :
    checkKTree T rs a (.pair i j t1 t2 t3 t4 t5 t6) = true := by
  rw [checkKTree, h0, h1, h2, h3, h4, h5, h6]; rfl

/-- A split on a site, from the four subtrees. -/
theorem checkKTree_base {T : PS} {rs : List KRival} {a i : Nat} {t1 t2 t3 t4 : Tree} (h0 : Nat.beq (digit a i) 0 = true)
    (h1 : checkKTree T rs (put a i .A) t1 = true) (h2 : checkKTree T rs (put a i .C) t2 = true)
    (h3 : checkKTree T rs (put a i .G) t3 = true) (h4 : checkKTree T rs (put a i .U) t4 = true) : checkKTree T rs a (.base i t1 t2 t3 t4) = true := by
  rw [checkKTree, h0, h1, h2, h3, h4]; rfl

/-- **Soundness of tree certificates**: no word of any length has `T` as its unique optimum in the H-type pseudoknot model. -/
theorem pk_undesignable_of_tree {T : PS} {rs : List KRival} {t : Tree} (hr : rs.all (krivalOK T) = true) (h : checkKTree T rs 0 t = true) :
    ¬ PKDesignable T := by
  rintro ⟨w, g, hg, hT, hw⟩
  refine checkKTree_sound hr hT (fun S hS hne => ?_) t 0 (agrees_zero w) h
  have := hw S hS hne
  change pkEnergy w T + g ≤ pkEnergy w S at this
  omega

end Pseudoknots
