/-
Explicit families for the ceiling, and the complementary families with constant occupancy.

Families with unbounded helices or unbounded branching (all bounds hold for every word):
* `stem_ceiling`: a stem with `p` pairs and arbitrary stacks, bulges and internal loops has `P ≤ (1 + δ)^(-⌊p/2⌋)`;
* `tree_ceiling`: complete binary trees of multiloops with helices of `h ≥ 2` pairs, depth `d`: `P ≤ (1 + δ)^(-2^d)`;
* `comb_ceiling`: combs of `d` three-way junctions whose teeth have `h ≥ 2` pairs: `P ≤ (1 + δ)^(-d)`;
* `star_ceiling`: a multiloop with `k` hairpins of `h ≥ 2` pairs: `P ≤ (1 + δ)^(-k)`; `star1_ceiling`: isolated pairs, `(1 + δ)^(-(k-2))`.
Families with constant occupancy:
* `open_chain_one`: the open chain of `A^n` has probability 1 for every `n`, so there is no largest length for high occupancy;
* the number of pairs is the quantity that high occupancy bounds (`pairs_le_of_prob`).
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Ceiling
import Mathlib.Analysis.Complex.ExponentialBounds
namespace Tier1
open Turner (Base SS site legalGU)
open FullTurner Filter Topology

/-- The structure with one branch in the exterior loop, `a` sites before and `b` sites after it. -/
def single (a : Nat) (v : D .V) (b : Nat) : SS := (dots a).append (.arc v.toSS (dots b))

theorem openings_eq (t : D .W) : openings t.toSS = t.opens := by
  unfold openings
  rw [show D.parseW t.toSS = t from derivW.left_inv t]

theorem pairs_eq (t : D .W) : t.toSS.pairs = t.npairs := (D.npairs_eq t).symm

/-- Unpaired sites after a prefix. -/
def tail (t : D .W) : Nat → D .W
  | 0 => t
  | n + 1 => .unp (tail t n)

theorem tail_spec (t : D .W) : ∀ n, (tail t n).toSS = t.toSS.append (dots n) ∧ (tail t n).opens = t.opens ∧
    (tail t n).npairs = t.npairs
  | 0 => by simp [tail, dots, append_nil]
  | n + 1 => by
    obtain ⟨h1, h2, h3⟩ := tail_spec t n
    refine ⟨?_, h2, h3⟩
    rw [tail, D.toSS, h1, append_assoc, show SS.dot .nil = dots 1 from rfl, dots_append]

theorem single_spec (a : Nat) (v : D .V) (b : Nat) : openings (single a v b) = v.opens ∧ (single a v b).pairs = v.npairs + 1 := by
  have e : single a v b = (tail (.branch (tail .eps a) v) b).toSS := by
    rw [(tail_spec _ b).1, D.toSS, (tail_spec _ a).1]
    show (dots a).append (.arc v.toSS (dots b)) = _
    rw [append_assoc]; rfl
  rw [e, openings_eq, pairs_eq, (tail_spec _ b).2.1, (tail_spec _ b).2.2]
  simp only [D.opens, D.npairs, (tail_spec _ a).2.1, (tail_spec _ a).2.2, Nat.zero_add, and_self]

/-! ## Stems -/

/-- The content of the outermost pair of a stem: from outside to inside the interior loops with `a` and `b` unpaired sites, and a
hairpin loop with `m` sites. -/
def stemV (m : Nat) : List (Nat × Nat) → D .V
  | [] => .hairpin m
  | (a, b) :: l => .interior a (stemV m l) b

theorem stemV_npairs (m : Nat) : ∀ l, (stemV m l).npairs = l.length
  | [] => rfl
  | (a, b) :: l => by simp [stemV, D.npairs, stemV_npairs m l]

theorem stemV_opens (m : Nat) : ∀ l, (stemV m l).opens = (l.length + 1) / 2 ∧ (stemV m l).free = decide (l.length % 2 = 0)
  | [] => ⟨rfl, by simp [stemV]⟩
  | (a, b) :: l => by
    obtain ⟨h1, h2⟩ := stemV_opens m l
    simp only [stemV, D.opens, D.free_interior, h1, h2, List.length_cons]
    constructor
    · by_cases h : l.length % 2 = 0
      · simp [h]; omega
      · simp [h]; omega
    · by_cases h : l.length % 2 = 0
      · simp [h]; omega
      · simp [h]; omega

