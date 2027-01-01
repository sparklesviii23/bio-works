/-!
# Formal Mixed-Radix Genetic Code Capacity, Kinetic Competition, Frameshift Drift, and $H(3,4)$ Edge-Isoperimetric Bounds

Pure Lean 4 (v4.36.0) core formalization with zero external dependencies (zero Mathlib imports),
zero `sorry`, zero `admit`, zero `native_decide`, and zero custom axioms.

Verified theorems:
1. **Theorem 1 (`kraft_mcmillan_mixed_codon_bound` & `kraft_mcmillan_tight_witness`)**:
   Exact Kraft–McMillan prefix-capacity inequality `4 * countC3 c3 + countC4 c4 ≤ 256`
   over the explicit 4-nucleotide alphabet `Base = Fin 4`, `Triplet` (`64` elements), and
   `Quadruplet` (`256` elements) for all prefix-collision-free assignments, plus exact tightness.
2. **Theorem 2 (`codon_blanking_capacity_bound` & wild-type / `C321` / `Syn61` corollaries)**:
   If `64 - b` triplets remain assigned (`b ≤ 64`), at most `4 * b` collision-free quadruplets
   exist (`0` for `b = 0`, `4` for `b = 1`, `12` for `b = 3`).
3. **Theorem 3 (`unblanked_yield_survival_wall`, `survival_strict_decreasing_in_M`, `dual_survival_yield_cap`)**:
   Over `Rat`, competitive unblanked decoding efficiency `p4 = k4 / (k4 + k3)` links
   `K`-site full-length target yield `p4^K` and `M`-site essential-proteome survival `(1 - p4)^M`
   along an antagonistic Pareto wall strictly decaying with `M`.
4. **Theorem 4 (`orthogonal_ribosome_ideal_decoupling` & `orthogonal_ribosome_leak_dominance`)**:
   Two-channel translation (`ribo-WT` + `ribo-Q`) decouples host survival from `M` when
   `k4_host = 0`, and strictly dominates single-channel survival under cross-loading leak `0 ≤ ε < 1`
   with linear lower bound `1 - M * ε * p4 ≤ (1 - ε * p4)^M`.
5. **Theorem 5 (`frameshift_retention_reciprocal_bound` & `max_viable_orf_length_bound`)**:
   Along an `L`-codon quadruplet ORF with background frameshift hazard `q ∈ (0, 1)`,
   `(1 - q)^L ≤ 1 / (1 + L * q)`, bounding maximum viable ORF length by `(1 - Y_min) / (Y_min * q)`.
6. **Theorem 6 (`internalEdges3_isoperimetric_bound`, `universal_sgc_sense_synonymous_ceiling`,
   `universal_sgc_all21_ceiling`, & `sgc_exact_synonymous_counts`)**:
   Exact recursive slice-decomposition upper bound on internal directed Hamming-1 edges in
   `H(3, 4)` (`s = 1 → 0`, `s = 2 → 2`, `s = 3 → 6`, `s = 4 → 12`, `s = 5 → 14`, `s = 6 → 18`),
   certifying deterministically over all `21^64` codon assignments that no degeneracy-matched
   genetic code can exceed `138 / 576` sense-synonymous directed edges (`144 / 576` including
   Stop–Stop), while the explicit Standard Genetic Code achieves `134 / 576` (`138 / 576` all-21).
7. **Theorem 7 (`heterogeneous_slippery_motif_recoding_rescue`)**:
   Over `Rat`, partitioning an `L`-codon ORF (`L = L_slip + L_safe`) into `L_slip ≥ 1`
   high-slippage homopolymer windows (`q_hi`) and `L_safe` regular windows (`q_lo`, `0 ≤ q_lo < q_hi ≤ 1`)
   certifies that amino-acid-preserving synonymous motif breaking (`L_slip → 0`) strictly increases
   full-length in-frame retention `(1 - q_hi)^L_slip * (1 - q_lo)^L_safe < (1 - q_lo)^(L_slip + L_safe)`
   with exact linear floor `1 - (L_slip + L_safe) * q_lo ≤ (1 - q_lo)^(L_slip + L_safe)`.
8. **Theorem 8 (`efg_pawl_twostage_translocation_slippage_bound` & `efg_pawl_sub_5e4_certification`)**:
   Two-checkpoint translocation gating combining anticodon-loop `32–38` neck framing (`delta_loop ∈ (0, 1)`,
   misframing odds `eta_loop = delta_loop / (1 - delta_loop)`) with EF-G Domain IV / 16S `C1397–A1503`
   pawl commitment (`delta_pawl ∈ (0, 1)`): verifies feed-forward rectification slippage
   `qEffRectify = delta_loop * delta_pawl` and Markov-recycle slippage
   `qEffRecycle = (delta_loop * delta_pawl) / (1 - delta_loop * (1 - delta_pawl))`, certifying
   `qEffRecycle < delta_loop`, `qEffRectify < qEffRecycle ≤ (delta_loop * delta_pawl) / (1 - delta_loop)`,
   Hopfield odds product bound `(eta_loop * delta_pawl) / (1 + eta_loop * delta_pawl) ≤ eta_loop * delta_pawl`,
   and `delta_loop ≤ 1/50 ∧ delta_pawl ≤ 1/50 → qEffRecycle ≤ 1/2451 < 1/2000 = 5e-4`.
-/

namespace QuadrupletHammingCodeBounds

-- ============================================================================
-- Section 1: Explicit 4-Nucleotide Alphabet, Triplets (64), Quadruplets (256)
-- ============================================================================

/-- The 4-nucleotide RNA alphabet (`0 = U`, `1 = C`, `2 = A`, `3 = G`). -/
abbrev Base := Fin 4

/-- A 2-nucleotide dinucleotide in `H(2, 4)` (`16` elements). -/
abbrev Pair := Base × Base

/-- A 3-nucleotide triplet codon in `H(3, 4)` (`64` elements). -/
abbrev Triplet := Base × Base × Base

/-- A 4-nucleotide quadruplet codon (`256` elements) factored as `(prefix3, base4)`. -/
abbrev Quadruplet := Triplet × Base

/-- Boolean indicator as `0` or `1` in `Nat`. -/
def ind (b : Bool) : Nat := if b then 1 else 0

theorem ind_le_one (b : Bool) : ind b ≤ 1 := by
  cases b <;> decide

/-- Exact finite sum over the 4 bases `{0, 1, 2, 3}`. -/
def sumBase (f : Base → Nat) : Nat :=
  f 0 + f 1 + f 2 + f 3

/-- Exact finite sum over all 16 dinucleotide pairs. -/
def sumPair (f : Pair → Nat) : Nat :=
  sumBase (fun b1 => sumBase (fun b2 => f (b1, b2)))

/-- Exact finite sum over all 64 triplet codons. -/
def sumTriplet (f : Triplet → Nat) : Nat :=
  sumBase (fun b1 => sumBase (fun b2 => sumBase (fun b3 => f (b1, b2, b3))))

/-- Exact finite sum over all 256 quadruplet codons. -/
def sumQuadruplet (f : Quadruplet → Nat) : Nat :=
  sumTriplet (fun t => sumBase (fun b4 => f (t, b4)))

theorem sumBase_add (f g : Base → Nat) :
    sumBase (fun b => f b + g b) = sumBase f + sumBase g := by
  dsimp [sumBase]; omega

theorem sumBase_mul_left (c : Nat) (f : Base → Nat) :
    sumBase (fun b => c * f b) = c * sumBase f := by
  dsimp [sumBase]; simp only [Nat.mul_add]

theorem sumBase_le (f g : Base → Nat) (h : ∀ b : Base, f b ≤ g b) :
    sumBase f ≤ sumBase g := by
  have h0 := h 0; have h1 := h 1; have h2 := h 2; have h3 := h 3
  dsimp [sumBase]; omega

theorem sumBase_congr (f g : Base → Nat) (h : ∀ b : Base, f b = g b) :
    sumBase f = sumBase g := by
  dsimp [sumBase]; rw [h 0, h 1, h 2, h 3]

theorem sumBase_comm (f : Base → Base → Nat) :
    sumBase (fun a => sumBase (fun b => f a b)) =
    sumBase (fun b => sumBase (fun a => f a b)) := by
  dsimp [sumBase]; omega

theorem sumPair_add (f g : Pair → Nat) :
    sumPair (fun p => f p + g p) = sumPair f + sumPair g := by
  simp only [sumPair, sumBase_add]

theorem sumPair_le (f g : Pair → Nat) (h : ∀ p : Pair, f p ≤ g p) :
    sumPair f ≤ sumPair g := by
  apply sumBase_le; intro b1; apply sumBase_le; intro b2; exact h (b1, b2)

theorem sumPair_congr (f g : Pair → Nat) (h : ∀ p : Pair, f p = g p) :
    sumPair f = sumPair g := by
  apply sumBase_congr; intro b1; apply sumBase_congr; intro b2; exact h (b1, b2)

theorem sumPair_comm_base (f : Pair → Base → Nat) :
    sumPair (fun p => sumBase (fun i => f p i)) =
    sumBase (fun i => sumPair (fun p => f p i)) := by
  unfold sumPair
  have h1 : ∀ b1 : Base,
      sumBase (fun b2 => sumBase (fun i => f (b1, b2) i)) =
      sumBase (fun i => sumBase (fun b2 => f (b1, b2) i)) := by
    intro b1; exact sumBase_comm (fun b2 i => f (b1, b2) i)
  rw [sumBase_congr _ _ h1]
  exact sumBase_comm (fun b1 i => sumBase (fun b2 => f (b1, b2) i))

theorem sumTriplet_add (f g : Triplet → Nat) :
    sumTriplet (fun t => f t + g t) = sumTriplet f + sumTriplet g := by
  simp only [sumTriplet, sumBase_add]

theorem sumTriplet_mul_left (c : Nat) (f : Triplet → Nat) :
    sumTriplet (fun t => c * f t) = c * sumTriplet f := by
  simp only [sumTriplet, sumBase_mul_left]

theorem sumTriplet_le (f g : Triplet → Nat) (h : ∀ t : Triplet, f t ≤ g t) :
    sumTriplet f ≤ sumTriplet g := by
  apply sumBase_le; intro b1; apply sumBase_le; intro b2; apply sumBase_le; intro b3
  exact h (b1, b2, b3)

theorem sumTriplet_congr (f g : Triplet → Nat) (h : ∀ t : Triplet, f t = g t) :
    sumTriplet f = sumTriplet g := by
  apply sumBase_congr; intro b1; apply sumBase_congr; intro b2; apply sumBase_congr; intro b3
  exact h (b1, b2, b3)

theorem triplet_card : sumTriplet (fun _ => 1) = 64 := rfl
theorem quadruplet_card : sumQuadruplet (fun _ => 1) = 256 := rfl
theorem sumTriplet_const_four : sumTriplet (fun _ => 4) = 256 := rfl

-- ============================================================================
-- Section 2: Theorems 1 & 2 — Kraft–McMillan Prefix-Capacity & Codon Blanking
-- ============================================================================

/-- Number of active triplet codons in `c3`. -/
def countC3 (c3 : Triplet → Bool) : Nat :=
  sumTriplet (fun t => ind (c3 t))

/-- Number of active quadruplet codons in `c4`. -/
def countC4 (c4 : Quadruplet → Bool) : Nat :=
  sumQuadruplet (fun q => ind (c4 q))

/-- Prefix-collision-free property: no active triplet `t` is the 3-base prefix
    of an active quadruplet `(t, b)`. -/
def PrefixCollisionFree (c3 : Triplet → Bool) (c4 : Quadruplet → Bool) : Prop :=
  ∀ (t : Triplet) (b : Base), c3 t = true → c4 (t, b) = false

theorem prefixCollisionFree_iff_disjoint (c3 : Triplet → Bool) (c4 : Quadruplet → Bool) :
    PrefixCollisionFree c3 c4 ↔ ∀ (t : Triplet) (b : Base), ¬ (c3 t = true ∧ c4 (t, b) = true) := by
  constructor
  · intro h t b ⟨h3, h4⟩
    have hf := h t b h3
    rw [hf] at h4; cases h4
  · intro h t b h3
    cases h4 : c4 (t, b)
    · rfl
    · exfalso; exact h t b ⟨h3, h4⟩

/-- Local fiber lemma: for each 3-base prefix `t`, either `t` is assigned as a triplet
    (contributing `4 * 1 + 0 = 4`) or unassigned (allowing at most `4` quadruplets `(t, b)`). -/
theorem kraft_fiber_bound (c3 : Triplet → Bool) (c4 : Quadruplet → Bool)
    (hfree : PrefixCollisionFree c3 c4) (t : Triplet) :
    4 * ind (c3 t) + sumBase (fun b => ind (c4 (t, b))) ≤ 4 := by
  cases ht : c3 t
  · have hb0 := ind_le_one (c4 (t, 0))
    have hb1 := ind_le_one (c4 (t, 1))
    have hb2 := ind_le_one (c4 (t, 2))
    have hb3 := ind_le_one (c4 (t, 3))
    dsimp [sumBase]
    have hf : ind false = 0 := rfl
    rw [hf]; omega
  · have h0 := hfree t 0 ht
    have h1 := hfree t 1 ht
    have h2 := hfree t 2 ht
    have h3 := hfree t 3 ht
    dsimp [sumBase]
    rw [h0, h1, h2, h3]
    decide

