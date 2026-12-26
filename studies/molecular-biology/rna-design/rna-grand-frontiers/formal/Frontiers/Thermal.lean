/-
Temperature in the Full Turner 2004 model: exact enthalpies, affine energies, and the two endpoint theorems.

* `enthalpy w`: loop enthalpies `ΔH` from the official parameter file; `energy w` are the free energies `ΔG` at 37 °C.
* `energyAt t w S = ΔH - (t / 310.15) (ΔH - ΔG)` for the temperature `t` in Kelvin: exact, without rounding, affine in `t`.
* `unique_on_interval`: a unique optimum at two temperatures is the unique optimum at **every real temperature between them**.
* `prob_on_interval`: the probability of `T` at every temperature between two temperatures is at least the smaller of its values there, because
  `1 / P` is convex as a function of `1 / t`.
* `mix a b w`: for a rational temperature a multiple of `energyAt` is an integer loop model, for which the certificates of `ZukerSound.lean` apply.

Conventions for `ΔH`: the tables `*_enthalpies` of the file; the asymmetry term of internal loops is 320 for each site of difference below the cap, and the cap of
300 is a constant; the logarithmic extension beyond 30 sites is purely entropic.  ViennaRNA in addition truncates each table entry to an integer at each temperature
other than 37 °C and clips positive dangles; see ../GRAND_FRONTIERS_RESULTS.md.
Author: Pomirleanu Vlad-Andrei
-/
import Mathlib.Analysis.Convex.SpecificFunctions.Basic
import FullTurner.Boltzmann
import Frontiers.EnthalpyParams
namespace Frontiers
open FullTurner
open Turner (Base SS site legalGU)

/-! ## Loop enthalpies -/

/-- Entry `k` of a packed row. -/
def entryH (row k : Nat) : Int := Int.ofNat (row >>> (16 * k) % 65536) - 32768

/-- Mismatch tables: pair type and two letters. -/
def mismatchH (t : List Nat) (a : Nat) (x y : Base) : Int := entryH (t.getD a 0) (4 * letter x + letter y)

def int11H (a b : Nat) (x y : Base) : Int := entryH ((Enthalpy.int11.getD a []).getD b 0) (4 * letter x + letter y)
def int21H (a b : Nat) (x y z : Base) : Int := entryH ((Enthalpy.int21.getD a []).getD b 0) (16 * letter x + 4 * letter y + letter z)
def int22H (a b : Nat) (x y z u : Base) : Int := entryH ((Enthalpy.int22.getD a []).getD b 0) (64 * letter x + 16 * letter y + 4 * letter z + letter u)

/-- Loop initiation; the extension beyond 30 sites has no enthalpy. -/
def initiationH (t : List Int) (l : Nat) : Int := t.getD (min l 30) 0

def terminalH (t : Nat) : Int := if 2 ≤ t then Enthalpy.terminalAU else 0

def specialH (f : Nat → Base) (i j : Nat) : Option Int :=
  if j = i + 4 ∨ j = i + 5 ∨ j = i + 7 then Enthalpy.special.lookup (letters f (j + 1 - i) i) else none

def hairpinH (f : Nat → Base) (i j : Nat) : Int :=
  match specialH f i j with
  | some e => e
  | none =>
    initiationH Enthalpy.hairpin (j - (i + 1)) +
      if j = i + 4 then terminalH (ptype (f i) (f j)) else mismatchH Enthalpy.mismatchH (ptype (f i) (f j)) (f (i + 1)) (f (j - 1))

/-- Enthalpy of the asymmetry of an internal loop; from five sites of difference on the free energy has reached its constant cap. -/
def asymmetryH (d : Nat) : Int := if 5 ≤ d then Enthalpy.ninioCap else Int.ofNat d * Enthalpy.ninio

def mixedH (m : List Nat) (a b t u : Nat) (x y x' y' : Base) : Int :=
  initiationH Enthalpy.internal (a + b) + asymmetryH ((a - b) + (b - a)) + mismatchH m t x y + mismatchH m u x' y'

