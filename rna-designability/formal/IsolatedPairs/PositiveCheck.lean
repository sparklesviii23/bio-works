import RNA.Structure
open RNA
namespace IsolatedPositive

variable {n : Nat}

def apart (first second : Arc n) : Bool :=
  decide (first.left ≠ second.left ∧ first.left ≠ second.right ∧
    first.right ≠ second.left ∧ first.right ≠ second.right ∧ ¬ first.Crosses second)

theorem apart_of_members {source : SecondaryStructure n} {first second : Arc n}
    (firstIn : first ∈ source.arcs) (secondIn : second ∈ source.arcs) (diff : first ≠ second) :
    apart first second = true := by
  have noShare := fun share => diff (source.isPartialMatching firstIn secondIn share)
  unfold apart
  apply decide_eq_true
  refine ⟨?_, ?_, ?_, ?_, source.isNoncrossing firstIn secondIn⟩
  · intro eq
    exact noShare ⟨first.left, Or.inl rfl, Or.inl eq⟩
  · intro eq
    exact noShare ⟨first.left, Or.inl rfl, Or.inr eq⟩
  · intro eq
    exact noShare ⟨first.right, Or.inr rfl, Or.inl eq⟩
  · intro eq
    exact noShare ⟨first.right, Or.inr rfl, Or.inr eq⟩

def pick : Nat → List (Arc n) → Bool
  | 0, _ => true
  | count+1, pool => pool.any fun first => pick count (pool.filter (apart first))

theorem pick_of_subset (source : SecondaryStructure n) (count : Nat)
    (subset : Finset (Arc n)) (pool : List (Arc n)) (inside : subset ⊆ source.arcs)
    (listed : ∀ arc ∈ subset, arc ∈ pool) (enough : count ≤ subset.card) :
    pick count pool = true := by
  induction count generalizing subset pool with
  | zero => rfl
  | succ count ih =>
    obtain ⟨first, member⟩ := Finset.card_pos.mp (by omega : 0 < subset.card)
    apply List.any_eq_true.mpr
    refine ⟨first, listed _ member, ih (subset.erase first) _ ?_ ?_ ?_⟩
    · exact (Finset.erase_subset _ _).trans inside
    · intro arc remaining
      obtain ⟨diff, old⟩ := Finset.mem_erase.mp remaining
      exact List.mem_filter.mpr ⟨listed _ old, apart_of_members (inside member) (inside old) diff.symm⟩
    · rw [Finset.card_erase_of_mem member]
      omega

def poolFor (word : Sequence n) : List (Arc n) :=
  (List.finRange n).flatMap fun left => (List.finRange n).filterMap fun right =>
    if ordered : left < right then
      if Compatible (word left) (word right) then some ⟨left,right,ordered⟩ else none
    else none

theorem in_pool {word : Sequence n} (arc : Arc n)
    (fits : Compatible (word arc.left) (word arc.right)) : arc ∈ poolFor word := by
  apply List.mem_flatMap.mpr
  refine ⟨arc.left, by simp, List.mem_filterMap.mpr ⟨arc.right, by simp, ?_⟩⟩
  simp only [dite_eq_left arc.ordered, ite_eq_left fits]

theorem compatible_of_in_pool {word : Sequence n} {arc : Arc n} (member : arc ∈ poolFor word) :
    Compatible (word arc.left) (word arc.right) := by
  obtain ⟨left, _, found⟩ := List.mem_flatMap.mp member
  obtain ⟨right, _, eq⟩ := List.mem_filterMap.mp found
  split at eq <;> try contradiction
  split at eq <;> try contradiction
  cases eq
  assumption

theorem apart_safe {first second : Arc n} (ok : apart first second = true) :
    ¬ first.ShareEndpoint second ∧ ¬ first.Crosses second := by
  obtain ⟨ll,lr,rl,rr,nc⟩ := of_decide_eq_true ok
  refine ⟨?_, nc⟩
  rintro ⟨site, ha, hb⟩
  rcases ha with rfl | rfl <;> rcases hb with eq | eq <;> contradiction

def insertSafe (first : Arc n) (rest : SecondaryStructure n)
    (safe : ∀ arc ∈ rest.arcs, apart first arc = true) : SecondaryStructure n where
  arcs := insert first rest.arcs
  isPartialMatching := by
    intro left lm right rm share
    rcases Finset.mem_insert.mp lm with rfl | old <;> rcases Finset.mem_insert.mp rm with rfl | other
    · rfl
    · exact False.elim ((apart_safe (safe _ other)).1 share)
    · exact False.elim ((apart_safe (safe _ old)).1 (Arc.shareEndpoint_symm.mp share))
    · exact rest.isPartialMatching old other share
  isNoncrossing := by
    intro left lm right rm cross
    rcases Finset.mem_insert.mp lm with rfl | old <;> rcases Finset.mem_insert.mp rm with rfl | other
    · exact (Arc.not_crosses_self _) cross
    · exact (apart_safe (safe _ other)).2 cross
    · exact (apart_safe (safe _ old)).2 (Arc.crosses_symm.mp cross)
    · exact rest.isNoncrossing old other cross

