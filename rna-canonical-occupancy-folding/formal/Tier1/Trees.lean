/-
From trees to structures.

The targets of the reduction in `rna-complexity` are trees (`FT`).  `prs s F` is the set of pairs of a tree that starts at site `s`, `ofTree` the
structure with these pairs, and `str_ofTree` says that its dot-bracket string is the string of the tree.  `tree_yes`: a tree with stacked pairs whose
loops have few helices (`Few`) is designable among canonical structures.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Collapse5
import Complexity.Lines
set_option autoImplicit false
namespace Tier1
namespace Canonical
open Finset RNA RNAComplexity

/-! ## Pairs of a tree -/

/-- Number of sites. -/
def len (F : FT) : ℕ := F.str.length

/-- The pairs of a tree whose first site is `s`. -/
def prs : ℕ → FT → Finset Pair
  | _, .nil => ∅
  | s, .dot r => prs (s + 1) r
  | s, .node _ c r => insert (s, s + len c + 1) (prs (s + 1) c ∪ prs (s + len c + 2) r)

@[simp] theorem len_nil : len .nil = 0 := rfl
@[simp] theorem len_dot (r : FT) : len (.dot r) = len r + 1 := by simp [len, FT.str]
@[simp] theorem len_node (x : Nucleotide) (c r : FT) : len (.node x c r) = len c + len r + 2 := by simp [len, FT.str]; omega

theorem mem_node {s : ℕ} {x : Nucleotide} {c r : FT} {a : Pair} :
    a ∈ prs s (.node x c r) ↔ a = (s, s + len c + 1) ∨ a ∈ prs (s + 1) c ∨ a ∈ prs (s + len c + 2) r := by
  simp [prs]

theorem prs_range : ∀ (F : FT) (s : ℕ) (a : Pair), a ∈ prs s F → s ≤ a.1 ∧ a.1 < a.2 ∧ a.2 < s + len F
  | .nil, s, a, h => by simp [prs] at h
  | .dot r, s, a, h => by
    have := prs_range r (s + 1) a h
    rw [len_dot]; omega
  | .node x c r, s, a, h => by
    rw [len_node]
    rcases mem_node.1 h with rfl | h | h
    · simp only; omega
    · have := prs_range c _ a h; omega
    · have := prs_range r _ a h; omega

