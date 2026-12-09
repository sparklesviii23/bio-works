import Complexity.FiniteWobble
import Complexity.Lines

/-!
# Local rigidity

From the finite window checks: in every design of a line target the clusters
carry one letter, lines are straight and belong to the other letter family, and
bridges belong to the family of the clusters.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

attribute [-simp] RNA.Nucleotide.comp

/-- A run of unpaired sites. -/
abbrev Ds (n : ℕ) : List Br := List.replicate n .dot

/-! ### Clusters -/

/-- A cluster with `k` sample letters `a`, separated by gaps of length `θ`. -/
inductive Clu (θ : ℕ) (a : Nucleotide) : ℕ → List Nucleotide → Prop
  | zero {v} : v.length = θ → Clu θ a 0 v
  | succ {k v c} : v.length = θ → Clu θ a k c → Clu θ a (k + 1) (v ++ a :: c)

/-- Length of a cluster with `k` samples. -/
def clen (θ k : ℕ) : ℕ := k * (θ + 1) + θ

theorem clen_succ (θ k : ℕ) : clen θ (k + 1) = θ + 1 + clen θ k := by unfold clen; ring

theorem Clu.length {θ : ℕ} {a : Nucleotide} {k : ℕ} {c : List Nucleotide} (h : Clu θ a k c) :
    c.length = clen θ k := by
  induction h with
  | zero h => simp [clen, h]
  | succ h _ ih => simp [clen_succ, h, ih]; omega

/-- The `i`-th sample letter. -/
def smp (θ : ℕ) (c : List Nucleotide) (i : ℕ) : Nucleotide := c.getD (i * (θ + 1) + θ) .A

theorem cut {θ k : ℕ} {c : List Nucleotide} (h : c.length = clen θ (k + 1)) :
    ∃ v c', c = v ++ smp θ c 0 :: c' ∧ v.length = θ ∧ c'.length = clen θ k ∧
      ∀ i, smp θ c (i + 1) = smp θ c' i := by
  rw [clen_succ] at h
  refine ⟨c.take θ, c.drop (θ + 1), ?_, by simp; omega, by simp; omega, ?_⟩
  · have h1 : θ < c.length := by omega
    have : smp θ c 0 = c[θ] := by simp [smp, h1]
    rw [this]
    simp
  · intro i
    simp only [smp, List.getD_eq_getElem?_getD, List.getElem?_drop]
    congr 2
    ring

theorem clu_of_smp {θ : ℕ} {a : Nucleotide} : ∀ {k : ℕ} {c : List Nucleotide},
    c.length = clen θ k → (∀ i < k, smp θ c i = a) → Clu θ a k c := by
  intro k
  induction k with
  | zero => intro c h _; exact .zero (by simpa [clen] using h)
  | succ k ih =>
    intro c h hs
    obtain ⟨v, c', h1, h2, h3, h4⟩ := cut h
    rw [h1, hs 0 (by omega)]
    exact .succ h2 (ih h3 fun i hi => by rw [← h4]; exact hs (i + 1) (by omega))

theorem Clu.smp_eq {θ : ℕ} {a : Nucleotide} {k : ℕ} {c : List Nucleotide} (h : Clu θ a k c) :
    ∀ i < k, smp θ c i = a := by
  induction h with
  | zero => intro i hi; omega
  | @succ k v c hv hc ih =>
    intro i hi
    rcases i with _ | i
    · simp [smp, ← hv]
    · rw [← ih i (by omega)]
      simp only [smp, List.getD_eq_getElem?_getD]
      rw [List.getElem?_append_right (by rw [hv]; nlinarith)]
      rw [show (i + 1) * (θ + 1) + θ - v.length = i * (θ + 1) + θ + 1 by rw [hv]; ring_nf; omega]
      simp

/-- One sample letter with the gaps around it. -/
theorem smp_split {θ : ℕ} : ∀ {k i : ℕ} {c : List Nucleotide}, c.length = clen θ k → i < k →
    ∃ v₀ v₁, c = v₀ ++ smp θ c i :: v₁ ∧ θ ≤ v₀.length ∧ θ ≤ v₁.length := by
  intro k
  induction k with
  | zero => intro i c _ hi; omega
  | succ k ih =>
    intro i c h hi
    obtain ⟨v, c', h1, h2, h3, h4⟩ := cut h
    rcases i with _ | i
    · exact ⟨v, c', h1, h2.ge, by rw [h3]; unfold clen; omega⟩
    · obtain ⟨v₀, v₁, e1, e2, e3⟩ := ih (i := i) h3 (by omega)
      refine ⟨v ++ smp θ c 0 :: v₀, v₁, ?_, by simp; omega, e3⟩
      rw [h4 i]
      conv_lhs => rw [h1, e1]
      simp

