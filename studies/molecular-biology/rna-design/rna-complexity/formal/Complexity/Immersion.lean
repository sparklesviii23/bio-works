import Complexity.Full
import Complexity.Core

/-!
# Uniqueness of a saturated fold with prescribed unpaired sites

A word with a target is read in the free group on two generators, with
`A = a`, `U = a⁻¹`, `C = b`, `G = b⁻¹`.  If around every face of the target the
outward letters are distinct, then the target is the only saturated fold with
the same unpaired sites.  With a minimum span `θ ≥ 1` two neighbouring arcs may
carry the same outward letter when their ends touch; the constructors `first`,
`hl` and `lh` of `Good` describe the cases that the reduction uses.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

attribute [-simp] RNA.Nucleotide.comp

/-- Ordered forests with a letter on every arc.  Unpaired sites carry `A`. -/
inductive FT
  | nil
  | dot (r : FT)
  | node (x : Nucleotide) (c r : FT)

namespace FT

def word : FT → List Nucleotide
  | nil => []
  | dot r => .A :: r.word
  | node x c r => x :: (c.word ++ x.comp :: r.word)

def str : FT → List Br
  | nil => []
  | dot r => .dot :: r.str
  | node _ c r => .op :: (c.str ++ .cl :: r.str)

/-- `k` unpaired sites followed by `r`. -/
def dots : ℕ → FT → FT
  | 0, r => r
  | k + 1, r => dot (dots k r)

@[simp] theorem length_str (F : FT) : F.str.length = F.word.length := by
  induction F with
  | nil => rfl
  | dot r ih => simp [word, str, ih]
  | node x c r ih1 ih2 => simp [word, str, ih1, ih2]

@[simp] theorem word_dots (k : ℕ) (r : FT) :
    (dots k r).word = List.replicate k .A ++ r.word := by
  induction k with
  | zero => rfl
  | succ k ih => simp [dots, word, ih, List.replicate_succ]

@[simp] theorem str_dots (k : ℕ) (r : FT) :
    (dots k r).str = List.replicate k .dot ++ r.str := by
  induction k with
  | zero => rfl
  | succ k ih => simp [dots, str, ih, List.replicate_succ]

end FT

/-- Letters as signed generators. -/
def enc : Nucleotide → Bool × Bool
  | .A => (true, true)
  | .U => (true, false)
  | .C => (false, true)
  | .G => (false, false)

theorem enc_comp (x : Nucleotide) : enc x.comp = ((enc x).1, !(enc x).2) := by cases x <;> rfl

theorem enc_inj {x y : Nucleotide} (h : enc x = enc y) : x = y := by
  cases x <;> cases y <;> first | rfl | (exact absurd h (by decide))

abbrev F2 := FreeGroup Bool

def g (x : Nucleotide) : F2 := FreeGroup.mk [enc x]

theorem g_comp (x : Nucleotide) : g x.comp = (g x)⁻¹ := by
  rw [g, g, FreeGroup.inv_mk, enc_comp]; simp [FreeGroup.invRev]

/-- Product of the paired letters. -/
def prod : List Nucleotide → List Br → F2
  | x :: w, y :: s => if y = .dot then prod w s else g x * prod w s
  | _, _ => 1

@[simp] theorem prod_nil (s : List Br) : prod [] s = 1 := by cases s <;> rfl

theorem prod_append : ∀ (u : List Nucleotide) (s : List Br) (v : List Nucleotide) (t : List Br),
    u.length = s.length → prod (u ++ v) (s ++ t) = prod u s * prod v t
  | [], [], v, t, _ => by simp
  | x :: u, y :: s, v, t, h => by
    have ih := prod_append u s v t (by simpa using h)
    by_cases hy : y = .dot <;> simp [prod, hy, ih, mul_assoc]
  | [], _ :: _, _, _, h => by simp at h
  | _ :: _, [], _, _, h => by simp at h

/-- Pattern of paired and unpaired sites. -/
def pat (s : List Br) : List Bool := s.map fun y => decide (y = .dot)

@[simp] theorem pat_append (s t : List Br) : pat (s ++ t) = pat s ++ pat t := by simp [pat]
@[simp] theorem pat_length (s : List Br) : (pat s).length = s.length := by simp [pat]
@[simp] theorem pat_cons (y : Br) (s : List Br) : pat (y :: s) = decide (y = .dot) :: pat s := rfl
@[simp] theorem pat_nil : pat [] = [] := rfl

theorem prod_congr : ∀ (w : List Nucleotide) (s t : List Br), pat s = pat t →
    prod w s = prod w t
  | [], s, t, _ => by simp
  | x :: w, [], [], _ => rfl
  | x :: w, [], _ :: _, h => by simp at h
  | x :: w, _ :: _, [], h => by simp at h
  | x :: w, y :: s, z :: t, h => by
    simp only [pat_cons, List.cons.injEq, decide_eq_decide] at h
    have ih := prod_congr w s t h.2
    by_cases hy : y = .dot
    · simp [prod, hy, h.1.1 hy, ih]
    · have hz : z ≠ .dot := fun hz => hy (h.1.2 hz)
      simp [prod, hy, hz, ih]

theorem Full.prod_eq {θ : ℕ} {w : List Nucleotide} {s : List Br} (h : Full θ w s) :
    prod w s = 1 := by
  induction h with
  | nil => rfl
  | dot _ ih => simpa [prod] using ih
  | pair x _ hu hv ih1 ih2 =>
    simp only [prod, reduceCtorEq, ite_false]
    rw [prod_append _ _ _ _ hu.length_eq, ih1]
    simp [prod, ih2, g_comp]

theorem FT.prod_eq (F : FT) : prod F.word F.str = 1 := by
  induction F with
  | nil => rfl
  | dot r ih => simpa [FT.word, FT.str, prod] using ih
  | node x c r ih1 ih2 =>
    simp only [FT.word, FT.str, prod, reduceCtorEq, ite_false]
    rw [prod_append _ _ _ _ (by simp), ih1]
    simp [prod, ih2, g_comp]

/-- Reduced stacks of letters. -/
def Rd (st : List Nucleotide) : Prop := FreeGroup.IsReduced (st.map enc)

def val (st : List Nucleotide) : F2 := FreeGroup.mk (st.map enc)

theorem val_cons (x : Nucleotide) (st : List Nucleotide) : val (x :: st) = g x * val st := by
  simp [val, g, FreeGroup.mul_mk]

