/-
Soundness of an exact interval-DP lower-bound certificate for unique optimality.

A certificate consists of three integer tables: `V i j` for the pair `(i, j)`, `R m i e` for
multiloop content on `[i, e)` with at least `m` branches, and `W i` for the exterior suffix
starting at `i`.  If the tables satisfy the local Zuker inequalities, they bound the energies of
all structures from below (`arcs_bound`, `forest_bound`).  A second pass along the target `T`
bounds all structures different from `T` (`avoidArc`, `avoidForest`).  The result is
`unique_of_check`, valid for every loop-based model, every word and every target.
Author: Pomirleanu Vlad-Andrei
-/
import Turner.Energy
namespace Turner

/-! ## Bounded quantifiers that the kernel evaluates directly -/

/-- `p s ∧ p (s+1) ∧ … ∧ p (s+c-1)` -/
def allFrom (p : Nat → Bool) : Nat → Nat → Bool
  | 0, _ => true
  | c + 1, s => p s && allFrom p c (s + 1)

theorem allFrom_spec {p : Nat → Bool} : ∀ {c s : Nat}, allFrom p c s = true →
    ∀ k, s ≤ k → k < s + c → p k = true
  | 0, s, _, k, h1, h2 => absurd h2 (by omega)
  | c + 1, s, h, k, h1, h2 => by
    simp only [allFrom, Bool.and_eq_true] at h
    by_cases hk : k = s
    · exact hk ▸ h.1
    · exact allFrom_spec h.2 k (by omega) (by omega)

/-! ## Energy as a sum over outermost pairs -/

namespace Model
variable (M : Model) (f : Nat → Base)

/-- Energy of the pair at site `i` with content `x`, including everything inside. -/
def arcE (i : Nat) (x : SS) : Int := M.loop f i x + M.loops f (i + 1) x

/-- Costs of unpaired sites and of branches in a surrounding loop. -/
structure Ctx where
  u : Int
  br : Base → Base → Int

/-- Energy of a structure in a surrounding loop. -/
def forestE (c : Ctx) : Nat → SS → Int
  | _, .nil => 0
  | i, .dot r => c.u + forestE c (i + 1) r
  | i, .arc x r => c.br (f i) (f (i + x.size + 1)) + M.arcE f i x + forestE c (i + x.size + 2) r

def mlCtx : Ctx := ⟨M.mlUnp, M.mlBranch⟩
def extCtx : Ctx := ⟨0, M.ext⟩

theorem ml_split (S : SS) : ∀ i, M.mlLoop f i S + M.loops f i S = M.forestE f M.mlCtx i S := by
  induction S with
  | nil => intro i; simp [mlLoop, loops, forestE]
  | dot r ih => intro i; have := ih (i + 1); simp only [mlLoop, loops, forestE, mlCtx] at *; omega
  | arc x r _ ihr =>
    intro i
    have := ihr (i + x.size + 2)
    simp only [mlLoop, loops, forestE, mlCtx, arcE] at *
    omega

theorem ext_split (S : SS) : ∀ i, M.extLoop f i S + M.loops f i S = M.forestE f M.extCtx i S := by
  induction S with
  | nil => intro i; simp [extLoop, loops, forestE]
  | dot r ih => intro i; have := ih (i + 1); simp only [extLoop, loops, forestE, extCtx] at *; omega
  | arc x r _ ihr =>
    intro i
    have := ihr (i + x.size + 2)
    simp only [extLoop, loops, forestE, extCtx, arcE] at *
    omega

theorem loops_of_tops (S : SS) : ∀ i, M.loops f i S = ((S.tops i).map fun p => M.arcE f p.1 p.2).sum := by
  induction S with
  | nil => intro i; simp [loops, SS.tops]
  | dot r ih => intro i; simpa [loops, SS.tops] using ih (i + 1)
  | arc x r _ ihr =>
    intro i
    have := ihr (i + x.size + 2)
    simp only [loops, SS.tops, List.map_cons, List.sum_cons, arcE] at *
    omega

theorem arcE_hairpin {i : Nat} {x : SS} (h : x.tops (i + 1) = []) :
    M.arcE f i x = M.hairpin x.size (f i) (f (i + x.size + 1)) := by
  have h2 : M.loops f (i + 1) x = 0 := by simp [loops_of_tops, h]
  rw [arcE, h2, loop, h]; simp

