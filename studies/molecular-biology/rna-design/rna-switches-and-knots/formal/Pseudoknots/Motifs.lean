/-
What happens to secondary structures, and to the classical motifs `m5` and `m3•`, when crossing arcs are allowed (`θ = 0`, strict Watson-Crick pairs).

* `four_pairs_undesignable`: no secondary structure with four or more pairs is designable among two-page matchings.  With three pairs designs exist (`three_pairs_designable`).
* `m5_undesignable`, `m3dot_undesignable`: in particular a loop with five arcs, and a loop with three arcs and an unpaired site, stay obstructions.  They are no longer special:
  already the plain helix `(((())))` has no design (`helix4_undesignable`), although it is designable among secondary structures.
The proof of the first theorem removes innermost arcs until four pairs are left; for these a finite table of rivals is checked by the kernel.
Author: Pomirleanu Vlad-Andrei
-/
import Pseudoknots.Combinatorial
import Switches.Defs
namespace Pseudoknots.Crossing
open Turner (Base SS site legalWC)
open FullTurner (arcs_range nodup_arcs)

/-! ## Secondary structures as matchings -/

/-- The set of arcs of a secondary structure. -/
def arcSet (T : SS) : Finset Arc := (T.arcs 0).toFinset

theorem length_arcs (T : SS) : ∀ i, (T.arcs i).length = T.pairs := by
  induction T with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r ihx ihr => intro i; simp only [SS.arcs, List.length_cons, List.length_append, ihx, ihr, SS.pairs]

theorem card_arcSet (T : SS) : (arcSet T).card = T.pairs := by rw [arcSet, List.toFinset_card_of_nodup (nodup_arcs T 0), length_arcs]

theorem matching_arcSet (T : SS) : Matching T.size (arcSet T) := by
  refine ⟨fun p hp => ?_, fun p hp q hq i h1 h2 => ?_⟩
  · have := arcs_range T 0 p (List.mem_toFinset.1 hp); omega
  · by_contra hne
    refine Switches.no_conflict T 0 (List.mem_toFinset.1 hp) (List.mem_toFinset.1 hq) ⟨hne, ?_⟩
    unfold Touch at h1 h2; omega

theorem noncrossing_arcSet (T : SS) : noncrossing (arcSet T) := fun p hp q hq h => by
  refine Switches.no_conflict T 0 (List.mem_toFinset.1 hp) (List.mem_toFinset.1 hq) ⟨fun e => ?_, ?_⟩
  · subst e; unfold Cross at h; omega
  · unfold Cross at h; omega

/-- No unpaired site. -/
def full : SS → Bool
  | .nil => true
  | .dot _ => false
  | .arc x r => full x && full r

theorem two_pairs_le (T : SS) : 2 * T.pairs ≤ T.size := by
  induction T with
  | nil => simp [SS.pairs, SS.size]
  | dot r ih => simp only [SS.pairs, SS.size]; omega
  | arc x r ihx ihr => simp only [SS.pairs, SS.size]; omega

theorem full_iff (T : SS) : full T = true ↔ T.size = 2 * T.pairs := by
  induction T with
  | nil => simp [full, SS.pairs, SS.size]
  | dot r _ => have := two_pairs_le r; simp only [full, SS.pairs, SS.size, Bool.false_eq_true, false_iff]; omega
  | arc x r ihx ihr =>
    have := two_pairs_le x; have := two_pairs_le r
    simp only [full, Bool.and_eq_true, ihx, ihr, SS.pairs, SS.size]; omega

/-! ## Removing an innermost arc -/

/-- Make room for two sites at the position `k`. -/
def shift (k j : ℕ) : ℕ := if j < k then j else j + 2

def shiftArc (k : ℕ) (p : Arc) : Arc := (shift k p.1, shift k p.2)

theorem shift_lt {k a b : ℕ} : shift k a < shift k b ↔ a < b := by unfold shift; split_ifs <;> omega
theorem shift_inj {k a b : ℕ} (h : shift k a = shift k b) : a = b := by unfold shift at h; split_ifs at h <;> omega
theorem shift_ne (k a : ℕ) : shift k a ≠ k ∧ shift k a ≠ k + 1 := by unfold shift; split_ifs <;> omega

theorem shiftArc_inj (k : ℕ) : Function.Injective (shiftArc k) := fun p q h => by
  simp only [shiftArc, Prod.mk.injEq] at h
  exact Prod.ext (shift_inj h.1) (shift_inj h.2)

theorem arcs_add (T : SS) : ∀ i, T.arcs (i + 2) = (T.arcs i).map fun p => (p.1 + 2, p.2 + 2) := by
  induction T with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r ihx ihr =>
    intro i
    simp only [SS.arcs, List.map_cons, List.map_append]
    rw [show i + 2 + 1 = i + 1 + 2 by omega, ihx, show i + 2 + x.size + 2 = i + x.size + 2 + 2 by omega, ihr, show i + 2 + x.size + 1 = i + x.size + 1 + 2 by omega]

