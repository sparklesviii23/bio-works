import Complexity.Trim
import Complexity.Trace

/-!
# The long-range swap

Two bridges on one spine *see* each other when the line of the lower bridge
that runs upwards has a cluster at the level of the upper bridge, and the line
of the upper bridge that runs downwards has a cluster at the level of the lower
one.  If they also have the same orientation, then both letters `U` can be
re-paired with letters of these clusters, and all `C`--`G` pairs on the way can
be re-paired as well.  The result is a second saturated fold.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

attribute [-simp] RNA.Nucleotide.comp

/-- The word has a saturated fold. -/
def FE (θ : ℕ) (w : List Nucleotide) : Prop := ∃ s, Full θ w s

variable {θ : ℕ}

theorem FE.nil : FE θ [] := ⟨[], .nil⟩
theorem FE.append {u v : List Nucleotide} (h : FE θ u) (h' : FE θ v) : FE θ (u ++ v) := by
  obtain ⟨s, h⟩ := h; obtain ⟨t, h'⟩ := h'; exact ⟨_, h.append h'⟩
theorem FE.wrap (x : Nucleotide) {u : List Nucleotide} (hl : θ ≤ u.length) (h : FE θ u) :
    FE θ (x :: (u ++ [x.comp])) := by
  obtain ⟨s, h⟩ := h; exact ⟨_, h.wrap x hl⟩
theorem FE.as (n : ℕ) : FE θ (List.replicate n .A) := ⟨_, Full.dots n⟩

/-- `n` letters `x`, each preceded by a folded piece. -/
inductive Sd (θ : ℕ) (x : Nucleotide) : ℕ → List Nucleotide → Prop
  | nil : Sd θ x 0 []
  | cons {n u α} : FE θ u → Sd θ x n α → Sd θ x (n + 1) (u ++ x :: α)

/-- `n` letters `x`, each followed by a folded piece. -/
inductive Sr (θ : ℕ) (x : Nucleotide) : ℕ → List Nucleotide → Prop
  | nil : Sr θ x 0 []
  | snoc {n u α} : FE θ u → Sr θ x n α → Sr θ x (n + 1) (α ++ x :: u)

theorem zip_fold {x : Nucleotide} {n : ℕ} {α : List Nucleotide} (h : Sd θ x n α) :
    ∀ {β mid}, Sr θ x.comp n β → FE θ mid → θ ≤ mid.length → FE θ (α ++ (mid ++ β)) := by
  induction h with
  | nil => intro β mid h' hm _; cases h'; simpa using hm
  | @cons n u α hu _ ih =>
    intro β mid h' hm hl
    cases h' with
    | @snoc _ v β hv h' =>
    have := ih h' hm hl
    have h2 := hu.append ((this.wrap x (by simp; omega)).append hv)
    simpa using h2

theorem Sd.pre {x : Nucleotide} {n : ℕ} {α u : List Nucleotide} (hu : FE θ u)
    (h : Sd θ x (n + 1) α) : Sd θ x (n + 1) (u ++ α) := by
  cases h with
  | cons hv h => rw [← List.append_assoc]; exact .cons (hu.append hv) h

theorem Sr.post {x : Nucleotide} {n : ℕ} {α u : List Nucleotide} (hu : FE θ u)
    (h : Sr θ x (n + 1) α) : Sr θ x (n + 1) (α ++ u) := by
  cases h with
  | snoc hv h =>
    rw [List.append_assoc, List.cons_append]; exact .snoc (hv.append hu) h

theorem Sd.rep (x : Nucleotide) (n : ℕ) : Sd θ x n (List.replicate n x) := by
  induction n with
  | zero => exact .nil
  | succ n ih => simpa [List.replicate_succ] using Sd.cons FE.nil ih

theorem Sr.rep (x : Nucleotide) (n : ℕ) : Sr θ x n (List.replicate n x) := by
  induction n with
  | zero => exact .nil
  | succ n ih => simpa [List.replicate_succ'] using Sr.snoc FE.nil ih

/-! ### Cells and prefixes of lines -/

/-- One entry of a labelled line. -/
inductive Cell
  | dot
  | br (o s : Bool) (u d : LLn)

def app : List Cell → LLn → LLn
  | [], L => L
  | .dot :: S, L => .dot (app S L)
  | .br o s u d :: S, L => .br o s u d (app S L)

/-- The inside of a bridge. -/
def ins (P : Par) (y : Nucleotide) (u d : LLn) : List Nucleotide :=
  hw P y ++ (lw P y u ++ (lw P y.comp d ++ hw P y.comp))

/-- What follows the opening letter of an entry. -/
def itm (P : Par) (x : Nucleotide) : Cell → List Nucleotide
  | .dot => List.replicate P.l .A
  | .br o s u d => hw P x.comp ++ (bl o :: (ins P (dir x s) u d ++ (bl o).comp :: hw P x))

/-- Opening strand of a list of entries. -/
def opn (P : Par) (x : Nucleotide) : List Cell → List Nucleotide
  | [] => []
  | c :: S => x :: (itm P x c ++ opn P x S)

theorem lw_app {P : Par} (hr : P.r = 0) (x : Nucleotide) : ∀ (S : List Cell) (L : LLn),
    lw P x (app S L) = opn P x S ++ (lw P x L ++ List.replicate S.length x.comp) := by
  intro S
  induction S with
  | nil => intro L; simp [app, opn]
  | cons c S ih =>
    intro L
    have h0 : ∀ R : LLn, R.rc P = 0 := by intro R; cases R <;> simp [LLn.rc, hr]
    cases c with
    | dot => simp [app, lw_dot, opn, itm, ih, h0, List.replicate_succ']
    | br o s u d => simp [app, lw_br, opn, itm, ins, ih, List.replicate_succ']

section

variable {P : Par}

theorem FE.hw (hl : θ ≤ P.l) (z : Nucleotide) : FE θ (hw P z) := by
  unfold RNAComplexity.hw; split
  · exact (FE.as _).wrap z (by simpa using hl)
  · exact .nil

theorem FE.lw (hl : θ ≤ P.l) {L : LLn} (hA : Alt L.erase) (x : Nucleotide) : FE θ (lw P x L) :=
  ⟨_, FT.full _ (span_fr hl L hA x .nil trivial)⟩

theorem Alt.br_inv {u d R : Ln} (h : Alt (.br u d R)) : Alt u ∧ Alt d ∧ Alt R ∧
    (∃ u', u = .dot u') ∧ (∃ d', d = .dot d') := by
  cases h with
  | br h1 h2 h3 => exact ⟨h1, h2, h3, ⟨_, rfl⟩, ⟨_, rfl⟩⟩

theorem alt_app : ∀ (S : List Cell) {L : LLn}, Alt (app S L).erase → Alt L.erase := by
  intro S
  induction S with
  | nil => intro L h; exact h
  | cons c S ih =>
    intro L h
    cases c with
    | dot => exact ih (show Alt (Ln.dot _) from h).dot_inv
    | br o s u d => exact ih (show Alt (Ln.br _ _ _) from h).br_inv.2.2.1

theorem lw_len {x : Nucleotide} {u : LLn} (h : ∃ u', u.erase = .dot u') : P.l ≤ (lw P x u).length := by
  obtain ⟨u', h⟩ := h
  cases u with
  | nil => simp [LLn.erase] at h
  | br _ _ _ _ _ => simp [LLn.erase] at h
  | dot R => rw [lw_dot]; simp; omega

theorem FE.ins (hl : θ ≤ P.l) {u d : LLn} (hu : Alt u.erase) (hd : Alt d.erase) (y : Nucleotide) :
    FE θ (ins P y u d) :=
  (FE.hw hl y).append ((FE.lw hl hu y).append ((FE.lw hl hd y.comp).append (FE.hw hl y.comp)))

theorem FE.itm (hl : θ ≤ P.l) (x : Nucleotide) : ∀ (S : List Cell) {L : LLn},
    Alt (app S L).erase → ∀ c ∈ S, FE θ (itm P x c) := by
  intro S
  induction S with
  | nil => intro L _ c hc; simp at hc
  | cons c S ih =>
    intro L h c' hc'
    cases c with
    | dot =>
      have hA := (show Alt (Ln.dot _) from h).dot_inv
      rcases List.mem_cons.1 hc' with rfl | hc'
      · exact FE.as _
      · exact ih hA c' hc'
    | br o s u d =>
      have hA := (show Alt (Ln.br _ _ _) from h).br_inv
      rcases List.mem_cons.1 hc' with rfl | hc'
      · have h1 := (FE.ins hl hA.1 hA.2.1 (dir x s)).wrap (bl o) (by
          have := lw_len (P := P) (x := dir x s) hA.2.2.2.1
          simp only [RNAComplexity.ins, List.length_append]; omega)
        have := (FE.hw hl x.comp).append (h1.append (FE.hw hl x))
        simpa [RNAComplexity.itm] using this
      · exact ih hA.2.2.1 c' hc'

theorem Sr.front {x : Nucleotide} {n : ℕ} {α u : List Nucleotide} (hu : FE θ u)
    (h : Sr θ x n α) : Sr θ x (n + 1) (x :: (u ++ α)) := by
  induction h with
  | nil => simpa using Sr.snoc hu .nil
  | @snoc n v α hv _ ih =>
    have := Sr.snoc hv ih
    simpa using this

theorem opn_Sr {x : Nucleotide} : ∀ (S : List Cell), (∀ c ∈ S, FE θ (itm P x c)) →
    Sr θ x S.length (opn P x S) := by
  intro S
  induction S with
  | nil => intro _; exact .nil
  | cons c S ih =>
    intro h
    exact (ih fun c' hc' => h c' (by simp [hc'])).front (h c (by simp))

theorem opn_Sd {x : Nucleotide} : ∀ (S : List Cell), (∀ c ∈ S, FE θ (itm P x c)) →
    Sd θ x (S.length + 1) (opn P x S ++ [x]) := by
  intro S
  induction S with
  | nil => intro _; simpa [opn] using Sd.cons (x := x) FE.nil .nil
  | cons c S ih =>
    intro h
    have := Sd.cons (x := x) FE.nil ((ih fun c' hc' => h c' (by simp [hc'])).pre (h c (by simp)))
    simpa [opn] using this

