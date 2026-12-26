/-
Soundness of interval-DP certificates for unique minimum-free-energy structures, for loop models whose loop
energies may depend on all letters of the loop.

A certificate consists of three integer tables: `V i j` for the pair `(i, j)`, `R m i e` for multiloop content on
`[i, e)` with at least `m` branches, and `W i` for the exterior suffix starting at `i`.  If the tables satisfy the
local Zuker inequalities, they bound the energies of all structures from below (`arcs_bound`, `forest_bound`).
A second pass along the target bounds all structures different from the target.  The result is `unique_of_check`.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Model
import Turner.ZukerSound
namespace FullTurner
open Turner (Base SS site allFrom allFrom_spec isOnly)

/-! ## Energy as a sum over outermost pairs -/

/-- Costs of unpaired sites and of branches in a surrounding loop. -/
structure Ctx where
  u : Int
  br : Nat → Nat → Int

namespace Loops
variable (L : Loops)

/-- Energy of the pair at site `i` with content `x`, including everything inside. -/
def arcE (i : Nat) (x : SS) : Int := L.loop i x + L.loops (i + 1) x

/-- Energy of a structure in a surrounding loop. -/
def forestE (c : Ctx) : Nat → SS → Int
  | _, .nil => 0
  | i, .dot r => c.u + forestE c (i + 1) r
  | i, .arc x r => c.br i (i + x.size + 1) + L.arcE i x + forestE c (i + x.size + 2) r

def mlCtx : Ctx := ⟨L.mlUnp, L.mlBranch⟩
def extCtx : Ctx := ⟨0, L.ext⟩

theorem ml_split (S : SS) : ∀ i, L.mlLoop i S + L.loops i S = L.forestE L.mlCtx i S := by
  induction S with
  | nil => intro i; simp [mlLoop, loops, forestE]
  | dot r ih => intro i; have := ih (i + 1); simp only [mlLoop, loops, forestE, mlCtx] at *; omega
  | arc x r _ ihr =>
    intro i
    have := ihr (i + x.size + 2)
    simp only [mlLoop, loops, forestE, mlCtx, arcE] at *
    omega

theorem ext_split (S : SS) : ∀ i, L.extLoop i S + L.loops i S = L.forestE L.extCtx i S := by
  induction S with
  | nil => intro i; simp [extLoop, loops, forestE]
  | dot r ih => intro i; have := ih (i + 1); simp only [extLoop, loops, forestE, extCtx] at *; omega
  | arc x r _ ihr =>
    intro i
    have := ihr (i + x.size + 2)
    simp only [extLoop, loops, forestE, extCtx, arcE] at *
    omega

theorem energy_forest (S : SS) : L.energy S = L.forestE L.extCtx 0 S := L.ext_split S 0

theorem loops_of_tops (S : SS) : ∀ i, L.loops i S = ((S.tops i).map fun p => L.arcE p.1 p.2).sum := by
  induction S with
  | nil => intro i; simp [loops, SS.tops]
  | dot r ih => intro i; simpa [loops, SS.tops] using ih (i + 1)
  | arc x r _ ihr =>
    intro i
    have := ihr (i + x.size + 2)
    simp only [loops, SS.tops, List.map_cons, List.sum_cons, arcE] at *
    omega

theorem arcE_hairpin {i : Nat} {x : SS} (h : x.tops (i + 1) = []) : L.arcE i x = L.hairpin i (i + x.size + 1) := by
  have h2 : L.loops (i + 1) x = 0 := by simp [loops_of_tops, h]
  rw [arcE, h2, loop, h]; simp

theorem arcE_interior {i k : Nat} {x y : SS} (h : x.tops (i + 1) = [(k, y)]) :
    L.arcE i x = L.interior i (i + x.size + 1) k (k + y.size + 1) + L.arcE k y := by
  have h2 : L.loops (i + 1) x = L.arcE k y := by simp [loops_of_tops, h]
  rw [arcE, h2, loop, h]

theorem arcE_multi {i : Nat} {x : SS} (h : 2 ≤ (x.tops (i + 1)).length) :
    L.arcE i x = L.mlClose i (i + x.size + 1) + L.forestE L.mlCtx (i + 1) x := by
  have e := L.ml_split x (i + 1)
  unfold arcE loop
  match ht : x.tops (i + 1), h with
  | a :: b :: t, _ => simp only; omega

