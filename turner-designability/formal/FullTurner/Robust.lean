/-
Uncertain nearest-neighbour energies: the model with an arbitrary table of loop energies close to Turner 2004.

* `LoopKind` lists the loops with all letters that stand in them, `ParamVector` is an arbitrary table of energies for them, and
  `Turner2004` is the table of the Full Turner 2004 model (`perturbed_turner`).
* `TurnerBall δ` consists of all tables that differ from Turner 2004 by at most `δ` (dcal/mol) in every entry: stacks, bulges, internal
  loops, hairpins, helices in the exterior loop and in multiloops, the closing of a multiloop, unpaired sites in multiloops.
* `Near δ n L L'` is the same for the loops of one word, where equal loops at different positions may have different errors.
* `robust_diff`: if all loops of the target cost `+δ` and all other loops `-δ`, every energy difference to the target is at most the
  difference for every table within `±δ`.  One table is the worst case for all rivals and for all tables at the same time.
Author: Pomirleanu Vlad-Andrei
-/
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Set.Basic
import FullTurner.Arcs
import FullTurner.Refute
import FullTurner.McCaskillCheck
namespace FullTurner
open Turner (Base SS site legalGU Item allFrom allFrom_spec)

/-! ## Loops as functions of their letters -/

/-- A loop term with all letters in it. -/
inductive LoopKind where
  /-- the letters from the closing pair to the closing pair -/
  | hairpin (a : List Base)
  /-- stacks, bulges and internal loops: the 5' strand and the 3' strand, both with the letters of the two pairs -/
  | interior (a b : List Base)
  /-- closing pair `xy` of a multiloop, with the inner neighbours `x'` and `y'` -/
  | mlClose (x y x' y' : Base)
  /-- inner helix `xy` of a multiloop with its neighbours `l` and `r` -/
  | mlBranch (l x y r : Base)
  /-- unpaired site of a multiloop -/
  | mlUnp
  /-- helix `xy` in the exterior loop, with its neighbours if they exist -/
  | ext (l : Option Base) (x y : Base) (r : Option Base)
  deriving DecidableEq

/-- A complete table of loop energies in dcal/mol. -/
abbrev ParamVector := LoopKind → Int

/-- The table of the Full Turner 2004 model (dangles -d2, 37 °C). -/
def Turner2004 : ParamVector
  | .hairpin a => hairpinE (site a) 0 (a.length - 1)
  | .interior a b => interiorT (a.length - 2) (b.length - 2) (ptype (site a 0) (site b (b.length - 1)))
      (ptype (site b 0) (site a (a.length - 1))) (site a 1) (site b (b.length - 2)) (site b 1) (site a (a.length - 2))
  | .mlClose x y x' y' => Params.mlClosing + stemE true (ptype y x) y' x'
  | .mlBranch l x y r => stemE true (ptype x y) l r
  | .mlUnp => Params.mlUnpaired
  | .ext l x y r => terminal (ptype x y) +
      match l, r with
      | some a, some c => mismatch Params.mismatchExt (ptype x y) a c
      | some a, none => table1 Params.dangle5 (ptype x y) (letter a)
      | none, some c => table1 Params.dangle3 (ptype x y) (letter c)
      | none, none => 0

/-- The letters of a loop term in a word of length `n`. -/
def kind (n : Nat) (f : Nat → Base) : Item → LoopKind
  | .hairpin i j => .hairpin (letters f (j + 1 - i) i)
  | .interior i j k l => .interior (letters f (k + 1 - i) i) (letters f (j + 1 - l) l)
  | .mlClose i j => .mlClose (f i) (f j) (f (i + 1)) (f (j - 1))
  | .mlBranch i j => .mlBranch (f (i - 1)) (f i) (f j) (f (j + 1))
  | .mlUnp => .mlUnp
  | .ext i j => .ext (if 0 < i then some (f (i - 1)) else none) (f i) (f j) (if j + 1 < n then some (f (j + 1)) else none)

/-- The loop energies of the word `w` for the table `θ`.  The legal pairs are those of the Full Turner 2004 model. -/
def onWord (θ : ParamVector) (w : List Base) : Loops where
  pair := (full w).pair
  hairpin i j := θ (kind w.length (site w) (.hairpin i j))
  interior i j k l := θ (kind w.length (site w) (.interior i j k l))
  mlClose i j := θ (kind w.length (site w) (.mlClose i j))
  mlBranch i j := θ (kind w.length (site w) (.mlBranch i j))
  mlUnp := θ .mlUnp
  ext i j := θ (kind w.length (site w) (.ext i j))

/-- All tables that differ from Turner 2004 by at most `δ` dcal/mol in every entry. -/
def TurnerBall (δ : Int) : Set ParamVector := {θ | ∀ c, |θ c - Turner2004 c| ≤ δ}