/-- A bridge whose line in direction `z` has a cluster at offset `n + 1`. -/
theorem ins_cut (hr : P.r = 0) (hl : θ ≤ P.l) (hl1 : 1 ≤ P.l) {y : Nucleotide} {u d : LLn}
    (hu : Alt u.erase) (hd : Alt d.erase) (b : Bool) {S : List Cell} {Q : LLn}
    (h : (if b then u else d) = app S (.dot Q)) :
    ∃ a₀ q T, FE θ a₀ ∧ FE θ q ∧ FE θ T ∧
      (∀ c ∈ S, FE θ (itm P (if b then y else y.comp) c)) ∧
      ins P y u d = a₀ ++ ((opn P (if b then y else y.comp) S ++ [if b then y else y.comp]) ++
        .A :: (q ++ (List.replicate (S.length + 1) (if b then y else y.comp).comp ++ T))) := by
  obtain ⟨n, hn⟩ : ∃ n, P.l = n + 1 := ⟨P.l - 1, by omega⟩
  have h0 : Q.rc P = 0 := by cases Q <;> simp [LLn.rc, hr]
  have hQ : ∀ L : LLn, Alt L.erase → L = app S (.dot Q) → Alt Q.erase := by
    intro L hL e; subst e
    exact (show Alt (Ln.dot _) from alt_app S hL).dot_inv
  have hword : ∀ z, lw P z (app S (.dot Q)) = (opn P z S ++ [z]) ++ .A :: ((List.replicate n .A ++
      lw P z Q) ++ List.replicate (S.length + 1) z.comp) := by
    intro z
    rw [lw_app hr, lw_dot, h0, hn]
    simp [List.replicate_succ]
  cases b
  · simp only [Bool.false_eq_true, ite_false] at h ⊢
    refine ⟨hw P y ++ lw P y u, List.replicate n .A ++ lw P y.comp Q, hw P y.comp,
      (FE.hw hl _).append (FE.lw hl hu _), (FE.as _).append (FE.lw hl (hQ d hd h) _), FE.hw hl _,
      FE.itm hl _ S (h ▸ hd), ?_⟩
    rw [ins, h, hword]
    simp
  · simp only [ite_true] at h ⊢
    refine ⟨hw P y, List.replicate n .A ++ lw P y Q, lw P y.comp d ++ hw P y.comp,
      FE.hw hl _, (FE.as _).append (FE.lw hl (hQ u hu h) _), (FE.lw hl hd _).append (FE.hw hl _),
      FE.itm hl _ S (h ▸ hu), ?_⟩
    rw [ins, h, hword]
    simp

