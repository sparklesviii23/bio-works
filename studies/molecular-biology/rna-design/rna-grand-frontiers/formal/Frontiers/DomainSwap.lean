/-
Domain swap: two copies of any folded strand can do better than two separate molecules.

Let `T` be a structure of a word `w` with at least one pair.  Follow from outside to inside the first pair of each loop until a hairpin loop is reached.  In the swapped dimer
(`swapTop`) each pair `(i, j)` on this way is replaced by the two pairs between the strands, `(i, j')` and `(j, i')`, and all other branches stay as they are.  Every loop of `T`
then occurs twice, with the exception of the hairpin loop at the end: the two copies of this loop face each other and form an internal loop or a short duplex (`core`).

* `swap_energy`: the energy of the swapped dimer is exactly `2 E(T) + 410 + (energy between the two copies of the hairpin loop) - 2 (energy of the hairpin loop)`.
* `swap_gain`: for every hairpin loop of every size and with all letters the sum of the last three terms is at most `-60`.
* `always_dimer`: hence **no word and no target with a pair** has `E_duplex ≥ 2 E(T) - 59` for all structures with pairs between the strands.  At the standard concentration of 1 mol/l
  every folded strand of the Full Turner 2004 model prefers to dimerise.
Author: Pomirleanu Vlad-Andrei
-/
import Mathlib.Tactic.Ring
import FullTurner.CrossCheck
import Frontiers.Dimer
namespace Frontiers
open FullTurner
open Turner (Base SS site legalGU dots size_dots tops_dots tops_append)

/-! ## The swapped structure -/

/-- A chain of pairs; the gaps `(p, q)` are the numbers of unpaired sites on both strands before the next pair.  The last pair encloses `M`. -/
def core : List (Nat × Nat) → SS → SS
  | [], M => M
  | g :: gs, M => (dots g.1).append (.arc (core gs M) (dots g.2))

/-- Content of a swapped pair whose original content starts with `p` unpaired sites, followed by the second argument.  `M` is enclosed by the second copy of the pair. -/
def swapIn (g : Nat → SS → List (Nat × Nat)) : Nat → Nat → SS → SS → SS
  | i, p, .nil, M => core (g i (dots p)) M
  | i, p, .dot r, M => swapIn g i (p + 1) r M
  | i, p, .arc y r, M => (dots p).append (.arc (swapIn g (i + 1 + p) 0 y (r.append (.arc M (dots p)))) r)

/-- The hairpin loop at the end of the way: 5' site of its closing pair and number of unpaired sites. -/
def tip : Nat → Nat → SS → Nat × Nat
  | i, p, .nil => (i, p)
  | i, p, .dot r => tip i (p + 1) r
  | i, p, .arc y _ => tip (i + 1 + p) 0 y

/-- The swapped dimer; `a` is the number of unpaired sites before the first pair. -/
def swapTop (g : Nat → SS → List (Nat × Nat)) : Nat → SS → SS
  | a, .nil => (dots a).append (dots a)
  | a, .dot r => swapTop g (a + 1) r
  | a, .arc x r => (dots a).append (.arc (swapIn g a 0 x (r.append (dots a))) r)

/-- The hairpin loop at the end of the way, from outside. -/
def tipTop : Nat → SS → Nat × Nat
  | a, .nil => (a, 0)
  | a, .dot r => tipTop (a + 1) r
  | a, .arc x _ => tip a 0 x

/-- Energy of the loops along a chain that starts with the pair `(i, j)`. -/
def coreE (f : Nat → Base) : Nat → Nat → List (Nat × Nat) → Int
  | _, _, [] => 0
  | i, j, g :: gs => interiorE f i j (i + 1 + g.1) (j - 1 - g.2) + coreE f (i + 1 + g.1) (j - 1 - g.2) gs

/-- All pairs of the chain are legal, and the last one is `(b, a)`. -/
def coreOK (f : Nat → Base) (b a : Nat) : Nat → Nat → List (Nat × Nat) → Prop
  | i, j, [] => i = b ∧ j = a
  | i, j, g :: gs => i + 1 + g.1 ≤ b ∧ a + 1 + g.2 ≤ j ∧ legalGU (f (i + 1 + g.1)) (f (j - 1 - g.2)) = true ∧ coreOK f b a (i + 1 + g.1) (j - 1 - g.2) gs

/-! ## Symmetry of interior loops -/