/-- Free energy of `S` on `w` for the table `θ`. -/
abbrev PerturbedEnergy (θ : ParamVector) (w : List Base) (S : SS) : Int := (onWord θ w).energy S

/-- `T` is the unique optimum of `w` for the table `θ`; every other structure costs at least `gap ≥ 1` more. -/
abbrev PerturbedMFE (θ : ParamVector) (w : List Base) (T : SS) (gap : Int) : Prop := (onWord θ w).Unique w.length T gap

/-- Equilibrium probability of `T` for the word `w` at 37 °C, for the table `θ`. -/
noncomputable abbrev PerturbedP (θ : ParamVector) (T : SS) (w : List Base) : ℝ := (onWord θ w).prob w.length T

theorem turner_mem {δ : Int} (h : 0 ≤ δ) : Turner2004 ∈ TurnerBall δ := fun c => by simpa using h

theorem ball_mono {δ ε : Int} (h : δ ≤ ε) : TurnerBall δ ⊆ TurnerBall ε := fun _ hθ c => (hθ c).trans h

/-! ## The energy of a structure as a sum over its terms -/

/-- The indices of a term are ordered and lie in a word of length `n`. -/
def InRange (n : Nat) : Item → Prop
  | .hairpin i j => i < j ∧ j < n
  | .interior i j k l => i < k ∧ k < l ∧ l < j ∧ j < n
  | .mlClose i j => i < j ∧ j < n
  | .mlBranch i j => 0 < i ∧ i < j ∧ j + 1 < n
  | .mlUnp => True
  | .ext i j => i < j ∧ j < n

namespace Loops
variable (L : Loops)

/-- Value of a term. -/
def item : Item → Int
  | .hairpin i j => L.hairpin i j
  | .interior i j k l => L.interior i j k l
  | .mlClose i j => L.mlClose i j
  | .mlBranch i j => L.mlBranch i j
  | .mlUnp => L.mlUnp
  | .ext i j => L.ext i j

theorem sum_extItems (S : SS) : ∀ i, ((S.extItems i).map L.item).sum = L.extLoop i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r _ ihr => intro i; simp only [SS.extItems, List.map_cons, List.sum_cons, extLoop, ihr]; rfl

theorem sum_mlItems (S : SS) : ∀ i, ((S.mlItems i).map L.item).sum = L.mlLoop i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [SS.mlItems, List.map_cons, List.sum_cons, mlLoop, ih]; rfl
  | arc x r _ ihr => intro i; simp only [SS.mlItems, List.map_cons, List.sum_cons, mlLoop, ihr]; rfl

theorem sum_loopItems (i : Nat) (x : SS) : ((SS.loopItems i x).map L.item).sum = L.loop i x := by
  unfold SS.loopItems loop
  split
  · rename_i h; simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Int.add_zero, h]; rfl
  · rename_i k y h; simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Int.add_zero, h]; rfl
  · rename_i h; simp only [List.map_cons, List.sum_cons, sum_mlItems, h]; rfl

theorem sum_arcItems (S : SS) : ∀ i, ((S.arcItems i).map L.item).sum = L.loops i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r ihx ihr =>
    intro i
    simp only [SS.arcItems, List.map_append, List.sum_append, sum_loopItems, ihx, ihr, loops]
    omega

/-- The energy is the sum over all terms, for every loop model. -/
theorem energy_items (S : SS) : L.energy S = (S.items.map L.item).sum := by
  simp [energy, SS.items, List.map_append, List.sum_append, sum_extItems, sum_arcItems]

end Loops

theorem item_full (w : List Base) (t : Item) : (full w).item t = evalF true w.length (site w) t := by cases t <;> rfl

theorem item_onWord (θ : ParamVector) (w : List Base) (t : Item) : (onWord θ w).item t = θ (kind w.length (site w) t) := by cases t <;> rfl

section
variable {n : Nat}

theorem inRange_ext (S : SS) : ∀ i, i + S.size ≤ n → ∀ t ∈ S.extItems i, InRange n t := by
  induction S with
  | nil => intro i _ t h; simp [SS.extItems] at h
  | dot r ih => intro i hn t h; simp only [SS.size] at hn; exact ih (i + 1) (by omega) t h
  | arc x r _ ihr =>
    intro i hn t h
    simp only [SS.size] at hn
    rcases List.mem_cons.1 h with rfl | h
    · exact ⟨by omega, by omega⟩
    · exact ihr _ (by omega) t h

theorem inRange_ml (S : SS) : ∀ i, 0 < i → i + S.size < n → ∀ t ∈ S.mlItems i, InRange n t := by
  induction S with
  | nil => intro i _ _ t h; simp [SS.mlItems] at h
  | dot r ih =>
    intro i h0 hn t h
    simp only [SS.size] at hn
    rcases List.mem_cons.1 h with rfl | h
    · trivial
    · exact ih (i + 1) (by omega) (by omega) t h
  | arc x r _ ihr =>
    intro i h0 hn t h
    simp only [SS.size] at hn
    rcases List.mem_cons.1 h with rfl | h
    · exact ⟨by omega, by omega, by omega⟩
    · exact ihr _ (by omega) (by omega) t h

