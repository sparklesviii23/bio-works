/-
FRONTIER 4.  Homodimers (Full Turner 2004, dangles -d2, 37 °C, `DuplexInit` = 4.1 kcal/mol).

* `dimer_trap`: the word `AGCUGGCGGGCCGGCCGGCA` folds into a hairpin with probability at least 99.1 percent as a single strand.  Two copies have a common structure whose energy is
  14.7 kcal/mol below that of two hairpins.  The dimer wins at every strand concentration from 1 nmol/l on.
* `no_antidimer`, `always_dimer` (`AlwaysDimer.lean`): the demand `E_duplex ≥ 2 E(T) + gap` with `gap > 0` at the standard concentration 1 mol/l **cannot be met by any word and any
  target with a pair**.  The best possible value is `gap = -60`.
* `hairpin20_antidimer`, `bulge25_antidimer`, `internal26_antidimer`, `internal28_antidimer`, `junction43d_antidimer`: designs with `P ≥ 99 %` for which every dimer structure is
  above two monomers at every strand concentration up to 1 µmol/l, with a certified gap of 7.91 kcal/mol (3.31 for the junction).  The first four attain the universal bound `-60`
  at 1 mol/l (`optimal_gaps`).
* `dimer_separation`: trap and repaired word for the same target.
Author: Pomirleanu Vlad-Andrei
-/
import Frontiers.AlwaysDimer
import Frontiers.AntiDimerJunction
namespace Frontiers
open FullTurner
open Turner (Base SS site)
set_option maxRecDepth 100000
set_option Elab.async false

/-! ## A perfect monomer that dimerises -/

def trapWord : List Base := rna! "AGCUGGCGGGCCGGCCGGCA"
/-- The common target: a hairpin with six pairs and a loop of six sites. -/
def hexaHairpin : SS := ss! ".((((((......))))))."
/-- A structure of two copies: 16 pairs between the strands. -/
def trapDimer : SS := ss! ".((((((.((((.((((((..)))))).)))).))))))."

theorem trap_unique : energy trapWord hexaHairpin = -1210 ∧ UniqueMFE trapWord hexaHairpin 380 :=
  ⟨by decide +kernel, unique_of_check (c := Certs.trap20_z) (by decide +kernel)⟩

theorem trap_prob : (9910 : ℝ) / 10000 ≤ P hexaHairpin trapWord := by
  have h := (prob_ge_of_check (L := full trapWord) (n := trapWord.length) (T := hexaHairpin) (p := 9910) (q := 10000) (c := Certs.trap20_mc) (by decide +kernel)).2.1
  exact_mod_cast h

theorem trap_dimer : Intermolecular trapWord trapDimer ∧ dimerEnergy trapWord trapDimer = -3890 := by decide +kernel

/-- **A perfect monomer that dimerises.**  As a single strand the word has its target with probability at least 99.1 percent.  Two copies have a structure with energy -38.9 kcal/mol, against
-24.2 kcal/mol for two hairpins, and the dimer is still favoured at every strand concentration from 1 nmol/l on. -/
theorem dimer_trap : (9910 : ℝ) / 10000 ≤ P hexaHairpin trapWord ∧ Intermolecular trapWord trapDimer ∧
    dimerEnergy trapWord trapDimer + 1470 = 2 * energy trapWord hexaHairpin ∧
    ∀ c, nanomolar ≤ c → (dimerEnergy trapWord trapDimer : ℝ) + dilution c + 192 ≤ 2 * (energy trapWord hexaHairpin : ℝ) := by
  refine ⟨trap_prob, trap_dimer.1, by rw [trap_dimer.2, trap_unique.1]; rfl, fun c hc => ?_⟩
  have h := dilution_le (d := 1278) (le_nanomolar.trans hc)
  rw [trap_dimer.2, trap_unique.1]
  push_cast at h ⊢
  linarith

/-! ## Certified anti-dimer designs -/