/-- Stack, bulge or internal loop; the arguments are those of `interiorT`. -/
def interiorTH (a b t u : Nat) (x y x' y' : Base) : Int :=
  match a, b with
  | 0, 0 => table1 Enthalpy.stack t u
  | 0, 1 => initiationH Enthalpy.bulge 1 + table1 Enthalpy.stack t u
  | 1, 0 => initiationH Enthalpy.bulge 1 + table1 Enthalpy.stack t u
  | 0, b + 2 => initiationH Enthalpy.bulge (b + 2) + terminalH t + terminalH u
  | a + 2, 0 => initiationH Enthalpy.bulge (a + 2) + terminalH t + terminalH u
  | 1, 1 => int11H t u x y
  | 1, 2 => int21H t u x x' y
  | 2, 1 => int21H u t x' x y'
  | 1, b + 3 => mixedH Enthalpy.mismatch1nI 1 (b + 3) t u x y x' y'
  | a + 3, 1 => mixedH Enthalpy.mismatch1nI (a + 3) 1 t u x y x' y'
  | 2, 2 => int22H t u x y' x' y
  | 2, 3 => mixedH Enthalpy.mismatch23I 2 3 t u x y x' y'
  | 3, 2 => mixedH Enthalpy.mismatch23I 3 2 t u x y x' y'
  | a, b => mixedH Enthalpy.mismatchI a b t u x y x' y'

def interiorH (f : Nat → Base) (i j k l : Nat) : Int :=
  interiorTH (k - (i + 1)) (j - (l + 1)) (ptype (f i) (f j)) (ptype (f l) (f k)) (f (i + 1)) (f (j - 1)) (f (l + 1)) (f (k - 1))

def stemH (t : Nat) (x y : Base) : Int := Enthalpy.mlIntern + terminalH t + mismatchH Enthalpy.mismatchM t x y

def extH (n : Nat) (f : Nat → Base) (i j : Nat) : Int :=
  let t := ptype (f i) (f j)
  terminalH t +
    if 0 < i then
      if j + 1 < n then mismatchH Enthalpy.mismatchExt t (f (i - 1)) (f (j + 1))
      else table1 Enthalpy.dangle5 t (letter (f (i - 1)))
    else if j + 1 < n then table1 Enthalpy.dangle3 t (letter (f (j + 1))) else 0

/-- The loop enthalpies of the word `w`, in the convention `-d2`. -/
def enthalpy (w : List Base) : Loops where
  pair i j := decide (i + 4 ≤ j) && legalGU (site w i) (site w j)
  hairpin := hairpinH (site w)
  interior := interiorH (site w)
  mlClose i j := Enthalpy.mlClosing + stemH (ptype (site w j) (site w i)) (site w (j - 1)) (site w (i + 1))
  mlBranch i j := stemH (ptype (site w i) (site w j)) (site w (i - 1)) (site w (j + 1))
  mlUnp := Enthalpy.mlUnpaired
  ext := extH w.length (site w)

/-! ## Integer combinations of two loop models -/

/-- `a H + b G`, loop by loop. -/
def Loops.mix (a b : Int) (H G : Loops) : Loops where
  pair := G.pair
  hairpin i j := a * H.hairpin i j + b * G.hairpin i j
  interior i j k l := a * H.interior i j k l + b * G.interior i j k l
  mlClose i j := a * H.mlClose i j + b * G.mlClose i j
  mlBranch i j := a * H.mlBranch i j + b * G.mlBranch i j
  mlUnp := a * H.mlUnp + b * G.mlUnp
  ext i j := a * H.ext i j + b * G.ext i j

section
variable (a b : Int) (H G : Loops)

theorem mix_mlLoop (S : SS) : ∀ i, (Loops.mix a b H G).mlLoop i S = a * H.mlLoop i S + b * G.mlLoop i S := by
  induction S with
  | nil => intro i; simp [FullTurner.Loops.mlLoop]
  | dot r ih => intro i; simp only [FullTurner.Loops.mlLoop, ih]; simp only [Loops.mix]; ring
  | arc x r _ ihr => intro i; simp only [FullTurner.Loops.mlLoop, ihr]; simp only [Loops.mix]; ring

theorem mix_extLoop (S : SS) : ∀ i, (Loops.mix a b H G).extLoop i S = a * H.extLoop i S + b * G.extLoop i S := by
  induction S with
  | nil => intro i; simp [FullTurner.Loops.extLoop]
  | dot r ih => intro i; simp only [FullTurner.Loops.extLoop, ih]
  | arc x r _ ihr => intro i; simp only [FullTurner.Loops.extLoop, ihr]; simp only [Loops.mix]; ring