/-- Every structure without unpaired sites arises from a smaller one by inserting an arc between neighbouring sites. -/
theorem exists_remove (T : SS) : full T = true → 1 ≤ T.pairs → ∃ T₀ k, full T₀ = true ∧ T₀.pairs + 1 = T.pairs ∧ k ≤ T₀.size ∧ T₀.size + 2 = T.size ∧
    ∀ b p, p ∈ T.arcs b ↔ p = (b + k, b + k + 1) ∨ ∃ q ∈ T₀.arcs b, p = shiftArc (b + k) q := by
  induction T with
  | nil => intro _ h; simp [SS.pairs] at h
  | dot r _ => intro h; simp [full] at h
  | arc x r ihx _ =>
    intro h _
    simp only [full, Bool.and_eq_true] at h
    -- arcs behind the inserted one
    have hshift : ∀ (c k : ℕ), k ≤ c → ∀ p, p ∈ r.arcs (c + 2) ↔ ∃ q ∈ r.arcs c, p = shiftArc k q := by
      intro c k hk p
      rw [arcs_add, List.mem_map]
      constructor
      · rintro ⟨q, hq, rfl⟩
        have := arcs_range r c q hq
        refine ⟨q, hq, ?_⟩
        simp only [shiftArc, shift, Prod.mk.injEq]; split_ifs <;> omega
      · rintro ⟨q, hq, rfl⟩
        have := arcs_range r c q hq
        refine ⟨q, hq, ?_⟩
        simp only [shiftArc, shift, Prod.mk.injEq]; split_ifs <;> omega
    cases hx : x with
    | nil =>
      refine ⟨r, 0, h.2, by simp only [SS.pairs]; omega, Nat.zero_le _, by simp only [SS.size]; omega, fun b p => ?_⟩
      simp only [SS.arcs, SS.size, List.nil_append, List.mem_cons, Nat.add_zero, hshift b b le_rfl p]
    | dot y => rw [hx] at h; simp [full] at h
    | arc y z =>
      rw [← hx]
      obtain ⟨x₀, k, a1, a2, a3, a4, a5⟩ := ihx h.1 (by rw [hx]; simp only [SS.pairs]; omega)
      refine ⟨.arc x₀ r, k + 1, by simp only [full, a1, h.2, Bool.and_self], by simp only [SS.pairs]; omega, by simp only [SS.size]; omega,
        by simp only [SS.size]; omega, fun b p => ?_⟩
      simp only [SS.arcs, List.mem_cons, List.mem_append, a5 (b + 1) p]
      rw [show b + x.size + 2 = b + x₀.size + 2 + 2 by omega, hshift (b + x₀.size + 2) (b + (k + 1)) (by omega) p, show b + 1 + k = b + (k + 1) by omega]
      have e : (b, b + x.size + 1) = shiftArc (b + (k + 1)) (b, b + x₀.size + 1) := by
        simp only [shiftArc, shift, Prod.mk.injEq]; split_ifs <;> omega
      constructor
      · rintro (rfl | (rfl | ⟨q, hq, rfl⟩) | ⟨q, hq, rfl⟩)
        · exact Or.inr ⟨_, Or.inl rfl, e⟩
        · exact Or.inl rfl
        · exact Or.inr ⟨q, Or.inr (Or.inl hq), rfl⟩
        · exact Or.inr ⟨q, Or.inr (Or.inr hq), rfl⟩
      · rintro (rfl | ⟨q, rfl | hq | hq, rfl⟩)
        · exact Or.inr (Or.inl (Or.inl rfl))
        · exact Or.inl e.symm
        · exact Or.inr (Or.inl (Or.inr ⟨q, hq, rfl⟩))
        · exact Or.inr (Or.inr ⟨q, hq, rfl⟩)

/-! ## Four pairs -/

/-- All structures with `k` pairs and without unpaired sites (the first argument bounds the depth of the recursion). -/
def fullTrees : ℕ → ℕ → List SS
  | 0, _ => []
  | _ + 1, 0 => [.nil]
  | F + 1, k + 1 => (List.range (k + 1)).flatMap fun a => (fullTrees F a).flatMap fun x => (fullTrees F (k - a)).map (.arc x)

theorem mem_fullTrees (T : SS) : full T = true → ∀ F, T.pairs < F → T ∈ fullTrees F T.pairs := by
  induction T with
  | nil =>
    intro _ F hF
    obtain ⟨G, rfl⟩ : ∃ G, F = G + 1 := ⟨F - 1, by omega⟩
    simp [SS.pairs, fullTrees]
  | dot r _ => intro h; simp [full] at h
  | arc x r ihx ihr =>
    intro h F hF
    simp only [full, Bool.and_eq_true] at h
    simp only [SS.pairs] at hF ⊢
    obtain ⟨G, rfl⟩ : ∃ G, F = G + 1 := ⟨F - 1, by omega⟩
    refine List.mem_flatMap.2 ⟨x.pairs, List.mem_range.2 (by omega), List.mem_flatMap.2 ⟨x, ihx h.1 G (by omega), List.mem_map.2 ⟨r, ?_, rfl⟩⟩⟩
    rw [show x.pairs + r.pairs - x.pairs = r.pairs by omega]
    exact ihr h.2 G (by omega)

