/-
Traceback: an optimal structure from the tables (no Mathlib).
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Core
import Tier1.Tree
namespace Tier1
open Turner (Base SS)
open FullTurner Tick

/-- The first `m` in `k, k + 1, …, k + c - 1` with `p m`. -/
def findM (p : Nat → Bool) : Nat → Nat → Tick (Option Nat)
  | 0, _ => pure none
  | c + 1, k => do
    tick 40
    if p k then pure (some k) else findM p c (k + 1)

/-- The first pair `(s, a)` with `a ≤ s` and `p s a`, for `s = k, …, k + c - 1`. -/
def find2 (p : Nat → Nat → Bool) : Nat → Nat → Tick (Option (Nat × Nat))
  | 0, _ => pure none
  | c + 1, k => do
    tick 5
    match ← findM (p k) (k + 1) 0 with
    | some a => pure (some (k, a))
    | none => find2 p c (k + 1)

variable {P : Type} [DecidableEq P] (O : Ops P) (A : Weights P) (n B : Nat) (T : Tab P)

/-- Weight of an interior loop. -/
def interP (i j a b : Nat) : P :=
  if 2 ≤ a ∧ 2 ≤ b ∧ 6 ≤ a + b then
    O.mul (O.mul (A.init (a + b)) (A.outer i j)) (O.mul (A.asym ((a - b) + (b - a))) (A.inner (i + 1 + a) (j - 1 - b)))
  else A.small i j a b

mutual
/-- An optimal derivation of the pair `(i, j)`. -/
def traceV : Nat → Nat → Nat → Tick (D .V)
  | 0, _, _ => pure (.hairpin 0)
  | f + 1, i, j => do
    tick 20
    if look O n T.V i j = A.hairpin i j then pure (.hairpin (j - i - 1)) else
    match ← find2 (fun s a => look O n T.V i j =
        O.mul (interP O A i j a (s - a)) (look O n T.V (i + 1 + a) (j - 1 - (s - a)))) (min (B + 1) (j - i - 2)) 0 with
    | some (s, a) => do
      let t ← traceV f (i + 1 + a) (j - 1 - (s - a))
      pure (.interior a t (s - a))
    | none =>
      match ← findM (fun k => look O n T.V i j =
          O.mul (A.mlClose i j) (O.mul (look O n T.M (i + 1) k) (look O n T.M1 k j))) (j - (i + 1 + 1)) (i + 1 + 1) with
      | some k => do
        let m ← traceM f (i + 1) k
        let x ← traceM1 f k j
        pure (.multi m x)
      | none => pure (.hairpin 0)
/-- An optimal derivation of `M1` on `[i, e)`. -/
def traceM1 : Nat → Nat → Nat → Tick (D .M1)
  | 0, _, _ => pure (.stem (.hairpin 0) 0)
  | f + 1, i, e => do
    tick 20
    if e ≤ i + 1 then pure (.stem (.hairpin 0) 0)
    else if look O n T.M1 i e = O.mul (A.mlBranch i (e - 1)) (look O n T.V i (e - 1)) then do
      let t ← traceV f i (e - 1)
      pure (.stem t 0)
    else do
      let x ← traceM1 f i (e - 1)
      pure x.bump
/-- An optimal derivation of `M` on `[i, e)` with one branch. -/
def traceM0 : Nat → Nat → Nat → Tick (D .M)
  | 0, _, _ => pure (.first 0 (.stem (.hairpin 0) 0))
  | f + 1, i, e => do
    tick 20
    if e ≤ i then pure (.first 0 (.stem (.hairpin 0) 0))
    else if look O n T.M0 i e = look O n T.M1 i e then do
      let x ← traceM1 f i e
      pure (.first 0 x)
    else do
      let m ← traceM0 f (i + 1) e
      pure m.mDot
/-- An optimal derivation of `M` on `[i, e)`. -/
def traceM : Nat → Nat → Nat → Tick (D .M)
  | 0, _, _ => pure (.first 0 (.stem (.hairpin 0) 0))
  | f + 1, i, e => do
    tick 20
    if look O n T.M i e = look O n T.M0 i e then traceM0 f i e else
    match ← findM (fun k => look O n T.M i e = O.mul (look O n T.M i k) (look O n T.M1 k e)) (e - (i + 1)) (i + 1) with
    | some k => do
      let m ← traceM f i k
      let x ← traceM1 f k e
      pure (.snoc m x)
    | none => pure (.first 0 (.stem (.hairpin 0) 0))
end

/-- An optimal derivation of the first `e` sites; `g` bounds the recursion of the other functions. -/
def traceW (W : Array P) (g : Nat) : Nat → Nat → Tick (D .W)
  | 0, _ => pure .eps
  | _ + 1, 0 => do tick 1; pure .eps
  | f + 1, e + 1 => do
    tick 20
    if W.getD (e + 1) O.zero = W.getD e O.zero then do
      let w ← traceW W g f e
      pure (.unp w)
    else
    match ← findM (fun i => W.getD (e + 1) O.zero = O.mul (W.getD i O.zero) (O.mul (A.ext i e) (look O n T.V i e))) e 0 with
    | some i => do
      let w ← traceW W g f i
      let v ← traceV O A n B T g i e
      pure (.branch w v)
    | none => pure .eps

/-- Tables and traceback: the optimal value and an optimal derivation. -/
def foldM : Tick (P × D .W) := do
  let r ← fill O A n B
  let t ← traceW O A n B r.1 r.2 (4 * n + 4) (n + 1) n
  tick 2
  pure (r.2.getD n O.zero, t)

/-- **Zuker's algorithm with traceback**: minimum free energy and an optimal structure, for the bound `B` on interior
loops. -/
def zukerFoldB (B : Nat) (w : List Base) : Tick (Cost × SS) := do
  let r ← foldM Cost.ops (turnerW some true w) w.length B
  tick (8 * (w.length + 1) ^ 2)
  pure (r.1, r.2.toSS)

/-- An optimal structure of the word, without a restriction of interior loops. -/
def zukerFold (w : List Base) : SS := (zukerFoldB w.length w).val.2

end Tier1
