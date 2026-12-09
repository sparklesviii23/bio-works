/-
Soundness of decision-tree certificates for impossibility.

A certificate for "no word has `T` as its unique optimum with gap `g`" is a tree that splits on the
letters of target pairs and of single sites.  Each leaf names a rival structure `S ≠ T` that is
compatible with every word reaching the leaf and satisfies `energy S < energy T + g`.  Loops that
`S` and `T` share cancel, so a leaf only needs the letters at which the two structures differ.
With `g = 1` the conclusion is undesignability; larger `g` bounds the best possible gap.
Author: Pomirleanu Vlad-Andrei
-/
import Turner.Energy
namespace Turner

/-! ## Energy as a list of local terms -/

inductive Item where
  | ext (k l : Nat)
  | hairpin (i j : Nat)
  | interior (i j k l : Nat)
  | mlClose (i j : Nat)
  | mlBranch (k l : Nat)
  | mlUnp
  deriving DecidableEq, Repr

namespace Item
def eval (M : Model) (f : Nat → Base) : Item → Int
  | ext k l => M.ext (f k) (f l)
  | hairpin i j => M.hairpin (j - (i + 1)) (f i) (f j)
  | interior i j k l => M.interior (k - (i + 1)) (j - (l + 1)) (f i) (f j) (f k) (f l)
  | mlClose i j => M.mlClose (f i) (f j)
  | mlBranch k l => M.mlBranch (f k) (f l)
  | mlUnp => M.mlUnp

/-- Sites whose letters enter the term. -/
def sites : Item → List Nat
  | ext k l | hairpin k l | mlClose k l | mlBranch k l => [k, l]
  | interior i j k l => [i, j, k, l]
  | mlUnp => []

theorem eval_congr {M : Model} {f g : Nat → Base} {t : Item} (h : ∀ i ∈ t.sites, f i = g i) :
    t.eval M f = t.eval M g := by
  cases t <;> simp [eval, sites] at * <;> simp [h]
end Item

/-- Total of a list of terms. -/
def total (M : Model) (f : Nat → Base) : List Item → Int
  | [] => 0
  | t :: ts => t.eval M f + total M f ts

theorem total_append (M : Model) (f : Nat → Base) (a b : List Item) :
    total M f (a ++ b) = total M f a + total M f b := by
  induction a with
  | nil => simp [total]
  | cons t ts ih => simp only [List.cons_append, total, ih]; omega

theorem total_congr {M : Model} {f g : Nat → Base} {ts : List Item}
    (h : ∀ t ∈ ts, ∀ i ∈ t.sites, f i = g i) : total M f ts = total M g ts := by
  induction ts with
  | nil => rfl
  | cons t ts ih =>
    simp only [total]
    rw [Item.eval_congr (h t (List.mem_cons_self ..)), ih fun t' h' => h t' (List.mem_cons_of_mem _ h')]

namespace SS

def extItems : Nat → SS → List Item
  | _, nil => []
  | i, dot r => extItems (i + 1) r
  | i, arc x r => .ext i (i + x.size + 1) :: extItems (i + x.size + 2) r

def mlItems : Nat → SS → List Item
  | _, nil => []
  | i, dot r => .mlUnp :: mlItems (i + 1) r
  | i, arc x r => .mlBranch i (i + x.size + 1) :: mlItems (i + x.size + 2) r

def loopItems (i : Nat) (x : SS) : List Item :=
  match x.tops (i + 1) with
  | [] => [.hairpin i (i + x.size + 1)]
  | [(k, y)] => [.interior i (i + x.size + 1) k (k + y.size + 1)]
  | _ :: _ :: _ => .mlClose i (i + x.size + 1) :: mlItems (i + 1) x

def arcItems : Nat → SS → List Item
  | _, nil => []
  | i, dot r => arcItems (i + 1) r
  | i, arc x r => loopItems i x ++ (arcItems (i + 1) x ++ arcItems (i + x.size + 2) r)

/-- All terms of the energy of a structure. -/
def items (S : SS) : List Item := extItems 0 S ++ arcItems 0 S