/-- Two-page matchings on eight sites; the second entry is the page. -/
def table8 : List (List (Arc × Bool)) := [
  [((0, 1), false), ((2, 3), false), ((4, 5), false), ((6, 7), false)],
  [((0, 7), false), ((1, 2), false), ((3, 4), false), ((5, 6), false)],
  [((0, 1), false), ((2, 3), false), ((4, 7), false), ((5, 6), false)],
  [((0, 5), false), ((1, 2), false), ((3, 4), false), ((6, 7), false)],
  [((0, 3), false), ((1, 6), true), ((2, 5), true), ((4, 7), false)],
  [((0, 5), false), ((1, 4), false), ((2, 7), true), ((3, 6), true)],
  [((0, 7), false), ((1, 2), false), ((3, 6), false), ((4, 5), false)],
  [((0, 1), false), ((2, 5), false), ((3, 4), false), ((6, 7), false)],
  [((0, 1), false), ((2, 7), false), ((3, 4), false), ((5, 6), false)],
  [((0, 3), false), ((1, 2), false), ((4, 5), false), ((6, 7), false)],
  [((0, 7), false), ((1, 4), false), ((2, 3), false), ((5, 6), false)],
  [((0, 7), false), ((1, 6), false), ((2, 3), false), ((4, 5), false)],
  [((0, 1), false), ((2, 7), false), ((3, 6), false), ((4, 5), false)],
  [((0, 3), false), ((1, 2), false), ((4, 7), false), ((5, 6), false)],
  [((0, 5), false), ((1, 4), false), ((2, 3), false), ((6, 7), false)],
  [((0, 7), false), ((1, 6), false), ((2, 5), false), ((3, 4), false)],
  [((0, 1), false), ((2, 4), false), ((3, 7), true), ((5, 6), false)],
  [((0, 1), false), ((2, 6), false), ((3, 4), false), ((5, 7), true)],
  [((0, 1), false), ((2, 7), false), ((3, 5), false), ((4, 6), true)],
  [((0, 2), false), ((1, 3), true), ((4, 7), false), ((5, 6), false)],
  [((0, 2), false), ((1, 5), true), ((3, 4), false), ((6, 7), false)],
  [((0, 4), false), ((1, 2), false), ((3, 5), true), ((6, 7), false)],
  [((0, 4), false), ((1, 7), true), ((2, 3), false), ((5, 6), false)],
  [((0, 5), false), ((1, 3), false), ((2, 4), true), ((6, 7), false)],
  [((0, 6), false), ((1, 2), false), ((3, 7), true), ((4, 5), false)],
  [((0, 6), false), ((1, 7), true), ((2, 5), false), ((3, 4), false)],
  [((0, 7), false), ((1, 3), false), ((2, 6), true), ((4, 5), false)],
  [((0, 7), false), ((1, 5), false), ((2, 3), false), ((4, 6), true)],
  [((0, 2), false), ((1, 7), true), ((3, 6), false), ((4, 5), false)],
  [((0, 3), false), ((1, 2), false), ((4, 6), false), ((5, 7), true)],
  [((0, 6), false), ((1, 4), false), ((2, 3), false), ((5, 7), true)],
  [((0, 7), false), ((1, 6), false), ((2, 4), false), ((3, 5), true)],
  [((0, 1), false), ((2, 4), false), ((3, 6), true), ((5, 7), false)],
  [((0, 1), false), ((2, 6), false), ((3, 7), true), ((4, 5), false)],
  [((0, 2), false), ((1, 3), true), ((4, 6), false), ((5, 7), true)],
  [((0, 2), false), ((1, 4), true), ((3, 5), false), ((6, 7), false)],
  [((0, 3), false), ((1, 7), true), ((2, 4), true), ((5, 6), false)],
  [((0, 4), false), ((1, 2), false), ((3, 7), true), ((5, 6), false)],
  [((0, 1), false), ((2, 4), false), ((3, 5), true), ((6, 7), false)],
  [((0, 2), false), ((1, 4), true), ((3, 6), false), ((5, 7), true)],
  [((0, 2), false), ((1, 7), true), ((3, 4), false), ((5, 6), false)],
  [((0, 3), false), ((1, 7), true), ((2, 5), true), ((4, 6), false)],
  [((0, 4), false), ((1, 5), true), ((2, 3), false), ((6, 7), false)],
  [((0, 5), false), ((1, 3), false), ((2, 7), true), ((4, 6), true)],
  [((0, 6), false), ((1, 2), false), ((3, 4), false), ((5, 7), true)],
  [((0, 6), false), ((1, 2), false), ((3, 5), false), ((4, 7), true)],
  [((0, 6), false), ((1, 3), true), ((2, 5), false), ((4, 7), true)],
  [((0, 7), false), ((1, 5), false), ((2, 6), true), ((3, 4), false)]]

