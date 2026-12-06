import RNA.Motifs
import Mathlib.Tactic
open RNA
namespace FaceBounds
variable {n : Nat} {T : SecondaryStructure n}

/-- An arc whose first site is at or after the first site of a fixed
arc lies in it or starts strictly after it, by laminarity. -/
theorem capture_left (q c : PairedNode T) (h : c.val.left ≤ q.val.left) :
    (q = c ∨ PairedNode.StrictlyContains T c (.inl q)) ∨ c.val.right < q.val.left := by
  rcases pairedNode_laminar T q c with eq | before | after | enclosing | inside
  · exact .inl (.inl eq)
  · have := q.val.ordered; omega
  · exact .inr after
  · omega
  · exact .inl (.inr inside)

theorem capture_right (q c : PairedNode T) (h : q.val.right ≤ c.val.right) :
    (q = c ∨ PairedNode.StrictlyContains T c (.inl q)) ∨ q.val.right < c.val.left := by
  rcases pairedNode_laminar T q c with eq | before | after | enclosing | inside
  · exact .inl (.inl eq)
  · exact .inr before
  · have := q.val.ordered; omega
  · omega
  · exact .inl (.inr inside)

theorem parent_of_child {p : PairedOrRootNode T} {q : PairedNode T}
    (mem : q ∈ pairedChildren T p) : IsParent T p (.inl q) :=
  (parent_eq_iff_isParent T _ _).mp (Finset.mem_filter.mp mem).2

theorem child_not_inside {p : PairedOrRootNode T} {q c : PairedNode T}
    (proper : match p with
      | none => True
      | some a => PairedNode.StrictlyContains T a (.inl c))
    (h : IsParent T p (.inl q)) (inc : PairedNode.StrictlyContains T c (.inl q)) : False := by
  cases p with
  | none => exact h c inc
  | some p =>
    rcases h.2 c inc with same | encl
    · subst c
      simp [PairedNode.StrictlyContains] at proper
    · change p.val.left < c.val.left ∧ c.val.right < p.val.right at proper
      change c.val.left < p.val.left ∧ p.val.right < c.val.right at encl
      omega

theorem dot_not_covered {p : PairedOrRootNode T} {i : UnpairedPosition T} {c : PairedNode T}
    (proper : match p with
      | none => True
      | some a => PairedNode.StrictlyContains T a (.inl c))
    (h : IsParent T p (.inr i)) (lower : c.val.left ≤ i.val) (upper : i.val ≤ c.val.right) :
    False := by
  have nl : i.val ≠ c.val.left := fun e => i.property ⟨c.val,c.property,.inl e⟩
  have nr : i.val ≠ c.val.right := fun e => i.property ⟨c.val,c.property,.inr e⟩
  have inc : PairedNode.StrictlyContains T c (.inr i) := ⟨lt_of_le_of_ne lower (Ne.symm nl),lt_of_le_of_ne upper nr⟩
  cases p with
  | none => exact h c inc
  | some p =>
    rcases h.2 c inc with same | encl
    · subst c
      simp [PairedNode.StrictlyContains] at proper
    · change p.val.left < c.val.left ∧ c.val.right < p.val.right at proper
      change c.val.left < p.val.left ∧ p.val.right < c.val.right at encl
      omega

theorem narrow (p : PairedNode T) (width : p.val.right.val ≤ p.val.left.val+3) :
    pairedChildCount T (some p) ≤ 1 := by
  unfold pairedChildCount
  apply Finset.card_le_one.mpr
  intro q hq t ht
  have iq := (parent_of_child hq).1
  have it := (parent_of_child ht).1
  change p.val.left < q.val.left ∧ q.val.right < p.val.right at iq
  change p.val.left < t.val.left ∧ t.val.right < p.val.right at it
  have := q.val.ordered
  have := t.val.ordered
  apply Subtype.ext
  apply Arc.ext <;> apply Fin.ext <;> omega

theorem single (p c : PairedNode T)
    (lo : p.val.left.val+1 ≤ c.val.left.val)
    (hi : c.val.right.val+1 ≤ p.val.right.val)
    (slack : (c.val.left.val = p.val.left.val+1 ∧ p.val.right.val ≤ c.val.right.val+2) ∨
       (p.val.right.val = c.val.right.val+1 ∧ c.val.left.val ≤ p.val.left.val+2)) :
    pairedChildCount T (some p) ≤ 1 := by
  have proper : PairedNode.StrictlyContains T p (.inl c) := by
    change p.val.left < c.val.left ∧ c.val.right < p.val.right
    omega
  have match_child (q : PairedNode T) (mem : q ∈ pairedChildren T (some p)) : q = c := by
    have pq := parent_of_child mem
    have inside := pq.1
    change p.val.left < q.val.left ∧ q.val.right < p.val.right at inside
    have ord := q.val.ordered
    rcases slack with h | h
    · rcases capture_left q c (by omega) with (eq | inc) | after
      · exact eq
      · exact (child_not_inside proper pq inc).elim
      · omega
    · rcases capture_right q c (by omega) with (eq | inc) | before
      · exact eq
      · exact (child_not_inside proper pq inc).elim
      · omega
  unfold pairedChildCount
  exact Finset.card_le_one.mpr (fun q hq t ht => (match_child q hq).trans (match_child t ht).symm)

