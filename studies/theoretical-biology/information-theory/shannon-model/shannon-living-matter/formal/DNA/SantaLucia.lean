/-
SantaLucia 2004 DNA nearest-neighbour parameters (exact integers, dcal/mol, 37 °C) and the models of
PARAMETERS.md: single-stem hairpins, single-segment duplexes, run ≤ 3, GC 40–60 %, NoGQuadruplex,
Hamming distance and single-deletion codes.
Author: Pomirleanu Vlad-Andrei
-/
namespace DNA

/-! ## Letters -/

inductive B where
  | A | C | G | T
  deriving DecidableEq, Repr

namespace B
def comp : B → B
  | A => T | C => G | G => C | T => A
def idx : B → Nat
  | A => 0 | C => 1 | G => 2 | T => 3
def isAT : B → Bool
  | A => true | T => true | _ => false
def isGC (b : B) : Bool := !b.isAT
def all : List B := [A, C, G, T]
theorem comp_comp (b : B) : b.comp.comp = b := by cases b <;> rfl
theorem mem_all (b : B) : b ∈ all := by cases b <;> simp [all]
end B
open B

/-! ## SantaLucia 2004, Table 1 -/

/-- Watson–Crick stack `5'-xy-3' / 3'-x'y'-5'`. -/
def st : B → B → Int
  | A, A => -100 | A, C => -144 | A, G => -128 | A, T => -88
  | C, A => -145 | C, C => -184 | C, G => -217 | C, T => -128
  | G, A => -130 | G, C => -224 | G, G => -184 | G, T => -144
  | T, A => -58  | T, C => -130 | T, G => -145 | T, T => -100

def initiation : Int := 196
def terminalAT : Int := 5
def symmetry : Int := 43

/-- The stack read on the other strand is the same stack. -/
theorem st_symm (x y : B) : st x y = st y.comp x.comp := by cases x <;> cases y <;> rfl

/-- The ten distinct values of Table 1. -/
theorem st_values : st A A = -100 ∧ st A T = -88 ∧ st T A = -58 ∧ st C A = -145 ∧ st G T = -144 ∧
    st C T = -128 ∧ st G A = -130 ∧ st C G = -217 ∧ st G C = -224 ∧ st G G = -184 := by decide

theorem st_ge (x y : B) : -224 ≤ st x y := by cases x <;> cases y <;> decide
theorem st_le (x y : B) : st x y ≤ -58 := by cases x <;> cases y <;> decide

/-! ## Hairpin loop initiation -/

/-- Tabulated hairpin loops: `(size, ΔG)`. -/
def hpTable : List (Nat × Int) :=
  [(3, 350), (4, 350), (5, 330), (6, 400), (7, 420), (8, 430), (9, 450), (10, 460), (12, 500), (14, 510),
   (16, 530), (18, 550), (20, 570), (25, 610), (30, 630)]

/-- `⌊2.44 R T ln(n/x)⌋ = ⌊⌊log₂(n²⁶⁰⁶ / x²⁶⁰⁶)⌋ / 25⌋`. -/
def ext (n x : Nat) : Int := Int.ofNat (Nat.log2 (n ^ 2606 / x ^ 2606) / 25)

/-- Largest tabulated entry with size `≤ n` (the first entry for smaller `n`). -/
def below (n : Nat) : List (Nat × Int) → Nat × Int → Nat × Int
  | [], d => d
  | (s, g) :: r, d => if s ≤ n then below n r (s, g) else d

def hp (l : Nat) : Int :=
  let e := below l hpTable (3, 350)
  if e.1 = l then e.2 else e.2 + ext l e.1

theorem hp_table : (hpTable.map fun e => hp e.1) = hpTable.map Prod.snd := by decide

theorem ext_nonneg (n x : Nat) : 0 ≤ ext n x := Int.natCast_nonneg _

theorem below_ge (n : Nat) : ∀ (t : List (Nat × Int)) (d : Nat × Int), 330 ≤ d.2 → (∀ e ∈ t, 330 ≤ e.2) → 330 ≤ (below n t d).2
  | [], d, hd, _ => hd
  | (s, g) :: r, d, hd, ht => by
    unfold below
    split
    · exact below_ge n r (s, g) (ht _ (List.mem_cons_self ..)) (fun e he => ht e (List.mem_cons_of_mem _ he))
    · exact hd

/-- Every hairpin loop costs at least 330 (the minimum, at five sites). -/
theorem hp_ge (l : Nat) : 330 ≤ hp l := by
  have h := below_ge l hpTable (3, 350) (by decide) (by decide)
  unfold hp
  simp only
  split
  · exact h
  · have := ext_nonneg l (below l hpTable (3, 350)).1; omega

/-! ## Words -/

abbrev Word := List B