theorem inRange_arcItems (S : SS) : ∀ i, i + S.size ≤ n → ∀ t ∈ S.arcItems i, InRange n t := by
  induction S with
  | nil => intro i _ t h; simp [SS.arcItems] at h
  | dot r ih => intro i hn t h; simp only [SS.size] at hn; exact ih (i + 1) (by omega) t h
  | arc x r ihx ihr =>
    intro i hn t h
    simp only [SS.size] at hn
    simp only [SS.arcItems, List.mem_append] at h
    rcases h with h | h | h
    · unfold SS.loopItems at h
      split at h
      · obtain rfl := List.mem_singleton.1 h; exact ⟨by omega, by omega⟩
      · rename_i k y ht
        obtain rfl := List.mem_singleton.1 h
        have := x.tops_range (i + 1) k y (by rw [ht]; exact List.mem_cons_self ..)
        exact ⟨by omega, by omega, by omega, by omega⟩
      · rcases List.mem_cons.1 h with rfl | h
        · exact ⟨by omega, by omega⟩
        · exact inRange_ml x (i + 1) (by omega) (by omega) t h
    · exact ihx (i + 1) (by omega) t h
    · exact ihr _ (by omega) t h

theorem items_inRange {S : SS} (h : S.size = n) {t : Item} (ht : t ∈ S.items) : InRange n t := by
  rcases List.mem_append.1 ht with h1 | h1
  · exact inRange_ext S 0 (by omega) t h1
  · exact inRange_arcItems S 0 (by omega) t h1
end

/-! ## The table `Turner2004` and the model `full` -/

theorem length_letters (f : Nat → Base) : ∀ c i, (letters f c i).length = c
  | 0, _ => rfl
  | c + 1, i => by simp [letters, length_letters f c]

theorem site_letters (f : Nat → Base) : ∀ c i m, m < c → site (letters f c i) m = f (i + m)
  | 0, _, _, h => by omega
  | c + 1, i, 0, _ => by simp [letters, site]
  | c + 1, i, m + 1, h => by
    have := site_letters f c (i + 1) m (by omega)
    rw [show i + (m + 1) = i + 1 + m by omega, ← this]
    simp [letters, site]

theorem letters_shift {f g : Nat → Base} : ∀ c i s, (∀ m, m < c → g (s + m) = f (i + m)) → letters g c s = letters f c i
  | 0, _, _, _ => rfl
  | c + 1, i, s, h => by
    simp only [letters]
    rw [show g s = f i from h 0 (by omega), letters_shift c (i + 1) (s + 1) fun m hm => by
      rw [show s + 1 + m = s + (m + 1) by omega, show i + 1 + m = i + (m + 1) by omega]; exact h (m + 1) (by omega)]

/-- The table `Turner2004` contains the loop energies of the Full Turner 2004 model. -/
theorem turner_kind {n : Nat} (f : Nat → Base) {t : Item} (h : InRange n t) : Turner2004 (kind n f t) = evalF true n f t := by
  cases t with
  | mlUnp => rfl
  | mlClose i j => rfl
  | mlBranch i j => rfl
  | ext i j =>
    simp only [kind, Turner2004, evalF, extE]
    by_cases h1 : 0 < i <;> by_cases h2 : j + 1 < n <;> simp [h1, h2]
  | hairpin i j =>
    obtain ⟨h1, h2⟩ := h
    simp only [kind, Turner2004, evalF, length_letters]
    have e : ∀ m, m ≤ j - i → site (letters f (j + 1 - i) i) m = f (i + m) := fun m hm => site_letters f _ _ _ (by omega)
    have e0 : letters (site (letters f (j + 1 - i) i)) (j + 1 - i - 1 + 1 - 0) 0 = letters f (j + 1 - i) i := by
      rw [show j + 1 - i - 1 + 1 - 0 = j + 1 - i by omega]
      exact letters_shift _ _ _ fun m hm => by rw [Nat.zero_add]; exact e m (by omega)
    have e1 : site (letters f (j + 1 - i) i) 0 = f i := by simpa using e 0 (by omega)
    have e2 := e (j + 1 - i - 1) (by omega)
    have e3 := e (0 + 1) (by omega)
    have e4 := e (j + 1 - i - 1 - 1) (by omega)
    rw [show i + (j + 1 - i - 1) = j by omega] at e2
    rw [show i + (0 + 1) = i + 1 by omega] at e3
    rw [show i + (j + 1 - i - 1 - 1) = j - 1 by omega] at e4
    have c1 : (j + 1 - i - 1 = 0 + 4 ∨ j + 1 - i - 1 = 0 + 5 ∨ j + 1 - i - 1 = 0 + 7) ↔ (j = i + 4 ∨ j = i + 5 ∨ j = i + 7) := by omega
    have c2 : (j + 1 - i - 1 = 0 + 4) ↔ (j = i + 4) := by omega
    simp only [hairpinE, special, c1, e0, e1, e2, e3, e4]
    simp only [c2, show j + 1 - i - 1 - (0 + 1) = j - (i + 1) by omega]
  | interior i j k l =>
    obtain ⟨h1, h2, h3, h4⟩ := h
    simp only [kind, Turner2004, evalF, interiorE, length_letters]
    have ea : ∀ m, m ≤ k - i → site (letters f (k + 1 - i) i) m = f (i + m) := fun m hm => site_letters f _ _ _ (by omega)
    have eb : ∀ m, m ≤ j - l → site (letters f (j + 1 - l) l) m = f (l + m) := fun m hm => site_letters f _ _ _ (by omega)
    rw [ea 0 (by omega), eb (j + 1 - l - 1) (by omega), eb 0 (by omega), ea (k + 1 - i - 1) (by omega), ea 1 (by omega),
      eb (j + 1 - l - 2) (by omega), eb 1 (by omega), ea (k + 1 - i - 2) (by omega),
      show l + (j + 1 - l - 1) = j by omega, show i + (k + 1 - i - 1) = k by omega, show l + (j + 1 - l - 2) = j - 1 by omega,
      show i + (k + 1 - i - 2) = k - 1 by omega, show k + 1 - i - 2 = k - (i + 1) by omega, show j + 1 - l - 2 = j - (l + 1) by omega]
    rfl

