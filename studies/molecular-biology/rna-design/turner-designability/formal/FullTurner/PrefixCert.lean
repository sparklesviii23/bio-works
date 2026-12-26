/-
One certificate for all prefixes.

The inside tables of McCaskill's recursion depend only on the letters between the two sites of a pair, so the tables of the whole word are valid for
every prefix (`inside_take`).  Only the exterior loop has to be repeated for each `k`, because the last pair loses its 3' neighbour there.
`ladder_sound` derives from one integer certificate that the target has probability at least `p / q` at full length and that the native structures
have probability at least `p' / q'` for every prefix.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Kinetics
import FullTurner.McCaskillLowerSound
import FullTurner.Local
namespace FullTurner
open Turner (Base SS site legalGU allFrom allFrom_spec)

/-- The McCaskill inequalities inside pairs; in contrast to `Upper` the multiloop tables are needed only for `e < n`. -/
structure Inside (L : Loops) (n : Nat) (V : Nat → Nat → ℝ) (R : Nat → Nat → Nat → ℝ) : Prop where
  pair : ∀ i j, i < j → j < n → L.pair i j = true → boltz (L.hairpin i j) +
    sumR (fun k => sumR (fun l => if L.pair k l = true then boltz (L.interior i j k l) * V k l else 0) (j - (k + 1)) (k + 1))
      (j - (i + 1)) (i + 1) + boltz (L.mlClose i j) * R 2 (i + 1) j ≤ V i j
  inner : ∀ e, e < n → RowUpper L V L.mlCtx 2 (fun m i => R m i e) e

section
variable {L : Loops} {n : Nat} {V : Nat → Nat → ℝ} {R : Nat → Nat → Nat → ℝ} {W : Nat → ℝ}

theorem Upper.inside (h : Upper L n V R W) : Inside L n V R := ⟨h.pair, fun e he => h.inner e he.le⟩

theorem arcZ_le_inside (h : Inside L n V R) : ∀ s i, i + s + 1 < n → L.pair i (i + s + 1) = true → L.arcZ i s ≤ V i (i + s + 1) := by
  intro s
  induction s using Nat.strong_induction_on with
  | _ s ih =>
    intro i hn hp
    rw [Loops.arcZ_eq]
    have h0 := h.pair i (i + s + 1) (by omega) hn hp
    rw [show i + s + 1 - (i + 1) = s by omega] at h0
    refine le_trans (add_le_add (add_le_add le_rfl ?_) ?_) h0
    · refine sumR_le fun k h1 h2 => sumR_le fun l h3 h4 => ?_
      split
      · rename_i hq
        have e1 : k + (l - (k + 1)) + 1 = l := by omega
        have := ih (l - (k + 1)) (by omega) k (by omega) (by rw [e1]; exact hq)
        rw [e1] at this
        exact mul_le_mul_of_nonneg_left this (boltz_nonneg _)
      · exact le_rfl
    · refine mul_le_mul_of_nonneg_left ?_ (boltz_nonneg _)
      exact forestZ_le (h.inner (i + s + 1) hn) s (i + 1) 2 le_rfl (by omega) fun i' a h1 h2 hq => ih a (by omega) i' (by omega) hq

theorem partition_le_inside (h : Inside L n V R) (ho : RowUpper L V L.extCtx 0 (fun _ i => W i) n) : L.partition n ≤ W 0 := by
  rw [Loops.partition_eq]
  exact forestZ_le ho n 0 0 le_rfl (by omega) fun i' a _ h2 hq => arcZ_le_inside h a i' h2 hq
end

/-! ## The loops of a prefix -/

section
variable {w : List Base} {k : Nat}

theorem pair_take {i j : Nat} (hi : i < k) (hj : j < k) : (full (w.take k)).pair i j = (full w).pair i j := by
  simp only [loopsOf, site_take hi, site_take hj]

theorem evalF_take {n : Nat} {t : Turner.Item} (h : ∀ s ∈ sitesOf n t, s < k) : evalF true n (site (w.take k)) t = evalF true n (site w) t :=
  evalF_congr fun s hs => site_take (h s hs)

