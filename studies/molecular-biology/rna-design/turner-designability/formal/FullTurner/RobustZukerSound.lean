/-
Robust Zuker soundness: one certificate for the worst case proves that the target is the unique optimum for every table of loop energies
within `±δ` of Turner 2004.

* `robust_unique`: if the target is the unique optimum when its own loops cost `+δ` and all other loops `-δ`, then it is the unique optimum with
  the same gap for all loop energies within `±δ`.  The energy of unpaired sites in multiloops is one number for all structures; it needs
  both ends `-δ` and `+δ`, or only `-δ` if the target has no such sites.
* `robust_unique_iff`: the condition is also necessary if equal loops at different positions may have different errors.
* `robust_zuker`: the statement for `TurnerBall δ` from interval-DP certificates.
* `RadiusIs`, `radius_of_check`: the exact radius for independent errors of all loops.
* `radius_le_stacked`: no word and no target with a stacked outermost pair tolerates independent errors of 137 dcal/mol (1.37 kcal/mol).
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Robust
import FullTurner.Local
namespace FullTurner
open Turner (Base SS site legalGU Item stem)

section
variable {δ : Int} {n : Nat} {L : Loops} {T : SS} {b : Item → Bool} {g : Int}

/-- The target is the unique optimum with gap `g` for all loop energies within `±δ`. -/
def RobustUnique (δ : Int) (n : Nat) (L : Loops) (T : SS) (g : Int) : Prop := ∀ L', Near δ n L L' → L'.Unique n T g

