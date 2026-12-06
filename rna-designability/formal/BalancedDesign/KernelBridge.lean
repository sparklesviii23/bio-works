import BalancedDesign.AllBlocks
namespace RNA.Balanced.DotKernel

/-- The opening index identifies an arc at either endpoint. -/
def targetLabel {n : Nat} (T : SecondaryStructure n) (i : Fin n) : Option Nat :=
  if T.positionPaired i then some ((T.arcs.filter (fun a => a.Incident i)).sum (fun a => a.left.val))
  else none

private theorem targetLabel_incident {n : Nat} {T : SecondaryStructure n} {i : Fin n} {a : Arc n}
    (mem : a ∈ T.arcs) (hit : a.Incident i) : targetLabel T i = some a.left.val := by
  have eq : T.arcs.filter (fun b => b.Incident i) = {a} := by
    apply Finset.eq_singleton_iff_unique_mem.mpr
    refine ⟨Finset.mem_filter.mpr ⟨mem,hit⟩, ?_⟩
    intro b hb
    obtain ⟨inT,inc⟩ := Finset.mem_filter.mp hb
    exact T.eq_of_mem_of_incident inT mem inc hit
  simp [targetLabel, show T.positionPaired i from ⟨_,mem,hit⟩, eq]

def annotate {n : Nat} (w : Sequence n) (T : SecondaryStructure n) : List Cell :=
  List.ofFn fun i => ⟨w i, targetLabel T i⟩

private theorem read_annotate {n : Nat} (w : Sequence n) (T : SecondaryStructure n) (i : Fin n) :
    readCell (annotate w T) i.val = ⟨w i, targetLabel T i⟩ := by
  simp [readCell, annotate, i.isLt]

theorem annotate_encodes {n : Nat} (w : Sequence n) (T : SecondaryStructure n) :
    Encodes (annotate w T) T := by
  intro a
  simp only [read_annotate]
  constructor
  · intro h
    exact ⟨_, targetLabel_incident h a.incident_left, targetLabel_incident h a.incident_right⟩
  · rintro ⟨k,hl,hr⟩
    have paired (i : Fin n) (h : targetLabel T i = some k) : T.positionPaired i := by
      by_contra hn
      simp [targetLabel, hn] at h
    obtain ⟨b,hb,hbl⟩ := paired _ hl
    obtain ⟨c,hc,hcr⟩ := paired _ hr
    rw [targetLabel_incident hb hbl] at hl
    rw [targetLabel_incident hc hcr] at hr
    have leftEq : b.left = c.left := Fin.ext (Option.some.inj (hl.trans hr.symm))
    have same := T.eq_of_mem_of_incident hb hc b.incident_left (leftEq ▸ c.incident_left)
    subst c
    have ab : a = b := by
      have ao := a.ordered
      have bo := b.ordered
      rcases hbl with e | e <;> rcases hcr with f | f
      all_goals first | exact Arc.ext e f | omega
    exact ab ▸ hb

private def pushDots (x : Nucleotide) : List Chunk → List Chunk
  | .dots y d :: bs => if x = y then .dots x (d+1) :: bs else .dots x 1 :: .dots y d :: bs
  | bs => .dots x 1 :: bs

/-- Consecutive dots of the same base form one chunk. -/
def pack : List Cell → List Chunk
  | [] => []
  | ⟨x, some k⟩ :: rest => .endpoint x k :: pack rest
  | ⟨x, none⟩ :: rest => pushDots x (pack rest)

private theorem tape_pushDots (x : Nucleotide) (bs : List Chunk) :
    tape (pushDots x bs) = ⟨x,none⟩ :: tape bs := by
  cases bs with
  | nil => rfl
  | cons b bs =>
    cases b with
    | endpoint y k => rfl
    | dots y d =>
      by_cases h : x = y
      · subst y; simp [pushDots, tape, Chunk.cells, List.replicate_succ]
      · simp [pushDots, h, tape, Chunk.cells]