theorem mix_loop (i : Nat) (x : SS) : (Loops.mix a b H G).loop i x = a * H.loop i x + b * G.loop i x := by
  unfold FullTurner.Loops.loop
  split
  · rfl
  · rfl
  · rw [mix_mlLoop]; simp only [Loops.mix]; ring

theorem mix_loops (S : SS) : ∀ i, (Loops.mix a b H G).loops i S = a * H.loops i S + b * G.loops i S := by
  induction S with
  | nil => intro i; simp [FullTurner.Loops.loops]
  | dot r ih => intro i; simp only [FullTurner.Loops.loops, ih]
  | arc x r ihx ihr => intro i; simp only [FullTurner.Loops.loops, ihx, ihr, mix_loop]; ring

theorem mix_energy (S : SS) : (Loops.mix a b H G).energy S = a * H.energy S + b * G.energy S := by
  simp only [FullTurner.Loops.energy, mix_extLoop, mix_loops]; ring

theorem mix_ok (S : SS) : ∀ i, (Loops.mix a b H G).ok i S = G.ok i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [FullTurner.Loops.ok, ih]
  | arc x r ihx ihr => intro i; simp only [FullTurner.Loops.ok, ihx, ihr]; rfl

theorem mix_compat (n : Nat) (S : SS) : (Loops.mix a b H G).Compat n S ↔ G.Compat n S := by
  unfold FullTurner.Loops.Compat; rw [mix_ok]
end

/-- The integer model `a ΔH + b ΔG` of the word `w`. -/
def mix (a b : Int) (w : List Base) : Loops := Loops.mix a b (enthalpy w) (full w)

/-! ## Energies at every temperature -/

/-- Enthalpy of `S` on `w` in dcal/mol. -/
abbrev dH (w : List Base) (S : SS) : Int := (enthalpy w).energy S

/-- 37 °C in Kelvin. -/
noncomputable def T37 : ℝ := 310.15

/-- **Free energy at the temperature `t`** (Kelvin), in dcal/mol: `ΔH - (t / T37) (ΔH - ΔG37)`. -/
noncomputable def energyAt (t : ℝ) (w : List Base) (S : SS) : ℝ := (dH w S : ℝ) - t / T37 * ((dH w S : ℝ) - (energy w S : ℝ))

theorem T37_pos : 0 < T37 := by unfold T37; norm_num