def mono_hairpin20 : List Base := rna! "AGUGGCACAGUACUGCCACA"
def fold_hairpin20 : SS := ss! ".((((((......))))))."
private theorem hairpin20_valid : validCheck (full mono_hairpin20) mono_hairpin20.length Certs.hairpin20_z = true := by decide +kernel
private theorem hairpin20_c0 : crossPairs (unpack 74846848696) (unpack 82294980443717789828792) 20 Certs.hairpin20_d 0 20 = true := by decide +kernel
private theorem hairpin20_cross : crossPairs (unpack 74846848696) (unpack 82294980443717789828792) mono_hairpin20.length Certs.hairpin20_d 0 mono_hairpin20.length = true := by
  have h := hairpin20_c0
  exact h
private theorem hairpin20_l0 : crossLoops mono_hairpin20 (unpack 74846848696) (unpack 82294980443717789828792) 20 Certs.hairpin20_d 1 19 = true := by decide +kernel
private theorem hairpin20_loops : crossLoops mono_hairpin20 (unpack 74846848696) (unpack 82294980443717789828792) mono_hairpin20.length Certs.hairpin20_d 1 (mono_hairpin20.length - 1) = true := by
  have h := hairpin20_l0
  exact h
private theorem hairpin20_rows : extRows mono_hairpin20 mono_hairpin20.length Certs.hairpin20_d = true := by decide +kernel
private theorem hairpin20_outer : crossOuter mono_hairpin20 mono_hairpin20.length Certs.hairpin20_d = true := by decide +kernel

/-- Exact energy, unique optimum with a gap of 3.3 kcal/mol. -/
theorem hairpin20_unique : energy mono_hairpin20 fold_hairpin20 = -1180 ∧ UniqueMFE mono_hairpin20 fold_hairpin20 330 := ⟨by decide +kernel, unique_of_check (c := Certs.hairpin20_z) (by decide +kernel)⟩

theorem hairpin20_prob : (9910 : ℝ) / 10000 ≤ P fold_hairpin20 mono_hairpin20 := by
  have h := (prob_ge_of_check (L := full mono_hairpin20) (n := mono_hairpin20.length) (T := fold_hairpin20) (p := 9910) (q := 10000) (c := Certs.hairpin20_mc) (by decide +kernel)).2.1
  exact_mod_cast h

/-- Every structure of two copies with a pair between the strands has energy at least `2 E(T) - 60`. -/
theorem hairpin20_gap : DimerGap mono_hairpin20 fold_hairpin20 (-60) :=
  gap_of_checks (d := Certs.hairpin20_d) (by decide +kernel) (by decide +kernel) hairpin20_valid hairpin20_rows hairpin20_cross hairpin20_outer hairpin20_loops (by decide +kernel)

/-- **A hairpin with a loop of six sites, 20 nt**: `P ≥ 99.1 %` as a single strand.  At every strand concentration up to 1 µmol/l every dimer structure is at least 7.91 kcal/mol above two monomers. -/
theorem hairpin20_antidimer : (9910 : ℝ) / 10000 ≤ P fold_hairpin20 mono_hairpin20 ∧ AntiDimerAt micromolar mono_hairpin20 fold_hairpin20 791 :=
  ⟨hairpin20_prob, antidimer_of_gap hairpin20_gap (by norm_num)⟩

def mono_bulge25 : List Base := rna! "CGGAGUGGCACAGUACUGCCCUCCU"
def fold_bulge25 : SS := ss! ".((((.((((......))))))))."
private theorem bulge25_valid : validCheck (full mono_bulge25) mono_bulge25.length Certs.bulge25_z = true := by decide +kernel
private theorem bulge25_c0 : crossPairs (unpack 947071663320617) (unpack 1066307897505972588467536899625) 25 Certs.bulge25_d 0 25 = true := by decide +kernel
private theorem bulge25_cross : crossPairs (unpack 947071663320617) (unpack 1066307897505972588467536899625) mono_bulge25.length Certs.bulge25_d 0 mono_bulge25.length = true := by
  have h := bulge25_c0
  exact h
