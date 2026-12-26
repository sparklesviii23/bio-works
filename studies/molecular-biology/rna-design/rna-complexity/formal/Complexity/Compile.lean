import Complexity.Composition
import Complexity.InNP
import Complexity.SAT

/-!
# The reduction as a counted program

`compileM` computes the target of a not-all-equal formula in the monad `Tick`.
Evaluating the predicate `isDot` is charged `m + 40` steps, where `m` is the
number of clauses (one scan of the clause list and a constant number of
arithmetic operations).  A concatenation is charged the length of its result.
The total is at most cubic in the size of the formula.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA Tick

attribute [-simp] RNA.Nucleotide.comp

/-- The string of a line, entry by entry. -/
def slM (P : Par) (g : ℕ → Tick (Option (List Br × List Br))) : ℕ → ℕ → Tick (List Br)
  | _, 0 => pure []
  | t, k + 1 => do
    let c ← g t
    let r ← slM P g (t + 1) k
    let out := match c with
      | none => .op :: ((Ds P.l ++ (r ++ Ds (if k = 0 then 0 else P.r))) ++ [.cl])
      | some (u, d) => .op :: ((hs P ++ (.op :: ((hs P ++ (u ++ (d ++ hs P))) ++
          .cl :: (hs P ++ r)))) ++ [.cl])
    tick (8 * out.length + 8)
    pure out

