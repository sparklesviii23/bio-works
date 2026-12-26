import WobbleModels.G1RivalRows
import WobbleModels.G1Physical
import WobbleModels.G1LocalRoles
namespace SixPair.Chart
open RNA WeightedGap LocalRoles

variable {n : Nat}
abbrev Pair (n : Nat) := Fin n × Fin n

def arc? (p : Pair n) : Option (Arc n) :=
  if h : p.1 < p.2 then some ⟨p.1,p.2,h⟩
  else if h : p.2 < p.1 then some ⟨p.2,p.1,h⟩ else none

private theorem score_two (x y : Nucleotide) : weight x y = 2 ↔ Compatible x y := by
  cases x <;> cases y <;> decide

private theorem sorted_wc (w : Sequence n) (p : Pair n) (a : Arc n) (h : arc? p = some a) :
    edge w a = 2 ↔ Compatible (w p.1) (w p.2) := by
  unfold arc? at h
  split at h
  · cases h; exact score_two _ _
  · split at h
    · cases h; exact (score_two _ _).trans (compatible_comm _ _)
    · contradiction

def accepted (T : SecondaryStructure n) (row : List (Pair n)) : Bool :=
  (Physical.check T (row.filterMap arc?).toFinset).isSome

theorem row_blocks {T : SecondaryStructure n} {w : Sequence n} (design : Designs w T)
    (row : List (Pair n)) (h : accepted T row = true) :
    ¬ ∀ p ∈ row, Compatible (w p.1) (w p.2) := by
  let c := (Physical.check T (row.filterMap arc?).toFinset).get h
  have proper : ∀ R ∈ [c.rival], R ≠ T ∧ T.arcs.card ≤ R.arcs.card := by
    intro R hr
    simp only [List.mem_singleton] at hr
    subst R
    exact ⟨c.different,c.sameCard.ge⟩
  obtain ⟨a,ha,fail⟩ := RivalRows.passes_of_design design _ proper c.rival (by simp)
  rw [c.added] at ha
  obtain ⟨p,hp,eq⟩ := List.mem_filterMap.mp (List.mem_toFinset.mp ha)
  exact fun all => fail ((sorted_wc _ _ _ eq).mpr (all p hp))

def targetPair (T : SecondaryStructure n) (p : Pair n) : Bool :=
  (arc? p).any fun a => decide (a ∈ T.arcs)

private theorem paired {T : SecondaryStructure n} {w : Sequence n} (normal : Normal w T)
    {p : Pair n} (h : targetPair T p = true) : w p.2 = (w p.1).comp := by
  unfold targetPair at h
  cases eq : arc? p with
  | none => simp [eq] at h
  | some a =>
    have mem : a ∈ T.arcs := by simpa [eq] using h
    exact (sorted_wc w p a eq).mp (normal.1 a mem)

def free (T : SecondaryStructure n) (d : Fin n) : Bool :=
  @decide (∀ a ∈ T.arcs, ¬ a.Incident d) Finset.decidableDforallFinset

private theorem dot_heavy {T : SecondaryStructure n} {w : Sequence n} (normal : Normal w T)
    {d : Fin n} (h : free T d = true) : w d = .A ∨ w d = .C := by
  have unpaired : ¬ T.positionPaired d := by
    rintro ⟨a,ha,hit⟩
    exact (of_decide_eq_true h : ∀ a ∈ T.arcs, ¬ a.Incident d) a ha hit
  have hz := normal.2 d unpaired
  cases eq : w d <;> simp_all [light]

def switches (T : SecondaryStructure n) (d : Fin n) (e : Pair n) : Bool :=
  accepted T [(d,e.1)] && accepted T [(d,e.2)]

private theorem avoids {T : SecondaryStructure n} {w : Sequence n} (design : Designs w T)
    (normal : Normal w T) {d : Fin n} {e : Pair n}
    (ht : targetPair T e = true) (h : switches T d e = true) :
    AvoidsDotSwitch (w d) (w e.1) := by
  obtain ⟨ha,hb⟩ := Bool.and_eq_true_iff.mp h
  constructor
  · intro yes
    exact row_blocks design _ ha (by simpa using yes)
  · intro yes
    rw [← paired normal ht] at yes
    exact row_blocks design _ hb (by simpa using yes)

def portOK (T : SecondaryStructure n) (p q : Pair n) : Bool :=
  targetPair T p && targetPair T q && accepted T [(p.1,q.2),(q.1,p.2)]

