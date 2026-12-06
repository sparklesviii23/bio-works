import WobbleModels.G1WordCheck
import WobbleModels.G1TipEmbedding
namespace SixPair.UniformY
open RNA

/-- At length one each terminal is an adjacent pair. -/
private inductive Piece where
  | tip | dot | cat (a b : Piece) | wrap (a : Piece)

private def Piece.width : Piece → Nat
  | .tip => 2
  | .dot => 1
  | .cat a b => a.width+b.width
  | .wrap a => a.width+2

private def Piece.fold : (p : Piece) → SecondaryStructure p.width
  | .tip => (SecondaryStructure.empty 0).wrapOuter
  | .dot => SecondaryStructure.empty 1
  | .cat a b => a.fold.appendConsecutive b.fold
  | .wrap a => a.fold.wrapOuter

private def Piece.render : Piece → String
  | .tip => "()"
  | .dot => "."
  | .cat a b => a.render ++ b.render
  | .wrap a => "(" ++ a.render ++ ")"

private def singleShape : Piece :=
  let arm := Piece.tip
  let fork := Piece.wrap (.cat arm (.cat arm arm))
  let distal := Piece.cat arm (.cat fork fork)
  let spoke := fun d : Nat =>
    Piece.wrap (.wrap ((fun s => Piece.cat .dot (.cat (.wrap s) .dot))^[d] (.wrap distal)))
  .cat (spoke 1) (.cat (spoke 4) (.cat (spoke 7) arm))

def singleTarget := singleShape.fold

abbrev Both {n : Nat} (T : SecondaryStructure n) :=
  (∃ w, SixPair.Designs w T) ∧ (∃ w, WeightedGap.Designs w T)

private theorem descend (k d) (h : Both (shape (k+d)).structureOf) : Both (shape k).structureOf := by
  induction d with
  | zero => exact h
  | succ d ih => exact ih ⟨unweighted_step _ h.1,weighted_step _ h.2⟩

def lowerCertificate : IO (PLift (Both singleTarget ∧ ∀ k ≤ 13, Both (shape k).structureOf)) := do
  unless singleShape.render == (← IO.FS.readFile "single.db") do throw (IO.userError "length-one literal")
  unless (shape 13).render == (← IO.FS.readFile "end.db") do throw (IO.userError "length-15 literal")
  let single ← WordBound.verify singleTarget (← IO.FS.readFile "single.txt") (← IO.FS.readBinFile "single.bin")
  let endpt ← WordBound.positiveCertificate
  return ⟨by
    obtain ⟨w,hw,ww⟩ := single.down
    obtain ⟨v,hv,wv⟩ := endpt.down
    refine ⟨⟨⟨w,hw⟩,⟨w,ww⟩⟩,?_⟩
    intro k h
    apply descend k (13-k)
    rw [show k+(13-k)=13 by omega]
    exact ⟨⟨v,hv⟩,⟨v,wv⟩⟩⟩

#print axioms lowerCertificate
end SixPair.UniformY
