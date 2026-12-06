import RNA.Motifs
import RNA.Helix
import Mathlib.Tactic
open RNA
namespace FaceTiles
variable {n : Nat} {T : SecondaryStructure n}
abbrev Face (T : SecondaryStructure n) := PairedOrRootNode T
def lo : Face T → Nat | none => 0 | some q => q.val.left.val+1
def hi : Face T → Nat | none => n | some q => q.val.right.val

def Inside (l h : Nat) (q : PairedNode T) : Prop :=
  l ≤ q.val.left.val ∧ q.val.right.val < h

private theorem bounds (p : Face T) {q : PairedNode T} (child : parent T (.inl q) = p) :
    Inside (lo p) (hi p) q := by
  cases p with
  | none => exact ⟨Nat.zero_le _, q.val.right.isLt⟩
  | some p => exact parent_pair_contains T child

-- A tile inside a face cannot strictly contain a direct child of that face.
private theorem maximal (p : Face T) {q z : PairedNode T} (child : parent T (.inl q) = p)
    (inFace : Inside (lo p) (hi p) z)
    (outer : z.val.left < q.val.left ∧ q.val.right < z.val.right) : False := by
  cases p with
  | none => exact (parent_eq_root_iff T _).mp child z outer
  | some p =>
    have le := enclosing_left_le_parent T child z outer
    have low := inFace.1
    change p.val.left.val+1 ≤ z.val.left.val at low
    omega

private theorem child_of_hit {p : Face T} {q z : PairedNode T}
    (child : parent T (.inl q) = p) (inz : Inside (lo p) (hi p) z)
    (hit : (z.val.left ≤ q.val.left ∧ q.val.left ≤ z.val.right) ∨
      (z.val.left ≤ q.val.right ∧ q.val.right ≤ z.val.right)) : q = z := by
  have ord := q.val.ordered
  rcases pairedNode_laminar T q z with eq|a|a|a|a
  · exact eq
  · exfalso; omega
  · exfalso; omega
  · exfalso; omega
  · exact False.elim (maximal p child inz a)

private theorem child_card {p : Face T} (tiles : Finset (PairedNode T))
    (sub : ∀ q : PairedNode T, parent T (.inl q) = p → q ∈ tiles) :
    pairedChildCount T p ≤ tiles.card :=
  Finset.card_le_card fun q h => sub q (Finset.mem_filter.mp h).2

private theorem no_dot {p : Face T}
    (cover : ∀ x : Fin n, lo p ≤ x.val → x.val < hi p →
      ∃ z : PairedNode T, Inside (lo p) (hi p) z ∧ z.val.left ≤ x ∧ x ≤ z.val.right) :
    ¬ HasUnpairedChild T p := by
  rintro ⟨u,hu⟩
  have child : parent T (.inr u) = p := (Finset.mem_filter.mp hu).2
  have range : lo p ≤ u.val.val ∧ u.val.val < hi p := by
    cases p with
    | none => exact ⟨Nat.zero_le _, u.val.isLt⟩
    | some p => exact parent_pair_contains T child
  obtain ⟨z,inz,low,high⟩ := cover _ range.1 range.2
  have notL : u.val ≠ z.val.left := fun eq => u.property ⟨_,z.property,.inl eq⟩
  have notR : u.val ≠ z.val.right := fun eq => u.property ⟨_,z.property,.inr eq⟩
  have strict : z.val.left < u.val ∧ u.val < z.val.right := by omega
  cases p with
  | none => exact (parent_eq_root_iff T _).mp child z strict
  | some p =>
    have le := enclosing_left_le_parent T child z strict
    have low' := inz.1
    change p.val.left.val+1 ≤ z.val.left.val at low'
    omega

def At (T : SecondaryStructure n) (x y : Nat) : Prop :=
  ∃ q : PairedNode T, q.val.left.val = x ∧ q.val.right.val = y

-- A face either has at most one paired child, or all its sites are tiled
-- by at most two arcs (three arcs at the exterior face).
inductive Plan (T : SecondaryStructure n) (l h : Nat) (root : Bool) : Prop
  | short (small : h ≤ l+2)
  | unary (x y : Nat) (arc : At T x y) (inside : l ≤ x ∧ y < h)
      (narrow : (x-l)+(h-1-y) ≤ 1)
  | binary (s : Nat) (a : At T l s) (b : At T (s+1) (h-1))
  | ternary (s t : Nat) (isRoot : root = true)
      (a : At T l s) (b : At T (s+1) t) (c : At T (t+1) (h-1))