end

/-- The word of a spine with two marked bridges. -/
theorem word_two {P : Par} (hr : P.r = 0) (x : Nucleotide) (S₀ S₂ : List Cell) (S₃ : LLn)
    (o s o' s' : Bool) (u d u' d' : LLn) :
    (whole P x (app S₀ (.br o s u d (app S₂ (.br o' s' u' d' S₃))))).word =
      (List.replicate P.l .A ++ ((opn P x S₀ ++ [x]) ++ hw P x.comp)) ++
      (bl o :: (ins P (dir x s) u d ++ (bl o).comp :: (((hw P x ++ (opn P x S₂ ++ [x])) ++
        hw P x.comp) ++ (bl o' :: (ins P (dir x s') u' d' ++ (bl o').comp ::
        ((hw P x ++ lw P x S₃) ++ List.replicate (S₂.length + 1) x.comp)))))) ++
      List.replicate (S₀.length + 1) x.comp := by
  have : (whole P x (app S₀ (.br o s u d (app S₂ (.br o' s' u' d' S₃))))).word =
      List.replicate P.l .A ++ lw P x (app S₀ (.br o s u d (app S₂ (.br o' s' u' d' S₃)))) := by
    simp [whole, lw]
  rw [this, lw_app hr, lw_br, lw_app hr, lw_br]
  simp [ins, List.replicate_succ]

