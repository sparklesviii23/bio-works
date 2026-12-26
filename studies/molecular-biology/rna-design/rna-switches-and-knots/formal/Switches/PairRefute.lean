/-
Decision-tree certificates for impossible two-state pairs in the Full Turner 2004 model.

A certificate for "no word has `{T₁, T₂}` as its strict two best structures" is a tree that splits on the letters of single sites.  A leaf names
* a pair of `T₁` or `T₂` whose letters are decided and illegal, or
* a rival `S` different from `T₁` and `T₂` that is compatible with every word reaching the leaf and costs at most as much as one of the two targets on all
  of them.  Common loops cancel, open letters enter through the maximum or minimum of each loop term (`FullTurner/Refute.lean`).
Author: Pomirleanu Vlad-Andrei
-/
import Switches.Defs
namespace Switches
open Turner (Base SS site legalGU Item cancel)
open FullTurner

inductive PTree where
  | leaf (k : Nat)
  /-- the pair `(i, j)` of a target is illegal -/
  | bad (i j : Nat)
  /-- split on the letter at `i` -/
  | base (i : Nat) (a c g u : PTree)

/-- A rival together with the target it is compared with (`true`: the second one). -/
structure PRival where
  second : Bool
  r : Rival

/-- The data of a rival are correct. -/
def privalOK (n : Nat) (T₁ T₂ : SS) (x : PRival) : Bool :=
  let T := bif x.second then T₂ else T₁
  decide (x.r.S ≠ T₁) && decide (x.r.S ≠ T₂) && x.r.S.size == n && ((x.r.S.arcs 0).all fun p => decide (p.1 + 4 ≤ p.2)) &&
  decide (cancel x.r.S.items T.items = (x.r.gain, x.r.loss)) &&
  ((x.r.S.arcs 0).all fun p => (T₁.arcs 0).contains p || (T₂.arcs 0).contains p || x.r.new.contains p) &&
  (x.r.gain.all fun t => (pairsOf t).all fun p => (x.r.S.arcs 0).contains p && (sitesOf n t).contains p.1 && (sitesOf n t).contains p.2) &&
  (x.r.loss.all fun t => (pairsOf t).all fun p => (T.arcs 0).contains p && (sitesOf n t).contains p.1 && (sitesOf n t).contains p.2)

def checkPTree (n : Nat) (arcs : List (Nat × Nat)) (rs : List PRival) : Nat → PTree → Bool
  | a, .leaf k =>
    match rs[k]? with
    | some x => leafOK true n 1 a x.r
    | none => false
  | a, .bad i j => arcs.contains (i, j) && decided a i && decided a j && !legalGU (fill a i) (fill a j)
  | a, .base i ta tc tg tu =>
    Nat.beq (digit a i) 0 && (checkPTree n arcs rs (put a i .A) ta && (checkPTree n arcs rs (put a i .C) tc &&
    (checkPTree n arcs rs (put a i .G) tg && checkPTree n arcs rs (put a i .U) tu)))

theorem costs_bound {n : Nat} {w : List Base} {a : Nat} {arcs : List (Nat × Nat)} (ha : Agrees a w)
    (hl : ∀ p ∈ arcs, legalGU (site w p.1) (site w p.2) = true) : ∀ ts : List Item,
    (ts.all fun t => (pairsOf t).all fun p => arcs.contains p && (sitesOf n t).contains p.1 && (sitesOf n t).contains p.2) = true →
    total true n (site w) ts + ts.length * shift ≤ costs true n true a ts ∧ ts.length * shift - total true n (site w) ts ≤ costs true n false a ts
  | [], _ => by simp [total, costs]
  | t :: ts, h => by
    simp only [List.all_cons, Bool.and_eq_true, List.all_eq_true, List.contains_iff_mem] at h
    obtain ⟨h2, h3⟩ := h
    have ih := costs_bound ha hl ts (by simpa [List.all_eq_true] using h3)
    have he := cost_spec (d2 := true) (n := n) ha (t := t)
      (by simp only [legalItem, List.all_eq_true]; exact fun p hp => hl p (h2 p hp).1.1) (fun p hp => ⟨(h2 p hp).1.2, (h2 p hp).2⟩)
    simp only [total, costs, List.length_cons, shift] at *
    omega

