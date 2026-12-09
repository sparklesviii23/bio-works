import Complexity.RigidLine

/-!
# Deleting gaps

The weak design relation `Rel` survives the deletion of unpaired sites.  After
deleting all sites that are not sample letters, a labelled word with gaps
becomes the word of a labelled line with clusters of `k` letters `A`.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

attribute [-simp] RNA.Nucleotide.comp

variable {m : Model}

/-- Deleting an unpaired site from a structure without span condition. -/
theorem Fold.del (hθ : m.θ = 0) : ∀ {w s k}, Fold m w s k → ∀ {a b x sa sb}, w = a ++ x :: b →
    s = sa ++ .dot :: sb → a.length = sa.length → Fold m (a ++ b) (sa ++ sb) k := by
  intro w s k h
  induction h with
  | nil => intro a b x sa sb hw; simp at hw
  | @dot y w s k h ih =>
    intro a b x sa sb hw hs hl
    rcases a with _ | ⟨y', a⟩
    · rcases sa with _ | ⟨z, sa⟩
      · injection hw with h1 h2
        injection hs with h3 h4
        subst h2; subst h4
        exact h
      · simp at hl
    · rcases sa with _ | ⟨z, sa⟩
      · simp at hl
      · injection hw with h1 h2
        injection hs with h3 h4
        subst h1; subst h3
        exact .dot _ (ih h2 h4 (by simpa using hl))
  | @pair y z u v s t k l hyz _ h1 h2 ih1 ih2 =>
    intro a b x sa sb hw hs hl
    rcases a with _ | ⟨y', a⟩
    · rcases sa with _ | ⟨_, sa⟩
      · simp at hs
      · simp at hl
    · rcases sa with _ | ⟨z', sa⟩
      · simp at hl
      · injection hw with e1 e2
        injection hs with e3 e4
        subst e1; subst e3
        have hl' : a.length = sa.length := by simpa using hl
        rcases split_pair e2 e4 hl' h1.length_eq with
          ⟨a', s', rfl, rfl, hq, hqs, hne⟩ | ⟨b', t', hb, ht, rfl, rfl, hl2⟩
        · rcases a' with _ | ⟨r, a'⟩
          · exact absurd rfl hne
          have hlen := h1.length_eq
          rcases s' with _ | ⟨r', s'⟩
          · simp at hlen; omega
          injection hq with f1 f2
          injection hqs with f3 f4
          subst f1; subst f2; subst f3; subst f4
          have := Fold.pair y z hyz (by omega) (ih1 rfl rfl hl') h2
          simpa using this
        · rcases b' with _ | ⟨r, b'⟩
          · obtain rfl : t' = [] := List.length_eq_zero_iff.1 (by simpa using hl2.symm)
            simp at ht
          · rcases t' with _ | ⟨r', t'⟩
            · simp at hl2
            injection hb with f1 f2
            injection ht with f3 f4
            subst f1; subst f3
            have := Fold.pair y z hyz (by omega) h1 (ih2 f2 f4 (by simpa using hl2))
            simpa using this

theorem Rel.del {a b : List Nucleotide} {x : Nucleotide} {ta tb : List Br}
    (h : Rel m (a ++ x :: b) (ta ++ .dot :: tb)) (hl : a.length = ta.length) :
    Rel m (a ++ b) (ta ++ tb) := by
  have h' : Rel m (a ++ ([x] ++ b)) (ta ++ ([.dot] ++ tb)) := h
  obtain ⟨k, h1, _⟩ := h
  exact h'.delete hl (.dot x .nil) ⟨k, h1.del rfl rfl rfl hl⟩

/-- `Thin w t w' t'`: the second pair arises from the first by deleting unpaired sites. -/
inductive Thin : List Nucleotide → List Br → List Nucleotide → List Br → Prop
  | nil : Thin [] [] [] []
  | keep (x : Nucleotide) (b : Br) {w t w' t'} : Thin w t w' t' → Thin (x :: w) (b :: t) (x :: w') (b :: t')
  | drop (x : Nucleotide) {w t w' t'} : Thin w t w' t' → Thin (x :: w) (.dot :: t) w' t'

theorem Thin.rel {w : List Nucleotide} {t : List Br} {w' : List Nucleotide} {t' : List Br}
    (h : Thin w t w' t') : ∀ {a ta}, a.length = ta.length → Rel m (a ++ w) (ta ++ t) →
      Rel m (a ++ w') (ta ++ t') := by
  induction h with
  | nil => intro a ta _ h; exact h
  | keep x b _ ih =>
    intro a ta hl h
    have := ih (a := a ++ [x]) (ta := ta ++ [b]) (by simp [hl]) (by simpa using h)
    simpa using this
  | drop x _ ih => intro a ta hl h; exact ih hl (h.del hl)

theorem Thin.append {w w' v v' : List Nucleotide} {t t' u u' : List Br} (h : Thin w t w' t')
    (h' : Thin v u v' u') : Thin (w ++ v) (t ++ u) (w' ++ v') (t' ++ u') := by
  induction h with
  | nil => exact h'
  | keep x b _ ih => exact .keep x b ih
  | drop x _ ih => exact .drop x ih

theorem Thin.dropAll (c : List Nucleotide) : Thin c (Ds c.length) [] [] := by
  induction c with
  | nil => exact .nil
  | cons x c ih => exact .drop x ih

theorem Thin.clu {θ k : ℕ} {a : Nucleotide} {c : List Nucleotide} (h : Clu θ a k c) :
    Thin c (Ds c.length) (List.replicate k a) (Ds k) := by
  induction h with
  | zero _ => exact Thin.dropAll _
  | @succ k v c _ _ ih =>
    rw [Ds_split]
    have := (Thin.dropAll v).append (.keep a .dot ih)
    simpa [List.replicate_succ] using this

/-- The parameters after trimming. -/
def Par.trim (P : Par) (k : ℕ) : Par := ⟨k, 0, P.fill⟩

/-- The word of a labelled line. -/
def lw (P : Par) (x : Nucleotide) (L : LLn) : List Nucleotide := (fr P x L .nil).word

theorem fr_word (P : Par) : ∀ (L : LLn) (x : Nucleotide) (k : FT),
    (fr P x L k).word = lw P x L ++ k.word := by
  have hhp : ∀ z k, (hp P z k).word = (hp P z .nil).word ++ k.word := by
    intro z k; unfold hp; split <;> simp [FT.word]
  intro L
  induction L with
  | nil => intro x k; rfl
  | dot R ih => intro x k; simp [lw, fr, FT.word]
  | br o s u d R ih1 ih2 ih3 => intro x k; simp [lw, fr, FT.word]

/-- Word of a filler. -/
def hw (P : Par) (z : Nucleotide) : List Nucleotide :=
  if P.fill then z :: (List.replicate P.l .A ++ [z.comp]) else []

theorem hp_word (P : Par) (z : Nucleotide) (k : FT) : (hp P z k).word = hw P z ++ k.word := by
  unfold hp hw; split <;> simp [FT.word]

theorem lw_dot (P : Par) (x : Nucleotide) (R : LLn) : lw P x (.dot R) =
    x :: ((List.replicate P.l .A ++ (lw P x R ++ List.replicate (R.rc P) .A)) ++ [x.comp]) := by
  simp [lw, fr, FT.word, fr_word P R x (.dots (R.rc P) .nil)]

theorem lw_br (P : Par) (x : Nucleotide) (o s : Bool) (u d R : LLn) : lw P x (.br o s u d R) =
    x :: ((hw P x.comp ++ (bl o :: ((hw P (dir x s) ++ (lw P (dir x s) u ++ (lw P (dir x s).comp d ++
      hw P (dir x s).comp))) ++ (bl o).comp :: (hw P x ++ lw P x R)))) ++ [x.comp]) := by
  simp only [lw, fr, FT.word, hp_word]
  rw [fr_word P u, fr_word P d, hp_word]
  simp [FT.word, lw]

theorem LabW.thin {θ k : ℕ} {P : Par} (hl : P.l = clen θ k) {x : Nucleotide} {L : LLn}
    {v : List Nucleotide} (h : LabW θ k P x L v) :
    Thin v (sl P L.erase) (lw (P.trim k) x L) (sl (P.trim k) L.erase) := by
  have hf : ∀ {z f}, FW θ k P.fill z f → Thin f (hs P) (hw (P.trim k) z) (hs (P.trim k)) := by
    intro z f h
    unfold FW at h
    cases hfl : P.fill
    · simp only [hfl, Bool.false_eq_true, ite_false] at h
      subst h
      simpa [hs, hw, Par.trim, hfl] using Thin.nil
    · simp only [hfl, ite_true] at h
      obtain ⟨c, hc, rfl⟩ := h
      have := Thin.keep z .op ((Thin.clu hc).append (.keep z.comp .cl .nil))
      simpa [hs, hw, Par.trim, hfl, hl, hc.length] using this
  induction h with
  | nil x => exact .nil
  | @dot x R c c' v hc hc' _ ih =>
    rw [lw_dot]
    have h0 : R.rc (P.trim k) = 0 := by cases R <;> rfl
    have h0' : rcL (P.trim k) R.erase = 0 := by rw [rcL_erase, h0]
    have := Thin.keep x .op (((Thin.clu hc).append (ih.append (Thin.dropAll c'))).append
      (.keep x.comp .cl .nil))
    simp only [LLn.erase, sl, rcL_erase, h0]
    rw [hc.length, ← hl, hc'] at this
    simpa [Par.trim] using this
  | @br x o s u d R f₁ f₂ f₄ f₅ vu vd vR h1 h2 h4 h5 _ _ _ ih1 ih2 ih3 =>
    rw [lw_br]
    exact Thin.keep x .op (((hf h1).append (.keep (bl o) .op (((hf h4).append (ih1.append (ih2.append
      (hf h5)))).append (.keep (bl o).comp .cl ((hf h2).append ih3))))).append (.keep x.comp .cl .nil))

/-! ### Symmetry -/

/-- The model seen through an automorphism. -/
def Model.via (m : Model) (a : Nucleotide) : Model := ⟨pw m.wt a, m.θ⟩

theorem perm_perm (a x : Nucleotide) : perm a (perm a x) = x := by cases a <;> cases x <;> rfl

theorem fold_map (a : Nucleotide) {m : Model} {w : List Nucleotide} {s : List Br} {k : ℕ}
    (h : Fold m w s k) : Fold (m.via a) (w.map (perm a)) s k := by
  induction h with
  | nil => exact .nil
  | dot x _ ih => exact .dot _ ih
  | @pair x y u v s t k l hxy hθ _ _ ih1 ih2 =>
    have e : (m.via a).wt (perm a x) (perm a y) = m.wt x y := by
      simp [Model.via, pw, perm_perm]
    have := Fold.pair (m := m.via a) (perm a x) (perm a y) (by rw [e]; exact hxy)
      (by simpa [Model.via] using hθ) ih1 ih2
    rw [e] at this
    simpa using this

theorem via_via (m : Model) (a : Nucleotide) : (m.via a).via a = m := by
  cases m
  simp only [Model.via, Model.mk.injEq, and_true]
  funext x y
  simp [pw, perm_perm]

theorem desL_map (a : Nucleotide) {m : Model} {w : List Nucleotide} {t : List Br}
    (h : DesL m w t) : DesL (m.via a) (w.map (perm a)) t := by
  obtain ⟨k, h1, h2⟩ := h
  refine ⟨k, fold_map a h1, fun s l hs hne => h2 s l ?_ hne⟩
  have := fold_map a hs
  rw [via_via] at this
  simpa [Function.comp_def, perm_perm] using this

/-- Models of the reduction: `θ = 0` without fillers, or Watson--Crick with fillers. -/
def Base (m : Model) (fill : Bool) : Prop :=
  (m.θ = 0 ∧ fill = false ∧ m.wt ∈ W0) ∨ (m.wt = wcWt ∧ fill = true)

theorem pw_wc (a : Nucleotide) : pw wcWt a = wcWt := by
  funext x y; cases a <;> cases x <;> cases y <;> rfl

theorem Base.cfg {m : Model} {fill : Bool} (h : Base m fill) (a : Nucleotide) :
    Cfg (m.via a) fill := by
  rcases h with ⟨h1, h2, h3⟩ | ⟨h1, h2⟩
  · exact Or.inl ⟨h1, h2, m.wt, h3, a, rfl⟩
  · exact Or.inr ⟨by simp [Model.via, h1, pw_wc], h2⟩

/-- Watson--Crick pairs have the same positive weight in all models of the reduction. -/
theorem Base.wc {m : Model} {fill : Bool} (h : Base m fill) :
    ∃ ω, 0 < ω ∧ ∀ a x, (m.via a).wt x x.comp = ω := by
  have key : ∀ wt ∈ W0, ∃ ω, 0 < ω ∧ ∀ a x, pw wt a x x.comp = ω := by
    intro wt hw
    simp only [W0, List.mem_cons, List.not_mem_nil, or_false] at hw
    rcases hw with rfl | rfl | rfl
    · exact ⟨1, by decide, by intro a x; cases a <;> cases x <;> rfl⟩
    · exact ⟨1, by decide, by intro a x; cases a <;> cases x <;> rfl⟩
    · exact ⟨2, by decide, by intro a x; cases a <;> cases x <;> rfl⟩
  rcases h with ⟨_, _, h3⟩ | ⟨h1, _⟩
  · exact key _ h3
  · obtain ⟨ω, h2, h3⟩ := key wcWt (by simp [W0])
    exact ⟨ω, h2, fun a x => by simpa [Model.via, h1] using h3 a x⟩

/-- **Designs of line targets.**  After an automorphism and the deletion of gaps, a design of a
line target is a labelled line. -/
theorem labelled_of_design {k : ℕ} {P : Par} (h : Base m P.fill) (hl : P.l = clen m.θ k) (hk : 3 ≤ k)
    (hr : m.θ ≤ P.r) {R : Ln} (hA : Alt (.dot R)) {w : List Nucleotide}
    (hd : DesL m w (tgt P (.dot R))) :
    ∃ (a x : Nucleotide) (LL : LLn), Vert x ∧ LL.erase = .dot R ∧
      Rel (m.via a) (whole (P.trim k) x LL).word (tgt (P.trim k) (.dot R)) := by
  rw [tgt_sl] at hd
  -- the first cluster
  obtain ⟨c₀, v, rfl, h1, h2⟩ := hd.app_inv (.ds _)
  have h2' := h2
  simp only [sl] at h2'
  obtain ⟨x, u, y, z, rfl, hxy, h3, h4⟩ := h2'.op_inv ((Blc.ds _).append ((blc_sl P R).append (.ds _)))
  obtain rfl := h4.nil_inv
  obtain ⟨c₁, v₁, rfl, h5, h6⟩ := h3.app_inv (.ds _)
  obtain ⟨kv, hv⟩ := h6.fold
  have hc0 : c₀.length = clen m.θ k := by rw [h1.ds_inv, hl]
  have hc1 : c₁.length = clen m.θ k := by rw [h5.ds_inv, hl]
  have hrel : Rel m (c₀ ++ (x :: ((c₁ ++ v₁) ++ [y])))
      (Ds c₀.length ++ (.op :: ((Ds c₁.length ++ (sl P R ++ Ds (rcL P R))) ++ [.cl]))) := by
    rw [hc0, hc1, ← hl]
    simpa [sl] using hd.rel
  have hst : y = x.comp ∧ ∃ q, fo x q = true ∧ Clu m.θ q k c₀ ∧ Clu m.θ q k c₁ := by
    rcases h with ⟨hθ, _, hw⟩ | ⟨hw, _⟩
    · exact loc_start (need := false) (T := Tstart0) (R := Rstart0) (fun _ => hθ) rfl
        (all_mem start0 hw) (by omega) hc0 hc1 hv hxy hrel
    · exact loc_start (need := true) (T := Tstart1) (R := Rstart1) (by simp) rfl
        (by rw [hw]; exact start1) (by omega) hc0 hc1 hv hxy hrel
  obtain ⟨rfl, q, hq, hC0, hC1⟩ := hst
  -- pass to the automorphism that maps `q` to `A`
  have hmap : ∀ {k c}, Clu m.θ q k c → Clu m.θ .A k (c.map (perm q)) := by
    intro k c hc
    induction hc with
    | zero h => exact .zero (by simpa using h)
    | succ h _ ih =>
      have e : perm q q = .A := by cases q <;> rfl
      simpa [e] using Clu.succ (a := .A) (by simpa using h) ih
  have hx : Vert (perm q x) := by
    revert hq; cases x <;> cases q <;> first | (intro h; exact absurd h (by decide)) |
      (intro _; first | exact Or.inl rfl | exact Or.inr rfl)
  have hcomp : perm q x.comp = (perm q x).comp := by cases q <;> cases x <;> rfl
  have hd2 := desL_map q h2
  obtain ⟨kv', hv'⟩ := (desL_map q h6).fold
  have hprt : Prt (m.via q) k (perm q x, .A) ((x :: ((c₁ ++ v₁) ++ [x.comp])).map (perm q))
      (sl P (.dot R)) := by
    refine ⟨c₁.map (perm q), v₁.map (perm q), _, kv', by simp [hcomp], ?_, hmap hC1, hv'⟩
    simp [sl, hc1, hl]
  obtain ⟨LL, e1, e2⟩ := (rigid (m := m.via q) (h.cfg q) hl hk hr (.dot R) hA).2 R rfl _ hx _ hprt
    (by simpa using hd2)
  refine ⟨q, perm q x, .dot LL, hx, by simp [LLn.erase, e1], ?_⟩
  have hth : Thin ((c₀ ++ (x :: ((c₁ ++ v₁) ++ [x.comp]))).map (perm q)) (tgt P (.dot R))
      (whole (P.trim k) (perm q x) (.dot LL)).word (tgt (P.trim k) (.dot R)) := by
    have t1 := Thin.clu (hmap hC0)
    have t2 := LabW.thin (θ := m.θ) hl e2
    rw [tgt_sl, tgt_sl]
    have := t1.append t2
    rw [List.length_map, hc0, ← hl] at this
    simpa [whole, LLn.erase, e1, Par.trim, lw] using this
  have hfull := desL_map q hd
  have := hth.rel (m := m.via q) (a := []) (ta := []) rfl (by
    rw [tgt_sl]; simpa using hfull.rel)
  simpa using this

end RNAComplexity