/-- **Robust Zuker soundness**, for loop energies of one word within `±δ`. -/
theorem robust_unique (hb : MarksOf n T b) (h1 : (shiftBy δ (-δ) b L).Unique n T g)
    (h2 : mlSites T = 0 ∨ (shiftBy δ δ b L).Unique n T g) : RobustUnique δ n L T g := by
  intro L' hL
  have hp : L'.pair = (shiftBy δ (-δ) b L).pair := hL.pair
  have hp' : L'.pair = (shiftBy δ δ b L).pair := hL.pair
  have hT := (compat_congr hp).2 h1.2.1
  refine ⟨h1.1, hT, fun S hS hne => ?_⟩
  rcases robust_diff_ends hL hb hT.1 hS.1 with h | ⟨h, h'⟩
  · have := h1.2.2 S ((compat_congr hp).1 hS) hne; omega
  · rcases h2 with h2 | h2
    · omega
    · have := h2.2.2 S ((compat_congr hp').1 hS) hne; omega

/-- The worst case is one of the tables within `±δ`, so the criterion is exact. -/
theorem robust_unique_iff (h0 : 0 ≤ δ) (hb : MarksOf n T b) : RobustUnique δ n L T g ↔
    (shiftBy δ (-δ) b L).Unique n T g ∧ (shiftBy δ δ b L).Unique n T g :=
  ⟨fun h => ⟨h _ (near_shiftBy (by omega) (by omega) b n L), h _ (near_shiftBy (by omega) (by omega) b n L)⟩,
   fun h => robust_unique hb h.1 (Or.inr h.2)⟩

theorem RobustUnique.mono {ε : Int} (h : RobustUnique δ n L T g) (he : ε ≤ δ) : RobustUnique ε n L T g :=
  fun L' hL => h L' ⟨hL.pair, fun t ht => by have := hL.item t ht; omega⟩

end

/-- A rival that reaches the target in the worst case shows that the radius is smaller than `δ`. -/
theorem not_robust_of_rival {δ u : Int} {n : Nat} {L : Loops} {T S : SS} {b : Item → Bool} (h1 : -δ ≤ u) (h2 : u ≤ δ) (hS : L.Compat n S)
    (hne : S ≠ T) (hE : (shiftBy δ u b L).energy S ≤ (shiftBy δ u b L).energy T) : ¬ ∃ g, RobustUnique δ n L T g := by
  rintro ⟨g, h⟩
  have hu := h _ (near_shiftBy h1 h2 b n L)
  have := hu.2.2 S ((compat_congr (L := L) (L' := shiftBy δ u b L) rfl).2 hS) hne
  have := hu.1
  omega

/-- The robustness radius of the word `w` for the target `T`: the largest integer `δ` (dcal/mol) such that `T` is the unique optimum for all loop
energies within `±δ`, if every loop has its own error. -/
def RadiusIs (w : List Base) (T : SS) (δ : Int) : Prop :=
  (∃ g, RobustUnique δ w.length (full w) T g) ∧ ¬ ∃ g, RobustUnique (δ + 1) w.length (full w) T g

/-- The complete check for all tables within `±δ`.  `A` and `B` mark the loops of the target, `c` is the certificate for `-δ` on unpaired sites
in multiloops, `c'` the one for `+δ`; the latter is needed only if the target has such sites. -/
def robustCheck (δ : Int) (w : List Base) (T : SS) (g : Int) (A B : Nat) (c : Cert) (c' : Option Cert) : Bool :=
  markCheck w.length T A B && uniqueCheck (shiftBy δ (-δ) (tableMark A B) (full w)) w.length T g c &&
  match c' with
  | none => Nat.beq (mlSites T) 0
  | some c' => uniqueCheck (shiftBy δ δ (tableMark A B) (full w)) w.length T g c'

section
variable {δ : Int} {w : List Base} {T : SS} {g : Int} {A B : Nat} {c : Cert} {c' : Option Cert}

theorem robust_of_check (h : robustCheck δ w T g A B c c' = true) : RobustUnique δ w.length (full w) T g := by
  simp only [robustCheck, Bool.and_eq_true] at h
  refine robust_unique (marks_of_check h.1.1) (unique_of_check h.1.2) ?_
  cases c' with
  | none => exact Or.inl (Nat.eq_of_beq_eq_true h.2)
  | some c' => exact Or.inr (unique_of_check h.2)

/-- For every table within `±δ` of Turner 2004 the target is the unique optimum. -/
theorem RobustUnique.ball (h : RobustUnique δ w.length (full w) T g) {θ : ParamVector} (hθ : θ ∈ TurnerBall δ) : PerturbedMFE θ w T g :=
  h _ (near_of_ball hθ w)

/-- **Robust Zuker soundness.**  If the worst-case certificate is valid, `T` is the unique optimum of `w` with gap at least `g` for every table in
`TurnerBall δ` at the same time. -/
theorem robust_zuker (h : robustCheck δ w T g A B c c' = true) : ∀ θ ∈ TurnerBall δ, PerturbedMFE θ w T g :=
  fun _ hθ => (robust_of_check h).ball hθ
end

/-- The check for the second half of `RadiusIs`. -/
def rivalReaches (δ u : Int) (w : List Base) (T S : SS) (A B : Nat) : Bool :=
  decide (-δ ≤ u) && decide (u ≤ δ) && decide (Compat w S) && decide (S ≠ T) &&
  decide ((shiftBy δ u (tableMark A B) (full w)).energy S ≤ (shiftBy δ u (tableMark A B) (full w)).energy T)

theorem radius_of_check {δ u : Int} {w : List Base} {T S : SS} {g : Int} {A B : Nat} {c : Cert} {c' : Option Cert}
    (h : robustCheck δ w T g A B c c' = true) (h' : rivalReaches (δ + 1) u w T S A B = true) : RadiusIs w T δ := by
  simp only [rivalReaches, Bool.and_eq_true, decide_eq_true_eq] at h'
  exact ⟨⟨g, robust_of_check h⟩, not_robust_of_rival h'.1.1.1.1 h'.1.1.1.2 h'.1.1.2 h'.1.2 h'.2⟩

/-! ## A limit for all words -/

/-- **Robustness ceiling.**  If an outermost pair of the target is stacked on an inner pair, no word keeps the target as its unique optimum for all
independent errors of 137 dcal/mol: opening this pair costs at most 410 and changes three loop terms. -/
theorem radius_le_stacked {w : List Base} (P Q x : SS) {δ g : Int} (h0 : 0 ≤ δ)
    (h : RobustUnique δ w.length (full w) (P.append ((stem 2 x).append Q)) g) : δ ≤ 136 := by
  have hself : (full w).Unique w.length (P.append ((stem 2 x).append Q)) g :=
    h _ ⟨rfl, fun t _ => by omega⟩
  obtain ⟨h1, h2⟩ := fray_spec P Q x hself.2.1
  -- the table with `+δ` for the two terms of the target and `-δ` for the term of the rival
  let L' : Loops := { full w with
    ext := fun i j => (full w).ext i j + if i = P.size ∧ j = P.size + (x.size + 2) + 1 then δ else if i = P.size + 1 ∧ j = P.size + 1 + x.size + 1 then -δ else 0
    interior := fun i j k l => (full w).interior i j k l +
      if i = P.size ∧ j = P.size + x.size + 3 ∧ k = P.size + 1 ∧ l = P.size + x.size + 2 then δ else 0 }
  have hL : Near δ w.length (full w) L' := by
    refine ⟨rfl, fun t _ => ?_⟩
    cases t <;> simp only [Loops.item, L'] <;> omega
  have hu := h L' hL
  have hok : L'.ok P.size (SS.dot (.arc x (.dot .nil))) = true := by
    have := h1.2
    rw [ok_congr (L := full w) (L' := L') rfl]
    simp only [Loops.ok_append, Bool.and_eq_true, Nat.zero_add] at this
    exact this.2.1
  have h3 := Loops.unique_replace (P' := .dot (.arc x (.dot .nil))) hu (by simp [stem, SS.size]) (by simp [stem]) hok
  have hf : (full w).forestE (full w).extCtx P.size (SS.dot (.arc x (.dot .nil))) ≤ (full w).forestE (full w).extCtx P.size (stem 2 x) + 410 := by
    have hr := Loops.replace_spec (P' := .dot (.arc x (.dot .nil))) hself.2.1 (by simp [stem, SS.size])
      (by rw [← ok_congr (L := full w) (L' := L') rfl]; exact hok)
    have := hr.2
    split at h2 <;> omega
  have ea : L'.arcE (P.size + 1) x = (full w).arcE (P.size + 1) x := by
    have key : ∀ (S : SS) i, P.size < i → ((S.arcItems i).map L'.item).sum = ((S.arcItems i).map (full w).item).sum := by
      intro S i hi
      congr 1
      refine List.map_congr_left fun t ht => ?_
      have hlow : ∀ (S : SS) i, P.size < i → ∀ t ∈ S.arcItems i, ∀ a, closeKey t = some a → P.size < a := by
        intro S
        induction S with
        | nil => intro i _ t h; simp [SS.arcItems] at h
        | dot r ih => intro i hi t h; exact ih (i + 1) (by omega) t h
        | arc y r ihy ihr =>
          intro i hi t h a ha
          simp only [SS.arcItems, List.mem_append] at h
          rcases h with h | h | h
          · unfold SS.loopItems at h
            split at h
            · obtain rfl := List.mem_singleton.1 h; simp only [closeKey, Option.some.injEq] at ha; omega
            · obtain rfl := List.mem_singleton.1 h; simp only [closeKey, Option.some.injEq] at ha; omega
            · rcases List.mem_cons.1 h with rfl | h
              · simp only [closeKey, Option.some.injEq] at ha; omega
              · have := count_close_ml a y (i + 1)
                rw [List.countP_eq_zero] at this
                exact absurd ha (by simpa using this t h)
          · exact ihy (i + 1) (by omega) t h a ha
          · exact ihr _ (by omega) t h a ha
      have hnoext : ∀ (S : SS) i, ∀ t ∈ S.arcItems i, ∀ a b, t ≠ .ext a b := by
        intro S
        induction S with
        | nil => intro i t h; simp [SS.arcItems] at h
        | dot r ih => intro i t h; exact ih (i + 1) t h
        | arc y r ihy ihr =>
          intro i t h a b e
          subst e
          simp only [SS.arcItems, List.mem_append] at h
          rcases h with h | h | h
          · unfold SS.loopItems at h
            split at h
            · simp at h
            · simp at h
            · rcases List.mem_cons.1 h with h | h
              · simp at h
              · have : ∀ (S : SS) i, Item.ext a b ∉ S.mlItems i := by
                  intro S
                  induction S with
                  | nil => intro i; simp [SS.mlItems]
                  | dot r ih => intro i; simp [SS.mlItems, ih]
                  | arc z r _ ihr => intro i; simp [SS.mlItems, ihr]
                exact this _ _ h
          · exact ihy (i + 1) _ h a b rfl
          · exact ihr _ _ h a b rfl
      cases t with
      | ext a b => exact absurd rfl (hnoext S i _ ht a b)
      | interior a b k l =>
        have := hlow S i hi _ ht a rfl
        simp only [Loops.item, L']
        rw [ite_eq_right (by omega)]; omega
      | _ => rfl
    have hs := key (.arc x .nil) (P.size + 1) (by omega)
    simp only [Loops.sum_arcItems, Loops.loops] at hs
    simp only [Loops.arcE]
    omega
  have hu0 : L'.extCtx.u = 0 := rfl
  have hu1 : (full w).extCtx.u = 0 := rfl
  simp only [stem, Loops.forestE, Loops.arcE_stack, SS.size, Nat.add_zero, hu0, hu1, ea] at h3 hf
  have e1 : L'.extCtx.br P.size (P.size + (x.size + 2) + 1) = (full w).extCtx.br P.size (P.size + (x.size + 2) + 1) + δ := by
    simp [Loops.extCtx, L']
  have e2 : L'.extCtx.br (P.size + 1) (P.size + 1 + x.size + 1) = (full w).extCtx.br (P.size + 1) (P.size + 1 + x.size + 1) - δ := by
    simp [Loops.extCtx, L']; omega
  have e3 : L'.interior P.size (P.size + x.size + 3) (P.size + 1) (P.size + x.size + 2) =
      (full w).interior P.size (P.size + x.size + 3) (P.size + 1) (P.size + x.size + 2) + δ := by simp [L']
  rw [e1, e2, e3] at h3
  have := hself.1
  omega

end FullTurner
