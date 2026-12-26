import HairpinMinimum.SpanDesign
namespace RNA.Hairpin.WordCover

abbrev Site := Nat × Bool
abbrev Test := Site × Site

private def flipIf (v : BitVec 2) (flip : Bool) := if flip then v ^^^ 1 else v
def holds (w : Nat → BitVec 2) (t : Test) : Prop :=
  flipIf (w t.2.1) t.2.2 = flipIf (w t.1.1) t.1.2 ^^^ 1

instance (w) (t) : Decidable (holds w t) := by unfold holds; infer_instance

inductive Tree where
  | leaf (row : Nat)
  | split (site : Nat) (a b c d : Tree)

abbrev Partial := Nat → Option (BitVec 2)
private def put (p : Partial) (i : Nat) (v : BitVec 2) : Partial :=
  fun j => if i = j then some v else p j

def seen (p : Partial) (t : Test) : Bool :=
  match p t.1.1, p t.2.1 with
  | some a, some b => flipIf b t.2.2 == flipIf a t.1.2 ^^^ 1
  | _, _ => false

def checks (rows : Array (List Test)) : Tree → Partial → Bool
  | .leaf i,p => match rows[i]? with
    | some row => row.all (seen p)
    | none => false
  | .split i a b c d,p => checks rows a (put p i 0) && checks rows b (put p i 1) &&
      checks rows c (put p i 2) && checks rows d (put p i 3)

theorem sound (rows : Array (List Test)) (tree : Tree) (p : Partial)
    (w : Nat → BitVec 2) (ext : ∀ i v, p i = some v → w i = v)
    (h : checks rows tree p = true) : ∃ row ∈ rows.toList, ∀ t ∈ row, holds w t := by
  induction tree generalizing p with
  | leaf i =>
    simp only [checks] at h
    cases he : rows[i]? with
    | none => simp [he] at h
    | some row =>
      rw [he] at h
      refine ⟨row, ?_, ?_⟩
      · exact List.mem_of_getElem? (by simpa using he : rows.toList[i]? = some row)
      · intro t ht
        have v := List.all_eq_true.mp h t ht
        unfold seen at v
        split at v
        · rename_i a b ha hb
          simpa only [holds,ext _ _ ha,ext _ _ hb,beq_iff_eq] using v
        · contradiction
  | split i a b c d ia ib ic id =>
    have extend (v : BitVec 2) (eq : w i = v) :
        ∀ j k, put p i v j = some k → w j = k := by
      intro j k
      by_cases hj : i = j
      · subst j
        simpa [put] using fun (h : v = k) => eq.trans h
      · simpa [put,hj] using ext j k
    simp only [checks,Bool.and_eq_true] at h
    have vals : ∀ v : BitVec 2, v = 0 ∨ v = 1 ∨ v = 2 ∨ v = 3 := by decide
    rcases vals (w i) with v|v|v|v
    · exact ia _ (extend _ v) h.1.1.1
    · exact ib _ (extend _ v) h.1.1.2
    · exact ic _ (extend _ v) h.1.2
    · exact id _ (extend _ v) h.2

theorem cover (rows : Array (List Test)) (tree : Tree)
    (ok : checks rows tree (fun _ => none) = true) (w : Nat → BitVec 2) :
    ∃ row ∈ rows.toList, ∀ t ∈ row, holds w t :=
  sound rows tree _ w (by simp) ok

end RNA.Hairpin.WordCover