theorem run_lt : ∀ c i s, s ∈ run c i → s < i + c
  | 0, _, _, h => by simp [run] at h
  | c + 1, i, s, h => by
    rcases List.mem_cons.1 h with rfl | h
    · omega
    · have := run_lt c (i + 1) s h; omega

theorem hairpin_take {i j : Nat} (hij : i < j) (hj : j < k) : (full (w.take k)).hairpin i j = (full w).hairpin i j := by
  refine evalF_take (n := 0) (t := .hairpin i j) fun s hs => ?_
  simp only [sitesOf] at hs
  split at hs
  · have := run_lt _ _ _ hs; omega
  · simp only [List.mem_cons, List.not_mem_nil, or_false] at hs; omega

theorem interior_take {i j a b : Nat} (h1 : i < a) (h2 : a < b) (h3 : b < j) (hj : j < k) :
    (full (w.take k)).interior i j a b = (full w).interior i j a b := by
  refine evalF_take (n := 0) (t := .interior i j a b) fun s hs => ?_
  simp only [sitesOf] at hs
  split at hs <;> simp only [List.mem_cons, List.not_mem_nil, or_false] at hs <;> omega

theorem mlClose_take {i j : Nat} (hij : i < j) (hj : j < k) : (full (w.take k)).mlClose i j = (full w).mlClose i j := by
  refine evalF_take (n := 0) (t := .mlClose i j) fun s hs => ?_
  simp only [sitesOf, List.mem_cons, List.not_mem_nil, or_false] at hs; omega

theorem mlBranch_take {i j : Nat} (hij : i < j) (hj : j + 1 < k) : (full (w.take k)).mlBranch i j = (full w).mlBranch i j := by
  refine evalF_take (n := 0) (t := .mlBranch i j) fun s hs => ?_
  simp only [sitesOf, List.mem_cons, List.not_mem_nil, or_false] at hs; omega

theorem ext_take {i j : Nat} (hk : k ≤ w.length) (hij : i < j) (hj : j < k) : (full (w.take k)).ext i j = extE true k (site w) i j := by
  have e : (w.take k).length = k := by rw [List.length_take]; omega
  change extE true (w.take k).length (site (w.take k)) i j = _
  rw [e]
  refine evalF_take (n := k) (t := .ext i j) fun s hs => ?_
  simp only [sitesOf, List.mem_cons, List.mem_append] at hs
  rcases hs with rfl | rfl | hs | hs
  · omega
  · exact hj
  · split at hs <;> simp at hs; omega
  · split at hs
    · simp at hs; omega
    · simp at hs

/-- **The inside tables of a word are valid for all its prefixes.** -/
theorem inside_take {V : Nat → Nat → ℝ} {R : Nat → Nat → Nat → ℝ} (h : Inside (full w) w.length V R) (hk : k ≤ w.length) :
    Inside (full (w.take k)) k V R := by
  refine ⟨fun i j hij hj hp => ?_, fun e he => ⟨(h.inner e (by omega)).stop, (h.inner e (by omega)).nonneg, fun m i hm hi => ?_⟩⟩
  · rw [pair_take (by omega) hj] at hp
    refine le_trans (le_of_eq ?_) (h.pair i j hij (by omega) hp)
    rw [hairpin_take hij hj, mlClose_take hij hj]
    congr 2
    refine sumR_congr fun a h1 h2 => sumR_congr fun b h3 h4 => ?_
    rw [pair_take (by omega) (by omega), interior_take (by omega) (by omega) (by omega) hj]
  · refine le_trans (le_of_eq ?_) ((h.inner e (by omega)).step m i hm hi)
    congr 1
    refine sumR_congr fun a h1 h2 => ?_
    rw [pair_take (by omega) (by omega)]
    simp only [Loops.mlCtx]
    rw [mlBranch_take (by omega) (by omega)]

/-- The loops of `w` with the exterior loop of the prefix of length `k`. -/
def prefixLoops (w : List Base) (k : Nat) : Loops := { full w with ext := extE true k (site w) }