/-- **Theorem 1 (Exact Kraft–McMillan Prefix-Capacity Bound on Mixed Triplet–Quadruplet Codes):**
    For any prefix-collision-free mixed genetic code `(c3, c4)`,
    `4 * countC3 c3 + countC4 c4 ≤ 256` (equivalently `countC3 / 4^3 + countC4 / 4^4 ≤ 1`). -/
theorem kraft_mcmillan_mixed_codon_bound (c3 : Triplet → Bool) (c4 : Quadruplet → Bool)
    (hfree : PrefixCollisionFree c3 c4) :
    4 * countC3 c3 + countC4 c4 ≤ 256 := by
  unfold countC3 countC4 sumQuadruplet
  rw [← sumTriplet_mul_left 4, ← sumTriplet_add]
  calc sumTriplet (fun t => 4 * ind (c3 t) + sumBase (fun b => ind (c4 (t, b))))
      ≤ sumTriplet (fun _ => 4) := sumTriplet_le _ _ (kraft_fiber_bound c3 c4 hfree)
    _ = 256 := sumTriplet_const_four

/-- Remaining assigned triplets when `blank` marks blanked 3-base prefixes. -/
def retainedTriplets (blank : Triplet → Bool) : Triplet → Bool :=
  fun t => !blank t

/-- Full 4-way quadruplet expansion over blanked 3-base prefixes. -/
def expandedQuadruplets (blank : Triplet → Bool) : Quadruplet → Bool :=
  fun q => blank q.1

/-- Exact tightness of Theorem 1: expanding every blanked triplet `blank t = true`
    into all four quadruplets `(t, b)` is prefix-collision-free and saturates `256`. -/
theorem kraft_mcmillan_tight_witness (blank : Triplet → Bool) :
    PrefixCollisionFree (retainedTriplets blank) (expandedQuadruplets blank) ∧
      4 * countC3 (retainedTriplets blank) + countC4 (expandedQuadruplets blank) = 256 ∧
      countC4 (expandedQuadruplets blank) = 4 * countC3 blank := by
  refine ⟨?_, ?_, ?_⟩
  · intro t b h3
    unfold retainedTriplets at h3
    unfold expandedQuadruplets
    dsimp at h3 ⊢
    cases hb : blank t
    · rfl
    · rw [hb] at h3; cases h3
  · unfold countC3 countC4 sumQuadruplet retainedTriplets expandedQuadruplets
    rw [← sumTriplet_mul_left 4, ← sumTriplet_add]
    have hpt : ∀ t : Triplet,
        4 * ind (!blank t) + sumBase (fun b4 : Base => ind (blank (t, b4).1)) = 4 := by
      intro t
      dsimp [sumBase, ind]
      cases blank t <;> rfl
    rw [sumTriplet_congr _ (fun _ => 4) hpt]
    exact sumTriplet_const_four
  · unfold countC4 countC3 sumQuadruplet expandedQuadruplets
    rw [← sumTriplet_mul_left 4]
    apply sumTriplet_congr
    intro t
    dsimp [sumBase, ind]
    cases blank t <;> rfl

/-- **Theorem 2 (Codon-Blanking Capacity Corollary):**
    If `64 - b` triplets remain assigned in a cell (`countC3 c3 = 64 - b` with `b ≤ 64`),
    then `countC4 c4 ≤ 4 * b`. -/
theorem codon_blanking_capacity_bound (c3 : Triplet → Bool) (c4 : Quadruplet → Bool)
    (b : Nat) (hb : b ≤ 64)
    (hfree : PrefixCollisionFree c3 c4)
    (hc3 : countC3 c3 = 64 - b) :
    countC4 c4 ≤ 4 * b := by
  have hkraft := kraft_mcmillan_mixed_codon_bound c3 c4 hfree
  rw [hc3] at hkraft
  omega

/-- Wild-type unblanked genome (`b = 0`, all 64 triplets assigned): zero collision-free quadruplets. -/
theorem wildtype_zero_quadruplet_capacity (c3 : Triplet → Bool) (c4 : Quadruplet → Bool)
    (hfree : PrefixCollisionFree c3 c4) (hc3 : countC3 c3 = 64) :
    countC4 c4 = 0 := by
  have h := codon_blanking_capacity_bound c3 c4 0 (by omega) hfree (by omega)
  omega

/-- Amber-recoded *E. coli* `C321.ΔA` (`b = 1` blanked codon, 63 triplets assigned): at most 4 quadruplets. -/
theorem c321_amber_quadruplet_capacity (c3 : Triplet → Bool) (c4 : Quadruplet → Bool)
    (hfree : PrefixCollisionFree c3 c4) (hc3 : countC3 c3 = 63) :
    countC4 c4 ≤ 4 := by
  have h := codon_blanking_capacity_bound c3 c4 1 (by omega) hfree (by omega)
  omega

/-- `Syn61` recoded *E. coli* (`TCG`, `TCA`, `TAG` blanked, `b = 3`, 61 triplets assigned): at most 12 quadruplets. -/
theorem syn61_quadruplet_capacity (c3 : Triplet → Bool) (c4 : Quadruplet → Bool)
    (hfree : PrefixCollisionFree c3 c4) (hc3 : countC3 c3 = 61) :
    countC4 c4 ≤ 12 := by
  have h := codon_blanking_capacity_bound c3 c4 3 (by omega) hfree (by omega)
  omega

-- ============================================================================
-- Section 3: Rational Algebra Helpers & Powers (`Rat`)
-- ============================================================================

/-- Natural-exponent power on `Rat`. -/
def ratPow (x : Rat) : Nat → Rat
  | 0     => 1
  | n + 1 => x * ratPow x n

private theorem rat_le_of_lt {a b : Rat} (h : a < b) : a ≤ b := by grind

private theorem rat_lt_of_le_of_lt {a b c : Rat} (h1 : a ≤ b) (h2 : b < c) : a < c := by grind

private theorem ratPow_nonneg {x : Rat} (hx : 0 ≤ x) : ∀ n : Nat, 0 ≤ ratPow x n
  | 0     => by unfold ratPow; decide
  | n + 1 => by
    simp only [ratPow]
    exact Rat.mul_nonneg hx (ratPow_nonneg hx n)

private theorem ratPow_pos {x : Rat} (hx : 0 < x) : ∀ n : Nat, 0 < ratPow x n
  | 0     => by unfold ratPow; decide
  | n + 1 => by
    simp only [ratPow]
    exact Rat.mul_pos hx (ratPow_pos hx n)

private theorem ratPow_one : ∀ n : Nat, ratPow 1 n = 1
  | 0     => rfl
  | n + 1 => by simp only [ratPow, ratPow_one n, Rat.one_mul]

private theorem ratPow_mono {x y : Rat} (hx : 0 ≤ x) (hxy : x ≤ y) :
    ∀ n : Nat, ratPow x n ≤ ratPow y n
  | 0     => by unfold ratPow; exact Rat.le_refl
  | n + 1 => by
    simp only [ratPow]
    have hy : 0 ≤ y := by grind
    have h1 : x * ratPow x n ≤ y * ratPow x n :=
      Rat.mul_le_mul_of_nonneg_right hxy (ratPow_nonneg hx n)
    have h2 : y * ratPow x n ≤ y * ratPow y n :=
      Rat.mul_le_mul_of_nonneg_left (ratPow_mono hx hxy n) hy
    grind

private theorem ratPow_strict_mono {x y : Rat} (hx : 0 ≤ x) (hxy : x < y) :
    ∀ {n : Nat}, 1 ≤ n → ratPow x n < ratPow y n
  | 0,     h => by omega
  | 1,     _ => by simp only [ratPow, Rat.mul_one]; exact hxy
  | m + 2, _ => by
    have ih := @ratPow_strict_mono x y hx hxy (m + 1) (by omega)
    simp only [ratPow]
    have hy_pos : 0 < y := by grind
    have h1 : x * ratPow x (m + 1) ≤ y * ratPow x (m + 1) :=
      Rat.mul_le_mul_of_nonneg_right (rat_le_of_lt hxy) (ratPow_nonneg hx (m + 1))
    have h2 : y * ratPow x (m + 1) < y * ratPow y (m + 1) :=
      Rat.mul_lt_mul_of_pos_left ih hy_pos
    exact rat_lt_of_le_of_lt h1 h2

private theorem ratPow_strict_anti_exp_succ {x : Rat} (hx0 : 0 < x) (hx1 : x < 1) (n : Nat) :
    ratPow x (n + 1) < ratPow x n := by
  simp only [ratPow]
  have hpn : 0 < ratPow x n := ratPow_pos hx0 n
  have h1 := Rat.mul_lt_mul_of_pos_right hx1 hpn
  rw [Rat.one_mul] at h1
  exact h1

private theorem ratPow_strict_anti_exp {x : Rat} (hx0 : 0 < x) (hx1 : x < 1) :
    ∀ {m1 m2 : Nat}, m1 < m2 → ratPow x m2 < ratPow x m1
  | _, 0, h => by omega
  | m1, m + 1, h => by
    have hstep := ratPow_strict_anti_exp_succ hx0 hx1 m
    by_cases heq : m1 = m
    · subst heq; exact hstep
    · have ih := @ratPow_strict_anti_exp x hx0 hx1 m1 m (by omega)
      grind

/-- Bernoulli's inequality over `Rat`: for `-1 ≤ x`, `1 + n * x ≤ (1 + x)^n`. -/
theorem bernoulli_rat (x : Rat) (hx : -1 ≤ x) :
    ∀ n : Nat, 1 + (n : Rat) * x ≤ ratPow (1 + x) n
  | 0 => by
    unfold ratPow
    have h0 : ((0 : Nat) : Rat) = 0 := rfl
    rw [h0, Rat.zero_mul, Rat.add_zero]
    exact Rat.le_refl
  | n + 1 => by
    simp only [ratPow]
    have hbase_nn : 0 ≤ 1 + x := by grind
    have ih := bernoulli_rat x hx n
    have hmul : (1 + x) * (1 + (n : Rat) * x) ≤ (1 + x) * ratPow (1 + x) n :=
      Rat.mul_le_mul_of_nonneg_left ih hbase_nn
    have hsq_nn : 0 ≤ (n : Rat) * (x * x) := by
      have hn_nn : (0 : Rat) ≤ (n : Rat) := Rat.natCast_nonneg
      have hxx : 0 ≤ x * x := by
        by_cases hxp : 0 ≤ x
        · exact Rat.mul_nonneg hxp hxp
        · have hnx : 0 ≤ -x := by grind
          have hp := Rat.mul_nonneg hnx hnx
          have heq : (-x) * (-x) = x * x := by
            calc (-x) * (-x) = -(x * (-x)) := Rat.neg_mul x (-x)
              _ = -(-(x * x)) := by rw [Rat.mul_neg]
              _ = x * x := by grind
          rw [heq] at hp; exact hp
      exact Rat.mul_nonneg hn_nn hxx
    have hcast1 : ((1 : Nat) : Rat) = 1 := rfl
    have hexpand : (1 + x) * (1 + (n : Rat) * x) =
        1 + ((n + 1 : Nat) : Rat) * x + (n : Rat) * (x * x) := by
      rw [Rat.natCast_add, hcast1]
      rw [Rat.mul_add, Rat.mul_one, Rat.add_mul, Rat.one_mul]
      rw [Rat.add_mul, Rat.one_mul]
      rw [← Rat.mul_assoc x (n : Rat) x, Rat.mul_comm x (n : Rat), Rat.mul_assoc (n : Rat) x x]
      grind
    rw [hexpand] at hmul
    grind

-- ============================================================================
-- Section 4: Theorem 3 — Unblanked Kinetic Competition Yield–Survival Dual Wall
-- ============================================================================

/-- Per-site quadruplet decoding efficiency under kinetic competition `k4 / (k4 + k3)`. -/
def p4Eff (k4 k3 : Rat) : Rat :=
  k4 / (k4 + k3)

/-- Target full-length yield across `K` programmed ncAA quadruplet sites. -/
def targetYield (p4 : Rat) (K : Nat) : Rat :=
  ratPow p4 K

/-- Host essential-proteome survival across `M` unblanked prefix occurrences. -/
def hostSurvival (p4 : Rat) (M : Nat) : Rat :=
  ratPow (1 - p4) M

/-- Exact competitive partition identity: `0 ≤ p4 < 1` and `1 - p4 = k3 / (k4 + k3)`. -/
theorem p4Eff_partition (k4 k3 : Rat) (hk4 : 0 ≤ k4) (hk3 : 0 < k3) :
    0 ≤ p4Eff k4 k3 ∧ p4Eff k4 k3 < 1 ∧ 1 - p4Eff k4 k3 = k3 / (k4 + k3) := by
  unfold p4Eff
  have hden : 0 < k4 + k3 := by grind
  have hden_ne : k4 + k3 ≠ 0 := Rat.ne_of_gt hden
  have hinv_pos : 0 < (k4 + k3)⁻¹ := Rat.inv_pos.mpr hden
  have hnn : 0 ≤ k4 / (k4 + k3) := by
    rw [Rat.div_def]
    exact Rat.mul_nonneg hk4 (rat_le_of_lt hinv_pos)
  have hlt : k4 / (k4 + k3) < 1 := by
    have hk_lt : k4 < k4 + k3 := by grind
    have h1 := Rat.mul_lt_mul_of_pos_right hk_lt hinv_pos
    rw [Rat.mul_inv_cancel _ hden_ne, ← Rat.div_def] at h1
    exact h1
  have hcomp : 1 - k4 / (k4 + k3) = k3 / (k4 + k3) := by
    have hsum : k4 / (k4 + k3) + k3 / (k4 + k3) = 1 := by
      rw [Rat.div_def, Rat.div_def, ← Rat.add_mul, Rat.mul_inv_cancel _ hden_ne]
    grind
  exact ⟨hnn, hlt, hcomp⟩

