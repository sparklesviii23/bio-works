/-
Two copies of one strand: energies and lower bounds for all structures with at least one pair between the strands.

The chain `w|w` has the sites `0, …, 2n - 1` and a nick between the sites `n - 1` and `n`.  A structure of the dimer is a noncrossing structure on this chain; pairs
between the strands may enclose fewer than three sites.  Energies are those of the Full Turner 2004 model with dangles `-d2`, with two changes:

* the loop that contains the nick is an exterior loop (`openLoop`): no loop initiation, every helix end in it has the energy of an exterior helix, with neighbours on its own
  strand only;
* a structure with a pair between the strands has in addition the initiation `DuplexInit` = 410 dcal/mol of the official parameter file.

`dimer_bound`: tables that satisfy local inequalities bound the energy of **every** structure with a pair between the strands from below.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Local
import FullTurner.Arcs
namespace Frontiers
open FullTurner
open Turner (Base SS site legalGU allFrom allFrom_spec)

/-! ## The model -/

/-- Intermolecular initiation in dcal/mol (first entry of the section `Misc` of the parameter file). -/
def duplexInit : Int := 410

/-- The pair `(i, j)` joins the two strands. -/
def spans (n i j : Nat) : Bool := Nat.blt i n && Nat.ble n j

theorem spans_iff {n i j : Nat} : spans n i j = true ↔ i < n ∧ n ≤ j := by simp [spans, Nat.blt_eq]

theorem spans_false {n i j : Nat} (h : n ≤ i ∨ j < n) : spans n i j = false := by
  rw [Bool.eq_false_iff]; intro h'; have := spans_iff.1 h'; omega

section
variable (f : Nat → Base) (n : Nat)

/-- Helix end in an exterior loop, seen from outside the pair `(i, j)`.  Neighbours count only on the same strand. -/
def endOut (i j : Nat) : Int :=
  extV (!(Nat.beq i 0 || Nat.beq i n)) (!(Nat.beq (j + 1) n || Nat.beq (j + 1) (2 * n))) (ptype (f i) (f j)) (f (i - 1)) (f (j + 1))

/-- Helix end in the loop with the nick, seen from inside the pair `(i, j)` between the strands. -/
def endIn (i j : Nat) : Int := extV (!Nat.beq j n) (!Nat.beq (i + 1) n) (ptype (f j) (f i)) (f (j - 1)) (f (i + 1))

/-- The loops of the chain with the letters `f` and the nick before the site `n`. -/
def nicked : Loops where
  pair i j := (Nat.ble (i + 4) j || spans n i j) && legalGU (f i) (f j)
  hairpin := hairpinE f
  interior := interiorE f
  mlClose i j := Params.mlClosing + stemE true (ptype (f j) (f i)) (f (j - 1)) (f (i + 1))
  mlBranch i j := stemE true (ptype (f i) (f j)) (f (i - 1)) (f (j + 1))
  mlUnp := Params.mlUnpaired
  ext := endOut f n

/-- The loop closed by the pair at site `i` with content `x` contains the nick. -/
def openLoop (i : Nat) (x : SS) : Bool := spans n i (i + x.size + 1) && (x.tops (i + 1)).all fun p => !spans n p.1 (p.1 + p.2.size + 1)

/-- Energy of the loop closed by the pair at site `i` with content `x`. -/
def dloop (i : Nat) (x : SS) : Int :=
  if openLoop n i x = true then endIn f n i (i + x.size + 1) + (nicked f n).extLoop (i + 1) x else (nicked f n).loop i x

/-- Sum of the energies of all loops closed by pairs. -/
def dloops : Nat → SS → Int
  | _, .nil => 0
  | i, .dot r => dloops (i + 1) r
  | i, .arc x r => dloop f n i x + dloops (i + 1) x + dloops (i + x.size + 2) r

/-- The pair at site `i` with everything inside it. -/
def arcD (i : Nat) (x : SS) : Int := dloop f n i x + dloops f n (i + 1) x
end

/-- The letters of the chain `w|w`. -/
def chain (w : List Base) : Nat → Base := site (w ++ w)

/-- Some pair of `S` joins the strands. -/
def inter (n : Nat) (S : SS) : Bool := (S.arcs 0).any fun p => spans n p.1 p.2

/-- `S` is a structure of two copies of `w`: noncrossing on the chain `w|w`, Watson-Crick and wobble pairs, at least three sites in every hairpin loop within a strand. -/
def DimerCompat (w : List Base) (S : SS) : Prop := S.size = 2 * w.length ∧ (nicked (chain w) w.length).ok 0 S = true

instance (w : List Base) (S : SS) : Decidable (DimerCompat w S) := inferInstanceAs (Decidable (_ ∧ _))

/-- **Free energy of a structure of two copies of `w`**, in dcal/mol at 37 °C and at the standard concentration 1 mol/l. -/
def dimerEnergy (w : List Base) (S : SS) : Int :=
  (if inter w.length S = true then duplexInit else 0) + (nicked (chain w) w.length).extLoop 0 S + dloops (chain w) w.length 0 S

/-- `S` is a structure with at least one pair between the two strands. -/
def Intermolecular (w : List Base) (S : SS) : Prop := DimerCompat w S ∧ inter w.length S = true

instance (w : List Base) (S : SS) : Decidable (Intermolecular w S) := inferInstanceAs (Decidable (_ ∧ _))

/-! ## Parts within one strand -/

theorem tops_shift (δ : Nat) (S : SS) : ∀ i, S.tops (δ + i) = (S.tops i).map fun p => (δ + p.1, p.2) := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r _ ihr =>
    intro i
    simp only [SS.tops, List.map_cons, List.cons.injEq, true_and]
    rw [show δ + i + x.size + 2 = δ + (i + x.size + 2) by omega, ihr]