theorem arcE_interior {i k : Nat} {x y : SS} (h : x.tops (i + 1) = [(k, y)]) :
    M.arcE f i x = M.interior (k - (i + 1)) (i + x.size + 1 - (k + y.size + 2))
      (f i) (f (i + x.size + 1)) (f k) (f (k + y.size + 1)) + M.arcE f k y := by
  have h2 : M.loops f (i + 1) x = M.arcE f k y := by simp [loops_of_tops, h]
  rw [arcE, h2, loop, h]

theorem arcE_multi {i : Nat} {x : SS} (h : 2 ≤ (x.tops (i + 1)).length) :
    M.arcE f i x = M.mlClose (f i) (f (i + x.size + 1)) + M.forestE f M.mlCtx (i + 1) x := by
  have e := M.ml_split f x (i + 1)
  unfold arcE loop
  match ht : x.tops (i + 1), h with
  | a :: b :: t, _ => simp only; omega

/-- A pair of the model: legal letters and enough sites inside. -/
def canPair (i j : Nat) : Bool := M.legal (f i) (f j) && decide (M.theta + i + 1 ≤ j)

end Model

namespace SS

/-- Positions of outermost pairs lie inside the structure. -/
theorem tops_range (S : SS) : ∀ i k y, (k, y) ∈ S.tops i → i ≤ k ∧ k + y.size + 2 ≤ i + S.size := by
  induction S with
  | nil => intro i k y h; simp [tops] at h
  | dot r ih =>
    intro i k y h
    have := ih (i + 1) k y h
    simp only [size]; omega
  | arc x r _ ihr =>
    intro i k y h
    simp only [tops, List.mem_cons, Prod.mk.injEq] at h
    simp only [size]
    rcases h with ⟨rfl, rfl⟩ | h
    · omega
    · have := ihr _ k y h; omega

