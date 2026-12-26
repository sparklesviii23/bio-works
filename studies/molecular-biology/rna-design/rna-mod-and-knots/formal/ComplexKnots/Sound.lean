/-
Kernel soundness of integer certificates for structures with complex pseudoknots: lower bounds.

A certificate (`KCert`) has the tables of the noncrossing model (`c`, for the helices inside gaps), gap rows `G i e`, pseudoknot
cores `N i j` (on the sites `i..j`), and tables `V`, `R`, `W` for helices with arbitrary content, multiloop content (a
pseudoknot counts as two branches) and the exterior loop.  If the tables satisfy the local inequalities (`ValidK`), `W 0` is a
lower bound for the energy of every structure of the class (`energy_geK`).
Author: Pomirleanu Vlad-Andrei
-/
import ComplexKnots.Energy
namespace ComplexKnots
open Turner (Base SS allFrom allFrom_spec)
open FullTurner (Loops Ctx Cert Valid RowValid forest_bound arcs_bound)

/-- A certificate for structures with pseudoknots. -/
structure KCert where
  c : Cert
  G : Nat → Nat → Int
  N : Nat → Nat → Int
  V : Nat → Nat → Int
  R : Nat → Nat → Nat → Int
  W : Nat → Int

namespace KS

/-- Number of branches at the top level; a pseudoknot counts as two. -/
def branches : KS → Nat
  | nil => 0
  | dot r => r.branches
  | arc _ r => r.branches + 1
  | knot _ r => r.branches + 2

theorem two_le_branches {x : KS} (h : x.hasKnot = true) : 2 ≤ x.branches := by
  induction x with
  | nil => simp [hasKnot] at h
  | dot r ih => exact ih h
  | arc _ r _ ih => have := ih h; simp only [branches]; omega
  | knot _ r _ => simp only [branches]; omega

theorem tops_le_branches (x : KS) : ∀ i, (x.tops i).length ≤ x.branches := by
  induction x with
  | nil => intro i; simp [tops, branches]
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r _ ih => intro i; have := ih (i + x.size + 2); simp only [tops, branches, List.length_cons]; omega
  | knot k r ih => intro i; have := ih (i + k.size); simp only [tops, branches]; omega

theorem branches_eq {x : KS} (h : x.hasKnot = false) : ∀ i, x.branches = (x.tops i).length := by
  induction x with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih h (i + 1)
  | arc _ r _ ih => intro i; simp only [branches, tops, List.length_cons]; rw [ih h]
  | knot _ _ _ => simp [hasKnot] at h

theorem tops_range (x : KS) : ∀ i k y, (k, y) ∈ x.tops i → i ≤ k ∧ k + y.size + 2 ≤ i + x.size := by
  induction x with
  | nil => intro i k y h; simp [tops] at h
  | dot r ih => intro i k y h; have := ih (i + 1) k y h; simp only [size]; omega
  | arc x r _ ih =>
    intro i k y h
    simp only [tops, List.mem_cons, Prod.mk.injEq] at h
    rcases h with ⟨rfl, rfl⟩ | h
    · simp only [size]; omega
    · have := ih _ k y h; simp only [size]; omega
  | knot kk r ih => intro i k y h; have := ih (i + kk.size) k y h; simp only [size]; omega

end KS

namespace Knot

theorem stems_ne (k : Knot) (i : Nat) : (k.stems i).length = k.nstems := by cases k <;> rfl

/-- The last site of a pseudoknot is its first site plus its size minus one; it has at least four sites. -/
theorem size_ge {k : Knot} (h : k.proper = true) : 4 ≤ k.size := by
  cases k with
  | H a b g₁ g₂ g₃ => simp only [proper, Bool.and_eq_true, Nat.ble_eq] at h; simp only [size]; omega
  | K a b c g₁ g₂ g₃ g₄ g₅ => simp only [proper, Bool.and_eq_true, Nat.ble_eq] at h; simp only [size]; omega

end Knot

/-! ## Inequalities -/

