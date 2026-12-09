import Mathlib.GroupTheory.FreeGroup.Reduce
import Mathlib.Tactic.Tauto

/-!
# Balanced lists and the rotation argument

A letter `(j, true)` is an `A` at level `j`, a letter `(j, false)` is a `U` at
level `j`.  A list is balanced when its letters can be matched without
crossings, a positive letter with a negative letter of the same level.
Equivalently, the list is trivial in the free group on the levels.

The main theorem `core` is the combinatorial heart of the completeness proof.
-/

set_option autoImplicit false

namespace RNAComplexity

abbrev Lt := ℤ × Bool

/-- A letter of a concatenation lies in the first or in the second part. -/
theorem append_eq_cons {α : Type*} {A B y₁ y₂ : List α} {z : α} (h : A ++ B = y₁ ++ z :: y₂) :
    (∃ a, A = y₁ ++ z :: a ∧ y₂ = a ++ B) ∨ (∃ b, B = b ++ z :: y₂ ∧ y₁ = A ++ b) := by
  rcases List.append_eq_append_iff.1 h with ⟨a', h1, h2⟩ | ⟨c', h1, h2⟩
  · exact Or.inr ⟨a', h2, h1⟩
  · rcases c' with _ | ⟨q, c'⟩
    · exact Or.inr ⟨[], by simpa using h2.symm, by simpa using h1.symm⟩
    · injection h2 with h3 h4
      subst h3
      exact Or.inl ⟨c', h1, h4⟩

/-- Noncrossing perfect matchings of signed letters. -/
inductive Bal : List Lt → Prop
  | nil : Bal []
  | pair (j : ℤ) (b : Bool) {u v} : Bal u → Bal v → Bal ((j, b) :: (u ++ (j, !b) :: v))

namespace Bal

theorem insert (x : ℤ) (b : Bool) : ∀ {l}, Bal l → ∀ {L₁ L₂}, l = L₁ ++ L₂ →
    Bal (L₁ ++ (x, b) :: (x, !b) :: L₂) := by
  intro l h
  induction h with
  | nil =>
    intro L₁ L₂ h
    simp only [List.nil_eq, List.append_eq_nil_iff] at h
    obtain ⟨rfl, rfl⟩ := h
    exact .pair x b .nil .nil
  | @pair j c u v hu hv ih1 ih2 =>
    intro L₁ L₂ h
    rcases L₁ with _ | ⟨y, L₁⟩
    · simp only [List.nil_append] at h ⊢
      rw [← h]
      exact .pair x b .nil (.pair j c hu hv)
    · injection h with h1 h2
      subst h1
      rcases List.append_eq_append_iff.1 h2 with ⟨a', rfl, hb⟩ | ⟨c', rfl, rfl⟩
      · rcases a' with _ | ⟨p, a'⟩
        · simp only [List.nil_append] at hb
          subst hb
          have := Bal.pair j c (ih1 (L₁ := u) (L₂ := []) (by simp)) hv
          simpa using this
        · injection hb with f1 f2
          subst f1
          have := Bal.pair j c hu (ih2 f2)
          simpa using this
      · have := Bal.pair j c (ih1 rfl) hv
        simpa using this

theorem mk_eq_one {l : List Lt} (h : Bal l) : FreeGroup.mk l = 1 := by
  induction h with
  | nil => rfl
  | @pair j b u v _ _ ih1 ih2 =>
    have e : (j, b) :: (u ++ (j, !b) :: v) = [(j, b)] ++ (u ++ ([(j, !b)] ++ v)) := by simp
    rw [e, ← FreeGroup.mul_mk, ← FreeGroup.mul_mk, ← FreeGroup.mul_mk, ih1, ih2, one_mul, mul_one]
    have : FreeGroup.mk [(j, !b)] = (FreeGroup.mk [(j, b)])⁻¹ := by
      rw [FreeGroup.inv_mk]; simp [FreeGroup.invRev]
    rw [this, mul_inv_cancel]

