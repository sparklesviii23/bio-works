import IsolatedPairs.RivalList
import IsolatedPairs.Eligible
import IsolatedPairs.ExchangeColor
open RNA
namespace Port12
set_option autoImplicit false
set_option maxHeartbeats 0
set_option maxRecDepth 32000
macro "edge!" i:num j:num : term => `((⟨$i,$j,by decide⟩ : Arc 15))
def target : SecondaryStructure 15 := RivalList.make [edge! 0 10, edge! 2 9, edge! 3 5, edge! 6 8, edge! 11 14] (by decide)
private theorem h1 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 0 = .A)) → (¬ (w 0 = .U)) → (¬ (w 0 = .C)) → (¬ (w 0 = .G)) → False := fun a b c d => by cases eq : w 0 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h2 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 1 = .A)) → (¬ (w 1 = .U)) → (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → False := fun a b c d => by cases eq : w 1 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h3 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .A)) → (¬ (w 2 = .U)) → (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → False := fun a b c d => by cases eq : w 2 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h4 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .A)) → (¬ (w 3 = .U)) → (¬ (w 3 = .C)) → (¬ (w 3 = .G)) → False := fun a b c d => by cases eq : w 3 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h5 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 4 = .A)) → (¬ (w 4 = .U)) → (¬ (w 4 = .C)) → (¬ (w 4 = .G)) → False := fun a b c d => by cases eq : w 4 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h7 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .A)) → (¬ (w 6 = .U)) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → False := fun a b c d => by cases eq : w 6 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h8 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 7 = .A)) → (¬ (w 7 = .U)) → (¬ (w 7 = .C)) → (¬ (w 7 = .G)) → False := fun a b c d => by cases eq : w 7 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h12 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 11 = .A)) → (¬ (w 11 = .U)) → (¬ (w 11 = .C)) → (¬ (w 11 = .G)) → False := fun a b c d => by cases eq : w 11 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h13 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 12 = .A)) → (¬ (w 12 = .U)) → (¬ (w 12 = .C)) → (¬ (w 12 = .G)) → False := fun a b c d => by cases eq : w 12 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h14 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 13 = .A)) → (¬ (w 13 = .U)) → (¬ (w 13 = .C)) → (¬ (w 13 = .G)) → False := fun a b c d => by cases eq : w 13 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h16 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (¬ (w 10 = .U)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h17 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (¬ (w 10 = .A)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h18 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (¬ (w 10 = .G)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h19 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (¬ (w 10 = .C)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h20 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (¬ (w 9 = .U)) → False := fun a b => b ((d.1 (edge! 2 9) (by decide) : w 9 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h21 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (¬ (w 9 = .A)) → False := fun a b => b ((d.1 (edge! 2 9) (by decide) : w 9 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h22 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (¬ (w 9 = .G)) → False := fun a b => b ((d.1 (edge! 2 9) (by decide) : w 9 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h23 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (¬ (w 9 = .C)) → False := fun a b => b ((d.1 (edge! 2 9) (by decide) : w 9 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h24 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (¬ (w 5 = .U)) → False := fun a b => b ((d.1 (edge! 3 5) (by decide) : w 5 = (w 3).comp).trans (congrArg Nucleotide.comp a))

private theorem h25 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (¬ (w 5 = .A)) → False := fun a b => b ((d.1 (edge! 3 5) (by decide) : w 5 = (w 3).comp).trans (congrArg Nucleotide.comp a))

private theorem h26 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (¬ (w 5 = .G)) → False := fun a b => b ((d.1 (edge! 3 5) (by decide) : w 5 = (w 3).comp).trans (congrArg Nucleotide.comp a))

private theorem h27 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (¬ (w 5 = .C)) → False := fun a b => b ((d.1 (edge! 3 5) (by decide) : w 5 = (w 3).comp).trans (congrArg Nucleotide.comp a))

private theorem h28 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (¬ (w 8 = .U)) → False := fun a b => b ((d.1 (edge! 6 8) (by decide) : w 8 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h29 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (¬ (w 8 = .A)) → False := fun a b => b ((d.1 (edge! 6 8) (by decide) : w 8 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h30 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (¬ (w 8 = .G)) → False := fun a b => b ((d.1 (edge! 6 8) (by decide) : w 8 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h31 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (¬ (w 8 = .C)) → False := fun a b => b ((d.1 (edge! 6 8) (by decide) : w 8 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h32 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .A) → (¬ (w 14 = .U)) → False := fun a b => b ((d.1 (edge! 11 14) (by decide) : w 14 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h33 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .U) → (¬ (w 14 = .A)) → False := fun a b => b ((d.1 (edge! 11 14) (by decide) : w 14 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h34 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .C) → (¬ (w 14 = .G)) → False := fun a b => b ((d.1 (edge! 11 14) (by decide) : w 14 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h35 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → (¬ (w 14 = .C)) → False := fun a b => b ((d.1 (edge! 11 14) (by decide) : w 14 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h36 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 1 = .U) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h37 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 1 = .A) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h38 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 1 = .G) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h39 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 1 = .C) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h40 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 2 = .U) → (¬ (Compatible (w 0) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h41 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 2 = .A) → (¬ (Compatible (w 0) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h42 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 2 = .G) → (¬ (Compatible (w 0) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h43 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 2 = .C) → (¬ (Compatible (w 0) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h44 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 4 = .U) → (¬ (Compatible (w 0) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h45 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 4 = .A) → (¬ (Compatible (w 0) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h46 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 4 = .G) → (¬ (Compatible (w 0) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h47 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 4 = .C) → (¬ (Compatible (w 0) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h48 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 5 = .U) → (¬ (Compatible (w 0) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h49 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 5 = .A) → (¬ (Compatible (w 0) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h50 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 5 = .G) → (¬ (Compatible (w 0) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h51 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 5 = .C) → (¬ (Compatible (w 0) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h52 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 7 = .U) → (¬ (Compatible (w 0) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h53 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 7 = .A) → (¬ (Compatible (w 0) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h54 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 7 = .G) → (¬ (Compatible (w 0) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h55 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 7 = .C) → (¬ (Compatible (w 0) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h56 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 8 = .U) → (¬ (Compatible (w 0) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h57 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 8 = .A) → (¬ (Compatible (w 0) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h58 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 8 = .G) → (¬ (Compatible (w 0) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h59 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 8 = .C) → (¬ (Compatible (w 0) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h60 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 12 = .U) → (¬ (Compatible (w 0) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h61 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 12 = .A) → (¬ (Compatible (w 0) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h62 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 12 = .G) → (¬ (Compatible (w 0) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h63 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 12 = .C) → (¬ (Compatible (w 0) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h64 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 13 = .U) → (¬ (Compatible (w 0) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h65 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 13 = .A) → (¬ (Compatible (w 0) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h66 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 13 = .G) → (¬ (Compatible (w 0) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h67 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 13 = .C) → (¬ (Compatible (w 0) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h72 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 2 = .U) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h73 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 2 = .A) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h74 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 2 = .G) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h75 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 2 = .C) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h76 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 3 = .U) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h77 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 3 = .A) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h78 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 3 = .G) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h79 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 3 = .C) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h80 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 4 = .U) → (¬ (Compatible (w 1) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h81 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 4 = .A) → (¬ (Compatible (w 1) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h82 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 4 = .G) → (¬ (Compatible (w 1) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h83 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 4 = .C) → (¬ (Compatible (w 1) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h84 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 5 = .U) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h85 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 5 = .A) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h86 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 5 = .G) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h87 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 5 = .C) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h88 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 6 = .U) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h89 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 6 = .A) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h90 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 6 = .G) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h91 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 6 = .C) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h92 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 7 = .U) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h93 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 7 = .A) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h94 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 7 = .G) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h95 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 7 = .C) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h96 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 8 = .U) → (¬ (Compatible (w 1) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h97 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 8 = .A) → (¬ (Compatible (w 1) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h98 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 8 = .G) → (¬ (Compatible (w 1) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h99 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 8 = .C) → (¬ (Compatible (w 1) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h100 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 9 = .U) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h101 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 9 = .A) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h102 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 9 = .G) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h103 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 9 = .C) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h104 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 10 = .U) → (¬ (Compatible (w 1) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h105 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 10 = .A) → (¬ (Compatible (w 1) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h106 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 10 = .G) → (¬ (Compatible (w 1) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h107 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 10 = .C) → (¬ (Compatible (w 1) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h108 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 11 = .U) → (¬ (Compatible (w 1) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h109 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 11 = .A) → (¬ (Compatible (w 1) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h110 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 11 = .G) → (¬ (Compatible (w 1) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h111 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 11 = .C) → (¬ (Compatible (w 1) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h116 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 13 = .U) → (¬ (Compatible (w 1) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h117 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 13 = .A) → (¬ (Compatible (w 1) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h120 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 14 = .U) → (¬ (Compatible (w 1) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h121 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (w 14 = .A) → (¬ (Compatible (w 1) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h122 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 14 = .G) → (¬ (Compatible (w 1) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h123 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 14 = .C) → (¬ (Compatible (w 1) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h124 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (w 3 = .U) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h125 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (w 3 = .A) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h126 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (w 3 = .G) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h127 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (w 3 = .C) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h128 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (w 4 = .U) → (¬ (Compatible (w 2) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h129 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (w 4 = .A) → (¬ (Compatible (w 2) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h130 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (w 4 = .G) → (¬ (Compatible (w 2) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h131 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (w 4 = .C) → (¬ (Compatible (w 2) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h132 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (w 6 = .U) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h133 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (w 6 = .A) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h134 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (w 6 = .G) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h135 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (w 6 = .C) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h136 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (w 7 = .U) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h137 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (w 7 = .A) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h138 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (w 7 = .G) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h139 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (w 7 = .C) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h140 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (w 13 = .U) → (¬ (Compatible (w 2) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h141 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (w 13 = .A) → (¬ (Compatible (w 2) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h142 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (w 13 = .G) → (¬ (Compatible (w 2) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h143 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (w 13 = .C) → (¬ (Compatible (w 2) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h144 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (w 4 = .U) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h145 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 4 = .A) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h146 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 4 = .G) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h147 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 4 = .C) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h148 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (w 7 = .U) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h149 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 7 = .A) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h150 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 7 = .G) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h151 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 7 = .C) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h152 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (w 8 = .U) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h153 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 8 = .A) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h154 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 8 = .G) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h155 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 8 = .C) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h156 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (w 12 = .U) → (¬ (Compatible (w 3) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h157 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 12 = .A) → (¬ (Compatible (w 3) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h158 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 12 = .G) → (¬ (Compatible (w 3) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h159 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 12 = .C) → (¬ (Compatible (w 3) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h160 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .A) → (w 5 = .U) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h161 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (w 5 = .A) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h162 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (w 5 = .G) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h163 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (w 5 = .C) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h164 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .A) → (w 6 = .U) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h165 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (w 6 = .A) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h166 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (w 6 = .G) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h167 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (w 6 = .C) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h172 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .A) → (w 8 = .U) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h173 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (w 8 = .A) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h174 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (w 8 = .G) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h175 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (w 8 = .C) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h176 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .A) → (w 9 = .U) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h177 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (w 9 = .A) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h178 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (w 9 = .G) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h179 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (w 9 = .C) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h180 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .A) → (w 11 = .U) → (¬ (Compatible (w 4) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h181 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (w 11 = .A) → (¬ (Compatible (w 4) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h182 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (w 11 = .G) → (¬ (Compatible (w 4) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h183 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (w 11 = .C) → (¬ (Compatible (w 4) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h184 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .A) → (w 12 = .U) → (¬ (Compatible (w 4) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h185 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (w 12 = .A) → (¬ (Compatible (w 4) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h186 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (w 12 = .G) → (¬ (Compatible (w 4) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h187 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (w 12 = .C) → (¬ (Compatible (w 4) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h188 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (w 6 = .U) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h189 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (w 6 = .A) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h190 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (w 6 = .G) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h191 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → (w 6 = .C) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h192 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (w 7 = .U) → (¬ (Compatible (w 5) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h193 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (w 7 = .A) → (¬ (Compatible (w 5) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h194 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (w 7 = .G) → (¬ (Compatible (w 5) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h195 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → (w 7 = .C) → (¬ (Compatible (w 5) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h196 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (w 9 = .U) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h197 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (w 9 = .A) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h198 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (w 9 = .G) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h199 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → (w 9 = .C) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h200 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (w 11 = .U) → (¬ (Compatible (w 5) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h201 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (w 11 = .A) → (¬ (Compatible (w 5) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h202 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (w 11 = .G) → (¬ (Compatible (w 5) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h203 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .G) → (w 11 = .C) → (¬ (Compatible (w 5) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h204 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (w 7 = .U) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h205 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (w 7 = .A) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h206 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (w 7 = .G) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h207 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (w 7 = .C) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h208 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (w 12 = .U) → (¬ (Compatible (w 6) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h209 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (w 12 = .A) → (¬ (Compatible (w 6) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h210 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (w 12 = .G) → (¬ (Compatible (w 6) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h211 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (w 12 = .C) → (¬ (Compatible (w 6) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h212 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .A) → (w 8 = .U) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h213 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .U) → (w 8 = .A) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h214 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .C) → (w 8 = .G) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h215 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .G) → (w 8 = .C) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h216 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .A) → (w 9 = .U) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h217 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .U) → (w 9 = .A) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h218 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .C) → (w 9 = .G) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h219 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .G) → (w 9 = .C) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h220 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .A) → (w 11 = .U) → (¬ (Compatible (w 7) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h221 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .U) → (w 11 = .A) → (¬ (Compatible (w 7) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h222 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .C) → (w 11 = .G) → (¬ (Compatible (w 7) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h223 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .G) → (w 11 = .C) → (¬ (Compatible (w 7) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h224 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .A) → (w 12 = .U) → (¬ (Compatible (w 7) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h225 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .U) → (w 12 = .A) → (¬ (Compatible (w 7) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h226 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .C) → (w 12 = .G) → (¬ (Compatible (w 7) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h227 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .G) → (w 12 = .C) → (¬ (Compatible (w 7) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h228 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .A) → (w 9 = .U) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h229 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .U) → (w 9 = .A) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h230 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .C) → (w 9 = .G) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h231 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .G) → (w 9 = .C) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h232 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .A) → (w 11 = .U) → (¬ (Compatible (w 8) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h233 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .U) → (w 11 = .A) → (¬ (Compatible (w 8) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h234 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .C) → (w 11 = .G) → (¬ (Compatible (w 8) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h235 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .G) → (w 11 = .C) → (¬ (Compatible (w 8) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h236 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .A) → (w 10 = .U) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h237 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .U) → (w 10 = .A) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h238 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .C) → (w 10 = .G) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h239 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .G) → (w 10 = .C) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h240 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .A) → (w 13 = .U) → (¬ (Compatible (w 9) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h241 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .U) → (w 13 = .A) → (¬ (Compatible (w 9) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h242 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .C) → (w 13 = .G) → (¬ (Compatible (w 9) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h243 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .G) → (w 13 = .C) → (¬ (Compatible (w 9) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h248 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 10 = .A) → (w 12 = .U) → (¬ (Compatible (w 10) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h249 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 10 = .U) → (w 12 = .A) → (¬ (Compatible (w 10) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h250 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 10 = .C) → (w 12 = .G) → (¬ (Compatible (w 10) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h251 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 10 = .G) → (w 12 = .C) → (¬ (Compatible (w 10) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h252 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 10 = .A) → (w 13 = .U) → (¬ (Compatible (w 10) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h253 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 10 = .U) → (w 13 = .A) → (¬ (Compatible (w 10) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h254 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 10 = .C) → (w 13 = .G) → (¬ (Compatible (w 10) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h255 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 10 = .G) → (w 13 = .C) → (¬ (Compatible (w 10) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h256 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .A) → (w 12 = .U) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h257 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .U) → (w 12 = .A) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h258 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .C) → (w 12 = .G) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h259 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → (w 12 = .C) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h260 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .A) → (w 13 = .U) → (¬ (Compatible (w 11) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h261 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .U) → (w 13 = .A) → (¬ (Compatible (w 11) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h262 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .C) → (w 13 = .G) → (¬ (Compatible (w 11) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h263 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → (w 13 = .C) → (¬ (Compatible (w 11) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h264 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .A) → (w 13 = .U) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h265 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .U) → (w 13 = .A) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h266 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .C) → (w 13 = .G) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h267 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .G) → (w 13 = .C) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h268 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .A) → (w 14 = .U) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h269 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .U) → (w 14 = .A) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h270 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .C) → (w 14 = .G) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h271 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .G) → (w 14 = .C) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h272 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .A) → (w 14 = .U) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h273 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .U) → (w 14 = .A) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h274 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .C) → (w 14 = .G) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h275 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .G) → (w 14 = .C) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h276 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 11 = .A) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h277 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 11 = .U) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h278 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 11 = .A) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h279 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 11 = .U) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h280 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 11 = .C) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h281 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 11 = .G) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h282 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 11 = .C) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h283 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 11 = .G) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h284 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 1)) → False := by
  intro z0
  apply RivalList.ban d [edge! 0 1] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h285 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 2)) → (Compatible (w 9) (w 10)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 2, edge! 9 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h286 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 4)) → (Compatible (w 1) (w 3)) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 0 4, edge! 1 3, edge! 9 13, edge! 10 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h287 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 5)) → (Compatible (w 1) (w 4)) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 0 5, edge! 1 4, edge! 9 13, edge! 10 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h288 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 7)) → (Compatible (w 1) (w 6)) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 0 7, edge! 1 6, edge! 9 13, edge! 10 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h289 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 8)) → (Compatible (w 1) (w 7)) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 0 8, edge! 1 7, edge! 9 13, edge! 10 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h290 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 12, edge! 1 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h292 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 13)) → (Compatible (w 1) (w 11)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 13, edge! 1 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h295 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 13, edge! 10 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h302 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 2)) → False := by
  intro z0
  apply RivalList.ban d [edge! 1 2] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h303 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 3)) → (Compatible (w 4) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 3, edge! 4 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h304 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 3)) → (Compatible (w 5) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 3, edge! 5 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h305 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 4)) → (Compatible (w 2) (w 3)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 4, edge! 2 3] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h306 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 4)) → (Compatible (w 5) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 4, edge! 5 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h308 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 5)) → (Compatible (w 2) (w 4)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 5, edge! 2 4] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h309 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 6)) → (Compatible (w 7) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 6, edge! 7 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h310 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 6)) → (Compatible (w 8) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 6, edge! 8 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h311 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 7)) → (Compatible (w 2) (w 6)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 7, edge! 2 6] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h312 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 7)) → (Compatible (w 8) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 7, edge! 8 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h314 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 8)) → (Compatible (w 2) (w 7)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 8, edge! 2 7] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h315 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 9)) → False := by
  intro z0
  apply RivalList.ban d [edge! 1 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h316 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 10)) → False := by
  intro z0
  apply RivalList.ban d [edge! 1 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h319 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 13, edge! 10 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h320 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 14)) → (Compatible (w 2) (w 13)) → (Compatible (w 3) (w 12)) → (Compatible (w 4) (w 11)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 1 14, edge! 2 13, edge! 3 12, edge! 4 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h321 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 14)) → (Compatible (w 2) (w 13)) → (Compatible (w 4) (w 12)) → (Compatible (w 5) (w 11)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 1 14, edge! 2 13, edge! 4 12, edge! 5 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h322 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 14)) → (Compatible (w 2) (w 13)) → (Compatible (w 6) (w 12)) → (Compatible (w 7) (w 11)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 1 14, edge! 2 13, edge! 6 12, edge! 7 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h323 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 14)) → (Compatible (w 2) (w 13)) → (Compatible (w 7) (w 12)) → (Compatible (w 8) (w 11)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 1 14, edge! 2 13, edge! 7 12, edge! 8 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h325 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 14)) → (Compatible (w 10) (w 12)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 14, edge! 10 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h326 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 14)) → (Compatible (w 10) (w 13)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 14, edge! 10 13] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h328 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 2) (w 3)) → (Compatible (w 5) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 3, edge! 5 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h329 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 2) (w 4)) → (Compatible (w 5) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 4, edge! 5 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h331 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 2) (w 6)) → (Compatible (w 8) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 6, edge! 8 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h332 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 2) (w 7)) → (Compatible (w 8) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 7, edge! 8 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h333 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 3) (w 4)) → False := by
  intro z0
  apply RivalList.ban d [edge! 3 4] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h334 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 3) (w 7)) → (Compatible (w 4) (w 6)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 7, edge! 4 6] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h336 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 3) (w 8)) → (Compatible (w 4) (w 6)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 8, edge! 4 6] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h338 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 3) (w 8)) → (Compatible (w 5) (w 6)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 8, edge! 5 6] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h339 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 3) (w 8)) → (Compatible (w 5) (w 7)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 8, edge! 5 7] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h340 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 4) (w 5)) → False := by
  intro z0
  apply RivalList.ban d [edge! 4 5] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h342 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 4) (w 8)) → (Compatible (w 5) (w 6)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 4 8, edge! 5 6] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h343 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 4) (w 8)) → (Compatible (w 5) (w 7)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 4 8, edge! 5 7] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h344 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 6) (w 7)) → False := by
  intro z0
  apply RivalList.ban d [edge! 6 7] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h345 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 7) (w 8)) → False := by
  intro z0
  apply RivalList.ban d [edge! 7 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h346 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 11) (w 12)) → False := by
  intro z0
  apply RivalList.ban d [edge! 11 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h347 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 11) (w 13)) → False := by
  intro z0
  apply RivalList.ban d [edge! 11 13] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h348 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 12) (w 13)) → False := by
  intro z0
  apply RivalList.ban d [edge! 12 13] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h349 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 12) (w 14)) → False := by
  intro z0
  apply RivalList.ban d [edge! 12 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h350 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 13) (w 14)) → False := by
  intro z0
  apply RivalList.ban d [edge! 13 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h352 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → False := by
  intro x0 x1 x2
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h37 d bad z x0 u61
  have u42 : (¬ (w 10 = .U)) := fun z => h104 d bad x0 z u78
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 x2 x1)
  exact h16 d bad u1 u42

private theorem h354 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .C) → (¬ (w 3 = .C)) → (¬ (w 4 = .C)) → (¬ (w 3 = .A)) → (¬ (w 4 = .A)) → (Compatible (w 5) (w 7)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z x5
  have u90 : (¬ (Compatible (w 3) (w 8))) := fun z => h339 d bad z x5
  have u16 : (¬ (w 3 = .G)) := fun z => h155 d bad z x0 u90
  have u20 : (¬ (w 4 = .G)) := fun z => h175 d bad z x0 u95
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad x3 z x1 u16)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad x4 z x2 u20)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  exact h161 d bad u18 u21 u92

private theorem h355 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (¬ (w 0 = .C)) → (Compatible (w 5) (w 7)) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z x2
  have u90 : (¬ (Compatible (w 3) (w 8))) := fun z => h339 d bad z x2
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h329 d bad z x3
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z x3
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h306 d bad z x3
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h304 d bad z x3
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x4
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x4
  have u1 : (¬ (w 0 = .A)) := fun z => h36 d bad z x0 u61
  have u9 : (¬ (w 2 = .A)) := fun z => h73 d bad x0 z u70
  have u37 : (¬ (w 9 = .A)) := fun z => h101 d bad x0 z u77
  have u41 : (¬ (w 10 = .A)) := fun z => h105 d bad x0 z u78
  have u25 : (¬ (w 6 = .A)) := fun z => h89 d bad x0 z u74
  have u17 : (¬ (w 4 = .A)) := fun z => h81 d bad x0 z u72
  have u13 : (¬ (w 3 = .A)) := fun z => h77 d bad x0 z u71
  have u10 : (¬ (w 2 = .U)) := fun z => h21 d bad z u37
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 x1 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h43 d bad u4 z x5
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h135 d bad u12 z u85
  have u19 : (¬ (w 4 = .C)) := fun z => h131 d bad u12 z u84
  have u15 : (¬ (w 3 = .C)) := fun z => h127 d bad u12 z u83
  have u35 : (¬ (w 8 = .C)) := fun z => h354 d bad z u15 u19 u13 u17 x2
  have u28 : (¬ (w 6 = .G)) := fun z => h31 d bad z u35
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad u26 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h153 d bad z u33 u90
  have u18 : (¬ (w 4 = .U)) := fun z => h173 d bad z u33 u95
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad u16 z)
  exact h163 d bad u20 u23 u92

private theorem h356 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .U) → (¬ (w 3 = .C)) → (¬ (w 4 = .C)) → (¬ (w 4 = .U)) → (¬ (w 3 = .U)) → (Compatible (w 5) (w 7)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z x5
  have u90 : (¬ (Compatible (w 3) (w 8))) := fun z => h339 d bad z x5
  have u13 : (¬ (w 3 = .A)) := fun z => h152 d bad z x0 u90
  have u17 : (¬ (w 4 = .A)) := fun z => h172 d bad z x0 u95
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 x4 x1 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 x3 x2 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad u16 z)
  exact h163 d bad u20 u23 u92

private theorem h357 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (¬ (w 0 = .C)) → (Compatible (w 5) (w 7)) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z x2
  have u90 : (¬ (Compatible (w 3) (w 8))) := fun z => h339 d bad z x2
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h329 d bad z x3
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z x3
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h306 d bad z x3
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h304 d bad z x3
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x4
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x4
  have u10 : (¬ (w 2 = .U)) := fun z => h72 d bad x0 z u70
  have u14 : (¬ (w 3 = .U)) := fun z => h76 d bad x0 z u71
  have u18 : (¬ (w 4 = .U)) := fun z => h80 d bad x0 z u72
  have u26 : (¬ (w 6 = .U)) := fun z => h88 d bad x0 z u74
  have u38 : (¬ (w 9 = .U)) := fun z => h100 d bad x0 z u77
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h352 d bad x0 z x1)
  have u9 : (¬ (w 2 = .A)) := fun z => h20 d bad z u38
  have u11 : (¬ (w 2 = .C)) := fun z => h43 d bad u4 z x5
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h135 d bad u12 z u85
  have u19 : (¬ (w 4 = .C)) := fun z => h131 d bad u12 z u84
  have u15 : (¬ (w 3 = .C)) := fun z => h127 d bad u12 z u83
  have u34 : (¬ (w 8 = .U)) := fun z => h356 d bad z u15 u19 u18 u14 x2
  have u25 : (¬ (w 6 = .A)) := fun z => h28 d bad z u34
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 u27 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad u28 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h155 d bad z u35 u90
  have u20 : (¬ (w 4 = .G)) := fun z => h175 d bad z u35 u95
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 u19 u20)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  exact h160 d bad u17 u22 u92

private theorem h358 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .A) → (¬ (w 2 = .G)) → (¬ (w 3 = .C)) → (¬ (w 6 = .C)) → (¬ (w 2 = .C)) → (Compatible (w 5) (w 7)) → (¬ (Compatible (w 2) (w 4))) → (¬ (Compatible (w 2) (w 6))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z x5
  have u90 : (¬ (Compatible (w 3) (w 8))) := fun z => h339 d bad z x5
  have u10 : (¬ (w 2 = .U)) := fun z => h129 d bad z x0 x6
  have u14 : (¬ (w 3 = .U)) := fun z => h145 d bad z x0 u88
  have u22 : (¬ (w 5 = .U)) := fun z => h160 d bad x0 z u92
  have u34 : (¬ (w 8 = .U)) := fun z => h172 d bad x0 z u95
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x4 x1)
  have u13 : (¬ (w 3 = .A)) := fun z => h24 d bad z u22
  have u25 : (¬ (w 6 = .A)) := fun z => h28 d bad z u34
  have u26 : (¬ (w 6 = .U)) := fun z => h132 d bad u9 z x7
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 x2 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 x3 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h155 d bad u16 z u90
  exact h31 d bad u28 u35

private theorem h359 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (¬ (w 2 = .G)) → (¬ (w 4 = .C)) → (¬ (w 3 = .C)) → (¬ (w 6 = .C)) → (¬ (w 2 = .C)) → (Compatible (w 5) (w 7)) → (¬ (Compatible (w 2) (w 4))) → (¬ (Compatible (w 2) (w 6))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u17 : (¬ (w 4 = .A)) := fun z => h358 d bad z x1 x3 x4 x5 x6 x7 x8
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z x6
  have u9 : (¬ (w 2 = .A)) := fun z => h128 d bad z x0 x7
  have u13 : (¬ (w 3 = .A)) := fun z => h144 d bad z x0 u88
  have u33 : (¬ (w 8 = .A)) := fun z => h173 d bad x0 z u95
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x5 x1)
  have u35 : (¬ (w 8 = .C)) := fun z => h354 d bad z x3 x2 u13 u17 x6
  have u26 : (¬ (w 6 = .U)) := fun z => h29 d bad z u33
  have u25 : (¬ (w 6 = .A)) := fun z => h133 d bad u10 z x8
  have u28 : (¬ (w 6 = .G)) := fun z => h31 d bad z u35
  exact h7 d bad u25 u26 x4 u28

private theorem h360 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (¬ (w 6 = .G)) → (¬ (w 2 = .G)) → (¬ (w 6 = .C)) → (¬ (w 2 = .C)) → (¬ (Compatible (w 3) (w 8))) → (¬ (Compatible (w 2) (w 3))) → (¬ (Compatible (w 2) (w 6))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u9 : (¬ (w 2 = .A)) := fun z => h124 d bad z x0 x6
  have u33 : (¬ (w 8 = .A)) := fun z => h153 d bad x0 z x5
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x4 x2)
  have u26 : (¬ (w 6 = .U)) := fun z => h29 d bad z u33
  have u25 : (¬ (w 6 = .A)) := fun z => h133 d bad u10 z x7
  exact h7 d bad u25 u26 x3 x1

private theorem h361 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (Compatible (w 5) (w 7)) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z x1
  have u90 : (¬ (Compatible (w 3) (w 8))) := fun z => h339 d bad z x1
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h329 d bad z x2
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z x2
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h306 d bad z x2
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h304 d bad z x2
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x3
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x3
  have u11 : (¬ (w 2 = .C)) := fun z => h75 d bad x0 z u70
  have u39 : (¬ (w 9 = .C)) := fun z => h103 d bad x0 z u77
  have u27 : (¬ (w 6 = .C)) := fun z => h91 d bad x0 z u74
  have u15 : (¬ (w 3 = .C)) := fun z => h79 d bad x0 z u71
  have u19 : (¬ (w 4 = .C)) := fun z => h83 d bad x0 z u72
  have u12 : (¬ (w 2 = .G)) := fun z => h23 d bad z u39
  have u17 : (¬ (w 4 = .A)) := fun z => h358 d bad z u12 u15 u27 u11 x1 u84 u85
  have u18 : (¬ (w 4 = .U)) := fun z => h359 d bad z u12 u19 u15 u27 u11 x1 u84 u85
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h163 d bad u20 z u92
  have u35 : (¬ (w 8 = .C)) := fun z => h175 d bad u20 z u95
  have u16 : (¬ (w 3 = .G)) := fun z => h27 d bad z u23
  have u28 : (¬ (w 6 = .G)) := fun z => h31 d bad z u35
  have u14 : (¬ (w 3 = .U)) := fun z => h360 d bad z u28 u12 u27 u11 u90 u83 u85
  have u34 : (¬ (w 8 = .U)) := fun z => h356 d bad z u15 u19 u18 u14 x1
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u25 : (¬ (w 6 = .A)) := fun z => h28 d bad z u34
  have u10 : (¬ (w 2 = .U)) := fun z => h125 d bad z u13 u83
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  exact h132 d bad u9 u26 u85

private theorem h362 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (¬ (w 2 = .G)) → (¬ (w 2 = .U)) → (¬ (w 1 = .U)) → (¬ (w 1 = .G)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x5
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x5
  have u5 : (¬ (w 1 = .A)) := fun z => h88 d bad z x0 u74
  have u9 : (¬ (w 2 = .A)) := fun z => h132 d bad z x0 u85
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 x3 z x4)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x2 z x1)
  have u40 : (¬ (w 9 = .G)) := fun z => h102 d bad u7 z u77
  exact h22 d bad u11 u40

private theorem h363 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (¬ (w 2 = .G)) → (w 3 = .A) → (¬ (w 1 = .G)) → (Compatible (w 5) (w 9)) → False := by
  intro x0 x1 x2 x3 x4
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z x4
  have u10 : (¬ (w 2 = .U)) := fun z => h125 d bad z x2 u83
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h304 d bad z x4
  have u6 : (¬ (w 1 = .U)) := fun z => h77 d bad z x2 u71
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h329 d bad z x4
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h306 d bad z x4
  have u7 : (¬ (w 1 = .C)) := fun z => h82 d bad z x0 u72
  have u11 : (¬ (w 2 = .C)) := fun z => h130 d bad z x0 u84
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 x3)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x1)
  have u38 : (¬ (w 9 = .U)) := fun z => h100 d bad u5 z u77
  exact h20 d bad u9 u38

private theorem h364 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .G)) → (w 3 = .A) → (Compatible (w 5) (w 7)) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u90 : (¬ (Compatible (w 3) (w 8))) := fun z => h339 d bad z x2
  have u34 : (¬ (w 8 = .U)) := fun z => h152 d bad x1 z u90
  have u25 : (¬ (w 6 = .A)) := fun z => h28 d bad z u34
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad x1 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h160 d bad z u22 u92
  have u18 : (¬ (w 4 = .U)) := fun z => h144 d bad x1 z u88
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z x3
  have u10 : (¬ (w 2 = .U)) := fun z => h125 d bad z x1 u83
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h304 d bad z x3
  have u6 : (¬ (w 1 = .U)) := fun z => h77 d bad z x1 u71
  have u8 : (¬ (w 1 = .G)) := fun z => h361 d bad z x2 x3 x4
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z x2
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x4
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x4
  have u26 : (¬ (w 6 = .U)) := fun z => h362 d bad z x0 u10 u6 u8 x4
  have u20 : (¬ (w 4 = .G)) := fun z => h363 d bad z x0 x1 u8 x3
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d bad u17 u18 z u20)
  have u36 : (¬ (w 8 = .G)) := fun z => h174 d bad u19 z u95
  have u27 : (¬ (w 6 = .C)) := fun z => h30 d bad z u36
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 u27 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h90 d bad z u28 u74
  have u11 : (¬ (w 2 = .C)) := fun z => h134 d bad z u28 u85
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x0)
  have u38 : (¬ (w 9 = .U)) := fun z => h100 d bad u5 z u77
  exact h20 d bad u9 u38

private theorem h365 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (Compatible (w 5) (w 7)) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → False := by
  intro x0 x1 x2 x3 x4
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h361 d bad z x1 x2 x3
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h304 d bad z x2
  have u6 : (¬ (w 1 = .U)) := fun z => h77 d bad z x0 u71
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h364 d bad z x0 x1 x2 x3)
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z u12 x4
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z u12 u70
  have u5 : (¬ (w 1 = .A)) := fun z => h357 d bad z u3 x1 x2 x3 x4
  exact h2 d bad u5 u6 u7 u8

private theorem h366 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (Compatible (w 5) (w 7)) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → False := by
  intro x0 x1 x2 x3 x4
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h361 d bad z x1 x2 x3
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z x0 x4
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x0 u70
  have u6 : (¬ (w 1 = .U)) := fun z => h355 d bad z u3 x1 x2 x3 x4
  have u5 : (¬ (w 1 = .A)) := fun z => h357 d bad z u3 x1 x2 x3 x4
  exact h2 d bad u5 u6 u7 u8

private theorem h367 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (¬ (w 3 = .C)) → (¬ (w 2 = .G)) → (¬ (w 3 = .A)) → (¬ (Compatible (w 4) (w 8))) → (¬ (Compatible (w 3) (w 8))) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z x6
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h306 d bad z x6
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h304 d bad z x6
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x7
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x7
  have u16 : (¬ (w 3 = .G)) := fun z => h78 d bad x0 z u71
  have u20 : (¬ (w 4 = .G)) := fun z => h82 d bad x0 z u72
  have u28 : (¬ (w 6 = .G)) := fun z => h90 d bad x0 z u74
  have u40 : (¬ (w 9 = .G)) := fun z => h102 d bad x0 z u77
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad x3 z x1 u16)
  have u11 : (¬ (w 2 = .C)) := fun z => h22 d bad z u40
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h145 d bad u14 z u88
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h360 d bad u14 u28 x2 z u11 x5 u83 u85)
  have u18 : (¬ (w 4 = .U)) := fun z => h161 d bad z u21 u92
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d bad u17 u18 z u20)
  exact h174 d bad u19 u36 x4

private theorem h368 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (¬ (w 3 = .C)) → (¬ (w 2 = .G)) → (¬ (w 3 = .A)) → (¬ (Compatible (w 4) (w 8))) → (¬ (Compatible (w 3) (w 8))) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h329 d bad z x6
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z x6
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h306 d bad z x6
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x7
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x7
  have u9 : (¬ (w 2 = .A)) := fun z => h73 d bad x0 z u70
  have u37 : (¬ (w 9 = .A)) := fun z => h101 d bad x0 z u77
  have u25 : (¬ (w 6 = .A)) := fun z => h89 d bad x0 z u74
  have u17 : (¬ (w 4 = .A)) := fun z => h81 d bad x0 z u72
  have u10 : (¬ (w 2 = .U)) := fun z => h21 d bad z u37
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z x2)
  have u16 : (¬ (w 3 = .G)) := fun z => h126 d bad u11 z u83
  have u20 : (¬ (w 4 = .G)) := fun z => h130 d bad u11 z u84
  have u28 : (¬ (w 6 = .G)) := fun z => h134 d bad u11 z u85
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad x3 z x1 u16)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h153 d bad u14 z x5
  have u18 : (¬ (w 4 = .U)) := fun z => h161 d bad z u21 u92
  have u26 : (¬ (w 6 = .U)) := fun z => h29 d bad z u33
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d bad u17 u18 z u20)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 u26 z u28)
  have u36 : (¬ (w 8 = .G)) := fun z => h174 d bad u19 z x4
  exact h30 d bad u27 u36

private theorem h369 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .C)) → (¬ (w 2 = .G)) → (¬ (w 3 = .A)) → (¬ (w 1 = .G)) → (¬ (Compatible (w 4) (w 8))) → (¬ (Compatible (w 3) (w 8))) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z x6
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h304 d bad z x6
  have u7 : (¬ (w 1 = .C)) := fun z => h367 d bad z x0 x1 x2 x4 x5 x6 x7
  have u6 : (¬ (w 1 = .U)) := fun z => h368 d bad z x0 x1 x2 x4 x5 x6 x7
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 x3)
  have u10 : (¬ (w 2 = .U)) := fun z => h72 d bad u5 z u70
  have u14 : (¬ (w 3 = .U)) := fun z => h76 d bad u5 z u71
  have u38 : (¬ (w 9 = .U)) := fun z => h100 d bad u5 z u77
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad x2 u14 x0 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h20 d bad z u38
  have u11 : (¬ (w 2 = .C)) := fun z => h126 d bad z u16 u83
  exact h3 d bad u9 u10 u11 x1

private theorem h370 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (¬ (w 6 = .C)) → (¬ (w 4 = .C)) → (¬ (w 4 = .G)) → (¬ (w 2 = .G)) → (¬ (Compatible (w 4) (w 8))) → (¬ (Compatible (w 1) (w 4))) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x7
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x7
  have u10 : (¬ (w 2 = .U)) := fun z => h72 d bad x0 z u70
  have u18 : (¬ (w 4 = .U)) := fun z => h80 d bad x0 z x6
  have u26 : (¬ (w 6 = .U)) := fun z => h88 d bad x0 z u74
  have u38 : (¬ (w 9 = .U)) := fun z => h100 d bad x0 z u77
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 x2 x3)
  have u9 : (¬ (w 2 = .A)) := fun z => h20 d bad z u38
  have u34 : (¬ (w 8 = .U)) := fun z => h172 d bad u17 z x5
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z x4)
  have u25 : (¬ (w 6 = .A)) := fun z => h28 d bad z u34
  have u28 : (¬ (w 6 = .G)) := fun z => h134 d bad u11 z u85
  exact h7 d bad u25 u26 x1 u28

private theorem h371 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (¬ (w 1 = .A)) → (¬ (w 6 = .C)) → (¬ (w 4 = .C)) → (¬ (w 4 = .G)) → (¬ (w 1 = .G)) → (¬ (Compatible (w 4) (w 8))) → (¬ (Compatible (w 1) (w 4))) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x8
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x8
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad x0 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h134 d bad x0 z u85
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad x1 z u7 x5)
  have u25 : (¬ (w 6 = .A)) := fun z => h89 d bad u6 z u74
  have u17 : (¬ (w 4 = .A)) := fun z => h81 d bad u6 z x7
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x2 u28)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z x3 x4)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad u26 z)
  exact h173 d bad u18 u33 x6

private theorem h372 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (¬ (w 2 = .C)) → (¬ (w 1 = .A)) → (¬ (w 6 = .C)) → (¬ (w 2 = .G)) → (¬ (w 1 = .G)) → (¬ (Compatible (w 4) (w 8))) → (¬ (Compatible (w 2) (w 4))) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x8
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x8
  have u9 : (¬ (w 2 = .A)) := fun z => h128 d bad z x0 x7
  have u33 : (¬ (w 8 = .A)) := fun z => h173 d bad x0 z x6
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x1 x4)
  have u26 : (¬ (w 6 = .U)) := fun z => h29 d bad z u33
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad u10 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h133 d bad u10 z u85
  have u6 : (¬ (w 1 = .U)) := fun z => h101 d bad z u37 u77
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 x3 z)
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad x2 u6 z x5)
  exact h90 d bad u7 u28 u74

private theorem h373 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 5) (w 7)) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → False := by
  intro x0 x1 x2 x3
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h329 d bad z x1
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h306 d bad z x1
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x2
  have u90 : (¬ (Compatible (w 3) (w 8))) := fun z => h339 d bad z x0
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z x0
  have u8 : (¬ (w 1 = .G)) := fun z => h361 d bad z x0 x1 x2
  have u13 : (¬ (w 3 = .A)) := fun z => h365 d bad z x0 x1 x2 x3
  have u12 : (¬ (w 2 = .G)) := fun z => h366 d bad z x0 x1 x2 x3
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h369 d bad z u12 u13 u8 u95 u90 x1 x2)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad u15 z u88
  have u36 : (¬ (w 8 = .G)) := fun z => h154 d bad u15 z u90
  have u19 : (¬ (w 4 = .C)) := fun z => h162 d bad z u24 u92
  have u27 : (¬ (w 6 = .C)) := fun z => h30 d bad z u36
  have u5 : (¬ (w 1 = .A)) := fun z => h370 d bad z u27 u19 u20 u12 u95 u72 x2
  have u11 : (¬ (w 2 = .C)) := fun z => h371 d bad z u5 u27 u19 u20 u8 u95 u72 x2
  have u18 : (¬ (w 4 = .U)) := fun z => h372 d bad z u11 u5 u27 u12 u8 u95 u84 x2
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 u19 u20)
  have u6 : (¬ (w 1 = .U)) := fun z => h81 d bad z u17 u72
  have u10 : (¬ (w 2 = .U)) := fun z => h129 d bad z u17 u84
  have u34 : (¬ (w 8 = .U)) := fun z => h172 d bad u17 z u95
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u26 : (¬ (w 6 = .U)) := fun z => h362 d bad z u12 u10 u6 u8 x2
  have u25 : (¬ (w 6 = .A)) := fun z => h28 d bad z u34
  have u28 : (¬ (w 6 = .G)) := fun z => h90 d bad u7 z u74
  exact h7 d bad u25 u26 u27 u28

private theorem h374 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (¬ (w 3 = .A)) → (¬ (w 3 = .U)) → (¬ (w 1 = .U)) → (¬ (w 1 = .A)) → (¬ (Compatible (w 1) (w 3))) → (¬ (Compatible (w 1) (w 6))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h91 d bad z x0 x6
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad x4 x3 z u8)
  have u16 : (¬ (w 3 = .G)) := fun z => h78 d bad u7 z x5
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad x1 x2 z u16)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad u15 z)
  have u90 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h154 d bad u15 u36 z)
  have u99 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h191 d bad u24 x0 z)
  exact h338 d bad u90 u99

private theorem h375 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .A) → (¬ (Compatible (w 4) (w 8))) → (¬ (w 2 = .C)) → (¬ (w 1 = .A)) → (¬ (w 2 = .G)) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h329 d bad z x5
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h306 d bad z x5
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h304 d bad z x5
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x6
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x6
  have u6 : (¬ (w 1 = .U)) := fun z => h81 d bad z x0 u72
  have u10 : (¬ (w 2 = .U)) := fun z => h129 d bad z x0 u84
  have u14 : (¬ (w 3 = .U)) := fun z => h145 d bad z x0 u88
  have u22 : (¬ (w 5 = .U)) := fun z => h160 d bad x0 z u92
  have u34 : (¬ (w 8 = .U)) := fun z => h172 d bad x0 z x1
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x2 x4)
  have u13 : (¬ (w 3 = .A)) := fun z => h24 d bad z u22
  have u25 : (¬ (w 6 = .A)) := fun z => h28 d bad z u34
  have u26 : (¬ (w 6 = .U)) := fun z => h132 d bad u9 z u85
  have u27 : (¬ (w 6 = .C)) := fun z => h374 d bad z u13 u14 u6 x3 u71 u74
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 u27 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad u28 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h90 d bad z u28 u74
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad x3 u6 u7 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h79 d bad u8 z u71
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad u16 z)
  have u90 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h155 d bad u16 u35 z)
  have u99 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h190 d bad u23 u28 z)
  exact h338 d bad u90 u99

private theorem h376 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (¬ (Compatible (w 4) (w 8))) → (¬ (w 2 = .C)) → (¬ (w 1 = .A)) → (¬ (w 2 = .G)) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h329 d bad z x5
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h304 d bad z x5
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x6
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x6
  have u9 : (¬ (w 2 = .A)) := fun z => h128 d bad z x0 u84
  have u13 : (¬ (w 3 = .A)) := fun z => h144 d bad z x0 u88
  have u21 : (¬ (w 5 = .A)) := fun z => h161 d bad x0 z u92
  have u33 : (¬ (w 8 = .A)) := fun z => h173 d bad x0 z x1
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x2 x4)
  have u14 : (¬ (w 3 = .U)) := fun z => h25 d bad z u21
  have u26 : (¬ (w 6 = .U)) := fun z => h29 d bad z u33
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad u10 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h133 d bad u10 z u85
  have u6 : (¬ (w 1 = .U)) := fun z => h101 d bad z u37 u77
  have u27 : (¬ (w 6 = .C)) := fun z => h374 d bad z u13 u14 u6 x3 u71 u74
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h372 d bad x0 x2 x3 u27 x4 z x1 u84 x6)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 u27 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h79 d bad u8 z u71
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad u28 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad u16 z)
  have u90 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h155 d bad u16 u35 z)
  have u99 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h190 d bad u23 u28 z)
  exact h338 d bad u90 u99

private theorem h377 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (w 4 = .C) → (¬ (Compatible (w 4) (w 8))) → (¬ (w 1 = .A)) → (¬ (w 2 = .G)) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h162 d bad x1 z u92
  have u15 : (¬ (w 3 = .C)) := fun z => h26 d bad z u24
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h306 d bad z x5
  have u8 : (¬ (w 1 = .G)) := fun z => h83 d bad z x1 u72
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h304 d bad z x5
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x6
  have u7 : (¬ (w 1 = .C)) := fun z => h90 d bad z x0 u74
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h166 d bad x1 x0 z)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad x3 z u7 u8)
  have u90 : (¬ (Compatible (w 3) (w 8))) := fun z => h336 d bad z u93
  have u13 : (¬ (w 3 = .A)) := fun z => h77 d bad u6 z u71
  exact h368 d bad u6 u15 x4 u13 x2 u90 x5 x6

private theorem h378 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h73 d bad x0 z u70
  have u37 : (¬ (w 9 = .A)) := fun z => h101 d bad x0 z u77
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x1 x2)
  exact h21 d bad u10 u37

private theorem h379 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (¬ (w 6 = .G)) → (¬ (w 6 = .C)) → (¬ (w 3 = .C)) → (¬ (w 3 = .G)) → (¬ (w 1 = .G)) → (¬ (Compatible (w 4) (w 8))) → (¬ (w 2 = .G)) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z x8
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x9
  have u25 : (¬ (w 6 = .A)) := fun z => h133 d bad x0 z u85
  have u13 : (¬ (w 3 = .A)) := fun z => h125 d bad x0 z u83
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x2 x1)
  have u90 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h369 d bad x3 x7 u13 x5 x6 z x8 x9)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z x3 x4)
  have u99 : (¬ (Compatible (w 5) (w 6))) := fun z => h338 d bad u90 z
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  exact h188 d bad u21 u26 u99

private theorem h380 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (¬ (Compatible (w 4) (w 8))) → (¬ (w 2 = .C)) → (¬ (w 1 = .A)) → (¬ (w 2 = .G)) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z x2 x4
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z x5
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h306 d bad z x5
  have u8 : (¬ (w 1 = .G)) := fun z => h83 d bad z x0 u72
  have u16 : (¬ (w 3 = .G)) := fun z => h147 d bad z x0 u88
  have u24 : (¬ (w 5 = .G)) := fun z => h162 d bad x0 z u92
  have u36 : (¬ (w 8 = .G)) := fun z => h174 d bad x0 z x1
  have u15 : (¬ (w 3 = .C)) := fun z => h26 d bad z u24
  have u27 : (¬ (w 6 = .C)) := fun z => h30 d bad z u36
  have u28 : (¬ (w 6 = .G)) := fun z => h377 d bad z x0 x1 x3 x4 x5 x6
  have u10 : (¬ (w 2 = .U)) := fun z => h379 d bad z u28 u27 u15 u16 u8 x1 x4 x5 x6
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x2 x4)
  have u26 : (¬ (w 6 = .U)) := fun z => h362 d bad z x4 u10 u6 u8 x6
  have u14 : (¬ (w 3 = .U)) := fun z => h124 d bad u9 z u83
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h28 d bad u25 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  have u90 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h152 d bad u13 u34 z)
  have u99 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h189 d bad u22 u25 z)
  exact h338 d bad u90 u99

private theorem h381 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (¬ (Compatible (w 2) (w 3))) → (¬ (Compatible (w 2) (w 6))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u14 : (¬ (w 3 = .U)) := fun z => h124 d bad x0 z x5
  have u26 : (¬ (w 6 = .U)) := fun z => h132 d bad x0 z x6
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 x4 x3)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x1 x2)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h28 d bad u25 z)
  have u99 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h189 d bad u22 u25 z)
  have u90 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h152 d bad u13 u34 z)
  exact h338 d bad u90 u99

private theorem h382 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 4) (w 8))) → (¬ (w 2 = .C)) → (¬ (w 1 = .A)) → (¬ (w 2 = .G)) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z x1 x3
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z x4
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h306 d bad z x4
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x5
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x5
  have u17 : (¬ (w 4 = .A)) := fun z => h375 d bad z x0 x1 x2 x3 x4 x5
  have u18 : (¬ (w 4 = .U)) := fun z => h376 d bad z x0 x1 x2 x3 x4 x5
  have u19 : (¬ (w 4 = .C)) := fun z => h380 d bad z x0 x1 x2 x3 x4 x5
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h82 d bad z u20 u72
  have u15 : (¬ (w 3 = .C)) := fun z => h146 d bad z u20 u88
  have u23 : (¬ (w 5 = .C)) := fun z => h163 d bad u20 z u92
  have u35 : (¬ (w 8 = .C)) := fun z => h175 d bad u20 z x0
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad x2 u6 u7 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h27 d bad z u23
  have u28 : (¬ (w 6 = .G)) := fun z => h31 d bad z u35
  have u27 : (¬ (w 6 = .C)) := fun z => h91 d bad u8 z u74
  have u9 : (¬ (w 2 = .A)) := fun z => h381 d bad z u27 u28 u16 u15 u83 u85
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x1 x3)
  have u25 : (¬ (w 6 = .A)) := fun z => h133 d bad u10 z u85
  have u13 : (¬ (w 3 = .A)) := fun z => h125 d bad u10 z u83
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u90 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h360 d bad u14 u28 x3 u27 x1 z u83 u85)
  have u99 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h188 d bad u21 u26 z)
  exact h338 d bad u90 u99

private theorem h383 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (¬ (w 6 = .G)) → (¬ (w 3 = .A)) → (¬ (w 7 = .A)) → (¬ (w 6 = .A)) → (¬ (Compatible (w 5) (w 6))) → (¬ (Compatible (w 5) (w 7))) → (¬ (Compatible (w 1) (w 3))) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x8
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x8
  have u27 : (¬ (w 6 = .C)) := fun z => h91 d bad x0 z u74
  have u31 : (¬ (w 7 = .C)) := fun z => h95 d bad x0 z u75
  have u15 : (¬ (w 3 = .C)) := fun z => h79 d bad x0 z x7
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad x4 z u27 x1)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad u26 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h188 d bad z u26 x5
  have u30 : (¬ (w 7 = .U)) := fun z => h213 d bad z u33 u105
  have u14 : (¬ (w 3 = .U)) := fun z => h25 d bad z u21
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad x3 u30 u31 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad x2 u14 u15 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h194 d bad z u32 x6
  exact h27 d bad u16 u23

private theorem h384 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .A) → (¬ (w 7 = .G)) → (¬ (w 6 = .G)) → (¬ (w 7 = .A)) → (¬ (w 6 = .A)) → (¬ (Compatible (w 5) (w 6))) → (¬ (Compatible (w 5) (w 7))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u30 : (¬ (w 7 = .U)) := fun z => h192 d bad x0 z x6
  have u26 : (¬ (w 6 = .U)) := fun z => h188 d bad x0 z x5
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad x3 u30 z x1)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad x4 u26 z x2)
  have u36 : (¬ (w 8 = .G)) := fun z => h214 d bad u31 z u105
  exact h30 d bad u27 u36

private theorem h385 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (¬ (w 3 = .A)) → (¬ (w 7 = .A)) → (¬ (w 6 = .A)) → (¬ (Compatible (w 5) (w 6))) → (¬ (w 1 = .U)) → (¬ (w 1 = .A)) → (¬ (Compatible (w 5) (w 7))) → (¬ (Compatible (w 1) (w 3))) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x9
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x9
  have u8 : (¬ (w 1 = .G)) := fun z => h383 d bad z x0 x1 x2 x3 x4 x7 x8 x9
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad x6 x5 z u8)
  have u16 : (¬ (w 3 = .G)) := fun z => h78 d bad u7 z x8
  have u32 : (¬ (w 7 = .G)) := fun z => h94 d bad u7 z u75
  have u21 : (¬ (w 5 = .A)) := fun z => h384 d bad z u32 x0 x2 x3 x4 x7
  have u14 : (¬ (w 3 = .U)) := fun z => h25 d bad z u21
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad x1 u14 z u16)
  have u27 : (¬ (w 6 = .C)) := fun z => h374 d bad z x1 u14 x5 x6 x8 u74
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad u15 z)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad x3 z u27 x0)
  have u31 : (¬ (w 7 = .C)) := fun z => h195 d bad u24 z x7
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad u26 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad x2 z u31 u32)
  exact h213 d bad u30 u33 u105

private theorem h386 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (¬ (Compatible (w 5) (w 6))) → (¬ (w 1 = .U)) → (¬ (w 1 = .A)) → (¬ (Compatible (w 5) (w 7))) → (¬ (Compatible (w 2) (w 3))) → (¬ (Compatible (w 1) (w 3))) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h332 d bad z x7
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x7
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x7
  have u25 : (¬ (w 6 = .A)) := fun z => h133 d bad x0 z u85
  have u29 : (¬ (w 7 = .A)) := fun z => h137 d bad x0 z u86
  have u13 : (¬ (w 3 = .A)) := fun z => h125 d bad x0 z x5
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h385 d bad z u13 u29 u25 x1 x2 x3 x4 x6 x7)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad u28 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h90 d bad z u28 u74
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad u28 z u103
  have u23 : (¬ (w 5 = .C)) := fun z => h190 d bad z u28 x1
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad x3 x2 u7 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u16 : (¬ (w 3 = .G)) := fun z => h27 d bad z u23
  have u15 : (¬ (w 3 = .C)) := fun z => h79 d bad u8 z x6
  have u21 : (¬ (w 5 = .A)) := fun z => h192 d bad z u30 x4
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  exact h25 d bad u14 u21

private theorem h387 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (¬ (w 7 = .U)) → (¬ (w 3 = .U)) → (¬ (Compatible (w 5) (w 6))) → (¬ (w 1 = .U)) → (¬ (w 1 = .A)) → (¬ (Compatible (w 5) (w 7))) → (¬ (Compatible (w 1) (w 3))) → (¬ (Compatible (w 1) (w 6))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h90 d bad z x0 x8
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x0 z u103
  have u23 : (¬ (w 5 = .C)) := fun z => h190 d bad z x0 x3
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad x5 x4 u7 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h27 d bad z u23
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z x1 u31 u32)
  have u15 : (¬ (w 3 = .C)) := fun z => h79 d bad u8 z x7
  have u22 : (¬ (w 5 = .U)) := fun z => h193 d bad z u29 x6
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x2 u15 u16)
  exact h24 d bad u13 u22

private theorem h388 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .A) → (¬ (w 6 = .G)) → (¬ (w 6 = .U)) → (¬ (w 3 = .U)) → (¬ (w 1 = .U)) → (¬ (w 1 = .A)) → (¬ (Compatible (w 5) (w 7))) → (¬ (Compatible (w 1) (w 3))) → (¬ (Compatible (w 1) (w 6))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h193 d bad z x0 x6
  have u34 : (¬ (w 8 = .U)) := fun z => h212 d bad x0 z u105
  have u13 : (¬ (w 3 = .A)) := fun z => h24 d bad z u22
  have u25 : (¬ (w 6 = .A)) := fun z => h28 d bad z u34
  have u27 : (¬ (w 6 = .C)) := fun z => h374 d bad z u13 x3 x4 x5 x7 x8
  exact h7 d bad u25 x2 u27 x1

private theorem h389 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .C) → (¬ (w 6 = .G)) → (w 2 = .A) → (¬ (w 1 = .U)) → (¬ (w 1 = .A)) → (¬ (Compatible (w 5) (w 7))) → (¬ (Compatible (w 2) (w 3))) → (¬ (Compatible (w 1) (w 3))) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x8
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x8
  have u8 : (¬ (w 1 = .G)) := fun z => h95 d bad z x0 u75
  have u24 : (¬ (w 5 = .G)) := fun z => h195 d bad z x0 x5
  have u36 : (¬ (w 8 = .G)) := fun z => h214 d bad x0 z u105
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad x4 x3 z u8)
  have u15 : (¬ (w 3 = .C)) := fun z => h26 d bad z u24
  have u27 : (¬ (w 6 = .C)) := fun z => h30 d bad z u36
  have u16 : (¬ (w 3 = .G)) := fun z => h78 d bad u7 z x7
  exact h381 d bad x2 u27 x1 u16 u15 x6 u85

private theorem h390 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .C)) → (¬ (w 1 = .A)) → (¬ (w 2 = .G)) → (¬ (Compatible (w 5) (w 7))) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z x4
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h304 d bad z x4
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h332 d bad z x5
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x5
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x5
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x5
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z x0 x2
  have u95 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h382 d bad z x0 x1 x2 x4 x5)
  have u99 : (¬ (Compatible (w 5) (w 6))) := fun z => h342 d bad u95 z
  have u10 : (¬ (w 2 = .U)) := fun z => h386 d bad z u99 u6 x1 x3 u83 u71 x5
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x0 x2)
  have u14 : (¬ (w 3 = .U)) := fun z => h124 d bad u9 z u83
  have u26 : (¬ (w 6 = .U)) := fun z => h132 d bad u9 z u85
  have u30 : (¬ (w 7 = .U)) := fun z => h136 d bad u9 z u86
  have u28 : (¬ (w 6 = .G)) := fun z => h387 d bad z u30 u14 u99 u6 x1 x3 u71 u74
  have u29 : (¬ (w 7 = .A)) := fun z => h388 d bad z u28 u26 u14 u6 x1 x3 u71 u74
  have u31 : (¬ (w 7 = .C)) := fun z => h389 d bad z u28 u9 u6 x1 x3 u83 u71 x5
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 u31 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h94 d bad z u32 u75
  have u23 : (¬ (w 5 = .C)) := fun z => h194 d bad z u32 x3
  have u27 : (¬ (w 6 = .C)) := fun z => h206 d bad z u32 u103
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad x1 u6 u7 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h27 d bad z u23
  have u15 : (¬ (w 3 = .C)) := fun z => h79 d bad u8 z u71
  exact h381 d bad u9 u27 u28 u16 u15 u83 u85

private theorem h391 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (¬ (w 6 = .A)) → (¬ (w 7 = .A)) → (¬ (w 7 = .G)) → (¬ (w 6 = .G)) → (¬ (Compatible (w 5) (w 7))) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad x0 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h195 d bad u24 z x5
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad x2 z u31 x3)
  have u33 : (¬ (w 8 = .A)) := fun z => h213 d bad u30 z u105
  have u26 : (¬ (w 6 = .U)) := fun z => h29 d bad z u33
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad x1 u26 z x4)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u99 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h191 d bad u24 u27 z)
  have u90 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h154 d bad x0 u36 z)
  exact h338 d bad u90 u99

private theorem h392 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 1 = .A)) → (¬ (w 2 = .G)) → (¬ (Compatible (w 5) (w 7))) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z x3
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h304 d bad z x3
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h332 d bad z x4
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x4
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x4
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x4
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h390 d bad z x0 x1 x2 x3 x4)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z u11 u70
  have u16 : (¬ (w 3 = .G)) := fun z => h126 d bad u11 z u83
  have u28 : (¬ (w 6 = .G)) := fun z => h134 d bad u11 z u85
  have u32 : (¬ (w 7 = .G)) := fun z => h138 d bad u11 z u86
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad x0 z u7 u8)
  have u29 : (¬ (w 7 = .A)) := fun z => h93 d bad u6 z u75
  have u25 : (¬ (w 6 = .A)) := fun z => h89 d bad u6 z u74
  have u13 : (¬ (w 3 = .A)) := fun z => h77 d bad u6 z u71
  have u15 : (¬ (w 3 = .C)) := fun z => h391 d bad z u25 u29 u32 u28 x2
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u99 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h384 d bad u21 u32 u28 u29 u25 z x2)
  have u90 : (¬ (Compatible (w 3) (w 8))) := fun z => h338 d bad z u99
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h342 d bad z u99
  exact h369 d bad u15 x1 u13 u8 u95 u90 x3 x4

private theorem h393 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .C) → (¬ (Compatible (w 3) (w 8))) → (¬ (w 6 = .G)) → (¬ (w 3 = .G)) → (¬ (w 6 = .U)) → (¬ (w 3 = .U)) → (¬ (Compatible (w 5) (w 7))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h195 d bad z x0 x6
  have u36 : (¬ (w 8 = .G)) := fun z => h214 d bad x0 z u105
  have u15 : (¬ (w 3 = .C)) := fun z => h26 d bad z u24
  have u27 : (¬ (w 6 = .C)) := fun z => h30 d bad z u36
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x5 u15 x3)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z x4 u27 x2)
  have u34 : (¬ (w 8 = .U)) := fun z => h152 d bad u13 z x1
  exact h28 d bad u25 u34

private theorem h394 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 3) (w 8))) → (¬ (w 7 = .G)) → (¬ (w 6 = .G)) → (¬ (w 3 = .G)) → (¬ (w 7 = .U)) → (¬ (w 6 = .U)) → (¬ (w 3 = .U)) → (¬ (Compatible (w 5) (w 7))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u31 : (¬ (w 7 = .C)) := fun z => h393 d bad z x0 x2 x3 x5 x6 x7
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z x4 u31 x1)
  have u22 : (¬ (w 5 = .U)) := fun z => h193 d bad z u29 x7
  have u34 : (¬ (w 8 = .U)) := fun z => h212 d bad u29 z u105
  have u13 : (¬ (w 3 = .A)) := fun z => h24 d bad z u22
  have u25 : (¬ (w 6 = .A)) := fun z => h28 d bad z u34
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 x6 z x3)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 x5 z x2)
  have u36 : (¬ (w 8 = .G)) := fun z => h154 d bad u15 z x0
  exact h30 d bad u27 u36

private theorem h395 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .A) → (¬ (Compatible (w 5) (w 6))) → (¬ (w 6 = .G)) → (¬ (w 3 = .G)) → (¬ (w 6 = .U)) → (¬ (w 3 = .U)) → (¬ (Compatible (w 5) (w 7))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h193 d bad z x0 x6
  have u34 : (¬ (w 8 = .U)) := fun z => h212 d bad x0 z u105
  have u13 : (¬ (w 3 = .A)) := fun z => h24 d bad z u22
  have u25 : (¬ (w 6 = .A)) := fun z => h28 d bad z u34
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 x5 z x3)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 x4 z x2)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad u15 z)
  exact h191 d bad u24 u27 x1

private theorem h396 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 7 = .G)) → (¬ (w 6 = .G)) → (¬ (Compatible (w 5) (w 7))) → (¬ (w 3 = .G)) → (¬ (w 7 = .U)) → (¬ (w 6 = .U)) → (¬ (w 3 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u90 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h394 d bad z x0 x1 x3 x4 x5 x6 x2)
  have u99 : (¬ (Compatible (w 5) (w 6))) := fun z => h338 d bad u90 z
  have u29 : (¬ (w 7 = .A)) := fun z => h395 d bad z u99 x1 x3 x5 x6 x2
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 x4 z x0)
  have u24 : (¬ (w 5 = .G)) := fun z => h195 d bad z u31 x2
  have u36 : (¬ (w 8 = .G)) := fun z => h214 d bad u31 z u105
  have u15 : (¬ (w 3 = .C)) := fun z => h26 d bad z u24
  have u27 : (¬ (w 6 = .C)) := fun z => h30 d bad z u36
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x6 u15 x3)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z x5 u27 x1)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  exact h189 d bad u22 u25 u99

private theorem h397 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .G)) → (¬ (Compatible (w 5) (w 7))) → (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z x2
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h304 d bad z x2
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h332 d bad z x3
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x3
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x3
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x3
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h392 d bad z x0 x1 x2 x3)
  have u10 : (¬ (w 2 = .U)) := fun z => h72 d bad u5 z u70
  have u14 : (¬ (w 3 = .U)) := fun z => h76 d bad u5 z u71
  have u26 : (¬ (w 6 = .U)) := fun z => h88 d bad u5 z u74
  have u30 : (¬ (w 7 = .U)) := fun z => h92 d bad u5 z u75
  have u38 : (¬ (w 9 = .U)) := fun z => h100 d bad u5 z u77
  have u9 : (¬ (w 2 = .A)) := fun z => h20 d bad z u38
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z x0)
  have u16 : (¬ (w 3 = .G)) := fun z => h126 d bad u11 z u83
  have u28 : (¬ (w 6 = .G)) := fun z => h134 d bad u11 z u85
  have u32 : (¬ (w 7 = .G)) := fun z => h138 d bad u11 z u86
  exact h396 d bad u32 u28 x1 u16 u30 u26 u14

private theorem h398 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (¬ (w 6 = .G)) → (¬ (w 1 = .G)) → (¬ (w 6 = .C)) → (¬ (w 1 = .C)) → (¬ (Compatible (w 1) (w 3))) → (¬ (Compatible (w 1) (w 6))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad x0 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h77 d bad z x0 x5
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 x4 x2)
  have u26 : (¬ (w 6 = .U)) := fun z => h88 d bad u5 z x6
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x3 x1)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h28 d bad u25 z)
  have u99 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h189 d bad u22 u25 z)
  have u90 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h152 d bad x0 u34 z)
  exact h338 d bad u90 u99

private theorem h399 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (¬ (w 7 = .G)) → (¬ (w 7 = .C)) → False := by
  intro x0 x1 x2
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h204 d bad x0 z u103
  have u29 : (¬ (w 7 = .A)) := fun z => h212 d bad z u34 u105
  exact h8 d bad u29 u30 x2 x1

private theorem h400 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 7 = .G)) → (¬ (w 6 = .G)) → (¬ (w 6 = .C)) → (¬ (w 7 = .C)) → False := by
  intro x0 x1 x2 x3
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h399 d bad z x0 x3
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x2 x1)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad u26 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h205 d bad u26 z u103
  have u30 : (¬ (w 7 = .U)) := fun z => h213 d bad z u33 u105
  exact h8 d bad u29 u30 x3 x0

private theorem h401 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (¬ (w 1 = .G)) → (¬ (w 3 = .C)) → (¬ (w 6 = .C)) → (¬ (w 7 = .C)) → (¬ (w 1 = .C)) → (¬ (Compatible (w 5) (w 7))) → (¬ (Compatible (w 1) (w 3))) → (¬ (Compatible (w 1) (w 6))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u13 : (¬ (w 3 = .A)) := fun z => h398 d bad z x0 x1 x3 x5 x7 x8
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h400 d bad z x0 x3 x4)
  have u23 : (¬ (w 5 = .C)) := fun z => h194 d bad z u32 x6
  have u16 : (¬ (w 3 = .G)) := fun z => h27 d bad z u23
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z x2 u16)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h76 d bad z u14 x7
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z x5 x1)
  have u25 : (¬ (w 6 = .A)) := fun z => h89 d bad u6 z x8
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x3 x0)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad u26 z)
  have u99 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h188 d bad u21 u26 z)
  have u90 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h153 d bad u14 u33 z)
  exact h338 d bad u90 u99

private theorem h402 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (¬ (w 7 = .G)) → (¬ (w 7 = .C)) → False := by
  intro x0 x1 x2
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h205 d bad x0 z u103
  have u30 : (¬ (w 7 = .U)) := fun z => h213 d bad z u33 u105
  exact h8 d bad u29 u30 x2 x1

private theorem h403 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 6 = .G) → False := by
  intro x0 x1
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x1 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u90 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h155 d bad x0 u35 z)
  have u99 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h190 d bad u23 x1 z)
  exact h338 d bad u90 u99

private theorem h404 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (¬ (w 4 = .G)) → (¬ (w 4 = .C)) → False := by
  intro x0 x1 x2
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad x0 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h144 d bad x0 z u88
  have u17 : (¬ (w 4 = .A)) := fun z => h160 d bad z u22 u92
  exact h5 d bad u17 u18 x2 x1

private theorem h405 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 4 = .G)) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (¬ (w 4 = .C)) → False := by
  intro x0 x1 x2 x3
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u13 : (¬ (w 3 = .A)) := fun z => h404 d bad z x0 x3
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z x2 x1)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h145 d bad u14 z u88
  have u18 : (¬ (w 4 = .U)) := fun z => h161 d bad z u21 u92
  exact h5 d bad u17 u18 x3 x0

private theorem h406 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (¬ (w 7 = .G)) → (¬ (w 1 = .G)) → (¬ (w 7 = .C)) → (¬ (w 1 = .C)) → (¬ (Compatible (w 5) (w 7))) → (¬ (Compatible (w 1) (w 3))) → (¬ (Compatible (w 1) (w 7))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad x0 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h76 d bad z x0 x6
  have u30 : (¬ (w 7 = .U)) := fun z => h192 d bad u21 z x5
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z x4 x2)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 x3 x1)
  exact h93 d bad u6 u29 x7

private theorem h407 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → False := by
  intro x0 x1 x2
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h332 d bad z x1
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x1
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x1
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x1
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h304 d bad z x0
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z x0
  have u100 : (¬ (Compatible (w 5) (w 7))) := fun z => h373 d bad z x0 x1 x2
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h397 d bad z u100 x0 x1)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad u12 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z u12 u70
  have u31 : (¬ (w 7 = .C)) := fun z => h139 d bad u12 z u86
  have u27 : (¬ (w 6 = .C)) := fun z => h135 d bad u12 z u85
  have u15 : (¬ (w 3 = .C)) := fun z => h127 d bad u12 z u83
  have u8 : (¬ (w 1 = .G)) := fun z => h103 d bad z u39 u77
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h401 d bad z u8 u15 u27 u31 u7 u100 u71 u74)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad u28 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z u28
  have u14 : (¬ (w 3 = .U)) := fun z => h406 d bad z u32 u8 u31 u7 u100 u71 u75
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h77 d bad z u13 u71
  have u29 : (¬ (w 7 = .A)) := fun z => h193 d bad u22 z u100
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  exact h92 d bad u5 u30 u75

private theorem h408 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .U) → (w 3 = .A) → (w 6 = .G) → (¬ (w 3 = .C)) → (¬ (w 1 = .C)) → (w 9 = .C) → (¬ (Compatible (w 1) (w 7))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z x2
  have u8 : (¬ (w 1 = .G)) := fun z => h103 d bad z x5 u77
  have u5 : (¬ (w 1 = .A)) := fun z => h92 d bad z x0 x6
  have u89 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h148 d bad x1 x0 z)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z x4 u8)
  have u93 : (¬ (Compatible (w 4) (w 6))) := fun z => h334 d bad u89 z
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h77 d bad u6 x1 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h166 d bad z x2 u93
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h405 d bad z u16 x3 u19)
  exact h179 d bad u20 x5 u96

private theorem h409 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .C) → (¬ (w 3 = .C)) → (¬ (w 6 = .C)) → (¬ (w 7 = .C)) → (w 2 = .G) → (¬ (w 3 = .U)) → (¬ (Compatible (w 1) (w 7))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad x4 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h103 d bad z u39 u77
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x4 u70
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z x0 u105
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h400 d bad u32 z x2 x3)
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z u28
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x5 x1 u16)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h408 d bad z u13 u28 x1 u7 u39 x6
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 x3 u32)
  have u6 : (¬ (w 1 = .U)) := fun z => h93 d bad z u29 x6
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h193 d bad u22 u29 z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h84 d bad u5 u22 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h175 d bad z x0 u95
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h308 d bad u73 z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h404 d bad u13 u20 z)
  exact h131 d bad x4 u19 u84

private theorem h410 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .A) → (¬ (w 6 = .G)) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h205 d bad z x0 u103
  have u34 : (¬ (w 8 = .U)) := fun z => h212 d bad x0 z u105
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x2 x1)
  exact h28 d bad u25 u34

private theorem h411 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (w 6 = .A) → False := by
  intro x0 x1
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h28 d bad x1 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad x0 z)
  have u90 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h152 d bad x0 u34 z)
  have u99 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h189 d bad u22 x1 z)
  exact h338 d bad u90 u99

private theorem h412 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (w 7 = .G) → (¬ (w 3 = .C)) → (¬ (w 1 = .G)) → (¬ (w 1 = .C)) → (¬ (w 0 = .C)) → (¬ (w 3 = .U)) → (¬ (Compatible (w 1) (w 6))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h89 d bad z x0 x7
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 x4 x3)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h352 d bad u5 z x5)
  have u13 : (¬ (w 3 = .A)) := fun z => h411 d bad z x0
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 x6 x2 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad u16 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h147 d bad u16 z u88
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h194 d bad u23 x1 z)
  have u64 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h51 d bad u4 u23 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h356 d bad u34 x2 u19 z x6 u100)
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h287 d bad u64 z x8 x9
  exact h80 d bad u5 u18 u72

private theorem h414 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (w 0 = .G) → (¬ (w 6 = .G)) → (¬ (w 6 = .C)) → (¬ (w 1 = .C)) → (w 9 = .C) → (¬ (Compatible (w 1) (w 6))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h103 d bad z x5 u77
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h398 d bad x0 x2 u8 x3 x4 z x6)
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u63 : (¬ (Compatible (w 0) (w 4))) := fun z => h286 d bad z u71 x7 x8
  have u20 : (¬ (w 4 = .G)) := fun z => h179 d bad z x5 u96
  have u19 : (¬ (w 4 = .C)) := fun z => h47 d bad x1 z u63
  exact h404 d bad x0 u20 u19

private theorem h415 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (¬ (w 3 = .U)) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u101 : (¬ (Compatible (w 5) (w 9))) := fun z => h407 d bad z x2 x3
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h332 d bad z x2
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x2
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x2
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x2
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad x0 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z x0 x3
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x0 u70
  have u31 : (¬ (w 7 = .C)) := fun z => h139 d bad x0 z u86
  have u27 : (¬ (w 6 = .C)) := fun z => h135 d bad x0 z u85
  have u8 : (¬ (w 1 = .G)) := fun z => h103 d bad z u39 u77
  have u24 : (¬ (w 5 = .G)) := fun z => h199 d bad z u39 u101
  have u15 : (¬ (w 3 = .C)) := fun z => h26 d bad z u24
  have u35 : (¬ (w 8 = .C)) := fun z => h409 d bad z u15 u27 u31 x0 x1 u75
  have u28 : (¬ (w 6 = .G)) := fun z => h31 d bad z u35
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h400 d bad z u28 u27 u31)
  have u25 : (¬ (w 6 = .A)) := fun z => h412 d bad z u32 u15 u8 u7 u3 x1 u74 x4 x5
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad u26 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h88 d bad z u26 u74
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u1 : (¬ (w 0 = .A)) := fun z => h36 d bad z u6 u61
  have u41 : (¬ (w 10 = .A)) := fun z => h105 d bad u6 z u78
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h414 d bad z u4 u28 u27 u7 u39 u74 x4 x5
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 x1 u15 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad u16 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h147 d bad u16 z u88
  have u20 : (¬ (w 4 = .G)) := fun z => h163 d bad z u23 u92
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h194 d bad u23 u32 z)
  have u64 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h51 d bad u4 u23 z)
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h287 d bad u64 z x4 x5
  have u18 : (¬ (w 4 = .U)) := fun z => h173 d bad z u33 u95
  have u17 : (¬ (w 4 = .A)) := fun z => h81 d bad u6 z u72
  exact h5 d bad u17 u18 u19 u20

private theorem h416 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h72 d bad x0 z u70
  have u38 : (¬ (w 9 = .U)) := fun z => h100 d bad x0 z u77
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x1 x2)
  exact h20 d bad u9 u38

private theorem h417 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (¬ (w 3 = .C)) → (¬ (w 2 = .C)) → (¬ (w 4 = .C)) → (w 5 = .C) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (¬ (w 2 = .G)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u20 : (¬ (w 4 = .G)) := fun z => h163 d bad z x4 u92
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x8
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x8
  have u31 : (¬ (w 7 = .C)) := fun z => h95 d bad x0 z u75
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h87 d bad x0 x4 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h400 d bad z x6 x5 u31)
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h308 d bad u73 z
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h194 d bad x4 u32 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h358 d bad z x7 x1 x5 x2 u100 u84 u85
  have u18 : (¬ (w 4 = .U)) := fun z => h359 d bad z x7 x3 x1 x5 x2 u100 u84 u85
  exact h5 d bad u17 u18 x3 u20

private theorem h420 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (¬ (Compatible (w 4) (w 6))) → (¬ (Compatible (w 4) (w 9))) → (¬ (w 1 = .G)) → (¬ (w 1 = .U)) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (¬ (w 2 = .G)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u37 : (¬ (w 9 = .A)) := fun z => h177 d bad x0 z x2
  have u25 : (¬ (w 6 = .A)) := fun z => h165 d bad x0 z x1
  have u10 : (¬ (w 2 = .U)) := fun z => h21 d bad z u37
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x5 x6)
  exact h362 d bad u26 x7 u10 x4 x3 x8

private theorem h421 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 1 = .G)) → (¬ (w 2 = .C)) → (w 3 = .G) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (¬ (w 2 = .G)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z x1 x5
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z x1 x5
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad x2 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h163 d bad z u23 u92
  have u19 : (¬ (w 4 = .C)) := fun z => h147 d bad x2 z u88
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x6
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x6
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z x0)
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h78 d bad u7 x2 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h94 d bad u7 z u75
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h400 d bad u32 x4 x3 z)
  have u89 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h151 d bad x2 u31 z)
  have u93 : (¬ (Compatible (w 4) (w 6))) := fun z => h334 d bad u89 z
  have u18 : (¬ (w 4 = .U)) := fun z => h420 d bad z u93 u96 x0 u6 x3 x4 x5 x6
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 u19 u20)
  have u38 : (¬ (w 9 = .U)) := fun z => h176 d bad u17 z u96
  have u26 : (¬ (w 6 = .U)) := fun z => h164 d bad u17 z u93
  have u9 : (¬ (w 2 = .A)) := fun z => h20 d bad z u38
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x3 x4)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x1 x5)
  exact h133 d bad u10 u25 u85

private theorem h422 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .A) → (¬ (Compatible (w 4) (w 9))) → (¬ (Compatible (w 2) (w 4))) → (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u38 : (¬ (w 9 = .U)) := fun z => h176 d bad x0 z x1
  have u10 : (¬ (w 2 = .U)) := fun z => h129 d bad z x0 x2
  have u9 : (¬ (w 2 = .A)) := fun z => h20 d bad z u38
  exact h3 d bad u9 u10 x3 x4

private theorem h423 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (¬ (w 2 = .G)) → (¬ (Compatible (w 5) (w 9))) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h147 d bad x0 z u88
  have u20 : (¬ (w 4 = .G)) := fun z => h163 d bad z u23 u92
  have u40 : (¬ (w 9 = .G)) := fun z => h198 d bad u23 z x4
  have u11 : (¬ (w 2 = .C)) := fun z => h22 d bad z u40
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h421 d bad z u11 x0 x1 x2 x3 x5)
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h87 d bad u8 u23 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h417 d bad u8 z u11 u19 u23 x1 x2 x3 x5)
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h308 d bad u73 z
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h79 d bad u8 u15 z)
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u17 : (¬ (w 4 = .A)) := fun z => h422 d bad z u96 u84 u11 x3
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  have u37 : (¬ (w 9 = .A)) := fun z => h177 d bad u18 z u96
  have u9 : (¬ (w 2 = .A)) := fun z => h128 d bad z u18 u84
  have u10 : (¬ (w 2 = .U)) := fun z => h21 d bad z u37
  exact h3 d bad u9 u10 u11 x3

private theorem h424 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (¬ (w 1 = .A)) → (¬ (w 1 = .U)) → (w 3 = .C) → (w 4 = .U) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad x3 z)
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x7
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x7
  have u84 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h128 d bad x0 x4 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h132 d bad x0 z u85
  have u73 : (¬ (Compatible (w 1) (w 5))) := fun z => h308 d bad z u84
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x5 x6)
  have u7 : (¬ (w 1 = .C)) := fun z => h86 d bad z u24 u73
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h165 d bad x4 u25 z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad x1 x2 u7 z)
  have u89 : (¬ (Compatible (w 3) (w 7))) := fun z => h334 d bad z u93
  have u31 : (¬ (w 7 = .C)) := fun z => h95 d bad u8 z u75
  have u32 : (¬ (w 7 = .G)) := fun z => h150 d bad x3 z u89
  exact h400 d bad u32 x6 x5 u31

private theorem h425 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .C)) → (w 3 = .C) → (w 4 = .U) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (¬ (w 2 = .G)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u13 : (¬ (w 3 = .A)) := fun z => h144 d bad z x2 u88
  have u29 : (¬ (w 7 = .A)) := fun z => h410 d bad z x4 x3
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x6
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z x0 x5
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z x0 x5
  have u9 : (¬ (w 2 = .A)) := fun z => h424 d bad z u5 u6 x1 x2 x3 x4 x6
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x0 x5)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad u10 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h133 d bad u10 z u85
  have u96 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h177 d bad x2 u37 z)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x3 x4)
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h303 d bad z u96
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad u26 z)
  have u95 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h173 d bad x2 u33 z)
  have u99 : (¬ (Compatible (w 5) (w 6))) := fun z => h342 d bad u95 z
  have u100 : (¬ (Compatible (w 5) (w 7))) := fun z => h343 d bad u95 z
  exact h385 d bad x4 u13 u29 u25 u99 u6 u5 u100 u71 x6

private theorem h426 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (¬ (w 3 = .U)) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u101 : (¬ (Compatible (w 5) (w 9))) := fun z => h407 d bad z x4 x5
  have u12 : (¬ (w 2 = .G)) := fun z => h415 d bad z x3 x4 x5 x6 x7
  have u16 : (¬ (w 3 = .G)) := fun z => h423 d bad z x1 x2 u12 u101 x4
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h332 d bad z x4
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x4
  have u13 : (¬ (w 3 = .A)) := fun z => h144 d bad z x0 u88
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 x3 z u16)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad u15 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h425 d bad z u15 x0 x1 x2 u12 x4)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h43 d bad z u11 x5
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z u11 u70
  have u32 : (¬ (w 7 = .G)) := fun z => h138 d bad u11 z u86
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h400 d bad u32 x2 x1 z)
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h195 d bad u24 u31 z)
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u33 : (¬ (w 8 = .A)) := fun z => h173 d bad x0 z u95
  have u26 : (¬ (w 6 = .U)) := fun z => h29 d bad z u33
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x1 x2)
  have u6 : (¬ (w 1 = .U)) := fun z => h89 d bad z u25 u74
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u72 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h80 d bad u5 x0 z)
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h352 d bad u5 u4 z)
  have u64 : (¬ (Compatible (w 0) (w 5))) := fun z => h287 d bad z u72 x6 x7
  exact h50 d bad u3 u24 u64

private theorem h427 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (¬ (w 0 = .G)) → (w 2 = .C) → (¬ (w 4 = .U)) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (Compatible (w 8) (w 9)) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h332 d bad z x6
  have u32 : (¬ (w 7 = .G)) := fun z => h138 d bad x2 z u86
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h400 d bad u32 x5 x4 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad x2 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z x2 u70
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x6
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad x0 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad x0 z u88
  have u19 : (¬ (w 4 = .C)) := fun z => h162 d bad z u24 u92
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h195 d bad u24 u31 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z x3 u19 u20)
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u34 : (¬ (w 8 = .U)) := fun z => h172 d bad u17 z u95
  have u25 : (¬ (w 6 = .A)) := fun z => h28 d bad z u34
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x4 x5)
  have u5 : (¬ (w 1 = .A)) := fun z => h88 d bad z u26 u74
  have u72 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h371 d bad x2 u5 x4 u19 u20 u8 u95 z x6)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u64 : (¬ (Compatible (w 0) (w 5))) := fun z => h287 d bad z u72 x7 x8
  have u1 : (¬ (w 0 = .A)) := fun z => h36 d bad z u6 u61
  have u41 : (¬ (w 10 = .A)) := fun z => h105 d bad u6 z u78
  have u3 : (¬ (w 0 = .C)) := fun z => h50 d bad z u24 u64
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 x1)
  exact h17 d bad u2 u41

private theorem h428 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (¬ (w 3 = .U)) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u18 : (¬ (w 4 = .U)) := fun z => h426 d bad z x1 x2 x3 x4 x5 x6 x7
  have u101 : (¬ (Compatible (w 5) (w 9))) := fun z => h407 d bad z x4 x5
  have u12 : (¬ (w 2 = .G)) := fun z => h415 d bad z x3 x4 x5 x6 x7
  have u16 : (¬ (w 3 = .G)) := fun z => h423 d bad z x1 x2 u12 u101 x4
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x4
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad x0 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h43 d bad z x0 x5
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z x0 u70
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u15 : (¬ (w 3 = .C)) := fun z => h427 d bad z u4 x0 u18 x1 x2 x4 x6 x7
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x3 u15 u16)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h398 d bad u13 x2 u8 x1 u7 z u74)
  have u25 : (¬ (w 6 = .A)) := fun z => h411 d bad u13 z
  have u37 : (¬ (w 9 = .A)) := fun z => h197 d bad u22 z u101
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u63 : (¬ (Compatible (w 0) (w 4))) := fun z => h286 d bad z u71 x6 x7
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x1 x2)
  have u10 : (¬ (w 2 = .U)) := fun z => h21 d bad z u37
  have u19 : (¬ (w 4 = .C)) := fun z => h178 d bad z u40 u96
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h362 d bad u26 u12 u10 z u8 x4)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h405 d bad z u16 u15 u19)
  have u1 : (¬ (w 0 = .A)) := fun z => h36 d bad z u6 u61
  have u41 : (¬ (w 10 = .A)) := fun z => h105 d bad u6 z u78
  have u3 : (¬ (w 0 = .C)) := fun z => h46 d bad z u20 u63
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  exact h17 d bad u2 u41

private theorem h429 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (¬ (w 2 = .C)) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (¬ (w 2 = .G)) → (¬ (Compatible (w 5) (w 9))) → (¬ (Compatible (w 2) (w 6))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad x0 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h411 d bad x0 z
  have u37 : (¬ (w 9 = .A)) := fun z => h197 d bad u22 z x5
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x2 x3)
  have u10 : (¬ (w 2 = .U)) := fun z => h21 d bad z u37
  have u9 : (¬ (w 2 = .A)) := fun z => h132 d bad z u26 x6
  exact h3 d bad u9 u10 x1 x4

private theorem h430 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (w 4 = .A) → (w 3 = .C) → (¬ (w 2 = .C)) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (¬ (w 2 = .G)) → (Compatible (w 8) (w 9)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad x2 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z x3 x6
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z x3 x6
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x7
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x7
  have u9 : (¬ (w 2 = .A)) := fun z => h132 d bad z x0 u85
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h164 d bad x1 x0 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x3 x6)
  have u89 : (¬ (Compatible (w 3) (w 7))) := fun z => h334 d bad z u93
  have u84 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h129 d bad u10 x1 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h150 d bad x2 z u89
  have u73 : (¬ (Compatible (w 1) (w 5))) := fun z => h308 d bad z u84
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h400 d bad u32 x5 x4 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h86 d bad z u24 u73
  have u8 : (¬ (w 1 = .G)) := fun z => h95 d bad z u31 u75
  exact h2 d bad u5 u6 u7 u8

private theorem h431 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (¬ (w 3 = .U)) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h415 d bad z x2 x3 x4 x5 x6
  have u101 : (¬ (Compatible (w 5) (w 9))) := fun z => h407 d bad z x3 x4
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x3
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x3
  have u16 : (¬ (w 3 = .G)) := fun z => h423 d bad z x0 x1 u12 u101 x3
  have u18 : (¬ (w 4 = .U)) := fun z => h426 d bad z x0 x1 x2 x3 x4 x5 x6
  have u11 : (¬ (w 2 = .C)) := fun z => h428 d bad z x0 x1 x2 x3 x4 x5 x6
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z u11 u12
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z u11 u12
  have u13 : (¬ (w 3 = .A)) := fun z => h429 d bad z u11 x0 x1 u12 u101 u85
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 x2 z u16)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad u15 z u88
  have u19 : (¬ (w 4 = .C)) := fun z => h162 d bad z u24 u92
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 u19 u20)
  have u26 : (¬ (w 6 = .U)) := fun z => h430 d bad z u17 u15 u11 x0 x1 u12 x3
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x0 x1)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h28 d bad u25 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h133 d bad z u25 u85
  have u30 : (¬ (w 7 = .U)) := fun z => h204 d bad u25 z u103
  have u95 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h172 d bad u17 u34 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u100 : (¬ (Compatible (w 5) (w 7))) := fun z => h343 d bad u95 z
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad u9 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h396 d bad z x1 u100 u16 u30 u26 x2)
  have u96 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h176 d bad u17 u38 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h94 d bad z u32 u75
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h303 d bad z u96
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  exact h79 d bad u8 u15 u71

private theorem h432 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 6 = .C) → False := by
  intro x0 x1
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad x1 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad x0 z)
  have u90 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h154 d bad x0 u36 z)
  have u99 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h191 d bad u24 x1 z)
  exact h338 d bad u90 u99

private theorem h435 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (¬ (Compatible (w 0) (w 4))) → (¬ (Compatible (w 4) (w 9))) → (¬ (w 4 = .G)) → (¬ (w 4 = .C)) → (w 1 = .C) → (¬ (Compatible (w 0) (w 2))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h106 d bad x5 z u78
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z x5 u61
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad x0 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z x0 x6
  have u18 : (¬ (w 4 = .U)) := fun z => h177 d bad z u37 x2
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 x4 x3)
  exact h45 d bad u2 u17 x1

private theorem h436 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 1 = .C) → (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h106 d bad x1 z u78
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z x1 u61
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h147 d bad x0 z u88
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h78 d bad x1 x0 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h163 d bad z u23 u92
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u63 : (¬ (Compatible (w 0) (w 4))) := fun z => h286 d bad z u71 x5 x6
  have u10 : (¬ (w 2 = .U)) := fun z => h435 d bad z u63 u96 u20 u19 x1 x4
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x2 x3)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad u9 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z u9 x4
  have u17 : (¬ (w 4 = .A)) := fun z => h176 d bad z u38 u96
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  exact h44 d bad u1 u18 u63

private theorem h437 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .C)) → (¬ (w 6 = .G)) → (¬ (w 3 = .U)) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h431 d bad z x1 x2 x3 x4 x5 x6)
  have u15 : (¬ (w 3 = .C)) := fun z => h432 d bad z u27
  have u32 : (¬ (w 7 = .G)) := fun z => h206 d bad u27 z u103
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h214 d bad z u36 u105
  have u26 : (¬ (w 6 = .U)) := fun z => h402 d bad z u32 u31
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x3
  have u8 : (¬ (w 1 = .G)) := fun z => h91 d bad z u27 u74
  have u12 : (¬ (w 2 = .G)) := fun z => h415 d bad z x2 x3 x4 x5 x6
  have u101 : (¬ (Compatible (w 5) (w 9))) := fun z => h407 d bad z x3 x4
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h332 d bad z x3
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z x0 u12
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z x0 u12
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z u7 u61
  have u44 : (¬ (w 10 = .G)) := fun z => h106 d bad u7 z u78
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u16 : (¬ (w 3 = .G)) := fun z => h436 d bad z u7 x0 u12 x4 x5 x6
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x2 u15 u16)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h197 d bad u22 z u101
  have u10 : (¬ (w 2 = .U)) := fun z => h21 d bad z u37
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x0 u12)
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z u9 x4
  have u30 : (¬ (w 7 = .U)) := fun z => h136 d bad u9 z u86
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h396 d bad u32 x1 z u16 u30 u26 x2)
  have u64 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h48 d bad u1 u22 z)
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h287 d bad u64 z x5 x6
  have u19 : (¬ (w 4 = .C)) := fun z => h174 d bad z u36 u95
  have u20 : (¬ (w 4 = .G)) := fun z => h82 d bad u7 z u72
  exact h405 d bad u20 u16 u15 u19

private theorem h438 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (¬ (w 3 = .G)) → (w 2 = .C) → (¬ (w 3 = .C)) → (¬ (w 7 = .G)) → (w 8 = .G) → (¬ (w 6 = .G)) → (¬ (w 3 = .U)) → (¬ (Compatible (w 1) (w 7))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x7 x3 x1)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h214 d bad z x5 u105
  have u26 : (¬ (w 6 = .U)) := fun z => h402 d bad z x4 u31
  have u30 : (¬ (w 7 = .U)) := fun z => h92 d bad x0 z x8
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h84 d bad x0 u22 z)
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h396 d bad x4 x6 z x1 u30 u26 x7)
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h308 d bad u73 z
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u20 : (¬ (w 4 = .G)) := fun z => h130 d bad x2 z u84
  have u19 : (¬ (w 4 = .C)) := fun z => h174 d bad z x5 u95
  exact h405 d bad u20 x1 x3 u19

private theorem h439 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (¬ (w 3 = .U)) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u101 : (¬ (Compatible (w 5) (w 9))) := fun z => h407 d bad z x2 x3
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x2
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x2
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h431 d bad z x0 x1 x2 x3 x4 x5)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h91 d bad z u27 u74
  have u32 : (¬ (w 7 = .G)) := fun z => h206 d bad u27 z u103
  have u15 : (¬ (w 3 = .C)) := fun z => h432 d bad z u27
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h437 d bad z x0 x1 x2 x3 x4 x5)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h43 d bad z u11 x3
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u23 : (¬ (w 5 = .C)) := fun z => h198 d bad z u40 u101
  have u16 : (¬ (w 3 = .G)) := fun z => h27 d bad z u23
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x1 u15 u16)
  have u5 : (¬ (w 1 = .A)) := fun z => h438 d bad z u16 u11 u15 u32 u36 x0 x1 u75
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u1 : (¬ (w 0 = .A)) := fun z => h36 d bad z u6 u61
  have u41 : (¬ (w 10 = .A)) := fun z => h105 d bad u6 z u78
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h77 d bad u6 u13 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u63 : (¬ (Compatible (w 0) (w 4))) := fun z => h286 d bad z u71 x4 x5
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u19 : (¬ (w 4 = .C)) := fun z => h178 d bad z u40 u96
  have u20 : (¬ (w 4 = .G)) := fun z => h46 d bad u3 z u63
  exact h405 d bad u20 u16 u15 u19

private theorem h440 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (¬ (Compatible (w 0) (w 4))) → (¬ (Compatible (w 4) (w 9))) → (¬ (w 4 = .G)) → (¬ (w 4 = .C)) → (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → (¬ (Compatible (w 0) (w 2))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u18 : (¬ (w 4 = .U)) := fun z => h44 d bad x0 z x1
  have u10 : (¬ (w 2 = .U)) := fun z => h40 d bad x0 z x7
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 x4 x3)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x5 x6)
  have u38 : (¬ (w 9 = .U)) := fun z => h176 d bad u17 z x2
  exact h20 d bad u9 u38

private theorem h441 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 4 = .G)) → (¬ (w 4 = .C)) → (w 1 = .G) → (¬ (w 3 = .G)) → (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h107 d bad x2 z u78
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u3 : (¬ (w 0 = .C)) := fun z => h38 d bad z x2 u61
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h405 d bad x0 x3 z x1)
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h79 d bad x2 u15 z)
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u63 : (¬ (Compatible (w 0) (w 4))) := fun z => h286 d bad z u71 x7 x8
  have u1 : (¬ (w 0 = .A)) := fun z => h440 d bad z u63 u96 x0 x1 x4 x5 x6
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u9 : (¬ (w 2 = .A)) := fun z => h41 d bad u2 z x6
  have u17 : (¬ (w 4 = .A)) := fun z => h45 d bad u2 z u63
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x4 x5)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z x1 x0)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad u10 z)
  exact h177 d bad u18 u37 u96

private theorem h442 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (¬ (w 3 = .G)) → (¬ (w 7 = .C)) → (¬ (w 2 = .C)) → (w 8 = .C) → (¬ (w 2 = .G)) → (¬ (w 3 = .U)) → (¬ (Compatible (w 5) (w 9))) → (¬ (Compatible (w 2) (w 7))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z x4 u105
  have u15 : (¬ (w 3 = .C)) := fun z => h146 d bad z x0 u88
  have u95 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h175 d bad x0 x4 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x6 u15 x1)
  have u100 : (¬ (Compatible (w 5) (w 7))) := fun z => h343 d bad u95 z
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h197 d bad u22 z x7
  have u29 : (¬ (w 7 = .A)) := fun z => h193 d bad u22 z u100
  have u10 : (¬ (w 2 = .U)) := fun z => h21 d bad z u37
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z x2 u32)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x3 x5)
  exact h136 d bad u9 u30 x8

private theorem h443 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .U)) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u101 : (¬ (Compatible (w 5) (w 9))) := fun z => h407 d bad z x1 x2
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h332 d bad z x1
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x1
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x1
  have u12 : (¬ (w 2 = .G)) := fun z => h415 d bad z x0 x1 x2 x3 x4
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h439 d bad z x0 x1 x2 x3 x4)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad u28 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h90 d bad z u28 u74
  have u11 : (¬ (w 2 = .C)) := fun z => h134 d bad z u28 u85
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad u28 z u103
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z u28
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z u11 u12
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z u11 u12
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h38 d bad z u8 u61
  have u43 : (¬ (w 10 = .C)) := fun z => h107 d bad u8 z u78
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u20 : (¬ (w 4 = .G)) := fun z => h442 d bad z u16 u31 u11 u35 u12 x0 u101 u86
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h441 d bad u20 z u8 u16 u11 u12 x2 x3 x4)
  have u72 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h83 d bad u8 u19 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h162 d bad u19 z u92
  have u64 : (¬ (Compatible (w 0) (w 5))) := fun z => h287 d bad z u72 x3 x4
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h305 d bad u72 z
  have u15 : (¬ (w 3 = .C)) := fun z => h26 d bad z u24
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x0 u15 u16)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h125 d bad z u13 u83
  have u1 : (¬ (w 0 = .A)) := fun z => h48 d bad z u22 u64
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  exact h41 d bad u2 u9 x2

private theorem h444 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (¬ (w 1 = .A)) → (¬ (w 1 = .C)) → (w 4 = .C) → (w 5 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad x0 z)
  have u84 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h131 d bad x0 x3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h103 d bad z u39 u77
  have u73 : (¬ (Compatible (w 1) (w 5))) := fun z => h308 d bad z u84
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad x1 z x2 u8)
  exact h85 d bad u6 x4 u73

private theorem h445 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → (¬ (w 2 = .C)) → (w 4 = .C) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u101 : (¬ (Compatible (w 5) (w 9))) := fun z => h407 d bad z x3 x4
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h443 d bad z x3 x4 x5 x6)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h196 d bad u21 z u101
  have u9 : (¬ (w 2 = .A)) := fun z => h20 d bad z u38
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x3
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x3
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h90 d bad z x0 u74
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x0 z u103
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h166 d bad x2 x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u89 : (¬ (Compatible (w 3) (w 7))) := fun z => h334 d bad z u93
  have u29 : (¬ (w 7 = .A)) := fun z => h149 d bad u14 z u89
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u5 : (¬ (w 1 = .A)) := fun z => h92 d bad z u30 u75
  have u12 : (¬ (w 2 = .G)) := fun z => h444 d bad z u5 u7 x2 u21
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z x1 u12
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x1 u12)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z u10 x4
  have u3 : (¬ (w 0 = .C)) := fun z => h38 d bad z u8 u61
  have u43 : (¬ (w 10 = .C)) := fun z => h107 d bad u8 z u78
  have u72 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h83 d bad u8 x2 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u64 : (¬ (Compatible (w 0) (w 5))) := fun z => h287 d bad z u72 x5 x6
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  exact h49 d bad u2 u21 u64

private theorem h446 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (¬ (w 0 = .A)) → (w 4 = .C) → (w 5 = .A) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h38 d bad z x0 u61
  have u43 : (¬ (w 10 = .C)) := fun z => h107 d bad x0 z u78
  have u72 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h83 d bad x0 x2 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u64 : (¬ (Compatible (w 0) (w 5))) := fun z => h287 d bad z u72 x4 x5
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad x1 z u3 u4)
  exact h49 d bad u2 x3 u64

private theorem h447 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .U) → (¬ (w 6 = .A)) → (¬ (w 6 = .G)) → (w 4 = .C) → (w 5 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u33 : (¬ (w 8 = .A)) := fun z => h213 d bad x0 z u105
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h192 d bad x4 x0 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h29 d bad z u33
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad x1 u26 z x2)
  have u36 : (¬ (w 8 = .G)) := fun z => h174 d bad x3 z u95
  exact h30 d bad u27 u36

private theorem h448 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (w 3 = .U) → False := by
  intro x0 x1
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad x1 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u99 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h188 d bad u21 x0 z)
  have u90 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h153 d bad x1 u33 z)
  exact h338 d bad u90 u99

private theorem h451 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (w 4 = .G) → (¬ (w 1 = .U)) → (w 3 = .U) → False := by
  intro x0 x1 x2 x3
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x0 u70
  have u8 : (¬ (w 1 = .G)) := fun z => h103 d bad z u39 u77
  have u96 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h179 d bad x1 u39 z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z x2 u7 u8)
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h303 d bad z u96
  exact h76 d bad u5 x3 u71

private theorem h452 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (w 6 = .A) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x2
  have u10 : (¬ (w 2 = .U)) := fun z => h133 d bad z x1 u85
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x2
  have u6 : (¬ (w 1 = .U)) := fun z => h89 d bad z x1 u74
  have u101 : (¬ (Compatible (w 5) (w 9))) := fun z => h407 d bad z x2 x3
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h443 d bad z x2 x3 x4 x5)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h196 d bad u21 z u101
  have u9 : (¬ (w 2 = .A)) := fun z => h20 d bad z u38
  have u12 : (¬ (w 2 = .G)) := fun z => h451 d bad z x0 u6 u14
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h43 d bad z u11 x3
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z u11 u70
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h76 d bad u5 u14 z)
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h352 d bad u5 u4 z)
  have u63 : (¬ (Compatible (w 0) (w 4))) := fun z => h286 d bad z u71 x4 x5
  exact h46 d bad u3 x0 u63

private theorem h453 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (w 4 = .C) → (¬ (w 1 = .U)) → (w 3 = .U) → False := by
  intro x0 x1 x2 x3
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad x0 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z x0 u70
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u96 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h178 d bad x1 u40 z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z x2 u7 u8)
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h303 d bad z u96
  exact h76 d bad u5 x3 u71

private theorem h454 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u101 : (¬ (Compatible (w 5) (w 9))) := fun z => h407 d bad z x1 x2
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h443 d bad z x1 x2 x3 x4)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h196 d bad u21 z u101
  have u9 : (¬ (w 2 = .A)) := fun z => h20 d bad z u38
  have u18 : (¬ (w 4 = .U)) := fun z => h161 d bad z u21 u92
  have u17 : (¬ (w 4 = .A)) := fun z => h145 d bad u14 z u88
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x1
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x1
  have u6 : (¬ (w 1 = .U)) := fun z => h89 d bad z x0 u74
  have u10 : (¬ (w 2 = .U)) := fun z => h133 d bad z x0 u85
  have u20 : (¬ (w 4 = .G)) := fun z => h452 d bad z x0 x1 x2 x3 x4
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d bad u17 u18 z u20)
  have u11 : (¬ (w 2 = .C)) := fun z => h453 d bad z u19 u6 u14
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h42 d bad z u12 x2
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z u12 u70
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h444 d bad u12 z u7 u19 u21)
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h76 d bad u5 u14 z)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h352 d bad u5 z u3)
  have u63 : (¬ (Compatible (w 0) (w 4))) := fun z => h286 d bad z u71 x3 x4
  exact h47 d bad u4 u19 u63

private theorem h455 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .C)) → (w 4 = .C) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h454 d bad z x2 x3 x4 x5
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h443 d bad z x2 x3 x4 x5)
  have u26 : (¬ (w 6 = .U)) := fun z => h448 d bad z u14
  have u101 : (¬ (Compatible (w 5) (w 9))) := fun z => h407 d bad z x2 x3
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h196 d bad u21 z u101
  have u9 : (¬ (w 2 = .A)) := fun z => h20 d bad z u38
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h332 d bad z x2
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x2
  have u28 : (¬ (w 6 = .G)) := fun z => h445 d bad z x0 x1 x2 x3 x4 x5
  have u30 : (¬ (w 7 = .U)) := fun z => h447 d bad z u25 u28 x1 u21
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 u26 z u28)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h135 d bad z u27 u85
  have u32 : (¬ (w 7 = .G)) := fun z => h206 d bad u27 z u103
  have u31 : (¬ (w 7 = .C)) := fun z => h214 d bad z u36 u105
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x0 u12)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  exact h137 d bad u10 u29 u86

private theorem h456 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h454 d bad z x1 x2 x3 x4
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h443 d bad z x1 x2 x3 x4)
  have u26 : (¬ (w 6 = .U)) := fun z => h448 d bad z u14
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h332 d bad z x1
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x1
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x1
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h455 d bad z x0 x1 x2 x3 x4)
  have u28 : (¬ (w 6 = .G)) := fun z => h134 d bad u11 z u85
  have u32 : (¬ (w 7 = .G)) := fun z => h138 d bad u11 z u86
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h453 d bad u11 x0 z u14)
  have u30 : (¬ (w 7 = .U)) := fun z => h447 d bad z u25 u28 x0 u21
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 u26 z u28)
  have u29 : (¬ (w 7 = .A)) := fun z => h93 d bad u6 z u75
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  exact h214 d bad u31 u36 u105

private theorem h457 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (w 4 = .G) → (¬ (w 6 = .A)) → (w 3 = .U) → (¬ (Compatible (w 2) (w 7))) → (¬ (Compatible (w 2) (w 6))) → (¬ (Compatible (w 1) (w 7))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h448 d bad z x3
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad x0 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h75 d bad z x0 u70
  have u28 : (¬ (w 6 = .G)) := fun z => h134 d bad x0 z x5
  have u32 : (¬ (w 7 = .G)) := fun z => h138 d bad x0 z x4
  have u84 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h130 d bad x0 x1 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad x2 u26 z u28)
  have u73 : (¬ (Compatible (w 1) (w 5))) := fun z => h308 d bad z u84
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h167 d bad x1 u27 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h85 d bad z u21 u73
  have u31 : (¬ (w 7 = .C)) := fun z => h214 d bad z u36 u105
  have u89 : (¬ (Compatible (w 3) (w 7))) := fun z => h334 d bad z u93
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u29 : (¬ (w 7 = .A)) := fun z => h149 d bad x3 z u89
  have u30 : (¬ (w 7 = .U)) := fun z => h92 d bad u5 z x6
  exact h8 d bad u29 u30 u31 u32

private theorem h458 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x1
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x1
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h332 d bad z x1
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h443 d bad z x1 x2 x3 x4)
  have u25 : (¬ (w 6 = .A)) := fun z => h454 d bad z x1 x2 x3 x4
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h161 d bad z u21 u92
  have u17 : (¬ (w 4 = .A)) := fun z => h145 d bad u14 z u88
  have u19 : (¬ (w 4 = .C)) := fun z => h456 d bad z x1 x2 x3 x4
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h457 d bad z u20 u25 u14 u86 u85 u75
  have u101 : (¬ (Compatible (w 5) (w 9))) := fun z => h407 d bad z x1 x2
  have u38 : (¬ (w 9 = .U)) := fun z => h196 d bad u21 z u101
  have u9 : (¬ (w 2 = .A)) := fun z => h20 d bad z u38
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h310 d bad z x1
  have u8 : (¬ (w 1 = .G)) := fun z => h91 d bad z x0 u74
  have u12 : (¬ (w 2 = .G)) := fun z => h135 d bad z x0 u85
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z u11 u12
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z u11 u12
  have u1 : (¬ (w 0 = .A)) := fun z => h40 d bad z u10 x2
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z u7 u61
  have u44 : (¬ (w 10 = .G)) := fun z => h106 d bad u7 z u78
  have u72 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h82 d bad u7 u20 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u64 : (¬ (Compatible (w 0) (w 5))) := fun z => h287 d bad z u72 x3 x4
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  exact h49 d bad u2 u21 u64

private theorem h459 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 8) (w 9)) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h312 d bad z x0
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h331 d bad z x0
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h332 d bad z x0
  have u101 : (¬ (Compatible (w 5) (w 9))) := fun z => h407 d bad z x0 x1
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h443 d bad z x0 x1 x2 x3)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h145 d bad u14 z u88
  have u18 : (¬ (w 4 = .U)) := fun z => h161 d bad z u21 u92
  have u38 : (¬ (w 9 = .U)) := fun z => h196 d bad u21 z u101
  have u9 : (¬ (w 2 = .A)) := fun z => h20 d bad z u38
  have u26 : (¬ (w 6 = .U)) := fun z => h448 d bad z u14
  have u25 : (¬ (w 6 = .A)) := fun z => h454 d bad z x0 x1 x2 x3
  have u19 : (¬ (w 4 = .C)) := fun z => h456 d bad z x0 x1 x2 x3
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h457 d bad z u20 u25 u14 u86 u85 u75
  have u27 : (¬ (w 6 = .C)) := fun z => h458 d bad z x0 x1 x2 x3
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 u27 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad u28 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad u28 z u103
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u95 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h175 d bad u20 u35 z)
  have u100 : (¬ (Compatible (w 5) (w 7))) := fun z => h343 d bad u95 z
  have u30 : (¬ (w 7 = .U)) := fun z => h192 d bad u21 z u100
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u6 : (¬ (w 1 = .U)) := fun z => h93 d bad z u29 u75
  have u10 : (¬ (w 2 = .U)) := fun z => h137 d bad z u29 u86
  have u12 : (¬ (w 2 = .G)) := fun z => h451 d bad z u20 u6 u14
  exact h3 d bad u9 u10 u11 u12

private theorem h460 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (w 3 = .U) → (w 5 = .A) → False := by
  intro x0 x1 x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad x0 z)
  have u83 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h124 d bad x0 x1 z)
  have u101 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h196 d bad x2 u38 z)
  exact h328 d bad u83 u101

private theorem h464 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (¬ (w 0 = .A)) → (w 9 = .A) → (w 6 = .G) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x3 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x3 z u103
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z x0 u61
  have u74 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h90 d bad x0 x3 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h106 d bad x0 z u78
  have u106 : (¬ (Compatible (w 7) (w 9))) := fun z => h309 d bad u74 z
  have u65 : (¬ (Compatible (w 0) (w 7))) := fun z => h288 d bad z u74 x4 x5
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u30 : (¬ (w 7 = .U)) := fun z => h217 d bad z x2 u106
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad x1 z u3 u4)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  exact h53 d bad u2 u29 u65

private theorem h467 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (w 7 = .A) → (¬ (Compatible (w 1) (w 7))) → (¬ (w 6 = .C)) → (w 2 = .G) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x5 z u103
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x5 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h162 d bad x0 z u92
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h166 d bad x0 x5 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h26 d bad z u24
  have u89 : (¬ (Compatible (w 3) (w 7))) := fun z => h334 d bad z u93
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h409 d bad u35 u15 x3 u31 x4 z x2)
  exact h149 d bad u14 x1 u89

private theorem h468 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 2 = .G) → False := by
  intro x0 x1
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad x1 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad x0 z)
  have u83 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h127 d bad x1 x0 z)
  have u101 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h199 d bad u24 u39 z)
  exact h328 d bad u83 u101

private theorem h472 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (w 6 = .G) → (¬ (Compatible (w 0) (w 2))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → (¬ (w 2 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u109 : (¬ (Compatible (w 8) (w 9))) := fun z => h459 d bad z x2 x3 x4
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x1 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h230 d bad u35 z u109
  have u11 : (¬ (w 2 = .C)) := fun z => h22 d bad z u40
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x1 z u103
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z x0 u61
  have u12 : (¬ (w 2 = .G)) := fun z => h74 d bad x0 z u70
  have u74 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h90 d bad x0 x1 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h106 d bad x0 z u78
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z x5 u11 u12)
  have u106 : (¬ (Compatible (w 7) (w 9))) := fun z => h309 d bad u74 z
  have u65 : (¬ (Compatible (w 0) (w 7))) := fun z => h288 d bad z u74 x3 x4
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad u9 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h41 d bad z u9 x2
  have u29 : (¬ (w 7 = .A)) := fun z => h216 d bad z u38 u106
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  exact h52 d bad u1 u30 u65

private theorem h473 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (¬ (Compatible (w 0) (w 2))) → (w 7 = .U) → (w 6 = .G) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u74 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h90 d bad x0 x3 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h472 d bad x0 x3 x1 x4 x5 z)
  have u106 : (¬ (Compatible (w 7) (w 9))) := fun z => h309 d bad u74 z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad u10 z)
  exact h217 d bad x2 u37 u106

private theorem h474 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (¬ (w 3 = .U)) → (w 7 = .U) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z x3
  have u24 : (¬ (w 5 = .G)) := fun z => h162 d bad x0 z u92
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h166 d bad x0 x3 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h26 d bad z u24
  have u89 : (¬ (Compatible (w 3) (w 7))) := fun z => h334 d bad z u93
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x1 u15 u16)
  exact h148 d bad u13 x2 u89

private theorem h476 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 3 = .A) → (w 4 = .G) → (¬ (w 3 = .U)) → (w 7 = .U) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z x5
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x5 z u103
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x5 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h75 d bad x0 z u70
  have u39 : (¬ (w 9 = .C)) := fun z => h103 d bad x0 z u77
  have u76 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h99 d bad x0 u35 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h23 d bad z u39
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h314 d bad u76 z
  have u101 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h442 d bad x2 u16 u31 u11 u35 u12 x3 z u86)
  have u9 : (¬ (w 2 = .A)) := fun z => h136 d bad z x4 u86
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h328 d bad z u101
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  exact h125 d bad u10 x1 u83

private theorem h477 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (¬ (Compatible (w 9) (w 10))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → (w 3 = .A) → (w 4 = .G) → (w 7 = .U) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z x0 u61
  have u12 : (¬ (w 2 = .G)) := fun z => h74 d bad x0 z u70
  have u74 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h90 d bad x0 x7 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h102 d bad x0 z u77
  have u44 : (¬ (w 10 = .G)) := fun z => h106 d bad x0 z u78
  have u72 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h82 d bad x0 x5 z)
  have u65 : (¬ (Compatible (w 0) (w 7))) := fun z => h288 d bad z u74 x2 x3
  have u11 : (¬ (w 2 = .C)) := fun z => h22 d bad z u40
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u83 : (¬ (Compatible (w 2) (w 3))) := fun z => h305 d bad u72 z
  have u1 : (¬ (w 0 = .A)) := fun z => h52 d bad z x6 u65
  have u10 : (¬ (w 2 = .U)) := fun z => h125 d bad z x4 u83
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad u9 z)
  exact h237 d bad u38 u41 x1

private theorem h478 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 9) (w 10))) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → (¬ (w 1 = .A)) → (¬ (w 1 = .G)) → (w 3 = .A) → (w 4 = .G) → (w 7 = .U) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h477 d bad z x0 x1 x2 x5 x6 x7 x8
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad x3 z u7 x4)
  have u1 : (¬ (w 0 = .A)) := fun z => h36 d bad z u6 u61
  have u41 : (¬ (w 10 = .A)) := fun z => h105 d bad u6 z u78
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h77 d bad u6 x5 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u63 : (¬ (Compatible (w 0) (w 4))) := fun z => h286 d bad z u71 x1 x2
  have u39 : (¬ (w 9 = .C)) := fun z => h179 d bad x6 z u96
  have u3 : (¬ (w 0 = .C)) := fun z => h46 d bad z x6 u63
  have u12 : (¬ (w 2 = .G)) := fun z => h23 d bad z u39
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h378 d bad u6 z u12)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  exact h239 d bad u40 u43 x0

private theorem h479 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → (¬ (w 1 = .A)) → (¬ (w 1 = .G)) → (w 3 = .A) → (w 4 = .G) → (w 7 = .U) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x7 z)
  have u111 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h478 d bad z x0 x1 x2 x3 x4 x5 x6 x7)
  have u62 : (¬ (Compatible (w 0) (w 2))) := fun z => h285 d bad z u111
  have u109 : (¬ (Compatible (w 8) (w 9))) := fun z => h459 d bad z u62 x0 x1
  have u7 : (¬ (w 1 = .C)) := fun z => h473 d bad z u62 x6 x7 x0 x1
  have u40 : (¬ (w 9 = .G)) := fun z => h230 d bad u35 z u109
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad x2 z u7 x3)
  have u11 : (¬ (w 2 = .C)) := fun z => h22 d bad z u40
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h77 d bad u6 x4 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h378 d bad u6 u11 z)
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad u12 z)
  exact h179 d bad x5 u39 u96

private theorem h480 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (¬ (w 13 = .G)) → (¬ (w 11 = .A)) → (¬ (w 13 = .U)) → (¬ (Compatible (w 0) (w 13))) → False := by
  intro x0 x1 x2 x3 x4
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad x0 z
  have u48 : (¬ (w 11 = .G)) := fun z => h283 d bad x0 z
  have u55 : (¬ (w 13 = .C)) := fun z => h67 d bad x0 z x4
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad x2 z u47 u48)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z x3 u55 x1)
  exact h261 d bad u46 u53 u117

private theorem h481 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (w 2 = .G) → False := by
  intro x0 x1
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad x1 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad x0 z)
  have u62 : (Compatible (w 0) (w 2)) := Classical.byContradiction (fun z => h42 d bad x0 x1 z)
  have u111 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h238 d bad u39 u44 z)
  exact h285 d bad u62 u111

private theorem h482 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 10) (w 12)) → (Compatible (w 0) (w 8)) → (w 0 = .G) → (w 1 = .A) → (Compatible (w 1) (w 7)) → (w 9 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h295 d bad z x0
  have u81 : (¬ (Compatible (w 1) (w 13))) := fun z => h319 d bad z x0
  have u82 : (¬ (Compatible (w 1) (w 14))) := fun z => h325 d bad z x0
  have u54 : (¬ (w 13 = .U)) := fun z => h116 d bad x3 z u81
  have u58 : (¬ (w 14 = .U)) := fun z => h120 d bad x3 z u82
  have u45 : (¬ (w 11 = .A)) := fun z => h32 d bad z u58
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h480 d bad x2 z u45 u54 u68)
  have u112 : (¬ (Compatible (w 9) (w 13))) := fun z => h289 d bad x1 x4 z x0
  exact h242 d bad x5 u56 u112

private theorem h483 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 11 = .A)) → (¬ (w 13 = .G)) → (w 0 = .G) → (w 1 = .A) → False := by
  intro x0 x1 x2 x3
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h283 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad x2 z
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad x0 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h108 d bad x3 u46 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u79
  exact h480 d bad x2 x1 x0 u54 u68

private theorem h484 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 13 = .G)) → (¬ (w 12 = .G)) → (w 1 = .A) → (w 2 = .G) → (w 5 = .U) → (w 4 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h481 d bad z x3
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h352 d bad x2 z u3)
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h483 d bad z x0 u4 x2)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u102 : (Compatible (w 5) (w 11)) := Classical.byContradiction (fun z => h201 d bad x4 u45 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h256 d bad u45 z u116
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad u45 z u117
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h120 d bad x2 u58 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h268 d bad z u58 u119
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z x1)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z x0)
  have u98 : (Compatible (w 4) (w 12)) := Classical.byContradiction (fun z => h187 d bad x5 u51 z)
  have u87 : (Compatible (w 2) (w 13)) := Classical.byContradiction (fun z => h143 d bad x3 u55 z)
  exact h321 d bad u82 u87 u98 u102

private theorem h485 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (¬ (w 6 = .C)) → (¬ (w 1 = .G)) → (w 4 = .G) → (¬ (w 3 = .C)) → (¬ (w 3 = .U)) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z x6
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x5 x4 u16)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x6 z u103
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x6 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x0 u70
  have u75 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h409 d bad u35 x4 x1 u31 x0 x5 z)
  have u96 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h179 d bad x3 u39 z)
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h303 d bad z u96
  have u6 : (¬ (w 1 = .U)) := fun z => h77 d bad z u13 u71
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 x2)
  have u3 : (¬ (w 0 = .C)) := fun z => h481 d bad z x0
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h352 d bad u5 z u3)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad u4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h283 d bad u4 z
  have u66 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h59 d bad u4 u35 z)
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h482 d bad z u66 u4 u5 u75 u39
  have u52 : (¬ (w 12 = .G)) := fun z => h250 d bad u43 z u114
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h484 d bad z u52 u5 x0 u22 x3)
  have u115 : (Compatible (w 10) (w 13)) := Classical.byContradiction (fun z => h254 d bad u43 u56 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h266 d bad z u56 u118
  have u82 : (¬ (Compatible (w 1) (w 14))) := fun z => h326 d bad z u115
  have u58 : (¬ (w 14 = .U)) := fun z => h120 d bad u5 z u82
  have u45 : (¬ (w 11 = .A)) := fun z => h32 d bad z u58
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  exact h13 d bad u49 u50 u51 u52

private theorem h486 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .U) → (w 1 = .C) → False := by
  intro x0 x1
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h106 d bad x1 z u78
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z x1 u61
  have u1 : (¬ (w 0 = .A)) := fun z => h277 d bad z x0
  have u2 : (¬ (w 0 = .U)) := fun z => h279 d bad z x0
  exact h1 d bad u1 u2 u3 u4

private theorem h487 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 2 = .A) → False := by
  intro x0 x1
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad x1 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad x0 z)
  have u62 : (Compatible (w 0) (w 2)) := Classical.byContradiction (fun z => h41 d bad x0 x1 z)
  have u111 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h237 d bad u38 u41 z)
  exact h285 d bad u62 u111

private theorem h488 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .C) → (w 2 = .A) → (w 1 = .C) → (w 3 = .A) → (w 4 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h106 d bad x2 z u78
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z x2 u61
  have u2 : (¬ (w 0 = .U)) := fun z => h487 d bad z x1
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad x0 z u116
  have u56 : (¬ (w 13 = .G)) := fun z => h262 d bad x0 z u117
  have u97 : (Compatible (w 4) (w 11)) := Classical.byContradiction (fun z => h183 d bad x4 x0 z)
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h122 d bad x2 u60 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad u82 z
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h326 d bad u82 z
  have u49 : (¬ (w 12 = .A)) := fun z => h249 d bad u42 z u114
  have u53 : (¬ (w 13 = .A)) := fun z => h253 d bad u42 z u115
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u91 : (Compatible (w 3) (w 12)) := Classical.byContradiction (fun z => h156 d bad x3 u50 z)
  have u87 : (Compatible (w 2) (w 13)) := Classical.byContradiction (fun z => h140 d bad x1 u54 z)
  exact h320 d bad u82 u87 u91 u97

private theorem h489 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → (w 0 = .A) → (w 9 = .U) → (w 1 = .C) → (¬ (w 1 = .A)) → (¬ (w 1 = .G)) → (w 3 = .A) → (w 4 = .G) → (w 7 = .U) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad x1 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h110 d bad x3 x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad x0 z u116
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad x0 z u117
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u79
  have u50 : (¬ (w 12 = .U)) := fun z => h60 d bad x1 z u67
  have u54 : (¬ (w 13 = .U)) := fun z => h64 d bad x1 z u68
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h249 d bad u42 u49 z)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h241 d bad x2 u53 z)
  exact h479 d bad u112 u114 x4 x5 x6 x7 x8 x9

private theorem h490 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → (¬ (w 1 = .G)) → (w 3 = .A) → (w 4 = .G) → (w 7 = .U) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad x3 z)
  have u101 : (¬ (Compatible (w 5) (w 9))) := fun z => h363 d bad x4 x1 x3 x2 z
  have u37 : (¬ (w 9 = .A)) := fun z => h197 d bad u22 z u101
  have u10 : (¬ (w 2 = .U)) := fun z => h21 d bad z u37
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z x0 x1
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z x0 x1
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z x2)
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z u7 u61
  have u44 : (¬ (w 10 = .G)) := fun z => h106 d bad u7 z u78
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x0 x1)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad u9 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h486 d bad z u7
  have u2 : (¬ (w 0 = .U)) := fun z => h487 d bad z u9
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u47 : (¬ (w 11 = .C)) := fun z => h488 d bad z u9 u7 x3 x4
  have u48 : (¬ (w 11 = .G)) := fun z => h489 d bad z u1 u38 u7 u5 x2 x3 x4 x5 x6
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad u1 z
  exact h12 d bad u45 u46 u47 u48

private theorem h491 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → (w 6 = .G) → False := by
  intro x0 x1
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x1 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad x0 z)
  have u85 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h134 d bad x0 x1 z)
  have u109 : (Compatible (w 8) (w 9)) := Classical.byContradiction (fun z => h230 d bad u35 u40 z)
  exact h331 d bad u85 u109

private theorem h492 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (¬ (w 1 = .G)) → (¬ (w 2 = .G)) → (¬ (w 4 = .C)) → (w 7 = .U) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x5
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h404 d bad x0 z x3)
  exact h490 d bad u11 x2 x1 x0 u20 x4 x5

private theorem h493 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .C) → (w 4 = .A) → (w 5 = .G) → (w 2 = .A) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h106 d bad x4 z u78
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z x4 u61
  have u2 : (¬ (w 0 = .U)) := fun z => h487 d bad z x3
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad x0 z u116
  have u56 : (¬ (w 13 = .G)) := fun z => h262 d bad x0 z u117
  have u102 : (Compatible (w 5) (w 11)) := Classical.byContradiction (fun z => h203 d bad x2 x0 z)
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h122 d bad x4 u60 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad u82 z
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h326 d bad u82 z
  have u49 : (¬ (w 12 = .A)) := fun z => h249 d bad u42 z u114
  have u53 : (¬ (w 13 = .A)) := fun z => h253 d bad u42 z u115
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u98 : (Compatible (w 4) (w 12)) := Classical.byContradiction (fun z => h184 d bad x1 u50 z)
  have u87 : (Compatible (w 2) (w 13)) := Classical.byContradiction (fun z => h140 d bad x3 u54 z)
  exact h321 d bad u82 u87 u98 u102

private theorem h494 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 1 = .G)) → (¬ (w 2 = .G)) → (¬ (w 3 = .U)) → (¬ (w 4 = .C)) → (w 7 = .U) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x5
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z u11 x1
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z u11 x1
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z x5
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z x0)
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z u7 u61
  have u74 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h90 d bad u7 x5 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h106 d bad u7 z u78
  have u46 : (¬ (w 11 = .U)) := fun z => h486 d bad z u7
  have u106 : (¬ (Compatible (w 7) (w 9))) := fun z => h309 d bad u74 z
  have u3 : (¬ (w 0 = .C)) := fun z => h18 d bad z u44
  have u37 : (¬ (w 9 = .A)) := fun z => h217 d bad x4 z u106
  have u10 : (¬ (w 2 = .U)) := fun z => h21 d bad z u37
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x1)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad u9 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h487 d bad z u9
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad u1 z
  have u65 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h52 d bad u1 x4 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h492 d bad z x0 x1 x3 x4 x5
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 x2 z u16)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad u15 z u88
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h86 d bad u7 u24 z)
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h308 d bad u73 z
  have u18 : (¬ (w 4 = .U)) := fun z => h128 d bad u9 z u84
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 x3 u20)
  have u47 : (¬ (w 11 = .C)) := fun z => h493 d bad z u17 u24 u9 u7
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h110 d bad u7 u48 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad u48 z u116
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad u48 z u117
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u79
  have u50 : (¬ (w 12 = .U)) := fun z => h60 d bad u1 z u67
  have u54 : (¬ (w 13 = .U)) := fun z => h64 d bad u1 z u68
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h249 d bad u42 u49 z)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h241 d bad u38 u53 z)
  exact h288 d bad u65 u74 u112 u114

private theorem h495 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .A) → (¬ (w 13 = .G)) → (Compatible (w 1) (w 14)) → (¬ (w 13 = .C)) → (Compatible (w 8) (w 11)) → (w 2 = .U) → (w 7 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u108 : (Compatible (w 7) (w 12)) := Classical.byContradiction (fun z => h225 d bad x6 x0 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h264 d bad x0 z u118
  have u87 : (¬ (Compatible (w 2) (w 13))) := fun z => h323 d bad x2 z u108 x4
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 x3 x1)
  exact h141 d bad x5 u53 u87

private theorem h496 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 2 = .U) → False := by
  intro x0 x1
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad x1 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad x0 z)
  have u62 : (Compatible (w 0) (w 2)) := Classical.byContradiction (fun z => h40 d bad x0 x1 z)
  have u111 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h236 d bad u37 u42 z)
  exact h285 d bad u62 u111

private theorem h497 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → (w 2 = .U) → (w 1 = .G) → (w 7 = .U) → (w 8 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h38 d bad z x2 u61
  have u43 : (¬ (w 10 = .C)) := fun z => h107 d bad x2 z u78
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u1 : (¬ (w 0 = .A)) := fun z => h496 d bad z x1
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u110 : (Compatible (w 8) (w 11)) := Classical.byContradiction (fun z => h234 d bad x4 x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad x0 z u116
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad x0 z u117
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h123 d bad x2 u59 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad u82 z
  have u49 : (¬ (w 12 = .A)) := fun z => h495 d bad z u56 u82 u55 u110 x1 x3
  have u50 : (¬ (w 12 = .U)) := fun z => h248 d bad u41 z u114
  exact h13 d bad u49 u50 u51 u52

private theorem h498 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .C) → (Compatible (w 0) (w 4)) → (Compatible (w 1) (w 3)) → (w 0 = .U) → (w 9 = .A) → (w 1 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad x3 z)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h111 d bad x5 x0 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad x0 z u116
  have u56 : (¬ (w 13 = .G)) := fun z => h262 d bad x0 z u117
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u79
  have u49 : (¬ (w 12 = .A)) := fun z => h61 d bad x3 z u67
  have u53 : (¬ (w 13 = .A)) := fun z => h65 d bad x3 z u68
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h248 d bad u41 u50 z)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h240 d bad x4 u54 z)
  exact h286 d bad x1 x2 u112 u114

private theorem h499 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (w 11 = .C) → (w 0 = .U) → (w 9 = .A) → (w 1 = .G) → (¬ (w 4 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad x0 z u88
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h79 d bad x4 x0 z)
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u63 : (¬ (Compatible (w 0) (w 4))) := fun z => h498 d bad x1 z u71 x2 x3 x4
  have u18 : (¬ (w 4 = .U)) := fun z => h177 d bad z x3 u96
  have u17 : (¬ (w 4 = .A)) := fun z => h45 d bad x2 z u63
  exact h5 d bad u17 u18 x5 u20

private theorem h500 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .G)) → (¬ (w 3 = .U)) → (¬ (w 4 = .C)) → (w 7 = .U) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x4
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z x4
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x4 z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h494 d bad z x0 x1 x2 x3 x4)
  have u3 : (¬ (w 0 = .C)) := fun z => h38 d bad z u8 u61
  have u43 : (¬ (w 10 = .C)) := fun z => h107 d bad u8 z u78
  have u76 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h99 d bad u8 u35 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h314 d bad u76 z
  have u9 : (¬ (w 2 = .A)) := fun z => h136 d bad z x3 u86
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x0)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad u10 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h496 d bad z u10
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u46 : (¬ (w 11 = .U)) := fun z => h279 d bad u2 z
  have u48 : (¬ (w 11 = .G)) := fun z => h497 d bad z u10 u8 x3 u35
  have u45 : (¬ (w 11 = .A)) := fun z => h278 d bad u2 z
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u15 : (¬ (w 3 = .C)) := fun z => h499 d bad z u47 u2 u37 u8 x2
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h405 d bad z u16 u15 x2)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x1 u15 u16)
  exact h476 d bad u8 u13 u20 x1 x3 x4

private theorem h501 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .U)) → (¬ (w 4 = .C)) → (w 7 = .U) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z x3
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h500 d bad z x0 x1 x2 x3)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad u12 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h468 d bad z u12
  have u8 : (¬ (w 1 = .G)) := fun z => h103 d bad z u39 u77
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h405 d bad z u16 u15 x1)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x0 u15 u16)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h485 d bad u12 z u8 u20 u15 x0 x3)
  have u89 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h148 d bad u13 x2 z)
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h167 d bad u20 u27 z)
  exact h334 d bad u89 u93

private theorem h502 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 4 = .C)) → (w 7 = .U) → (w 6 = .G) → False := by
  intro x0 x1 x2
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x2 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h501 d bad z x0 x1 x2)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h145 d bad u14 z u88
  have u18 : (¬ (w 4 = .U)) := fun z => h161 d bad z u21 u92
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h192 d bad u21 x1 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 x0 z)
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  exact h175 d bad u20 u35 u95

private theorem h503 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 11 = .A)) → (¬ (w 12 = .G)) → (w 0 = .G) → (w 1 = .A) → False := by
  intro x0 x1 x2 x3
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h283 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad x2 z
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h483 d bad x0 z x2 x3)
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad x0 z u47 u48)
  have u51 : (¬ (w 12 = .C)) := fun z => h266 d bad z u56 u118
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  exact h13 d bad u49 u50 u51 x1

private theorem h504 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (w 7 = .U) → (w 6 = .G) → False := by
  intro x0 x1 x2
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h502 d bad z x1 x2)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h474 d bad u19 z x1 x2)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x2 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x0 u70
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h444 d bad x0 z u7 u19 u21)
  have u3 : (¬ (w 0 = .C)) := fun z => h481 d bad z x0
  have u75 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h92 d bad u5 x1 z)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h352 d bad u5 z u3)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u66 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h59 d bad u4 u35 z)
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h482 d bad z u66 u4 u5 u75 u39
  have u52 : (¬ (w 12 = .G)) := fun z => h250 d bad u43 z u114
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h503 d bad z u52 u4 u5)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u107 : (Compatible (w 7) (w 11)) := Classical.byContradiction (fun z => h221 d bad x1 u45 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h256 d bad u45 z u116
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad u45 z u117
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h120 d bad u5 u58 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h268 d bad z u58 u119
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h326 d bad u82 z
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u56 : (¬ (w 13 = .G)) := fun z => h254 d bad u43 z u115
  have u104 : (Compatible (w 6) (w 12)) := Classical.byContradiction (fun z => h211 d bad x2 u51 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u87 : (¬ (Compatible (w 2) (w 13))) := fun z => h322 d bad u82 z u104 u107
  exact h143 d bad x0 u55 u87

private theorem h505 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .U) → (w 6 = .G) → False := by
  intro x0 x1
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x1
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x1 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h502 d bad z x0 x1)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h474 d bad u19 z x0 x1)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h460 d bad z u14 u21
  have u12 : (¬ (w 2 = .G)) := fun z => h504 d bad z x0 x1
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z u11 u12
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z u11 u12
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad u10 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h496 d bad z u10
  have u106 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h217 d bad x0 u37 z)
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h309 d bad z u106
  have u7 : (¬ (w 1 = .C)) := fun z => h90 d bad z x1 u74
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h38 d bad z u8 u61
  have u43 : (¬ (w 10 = .C)) := fun z => h107 d bad u8 z u78
  have u48 : (¬ (w 11 = .G)) := fun z => h497 d bad z u10 u8 x0 u35
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h278 d bad u2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h279 d bad u2 z
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h111 d bad u8 u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad u47 z u116
  have u56 : (¬ (w 13 = .G)) := fun z => h262 d bad u47 z u117
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u79
  have u49 : (¬ (w 12 = .A)) := fun z => h61 d bad u2 z u67
  have u53 : (¬ (w 13 = .A)) := fun z => h65 d bad u2 z u68
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h248 d bad u41 u50 z)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h240 d bad u37 u54 z)
  exact h446 d bad u8 u1 u19 u21 u112 u114

private theorem h507 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 10) (w 12)) → (w 12 = .U) → (¬ (w 13 = .G)) → (¬ (w 11 = .A)) → (¬ (w 0 = .A)) → (w 9 = .A) → (w 1 = .C) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u57 : (¬ (w 14 = .A)) := fun z => h269 d bad x1 z u119
  have u46 : (¬ (w 11 = .U)) := fun z => h33 d bad z u57
  have u53 : (¬ (w 13 = .A)) := fun z => h265 d bad x1 z u118
  have u82 : (¬ (Compatible (w 1) (w 14))) := fun z => h325 d bad z x0
  have u60 : (¬ (w 14 = .G)) := fun z => h122 d bad x6 z u82
  have u47 : (¬ (w 11 = .C)) := fun z => h34 d bad z u60
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad x3 u46 u47 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad u48 z u117
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 x2)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h240 d bad x5 u54 z)
  exact h464 d bad x6 x4 x5 x7 u112 x0

private theorem h508 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (w 3 = .A) → False := by
  intro x0 x1
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad x1 z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad x0 z)
  have u83 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h125 d bad x0 x1 z)
  have u101 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h197 d bad u22 u37 z)
  exact h328 d bad u83 u101

private theorem h512 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .U) → (w 1 = .U) → (w 2 = .G) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u1 : (¬ (w 0 = .A)) := fun z => h36 d bad z x1 u61
  have u3 : (¬ (w 0 = .C)) := fun z => h481 d bad z x2
  have u41 : (¬ (w 10 = .A)) := fun z => h105 d bad x1 z u78
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x3 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x3 z u103
  have u30 : (¬ (w 7 = .U)) := fun z => h505 d bad z x3
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad x0 z u116
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad x0 z u117
  have u107 : (Compatible (w 7) (w 11)) := Classical.byContradiction (fun z => h220 d bad u29 x0 z)
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h121 d bad x1 u57 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad u82 z
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h326 d bad u82 z
  have u52 : (¬ (w 12 = .G)) := fun z => h250 d bad u43 z u114
  have u56 : (¬ (w 13 = .G)) := fun z => h254 d bad u43 z u115
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u104 : (Compatible (w 6) (w 12)) := Classical.byContradiction (fun z => h211 d bad x3 u51 z)
  have u87 : (Compatible (w 2) (w 13)) := Classical.byContradiction (fun z => h143 d bad x2 u55 z)
  exact h322 d bad u82 u87 u104 u107

private theorem h513 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (w 4 = .C) → (w 6 = .G) → False := by
  intro x0 x1 x2
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x2 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x2 z u103
  have u30 : (¬ (w 7 = .U)) := fun z => h505 d bad z x2
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u24 : (¬ (w 5 = .G)) := fun z => h162 d bad x1 z u92
  have u15 : (¬ (w 3 = .C)) := fun z => h26 d bad z u24
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z x2
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h166 d bad x1 x2 z)
  have u89 : (¬ (Compatible (w 3) (w 7))) := fun z => h334 d bad z u93
  have u14 : (¬ (w 3 = .U)) := fun z => h149 d bad z u29 u89
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h193 d bad u22 u29 z)
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u36 : (¬ (w 8 = .G)) := fun z => h174 d bad x1 z u95
  have u27 : (¬ (w 6 = .C)) := fun z => h30 d bad z u36
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x0 u70
  have u3 : (¬ (w 0 = .C)) := fun z => h481 d bad z x0
  have u84 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h131 d bad x0 x1 z)
  have u75 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h467 d bad x1 u29 z u27 x0 x2)
  have u8 : (¬ (w 1 = .G)) := fun z => h103 d bad z u39 u77
  have u73 : (¬ (Compatible (w 1) (w 5))) := fun z => h308 d bad z u84
  have u5 : (¬ (w 1 = .A)) := fun z => h84 d bad z u22 u73
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u1 : (¬ (w 0 = .A)) := fun z => h36 d bad z u6 u61
  have u41 : (¬ (w 10 = .A)) := fun z => h105 d bad u6 z u78
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad u4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h283 d bad u4 z
  have u66 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h59 d bad u4 u35 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h512 d bad z u6 x0 x2
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h109 d bad u6 u45 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h256 d bad u45 z u116
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad u45 z u117
  have u49 : (¬ (w 12 = .A)) := fun z => h268 d bad z u58 u119
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u79
  have u51 : (¬ (w 12 = .C)) := fun z => h63 d bad u4 z u67
  have u55 : (¬ (w 13 = .C)) := fun z => h67 d bad u4 z u68
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h250 d bad u43 u52 z)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h242 d bad u39 u56 z)
  exact h289 d bad u66 u75 u112 u114

private theorem h514 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .G) → (w 0 = .A) → False := by
  intro x0 x1
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h277 d bad x1 z
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h262 d bad z x0 u117
  have u59 : (¬ (w 14 = .C)) := fun z => h275 d bad x0 z u120
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  exact h35 d bad u48 u59

private theorem h515 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → (w 4 = .C) → (w 6 = .G) → False := by
  intro x0 x1 x2
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x2
  have u24 : (¬ (w 5 = .G)) := fun z => h162 d bad x1 z u92
  have u15 : (¬ (w 3 = .C)) := fun z => h26 d bad z u24
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z x2
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x2 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x2 z u103
  have u30 : (¬ (w 7 = .U)) := fun z => h505 d bad z x2
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h166 d bad x1 x2 z)
  have u89 : (¬ (Compatible (w 3) (w 7))) := fun z => h334 d bad z u93
  have u14 : (¬ (w 3 = .U)) := fun z => h149 d bad z u29 u89
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u10 : (¬ (w 2 = .U)) := fun z => h508 d bad z u13
  have u12 : (¬ (w 2 = .G)) := fun z => h513 d bad z x1 x2
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u2 : (¬ (w 0 = .U)) := fun z => h487 d bad z u9
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z u11 u12
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z u11 u12
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad u9 z)
  have u106 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h216 d bad u29 u38 z)
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h309 d bad z u106
  have u7 : (¬ (w 1 = .C)) := fun z => h90 d bad z x2 u74
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h38 d bad z u8 u61
  have u43 : (¬ (w 10 = .C)) := fun z => h107 d bad u8 z u78
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u56 : (¬ (w 13 = .G)) := fun z => h514 d bad z u1
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u110 : (Compatible (w 8) (w 11)) := Classical.byContradiction (fun z => h234 d bad u35 x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad x0 z u116
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad x0 z u117
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h123 d bad u8 u59 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad u82 z
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h326 d bad u82 z
  have u49 : (¬ (w 12 = .A)) := fun z => h249 d bad u42 z u114
  have u53 : (¬ (w 13 = .A)) := fun z => h253 d bad u42 z u115
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u108 : (Compatible (w 7) (w 12)) := Classical.byContradiction (fun z => h224 d bad u29 u50 z)
  have u87 : (Compatible (w 2) (w 13)) := Classical.byContradiction (fun z => h140 d bad u9 u54 z)
  exact h323 d bad u82 u87 u108 u110

private theorem h516 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (w 6 = .G) → False := by
  intro x0 x1
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x1 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x1 z u103
  have u30 : (¬ (w 7 = .U)) := fun z => h505 d bad z x1
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x1
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z x1
  have u24 : (¬ (w 5 = .G)) := fun z => h162 d bad x0 z u92
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h166 d bad x0 x1 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h26 d bad z u24
  have u89 : (¬ (Compatible (w 3) (w 7))) := fun z => h334 d bad z u93
  have u14 : (¬ (w 3 = .U)) := fun z => h149 d bad z u29 u89
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h508 d bad z u13
  have u12 : (¬ (w 2 = .G)) := fun z => h513 d bad z x0 x1
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z u11 u12
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z u11 u12
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad u9 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h487 d bad z u9
  have u106 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h216 d bad u29 u38 z)
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h309 d bad z u106
  have u7 : (¬ (w 1 = .C)) := fun z => h90 d bad z x1 u74
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h38 d bad z u8 u61
  have u43 : (¬ (w 10 = .C)) := fun z => h107 d bad u8 z u78
  have u72 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h83 d bad u8 x0 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad u1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h277 d bad u1 z
  have u64 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h48 d bad u1 u22 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h514 d bad z u1
  have u48 : (¬ (w 11 = .G)) := fun z => h515 d bad z x0 x1
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h111 d bad u8 u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad u47 z u116
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u79
  have u50 : (¬ (w 12 = .U)) := fun z => h60 d bad u1 z u67
  have u54 : (¬ (w 13 = .U)) := fun z => h64 d bad u1 z u68
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h249 d bad u42 u49 z)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h241 d bad u38 u53 z)
  exact h287 d bad u64 u72 u112 u114

private theorem h517 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .U) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → (w 1 = .G) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h107 d bad x3 z u78
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u3 : (¬ (w 0 = .C)) := fun z => h38 d bad z x3 u61
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x4
  have u39 : (¬ (w 9 = .C)) := fun z => h103 d bad x3 z u77
  have u12 : (¬ (w 2 = .G)) := fun z => h23 d bad z u39
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x4 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x4 z u103
  have u30 : (¬ (w 7 = .U)) := fun z => h505 d bad z x4
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u76 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h99 d bad x3 u35 z)
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h314 d bad u76 z
  have u10 : (¬ (w 2 = .U)) := fun z => h137 d bad z u29 u86
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u2 : (¬ (w 0 = .U)) := fun z => h487 d bad z u9
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u19 : (¬ (w 4 = .C)) := fun z => h516 d bad z x4
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z x4
  have u17 : (¬ (w 4 = .A)) := fun z => h160 d bad z x0 u92
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h193 d bad x0 u29 z)
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u20 : (¬ (w 4 = .G)) := fun z => h175 d bad z u35 u95
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h405 d bad u20 u16 z u19)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h79 d bad x3 u15 z)
  have u63 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h44 d bad u1 u18 z)
  exact h286 d bad u63 u71 x1 x2

private theorem h518 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (Compatible (w 9) (w 13)) → (Compatible (w 10) (w 12)) → (w 0 = .A) → (w 9 = .U) → (w 1 = .G) → (¬ (w 4 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad x0 z u88
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h79 d bad x5 x0 z)
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u63 : (¬ (Compatible (w 0) (w 4))) := fun z => h286 d bad z u71 x1 x2
  have u17 : (¬ (w 4 = .A)) := fun z => h176 d bad z x4 u96
  have u18 : (¬ (w 4 = .U)) := fun z => h44 d bad x3 z u63
  exact h5 d bad u17 u18 x6 u20

private theorem h519 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (¬ (w 11 = .G)) → (¬ (w 13 = .G)) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u19 : (¬ (w 4 = .C)) := fun z => h516 d bad z x3
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x3 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x3 z u103
  have u30 : (¬ (w 7 = .U)) := fun z => h505 d bad z x3
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x3
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z x3
  have u3 : (¬ (w 0 = .C)) := fun z => h38 d bad z x0 u61
  have u39 : (¬ (w 9 = .C)) := fun z => h103 d bad x0 z u77
  have u43 : (¬ (w 10 = .C)) := fun z => h107 d bad x0 z u78
  have u76 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h99 d bad x0 u35 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h23 d bad z u39
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h314 d bad u76 z
  have u10 : (¬ (w 2 = .U)) := fun z => h137 d bad z u29 u86
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad u9 z)
  have u2 : (¬ (w 0 = .U)) := fun z => h487 d bad z u9
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h276 d bad u1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h277 d bad u1 z
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z x1)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h111 d bad x0 u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad u47 z u116
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u79
  have u50 : (¬ (w 12 = .U)) := fun z => h60 d bad u1 z u67
  have u54 : (¬ (w 13 = .U)) := fun z => h64 d bad u1 z u68
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 x2)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h249 d bad u42 u49 z)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h241 d bad u38 u53 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h517 d bad z u112 u114 x0 x3
  have u13 : (¬ (w 3 = .A)) := fun z => h24 d bad z u22
  have u15 : (¬ (w 3 = .C)) := fun z => h518 d bad z u112 u114 u1 u38 x0 u19
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  exact h460 d bad u9 u14 u21

private theorem h520 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .A) → (Compatible (w 10) (w 12)) → (¬ (w 1 = .G)) → (¬ (w 11 = .G)) → False := by
  intro x0 x1 x2 x3
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u82 : (¬ (Compatible (w 1) (w 14))) := fun z => h325 d bad z x1
  have u81 : (¬ (Compatible (w 1) (w 13))) := fun z => h319 d bad z x1
  have u6 : (¬ (w 1 = .U)) := fun z => h117 d bad z x0 u81
  have u46 : (¬ (w 11 = .U)) := fun z => h261 d bad z x0 u117
  have u58 : (¬ (w 14 = .U)) := fun z => h272 d bad x0 z u120
  have u45 : (¬ (w 11 = .A)) := fun z => h32 d bad z u58
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z x3)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h280 d bad z u47
  have u4 : (¬ (w 0 = .G)) := fun z => h282 d bad z u47
  have u7 : (¬ (w 1 = .C)) := fun z => h122 d bad z u60 u82
  have u5 : (¬ (w 1 = .A)) := fun z => h352 d bad z u4 u3
  exact h2 d bad u5 u6 u7 x2

private theorem h521 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .U) → (¬ (w 0 = .C)) → (¬ (w 0 = .G)) → False := by
  intro x0 x1 x2
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u1 : (¬ (w 0 = .A)) := fun z => h36 d bad z x0 u61
  have u41 : (¬ (w 10 = .A)) := fun z => h105 d bad x0 z u78
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z x1 x2)
  exact h17 d bad u2 u41

private theorem h522 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 0 = .C)) → (¬ (w 0 = .G)) → (¬ (Compatible (w 1) (w 14))) → (¬ (w 1 = .G)) → (¬ (w 11 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u5 : (¬ (w 1 = .A)) := fun z => h352 d bad z x1 x0
  have u6 : (¬ (w 1 = .U)) := fun z => h521 d bad z x0 x1
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z x3)
  have u46 : (¬ (w 11 = .U)) := fun z => h486 d bad z u7
  have u60 : (¬ (w 14 = .G)) := fun z => h122 d bad u7 z x2
  have u47 : (¬ (w 11 = .C)) := fun z => h34 d bad z u60
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 x4)
  have u1 : (¬ (w 0 = .A)) := fun z => h276 d bad z u45
  have u2 : (¬ (w 0 = .U)) := fun z => h278 d bad z u45
  exact h1 d bad u1 u2 x0 x1

private theorem h523 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → (¬ (w 1 = .G)) → (¬ (w 2 = .C)) → False := by
  intro x0 x1 x2
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad x0 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h481 d bad x0 z
  have u7 : (¬ (w 1 = .C)) := fun z => h106 d bad z u44 u78
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z x2 u12
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z x2 u12
  exact h2 d bad u5 u6 u7 x1

private theorem h524 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 10) (w 12)) → (¬ (w 0 = .C)) → (¬ (w 1 = .G)) → (¬ (w 11 = .G)) → (¬ (w 13 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h295 d bad z x0
  have u82 : (¬ (Compatible (w 1) (w 14))) := fun z => h325 d bad z x0
  have u53 : (¬ (w 13 = .A)) := fun z => h520 d bad z x0 x2 x3
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h522 d bad x1 z u82 x2 x3)
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad u4 z
  have u55 : (¬ (w 13 = .C)) := fun z => h67 d bad u4 z u68
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 x4)
  have u45 : (¬ (w 11 = .A)) := fun z => h260 d bad z u54 u117
  have u57 : (¬ (w 14 = .A)) := fun z => h273 d bad u54 z u120
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 x3)
  exact h33 d bad u46 u57

private theorem h525 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 11 = .A)) → (¬ (Compatible (w 1) (w 14))) → (w 0 = .G) → (¬ (w 1 = .G)) → (¬ (w 11 = .G)) → (¬ (w 13 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad x2 z
  have u7 : (¬ (w 1 = .C)) := fun z => h39 d bad x2 z u61
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad x0 z u47 x4)
  have u5 : (¬ (w 1 = .A)) := fun z => h483 d bad x0 x5 x2 z
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 x3)
  exact h121 d bad u6 u57 x1

private theorem h526 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 1) (w 14))) → (w 0 = .G) → (¬ (w 1 = .G)) → (¬ (w 11 = .G)) → (¬ (w 13 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h39 d bad x1 z u61
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h525 d bad z x0 x1 x2 x3 x4)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad u45 z u117
  have u5 : (¬ (w 1 = .A)) := fun z => h120 d bad z u58 x0
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z x4)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 x2)
  have u68 : (Compatible (w 0) (w 13)) := Classical.byContradiction (fun z => h67 d bad x1 u55 z)
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h109 d bad u6 u45 z)
  exact h292 d bad u68 u79

private theorem h527 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 1 = .U)) → (¬ (w 12 = .G)) → (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → (¬ (w 13 = .G)) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u19 : (¬ (w 4 = .C)) := fun z => h516 d bad z x5
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x5
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z x5
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z x0 x2 x3)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h416 d bad u5 u11 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h468 d bad z u12
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h405 d bad z u16 u15 u19)
  have u14 : (¬ (w 3 = .U)) := fun z => h451 d bad u12 u20 x0 z
  have u22 : (¬ (w 5 = .U)) := fun z => h484 d bad x4 x1 u5 u12 z u20
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  exact h24 d bad u13 u22

private theorem h528 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (¬ (w 11 = .G)) → (¬ (w 13 = .G)) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h519 d bad z x1 x2 x3
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x3
  have u3 : (¬ (w 0 = .C)) := fun z => h523 d bad z u8 u11
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h524 d bad z u3 u8 x1 x2
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h39 d bad x0 z u61
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad x0 z
  have u52 : (¬ (w 12 = .G)) := fun z => h250 d bad u43 z u114
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h527 d bad z u52 u7 u8 x2 x3)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h378 d bad u6 u11 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h512 d bad z u6 u12 x3
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 x1)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad u45 z u117
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h109 d bad u6 u45 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z x2)
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u79
  exact h67 d bad x0 u55 u68

private theorem h529 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .C)) → (Compatible (w 2) (w 13)) → (w 12 = .A) → (w 11 = .C) → (¬ (w 3 = .A)) → (Compatible (w 1) (w 14)) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u19 : (¬ (w 4 = .C)) := fun z => h516 d bad z x6
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z x6
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h405 d bad z u16 x0 u19)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad x4 z x0 u16)
  have u97 : (Compatible (w 4) (w 11)) := Classical.byContradiction (fun z => h183 d bad u20 x3 z)
  have u91 : (Compatible (w 3) (w 12)) := Classical.byContradiction (fun z => h157 d bad u14 x2 z)
  exact h320 d bad x5 x1 u91 u97

private theorem h530 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 11 = .G)) → (¬ (w 13 = .G)) → (w 6 = .G) → False := by
  intro x0 x1 x2
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u19 : (¬ (w 4 = .C)) := fun z => h516 d bad z x2
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x2 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x2 z u103
  have u30 : (¬ (w 7 = .U)) := fun z => h505 d bad z x2
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x2
  have u8 : (¬ (w 1 = .G)) := fun z => h519 d bad z x0 x1 x2
  have u3 : (¬ (w 0 = .C)) := fun z => h523 d bad z u8 u11
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h524 d bad z u3 u8 x0 x1
  have u4 : (¬ (w 0 = .G)) := fun z => h528 d bad z x0 x1 x2
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h522 d bad u3 u4 z u8 x0)
  have u5 : (¬ (w 1 = .A)) := fun z => h352 d bad z u4 u3
  have u6 : (¬ (w 1 = .U)) := fun z => h521 d bad z u3 u4
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h326 d bad u82 z
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u12 : (¬ (w 2 = .G)) := fun z => h74 d bad u7 z u70
  have u74 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h90 d bad u7 x2 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h486 d bad z u7
  have u106 : (¬ (Compatible (w 7) (w 9))) := fun z => h309 d bad u74 z
  have u38 : (¬ (w 9 = .U)) := fun z => h216 d bad u29 z u106
  have u9 : (¬ (w 2 = .A)) := fun z => h20 d bad z u38
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u1 : (¬ (w 0 = .A)) := fun z => h496 d bad z u10
  have u13 : (¬ (w 3 = .A)) := fun z => h508 d bad u10 z
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h278 d bad u2 z
  have u50 : (¬ (w 12 = .U)) := fun z => h248 d bad u41 z u114
  have u54 : (¬ (w 13 = .U)) := fun z => h252 d bad u41 z u115
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z x0)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad u47 z u116
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 x1)
  have u87 : (Compatible (w 2) (w 13)) := Classical.byContradiction (fun z => h141 d bad u10 u53 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h529 d bad z u87 u49 u47 u13 u82 x2)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad u15 z u88
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h86 d bad u7 u24 z)
  have u102 : (Compatible (w 5) (w 11)) := Classical.byContradiction (fun z => h203 d bad u24 u47 z)
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h308 d bad u73 z
  have u98 : (¬ (Compatible (w 4) (w 12))) := fun z => h321 d bad u82 u87 z u102
  have u17 : (¬ (w 4 = .A)) := fun z => h129 d bad u10 z u84
  have u18 : (¬ (w 4 = .U)) := fun z => h185 d bad z u49 u98
  exact h5 d bad u17 u18 u19 u20

private theorem h531 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .C) → (¬ (w 13 = .G)) → (w 6 = .G) → False := by
  intro x0 x1 x2
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h530 d bad z x1 x2)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u4 : (¬ (w 0 = .G)) := fun z => h283 d bad z u48
  have u3 : (¬ (w 0 = .C)) := fun z => h281 d bad z u48
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad u48 z u116
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x2 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x2 z u103
  have u30 : (¬ (w 7 = .U)) := fun z => h505 d bad z x2
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x2
  have u12 : (¬ (w 2 = .G)) := fun z => h74 d bad x0 z u70
  have u74 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h90 d bad x0 x2 z)
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h110 d bad x0 u48 z)
  have u106 : (¬ (Compatible (w 7) (w 9))) := fun z => h309 d bad u74 z
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u38 : (¬ (w 9 = .U)) := fun z => h216 d bad u29 z u106
  have u9 : (¬ (w 2 = .A)) := fun z => h20 d bad z u38
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad u10 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h496 d bad z u10
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h278 d bad u2 z
  have u49 : (¬ (w 12 = .A)) := fun z => h61 d bad u2 z u67
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h507 d bad z u50 x1 u45 u1 u37 x0 x2
  exact h248 d bad u41 u50 u114

private theorem h532 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 13 = .G)) → (w 6 = .G) → False := by
  intro x0 x1
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x1 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x1 z u103
  have u30 : (¬ (w 7 = .U)) := fun z => h505 d bad z x1
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x1
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h530 d bad z x0 x1)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u110 : (Compatible (w 8) (w 11)) := Classical.byContradiction (fun z => h234 d bad u35 u48 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad u48 z u116
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad u48 z u117
  have u3 : (¬ (w 0 = .C)) := fun z => h281 d bad z u48
  have u4 : (¬ (w 0 = .G)) := fun z => h283 d bad z u48
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u5 : (¬ (w 1 = .A)) := fun z => h352 d bad z u4 u3
  have u6 : (¬ (w 1 = .U)) := fun z => h521 d bad z u3 u4
  have u7 : (¬ (w 1 = .C)) := fun z => h531 d bad z x0 x1
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h103 d bad u8 z u77
  have u76 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h99 d bad u8 u35 z)
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h123 d bad u8 u59 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h23 d bad z u39
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h314 d bad u76 z
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad u82 z
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h326 d bad u82 z
  have u10 : (¬ (w 2 = .U)) := fun z => h137 d bad z u29 u86
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u2 : (¬ (w 0 = .U)) := fun z => h487 d bad z u9
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h253 d bad u42 z u115
  have u49 : (¬ (w 12 = .A)) := fun z => h249 d bad u42 z u114
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 x0)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u87 : (Compatible (w 2) (w 13)) := Classical.byContradiction (fun z => h140 d bad u9 u54 z)
  have u108 : (Compatible (w 7) (w 12)) := Classical.byContradiction (fun z => h224 d bad u29 u50 z)
  exact h323 d bad u82 u87 u108 u110

private theorem h533 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .G) → (w 6 = .G) → False := by
  intro x0 x1
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h532 d bad z x1)
  have u1 : (¬ (w 0 = .A)) := fun z => h514 d bad u56 z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x1 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x1 z u103
  have u30 : (¬ (w 7 = .U)) := fun z => h505 d bad z x1
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x1
  have u3 : (¬ (w 0 = .C)) := fun z => h38 d bad z x0 u61
  have u39 : (¬ (w 9 = .C)) := fun z => h103 d bad x0 z u77
  have u43 : (¬ (w 10 = .C)) := fun z => h107 d bad x0 z u78
  have u76 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h99 d bad x0 u35 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h23 d bad z u39
  have u4 : (¬ (w 0 = .G)) := fun z => h19 d bad z u43
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h314 d bad u76 z
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u10 : (¬ (w 2 = .U)) := fun z => h137 d bad z u29 u86
  have u9 : (¬ (w 2 = .A)) := fun z => h487 d bad u2 z
  exact h3 d bad u9 u10 u11 u12

private theorem h534 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (w 13 = .G) → False := by
  intro x0 x1
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u59 : (¬ (w 14 = .C)) := fun z => h275 d bad x1 z u120
  have u48 : (¬ (w 11 = .G)) := fun z => h35 d bad z u59
  have u47 : (¬ (w 11 = .C)) := fun z => h262 d bad z x1 u117
  have u45 : (¬ (w 11 = .A)) := fun z => h278 d bad x0 z
  have u46 : (¬ (w 11 = .U)) := fun z => h279 d bad x0 z
  exact h12 d bad u45 u46 u47 u48

private theorem h535 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 1 = .U)) → (w 6 = .G) → False := by
  intro x0 x1
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h532 d bad z x1)
  have u1 : (¬ (w 0 = .A)) := fun z => h514 d bad u56 z
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x1
  have u8 : (¬ (w 1 = .G)) := fun z => h533 d bad z x1
  have u3 : (¬ (w 0 = .C)) := fun z => h523 d bad z u8 u11
  have u2 : (¬ (w 0 = .U)) := fun z => h534 d bad z u56
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h39 d bad u4 z u61
  have u19 : (¬ (w 4 = .C)) := fun z => h516 d bad z x1
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x1 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x1 z u103
  have u30 : (¬ (w 7 = .U)) := fun z => h505 d bad z x1
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u16 : (¬ (w 3 = .G)) := fun z => h403 d bad z x1
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z x0 u7 u8)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h416 d bad u5 u11 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h468 d bad z u12
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h405 d bad z u16 u15 u19)
  have u95 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h175 d bad u20 u35 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h451 d bad u12 u20 x0 z
  have u100 : (¬ (Compatible (w 5) (w 7))) := fun z => h343 d bad u95 z
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u22 : (¬ (w 5 = .U)) := fun z => h193 d bad z u29 u100
  exact h24 d bad u13 u22

private theorem h536 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .G) → False := by
  intro x0
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h207 d bad x0 z u103
  have u32 : (¬ (w 7 = .G)) := fun z => h215 d bad z u35 u105
  have u11 : (¬ (w 2 = .C)) := fun z => h491 d bad z x0
  have u30 : (¬ (w 7 = .U)) := fun z => h505 d bad z x0
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h532 d bad z x0)
  have u47 : (¬ (w 11 = .C)) := fun z => h262 d bad z u56 u117
  have u51 : (¬ (w 12 = .C)) := fun z => h266 d bad z u56 u118
  have u59 : (¬ (w 14 = .C)) := fun z => h275 d bad u56 z u120
  have u1 : (¬ (w 0 = .A)) := fun z => h514 d bad u56 z
  have u48 : (¬ (w 11 = .G)) := fun z => h35 d bad z u59
  have u8 : (¬ (w 1 = .G)) := fun z => h533 d bad z x0
  have u3 : (¬ (w 0 = .C)) := fun z => h523 d bad z u8 u11
  have u2 : (¬ (w 0 = .U)) := fun z => h534 d bad z u56
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u66 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h59 d bad u4 u35 z)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h535 d bad z x0)
  have u75 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h93 d bad u6 u29 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h378 d bad u6 u11 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad u12 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h512 d bad z u6 u12 x0
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h242 d bad u39 u56 z)
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h289 d bad u66 u75 u112 z
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h256 d bad u45 z u116
  have u52 : (¬ (w 12 = .G)) := fun z => h250 d bad u43 z u114
  have u49 : (¬ (w 12 = .A)) := fun z => h268 d bad z u58 u119
  exact h13 d bad u49 u50 u51 u52

private theorem h537 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (w 2 = .G) → False := by
  intro x0 x1
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad x1 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u85 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h135 d bad x1 x0 z)
  have u109 : (Compatible (w 8) (w 9)) := Classical.byContradiction (fun z => h231 d bad u36 u39 z)
  exact h331 d bad u85 u109

private theorem h539 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .A) → (¬ (w 13 = .G)) → (w 0 = .G) → (w 1 = .U) → False := by
  intro x0 x1 x2 x3
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad x0 z u117
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h109 d bad x3 x0 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z x1)
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u79
  exact h67 d bad x2 u55 u68

private theorem h544 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .G) → (Compatible (w 2) (w 13)) → (w 12 = .C) → (w 11 = .A) → (w 1 = .A) → (w 2 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad x3 z)
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h120 d bad x4 u58 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h537 d bad z x5
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad x5 z)
  have u106 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h219 d bad x0 u39 z)
  have u108 : (Compatible (w 7) (w 12)) := Classical.byContradiction (fun z => h227 d bad x0 x2 z)
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h309 d bad z u106
  have u110 : (¬ (Compatible (w 8) (w 11))) := fun z => h323 d bad u82 x1 u108 z
  have u26 : (¬ (w 6 = .U)) := fun z => h88 d bad x4 z u74
  have u34 : (¬ (w 8 = .U)) := fun z => h233 d bad z x3 u110
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  exact h28 d bad u25 u34

private theorem h545 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (¬ (w 3 = .U)) → (w 1 = .A) → (w 2 = .G) → False := by
  intro x0 x1 x2 x3
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h468 d bad z x3
  have u16 : (¬ (w 3 = .G)) := fun z => h147 d bad z x0 u88
  have u84 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h131 d bad x3 x0 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x1 u15 u16)
  have u73 : (¬ (Compatible (w 1) (w 5))) := fun z => h308 d bad z u84
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  exact h84 d bad x2 u22 u73

private theorem h546 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → (¬ (w 4 = .C)) → (¬ (w 13 = .G)) → (¬ (w 12 = .G)) → (w 1 = .A) → (w 2 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad x0 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h404 d bad x0 z x1)
  exact h484 d bad x2 x3 x4 x5 u22 u20

private theorem h547 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .A) → (w 10 = .C) → (w 1 = .A) → (w 2 = .G) → False := by
  intro x0 x1 x2 x3
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h537 d bad z x3
  have u15 : (¬ (w 3 = .C)) := fun z => h468 d bad z x3
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h256 d bad x0 z u116
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad x0 z u117
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h120 d bad x2 u58 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h268 d bad z u58 u119
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad u82 z
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h326 d bad u82 z
  have u52 : (¬ (w 12 = .G)) := fun z => h250 d bad x1 z u114
  have u56 : (¬ (w 13 = .G)) := fun z => h254 d bad x1 z u115
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u87 : (Compatible (w 2) (w 13)) := Classical.byContradiction (fun z => h143 d bad x3 u55 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h544 d bad z u87 u51 x0 x2 x3
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h400 d bad u32 u28 u27 z)
  have u86 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h139 d bad x3 u31 z)
  have u76 : (¬ (Compatible (w 1) (w 8))) := fun z => h314 d bad z u86
  have u34 : (¬ (w 8 = .U)) := fun z => h96 d bad x2 z u76
  have u25 : (¬ (w 6 = .A)) := fun z => h28 d bad z u34
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u14 : (¬ (w 3 = .U)) := fun z => h448 d bad u26 z
  have u19 : (¬ (w 4 = .C)) := fun z => h545 d bad z u14 x2 x3
  have u13 : (¬ (w 3 = .A)) := fun z => h546 d bad z u19 u56 u52 x2 x3
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad u16 z)
  have u91 : (Compatible (w 3) (w 12)) := Classical.byContradiction (fun z => h159 d bad u16 u51 z)
  have u89 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h151 d bad u16 u31 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h163 d bad z u23 u92
  have u97 : (¬ (Compatible (w 4) (w 11))) := fun z => h320 d bad u82 u87 u91 z
  have u93 : (¬ (Compatible (w 4) (w 6))) := fun z => h334 d bad u89 z
  have u18 : (¬ (w 4 = .U)) := fun z => h181 d bad z x0 u97
  have u17 : (¬ (w 4 = .A)) := fun z => h164 d bad z u26 u93
  exact h5 d bad u17 u18 u19 u20

private theorem h548 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 6)) → (Compatible (w 10) (w 12)) → (Compatible (w 9) (w 13)) → (w 0 = .G) → (w 2 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h537 d bad z x4
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad x4 z)
  have u106 : (¬ (Compatible (w 7) (w 9))) := fun z => h309 d bad x0 z
  have u65 : (¬ (Compatible (w 0) (w 7))) := fun z => h288 d bad z x0 x2 x1
  have u32 : (¬ (w 7 = .G)) := fun z => h219 d bad z u39 u106
  have u31 : (¬ (w 7 = .C)) := fun z => h55 d bad x3 z u65
  exact h400 d bad u32 u28 u27 u31

private theorem h549 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 1 = .U)) → (w 2 = .G) → (¬ (w 0 = .C)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2 x3
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h537 d bad z x1
  have u15 : (¬ (w 3 = .C)) := fun z => h468 d bad z x1
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x1 u70
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad x1 z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z x0 u7 x3)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h352 d bad u5 z x2)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h547 d bad z u43 u5 x1
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h483 d bad u45 z u4 u5)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h503 d bad u45 z u4 u5)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h242 d bad u39 u56 z)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h250 d bad u43 u52 z)
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h548 d bad z u114 u112 u4 x1
  have u26 : (¬ (w 6 = .U)) := fun z => h88 d bad u5 z u74
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h28 d bad u25 z)
  have u76 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h96 d bad u5 u34 z)
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h314 d bad u76 z
  have u31 : (¬ (w 7 = .C)) := fun z => h139 d bad x1 z u86
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h400 d bad z u28 u27 u31)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h412 d bad u25 u32 u15 x3 u7 x2 z u74 u112 u114)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h145 d bad u14 z u88
  have u20 : (¬ (w 4 = .G)) := fun z => h451 d bad x1 z x0 u14
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h76 d bad u5 u14 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h161 d bad z u21 u92
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d bad u17 u18 z u20)
  have u63 : (¬ (Compatible (w 0) (w 4))) := fun z => h286 d bad z u71 u112 u114
  exact h47 d bad u4 u19 u63

private theorem h550 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 1 = .A) → (w 0 = .G) → (w 1 = .U) → (w 2 = .G) → False := by
  intro x0 x1 x2 x3
  have u48 : (¬ (w 11 = .G)) := fun z => h283 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad x1 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad x1 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h547 d bad z u43 x0 x3
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h483 d bad u45 z x1 x0)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u115 : (Compatible (w 10) (w 13)) := Classical.byContradiction (fun z => h254 d bad u43 u56 z)
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h121 d bad x2 u57 z)
  exact h326 d bad u82 u115

private theorem h551 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .G) → (w 0 = .G) → (w 1 = .U) → (w 2 = .G) → False := by
  intro x0 x1 x2 x3
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h283 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad x1 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad x1 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h537 d bad z x3
  have u15 : (¬ (w 3 = .C)) := fun z => h468 d bad z x3
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x3 u70
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad x3 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h266 d bad z x0 u118
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h242 d bad u39 x0 z)
  have u115 : (Compatible (w 10) (w 13)) := Classical.byContradiction (fun z => h254 d bad u43 x0 z)
  have u82 : (¬ (Compatible (w 1) (w 14))) := fun z => h326 d bad z u115
  have u57 : (¬ (w 14 = .A)) := fun z => h121 d bad x2 z u82
  have u46 : (¬ (w 11 = .U)) := fun z => h33 d bad z u57
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad u45 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h256 d bad u45 z u116
  have u49 : (¬ (w 12 = .A)) := fun z => h268 d bad z u58 u119
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h250 d bad u43 u52 z)
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h548 d bad z u114 u112 x1 x3
  have u13 : (¬ (w 3 = .A)) := fun z => h414 d bad z x1 u28 u27 u7 u39 u74 u112 u114
  have u25 : (¬ (w 6 = .A)) := fun z => h89 d bad x2 z u74
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad u26 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h448 d bad u26 z
  have u76 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h97 d bad x2 u33 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h314 d bad u76 z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad u16 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h147 d bad u16 z u88
  have u31 : (¬ (w 7 = .C)) := fun z => h139 d bad x3 z u86
  have u20 : (¬ (w 4 = .G)) := fun z => h163 d bad z u23 u92
  have u64 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h51 d bad x1 u23 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h400 d bad z u28 u27 u31)
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h287 d bad u64 z u112 u114
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h194 d bad u23 u32 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h81 d bad x2 z u72
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  exact h173 d bad u18 u33 u95

private theorem h552 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .A) → (Compatible (w 2) (w 13)) → (w 12 = .C) → (w 11 = .U) → (Compatible (w 1) (w 14)) → (w 1 = .U) → (w 2 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h537 d bad z x6
  have u76 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h97 d bad x5 x0 z)
  have u110 : (Compatible (w 8) (w 11)) := Classical.byContradiction (fun z => h232 d bad x0 x3 z)
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h314 d bad u76 z
  have u108 : (¬ (Compatible (w 7) (w 12))) := fun z => h323 d bad x4 x1 z u110
  have u31 : (¬ (w 7 = .C)) := fun z => h139 d bad x6 z u86
  have u32 : (¬ (w 7 = .G)) := fun z => h227 d bad z x2 u108
  exact h400 d bad u32 u28 u27 u31

private theorem h553 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (¬ (w 4 = .C)) → (w 7 = .C) → (w 6 = .A) → (Compatible (w 2) (w 13)) → (w 12 = .C) → (w 11 = .U) → (Compatible (w 1) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u91 : (Compatible (w 3) (w 12)) := Classical.byContradiction (fun z => h159 d bad x0 x5 z)
  have u89 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h151 d bad x0 x2 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h163 d bad z u23 u92
  have u97 : (¬ (Compatible (w 4) (w 11))) := fun z => h320 d bad x7 x4 u91 z
  have u93 : (¬ (Compatible (w 4) (w 6))) := fun z => h334 d bad u89 z
  have u17 : (¬ (w 4 = .A)) := fun z => h180 d bad z x6 u97
  have u18 : (¬ (w 4 = .U)) := fun z => h165 d bad z x3 u93
  exact h5 d bad u17 u18 x1 u20

private theorem h554 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 4 = .C)) → (w 7 = .C) → (w 6 = .A) → (Compatible (w 2) (w 13)) → (w 12 = .C) → (w 11 = .U) → (Compatible (w 1) (w 14)) → (¬ (w 3 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u13 : (¬ (w 3 = .A)) := fun z => h411 d bad z x2
  have u16 : (¬ (w 3 = .G)) := fun z => h553 d bad z x0 x1 x2 x3 x4 x5 x6
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z x7 u16)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h405 d bad z u16 x7 x0)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u98 : (Compatible (w 4) (w 12)) := Classical.byContradiction (fun z => h187 d bad u20 x4 z)
  have u102 : (Compatible (w 5) (w 11)) := Classical.byContradiction (fun z => h200 d bad u21 x5 z)
  exact h321 d bad x6 x3 u98 u102

private theorem h555 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → (¬ (w 0 = .C)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h23 d bad x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h74 d bad z x0 u70
  have u15 : (¬ (w 3 = .C)) := fun z => h468 d bad z x0
  have u27 : (¬ (w 6 = .C)) := fun z => h537 d bad z x0
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h549 d bad z x0 x1 x2)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h521 d bad u6 x1 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad u4 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h282 d bad u4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h283 d bad u4 z
  have u5 : (¬ (w 1 = .A)) := fun z => h550 d bad z u4 u6 x0
  have u56 : (¬ (w 13 = .G)) := fun z => h551 d bad z u4 u6 x0
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h524 d bad z x1 x2 u48 u56
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h526 d bad z u4 x2 u48 u56)
  have u45 : (¬ (w 11 = .A)) := fun z => h539 d bad z u56 u4 u6
  have u52 : (¬ (w 12 = .G)) := fun z => h250 d bad u43 z u114
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u87 : (Compatible (w 2) (w 13)) := Classical.byContradiction (fun z => h143 d bad x0 u55 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h552 d bad z u87 u51 u46 u82 u6 x0
  have u26 : (¬ (w 6 = .U)) := fun z => h29 d bad z u33
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u74 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h89 d bad u6 u25 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h411 d bad z u25
  have u106 : (¬ (Compatible (w 7) (w 9))) := fun z => h309 d bad u74 z
  have u32 : (¬ (w 7 = .G)) := fun z => h219 d bad z u39 u106
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h400 d bad u32 u28 u27 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h554 d bad z u31 u25 u87 u51 u46 u82 u15)
  have u16 : (¬ (w 3 = .G)) := fun z => h147 d bad z u19 u88
  have u21 : (¬ (w 5 = .A)) := fun z => h444 d bad x0 u5 u7 u19 z
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  exact h25 d bad u14 u21

private theorem h556 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → (w 2 = .A) → False := by
  intro x0 x1
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad x0 z)
  exact h460 d bad x1 x0 u21

private theorem h557 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 9 = .U) → (w 7 = .C) → (w 6 = .A) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h147 d bad x0 z u88
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h78 d bad x4 x0 z)
  have u89 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h151 d bad x0 x2 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h163 d bad z u23 u92
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u93 : (¬ (Compatible (w 4) (w 6))) := fun z => h334 d bad u89 z
  have u17 : (¬ (w 4 = .A)) := fun z => h176 d bad z x1 u96
  have u18 : (¬ (w 4 = .U)) := fun z => h165 d bad z x3 u93
  exact h5 d bad u17 u18 u19 u20

private theorem h558 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (w 7 = .C) → (w 6 = .A) → (w 11 = .C) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u13 : (¬ (w 3 = .A)) := fun z => h411 d bad z x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h556 d bad z x0
  have u16 : (¬ (w 3 = .G)) := fun z => h557 d bad z u38 x1 x2 x4
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad u15 z u88
  have u19 : (¬ (w 4 = .C)) := fun z => h162 d bad z u24 u92
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h86 d bad x4 u24 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h493 d bad x3 z u24 x0 x4
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h308 d bad u73 z
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  exact h128 d bad x0 u18 u84

private theorem h559 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (¬ (w 7 = .G)) → (¬ (w 6 = .U)) → (w 11 = .C) → (w 1 = .C) → (¬ (w 2 = .G)) → (¬ (w 2 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z x2 x0 u28)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h400 d bad x1 u28 x0 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h28 d bad u25 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h558 d bad z u31 u25 x3 x4
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x6 x5)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad u10 z)
  have u85 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h133 d bad u10 u25 z)
  have u109 : (Compatible (w 8) (w 9)) := Classical.byContradiction (fun z => h229 d bad u34 u37 z)
  exact h331 d bad u85 u109

private theorem h560 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → (¬ (Compatible (w 2) (w 7))) → (Compatible (w 8) (w 11)) → (¬ (w 7 = .C)) → (¬ (w 7 = .G)) → (w 11 = .C) → (Compatible (w 1) (w 14)) → (¬ (w 13 = .G)) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad x5 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad x5 z u116
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad x6 z
  have u29 : (¬ (w 7 = .A)) := fun z => h137 d bad x0 z x1
  have u1 : (¬ (w 0 = .A)) := fun z => h496 d bad z x0
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z x3 x4)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z x9 x8)
  have u49 : (¬ (w 12 = .A)) := fun z => h495 d bad z x7 x6 u55 x2 x0 u30
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  exact h248 d bad u41 u50 u114

private theorem h561 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 7 = .G)) → (¬ (w 6 = .U)) → (w 11 = .C) → (Compatible (w 1) (w 14)) → (¬ (w 13 = .G)) → (w 1 = .C) → (¬ (w 2 = .G)) → (¬ (w 0 = .C)) → (¬ (w 2 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad x2 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad x2 z u116
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h326 d bad x3 z
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad x3 z
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z x5 u61
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h559 d bad z x0 x1 x2 x5 x6 x8)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h214 d bad z u36 u105
  have u76 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h98 d bad x5 u36 z)
  have u110 : (Compatible (w 8) (w 11)) := Classical.byContradiction (fun z => h235 d bad u36 x2 z)
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h314 d bad u76 z
  have u10 : (¬ (w 2 = .U)) := fun z => h560 d bad z u86 u110 u31 x0 x2 x3 x4 u4 x7
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x8 x6)
  have u30 : (¬ (w 7 = .U)) := fun z => h136 d bad u9 z u86
  have u2 : (¬ (w 0 = .U)) := fun z => h487 d bad z u9
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 x0)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 x7 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h253 d bad u42 z u115
  have u49 : (¬ (w 12 = .A)) := fun z => h249 d bad u42 z u114
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 x4)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u87 : (Compatible (w 2) (w 13)) := Classical.byContradiction (fun z => h140 d bad u9 u54 z)
  have u108 : (Compatible (w 7) (w 12)) := Classical.byContradiction (fun z => h224 d bad u29 u50 z)
  exact h323 d bad x3 u87 u108 u110

private theorem h562 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .U)) → (w 11 = .C) → (Compatible (w 1) (w 14)) → (¬ (w 13 = .G)) → (w 1 = .C) → (¬ (w 2 = .G)) → (¬ (w 0 = .C)) → (¬ (w 2 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad x1 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad x1 z u116
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h326 d bad x2 z
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad x2 z
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z x4 u61
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h561 d bad z x0 x1 x2 x3 x4 x5 x6 x7)
  have u75 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h94 d bad x4 u32 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h206 d bad z u32 u103
  have u107 : (Compatible (w 7) (w 11)) := Classical.byContradiction (fun z => h223 d bad u32 x1 z)
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h311 d bad u75 z
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z x0 u27 u28)
  have u10 : (¬ (w 2 = .U)) := fun z => h133 d bad z u25 u85
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x7 x5)
  have u2 : (¬ (w 0 = .U)) := fun z => h487 d bad z u9
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 x6 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h253 d bad u42 z u115
  have u49 : (¬ (w 12 = .A)) := fun z => h249 d bad u42 z u114
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 x3)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u87 : (Compatible (w 2) (w 13)) := Classical.byContradiction (fun z => h140 d bad u9 u54 z)
  have u104 : (Compatible (w 6) (w 12)) := Classical.byContradiction (fun z => h208 d bad u25 u50 z)
  exact h322 d bad x2 u87 u104 u107

private theorem h563 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (w 6 = .U) → False := by
  intro x0 x1
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad x1 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad x0 z)
  have u85 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h132 d bad x0 x1 z)
  have u109 : (Compatible (w 8) (w 9)) := Classical.byContradiction (fun z => h228 d bad u33 u38 z)
  exact h331 d bad u85 u109

private theorem h564 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 7 = .C) → (w 9 = .A) → (w 6 = .U) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h147 d bad x0 z u88
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h78 d bad x4 x0 z)
  have u89 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h151 d bad x0 x1 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h163 d bad z u23 u92
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u93 : (¬ (Compatible (w 4) (w 6))) := fun z => h334 d bad u89 z
  have u18 : (¬ (w 4 = .U)) := fun z => h177 d bad z x2 u96
  have u17 : (¬ (w 4 = .A)) := fun z => h164 d bad z x3 u93
  exact h5 d bad u17 u18 u19 u20

private theorem h565 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .C) → (Compatible (w 1) (w 14)) → (¬ (w 13 = .G)) → (w 1 = .C) → (¬ (w 2 = .G)) → (¬ (w 0 = .C)) → (¬ (w 2 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h326 d bad x1 z
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad x1 z
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z x3 u61
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h258 d bad x0 z u116
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u55 : (¬ (w 13 = .C)) := fun z => h274 d bad z u60 u120
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h562 d bad z x0 x1 x2 x3 x4 x5 x6)
  have u14 : (¬ (w 3 = .U)) := fun z => h448 d bad u26 z
  have u9 : (¬ (w 2 = .A)) := fun z => h563 d bad z u26
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x6 x4)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad u10 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h496 d bad z u10
  have u13 : (¬ (w 3 = .A)) := fun z => h508 d bad u10 z
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z x5 u4)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad u2 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h248 d bad u41 z u114
  have u54 : (¬ (w 13 = .U)) := fun z => h252 d bad u41 z u115
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 x2)
  have u104 : (Compatible (w 6) (w 12)) := Classical.byContradiction (fun z => h209 d bad u26 u49 z)
  have u87 : (Compatible (w 2) (w 13)) := Classical.byContradiction (fun z => h141 d bad u10 u53 z)
  have u107 : (¬ (Compatible (w 7) (w 11))) := fun z => h322 d bad x1 u87 u104 z
  have u32 : (¬ (w 7 = .G)) := fun z => h223 d bad z x0 u107
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h402 d bad u26 u32 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h564 d bad z u31 u37 u26 x3
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad u15 z u88
  have u19 : (¬ (w 4 = .C)) := fun z => h162 d bad z u24 u92
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h86 d bad x3 u24 z)
  have u102 : (Compatible (w 5) (w 11)) := Classical.byContradiction (fun z => h203 d bad u24 x0 z)
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h308 d bad u73 z
  have u98 : (¬ (Compatible (w 4) (w 12))) := fun z => h321 d bad x1 u87 z u102
  have u17 : (¬ (w 4 = .A)) := fun z => h129 d bad u10 z u84
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  exact h185 d bad u18 u49 u98

private theorem h566 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → (¬ (Compatible (w 0) (w 12))) → (¬ (w 12 = .G)) → (¬ (w 12 = .C)) → (¬ (Compatible (w 10) (w 12))) → False := by
  intro x0 x1 x2 x3 x4
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h17 d bad x0 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h61 d bad x0 z x1
  have u50 : (¬ (w 12 = .U)) := fun z => h248 d bad u41 z x4
  exact h13 d bad u49 u50 x3 x2

private theorem h567 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 14)) → (¬ (w 11 = .A)) → (¬ (w 13 = .G)) → (w 1 = .C) → (¬ (w 2 = .G)) → (¬ (w 0 = .C)) → (¬ (w 2 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h486 d bad z x3
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z x3 u61
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad x0 z
  have u47 : (¬ (w 11 = .C)) := fun z => h565 d bad z x0 x2 x3 x4 x5 x6
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad x1 u46 u47 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad u48 z u116
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h110 d bad x3 u48 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u2 : (¬ (w 0 = .U)) := fun z => h566 d bad z u67 u52 u51 u114
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 x5 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h60 d bad u1 z u67
  have u49 : (¬ (w 12 = .A)) := fun z => h249 d bad u42 z u114
  exact h13 d bad u49 u50 u51 u52

private theorem h568 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → (¬ (w 6 = .A)) → (¬ (w 3 = .G)) → (Compatible (w 9) (w 13)) → (w 2 = .U) → (Compatible (w 10) (w 12)) → (w 0 = .U) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u13 : (¬ (w 3 = .A)) := fun z => h508 d bad x4 z
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h205 d bad x0 z u103
  have u14 : (¬ (w 3 = .U)) := fun z => h448 d bad x0 z
  have u66 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h57 d bad x6 u33 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z x2)
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h289 d bad u66 z x3 x5
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad u15 z u88
  have u32 : (¬ (w 7 = .G)) := fun z => h94 d bad x7 z u75
  have u19 : (¬ (w 4 = .C)) := fun z => h162 d bad z u24 u92
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h86 d bad x7 u24 z)
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h391 d bad u15 x1 u29 u32 u28 z)
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h308 d bad u73 z
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u17 : (¬ (w 4 = .A)) := fun z => h129 d bad x4 z u84
  have u18 : (¬ (w 4 = .U)) := fun z => h173 d bad z u33 u95
  exact h5 d bad u17 u18 u19 u20

private theorem h570 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .A)) → (w 4 = .C) → (w 5 = .A) → (¬ (w 7 = .G)) → (¬ (w 6 = .U)) → (w 2 = .U) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad x0 x4 z u28)
  have u30 : (¬ (w 7 = .U)) := fun z => h447 d bad z x0 u28 x1 x2
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h214 d bad z u36 u105
  have u76 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h98 d bad x6 u36 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 x3)
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h314 d bad u76 z
  exact h137 d bad x5 u29 u86

private theorem h571 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .A) → (w 2 = .U) → False := by
  intro x0 x1
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad x1 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u85 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h133 d bad x1 x0 z)
  have u109 : (Compatible (w 8) (w 9)) := Classical.byContradiction (fun z => h229 d bad u34 u37 z)
  exact h331 d bad u85 u109

private theorem h572 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (¬ (w 6 = .U)) → (w 2 = .U) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h571 d bad z x2
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 x1 z u28)
  have u15 : (¬ (w 3 = .C)) := fun z => h432 d bad z u27
  have u32 : (¬ (w 7 = .G)) := fun z => h206 d bad u27 z u103
  have u13 : (¬ (w 3 = .A)) := fun z => h508 d bad x2 z
  have u16 : (¬ (w 3 = .G)) := fun z => h147 d bad z x0 u88
  have u21 : (¬ (w 5 = .A)) := fun z => h570 d bad u25 x0 z u32 x1 x2 x3
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  exact h25 d bad u14 u21

private theorem h573 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .U)) → (¬ (w 4 = .C)) → (¬ (Compatible (w 1) (w 6))) → (w 6 = .C) → (Compatible (w 9) (w 13)) → (¬ (w 3 = .A)) → (w 9 = .A) → (Compatible (w 10) (w 12)) → (w 0 = .U) → (¬ (w 1 = .A)) → (¬ (w 1 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h432 d bad z x3
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad x5 x0 u15 z)
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h374 d bad x3 x5 x0 x10 x9 z x2)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad u16 z)
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u63 : (¬ (Compatible (w 0) (w 4))) := fun z => h286 d bad z u71 x4 x7
  have u20 : (¬ (w 4 = .G)) := fun z => h163 d bad z u23 u92
  have u18 : (¬ (w 4 = .U)) := fun z => h177 d bad z x6 u96
  have u17 : (¬ (w 4 = .A)) := fun z => h45 d bad x8 z u63
  exact h5 d bad u17 u18 x1 u20

private theorem h574 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .U)) → (Compatible (w 9) (w 13)) → (w 2 = .U) → (Compatible (w 10) (w 12)) → (w 0 = .U) → (w 1 = .C) → (¬ (w 1 = .A)) → (¬ (w 1 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h571 d bad z x2
  have u13 : (¬ (w 3 = .A)) := fun z => h508 d bad x2 z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad x2 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 x0 z u28)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h206 d bad u27 z u103
  have u31 : (¬ (w 7 = .C)) := fun z => h214 d bad z u36 u105
  have u76 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h98 d bad x5 u36 z)
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h314 d bad u76 z
  have u29 : (¬ (w 7 = .A)) := fun z => h137 d bad x2 z u86
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u106 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h217 d bad u30 u37 z)
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h309 d bad z u106
  have u19 : (¬ (w 4 = .C)) := fun z => h572 d bad z x0 x2 x5
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h573 d bad z u19 u74 u27 x1 u13 u37 x3 x4 x6 x7)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h145 d bad u14 z u88
  have u18 : (¬ (w 4 = .U)) := fun z => h161 d bad z u21 u92
  have u64 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h49 d bad x4 u21 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h287 d bad u64 z x1 x3
  exact h82 d bad x5 u20 u72

private theorem h575 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .U) → (w 11 = .G) → (¬ (w 13 = .G)) → (w 1 = .C) → (¬ (w 2 = .G)) → (¬ (w 0 = .C)) → (¬ (w 2 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h110 d bad x3 x1 z)
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad x1 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad x1 z u117
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad x1 z u116
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z x3 u61
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z x6 x4
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z x6 x4
  have u53 : (¬ (w 13 = .A)) := fun z => h265 d bad x0 z u118
  have u1 : (¬ (w 0 = .A)) := fun z => h60 d bad z x0 u67
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 x2)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z x5 u4)
  have u9 : (¬ (w 2 = .A)) := fun z => h487 d bad u2 z
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h566 d bad u2 u67 u52 u51 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x6 x4)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad u10 z)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h240 d bad u37 u54 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h571 d bad z u10
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h574 d bad z u112 u10 u114 u2 x3 u5 u6)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad u26 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h568 d bad u26 u25 z u112 u10 u114 u2 x3)
  have u66 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h57 d bad u2 u33 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h564 d bad u16 z u37 u26 x3
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h289 d bad u66 z u112 u114
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h402 d bad u26 z u31)
  exact h94 d bad x3 u32 u75

private theorem h577 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (¬ (w 7 = .U)) → (¬ (w 3 = .C)) → (¬ (w 7 = .G)) → (w 8 = .G) → (Compatible (w 9) (w 13)) → (¬ (w 6 = .U)) → (¬ (w 3 = .U)) → (Compatible (w 10) (w 12)) → (w 0 = .A) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x7 x2 x0)
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h396 d bad x3 u28 z x0 x1 x6 x7)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u64 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h48 d bad x9 u22 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h174 d bad z x4 u95
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h287 d bad u64 z x5 x8
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h405 d bad z x0 x2 u19)
  exact h82 d bad x10 u20 u72

private theorem h578 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (Compatible (w 9) (w 13)) → (w 9 = .U) → (Compatible (w 10) (w 12)) → (w 0 = .A) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h147 d bad x0 z u88
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h78 d bad x5 x0 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h163 d bad z u23 u92
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u63 : (¬ (Compatible (w 0) (w 4))) := fun z => h286 d bad z u71 x1 x3
  have u17 : (¬ (w 4 = .A)) := fun z => h176 d bad z x2 u96
  have u18 : (¬ (w 4 = .U)) := fun z => h44 d bad x4 z u63
  exact h5 d bad u17 u18 u19 u20

private theorem h579 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 4 = .G)) → (¬ (w 4 = .C)) → (¬ (w 7 = .G)) → (¬ (w 3 = .G)) → (w 2 = .A) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h563 d bad x4 z
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h405 d bad x0 x3 z x1)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad u15 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h432 d bad u15 z
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h86 d bad x5 u24 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h400 d bad x2 u28 u27 z)
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h308 d bad u73 z
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h28 d bad u25 z)
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h195 d bad u24 u31 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h128 d bad x4 z u84
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 x1 x0)
  exact h172 d bad u17 u34 u95

private theorem h580 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (¬ (w 3 = .G)) → (Compatible (w 9) (w 13)) → (¬ (w 3 = .U)) → (Compatible (w 10) (w 12)) → (w 0 = .A) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h146 d bad z x0 u88
  have u72 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h82 d bad x6 x0 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x3 u15 x1)
  have u64 : (¬ (Compatible (w 0) (w 5))) := fun z => h287 d bad z u72 x2 x4
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  exact h48 d bad x5 u22 u64

private theorem h581 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 7 = .G)) → (Compatible (w 9) (w 13)) → (w 2 = .A) → (Compatible (w 10) (w 12)) → (w 0 = .A) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u14 : (¬ (w 3 = .U)) := fun z => h556 d bad z x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad x2 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h578 d bad z x1 u38 x3 x4 x5
  have u20 : (¬ (w 4 = .G)) := fun z => h580 d bad z u16 x1 u14 x3 x4 x5
  have u26 : (¬ (w 6 = .U)) := fun z => h563 d bad x2 z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h579 d bad u20 z x0 u16 x2 x5)
  have u24 : (¬ (w 5 = .G)) := fun z => h162 d bad u19 z u92
  have u15 : (¬ (w 3 = .C)) := fun z => h26 d bad z u24
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u25 : (¬ (w 6 = .A)) := fun z => h411 d bad u13 z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 u26 z u28)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u76 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h98 d bad x5 u36 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h577 d bad u16 z u15 x0 u36 x1 u26 u14 x3 x4 x5)
  have u86 : (¬ (Compatible (w 2) (w 7))) := fun z => h314 d bad u76 z
  exact h136 d bad x2 u30 u86

private theorem h582 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → (¬ (w 13 = .G)) → (w 1 = .C) → (¬ (w 2 = .G)) → (¬ (w 0 = .C)) → (¬ (w 2 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z x2 u61
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad x0 z u116
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad x0 z u117
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h110 d bad x2 x0 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h271 d bad z u59 u119
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u50 : (¬ (w 12 = .U)) := fun z => h575 d bad z x0 x1 x2 x3 x4 x5
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u54 : (¬ (w 13 = .U)) := fun z => h264 d bad u49 z u118
  have u2 : (¬ (w 0 = .U)) := fun z => h61 d bad z u49 u67
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 x1)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 x4 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h496 d bad u1 z
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h249 d bad u42 u49 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x5 x3)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad u9 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h563 d bad u9 z
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h241 d bad u38 u53 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h581 d bad z u112 u9 u114 u1 x2)
  have u75 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h94 d bad x2 u32 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h206 d bad z u32 u103
  have u66 : (¬ (Compatible (w 0) (w 8))) := fun z => h289 d bad z u75 u112 u114
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u34 : (¬ (w 8 = .U)) := fun z => h56 d bad u1 z u66
  exact h28 d bad u25 u34

private theorem h583 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .A) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → False := by
  intro x0 x1 x2
  have u1 : (¬ (w 0 = .A)) := fun z => h276 d bad z x0
  have u2 : (¬ (w 0 = .U)) := fun z => h278 d bad z x0
  exact h1 d bad u1 u2 x2 x1

private theorem h584 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 13 = .G)) → (¬ (w 2 = .C)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h523 d bad z x2 x1
  have u12 : (¬ (w 2 = .G)) := fun z => h555 d bad z u3 x2
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z x1 u12
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z x1 u12
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z x2)
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z u7 u61
  have u45 : (¬ (w 11 = .A)) := fun z => h583 d bad z u4 u3
  have u48 : (¬ (w 11 = .G)) := fun z => h582 d bad z x0 u7 u12 u3 x1
  have u82 : (¬ (Compatible (w 1) (w 14))) := fun z => h567 d bad z u45 x0 u7 u12 u3 x1
  exact h522 d bad u3 u4 u82 x2 u48

private theorem h585 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .C)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h523 d bad z x1 x0
  have u12 : (¬ (w 2 = .G)) := fun z => h555 d bad z u3 x1
  have u6 : (¬ (w 1 = .U)) := fun z => h378 d bad z x0 u12
  have u5 : (¬ (w 1 = .A)) := fun z => h416 d bad z x0 u12
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z x1)
  have u4 : (¬ (w 0 = .G)) := fun z => h39 d bad z u7 u61
  have u46 : (¬ (w 11 = .U)) := fun z => h486 d bad z u7
  have u45 : (¬ (w 11 = .A)) := fun z => h583 d bad z u4 u3
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h584 d bad z x0 x1)
  have u47 : (¬ (w 11 = .C)) := fun z => h262 d bad z u56 u117
  have u59 : (¬ (w 14 = .C)) := fun z => h275 d bad u56 z u120
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  exact h35 d bad u48 u59

private theorem h586 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x2)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u5 : (¬ (w 1 = .A)) := fun z => h352 d bad z x0 x1
  have u6 : (¬ (w 1 = .U)) := fun z => h521 d bad z x1 x0
  exact h2 d bad u5 u6 u7 x2

private theorem h587 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → (w 2 = .C) → False := by
  intro x0 x1
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad x1 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h19 d bad x0 z)
  have u62 : (Compatible (w 0) (w 2)) := Classical.byContradiction (fun z => h43 d bad x0 x1 z)
  have u111 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h239 d bad u40 u43 z)
  exact h285 d bad u62 u111

private theorem h588 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (¬ (w 3 = .G)) → (¬ (w 3 = .U)) → (w 12 = .G) → (Compatible (w 1) (w 14)) → (w 11 = .A) → (Compatible (w 2) (w 13)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h162 d bad x0 z u92
  have u98 : (Compatible (w 4) (w 12)) := Classical.byContradiction (fun z => h186 d bad x0 x3 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h26 d bad z u24
  have u102 : (¬ (Compatible (w 5) (w 11))) := fun z => h321 d bad x4 x6 u98 z
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x2 u15 x1)
  have u22 : (¬ (w 5 = .U)) := fun z => h201 d bad z x5 u102
  exact h24 d bad u13 u22

private theorem h589 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .C)) → (¬ (w 4 = .C)) → (¬ (w 3 = .G)) → (¬ (w 3 = .U)) → (w 1 = .A) → (w 2 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x3 x0 x2)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h405 d bad z x2 x0 x1)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h24 d bad u13 z)
  have u84 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h130 d bad x5 u20 z)
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h84 d bad x4 u22 z)
  exact h308 d bad u73 u84

private theorem h590 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (w 7 = .G) → (w 12 = .G) → (w 11 = .A) → (Compatible (w 2) (w 13)) → (w 1 = .A) → (w 2 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h206 d bad z x1 u103
  have u86 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h138 d bad x6 x1 z)
  have u76 : (¬ (Compatible (w 1) (w 8))) := fun z => h314 d bad z u86
  have u34 : (¬ (w 8 = .U)) := fun z => h96 d bad x5 z u76
  have u25 : (¬ (w 6 = .A)) := fun z => h28 d bad z u34
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u14 : (¬ (w 3 = .U)) := fun z => h448 d bad u26 z
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad x3 z)
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h120 d bad x5 u58 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h588 d bad z x0 u14 x2 u82 x3 x4
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h589 d bad z u19 x0 u14 x5 x6)
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad u15 z u88
  have u91 : (Compatible (w 3) (w 12)) := Classical.byContradiction (fun z => h158 d bad u15 x2 z)
  have u89 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h150 d bad u15 x1 z)
  have u97 : (¬ (Compatible (w 4) (w 11))) := fun z => h320 d bad u82 x4 u91 z
  have u93 : (¬ (Compatible (w 4) (w 6))) := fun z => h334 d bad u89 z
  have u18 : (¬ (w 4 = .U)) := fun z => h181 d bad z x3 u97
  have u17 : (¬ (w 4 = .A)) := fun z => h164 d bad z u26 u93
  exact h5 d bad u17 u18 u19 u20

private theorem h591 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 2 = .C) → False := by
  intro x0 x1
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad x1 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u83 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h126 d bad x1 x0 z)
  have u101 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h198 d bad u23 u40 z)
  exact h328 d bad u83 u101

private theorem h592 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (¬ (w 7 = .G)) → (Compatible (w 2) (w 13)) → (w 12 = .G) → (w 11 = .A) → (w 1 = .A) → (w 9 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad x4 z)
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h120 d bad x5 u58 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h400 d bad x1 u28 x0 z)
  have u108 : (Compatible (w 7) (w 12)) := Classical.byContradiction (fun z => h226 d bad u31 x3 z)
  have u106 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h218 d bad u31 x6 z)
  have u110 : (¬ (Compatible (w 8) (w 11))) := fun z => h323 d bad u82 x2 u108 z
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h309 d bad z u106
  have u34 : (¬ (w 8 = .U)) := fun z => h233 d bad z x4 u110
  have u26 : (¬ (w 6 = .U)) := fun z => h88 d bad x5 z u74
  have u25 : (¬ (w 6 = .A)) := fun z => h28 d bad z u34
  exact h7 d bad u25 u26 x0 u28

private theorem h593 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .C) → (Compatible (w 2) (w 13)) → (w 12 = .G) → (Compatible (w 1) (w 14)) → (w 11 = .A) → (¬ (w 1 = .U)) → (w 2 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z x6
  have u14 : (¬ (w 3 = .U)) := fun z => h453 d bad x6 x0 x5 z
  exact h588 d bad x0 u16 u14 x2 x3 x4 x1

private theorem h594 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .A) → (¬ (w 1 = .U)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x2)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z x1 u7 x2)
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z u11
  have u4 : (¬ (w 0 = .G)) := fun z => h587 d bad z u11
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h586 d bad u4 z x2)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h256 d bad x0 z u116
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad x0 z u117
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h120 d bad u5 u58 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h268 d bad z u58 u119
  have u53 : (¬ (w 13 = .A)) := fun z => h272 d bad z u58 u120
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad u82 z
  have u115 : (¬ (Compatible (w 10) (w 13))) := fun z => h326 d bad u82 z
  have u51 : (¬ (w 12 = .C)) := fun z => h251 d bad u44 z u114
  have u55 : (¬ (w 13 = .C)) := fun z => h255 d bad u44 z u115
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u87 : (Compatible (w 2) (w 13)) := Classical.byContradiction (fun z => h142 d bad u11 u56 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h590 d bad u16 z u52 x0 u87 u5 u11
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h592 d bad z u32 u87 u52 x0 u5 u40)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h432 d bad z u27
  have u104 : (Compatible (w 6) (w 12)) := Classical.byContradiction (fun z => h210 d bad u27 u52 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h214 d bad z u36 u105
  have u107 : (¬ (Compatible (w 7) (w 11))) := fun z => h322 d bad u82 u87 u104 z
  have u30 : (¬ (w 7 = .U)) := fun z => h221 d bad z x0 u107
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u19 : (¬ (w 4 = .C)) := fun z => h593 d bad z u87 u52 u82 x0 x1 u11
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h589 d bad u15 u19 u16 z u5 u11)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h405 d bad z u16 u15 u19)
  have u89 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h149 d bad u14 u29 z)
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h167 d bad u20 u27 z)
  exact h334 d bad u89 u93

private theorem h595 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 4 = .C)) → (¬ (w 3 = .C)) → (¬ (w 1 = .U)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2 x3
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x3)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h587 d bad z u11
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h586 d bad u4 z x3)
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u45 : (¬ (w 11 = .A)) := fun z => h594 d bad z x2 x3
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z x2 u7 x3)
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h108 d bad u5 u46 z)
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u79
  have u56 : (¬ (w 13 = .G)) := fun z => h66 d bad u3 z u68
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h243 d bad u40 u55 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u52 : (¬ (w 12 = .G)) := fun z => h62 d bad u3 z u67
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h251 d bad u44 u51 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z u11
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h589 d bad x1 x0 u16 z u5 u11)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h405 d bad z u16 x1 x0)
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h76 d bad u5 u14 z)
  have u63 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h46 d bad u3 u20 z)
  exact h286 d bad u63 u71 u112 u114

private theorem h596 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 8 = .G) → (¬ (w 7 = .G)) → (¬ (w 3 = .C)) → (¬ (w 1 = .U)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x4)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h595 d bad z x2 x3 x4)
  have u14 : (¬ (w 3 = .U)) := fun z => h453 d bad u11 u19 x3 z
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h587 d bad z u11
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h586 d bad u4 z x4)
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u45 : (¬ (w 11 = .A)) := fun z => h594 d bad z x3 x4
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z x3 u7 x4)
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h108 d bad u5 u46 z)
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u79
  have u56 : (¬ (w 13 = .G)) := fun z => h66 d bad u3 z u68
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h243 d bad u40 u55 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u52 : (¬ (w 12 = .G)) := fun z => h62 d bad u3 z u67
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h251 d bad u44 u51 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z u11
  have u66 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h58 d bad u3 x0 z)
  have u75 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h438 d bad u5 u16 u11 x2 x1 x0 u28 u14 z)
  exact h289 d bad u66 u75 u112 u114

private theorem h597 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 7 = .G)) → (¬ (w 3 = .C)) → (¬ (w 1 = .U)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2 x3
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x3)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h595 d bad z x1 x2 x3)
  have u96 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h178 d bad u19 u40 z)
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h303 d bad z u96
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z u11
  have u14 : (¬ (w 3 = .U)) := fun z => h453 d bad u11 u19 x2 z
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 x1 u16)
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u36 : (¬ (w 8 = .G)) := fun z => h596 d bad z x0 x1 x2 x3
  have u27 : (¬ (w 6 = .C)) := fun z => h30 d bad z u36
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h400 d bad x0 u28 u27 z)
  have u74 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h398 d bad u13 u28 x3 u27 u7 u71 z)
  have u106 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h218 d bad u31 u40 z)
  exact h309 d bad u74 u106

private theorem h598 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .C)) → (¬ (w 1 = .U)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x2)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h587 d bad z u11
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h586 d bad u4 z x2)
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u45 : (¬ (w 11 = .A)) := fun z => h594 d bad z x1 x2
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z x1 u7 x2)
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h108 d bad u5 u46 z)
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u79
  have u56 : (¬ (w 13 = .G)) := fun z => h66 d bad u3 z u68
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h243 d bad u40 u55 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u52 : (¬ (w 12 = .G)) := fun z => h62 d bad u3 z u67
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h251 d bad u44 u51 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z u11
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h595 d bad z x0 x1 x2)
  have u14 : (¬ (w 3 = .U)) := fun z => h453 d bad u11 u19 x1 z
  have u96 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h178 d bad u19 u40 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 x0 u16)
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h303 d bad z u96
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h597 d bad z x0 x1 x2)
  have u27 : (¬ (w 6 = .C)) := fun z => h206 d bad z u32 u103
  have u65 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h54 d bad u3 u32 z)
  have u74 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h398 d bad u13 u28 x2 u27 u7 u71 z)
  exact h288 d bad u65 u74 u112 u114

private theorem h599 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .G) → (¬ (w 1 = .U)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h598 d bad z x1 x2)
  have u27 : (¬ (w 6 = .C)) := fun z => h432 d bad u15 z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x2)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h587 d bad z u11
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h586 d bad u4 z x2)
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u45 : (¬ (w 11 = .A)) := fun z => h594 d bad z x1 x2
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z x1 u7 x2)
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h108 d bad u5 u46 z)
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u79
  have u56 : (¬ (w 13 = .G)) := fun z => h66 d bad u3 z u68
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h243 d bad u40 u55 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u52 : (¬ (w 12 = .G)) := fun z => h62 d bad u3 z u67
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h251 d bad u44 u51 z)
  have u86 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h138 d bad u11 x0 z)
  have u65 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h54 d bad u3 x0 z)
  have u76 : (¬ (Compatible (w 1) (w 8))) := fun z => h314 d bad z u86
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h288 d bad u65 z u112 u114
  have u34 : (¬ (w 8 = .U)) := fun z => h96 d bad u5 z u76
  have u26 : (¬ (w 6 = .U)) := fun z => h88 d bad u5 z u74
  have u25 : (¬ (w 6 = .A)) := fun z => h28 d bad z u34
  exact h7 d bad u25 u26 u27 u28

private theorem h600 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 1 = .U)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x1)
  have u4 : (¬ (w 0 = .G)) := fun z => h587 d bad z u11
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h586 d bad u4 z x1)
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h102 d bad z u40 u77
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z x0 u7 x1)
  have u45 : (¬ (w 11 = .A)) := fun z => h594 d bad z x0 x1
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h108 d bad u5 u46 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h292 d bad z u79
  have u52 : (¬ (w 12 = .G)) := fun z => h62 d bad u3 z u67
  have u56 : (¬ (w 13 = .G)) := fun z => h66 d bad u3 z u68
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h251 d bad u44 u51 z)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h243 d bad u40 u55 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h598 d bad z x0 x1)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad u15 z u88
  have u27 : (¬ (w 6 = .C)) := fun z => h432 d bad u15 z
  have u19 : (¬ (w 4 = .C)) := fun z => h162 d bad z u24 u92
  have u64 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h50 d bad u3 u24 z)
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h287 d bad u64 z u112 u114
  have u18 : (¬ (w 4 = .U)) := fun z => h80 d bad u5 z u72
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 u19 u20)
  have u32 : (¬ (w 7 = .G)) := fun z => h599 d bad z x0 x1
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h400 d bad u32 u28 u27 z)
  have u106 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h218 d bad u31 u40 z)
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h195 d bad u24 u31 z)
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h309 d bad z u106
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u26 : (¬ (w 6 = .U)) := fun z => h88 d bad u5 z u74
  have u34 : (¬ (w 8 = .U)) := fun z => h172 d bad u17 z u95
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  exact h28 d bad u25 u34

private theorem h601 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (Compatible (w 10) (w 12)) → (¬ (w 6 = .C)) → (¬ (w 7 = .G)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x4)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h587 d bad z u11
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h586 d bad u4 z x4)
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h295 d bad z x1
  have u56 : (¬ (w 13 = .G)) := fun z => h66 d bad u3 z u68
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u53 : (¬ (w 13 = .A)) := fun z => h520 d bad z x1 x4 u48
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h600 d bad z x4)
  have u82 : (¬ (Compatible (w 1) (w 14))) := fun z => h325 d bad z x1
  have u57 : (¬ (w 14 = .A)) := fun z => h121 d bad u6 z u82
  have u46 : (¬ (w 11 = .U)) := fun z => h33 d bad z u57
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad u45 z u117
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h243 d bad u40 u55 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h400 d bad x3 u28 x2 z)
  have u106 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h218 d bad u31 u40 z)
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h309 d bad z u106
  have u25 : (¬ (w 6 = .A)) := fun z => h89 d bad u6 z u74
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x2 u28)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad u26 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h410 d bad z u28 x2
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad x0 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad x0 z u88
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h391 d bad x0 u25 u29 x3 u28 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h162 d bad z u24 u92
  have u64 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h50 d bad u3 u24 z)
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u72 : (¬ (Compatible (w 1) (w 4))) := fun z => h287 d bad u64 z u112 x1
  have u18 : (¬ (w 4 = .U)) := fun z => h173 d bad z u33 u95
  have u17 : (¬ (w 4 = .A)) := fun z => h81 d bad u6 z u72
  exact h5 d bad u17 u18 u19 u20

private theorem h602 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 10) (w 12)) → (¬ (w 6 = .C)) → (¬ (w 7 = .G)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2 x3
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h600 d bad z x3)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x3)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h400 d bad x2 u28 x1 z)
  have u106 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h218 d bad u31 u40 z)
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h309 d bad z u106
  have u25 : (¬ (w 6 = .A)) := fun z => h89 d bad u6 z u74
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x1 u28)
  have u14 : (¬ (w 3 = .U)) := fun z => h448 d bad u26 z
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z u11
  have u4 : (¬ (w 0 = .G)) := fun z => h587 d bad z u11
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h586 d bad u4 z x3)
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h295 d bad z x0
  have u82 : (¬ (Compatible (w 1) (w 14))) := fun z => h325 d bad z x0
  have u53 : (¬ (w 13 = .A)) := fun z => h520 d bad z x0 x3 u48
  have u56 : (¬ (w 13 = .G)) := fun z => h66 d bad u3 z u68
  have u57 : (¬ (w 14 = .A)) := fun z => h121 d bad u6 z u82
  have u46 : (¬ (w 11 = .U)) := fun z => h33 d bad z u57
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h260 d bad u45 z u117
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h243 d bad u40 u55 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h601 d bad z x0 x1 x2 x3
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h77 d bad u6 u13 z)
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u63 : (¬ (Compatible (w 0) (w 4))) := fun z => h286 d bad z u71 u112 x0
  have u19 : (¬ (w 4 = .C)) := fun z => h178 d bad z u40 u96
  have u20 : (¬ (w 4 = .G)) := fun z => h46 d bad u3 z u63
  exact h405 d bad u20 u16 u15 u19

private theorem h603 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .A) → (¬ (w 12 = .C)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h600 d bad z x2)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x2)
  have u4 : (¬ (w 0 = .G)) := fun z => h587 d bad z u11
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h586 d bad u4 z x2)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h256 d bad x0 z u116
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h109 d bad u6 x0 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h268 d bad z u58 u119
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 x1 z)
  exact h62 d bad u3 u52 u67

private theorem h604 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (¬ (w 7 = .G)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h600 d bad z x2)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x2)
  have u4 : (¬ (w 0 = .G)) := fun z => h587 d bad z u11
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h586 d bad u4 z x2)
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h400 d bad x1 u28 x0 z)
  have u106 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h218 d bad u31 u40 z)
  have u74 : (¬ (Compatible (w 1) (w 6))) := fun z => h309 d bad z u106
  have u25 : (¬ (w 6 = .A)) := fun z => h89 d bad u6 z u74
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x0 u28)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad u26 z)
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h602 d bad z x0 x1 x2
  have u51 : (¬ (w 12 = .C)) := fun z => h251 d bad u44 z u114
  have u45 : (¬ (w 11 = .A)) := fun z => h603 d bad z u51 x2
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u110 : (Compatible (w 8) (w 11)) := Classical.byContradiction (fun z => h232 d bad u33 u46 z)
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h121 d bad u6 u57 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h267 d bad u52 z u118
  have u108 : (Compatible (w 7) (w 12)) := Classical.byContradiction (fun z => h226 d bad u31 u52 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u87 : (¬ (Compatible (w 2) (w 13))) := fun z => h323 d bad u82 z u108 u110
  exact h142 d bad u11 u56 u87

private theorem h605 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .G) → (w 7 = .U) → (w 6 = .C) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2 x3
  have u15 : (¬ (w 3 = .C)) := fun z => h432 d bad z x2
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h600 d bad z x3)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x3)
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z u11
  have u84 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h130 d bad u11 x0 z)
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h167 d bad x0 x2 z)
  have u73 : (¬ (Compatible (w 1) (w 5))) := fun z => h308 d bad z u84
  have u89 : (¬ (Compatible (w 3) (w 7))) := fun z => h334 d bad z u93
  have u21 : (¬ (w 5 = .A)) := fun z => h85 d bad u6 z u73
  have u13 : (¬ (w 3 = .A)) := fun z => h148 d bad z x1 u89
  have u14 : (¬ (w 3 = .U)) := fun z => h25 d bad z u21
  exact h4 d bad u13 u14 u15 u16

private theorem h606 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .U) → (¬ (w 7 = .G)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h604 d bad z x1 x2)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h214 d bad z u36 u105
  have u25 : (¬ (w 6 = .A)) := fun z => h399 d bad z x1 u31
  have u15 : (¬ (w 3 = .C)) := fun z => h432 d bad z u27
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h600 d bad z x2)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x2)
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z u11
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h605 d bad z x0 u27 x2
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h405 d bad u20 u16 u15 z)
  have u96 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h178 d bad u19 u40 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h447 d bad x0 u25 u28 u19 z
  have u71 : (¬ (Compatible (w 1) (w 3))) := fun z => h303 d bad z u96
  have u14 : (¬ (w 3 = .U)) := fun z => h25 d bad z u21
  have u13 : (¬ (w 3 = .A)) := fun z => h77 d bad u6 z u71
  exact h4 d bad u13 u14 u15 u16

private theorem h607 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 12 = .C)) → (¬ (w 7 = .G)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h604 d bad z x1 x2)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h214 d bad z u36 u105
  have u30 : (¬ (w 7 = .U)) := fun z => h606 d bad z x1 x2
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 x1)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h600 d bad z x2)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x2)
  have u4 : (¬ (w 0 = .G)) := fun z => h587 d bad z u11
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h586 d bad u4 z x2)
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u45 : (¬ (w 11 = .A)) := fun z => h603 d bad z x0 x2
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u107 : (Compatible (w 7) (w 11)) := Classical.byContradiction (fun z => h220 d bad u29 u46 z)
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h121 d bad u6 u57 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 x0 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h267 d bad u52 z u118
  have u104 : (Compatible (w 6) (w 12)) := Classical.byContradiction (fun z => h210 d bad u27 u52 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u87 : (¬ (Compatible (w 2) (w 13))) := fun z => h322 d bad u82 z u104 u107
  exact h142 d bad u11 u56 u87

private theorem h608 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 7 = .G)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h600 d bad z x1)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x1)
  have u4 : (¬ (w 0 = .G)) := fun z => h587 d bad z u11
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h586 d bad u4 z x1)
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h604 d bad z x0 x1)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h214 d bad z u36 u105
  have u66 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h58 d bad u3 u36 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h606 d bad z x0 x1
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 x0)
  have u75 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h93 d bad u6 u29 z)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h607 d bad z x0 x1)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h251 d bad u44 u51 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h266 d bad u51 z u118
  have u82 : (¬ (Compatible (w 1) (w 14))) := fun z => h325 d bad z u114
  have u53 : (¬ (w 13 = .A)) := fun z => h520 d bad z u114 x1 u48
  have u112 : (¬ (Compatible (w 9) (w 13))) := fun z => h289 d bad u66 u75 z u114
  have u57 : (¬ (w 14 = .A)) := fun z => h121 d bad u6 z u82
  have u55 : (¬ (w 13 = .C)) := fun z => h243 d bad u40 z u112
  have u46 : (¬ (w 11 = .U)) := fun z => h33 d bad z u57
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  exact h260 d bad u45 u54 u117

private theorem h609 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 10) (w 12)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h600 d bad z x1)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h608 d bad z x1)
  have u27 : (¬ (w 6 = .C)) := fun z => h206 d bad z u32 u103
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x1)
  have u86 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h138 d bad u11 u32 z)
  have u76 : (¬ (Compatible (w 1) (w 8))) := fun z => h314 d bad z u86
  have u33 : (¬ (w 8 = .A)) := fun z => h97 d bad u6 z u76
  have u26 : (¬ (w 6 = .U)) := fun z => h29 d bad z u33
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u74 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h89 d bad u6 u25 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h587 d bad z u11
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h586 d bad u4 z x1)
  have u65 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h54 d bad u3 u32 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h22 d bad u11 z)
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h295 d bad z x0
  have u82 : (¬ (Compatible (w 1) (w 14))) := fun z => h325 d bad z x0
  have u53 : (¬ (w 13 = .A)) := fun z => h520 d bad z x0 x1 u48
  have u112 : (¬ (Compatible (w 9) (w 13))) := fun z => h288 d bad u65 u74 z x0
  have u56 : (¬ (w 13 = .G)) := fun z => h66 d bad u3 z u68
  have u57 : (¬ (w 14 = .A)) := fun z => h121 d bad u6 z u82
  have u55 : (¬ (w 13 = .C)) := fun z => h243 d bad u40 z u112
  have u46 : (¬ (w 11 = .U)) := fun z => h33 d bad z u57
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  exact h260 d bad u45 u54 u117

private theorem h610 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .C)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x1)
  have u4 : (¬ (w 0 = .G)) := fun z => h587 d bad z u11
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h586 d bad u4 z x1)
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h609 d bad z x1
  have u51 : (¬ (w 12 = .C)) := fun z => h251 d bad u44 z u114
  have u45 : (¬ (w 11 = .A)) := fun z => h603 d bad z u51 x1
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h267 d bad u52 z u118
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u87 : (Compatible (w 2) (w 13)) := Classical.byContradiction (fun z => h142 d bad u11 u56 z)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h600 d bad z x1)
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h121 d bad u6 u57 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h608 d bad z x1)
  have u27 : (¬ (w 6 = .C)) := fun z => h206 d bad z u32 u103
  have u86 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h138 d bad u11 u32 z)
  have u76 : (¬ (Compatible (w 1) (w 8))) := fun z => h314 d bad z u86
  have u33 : (¬ (w 8 = .A)) := fun z => h97 d bad u6 z u76
  have u26 : (¬ (w 6 = .U)) := fun z => h29 d bad z u33
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u13 : (¬ (w 3 = .A)) := fun z => h411 d bad z u25
  have u16 : (¬ (w 3 = .G)) := fun z => h591 d bad z u11
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z x0 u16)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h25 d bad u14 z)
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h85 d bad u6 u21 z)
  have u102 : (Compatible (w 5) (w 11)) := Classical.byContradiction (fun z => h200 d bad u21 u46 z)
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h308 d bad u73 z
  have u98 : (¬ (Compatible (w 4) (w 12))) := fun z => h321 d bad u82 u87 z u102
  have u20 : (¬ (w 4 = .G)) := fun z => h130 d bad u11 z u84
  have u19 : (¬ (w 4 = .C)) := fun z => h186 d bad z u52 u98
  exact h405 d bad u20 u16 x0 u19

private theorem h611 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 1 = .G)) → False := by
  intro x0
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h585 d bad z x0)
  have u4 : (¬ (w 0 = .G)) := fun z => h587 d bad z u11
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h586 d bad u4 z x0)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h18 d bad u3 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h280 d bad u3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h281 d bad u3 z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h600 d bad z x0)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h608 d bad z x0)
  have u86 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h138 d bad u11 u32 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h206 d bad z u32 u103
  have u76 : (¬ (Compatible (w 1) (w 8))) := fun z => h314 d bad z u86
  have u33 : (¬ (w 8 = .A)) := fun z => h97 d bad u6 z u76
  have u26 : (¬ (w 6 = .U)) := fun z => h29 d bad z u33
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h609 d bad z x0
  have u51 : (¬ (w 12 = .C)) := fun z => h251 d bad u44 z u114
  have u45 : (¬ (w 11 = .A)) := fun z => h603 d bad z u51 x0
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h33 d bad u46 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h257 d bad u46 z u116
  have u53 : (¬ (w 13 = .A)) := fun z => h261 d bad u46 z u117
  have u82 : (Compatible (w 1) (w 14)) := Classical.byContradiction (fun z => h121 d bad u6 u57 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h269 d bad z u57 u119
  have u54 : (¬ (w 13 = .U)) := fun z => h273 d bad z u57 u120
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h267 d bad u52 z u118
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u87 : (Compatible (w 2) (w 13)) := Classical.byContradiction (fun z => h142 d bad u11 u56 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h610 d bad z x0)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad u15 z u88
  have u91 : (Compatible (w 3) (w 12)) := Classical.byContradiction (fun z => h158 d bad u15 u52 z)
  have u89 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h150 d bad u15 u32 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h162 d bad z u24 u92
  have u97 : (¬ (Compatible (w 4) (w 11))) := fun z => h320 d bad u82 u87 u91 z
  have u93 : (¬ (Compatible (w 4) (w 6))) := fun z => h334 d bad u89 z
  have u17 : (¬ (w 4 = .A)) := fun z => h180 d bad z u46 u97
  have u18 : (¬ (w 4 = .U)) := fun z => h165 d bad z u25 u93
  exact h5 d bad u17 u18 u19 u20

private theorem h612 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .C) → False := by
  intro x0
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u61 : (¬ (Compatible (w 0) (w 1))) := fun z => h284 d bad z
  exact h38 d bad x0 u8 u61

private theorem h613 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .C) → False := by
  intro x0
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u70 : (¬ (Compatible (w 1) (w 2))) := fun z => h302 d bad z
  exact h75 d bad u8 x0 u70

private theorem h614 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 9 = .C) → False := by
  intro x0
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u77 : (¬ (Compatible (w 1) (w 9))) := fun z => h315 d bad z
  exact h103 d bad u8 x0 u77

private theorem h615 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 10 = .C) → False := by
  intro x0
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u78 : (¬ (Compatible (w 1) (w 10))) := fun z => h316 d bad z
  exact h107 d bad u8 x0 u78

private theorem h616 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .G) → False := by
  intro x0
  have u39 : (¬ (w 9 = .C)) := fun z => h614 d bad z
  exact h23 d bad x0 u39

private theorem h617 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .G) → False := by
  intro x0
  have u43 : (¬ (w 10 = .C)) := fun z => h615 d bad z
  exact h19 d bad x0 u43

private theorem h620 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .A) → False := by
  intro x0
  have u4 : (¬ (w 0 = .G)) := fun z => h617 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h612 d bad z
  exact h583 d bad x0 u4 u3

private theorem h621 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .U) → False := by
  intro x0
  have u4 : (¬ (w 0 = .G)) := fun z => h617 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h612 d bad z
  have u1 : (¬ (w 0 = .A)) := fun z => h277 d bad z x0
  have u2 : (¬ (w 0 = .U)) := fun z => h279 d bad z x0
  exact h1 d bad u1 u2 u3 u4

private theorem h622 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .G) → False := by
  intro x0
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h620 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h621 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h258 d bad z x0 u116
  have u59 : (¬ (w 14 = .C)) := fun z => h271 d bad x0 z u119
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  exact h35 d bad u48 u59

private theorem h625 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .A) → (¬ (Compatible (w 6) (w 12))) → (¬ (Compatible (w 2) (w 6))) → (¬ (w 6 = .C)) → (¬ (Compatible (w 10) (w 12))) → False := by
  intro x0 x1 x2 x3 x4
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h617 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h612 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h616 d bad z
  have u42 : (¬ (w 10 = .U)) := fun z => h249 d bad z x0 x4
  have u26 : (¬ (w 6 = .U)) := fun z => h209 d bad z x0 x1
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x3 u28)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u10 : (¬ (w 2 = .U)) := fun z => h133 d bad z u25 x2
  have u9 : (¬ (w 2 = .A)) := fun z => h487 d bad u2 z
  exact h3 d bad u9 u10 u11 u12

private theorem h626 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 7 = .C) → (w 11 = .G) → (¬ (w 6 = .C)) → (Compatible (w 2) (w 13)) → (Compatible (w 1) (w 14)) → False := by
  intro x0 x1 x2 x3 x4
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u52 : (¬ (w 12 = .G)) := fun z => h622 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h617 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h612 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h616 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad x1 z u116
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad x4 z
  have u75 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h95 d bad u8 x0 z)
  have u107 : (Compatible (w 7) (w 11)) := Classical.byContradiction (fun z => h222 d bad x0 x1 z)
  have u85 : (¬ (Compatible (w 2) (w 6))) := fun z => h311 d bad u75 z
  have u104 : (¬ (Compatible (w 6) (w 12))) := fun z => h322 d bad x4 x3 z u107
  have u49 : (¬ (w 12 = .A)) := fun z => h625 d bad z u104 u85 x2 u114
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u41 : (¬ (w 10 = .A)) := fun z => h248 d bad z u50 u114
  have u25 : (¬ (w 6 = .A)) := fun z => h208 d bad z u50 u104
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x2 u28)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u9 : (¬ (w 2 = .A)) := fun z => h563 d bad z u26
  have u10 : (¬ (w 2 = .U)) := fun z => h496 d bad u1 z
  exact h3 d bad u9 u10 u11 u12

private theorem h627 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .A) → (¬ (Compatible (w 4) (w 6))) → (w 3 = .C) → False := by
  intro x0 x1 x2
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h79 d bad u8 x2 z)
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad x2 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h162 d bad z u24 u92
  have u27 : (¬ (w 6 = .C)) := fun z => h432 d bad x2 z
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad x2 z u88
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad x0 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h563 d bad x0 z
  have u17 : (¬ (w 4 = .A)) := fun z => h176 d bad z u38 u96
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  exact h165 d bad u18 u25 x1

private theorem h628 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 4) (w 6))) → (w 3 = .C) → False := by
  intro x0 x1
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h616 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u71 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h79 d bad u8 x1 z)
  have u96 : (¬ (Compatible (w 4) (w 9))) := fun z => h303 d bad u71 z
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad x1 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h162 d bad z u24 u92
  have u27 : (¬ (w 6 = .C)) := fun z => h432 d bad x1 z
  have u20 : (¬ (w 4 = .G)) := fun z => h146 d bad x1 z u88
  have u9 : (¬ (w 2 = .A)) := fun z => h627 d bad z x0 x1
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad u10 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h571 d bad z u10
  have u18 : (¬ (w 4 = .U)) := fun z => h177 d bad z u37 u96
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 u19 u20)
  exact h164 d bad u17 u26 x0

private theorem h629 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 0) (w 12))) → (¬ (w 12 = .C)) → (¬ (Compatible (w 10) (w 12))) → False := by
  intro x0 x1 x2
  have u52 : (¬ (w 12 = .G)) := fun z => h622 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h612 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h617 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h566 d bad z x0 u52 x1 x2
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h16 d bad u1 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h60 d bad u1 z x0
  have u49 : (¬ (w 12 = .A)) := fun z => h249 d bad u42 z x2
  exact h13 d bad u49 u50 x1 u52

private theorem h630 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .C) → (¬ (Compatible (w 10) (w 12))) → False := by
  intro x0 x1
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u119 : (¬ (Compatible (w 12) (w 14))) := fun z => h349 d bad z
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h111 d bad u8 x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h270 d bad z u60 u119
  have u67 : (¬ (Compatible (w 0) (w 12))) := fun z => h290 d bad z u79
  exact h629 d bad u67 u51 x1

private theorem h631 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .C) → (Compatible (w 2) (w 13)) → (Compatible (w 1) (w 14)) → False := by
  intro x0 x1 x2
  have u46 : (¬ (w 11 = .U)) := fun z => h621 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h620 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h630 d bad z u114
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h432 d bad x0 z
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h628 d bad z x0)
  have u31 : (¬ (w 7 = .C)) := fun z => h626 d bad z u48 u27 x1 x2
  have u89 : (¬ (Compatible (w 3) (w 7))) := fun z => h334 d bad z u93
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h400 d bad z u28 u27 u31)
  exact h150 d bad x0 u32 u89

private theorem h632 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (w 2 = .A) → (Compatible (w 2) (w 13)) → (Compatible (w 1) (w 14)) → False := by
  intro x0 x1 x2 x3
  have u46 : (¬ (w 11 = .U)) := fun z => h621 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h620 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u26 : (¬ (w 6 = .U)) := fun z => h563 d bad x1 z
  have u14 : (¬ (w 3 = .U)) := fun z => h556 d bad z x1
  have u15 : (¬ (w 3 = .C)) := fun z => h631 d bad z x2 x3
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h630 d bad z u114
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h626 d bad z u48 x0 x2 x3
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x0 u28)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h400 d bad z u28 x0 u31)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h28 d bad u25 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h411 d bad z u25
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad u16 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h147 d bad u16 z u88
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h87 d bad u8 u23 z)
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h194 d bad u23 u32 z)
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h308 d bad u73 z
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h356 d bad u34 u15 u19 z u14 u100)
  exact h128 d bad x1 u18 u84

private theorem h633 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 4 = .U) → (w 2 = .A) → (¬ (w 3 = .C)) → False := by
  intro x0 x1 x2
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u14 : (¬ (w 3 = .U)) := fun z => h556 d bad z x1
  have u13 : (¬ (w 3 = .A)) := fun z => h144 d bad z x0 u88
  have u84 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h128 d bad x1 x0 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 x2 z)
  have u73 : (¬ (Compatible (w 1) (w 5))) := fun z => h308 d bad z u84
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad u16 z)
  exact h87 d bad u8 u23 u73

private theorem h634 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 5 = .C) → (¬ (w 4 = .C)) → (w 12 = .U) → (Compatible (w 2) (w 13)) → (Compatible (w 1) (w 14)) → False := by
  intro x0 x1 x2 x3 x4
  have u46 : (¬ (w 11 = .U)) := fun z => h621 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h620 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h612 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h617 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h616 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h631 d bad z x3 x4
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad x4 z
  have u41 : (¬ (w 10 = .A)) := fun z => h248 d bad z x2 u114
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u10 : (¬ (w 2 = .U)) := fun z => h496 d bad u1 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u18 : (¬ (w 4 = .U)) := fun z => h633 d bad z u9 u15
  have u47 : (¬ (w 11 = .C)) := fun z => h630 d bad z u114
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h163 d bad z x0 u92
  have u102 : (Compatible (w 5) (w 11)) := Classical.byContradiction (fun z => h202 d bad x0 u48 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 x1 u20)
  have u98 : (¬ (Compatible (w 4) (w 12))) := fun z => h321 d bad x4 x3 z u102
  exact h184 d bad u17 x2 u98

private theorem h635 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 4 = .C)) → (w 12 = .U) → (Compatible (w 2) (w 13)) → (Compatible (w 1) (w 14)) → False := by
  intro x0 x1 x2 x3
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h612 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h617 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h616 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad x3 z
  have u41 : (¬ (w 10 = .A)) := fun z => h248 d bad z x1 u114
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u10 : (¬ (w 2 = .U)) := fun z => h496 d bad u1 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h632 d bad z u9 x2 x3)
  have u32 : (¬ (w 7 = .G)) := fun z => h206 d bad u27 z u103
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h214 d bad z u36 u105
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad u9 z)
  have u74 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h91 d bad u8 u27 z)
  have u106 : (¬ (Compatible (w 7) (w 9))) := fun z => h309 d bad u74 z
  have u29 : (¬ (w 7 = .A)) := fun z => h216 d bad z u38 u106
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u14 : (¬ (w 3 = .U)) := fun z => h556 d bad z u9
  have u15 : (¬ (w 3 = .C)) := fun z => h631 d bad z x2 x3
  have u23 : (¬ (w 5 = .C)) := fun z => h634 d bad z x0 x1 x2 x3
  have u16 : (¬ (w 3 = .G)) := fun z => h27 d bad z u23
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h405 d bad z u16 u15 x0)
  have u89 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h148 d bad u13 u30 z)
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h167 d bad u20 u27 z)
  exact h334 d bad u89 u93

private theorem h636 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .U) → (Compatible (w 2) (w 13)) → (Compatible (w 1) (w 14)) → False := by
  intro x0 x1 x2
  have u46 : (¬ (w 11 = .U)) := fun z => h621 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h620 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h617 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h612 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h616 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h631 d bad z x1 x2
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h630 d bad z u114
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h248 d bad z x0 u114
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u10 : (¬ (w 2 = .U)) := fun z => h496 d bad u1 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u14 : (¬ (w 3 = .U)) := fun z => h556 d bad z u9
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h635 d bad z x0 x1 x2)
  have u16 : (¬ (w 3 = .G)) := fun z => h147 d bad z u19 u88
  have u97 : (Compatible (w 4) (w 11)) := Classical.byContradiction (fun z => h182 d bad u19 u48 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u91 : (¬ (Compatible (w 3) (w 12))) := fun z => h320 d bad x2 x1 z u97
  exact h156 d bad u13 x0 u91

private theorem h637 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (Compatible (w 2) (w 13)) → (Compatible (w 1) (w 14)) → False := by
  intro x0 x1 x2
  have u52 : (¬ (w 12 = .G)) := fun z => h622 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h621 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h620 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h612 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h617 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h616 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h630 d bad z u114
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad u48 z u116
  have u50 : (¬ (w 12 = .U)) := fun z => h636 d bad z x1 x2
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u42 : (¬ (w 10 = .U)) := fun z => h249 d bad z u49 u114
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u9 : (¬ (w 2 = .A)) := fun z => h487 d bad u2 z
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u25 : (¬ (w 6 = .A)) := fun z => h571 d bad z u10
  have u13 : (¬ (w 3 = .A)) := fun z => h508 d bad u10 z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad u10 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h631 d bad z x1 x2
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 x0)
  have u26 : (¬ (w 6 = .U)) := fun z => h448 d bad z u14
  have u91 : (Compatible (w 3) (w 12)) := Classical.byContradiction (fun z => h157 d bad u14 u49 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 u26 z u28)
  have u97 : (¬ (Compatible (w 4) (w 11))) := fun z => h320 d bad x2 x1 u91 z
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad u27 z)
  have u74 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h91 d bad u8 u27 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h206 d bad u27 z u103
  have u19 : (¬ (w 4 = .C)) := fun z => h182 d bad z u48 u97
  have u31 : (¬ (w 7 = .C)) := fun z => h214 d bad z u36 u105
  have u106 : (¬ (Compatible (w 7) (w 9))) := fun z => h309 d bad u74 z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h405 d bad z x0 u15 u19)
  have u30 : (¬ (w 7 = .U)) := fun z => h217 d bad z u37 u106
  have u93 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h167 d bad u20 u27 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u89 : (¬ (Compatible (w 3) (w 7))) := fun z => h334 d bad z u93
  exact h149 d bad u14 u29 u89

private theorem h638 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 2) (w 13)) → (Compatible (w 1) (w 14)) → False := by
  intro x0 x1
  have u46 : (¬ (w 11 = .U)) := fun z => h621 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h620 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u52 : (¬ (w 12 = .G)) := fun z => h622 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h617 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h612 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h616 d bad z
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h630 d bad z u114
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad u48 z u116
  have u50 : (¬ (w 12 = .U)) := fun z => h636 d bad z x0 x1
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u42 : (¬ (w 10 = .U)) := fun z => h249 d bad z u49 u114
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u9 : (¬ (w 2 = .A)) := fun z => h487 d bad u2 z
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h637 d bad z x0 x1)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad u16 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h147 d bad u16 z u88
  have u20 : (¬ (w 4 = .G)) := fun z => h163 d bad z u23 u92
  have u102 : (Compatible (w 5) (w 11)) := Classical.byContradiction (fun z => h202 d bad u23 u48 z)
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h87 d bad u8 u23 z)
  have u98 : (¬ (Compatible (w 4) (w 12))) := fun z => h321 d bad x1 x0 z u102
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h308 d bad u73 z
  have u18 : (¬ (w 4 = .U)) := fun z => h185 d bad z u49 u98
  have u17 : (¬ (w 4 = .A)) := fun z => h129 d bad u10 z u84
  exact h5 d bad u17 u18 u19 u20

private theorem h639 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 12 = .A) → (Compatible (w 1) (w 14)) → False := by
  intro x0 x1
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h621 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h620 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h617 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h612 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h616 d bad z
  have u87 : (¬ (Compatible (w 2) (w 13))) := fun z => h638 d bad z x1
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h630 d bad z u114
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad u48 z u117
  have u54 : (¬ (w 13 = .U)) := fun z => h264 d bad x0 z u118
  have u42 : (¬ (w 10 = .U)) := fun z => h249 d bad z x0 u114
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u1 : (¬ (w 0 = .A)) := fun z => h16 d bad z u42
  have u10 : (¬ (w 2 = .U)) := fun z => h141 d bad z u53 u87
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  exact h487 d bad u2 u9

private theorem h640 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 1) (w 14)) → False := by
  intro x0
  have u45 : (¬ (w 11 = .A)) := fun z => h620 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h621 d bad z
  have u116 : (¬ (Compatible (w 11) (w 12))) := fun z => h346 d bad z
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  have u52 : (¬ (w 12 = .G)) := fun z => h622 d bad z
  have u118 : (¬ (Compatible (w 12) (w 13))) := fun z => h348 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h617 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h612 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h616 d bad z
  have u114 : (¬ (Compatible (w 10) (w 12))) := fun z => h325 d bad x0 z
  have u47 : (¬ (w 11 = .C)) := fun z => h630 d bad z u114
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h35 d bad u48 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h259 d bad u48 z u116
  have u55 : (¬ (w 13 = .C)) := fun z => h263 d bad u48 z u117
  have u56 : (¬ (w 13 = .G)) := fun z => h275 d bad z u59 u120
  have u87 : (¬ (Compatible (w 2) (w 13))) := fun z => h638 d bad z x0
  have u49 : (¬ (w 12 = .A)) := fun z => h639 d bad z x0
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u53 : (¬ (w 13 = .A)) := fun z => h265 d bad u50 z u118
  have u41 : (¬ (w 10 = .A)) := fun z => h248 d bad z u50 u114
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u2 : (¬ (w 0 = .U)) := fun z => h17 d bad z u41
  have u9 : (¬ (w 2 = .A)) := fun z => h140 d bad z u54 u87
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  exact h496 d bad u1 u10

private theorem h641 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 14 = .C) → False := by
  intro x0
  have u82 : (¬ (Compatible (w 1) (w 14))) := fun z => h640 d bad z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  exact h123 d bad u8 x0 u82

private theorem h642 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 11 = .G) → False := by
  intro x0
  have u59 : (¬ (w 14 = .C)) := fun z => h641 d bad z
  exact h35 d bad x0 u59

private theorem h643 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 11 = .C)) → False := by
  intro x0
  have u48 : (¬ (w 11 = .G)) := fun z => h642 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h621 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h620 d bad z
  exact h12 d bad u45 u46 x0 u48

private theorem h644 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 14 = .G)) → False := by
  intro x0
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h643 d bad z)
  exact h34 d bad u47 x0

private theorem h645 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 1) (w 11))) → False := by
  intro x0
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h643 d bad z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  exact h111 d bad u8 u47 x0

private theorem h646 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .G) → False := by
  intro x0
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h643 d bad z)
  have u117 : (¬ (Compatible (w 11) (w 13))) := fun z => h347 d bad z
  exact h262 d bad u47 x0 u117

private theorem h647 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 10) (w 12))) → False := by
  intro x0
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h643 d bad z)
  exact h630 d bad u47 x0

private theorem h650 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .C) → False := by
  intro x0
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h644 d bad z)
  have u120 : (¬ (Compatible (w 13) (w 14))) := fun z => h350 d bad z
  exact h274 d bad x0 u60 u120

private theorem h652 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (Compatible (w 0) (w 13)) → False := by
  intro x0
  have u79 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h645 d bad z)
  exact h292 d bad x0 u79

private theorem h655 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (Compatible (w 9) (w 13)) → (w 9 = .A) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h647 d bad z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u74 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h91 d bad u8 x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h206 d bad x0 z u103
  have u31 : (¬ (w 7 = .C)) := fun z => h214 d bad z u36 u105
  have u106 : (¬ (Compatible (w 7) (w 9))) := fun z => h309 d bad u74 z
  have u65 : (¬ (Compatible (w 0) (w 7))) := fun z => h288 d bad z u74 x1 u114
  have u30 : (¬ (w 7 = .U)) := fun z => h217 d bad z x2 u106
  have u29 : (¬ (w 7 = .A)) := fun z => h53 d bad x3 z u65
  exact h8 d bad u29 u30 u31 u32

private theorem h656 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → (w 7 = .G) → (w 8 = .A) → (w 2 = .U) → False := by
  intro x0 x1 x2 x3
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h147 d bad x0 z u88
  have u20 : (¬ (w 4 = .G)) := fun z => h163 d bad z u23 u92
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h87 d bad u8 u23 z)
  have u100 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h194 d bad u23 x1 z)
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h308 d bad u73 z
  have u95 : (¬ (Compatible (w 4) (w 8))) := fun z => h343 d bad z u100
  have u17 : (¬ (w 4 = .A)) := fun z => h129 d bad x3 z u84
  have u18 : (¬ (w 4 = .U)) := fun z => h173 d bad z x2 u95
  exact h5 d bad u17 u18 u19 u20

private theorem h661 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → (w 0 = .A) → False := by
  intro x0 x1
  have u12 : (¬ (w 2 = .G)) := fun z => h616 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h652 d bad z
  have u55 : (¬ (w 13 = .C)) := fun z => h650 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h646 d bad z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u103 : (¬ (Compatible (w 6) (w 7))) := fun z => h344 d bad z
  have u105 : (¬ (Compatible (w 7) (w 8))) := fun z => h345 d bad z
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h647 d bad z)
  have u54 : (¬ (w 13 = .U)) := fun z => h64 d bad x1 z u68
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u10 : (¬ (w 2 = .U)) := fun z => h496 d bad x1 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad u9 z)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h241 d bad u38 u53 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u74 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h91 d bad u8 x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h206 d bad x0 z u103
  have u31 : (¬ (w 7 = .C)) := fun z => h214 d bad z u36 u105
  have u106 : (¬ (Compatible (w 7) (w 9))) := fun z => h309 d bad u74 z
  have u65 : (¬ (Compatible (w 0) (w 7))) := fun z => h288 d bad z u74 u112 u114
  have u29 : (¬ (w 7 = .A)) := fun z => h216 d bad z u38 u106
  have u30 : (¬ (w 7 = .U)) := fun z => h52 d bad x1 z u65
  exact h8 d bad u29 u30 u31 u32

private theorem h662 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .A) → (w 3 = .G) → False := by
  intro x0 x1
  have u88 : (¬ (Compatible (w 3) (w 4))) := fun z => h333 d bad z
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h652 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h616 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h646 d bad z
  have u55 : (¬ (w 13 = .C)) := fun z => h650 d bad z
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h647 d bad z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h27 d bad x1 z)
  have u73 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h87 d bad u8 u23 z)
  have u84 : (¬ (Compatible (w 2) (w 4))) := fun z => h308 d bad u73 z
  have u19 : (¬ (w 4 = .C)) := fun z => h147 d bad x1 z u88
  have u10 : (¬ (w 2 = .U)) := fun z => h496 d bad x0 z
  have u54 : (¬ (w 13 = .U)) := fun z => h64 d bad x0 z u68
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h20 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h556 d bad z u9
  have u26 : (¬ (w 6 = .U)) := fun z => h563 d bad u9 z
  have u18 : (¬ (w 4 = .U)) := fun z => h128 d bad u9 z u84
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h241 d bad u38 u53 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h518 d bad z u112 u114 x0 u38 u8 u19
  have u27 : (¬ (w 6 = .C)) := fun z => h661 d bad z x0
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h28 d bad u25 z)
  have u66 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h56 d bad x0 u34 z)
  have u100 : (¬ (Compatible (w 5) (w 7))) := fun z => h356 d bad u34 u15 u19 u18 u14 z
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h289 d bad u66 z u112 u114
  have u32 : (¬ (w 7 = .G)) := fun z => h194 d bad u23 z u100
  have u31 : (¬ (w 7 = .C)) := fun z => h95 d bad u8 z u75
  exact h400 d bad u32 u28 u27 u31

private theorem h663 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .G) → False := by
  intro x0
  have u4 : (¬ (w 0 = .G)) := fun z => h617 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h612 d bad z
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h652 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h616 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h646 d bad z
  have u55 : (¬ (w 13 = .C)) := fun z => h650 d bad z
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h647 d bad z)
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u1 : (¬ (w 0 = .A)) := fun z => h662 d bad z x0
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u9 : (¬ (w 2 = .A)) := fun z => h487 d bad u2 z
  have u53 : (¬ (w 13 = .A)) := fun z => h65 d bad u2 z u68
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad u10 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h571 d bad z u10
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h240 d bad u37 u54 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h655 d bad z u112 u37 u2
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h29 d bad u26 z)
  have u66 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h57 d bad u2 u33 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h656 d bad x0 z u33 u10
  have u75 : (¬ (Compatible (w 1) (w 7))) := fun z => h289 d bad u66 z u112 u114
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h400 d bad u32 u28 u27 z)
  exact h95 d bad u8 u31 u75

private theorem h664 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 0 = .U) → False := by
  intro x0
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h652 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h616 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h646 d bad z
  have u55 : (¬ (w 13 = .C)) := fun z => h650 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h663 d bad z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h643 d bad z)
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h487 d bad x0 z
  have u53 : (¬ (w 13 = .A)) := fun z => h65 d bad x0 z u68
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h21 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h508 d bad u10 z
  have u25 : (¬ (w 6 = .A)) := fun z => h571 d bad z u10
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h240 d bad u37 u54 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h655 d bad z u112 u37 x0
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u14 : (¬ (w 3 = .U)) := fun z => h448 d bad u26 z
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h26 d bad u15 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h499 d bad u15 u47 x0 u37 u8 z)
  exact h162 d bad u19 u24 u92

private theorem h665 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 0 = .A)) → False := by
  intro x0
  have u2 : (¬ (w 0 = .U)) := fun z => h664 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h612 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h617 d bad z
  exact h1 d bad x0 u2 u3 u4

private theorem h667 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 2 = .U) → False := by
  intro x0
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h665 d bad z)
  exact h496 d bad u1 x0

private theorem h669 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 13 = .U) → False := by
  intro x0
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h665 d bad z)
  have u68 : (¬ (Compatible (w 0) (w 13))) := fun z => h652 d bad z
  exact h64 d bad u1 x0 u68

private theorem h671 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .C) → False := by
  intro x0
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h665 d bad z)
  exact h661 d bad x0 u1

private theorem h672 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 2 = .A)) → False := by
  intro x0
  have u10 : (¬ (w 2 = .U)) := fun z => h667 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h616 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z
  exact h3 d bad x0 u10 u11 u12

private theorem h674 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 13 = .A)) → False := by
  intro x0
  have u54 : (¬ (w 13 = .U)) := fun z => h669 d bad z
  have u55 : (¬ (w 13 = .C)) := fun z => h650 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h646 d bad z
  exact h14 d bad x0 u54 u55 u56

private theorem h676 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 9 = .U)) → False := by
  intro x0
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h672 d bad z)
  exact h20 d bad u9 x0

private theorem h677 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .U) → False := by
  intro x0
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h672 d bad z)
  exact h556 d bad x0 u9

private theorem h678 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 6 = .U) → False := by
  intro x0
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h672 d bad z)
  exact h563 d bad u9 x0

private theorem h680 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (Compatible (w 9) (w 13))) → False := by
  intro x0
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h676 d bad z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h674 d bad z)
  exact h241 d bad u38 u53 x0

private theorem h681 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 6 = .A)) → False := by
  intro x0
  have u26 : (¬ (w 6 = .U)) := fun z => h678 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h536 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h671 d bad z
  exact h7 d bad x0 u26 u27 u28

private theorem h684 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (w 3 = .A) → False := by
  intro x0
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h681 d bad z)
  exact h411 d bad x0 u25

private theorem h686 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 3 = .C)) → False := by
  intro x0
  have u13 : (¬ (w 3 = .A)) := fun z => h684 d bad z
  have u14 : (¬ (w 3 = .U)) := fun z => h677 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h663 d bad z
  exact h4 d bad u13 u14 x0 u16

private theorem h688 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 5 = .G)) → False := by
  intro x0
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h686 d bad z)
  exact h26 d bad u15 x0

private theorem h692 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : (¬ (w 4 = .C)) → False := by
  intro x0
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h686 d bad z)
  have u114 : (Compatible (w 10) (w 12)) := Classical.byContradiction (fun z => h647 d bad z)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h665 d bad z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h676 d bad z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h611 d bad z)
  have u112 : (Compatible (w 9) (w 13)) := Classical.byContradiction (fun z => h680 d bad z)
  exact h518 d bad u15 u112 u114 u1 u38 u8 x0

private theorem h694 {w : Sequence 15} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) : False := by
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h692 d bad z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h688 d bad z)
  have u92 : (¬ (Compatible (w 4) (w 5))) := fun z => h340 d bad z
  exact h162 d bad u19 u24 u92

theorem law {w : Sequence 15} (d : UniqueDesigns w target) : ¬ (ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 11)) := h694 d
#print axioms law
end Port12