/-- Row inequalities of a table `t m i` for forests with pseudoknots on `[i, e)` with at least `m` branches. -/
structure RowValidK (K : KM) (V N : Nat → Nat → Int) (c : KM.KCtx) (t : Nat → Nat → Int) (e : Nat) : Prop where
  stop : t 0 e ≤ 0
  unp : ∀ m i, m ≤ 2 → i < e → t m i ≤ c.u + t m (i + 1)
  pair : ∀ m i k, m ≤ 2 → i < k → k < e → K.pair i k = true → t m i ≤ c.br i k + V i k + t (m - 1) (k + 1)
  knot : ∀ m i q, m ≤ 2 → i < q → q < e → t m i ≤ c.kn + N i q + t (m - 2) (q + 1)

structure ValidK (K : KM) (n : Nat) (d : KCert) : Prop where
  ss : Valid K.toLoops n d.c
  gap : ∀ e, e ≤ n → RowValid K.toLoops d.c.V K.gapCtx (fun _ i => d.G i e) e
  knot : ∀ i k, i + k.size ≤ n → K.knotOK i k = true → d.N i (i + k.size - 1) ≤ K.coreE i k
  hairpin : ∀ i j, i < j → j < n → K.pair i j = true → d.V i j ≤ K.hairpin i j
  interior : ∀ i j k l, i < k → k < l → l < j → j < n → K.pair i j = true → K.pair k l = true →
    d.V i j ≤ K.interior i j k l + d.V k l
  multi : ∀ i j, i < j → j < n → K.pair i j = true → d.V i j ≤ K.mlClose i j + d.R 2 (i + 1) j
  inner : ∀ e, e ≤ n → RowValidK K d.V d.N K.mlK (fun m i => d.R m i e) e
  outer : RowValidK K d.V d.N K.extK (fun _ i => d.W i) n

namespace KM
variable (K : KM)

theorem ok_topsK (S : KS) : ∀ i, K.okK i S = true →
    ∀ k y, (k, y) ∈ S.tops i → K.pair k (k + y.size + 1) = true ∧ K.okK (k + 1) y = true := by
  induction S with
  | nil => intro i _ k y h; simp [KS.tops] at h
  | dot r ih => intro i h k y hm; exact ih (i + 1) (by simpa [okK] using h) k y hm
  | arc x r _ ihr =>
    intro i h k y hm
    simp only [okK, Bool.and_eq_true] at h
    simp only [KS.tops, List.mem_cons, Prod.mk.injEq] at hm
    rcases hm with ⟨rfl, rfl⟩ | hm
    · exact h.1
    · exact ihr _ h.2 k y hm
  | knot kk r ih =>
    intro i h k y hm
    simp only [okK, Bool.and_eq_true] at h
    exact ih _ h.2 k y hm

theorem loopsK_of_tops_noknot : ∀ (S : KS) (i : Nat), S.hasKnot = false →
    K.loopsK i S = ((S.tops i).map fun p => K.arcEK p.1 p.2).sum := by
  intro S
  induction S with
  | nil => intro i _; simp [loopsK, KS.tops]
  | dot r ih => intro i h; simpa [loopsK, KS.tops] using ih (i + 1) h
  | arc x r _ ihr =>
    intro i h
    have := ihr (i + x.size + 2) h
    simp only [loopsK, KS.tops, List.map_cons, List.sum_cons, arcEK] at *
    omega
  | knot _ _ _ => intro i h; simp [KS.hasKnot] at h

theorem arcEK_multi {i : Nat} {x : KS} (h : x.hasKnot = true ∨ 2 ≤ (x.tops (i + 1)).length) :
    K.arcEK i x = K.mlClose i (i + x.size + 1) + K.forestK K.mlK (i + 1) x := by
  have e := K.ml_splitK x (i + 1)
  have hl : K.loopK i x = K.mlClose i (i + x.size + 1) + K.mlLoopK (i + 1) x := by
    unfold loopK
    by_cases hk : x.hasKnot = true
    · rw [if_pos hk]
    · rw [if_neg hk]
      rcases h with h | h
      · exact absurd h hk
      · match ht : x.tops (i + 1), h with
        | a :: b :: t, _ => rfl
  show K.loopK i x + K.loopsK (i + 1) x = _
  rw [hl]; omega

