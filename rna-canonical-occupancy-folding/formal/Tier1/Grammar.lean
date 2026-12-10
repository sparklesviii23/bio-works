/-
The derivation trees of the Zuker / McCaskill recurrences, and the exact bijection with secondary structures.

Nonterminals (`Kind`), with the names of the usual dynamic programming tables:
* `W`   exterior loop of a prefix of the word,
* `V`   the inside of a base pair: hairpin loop, interior loop (stack, bulge, internal loop) or multiloop,
* `M1`  a stretch of a multiloop with exactly one branch, which starts at its first site,
* `M`   a stretch of a multiloop with at least one branch.
A multiloop is an `M` stretch followed by an `M1` stretch, so it has at least two inner branches.

Main results:
* `derivW : D .W ≃ SS`, `derivV : D .V ≃ SS`, `derivM`, `derivM1`: no structure is missed, none is counted twice;
* `cost_W`: the sum of the costs along the derivation is the free energy of the structure.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.ZukerSound
import Tier1.Tree
import Mathlib.Logic.Equiv.Basic
import Mathlib.Tactic.Ring
namespace Tier1
open Turner (Base SS site)
open FullTurner

/-! ## Sites without pairs, concatenation -/

@[simp] theorem size_dots : ∀ m, (dots m).size = m
  | 0 => rfl
  | m + 1 => by simp [dots, SS.size, size_dots m]

@[simp] theorem tops_dots : ∀ m i, (dots m).tops i = []
  | 0, _ => rfl
  | m + 1, i => by simp [dots, SS.tops, tops_dots m]

theorem size_append (S T : SS) : (S.append T).size = S.size + T.size := by
  induction S with
  | nil => simp [SS.append, SS.size]
  | dot r ih => simp only [SS.append, SS.size, ih]; omega
  | arc x r _ ih => simp only [SS.append, SS.size, ih]; omega

theorem append_nil (S : SS) : S.append .nil = S := by
  induction S with
  | nil => rfl
  | dot r ih => simp [SS.append, ih]
  | arc x r _ ih => simp [SS.append, ih]

theorem append_assoc (S T U : SS) : (S.append T).append U = S.append (T.append U) := by
  induction S with
  | nil => rfl
  | dot r ih => simp [SS.append, ih]
  | arc x r _ ih => simp [SS.append, ih]

theorem tops_append (S T : SS) : ∀ i, (S.append T).tops i = S.tops i ++ T.tops (i + S.size) := by
  induction S with
  | nil => intro i; simp [SS.append, SS.tops, SS.size]
  | dot r ih =>
    intro i
    simp only [SS.append, SS.tops, SS.size, ih]
    rw [show i + 1 + r.size = i + (r.size + 1) by omega]
  | arc x r _ ih =>
    intro i
    simp only [SS.append, SS.tops, SS.size, ih, List.cons_append]
    rw [show i + x.size + 2 + r.size = i + (x.size + r.size + 2) by omega]

theorem dots_append : ∀ a b, (dots a).append (dots b) = dots (a + b)
  | 0, b => by simp [dots, SS.append]
  | a + 1, b => by
    simp only [dots, SS.append, dots_append a b]
    rw [show a + 1 + b = a + b + 1 by omega]; rfl

/-- The number of outermost pairs does not depend on the position. -/
theorem tops_length (S : SS) : ∀ i j, (S.tops i).length = (S.tops j).length := by
  induction S with
  | nil => intro i j; rfl
  | dot r ih => intro i j; exact ih _ _
  | arc x r _ ih => intro i j; simp only [SS.tops, List.length_cons]; rw [ih]

theorem eq_dots_of_tops (S : SS) : ∀ i, S.tops i = [] → S = dots S.size := by
  induction S with
  | nil => intro i _; rfl
  | dot r ih => intro i h; simp only [SS.size, dots]; rw [← ih (i + 1) h]
  | arc x r => intro i h; simp [SS.tops] at h