theorem ok_tops (S : SS) : ∀ i, L.ok i S = true →
    ∀ k y, (k, y) ∈ S.tops i → L.pair k (k + y.size + 1) = true ∧ L.ok (k + 1) y = true := by
  induction S with
  | nil => intro i _ k y h; simp [SS.tops] at h
  | dot r ih => intro i h k y hm; exact ih (i + 1) (by simpa [ok] using h) k y hm
  | arc x r _ ihr =>
    intro i h k y hm
    simp only [ok, Bool.and_eq_true] at h
    simp only [SS.tops, List.mem_cons, Prod.mk.injEq] at hm
    rcases hm with ⟨rfl, rfl⟩ | hm
    · exact h.1
    · exact ihr _ h.2 k y hm

end Loops

/-! ## Certificates -/

structure Cert where
  V : Nat → Nat → Int
  R : Nat → Nat → Nat → Int
  W : Nat → Int

/-- Inequalities of a table `t m i` for structures on `[i, e)` with at least `m` branches. -/
structure RowValid (L : Loops) (V : Nat → Nat → Int) (c : Ctx) (t : Nat → Nat → Int) (e : Nat) : Prop where
  stop : t 0 e ≤ 0
  unp : ∀ m i, m ≤ 2 → i < e → t m i ≤ c.u + t m (i + 1)
  pair : ∀ m i k, m ≤ 2 → i < k → k < e → L.pair i k = true → t m i ≤ c.br i k + V i k + t (m - 1) (k + 1)

structure Valid (L : Loops) (n : Nat) (c : Cert) : Prop where
  hairpin : ∀ i j, i < j → j < n → L.pair i j = true → c.V i j ≤ L.hairpin i j
  interior : ∀ i j k l, i < k → k < l → l < j → j < n → L.pair i j = true → L.pair k l = true →
    c.V i j ≤ L.interior i j k l + c.V k l
  multi : ∀ i j, i < j → j < n → L.pair i j = true → c.V i j ≤ L.mlClose i j + c.R 2 (i + 1) j
  inner : ∀ e, e ≤ n → RowValid L c.V L.mlCtx (fun m i => c.R m i e) e
  outer : RowValid L c.V L.extCtx (fun _ i => c.W i) n

section Sound
variable {L : Loops} {n : Nat} {c : Cert}

theorem forest_bound {V : Nat → Nat → Int} {d : Ctx} {t : Nat → Nat → Int} {e : Nat}
    (hv : RowValid L V d t e) (S : SS) : ∀ i m, i + S.size = e → L.ok i S = true →
    (∀ k y, (k, y) ∈ S.tops i → V k (k + y.size + 1) ≤ L.arcE k y) →
    m ≤ 2 → m ≤ (S.tops i).length → t m i ≤ L.forestE d i S := by
  induction S with
  | nil =>
    intro i m he _ _ _ hm
    simp only [SS.tops, List.length_nil, Nat.le_zero] at hm
    simp only [SS.size, Nat.add_zero] at he
    subst hm he
    simpa [Loops.forestE] using hv.stop
  | dot r ih =>
    intro i m he hok hV h2 hm
    simp only [SS.size] at he
    have h1 := ih (i + 1) m (by omega) (by simpa [Loops.ok] using hok) hV h2 hm
    have h3 := hv.unp m i h2 (by omega)
    simp only [Loops.forestE]; omega
  | arc x r _ ihr =>
    intro i m he hok hV h2 hm
    simp only [SS.size] at he
    have hp := L.ok_tops (.arc x r) i hok i x (by simp [SS.tops])
    simp only [Loops.ok, Bool.and_eq_true] at hok
    simp only [SS.tops, List.length_cons] at hm
    have h1 := ihr (i + x.size + 2) (m - 1) (by omega) hok.2
      (fun k y h => hV k y (by simp [SS.tops, h])) (by omega) (by omega)
    have h3 := hv.pair m i (i + x.size + 1) h2 (by omega) (by omega) hp.1
    have h4 := hV i x (by simp [SS.tops])
    simp only [Loops.forestE]
    have e1 : i + x.size + 1 + 1 = i + x.size + 2 := by omega
    rw [e1] at h3
    omega