/-- The loops of `L'` on the sites `δ, …, δ + n - 1` are those of `L` on `0, …, n - 1`. -/
structure Copy (L L' : Loops) (n δ : Nat) : Prop where
  pair : ∀ i j, i < j → j < n → L'.pair (δ + i) (δ + j) = L.pair i j
  hairpin : ∀ i j, i < j → j < n → L'.hairpin (δ + i) (δ + j) = L.hairpin i j
  interior : ∀ i j k l, i < k → k < l → l < j → j < n → L'.interior (δ + i) (δ + j) (δ + k) (δ + l) = L.interior i j k l
  mlClose : ∀ i j, i < j → j < n → L'.mlClose (δ + i) (δ + j) = L.mlClose i j
  mlBranch : ∀ i j, 1 ≤ i → i < j → j + 1 < n → L'.mlBranch (δ + i) (δ + j) = L.mlBranch i j
  mlUnp : L'.mlUnp = L.mlUnp
  ext : ∀ i j, i < j → j < n → L'.ext (δ + i) (δ + j) = L.ext i j

section
variable {L L' : Loops} {n δ : Nat} (h : Copy L L' n δ)
include h

theorem Copy.mlLoop_eq (S : SS) : ∀ i, 1 ≤ i → i + S.size < n → L'.mlLoop (δ + i) S = L.mlLoop i S := by
  induction S with
  | nil => intro i _ _; rfl
  | dot r ih =>
    intro i h1 h2
    simp only [SS.size] at h2
    simp only [Loops.mlLoop, h.mlUnp]
    rw [show δ + i + 1 = δ + (i + 1) by omega, ih (i + 1) (by omega) (by omega)]
  | arc x r _ ihr =>
    intro i h1 h2
    simp only [SS.size] at h2
    simp only [Loops.mlLoop]
    rw [show δ + i + x.size + 1 = δ + (i + x.size + 1) by omega, show δ + i + x.size + 2 = δ + (i + x.size + 2) by omega,
      h.mlBranch _ _ h1 (by omega) (by omega), ihr _ (by omega) (by omega)]

theorem Copy.extLoop_eq (S : SS) : ∀ i, i + S.size ≤ n → L'.extLoop (δ + i) S = L.extLoop i S := by
  induction S with
  | nil => intro i _; rfl
  | dot r ih =>
    intro i h2
    simp only [SS.size] at h2
    simp only [Loops.extLoop]
    rw [show δ + i + 1 = δ + (i + 1) by omega, ih (i + 1) (by omega)]
  | arc x r _ ihr =>
    intro i h2
    simp only [SS.size] at h2
    simp only [Loops.extLoop]
    rw [show δ + i + x.size + 1 = δ + (i + x.size + 1) by omega, show δ + i + x.size + 2 = δ + (i + x.size + 2) by omega,
      h.ext _ _ (by omega) (by omega), ihr _ (by omega)]

theorem Copy.loop_eq (i : Nat) (x : SS) (hn : i + x.size + 1 < n) : L'.loop (δ + i) x = L.loop i x := by
  have hj : δ + i + x.size + 1 = δ + (i + x.size + 1) := by omega
  have ht := tops_shift δ x (i + 1)
  unfold Loops.loop
  rw [show δ + i + 1 = δ + (i + 1) by omega, ht, hj]
  match hx : x.tops (i + 1) with
  | [] => exact h.hairpin _ _ (by omega) hn
  | [(k, y)] =>
    have hr := x.tops_range _ k y (by rw [hx]; simp)
    simp only [List.map_cons, List.map_nil]
    rw [show δ + k + y.size + 1 = δ + (k + y.size + 1) by omega, h.interior _ _ _ _ (by omega) (by omega) (by omega) hn]
  | a :: b :: t =>
    simp only [List.map_cons]
    rw [h.mlClose _ _ (by omega) hn, h.mlLoop_eq x (i + 1) (by omega) (by omega)]

theorem Copy.loops_eq (S : SS) : ∀ i, i + S.size ≤ n → L'.loops (δ + i) S = L.loops i S := by
  induction S with
  | nil => intro i _; rfl
  | dot r ih =>
    intro i h2
    simp only [SS.size] at h2
    simp only [Loops.loops]
    rw [show δ + i + 1 = δ + (i + 1) by omega, ih (i + 1) (by omega)]
  | arc x r ihx ihr =>
    intro i h2
    simp only [SS.size] at h2
    simp only [Loops.loops]
    rw [h.loop_eq i x (by omega), show δ + i + 1 = δ + (i + 1) by omega, show δ + i + x.size + 2 = δ + (i + x.size + 2) by omega, ihx _ (by omega), ihr _ (by omega)]

theorem Copy.ok_eq (S : SS) : ∀ i, i + S.size ≤ n → L'.ok (δ + i) S = L.ok i S := by
  induction S with
  | nil => intro i _; rfl
  | dot r ih =>
    intro i h2
    simp only [SS.size] at h2
    simp only [Loops.ok]
    rw [show δ + i + 1 = δ + (i + 1) by omega, ih (i + 1) (by omega)]
  | arc x r ihx ihr =>
    intro i h2
    simp only [SS.size] at h2
    simp only [Loops.ok]
    rw [show δ + i + x.size + 1 = δ + (i + x.size + 1) by omega, show δ + i + 1 = δ + (i + 1) by omega, show δ + i + x.size + 2 = δ + (i + x.size + 2) by omega,
      h.pair _ _ (by omega) (by omega), ihx _ (by omega), ihr _ (by omega)]
end

theorem chain_left {w : List Base} {s : Nat} (h : s < w.length) : chain w s = site w s := by
  simp [chain, site, List.getD_eq_getElem?_getD, List.getElem?_append_left h]

theorem chain_right (w : List Base) (s : Nat) : chain w (w.length + s) = site w s := by
  simp only [chain, site, List.getD_eq_getElem?_getD]
  rw [List.getElem?_append_right (Nat.le_add_right _ _), Nat.add_sub_cancel_left]

private theorem letters_eq {f g : Nat → Base} {δ : Nat} : ∀ c i, (∀ s, i ≤ s → s < i + c → g (δ + s) = f s) → letters g c (δ + i) = letters f c i
  | 0, _, _ => rfl
  | c + 1, i, h => by
    simp only [letters]
    rw [h i (Nat.le_refl _) (by omega), show δ + i + 1 = δ + (i + 1) by omega, letters_eq c (i + 1) fun s h1 h2 => h s (by omega) (by omega)]

theorem hairpinE_shift {f g : Nat → Base} {δ i j : Nat} (hij : i < j) (h : ∀ s, i ≤ s → s ≤ j → g (δ + s) = f s) : hairpinE g (δ + i) (δ + j) = hairpinE f i j := by
  have hs : special g (δ + i) (δ + j) = special f i j := by
    unfold special
    by_cases hc : j = i + 4 ∨ j = i + 5 ∨ j = i + 7
    · rw [ite_eq_left hc, ite_eq_left (by omega), show δ + j + 1 - (δ + i) = j + 1 - i by omega, letters_eq _ _ fun s h1 h2 => h s h1 (by omega)]
    · rw [ite_eq_right hc, ite_eq_right (by omega)]
  unfold hairpinE
  rw [hs, show δ + j - (δ + i + 1) = j - (i + 1) by omega, show δ + i + 1 = δ + (i + 1) by omega, show δ + j - 1 = δ + (j - 1) by omega, h i (Nat.le_refl _) (by omega), h j (by omega) (Nat.le_refl _),
    h (i + 1) (by omega) (by omega), h (j - 1) (by omega) (by omega)]
  by_cases hc : j = i + 4
  · rw [ite_eq_left hc, ite_eq_left (by omega)]
  · rw [ite_eq_right hc, ite_eq_right (by omega)]

theorem interiorE_shift {f g : Nat → Base} {δ i j k l : Nat} (h1 : i < k) (h2 : k < l) (h3 : l < j) (h : ∀ s, i ≤ s → s ≤ j → g (δ + s) = f s) :
    interiorE g (δ + i) (δ + j) (δ + k) (δ + l) = interiorE f i j k l := by
  unfold interiorE
  rw [show δ + k - (δ + i + 1) = k - (i + 1) by omega, show δ + j - (δ + l + 1) = j - (l + 1) by omega, show δ + i + 1 = δ + (i + 1) by omega, show δ + j - 1 = δ + (j - 1) by omega,
    show δ + l + 1 = δ + (l + 1) by omega, show δ + k - 1 = δ + (k - 1) by omega, h i (by omega) (by omega), h j (by omega) (by omega), h k (by omega) (by omega), h l (by omega) (by omega),
    h (i + 1) (by omega) (by omega), h (j - 1) (by omega) (by omega), h (l + 1) (by omega) (by omega), h (k - 1) (by omega) (by omega)]

private theorem beqF {a b : Nat} (h : a ≠ b) : Nat.beq a b = false := by
  rw [Bool.eq_false_iff]; intro h'; exact h (Nat.eq_of_beq_eq_true h')

