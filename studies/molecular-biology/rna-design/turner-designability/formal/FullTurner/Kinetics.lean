/-
Co-transcriptional folding: the equilibrium of every transcribed prefix, native and non-native prefix structures, folding paths.

An RNA is synthesised from its 5' end.  When `k` letters exist, the molecule is the word `w.take k`, and all pairs of the target whose 3' site is
already there form the prefix target `T|_k` (`prefixSS k T`).

* `prefixP T w k` is the probability of `T|_k`, `nativeP T w k` the probability that all pairs present are pairs of `T`, and `trapP T w k` the
  probability of at least one wrong pair (`native_add_trap`).
* `PrefixSafe w T p q`: `T` has probability `≥ p` at full length, and for every `k` the native structures have probability `≥ q`.
  The stronger demand `prefixP T w k ≥ q` for all `k` cannot be met by any word and any target with a pair, see `PrefixLimits.lean`.
* `FoldingPath`: a sequence of structures in which each step adds or removes one pair.  Every path from a trap to the target removes each wrong
  pair (`must_break`) and passes through all intermediate numbers of wrong pairs (`path_level`).
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Arcs
import FullTurner.Refute
import FullTurner.Boltzmann
namespace FullTurner
open Turner (Base SS site legalGU)

/-! ## Prefix targets -/

/-- `T|_k`: the first `k` sites of `T` with all pairs whose 3' site is among them. -/
def prefixSS : Nat → SS → SS
  | 0, _ => .nil
  | _ + 1, .nil => .nil
  | k + 1, .dot r => .dot (prefixSS k r)
  | k + 1, .arc x r => if x.size + 1 ≤ k then .arc x (prefixSS (k - (x.size + 1)) r) else .dot (prefixSS k x)

theorem size_prefixSS (T : SS) : ∀ k, k ≤ T.size → (prefixSS k T).size = k := by
  induction T with
  | nil => intro k h; simp only [SS.size, Nat.le_zero] at h; subst h; rfl
  | dot r ih =>
    intro k h
    cases k with
    | zero => rfl
    | succ k => simp only [SS.size] at h; simp only [prefixSS, SS.size, ih k (by omega)]
  | arc x r ihx ihr =>
    intro k h
    cases k with
    | zero => rfl
    | succ k =>
      simp only [SS.size] at h
      simp only [prefixSS]
      split
      · simp only [SS.size, ihr (k - (x.size + 1)) (by omega)]; omega
      · simp only [SS.size, ihx k (by omega)]

/-- The pairs of `T|_k` are the pairs `(i, j)` of `T` with `j < k`. -/
theorem mem_arcs_prefix (T : SS) (p : Nat × Nat) : ∀ i k, k ≤ T.size → (p ∈ (prefixSS k T).arcs i ↔ p ∈ T.arcs i ∧ p.2 < i + k) := by
  induction T with
  | nil => intro i k h; simp only [SS.size, Nat.le_zero] at h; subst h; simp [prefixSS, SS.arcs]
  | dot r ih =>
    intro i k h
    cases k with
    | zero =>
      simp only [prefixSS, SS.arcs, List.not_mem_nil, Nat.add_zero, false_iff, not_and, Nat.not_lt]
      intro hp; have := arcs_range r _ p hp; omega
    | succ k =>
      simp only [SS.size] at h
      simp only [prefixSS, SS.arcs, ih (i + 1) k (by omega), show i + 1 + k = i + (k + 1) by omega]
  | arc x r ihx ihr =>
    intro i k h
    cases k with
    | zero =>
      simp only [prefixSS, SS.arcs, List.not_mem_nil, Nat.add_zero, false_iff, not_and, Nat.not_lt]
      intro hp; have := arcs_range (.arc x r) i p hp; omega
    | succ k =>
      simp only [SS.size] at h
      simp only [prefixSS]
      split
      · rename_i hk
        simp only [SS.arcs, List.mem_cons, List.mem_append, ihr _ (k - (x.size + 1)) (by omega)]
        have hx : p ∈ x.arcs (i + 1) → p.2 < i + (k + 1) := fun hp => by have := arcs_range x _ p hp; omega
        have h0 : p = (i, i + x.size + 1) → p.2 < i + (k + 1) := by rintro rfl; simp only; omega
        have e : i + x.size + 2 + (k - (x.size + 1)) = i + (k + 1) := by omega
        rw [e]; tauto
      · rename_i hk
        simp only [SS.arcs, List.mem_cons, List.mem_append, ihx (i + 1) k (by omega)]
        have hr : p ∈ r.arcs (i + x.size + 2) → ¬ p.2 < i + (k + 1) := fun hp => by have := arcs_range r _ p hp; omega
        have h0 : p = (i, i + x.size + 1) → ¬ p.2 < i + (k + 1) := by rintro rfl; simp only; omega
        have e : i + 1 + k = i + (k + 1) := by omega
        rw [e]; tauto