/-- At 37 °C this is the energy of the Full Turner 2004 model. -/
theorem energyAt_T37 (w : List Base) (S : SS) : energyAt T37 w S = (energy w S : ℝ) := by
  unfold energyAt; rw [div_self T37_pos.ne']; ring

/-- The energy is affine in the temperature. -/
theorem energyAt_affine (w : List Base) (S : SS) (a b x y : ℝ) (h : x + y = 1) :
    energyAt (x * a + y * b) w S = x * energyAt a w S + y * energyAt b w S := by
  have : y = 1 - x := by linarith
  subst this; unfold energyAt; ring

/-- `T` is the unique optimum of `w` at the temperature `t`; every other structure costs at least `g > 0` more. -/
def UniqueAt (t : ℝ) (w : List Base) (T : SS) (g : ℝ) : Prop := 0 < g ∧ Compat w T ∧ ∀ S, Compat w S → S ≠ T → energyAt t w T + g ≤ energyAt t w S

/-- `T` is an optimum of `w` at the temperature `t`. -/
def OptimalAt (t : ℝ) (w : List Base) (T : SS) : Prop := Compat w T ∧ ∀ S, Compat w S → energyAt t w T ≤ energyAt t w S

private theorem between {lo hi t : ℝ} (h1 : lo ≤ t) (h2 : t ≤ hi) : ∃ x y : ℝ, 0 ≤ x ∧ 0 ≤ y ∧ x + y = 1 ∧ t = x * lo + y * hi := by
  by_cases h : lo = hi
  · exact ⟨1, 0, by norm_num, le_rfl, by norm_num, by subst h; linarith⟩
  · have h3 : 0 < hi - lo := by
      rcases lt_or_eq_of_le (h1.trans h2) with h4 | h4
      · linarith
      · exact absurd h4 h
    refine ⟨(hi - t) / (hi - lo), (t - lo) / (hi - lo), div_nonneg (by linarith) h3.le, div_nonneg (by linarith) h3.le, ?_, ?_⟩
    · rw [← add_div, div_eq_one_iff_eq h3.ne']; ring
    · field_simp; ring

/-- **Endpoint theorem for unique optima.**  If `T` is the unique optimum at the temperatures `lo` and `hi`, then it is the unique optimum at every real temperature
between them, and the gap never falls below the smaller of the two gaps. -/
theorem unique_on_interval {lo hi g g' : ℝ} {w : List Base} {T : SS} (h1 : UniqueAt lo w T g) (h2 : UniqueAt hi w T g') :
    ∀ t ∈ Set.Icc lo hi, UniqueAt t w T (min g g') := by
  rintro t ⟨ht1, ht2⟩
  obtain ⟨x, y, hx, hy, hxy, rfl⟩ := between ht1 ht2
  refine ⟨lt_min h1.1 h2.1, h1.2.1, fun S hS hne => ?_⟩
  have a := mul_le_mul_of_nonneg_left (h1.2.2 S hS hne) hx
  have b := mul_le_mul_of_nonneg_left (h2.2.2 S hS hne) hy
  have c := mul_le_mul_of_nonneg_left (min_le_left g g') hx
  have d := mul_le_mul_of_nonneg_left (min_le_right g g') hy
  have e : min g g' = x * min g g' + y * min g g' := by rw [← add_mul, hxy, one_mul]
  rw [energyAt_affine w S _ _ _ _ hxy, energyAt_affine w T _ _ _ _ hxy, e]
  linarith

/-- If `T` is the unique optimum at `a` and still an optimum at `b`, it is the unique optimum everywhere between them except possibly at `b`. -/
theorem unique_up_to {a b g : ℝ} {w : List Base} {T : SS} (h1 : UniqueAt a w T g) (h2 : OptimalAt b w T) {x : ℝ} (hx : 0 < x) (hx1 : x ≤ 1) :
    UniqueAt (x * a + (1 - x) * b) w T (x * g) := by
  refine ⟨mul_pos hx h1.1, h1.2.1, fun S hS hne => ?_⟩
  have p := mul_le_mul_of_nonneg_left (h1.2.2 S hS hne) hx.le
  have q := mul_le_mul_of_nonneg_left (h2.2 S hS) (by linarith : (0 : ℝ) ≤ 1 - x)
  rw [energyAt_affine w S _ _ _ _ (by ring), energyAt_affine w T _ _ _ _ (by ring)]
  linarith

theorem unique_Ico {a b g : ℝ} {w : List Base} {T : SS} (h1 : UniqueAt a w T g) (h2 : OptimalAt b w T) : ∀ t ∈ Set.Ico a b, ∃ g', UniqueAt t w T g' := by
  rintro t ⟨ha, hb⟩
  have h : 0 < b - a := by linarith
  have := unique_up_to h1 h2 (x := (b - t) / (b - a)) (div_pos (by linarith) h) ((div_le_one h).2 (by linarith))
  have e : (b - t) / (b - a) * a + (1 - (b - t) / (b - a)) * b = t := by field_simp; ring
  rw [e] at this
  exact ⟨_, this⟩

theorem unique_Ioc {a b g : ℝ} {w : List Base} {T : SS} (h1 : UniqueAt b w T g) (h2 : OptimalAt a w T) : ∀ t ∈ Set.Ioc a b, ∃ g', UniqueAt t w T g' := by
  rintro t ⟨ha, hb⟩
  have h : 0 < b - a := by linarith
  have := unique_up_to h1 h2 (x := (t - a) / (b - a)) (div_pos (by linarith) h) ((div_le_one h).2 (by linarith))
  have e : (t - a) / (b - a) * b + (1 - (t - a) / (b - a)) * a = t := by field_simp; ring
  rw [e] at this
  exact ⟨_, this⟩

/-- A structure that is an optimum at `a` and at `b` and the unique optimum at some temperature between them is the unique optimum on the open interval. -/
theorem unique_Ioo {a m b g : ℝ} {w : List Base} {T : SS} (h1 : OptimalAt a w T) (h2 : UniqueAt m w T g) (h3 : OptimalAt b w T) :
    ∀ t ∈ Set.Ioo a b, ∃ g', UniqueAt t w T g' := by
  rintro t ⟨ha, hb⟩
  rcases le_total t m with h | h
  · exact unique_Ioc h2 h1 t ⟨ha, h⟩
  · exact unique_Ico h2 h3 t ⟨h, hb⟩

/-! ## Certificates at rational temperatures -/

/-- For `t = (b / N) T37` and `a = N - b` the number `N · energyAt t` is the energy of the integer model `a ΔH + b ΔG`. -/
theorem energyAt_mix {N b : Int} {t : ℝ} (hN : 0 < N) (ht : t = b / N * T37) (w : List Base) (S : SS) :
    N * energyAt t w S = ((mix (N - b) b w).energy S : ℝ) := by
  have h : (N : ℝ) ≠ 0 := by exact_mod_cast hN.ne'
  unfold energyAt mix
  rw [mix_energy, ht]
  push_cast
  field_simp [T37_pos.ne']
  ring

/-- An integer certificate for the mixed model proves a unique optimum at the temperature `t = (b / N) T37`. -/
theorem uniqueAt_of_mix {N b g : Int} {t : ℝ} {w : List Base} {T : SS} (hN : 0 < N) (ht : t = b / N * T37) (h : (mix (N - b) b w).Unique w.length T g) :
    UniqueAt t w T (g / N) := by
  have hN' : (0 : ℝ) < N := by exact_mod_cast hN
  have hg : (1 : ℝ) ≤ g := by exact_mod_cast h.1
  refine ⟨div_pos (by linarith) hN', (mix_compat _ _ _ _ _ _).1 h.2.1, fun S hS hne => ?_⟩
  have h1 := h.2.2 S ((mix_compat _ _ _ _ _ _).2 hS) hne
  have h2 : (((mix (N - b) b w).energy T : Int) : ℝ) + g ≤ ((mix (N - b) b w).energy S : Int) := by exact_mod_cast h1
  rw [← energyAt_mix hN ht, ← energyAt_mix hN ht] at h2
  refine le_of_mul_le_mul_left ?_ hN'
  rw [mul_add, mul_div_cancel₀ _ hN'.ne']
  exact h2

/-- Valid tables whose value for the whole word is the energy of `T` prove that `T` is an optimum at the temperature `t = (b / N) T37`. -/
theorem optimalAt_of_mix {N b : Int} {t : ℝ} {w : List Base} {T : SS} {c : Cert} (hN : 0 < N) (ht : t = b / N * T37) (hT : Compat w T)
    (hv : validCheck (mix (N - b) b w) w.length c = true) (hW : (mix (N - b) b w).energy T ≤ c.W 0) : OptimalAt t w T := by
  have hN' : (0 : ℝ) < N := by exact_mod_cast hN
  refine ⟨hT, fun S hS => ?_⟩
  have hv := valid_of_check hv
  have hS' : (mix (N - b) b w).Compat w.length S := (mix_compat _ _ _ _ _ _).2 hS
  have h1 := forest_bound hv.outer S 0 0 (by rw [Nat.zero_add]; exact hS'.1) hS'.2 (arcs_bound hv S 0 (by rw [Nat.zero_add]; exact hS'.1.le) hS'.2) (by omega) (by omega)
  rw [← FullTurner.Loops.energy_forest] at h1
  have h2 : (((mix (N - b) b w).energy T : Int) : ℝ) ≤ ((mix (N - b) b w).energy S : Int) := by exact_mod_cast hW.trans h1
  rw [← energyAt_mix hN ht, ← energyAt_mix hN ht] at h2
  exact le_of_mul_le_mul_left h2 hN'

/-- A certificate with cells of 32 bits (offset 2^31). -/
def cellWide (row : List Nat) (i j : Nat) : Int := Int.ofNat (row.getD i 0 >>> (32 * j) % 4294967296) - 2147483648

def packedWide (V R0 R1 R2 : List Nat) (W : Nat) : Cert where
  V := cellWide V
  R m := match m with
    | 0 => cellWide R0
    | 1 => cellWide R1
    | _ => cellWide R2
  W i := Int.ofNat (W >>> (32 * i) % 4294967296) - 2147483648

/-! ## Equilibrium at every temperature -/

/-- The gas constant in dcal/(mol K). -/
noncomputable def gasR : ℝ := 0.198717

theorem gasR_pos : 0 < gasR := by unfold gasR; norm_num

/-- Boltzmann weight of `S` at the temperature `t`. -/
noncomputable def weightAt (t : ℝ) (w : List Base) (S : SS) : ℝ := Real.exp (-energyAt t w S / (gasR * t))

/-- Partition function of `w` at the temperature `t`, over all secondary structures. -/
noncomputable def ZAt (t : ℝ) (w : List Base) : ℝ := ∑ S ∈ (full w).ensemble w.length, weightAt t w S

/-- Equilibrium probability of `T` at the temperature `t`. -/
noncomputable def PAt (t : ℝ) (T : SS) (w : List Base) : ℝ := weightAt t w T / ZAt t w

/-- At 37 °C this is the probability of the Full Turner 2004 model. -/
theorem PAt_T37 (T : SS) (w : List Base) : PAt T37 T w = P T w := by
  have h : gasR * T37 = RT := by unfold gasR T37 RT; norm_num
  unfold PAt ZAt weightAt P FullTurner.Loops.prob FullTurner.Loops.partition
  simp only [energyAt_T37, h]

theorem ZAt_pos {t : ℝ} {w : List Base} {T : SS} (hT : Compat w T) : 0 < ZAt t w :=
  Finset.sum_pos (fun _ _ => Real.exp_pos _) ⟨T, ((full w).mem_ensemble w.length).2 hT⟩

/-- The weight of `S` relative to `T`: the exponent is affine in `1 / t`. -/
theorem weightAt_ratio {t : ℝ} (ht : 0 < t) (w : List Base) (S T : SS) : weightAt t w S / weightAt t w T =
    Real.exp (((dH w T : ℝ) - dH w S) / gasR * (1 / t) + (((dH w S : ℝ) - energy w S) - ((dH w T : ℝ) - energy w T)) / (gasR * T37)) := by
  unfold weightAt
  rw [← Real.exp_sub]
  congr 1
  unfold energyAt
  field_simp [ht.ne', gasR_pos.ne', T37_pos.ne']
  ring

theorem inv_PAt {t : ℝ} {w : List Base} {T : SS} : 1 / PAt t T w = ∑ S ∈ (full w).ensemble w.length, weightAt t w S / weightAt t w T := by
  unfold PAt ZAt; rw [one_div_div, Finset.sum_div]

/-- **Endpoint theorem for probabilities.**  If `T` has probability at least `p` at two temperatures, it has probability at least `p` at every real temperature
between them. -/
theorem prob_on_interval {lo hi p : ℝ} {w : List Base} {T : SS} (hlo : 0 < lo) (hp : 0 < p) (hT : Compat w T) (h1 : p ≤ PAt lo T w) (h2 : p ≤ PAt hi T w) :
    ∀ t ∈ Set.Icc lo hi, p ≤ PAt t T w := by
  rintro t ⟨ht1, ht2⟩
  have ht : 0 < t := hlo.trans_le ht1
  have hhi : 0 < hi := ht.trans_le ht2
  obtain ⟨x, y, hx, hy, hxy, ht'⟩ := between (one_div_le_one_div_of_le ht ht2) (one_div_le_one_div_of_le hlo ht1)
  have pos : ∀ s, 0 < PAt s T w := fun s => div_pos (Real.exp_pos _) (ZAt_pos hT)
  have key : 1 / PAt t T w ≤ x * (1 / PAt hi T w) + y * (1 / PAt lo T w) := by
    rw [inv_PAt, inv_PAt, inv_PAt, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_le_sum fun S _ => ?_
    rw [weightAt_ratio ht, weightAt_ratio hhi, weightAt_ratio hlo, ht']
    generalize ((dH w T : ℝ) - dH w S) / gasR = A
    generalize (((dH w S : ℝ) - energy w S) - ((dH w T : ℝ) - energy w T)) / (gasR * T37) = B
    have hc := convexOn_exp.2 (Set.mem_univ (A * (1 / hi) + B)) (Set.mem_univ (A * (1 / lo) + B)) hx hy hxy
    simp only [smul_eq_mul] at hc
    refine le_trans (le_of_eq ?_) hc
    congr 1
    have : B = x * B + y * B := by rw [← add_mul, hxy, one_mul]
    linear_combination this
  have k1 : 1 / PAt hi T w ≤ 1 / p := one_div_le_one_div_of_le hp h2
  have k2 : 1 / PAt lo T w ≤ 1 / p := one_div_le_one_div_of_le hp h1
  have k3 : 1 / PAt t T w ≤ 1 / p := by
    refine key.trans ((add_le_add (mul_le_mul_of_nonneg_left k1 hx) (mul_le_mul_of_nonneg_left k2 hy)).trans (le_of_eq ?_))
    rw [← add_mul, hxy, one_mul]
  exact (one_div_le_one_div (pos t) hp).1 k3

end Frontiers