theorem arc_bound (hv : Valid L n c) {i : Nat} {x : SS} (hn : i + x.size + 1 < n)
    (hp : L.pair i (i + x.size + 1) = true) (hok : L.ok (i + 1) x = true)
    (hV : ∀ k y, (k, y) ∈ x.tops (i + 1) → c.V k (k + y.size + 1) ≤ L.arcE k y) :
    c.V i (i + x.size + 1) ≤ L.arcE i x := by
  match ht : x.tops (i + 1) with
  | [] =>
    rw [L.arcE_hairpin ht]
    exact hv.hairpin i (i + x.size + 1) (by omega) hn hp
  | [(k, y)] =>
    rw [L.arcE_interior ht]
    have hm : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
    have hr := x.tops_range _ _ _ hm
    have hk := L.ok_tops x _ hok _ _ hm
    have h1 := hv.interior i (i + x.size + 1) k (k + y.size + 1) (by omega) (by omega) (by omega) hn hp hk.1
    have h2 := hV k y hm
    omega
  | a :: b :: t =>
    have hl : 2 ≤ (x.tops (i + 1)).length := by rw [ht]; simp
    rw [L.arcE_multi hl]
    have h1 := hv.multi i (i + x.size + 1) (by omega) hn hp
    have h2 := forest_bound (hv.inner (i + x.size + 1) (by omega)) x (i + 1) 2 (by omega) hok hV (by omega) hl
    omega

/-- The table `V` bounds the energy of every pair of every structure from below. -/
theorem arcs_bound (hv : Valid L n c) (S : SS) : ∀ i, i + S.size ≤ n → L.ok i S = true →
    ∀ k y, (k, y) ∈ S.tops i → c.V k (k + y.size + 1) ≤ L.arcE k y := by
  induction S with
  | nil => intro i _ _ k y h; simp [SS.tops] at h
  | dot r ih =>
    intro i hn hok k y h
    simp only [SS.size] at hn
    exact ih (i + 1) (by omega) (by simpa [Loops.ok] using hok) k y h
  | arc x r ihx ihr =>
    intro i hn hok k y h
    simp only [SS.size] at hn
    have hp := L.ok_tops (.arc x r) i hok i x (by simp [SS.tops])
    simp only [Loops.ok, Bool.and_eq_true] at hok
    simp only [SS.tops, List.mem_cons, Prod.mk.injEq] at h
    rcases h with ⟨rfl, rfl⟩ | h
    · exact arc_bound hv (by omega) hp.1 hp.2 (ihx (k + 1) (by omega) hp.2)
    · exact ihr _ (by omega) hok.2 k y h

end Sound

/-! ## Structures different from the target -/

section Avoid
variable (L : Loops) (c : Cert)

/-- All pairs `(k, l)` inside `(i, j)`, except the pair `t` consists of, satisfy the interior-loop inequality with
threshold `θ`. -/
def interiorOK (i j : Nat) (t : List (Nat × SS)) (θ : Int) : Bool :=
  allFrom (fun k => allFrom (fun l =>
    !L.pair k l || isOnly t k l || decide (θ ≤ L.interior i j k l + c.V k l))
    (j - (k + 1)) (k + 1)) (j - (i + 1)) (i + 1)

mutual
/-- Every content `x' ≠ y` of the pair at site `i` with the right end of `y` has energy `≥ θ`. -/
def avoidArc : Nat → Nat → SS → Int → Bool
  | 0, _, _, _ => false
  | s + 1, i, y, θ =>
    let j := i + y.size + 1
    let t := y.tops (i + 1)
    interiorOK L c i j t θ &&
    (match t with
    | [] => decide (θ ≤ L.mlClose i j + c.R 2 (i + 1) j)
    | [(k, z)] =>
        decide (θ ≤ L.hairpin i j) && decide (θ ≤ L.mlClose i j + c.R 2 (i + 1) j) &&
        avoidArc s k z (θ - L.interior i j k (k + z.size + 1))
    | _ :: _ :: _ =>
        decide (θ ≤ L.hairpin i j) &&
        avoidForest s L.mlCtx (fun m i => c.R m i j) 2 (i + 1) y (θ - L.mlClose i j))