/-- A structure is determined by its size and its outermost pairs with their contents. -/
theorem eq_of_tops (S : SS) : ∀ (S' : SS) (i : Nat), S.size = S'.size → S.tops i = S'.tops i → S = S' := by
  induction S with
  | nil =>
    intro S' i h _
    cases S' <;> simp [size] at h ⊢
  | dot r ih =>
    intro S' i h ht
    cases S' with
    | nil => simp [size] at h
    | dot r' => exact congrArg dot (ih r' (i + 1) (by simpa [size] using h) ht)
    | arc x' r' =>
      exfalso
      simp only [tops] at ht
      have := tops_range r (i + 1) i x' (by rw [ht]; exact List.mem_cons_self ..)
      omega
  | arc x r _ ihr =>
    intro S' i h ht
    cases S' with
    | nil => simp [size] at h
    | dot r' =>
      exfalso
      simp only [tops] at ht
      have := tops_range r' (i + 1) i x (by rw [← ht]; exact List.mem_cons_self ..)
      omega
    | arc x' r' =>
      simp only [tops, List.cons.injEq, Prod.mk.injEq, true_and] at ht
      obtain ⟨rfl, ht⟩ := ht
      rw [ihr r' _ (by simp only [size] at h; omega) ht]

end SS

theorem Model.ok_tops (M : Model) (f : Nat → Base) (S : SS) : ∀ i, M.ok f i S = true →
    ∀ k y, (k, y) ∈ S.tops i → M.canPair f k (k + y.size + 1) = true ∧ M.ok f (k + 1) y = true := by
  induction S with
  | nil => intro i _ k y h; simp [SS.tops] at h
  | dot r ih => intro i h k y hm; exact ih (i + 1) (by simpa [ok] using h) k y hm
  | arc x r _ ihr =>
    intro i h k y hm
    simp only [ok, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [SS.tops, List.mem_cons, Prod.mk.injEq] at hm
    rcases hm with ⟨rfl, rfl⟩ | hm
    · refine ⟨?_, h.1.2⟩
      simp only [canPair, Bool.and_eq_true, decide_eq_true_eq]
      exact ⟨h.1.1.1, by omega⟩
    · exact ihr _ h.2 k y hm

/-! ## Certificates -/

structure Cert where
  V : Nat → Nat → Int
  R : Nat → Nat → Nat → Int
  W : Nat → Int

/-- Inequalities of a table `t m i` for structures on `[i, e)` with at least `m` branches. -/
structure RowValid (M : Model) (f : Nat → Base) (V : Nat → Nat → Int) (c : Model.Ctx)
    (t : Nat → Nat → Int) (e : Nat) : Prop where
  stop : t 0 e ≤ 0
  unp : ∀ m i, m ≤ 2 → i < e → t m i ≤ c.u + t m (i + 1)
  pair : ∀ m i k, m ≤ 2 → i < k → k < e → M.canPair f i k = true →
    t m i ≤ c.br (f i) (f k) + V i k + t (m - 1) (k + 1)

structure Valid (M : Model) (f : Nat → Base) (n : Nat) (c : Cert) : Prop where
  hairpin : ∀ i j, i < j → j < n → M.canPair f i j = true →
    c.V i j ≤ M.hairpin (j - (i + 1)) (f i) (f j)
  interior : ∀ i j k l, i < k → k < l → l < j → j < n → M.canPair f i j = true →
    M.canPair f k l = true →
    c.V i j ≤ M.interior (k - (i + 1)) (j - (l + 1)) (f i) (f j) (f k) (f l) + c.V k l
  multi : ∀ i j, i < j → j < n → M.canPair f i j = true →
    c.V i j ≤ M.mlClose (f i) (f j) + c.R 2 (i + 1) j
  inner : ∀ e, e ≤ n → RowValid M f c.V M.mlCtx (fun m i => c.R m i e) e
  outer : RowValid M f c.V M.extCtx (fun _ i => c.W i) n

section Sound
variable {M : Model} {f : Nat → Base} {n : Nat} {c : Cert}

theorem forest_bound {V : Nat → Nat → Int} {d : Model.Ctx} {t : Nat → Nat → Int} {e : Nat}
    (hv : RowValid M f V d t e) (S : SS) : ∀ i m, i + S.size = e → M.ok f i S = true →
    (∀ k y, (k, y) ∈ S.tops i → V k (k + y.size + 1) ≤ M.arcE f k y) →
    m ≤ 2 → m ≤ (S.tops i).length → t m i ≤ M.forestE f d i S := by
  induction S with
  | nil =>
    intro i m he _ _ _ hm
    simp only [SS.tops, List.length_nil, Nat.le_zero] at hm
    simp only [SS.size, Nat.add_zero] at he
    subst hm he
    simpa [Model.forestE] using hv.stop
  | dot r ih =>
    intro i m he hok hV h2 hm
    simp only [SS.size] at he
    have h1 := ih (i + 1) m (by omega) (by simpa [Model.ok] using hok) hV h2 hm
    have h3 := hv.unp m i h2 (by omega)
    simp only [Model.forestE]; omega
  | arc x r _ ihr =>
    intro i m he hok hV h2 hm
    simp only [SS.size] at he
    have hp := M.ok_tops f (.arc x r) i hok i x (by simp [SS.tops])
    simp only [Model.ok, Bool.and_eq_true] at hok
    simp only [SS.tops, List.length_cons] at hm
    have h1 := ihr (i + x.size + 2) (m - 1) (by omega) hok.2
      (fun k y h => hV k y (by simp [SS.tops, h])) (by omega) (by omega)
    have h3 := hv.pair m i (i + x.size + 1) h2 (by omega) (by omega) hp.1
    have h4 := hV i x (by simp [SS.tops])
    simp only [Model.forestE]
    have e1 : i + x.size + 1 + 1 = i + x.size + 2 := by omega
    rw [e1] at h3
    omega

theorem arc_bound (hv : Valid M f n c) {i : Nat} {x : SS} (hn : i + x.size + 1 < n)
    (hp : M.canPair f i (i + x.size + 1) = true) (hok : M.ok f (i + 1) x = true)
    (hV : ∀ k y, (k, y) ∈ x.tops (i + 1) → c.V k (k + y.size + 1) ≤ M.arcE f k y) :
    c.V i (i + x.size + 1) ≤ M.arcE f i x := by
  match ht : x.tops (i + 1) with
  | [] =>
    rw [M.arcE_hairpin f ht]
    have := hv.hairpin i (i + x.size + 1) (by omega) hn hp
    have e : i + x.size + 1 - (i + 1) = x.size := by omega
    rwa [e] at this
  | [(k, y)] =>
    rw [M.arcE_interior f ht]
    have hm : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
    have hr := x.tops_range _ _ _ hm
    have hk := M.ok_tops f x _ hok _ _ hm
    have h1 := hv.interior i (i + x.size + 1) k (k + y.size + 1) (by omega) (by omega) (by omega) hn hp hk.1
    have h2 := hV k y hm
    have e : k + y.size + 1 + 1 = k + y.size + 2 := by omega
    rw [e] at h1
    omega
  | a :: b :: t =>
    have hl : 2 ≤ (x.tops (i + 1)).length := by rw [ht]; simp
    rw [M.arcE_multi f hl]
    have h1 := hv.multi i (i + x.size + 1) (by omega) hn hp
    have h2 := forest_bound (hv.inner (i + x.size + 1) (by omega)) x (i + 1) 2 (by omega) hok hV (by omega) hl
    omega

/-- The table `V` bounds the energy of every pair of every structure from below. -/
theorem arcs_bound (hv : Valid M f n c) (S : SS) : ∀ i, i + S.size ≤ n → M.ok f i S = true →
    ∀ k y, (k, y) ∈ S.tops i → c.V k (k + y.size + 1) ≤ M.arcE f k y := by
  induction S with
  | nil => intro i _ _ k y h; simp [SS.tops] at h
  | dot r ih =>
    intro i hn hok k y h
    simp only [SS.size] at hn
    exact ih (i + 1) (by omega) (by simpa [Model.ok] using hok) k y h
  | arc x r ihx ihr =>
    intro i hn hok k y h
    simp only [SS.size] at hn
    have hp := M.ok_tops f (.arc x r) i hok i x (by simp [SS.tops])
    simp only [Model.ok, Bool.and_eq_true] at hok
    simp only [SS.tops, List.mem_cons, Prod.mk.injEq] at h
    rcases h with ⟨rfl, rfl⟩ | h
    · exact arc_bound hv (by omega) hp.1 hp.2 (ihx (k + 1) (by omega) hp.2)
    · exact ihr _ (by omega) hok.2 k y h

end Sound

/-! ## Structures different from the target -/

section Avoid
variable (M : Model) (f : Nat → Base) (c : Cert)

/-- Is `(k, l)` the only outermost pair in the list? -/
def isOnly (t : List (Nat × SS)) (k l : Nat) : Bool :=
  match t with
  | [(k0, y0)] => k == k0 && l == k0 + y0.size + 1
  | _ => false

/-- All pairs `(k, l)` with `lo ≤ k < l < hi`, except the pair `t` consists of, satisfy the
interior-loop inequality with threshold `θ`. -/
def interiorOK (i j : Nat) (t : List (Nat × SS)) (θ : Int) : Bool :=
  allFrom (fun k => allFrom (fun l =>
    !M.canPair f k l || isOnly t k l ||
      decide (θ ≤ M.interior (k - (i + 1)) (j - (l + 1)) (f i) (f j) (f k) (f l) + c.V k l))
    (j - (k + 1)) (k + 1)) (j - (i + 1)) (i + 1)

mutual
/-- Every content `x' ≠ y` of the pair at site `i` with the right end of `y` has energy `≥ θ`. -/
def avoidArc : Nat → Nat → SS → Int → Bool
  | 0, _, _, _ => false
  | s + 1, i, y, θ =>
    let j := i + y.size + 1
    let t := y.tops (i + 1)
    interiorOK M f c i j t θ &&
    (match t with
    | [] => decide (θ ≤ M.mlClose (f i) (f j) + c.R 2 (i + 1) j)
    | [(k, z)] =>
        decide (θ ≤ M.hairpin y.size (f i) (f j)) &&
        decide (θ ≤ M.mlClose (f i) (f j) + c.R 2 (i + 1) j) &&
        avoidArc s k z (θ - M.interior (k - (i + 1)) (j - (k + z.size + 2)) (f i) (f j) (f k) (f (k + z.size + 1)))
    | _ :: _ :: _ =>
        decide (θ ≤ M.hairpin y.size (f i) (f j)) &&
        avoidForest s M.mlCtx (fun m i => c.R m i j) 2 (i + 1) y (θ - M.mlClose (f i) (f j)))
/-- Every structure `S' ≠ y` on the interval of `y` with at least `m` branches has energy `≥ θ`. -/
def avoidForest : Nat → Model.Ctx → (Nat → Nat → Int) → Nat → Nat → SS → Int → Bool
  | 0, _, _, _, _, _, _ => false
  | s + 1, d, t, m, i, y, θ =>
    match y with
    | .nil => true
    | .dot r =>
        allFrom (fun k => !M.canPair f i k ||
          decide (θ ≤ d.br (f i) (f k) + c.V i k + t (m - 1) (k + 1))) r.size (i + 1) &&
        avoidForest s d t m (i + 1) r (θ - d.u)
    | .arc x r =>
        let k0 := i + x.size + 1
        decide (θ ≤ d.u + t m (i + 1)) &&
        allFrom (fun k => k == k0 || !M.canPair f i k ||
          decide (θ ≤ d.br (f i) (f k) + c.V i k + t (m - 1) (k + 1))) (x.size + r.size + 1) (i + 1) &&
        avoidArc s i x (θ - d.br (f i) (f k0) - t (m - 1) (k0 + 1)) &&
        avoidForest s d t (m - 1) (k0 + 1) r (θ - d.br (f i) (f k0) - c.V i k0)
end
end Avoid

section AvoidSound
variable {M : Model} {f : Nat → Base} {n : Nat} {c : Cert}

theorem interiorOK_spec {i j : Nat} {t : List (Nat × SS)} {θ : Int}
    (h : interiorOK M f c i j t θ = true) {k l : Nat} (hik : i < k) (hkl : k < l) (hlj : l < j)
    (hp : M.canPair f k l = true) (hne : isOnly t k l = false) :
    θ ≤ M.interior (k - (i + 1)) (j - (l + 1)) (f i) (f j) (f k) (f l) + c.V k l := by
  have h1 := allFrom_spec h k (by omega) (by omega)
  have h2 := allFrom_spec h1 l (by omega) (by omega)
  simpa [hp, hne] using h2

theorem avoid_sound (hv : Valid M f n c) : ∀ s : Nat,
    (∀ i y θ x', avoidArc M f c s i y θ = true → x'.size = y.size → i + y.size + 1 < n →
      M.ok f (i + 1) x' = true → x' ≠ y → θ ≤ M.arcE f i x') ∧
    (∀ d t m i y θ S, avoidForest M f c s d t m i y θ = true → RowValid M f c.V d t (i + y.size) →
      S.size = y.size → i + y.size ≤ n → M.ok f i S = true → S ≠ y → m ≤ 2 →
      m ≤ (S.tops i).length → θ ≤ M.forestE f d i S) := by
  intro s
  induction s with
  | zero => exact ⟨fun _ _ _ _ h => by simp [avoidArc] at h, fun _ _ _ _ _ _ _ h => by simp [avoidForest] at h⟩
  | succ s ih =>
    obtain ⟨ihA, ihF⟩ := ih
    refine ⟨?_, ?_⟩
    · intro i y θ x' h hs hn hok hne
      simp only [avoidArc, Bool.and_eq_true] at h
      obtain ⟨hint, h⟩ := h
      have hV := arcs_bound hv x' (i + 1) (by omega) hok
      -- the multiloop case, when the target loop is not a multiloop
      have hml : decide (θ ≤ M.mlClose (f i) (f (i + y.size + 1)) + c.R 2 (i + 1) (i + y.size + 1)) = true →
          2 ≤ (x'.tops (i + 1)).length → θ ≤ M.arcE f i x' := by
        intro hd hl
        rw [M.arcE_multi f hl, hs]
        have h2 := forest_bound (hv.inner (i + y.size + 1) (by omega)) x' (i + 1) 2 (by omega) hok hV (by omega) hl
        have h3 := of_decide_eq_true hd
        omega
      match hx : x'.tops (i + 1) with
      | [] =>
        rw [M.arcE_hairpin f hx, hs]
        match hy : y.tops (i + 1) with
        | [] => exact absurd (SS.eq_of_tops x' y (i + 1) hs (by rw [hx, hy])) hne
        | [(k, z)] =>
          rw [hy] at h
          simp only [Bool.and_eq_true] at h
          exact of_decide_eq_true h.1.1
        | a :: b :: t =>
          rw [hy] at h
          simp only [Bool.and_eq_true] at h
          exact of_decide_eq_true h.1
      | [(k, z')] =>
        have hm : (k, z') ∈ x'.tops (i + 1) := by rw [hx]; exact List.mem_cons_self ..
        have hr := x'.tops_range _ _ _ hm
        have hk := M.ok_tops f x' _ hok _ _ hm
        rw [M.arcE_interior f hx, hs]
        by_cases ho : isOnly (y.tops (i + 1)) k (k + z'.size + 1) = true
        · match hy : y.tops (i + 1) with
          | [] => rw [hy] at ho; simp [isOnly] at ho
          | a :: b :: t => rw [hy] at ho; simp [isOnly] at ho
          | [(k0, z)] =>
            rw [hy] at ho h
            simp only [isOnly, Bool.and_eq_true, beq_iff_eq] at ho
            obtain ⟨rfl, hz⟩ := ho
            have hz : z'.size = z.size := by omega
            simp only [Bool.and_eq_true] at h
            have hzne : z' ≠ z := by
              rintro rfl
              exact hne (SS.eq_of_tops x' y (i + 1) hs (by rw [hx, hy]))
            have := ihA k z _ z' h.2 hz (by omega) hk.2 hzne
            rw [hz]
            omega
        · have h1 := interiorOK_spec hint (k := k) (l := k + z'.size + 1) (by omega) (by omega) (by omega) hk.1
            (by simpa using ho)
          have h2 := hV k z' hm
          have e : k + z'.size + 1 + 1 = k + z'.size + 2 := by omega
          rw [e] at h1
          omega
      | a :: b :: t =>
        have hl : 2 ≤ (x'.tops (i + 1)).length := by rw [hx]; simp
        match hy : y.tops (i + 1) with
        | [] => rw [hy] at h; exact hml h hl
        | [(k, z)] =>
          rw [hy] at h
          simp only [Bool.and_eq_true] at h
          exact hml h.1.2 hl
        | a' :: b' :: t' =>
          rw [hy] at h
          simp only [Bool.and_eq_true] at h
          rw [M.arcE_multi f hl, hs]
          have e : i + 1 + y.size = i + y.size + 1 := by omega
          have := ihF _ _ 2 (i + 1) y _ x' h.2 (by rw [e]; exact hv.inner _ (by omega)) hs (by omega) hok hne
            (by omega) hl
          omega
    · intro d t m i y θ S h hrow hs hn hok hne h2 hm
      have hV := arcs_bound hv S i (by omega) hok
      cases y with
      | nil =>
        cases S with
        | nil => exact absurd rfl hne
        | dot r => simp [SS.size] at hs
        | arc x r => simp [SS.size] at hs
      | dot r =>
        simp only [avoidForest, Bool.and_eq_true] at h
        simp only [SS.size] at hs hn hrow
        cases S with
        | nil => simp [SS.size] at hs
        | dot r' =>
          simp only [SS.size] at hs
          have hrow' : RowValid M f c.V d t (i + 1 + r.size) := by
            have e : i + 1 + r.size = i + (r.size + 1) := by omega
            rw [e]; exact hrow
          have := ihF d t m (i + 1) r _ r' h.2 hrow' (by omega) (by omega) (by simpa [Model.ok] using hok)
            (fun e => hne (by rw [e])) h2 hm
          simp only [Model.forestE]; omega
        | arc x' r' =>
          have hp := M.ok_tops f (.arc x' r') i hok i x' (by simp [SS.tops])
          simp only [SS.size] at hs
          simp only [SS.tops, List.length_cons] at hm
          have h3 := allFrom_spec h.1 (i + x'.size + 1) (by omega) (by omega)
          simp only [hp.1, Bool.not_true, Bool.false_or, decide_eq_true_eq] at h3
          simp only [Model.ok, Bool.and_eq_true] at hok
          have h4 := hV i x' (by simp [SS.tops])
          have h5 := forest_bound hrow r' (i + x'.size + 2) (m - 1) (by omega) hok.2
            (fun k y h => hV k y (by simp [SS.tops, h])) (by omega) (by omega)
          have e1 : i + x'.size + 1 + 1 = i + x'.size + 2 := by omega
          rw [e1] at h3
          simp only [Model.forestE]; omega
      | arc x r =>
        simp only [avoidForest, Bool.and_eq_true] at h
        obtain ⟨⟨⟨hu, hk⟩, hx⟩, hr⟩ := h
        simp only [SS.size] at hs hn hrow
        cases S with
        | nil => simp [SS.size] at hs
        | dot r' =>
          simp only [SS.size] at hs
          have h5 := forest_bound hrow r' (i + 1) m (by omega) (by simpa [Model.ok] using hok) hV h2 hm
          have h6 := of_decide_eq_true hu
          simp only [Model.forestE]; omega
        | arc x' r' =>
          have hp := M.ok_tops f (.arc x' r') i hok i x' (by simp [SS.tops])
          simp only [SS.size] at hs
          simp only [SS.tops, List.length_cons] at hm
          simp only [Model.ok, Bool.and_eq_true] at hok
          have h4 := hV i x' (by simp [SS.tops])
          have e1 : i + x'.size + 1 + 1 = i + x'.size + 2 := by omega
          have h5 := forest_bound hrow r' (i + x'.size + 2) (m - 1) (by omega) hok.2
            (fun k y h => hV k y (by simp [SS.tops, h])) (by omega) (by omega)
          by_cases hxs : x'.size = x.size
          · have e2 : i + x.size + 1 + 1 = i + x.size + 2 := by omega
            by_cases hxx : x' = x
            · subst hxx
              have hrr : r' ≠ r := fun e => hne (by rw [e])
              have hrow' : RowValid M f c.V d t (i + x'.size + 1 + 1 + r.size) := by
                have e : i + x'.size + 1 + 1 + r.size = i + (x'.size + r.size + 2) := by omega
                rw [e]; exact hrow
              have := ihF d t (m - 1) (i + x'.size + 1 + 1) r _ r' hr hrow' (by omega) (by omega)
                (by rw [e1]; exact hok.2) hrr (by omega) (by rw [e1]; omega)
              rw [e1] at this
              simp only [Model.forestE]; omega
            · have := ihA i x _ x' hx hxs (by omega) hp.2 hxx
              rw [e2] at this
              rw [hxs] at h5
              simp only [Model.forestE]
              rw [hxs]; omega
          · have h3 := allFrom_spec hk (i + x'.size + 1) (by omega) (by omega)
            have hb : (i + x'.size + 1 == i + x.size + 1) = false := by
              simp only [beq_eq_false_iff_ne, ne_eq]; omega
            simp only [hb, hp.1, Bool.not_true, Bool.false_or, decide_eq_true_eq] at h3
            rw [e1] at h3
            simp only [Model.forestE]; omega

end AvoidSound

/-! ## Decidable check -/

section Check
variable (M : Model) (f : Nat → Base) (n : Nat) (c : Cert)

/-- Inequalities for one pair `(i, j)`. -/
def pairCheck (i j : Nat) : Bool :=
  !M.canPair f i j ||
  (decide (c.V i j ≤ M.hairpin (j - (i + 1)) (f i) (f j)) &&
   decide (c.V i j ≤ M.mlClose (f i) (f j) + c.R 2 (i + 1) j) &&
   decide (c.W i ≤ M.ext (f i) (f j) + c.V i j + c.W (j + 1)) &&
   interiorOK M f c i j [] (c.V i j) &&
   allFrom (fun e => allFrom (fun m =>
     decide (c.R m i e ≤ M.mlBranch (f i) (f j) + c.V i j + c.R (m - 1) (j + 1) e)) 3 0) (n - j) (j + 1))

def validCheck : Bool :=
  decide (c.W n ≤ 0) &&
  allFrom (fun e => decide (c.R 0 e e ≤ 0)) (n + 1) 0 &&
  allFrom (fun i => decide (c.W i ≤ c.W (i + 1)) &&
    allFrom (fun e => allFrom (fun m => decide (c.R m i e ≤ M.mlUnp + c.R m (i + 1) e)) 3 0) (n - i) (i + 1)) n 0 &&
  allFrom (fun i => allFrom (fun j => pairCheck M f n c i j) (n - (i + 1)) (i + 1)) n 0

variable {M f n c}

theorem valid_of_check (h : validCheck M f n c = true) : Valid M f n c := by
  simp only [validCheck, Bool.and_eq_true] at h
  obtain ⟨⟨⟨hw, hr0⟩, hu⟩, hp⟩ := h
  have pc : ∀ i j, i < j → j < n → M.canPair f i j = true →
      (c.V i j ≤ M.hairpin (j - (i + 1)) (f i) (f j)) ∧
      (c.V i j ≤ M.mlClose (f i) (f j) + c.R 2 (i + 1) j) ∧
      (c.W i ≤ M.ext (f i) (f j) + c.V i j + c.W (j + 1)) ∧
      interiorOK M f c i j [] (c.V i j) = true ∧
      (∀ e m, j < e → e ≤ n → m ≤ 2 →
        c.R m i e ≤ M.mlBranch (f i) (f j) + c.V i j + c.R (m - 1) (j + 1) e) := by
    intro i j hij hj hc
    have h1 := allFrom_spec (allFrom_spec hp i (by omega) (by omega)) j (by omega) (by omega)
    simp only [pairCheck, hc, Bool.not_true, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq] at h1
    obtain ⟨⟨⟨⟨a1, a2⟩, a3⟩, a4⟩, a5⟩ := h1
    refine ⟨a1, a2, a3, a4, fun e m h1 h2 h3 => ?_⟩
    exact of_decide_eq_true (allFrom_spec (allFrom_spec a5 e (by omega) (by omega)) m (by omega) (by omega))
  have hu' : ∀ i, i < n → c.W i ≤ c.W (i + 1) ∧
      ∀ e m, i < e → e ≤ n → m ≤ 2 → c.R m i e ≤ M.mlUnp + c.R m (i + 1) e := by
    intro i hi
    have h1 := allFrom_spec hu i (by omega) (by omega)
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h1
    exact ⟨h1.1, fun e m a b d =>
      of_decide_eq_true (allFrom_spec (allFrom_spec h1.2 e (by omega) (by omega)) m (by omega) (by omega))⟩
  refine ⟨fun i j a b d => (pc i j a b d).1, ?_, fun i j a b d => (pc i j a b d).2.1, ?_, ?_⟩
  · intro i j k l hik hkl hlj hj hc hc'
    exact interiorOK_spec (pc i j (by omega) hj hc).2.2.2.1 hik hkl hlj hc' rfl
  · intro e he
    refine ⟨of_decide_eq_true (allFrom_spec hr0 e (by omega) (by omega)), ?_, ?_⟩
    · intro m i hm hi
      exact (hu' i (by omega)).2 e m hi he hm
    · intro m i k hm hik hk hc
      exact (pc i k hik (by omega) hc).2.2.2.2 e m hk he hm
  · refine ⟨of_decide_eq_true hw, ?_, ?_⟩
    · intro m i _ hi
      have := (hu' i hi).1
      simp only [Model.extCtx]; omega
    · intro m i k _ hik hk hc
      exact (pc i k hik hk hc).2.2.1

end Check

/-- The complete certificate check for `M.Unique w T gap`. -/
def uniqueCheck (M : Model) (w : List Base) (T : SS) (gap : Int) (c : Cert) : Bool :=
  decide (1 ≤ gap) && decide (M.Compat w T) && validCheck M (site w) w.length c &&
  avoidForest M (site w) c (2 * w.length + 2) M.extCtx (fun _ i => c.W i) 0 0 T (M.energy w T + gap)

/-- **Soundness of the interval-DP certificate.**  It holds for every loop-based model, every word,
every target and every gap. -/
theorem unique_of_check {M : Model} {w : List Base} {T : SS} {gap : Int} {c : Cert}
    (h : uniqueCheck M w T gap c = true) : M.Unique w T gap := by
  simp only [uniqueCheck, Bool.and_eq_true] at h
  obtain ⟨⟨⟨hg, hT⟩, hv⟩, ha⟩ := h
  have hT := of_decide_eq_true hT
  have hv := valid_of_check hv
  refine ⟨of_decide_eq_true hg, hT, fun S hS hne => ?_⟩
  have e1 : 0 + T.size = w.length := by rw [Nat.zero_add]; exact hT.1
  have := (avoid_sound hv _).2 _ _ 0 0 T _ S ha (by rw [e1]; exact hv.outer) (by rw [hS.1, hT.1])
    (by omega) hS.2 hne (by omega) (by omega)
  have e2 := M.ext_split (site w) S 0
  simp only [Model.energy] at *
  omega

/-! ## Packed tables -/

/-- Entry `(i, j)` of a table stored as one number: 16 bits per entry, offset 32768. -/
def entry (N cols i j : Nat) : Int := Int.ofNat (N >>> (16 * (i * cols + j)) % 65536) - 32768

/-- A certificate from five packed tables. -/
def packed (cols V R0 R1 R2 W : Nat) : Cert where
  V := entry V cols
  R m := match m with
    | 0 => entry R0 cols
    | 1 => entry R1 cols
    | _ => entry R2 cols
  W i := entry W 1 0 i

end Turner