theorem checkPTree_sound {T₁ T₂ : SS} {rs : List PRival} {w : List Base} (hr : rs.all (privalOK w.length T₁ T₂) = true) (c1 : Compat w T₁)
    (c2 : Compat w T₂) (hw : ∀ S, Compat w S → S ≠ T₁ → S ≠ T₂ → max (energy w T₁) (energy w T₂) + 1 ≤ energy w S) (t : PTree) :
    ∀ a : Nat, Agrees a w → checkPTree w.length (T₁.arcs 0 ++ T₂.arcs 0) rs a t = true → False := by
  have h1 := (ok_iff_arcs true w T₁ 0).mp c1.2
  have h2 := (ok_iff_arcs true w T₂ 0).mp c2.2
  induction t with
  | leaf k =>
    intro a ha h
    simp only [checkPTree] at h
    cases hk : rs[k]? with
    | none => rw [hk] at h; simp at h
    | some x =>
      rw [hk] at h
      simp only [leafOK, Bool.and_eq_true, List.all_eq_true, Nat.blt_eq] at h
      obtain ⟨hnew, hlt⟩ := h
      have hS := List.all_eq_true.mp hr x (List.mem_of_getElem? hk)
      simp only [privalOK, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hS
      obtain ⟨⟨⟨⟨⟨⟨⟨hne1, hne2⟩, hsz⟩, hspan⟩, hcan⟩, harc⟩, hgain⟩, hloss⟩ := hS
      have hSl : ∀ p ∈ x.r.S.arcs 0, legalGU (site w p.1) (site w p.2) = true := by
        intro p hp
        have := List.all_eq_true.1 harc p hp
        simp only [Bool.or_eq_true, List.contains_iff_mem] at this
        rcases this with (hm | hm) | hm
        · exact (h1 p hm).2
        · exact (h2 p hm).2
        · have := hnew p hm
          rw [ha.eq this.1.1, ha.eq this.1.2]
          exact this.2
      have hc : Compat w x.r.S := ⟨hsz, (ok_iff_arcs true w x.r.S 0).mpr fun p hp => ⟨by simpa using List.all_eq_true.1 hspan p hp, hSl p hp⟩⟩
      have h3 := hw x.r.S hc hne1 hne2
      have hT : ∀ p ∈ (bif x.second then T₂ else T₁).arcs 0, legalGU (site w p.1) (site w p.2) = true := by
        cases x.second
        · exact fun p hp => (h1 p hp).2
        · exact fun p hp => (h2 p hp).2
      have h4 : energy w (bif x.second then T₂ else T₁) + 1 ≤ energy w x.r.S := by
        cases x.second <;> simp only [Bool.cond_true, Bool.cond_false] <;> omega
      change (loopsOf true w).energy _ + 1 ≤ (loopsOf true w).energy _ at h4
      rw [energy_eq_total, energy_eq_total] at h4
      have h5 := total_cancel true w.length (site w) x.r.S.items (bif x.second then T₂ else T₁).items
      rw [hcan] at h5
      have h6 := costs_bound ha hSl x.r.gain hgain
      have h7 := costs_bound ha hT x.r.loss hloss
      simp only [shift] at h5 h6 h7
      omega
  | bad i j =>
    intro a ha h
    simp only [checkPTree, Bool.and_eq_true, List.contains_iff_mem, List.mem_append, Bool.not_eq_true'] at h
    obtain ⟨⟨⟨hm, hi⟩, hj⟩, hl⟩ := h
    rw [← ha.eq hi, ← ha.eq hj] at hl
    have : legalGU (site w i) (site w j) = true := hm.elim (fun hm => (h1 _ hm).2) fun hm => (h2 _ hm).2
    rw [hl] at this
    exact absurd this (by decide)
  | base i ta tc tg tu g1 g2 g3 g4 =>
    intro a ha h
    simp only [checkPTree, Bool.and_eq_true] at h
    obtain ⟨hf, k1, k2, k3, k4⟩ := h
    have hi := Nat.eq_of_beq_eq_true hf
    match hx : site w i with
    | .A => exact g1 _ (ha.put hi hx) k1
    | .C => exact g2 _ (ha.put hi hx) k2
    | .G => exact g3 _ (ha.put hi hx) k3
    | .U => exact g4 _ (ha.put hi hx) k4

/-- **Soundness of pair trees**: no word has `{T₁, T₂}` as its strict two best structures. -/
theorem impossible_of_tree {T₁ T₂ : SS} {rs : List PRival} {t : PTree} (hr : rs.all (privalOK T₁.size T₁ T₂) = true)
    (h : checkPTree T₁.size (T₁.arcs 0 ++ T₂.arcs 0) rs 0 t = true) : ¬ TwoStateDesignable T₁ T₂ := by
  rintro ⟨w, bal, gap, hw⟩
  have hn := hw.compat₁.1
  rw [hn] at hr h
  refine checkPTree_sound hr hw.compat₁ hw.compat₂ (fun S hS n1 n2 => ?_) t 0 (agrees_zero w) h
  have := hw.third S hS n1 n2
  have := hw.gap_pos
  omega

end Switches