theorem iff_mk {l : List Lt} : Bal l ↔ FreeGroup.mk l = 1 := by
  refine ⟨mk_eq_one, fun h => ?_⟩
  have h1 : FreeGroup.mk l = FreeGroup.mk [] := h
  obtain ⟨c, hc1, hc2⟩ := FreeGroup.Red.exact.1 h1
  have hc : c = [] := FreeGroup.Red.nil_iff.1 hc2
  subst hc
  clear h h1 hc2
  induction hc1 using Relation.ReflTransGen.head_induction_on with
  | refl => exact .nil
  | head hs _ ih =>
    cases hs with
    | not => exact ih.insert _ _ rfl

theorem rotate {u v : List Lt} (h : Bal (u ++ v)) : Bal (v ++ u) := by
  rw [iff_mk, ← FreeGroup.mul_mk] at h ⊢
  exact mul_eq_one_comm.1 h

theorem of_mk_eq {u v : List Lt} (h : Bal u) (e : FreeGroup.mk u = FreeGroup.mk v) : Bal v := by
  rw [iff_mk, ← e]; exact h.mk_eq_one

/-- A letter of a balanced list has a partner, and both sides are balanced. -/
theorem split (k : ℤ) (b : Bool) : ∀ {l}, Bal l → ∀ {x y}, l = x ++ (k, b) :: y →
    (∃ y₁ y₂, y = y₁ ++ (k, !b) :: y₂ ∧ Bal y₁ ∧ Bal (x ++ y₂)) ∨
    (∃ x₁ x₂, x = x₁ ++ (k, !b) :: x₂ ∧ Bal x₂ ∧ Bal (x₁ ++ y)) := by
  intro l h
  induction h with
  | nil => intro x y h; simp at h
  | @pair j c u v hu hv ih1 ih2 =>
    intro x y h
    rcases x with _ | ⟨p, x⟩
    · simp only [List.nil_append] at h
      injection h with h1 h2
      injection h1 with h3 h4
      subst h3; subst h4; subst h2
      exact Or.inl ⟨u, v, rfl, hu, by simpa using hv⟩
    · injection h with h1 h2
      subst h1
      rcases List.append_eq_append_iff.1 h2 with ⟨a', rfl, hb⟩ | ⟨c', rfl, hb⟩
      · rcases a' with _ | ⟨q, a'⟩
        · simp only [List.nil_append] at hb
          injection hb with f1 f2
          injection f1 with f3 f4
          subst f3; subst f2; subst f4
          right
          exact ⟨[], u, by simp, hu, by simpa using hv⟩
        · injection hb with f1 f2
          subst f1
          rcases ih2 f2 with ⟨y₁, y₂, rfl, h3, h4⟩ | ⟨x₁, x₂, rfl, h3, h4⟩
          · left
            refine ⟨y₁, y₂, rfl, h3, ?_⟩
            have := Bal.pair j c hu h4
            simpa using this
          · right
            refine ⟨(j, c) :: (u ++ (j, !c) :: x₁), x₂, by simp, h3, ?_⟩
            have := Bal.pair j c hu h4
            simpa using this
      · rcases c' with _ | ⟨q, c'⟩
        · simp only [List.nil_append] at hb
          injection hb with f1 f2
          injection f1 with f3 f4
          subst f3; subst f2; subst f4
          right
          exact ⟨[], x, by simp, by simpa using hu, by simpa using hv⟩
        · injection hb with f1 f2
          subst f1; subst f2
          rcases ih1 rfl with ⟨y₁, y₂, rfl, h3, h4⟩ | ⟨x₁, x₂, rfl, h3, h4⟩
          · left
            refine ⟨y₁, y₂ ++ (j, !c) :: v, by simp, h3, ?_⟩
            have := Bal.pair j c h4 hv
            simpa using this
          · right
            refine ⟨(j, c) :: x₁, x₂, by simp, h3, ?_⟩
            have := Bal.pair j c h4 hv
            simpa using this