/-- The check for the exterior loop of one prefix. -/
def rungCheck (w : List Base) (V : Nat → Nat → Nat) (k : Nat) (W : Nat → Nat) : Bool :=
  Nat.ble unit (W k) && allFrom (fun i =>
    Nat.ble (rowSum wUB (prefixLoops w k) V (prefixLoops w k).extCtx (fun _ i => W i) k 0 i) (W i * (unit * unit))) k 0

theorem rung_upper {V : Nat → Nat → Nat} {W : Nat → Nat} (hk : k ≤ w.length) (h : rungCheck w V k W = true) :
    RowUpper (full (w.take k)) (fun i j => real (V i j)) (full (w.take k)).extCtx 0 (fun _ i => real (W i)) k := by
  simp only [rungCheck, Bool.and_eq_true] at h
  refine ⟨?_, fun _ _ _ _ => real_nonneg _, fun m i hm hi => ?_⟩
  · unfold real; rw [le_div_iff₀ unit_pos, one_mul]; exact_mod_cast Nat.le_of_ble_eq_true h.1
  · obtain rfl : m = 0 := by omega
    have h1 := row_upper (L := prefixLoops w k) (t := fun _ i => W i) (Nat.le_of_ble_eq_true (allFrom_spec h.2 i (by omega) (by omega)))
    refine le_trans (le_of_eq ?_) h1
    congr 1
    refine sumR_congr fun a h1 h2 => ?_
    simp only [Loops.extCtx]
    rw [ext_take hk (by omega) (by omega), pair_take (by omega) (by omega)]
    rfl
end

/-! ## Native structures -/

/-- Lower bound for the native probability of one prefix from a list of native structures and an upper bound for the partition function. -/
def nativeCheck (w : List Base) (T : SS) (p q k W : Nat) (Rs : List SS) : Bool :=
  Nat.ble 1 q && Nat.ble 1 W && increasing 0 Rs &&
  Rs.all (fun S => decide ((full (w.take k)).Compat k S) && (S.arcs 0).all fun a => (T.arcs 0).contains a) &&
  Nat.ble (p * W) (q * rivalSum (full (w.take k)) 0 Rs)

