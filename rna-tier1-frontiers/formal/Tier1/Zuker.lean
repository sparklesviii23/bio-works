/-
Zuker's algorithm in Lean is exact.

* `zuker_mfe_exact`: for every word `w`, `zukerMFE w` is the minimum free energy over all secondary structures of `w` in the
  Full Turner 2004 model with `-d2`, without a restriction of interior loops.
* `zukerB_exact`: with the bound `B` (30 in ViennaRNA) the program returns the minimum over the structures whose
  interior loops have at most `B` unpaired sites.
* `mfe_count`: with a second algebra the same program counts the optimal structures; `uniqueMFE_iff` decides whether a
  given structure is the unique optimum.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Sums
import Tier1.Steps
set_option linter.unusedSectionVars false
namespace Tier1
open Turner (Base SS site legalGU)
open FullTurner Finset Tick

/-! ## The weights of the Full Turner 2004 model -/

theorem letters_getD (w : List Base) (i : Nat) : w.toArray.getD i .A = site w i := by
  simp [site, Array.getD_eq_getD_getElem?, List.getD_eq_getElem?_getD]

section Turner
variable {R : Type} [CommSemiring R] {h : Int → R}

private theorem tab_getD {α : Type} (N : Nat) (g : Nat → α) (d : α) {s : Nat} (hs : s ≤ N) :
    ((Array.range (N + 1)).map g).getD s d = g s := by
  simp [Array.getD_eq_getD_getElem?, show s < N + 1 by omega]

/-- The interior loops that the program splits into factors. -/
theorem interior_split {a b : Nat} (f : Nat → Base) {i j : Nat} (ha : 2 ≤ a) (hb : 2 ≤ b) (h6 : 6 ≤ a + b)
    (hij : a + b + 2 < j - i) : interiorE f i j (i + 1 + a) (j - 1 - b) =
      initiation Params.internal (a + b) + mismatch Params.mismatchI (ptype (f i) (f j)) (f (i + 1)) (f (j - 1)) +
      (min Params.ninioMax (Int.ofNat ((a - b) + (b - a)) * Params.ninio) +
        mismatch Params.mismatchI (ptype (f (j - 1 - b)) (f (i + 1 + a))) (f (j - 1 - b + 1)) (f (i + 1 + a - 1))) := by
  unfold interiorE
  rw [show i + 1 + a - (i + 1) = a by omega, show j - (j - 1 - b + 1) = b by omega]
  have key : ∀ (t u : Nat) (x y x' y' : Base), interiorT a b t u x y x' y' = mixed Params.mismatchI a b t u x y x' y' := by
    intro t u x y x' y'
    obtain ⟨a, rfl⟩ : ∃ a', a = a' + 2 := ⟨a - 2, by omega⟩
    obtain ⟨b, rfl⟩ : ∃ b', b = b' + 2 := ⟨b - 2, by omega⟩
    match a, b with
    | 0, 0 => omega
    | 0, 1 => omega
    | 1, 0 => omega
    | 0, b + 2 => rfl
    | 1, b + 1 => unfold interiorT; split <;> omega
    | a + 2, 0 => rfl
    | a + 2, b + 1 => unfold interiorT; split <;> omega
  rw [key]; unfold mixed; ring

/-- The weights of the program are the images of the loop energies of the model. -/
theorem turnerW_fromLoops (hh : Hom h) (d2 : Bool) (w : List Base) : FromLoops h (loopsOf d2 w) (turnerW h d2 w) := by
  have hl : (fun i => w.toArray.getD i .A) = site w := funext (letters_getD w)
  refine ⟨fun i j => ?_, fun i j => ?_, fun i j a b hab => ?_, fun i j => ?_, fun i j => ?_, rfl, fun i j => ?_⟩
  · simp only [turnerW, loopsOf, letters_getD]
  · simp only [turnerW, loopsOf]; rw [hl]
  · unfold Weights.inter
    split
    · rename_i hg
      have e1 : (turnerW h d2 w).init (a + b) = h (initiation Params.internal (a + b)) := by
        simp only [turnerW]
        split
        · rename_i hs; exact tab_getD _ _ _ hs
        · rfl
      have e2 : (turnerW h d2 w).asym ((a - b) + (b - a)) =
          h (min Params.ninioMax (Int.ofNat ((a - b) + (b - a)) * Params.ninio)) := by
        simp only [turnerW]
        split
        · rename_i hs; exact tab_getD _ _ _ hs
        · rfl
      rw [e1, e2]
      simp only [turnerW, loopsOf, letters_getD]
      rw [interior_split (site w) hg.1 hg.2.1 hg.2.2 hab, hh.add, hh.add, hh.add]
    · simp only [turnerW, loopsOf]; rw [hl]
  · simp only [turnerW, loopsOf, letters_getD]
  · simp only [turnerW, loopsOf, letters_getD]
  · simp only [turnerW, loopsOf]; rw [hl]

