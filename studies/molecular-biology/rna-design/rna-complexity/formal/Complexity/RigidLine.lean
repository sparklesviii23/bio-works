import Complexity.Rigid

/-!
# Designs of line targets are labelled lines

The local facts of `Complexity.Rigid` are propagated along a line target by
recursion.  Afterwards the unpaired sites that are not sample letters are
deleted.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

attribute [-simp] RNA.Nucleotide.comp

variable {m : Model}

/-! ### Strings of lines -/

def rcL (P : Par) : Ln → ℕ
  | .nil => 0
  | _ => P.r

def hs (P : Par) : List Br := if P.fill then .op :: (Ds P.l ++ [.cl]) else []

def sl (P : Par) : Ln → List Br
  | .nil => []
  | .dot R => .op :: ((Ds P.l ++ (sl P R ++ Ds (rcL P R))) ++ [.cl])
  | .br u d R => .op :: ((hs P ++ (.op :: ((hs P ++ (sl P u ++ (sl P d ++ hs P))) ++
      .cl :: (hs P ++ sl P R)))) ++ [.cl])

theorem rcL_erase (P : Par) (L : LLn) : rcL P L.erase = L.rc P := by cases L <;> rfl

theorem hp_str' (P : Par) (z : Nucleotide) (k : FT) : (hp P z k).str = hs P ++ k.str := by
  unfold hp hs; split <;> simp [FT.str]