theorem prefixSS_self (T : SS) : prefixSS T.size T = T := by
  induction T with
  | nil => rfl
  | dot r ih => simp only [SS.size, prefixSS, ih]
  | arc x r _ ihr =>
    simp only [SS.size, show x.size + r.size + 2 = (x.size + r.size + 1) + 1 by omega, prefixSS]
    rw [ite_eq_left (by omega), show x.size + r.size + 1 - (x.size + 1) = r.size by omega, ihr]

theorem site_take {w : List Base} {k i : Nat} (h : i < k) : site (w.take k) i = site w i := by
  simp [site, List.getD_eq_getElem?_getD, h]

/-- The prefix target is a structure of the transcribed word. -/
theorem compat_prefix {w : List Base} {T : SS} (hT : Compat w T) {k : Nat} (hk : k ≤ w.length) : Compat (w.take k) (prefixSS k T) := by
  have hs := hT.1
  refine ⟨by rw [size_prefixSS T k (by omega), List.length_take]; omega, (ok_iff_arcs true _ _ 0).2 fun p hp => ?_⟩
  obtain ⟨h1, h2⟩ := (mem_arcs_prefix T p 0 k (by omega)).1 hp
  have h3 := (ok_iff_arcs true w T 0).1 hT.2 p h1
  have := arcs_range T 0 p h1
  rw [site_take (by omega), site_take (by omega)]
  exact h3

/-! ## Native and non-native structures of a prefix -/

/-- All pairs of `S` are pairs of `T`. -/
def Native (T S : SS) : Prop := ∀ p ∈ S.arcs 0, p ∈ T.arcs 0

instance (T : SS) : DecidablePred (Native T) := fun S => inferInstanceAs (Decidable (∀ p ∈ S.arcs 0, p ∈ T.arcs 0))

theorem native_prefix (T : SS) {k : Nat} (hk : k ≤ T.size) : Native T (prefixSS k T) := fun p hp => ((mem_arcs_prefix T p 0 k hk).1 hp).1

/-- Equilibrium probability of the prefix target `T|_k` after `k` letters. -/
noncomputable def prefixP (T : SS) (w : List Base) (k : Nat) : ℝ := P (prefixSS k T) (w.take k)

/-- Equilibrium probability after `k` letters that all pairs present are pairs of the target. -/
noncomputable def nativeP (T : SS) (w : List Base) (k : Nat) : ℝ :=
  ∑ S ∈ ((full (w.take k)).ensemble (w.take k).length).filter (Native T), P S (w.take k)

/-- Equilibrium probability after `k` letters that at least one pair is present that does not belong to the target. -/
noncomputable def trapP (T : SS) (w : List Base) (k : Nat) : ℝ :=
  ∑ S ∈ ((full (w.take k)).ensemble (w.take k).length).filter (fun S => ¬ Native T S), P S (w.take k)

/-- **Certified co-transcriptional safety.**  At full length the target has probability at least `pfull`, and after every number `k` of letters
the structures without wrong pairs have together probability at least `ppref`. -/
structure PrefixSafe (w : List Base) (T : SS) (pfull ppref : ℝ) : Prop where
  full_length : pfull ≤ P T w
  prefixes : ∀ k, k ≤ w.length → ppref ≤ nativeP T w k

section
variable {w : List Base} {T : SS} {pf pp : ℝ}

theorem native_add_trap (hT : Compat w T) {k : Nat} (hk : k ≤ w.length) : nativeP T w k + trapP T w k = 1 := by
  unfold nativeP trapP
  rw [Finset.sum_filter_add_sum_filter_not]
  exact Loops.sum_prob (compat_prefix hT hk)

/-- A non-native structure never has more than the probability `1 - nativeP`. -/
theorem nonnative_le (hT : Compat w T) {k : Nat} (hk : k ≤ w.length) {S : SS} (hS : Compat (w.take k) S) (hn : ¬ Native T S) :
    P S (w.take k) ≤ 1 - nativeP T w k := by
  have h1 := native_add_trap hT hk
  have h2 : P S (w.take k) ≤ trapP T w k :=
    Finset.single_le_sum (f := fun S => P S (w.take k)) (fun S _ => Loops.prob_nonneg S)
      (Finset.mem_filter.2 ⟨(Loops.mem_ensemble _ _).2 hS, hn⟩)
  linarith