/-- Three sample letters with the gaps around them. -/
theorem smp_split3 {θ k t : ℕ} {c : List Nucleotide} (h : c.length = clen θ k) (ht : 2 ≤ t)
    (htk : t < k) : ∃ v₀ v₁ v₂ v₃, c = v₀ ++ smp θ c 0 :: (v₁ ++ smp θ c 1 :: (v₂ ++
      smp θ c t :: v₃)) ∧ θ ≤ v₀.length ∧ θ ≤ v₁.length ∧ θ ≤ v₂.length ∧ θ ≤ v₃.length := by
  obtain ⟨k, rfl⟩ : ∃ k', k = k' + 2 := ⟨k - 2, by omega⟩
  obtain ⟨t, rfl⟩ : ∃ t', t = t' + 2 := ⟨t - 2, by omega⟩
  obtain ⟨v₀, c₁, a1, a2, a3, a4⟩ := cut h
  obtain ⟨v₁, c₂, b1, b2, b3, b4⟩ := cut a3
  obtain ⟨v₂, v₃, d1, d2, d3⟩ := smp_split b3 (i := t) (by omega)
  refine ⟨v₀, v₁, v₂, v₃, ?_, a2.ge, b2.ge, d2, d3⟩
  rw [a4 (t + 1), b4 t, a4 0]
  conv_lhs => rw [a1, b1, d1]

/-! ### Expansions of clusters and arcs -/

variable {m : Model}