/-- For the table `Turner2004` the perturbed energy is the energy of the Full Turner 2004 model. -/
theorem perturbed_turner {w : List Base} {S : SS} (h : S.size = w.length) : PerturbedEnergy Turner2004 w S = energy w S := by
  simp only [PerturbedEnergy, energy, Loops.energy_items]
  congr 1
  exact List.map_congr_left fun t ht => by rw [item_onWord, turner_kind _ (items_inRange h ht), item_full]

/-! ## Loop energies of one word within `±δ` -/

/-- `L'` has the same pairs as `L`, and all loop terms in a word of length `n` differ by at most `δ`.  Equal loops at different positions
may have different errors, so this covers more than `TurnerBall δ`. -/
structure Near (δ : Int) (n : Nat) (L L' : Loops) : Prop where
  pair : L'.pair = L.pair
  item : ∀ t, InRange n t → L.item t - δ ≤ L'.item t ∧ L'.item t ≤ L.item t + δ

theorem near_of_ball {δ : Int} {θ : ParamVector} (h : θ ∈ TurnerBall δ) (w : List Base) : Near δ w.length (full w) (onWord θ w) := by
  refine ⟨rfl, fun t ht => ?_⟩
  have h1 := abs_le.1 (h (kind w.length (site w) t))
  rw [turner_kind _ ht] at h1
  rw [item_onWord, item_full]
  omega

/-- Loop energies with `+δ` for the terms marked by `b`, `-δ` for all others, and the change `u` for unpaired sites in multiloops. -/
def shiftBy (δ u : Int) (b : Item → Bool) (L : Loops) : Loops where
  pair := L.pair
  hairpin i j := L.hairpin i j + bif b (.hairpin i j) then δ else -δ
  interior i j k l := L.interior i j k l + bif b (.interior i j k l) then δ else -δ
  mlClose i j := L.mlClose i j + bif b (.mlClose i j) then δ else -δ
  mlBranch i j := L.mlBranch i j + bif b (.mlBranch i j) then δ else -δ
  mlUnp := L.mlUnp + u
  ext i j := L.ext i j + bif b (.ext i j) then δ else -δ

theorem item_shiftBy (δ u : Int) (b : Item → Bool) (L : Loops) {t : Item} (ht : t ≠ .mlUnp) :
    (shiftBy δ u b L).item t = L.item t + bif b t then δ else -δ := by
  cases t <;> first | rfl | exact absurd rfl ht

/-- `b` marks exactly the terms of `T`. -/
def MarksOf (n : Nat) (T : SS) (b : Item → Bool) : Prop := ∀ t, InRange n t → t ≠ .mlUnp → (b t = true ↔ t ∈ T.items)

theorem near_shiftBy {δ u : Int} (h1 : -δ ≤ u) (h2 : u ≤ δ) (b : Item → Bool) (n : Nat) (L : Loops) : Near δ n L (shiftBy δ u b L) := by
  refine ⟨rfl, fun t _ => ?_⟩
  by_cases ht : t = .mlUnp
  · subst ht; simp only [Loops.item, shiftBy]; omega
  · rw [item_shiftBy _ _ _ _ ht]; cases b t <;> simp only [Bool.cond_true, Bool.cond_false] <;> omega

/-! ## No term occurs twice -/

/-- The 5' site of the pair that closes the loop. -/
def closeKey : Item → Option Nat
  | .hairpin i _ | .interior i _ _ _ | .mlClose i _ => some i
  | _ => none

/-- The 5' site of a helix in a multiloop or in the exterior loop. -/
def openKey : Item → Option Nat
  | .ext i _ | .mlBranch i _ => some i
  | _ => none

section
variable (a : Nat)

theorem count_close_ml (S : SS) : ∀ i, (S.mlItems i).countP (fun t => closeKey t = some a) = 0 := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simpa [SS.mlItems, closeKey] using ih (i + 1)
  | arc x r _ ihr => intro i; simpa [SS.mlItems, closeKey] using ihr (i + x.size + 2)

theorem count_close_ext (S : SS) : ∀ i, (S.extItems i).countP (fun t => closeKey t = some a) = 0 := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r _ ihr => intro i; simpa [SS.extItems, closeKey] using ihr (i + x.size + 2)

theorem count_close (S : SS) : ∀ i, (S.arcItems i).countP (fun t => closeKey t = some a) ≤ ((S.arcs i).map Prod.fst).count a := by
  induction S with
  | nil => intro i; simp [SS.arcItems]
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r ihx ihr =>
    intro i
    have h1 := ihx (i + 1)
    have h2 := ihr (i + x.size + 2)
    have h0 : (SS.loopItems i x).countP (fun t => closeKey t = some a) = if i = a then 1 else 0 := by
      unfold SS.loopItems
      split
      · by_cases h : i = a <;> simp [closeKey, h]
      · by_cases h : i = a <;> simp [closeKey, h]
      · rw [List.countP_cons, count_close_ml]; by_cases h : i = a <;> simp [closeKey, h]
    simp only [SS.arcItems, SS.arcs, List.countP_append, List.map_cons, List.map_append, List.count_cons, List.count_append, h0, beq_iff_eq]
    omega

/-- Helices in a multiloop and everything below them. -/
theorem count_open (S : SS) : ∀ i, (S.mlItems i).countP (fun t => openKey t = some a) +
    (S.arcItems i).countP (fun t => openKey t = some a) ≤ ((S.arcs i).map Prod.fst).count a := by
  induction S with
  | nil => intro i; simp [SS.arcItems, SS.mlItems]
  | dot r ih =>
    intro i
    have := ih (i + 1)
    simpa [SS.mlItems, SS.arcItems, SS.arcs, openKey] using this
  | arc x r ihx ihr =>
    intro i
    have h1 := ihx (i + 1)
    have h2 := ihr (i + x.size + 2)
    have h0 : (SS.loopItems i x).countP (fun t => openKey t = some a) ≤ (x.mlItems (i + 1)).countP (fun t => openKey t = some a) := by
      unfold SS.loopItems
      split
      · simp [openKey]
      · simp [openKey]
      · simp [openKey]
    have h3 : (if decide (openKey (Item.mlBranch i (i + x.size + 1)) = some a) = true then 1 else 0) = if i = a then 1 else 0 := by simp [openKey]
    simp only [SS.mlItems, SS.arcItems, SS.arcs, List.countP_append, List.countP_cons, List.map_cons, List.map_append, List.count_cons,
      List.count_append, beq_iff_eq, h3]
    omega

theorem count_open_ext (S : SS) : ∀ i, (S.extItems i).countP (fun t => openKey t = some a) = (S.mlItems i).countP (fun t => openKey t = some a) := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simpa [SS.extItems, SS.mlItems, openKey] using ih (i + 1)
  | arc x r _ ihr => intro i; simp only [SS.extItems, SS.mlItems, List.countP_cons, ihr]; rfl
end

/-- Every term except `mlUnp` occurs at most once in the energy of a structure. -/
theorem nodup_items (S : SS) : (S.items.filter (· ≠ .mlUnp)).Nodup := by
  rw [List.nodup_iff_count_le_one]
  intro t
  by_cases ht : t = .mlUnp
  · subst ht; rw [List.count_eq_zero_of_not_mem (by simp)]; omega
  have hone : ∀ a, ((S.arcs 0).map Prod.fst).count a ≤ 1 := fun a => List.nodup_iff_count_le_one.1 (nodup_lefts S 0) a
  refine le_trans ((List.filter_sublist).count_le t) ?_
  have hk : (∃ a, closeKey t = some a) ∨ ∃ a, openKey t = some a := by
    cases t <;> first | exact Or.inl ⟨_, rfl⟩ | exact Or.inr ⟨_, rfl⟩ | exact absurd rfl ht
  rcases hk with ⟨a, ha⟩ | ⟨a, ha⟩
  · have h1 : S.items.count t ≤ S.items.countP (fun t => closeKey t = some a) :=
      List.countP_mono_left fun s _ hs => by obtain rfl := beq_iff_eq.1 hs; simp [ha]
    have h2 := count_close a S 0
    have h3 := hone a
    rw [SS.items, List.countP_append, count_close_ext] at h1
    rw [SS.items]; omega
  · have h1 : S.items.count t ≤ S.items.countP (fun t => openKey t = some a) :=
      List.countP_mono_left fun s _ hs => by obtain rfl := beq_iff_eq.1 hs; simp [ha]
    have h2 := count_open a S 0
    have h3 := hone a
    rw [SS.items, List.countP_append, count_open_ext] at h1
    rw [SS.items]; omega

/-! ## The worst case -/

theorem sum_compare {α : Type} [DecidableEq α] {A B : List α} (hA : A.Nodup) (hB : B.Nodup) {f : α → Int}
    (h1 : ∀ t ∈ A, t ∉ B → 0 ≤ f t) (h2 : ∀ t ∈ B, f t ≤ 0) : (B.map f).sum ≤ (A.map f).sum := by
  rw [← List.sum_toFinset _ hA, ← List.sum_toFinset _ hB, ← Finset.sum_inter_add_sum_sdiff A.toFinset B.toFinset,
    ← Finset.sum_inter_add_sum_sdiff B.toFinset A.toFinset, Finset.inter_comm]
  have h3 : ∑ x ∈ B.toFinset \ A.toFinset, f x ≤ 0 :=
    Finset.sum_nonpos fun t ht => h2 t (List.mem_toFinset.1 (Finset.mem_sdiff.1 ht).1)
  have h4 : 0 ≤ ∑ x ∈ A.toFinset \ B.toFinset, f x := Finset.sum_nonneg fun t ht =>
    h1 t (List.mem_toFinset.1 (Finset.mem_sdiff.1 ht).1) fun h => (Finset.mem_sdiff.1 ht).2 (List.mem_toFinset.2 h)
  omega

theorem sum_filter_ne {f : Item → Int} (h : f .mlUnp = 0) : ∀ l : List Item, ((l.filter (· ≠ .mlUnp)).map f).sum = (l.map f).sum
  | [] => rfl
  | t :: l => by
    by_cases ht : t = .mlUnp
    · subst ht; simp [h, ← sum_filter_ne h l]
    · simp [ht, ← sum_filter_ne h l]

theorem sum_sub (f g : Item → Int) : ∀ l : List Item, (l.map fun t => f t - g t).sum = (l.map f).sum - (l.map g).sum
  | [] => rfl
  | t :: l => by simp only [List.map_cons, List.sum_cons, sum_sub f g l]; omega

section
variable {δ : Int} {n : Nat} {L L' : Loops} {T S : SS} {b : Item → Bool}

/-- **The worst case.**  Let all terms of the target `T` cost `+δ` and all other terms `-δ`.  For this table the energy of every structure
above `T` is at most its energy above `T` for every table within `±δ`. -/
theorem robust_diff (hL : Near δ n L L') (hb : MarksOf n T b) (hT : T.size = n) (hS : S.size = n) :
    (shiftBy δ (L'.mlUnp - L.mlUnp) b L).energy S - (shiftBy δ (L'.mlUnp - L.mlUnp) b L).energy T ≤ L'.energy S - L'.energy T := by
  simp only [Loops.energy_items]
  have h0 : ∀ t, t = Item.mlUnp → L'.item t - (shiftBy δ (L'.mlUnp - L.mlUnp) b L).item t = 0 := by
    rintro t rfl; simp only [Loops.item, shiftBy]; omega
  have key := sum_compare (nodup_items S) (nodup_items T)
    (f := fun t => L'.item t - (shiftBy δ (L'.mlUnp - L.mlUnp) b L).item t)
    (fun t ht hn => by
      simp only [List.mem_filter, decide_eq_true_eq] at ht hn
      have hr := items_inRange hS ht.1
      have hf : b t = false := by
        rw [Bool.eq_false_iff]; intro h; exact hn ⟨(hb t hr ht.2).1 h, ht.2⟩
      have := (hL.item t hr).1
      rw [item_shiftBy _ _ _ _ ht.2, hf, Bool.cond_false]; omega)
    (fun t ht => by
      simp only [List.mem_filter, decide_eq_true_eq] at ht
      have hr := items_inRange hT ht.1
      have := (hL.item t hr).2
      rw [item_shiftBy _ _ _ _ ht.2, (hb t hr ht.2).2 ht.1, Bool.cond_true]; omega)
  rw [sum_filter_ne (h0 _ rfl), sum_filter_ne (h0 _ rfl), sum_sub, sum_sub] at key
  omega

