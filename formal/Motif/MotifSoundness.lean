/-
Soundness of motif certificates in the Full Turner 2004 model (-d2) with RNAfold's limit of 30 unpaired sites in bulges and internal loops.

A certificate for a motif `M` is a decision tree over the letters of its sites.  It splits on pairs of `M` (six legal pairs) and on
unpaired sites (four letters).  Each leaf names a rival motif with the same boundary pairs.  The check at a leaf:
* all new pairs of the rival are decided and legal;
* the local terms in which rival and motif differ are divided into groups; terms that share open letters may stand in the same group,
  and the maximum of `E(rival) - E(motif)` of a group is taken *jointly* over all legal choices of the open letters of the group;
* the sum of these maxima is below the threshold `thr`: `thr = 0` means `< 0`, `thr = 1` means `≤ 0`.

Conclusions, for every context of the motif, every content of its leaf pairs and every word:
* `exists_rival`: some structure considered by RNAfold has energy `< E(target) + thr`;
* `never_mfe` (`thr = 0`): the target is not a minimum-free-energy structure, not even tied;
* `never_unique` (`thr = 1`): the target is not the unique minimum-free-energy structure.
Author: Pomirleanu Vlad-Andrei
-/
import Motif.Decomposition
namespace Motif
open Turner (Base SS site legalGU Item Tree)
open FullTurner

/-! ## Minimum free energy as RNAfold defines it -/

/-- A secondary structure of `w` that RNAfold considers: legal pairs, hairpins with at least three sites, bulges and internal loops with at
most 30 unpaired sites. -/
def Valid (w : List Base) (S : SS) : Prop := Compat w S ∧ cap S = true

/-- `T` is a minimum-free-energy structure of `w` (ties allowed). -/
def IsMFE (w : List Base) (T : SS) : Prop := Valid w T ∧ ∀ S, Valid w S → energy w T ≤ energy w S

/-- `T` is the unique minimum-free-energy structure of `w`. -/
def IsUniqueMFE (w : List Base) (T : SS) : Prop := Valid w T ∧ ∀ S, Valid w S → S ≠ T → energy w T < energy w S

theorem IsUniqueMFE.isMFE {w : List Base} {T : SS} (h : IsUniqueMFE w T) : IsMFE w T :=
  ⟨h.1, fun S hS => if e : S = T then by rw [e]; exact Int.le_refl _ else Int.le_of_lt (h.2 S hS e)⟩

instance (w : List Base) (S : SS) : Decidable (Valid w S) := inferInstanceAs (Decidable (_ ∧ _))

/-! ## Partial words and functions -/

/-- The letters `f` agree with the decided letters of the partial word `a`. -/
def AgreesF (a : Nat) (f : Nat → Base) : Prop := ∀ s, digit a s = 0 ∨ (decided a s = true ∧ f s = fill a s)

theorem AgreesF.eq {a : Nat} {f : Nat → Base} (h : AgreesF a f) {s : Nat} (hd : decided a s = true) : f s = fill a s := by
  rcases h s with h0 | h1
  · unfold decided at hd; rw [h0] at hd; simp at hd
  · exact h1.2

theorem AgreesF.put {a s : Nat} {f : Nat → Base} (ha : AgreesF a f) (h : digit a s = 0) {c : Base} (hc : f s = c) : AgreesF (put a s c) f := by
  intro t
  unfold decided fill
  rw [digit_put h]
  split
  · rename_i hts; subst hts; rw [hc]; cases c <;> exact Or.inr ⟨rfl, rfl⟩
  · exact ha t