private theorem bulge25_l0 : crossLoops mono_bulge25 (unpack 947071663320617) (unpack 1066307897505972588467536899625) 25 Certs.bulge25_d 1 24 = true := by decide +kernel
private theorem bulge25_loops : crossLoops mono_bulge25 (unpack 947071663320617) (unpack 1066307897505972588467536899625) mono_bulge25.length Certs.bulge25_d 1 (mono_bulge25.length - 1) = true := by
  have h := bulge25_l0
  exact h
private theorem bulge25_rows : extRows mono_bulge25 mono_bulge25.length Certs.bulge25_d = true := by decide +kernel
private theorem bulge25_outer : crossOuter mono_bulge25 mono_bulge25.length Certs.bulge25_d = true := by decide +kernel

/-- Exact energy, unique optimum with a gap of 3.3 kcal/mol. -/
theorem bulge25_unique : energy mono_bulge25 fold_bulge25 = -1470 ∧ UniqueMFE mono_bulge25 fold_bulge25 330 := ⟨by decide +kernel, unique_of_check (c := Certs.bulge25_z) (by decide +kernel)⟩

theorem bulge25_prob : (9915 : ℝ) / 10000 ≤ P fold_bulge25 mono_bulge25 := by
  have h := (prob_ge_of_check (L := full mono_bulge25) (n := mono_bulge25.length) (T := fold_bulge25) (p := 9915) (q := 10000) (c := Certs.bulge25_mc) (by decide +kernel)).2.1
  exact_mod_cast h

/-- Every structure of two copies with a pair between the strands has energy at least `2 E(T) - 60`. -/
theorem bulge25_gap : DimerGap mono_bulge25 fold_bulge25 (-60) :=
  gap_of_checks (d := Certs.bulge25_d) (by decide +kernel) (by decide +kernel) bulge25_valid bulge25_rows bulge25_cross bulge25_outer bulge25_loops (by decide +kernel)

/-- **A stem with a bulge, 25 nt**: `P ≥ 99.15 %` as a single strand.  At every strand concentration up to 1 µmol/l every dimer structure is at least 7.91 kcal/mol above two monomers. -/
theorem bulge25_antidimer : (9915 : ℝ) / 10000 ≤ P fold_bulge25 mono_bulge25 ∧ AntiDimerAt micromolar mono_bulge25 fold_bulge25 791 :=
  ⟨bulge25_prob, antidimer_of_gap bulge25_gap (by norm_num)⟩

def mono_internal26 : List Base := rna! "AGUGCGGGGACAGUACUCCCGGCACA"
def fold_internal26 : SS := ss! ".((((.((((......)))).))))."
private theorem internal26_valid : validCheck (full mono_internal26) mono_internal26.length Certs.internal26_z = true := by decide +kernel
private theorem internal26_c0 : crossPairs (unpack 310437251033528) (unpack 1398085088076518135490225023416) 26 Certs.internal26_d 0 26 = true := by decide +kernel
private theorem internal26_cross : crossPairs (unpack 310437251033528) (unpack 1398085088076518135490225023416) mono_internal26.length Certs.internal26_d 0 mono_internal26.length = true := by
  have h := internal26_c0
  exact h
private theorem internal26_l0 : crossLoops mono_internal26 (unpack 310437251033528) (unpack 1398085088076518135490225023416) 26 Certs.internal26_d 1 25 = true := by decide +kernel
private theorem internal26_loops : crossLoops mono_internal26 (unpack 310437251033528) (unpack 1398085088076518135490225023416) mono_internal26.length Certs.internal26_d 1 (mono_internal26.length - 1) = true := by
  have h := internal26_l0
  exact h