theorem slM_val {P : Par} {g : ℕ → Tick (Option (List Br × List Br))} {g' : ℕ → Option (Ln × Ln)}
    (h : ∀ t, (g t).val = (g' t).map fun q => (sl P q.1, sl P q.2)) :
    ∀ k t, (slM P g t k).val = sl P (mkLn g' t k) := by
  intro k
  induction k with
  | zero => intro t; rfl
  | succ k ih =>
    intro t
    have hr : rcL P (mkLn g' (t + 1) k) = if k = 0 then 0 else P.r := by
      cases k with
      | zero => rfl
      | succ k =>
        simp only [mkLn]
        rcases g' (t + 1) with _ | ⟨u, d⟩ <;> simp [rcL]
    simp only [slM, val_bind, val_pure, ih, h t]
    simp only [mkLn]
    rcases g' t with _ | ⟨u, d⟩
    · simp only [Option.map_none, sl, hr]
    · simp only [Option.map_some, sl]

theorem slM_steps {P : Par} {g : ℕ → Tick (Option (List Br × List Br))} {g' : ℕ → Option (Ln × Ln)}
    (h : ∀ t, (g t).val = (g' t).map fun q => (sl P q.1, sl P q.2)) {G M : ℕ}
    (hg : ∀ t, (g t).steps ≤ G) : ∀ k t, (∀ k' ≤ k, ∀ t', (sl P (mkLn g' t' k')).length ≤ M) →
      (slM P g t k).steps ≤ k * (G + (8 * M + 8)) := by
  intro k
  induction k with
  | zero => intro t _; simp [slM]
  | succ k ih =>
    intro t hM
    have h1 := ih (t + 1) fun k' hk' => hM k' (by omega)
    have h2 := hg t
    have h3 := hM (k + 1) le_rfl t
    rw [← slM_val h (k + 1) t] at h3
    simp only [slM, val_bind, val_pure] at h3
    simp only [slM, steps_bind, steps_tick, steps_pure]
    rw [Nat.add_mul, Nat.one_mul]
    omega

namespace NAE3

variable (φ : NAE3)

/-- One entry of a side line. -/
def entryM (P : Par) (e : El) (b : Bool) (t : ℕ) : Tick (Option (List Br × List Br)) := do
  tick (φ.cls.length + 40)
  pure (if φ.isDot e b t then none else some (sl P unitLn, sl P unitLn))

def sideM (P : Par) (e : El) (b : Bool) : Tick (List Br) := slM P (φ.entryM P e b) 1 φ.len

/-- One entry of the spine. -/
def spineEntryM (P : Par) (l : ℕ) : Tick (Option (List Br × List Br)) := do
  tick 20
  match φ.mainAt l with
  | none => pure none
  | some e => do
    let u ← φ.sideM P e false
    let d ← φ.sideM P e true
    pure (some (u, d))

def spineM (P : Par) : Tick (List Br) := slM P (φ.spineEntryM P) 1 φ.len

/-- The target without padding. -/
def compileM (P : Par) : Tick (List Br) := do
  let s ← φ.spineM P
  tick (P.l + s.length)
  pure (Ds P.l ++ s)

theorem entryM_val (P : Par) (e : El) (b : Bool) (t : ℕ) : (φ.entryM P e b t).val =
    ((fun t => if φ.isDot e b t then none else some (unitLn, unitLn)) t).map
      fun q => (sl P q.1, sl P q.2) := by
  simp only [entryM, val_bind, val_pure]
  split <;> rfl

theorem sideM_val (P : Par) (e : El) (b : Bool) : (φ.sideM P e b).val = sl P (φ.side e b) :=
  slM_val (φ.entryM_val P e b) _ _

theorem spineEntryM_val (P : Par) (l : ℕ) : (φ.spineEntryM P l).val =
    ((fun l => (φ.mainAt l).map fun e => (φ.side e false, φ.side e true)) l).map
      fun q => (sl P q.1, sl P q.2) := by
  simp only [spineEntryM, val_bind]
  rcases φ.mainAt l with _ | e
  · rfl
  · simp [sideM_val]

theorem compileM_val (P : Par) : (φ.compileM P).val = reduce P 0 φ := by
  simp only [compileM, val_bind, val_pure, spineM, slM_val (φ.spineEntryM_val P), reduce, padS,
    List.nil_append]
  rfl

theorem side_len_le (P : Par) (e : El) (b : Bool) (k t : ℕ) (hk : k ≤ φ.len) :
    (sl P (mkLn (fun t => if φ.isDot e b t then none else some (unitLn, unitLn)) t k)).length ≤
      φ.len * P.cst := by
  have hh := hs_len P
  refine (len_mkLn (C := P.cst) (by unfold Par.cst; omega) ?_ k t).trans (Nat.mul_le_mul_right _ hk)
  intro t u d h
  split at h
  · simp at h
  · injection h with h
    injection h with e1 e2
    subst e1; subst e2
    simp [unitLn, sl, rcL, Par.cst]; omega

theorem compileM_steps (P : Par) : (φ.compileM P).steps ≤ 120000 * P.cst * (φ.size + 1) ^ 3 := by
  have hl : 1 ≤ φ.len := by unfold len; omega
  have hm : φ.cls.length ≤ φ.len := by unfold len B; omega
  have hC : 16 ≤ P.cst := by unfold Par.cst; omega
  have hh := hs_len P
  have s1 : ∀ e b, (φ.sideM P e b).steps ≤
      φ.len * (φ.cls.length + 40 + (8 * (φ.len * P.cst) + 8)) := by
    intro e b
    refine slM_steps (φ.entryM_val P e b) (fun t => ?_) _ _ fun k hk t => φ.side_len_le P e b k t hk
    simp [entryM]
  have s2 : ∀ l, (φ.spineEntryM P l).steps ≤
      20 + 2 * (φ.len * (φ.cls.length + 40 + (8 * (φ.len * P.cst) + 8))) := by
    intro l
    simp only [spineEntryM, steps_bind, steps_tick]
    rcases φ.mainAt l with _ | e
    · simp
    · have := s1 e false
      have := s1 e true
      simp only [steps_bind, steps_pure]; omega
  have hlen : ∀ k ≤ φ.len, ∀ t, (sl P (mkLn (fun l => (φ.mainAt l).map fun e =>
      (φ.side e false, φ.side e true)) t k)).length ≤ φ.len * (P.cst + 2 * (φ.len * P.cst)) := by
    intro k hk t
    refine (len_mkLn (C := P.cst + 2 * (φ.len * P.cst)) (by unfold Par.cst; omega) ?_ k t).trans
      (Nat.mul_le_mul_right _ hk)
    intro t u d h
    rcases hmn : φ.mainAt t with _ | e
    · simp [hmn] at h
    · simp only [hmn, Option.map_some, Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl⟩ := h
      have a := φ.side_len_le P e false φ.len 1 le_rfl
      have b := φ.side_len_le P e true φ.len 1 le_rfl
      have : 4 * (hs P).length + 4 ≤ P.cst := by unfold Par.cst; omega
      unfold side
      omega
  have s3 := slM_steps (φ.spineEntryM_val P) s2 φ.len 1 hlen
  have s4 : (φ.spineM P).val.length ≤ φ.len * (P.cst + 2 * (φ.len * P.cst)) := by
    unfold spineM
    rw [slM_val (φ.spineEntryM_val P)]
    exact hlen φ.len le_rfl 1
  have h1 : φ.len ≤ 12 * (φ.size + 1) := by unfold len B size; omega
  have h2 : φ.len ^ 3 ≤ 1728 * (φ.size + 1) ^ 3 := by
    have := Nat.pow_le_pow_left h1 3
    rwa [Nat.mul_pow] at this
  have h3 : P.l ≤ P.cst := by unfold Par.cst; omega
  have key : (φ.compileM P).steps ≤ 69 * P.cst * φ.len ^ 3 := by
    simp only [compileM, steps_bind, steps_tick, steps_pure]
    change (φ.spineM P).steps ≤ _ at s3
    generalize (φ.spineM P).steps = x at s3 ⊢
    generalize (φ.spineM P).val.length = y at s4 ⊢
    generalize φ.len = n at hl hm s3 s4 ⊢
    generalize φ.cls.length = c at hm s3
    generalize P.cst = C at hC h3 s3 s4 ⊢
    generalize P.l = l at h3 ⊢
    -- monotone comparison of all terms with `C * n ^ 3`
    have a1 : n ≤ n ^ 2 := by nlinarith
    have a2 : n ^ 2 ≤ n ^ 3 := by nlinarith [Nat.zero_le (n ^ 2)]
    have b1 : n * (c + 40 + (8 * (n * C) + 8)) ≤ 12 * C * n ^ 2 := by
      have : c + 48 ≤ 49 * n := by omega
      have : 49 * n ≤ 4 * C * n := Nat.mul_le_mul_right _ (by omega)
      nlinarith
    have b2 : n * (C + 2 * (n * C)) ≤ 3 * C * n ^ 2 := by nlinarith [Nat.mul_le_mul_left C a1]
    have b3 : 28 ≤ 2 * C * n ^ 2 := by
      have : 1 ≤ n ^ 2 := Nat.one_le_pow _ _ hl
      nlinarith
    have b4 : 20 + 2 * (n * (c + 40 + (8 * (n * C) + 8))) + (8 * (n * (C + 2 * (n * C))) + 8) ≤
        50 * C * n ^ 2 := by nlinarith
    have b5 : x ≤ 50 * C * n ^ 3 := by
      refine s3.trans ((Nat.mul_le_mul_left n b4).trans (le_of_eq (by ring)))
    have b6 : C ≤ C * n ^ 3 := Nat.le_mul_of_pos_right _ (Nat.pow_pos hl)
    have b7 : C * n ^ 2 ≤ C * n ^ 3 := Nat.mul_le_mul_left _ a2
    nlinarith
  refine key.trans ?_
  have := Nat.mul_le_mul_left (69 * P.cst) h2
  nlinarith [Nat.zero_le (P.cst * (φ.size + 1) ^ 3)]

end NAE3

/-! ### Padding -/

/-- The target of the balanced model. -/
def reduceBal (φ : NAE3) : List Br := reduce P4 (padNum (reduce P4 0 φ).length) φ

/-- The same, as a counted program. -/
def padM (t : List Br) : Tick (List Br) := do
  tick (2 * t.length + 10)
  let p := padNum t.length
  tick (12 * p + t.length)
  pure (padS p ++ t)

theorem reduce_pad (P : Par) (p : ℕ) (φ : NAE3) : reduce P p φ = padS p ++ reduce P 0 φ := by
  simp [reduce, padS]

theorem padM_val (φ : NAE3) : (padM (reduce P4 0 φ)).val = reduceBal φ := by
  simp only [padM, val_bind, val_pure, reduceBal]
  rw [reduce_pad P4 (padNum _)]

theorem padM_steps (t : List Br) : (padM t).steps ≤ 4 * t.length + 40 := by
  simp only [padM, steps_bind, steps_tick, steps_pure, padNum]; omega

/-! ### From 3-SAT -/

/-- Map with a fixed charge per element. -/
def mapT {α β : Type} (c : ℕ) (f : α → β) : List α → Tick (List β)
  | [] => pure []
  | x :: l => do
    tick c
    let r ← mapT c f l
    pure (f x :: r)

theorem mapT_val {α β : Type} (c : ℕ) (f : α → β) : ∀ l, (mapT c f l).val = l.map f
  | [] => rfl
  | x :: l => by simp [mapT, mapT_val c f l]

theorem mapT_steps {α β : Type} (c : ℕ) (f : α → β) : ∀ l, (mapT c f l).steps = l.length * c
  | [] => by simp [mapT]
  | x :: l => by simp [mapT, mapT_steps c f l]; ring

namespace SAT3

variable (φ : SAT3)

/-- The not-all-equal formula, as a counted program.  One clause is read with `m + 30` steps. -/
def toNAEM : Tick NAE3 := do
  let a ← mapT 20 φ.varCl (List.finRange φ.n)
  let b ← mapT (φ.cls.length + 30) φ.clCl (List.finRange φ.cls.length)
  tick (φ.n + 3 * φ.cls.length + 10)
  pure ⟨φ.N, a ++ b.flatten⟩

theorem toNAEM_val : φ.toNAEM.val = φ.toNAE := by
  simp only [toNAEM, val_bind, val_pure, mapT_val]
  rfl

theorem toNAEM_steps : φ.toNAEM.steps ≤ 40 * (φ.size + 1) ^ 2 := by
  simp only [toNAEM, steps_bind, steps_tick, steps_pure, mapT_steps, List.length_finRange]
  unfold size
  nlinarith [Nat.zero_le φ.n, Nat.zero_le φ.cls.length]

/-- The complete reduction from 3-SAT without padding. -/
def redM (P : Par) : Tick (List Br) := do
  let ψ ← φ.toNAEM
  ψ.compileM P

/-- The complete reduction from 3-SAT to the balanced model. -/
def redBalM : Tick (List Br) := do
  let t ← φ.redM P4
  padM t

theorem redM_val (P : Par) : (φ.redM P).val = reduce P 0 φ.toNAE := by
  simp only [redM, val_bind, toNAEM_val, NAE3.compileM_val]

theorem redBalM_val : φ.redBalM.val = reduceBal φ.toNAE := by
  simp only [redBalM, val_bind, redM_val, padM_val]

theorem nae_size : φ.toNAE.size + 1 ≤ 5 * (φ.size + 1) := by
  have := φ.toNAE_size; unfold NAE3.size; omega

theorem redM_steps (P : Par) : (φ.redM P).steps ≤ 16000000 * P.cst * (φ.size + 1) ^ 3 := by
  have h1 := φ.toNAEM_steps
  have h2 := φ.toNAE.compileM_steps P
  have h3 : (φ.toNAE.size + 1) ^ 3 ≤ 125 * (φ.size + 1) ^ 3 := by
    have := Nat.pow_le_pow_left φ.nae_size 3
    rwa [Nat.mul_pow] at this
  have hC : 16 ≤ P.cst := by unfold Par.cst; omega
  simp only [redM, steps_bind, toNAEM_val]
  have h4 := Nat.mul_le_mul_left (120000 * P.cst) h3
  have h5 : (φ.size + 1) ^ 2 ≤ (φ.size + 1) ^ 3 := Nat.pow_le_pow_right (by omega) (by omega)
  have h6 : (φ.size + 1) ^ 3 ≤ P.cst * (φ.size + 1) ^ 3 := Nat.le_mul_of_pos_left _ (by omega)
  nlinarith

/-- Size of the target. -/
theorem red_len (P : Par) : (reduce P 0 φ.toNAE).length ≤ 14400 * P.cst * (φ.size + 1) ^ 2 := by
  have h1 := len_reduce P φ.toNAE
  have h2 : (φ.toNAE.size + 1) ^ 2 ≤ 25 * (φ.size + 1) ^ 2 := by
    have := Nat.pow_le_pow_left φ.nae_size 2
    rwa [Nat.mul_pow] at this
  have := Nat.mul_le_mul_left (576 * P.cst) h2
  nlinarith

theorem redBal_len : (reduceBal φ.toNAE).length ≤ 1100000 * (φ.size + 1) ^ 2 := by
  have h1 := φ.red_len P4
  have hc : P4.cst = 35 := rfl
  rw [hc] at h1
  have h2 : 1 ≤ (φ.size + 1) ^ 2 := Nat.one_le_pow _ _ (by omega)
  unfold reduceBal
  rw [reduce_pad, List.length_append, len_padS]
  unfold padNum
  omega

theorem redBalM_steps : φ.redBalM.steps ≤ 600000000 * (φ.size + 1) ^ 3 := by
  have h1 := φ.redM_steps P4
  have hc : P4.cst = 35 := rfl
  rw [hc] at h1
  have h2 := φ.red_len P4
  rw [hc] at h2
  have h3 := padM_steps (reduce P4 0 φ.toNAE)
  have h4 : (φ.size + 1) ^ 2 ≤ (φ.size + 1) ^ 3 := Nat.pow_le_pow_right (by omega) (by omega)
  have h5 : 1 ≤ (φ.size + 1) ^ 2 := Nat.one_le_pow _ _ (by omega)
  simp only [redBalM, steps_bind, redM_val]
  omega

end SAT3

end RNAComplexity