/-- All pairs, as pairs of sites. -/
def arcs : Nat → SS → List (Nat × Nat)
  | _, nil => []
  | i, dot r => arcs (i + 1) r
  | i, arc x r => (i, i + x.size + 1) :: (arcs (i + 1) x ++ arcs (i + x.size + 2) r)

end SS

section
variable (M : Model) (f : Nat → Base)

theorem total_extItems (S : SS) : ∀ i, total M f (S.extItems i) = M.extLoop f i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r _ ihr => intro i; simp [SS.extItems, total, Model.extLoop, Item.eval, ihr]

theorem total_mlItems (S : SS) : ∀ i, total M f (S.mlItems i) = M.mlLoop f i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp [SS.mlItems, total, Model.mlLoop, Item.eval, ih]
  | arc x r _ ihr => intro i; simp [SS.mlItems, total, Model.mlLoop, Item.eval, ihr]

theorem total_loopItems (i : Nat) (x : SS) : total M f (SS.loopItems i x) = M.loop f i x := by
  unfold SS.loopItems Model.loop
  split
  · rename_i h
    simp only [total, Item.eval, Int.add_zero, h]
    rw [show i + x.size + 1 - (i + 1) = x.size by omega]
  · rename_i k y h
    simp only [total, Item.eval, Int.add_zero, h]
  · rename_i h
    simp only [total, Item.eval, total_mlItems, h]

theorem total_arcItems (S : SS) : ∀ i, total M f (S.arcItems i) = M.loops f i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r ihx ihr =>
    intro i
    simp only [SS.arcItems, total_append, total_loopItems, ihx, ihr, Model.loops]
    omega

theorem energy_eq_total (w : List Base) (S : SS) : M.energy w S = total M (site w) S.items := by
  simp [Model.energy, SS.items, total_append, total_extItems, total_arcItems]

theorem ok_iff_arcs (S : SS) : ∀ i, M.ok f i S = true ↔
    ∀ p ∈ S.arcs i, M.legal (f p.1) (f p.2) = true ∧ M.theta + p.1 + 1 ≤ p.2 := by
  induction S with
  | nil => intro i; simp [Model.ok, SS.arcs]
  | dot r ih => intro i; simpa [Model.ok, SS.arcs] using ih (i + 1)
  | arc x r ihx ihr =>
    intro i
    simp only [Model.ok, SS.arcs, Bool.and_eq_true, decide_eq_true_eq, ihx, ihr, List.mem_cons,
      List.mem_append]
    constructor
    · rintro ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ p (rfl | hp | hp)
      · exact ⟨h1, by simp only; omega⟩
      · exact h3 p hp
      · exact h4 p hp
    · intro h
      have h0 := h _ (Or.inl rfl)
      simp only at h0
      exact ⟨⟨⟨h0.1, by omega⟩, fun p hp => h p (Or.inr (Or.inl hp))⟩, fun p hp => h p (Or.inr (Or.inr hp))⟩
end

/-! ## Rivals -/

/-- Remove common terms from two lists. -/
def cancel : List Item → List Item → List Item × List Item
  | [], b => ([], b)
  | t :: a, b => if b.contains t then cancel a (b.erase t) else ((t :: (cancel a b).1), (cancel a b).2)

theorem total_erase (M : Model) (f : Nat → Base) {t : Item} : ∀ {b : List Item}, t ∈ b →
    total M f b = t.eval M f + total M f (b.erase t)
  | [], h => by simp at h
  | s :: b, h => by
    by_cases hs : s = t
    · subst hs; simp [total]
    · have hb : t ∈ b := by
        rcases List.mem_cons.mp h with rfl | h
        · exact absurd rfl hs
        · exact h
      have := total_erase M f hb
      rw [List.erase_cons_tail (by simpa using hs)]
      simp only [total]; omega

theorem total_cancel (M : Model) (f : Nat → Base) : ∀ a b : List Item,
    total M f a - total M f b = total M f (cancel a b).1 - total M f (cancel a b).2
  | [], b => by simp [cancel]
  | t :: a, b => by
    unfold cancel
    split
    · rename_i h
      have h1 := total_erase M f (t := t) (b := b) (by simpa using h)
      have h2 := total_cancel M f a (b.erase t)
      simp only [total]; omega
    · have h2 := total_cancel M f a b
      simp only [total]; omega