/-- The string of a target has no unpaired site at the letters of a bridge. -/
theorem NA.at {w : List Nucleotide} {t : List Br} (h : NA w t) {a b : List Nucleotide}
    {x : Nucleotide} (hw : w = a ++ x :: b) (hx : x ≠ .A) {ta tb : List Br} {y : Br}
    (ht : t = ta ++ y :: tb) (hl : a.length = ta.length) : y ≠ .dot := by
  subst hw; subst ht
  rw [NA_append _ _ _ _ hl] at h
  exact h.2.1 hx

theorem not_rel_of_two {m : Model} {ω : ℕ} (hω : 0 < ω) (hwc : ∀ x, m.wt x x.comp = ω)
    {w : List Nucleotide} {s t : List Br} (ht : Full 0 w t) (hs : Full m.θ w s) (hne : s ≠ t) :
    ¬ Rel m w t := by
  have key : ∀ {m : Model} {w s}, (∀ x, m.wt x x.comp = ω) → Full m.θ w s →
      Fold m w s (ω * heavy w) := by
    intro m w s hwc h
    induction h with
    | nil => exact .nil
    | dot _ ih => simpa [heavy, hv] using ih.dot .A
    | @pair x u v s t hθ _ _ ih1 ih2 =>
      have := Fold.pair x x.comp (by rw [hwc]; exact hω) hθ ih1 ih2
      convert this using 1
      rw [hwc]
      cases x <;> simp [heavy, hv, Nucleotide.comp] <;> ring
  rintro ⟨k, h1, h2⟩
  have e := h1.score_unique (key (m := m.noSpan) hwc ht)
  have := h2 s _ (key hwc hs) hne
  omega

