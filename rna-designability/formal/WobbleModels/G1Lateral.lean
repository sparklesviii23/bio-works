import WobbleModels.G1RowHeight
namespace SixPair.Lateral
open RNA BackboneGuard

/-- The two sites on a horizontal edge of a signed side. Depth counts axial
steps from its root. The Boolean distinguishes the two available GC ports. -/
structure Guard where
  l : Nat
  r : Nat
  depth : Nat
  gFirst : Bool
  deriving DecidableEq, Repr

def Guard.g (a : Guard) := if a.gFirst then a.l else a.r
def Guard.c (a : Guard) := if a.gFirst then a.r else a.l
def Guard.inside (a : Guard) (x : Nat) := a.l < x ∧ x < a.r

def Joined (R : SecondaryStructure n) (x y : Nat) :=
  ∃ i j : Fin n, i.val = x ∧ j.val = y ∧ PositionPartner R i j

theorem Joined.symm {R : SecondaryStructure n} (h : Joined R x y) : Joined R y x := by
  obtain ⟨i,j,rfl,rfl,p⟩ := h
  exact ⟨j,i,rfl,rfl,positionPartner_symm p⟩

theorem Joined.unique {R : SecondaryStructure n} (a : Joined R x y) (b : Joined R x z) : y = z := by
  obtain ⟨i,j,rfl,rfl,h⟩ := a
  obtain ⟨k,l,eq,rfl,p⟩ := b
  obtain rfl : k = i := Fin.ext eq
  exact congrArg Fin.val (positionPartner_unique h p)

theorem Joined.closed {R : SecondaryStructure n} (h : Joined R l r) (p : Joined R x y)
    (lo : l < x) (hi : x < r) : l < y ∧ y < r := by
  obtain ⟨i,j,rfl,rfl,h⟩ := h
  obtain ⟨u,v,rfl,rfl,p⟩ := p
  have ij : i ≤ j := by omega
  obtain ⟨a,ha,al,ar⟩ := positionPartner_has_ordered_arc h
  rw [min_eq_left ij] at al
  rw [max_eq_right ij] at ar
  have inner : StrictlyInside a u := by change a.left < u ∧ u < a.right; rw [al,ar]; exact ⟨lo,hi⟩
  have inside := positionPartner_strictlyInside_of_enclosing_arc ha inner p
  change a.left < v ∧ v < a.right at inside
  rw [al,ar] at inside
  exact inside

private theorem swap_left {R : SecondaryStructure n} {a b : Guard} (ao : a.l < a.r)
    (bo : b.l < b.r) (sep : a.r < b.l) (opp : a.gFirst ≠ b.gFirst)
    (ab : Joined R a.g b.c) (ba : Joined R b.g a.c) : False := by
  cases h : a.gFirst <;> cases j : b.gFirst <;>
    simp [Guard.g,Guard.c,h,j] at opp ab ba
  · have := ab.closed ba (by omega) (by omega)
    omega
  · have := ab.closed ba.symm (by omega) (by omega)
    omega

structure OrderOK (gs : List Guard) : Prop where
  valid : ∀ a ∈ gs, a.l < a.r
  disjoint : ∀ a ∈ gs, ∀ b ∈ gs, a ≠ b → a.r < b.l ∨ b.r < a.l
  port : ∀ a ∈ gs, ∀ b ∈ gs, a.depth = b.depth → a.gFirst = b.gFirst → a = b

/-- The only off-target same-height C candidates are dots inside a strictly
earlier guard. The two-port condition and disjointness handle both sibling
orders. The ambient structure can have sites on either side of the side. -/
theorem force_guards (gs : List Guard) (ok : OrderOK gs) (R : SecondaryStructure n)
    (sat : ∀ a ∈ gs, ∃ y, Joined R a.g y)
    (choices : ∀ a ∈ gs, ∀ y, Joined R a.g y →
      (∃ b ∈ gs, b.depth = a.depth ∧ y = b.c) ∨
      ∃ b ∈ gs, b.depth < a.depth ∧ b.inside y) :
    ∀ a ∈ gs, Joined R a.g a.c := by
  suffices H : ∀ d, ∀ a ∈ gs, a.depth = d → Joined R a.g a.c from fun a ha => H _ a ha rfl
  intro d
  induction d using Nat.strong_induction_on with
  | h d ih =>
    have candidates (a : Guard) (ha : a ∈ gs) (ad : a.depth = d) {y}
        (p : Joined R a.g y) : ∃ b ∈ gs, b.depth = d ∧ y = b.c := by
      rcases choices a ha y p with ⟨b,hb,bd,eq⟩ | ⟨b,hb,bd,inside⟩
      · exact ⟨b,hb,bd.trans ad,eq⟩
      · have lock := ih b.depth (by omega) b hb rfl
        have lr : Joined R b.l b.r := by
          cases dir : b.gFirst <;> simp [Guard.g,Guard.c,dir] at lock
          · exact lock.symm
          · exact lock
        have trapped := lr.closed p.symm inside.1 inside.2
        have ne : a ≠ b := by rintro rfl; omega
        have sep := ok.disjoint _ ha _ hb ne
        have ao := ok.valid _ ha
        unfold Guard.g at trapped
        split at trapped <;> omega
    intro a ha ad
    obtain ⟨y,py⟩ := sat a ha
    obtain ⟨b,hb,bd,rfl⟩ := candidates a ha ad py
    by_cases eq : a = b
    · exact eq ▸ py
    have opp : a.gFirst ≠ b.gFirst := fun h => eq (ok.port _ ha _ hb (ad.trans bd.symm) h)
    obtain ⟨z,pz⟩ := sat b hb
    obtain ⟨c,hc,cd,rfl⟩ := candidates b hb bd pz
    have neq : b ≠ c := by
      rintro rfl
      have same := py.symm.unique pz.symm
      have sep := ok.disjoint _ ha _ hb eq
      have ao := ok.valid _ ha
      have bo := ok.valid _ hb
      unfold Guard.g at same
      split at same <;> split at same <;> omega
    have third : c.gFirst ≠ b.gFirst := fun h => neq ((ok.port _ hc _ hb (cd.trans bd.symm) h).symm)
    have ca : c = a := ok.port _ hc _ ha (cd.trans ad.symm) (by
      revert third opp; generalize c.gFirst = x; generalize a.gFirst = y; generalize b.gFirst = z
      cases x <;> cases y <;> cases z <;> decide)
    subst c
    rcases ok.disjoint _ ha _ hb eq with ab | ba
    · exact (swap_left (ok.valid _ ha) (ok.valid _ hb) ab opp py pz).elim
    · exact (swap_left (ok.valid _ hb) (ok.valid _ ha) ba (Ne.symm opp) pz py).elim

#print axioms force_guards
end SixPair.Lateral
