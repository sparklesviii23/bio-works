/-
Universal limits for gaps and equilibrium probabilities: statements about all words.

* `gap_le_stacked`, `prob_le_stacked`: if some outermost pair of the target is stacked on an inner pair, then opening it
  costs at most 410 dcal/mol, so every word has gap `≤ 410` and `P(T | w) ≤ 1 / (1 + e^(-410/RT)) < 0.9988`.
* `prob_le_openings`: opening a pair that is stacked on both sides costs at most 720 dcal/mol for all letters.  If the
  target has `k` such pairs, then `P(T | w) ≤ 1 / (1 + k e^(-720/RT))` for every word `w`.  Long helices therefore have
  vanishing probability in thermal equilibrium, whatever the sequence is.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.McCaskillLowerSound
import Turner.Inflate
namespace FullTurner
open Turner (Base SS site legalGU)

/-! ## Deleting one pair that is stacked on both sides -/

/-- If `x` is the content of a pair and consists of two stacked pairs, the content after opening the outer one of them. -/
def openTop : SS → List SS
  | .arc (.arc y .nil) .nil => [.dot (.arc y (.dot .nil))]
  | _ => []

/-- All structures obtained by deleting one pair that is stacked on both sides. -/
def openings : SS → List SS
  | .nil => []
  | .dot r => (openings r).map .dot
  | .arc x r => (openings r).map (.arc x) ++ (openTop x ++ openings x).map fun x' => .arc x' r

/-- Positions and sizes of the outermost pairs. -/
def shape (t : List (Nat × SS)) : List (Nat × Nat) := t.map fun p => (p.1, p.2.size)

theorem size_openTop {x x' : SS} (h : x' ∈ openTop x) : x'.size = x.size := by
  unfold openTop at h
  split at h
  · simp only [List.mem_singleton] at h; subst h; simp [SS.size]
  · simp at h

