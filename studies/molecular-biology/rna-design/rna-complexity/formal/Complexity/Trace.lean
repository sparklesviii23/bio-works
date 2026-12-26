import Complexity.Lines

/-!
# Traces

The trace of a fold records the paired letters `A` and `U` together with their
level, the number of `C` minus the number of `G` to their left.  In a saturated
fold the trace is balanced.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

attribute [-simp] RNA.Nucleotide.comp

/-- Contribution of a letter `A`. -/
def opt (h : ℤ) (y : Br) : List Lt := if y = .dot then [] else [(h, true)]

def tr : ℤ → List Nucleotide → List Br → List Lt
  | h, .A :: w, y :: s => opt h y ++ tr h w s
  | h, .U :: w, _ :: s => (h, false) :: tr h w s
  | h, .C :: w, _ :: s => tr (h + 1) w s
  | h, .G :: w, _ :: s => tr (h - 1) w s
  | _, _, _ => []

@[simp] theorem tr_nil (h : ℤ) (s : List Br) : tr h [] s = [] := by cases s <;> rfl

theorem tr_append : ∀ (u : List Nucleotide) (s : List Br) (h : ℤ) (v : List Nucleotide)
    (t : List Br), u.length = s.length → tr h (u ++ v) (s ++ t) = tr h u s ++ tr (h + net u) v t
  | [], [], h, v, t, _ => by simp [net]
  | x :: u, y :: s, h, v, t, hl => by
    have ih := fun h' => tr_append u s h' v t (by simpa using hl)
    cases x
    · simp [tr, ih, net]
    · simp only [List.cons_append, tr, ih, net]; congr 2; ring
    · simp only [List.cons_append, tr, ih, net]; congr 2; ring
    · simp [tr, ih, net]
  | [], _ :: _, _, _, _, hl => by simp at hl
  | _ :: _, [], _, _, _, hl => by simp at hl

theorem Full.bal {θ : ℕ} {w : List Nucleotide} {s : List Br} (hf : Full θ w s) :
    ∀ h, Bal (tr h w s) := by
  induction hf with
  | nil => intro h; exact .nil
  | dot _ ih => intro h; simpa [tr, opt] using ih h
  | @pair x u v s t _ hu hv ih1 ih2 =>
    intro h
    have e : ∀ h', tr h' (u ++ x.comp :: v) (s ++ .cl :: t) =
        tr h' u s ++ tr h' (x.comp :: v) (.cl :: t) := by
      intro h'; rw [tr_append _ _ _ _ _ hu.length_eq, hu.net_eq, add_zero]
    cases x
    · simp only [tr, e, opt]
      simpa [Nucleotide.comp, tr] using Bal.pair h true (ih1 h) (ih2 h)
    · simp only [tr]
      rw [e]
      have : Bal (tr (h + 1) u s ++ tr h v t) := by
        rw [Bal.iff_mk, ← FreeGroup.mul_mk, (ih1 _).mk_eq_one, (ih2 _).mk_eq_one, mul_one]
      simpa [Nucleotide.comp, tr] using this
    · simp only [tr]
      rw [e]
      have : Bal (tr (h - 1) u s ++ tr h v t) := by
        rw [Bal.iff_mk, ← FreeGroup.mul_mk, (ih1 _).mk_eq_one, (ih2 _).mk_eq_one, mul_one]
      simpa [Nucleotide.comp, tr] using this
    · simp only [tr, e, opt]
      simpa [Nucleotide.comp, tr, opt] using Bal.pair h false (ih1 h) (ih2 h)

/-- Letters other than `A` are paired. -/
def NA : List Nucleotide → List Br → Prop
  | x :: w, y :: s => (x ≠ .A → y ≠ .dot) ∧ NA w s
  | _, _ => True

theorem NA_append : ∀ (u : List Nucleotide) (s : List Br) (v : List Nucleotide) (t : List Br),
    u.length = s.length → (NA (u ++ v) (s ++ t) ↔ NA u s ∧ NA v t)
  | [], [], v, t, _ => by simp [NA]
  | x :: u, y :: s, v, t, hl => by
    have ih := NA_append u s v t (by simpa using hl)
    simp [NA, ih, and_assoc]
  | [], _ :: _, _, _, hl => by simp at hl
  | _ :: _, [], _, _, hl => by simp at hl

theorem Full.na {θ : ℕ} {w : List Nucleotide} {s : List Br} (hf : Full θ w s) : NA w s := by
  induction hf with
  | nil => trivial
  | dot _ ih => exact ⟨by simp, ih⟩
  | @pair x u v s t _ hu hv ih1 ih2 =>
    refine ⟨by simp, ?_⟩
    rw [NA_append _ _ _ _ hu.length_eq]
    exact ⟨ih1, by simp, ih2⟩

/-- Level change of a letter. -/
def lvl (x : Nucleotide) : ℤ := net [x]

theorem FT.net_eq (F : FT) : net F.word = 0 := by
  induction F with
  | nil => rfl
  | dot r ih => simpa [FT.word, net] using ih
  | node x c r ih1 ih2 => cases x <;> simp [FT.word, net, Nucleotide.comp, ih1, ih2]

