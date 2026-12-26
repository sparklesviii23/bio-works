import Complexity.Trace

/-!
# Completeness of labelled spines

A labelled spine that satisfies `SpineOK` has only one saturated fold.  The
optional stack `padF p` in front of the target adjusts the GC content in the
balanced model.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

attribute [-simp] RNA.Nucleotide.comp

/-! ### Negative letters have even levels -/

/-- Negative letters of any trace of `F` have even levels. -/
def NE (h : ℤ) (F : FT) : Prop :=
  ∀ s : List Br, s.length = F.word.length → ∀ j, (j, false) ∈ tr h F.word s → Even j

theorem NE.nil (h : ℤ) : NE h .nil := by intro s _ j hj; simp [FT.word] at hj

theorem NE.dots {h : ℤ} {k : ℕ} {r : FT} (hr : NE h r) : NE h (.dots k r) := by
  intro s hs j hj
  obtain ⟨a, sr, e1, e2, _, _⟩ := tr_dots_then h k r s hs
  rw [e1, List.mem_append] at hj
  rcases hj with hj | hj
  · simp at hj
  · exact hr sr e2 j hj

theorem NE.vert {h : ℤ} {x : Nucleotide} (hx : Vert x) {c r : FT} (hc : NE (h + lvl x) c)
    (hr : NE h r) : NE h (.node x c r) := by
  intro s hs j hj
  obtain ⟨y, sc, z, sr, rfl, h1, h2⟩ := split_node hs
  rw [tr_vert hx h h1, List.mem_append] at hj
  rcases hj with hj | hj
  · exact hc sc h1 j hj
  · exact hr sr h2 j hj

theorem NE.bl {h : ℤ} {o : Bool} (hh : Even h) {c r : FT} (hc : NE h c) (hr : NE h r) :
    NE h (.node (bl o) c r) := by
  intro s hs j hj
  obtain ⟨y, sc, z, sr, rfl, h1, h2⟩ := split_node hs
  rw [tr_bl o h h1] at hj
  have ho : ∀ q, (j, false) ∉ opt h q := by intro q; unfold opt; split <;> simp
  simp only [List.mem_append] at hj
  rcases hj with ((hj | hj) | hj) | hj
  · split at hj
    · simp only [List.mem_singleton, Prod.mk.injEq, and_true] at hj; exact hj ▸ hh
    · exact absurd hj (ho _)
  · exact hc sc h1 j hj
  · split at hj
    · exact absurd hj (ho _)
    · simp only [List.mem_singleton, Prod.mk.injEq, and_true] at hj; exact hj ▸ hh
  · exact hr sr h2 j hj

theorem NE.hp {P : Par} {h : ℤ} {x : Nucleotide} (hx : Vert x) {r : FT} (hr : NE h r) :
    NE h (hp P x r) := by
  unfold RNAComplexity.hp
  split
  · exact .vert hx (NE.nil _).dots hr
  · exact hr

/-- All bridges, also those on side lines, are at even levels. -/
def BrEven : LLn → Nucleotide → ℤ → Prop
  | .nil, _, _ => True
  | .dot R, x, h => BrEven R x (h + lvl x)
  | .br _ s u d R, x, h => Even (h + lvl x) ∧ BrEven u (dir x s) (h + lvl x) ∧
      BrEven d (dir x s).comp (h + lvl x) ∧ BrEven R x (h + lvl x)

theorem ne_fr {P : Par} : ∀ (L : LLn) (x : Nucleotide) (h : ℤ), Vert x → BrEven L x h →
    ∀ k, NE h k → NE h (fr P x L k) := by
  intro L
  induction L with
  | nil => intro x h _ _ k hk; exact hk
  | dot R ih =>
    intro x h hx hb k hk
    exact .vert hx (.dots (ih x _ hx hb _ (NE.nil _).dots)) hk
  | br o s u d R ih1 ih2 ih3 =>
    intro x h hx hb k hk
    obtain ⟨b1, b2, b3, b4⟩ := hb
    have hy := hx.dir s
    exact .vert hx (.hp hx.comp (.bl b1 (.hp hy (ih1 _ _ hy b2 _ (ih2 _ _ hy.comp b3 _
      (.hp hy.comp (.nil _))))) (.hp hx (ih3 _ _ hx b4 _ (.nil _))))) hk

