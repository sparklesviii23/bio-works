/-
The representation of structures with H-type pseudoknots is faithful: different structures of the same size have different sets of pairs (`arcs_injective`).  So no
matching is counted twice in the partition function, and "all other structures" in the definition of a unique optimum means all other sets of pairs.
Author: Pomirleanu Vlad-Andrei
-/
import Pseudoknots.PKRefute
import FullTurner.Arcs
namespace Pseudoknots
open Turner (SS)
open FullTurner (arcs_range)

theorem ss_injective (x : SS) : ∀ x' i, x.size = x'.size → (∀ p, p ∈ x.arcs i ↔ p ∈ x'.arcs i) → x = x' := by
  induction x with
  | nil => intro x' i hs _; cases x' <;> simp [SS.size] at hs ⊢
  | dot r ih =>
    intro x' i hs h
    cases x' with
    | nil => simp [SS.size] at hs
    | dot r' => rw [ih r' (i + 1) (by simpa [SS.size] using hs) h]
    | arc y r' =>
      have := arcs_range r (i + 1) _ ((h (i, i + y.size + 1)).2 (List.mem_cons_self ..))
      simp only at this; omega
  | arc y r ihy ihr =>
    intro x' i hs h
    cases x' with
    | nil => simp [SS.size] at hs
    | dot r' =>
      have := arcs_range r' (i + 1) _ ((h (i, i + y.size + 1)).1 (List.mem_cons_self ..))
      simp only at this; omega
    | arc y' r' =>
      simp only [SS.arcs, List.mem_cons, List.mem_append] at h
      simp only [SS.size] at hs
      have hy : y.size = y'.size := by
        rcases (h (i, i + y.size + 1)).1 (Or.inl rfl) with e | e | e
        · have := (Prod.mk.inj e).2; omega
        · have := arcs_range y' _ _ e; simp only at this; omega
        · have := arcs_range r' _ _ e; simp only at this; omega
      rw [hy] at h
      have e1 : y = y' := by
        refine ihy y' (i + 1) hy fun p => ⟨fun hp => ?_, fun hp => ?_⟩ <;> have hr := arcs_range _ _ _ hp
        · rcases (h p).1 (Or.inr (Or.inl hp)) with e | e | e
          · rw [e] at hr; simp only at hr; omega
          · exact e
          · have := arcs_range r' _ _ e; omega
        · rcases (h p).2 (Or.inr (Or.inl hp)) with e | e | e
          · rw [e] at hr; simp only at hr; omega
          · exact e
          · have := arcs_range r _ _ e; omega
      have e2 : r = r' := by
        refine ihr r' (i + y.size + 2) (by omega) fun p => ?_
        rw [hy]
        refine ⟨fun hp => ?_, fun hp => ?_⟩ <;> have hr := arcs_range _ _ _ hp
        · rcases (h p).1 (Or.inr (Or.inr hp)) with e | e | e
          · rw [e] at hr; simp only at hr; omega
          · have := arcs_range y' _ _ e; omega
          · exact e
        · rcases (h p).2 (Or.inr (Or.inr hp)) with e | e | e
          · rw [e] at hr; simp only at hr; omega
          · have := arcs_range y _ _ e; omega
          · exact e
      rw [e1, e2]

/-- The pairs of a pseudoknot, by the stem they belong to. -/
theorem mem_knot {k : Knot} {i : Nat} {r : PS} {p : Nat × Nat} : p ∈ (PS.knot k r).arcs i ↔
    (∃ t, t < k.a ∧ p = (i + t, k.e i - t)) ∨ (∃ t, t < k.b ∧ p = (k.s i + t, k.j i - t)) ∨ p ∈ r.arcs (i + k.size) := by
  simp only [PS.arcs, List.mem_append, mem_stemArcs]

theorem pk_range (S : PS) : ∀ i, ∀ p ∈ S.arcs i, i ≤ p.1 ∧ p.1 < p.2 ∧ p.2 < i + S.size := by
  induction S with
  | nil => intro i p h; simp [PS.arcs] at h
  | dot r ih => intro i p h; have := ih (i + 1) p h; simp only [PS.size]; omega
  | arc x r ih =>
    intro i p h
    simp only [PS.arcs, List.mem_cons, List.mem_append] at h
    simp only [PS.size]
    rcases h with rfl | h | h
    · simp only; omega
    · have := arcs_range x (i + 1) p h; omega
    · have := ih _ p h; omega
  | knot k r ih =>
    intro i p h
    simp only [PS.size]
    rcases mem_knot.1 h with ⟨t, ht, rfl⟩ | ⟨t, ht, rfl⟩ | h
    · simp only [Knot.e, Knot.size]; omega
    · simp only [Knot.s, Knot.j, Knot.size]; omega
    · have := ih _ p h; omega

