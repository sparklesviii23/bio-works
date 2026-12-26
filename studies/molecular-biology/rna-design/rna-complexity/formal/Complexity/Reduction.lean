import Complexity.Swap
import Complexity.Complete

/-!
# The reduction from NAE-3-SAT

The spine has one bridge for every clause `c`, and two bridges `V v`, `N v` for
every variable `v`.  Equal orientation of two bridges that see each other is
impossible.  `V v` and `N v` always see each other, so they have opposite
orientations.  The bridge of a clause `(a, b, d)` sees `N a`, and, depending on
which of its two lines runs upwards, it sees `V b` or `V d`.  Hence a labelling
without conflicts exists if and only if `v(b) ≠ v(a)` or `v(d) ≠ v(a)` for every
clause.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

attribute [-simp] RNA.Nucleotide.comp

/-- A not-all-equal formula: `n` variables and clauses of three variables.  A
variable may occur more than once in a clause. -/
structure NAE3 where
  n : ℕ
  cls : List (Fin n × Fin n × Fin n)

/-- Some assignment gives both values in every clause. -/
def NAE3.Sat (φ : NAE3) : Prop :=
  ∃ a : Fin φ.n → Bool, ∀ c ∈ φ.cls, ¬ (a c.1 = a c.2.1 ∧ a c.2.1 = a c.2.2)

/-- Main bridges. -/
inductive El
  | K (c : ℕ)
  | V (v : ℕ)
  | N (v : ℕ)
  deriving DecidableEq

namespace NAE3

variable (φ : NAE3)

/-- Level of the first variable bridge. -/
def B : ℕ := 4 * φ.cls.length + 6 * φ.n + 2

/-- Number of entries of every line. -/
def len : ℕ := φ.B + 6 * φ.n + 1

/-- Level of a main bridge on the spine. -/
def lev : El → ℕ
  | .K c => 2 * c + 2
  | .V v => φ.B + 6 * v
  | .N v => φ.B + 6 * v + 2

def Valid : El → Prop
  | .K c => c < φ.cls.length
  | .V v => v < φ.n
  | .N v => v < φ.n

/-- The main bridge at a level. -/
def mainAt (l : ℕ) : Option El :=
  if l % 2 = 0 ∧ 2 ≤ l ∧ l ≤ 2 * φ.cls.length then some (.K ((l - 2) / 2))
  else if φ.B ≤ l ∧ l < φ.B + 6 * φ.n then
    if (l - φ.B) % 6 = 0 then some (.V ((l - φ.B) / 6))
    else if (l - φ.B) % 6 = 2 then some (.N ((l - φ.B) / 6)) else none
  else none

/-- The clause with index `c` satisfies `p`. -/
def clause (c : ℕ) (p : ℕ → ℕ → ℕ → Bool) : Bool :=
  match φ.cls[c]? with
  | some q => p q.1.val q.2.1.val q.2.2.val
  | none => false

/-- Does line `side` of the bridge `e` have a cluster at offset `t`? -/
def isDot (e : El) (side : Bool) (t : ℕ) : Bool :=
  decide (t % 2 = 1) ||
  match e with
  | .K c => φ.clause c fun a b d =>
      decide (φ.lev e + t = φ.lev (.N a)) || decide (φ.lev e + t = φ.lev (.V (if side then d else b)))
  | .V v => decide (t = 2) || (match φ.mainAt (φ.lev e - t) with
      | some (.K c) => φ.clause c fun _ b d => decide (b = v) || decide (d = v)
      | _ => false)
  | .N v => decide (t = 2) || (match φ.mainAt (φ.lev e - t) with
      | some (.K c) => φ.clause c fun a _ _ => decide (a = v)
      | _ => false)

end NAE3

/-- The line with entries `g t, g (t + 1), …`. -/
def mkLn (g : ℕ → Option (Ln × Ln)) : ℕ → ℕ → Ln
  | _, 0 => .nil
  | t, k + 1 => match g t with
    | none => .dot (mkLn g (t + 1) k)
    | some (u, d) => .br u d (mkLn g (t + 1) k)

def mkLL (g : ℕ → Option (Bool × Bool × LLn × LLn)) : ℕ → ℕ → LLn
  | _, 0 => .nil
  | t, k + 1 => match g t with
    | none => .dot (mkLL g (t + 1) k)
    | some (o, s, u, d) => .br o s u d (mkLL g (t + 1) k)