theorem AgreesF.put2 {a i j : Nat} {f : Nat → Base} (ha : AgreesF a f) (h : freePair a i j = true) {x y : Base} (hx : f i = x) (hy : f j = y) :
    AgreesF (FullTurner.put (FullTurner.put a i x) j y) f := by
  simp only [freePair, Bool.and_eq_true, Bool.not_eq_true'] at h
  have hi := Nat.eq_of_beq_eq_true h.1.1
  have hj := Nat.eq_of_beq_eq_true h.1.2
  have hji : j ≠ i := fun e => by have := h.2; rw [e] at this; simp at this
  exact (ha.put hi hx).put (by rw [digit_put hi, ite_eq_right hji]; exact hj) hy

theorem agreesF_zero (f : Nat → Base) : AgreesF 0 f := fun s => Or.inl (by simp [digit])

theorem AgreesF.mask {a : Nat} {f : Nat → Base} (h : AgreesF a f) (l : List Nat) : AgreesF (mask a l) f := by
  intro s
  rcases (digit_mask a l s).1 with h0 | h1
  · exact Or.inl h0
  · rcases h s with h2 | h2
    · exact Or.inl (h1.trans h2)
    · refine Or.inr ?_; unfold decided fill at *; rw [h1]; exact h2

/-! ## Joint bounds -/

/-- Terms of the rival (`gain`) and of the motif (`loss`), and the variables over which their difference is maximized jointly: `(i, i)` is an
unpaired site, `(i, j)` a pair of the motif. -/
structure Group where
  vars : List (Nat × Nat)
  gain : List Item
  loss : List Item

/-- All sites that a list of terms reads. -/
def reads (n : Nat) : List Item → List Nat
  | [] => []
  | t :: ts => sitesOf n t ++ reads n ts

/-- Sum of the terms with the letters of the partial word. -/
def sumF (n : Nat) (f : Nat → Base) : List Item → Int
  | [] => 0
  | t :: ts => evalF true n f t + sumF n f ts

/-- Value of a group on a completely decided partial word. -/
def groupAt (n : Nat) (g : Group) (a : Nat) : Nat := (100000 + sumF n (fill a) g.gain - sumF n (fill a) g.loss).toNat

/-- Maximum of the group over the open variables.  The value is prohibitive if a letter stays open. -/
def groupMax (n : Nat) (g : Group) : List (Nat × Nat) → Nat → Nat
  | [], a => bif (reads n (g.gain ++ g.loss)).all (decided a) then groupAt n g a else 1000000000
  | (i, j) :: vs, a =>
    bif decided a i && decided a j then groupMax n g vs a
    else bif Nat.beq i j then
      bif Nat.beq (digit a i) 0 then
        Nat.max (Nat.max (groupMax n g vs (put a i .A)) (groupMax n g vs (put a i .C))) (Nat.max (groupMax n g vs (put a i .G)) (groupMax n g vs (put a i .U)))
      else 1000000000
    else bif freePair a i j then
      Nat.max (Nat.max (groupMax n g vs (put (put a i .A) j .U)) (groupMax n g vs (put (put a i .U) j .A)))
        (Nat.max (Nat.max (groupMax n g vs (put (put a i .C) j .G)) (groupMax n g vs (put (put a i .G) j .C)))
          (Nat.max (groupMax n g vs (put (put a i .G) j .U)) (groupMax n g vs (put (put a i .U) j .G))))
    else 1000000000

theorem sumF_congr {n : Nat} {f f' : Nat → Base} : ∀ {ts : List Item}, (∀ s ∈ reads n ts, f s = f' s) → sumF n f ts = sumF n f' ts
  | [], _ => rfl
  | t :: ts, h => by
    simp only [reads, List.mem_append] at h
    simp only [sumF]
    rw [evalF_congr fun s hs => h s (Or.inl hs), sumF_congr fun s hs => h s (Or.inr hs)]

theorem reads_append (n : Nat) (a c : List Item) : reads n (a ++ c) = reads n a ++ reads n c := by
  induction a with
  | nil => rfl
  | cons t ts ih => simp only [List.cons_append, reads, ih, List.append_assoc]

/-- A bound for one branch is a bound for the maximum. -/
private theorem up {X : Int} {k m : Nat} (h : X ≤ k ∨ 1000000000 ≤ k) (hk : k ≤ m) : X ≤ m ∨ 1000000000 ≤ m := by omega

private theorem ml (a c : Nat) : a ≤ Nat.max a c := Nat.le_max_left a c
private theorem mr (a c : Nat) : c ≤ Nat.max a c := Nat.le_max_right a c

theorem groupMax_spec {n : Nat} {g : Group} {f : Nat → Base} : ∀ (vs : List (Nat × Nat)), (∀ v ∈ vs, v.1 ≠ v.2 → legalGU (f v.1) (f v.2) = true) →
    ∀ a, AgreesF a f → 100000 + sumF n f g.gain - sumF n f g.loss ≤ groupMax n g vs a ∨ 1000000000 ≤ groupMax n g vs a
  | [], _, a, ha => by
    simp only [groupMax]
    cases h : (reads n (g.gain ++ g.loss)).all (decided a) with
    | false => exact Or.inr (Nat.le_refl _)
    | true =>
      left
      simp only [List.all_eq_true, reads_append, List.mem_append] at h
      have h1 : sumF n f g.gain = sumF n (fill a) g.gain := sumF_congr fun s hs => ha.eq (h s (Or.inl hs))
      have h2 : sumF n f g.loss = sumF n (fill a) g.loss := sumF_congr fun s hs => ha.eq (h s (Or.inr hs))
      simp only [Bool.cond_true, groupAt, h1, h2]; omega
  | (i, j) :: vs, hl, a, ha => by
    have ih := groupMax_spec (n := n) (g := g) vs fun v hv => hl v (List.mem_cons_of_mem _ hv)
    simp only [groupMax]
    cases hd : decided a i && decided a j with
    | true => simpa only [Bool.cond_true] using ih a ha
    | false =>
      simp only [Bool.cond_false]
      cases hij : Nat.beq i j with
      | true =>
        have e := Nat.eq_of_beq_eq_true hij
        subst e
        simp only [Bool.cond_true]
        cases h0 : Nat.beq (digit a i) 0 with
        | false => exact Or.inr (Nat.le_refl _)
        | true =>
          have hi := Nat.eq_of_beq_eq_true h0
          have := ih _ (ha.put hi (rfl : f i = f i))
          simp only [Bool.cond_true]
          generalize f i = x at this
          cases x with
          | A => exact up this (Nat.le_trans (ml _ _) (ml _ _))
          | C => exact up this (Nat.le_trans (mr _ _) (ml _ _))
          | G => exact up this (Nat.le_trans (ml _ _) (mr _ _))
          | U => exact up this (Nat.le_trans (mr _ _) (mr _ _))
      | false =>
        simp only [Bool.cond_false]
        cases hf : freePair a i j with
        | false => exact Or.inr (Nat.le_refl _)
        | true =>
          have hne : i ≠ j := fun e => by rw [e] at hij; simp at hij
          have hs := hl (i, j) (List.mem_cons_self ..) hne
          have go := fun x y (hx : f i = x) (hy : f j = y) => ih _ (ha.put2 hf hx hy)
          simp only [Bool.cond_true]
          simp only at hs
          match hx : f i, hy : f j with
          | .A, .U => exact up (go _ _ hx hy) (Nat.le_trans (ml _ _) (ml _ _))
          | .U, .A => exact up (go _ _ hx hy) (Nat.le_trans (mr _ _) (ml _ _))
          | .C, .G => exact up (go _ _ hx hy) (Nat.le_trans (ml _ _) (Nat.le_trans (ml _ _) (mr _ _)))
          | .G, .C => exact up (go _ _ hx hy) (Nat.le_trans (mr _ _) (Nat.le_trans (ml _ _) (mr _ _)))
          | .G, .U => exact up (go _ _ hx hy) (Nat.le_trans (ml _ _) (Nat.le_trans (mr _ _) (mr _ _)))
          | .U, .G => exact up (go _ _ hx hy) (Nat.le_trans (mr _ _) (Nat.le_trans (mr _ _) (mr _ _)))
          | .A, .A | .A, .C | .A, .G | .C, .A | .C, .C | .C, .U | .G, .A | .G, .G | .U, .C | .U, .U => rw [hx, hy] at hs; simp [legalGU] at hs

/-- All sites of a list of variables. -/
def varSites : List (Nat × Nat) → List Nat
  | [] => []
  | (i, j) :: vs => i :: j :: varSites vs

/-- The maximum depends only on the letters of the variables; equal partial words are evaluated once by the kernel. -/
def groupCost (n : Nat) (a : Nat) (g : Group) : Nat := force (mask a (varSites g.vars)) fun c => groupMax n g g.vars c + 0

def groupCosts (n : Nat) (a : Nat) : List Group → Nat
  | [] => 0
  | g :: gs => groupCost n a g + groupCosts n a gs

/-! ## Rivals -/

/-- A rival motif, its new pairs, and the terms in which it differs from the motif, divided into groups. -/
structure Rival where
  S : SS
  new : List (Nat × Nat)
  groups : List Group

def gains : List Group → List Item
  | [] => []
  | g :: gs => g.gain ++ gains gs

def losses : List Group → List Item
  | [] => []
  | g :: gs => g.loss ++ losses gs

/-- The local terms of a motif. -/
def items (root : Bool) (M : SS) : List Item := bif root then M.items else M.arcItems 0

/-- A motif without the exterior loop consists of one outermost pair that is not a leaf pair. -/
def shapeOK (root : Bool) (M : SS) : Bool :=
  root || match M with
    | .arc x .nil => !isNil x
    | _ => false

/-- The motif itself is well-formed. -/
def motifOK (root : Bool) (M : SS) : Bool := wf (leaves 0 M) 0 M && shapeOK root M

/-- Everything about a rival that does not depend on letters. -/
def rivalOK (root : Bool) (M : SS) (r : Rival) : Bool :=
  decide (r.S ≠ M) && Nat.beq r.S.size M.size && cap r.S && wf (leaves 0 M) 0 r.S && decide (leaves 0 r.S = leaves 0 M) && shapeOK root r.S &&
  ((r.S.arcs 0).all fun p => Nat.ble (p.1 + 4) p.2 || (leaves 0 M).any fun l => Nat.ble p.1 l && Nat.ble (l + 1) p.2) &&
  ((r.S.arcs 0).all fun p => (M.arcs 0).contains p || r.new.contains p) &&
  (items root r.S ++ losses r.groups).isPerm (items root M ++ gains r.groups) &&
  ((gains r.groups).all (localOK (leaves 0 M) root M.size) && (losses r.groups).all (localOK (leaves 0 M) root M.size)) &&
  r.groups.all fun g => g.vars.all fun v => Nat.beq v.1 v.2 || (M.arcs 0).contains v

/-- The rival is compatible with all words that agree with `a`, and its energy is below that of the motif plus `thr`. -/
def leafOK (n thr a : Nat) (r : Rival) : Bool :=
  (r.new.all fun p => decided a p.1 && decided a p.2 && legalGU (fill a p.1) (fill a p.2)) &&
  (Nat.ble r.groups.length 1000 && Nat.blt (groupCosts n a r.groups) (r.groups.length * 100000 + thr))

/-- The tree covers all words of the motif, and every leaf is closed by its rival. -/
def check (M : SS) (thr : Nat) (rs : List Rival) : Nat → Tree → Bool
  | a, .leaf k =>
    match rs[k]? with
    | some r => leafOK M.size thr a r
    | none => false
  | a, .pair i j au ua cg gc gu ug =>
    ((M.arcs 0).contains (i, j) && freePair a i j) &&
    (check M thr rs (put (put a i .A) j .U) au && (check M thr rs (put (put a i .U) j .A) ua &&
    (check M thr rs (put (put a i .C) j .G) cg && (check M thr rs (put (put a i .G) j .C) gc &&
    (check M thr rs (put (put a i .G) j .U) gu && check M thr rs (put (put a i .U) j .G) ug)))))
  | a, .base i ta tc tg tu =>
    Nat.beq (digit a i) 0 && (check M thr rs (put a i .A) ta && (check M thr rs (put a i .C) tc &&
    (check M thr rs (put a i .G) tg && check M thr rs (put a i .U) tu)))

/-- Every word whose motif letters `f` have legal motif pairs reaches a leaf that is closed. -/
theorem check_spec {M : SS} {thr : Nat} {rs : List Rival} {f : Nat → Base} (hf : ∀ p ∈ M.arcs 0, legalGU (f p.1) (f p.2) = true) (t : Tree) :
    ∀ a, AgreesF a f → check M thr rs a t = true → ∃ r ∈ rs, ∃ c, AgreesF c f ∧ leafOK M.size thr c r = true := by
  induction t with
  | leaf k =>
    intro a ha h
    simp only [check] at h
    cases hk : rs[k]? with
    | none => rw [hk] at h; simp at h
    | some r => rw [hk] at h; exact ⟨r, List.mem_of_getElem? hk, a, ha, h⟩
  | pair i j au ua cg gc gu ug h1 h2 h3 h4 h5 h6 =>
    intro a ha h
    simp only [check, Bool.and_eq_true] at h
    obtain ⟨⟨harc, hp⟩, c1, c2, c3, c4, c5, c6⟩ := h
    have go := fun x y (hx : f i = x) (hy : f j = y) => ha.put2 hp hx hy
    have hs := hf (i, j) (by simpa using harc)
    simp only at hs
    match hx : f i, hy : f j with
    | .A, .U => exact h1 _ (go _ _ hx hy) c1
    | .U, .A => exact h2 _ (go _ _ hx hy) c2
    | .C, .G => exact h3 _ (go _ _ hx hy) c3
    | .G, .C => exact h4 _ (go _ _ hx hy) c4
    | .G, .U => exact h5 _ (go _ _ hx hy) c5
    | .U, .G => exact h6 _ (go _ _ hx hy) c6
    | .A, .A | .A, .C | .A, .G | .C, .A | .C, .C | .C, .U | .G, .A | .G, .G | .U, .C | .U, .U => rw [hx, hy] at hs; simp [legalGU] at hs
  | base i ta tc tg tu h1 h2 h3 h4 =>
    intro a ha h
    simp only [check, Bool.and_eq_true] at h
    obtain ⟨hz, c1, c2, c3, c4⟩ := h
    have hi := Nat.eq_of_beq_eq_true hz
    match hx : f i with
    | .A => exact h1 _ (ha.put hi hx) c1
    | .C => exact h2 _ (ha.put hi hx) c2
    | .G => exact h3 _ (ha.put hi hx) c3
    | .U => exact h4 _ (ha.put hi hx) c4

/-- A split on a pair from its six subtrees; large trees are checked in parts. -/
theorem check_pair {M : SS} {thr : Nat} {rs : List Rival} {a i j : Nat} {t1 t2 t3 t4 t5 t6 : Tree} (h0 : ((M.arcs 0).contains (i, j) && freePair a i j) = true)
    (h1 : check M thr rs (put (put a i .A) j .U) t1 = true) (h2 : check M thr rs (put (put a i .U) j .A) t2 = true)
    (h3 : check M thr rs (put (put a i .C) j .G) t3 = true) (h4 : check M thr rs (put (put a i .G) j .C) t4 = true)
    (h5 : check M thr rs (put (put a i .G) j .U) t5 = true) (h6 : check M thr rs (put (put a i .U) j .G) t6 = true) :
    check M thr rs a (.pair i j t1 t2 t3 t4 t5 t6) = true := by rw [check, h0, h1, h2, h3, h4, h5, h6]; rfl

/-- The same for a split on a site. -/
theorem check_base {M : SS} {thr : Nat} {rs : List Rival} {a i : Nat} {t1 t2 t3 t4 : Tree} (h0 : Nat.beq (digit a i) 0 = true)
    (h1 : check M thr rs (put a i .A) t1 = true) (h2 : check M thr rs (put a i .C) t2 = true)
    (h3 : check M thr rs (put a i .G) t3 = true) (h4 : check M thr rs (put a i .U) t4 = true) :
    check M thr rs a (.base i t1 t2 t3 t4) = true := by rw [check, h0, h1, h2, h3, h4]; rfl

/-! ## The target, and the main theorem -/

def content : SS → SS
  | .arc x _ => x
  | _ => .nil

/-- The full target: the motif with the contents `fl` of its leaf pairs; if the motif does not contain the exterior loop, its outermost pair is
the marked pair of the context `C`. -/
def place (root : Bool) (C : Ctx) (fl : Nat → SS) (M : SS) : SS := bif root then plug fl 0 M else C.fill (content (plug fl 0 M))

theorem sumV {w : List Base} {ls : List Nat} {fl : Nat → SS} {b : Nat} {root : Bool} {n : Nat} (hroot : root = true → b = 0 ∧ phi ls fl b n = w.length) :
    ∀ {ts : List Item}, ts.all (localOK ls root n) = true → sumv (val w ls fl b) ts = sumF n (fun s => site w (phi ls fl b s)) ts
  | [], _ => rfl
  | t :: ts, h => by
    simp only [List.all_cons, Bool.and_eq_true] at h
    simp only [sumv, sumF, val_local h.1 hroot, sumV hroot h.2]

theorem groupCosts_spec {n a : Nat} {f : Nat → Base} (ha : AgreesF a f) : ∀ (gs : List Group),
    (∀ g ∈ gs, ∀ v ∈ g.vars, v.1 ≠ v.2 → legalGU (f v.1) (f v.2) = true) →
    gs.length * 100000 + sumF n f (gains gs) - sumF n f (losses gs) ≤ groupCosts n a gs ∨ 1000000000 ≤ groupCosts n a gs
  | [], _ => by simp [gains, losses, sumF, groupCosts]
  | g :: gs, h => by
    have ih := groupCosts_spec (n := n) ha gs fun x hx => h x (List.mem_cons_of_mem _ hx)
    have h1 := groupMax_spec (n := n) (g := g) g.vars (h g (List.mem_cons_self ..)) _ (ha.mask (varSites g.vars))
    have app : ∀ x y : List Item, sumF n f (x ++ y) = sumF n f x + sumF n f y := by
      intro x y
      induction x with
      | nil => simp [sumF]
      | cons t ts ih => simp only [List.cons_append, sumF, ih]; omega
    simp only [gains, losses, groupCosts, app, groupCost, force_eq, List.length_cons, Nat.add_zero]
    omega

theorem leaf_arc : ∀ (S : SS) (i l : Nat), l ∈ leaves i S → (l, l + 1) ∈ S.arcs i
  | .nil, _, _, h => by simp [leaves] at h
  | .dot r, i, l, h => leaf_arc r (i + 1) l h
  | .arc x r, i, l, h => by
    simp only [leaves, List.mem_append] at h
    simp only [SS.arcs, List.mem_cons, List.mem_append]
    rcases h with h | h
    · cases hx : isNil x with
      | true =>
        rw [hx] at h
        simp only [Bool.cond_true, List.mem_singleton] at h
        have e := eq_nil hx
        subst e; subst h
        exact Or.inl rfl
      | false =>
        rw [hx] at h
        exact Or.inr (Or.inl (leaf_arc x (i + 1) l h))
    · exact Or.inr (Or.inr (leaf_arc r _ l h))

/-- Shape of a motif without the exterior loop. -/
theorem shape_inner {M : SS} (h : shapeOK false M = true) : ∃ x, M = .arc x .nil := by
  match M, h with
  | .arc x .nil, _ => exact ⟨x, rfl⟩

theorem plug_single (fl : Nat → SS) (x : SS) : plug fl 0 (.arc x .nil) = .arc (inner fl 0 x) .nil := rfl

/-- First site of the motif in the full word. -/
def start (root : Bool) (C : Ctx) : Nat := bif root then 0 else C.pos

section
variable {w : List Base} {root : Bool} {C : Ctx} {fl : Nat → SS} {M S : SS}

/-- Legal pairs and the limit of 30 pass from the target to its motif. -/
theorem place_motif (hs : shapeOK root M = true) (hT : Valid w (place root C fl M)) :
    (full w).ok (start root C) (plug fl 0 M) = true ∧ cap (plug fl 0 M) = true := by
  cases root with
  | true => exact ⟨hT.1.2, hT.2⟩
  | false =>
    obtain ⟨x, rfl⟩ := shape_inner hs
    have h1 := (Ctx.ok_fill (full w) C 0 hT.1.2).1
    have h2 := (Ctx.cap_fill C hT.2).1
    simp only [Nat.zero_add] at h1
    constructor
    · simp only [start, Bool.cond_false, plug_single, Loops.ok, Bool.and_true, Bool.and_eq_true]
      exact h1
    · simp only [plug_single, cap, Bool.and_true, Bool.and_eq_true]
      exact h2

/-- A rival motif with the same size gives a structure of the same word, and different motifs give different structures. -/
theorem place_rival (hs : shapeOK root M = true) (hs' : shapeOK root S = true) (hsz : (plug fl 0 S).size = (plug fl 0 M).size)
    (hok : (full w).ok (start root C) (plug fl 0 S) = true) (hcap : cap (plug fl 0 S) = true) (hne : plug fl 0 S ≠ plug fl 0 M)
    (hT : Valid w (place root C fl M)) : Valid w (place root C fl S) ∧ place root C fl S ≠ place root C fl M := by
  cases root with
  | true => exact ⟨⟨⟨hsz.trans hT.1.1, hok⟩, hcap⟩, hne⟩
  | false =>
    obtain ⟨x, rfl⟩ := shape_inner hs
    obtain ⟨y, rfl⟩ := shape_inner hs'
    have h1 := (Ctx.ok_fill (full w) C 0 hT.1.2).2
    have h2 := (Ctx.cap_fill C hT.2).2
    simp only [plug_single, SS.size, Nat.add_zero] at hsz hne
    have e : (inner fl 0 x).size = (inner fl 0 y).size := by omega
    simp only [start, Bool.cond_false, plug_single, Loops.ok, Bool.and_true, Bool.and_eq_true] at hok
    simp only [plug_single, cap, Bool.and_true, Bool.and_eq_true] at hcap
    simp only [Nat.zero_add] at h1
    refine ⟨⟨⟨(C.sim e).size.symm.trans hT.1.1, h1 _ e hok.2⟩, h2 _ e hcap.1 hcap.2⟩, fun h => hne ?_⟩
    have h3 : inner fl 0 y = inner fl 0 x := C.inj h
    rw [h3]

/-- **Boundary decomposition.**  The energy difference of two structures that differ only in the motif is the difference of the local terms. -/
theorem place_energy {ls : List Nat} (hw : wf ls 0 M = true) (hw' : wf ls 0 S = true) (hs : shapeOK root M = true) (hs' : shapeOK root S = true)
    (hsz : (plug fl 0 S).size = (plug fl 0 M).size) :
    energy w (place root C fl S) + sumv (val w ls fl (start root C)) (items root M) =
      energy w (place root C fl M) + sumv (val w ls fl (start root C)) (items root S) := by
  have a1 := sumv_arcs (fl := fl) (b := start root C) w M 0 hw
  have a2 := sumv_arcs (fl := fl) (b := start root C) w S 0 hw'
  cases root with
  | true =>
    have e1 := sumv_ext (fl := fl) (b := start true C) w M 0 hw
    have e2 := sumv_ext (fl := fl) (b := start true C) w S 0 hw'
    simp only [items, Bool.cond_true, SS.items, sumv_append, a1, a2, e1, e2, place]
    simp only [energy, Loops.energy, phi, start, Bool.cond_true]; omega
  | false =>
    obtain ⟨x, rfl⟩ := shape_inner hs
    obtain ⟨y, rfl⟩ := shape_inner hs'
    simp only [plug_single, SS.size, Nat.add_zero] at hsz
    have e : (inner fl 0 x).size = (inner fl 0 y).size := by omega
    have h1 := Ctx.loops_fill (full w) C e 0
    have h2 := (C.sim e).ext (full w) 0
    simp only [plug_single, Loops.loops, phi, start, Bool.cond_false, Int.add_zero] at a1 a2
    simp only [items, Bool.cond_false, place, plug_single, content, start]
    simp only [energy, Loops.energy]
    simp only [Nat.zero_add] at h1
    omega

end

/-- **Soundness of motif certificates.**  If the certificate passes, every full target that contains the motif has, for every word, a rival
among the structures considered by RNAfold with energy below `E(target) + thr`. -/
theorem exists_rival {root : Bool} {M : SS} {thr : Nat} {rs : List Rival} {t : Tree} (hthr : thr ≤ 1) (hM : motifOK root M = true)
    (hr : rs.all (rivalOK root M) = true) (ht : check M thr rs 0 t = true) (C : Ctx) (fl : Nat → SS) (w : List Base)
    (hT : Valid w (place root C fl M)) :
    ∃ S, Valid w S ∧ S ≠ place root C fl M ∧ energy w S < energy w (place root C fl M) + thr := by
  simp only [motifOK, Bool.and_eq_true] at hM
  obtain ⟨hwf, hsh⟩ := hM
  -- `f s` is the letter of the full word at site `s` of the motif
  obtain ⟨ls, hls⟩ : ∃ ls, ls = leaves 0 M := ⟨_, rfl⟩
  obtain ⟨b, hb⟩ : ∃ b, b = start root C := ⟨_, rfl⟩
  obtain ⟨f, hf⟩ : ∃ f : Nat → Base, f = fun s => site w (phi ls fl b s) := ⟨_, rfl⟩
  rw [← hls] at hwf
  obtain ⟨hok, hcapM⟩ := place_motif hsh hT
  rw [← hb] at hok
  have hp := (ok_plug (fl := fl) (b := b) w M 0 hwf).1 hok
  have hcl := ((cap_plug M 0).1 hcapM).2
  rw [← hls] at hcl hp
  have pairIff : ∀ i j, (full w).pair i j = true ↔ i + 4 ≤ j ∧ legalGU (site w i) (site w j) = true := by intro i j; simp [loopsOf]
  have hlegal : ∀ p ∈ M.arcs 0, legalGU (f p.1) (f p.2) = true := fun p h => by rw [hf]; exact ((pairIff _ _).1 (hp.1 p h)).2
  obtain ⟨r, hrm, a, ha, hleaf⟩ := check_spec hlegal t 0 (agreesF_zero f) ht
  have hR := List.all_eq_true.1 hr r hrm
  simp only [rivalOK, Bool.and_eq_true, decide_eq_true_eq] at hR
  rw [← hls] at hR
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hne, hsz⟩, hcap⟩, hwfS⟩, hlv⟩, hshS⟩, hspan⟩, harc⟩, hperm⟩, hloc⟩, hvars⟩ := hR
  have hsz := Nat.eq_of_beq_eq_true hsz
  simp only [leafOK, Bool.and_eq_true, List.all_eq_true, Nat.blt_eq, Nat.ble_eq] at hleaf
  obtain ⟨hnew, hlen, hlt⟩ := hleaf
  -- leaf pairs enclose at least three sites
  have hleafspan : ∀ l ∈ ls, phi ls fl b l + 4 ≤ phi ls fl b (l + 1) := fun l hl =>
    ((pairIff _ _).1 (hp.1 (l, l + 1) (leaf_arc M 0 l (by rw [← hls]; exact hl)))).1
  -- the pairs of the rival are legal and enclose at least three sites
  have hSp : ∀ p ∈ r.S.arcs 0, (full w).pair (phi ls fl b p.1) (phi ls fl b p.2) = true := by
    intro p h
    refine (pairIff _ _).2 ⟨?_, ?_⟩
    · have := List.all_eq_true.1 hspan p h
      simp only [Bool.or_eq_true, Nat.ble_eq, List.any_eq_true, Bool.and_eq_true] at this
      rcases this with h4 | ⟨l, hl, h1, h2⟩
      · have := phi_mono (ls := ls) (fl := fl) (b := b) (show p.1 ≤ p.2 by omega); omega
      · have e1 := phi_mono (ls := ls) (fl := fl) (b := b) h1
        have e2 := phi_mono (ls := ls) (fl := fl) (b := b) h2
        have e3 := hleafspan l hl
        omega
    · have := List.all_eq_true.1 harc p h
      simp only [Bool.or_eq_true, List.contains_iff_mem] at this
      have goal : legalGU (f p.1) (f p.2) = true := by
        rcases this with h1 | h1
        · exact hlegal p h1
        · have h2 := hnew p h1
          rw [ha.eq h2.1.1, ha.eq h2.1.2]; exact h2.2
      rw [hf] at goal; exact goal
  have hSok : (full w).ok b (plug fl 0 r.S) = true := (ok_plug (fl := fl) (b := b) w r.S 0 hwfS).2 ⟨hSp, by rw [hlv]; exact hp.2⟩
  have hScap : cap (plug fl 0 r.S) = true := (cap_plug r.S 0).2 ⟨hcap, by rw [hlv]; exact hcl⟩
  have e1 := phi_size (fl := fl) (b := b) r.S 0 hwfS
  have e2 := phi_size (fl := fl) (b := b) M 0 hwf
  have hSsz : (plug fl 0 r.S).size = (plug fl 0 M).size := by rw [hsz] at e1; omega
  have hSne : plug fl 0 r.S ≠ plug fl 0 M := fun e => hne (plug_inj (ls := ls) r.S M 0 hwfS hwf e)
  obtain ⟨hV, hD⟩ := place_rival hsh hshS hSsz (by rw [← hb]; exact hSok) hScap hSne hT
  refine ⟨place root C fl r.S, hV, hD, ?_⟩
  -- energies
  have hroot : root = true → b = 0 ∧ phi ls fl b M.size = w.length := by
    intro h
    have e3 := hT.1.1
    simp only [place, h, Bool.cond_true] at e3
    have e4 : b = 0 := by rw [hb, h]; rfl
    refine ⟨e4, ?_⟩
    simp only [Nat.zero_add, phi] at e2
    rw [e2, e3, e4, Nat.zero_add]
  have hE := place_energy (w := w) (C := C) (fl := fl) hwf hwfS hsh hshS hSsz
  rw [← hb] at hE
  have hsum : sumv (val w ls fl b) (items root r.S) + sumF M.size f (losses r.groups) =
      sumv (val w ls fl b) (items root M) + sumF M.size f (gains r.groups) := by
    have h1 := sumv_perm (f := val w ls fl b) (List.isPerm_iff.1 hperm)
    rw [sumv_append, sumv_append, sumV hroot hloc.1, sumV hroot hloc.2] at h1
    rw [hf]; exact h1
  have hbound := groupCosts_spec (n := M.size) ha r.groups (fun g hg v hv hne' => by
    have := List.all_eq_true.1 (List.all_eq_true.1 hvars g hg) v hv
    simp only [Bool.or_eq_true, List.contains_iff_mem] at this
    rcases this with h1 | h1
    · exact absurd (Nat.eq_of_beq_eq_true h1) hne'
    · exact hlegal v h1)
  omega

/-- **Strict certificates.**  The target is not a minimum-free-energy structure of any word, not even a tied one. -/
theorem never_mfe {root : Bool} {M : SS} {rs : List Rival} {t : Tree} (hM : motifOK root M = true)
    (hr : rs.all (rivalOK root M) = true) (ht : check M 0 rs 0 t = true) (C : Ctx) (fl : Nat → SS) (w : List Base) :
    ¬ IsMFE w (place root C fl M) := by
  intro h
  obtain ⟨S, h1, _, h3⟩ := exists_rival (by omega) hM hr ht C fl w h.1
  have := h.2 S h1
  omega

/-- **Non-strict certificates.**  The target is not the unique minimum-free-energy structure of any word. -/
theorem never_unique {root : Bool} {M : SS} {rs : List Rival} {t : Tree} (hM : motifOK root M = true)
    (hr : rs.all (rivalOK root M) = true) (ht : check M 1 rs 0 t = true) (C : Ctx) (fl : Nat → SS) (w : List Base) :
    ¬ IsUniqueMFE w (place root C fl M) := by
  intro h
  obtain ⟨S, h1, h2, h3⟩ := exists_rival (by omega) hM hr ht C fl w h.1
  have := h.2 S h1 h2
  omega

/-- Without the limit of 30 there are more rivals, so the conclusion also holds for the model without the limit, if the target obeys it. -/
theorem not_designable_of {T : SS} (hcap : cap T = true) (h : ∀ w, ¬ IsUniqueMFE w T) : ¬ Designable T := by
  rintro ⟨w, g, h1, h2, h3⟩
  exact h w ⟨⟨h2, hcap⟩, fun S hS hne => by have := h3 S hS.1 hne; show (full w).energy T < (full w).energy S; omega⟩

end Motif
