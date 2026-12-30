import Std

/-!
Tier 2 · Conditional contact fate under a fixed future drive.

Use one positive integer H for a full unit of engulfment progress. Each
signed increment represents the time-integrated drive divided by the
full-drive time, in the same integer units. Any finite rational path can
use a common denominator. The result is exact for these inputs. It does
not bound the numerical error of the solver that produces the increments.

The upper boundary is absorbing by construction. Until it is reached,
the specified increments must be independent of initial progress. A new
future input or a different contact history needs a fresh sequence.
-/

namespace Barrier

/-- Reflected at zero, absorbed at H, including equality. -/
def step (H z d : Int) : Int :=
  if H ≤ z then H else min H (max 0 (z + d))

def run (H z : Int) (ds : List Int) : Int :=
  ds.foldl (step H) z

theorem step_bounds (H z d : Int) (hH : 0 < H) :
    0 ≤ step H z d ∧ step H z d ≤ H := by
  unfold step
  split <;> omega

theorem run_bounds (H z : Int) (ds : List Int)
    (hH : 0 < H) (hz : 0 ≤ z) (hu : z ≤ H) :
    0 ≤ run H z ds ∧ run H z ds ≤ H := by
  induction ds generalizing z with
  | nil => exact ⟨hz, hu⟩
  | cons d ds ih =>
    obtain ⟨lo, hi⟩ := step_bounds H z d hH
    exact ih _ lo hi

theorem run_append (H z : Int) (xs ys : List Int) :
    run H z (xs ++ ys) = run H (run H z xs) ys := by
  exact List.foldl_append

theorem absorbed (H : Int) (ds : List Int) : run H H ds = H := by
  induction ds with
  | nil => rfl
  | cons d ds ih =>
    change run H (step H H d) ds = H
    simpa [step] using ih

theorem irreversible (H z : Int) (xs ys : List Int) (hit : run H z xs = H) :
    run H z (xs ++ ys) = H := by
  rw [run_append, hit, absorbed]

theorem ordered_initial_states (H a b : Int) (ds : List Int) (h : a ≤ b) :
    run H a ds ≤ run H b ds := by
  induction ds generalizing a b with
  | nil => exact h
  | cons d ds ih =>
    apply ih (step H a d) (step H b d)
    unfold step
    split <;> split <;> omega

/-- Largest sum from time zero, including the empty prefix. -/
def gain : List Int → Int
  | [] => 0
  | d :: ds => max 0 (d + gain ds)

/-- Largest rise from any earlier time, including a zero-length rise. -/
def rise : List Int → Int
  | [] => 0
  | d :: ds => max (gain (d :: ds)) (rise ds)

/-- Smallest initial progress that forces absorption on the given path. -/
def boundary (H : Int) (ds : List Int) : Int :=
  if H ≤ rise ds then 0 else H - gain ds

theorem extrema_order (ds : List Int) : 0 ≤ gain ds ∧ gain ds ≤ rise ds := by
  cases ds with
  | nil => simp [gain, rise]
  | cons d ds =>
    rw [rise, gain]
    omega

/-- An empty prefix or subinterval is allowed in both witnesses. -/
theorem prefix_witness (ds : List Int) (t : Int) :
    t ≤ gain ds ↔ ∃ xs ys, ds = xs ++ ys ∧ t ≤ xs.sum := by
  induction ds generalizing t with
  | nil =>
    simp [gain]
  | cons d ds ih =>
    rw [gain]
    constructor
    · intro h
      by_cases h0 : t ≤ 0
      · exact ⟨[], d :: ds, rfl, h0⟩
      · obtain ⟨xs, ys, eq, ok⟩ := (ih (t - d)).mp (by omega)
        refine ⟨d :: xs, ys, ?_, ?_⟩
        · rw [List.cons_append, ← eq]
        · rw [List.sum_cons]
          omega
    · rintro ⟨xs, ys, eq, ok⟩
      cases xs with
      | nil =>
        change t ≤ 0 at ok
        omega
      | cons x xs =>
        rw [List.cons_append] at eq
        obtain ⟨rfl, e⟩ := List.cons.inj eq
        rw [List.sum_cons] at ok
        have h := (ih xs.sum).mpr ⟨xs, ys, e, by omega⟩
        omega