/-- Number of unpaired sites in multiloops. -/
def mlSites (S : SS) : Nat := S.items.count .mlUnp

/-- The energy is an affine function of the change `u` for unpaired sites in multiloops. -/
theorem energy_shiftBy (δ u : Int) (b : Item → Bool) (L : Loops) (S : SS) :
    (shiftBy δ u b L).energy S = (shiftBy δ 0 b L).energy S + u * mlSites S := by
  simp only [Loops.energy_items, mlSites]
  induction S.items with
  | nil => simp
  | cons t l ih =>
    simp only [List.map_cons, List.sum_cons, ih, List.count_cons]
    by_cases ht : t = .mlUnp
    · subst ht
      have : (shiftBy δ u b L).item .mlUnp = (shiftBy δ 0 b L).item .mlUnp + u := by simp only [Loops.item, shiftBy]; omega
      rw [this]; push_cast; simp; ring
    · rw [item_shiftBy _ _ _ _ ht, item_shiftBy _ _ _ _ ht]; simp [ht]; ring

theorem ok_congr (h : L'.pair = L.pair) (S : SS) : ∀ i, L'.ok i S = L.ok i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r ihx ihr => intro i; simp only [Loops.ok, h, ihx, ihr]

theorem compat_congr (h : L'.pair = L.pair) : L'.Compat n S ↔ L.Compat n S := by unfold Loops.Compat; rw [ok_congr h]

/-- The difference to the target lies above one of the two extreme cases for unpaired sites in multiloops. -/
theorem robust_diff_ends (hL : Near δ n L L') (hb : MarksOf n T b) (hT : T.size = n) (hS : S.size = n) :
    (shiftBy δ (-δ) b L).energy S - (shiftBy δ (-δ) b L).energy T ≤ L'.energy S - L'.energy T ∨
    (mlSites S < mlSites T ∧ (shiftBy δ δ b L).energy S - (shiftBy δ δ b L).energy T ≤ L'.energy S - L'.energy T) := by
  have h := robust_diff hL hb hT hS
  have hu := hL.item .mlUnp trivial
  simp only [Loops.item] at hu
  rw [energy_shiftBy δ (L'.mlUnp - L.mlUnp), energy_shiftBy δ (L'.mlUnp - L.mlUnp)] at h
  rw [energy_shiftBy δ (-δ), energy_shiftBy δ (-δ), energy_shiftBy δ δ, energy_shiftBy δ δ]
  by_cases hc : mlSites T ≤ mlSites S
  · left
    have hc' : (0 : Int) ≤ (mlSites S : Int) - mlSites T := by omega
    nlinarith [mul_nonneg hc' (show 0 ≤ L'.mlUnp - L.mlUnp + δ by omega)]
  · right
    have hc' : (0 : Int) ≤ (mlSites T : Int) - mlSites S := by omega
    exact ⟨by omega, by nlinarith [mul_nonneg hc' (show 0 ≤ δ - (L'.mlUnp - L.mlUnp) by omega)]⟩
