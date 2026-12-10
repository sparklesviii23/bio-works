/-
Counting optimal structures, deciding uniqueness, and membership of designability in NP for the Full Turner 2004 model.

* `optimum_exact`: the cubic program returns the minimum free energy and the number of optimal structures (cut off at 2).
* `uniqueMFE_iff`: a structure is the unique optimum if and only if the program returns its energy with multiplicity one.
* `turner_in_NP`: a dot-bracket string is designable in the Full Turner 2004 model if and only if some word of the same
  length passes the verifier `verifyT`, which makes at most `600 (n + 1) ^ 3` steps.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Zuker
import Tier1.Verifier
set_option linter.unusedSectionVars false
namespace Tier1
open Turner (Base SS site parseAux parse)
open FullTurner Finset Tick

/-! ## The semiring of optima with multiplicity -/

/-- An energy and a number of structures; `none` is the empty set. -/
def OptN : Type := Option (Int × Nat)

namespace OptN

/-- The lower energy wins; equal energies add their counts. -/
def add : Option (Int × Nat) → Option (Int × Nat) → Option (Int × Nat)
  | none, y => y
  | some x, none => some x
  | some (a, c), some (b, d) => if a < b then some (a, c) else if b < a then some (b, d) else some (a, c + d)

def mul : Option (Int × Nat) → Option (Int × Nat) → Option (Int × Nat)
  | some (a, c), some (b, d) => some (a + b, c * d)
  | none, _ => none
  | some _, none => none

theorem add_def (a b : Int) (c d : Nat) : add (some (a, c)) (some (b, d)) =
    if a < b then some (a, c) else if b < a then some (b, d) else some (a, c + d) := rfl

theorem add_none (x : Option (Int × Nat)) : add x none = x := by rcases x with _ | x <;> rfl

theorem add_lt {a b : Int} (c d : Nat) (h : a < b) : add (some (a, c)) (some (b, d)) = some (a, c) := by simp [add_def, h]
theorem add_gt {a b : Int} (c d : Nat) (h : b < a) : add (some (a, c)) (some (b, d)) = some (b, d) := by
  simp [add_def, h, not_lt_of_gt h]
theorem add_same (a : Int) (c d : Nat) : add (some (a, c)) (some (a, d)) = some (a, c + d) := by simp [add_def]

theorem add_comm' (x y : Option (Int × Nat)) : add x y = add y x := by
  rcases x with _ | ⟨a, c⟩
  · rw [add_none]; rfl
  rcases y with _ | ⟨b, d⟩
  · rw [add_none]; rfl
  rcases lt_trichotomy a b with h | rfl | h
  · rw [add_lt _ _ h, add_gt _ _ h]
  · rw [add_same, add_same, Nat.add_comm]
  · rw [add_lt _ _ h, add_gt _ _ h]

theorem add_assoc' (x y z : Option (Int × Nat)) : add (add x y) z = add x (add y z) := by
  rcases x with _ | ⟨a, c⟩
  · rfl
  rcases y with _ | ⟨b, d⟩
  · rfl
  rcases z with _ | ⟨e, f⟩
  · rw [add_none, add_none]
  rcases lt_trichotomy a b with h1 | rfl | h1
  · rw [add_lt _ _ h1]
    rcases lt_trichotomy b e with h2 | rfl | h2
    · rw [add_lt _ _ h2, add_lt _ _ h1, add_lt _ _ (h1.trans h2)]
    · rw [add_same, add_lt _ _ h1, add_lt _ _ h1]
    · rw [add_gt _ _ h2]
  · rw [add_same]
    rcases lt_trichotomy a e with h2 | rfl | h2
    · rw [add_lt _ _ h2, add_lt _ _ h2, add_same]
    · rw [add_same, add_same, add_same, Nat.add_assoc]
    · rw [add_gt _ _ h2, add_gt _ _ h2, add_gt _ _ h2]
  · rw [add_gt _ _ h1]
    rcases lt_trichotomy b e with h2 | rfl | h2
    · rw [add_lt _ _ h2, add_gt _ _ h1]
    · rw [add_same, add_gt _ _ h1]
    · rw [add_gt _ _ h2, add_gt _ _ (h2.trans h1)]

theorem mul_comm' (x y : Option (Int × Nat)) : mul x y = mul y x := by
  rcases x with _ | ⟨a, c⟩ <;> rcases y with _ | ⟨b, d⟩ <;> simp [mul, Int.add_comm, Nat.mul_comm]