theorem nativeP_ge {w : List Base} {T : SS} {p q k W : Nat} {Rs : List SS} (hk : k ≤ w.length)
    (hZ : (full (w.take k)).partition k ≤ real W) (h : nativeCheck w T p q k W Rs = true) : (p : ℝ) / q ≤ nativeP T w k := by
  simp only [nativeCheck, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨hq, hW⟩, hi⟩, hc⟩, hs⟩ := h
  have e : (w.take k).length = k := by rw [List.length_take]; omega
  have hq : (0 : ℝ) < q := by exact_mod_cast Nat.le_of_ble_eq_true hq
  have hW : (0 : ℝ) < W := by exact_mod_cast Nat.le_of_ble_eq_true hW
  have hu := unit_pos
  have hs : (p : ℝ) * W ≤ q * rivalSum (full (w.take k)) 0 Rs := by exact_mod_cast Nat.le_of_ble_eq_true hs
  have h2 := rivalSum_le (full (w.take k)) 0 Rs
  simp only [sub_zero] at h2
  have hpos : 0 < (full (w.take k)).partition k := by
    have hd : (full (w.take k)).Compat k (Turner.dots k) := ⟨by simp, Loops.ok_dots _ _ _⟩
    exact Loops.partition_pos hd
  have hsum : (Rs.map fun S => boltz ((full (w.take k)).energy S)).sum ≤
      ∑ S ∈ ((full (w.take k)).ensemble k).filter (Native T), boltz ((full (w.take k)).energy S) := by
    rw [← List.sum_toFinset _ (increasing_spec hi).2]
    refine Finset.sum_le_sum_of_subset_of_nonneg (fun S hS => ?_) fun _ _ _ => boltz_nonneg _
    have := hc S (List.mem_toFinset.1 hS)
    exact Finset.mem_filter.2 ⟨(Loops.mem_ensemble _ _).2 this.1, fun a ha => by simpa using this.2 a ha⟩
  have hN : nativeP T w k = (∑ S ∈ ((full (w.take k)).ensemble k).filter (Native T), boltz ((full (w.take k)).energy S)) /
      (full (w.take k)).partition k := by
    unfold nativeP P Loops.prob
    rw [Finset.sum_div, e]; rfl
  rw [hN, div_le_div_iff₀ hq hpos]
  have h3 : (full (w.take k)).partition k * unit ≤ W := by
    have := mul_le_mul_of_nonneg_right hZ hu.le
    unfold real at this; rwa [div_mul_cancel₀ _ hu.ne'] at this
  have h4 := h2.trans (mul_le_mul_of_nonneg_right hsum hu.le)
  refine le_of_mul_le_mul_right ?_ hu
  calc (p : ℝ) * (full (w.take k)).partition k * unit = p * ((full (w.take k)).partition k * unit) := by ring
    _ ≤ p * W := mul_le_mul_of_nonneg_left h3 (Nat.cast_nonneg _)
    _ ≤ q * rivalSum (full (w.take k)) 0 Rs := hs
    _ ≤ q * ((∑ S ∈ ((full (w.take k)).ensemble k).filter (Native T), boltz ((full (w.take k)).energy S)) * unit) :=
        mul_le_mul_of_nonneg_left h4 hq.le
    _ = _ := by ring

/-! ## The complete check -/

/-- All prefixes from `k` on: each entry consists of the exterior table with `b` bits per entry and a list of native structures. -/
def ladderCheck (w : List Base) (T : SS) (p q b : Nat) (V : Nat → Nat → Nat) : Nat → List (Nat × List SS) → Bool
  | _, [] => true
  | k, (row, Rs) :: l =>
    rungCheck w V k (fun i => row >>> (b * i) % 2 ^ b) && nativeCheck w T p q k (row % 2 ^ b) Rs && ladderCheck w T p q b V (k + 1) l

theorem ladder_spec {w : List Base} {T : SS} {p q b : Nat} {V : Nat → Nat → Nat} : ∀ {l : List (Nat × List SS)} {s : Nat},
    ladderCheck w T p q b V s l = true → ∀ k, s ≤ k → k < s + l.length → ∃ row Rs,
      rungCheck w V k (fun i => row >>> (b * i) % 2 ^ b) = true ∧ nativeCheck w T p q k (row % 2 ^ b) Rs = true
  | [], s, _, k, h1, h2 => by simp at h2; omega
  | (row, Rs) :: l, s, h, k, h1, h2 => by
    simp only [ladderCheck, Bool.and_eq_true] at h
    by_cases hk : k = s
    · subst hk; exact ⟨row, Rs, h.1.1, h.1.2⟩
    · exact ladder_spec h.2 k (by omega) (by simp only [List.length_cons] at h2; omega)

/-- **Prefix safety from one certificate.**  `c` holds the McCaskill tables of the whole word, `l` one exterior table and some native structures for
each prefix. -/
theorem prefixSafe_of_check {w : List Base} {T : SS} {p q p' q' b : Nat} {c : NCert} {l : List (Nat × List SS)}
    (h1 : probCheck (full w) w.length T p q c = true) (hl : l.length = w.length + 1) (h2 : ladderCheck w T p' q' b c.V 0 l = true) :
    PrefixSafe w T ((p : ℝ) / q) ((p' : ℝ) / q') := by
  refine ⟨(prob_ge_of_check h1).2.1, fun k hk => ?_⟩
  obtain ⟨row, Rs, h3, h4⟩ := ladder_spec h2 k (by omega) (by omega)
  simp only [probCheck, Bool.and_eq_true] at h1
  have hin := inside_take (upper_of_check h1.2).inside hk
  have hZ := partition_le_inside hin (rung_upper hk h3)
  refine nativeP_ge hk ?_ h4
  simpa using hZ

end FullTurner