theorem Rd.inj {a b : List Nucleotide} (ha : Rd a) (hb : Rd b) (h : val a = val b) : a = b := by
  have h1 := FreeGroup.reduce.sound h
  rw [FreeGroup.IsReduced.reduce_eq ha, FreeGroup.IsReduced.reduce_eq hb] at h1
  exact List.map_injective_iff.2 (fun _ _ => enc_inj) h1

theorem Rd.nil : Rd [] := FreeGroup.IsReduced.nil

theorem Rd.single (x : Nucleotide) : Rd [x] := FreeGroup.IsReduced.singleton

theorem Rd.cons {x : Nucleotide} {st : List Nucleotide} (h : Rd st)
    (hh : ∀ y st', st = y :: st' → y ≠ x.comp) : Rd (x :: st) := by
  cases st with
  | nil => exact Rd.single x
  | cons y st =>
    unfold Rd at *
    simp only [List.map_cons, FreeGroup.isReduced_cons_cons] at h ⊢
    refine ⟨fun h1 => ?_, h⟩
    have := hh y st rfl
    by_contra h2
    apply this
    apply enc_inj
    rw [enc_comp]
    apply Prod.ext
    · exact h1.symm
    · cases hx : (enc x).2 <;> cases hy : (enc y).2 <;> simp_all

/-- Distinct outward letters around every face, with the exceptions that touch
when `b = true`.  `av` lists the letters that the next arcs may not carry. -/
inductive Good (b : Bool) : List Nucleotide → FT → Prop
  | nil (av) : Good b av .nil
  | dot {av r} : Good b av r → Good b av (.dot r)
  | node {av x c r} : x ∉ av → Good b [x.comp] c → Good b (x :: av) r → Good b av (.node x c r)
  | first {av x k c r} : b = true → x ∉ av → Good b [x.comp] c → Good b (x :: av) r →
      Good b av (.node x (.node x.comp (.dots k .nil) c) r)
  | hl {av x k c r} : b = true → x ∉ av → Good b [x.comp] c → Good b (x :: av) r →
      Good b av (.node x (.dots k .nil) (.node x c r))
  | lh {av x k c r} : b = true → x ∉ av → Good b [x.comp] c → Good b (x :: av) r →
      Good b av (.node x c (.node x (.dots k .nil) r))

theorem Good.dots {b : Bool} {av : List Nucleotide} {r : FT} (h : Good b av r) (k : ℕ) :
    Good b av (.dots k r) := by
  induction k with
  | zero => exact h
  | succ k ih => exact .dot ih

/-- The reduced path to a position of the forest, and the next paired letter. -/
def PathAt (av : List Nucleotide) (p q : List Nucleotide) (ps qs : List Br) : Prop :=
  ∃ st, Rd st ∧ prod p ps = val st ∧ (∀ y st', st = y :: st' → y ∉ av) ∧
    (st = [] → ∀ y q' z qs', q = y :: q' → qs = z :: qs' → z ≠ .dot → y ∉ av)