theorem mul_assoc' (x y z : Option (Int × Nat)) : mul (mul x y) z = mul x (mul y z) := by
  rcases x with _ | ⟨a, c⟩ <;> rcases y with _ | ⟨b, d⟩ <;> rcases z with _ | ⟨e, f⟩ <;>
    simp [mul, Int.add_assoc, Nat.mul_assoc]

theorem mul_add' (x y z : Option (Int × Nat)) : mul x (add y z) = add (mul x y) (mul x z) := by
  rcases x with _ | ⟨a, c⟩
  · rfl
  rcases y with _ | ⟨b, d⟩
  · rfl
  rcases z with _ | ⟨e, f⟩
  · rfl
  simp only [mul]
  rcases lt_trichotomy b e with h | rfl | h
  · rw [add_lt _ _ h, add_lt _ _ (by omega)]
  · rw [add_same, add_same]; simp [Nat.mul_add]
  · rw [add_gt _ _ h, add_gt _ _ (by omega)]

theorem one_mul' (x : Option (Int × Nat)) : mul (some (0, 1)) x = x := by rcases x with _ | ⟨a, c⟩ <;> simp [mul]

instance : Zero OptN := ⟨(none : Option (Int × Nat))⟩
instance : One OptN := ⟨some ((0 : Int), (1 : Nat))⟩
instance : Add OptN := ⟨add⟩
instance : Mul OptN := ⟨mul⟩

instance : CommSemiring OptN where
  nsmul := nsmulRec
  npow := npowRec
  natCast := Nat.unaryCast
  zero_add _ := rfl
  add_zero := add_none
  add_comm := add_comm'
  add_assoc := add_assoc'
  one_mul := one_mul'
  mul_one x := (mul_comm' _ _).trans (one_mul' x)
  zero_mul _ := rfl
  mul_zero x := (mul_comm' _ _).trans rfl
  mul_comm := mul_comm'
  mul_assoc := mul_assoc'
  left_distrib := mul_add'
  right_distrib x y z := (mul_comm' _ _).trans ((mul_add' z x y).trans (congrArg₂ add (mul_comm' _ _) (mul_comm' _ _)))

/-- One structure with the energy `e`. -/
def of (e : Int) : OptN := some (e, 1)

theorem hom_of : Hom of := ⟨rfl, fun _ _ => rfl⟩

/-- The program cuts counts off at 2. -/
def Rep (p : OptC) (x : OptN) : Prop := p = (x : Option (Int × Nat)).map fun y => (y.1, min 2 y.2)

theorem repr : Repr OptC.ops Rep where
  zero := rfl
  one := rfl
  add := by
    intro p q x y h1 h2
    show OptC.add p q = _
    unfold Rep at h1 h2
    subst h1 h2
    show _ = (add x y : Option (Int × Nat)).map _
    rcases x with _ | ⟨a, c⟩ <;> rcases y with _ | ⟨b, d⟩ <;> try rfl
    simp only [add_def, Option.map_some, OptC.add]
    split
    · rfl
    · split
      · rfl
      · simp only [Option.map_some, Option.some.injEq, Prod.mk.injEq, true_and]; omega
  mul := by
    intro p q x y h1 h2
    show OptC.mul p q = _
    unfold Rep at h1 h2
    subst h1 h2
    show _ = (mul x y : Option (Int × Nat)).map _
    rcases x with _ | ⟨a, c⟩ <;> rcases y with _ | ⟨b, d⟩ <;> try rfl
    simp only [mul, Option.map_some, OptC.mul, Option.some.injEq, Prod.mk.injEq, true_and]
    rcases c with _ | _ | c <;> rcases d with _ | _ | d <;> simp
    have : 2 ≤ (c + 1 + 1) * (d + 1 + 1) := by nlinarith
    omega