private theorem internal26_rows : extRows mono_internal26 mono_internal26.length Certs.internal26_d = true := by decide +kernel
private theorem internal26_outer : crossOuter mono_internal26 mono_internal26.length Certs.internal26_d = true := by decide +kernel

/-- Exact energy, unique optimum with a gap of 3.6 kcal/mol. -/
theorem internal26_unique : energy mono_internal26 fold_internal26 = -1680 ∧ UniqueMFE mono_internal26 fold_internal26 360 := ⟨by decide +kernel, unique_of_check (c := Certs.internal26_z) (by decide +kernel)⟩

theorem internal26_prob : (9908 : ℝ) / 10000 ≤ P fold_internal26 mono_internal26 := by
  have h := (prob_ge_of_check (L := full mono_internal26) (n := mono_internal26.length) (T := fold_internal26) (p := 9908) (q := 10000) (c := Certs.internal26_mc) (by decide +kernel)).2.1
  exact_mod_cast h

/-- Every structure of two copies with a pair between the strands has energy at least `2 E(T) - 60`. -/
theorem internal26_gap : DimerGap mono_internal26 fold_internal26 (-60) :=
  gap_of_checks (d := Certs.internal26_d) (by decide +kernel) (by decide +kernel) internal26_valid internal26_rows internal26_cross internal26_outer internal26_loops (by decide +kernel)

/-- **A stem with a 1 x 1 internal loop, 26 nt**: `P ≥ 99.08 %` as a single strand.  At every strand concentration up to 1 µmol/l every dimer structure is at least 7.91 kcal/mol above two monomers. -/
theorem internal26_antidimer : (9908 : ℝ) / 10000 ≤ P fold_internal26 mono_internal26 ∧ AntiDimerAt micromolar mono_internal26 fold_internal26 791 :=
  ⟨internal26_prob, antidimer_of_gap internal26_gap (by norm_num)⟩

def mono_internal28 : List Base := rna! "CGCCCCGGGCACAGUACUGCCAAGGGCA"
def fold_internal28 : SS := ss! ".((((..((((......))))..))))."
private theorem internal28_valid : validCheck (full mono_internal28) mono_internal28.length Certs.internal28_z = true := by decide +kernel
private theorem internal28_c0 : crossPairs (unpack 7460655490049369) (unpack 537596884558815742763482594321753) 28 Certs.internal28_d 0 28 = true := by decide +kernel
private theorem internal28_cross : crossPairs (unpack 7460655490049369) (unpack 537596884558815742763482594321753) mono_internal28.length Certs.internal28_d 0 mono_internal28.length = true := by
  have h := internal28_c0
  exact h
private theorem internal28_l0 : crossLoops mono_internal28 (unpack 7460655490049369) (unpack 537596884558815742763482594321753) 28 Certs.internal28_d 1 27 = true := by decide +kernel
private theorem internal28_loops : crossLoops mono_internal28 (unpack 7460655490049369) (unpack 537596884558815742763482594321753) mono_internal28.length Certs.internal28_d 1 (mono_internal28.length - 1) = true := by
  have h := internal28_l0
  exact h
private theorem internal28_rows : extRows mono_internal28 mono_internal28.length Certs.internal28_d = true := by decide +kernel
private theorem internal28_outer : crossOuter mono_internal28 mono_internal28.length Certs.internal28_d = true := by decide +kernel

/-- Exact energy, unique optimum with a gap of 3.3 kcal/mol. -/
theorem internal28_unique : energy mono_internal28 fold_internal28 = -1730 ∧ UniqueMFE mono_internal28 fold_internal28 330 := ⟨by decide +kernel, unique_of_check (c := Certs.internal28_z) (by decide +kernel)⟩

theorem internal28_prob : (9901 : ℝ) / 10000 ≤ P fold_internal28 mono_internal28 := by
  have h := (prob_ge_of_check (L := full mono_internal28) (n := mono_internal28.length) (T := fold_internal28) (p := 9901) (q := 10000) (c := Certs.internal28_mc) (by decide +kernel)).2.1
  exact_mod_cast h

