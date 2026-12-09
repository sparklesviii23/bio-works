import Complexity.Reduction

/-!
# Both directions of the reduction

`reduce P p φ` is the dot-bracket string of the target.  This file proves

* `sound`: if some word designs `reduce P p φ`, then `φ` is satisfiable;
* `complete`: if `φ` is satisfiable, then an explicit word designs `reduce P p φ`.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

attribute [-simp] RNA.Nucleotide.comp

/-- String of the padding stack. -/
def padS : ℕ → List Br
  | 0 => []
  | p + 1 => [.op, .op, .op] ++ (padS p ++ [.cl, .cl, .cl])

theorem padF_str (p : ℕ) (k : FT) : (padF p k).str = padS p ++ k.str := by
  induction p generalizing k with
  | zero => rfl
  | succ p ih => simp [padF, FT.str, padS, ih]

theorem blc_padS (p : ℕ) : Blc (padS p) := by
  induction p with
  | zero => exact .nil
  | succ p ih =>
    have := ((ih.wrap .nil).wrap .nil).wrap .nil
    simpa [padS] using this

/-- **The reduction.**  The output is a dot-bracket string. -/
def reduce (P : Par) (p : ℕ) (φ : NAE3) : List Br := padS p ++ (Ds P.l ++ sl P φ.spine)

theorem final_str (P : Par) (p : ℕ) {L : LLn} {φ : NAE3} (h : L.erase = φ.spine) :
    (final P p L).str = reduce P p φ := by
  rw [final, padF_str, whole_str, h, tgt_sl, reduce]

/-- **Soundness.** -/
theorem sound {m : Model} {P : Par} {k : ℕ} (h : Base m P.fill) (hl : P.l = clen m.θ k) (hk : 3 ≤ k)
    (hkθ : m.θ ≤ k) (hr : m.θ ≤ P.r) (p : ℕ) (φ : NAE3) {w : List Nucleotide}
    (hd : DesL m w (reduce P p φ)) : φ.Sat := by
  obtain ⟨_, w', _, _, hd'⟩ := hd.app_inv (blc_padS p)
  rw [← tgt_sl] at hd'
  obtain ⟨R, hR⟩ := φ.spine_dot
  have hA := φ.alt_spine
  rw [hR] at hd' hA
  obtain ⟨a, x, LL, _, e1, hrel⟩ := labelled_of_design h hl hk hr hA hd'
  obtain ⟨ω, hω, hwc⟩ := h.wc
  rw [← e1, ← whole_str (P.trim k) x LL] at hrel
  refine φ.sat_of_rel hω (hwc a) (P := P.trim k) rfl (by simp [Par.trim]; omega) hkθ ?_
    (by rw [e1, hR]) hrel
  rcases h with ⟨h1, _⟩ | ⟨_, h2⟩
  · exact Or.inl h1
  · exact Or.inr h2

/-! ### Labels of a satisfying assignment -/

namespace NAE3

variable (φ : NAE3)

/-- Value of a variable, extended by `false`. -/
def vl (a : Fin φ.n → Bool) (v : ℕ) : Bool := if h : v < φ.n then a ⟨v, h⟩ else false

/-- Flip of a main bridge: a clause `(a, b, d)` uses `b` when its value differs from that of `a`. -/
def fl (a : Fin φ.n → Bool) : El → Bool
  | .K c => φ.clause c fun p q _ => decide (φ.vl a p = φ.vl a q)
  | _ => false

/-- Orientation of a main bridge. -/
def ori (a : Fin φ.n → Bool) : El → Bool
  | .V v => φ.vl a v
  | .N v => !φ.vl a v
  | .K c => φ.clause c fun p _ _ => φ.vl a p

/-- Labelled side lines; the labels of dummy bridges are irrelevant. -/
def sideL (e : El) (b : Bool) : LLn :=
  mkLL (fun t => if φ.isDot e b t then none else some (false, false, .dot .nil, .dot .nil)) 1 φ.len

/-- The labelled spine of an assignment. -/
def spineL (a : Fin φ.n → Bool) : LLn :=
  mkLL (fun l => (φ.mainAt l).map fun e => (φ.ori a e, φ.fl a e, φ.sideL e false, φ.sideL e true)) 1
    φ.len

theorem sideL_erase (e : El) (b : Bool) : (φ.sideL e b).erase = φ.side e b := by
  refine erase_mkLL _ _ (fun t => ?_) _ _
  split <;> rfl

theorem spineL_erase (a : Fin φ.n → Bool) : (φ.spineL a).erase = φ.spine := by
  refine erase_mkLL _ _ (fun t => ?_) _ _
  rcases φ.mainAt t with _ | e
  · rfl
  · simp [sideL_erase]