theorem prs_nest : ∀ (F : FT) (s : ℕ), Nest (prs s F)
  | .nil, s => ⟨by simp [prs], by simp [prs], by simp [prs], by simp [prs], by simp [prs]⟩
  | .dot r, s => prs_nest r (s + 1)
  | .node x c r, s => by
    have hc := prs_nest c (s + 1)
    have hr := prs_nest r (s + len c + 2)
    have rc := prs_range c (s + 1)
    have rr := prs_range r (s + len c + 2)
    refine ⟨?_, ?_, ?_, ?_, ?_⟩
    · intro i j h
      rcases mem_node.1 h with h | h | h
      · simp only [Prod.mk.injEq] at h; omega
      · exact hc.lt h
      · exact hr.lt h
    · intro i j k h1 h2
      rcases mem_node.1 h1 with h1 | h1 | h1 <;> rcases mem_node.1 h2 with h2 | h2 | h2
      · simp only [Prod.mk.injEq] at h1 h2; omega
      · have := rc _ h2; simp only [Prod.mk.injEq] at h1 this; omega
      · have := rr _ h2; simp only [Prod.mk.injEq] at h1 this; omega
      · have := rc _ h1; simp only [Prod.mk.injEq] at h2 this; omega
      · exact hc.left h1 h2
      · have := rc _ h1; have := rr _ h2; simp only at *; omega
      · have := rr _ h1; simp only [Prod.mk.injEq] at h2 this; omega
      · have := rr _ h1; have := rc _ h2; simp only at *; omega
      · exact hr.left h1 h2
    · intro i j k h1 h2
      rcases mem_node.1 h1 with h1 | h1 | h1 <;> rcases mem_node.1 h2 with h2 | h2 | h2
      · simp only [Prod.mk.injEq] at h1 h2; omega
      · have := rc _ h2; simp only [Prod.mk.injEq] at h1 this; omega
      · have := rr _ h2; simp only [Prod.mk.injEq] at h1 this; omega
      · have := rc _ h1; simp only [Prod.mk.injEq] at h2 this; omega
      · exact hc.right h1 h2
      · have := rc _ h1; have := rr _ h2; simp only at *; omega
      · have := rr _ h1; simp only [Prod.mk.injEq] at h2 this; omega
      · have := rr _ h1; have := rc _ h2; simp only at *; omega
      · exact hr.right h1 h2
    · intro i j k h1 h2
      rcases mem_node.1 h1 with h1 | h1 | h1 <;> rcases mem_node.1 h2 with h2 | h2 | h2
      · simp only [Prod.mk.injEq] at h1 h2; omega
      · have := rc _ h2; simp only [Prod.mk.injEq] at h1 this; omega
      · have := rr _ h2; simp only [Prod.mk.injEq] at h1 this; omega
      · have := rc _ h1; simp only [Prod.mk.injEq] at h2 this; omega
      · exact hc.mixed h1 h2
      · have := rc _ h1; have := rr _ h2; simp only at *; omega
      · have := rr _ h1; simp only [Prod.mk.injEq] at h2 this; omega
      · have := rr _ h1; have := rc _ h2; simp only at *; omega
      · exact hr.mixed h1 h2
    · intro i j k l h1 h2 g1 g2 g3
      rcases mem_node.1 h1 with h1 | h1 | h1 <;> rcases mem_node.1 h2 with h2 | h2 | h2
      · simp only [Prod.mk.injEq] at h1 h2; omega
      · have := rc _ h2; simp only [Prod.mk.injEq] at h1 this; omega
      · have := rr _ h2; simp only [Prod.mk.injEq] at h1 this; omega
      · have := rc _ h1; simp only [Prod.mk.injEq] at h2 this; omega
      · exact hc.cross h1 h2 g1 g2 g3
      · have := rc _ h1; have := rr _ h2; simp only at *; omega
      · have := rr _ h1; simp only [Prod.mk.injEq] at h2 this; omega
      · have := rr _ h1; have := rc _ h2; simp only at *; omega
      · exact hr.cross h1 h2 g1 g2 g3

/-! ## The structure of a tree -/

/-- The structure with a given set of pairs. -/
def ofNest {P : Finset Pair} (h : Nest P) (n : ℕ) : SecondaryStructure n where
  arcs := Finset.univ.filter fun a : Arc n => (a.left.val, a.right.val) ∈ P
  isPartialMatching := by
    intro a ha b hb hs
    rw [Finset.mem_filter] at ha hb
    obtain ⟨p, hp, hq⟩ := hs
    have e := h.share ha.2 hb.2 (p := p.val) (by rcases hp with rfl | rfl <;> simp) (by rcases hq with rfl | rfl <;> simp)
    rw [Prod.mk.injEq] at e
    exact Arc.ext (Fin.ext e.1) (Fin.ext e.2)
  isNoncrossing := by
    intro a ha b hb hc
    rw [Finset.mem_filter] at ha hb
    rcases hc with hc | hc
    · exact h.cross ha.2 hb.2 hc.1 hc.2.1 hc.2.2
    · exact h.cross hb.2 ha.2 hc.1 hc.2.1 hc.2.2

theorem pairs_ofNest {P : Finset Pair} (h : Nest P) {n : ℕ} (hn : ∀ a ∈ P, a.2 < n) : pairs (ofNest h n) = P := by
  ext ⟨i, j⟩
  rw [mem_pairs]
  constructor
  · rintro ⟨a, ha, rfl, rfl⟩
    exact (Finset.mem_filter.1 ha).2
  · intro hm
    have h1 := h.lt hm
    have h2 : j < n := hn _ hm
    exact ⟨⟨⟨i, by omega⟩, ⟨j, h2⟩, h1⟩, Finset.mem_filter.2 ⟨Finset.mem_univ _, hm⟩, rfl, rfl⟩

/-- The structure of a tree. -/
def ofTree (F : FT) : SecondaryStructure F.str.length := ofNest (prs_nest F 0) _

theorem pairs_ofTree (F : FT) : pairs (ofTree F) = prs 0 F :=
  pairs_ofNest _ fun a ha => by have := prs_range F 0 a ha; unfold len at this; omega