/-- A single non-native structure with probability `p` leaves at most `1 - p` for all native structures together. -/
theorem native_le_of_trap (hT : Compat w T) {k : Nat} (hk : k ≤ w.length) {S : SS} (hS : Compat (w.take k) S) (hn : ¬ Native T S) {p : ℝ}
    (hp : p ≤ P S (w.take k)) : nativeP T w k ≤ 1 - p := by have := nonnative_le hT hk hS hn; linarith

/-- `T|_k` is one of the native structures. -/
theorem prefixP_le_nativeP (hT : Compat w T) {k : Nat} (hk : k ≤ w.length) : prefixP T w k ≤ nativeP T w k :=
  Finset.single_le_sum (f := fun S => P S (w.take k)) (fun S _ => Loops.prob_nonneg S)
    (Finset.mem_filter.2 ⟨(Loops.mem_ensemble _ _).2 (compat_prefix hT hk), native_prefix T (by rw [hT.1]; exact hk)⟩)

/-- In a prefix-safe design no non-native structure ever has more than the probability `1 - ppref`. -/
theorem PrefixSafe.no_trap (h : PrefixSafe w T pf pp) (hT : Compat w T) {k : Nat} (hk : k ≤ w.length) {S : SS} (hS : Compat (w.take k) S)
    (hn : ¬ Native T S) : P S (w.take k) ≤ 1 - pp := by have := nonnative_le hT hk hS hn; have := h.prefixes k hk; linarith
end

/-! ## Folding paths -/

/-- `Y` arises from `X` by adding one pair. -/
def Adds (X Y : SS) : Prop := ∃ p, p ∉ X.arcs 0 ∧ (Y.arcs 0).Perm (p :: X.arcs 0)

/-- One pair is added or removed. -/
def Move (X Y : SS) : Prop := Adds X Y ∨ Adds Y X

/-- A path of `N` single-pair steps from `S` to `T` through structures of a word with `n` sites. -/
structure FoldingPath (L : Loops) (n : Nat) (S T : SS) (N : Nat) (γ : Nat → SS) : Prop where
  first : γ 0 = S
  last : γ N = T
  compat : ∀ t, t ≤ N → L.Compat n (γ t)
  move : ∀ t, t < N → Move (γ t) (γ (t + 1))

/-- **Every wrong pair has to be broken.** -/
theorem must_break {L : Loops} {n N : Nat} {S T : SS} {γ : Nat → SS} (h : FoldingPath L n S T N γ) {p : Nat × Nat} (hS : p ∈ S.arcs 0)
    (hT : p ∉ T.arcs 0) : ∃ t, t < N ∧ p ∈ (γ t).arcs 0 ∧ p ∉ (γ (t + 1)).arcs 0 := by
  rw [← h.first] at hS
  rw [← h.last] at hT
  have key : ∀ m, m ≤ N → p ∉ (γ m).arcs 0 → ∃ t, t < N ∧ p ∈ (γ t).arcs 0 ∧ p ∉ (γ (t + 1)).arcs 0 := by
    intro m
    induction m with
    | zero => intro _ hm; exact absurd hS hm
    | succ m ih =>
      intro hm hp
      by_cases hq : p ∈ (γ m).arcs 0
      · exact ⟨m, by omega, hq, hp⟩
      · exact ih (by omega) hq
  exact key N le_rfl hT

/-- Number of pairs of `S` (first site `i`) that are marked by `mk`. -/
def marked (mk : Nat → Nat → Bool) : Nat → SS → Nat
  | _, .nil => 0
  | i, .dot r => marked mk (i + 1) r
  | i, .arc x r => (bif mk i (i + x.size + 1) then 1 else 0) + marked mk (i + 1) x + marked mk (i + x.size + 2) r

theorem marked_eq (mk : Nat → Nat → Bool) (S : SS) : ∀ i, marked mk i S = (S.arcs i).countP fun p => mk p.1 p.2 := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r ihx ihr =>
    intro i
    simp only [marked, SS.arcs, List.countP_cons, List.countP_append, ihx, ihr]
    cases mk i (i + x.size + 1) <;> (simp; try omega)

/-- One step changes the number of marked pairs by at most one. -/
theorem marked_move (mk : Nat → Nat → Bool) {X Y : SS} (h : Move X Y) :
    marked mk 0 Y ≤ marked mk 0 X + 1 ∧ marked mk 0 X ≤ marked mk 0 Y + 1 := by
  have key : ∀ {X Y : SS}, Adds X Y → marked mk 0 X ≤ marked mk 0 Y ∧ marked mk 0 Y ≤ marked mk 0 X + 1 := by
    rintro X Y ⟨p, _, hp⟩
    rw [marked_eq, marked_eq, hp.countP_eq, List.countP_cons]
    split <;> omega
  rcases h with h | h
  · have := key h; omega
  · have := key h; omega

