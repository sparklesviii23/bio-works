import Complexity.Reduction

/-!
# From 3-SAT to not-all-equal 3-SAT

A formula with `n` variables and `m` clauses becomes a not-all-equal formula
with `2 n + 2 m + 1` variables: a variable and its negation for every variable
of the formula, an auxiliary variable and its negation for every clause, and a
reference variable for the value `false`.
-/

set_option autoImplicit false

namespace RNAComplexity

/-- A literal: a variable and a sign (`true` means positive). -/
abbrev Lit (n : ℕ) := Fin n × Bool

/-- Formulas with clauses of three literals. -/
structure SAT3 where
  n : ℕ
  cls : List (Lit n × Lit n × Lit n)

namespace SAT3

/-- Value of a literal. -/
def lit {n : ℕ} (a : Fin n → Bool) (l : Lit n) : Bool := if l.2 then a l.1 else !a l.1

/-- Satisfiability. -/
def Sat (φ : SAT3) : Prop :=
  ∃ a : Fin φ.n → Bool, ∀ c ∈ φ.cls, (lit a c.1 || lit a c.2.1 || lit a c.2.2) = true

variable (φ : SAT3)

/-- Number of variables of the not-all-equal formula. -/
def N : ℕ := 2 * φ.n + 2 * φ.cls.length + 1

/-- The variable that stands for a literal. -/
def lv (l : Lit φ.n) : Fin φ.N :=
  ⟨if l.2 then l.1.val else φ.n + l.1.val, by have := l.1.isLt; unfold N; split <;> omega⟩

/-- The auxiliary variable of a clause. -/
def zv (c : Fin φ.cls.length) : Fin φ.N := ⟨2 * φ.n + c.val, by have := c.isLt; unfold N; omega⟩

/-- Its negation. -/
def zn (c : Fin φ.cls.length) : Fin φ.N :=
  ⟨2 * φ.n + φ.cls.length + c.val, by have := c.isLt; unfold N; omega⟩

/-- The reference variable. -/
def fv : Fin φ.N := ⟨2 * φ.n + 2 * φ.cls.length, by unfold N; omega⟩

/-- Clauses for one variable. -/
def varCl (v : Fin φ.n) : Fin φ.N × Fin φ.N × Fin φ.N := (φ.lv (v, true), φ.lv (v, true), φ.lv (v, false))

/-- Clauses for one clause. -/
def clCl (c : Fin φ.cls.length) : List (Fin φ.N × Fin φ.N × Fin φ.N) :=
  [(φ.zv c, φ.zv c, φ.zn c), (φ.lv φ.cls[c].1, φ.lv φ.cls[c].2.1, φ.zv c),
    (φ.zn c, φ.lv φ.cls[c].2.2, φ.fv)]

/-- The not-all-equal formula. -/
def toNAE : NAE3 where
  n := φ.N
  cls := (List.finRange φ.n).map φ.varCl ++ (List.finRange φ.cls.length).flatMap φ.clCl

theorem mem_toNAE {q : Fin φ.N × Fin φ.N × Fin φ.N} : q ∈ φ.toNAE.cls ↔
    (∃ v, q = φ.varCl v) ∨ (∃ c, q ∈ φ.clCl c) := by
  have e : φ.toNAE.cls =
    ((List.finRange φ.n).map φ.varCl ++ (List.finRange φ.cls.length).flatMap φ.clCl :
      List (Fin φ.N × Fin φ.N × Fin φ.N)) := rfl
  rw [e]
  refine List.mem_append.trans (or_congr ?_ ?_)
  · rw [List.mem_map]
    constructor
    · rintro ⟨v, _, rfl⟩; exact ⟨v, rfl⟩
    · rintro ⟨v, rfl⟩; exact ⟨v, List.mem_finRange v, rfl⟩
  · rw [List.mem_flatMap]
    constructor
    · rintro ⟨c, _, h⟩; exact ⟨c, h⟩
    · rintro ⟨c, h⟩; exact ⟨c, List.mem_finRange c, h⟩