/-- A structure is determined by the part before its last outermost pair, the content of this pair, and the number of
unpaired sites after it. -/
theorem append_arc_inj {x y : SS} {u v : Nat} : ∀ {S T : SS},
    S.append (.arc x (dots u)) = T.append (.arc y (dots v)) → S = T ∧ x = y ∧ u = v := by
  have key : ∀ {R : SS} {z : SS} {a b : Nat}, dots a ≠ R.append (.arc z (dots b)) := by
    intro R z a b h
    have := congrArg (fun S => (S.tops 0).length) h
    simp [tops_append, SS.tops] at this
  intro S
  induction S with
  | nil =>
    intro T h
    cases T with
    | nil =>
      simp only [SS.append, SS.arc.injEq] at h
      refine ⟨rfl, h.1, ?_⟩
      simpa using congrArg SS.size h.2
    | dot r => simp [SS.append] at h
    | arc z r => simp only [SS.append, SS.arc.injEq] at h; exact absurd h.2 key
  | dot r ih =>
    intro T h
    cases T with
    | nil => simp [SS.append] at h
    | dot r' => simp only [SS.append, SS.dot.injEq] at h; obtain ⟨h1, h2⟩ := ih h; exact ⟨by rw [h1], h2⟩
    | arc z r' => simp [SS.append] at h
  | arc z r _ ih =>
    intro T h
    cases T with
    | nil => simp only [SS.append, SS.arc.injEq] at h; exact absurd h.2.symm key
    | dot r' => simp [SS.append] at h
    | arc z' r' =>
      simp only [SS.append, SS.arc.injEq] at h
      obtain ⟨h1, h2⟩ := ih h.2
      exact ⟨by rw [h.1, h1], h2⟩

theorem dots_append_arc_inj {x y : SS} {u v a b : Nat}
    (h : (dots a).append (.arc x (dots u)) = (dots b).append (.arc y (dots v))) : a = b ∧ x = y ∧ u = v := by
  obtain ⟨h1, h2⟩ := append_arc_inj h
  exact ⟨by simpa using congrArg SS.size h1, h2⟩

/-! ## Derivation trees -/

namespace D

theorem size_toSS {k : Kind} (t : D k) : t.toSS.size = t.size := by
  induction t <;> simp_all [toSS, size, size_append, SS.size] <;> omega

/-- Number of outermost pairs of an `M` or `M1` stretch. -/
theorem tops_M1 (x : D .M1) (i : Nat) : (x.toSS.tops i).length = 1 := by
  cases x; simp [toSS, SS.tops]

theorem tops_M : (m : D .M) → (i : Nat) → 1 ≤ (m.toSS.tops i).length
  | first u x, i => by simp [toSS, tops_append, tops_M1]
  | snoc m x, i => by simp [toSS, tops_append, tops_M1]

theorem tops_multi (m : D .M) (x : D .M1) (i : Nat) : 2 ≤ ((multi m x).toSS.tops i).length := by
  have := tops_M m i
  simp only [toSS, tops_append, List.length_append, tops_M1]; omega