/-- **Theorem 3a (Unblanked Yield–Survival Dual Wall):**
    Requiring per-site quadruplet efficiency `p4 ≥ p_req` (`0 < p_req < 1`, `p4 ≤ 1`)
    caps essential-proteome survival at `hostSurvival p4 M ≤ (1 - p_req)^M`. -/
theorem unblanked_yield_survival_wall (p4 p_req : Rat) (M : Nat)
    (_hp0 : 0 < p_req) (_hp1 : p_req < 1) (hreq : p_req ≤ p4) (hp4_le : p4 ≤ 1) :
    hostSurvival p4 M ≤ ratPow (1 - p_req) M := by
  unfold hostSurvival
  have h1 : 0 ≤ 1 - p4 := by grind
  have h2 : 1 - p4 ≤ 1 - p_req := by grind
  exact ratPow_mono h1 h2 M

/-- **Theorem 3b (Strict Exponential Decay in Essential Prefix Count `M`):**
    For any `0 < p_req < 1`, increasing off-target essential occurrences `M1 < M2`
    strictly lowers the survival upper bound `(1 - p_req)^M2 < (1 - p_req)^M1`. -/
theorem survival_strict_decreasing_in_M (p_req : Rat) (M1 M2 : Nat)
    (hp0 : 0 < p_req) (hp1 : p_req < 1) (hM : M1 < M2) :
    ratPow (1 - p_req) M2 < ratPow (1 - p_req) M1 := by
  have hq0 : 0 < 1 - p_req := by grind
  have hq1 : 1 - p_req < 1 := by grind
  exact ratPow_strict_anti_exp hq0 hq1 hM

/-- **Theorem 3c (Dual Survival-Enforced Yield Cap):**
    Whenever host per-site triplet retention must stay above `s_min` (`1 - p4 ≥ s_min`,
    `0 ≤ p4`, `0 ≤ s_min ≤ 1`), target `K`-ncAA yield is bounded above by `(1 - s_min)^K`. -/
theorem dual_survival_yield_cap (p4 s_min : Rat) (K : Nat)
    (hp4 : 0 ≤ p4) (_hs0 : 0 ≤ s_min) (_hs1 : s_min ≤ 1) (hsurv : s_min ≤ 1 - p4) :
    targetYield p4 K ≤ ratPow (1 - s_min) K := by
  unfold targetYield
  have hle : p4 ≤ 1 - s_min := by grind
  exact ratPow_mono hp4 hle K

-- ============================================================================
-- Section 5: Theorem 4 — Orthogonal Ribosome Channel Separation Rescue
-- ============================================================================

/-- **Theorem 4a (Ideal Orthogonal Ribosome Channel Separation):**
    Splitting translation into host `ribo-WT` (`k4_host = 0`, `k3_host > 0`) and orthogonal
    `ribo-Q` (`p4_orth = p4Eff k4_orth k3_leak`) yields unit host survival `S_host = 1`
    for every `M : Nat`, completely decoupling `targetYield` from `M`. -/
theorem orthogonal_ribosome_ideal_decoupling (k3_host k4_orth k3_leak : Rat) (M K : Nat)
    (_hk3 : 0 < k3_host) :
    hostSurvival (p4Eff 0 k3_host) M = 1 ∧
      targetYield (p4Eff k4_orth k3_leak) K = ratPow (k4_orth / (k4_orth + k3_leak)) K := by
  unfold hostSurvival p4Eff targetYield
  rw [Rat.zero_add, Rat.div_def 0 k3_host, Rat.zero_mul]
  have h1 : (1 : Rat) - 0 = 1 := by grind
  rw [h1, ratPow_one]
  exact ⟨rfl, rfl⟩

/-- **Theorem 4b (Leaky Orthogonal Ribosome Dominance & Linear Cross-Loading Floor):**
    Under ribosome cross-loading leak `0 ≤ eps_cross < 1` and `0 < p4_orth ≤ 1` (`M ≥ 1`),
    host survival `hostSurvival (eps_cross * p4_orth) M` strictly exceeds unseparated survival
    `hostSurvival p4_orth M` and satisfies the explicit lower bound `1 - M * eps_cross * p4_orth`. -/
theorem orthogonal_ribosome_leak_dominance (eps_cross p4_orth : Rat) (M : Nat)
    (heps0 : 0 ≤ eps_cross) (heps1 : eps_cross < 1)
    (hp0 : 0 < p4_orth) (hp1 : p4_orth ≤ 1) (hM : 1 ≤ M) :
    hostSurvival p4_orth M < hostSurvival (eps_cross * p4_orth) M ∧
      1 - (M : Rat) * (eps_cross * p4_orth) ≤ hostSurvival (eps_cross * p4_orth) M := by
  unfold hostSurvival
  have hprod_nn : 0 ≤ eps_cross * p4_orth := Rat.mul_nonneg heps0 (rat_le_of_lt hp0)
  have hprod_lt : eps_cross * p4_orth < p4_orth := by
    have h := Rat.mul_lt_mul_of_pos_right heps1 hp0
    rw [Rat.one_mul] at h; exact h
  have hprod_le1 : eps_cross * p4_orth ≤ 1 := by grind
  have hbase_nn : 0 ≤ 1 - p4_orth := by grind
  have hbase_lt : 1 - p4_orth < 1 - eps_cross * p4_orth := by grind
  have hstrict : ratPow (1 - p4_orth) M < ratPow (1 - eps_cross * p4_orth) M :=
    ratPow_strict_mono hbase_nn hbase_lt hM
  have hx_ge : (-1 : Rat) ≤ -(eps_cross * p4_orth) := by grind
  have hbern := bernoulli_rat (-(eps_cross * p4_orth)) hx_ge M
  have h1 : 1 + (-(eps_cross * p4_orth)) = 1 - eps_cross * p4_orth := by grind
  have h2 : 1 + (M : Rat) * (-(eps_cross * p4_orth)) = 1 - (M : Rat) * (eps_cross * p4_orth) := by
    rw [Rat.mul_neg]; grind
  rw [h1, h2] at hbern
  exact ⟨hstrict, hbern⟩

-- ============================================================================
-- Section 6: Theorem 5 — Concatenated Slippery-Run `+1` Frameshift Drift Bound
-- ============================================================================

/-- Key product lemma: `(1 + L * q) * (1 - q)^L ≤ 1` for all `0 ≤ q ≤ 1` and `L : Nat`. -/
theorem frameshift_product_le_one (q : Rat) (hq0 : 0 ≤ q) (hq1 : q ≤ 1) :
    ∀ L : Nat, (1 + (L : Rat) * q) * ratPow (1 - q) L ≤ 1
  | 0 => by
    unfold ratPow
    have h0 : ((0 : Nat) : Rat) = 0 := rfl
    rw [h0, Rat.zero_mul, Rat.add_zero, Rat.mul_one]
    exact Rat.le_refl
  | L + 1 => by
    simp only [ratPow]
    have h1mq_nn : 0 ≤ 1 - q := by grind
    have hpow_nn : 0 ≤ ratPow (1 - q) L := ratPow_nonneg h1mq_nn L
    have hn_nn : (0 : Rat) ≤ ((L + 1 : Nat) : Rat) := Rat.natCast_nonneg
    have hsq_nn : 0 ≤ ((L + 1 : Nat) : Rat) * (q * q) :=
      Rat.mul_nonneg hn_nn (Rat.mul_nonneg hq0 hq0)
    have hcast1 : ((1 : Nat) : Rat) = 1 := rfl
    have hstep_factor : (1 + ((L + 1 : Nat) : Rat) * q) * (1 - q) ≤ 1 + (L : Rat) * q := by
      have hexp : (1 + ((L + 1 : Nat) : Rat) * q) * (1 - q) =
          (1 + (L : Rat) * q) - ((L + 1 : Nat) : Rat) * (q * q) := by
        have hsub : 1 - q = 1 + (-q) := by grind
        rw [hsub, Rat.mul_add, Rat.mul_one, Rat.add_mul, Rat.one_mul]
        rw [Rat.mul_neg, Rat.mul_assoc ((L + 1 : Nat) : Rat) q q]
        rw [Rat.natCast_add, hcast1, Rat.add_mul, Rat.one_mul]
        grind
      rw [hexp]; grind
    have hmul : ((1 + ((L + 1 : Nat) : Rat) * q) * (1 - q)) * ratPow (1 - q) L ≤
        (1 + (L : Rat) * q) * ratPow (1 - q) L :=
      Rat.mul_le_mul_of_nonneg_right hstep_factor hpow_nn
    rw [Rat.mul_assoc] at hmul
    have ih := frameshift_product_le_one q hq0 hq1 L
    grind

/-- **Theorem 5a (Concatenated `+1` Frameshift In-Frame Retention Bound):**
    For per-codon background frameshift hazard `0 ≤ q ≤ 1` across `L` codons,
    `(1 - q)^L ≤ 1 / (1 + L * q)`. -/
theorem frameshift_retention_reciprocal_bound (q : Rat) (L : Nat)
    (hq0 : 0 ≤ q) (hq1 : q ≤ 1) :
    ratPow (1 - q) L ≤ 1 / (1 + (L : Rat) * q) := by
  have hprod := frameshift_product_le_one q hq0 hq1 L
  have hL_nn : (0 : Rat) ≤ (L : Rat) := Rat.natCast_nonneg
  have hLq_nn : 0 ≤ (L : Rat) * q := Rat.mul_nonneg hL_nn hq0
  have hden_pos : 0 < 1 + (L : Rat) * q := by grind
  have hden_ne : 1 + (L : Rat) * q ≠ 0 := Rat.ne_of_gt hden_pos
  have hinv_pos : 0 < (1 + (L : Rat) * q)⁻¹ := Rat.inv_pos.mpr hden_pos
  have h1 := Rat.mul_le_mul_of_nonneg_left hprod (rat_le_of_lt hinv_pos)
  rw [← Rat.mul_assoc, Rat.inv_mul_cancel _ hden_ne, Rat.one_mul, Rat.mul_one] at h1
  rw [Rat.div_def, Rat.one_mul]
  exact h1

/-- **Theorem 5b (Maximum Viable Quadruplet-Proteome ORF Length Bound):**
    If full-length in-frame yield must meet `Y_min ≤ (1 - q)^L` with `0 < Y_min` and `0 < q ≤ 1`,
    then `(L : Rat) ≤ (1 - Y_min) / (Y_min * q)`. -/
theorem max_viable_orf_length_bound (q Y_min : Rat) (L : Nat)
    (hq0 : 0 < q) (hq1 : q ≤ 1) (hY0 : 0 < Y_min)
    (hret : Y_min ≤ ratPow (1 - q) L) :
    (L : Rat) ≤ (1 - Y_min) / (Y_min * q) := by
  have hrec := frameshift_retention_reciprocal_bound q L (rat_le_of_lt hq0) hq1
  have hY_le : Y_min ≤ 1 / (1 + (L : Rat) * q) := by grind
  have hL_nn : (0 : Rat) ≤ (L : Rat) := Rat.natCast_nonneg
  have hLq_nn : 0 ≤ (L : Rat) * q := Rat.mul_nonneg hL_nn (rat_le_of_lt hq0)
  have hden_pos : 0 < 1 + (L : Rat) * q := by grind
  have hden_ne : 1 + (L : Rat) * q ≠ 0 := Rat.ne_of_gt hden_pos
  have h1 := Rat.mul_le_mul_of_nonneg_right hY_le (rat_le_of_lt hden_pos)
  rw [Rat.div_def, Rat.one_mul, Rat.inv_mul_cancel _ hden_ne] at h1
  have h2 : (L : Rat) * (Y_min * q) ≤ 1 - Y_min := by
    rw [Rat.mul_add, Rat.mul_one] at h1
    rw [← Rat.mul_assoc Y_min (L : Rat) q, Rat.mul_comm Y_min (L : Rat), Rat.mul_assoc] at h1
    grind
  have hYq_pos : 0 < Y_min * q := Rat.mul_pos hY0 hq0
  have hYq_ne : Y_min * q ≠ 0 := Rat.ne_of_gt hYq_pos
  have hYq_inv_pos : 0 < (Y_min * q)⁻¹ := Rat.inv_pos.mpr hYq_pos
  have h3 := Rat.mul_le_mul_of_nonneg_right h2 (rat_le_of_lt hYq_inv_pos)
  rw [Rat.mul_assoc, Rat.mul_inv_cancel _ hYq_ne, Rat.mul_one, ← Rat.div_def] at h3
  exact h3

-- ============================================================================
-- Section 7: Theorem 6 — Exact Edge-Isoperimetric Bound in H(3, 4)
-- ============================================================================

/-- Coordinate mismatch indicator on `Base`. -/
def neqNat (a b : Base) : Nat := if a = b then 0 else 1

/-- Exact Hamming distance on `Base` (`H(1, 4)`). -/
def hammingDist1 (a b : Base) : Nat := neqNat a b

