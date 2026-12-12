# Baseline lock | single-stem DNA at threshold zero

Frozen before new calculations. Repository `bio-works`, HEAD `78ed70b92be9dd43e0aed3b283105805822b6541`. All sibling paths below are relative to that repository.

| Source in shannon-living-matter | SHA-256 |
|---|---|
| paper/main.tex | 55305bb92ed82865b687ce4d8807e06017863718e1d43eff0754b5b5d6a62563 |
| formal/DNA/SantaLucia.lean | 1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789 |

## [EXACT BOUND] Pre-existing rates

The brief matches Phase 5. The current manuscript already includes Phase 6. Each rational below is a growth factor, with rate given by its base-two logarithm. The printed rates are identifiers rounded by the authors. Only the exact expressions determine comparisons.

| Evidence | Printed bits/nt | Exact factor or source |
|---|---:|---|
| Historical Phase 5 Lean lower | 1.599761 | 78445000000000000000000000000^(1/60), shannon-living-matter-v5/formal/HardGapsV5/DNAIntervalV5.lean:304 |
| Historical Phase 5 integer lower | 1.647493 | 195805527166028541 / 62500000000000000 |
| Current Phase 6 Lean lower | 1.645214 | 3127943232870404859 / 1000000000000000000 |
| Current Phase 6 independent integer lower | 1.678832 | 64033713646312613 / 20000000000000000 |
| Current Phase 3 Lean upper | 1.962475 | 38973 / 10000 |

See paper/main.tex lines 90, 241, 255, 268–278, 716, the Phase 5 h1 certificate, shannon-living-matter-v6/formal/DNAV6/CertsW1.lean and shannon-living-matter-v6/data/w1/cert.txt. The last lower factor has log strictly between 1.678831 and 1.678832. Thus 1.678832 by itself is unsafe as a downward endpoint. This records the source results without claiming a fresh Lean replay.

## Manuscript definition verbatim (lines 120–129)

```tex
\paragraph{Single-stem DNA model.} The Watson--Crick stacks are those of SantaLucia~2004, Table~1 \cite{santalucia2004}, identical to SantaLucia~1998 \cite{santalucia1998}. Examples are GC/CG \(-224\), CG/GC \(-217\), GG/CC \(-184\) and TA/AT \(-58\). Hairpin-loop initiation uses the 2004 loop table for 3--30 sites and the exact integer extension
\[
\mathrm{hp}(l)=\mathrm{hp}(x)+\bigl\lfloor\lfloor\log_2(l^{2606}/x^{2606})\rfloor/25\bigr\rfloor
=\mathrm{hp}(x)+\lfloor 150.39\,\ln(l/x)\rfloor
\]
beyond the table, with \(2.44\,RT=150.39\)~dcal/mol. A stem \((i,j,k)\) pairs \(w[i+t]\) with \(w[j-t]\) for \(t<k\) and leaves a loop of at least three sites. Its energy is the sum of its stacks, the loop term and a terminal A\(\cdot\)T penalty of \(+5\). A word is \emph{admissible at threshold} \(\tau\) if it has no run of four equal letters, a GC count between 40 and 60\,\%, no motif \(\seq{GGG}N_{1\text{--}7}\seq{GGG}N_{1\text{--}7}\seq{GGG}N_{1\text{--}7}\seq{GGG}\), and no stem of energy below \(-\tau\). The capacity is
\[
\Cz=\limsup_{n\to\infty}\tfrac1n\log_2\#\{\text{admissible words of length }n\text{ at }\tau=0\}.
\]
Duplexes use initiation \(+196\), the terminal A\(\cdot\)T penalty and the symmetry term \(+43\). Terminal mismatches, dangles, special loops and interrupted stems are outside this model. The primer3 copies of the primary tables reproduce the stacks to within 1.5~dcal/mol and the loop values to within 1~dcal/mol.
```

## Executable definition excerpts verbatim

Use the integer expression at **every** missing table entry, including gaps below 30. The manuscript's 150.39 coefficient is rounded. Only the outer left base is charged. The loop length is j+1−i−2k with inclusive endpoints. Equality at energy zero is allowed. No duplex initiation or symmetry term enters. The motif spacings are differences of start positions. The GC test is global and inclusive. The multi-stem, RNA and codebook quantities are separate.

```lean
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

def st : B → B → Int
  | A, A => -100 | A, C => -144 | A, G => -128 | A, T => -88
  | C, A => -145 | C, C => -184 | C, G => -217 | C, T => -128
  | G, A => -130 | G, C => -224 | G, G => -184 | G, T => -144
  | T, A => -58  | T, C => -130 | T, G => -145 | T, T => -100

def initiation : Int := 196
def terminalAT : Int := 5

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
```

## Methods at the lock

Phase 3 deletes witnessed violations in a 12-symbol window and checks a positive upper vector on all 4^11 contexts (shannon-living-matter-v3/tools/gen_upper_window.cpp). Phase 5 reports larger windows as [EMPIRICAL ESTIMATE] only, citing storage costs in DISPROVED_LOG_V5.md V5-D2. Phase 6 uses a restricted graph, excludes complementary long arms, counts short-arm defects by total length, takes a worst starting state per length and removes the two GC tails by exponential tilting (shannon-living-matter-v6/data/w1/REPORT.txt and tools/w1_check.py). Its Lean and integer proofs use different window sets. Finite searches for high-entropy languages and extrapolations of the uncounted tail do not establish universal impossibility.

### Manuscript statements verbatim

```tex
\begin{theorem}[Phase~3]\label{thm:p3}
Every list of distinct admissible words of length \(n+11\) has at most \(4^{11}\cdot 216055299\cdot 3.8973^n\) elements. Hence \(\Cz\le\log_2 3.8973=1.962475\), and \(1.571723\le\Cz\le 1.962475\).
\leanline{\leanname{DNAV3.capacity_upperW}, \leanname{DNAV3.capacity_interval}}
\end{theorem}

\begin{theorem}[Phase~6]\label{thm:w1}
For the tiered language on 472 five-letter windows and every \(N\), there is a duplicate-free list \(W_s\) of admissible words of length \(5N\) with \(\mathrm{BN}^{5N} r_0\le\mathrm{BD}^{5N}\,2^{64}\,(\#W_s+L+H)\), where \(L\) and \(H\) are the tilted counts of low- and high-GC words. Both GC exceptions grow strictly slower than \(\beta^{5N}\), and \(2^{16452}\,\mathrm{BD}^{10000}<\mathrm{BN}^{10000}\). Hence \(\Cz\ge\log_2\beta=1.645214\).
\leanline{\leanname{DNAV6.capacity_lower_w1}, \leanname{w1_rate}, \leanname{w1_exponents}, \leanname{tiered_lower}}
\end{theorem}

\begin{xresult}[Phase~6]\label{x:p6}
The same construction on 1757 six-letter windows, with 2081 defect patterns of length at most 42, gives \(\Cz\ge 1.678832\) in exact integers (\seq{data/w1/cert.txt}, re-checked by \cmd{w1_check.py check_cert}). The GC exponents are 1.667785 (\(\theta=16/25\)) and 1.638105 (\(\theta=97/50\)).
\end{xresult}
```