/-- Every structure `S' ≠ y` on the interval of `y` with at least `m` branches has energy `≥ θ`. -/
def avoidForest : Nat → Ctx → (Nat → Nat → Int) → Nat → Nat → SS → Int → Bool
  | 0, _, _, _, _, _, _ => false
  | s + 1, d, t, m, i, y, θ =>
    match y with
    | .nil => true
    | .dot r =>
        allFrom (fun k => !L.pair i k || decide (θ ≤ d.br i k + c.V i k + t (m - 1) (k + 1))) r.size (i + 1) &&
        avoidForest s d t m (i + 1) r (θ - d.u)
    | .arc x r =>
        let k0 := i + x.size + 1
        decide (θ ≤ d.u + t m (i + 1)) &&
        allFrom (fun k => k == k0 || !L.pair i k || decide (θ ≤ d.br i k + c.V i k + t (m - 1) (k + 1)))
          (x.size + r.size + 1) (i + 1) &&
        avoidArc s i x (θ - d.br i k0 - t (m - 1) (k0 + 1)) &&
        avoidForest s d t (m - 1) (k0 + 1) r (θ - d.br i k0 - c.V i k0)
end
end Avoid

section AvoidSound
variable {L : Loops} {n : Nat} {c : Cert}

theorem interiorOK_spec {i j : Nat} {t : List (Nat × SS)} {θ : Int}
    (h : interiorOK L c i j t θ = true) {k l : Nat} (hik : i < k) (hkl : k < l) (hlj : l < j)
    (hp : L.pair k l = true) (hne : isOnly t k l = false) : θ ≤ L.interior i j k l + c.V k l := by
  have h1 := allFrom_spec h k (by omega) (by omega)
  have h2 := allFrom_spec h1 l (by omega) (by omega)
  simpa [hp, hne] using h2