/-- The sum over a non-empty set is the minimum with the number of minimizers. -/
theorem sum_of {α : Type} [DecidableEq α] {s : Finset α} (hs : s.Nonempty) (f : α → Int) :
    ∃ m : Int, (∃ a ∈ s, f a = m) ∧ (∀ b ∈ s, m ≤ f b) ∧
      ∑ b ∈ s, of (f b) = (some (m, (s.filter fun b => f b = m).card) : Option (Int × Nat)) := by
  induction hs using Finset.Nonempty.cons_induction with
  | singleton a => exact ⟨f a, ⟨a, mem_singleton_self a, rfl⟩, by simp, by simp [Finset.filter_singleton]; rfl⟩
  | cons a s ha hs ih =>
    obtain ⟨m, ⟨b, hb, hbm⟩, h2, h3⟩ := ih
    have hf : ∀ m, (filter (fun b => f b = m) (cons a s ha)).card = (if f a = m then 1 else 0) + (filter (fun b => f b = m) s).card := by
      intro m
      rw [Finset.filter_cons]
      split
      · rw [Finset.card_cons, Nat.add_comm]
      · rw [Nat.zero_add]
    rw [Finset.sum_cons, h3]
    rcases lt_trichotomy (f a) m with h | h | h
    · refine ⟨f a, ⟨a, mem_cons_self a s, rfl⟩, ?_, ?_⟩
      · intro c hc
        rcases mem_cons.1 hc with rfl | hc
        exacts [le_rfl, h.le.trans (h2 c hc)]
      · have : (filter (fun b => f b = f a) s).card = 0 := by
          rw [Finset.card_eq_zero, Finset.filter_eq_empty_iff]
          intro c hc e; have := h2 c hc; omega
        rw [hf, this]
        show add (some (f a, 1)) (some _) = _
        simp [add_def, h]
    · refine ⟨m, ⟨b, mem_cons_of_mem hb, hbm⟩, ?_, ?_⟩
      · intro c hc
        rcases mem_cons.1 hc with rfl | hc
        exacts [h.ge, h2 c hc]
      · rw [hf]
        show add (some (f a, 1)) (some _) = _
        simp [add_def, h]
    · refine ⟨m, ⟨b, mem_cons_of_mem hb, hbm⟩, ?_, ?_⟩
      · intro c hc
        rcases mem_cons.1 hc with rfl | hc
        exacts [h.le, h2 c hc]
      · rw [hf]
        show add (some (f a, 1)) (some _) = _
        simp [add_def, h, not_lt_of_gt h, h.ne']

end OptN

/-! ## Counting optimal structures -/

/-- **Minimum free energy with multiplicity**: the program returns the minimum and the number of optimal structures, cut off
at 2. -/
theorem optimum_exact (w : List Base) : (optimumB w.length w).val = some (zukerMFE w,
    min 2 (((full w).ensemble w.length).filter fun S => energy w S = zukerMFE w).card) := by
  have key := turner_exact OptN.repr OptN.hom_of (g := fun e => some (e, 1)) (fun _ => rfl) true w w.length
  rw [ensembleB_eq le_rfl] at key
  have hmem : dots w.length ∈ (full w).ensemble w.length := (Loops.mem_ensemble _ _).2 (compat_dots w)
  obtain ⟨m, ⟨S, hS, h1⟩, h2, h3⟩ := OptN.sum_of ⟨_, hmem⟩ (energy w)
  have hm : m = zukerMFE w := by
    obtain ⟨⟨S', g1, g2⟩, g3⟩ := zuker_mfe_exact w
    refine le_antisymm ?_ ?_
    · rw [← g2]; exact h2 S' ((Loops.mem_ensemble _ _).2 g1)
    · rw [← h1]; exact g3 ⟨S, (Loops.mem_ensemble _ _).1 hS, rfl⟩
  have h3' : ∑ S ∈ (loopsOf true w).ensemble w.length, OptN.of ((loopsOf true w).energy S) = _ := h3
  rw [h3', hm] at key
  exact key

/-- **Deciding uniqueness.** -/
theorem uniqueMFE_iff (w : List Base) (T : SS) (hT : Compat w T) :
    UniqueMFE w T 1 ↔ (optimumB w.length w).val = some (energy w T, 1) := by
  rw [optimum_exact]
  have hmem := (Loops.mem_ensemble _ _).2 hT
  obtain ⟨⟨S, g1, g2⟩, g3⟩ := zuker_mfe_exact w
  simp only [Option.some.injEq, Prod.mk.injEq]
  constructor
  · rintro ⟨_, _, h⟩
    have e : S = T := by
      by_contra hne
      have a1 : energy w T + 1 ≤ energy w S := h S g1 hne
      have a2 : zukerMFE w ≤ energy w T := g3 ⟨T, hT, rfl⟩
      omega
    subst e
    refine ⟨g2.symm, ?_⟩
    have : (filter (fun S' => energy w S' = zukerMFE w) ((full w).ensemble w.length)) = {S} := by
      ext S'
      simp only [mem_filter, Loops.mem_ensemble, mem_singleton]
      constructor
      · rintro ⟨a, b⟩
        by_contra hne
        have a1 : energy w S + 1 ≤ energy w S' := h S' a hne
        omega
      · rintro rfl; exact ⟨g1, g2⟩
    rw [this]; rfl
  · rintro ⟨h1, h2⟩
    refine ⟨le_rfl, hT, fun S' hS' hne => ?_⟩
    have hc : (filter (fun S' => energy w S' = zukerMFE w) ((full w).ensemble w.length)).card ≤ 1 := by omega
    have h3 : zukerMFE w ≤ energy w S' := g3 ⟨S', hS', rfl⟩
    show energy w T + 1 ≤ energy w S'
    by_contra hlt
    have e : energy w S' = zukerMFE w := by omega
    exact hne (Finset.card_le_one.1 hc S' (mem_filter.2 ⟨(Loops.mem_ensemble _ _).2 hS', e⟩) T
      (mem_filter.2 ⟨hmem, h1.symm⟩))

theorem designable_iff (T : SS) : Designable T ↔ ∃ w, UniqueMFE w T 1 := by
  constructor
  · rintro ⟨w, gap, h1, h2, h3⟩
    exact ⟨w, le_rfl, h2, fun S a b => le_trans (by omega) (h3 S a b)⟩
  · rintro ⟨w, h⟩; exact ⟨w, 1, h⟩

/-! ## The verifier -/

theorem parseAuxM_val : ∀ t : List Char, (parseAuxM t).val = parseAux t
  | [] => rfl
  | c :: cs => by
    simp only [parseAuxM, val_bind, val_pure, parseAuxM_val cs, parseAux]
    cases parseAux cs <;> rfl

theorem parseAuxM_steps : ∀ t : List Char, (parseAuxM t).steps ≤ 10 * t.length + 1
  | [] => by simp [parseAuxM]
  | c :: cs => by
    have := parseAuxM_steps cs
    simp only [parseAuxM, steps_bind, steps_tick, steps_pure, List.length_cons]; omega

theorem length_render (S : SS) : S.render.length = S.size := by
  induction S with
  | nil => rfl
  | dot r ih => simp [SS.render, SS.size, ih]
  | arc x r ihx ihr => simp only [SS.render, SS.size, List.length_cons, List.length_append, ihx, ihr]; omega

section Scan
variable {L : Loops}

/-- The evaluation is correct. -/
theorem scanM_spec (S : SS) : ∀ i, (scanM L S i).val.ok = L.ok i S ∧ (scanM L S i).val.loops = L.loops i S ∧
    (scanM L S i).val.ext = L.extLoop i S ∧ (scanM L S i).val.ml = L.mlLoop i S ∧
    (scanM L S i).val.size = S.size ∧
    (match S.tops i with
      | [] => (scanM L S i).val.cnt = 0
      | [(k, y)] => (scanM L S i).val.cnt = 1 ∧ (scanM L S i).val.top = (k, k + y.size + 1)
      | _ :: _ :: _ => (scanM L S i).val.cnt = 2) := by
  induction S with
  | nil => intro i; simp [scanM, Loops.ok, Loops.loops, Loops.extLoop, Loops.mlLoop, SS.size, SS.tops]
  | dot r ih =>
    intro i
    obtain ⟨h1, h2, h3, h4, h5, h6⟩ := ih (i + 1)
    simp only [scanM, val_bind, val_pure, Loops.ok, Loops.loops, Loops.extLoop, Loops.mlLoop, SS.size, SS.tops, h1, h2, h3,
      h4, h5, true_and]
    exact h6
  | arc x r ihx ihr =>
    intro i
    obtain ⟨a1, a2, _, a4, a5, a6⟩ := ihx (i + 1)
    obtain ⟨b1, b2, b3, b4, b5, b6⟩ := ihr (i + x.size + 2)
    simp only [scanM, val_bind, val_pure, Loops.ok, Loops.loops, Loops.extLoop, Loops.mlLoop, SS.size, SS.tops, a1, a2, a5,
      show i + x.size + 1 + 1 = i + x.size + 2 by omega, b1, b2, b3, b4, b5, true_and]
    refine ⟨?_, ?_⟩
    · congr 2
      unfold Loops.loop
      match ht : x.tops (i + 1) with
      | [] => rw [ht] at a6; simp only at a6; rw [a6]; simp
      | [(k, y)] => rw [ht] at a6; simp only at a6; rw [a6.1, a6.2]; simp
      | _ :: _ :: _ => rw [ht] at a6; simp only at a6; rw [a6, a4]; simp
    · match hr : r.tops (i + x.size + 2) with
      | [] => rw [hr] at b6; simp only at b6; rw [b6]; simp
      | [(k, y)] => rw [hr] at b6; simp only at b6; rw [b6.1]; simp
      | _ :: _ :: _ => rw [hr] at b6; simp only at b6; rw [b6]; simp

theorem scanM_steps (S : SS) : ∀ i, (scanM L S i).steps ≤ 21 * S.size + 1 := by
  induction S with
  | nil => intro i; simp [scanM]
  | dot r ih =>
    intro i
    have := ih (i + 1)
    simp only [scanM, steps_bind, steps_tick, steps_pure, SS.size]; omega
  | arc x r ihx ihr =>
    intro i
    have h1 := ihx (i + 1)
    have h2 := ihr (i + (scanM L x (i + 1)).val.size + 1 + 1)
    simp only [scanM, steps_bind, steps_tick, steps_pure, SS.size]; omega

end Scan

/-- **Correctness of the verifier.** -/
theorem verifyT_iff (w : List Base) (t : List Char) :
    (verifyT w t).val = true ↔ ∃ T : SS, T.render = t ∧ UniqueMFE w T 1 := by
  have hp : ∀ T, parseAux t = some (T, []) ↔ T.render = t := by
    intro T
    constructor
    · intro h; exact Turner.render_parse (by unfold parse; rw [h])
    · rintro rfl
      have := Turner.parse_render T
      unfold parse at this
      split at this
      · rename_i S h; rw [h]; simpa using this
      · simp at this
  simp only [verifyT, val_bind, parseAuxM_val]
  constructor
  · intro h
    split at h
    · rename_i T hT
      obtain ⟨b1, b2, b3, _, b5, _⟩ := scanM_spec (L := full w) T 0
      simp only [val_bind, val_pure, Bool.and_eq_true, decide_eq_true_eq, b1, b2, b3, b5] at h
      exact ⟨T, (hp T).1 hT, (uniqueMFE_iff w T ⟨h.1.1, h.1.2⟩).2 h.2⟩
    · simp at h
  · rintro ⟨T, hT, hu⟩
    rw [(hp T).2 hT]
    obtain ⟨b1, b2, b3, _, b5, _⟩ := scanM_spec (L := full w) T 0
    simp only [val_bind, val_pure, Bool.and_eq_true, decide_eq_true_eq, b1, b2, b3, b5]
    exact ⟨hu.2.1, (uniqueMFE_iff w T hu.2.1).1 hu⟩

theorem verifyT_steps (w : List Base) (t : List Char) (h : w.length = t.length) :
    (verifyT w t).steps ≤ 600 * (t.length + 1) ^ 3 := by
  have h1 := parseAuxM_steps t
  have h3 : (optimumB w.length w).steps ≤ 240 * (w.length + 1) ^ 3 := total_steps le_rfl
  have h4 : t.length + 1 ≤ (t.length + 1) ^ 3 := Nat.le_self_pow (by omega) _
  rw [h] at h3
  simp only [verifyT, steps_bind, parseAuxM_val]
  split
  · rename_i T hT
    have hs : T.size = t.length := by
      rw [← length_render, Turner.render_parse (s := t) (by unfold parse; rw [hT])]
    have h2 := scanM_steps (L := full w) T 0
    simp only [steps_bind, steps_tick, steps_pure]
    rw [h]; omega
  · simp only [steps_bind, steps_tick, steps_pure]; omega

/-- The decision problem: is the dot-bracket string the target of a design in the Full Turner 2004 model (`-d2`)? -/
def TurnerYes (t : List Char) : Prop := ∃ T : SS, T.render = t ∧ Designable T

/-- **Designability in the Full Turner 2004 model is in NP**: the witness is a word of the same length, and the verifier makes
at most `600 (n + 1) ^ 3` steps. -/
theorem turner_in_NP (t : List Char) :
    (TurnerYes t ↔ ∃ w : List Base, w.length = t.length ∧ (verifyT w t).val = true) ∧
    ∀ w : List Base, w.length = t.length → (verifyT w t).steps ≤ 600 * (t.length + 1) ^ 3 := by
  refine ⟨?_, fun w h => verifyT_steps w t h⟩
  constructor
  · rintro ⟨T, rfl, hd⟩
    obtain ⟨w, hw⟩ := (designable_iff T).1 hd
    exact ⟨w, by rw [length_render]; exact hw.2.1.1.symm, (verifyT_iff w _).2 ⟨T, rfl, hw⟩⟩
  · rintro ⟨w, _, h⟩
    obtain ⟨T, h1, h2⟩ := (verifyT_iff w t).1 h
    exact ⟨T, h1, (designable_iff T).2 ⟨w, h2⟩⟩

end Tier1
