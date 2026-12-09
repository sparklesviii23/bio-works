import Complexity.Hardness

/-!
# Composition of the designed words, and the size of the targets

For cluster sizes `3` and `1` the words of the reduction have no run of four
equal letters, because they have no run of four letters of the same class
(`C`, `G` against `A`, `U`).  A padding stack brings the GC content into the
window from 40 to 60 percent.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

attribute [-simp] RNA.Nucleotide.comp

/-! ### Runs -/

/-- `true` for `C` and `G`. -/
def gcb : Nucleotide → Bool
  | .C => true
  | .G => true
  | _ => false

/-- Scan of a word with the class and the length of the current run. -/
inductive Sc : Bool × ℕ → List Nucleotide → Bool × ℕ → Prop
  | nil (s) : Sc s [] s
  | same {b k x w s} : gcb x = b → k < 3 → Sc (b, k + 1) w s → Sc (b, k) (x :: w) s
  | diff {b k x w s} : gcb x ≠ b → Sc (gcb x, 1) w s → Sc (b, k) (x :: w) s

theorem Sc.append {s t r : Bool × ℕ} {u v : List Nucleotide} (h : Sc s u t) (h' : Sc t v r) :
    Sc s (u ++ v) r := by
  induction h with
  | nil s => exact h'
  | same h1 h2 _ ih => exact .same h1 h2 (ih h')
  | diff h1 _ ih => exact .diff h1 (ih h')

theorem Sc.split {s r : Bool × ℕ} : ∀ {u v : List Nucleotide}, Sc s (u ++ v) r →
    ∃ t, Sc s u t ∧ Sc t v r := by
  intro u
  induction u generalizing s with
  | nil => intro v h; exact ⟨s, .nil s, h⟩
  | cons x u ih =>
    intro v h
    cases h with
    | same h1 h2 h => obtain ⟨t, a, b⟩ := ih h; exact ⟨t, .same h1 h2 a, b⟩
    | diff h1 h => obtain ⟨t, a, b⟩ := ih h; exact ⟨t, .diff h1 a, b⟩

/-- A scanned word has no run of four equal letters. -/
theorem Sc.run {s r : Bool × ℕ} {w : List Nucleotide} (h : Sc s w r) : RunLe3 w := by
  rintro p q x rfl
  obtain ⟨⟨b, k⟩, _, h⟩ := h.split
  -- after `j` letters of one class the counter is at least `j`
  have key : ∀ (j : ℕ) (b : Bool) (k : ℕ), b = gcb x → 4 ≤ k + j → k ≤ 3 → ∀ {w r},
      Sc (b, k) (List.replicate j x ++ w) r → False := by
    intro j
    induction j with
    | zero => intro b k _ h1 h2; omega
    | succ j ih =>
      intro b k hb h1 h2 w r h
      rw [List.replicate_succ, List.cons_append] at h
      cases h with
      | same _ h3 h => exact ih b (k + 1) hb (by omega) (by omega) h
      | diff h3 _ => exact h3 hb.symm
  cases h with
  | same h1 h2 h => exact key 3 b (k + 1) h1.symm (by omega) (by omega) (w := q) h
  | diff h1 h => exact key 3 (gcb x) 1 rfl (by omega) (by omega) (w := q) h

theorem Sc.v {x : Nucleotide} (hx : Vert x) {s : Bool × ℕ} (h : s.1 = false) : Sc s [x] (true, 1) := by
  obtain ⟨b, k⟩ := s
  simp only at h; subst h
  have hg : gcb x = true := by rcases hx with rfl | rfl <;> rfl
  have := Sc.diff (b := false) (k := k) (x := x) (w := []) (s := (true, 1)) (by simp [hg])
    (by rw [hg]; exact .nil _)
  exact this

theorem Sc.vv {x : Nucleotide} (hx : Vert x) : Sc (true, 1) [x] (true, 2) := by
  have hg : gcb x = true := by rcases hx with rfl | rfl <;> rfl
  exact .same hg (by omega) (.nil _)

theorem Sc.w {x : Nucleotide} (hx : gcb x = false) (k : ℕ) : Sc (true, k) [x] (false, 1) :=
  .diff (by simp [hx]) (by rw [hx]; exact .nil _)

theorem Sc.aaa (k : ℕ) : Sc (true, k) [.A, .A, .A] (false, 3) :=
  (Sc.w rfl k).append (.same rfl (by omega) (.same rfl (by omega) (.nil _)))

/-- Parameters of the balanced model. -/
def P4 : Par := ⟨3, 1, false⟩

theorem scan_line : ∀ (L : LLn), Alt L.erase → ∀ x, Vert x →
    (L ≠ .nil → ∀ s : Bool × ℕ, s.1 = false → ∃ k, Sc s (lw P4 x L) (true, k) ∧ (k = 1 ∨ k = 2)) ∧
    (∀ R, L = .dot R → ∀ s : Bool × ℕ, (s.1 = false ∨ s = (true, 1)) →
      Sc s (lw P4 x L) (true, 1)) := by
  intro L
  induction L with
  | nil => intro _ x _; exact ⟨fun h => absurd rfl h, by simp⟩
  | dot R ih =>
    intro hA x hx
    have hA' := (show Alt (Ln.dot _) from hA).dot_inv
    have key : ∀ s : Bool × ℕ, (s.1 = false ∨ s = (true, 1)) → Sc s (lw P4 x (.dot R)) (true, 1) := by
      intro s hs
      rw [lw_dot]
      obtain ⟨k, hk⟩ : ∃ k, Sc s [x] (true, k) := by
        rcases hs with hs | rfl
        · exact ⟨1, Sc.v hx hs⟩
        · exact ⟨2, Sc.vv hx⟩
      have h1 := hk.append (Sc.aaa k)
      cases R with
      | nil =>
        have := h1.append (Sc.v hx.comp (s := (false, 3)) rfl)
        simpa [lw, fr, FT.word, LLn.rc, P4, List.replicate] using this
      | dot R' =>
        obtain ⟨k', h2, _⟩ := (ih hA' x hx).1 (by simp) (false, 3) rfl
        have := ((h1.append h2).append (Sc.w (x := .A) rfl k')).append (Sc.v hx.comp (s := (false, 1)) rfl)
        simpa [LLn.rc, P4, List.replicate] using this
      | br o s u d R' =>
        obtain ⟨k', h2, _⟩ := (ih hA' x hx).1 (by simp) (false, 3) rfl
        have := ((h1.append h2).append (Sc.w (x := .A) rfl k')).append (Sc.v hx.comp (s := (false, 1)) rfl)
        simpa [LLn.rc, P4, List.replicate] using this
    exact ⟨fun _ s hs => ⟨1, key s (Or.inl hs), Or.inl rfl⟩, fun _ _ s hs => key s hs⟩
  | br o s u d R ih1 ih2 ih3 =>
    intro hA x hx
    refine ⟨fun _ s' hs => ⟨2, ?_, Or.inr rfl⟩, by simp⟩
    have hA' := (show Alt (Ln.br _ _ _) from hA).br_inv
    obtain ⟨hu, hd, hR, ⟨u', eu⟩, ⟨d', ed⟩⟩ := hA'
    obtain ⟨u₁, rfl⟩ : ∃ u₁, u = .dot u₁ := by
      cases u <;> simp [LLn.erase] at eu; exact ⟨_, rfl⟩
    obtain ⟨d₁, rfl⟩ : ∃ d₁, d = .dot d₁ := by
      cases d <;> simp [LLn.erase] at ed; exact ⟨_, rfl⟩
    obtain ⟨R₁, rfl⟩ : ∃ R₁, R = .dot R₁ := by
      have hA2 : Alt (Ln.br _ _ _) := hA
      cases R with
      | nil => simp only [LLn.erase] at hA2; cases hA2
      | br _ _ _ _ _ => simp only [LLn.erase] at hA2; cases hA2
      | dot R => exact ⟨R, rfl⟩
    have hy := hx.dir s
    have hb : gcb (bl o) = false ∧ gcb (bl o).comp = false := by cases o <;> exact ⟨rfl, rfl⟩
    have h1 := (Sc.v hx hs).append (Sc.w hb.1 1)
    have h2 := h1.append ((ih1 hu _ hy).2 u₁ rfl (false, 1) (Or.inl rfl))
    have h3 := h2.append ((ih2 hd _ hy.comp).2 d₁ rfl (true, 1) (Or.inr rfl))
    have h4 := (h3.append (Sc.w hb.2 1)).append ((ih3 hR x hx).2 R₁ rfl (false, 1) (Or.inl rfl))
    have h5 := h4.append (Sc.vv hx.comp)
    rw [lw_br]
    simpa [hw, P4] using h5

theorem padF_word (p : ℕ) (k : FT) : (padF p k).word = (padF p .nil).word ++ k.word := by
  cases p with
  | zero => simp [padF, FT.word]
  | succ p => simp [padF, FT.word]

theorem scan_pad : ∀ (p k : ℕ), 1 ≤ p → Sc (false, k) (padF p .nil).word (true, 2) := by
  have hG : Vert Nucleotide.G := Or.inr rfl
  have hC : Vert Nucleotide.C := Or.inl rfl
  intro p
  induction p with
  | zero => intro k h; omega
  | succ p ih =>
    intro k _
    have h1 := ((Sc.v hG (s := (false, k)) rfl).append (Sc.vv hG)).append (Sc.w (x := .A) rfl 2)
    have h3 := (Sc.v hC (s := (false, 1)) rfl).append (Sc.vv hC)
    have h4 := (Sc.v hC (s := (false, 2)) rfl).append (Sc.vv hC)
    rcases p with _ | p
    · have h2 : Sc (false, 1) [.U] (false, 2) := .same rfl (by omega) (.nil _)
      have := (h1.append h2).append h4
      simpa [padF, FT.word, Nucleotide.comp] using this
    · have := ((h1.append (ih 1 (by omega))).append (Sc.w (x := .U) rfl 2)).append h3
      simpa [padF, FT.word, Nucleotide.comp] using this

/-! ### GC content -/

theorem gc_append (u v : List Nucleotide) : gc (u ++ v) = gc u + gc v := by
  simp [gc, List.countP_append]

theorem gc_cons (x : Nucleotide) (v : List Nucleotide) :
    gc (x :: v) = (if gcb x then 1 else 0) + gc v := by
  cases x <;> simp [gc, gcb] <;> omega

theorem gc_as (n : ℕ) : gc (List.replicate n .A) = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => rw [List.replicate_succ, gc_cons, ih]; rfl

theorem gc_nil : gc [] = 0 := rfl

theorem gc_line : ∀ (L : LLn) (x : Nucleotide), Vert x →
    (lw P4 x L).length ≤ 3 * gc (lw P4 x L) ∧ 2 * gc (lw P4 x L) ≤ (lw P4 x L).length := by
  intro L
  induction L with
  | nil => intro x _; simp [lw, fr, FT.word, gc]
  | dot R ih =>
    intro x hx
    have := ih x hx
    have g1 : gcb x = true := by rcases hx with rfl | rfl <;> rfl
    have g2 : gcb x.comp = true := by rcases hx with rfl | rfl <;> rfl
    have hr : R.rc P4 ≤ 1 := by cases R <;> simp [LLn.rc, P4]
    rw [lw_dot]
    simp only [gc_cons, gc_append, gc_as, gc_nil, g1, g2, ite_true, List.length_cons,
      List.length_append, List.length_replicate, List.length_nil]
    have hl : P4.l = 3 := rfl
    omega
  | br o s u d R ih1 ih2 ih3 =>
    intro x hx
    have h1 := ih1 _ (hx.dir s)
    have h2 := ih2 _ (hx.dir s).comp
    have h3 := ih3 x hx
    have g1 : gcb x = true := by rcases hx with rfl | rfl <;> rfl
    have g2 : gcb x.comp = true := by rcases hx with rfl | rfl <;> rfl
    have g3 : gcb (bl o) = false ∧ gcb (bl o).comp = false := by cases o <;> exact ⟨rfl, rfl⟩
    have hw0 : ∀ z, hw P4 z = [] := by intro z; simp [hw, P4]
    rw [lw_br]
    simp only [hw0, List.nil_append, List.append_nil, gc_cons, gc_append, gc_nil, g1, g2, g3.1, g3.2,
      ite_true, Bool.false_eq_true, ite_false, List.length_cons, List.length_append,
      List.length_nil]
    omega

theorem gc_pad (p : ℕ) : gc (padF p .nil).word = 4 * p ∧ (padF p .nil).word.length = 6 * p := by
  induction p with
  | zero => exact ⟨rfl, rfl⟩
  | succ p ih =>
    simp only [padF, FT.word, gc_cons, gc_append, gc_nil, List.length_cons, List.length_append,
      List.length_nil, Nucleotide.comp, gcb, ite_true, Bool.false_eq_true, ite_false]
    omega

/-- Number of padding periods for a target of length `n`. -/
def padNum (n : ℕ) : ℕ := n / 24 + 2

/-- The words of the reduction are balanced. -/
theorem balanced_final {L : LLn} {R : LLn} (hL : L = .dot R) (hA : Alt L.erase) :
    Balanced (final P4 (padNum (whole P4 .C L).word.length) L).word := by
  have hC : Vert Nucleotide.C := Or.inl rfl
  have e0 : (whole P4 .C L).word = [.A, .A, .A] ++ lw P4 .C L := by
    simp [whole, lw, P4, List.replicate]
  set n := (whole P4 .C L).word.length with hn
  have hlen : n = 3 + (lw P4 .C L).length := by rw [hn, e0]; simp; omega
  have hp : (final P4 (padNum n) L).word = (padF (padNum n) .nil).word ++ ([.A, .A, .A] ++ lw P4 .C L) := by
    rw [final, padF_word, e0]
  obtain ⟨g1, g2⟩ := gc_line L .C hC
  obtain ⟨g3, g4⟩ := gc_pad (padNum n)
  have g5 : gc [Nucleotide.A, .A, .A] = 0 := rfl
  have g6 : 5 ≤ (lw P4 .C L).length := by
    subst hL; rw [lw_dot]; simp [P4]; omega
  rw [hp]
  refine ⟨?_, ?_, ?_⟩
  · simp only [gc_append, List.length_append, g3, g4, g5, List.length_cons, List.length_nil]
    unfold padNum at *; omega
  · simp only [gc_append, List.length_append, g3, g4, g5, List.length_cons, List.length_nil]
    unfold padNum at *; omega
  · have s1 := scan_pad (padNum n) 0 (by unfold padNum; omega)
    have s2 := (scan_line L hA .C hC).2 R hL (false, 3) (Or.inl rfl)
    exact (s1.append ((Sc.aaa 2).append s2)).run

/-! ### Size -/

theorem len_mkLn {P : Par} {g : ℕ → Option (Ln × Ln)} {C : ℕ} (h0 : P.l + P.r + 2 ≤ C)
    (h1 : ∀ t u d, g t = some (u, d) → 4 * (hs P).length + 4 + (sl P u).length + (sl P d).length ≤ C) :
    ∀ k t, (sl P (mkLn g t k)).length ≤ k * C := by
  intro k
  induction k with
  | zero => intro t; simp [mkLn, sl]
  | succ k ih =>
    intro t
    have := ih (t + 1)
    rw [Nat.add_mul, Nat.one_mul]
    simp only [mkLn]
    rcases hg : g t with _ | ⟨u, d⟩
    · have hr : rcL P (mkLn g (t + 1) k) ≤ P.r := by
        cases mkLn g (t + 1) k <;> simp [rcL]
      simp only [sl, List.length_cons, List.length_append, List.length_replicate, List.length_nil]
      omega
    · have := h1 t u d hg
      simp only [sl, List.length_cons, List.length_append, List.length_nil]
      omega

/-- Size constant of the parameters. -/
def Par.cst (P : Par) : ℕ := 6 * P.l + P.r + 16

theorem hs_len (P : Par) : (hs P).length ≤ P.l + 2 := by unfold hs; split <;> simp

theorem len_spine (P : Par) (φ : NAE3) : (sl P φ.spine).length ≤ 3 * P.cst * φ.len ^ 2 := by
  have hh := hs_len P
  have h1 : ∀ e b, (sl P (φ.side e b)).length ≤ φ.len * P.cst := by
    intro e b
    refine len_mkLn (by unfold Par.cst; omega) ?_ _ _
    intro t u d h
    split at h
    · simp at h
    · injection h with h
      injection h with e1 e2
      subst e1; subst e2
      simp [unitLn, sl, rcL, Par.cst]; omega
  have hl : 1 ≤ φ.len := by unfold NAE3.len; omega
  have h2 : (sl P φ.spine).length ≤ φ.len * (P.cst + 2 * (φ.len * P.cst)) := by
    refine len_mkLn (by unfold Par.cst; omega) ?_ _ _
    intro t u d h
    rcases hm : φ.mainAt t with _ | e
    · simp [hm] at h
    · simp only [hm, Option.map_some, Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl⟩ := h
      have a := h1 e false
      have b := h1 e true
      have : 4 * (hs P).length + 4 ≤ P.cst := by unfold Par.cst; omega
      omega
  refine h2.trans ?_
  have : φ.len * P.cst ≤ φ.len * P.cst * φ.len := Nat.le_mul_of_pos_right _ hl
  nlinarith

/-- Number of variables plus number of clauses. -/
def NAE3.size (φ : NAE3) : ℕ := φ.n + φ.cls.length

/-- The target has quadratic size. -/
theorem len_reduce (P : Par) (φ : NAE3) :
    (reduce P 0 φ).length ≤ 576 * P.cst * (φ.size + 1) ^ 2 := by
  have h := len_spine P φ
  have h1 : φ.len ≤ 12 * (φ.size + 1) := by
    unfold NAE3.len NAE3.B NAE3.size; omega
  have h2 : φ.len ^ 2 ≤ 144 * (φ.size + 1) ^ 2 := by
    have := Nat.pow_le_pow_left h1 2
    rwa [Nat.mul_pow] at this
  have h3 : P.l ≤ P.cst * (φ.size + 1) ^ 2 := by
    have : 1 ≤ (φ.size + 1) ^ 2 := Nat.one_le_pow _ _ (by omega)
    have : P.l ≤ P.cst := by unfold Par.cst; omega
    nlinarith
  simp only [reduce, padS, List.nil_append, List.length_append, List.length_replicate]
  have h4 : 3 * P.cst * φ.len ^ 2 ≤ 3 * P.cst * (144 * (φ.size + 1) ^ 2) := Nat.mul_le_mul_left _ h2
  nlinarith

theorem len_padS (p : ℕ) : (padS p).length = 6 * p := by
  induction p with
  | zero => rfl
  | succ p ih => simp [padS, ih]; omega

end RNAComplexity