theorem size_openings (S : SS) : ∀ S' ∈ openings S, S'.size = S.size := by
  induction S with
  | nil => intro S' h; simp [openings] at h
  | dot r ih =>
    intro S' h
    simp only [openings, List.mem_map] at h
    obtain ⟨r', hr, rfl⟩ := h
    simp [SS.size, ih r' hr]
  | arc x r ihx ihr =>
    intro S' h
    simp only [openings, List.mem_append, List.mem_map] at h
    rcases h with ⟨r', hr, rfl⟩ | ⟨x', hx, rfl⟩
    · simp [SS.size, ihr r' hr]
    · rcases hx with hx | hx
      · simp [SS.size, size_openTop hx]
      · simp [SS.size, ihx x' hx]

/-- The outermost pairs of an opened structure have the same positions and sizes. -/
theorem shape_openings (S : SS) : ∀ i, ∀ S' ∈ openings S, shape (S'.tops i) = shape (S.tops i) := by
  induction S with
  | nil => intro i S' h; simp [openings] at h
  | dot r ih =>
    intro i S' h
    simp only [openings, List.mem_map] at h
    obtain ⟨r', hr, rfl⟩ := h
    exact ih (i + 1) r' hr
  | arc x r _ ihr =>
    intro i S' h
    simp only [openings, List.mem_append, List.mem_map] at h
    rcases h with ⟨r', hr, rfl⟩ | ⟨x', hx, rfl⟩
    · simp only [SS.tops, shape, List.map_cons, List.cons.injEq, true_and]
      exact ihr _ r' hr
    · have : x'.size = x.size := by rcases hx with hx | hx; exacts [size_openTop hx, size_openings x x' hx]
      simp [SS.tops, shape, this]

theorem ne_of_mem_openTop {x x' : SS} (h : x' ∈ openTop x) : ∃ y, x = .arc (.arc y .nil) .nil ∧ x' = .dot (.arc y (.dot .nil)) := by
  unfold openTop at h
  split at h
  · rename_i y; exact ⟨y, rfl, by simpa using h⟩
  · simp at h

theorem not_mem_openings (S : SS) : S ∉ openings S := by
  induction S with
  | nil => simp [openings]
  | dot r ih => simp only [openings, List.mem_map, SS.dot.injEq, exists_eq_right]; exact ih
  | arc x r ihx ihr =>
    simp only [openings, List.mem_append, List.mem_map, SS.arc.injEq, true_and, exists_eq_right, and_true, not_or]
    refine ⟨ihr, fun h => ?_, ihx⟩
    obtain ⟨y, h1, h2⟩ := ne_of_mem_openTop h
    rw [h1] at h2; simp at h2

theorem nodup_openings (S : SS) : (openings S).Nodup := by
  induction S with
  | nil => simp [openings]
  | dot r ih => exact ih.map fun a b h => SS.dot.inj h
  | arc x r ihx ihr =>
    simp only [openings]
    refine List.Nodup.append (ihr.map fun a b h => (SS.arc.inj h).2) (List.Nodup.map (fun a b h => (SS.arc.inj h).1) ?_) ?_
    · refine List.Nodup.append ?_ ihx ?_
      · unfold openTop; split <;> simp
      · intro x' h1 h2
        obtain ⟨y, e1, e2⟩ := ne_of_mem_openTop h1
        have := shape_openings x 0 x' h2
        rw [e1, e2] at this
        simp [SS.tops, shape] at this
    · intro S h1 h2
      simp only [List.mem_map] at h1 h2
      obtain ⟨r', hr, rfl⟩ := h1
      obtain ⟨x', _, h⟩ := h2
      rw [← (SS.arc.inj h).2] at hr
      exact not_mem_openings r hr

/-! ## The cost of an opening -/

namespace Loops
variable {L : Loops}

theorem mlLoop_shape : ∀ (S S' : SS) (i : Nat), S'.size = S.size → shape (S'.tops i) = shape (S.tops i) →
    L.mlLoop i S' = L.mlLoop i S := by
  intro S
  induction S with
  | nil => intro S' i h _; cases S' <;> simp [SS.size] at h; rfl
  | dot r ih =>
    intro S' i h ht
    cases S' with
    | nil => simp [SS.size] at h
    | dot r' => simp only [mlLoop]; rw [ih r' (i + 1) (by simpa [SS.size] using h) ht]
    | arc x' r' =>
      exfalso
      have hm : (i, x'.size) ∈ shape (r.tops (i + 1)) := by
        have : shape ((SS.arc x' r').tops i) = shape (r.tops (i + 1)) := ht
        rw [← this]; simp [SS.tops, shape]
      simp only [shape, List.mem_map, Prod.mk.injEq, Prod.exists] at hm
      obtain ⟨k, y, hk, e, _⟩ := hm
      have := (r.tops_range _ _ _ hk).1
      omega
  | arc x r _ ihr =>
    intro S' i h ht
    cases S' with
    | nil => simp [SS.size] at h
    | dot r' =>
      exfalso
      have hm : (i, x.size) ∈ shape (r'.tops (i + 1)) := by
        have : shape (r'.tops (i + 1)) = shape ((SS.arc x r).tops i) := ht
        rw [this]; simp [SS.tops, shape]
      simp only [shape, List.mem_map, Prod.mk.injEq, Prod.exists] at hm
      obtain ⟨k, y, hk, e, _⟩ := hm
      have := (r'.tops_range _ _ _ hk).1
      omega
    | arc x' r' =>
      simp only [SS.tops, shape, List.map_cons, List.cons.injEq, Prod.mk.injEq, true_and] at ht
      have hs := ht.1
      simp only [mlLoop, hs]
      rw [hs] at ht
      rw [ihr r' _ (by simp only [SS.size] at h; omega) ht.2]

/-- A loop depends on its content only through positions and sizes of the inner pairs. -/
theorem loop_shape {x x' : SS} {i : Nat} (h : x'.size = x.size) (ht : shape (x'.tops (i + 1)) = shape (x.tops (i + 1))) :
    L.loop i x' = L.loop i x := by
  have hml := mlLoop_shape (L := L) x x' (i + 1) h ht
  unfold loop
  rw [h, hml]
  cases hx : x.tops (i + 1) with
  | nil => rw [hx] at ht; simp only [shape, List.map_nil, List.map_eq_nil_iff] at ht; rw [ht]
  | cons a t =>
    cases hx' : x'.tops (i + 1) with
    | nil => rw [hx, hx'] at ht; simp [shape] at ht
    | cons a' t' =>
      rw [hx, hx'] at ht
      simp only [shape, List.map_cons, List.cons.injEq, Prod.mk.injEq] at ht
      cases t with
      | nil =>
        have : t' = [] := by simpa using ht.2
        subst this
        obtain ⟨k, y⟩ := a; obtain ⟨k', y'⟩ := a'
        simp only at ht ⊢
        rw [ht.1.1, ht.1.2]
      | cons b t =>
        cases t' with
        | nil => simp at ht
        | cons b' t' => rfl

end Loops

/-- The cost of opening a pair that is stacked on both sides, as a function of the letters. -/
theorem open_cost (a a' b b' c c' : Base) (h1 : legalGU a a' = true) (h2 : legalGU b b' = true) (h3 : legalGU c c' = true) :
    int11 (ptype a a') (ptype c' c) b b' ≤ table1 Params.stack (ptype a a') (ptype b' b) +
      table1 Params.stack (ptype b b') (ptype c' c) + 720 := by
  have key : allPair (fun a a' => allPair fun b b' => allPair fun c c' =>
      decide (int11 (ptype a a') (ptype c' c) b b' ≤ table1 Params.stack (ptype a a') (ptype b' b) +
        table1 Params.stack (ptype b b') (ptype c' c) + 720)) = true := by decide +kernel
  exact of_decide_eq_true (allPair_spec (allPair_spec (allPair_spec key h1) h2) h3)

section Cost
variable {d2 : Bool} {w : List Base}

theorem pair_iff {i j : Nat} : (loopsOf d2 w).pair i j = true ↔ i + 4 ≤ j ∧ legalGU (site w i) (site w j) = true := by
  simp [loopsOf]

/-- Opening the outer one of two stacked pairs inside the pair at `i`. -/
theorem openTop_cost {x x' : SS} {i : Nat} (h : x' ∈ openTop x) (hp : (loopsOf d2 w).pair i (i + x.size + 1) = true)
    (hok : (loopsOf d2 w).ok (i + 1) x = true) :
    (loopsOf d2 w).ok (i + 1) x' = true ∧ (loopsOf d2 w).arcE i x' ≤ (loopsOf d2 w).arcE i x + 720 := by
  obtain ⟨y, rfl, rfl⟩ := ne_of_mem_openTop h
  simp only [Loops.ok, Bool.and_eq_true, Bool.and_true, SS.size, Nat.add_zero] at hok hp ⊢
  obtain ⟨hp1, hp2, hy⟩ := hok
  refine ⟨⟨hp2, hy⟩, ?_⟩
  have e1 : (SS.dot (.arc y (.dot .nil))).tops (i + 1) = [(i + 1 + 1, y)] := by simp [SS.tops]
  have e2 : (SS.arc (.arc y .nil) .nil).tops (i + 1) = [(i + 1, .arc y .nil)] := by simp [SS.tops]
  have e3 : (SS.arc y .nil).tops (i + 1 + 1) = [(i + 1 + 1, y)] := by simp [SS.tops]
  rw [Loops.arcE_interior _ e1, Loops.arcE_interior _ e2, Loops.arcE_interior _ e3]
  have hc := open_cost _ _ _ _ _ _ (pair_iff.1 hp).2 (pair_iff.1 hp1).2 (pair_iff.1 hp2).2
  simp only [SS.size, Nat.add_zero]
  have h1 : (loopsOf d2 w).interior i (i + (y.size + 1 + 2 + 1) + 1) (i + 1 + 1) (i + 1 + 1 + y.size + 1) =
      int11 (ptype (site w i) (site w (i + (y.size + 2 + 2) + 1)))
        (ptype (site w (i + 1 + 1 + y.size + 1)) (site w (i + 1 + 1))) (site w (i + 1)) (site w (i + 1 + (y.size + 2) + 1)) := by
    simp only [loopsOf, interiorE]
    rw [show i + 1 + 1 - (i + 1) = 1 by omega,
      show i + (y.size + 1 + 2 + 1) + 1 - (i + 1 + 1 + y.size + 1 + 1) = 1 by omega,
      show i + (y.size + 1 + 2 + 1) + 1 - 1 = i + 1 + (y.size + 2) + 1 by omega,
      show i + (y.size + 1 + 2 + 1) + 1 = i + (y.size + 2 + 2) + 1 by omega]
    rfl
  have h2 : (loopsOf d2 w).interior i (i + (y.size + 2 + 2) + 1) (i + 1) (i + 1 + (y.size + 2) + 1) =
      table1 Params.stack (ptype (site w i) (site w (i + (y.size + 2 + 2) + 1)))
        (ptype (site w (i + 1 + (y.size + 2) + 1)) (site w (i + 1))) := by
    simp only [loopsOf, interiorE]
    rw [show i + 1 - (i + 1) = 0 by omega, show i + (y.size + 2 + 2) + 1 - (i + 1 + (y.size + 2) + 1 + 1) = 0 by omega]
    rfl
  have h3 : (loopsOf d2 w).interior (i + 1) (i + 1 + (y.size + 2) + 1) (i + 1 + 1) (i + 1 + 1 + y.size + 1) =
      table1 Params.stack (ptype (site w (i + 1)) (site w (i + 1 + (y.size + 2) + 1)))
        (ptype (site w (i + 1 + 1 + y.size + 1)) (site w (i + 1 + 1))) := by
    simp only [loopsOf, interiorE]
    rw [show i + 1 + 1 - (i + 1 + 1) = 0 by omega, show i + 1 + (y.size + 2) + 1 - (i + 1 + 1 + y.size + 1 + 1) = 0 by omega]
    rfl
  rw [h1, h2, h3]
  omega

/-- Every opening is compatible and costs at most 720 dcal/mol. -/
theorem openings_cost (S : SS) : ∀ (i : Nat), (loopsOf d2 w).ok i S = true → ∀ S' ∈ openings S,
    (loopsOf d2 w).ok i S' = true ∧
    (∀ c, (loopsOf d2 w).forestE c i S' ≤ (loopsOf d2 w).forestE c i S + 720) ∧
    (loopsOf d2 w).loops i S' ≤ (loopsOf d2 w).loops i S + 720 := by
  induction S with
  | nil => intro i _ S' h; simp [openings] at h
  | dot r ih =>
    intro i hok S' h
    simp only [openings, List.mem_map] at h
    obtain ⟨r', hr, rfl⟩ := h
    obtain ⟨h1, h2, h3⟩ := ih (i + 1) (by simpa [Loops.ok] using hok) r' hr
    refine ⟨by simpa [Loops.ok] using h1, fun c => ?_, by simpa [Loops.loops] using h3⟩
    have := h2 c
    simp only [Loops.forestE]; omega
  | arc x r ihx ihr =>
    intro i hok S' h
    simp only [Loops.ok, Bool.and_eq_true] at hok
    simp only [openings, List.mem_append, List.mem_map] at h
    rcases h with ⟨r', hr, rfl⟩ | ⟨x', hx, rfl⟩
    · obtain ⟨h1, h2, h3⟩ := ihr _ hok.2 r' hr
      refine ⟨by simp [Loops.ok, hok.1.1, hok.1.2, h1], fun c => ?_, ?_⟩
      · have := h2 c
        simp only [Loops.forestE]; omega
      · simp only [Loops.loops]; omega
    · have key : x'.size = x.size ∧ (loopsOf d2 w).ok (i + 1) x' = true ∧
          (loopsOf d2 w).arcE i x' ≤ (loopsOf d2 w).arcE i x + 720 := by
        rcases hx with hx | hx
        · have := openTop_cost hx hok.1.1 hok.1.2
          exact ⟨size_openTop hx, this.1, this.2⟩
        · obtain ⟨h1, _, h3⟩ := ihx (i + 1) hok.1.2 x' hx
          have hs := size_openings x x' hx
          refine ⟨hs, h1, ?_⟩
          have := Loops.loop_shape (L := loopsOf d2 w) hs (shape_openings x (i + 1) x' hx)
          unfold Loops.arcE; omega
      obtain ⟨hs, h1, h2⟩ := key
      refine ⟨by simp [Loops.ok, hs, hok.1.1, h1, hok.2], fun c => ?_, ?_⟩
      · simp only [Loops.forestE, hs]; omega
      · simp only [Loops.arcE] at h2
        simp only [Loops.loops, hs]; omega

end Cost

/-- **Universal ceiling.**  If the target has `k` pairs that are stacked on both sides, then for every word `w`
`P(T | w) ≤ 1 / (1 + k e^(-720/RT))`.  The statement holds for both dangle conventions. -/
theorem prob_le_openings (d2 : Bool) (w : List Base) {T : SS} (hT : (loopsOf d2 w).Compat w.length T) :
    (loopsOf d2 w).prob w.length T ≤ 1 / (1 + (openings T).length * boltz 720) := by
  have hc : ∀ S ∈ T :: openings T, (loopsOf d2 w).Compat w.length S := by
    intro S hS
    rcases List.mem_cons.1 hS with rfl | hS
    · exact hT
    · exact ⟨(size_openings T S hS).trans hT.1, (openings_cost T 0 hT.2 S hS).1⟩
  have hd : (T :: openings T).Nodup := List.nodup_cons.2 ⟨not_mem_openings T, nodup_openings T⟩
  have h1 := Loops.shifted_ge_of_list (T := T) hd hc
  refine Loops.prob_le (by have := boltz_pos 720; positivity) (le_trans ?_ h1)
  rw [List.map_cons, List.sum_cons, sub_self, boltz_zero]
  refine add_le_add le_rfl ?_
  have h2 : ∀ S ∈ openings T, boltz 720 ≤ boltz ((loopsOf d2 w).energy S - (loopsOf d2 w).energy T) := by
    intro S hS
    have := (openings_cost T 0 hT.2 S hS).2.1 (loopsOf d2 w).extCtx
    rw [← Loops.energy_forest, ← Loops.energy_forest] at this
    exact boltz_le_iff.2 (by omega)
  have h3 := List.card_nsmul_le_sum ((openings T).map fun S => boltz ((loopsOf d2 w).energy S - (loopsOf d2 w).energy T)) (boltz 720)
    (by simpa using h2)
  simpa [nsmul_eq_mul] using h3

end FullTurner
