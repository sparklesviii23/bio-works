import IsolatedPairs.RepeatWall
open RNA
namespace RepeatWall
-- The six fixed arcs are the exterior light leaves, the two G enclosures,
-- G's light leaf and H. Each F contributes two enclosures and a light leaf.
def location (r a b : Nat) : Prop :=
  (a = 0 ∧ b = 2) ∨ (a = 3 ∧ b = 14+8*r) ∨
  (a = 5 ∧ b = 13+8*r) ∨ (a = 6 ∧ b = 8) ∨
  (a = 15+8*r ∧ b = 17+8*r) ∨ (a = 9+5*r ∧ b = 12+5*r) ∨
  ∃ i < r, (a = 9+5*i ∧ b+3*i = 12+8*r) ∨
    (a = 10+5*i ∧ b+3*i = 10+8*r) ∨ (a = 11+5*i ∧ b = 13+5*i)

private theorem arranged {r a b c d : Nat} (first : location r a b)
    (second : location r c d) :
    (a = c ∧ b = d) ∨ b < c ∨ d < a ∨ (a < c ∧ d < b) ∨ (c < a ∧ b < d) := by
  rcases first with h|h|h|h|h|h|⟨i,hi,h|h|h⟩ <;>
    rcases second with k|k|k|k|k|k|⟨j,hj,k|k|k⟩ <;> omega

noncomputable def target (r : Nat) : SecondaryStructure (width r) := by
  classical
  let arcs := Finset.univ.filter fun a : Arc (width r) => location r a.left.val a.right.val
  refine ⟨arcs, ?_, ?_⟩
  · intro a ha b hb common
    have pos := arranged (Finset.mem_filter.mp ha).2 (Finset.mem_filter.mp hb).2
    have ao := a.ordered
    have bo := b.ordered
    rcases common with ⟨p,hp,hq⟩
    change p = a.left ∨ p = a.right at hp
    change p = b.left ∨ p = b.right at hq
    have eq : a.left.val = b.left.val ∧ a.right.val = b.right.val := by
      rcases hp with h|h <;> rcases hq with k|k <;> omega
    exact Arc.ext (Fin.ext eq.1) (Fin.ext eq.2)
  · intro a ha b hb cross
    have pos := arranged (Finset.mem_filter.mp ha).2 (Finset.mem_filter.mp hb).2
    rcases cross with ⟨_,_,_⟩|⟨_,_,_⟩ <;> omega

theorem mem_target (a : Arc (width r)) :
    a ∈ (target r).arcs ↔ location r a.left.val a.right.val := by
  classical
  simp [target]

theorem shell_mem (z : Fin r) : shell z ∈ (target r).arcs := by
  apply (mem_target _).2
  unfold location
  right; right; right; right; right; right
  refine ⟨z.val,z.isLt,Or.inl ⟨rfl,?_⟩⟩
  change 12+8*r-3*z.val+3*z.val = 12+8*r
  omega

/-- Cofinal even repeat counts suffice. Only the three designability obligations
remain; the target and both deletion charts have fixed coordinates. -/
theorem family_suffices (controls : ∀ k : Nat, let r := 2*k+2
    ¬ Designable (target r) ∧
    Designable ((target r).pullbackOrderEmbedding (omitCenter r).emb) ∧
    Designable ((target r).pullbackOrderEmbedding (omitExterior r).emb)) :
    ∃ seq : Nat → WallAntichain.Core, StrictMono (fun i => (seq i).n) ∧
      ∀ i j, i ≠ j → ¬ GapBasis.Occurs (seq i).target (seq j).target := by
  apply WallAntichain.antichain
  intro k
  obtain ⟨neg,posA,posB⟩ := controls k
  let w := wall (target (2*k+2)) neg posA posB shell_mem
  let inc (i : Fin k) : Fin (2*k+2) := ⟨i.val,by omega⟩
  refine ⟨{ n := w.n, target := w.target, bad := w.bad, A := w.A, B := w.B,
            goodA := w.goodA, goodB := w.goodB, chord := fun i => w.chord (inc i),
            distinct := ?_, member := fun i => w.member (inc i),
            separates := fun x y hx hy i => w.separates x y hx hy (inc i) }⟩
  intro i j eq
  exact Fin.ext (congrArg (fun z : Fin (2*k+2) => z.val) (w.distinct eq))

#print axioms family_suffices
#print axioms shell_mem
end RepeatWall