/-- Values of all variables of the not-all-equal formula. -/
def ext (a : Fin φ.n → Bool) (z : Fin φ.cls.length → Bool) (i : Fin φ.N) : Bool :=
  if h : i.val < φ.n then a ⟨i.val, h⟩
  else if h : i.val < 2 * φ.n then !a ⟨i.val - φ.n, by omega⟩
  else if h : i.val < 2 * φ.n + φ.cls.length then z ⟨i.val - 2 * φ.n, by omega⟩
  else if h : i.val < 2 * φ.n + 2 * φ.cls.length then !z ⟨i.val - (2 * φ.n + φ.cls.length), by omega⟩
  else false

theorem ext_lv (a : Fin φ.n → Bool) (z : Fin φ.cls.length → Bool) (l : Lit φ.n) :
    φ.ext a z (φ.lv l) = lit a l := by
  obtain ⟨v, b⟩ := l
  have := v.isLt
  cases b
  · simp only [ext, lv, lit, Bool.false_eq_true, ite_false]
    rw [dite_eq_right (by omega), dite_eq_left (by omega)]
    congr 2; apply Fin.ext; simp
  · simp only [ext, lv, lit, ite_true]
    rw [dite_eq_left this]

theorem ext_zv (a : Fin φ.n → Bool) (z : Fin φ.cls.length → Bool) (c : Fin φ.cls.length) :
    φ.ext a z (φ.zv c) = z c := by
  have := c.isLt
  have hv : (φ.zv c).val = 2 * φ.n + c.val := rfl
  generalize φ.zv c = i at hv ⊢
  unfold ext
  rw [dite_eq_right (by omega), dite_eq_right (by omega), dite_eq_left (by omega)]
  congr 1; apply Fin.ext; simp [hv]

theorem ext_zn (a : Fin φ.n → Bool) (z : Fin φ.cls.length → Bool) (c : Fin φ.cls.length) :
    φ.ext a z (φ.zn c) = !z c := by
  have := c.isLt
  have hv : (φ.zn c).val = 2 * φ.n + φ.cls.length + c.val := rfl
  generalize φ.zn c = i at hv ⊢
  unfold ext
  rw [dite_eq_right (by omega), dite_eq_right (by omega), dite_eq_right (by omega),
    dite_eq_left (by omega)]
  congr 2; apply Fin.ext; simp [hv]

theorem ext_fv (a : Fin φ.n → Bool) (z : Fin φ.cls.length → Bool) : φ.ext a z φ.fv = false := by
  have hv : φ.fv.val = 2 * φ.n + 2 * φ.cls.length := rfl
  generalize φ.fv = i at hv ⊢
  unfold ext
  rw [dite_eq_right (by omega), dite_eq_right (by omega), dite_eq_right (by omega),
    dite_eq_right (by omega)]