/-- A rival structure with its new pairs and the terms that do not cancel against the target. -/
structure Rival where
  S : SS
  new : List (Nat × Nat)
  gain : List Item
  loss : List Item

def Rival.ofSS (T S : SS) : Rival :=
  let c := cancel S.items T.items
  { S, new := (S.arcs 0).filter fun p => !(T.arcs 0).contains p, gain := c.1, loss := c.2 }

/-- Conditions on a rival that do not depend on letters. -/
def rivalOK (M : Model) (T S : SS) : Bool :=
  decide (S ≠ T) && S.size == T.size && (S.arcs 0).all fun p => decide (M.theta + p.1 + 1 ≤ p.2)

/-! ## Trees -/

theorem total_free {M : Model} (h : ∀ (f g : Nat → Base) (t : Item), t.eval M f = t.eval M g)
    (f g : Nat → Base) (ts : List Item) : total M f ts = total M g ts := by
  induction ts with
  | nil => rfl
  | cons t ts ih => simp only [total, h f g t, ih]


inductive Tree where
  | leaf (k : Nat)
  /-- split on the letters of the target pair `(i, j)` -/
  | pair (i j : Nat) (au ua cg gc gu ug : Tree)
  /-- split on the letter at `i` -/
  | base (i : Nat) (a c g u : Tree)

/-- A partial word. -/
abbrev Partial := List (Option Base)

def Partial.Agrees (a : Partial) (w : List Base) : Prop := ∀ i b, a.getD i none = some b → site w i = b

theorem Partial.Agrees.set {a : Partial} {w : List Base} (h : a.Agrees w) {i : Nat} {b : Base}
    (hb : site w i = b) : Partial.Agrees (List.set a i (some b)) w := by
  intro j d hd
  rw [List.getD_eq_getElem?_getD, List.getElem?_set] at hd
  split at hd
  · rename_i hij
    subst hij
    split at hd
    · simp at hd; rw [hb, hd]
    · simp at hd
  · exact h j d (by rwa [List.getD_eq_getElem?_getD])

def fill (a : Partial) (i : Nat) : Base := (a.getD i none).getD .A

def decided (a : Partial) (i : Nat) : Bool := (a.getD i none).isSome

theorem fill_eq {a : Partial} {w : List Base} (h : a.Agrees w) {i : Nat} (hd : decided a i = true) :
    site w i = fill a i := by
  unfold decided at hd
  unfold fill
  cases hc : a.getD i none with
  | none => rw [hc] at hd; simp at hd
  | some b => simpa using h i b hc

/-- Loop energies that do not depend on letters, as in the counting models. -/
def Model.LetterFree (M : Model) : Prop := ∀ (f g : Nat → Base) (t : Item), t.eval M f = t.eval M g

theorem letterFree_counting (legal : Base → Base → Bool) (t : Nat) : (counting legal t).LetterFree := by
  intro f g t; cases t <;> rfl

/-- The rival is compatible with all words that agree with `a`, and beats `T` up to `g`.
With `free = true` the letters in the loop terms are not inspected. -/
def leafOK (M : Model) (g : Int) (free : Bool) (a : Partial) (r : Rival) : Bool :=
  (r.new.all fun p => decided a p.1 && decided a p.2 && M.legal (fill a p.1) (fill a p.2)) &&
  (free || ((r.gain.all fun t => t.sites.all (decided a)) && (r.loss.all fun t => t.sites.all (decided a)))) &&
  decide (total M (fill a) r.gain < total M (fill a) r.loss + g)