theorem arcEK_hairpin {i : Nat} {x : KS} (hk : x.hasKnot = false) (h : x.tops (i + 1) = []) :
    K.arcEK i x = K.hairpin i (i + x.size + 1) := by
  have h2 : K.loopsK (i + 1) x = 0 := by rw [K.loopsK_of_tops_noknot x _ hk, h]; rfl
  have hl : K.loopK i x = K.hairpin i (i + x.size + 1) := by unfold loopK; rw [if_neg (by simp [hk]), h]
  show K.loopK i x + K.loopsK (i + 1) x = _
  rw [hl, h2]; simp

theorem arcEK_interior {i k : Nat} {x y : KS} (hk : x.hasKnot = false) (h : x.tops (i + 1) = [(k, y)]) :
    K.arcEK i x = K.interior i (i + x.size + 1) k (k + y.size + 1) + K.arcEK k y := by
  have h2 : K.loopsK (i + 1) x = K.arcEK k y := by rw [K.loopsK_of_tops_noknot x _ hk, h]; simp
  have hl : K.loopK i x = K.interior i (i + x.size + 1) k (k + y.size + 1) := by unfold loopK; rw [if_neg (by simp [hk]), h]
  show K.loopK i x + K.loopsK (i + 1) x = _
  rw [hl, h2]

end KM

/-! ## Bounds -/

section Sound
variable {K : KM} {n : Nat} {d : KCert}

/-- Gap contents are bounded by the gap rows. -/
theorem gap_bound (hv : ValidK K n d) {x : Nat} {g : SS} (hn : x + g.size ≤ n) (hok : K.ok x g = true) :
    d.G x (x + g.size) ≤ K.gapE x g := by
  have hr := hv.gap (x + g.size) hn
  have := forest_bound hr g x 0 rfl hok (arcs_bound hv.ss g x hn hok) (by omega) (by omega)
  simpa [KM.gapE] using this

theorem forest_boundK {V N : Nat → Nat → Int} {c : KM.KCtx} {t : Nat → Nat → Int} {e : Nat}
    (hv : ValidK K n d) (hN : N = d.N) (hrow : RowValidK K V N c t e) (S : KS) : ∀ i m, i + S.size = e → K.okK i S = true →
    (∀ k y, (k, y) ∈ S.tops i → V k (k + y.size + 1) ≤ K.arcEK k y) →
    m ≤ 2 → m ≤ S.branches → e ≤ n → t m i ≤ K.forestK c i S := by
  subst hN
  induction S with
  | nil =>
    intro i m he _ _ _ hm _
    simp only [KS.branches, Nat.le_zero] at hm
    simp only [KS.size, Nat.add_zero] at he
    subst hm he
    simpa [KM.forestK] using hrow.stop
  | dot r ih =>
    intro i m he hok hV h2 hm hn
    simp only [KS.size] at he
    have h1 := ih (i + 1) m (by omega) (by simpa [KM.okK] using hok) hV h2 hm hn
    have h3 := hrow.unp m i h2 (by omega)
    simp only [KM.forestK]; omega
  | arc x r _ ihr =>
    intro i m he hok hV h2 hm hn
    simp only [KS.size] at he
    have hp := K.ok_topsK (.arc x r) i hok i x (by simp [KS.tops])
    simp only [KM.okK, Bool.and_eq_true] at hok
    simp only [KS.branches] at hm
    have h1 := ihr (i + x.size + 2) (m - 1) (by omega) hok.2
      (fun k y h => hV k y (by simp [KS.tops, h])) (by omega) (by omega) hn
    have h3 := hrow.pair m i (i + x.size + 1) h2 (by omega) (by omega) hp.1
    have h4 := hV i x (by simp [KS.tops])
    simp only [KM.forestK]
    rw [show i + x.size + 1 + 1 = i + x.size + 2 by omega] at h3
    omega
  | knot k r ih =>
    intro i m he hok hV h2 hm hn
    simp only [KS.size] at he
    simp only [KM.okK, Bool.and_eq_true] at hok
    simp only [KS.branches] at hm
    have hs := Knot.size_ge (by simp only [KM.knotOK, Bool.and_eq_true] at hok; exact hok.1.1.1)
    have h1 := ih (i + k.size) (m - 2) (by omega) hok.2 (fun kk y h => hV kk y (by simpa [KS.tops] using h)) (by omega) (by omega) hn
    have h3 := hrow.knot m i (i + k.size - 1) h2 (by omega) (by omega)
    have h4 := hv.knot i k (by omega) hok.1
    simp only [KM.forestK]
    rw [show i + k.size - 1 + 1 = i + k.size by omega] at h3
    omega

