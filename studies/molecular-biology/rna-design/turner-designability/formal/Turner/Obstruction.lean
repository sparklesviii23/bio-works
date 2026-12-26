/-
Local obstructions and a gap ceiling, for targets of every size.

* `short_hairpin_undesignable`: an outermost hairpin with one or two pairs excludes a design.
* `bulge_undesignable`, `bulge_undesignable_mirror`: an outermost stem of two pairs followed by a
  bulge of four or more sites excludes a design, whatever stands inside and outside.
* `gap_ceiling`: if some outermost pair is stacked on an inner pair, no word has a gap above 342.
Author: Pomirleanu Vlad-Andrei
-/
import Turner.Inflate
namespace Turner

/-- Replace one segment of the exterior loop. -/
theorem unique_replace {M : Model} {w : List Base} {A P P' B : SS} {g : Int}
    (h : M.Unique w (A.append (P.append B)) g) (hs : P'.size = P.size) (hne : P' ≠ P)
    (hok : M.ok (site w) A.size P' = true) :
    M.forestE (site w) M.extCtx A.size P + g ≤ M.forestE (site w) M.extCtx A.size P' := by
  have hT := h.2.1.2
  simp only [ok_append, Bool.and_eq_true, Nat.zero_add] at hT
  have hc : M.Compat w (A.append (P'.append B)) := by
    refine ⟨by rw [← h.2.1.1]; simp [hs], ?_⟩
    simp only [ok_append, Bool.and_eq_true, Nat.zero_add]
    exact ⟨hT.1, hok, by rw [hs]; exact hT.2.2⟩
  have h1 := h.2.2 _ hc fun e => hne (SS.append_inj_right B hs (SS.append_inj A e))
  simp only [energy_forest, forestE_append, hs, Nat.zero_add] at h1
  omega

theorem stack_ge (x y u v : Base) : -342 ≤ stack x y u v := by
  cases x <;> cases y <;> cases u <;> cases v <;> decide

theorem terminal_nonneg (x y : Base) : 0 ≤ terminal x y := by unfold terminal; split <;> decide

theorem frayed_le (x y u v : Base) : terminal u v - terminal x y - stack x y u v ≤ 342 := by
  cases x <;> cases y <;> cases u <;> cases v <;> decide

theorem arcE_stack (M : Model) (f : Nat → Base) (i : Nat) (y : SS) :
    M.arcE f i (.arc y .nil) =
      M.interior 0 0 (f i) (f (i + y.size + 3)) (f (i + 1)) (f (i + y.size + 2)) + M.arcE f (i + 1) y := by
  have := arcE_single M f i 0 0 y
  simp only [dots, SS.append, Nat.add_zero] at this
  rw [this, show i + 1 + y.size + 1 = i + y.size + 2 by omega]

/-- **Short hairpins.**  No target with an outermost hairpin of one or two pairs is designable. -/
theorem short_hairpin_undesignable (A B : SS) (L p : Nat) (hp : p = 1 ∨ p = 2) :
    ¬ TurnerDesignable (A.append ((hairpin p L).append B)) := by
  rintro ⟨w, g, h⟩
  have hg := h.1
  have hT := h.2.1.2
  simp only [ok_append, Bool.and_eq_true, Nat.zero_add] at hT
  have h1 := unique_replace (P' := dots (2 * p + L)) h (by simp [hairpin])
    (by rcases hp with rfl | rfl <;> simp [hairpin, stem, dots, show 2 * 1 + L = L + 2 by omega, show 2 * 2 + L = L + 4 by omega])
    (ok_dots _ _ _ _)
  rw [forestE_dots] at h1
  have hu : turner2004.extCtx.u = 0 := rfl
  rw [hu, Int.mul_zero] at h1
  have hθ : turner2004.theta = 3 := rfl
  rcases hp with rfl | rfl
  · have hL : 3 ≤ L := by
      have := hT.2.1
      simp only [hairpin, stem, Model.ok, Bool.and_eq_true, decide_eq_true_eq, size_dots, hθ] at this
      exact this.1.1.2
    simp only [hairpin, stem, Model.forestE] at h1
    rw [turner2004.arcE_hairpin (site w) (by simp)] at h1
    simp only [turner2004, Model.extCtx, size_dots] at h1
    have := hairpinInit_ge hL
    have := terminal_nonneg (site w A.size) (site w (A.size + L + 1))
    omega
  · have hL : 3 ≤ L := by
      have := hT.2.1
      simp only [hairpin, stem, Model.ok, Bool.and_eq_true, decide_eq_true_eq, size_dots, hθ] at this
      exact this.1.2.1.1.2
    simp only [hairpin, stem, Model.forestE, arcE_stack] at h1
    rw [turner2004.arcE_hairpin (site w) (by simp)] at h1
    simp only [turner2004, Model.extCtx, size_dots, interiorEnergy, SS.size] at h1
    have := hairpinInit_ge hL
    have := terminal_nonneg (site w A.size) (site w (A.size + (L + 0 + 2) + 1))
    have := terminal_nonneg (site w (A.size + 1)) (site w (A.size + 1 + L + 1))
    have := stack_ge (site w A.size) (site w (A.size + L + 3)) (site w (A.size + 1)) (site w (A.size + L + 2))
    omega

theorem bulgeInit_ge4 {b : Nat} (h : 4 ≤ b) : 360 ≤ bulgeInit b :=
  le_initiation (by decide) (by decide) h

theorem interior_bulge_left {b : Nat} (h : 2 ≤ b) (x y u v : Base) :
    interiorEnergy b 0 x y u v = bulgeInit b + terminal x y + terminal u v := by
  obtain ⟨c, rfl⟩ : ∃ c, b = c + 2 := ⟨b - 2, by omega⟩
  simp [interiorEnergy]

theorem interior_bulge_right {b : Nat} (h : 2 ≤ b) (x y u v : Base) :
    interiorEnergy 0 b x y u v = bulgeInit b + terminal x y + terminal u v := by
  obtain ⟨c, rfl⟩ : ∃ c, b = c + 2 := ⟨b - 2, by omega⟩
  simp [interiorEnergy]

/-- **Bulges.**  An outermost stem of two pairs with a bulge of `b ≥ 4` sites behind it never pays:
the bulge costs at least 360, the stack returns at most 342. -/
theorem bulge_undesignable (A B x : SS) (b : Nat) (hb : 4 ≤ b) :
    ¬ TurnerDesignable (A.append ((stem 2 ((dots b).append (.arc x .nil))).append B)) := by
  rintro ⟨w, g, h⟩
  have hg := h.1
  have hT := h.2.1.2
  simp only [ok_append, Bool.and_eq_true, stem, Model.ok, ok_dots, Bool.true_and, Bool.and_true, size_dots,
    Nat.zero_add] at hT
  have h1 := unique_replace (P' := (dots (b + 2)).append (.arc x (dots 2))) h (by simp [SS.size]; omega)
    (by rw [show b + 2 = (b + 1) + 1 by omega]; simp [stem, dots, SS.append])
    (by
      simp only [ok_append, ok_dots, Bool.true_and, size_dots, Model.ok, Bool.and_true, Bool.and_eq_true]
      have := hT.2.1.2.2
      rw [show A.size + (b + 2) = A.size + 1 + 1 + b by omega]; exact this)
  simp only [stem, forestE_append, forestE_dots, Model.forestE, arcE_stack, size_dots] at h1
  have e := arcE_single turner2004 (site w) (A.size + 1) b 0 x
  simp only [dots] at e
  rw [e] at h1
  simp only [turner2004, Model.extCtx, interior_bulge_left (show 2 ≤ b by omega), SS.size_append, SS.size, size_dots,
    Int.mul_zero, Int.add_zero, Int.zero_add] at h1
  simp only [interiorEnergy] at h1
  rw [show A.size + (b + 2) = A.size + 1 + 1 + b by omega] at h1
  have := bulgeInit_ge4 hb
  have := stack_ge (site w A.size) (site w (A.size + (b + (x.size + 0 + 2)) + 3)) (site w (A.size + 1))
    (site w (A.size + (b + (x.size + 0 + 2)) + 2))
  have := terminal_nonneg (site w A.size) (site w (A.size + (b + (x.size + 0 + 2) + 0 + 2) + 1))
  have := terminal_nonneg (site w (A.size + 1)) (site w (A.size + 1 + b + x.size + 0 + 3))
  omega

/-- The mirror image: the bulge on the 3' side. -/
theorem bulge_undesignable_mirror (A B x : SS) (b : Nat) (hb : 4 ≤ b) :
    ¬ TurnerDesignable (A.append ((stem 2 (.arc x (dots b))).append B)) := by
  rintro ⟨w, g, h⟩
  have hg := h.1
  have hT := h.2.1.2
  simp only [ok_append, Bool.and_eq_true, stem, Model.ok, ok_dots, Bool.and_true, Nat.zero_add] at hT
  have h1 := unique_replace (P' := (dots 2).append (.arc x (dots (b + 2)))) h (by simp [SS.size]; omega)
    (by simp [stem, dots, SS.append])
    (by
      simp only [ok_append, ok_dots, Bool.true_and, size_dots, Model.ok, Bool.and_true, Bool.and_eq_true]
      rw [show A.size + 2 = A.size + 1 + 1 by omega]; exact hT.2.1.2.2)
  simp only [stem, forestE_append, forestE_dots, Model.forestE, arcE_stack, size_dots] at h1
  have e := arcE_single turner2004 (site w) (A.size + 1) 0 b x
  simp only [dots, SS.append] at e
  rw [e] at h1
  simp only [turner2004, Model.extCtx, interior_bulge_right (show 2 ≤ b by omega), SS.size, size_dots,
    Int.mul_zero, Int.add_zero, Int.zero_add] at h1
  simp only [interiorEnergy, Nat.add_zero] at h1
  rw [show A.size + 2 = A.size + 1 + 1 by omega] at h1
  have := bulgeInit_ge4 hb
  have := stack_ge (site w A.size) (site w (A.size + (x.size + b + 2) + 3)) (site w (A.size + 1))
    (site w (A.size + (x.size + b + 2) + 2))
  have := terminal_nonneg (site w A.size) (site w (A.size + (x.size + b + 2 + 2) + 1))
  have := terminal_nonneg (site w (A.size + 1)) (site w (A.size + 1 + x.size + b + 3))
  omega

/-- **Gap ceiling.**  If an outermost pair is stacked on an inner pair, opening it costs at most
342 dcal/mol, so no word has a larger gap. -/
theorem gap_ceiling (A B x : SS) {w : List Base} {g : Int}
    (h : UniqueMFE w (A.append ((stem 2 x).append B)) g) : g ≤ 342 := by
  have hT := h.2.1.2
  simp only [ok_append, Bool.and_eq_true, stem, Model.ok, Bool.and_true, Nat.zero_add] at hT
  have h1 := unique_replace (P' := .dot (.arc x (.dot .nil))) h (by simp [stem, SS.size]) (by simp [stem])
    (by simp only [Model.ok, Bool.and_true, Bool.and_eq_true]; exact hT.2.1.2)
  simp only [stem, Model.forestE, arcE_stack] at h1
  simp only [turner2004, Model.extCtx, interiorEnergy, SS.size, Int.add_zero, Int.zero_add] at h1
  have := frayed_le (site w A.size) (site w (A.size + x.size + 3)) (site w (A.size + 1)) (site w (A.size + x.size + 2))
  rw [show A.size + (x.size + 0 + 2) + 1 = A.size + x.size + 3 by omega,
    show A.size + 1 + x.size + 1 = A.size + x.size + 2 by omega] at h1
  omega

end Turner