theorem double (p c d : PairedNode T)
    (lo : c.val.left.val = p.val.left.val+1)
    (adj : c.val.right.val+1 = d.val.left.val)
    (hi : d.val.right.val+1 = p.val.right.val) :
    pairedChildCount T (some p) ≤ 2 ∧ ¬ HasUnpairedChild T (some p) := by
  have oc := c.val.ordered
  have od := d.val.ordered
  have ic : PairedNode.StrictlyContains T p (.inl c) := by
    change p.val.left < c.val.left ∧ c.val.right < p.val.right
    omega
  have id' : PairedNode.StrictlyContains T p (.inl d) := by
    change p.val.left < d.val.left ∧ d.val.right < p.val.right
    omega
  constructor
  · classical
    have sub : pairedChildren T (some p) ⊆ {c,d} := by
      intro q hq
      have pq := parent_of_child hq
      have inside := pq.1
      change p.val.left < q.val.left ∧ q.val.right < p.val.right at inside
      have oq := q.val.ordered
      rcases capture_left q c (by omega) with (eq | inc) | after
      · simp [eq]
      · exact (child_not_inside ic pq inc).elim
      · rcases capture_left q d (by omega) with (eq | inc) | after'
        · simp [eq]
        · exact (child_not_inside id' pq inc).elim
        · omega
    unfold pairedChildCount
    exact (Finset.card_le_card sub).trans (by simpa using Finset.card_insert_le c ({d} : Finset _))
  · rintro ⟨i,hi'⟩
    have pi := (parent_eq_iff_isParent T (.inr i) _).mp (Finset.mem_filter.mp hi').2
    have inside := pi.1
    change p.val.left < i.val ∧ i.val < p.val.right at inside
    by_cases h : i.val ≤ c.val.right
    · exact dot_not_covered ic pi (by omega) h
    · exact dot_not_covered id' pi (by omega) (by omega)

theorem root_single (c : PairedNode T)
    (lo : c.val.left.val = 0) (hi : c.val.right.val+1 = n) :
    pairedChildCount T none ≤ 1 := by
  have match_child (q : PairedNode T) (mem : q ∈ pairedChildren T none) : q = c := by
    have pq := parent_of_child mem
    have bound := q.val.left.isLt
    rcases capture_left q c (by omega) with (eq | inc) | after
    · exact eq
    · exact pq c inc |>.elim
    · omega
  unfold pairedChildCount
  exact Finset.card_le_one.mpr (fun q hq t ht => (match_child q hq).trans (match_child t ht).symm)

theorem root_triple (a b c : PairedNode T)
    (lo : a.val.left.val = 0)
    (ab : a.val.right.val+1 = b.val.left.val)
    (bc : b.val.right.val+1 = c.val.left.val)
    (hi : c.val.right.val+1 = n) :
    pairedChildCount T none ≤ 3 ∧ ¬ HasUnpairedChild T none := by
  have ob := b.val.ordered
  constructor
  · classical
    have sub : pairedChildren T none ⊆ {a,b,c} := by
      intro q hq
      have pq := parent_of_child hq
      have bound := q.val.left.isLt
      rcases capture_left q a (by omega) with (eq | inc) | after
      · simp [eq]
      · exact (pq a inc).elim
      · rcases capture_left q b (by omega) with (eq | inc) | after'
        · simp [eq]
        · exact (pq b inc).elim
        · rcases capture_left q c (by omega) with (eq | inc) | after''
          · simp [eq]
          · exact (pq c inc).elim
          · omega
    unfold pairedChildCount
    refine (Finset.card_le_card sub).trans ((Finset.card_insert_le _ _).trans ?_)
    exact Nat.add_le_add_right (by simpa using Finset.card_insert_le b ({c} : Finset _)) 1
  · rintro ⟨i,hi'⟩
    have pi := (parent_eq_iff_isParent T (.inr i) _).mp (Finset.mem_filter.mp hi').2
    have bound := i.val.isLt
    by_cases ha : i.val ≤ a.val.right
    · exact dot_not_covered trivial pi (by omega) ha
    · by_cases hb : i.val ≤ b.val.right
      · exact dot_not_covered trivial pi (by omega) hb
      · exact dot_not_covered (c := c) trivial pi (by omega) (by omega)

theorem motif_free (hroot : pairedChildCount T none ≤ 2 ∨
    pairedChildCount T none ≤ 3 ∧ ¬ HasUnpairedChild T none)
    (hp : ∀ p : PairedNode T, pairedChildCount T (some p) ≤ 1 ∨
      pairedChildCount T (some p) ≤ 2 ∧ ¬ HasUnpairedChild T (some p)) :
    MotifFree T := by
  constructor
  · rintro ⟨p,h⟩
    cases p with
    | none => simp only [pairedDegree] at h; omega
    | some p => obtain hp := hp p; simp only [pairedDegree] at h; omega
  · rintro ⟨p,hu,h⟩
    cases p with
    | none =>
      simp only [pairedDegree] at h
      rcases hroot with bound | ⟨_,dot⟩
      · omega
      · exact dot hu
    | some p =>
      simp only [pairedDegree] at h
      rcases hp p with h' | ⟨_,dot⟩
      · omega
      · exact dot hu

#print axioms motif_free
end FaceBounds
