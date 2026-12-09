
/-! ### Checks -/

def N4 : List Nucleotide := [A, C, G, U]
def V2 : List Nucleotide := [C, G]

theorem mem_N4 (x : Nucleotide) : x ∈ N4 := by cases x <;> decide
theorem mem_V2 {x : Nucleotide} (h : x = C ∨ x = G) : x ∈ V2 := by rcases h with rfl | rfl <;> decide

/-- The letter `c` belongs to the other family than `x`. -/
def fo (x c : Nucleotide) : Bool := decide (c ≠ x) && decide (c ≠ x.comp)

/-- Arcs together with the letter of their cluster. -/
def ports : List (Nucleotide × Nucleotide) :=
  [(A, C), (A, G), (C, A), (C, U), (G, A), (G, U), (U, C), (U, G)]

theorem mem_ports {x c : Nucleotide} (h : fo x c = true) : (x, c) ∈ ports := by
  revert h; cases x <;> cases c <;> decide

/-- An arc with a cluster and a folded block. -/
def pt (p : Nucleotide × Nucleotide) : List Sym :=
  [.lt p.1, .gap, .lt p.2, .gap, .lt p.2, .gap, .lt p.2, .gap, .blk, .lt p.1.comp]

/-- A cluster of letters `A`. -/
def a7 : List Sym := [.gap, .lt A, .gap, .lt A, .gap, .lt A, .gap]

/-- Automorphisms of Watson--Crick pairing, one for each letter of the unpaired sites. -/
def perm : Nucleotide → Nucleotide → Nucleotide
  | A, x => x
  | U, A => U
  | U, U => A
  | U, x => x
  | C, A => C
  | C, U => G
  | C, C => A
  | C, G => U
  | G, A => G
  | G, U => C
  | G, C => U
  | G, G => A

/-- A weight function seen through an automorphism. -/
def pw (wt : Nucleotide → Nucleotide → ℕ) (a : Nucleotide) (x y : Nucleotide) : ℕ :=
  wt (perm a x) (perm a y)

/-- The weight functions of the models with `θ = 0`. -/
def W0 : List (Nucleotide → Nucleotide → ℕ) := [wcWt, unitWt, weightedWt]

def chkStart (wt : Nucleotide → Nucleotide → ℕ) (need : Bool) (T : RT) (R : List RT) : Bool :=
  N4.all fun a => N4.all fun x => N4.all fun c => N4.all fun y =>
    decide (wt x y = 0) || !okW wt need T R [.gap, .lt a, .gap, .lt x, .gap, .lt c, .gap, .blk, .lt y] ||
      (decide (c = a) && decide (y = x.comp) && fo x a)

def chkDot (wt : Nucleotide → Nucleotide → ℕ) (need : Bool) (T : RT) (R : List RT) : Bool :=
  V2.all fun x => N4.all fun a => N4.all fun c => N4.all fun b =>
    decide (wt a b = 0) || !okW wt need T R [.lt x, .gap, .lt A, .gap, .lt a, .gap, .lt c, .gap, .blk,
        .lt b, .gap, .lt x.comp] ||
      (decide (a = x) && decide (b = x.comp) && decide (c = A))

def chkPort (wt : Nucleotide → Nucleotide → ℕ) (need : Bool) (T : RT) (R : List RT) : Bool :=
  N4.all fun a => N4.all fun b => N4.all fun c => N4.all fun d => N4.all fun e =>
    decide (wt a b = 0) || !okW wt need T R [.lt a, .gap, .lt c, .gap, .lt d, .gap, .lt e, .gap, .blk,
        .lt b] ||
      (decide (d = c) && decide (e = c) && decide (b = a.comp) && fo a c)

def chkDown0 (wt : Nucleotide → Nucleotide → ℕ) : Bool :=
  V2.all fun x => N4.all fun a => N4.all fun b =>
    decide (wt a b = 0) || !okW wt false Tdown0 Rdown0 [.lt x, .gap, .lt A, .gap, .lt a, .blk,
        .lt b, .gap, .lt x.comp] || (decide (a = x) && decide (b = x.comp))

def chkDown1 (wt : Nucleotide → Nucleotide → ℕ) : Bool :=
  V2.all fun x => N4.all fun a => N4.all fun b => ports.all fun h =>
    decide (wt a b = 0) || !okW wt true Tdown1 Rdown1 ([.lt x, .gap, .lt A, .gap, .lt a] ++ (pt h ++
        [.blk, .lt b, .gap, .lt x.comp])) || (decide (a = x) && decide (b = x.comp))