/-- Exact Hamming distance on `Pair` (`H(2, 4)`). -/
def hammingDist2 (p q : Pair) : Nat := neqNat p.1 q.1 + neqNat p.2 q.2

/-- Exact Hamming distance on `Triplet` (`H(3, 4)`). -/
def hammingDist3 (u v : Triplet) : Nat :=
  neqNat u.1 v.1 + neqNat u.2.1 v.2.1 + neqNat u.2.2 v.2.2

/-- Cardinality of a subset of `Base`. -/
def count1 (L : Base → Bool) : Nat := sumBase (fun b => ind (L b))

/-- Cardinality of a subset of `Pair`. -/
def count2 (T : Pair → Bool) : Nat := sumPair (fun p => ind (T p))

/-- Cardinality of the intersection of two subsets of `Base`. -/
def interCount1 (A B : Base → Bool) : Nat :=
  sumBase (fun x => if A x && B x then 1 else 0)

/-- Cardinality of the intersection of two subsets of `Pair`. -/
def interCount2 (A B : Pair → Bool) : Nat :=
  sumPair (fun p => if A p && B p then 1 else 0)

/-- Internal directed Hamming-1 edges in `H(1, 4)` (`K_4`). -/
def internalEdges1 (L : Base → Bool) : Nat :=
  sumBase (fun a => sumBase (fun b =>
    if L a && L b && (hammingDist1 a b == 1) then 1 else 0))

/-- Internal directed Hamming-1 edges in `H(2, 4)` (`16` vertices). -/
def internalEdges2 (T : Pair → Bool) : Nat :=
  sumPair (fun p => sumPair (fun q =>
    if T p && T q && (hammingDist2 p q == 1) then 1 else 0))

/-- Internal directed Hamming-1 edges in `H(3, 4)` (`64` codons). -/
def internalEdges3 (S : Triplet → Bool) : Nat :=
  sumTriplet (fun u => sumTriplet (fun v =>
    if S u && S v && (hammingDist3 u v == 1) then 1 else 0))

/-- Total directed Hamming-1 edges of the full 64-codon Hamming graph `H(3, 4)` equals `576`. -/
theorem total_directed_edges_H3_4 : internalEdges3 (fun _ => true) = 576 := rfl

/-- Exact 1D edge-isoperimetric values `F1(s) = s * (s - 1)` for `s ≤ 4`. -/
def isoBound1 (s : Nat) : Nat :=
  if s ≤ 1 then 0
  else if s = 2 then 2
  else if s = 3 then 6
  else 12

/-- Exact 2D and 3D edge-isoperimetric upper bound `F(s)` for `s ≤ 6` in `H(2, 4)` and `H(3, 4)`:
    `0 → 0`, `1 → 0`, `2 → 2`, `3 → 6`, `4 → 12`, `5 → 14`, `6 → 18`. -/
def isoBound3 (s : Nat) : Nat :=
  if s ≤ 1 then 0
  else if s = 2 then 2
  else if s = 3 then 6
  else if s = 4 then 12
  else if s = 5 then 14
  else 18

/-- Presburger-transparent minimum on `Nat`. -/
def minNat (a b : Nat) : Nat := if a ≤ b then a else b

/-- Sum of pairwise minima across 4 fiber sizes. -/
def crossMin4 (r0 r1 r2 r3 : Nat) : Nat :=
  minNat r0 r1 + minNat r0 r2 + minNat r0 r3 +
  minNat r1 r2 + minNat r1 r3 + minNat r2 r3

theorem count1_le_four (L : Base → Bool) : count1 L ≤ 4 := by
  have h0 := ind_le_one (L 0); have h1 := ind_le_one (L 1)
  have h2 := ind_le_one (L 2); have h3 := ind_le_one (L 3)
  dsimp [count1, sumBase]
  omega

/-- Exact 1D identity: in `K_4`, `internalEdges1 L = isoBound1 (count1 L)`. -/
theorem internalEdges1_eq_isoBound1 (L : Base → Bool) :
    internalEdges1 L = isoBound1 (count1 L) := by
  dsimp only [internalEdges1, count1, sumBase, hammingDist1, neqNat, isoBound1, ind]
  cases L 0 <;> cases L 1 <;> cases L 2 <;> cases L 3 <;> decide

/-- Collapsing a Kronecker delta sum over `Base`. -/
private theorem sumBase_delta (a : Base) (g : Base → Nat) :
    sumBase (fun b => if a = b then g b else 0) = g a := by
  match a with
  | ⟨0, _⟩ => simp [sumBase]
  | ⟨1, _⟩ => simp [sumBase]
  | ⟨2, _⟩ => simp [sumBase]
  | ⟨3, _⟩ => simp [sumBase]

private theorem sumPair_delta (p : Pair) (g : Pair → Nat) :
    sumPair (fun q => if p.1 = q.1 then (if p.2 = q.2 then g q else 0) else 0) = g p := by
  rcases p with ⟨p1, p2⟩
  unfold sumPair
  have hinner : ∀ b1 : Base,
      sumBase (fun b2 => if p1 = b1 then (if p2 = b2 then g (b1, b2) else 0) else 0) =
      if p1 = b1 then g (b1, p2) else 0 := by
    intro b1
    by_cases h : p1 = b1
    · subst h; simp only [↓reduceIte]; exact sumBase_delta p2 (fun b2 => g (p1, b2))
    · simp only [h, ↓reduceIte]; rfl
  rw [sumBase_congr _ _ hinner]
  exact sumBase_delta p1 (fun b1 => g (b1, p2))

/-- Intersection count of two subsets of `Base` is bounded by `minNat (count1 A) (count1 B)`. -/
private theorem inter1_le_min (A B : Base → Bool) :
    interCount1 A B ≤ minNat (count1 A) (count1 B) := by
  have hA : interCount1 A B ≤ count1 A := by
    unfold interCount1 count1; apply sumBase_le; intro x; cases A x <;> cases B x <;> decide
  have hB : interCount1 A B ≤ count1 B := by
    unfold interCount1 count1; apply sumBase_le; intro x; cases A x <;> cases B x <;> decide
  unfold minNat; grind

/-- Intersection count of two subsets of `Pair` is bounded by `minNat (count2 A) (count2 B)`. -/
private theorem inter2_le_min (A B : Pair → Bool) :
    interCount2 A B ≤ minNat (count2 A) (count2 B) := by
  have hA : interCount2 A B ≤ count2 A := by
    unfold interCount2 count2; apply sumPair_le; intro p; cases A p <;> cases B p <;> decide
  have hB : interCount2 A B ≤ count2 B := by
    unfold interCount2 count2; apply sumPair_le; intro p; cases A p <;> cases B p <;> decide
  unfold minNat; grind

/-- Generic off-diagonal `4 × 4` sum bound given pairwise `minNat` upper bounds. -/
private theorem offdiag_sumBase_le (W : Base → Base → Nat) (c : Base → Nat)
    (hW : ∀ i j : Base, W i j ≤ minNat (c i) (c j)) :
    sumBase (fun i => sumBase (fun j => if i = j then 0 else W i j)) ≤
      2 * crossMin4 (c 0) (c 1) (c 2) (c 3) := by
  have h01 := hW 0 1; have h02 := hW 0 2; have h03 := hW 0 3
  have h10 := hW 1 0; have h12 := hW 1 2; have h13 := hW 1 3
  have h20 := hW 2 0; have h21 := hW 2 1; have h23 := hW 2 3
  have h30 := hW 3 0; have h31 := hW 3 1; have h32 := hW 3 2
  dsimp only [sumBase, crossMin4]
  unfold minNat at *
  have hn01 : ¬ ((0 : Base) = 1) := by decide
  have hn02 : ¬ ((0 : Base) = 2) := by decide
  have hn03 : ¬ ((0 : Base) = 3) := by decide
  have hn10 : ¬ ((1 : Base) = 0) := by decide
  have hn12 : ¬ ((1 : Base) = 2) := by decide
  have hn13 : ¬ ((1 : Base) = 3) := by decide
  have hn20 : ¬ ((2 : Base) = 0) := by decide
  have hn21 : ¬ ((2 : Base) = 1) := by decide
  have hn23 : ¬ ((2 : Base) = 3) := by decide
  have hn30 : ¬ ((3 : Base) = 0) := by decide
  have hn31 : ¬ ((3 : Base) = 1) := by decide
  have hn32 : ¬ ((3 : Base) = 2) := by decide
  simp only [hn01, hn02, hn03, hn10, hn12, hn13, hn20, hn21, hn23, hn30, hn31, hn32, ↓reduceIte]
  grind

/-- Pointwise Hamming-1 edge split in `H(2, 4)` into within-row and cross-row edges. -/
private theorem edge2_split (T : Pair → Bool) (p q : Pair) :
    (if T p && T q && (hammingDist2 p q == 1) then 1 else 0) =
    (if p.1 = q.1 then (if T p && T q && (hammingDist1 p.2 q.2 == 1) then 1 else 0) else 0) +
    (if p.1 = q.1 then 0 else (if p.2 = q.2 then (if T p && T q then 1 else 0) else 0)) := by
  unfold hammingDist2 hammingDist1 neqNat
  by_cases h1 : p.1 = q.1 <;> by_cases h2 : p.2 = q.2 <;>
    simp only [h1, h2, ↓reduceIte] <;> cases T p <;> cases T q <;> rfl

/-- Row projection of a 2D subset `T : Pair → Bool`. -/
def rowOf2 (T : Pair → Bool) (i : Base) : Base → Bool := fun j => T (i, j)

