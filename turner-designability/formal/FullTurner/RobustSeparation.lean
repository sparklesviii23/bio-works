/-
Fragile and robust words for the same target.

* `bulge_fragile`: for the bulged stem with 23 sites the word `CGUCGACUGCUGCGGUAGCGGCU` has a unique optimum with gap 200 and `P ≥ 95 %`.  A table that differs from
  Turner 2004 by 14 dcal/mol (0.14 kcal/mol) in every loop makes another hairpin strictly better.  The word `AGCUGAGUCCUAAUGGACCAGCA` keeps the same target as its unique
  optimum for all tables within 112 dcal/mol (1.12 kcal/mol): `bulge_robust_separation`.
* `junction_fragile`: for the three-way junction with 43 sites the word `AGGUGGAGUUGCAUGUGCAACAGGCGCGUCGGCGCCGCCACCC` has a unique optimum with gap 240 and `P ≥ 95 %`, and 8 dcal/mol
  (0.08 kcal/mol) for each loop are enough to destroy it: `junction_robust_separation`.
The tables are the same for equal loops, and their changes do not depend on the pair from which a loop is read.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.CertsFragile
import FullTurner.RobustDesigns
import FullTurner.RobustJunction
namespace FullTurner
open Turner (Base SS site Item)
set_option maxRecDepth 100000

/-- The letters of some loops of `w`, read from both pairs. -/
def plusOf (w : List Base) (l : List Item) : List LoopKind := l.flatMap fun t => [kind w.length (site w) t, (kind w.length (site w) t).flip]

/-- `T` is the unique optimum of `w` with the given gap and has probability at least `p` for Turner 2004, but the table `θ` in `TurnerBall δ` makes `S` strictly better. -/
structure FragileDesign (w : List Base) (T S : SS) (gap : Int) (p : ℝ) (δ : Int) (θ : ParamVector) : Prop where
  nominal : UniqueMFE w T gap
  prob : p ≤ P T w
  near : θ ∈ TurnerBall δ
  rotation : RespectsRotation θ
  rival : Compat w S
  better : PerturbedEnergy θ w S < PerturbedEnergy θ w T

/-- For this table the target is not optimal any more. -/
theorem FragileDesign.fails {w : List Base} {T S : SS} {gap δ : Int} {p : ℝ} {θ : ParamVector} (h : FragileDesign w T S gap p δ θ) :
    ¬ ∃ g, PerturbedMFE θ w T g := by
  rintro ⟨g, hg⟩
  have hb : (onWord θ w).energy S < (onWord θ w).energy T := h.better
  have hne : S ≠ T := by rintro rfl; exact absurd hb (lt_irrefl _)
  have := hg.2.2 S ((compat_congr (L := full w) (L' := onWord θ w) rfl).2 h.rival) hne
  have := hg.1
  omega

theorem fragile_of_check {w : List Base} {T S : SS} {gap δ : Int} {p q : Nat} {plus : List Item} (c : Cert) (d : NCert) (h0 : 0 ≤ δ)
    (h1 : uniqueCheck (full w) w.length T gap c = true) (h2 : probCheck (full w) w.length T p q d = true)
    (h3 : (plusOf w plus).all (fun c => decide (c.flip ∈ plusOf w plus)) = true) (h4 : Compat w S)
    (h5 : PerturbedEnergy (tilt δ (plusOf w plus)) w S < PerturbedEnergy (tilt δ (plusOf w plus)) w T) :
    FragileDesign w T S gap ((p : ℝ) / q) δ (tilt δ (plusOf w plus)) :=
  ⟨unique_of_check h1, (prob_ge_of_check h2).2.1, tilt_mem h0 _, tilt_rotation h3, h4, h5⟩

/-! ## The bulged stem -/

def bulgeFragile_word : List Base := rna! "CGUCGACUGCUGCGGUAGCGGCU"

/-- A table within 14 dcal/mol of Turner 2004. -/
def bulgeFragile_table : ParamVector := tilt 14 (plusOf bulgeFragile_word Certs.bulgeFragile_plus)

theorem bulge_fragile : FragileDesign bulgeFragile_word bulge23 (ss! "........(((((....))))).") 200 ((9532 : Nat) / (10000 : Nat)) 14 bulgeFragile_table :=
  fragile_of_check Certs.bulgeFragile_dp Certs.bulgeFragile_mc (by decide) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- **Fragile against robust, 23 sites.**  The same target, the same quality for Turner 2004; the first word fails for a table within 0.14 kcal/mol, the second one is
correct for all tables within 1.12 kcal/mol. -/
theorem bulge_robust_separation :
    (FragileDesign bulgeFragile_word bulge23 (ss! "........(((((....))))).") 200 ((9532 : Nat) / (10000 : Nat)) 14 bulgeFragile_table ∧
      ¬ ∃ g, PerturbedMFE bulgeFragile_table bulgeFragile_word bulge23 g) ∧
    (∀ θ ∈ TurnerBall 112, PerturbedMFE θ bulge23_word bulge23 1) ∧
    ∀ θ ∈ TurnerBall 60, ((9006 : Nat) : ℝ) / (10000 : Nat) ≤ PerturbedP θ bulge23 bulge23_word :=
  ⟨⟨bulge_fragile, bulge_fragile.fails⟩, fun _ h => bulge23_robust.ball h, fun _ h => bulge23_robust_prob.ball h⟩

/-! ## The three-way junction -/

def junctionFragile_word : List Base := rna! "AGGUGGAGUUGCAUGUGCAACAGGCGCGUCGGCGCCGCCACCC"

/-- A table within 8 dcal/mol of Turner 2004. -/
def junctionFragile_table : ParamVector := tilt 8 (plusOf junctionFragile_word Certs.junctionFragile_plus)

private theorem junctionFragile_unique : uniqueCheck (full junctionFragile_word) junctionFragile_word.length junction43 240 Certs.junctionFragile_dp = true := by
  decide +kernel

private theorem junctionFragile_prob : probCheck (full junctionFragile_word) junctionFragile_word.length junction43 9540 10000 Certs.junctionFragile_mc = true := by
  decide +kernel

theorem junction_fragile : FragileDesign junctionFragile_word junction43 (ss! ".(((((.((((.((((((.....)))))))))).)))))....") 240 ((9540 : Nat) / (10000 : Nat)) 8
    junctionFragile_table :=
  fragile_of_check _ _ (by decide) junctionFragile_unique junctionFragile_prob (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- **Fragile against robust, 43 sites.** -/
theorem junction_robust_separation :
    (FragileDesign junctionFragile_word junction43 (ss! ".(((((.((((.((((((.....)))))))))).)))))....") 240 ((9540 : Nat) / (10000 : Nat)) 8 junctionFragile_table ∧
      ¬ ∃ g, PerturbedMFE junctionFragile_table junctionFragile_word junction43 g) ∧
    (∀ θ ∈ TurnerBall 50, PerturbedMFE θ junction_word junction43 1) ∧
    ∀ θ ∈ TurnerBall 20, ((9449 : Nat) : ℝ) / (10000 : Nat) ≤ PerturbedP θ junction43 junction_word :=
  ⟨⟨junction_fragile, junction_fragile.fails⟩, fun _ h => junction_robust.ball h, fun _ h => junction_robust_prob.ball h⟩

end FullTurner