/-- In a balanced list every letter has a letter of the opposite sign at the same level. -/
theorem mem_not {l : List Lt} (h : Bal l) {j : ℤ} {b : Bool} (hm : (j, b) ∈ l) : (j, !b) ∈ l := by
  obtain ⟨x, y, rfl⟩ := List.append_of_mem hm
  rcases h.split j b rfl with ⟨y₁, y₂, rfl, _, _⟩ | ⟨x₁, x₂, rfl, _, _⟩ <;> simp

/-- If no level carries both signs, the list is empty. -/
theorem eq_nil {l : List Lt} (h : Bal l) (hs : ∀ j, (j, true) ∈ l → (j, false) ∉ l) : l = [] := by
  cases h with
  | nil => rfl
  | pair j b hu hv =>
    cases b
    · exact absurd (by simp) (hs j (by simp))
    · exact absurd (by simp) (hs j (by simp))

end Bal

/-! ### Pieces -/

/-- Pieces of a trace: loose letters and blocks of main bridges.  `full = false`
means that the letter `A` of the bridge is missing. -/
inductive Piece
  | loose (a : Lt)
  | item (k : ℤ) (full : Bool) (I : List Lt)

section

variable (σ : ℤ → Bool) (main : ℤ → Prop) (V : ℤ → Prop)

def pre (k : ℤ) (f : Bool) : List Lt := if σ k then (if f then [(k, true)] else []) else [(k, false)]
def post (k : ℤ) (f : Bool) : List Lt := if σ k then [(k, false)] else (if f then [(k, true)] else [])

def render : List Piece → List Lt
  | [] => []
  | .loose a :: ps => a :: render ps
  | .item k f I :: ps => pre σ k f ++ I ++ post σ k f ++ render ps

/-- Constraint on the positive letters inside the block of `t`. -/
def Typed (t : ℤ) (I : List Lt) : Prop :=
  ∀ w, (w, true) ∈ I → main w → w ≠ t ∧ (V w → σ w ≠ σ t) ∧ (¬ V w → V t)

def keys : List Piece → List ℤ
  | [] => []
  | .loose _ :: ps => keys ps
  | .item k _ _ :: ps => k :: keys ps

def OKp : Piece → Prop
  | .loose a => ¬ main a.1
  | .item k _ I => main k ∧ Typed σ main V k I

def OK (ps : List Piece) : Prop := (∀ p ∈ ps, OKp σ main V p) ∧ (keys ps).Nodup

end

section

variable {σ : ℤ → Bool} {main : ℤ → Prop} {V : ℤ → Prop}

theorem render_append (p q : List Piece) : render σ (p ++ q) = render σ p ++ render σ q := by
  induction p with
  | nil => rfl
  | cons a p ih => cases a <;> simp [render, ih]

theorem keys_append (p q : List Piece) : keys (p ++ q) = keys p ++ keys q := by
  induction p with
  | nil => rfl
  | cons a p ih => cases a <;> simp [keys, ih]

theorem mem_keys {ps : List Piece} {k : ℤ} {f : Bool} {I : List Lt} (h : Piece.item k f I ∈ ps) :
    k ∈ keys ps := by
  induction ps with
  | nil => simp at h
  | cons a ps ih =>
    rcases List.mem_cons.1 h with rfl | h'
    · simp [keys]
    · have := ih h'
      cases a <;> simp [keys, this]

