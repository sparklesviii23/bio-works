import BalancedDesign.BlockStep
namespace RNA.Balanced.DotKernel

/-- Two endpoints with the same nonempty label encode one target arc. -/
structure Cell where
  base : Nucleotide
  label : Option Nat
  deriving DecidableEq, Repr

inductive Chunk where
  | endpoint (base : Nucleotide) (label : Nat)
  | dots (base : Nucleotide) (length : Nat)
  deriving DecidableEq, Repr

def Chunk.cells : Chunk → List Cell
  | .endpoint x k => [⟨x, some k⟩]
  | .dots x d => List.replicate d ⟨x, none⟩

def Chunk.cap (p : Nat) : Chunk → Chunk
  | .endpoint x k => .endpoint x k
  | .dots x d => .dots x (min d p)

def tape (blocks : List Chunk) := blocks.flatMap Chunk.cells

def readCell (cells : List Cell) (i : Nat) : Cell :=
  cells[i]?.getD ⟨.A, none⟩

def word (cells : List Cell) {n : Nat} : Sequence n :=
  fun i => (readCell cells i.val).base

def Encodes (cells : List Cell) {n : Nat} (T : SecondaryStructure n) : Prop :=
  ∀ a : Arc n, a ∈ T.arcs ↔ ∃ k : Nat,
    (readCell cells a.left.val).label = some k ∧ (readCell cells a.right.val).label = some k

private def Tracks (p : Nat) (u : Prop) (cells : List Cell) : Prop :=
  ∃ (n : Nat) (T : SecondaryStructure n), cells.length = n ∧ Encodes cells T ∧
    pairCount T = p ∧ (UniqueDesigns (word cells) T ↔ u)

private theorem read_skip {n : Nat} (pre tail : List Cell) (z : Cell) (q : Fin (n+1))
    (hq : q.val = pre.length) (i : Fin n) :
    readCell (pre ++ z :: tail) (q.succAbove i).val = readCell (pre ++ tail) i.val := by
  by_cases lt : i.val < pre.length
  · have h : i.castSucc < q := by change i.val < q.val; omega
    simp [readCell, Fin.succAbove, h, List.getElem?_append, lt]
  · have h : ¬ i.castSucc < q := by change ¬ i.val < q.val; omega
    have le : pre.length ≤ i.val := by omega
    have hs : i.val + 1 - pre.length = (i.val - pre.length) + 1 := by omega
    simp [readCell, Fin.succAbove, h, List.getElem?_append, lt, Nat.not_lt_of_ge (Nat.le_succ_of_le le), hs]

private theorem retain_arcs {n : Nat} {T : SecondaryStructure (n+1)} {q : Fin (n+1)}
    (unused : ¬ T.positionPaired q) :
    SecondaryStructure.ArcsInOrderEmbeddingRange (Fin.succAboveOrderEmb q) T := by
  intro a ha
  have left : a.left ≠ q := fun h => unused ⟨a,ha,h ▸ a.incident_left⟩
  have right : a.right ≠ q := fun h => unused ⟨a,ha,h ▸ a.incident_right⟩
  obtain ⟨i,hi⟩ := Fin.exists_succAbove_eq left
  obtain ⟨j,hj⟩ := Fin.exists_succAbove_eq right
  let e := Fin.succAboveOrderEmb q
  change e i = a.left at hi
  change e j = a.right at hj
  have lt : e i < e j := hi ▸ hj ▸ a.ordered
  exact ⟨⟨i,j,e.lt_iff_lt.mp lt⟩, Arc.ext hi hj⟩