end

/-! ## Marks from packed tables

For every 5' site `i` of a pair `(i, j)` of the target, the table `A` holds the loop closed by it and the table `B` its role in the
surrounding loop, 24 bits each. -/

theorem beqNat {a b : Nat} : Nat.beq a b = true ↔ a = b := ⟨Nat.eq_of_beq_eq_true, fun h => by subst h; exact Nat.beq_refl _⟩

def slot (A i : Nat) : Nat := A >>> (24 * i) % 16777216

def tableMark (A B : Nat) : Item → Bool
  | .hairpin i j => Nat.beq (slot A i) (4096 * j)
  | .mlClose i j => Nat.beq (slot A i) (4096 * j + 1)
  | .interior i j k l => Nat.beq (slot A i) (4096 * j + 64 * k + l)
  | .ext i j => Nat.beq (slot B i) (4096 * j + 1)
  | .mlBranch i j => Nat.beq (slot B i) (4096 * j + 2)
  | .mlUnp => true

def decodeA (i c : Nat) : Item :=
  if c % 4096 = 0 then .hairpin i (c / 4096) else if c % 4096 = 1 then .mlClose i (c / 4096) else .interior i (c / 4096) (c / 64 % 64) (c % 64)

def decodeB (i c : Nat) : Item := if c % 4096 = 1 then .ext i (c / 4096) else .mlBranch i (c / 4096)