theorem split_node {x : Nucleotide} {c r : FT} {s : List Br}
    (h : s.length = (FT.node x c r).word.length) :
    ∃ y sc z sr, s = y :: (sc ++ z :: sr) ∧ sc.length = c.word.length ∧
      sr.length = r.word.length := by
  simp only [FT.word, List.length_cons, List.length_append] at h
  rcases s with _ | ⟨y, s⟩
  · simp at h
  simp only [List.length_cons] at h
  refine ⟨y, s.take c.word.length, ?_⟩
  rcases hd : s.drop c.word.length with _ | ⟨z, sr⟩
  · have := congrArg List.length hd
    simp at this
    omega
  · refine ⟨z, sr, ?_, by simp; omega, ?_⟩
    · rw [← hd, List.take_append_drop]
    · have := congrArg List.length hd
      simp at this
      omega

theorem split_len {a b : ℕ} {s : List Br} (h : s.length = a + b) :
    ∃ s₁ s₂, s = s₁ ++ s₂ ∧ s₁.length = a ∧ s₂.length = b :=
  ⟨s.take a, s.drop a, (List.take_append_drop a s).symm, by simp; omega, by simp; omega⟩

section nodes

variable {c r : FT} {y z : Br} {sc sr : List Br}

theorem tr_vert {x : Nucleotide} (hx : Vert x) (h : ℤ) (hc : sc.length = c.word.length) :
    tr h (FT.node x c r).word (y :: (sc ++ z :: sr)) =
      tr (h + lvl x) c.word sc ++ tr h r.word sr := by
  have e : ∀ h' v t, tr h' (c.word ++ v) (sc ++ t) = tr h' c.word sc ++ tr h' v t := by
    intro h' v t; rw [tr_append _ _ _ _ _ hc.symm, c.net_eq, add_zero]
  rcases hx with rfl | rfl
  · simp only [FT.word, tr, e, Nucleotide.comp, lvl, net]; congr 2; ring
  · simp only [FT.word, tr, e, Nucleotide.comp, lvl, net]; congr 2; ring

theorem tr_bl (o : Bool) (h : ℤ) (hc : sc.length = c.word.length) :
    tr h (FT.node (bl o) c r).word (y :: (sc ++ z :: sr)) =
      (if o then [(h, false)] else opt h y) ++ tr h c.word sc ++
        (if o then opt h z else [(h, false)]) ++ tr h r.word sr := by
  have e : ∀ h' v t, tr h' (c.word ++ v) (sc ++ t) = tr h' c.word sc ++ tr h' v t := by
    intro h' v t; rw [tr_append _ _ _ _ _ hc.symm, c.net_eq, add_zero]
  cases o <;> simp [FT.word, bl, tr, e, Nucleotide.comp]

theorem NA_node {x : Nucleotide} (hc : sc.length = c.word.length)
    (h : NA (FT.node x c r).word (y :: (sc ++ z :: sr))) :
    (x ≠ .A → y ≠ .dot) ∧ (x.comp ≠ .A → z ≠ .dot) ∧ NA c.word sc ∧ NA r.word sr := by
  obtain ⟨h1, h2⟩ := h
  rw [NA_append _ _ _ _ hc.symm] at h2
  exact ⟨h1, h2.2.1, h2.1, h2.2.2⟩

theorem pat_node {x : Nucleotide} (hy : y ≠ .dot) (hz : z ≠ .dot) (h1 : pat sc = pat c.str)
    (h2 : pat sr = pat r.str) : pat (y :: (sc ++ z :: sr)) = pat (FT.node x c r).str := by
  simp [FT.str, hy, hz, h1, h2]

end nodes

@[simp] theorem pat_replicate (k : ℕ) :
    pat (List.replicate k .dot) = List.replicate k true := by simp [pat]

/-- The trace of a cluster. -/
theorem tr_dots (h : ℤ) : ∀ (k : ℕ) (s : List Br), s.length = k →
    ∃ a, tr h (List.replicate k .A) s = List.replicate a (h, true) ∧
      (a = 0 → pat s = List.replicate k true)
  | 0, [], _ => ⟨0, by simp, by simp⟩
  | k + 1, y :: s, hl => by
    obtain ⟨a, h1, h2⟩ := tr_dots h k s (by simpa using hl)
    by_cases hy : y = .dot
    · exact ⟨a, by simp [List.replicate_succ, tr, opt, hy, h1],
        fun ha => by simp [List.replicate_succ, hy, h2 ha]⟩
    · exact ⟨a + 1, by simp [List.replicate_succ, tr, opt, hy, h1], by simp⟩
  | 0, _ :: _, hl => by simp at hl
  | _ + 1, [], hl => by simp at hl