/-- Levels of main bridges, as integers. -/
def Mn (j : ℤ) : Prop := 0 < j ∧ (φ.mainAt j.toNat).isSome

/-- Levels of variable bridges. -/
def Vr (j : ℤ) : Prop := ∃ v, φ.mainAt j.toNat = some (.V v) ∨ φ.mainAt j.toNat = some (.N v)

/-- Orientation by level; `true` means that the bridge opens with `A`. -/
def sg (a : Fin φ.n → Bool) (j : ℤ) : Bool :=
  match φ.mainAt j.toNat with
  | some e => !φ.ori a e
  | none => false

theorem mn_iff {j : ℤ} : φ.Mn j ↔ ∃ e, φ.Valid e ∧ j = φ.lev e := by
  constructor
  · rintro ⟨h1, h2⟩
    obtain ⟨e, he⟩ := Option.isSome_iff_exists.1 h2
    have := of_mainAt he
    exact ⟨e, this.1, by omega⟩
  · rintro ⟨e, he, rfl⟩
    have := lev_lt he
    refine ⟨by omega, ?_⟩
    rw [Int.toNat_natCast, mainAt_lev he]; rfl

theorem sg_lev (a : Fin φ.n → Bool) {e : El} (he : φ.Valid e) : φ.sg a (φ.lev e) = !φ.ori a e := by
  unfold sg; rw [Int.toNat_natCast, mainAt_lev he]

theorem vr_lev {e : El} (he : φ.Valid e) : φ.Vr (φ.lev e) ↔ ∃ v, e = .V v ∨ e = .N v := by
  unfold Vr
  rw [Int.toNat_natCast, mainAt_lev he]
  simp

end NAE3

/-! ### Conditions on built lines -/

theorem lineOK_mk {y : Nucleotide} {f : ℕ → Option (Bool × Bool × LLn × LLn)} {j : ℤ} (hj : Even j)
    (hy : Vert y) (hf : ∀ t q, f t = some q → t % 2 = 0 ∧ q.2.2 = (.dot .nil, .dot .nil)) :
    ∀ k t : ℕ, 1 ≤ t → LineOK y (j + lvl y * ((t : ℤ) - 1)) (mkLL f t k) := by
  have hl : lvl y = 1 ∨ lvl y = -1 := by rcases hy with rfl | rfl <;> simp [lvl, net]
  intro k
  induction k with
  | zero => intro t _; trivial
  | succ k ih =>
    intro t ht
    have e : j + lvl y * ((t : ℤ) - 1) + lvl y = j + lvl y * (((t + 1 : ℕ) : ℤ) - 1) := by
      push_cast; ring
    simp only [mkLL]
    rcases h : f t with _ | ⟨o, s, u, d⟩
    · simp only [LineOK]; rw [e]; exact ih (t + 1) (by omega)
    · obtain ⟨h1, h2⟩ := hf t _ h
      simp only [Prod.mk.injEq] at h2
      simp only [LineOK]
      rw [e]
      refine ⟨?_, h2.1, h2.2, ih (t + 1) (by omega)⟩
      rw [Int.even_iff] at hj ⊢
      rcases hl with hl | hl <;> rw [hl] <;> push_cast <;> omega

theorem memL_mk {y : Nucleotide} {f : ℕ → Option (Bool × Bool × LLn × LLn)} {j w : ℤ} :
    ∀ k t : ℕ, MemL y (w, true) (j + lvl y * ((t : ℤ) - 1)) (mkLL f t k) →
      ∃ t' : ℕ, t ≤ t' ∧ w = j + lvl y * t' ∧ f t' = none := by
  intro k
  induction k with
  | zero => intro t h; exact h.elim
  | succ k ih =>
    intro t h
    have e : j + lvl y * ((t : ℤ) - 1) + lvl y = j + lvl y * (((t + 1 : ℕ) : ℤ) - 1) := by
      push_cast; ring
    simp only [mkLL] at h
    rcases hf : f t with _ | ⟨o, s, u, d⟩
    · rw [hf] at h
      rcases h with h | h
      · simp only [Prod.mk.injEq, and_true] at h
        exact ⟨t, le_rfl, by rw [h]; ring, hf⟩
      · rw [e] at h
        obtain ⟨t', h1, h2, h3⟩ := ih (t + 1) h
        exact ⟨t', by omega, h2, h3⟩
    · rw [hf] at h
      rcases h with h | h
      · simp at h
      · rw [e] at h
        obtain ⟨t', h1, h2, h3⟩ := ih (t + 1) h
        exact ⟨t', by omega, h2, h3⟩

