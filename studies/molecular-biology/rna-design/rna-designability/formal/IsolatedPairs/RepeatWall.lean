import IsolatedPairs.WallAntichain
open RNA GapCover ChainBarrier WallAntichain
namespace RepeatWall
-- L G(F^r(H)) L, with H of width 4, G's flanking context of widths
-- 9 and 5 (including both L's), and F's flanks of widths 5 and 3.
def width (r : Nat) := 18 + 8*r
def center (r : Nat) := 9 + 5*r

def omitCenter (r : Nat) : Chart (width r) :=
  ⟨14+8*r, OrderEmbedding.ofStrictMono
    (fun i : Fin (14+8*r) => (⟨if i.val < center r then i.val else i.val+4, by
      unfold width; split <;> omega⟩ : Fin (width r)))
    (by intro i j h; change i.val < j.val at h; change (if i.val < center r then i.val else i.val+4) < (if j.val < center r then j.val else j.val+4)
        split <;> split <;> omega)⟩

def omitExterior (r : Nat) : Chart (width r) :=
  ⟨4+8*r, OrderEmbedding.ofStrictMono
    (fun i : Fin (4+8*r) => (⟨9+i.val, by unfold width; omega⟩ : Fin (width r)))
    (by intro i j h; exact Nat.add_lt_add_left h _)⟩

def shell (z : Fin r) : Arc (width r) :=
  ⟨⟨9+5*z.val, by unfold width; omega⟩,
   ⟨12+8*r-3*z.val, by unfold width; omega⟩, by change 9+5*z.val < 12+8*r-3*z.val; omega⟩

theorem central_range (x : Fin (width r)) (miss : Misses (omitCenter r) x) :
    center r ≤ x.val ∧ x.val < center r + 4 := by
  have bound := x.isLt
  unfold width at bound
  constructor
  · by_contra! h
    let i : Fin (14+8*r) := ⟨x.val, by unfold center at h; omega⟩
    exact miss i (Fin.ext (ite_eq_left h))
  · by_contra! h
    let i : Fin (14+8*r) := ⟨x.val-4,by omega⟩
    apply miss i
    apply Fin.ext
    change (if x.val-4 < center r then x.val-4 else x.val-4+4) = x.val
    split <;> omega

theorem exterior_range (y : Fin (width r)) (miss : Misses (omitExterior r) y) :
    y.val < 9 ∨ 13+8*r ≤ y.val := by
  by_contra! h
  exact miss ⟨y.val-9,by change y.val-9 < 4+8*r; omega⟩ (Fin.ext (by change 9+(y.val-9) = y.val; omega))

def wall (T : SecondaryStructure (width r)) (bad : ¬ Designable T)
    (left : Designable (T.pullbackOrderEmbedding (omitCenter r).emb))
    (right : Designable (T.pullbackOrderEmbedding (omitExterior r).emb))
    (arcs : ∀ z : Fin r, shell z ∈ T.arcs) : Wall r where
  n := width r
  target := T
  bad := bad
  A := omitCenter r
  B := omitExterior r
  goodA := left
  goodB := right
  chord := shell
  distinct := by
    intro i j eq
    have vals := congrArg Fin.val eq
    change 9+5*i.val = 9+5*j.val at vals
    exact Fin.ext (by omega)
  member := arcs
  separates := by
    intro x y hx hy z
    obtain ⟨lo,hi⟩ := central_range x hx
    have out := exterior_range y hy
    unfold center at lo hi
    change 9+5*z.val < x.val ∧ x.val < 12+8*r-3*z.val ∧
      (y.val < 9+5*z.val ∨ 12+8*r-3*z.val < y.val)
    omega

#print axioms wall
end RepeatWall