/-- Letter `i` (A beyond the end). -/
def at_ (w : Word) (i : Nat) : B := w.getD i .A

/-- Sum of the `k - 1` stacks of the segment `w[i..i+k-1]`. -/
def stacks (w : Word) (i : Nat) : Nat → Int
  | 0 => 0
  | 1 => 0
  | k + 2 => stacks w i (k + 1) + st (at_ w (i + k)) (at_ w (i + k + 1))

def atPen (b : B) : Int := if b.isAT then terminalAT else 0

/-! ### Hairpins -/

/-- `(i, j, k)`: `w[i+t]` pairs with `w[j-t]` for `t < k`, and the loop has `j + 1 - i - 2k ≥ 3` sites. -/
def IsStem (w : Word) (i j k : Nat) : Prop :=
  1 ≤ k ∧ j < w.length ∧ i + 2 * k + 2 ≤ j ∧ ∀ t, t < k → (at_ w (i + t)).comp = at_ w (j - t)

def stemE (w : Word) (i j k : Nat) : Int := stacks w i k + hp (j + 1 - i - 2 * k) + atPen (at_ w i)

/-- Hairpin-free: every hairpin has free energy at least `-τ`. -/
def HF (τ : Int) (w : Word) : Prop := ∀ i j k, IsStem w i j k → -τ ≤ stemE w i j k

/-! ### Duplexes -/

/-- `u[a..a+k-1]` pairs antiparallel with `v[b..b+k-1]`. -/
def IsSeg (u v : Word) (a b k : Nat) : Prop :=
  1 ≤ k ∧ a + k ≤ u.length ∧ b + k ≤ v.length ∧ ∀ t, t < k → (at_ u (a + t)).comp = at_ v (b + k - 1 - t)

def segE (u : Word) (a k : Nat) (sym : Bool) : Int :=
  initiation + stacks u a k + atPen (at_ u a) + atPen (at_ u (a + k - 1)) + (if sym then symmetry else 0)

/-- Two different molecules `u` and `v` form no duplex below `-τ`. -/
def NoCross (τ : Int) (u v : Word) : Prop := ∀ a b k, IsSeg u v a b k → -τ ≤ segE u a k false

/-- Two copies of `u` form no duplex below `-τ` (symmetry correction for self-complementary segments). -/
def NoSelf (τ : Int) (u : Word) : Prop := ∀ a b k, IsSeg u u a b k → -τ ≤ segE u a k (a == b)

/-! ### Sequence constraints -/

def RunOK (w : Word) : Prop := ∀ i, i + 3 < w.length → ¬ (at_ w i = at_ w (i + 1) ∧ at_ w (i + 1) = at_ w (i + 2) ∧ at_ w (i + 2) = at_ w (i + 3))

def gcCount : Word → Nat
  | [] => 0
  | b :: r => (if b.isGC then 1 else 0) + gcCount r

def GCOK (w : Word) : Prop := 2 * w.length ≤ 5 * gcCount w ∧ 5 * gcCount w ≤ 3 * w.length

def ggg (w : Word) (p : Nat) : Prop := p + 2 < w.length ∧ at_ w p = .G ∧ at_ w (p + 1) = .G ∧ at_ w (p + 2) = .G

/-- No `GGG N₁₋₇ GGG N₁₋₇ GGG N₁₋₇ GGG`. -/
def NoGQ (w : Word) : Prop := ∀ p₁ p₂ p₃ p₄, ggg w p₁ → ggg w p₂ → ggg w p₃ → ggg w p₄ →
  p₁ + 4 ≤ p₂ → p₂ ≤ p₁ + 10 → p₂ + 4 ≤ p₃ → p₃ ≤ p₂ + 10 → p₃ + 4 ≤ p₄ → p₄ ≤ p₃ + 10 → False

/-- All constraints of a storage word. -/
def Admissible (τ : Int) (w : Word) : Prop := RunOK w ∧ GCOK w ∧ NoGQ w ∧ HF τ w

/-! ## Executable checks -/

def allR (p : Nat → Bool) : Nat → Bool
  | 0 => true
  | n + 1 => allR p n && p n

theorem allR_spec {p : Nat → Bool} : ∀ {n}, allR p n = true → ∀ i, i < n → p i = true
  | 0, _, i, hi => absurd hi (Nat.not_lt_zero _)
  | n + 1, h, i, hi => by
    simp only [allR, Bool.and_eq_true] at h
    rcases Nat.lt_succ_iff_lt_or_eq.mp hi with hi | hi
    · exact allR_spec h.1 i hi
    · subst hi; exact h.2

theorem allR_of {p : Nat → Bool} : ∀ {n}, (∀ i, i < n → p i = true) → allR p n = true
  | 0, _ => rfl
  | n + 1, h => by
    simp only [allR, Bool.and_eq_true]
    exact ⟨allR_of (fun i hi => h i (by omega)), h n (by omega)⟩

