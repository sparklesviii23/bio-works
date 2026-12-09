/-
Neutral networks: the graph of all words with the same unique optimum.

* `NN T`: vertices are the words with `T` as unique minimum-free-energy structure, edges are point mutations (Hamming distance 1).
* `NNx T`: the same vertices; besides point mutations both letters of one pair of `T` may be exchanged at the same time.
* `orientation`: along every path of point mutations each pair of `T` keeps its orientation (purine on the 5' side or on the 3' side).
  This holds for every target and every word; two designs with opposite orientation of one pair are never connected.
* `card_components_of_list`: from the complete list of all designs of a target, the exact number of connected components.
* `classify`: soundness of decision trees that prove the completeness of such a list.
Author: Pomirleanu Vlad-Andrei
-/
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.InformationTheory.Hamming
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.Finite.Prod
import Mathlib.Data.Fintype.Pi
import FullTurner.Arcs
import FullTurner.Refute
namespace Frontiers
open FullTurner
open Turner (Base SS site legalGU)

/-! ## Hamming distance of words -/

/-- Number of sites with different letters (surplus sites count as different). -/
def hdist : List Base → List Base → Nat
  | [], v => v.length
  | u, [] => u.length
  | a :: u, b :: v => (if a = b then 0 else 1) + hdist u v

theorem hdist_comm : ∀ u v, hdist u v = hdist v u
  | [], [] => rfl
  | [], _ :: _ => rfl
  | _ :: _, [] => rfl
  | a :: u, b :: v => by simp only [hdist, hdist_comm u v, eq_comm]

theorem hdist_self : ∀ u, hdist u u = 0
  | [] => rfl
  | a :: u => by simp [hdist, hdist_self u]

/-- On words of equal length this is the Hamming distance of Mathlib. -/
theorem hdist_eq_hammingDist : ∀ {n : Nat} (x y : Fin n → Base), hdist (List.ofFn x) (List.ofFn y) = hammingDist x y
  | 0, x, y => by simp [hdist, hammingDist]
  | n + 1, x, y => by
    have ih := hdist_eq_hammingDist (fun i : Fin n => x i.succ) (fun i => y i.succ)
    rw [List.ofFn_succ, List.ofFn_succ, hdist, ih]
    unfold hammingDist
    rw [Fin.card_filter_univ_succ]
    by_cases h : x 0 = y 0 <;> simp [h, Nat.add_comm]

/-- Words at distance 1 differ in exactly one site. -/
theorem point_mutation : ∀ {u v : List Base}, u.length = v.length → hdist u v = 1 →
    ∃ s, s < u.length ∧ site u s ≠ site v s ∧ ∀ t, t ≠ s → site u t = site v t
  | [], [], _, h => by simp [hdist] at h
  | [], _ :: _, h, _ => by simp at h
  | _ :: _, [], h, _ => by simp at h
  | a :: u, b :: v, hl, h => by
    simp only [List.length_cons, Nat.add_right_cancel_iff] at hl
    simp only [hdist] at h
    by_cases hab : a = b
    · subst hab
      obtain ⟨s, h1, h2, h3⟩ := point_mutation hl (by simpa using h)
      refine ⟨s + 1, by simpa using h1, by simpa [site] using h2, fun t ht => ?_⟩
      cases t with
      | zero => rfl
      | succ t => have := h3 t (by omega); simpa [site] using this
    · rw [ite_eq_right hab] at h
      have h0 : hdist u v = 0 := by omega
      refine ⟨0, by simp, by simpa [site] using hab, fun t ht => ?_⟩
      obtain ⟨t, rfl⟩ : ∃ k, t = k + 1 := ⟨t - 1, by omega⟩
      have : u = v := eq_of_hdist_zero hl h0
      simp [site, this]