theorem arc_boundK (hv : ValidK K n d) {i : Nat} {x : KS} (hn : i + x.size + 1 < n)
    (hp : K.pair i (i + x.size + 1) = true) (hok : K.okK (i + 1) x = true)
    (hV : ∀ k y, (k, y) ∈ x.tops (i + 1) → d.V k (k + y.size + 1) ≤ K.arcEK k y) :
    d.V i (i + x.size + 1) ≤ K.arcEK i x := by
  by_cases hk : x.hasKnot = true
  · rw [K.arcEK_multi (Or.inl hk)]
    have h1 := hv.multi i (i + x.size + 1) (by omega) hn hp
    have h2 := forest_boundK hv rfl (hv.inner (i + x.size + 1) (by omega)) x (i + 1) 2 (by omega) hok hV (by omega)
      (KS.two_le_branches hk) (by omega)
    omega
  · have hk' : x.hasKnot = false := by simpa using hk
    match ht : x.tops (i + 1) with
    | [] =>
      rw [K.arcEK_hairpin hk' ht]
      exact hv.hairpin i (i + x.size + 1) (by omega) hn hp
    | [(k, y)] =>
      rw [K.arcEK_interior hk' ht]
      have hm : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hr := x.tops_range _ _ _ hm
      have hk2 := K.ok_topsK x _ hok _ _ hm
      have h1 := hv.interior i (i + x.size + 1) k (k + y.size + 1) (by omega) (by omega) (by omega) hn hp hk2.1
      have h2 := hV k y hm
      omega
    | a :: b :: t =>
      have hl : 2 ≤ (x.tops (i + 1)).length := by rw [ht]; simp
      rw [K.arcEK_multi (Or.inr hl)]
      have h1 := hv.multi i (i + x.size + 1) (by omega) hn hp
      have hb : 2 ≤ x.branches := by rw [KS.branches_eq hk' (i + 1)]; exact hl
      have h2 := forest_boundK hv rfl (hv.inner (i + x.size + 1) (by omega)) x (i + 1) 2 (by omega) hok hV (by omega) hb (by omega)
      omega

/-- The table `V` bounds every helix of every structure from below. -/
theorem arcs_boundK (hv : ValidK K n d) (S : KS) : ∀ i, i + S.size ≤ n → K.okK i S = true →
    ∀ k y, (k, y) ∈ S.tops i → d.V k (k + y.size + 1) ≤ K.arcEK k y := by
  induction S with
  | nil => intro i _ _ k y h; simp [KS.tops] at h
  | dot r ih =>
    intro i hn hok k y h
    simp only [KS.size] at hn
    exact ih (i + 1) (by omega) (by simpa [KM.okK] using hok) k y h
  | arc x r ihx ihr =>
    intro i hn hok k y h
    simp only [KS.size] at hn
    have hp := K.ok_topsK (.arc x r) i hok i x (by simp [KS.tops])
    simp only [KM.okK, Bool.and_eq_true] at hok
    simp only [KS.tops, List.mem_cons, Prod.mk.injEq] at h
    rcases h with ⟨rfl, rfl⟩ | h
    · exact arc_boundK hv (by omega) hp.1 hp.2 (ihx (k + 1) (by omega) hp.2)
    · exact ihr _ (by omega) hok.2 k y h
  | knot kk r ih =>
    intro i hn hok k y h
    simp only [KS.size] at hn
    simp only [KM.okK, Bool.and_eq_true] at hok
    exact ih _ (by omega) hok.2 k y h

/-- **The certificate bounds the energy of every structure of the class.** -/
theorem energy_geK (hv : ValidK K n d) {S : KS} (hS : K.CompatK n S) : d.W 0 ≤ K.energyK S := by
  rw [K.energy_forestK]
  have he : 0 + S.size = n := by rw [Nat.zero_add]; exact hS.1
  have hb : (0 : Nat) ≤ S.branches := Nat.zero_le _
  exact forest_boundK hv rfl hv.outer S 0 0 he hS.2 (arcs_boundK hv S 0 (by omega) hS.2) (by omega) hb (Nat.le_refl n)

end Sound
end ComplexKnots