/-- The symbols of the string and the pairs of the tree. -/
theorem sym : ∀ (F : FT) (s i : ℕ), i < len F → (F.str.getD i .dot = .op ↔ ∃ q, (s + i, q) ∈ prs s F) ∧
    (F.str.getD i .dot = .cl ↔ ∃ q, (q, s + i) ∈ prs s F)
  | .nil, s, i, h => by simp at h
  | .dot r, s, i, h => by
    rw [len_dot] at h
    cases i with
    | zero =>
      have g : ∀ q, (s + 0, q) ∉ prs s (.dot r) ∧ (q, s + 0) ∉ prs s (.dot r) := fun q =>
        ⟨fun hq => by have := prs_range r (s + 1) _ hq; simp only at this; omega,
          fun hq => by have := prs_range r (s + 1) _ hq; simp only at this; omega⟩
      show (Br.dot = .op ↔ _) ∧ (Br.dot = .cl ↔ _)
      exact ⟨⟨fun e => (by cases e), fun ⟨q, hq⟩ => ((g q).1 hq).elim⟩, ⟨fun e => (by cases e), fun ⟨q, hq⟩ => ((g q).2 hq).elim⟩⟩
    | succ i =>
      have := sym r (s + 1) i (by omega)
      rw [show s + 1 + i = s + (i + 1) by omega] at this
      simpa [FT.str, prs] using this
  | .node x c r, s, i, h => by
    rw [len_node] at h
    have rc := prs_range c (s + 1)
    have rr := prs_range r (s + len c + 2)
    cases i with
    | zero =>
      show (Br.op = .op ↔ _) ∧ (Br.op = .cl ↔ _)
      refine ⟨⟨fun _ => ⟨s + len c + 1, mem_node.2 (Or.inl rfl)⟩, fun _ => rfl⟩, ⟨fun e => (by cases e), fun ⟨q, hq⟩ => ?_⟩⟩
      exfalso
      rcases mem_node.1 hq with hq | hq | hq
      · simp only [Prod.mk.injEq] at hq; omega
      · have := rc _ hq; simp only at this; omega
      · have := rr _ hq; simp only at this; omega
    | succ i =>
      simp only [FT.str, List.getD_cons_succ]
      rcases Nat.lt_trichotomy i (len c) with g | g | g
      · rw [List.getD_append _ _ _ _ g]
        obtain ⟨e1, e2⟩ := sym c (s + 1) i g
        rw [show s + 1 + i = s + (i + 1) by omega] at e1 e2
        rw [e1, e2]
        constructor
        · refine ⟨fun ⟨q, hq⟩ => ⟨q, mem_node.2 (Or.inr (Or.inl hq))⟩, fun ⟨q, hq⟩ => ?_⟩
          rcases mem_node.1 hq with hq | hq | hq
          · simp only [Prod.mk.injEq] at hq; omega
          · exact ⟨q, hq⟩
          · have := rr _ hq; simp only at this; omega
        · refine ⟨fun ⟨q, hq⟩ => ⟨q, mem_node.2 (Or.inr (Or.inl hq))⟩, fun ⟨q, hq⟩ => ?_⟩
          rcases mem_node.1 hq with hq | hq | hq
          · simp only [Prod.mk.injEq] at hq; omega
          · exact ⟨q, hq⟩
          · have := rr _ hq; simp only at this; omega
      · rw [List.getD_append_right _ _ _ _ (by rw [g]; exact le_rfl)]
        have e : i - c.str.length = 0 := by rw [g]; unfold len; omega
        rw [e, List.getD_cons_zero]
        refine ⟨⟨fun e => (by cases e), fun ⟨q, hq⟩ => ?_⟩, ⟨fun _ => ⟨s, mem_node.2 (Or.inl (by rw [g]; rfl))⟩, fun _ => rfl⟩⟩
        exfalso
        rcases mem_node.1 hq with hq | hq | hq
        · simp only [Prod.mk.injEq] at hq; omega
        · have := rc _ hq; simp only at this; omega
        · have := rr _ hq; simp only at this; omega
      · rw [List.getD_append_right _ _ _ _ (by unfold len at g; omega)]
        obtain ⟨j, hj⟩ : ∃ j, i = len c + 1 + j := ⟨i - (len c + 1), by omega⟩
        have e : i - c.str.length = j + 1 := by rw [hj]; unfold len; omega
        rw [e, List.getD_cons_succ]
        obtain ⟨e1, e2⟩ := sym r (s + len c + 2) j (by omega)
        rw [show s + len c + 2 + j = s + (i + 1) by omega] at e1 e2
        rw [e1, e2]
        constructor
        · refine ⟨fun ⟨q, hq⟩ => ⟨q, mem_node.2 (Or.inr (Or.inr hq))⟩, fun ⟨q, hq⟩ => ?_⟩
          rcases mem_node.1 hq with hq | hq | hq
          · simp only [Prod.mk.injEq] at hq; omega
          · have := rc _ hq; simp only at this; omega
          · exact ⟨q, hq⟩
        · refine ⟨fun ⟨q, hq⟩ => ⟨q, mem_node.2 (Or.inr (Or.inr hq))⟩, fun ⟨q, hq⟩ => ?_⟩
          rcases mem_node.1 hq with hq | hq | hq
          · simp only [Prod.mk.injEq] at hq; omega
          · have := rc _ hq; simp only at this; omega
          · exact ⟨q, hq⟩