def checkTree (M : Model) (T : SS) (g : Int) (free : Bool) (rs : List Rival) : Partial → Tree → Bool
  | a, .leaf k =>
    match rs[k]? with
    | some r => leafOK M g free a r
    | none => false
  | a, .pair i j au ua cg gc gu ug =>
    (T.arcs 0).contains (i, j) &&
    (!M.legal .A .U || checkTree M T g free rs ((a.set i (some .A)).set j (some .U)) au) &&
    (!M.legal .U .A || checkTree M T g free rs ((a.set i (some .U)).set j (some .A)) ua) &&
    (!M.legal .C .G || checkTree M T g free rs ((a.set i (some .C)).set j (some .G)) cg) &&
    (!M.legal .G .C || checkTree M T g free rs ((a.set i (some .G)).set j (some .C)) gc) &&
    (!M.legal .G .U || checkTree M T g free rs ((a.set i (some .G)).set j (some .U)) gu) &&
    (!M.legal .U .G || checkTree M T g free rs ((a.set i (some .U)).set j (some .G)) ug)
  | a, .base i ta tc tg tu =>
    checkTree M T g free rs (a.set i (some .A)) ta && checkTree M T g free rs (a.set i (some .C)) tc &&
    checkTree M T g free rs (a.set i (some .G)) tg && checkTree M T g free rs (a.set i (some .U)) tu

/-- All pairs of the model are Watson-Crick or wobble pairs. -/
def Model.Standard (M : Model) : Prop := ∀ x y, M.legal x y = true → legalGU x y = true

theorem standard_turner : turner2004.Standard := fun _ _ h => h
theorem standard_wobble (t : Nat) : (wobbleModel t).Standard := fun _ _ h => h
theorem standard_wc (t : Nat) : (wcModel t).Standard := by
  intro x y h
  cases x <;> cases y <;> simp [wcModel, counting, legalWC] at h <;> rfl

theorem checkTree_sound {M : Model} (hM : M.Standard) {T : SS} {g : Int} {free : Bool}
    (hf : free = true → M.LetterFree) {Ss : List SS}
    (hr : Ss.all (rivalOK M T) = true) {w : List Base} (hw : M.Unique w T g) (t : Tree) :
    ∀ a : Partial, a.Agrees w → checkTree M T g free (Ss.map (Rival.ofSS T)) a t = true → False := by
  induction t with
  | leaf k =>
    intro a ha h
    simp only [checkTree, List.getElem?_map] at h
    cases hk : Ss[k]? with
    | none => rw [hk] at h; simp at h
    | some S =>
      rw [hk] at h
      simp only [Option.map_some, leafOK, Bool.and_eq_true, Bool.or_eq_true, List.all_eq_true,
        decide_eq_true_eq] at h
      obtain ⟨⟨hnew, hsites⟩, hlt⟩ := h
      have hS := List.all_eq_true.mp hr S (List.mem_of_getElem? hk)
      simp only [rivalOK, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, List.all_eq_true] at hS
      obtain ⟨⟨hne, hsz⟩, hspan⟩ := hS
      have hT := (ok_iff_arcs M (site w) T 0).mp hw.2.1.2
      have hc : M.Compat w S := by
        refine ⟨by rw [hsz]; exact hw.2.1.1, (ok_iff_arcs M (site w) S 0).mpr fun p hp => ⟨?_, hspan p hp⟩⟩
        by_cases hm : p ∈ T.arcs 0
        · exact (hT p hm).1
        · have := hnew p (by simp [Rival.ofSS, hp, hm])
          rw [fill_eq ha this.1.1, fill_eq ha this.1.2]
          exact this.2
      have h1 := hw.2.2 S hc hne
      rw [energy_eq_total, energy_eq_total] at h1
      have h2 := total_cancel M (site w) S.items T.items
      have h34 : total M (site w) (cancel S.items T.items).1 = total M (fill a) (cancel S.items T.items).1 ∧
          total M (site w) (cancel S.items T.items).2 = total M (fill a) (cancel S.items T.items).2 := by
        rcases hsites with hfr | ⟨hgain, hloss⟩
        · exact ⟨total_free (hf hfr) _ _ _, total_free (hf hfr) _ _ _⟩
        · exact ⟨total_congr fun t ht i hi => fill_eq ha (hgain t ht i hi),
            total_congr fun t ht i hi => fill_eq ha (hloss t ht i hi)⟩
      obtain ⟨h3, h4⟩ := h34
      simp only [Rival.ofSS] at hlt
      omega
  | pair i j au ua cg gc gu ug h1 h2 h3 h4 h5 h6 =>
    intro a ha h
    simp only [checkTree, Bool.and_eq_true] at h
    obtain ⟨⟨⟨⟨⟨⟨harc, c1⟩, c2⟩, c3⟩, c4⟩, c5⟩, c6⟩ := h
    have hl := ((ok_iff_arcs M (site w) T 0).mp hw.2.1.2 (i, j) (by simpa using harc)).1
    have hs := hM _ _ hl
    simp only at hl hs
    match hx : site w i, hy : site w j with
    | .A, .U => rw [hx, hy] at hl; exact h1 _ ((ha.set hx).set hy) (by simpa [hl] using c1)
    | .U, .A => rw [hx, hy] at hl; exact h2 _ ((ha.set hx).set hy) (by simpa [hl] using c2)
    | .C, .G => rw [hx, hy] at hl; exact h3 _ ((ha.set hx).set hy) (by simpa [hl] using c3)
    | .G, .C => rw [hx, hy] at hl; exact h4 _ ((ha.set hx).set hy) (by simpa [hl] using c4)
    | .G, .U => rw [hx, hy] at hl; exact h5 _ ((ha.set hx).set hy) (by simpa [hl] using c5)
    | .U, .G => rw [hx, hy] at hl; exact h6 _ ((ha.set hx).set hy) (by simpa [hl] using c6)
    | .A, .A | .A, .C | .A, .G | .C, .A | .C, .C | .C, .U | .G, .A | .G, .G | .U, .C | .U, .U =>
      rw [hx, hy] at hs; simp [legalGU] at hs
  | base i ta tc tg tu h1 h2 h3 h4 =>
    intro a ha h
    simp only [checkTree, Bool.and_eq_true] at h
    obtain ⟨⟨⟨c1, c2⟩, c3⟩, c4⟩ := h
    match hx : site w i with
    | .A => exact h1 _ (ha.set hx) c1
    | .C => exact h2 _ (ha.set hx) c2
    | .G => exact h3 _ (ha.set hx) c3
    | .U => exact h4 _ (ha.set hx) c4