theorem fr_sl (P : Par) : ∀ (L : LLn) (x : Nucleotide) (k : FT),
    (fr P x L k).str = sl P L.erase ++ k.str := by
  intro L
  induction L with
  | nil => intro x k; rfl
  | dot R ih => intro x k; simp [fr, FT.str, sl, LLn.erase, ih, rcL_erase]
  | br o s u d R ih1 ih2 ih3 =>
    intro x k
    simp [fr, FT.str, sl, LLn.erase, ih1, ih2, ih3, hp_str']

theorem tgt_sl (P : Par) (L : Ln) : tgt P L = Ds P.l ++ sl P L := by
  simp [tgt, whole, fr_sl, Ln.erase_lab, FT.str]

/-- A balanced string. -/
def Blc (s : List Br) : Prop := ∃ w k, Fold (wc 0) w s k

theorem Blc.nil : Blc [] := ⟨[], 0, .nil⟩
theorem Blc.append {s t : List Br} (h : Blc s) (h' : Blc t) : Blc (s ++ t) := by
  obtain ⟨w, k, h⟩ := h
  obtain ⟨w', k', h'⟩ := h'
  exact ⟨_, _, h.append h'⟩
theorem Blc.ds (n : ℕ) : Blc (Ds n) := by
  have := Fold.dots (m := wc 0) (List.replicate n .A)
  exact ⟨_, _, by simpa using this⟩
theorem Blc.wrap {s t : List Br} (h : Blc s) (h' : Blc t) : Blc (.op :: (s ++ .cl :: t)) := by
  obtain ⟨w, k, h⟩ := h
  obtain ⟨w', k', h'⟩ := h'
  exact ⟨_, _, .pair .A .U (by decide) (Nat.zero_le _) h h'⟩
theorem blc_hs (P : Par) : Blc (hs P) := by
  unfold hs; split
  · exact (Blc.ds _).wrap .nil
  · exact .nil
theorem blc_sl (P : Par) (L : Ln) : Blc (sl P L) := by
  induction L with
  | nil => exact .nil
  | dot R ih => exact ((Blc.ds _).append (ih.append (.ds _))).wrap .nil
  | br u d R ih1 ih2 ih3 =>
    exact ((blc_hs P).append (((blc_hs P).append (ih1.append (ih2.append (blc_hs P)))).wrap
      ((blc_hs P).append ih3))).wrap .nil

/-! ### Inversion of designs -/

theorem Fold.app_inv {s : List Br} (hs : Blc s) : ∀ {m : Model} {w : List Nucleotide} {t : List Br}
    {k : ℕ}, Fold m w (s ++ t) k →
    ∃ u v ku kv, w = u ++ v ∧ Fold m u s ku ∧ Fold m v t kv := by
  obtain ⟨w₀, k₀, h₀⟩ := hs
  induction h₀ with
  | nil => intro m w t k h; exact ⟨[], w, 0, k, rfl, .nil, h⟩
  | dot x _ ih =>
    intro m w t k h
    rw [List.cons_append] at h
    cases h with
    | dot y h =>
      obtain ⟨u, v, ku, kv, rfl, h1, h2⟩ := ih h
      exact ⟨y :: u, v, ku, kv, rfl, .dot y h1, h2⟩
  | @pair x y u₀ v₀ s₁ s₂ k₁ k₂ _ _ a1 a2 ih1 ih2 =>
    intro m w t k h
    generalize hw : Br.op :: (s₁ ++ .cl :: s₂) ++ t = s' at h
    cases h with
    | nil => simp at hw
    | dot y h => simp at hw
    | @pair x' y' u v s₃ s₄ k₃ k₄ c1 c2 b1 b2 =>
      simp only [List.cons_append, List.cons.injEq, true_and, List.append_assoc] at hw
      obtain ⟨rfl, rfl⟩ := a1.split_unique b1 hw
      obtain ⟨u', v', ku, kv, rfl, h1, h2⟩ := ih2 b2
      exact ⟨x' :: (u ++ y' :: u'), v', _, kv, by simp, .pair x' y' c1 c2 b1 h1, h2⟩

theorem DesL.app_inv {s t : List Br} {w : List Nucleotide} (hs : Blc s) (h : DesL m w (s ++ t)) :
    ∃ u v, w = u ++ v ∧ DesL m u s ∧ DesL m v t := by
  obtain ⟨k, h1, h2⟩ := h
  obtain ⟨u, v, ku, kv, rfl, a, b⟩ := h1.app_inv hs
  have e := (a.append b).score_unique h1
  have la := a.length_eq
  refine ⟨u, v, rfl, ⟨ku, a, fun s' l hs' hne => ?_⟩, ⟨kv, b, fun t' l ht' hne => ?_⟩⟩
  · have := h2 _ _ (hs'.append b) (fun he => hne (List.append_cancel_right he))
    omega
  · have := h2 _ _ (a.append ht') (fun he => hne (List.append_cancel_left he))
    omega

theorem DesL.op_inv {s t : List Br} {w : List Nucleotide} (hs : Blc s)
    (h : DesL m w (.op :: (s ++ .cl :: t))) :
    ∃ x u y v, w = x :: (u ++ y :: v) ∧ m.wt x y ≠ 0 ∧ DesL m u s ∧ DesL m v t := by
  obtain ⟨k, h1, h2⟩ := h
  obtain ⟨w₀, k₀, h₀⟩ := hs
  generalize hs' : Br.op :: (s ++ .cl :: t) = s' at h1
  have h1' := h1
  cases h1 with
  | nil => simp at hs'
  | dot x h1 => simp at hs'
  | @pair x y u v s₁ t₁ k₁ k₂ c1 c2 a b =>
    simp only [List.cons.injEq, true_and] at hs'
    obtain ⟨rfl, rfl⟩ := h₀.split_unique a hs'
    refine ⟨x, u, y, v, rfl, by omega, ⟨k₁, a, fun s' l hs' hne => ?_⟩,
      ⟨k₂, b, fun t' l ht' hne => ?_⟩⟩
    · have := h2 _ _ (.pair x y c1 c2 hs' b) (fun he => hne (by
        simp only [List.cons.injEq, true_and] at he
        have hl : s'.length = s.length := by rw [← hs'.length_eq, a.length_eq]
        exact (List.append_inj he hl).1))
      omega
    · have := h2 _ _ (.pair x y c1 c2 a ht') (fun he => hne (by
        simp only [List.cons.injEq, true_and] at he
        have := List.append_cancel_left he
        simpa using this))
      omega

theorem DesL.ds_inv {n : ℕ} {w : List Nucleotide} (h : DesL m w (Ds n)) : w.length = n := by
  obtain ⟨k, h1, _⟩ := h
  simpa using h1.length_eq

theorem DesL.nil_inv {w : List Nucleotide} (h : DesL m w []) : w = [] := by
  obtain ⟨k, h1, _⟩ := h
  exact List.length_eq_zero_iff.1 (by simpa using h1.length_eq)

theorem DesL.fold {w : List Nucleotide} {t : List Br} (h : DesL m w t) : ∃ k, Fold m w t k := by
  obtain ⟨k, h1, _⟩ := h
  exact ⟨k, h1⟩

/-! ### Labelled words with gaps -/

/-- Admissible pairs of a model and a filler flag. -/
def Cfg (m : Model) (fill : Bool) : Prop :=
  (m.θ = 0 ∧ fill = false ∧ ∃ wt ∈ W0, ∃ a, m.wt = pw wt a) ∨ (m.wt = wcWt ∧ fill = true)

/-- A filler hairpin in direction `z`. -/
def FW (θ k : ℕ) (fill : Bool) (z : Nucleotide) (f : List Nucleotide) : Prop :=
  if fill then ∃ c, Clu θ .A k c ∧ f = z :: (c ++ [z.comp]) else f = []

/-- Words of labelled lines; the letters in the gaps are arbitrary. -/
inductive LabW (θ k : ℕ) (P : Par) : Nucleotide → LLn → List Nucleotide → Prop
  | nil (x) : LabW θ k P x .nil []
  | dot {x R c c' v} : Clu θ .A k c → c'.length = R.rc P → LabW θ k P x R v →
      LabW θ k P x (.dot R) (x :: ((c ++ (v ++ c')) ++ [x.comp]))
  | br {x o s u d R f₁ f₂ f₄ f₅ vu vd vR} : FW θ k P.fill x.comp f₁ → FW θ k P.fill x f₂ →
      FW θ k P.fill (dir x s) f₄ → FW θ k P.fill (dir x s).comp f₅ →
      LabW θ k P (dir x s) u vu → LabW θ k P (dir x s).comp d vd → LabW θ k P x R vR →
      LabW θ k P x (.br o s u d R) (x :: ((f₁ ++ (bl o :: ((f₄ ++ (vu ++ (vd ++ f₅))) ++
        (bl o).comp :: (f₂ ++ vR)))) ++ [x.comp]))

theorem Cfg.dot {k : ℕ} {fill : Bool} (h : Cfg m fill) (hk : 1 ≤ k) {x a b : Nucleotide}
    {c₀ c₁ c' v : List Nucleotide} {tv : List Br} {kv : ℕ} (hx : Vert x) (h0 : Clu m.θ .A k c₀)
    (h1 : c₁.length = clen m.θ k) (hv : Fold m v tv kv) (hc' : m.θ ≤ c'.length) (hab : m.wt a b ≠ 0)
    (hr : Rel m (x :: ((c₀ ++ (a :: ((c₁ ++ v) ++ b :: c'))) ++ [x.comp]))
      (.op :: ((Ds c₀.length ++ (.op :: ((Ds c₁.length ++ tv) ++ .cl :: Ds c'.length))) ++ [.cl]))) :
    a = x ∧ b = x.comp ∧ Clu m.θ .A k c₁ := by
  rcases h with ⟨hθ, _, wt, hw, q, hq⟩ | ⟨hw, _⟩
  · exact loc_dot (need := false) (T := Tdot0) (R := Rdot0) (fun _ => hθ) rfl
      (by rw [hq]; exact all_mem (all_mem dot0 hw) (mem_N4 q)) hk hx h0 h1 hv hc' hab hr
  · exact loc_dot (need := true) (T := Tdot1) (R := Rdot1) (by simp) rfl (by rw [hw]; exact dot1) hk
      hx h0 h1 hv hc' hab hr

theorem Cfg.port {k : ℕ} {fill : Bool} (h : Cfg m fill) (hk : 3 ≤ k) {a b : Nucleotide}
    {c v : List Nucleotide} {tv : List Br} {kv : ℕ}
    (h1 : c.length = clen m.θ k) (hv : Fold m v tv kv) (hab : m.wt a b ≠ 0)
    (hr : Rel m (a :: ((c ++ v) ++ [b])) (.op :: ((Ds c.length ++ tv) ++ [.cl]))) :
    b = a.comp ∧ ∃ q, fo a q = true ∧ Clu m.θ q k c := by
  rcases h with ⟨hθ, _, wt, hw, q, hq⟩ | ⟨hw, _⟩
  · exact loc_port (need := false) (T := Tport0) (R := Rport0) (fun _ => hθ) rfl
      (by rw [hq]; exact all_mem (all_mem port0 hw) (mem_N4 q)) hk h1 hv hab hr
  · exact loc_port (need := true) (T := Tport1) (R := Rport1) (by simp) rfl
      (by rw [hw]; exact port1) hk h1 hv hab hr

/-- Decomposition of a design of a line that starts with a cluster. -/
theorem port_inv {k : ℕ} {P : Par} (h : Cfg m P.fill) (hl : P.l = clen m.θ k) (hk : 3 ≤ k) {R : Ln}
    {w : List Nucleotide} (hd : DesL m w (sl P (.dot R))) :
    ∃ a q c v c', w = a :: ((c ++ (v ++ c')) ++ [a.comp]) ∧ fo a q = true ∧ Clu m.θ q k c ∧
      c'.length = rcL P R ∧ v.length = (sl P R).length ∧ Prt m k (a, q) w (sl P (.dot R)) := by
  have hd' := hd
  simp only [sl] at hd
  obtain ⟨a, u, b, z, rfl, hab, h1, h2⟩ := hd.op_inv
    ((Blc.ds _).append ((blc_sl P R).append (.ds _)))
  obtain rfl := h2.nil_inv
  obtain ⟨c, v₁, rfl, h3, h4⟩ := h1.app_inv (.ds _)
  obtain ⟨v, c', rfl, h5, h6⟩ := h4.app_inv (blc_sl P R)
  obtain ⟨kv, hv⟩ := h4.fold
  have hcl := h3.ds_inv
  have := h.port hk (by rw [hcl, hl]) hv hab (by
    have := hd'.rel
    rw [hcl]
    simpa [sl] using this)
  obtain ⟨rfl, q, hq, hc⟩ := this
  obtain ⟨k5, h5'⟩ := h5.fold
  refine ⟨a, q, c, v, c', rfl, hq, hc, h6.ds_inv, h5'.length_eq, c, v ++ c', _, kv, rfl, ?_, hc, hv⟩
  simp [sl, hcl]

/-- Decomposition of a filler. -/
theorem filler_inv {k : ℕ} {P : Par} (h : Cfg m P.fill) (hl : P.l = clen m.θ k) (hk : 3 ≤ k)
    (hf : P.fill = true) {w : List Nucleotide} (hd : DesL m w (hs P)) :
    ∃ a q c, w = a :: (c ++ [a.comp]) ∧ fo a q = true ∧ Clu m.θ q k c ∧
      Prt m k (a, q) w (hs P) := by
  have hd' := hd
  simp only [hs, hf, ite_true] at hd ⊢
  obtain ⟨a, c, b, z, rfl, hab, h1, h2⟩ := hd.op_inv (Blc.ds _)
  obtain rfl := h2.nil_inv
  have hcl := h1.ds_inv
  have := h.port hk (v := []) (tv := []) (by rw [hcl, hl]) .nil hab (by
    have := hd'.rel
    rw [hcl]
    simpa [hs, hf] using this)
  obtain ⟨rfl, q, hq, hc⟩ := this
  refine ⟨a, q, c, rfl, hq, hc, c, [], [], 0, by simp, by simp [hcl], hc, .nil⟩

/-- **Rigidity.** -/
theorem rigid {k : ℕ} {P : Par} (h : Cfg m P.fill) (hl : P.l = clen m.θ k) (hk : 3 ≤ k)
    (hr : m.θ ≤ P.r) : ∀ L : Ln, Alt L →
    (∀ x, Vert x → ∀ c₀ v c', Clu m.θ .A k c₀ → c'.length = rcL P L →
      DesL m (x :: ((c₀ ++ (v ++ c')) ++ [x.comp]))
        (.op :: ((Ds P.l ++ (sl P L ++ Ds (rcL P L))) ++ [.cl])) → v.length = (sl P L).length →
      ∃ LL : LLn, LL.erase = L ∧ LabW m.θ k P x LL v) ∧
    (∀ R, L = .dot R → ∀ x, Vert x → ∀ w, Prt m k (x, .A) w (sl P (.dot R)) → DesL m w (sl P (.dot R)) →
      ∃ LL : LLn, LL.erase = R ∧ LabW m.θ k P x (.dot LL) w) := by
  intro L
  -- decomposition of the context
  have ctx : ∀ {L : Ln} {x : Nucleotide} {c₀ v c' : List Nucleotide}, Clu m.θ .A k c₀ →
      v.length = (sl P L).length →
      DesL m (x :: ((c₀ ++ (v ++ c')) ++ [x.comp]))
        (.op :: ((Ds P.l ++ (sl P L ++ Ds (rcL P L))) ++ [.cl])) →
      DesL m v (sl P L) ∧ DesL m (c₀ ++ v) (Ds P.l ++ sl P L) := by
    intro L x c₀ v c' hc hv hd
    obtain ⟨a, u, b, z, e1, _, h1, h2⟩ := hd.op_inv ((Blc.ds _).append ((blc_sl P L).append (.ds _)))
    obtain rfl := h2.nil_inv
    injection e1 with _ e1
    obtain ⟨rfl, _⟩ := List.append_inj' e1 rfl
    have h1' : DesL m ((c₀ ++ v) ++ c') ((Ds P.l ++ sl P L) ++ Ds (rcL P L)) := by simpa using h1
    obtain ⟨p, q, e3, h3, h4⟩ := h1'.app_inv ((Blc.ds _).append (blc_sl P L))
    obtain ⟨kp, hp⟩ := h3.fold
    have hlen := hp.length_eq
    obtain ⟨rfl, rfl⟩ := List.append_inj e3 (by simp [hlen, hc.length, hl, hv])
    obtain ⟨p', q', e4, h5, h6⟩ := h3.app_inv (.ds _)
    obtain ⟨_, rfl⟩ := List.append_inj e4 (by rw [h5.ds_inv, hc.length, hl])
    exact ⟨h6, h3⟩
  -- from the statement for `R` to the statement for a port
  have up : ∀ R, (∀ x, Vert x → ∀ c₀ v c', Clu m.θ .A k c₀ → c'.length = rcL P R →
      DesL m (x :: ((c₀ ++ (v ++ c')) ++ [x.comp]))
        (.op :: ((Ds P.l ++ (sl P R ++ Ds (rcL P R))) ++ [.cl])) → v.length = (sl P R).length →
      ∃ LL : LLn, LL.erase = R ∧ LabW m.θ k P x LL v) →
      ∀ x, Vert x → ∀ w, Prt m k (x, .A) w (sl P (.dot R)) → DesL m w (sl P (.dot R)) →
      ∃ LL : LLn, LL.erase = R ∧ LabW m.θ k P x (.dot LL) w := by
    intro R hR x hx w hp hd
    obtain ⟨a, q, c, v, c', rfl, _, hc, hc', hv, _⟩ := port_inv h hl hk hd
    obtain ⟨c₂, v₂, t₂, k₂, e1, _, hc₂, _⟩ := hp
    simp only at e1 hc₂
    injection e1 with e1 e2
    subst e1
    obtain ⟨e3, _⟩ := List.append_inj' e2 rfl
    obtain ⟨rfl, _⟩ := List.append_inj e3 (by rw [hc.length, hc₂.length])
    obtain ⟨LL, h1, h2⟩ := hR a hx c v c' hc₂ hc' (by simpa [sl] using hd) hv
    exact ⟨LL, h1, .dot hc₂ (by rw [hc', ← h1, rcL_erase]) h2⟩
  induction L with
  | nil =>
    intro _
    refine ⟨fun x _ c₀ v c' _ _ _ hv => ?_, by simp⟩
    obtain rfl : v = [] := List.length_eq_zero_iff.1 (by simpa [sl] using hv)
    exact ⟨.nil, rfl, .nil x⟩
  | dot R ih =>
    intro hA
    have ihR := (ih hA.dot_inv).1
    refine ⟨fun x hx c₀ v c' hc hc' hd hv => ?_, fun R' e => by injection e with e; subst e; exact up _ ihR⟩
    obtain ⟨hv1, _⟩ := ctx hc hv hd
    obtain ⟨a, q, c₁, v₁, c₁', rfl, _, hc1, hc1', hv1', hprt⟩ := port_inv h hl hk hv1
    have hv1'' := hv1
    simp only [sl] at hv1''
    obtain ⟨a₂, u₂, b₂, z₂, e1, hab, h1, h2⟩ := hv1''.op_inv
      ((Blc.ds _).append ((blc_sl P R).append (.ds _)))
    obtain rfl := h2.nil_inv
    injection e1 with e1 e2
    subst e1
    obtain ⟨rfl, e3⟩ := List.append_inj' e2 rfl
    injection e3 with e3 _
    subst e3
    obtain ⟨p, q', e4, h3, h4⟩ := h1.app_inv (.ds _)
    obtain ⟨rfl, rfl⟩ := List.append_inj e4 (by rw [hc1.length, h3.ds_inv, hl])
    obtain ⟨kv, hkv⟩ := h4.fold
    have := h.dot (by omega : 1 ≤ k) hx hc hc1.length hkv (c' := c') (by rw [hc']; exact hr) hab (by
      have := hd.rel
      rw [hc.length, ← hl, hc1.length, ← hl, hc']
      simpa [sl] using this)
    obtain ⟨rfl, _, hA1⟩ := this
    have hprt' : Prt m k (a, .A) (a :: ((c₁ ++ (v₁ ++ c₁')) ++ [a.comp])) (sl P (.dot R)) :=
      ⟨c₁, v₁ ++ c₁', _, kv, rfl, by simp [sl, hc1.length, ← hl], hA1, hkv⟩
    obtain ⟨LL, h5, h6⟩ := up R ihR a hx _ hprt' hv1
    exact ⟨.dot LL, by simp [LLn.erase, h5], h6⟩
  | br u d R ihu ihd ihR =>
    intro hA
    refine ⟨fun x hx c₀ v c' hc hc' hd hv => ?_, by simp⟩
    cases hA with
    | @br u d R hu hd' hR =>
    obtain ⟨hv1, hv2⟩ := ctx hc hv hd
    simp only [sl] at hv1
    have bU := blc_sl P (.dot u)
    have bD := blc_sl P (.dot d)
    have bR := blc_sl P (.dot R)
    have bH := blc_hs P
    simp only [sl] at bU bD bR
    obtain ⟨a, u₁, b, z, rfl, hab, h1, h2⟩ := hv1.op_inv
      (bH.append ((bH.append (bU.append (bD.append bH))).wrap (bH.append bR)))
    obtain rfl := h2.nil_inv
    obtain ⟨F1, u₂, rfl, hF1, h3⟩ := h1.app_inv bH
    obtain ⟨e, u₃, f, u₄, rfl, hef, h4, h5⟩ := h3.op_inv (bH.append (bU.append (bD.append bH)))
    obtain ⟨F2, W, rfl, hF2, hW⟩ := h5.app_inv bH
    obtain ⟨F4, u₅, rfl, hF4, h6⟩ := h4.app_inv bH
    obtain ⟨U, u₆, rfl, hU, h7⟩ := h6.app_inv bU
    obtain ⟨D, F5, rfl, hD, hF5⟩ := h7.app_inv bD
    obtain ⟨aU, qU, _, _, _, _, oU, _, _, _, pU⟩ := port_inv h hl hk (R := u) hU
    obtain ⟨aD, qD, _, _, _, _, oD, _, _, _, pD⟩ := port_inv h hl hk (R := d) hD
    obtain ⟨aW, qW, _, _, _, _, oW, _, _, _, pW⟩ := port_inv h hl hk (R := R) hW
    obtain ⟨kU, fU⟩ := hU.fold
    obtain ⟨kD, fD⟩ := hD.fold
    obtain ⟨kW, fW⟩ := hW.fold
    -- conclusion from the labels
    have fin : ∀ y, a = x → b = x.comp → f = e.comp → (e = .A ∨ e = .U) → Vert y →
        (aU, qU) = (y, .A) → (aD, qD) = (y.comp, .A) → (aW, qW) = (x, .A) →
        FW m.θ k P.fill x.comp F1 → FW m.θ k P.fill x F2 → FW m.θ k P.fill y F4 →
        FW m.θ k P.fill y.comp F5 →
        ∃ LL : LLn, LL.erase = .br (.dot u) (.dot d) (.dot R) ∧ LabW m.θ k P x LL
          (a :: ((F1 ++ e :: ((F4 ++ (U ++ (D ++ F5))) ++ f :: (F2 ++ W))) ++ [b])) := by
      rintro y rfl rfl rfl he hy e1 e2 e3 g1 g2 g4 g5
      rw [e1] at pU; rw [e2] at pD; rw [e3] at pW
      obtain ⟨Lu, i1, i2⟩ := (ihu hu).2 u rfl y hy U pU hU
      obtain ⟨Ld, j1, j2⟩ := (ihd hd').2 d rfl y.comp hy.comp D pD hD
      obtain ⟨LR, l1, l2⟩ := (ihR hR).2 R rfl a hx W pW hW
      obtain ⟨s, rfl⟩ : ∃ s, y = dir a s := by
        rcases hx with rfl | rfl <;> rcases hy with rfl | rfl
        · exact ⟨false, rfl⟩
        · exact ⟨true, rfl⟩
        · exact ⟨true, rfl⟩
        · exact ⟨false, rfl⟩
      obtain ⟨o, rfl⟩ : ∃ o, e = bl o := by
        rcases he with rfl | rfl
        · exact ⟨false, rfl⟩
        · exact ⟨true, rfl⟩
      exact ⟨.br o s (.dot Lu) (.dot Ld) (.dot LR), by simp [LLn.erase, i1, j1, l1],
        .br g1 g2 g4 g5 i2 j2 l2⟩
    have hdr := hd.rel
    have hv2r := hv2.rel
    simp only [sl] at hv2r
    cases hfl : P.fill
    · -- no fillers
      have hs0 : hs P = [] := by simp [hs, hfl]
      rw [hs0] at hF1 hF2 hF4 hF5
      obtain rfl := hF1.nil_inv
      obtain rfl := hF2.nil_inv
      obtain rfl := hF4.nil_inv
      obtain rfl := hF5.nil_inv
      rw [hfl] at h
      rcases h with ⟨hθ, _, wt, hw, q, hq⟩ | ⟨_, hw⟩
      swap
      · simp at hw
      have hE := Fold.pair (m := m) e f (by omega) (by omega) (fU.append fD) .nil
      have := loc_br0 (c' := c') hθ (by rw [hq]; exact all_mem (all_mem down0 hw) (mem_N4 q))
        (by rw [hq]; exact br0 hw q) hk hx hc pU pD pW oU oD oW hE fW hab hef
        (by rw [hc.length, ← hl, hc']; simpa [sl, hs0] using hdr)
        (by rw [hc.length, ← hl]; simpa [sl, hs0] using hv2r)
      obtain ⟨g1, g2, g3, g4, g5, y, hy, g6, g7⟩ := this
      rw [hfl] at fin
      exact fin y g1 g2 g3 g5 hy g6 g7 g4 (by simp [FW]) (by simp [FW]) (by simp [FW]) (by simp [FW])
    · have hw : m.wt = wcWt := by
        rcases h with ⟨_, hw, _⟩ | ⟨hw, _⟩
        · simp [hfl] at hw
        · exact hw
      obtain rfl : f = e.comp := by
        rw [hw] at hef
        exact (wcWt_pos e f).1 (by omega)
      obtain ⟨a1, q1, c1, rfl, o1, hc1, p1⟩ := filler_inv h hl hk hfl hF1
      obtain ⟨a2, q2, c2, rfl, o2, hc2, p2⟩ := filler_inv h hl hk hfl hF2
      obtain ⟨a4, q4, c4, rfl, o4, hc4, p4⟩ := filler_inv h hl hk hfl hF4
      obtain ⟨a5, q5, c5, rfl, o5, hc5, p5⟩ := filler_inv h hl hk hfl hF5
      obtain ⟨k1, f1⟩ := hF1.fold
      obtain ⟨k2, f2⟩ := hF2.fold
      obtain ⟨k4, f4⟩ := hF4.fold
      obtain ⟨k5, f5⟩ := hF5.fold
      have hE := Fold.pair (m := m) e e.comp (by omega) (by
          simp [hc4.length, clen]; omega) (f4.append (fU.append (fD.append f5))) .nil
      have := loc_br1 (c' := c') hw hk hx hc (by rw [hc']; exact hr) p1 p2 p4 p5 pU pD pW o1 o2 o4 o5
        oU oD oW f2 f5 fU fD hE fW hab
        (by rw [hc.length, ← hl, hc']; simpa [sl] using hdr)
        (by rw [hc.length, ← hl]; simpa [sl] using hv2r)
      obtain ⟨g1, g2, ⟨g4, g5, y, hy, g6, g7⟩, g8, g9, g10, g11⟩ := this
      rw [hfl] at fin
      rw [g6] at g10; rw [g7] at g11
      injection g8 with r1 r2
      injection g9 with r3 r4
      injection g10 with r5 r6
      injection g11 with r7 r8
      subst r2 r4 r6 r8
      refine fin y g1 g2 rfl g5 hy g6 g7 g4 ?_ ?_ ?_ ?_ <;> simp only [FW, ite_true]
      · exact ⟨c1, hc1, by rw [r1]⟩
      · exact ⟨c2, hc2, by rw [r3]⟩
      · exact ⟨c4, hc4, by rw [r5]⟩
      · exact ⟨c5, hc5, by rw [r7]⟩

end RNAComplexity
