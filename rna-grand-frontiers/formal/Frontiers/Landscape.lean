/-
The energy landscape of a word: vertices are all its secondary structures, edges add or remove one pair.

* `nbrs X` lists all neighbours of a structure (`mem_nbrs`), `enum` lists all structures of a word (`mem_enum`).
* `SaddleIs w S T h`: some path from `S` to `T` stays at or below `h`, and no path stays below `h`.  `BarrierIs` is the saddle height above `E(S)`.
* `saddle_of_basin`: a finite set of structures that contains `S`, does not contain `T` and cannot be left below `h` proves the lower bound for
  **all** paths, of any length and through any structures.  With an explicit path the saddle height is exact.
* `Funnel w T B`: from **every** structure there is a path to `T` that never climbs more than `B` above its start.
* `funnel_of_check`: it suffices that every structure different from `T` has a path to a strictly lower one that climbs at most `B`.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Kinetics
namespace Frontiers
open FullTurner
open Turner (Base SS site)

/-! ## A structure is determined by its pairs -/

theorem size_append (a b : SS) : (a.append b).size = a.size + b.size := by
  induction a with
  | nil => simp [SS.append, SS.size]
  | dot r ih => simp only [SS.append, SS.size, ih]; omega
  | arc x r _ ih => simp only [SS.append, SS.size, ih]; omega

theorem arcs_append (a b : SS) : ∀ i, (a.append b).arcs i = a.arcs i ++ b.arcs (i + a.size) := by
  induction a with
  | nil => intro i; simp [SS.append, SS.size, SS.arcs]
  | dot r ih => intro i; simp only [SS.append, SS.arcs, SS.size, ih]; rw [show i + 1 + r.size = i + (r.size + 1) by omega]
  | arc x r _ ih =>
    intro i; simp only [SS.append, SS.arcs, SS.size, ih, List.cons_append, List.append_assoc]
    rw [show i + x.size + 2 + r.size = i + (x.size + r.size + 2) by omega]