/-- The complete refutation check. -/
def refuteCheck (M : Model) (T : SS) (g : Int) (free : Bool) (Ss : List SS) (t : Tree) : Bool :=
  Ss.all (rivalOK M T) && checkTree M T g free (Ss.map (Rival.ofSS T)) (List.replicate T.size none) t

/-- **Soundness of tree certificates.**  No word has `T` as its unique optimum with gap `g`. -/
theorem no_gap_of_check {M : Model} (hM : M.Standard) {T : SS} {g : Int} {free : Bool}
    (hf : free = true → M.LetterFree) {Ss : List SS} {t : Tree} (h : refuteCheck M T g free Ss t = true) (w : List Base) : ¬ M.Unique w T g := by
  intro hw
  simp only [refuteCheck, Bool.and_eq_true] at h
  refine checkTree_sound hM hf h.1 hw t _ ?_ h.2
  intro i b hb
  rw [List.getD_eq_getElem?_getD, List.getElem?_replicate] at hb
  split at hb <;> simp at hb

theorem Model.Unique.mono {M : Model} {w : List Base} {T : SS} {g g' : Int} (h : M.Unique w T g)
    (h1 : 1 ≤ g') (h2 : g' ≤ g) : M.Unique w T g' :=
  ⟨h1, h.2.1, fun S hS hne => by have := h.2.2 S hS hne; omega⟩

/-- With threshold 1 the target is not designable. -/
theorem undesignable_of_check {M : Model} (hM : M.Standard) {T : SS} {free : Bool}
    (hf : free = true → M.LetterFree) {Ss : List SS} {t : Tree} (h : refuteCheck M T 1 free Ss t = true) : ¬ M.Designable T := by
  rintro ⟨w, g, hw⟩
  exact no_gap_of_check hM hf h w (hw.mono (by omega) hw.1)

end Turner