/-- Where a positive main letter can be, when its own block is not in the list. -/
theorem find_pos {k : ℤ} (hk : main k) : ∀ (ps : List Piece), (∀ p ∈ ps, OKp σ main V p) →
    k ∉ keys ps → ∀ y₁ y₂, render σ ps = y₁ ++ (k, true) :: y₂ →
    ∃ P Q t f I₁ I₂, ps = P ++ .item t f (I₁ ++ (k, true) :: I₂) :: Q ∧
      y₁ = render σ P ++ pre σ t f ++ I₁ ∧ y₂ = I₂ ++ post σ t f ++ render σ Q := by
  intro ps
  induction ps with
  | nil => intro _ _ y₁ y₂ h; simp [render] at h
  | cons a ps ih =>
    intro hok hnk y₁ y₂ h
    have hok' : ∀ p ∈ ps, OKp σ main V p := fun p hp => hok p (by simp [hp])
    cases a with
    | loose a =>
      simp only [render] at h
      rcases y₁ with _ | ⟨b, y₁⟩
      · simp only [List.nil_append] at h
        injection h with h1 _
        have := hok (.loose a) (by simp)
        simp [OKp, h1, hk] at this
      · injection h with h1 h2
        subst h1
        obtain ⟨P, Q, t, f, I₁, I₂, rfl, rfl, rfl⟩ := ih hok' (by simpa [keys] using hnk) _ _ h2
        exact ⟨.loose a :: P, Q, t, f, I₁, I₂, by simp, by simp [render], rfl⟩
    | item t f I =>
      have hkt : k ≠ t ∧ k ∉ keys ps := by simpa [keys, not_or] using hnk
      simp only [render] at h
      have hpre : (k, true) ∉ pre σ t f := by
        unfold pre; split <;> [split; skip] <;> simp [hkt.1]
      have hpost : (k, true) ∉ post σ t f := by
        unfold post; split <;> [skip; split] <;> simp [hkt.1]
      rw [List.append_assoc, List.append_assoc] at h
      rcases append_eq_cons h with ⟨a, ha, _⟩ | ⟨b, hb, rfl⟩
      · exact absurd (by rw [ha]; simp) hpre
      rcases append_eq_cons hb with ⟨a, rfl, rfl⟩ | ⟨c, hc, rfl⟩
      · exact ⟨[], ps, t, f, b, a, by simp, by simp [render], by simp⟩
      rcases append_eq_cons hc with ⟨a, ha, _⟩ | ⟨d, hd, rfl⟩
      · exact absurd (by rw [ha]; simp) hpost
      obtain ⟨P, Q, t', f', I₁, I₂, rfl, rfl, rfl⟩ := ih hok' hkt.2 _ _ hd
      exact ⟨.item t f I :: P, Q, t', f', I₁, I₂, by simp, by simp [render], rfl⟩

theorem Typed.sub {t : ℤ} {I J : List Lt} (h : Typed σ main V t I) (hs : ∀ a ∈ J, a ∈ I) :
    Typed σ main V t J := fun w hw => h w (hs _ hw)

/-- The pure case: the block of `t` absorbs the inside of the block of `k`. -/
theorem Typed.absorb {k t : ℤ} {f : Bool} {I J : List Lt} (hk : Typed σ main V k I)
    (ht : Typed σ main V t J) (hkt : k ≠ t) (hV : ¬ V k) (hVt : V t) (hσ : σ k = σ t) :
    Typed σ main V t ((if f then [(k, true)] else []) ++ I ++ J) := by
  intro w hw hm
  rcases List.mem_append.1 hw with hw | hw
  · rcases List.mem_append.1 hw with hw | hw
    · obtain rfl : w = k := by split at hw <;> simp_all
      exact ⟨hkt, fun h => absurd h hV, fun _ => hVt⟩
    · obtain ⟨_, h2, h3⟩ := hk w hw hm
      have hVw : V w := by
        by_contra h
        exact hV (h3 h)
      refine ⟨?_, fun h => hσ ▸ h2 h, fun h => absurd hVw h⟩
      rintro rfl
      exact h2 hVw hσ.symm
  · exact ht w hw hm

theorem OK.of_parts {ps : List Piece} (h1 : ∀ p ∈ ps, OKp σ main V p) (h2 : (keys ps).Nodup) :
    OK σ main V ps := ⟨h1, h2⟩