theorem insert_count (first : Arc n) (rest : SecondaryStructure n)
    (safe : ∀ arc ∈ rest.arcs, apart first arc = true) :
    pairCount (insertSafe first rest safe) = pairCount rest + 1 := by
  apply Finset.card_insert_of_notMem
  exact fun member => (apart_safe (safe first member)).1 (Arc.shareEndpoint_self first)

theorem exists_of_pick (count : Nat) (pool : List (Arc n)) (yes : pick count pool = true) :
    ∃ source : SecondaryStructure n, pairCount source = count ∧ ∀ arc ∈ source.arcs, arc ∈ pool := by
  induction count generalizing pool with
  | zero =>
    exact ⟨⟨∅, by simp [IsPartialMatching], by simp [IsNoncrossing]⟩, rfl, by simp⟩
  | succ count ih =>
    obtain ⟨first, listed, sub⟩ := List.any_eq_true.mp yes
    obtain ⟨rest, size, remaining⟩ := ih _ sub
    have safe := fun arc member => (List.mem_filter.mp (remaining arc member)).2
    refine ⟨insertSafe first rest safe, by rw [insert_count,size], ?_⟩
    intro arc member
    rcases Finset.mem_insert.mp member with rfl | old
    · exact listed
    · exact (List.mem_filter.mp (remaining _ old)).1

def passes (word : Sequence n) (target : SecondaryStructure n) : Bool :=
  let pool := poolFor word
  pool.all fun extra => decide (extra ∈ target.arcs) ||
    !(pick (pairCount target - 1) (pool.filter (apart extra)))

theorem designs_of_pass {word : Sequence n} {target : SecondaryStructure n}
    (fits : StructureCompatible word target) (pass : passes word target = true) :
    UniqueDesigns word target := by
  refine ⟨fits, ?_⟩
  intro rival compatible different
  by_contra! enough
  have notSubset : ¬ rival.arcs ⊆ target.arcs := fun sub =>
    different (SecondaryStructure.ext (Finset.eq_of_subset_of_card_le sub enough))
  obtain ⟨extra, member, absent⟩ := Finset.not_subset.mp notSubset
  have listed := in_pool extra (compatible extra member)
  have test := List.all_eq_true.mp pass extra listed
  have possible : pick (pairCount target - 1) ((poolFor word).filter (apart extra)) = true := by
    apply pick_of_subset rival _ (rival.arcs.erase extra)
    · exact Finset.erase_subset _ _
    · intro arc retained
      obtain ⟨diff, old⟩ := Finset.mem_erase.mp retained
      exact List.mem_filter.mpr ⟨in_pool _ (compatible _ old), apart_of_members member old diff.symm⟩
    · rw [Finset.card_erase_of_mem member]
      exact Nat.sub_le_sub_right enough 1
  simp [absent, possible] at test

theorem passes_of_design {word : Sequence n} {target : SecondaryStructure n}
    (design : UniqueDesigns word target) : passes word target = true := by
  apply List.all_eq_true.mpr
  intro extra listed
  by_cases member : extra ∈ target.arcs
  · simp [member]
  · simp only [decide_eq_false member, Bool.false_or, Bool.not_eq_true']
    apply Bool.eq_false_iff.mpr
    intro yes
    obtain ⟨rest, size, remaining⟩ := exists_of_pick _ _ yes
    have safe := fun arc old => (List.mem_filter.mp (remaining arc old)).2
    let rival := insertSafe extra rest safe
    have fits : StructureCompatible word rival := by
      intro arc used
      rcases Finset.mem_insert.mp used with rfl | old
      · exact compatible_of_in_pool listed
      · exact compatible_of_in_pool (List.mem_filter.mp (remaining _ old)).1
    have different : rival ≠ target := by
      intro eq
      apply member
      rw [← eq]
      exact Finset.mem_insert_self _ _
    have lt := design.2 rival fits different
    change pairCount (insertSafe extra rest safe) < pairCount target at lt
    rw [insert_count, size] at lt
    omega

theorem unique_iff_passes (word : Sequence n) (target : SecondaryStructure n) :
    UniqueDesigns word target ↔ StructureCompatible word target ∧ passes word target = true :=
  ⟨fun design => ⟨design.1, passes_of_design design⟩, fun test => designs_of_pass test.1 test.2⟩

#print axioms unique_iff_passes

end IsolatedPositive