/-- Exact 2D slice decomposition inequality for `H(2, 4)`. -/
theorem internalEdges2_slice_le (T : Pair → Bool) :
    internalEdges2 T ≤
      sumBase (fun i => internalEdges1 (rowOf2 T i)) +
      2 * crossMin4 (count1 (rowOf2 T 0)) (count1 (rowOf2 T 1))
                    (count1 (rowOf2 T 2)) (count1 (rowOf2 T 3)) := by
  unfold internalEdges2
  have hpt : ∀ p : Pair,
      sumPair (fun q => if T p && T q && (hammingDist2 p q == 1) then 1 else 0) =
      sumPair (fun q => if p.1 = q.1 then (if T p && T q && (hammingDist1 p.2 q.2 == 1) then 1 else 0) else 0) +
      sumPair (fun q => if p.1 = q.1 then 0 else (if p.2 = q.2 then (if T p && T q then 1 else 0) else 0)) := by
    intro p
    rw [← sumPair_add]
    exact sumPair_congr _ _ (fun q => edge2_split T p q)
  rw [sumPair_congr _ _ hpt, sumPair_add]
  have hwithin :
      sumPair (fun p => sumPair (fun q =>
        if p.1 = q.1 then (if T p && T q && (hammingDist1 p.2 q.2 == 1) then 1 else 0) else 0)) =
      sumBase (fun i => internalEdges1 (rowOf2 T i)) := by
    unfold sumPair internalEdges1 rowOf2
    apply sumBase_congr; intro i
    apply sumBase_congr; intro j
    have hinner : ∀ i' : Base,
        sumBase (fun j' => if i = i' then (if T (i, j) && T (i', j') && (hammingDist1 j j' == 1) then 1 else 0) else 0) =
        if i = i' then sumBase (fun j' => if T (i, j) && T (i', j') && (hammingDist1 j j' == 1) then 1 else 0) else 0 := by
      intro i'; by_cases h : i = i' <;> simp [h, sumBase]
    dsimp only
    rw [sumBase_congr _ _ hinner]
    exact sumBase_delta i (fun i' => sumBase (fun j' => if T (i, j) && T (i', j') && (hammingDist1 j j' == 1) then 1 else 0))
  have hcross_eq :
      sumPair (fun p => sumPair (fun q =>
        if p.1 = q.1 then 0 else (if p.2 = q.2 then (if T p && T q then 1 else 0) else 0))) =
      sumBase (fun i => sumBase (fun i' =>
        if i = i' then 0 else interCount1 (rowOf2 T i) (rowOf2 T i'))) := by
    unfold sumPair
    apply sumBase_congr; intro i
    rw [sumBase_comm (fun j i' => sumBase (fun j' =>
      if i = i' then 0 else (if j = j' then (if T (i, j) && T (i', j') then 1 else 0) else 0)))]
    apply sumBase_congr; intro i'
    by_cases hii : i = i'
    · simp [hii, sumBase]
    · simp only [hii, ↓reduceIte]
      unfold interCount1 rowOf2
      apply sumBase_congr; intro j
      exact sumBase_delta j (fun j' => if T (i, j) && T (i', j') then 1 else 0)
  rw [hwithin, hcross_eq]
  have hcross_le := offdiag_sumBase_le
    (fun i i' => interCount1 (rowOf2 T i) (rowOf2 T i'))
    (fun i => count1 (rowOf2 T i))
    (fun i i' => inter1_le_min (rowOf2 T i) (rowOf2 T i'))
  omega

/-- Presburger step from `H(1, 4)` to `H(2, 4)` for all subset sizes `s ≤ 6`. -/
private theorem iso_step_1_to_2 (a0 a1 a2 a3 : Nat)
    (hsum : a0 + a1 + a2 + a3 ≤ 6)
    (h0 : a0 ≤ 4) (h1 : a1 ≤ 4) (h2 : a2 ≤ 4) (h3 : a3 ≤ 4) :
    isoBound1 a0 + isoBound1 a1 + isoBound1 a2 + isoBound1 a3 +
      2 * crossMin4 a0 a1 a2 a3 ≤ isoBound3 (a0 + a1 + a2 + a3) := by
  unfold isoBound1 isoBound3 crossMin4 minNat
  grind (splits := 30)

/-- Exact 2D edge-isoperimetric bound for any subset `T` of `H(2, 4)` with `count2 T ≤ 6`. -/
theorem internalEdges2_isoperimetric_bound (T : Pair → Bool) (hs : count2 T ≤ 6) :
    internalEdges2 T ≤ isoBound3 (count2 T) := by
  have hslice := internalEdges2_slice_le T
  have hsum_eq :
      count1 (rowOf2 T 0) + count1 (rowOf2 T 1) + count1 (rowOf2 T 2) + count1 (rowOf2 T 3) = count2 T := by
    rfl
  have hstep := iso_step_1_to_2
    (count1 (rowOf2 T 0)) (count1 (rowOf2 T 1)) (count1 (rowOf2 T 2)) (count1 (rowOf2 T 3))
    (by omega) (count1_le_four _) (count1_le_four _) (count1_le_four _) (count1_le_four _)
  rw [hsum_eq] at hstep
  have hrows : sumBase (fun i => internalEdges1 (rowOf2 T i)) =
      isoBound1 (count1 (rowOf2 T 0)) + isoBound1 (count1 (rowOf2 T 1)) +
      isoBound1 (count1 (rowOf2 T 2)) + isoBound1 (count1 (rowOf2 T 3)) := by
    dsimp [sumBase]
    rw [internalEdges1_eq_isoBound1, internalEdges1_eq_isoBound1,
        internalEdges1_eq_isoBound1, internalEdges1_eq_isoBound1]
  rw [hrows] at hslice
  omega

/-- Pointwise Hamming-1 edge split in `H(3, 4)` into within-slice (`H(2, 4)`) and cross-slice edges. -/
private theorem edge3_split (S : Triplet → Bool) (u v : Triplet) :
    (if S u && S v && (hammingDist3 u v == 1) then 1 else 0) =
    (if u.1 = v.1 then (if S u && S v && (hammingDist2 (u.2.1, u.2.2) (v.2.1, v.2.2) == 1) then 1 else 0) else 0) +
    (if u.1 = v.1 then 0 else (if u.2.1 = v.2.1 then (if u.2.2 = v.2.2 then (if S u && S v then 1 else 0) else 0) else 0)) := by
  unfold hammingDist3 hammingDist2 neqNat
  by_cases h1 : u.1 = v.1 <;> by_cases h2 : u.2.1 = v.2.1 <;> by_cases h3 : u.2.2 = v.2.2 <;>
    simp only [h1, h2, h3, ↓reduceIte] <;> cases S u <;> cases S v <;> rfl

/-- Coordinate-1 slice projection of a 3D subset `S : Triplet → Bool`. -/
def sliceOf3 (S : Triplet → Bool) (i : Base) : Pair → Bool :=
  fun p => S (i, p.1, p.2)

/-- Exact 3D slice decomposition inequality for `H(3, 4)`. -/
theorem internalEdges3_slice_le (S : Triplet → Bool) :
    internalEdges3 S ≤
      sumBase (fun i => internalEdges2 (sliceOf3 S i)) +
      2 * crossMin4 (count2 (sliceOf3 S 0)) (count2 (sliceOf3 S 1))
                    (count2 (sliceOf3 S 2)) (count2 (sliceOf3 S 3)) := by
  unfold internalEdges3
  have hpt : ∀ u : Triplet,
      sumTriplet (fun v => if S u && S v && (hammingDist3 u v == 1) then 1 else 0) =
      sumTriplet (fun v => if u.1 = v.1 then (if S u && S v && (hammingDist2 (u.2.1, u.2.2) (v.2.1, v.2.2) == 1) then 1 else 0) else 0) +
      sumTriplet (fun v => if u.1 = v.1 then 0 else (if u.2.1 = v.2.1 then (if u.2.2 = v.2.2 then (if S u && S v then 1 else 0) else 0) else 0)) := by
    intro u
    rw [← sumTriplet_add]
    exact sumTriplet_congr _ _ (fun v => edge3_split S u v)
  rw [sumTriplet_congr _ _ hpt, sumTriplet_add]
  have hwithin :
      sumTriplet (fun u => sumTriplet (fun v =>
        if u.1 = v.1 then (if S u && S v && (hammingDist2 (u.2.1, u.2.2) (v.2.1, v.2.2) == 1) then 1 else 0) else 0)) =
      sumBase (fun i => internalEdges2 (sliceOf3 S i)) := by
    unfold sumTriplet internalEdges2 sumPair sliceOf3
    apply sumBase_congr; intro b1
    apply sumBase_congr; intro b2
    apply sumBase_congr; intro b3
    have hinner : ∀ c1 : Base,
        sumBase (fun c2 => sumBase (fun c3 =>
          if b1 = c1 then (if S (b1, b2, b3) && S (c1, c2, c3) && (hammingDist2 (b2, b3) (c2, c3) == 1) then 1 else 0) else 0)) =
        if b1 = c1 then sumBase (fun c2 => sumBase (fun c3 =>
          if S (b1, b2, b3) && S (c1, c2, c3) && (hammingDist2 (b2, b3) (c2, c3) == 1) then 1 else 0)) else 0 := by
      intro c1; by_cases h : b1 = c1 <;> simp [h, sumBase]
    dsimp only
    rw [sumBase_congr _ _ hinner]
    exact sumBase_delta b1 (fun c1 => sumBase (fun c2 => sumBase (fun c3 =>
      if S (b1, b2, b3) && S (c1, c2, c3) && (hammingDist2 (b2, b3) (c2, c3) == 1) then 1 else 0)))
  have htrip_eq_pair : ∀ f : Triplet → Nat,
      sumTriplet f = sumBase (fun i => sumPair (fun p => f (i, p.1, p.2))) := fun _ => rfl
  have hcross_eq :
      sumTriplet (fun u => sumTriplet (fun v =>
        if u.1 = v.1 then 0 else (if u.2.1 = v.2.1 then (if u.2.2 = v.2.2 then (if S u && S v then 1 else 0) else 0) else 0))) =
      sumBase (fun i => sumBase (fun i' =>
        if i = i' then 0 else interCount2 (sliceOf3 S i) (sliceOf3 S i'))) := by
    rw [htrip_eq_pair]
    apply sumBase_congr; intro i
    have hinner_pair : ∀ p : Pair,
        sumTriplet (fun v =>
          if i = v.1 then 0 else (if p.1 = v.2.1 then (if p.2 = v.2.2 then (if S (i, p.1, p.2) && S v then 1 else 0) else 0) else 0)) =
        sumBase (fun i' => sumPair (fun q =>
          if i = i' then 0 else (if p.1 = q.1 then (if p.2 = q.2 then (if S (i, p.1, p.2) && S (i', q.1, q.2) then 1 else 0) else 0) else 0))) :=
      fun _ => rfl
    rw [sumPair_congr _ _ hinner_pair]
    rw [sumPair_comm_base]
    apply sumBase_congr; intro i'
    by_cases hii : i = i'
    · simp [hii, sumPair, sumBase]
    · simp only [hii, ↓reduceIte]
      unfold interCount2 sliceOf3
      apply sumPair_congr; intro p
      exact sumPair_delta p (fun q => if S (i, p.1, p.2) && S (i', q.1, q.2) then 1 else 0)
  rw [hwithin, hcross_eq]
  have hcross_le := offdiag_sumBase_le
    (fun i i' => interCount2 (sliceOf3 S i) (sliceOf3 S i'))
    (fun i => count2 (sliceOf3 S i))
    (fun i i' => inter2_le_min (sliceOf3 S i) (sliceOf3 S i'))
  omega

/-- Presburger step from `H(2, 4)` to `H(3, 4)` for all subset sizes `s ≤ 6`. -/
private theorem iso_step_2_to_3 (r0 r1 r2 r3 : Nat) (hsum : r0 + r1 + r2 + r3 ≤ 6) :
    isoBound3 r0 + isoBound3 r1 + isoBound3 r2 + isoBound3 r3 +
      2 * crossMin4 r0 r1 r2 r3 ≤ isoBound3 (r0 + r1 + r2 + r3) := by
  unfold isoBound3 crossMin4 minNat
  grind (splits := 30)

/-- **Theorem 6a (Exact Edge-Isoperimetric Upper Bound in `H(3, 4)` for `s ≤ 6`):**
    For EVERY subset `S : Triplet → Bool` of size `countC3 S ≤ 6` in the 64-codon Hamming graph,
    `internalEdges3 S ≤ isoBound3 (countC3 S)`
    (`s=1 → 0`, `s=2 → 2`, `s=3 → 6`, `s=4 → 12`, `s=5 → 14`, `s=6 → 18`). -/
theorem internalEdges3_isoperimetric_bound (S : Triplet → Bool) (hs : countC3 S ≤ 6) :
    internalEdges3 S ≤ isoBound3 (countC3 S) := by
  have hslice := internalEdges3_slice_le S
  have hsum_eq :
      count2 (sliceOf3 S 0) + count2 (sliceOf3 S 1) + count2 (sliceOf3 S 2) + count2 (sliceOf3 S 3) = countC3 S :=
    rfl
  have hr0 : count2 (sliceOf3 S 0) ≤ 6 := by omega
  have hr1 : count2 (sliceOf3 S 1) ≤ 6 := by omega
  have hr2 : count2 (sliceOf3 S 2) ≤ 6 := by omega
  have hr3 : count2 (sliceOf3 S 3) ≤ 6 := by omega
  have hb0 := internalEdges2_isoperimetric_bound (sliceOf3 S 0) hr0
  have hb1 := internalEdges2_isoperimetric_bound (sliceOf3 S 1) hr1
  have hb2 := internalEdges2_isoperimetric_bound (sliceOf3 S 2) hr2
  have hb3 := internalEdges2_isoperimetric_bound (sliceOf3 S 3) hr3
  have hstep := iso_step_2_to_3
    (count2 (sliceOf3 S 0)) (count2 (sliceOf3 S 1)) (count2 (sliceOf3 S 2)) (count2 (sliceOf3 S 3)) (by omega)
  rw [hsum_eq] at hstep
  dsimp [sumBase] at hslice
  omega

-- ============================================================================
-- Section 8: Universal Bound Over All 21^64 Genetic Codes & Explicit SGC Audit
-- ============================================================================

/-- Finite sum `f 0 + f 1 + ... + f n` over `Nat`. -/
def sumUpTo (f : Nat → Nat) : Nat → Nat
  | 0     => f 0
  | n + 1 => sumUpTo f n + f (n + 1)

theorem sumUpTo_zero : ∀ n : Nat, sumUpTo (fun _ => 0) n = 0
  | 0     => rfl
  | n + 1 => by simp [sumUpTo, sumUpTo_zero n]

theorem sumUpTo_le (f g : Nat → Nat) (n : Nat) (h : ∀ k, k ≤ n → f k ≤ g k) :
    sumUpTo f n ≤ sumUpTo g n := by
  induction n with
  | zero => exact h 0 (Nat.le_refl 0)
  | succ n ih =>
    simp only [sumUpTo]
    have h1 := ih (fun k hk => h k (by omega))
    have h2 := h (n + 1) (Nat.le_refl _)
    omega

theorem sumUpTo_add (f g : Nat → Nat) (n : Nat) :
    sumUpTo (fun k => f k + g k) n = sumUpTo f n + sumUpTo g n := by
  induction n with
  | zero => simp [sumUpTo]
  | succ n ih => simp [sumUpTo, ih]; omega

theorem sumUpTo_congr (f g : Nat → Nat) (n : Nat) (h : ∀ k, k ≤ n → f k = g k) :
    sumUpTo f n = sumUpTo g n := by
  induction n with
  | zero => exact h 0 (Nat.le_refl 0)
  | succ n ih =>
    simp only [sumUpTo]
    rw [ih (fun k hk => h k (by omega)), h (n + 1) (Nat.le_refl _)]

/-- Indicator subset of codons assigned to label `k : Nat` by `code : Triplet → Fin 21`. -/
def codonClass (code : Triplet → Fin 21) (k : Nat) : Triplet → Bool :=
  fun t => (code t).val == k

/-- Standard Genetic Code class sizes for labels `0..19` (20 canonical amino acids) and `20` (`Stop`):
    `2×1` (`Met, Trp`), `9×2` (`Phe..Glu`), `1×3` (`Ile`), `5×4` (`Val..Gly`), `3×6` (`Leu, Ser, Arg`),
    plus `1×3` (`Stop` at `k = 20`). -/
def sgcClassSize : Nat → Nat
  | 0  => 1  -- Met
  | 1  => 1  -- Trp
  | 2  => 2  -- Phe
  | 3  => 2  -- Tyr
  | 4  => 2  -- Cys
  | 5  => 2  -- His
  | 6  => 2  -- Gln
  | 7  => 2  -- Asn
  | 8  => 2  -- Lys
  | 9  => 2  -- Asp
  | 10 => 2  -- Glu
  | 11 => 3  -- Ile
  | 12 => 4  -- Val
  | 13 => 4  -- Pro
  | 14 => 4  -- Thr
  | 15 => 4  -- Ala
  | 16 => 4  -- Gly
  | 17 => 6  -- Leu
  | 18 => 6  -- Ser
  | 19 => 6  -- Arg
  | 20 => 3  -- Stop
  | _  => 0