theorem spineOK_mk {σ : ℤ → Bool} {main V : ℤ → Prop}
    {g : ℕ → Option (Bool × Bool × LLn × LLn)} (h0 : ∀ l : ℕ, 1 ≤ l → g l = none → ¬ main l)
    (h1 : ∀ (l : ℕ) o s u d, 1 ≤ l → g l = some (o, s, u, d) → Even (l : ℤ) ∧ main l ∧ σ l = !o ∧
      LineOK (dir .C s) l u ∧ LineOK (dir .C s).comp l d ∧
      (∀ w, Even w → main w → (MemL (dir .C s) (w, true) l u ∨ MemL (dir .C s).comp (w, true) l d) →
        w ≠ l ∧ (V w → σ w ≠ σ l) ∧ (¬ V w → V l))) :
    ∀ k t : ℕ, 1 ≤ t → SpineOK σ main V .C ((t : ℤ) - 1) (mkLL g t k) := by
  have hC : lvl .C = 1 := rfl
  intro k
  induction k with
  | zero => intro t _; trivial
  | succ k ih =>
    intro t ht
    have e : (t : ℤ) - 1 + lvl .C = t := by rw [hC]; ring
    have e' : (t : ℤ) = ((t + 1 : ℕ) : ℤ) - 1 := by push_cast; ring
    simp only [mkLL]
    rcases hg : g t with _ | ⟨o, s, u, d⟩
    · simp only [SpineOK]; rw [e]
      exact ⟨h0 t ht hg, e' ▸ ih (t + 1) (by omega)⟩
    · simp only [SpineOK]; rw [e]
      obtain ⟨a1, a2, a3, a4, a5, a6⟩ := h1 t o s u d ht hg
      exact ⟨a1, a2, a3, a4, a5, a6, e' ▸ ih (t + 1) (by omega)⟩

namespace NAE3

variable (φ : NAE3)

