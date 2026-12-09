import Complexity.Immersion

/-!
# Line targets

A line is a stack of arcs.  The face inside each arc carries either a cluster
of unpaired sites (`dot`) or a bridge (`br`).  A bridge is a single arc whose
face starts two further lines.  Labels: every line runs in direction `C` or
`G`, every bridge opens with `A` or `U`, all unpaired sites carry `A`.

`Par` contains the cluster sizes and says whether filler hairpins separate the
arcs at branching faces (needed when `θ ≥ 1`).
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

attribute [-simp] RNA.Nucleotide.comp

/-- Cluster sizes and the filler flag. -/
structure Par where
  l : ℕ
  r : ℕ
  fill : Bool

/-- Unlabelled lines. -/
inductive Ln
  | nil
  | dot (R : Ln)
  | br (u d R : Ln)
  deriving DecidableEq

/-- Labelled lines.  `o = true` means that the bridge opens with `U`, and
`s = true` that its first line runs against the direction of the host line. -/
inductive LLn
  | nil
  | dot (R : LLn)
  | br (o s : Bool) (u d R : LLn)

namespace LLn

def erase : LLn → Ln
  | nil => .nil
  | dot R => .dot R.erase
  | br _ _ u d R => .br u.erase d.erase R.erase

/-- Size of the right cluster: the innermost face has only one cluster. -/
def rc (P : Par) : LLn → ℕ
  | nil => 0
  | _ => P.r

end LLn

/-- Opening letter of a bridge. -/
def bl (o : Bool) : Nucleotide := if o then .U else .A

/-- Direction of the first line of a bridge. -/
def dir (x : Nucleotide) (s : Bool) : Nucleotide := if s then x.comp else x

/-- A filler hairpin. -/
def hp (P : Par) (z : Nucleotide) (k : FT) : FT :=
  if P.fill then .node z (.dots P.l .nil) k else k

/-- The labelled forest of a line in direction `x`, followed by `k`. -/
def fr (P : Par) : Nucleotide → LLn → FT → FT
  | _, .nil, k => k
  | x, .dot R, k => .node x (.dots P.l (fr P x R (.dots (R.rc P) .nil))) k
  | x, .br o s u d R, k =>
    .node x (hp P x.comp (.node (bl o)
      (hp P (dir x s) (fr P (dir x s) u (fr P (dir x s).comp d (hp P (dir x s).comp .nil))))
      (hp P x (fr P x R .nil)))) k

/-- The complete labelled target: a cluster, then a line in direction `x`. -/
def whole (P : Par) (x : Nucleotide) (L : LLn) : FT := .dots P.l (fr P x L .nil)

/-- An unlabelled line with default labels. -/
def Ln.lab : Ln → LLn
  | .nil => .nil
  | .dot R => .dot R.lab
  | .br u d R => .br false false u.lab d.lab R.lab

theorem Ln.erase_lab (L : Ln) : L.lab.erase = L := by
  induction L with
  | nil => rfl
  | dot R ih => simp [Ln.lab, LLn.erase, ih]
  | br u d R ih1 ih2 ih3 => simp [Ln.lab, LLn.erase, ih1, ih2, ih3]

/-- The dot-bracket string of the target built on a line. -/
def tgt (P : Par) (L : Ln) : List Br := (whole P .C L.lab).str

theorem rc_congr (P : Par) {L L' : LLn} (h : L.erase = L'.erase) : L.rc P = L'.rc P := by
  cases L <;> cases L' <;> simp_all [LLn.erase, LLn.rc]