theorem sgcClassSize_le_six (k : Nat) : sgcClassSize k ≤ 6 := by
  unfold sgcClassSize
  split <;> omega

theorem sgc_class_sizes_sum_64 : sumUpTo sgcClassSize 20 = 64 := rfl
theorem sgc_sense_sizes_sum_61 : sumUpTo sgcClassSize 19 = 61 := rfl

/-- Sense-synonymous directed Hamming-1 edges (across the 20 amino-acid classes `k ∈ 0..19`). -/
def senseSynonymousEdges (code : Triplet → Fin 21) : Nat :=
  sumTriplet (fun u => sumTriplet (fun v =>
    if ((code u).val < 20) && ((code u).val == (code v).val) && (hammingDist3 u v == 1) then 1 else 0))

/-- All-21-label-preserving directed Hamming-1 edges (20 amino acids + pooled Stop class `k = 20`). -/
def all21SynonymousEdges (code : Triplet → Fin 21) : Nat :=
  sumTriplet (fun u => sumTriplet (fun v =>
    if ((code u).val == (code v).val) && (hammingDist3 u v == 1) then 1 else 0))

private theorem sumUpTo_delta_lt (m n : Nat) (hm : m ≤ n) :
    sumUpTo (fun k => if m == k then 1 else 0) n = 1 := by
  induction n with
  | zero =>
    have hm0 : m = 0 := by omega
    subst hm0; rfl
  | succ n ih =>
    by_cases hmn : m = n + 1
    · subst hmn
      have hzero : sumUpTo (fun k => if n + 1 == k then 1 else 0) n = 0 := by
        have hcongr : sumUpTo (fun k => if n + 1 == k then 1 else 0) n = sumUpTo (fun _ => 0) n := by
          apply sumUpTo_congr; intro k hk
          have hne : (n + 1 == k) = false := by simp; omega
          rw [hne]; rfl
        rw [hcongr, sumUpTo_zero]
      have hself : (n + 1 == n + 1) = true := by simp
      dsimp only [sumUpTo]
      rw [hzero, hself]; rfl
    · have hle : m ≤ n := by omega
      have hne : (m == n + 1) = false := by simp; omega
      dsimp only [sumUpTo]
      rw [ih hle, hne]; rfl

private theorem sumUpTo_comm_triplet (g : Nat → Triplet → Nat) (n : Nat) :
    sumUpTo (fun k => sumTriplet (fun u => g k u)) n =
    sumTriplet (fun u => sumUpTo (fun k => g k u) n) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [sumUpTo, ih, ← sumTriplet_add]

private theorem pointwise_class_sum_19 (a b : Nat) (e : Bool) :
    (if (decide (a < 20) && (a == b) && e) then 1 else 0) =
    sumUpTo (fun k => if (a == k) && (b == k) && e then 1 else 0) 19 := by
  cases e
  · have hz : sumUpTo (fun k => if (a == k) && (b == k) && false then 1 else 0) 19 =
        sumUpTo (fun _ => 0) 19 := by
      apply sumUpTo_congr; intro k _; cases (a == k) <;> cases (b == k) <;> rfl
    rw [hz, sumUpTo_zero]
    cases decide (a < 20) <;> cases (a == b) <;> rfl
  · by_cases hab : a = b
    · subst hab
      have hself : (a == a) = true := by simp
      by_cases hlt : a < 20
      · have hd : decide (a < 20) = true := decide_eq_true hlt
        rw [hd, hself]
        have hc : sumUpTo (fun k => if (a == k) && (a == k) && true then 1 else 0) 19 =
            sumUpTo (fun k => if a == k then 1 else 0) 19 := by
          apply sumUpTo_congr; intro k _; cases (a == k) <;> rfl
        rw [hc, sumUpTo_delta_lt a 19 (by omega)]; rfl
      · have hd : decide (a < 20) = false := decide_eq_false hlt
        rw [hd]
        have hc : sumUpTo (fun k => if (a == k) && (a == k) && true then 1 else 0) 19 =
            sumUpTo (fun _ => 0) 19 := by
          apply sumUpTo_congr; intro k hk
          have hne : (a == k) = false := by simp; omega
          rw [hne]; rfl
        rw [hc, sumUpTo_zero]; rfl
    · have hne_ab : (a == b) = false := by simp [hab]
      rw [hne_ab]
      have hc : sumUpTo (fun k => if (a == k) && (b == k) && true then 1 else 0) 19 =
          sumUpTo (fun _ => 0) 19 := by
        apply sumUpTo_congr; intro k _
        by_cases hak : a = k
        · subst hak
          have hbk : (b == a) = false := by simp; omega
          rw [hbk]; cases (a == a) <;> rfl
        · have hakf : (a == k) = false := by simp [hak]
          rw [hakf]; rfl
      rw [hc, sumUpTo_zero]
      cases decide (a < 20) <;> rfl

private theorem pointwise_class_sum_20 (a b : Nat) (ha : a ≤ 20) (e : Bool) :
    (if ((a == b) && e) then 1 else 0) =
    sumUpTo (fun k => if (a == k) && (b == k) && e then 1 else 0) 20 := by
  cases e
  · have hz : sumUpTo (fun k => if (a == k) && (b == k) && false then 1 else 0) 20 =
        sumUpTo (fun _ => 0) 20 := by
      apply sumUpTo_congr; intro k _; cases (a == k) <;> cases (b == k) <;> rfl
    rw [hz, sumUpTo_zero]
    cases (a == b) <;> rfl
  · by_cases hab : a = b
    · subst hab
      have hself : (a == a) = true := by simp
      rw [hself]
      have hc : sumUpTo (fun k => if (a == k) && (a == k) && true then 1 else 0) 20 =
          sumUpTo (fun k => if a == k then 1 else 0) 20 := by
        apply sumUpTo_congr; intro k _; cases (a == k) <;> rfl
      rw [hc, sumUpTo_delta_lt a 20 ha]; rfl
    · have hne_ab : (a == b) = false := by simp [hab]
      rw [hne_ab]
      have hc : sumUpTo (fun k => if (a == k) && (b == k) && true then 1 else 0) 20 =
          sumUpTo (fun _ => 0) 20 := by
        apply sumUpTo_congr; intro k _
        by_cases hak : a = k
        · subst hak
          have hbk : (b == a) = false := by simp; omega
          rw [hbk]; cases (a == a) <;> rfl
        · have hakf : (a == k) = false := by simp [hak]
          rw [hakf]; rfl
      rw [hc, sumUpTo_zero]; rfl

/-- Decomposition of `senseSynonymousEdges` into the sum of `internalEdges3` over `k ∈ 0..19`. -/
theorem senseSynonymousEdges_eq_class_sum (code : Triplet → Fin 21) :
    senseSynonymousEdges code = sumUpTo (fun k => internalEdges3 (codonClass code k)) 19 := by
  unfold senseSynonymousEdges internalEdges3 codonClass
  rw [sumUpTo_comm_triplet]
  apply sumTriplet_congr; intro u
  rw [sumUpTo_comm_triplet]
  apply sumTriplet_congr; intro v
  exact pointwise_class_sum_19 (code u).val (code v).val (hammingDist3 u v == 1)

/-- Decomposition of `all21SynonymousEdges` into the sum of `internalEdges3` over `k ∈ 0..20`. -/
theorem all21SynonymousEdges_eq_class_sum (code : Triplet → Fin 21) :
    all21SynonymousEdges code = sumUpTo (fun k => internalEdges3 (codonClass code k)) 20 := by
  unfold all21SynonymousEdges internalEdges3 codonClass
  rw [sumUpTo_comm_triplet]
  apply sumTriplet_congr; intro u
  rw [sumUpTo_comm_triplet]
  apply sumTriplet_congr; intro v
  exact pointwise_class_sum_20 (code u).val (code v).val (by have := (code u).isLt; omega) (hammingDist3 u v == 1)

/-- **Theorem 6b (Universal Deterministic Sense-Synonymous Ceiling Over All `21^64` Codes):**
    For EVERY genetic code `code : Triplet → Fin 21` matching the 20 amino-acid degeneracies
    of the Standard Genetic Code (`countC3 (codonClass code k) = sgcClassSize k` for `k ≤ 19`),
    `senseSynonymousEdges code ≤ 138` (leaving at least `438 / 576` non-synonymous/nonsense edges). -/
theorem universal_sgc_sense_synonymous_ceiling (code : Triplet → Fin 21)
    (hdeg : ∀ k, k ≤ 19 → countC3 (codonClass code k) = sgcClassSize k) :
    senseSynonymousEdges code ≤ 138 ∧ 576 - senseSynonymousEdges code ≥ 438 := by
  have hle : senseSynonymousEdges code ≤ 138 := by
    rw [senseSynonymousEdges_eq_class_sum]
    have hbound : sumUpTo (fun k => internalEdges3 (codonClass code k)) 19 ≤
        sumUpTo (fun k => isoBound3 (sgcClassSize k)) 19 := by
      apply sumUpTo_le; intro k hk
      have hsize := hdeg k hk
      have hs_le6 : countC3 (codonClass code k) ≤ 6 := by
        rw [hsize]; exact sgcClassSize_le_six k
      have hiso := internalEdges3_isoperimetric_bound (codonClass code k) hs_le6
      rw [hsize] at hiso
      exact hiso
    have hceil : sumUpTo (fun k => isoBound3 (sgcClassSize k)) 19 = 138 := rfl
    rw [hceil] at hbound
    exact hbound
  exact ⟨hle, by omega⟩

/-- **Theorem 6c (Universal Deterministic All-21-Label Ceiling Over All `21^64` Codes):**
    For EVERY genetic code `code : Triplet → Fin 21` matching all 21 class sizes (20 amino acids + Stop),
    `all21SynonymousEdges code ≤ 144` (`25.00%` exact global ceiling across `576` edges). -/
theorem universal_sgc_all21_ceiling (code : Triplet → Fin 21)
    (hdeg : ∀ k, k ≤ 20 → countC3 (codonClass code k) = sgcClassSize k) :
    all21SynonymousEdges code ≤ 144 ∧ 576 - all21SynonymousEdges code ≥ 432 := by
  have hle : all21SynonymousEdges code ≤ 144 := by
    rw [all21SynonymousEdges_eq_class_sum]
    have hbound : sumUpTo (fun k => internalEdges3 (codonClass code k)) 20 ≤
        sumUpTo (fun k => isoBound3 (sgcClassSize k)) 20 := by
      apply sumUpTo_le; intro k hk
      have hsize := hdeg k hk
      have hs_le6 : countC3 (codonClass code k) ≤ 6 := by
        rw [hsize]; exact sgcClassSize_le_six k
      have hiso := internalEdges3_isoperimetric_bound (codonClass code k) hs_le6
      rw [hsize] at hiso
      exact hiso
    have hceil : sumUpTo (fun k => isoBound3 (sgcClassSize k)) 20 = 144 := rfl
    rw [hceil] at hbound
    exact hbound
  exact ⟨hle, by omega⟩

/-- Explicit Standard Genetic Code (`0 = U`, `1 = C`, `2 = A`, `3 = G`) mapping `Triplet → Fin 21`. -/
def standardGeneticCode (t : Triplet) : Fin 21 :=
  match t.1.val, t.2.1.val, t.2.2.val with
  -- U-row (0)
  | 0, 0, 0 => 2  | 0, 0, 1 => 2   -- Phe (UUU, UUC)
  | 0, 0, _ => 17                   -- Leu (UUA, UUG)
  | 0, 1, _ => 18                   -- Ser (UCU, UCC, UCA, UCG)
  | 0, 2, 0 => 3  | 0, 2, 1 => 3   -- Tyr (UAU, UAC)
  | 0, 2, _ => 20                   -- Stop (UAA, UAG)
  | 0, 3, 0 => 4  | 0, 3, 1 => 4   -- Cys (UGU, UGC)
  | 0, 3, 2 => 20                   -- Stop (UGA)
  | 0, _, _ => 1                    -- Trp (UGG)
  -- C-row (1)
  | 1, 0, _ => 17                   -- Leu (CUU, CUC, CUA, CUG)
  | 1, 1, _ => 13                   -- Pro (CCU, CCC, CCA, CCG)
  | 1, 2, 0 => 5  | 1, 2, 1 => 5   -- His (CAU, CAC)
  | 1, 2, _ => 6                    -- Gln (CAA, CAG)
  | 1, _, _ => 19                   -- Arg (CGU, CGC, CGA, CGG)
  -- A-row (2)
  | 2, 0, 3 => 0                    -- Met (AUG)
  | 2, 0, _ => 11                   -- Ile (AUU, AUC, AUA)
  | 2, 1, _ => 14                   -- Thr (ACU, ACC, ACA, ACG)
  | 2, 2, 0 => 7  | 2, 2, 1 => 7   -- Asn (AAU, AAC)
  | 2, 2, _ => 8                    -- Lys (AAA, AAG)
  | 2, 3, 0 => 18 | 2, 3, 1 => 18  -- Ser (AGU, AGC)
  | 2, _, _ => 19                   -- Arg (AGA, AGG)
  -- G-row (3)
  | _, 0, _ => 12                   -- Val (GUU, GUC, GUA, GUG)
  | _, 1, _ => 15                   -- Ala (GCU, GCC, GCA, GCG)
  | _, 2, 0 => 9  | _, 2, 1 => 9   -- Asp (GAU, GAC)
  | _, 2, _ => 10                   -- Glu (GAA, GAG)
  | _, _, _ => 16                   -- Gly (GGU, GGC, GGA, GGG)