where
  eq_of_hdist_zero : ∀ {u v : List Base}, u.length = v.length → hdist u v = 0 → u = v
    | [], [], _, _ => rfl
    | [], _ :: _, h, _ => by simp at h
    | _ :: _, [], h, _ => by simp at h
    | a :: u, b :: v, hl, h => by
      simp only [List.length_cons, Nat.add_right_cancel_iff] at hl
      simp only [hdist] at h
      by_cases hab : a = b
      · rw [hab, eq_of_hdist_zero hl (by omega)]
      · rw [ite_eq_right hab] at h; omega

/-! ## Neutral networks -/

/-- The words that have `T` as their unique minimum-free-energy structure. -/
abbrev Designs (T : SS) : Type := {w : List Base // UniqueMFE w T 1}

theorem length_design {T : SS} (w : Designs T) : w.1.length = T.size := w.2.2.1.1.symm

/-- **The neutral network of `T`**: designs of `T`, joined by point mutations. -/
def NN (T : SS) : SimpleGraph (Designs T) where
  Adj u v := hdist u.1 v.1 = 1
  symm := ⟨fun u v h => by rw [hdist_comm]; exact h⟩
  loopless := ⟨fun u h => by rw [hdist_self] at h; omega⟩

/-- The words differ only in one pair of `T` (in one or in both letters). -/
def PairExchange (T : SS) (u v : List Base) : Prop := u ≠ v ∧ ∃ p ∈ T.arcs 0, ∀ s, s ≠ p.1 → s ≠ p.2 → site u s = site v s

/-- The neutral network with the larger set of moves: point mutations, and replacements of both letters of one target pair. -/
def NNx (T : SS) : SimpleGraph (Designs T) where
  Adj u v := hdist u.1 v.1 = 1 ∨ PairExchange T u.1 v.1
  symm := ⟨fun u v h => h.imp (fun h => by rw [hdist_comm]; exact h) fun h => ⟨h.1.symm, h.2.imp fun p hp => ⟨hp.1, fun s a b => (hp.2 s a b).symm⟩⟩⟩
  loopless := ⟨fun u h => h.elim (fun h => by rw [hdist_self] at h; omega) fun h => h.1 rfl⟩

theorem NN_le_NNx (T : SS) : NN T ≤ NNx T := fun _ _ h => Or.inl h

instance : Fintype Base := ⟨{.A, .C, .G, .U}, fun x => by cases x <;> decide⟩

instance (T : SS) : Finite (Designs T) := by
  refine Finite.of_injective (fun w : Designs T => fun i : Fin T.size => site w.1 i) fun u v h => Subtype.ext ?_
  refine List.ext_getElem (by rw [length_design u, length_design v]) fun i h1 h2 => ?_
  have := congrFun h ⟨i, by rw [← length_design u]; exact h1⟩
  simpa [site, List.getD_eq_getElem?_getD, List.getElem?_eq_getElem, h1, h2] using this

instance (T : SS) (G : SimpleGraph (Designs T)) : Finite G.ConnectedComponent := Quot.finite _

/-! ## Orientation of pairs -/

def purine : Base → Bool
  | .A | .G => true
  | .C | .U => false

theorem purine_of_legal {x y : Base} (h : legalGU x y = true) : purine x = !purine y := by
  cases x <;> cases y <;> first | rfl | simp [legalGU] at h

theorem orientation_adj {T : SS} {u v : Designs T} (h : (NN T).Adj u v) {p : Nat × Nat} (hp : p ∈ T.arcs 0) :
    purine (site u.1 p.1) = purine (site v.1 p.1) := by
  obtain ⟨s, _, _, hs⟩ := point_mutation (by rw [length_design u, length_design v]) h
  have hu := ((ok_iff_arcs true u.1 T 0).1 u.2.2.1.2 p hp).2
  have hv := ((ok_iff_arcs true v.1 T 0).1 v.2.2.1.2 p hp).2
  have hr := arcs_range T 0 p hp
  by_cases h1 : p.1 = s
  · rw [purine_of_legal hu, purine_of_legal hv, hs p.2 (by omega)]
  · rw [hs p.1 h1]

/-- **Orientation is an invariant of every connected component**, for every target and every pair of it. -/
theorem orientation {T : SS} {u v : Designs T} (h : (NN T).Reachable u v) {p : Nat × Nat} (hp : p ∈ T.arcs 0) :
    purine (site u.1 p.1) = purine (site v.1 p.1) := by
  obtain ⟨q⟩ := h
  induction q with
  | nil => rfl
  | cons ha _ ih => exact (orientation_adj ha hp).trans ih

/-- Two designs with opposite orientation of some pair are not connected: every path of point mutations leaves the neutral network. -/
theorem disconnected_of_orientation {T : SS} {u v : Designs T} {p : Nat × Nat} (hp : p ∈ T.arcs 0)
    (h : purine (site u.1 p.1) ≠ purine (site v.1 p.1)) : ¬ (NN T).Reachable u v := fun hr => h (orientation hr hp)

/-- The orientations of all pairs of `T`. -/
def orientations (T : SS) (w : List Base) : List Bool := (T.arcs 0).map fun p => purine (site w p.1)

theorem orientations_eq {T : SS} {u v : Designs T} (h : (NN T).Reachable u v) : orientations T u.1 = orientations T v.1 :=
  List.map_congr_left fun _ hp => orientation h hp

/-- **As many components as realised orientations**: `k` designs with pairwise different orientations lie in `k` different components. -/
theorem components_ge {T : SS} {k : Nat} (f : Fin k → Designs T) (hf : Function.Injective fun i => orientations T (f i).1) :
    k ≤ Nat.card (NN T).ConnectedComponent := by
  have h : Function.Injective fun i => (NN T).connectedComponentMk (f i) := fun i j hij =>
    hf (orientations_eq (SimpleGraph.ConnectedComponent.exact hij))
  simpa using Nat.card_le_card_of_injective _ h

/-! ## The exact number of components -/

theorem card_components {V : Type} (G : SimpleGraph V) {k : Nat} (f : V → Fin k) (hs : Function.Surjective f)
    (h : ∀ u v, f u = f v ↔ G.Reachable u v) : Nat.card G.ConnectedComponent = k := by
  have hb : Function.Bijective (SimpleGraph.ConnectedComponent.lift f fun u v p _ => (h u v).2 p.reachable) := by
    refine ⟨?_, fun i => ?_⟩
    · intro a b
      refine SimpleGraph.ConnectedComponent.ind₂ (fun u v huv => ?_) a b
      exact SimpleGraph.ConnectedComponent.sound ((h u v).1 huv)
    · obtain ⟨u, hu⟩ := hs i
      exact ⟨G.connectedComponentMk u, hu⟩
  rw [Nat.card_eq_of_bijective _ hb, Nat.card_fin]

/-- The label of a word in a list. -/
def labelOf : List (List Base × Nat) → List Base → Nat
  | [], _ => 0
  | e :: l, w => if e.1 = w then e.2 else labelOf l w

/-- Every entry is the first one with its label, or related to an earlier entry with the same label. -/
def linked (adj : List Base → List Base → Bool) : List (List Base × Nat) → List (List Base × Nat) → Bool
  | _, [] => true
  | seen, e :: l => ((!seen.any fun x => Nat.beq x.2 e.2) || seen.any fun x => Nat.beq x.2 e.2 && adj x.1 e.1) && linked adj (seen ++ [e]) l

/-- All conditions on a labelled list: labels below `k`, every label occurs, related words have equal labels, equal labels are linked. -/
def labelCheck (adj : List Base → List Base → Bool) (k : Nat) (l : List (List Base × Nat)) : Bool :=
  (l.all fun e => Nat.blt e.2 k && Nat.beq (labelOf l e.1) e.2) && ((List.range k).all fun i => l.any fun e => Nat.beq e.2 i) &&
  (l.all fun e => l.all fun d => !adj e.1 d.1 || Nat.beq e.2 d.2) && linked adj [] l

private theorem linked_spec {adj : List Base → List Base → Bool} {R : List Base → List Base → Prop} (hrefl : ∀ u, R u u)
    (hsym : ∀ u v, R u v → R v u) (htr : ∀ u v w, R u v → R v w → R u w) (l : List (List Base × Nat)) : ∀ seen,
    (∀ u ∈ seen ++ l, ∀ v ∈ seen ++ l, adj u.1 v.1 = true → R u.1 v.1) →
    (∀ u ∈ seen, ∀ v ∈ seen, u.2 = v.2 → R u.1 v.1) → linked adj seen l = true → ∀ u ∈ seen ++ l, ∀ v ∈ seen ++ l, u.2 = v.2 → R u.1 v.1 := by
  induction l with
  | nil => intro seen _ h _; simpa using h
  | cons e l ih =>
    intro seen ha hs h
    simp only [linked, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', List.any_eq_false, List.any_eq_true] at h
    have hmem : ∀ u, u ∈ seen ++ e :: l ↔ u ∈ (seen ++ [e]) ++ l := by intro u; simp
    have key : ∀ u ∈ seen, u.2 = e.2 → R u.1 e.1 := by
      intro u hu hue
      rcases h.1 with h1 | ⟨x, hx, hxe, hxa⟩
      · exact absurd (by rw [hue]; exact Nat.beq_refl _) (h1 u hu)
      · have hxe := Nat.eq_of_beq_eq_true hxe
        exact htr _ _ _ (hs u hu x hx (hue.trans hxe.symm)) (ha x (by simp [hx]) e (by simp) hxa)
    have := ih (seen ++ [e]) (fun u hu v hv => ha u ((hmem u).2 hu) v ((hmem v).2 hv)) (by
      intro u hu v hv huv
      simp only [List.mem_append, List.mem_singleton] at hu hv
      rcases hu with hu | rfl <;> rcases hv with hv | rfl
      · exact hs u hu v hv huv
      · exact key u hu huv
      · exact hsym _ _ (key v hv huv.symm)
      · exact hrefl _) h.2
    intro u hu v hv
    exact this u ((hmem u).1 hu) v ((hmem v).1 hv)

private theorem labelOf_mem {l : List (List Base × Nat)} {w : List Base} (h : w ∈ l.map Prod.fst) : (w, labelOf l w) ∈ l := by
  induction l with
  | nil => simp at h
  | cons e l ih =>
    simp only [labelOf]
    by_cases he : e.1 = w
    · subst he; simp
    · rw [ite_eq_right he]
      simp only [List.map_cons, List.mem_cons] at h
      rcases h with h | h
      · exact absurd h.symm he
      · exact List.mem_cons_of_mem _ (ih h)

/-- **Exact number of components from the complete list of all designs.**  `adj` decides the edges of `G` on the words of the list. -/
theorem card_components_of_list {T : SS} {G : SimpleGraph (Designs T)} {adj : List Base → List Base → Bool} {k : Nat} {l : List (List Base × Nat)}
    (hG : ∀ u v : Designs T, G.Adj u v → adj u.1 v.1 = true) (hG' : ∀ u v : Designs T, adj u.1 v.1 = true → G.Reachable u v)
    (hd : ∀ e ∈ l, UniqueMFE e.1 T 1) (hc : ∀ w, UniqueMFE w T 1 → w ∈ l.map Prod.fst) (h : labelCheck adj k l = true) :
    Nat.card G.ConnectedComponent = k := by
  simp only [labelCheck, Bool.and_eq_true, List.all_eq_true, List.any_eq_true, List.mem_range, Bool.or_eq_true, Bool.not_eq_true'] at h
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
  have lab : ∀ u : Designs T, (u.1, labelOf l u.1) ∈ l := fun u => labelOf_mem (hc u.1 u.2)
  have hlt : ∀ u : Designs T, labelOf l u.1 < k := fun u => by have := (h1 _ (lab u)).1; rwa [Nat.blt_eq] at this
  have hlink := linked_spec (adj := adj) (R := fun a b => a = b ∨ ∃ (ha : UniqueMFE a T 1) (hb : UniqueMFE b T 1), G.Reachable ⟨a, ha⟩ ⟨b, hb⟩)
    (fun _ => Or.inl rfl) (fun _ _ h => h.elim (fun h => Or.inl h.symm) fun ⟨ha, hb, h⟩ => Or.inr ⟨hb, ha, h.symm⟩)
    (fun _ _ _ h h' => by
      rcases h with rfl | ⟨ha, hb, h⟩
      · exact h'
      · rcases h' with rfl | ⟨_, hc, h'⟩
        · exact Or.inr ⟨ha, hb, h⟩
        · exact Or.inr ⟨ha, hc, h.trans h'⟩)
    l [] (fun u hu v hv ha => Or.inr ⟨hd u (by simpa using hu), hd v (by simpa using hv), hG' ⟨u.1, hd u (by simpa using hu)⟩ ⟨v.1, hd v (by simpa using hv)⟩ ha⟩)
    (by simp) h4
  refine card_components G (fun u => ⟨labelOf l u.1, hlt u⟩) (fun i => ?_) fun u v => ⟨fun huv => ?_, fun huv => ?_⟩
  · obtain ⟨e, he, hi⟩ := h2 i.1 i.2
    refine ⟨⟨e.1, hd e he⟩, Fin.ext ?_⟩
    exact (Nat.eq_of_beq_eq_true (h1 e he).2).trans (Nat.eq_of_beq_eq_true hi)
  · rcases hlink _ (by simpa using lab u) _ (by simpa using lab v) (by simpa using huv) with h | ⟨_, _, h⟩
    · rw [Subtype.ext h]
    · exact h
  · obtain ⟨q⟩ := huv
    induction q with
    | nil => rfl
    | @cons a b c ha _ ih =>
      refine Eq.trans ?_ ih
      rcases h3 _ (lab a) _ (lab b) with h5 | h5
      · rw [hG a b ha] at h5; simp at h5
      · exact Fin.ext (Nat.eq_of_beq_eq_true h5)

/-! ## Classification of all designs -/

/-- Decision trees whose leaves are refutations or single words of a list. -/
inductive CTree where
  | refuted (t : Turner.Tree)
  | word (k : Nat)
  | pair (i j : Nat) (au ua cg gc gu ug : CTree)
  | base (i : Nat) (a c g u : CTree)

/-- The partial word `a` is complete and equal to `w`. -/
def isWord (n a : Nat) (w : List Base) : Bool := Nat.beq w.length n && (List.range n).all fun s => decided a s && decide (fill a s = site w s)

def checkC (T : SS) (rs : List Rival) (ws : List (List Base)) : Nat → CTree → Bool
  | a, .refuted t => checkTree true T 1 rs a t
  | a, .word k =>
    match ws[k]? with
    | some w => isWord T.size a w
    | none => false
  | a, .pair i j au ua cg gc gu ug =>
    ((T.arcs 0).contains (i, j) && freePair a i j) &&
    (checkC T rs ws (put (put a i .A) j .U) au && (checkC T rs ws (put (put a i .U) j .A) ua &&
    (checkC T rs ws (put (put a i .C) j .G) cg && (checkC T rs ws (put (put a i .G) j .C) gc &&
    (checkC T rs ws (put (put a i .G) j .U) gu && checkC T rs ws (put (put a i .U) j .G) ug)))))
  | a, .base i ta tc tg tu =>
    Nat.beq (digit a i) 0 && (checkC T rs ws (put a i .A) ta && (checkC T rs ws (put a i .C) tc &&
    (checkC T rs ws (put a i .G) tg && checkC T rs ws (put a i .U) tu)))

/-- **Soundness of classification trees**: every design of `T` is in the list. -/
theorem classify_aux {T : SS} {rs : List Rival} {ws : List (List Base)} (hr : rs.all (rivalOK T.size T) = true) {w : List Base}
    (hw : UniqueMFE w T 1) (t : CTree) : ∀ a : Nat, Agrees a w → checkC T rs ws a t = true → w ∈ ws := by
  have hT := (ok_iff_arcs true w T 0).mp hw.2.1.2
  have hn : T.size = w.length := hw.2.1.1
  induction t with
  | refuted t => intro a ha h; exact (checkTree_sound (g := 1) hr hw t a ha h).elim
  | word k =>
    intro a ha h
    simp only [checkC] at h
    split at h
    · rename_i v hv
      simp only [isWord, Bool.and_eq_true, List.all_eq_true, List.mem_range, decide_eq_true_eq] at h
      have hl : v.length = w.length := (Nat.eq_of_beq_eq_true h.1).trans hn
      have : w = v := by
        refine List.ext_getElem hl.symm fun i h1 h2 => ?_
        have h3 := h.2 i (by omega)
        have h4 := (ha.eq h3.1).trans h3.2
        simpa [site, List.getD_eq_getElem?_getD, List.getElem?_eq_getElem, h1, h2] using h4
      rw [this]; exact List.mem_of_getElem? hv
    · simp at h
  | pair i j au ua cg gc gu ug h1 h2 h3 h4 h5 h6 =>
    intro a ha h
    simp only [checkC, Bool.and_eq_true] at h
    obtain ⟨⟨harc, hf⟩, c1, c2, c3, c4, c5, c6⟩ := h
    simp only [freePair, Bool.and_eq_true, Bool.not_eq_true'] at hf
    have hi := Nat.eq_of_beq_eq_true hf.1.1
    have hj := Nat.eq_of_beq_eq_true hf.1.2
    have hji : j ≠ i := fun e => by have := hf.2; rw [e] at this; simp at this
    have go : ∀ x y, site w i = x → site w j = y → Agrees (put (put a i x) j y) w := fun x y hx hy =>
      (ha.put hi hx).put (by rw [digit_put hi, ite_eq_right hji]; exact hj) hy
    have hs := (hT (i, j) (by simpa using harc)).2
    simp only at hs
    match hx : site w i, hy : site w j with
    | .A, .U => exact h1 _ (go _ _ hx hy) c1
    | .U, .A => exact h2 _ (go _ _ hx hy) c2
    | .C, .G => exact h3 _ (go _ _ hx hy) c3
    | .G, .C => exact h4 _ (go _ _ hx hy) c4
    | .G, .U => exact h5 _ (go _ _ hx hy) c5
    | .U, .G => exact h6 _ (go _ _ hx hy) c6
    | .A, .A | .A, .C | .A, .G | .C, .A | .C, .C | .C, .U | .G, .A | .G, .G | .U, .C | .U, .U =>
      rw [hx, hy] at hs; simp [legalGU] at hs
  | base i ta tc tg tu h1 h2 h3 h4 =>
    intro a ha h
    simp only [checkC, Bool.and_eq_true] at h
    obtain ⟨hf, c1, c2, c3, c4⟩ := h
    have hi := Nat.eq_of_beq_eq_true hf
    match hx : site w i with
    | .A => exact h1 _ (ha.put hi hx) c1
    | .C => exact h2 _ (ha.put hi hx) c2
    | .G => exact h3 _ (ha.put hi hx) c3
    | .U => exact h4 _ (ha.put hi hx) c4

theorem classify {T : SS} {rs : List Rival} {ws : List (List Base)} {t : CTree} (hr : rs.all (rivalOK T.size T) = true)
    (h : checkC T rs ws 0 t = true) (w : List Base) (hw : UniqueMFE w T 1) : w ∈ ws := classify_aux hr hw t 0 (agrees_zero w) h

/-- A split on a target pair, from the six subtrees.  Large trees are checked in parts. -/
theorem checkC_pair {T : SS} {rs : List Rival} {ws : List (List Base)} {a i j : Nat} {t1 t2 t3 t4 t5 t6 : CTree}
    (h0 : ((T.arcs 0).contains (i, j) && freePair a i j) = true)
    (h1 : checkC T rs ws (put (put a i .A) j .U) t1 = true) (h2 : checkC T rs ws (put (put a i .U) j .A) t2 = true)
    (h3 : checkC T rs ws (put (put a i .C) j .G) t3 = true) (h4 : checkC T rs ws (put (put a i .G) j .C) t4 = true)
    (h5 : checkC T rs ws (put (put a i .G) j .U) t5 = true) (h6 : checkC T rs ws (put (put a i .U) j .G) t6 = true) :
    checkC T rs ws a (.pair i j t1 t2 t3 t4 t5 t6) = true := by
  rw [checkC, h0, h1, h2, h3, h4, h5, h6]; rfl

/-- A split on a site, from the four subtrees. -/
theorem checkC_base {T : SS} {rs : List Rival} {ws : List (List Base)} {a i : Nat} {t1 t2 t3 t4 : CTree}
    (h0 : Nat.beq (digit a i) 0 = true) (h1 : checkC T rs ws (put a i .A) t1 = true) (h2 : checkC T rs ws (put a i .C) t2 = true)
    (h3 : checkC T rs ws (put a i .G) t3 = true) (h4 : checkC T rs ws (put a i .U) t4 = true) : checkC T rs ws a (.base i t1 t2 t3 t4) = true := by
  rw [checkC, h0, h1, h2, h3, h4]; rfl

/-! ## Lists of designs -/

/-- The check of one list of words for one target and one gap. -/
def allUnique (T : SS) (gap : Int) (l : List (List Base × Cert)) : Bool := l.all fun e => uniqueCheck (full e.1) e.1.length T gap e.2

theorem allUnique_append (T : SS) (gap : Int) (a b : List (List Base × Cert)) : allUnique T gap (a ++ b) = (allUnique T gap a && allUnique T gap b) :=
  List.all_append

theorem allUnique_spec {T : SS} {gap : Int} {l : List (List Base × Cert)} (h : allUnique T gap l = true) : ∀ w ∈ l.map Prod.fst, UniqueMFE w T gap := by
  intro w hw
  obtain ⟨e, he, rfl⟩ := List.mem_map.1 hw
  exact unique_of_check (List.all_eq_true.1 h e he)

/-! ## Neutral walks -/

/-- Consecutive words of the list are joined by point mutations. -/
def walkCheck : List (List Base) → Bool
  | u :: v :: l => Nat.beq (hdist u v) 1 && walkCheck (v :: l)
  | _ => true

/-- A list of designs in which consecutive words have distance 1 is a walk in the neutral network. -/
theorem walk_of_list {T : SS} : ∀ (l : List (List Base)) (u : List Base) (hu : UniqueMFE u T 1) (_ : ∀ w ∈ l, UniqueMFE w T 1),
    walkCheck (u :: l) = true → ∃ (v : Designs T) (p : (NN T).Walk ⟨u, hu⟩ v), v.1 = (u :: l).getLast (by simp) ∧ p.length = l.length ∧
      p.support.map Subtype.val = u :: l
  | [], u, hu, _, _ => ⟨⟨u, hu⟩, .nil, rfl, rfl, rfl⟩
  | v :: l, u, hu, hl, h => by
    simp only [walkCheck, Bool.and_eq_true] at h
    have hv : UniqueMFE v T 1 := hl v (by simp)
    obtain ⟨z, p, h1, h2, h3⟩ := walk_of_list l v hv (fun w hw => hl w (by simp [hw])) h.2
    have ha : (NN T).Adj ⟨u, hu⟩ ⟨v, hv⟩ := Nat.eq_of_beq_eq_true h.1
    refine ⟨z, .cons ha p, by rw [h1]; simp, ?_, ?_⟩
    · rw [SimpleGraph.Walk.length_cons, h2, List.length_cons]
    · rw [SimpleGraph.Walk.support_cons, List.map_cons, h3]

end Frontiers