/-- The tables mark exactly the terms of `T`. -/
def markCheck (n : Nat) (T : SS) (A B : Nat) : Bool :=
  Nat.ble n 64 && T.items.all (tableMark A B) &&
  allFrom (fun i => (Nat.beq (slot A i) 0 || decide (decodeA i (slot A i) ∈ T.items)) &&
    (Nat.beq (slot B i) 0 || decide (decodeB i (slot B i) ∈ T.items))) n 0

theorem marks_of_check {n : Nat} {T : SS} {A B : Nat} (h : markCheck n T A B = true) : MarksOf n T (tableMark A B) := by
  simp only [markCheck, Bool.and_eq_true, List.all_eq_true] at h
  obtain ⟨⟨hn, hall⟩, hd⟩ := h
  have hn := Nat.le_of_ble_eq_true hn
  have key : ∀ i, i < n → (slot A i = 0 ∨ decodeA i (slot A i) ∈ T.items) ∧ (slot B i = 0 ∨ decodeB i (slot B i) ∈ T.items) := by
    intro i hi
    have := allFrom_spec hd i (by omega) (by omega)
    simpa only [Bool.and_eq_true, Bool.or_eq_true, beqNat, decide_eq_true_eq] using this
  intro t hr ht
  refine ⟨fun hm => ?_, fun hm => hall t hm⟩
  cases t with
  | mlUnp => exact absurd rfl ht
  | hairpin i j =>
    simp only [InRange] at hr
    simp only [tableMark, beqNat] at hm
    rcases (key i (by omega)).1 with h0 | h0
    · omega
    · rw [hm, decodeA, ite_eq_left (by omega), show 4096 * j / 4096 = j by omega] at h0; exact h0
  | mlClose i j =>
    simp only [InRange] at hr
    simp only [tableMark, beqNat] at hm
    rcases (key i (by omega)).1 with h0 | h0
    · omega
    · rw [hm, decodeA, ite_eq_right (by omega), ite_eq_left (by omega), show (4096 * j + 1) / 4096 = j by omega] at h0; exact h0
  | interior i j k l =>
    simp only [InRange] at hr
    simp only [tableMark, beqNat] at hm
    rcases (key i (by omega)).1 with h0 | h0
    · omega
    · have hl : l < 64 := by omega
      have hk : k < 64 := by omega
      have hc : (64 * k + l) / 4096 = 0 := Nat.div_eq_of_lt (by omega)
      have e1 : (4096 * j + 64 * k + l) / 4096 = j := by rw [Nat.add_assoc, Nat.mul_add_div (by decide), hc]; rfl
      have e2 : (4096 * j + 64 * k + l) % 4096 = 64 * k + l := by
        rw [Nat.add_assoc, Nat.mul_add_mod, Nat.mod_eq_of_lt (by omega)]
      have e3 : (4096 * j + 64 * k + l) / 64 = 64 * j + k := by
        rw [show 4096 * j + 64 * k + l = 64 * (64 * j + k) + l by omega, Nat.mul_add_div (by decide), Nat.div_eq_of_lt hl]; rfl
      have e4 : (4096 * j + 64 * k + l) % 64 = l := by
        rw [show 4096 * j + 64 * k + l = 64 * (64 * j + k) + l by omega, Nat.mul_add_mod, Nat.mod_eq_of_lt hl]
      rw [hm, decodeA, e2, ite_eq_right (by omega), ite_eq_right (by omega), e1, e3, e4, Nat.mul_add_mod, Nat.mod_eq_of_lt hk] at h0; exact h0
  | ext i j =>
    simp only [InRange] at hr
    simp only [tableMark, beqNat] at hm
    rcases (key i (by omega)).2 with h0 | h0
    · omega
    · rw [hm, decodeB, ite_eq_left (by omega), show (4096 * j + 1) / 4096 = j by omega] at h0; exact h0
  | mlBranch i j =>
    simp only [InRange] at hr
    simp only [tableMark, beqNat] at hm
    rcases (key i (by omega)).2 with h0 | h0
    · omega
    · rw [hm, decodeB, ite_eq_right (by omega), show (4096 * j + 2) / 4096 = j by omega] at h0; exact h0