theorem LineOK.even {x : Nucleotide} : ∀ {L : LLn} {h : ℤ}, LineOK x h L → BrEven L x h := by
  intro L
  induction L with
  | nil => intro h _; trivial
  | dot R ih => intro h hL; exact ih hL
  | br o s u d R _ _ ih =>
    rintro h ⟨h1, rfl, rfl, h4⟩
    exact ⟨h1, trivial, trivial, ih h4⟩

theorem SpineOK.even {σ : ℤ → Bool} {main V : ℤ → Prop} {x : Nucleotide} :
    ∀ {L : LLn} {h : ℤ}, SpineOK σ main V x h L → BrEven L x h := by
  intro L
  induction L with
  | nil => intro h _; trivial
  | dot R ih => intro h hL; exact ih hL.2
  | br o s u d R _ _ ih =>
    rintro h ⟨h1, _, _, h2, h3, _, h4⟩
    exact ⟨h1, h2.even, h3.even, ih h4⟩

/-! ### Padding -/

/-- A stack of `p` periods `G G A`, followed by `k`. -/
def padF : ℕ → FT → FT
  | 0, k => k
  | p + 1, k => .node .G (.node .G (.node .A (padF p .nil) .nil) .nil) k

theorem good_pad {b : Bool} (p : ℕ) {k : FT} {av : List Nucleotide} (hav : p ≠ 0 → Nucleotide.G ∉ av)
    (h0 : p = 0 → Good b av k) (h1 : p ≠ 0 → Good b (.G :: av) k) : Good b av (padF p k) := by
  induction p generalizing k av with
  | zero => exact h0 rfl
  | succ p ih =>
    refine .node (hav (by simp)) (.node (by decide) (.node (by decide) (ih ?_ ?_ ?_) (.nil _))
      (.nil _)) (h1 (by simp))
    · intro _; decide
    · intro _; exact .nil _
    · intro _; exact .nil _

theorem ne_pad (p : ℕ) {h : ℤ} (hh : Even h) {k : FT} (hk : NE h k) : NE h (padF p k) := by
  induction p generalizing h k with
  | zero => exact hk
  | succ p ih =>
    have hG : Vert Nucleotide.G := Or.inr rfl
    have he : Even (h + lvl .G + lvl .G) := by
      have : h + lvl .G + lvl .G = h - 2 := by simp [lvl, net]; ring
      rw [this]; exact hh.sub even_two
    exact .vert hG (.vert hG (NE.bl (o := false) he (ih he (.nil _)) (.nil _)) (.nil _)) hk