/-- A path that starts with at least `r` marked pairs and ends with at most `r` passes through a structure with exactly `r`. -/
theorem path_level {L : Loops} {n N : Nat} {S T : SS} {γ : Nat → SS} (h : FoldingPath L n S T N γ) (mk : Nat → Nat → Bool) {r : Nat}
    (hS : r ≤ marked mk 0 S) (hT : marked mk 0 T ≤ r) : ∃ t, t ≤ N ∧ marked mk 0 (γ t) = r := by
  rw [← h.first] at hS
  rw [← h.last] at hT
  have key : ∀ m, m ≤ N → marked mk 0 (γ m) ≤ r → ∃ t, t ≤ N ∧ marked mk 0 (γ t) = r := by
    intro m
    induction m with
    | zero => intro _ hm; exact ⟨0, by omega, by omega⟩
    | succ m ih =>
      intro hm hp
      by_cases hq : marked mk 0 (γ m) ≤ r
      · exact ih (by omega) hq
      · have := marked_move mk (h.move m (by omega)); exact ⟨m + 1, hm, by omega⟩
  exact key N le_rfl hT

/-! ## Explicit paths -/

def addsB (X Y : SS) : Bool := (Y.arcs 0).any fun p => !(X.arcs 0).contains p && (Y.arcs 0).isPerm (p :: X.arcs 0)

/-- Consecutive structures differ by one pair, and all of them are compatible and have energy at most `B`. -/
def pathCheck (L : Loops) (n : Nat) (B : Int) : List SS → Bool
  | [] => true
  | [X] => decide (L.Compat n X) && decide (L.energy X ≤ B)
  | X :: Y :: l => decide (L.Compat n X) && decide (L.energy X ≤ B) && (addsB X Y || addsB Y X) && pathCheck L n B (Y :: l)

theorem adds_of_check {X Y : SS} (h : addsB X Y = true) : Adds X Y := by
  simp only [addsB, List.any_eq_true, Bool.and_eq_true, Bool.not_eq_true', List.contains_eq_mem, decide_eq_false_iff_not, List.isPerm_iff] at h
  obtain ⟨p, _, h1, h2⟩ := h
  exact ⟨p, h1, h2⟩

theorem pathCheck_spec {L : Loops} {n : Nat} {B : Int} : ∀ {l : List SS}, pathCheck L n B l = true →
    (∀ t, t < l.length → L.Compat n (l.getD t .nil) ∧ L.energy (l.getD t .nil) ≤ B) ∧
    ∀ t, t + 1 < l.length → Move (l.getD t .nil) (l.getD (t + 1) .nil)
  | [], _ => ⟨fun t h => by simp at h, fun t h => by simp at h⟩
  | [X], h => by
    simp only [pathCheck, Bool.and_eq_true, decide_eq_true_eq] at h
    refine ⟨fun t ht => ?_, fun t ht => by simp at ht⟩
    obtain rfl : t = 0 := by simpa using ht
    simpa using h
  | X :: Y :: l, h => by
    simp only [pathCheck, Bool.and_eq_true, decide_eq_true_eq, Bool.or_eq_true] at h
    obtain ⟨⟨h1, h2⟩, h3⟩ := h
    obtain ⟨i1, i2⟩ := pathCheck_spec h3
    refine ⟨fun t ht => ?_, fun t ht => ?_⟩
    · cases t with
      | zero => simpa using h1
      | succ t => have := i1 t (by simpa using ht); simpa using this
    · cases t with
      | zero =>
        have : Move X Y := h2.imp adds_of_check adds_of_check
        simpa using this
      | succ t => have := i2 t (by simpa using ht); simpa using this

/-- An explicit list of structures gives a path below the energy `B`. -/
theorem path_of_check {L : Loops} {n : Nat} {B : Int} {X : SS} {l : List SS} (h : pathCheck L n B (X :: l) = true) :
    ∃ N γ, FoldingPath L n X ((X :: l).getD l.length .nil) N γ ∧ ∀ t, t ≤ N → L.energy (γ t) ≤ B := by
  obtain ⟨h1, h2⟩ := pathCheck_spec h
  refine ⟨l.length, fun t => (X :: l).getD t .nil, ⟨by simp, rfl, fun t ht => (h1 t (by simp; omega)).1, fun t ht => h2 t (by simp; omega)⟩,
    fun t ht => (h1 t (by simp; omega)).2⟩

end FullTurner