theorem str_ofTree (F : FT) : str (ofTree F) = F.str := by
  have hp := pairs_ofTree F
  have hA : ∀ i j, ArcN (ofTree F) i j ↔ (i, j) ∈ prs 0 F := by
    intro i j; rw [← hp, mem_pairs]; rfl
  refine List.ext_getElem (by simp) fun i h1 h2 => ?_
  obtain ⟨e1, e2⟩ := str_getD (ofTree F) h2
  obtain ⟨e3, e4⟩ := sym F 0 i h2
  simp only [hA] at e1 e2
  rw [Nat.zero_add] at e3 e4
  rw [← List.getD_eq_getElem _ Br.dot, ← List.getD_eq_getElem _ Br.dot]
  rcases hx : (str (ofTree F)).getD i .dot with _ | _ | _
  · exact (e3.2 (e1.1 hx)).symm
  · exact (e4.2 (e2.1 hx)).symm
  · rcases hy : F.str.getD i .dot with _ | _ | _
    · rw [e1.2 (e3.1 hy)] at hx; cases hx
    · rw [e2.2 (e4.1 hy)] at hx; cases hx
    · rfl

/-! ## Loops of a tree -/

/-- The outermost helices of a forest: first site and content. -/
def nodes : ℕ → FT → List (ℕ × FT)
  | _, .nil => []
  | s, .dot r => nodes (s + 1) r
  | s, .node _ c r => (s, c) :: nodes (s + len c + 2) r

/-- The outermost pair of a node. -/
def pr (a : ℕ × FT) : Pair := (a.1, a.1 + len a.2 + 1)

/-- Number of outermost helices. -/
def deg : FT → ℕ
  | .nil => 0
  | .dot r => deg r
  | .node _ _ r => deg r + 1

/-- Two outermost helices without unpaired sites between them. -/
def tch : FT → Prop
  | .nil => False
  | .dot r => tch r
  | .node _ _ (.node _ _ _) => True
  | .node _ _ r => tch r

/-- Every closed loop has at most `N` inner helices; if it has `N` of them and `f` holds, then two of them touch. -/
def Few (N : ℕ) (f : Prop) : FT → Prop
  | .nil => True
  | .dot r => Few N f r
  | .node _ c r => (deg c ≤ N ∧ (f → deg c = N → tch c)) ∧ Few N f c ∧ Few N f r

theorem length_nodes : ∀ (F : FT) (s : ℕ), (nodes s F).length = deg F
  | .nil, _ => rfl
  | .dot r, s => length_nodes r (s + 1)
  | .node _ c r, s => by simp [nodes, deg, length_nodes r]

