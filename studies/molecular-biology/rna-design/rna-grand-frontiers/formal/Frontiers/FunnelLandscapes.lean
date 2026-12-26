/-
FRONTIER 2.  Equal equilibrium, opposite landscapes: a glassy word and a funnel for the same target (Full Turner 2004, dangles -d2, 37 °C).

The landscape of a word is the graph of all its secondary structures; one step adds or removes one pair.

* `glassy_word`: `AGCCGCGGUGGCGGCACCCGGCA` has the bulged stem with probability at least 99 percent.  Its landscape contains a local minimum without a single
  pair of the target, and the barrier from there to the target is **exactly** 11.7 kcal/mol.
* `funnel_word`: `ACUAGAUGCCGAAAGGCACUAGA` has the same target with probability at least 97 percent, and from **every** structure of the word there is a path to the
  target that never climbs more than 1.9 kcal/mol.  The constant 1.9 is attained (`funnel_sharp`), so it is the exact funnel constant.
* `landscape_separation`: both together.
Author: Pomirleanu Vlad-Andrei
-/
import Frontiers.CertsLandscape
namespace Frontiers
open FullTurner
open Turner (Base SS site)
set_option maxRecDepth 100000

/-- The common target: a stem with a bulge of one site. -/
def bulge : SS := ss! ".((((.((((....))))))))."

/-! ## A glassy word -/

def glassy : List Base := rna! "AGCCGCGGUGGCGGCACCCGGCA"
/-- The trap: a hairpin in the first half of the word. -/
def trap : SS := ss! ".(((((....)))))........"

theorem glassy_prob : (99 : ℝ) / 100 ≤ P bulge glassy := by
  have h := (prob_ge_of_check (L := full glassy) (n := glassy.length) (T := bulge) (p := 99) (q := 100) (c := Certs.glassy_mc) (by decide +kernel)).2.1
  exact_mod_cast h

theorem trap_energy : energy glassy trap = -1080 ∧ energy glassy bulge = -1430 := by decide +kernel

theorem trap_localMin : LocalMin glassy trap := localMin_of_check (by decide +kernel)

/-- No pair of the trap is a pair of the target. -/
theorem trap_disjoint : ∀ p ∈ trap.arcs 0, p ∉ bulge.arcs 0 := by decide

/-- **Exact escape barrier 11.7 kcal/mol.**  Some path from the trap to the target climbs exactly 1170 dcal/mol, and every path, of any length and through any
structures, climbs at least as much. -/
theorem trap_barrier : BarrierIs glassy trap bulge 1170 := by
  have e : energy glassy trap + 1170 = 90 := by rw [trap_energy.1]; rfl
  unfold BarrierIs
  rw [e]
  exact saddle_of_basin (C := Certs.trapBasin) (l := Certs.trapPath) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-! ## A funnel -/

def funnel : List Base := rna! "ACUAGAUGCCGAAAGGCACUAGA"

theorem funnel_prob : (97 : ℝ) / 100 ≤ P bulge funnel := by
  have h := (prob_ge_of_check (L := full funnel) (n := funnel.length) (T := bulge) (p := 97) (q := 100) (c := Certs.funnel_mc) (by decide +kernel)).2.1
  exact_mod_cast h

private theorem part0 : partCheck (full funnel) funnel.length bulge Certs.exits 0 300 = true := by decide +kernel
private theorem part1 : partCheck (full funnel) funnel.length bulge Certs.exits 300 300 = true := by decide +kernel
private theorem part2 : partCheck (full funnel) funnel.length bulge Certs.exits 600 300 = true := by decide +kernel
private theorem part3 : partCheck (full funnel) funnel.length bulge Certs.exits 900 300 = true := by decide +kernel
private theorem part4 : partCheck (full funnel) funnel.length bulge Certs.exits 1200 300 = true := by decide +kernel
private theorem part5 : partCheck (full funnel) funnel.length bulge Certs.exits 1500 300 = true := by decide +kernel
private theorem part6 : partCheck (full funnel) funnel.length bulge Certs.exits 1800 300 = true := by decide +kernel
private theorem part7 : partCheck (full funnel) funnel.length bulge Certs.exits 2100 300 = true := by decide +kernel
private theorem part8 : partCheck (full funnel) funnel.length bulge Certs.exits 2400 300 = true := by decide +kernel
private theorem part9 : partCheck (full funnel) funnel.length bulge Certs.exits 2700 300 = true := by decide +kernel
private theorem part10 : partCheck (full funnel) funnel.length bulge Certs.exits 3000 300 = true := by decide +kernel
private theorem part11 : partCheck (full funnel) funnel.length bulge Certs.exits 3300 300 = true := by decide +kernel
private theorem part12 : partCheck (full funnel) funnel.length bulge Certs.exits 3600 300 = true := by decide +kernel
private theorem part_end : restCheck (full funnel) funnel.length bulge Certs.exits 3900 = true := by decide +kernel