def pairsB (w : Word) (i j k : Nat) : Bool := allR (fun t => (at_ w (i + t)).comp == at_ w (j - t)) k

theorem pairsB_spec {w : Word} {i j k : Nat} (h : ∀ t, t < k → (at_ w (i + t)).comp = at_ w (j - t)) : pairsB w i j k = true :=
  allR_of fun t ht => by simp only [beq_iff_eq]; exact h t ht

theorem pairsB_sound {w : Word} {i j k : Nat} (h : pairsB w i j k = true) : ∀ t, t < k → (at_ w (i + t)).comp = at_ w (j - t) :=
  fun t ht => by have := allR_spec h t ht; simpa only [beq_iff_eq] using this

def hfB (τ : Int) (w : Word) : Bool :=
  let n := w.length
  allR (fun i => allR (fun j => allR (fun k =>
    !(decide (1 ≤ k) && decide (i + 2 * k + 2 ≤ j) && pairsB w i j k) || decide (-τ ≤ stemE w i j k)) n) n) n

theorem hf_of_check {τ : Int} {w : Word} (h : hfB τ w = true) : HF τ w := by
  intro i j k ⟨hk, hj, hl, hp⟩
  have hi : i < w.length := by omega
  have hk' : k < w.length := by omega
  have := allR_spec (allR_spec (allR_spec h i hi) j hj) k hk'
  simp only [hk, hl, decide_true, Bool.true_and, pairsB_spec hp, Bool.not_true, Bool.false_or,
    decide_eq_true_eq] at this
  exact this

def segB (u v : Word) (a b k : Nat) : Bool := allR (fun t => (at_ u (a + t)).comp == at_ v (b + k - 1 - t)) k

theorem segB_spec {u v : Word} {a b k : Nat} (h : ∀ t, t < k → (at_ u (a + t)).comp = at_ v (b + k - 1 - t)) : segB u v a b k = true :=
  allR_of fun t ht => by simp only [beq_iff_eq]; exact h t ht

theorem segB_sound {u v : Word} {a b k : Nat} (h : segB u v a b k = true) : ∀ t, t < k → (at_ u (a + t)).comp = at_ v (b + k - 1 - t) :=
  fun t ht => by have := allR_spec h t ht; simpa only [beq_iff_eq] using this

def crossB (τ : Int) (u v : Word) : Bool :=
  allR (fun a => allR (fun b => allR (fun k =>
    !(decide (1 ≤ k) && decide (a + k ≤ u.length) && decide (b + k ≤ v.length) && segB u v a b k) ||
      decide (-τ ≤ segE u a k false)) (v.length + 1)) v.length) u.length

def selfB (τ : Int) (u : Word) : Bool :=
  allR (fun a => allR (fun b => allR (fun k =>
    !(decide (1 ≤ k) && decide (a + k ≤ u.length) && decide (b + k ≤ u.length) && segB u u a b k) ||
      decide (-τ ≤ segE u a k (a == b))) (u.length + 1)) u.length) u.length

theorem cross_of_check {τ : Int} {u v : Word} (h : crossB τ u v = true) : NoCross τ u v := by
  intro a b k ⟨hk, ha, hb, hp⟩
  have := allR_spec (allR_spec (allR_spec h a (by omega)) b (by omega)) k (by omega)
  simp only [hk, ha, hb, decide_true, Bool.true_and, segB_spec hp, Bool.not_true, Bool.false_or,
    decide_eq_true_eq] at this
  exact this

theorem self_of_check {τ : Int} {u : Word} (h : selfB τ u = true) : NoSelf τ u := by
  intro a b k ⟨hk, ha, hb, hp⟩
  have := allR_spec (allR_spec (allR_spec h a (by omega)) b (by omega)) k (by omega)
  simp only [hk, ha, hb, decide_true, Bool.true_and, segB_spec hp, Bool.not_true, Bool.false_or,
    decide_eq_true_eq] at this
  exact this

def runB (w : Word) : Bool :=
  allR (fun i => !(decide (i + 3 < w.length)) ||
    !(at_ w i == at_ w (i + 1) && at_ w (i + 1) == at_ w (i + 2) && at_ w (i + 2) == at_ w (i + 3))) w.length

theorem run_of_check {w : Word} (h : runB w = true) : RunOK w := by
  intro i hi ⟨h1, h2, h3⟩
  have := allR_spec h i (by omega)
  simp [hi, h1, h2, h3] at this

def gcB (w : Word) : Bool := decide (2 * w.length ≤ 5 * gcCount w) && decide (5 * gcCount w ≤ 3 * w.length)