/-- The first strand. -/
theorem copy_left (w : List Base) : Copy (full w) (nicked (chain w) w.length) w.length 0 := by
  have hf : ∀ s, s < w.length → chain w (0 + s) = site w s := fun s hs => by rw [Nat.zero_add]; exact chain_left hs
  refine ⟨fun i j h1 h2 => ?_, fun i j h1 h2 => hairpinE_shift h1 fun s _ h => hf s (by omega), fun i j k l h1 h2 h3 h4 => interiorE_shift h1 h2 h3 fun s _ h => hf s (by omega),
    fun i j h1 h2 => ?_, fun i j h0 h1 h2 => ?_, rfl, fun i j h1 h2 => ?_⟩
  · simp only [nicked, loopsOf]
    rw [spans_false (by omega), Bool.or_false, hf i (by omega), hf j h2]
    congr 1
    rw [Bool.eq_iff_iff]; simp
  · simp only [nicked, loopsOf]
    rw [show 0 + j - 1 = 0 + (j - 1) by omega, show 0 + i + 1 = 0 + (i + 1) by omega, hf i (by omega), hf j h2, hf (j - 1) (by omega), hf (i + 1) (by omega)]
  · simp only [nicked, loopsOf]
    rw [show 0 + i - 1 = 0 + (i - 1) by omega, show 0 + j + 1 = 0 + (j + 1) by omega, hf i (by omega), hf j (by omega), hf (i - 1) (by omega), hf (j + 1) (by omega)]
  · simp only [nicked, loopsOf, endOut]
    rw [extE_eq, beqF (a := 0 + i) (b := w.length) (by omega), beqF (a := 0 + j + 1) (b := 2 * w.length) (by omega), hf i (by omega), hf j h2, Bool.or_false, Bool.or_false]
    by_cases hi : i = 0
    · subst hi
      by_cases hj : j + 1 = w.length
      · simp [extV, hj]
      · have hj' : j + 1 < w.length := by omega
        rw [show 0 + j + 1 = 0 + (j + 1) by omega, hf (j + 1) hj']
        have e : Nat.beq (0 + (j + 1)) w.length = false := beqF (by omega)
        simp [extV, hj, hj']
    · have e0 : Nat.beq (0 + i) 0 = false := beqF (by omega)
      rw [show 0 + i - 1 = 0 + (i - 1) by omega, hf (i - 1) (by omega), e0]
      have hi' : 0 < i := by omega
      by_cases hj : j + 1 = w.length
      · have e : Nat.beq (0 + j + 1) w.length = true := by rw [Nat.zero_add, hj]; exact Nat.beq_refl _
        simp [extV, hi', hj]
      · have hj' : j + 1 < w.length := by omega
        rw [show 0 + j + 1 = 0 + (j + 1) by omega, hf (j + 1) hj']
        have e : Nat.beq (0 + (j + 1)) w.length = false := beqF (by omega)
        simp [extV, hi', hj, hj']

/-- The second strand. -/
theorem copy_right (w : List Base) : Copy (full w) (nicked (chain w) w.length) w.length w.length := by
  have hf : ∀ s, chain w (w.length + s) = site w s := chain_right w
  refine ⟨fun i j h1 h2 => ?_, fun i j h1 h2 => hairpinE_shift h1 fun s _ _ => hf s, fun i j k l h1 h2 h3 h4 => interiorE_shift h1 h2 h3 fun s _ _ => hf s,
    fun i j h1 h2 => ?_, fun i j h0 h1 h2 => ?_, rfl, fun i j h1 h2 => ?_⟩
  · simp only [nicked, loopsOf]
    rw [spans_false (by omega), Bool.or_false, hf i, hf j]
    congr 1
    rw [Bool.eq_iff_iff]; simp; omega
  · simp only [nicked, loopsOf]
    rw [show w.length + j - 1 = w.length + (j - 1) by omega, show w.length + i + 1 = w.length + (i + 1) by omega, hf i, hf j, hf (j - 1), hf (i + 1)]
  · simp only [nicked, loopsOf]
    rw [show w.length + i - 1 = w.length + (i - 1) by omega, show w.length + j + 1 = w.length + (j + 1) by omega, hf i, hf j, hf (i - 1), hf (j + 1)]
  · simp only [nicked, loopsOf, endOut]
    rw [extE_eq, beqF (a := w.length + i) (b := 0) (by omega), beqF (a := w.length + j + 1) (b := w.length) (by omega), hf i, hf j, Bool.false_or, Bool.false_or,
      show w.length + j + 1 = w.length + (j + 1) by omega, hf (j + 1)]
    have e2 : Nat.beq (w.length + (j + 1)) (2 * w.length) = !decide (j + 1 < w.length) := by
      by_cases hj : j + 1 = w.length
      · rw [hj, show w.length + w.length = 2 * w.length by omega, Nat.beq_refl]; simp
      · have hj' : j + 1 < w.length := by omega
        rw [beqF (by omega)]; simp [hj']
    rw [e2]
    by_cases hi : i = 0
    · subst hi
      simp [extV]
    · have e0 : Nat.beq (w.length + i) w.length = false := beqF (by omega)
      rw [show w.length + i - 1 = w.length + (i - 1) by omega, hf (i - 1), e0]
      have hi' : 0 < i := by omega
      simp [extV, hi']

/-! ## Sums over outermost pairs -/

section
variable {f : Nat → Base} {n : Nat}

theorem dloop_intra {i : Nat} {x : SS} (h : n ≤ i ∨ i + x.size + 1 < n) : dloop f n i x = (nicked f n).loop i x := by
  unfold dloop openLoop
  rw [spans_false h]; rfl

/-- Parts of a structure within one strand have no loop with the nick. -/
theorem dloops_intra (S : SS) : ∀ i, n ≤ i ∨ i + S.size ≤ n → dloops f n i S = (nicked f n).loops i S := by
  induction S with
  | nil => intro i _; rfl
  | dot r ih => intro i h; simp only [SS.size] at h; simp only [dloops, Loops.loops]; exact ih (i + 1) (by omega)
  | arc x r ihx ihr =>
    intro i h
    simp only [SS.size] at h
    simp only [dloops, Loops.loops]
    rw [dloop_intra (by omega), ihx _ (by omega), ihr _ (by omega)]

theorem dloops_of_tops (S : SS) : ∀ i, dloops f n i S = ((S.tops i).map fun p => arcD f n p.1 p.2).sum := by
  induction S with
  | nil => intro i; simp [dloops, SS.tops]
  | dot r ih => intro i; simpa [dloops, SS.tops] using ih (i + 1)
  | arc x r _ ihr =>
    intro i
    have := ihr (i + x.size + 2)
    simp only [dloops, SS.tops, List.map_cons, List.sum_cons, arcD] at *
    omega

/-- A pair between the strands lies inside an outermost pair between the strands. -/
theorem top_of_arc (S : SS) : ∀ i, (∃ p ∈ S.arcs i, spans n p.1 p.2 = true) → ∃ p ∈ S.tops i, spans n p.1 (p.1 + p.2.size + 1) = true := by
  induction S with
  | nil => rintro i ⟨p, hp, _⟩; simp [SS.arcs] at hp
  | dot r ih => intro i h; exact ih (i + 1) h
  | arc x r _ ihr =>
    rintro i ⟨p, hp, hs⟩
    simp only [SS.arcs, List.mem_cons, List.mem_append] at hp
    have hs' := spans_iff.1 hs
    rcases hp with rfl | hp | hp
    · exact ⟨(i, x), by simp [SS.tops], hs⟩
    · have := arcs_range x _ p hp
      exact ⟨(i, x), by simp [SS.tops], spans_iff.2 (by simp only; omega)⟩
    · obtain ⟨q, hq, hqs⟩ := ihr _ ⟨p, hp, hs⟩
      exact ⟨q, by simp [SS.tops, hq], hqs⟩
end

/-! ## Lower bounds -/

/-- Tables for the dimer of a word of length `n`.  `c` is a certificate of the single strand.  All other indices are sites of one strand; the second index of `D`, `Q` is a site of
the second strand. -/
structure DCert where
  c : Cert
  /-- exterior structures on `[i, e)` of one strand -/
  X : Nat → Nat → Int
  /-- the pair between site `i` of the first strand and site `j` of the second one, with everything inside -/
  D : Nat → Nat → Int
  /-- multiloop content from site `i` of the first strand to site `e - 1` of the second one, with a pair between the strands and `m` further branches -/
  Q : Nat → Nat → Nat → Int
  /-- exterior loop from site `i` of the first strand on, with a pair between the strands -/
  B : Nat → Int

structure DValid (w : List Base) (d : DCert) : Prop where
  mono : Valid (full w) w.length d.c
  row : ∀ e, e ≤ w.length → RowValid (full w) d.c.V (full w).extCtx (fun _ i => d.X i e) e
  nick : ∀ i j, i < w.length → j < w.length → legalGU (site w i) (site w j) = true →
    d.D i j ≤ endIn (chain w) w.length i (w.length + j) + d.c.W (i + 1) + d.X 0 j
  inner : ∀ i j k l, i < k → k < w.length → l < j → j < w.length → legalGU (site w i) (site w j) = true → legalGU (site w k) (site w l) = true →
    d.D i j ≤ interiorE (chain w) i (w.length + j) k (w.length + l) + d.D k l
  multi : ∀ i j, i < w.length → j < w.length → legalGU (site w i) (site w j) = true →
    d.D i j ≤ (nicked (chain w) w.length).mlClose i (w.length + j) + d.Q 1 (i + 1) j
  skip : ∀ m i e, m ≤ 1 → 1 ≤ i → i < w.length → e < w.length → d.Q m i e ≤ Params.mlUnpaired + d.Q m (i + 1) e
  branch : ∀ m i k e, m ≤ 1 → 1 ≤ i → i < k → k < w.length → e < w.length → (full w).pair i k = true →
    d.Q m i e ≤ (nicked (chain w) w.length).mlBranch i k + d.c.V i k + d.Q (m - 1) (k + 1) e
  cross : ∀ m i l e, m ≤ 1 → 1 ≤ i → i < w.length → l < e → e < w.length → legalGU (site w i) (site w l) = true →
    d.Q m i e ≤ (nicked (chain w) w.length).mlBranch i (w.length + l) + d.D i l + d.c.R m (l + 1) e
  outSkip : ∀ i, i < w.length → d.B i ≤ d.B (i + 1)
  outPair : ∀ i k, i < k → k < w.length → (full w).pair i k = true → d.B i ≤ (full w).ext i k + d.c.V i k + d.B (k + 1)
  outCross : ∀ i l, i < w.length → l < w.length → legalGU (site w i) (site w l) = true →
    d.B i ≤ endOut (chain w) w.length i (w.length + l) + d.D i l + d.c.W (l + 1)

section
variable {w : List Base} {d : DCert} (hv : DValid w d)
include hv

local notation "n" => w.length
local notation "N" => nicked (chain w) w.length

/-- A pair within the first strand. -/
private theorem intra_left {i : Nat} {x : SS} (hn : i + x.size + 1 < n) (hp : (N).pair i (i + x.size + 1) = true) (hok : (N).ok (i + 1) x = true) :
    (full w).pair i (i + x.size + 1) = true ∧ d.c.V i (i + x.size + 1) ≤ arcD (chain w) n i x := by
  have hc := copy_left w
  have h1 := hc.pair i (i + x.size + 1) (by omega) hn
  have h2 := hc.ok_eq x (i + 1) (by omega)
  simp only [Nat.zero_add] at h1 h2
  rw [h1] at hp
  rw [h2] at hok
  refine ⟨hp, ?_⟩
  have h3 := arc_bound hv.mono hn hp hok (arcs_bound hv.mono x (i + 1) (by omega) hok)
  have h4 : arcD (chain w) n i x = (full w).arcE i x := by
    unfold arcD Loops.arcE
    have e1 := hc.loop_eq i x hn
    have e2 := hc.loops_eq x (i + 1) (by omega)
    simp only [Nat.zero_add] at e1 e2
    rw [dloop_intra (by omega), dloops_intra x (i + 1) (by omega), e1, e2]
  rw [h4]; exact h3

/-- Exterior structures on the second strand. -/
private theorem right_ext {S : SS} {i e : Nat} (he : i + S.size = e) (hn : e ≤ n) (hok : (N).ok (n + i) S = true) :
    d.X i e ≤ (N).extLoop (n + i) S + dloops (chain w) n (n + i) S := by
  have hc := copy_right w
  rw [hc.ok_eq S i (by omega)] at hok
  rw [dloops_intra S (n + i) (by omega), hc.extLoop_eq S i (by omega), hc.loops_eq S i (by omega), Loops.ext_split]
  exact forest_bound (hv.row e hn) S i 0 he hok (arcs_bound hv.mono S i (by omega) hok) (by omega) (by omega)

/-- Multiloop content on the second strand. -/
private theorem right_ml {S : SS} {i e m : Nat} (hi : 1 ≤ i) (he : i + S.size = e) (hn : e < n) (hok : (N).ok (n + i) S = true) (hm : m ≤ 1)
    (ht : m ≤ (S.tops (n + i)).length) : d.c.R m i e ≤ (N).mlLoop (n + i) S + dloops (chain w) n (n + i) S := by
  have hc := copy_right w
  rw [hc.ok_eq S i (by omega)] at hok
  rw [tops_shift, List.length_map] at ht
  rw [dloops_intra S (n + i) (by omega), hc.mlLoop_eq S i hi (by omega), hc.loops_eq S i (by omega), Loops.ml_split]
  exact forest_bound (hv.mono.inner e (by omega)) S i m he hok (arcs_bound hv.mono S i (by omega) hok) (by omega) ht

/-- Content of the loop with the nick. -/
private theorem open_bound {e : Nat} (he : e < n) (S : SS) : ∀ i, i ≤ n → i + S.size = n + e → (N).ok i S = true →
    (∀ p ∈ S.tops i, spans n p.1 (p.1 + p.2.size + 1) = false) → d.c.W i + d.X 0 e ≤ (N).extLoop i S + dloops (chain w) n i S := by
  have hW : d.c.W n ≤ 0 := hv.mono.outer.stop
  -- at the nick the rest lies on the second strand
  have key : ∀ S : SS, n + S.size = n + e → (N).ok n S = true → d.c.W n + d.X 0 e ≤ (N).extLoop n S + dloops (chain w) n n S := by
    intro S hs hok
    have := right_ext hv (i := 0) (e := e) (S := S) (by omega) (by omega) hok
    simp only [Nat.add_zero] at this
    omega
  induction S with
  | nil => intro i hi hs hok _; simp only [SS.size] at hs; obtain rfl : i = n := by omega
           exact key .nil (by simp only [SS.size]; omega) hok
  | dot r ih =>
    intro i hi hs hok ht
    by_cases hin : i = n
    · subst hin; exact key _ hs hok
    · simp only [SS.size] at hs
      have h1 := ih (i + 1) (by omega) (by omega) (by simpa [Loops.ok] using hok) ht
      have h2 := hv.mono.outer.unp 0 i (by omega) (by omega)
      simp only [Loops.extCtx] at h2
      simp only [Loops.extLoop, dloops]
      omega
  | arc x r _ ihr =>
    intro i hi hs hok ht
    by_cases hin : i = n
    · subst hin; exact key _ hs hok
    · simp only [SS.size] at hs
      simp only [Loops.ok, Bool.and_eq_true] at hok
      have h0 := ht (i, x) (by simp [SS.tops])
      have hj : i + x.size + 1 < n := by
        by_contra hc
        rw [spans_iff.2 ⟨by simp only; omega, by simp only; omega⟩] at h0; simp at h0
      obtain ⟨hp, hV⟩ := intra_left hv hj hok.1.1 hok.1.2
      have h1 := ihr (i + x.size + 2) (by omega) (by omega) hok.2 fun p hp => ht p (by simp [SS.tops, hp])
      have h2 := hv.mono.outer.pair 0 i (i + x.size + 1) (by omega) (by omega) hj hp
      have h3 := (copy_left w).ext i (i + x.size + 1) (by omega) hj
      simp only [Nat.zero_add] at h3
      simp only [Loops.extCtx, show i + x.size + 1 + 1 = i + x.size + 2 by omega] at h2
      simp only [Loops.extLoop, dloops, h3]
      unfold arcD at hV
      omega

/-- Content of a multiloop that is closed by a pair between the strands and contains another one. -/
private theorem multi_bound {e : Nat} (he : e < n) (S : SS) : ∀ i m, 1 ≤ i → m ≤ 1 → i + S.size = n + e → (N).ok i S = true →
    (∃ p ∈ S.tops i, spans n p.1 (p.1 + p.2.size + 1) = true) → m + 1 ≤ (S.tops i).length →
    (∀ p ∈ S.tops i, spans n p.1 (p.1 + p.2.size + 1) = true → d.D p.1 (p.1 + p.2.size + 1 - n) ≤ arcD (chain w) n p.1 p.2) →
    d.Q m i e ≤ (N).mlLoop i S + dloops (chain w) n i S := by
  induction S with
  | nil => rintro i m _ _ _ _ ⟨p, hp, _⟩; simp [SS.tops] at hp
  | dot r ih =>
    intro i m hi hm hs hok ht hl hD
    simp only [SS.size] at hs
    have hin : i < n := by
      obtain ⟨p, hp, hsp⟩ := ht
      have := SS.tops_range (.dot r) i p.1 p.2 hp
      have := spans_iff.1 hsp
      omega
    have h1 := ih (i + 1) m (by omega) hm (by omega) (by simpa [Loops.ok] using hok) ht hl hD
    have h2 := hv.skip m i e hm hi hin he
    simp only [Loops.mlLoop, dloops]
    change _ ≤ Params.mlUnpaired + _ + _
    omega
  | arc x r _ ihr =>
    intro i m hi hm hs hok ht hl hD
    simp only [SS.size] at hs
    have hin : i < n := by
      obtain ⟨p, hp, hsp⟩ := ht
      have := SS.tops_range (.arc x r) i p.1 p.2 hp
      have := spans_iff.1 hsp
      omega
    simp only [Loops.ok, Bool.and_eq_true] at hok
    simp only [SS.tops, List.length_cons] at hl
    simp only [Loops.mlLoop, dloops]
    by_cases hsp : spans n i (i + x.size + 1) = true
    · -- the pair between the strands
      have hj := (spans_iff.1 hsp).2
      have h0 := hD (i, x) (by simp [SS.tops]) hsp
      simp only at h0
      have hpl : legalGU (site w i) (site w (i + x.size + 1 - n)) = true := by
        have := hok.1.1
        simp only [nicked, Bool.and_eq_true] at this
        have h2 := this.2
        rwa [chain_left hin, show i + x.size + 1 = n + (i + x.size + 1 - n) by omega, chain_right] at h2
      have h1 := hv.cross m i (i + x.size + 1 - n) e hm hi hin (by omega) he hpl
      rw [show n + (i + x.size + 1 - n) = i + x.size + 1 by omega] at h1
      have e1 : i + x.size + 2 = n + (i + x.size + 1 - n + 1) := by omega
      have hok2 := hok.2
      rw [e1] at hok2 hl
      have h2 := right_ml hv (S := r) (i := i + x.size + 1 - n + 1) (e := e) (m := m) (by omega) (by omega) he hok2 hm (by omega)
      rw [e1]
      unfold arcD at h0
      omega
    · -- a branch on the first strand
      have hsp' : spans n i (i + x.size + 1) = false := by simpa using hsp
      have hj : i + x.size + 1 < n := by
        by_contra hc
        exact hsp (spans_iff.2 ⟨hin, by omega⟩)
      obtain ⟨hp, hV⟩ := intra_left hv hj hok.1.1 hok.1.2
      have ht' : ∃ p ∈ r.tops (i + x.size + 2), spans n p.1 (p.1 + p.2.size + 1) = true := by
        obtain ⟨p, hp, hs⟩ := ht
        simp only [SS.tops, List.mem_cons] at hp
        rcases hp with rfl | hp
        · simp only at hs; rw [hs] at hsp'; simp at hsp'
        · exact ⟨p, hp, hs⟩
      have hl' : 1 ≤ (r.tops (i + x.size + 2)).length := by
        obtain ⟨p, hp, _⟩ := ht'
        exact List.length_pos_of_mem hp
      have h1 := ihr (i + x.size + 2) (m - 1) (by omega) (by omega) (by omega) hok.2 ht' (by omega) fun p hp => hD p (by simp [SS.tops, hp])
      have h2 := hv.branch m i (i + x.size + 1) e hm hi (by omega) hj he hp
      rw [show i + x.size + 1 + 1 = i + x.size + 2 by omega] at h2
      unfold arcD at hV
      omega

/-- The table `D` bounds every outermost pair between the strands, with everything inside it. -/
private theorem cross_bound (S : SS) : ∀ i, i + S.size ≤ 2 * n → (N).ok i S = true →
    ∀ p ∈ S.tops i, spans n p.1 (p.1 + p.2.size + 1) = true → d.D p.1 (p.1 + p.2.size + 1 - n) ≤ arcD (chain w) n p.1 p.2 := by
  induction S with
  | nil => intro i _ _ p hp; simp [SS.tops] at hp
  | dot r ih =>
    intro i hn hok p hp
    simp only [SS.size] at hn
    exact ih (i + 1) (by omega) (by simpa [Loops.ok] using hok) p hp
  | arc x r ihx ihr =>
    intro i hn hok p hp hsp
    simp only [SS.size] at hn
    simp only [Loops.ok, Bool.and_eq_true] at hok
    simp only [SS.tops, List.mem_cons] at hp
    rcases hp with rfl | hp
    · simp only at hsp ⊢
      have hs := spans_iff.1 hsp
      have hx := ihx (i + 1) (by omega) hok.1.2
      have hpl : legalGU (site w i) (site w (i + x.size + 1 - n)) = true := by
        have := hok.1.1
        simp only [nicked, Bool.and_eq_true] at this
        have h2 := this.2
        rwa [chain_left hs.1, show i + x.size + 1 = n + (i + x.size + 1 - n) by omega, chain_right] at h2
      have ej : n + (i + x.size + 1 - n) = i + x.size + 1 := by omega
      unfold arcD dloop
      by_cases ho : openLoop n i x = true
      · rw [ite_eq_left ho]
        simp only [openLoop, Bool.and_eq_true, List.all_eq_true, Bool.not_eq_true'] at ho
        have h1 := open_bound hv (e := i + x.size + 1 - n) (by omega) x (i + 1) (by omega) (by omega) hok.1.2 ho.2
        have h2 := hv.nick i (i + x.size + 1 - n) hs.1 (by omega) hpl
        rw [ej] at h2
        omega
      · rw [ite_eq_right ho]
        have ht : ∃ p ∈ x.tops (i + 1), spans n p.1 (p.1 + p.2.size + 1) = true := by
          simp only [openLoop, hsp, Bool.true_and, List.all_eq_true, Bool.not_eq_true'] at ho
          by_contra hc
          exact ho fun p hp => by
            rw [Bool.eq_false_iff]; exact fun h => hc ⟨p, hp, h⟩
        match hx' : x.tops (i + 1) with
        | [] => rw [hx'] at ht; obtain ⟨p, hp, _⟩ := ht; simp at hp
        | [(k, y)] =>
          rw [hx'] at ht
          obtain ⟨p, hp, hps⟩ := ht
          obtain rfl : p = (k, y) := by simpa using hp
          simp only at hps
          have hr := x.tops_range _ k y (by rw [hx']; simp)
          have hks := spans_iff.1 hps
          have h1 := hx (k, y) (by rw [hx']; simp) hps
          simp only at h1
          have hpk : legalGU (site w k) (site w (k + y.size + 1 - n)) = true := by
            have := ((N).ok_tops x (i + 1) hok.1.2 k y (by rw [hx']; simp)).1
            simp only [nicked, Bool.and_eq_true] at this
            have h2 := this.2
            rwa [chain_left hks.1, show k + y.size + 1 = n + (k + y.size + 1 - n) by omega, chain_right] at h2
          have h2 := hv.inner i (i + x.size + 1 - n) k (k + y.size + 1 - n) (by omega) hks.1 (by omega) (by omega) hpl hpk
          rw [ej, show n + (k + y.size + 1 - n) = k + y.size + 1 by omega] at h2
          have h3 : dloops (chain w) n (i + 1) x = arcD (chain w) n k y := by rw [dloops_of_tops, hx']; simp
          have h4 : (N).loop i x = interiorE (chain w) i (i + x.size + 1) k (k + y.size + 1) := by unfold Loops.loop; rw [hx']; rfl
          rw [h3, h4]; omega
        | a :: b :: t =>
          have hl : 2 ≤ (x.tops (i + 1)).length := by rw [hx']; simp
          have h1 := multi_bound hv (e := i + x.size + 1 - n) (by omega) x (i + 1) 1 (by omega) (Nat.le_refl _) (by omega) hok.1.2 ht hl hx
          have h2 := hv.multi i (i + x.size + 1 - n) hs.1 (by omega) hpl
          rw [ej] at h2
          have h4 : (N).loop i x = (N).mlClose i (i + x.size + 1) + (N).mlLoop (i + 1) x := by unfold Loops.loop; rw [hx']
          rw [h4]; omega
    · exact ihr _ (by omega) hok.2 p hp hsp

/-- The exterior loop with a pair between the strands. -/
private theorem outer_bound (S : SS) : ∀ i, i + S.size = 2 * n → (N).ok i S = true → (∃ p ∈ S.tops i, spans n p.1 (p.1 + p.2.size + 1) = true) →
    (∀ p ∈ S.tops i, spans n p.1 (p.1 + p.2.size + 1) = true → d.D p.1 (p.1 + p.2.size + 1 - n) ≤ arcD (chain w) n p.1 p.2) →
    d.B i ≤ (N).extLoop i S + dloops (chain w) n i S := by
  induction S with
  | nil => rintro i _ _ ⟨p, hp, _⟩; simp [SS.tops] at hp
  | dot r ih =>
    intro i hs hok ht hD
    simp only [SS.size] at hs
    have hin : i < n := by
      obtain ⟨p, hp, hsp⟩ := ht
      have := SS.tops_range (.dot r) i p.1 p.2 hp
      have := spans_iff.1 hsp
      omega
    have h1 := ih (i + 1) (by omega) (by simpa [Loops.ok] using hok) ht hD
    have h2 := hv.outSkip i hin
    simp only [Loops.extLoop, dloops]; omega
  | arc x r _ ihr =>
    intro i hs hok ht hD
    simp only [SS.size] at hs
    have hin : i < n := by
      obtain ⟨p, hp, hsp⟩ := ht
      have := SS.tops_range (.arc x r) i p.1 p.2 hp
      have := spans_iff.1 hsp
      omega
    simp only [Loops.ok, Bool.and_eq_true] at hok
    simp only [Loops.extLoop, dloops]
    by_cases hsp : spans n i (i + x.size + 1) = true
    · have hj := (spans_iff.1 hsp).2
      have h0 := hD (i, x) (by simp [SS.tops]) hsp
      simp only at h0
      have hpl : legalGU (site w i) (site w (i + x.size + 1 - n)) = true := by
        have := hok.1.1
        simp only [nicked, Bool.and_eq_true] at this
        have h2 := this.2
        rwa [chain_left hin, show i + x.size + 1 = n + (i + x.size + 1 - n) by omega, chain_right] at h2
      have h1 := hv.outCross i (i + x.size + 1 - n) hin (by omega) hpl
      rw [show n + (i + x.size + 1 - n) = i + x.size + 1 by omega] at h1
      have e1 : i + x.size + 2 = n + (i + x.size + 1 - n + 1) := by omega
      have hok2 := hok.2
      rw [e1] at hok2 ⊢
      -- the rest is a suffix of the second strand
      have hc := copy_right w
      rw [hc.ok_eq r (i + x.size + 1 - n + 1) (by omega)] at hok2
      have h2 := forest_bound hv.mono.outer r (i + x.size + 1 - n + 1) 0 (by omega) hok2 (arcs_bound hv.mono r _ (by omega) hok2) (by omega) (by omega)
      rw [← Loops.ext_split, ← hc.extLoop_eq r _ (by omega), ← hc.loops_eq r _ (by omega), ← dloops_intra r _ (by omega)] at h2
      unfold arcD at h0
      change _ ≤ endOut (chain w) n i (i + x.size + 1) + _ + _
      omega
    · have hsp' : spans n i (i + x.size + 1) = false := by simpa using hsp
      have hj : i + x.size + 1 < n := by
        by_contra hc
        exact hsp (spans_iff.2 ⟨hin, by omega⟩)
      obtain ⟨hp, hV⟩ := intra_left hv hj hok.1.1 hok.1.2
      have ht' : ∃ p ∈ r.tops (i + x.size + 2), spans n p.1 (p.1 + p.2.size + 1) = true := by
        obtain ⟨p, hp, hs⟩ := ht
        simp only [SS.tops, List.mem_cons] at hp
        rcases hp with rfl | hp
        · simp only at hs; rw [hs] at hsp'; simp at hsp'
        · exact ⟨p, hp, hs⟩
      have h1 := ihr (i + x.size + 2) (by omega) hok.2 ht' fun p hp => hD p (by simp [SS.tops, hp])
      have h2 := hv.outPair i (i + x.size + 1) (by omega) hj hp
      have h3 := (copy_left w).ext i (i + x.size + 1) (by omega) hj
      simp only [Nat.zero_add] at h3
      rw [show i + x.size + 1 + 1 = i + x.size + 2 by omega] at h2
      unfold arcD at hV
      rw [h3]; omega

/-- **Lower bound for all structures with a pair between the strands.** -/
theorem dimer_bound {S : SS} (hS : Intermolecular w S) : duplexInit + d.B 0 ≤ dimerEnergy w S := by
  obtain ⟨⟨hs, hok⟩, hi⟩ := hS
  have ht := @top_of_arc w.length S 0 (by simpa [inter, List.any_eq_true] using hi)
  have h1 := outer_bound hv S 0 (by omega) hok ht (cross_bound hv S 0 (by omega) hok)
  unfold dimerEnergy
  rw [ite_eq_left hi]; omega
end

end Frontiers