theorem hp_str (P : Par) {z z' : Nucleotide} {k k' : FT} (h : k.str = k'.str) :
    (hp P z k).str = (hp P z' k').str := by
  unfold hp; split <;> simp [FT.str, h]

/-- The string does not depend on the labels. -/
theorem fr_str (P : Par) : ∀ (L L' : LLn) (x x' : Nucleotide) (k k' : FT), L.erase = L'.erase →
    k.str = k'.str → (fr P x L k).str = (fr P x' L' k').str := by
  intro L
  induction L with
  | nil =>
    intro L' x x' k k' h hk
    cases L' <;> simp_all [LLn.erase, fr]
  | dot R ih =>
    intro L' x x' k k' h hk
    cases L' with
    | nil => simp [LLn.erase] at h
    | dot R' =>
      simp only [LLn.erase, Ln.dot.injEq] at h
      simp only [fr, FT.str, FT.str_dots, hk]
      rw [ih R' x x' _ (.dots (R'.rc P) .nil) h (by rw [rc_congr P h])]
    | br _ _ _ _ _ => simp [LLn.erase] at h
  | br o s u d R ih1 ih2 ih3 =>
    intro L' x x' k k' h hk
    cases L' with
    | nil => simp [LLn.erase] at h
    | dot R' => simp [LLn.erase] at h
    | br o' s' u' d' R' =>
      simp only [LLn.erase, Ln.br.injEq] at h
      simp only [fr]
      have e1 := hp_str P (z := x.comp) (z' := x'.comp)
        (k := .node (bl o) (hp P (dir x s) (fr P (dir x s) u (fr P (dir x s).comp d
          (hp P (dir x s).comp .nil)))) (hp P x (fr P x R .nil)))
        (k' := .node (bl o') (hp P (dir x' s') (fr P (dir x' s') u' (fr P (dir x' s').comp d'
          (hp P (dir x' s').comp .nil)))) (hp P x' (fr P x' R' .nil))) (by
          simp only [FT.str]
          rw [hp_str P (z' := dir x' s') (ih1 u' (dir x s) (dir x' s') _ _ h.1
              (ih2 d' (dir x s).comp (dir x' s').comp _ _ h.2.1
                (hp_str P (z' := (dir x' s').comp) (k := .nil) (k' := .nil) rfl))),
            hp_str P (z' := x') (ih3 R' x x' .nil .nil h.2.2 rfl)])
      simp only [FT.str, e1, hk]

theorem whole_str (P : Par) (x : Nucleotide) (L : LLn) : (whole P x L).str = tgt P L.erase := by
  simp only [tgt, whole, FT.str_dots]
  rw [fr_str P L L.erase.lab x .C .nil .nil (Ln.erase_lab _).symm rfl]

/-! ### Goodness of labelled lines -/

/-- Vertical letters. -/
def Vert (x : Nucleotide) : Prop := x = .C ∨ x = .G

theorem Vert.comp {x : Nucleotide} (h : Vert x) : Vert x.comp := by
  rcases h with rfl | rfl <;> simp [Vert, Nucleotide.comp]

theorem Vert.dir {x : Nucleotide} (h : Vert x) (s : Bool) : Vert (dir x s) := by
  cases s <;> simp [RNAComplexity.dir, h, h.comp]

/-- Lines in which bridges are followed by a cluster and start with clusters. -/
inductive Alt : Ln → Prop
  | nil : Alt .nil
  | dot {R} : Alt R → Alt (.dot R)
  | br {u d R} : Alt (.dot u) → Alt (.dot d) → Alt (.dot R) → Alt (.br (.dot u) (.dot d) (.dot R))

theorem Alt.dot_inv {R : Ln} (h : Alt (.dot R)) : Alt R := by cases h; assumption

theorem comp_ne {x : Nucleotide} : x.comp ≠ x := Nucleotide.comp_ne_self x

/-- The inside of an arc with a cluster. -/
def inner (P : Par) (x : Nucleotide) (R : LLn) : FT := .dots P.l (fr P x R (.dots (R.rc P) .nil))

theorem fr_dot (P : Par) (x : Nucleotide) (R : LLn) (k : FT) :
    fr P x (.dot R) k = .node x (inner P x R) k := rfl

/-- The forest of an alternating line is good. -/
theorem good_fr_aux (P : Par) : ∀ (L : LLn), Alt L.erase →
    (∀ (x : Nucleotide), Vert x → ∀ (av : List Nucleotide) (k : FT), (L ≠ .nil → x ∉ av) →
      (L ≠ .nil → Good P.fill (x :: av) k) → (L = .nil → Good P.fill av k) →
      Good P.fill av (fr P x L k)) ∧
    (∀ R, L = .dot R → ∀ x, Vert x → Good P.fill [x.comp] (inner P x R)) := by
  intro L
  induction L with
  | nil => intro _; exact ⟨fun x _ av k _ _ h => by simpa [fr] using h rfl, by simp⟩
  | dot R ih =>
    intro hA
    simp only [LLn.erase] at hA
    have hin : ∀ x, Vert x → Good P.fill [x.comp] (inner P x R) := by
      intro x hx
      refine Good.dots ((ih hA.dot_inv).1 x hx _ _ (fun _ => by simpa using comp_ne.symm)
        (fun _ => (Good.nil _).dots _) (fun _ => (Good.nil _).dots _)) _
    refine ⟨fun x hx av k h1 h2 _ => ?_, fun R' h x hx => ?_⟩
    · rw [fr_dot]
      exact .node (h1 (by simp)) (hin x hx) (h2 (by simp))
    · injection h with h; subst h; exact hin x hx
  | br o s u d R ih1 ih2 ih3 =>
    intro hA
    refine ⟨fun x hx av k h1 h2 _ => ?_, by simp⟩
    simp only [LLn.erase] at hA
    have hx1 := h1 (by simp)
    have hk := h2 (by simp)
    cases u with
    | nil => simp [LLn.erase] at hA; cases hA
    | br _ _ _ _ _ => simp [LLn.erase] at hA; cases hA
    | dot u =>
    cases d with
    | nil => simp [LLn.erase] at hA; cases hA
    | br _ _ _ _ _ => simp [LLn.erase] at hA; cases hA
    | dot d =>
    cases R with
    | nil => simp [LLn.erase] at hA; cases hA
    | br _ _ _ _ _ => simp [LLn.erase] at hA; cases hA
    | dot R =>
    simp only [LLn.erase] at hA ih1 ih2 ih3
    cases hA with
    | br hu hd hR =>
    have iu := (ih1 hu).2 u rfl
    have id' := (ih2 hd).2 d rfl
    have iR := (ih3 hR).2 R rfl
    simp only [fr_dot, fr]
    generalize hy : dir x s = y
    have hyv : Vert y := hy ▸ hx.dir s
    have hbl : ∀ z, Vert z → bl o ≠ z ∧ z ≠ (bl o).comp ∧ z ≠ bl o := by
      intro z hz
      rcases hz with rfl | rfl <;> cases o <;> decide
    have n1 := hbl x hx
    have n2 := hbl x.comp hx.comp
    have n3 := hbl y hyv
    have n4 := hbl y.comp hyv.comp
    have c1 : y.comp ≠ y := comp_ne
    have c2 : x.comp ≠ x := comp_ne
    cases hf : P.fill
    · rw [hf] at iu id' iR hk
      simp only [hp, hf, Bool.false_eq_true, ite_false]
      refine .node hx1 (.node (by simpa using n2.1) (.node (by simpa using n3.2.1) (iu y hyv)
        (.node ?_ (id' y.comp hyv.comp) (.nil _))) (.node ?_ (iR x hx) (.nil _))) hk
      · simp [c1, n4.2.1]
      · simp [n1.2.2, c2.symm]
    · rw [hf] at iu id' iR hk
      simp only [hp, hf, ite_true]
      refine .first rfl hx1 (.node (by simpa using n2.1) (.hl rfl (by simpa using n3.2.1) (iu y hyv)
        (.lh rfl ?_ (id' y.comp hyv.comp) (.nil _))) (.hl rfl ?_ (iR x hx) (.nil _))) hk
      · simp [c1, n4.2.1]
      · simp [n1.2.2, c2.symm]

theorem good_whole (P : Par) (L : LLn) (hA : Alt L.erase) {x : Nucleotide} (hx : Vert x) :
    Good P.fill [] (whole P x L) :=
  Good.dots ((good_fr_aux P L hA).1 x hx [] .nil (by simp) (fun _ => .nil _) (fun _ => .nil _)) _

/-! ### Labelled targets are saturated folds -/

/-- All arcs enclose at least `θ` sites. -/
def Span (θ : ℕ) : FT → Prop
  | .nil => True
  | .dot r => Span θ r
  | .node _ c r => θ ≤ c.word.length ∧ Span θ c ∧ Span θ r

theorem FT.full {θ : ℕ} : ∀ (F : FT), Span θ F → Full θ F.word F.str
  | .nil, _ => .nil
  | .dot r, h => .dot (FT.full r h)
  | .node x c r, h => .pair x h.1 (FT.full c h.2.1) (FT.full r h.2.2)

theorem span_dots {θ k : ℕ} {r : FT} (h : Span θ r) : Span θ (.dots k r) := by
  induction k with
  | zero => exact h
  | succ k ih => exact ih

theorem span_hp {θ : ℕ} {P : Par} (hl : θ ≤ P.l) {z : Nucleotide} {k : FT} (h : Span θ k) :
    Span θ (hp P z k) := by
  unfold hp
  split
  · exact ⟨by simpa [FT.word] using hl, span_dots trivial, h⟩
  · exact h

theorem length_hp (P : Par) (z : Nucleotide) (k : FT) :
    k.word.length ≤ (hp P z k).word.length := by
  unfold hp
  split <;> simp [FT.word]; omega

theorem span_fr {θ : ℕ} {P : Par} (hl : θ ≤ P.l) : ∀ (L : LLn), Alt L.erase →
    ∀ (x : Nucleotide) (k : FT), Span θ k → Span θ (fr P x L k) := by
  intro L
  induction L with
  | nil => intro _ x k hk; exact hk
  | dot R ih =>
    intro hA x k hk
    simp only [LLn.erase] at hA
    refine ⟨?_, span_dots (ih hA.dot_inv x _ (span_dots trivial)), hk⟩
    simp
    omega
  | br o s u d R ih1 ih2 ih3 =>
    intro hA x k hk
    simp only [LLn.erase] at hA
    cases u with
    | nil => simp [LLn.erase] at hA; cases hA
    | br _ _ _ _ _ => simp [LLn.erase] at hA; cases hA
    | dot u =>
    cases d with
    | nil => simp [LLn.erase] at hA; cases hA
    | br _ _ _ _ _ => simp [LLn.erase] at hA; cases hA
    | dot d =>
    cases R with
    | nil => simp [LLn.erase] at hA; cases hA
    | br _ _ _ _ _ => simp [LLn.erase] at hA; cases hA
    | dot R =>
    simp only [LLn.erase] at hA ih1 ih2 ih3
    cases hA with
    | br hu hd hR =>
    show Span θ (.node x (hp P x.comp (.node (bl o) (hp P (dir x s) (fr P (dir x s) (.dot u)
      (fr P (dir x s).comp (.dot d) (hp P (dir x s).comp .nil)))) (hp P x (fr P x (.dot R) .nil)))) k)
    generalize dir x s = y
    have lin : ∀ z S k, θ ≤ (fr P z (.dot S) k).word.length := by
      intro z S k; simp [fr, FT.word]; omega
    refine ⟨?_, span_hp hl ⟨?_, span_hp hl (ih1 hu y _ (ih2 hd _ _ (span_hp hl trivial))),
      span_hp hl (ih3 hR x _ trivial)⟩, hk⟩
    · refine le_trans ?_ (length_hp _ _ _)
      rw [FT.word]
      simp only [List.length_cons, List.length_append]
      have := lin x R .nil
      have h2 := length_hp P x (fr P x (.dot R) .nil)
      omega
    · exact le_trans (lin y u _) (length_hp _ _ _)

theorem full_whole {θ : ℕ} {P : Par} (hl : θ ≤ P.l) (L : LLn) (hA : Alt L.erase) (x : Nucleotide) :
    Full θ (whole P x L).word (whole P x L).str :=
  FT.full _ (span_dots (span_fr hl L hA x _ trivial))

end RNAComplexity