theorem pad_trace (σ : ℤ → Bool) (p : ℕ) : ∀ (h : ℤ) (k : FT) (s : List Br),
    s.length = (padF p k).word.length → NA (padF p k).word s →
    ∃ ps sk, tr h (padF p k).word s = render σ ps ++ tr h k.word sk ∧ sk.length = k.word.length ∧
      NA k.word sk ∧ (∀ q ∈ ps, ∃ a : Lt, q = .loose a ∧ a.1 < h) ∧
      ((∀ j, Piece.loose (j, false) ∈ ps → Piece.loose (j, true) ∈ ps) → pat sk = pat k.str →
        pat s = pat (padF p k).str) := by
  induction p with
  | zero => intro h k s hl hn; exact ⟨[], s, rfl, hl, hn, by simp, fun _ h => h⟩
  | succ p ih =>
    intro h k s hl hn
    have hG : Vert Nucleotide.G := Or.inr rfl
    simp only [padF] at hl hn ⊢
    obtain ⟨y0, s0, z0, sk, rfl, a1, a2⟩ := split_node hl
    obtain ⟨m1, m2, m3, m4⟩ := NA_node a1 hn
    obtain ⟨y1, s1, z1, t1, rfl, b1, b2⟩ := split_node a1
    obtain ⟨n1, n2, n3, _⟩ := NA_node b1 m3
    obtain ⟨y2, s2, z2, t2, rfl, c1, c2⟩ := split_node b1
    obtain ⟨_, l2, l3, _⟩ := NA_node c1 n3
    obtain rfl : t1 = [] := List.length_eq_zero_iff.1 (by simpa [FT.word] using b2)
    obtain rfl : t2 = [] := List.length_eq_zero_iff.1 (by simpa [FT.word] using c2)
    rw [tr_vert hG h a1, tr_vert hG _ b1]
    have e := tr_bl (c := padF p .nil) (r := .nil) (y := y2) (z := z2) (sr := []) false
      (h + lvl .G + lvl .G) c1
    simp only [bl, Bool.false_eq_true, ite_false, FT.word, tr_nil, List.append_nil] at e
    have hlev : h + lvl .G + lvl .G = h - 2 := by simp [lvl, net]; ring
    rw [hlev] at e ⊢
    obtain ⟨ps, s3, f1, f2, _, f4, f5⟩ := ih (h - 2) .nil s2 c1 l3
    obtain rfl : s3 = [] := List.length_eq_zero_iff.1 (by simpa [FT.word] using f2)
    simp only [FT.word, tr_nil, List.append_nil] at f1
    let A : List Piece := if y2 = .dot then [] else [.loose (h - 2, true)]
    have hA : render σ A = opt (h - 2) y2 := by
      by_cases hy : y2 = .dot <;> simp [A, opt, hy, render]
    refine ⟨A ++ (ps ++ [.loose (h - 2, false)]), sk, ?_, a2, m4, ?_, ?_⟩
    · simp only [FT.word, tr_nil, List.append_nil]
      rw [e, f1, render_append, render_append, hA]
      simp [render]
    · intro q hq
      simp only [List.mem_append, List.mem_singleton] at hq
      rcases hq with hq | hq | rfl
      · by_cases hy : y2 = .dot
        · simp [A, hy] at hq
        · simp only [A, hy, ite_false, List.mem_singleton] at hq
          exact ⟨_, hq, by simp⟩
      · obtain ⟨a, rfl, ha⟩ := f4 q hq
        exact ⟨a, rfl, by omega⟩
      · exact ⟨_, rfl, by simp⟩
    · intro hp hk
      have hy2 : y2 ≠ .dot := by
        intro hy
        have := hp (h - 2) (by simp)
        simp only [A, hy, ite_true, List.nil_append, List.mem_append, List.mem_singleton,
          Piece.loose.injEq, Prod.mk.injEq, Bool.true_eq_false, and_false, or_false] at this
        obtain ⟨a, ha, ha'⟩ := f4 _ this
        injection ha with ha
        subst ha
        simp at ha'
      have hin : pat s2 = pat (padF p .nil).str := by
        refine f5 ?_ rfl
        intro j hj
        obtain ⟨a, ha, ha'⟩ := f4 _ hj
        injection ha with ha
        subst ha
        have := hp j (by simp [hj])
        simp only [List.mem_append, List.mem_singleton, Piece.loose.injEq, Prod.mk.injEq,
          Bool.true_eq_false, and_false, or_false] at this
        rcases this with this | this
        · simp only [A, hy2, ite_false, List.mem_singleton, Piece.loose.injEq, Prod.mk.injEq,
            and_true] at this
          simp only at ha'
          omega
        · exact this
      exact pat_node (m1 (by decide)) (m2 (by decide)) (pat_node (n1 (by decide)) (n2 (by decide))
        (pat_node hy2 (l2 (by decide)) hin rfl) rfl) hk

/-- The complete target of the reduction: padding, a cluster, and the spine. -/
def final (P : Par) (p : ℕ) (L : LLn) : FT := padF p (whole P .C L)

theorem good_final (P : Par) (p : ℕ) (L : LLn) (hA : Alt L.erase) :
    Good P.fill [] (final P p L) := by
  have hC : Vert Nucleotide.C := Or.inl rfl
  have h : ∀ av : List Nucleotide, Nucleotide.C ∉ av → Good P.fill av (whole P .C L) := by
    intro av hav
    exact Good.dots ((good_fr_aux P L hA).1 .C hC av .nil (fun _ => hav) (fun _ => .nil _)
      (fun _ => .nil _)) _
  exact good_pad p (by simp) (fun _ => h _ (by simp)) (fun _ => h _ (by decide))