def crossB (p q : Arc) : Bool := (Nat.blt p.1 q.1 && Nat.blt q.1 p.2 && Nat.blt p.2 q.2) || (Nat.blt q.1 p.1 && Nat.blt p.1 q.2 && Nat.blt q.2 p.2)
def page (R : List (Arc × Bool)) (p : Arc) : Bool := R.any fun x => decide (x.1 = p) && x.2
def apart (p q : Arc) : Bool := !Nat.beq p.1 q.1 && !Nat.beq p.1 q.2 && !Nat.beq p.2 q.1 && !Nat.beq p.2 q.2

/-- The entries of the table are two-page matchings with four arcs on eight sites. -/
def valid8 (R : List (Arc × Bool)) : Bool :=
  Nat.beq R.length 4 && decide (R.map Prod.fst).Nodup && ((R.map Prod.fst).all fun p => Nat.blt p.1 p.2 && Nat.blt p.2 8) &&
  ((R.map Prod.fst).all fun p => (R.map Prod.fst).all fun q => (decide (p = q) || apart p q) && (!crossB p q || (page R p != page R q)))

theorem table8_ok : table8.all valid8 = true := by decide +kernel

/-- The letters of a word, read off from the left ends of the arcs. -/
def spell : List Arc → List Base → ℕ → Base
  | p :: l, x :: xs, u => if Nat.beq u p.1 then x else if Nat.beq u p.2 then comp x else spell l xs u
  | _, _, _ => .A

theorem spell_eq {f : ℕ → Base} : ∀ {l : List Arc}, (∀ p ∈ l, f p.2 = comp (f p.1)) → ∀ {u}, (∃ p ∈ l, Touch p u) → spell l (l.map fun p => f p.1) u = f u
  | [], _, u, h => by simp at h
  | p :: l, hl, u, h => by
    simp only [List.map_cons, spell]
    by_cases h1 : Nat.beq u p.1 = true
    · rw [ite_eq_left h1, Nat.eq_of_beq_eq_true h1]
    · rw [ite_eq_right h1]
      by_cases h2 : Nat.beq u p.2 = true
      · rw [ite_eq_left h2, Nat.eq_of_beq_eq_true h2, hl p (List.mem_cons_self ..)]
      · rw [ite_eq_right h2]
        refine spell_eq (fun q hq => hl q (List.mem_cons_of_mem _ hq)) ?_
        obtain ⟨q, hq, ht⟩ := h
        rcases List.mem_cons.1 hq with rfl | hq
        · rcases ht with rfl | rfl
          · exact absurd (Nat.beq_refl _) h1
          · exact absurd (Nat.beq_refl _) h2
        · exact ⟨q, hq, ht⟩

/-- For every choice of letters some entry of the table is a rival of `T`. -/
def base8 (T : SS) : Bool :=
  FullTurner.allB fun a => FullTurner.allB fun b => FullTurner.allB fun c => FullTurner.allB fun d => table8.any fun R =>
    (R.all fun p => decide (spell (T.arcs 0) [a, b, c, d] p.1.2 = comp (spell (T.arcs 0) [a, b, c, d] p.1.1))) && R.any fun p => !(T.arcs 0).contains p.1

theorem base8_ok : (fullTrees 5 4).all base8 = true := by decide +kernel

/-- A different two-page matching of the same size for the letters `f`. -/
def HasRival (f : ℕ → Base) (T : SS) : Prop := ∃ R : Finset Arc, On (Finset.range T.size) f R ∧ twoPage R ∧ R.card = T.pairs ∧ R ≠ arcSet T

theorem list4 : ∀ {l : List Base}, l.length = 4 → ∃ a b c d, l = [a, b, c, d]
  | [a, b, c, d], _ => ⟨a, b, c, d, rfl⟩
  | [], h => by simp at h
  | [_], h => by simp at h
  | [_, _], h => by simp at h
  | [_, _, _], h => by simp at h
  | _ :: _ :: _ :: _ :: _ :: _, h => by simp at h