private theorem all_parts : restCheck (full funnel) funnel.length bulge Certs.exits 0 = true :=
  rest_of_part part0 rfl <| rest_of_part part1 rfl <| rest_of_part part2 rfl <| rest_of_part part3 rfl <| rest_of_part part4 rfl <| rest_of_part part5 rfl <|
  rest_of_part part6 rfl <| rest_of_part part7 rfl <| rest_of_part part8 rfl <| rest_of_part part9 rfl <| rest_of_part part10 rfl <| rest_of_part part11 rfl <| rest_of_part part12 rfl <| part_end

/-- The list of all structures of the word has 3774 entries. -/
theorem funnel_structures : (enum (full funnel) funnel.length 0 funnel.length).length = 3774 := by decide +kernel

/-- **The whole landscape is a funnel.**  From each of the 3774 structures of the word there is a path to the target that never climbs more than 190 dcal/mol. -/
theorem funnel_funnel : Funnel funnel bulge 190 := funnel_of_check (exits := Certs.exits) (by decide +kernel) all_parts

/-- The structure with the largest barrier. -/
def worstStart : SS := ss! ".((..........((...))))."

/-- The constant cannot be improved: for one structure the barrier is exactly 190 dcal/mol. -/
theorem funnel_sharp : BarrierIs funnel worstStart bulge 190 := by
  have e : energy funnel worstStart + 190 = 790 := by decide +kernel
  unfold BarrierIs
  rw [e]
  exact saddle_of_basin (C := Certs.worstBasin) (l := Certs.worstPath) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-! ## The separation -/

/-- `B` is the exact funnel constant of the word: every structure has a path that climbs at most `B`, and no smaller number has this property. -/
def FunnelConstant (w : List Base) (T : SS) (B : Int) : Prop := Funnel w T B ∧ ∀ B', Funnel w T B' → B ≤ B'

theorem le_of_barrier {w : List Base} {S T : SS} {B B' : Int} (h : BarrierIs w S T B) (hS : Compat w S) (hf : Funnel w T B') : B ≤ B' := by
  obtain ⟨N, γ, hp, hb⟩ := hf S hS
  obtain ⟨t, ht, hl⟩ := h.lower N γ hp
  have : energy w (γ t) ≤ energy w S + B' := hb t ht
  omega

theorem funnel_constant : FunnelConstant funnel bulge 190 :=
  ⟨funnel_funnel, fun _ h => le_of_barrier funnel_sharp (by decide +kernel) h⟩

/-- The landscape of the glassy word is no funnel for any constant below 1170. -/
theorem glassy_no_funnel {B : Int} (h : Funnel glassy bulge B) : 1170 ≤ B := le_of_barrier trap_barrier trap_localMin.1 h

/-- **Glass against funnel.**  Two words with the same target, both with a probability of more than 95 percent at 37 °C.  The first has a non-native local minimum
with an exact escape barrier of 11.7 kcal/mol.  The second has no barrier above 1.9 kcal/mol, from any of its structures. -/
theorem landscape_separation :
    ((99 : ℝ) / 100 ≤ P bulge glassy ∧ LocalMin glassy trap ∧ trap ≠ bulge ∧ BarrierIs glassy trap bulge 1170) ∧
    ((97 : ℝ) / 100 ≤ P bulge funnel ∧ FunnelConstant funnel bulge 190) :=
  ⟨⟨glassy_prob, trap_localMin, by decide, trap_barrier⟩, funnel_prob, funnel_constant⟩

end Frontiers