theorem gc_of_check {w : Word} (h : gcB w = true) : GCOK w := by
  simp only [gcB, Bool.and_eq_true, decide_eq_true_eq] at h; exact h

def gggB (w : Word) (p : Nat) : Bool := decide (p + 2 < w.length) && at_ w p == .G && at_ w (p + 1) == .G && at_ w (p + 2) == .G

theorem gggB_of {w : Word} {p : Nat} (h : ggg w p) : gggB w p = true := by
  obtain ⟨h0, h1, h2, h3⟩ := h; simp [gggB, h0, h1, h2, h3]

/-- No position starts a chain of four `GGG` blocks. -/
def gqB (w : Word) : Bool :=
  allR (fun p₁ => !gggB w p₁ || allR (fun d₂ => !gggB w (p₁ + 4 + d₂) || allR (fun d₃ => !gggB w (p₁ + 4 + d₂ + 4 + d₃) ||
    allR (fun d₄ => !gggB w (p₁ + 4 + d₂ + 4 + d₃ + 4 + d₄)) 7) 7) 7) w.length

theorem gq_of_check {w : Word} (h : gqB w = true) : NoGQ w := by
  intro p₁ p₂ p₃ p₄ g₁ g₂ g₃ g₄ a₁ b₁ a₂ b₂ a₃ b₃
  have h1 := allR_spec h p₁ (by obtain ⟨x, _⟩ := g₁; omega)
  rw [gggB_of g₁, Bool.not_true, Bool.false_or] at h1
  have h2 := allR_spec h1 (p₂ - p₁ - 4) (by omega)
  rw [show p₁ + 4 + (p₂ - p₁ - 4) = p₂ by omega, gggB_of g₂, Bool.not_true, Bool.false_or] at h2
  have h3 := allR_spec h2 (p₃ - p₂ - 4) (by omega)
  rw [show p₂ + 4 + (p₃ - p₂ - 4) = p₃ by omega, gggB_of g₃, Bool.not_true, Bool.false_or] at h3
  have h4 := allR_spec h3 (p₄ - p₃ - 4) (by omega)
  rw [show p₃ + 4 + (p₄ - p₃ - 4) = p₄ by omega, gggB_of g₄] at h4
  exact absurd h4 (by decide)

def admB (τ : Int) (w : Word) : Bool := runB w && gcB w && gqB w && hfB τ w

theorem adm_of_check {τ : Int} {w : Word} (h : admB τ w = true) : Admissible τ w := by
  simp only [admB, Bool.and_eq_true] at h
  exact ⟨run_of_check h.1.1.1, gc_of_check h.1.1.2, gq_of_check h.1.2, hf_of_check h.2⟩

/-! ## Minimum energies (for the cross-check with the C++ engine) -/

/-- Minimum of an optional value and a candidate. -/
def omin (o : Option Int) (e : Int) : Option Int := match o with | none => some e | some x => some (min x e)

/-- Minimum hairpin energy over all stems (`none`: no stem). -/
def hairpinMin (w : Word) : Option Int :=
  let n := w.length
  (List.range n).foldl (fun o i => (List.range n).foldl (fun o j => (List.range n).foldl (fun o k =>
    if 1 ≤ k ∧ i + 2 * k + 2 ≤ j ∧ pairsB w i j k = true then omin o (stemE w i j k) else o) o) o) none

/-- Minimum duplex energy of two different molecules. -/
def duplexMin (u v : Word) : Option Int :=
  (List.range u.length).foldl (fun o a => (List.range v.length).foldl (fun o b => (List.range (v.length + 1)).foldl (fun o k =>
    if 1 ≤ k ∧ a + k ≤ u.length ∧ b + k ≤ v.length ∧ segB u v a b k = true then omin o (segE u a k false) else o) o) o) none

/-! ## Distances -/

def hamming : Word → Word → Nat
  | [], [] => 0
  | a :: r, b :: s => (if a = b then 0 else 1) + hamming r s
  | _, _ => 0

/-- Single-deletion code: no common subsequence of length `n - 1`. -/
def Del1Free (u v : Word) : Prop := ∀ i j, i < u.length → j < v.length → u.eraseIdx i ≠ v.eraseIdx j

/-- A storage codebook: admissible words, no self-dimer, no cross-dimer, and the distance condition. -/
structure Codebook (τ τI : Int) (dist : Word → Word → Prop) (C : List Word) : Prop where
  nodup : C.Nodup
  adm : ∀ u ∈ C, Admissible τ u
  self : ∀ u ∈ C, NoSelf τI u
  cross : ∀ u ∈ C, ∀ v ∈ C, u ≠ v → NoCross τI u v
  dist : ∀ u ∈ C, ∀ v ∈ C, u ≠ v → dist u v

end DNA