/-- The trace of a cluster followed by a forest. -/
theorem tr_dots_then (h : ℤ) (k : ℕ) (r : FT) (s : List Br) (hl : s.length = (FT.dots k r).word.length) :
    ∃ a sr, tr h (FT.dots k r).word s = List.replicate a (h, true) ++ tr h r.word sr ∧
      sr.length = r.word.length ∧ (NA (FT.dots k r).word s → NA r.word sr) ∧
      (a = 0 → pat sr = pat r.str → pat s = pat (FT.dots k r).str) := by
  simp only [FT.word_dots, List.length_append, List.length_replicate] at hl ⊢
  obtain ⟨s₁, s₂, rfl, h1, h2⟩ := split_len hl
  obtain ⟨a, h3, h4⟩ := tr_dots h k s₁ h1
  refine ⟨a, s₂, ?_, h2, ?_, ?_⟩
  · rw [tr_append _ _ _ _ _ (by simp [h1]), h3]
    have : net (List.replicate k Nucleotide.A) = 0 := by
      have := (FT.dots k .nil).net_eq
      simpa [FT.word] using this
    rw [this, add_zero]
  · intro hn
    rw [NA_append _ _ _ _ (by simp [h1])] at hn
    exact hn.2
  · intro ha hp
    simp [h4 ha, hp]

/-- No letter `A` at an odd level is paired. -/
def OddFree (l : List Lt) : Prop := ∀ j : ℤ, Odd j → (j, true) ∉ l

theorem OddFree.left {a b : List Lt} (h : OddFree (a ++ b)) : OddFree a :=
  fun j hj hm => h j hj (by simp [hm])

theorem OddFree.right {a b : List Lt} (h : OddFree (a ++ b)) : OddFree b :=
  fun j hj hm => h j hj (by simp [hm])

theorem OddFree.zero {a : ℕ} {j : ℤ} (h : OddFree (List.replicate a (j, true))) (hj : Odd j) :
    a = 0 := by
  rcases a with _ | a
  · rfl
  · exact absurd (by simp) (h j hj)

theorem odd_lvl {h : ℤ} {x : Nucleotide} (hh : Even h) (hx : Vert x) : Odd (h + lvl x) := by
  rcases hx with rfl | rfl
  · exact hh.add_one
  · simp only [lvl, net]
    have := hh.add_odd (odd_neg_one)
    simpa using this

/-- A hairpin at an even level is unpaired inside. -/
theorem tr_leaf {h : ℤ} {x : Nucleotide} {k : ℕ} {r : FT} {s : List Br} (hx : Vert x) (hh : Even h)
    (hl : s.length = (FT.node x (.dots k .nil) r).word.length)
    (hn : NA (FT.node x (.dots k .nil) r).word s)
    (ho : OddFree (tr h (FT.node x (.dots k .nil) r).word s)) :
    ∃ sr, sr.length = r.word.length ∧ tr h (FT.node x (.dots k .nil) r).word s = tr h r.word sr ∧
      NA r.word sr ∧ (pat sr = pat r.str → pat s = pat (FT.node x (.dots k .nil) r).str) := by
  obtain ⟨y, sc, z, sr, rfl, h1, h2⟩ := split_node hl
  rw [tr_vert hx h h1] at ho ⊢
  obtain ⟨n1, n2, _, n4⟩ := NA_node h1 hn
  obtain ⟨a, s', e1, e2, _, e4⟩ := tr_dots_then (h + lvl x) k .nil sc h1
  have e5 : tr (h + lvl x) FT.nil.word s' = [] := tr_nil _ _
  rw [e1, e5, List.append_nil] at ho ⊢
  have ha : a = 0 := ho.left.zero (odd_lvl hh hx)
  refine ⟨sr, h2, by simp [ha], n4, fun hp => pat_node ?_ ?_ (e4 ha ?_) hp⟩
  · exact n1 (by rcases hx with rfl | rfl <;> decide)
  · exact n2 (by rcases hx with rfl | rfl <;> decide)
  · obtain rfl : s' = [] := List.length_eq_zero_iff.1 (by simpa [FT.word] using e2)
    rfl

theorem tr_hp {P : Par} {h : ℤ} {x : Nucleotide} {r : FT} {s : List Br} (hx : Vert x) (hh : Even h)
    (hl : s.length = (hp P x r).word.length) (hn : NA (hp P x r).word s)
    (ho : OddFree (tr h (hp P x r).word s)) :
    ∃ sr, sr.length = r.word.length ∧ tr h (hp P x r).word s = tr h r.word sr ∧
      NA r.word sr ∧ (pat sr = pat r.str → pat s = pat (hp P x r).str) := by
  unfold hp at *
  split at hl <;> simp_all only [ite_true, ite_false, Bool.false_eq_true]
  · exact tr_leaf hx hh hl hn ho
  · exact ⟨s, hl, rfl, hn, id⟩

/-! ### Lines with dummy bridges -/

/-- Lines whose bridges are dummies at even levels. -/
def LineOK (x : Nucleotide) : ℤ → LLn → Prop
  | _, .nil => True
  | h, .dot R => LineOK x (h + lvl x) R
  | h, .br _ _ u d R => Even (h + lvl x) ∧ u = .dot .nil ∧ d = .dot .nil ∧ LineOK x (h + lvl x) R