theorem nodes_spec : ∀ (F : FT) (s : ℕ) (a : ℕ × FT), a ∈ nodes s F →
    s ≤ a.1 ∧ a.1 + len a.2 + 2 ≤ s + len F ∧ pr a ∈ prs s F ∧ prs (a.1 + 1) a.2 ⊆ prs s F
  | .nil, _, a, h => by simp [nodes] at h
  | .dot r, s, a, h => by
    obtain ⟨h1, h2, h3, h4⟩ := nodes_spec r (s + 1) a h
    rw [len_dot]; exact ⟨by omega, by omega, h3, h4⟩
  | .node x c r, s, a, h => by
    rw [len_node]
    simp only [nodes, List.mem_cons] at h
    rcases h with rfl | h
    · exact ⟨le_rfl, by simp only; omega, mem_node.2 (Or.inl rfl), fun b hb => mem_node.2 (Or.inr (Or.inl hb))⟩
    · obtain ⟨h1, h2, h3, h4⟩ := nodes_spec r _ a h
      exact ⟨by omega, by omega, mem_node.2 (Or.inr (Or.inr h3)), fun b hb => mem_node.2 (Or.inr (Or.inr (h4 hb)))⟩

/-- Every pair belongs to an outermost helix. -/
theorem prs_cases : ∀ (F : FT) (s : ℕ) (b : Pair), b ∈ prs s F → ∃ a ∈ nodes s F, b = pr a ∨ b ∈ prs (a.1 + 1) a.2
  | .nil, _, b, h => by simp [prs] at h
  | .dot r, s, b, h => prs_cases r (s + 1) b h
  | .node x c r, s, b, h => by
    rcases mem_node.1 h with h | h | h
    · exact ⟨(s, c), by simp [nodes], Or.inl h⟩
    · exact ⟨(s, c), by simp [nodes], Or.inr h⟩
    · obtain ⟨a, ha, h1⟩ := prs_cases r _ b h
      exact ⟨a, by simp only [nodes, List.mem_cons]; exact Or.inr ha, h1⟩

/-- Different outermost helices are disjoint. -/
theorem nodes_apart : ∀ (F : FT) (s : ℕ) (a b : ℕ × FT), a ∈ nodes s F → b ∈ nodes s F →
    a = b ∨ a.1 + len a.2 + 2 ≤ b.1 ∨ b.1 + len b.2 + 2 ≤ a.1
  | .nil, _, a, _, h, _ => by simp [nodes] at h
  | .dot r, s, a, b, h1, h2 => nodes_apart r (s + 1) a b h1 h2
  | .node x c r, s, a, b, h1, h2 => by
    simp only [nodes, List.mem_cons] at h1 h2
    rcases h1 with rfl | h1 <;> rcases h2 with rfl | h2
    · exact Or.inl rfl
    · have := (nodes_spec r _ b h2).1; right; left; simp only; omega
    · have := (nodes_spec r _ a h1).1; right; right; simp only; omega
    · exact nodes_apart r _ a b h1 h2