theorem tape_pack (cs : List Cell) : tape (pack cs) = cs := by
  induction cs with
  | nil => rfl
  | cons c cs ih =>
    obtain ⟨x,tag⟩ := c
    cases tag with
    | some k => simpa [pack, tape, Chunk.cells] using congrArg (List.cons (⟨x,some k⟩ : Cell)) ih
    | none => exact (tape_pushDots x (pack cs)).trans (congrArg (List.cons _) ih)

/-- Reconstruct the shortened arc set by equality of the two nonempty labels. -/
def labeledArcs (cs : List Cell) : Finset (Arc cs.length) :=
  Finset.univ.filter fun a =>
    let l := (readCell cs a.left.val).label
    let r := (readCell cs a.right.val).label
    l.isSome && l == r

def decode (cs : List Cell) : Option (SecondaryStructure cs.length) :=
  let arcs := labeledArcs cs
  if h : IsPartialMatching arcs ∧ IsNoncrossing arcs then some ⟨arcs, h.1, h.2⟩ else none

theorem decode_encoded {cs : List Cell} {T : SecondaryStructure cs.length} (enc : Encodes cs T) :
    decode cs = some T := by
  have eq : labeledArcs cs = T.arcs := by
    apply Finset.ext
    intro a
    rw [enc]
    simp only [labeledArcs, Finset.mem_filter, Finset.mem_univ, true_and]
    cases (readCell cs a.left.val).label <;> cases (readCell cs a.right.val).label <;> simp
    exact eq_comm
  unfold decode
  simp only [eq, dite_eq_left (show IsPartialMatching T.arcs ∧ IsNoncrossing T.arcs from ⟨T.isPartialMatching, T.isNoncrossing⟩)]

def cappedTape {n : Nat} (w : Sequence n) (T : SecondaryStructure n) : List Cell :=
  tape ((pack (annotate w T)).map (Chunk.cap (pairCount T)))

private theorem cap_from_layout {n : Nat} (bs : List Chunk) (T : SecondaryStructure n)
    (len : (tape bs).length = n) (enc : Encodes (tape bs) T) (positive : 0 < pairCount T) :
    let short := tape (bs.map (Chunk.cap (pairCount T)))
    ∃ S : SecondaryStructure short.length, Encodes short S ∧ pairCount S = pairCount T ∧
      (UniqueDesigns (word (tape bs)) T ↔ UniqueDesigns (word short) S) := by
  subst n
  exact cap_all_blocks enc positive

theorem cappedTape_correct {n : Nat} (w : Sequence n) (T : SecondaryStructure n)
    (positive : 0 < pairCount T) :
    ∃ S : SecondaryStructure (cappedTape w T).length, decode (cappedTape w T) = some S ∧
      pairCount S = pairCount T ∧ (UniqueDesigns w T ↔ UniqueDesigns (word (cappedTape w T)) S) := by
  have len : (tape (pack (annotate w T))).length = n := by simp [tape_pack,annotate]
  have enc : Encodes (tape (pack (annotate w T))) T := tape_pack _ ▸ annotate_encodes w T
  have seqeq : @word (tape (pack (annotate w T))) n = w := by
    rw [tape_pack]
    funext i
    exact congrArg Cell.base (read_annotate w T i)
  obtain ⟨S,hs,hp,hu⟩ := cap_from_layout _ T len enc positive
  exact ⟨S,decode_encoded hs,hp, (Iff.of_eq (congrArg (fun v => UniqueDesigns v T) seqeq.symm)).trans hu⟩

/-- Reference decision procedure using the pinned exhaustive uniqueness decider. -/
def capAccepts {n : Nat} (w : Sequence n) (T : SecondaryStructure n) : Bool :=
  match decode (cappedTape w T) with
  | some S => decide (UniqueDesigns (word (cappedTape w T)) S)
  | none => false

theorem capAccepts_iff {n : Nat} (w : Sequence n) (T : SecondaryStructure n)
    (positive : 0 < pairCount T) : capAccepts w T = true ↔ UniqueDesigns w T := by
  obtain ⟨S,hs,_,hu⟩ := cappedTape_correct w T positive
  simp [capAccepts, hs, hu]

#print axioms cappedTape_correct
#print axioms capAccepts_iff
end RNA.Balanced.DotKernel
