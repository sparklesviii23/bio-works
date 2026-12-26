import IsolatedPairs.ChainAntichain
open RNA GapCover

namespace ChainCoordinates

def tip (r : Nat) := 9 + 5*r
def lastShell (r : Nat) := 13 + 8*r
def length (r : Nat) := 18 + 8*r

/-- Prefix chart omits just the four positions of the heavy tip. -/
def prefixChart (r : Nat) : Chart (length r) where
  size := 14 + 8*r
  emb := OrderEmbedding.ofStrictMono
    (fun i => ⟨if i.val < tip r then i.val else i.val + 4, by
      have := i.isLt
      unfold tip length
      split <;> omega⟩)
    (by intro i j lt
        change i.val < j.val at lt
        change (if i.val < tip r then i.val else i.val + 4) <
          (if j.val < tip r then j.val else j.val + 4)
        split <;> split <;> omega)

/-- Suffix chart retains all repeat shells and the heavy tip. -/
def suffixChart (r : Nat) : Chart (length r) where
  size := 4 + 8*r
  emb := OrderEmbedding.ofStrictMono
    (fun i => ⟨i.val + 9, by have := i.isLt; unfold length; omega⟩)
    (by intro i j lt; change i.val + 9 < j.val + 9; exact Nat.add_lt_add_right lt 9)

theorem prefix_miss (r : Nat) (x : Fin (length r))
    (miss : ChainBarrier.Misses (prefixChart r) x) :
    tip r ≤ x.val ∧ x.val < tip r + 4 := by
  constructor
  · by_contra! h
    let i : Fin (14 + 8*r) := ⟨x.val, by unfold tip at h; omega⟩
    exact miss i (Fin.ext (if_pos h))
  · by_contra! h
    have := x.isLt
    let i : Fin (14 + 8*r) := ⟨x.val - 4, by unfold length at *; omega⟩
    have right : ¬ i.val < tip r := by change ¬ x.val - 4 < tip r; omega
    apply miss i
    apply Fin.ext
    change (if i.val < tip r then i.val else i.val + 4) = x.val
    rw [if_neg right]
    change x.val - 4 + 4 = x.val
    omega

theorem suffix_miss (r : Nat) (y : Fin (length r))
    (miss : ChainBarrier.Misses (suffixChart r) y) :
    y.val < 9 ∨ lastShell r ≤ y.val := by
  by_contra! h
  let i : Fin (4+8*r) := ⟨y.val - 9, by unfold lastShell at h; omega⟩
  apply miss i
  apply Fin.ext
  change y.val - 9 + 9 = y.val
  omega

/-- The two enclosing arcs of each repeat shell, ordered outer then inner. -/
def wall (r : Nat) (z : Fin (2*r)) : Arc (length r) :=
  have bound : z.val < 2*r := z.isLt
  ⟨⟨9 + 5*(z.val/2) + z.val%2, by unfold length; omega⟩,
   ⟨12 + 8*r - 3*(z.val/2) - 2*(z.val%2), by unfold length; omega⟩,
   by change 9 + 5*(z.val/2) + z.val%2 < 12 + 8*r - 3*(z.val/2) - 2*(z.val%2)
      omega⟩

theorem distinct (r : Nat) : Function.Injective fun z => (wall r z).left := by
  intro i j eq
  have h := congrArg Fin.val eq
  change 9 + 5*(i.val/2) + i.val%2 = 9 + 5*(j.val/2) + j.val%2 at h
  apply Fin.ext
  omega

theorem separating (r : Nat) (x y : Fin (length r))
    (xm : ChainBarrier.Misses (prefixChart r) x)
    (ym : ChainBarrier.Misses (suffixChart r) y) (z : Fin (2*r)) :
    (wall r z).left < x ∧ x < (wall r z).right ∧
      (y < (wall r z).left ∨ (wall r z).right < y) := by
  have ⟨xl,xr⟩ := prefix_miss r x xm
  have yr := suffix_miss r y ym
  have zi := z.isLt
  unfold tip at xl xr
  unfold lastShell at yr
  change 9 + 5*(z.val/2) + z.val%2 < x.val ∧
    x.val < 12 + 8*r - 3*(z.val/2) - 2*(z.val%2) ∧
      (y.val < 9 + 5*(z.val/2) + z.val%2 ∨
        12 + 8*r - 3*(z.val/2) - 2*(z.val%2) < y.val)
  omega

/-- The arithmetic of the literal path discharges the size-dependent part of
the two-chart argument. The remaining premises concern only the geometry,
the three window types and the designs of the two indicated pullbacks. -/
theorem host {r b : Nat} (T : SecondaryStructure (length r)) (head : Nat → Fin (length r))
    (start : ChainPeriod.Window T ChainPrefix.target 9 14 (head 0) (head 1))
    (steps : ∀ i < r-2, ChainPeriod.Window T ChainMiddle.target 0 10 (head i) (head (i + 2)))
    (stop : ChainPeriod.Window T ChainSuffix.target 0 5 (head (r-2)) (head (r-2+1)))
    (wall_mem : ∀ z, wall r z ∈ T.arcs) (wide : b < 2*r) :
    ¬ Designable T ∧
      ∀ {m}, m ≤ b → ∀ {S : SecondaryStructure m}, ChainAntichain.RecutOccurs S T →
        ChainAntichain.RecutOccurs S (T.pullbackOrderEmbedding (prefixChart r).emb) ∨
          ChainAntichain.RecutOccurs S (T.pullbackOrderEmbedding (suffixChart r).emb) := by
  refine ⟨ChainPeriod.conflict T head (r-2) start steps stop, ?_⟩
  intro m hm S inside
  exact ChainAntichain.short_factors (prefixChart r) (suffixChart r) (wall r) (distinct r)
    wall_mem (separating r) wide hm inside

#print axioms host
#print axioms separating
end ChainCoordinates