theorem interval_witness (ds : List Int) (t : Int) :
    t ≤ rise ds ↔ ∃ xs ys zs, ds = xs ++ (ys ++ zs) ∧ t ≤ ys.sum := by
  induction ds with
  | nil =>
    simp [rise, and_assoc]
  | cons d ds ih =>
    rw [rise]
    constructor
    · intro h
      by_cases h0 : t ≤ gain (d :: ds)
      · obtain ⟨ys, zs, eq, ok⟩ := (prefix_witness _ _).mp h0
        exact ⟨[], ys, zs, eq, ok⟩
      · obtain ⟨xs, ys, zs, eq, ok⟩ := ih.mp (by omega)
        exact ⟨d :: xs, ys, zs, by rw [List.cons_append, ← eq], ok⟩
    · rintro ⟨xs, ys, zs, eq, ok⟩
      cases xs with
      | nil =>
        have h := (prefix_witness (d :: ds) t).mpr ⟨ys, zs, eq, ok⟩
        omega
      | cons x xs =>
        rw [List.cons_append] at eq
        have h := ih.mpr ⟨xs, ys, zs, (List.cons.inj eq).2, ok⟩
        omega

/-- Either a prefix spends the initial margin or a later rise alone
reaches the ceiling. This includes a reset to zero between excursions. -/
theorem passage_iff (H z : Int) (ds : List Int) (hH : 0 < H) (hz : 0 ≤ z) :
    H ≤ run H z ds ↔ H ≤ z + gain ds ∨ H ≤ rise ds := by
  induction ds generalizing z with
  | nil =>
    change H ≤ z ↔ H ≤ z + 0 ∨ H ≤ 0
    omega
  | cons d ds ih =>
    change H ≤ run H (step H z d) ds ↔ _
    rw [ih _ (step_bounds H z d hH).1, rise, gain]
    obtain ⟨hg, hr⟩ := extrema_order ds
    unfold step
    split <;> omega

/- The forward scan computes exactly the same extrema as the witnesses.
Its fields are the running sum, running minimum, maximum sum, and maximum
rise above the running minimum. All scans include the origin. -/
structure Scan where
  total : Int
  low : Int
  peak : Int
  draw : Int

def push (a : Scan) (d : Int) : Scan :=
  let t := a.total + d
  let l := min a.low t
  ⟨t, l, max a.peak t, max a.draw (t - l)⟩

def scan (ds : List Int) : Scan :=
  ds.foldl push ⟨0, 0, 0, 0⟩