private theorem plan_sound (p : Face T) (plan : Plan T (lo p) (hi p) p.isNone) :
    pairedChildCount T p ≤ 1 ∨
    (pairedChildCount T p ≤ (if p.isNone then 3 else 2) ∧ ¬ HasUnpairedChild T p) := by
  classical
  cases plan with
  | short small =>
    left
    apply Finset.card_le_one.mpr
    intro a ha b hb
    have ra := bounds p (Finset.mem_filter.mp ha).2
    have rb := bounds p (Finset.mem_filter.mp hb).2
    have ao := a.val.ordered
    have bo := b.val.ordered
    apply PairedNode.left_injective T
    apply Fin.ext
    change a.val.left.val = b.val.left.val
    unfold Inside at ra rb
    omega
  | unary x y arc inside narrow =>
    obtain ⟨z,rfl,rfl⟩ := arc
    left
    have Z := child_card (p := p) {z} (by
      intro q child
      have ra := bounds p child
      have qo := q.val.ordered
      apply Finset.mem_singleton.mpr
      apply child_of_hit child inside
      unfold Inside at ra
      omega)
    simpa using Z
  | binary s a b =>
    obtain ⟨z,hz,sz⟩ := a
    obtain ⟨w,sw,hw⟩ := b
    have zo := z.val.ordered
    have wo := w.val.ordered
    have hpos : 0 < hi p := by omega
    have iz : Inside (lo p) (hi p) z := by constructor <;> omega
    have iw : Inside (lo p) (hi p) w := by constructor <;> omega
    right
    constructor
    · have C := child_card (p := p) {z,w} (by
        intro q child
        have L := (bounds p child).1
        have H := (bounds p child).2
        have qo := q.val.ordered
        by_cases hit : q.val.left ≤ z.val.right
        · exact Finset.mem_insert.mpr (.inl (child_of_hit child iz (Or.inl ⟨by omega,hit⟩)))
        · exact Finset.mem_insert.mpr (.inr (Finset.mem_singleton.mpr (child_of_hit child iw (Or.inl ⟨by omega,by omega⟩)))))
      have size : ({z,w} : Finset _).card ≤ 2 := (Finset.card_insert_le ..).trans (by simp)
      split <;> omega
    · apply no_dot
      intro x xl xh
      by_cases hit : x ≤ z.val.right
      · exact ⟨z,iz,by omega,hit⟩
      · exact ⟨w,iw,by omega,by omega⟩
  | ternary s t root a b c =>
    obtain ⟨z,hz,sz⟩ := a
    obtain ⟨w,sw,tw⟩ := b
    obtain ⟨u,tu,hu⟩ := c
    have zo := z.val.ordered
    have wo := w.val.ordered
    have uo := u.val.ordered
    have iz : Inside (lo p) (hi p) z := by constructor <;> omega
    have iw : Inside (lo p) (hi p) w := by constructor <;> omega
    have iu : Inside (lo p) (hi p) u := by constructor <;> omega
    right
    constructor
    · rw [root]; simp only [↓reduceIte]
      have C := child_card (p := p) {z,w,u} (by
        intro q child
        have L := (bounds p child).1
        have H := (bounds p child).2
        have qo := q.val.ordered
        by_cases hit : q.val.left ≤ z.val.right
        · exact Finset.mem_insert.mpr (.inl (child_of_hit child iz (Or.inl ⟨by omega,hit⟩)))
        by_cases hit2 : q.val.left ≤ w.val.right
        · exact Finset.mem_insert.mpr (.inr (Finset.mem_insert.mpr (.inl (child_of_hit child iw (Or.inl ⟨by omega,hit2⟩)))))
        exact Finset.mem_insert.mpr (.inr (Finset.mem_insert.mpr (.inr (Finset.mem_singleton.mpr
          (child_of_hit child iu (Or.inl ⟨by omega,by omega⟩)))))))
      have size : ({w,u} : Finset _).card ≤ 2 := (Finset.card_insert_le ..).trans (by simp)
      have bound := Finset.card_insert_le (a := z) (s := ({w,u} : Finset _))
      omega
    · apply no_dot
      intro x xl xh
      by_cases hit : x ≤ z.val.right
      · exact ⟨z,iz,by omega,hit⟩
      by_cases hit2 : x ≤ w.val.right
      · exact ⟨w,iw,by omega,hit2⟩
      exact ⟨u,iu,by omega,by omega⟩

theorem motifFree (plans : ∀ p : Face T, Plan T (lo p) (hi p) p.isNone) : MotifFree T := by
  have good := fun p => plan_sound p (plans p)
  constructor
  · rintro ⟨p,h⟩
    specialize good p
    cases p <;> simp [pairedDegree] at h good <;> omega
  · rintro ⟨p,dot,h⟩
    specialize good p
    rcases good with small | ⟨_,nd⟩
    · cases p <;> simp [pairedDegree] at h <;> omega
    · exact nd dot

end FaceTiles