private theorem drop_one (pre tail : List Cell) (x : Nucleotide) (d p : Nat)
    (hp : 0 < p) (large : p ≤ d) (u : Prop) :
    Tracks p u (pre ++ (List.replicate (d+1) ⟨x,none⟩ ++ tail)) →
    Tracks p u (pre ++ (List.replicate d ⟨x,none⟩ ++ tail)) := by
  rintro ⟨n,T,hn,enc,size,hu⟩
  simp only [List.length_append, List.length_replicate] at hn
  cases n with
  | zero => omega
  | succ n =>
    let z : Cell := ⟨x,none⟩
    let before := pre ++ (List.replicate (d+1) z ++ tail)
    let after := pre ++ (List.replicate d z ++ tail)
    let q : Fin (n+1) := ⟨pre.length, by omega⟩
    let hi : Fin (n+1) := ⟨pre.length + d, by omega⟩
    let e := Fin.succAboveOrderEmb q
    have hq : q ∈ Finset.Icc q hi := Finset.mem_Icc.mpr ⟨le_rfl, by change pre.length ≤ pre.length + d; omega⟩
    have eqz (i : Fin (n+1)) (h : i ∈ Finset.Icc q hi) : readCell before i.val = z := by
      obtain ⟨lo,up⟩ := Finset.mem_Icc.mp h
      change pre.length ≤ i.val at lo
      change i.val ≤ pre.length + d at up
      have inside : i.val - pre.length < (List.replicate (d+1) z).length := by simp; omega
      have index : i.val - pre.length < d+1 := by omega
      simp only [readCell, before, List.getElem?_append_right lo, List.getElem?_append_left inside,
        List.getElem?_replicate_of_lt index, Option.getD_some]
    have dots (i : Fin (n+1)) (h : i ∈ Finset.Icc q hi) : ¬ T.positionPaired i := by
      rintro ⟨a,ha,incident⟩
      obtain ⟨k,hl,hr⟩ := (enc a).mp ha
      change (readCell before _).label = _ at hl hr
      rcases incident with rfl | rfl
      · rw [eqz _ h] at hl; contradiction
      · rw [eqz _ h] at hr; contradiction
    have he (i : Fin n) : readCell before (e i).val = readCell after i.val := by
      change readCell before (q.succAbove i).val = readCell after i.val
      unfold before after
      rw [List.replicate_succ, List.cons_append]
      exact read_skip pre (List.replicate d z ++ tail) z q rfl i
    have seqeq : (fun i : Fin n => word before (e i)) = word after := by
      funext i; exact congrArg Cell.base (he i)
    have cut := unique_iff_erase_long_dot (T := T) (w := word before) (q := q)
      (x := x) (size ▸ hp) (by rw [Fin.card_Icc, size]; change p < pre.length + d + 1 - pre.length; omega)
      dots (fun i h => congrArg Cell.base (eqz i h)) hq
    change UniqueDesigns (word before) T ↔ UniqueDesigns (fun i => word before (e i)) _ at cut
    rw [seqeq] at cut
    refine ⟨n,T.pullbackOrderEmbedding e, by simp; omega, ?_,
      (SecondaryStructure.pairCount_pullbackOrderEmbedding_of_arcsInRange _ _ (retain_arcs (dots _ hq))).trans size,
      cut.symm.trans hu⟩
    intro a
    rw [SecondaryStructure.mem_pullbackOrderEmbedding_iff, enc]
    change (∃ k : Nat, (readCell before (e a.left).val).label = some k ∧
      (readCell before (e a.right).val).label = some k) ↔ _
    rw [he, he]

private theorem cap_run (pre tail : List Cell) (x : Nucleotide) (p : Nat)
    (hp : 0 < p) (u : Prop) (d : Nat) :
    Tracks p u (pre ++ (List.replicate d ⟨x,none⟩ ++ tail)) →
    Tracks p u (pre ++ (List.replicate (min d p) ⟨x,none⟩ ++ tail)) := by
  induction d with
  | zero => simp
  | succ d ih =>
    by_cases h : d < p
    · simp [Nat.min_eq_left (by omega : d+1 ≤ p)]
    · simpa only [Nat.min_eq_right (by omega : p ≤ d+1), Nat.min_eq_right (by omega : p ≤ d)] using
        (fun hlong => ih (drop_one pre tail x d p hp (by omega) u hlong))

private theorem cap_all (p : Nat) (hp : 0 < p) (u : Prop) (blocks : List Chunk) (pre : List Cell) :
    Tracks p u (pre ++ tape blocks) → Tracks p u (pre ++ tape (blocks.map (Chunk.cap p))) := by
  induction blocks generalizing pre with
  | nil => simp
  | cons b bs ih =>
    intro h
    have mid : Tracks p u (pre ++ ((b.cap p).cells ++ tape bs)) := by
      cases b with
      | endpoint x k => exact h
      | dots x d => exact cap_run pre (tape bs) x p hp u d h
    simpa [tape, List.append_assoc] using
      ih (pre ++ (b.cap p).cells) (by simpa [List.append_assoc] using mid)

/-- The executable map retains min(d,p) copies in each dot chunk. The shortened
target has exactly the original arc labels, with their endpoints reindexed. -/
theorem cap_all_blocks {blocks : List Chunk} {T : SecondaryStructure (tape blocks).length}
    (enc : Encodes (tape blocks) T) (pos : 0 < pairCount T) :
    let short := tape (blocks.map (Chunk.cap (pairCount T)))
    ∃ S : SecondaryStructure short.length, Encodes short S ∧ pairCount S = pairCount T ∧
      (UniqueDesigns (word (tape blocks)) T ↔ UniqueDesigns (word short) S) := by
  let u := UniqueDesigns (word (tape blocks)) T
  have start : Tracks (pairCount T) u ([] ++ tape blocks) := ⟨_,T,rfl,enc,rfl,Iff.rfl⟩
  obtain ⟨n,S,len,labels,size,hu⟩ := cap_all _ pos u blocks [] start
  simp only [List.nil_append] at len labels hu
  subst n
  exact ⟨S, labels, size, hu.symm⟩

theorem encoded_target_unique {cells : List Cell} {S T : SecondaryStructure cells.length}
    (hs : Encodes cells S) (ht : Encodes cells T) : S = T := by
  apply SecondaryStructure.ext
  exact Finset.ext fun a => (hs a).trans (ht a).symm

#print axioms cap_all_blocks
end RNA.Balanced.DotKernel