theorem tch_spec : ∀ (F : FT) (s : ℕ), tch F → ∃ a ∈ nodes s F, ∃ b ∈ nodes s F, b.1 = a.1 + len a.2 + 2
  | .nil, _, h => h.elim
  | .dot r, s, h => tch_spec r (s + 1) h
  | .node x c (.node y c' r'), s, _ => ⟨(s, c), by simp [nodes], (s + len c + 2, c'), by simp [nodes], rfl⟩
  | .node x c (.dot r), s, h => by
    obtain ⟨a, ha, b, hb, e⟩ := tch_spec (.dot r) (s + len c + 2) h
    exact ⟨a, by simp only [nodes, List.mem_cons] at ha ⊢; exact Or.inr ha, b, by simp only [nodes, List.mem_cons] at hb ⊢; exact Or.inr hb, e⟩
  | .node x c .nil, s, h => by exact (show False from h).elim

/-- The contents of the loops of a tree. -/
inductive Con (F : FT) : ℕ → FT → Prop
  | root : Con F 0 F
  | step {s : ℕ} {G : FT} {a : ℕ × FT} : Con F s G → a ∈ nodes s G → Con F (a.1 + 1) a.2

variable {F G : FT} {s : ℕ}

/-- Where the pairs of the tree lie with respect to a loop. -/
theorem Con.spec (h : Con F s G) : prs s G ⊆ prs 0 F ∧
    (∀ a ∈ prs 0 F, a ∈ prs s G ∨ a.2 < s ∨ s + len G ≤ a.1 ∨ (a.1 < s ∧ s + len G ≤ a.2)) ∧
    ((s = 0 ∧ G = F) ∨ (1 ≤ s ∧ (s - 1, s + len G) ∈ prs 0 F)) := by
  induction h with
  | root => exact ⟨subset_rfl, fun a ha => Or.inl ha, Or.inl ⟨rfl, rfl⟩⟩
  | @step s G b h hb ih =>
    obtain ⟨h1, h2, _⟩ := ih
    obtain ⟨b1, b2, b3, b4⟩ := nodes_spec G s b hb
    refine ⟨b4.trans h1, fun a ha => ?_, Or.inr ⟨by omega, ?_⟩⟩
    · rcases h2 a ha with g | g | g | g
      · obtain ⟨c, hc, g'⟩ := prs_cases G s a g
        have ar : a = pr c ∨ (c.1 + 1 ≤ a.1 ∧ a.1 < a.2 ∧ a.2 < c.1 + 1 + len c.2) := g'.imp id fun g' => prs_range _ _ _ g'
        rcases nodes_apart G s b c hb hc with rfl | g2 | g2
        · rcases g' with rfl | g'
          · right; right; right; unfold pr; simp only; omega
          · exact Or.inl g'
        · right; right; left
          rcases ar with rfl | ar
          · unfold pr; simp only; omega
          · omega
        · right; left
          rcases ar with rfl | ar
          · unfold pr; simp only; omega
          · omega
      · right; left; omega
      · right; right; left; omega
      · right; right; right; omega
    · rw [show b.1 + 1 - 1 = b.1 by omega]
      have := h1 b3
      unfold pr at this
      rw [show b.1 + 1 + len b.2 = b.1 + len b.2 + 1 by omega]; exact this

/-- Every pair starts an outermost helix of some loop. -/
theorem exists_con : ∀ (n : ℕ) (G : FT) (s : ℕ), len G ≤ n → Con F s G → ∀ b ∈ prs s G, ∃ s' G', Con F s' G' ∧ ∃ a ∈ nodes s' G', b = pr a
  | 0, G, s, hn, _, b, hb => by have := prs_range G s b hb; omega
  | n + 1, G, s, hn, h, b, hb => by
    obtain ⟨a, ha, g | g⟩ := prs_cases G s b hb
    · exact ⟨s, G, h, a, ha, g⟩
    · have := (nodes_spec G s a ha)
      exact exists_con n a.2 (a.1 + 1) (by omega) (.step h ha) b g

/-- A pair around an outermost helix of a loop is around the whole loop. -/
theorem Con.around (h : Con F s G) {a : ℕ × FT} (ha : a ∈ nodes s G) {c : Pair} : c ∈ up (prs 0 F) (pr a) ↔
    c ∈ prs 0 F ∧ c.1 < s ∧ s + len G ≤ c.2 := by
  obtain ⟨h1, h2, _⟩ := h.spec
  obtain ⟨a1, a2, a3, a4⟩ := nodes_spec G s a ha
  rw [mem_up]
  unfold pr
  simp only
  constructor
  · rintro ⟨c1, c2, c3⟩
    refine ⟨c1, ?_⟩
    rcases h2 c c1 with g | g | g | g
    · exfalso
      obtain ⟨b, hb, g'⟩ := prs_cases G s c g
      have cr : c = pr b ∨ (b.1 + 1 ≤ c.1 ∧ c.1 < c.2 ∧ c.2 < b.1 + 1 + len b.2) := g'.imp id fun g' => prs_range _ _ _ g'
      rcases nodes_apart G s a b ha hb with rfl | g2 | g2
      · rcases cr with rfl | cr
        · unfold pr at c2; simp only at c2; omega
        · omega
      · rcases cr with rfl | cr
        · unfold pr at c2; simp only at c2; omega
        · omega
      · rcases cr with rfl | cr
        · unfold pr at c3; simp only at c3; omega
        · omega
    · omega
    · omega
    · exact g
  · rintro ⟨c1, c2, c3⟩
    exact ⟨c1, by omega, by omega⟩

theorem Con.same (h : Con F s G) {a b : ℕ × FT} (ha : a ∈ nodes s G) (hb : b ∈ nodes s G) : up (prs 0 F) (pr a) = up (prs 0 F) (pr b) := by
  ext c; rw [h.around ha, h.around hb]

/-- The helices on the loop of `a` are the outermost helices of the content. -/
theorem Con.sib_sub (h : Con F s G) {a : ℕ × FT} (ha : a ∈ nodes s G) {x : Pair} (hx : x ∈ sib (prs 0 F) (pr a)) : ∃ b ∈ nodes s G, x = pr b := by
  obtain ⟨x1, x2⟩ := mem_sib.1 hx
  obtain ⟨h1, h2, h3⟩ := h.spec
  have hxr := prs_range F 0 x x1
  have hm : x ∈ prs s G := by
    rcases h3 with ⟨rfl, rfl⟩ | ⟨g1, g2⟩
    · exact x1
    · have g3 : (s - 1, s + len G) ∈ up (prs 0 F) x := by
        rw [x2, h.around ha]; exact ⟨g2, by simp only; omega, by simp only; omega⟩
      obtain ⟨_, g4, g5⟩ := mem_up.1 g3
      simp only at g4 g5
      rcases h2 x x1 with g | g | g | g
      · exact g
      · omega
      · omega
      · omega
  obtain ⟨b, hb, g | g⟩ := prs_cases G s x hm
  · exact ⟨b, hb, g⟩
  · exfalso
    have g1 := prs_range _ _ _ g
    have g2 : pr b ∈ up (prs 0 F) x := mem_up.2 ⟨h1 (nodes_spec G s b hb).2.2.1, by unfold pr; simp only; omega, by unfold pr; simp only; omega⟩
    rw [x2, ← h.same hb ha] at g2
    have := (mem_up.1 g2).2.1; omega

theorem Con.card (h : Con F s G) {a : ℕ × FT} (ha : a ∈ nodes s G) : (sib (prs 0 F) (pr a)).card ≤ deg G := by
  classical
  rw [← length_nodes G s]
  refine le_trans (card_le_card (t := ((nodes s G).map pr).toFinset) fun x hx => ?_) ((List.toFinset_card_le _).trans (by simp))
  obtain ⟨b, hb, e⟩ := h.sib_sub ha hx
  rw [List.mem_toFinset, List.mem_map]; exact ⟨b, hb, e.symm⟩

/-- The bounds for the contents of closed loops. -/
theorem few_node {N : ℕ} {f : Prop} : ∀ (G : FT) (s : ℕ), Few N f G → ∀ a ∈ nodes s G, (deg a.2 ≤ N ∧ (f → deg a.2 = N → tch a.2)) ∧ Few N f a.2
  | .nil, _, _, a, h => by simp [nodes] at h
  | .dot r, s, hf, a, h => few_node r (s + 1) hf a h
  | .node x c r, s, hf, a, h => by
    simp only [nodes, List.mem_cons] at h
    rcases h with rfl | h
    · exact ⟨hf.1, hf.2.1⟩
    · exact few_node r _ hf.2.2 a h

theorem Con.few {N : ℕ} {f : Prop} (hF : Few N f F) (h : Con F s G) : Few N f G ∧ ((s = 0 ∧ G = F) ∨ (1 ≤ s ∧ deg G ≤ N ∧ (f → deg G = N → tch G))) := by
  induction h with
  | root => exact ⟨hF, Or.inl ⟨rfl, rfl⟩⟩
  | @step s G a h ha ih =>
    obtain ⟨g1, g2⟩ := few_node G s ih.1 a ha
    exact ⟨g2, Or.inr ⟨by omega, g1⟩⟩

/-- All loops: at most `N` inner helices in closed loops and at most `N + 1` helices in the exterior loop. -/
theorem tree_loops {N : ℕ} {f : Prop} (hF : Few N f F) (h1 : deg F ≤ N + 1) (h2 : f → deg F = N + 1 → tch F) {b : Pair} (hb : b ∈ prs 0 F) :
    (sib (prs 0 F) b).card ≤ (if (up (prs 0 F) b).Nonempty then N else N + 1) ∧
    (f → (sib (prs 0 F) b).card = (if (up (prs 0 F) b).Nonempty then N else N + 1) →
      ∃ c ∈ sib (prs 0 F) b, ∃ d ∈ sib (prs 0 F) b, d.1 = c.2 + 1) := by
  obtain ⟨s, G, h, a, ha, rfl⟩ := exists_con (F := F) (len F) F 0 le_rfl .root b hb
  have hc := h.card ha
  have hs : ∀ a' ∈ nodes s G, pr a' ∈ sib (prs 0 F) (pr a) := fun a' ha' =>
    mem_sib.2 ⟨h.spec.1 (nodes_spec G s a' ha').2.2.1, h.same ha' ha⟩
  have touch : tch G → ∃ c ∈ sib (prs 0 F) (pr a), ∃ d ∈ sib (prs 0 F) (pr a), d.1 = c.2 + 1 := by
    intro g
    obtain ⟨c, hc, d, hd, e⟩ := tch_spec G s g
    exact ⟨pr c, hs c hc, pr d, hs d hd, by unfold pr; simp only; omega⟩
  by_cases hne : (up (prs 0 F) (pr a)).Nonempty
  · rw [ite_eq_left hne]
    rcases (h.few hF).2 with ⟨rfl, rfl⟩ | ⟨_, g1, g2⟩
    · obtain ⟨c, hc⟩ := hne
      have := ((h.around ha).1 hc).2.1; omega
    · exact ⟨hc.trans g1, fun hf e => touch (g2 hf (by omega))⟩
  · rw [ite_eq_right hne]
    rcases (h.few hF).2 with ⟨rfl, rfl⟩ | ⟨g0, g1, g2⟩
    · exact ⟨hc.trans h1, fun hf e => touch (h2 hf (by omega))⟩
    · refine ⟨by omega, fun _ e => ?_⟩
      omega

/-! ## Designability of trees -/

/-- The decision problem on strings, with canonical structures only. -/
def CanonicalYes (m : Model) (t : List Br) : Prop := ∃ S : SecondaryStructure t.length, str S = t ∧ CanonicalDesignable m S

theorem span_prs {θ : ℕ} : ∀ (F : FT) (s : ℕ), Span θ F → ∀ a ∈ prs s F, θ < a.2 - a.1
  | .nil, _, _, a, h => by simp [prs] at h
  | .dot r, s, hs, a, h => span_prs r (s + 1) hs a h
  | .node x c r, s, hs, a, h => by
    rcases mem_node.1 h with rfl | h | h
    · have := hs.1
      rw [← FT.length_str] at this
      unfold len; simp only; omega
    · exact span_prs c _ hs.2.1 a h
    · exact span_prs r _ hs.2.2 a h

/-- **Trees with stacked pairs and few helices in every loop are designable.** -/
theorem tree_yes {m : Model} (hm : m.wt ∈ Rules) (hC : Canon (prs 0 F)) (hS : Span m.θ F) {N : ℕ}
    (hN : N = if m.θ = 0 then 3 else 4) (hF : Few N (1 ≤ m.θ) F) (h1 : deg F ≤ N + 1) (h2 : 1 ≤ m.θ → deg F = N + 1 → tch F) :
    CanonicalYes m F.str := by
  have hp := pairs_ofTree F
  refine ⟨ofTree F, str_ofTree F, ?_⟩
  have hc : IsCanonical (ofTree F) := by unfold IsCanonical; rw [hp]; exact hC
  by_cases h0 : m.θ = 0
  · rw [ite_eq_left h0] at hN
    refine (canonical_zero hm h0 fun b hb => ?_).2 hc
    rw [hp] at hb ⊢
    have := (tree_loops hF h1 h2 hb).1
    rw [hN] at this; exact this
  · rw [ite_eq_right h0] at hN
    refine (canonical_five hm (by omega) (fun b hb => ?_) fun b hb => ?_).2 ⟨hc, fun a ha => ?_⟩
    · rw [hp] at hb ⊢
      have := (tree_loops hF h1 h2 hb).1
      rw [hN] at this; exact this
    · rw [hp] at hb ⊢
      intro e
      obtain ⟨c, hc, d, hd, g⟩ := (tree_loops hF h1 h2 hb).2 (by omega) (by rw [hN]; exact e)
      exact ⟨c, hc, Or.inr ⟨d, hd, g⟩⟩
    · exact span_prs F 0 hS _ (by rw [← hp]; exact mem_pairs.2 ⟨a, ha, rfl, rfl⟩)

end Canonical
end Tier1