/-- A dummy bridge has two lines with one cluster. -/
def unitLn : Ln := .dot .nil

namespace NAE3

variable (φ : NAE3)

def side (e : El) (b : Bool) : Ln :=
  mkLn (fun t => if φ.isDot e b t then none else some (unitLn, unitLn)) 1 φ.len

/-- The spine of the formula. -/
def spine : Ln :=
  mkLn (fun l => (φ.mainAt l).map fun e => (φ.side e false, φ.side e true)) 1 φ.len

end NAE3

/-! ### Levels -/

namespace NAE3

variable {φ : NAE3}

theorem mainAt_lev {e : El} (h : φ.Valid e) : φ.mainAt (φ.lev e) = some e := by
  have hB : φ.B = 4 * φ.cls.length + 6 * φ.n + 2 := rfl
  cases e with
  | K c =>
    have h : c < φ.cls.length := h
    have hl : φ.lev (.K c) = 2 * c + 2 := rfl
    generalize φ.lev (.K c) = l at hl ⊢
    unfold mainAt
    rw [ite_eq_left (by omega)]
    congr 2; omega
  | V v =>
    have h : v < φ.n := h
    have hl : φ.lev (.V v) = φ.B + 6 * v := rfl
    generalize φ.lev (.V v) = l at hl ⊢
    unfold mainAt
    rw [ite_eq_right (by omega), ite_eq_left (by omega), ite_eq_left (by omega)]
    congr 2; omega
  | N v =>
    have h : v < φ.n := h
    have hl : φ.lev (.N v) = φ.B + 6 * v + 2 := rfl
    generalize φ.lev (.N v) = l at hl ⊢
    unfold mainAt
    rw [ite_eq_right (by omega), ite_eq_left (by omega), ite_eq_right (by omega),
      ite_eq_left (by omega)]
    congr 2; omega

theorem of_mainAt {l : ℕ} {e : El} (h : φ.mainAt l = some e) : φ.Valid e ∧ φ.lev e = l := by
  unfold mainAt at h
  split at h
  · injection h with h; subst h; simp only [Valid, lev]; omega
  · split at h
    · split at h
      · injection h with h; subst h; simp only [Valid, lev]; omega
      · split at h
        · injection h with h; subst h; simp only [Valid, lev]; omega
        · simp at h
    · simp at h

theorem mainAt_none {l : ℕ} (h : ∀ e, φ.Valid e → φ.lev e ≠ l) : φ.mainAt l = none := by
  rcases h' : φ.mainAt l with _ | e
  · rfl
  · have := of_mainAt h'; exact absurd this.2 (h e this.1)