/-- Exact verification that `standardGeneticCode` matches `sgcClassSize` on every class `0..20`. -/
theorem sgc_matches_degeneracies :
    ∀ k, k ≤ 20 → countC3 (codonClass standardGeneticCode k) = sgcClassSize k := by
  intro k hk
  match k with
  | 0  => rfl | 1  => rfl | 2  => rfl | 3  => rfl | 4  => rfl
  | 5  => rfl | 6  => rfl | 7  => rfl | 8  => rfl | 9  => rfl
  | 10 => rfl | 11 => rfl | 12 => rfl | 13 => rfl | 14 => rfl
  | 15 => rfl | 16 => rfl | 17 => rfl | 18 => rfl | 19 => rfl
  | 20 => rfl
  | n + 21 => omega

/-- **Theorem 6d (Exact Standard Genetic Code Synonymous Counts vs Global Isoperimetric Ceiling):**
    The explicit Standard Genetic Code achieves `134 / 576` sense-synonymous directed edges
    (`97.10%` of the universal `138` ceiling; deficit `4` solely from split Serine `UCN`/`AGY`)
    and `138 / 576` all-21-label directed edges (`95.83%` of the universal `144` ceiling). -/
theorem sgc_exact_synonymous_counts :
    senseSynonymousEdges standardGeneticCode = 134 ∧
      all21SynonymousEdges standardGeneticCode = 138 ∧
      internalEdges3 (codonClass standardGeneticCode 18) = 14 ∧
      internalEdges3 (codonClass standardGeneticCode 20) = 4 := by
  exact ⟨rfl, rfl, rfl, rfl⟩

-- ============================================================================
-- Section 9: Theorems 7 & 8 — Synonymous Slippery-Motif Breaking &
--            Two-Checkpoint Anticodon-Neck + EF-G Pawl Translocation Bounds
-- ============================================================================

/-- Exponent addition law on `Rat`: `x^(a + b) = x^a * x^b`. -/
theorem ratPow_add (x : Rat) : ∀ (a b : Nat), ratPow x (a + b) = ratPow x a * ratPow x b
  | 0,     b => by simp only [Nat.zero_add, ratPow, Rat.one_mul]
  | a + 1, b => by
    have hstep : (a + 1) + b = (a + b) + 1 := by omega
    rw [hstep]
    simp only [ratPow, ratPow_add x a b, Rat.mul_assoc]

/-- Heterogeneous ORF in-frame retention across `L_slip` high-slippage motifs (`q_hi`)
    and `L_safe` regular quadruplet codons (`q_lo`). -/
def heterogeneousRetention (q_hi q_lo : Rat) (L_slip L_safe : Nat) : Rat :=
  ratPow (1 - q_hi) L_slip * ratPow (1 - q_lo) L_safe

/-- **Theorem 7 (`heterogeneous_slippery_motif_recoding_rescue`):**
    Partitioning an `L`-codon ORF (`L = L_slip + L_safe`) into `L_slip ≥ 1` slippery
    homopolymer windows (`q_hi`) and `L_safe` regular windows (`q_lo`, `0 ≤ q_lo < q_hi ≤ 1`),
    100%-amino-acid-preserving synonymous motif breaking (`L_slip → 0`, total length preserved)
    strictly increases full-length in-frame retention:
      `(1 - q_hi)^L_slip * (1 - q_lo)^L_safe < (1 - q_lo)^(L_slip + L_safe)`,
    and satisfies the explicit linear lower bound `1 - (L_slip + L_safe) * q_lo`. -/
theorem heterogeneous_slippery_motif_recoding_rescue (q_hi q_lo : Rat) (L_slip L_safe : Nat)
    (_hq_lo0 : 0 ≤ q_lo) (hlt : q_lo < q_hi) (hq_hi1 : q_hi ≤ 1) (hL_slip : 1 ≤ L_slip) :
    heterogeneousRetention q_hi q_lo L_slip L_safe < ratPow (1 - q_lo) (L_slip + L_safe) ∧
      1 - ((L_slip + L_safe : Nat) : Rat) * q_lo ≤ ratPow (1 - q_lo) (L_slip + L_safe) := by
  unfold heterogeneousRetention
  have h1mhi_nn : 0 ≤ 1 - q_hi := by grind
  have hbase_lt : 1 - q_hi < 1 - q_lo := by grind
  have h1mlo_pos : 0 < 1 - q_lo := by grind
  have hpow_slip_lt : ratPow (1 - q_hi) L_slip < ratPow (1 - q_lo) L_slip :=
    ratPow_strict_mono h1mhi_nn hbase_lt hL_slip
  have hpow_safe_pos : 0 < ratPow (1 - q_lo) L_safe := ratPow_pos h1mlo_pos L_safe
  have hmul_lt :
      ratPow (1 - q_hi) L_slip * ratPow (1 - q_lo) L_safe <
      ratPow (1 - q_lo) L_slip * ratPow (1 - q_lo) L_safe :=
    Rat.mul_lt_mul_of_pos_right hpow_slip_lt hpow_safe_pos
  rw [← ratPow_add (1 - q_lo) L_slip L_safe] at hmul_lt
  have hx_ge : (-1 : Rat) ≤ -q_lo := by grind
  have hbern := bernoulli_rat (-q_lo) hx_ge (L_slip + L_safe)
  have heq1 : 1 + (-q_lo) = 1 - q_lo := by grind
  have heq2 :
      1 + ((L_slip + L_safe : Nat) : Rat) * (-q_lo) =
      1 - ((L_slip + L_safe : Nat) : Rat) * q_lo := by
    rw [Rat.mul_neg]; grind
  rw [heq1, heq2] at hbern
  exact ⟨hmul_lt, hbern⟩

/-- Feed-forward steric rectification 2-checkpoint slippage (`delta_loop * delta_pawl`). -/
def qEffRectify (delta_loop delta_pawl : Rat) : Rat :=
  delta_loop * delta_pawl

/-- Markov pre-translocation recycle 2-checkpoint slippage:
    `(delta_loop * delta_pawl) / (1 - delta_loop * (1 - delta_pawl))`. -/
def qEffRecycle (delta_loop delta_pawl : Rat) : Rat :=
  (delta_loop * delta_pawl) / (1 - delta_loop * (1 - delta_pawl))

/-- Hopfield kinetic-proofreading odds form `(eta_loop * delta_pawl) / (1 + eta_loop * delta_pawl)`
    where `eta_loop = k_slip / k_frame = delta_loop / (1 - delta_loop)`. -/
def qEffHopfieldOdds (eta_loop delta_pawl : Rat) : Rat :=
  (eta_loop * delta_pawl) / (1 + eta_loop * delta_pawl)

/-- **Theorem 8a (`efg_pawl_twostage_translocation_slippage_bound`):**
    For two-checkpoint translocation combining anticodon-loop `32–38` neck framing
    (`0 < delta_loop < 1`) and EF-G Domain IV / 16S `C1397–A1503` pawl gating (`0 < delta_pawl < 1`):
    (1) `qEffRecycle` strictly suppresses slippage below single-stage framing (`qEffRecycle < delta_loop`),
    (2) `qEffRectify = delta_loop * delta_pawl < qEffRecycle ≤ (delta_loop * delta_pawl) / (1 - delta_loop)`, and
    (3) in Hopfield rate-ratio odds `eta_loop > 0`, `qEffHopfieldOdds eta_loop delta_pawl ≤ eta_loop * delta_pawl`. -/
theorem efg_pawl_twostage_translocation_slippage_bound
    (delta_loop delta_pawl eta_loop : Rat)
    (hl0 : 0 < delta_loop) (hl1 : delta_loop < 1)
    (hp0 : 0 < delta_pawl) (hp1 : delta_pawl < 1)
    (heta : 0 < eta_loop) :
    qEffRecycle delta_loop delta_pawl < delta_loop ∧
      qEffRectify delta_loop delta_pawl < qEffRecycle delta_loop delta_pawl ∧
      qEffRecycle delta_loop delta_pawl ≤ (delta_loop * delta_pawl) / (1 - delta_loop) ∧
      qEffHopfieldOdds eta_loop delta_pawl ≤ eta_loop * delta_pawl := by
  unfold qEffRecycle qEffRectify qEffHopfieldOdds
  have h1ml_pos : 0 < 1 - delta_loop := by grind
  have h1ml_ne : 1 - delta_loop ≠ 0 := Rat.ne_of_gt h1ml_pos
  have h1ml_inv_pos : 0 < (1 - delta_loop)⁻¹ := Rat.inv_pos.mpr h1ml_pos
  have h1mp_pos : 0 < 1 - delta_pawl := by grind
  have hnum_pos : 0 < delta_loop * delta_pawl := Rat.mul_pos hl0 hp0
  have hprod_pos : 0 < delta_loop * (1 - delta_pawl) := Rat.mul_pos hl0 h1mp_pos
  have hden_eq : 1 - delta_loop * (1 - delta_pawl) = (1 - delta_loop) + delta_loop * delta_pawl := by
    have hsub : 1 - delta_pawl = 1 + (-delta_pawl) := by grind
    rw [hsub, Rat.mul_add, Rat.mul_one, Rat.mul_neg]
    grind
  have hden_pos : 0 < 1 - delta_loop * (1 - delta_pawl) := by grind
  have hden_ne : 1 - delta_loop * (1 - delta_pawl) ≠ 0 := Rat.ne_of_gt hden_pos
  have hden_inv_pos : 0 < (1 - delta_loop * (1 - delta_pawl))⁻¹ := Rat.inv_pos.mpr hden_pos
  have hden_lt1 : 1 - delta_loop * (1 - delta_pawl) < 1 := by grind

  -- (1) qEffRecycle < delta_loop
  have h_lt_loop : (delta_loop * delta_pawl) / (1 - delta_loop * (1 - delta_pawl)) < delta_loop := by
    have hp_lt_den : delta_pawl < 1 - delta_loop * (1 - delta_pawl) := by
      have hdiff : (1 - delta_loop * (1 - delta_pawl)) - delta_pawl =
          (1 - delta_loop) * (1 - delta_pawl) := by
        have hs1 : 1 - delta_loop = 1 + (-delta_loop) := by grind
        rw [hs1, Rat.add_mul, Rat.one_mul, Rat.neg_mul]
        grind
      have hdiff_pos : 0 < (1 - delta_loop) * (1 - delta_pawl) := Rat.mul_pos h1ml_pos h1mp_pos
      grind
    have hm1 : delta_loop * delta_pawl < delta_loop * (1 - delta_loop * (1 - delta_pawl)) :=
      Rat.mul_lt_mul_of_pos_left hp_lt_den hl0
    have hm2 := Rat.mul_lt_mul_of_pos_right hm1 hden_inv_pos
    rw [Rat.mul_assoc delta_loop (1 - delta_loop * (1 - delta_pawl)) _,
        Rat.mul_inv_cancel _ hden_ne, Rat.mul_one, ← Rat.div_def] at hm2
    exact hm2

  -- (2a) delta_loop * delta_pawl < qEffRecycle (exact recycle amplification over feed-forward product)
  have h_gt_rect : delta_loop * delta_pawl < (delta_loop * delta_pawl) / (1 - delta_loop * (1 - delta_pawl)) := by
    have hm1 : (delta_loop * delta_pawl) * (1 - delta_loop * (1 - delta_pawl)) < (delta_loop * delta_pawl) * 1 :=
      Rat.mul_lt_mul_of_pos_left hden_lt1 hnum_pos
    rw [Rat.mul_one] at hm1
    have hm2 := Rat.mul_lt_mul_of_pos_right hm1 hden_inv_pos
    rw [Rat.mul_assoc, Rat.mul_inv_cancel _ hden_ne, Rat.mul_one, ← Rat.div_def] at hm2
    exact hm2

  -- (2b) qEffRecycle ≤ (delta_loop * delta_pawl) / (1 - delta_loop) since 1 - delta_loop ≤ den
  have h_le_upper : (delta_loop * delta_pawl) / (1 - delta_loop * (1 - delta_pawl)) ≤
      (delta_loop * delta_pawl) / (1 - delta_loop) := by
    have hden_ge : 1 - delta_loop ≤ 1 - delta_loop * (1 - delta_pawl) := by grind
    have hm1 : (delta_loop * delta_pawl) * (1 - delta_loop) ≤
        (delta_loop * delta_pawl) * (1 - delta_loop * (1 - delta_pawl)) :=
      Rat.mul_le_mul_of_nonneg_left hden_ge (rat_le_of_lt hnum_pos)
    have hboth_inv_nn : 0 ≤ (1 - delta_loop * (1 - delta_pawl))⁻¹ * (1 - delta_loop)⁻¹ :=
      Rat.mul_nonneg (rat_le_of_lt hden_inv_pos) (rat_le_of_lt h1ml_inv_pos)
    have hm2 := Rat.mul_le_mul_of_nonneg_right hm1 hboth_inv_nn
    have hlhs : ((delta_loop * delta_pawl) * (1 - delta_loop)) *
        ((1 - delta_loop * (1 - delta_pawl))⁻¹ * (1 - delta_loop)⁻¹) =
        (delta_loop * delta_pawl) / (1 - delta_loop * (1 - delta_pawl)) := by
      rw [Rat.mul_comm (1 - delta_loop * (1 - delta_pawl))⁻¹ (1 - delta_loop)⁻¹]
      rw [Rat.mul_assoc (delta_loop * delta_pawl) (1 - delta_loop)]
      rw [← Rat.mul_assoc (1 - delta_loop) (1 - delta_loop)⁻¹]
      rw [Rat.mul_inv_cancel _ h1ml_ne, Rat.one_mul, ← Rat.div_def]
    have hrhs : ((delta_loop * delta_pawl) * (1 - delta_loop * (1 - delta_pawl))) *
        ((1 - delta_loop * (1 - delta_pawl))⁻¹ * (1 - delta_loop)⁻¹) =
        (delta_loop * delta_pawl) / (1 - delta_loop) := by
      rw [Rat.mul_assoc (delta_loop * delta_pawl) (1 - delta_loop * (1 - delta_pawl))]
      rw [← Rat.mul_assoc (1 - delta_loop * (1 - delta_pawl)) (1 - delta_loop * (1 - delta_pawl))⁻¹]
      rw [Rat.mul_inv_cancel _ hden_ne, Rat.one_mul, ← Rat.div_def]
    rw [hlhs, hrhs] at hm2
    exact hm2

  -- (3) Hopfield odds product bound: (eta_loop * delta_pawl) / (1 + eta_loop * delta_pawl) ≤ eta_loop * delta_pawl
  have h_hopfield : (eta_loop * delta_pawl) / (1 + eta_loop * delta_pawl) ≤ eta_loop * delta_pawl := by
    have hprod_ep : 0 < eta_loop * delta_pawl := Rat.mul_pos heta hp0
    have hden_ep : 1 ≤ 1 + eta_loop * delta_pawl := by grind
    have hden_ep_pos : 0 < 1 + eta_loop * delta_pawl := by grind
    have hden_ep_ne : 1 + eta_loop * delta_pawl ≠ 0 := Rat.ne_of_gt hden_ep_pos
    have hden_ep_inv : 0 ≤ (1 + eta_loop * delta_pawl)⁻¹ := rat_le_of_lt (Rat.inv_pos.mpr hden_ep_pos)
    have hm1 : (eta_loop * delta_pawl) * 1 ≤ (eta_loop * delta_pawl) * (1 + eta_loop * delta_pawl) :=
      Rat.mul_le_mul_of_nonneg_left hden_ep (rat_le_of_lt hprod_ep)
    rw [Rat.mul_one] at hm1
    have hm2 := Rat.mul_le_mul_of_nonneg_right hm1 hden_ep_inv
    rw [Rat.mul_assoc (eta_loop * delta_pawl) (1 + eta_loop * delta_pawl) _,
        Rat.mul_inv_cancel _ hden_ep_ne, Rat.mul_one, ← Rat.div_def] at hm2
    exact hm2

  exact ⟨h_lt_loop, h_gt_rect, h_le_upper, h_hopfield⟩