/-- `(j, true)`: the line has a cluster at level `j`; `(j, false)`: it has a bridge there. -/
def MemL (x : Nucleotide) (a : Lt) : ℤ → LLn → Prop
  | _, .nil => False
  | h, .dot R => a = (h + lvl x, true) ∨ MemL x a (h + lvl x) R
  | h, .br _ _ _ _ R => a = (h + lvl x, false) ∨ MemL x a (h + lvl x) R

theorem MemL.side {x : Nucleotide} (hx : Vert x) {a : Lt} : ∀ {L : LLn} {h : ℤ},
    MemL x a h L → 1 ≤ lvl x * (a.1 - h) := by
  have hl : lvl x * lvl x = 1 := by rcases hx with rfl | rfl <;> simp [lvl, net]
  intro L
  induction L with
  | nil => intro h hm; exact hm.elim
  | dot R ih =>
    rintro h (rfl | hm)
    · ring_nf; nlinarith
    · have := ih hm; nlinarith
  | br o s u d R _ _ ih =>
    rintro h (rfl | hm)
    · ring_nf; nlinarith
    · have := ih hm; nlinarith

theorem MemL.sign {x : Nucleotide} (hx : Vert x) {j : ℤ} : ∀ {L : LLn} {h : ℤ},
    MemL x (j, true) h L → ¬ MemL x (j, false) h L := by
  have hl : lvl x * lvl x = 1 := by rcases hx with rfl | rfl <;> simp [lvl, net]
  intro L
  induction L with
  | nil => intro h hm; exact hm.elim
  | dot R ih =>
    rintro h (h1 | hm) (h2 | hm')
    · simp at h2
    · have := hm'.side hx
      simp only [Prod.mk.injEq, and_true] at h1
      subst h1; simp at this
    · simp at h2
    · exact ih hm hm'
  | br o s u d R _ _ ih =>
    rintro h (h1 | hm) (h2 | hm')
    · simp at h1
    · simp at h1
    · have := hm.side hx
      simp only [Prod.mk.injEq, and_true] at h2
      subst h2; simp at this
    · exact ih hm hm'

theorem mk_append {a b a' b' : List Lt} (h1 : FreeGroup.mk a = FreeGroup.mk a')
    (h2 : FreeGroup.mk b = FreeGroup.mk b') : FreeGroup.mk (a ++ b) = FreeGroup.mk (a' ++ b') := by
  rw [← FreeGroup.mul_mk, ← FreeGroup.mul_mk, h1, h2]

theorem mk_cancel (j : ℤ) (b : Bool) : FreeGroup.mk [(j, b), (j, !b)] = FreeGroup.mk [] := by
  apply FreeGroup.Red.exact.2
  exact ⟨[], Relation.ReflTransGen.single (FreeGroup.Red.Step.not (L₁ := []) (L₂ := [])), .refl⟩

/-- The trace of a line with dummy bridges, up to free reduction. -/
theorem line_trace {P : Par} {x : Nucleotide} (hx : Vert x) : ∀ (L : LLn) (h : ℤ), LineOK x h L →
    ∀ (k : FT) (s : List Br), s.length = (fr P x L k).word.length → NA (fr P x L k).word s →
    OddFree (tr h (fr P x L k).word s) →
    ∃ ev sk, FreeGroup.mk (tr h (fr P x L k).word s) = FreeGroup.mk (ev ++ tr h k.word sk) ∧
      sk.length = k.word.length ∧ NA k.word sk ∧ OddFree (tr h k.word sk) ∧
      (∀ a ∈ ev, Even a.1 ∧ MemL x a h L) ∧
      (ev = [] → pat sk = pat k.str → pat s = pat (fr P x L k).str) := by
  intro L
  induction L with
  | nil =>
    intro h _ k s hl hn ho
    exact ⟨[], s, rfl, hl, hn, ho, by simp, fun _ h => h⟩
  | dot R ih =>
    intro h hL k s hl hn ho
    obtain ⟨y, sc, z, sk, rfl, h1, h2⟩ := split_node (x := x) (c := inner P x R) (r := k) hl
    rw [fr_dot] at hn ho ⊢
    rw [tr_vert hx h h1] at ho ⊢
    obtain ⟨n1, n2, n3, n4⟩ := NA_node h1 hn
    obtain ⟨a, s1, e1, e2, e3, e4⟩ := tr_dots_then (h + lvl x) P.l _ sc h1
    have ho1 := ho.left
    unfold inner at ho1 n3
    rw [e1] at ho1
    obtain ⟨ev, s2, f1, f2, f3, f4, f5, f6⟩ := ih (h + lvl x) hL (.dots (R.rc P) .nil) s1 e2
      (e3 n3) ho1.right
    obtain ⟨b, s3, g1, g2, _, g4⟩ := tr_dots_then (h + lvl x) (R.rc P) .nil s2 f2
    have g5 : tr (h + lvl x) FT.nil.word s3 = [] := tr_nil _ _
    rw [g5, List.append_nil] at g1
    obtain rfl : s3 = [] := List.length_eq_zero_iff.1 (by simpa [FT.word] using g2)
    rw [g1] at f1 f4
    have hodd : ∀ c : ℕ, OddFree (List.replicate c (h + lvl x, true)) → c ≠ 0 → Even (h + lvl x) := by
      intro c hc hne
      by_contra hcon
      exact hne (hc.zero (Int.not_even_iff_odd.1 hcon))
    refine ⟨List.replicate a (h + lvl x, true) ++ (ev ++ List.replicate b (h + lvl x, true)), sk,
      ?_, h2, n4, ho.right, ?_, ?_⟩
    · refine mk_append ?_ rfl
      unfold inner
      rw [e1]
      exact mk_append rfl f1
    · intro q hq
      simp only [List.mem_append, List.mem_replicate] at hq
      rcases hq with ⟨h3, rfl⟩ | hq | ⟨h3, rfl⟩
      · exact ⟨hodd a ho1.left h3, Or.inl rfl⟩
      · exact ⟨(f5 q hq).1, Or.inr (f5 q hq).2⟩
      · exact ⟨hodd b f4 h3, Or.inl rfl⟩
    · intro hev hp
      simp only [List.append_eq_nil_iff, List.replicate_eq_nil_iff] at hev
      obtain ⟨ha, hev, hb⟩ := hev
      have hv : x ≠ .A ∧ x.comp ≠ .A := by rcases hx with rfl | rfl <;> decide
      exact pat_node (n1 hv.1) (n2 hv.2) (e4 ha (f6 hev (g4 hb rfl))) hp
  | br o s' u d R _ _ ih =>
    intro h hL k s hl hn ho
    obtain ⟨hev, rfl, rfl, hR⟩ := hL
    have hv : x ≠ .A ∧ x.comp ≠ .A := by rcases hx with rfl | rfl <;> decide
    simp only [fr] at hl hn ho ⊢
    generalize hyd : dir x s' = y at *
    have hyv : Vert y := hyd ▸ hx.dir s'
    obtain ⟨y0, sc, z0, sk, rfl, h1, h2⟩ := split_node hl
    rw [tr_vert hx h h1] at ho ⊢
    obtain ⟨n1, n2, n3, n4⟩ := NA_node h1 hn
    generalize hh' : h + lvl x = h' at *
    obtain ⟨s1, a1, a2, a3, a4⟩ := tr_hp hx.comp hev h1 n3 ho.left
    rw [a2] at ho ⊢
    obtain ⟨y1, sb, z1, sR, rfl, b1, b2⟩ := split_node a1
    obtain ⟨m1, m2, m3, m4⟩ := NA_node b1 a3
    rw [tr_bl o h' b1] at ho ⊢
    have ho2 : OddFree (tr h' _ sb) := ho.left.left.left.right
    obtain ⟨t1, c1, c2, c3, c4⟩ := tr_hp hyv hev b1 m3 ho2
    rw [c2] at ho2
    simp only [LLn.rc, FT.dots] at c1 c2 c3 c4 ho2
    obtain ⟨t2, d1, d2, d3, d4⟩ := tr_leaf hyv hev c1 c3 ho2
    rw [d2] at ho2
    obtain ⟨t3, e1, e2, e3, e4⟩ := tr_leaf hyv.comp hev d1 d3 ho2
    rw [e2] at ho2
    obtain ⟨t4, f1, f2, f3, f4⟩ := tr_hp hyv.comp hev e1 e3 ho2
    obtain rfl : t4 = [] := List.length_eq_zero_iff.1 (by simpa [FT.word] using f1)
    have hblock : tr h' (hp P y (FT.node y (FT.dots P.l FT.nil) (FT.node y.comp (FT.dots P.l FT.nil)
        (hp P y.comp FT.nil)))).word sb = [] := by
      rw [c2, d2, e2, f2]; rfl
    have hpatb := c4 (d4 (e4 (f4 rfl)))
    simp only [LLn.rc, FT.dots] at ho ⊢
    rw [hblock, List.append_nil] at ho ⊢
    obtain ⟨t5, g1, g2, g3, g4⟩ := tr_hp hx hev b2 m4 ho.left.right
    rw [g2] at ho ⊢
    obtain ⟨ev, t6, i1, i2, i3, i4, i5, i6⟩ := ih h' hR .nil t5 g1 g3 ho.left.right
    obtain rfl : t6 = [] := List.length_eq_zero_iff.1 (by simpa [FT.word] using i2)
    have hnil : tr h' FT.nil.word [] = [] := rfl
    rw [hnil, List.append_nil] at i1
    -- the letter `A` of the bridge
    let q : Br := if o then z1 else y1
    have hbr : FreeGroup.mk ((if o then [(h', false)] else opt h' y1) ++
        (if o then opt h' z1 else [(h', false)])) =
        FreeGroup.mk (if q = .dot then [(h', false)] else []) := by
      cases o
      · by_cases hq : y1 = .dot
        · simp [q, opt, hq]
        · simpa [q, opt, hq] using mk_cancel h' true
      · by_cases hq : z1 = .dot
        · simp [q, opt, hq]
        · simpa [q, opt, hq] using mk_cancel h' false
    refine ⟨(if q = .dot then [(h', false)] else []) ++ ev, sk, ?_, h2, n4, ho.right, ?_, ?_⟩
    · refine mk_append ?_ rfl
      exact mk_append hbr i1
    · intro a ha
      unfold MemL
      rw [hh']
      rcases List.mem_append.1 ha with ha | ha
      · split at ha
        · simp only [List.mem_singleton] at ha
          subst ha
          exact ⟨hev, Or.inl rfl⟩
        · simp at ha
      · exact ⟨(i5 a ha).1, Or.inr (i5 a ha).2⟩
    · intro he hp
      simp only [List.append_eq_nil_iff] at he
      obtain ⟨he1, he2⟩ := he
      have hq : q ≠ .dot := by
        intro hq; simp [hq] at he1
      refine pat_node (n1 hv.1) (n2 hv.2) (a4 (pat_node ?_ ?_ hpatb (g4 (i6 he2 rfl)))) hp
      · cases o
        · simpa [q] using hq
        · exact m1 (by decide)
      · cases o
        · exact m2 (by decide)
        · simpa [q] using hq

/-! ### Spines -/

section spine

variable (σ : ℤ → Bool) (main V : ℤ → Prop)

/-- Conditions on a labelled spine: main bridges at even main levels, with the
orientation `σ`, and typed clusters on their two lines. -/
def SpineOK (x : Nucleotide) : ℤ → LLn → Prop
  | _, .nil => True
  | h, .dot R => ¬ main (h + lvl x) ∧ SpineOK x (h + lvl x) R
  | h, .br o s u d R => Even (h + lvl x) ∧ main (h + lvl x) ∧ σ (h + lvl x) = !o ∧
      LineOK (dir x s) (h + lvl x) u ∧ LineOK (dir x s).comp (h + lvl x) d ∧
      (∀ w, Even w → main w → (MemL (dir x s) (w, true) (h + lvl x) u ∨
        MemL (dir x s).comp (w, true) (h + lvl x) d) →
        w ≠ h + lvl x ∧ (V w → σ w ≠ σ (h + lvl x)) ∧ (¬ V w → V (h + lvl x))) ∧
      SpineOK x (h + lvl x) R

end spine

/-- All blocks are complete and empty inside, and there are no loose letters. -/
def Trivial (ps : List Piece) : Prop :=
  (∀ k f I, Piece.item k f I ∈ ps → f = true ∧ I = []) ∧ ∀ a, Piece.loose a ∉ ps

/-- No level carries both signs inside a block. -/
def SignOK (I : List Lt) : Prop := ∀ j, (j, true) ∈ I → (j, false) ∉ I

theorem keys_loose (a : ℕ) (q : Lt) : keys (List.replicate a (.loose q)) = [] := by
  induction a with
  | zero => rfl
  | succ a ih => simpa [List.replicate_succ, keys] using ih

theorem render_loose (σ : ℤ → Bool) (a : ℕ) (q : Lt) :
    render σ (List.replicate a (.loose q)) = List.replicate a q := by
  induction a with
  | zero => rfl
  | succ a ih => simpa [List.replicate_succ, render] using ih

theorem lvl_comp (x : Nucleotide) : lvl x.comp = - lvl x := by
  cases x <;> rfl

set_option maxHeartbeats 800000 in
/-- The trace of a spine, up to free reduction, is a list of typed pieces. -/
theorem spine_trace {P : Par} {σ : ℤ → Bool} {main V : ℤ → Prop} {x : Nucleotide} (hx : Vert x) :
    ∀ (L : LLn) (h : ℤ), SpineOK σ main V x h L →
    ∀ (k : FT) (s : List Br), s.length = (fr P x L k).word.length → NA (fr P x L k).word s →
    OddFree (tr h (fr P x L k).word s) →
    ∃ ps sk, FreeGroup.mk (tr h (fr P x L k).word s) =
        FreeGroup.mk (render σ ps ++ tr h k.word sk) ∧
      sk.length = k.word.length ∧ NA k.word sk ∧ OddFree (tr h k.word sk) ∧
      (∀ p ∈ ps, OKp σ main V p) ∧ (keys ps).Nodup ∧ (∀ j ∈ keys ps, 1 ≤ lvl x * (j - h)) ∧
      (∀ j f I, Piece.item j f I ∈ ps → SignOK I) ∧
      (∀ a, Piece.loose a ∈ ps → a.2 = true ∧ 1 ≤ lvl x * (a.1 - h)) ∧
      (Trivial ps → pat sk = pat k.str → pat s = pat (fr P x L k).str) := by
  have hsq : lvl x * lvl x = 1 := by rcases hx with rfl | rfl <;> simp [lvl, net]
  have hv : x ≠ .A ∧ x.comp ≠ .A := by rcases hx with rfl | rfl <;> decide
  intro L
  induction L with
  | nil =>
    intro h _ k s hl hn ho
    exact ⟨[], s, rfl, hl, hn, ho, by simp, by simp [keys], by simp [keys], by simp, by simp,
      fun _ h => h⟩
  | dot R ih =>
    intro h hL k s hl hn ho
    obtain ⟨hm, hR⟩ := hL
    obtain ⟨y, sc, z, sk, rfl, h1, h2⟩ := split_node (x := x) (c := inner P x R) (r := k) hl
    rw [fr_dot] at hn ho ⊢
    rw [tr_vert hx h h1] at ho ⊢
    obtain ⟨n1, n2, n3, n4⟩ := NA_node h1 hn
    generalize hh' : h + lvl x = h' at *
    obtain ⟨a, s1, e1, e2, e3, e4⟩ := tr_dots_then h' P.l _ sc h1
    have ho1 := ho.left
    unfold inner at ho1 n3
    rw [e1] at ho1
    obtain ⟨ps, s2, f1, f2, f3, f4, f5, f6, f7, f8, f9, f10⟩ := ih h' hR (.dots (R.rc P) .nil) s1 e2
      (e3 n3) ho1.right
    obtain ⟨b, s3, g1, g2, _, g4⟩ := tr_dots_then h' (R.rc P) .nil s2 f2
    have g5 : tr h' FT.nil.word s3 = [] := tr_nil _ _
    rw [g5, List.append_nil] at g1
    obtain rfl : s3 = [] := List.length_eq_zero_iff.1 (by simpa [FT.word] using g2)
    rw [g1] at f1 f4
    have hside : 1 ≤ lvl x * (h' - h) := by
      subst hh'; ring_nf; nlinarith
    have hstep : ∀ j : ℤ, 1 ≤ lvl x * (j - h') → 1 ≤ lvl x * (j - h) := by
      intro j hj; subst hh'; nlinarith
    refine ⟨List.replicate a (.loose (h', true)) ++ (ps ++ List.replicate b (.loose (h', true))), sk,
      ?_, h2, n4, ho.right, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · refine mk_append ?_ rfl
      unfold inner
      rw [e1, render_append, render_append, render_loose, render_loose]
      exact mk_append rfl f1
    · intro p hp
      simp only [List.mem_append, List.mem_replicate] at hp
      rcases hp with ⟨_, rfl⟩ | hp | ⟨_, rfl⟩
      · exact hm
      · exact f5 p hp
      · exact hm
    · simpa [keys_append, keys_loose] using f6
    · intro j hj
      simp only [keys_append, keys_loose, List.nil_append, List.append_nil] at hj
      exact hstep j (f7 j hj)
    · intro j f I hp
      simp only [List.mem_append, List.mem_replicate, reduceCtorEq, and_false, false_or, or_false]
        at hp
      exact f8 j f I hp
    · intro q hp
      simp only [List.mem_append, List.mem_replicate, Piece.loose.injEq] at hp
      rcases hp with ⟨_, rfl⟩ | hp | ⟨_, rfl⟩
      · exact ⟨rfl, hside⟩
      · exact ⟨(f9 q hp).1, hstep _ (f9 q hp).2⟩
      · exact ⟨rfl, hside⟩
    · rintro ⟨ht1, ht2⟩ hp
      have ha : a = 0 := by
        by_contra ha
        exact ht2 (h', true) (by simp [ha])
      have hb : b = 0 := by
        by_contra hb
        exact ht2 (h', true) (by simp [hb])
      have ht : Trivial ps := ⟨fun j f I hj => ht1 j f I (by simp [hj]),
        fun q hq => ht2 q (by simp [hq])⟩
      exact pat_node (n1 hv.1) (n2 hv.2) (e4 ha (f10 ht (g4 hb rfl))) hp
  | br o s' u d R _ _ ih =>
    intro h hL k s hl hn ho
    obtain ⟨hev, hm, hσ, hu, hd, hty, hR⟩ := hL
    simp only [fr] at hl hn ho ⊢
    generalize hyd : dir x s' = y at *
    have hyv : Vert y := hyd ▸ hx.dir s'
    obtain ⟨y0, sc, z0, sk, rfl, h1, h2⟩ := split_node hl
    rw [tr_vert hx h h1] at ho ⊢
    obtain ⟨n1, n2, n3, n4⟩ := NA_node h1 hn
    generalize hh' : h + lvl x = h' at *
    obtain ⟨s1, a1, a2, a3, a4⟩ := tr_hp hx.comp hev h1 n3 ho.left
    rw [a2] at ho ⊢
    obtain ⟨y1, sb, z1, sR, rfl, b1, b2⟩ := split_node a1
    obtain ⟨m1, m2, m3, m4⟩ := NA_node b1 a3
    rw [tr_bl o h' b1] at ho ⊢
    have ho2 : OddFree (tr h' _ sb) := ho.left.left.left.right
    obtain ⟨t1, c1, c2, c3, c4⟩ := tr_hp hyv hev b1 m3 ho2
    rw [c2] at ho2
    obtain ⟨evu, t2, d1, d2, d3, d4, d5, d6⟩ := line_trace hyv u h' hu _ t1 c1 c3 ho2
    obtain ⟨evd, t3, e1, e2, e3, e4, e5, e6⟩ := line_trace hyv.comp d h' hd _ t2 d2 d3 d4
    obtain ⟨t4, f1, f2, f3, f4⟩ := tr_hp hyv.comp hev e2 e3 e4
    obtain rfl : t4 = [] := List.length_eq_zero_iff.1 (by simpa [FT.word] using f1)
    have hblock : FreeGroup.mk (tr h' (hp P y (fr P y u (fr P y.comp d (hp P y.comp FT.nil)))).word sb)
        = FreeGroup.mk (evu ++ evd) := by
      rw [c2, d1]
      refine mk_append rfl ?_
      rw [e1, f2]
      simp [FT.word]
    obtain ⟨t5, g1, g2, g3, g4⟩ := tr_hp hx hev b2 m4 ho.left.right
    rw [g2] at ho ⊢
    obtain ⟨ps, t6, i1, i2, i3, i4, i5, i6, i7, i8, i9, i10⟩ := ih h' hR .nil t5 g1 g3 ho.left.right
    obtain rfl : t6 = [] := List.length_eq_zero_iff.1 (by simpa [FT.word] using i2)
    have hnil : tr h' FT.nil.word [] = [] := rfl
    rw [hnil, List.append_nil] at i1
    have hside : 1 ≤ lvl x * (h' - h) := by
      subst hh'; ring_nf; nlinarith
    have hstep : ∀ j : ℤ, 1 ≤ lvl x * (j - h') → 1 ≤ lvl x * (j - h) := by
      intro j hj; subst hh'; nlinarith
    let q : Br := if o then z1 else y1
    let f : Bool := !decide (q = .dot)
    have hpp : (if o then [(h', false)] else opt h' y1) = pre σ h' f ∧
        (if o then opt h' z1 else [(h', false)]) = post σ h' f := by
      unfold pre post
      rw [hσ]
      cases o
      · by_cases hq : y1 = .dot <;> simp [f, q, opt, hq]
      · by_cases hq : z1 = .dot <;> simp [f, q, opt, hq]
    refine ⟨.item h' f (evu ++ evd) :: ps, sk, ?_, h2, n4, ho.right, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · refine mk_append ?_ rfl
      rw [hpp.1, hpp.2]
      simp only [render]
      exact mk_append (mk_append (mk_append rfl hblock) rfl) i1
    · intro p hp
      rcases List.mem_cons.1 hp with rfl | hp
      · refine ⟨hm, fun w hw hmw => ?_⟩
        rcases List.mem_append.1 hw with hw | hw
        · exact hty w (d5 _ hw).1 hmw (Or.inl (d5 _ hw).2)
        · exact hty w (e5 _ hw).1 hmw (Or.inr (e5 _ hw).2)
      · exact i5 p hp
    · simp only [keys, List.nodup_cons]
      refine ⟨fun hk => ?_, i6⟩
      have := i7 h' hk
      simp at this
    · intro j hj
      rcases List.mem_cons.1 hj with rfl | hj
      · exact hside
      · exact hstep j (i7 j hj)
    · intro j f' I hp
      rcases List.mem_cons.1 hp with hp | hp
      · injection hp with _ _ hI
        subst hI
        intro w hw hw'
        have su : ∀ b, (w, b) ∈ evu → 1 ≤ lvl y * (w - h') := fun b hb => (d5 _ hb).2.side hyv
        have sd : ∀ b, (w, b) ∈ evd → 1 ≤ lvl y.comp * (w - h') := fun b hb =>
          (e5 _ hb).2.side hyv.comp
        simp only [lvl_comp, neg_mul] at sd
        rcases List.mem_append.1 hw with hw | hw <;> rcases List.mem_append.1 hw' with hw' | hw'
        · exact (d5 _ hw).2.sign hyv (d5 _ hw').2
        · have := su _ hw; have := sd _ hw'; linarith
        · have := su _ hw'; have := sd _ hw; linarith
        · exact (e5 _ hw).2.sign hyv.comp (e5 _ hw').2
      · exact i8 j f' I hp
    · intro a hp
      rcases List.mem_cons.1 hp with hp | hp
      · simp at hp
      · exact ⟨(i9 a hp).1, hstep _ (i9 a hp).2⟩
    · rintro ⟨ht1, ht2⟩ hp
      obtain ⟨hf, hI⟩ := ht1 h' f (evu ++ evd) (by simp)
      have ht : Trivial ps := ⟨fun j f I hj => ht1 j f I (by simp [hj]),
        fun q hq => ht2 q (by simp [hq])⟩
      simp only [List.append_eq_nil_iff] at hI
      have hq : q ≠ .dot := by
        intro hq; simp [f, hq] at hf
      have hpatb := c4 (d6 hI.1 (e6 hI.2 (f4 rfl)))
      refine pat_node (n1 hv.1) (n2 hv.2) (a4 (pat_node ?_ ?_ hpatb (g4 (i10 ht rfl)))) hp
      · cases o
        · simpa [q] using hq
        · exact m1 (by decide)
      · cases o
        · exact m2 (by decide)
        · simpa [q] using hq

end RNAComplexity
