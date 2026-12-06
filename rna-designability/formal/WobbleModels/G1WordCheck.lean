import WobbleModels.G1WordBound
import WobbleModels.G1UniformFamily
namespace SixPair.WordBound
open RNA WeightedGap

private def skipCheck (n : Nat) (u : Nat → Nat → Nat) :=
  (List.range n).all fun i => (List.range' (i+1) (n-i)).all fun j => decide (u (i+1) j ≤ u i j)

private def splitCheck {n : Nat} (T : SecondaryStructure n) (w : Sequence n)
    (u : Nat → Nat → Nat) :=
  (List.finRange n).all fun i => (List.finRange n).all fun k =>
    if h : i < k then
      let e : Arc n := ⟨i,k,h⟩
      if 0 < edge w e then
        let first := gain T e + u (i.val+1) k.val
        (List.range' (k.val+1) (n-k.val)).all fun j =>
          decide (first + u (k.val+1) j ≤ u i.val j)
      else true
    else true

private theorem certificate_sound {n : Nat} (T : SecondaryStructure n) (w : Sequence n)
    (u : Nat → Nat → Nat) (leg : legal w T) (s : skipCheck n u = true)
    (p : splitCheck T w u = true) (cap : u 0 n ≤ T.arcs.card*(n+1)) : Designs w T := by
  apply gives_design T w leg
  intro v hit
  apply le_trans _ cap
  apply upper _ _ u _ _ (by omega) hit
  · intro i j ij jn
    have row := List.all_eq_true.mp s i (List.mem_range.mpr (by omega))
    exact of_decide_eq_true (List.all_eq_true.mp row j (List.mem_range'_1.mpr (by omega)))
  · intro e j hj jn legalEdge
    have row := List.all_eq_true.mp p e.left (List.mem_finRange _)
    have col := List.all_eq_true.mp row e.right (List.mem_finRange _)
    have al : 0 < edge w e := legalEdge
    simp only [dite_eq_left e.ordered, ite_eq_left al] at col
    have value := of_decide_eq_true (List.all_eq_true.mp col j
      (List.mem_range'_1.mpr (by have := e.right.isLt; omega)))
    simpa [Nat.add_assoc] using value

private def decode : Char → Nucleotide
  | 'C' => .C
  | 'G' => .G
  | 'U' => .U
  | _ => .A

private def normalCheck {n : Nat} (T : SecondaryStructure n) (w : Sequence n) :=
  (@decide (∀ e ∈ T.arcs, edge w e = 2) (Finset.decidableDforallFinset ..)) &&
  ((List.finRange n).all fun i => decide (light (w i) = 0) ||
    (@decide (∃ e ∈ T.arcs, e.Incident i) (Finset.decidableExistsAndFinset ..)))

private theorem normal_sound {n : Nat} (T : SecondaryStructure n) (w : Sequence n)
    (h : normalCheck T w = true) : Normal w T := by
  obtain ⟨a,b⟩ := Bool.and_eq_true_iff.mp h
  refine ⟨@of_decide_eq_true _ (Finset.decidableDforallFinset ..) a,?_⟩
  intro i free
  have c := List.all_eq_true.mp b i (List.mem_finRange _)
  rcases Bool.or_eq_true_iff.mp c with c|c
  · exact of_decide_eq_true c
  · exact False.elim (free (of_decide_eq_true c))

def verify {n : Nat} (T : SecondaryStructure n) (word : String) (data : ByteArray) :
    IO (PLift (∃ w, Designs w T ∧ WeightedGap.Designs w T)) := do
  let letters := word.toList.toArray.map decode
  unless letters.size == n && data.size == 4*(n+1)^2 do throw (IO.userError "wrong dimensions")
  let w : Sequence n := fun i => letters[i.val]?.getD .A
  let mut entries : Array Nat := Array.emptyWithCapacity ((n+1)^2)
  for t in [0:(n+1)^2] do
    let i := t*4
    entries := entries.push (data[i]!.toNat + 256*data[i+1]!.toNat +
      65536*data[i+2]!.toNat + 16777216*data[i+3]!.toNat)
  let u := fun i j : Nat => entries[i*(n+1)+j]?.getD 0
  if hn : normalCheck T w = true then
    if hs : skipCheck n u = true then
      if hp : splitCheck T w u = true then
        if hc : u 0 n ≤ T.arcs.card*(n+1) then
          let norm := normal_sound T w hn
          let d := certificate_sound T w u (fun e he => by rw [norm.1 e he]; decide) hs hp hc
          return ⟨⟨w,d,(normal_models norm).mp d⟩⟩
  throw (IO.userError "word bound failed")

def positiveCertificate := do
  verify (UniformY.shape 13).structureOf (← IO.FS.readFile "word.txt") (← IO.FS.readBinFile "word.bin")

#print axioms positiveCertificate
end SixPair.WordBound