/-- The energy of a stack, bulge or internal loop does not depend on the pair from which it is read. -/
theorem interior_rotate {f : Nat → Base} {i j k l i' j' k' l' : Nat} (h1 : i < k) (h2 : l < j) (h3 : l' < j') (h4 : i' < k') (ea : k - i = k' - i') (eb : j - l = j' - l')
    (fi : f i' = f i) (fj : f j' = f j) (fk : f k' = f k) (fl : f l' = f l) (fi1 : f (i' + 1) = f (i + 1)) (fj1 : f (j' - 1) = f (j - 1)) (fk1 : f (k' - 1) = f (k - 1))
    (fl1 : f (l' + 1) = f (l + 1)) (lij : legalGU (f i) (f j) = true) (lkl : legalGU (f k) (f l) = true) : interiorE f l' k' j' i' = interiorE f i j k l := by
  have llk : legalGU (f l) (f k) = true := by revert lkl; cases f k <;> cases f l <;> decide
  have hs := tables_symm (f i) (f j) (f l) (f k) lij llk
  have t : ∀ a b : Nat, ∀ x y x' y' : Base, (a = 1 ∧ b = 1 → x' = y ∧ y' = x) →
      interiorT b a (ptype (f l) (f k)) (ptype (f i) (f j)) x' y' x y = interiorT a b (ptype (f i) (f j)) (ptype (f l) (f k)) x y x' y' := by
    intro a b x y x' y' h11
    have hm : ∀ m a b, mixed m b a (ptype (f l) (f k)) (ptype (f i) (f j)) x' y' x y = mixed m a b (ptype (f i) (f j)) (ptype (f l) (f k)) x y x' y' := by
      intro m a b; unfold mixed; rw [Nat.add_comm b a, Nat.add_comm (b - a) (a - b)]; omega
    match a, b with
    | 0, 0 => exact hs.1.symm
    | 0, 1 => simp only [interiorT, hs.1]
    | 1, 0 => simp only [interiorT, hs.1]
    | 0, b + 2 => simp only [interiorT]; omega
    | a + 2, 0 => simp only [interiorT]; omega
    | 1, 1 => obtain ⟨rfl, rfl⟩ := h11 ⟨rfl, rfl⟩; exact (hs.2.1 _ _).symm
    | 1, 2 => rfl
    | 2, 1 => rfl
    | 1, b + 3 => exact hm _ _ _
    | a + 3, 1 => exact hm _ _ _
    | 2, 2 => exact (hs.2.2 _ _ _ _).symm
    | 2, 3 => exact hm _ _ _
    | 3, 2 => exact hm _ _ _
    | 2, b + 4 => exact hm _ _ _
    | a + 4, 2 => exact hm _ _ _
    | 3, 3 => exact hm _ _ _
    | 3, b + 4 => exact hm _ _ _
    | a + 4, 3 => exact hm _ _ _
    | a + 4, b + 4 => exact hm _ _ _
  unfold interiorE
  rw [show j' - (l' + 1) = j - (l + 1) by omega, show k' - (i' + 1) = k - (i + 1) by omega, fi, fj, fk, fl, fi1, fj1, fk1, fl1]
  refine t _ _ _ _ _ _ fun h => ?_
  rw [show l + 1 = j - 1 by omega, show k - 1 = i + 1 by omega]
  exact ⟨rfl, rfl⟩

/-! ## The energy of the swapped dimer -/

section
variable {w : List Base}
local notation "n" => w.length
local notation "f" => chain w
local notation "N" => nicked (chain w) w.length

theorem dots_append_dot (p : Nat) (r : SS) : (dots p).append (.dot r) = (dots (p + 1)).append r := by
  induction p with
  | zero => rfl
  | succ p ih => change SS.dot ((dots p).append (.dot r)) = _; rw [ih]; rfl

private theorem size_app (a b : SS) : (a.append b).size = a.size + b.size := SS.size_append a b

/-- Loops on a list of outermost pairs: unpaired sites in front. -/
theorem dloops_dots (p : Nat) (r : SS) : ∀ i, dloops f n i ((dots p).append r) = dloops f n (i + p) r := by
  induction p with
  | zero => intro i; rfl
  | succ p ih => intro i; change dloops f n (i + 1) ((dots p).append r) = _; rw [ih]; congr 1; omega

theorem dloops_append (a b : SS) : ∀ i, dloops f n i (a.append b) = dloops f n i a + dloops f n (i + a.size) b := by
  induction a with
  | nil => intro i; simp [SS.append, dloops, SS.size]
  | dot r ih => intro i; simp only [SS.append, dloops, ih, SS.size]; rw [show i + 1 + r.size = i + (r.size + 1) by omega]
  | arc x r _ ih =>
    intro i; simp only [SS.append, dloops, ih, SS.size]; rw [show i + x.size + 2 + r.size = i + (x.size + r.size + 2) by omega]; omega

theorem dloops_alldots (p : Nat) : ∀ i, dloops f n i (dots p) = 0 := by
  induction p with
  | zero => intro i; rfl
  | succ p ih => intro i; exact ih (i + 1)

theorem mlLoop_append (L : Loops) (a b : SS) : ∀ i, L.mlLoop i (a.append b) = L.mlLoop i a + L.mlLoop (i + a.size) b := by
  induction a with
  | nil => intro i; simp [SS.append, Loops.mlLoop, SS.size]
  | dot r ih => intro i; simp only [SS.append, Loops.mlLoop, ih, SS.size]; rw [show i + 1 + r.size = i + (r.size + 1) by omega]; omega
  | arc x r _ ih =>
    intro i; simp only [SS.append, Loops.mlLoop, ih, SS.size]; rw [show i + x.size + 2 + r.size = i + (x.size + r.size + 2) by omega]; omega

theorem mlLoop_dots (L : Loops) (p : Nat) : ∀ i, L.mlLoop i (dots p) = L.mlUnp * p := by
  induction p with
  | zero => intro i; simp [dots, Loops.mlLoop]
  | succ p ih => intro i; simp only [dots, Loops.mlLoop, ih]; push_cast; ring

theorem extLoop_append (L : Loops) (a b : SS) : ∀ i, L.extLoop i (a.append b) = L.extLoop i a + L.extLoop (i + a.size) b := by
  induction a with
  | nil => intro i; simp [SS.append, Loops.extLoop, SS.size]
  | dot r ih => intro i; simp only [SS.append, Loops.extLoop, ih, SS.size]; rw [show i + 1 + r.size = i + (r.size + 1) by omega]
  | arc x r _ ih =>
    intro i; simp only [SS.append, Loops.extLoop, ih, SS.size]; rw [show i + x.size + 2 + r.size = i + (x.size + r.size + 2) by omega]; omega

theorem extLoop_dots (L : Loops) (p : Nat) : ∀ i, L.extLoop i (dots p) = 0 := by
  induction p with
  | zero => intro i; rfl
  | succ p ih => intro i; exact ih (i + 1)

theorem size_core : ∀ (g : List (Nat × Nat)) (M : SS) {b a i j : Nat}, coreOK f b a i j g → a = b + M.size + 1 → (core g M).size + i + 1 = j
  | [], M, b, a, i, j, h, ha => by obtain ⟨rfl, rfl⟩ := h; simp only [core]; omega
  | g :: gs, M, b, a, i, j, h, ha => by
    obtain ⟨h1, h2, _, h3⟩ := h
    have := size_core gs M h3 ha
    simp only [core, size_app, size_dots, SS.size]; omega

/-- A single pair between the strands inside a pair between the strands: an interior loop. -/
theorem arcD_single {i p q : Nat} {Y : SS} (hk : i + 1 + p < n) (hl : n ≤ i + 1 + p + Y.size + 1) :
    arcD f n i ((dots p).append (.arc Y (dots q))) =
      interiorE f i (i + 1 + p + Y.size + 1 + q + 1) (i + 1 + p) (i + 1 + p + Y.size + 1) + arcD f n (i + 1 + p) Y := by
  have ht : ((dots p).append (.arc Y (dots q))).tops (i + 1) = [(i + 1 + p, Y)] := by rw [tops_append]; simp [SS.tops]
  have hs : ((dots p).append (.arc Y (dots q))).size = p + (Y.size + q + 2) := by simp only [size_app, size_dots, SS.size]
  have ho : openLoop n i ((dots p).append (.arc Y (dots q))) = false := by
    unfold openLoop; rw [ht]; simp only [List.all_cons, List.all_nil, Bool.and_true]
    rw [spans_iff.2 ⟨hk, hl⟩]; simp
  have hl' : dloops f n (i + 1) ((dots p).append (.arc Y (dots q))) = arcD f n (i + 1 + p) Y := by
    rw [dloops_of_tops, ht]; simp
  conv_lhs => unfold arcD
  rw [hl']
  unfold dloop
  rw [ho, ite_eq_right (by simp)]
  unfold Loops.loop
  rw [ht, hs, show i + (p + (Y.size + q + 2)) + 1 = i + 1 + p + Y.size + 1 + q + 1 by omega]
  rfl

/-- The chain between the two copies of a hairpin loop. -/
theorem arcD_core : ∀ (g : List (Nat × Nat)) (M : SS) {b a i : Nat}, b < n → n ≤ a → a = b + M.size + 1 → ∀ j, coreOK f b a i j g →
    arcD f n i (core g M) = coreE f i j g + arcD f n b M
  | [], M, b, a, i, _, _, _, j, h => by obtain ⟨rfl, rfl⟩ := h; simp [core, coreE]
  | g :: gs, M, b, a, i, hb, ha, hM, j, h => by
    obtain ⟨h1, h2, _, h3⟩ := h
    have hs := size_core gs M h3 hM
    have key : a ≤ j - 1 - g.2 := by omega
    have ih := arcD_core gs M hb ha hM _ h3
    simp only [core, coreE]
    rw [arcD_single (by omega) (by omega), ih, show i + 1 + g.1 + (core gs M).size + 1 = j - 1 - g.2 by omega, show j - 1 - g.2 + g.2 + 1 = j by omega]
    omega

theorem ok_core : ∀ (g : List (Nat × Nat)) (M : SS) {b a i j : Nat}, b < n → n ≤ a → a = b + M.size + 1 → coreOK f b a i j g → (N).ok (b + 1) M = true →
    (N).ok (i + 1) (core g M) = true
  | [], M, b, a, i, j, _, _, _, h, hok => by obtain ⟨rfl, rfl⟩ := h; exact hok
  | g :: gs, M, b, a, i, j, hb, ha, hM, h, hok => by
    obtain ⟨h1, h2, hl, h3⟩ := h
    have hs := size_core gs M h3 hM
    have ih := ok_core gs M hb ha hM h3 hok
    simp only [core]
    rw [Loops.ok_append, Loops.ok_dots, size_dots, Bool.true_and]
    simp only [Loops.ok, Bool.and_eq_true]
    refine ⟨⟨?_, ih⟩, Loops.ok_dots _ _ _⟩
    rw [show i + 1 + g.1 + (core gs M).size + 1 = j - 1 - g.2 by omega]
    simp only [nicked, Bool.and_eq_true, Bool.or_eq_true]
    exact ⟨Or.inr (spans_iff.2 ⟨by omega, by omega⟩), hl⟩

/-- A choice of chains is good for `w` if at the tip of the way it joins the two copies of the closing pair of the hairpin loop by legal pairs. -/
def GoodAt (w : List Base) (g : Nat → SS → List (Nat × Nat)) (t : Nat × Nat) : Prop :=
  coreOK (chain w) (t.1 + t.2 + 1) (w.length + t.1) t.1 (w.length + (t.1 + t.2 + 1)) (g t.1 (dots t.2))

/-- Energy that the swap gains or loses at the tip, without the initiation. -/
def tipE (w : List Base) (g : Nat → SS → List (Nat × Nat)) (t : Nat × Nat) : Int :=
  coreE (chain w) t.1 (w.length + (t.1 + t.2 + 1)) (g t.1 (dots t.2)) - 2 * hairpinE (site w) t.1 (t.1 + t.2 + 1)

private theorem legal_symm {x y : Base} (h : legalGU x y = true) : legalGU y x = true := by revert h; cases x <;> cases y <;> decide

private theorem full_legal {i j : Nat} (h : (full w).pair i j = true) : legalGU (site w i) (site w j) = true := by
  simp only [loopsOf, Bool.and_eq_true] at h; exact h.2

/-- **The swap keeps every loop twice**, except the hairpin loop at the tip. -/
theorem swapIn_spec (g : Nat → SS → List (Nat × Nat)) (z : SS) : ∀ (i p : Nat) (M : SS), i + p + z.size + 1 < n → M.size + (i + p + z.size + 1) + 1 = n + i →
    (full w).pair i (i + p + z.size + 1) = true → (full w).ok (i + 1 + p) z = true → (N).ok (i + p + z.size + 2) M = true → GoodAt w g (tip i p z) →
    (swapIn g i p z M).size = 2 * (p + z.size) + M.size + 2 ∧ (N).ok (i + 1) (swapIn g i p z M) = true ∧
    arcD f n i (swapIn g i p z M) = 2 * (full w).arcE i ((dots p).append z) + tipE w g (tip i p z) + arcD f n (i + p + z.size + 1) M := by
  induction z with
  | nil =>
    intro i p M hj hM hp _ hokM hg
    simp only [SS.size, Nat.add_zero] at hj hM hp hokM ⊢
    simp only [tip] at hg
    have hg' : coreOK f (i + p + 1) (n + i) i (n + (i + p + 1)) (g i (dots p)) := hg
    have ha : n + i = i + p + 1 + M.size + 1 := by omega
    simp only [swapIn, tip]
    refine ⟨?_, ok_core _ M hj (by omega) ha hg' hokM, ?_⟩
    · have := size_core _ M hg' ha; omega
    · rw [arcD_core _ M hj (by omega) ha _ hg']
      have h1 : (full w).arcE i ((dots p).append .nil) = hairpinE (site w) i (i + p + 1) := by
        rw [SS.append_nil, Loops.arcE_hairpin _ (by simp), size_dots]; rfl
      rw [h1]; unfold tipE; simp only; omega
  | dot r ih =>
    intro i p M hj hM hp hok hokM hg
    simp only [SS.size] at hj hM hp hokM ⊢
    have := ih i (p + 1) M (by omega) (by omega) (by rw [show i + (p + 1) + r.size + 1 = i + p + (r.size + 1) + 1 by omega]; exact hp)
      (by simpa [Loops.ok, show i + 1 + (p + 1) = i + 1 + p + 1 by omega] using hok) (by rw [show i + (p + 1) + r.size + 2 = i + p + (r.size + 1) + 2 by omega]; exact hokM) hg
    simp only [swapIn, tip]
    rw [dots_append_dot, show i + p + (r.size + 1) + 1 = i + (p + 1) + r.size + 1 by omega, show p + (r.size + 1) = p + 1 + r.size by omega]
    exact this
  | arc y r ihy _ =>
    intro i p M hj hM hp hok hokM hg
    simp only [SS.size] at hj hM hp hokM ⊢
    simp only [Loops.ok, Bool.and_eq_true] at hok
    -- the sites of the loop: `(i, j)` outside, `(k, l)` inside
    obtain ⟨k, hk⟩ : ∃ k, k = i + 1 + p := ⟨_, rfl⟩
    obtain ⟨l, hl⟩ : ∃ l, l = k + y.size + 1 := ⟨_, rfl⟩
    obtain ⟨j, hjj⟩ : ∃ j, j = l + r.size + 1 := ⟨_, rfl⟩
    rw [← hk] at hok
    rw [← hl, show k + y.size + 2 = l + 1 by omega] at hok
    rw [show i + p + (y.size + r.size + 2) + 1 = j by omega] at hj hM hp ⊢
    rw [show i + p + (y.size + r.size + 2) + 2 = j + 1 by omega] at hokM
    obtain ⟨⟨hpk, hoky⟩, hokr⟩ := hok
    have hcl := copy_left w
    have hcr := copy_right w
    -- letters
    have fL : ∀ s, s < n → f s = site w s := fun s hs => chain_left hs
    have fR : ∀ s, f (n + s) = site w s := chain_right w
    have lij := full_legal hp
    have lkl := full_legal hpk
    -- the middle structure of the next level
    obtain ⟨M', hM'⟩ : ∃ M', M' = r.append (.arc M (dots p)) := ⟨_, rfl⟩
    have sM' : M'.size = r.size + (M.size + p + 2) := by rw [hM', size_app]; simp only [SS.size, size_dots]
    have hji : j + M.size + 1 = n + i := by omega
    have hokM' : (N).ok (l + 1) M' = true := by
      rw [hM', Loops.ok_append, Bool.and_eq_true]
      have h1 := hcl.ok_eq r (l + 1) (by omega)
      rw [Nat.zero_add] at h1
      refine ⟨by rw [h1]; exact hokr, ?_⟩
      rw [show l + 1 + r.size = j by omega]
      simp only [Loops.ok, Bool.and_eq_true]
      refine ⟨⟨?_, hokM⟩, Loops.ok_dots _ _ _⟩
      rw [hji]
      simp only [nicked, Bool.and_eq_true, Bool.or_eq_true]
      exact ⟨Or.inr (spans_iff.2 ⟨by omega, by omega⟩), by rw [fL j hj, fR i]; exact legal_symm lij⟩
    obtain ⟨s1, s2, s3⟩ := ihy k 0 M' (by omega) (by omega) (by rw [show k + 0 + y.size + 1 = l by omega]; exact hpk) (by rw [Nat.add_zero]; exact hoky)
      (by rw [show k + 0 + y.size + 2 = l + 1 by omega]; exact hokM') (by simpa only [tip, hk] using hg)
    simp only [swapIn, tip]
    rw [← hk, ← hM']
    obtain ⟨Y, hY⟩ : ∃ Y, Y = swapIn g k 0 y M' := ⟨_, rfl⟩
    rw [← hY] at s1 s2 s3 ⊢
    rw [show k + 0 + y.size + 1 = l by omega] at s3
    have sY : k + Y.size + 1 = n + l := by omega
    have sG : ((dots p).append (.arc Y r)).size = 2 * (p + (y.size + r.size + 2)) + M.size + 2 := by rw [size_app, size_dots]; simp only [SS.size]; omega
    refine ⟨sG, ?_, ?_⟩
    · rw [Loops.ok_append, Loops.ok_dots, size_dots, ← hk, Bool.true_and]
      simp only [Loops.ok, Bool.and_eq_true]
      rw [sY, show k + Y.size + 2 = n + (l + 1) by omega, hcr.ok_eq r (l + 1) (by omega)]
      refine ⟨⟨?_, s2⟩, hokr⟩
      simp only [nicked, Bool.and_eq_true, Bool.or_eq_true]
      exact ⟨Or.inr (spans_iff.2 ⟨by omega, by omega⟩), by rw [fL k (by omega), fR l]; exact lkl⟩
    · -- energies
      obtain ⟨x, hx⟩ : ∃ x, x = (dots p).append (.arc y r) := ⟨_, rfl⟩
      have sx : i + x.size + 1 = j := by rw [hx, size_app, size_dots]; simp only [SS.size]; omega
      have tx : x.tops (i + 1) = (k, y) :: r.tops (l + 1) := by
        rw [hx, tops_append, tops_dots, List.nil_append, size_dots, ← hk]; simp only [SS.tops]; rw [show k + y.size + 2 = l + 1 by omega]
      have tG : ((dots p).append (.arc Y r)).tops (i + 1) = (k, Y) :: r.tops (n + (l + 1)) := by
        rw [tops_append, tops_dots, List.nil_append, size_dots, ← hk]; simp only [SS.tops]; rw [show k + Y.size + 2 = n + (l + 1) by omega]
      have tM : M'.tops (l + 1) = r.tops (l + 1) ++ [(j, M)] := by
        rw [hM', tops_append, show l + 1 + r.size = j by omega]; simp [SS.tops]
      have jG : i + ((dots p).append (.arc Y r)).size + 1 = n + j := by omega
      have jM : l + M'.size + 1 = n + k := by omega
      -- the two copies of the loop are not the loop with the nick
      have oG : openLoop n i ((dots p).append (.arc Y r)) = false := by
        unfold openLoop; rw [tG]; simp only [List.all_cons]; rw [sY, (spans_iff (i := k) (j := w.length + l)).2 ⟨by omega, by omega⟩]; simp
      have oM : openLoop n l M' = false := by
        unfold openLoop; rw [tM]; simp only [List.all_append, List.all_cons, List.all_nil]; rw [hji, (spans_iff (i := j) (j := w.length + i)).2 ⟨by omega, by omega⟩]; simp
      have cB1 : (N).mlBranch k (n + l) = (full w).mlBranch k l := by
        simp only [nicked, loopsOf]; rw [fL k (by omega), fR l, fL (k - 1) (by omega), show n + l + 1 = n + (l + 1) by omega, fR]
      have cC1 : (N).mlClose i (n + j) = (full w).mlClose i j := by
        simp only [nicked, loopsOf]; rw [fL i (by omega), fR j, fL (i + 1) (by omega), show n + j - 1 = n + (j - 1) by omega, fR]
      have cBC : (N).mlClose l (n + k) + (N).mlBranch j (n + i) = (full w).mlClose i j + (full w).mlBranch k l := by
        simp only [nicked, loopsOf]
        rw [fL l (by omega), fR k, fL (l + 1) (by omega), show n + k - 1 = n + (k - 1) by omega, fR, fL j hj, fR i, fL (j - 1) (by omega), show n + i + 1 = n + (i + 1) by omega, fR]
        omega
      have mr1 : (N).mlLoop (n + (l + 1)) r = (full w).mlLoop (l + 1) r := hcr.mlLoop_eq r (l + 1) (by omega) (by omega)
      have mr2 : (N).mlLoop (l + 1) r = (full w).mlLoop (l + 1) r := by have := hcl.mlLoop_eq r (l + 1) (by omega) (by omega); rwa [Nat.zero_add] at this
      have mu : (N).mlUnp = (full w).mlUnp := rfl
      -- first copy
      have e1 : dloop f n i ((dots p).append (.arc Y r)) = (full w).loop i x := by
        unfold dloop
        rw [oG, ite_eq_right (by simp)]
        unfold Loops.loop
        rw [tG, tx, tops_shift, jG, sx]
        cases hr : r.tops (l + 1) with
        | nil =>
          simp only [List.map_nil]
          rw [sY, ← hl]
          change interiorE f i (n + j) k (n + l) = interiorE (site w) i j k l
          unfold interiorE
          rw [fL i (by omega), fR j, fL k (by omega), fR l, fL (i + 1) (by omega), show n + j - 1 = n + (j - 1) by omega, fR, show n + l + 1 = n + (l + 1) by omega, fR, fL (k - 1) (by omega),
            show n + j - (n + (l + 1)) = j - (l + 1) by omega]
        | cons a t =>
          simp only [List.map_cons]
          rw [cC1, hx, mlLoop_append, mlLoop_append, mlLoop_dots, mlLoop_dots, size_dots, ← hk]
          simp only [Loops.mlLoop]
          rw [sY, ← hl, cB1, show k + Y.size + 2 = n + (l + 1) by omega, show k + y.size + 2 = l + 1 by omega, mr1, mu]
      -- second copy, read from the other side
      have e2 : dloop f n l M' = (full w).loop i x := by
        unfold dloop
        rw [oM, ite_eq_right (by simp)]
        unfold Loops.loop
        rw [tM, tx, jM, sx]
        cases hr : r.tops (l + 1) with
        | nil =>
          simp only [List.nil_append]
          rw [hji, ← hl]
          have h1 : interiorE f l (n + k) j (n + i) = interiorE f i j k l :=
            interior_rotate (by omega) (by omega) (by omega) (by omega) (by omega) (by omega) (by rw [fR, fL i (by omega)]) rfl (by rw [fR, fL k (by omega)]) rfl
              (by rw [show n + i + 1 = n + (i + 1) by omega, fR, fL (i + 1) (by omega)]) rfl (by rw [show n + k - 1 = n + (k - 1) by omega, fR, fL (k - 1) (by omega)]) rfl
              (by rw [fL i (by omega), fL j hj]; exact lij) (by rw [fL k (by omega), fL l (by omega)]; exact lkl)
          have h2 := hcl.interior i j k l (by omega) (by omega) (by omega) hj
          simp only [Nat.zero_add] at h2
          exact h1.trans h2
        | cons a t =>
          have hne : ∃ b t', t ++ [(j, M)] = b :: t' := by cases t with
            | nil => exact ⟨_, _, rfl⟩
            | cons b t' => exact ⟨b, _, rfl⟩
          obtain ⟨b, t', hb⟩ := hne
          rw [List.cons_append, hb]
          simp only
          rw [hM', hx, mlLoop_append, mlLoop_append, mlLoop_dots, size_dots, ← hk, show l + 1 + r.size = j by omega]
          simp only [Loops.mlLoop]
          rw [hji, mlLoop_dots, ← hl, show k + y.size + 2 = l + 1 by omega, mr2, mu]
          omega
      have d1 : dloops f n (i + 1) ((dots p).append (.arc Y r)) = arcD f n k Y + (full w).loops (l + 1) r := by
        rw [dloops_dots, ← hk]
        simp only [dloops]
        rw [show k + Y.size + 2 = n + (l + 1) by omega, dloops_intra r (n + (l + 1)) (by omega), hcr.loops_eq r (l + 1) (by omega)]; unfold arcD; omega
      have d2 : dloops f n (l + 1) M' = (full w).loops (l + 1) r + arcD f n j M := by
        have h1 := hcl.loops_eq r (l + 1) (by omega)
        rw [Nat.zero_add] at h1
        rw [hM', dloops_append, dloops_intra r (l + 1) (by omega), h1, show l + 1 + r.size = j by omega]
        simp only [dloops]
        rw [dloops_alldots]; unfold arcD; omega
      have d3 : (full w).arcE i x = (full w).loop i x + (full w).arcE k y + (full w).loops (l + 1) r := by
        have h1 : (full w).loops (i + 1) x = (full w).arcE k y + (full w).loops (l + 1) r := by
          rw [Loops.loops_of_tops, tx, List.map_cons, List.sum_cons, ← Loops.loops_of_tops]
        conv_lhs => unfold Loops.arcE
        rw [h1]; omega
      have e3 : arcD f n l M' = (full w).loop i x + (full w).loops (l + 1) r + arcD f n j M := by
        conv_lhs => unfold arcD
        rw [e2, d2]; omega
      have e4 : (full w).arcE k ((dots 0).append y) = (full w).arcE k y := rfl
      rw [← hx, d3]
      conv_lhs => unfold arcD
      rw [e1, d1, s3, e3, e4]
      omega

/-- **Energy of the swapped dimer**: every loop of the target occurs twice, except the hairpin loop at the end of the way. -/
theorem swap_energy (g : Nat → SS → List (Nat × Nat)) (z : SS) : ∀ a, a + z.size = n → (full w).ok a z = true → z.tops a ≠ [] → GoodAt w g (tipTop a z) →
    Intermolecular w (swapTop g a z) ∧ dimerEnergy w (swapTop g a z) = 2 * energy w ((dots a).append z) + duplexInit + tipE w g (tipTop a z) := by
  induction z with
  | nil => intro a _ _ h; simp [SS.tops] at h
  | dot r ih =>
    intro a hs hok ht hg
    simp only [SS.size] at hs
    rw [dots_append_dot]
    exact ih (a + 1) (by omega) (by simpa [Loops.ok] using hok) ht hg
  | arc x B _ _ =>
    intro a hs hok _ hg
    simp only [SS.size] at hs
    simp only [Loops.ok, Bool.and_eq_true] at hok
    obtain ⟨⟨hp, hokx⟩, hokB⟩ := hok
    obtain ⟨j, hj⟩ : ∃ j, j = a + x.size + 1 := ⟨_, rfl⟩
    rw [← hj] at hp
    rw [show a + x.size + 2 = j + 1 by omega] at hokB
    have hcl := copy_left w
    have hcr := copy_right w
    have fL : ∀ s, s < n → f s = site w s := fun s hs => chain_left hs
    have fR : ∀ s, f (n + s) = site w s := chain_right w
    obtain ⟨M, hM⟩ : ∃ M, M = B.append (dots a) := ⟨_, rfl⟩
    have sM : M.size = B.size + a := by rw [hM, size_app, size_dots]
    have hokM : (N).ok (j + 1) M = true := by
      rw [hM, Loops.ok_append, Loops.ok_dots, Bool.and_true]
      have := hcl.ok_eq B (j + 1) (by omega)
      rw [Nat.zero_add] at this
      rw [this]; exact hokB
    obtain ⟨s1, s2, s3⟩ := swapIn_spec g x a 0 M (by omega) (by omega) (by rw [show a + 0 + x.size + 1 = j by omega]; exact hp) (by rw [Nat.add_zero]; exact hokx)
      (by rw [show a + 0 + x.size + 2 = j + 1 by omega]; exact hokM) hg
    simp only [swapTop, tipTop]
    rw [← hM]
    obtain ⟨G, hG⟩ : ∃ G, G = swapIn g a 0 x M := ⟨_, rfl⟩
    rw [← hG] at s1 s2 s3 ⊢
    rw [show a + 0 + x.size + 1 = j by omega] at s3
    have sG : a + G.size + 1 = n + j := by omega
    have hsp : spans n a (n + j) = true := spans_iff.2 ⟨by omega, by omega⟩
    have hin : inter n ((dots a).append (.arc G B)) = true := by
      unfold inter
      rw [List.any_eq_true]
      refine ⟨(a, n + j), ?_, hsp⟩
      have : ∀ (p i : Nat) (S : SS), ((dots p).append S).arcs i = S.arcs (i + p) := by
        intro p
        induction p with
        | zero => intro i S; rfl
        | succ p ih => intro i S; change ((dots p).append S).arcs (i + 1) = _; rw [ih]; congr 1; omega
      rw [this, Nat.zero_add]
      simp only [SS.arcs, List.mem_cons]
      exact Or.inl (by rw [sG])
    refine ⟨⟨⟨?_, ?_⟩, hin⟩, ?_⟩
    · rw [size_app, size_dots]; simp only [SS.size]; omega
    · rw [Loops.ok_append, Loops.ok_dots, size_dots, Nat.zero_add, Bool.true_and]
      simp only [Loops.ok, Bool.and_eq_true]
      rw [sG, show a + G.size + 2 = n + (j + 1) by omega, hcr.ok_eq B (j + 1) (by omega)]
      refine ⟨⟨?_, s2⟩, hokB⟩
      simp only [nicked, Bool.and_eq_true, Bool.or_eq_true]
      exact ⟨Or.inr hsp, by rw [fL a (by omega), fR j]; exact full_legal hp⟩
    · -- both ends of the chain are helix ends in exterior loops, with the same neighbours as in the single strand
      have beqF : ∀ {u v : Nat}, u ≠ v → Nat.beq u v = false := fun {u v} h => by rw [Bool.eq_false_iff]; intro h'; exact h (Nat.eq_of_beq_eq_true h')
      have bj : (!Nat.beq (j + 1) n) = decide (j + 1 < n) := by
        by_cases h : j + 1 = n
        · rw [h, Nat.beq_refl]; simp
        · rw [beqF h]; simp; omega
      have ba : (!Nat.beq a 0) = decide (0 < a) := by
        by_cases h : a = 0
        · rw [h]; simp
        · rw [beqF h]; simp; omega
      have aux : ∀ (t : Nat) (c1 c2 d1 d2 : Base), (0 < a → c1 = c2) → (j + 1 < n → d1 = d2) →
          extV (decide (0 < a)) (decide (j + 1 < n)) t c1 d1 = extV (decide (0 < a)) (decide (j + 1 < n)) t c2 d2 := by
        intro t c1 c2 d1 d2 h1 h2
        unfold extV
        by_cases ha : 0 < a <;> by_cases hb : j + 1 < n <;> simp only [ha, hb, decide_true, decide_false, ite_true, ite_false, Bool.false_eq_true]
        · rw [h1 ha, h2 hb]
        · rw [h1 ha]
        · rw [h2 hb]
      have e0 : (full w).ext a j = extV (decide (0 < a)) (decide (j + 1 < n)) (ptype (site w a) (site w j)) (site w (a - 1)) (site w (j + 1)) := extE_eq _ _ _ _
      have e1 : endOut f n a (n + j) = (full w).ext a j := by
        unfold endOut
        rw [e0, beqF (u := a) (v := n) (by omega), beqF (u := n + j + 1) (v := n) (by omega), Bool.or_false, Bool.false_or, ba, fL a (by omega), fR j]
        have : (!Nat.beq (n + j + 1) (2 * n)) = decide (j + 1 < n) := by
          rw [← bj]
          by_cases h : j + 1 = n
          · rw [h, Nat.beq_refl, show n + j + 1 = 2 * n by omega, Nat.beq_refl]
          · rw [beqF h, beqF (by omega)]
        rw [this]
        exact aux _ _ _ _ _ (fun _ => fL _ (by omega)) fun _ => by rw [show n + j + 1 = n + (j + 1) by omega, fR]
      have e2 : endIn f n j (n + a) = (full w).ext a j := by
        unfold endIn
        rw [e0, fL j (by omega), fR a]
        have : (!Nat.beq (n + a) n) = decide (0 < a) := by
          rw [← ba]
          by_cases h : a = 0
          · rw [h, Nat.add_zero, Nat.beq_refl, Nat.beq_refl]
          · rw [beqF h, beqF (by omega)]
        rw [this, bj]
        exact aux _ _ _ _ _ (fun h => by rw [show n + a - 1 = n + (a - 1) by omega, fR]) fun h => fL _ h
      have b1 : (N).extLoop (n + (j + 1)) B = (full w).extLoop (j + 1) B := hcr.extLoop_eq B (j + 1) (by omega)
      have b2 : (N).extLoop (j + 1) B = (full w).extLoop (j + 1) B := by have := hcl.extLoop_eq B (j + 1) (by omega); rwa [Nat.zero_add] at this
      have b3 : dloops f n (n + (j + 1)) B = (full w).loops (j + 1) B := by rw [dloops_intra B _ (by omega), hcr.loops_eq B (j + 1) (by omega)]
      have b4 : dloops f n (j + 1) B = (full w).loops (j + 1) B := by
        have := hcl.loops_eq B (j + 1) (by omega); rw [Nat.zero_add] at this; rw [dloops_intra B _ (by omega), this]
      have hjM : j + M.size + 1 = n + a := by omega
      have oM : openLoop n j M = true := by
        unfold openLoop
        rw [hjM, spans_iff.2 ⟨by omega, by omega⟩, Bool.true_and, List.all_eq_true]
        intro q hq
        rw [hM, tops_append, tops_dots, List.append_nil] at hq
        have := B.tops_range _ q.1 q.2 hq
        rw [spans_false (by omega)]; rfl
      have c1 : arcD f n j M = (full w).ext a j + (full w).extLoop (j + 1) B + (full w).loops (j + 1) B := by
        unfold arcD dloop
        rw [ite_eq_left oM, hjM, e2, hM, extLoop_append, extLoop_dots, dloops_append, dloops_alldots, b2, b4]; omega
      have c2 : energy w ((dots a).append (.arc x B)) = (full w).ext a j + (full w).extLoop (j + 1) B + (full w).arcE a x + (full w).loops (j + 1) B := by
        have hd : ∀ (L : Loops) (p : Nat) (S : SS) (i : Nat), L.loops i ((dots p).append S) = L.loops (i + p) S := by
          intro L p S
          induction p with
          | zero => intro i; rfl
          | succ p ih => intro i; change L.loops (i + 1) ((dots p).append S) = _; rw [ih]; congr 1; omega
        change (full w).extLoop 0 _ + (full w).loops 0 _ = _
        rw [extLoop_append, extLoop_dots, size_dots, hd, Nat.zero_add]
        simp only [Loops.extLoop, Loops.loops, Loops.arcE]
        rw [← hj, show a + x.size + 2 = j + 1 by omega]; omega
      have c3 : (full w).arcE a ((dots 0).append x) = (full w).arcE a x := rfl
      unfold dimerEnergy
      rw [ite_eq_left hin, extLoop_append, extLoop_dots, size_dots, dloops_dots, Nat.zero_add]
      simp only [Loops.extLoop, dloops]
      rw [sG, show a + G.size + 2 = n + (j + 1) by omega, b1, b3, c2]
      change duplexInit + (0 + (endOut f n a (n + j) + (full w).extLoop (j + 1) B)) + (arcD f n a G + (full w).loops (j + 1) B) = _
      rw [e1, s3, c1, c3]; omega
end

end Frontiers