/-! ## Explicit tables -/

/-- The table with `+δ` for the loops in the list and `-δ` for all others. -/
def tilt (δ : Int) (plus : List LoopKind) : ParamVector := fun c => Turner2004 c + if c ∈ plus then δ else -δ

theorem tilt_mem {δ : Int} (h : 0 ≤ δ) (plus : List LoopKind) : tilt δ plus ∈ TurnerBall δ := by
  intro c
  simp only [tilt]
  split <;> rw [abs_le] <;> omega

/-- The same loop read from its other pair. -/
def LoopKind.flip : LoopKind → LoopKind
  | .interior a b => .interior b a
  | c => c

/-- The change of the table does not depend on the pair from which a loop is read. -/
def RespectsRotation (θ : ParamVector) : Prop := ∀ c, θ c.flip - Turner2004 c.flip = θ c - Turner2004 c

theorem flip_flip (c : LoopKind) : c.flip.flip = c := by cases c <;> rfl

theorem tilt_rotation {δ : Int} {plus : List LoopKind} (h : plus.all (fun c => decide (c.flip ∈ plus)) = true) : RespectsRotation (tilt δ plus) := by
  intro c
  have h' : ∀ c ∈ plus, c.flip ∈ plus := by simpa using h
  have : c.flip ∈ plus ↔ c ∈ plus := ⟨fun hc => by have := h' _ hc; rwa [flip_flip] at this, h' c⟩
  simp only [tilt, this]; omega

end FullTurner