/-- **Stems of any kind.**  A stem with `p` pairs, separated by arbitrary stacks, bulges and internal loops, has probability at
most `(1 + δ)^(-⌊p/2⌋)` for every word, whatever stands before and after it. -/
theorem stem_ceiling (c d m : Nat) (l : List (Nat × Nat)) (w : List Base) (hT : Compat w (single c (stemV m l) d)) :
    P (single c (stemV m l) d) w ≤ 1 / (1 + δ) ^ ((l.length + 1) / 2) := by
  have h := prob_le_opens true w hT
  rwa [(single_spec c (stemV m l) d).1, (stemV_opens m l).1] at h

/-- A long stem with high occupancy has a bounded number of pairs: `P ≥ 1/2` implies at most 173,400 pairs, `P ≥ 9/10` at most 26,400. -/
theorem stem_pairs_half (c d m : Nat) (l : List (Nat × Nat)) (w : List Base) (hT : Compat w (single c (stemV m l) d))
    (h : 1 / 2 ≤ P (single c (stemV m l) d) w) : (single c (stemV m l) d).pairs ≤ 173400 := by
  have h1 := openings_le_of_prob hT (by norm_num) h
  rw [(single_spec c (stemV m l) d).1, (stemV_opens m l).1] at h1
  rw [(single_spec c (stemV m l) d).2, stemV_npairs]
  have h2 : Real.log (1 / (1 / 2)) ≤ 0.6931471808 := by
    rw [one_div_one_div]; exact Real.log_two_lt_d9.le
  have h3 : (7.9999 / 1000000 : ℝ) ≤ Real.log (1 + δ) := log_delta
  have h4 : (((l.length + 1) / 2 : ℕ) : ℝ) * (7.9999 / 1000000) ≤ 0.6931471808 :=
    (mul_le_mul_of_nonneg_left h3 (Nat.cast_nonneg _)).trans (h1.trans h2)
  have h5 : (((l.length + 1) / 2 : ℕ) : ℝ) < 86645 := by linarith
  have h6 : (l.length + 1) / 2 < 86645 := by exact_mod_cast h5
  omega

/-! ## Branched families -/

/-- `h` stacked pairs on top of a pair with the content `v`; the result is the content of the outermost of `h + 1` pairs. -/
def onTop (v : D .V) : Nat → D .V
  | 0 => v
  | h + 1 => .interior 0 (onTop v h) 0

theorem onTop_npairs (v : D .V) : ∀ h, (onTop v h).npairs = v.npairs + h
  | 0 => rfl
  | h + 1 => by simp only [onTop, D.npairs, onTop_npairs v h]; omega

theorem onTop_opens (v : D .V) : ∀ h, v.opens ≤ (onTop v h).opens
  | 0 => le_rfl
  | h + 1 => by simp only [onTop, D.opens]; have := onTop_opens v h; omega

/-- A hairpin with `h + 2` pairs has at least one opening. -/
theorem hairpin_opens (m : Nat) : ∀ h, 1 ≤ (onTop (.hairpin m) (h + 1)).opens
  | 0 => by simp [onTop, D.opens]
  | h + 1 => (hairpin_opens m h).trans (by rw [onTop, D.opens]; exact Nat.le_add_right _ _)

/-- Complete binary tree of depth `d`: helices with `h + 2` pairs, hairpin loops with `m` sites, `u` unpaired sites at the sides of every
branch. -/
def treeV (h m u : Nat) : Nat → D .V
  | 0 => onTop (.hairpin m) (h + 1)
  | d + 1 => onTop (.multi (.first u (.stem (treeV h m u d) u)) (.stem (treeV h m u d) u)) (h + 1)