/-- Representations of energies give representations of all weights. -/
theorem turnerW_repr {P : Type} {ρ : P → R → Prop} {g : Int → P} (hg : ∀ e, ρ (g e) (h e)) (d2 : Bool) (w : List Base) :
    WRepr ρ (turnerW g d2 w) (turnerW h d2 w) := by
  refine ⟨fun _ _ => rfl, fun _ _ => hg _, fun _ _ _ _ => hg _, fun s => ?_, fun s => ?_, fun _ _ => hg _, fun _ _ => hg _,
    fun _ _ => hg _, fun _ _ => hg _, hg _, fun _ _ => hg _⟩
  · simp only [turnerW]
    split
    · rename_i hs; rw [tab_getD _ _ _ hs, tab_getD _ _ _ hs]; exact hg _
    · exact hg _
  · simp only [turnerW]
    split
    · rename_i hs; rw [tab_getD _ _ _ hs, tab_getD _ _ _ hs]; exact hg _
    · exact hg _

/-- **The master theorem for the Full Turner 2004 model.** -/
theorem turner_exact {P : Type} {O : Ops P} {ρ : P → R → Prop} (hO : Repr O ρ) (hh : Hom h) {g : Int → P}
    (hg : ∀ e, ρ (g e) (h e)) (d2 : Bool) (w : List Base) (B : Nat) :
    ρ (total O (turnerW g d2 w) w.length B).val
      (∑ S ∈ ensembleB (loopsOf d2 w) w.length B, h ((loopsOf d2 w).energy S)) :=
  total_exact hO hh (turnerW_repr hg d2 w) (turnerW_fromLoops hh d2 w) w.length

end Turner

/-! ## The semiring (min, +) -/

/-- Energies with `+∞`, as a semiring: the sum is the minimum, the product is the sum of energies. -/
def MinPlus : Type := Option Int

namespace MinPlus

instance : Zero MinPlus := ⟨(none : Option Int)⟩
instance : One MinPlus := ⟨some (0 : Int)⟩
instance : Add MinPlus := ⟨Cost.add⟩
instance : Mul MinPlus := ⟨Cost.mul⟩

instance : CommSemiring MinPlus where
  nsmul := nsmulRec
  npow := npowRec
  natCast := Nat.unaryCast
  zero_add x := rfl
  add_zero x := by rcases x with _ | a <;> rfl
  add_comm x y := by
    show Cost.add x y = Cost.add y x
    rcases x with _ | a <;> rcases y with _ | b <;> simp [Cost.add, min_comm]
  add_assoc x y z := by
    show Cost.add (Cost.add x y) z = Cost.add x (Cost.add y z)
    rcases x with _ | a <;> rcases y with _ | b <;> rcases z with _ | c <;> simp [Cost.add, min_assoc]
  one_mul x := by
    show Cost.mul (some 0) x = x
    rcases x with _ | a <;> simp [Cost.mul]
  mul_one x := by
    show Cost.mul x (some 0) = x
    rcases x with _ | a <;> simp [Cost.mul]
  zero_mul x := rfl
  mul_zero x := by rcases x with _ | a <;> rfl
  mul_comm x y := by
    show Cost.mul x y = Cost.mul y x
    rcases x with _ | a <;> rcases y with _ | b <;> simp [Cost.mul, add_comm]
  mul_assoc x y z := by
    show Cost.mul (Cost.mul x y) z = Cost.mul x (Cost.mul y z)
    rcases x with _ | a <;> rcases y with _ | b <;> rcases z with _ | c <;> simp [Cost.mul, add_assoc]
  left_distrib x y z := by
    show Cost.mul x (Cost.add y z) = Cost.add (Cost.mul x y) (Cost.mul x z)
    rcases x with _ | a <;> rcases y with _ | b <;> rcases z with _ | c <;> simp [Cost.mul, Cost.add]
  right_distrib x y z := by
    show Cost.mul (Cost.add x y) z = Cost.add (Cost.mul x z) (Cost.mul y z)
    rcases x with _ | a <;> rcases y with _ | b <;> rcases z with _ | c <;> simp [Cost.mul, Cost.add]

/-- An energy as an element of the semiring. -/
def of (e : Int) : MinPlus := some e

theorem hom_of : Hom of := ⟨rfl, fun _ _ => rfl⟩

theorem repr : Repr (R := MinPlus) Cost.ops (fun p x => p = x) :=
  ⟨rfl, rfl, fun h1 h2 => by rw [h1, h2]; rfl, fun h1 h2 => by rw [h1, h2]; rfl⟩