/-- Every structure of two copies with a pair between the strands has energy at least `2 E(T) - 60`. -/
theorem internal28_gap : DimerGap mono_internal28 fold_internal28 (-60) :=
  gap_of_checks (d := Certs.internal28_d) (by decide +kernel) (by decide +kernel) internal28_valid internal28_rows internal28_cross internal28_outer internal28_loops (by decide +kernel)

/-- **A stem with a 2 x 2 internal loop, 28 nt**: `P ≥ 99.01 %` as a single strand.  At every strand concentration up to 1 µmol/l every dimer structure is at least 7.91 kcal/mol above two monomers. -/
theorem internal28_antidimer : (9901 : ℝ) / 10000 ≤ P fold_internal28 mono_internal28 ∧ AntiDimerAt micromolar mono_internal28 fold_internal28 791 :=
  ⟨internal28_prob, antidimer_of_gap internal28_gap (by norm_num)⟩

/-- **The four gaps are the best possible ones.**  By `no_antidimer` no word and no target with a pair has a gap above `-60` at the standard concentration; these designs have exactly `-60`. -/
theorem optimal_gaps :
    (DimerGap mono_hairpin20 fold_hairpin20 (-60) ∧ DimerGap mono_bulge25 fold_bulge25 (-60) ∧ DimerGap mono_internal26 fold_internal26 (-60) ∧
      DimerGap mono_internal28 fold_internal28 (-60)) ∧
    ∀ (w : List Base) (T : SS) (gap : Int), Compat w T → T.arcs 0 ≠ [] → DimerGap w T gap → gap ≤ -60 :=
  ⟨⟨hairpin20_gap, bulge25_gap, internal26_gap, internal28_gap⟩, fun _ _ _ hT hp h => no_antidimer hT hp h⟩

/-- **A positive dimer gap is impossible**: no word has a positive dimer gap at the standard concentration for a target with a pair. -/
theorem positive_gap_impossible {w : List Base} {T : SS} (hT : Compat w T) (hp : T.arcs 0 ≠ []) : ¬ ∃ gap : Int, 0 < gap ∧ DimerGap w T gap := by
  rintro ⟨gap, h1, h2⟩
  have := no_antidimer hT hp h2
  omega

/-- **Trap and repair for the same target.**  Both words have the hairpin with probability at least 99.1 percent as single strands.  At every strand concentration between 1 nmol/l and
1 µmol/l two copies of the first word prefer the dimer, and for the second word every dimer structure is at least 7.91 kcal/mol above two hairpins. -/
theorem dimer_separation : fold_hairpin20 = hexaHairpin ∧ ((9910 : ℝ) / 10000 ≤ P hexaHairpin trapWord ∧ (9910 : ℝ) / 10000 ≤ P hexaHairpin mono_hairpin20) ∧
    ∀ c, nanomolar ≤ c → c ≤ micromolar →
      (∃ S, Intermolecular trapWord S ∧ (dimerEnergy trapWord S : ℝ) + dilution c + 192 ≤ 2 * (energy trapWord hexaHairpin : ℝ)) ∧
      ∀ S, Intermolecular mono_hairpin20 S → 2 * (energy mono_hairpin20 hexaHairpin : ℝ) + 791 ≤ (dimerEnergy mono_hairpin20 S : ℝ) + dilution c := by
  have e : fold_hairpin20 = hexaHairpin := rfl
  refine ⟨e, ⟨trap_prob, hairpin20_prob⟩, fun c h1 h2 => ⟨⟨trapDimer, trap_dimer.1, dimer_trap.2.2.2 c h1⟩, fun S hS => ?_⟩⟩
  have hc : 0 < c := lt_of_lt_of_le (by unfold nanomolar; positivity) h1
  exact hairpin20_antidimer.2 c hc h2 S hS

end Frontiers