theorem treeV_spec (h m u : Nat) : ∀ d, (treeV h m u d).npairs + 1 = (h + 2) * (2 ^ (d + 1) - 1) ∧ 2 ^ d ≤ (treeV h m u d).opens
  | 0 => by
    refine ⟨?_, hairpin_opens m h⟩
    simp only [treeV, onTop_npairs, D.npairs]; omega
  | d + 1 => by
    obtain ⟨h1, h2⟩ := treeV_spec h m u d
    constructor
    · simp only [treeV, onTop_npairs, D.npairs]
      have e : 2 ^ (d + 1 + 1) - 1 = 2 * (2 ^ (d + 1) - 1) + 1 := by
        have := Nat.one_le_two_pow (n := d + 1); rw [Nat.pow_succ 2 (d + 1)]; omega
      rw [e, Nat.mul_add, Nat.mul_one, Nat.mul_left_comm, ← h1]; omega
    · refine le_trans ?_ (onTop_opens _ _)
      simp only [D.opens]; rw [Nat.pow_succ]; omega

/-- **Binary trees of hairpins and junctions**: bounded helices, unbounded branching. -/
theorem tree_ceiling (a b h m u d : Nat) (w : List Base) (hT : Compat w (single a (treeV h m u d) b)) :
    P (single a (treeV h m u d) b) w ≤ 1 / (1 + δ) ^ 2 ^ d := by
  have hδ := δ_pos
  refine (prob_le_opens true w hT).trans ?_
  rw [(single_spec a (treeV h m u d) b).1]
  exact one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ (by linarith) (treeV_spec h m u d).2)

/-- A comb: a spine of `d` junctions, each with a tooth of `h + 2` pairs. -/
def combV (h m u s : Nat) : Nat → D .V
  | 0 => onTop (.hairpin m) (h + 1)
  | d + 1 => onTop (.multi (.first u (.stem (onTop (.hairpin m) (h + 1)) u)) (.stem (combV h m u s d) u)) s

theorem combV_spec (h m u s : Nat) : ∀ d, d ≤ (combV h m u s d).opens ∧ d ≤ (combV h m u s d).npairs
  | 0 => ⟨Nat.zero_le _, Nat.zero_le _⟩
  | d + 1 => by
    obtain ⟨h1, h2⟩ := combV_spec h m u s d
    have h3 := hairpin_opens m h
    constructor
    · refine le_trans ?_ (onTop_opens _ _)
      simp only [D.opens]; omega
    · simp only [combV, onTop_npairs, D.npairs]; omega

/-- **Combs of junctions**, also with spine helices of a single pair (`s = 0`). -/
theorem comb_ceiling (a b h m u s d : Nat) (w : List Base) (hT : Compat w (single a (combV h m u s d) b)) :
    P (single a (combV h m u s d) b) w ≤ 1 / (1 + δ) ^ d := by
  have hδ := δ_pos
  refine (prob_le_opens true w hT).trans ?_
  rw [(single_spec a (combV h m u s d) b).1]
  exact one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ (by linarith) (combV_spec h m u s d).1)

/-- `k + 1` equal branches in a multiloop. -/
def branches (v : D .V) (u : Nat) : Nat → D .M
  | 0 => .first u (.stem v u)
  | k + 1 => .snoc (branches v u k) (.stem v u)

theorem branches_opens (v : D .V) (u : Nat) : ∀ k, (k + 1) * v.opens + (if D.iso (.stem v u) then k else 0) = (branches v u k).opens
  | 0 => by simp [branches, D.opens]
  | k + 1 => by
    rw [branches, D.opens, ← branches_opens v u k]
    simp only [D.opens]
    split
    · ring
    · ring

/-- A `(k + 3)`-way junction: one closing helix and `k + 2` hairpins with `h + 1` pairs. -/
def starV (h m u k : Nat) : D .V := .multi (branches (onTop (.hairpin m) h) u k) (.stem (onTop (.hairpin m) h) u)

/-- **Multiloops of high degree**, hairpins with at least two pairs. -/
theorem star_ceiling (a b h m u k : Nat) (w : List Base) (hT : Compat w (single a (starV (h + 1) m u k) b)) :
    P (single a (starV (h + 1) m u k) b) w ≤ 1 / (1 + δ) ^ (k + 2) := by
  have hδ := δ_pos
  refine (prob_le_opens true w hT).trans ?_
  rw [(single_spec a (starV (h + 1) m u k) b).1]
  refine one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ (by linarith) ?_)
  have h1 := hairpin_opens m h
  simp only [starV, D.opens, ← branches_opens]
  have h2 := Nat.mul_le_mul_left (k + 1) h1
  omega