/-- The formula is satisfiable if and only if its not-all-equal version is. -/
theorem sat_iff_nae : φ.Sat ↔ φ.toNAE.Sat := by
  constructor
  · rintro ⟨a, ha⟩
    let z : Fin φ.cls.length → Bool := fun c => !(lit a φ.cls[c].1 || lit a φ.cls[c].2.1)
    suffices key : ∀ q : Fin φ.N × Fin φ.N × Fin φ.N, ((∃ v, q = φ.varCl v) ∨ (∃ c, q ∈ φ.clCl c)) →
        ¬ (φ.ext a z q.1 = φ.ext a z q.2.1 ∧ φ.ext a z q.2.1 = φ.ext a z q.2.2) from
      ⟨φ.ext a z, fun q hq => key q (φ.mem_toNAE.1 hq)⟩
    intro q hq
    rcases hq with ⟨v, rfl⟩ | ⟨c, hc⟩
    · have h1 := φ.ext_lv a z (v, true)
      have h2 := φ.ext_lv a z (v, false)
      show ¬ (φ.ext a z (φ.lv (v, true)) = φ.ext a z (φ.lv (v, true)) ∧
        φ.ext a z (φ.lv (v, true)) = φ.ext a z (φ.lv (v, false)))
      rw [h1, h2]
      simp [lit]
    · have hcl := ha φ.cls[c] (List.getElem_mem _)
      have hz : z c = !(lit a φ.cls[c].1 || lit a φ.cls[c].2.1) := rfl
      simp only [clCl, List.mem_cons, List.not_mem_nil, or_false] at hc
      rcases hc with rfl | rfl | rfl
      · show ¬ (φ.ext a z (φ.zv c) = φ.ext a z (φ.zv c) ∧ φ.ext a z (φ.zv c) = φ.ext a z (φ.zn c))
        rw [ext_zv, ext_zn]; simp
      · show ¬ (φ.ext a z (φ.lv φ.cls[c].1) = φ.ext a z (φ.lv φ.cls[c].2.1) ∧
          φ.ext a z (φ.lv φ.cls[c].2.1) = φ.ext a z (φ.zv c))
        rw [ext_lv, ext_lv, ext_zv, hz]
        cases lit a φ.cls[c].1 <;> cases lit a φ.cls[c].2.1 <;> simp
      · show ¬ (φ.ext a z (φ.zn c) = φ.ext a z (φ.lv φ.cls[c].2.2) ∧
          φ.ext a z (φ.lv φ.cls[c].2.2) = φ.ext a z φ.fv)
        rw [ext_lv, ext_zn, ext_fv, hz]
        revert hcl
        cases lit a φ.cls[c].1 <;> cases lit a φ.cls[c].2.1 <;> cases lit a φ.cls[c].2.2 <;> simp
  · rintro ⟨b, hb⟩
    change Fin φ.N → Bool at b
    have hb' : ∀ q : Fin φ.N × Fin φ.N × Fin φ.N, q ∈ φ.toNAE.cls →
      ¬ (b q.1 = b q.2.1 ∧ b q.2.1 = b q.2.2) := hb
    refine ⟨fun v => b (φ.lv (v, true)) ^^ b φ.fv, fun q hq => ?_⟩
    obtain ⟨i, hi, rfl⟩ := List.getElem_of_mem hq
    let c : Fin φ.cls.length := ⟨i, hi⟩
    have hv : ∀ l : Lit φ.n, lit (fun v => b (φ.lv (v, true)) ^^ b φ.fv) l = (b (φ.lv l) ^^ b φ.fv) := by
      rintro ⟨v, s⟩
      cases s
      · have := hb' (φ.varCl v) (φ.mem_toNAE.2 (Or.inl ⟨v, rfl⟩))
        simp only [varCl, true_and] at this
        simp only [lit, Bool.false_eq_true, ite_false]
        revert this
        cases b (φ.lv (v, true)) <;> cases b (φ.lv (v, false)) <;> cases b φ.fv <;> simp
      · simp [lit]
    have h1 := hb' (φ.zv c, φ.zv c, φ.zn c) (φ.mem_toNAE.2 (Or.inr ⟨c, by simp [clCl]⟩))
    have h2 := hb' (φ.lv φ.cls[c].1, φ.lv φ.cls[c].2.1, φ.zv c)
      (φ.mem_toNAE.2 (Or.inr ⟨c, by simp [clCl]⟩))
    have h3 := hb' (φ.zn c, φ.lv φ.cls[c].2.2, φ.fv) (φ.mem_toNAE.2 (Or.inr ⟨c, by simp [clCl]⟩))
    show (lit _ φ.cls[c].1 || lit _ φ.cls[c].2.1 || lit _ φ.cls[c].2.2) = true
    rw [hv, hv, hv]
    simp only at h1 h2 h3
    revert h1 h2 h3
    cases b (φ.zv c) <;> cases b (φ.zn c) <;> cases b (φ.lv φ.cls[c].1) <;>
      cases b (φ.lv φ.cls[c].2.1) <;> cases b (φ.lv φ.cls[c].2.2) <;> cases b φ.fv <;> simp

/-- Number of variables plus number of clauses. -/
def size : ℕ := φ.n + φ.cls.length

theorem toNAE_len : φ.toNAE.cls.length = φ.n + 3 * φ.cls.length := by
  simp [toNAE, clCl, List.length_flatMap]
  omega

theorem toNAE_size : φ.toNAE.n + φ.toNAE.cls.length ≤ 5 * φ.size + 1 := by
  rw [toNAE_len]
  show φ.N + _ ≤ _
  unfold N size; omega

end SAT3

end RNAComplexity