theorem rival_four {f : ℕ → Base} {T : SS} (h : full T = true) (h4 : T.pairs = 4) (hf : ∀ p ∈ T.arcs 0, f p.2 = comp (f p.1)) : HasRival f T := by
  have hs : T.size = 8 := by have := (full_iff T).1 h; omega
  have hT := mem_fullTrees T h 5 (by omega)
  rw [h4] at hT
  have hb := List.all_eq_true.1 base8_ok T hT
  obtain ⟨a, b, c, d, habcd⟩ := list4 (l := (T.arcs 0).map fun p => f p.1) (by rw [List.length_map, length_arcs, h4])
  have hb := FullTurner.allB_spec (FullTurner.allB_spec (FullTurner.allB_spec (FullTurner.allB_spec hb a) b) c) d
  obtain ⟨R, hR, hb⟩ := List.any_eq_true.1 hb
  simp only [Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at hb
  obtain ⟨hwc, hne⟩ := hb
  have hv := List.all_eq_true.1 table8_ok R hR
  simp only [valid8, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨v1, v2⟩, v3⟩, v4⟩ := hv
  have hlt : ∀ p ∈ R.map Prod.fst, p.1 < p.2 ∧ p.2 < 8 := fun p hp => by have := v3 p hp; simpa using this
  have hspell : ∀ u, u < 8 → spell (T.arcs 0) [a, b, c, d] u = f u := fun u hu => by
    rw [← habcd]
    refine spell_eq hf ?_
    obtain ⟨p, hp, ht⟩ := covered (matching_arcSet T) (by rw [card_arcSet]; omega) (i := u) (by omega)
    exact ⟨p, List.mem_toFinset.1 hp, ht⟩
  refine ⟨(R.map Prod.fst).toFinset, ⟨fun p hp => (hlt p (List.mem_toFinset.1 hp)).1, fun p hp i ht => ?_, fun p hp q hq i t1 t2 => ?_, fun p hp => ?_⟩,
    ⟨page R, fun p hp q hq hx => ?_⟩, ?_, fun e => ?_⟩
  · have := hlt p (List.mem_toFinset.1 hp)
    rw [Finset.mem_range, hs]
    rcases ht with rfl | rfl <;> omega
  · have := (v4 p (List.mem_toFinset.1 hp) q (List.mem_toFinset.1 hq)).1
    simp only [Bool.or_eq_true, decide_eq_true_eq] at this
    rcases this with h | h
    · exact h
    · exfalso
      have hb : ∀ {a b : ℕ}, (!Nat.beq a b) = true → a ≠ b := fun {a b} h e => by subst e; simp at h
      simp only [apart, Bool.and_eq_true] at h
      obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
      have := hb h1; have := hb h2; have := hb h3; have := hb h4
      unfold Touch at t1 t2; omega
  · obtain ⟨x, hx, rfl⟩ := List.mem_map.1 (List.mem_toFinset.1 hp)
    have h1 := hlt x.1 (List.mem_toFinset.1 hp)
    have h2 := hwc x hx
    rwa [hspell _ h1.2, hspell _ (by omega)] at h2
  · have := (v4 p (List.mem_toFinset.1 hp) q (List.mem_toFinset.1 hq)).2
    have hc : crossB p q = true := by
      unfold Cross at hx
      simp only [crossB, Bool.or_eq_true, Bool.and_eq_true, Nat.blt_eq]
      tauto
    simpa [hc] using this
  · rw [List.toFinset_card_of_nodup v2, List.length_map, Nat.eq_of_beq_eq_true v1, h4]
  · obtain ⟨p, hp, hn⟩ := List.any_eq_true.1 hne
    have : p.1 ∈ arcSet T := by rw [← e]; exact List.mem_toFinset.2 (List.mem_map_of_mem hp)
    have := List.mem_toFinset.1 this
    simp [this] at hn

/-- **Every structure without unpaired sites and with at least four pairs has a two-page rival**, for all letters. -/
theorem rival_all : ∀ (m : ℕ) (f : ℕ → Base) (T : SS), T.pairs ≤ m → full T = true → 4 ≤ T.pairs → (∀ p ∈ T.arcs 0, f p.2 = comp (f p.1)) → HasRival f T
  | 0, f, T, hm, _, h4, _ => by omega
  | m + 1, f, T, hm, h, h4, hf => by
    by_cases he : T.pairs = 4
    · exact rival_four h he hf
    · obtain ⟨T₀, k, a1, a2, a3, a4, a5⟩ := exists_remove T h (by omega)
      have a5 := a5 0
      simp only [Nat.zero_add] at a5
      obtain ⟨R, r1, ⟨c, r2⟩, r3, r4⟩ := rival_all m (fun j => f (shift k j)) T₀ (by omega) a1 (by omega) fun q hq => hf _ ((a5 _).2 (Or.inr ⟨q, hq, rfl⟩))
      have hT : arcSet T = insert (k, k + 1) ((arcSet T₀).image (shiftArc k)) := by
        ext p
        simp only [arcSet, List.mem_toFinset, a5 p, Finset.mem_insert, Finset.mem_image]
        exact or_congr_right ⟨fun ⟨q, h1, h2⟩ => ⟨q, h1, h2.symm⟩, fun ⟨q, h1, h2⟩ => ⟨q, h1, h2.symm⟩⟩
      have hnot : ∀ X : Finset Arc, (k, k + 1) ∉ X.image (shiftArc k) := fun X h => by
        obtain ⟨q, _, e⟩ := Finset.mem_image.1 h
        simp only [shiftArc, Prod.mk.injEq] at e
        exact (shift_ne k q.1).1 e.1
      have htouch : ∀ q i, Touch (shiftArc k q) i → ∃ j, Touch q j ∧ i = shift k j := fun q i ht => by
        rcases ht with rfl | rfl
        · exact ⟨q.1, Or.inl rfl, rfl⟩
        · exact ⟨q.2, Or.inr rfl, rfl⟩
      have hbound : ∀ j, j < T₀.size → shift k j < T.size := fun j hj => by unfold shift; split_ifs <;> omega
      have hinj := shiftArc_inj k
      refine ⟨insert (k, k + 1) (R.image (shiftArc k)), ⟨fun p hp => ?_, fun p hp i ht => ?_, fun p hp q hq i t1 t2 => ?_, fun p hp => ?_⟩, ?_, ?_, ?_⟩
      · rcases Finset.mem_insert.1 hp with rfl | hp
        · simp
        · obtain ⟨q, hq, rfl⟩ := Finset.mem_image.1 hp
          exact shift_lt.2 (r1.lt q hq)
      · rw [Finset.mem_range]
        rcases Finset.mem_insert.1 hp with rfl | hp
        · unfold Touch at ht; simp only at ht; omega
        · obtain ⟨q, hq, rfl⟩ := Finset.mem_image.1 hp
          obtain ⟨j, hj, rfl⟩ := htouch q i ht
          exact hbound j (Finset.mem_range.1 (r1.mem q hq j hj))
      · have hk : ∀ q, Touch ((k, k + 1) : Arc) i → ¬ Touch (shiftArc k q) i := fun q h1 h2 => by
          obtain ⟨j, _, rfl⟩ := htouch q i h2
          have := shift_ne k j
          unfold Touch at h1; simp only at h1; omega
        rcases Finset.mem_insert.1 hp with rfl | hp <;> rcases Finset.mem_insert.1 hq with rfl | hq
        · rfl
        · obtain ⟨y, _, rfl⟩ := Finset.mem_image.1 hq; exact absurd t2 (hk y t1)
        · obtain ⟨x, _, rfl⟩ := Finset.mem_image.1 hp; exact absurd t1 (hk x t2)
        · obtain ⟨x, hx, rfl⟩ := Finset.mem_image.1 hp
          obtain ⟨y, hy, rfl⟩ := Finset.mem_image.1 hq
          obtain ⟨j, hj, e1⟩ := htouch x i t1
          obtain ⟨l, hl, e2⟩ := htouch y i t2
          have := shift_inj (e1.symm.trans e2)
          subst this
          rw [r1.one x hx y hy j hj hl]
      · rcases Finset.mem_insert.1 hp with rfl | hp
        · exact hf _ ((a5 _).2 (Or.inl rfl))
        · obtain ⟨q, hq, rfl⟩ := Finset.mem_image.1 hp
          exact r1.wc q hq
      · -- the pages of the smaller matching
        refine ⟨fun p => c ((if p.1 < k then p.1 else p.1 - 2), (if p.2 < k then p.2 else p.2 - 2)), fun p hp q hq hx => ?_⟩
        have hk : ∀ q : Arc, ¬ Cross (k, k + 1) (shiftArc k q) ∧ ¬ Cross (shiftArc k q) (k, k + 1) := fun q => by
          have h1 := shift_ne k q.1; have h2 := shift_ne k q.2
          unfold Cross shiftArc; simp only; omega
        have hun : ∀ q : Arc, ((if (shiftArc k q).1 < k then (shiftArc k q).1 else (shiftArc k q).1 - 2), (if (shiftArc k q).2 < k then (shiftArc k q).2 else (shiftArc k q).2 - 2)) = q := by
          intro q
          ext <;> simp only [shiftArc, shift] <;> split_ifs <;> omega
        rcases Finset.mem_insert.1 hp with rfl | hp <;> rcases Finset.mem_insert.1 hq with rfl | hq
        · unfold Cross at hx; simp only at hx; omega
        · obtain ⟨y, _, rfl⟩ := Finset.mem_image.1 hq; exact absurd hx (hk y).1
        · obtain ⟨x, _, rfl⟩ := Finset.mem_image.1 hp; exact absurd hx (hk x).2
        · obtain ⟨x, hx', rfl⟩ := Finset.mem_image.1 hp
          obtain ⟨y, hy', rfl⟩ := Finset.mem_image.1 hq
          simp only [hun]
          refine r2 x hx' y hy' ?_
          unfold Cross shiftArc at hx
          simp only [shift_lt] at hx
          exact hx
      · rw [Finset.card_insert_of_notMem (hnot R), Finset.card_image_of_injective _ hinj, r3, a2]
      · rw [hT]
        exact insert_ne (hnot R) (hnot _) fun e => r4 (Finset.image_injective hinj e)

/-- **No secondary structure with four or more pairs is designable among two-page matchings** (`θ = 0`), with or without unpaired sites. -/
theorem four_pairs_undesignable (T : SS) (h : 4 ≤ T.pairs) : ¬ DesignableIn twoPage 0 T.size (arcSet T) := by
  intro hd
  by_cases hn : 2 * T.pairs < T.size
  · have := twoPage_unpaired hd (by rw [card_arcSet]; exact hn)
    rw [card_arcSet] at this; omega
  · have hf : full T = true := (full_iff T).2 (by have := two_pairs_le T; omega)
    obtain ⟨w, hw⟩ := hd
    obtain ⟨R, r1, r2, r3, r4⟩ := rival_all T.pairs (site w) T le_rfl hf h fun p hp => legal_iff.1 (hw.legal p (List.mem_toFinset.2 hp)).2
    have := hw.max R ⟨fun p hp => ⟨r1.lt p hp, Finset.mem_range.1 (r1.mem p hp p.2 (Or.inr rfl))⟩, r1.one⟩
      (fun p hp => ⟨by have := r1.lt p hp; omega, legal_iff.2 (r1.wc p hp)⟩) r2 r4
    rw [r3, card_arcSet] at this; omega

/-! ## The classical motifs -/

/-- Number of outermost arcs, and of unpaired sites outside of them. -/
def topArcs : SS → ℕ
  | .nil => 0
  | .dot r => topArcs r
  | .arc _ r => topArcs r + 1
def topDots : SS → ℕ
  | .nil => 0
  | .dot r => topDots r + 1
  | .arc _ r => topDots r

/-- For every loop inside a pair: the number of arcs at the loop (the closing one included) and the number of its unpaired sites. -/
def innerLoops : SS → List (ℕ × ℕ)
  | .nil => []
  | .dot r => innerLoops r
  | .arc x r => (topArcs x + 1, topDots x) :: (innerLoops x ++ innerLoops r)

/-- All loops, the exterior one included. -/
def loops (T : SS) : List (ℕ × ℕ) := (topArcs T, topDots T) :: innerLoops T

/-- `m5`: a loop with at least five arcs. -/
def HasM5 (T : SS) : Prop := ∃ l ∈ loops T, 5 ≤ l.1
/-- `m3•`: a loop with at least three arcs and an unpaired site. -/
def HasM3dot (T : SS) : Prop := ∃ l ∈ loops T, 3 ≤ l.1 ∧ 1 ≤ l.2

theorem top_le (T : SS) : topArcs T ≤ T.pairs ∧ topDots T + 2 * T.pairs ≤ T.size := by
  induction T with
  | nil => simp [topArcs, topDots, SS.pairs, SS.size]
  | dot r ih => simp only [topArcs, topDots, SS.pairs, SS.size]; omega
  | arc x r _ ihr => have := two_pairs_le x; simp only [topArcs, topDots, SS.pairs, SS.size]; omega

theorem loop_le (T : SS) : ∀ l ∈ innerLoops T, l.1 ≤ T.pairs ∧ l.2 + 2 * T.pairs ≤ T.size := by
  induction T with
  | nil => simp [innerLoops]
  | dot r ih => intro l hl; have := ih l hl; simp only [SS.pairs, SS.size]; omega
  | arc x r ihx ihr =>
    intro l hl
    have := two_pairs_le x; have := two_pairs_le r; have := top_le x
    simp only [innerLoops, List.mem_cons, List.mem_append] at hl
    simp only [SS.pairs, SS.size]
    rcases hl with rfl | hl | hl
    · simp only; omega
    · have := ihx l hl; omega
    · have := ihr l hl; omega

theorem loops_le (T : SS) : ∀ l ∈ loops T, l.1 ≤ T.pairs ∧ l.2 + 2 * T.pairs ≤ T.size := fun l hl => by
  rcases List.mem_cons.1 hl with rfl | hl
  · exact top_le T
  · exact loop_le T l hl

/-- **`m5` stays an obstruction** when crossing arcs on two pages are allowed. -/
theorem m5_undesignable (T : SS) (h : HasM5 T) : ¬ DesignableIn twoPage 0 T.size (arcSet T) := by
  obtain ⟨l, hl, h5⟩ := h
  exact four_pairs_undesignable T (by have := (loops_le T l hl).1; omega)

/-- **`m3•` stays an obstruction** when crossing arcs on two pages are allowed. -/
theorem m3dot_undesignable (T : SS) (h : HasM3dot T) : ¬ DesignableIn twoPage 0 T.size (arcSet T) := fun hd => by
  obtain ⟨l, hl, h3, h1⟩ := h
  have := loops_le T l hl
  have := twoPage_unpaired hd (by rw [card_arcSet]; omega)
  rw [card_arcSet] at this; omega

/-- With all crossings allowed the two motifs are obstructions as well. -/
theorem motifs_unrestricted (T : SS) (h : HasM5 T ∨ HasM3dot T) : ¬ DesignableIn unrestricted 0 T.size (arcSet T) := fun hd => by
  have h1 := (unrestricted_iff (matching_arcSet T)).1 hd
  rw [card_arcSet] at h1
  rcases h with ⟨l, hl, h5⟩ | ⟨l, hl, h3, _⟩
  · have := (loops_le T l hl).1; omega
  · have := (loops_le T l hl).1; omega

/-- A plain helix with four pairs and no loop has no design either. -/
theorem helix4_undesignable : ¬ DesignableIn twoPage 0 8 (arcSet (ss! "(((())))")) := four_pairs_undesignable (ss! "(((())))") (by decide)

/-! ## Three pairs -/

/-- **The bound is sharp**: `((()))` is designable among two-page matchings, by `ACAUGU`. -/
theorem three_pairs_designable : DesignableIn twoPage 0 6 (arcSet (ss! "((()))")) := by
  refine ⟨rna! "ACAUGU", rfl, matching_arcSet (ss! "((()))"), by unfold Legal; decide, noncrossing_twoPage (noncrossing_arcSet _), fun M' h1 h2 h3 hne => ?_⟩
  have hc3 : (arcSet (ss! "((()))")).card = 3 := by decide
  rw [hc3]
  by_contra hge
  have hlegal : ∀ p ∈ M', p = (0, 3) ∨ p = (0, 5) ∨ p = (2, 3) ∨ p = (2, 5) ∨ p = (1, 4) := by
    have key : ∀ a : Fin 6, ∀ b : Fin 6, a < b → legalWC (site (rna! "ACAUGU") a) (site (rna! "ACAUGU") b) = true →
        ((a : ℕ), (b : ℕ)) = (0, 3) ∨ ((a : ℕ), (b : ℕ)) = (0, 5) ∨ ((a : ℕ), (b : ℕ)) = (2, 3) ∨ ((a : ℕ), (b : ℕ)) = (2, 5) ∨ ((a : ℕ), (b : ℕ)) = (1, 4) := by decide
    intro p hp
    have hlt := h1.lt p hp
    exact key ⟨p.1, by omega⟩ ⟨p.2, hlt.2⟩ hlt.1 (h2 p hp).2
  have hcov : ∀ i, i < 6 → ∃ p ∈ M', Touch p i := fun i hi => covered h1 (by omega) hi
  have m14 : ((1, 4) : Arc) ∈ M' := by
    obtain ⟨p, hp, ht⟩ := hcov 1 (by omega)
    rcases hlegal p hp with rfl | rfl | rfl | rfl | rfl <;> first | exact hp | (unfold Touch at ht; simp at ht)
  have m0 : ((0, 3) : Arc) ∈ M' ∨ ((0, 5) : Arc) ∈ M' := by
    obtain ⟨p, hp, ht⟩ := hcov 0 (by omega)
    rcases hlegal p hp with rfl | rfl | rfl | rfl | rfl <;> first | exact Or.inl hp | exact Or.inr hp | (unfold Touch at ht; simp at ht)
  have m2 : ((2, 3) : Arc) ∈ M' ∨ ((2, 5) : Arc) ∈ M' := by
    obtain ⟨p, hp, ht⟩ := hcov 2 (by omega)
    rcases hlegal p hp with rfl | rfl | rfl | rfl | rfl <;> first | exact Or.inl hp | exact Or.inr hp | (unfold Touch at ht; simp at ht)
  have hone := h1.one
  rcases m0 with a | a <;> rcases m2 with b | b
  · have := hone _ a _ b 3 (Or.inr rfl) (Or.inr rfl); simp at this
  · obtain ⟨c, hc⟩ := h3
    have x1 := hc _ a _ m14 (by unfold Cross; simp)
    have x2 := hc _ a _ b (by unfold Cross; simp)
    have x3 := hc _ m14 _ b (by unfold Cross; simp)
    revert x1 x2 x3
    cases c (0, 3) <;> cases c (1, 4) <;> cases c (2, 5) <;> simp
  · refine hne (Finset.eq_of_subset_of_card_le (fun p hp => ?_) (by omega))
    have e : arcSet (ss! "((()))") = {(0, 5), (1, 4), (2, 3)} := by decide
    rw [e]
    rcases hlegal p hp with rfl | rfl | rfl | rfl | rfl
    · have := hone _ hp _ a 0 (Or.inl rfl) (Or.inl rfl); simp at this
    · simp
    · simp
    · have := hone _ hp _ b 2 (Or.inl rfl) (Or.inl rfl); simp at this
    · simp
  · have := hone _ a _ b 5 (Or.inr rfl) (Or.inr rfl); simp at this

end Pseudoknots.Crossing