theorem split_pair {α β : Type*} {p q a b : List α} {ps qs s t : List β}
    (h : a ++ b = p ++ q) (h' : s ++ t = ps ++ qs) (hl : p.length = ps.length)
    (hl' : a.length = s.length) :
    (∃ a' s', a = p ++ a' ∧ s = ps ++ s' ∧ q = a' ++ b ∧ qs = s' ++ t ∧ a' ≠ []) ∨
    (∃ b' t', b = b' ++ q ∧ t = t' ++ qs ∧ p = a ++ b' ∧ ps = s ++ t' ∧
      b'.length = t'.length) := by
  by_cases hc : p.length < a.length
  · left
    rcases List.append_eq_append_iff.1 h with ⟨a', rfl, rfl⟩ | ⟨c', rfl, rfl⟩
    · simp at hc
    · rcases List.append_eq_append_iff.1 h' with ⟨s', rfl, rfl⟩ | ⟨s', rfl, rfl⟩
      · simp at hl' hc hl
        omega
      · refine ⟨c', s', rfl, rfl, rfl, rfl, ?_⟩
        rintro rfl
        simp at hc
  · right
    rcases List.append_eq_append_iff.1 h with ⟨a', rfl, rfl⟩ | ⟨c', rfl, rfl⟩
    · rcases List.append_eq_append_iff.1 h' with ⟨s', rfl, rfl⟩ | ⟨s', rfl, rfl⟩
      · exact ⟨a', s', rfl, rfl, rfl, rfl, by simp at hl; omega⟩
      · simp at hl hl' hc
        obtain rfl : s' = [] := List.length_eq_zero_iff.1 (by omega)
        obtain rfl : a' = [] := List.length_eq_zero_iff.1 (by omega)
        exact ⟨[], [], by simp, by simp, by simp, by simp, rfl⟩
    · obtain rfl : c' = [] := by
        rcases c' with _ | ⟨_, c'⟩
        · rfl
        · simp at hc
      rcases List.append_eq_append_iff.1 h' with ⟨s', rfl, rfl⟩ | ⟨s', rfl, rfl⟩
      · simp at hl hl'
        obtain rfl : s' = [] := List.length_eq_zero_iff.1 (by omega)
        exact ⟨[], [], by simp, by simp, by simp, by simp, rfl⟩
      · simp at hl hl'
        obtain rfl : s' = [] := List.length_eq_zero_iff.1 (by omega)
        exact ⟨[], [], by simp, by simp, by simp, by simp, rfl⟩

theorem path_dots (k : ℕ) {p : List Nucleotide} {ps qs : List Br}
    (h : List.replicate k Br.dot = ps ++ qs) : prod p ps = 1 := by
  have : ∀ y ∈ ps, y = .dot := by
    intro y hy
    exact List.eq_of_mem_replicate (h ▸ List.mem_append_left _ hy)
  clear h
  induction ps generalizing p with
  | nil => cases p <;> rfl
  | cons y ps ih =>
    cases p with
    | nil => rfl
    | cons x p =>
      simp only [prod, this y (by simp), ite_true]
      exact ih fun z hz => this z (by simp [hz])

/-- Path lemma for an arc, from the path lemmas of its inside and of the rest. -/
theorem path_node {av : List Nucleotide} {x : Nucleotide} {c r : FT} (hx : x ∉ av)
    (hc : ∀ p q ps qs, c.word = p ++ q → c.str = ps ++ qs → p.length = ps.length →
      PathAt [x.comp] p q ps qs)
    (hr : ∀ p q ps qs, r.word = p ++ q → r.str = ps ++ qs → p.length = ps.length →
      PathAt av p q ps qs) :
    ∀ p q ps qs, (FT.node x c r).word = p ++ q → (FT.node x c r).str = ps ++ qs →
      p.length = ps.length → PathAt av p q ps qs := by
  intro p q ps qs hw hs hl
  simp only [FT.word, FT.str] at hw hs
  rcases p with _ | ⟨x', p⟩
  · rcases ps with _ | ⟨_, ps⟩
    · refine ⟨[], Rd.nil, by simp [val]; rfl, by simp, ?_⟩
      intro _ y q' z qs' hq _ _
      simp only [List.nil_append] at hw
      rw [hq] at hw
      injection hw with h1 _
      exact h1 ▸ hx
    · simp at hl
  rcases ps with _ | ⟨z, ps⟩
  · simp at hl
  injection hw with h1 hw
  injection hs with h2 hs
  subst h1; subst h2
  have hl1 : p.length = ps.length := by simpa using hl
  rcases split_pair hw hs hl1 (by simp) with ⟨a', s', ha, hs', _, _, _⟩ | ⟨b', t', hb, ht, rfl, rfl, hl2⟩
  · obtain ⟨st, h3, h4, h5, _⟩ := hc p a' ps s' ha hs' hl1
    refine ⟨x :: st, h3.cons (fun y st' h => ?_), ?_, ?_, by simp⟩
    · have := h5 y st' h
      simpa using this
    · simp [prod, h4, val_cons]
    · intro y st' h
      injection h with h _
      exact h ▸ hx
  · rcases b' with _ | ⟨y, b'⟩
    · obtain rfl : t' = [] := List.length_eq_zero_iff.1 (by simpa using hl2.symm)
      refine ⟨[x], Rd.single x, ?_, ?_, by simp⟩
      · simp [prod, FT.prod_eq, val, g]
      · intro y st' h
        injection h with h _
        exact h ▸ hx
    · rcases t' with _ | ⟨z, t'⟩
      · simp at hl2
      injection hb with h3 hb
      injection ht with h4 ht
      subst h3; subst h4
      obtain ⟨st, h3, h4, h5, h6⟩ := hr b' q t' qs hb ht (by simpa using hl2)
      refine ⟨st, h3, ?_, h5, h6⟩
      rw [← h4]
      simp only [prod, reduceCtorEq, ite_false]
      rw [prod_append _ _ _ _ (by simp), FT.prod_eq]
      simp [prod, g_comp]

/-- Path lemma inside a hairpin. -/
theorem path_leaf (x : Nucleotide) (k : ℕ) (p q : List Nucleotide) (ps qs : List Br)
    (hw : (FT.dots k .nil).word = p ++ q) (hs : (FT.dots k .nil).str = ps ++ qs)
    (_ : p.length = ps.length) : PathAt [x.comp] p q ps qs := by
  have hs' : List.replicate k Br.dot = ps ++ qs := by simpa [FT.str] using hs
  refine ⟨[], Rd.nil, path_dots k hs', by simp, ?_⟩
  intro _ y q' z qs' _ hqs hz
  have : z ∈ List.replicate k Br.dot := by rw [hs', hqs]; simp
  exact absurd (List.eq_of_mem_replicate this) hz

theorem PathAt.mono {av av' : List Nucleotide} {p q : List Nucleotide} {ps qs : List Br}
    (h : PathAt av p q ps qs) (hs : ∀ y ∈ av', y ∈ av) : PathAt av' p q ps qs := by
  obtain ⟨st, h1, h2, h3, h4⟩ := h
  exact ⟨st, h1, h2, fun y st' e hy => h3 y st' e (hs y hy),
    fun e y q' z qs' e1 e2 e3 hy => h4 e y q' z qs' e1 e2 e3 (hs y hy)⟩

theorem path {b : Bool} {av : List Nucleotide} {F : FT} (h : Good b av F) :
    ∀ p q ps qs, F.word = p ++ q → F.str = ps ++ qs → p.length = ps.length →
      PathAt av p q ps qs := by
  induction h with
  | nil av =>
    intro p q ps qs hw hs _
    simp only [FT.word, FT.str, List.nil_eq, List.append_eq_nil_iff] at hw hs
    obtain ⟨rfl, rfl⟩ := hw
    obtain ⟨rfl, rfl⟩ := hs
    exact ⟨[], Rd.nil, rfl, by simp, by simp⟩
  | @dot av r _ ih =>
    intro p q ps qs hw hs hl
    simp only [FT.word, FT.str] at hw hs
    rcases p with _ | ⟨x, p⟩
    · rcases ps with _ | ⟨_, ps⟩
      · refine ⟨[], Rd.nil, rfl, by simp, ?_⟩
        intro _ y q' z qs' _ hqs hz
        simp only [List.nil_append] at hs
        rw [hqs] at hs
        injection hs with h1 _
        exact absurd h1.symm hz
      · simp at hl
    rcases ps with _ | ⟨z, ps⟩
    · simp at hl
    injection hw with h1 hw
    injection hs with h2 hs
    subst h1; subst h2
    have := ih p q ps qs hw hs (by simpa using hl)
    simpa [PathAt, prod] using this
  | @node av x c r hx _ _ ih1 ih2 =>
    exact path_node hx ih1 fun p q ps qs h1 h2 h3 =>
      (ih2 p q ps qs h1 h2 h3).mono fun y hy => by simp [hy]
  | @hl av x k c r _ hx _ _ ih1 ih2 =>
    refine path_node hx (path_leaf _ _) (path_node hx ih1 fun p q ps qs h1 h2 h3 =>
      (ih2 p q ps qs h1 h2 h3).mono fun y hy => by simp [hy])
  | @lh av x k c r _ hx _ _ ih1 ih2 =>
    refine path_node hx ih1 (path_node hx (path_leaf _ _) fun p q ps qs h1 h2 h3 =>
      (ih2 p q ps qs h1 h2 h3).mono fun y hy => by simp [hy])
  | @first av x k c r _ hx _ _ ih1 ih2 =>
    intro p q ps qs hw hs hl
    simp only [FT.word, FT.str] at hw hs
    rcases p with _ | ⟨x', p⟩
    · rcases ps with _ | ⟨_, ps⟩
      · refine ⟨[], Rd.nil, by simp [val]; rfl, by simp, ?_⟩
        intro _ y q' z qs' hq _ _
        simp only [List.nil_append] at hw
        rw [hq] at hw
        injection hw with h1 _
        exact h1 ▸ hx
      · simp at hl
    rcases ps with _ | ⟨z, ps⟩
    · simp at hl
    injection hw with h1 hw
    injection hs with h2 hs
    subst h1; subst h2
    have hl1 : p.length = ps.length := by simpa using hl
    rw [List.cons_append] at hw hs
    rcases p with _ | ⟨x'', p⟩
    · obtain rfl : ps = [] := List.length_eq_zero_iff.1 (by simpa using hl1.symm)
      refine ⟨[x], Rd.single x, by simp [prod, val, g], ?_, by simp⟩
      intro y st' h
      injection h with h _
      exact h ▸ hx
    rcases ps with _ | ⟨z, ps⟩
    · simp at hl1
    injection hw with h1 hw
    injection hs with h2 hs
    subst h1; subst h2
    have hl2 : p.length = ps.length := by simpa using hl1
    rw [List.append_assoc] at hw hs
    rcases split_pair hw hs hl2 (by simp) with
      ⟨a', s', ha, hs', hq, hqs, hne⟩ | ⟨b', t', hb, ht, rfl, rfl, hl3⟩
    · -- inside the leaf
      have hone : prod p ps = 1 := path_dots k (by simpa [FT.str] using hs')
      refine ⟨[], Rd.nil, ?_, by simp, ?_⟩
      · simp [prod, hone, g_comp, val]; rfl
      · intro _ y q' z qs' hq1 hqs1 hz
        rcases s' with _ | ⟨z', s'⟩
        · simp only [List.append_nil, FT.str_dots, FT.str] at hs'
          simp only [FT.word_dots, FT.word, List.append_nil] at ha
          have := congrArg List.length hs'
          have := congrArg List.length ha
          simp at *
          exact absurd (List.length_eq_zero_iff.1 (by omega)) hne
        · rw [hqs1] at hqs
          injection hqs with h3 _
          have : z' ∈ List.replicate k Br.dot := by
            have h4 : (FT.dots k .nil).str = List.replicate k Br.dot := by simp [FT.str]
            rw [← h4, hs']; simp
          exact absurd (h3.trans (List.eq_of_mem_replicate this)) hz
    · rw [List.cons_append] at hb ht
      rcases b' with _ | ⟨y, b'⟩
      · obtain rfl : t' = [] := List.length_eq_zero_iff.1 (by simpa using hl3.symm)
        refine ⟨[], Rd.nil, ?_, by simp, ?_⟩
        · simp only [List.append_nil, prod, reduceCtorEq, ite_false, FT.prod_eq, g_comp]
          simp [val]; rfl
        · intro _ y q' z qs' hq _ _
          simp only [List.nil_append] at hb
          rw [hq] at hb
          injection hb with h1 _
          rw [← h1, Nucleotide.comp_comp]
          exact hx
      · rcases t' with _ | ⟨z, t'⟩
        · simp at hl3
        injection hb with h3 hb
        injection ht with h4 ht
        subst h3; subst h4
        have hmain := path_node hx ih1 (fun p q ps qs h1 h2 h3 =>
          (ih2 p q ps qs h1 h2 h3).mono fun y hy => by simp [hy])
          (x :: b') q (.op :: t') qs
          (by simp only [FT.word, List.cons_append]; rw [hb]; rfl)
          (by simp only [FT.str, List.cons_append]; rw [ht]; rfl) (by simpa using hl3)
        obtain ⟨st, h5, h6, h7, h8⟩ := hmain
        refine ⟨st, h5, ?_, h7, h8⟩
        rw [← h6]
        simp only [prod, reduceCtorEq, ite_false]
        rw [prod_append _ _ _ _ (by simp), FT.prod_eq]
        simp [prod, g_comp]

/-- Inversion at the first letter. -/
theorem Full.cons_inv {θ : ℕ} {x : Nucleotide} {w : List Nucleotide} {s : List Br}
    (h : Full θ (x :: w) s) :
    (x = .A ∧ ∃ s', s = .dot :: s' ∧ Full θ w s') ∨
    (∃ u v s₁ s₂, w = u ++ x.comp :: v ∧ s = .op :: (s₁ ++ .cl :: s₂) ∧ θ ≤ u.length ∧
      Full θ u s₁ ∧ Full θ v s₂) := by
  generalize hw : x :: w = w₀ at h
  cases h with
  | nil => simp at hw
  | dot h' => injection hw with h1 h2; subst h1; subst h2; exact Or.inl ⟨rfl, _, rfl, h'⟩
  | pair y hθ hu hv =>
    injection hw with h1 h2
    subst h1
    exact Or.inr ⟨_, _, _, _, h2, rfl, hθ, hu, hv⟩

theorem Full.nil_inv {θ : ℕ} {s : List Br} (h : Full θ [] s) : s = [] :=
  List.length_eq_zero_iff.1 (by simpa using h.length_eq.symm)

theorem Full.dots_cons {θ : ℕ} (k : ℕ) : ∀ {w : List Nucleotide} {s : List Br} {t : List Bool},
    Full θ (List.replicate k .A ++ w) s → pat s = List.replicate k true ++ t →
    ∃ s', s = List.replicate k .dot ++ s' ∧ Full θ w s' ∧ pat s' = t := by
  induction k with
  | zero => intro w s t h hp; exact ⟨s, by simp, by simpa using h, by simpa using hp⟩
  | succ k ih =>
    intro w s t h hp
    rw [List.replicate_succ, List.cons_append] at h hp
    rcases h.cons_inv with ⟨_, s', rfl, h'⟩ | ⟨u, v, s₁, s₂, _, rfl, _⟩
    · simp only [pat_cons, List.cons.injEq] at hp
      obtain ⟨s', rfl, h1, h2⟩ := ih h' hp.2
      exact ⟨s', by simp [List.replicate_succ], h1, h2⟩
    · simp at hp

/-- A paired letter of a saturated fold has a partner on one side. -/
theorem Full.partner {θ : ℕ} {w : List Nucleotide} {s : List Br} (h : Full θ w s) :
    ∀ {a b : List Nucleotide} {x : Nucleotide} {sa sb : List Br} {y : Br},
    w = a ++ x :: b → s = sa ++ y :: sb → a.length = sa.length → y ≠ .dot →
    (∃ b₁ b₂ t₁ t₂ z, b = b₁ ++ x.comp :: b₂ ∧ sb = t₁ ++ z :: t₂ ∧ z ≠ .dot ∧
      θ ≤ b₁.length ∧ Full θ b₁ t₁) ∨
    (∃ a₁ a₂ t₁ t₂ z, a = a₁ ++ x.comp :: a₂ ∧ sa = t₁ ++ z :: t₂ ∧ z ≠ .dot ∧
      θ ≤ a₂.length ∧ Full θ a₂ t₂) := by
  induction h with
  | nil => intro a b x sa sb y hw; simp at hw
  | dot _ ih =>
    intro a b x sa sb y hw hs hl hy
    rcases a with _ | ⟨p, a⟩
    · rcases sa with _ | ⟨q, sa⟩
      · injection hs with h1 _; exact absurd h1.symm hy
      · simp at hl
    rcases sa with _ | ⟨q, sa⟩
    · simp at hl
    injection hw with h1 hw
    injection hs with h2 hs
    subst h1; subst h2
    rcases ih hw hs (by simpa using hl) hy with
      ⟨b₁, b₂, t₁, t₂, z, e1, e2, e3, e4, e5⟩ | ⟨b₁, b₂, t₁, t₂, z, e1, e2, e3, e4, e5⟩
    · exact Or.inl ⟨b₁, b₂, t₁, t₂, z, e1, e2, e3, e4, e5⟩
    · exact Or.inr ⟨_ :: b₁, b₂, _ :: t₁, t₂, z, by rw [e1]; rfl, by rw [e2]; rfl, e3, e4, e5⟩
  | @pair x' u v s' t' hθ hu hv ih1 ih2 =>
    intro a b x sa sb y hw hs hl hy
    rcases a with _ | ⟨p, a⟩
    · rcases sa with _ | ⟨q, sa⟩
      · injection hs with h1 h2
        injection hw with h3 h4
        subst h3
        exact Or.inl ⟨u, v, s', t', .cl, h4.symm, h2.symm, by simp, hθ, hu⟩
      · simp at hl
    rcases sa with _ | ⟨q, sa⟩
    · simp at hl
    injection hw with h1 hw
    injection hs with h2 hs
    subst h1; subst h2
    rcases split_pair hw hs (by simpa using hl) hu.length_eq with
      ⟨a', s'', rfl, rfl, hq, hqs, hne⟩ | ⟨b', t'', hb, ht, rfl, rfl, hl2⟩
    · rcases a' with _ | ⟨r, a'⟩
      · exact absurd rfl hne
      have hlen := hu.length_eq
      rcases s'' with _ | ⟨r', s''⟩
      · simp at hlen hl; omega
      injection hq with f1 f2
      injection hqs with f3 f4
      subst f1; subst f2; subst f3; subst f4
      rcases ih1 rfl rfl (by simpa using hl) hy with
        ⟨b₁, b₂, t₁, t₂, z, e1, e2, e3, e4, e5⟩ | ⟨b₁, b₂, t₁, t₂, z, e1, e2, e3, e4, e5⟩
      · exact Or.inl ⟨b₁, _, t₁, _, z, by rw [e1]; simp; rfl, by rw [e2]; simp; rfl, e3, e4, e5⟩
      · exact Or.inr ⟨_ :: b₁, b₂, _ :: t₁, t₂, z, by rw [e1]; rfl, by rw [e2]; rfl, e3, e4, e5⟩
    · rcases b' with _ | ⟨r, b'⟩
      · obtain rfl : t'' = [] := List.length_eq_zero_iff.1 (by simpa using hl2.symm)
        injection hb with f1 f2
        subst f1
        exact Or.inr ⟨[], u, [], s', .op, by simp, by simp, by simp, hθ, hu⟩
      · rcases t'' with _ | ⟨r', t''⟩
        · simp at hl2
        injection hb with f1 f2
        injection ht with f3 f4
        subst f1; subst f3
        rcases ih2 f2 f4 (by simpa using hl2) hy with
          ⟨b₁, b₂, t₁, t₂, z, e1, e2, e3, e4, e5⟩ | ⟨b₁, b₂, t₁, t₂, z, e1, e2, e3, e4, e5⟩
        · exact Or.inl ⟨b₁, b₂, t₁, t₂, z, e1, e2, e3, e4, e5⟩
        · refine Or.inr ⟨x' :: (u ++ x'.comp :: b₁), b₂, .op :: (s' ++ .cl :: t₁), t₂, z,
            by rw [e1]; simp, by rw [e2]; simp, e3, e4, e5⟩

theorem val_one : val [] = 1 := rfl

theorem val_single (x : Nucleotide) : val [x] = g x := rfl

theorem PathAt.next_ne {av : List Nucleotide} {p q : List Nucleotide} {ps qs : List Br}
    {y : Nucleotide} {z : Br} (h : PathAt av p (y :: q) ps (z :: qs)) (hp : prod p ps = 1)
    (hz : z ≠ .dot) : y ∉ av := by
  obtain ⟨st, h1, h2, _, h4⟩ := h
  exact h4 (h1.inj Rd.nil (by rw [← h2, hp]; rfl)) y q z qs rfl rfl hz

theorem PathAt.ne_single {av : List Nucleotide} {p q : List Nucleotide} {ps qs : List Br}
    {x : Nucleotide} (h : PathAt av p q ps qs) (hp : prod p ps = g x) : x ∉ av := by
  obtain ⟨st, h1, h2, h3, _⟩ := h
  have : st = [x] := h1.inj (Rd.single x) (by rw [← h2, hp]; rfl)
  exact h3 x [] this

/-- Split of the pattern of a paired site. -/
theorem pat_split {s : List Br} {p q : List Bool} (h : pat s = p ++ false :: q) :
    ∃ s₁ z s₂, s = s₁ ++ z :: s₂ ∧ pat s₁ = p ∧ z ≠ .dot ∧ pat s₂ = q := by
  unfold pat at h
  obtain ⟨s₁, s', rfl, h1, h2⟩ := List.map_eq_append_iff.1 h
  obtain ⟨z, s₂, rfl, h3, h4⟩ := List.map_eq_cons_iff.1 h2
  exact ⟨s₁, z, s₂, rfl, h1, by simpa using h3, h4⟩

/-- **Uniqueness.**  A saturated fold with the unpaired sites of a good target
is the target. -/
theorem unique_of_good {θ : ℕ} {b : Bool} (hb : b = true → 1 ≤ θ) {av : List Nucleotide} {F : FT}
    (h : Good b av F) : ∀ s, Full θ F.word s → pat s = pat F.str → s = F.str := by
  have aux : ∀ {x : Nucleotide} {c r : FT} {av : List Nucleotide},
      -- partner inside `c`
      (∀ p q ps qs, c.word = p ++ x.comp :: q → c.str = ps ++ qs → p.length = ps.length →
        prod p ps = 1 → θ ≤ p.length → (∃ z qs', qs = z :: qs' ∧ z ≠ .dot) → False) →
      -- partner inside `r`
      (∀ p q ps qs s₁, r.word = p ++ x.comp :: q → r.str = ps ++ qs → p.length = ps.length →
        prod p ps = g x → Full θ (c.word ++ x.comp :: p) s₁ →
        pat s₁ = pat (c.str ++ .cl :: ps) → (∃ z qs', qs = z :: qs' ∧ z ≠ .dot) → False) →
      (∀ s, Full θ c.word s → pat s = pat c.str → s = c.str) →
      (∀ s, Full θ r.word s → pat s = pat r.str → s = r.str) →
      ∀ s, Full θ (FT.node x c r).word s → pat s = pat (FT.node x c r).str →
        s = (FT.node x c r).str := by
    intro x c r av hin hout ihc ihr s hs hp
    simp only [FT.word, FT.str] at hs hp ⊢
    rcases hs.cons_inv with ⟨_, s', rfl, _⟩ | ⟨u, v, s₁, s₂, hw, rfl, hθ, hu, hv⟩
    · simp at hp
    simp only [pat_cons, List.cons.injEq, reduceCtorEq, decide_false, true_and, pat_append] at hp
    have hl1 := hu.length_eq
    rcases append_eq_cons (A := c.word) (B := x.comp :: r.word) (z := x.comp) hw with
      ⟨a, ha, hv'⟩ | ⟨b', hb', hu'⟩
    · exfalso
      have hlen : (pat s₁).length < (pat c.str).length := by
        have := congrArg List.length ha
        simp at this ⊢
        omega
      obtain ⟨z, hz⟩ : ∃ z, pat c.str = pat s₁ ++ false :: z := by
        rcases List.append_eq_append_iff.1 hp with ⟨a', h1, h2⟩ | ⟨c', h1, h2⟩
        · rcases a' with _ | ⟨q, a'⟩
          · rw [h1] at hlen; simp at hlen
          · injection h2 with h3 _
            subst h3
            exact ⟨a', h1⟩
        · rw [h1] at hlen; simp at hlen
      obtain ⟨t₁, z', t₂, h1, h2, h3, _⟩ := pat_split hz
      refine hin u a t₁ (z' :: t₂) ha h1 ?_ ?_ hθ ⟨z', t₂, rfl, h3⟩
      · have := congrArg List.length h2; simp at this; omega
      · rw [prod_congr _ _ _ h2]; exact hu.prod_eq
    · rcases b' with _ | ⟨y, b'⟩
      · simp only [List.append_nil] at hu'
        simp only [List.nil_append, List.cons.injEq, true_and] at hb'
        subst hu'; subst hb'
        have hp' := List.append_inj hp (by simp; omega)
        obtain rfl := ihc s₁ hu hp'.1
        obtain rfl := ihr s₂ hv (by
          have := hp'.2
          simpa using this)
        rfl
      · exfalso
        injection hb' with h1 h2
        subst h1; subst hu'
        -- the string of `r` splits at the partner
        obtain ⟨z, hz1, hz2⟩ : ∃ z, pat s₁ = pat c.str ++ false :: z ∧ pat r.str = z ++ false :: pat s₂ := by
          rcases List.append_eq_append_iff.1 hp with ⟨a', h3, h4⟩ | ⟨c', h3, h4⟩
          · have := congrArg List.length h3
            simp at this hl1
            omega
          · rcases c' with _ | ⟨q, c'⟩
            · have := congrArg List.length h3
              simp at this hl1
              omega
            · injection h4 with h5 h6
              subst h5
              exact ⟨c', h3, h6⟩
        obtain ⟨t₁, z', t₂, h5, h6, h7, _⟩ := pat_split hz2
        refine hout b' v t₁ (z' :: t₂) s₁ h2 h5 ?_ ?_ hu ?_ ?_
        · have e1 := congrArg List.length h6
          have e2 := congrArg List.length hz1
          simp at e1 e2 hl1
          omega
        · have e := hu.prod_eq
          obtain ⟨s₃, z₃, s₄, rfl, h8, h9, h10⟩ := pat_split hz1
          rw [prod_append _ _ _ _ (by have := congrArg List.length h8; simp at this; omega),
            prod_congr _ _ _ h8, FT.prod_eq, one_mul] at e
          simp only [prod, h9, ite_false, g_comp] at e
          rw [prod_congr b' t₁ s₄ (h6.trans h10.symm)]
          exact (inv_mul_eq_one.1 e).symm
        · simp [hz1, h6]
        · exact ⟨z', t₂, rfl, h7⟩
  have plain_in : ∀ {x : Nucleotide} {c : FT}, Good b [x.comp] c →
      ∀ p q ps qs, c.word = p ++ x.comp :: q → c.str = ps ++ qs → p.length = ps.length →
        prod p ps = 1 → θ ≤ p.length → (∃ z qs', qs = z :: qs' ∧ z ≠ .dot) → False := by
    rintro x c hc p q ps _ hw hs hl hp _ ⟨z, qs', rfl, hz⟩
    have := (path hc p (x.comp :: q) ps (z :: qs') hw hs hl).next_ne hp hz
    simp at this
  have plain_out : ∀ {x : Nucleotide} {c r : FT} {av : List Nucleotide}, Good b (x :: av) r →
      ∀ p q ps qs s₁, r.word = p ++ x.comp :: q → r.str = ps ++ qs → p.length = ps.length →
        prod p ps = g x → Full θ (c.word ++ x.comp :: p) s₁ →
        pat s₁ = pat (c.str ++ .cl :: ps) → (∃ z qs', qs = z :: qs' ∧ z ≠ .dot) → False := by
    intro x c r av hr p q ps qs s₁ hw hs hl hp _ _ _
    have := (path hr p (x.comp :: q) ps qs hw hs hl).ne_single hp
    simp at this
  have leaf : ∀ k s, Full θ (FT.dots k .nil).word s → pat s = pat (FT.dots k .nil).str →
      s = (FT.dots k .nil).str := by
    intro k s hs hp
    simp only [FT.word_dots, FT.str_dots, FT.word, FT.str, List.append_nil] at hs hp ⊢
    have : pat s = List.replicate k true ++ [] := by rw [hp]; simp [pat]
    obtain ⟨s', rfl, h1, _⟩ := Full.dots_cons k (w := []) (by simpa using hs) this
    rw [h1.nil_inv]; simp
  induction h with
  | nil av => intro s hs _; exact hs.nil_inv
  | @dot av r _ ih =>
    intro s hs hp
    simp only [FT.word, FT.str] at hs hp ⊢
    obtain ⟨s', rfl, h1, h2⟩ := Full.dots_cons 1 (w := r.word) (by simpa using hs)
      (t := pat r.str) (by simpa using hp)
    rw [ih s' h1 h2]; simp
  | @node av x c r hx hc hr ih1 ih2 =>
    exact aux (av := av) (plain_in hc) (plain_out hr) ih1 ih2
  | @first av x k c r hbt hx hc hr ih1 ih2 =>
    have hθ1 := hb hbt
    have hleafg : Good b [x.comp.comp] (.dots k .nil) := (Good.nil _).dots k
    refine aux (av := av) ?_ (plain_out hr)
      (aux (av := []) (plain_in hleafg) (plain_out (av := []) hc) (leaf k) ih1) ih2
    intro p q ps qs hw hs hl hp hθp hqs
    rcases p with _ | ⟨y, p⟩
    · simp at hθp; omega
    rcases ps with _ | ⟨z, ps⟩
    · simp at hl
    simp only [FT.word, FT.str, List.cons_append] at hw hs
    injection hw with h1 hw
    injection hs with h2 hs
    subst h1; subst h2
    have hne : ∀ y : Nucleotide, g y ≠ 1 := by
      intro y h
      have := (Rd.single y).inj Rd.nil h
      simp at this
    have hl1 : p.length = ps.length := by simpa using hl
    rcases split_pair hw hs hl1 (by simp) with
      ⟨a', s', _, hs', _, _, _⟩ | ⟨b', t', hb', ht, rfl, rfl, hl2⟩
    · have : prod p ps = 1 := path_dots k (by simpa [FT.str] using hs')
      simp [prod, this] at hp
      exact hne _ hp
    · rcases b' with _ | ⟨y, b'⟩
      · obtain rfl : t' = [] := List.length_eq_zero_iff.1 (by simpa using hl2.symm)
        simp only [List.append_nil, prod, reduceCtorEq, ite_false, FT.prod_eq, mul_one] at hp
        exact hne _ hp
      · rcases t' with _ | ⟨z, t'⟩
        · simp at hl2
        injection hb' with h1 hb'
        injection ht with h2 ht
        subst h1; subst h2
        simp only [prod, reduceCtorEq, ite_false] at hp
        rw [prod_append _ _ _ _ (by simp), FT.prod_eq] at hp
        simp only [prod, reduceCtorEq, ite_false, g_comp, one_mul, mul_inv_cancel_left] at hp
        obtain ⟨z, qs', rfl, hz⟩ := hqs
        have := (path hc b' (x.comp :: q) t' (z :: qs') hb' ht (by simpa using hl2)).next_ne hp hz
        simp at this
  | @hl av x k c r hbt hx hc hr ih1 ih2 =>
    have hθ1 := hb hbt
    have hleafg : Good b [x.comp] (.dots k .nil) := (Good.nil _).dots k
    refine aux (av := av) (plain_in hleafg) ?_ (leaf k)
      (aux (av := av) (plain_in hc) (plain_out hr) ih1 ih2)
    intro p q ps qs s₁ hw hs hl hp hfull hpat hqs
    simp only [FT.word_dots, FT.word, List.append_nil, FT.str_dots, FT.str, pat_append,
      pat_cons] at hfull hpat
    obtain ⟨s', rfl, h1, h2⟩ := Full.dots_cons k (w := x.comp :: p) hfull
      (t := false :: pat ps) (by rw [hpat]; simp [pat])
    rcases h1.cons_inv with ⟨_, s'', rfl, _⟩ | ⟨u, v, s₂, s₃, rfl, rfl, hθu, hu, _⟩
    · simp at h2
    simp only [pat_cons, reduceCtorEq, decide_false, List.cons.injEq, true_and, pat_append] at h2
    obtain ⟨t₁, z, t₂, rfl, h3, hz, _⟩ := pat_split h2.symm
    rw [Nucleotide.comp_comp] at hw
    have hpu : prod u t₁ = 1 := by rw [prod_congr _ _ _ h3]; exact hu.prod_eq
    have hlu : u.length = t₁.length := by
      have := congrArg List.length h3
      have := hu.length_eq
      simp at *
      omega
    rcases u with _ | ⟨y, u⟩
    · simp at hθu; omega
    rcases t₁ with _ | ⟨z₁, t₁⟩
    · simp at hlu
    simp only [FT.word, FT.str, List.cons_append, List.append_assoc] at hw hs
    injection hw with e1 hw
    injection hs with e2 hs
    subst e1; subst e2
    have hlu' : u.length = t₁.length := by simpa using hlu
    rcases split_pair hw hs hlu' (by simp) with
      ⟨a', s', ha, hs', _, _, _⟩ | ⟨b', t', hb', ht, rfl, rfl, hl2⟩
    · obtain ⟨st, h5, h6, h7, _⟩ := path hc u a' t₁ s' ha hs' hlu'
      have h8 : Rd (x :: st) := h5.cons fun y st' h => by simpa using h7 y st' h
      have : (x :: st) = [] := h8.inj Rd.nil (by
        rw [val_cons, ← h6, val_one]
        simpa [prod] using hpu)
      simp at this
    · rcases b' with _ | ⟨y, b'⟩
      · obtain rfl : t' = [] := List.length_eq_zero_iff.1 (by simpa using hl2.symm)
        simp only [List.append_nil, prod, reduceCtorEq, ite_false, FT.prod_eq, mul_one] at hpu
        have := (Rd.single x).inj Rd.nil hpu
        simp at this
      · rcases t' with _ | ⟨z', t'⟩
        · simp at hl2
        injection hb' with e1 hb'
        injection ht with e2 ht
        subst e1; subst e2
        simp only [prod, reduceCtorEq, ite_false] at hpu
        rw [prod_append _ _ _ _ (by simp), FT.prod_eq] at hpu
        simp only [prod, reduceCtorEq, ite_false, g_comp, one_mul, mul_inv_cancel_left] at hpu
        have := (path hr b' _ t' _ hb' ht (by simpa using hl2)).next_ne hpu hz
        simp at this
  | @lh av x k c r hbt hx hc hr ih1 ih2 =>
    have hθ1 := hb hbt
    have hleafg : Good b [x.comp] (.dots k .nil) := (Good.nil _).dots k
    refine aux (av := av) (plain_in hc) ?_ ih1
      (aux (av := av) (plain_in hleafg) (plain_out hr) (leaf k) ih2)
    rintro p q ps _ s₁ hw hs hl hp hfull hpat ⟨z, qs, rfl, hz⟩
    rcases p with _ | ⟨y, p⟩
    · simp only [prod_nil] at hp
      have := (Rd.single x).inj Rd.nil hp.symm
      simp at this
    rcases ps with _ | ⟨z₁, ps⟩
    · simp at hl
    simp only [FT.word, FT.str, List.cons_append] at hw hs
    injection hw with e1 hw
    injection hs with e2 hs
    subst e1; subst e2
    have hl1 : p.length = ps.length := by simpa using hl
    rcases split_pair hw hs hl1 (by simp) with
      ⟨a', s', _, hs', _, hqs, hne⟩ | ⟨b', t', hb', ht, rfl, rfl, hl2⟩
    · rcases s' with _ | ⟨z', s'⟩
      · simp only [FT.str_dots, FT.str, List.append_nil] at hs'
        rename_i ha _
        have e1 := congrArg List.length hs'
        have e2 := congrArg List.length ha
        simp [FT.word] at e1 e2
        exact hne (List.length_eq_zero_iff.1 (by omega))
      · injection hqs with e1 _
        subst e1
        have : z ∈ List.replicate k Br.dot := by
          have h4 : (FT.dots k .nil).str = List.replicate k Br.dot := by simp [FT.str]
          rw [← h4, hs']; simp
        exact hz (List.eq_of_mem_replicate this)
    · rcases b' with _ | ⟨y, b'⟩
      · obtain rfl : t' = [] := List.length_eq_zero_iff.1 (by simpa using hl2.symm)
        simp only [List.append_nil] at hfull hpat
        -- the critical case
        have hpat' : pat s₁ = pat (c.str ++ [.cl]) ++ false :: List.replicate k true := by
          rw [hpat]; simp [pat, FT.str]
        obtain ⟨sa, z₂, sb, rfl, h3, hz2, h4⟩ := pat_split hpat'
        have hlsa : (c.word ++ [x.comp]).length = sa.length := by
          have := congrArg List.length h3
          simp at this ⊢
          omega
        rcases hfull.partner (a := c.word ++ [x.comp]) (b := (FT.dots k .nil).word) (x := x)
          (by simp) rfl hlsa hz2 with
          ⟨b₁, b₂, t₁, t₂, z₃, _, rfl, hz3, _⟩ | ⟨a₁, a₂, t₁, t₂, z₃, ha, rfl, hz3, hθa, ha2⟩
        · have : false ∈ List.replicate k true := by
            rw [← h4]; simp [hz3]
          simp at this
        · have hl3 := ha2.length_eq
          rcases List.eq_nil_or_concat a₂ with rfl | ⟨a₃, y, rfl⟩
          · simp at hθa; omega
          have ha' : c.word ++ [x.comp] = (a₁ ++ x.comp :: a₃) ++ [y] := by simpa using ha
          obtain ⟨ha4, _⟩ := List.append_inj' ha' rfl
          have hl5 : a₁.length = t₁.length := by
            have e1 := congrArg List.length ha
            simp at e1 hlsa hl3
            omega
          have hprod : prod (c.word ++ [x.comp]) (t₁ ++ z₃ :: t₂) = g x.comp := by
            rw [prod_congr _ _ _ h3, prod_append _ _ _ _ (by simp), FT.prod_eq]
            simp [prod]
          rw [ha, prod_append _ _ _ _ hl5] at hprod
          simp only [prod, hz3, ite_false, ha2.prod_eq, mul_one] at hprod
          have hone : prod a₁ t₁ = 1 := by simpa using hprod
          -- compare with the string of `c`
          have h5 : pat c.str ++ [false] = pat t₁ ++ false :: pat t₂ := by
            have := h3; simpa [hz3] using this.symm
          rcases List.eq_nil_or_concat t₂ with rfl | ⟨t₃, y', rfl⟩
          · simp at hl3
          have h6 : pat c.str ++ [false] = (pat t₁ ++ false :: pat t₃) ++ [decide (y' = .dot)] := by
            simpa using h5
          obtain ⟨h7, _⟩ := List.append_inj' h6 rfl
          obtain ⟨t₄, z₄, t₅, h8, h9, hz4, _⟩ := pat_split h7
          have := (path hc a₁ (x.comp :: a₃) t₄ (z₄ :: t₅) ha4 h8 (by
            have := congrArg List.length h9
            simp at this; omega)).next_ne (by rw [prod_congr _ _ _ h9]; exact hone) hz4
          simp at this
      · rcases t' with _ | ⟨z', t'⟩
        · simp at hl2
        injection hb' with e1 hb'
        injection ht with e2 ht
        subst e1; subst e2
        simp only [prod, reduceCtorEq, ite_false] at hp
        rw [prod_append _ _ _ _ (by simp), FT.prod_eq] at hp
        simp only [prod, reduceCtorEq, ite_false, g_comp, one_mul, mul_inv_cancel_left] at hp
        have := (path hr b' _ t' _ hb' ht (by simpa using hl2)).ne_single hp
        simp at this

end RNAComplexity