/-- **No double counting**: different derivation trees of the same kind give different structures. -/
theorem toSS_inj : {k : Kind} → (t t' : D k) → t.toSS = t'.toSS → t = t'
  | _, eps, t', h => by
    cases t' with
    | eps => rfl
    | unp w => have := congrArg SS.size h; simp [toSS, size_append, SS.size] at this
    | branch w v => have := congrArg SS.size h; simp [toSS, size_append, SS.size] at this
  | _, unp w, t', h => by
    cases t' with
    | eps => have := congrArg SS.size h; simp [toSS, size_append, SS.size] at this
    | unp w' => rw [toSS_inj w w' (append_dot_inj h)]
    | branch w' v => exact absurd h (append_dot_ne_arc _ _ _)
  | _, branch w v, t', h => by
    cases t' with
    | eps => have := congrArg SS.size h; simp [toSS, size_append, SS.size] at this
    | unp w' => exact absurd h.symm (append_dot_ne_arc _ _ _)
    | branch w' v' =>
      obtain ⟨h1, h2, _⟩ := append_arc_inj (u := 0) (v := 0) h
      rw [toSS_inj w w' h1, toSS_inj v v' h2]
  | _, hairpin m, t', h => by
    have ht := congrArg (fun S => (S.tops 0).length) h
    cases t' with
    | hairpin m' => have := congrArg SS.size h; simp [toSS] at this; rw [this]
    | interior a v b => simp [toSS, tops_append, SS.tops] at ht
    | multi m x => have := tops_multi m x 0; simp only [toSS, tops_dots, List.length_nil] at ht this; omega
  | _, interior a v b, t', h => by
    have ht := congrArg (fun S => (S.tops 0).length) h
    cases t' with
    | hairpin m' => simp [toSS, tops_append, SS.tops] at ht
    | interior a' v' b' =>
      obtain ⟨h1, h2, h3⟩ := dots_append_arc_inj h
      rw [h1, toSS_inj v v' h2, h3]
    | multi m x =>
      have := tops_multi m x 0
      simp only [toSS, tops_append, SS.tops, tops_dots, List.length_append, List.length_nil, List.length_cons] at ht this
      omega
  | _, multi m x, t', h => by
    have ht := congrArg (fun S => (S.tops 0).length) h
    have h2 := tops_multi m x 0
    cases t' with
    | hairpin m' => simp only [toSS, tops_dots, List.length_nil] at ht h2; omega
    | interior a v b =>
      simp only [toSS, tops_append, SS.tops, tops_dots, List.length_append, List.length_nil, List.length_cons] at ht h2
      omega
    | multi m' x' =>
      cases x with
      | stem v u =>
        cases x' with
        | stem v' u' =>
          obtain ⟨h1, h2, h3⟩ := append_arc_inj h
          rw [toSS_inj m m' h1, toSS_inj v v' h2, h3]
  | _, stem v u, t', h => by
    cases t' with
    | stem v' u' =>
      obtain ⟨_, h2, h3⟩ := append_arc_inj (S := .nil) (T := .nil) h
      rw [toSS_inj v v' h2, h3]
  | _, first u x, t', h => by
    have ht := congrArg (fun S => (S.tops 0).length) h
    cases t' with
    | first u' x' =>
      cases x with
      | stem v b =>
        cases x' with
        | stem v' b' =>
          obtain ⟨h1, h2, h3⟩ := dots_append_arc_inj h
          rw [h1, toSS_inj v v' h2, h3]
    | snoc m' x' =>
      have := tops_M m' 0
      simp only [toSS, tops_append, tops_dots, List.length_append, List.length_nil, tops_M1] at ht
      omega
  | _, snoc m x, t', h => by
    have ht := congrArg (fun S => (S.tops 0).length) h
    cases t' with
    | first u' x' =>
      have := tops_M m 0
      simp only [toSS, tops_append, tops_dots, List.length_append, List.length_nil, tops_M1] at ht
      omega
    | snoc m' x' =>
      cases x with
      | stem v u =>
        cases x' with
        | stem v' u' =>
          obtain ⟨h1, h2, h3⟩ := append_arc_inj h
          rw [toSS_inj m m' h1, toSS_inj v v' h2, h3]
where
  append_dot_inj {S T : SS} (h : S.append (.dot .nil) = T.append (.dot .nil)) : S = T := by
    induction S generalizing T with
    | nil => cases T with
      | nil => rfl
      | dot r => cases r <;> simp [SS.append] at h
      | arc x r => simp [SS.append] at h
    | dot r ih => cases T with
      | nil => cases r <;> simp [SS.append] at h
      | dot r' => simp only [SS.append, SS.dot.injEq] at h; rw [ih h]
      | arc x r' => simp [SS.append] at h
    | arc x r _ ih => cases T with
      | nil => simp [SS.append] at h
      | dot r' => simp [SS.append] at h
      | arc x' r' => simp only [SS.append, SS.arc.injEq] at h; rw [h.1, ih h.2]
  append_dot_ne_arc (S T : SS) (x : SS) : S.append (.dot .nil) ≠ T.append (.arc x .nil) := by
    induction S generalizing T with
    | nil => cases T with
      | nil => simp [SS.append]
      | dot r => cases r <;> simp [SS.append]
      | arc x r => simp [SS.append]
    | dot r ih => cases T with
      | nil => simp [SS.append]
      | dot r' => simp only [SS.append, ne_eq, SS.dot.injEq]; exact ih r'
      | arc x r' => simp [SS.append]
    | arc y r _ ih => cases T with
      | nil => cases r <;> simp [SS.append]
      | dot r' => simp [SS.append]
      | arc x' r' => simp only [SS.append, ne_eq, SS.arc.injEq, not_and]; exact fun _ => ih r'

/-! ## Parsing: from structures to derivation trees -/

theorem toSS_mDot : (m : D .M) → (mDot m).toSS = .dot m.toSS
  | first u x => by simp [mDot, toSS, dots, SS.append]
  | snoc m x => by simp [mDot, toSS, toSS_mDot m, SS.append]

theorem toSS_mArc (v : D .V) : (m : D .M) → (mArc v m).toSS = .arc v.toSS m.toSS
  | first u x => by simp [mArc, toSS, dots, SS.append]
  | snoc m x => by simp [mArc, toSS, toSS_mArc v m, SS.append]

theorem toSS_vDot (t : D .V) : (vDot t).toSS = .dot t.toSS := by
  cases t <;> simp [vDot, toSS, dots, SS.append, toSS_mDot]

theorem toSS_vArc (v t : D .V) : (vArc v t).toSS = .arc v.toSS t.toSS := by
  cases t <;> simp [vArc, toSS, dots, SS.append, toSS_mArc]

/-- **No structure is missed** (content of a pair). -/
theorem toSS_parseV (S : SS) : (parseV S).toSS = S := by
  induction S with
  | nil => rfl
  | dot r ih => rw [parseV, toSS_vDot, ih]
  | arc x r ihx ihr => rw [parseV, toSS_vArc, ihx, ihr]

theorem toSS_wDot : (w : D .W) → (wDot w).toSS = .dot w.toSS
  | eps => by simp [wDot, toSS, SS.append]
  | unp w => by simp [wDot, toSS, toSS_wDot w, SS.append]
  | branch w v => by simp [wDot, toSS, toSS_wDot w, SS.append]

theorem toSS_wArc (v : D .V) : (w : D .W) → (wArc v w).toSS = .arc v.toSS w.toSS
  | eps => by simp [wArc, toSS, SS.append]
  | unp w => by simp [wArc, toSS, toSS_wArc v w, SS.append]
  | branch w v' => by simp [wArc, toSS, toSS_wArc v w, SS.append]

/-- **No structure is missed** (exterior loop). -/
theorem toSS_parseW (S : SS) : (parseW S).toSS = S := by
  induction S with
  | nil => rfl
  | dot r ih => rw [parseW, toSS_wDot, ih]
  | arc x r _ ihr => rw [parseW, toSS_wArc, toSS_parseV, ihr]

/-- An `M` stretch for a structure with at least one outermost pair. -/
theorem exists_M (S : SS) (h : 1 ≤ (S.tops 0).length) : ∃ m : D .M, m.toSS = S := by
  have e := toSS_parseV S
  match hp : parseV S with
  | hairpin u => rw [hp] at e; subst e; simp [toSS] at h
  | interior a v b => exact ⟨first a (stem v b), by rw [← e, hp]; rfl⟩
  | multi m x => exact ⟨snoc m x, by rw [← e, hp]; rfl⟩

end D

/-! ## The bijections -/

/-- **Bijection between derivation trees of the exterior loop and secondary structures.** -/
def derivW : D .W ≃ SS where
  toFun := D.toSS
  invFun := D.parseW
  left_inv _ := D.toSS_inj _ _ (D.toSS_parseW _)
  right_inv := D.toSS_parseW

/-- **Bijection between derivation trees of a pair and secondary structures inside the pair.** -/
def derivV : D .V ≃ SS where
  toFun := D.toSS
  invFun := D.parseV
  left_inv _ := D.toSS_inj _ _ (D.toSS_parseV _)
  right_inv := D.toSS_parseV

/-- `M` stretches are the structures with at least one outermost pair. -/
theorem derivM (S : SS) : 1 ≤ (S.tops 0).length ↔ ∃! m : D .M, m.toSS = S := by
  constructor
  · intro h
    obtain ⟨m, hm⟩ := D.exists_M S h
    exact ⟨m, hm, fun m' h' => D.toSS_inj _ _ (h'.trans hm.symm)⟩
  · rintro ⟨m, rfl, _⟩; exact D.tops_M m 0

/-- An `M` stretch followed by an `M1` stretch: the structures with at least two outermost pairs. -/
theorem derivM2 (S : SS) : 2 ≤ (S.tops 0).length ↔ ∃! p : D .M × D .M1, p.1.toSS.append p.2.toSS = S := by
  constructor
  · intro h
    have e := D.toSS_parseV S
    match hp : D.parseV S with
    | .hairpin u => rw [hp] at e; subst e; simp [D.toSS] at h
    | .interior a v b => rw [hp] at e; subst e; simp [D.toSS, tops_append, SS.tops] at h
    | .multi m x =>
      refine ⟨(m, x), by rw [← e, hp]; rfl, fun p h' => ?_⟩
      have := D.toSS_inj (.multi p.1 p.2) (.multi m x) (h'.trans (by rw [← e, hp]))
      simp only [D.multi.injEq] at this
      exact Prod.ext this.1 this.2
  · rintro ⟨p, rfl, _⟩; exact D.tops_multi p.1 p.2 0

/-- `M1` stretches are the structures that consist of one pair at the first site and unpaired sites. -/
theorem derivM1 (S : SS) : (∃ x u, S = .arc x (dots u)) ↔ ∃! t : D .M1, t.toSS = S := by
  constructor
  · rintro ⟨x, u, rfl⟩
    exact ⟨.stem (D.parseV x) u, by simp [D.toSS, D.toSS_parseV],
      fun t h => D.toSS_inj _ _ (by rw [h]; simp [D.toSS, D.toSS_parseV])⟩
  · rintro ⟨t, rfl, _⟩; cases t; exact ⟨_, _, rfl⟩

/-! ## Energy additivity -/

section Energy
variable (L : Loops)

theorem forestE_append (c : Ctx) (S T : SS) : ∀ i, L.forestE c i (S.append T) =
    L.forestE c i S + L.forestE c (i + S.size) T := by
  induction S with
  | nil => intro i; simp [SS.append, Loops.forestE, SS.size]
  | dot r ih =>
    intro i
    simp only [SS.append, Loops.forestE, SS.size, ih]
    rw [show i + 1 + r.size = i + (r.size + 1) by omega]; ring
  | arc x r _ ih =>
    intro i
    simp only [SS.append, Loops.forestE, SS.size, ih]
    rw [show i + x.size + 2 + r.size = i + (x.size + r.size + 2) by omega]; ring

theorem forestE_dots (c : Ctx) : ∀ m i, L.forestE c i (dots m) = c.u * m
  | 0, i => by simp [dots, Loops.forestE]
  | m + 1, i => by simp only [dots, Loops.forestE, forestE_dots c m]; push_cast; ring

theorem ok_append (S T : SS) : ∀ i, L.ok i (S.append T) = (L.ok i S && L.ok (i + S.size) T) := by
  induction S with
  | nil => intro i; simp [SS.append, Loops.ok, SS.size]
  | dot r ih =>
    intro i
    simp only [SS.append, Loops.ok, SS.size, ih]
    rw [show i + 1 + r.size = i + (r.size + 1) by omega]
  | arc x r _ ih =>
    intro i
    simp only [SS.append, Loops.ok, SS.size, ih, Bool.and_assoc]
    rw [show i + x.size + 2 + r.size = i + (x.size + r.size + 2) by omega]

@[simp] theorem ok_dots : ∀ m i, L.ok i (dots m) = true
  | 0, _ => rfl
  | m + 1, i => by simp [dots, Loops.ok, ok_dots m]

namespace D

/-- The costs that the recurrences add up along a derivation; `i` is the first site of the stretch, and for `V` the
site of the closing pair. -/
def cost : {k : Kind} → Nat → D k → Int
  | _, _, eps => 0
  | _, i, unp w => cost i w
  | _, i, branch w v => cost i w + (L.ext (i + w.size) (i + w.size + v.size + 1) + cost (i + w.size) v)
  | _, i, hairpin m => L.hairpin i (i + m + 1)
  | _, i, interior a v b =>
      L.interior i (i + (a + (v.size + 2) + b) + 1) (i + 1 + a) (i + 1 + a + v.size + 1) + cost (i + 1 + a) v
  | _, i, multi m x => L.mlClose i (i + (m.size + x.size) + 1) + (cost (i + 1) m + cost (i + 1 + m.size) x)
  | _, i, stem v u => L.mlBranch i (i + v.size + 1) + cost i v + L.mlUnp * u
  | _, i, first u x => L.mlUnp * u + cost (i + u) x
  | _, i, snoc m x => cost i m + cost (i + m.size) x

/-- All pairs of the derivation are allowed; the closing pair of `V` is not tested. -/
def valid : {k : Kind} → Nat → D k → Bool
  | _, _, eps => true
  | _, i, unp w => valid i w
  | _, i, branch w v => valid i w && (L.pair (i + w.size) (i + w.size + v.size + 1) && valid (i + w.size) v)
  | _, _, hairpin _ => true
  | _, i, interior a v _ => L.pair (i + 1 + a) (i + 1 + a + v.size + 1) && valid (i + 1 + a) v
  | _, i, multi m x => valid (i + 1) m && valid (i + 1 + m.size) x
  | _, i, stem v _ => L.pair i (i + v.size + 1) && valid i v
  | _, i, first u x => valid (i + u) x
  | _, i, snoc m x => valid i m && valid (i + m.size) x

/-- The meaning of `cost` and `valid` for each nonterminal. -/
def Spec : {k : Kind} → D k → Prop
  | .W, t => ∀ i, t.cost L i = L.forestE L.extCtx i t.toSS ∧ t.valid L i = L.ok i t.toSS
  | .V, t => ∀ i, t.cost L i = L.arcE i t.toSS ∧ t.valid L i = L.ok (i + 1) t.toSS
  | .M1, t => ∀ i, t.cost L i = L.forestE L.mlCtx i t.toSS ∧ t.valid L i = L.ok i t.toSS
  | .M, t => ∀ i, t.cost L i = L.forestE L.mlCtx i t.toSS ∧ t.valid L i = L.ok i t.toSS

theorem spec {k : Kind} (t : D k) : t.Spec L := by
  induction t with
  | eps => intro i; exact ⟨rfl, rfl⟩
  | unp w ih =>
    intro i
    obtain ⟨h1, h2⟩ := ih i
    simp [cost, valid, toSS, forestE_append, ok_append, Loops.forestE, Loops.ok, Loops.extCtx, h1, h2]
  | branch w v ihw ihv =>
    intro i
    obtain ⟨h1, h2⟩ := ihw i
    obtain ⟨h3, h4⟩ := ihv (i + w.size)
    simp only [cost, valid, toSS, forestE_append, ok_append, Loops.forestE, Loops.ok, size_toSS, h1, h2, h3, h4,
      Bool.and_true, add_zero, and_true]
    simp [Loops.extCtx]
  | hairpin m =>
    intro i
    refine ⟨?_, by simp [valid, toSS]⟩
    rw [L.arcE_hairpin (by simp [toSS])]
    simp [cost, toSS]
  | interior a v b ih =>
    intro i
    obtain ⟨h1, h2⟩ := ih (i + 1 + a)
    have ht : (interior a v b).toSS.tops (i + 1) = [(i + 1 + a, v.toSS)] := by simp [toSS, tops_append, SS.tops]
    refine ⟨?_, ?_⟩
    · rw [L.arcE_interior ht, size_toSS, size_toSS]
      simp only [cost, size, h1]
    · simp only [valid, toSS, ok_append, ok_dots, size_dots, Loops.ok, size_toSS, h2, Bool.true_and, Bool.and_true]
  | multi m x ihm ihx =>
    intro i
    obtain ⟨h1, h2⟩ := ihm (i + 1)
    obtain ⟨h3, h4⟩ := ihx (i + 1 + m.size)
    refine ⟨?_, ?_⟩
    · rw [L.arcE_multi (tops_multi m x (i + 1)), size_toSS]
      simp only [cost, size, toSS, forestE_append, size_toSS, h1, h3]
    · simp only [valid, toSS, ok_append, size_toSS, h2, h4]
  | stem v u ih =>
    intro i
    obtain ⟨h1, h2⟩ := ih i
    refine ⟨?_, ?_⟩
    · simp only [cost, toSS, Loops.forestE, size_toSS, forestE_dots, h1]
      simp only [Loops.mlCtx]
    · simp only [valid, toSS, Loops.ok, size_toSS, ok_dots, h2, Bool.and_true]
  | first u x ih =>
    intro i
    obtain ⟨h1, h2⟩ := ih (i + u)
    refine ⟨?_, ?_⟩
    · simp only [cost, toSS, forestE_append, forestE_dots, size_dots, h1]
      simp only [Loops.mlCtx]
    · simp only [valid, toSS, ok_append, ok_dots, size_dots, h2, Bool.true_and]
  | snoc m x ihm ihx =>
    intro i
    obtain ⟨h1, h2⟩ := ihm i
    obtain ⟨h3, h4⟩ := ihx (i + m.size)
    refine ⟨?_, ?_⟩
    · simp only [cost, toSS, forestE_append, size_toSS, h1, h3]
    · simp only [valid, toSS, ok_append, size_toSS, h2, h4]

/-- **Exact energy additivity**: the costs along the derivation of a structure add up to its free energy. -/
theorem cost_W (t : D .W) : t.cost L 0 = L.energy t.toSS := by
  rw [L.energy_forest]; exact (t.spec L 0).1

/-- A derivation uses allowed pairs only, if and only if its structure does. -/
theorem valid_W (t : D .W) : t.valid L 0 = L.ok 0 t.toSS := (t.spec L 0).2

end D
end Energy

/-- **The bijection on a fixed word.**  Derivation trees of size `n` with allowed pairs correspond to the secondary
structures of the word, and the cost of the tree is the free energy of the structure. -/
def derivation (L : Loops) (n : Nat) :
    {t : D .W // t.size = n ∧ t.valid L 0 = true} ≃ {S : SS // L.Compat n S} :=
  derivW.subtypeEquiv fun t => by
    show _ ↔ t.toSS.size = n ∧ L.ok 0 t.toSS = true
    rw [D.size_toSS, D.valid_W]

theorem energy_derivation (L : Loops) (n : Nat) (t : {t : D .W // t.size = n ∧ t.valid L 0 = true}) :
    L.energy (derivation L n t).1 = t.1.cost L 0 := (D.cost_W L t.1).symm

end Tier1