/-- The sum over a non-empty set is the minimum, and it is attained. -/
theorem sum_of {α : Type} {s : Finset α} (hs : s.Nonempty) (f : α → Int) :
    ∃ a ∈ s, ∑ b ∈ s, of (f b) = of (f a) ∧ ∀ b ∈ s, f a ≤ f b := by
  classical
  induction hs using Finset.Nonempty.cons_induction with
  | singleton a => exact ⟨a, mem_singleton_self a, by simp, by simp⟩
  | cons a s ha hs ih =>
    obtain ⟨b, hb, h1, h2⟩ := ih
    rw [Finset.sum_cons, h1]
    rcases le_total (f a) (f b) with h | h
    · refine ⟨a, mem_cons_self a s, ?_, ?_⟩
      · show some (min (f a) (f b)) = some (f a); rw [min_eq_left h]
      · intro c hc
        rcases mem_cons.1 hc with rfl | hc
        exacts [le_rfl, h.trans (h2 c hc)]
    · refine ⟨b, mem_cons_of_mem hb, ?_, ?_⟩
      · show some (min (f a) (f b)) = some (f b); rw [min_eq_right h]
      · intro c hc
        rcases mem_cons.1 hc with rfl | hc
        exacts [h, h2 c hc]

end MinPlus

/-! ## Minimum free energy -/

/-- The open chain. -/
theorem compat_dots (w : List Base) : Compat w (dots w.length) := ⟨size_dots _, ok_dots _ _ _⟩

theorem loopsLe_open (w : List Base) (B : Nat) : dots w.length ∈ ensembleB (full w) w.length B :=
  mem_ensembleB.2 ⟨compat_dots w, loopsLe_dots B _⟩

theorem zukerB_val (B : Nat) (w : List Base) :
    (zukerB B w).val = (∑ S ∈ ensembleB (full w) w.length B, MinPlus.of (energy w S) : MinPlus) :=
  turner_exact (h := MinPlus.of) (g := some) MinPlus.repr MinPlus.hom_of (fun _ => rfl) true w B

/-- **Exactness with a bound on interior loops** (`B = 30` is the rule of ViennaRNA). -/
theorem zukerB_exact (B : Nat) (w : List Base) : ∃ S, Compat w S ∧ loopsLe B S = true ∧ (zukerB B w).val = some (energy w S) ∧
    ∀ S', Compat w S' → loopsLe B S' = true → energy w S ≤ energy w S' := by
  obtain ⟨S, hS, h1, h2⟩ := MinPlus.sum_of ⟨_, loopsLe_open w B⟩ (energy w)
  rw [mem_ensembleB] at hS
  exact ⟨S, hS.1, hS.2, (zukerB_val B w).trans h1, fun S' a b => h2 S' (mem_ensembleB.2 ⟨a, b⟩)⟩

/-- **Zuker's algorithm is exact**: `zukerMFE w` is the minimum of the free energy over all secondary structures of `w`. -/
theorem zuker_mfe_exact (w : List Base) : IsLeast {e | ∃ S, Compat w S ∧ energy w S = e} (zukerMFE w) := by
  obtain ⟨S, h1, _, h3, h4⟩ := zukerB_exact w.length w
  have e : zukerMFE w = energy w S := by unfold zukerMFE; rw [h3]; rfl
  refine ⟨⟨S, h1, e.symm⟩, ?_⟩
  rintro _ ⟨S', h, rfl⟩
  rw [e]
  exact h4 S' h (loopsLe_of_size S' (le_of_eq h.1))

/-- The same statement as a minimum over a finite set. -/
theorem zuker_mfe_min (w : List Base) : zukerMFE w =
    ((full w).ensemble w.length).inf' ⟨_, (Loops.mem_ensemble _ _).2 (compat_dots w)⟩ (energy w) := by
  obtain ⟨⟨S, h1, h2⟩, h3⟩ := zuker_mfe_exact w
  refine le_antisymm (Finset.le_inf' _ _ fun S' hS' => h3 ⟨S', (Loops.mem_ensemble _ _).1 hS', rfl⟩) ?_
  rw [← h2]
  exact Finset.inf'_le _ ((Loops.mem_ensemble _ _).2 h1)

/-- The running time is cubic, also without a restriction of interior loops. -/
theorem zuker_steps (w : List Base) : (zukerB w.length w).steps ≤ 240 * (w.length + 1) ^ 3 := total_steps le_rfl

/-- The running time with a bound `B` on interior loops. -/
theorem zukerB_steps {B : Nat} (w : List Base) (hB : B ≤ w.length) : (zukerB B w).steps ≤ 240 * (w.length + 1) ^ 3 :=
  total_steps hB

end Tier1