/-- **Completeness.**  The labelled target is the only saturated fold of its word. -/
theorem final_unique {θ : ℕ} {P : Par} (hθ : P.fill = true → 1 ≤ θ) {σ : ℤ → Bool}
    {main V : ℤ → Prop} (hmain : ∀ j, main j → 0 < j) (p : ℕ) {L : LLn} (hA : Alt L.erase)
    (hL : SpineOK σ main V .C 0 L) :
    ∀ s, Full θ (final P p L).word s → s = (final P p L).str := by
  intro s hs
  have hC : Vert Nucleotide.C := Or.inl rfl
  refine unique_of_good hθ (good_final P p L hA) s hs ?_
  have hbal := hs.bal 0
  have hlen : s.length = (final P p L).word.length := hs.length_eq.symm
  have hodd : OddFree (tr 0 (final P p L).word s) := by
    intro j hj hm
    have h1 := hbal.mem_not hm
    have h2 : NE 0 (final P p L) :=
      ne_pad p (by simp) (NE.dots (ne_fr L .C 0 hC hL.even _ (NE.nil _)))
    have := h2 s hlen j h1
    exact (Int.not_even_iff_odd.2 hj) this
  obtain ⟨pp, s1, a1, a2, a3, a4, a5⟩ := pad_trace σ p 0 (whole P .C L) s hlen hs.na
  unfold final at *
  rw [a1] at hodd hbal
  obtain ⟨a, s2, b1, b2, b3, b4⟩ := tr_dots_then 0 P.l (fr P .C L .nil) s1 a2
  have hodd1 := hodd.right
  unfold whole at hodd1 hbal a3 a1 a2 a5 ⊢
  rw [b1] at hodd1 hbal
  obtain ⟨ps, s3, c1, c2, _, _, c5, c6, c7, c8, c9, c10⟩ :=
    spine_trace hC L 0 hL .nil s2 b2 (b3 a3) hodd1.right
  obtain rfl : s3 = [] := List.length_eq_zero_iff.1 (by simpa [FT.word] using c2)
  simp only [FT.word, tr_nil, List.append_nil] at c1
  -- all pieces
  let A : List Piece := List.replicate a (.loose (0, true))
  have hkp : keys pp = [] := by
    clear a1 a5 hbal hodd
    induction pp with
    | nil => rfl
    | cons q pp ih =>
      obtain ⟨b, rfl, _⟩ := a4 q (by simp)
      simpa [keys] using ih fun q hq => a4 q (by simp [hq])
  have hb : Bal (render σ (pp ++ (A ++ ps))) := by
    refine hbal.of_mk_eq ?_
    rw [render_append, render_append, render_loose]
    exact mk_append rfl (mk_append rfl c1)
  have hok : OK σ main V (pp ++ (A ++ ps)) := by
    constructor
    · intro q hq
      simp only [List.mem_append] at hq
      rcases hq with hq | hq | hq
      · obtain ⟨b, rfl, hb⟩ := a4 q hq
        exact fun hm => by have := hmain _ hm; omega
      · obtain rfl := List.eq_of_mem_replicate hq
        exact fun hm => by have := hmain _ hm; simp at this
      · exact c5 q hq
    · simpa [keys_append, hkp, A, keys_loose] using c6
  have hitem : ∀ k f I, Piece.item k f I ∈ pp ++ (A ++ ps) → f = true ∧ I = [] := by
    intro k f I hk
    obtain ⟨h1, h2⟩ := core _ _ le_rfl hok hb k f I hk
    refine ⟨h1, h2.eq_nil ?_⟩
    simp only [List.mem_append] at hk
    rcases hk with hk | hk | hk
    · obtain ⟨b, hb, _⟩ := a4 _ hk
      simp at hb
    · simp [A] at hk
    · exact c8 k f I hk
  -- letters of the rendered list
  have hmem : ∀ (qs : List Piece), (∀ k f I, Piece.item k f I ∈ qs → f = true ∧ I = []) →
      ∀ b : Lt, b ∈ render σ qs → Piece.loose b ∈ qs ∨ b.1 ∈ keys qs := by
    intro qs
    induction qs with
    | nil => intro _ b hb; simp [render] at hb
    | cons q qs ih =>
      intro hq b hb
      have ih' := ih (fun k f I h => hq k f I (by simp [h])) b
      cases q with
      | loose c =>
        simp only [render, List.mem_cons] at hb
        rcases hb with rfl | hb
        · exact Or.inl (by simp)
        · rcases ih' hb with h | h
          · exact Or.inl (by simp [h])
          · exact Or.inr (by simpa [keys] using h)
      | item k f I =>
        obtain ⟨rfl, rfl⟩ := hq k f I (by simp)
        simp only [render, List.append_nil, List.mem_append] at hb
        rcases hb with (hb | hb) | hb
        · right
          unfold pre at hb
          split at hb <;> simp at hb <;> simp [hb, keys]
        · right
          unfold post at hb
          split at hb <;> simp at hb <;> simp [hb, keys]
        · rcases ih' hb with h | h
          · exact Or.inl (by simp [h])
          · exact Or.inr (by simp [keys, h])
  have hrend : ∀ (qs : List Piece) (b : Lt), Piece.loose b ∈ qs → b ∈ render σ qs := by
    intro qs b
    induction qs with
    | nil => simp
    | cons q qs ih =>
      intro hq
      rcases List.mem_cons.1 hq with rfl | hq'
      · simp [render]
      · have := ih hq'
        cases q <;> simp [render, this]
  have hkeys : ∀ j ∈ keys (pp ++ (A ++ ps)), main j := by
    intro j hj
    simp only [keys_append, hkp, A, keys_loose, List.nil_append] at hj
    clear c6 c7 c8 c9 c10 hb hok hitem c1
    induction ps with
    | nil => simp [keys] at hj
    | cons q ps ih =>
      cases q with
      | loose b => exact ih (fun p hp => c5 p (by simp [hp])) (by simpa [keys] using hj)
      | item k f I =>
        rcases List.mem_cons.1 (show j ∈ k :: keys ps from hj) with rfl | hj
        · exact (c5 (.item j f I) (by simp)).1
        · exact ih (fun p hp => c5 p (by simp [hp])) hj
  -- loose letters of the spine are absent
  have hloose : ∀ b : Lt, 0 ≤ b.1 → b.2 = true → ¬ main b.1 → Piece.loose b ∉ pp ++ (A ++ ps) := by
    rintro ⟨j, b⟩ hj rfl hm hin
    have h1 := hb.mem_not (hrend _ _ hin)
    rcases hmem _ hitem _ h1 with h2 | h2
    · simp only [List.mem_append] at h2
      rcases h2 with h2 | h2 | h2
      · obtain ⟨c, hc, hc'⟩ := a4 _ h2
        injection hc with hc
        subst hc
        simp at hc' hj
        omega
      · simp [A] at h2
      · have := (c9 _ h2).1
        simp at this
    · exact hm (hkeys _ h2)
  have ha : a = 0 := by
    by_contra ha
    exact hloose (0, true) le_rfl rfl (fun hm => by have := hmain _ hm; simp at this)
      (by simp [A, ha])
  have htriv : Trivial ps := by
    refine ⟨fun k f I h => hitem k f I (by simp [h]), fun b hb' => ?_⟩
    have h1 := c9 b hb'
    refine hloose b ?_ h1.1 (c5 _ hb') (by simp [hb'])
    have := h1.2
    simp [lvl, net] at this
    omega
  refine a5 ?_ (b4 ha (c10 htriv rfl))
  intro j hj
  have h1 := hb.mem_not (hrend (pp ++ (A ++ ps)) (j, false) (by simp [hj]))
  obtain ⟨c, hc, hc'⟩ := a4 _ hj
  injection hc with hc
  subst hc
  simp only at hc'
  rcases hmem _ hitem _ h1 with h2 | h2
  · simp only [Bool.not_false, List.mem_append] at h2
    rcases h2 with h2 | h2 | h2
    · exact h2
    · simp [A, ha] at h2
    · have := (c9 _ h2).2
      simp [lvl, net] at this
      omega
  · have := hmain _ (hkeys _ h2)
    simp at this
    omega

end RNAComplexity