/-- Insertion of one unpaired letter `A` gives a second fold. -/
theorem second_fold {w pre post : List Nucleotide} {t : List Br} (ht : Full 0 w t)
    (hw : w = pre ++ .A :: post) (h : FE θ (pre ++ post))
    (hpos : ∀ ta y tb, t = ta ++ y :: tb → pre.length = ta.length → y ≠ .dot) :
    ∃ s, Full θ w s ∧ s ≠ t := by
  obtain ⟨s, hs⟩ := h
  have hlen := hs.length_eq
  obtain ⟨sa, sb, rfl, hl⟩ : ∃ sa sb, s = sa ++ sb ∧ pre.length = sa.length := by
    refine ⟨s.take pre.length, s.drop pre.length, (List.take_append_drop _ _).symm, ?_⟩
    simp at hlen ⊢; omega
  have h1 := Full.insert (Full.dots (θ := θ) 1) hs rfl rfl hl
  refine ⟨sa ++ .dot :: sb, by subst hw; simpa using h1, ?_⟩
  intro e
  exact hpos sa .dot sb e.symm hl rfl

/-- **The swap.** -/
theorem no_swap {m : Model} {ω : ℕ} (hω : 0 < ω) (hwc : ∀ x, m.wt x x.comp = ω) {P : Par}
    (hr : P.r = 0) (hl1 : 1 ≤ P.l) (hl : m.θ ≤ P.l) (hf : m.θ = 0 ∨ P.fill = true)
    {x : Nucleotide} {S₀ S₂ : List Cell} {S₃ : LLn} {o s s' : Bool} {u d u' d' : LLn}
    (hA : Alt (app S₀ (.br o s u d (app S₂ (.br o s' u' d' S₃)))).erase)
    {Sk Sm : List Cell} {Qk Qm : LLn} (hk : (if s then d else u) = app Sk (.dot Qk))
    (hm : (if s' then u' else d') = app Sm (.dot Qm)) (lk : Sk.length = S₂.length)
    (lm : Sm.length = S₂.length) :
    ¬ Rel m (whole P x (app S₀ (.br o s u d (app S₂ (.br o s' u' d' S₃))))).word
      (whole P x (app S₀ (.br o s u d (app S₂ (.br o s' u' d' S₃))))).str := by
  have hA1 := (show Alt (Ln.br _ _ _) from alt_app S₀ hA).br_inv
  have hA2 := (show Alt (Ln.br _ _ _) from alt_app S₂ hA1.2.2.1).br_inv
  have hdir : ∀ b : Bool, (if b then (dir x b).comp else dir x b) = x := by
    intro b; cases b <;> simp [dir]
  -- cut the two blocks
  obtain ⟨a₀, q, T, fa, fq, fT, fSk, ek⟩ := ins_cut (θ := m.θ) (P := P) hr hl hl1 (y := dir x s)
    hA1.1 hA1.2.1 (!s) (S := Sk) (Q := Qk) (by cases s <;> simpa using hk)
  obtain ⟨b₀, q', T', fb, fq', fT', fSm, em⟩ := ins_cut (θ := m.θ) (P := P) hr hl hl1 (y := dir x s')
    hA2.1 hA2.2.1 s' (S := Sm) (Q := Qm) hm
  have d1 : (if (!s) then dir x s else (dir x s).comp) = x := by cases s <;> simp [dir]
  have d2 : (if s' then dir x s' else (dir x s').comp) = x.comp := by cases s' <;> simp [dir]
  rw [d1] at ek fSk
  rw [d2] at em fSm
  rw [lk] at ek
  rw [lm, Nucleotide.comp_comp] at em
  have fS0 := FE.itm (θ := m.θ) hl x S₀ hA
  have fS2 := FE.itm (θ := m.θ) hl x S₂ hA1.2.2.1
  have fS3 := FE.lw (θ := m.θ) hl hA2.2.2.1 x
  have fH := FE.hw (θ := m.θ) (P := P) hl
  -- a filler is long enough
  have lH : ∀ z, m.θ ≤ (hw P z).length := by
    intro z
    rcases hf with hf | hf
    · omega
    · simp [hw, hf]; omega
  set Δ := S₂.length + 1 with hΔ
  -- strands
  have αk : Sd m.θ x Δ (a₀ ++ (opn P x Sk ++ [x])) := by
    have := opn_Sd Sk fSk; rw [lk] at this; exact this.pre fa
  have αm : Sr m.θ x.comp Δ (opn P x.comp Sm ++ [x.comp]) := by
    have := Sr.snoc FE.nil (opn_Sr Sm fSm); rw [lm] at this; exact this
  have γk : Sd m.θ x.comp Δ (q ++ List.replicate Δ x.comp) := (Sd.rep x.comp Δ).pre fq
  have γm : Sd m.θ x Δ (q' ++ List.replicate Δ x) := (Sd.rep x Δ).pre fq'
  have ζ : Sr m.θ x.comp Δ (List.replicate Δ x.comp) := .rep _ _
  -- the context
  have hctx : ∀ mid, FE m.θ mid → FE m.θ ((List.replicate P.l .A ++ ((opn P x S₀ ++ [x]) ++
      hw P x.comp)) ++ mid ++ List.replicate (S₀.length + 1) x.comp) := by
    intro mid hmid
    have := (FE.as (θ := m.θ) P.l).append (zip_fold (opn_Sd S₀ fS0) (Sr.rep x.comp (S₀.length + 1))
      ((fH x.comp).append hmid) (by have := lH x.comp; simp; omega))
    simpa using this
  have hT : ∀ o : Bool, Full 0 (whole P x (app S₀ (.br o s u d (app S₂ (.br o s' u' d' S₃))))).word
      (whole P x (app S₀ (.br o s u d (app S₂ (.br o s' u' d' S₃))))).str := by
    intro o'
    refine full_whole (Nat.zero_le _) _ ?_ x
    have : ∀ o₁ o₂ (S : List Cell) (L : LLn) (u d : LLn) (s : Bool),
        (app S (.br o₁ s u d L)).erase = (app S (.br o₂ s u d L)).erase := by
      intro o₁ o₂ S L u d s
      induction S with
      | nil => rfl
      | cons c S ih => cases c <;> simp [app, LLn.erase, ih]
    have key : ∀ (S : List Cell) (L L' : LLn), L.erase = L'.erase →
        (app S L).erase = (app S L').erase := by
      intro S L L' h
      induction S with
      | nil => exact h
      | cons c S ih => cases c <;> simp [app, LLn.erase, ih]
    rw [key S₀ _ (.br o s u d (app S₂ (.br o s' u' d' S₃))) (by
      simp only [LLn.erase]; rw [this o' o S₂ S₃ u' d' s'])]
    exact hA
  have hstr : ∀ o₁ o₂ : Bool, (whole P x (app S₀ (.br o₁ s u d (app S₂ (.br o₁ s' u' d' S₃))))).str =
      (whole P x (app S₀ (.br o₂ s u d (app S₂ (.br o₂ s' u' d' S₃))))).str := by
    intro o₁ o₂
    rw [whole_str, whole_str]
    congr 1
    have key : ∀ (S : List Cell) (L L' : LLn), L.erase = L'.erase →
        (app S L).erase = (app S L').erase := by
      intro S L L' h
      induction S with
      | nil => exact h
      | cons c S ih => cases c <;> simp [app, LLn.erase, ih]
    apply key
    simp only [LLn.erase]
    rw [key S₂ (.br o₁ s' u' d' S₃) (.br o₂ s' u' d' S₃) rfl]
  obtain ⟨s₁, hs₁, hne⟩ : ∃ s₁, Full m.θ (whole P x (app S₀ (.br o s u d
      (app S₂ (.br o s' u' d' S₃))))).word s₁ ∧ s₁ ≠ (whole P x (app S₀ (.br o s u d
      (app S₂ (.br o s' u' d' S₃))))).str := by
    cases o
    · -- `A` first
      have β : Sd m.θ x Δ (hw P x ++ (opn P x S₂ ++ [x])) := (opn_Sd S₂ fS2).pre (fH x)
      have M1 := (zip_fold β αm ((fH x.comp).append ((FE.as 1).append fb))
        (by have := lH x.comp; simp; omega)).wrap .U (by
          have := lH x.comp
          simp only [List.length_append]; omega)
      have M2 := ((zip_fold γk (show Sr m.θ x.comp.comp Δ (List.replicate Δ x) by
          rw [Nucleotide.comp_comp]; exact .rep _ _) (fT.append (M1.append fq'))
        (by have := lH x.comp; simp; omega)).append fT').wrap .A (by
          have := lH x.comp
          simp; omega)
      have M3 := zip_fold αk ζ (M2.append ((fH x).append fS3)) (by have := lH x; simp; omega)
      refine second_fold (θ := m.θ) (hT false) (pre := List.replicate P.l .A ++ ((opn P x S₀ ++ [x]) ++
        hw P x.comp)) (post := (ins P (dir x s) u d ++ .U :: (((hw P x ++ (opn P x S₂ ++ [x])) ++
          hw P x.comp) ++ (.A :: (ins P (dir x s') u' d' ++ .U :: ((hw P x ++ lw P x S₃) ++
          List.replicate Δ x.comp))))) ++ List.replicate (S₀.length + 1) x.comp) ?_ ?_ ?_
      · rw [word_two hr, ← hΔ]; simp [bl, Nucleotide.comp]
      · have := hctx _ M3
        rw [ek, em]
        simpa [Nucleotide.comp] using this
      · intro ta y tb ht hlen
        refine (hT true).na.at (x := .U) (word_two hr x S₀ S₂ S₃ true s true s' u d u' d' |>.trans
          (by simp [bl]; rfl)) (by decide) ((hstr true false).trans ht) hlen
    · -- `U` first
      have β : Sr m.θ x Δ (opn P x S₂ ++ x :: hw P x.comp) := .snoc (fH _) (opn_Sr S₂ fS2)
      have N1 := (zip_fold γk (show Sr m.θ x.comp.comp Δ _ by rw [Nucleotide.comp_comp]; exact β)
        (fT.append (fH x)) (by have := lH x; simp; omega)).wrap .A (by
          have := lH x
          simp; omega)
      have N2 := (zip_fold αk αm (N1.append fb) (by have := lH x; simp; omega)).wrap .U (by
          have := lH x
          simp; omega)
      have N3 := N2.append (zip_fold γm ζ (fT'.append ((FE.as 1).append ((fH x).append fS3)))
        (by have := lH x; simp; omega))
      refine second_fold (θ := m.θ) (hT true) (pre := (List.replicate P.l .A ++ ((opn P x S₀ ++ [x]) ++
        hw P x.comp)) ++ .U :: ins P (dir x s) u d) (post := (((hw P x ++ (opn P x S₂ ++ [x])) ++
          hw P x.comp) ++ (.U :: (ins P (dir x s') u' d' ++ .A :: ((hw P x ++ lw P x S₃) ++
          List.replicate Δ x.comp)))) ++ List.replicate (S₀.length + 1) x.comp) ?_ ?_ ?_
      · rw [word_two hr, ← hΔ]; simp [bl, Nucleotide.comp]
      · have := hctx _ N3
        rw [ek, em]
        simpa [Nucleotide.comp] using this
      · intro ta y tb ht hlen
        refine (hT false).na.at (x := .U) (a := (List.replicate P.l .A ++ ((opn P x S₀ ++ [x]) ++
          hw P x.comp)) ++ .A :: ins P (dir x s) u d)
          (word_two hr x S₀ S₂ S₃ false s false s' u d u' d' |>.trans
          (by simp [bl, Nucleotide.comp]; rfl)) (by decide) ((hstr false true).trans ht)
          (by simpa using hlen)
  exact not_rel_of_two hω hwc (hT o) hs₁ hne

end RNAComplexity