theorem eq_of_arcs (S : SS) : ∀ (S' : SS) (i : Nat), S.size = S'.size → (∀ p, p ∈ S.arcs i ↔ p ∈ S'.arcs i) → S = S' := by
  induction S with
  | nil =>
    intro S' i hs _
    cases S' with
    | nil => rfl
    | dot r => simp [SS.size] at hs
    | arc x r => simp [SS.size] at hs
  | dot r ih =>
    intro S' i hs h
    cases S' with
    | nil => simp [SS.size] at hs
    | dot r' => simp only [SS.size] at hs; rw [ih r' (i + 1) (by omega) h]
    | arc x r' =>
      have h1 := (h (i, i + x.size + 1)).2 (by simp [SS.arcs])
      have := arcs_range r (i + 1) _ h1
      simp only at this; omega
  | arc x r ihx ihr =>
    intro S' i hs h
    cases S' with
    | nil => simp [SS.size] at hs
    | dot r' =>
      have h1 := (h (i, i + x.size + 1)).1 (by simp [SS.arcs])
      have := arcs_range r' (i + 1) _ h1
      simp only at this; omega
    | arc x' r' =>
      simp only [SS.size] at hs
      have hx : x.size = x'.size := by
        have h1 := (h (i, i + x.size + 1)).1 (by simp [SS.arcs])
        simp only [SS.arcs, List.mem_cons, List.mem_append, Prod.mk.injEq] at h1
        rcases h1 with h1 | h1 | h1
        · omega
        · have := arcs_range x' _ _ h1; simp only at this; omega
        · have := arcs_range r' _ _ h1; simp only at this; omega
      simp only [SS.arcs, List.mem_cons, List.mem_append] at h
      have e1 : x = x' := ihx x' (i + 1) hx fun p => by
        constructor
        · intro hp
          have a1 := arcs_range x _ p hp
          rcases (h p).1 (Or.inr (Or.inl hp)) with h1 | h1 | h1
          · subst h1; simp only at a1; omega
          · exact h1
          · have := arcs_range r' _ p h1; omega
        · intro hp
          have a1 := arcs_range x' _ p hp
          rcases (h p).2 (Or.inr (Or.inl hp)) with h1 | h1 | h1
          · subst h1; simp only at a1; omega
          · exact h1
          · have := arcs_range r _ p h1; omega
      have e2 : r = r' := ihr r' (i + x.size + 2) (by omega) fun p => by
        constructor
        · intro hp
          have a1 := arcs_range r _ p hp
          rcases (h p).1 (Or.inr (Or.inr hp)) with h1 | h1 | h1
          · subst h1; simp only at a1; omega
          · have := arcs_range x' _ p h1; omega
          · rw [hx]; exact h1
        · intro hp
          rw [hx] at hp
          have a1 := arcs_range r' _ p hp
          rcases (h p).2 (Or.inr (Or.inr (by exact hp))) with h1 | h1 | h1
          · subst h1; simp only at a1; omega
          · have := arcs_range x _ p h1; omega
          · exact h1
      rw [e1, e2]

/-! ## Neighbours -/

/-- All structures that arise by removing one pair. -/
def removals : SS → List SS
  | .nil => []
  | .dot r => (removals r).map .dot
  | .arc x r => .dot (x.append (.dot r)) :: ((removals x).map (fun y => .arc y r) ++ (removals r).map (fun y => .arc x y))

/-- All ways to write a structure as `a . b` with an unpaired site between `a` and `b`. -/
def splits : SS → List (SS × SS)
  | .nil => []
  | .dot r => (.nil, r) :: (splits r).map fun p => (.dot p.1, p.2)
  | .arc x r => (splits r).map fun p => (.arc x p.1, p.2)

/-- All structures that arise by adding one pair. -/
def additions : SS → List SS
  | .nil => []
  | .dot r => (splits r).map (fun p => .arc p.1 p.2) ++ (additions r).map .dot
  | .arc x r => (additions x).map (fun y => .arc y r) ++ (additions r).map (fun y => .arc x y)

/-- All neighbours in the landscape. -/
def nbrs (X : SS) : List SS := removals X ++ additions X

theorem removal_of_arc (Y : SS) : ∀ i, ∀ p ∈ Y.arcs i, ∃ Z ∈ removals Y, Z.size = Y.size ∧ (Y.arcs i).Perm (p :: Z.arcs i) := by
  induction Y with
  | nil => intro i p hp; simp [SS.arcs] at hp
  | dot r ih =>
    intro i p hp
    obtain ⟨Z, h1, h2, h3⟩ := ih (i + 1) p hp
    exact ⟨.dot Z, by simp only [removals, List.mem_map]; exact ⟨Z, h1, rfl⟩, by simp only [SS.size, h2], h3⟩
  | arc x r ihx ihr =>
    intro i p hp
    simp only [SS.arcs, List.mem_cons, List.mem_append] at hp
    rcases hp with rfl | hp | hp
    · refine ⟨.dot (x.append (.dot r)), by simp [removals], by simp only [SS.size, size_append]; omega, ?_⟩
      simp only [SS.arcs, arcs_append]
      rw [show i + 1 + x.size + 1 = i + x.size + 2 by omega]
    · obtain ⟨Z, h1, h2, h3⟩ := ihx (i + 1) p hp
      refine ⟨.arc Z r, by simp only [removals, List.mem_cons, List.mem_append, List.mem_map]; exact Or.inr (Or.inl ⟨Z, h1, rfl⟩), by simp only [SS.size, h2], ?_⟩
      simp only [SS.arcs, h2]
      exact ((h3.append_right _).cons _).trans (List.Perm.swap _ _ _)
    · obtain ⟨Z, h1, h2, h3⟩ := ihr (i + x.size + 2) p hp
      refine ⟨.arc x Z, by simp only [removals, List.mem_cons, List.mem_append, List.mem_map]; exact Or.inr (Or.inr ⟨Z, h1, rfl⟩), by simp only [SS.size, h2], ?_⟩
      simp only [SS.arcs]
      refine (List.Perm.cons _ ((h3.append_left _).trans List.perm_middle)).trans (List.Perm.swap _ _ _)

theorem mem_removals {X Y : SS} (hs : X.size = Y.size) (h : Adds X Y) : X ∈ removals Y := by
  obtain ⟨p, _, hp⟩ := h
  obtain ⟨Z, h1, h2, h3⟩ := removal_of_arc Y 0 p (hp.mem_iff.2 (List.mem_cons_self ..))
  have h4 : (Z.arcs 0).Perm (X.arcs 0) := (h3.symm.trans hp).cons_inv
  rw [← eq_of_arcs Z X 0 (by omega) fun q => h4.mem_iff]
  exact h1

theorem mem_splits (a b : SS) : (a, b) ∈ splits (a.append (.dot b)) := by
  induction a with
  | nil => simp [SS.append, splits]
  | dot r ih => simp only [SS.append, splits, List.mem_cons, List.mem_map]; exact Or.inr ⟨_, ih, rfl⟩
  | arc x r _ ih => simp only [SS.append, splits, List.mem_map]; exact ⟨_, ih, rfl⟩

theorem addition_of_removal (Y : SS) : ∀ X, X ∈ removals Y → Y ∈ additions X := by
  induction Y with
  | nil => intro X h; simp [removals] at h
  | dot r ih =>
    intro X h
    simp only [removals, List.mem_map] at h
    obtain ⟨Z, hZ, rfl⟩ := h
    simp only [additions, List.mem_append, List.mem_map]
    exact Or.inr ⟨r, ih Z hZ, rfl⟩
  | arc x r ihx ihr =>
    intro X h
    simp only [removals, List.mem_cons, List.mem_append, List.mem_map] at h
    rcases h with rfl | ⟨Z, hZ, rfl⟩ | ⟨Z, hZ, rfl⟩
    · simp only [additions, List.mem_append, List.mem_map]
      exact Or.inl ⟨(x, r), mem_splits x r, rfl⟩
    · simp only [additions, List.mem_append, List.mem_map]; exact Or.inl ⟨x, ihx Z hZ, rfl⟩
    · simp only [additions, List.mem_append, List.mem_map]; exact Or.inr ⟨r, ihr Z hZ, rfl⟩

/-- **The list of neighbours is complete.** -/
theorem mem_nbrs {X Y : SS} (hs : X.size = Y.size) (h : Move X Y) : Y ∈ nbrs X := by
  rcases h with h | h
  · exact List.mem_append_right _ (addition_of_removal Y X (mem_removals hs h))
  · exact List.mem_append_left _ (mem_removals hs.symm h)

/-! ## Paths, saddles and barriers -/

section
variable {L : Loops} {n : Nat}

/-- Two paths one after the other. -/
theorem path_trans {S U T : SS} {N M : Nat} {γ δ : Nat → SS} (h1 : FoldingPath L n S U N γ) (h2 : FoldingPath L n U T M δ) :
    FoldingPath L n S T (N + M) (fun t => if t ≤ N then γ t else δ (t - N)) := by
  refine ⟨by simp [h1.first], ?_, fun t ht => ?_, fun t ht => ?_⟩
  · split
    · have : M = 0 := by omega
      subst this
      rw [Nat.add_zero, h1.last, ← h2.first, h2.last]
    · rw [Nat.add_sub_cancel_left]; exact h2.last
  · split
    · exact h1.compat t (by assumption)
    · exact h2.compat _ (by omega)
  · rcases Nat.lt_trichotomy t N with h | h | h
    · rw [ite_eq_left (by omega), ite_eq_left (by omega)]; exact h1.move t h
    · subst h
      rw [ite_eq_left le_rfl, ite_eq_right (by omega), h1.last, ← h2.first, show t + 1 - t = 0 + 1 by omega]
      exact h2.move 0 (by omega)
    · rw [ite_eq_right (by omega), ite_eq_right (by omega), show t + 1 - N = t - N + 1 by omega]
      exact h2.move _ (by omega)

theorem path_refl {S : SS} (h : L.Compat n S) : FoldingPath L n S S 0 (fun _ => S) :=
  ⟨rfl, rfl, fun _ _ => h, fun t ht => by omega⟩

/-- A path from `S` to `T` that never exceeds the energy `h`. -/
def Below (L : Loops) (n : Nat) (S T : SS) (h : Int) : Prop := ∃ N γ, FoldingPath L n S T N γ ∧ ∀ t, t ≤ N → L.energy (γ t) ≤ h

theorem Below.trans {S U T : SS} {h h' : Int} (h1 : Below L n S U h) (h2 : Below L n U T h') (hh : h' ≤ h) : Below L n S T h := by
  obtain ⟨N, γ, p, a⟩ := h1
  obtain ⟨M, δ, q, b⟩ := h2
  refine ⟨N + M, _, path_trans p q, fun t ht => ?_⟩
  split
  · exact a t (by assumption)
  · exact (b _ (by omega)).trans hh

theorem Below.mono {S T : SS} {h h' : Int} (h1 : Below L n S T h) (hh : h ≤ h') : Below L n S T h' := by
  obtain ⟨N, γ, p, a⟩ := h1
  exact ⟨N, γ, p, fun t ht => (a t ht).trans hh⟩

/-- The set `C` cannot be left below the energy `h`: every neighbour of every member is a member, or not a structure of the word, or costs at least `h`. -/
def basinCheck (L : Loops) (h : Int) (C : List SS) : Bool :=
  C.all fun X => (nbrs X).all fun Y => !L.ok 0 Y || decide (h ≤ L.energy Y) || C.contains Y

/-- **A basin proves a lower bound for all paths.** -/
theorem escape_of_basin {h : Int} {C : List SS} {S T : SS} (hc : basinCheck L h C = true) (hS : S ∈ C) (hT : T ∉ C) {N : Nat} {γ : Nat → SS}
    (hγ : FoldingPath L n S T N γ) : ∃ t, t ≤ N ∧ h ≤ L.energy (γ t) := by
  by_contra hcon
  push Not at hcon
  have key : ∀ t, t ≤ N → γ t ∈ C := by
    intro t
    induction t with
    | zero => intro _; rw [hγ.first]; exact hS
    | succ t ih =>
      intro ht
      have h1 := ih (by omega)
      have c1 := hγ.compat t (by omega)
      have c2 := hγ.compat (t + 1) ht
      have h2 := mem_nbrs (by rw [c1.1, c2.1]) (hγ.move t (by omega))
      simp only [basinCheck, List.all_eq_true, Bool.or_eq_true, Bool.not_eq_true', decide_eq_true_eq, List.contains_iff_mem] at hc
      rcases hc _ h1 _ h2 with (h3 | h3) | h3
      · rw [c2.2] at h3; simp at h3
      · exact absurd h3 (not_le.2 (hcon _ ht))
      · exact h3
  exact hT (by rw [← hγ.last]; exact key N le_rfl)
end

/-- The saddle height between `S` and `T` is exactly `h`: the lowest possible maximum of the energy along a path. -/
structure SaddleIs (w : List Base) (S T : SS) (h : Int) : Prop where
  attained : Below (full w) w.length S T h
  lower : ∀ N γ, FoldingPath (full w) w.length S T N γ → ∃ t, t ≤ N ∧ h ≤ energy w (γ t)

/-- The energy barrier from `S` to `T` is exactly `B`. -/
def BarrierIs (w : List Base) (S T : SS) (B : Int) : Prop := SaddleIs w S T (energy w S + B)

/-- `S` is a strict local minimum of the landscape: every neighbouring structure has a higher energy. -/
def LocalMin (w : List Base) (S : SS) : Prop := Compat w S ∧ ∀ S', Compat w S' → Move S S' → energy w S < energy w S'

/-- Exact saddle height from a basin and an explicit path `S, l`. -/
theorem saddle_of_basin {w : List Base} {h : Int} {C l : List SS} {S T : SS} (hc : basinCheck (full w) h C = true) (hS : S ∈ C) (hT : T ∉ C)
    (hp : pathCheck (full w) w.length h (S :: l) = true) (hl : (S :: l).getD l.length .nil = T) : SaddleIs w S T h :=
  ⟨by have := path_of_check hp; rw [hl] at this; exact this, fun _ _ hγ => escape_of_basin hc hS hT hγ⟩

def localMinCheck (w : List Base) (S : SS) : Bool :=
  decide (Compat w S) && (nbrs S).all fun Y => !(full w).ok 0 Y || decide (energy w S < energy w Y)

theorem localMin_of_check {w : List Base} {S : SS} (h : localMinCheck w S = true) : LocalMin w S := by
  simp only [localMinCheck, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, Bool.or_eq_true, Bool.not_eq_true'] at h
  refine ⟨h.1, fun S' hS' hm => ?_⟩
  rcases h.2 S' (mem_nbrs (by rw [h.1.1, hS'.1]) hm) with h1 | h1
  · rw [hS'.2] at h1; simp at h1
  · exact h1

/-! ## All structures of a word -/

/-- All structures on `s` sites from the site `i` on (`f ≥ s` bounds the recursion). -/
def enum (L : Loops) : Nat → Nat → Nat → List SS
  | _, _, 0 => [.nil]
  | 0, _, _ + 1 => []
  | f + 1, i, s + 1 => (enum L f (i + 1) s).map .dot ++ (List.range s).flatMap fun a =>
      bif L.pair i (i + a + 1) then (enum L f (i + 1) a).flatMap fun x => (enum L f (i + a + 2) (s - 1 - a)).map fun r => .arc x r else []

/-- **The list contains every structure of the word.** -/
theorem mem_enum (L : Loops) (S : SS) : ∀ f i, S.size ≤ f → L.ok i S = true → S ∈ enum L f i S.size := by
  induction S with
  | nil => intro f i _ _; cases f <;> simp [enum, SS.size]
  | dot r ih =>
    intro f i hf hok
    simp only [SS.size] at hf ⊢
    obtain ⟨f, rfl⟩ : ∃ g, f = g + 1 := ⟨f - 1, by omega⟩
    simp only [enum, List.mem_append, List.mem_map]
    exact Or.inl ⟨r, ih f (i + 1) (by omega) (by simpa [Loops.ok] using hok), rfl⟩
  | arc x r ihx ihr =>
    intro f i hf hok
    simp only [SS.size] at hf ⊢
    obtain ⟨f, rfl⟩ : ∃ g, f = g + 1 := ⟨f - 1, by omega⟩
    simp only [Loops.ok, Bool.and_eq_true] at hok
    rw [show x.size + r.size + 2 = (x.size + r.size + 1) + 1 by omega]
    simp only [enum, List.mem_append, List.mem_flatMap, List.mem_range]
    refine Or.inr ⟨x.size, by omega, ?_⟩
    rw [hok.1.1, show x.size + r.size + 1 - 1 - x.size = r.size by omega]
    simp only [Bool.cond_true, List.mem_flatMap, List.mem_map]
    exact ⟨x, ihx f _ (by omega) hok.1.2, r, ihr f _ (by omega) hok.2, rfl⟩

/-! ## Funnels -/

/-- **Funnel with constant `B`**: from every structure of the word there is a path to `T` that never climbs more than `B` above its start. -/
def Funnel (w : List Base) (T : SS) (B : Int) : Prop := ∀ S, Compat w S → Below (full w) w.length S T (energy w S + B)

/-- The list `S, l` is a path that climbs at most `B` and ends strictly below `S`. -/
def exitCheck (L : Loops) (n : Nat) (B : Int) (S : SS) (l : List SS) : Bool :=
  pathCheck L n (L.energy S + B) (S :: l) && decide (L.energy ((S :: l).getD l.length .nil) < L.energy S)

/-- `S` is the target, or has a lower neighbour, or one of the listed paths leads to a strictly lower structure. -/
def downCheck (L : Loops) (T : SS) (exits : List (SS × List SS)) (S : SS) : Bool :=
  decide (L.energy T ≤ L.energy S) &&
  ((nbrs S).any (fun Y => L.ok 0 Y && decide (L.energy Y < L.energy S)) || decide (S = T) || exits.any fun e => decide (e.1 = S))

/-- The target and the listed paths are correct. -/
def exitsCheck (L : Loops) (n : Nat) (T : SS) (B : Int) (exits : List (SS × List SS)) : Bool :=
  decide (0 ≤ B) && decide (L.Compat n T) && exits.all fun e => exitCheck L n B e.1 e.2

/-- The structures with the numbers `a, …, a + m - 1` are checked together; the work is split into several theorems to keep the memory of the kernel small. -/
def partCheck (L : Loops) (n : Nat) (T : SS) (exits : List (SS × List SS)) (a m : Nat) : Bool :=
  (((enum L n 0 n).drop a).take m).all (downCheck L T exits)

/-- All structures from the number `a` on. -/
def restCheck (L : Loops) (n : Nat) (T : SS) (exits : List (SS × List SS)) (a : Nat) : Bool := ((enum L n 0 n).drop a).all (downCheck L T exits)

theorem rest_of_part {L : Loops} {n : Nat} {T : SS} {exits : List (SS × List SS)} {a m b : Nat} (h1 : partCheck L n T exits a m = true)
    (hb : b = a + m) (h2 : restCheck L n T exits b = true) : restCheck L n T exits a = true := by
  subst hb
  unfold restCheck partCheck at *
  rw [← List.take_append_drop m ((enum L n 0 n).drop a), List.all_append, h1, List.drop_drop, h2]; rfl

theorem removals_spec (Y : SS) : ∀ i, ∀ Z ∈ removals Y, Z.size = Y.size ∧ ∃ p, (Y.arcs i).Perm (p :: Z.arcs i) := by
  induction Y with
  | nil => intro i Z h; simp [removals] at h
  | dot r ih =>
    intro i Z h
    simp only [removals, List.mem_map] at h
    obtain ⟨Z, hZ, rfl⟩ := h
    obtain ⟨h1, p, h2⟩ := ih (i + 1) Z hZ
    exact ⟨by simp only [SS.size, h1], p, h2⟩
  | arc x r ihx ihr =>
    intro i Z h
    simp only [removals, List.mem_cons, List.mem_append, List.mem_map] at h
    rcases h with rfl | ⟨Z, hZ, rfl⟩ | ⟨Z, hZ, rfl⟩
    · refine ⟨by simp only [SS.size, size_append]; omega, (i, i + x.size + 1), ?_⟩
      simp only [SS.arcs, arcs_append]
      rw [show i + 1 + x.size + 1 = i + x.size + 2 by omega]
    · obtain ⟨h1, p, h2⟩ := ihx (i + 1) Z hZ
      refine ⟨by simp only [SS.size, h1], p, ?_⟩
      simp only [SS.arcs, h1]
      exact ((h2.append_right _).cons _).trans (List.Perm.swap _ _ _)
    · obtain ⟨h1, p, h2⟩ := ihr (i + x.size + 2) Z hZ
      refine ⟨by simp only [SS.size, h1], p, ?_⟩
      simp only [SS.arcs]
      exact (List.Perm.cons _ ((h2.append_left _).trans List.perm_middle)).trans (List.Perm.swap _ _ _)

theorem adds_of_removal {X Y : SS} (h : X ∈ removals Y) : X.size = Y.size ∧ Adds X Y := by
  obtain ⟨h1, p, h2⟩ := removals_spec Y 0 X h
  refine ⟨h1, p, fun hp => ?_, h2⟩
  have := h2.nodup_iff.1 (nodup_arcs Y 0)
  exact (List.nodup_cons.1 this).1 hp

theorem append_of_split (S : SS) : ∀ p ∈ splits S, p.1.append (.dot p.2) = S := by
  induction S with
  | nil => intro p h; simp [splits] at h
  | dot r ih =>
    intro p h
    simp only [splits, List.mem_cons, List.mem_map] at h
    rcases h with rfl | ⟨q, hq, rfl⟩
    · rfl
    · simp only [SS.append, ih q hq]
  | arc x r _ ih =>
    intro p h
    simp only [splits, List.mem_map] at h
    obtain ⟨q, hq, rfl⟩ := h
    simp only [SS.append, ih q hq]

theorem removal_of_addition (X : SS) : ∀ Y, Y ∈ additions X → X ∈ removals Y := by
  induction X with
  | nil => intro Y h; simp [additions] at h
  | dot r ih =>
    intro Y h
    simp only [additions, List.mem_append, List.mem_map] at h
    rcases h with ⟨p, hp, rfl⟩ | ⟨Z, hZ, rfl⟩
    · simp only [removals, List.mem_cons, append_of_split r p hp]; exact Or.inl trivial
    · simp only [removals, List.mem_map]; exact ⟨r, ih Z hZ, rfl⟩
  | arc x r ihx ihr =>
    intro Y h
    simp only [additions, List.mem_append, List.mem_map] at h
    rcases h with ⟨Z, hZ, rfl⟩ | ⟨Z, hZ, rfl⟩
    · simp only [removals, List.mem_cons, List.mem_append, List.mem_map]; exact Or.inr (Or.inl ⟨x, ihx Z hZ, rfl⟩)
    · simp only [removals, List.mem_cons, List.mem_append, List.mem_map]; exact Or.inr (Or.inr ⟨r, ihr Z hZ, rfl⟩)

/-- Every listed structure is a neighbour. -/
theorem move_of_nbrs {X Y : SS} (h : Y ∈ nbrs X) : X.size = Y.size ∧ Move X Y := by
  rcases List.mem_append.1 h with h | h
  · have := adds_of_removal h; exact ⟨this.1.symm, Or.inr this.2⟩
  · have := adds_of_removal (removal_of_addition X Y h); exact ⟨this.1, Or.inl this.2⟩

/-- **Soundness of the funnel certificate.** -/
theorem funnel_of_check {w : List Base} {T : SS} {B : Int} {exits : List (SS × List SS)} (h : exitsCheck (full w) w.length T B exits = true)
    (hall : restCheck (full w) w.length T exits 0 = true) : Funnel w T B := by
  simp only [exitsCheck, restCheck, List.drop_zero, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h hall
  obtain ⟨⟨hB, _⟩, hex⟩ := h
  have key : ∀ m : Nat, ∀ S, Compat w S → energy w S - energy w T ≤ m → Below (full w) w.length S T (energy w S + B) := by
    intro m
    induction m using Nat.strong_induction_on with
    | _ m ih =>
      intro S hS hm
      have h0 := hall S (by have := mem_enum (full w) S w.length 0 hS.1.le hS.2; rwa [hS.1] at this)
      simp only [downCheck, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, List.any_eq_true] at h0
      obtain ⟨hlow, h0⟩ := h0
      -- a strictly lower structure `U` that is reached by a low path finishes the proof
      have fin : ∀ U, Compat w U → energy w U < energy w S → Below (full w) w.length S U (energy w S + B) →
          Below (full w) w.length S T (energy w S + B) := by
        intro U hU hlt hb
        have h1 := hall U (by have := mem_enum (full w) U w.length 0 hU.1.le hU.2; rwa [hU.1] at this)
        simp only [downCheck, Bool.and_eq_true, decide_eq_true_eq] at h1
        have h2 := h1.1
        refine hb.trans (ih (energy w U - energy w T).toNat ?_ U hU ?_) ?_
        · change energy w T ≤ energy w U at h2; omega
        · omega
        · omega
      rcases h0 with (⟨Y, hY, hok, hlt⟩ | rfl) | ⟨e, he, rfl⟩
      · obtain ⟨hs, hm⟩ := move_of_nbrs hY
        have hYc : Compat w Y := ⟨by rw [← hs]; exact hS.1, hok⟩
        refine fin Y hYc hlt ⟨1, fun t => if t = 0 then S else Y, ⟨rfl, rfl, fun t _ => ?_, fun t ht => ?_⟩, fun t _ => ?_⟩
        · split
          · exact hS
          · exact hYc
        · obtain rfl : t = 0 := by omega
          simpa using hm
        · change energy w (if t = 0 then S else Y) ≤ _
          split
          · omega
          · change energy w Y < energy w S at hlt; omega
      · exact ⟨0, _, path_refl hS, fun t _ => by change energy w S ≤ _; omega⟩
      · have h1 := hex e he
        simp only [exitCheck, Bool.and_eq_true, decide_eq_true_eq] at h1
        obtain ⟨N, γ, hp, hb⟩ := path_of_check h1.1
        have hU := hp.compat N le_rfl
        rw [hp.last] at hU
        exact fin _ hU h1.2 ⟨N, γ, hp, hb⟩
  intro S hS
  exact key (energy w S - energy w T).toNat S hS (by omega)

end Frontiers