/-- **Multiloops of high degree**, hairpins with a single pair. -/
theorem star1_ceiling (a b m u k : Nat) (w : List Base) (hT : Compat w (single a (starV 0 m u k) b)) :
    P (single a (starV 0 m u k) b) w ≤ 1 / (1 + δ) ^ k := by
  have hδ := δ_pos
  refine (prob_le_opens true w hT).trans ?_
  rw [(single_spec a (starV 0 m u k) b).1]
  refine one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ (by linarith) ?_)
  simp only [starV, onTop, D.opens, ← branches_opens, D.iso, ite_true]
  omega

/-- The largest probability of binary trees, combs and stars tends to 0. -/
theorem tree_vanishes (a b h m u : Nat) : Tendsto (fun d => Pmax (single a (treeV h m u d) b)) atTop (𝓝 0) := by
  refine occupancy_vanishes (tendsto_atTop_mono (fun d => ?_) tendsto_id)
  rw [(single_spec a (treeV h m u d) b).2, (treeV_spec h m u d).1]
  have h1 : d < 2 ^ d := Nat.lt_two_pow_self
  have h2 : 2 ^ (d + 1) = 2 * 2 ^ d := by rw [Nat.pow_succ, Nat.mul_comm]
  show d ≤ _
  nlinarith [show d ≤ 2 ^ (d + 1) - 1 by omega]

theorem comb_vanishes (a b h m u s : Nat) : Tendsto (fun d => Pmax (single a (combV h m u s d) b)) atTop (𝓝 0) := by
  refine occupancy_vanishes (tendsto_atTop_mono (fun d => ?_) tendsto_id)
  rw [(single_spec a (combV h m u s d) b).2]
  exact (combV_spec h m u s d).2.trans (Nat.le_succ _)

theorem stem_vanishes (c d m : Nat) {l : ℕ → List (Nat × Nat)} (h : Tendsto (fun n => (l n).length) atTop atTop) :
    Tendsto (fun n => Pmax (single c (stemV m (l n)) d)) atTop (𝓝 0) := by
  refine occupancy_vanishes (tendsto_atTop_mono (fun n => ?_) h)
  rw [(single_spec c (stemV m (l n)) d).2, stemV_npairs]
  exact Nat.le_succ _

/-! ## No largest length -/

/-- The letters `A` cannot pair. -/
theorem ok_replicate (n : Nat) (S : SS) : ∀ i, (full (List.replicate n Base.A)).ok i S = true → S = dots S.size := by
  induction S with
  | nil => intro i _; rfl
  | dot r ih => intro i h; simp only [SS.size, dots]; rw [← ih (i + 1) h]
  | arc x r _ _ =>
    intro i h
    simp only [Loops.ok, Bool.and_eq_true] at h
    obtain ⟨_, h2⟩ := pair_iff.1 h.1.1
    have e : ∀ k, site (List.replicate n Base.A) k = .A := by
      intro k
      unfold site
      rw [List.getD_eq_getElem?_getD, List.getElem?_replicate]
      split <;> rfl
    rw [e, e] at h2
    simp [legalGU] at h2

/-- **Occupancy 1 at every length**: the open chain is the only structure of `A^n`.  Hence high occupancy does not bound the length of the
word; it bounds the number of pairs (`pairs_le_of_prob`). -/
theorem open_chain_one (n : Nat) : P (dots n) (List.replicate n Base.A) = 1 := by
  have e : (full (List.replicate n Base.A)).ensemble (List.replicate n Base.A).length = {dots n} := by
    ext S
    rw [Loops.mem_ensemble, Finset.mem_singleton]
    constructor
    · intro h
      have h1 := ok_replicate n S 0 h.2
      rw [h.1, List.length_replicate] at h1
      exact h1
    · rintro rfl
      have h := compat_dots (List.replicate n Base.A)
      rw [List.length_replicate] at h
      exact h
  show Real.exp _ / Loops.partition _ _ = 1
  unfold Loops.partition
  rw [e, Finset.sum_singleton]
  exact div_self (Real.exp_pos _).ne'

end Tier1