theorem Ex.append {a : List Sym} {f : List Seg} {p : ℕ} (ha : Ex m a f p) :
    ∀ {a' f' p'}, Ex m a' f' p' → Ex m (a ++ a') (f ++ f') (p + p') := by
  induction ha with
  | nil => intro a' f' p' h; simpa using h
  | lt x _ ih => intro a' f' p' h; exact .lt x (ih h)
  | gap v hv _ ih => intro a' f' p' h; exact .gap v hv (ih h)
  | blk hv _ ih => intro a' f' p' h; rw [Nat.add_assoc]; exact .blk hv (ih h)

/-- An expansion of a piece of a window with a given word and string. -/
def Pc (m : Model) (w : List Sym) (T : List Br) (v : List Nucleotide) (t : List Br) : Prop :=
  ∃ e b, Ex m w e b ∧ ws e = v ∧ T.length = e.length ∧ xs T e = t

theorem Pc.append {w w' : List Sym} {T T' : List Br} {v v' : List Nucleotide} {t t' : List Br}
    (h : Pc m w T v t) (h' : Pc m w' T' v' t') : Pc m (w ++ w') (T ++ T') (v ++ v') (t ++ t') := by
  obtain ⟨e, b, h1, rfl, h3, rfl⟩ := h
  obtain ⟨e', b', h1', rfl, h3', rfl⟩ := h'
  exact ⟨e ++ e', b + b', h1.append h1', ws_append _ _, by simp [h3, h3'], xs_append _ _ _ _ h3⟩

theorem Pc.nil : Pc m [] [] [] [] := ⟨[], 0, .nil, rfl, rfl, rfl⟩

theorem Pc.lt (x : Nucleotide) (b : Br) : Pc m [.lt x] [b] [x] [b] :=
  ⟨[([x], [.dot])], 0, .lt x .nil, rfl, rfl, by cases b <;> rfl⟩

theorem Pc.cons (x : Nucleotide) (b : Br) {w : List Sym} {T : List Br} {v : List Nucleotide}
    {t : List Br} (h : Pc m w T v t) : Pc m (.lt x :: w) (b :: T) (x :: v) (b :: t) :=
  (Pc.lt x b).append h

theorem Pc.gap {v : List Nucleotide} (hv : m.θ ≤ v.length) : Pc m [.gap] [.dot] v (Ds v.length) :=
  ⟨_, 0, .gap v hv .nil, by simp [ws], rfl, by simp [xs]⟩

theorem Pc.blk {v : List Nucleotide} {t : List Br} {k : ℕ} (h : Fold m v t k) :
    Pc m [.blk] [.dot] v t :=
  ⟨_, _, .blk h .nil, by simp [ws], rfl, by simp [xs]⟩

theorem Pc.test {need : Bool} (hn : need = false → m.θ = 0) {w : List Sym} {T : RT}
    {v : List Nucleotide} {t : List Br} {T' : List Br} (h : Pc m w T' v t) (hT : T.str = T')
    (R : List RT) (hr : Rel m v t) : okW m.wt need T R w = true := by
  obtain ⟨e, b, h1, rfl, _, rfl⟩ := h
  subst hT
  exact Rel.okW hn R h1 hr

theorem Ds_split (v₀ v₁ : List Nucleotide) (a : Nucleotide) :
    Ds (v₀ ++ a :: v₁).length = Ds v₀.length ++ .dot :: Ds v₁.length := by
  simp [Ds, List.replicate_add, List.replicate_succ]

/-- A cluster seen through one sample. -/
theorem pc_one {k i : ℕ} {c : List Nucleotide} (hc : c.length = clen m.θ k) (hi : i < k) :
    Pc m [.gap, .lt (smp m.θ c i), .gap] [.dot, .dot, .dot] c (Ds c.length) := by
  obtain ⟨v₀, v₁, h1, h2, h3⟩ := smp_split hc hi
  generalize smp m.θ c i = a at *
  subst h1
  rw [Ds_split]
  exact (Pc.gap h2).append (.cons a .dot (Pc.gap h3))

/-- A cluster seen through three samples. -/
theorem pc_three {k t : ℕ} {c : List Nucleotide} (hc : c.length = clen m.θ k) (ht : 2 ≤ t)
    (htk : t < k) : Pc m [.gap, .lt (smp m.θ c 0), .gap, .lt (smp m.θ c 1), .gap,
      .lt (smp m.θ c t), .gap] (Ds 7) c (Ds c.length) := by
  obtain ⟨v₀, v₁, v₂, v₃, h1, h2, h3, h4, h5⟩ := smp_split3 hc ht htk
  generalize smp m.θ c 0 = a at *
  generalize smp m.θ c 1 = b at *
  generalize smp m.θ c t = d at *
  subst h1
  rw [Ds_split, Ds_split, Ds_split]
  exact (Pc.gap h2).append (.cons a .dot ((Pc.gap h3).append (.cons b .dot ((Pc.gap h4).append
    (.cons d .dot (Pc.gap h5))))))

theorem pc_clu {k : ℕ} (hk : 3 ≤ k) {a : Nucleotide} {c : List Nucleotide} (hc : Clu m.θ a k c) :
    Pc m [.gap, .lt a, .gap, .lt a, .gap, .lt a, .gap] (Ds 7) c (Ds c.length) := by
  have := pc_three (m := m) hc.length le_rfl (by omega : 2 < k)
  rwa [hc.smp_eq 0 (by omega), hc.smp_eq 1 (by omega), hc.smp_eq 2 (by omega)] at this

theorem pc_clu1 {k : ℕ} (hk : 1 ≤ k) {a : Nucleotide} {c : List Nucleotide} (hc : Clu m.θ a k c) :
    Pc m [.gap, .lt a, .gap] [.dot, .dot, .dot] c (Ds c.length) := by
  have := pc_one (m := m) hc.length (by omega : 0 < k)
  rwa [hc.smp_eq 0 (by omega)] at this

/-- An arc with a cluster and a folded block inside. -/
def Prt (m : Model) (k : ℕ) (p : Nucleotide × Nucleotide) (w : List Nucleotide) (t : List Br) : Prop :=
  ∃ c v tv kv, w = p.1 :: ((c ++ v) ++ [p.1.comp]) ∧ t = .op :: ((Ds c.length ++ tv) ++ [.cl]) ∧
    Clu m.θ p.2 k c ∧ Fold m v tv kv

/-- String of `pt`. -/
def H10 : List Br := [.op, .dot, .dot, .dot, .dot, .dot, .dot, .dot, .dot, .cl]

theorem pc_prt {k : ℕ} (hk : 3 ≤ k) {p : Nucleotide × Nucleotide} {w : List Nucleotide}
    {t : List Br} (h : Prt m k p w t) : Pc m (pt p) H10 w t := by
  obtain ⟨c, v, tv, kv, rfl, rfl, h1, h2⟩ := h
  exact .cons p.1 .op (((pc_clu hk h1).append (Pc.blk h2)).append (Pc.lt p.1.comp .cl))

theorem Prt.empty {k : ℕ} {p : Nucleotide × Nucleotide} {c : List Nucleotide}
    (h : Clu m.θ p.2 k c) : Prt m k p (p.1 :: (c ++ [p.1.comp])) (.op :: (Ds c.length ++ [.cl])) :=
  ⟨c, [], [], 0, by simp, by simp, h, .nil⟩

end RNAComplexity