theorem lev_inj {e e' : El} (h : φ.Valid e) (h' : φ.Valid e') (hl : φ.lev e = φ.lev e') : e = e' := by
  have := mainAt_lev h
  rw [hl, mainAt_lev h'] at this
  injection this with this; exact this.symm

theorem lev_even (e : El) : φ.lev e % 2 = 0 := by
  cases e <;> simp only [lev, B] <;> omega

theorem lev_lt {e : El} (h : φ.Valid e) : 2 ≤ φ.lev e ∧ φ.lev e < φ.len := by
  cases e <;> simp only [Valid, lev, len, B] at * <;> omega

theorem clause_iff {c : ℕ} {p : ℕ → ℕ → ℕ → Bool} : φ.clause c p = true ↔
    ∃ q, φ.cls[c]? = some q ∧ p q.1.val q.2.1.val q.2.2.val = true := by
  unfold clause
  split
  · rename_i q hq; simp [hq]
  · rename_i hq; simp [hq]

end NAE3

/-! ### Shape of the built lines -/

theorem erase_mkLL (g : ℕ → Option (Bool × Bool × LLn × LLn)) (g' : ℕ → Option (Ln × Ln))
    (h : ∀ t, g' t = (g t).map fun q => (q.2.2.1.erase, q.2.2.2.erase)) :
    ∀ k t, (mkLL g t k).erase = mkLn g' t k := by
  intro k
  induction k with
  | zero => intro t; rfl
  | succ k ih =>
    intro t
    simp only [mkLL, mkLn]
    rw [h t]
    rcases g t with _ | ⟨o, s, u, d⟩
    · simp [LLn.erase, ih]
    · simp [LLn.erase, ih]

/-- Alternating lines: bridges only at even positions, and the last position is odd. -/
theorem alt_mkLn {g : ℕ → Option (Ln × Ln)}
    (hg : ∀ t u d, g t = some (u, d) → t % 2 = 0 ∧ Alt u ∧ Alt d ∧ (∃ u', u = .dot u') ∧
      (∃ d', d = .dot d')) :
    ∀ k t, (t + k) % 2 = 0 → Alt (mkLn g t k) := by
  intro k
  induction k using Nat.strong_induction_on with
  | _ k ih =>
    intro t hk
    rcases k with _ | k
    · exact .nil
    · simp only [mkLn]
      rcases hgt : g t with _ | ⟨u, d⟩
      · exact .dot (ih k (by omega) (t + 1) (by omega))
      · obtain ⟨h1, h2, h3, ⟨u', rfl⟩, ⟨d', rfl⟩⟩ := hg t u d hgt
        obtain ⟨k, rfl⟩ : ∃ k', k = k' + 1 := ⟨k - 1, by omega⟩
        have h4 : g (t + 1) = none := by
          rcases h5 : g (t + 1) with _ | ⟨u, d⟩
          · rfl
          · have := (hg _ _ _ h5).1; omega
        have h6 := ih (k + 1) (by omega) (t + 1) (by omega)
        simp only [mkLn, h4] at h6 ⊢
        exact .br h2 h3 h6

namespace NAE3

variable (φ : NAE3)

theorem isDot_odd {e : El} {b : Bool} {t : ℕ} (h : t % 2 = 1) : φ.isDot e b t = true := by
  simp [isDot, h]

theorem side_dot (e : El) (b : Bool) : ∃ R, φ.side e b = .dot R := by
  unfold side len
  rw [show φ.B + 6 * φ.n + 1 = (φ.B + 6 * φ.n) + 1 from rfl]
  simp only [mkLn, φ.isDot_odd (show 1 % 2 = 1 from rfl), ite_true]
  exact ⟨_, rfl⟩

theorem alt_side (e : El) (b : Bool) : Alt (φ.side e b) := by
  refine alt_mkLn ?_ _ _ (by unfold len B; omega)
  intro t u d h
  split at h
  · simp at h
  · rename_i hd
    injection h with h
    injection h with h1 h2
    subst h1; subst h2
    refine ⟨?_, .dot .nil, .dot .nil, ⟨_, rfl⟩, ⟨_, rfl⟩⟩
    by_contra hc
    exact hd (φ.isDot_odd (by omega))

theorem alt_spine : Alt φ.spine := by
  refine alt_mkLn ?_ _ _ (by unfold len B; omega)
  intro t u d h
  rcases hm : φ.mainAt t with _ | e
  · simp [hm] at h
  · simp only [hm, Option.map_some, Option.some.injEq, Prod.mk.injEq] at h
    obtain ⟨rfl, rfl⟩ := h
    have := of_mainAt hm
    exact ⟨by rw [← this.2]; exact lev_even e, φ.alt_side e _, φ.alt_side e _, φ.side_dot e _,
      φ.side_dot e _⟩

theorem spine_dot : ∃ R, φ.spine = .dot R := by
  unfold spine len
  rw [show φ.B + 6 * φ.n + 1 = (φ.B + 6 * φ.n) + 1 from rfl]
  have : φ.mainAt 1 = none := mainAt_none fun e he => by
    have := (lev_lt he).1; omega
  simp only [mkLn, this, Option.map_none]
  exact ⟨_, rfl⟩

end NAE3

/-! ### Cutting a labelled line -/

theorem cut_some {g : ℕ → Option (Ln × Ln)} : ∀ (k t i : ℕ) (L : LLn), L.erase = mkLn g t k → i < k →
    ∀ u d, g (t + i) = some (u, d) → ∃ S o s U D R, L = app S (.br o s U D R) ∧ S.length = i ∧
      U.erase = u ∧ D.erase = d ∧ R.erase = mkLn g (t + i + 1) (k - i - 1) := by
  intro k
  induction k with
  | zero => intro t i L _ hi; omega
  | succ k ih =>
    intro t i L hL hi u d hg
    simp only [mkLn] at hL
    rcases i with _ | i
    · simp only [Nat.add_zero] at hg
      rw [hg] at hL
      cases L with
      | nil => simp [LLn.erase] at hL
      | dot R => simp [LLn.erase] at hL
      | br o s U D R =>
        simp only [LLn.erase, Ln.br.injEq] at hL
        exact ⟨[], o, s, U, D, R, rfl, rfl, hL.1, hL.2.1, by simpa using hL.2.2⟩
    · have hg' : g (t + 1 + i) = some (u, d) := by rw [← hg]; congr 1; omega
      have hk : k + 1 - (i + 1) - 1 = k - i - 1 := by omega
      have ht : t + (i + 1) + 1 = t + 1 + i + 1 := by omega
      rw [hk, ht]
      cases L with
      | nil => split at hL <;> simp [LLn.erase] at hL
      | dot R =>
        split at hL
        · simp only [LLn.erase, Ln.dot.injEq] at hL
          obtain ⟨S, o, s, U, D, R', rfl, h1, h2, h3, h4⟩ := ih (t + 1) i R hL (by omega) u d hg'
          exact ⟨.dot :: S, o, s, U, D, R', rfl, by simp [h1], h2, h3, h4⟩
        · simp [LLn.erase] at hL
      | br o' s' U' D' R =>
        split at hL
        · simp [LLn.erase] at hL
        · simp only [LLn.erase, Ln.br.injEq] at hL
          obtain ⟨S, o, s, U, D, R', rfl, h1, h2, h3, h4⟩ := ih (t + 1) i R hL.2.2 (by omega) u d hg'
          exact ⟨.br o' s' U' D' :: S, o, s, U, D, R', rfl, by simp [h1], h2, h3, h4⟩

theorem cut_none {g : ℕ → Option (Ln × Ln)} : ∀ (k t i : ℕ) (L : LLn), L.erase = mkLn g t k → i < k →
    g (t + i) = none → ∃ S R, L = app S (.dot R) ∧ S.length = i := by
  intro k
  induction k with
  | zero => intro t i L _ hi; omega
  | succ k ih =>
    intro t i L hL hi hg
    simp only [mkLn] at hL
    rcases i with _ | i
    · simp only [Nat.add_zero] at hg
      rw [hg] at hL
      cases L with
      | nil => simp [LLn.erase] at hL
      | dot R => exact ⟨[], R, rfl, rfl⟩
      | br o s U D R => simp [LLn.erase] at hL
    · have hg' : g (t + 1 + i) = none := by rw [← hg]; congr 1; omega
      cases L with
      | nil => split at hL <;> simp [LLn.erase] at hL
      | dot R =>
        split at hL
        · simp only [LLn.erase, Ln.dot.injEq] at hL
          obtain ⟨S, R', rfl, h1⟩ := ih (t + 1) i R hL (by omega) hg'
          exact ⟨.dot :: S, R', rfl, by simp [h1]⟩
        · simp [LLn.erase] at hL
      | br o' s' U' D' R =>
        split at hL
        · simp [LLn.erase] at hL
        · simp only [LLn.erase, Ln.br.injEq] at hL
          obtain ⟨S, R', rfl, h1⟩ := ih (t + 1) i R hL.2.2 (by omega) hg'
          exact ⟨.br o' s' U' D' :: S, R', rfl, by simp [h1]⟩

/-- The entry of a labelled line at a position. -/
def cellAt : LLn → ℕ → Option (Bool × Bool)
  | .nil, _ => none
  | .dot _, 0 => none
  | .dot R, i + 1 => cellAt R i
  | .br o s _ _ _, 0 => some (o, s)
  | .br _ _ _ _ R, i + 1 => cellAt R i

theorem cellAt_app (S : List Cell) (o s : Bool) (U D R : LLn) :
    cellAt (app S (.br o s U D R)) S.length = some (o, s) := by
  induction S with
  | nil => rfl
  | cons c S ih => cases c <;> simpa [app, cellAt] using ih

theorem app_app (S S' : List Cell) (L : LLn) : app S (app S' L) = app (S ++ S') L := by
  induction S with
  | nil => rfl
  | cons c S ih => cases c <;> simp [app, ih]

/-! ### Soundness -/

namespace NAE3

variable (φ : NAE3)

/-- Orientation and flip of a main bridge in a labelled spine. -/
def labOf (L : LLn) (e : El) : Bool × Bool := (cellAt L (φ.lev e - 1)).getD (false, false)

/-- Bridges that see each other have different orientations. -/
theorem conflict {m : Model} {ω : ℕ} (hω : 0 < ω) (hwc : ∀ x, m.wt x x.comp = ω) {P : Par}
    (hr : P.r = 0) (hl1 : 1 ≤ P.l) (hl : m.θ ≤ P.l) (hf : m.θ = 0 ∨ P.fill = true)
    {x : Nucleotide} {L : LLn} (hL : L.erase = φ.spine)
    (hrel : Rel m (whole P x L).word (whole P x L).str) {e e' : El} (he : φ.Valid e)
    (he' : φ.Valid e') (hlt : φ.lev e < φ.lev e')
    (h1 : φ.isDot e (φ.labOf L e).2 (φ.lev e' - φ.lev e) = true)
    (h2 : φ.isDot e' (!(φ.labOf L e').2) (φ.lev e' - φ.lev e) = true) :
    (φ.labOf L e).1 ≠ (φ.labOf L e').1 := by
  have b := lev_lt he
  have b' := lev_lt he'
  have g1 : (fun l => (φ.mainAt l).map fun e => (φ.side e false, φ.side e true)) (1 + (φ.lev e - 1)) =
      some (φ.side e false, φ.side e true) := by
    simp only
    rw [show 1 + (φ.lev e - 1) = φ.lev e by omega, mainAt_lev he]; rfl
  obtain ⟨S₀, o, s, U, D, R, rfl, l0, hU, hD, hR⟩ := cut_some φ.len 1 (φ.lev e - 1) L hL (by omega) _ _ g1
  have g2 : (fun l => (φ.mainAt l).map fun e => (φ.side e false, φ.side e true))
      (1 + (φ.lev e - 1) + 1 + (φ.lev e' - φ.lev e - 1)) =
      some (φ.side e' false, φ.side e' true) := by
    simp only
    rw [show 1 + (φ.lev e - 1) + 1 + (φ.lev e' - φ.lev e - 1) = φ.lev e' by omega, mainAt_lev he']; rfl
  obtain ⟨S₂, o', s', U', D', S₃, rfl, l2, hU', hD', _⟩ := cut_some _ _ (φ.lev e' - φ.lev e - 1) R hR
    (by omega) _ _ g2
  have e1 : φ.labOf (app S₀ (.br o s U D (app S₂ (.br o' s' U' D' S₃)))) e = (o, s) := by
    unfold labOf; rw [← l0, cellAt_app]; rfl
  have e2 : φ.labOf (app S₀ (.br o s U D (app S₂ (.br o' s' U' D' S₃)))) e' = (o', s') := by
    unfold labOf
    have : app S₀ (.br o s U D (app S₂ (.br o' s' U' D' S₃))) =
        app (S₀ ++ .br o s U D :: S₂) (.br o' s' U' D' S₃) := by
      rw [← app_app]; rfl
    rw [this, show φ.lev e' - 1 = (S₀ ++ .br o s U D :: S₂).length by simp; omega, cellAt_app]; rfl
  rw [e1] at h1 ⊢
  rw [e2] at h2 ⊢
  simp only at h1 h2 ⊢
  rintro rfl
  -- lines with a cluster at the right offset
  have hk : ∃ Sk Qk, (if s then D else U) = app Sk (.dot Qk) ∧ Sk.length = S₂.length := by
    rw [l2]
    refine cut_none φ.len 1 _ _ (g := fun t => if φ.isDot e s t then none else some (unitLn, unitLn)) ?_
      (by omega) ?_
    · cases s
      · exact hU
      · exact hD
    · rw [show 1 + (φ.lev e' - φ.lev e - 1) = φ.lev e' - φ.lev e by omega, h1]; rfl
  have hm : ∃ Sm Qm, (if s' then U' else D') = app Sm (.dot Qm) ∧ Sm.length = S₂.length := by
    rw [l2]
    refine cut_none φ.len 1 _ _ (g := fun t => if φ.isDot e' (!s') t then none else some (unitLn, unitLn)) ?_
      (by omega) ?_
    · cases s'
      · exact hD'
      · exact hU'
    · rw [show 1 + (φ.lev e' - φ.lev e - 1) = φ.lev e' - φ.lev e by omega, h2]; rfl
  obtain ⟨Sk, Qk, hk, lk⟩ := hk
  obtain ⟨Sm, Qm, hm, lm⟩ := hm
  exact no_swap hω hwc hr hl1 hl hf (hL ▸ φ.alt_spine) hk hm lk lm hrel

/-- **Soundness for labelled spines.** -/
theorem sat_of_rel {m : Model} {ω : ℕ} (hω : 0 < ω) (hwc : ∀ x, m.wt x x.comp = ω) {P : Par}
    (hr : P.r = 0) (hl1 : 1 ≤ P.l) (hl : m.θ ≤ P.l) (hf : m.θ = 0 ∨ P.fill = true)
    {x : Nucleotide} {L : LLn} (hL : L.erase = φ.spine)
    (hrel : Rel m (whole P x L).word (whole P x L).str) : φ.Sat := by
  have con := fun {e e'} => φ.conflict hω hwc hr hl1 hl hf hL hrel (e := e) (e' := e')
  refine ⟨fun v => (φ.labOf L (.V v.val)).1, ?_⟩
  intro q hq
  obtain ⟨c, hc, hqc⟩ := List.getElem_of_mem hq
  obtain ⟨⟨a, b, d⟩⟩ : Nonempty (Fin φ.n × Fin φ.n × Fin φ.n) := ⟨q⟩
  obtain ⟨a, b, d⟩ := q
  have hcl : φ.cls[c]? = some (a, b, d) := by rw [List.getElem?_eq_getElem hc, hqc]
  have hK : φ.Valid (.K c) := hc
  -- `V a` against `N a`
  have h1 := con (e := .V a.val) (e' := .N a.val) a.isLt a.isLt (by simp [lev])
    (by simp [isDot, lev]) (by simp [isDot, lev])
  -- the clause against `N a`
  have lt1 : ∀ e, (∃ v : Fin φ.n, e = .V v.val ∨ e = .N v.val) → φ.lev (.K c) < φ.lev e := by
    rintro e ⟨v, rfl | rfl⟩ <;> simp only [lev, B] <;> omega
  have back : ∀ e, φ.lev (.K c) < φ.lev e →
      φ.mainAt (φ.lev e - (φ.lev e - φ.lev (.K c))) = some (.K c) := by
    intro e he
    rw [show φ.lev e - (φ.lev e - φ.lev (.K c)) = φ.lev (.K c) by omega]
    exact mainAt_lev hK
  have l1 := lt1 (.N a.val) ⟨a, Or.inr rfl⟩
  have h2 := con (e := .K c) (e' := .N a.val) hK a.isLt l1
    (by
      have : φ.lev (.K c) + (φ.lev (.N a.val) - φ.lev (.K c)) = φ.lev (.N a.val) := by omega
      simp [isDot, clause, hcl, this])
    (by simp [isDot, back _ l1, clause, hcl])
  -- the clause against the variable selected by its flip
  have h3 : ∀ v : Fin φ.n, v = (if (φ.labOf L (.K c)).2 then d else b) →
      (φ.labOf L (.K c)).1 ≠ (φ.labOf L (.V v.val)).1 := by
    intro v hv
    have l2 := lt1 (.V v.val) ⟨v, Or.inl rfl⟩
    refine con (e := .K c) (e' := .V v.val) hK v.isLt l2 ?_ ?_
    · have e1 : φ.lev (.K c) + (φ.lev (.V v.val) - φ.lev (.K c)) = φ.lev (.V v.val) := by omega
      have e2 : (if (φ.labOf L (.K c)).2 then d.val else b.val) = v.val := by
        rw [hv]; split <;> rfl
      simp only [isDot, clause, hcl, e1, e2, decide_true, Bool.or_true]
    · have : b.val = v.val ∨ d.val = v.val := by
        rw [hv]; split
        · exact Or.inr rfl
        · exact Or.inl rfl
      simp only [isDot, back _ l2, clause, hcl]
      rcases this with h | h <;> simp [h]
  rintro ⟨e1, e2⟩
  simp only at e1 e2
  have h4 := h3 _ rfl
  revert h1 h2 h4 e1 e2
  cases (φ.labOf L (.K c)).2 <;> simp only [Bool.false_eq_true, ite_false, ite_true] <;>
    cases (φ.labOf L (.V a.val)).1 <;> cases (φ.labOf L (.N a.val)).1 <;>
    cases (φ.labOf L (.K c)).1 <;> cases (φ.labOf L (.V b.val)).1 <;>
    cases (φ.labOf L (.V d.val)).1 <;> simp

end NAE3

end RNAComplexity