theorem avoid_sound (hv : Valid L n c) : ∀ s : Nat,
    (∀ i y θ x', avoidArc L c s i y θ = true → x'.size = y.size → i + y.size + 1 < n →
      L.ok (i + 1) x' = true → x' ≠ y → θ ≤ L.arcE i x') ∧
    (∀ d t m i y θ S, avoidForest L c s d t m i y θ = true → RowValid L c.V d t (i + y.size) →
      S.size = y.size → i + y.size ≤ n → L.ok i S = true → S ≠ y → m ≤ 2 →
      m ≤ (S.tops i).length → θ ≤ L.forestE d i S) := by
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
      have hml : decide (θ ≤ L.mlClose i (i + y.size + 1) + c.R 2 (i + 1) (i + y.size + 1)) = true →
          2 ≤ (x'.tops (i + 1)).length → θ ≤ L.arcE i x' := by
        intro hd hl
        rw [L.arcE_multi hl, hs]
        have h2 := forest_bound (hv.inner (i + y.size + 1) (by omega)) x' (i + 1) 2 (by omega) hok hV (by omega) hl
        have h3 := of_decide_eq_true hd
        omega
      match hx : x'.tops (i + 1) with
      | [] =>
        rw [L.arcE_hairpin hx, hs]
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
        have hk := L.ok_tops x' _ hok _ _ hm
        rw [L.arcE_interior hx, hs]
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
          rw [L.arcE_multi hl, hs]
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
          have hrow' : RowValid L c.V d t (i + 1 + r.size) := by
            have e : i + 1 + r.size = i + (r.size + 1) := by omega
            rw [e]; exact hrow
          have := ihF d t m (i + 1) r _ r' h.2 hrow' (by omega) (by omega) (by simpa [Loops.ok] using hok)
            (fun e => hne (by rw [e])) h2 hm
          simp only [Loops.forestE]; omega
        | arc x' r' =>
          have hp := L.ok_tops (.arc x' r') i hok i x' (by simp [SS.tops])
          simp only [SS.size] at hs
          simp only [SS.tops, List.length_cons] at hm
          have h3 := allFrom_spec h.1 (i + x'.size + 1) (by omega) (by omega)
          simp only [hp.1, Bool.not_true, Bool.false_or, decide_eq_true_eq] at h3
          simp only [Loops.ok, Bool.and_eq_true] at hok
          have h4 := hV i x' (by simp [SS.tops])
          have h5 := forest_bound hrow r' (i + x'.size + 2) (m - 1) (by omega) hok.2
            (fun k y h => hV k y (by simp [SS.tops, h])) (by omega) (by omega)
          have e1 : i + x'.size + 1 + 1 = i + x'.size + 2 := by omega
          rw [e1] at h3
          simp only [Loops.forestE]; omega
      | arc x r =>
        simp only [avoidForest, Bool.and_eq_true] at h
        obtain ⟨⟨⟨hu, hk⟩, hx⟩, hr⟩ := h
        simp only [SS.size] at hs hn hrow
        cases S with
        | nil => simp [SS.size] at hs
        | dot r' =>
          simp only [SS.size] at hs
          have h5 := forest_bound hrow r' (i + 1) m (by omega) (by simpa [Loops.ok] using hok) hV h2 hm
          have h6 := of_decide_eq_true hu
          simp only [Loops.forestE]; omega
        | arc x' r' =>
          have hp := L.ok_tops (.arc x' r') i hok i x' (by simp [SS.tops])
          simp only [SS.size] at hs
          simp only [SS.tops, List.length_cons] at hm
          simp only [Loops.ok, Bool.and_eq_true] at hok
          have h4 := hV i x' (by simp [SS.tops])
          have e1 : i + x'.size + 1 + 1 = i + x'.size + 2 := by omega
          have h5 := forest_bound hrow r' (i + x'.size + 2) (m - 1) (by omega) hok.2
            (fun k y h => hV k y (by simp [SS.tops, h])) (by omega) (by omega)
          by_cases hxs : x'.size = x.size
          · have e2 : i + x.size + 1 + 1 = i + x.size + 2 := by omega
            by_cases hxx : x' = x
            · subst hxx
              have hrr : r' ≠ r := fun e => hne (by rw [e])
              have hrow' : RowValid L c.V d t (i + x'.size + 1 + 1 + r.size) := by
                have e : i + x'.size + 1 + 1 + r.size = i + (x'.size + r.size + 2) := by omega
                rw [e]; exact hrow
              have := ihF d t (m - 1) (i + x'.size + 1 + 1) r _ r' hr hrow' (by omega) (by omega)
                (by rw [e1]; exact hok.2) hrr (by omega) (by rw [e1]; omega)
              rw [e1] at this
              simp only [Loops.forestE]; omega
            · have := ihA i x _ x' hx hxs (by omega) hp.2 hxx
              rw [e2] at this
              rw [hxs] at h5
              simp only [Loops.forestE]
              rw [hxs]; omega
          · have h3 := allFrom_spec hk (i + x'.size + 1) (by omega) (by omega)
            have hb : (i + x'.size + 1 == i + x.size + 1) = false := by
              simp only [beq_eq_false_iff_ne, ne_eq]; omega
            simp only [hb, hp.1, Bool.not_true, Bool.false_or, decide_eq_true_eq] at h3
            rw [e1] at h3
            simp only [Loops.forestE]; omega

end AvoidSound

/-! ## Decidable check -/

section Check
variable (L : Loops) (n : Nat) (c : Cert)

/-- Inequalities for one pair `(i, j)`. -/
def pairCheck (i j : Nat) : Bool :=
  !L.pair i j ||
  (decide (c.V i j ≤ L.hairpin i j) &&
   decide (c.V i j ≤ L.mlClose i j + c.R 2 (i + 1) j) &&
   decide (c.W i ≤ L.ext i j + c.V i j + c.W (j + 1)) &&
   interiorOK L c i j [] (c.V i j) &&
   allFrom (fun e => allFrom (fun m =>
     decide (c.R m i e ≤ L.mlBranch i j + c.V i j + c.R (m - 1) (j + 1) e)) 3 0) (n - j) (j + 1))

def validCheck : Bool :=
  decide (c.W n ≤ 0) &&
  allFrom (fun e => decide (c.R 0 e e ≤ 0)) (n + 1) 0 &&
  allFrom (fun i => decide (c.W i ≤ c.W (i + 1)) &&
    allFrom (fun e => allFrom (fun m => decide (c.R m i e ≤ L.mlUnp + c.R m (i + 1) e)) 3 0) (n - i) (i + 1)) n 0 &&
  allFrom (fun i => allFrom (fun j => pairCheck L n c i j) (n - (i + 1)) (i + 1)) n 0

variable {L n c}

theorem valid_of_check (h : validCheck L n c = true) : Valid L n c := by
  simp only [validCheck, Bool.and_eq_true] at h
  obtain ⟨⟨⟨hw, hr0⟩, hu⟩, hp⟩ := h
  have pc : ∀ i j, i < j → j < n → L.pair i j = true →
      (c.V i j ≤ L.hairpin i j) ∧
      (c.V i j ≤ L.mlClose i j + c.R 2 (i + 1) j) ∧
      (c.W i ≤ L.ext i j + c.V i j + c.W (j + 1)) ∧
      interiorOK L c i j [] (c.V i j) = true ∧
      (∀ e m, j < e → e ≤ n → m ≤ 2 → c.R m i e ≤ L.mlBranch i j + c.V i j + c.R (m - 1) (j + 1) e) := by
    intro i j hij hj hc
    have h1 := allFrom_spec (allFrom_spec hp i (by omega) (by omega)) j (by omega) (by omega)
    simp only [pairCheck, hc, Bool.not_true, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq] at h1
    obtain ⟨⟨⟨⟨a1, a2⟩, a3⟩, a4⟩, a5⟩ := h1
    refine ⟨a1, a2, a3, a4, fun e m h1 h2 h3 => ?_⟩
    exact of_decide_eq_true (allFrom_spec (allFrom_spec a5 e (by omega) (by omega)) m (by omega) (by omega))
  have hu' : ∀ i, i < n → c.W i ≤ c.W (i + 1) ∧
      ∀ e m, i < e → e ≤ n → m ≤ 2 → c.R m i e ≤ L.mlUnp + c.R m (i + 1) e := by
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
      simp only [Loops.extCtx]; omega
    · intro m i k _ hik hk hc
      exact (pc i k hik hk hc).2.2.1

end Check

/-- A valid certificate and a successful pass along the target prove unique optimality. -/
theorem unique_of_valid {L : Loops} {n : Nat} {T : SS} {gap : Int} {c : Cert} {s : Nat} (hg : 1 ≤ gap)
    (hT : L.Compat n T) (hv : Valid L n c)
    (ha : avoidForest L c s L.extCtx (fun _ i => c.W i) 0 0 T (L.energy T + gap) = true) : L.Unique n T gap := by
  refine ⟨hg, hT, fun S hS hne => ?_⟩
  have e1 : 0 + T.size = n := by rw [Nat.zero_add]; exact hT.1
  have := (avoid_sound hv _).2 _ _ 0 0 T _ S ha (by rw [e1]; exact hv.outer) (by rw [hS.1, hT.1])
    (by omega) hS.2 hne (by omega) (by omega)
  rwa [← L.energy_forest] at this

/-- The complete certificate check. -/
def uniqueCheck (L : Loops) (n : Nat) (T : SS) (gap : Int) (c : Cert) : Bool :=
  decide (1 ≤ gap) && decide (L.Compat n T) && validCheck L n c &&
  avoidForest L c (2 * n + 2) L.extCtx (fun _ i => c.W i) 0 0 T (L.energy T + gap)

/-- **Soundness of the interval-DP certificate**, for every loop model, every target and every gap. -/
theorem unique_of_check {L : Loops} {n : Nat} {T : SS} {gap : Int} {c : Cert}
    (h : uniqueCheck L n T gap c = true) : L.Unique n T gap := by
  simp only [uniqueCheck, Bool.and_eq_true] at h
  exact unique_of_valid (of_decide_eq_true h.1.1.1) (of_decide_eq_true h.1.1.2) (valid_of_check h.1.2) h.2

/-! ## Packed tables -/

/-- Entry `j` of a row: 16 bits per entry, offset 32768. -/
def cell (row : List Nat) (i j : Nat) : Int := Int.ofNat (row.getD i 0 >>> (16 * j) % 65536) - 32768

/-- A certificate from packed rows. -/
def packed (V R0 R1 R2 : List Nat) (W : Nat) : Cert where
  V := cell V
  R m := match m with
    | 0 => cell R0
    | 1 => cell R1
    | _ => cell R2
  W i := Int.ofNat (W >>> (16 * i) % 65536) - 32768

end FullTurner