theorem scan_peak_from (ds : List Int) (a : Scan) (h : a.total ≤ a.peak) :
    (ds.foldl push a).peak = max a.peak (a.total + gain ds) := by
  induction ds generalizing a with
  | nil =>
    simp only [List.foldl_nil, gain]
    omega
  | cons d ds ih =>
    have h' : (push a d).total ≤ (push a d).peak := by
      simp only [push]
      omega
    rw [List.foldl_cons, ih _ h', gain]
    simp only [push]
    have h0 := (extrema_order ds).1
    omega

theorem scan_draw_from (ds : List Int) (a : Scan)
    (low : a.low ≤ a.total) (draw : a.total - a.low ≤ a.draw) :
    (ds.foldl push a).draw =
      max a.draw (max (a.total - a.low + gain ds) (rise ds)) := by
  induction ds generalizing a with
  | nil =>
    simp only [List.foldl_nil, gain, rise]
    omega
  | cons d ds ih =>
    have l' : (push a d).low ≤ (push a d).total := by
      simp only [push]
      omega
    have d' : (push a d).total - (push a d).low ≤ (push a d).draw := by
      simp only [push]
      omega
    rw [List.foldl_cons, ih _ l' d', rise, gain]
    simp only [push]
    obtain ⟨hg, hr⟩ := extrema_order ds
    omega

theorem scan_extrema (ds : List Int) :
    (scan ds).peak = gain ds ∧ (scan ds).draw = rise ds := by
  unfold scan
  obtain ⟨hg, hr⟩ := extrema_order ds
  constructor
  · rw [scan_peak_from _ _ (by decide)]
    change max 0 (0 + gain ds) = gain ds
    omega
  · rw [scan_draw_from _ _ (by decide) (by decide)]
    change max 0 (max (0 - 0 + gain ds) (rise ds)) = rise ds
    omega

theorem boundary_bounds (H : Int) (ds : List Int) (hH : 0 < H) :
    0 ≤ boundary H ds ∧ boundary H ds ≤ H := by
  obtain ⟨hg, hr⟩ := extrema_order ds
  unfold boundary
  split <;> omega

/-- Sharp separation of the two outcomes for a known future input. -/
theorem absorption_iff (H z : Int) (ds : List Int)
    (hH : 0 < H) (hz : 0 ≤ z) (hu : z ≤ H) :
    run H z ds = H ↔ boundary H ds ≤ z := by
  have p := passage_iff H z ds hH hz
  have upper := (run_bounds H z ds hH hz hu).2
  unfold boundary
  split <;> omega

theorem survival_iff (H z : Int) (ds : List Int)
    (hH : 0 < H) (hz : 0 ≤ z) (hu : z ≤ H) :
    run H z ds < H ↔ z < boundary H ds := by
  have p := absorption_iff H z ds hH hz hu
  have upper := (run_bounds H z ds hH hz hu).2
  omega

/-- Direct counterpart of the forward array calculation. -/
theorem forward_threshold (H z : Int) (ds : List Int)
    (hH : 0 < H) (hz : 0 ≤ z) (hu : z ≤ H) :
    run H z ds = H ↔
      (if H ≤ (scan ds).draw then 0 else H - (scan ds).peak) ≤ z := by
  rw [(scan_extrema ds).1, (scan_extrema ds).2]
  exact absorption_iff H z ds hH hz hu

theorem boundary_unique (H b : Int) (ds : List Int)
    (hH : 0 < H) (hb : 0 ≤ b) (hu : b ≤ H)
    (rule : ∀ z, 0 ≤ z → z ≤ H → (run H z ds = H ↔ b ≤ z)) :
    b = boundary H ds := by
  obtain ⟨lo, hi⟩ := boundary_bounds H ds hH
  have p := absorption_iff H b ds hH hb hu
  have q := absorption_iff H (boundary H ds) ds hH lo hi
  have pb := rule b hb hu
  have qb := rule _ lo hi
  omega

/-- All valid starting states are lost exactly when some contiguous
subinterval accumulates a full H of net positive displacement. -/
theorem all_lost_iff_interval (H : Int) (ds : List Int) (hH : 0 < H) :
    (∀ z, 0 ≤ z → z ≤ H → run H z ds = H) ↔
      ∃ xs ys zs, ds = xs ++ (ys ++ zs) ∧ H ≤ ys.sum := by
  rw [← interval_witness]
  constructor
  · intro all
    have r := all 0 (by decide) (by omega)
    have p := passage_iff H 0 ds hH (by decide)
    have order := (extrema_order ds).2
    omega
  · intro h z hz hu
    have p := passage_iff H z ds hH hz
    have upper := (run_bounds H z ds hH hz hu).2
    omega

/-- Signed offsets can have zero total and still force absorption. -/
theorem cancellation_counterexample (H : Int) (hH : 0 < H) :
    run H 0 [-H, H] = H ∧ ([-H, H] : List Int).sum = 0 := by
  change step H (step H 0 (-H)) H = H ∧ _ = _
  simp only [step, List.sum_cons, List.sum_nil]
  split <;> simp_all <;> omega

/- Recovery here refers to progress z only. Return of the electrical
and biochemical coordinates must be tested separately. -/

theorem retreat (H z : Int) (ds : List Int)
    (hz : 0 ≤ z) (hu : z < H) (back : ∀ d ∈ ds, d ≤ 0) :
    run H z ds = max 0 (z + ds.sum) := by
  induction ds generalizing z with
  | nil =>
    change z = max 0 (z + 0)
    omega
  | cons d ds ih =>
    have hd : d ≤ 0 := back d (by simp)
    have rest : ∀ e ∈ ds, e ≤ 0 := fun e he => back e (by simp [he])
    have e : step H z d = max 0 (z + d) := by
      unfold step
      split <;> omega
    change run H (step H z d) ds = _
    rw [e, ih _ (by omega) (by omega) rest, List.sum_cons]
    have nonpos : ds.sum ≤ 0 := by
      clear ih back
      induction ds with
      | nil => exact Int.le_refl 0
      | cons a xs sub =>
        have aa := rest a (by simp)
        have tail := sub (fun d hd => rest d (by simp [hd]))
        rw [List.sum_cons]
        omega
    omega

theorem repeated_retreat (H z k : Int) (n : Nat)
    (hz : 0 ≤ z) (hu : z < H) (hk : 0 < k) :
    run H z (List.replicate n (-k)) = max 0 (z - (n : Int) * k) := by
  have b : ∀ d ∈ List.replicate n (-k), d ≤ 0 := by
    intro d hd
    have e : d = -k := (List.mem_replicate.mp hd).2
    omega
  have s : (List.replicate n (-k)).sum = -((n : Int) * k) := by
    clear b
    induction n with
    | zero => simp
    | succ n ih =>
      rw [List.replicate_succ, List.sum_cons, ih]
      simp only [Int.natCast_succ, Int.add_mul, Int.one_mul]
      omega
  rw [retreat H z _ hz hu b, s]
  omega

/-- Under indefinitely available unit retreat, the upper endpoint is
the only permanent state. This abstracts away the other coordinates. -/
theorem recovery_basin_iff (H z : Int) (hH : 0 < H) (hz : 0 ≤ z) (hu : z ≤ H) :
    (∃ n : Nat, run H z (List.replicate n (-1)) = 0) ↔ z < H := by
  constructor
  · rintro ⟨n, h⟩
    by_cases hit : z = H
    · rw [hit, absorbed] at h
      omega
    · omega
  · intro below
    refine ⟨z.toNat, ?_⟩
    rw [repeated_retreat H z 1 _ hz below (by decide), Int.mul_one]
    omega

/-- One-sided, time-varying caps e.g. elapsed time divided by the
full-drive time, in the chosen common units. Negative steps are allowed. -/
theorem bounded_extrema (pairs : List (Int × Int))
    (caps : ∀ p ∈ pairs, 0 ≤ p.2 ∧ p.1 ≤ p.2) :
    rise (pairs.map Prod.fst) ≤ (pairs.map Prod.snd).sum := by
  induction pairs with
  | nil => simp [rise]
  | cons p ps ih =>
    obtain ⟨nonneg, stepCap⟩ := caps p (by simp)
    have tail := ih (fun q hq => caps q (by simp [hq]))
    have hg := (extrema_order (ps.map Prod.fst)).2
    have h0 := (extrema_order (ps.map Prod.fst)).1
    rw [List.map_cons, List.map_cons, List.sum_cons, rise, gain]
    omega

theorem no_loss_below_budget (H z : Int) (pairs : List (Int × Int))
    (hH : 0 < H) (hz : 0 ≤ z)
    (caps : ∀ p ∈ pairs, 0 ≤ p.2 ∧ p.1 ≤ p.2)
    (budget : z + (pairs.map Prod.snd).sum < H) :
    run H z (pairs.map Prod.fst) < H := by
  have top := bounded_extrema pairs caps
  have hg := (extrema_order (pairs.map Prod.fst)).2
  have p := passage_iff H z (pairs.map Prod.fst) hH hz
  omega

theorem day_one_limit (z ticks : Int) (pairs : List (Int × Int))
    (positive : 0 < ticks) (hz : 0 ≤ z) (initial : z < 24 * ticks)
    (caps : ∀ p ∈ pairs, 0 ≤ p.2 ∧ p.1 ≤ p.2)
    (elapsed : (pairs.map Prod.snd).sum ≤ 24 * ticks) :
    run (48 * ticks) z (pairs.map Prod.fst) < 48 * ticks := by
  exact no_loss_below_budget _ _ _ (by omega) hz caps (by omega)



/-- Unabsorbed endpoint from an arbitrary valid intermediate scan.
This is the discrete reflection identity with a nonzero initial offset. -/
theorem reflected_endpoint_from (H z₀ z : Int) (a : Scan) (ds : List Int)
    (start : z = max (z₀ + a.total) (a.total - a.low))
    (safe : run H z ds < H) :
    run H z ds = max (z₀ + (ds.foldl push a).total)
      ((ds.foldl push a).total - (ds.foldl push a).low) := by
  induction ds generalizing z a with
  | nil => exact start
  | cons d ds ih =>
    change run H (step H z d) ds < H at safe
    have notHit : step H z d ≠ H := by
      intro hit
      rw [hit, absorbed] at safe
      omega
    apply ih (step H z d) (push a d) _ safe
    simp only [push]
    unfold step at *
    split at notHit <;> split <;> omega

/-- Full terminal state from one forward scan, including the absorbing case. -/
theorem terminal_progress (H z : Int) (ds : List Int)
    (hH : 0 < H) (hz : 0 ≤ z) (hu : z ≤ H) :
    run H z ds =
      if boundary H ds ≤ z then H
      else max (z + (scan ds).total) ((scan ds).total - (scan ds).low) := by
  split
  · exact (absorption_iff H z ds hH hz hu).mpr (by assumption)
  · have safe := (survival_iff H z ds hH hz hu).mpr (by omega)
    apply reflected_endpoint_from H z z ⟨0, 0, 0, 0⟩ ds _ safe
    change z = max (z + 0) (0 - 0)
    omega

/-- If the future drive is fixed for ds and unit retreat is available
thereafter, the same boundary separates recoverability and permanent loss. -/
theorem permanent_loss_iff (H z : Int) (ds : List Int)
    (hH : 0 < H) (hz : 0 ≤ z) (hu : z ≤ H) :
    (¬ ∃ ys : List Int, run H z (ds ++ ys) = 0) ↔ boundary H ds ≤ z := by
  constructor
  · intro noReturn
    by_cases inside : boundary H ds ≤ z
    · exact inside
    have live := (survival_iff H z ds hH hz hu).mpr (by omega)
    obtain ⟨lo, hi⟩ := run_bounds H z ds hH hz hu
    obtain ⟨n, back⟩ := (recovery_basin_iff H _ hH lo hi).mpr live
    exact False.elim (noReturn ⟨List.replicate n (-1), by rw [run_append]; exact back⟩)
  · intro inside
    rintro ⟨ys, zero⟩
    have hit := (absorption_iff H z ds hH hz hu).mpr inside
    rw [irreversible H z ds ys hit] at zero
    omega

/-- Two initially intact states can have opposite fates under the same
drive precisely when it makes a positive gain but never a full rise.
This is a finite-horizon separatrix, without any positive feedback assumption. -/
theorem mixed_fates_iff (H : Int) (ds : List Int) (hH : 0 < H) :
    (∃ a b : Int, 0 ≤ a ∧ a < b ∧ b < H ∧
       run H a ds < H ∧ run H b ds = H) ↔
      0 < gain ds ∧ rise ds < H := by
  constructor
  · rintro ⟨a, b, ha, hab, hb, live, lost⟩
    have al := passage_iff H a ds hH ha
    have bl := passage_iff H b ds hH (by omega)
    omega
  · rintro ⟨positive, bounded⟩
    have order := (extrema_order ds).2
    have eq : boundary H ds = H - gain ds := by
      unfold boundary
      split <;> omega
    obtain ⟨lo, hi⟩ := boundary_bounds H ds hH
    refine ⟨0, boundary H ds, by omega, by omega, by omega, ?_, ?_⟩
    · exact (survival_iff H 0 ds hH (by omega) (by omega)).mpr (by omega)
    · exact (absorption_iff H _ ds hH lo hi).mpr (by omega)

/-- Extending an already specified input can only lower the initial
threshold. This makes no ordering claim about two different inputs. -/
theorem longer_horizon (H : Int) (xs ys : List Int) (hH : 0 < H) :
    boundary H (xs ++ ys) ≤ boundary H xs := by
  obtain ⟨lo, hi⟩ := boundary_bounds H xs hH
  have hit := (absorption_iff H _ xs hH lo hi).mpr (by omega)
  exact (absorption_iff H _ (xs ++ ys) hH lo hi).mp
    (irreversible H _ xs ys hit)

end Barrier