private theorem rat_inv_lt_inv_of_pos {b c : Rat} (hb : 0 < b) (hbc : b < c) :
    (1 : Rat) / c < 1 / b := by
  have hc : 0 < c := by grind
  have hb0 : b ≠ 0 := Rat.ne_of_gt hb
  have hc0 : c ≠ 0 := Rat.ne_of_gt hc
  have hinv_b : 0 < b⁻¹ := Rat.inv_pos.mpr hb
  have hinv_c : 0 < c⁻¹ := Rat.inv_pos.mpr hc
  have hm := Rat.mul_lt_mul_of_pos_right hbc (Rat.mul_pos hinv_b hinv_c)
  have hl : b * (b⁻¹ * c⁻¹) = 1 / c := by
    rw [← Rat.mul_assoc, Rat.mul_inv_cancel b hb0, ← Rat.div_def]
  have hr : c * (b⁻¹ * c⁻¹) = 1 / b := by
    rw [Rat.mul_comm b⁻¹ c⁻¹, ← Rat.mul_assoc, Rat.mul_inv_cancel c hc0, ← Rat.div_def]
  rw [hl, hr] at hm
  exact hm

/-- **Theorem 8b (`efg_pawl_sub_5e4_certification`):**
    Modest two-checkpoint gating (`delta_loop ≤ 1/50 = 2e-2` and `delta_pawl ≤ 1/50 = 2e-2`)
    certifies `qEffRectify ≤ 1/2500 = 4e-4 < 5e-4` AND `qEffRecycle ≤ 1/2451 < 1/2000 = 5e-4`
    without requiring a single prohibitive high-energy barrier. -/
theorem efg_pawl_sub_5e4_certification (delta_loop delta_pawl : Rat)
    (hl0 : 0 ≤ delta_loop) (hl_cap : delta_loop ≤ 1 / 50)
    (hp0 : 0 ≤ delta_pawl) (hp_cap : delta_pawl ≤ 1 / 50) :
    qEffRectify delta_loop delta_pawl ≤ 1 / 2500 ∧
      (1 : Rat) / 2500 < 1 / 2000 ∧
      qEffRecycle delta_loop delta_pawl ≤ 1 / 2451 ∧
      (1 : Rat) / 2451 < 1 / 2000 := by
  unfold qEffRectify qEffRecycle
  have h50_pos : (0 : Rat) < 50 := by grind
  have h50_ne : (50 : Rat) ≠ 0 := Rat.ne_of_gt h50_pos
  have h2500_pos : (0 : Rat) < 2500 := by grind
  have h2500_ne : (2500 : Rat) ≠ 0 := Rat.ne_of_gt h2500_pos
  have h2451_pos : (0 : Rat) < 2451 := by grind
  have h2451_ne : (2451 : Rat) ≠ 0 := Rat.ne_of_gt h2451_pos
  have h2000_pos : (0 : Rat) < 2000 := by grind

  -- Clear denominators: hl_cap -> 50 * delta_loop ≤ 1; hp_cap -> 50 * delta_pawl ≤ 1
  have h50_dl : delta_loop * 50 ≤ 1 := by
    have hm := Rat.mul_le_mul_of_nonneg_right hl_cap (rat_le_of_lt h50_pos)
    rw [Rat.div_def, Rat.one_mul, Rat.inv_mul_cancel _ h50_ne] at hm
    exact hm
  have h50_dp : delta_pawl * 50 ≤ 1 := by
    have hm := Rat.mul_le_mul_of_nonneg_right hp_cap (rat_le_of_lt h50_pos)
    rw [Rat.div_def, Rat.one_mul, Rat.inv_mul_cancel _ h50_ne] at hm
    exact hm

  have h2500_prod : (delta_loop * delta_pawl) * 2500 ≤ 1 := by
    have h1 : (delta_loop * 50) * (delta_pawl * 50) ≤ 1 * (delta_pawl * 50) :=
      Rat.mul_le_mul_of_nonneg_right h50_dl (Rat.mul_nonneg hp0 (rat_le_of_lt h50_pos))
    have h2 : 1 * (delta_pawl * 50) ≤ 1 := by rw [Rat.one_mul]; exact h50_dp
    have hrew : (delta_loop * 50) * (delta_pawl * 50) = (delta_loop * delta_pawl) * 2500 := by
      have hc : (50 : Rat) * 50 = 2500 := by grind
      rw [Rat.mul_assoc delta_loop 50 (delta_pawl * 50)]
      rw [← Rat.mul_assoc 50 delta_pawl 50, Rat.mul_comm 50 delta_pawl, Rat.mul_assoc delta_pawl 50 50, hc]
      rw [← Rat.mul_assoc delta_loop delta_pawl 2500]
    grind

  have h2500_inv_nn : 0 ≤ (2500 : Rat)⁻¹ := rat_le_of_lt (Rat.inv_pos.mpr h2500_pos)
  have hrect_le : delta_loop * delta_pawl ≤ 1 / 2500 := by
    have hm := Rat.mul_le_mul_of_nonneg_right h2500_prod h2500_inv_nn
    rw [Rat.mul_assoc, Rat.mul_inv_cancel _ h2500_ne, Rat.mul_one, ← Rat.div_def] at hm
    exact hm

  -- Show (delta_loop * delta_pawl) * 2451 ≤ 1 - delta_loop * (1 - delta_pawl)
  -- Multiply by 50: 50 * ((delta_loop * delta_pawl) * 2450) = ((delta_loop * delta_pawl) * 2500) * 49 ≤ 49,
  -- and 50 * (1 - delta_loop) = 50 - delta_loop * 50 ≥ 49!
  have h49_le : (delta_loop * delta_pawl) * 2450 * 50 ≤ 49 := by
    have hrew : (delta_loop * delta_pawl) * 2450 * 50 = ((delta_loop * delta_pawl) * 2500) * 49 := by
      have hc : (2450 : Rat) * 50 = 2500 * 49 := by grind
      rw [Rat.mul_assoc (delta_loop * delta_pawl) 2450 50, hc, ← Rat.mul_assoc]
    rw [hrew]
    have hm := Rat.mul_le_mul_of_nonneg_right h2500_prod (by grind : (0 : Rat) ≤ 49)
    rw [Rat.one_mul] at hm; exact hm

  have h50_inv_nn : 0 ≤ (50 : Rat)⁻¹ := rat_le_of_lt (Rat.inv_pos.mpr h50_pos)
  have h2450_le_1ml : (delta_loop * delta_pawl) * 2450 ≤ 1 - delta_loop := by
    have h1 : (1 - delta_loop) * 50 = 50 - delta_loop * 50 := by
      have hs : 1 - delta_loop = 1 + (-delta_loop) := by grind
      rw [hs, Rat.add_mul, Rat.one_mul, Rat.neg_mul]; grind
    have h49_ge : (49 : Rat) ≤ (1 - delta_loop) * 50 := by grind
    have hcomb : (delta_loop * delta_pawl) * 2450 * 50 ≤ (1 - delta_loop) * 50 := by grind
    have hm := Rat.mul_le_mul_of_nonneg_right hcomb h50_inv_nn
    rw [Rat.mul_assoc ((delta_loop * delta_pawl) * 2450) 50 _, Rat.mul_assoc (1 - delta_loop) 50 _,
        Rat.mul_inv_cancel _ h50_ne, Rat.mul_one, Rat.mul_one] at hm
    exact hm

  have hden_expand : 1 - delta_loop * (1 - delta_pawl) = (1 - delta_loop) + delta_loop * delta_pawl := by
    have hsub : 1 - delta_pawl = 1 + (-delta_pawl) := by grind
    rw [hsub, Rat.mul_add, Rat.mul_one, Rat.mul_neg]; grind
  have h2451_split : (delta_loop * delta_pawl) * 2451 =
      (delta_loop * delta_pawl) * 2450 + delta_loop * delta_pawl := by
    have hc : (2451 : Rat) = 2450 + 1 := by grind
    rw [hc, Rat.mul_add, Rat.mul_one]
  have hkey : (delta_loop * delta_pawl) * 2451 ≤ 1 - delta_loop * (1 - delta_pawl) := by grind

  have hden_pos : 0 < 1 - delta_loop * (1 - delta_pawl) := by
    have hnn : 0 ≤ delta_loop * delta_pawl := Rat.mul_nonneg hl0 hp0
    have h1ml_pos : 0 < 1 - delta_loop := by
      have : delta_loop * 50 < 50 := by grind
      have hm := Rat.mul_lt_mul_of_pos_right this (Rat.inv_pos.mpr h50_pos)
      rw [Rat.mul_assoc, Rat.mul_inv_cancel _ h50_ne, Rat.mul_one] at hm
      grind
    grind
  have hden_ne : 1 - delta_loop * (1 - delta_pawl) ≠ 0 := Rat.ne_of_gt hden_pos
  have hden_inv_nn : 0 ≤ (1 - delta_loop * (1 - delta_pawl))⁻¹ := rat_le_of_lt (Rat.inv_pos.mpr hden_pos)
  have h2451_inv_nn : 0 ≤ (2451 : Rat)⁻¹ := rat_le_of_lt (Rat.inv_pos.mpr h2451_pos)

  have hrec_le : (delta_loop * delta_pawl) / (1 - delta_loop * (1 - delta_pawl)) ≤ 1 / 2451 := by
    have hm1 := Rat.mul_le_mul_of_nonneg_right hkey h2451_inv_nn
    rw [Rat.mul_assoc (delta_loop * delta_pawl) 2451 _, Rat.mul_inv_cancel _ h2451_ne, Rat.mul_one] at hm1
    have hm2 := Rat.mul_le_mul_of_nonneg_right hm1 hden_inv_nn
    have hrhs : (1 - delta_loop * (1 - delta_pawl)) * (2451 : Rat)⁻¹ * (1 - delta_loop * (1 - delta_pawl))⁻¹ =
        1 / 2451 := by
      rw [Rat.mul_comm (1 - delta_loop * (1 - delta_pawl)) (2451 : Rat)⁻¹]
      rw [Rat.mul_assoc (2451 : Rat)⁻¹ _ _, Rat.mul_inv_cancel _ hden_ne, Rat.mul_one, Rat.div_def 1 2451, Rat.one_mul]
    rw [hrhs, ← Rat.div_def] at hm2
    exact hm2

  exact ⟨
    hrect_le,
    rat_inv_lt_inv_of_pos h2000_pos (by grind : (2000 : Rat) < 2500),
    hrec_le,
    rat_inv_lt_inv_of_pos h2000_pos (by grind : (2000 : Rat) < 2451)
  ⟩


end QuadrupletHammingCodeBounds