set_option maxHeartbeats 1000000 in
/-- **Core theorem.**  In a balanced concatenation of typed blocks, every
bridge letter `U` is matched with its own `A`, and the inside of its block is
balanced. -/
theorem core : ∀ (n : ℕ) (ps : List Piece), (render σ ps).length ≤ n → OK σ main V ps →
    Bal (render σ ps) → ∀ k f I, Piece.item k f I ∈ ps → f = true ∧ Bal I := by
  intro n
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    intro ps hn hok hbal k f I hmem
    obtain ⟨P₁, P₂, rfl⟩ := List.append_of_mem hmem
    obtain ⟨hp, hnd⟩ := hok
    have hp1 : ∀ p ∈ P₁, OKp σ main V p := fun p h => hp p (by simp [h])
    have hp2 : ∀ p ∈ P₂, OKp σ main V p := fun p h => hp p (by simp [h])
    obtain ⟨hk, hI⟩ : main k ∧ Typed σ main V k I := hp (.item k f I) (by simp)
    rw [keys_append] at hnd
    simp only [keys] at hnd
    rw [List.nodup_append] at hnd
    obtain ⟨nd1, nd2, nd3⟩ := hnd
    obtain ⟨hk2, nd2⟩ := List.nodup_cons.1 nd2
    have hk1 : k ∉ keys P₁ := fun h => nd3 k h k (by simp) rfl
    have hkI : (k, true) ∉ I := fun h => (hI k h hk).1 rfl
    -- contradiction from a broken item in a shorter balanced list
    have bad : ∀ (A B : List Piece) (t : ℤ) (J : List Lt),
        (∀ p ∈ A, p ∈ P₁ ∨ p ∈ P₂) → (∀ p ∈ B, p ∈ P₁ ∨ p ∈ P₂) →
        main t → Typed σ main V t J → (keys (A ++ .item t false J :: B)).Nodup →
        (render σ (A ++ .item t false J :: B)).length < n →
        Bal (render σ (A ++ .item t false J :: B)) → False := by
      intro A B t J hA hB ht hJ hnd hlen hb
      have := ih _ hlen (A ++ .item t false J :: B) le_rfl ⟨?_, hnd⟩ hb t false J (by simp)
      · exact absurd this.1 (by simp)
      · intro p hp'
        rcases List.mem_append.1 hp' with h | h
        · rcases hA p h with h | h
          · exact hp1 p h
          · exact hp2 p h
        · rcases List.mem_cons.1 h with rfl | h
          · exact ⟨ht, hJ⟩
          · rcases hB p h with h | h
            · exact hp1 p h
            · exact hp2 p h
    rw [render_append] at hbal hn
    simp only [render] at hbal hn
    rcases hσk : σ k with _ | _
    · -- `U` first
      have epre : pre σ k f = [(k, false)] := by simp [pre, hσk]
      have epost : post σ k f = if f then [(k, true)] else [] := by simp [post, hσk]
      rw [epre, epost] at hbal hn
      rcases hbal.split k false (x := render σ P₁)
        (y := I ++ (if f then [(k, true)] else []) ++ render σ P₂) (by simp) with
        ⟨y₁, y₂, hy, hb1, hb2⟩ | ⟨x₁, x₂, hx, hb1, hb2⟩
      · simp only [Bool.not_false] at hy
        rw [List.append_assoc] at hy
        rcases append_eq_cons hy with ⟨a, ha, _⟩ | ⟨b, hb, rfl⟩
        · exact absurd (by rw [ha]; simp) hkI
        rcases append_eq_cons hb with ⟨a, ha, ha'⟩ | ⟨c, hc, rfl⟩
        · -- matched with its own `A`
          rcases f with _ | _
          · simp at ha
          · simp only [ite_true] at ha
            rcases b with _ | ⟨q, b⟩
            · exact ⟨rfl, by simpa using hb1⟩
            · simp at ha
        · obtain ⟨P, Q, t, g, I₁, I₂, rfl, rfl, rfl⟩ := find_pos hk P₂ hp2 hk2 _ _ hc
          obtain ⟨ht, hJ⟩ : main t ∧ Typed σ main V t (I₁ ++ (k, true) :: I₂) :=
            hp2 (.item t g _) (by simp)
          have hkt := hJ k (by simp) hk
          rw [keys_append] at nd2 nd3 hk2
          simp only [keys] at nd2 nd3 hk2
          rcases hσt : σ t with _ | _
          · -- pure
            have hVk : ¬ V k := fun h => hkt.2.1 h (by rw [hσk, hσt])
            have hty := Typed.absorb (f := f) hI (hJ.sub (J := I₁) (by intro a h; simp [h])) hkt.1
              hVk (hkt.2.2 hVk) (by rw [hσk, hσt])
            refine (bad P [] t (I₁ ++ I ++ (if f then [(k, true)] else [])) (by simp_all)
              (by simp) ht ?_ ?_ ?_ ?_).elim
            · intro w hw; exact hty w (by
                simp only [List.mem_append] at hw ⊢; tauto)
            · rw [keys_append]; simp only [keys]
              rw [List.nodup_append] at nd2 ⊢
              refine ⟨nd2.1, by simp, ?_⟩
              intro a ha b hb
              simp only [List.mem_singleton] at hb
              exact nd2.2.2 a ha b (by simp [hb])
            · rw [render_append]
              simp only [render, pre, post, hσt]
              simp only [render_append, render, pre, post, hσt, List.length_append,
                List.length_cons, List.length_nil] at hn ⊢
              simp at hn ⊢
              omega
            · rw [render_append]
              simp only [render, pre, post, hσt]
              have := Bal.rotate (u := I ++ (if f then [(k, true)] else []))
                (v := render σ P ++ pre σ t g ++ I₁) (by simpa using hb1)
              simpa [pre, hσt] using this
          · -- mixed
            refine (bad P₁ Q t I₂ (by simp_all) (by simp_all) ht
              (hJ.sub (by intro a h; simp [h])) ?_ ?_ ?_).elim
            · rw [keys_append]; simp only [keys]
              rw [List.nodup_append]
              rw [List.nodup_append] at nd2
              refine ⟨nd1, nd2.2.1, ?_⟩
              intro a ha b hb
              exact nd3 a ha b (by simp only [List.mem_cons, List.mem_append] at hb ⊢; tauto)
            · simp only [render_append, render, pre, post, hσt, List.length_append,
                List.length_cons, List.length_nil] at hn ⊢
              simp at hn ⊢
              omega
            · rw [render_append]
              simp only [render, pre, post, hσt]
              simpa [post, hσt] using hb2
      · simp only [Bool.not_false] at hx
        obtain ⟨P, Q, t, g, I₁, I₂, rfl, rfl, rfl⟩ := find_pos hk P₁ hp1 hk1 _ _ hx
        obtain ⟨ht, hJ⟩ : main t ∧ Typed σ main V t (I₁ ++ (k, true) :: I₂) :=
          hp1 (.item t g _) (by simp)
        have hkt := hJ k (by simp) hk
        rw [keys_append] at nd1 nd3 hk1
        simp only [keys] at nd1 nd3 hk1
        rcases hσt : σ t with _ | _
        · -- pure
          have hVk : ¬ V k := fun h => hkt.2.1 h (by rw [hσk, hσt])
          have hty := Typed.absorb (f := f) hI (hJ.sub (J := I₁) (by intro a h; simp [h])) hkt.1
            hVk (hkt.2.2 hVk) (by rw [hσk, hσt])
          refine (bad P P₂ t (I₁ ++ I ++ (if f then [(k, true)] else [])) (by simp_all)
            (by simp_all) ht ?_ ?_ ?_ ?_).elim
          · intro w hw; exact hty w (by
              simp only [List.mem_append] at hw ⊢; tauto)
          · rw [keys_append]; simp only [keys]
            rw [List.nodup_append] at nd1 ⊢
            refine ⟨nd1.1, ?_, ?_⟩
            · rw [List.nodup_cons]
              exact ⟨fun h => nd3 t (by simp) t (by simp [h]) rfl, nd2⟩
            · intro a ha b hb
              rcases List.mem_cons.1 hb with rfl | hb
              · exact nd1.2.2 a ha b (by simp)
              · exact nd3 a (by simp [ha]) b (by simp [hb])
          · simp only [render_append, render, pre, post, hσt, List.length_append,
              List.length_cons, List.length_nil] at hn ⊢
            simp at hn ⊢
            omega
          · rw [render_append]
            simp only [render, pre, post, hσt]
            simpa [pre, hσt] using hb2
        · -- mixed
          refine (bad [] Q t I₂ (by simp) (by simp_all) ht
            (hJ.sub (by intro a h; simp [h])) ?_ ?_ ?_).elim
          · simp only [List.nil_append, keys]
            rw [List.nodup_append] at nd1
            exact nd1.2.1
          · simp only [List.nil_append, render_append, render, pre, post, hσt, List.length_append,
              List.length_cons, List.length_nil] at hn ⊢
            simp at hn ⊢
            omega
          · simp only [List.nil_append, render, pre, post, hσt]
            simpa [post, hσt] using hb1
    · -- `A` first
      have epre : pre σ k f = if f then [(k, true)] else [] := by simp [pre, hσk]
      have epost : post σ k f = [(k, false)] := by simp [post, hσk]
      rw [epre, epost] at hbal hn
      rcases hbal.split k false (x := render σ P₁ ++ (if f then [(k, true)] else []) ++ I)
        (y := render σ P₂) (by simp) with
        ⟨y₁, y₂, hy, hb1, hb2⟩ | ⟨x₁, x₂, hx, hb1, hb2⟩
      · simp only [Bool.not_false] at hy
        obtain ⟨P, Q, t, g, I₁, I₂, rfl, rfl, rfl⟩ := find_pos hk P₂ hp2 hk2 _ _ hy
        obtain ⟨ht, hJ⟩ : main t ∧ Typed σ main V t (I₁ ++ (k, true) :: I₂) :=
          hp2 (.item t g _) (by simp)
        have hkt := hJ k (by simp) hk
        rw [keys_append] at nd2 nd3 hk2
        simp only [keys] at nd2 nd3 hk2
        rcases hσt : σ t with _ | _
        · -- mixed
          refine (bad P [] t I₁ (by simp_all) (by simp) ht
            (hJ.sub (by intro a h; simp [h])) ?_ ?_ ?_).elim
          · rw [keys_append]; simp only [keys]
            rw [List.nodup_append] at nd2 ⊢
            refine ⟨nd2.1, by simp, ?_⟩
            intro a ha b hb
            simp only [List.mem_singleton] at hb
            exact nd2.2.2 a ha b (by simp [hb])
          · simp only [render_append, render, pre, post, hσt, List.length_append,
              List.length_cons, List.length_nil] at hn ⊢
            simp at hn ⊢
            omega
          · rw [render_append]
            simp only [render, pre, post, hσt]
            simpa [pre, hσt] using hb1
        · -- pure
          have hVk : ¬ V k := fun h => hkt.2.1 h (by rw [hσk, hσt])
          have hty := Typed.absorb (f := f) hI (hJ.sub (J := I₂) (by intro a h; simp [h])) hkt.1
            hVk (hkt.2.2 hVk) (by rw [hσk, hσt])
          refine (bad P₁ Q t ((if f then [(k, true)] else []) ++ I ++ I₂) (by simp_all)
            (by simp_all) ht hty ?_ ?_ ?_).elim
          · rw [keys_append]; simp only [keys]
            rw [List.nodup_append]
            rw [List.nodup_append] at nd2
            refine ⟨nd1, nd2.2.1, ?_⟩
            intro a ha b hb
            exact nd3 a ha b (by simp only [List.mem_cons, List.mem_append] at hb ⊢; tauto)
          · simp only [render_append, render, pre, post, hσt, List.length_append,
              List.length_cons, List.length_nil] at hn ⊢
            simp at hn ⊢
            omega
          · rw [render_append]
            simp only [render, pre, post, hσt]
            simpa [post, hσt] using hb2
      · simp only [Bool.not_false] at hx
        rcases append_eq_cons hx with ⟨a, ha, rfl⟩ | ⟨b, hb, _⟩
        swap
        · exact absurd (by rw [hb]; simp) hkI
        rcases append_eq_cons ha with ⟨c, hc, rfl⟩ | ⟨b, hb, _⟩
        swap
        · rcases f with _ | _
          · simp at hb
          · simp only [ite_true] at hb
            rcases b with _ | ⟨q, b⟩
            · simp only [List.nil_append, List.cons.injEq, true_and] at hb
              subst hb
              exact ⟨rfl, by simpa using hb1⟩
            · simp at hb
        obtain ⟨P, Q, t, g, I₁, I₂, rfl, rfl, rfl⟩ := find_pos hk P₁ hp1 hk1 _ _ hc
        obtain ⟨ht, hJ⟩ : main t ∧ Typed σ main V t (I₁ ++ (k, true) :: I₂) :=
          hp1 (.item t g _) (by simp)
        have hkt := hJ k (by simp) hk
        rw [keys_append] at nd1 nd3 hk1
        simp only [keys] at nd1 nd3 hk1
        rcases hσt : σ t with _ | _
        · -- mixed
          refine (bad P P₂ t I₁ (by simp_all) (by simp_all) ht
            (hJ.sub (by intro a h; simp [h])) ?_ ?_ ?_).elim
          · rw [keys_append]; simp only [keys]
            rw [List.nodup_append] at nd1 ⊢
            refine ⟨nd1.1, ?_, ?_⟩
            · rw [List.nodup_cons]
              exact ⟨fun h => nd3 t (by simp) t (by simp [h]) rfl, nd2⟩
            · intro a' ha' b hb
              rcases List.mem_cons.1 hb with rfl | hb
              · exact nd1.2.2 a' ha' b (by simp)
              · exact nd3 a' (by simp [ha']) b (by simp [hb])
          · simp only [render_append, render, pre, post, hσt, List.length_append,
              List.length_cons, List.length_nil] at hn ⊢
            simp at hn ⊢
            omega
          · rw [render_append]
            simp only [render, pre, post, hσt]
            simpa [pre, hσt] using hb2
        · -- pure
          have hVk : ¬ V k := fun h => hkt.2.1 h (by rw [hσk, hσt])
          have hty := Typed.absorb (f := f) hI (hJ.sub (J := I₂) (by intro a h; simp [h])) hkt.1
            hVk (hkt.2.2 hVk) (by rw [hσk, hσt])
          refine (bad [] Q t ((if f then [(k, true)] else []) ++ I ++ I₂) (by simp)
            (by simp_all) ht hty ?_ ?_ ?_).elim
          · simp only [List.nil_append, keys]
            rw [List.nodup_append] at nd1
            exact nd1.2.1
          · simp only [List.nil_append, render_append, render, pre, post, hσt, List.length_append,
              List.length_cons, List.length_nil] at hn ⊢
            simp at hn ⊢
            omega
          · simp only [List.nil_append, render, pre, post, hσt]
            have := Bal.rotate (u := I₂ ++ post σ t g ++ render σ Q)
              (v := (if f then [(k, true)] else []) ++ I) (by simpa using hb1)
            simpa [post, hσt] using this

end

end RNAComplexity