theorem distinct_ports {T : SecondaryStructure n} {w : Sequence n} (design : Designs w T)
    (normal : Normal w T) {p q : Pair n} (h : portOK T p q = true) : w p.1 ≠ w q.1 := by
  simp only [portOK, Bool.and_eq_true] at h
  intro eq
  apply row_blocks design _ h.2
  simp only [List.mem_cons, List.not_mem_nil, or_false]
  rintro a (rfl | rfl)
  · exact (paired normal h.1.2).trans (congrArg Nucleotide.comp eq.symm)
  · exact (paired normal h.1.1).trans (congrArg Nucleotide.comp eq)

def dotOK (T : SecondaryStructure n) (d : Fin n) (e : Pair n) : Bool :=
  free T d && targetPair T e && switches T d e

theorem dot_read {T : SecondaryStructure n} {w : Sequence n} (design : Designs w T)
    (normal : Normal w T) {d : Fin n} {e : Pair n} (h : dotOK T d e = true) :
    w d = dotOf (w e.1) := by
  simp only [dotOK, Bool.and_eq_true] at h
  exact (tip _ _ (dot_heavy normal h.1.1)).mp (avoids design normal h.1.2 h.2)

def linkOK (T : SecondaryStructure n) (p q : Pair n) (d : Fin n) : Bool :=
  dotOK T d p && dotOK T d q && portOK T (p.2,p.1) q

theorem link_read {T : SecondaryStructure n} {w : Sequence n} (design : Designs w T)
    (normal : Normal w T) {p q : Pair n} {d : Fin n} (h : linkOK T p q d = true) :
    w p.1 = w q.1 := by
  simp only [linkOK, dotOK, Bool.and_eq_true] at h
  have ne := distinct_ports design normal h.2
  change w p.2 ≠ w q.1 at ne
  rw [paired normal h.1.1.1.2] at ne
  exact ((dotted_two _ _ _ (dot_heavy normal h.1.1.1.1)).mp
    ⟨ne,avoids design normal h.1.1.1.2 h.1.1.2,avoids design normal h.1.2.1.2 h.1.2.2⟩).1

structure Data (n m : Nat) where
  len : Fin m → Nat
  pair : Fin m → Nat → Pair n
  separator : Fin m → Nat → Fin n
  role : Fin n → Fin m
  offset : Fin n → Nat
  kind : Fin n → SiteKind
  ports : List (Pair n × Pair n)

def siteOK (T : SecondaryStructure n) (c : Data n m) (i : Fin n) : Bool :=
  let p := c.pair (c.role i) (c.offset i)
  decide (c.offset i < c.len (c.role i)) &&
    match c.kind i with
    | .opening => decide (i = p.1)
    | .closing => decide (i = p.2) && targetPair T p
    | .dot => dotOK T i p

def chartOK (T : SecondaryStructure n) (c : Data n m) : Bool :=
  (List.finRange n).all (siteOK T c) &&
    (List.finRange m).all (fun r => (List.range (c.len r - 1)).all fun k =>
      linkOK T (c.pair r k) (c.pair r (k+1)) (c.separator r k)) &&
    c.ports.all (fun pq => portOK T pq.1 pq.2)

theorem represents {T : SecondaryStructure n} (c : Data n m) (ok : chartOK T c = true)
    {w : Sequence n} (normal : Normal w T) (design : Designs w T) :
    (∃ label : Fin m → Nucleotide, ∀ i, w i = decode (label (c.role i)) (c.kind i)) ∧
    ∀ pq ∈ c.ports, w pq.1.1 ≠ w pq.2.1 := by
  simp only [chartOK, Bool.and_eq_true, List.all_eq_true] at ok
  have sites (i : Fin n) := (Bool.and_eq_true_iff.mp
    (show siteOK T c i = true from ok.1.1 i (List.mem_finRange i)))
  constructor
  · apply role_assignment w c.len (fun r k => (c.pair r k).1) c.role c.offset c.kind
    · intro i
      exact of_decide_eq_true (sites i).1
    · intro r k hk
      apply link_read design normal (d := c.separator r k)
      exact ok.1.2 r (List.mem_finRange r) k (List.mem_range.mpr (by omega))
    · intro i
      have h := (sites i).2
      cases eq : c.kind i with
      | opening =>
        simp only [eq] at h
        exact congrArg w (of_decide_eq_true h)
      | closing =>
        simp only [eq, Bool.and_eq_true] at h
        exact (congrArg w (of_decide_eq_true h.1)).trans (paired normal h.2)
      | dot =>
        simp only [eq] at h
        exact dot_read design normal h
  · intro pq hp
    exact distinct_ports design normal (ok.2 pq hp)

#print axioms represents
end SixPair.Chart
