import HairpinMinimum.WordCover
import HairpinMinimum.BandConclusion
namespace RNA.Hairpin.Locality.Windows
open RNA.Hairpin
def bits : Nucleotide → BitVec 2
  | .A => 0 | .U => 1 | .C => 2 | .G => 3
theorem bits_wc (a b : Nucleotide) : Compatible a b ↔ bits b = bits a ^^^ 1 := by cases a <;> cases b <;> decide
theorem bits_inj : Function.Injective bits := by intro a b; cases a <;> cases b <;> decide

structure Atom where
  i : Nat
  j : Nat
  delta : BitVec 2
deriving DecidableEq

def Atom.holds (w : Nat → BitVec 2) (a : Atom) := w a.j = w a.i ^^^ a.delta

private def known (p : WordCover.Partial) (a : Atom) : Bool :=
  match p a.i, p a.j with
  | some x, some y => y == x ^^^ a.delta
  | _, _ => false
private def put (p : WordCover.Partial) (i : Nat) (v : BitVec 2) : WordCover.Partial :=
  fun j => if i = j then some v else p j

def check (rows : Array (List Atom)) : WordCover.Tree → WordCover.Partial → Bool
  | .leaf i,p => match rows[i]? with
    | some row => row.all (known p)
    | none => false
  | .split i a b c d,p => check rows a (put p i 0) && check rows b (put p i 1) &&
      check rows c (put p i 2) && check rows d (put p i 3)

theorem sound (rows : Array (List Atom)) (tree : WordCover.Tree) (p : WordCover.Partial)
    (w : Nat → BitVec 2) (ext : ∀ i v, p i = some v → w i = v)
    (hc : check rows tree p = true) : ∃ row ∈ rows.toList, ∀ a ∈ row, a.holds w := by
  induction tree generalizing p with
  | leaf i =>
    simp only [check] at hc
    cases he : rows[i]? with
    | none => simp [he] at hc
    | some r =>
      rw [he] at hc
      refine ⟨r,List.mem_of_getElem? (by simpa using he : rows.toList[i]? = some r),?_⟩
      intro a ha
      have k := List.all_eq_true.mp hc a ha
      unfold known at k
      split at k
      · rename_i x y hx hy
        simpa [Atom.holds,ext _ _ hx,ext _ _ hy] using k
      · contradiction
  | split i a b c d ia ib ic id =>
    have extend (v) (eq : w i = v) : ∀ j k, put p i v j = some k → w j = k := by
      intro j k
      by_cases hj : i = j
      · subst j; simpa [put] using fun (h : v = k) => eq.trans h
      · simpa [put,hj] using ext j k
    simp only [check,Bool.and_eq_true] at hc
    have vals : ∀ v : BitVec 2, v = 0 ∨ v = 1 ∨ v = 2 ∨ v = 3 := by decide
    rcases vals (w i) with h|h|h|h
    · exact ia _ (extend _ h) hc.1.1.1
    · exact ib _ (extend _ h) hc.1.1.2
    · exact ic _ (extend _ h) hc.1.2
    · exact id _ (extend _ h) hc.2

structure Rival (n : Nat) where
  extra : List (Arc n)
  candidate : SecondaryStructure n

def acceptable {n} (mask : Fin n → Bool) (T : SecondaryStructure n) (r : Rival n) (θ : Nat := 1) :=
  SpanValid θ r.candidate ∧ (∀ a ∈ r.candidate.arcs, OpenEnds mask a) ∧
  T ≠ r.candidate ∧ pairCount T ≤ pairCount r.candidate ∧
  ∀ a ∈ r.candidate.arcs, a ∈ T.arcs ∨ a ∈ r.extra

instance {n} (mask : Fin n → Bool) (T : SecondaryStructure n) (r : Rival n) (θ : Nat) : Decidable (acceptable mask T r θ) := by
  unfold acceptable OpenEnds; infer_instance

abbrev Tag (n : Nat) := Fin n → Fin n × BitVec 2
def encode {n} (t : Tag n) (a : Arc n) : Atom :=
  ⟨(t a.left).1.val,(t a.right).1.val,1 ^^^ (t a.left).2 ^^^ (t a.right).2⟩
def toBits {n} (w : Sequence n) (i : Nat) := if h : i < n then bits (w ⟨i,h⟩) else 0

def rows {n} (t : Tag n) (safe : List (List Atom)) (rs : List (Rival n)) :=
  (safe ++ rs.map (fun r => r.extra.map (encode t))).toArray

theorem restrict_states {n θ} {mask : Fin n → Bool} {T : SecondaryStructure n}
    (t : Tag n) (safe : List (List Atom)) (rs : List (Rival n)) (tree : WordCover.Tree)
    (checked : check (rows t safe rs) tree (fun _ => none) = true)
    (geo : ∀ r ∈ rs, acceptable mask T r θ) {w : Sequence n} (design : MarkedUnique θ mask w T)
    (coding : ∀ i, bits (w i) = bits (w (t i).1) ^^^ (t i).2) :
    ∃ r ∈ safe, ∀ a ∈ r, a.holds (toBits w) := by
  obtain ⟨r,hr,hit⟩ := sound _ tree _ (toBits w) (by simp) checked
  simp only [rows,List.toList_toArray,List.mem_append,List.mem_map] at hr
  rcases hr with ok | ⟨v,hv,rfl⟩
  · exact ⟨_,ok,hit⟩
  obtain ⟨span,op,ne,card,sub⟩ := geo _ hv
  exfalso
  apply (Nat.not_lt_of_ge card) (design.2 v.candidate ⟨⟨span,?_⟩,op⟩ ne.symm)
  intro a ha
  rcases sub a ha with ht | hx
  · exact design.1.1.2 _ ht
  · have eq := hit _ (List.mem_map_of_mem hx : encode t a ∈ v.extra.map (encode t))
    simp [Atom.holds,encode,toBits] at eq
    apply (bits_wc _ _).mpr
    rw [coding a.left,coding a.right,eq]
    exact (by decide : ∀ x l r : BitVec 2, (x ^^^ (1 ^^^ l ^^^ r)) ^^^ r = (x ^^^ l) ^^^ 1) _ _ _
end RNA.Hairpin.Locality.Windows