/-- Branching faces without fillers. -/
def chkBr0 (wt : Nucleotide → Nucleotide → ℕ) : Bool :=
  V2.all fun x => ports.all fun u =>
    !okW wt false Tup0 Rup0 (a7 ++ .lt x :: .blk :: (pt u ++ [.lt x.comp])) ||
    N4.all fun e => N4.all fun f => decide (wt e f = 0) || ports.all fun p => ports.all fun q =>
      !okW wt false Tebl0 Rebl0 (a7 ++ .lt x :: .lt e :: (pt p ++ (pt q ++ .lt f :: .blk ::
        (pt u ++ [.lt x.comp])))) ||
      (decide (u = (x, A)) && decide (f = e.comp) && (decide (e = A) || decide (e = U)) &&
        (decide (p = (C, A)) && decide (q = (G, A)) || decide (p = (G, A)) && decide (q = (C, A))))

/-- Branching faces with fillers. -/
def chkBr1 (wt : Nucleotide → Nucleotide → ℕ) : Bool :=
  V2.all fun x => ports.all fun h => !okW wt true Ta1 Ra1 (a7 ++ .lt x :: (pt h ++ [.blk, .lt x.comp])) ||
    ports.all fun k =>
      !okW wt true Tb1 Rb1 (a7 ++ .lt x :: (pt h ++ .blk :: (pt k ++ [.blk, .lt x.comp]))) ||
    ports.all fun u =>
      !okW wt true Tc1 Rc1 (a7 ++ .lt x :: (pt h ++ .blk :: (pt k ++ (pt u ++ [.lt x.comp])))) ||
    N4.all fun e => ports.all fun p1 =>
      !okW wt true Td1 Rd1 (a7 ++ .lt x :: (pt h ++ .lt e :: (pt p1 ++ .blk :: .lt e.comp ::
        (pt k ++ (pt u ++ [.lt x.comp]))))) ||
    ports.all fun p2 =>
      !okW wt true Td2 Rd2 (a7 ++ .lt x :: (pt h ++ .lt e :: (pt p1 ++ (pt p2 ++ .blk :: .lt e.comp ::
        (pt k ++ (pt u ++ [.lt x.comp])))))) ||
    ports.all fun p3 =>
      !okW wt true Td3 Rd3 (a7 ++ .lt x :: (pt h ++ .lt e :: (pt p1 ++ (pt p2 ++ (pt p3 ++ .blk ::
        .lt e.comp :: (pt k ++ (pt u ++ [.lt x.comp]))))))) ||
    ports.all fun p4 =>
      !okW wt true Td4 Rd4 (a7 ++ .lt x :: (pt h ++ .lt e :: (pt p1 ++ (pt p2 ++ (pt p3 ++ (pt p4 ++
        .blk :: .lt e.comp :: (pt k ++ (pt u ++ [.lt x.comp])))))))) ||
      (decide (h = (x.comp, A)) && decide (k = (x, A)) && decide (u = (x, A)) &&
        (decide (e = A) || decide (e = U)) && (decide (p2 = (C, A)) || decide (p2 = (G, A))) &&
        decide (p1 = p2) && decide (p3 = (p2.1.comp, A)) && decide (p4 = p3))

theorem start0 : (W0.all fun wt => chkStart wt false Tstart0 Rstart0) = true := by decide +kernel
theorem dot0 : (W0.all fun wt => N4.all fun a => chkDot (pw wt a) false Tdot0 Rdot0) = true := by
  decide +kernel
theorem port0 : (W0.all fun wt => N4.all fun a => chkPort (pw wt a) false Tport0 Rport0) = true := by
  decide +kernel
theorem down0 : (W0.all fun wt => N4.all fun a => chkDown0 (pw wt a)) = true := by decide +kernel
theorem start1 : chkStart wcWt true Tstart1 Rstart1 = true := by decide +kernel
theorem dot1 : chkDot wcWt true Tdot1 Rdot1 = true := by decide +kernel
theorem port1 : chkPort wcWt true Tport1 Rport1 = true := by decide +kernel
theorem down1 : chkDown1 wcWt = true := by decide +kernel
theorem br1 : chkBr1 wcWt = true := by decide +kernel
theorem br0_wc : chkBr0 wcWt = true := by decide +kernel

end RNAComplexity