/-- Clusters seen from a main bridge lie at levels of suitable main bridges. -/
theorem typed_side {a : Fin φ.n → Bool}
    (ha : ∀ c ∈ φ.cls, ¬ (a c.1 = a c.2.1 ∧ a c.2.1 = a c.2.2)) {e : El} (he : φ.Valid e)
    {w : ℤ} (hw : Even w) (hm : φ.Mn w) {t : ℕ} (ht : 1 ≤ t) (b : Bool)
    (hd : φ.isDot e b t = true)
    (hup : (b = φ.fl a e ∧ w = φ.lev e + t) ∨ (b = (!φ.fl a e) ∧ w = φ.lev e - t)) :
    w ≠ φ.lev e ∧ (φ.Vr w → φ.sg a w ≠ φ.sg a (φ.lev e)) ∧ (¬ φ.Vr w → φ.Vr (φ.lev e)) := by
  have hB : φ.B = 4 * φ.cls.length + 6 * φ.n + 2 := rfl
  obtain ⟨e', he', rfl⟩ := φ.mn_iff.1 hm
  have hne : (φ.lev e' : ℤ) ≠ φ.lev e := by rcases hup with ⟨_, h⟩ | ⟨_, h⟩ <;> omega
  have hteven : t % 2 = 0 := by
    have h1 := lev_even (φ := φ) e
    have h2 := lev_even (φ := φ) e'
    rcases hup with ⟨_, h⟩ | ⟨_, h⟩ <;> omega
  refine ⟨hne, ?_⟩
  rw [φ.sg_lev a he, φ.sg_lev a he', φ.vr_lev he, φ.vr_lev he']
  have hdot := hd
  simp only [isDot, show ¬ t % 2 = 1 by omega, decide_false, Bool.false_or] at hdot
  cases e with
  | K c =>
    simp only [clause_iff, Bool.or_eq_true, decide_eq_true_eq] at hdot
    obtain ⟨⟨p, q, r⟩, hq, hor⟩ := hdot
    simp only at hor
    have hcl := ha _ (List.mem_of_getElem? hq)
    have hX : ∃ X, φ.Valid X ∧ φ.lev (.K c) + t = φ.lev X ∧ (X = .N p.val ∨
        X = .V (if b then r.val else q.val)) := by
      rcases hor with h | h
      · exact ⟨.N p.val, p.isLt, h, Or.inl rfl⟩
      · refine ⟨.V (if b then r.val else q.val), ?_, h, Or.inr rfl⟩
        cases b
        · exact q.isLt
        · exact r.isLt
    obtain ⟨X, hXv, hXl, hXe⟩ := hX
    have hXB : φ.B ≤ φ.lev X := by rcases hXe with rfl | rfl <;> simp only [lev] <;> omega
    have hKc : φ.lev (.K c) ≤ 2 * φ.cls.length := by
      have : c < φ.cls.length := he
      simp only [lev]; omega
    rcases hup with ⟨hb, h⟩ | ⟨_, h⟩
    · obtain rfl : e' = X := lev_inj he' hXv (by omega)
      have hvalp : ∀ v : Fin φ.n, φ.vl a v.val = a v := by intro v; simp [vl, v.isLt]
      refine ⟨fun _ => ?_, fun hn => absurd ?_ hn⟩
      · have hK : φ.ori a (.K c) = a p := by simp [ori, clause, hq, hvalp]
        have hF : φ.fl a (.K c) = decide (a p = a q) := by simp [fl, clause, hq, hvalp]
        rw [hK]
        rcases hXe with rfl | rfl
        · simp only [ori, hvalp]; cases a p <;> simp
        · rw [hb, hF]
          by_cases hpq : a p = a q
          · simp only [hpq, decide_true, ite_true, ori, hvalp]
            have : a q ≠ a r := fun h => hcl ⟨hpq, h⟩
            revert this; cases a q <;> cases a r <;> simp
          · simp only [hpq, decide_false, Bool.false_eq_true, ite_false, ori, hvalp]
            revert hpq; cases a p <;> cases a q <;> simp
      · rcases hXe with rfl | rfl
        · exact ⟨_, Or.inr rfl⟩
        · exact ⟨_, Or.inl rfl⟩
    · exfalso
      have := (lev_lt he').1
      omega
  | V v =>
    have hv : v < φ.n := he
    have hlv : φ.lev (.V v) = φ.B + 6 * v := rfl
    refine ⟨?_, fun _ => ⟨v, Or.inl rfl⟩⟩
    simp only [Bool.or_eq_true, decide_eq_true_eq] at hdot
    rintro ⟨v', he''⟩
    have hv' : v' < φ.n := by rcases he'' with rfl | rfl <;> exact he'
    rcases hdot with rfl | hdot
    · rcases he'' with rfl | rfl
      · simp only [lev] at hup; exfalso; rcases hup with ⟨_, h⟩ | ⟨_, h⟩ <;> omega
      · simp only [lev] at hup
        obtain rfl : v' = v := by rcases hup with ⟨_, h⟩ | ⟨_, h⟩ <;> omega
        simp [ori]
    · exfalso
      split at hdot
      · rename_i c hc
        have h1 := of_mainAt hc
        have h2 : c < φ.cls.length := h1.1
        have h3 := h1.2
        simp only [lev] at h3
        rcases he'' with rfl | rfl <;> simp only [lev] at hup h3 <;>
          rcases hup with ⟨_, h⟩ | ⟨_, h⟩ <;> omega
      · simp at hdot
  | N v =>
    have hv : v < φ.n := he
    refine ⟨?_, fun _ => ⟨v, Or.inr rfl⟩⟩
    simp only [Bool.or_eq_true, decide_eq_true_eq] at hdot
    rintro ⟨v', he''⟩
    have hv' : v' < φ.n := by rcases he'' with rfl | rfl <;> exact he'
    rcases hdot with rfl | hdot
    · rcases he'' with rfl | rfl
      · simp only [lev] at hup
        obtain rfl : v' = v := by rcases hup with ⟨_, h⟩ | ⟨_, h⟩ <;> omega
        simp [ori]
      · simp only [lev] at hup; exfalso; rcases hup with ⟨_, h⟩ | ⟨_, h⟩ <;> omega
    · exfalso
      split at hdot
      · rename_i c hc
        have h1 := of_mainAt hc
        have h2 : c < φ.cls.length := h1.1
        have h3 := h1.2
        simp only [lev] at h3
        rcases he'' with rfl | rfl <;> simp only [lev] at hup h3 <;>
          rcases hup with ⟨_, h⟩ | ⟨_, h⟩ <;> omega
      · simp at hdot

/-- The labelled spine of a satisfying assignment satisfies `SpineOK`. -/
theorem spineOK {a : Fin φ.n → Bool}
    (ha : ∀ c ∈ φ.cls, ¬ (a c.1 = a c.2.1 ∧ a c.2.1 = a c.2.2)) :
    SpineOK (φ.sg a) φ.Mn φ.Vr .C 0 (φ.spineL a) := by
  have := spineOK_mk (σ := φ.sg a) (main := φ.Mn) (V := φ.Vr)
    (g := fun l => (φ.mainAt l).map fun e => (φ.ori a e, φ.fl a e, φ.sideL e false, φ.sideL e true))
    ?_ ?_ φ.len 1 le_rfl
  · unfold spineL; simpa using this
  · intro l _ hg hm
    simp only [Option.map_eq_none_iff] at hg
    rw [Mn, Int.toNat_natCast, hg] at hm
    simp at hm
  · intro l o s u d hl hg
    rcases hmn : φ.mainAt l with _ | e
    · simp [hmn] at hg
    simp only [hmn, Option.map_some, Option.some.injEq, Prod.mk.injEq] at hg
    obtain ⟨rfl, rfl, rfl, rfl⟩ := hg
    obtain ⟨he, rfl⟩ := of_mainAt hmn
    have hev : Even ((φ.lev e : ℕ) : ℤ) := by
      have := lev_even (φ := φ) e
      rw [Int.even_iff]; omega
    have hC : Vert Nucleotide.C := Or.inl rfl
    have hline : ∀ b t q, (if φ.isDot e b t then none else some (false, false, LLn.dot .nil,
        LLn.dot .nil)) = some q → t % 2 = 0 ∧ q.2.2 = (LLn.dot .nil, LLn.dot .nil) := by
      intro b t q h
      split at h
      · simp at h
      · rename_i hd
        injection h with h
        subst h
        refine ⟨?_, rfl⟩
        by_contra hc
        exact hd (φ.isDot_odd (by omega))
    have l1 := lineOK_mk hev (hC.dir (φ.fl a e)) (hline false) φ.len 1 le_rfl
    have l2 := lineOK_mk hev (hC.dir (φ.fl a e)).comp (hline true) φ.len 1 le_rfl
    simp only [Nat.cast_one, sub_self, mul_zero, add_zero] at l1 l2
    refine ⟨hev, φ.mn_iff.2 ⟨e, he, rfl⟩, φ.sg_lev a he, l1, l2, fun w hw hmw hmem => ?_⟩
    have hdirl : lvl (dir .C (φ.fl a e)) = if φ.fl a e then -1 else 1 := by
      cases φ.fl a e <;> rfl
    rcases hmem with h | h
    · obtain ⟨t, ht, e1, e2⟩ := memL_mk (j := φ.lev e) φ.len 1
        (by unfold sideL at h; simpa using h)
      have hd : φ.isDot e false t = true := by
        by_contra hc; simp [hc] at e2
      rw [hdirl] at e1
      refine φ.typed_side ha he hw hmw ht false hd ?_
      cases hf : φ.fl a e <;> simp only [hf, Bool.false_eq_true, ite_false, ite_true] at e1
      · exact Or.inl ⟨rfl, by rw [e1]; ring⟩
      · exact Or.inr ⟨rfl, by rw [e1]; ring⟩
    · obtain ⟨t, ht, e1, e2⟩ := memL_mk (j := φ.lev e) φ.len 1
        (by unfold sideL at h; simpa using h)
      have hd : φ.isDot e true t = true := by
        by_contra hc; simp [hc] at e2
      rw [lvl_comp, hdirl] at e1
      refine φ.typed_side ha he hw hmw ht true hd ?_
      cases hf : φ.fl a e <;> simp only [hf, Bool.false_eq_true, ite_false, ite_true] at e1
      · exact Or.inr ⟨rfl, by rw [e1]; ring⟩
      · exact Or.inl ⟨rfl, by rw [e1]; ring⟩

end NAE3

theorem span_zero : ∀ F : FT, Span 0 F
  | .nil => trivial
  | .dot r => span_zero r
  | .node _ c r => ⟨Nat.zero_le _, span_zero c, span_zero r⟩

/-- **Completeness.** -/
theorem complete {m : Model} {ω p : ℕ} (hm : Adm m ω) {P : Par} (hl : m.θ ≤ P.l)
    (hf : P.fill = true → 1 ≤ m.θ) (hp : m.θ = 0 ∨ p = 0) (φ : NAE3) {a : Fin φ.n → Bool}
    (ha : ∀ c ∈ φ.cls, ¬ (a c.1 = a c.2.1 ∧ a c.2.1 = a c.2.2)) :
    DesL m (final P p (φ.spineL a)).word (reduce P p φ) := by
  have hA : Alt (φ.spineL a).erase := by rw [φ.spineL_erase]; exact φ.alt_spine
  rw [← final_str P p (φ.spineL_erase a)]
  refine desL_of_unique hm ?_ (final_unique hf (σ := φ.sg a) (main := φ.Mn) (V := φ.Vr)
    (fun j hj => hj.1) p hA (φ.spineOK ha))
  rcases hp with hp | rfl
  · rw [hp]; exact FT.full _ (span_zero _)
  · exact full_whole hl _ hA .C

end RNAComplexity