/-- **Different structures of the same size have different sets of pairs.** -/
theorem arcs_injective (S : PS) : ∀ S' i, S.proper = true → S'.proper = true → S.size = S'.size → (∀ p, p ∈ S.arcs i ↔ p ∈ S'.arcs i) → S = S' := by
  -- an unpaired first site
  have hdot : ∀ (r S' : PS) i, (∀ p, p ∈ r.arcs (i + 1) ↔ p ∈ S'.arcs i) → ∀ q ∈ S'.arcs i, q.1 ≠ i := fun r S' i h q hq e => by
    have := pk_range r (i + 1) q ((h q).2 hq); omega
  have hfirst : ∀ {k : Knot} {r : PS} i, 1 ≤ k.a → (i, k.e i) ∈ (PS.knot k r).arcs i := fun i h => mem_knot.2 (Or.inl ⟨0, h, by simp⟩)
  have hsecond : ∀ {k : Knot} {r : PS} i, 1 ≤ k.b → (k.s i, k.j i) ∈ (PS.knot k r).arcs i := fun i h => mem_knot.2 (Or.inr (Or.inl ⟨0, h, by simp⟩))
  -- a helix is not a pseudoknot
  have hmix : ∀ (x : SS) (r : PS) (k : Knot) (r' : PS) i, 1 ≤ k.a → 1 ≤ k.b → ¬ ∀ p, p ∈ (PS.arc x r).arcs i ↔ p ∈ (PS.knot k r').arcs i := by
    intro x r k r' i ha hb h
    have h1 := (h _).2 (hfirst i ha)
    have h2 := (h _).2 (hsecond i hb)
    have g1 : i < k.s i ∧ k.s i < k.e i ∧ k.e i < k.j i := by simp only [Knot.s, Knot.e, Knot.j, Knot.size]; omega
    simp only [PS.arcs, List.mem_cons, List.mem_append] at h1 h2
    have he : k.e i = i + x.size + 1 := by
      rcases h1 with e | e | e
      · exact (Prod.mk.inj e).2
      · have := arcs_range x _ _ e; simp only at this; omega
      · have := pk_range r _ _ e; simp only at this; omega
    rcases h2 with e | e | e
    · have := (Prod.mk.inj e).1; omega
    · have := arcs_range x _ _ e; simp only at this; omega
    · have := pk_range r _ _ e; simp only at this; omega
  induction S with
  | nil =>
    intro S' i _ hp' hs _
    cases S' with
    | nil => rfl
    | dot r => simp [PS.size] at hs
    | arc x r => simp [PS.size] at hs
    | knot k r =>
      simp only [PS.proper, Bool.and_eq_true] at hp'
      have := Nat.le_of_ble_eq_true hp'.1.1
      simp only [PS.size, Knot.size] at hs; omega
  | dot r ih =>
    intro S' i hp hp' hs h
    cases S' with
    | nil => simp [PS.size] at hs
    | dot r' => rw [ih r' (i + 1) hp hp' (by simpa [PS.size] using hs) h]
    | arc x r' => exact absurd rfl (hdot r _ i h (i, i + x.size + 1) (List.mem_cons_self ..))
    | knot k r' =>
      simp only [PS.proper, Bool.and_eq_true] at hp'
      exact absurd rfl (hdot r _ i h _ (hfirst i (Nat.le_of_ble_eq_true hp'.1.1)))
  | arc x r ih =>
    intro S' i hp hp' hs h
    cases S' with
    | nil => simp [PS.size] at hs
    | dot r' => exact absurd rfl (hdot r' _ i (fun p => (h p).symm) (i, i + x.size + 1) (List.mem_cons_self ..))
    | knot k r' =>
      simp only [PS.proper, Bool.and_eq_true] at hp'
      exact absurd h (hmix x r k r' i (Nat.le_of_ble_eq_true hp'.1.1) (Nat.le_of_ble_eq_true hp'.1.2))
    | arc x' r' =>
      simp only [PS.arcs, List.mem_cons, List.mem_append] at h
      simp only [PS.size] at hs
      have hx : x.size = x'.size := by
        rcases (h (i, i + x.size + 1)).1 (Or.inl rfl) with e | e | e
        · have := (Prod.mk.inj e).2; omega
        · have := arcs_range x' _ _ e; simp only at this; omega
        · have := pk_range r' _ _ e; simp only at this; omega
      rw [hx] at h
      have e1 : x = x' := by
        refine ss_injective x x' (i + 1) hx fun p => ⟨fun hp => ?_, fun hp => ?_⟩ <;> have hr := arcs_range _ _ _ hp
        · rcases (h p).1 (Or.inr (Or.inl hp)) with e | e | e
          · rw [e] at hr; simp only at hr; omega
          · exact e
          · have := pk_range r' _ _ e; omega
        · rcases (h p).2 (Or.inr (Or.inl hp)) with e | e | e
          · rw [e] at hr; simp only at hr; omega
          · exact e
          · have := pk_range r _ _ e; omega
      have e2 : r = r' := by
        refine ih r' (i + x.size + 2) hp hp' (by omega) fun p => ?_
        rw [hx]
        refine ⟨fun hp => ?_, fun hp => ?_⟩ <;> have hr := pk_range _ _ _ hp
        · rcases (h p).1 (Or.inr (Or.inr hp)) with e | e | e
          · rw [e] at hr; simp only at hr; omega
          · have := arcs_range x' _ _ e; omega
          · exact e
        · rcases (h p).2 (Or.inr (Or.inr hp)) with e | e | e
          · rw [e] at hr; simp only at hr; omega
          · have := arcs_range x _ _ e; omega
          · exact e
      rw [e1, e2]
  | knot k r ih =>
    intro S' i hp hp' hs h
    simp only [PS.proper, Bool.and_eq_true] at hp
    have ha := Nat.le_of_ble_eq_true hp.1.1
    have hb := Nat.le_of_ble_eq_true hp.1.2
    cases S' with
    | nil => simp only [PS.size, Knot.size] at hs; omega
    | dot r' => exact absurd rfl (hdot r' _ i (fun p => (h p).symm) _ (hfirst i ha))
    | arc x r' => exact absurd (fun p => (h p).symm) (hmix x r' k r i ha hb)
    | knot k' r' =>
      simp only [PS.proper, Bool.and_eq_true] at hp'
      have ha' := Nat.le_of_ble_eq_true hp'.1.1
      have hb' := Nat.le_of_ble_eq_true hp'.1.2
      have E : k.e i = i + k.a + k.l₁ + k.b + k.l₂ + k.a - 1 := rfl
      have E' : k'.e i = i + k'.a + k'.l₁ + k'.b + k'.l₂ + k'.a - 1 := rfl
      have Z : k.s i = i + k.a + k.l₁ := rfl
      have Z' : k'.s i = i + k'.a + k'.l₁ := rfl
      have J : k.j i = i + k.size - 1 := rfl
      have J' : k'.j i = i + k'.size - 1 := rfl
      have C : k.size = 2 * k.a + 2 * k.b + k.l₁ + k.l₂ + k.l₃ := rfl
      have C' : k'.size = 2 * k'.a + 2 * k'.b + k'.l₁ + k'.l₂ + k'.l₃ := rfl
      -- arcs of one structure found in the other one
      have look : ∀ {k k' : Knot} {r r' : PS}, (∀ p, p ∈ (PS.knot k r).arcs i ↔ p ∈ (PS.knot k' r').arcs i) → ∀ p, p ∈ (PS.knot k r).arcs i →
          (∃ t, t < k'.a ∧ p.1 = i + t ∧ p.2 = k'.e i - t) ∨ (∃ t, t < k'.b ∧ p.1 = k'.s i + t ∧ p.2 = k'.j i - t) ∨ i + k'.size ≤ p.1 := by
        intro k k' r r' h p hp
        rcases mem_knot.1 ((h p).1 hp) with ⟨t, ht, rfl⟩ | ⟨t, ht, rfl⟩ | e
        · exact Or.inl ⟨t, ht, rfl, rfl⟩
        · exact Or.inr (Or.inl ⟨t, ht, rfl, rfl⟩)
        · exact Or.inr (Or.inr (pk_range r' _ _ e).1)
      have h' := fun p => (h p).symm
      have ee : k.e i = k'.e i := by
        rcases look h _ (hfirst i ha) with ⟨t, h1, h2, h3⟩ | ⟨t, h1, h2, h3⟩ | h1 <;> simp only at * <;> omega
      have m1 := look h _ (hsecond i hb)
      have m2 := look h' _ (hsecond i hb')
      simp only at m1 m2
      have hss : k.s i = k'.s i ∧ k.j i = k'.j i := by
        rcases m1 with ⟨t, h1, h2, h3⟩ | ⟨t, h1, h2, h3⟩ | h1 <;> rcases m2 with ⟨u, g1, g2, g3⟩ | ⟨u, g1, g2, g3⟩ | g1 <;> omega
      have last1 : ∀ {k k' : Knot} {r r' : PS}, (∀ p, p ∈ (PS.knot k r).arcs i ↔ p ∈ (PS.knot k' r').arcs i) → 1 ≤ k.a → 1 ≤ k.b → 1 ≤ k'.a → 1 ≤ k'.b → k.e i = k'.e i →
          k.a ≤ k'.a := by
        intro k k' r r' h ha hb ha' hb' ee
        have := look h (i + (k.a - 1), k.e i - (k.a - 1)) (mem_knot.2 (Or.inl ⟨k.a - 1, by omega, rfl⟩))
        have E : k.e i = i + k.a + k.l₁ + k.b + k.l₂ + k.a - 1 := rfl
        have E' : k'.e i = i + k'.a + k'.l₁ + k'.b + k'.l₂ + k'.a - 1 := rfl
        have Z' : k'.s i = i + k'.a + k'.l₁ := rfl
        have J' : k'.j i = i + k'.size - 1 := rfl
        have C' : k'.size = 2 * k'.a + 2 * k'.b + k'.l₁ + k'.l₂ + k'.l₃ := rfl
        rcases this with ⟨t, h1, h2, h3⟩ | ⟨t, h1, h2, h3⟩ | h1 <;> simp only at * <;> omega
      have last2 : ∀ {k k' : Knot} {r r' : PS}, (∀ p, p ∈ (PS.knot k r).arcs i ↔ p ∈ (PS.knot k' r').arcs i) → 1 ≤ k.a → 1 ≤ k.b → 1 ≤ k'.a → 1 ≤ k'.b → k.e i = k'.e i →
          k.s i = k'.s i → k.j i = k'.j i → k.b ≤ k'.b := by
        intro k k' r r' h ha hb ha' hb' ee es ej
        have := look h (k.s i + (k.b - 1), k.j i - (k.b - 1)) (mem_knot.2 (Or.inr (Or.inl ⟨k.b - 1, by omega, rfl⟩)))
        have E : k.e i = i + k.a + k.l₁ + k.b + k.l₂ + k.a - 1 := rfl
        have Z : k.s i = i + k.a + k.l₁ := rfl
        have J : k.j i = i + k.size - 1 := rfl
        have C : k.size = 2 * k.a + 2 * k.b + k.l₁ + k.l₂ + k.l₃ := rfl
        have J' : k'.j i = i + k'.size - 1 := rfl
        have C' : k'.size = 2 * k'.a + 2 * k'.b + k'.l₁ + k'.l₂ + k'.l₃ := rfl
        rcases this with ⟨t, h1, h2, h3⟩ | ⟨t, h1, h2, h3⟩ | h1 <;> simp only at * <;> omega
      have qa : k.a = k'.a := le_antisymm (last1 h ha hb ha' hb' ee) (last1 h' ha' hb' ha hb ee.symm)
      have qb : k.b = k'.b := le_antisymm (last2 h ha hb ha' hb' ee hss.1 hss.2) (last2 h' ha' hb' ha hb ee.symm hss.1.symm hss.2.symm)
      have hk : k = k' := by
        have : k.l₁ = k'.l₁ ∧ k.l₂ = k'.l₂ ∧ k.l₃ = k'.l₃ := by clear m1 m2; omega
        cases k; cases k'
        simp only at qa qb this
        simp only [Knot.mk.injEq]
        exact ⟨qa, this.1, qb, this.2.1, this.2.2⟩
      subst hk
      have hr : r = r' := by
        refine ih r' (i + k.size) hp.2 hp'.2 (by simpa [PS.size] using hs) fun p => ⟨fun hm => ?_, fun hm => ?_⟩ <;> have hg := pk_range _ _ _ hm
        · rcases mem_knot.1 ((h p).1 (mem_knot.2 (Or.inr (Or.inr hm)))) with ⟨t, ht, rfl⟩ | ⟨t, ht, rfl⟩ | e
          · simp only at hg; omega
          · simp only at hg; omega
          · exact e
        · rcases mem_knot.1 ((h p).2 (mem_knot.2 (Or.inr (Or.inr hm)))) with ⟨t, ht, rfl⟩ | ⟨t, ht, rfl⟩ | e
          · simp only at hg; omega
          · simp only at hg; omega
          · exact e
      rw [hr]

/-- Two structures of a word with the same pairs are equal. -/
theorem pk_ext {w : List Turner.Base} {S S' : PS} (h1 : PKCompat w S) (h2 : PKCompat w S') (h : ∀ p, p ∈ S.arcs 0 ↔ p ∈ S'.arcs 0) : S = S' :=
  arcs_injective S S' 0 ((okPK_iff w S 0).1 h1.2).1 ((okPK_iff w S' 0).1 h2.2).1 (h1.1.trans h2.1.symm) h

end Pseudoknots
