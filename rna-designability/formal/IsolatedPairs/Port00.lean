import IsolatedPairs.RivalList
import IsolatedPairs.Eligible
import IsolatedPairs.ExchangeColor
open RNA
namespace Port00
set_option autoImplicit false
set_option maxHeartbeats 0
set_option maxRecDepth 32000
macro "edge!" i:num j:num : term => `((⟨$i,$j,by decide⟩ : Arc 22))
def target : SecondaryStructure 22 := RivalList.make [edge! 0 10, edge! 1 8, edge! 2 4, edge! 5 7, edge! 11 21, edge! 12 19, edge! 13 15, edge! 16 18] (by decide)
private theorem h1 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 0 = .A)) → (¬ (w 0 = .U)) → (¬ (w 0 = .C)) → (¬ (w 0 = .G)) → False := fun a b c d => by cases eq : w 0 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h2 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 1 = .A)) → (¬ (w 1 = .U)) → (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → False := fun a b c d => by cases eq : w 1 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h3 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .A)) → (¬ (w 2 = .U)) → (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → False := fun a b c d => by cases eq : w 2 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h4 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .A)) → (¬ (w 3 = .U)) → (¬ (w 3 = .C)) → (¬ (w 3 = .G)) → False := fun a b c d => by cases eq : w 3 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h6 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .A)) → (¬ (w 5 = .U)) → (¬ (w 5 = .C)) → (¬ (w 5 = .G)) → False := fun a b c d => by cases eq : w 5 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h7 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .A)) → (¬ (w 6 = .U)) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → False := fun a b c d => by cases eq : w 6 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h10 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 9 = .A)) → (¬ (w 9 = .U)) → (¬ (w 9 = .C)) → (¬ (w 9 = .G)) → False := fun a b c d => by cases eq : w 9 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h12 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 11 = .A)) → (¬ (w 11 = .U)) → (¬ (w 11 = .C)) → (¬ (w 11 = .G)) → False := fun a b c d => by cases eq : w 11 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h13 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 12 = .A)) → (¬ (w 12 = .U)) → (¬ (w 12 = .C)) → (¬ (w 12 = .G)) → False := fun a b c d => by cases eq : w 12 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h14 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .A)) → (¬ (w 13 = .U)) → (¬ (w 13 = .C)) → (¬ (w 13 = .G)) → False := fun a b c d => by cases eq : w 13 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h15 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .A)) → (¬ (w 14 = .U)) → (¬ (w 14 = .C)) → (¬ (w 14 = .G)) → False := fun a b c d => by cases eq : w 14 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h17 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 16 = .A)) → (¬ (w 16 = .U)) → (¬ (w 16 = .C)) → (¬ (w 16 = .G)) → False := fun a b c d => by cases eq : w 16 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h18 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 17 = .A)) → (¬ (w 17 = .U)) → (¬ (w 17 = .C)) → (¬ (w 17 = .G)) → False := fun a b c d => by cases eq : w 17 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h21 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 20 = .A)) → (¬ (w 20 = .U)) → (¬ (w 20 = .C)) → (¬ (w 20 = .G)) → False := fun a b c d => by cases eq : w 20 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h23 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (¬ (w 10 = .U)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h24 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (¬ (w 10 = .A)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h25 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (¬ (w 10 = .G)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h26 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (¬ (w 10 = .C)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h27 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (¬ (w 8 = .U)) → False := fun a b => b ((d.1 (edge! 1 8) (by decide) : w 8 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h28 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (¬ (w 8 = .A)) → False := fun a b => b ((d.1 (edge! 1 8) (by decide) : w 8 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h29 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (¬ (w 8 = .G)) → False := fun a b => b ((d.1 (edge! 1 8) (by decide) : w 8 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h30 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (¬ (w 8 = .C)) → False := fun a b => b ((d.1 (edge! 1 8) (by decide) : w 8 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h31 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (¬ (w 4 = .U)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h32 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (¬ (w 4 = .A)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h33 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (¬ (w 4 = .G)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h34 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (¬ (w 4 = .C)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h35 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .A) → (¬ (w 7 = .U)) → False := fun a b => b ((d.1 (edge! 5 7) (by decide) : w 7 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h36 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (¬ (w 7 = .A)) → False := fun a b => b ((d.1 (edge! 5 7) (by decide) : w 7 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h37 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .C) → (¬ (w 7 = .G)) → False := fun a b => b ((d.1 (edge! 5 7) (by decide) : w 7 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h38 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .G) → (¬ (w 7 = .C)) → False := fun a b => b ((d.1 (edge! 5 7) (by decide) : w 7 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h39 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .A) → (¬ (w 21 = .U)) → False := fun a b => b ((d.1 (edge! 11 21) (by decide) : w 21 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h40 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .U) → (¬ (w 21 = .A)) → False := fun a b => b ((d.1 (edge! 11 21) (by decide) : w 21 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h41 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (¬ (w 21 = .G)) → False := fun a b => b ((d.1 (edge! 11 21) (by decide) : w 21 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h42 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (¬ (w 21 = .C)) → False := fun a b => b ((d.1 (edge! 11 21) (by decide) : w 21 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h43 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (¬ (w 19 = .U)) → False := fun a b => b ((d.1 (edge! 12 19) (by decide) : w 19 = (w 12).comp).trans (congrArg Nucleotide.comp a))

private theorem h44 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (¬ (w 19 = .A)) → False := fun a b => b ((d.1 (edge! 12 19) (by decide) : w 19 = (w 12).comp).trans (congrArg Nucleotide.comp a))

private theorem h45 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (¬ (w 19 = .G)) → False := fun a b => b ((d.1 (edge! 12 19) (by decide) : w 19 = (w 12).comp).trans (congrArg Nucleotide.comp a))

private theorem h46 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (¬ (w 19 = .C)) → False := fun a b => b ((d.1 (edge! 12 19) (by decide) : w 19 = (w 12).comp).trans (congrArg Nucleotide.comp a))

private theorem h47 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (¬ (w 15 = .U)) → False := fun a b => b ((d.1 (edge! 13 15) (by decide) : w 15 = (w 13).comp).trans (congrArg Nucleotide.comp a))

private theorem h48 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (¬ (w 15 = .A)) → False := fun a b => b ((d.1 (edge! 13 15) (by decide) : w 15 = (w 13).comp).trans (congrArg Nucleotide.comp a))

private theorem h49 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (¬ (w 15 = .G)) → False := fun a b => b ((d.1 (edge! 13 15) (by decide) : w 15 = (w 13).comp).trans (congrArg Nucleotide.comp a))

private theorem h50 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (¬ (w 15 = .C)) → False := fun a b => b ((d.1 (edge! 13 15) (by decide) : w 15 = (w 13).comp).trans (congrArg Nucleotide.comp a))

private theorem h51 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (¬ (w 18 = .U)) → False := fun a b => b ((d.1 (edge! 16 18) (by decide) : w 18 = (w 16).comp).trans (congrArg Nucleotide.comp a))

private theorem h52 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (¬ (w 18 = .A)) → False := fun a b => b ((d.1 (edge! 16 18) (by decide) : w 18 = (w 16).comp).trans (congrArg Nucleotide.comp a))

private theorem h53 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (¬ (w 18 = .G)) → False := fun a b => b ((d.1 (edge! 16 18) (by decide) : w 18 = (w 16).comp).trans (congrArg Nucleotide.comp a))

private theorem h54 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (¬ (w 18 = .C)) → False := fun a b => b ((d.1 (edge! 16 18) (by decide) : w 18 = (w 16).comp).trans (congrArg Nucleotide.comp a))

private theorem h55 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 1 = .U) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h56 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 1 = .A) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h57 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 1 = .G) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h58 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 1 = .C) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h59 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 7 = .U) → (¬ (Compatible (w 0) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h60 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 7 = .A) → (¬ (Compatible (w 0) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h61 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 7 = .G) → (¬ (Compatible (w 0) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h62 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 7 = .C) → (¬ (Compatible (w 0) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h63 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 9 = .U) → (¬ (Compatible (w 0) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h64 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 9 = .A) → (¬ (Compatible (w 0) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h65 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 9 = .G) → (¬ (Compatible (w 0) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h66 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 9 = .C) → (¬ (Compatible (w 0) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h67 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 12 = .U) → (¬ (Compatible (w 0) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h68 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 12 = .A) → (¬ (Compatible (w 0) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h69 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 12 = .G) → (¬ (Compatible (w 0) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h70 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 12 = .C) → (¬ (Compatible (w 0) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h79 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 21 = .U) → (¬ (Compatible (w 0) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h80 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 21 = .A) → (¬ (Compatible (w 0) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h81 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 21 = .G) → (¬ (Compatible (w 0) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h82 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 21 = .C) → (¬ (Compatible (w 0) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h83 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 2 = .U) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h84 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 2 = .A) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h85 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 2 = .G) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h86 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 2 = .C) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h87 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 3 = .U) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h88 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 3 = .A) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h89 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 3 = .G) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h90 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 3 = .C) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h91 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 5 = .U) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h92 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 5 = .A) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h93 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 5 = .G) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h94 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 5 = .C) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h95 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 6 = .U) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h96 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 6 = .A) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h97 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 6 = .G) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h98 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 6 = .C) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h99 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 9 = .U) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h100 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 9 = .A) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h101 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 9 = .G) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h102 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 9 = .C) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h103 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 11 = .U) → (¬ (Compatible (w 1) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h104 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 11 = .A) → (¬ (Compatible (w 1) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h105 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 11 = .G) → (¬ (Compatible (w 1) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h106 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 11 = .C) → (¬ (Compatible (w 1) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h111 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 3 = .U) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h112 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 3 = .A) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h113 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 3 = .G) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h114 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 3 = .C) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h115 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 6 = .U) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h116 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 6 = .A) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h117 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 6 = .G) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h118 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 6 = .C) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h119 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 7 = .U) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h120 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 7 = .A) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h121 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 7 = .G) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h122 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 7 = .C) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h123 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 9 = .U) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h124 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 9 = .A) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h125 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 9 = .G) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h126 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 9 = .C) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h127 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 10 = .U) → (¬ (Compatible (w 2) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h128 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 10 = .A) → (¬ (Compatible (w 2) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h129 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 10 = .G) → (¬ (Compatible (w 2) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h130 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 10 = .C) → (¬ (Compatible (w 2) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h135 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 4 = .U) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h136 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 4 = .A) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h137 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 4 = .G) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h138 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (w 4 = .C) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h139 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 5 = .U) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h140 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 5 = .A) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h141 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 5 = .G) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h142 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (w 5 = .C) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h147 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 7 = .U) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h148 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 7 = .A) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h149 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 7 = .G) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h150 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (w 7 = .C) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h151 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 8 = .U) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h152 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 8 = .A) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h153 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 8 = .G) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h154 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (w 8 = .C) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h155 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 9 = .U) → (¬ (Compatible (w 3) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h156 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 9 = .A) → (¬ (Compatible (w 3) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h157 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 9 = .G) → (¬ (Compatible (w 3) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h158 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (w 9 = .C) → (¬ (Compatible (w 3) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h159 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 10 = .U) → (¬ (Compatible (w 3) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h160 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 10 = .A) → (¬ (Compatible (w 3) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h161 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 10 = .G) → (¬ (Compatible (w 3) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h162 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (w 10 = .C) → (¬ (Compatible (w 3) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h163 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (w 5 = .U) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h164 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .U) → (w 5 = .A) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h165 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (w 5 = .G) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h166 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .G) → (w 5 = .C) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h167 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (w 6 = .U) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h168 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .U) → (w 6 = .A) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h169 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (w 6 = .G) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h170 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .G) → (w 6 = .C) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h171 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (w 8 = .U) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h172 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .U) → (w 8 = .A) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h173 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (w 8 = .G) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h174 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .G) → (w 8 = .C) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h175 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (w 9 = .U) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h176 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .U) → (w 9 = .A) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h177 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (w 9 = .G) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h178 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .G) → (w 9 = .C) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h179 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .A) → (w 6 = .U) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h180 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (w 6 = .A) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h181 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .C) → (w 6 = .G) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h182 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .G) → (w 6 = .C) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h183 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .A) → (w 9 = .U) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h184 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (w 9 = .A) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h185 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .C) → (w 9 = .G) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h186 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .G) → (w 9 = .C) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h187 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .A) → (w 10 = .U) → (¬ (Compatible (w 5) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h188 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (w 10 = .A) → (¬ (Compatible (w 5) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h189 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .C) → (w 10 = .G) → (¬ (Compatible (w 5) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h190 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .G) → (w 10 = .C) → (¬ (Compatible (w 5) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h191 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .A) → (w 7 = .U) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h192 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .U) → (w 7 = .A) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h193 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 7 = .G) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h194 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (w 7 = .C) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h195 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .A) → (w 8 = .U) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h196 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .U) → (w 8 = .A) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h197 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 8 = .G) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h198 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (w 8 = .C) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h199 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .A) → (w 9 = .U) → (¬ (Compatible (w 6) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h200 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .U) → (w 9 = .A) → (¬ (Compatible (w 6) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h201 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 9 = .G) → (¬ (Compatible (w 6) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h202 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (w 9 = .C) → (¬ (Compatible (w 6) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h203 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .A) → (w 10 = .U) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h204 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .U) → (w 10 = .A) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h205 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 10 = .G) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h206 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (w 10 = .C) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h207 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .A) → (w 8 = .U) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h208 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .U) → (w 8 = .A) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h209 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .C) → (w 8 = .G) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h210 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .G) → (w 8 = .C) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h211 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .A) → (w 9 = .U) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h212 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .U) → (w 9 = .A) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h213 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .C) → (w 9 = .G) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h214 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .G) → (w 9 = .C) → (¬ (Compatible (w 7) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h215 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .A) → (w 9 = .U) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h216 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .U) → (w 9 = .A) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h217 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .C) → (w 9 = .G) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h218 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .G) → (w 9 = .C) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h219 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .A) → (w 10 = .U) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h220 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .U) → (w 10 = .A) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h221 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .C) → (w 10 = .G) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h222 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .G) → (w 10 = .C) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h223 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .A) → (w 21 = .U) → (¬ (Compatible (w 8) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h224 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .U) → (w 21 = .A) → (¬ (Compatible (w 8) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h225 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .C) → (w 21 = .G) → (¬ (Compatible (w 8) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h226 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .G) → (w 21 = .C) → (¬ (Compatible (w 8) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h227 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .A) → (w 10 = .U) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h228 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .U) → (w 10 = .A) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h229 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .C) → (w 10 = .G) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h230 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .G) → (w 10 = .C) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h235 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .A) → (w 20 = .U) → (¬ (Compatible (w 9) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h236 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .U) → (w 20 = .A) → (¬ (Compatible (w 9) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h237 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .C) → (w 20 = .G) → (¬ (Compatible (w 9) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h238 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .G) → (w 20 = .C) → (¬ (Compatible (w 9) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h243 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .A) → (w 11 = .U) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h244 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .U) → (w 11 = .A) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h245 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .C) → (w 11 = .G) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h246 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .G) → (w 11 = .C) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h248 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .U) → (w 19 = .A) → (¬ (Compatible (w 10) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h255 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .A) → (w 12 = .U) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h256 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .U) → (w 12 = .A) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h257 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (w 12 = .G) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h258 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (w 12 = .C) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h260 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .U) → (w 18 = .A) → (¬ (Compatible (w 11) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h263 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .A) → (w 20 = .U) → (¬ (Compatible (w 11) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h264 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .U) → (w 20 = .A) → (¬ (Compatible (w 11) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h265 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (w 20 = .G) → (¬ (Compatible (w 11) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h266 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (w 20 = .C) → (¬ (Compatible (w 11) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h267 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 13 = .U) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h268 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 13 = .A) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h269 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 13 = .G) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h270 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 13 = .C) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h271 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 14 = .U) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h272 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 14 = .A) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h273 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 14 = .G) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h274 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 14 = .C) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h275 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 16 = .U) → (¬ (Compatible (w 12) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h276 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 16 = .A) → (¬ (Compatible (w 12) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h277 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 16 = .G) → (¬ (Compatible (w 12) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h278 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 16 = .C) → (¬ (Compatible (w 12) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h279 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 17 = .U) → (¬ (Compatible (w 12) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h280 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 17 = .A) → (¬ (Compatible (w 12) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h281 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 17 = .G) → (¬ (Compatible (w 12) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h282 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 17 = .C) → (¬ (Compatible (w 12) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h283 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 20 = .U) → (¬ (Compatible (w 12) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h284 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 20 = .A) → (¬ (Compatible (w 12) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h285 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 20 = .G) → (¬ (Compatible (w 12) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h286 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 20 = .C) → (¬ (Compatible (w 12) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h287 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 14 = .U) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h288 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (w 14 = .A) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h289 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (w 14 = .G) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h290 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (w 14 = .C) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h291 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 17 = .U) → (¬ (Compatible (w 13) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h292 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (w 17 = .A) → (¬ (Compatible (w 13) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h293 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (w 17 = .G) → (¬ (Compatible (w 13) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h294 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (w 17 = .C) → (¬ (Compatible (w 13) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h295 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 18 = .U) → (¬ (Compatible (w 13) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h296 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (w 18 = .A) → (¬ (Compatible (w 13) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h297 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (w 18 = .G) → (¬ (Compatible (w 13) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h298 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (w 18 = .C) → (¬ (Compatible (w 13) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h299 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 20 = .U) → (¬ (Compatible (w 13) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h300 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (w 20 = .A) → (¬ (Compatible (w 13) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h301 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (w 20 = .G) → (¬ (Compatible (w 13) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h302 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (w 20 = .C) → (¬ (Compatible (w 13) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h303 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 21 = .U) → (¬ (Compatible (w 13) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h304 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (w 21 = .A) → (¬ (Compatible (w 13) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h305 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (w 21 = .G) → (¬ (Compatible (w 13) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h306 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (w 21 = .C) → (¬ (Compatible (w 13) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h307 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (w 15 = .U) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h308 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 15 = .A) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h309 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (w 15 = .G) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h310 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 15 = .C) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h311 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (w 16 = .U) → (¬ (Compatible (w 14) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h312 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 16 = .A) → (¬ (Compatible (w 14) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h313 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (w 16 = .G) → (¬ (Compatible (w 14) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h314 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 16 = .C) → (¬ (Compatible (w 14) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h320 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 18 = .A) → (¬ (Compatible (w 14) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h321 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (w 18 = .G) → (¬ (Compatible (w 14) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h322 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 18 = .C) → (¬ (Compatible (w 14) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h323 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (w 19 = .U) → (¬ (Compatible (w 14) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h324 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 19 = .A) → (¬ (Compatible (w 14) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h325 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (w 19 = .G) → (¬ (Compatible (w 14) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h326 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 19 = .C) → (¬ (Compatible (w 14) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h327 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (w 20 = .U) → (¬ (Compatible (w 14) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h328 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 20 = .A) → (¬ (Compatible (w 14) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h329 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (w 20 = .G) → (¬ (Compatible (w 14) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h330 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 20 = .C) → (¬ (Compatible (w 14) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h331 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (w 21 = .U) → (¬ (Compatible (w 14) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h332 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 21 = .A) → (¬ (Compatible (w 14) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h333 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (w 21 = .G) → (¬ (Compatible (w 14) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h334 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 21 = .C) → (¬ (Compatible (w 14) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h335 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .A) → (w 16 = .U) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h336 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .U) → (w 16 = .A) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h337 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .C) → (w 16 = .G) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h338 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 16 = .C) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h339 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .A) → (w 17 = .U) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h340 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .U) → (w 17 = .A) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h341 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .C) → (w 17 = .G) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h342 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 17 = .C) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h343 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .A) → (w 19 = .U) → (¬ (Compatible (w 15) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h344 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .U) → (w 19 = .A) → (¬ (Compatible (w 15) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h345 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .C) → (w 19 = .G) → (¬ (Compatible (w 15) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h346 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 19 = .C) → (¬ (Compatible (w 15) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h347 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .A) → (w 20 = .U) → (¬ (Compatible (w 15) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h348 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .U) → (w 20 = .A) → (¬ (Compatible (w 15) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h349 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .C) → (w 20 = .G) → (¬ (Compatible (w 15) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h350 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 20 = .C) → (¬ (Compatible (w 15) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h351 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 17 = .U) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h352 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (w 17 = .A) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h353 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (w 17 = .G) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h354 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (w 17 = .C) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h355 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 20 = .U) → (¬ (Compatible (w 16) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h356 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (w 20 = .A) → (¬ (Compatible (w 16) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h357 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (w 20 = .G) → (¬ (Compatible (w 16) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h358 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (w 20 = .C) → (¬ (Compatible (w 16) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h359 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 21 = .U) → (¬ (Compatible (w 16) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h360 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (w 21 = .A) → (¬ (Compatible (w 16) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h361 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (w 21 = .G) → (¬ (Compatible (w 16) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h362 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (w 21 = .C) → (¬ (Compatible (w 16) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h363 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .A) → (w 18 = .U) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h364 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (w 18 = .A) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h365 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (w 18 = .G) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h366 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (w 18 = .C) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h367 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .A) → (w 19 = .U) → (¬ (Compatible (w 17) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h368 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (w 19 = .A) → (¬ (Compatible (w 17) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h369 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (w 19 = .G) → (¬ (Compatible (w 17) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h370 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (w 19 = .C) → (¬ (Compatible (w 17) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h371 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .A) → (w 20 = .U) → (¬ (Compatible (w 17) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h372 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (w 20 = .A) → (¬ (Compatible (w 17) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h373 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (w 20 = .G) → (¬ (Compatible (w 17) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h374 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (w 20 = .C) → (¬ (Compatible (w 17) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h375 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .A) → (w 21 = .U) → (¬ (Compatible (w 17) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h376 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (w 21 = .A) → (¬ (Compatible (w 17) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h377 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (w 21 = .G) → (¬ (Compatible (w 17) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h378 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (w 21 = .C) → (¬ (Compatible (w 17) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h379 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .A) → (w 19 = .U) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h380 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .U) → (w 19 = .A) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h381 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .C) → (w 19 = .G) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h382 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .G) → (w 19 = .C) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h383 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .A) → (w 20 = .U) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h384 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .U) → (w 20 = .A) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h385 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .C) → (w 20 = .G) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h386 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .G) → (w 20 = .C) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h387 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .A) → (w 20 = .U) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h388 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .U) → (w 20 = .A) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h389 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .C) → (w 20 = .G) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h390 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .G) → (w 20 = .C) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h391 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .A) → (w 21 = .U) → (¬ (Compatible (w 19) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h392 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .U) → (w 21 = .A) → (¬ (Compatible (w 19) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h393 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .C) → (w 21 = .G) → (¬ (Compatible (w 19) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h394 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .G) → (w 21 = .C) → (¬ (Compatible (w 19) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h395 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .A) → (w 21 = .U) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h396 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .U) → (w 21 = .A) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h397 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .C) → (w 21 = .G) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h398 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .G) → (w 21 = .C) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h399 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 11 = .C) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h400 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 11 = .G) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h401 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 11 = .C) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h402 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 11 = .G) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h403 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 11 = .A) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h404 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 11 = .U) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h405 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 11 = .A) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h406 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 11 = .U) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h407 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 1)) → (Compatible (w 8) (w 10)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 1, edge! 8 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h408 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 7)) → (Compatible (w 1) (w 3)) → (Compatible (w 4) (w 6)) → (Compatible (w 8) (w 21)) → (Compatible (w 9) (w 20)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 0 7, edge! 1 3, edge! 4 6, edge! 8 21, edge! 9 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h409 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 9)) → False := by
  intro z0
  apply RivalList.ban d [edge! 0 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h410 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 2) (w 10)) → (Compatible (w 3) (w 9)) → (Compatible (w 13) (w 21)) → (Compatible (w 14) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 2 10, edge! 3 9, edge! 13 21, edge! 14 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h411 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 2) (w 10)) → (Compatible (w 3) (w 9)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 2 10, edge! 3 9, edge! 14 21, edge! 15 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h412 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 2) (w 10)) → (Compatible (w 3) (w 9)) → (Compatible (w 16) (w 21)) → (Compatible (w 17) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 2 10, edge! 3 9, edge! 16 21, edge! 17 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h413 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 2) (w 10)) → (Compatible (w 3) (w 9)) → (Compatible (w 17) (w 21)) → (Compatible (w 18) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 2 10, edge! 3 9, edge! 17 21, edge! 18 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h414 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (Compatible (w 13) (w 21)) → (Compatible (w 14) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 3 10, edge! 4 9, edge! 13 21, edge! 14 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h415 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 3 10, edge! 4 9, edge! 14 21, edge! 15 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h416 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (Compatible (w 16) (w 21)) → (Compatible (w 17) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 3 10, edge! 4 9, edge! 16 21, edge! 17 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h417 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (Compatible (w 17) (w 21)) → (Compatible (w 18) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 3 10, edge! 4 9, edge! 17 21, edge! 18 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h418 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 5) (w 10)) → (Compatible (w 6) (w 9)) → (Compatible (w 13) (w 21)) → (Compatible (w 14) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 5 10, edge! 6 9, edge! 13 21, edge! 14 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h419 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 5) (w 10)) → (Compatible (w 6) (w 9)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 5 10, edge! 6 9, edge! 14 21, edge! 15 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h420 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 5) (w 10)) → (Compatible (w 6) (w 9)) → (Compatible (w 16) (w 21)) → (Compatible (w 17) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 5 10, edge! 6 9, edge! 16 21, edge! 17 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h421 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 5) (w 10)) → (Compatible (w 6) (w 9)) → (Compatible (w 17) (w 21)) → (Compatible (w 18) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 5 10, edge! 6 9, edge! 17 21, edge! 18 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h422 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (Compatible (w 13) (w 21)) → (Compatible (w 14) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 6 10, edge! 7 9, edge! 13 21, edge! 14 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h423 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 6 10, edge! 7 9, edge! 14 21, edge! 15 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h424 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (Compatible (w 16) (w 21)) → (Compatible (w 17) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 6 10, edge! 7 9, edge! 16 21, edge! 17 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h425 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 1) (w 11)) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (Compatible (w 17) (w 21)) → (Compatible (w 18) (w 20)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 12, edge! 1 11, edge! 6 10, edge! 7 9, edge! 17 21, edge! 18 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h431 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 21)) → (Compatible (w 10) (w 11)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 21, edge! 10 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h435 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 2)) → (Compatible (w 4) (w 8)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 2, edge! 4 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h436 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 2)) → (Compatible (w 4) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 2, edge! 4 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h438 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 3)) → (Compatible (w 4) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 3, edge! 4 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h441 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 5)) → (Compatible (w 7) (w 8)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 5, edge! 7 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h444 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 6)) → (Compatible (w 7) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 6, edge! 7 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h445 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 9)) → False := by
  intro z0
  apply RivalList.ban d [edge! 1 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h446 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 2) (w 3)) → False := by
  intro z0
  apply RivalList.ban d [edge! 2 3] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h447 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 2) (w 6)) → (Compatible (w 3) (w 5)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 6, edge! 3 5] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h451 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 2) (w 7)) → (Compatible (w 4) (w 5)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 7, edge! 4 5] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h453 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 2) (w 9)) → (Compatible (w 3) (w 8)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 9, edge! 3 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h455 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 3) (w 4)) → False := by
  intro z0
  apply RivalList.ban d [edge! 3 4] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h458 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 3) (w 7)) → (Compatible (w 4) (w 6)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 7, edge! 4 6] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h460 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 5) (w 6)) → False := by
  intro z0
  apply RivalList.ban d [edge! 5 6] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h461 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 5) (w 9)) → (Compatible (w 6) (w 8)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 5 9, edge! 6 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h463 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 6) (w 7)) → False := by
  intro z0
  apply RivalList.ban d [edge! 6 7] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h465 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 8) (w 9)) → False := by
  intro z0
  apply RivalList.ban d [edge! 8 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h466 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 9) (w 10)) → False := by
  intro z0
  apply RivalList.ban d [edge! 9 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h468 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 9) (w 20)) → (Compatible (w 10) (w 19)) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 14)) → (Compatible (w 15) (w 17)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 9 20, edge! 10 19, edge! 11 18, edge! 12 14, edge! 15 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h471 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 11) (w 12)) → (Compatible (w 19) (w 21)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 11 12, edge! 19 21] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h472 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 11) (w 20)) → False := by
  intro z0
  apply RivalList.ban d [edge! 11 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h474 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 13)) → (Compatible (w 14) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 13, edge! 14 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h475 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 13)) → (Compatible (w 15) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 13, edge! 15 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h476 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 13)) → (Compatible (w 15) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 13, edge! 15 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h478 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 14)) → (Compatible (w 15) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 14, edge! 15 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h481 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 16)) → (Compatible (w 18) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 16, edge! 18 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h482 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 16)) → (Compatible (w 18) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 16, edge! 18 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h484 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 17)) → (Compatible (w 18) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 17, edge! 18 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h485 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 20)) → False := by
  intro z0
  apply RivalList.ban d [edge! 12 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h486 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 13) (w 14)) → False := by
  intro z0
  apply RivalList.ban d [edge! 13 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h487 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 13) (w 17)) → (Compatible (w 14) (w 16)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 13 17, edge! 14 16] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h491 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 13) (w 18)) → (Compatible (w 15) (w 16)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 13 18, edge! 15 16] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h493 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 13) (w 20)) → (Compatible (w 14) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 13 20, edge! 14 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h495 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 14) (w 15)) → False := by
  intro z0
  apply RivalList.ban d [edge! 14 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h498 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 14) (w 18)) → (Compatible (w 15) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 14 18, edge! 15 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h500 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 16) (w 17)) → False := by
  intro z0
  apply RivalList.ban d [edge! 16 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h501 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 16) (w 20)) → (Compatible (w 17) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 16 20, edge! 17 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h503 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 17) (w 18)) → False := by
  intro z0
  apply RivalList.ban d [edge! 17 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h505 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 19) (w 20)) → False := by
  intro z0
  apply RivalList.ban d [edge! 19 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h506 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 20) (w 21)) → False := by
  intro z0
  apply RivalList.ban d [edge! 20 21] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h508 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .A) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → False := by
  intro x0 x1 x2
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h64 d bad z x0 u91
  have u42 : (¬ (w 10 = .U)) := fun z => h227 d bad x0 z u132
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 x2 x1)
  exact h23 d bad u1 u42

private theorem h519 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (¬ (w 20 = .C)) → (¬ (w 20 = .G)) → False := by
  intro x0 x1 x2
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h44 d bad x0 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h284 d bad x0 z u146
  have u82 : (¬ (w 20 = .U)) := fun z => h387 d bad u77 z u172
  exact h21 d bad u81 u82 x1 x2

private theorem h523 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (¬ (w 0 = .C)) → (¬ (Compatible (w 0) (w 21))) → False := by
  intro x0 x1 x2
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x0 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h400 d bad z x0
  have u2 : (¬ (w 0 = .U)) := fun z => h402 d bad z x0
  have u4 : (¬ (w 0 = .G)) := fun z => h82 d bad z u87 x2
  exact h1 d bad u1 u2 x1 u4

private theorem h529 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (¬ (w 9 = .G)) → (¬ (w 9 = .C)) → False := by
  intro x0 x1 x2
  have u100 : (¬ (Compatible (w 1) (w 9))) := fun z => h445 d bad z
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h99 d bad x0 z u100
  have u37 : (¬ (w 9 = .A)) := fun z => h216 d bad u34 z u129
  exact h10 d bad u37 u38 x2 x1

private theorem h532 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 5 = .U) → False := by
  intro x0 x1
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad x1 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u105 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h120 d bad x0 u29 z)
  have u116 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h163 d bad u17 x1 z)
  exact h451 d bad u105 u116

private theorem h534 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (¬ (w 3 = .U)) → (¬ (w 3 = .A)) → False := by
  intro x0 x1 x2
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h113 d bad x0 z u103
  have u15 : (¬ (w 3 = .C)) := fun z => h137 d bad z u20 u109
  exact h4 d bad x2 x1 u15 u16

private theorem h535 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 4) (w 9)) → (¬ (w 2 = .U)) → (w 10 = .A) → (w 1 = .U) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u96 : (¬ (Compatible (w 1) (w 2))) := fun z => h436 d bad z x0
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z x0
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h415 d bad x5 x4 z x0 x6 x7
  have u9 : (¬ (w 2 = .A)) := fun z => h84 d bad x3 z u96
  have u13 : (¬ (w 3 = .A)) := fun z => h88 d bad x3 z u97
  have u14 : (¬ (w 3 = .U)) := fun z => h160 d bad z x2 u115
  have u11 : (¬ (w 2 = .C)) := fun z => h534 d bad z u14 u13
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 x1 u11 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad u12 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h114 d bad u12 z u103
  have u16 : (¬ (w 3 = .G)) := fun z => h138 d bad z u19 u109
  exact h4 d bad u13 u14 u15 u16

private theorem h536 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 5 = .U) → (w 6 = .C) → (w 9 = .C) → (w 8 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h114 d bad x0 z u103
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h126 d bad x0 x3 z)
  have u104 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h118 d bad x0 x2 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h138 d bad z u19 u109
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u110 : (¬ (Compatible (w 3) (w 5))) := fun z => h447 d bad u104 z
  have u14 : (¬ (w 3 = .U)) := fun z => h152 d bad z x4 u113
  have u13 : (¬ (w 3 = .A)) := fun z => h139 d bad z x1 u110
  exact h4 d bad u13 u14 u15 u16

private theorem h538 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 5 = .A) → False := by
  intro x0 x1
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad x1 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u105 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h119 d bad x0 u30 z)
  have u116 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h164 d bad u18 x1 z)
  exact h451 d bad u105 u116

private theorem h539 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 1 = .A) → False := by
  intro x0 x1
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h27 d bad x1 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u96 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h83 d bad x1 x0 z)
  have u118 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h171 d bad u17 u34 z)
  exact h435 d bad u96 u118

private theorem h540 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 7 = .U) → (w 6 = .C) → (w 9 = .C) → (w 1 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h113 d bad x0 z u103
  have u15 : (¬ (w 3 = .C)) := fun z => h137 d bad z u20 u109
  have u117 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h170 d bad u20 x2 z)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h178 d bad u20 x3 z)
  have u112 : (¬ (Compatible (w 3) (w 7))) := fun z => h458 d bad z u117
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u13 : (¬ (w 3 = .A)) := fun z => h147 d bad z x1 u112
  have u14 : (¬ (w 3 = .U)) := fun z => h87 d bad x4 z u97
  exact h4 d bad u13 u14 u15 u16

private theorem h542 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 1 = .C) → False := by
  intro x0 x1
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad x1 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u96 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h85 d bad x1 x0 z)
  have u118 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h173 d bad u19 u36 z)
  exact h435 d bad u96 u118

private theorem h545 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .C) → (w 2 = .C) → False := by
  intro x0 x1
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h33 d bad x1 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u116 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h166 d bad u20 x0 z)
  have u105 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h121 d bad x1 u32 z)
  exact h451 d bad u105 u116

private theorem h548 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 9 = .A) → (w 10 = .G) → (w 1 = .C) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h111 d bad x0 z u103
  have u13 : (¬ (w 3 = .A)) := fun z => h135 d bad z u18 u109
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h176 d bad u18 x1 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h415 d bad x5 x4 z u119 x6 x7
  have u16 : (¬ (w 3 = .G)) := fun z => h89 d bad x3 z u97
  have u15 : (¬ (w 3 = .C)) := fun z => h161 d bad z x2 u115
  exact h4 d bad u13 u14 u15 u16

private theorem h549 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .A) → (w 10 = .G) → (w 5 = .C) → (¬ (w 6 = .G)) → (w 1 = .C) → (¬ (Compatible (w 6) (w 9))) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad x2 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h193 d bad z u32 u123
  have u11 : (¬ (w 2 = .C)) := fun z => h545 d bad x2 z
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z x4
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad x4 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h200 d bad z x0 x5
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 x3)
  have u9 : (¬ (w 2 = .A)) := fun z => h548 d bad z x0 x1 x4 x6 x7 x8 x9
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad u10 z u103
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h124 d bad u10 x0 z)
  have u104 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h116 d bad u10 u25 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h136 d bad z u17 u109
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u110 : (¬ (Compatible (w 3) (w 5))) := fun z => h447 d bad u104 z
  have u15 : (¬ (w 3 = .C)) := fun z => h153 d bad z u36 u113
  have u16 : (¬ (w 3 = .G)) := fun z => h142 d bad z x2 u110
  exact h4 d bad u13 u14 u15 u16

private theorem h550 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 9 = .U) → (w 10 = .G) → (w 1 = .C) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad x0 z u103
  have u14 : (¬ (w 3 = .U)) := fun z => h136 d bad z u17 u109
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h175 d bad u17 x1 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h415 d bad x5 x4 z u119 x6 x7
  have u16 : (¬ (w 3 = .G)) := fun z => h89 d bad x3 z u97
  have u15 : (¬ (w 3 = .C)) := fun z => h161 d bad z x2 u115
  exact h4 d bad u13 u14 u15 u16

private theorem h551 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .G) → (w 5 = .C) → (¬ (w 6 = .G)) → (w 1 = .C) → (¬ (w 9 = .G)) → (¬ (Compatible (w 6) (w 9))) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad x1 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h193 d bad z u32 u123
  have u11 : (¬ (w 2 = .C)) := fun z => h545 d bad x1 z
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z x3
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h218 d bad u36 z u129
  have u37 : (¬ (w 9 = .A)) := fun z => h549 d bad z x0 x1 x2 x3 x5 x6 x7 x8 x9
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 x4)
  have u25 : (¬ (w 6 = .A)) := fun z => h199 d bad z u38 x5
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 x2)
  have u10 : (¬ (w 2 = .U)) := fun z => h550 d bad z u38 x0 x3 x6 x7 x8 x9
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h111 d bad u9 z u103
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h123 d bad u9 u38 z)
  have u104 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h115 d bad u9 u26 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h135 d bad z u18 u109
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u110 : (¬ (Compatible (w 3) (w 5))) := fun z => h447 d bad u104 z
  have u15 : (¬ (w 3 = .C)) := fun z => h153 d bad z u36 u113
  have u16 : (¬ (w 3 = .G)) := fun z => h142 d bad z x1 u110
  exact h4 d bad u13 u14 u15 u16

private theorem h554 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 1 = .G) → False := by
  intro x0 x1
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad x1 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u96 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h86 d bad x1 x0 z)
  have u118 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h174 d bad u20 u35 z)
  exact h435 d bad u96 u118

private theorem h556 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 5 = .G) → False := by
  intro x0 x1
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad x1 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u105 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h122 d bad x0 u31 z)
  have u116 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h165 d bad u19 x1 z)
  exact h451 d bad u105 u116

private theorem h558 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 10 = .C) → (w 9 = .U) → (w 1 = .G) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad x0 z u103
  have u14 : (¬ (w 3 = .U)) := fun z => h136 d bad z u17 u109
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h175 d bad u17 x2 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h415 d bad x5 x4 z u119 x6 x7
  have u15 : (¬ (w 3 = .C)) := fun z => h90 d bad x3 z u97
  have u16 : (¬ (w 3 = .G)) := fun z => h162 d bad z x1 u115
  exact h4 d bad u13 u14 u15 u16

private theorem h560 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 10 = .C) → (w 9 = .A) → (w 1 = .G) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h111 d bad x0 z u103
  have u13 : (¬ (w 3 = .A)) := fun z => h135 d bad z u18 u109
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h176 d bad u18 x2 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h415 d bad x5 x4 z u119 x6 x7
  have u15 : (¬ (w 3 = .C)) := fun z => h90 d bad x3 z u97
  have u16 : (¬ (w 3 = .G)) := fun z => h162 d bad z x1 u115
  exact h4 d bad u13 u14 u15 u16

private theorem h563 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (¬ (w 2 = .G)) → (w 8 = .A) → (¬ (w 2 = .U)) → (w 9 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h111 d bad z x0 u103
  have u113 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h152 d bad x0 x2 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x3 z x1)
  have u106 : (¬ (Compatible (w 2) (w 9))) := fun z => h453 d bad z u113
  exact h125 d bad u11 x4 u106

private theorem h564 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 1 = .U) → False := by
  intro x0 x1
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad x1 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u96 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h84 d bad x1 x0 z)
  have u118 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h172 d bad u18 u33 z)
  exact h435 d bad u96 u118

private theorem h566 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 5 = .A) → (w 6 = .G) → (w 8 = .U) → (w 9 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u104 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h117 d bad x0 x2 z)
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h125 d bad x0 x4 z)
  have u110 : (¬ (Compatible (w 3) (w 5))) := fun z => h447 d bad u104 z
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u14 : (¬ (w 3 = .U)) := fun z => h140 d bad z x1 u110
  have u13 : (¬ (w 3 = .A)) := fun z => h151 d bad z x3 u113
  exact h534 d bad x0 u14 u13

private theorem h570 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 3 = .A) → (¬ (w 9 = .G)) → (w 2 = .G) → False := by
  intro x0 x1 x2 x3
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h529 d bad x0 x2 z)
  have u113 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h151 d bad x1 u34 z)
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h126 d bad x3 u39 z)
  exact h453 d bad u106 u113

private theorem h572 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (¬ (w 6 = .G)) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h180 d bad x0 z u120
  have u26 : (¬ (w 6 = .U)) := fun z => h192 d bad z u29 u123
  exact h7 d bad u25 u26 x2 x1

private theorem h574 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (¬ (w 5 = .A)) → (w 8 = .A) → (w 9 = .C) → (w 2 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h556 d bad x4 z
  have u32 : (¬ (w 7 = .G)) := fun z => h193 d bad x0 z u123
  have u22 : (¬ (w 5 = .U)) := fun z => h536 d bad x4 z x0 x3 x2
  have u23 : (¬ (w 5 = .C)) := fun z => h37 d bad z u32
  exact h6 d bad x1 u22 u23 u24

private theorem h576 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (¬ (w 6 = .C)) → (w 3 = .U) → (w 4 = .C) → False := by
  intro x0 x1 x2 x3
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h572 d bad x0 z x1)
  have u112 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h148 d bad x2 u29 z)
  have u117 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h169 d bad x3 u28 z)
  exact h458 d bad u112 u117

private theorem h586 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (¬ (w 5 = .G)) → (¬ (w 5 = .C)) → False := by
  intro x0 x1 x2 x3
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h572 d bad z x1 x0
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 x3 x2)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad u21 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h179 d bad u21 z u120
  have u25 : (¬ (w 6 = .A)) := fun z => h191 d bad z u30 u123
  exact h7 d bad u25 u26 x0 x1

private theorem h588 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 10 = .U) → (w 9 = .G) → (¬ (w 5 = .U)) → (¬ (w 5 = .C)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h182 d bad z x0 u120
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h201 d bad x0 x2 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z x3 x4 u24)
  have u122 : (¬ (Compatible (w 5) (w 10))) := fun z => h419 d bad x6 x5 z u125 x7 x8
  exact h187 d bad u21 x1 u122

private theorem h590 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 0 = .G)) → (¬ (w 9 = .G)) → (¬ (w 0 = .C)) → (¬ (w 9 = .C)) → False := by
  intro x0 x1 x2 x3
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u37 : (¬ (w 9 = .A)) := fun z => h508 d bad z x0 x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z x3 x1)
  have u1 : (¬ (w 0 = .A)) := fun z => h63 d bad z u38 u91
  have u41 : (¬ (w 10 = .A)) := fun z => h228 d bad u38 z u132
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z x2 x0)
  exact h24 d bad u2 u41

private theorem h592 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (w 3 = .A) → (w 2 = .C) → (¬ (w 5 = .A)) → (¬ (w 5 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u31 : (¬ (w 7 = .C)) := fun z => h194 d bad x0 z u123
  have u104 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h117 d bad x2 x0 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h38 d bad z u31
  have u110 : (¬ (Compatible (w 3) (w 5))) := fun z => h447 d bad u104 z
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad x3 z x4 u24)
  exact h139 d bad x1 u22 u110

private theorem h595 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (¬ (w 5 = .U)) → (w 1 = .A) → (w 9 = .C) → (¬ (w 5 = .C)) → (¬ (w 2 = .U)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h182 d bad z x0 u120
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z x1 x4 u24)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad u21 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h538 d bad z u21
  have u11 : (¬ (w 2 = .C)) := fun z => h540 d bad z u30 x0 x3 x2
  exact h3 d bad u9 x5 u11 x6

private theorem h597 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .C) → (¬ (w 1 = .U)) → (¬ (w 1 = .A)) → False := by
  intro x0 x1 x2
  have u100 : (¬ (Compatible (w 1) (w 9))) := fun z => h445 d bad z
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h102 d bad z x0 u100
  have u36 : (¬ (w 8 = .G)) := fun z => h218 d bad z x0 u129
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad x2 x1 z u8)
  exact h29 d bad u7 u36

private theorem h607 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (w 10 = .A) → (¬ (w 5 = .A)) → (¬ (w 5 = .C)) → (w 9 = .C) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u31 : (¬ (w 7 = .C)) := fun z => h194 d bad x0 z u123
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h202 d bad x0 x4 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h38 d bad z u31
  have u122 : (¬ (Compatible (w 5) (w 10))) := fun z => h419 d bad x6 x5 z u125 x7 x8
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad x2 z x3 u24)
  exact h188 d bad u22 x1 u122

private theorem h608 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (¬ (w 6 = .A)) → (w 8 = .A) → (¬ (w 5 = .C)) → (w 9 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h586 d bad x0 x1 z x4)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad x2 z x0 x1)
  have u121 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h186 d bad u24 x5 z)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h196 d bad u26 x3 z)
  exact h461 d bad u121 u124

private theorem h612 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (¬ (w 2 = .G)) → (w 1 = .A) → (w 9 = .C) → False := by
  intro x0 x1 x2 x3
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h539 d bad z x2
  have u9 : (¬ (w 2 = .A)) := fun z => h111 d bad z x0 u103
  have u97 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h87 d bad x2 x0 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z x1)
  have u119 : (¬ (Compatible (w 4) (w 9))) := fun z => h438 d bad u97 z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h33 d bad u11 z)
  exact h178 d bad u20 x3 u119

private theorem h613 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 10 = .U) → (¬ (w 3 = .U)) → (Compatible (w 1) (w 11)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → (Compatible (w 0) (w 12)) → (w 9 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h534 d bad x0 x2 z)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h178 d bad u20 x7 z)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h159 d bad u13 x1 z)
  exact h415 d bad x6 x3 u115 u119 x4 x5

private theorem h617 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 1 = .U) → False := by
  intro x0 x1
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad x1 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad x0 z)
  have u89 : (Compatible (w 0) (w 1)) := Classical.byContradiction (fun z => h55 d bad x0 x1 z)
  have u130 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h219 d bad u33 u42 z)
  exact h407 d bad u89 u130

private theorem h618 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .U) → (w 0 = .U) → False := by
  intro x0 x1
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x1 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad x0 z)
  have u136 : (Compatible (w 10) (w 11)) := Classical.byContradiction (fun z => h243 d bad u41 x0 z)
  have u95 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h80 d bad x1 u85 z)
  exact h431 d bad u95 u136

private theorem h619 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 16 = .A) → False := by
  intro x0 x1
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad x1 z)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u149 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h295 d bad x0 u74 z)
  have u159 : (Compatible (w 15) (w 16)) := Classical.byContradiction (fun z => h336 d bad u62 x1 z)
  exact h491 d bad u149 u159

private theorem h621 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (¬ (w 14 = .U)) → (¬ (w 14 = .A)) → False := by
  intro x0 x1 x2
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h49 d bad x0 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h289 d bad x0 z u147
  have u59 : (¬ (w 14 = .C)) := fun z => h309 d bad z u64 u152
  exact h15 d bad x2 x1 u59 u60

private theorem h622 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (¬ (w 14 = .U)) → (¬ (w 14 = .A)) → False := by
  intro x0 x1 x2
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h290 d bad x0 z u147
  have u60 : (¬ (w 14 = .G)) := fun z => h310 d bad z u63 u152
  exact h15 d bad x2 x1 u59 u60

private theorem h623 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (¬ (w 17 = .A)) → (¬ (w 17 = .U)) → False := by
  intro x0 x1 x2
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h353 d bad x0 z u163
  have u71 : (¬ (w 17 = .C)) := fun z => h365 d bad z u76 u166
  exact h18 d bad x1 x2 u71 u72

private theorem h624 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 18) (w 20)) → (¬ (w 16 = .A)) → (w 12 = .A) → (Compatible (w 0) (w 12)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (Compatible (w 1) (w 11)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u144 : (¬ (Compatible (w 12) (w 16))) := fun z => h482 d bad z x0
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z x0
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h417 d bad x3 x6 x4 x5 z x0
  have u66 : (¬ (w 16 = .U)) := fun z => h275 d bad x2 z u144
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad x2 z u145
  have u69 : (¬ (w 17 = .A)) := fun z => h375 d bad z x7 u169
  have u67 : (¬ (w 16 = .C)) := fun z => h623 d bad z u69 u70
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad x1 u66 u67 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad u68 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad u68 z u163
  have u72 : (¬ (w 17 = .G)) := fun z => h366 d bad z u75 u166
  exact h18 d bad u69 u70 u71 u72

private theorem h625 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .A) → (¬ (w 16 = .C)) → (¬ (w 16 = .A)) → (w 19 = .U) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u66 : (¬ (w 16 = .U)) := fun z => h352 d bad z x0 u163
  have u167 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h367 d bad x0 x3 z)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad x2 u66 x1 z)
  have u164 : (¬ (Compatible (w 16) (w 20))) := fun z => h501 d bad z u167
  exact h358 d bad u68 x4 u164

private theorem h626 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (¬ (w 16 = .C)) → (w 14 = .C) → (w 13 = .A) → False := by
  intro x0 x1 x2 x3
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u65 : (¬ (w 16 = .A)) := fun z => h619 d bad x3 z
  have u148 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h291 d bad x3 x0 z)
  have u73 : (¬ (w 18 = .A)) := fun z => h364 d bad x0 z u166
  have u153 : (¬ (Compatible (w 14) (w 16))) := fun z => h487 d bad u148 z
  have u66 : (¬ (w 16 = .U)) := fun z => h52 d bad z u73
  have u68 : (¬ (w 16 = .G)) := fun z => h313 d bad x2 z u153
  exact h17 d bad u65 u66 x1 u68

private theorem h627 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (w 12 = .A) → False := by
  intro x0 x1
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad x1 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h275 d bad x1 x0 z)
  have u170 : (Compatible (w 18) (w 19)) := Classical.byContradiction (fun z => h379 d bad u73 u78 z)
  exact h481 d bad u144 u170

private theorem h628 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (¬ (w 14 = .A)) → (¬ (Compatible (w 12) (w 14))) → (¬ (Compatible (w 12) (w 13))) → (Compatible (w 0) (w 12)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (Compatible (w 1) (w 11)) → (w 20 = .C) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad x0 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h267 d bad x0 z x3
  have u58 : (¬ (w 14 = .U)) := fun z => h271 d bad x0 z x2
  have u55 : (¬ (w 13 = .C)) := fun z => h621 d bad z u58 x1
  have u56 : (¬ (w 13 = .G)) := fun z => h622 d bad z u58 x1
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h303 d bad u53 x9 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h619 d bad u53 z
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h414 d bad x4 x7 x5 x6 u151 z
  have u60 : (¬ (w 14 = .G)) := fun z => h330 d bad z x8 u157
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad x1 u58 z u60)
  have u171 : (¬ (Compatible (w 18) (w 20))) := fun z => h624 d bad z u65 x0 x4 x5 x6 x7 x9
  have u76 : (¬ (w 18 = .G)) := fun z => h386 d bad z x8 u171
  have u67 : (¬ (w 16 = .C)) := fun z => h53 d bad z u76
  have u69 : (¬ (w 17 = .A)) := fun z => h625 d bad z u67 u65 u78 x8
  have u70 : (¬ (w 17 = .U)) := fun z => h626 d bad z u67 u59 u53
  have u66 : (¬ (w 16 = .U)) := fun z => h627 d bad z x0
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad u68 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad u68 z u163
  have u72 : (¬ (w 17 = .G)) := fun z => h366 d bad z u75 u166
  exact h18 d bad u69 u70 u71 u72

private theorem h629 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 11 = .A) → False := by
  intro x0 x1
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad x1 z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h44 d bad x0 z)
  have u139 : (Compatible (w 11) (w 12)) := Classical.byContradiction (fun z => h255 d bad x1 x0 z)
  have u173 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h391 d bad u77 u86 z)
  exact h471 d bad u139 u173

private theorem h630 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (w 12 = .A) → False := by
  intro x0 x1
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad x1 z)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u142 : (Compatible (w 12) (w 13)) := Classical.byContradiction (fun z => h267 d bad x1 x0 z)
  have u161 : (Compatible (w 15) (w 19)) := Classical.byContradiction (fun z => h343 d bad u61 u78 z)
  exact h475 d bad u142 u161

private theorem h631 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 15) (w 20)) → (Compatible (w 0) (w 12)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (¬ (w 2 = .U)) → (Compatible (w 1) (w 11)) → (w 1 = .U) → (w 12 = .A) → (w 20 = .C) → (w 21 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u142 : (¬ (Compatible (w 12) (w 13))) := fun z => h476 d bad z x0
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z x0
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h535 d bad x3 x4 x10 x6 x5 x1 z x0
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h628 d bad x7 z u143 u142 x1 x2 x3 x5 x8 x9)
  exact h331 d bad u57 x9 u158

private theorem h632 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (w 13 = .G) → False := by
  intro x0 x1
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h50 d bad x1 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u159 : (Compatible (w 15) (w 16)) := Classical.byContradiction (fun z => h337 d bad u63 x0 z)
  have u149 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h298 d bad x1 u75 z)
  exact h491 d bad u149 u159

private theorem h633 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 16 = .A)) → (¬ (w 16 = .G)) → (Compatible (w 0) (w 12)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (Compatible (w 1) (w 11)) → (w 12 = .A) → (w 20 = .C) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u66 : (¬ (w 16 = .U)) := fun z => h627 d bad z x6
  have u171 : (¬ (Compatible (w 18) (w 20))) := fun z => h624 d bad z x0 x6 x2 x3 x4 x5 x8
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad x0 u66 z x1)
  have u76 : (¬ (w 18 = .G)) := fun z => h386 d bad z x7 u171
  exact h53 d bad u67 u76

private theorem h634 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (Compatible (w 0) (w 12)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (Compatible (w 1) (w 11)) → (w 12 = .A) → (w 20 = .C) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad x5 z)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h290 d bad x0 z u147
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h302 d bad x0 x6 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h310 d bad z u63 u152
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u57 : (¬ (w 14 = .A)) := fun z => h323 d bad z u78 u156
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z u59 u60)
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z x0
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h633 d bad z u68 x1 x2 x3 x4 x5 x6 x7)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad u65 z)
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h312 d bad u58 u65 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h351 d bad u65 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h359 d bad u65 x7 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h363 d bad z u74 u166
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h416 d bad x1 x4 x2 x3 u165 z
  have u71 : (¬ (w 17 = .C)) := fun z => h294 d bad x0 z u148
  have u72 : (¬ (w 17 = .G)) := fun z => h374 d bad z x6 u168
  exact h18 d bad u69 u70 u71 u72

private theorem h635 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 12)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (¬ (w 2 = .U)) → (Compatible (w 1) (w 11)) → (w 1 = .U) → (w 12 = .A) → (w 20 = .C) → (w 21 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h630 d bad z x6
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad x6 z)
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h631 d bad z x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u64 : (¬ (w 15 = .G)) := fun z => h350 d bad z x7 u162
  have u55 : (¬ (w 13 = .C)) := fun z => h49 d bad z u64
  have u56 : (¬ (w 13 = .G)) := fun z => h634 d bad z x0 x1 x2 x4 x6 x7 x8
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad u53 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad u53 z u147
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h303 d bad u53 x8 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h619 d bad u53 z
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h414 d bad x0 x4 x1 x2 u151 z
  have u171 : (¬ (Compatible (w 18) (w 20))) := fun z => h624 d bad z u65 x6 x0 x1 x2 x4 x8
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h633 d bad u65 z x0 x1 x2 x4 x6 x7 x8)
  have u60 : (¬ (w 14 = .G)) := fun z => h330 d bad z x7 u157
  have u76 : (¬ (w 18 = .G)) := fun z => h386 d bad z x7 u171
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad u68 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad u68 z u163
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u67 : (¬ (w 16 = .C)) := fun z => h53 d bad z u76
  have u72 : (¬ (w 17 = .G)) := fun z => h366 d bad z u75 u166
  have u70 : (¬ (w 17 = .U)) := fun z => h626 d bad z u67 u59 u53
  have u69 : (¬ (w 17 = .A)) := fun z => h625 d bad z u67 u65 u78 x7
  exact h18 d bad u69 u70 u71 u72

private theorem h637 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .A)) → (¬ (w 5 = .C)) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (w 2 = .G) → (Compatible (w 1) (w 11)) → (w 8 = .A) → (Compatible (w 0) (w 12)) → (w 9 = .C) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u24 : (¬ (w 5 = .G)) := fun z => h556 d bad x4 z
  have u27 : (¬ (w 6 = .C)) := fun z => h574 d bad z x0 x6 x8 x4
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad x0 z x1 u24)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h586 d bad u27 z u24 x1)
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h188 d bad u22 x9 z)
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h202 d bad u28 x8 z)
  exact h418 d bad x7 x5 u122 u125 x3 x2

private theorem h638 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .A) → (w 1 = .U) → False := by
  intro x0 x1
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad x1 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u98 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h92 d bad x1 x0 z)
  have u127 : (Compatible (w 7) (w 8)) := Classical.byContradiction (fun z => h208 d bad u30 u33 z)
  exact h441 d bad u98 u127

private theorem h639 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 13) (w 21)) → (Compatible (w 14) (w 20)) → (w 2 = .G) → (Compatible (w 1) (w 11)) → (w 1 = .U) → (Compatible (w 0) (w 12)) → (w 9 = .C) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad x4 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z x4
  have u27 : (¬ (w 6 = .C)) := fun z => h574 d bad z u21 u33 x6 x2
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h637 d bad u21 z x1 x0 x2 x3 u33 x5 x6 x7)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h181 d bad u23 z u120
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 x6 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u126 : (¬ (Compatible (w 6) (w 10))) := fun z => h422 d bad x5 x3 z u128 x0 x1
  have u25 : (¬ (w 6 = .A)) := fun z => h96 d bad x4 z u99
  have u26 : (¬ (w 6 = .U)) := fun z => h204 d bad z x7 u126
  exact h7 d bad u25 u26 u27 u28

private theorem h640 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (¬ (w 13 = .A)) → (¬ (w 13 = .U)) → False := by
  intro x0 x1 x2
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u55 : (¬ (w 13 = .C)) := fun z => h289 d bad z x0 u147
  have u63 : (¬ (w 15 = .C)) := fun z => h310 d bad x0 z u152
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad x1 x2 u55 z)
  exact h50 d bad u56 u63

private theorem h641 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .C) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h353 d bad x0 z u163
  have u71 : (¬ (w 17 = .C)) := fun z => h365 d bad z u76 u166
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h386 d bad u76 x6 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h425 d bad x4 x3 x1 x2 z u171
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad x5 z u145
  have u69 : (¬ (w 17 = .A)) := fun z => h375 d bad z x7 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h642 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (¬ (w 16 = .C)) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (¬ (w 16 = .U)) → (w 19 = .U) → (w 20 = .C) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h302 d bad x0 x8 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z x0
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u57 : (¬ (w 14 = .A)) := fun z => h323 d bad z x7 u156
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h622 d bad x0 z u57)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z x6 x1 u68)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad u65 z)
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h312 d bad u58 u65 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h351 d bad u65 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h359 d bad u65 x9 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h363 d bad z u74 u166
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h424 d bad x5 x4 x2 x3 u165 z
  have u71 : (¬ (w 17 = .C)) := fun z => h294 d bad x0 z u148
  have u72 : (¬ (w 17 = .G)) := fun z => h374 d bad z x8 u168
  exact h18 d bad u69 u70 u71 u72

private theorem h646 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 14 = .U) → (w 13 = .G) → (Compatible (w 6) (w 9)) → (Compatible (w 5) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 20 = .C) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h312 d bad x1 x0 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h351 d bad x0 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h359 d bad x0 x8 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h363 d bad z u74 u166
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h420 d bad x6 x5 x4 x3 u165 z
  have u71 : (¬ (w 17 = .C)) := fun z => h294 d bad x2 z u148
  have u72 : (¬ (w 17 = .G)) := fun z => h374 d bad z x7 u168
  exact h18 d bad u69 u70 u71 u72

private theorem h647 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (Compatible (w 6) (w 9)) → (Compatible (w 5) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .C) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h386 d bad u76 x6 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h421 d bad x4 x3 x2 x1 z u171
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad x5 z u145
  have u69 : (¬ (w 17 = .A)) := fun z => h375 d bad z x7 u169
  exact h623 d bad x0 u69 u70

private theorem h648 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 6 = .G) → (¬ (w 5 = .C)) → (¬ (w 14 = .G)) → (¬ (w 5 = .A)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .C) → (w 9 = .C) → (w 21 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u59 : (¬ (w 14 = .C)) := fun z => h309 d bad z x0 u152
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h350 d bad x0 x8 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h607 d bad x1 x11 x4 x2 x9 x5 x6 z u162
  have u58 : (¬ (w 14 = .U)) := fun z => h271 d bad x7 z u143
  have u57 : (¬ (w 14 = .A)) := fun z => h331 d bad z x10 u158
  exact h15 d bad u57 u58 u59 x3

private theorem h650 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 16 = .C)) → (w 14 = .C) → (w 13 = .A) → (¬ (w 16 = .U)) → (w 19 = .U) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u65 : (¬ (w 16 = .A)) := fun z => h619 d bad x2 z
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 x3 x0 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h625 d bad z x0 u65 x4 x5
  have u70 : (¬ (w 17 = .U)) := fun z => h626 d bad z x0 x1 x2
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad u68 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad u68 z u163
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad u69 u70 u71 z)
  exact h366 d bad u72 u75 u166

private theorem h652 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (w 13 = .A) → (w 12 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h627 d bad z x2
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad x2 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h650 d bad z x0 x1 u66 u78 x3)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad u67 z)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h321 d bad x0 u76 z)
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h386 d bad u76 x3 z)
  have u160 : (¬ (Compatible (w 15) (w 17))) := fun z => h498 d bad u155 z
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u69 : (¬ (w 17 = .A)) := fun z => h340 d bad u62 z u160
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad x2 z u145
  exact h623 d bad u67 u69 u70

private theorem h654 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → False := by
  intro x0 x1 x2
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h181 d bad z x0 u120
  have u31 : (¬ (w 7 = .C)) := fun z => h194 d bad x0 z u123
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x2 x1 u23 z)
  exact h38 d bad u24 u31

private theorem h655 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .C)) → (w 3 = .C) → (w 2 = .U) → (w 1 = .U) → (w 9 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z x3
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad x2 z
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad x3 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 x0 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h182 d bad u24 z u120
  have u110 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h141 d bad x1 u24 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h608 d bad u27 u28 z u33 x0 x4)
  have u104 : (¬ (Compatible (w 2) (w 6))) := fun z => h447 d bad z u110
  exact h116 d bad x2 u25 u104

private theorem h656 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .G) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (¬ (w 6 = .G)) → (Compatible (w 1) (w 11)) → (w 1 = .U) → (Compatible (w 0) (w 12)) → (w 9 = .C) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h193 d bad z x0 u123
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad x0 x7 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u126 : (¬ (Compatible (w 6) (w 10))) := fun z => h422 d bad x6 x4 z u128 x2 x1
  have u25 : (¬ (w 6 = .A)) := fun z => h96 d bad x5 z u99
  have u26 : (¬ (w 6 = .U)) := fun z => h204 d bad z x8 u126
  exact h7 d bad u25 u26 u27 x3

private theorem h657 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 2 = .U) → (Compatible (w 1) (w 11)) → (w 1 = .U) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .C) → (w 9 = .C) → (w 21 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z x3
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad x1 z
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x1 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h136 d bad z u17 u109
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h128 d bad x1 x9 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad x1 z u103
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x0 z u147
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h303 d bad x0 x8 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u59 : (¬ (w 14 = .C)) := fun z => h652 d bad z x0 x5 x6
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad u57 u58 u59 z)
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h330 d bad u60 x6 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h656 d bad z u157 u151 u28 x2 x3 x4 x7 x9
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h410 d bad x4 x2 u107 z u151 u157
  have u23 : (¬ (w 5 = .C)) := fun z => h37 d bad z u32
  have u16 : (¬ (w 3 = .G)) := fun z => h158 d bad z x7 u114
  have u15 : (¬ (w 3 = .C)) := fun z => h655 d bad u23 z x1 x3 x7
  exact h4 d bad u13 u14 u15 u16

private theorem h658 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .U)) → (¬ (w 14 = .A)) → (¬ (w 13 = .A)) → (¬ (w 13 = .U)) → False := by
  intro x0 x1 x2 x3
  have u56 : (¬ (w 13 = .G)) := fun z => h622 d bad z x0 x1
  have u55 : (¬ (w 13 = .C)) := fun z => h621 d bad z x0 x1
  exact h14 d bad x2 x3 u55 u56

private theorem h659 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (Compatible (w 3) (w 9)) → (Compatible (w 2) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .C) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h386 d bad u76 x6 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h413 d bad x4 x3 x2 x1 z u171
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad x5 z u145
  have u69 : (¬ (w 17 = .A)) := fun z => h375 d bad z x7 u169
  exact h623 d bad x0 u69 u70

private theorem h660 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (Compatible (w 3) (w 9)) → (¬ (w 13 = .A)) → (Compatible (w 2) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .C) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u67 : (¬ (w 16 = .C)) := fun z => h659 d bad z x1 x3 x4 x5 x6 x7 x8
  have u54 : (¬ (w 13 = .U)) := fun z => h630 d bad z x6
  have u66 : (¬ (w 16 = .U)) := fun z => h627 d bad z x6
  have u143 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h271 d bad x6 x0 z)
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h478 d bad u143 z
  have u64 : (¬ (w 15 = .G)) := fun z => h350 d bad z x7 u162
  have u55 : (¬ (w 13 = .C)) := fun z => h49 d bad z u64
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad x2 u54 u55 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z u56
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z u66 u67 u68)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad u65 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h351 d bad u65 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h359 d bad u65 x8 z)
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h312 d bad x0 u65 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h363 d bad z u74 u166
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h412 d bad x5 x4 x3 x1 u165 z
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  have u72 : (¬ (w 17 = .G)) := fun z => h374 d bad z x7 u168
  have u71 : (¬ (w 17 = .C)) := fun z => h294 d bad u56 z u148
  exact h18 d bad u69 u70 u71 u72

private theorem h661 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 3) (w 9)) → (¬ (w 13 = .A)) → (Compatible (w 2) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .C) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u54 : (¬ (w 13 = .U)) := fun z => h630 d bad z x5
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad x5 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h660 d bad z x0 x1 x2 x3 x4 x5 x6 x7
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h658 d bad u58 z x1 u54)
  have u156 : (Compatible (w 14) (w 19)) := Classical.byContradiction (fun z => h323 d bad u57 u78 z)
  have u158 : (Compatible (w 14) (w 21)) := Classical.byContradiction (fun z => h331 d bad u57 x7 z)
  have u150 : (¬ (Compatible (w 13) (w 20))) := fun z => h493 d bad z u156
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h411 d bad x4 x3 x2 x0 u158 z
  have u56 : (¬ (w 13 = .G)) := fun z => h302 d bad z x6 u150
  have u64 : (¬ (w 15 = .G)) := fun z => h350 d bad z x6 u162
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad x1 u54 z u56)
  exact h49 d bad u55 u64

private theorem h662 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (Compatible (w 1) (w 11)) → (w 1 = .U) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .C) → (w 9 = .C) → (w 21 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z x2
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad x0 z u103
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad x0 z
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h128 d bad x0 x8 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h136 d bad z u17 u109
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u53 : (¬ (w 13 = .A)) := fun z => h657 d bad z x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h661 d bad z u53 u107 x1 x3 x4 x5 x7
  have u16 : (¬ (w 3 = .G)) := fun z => h158 d bad z x6 u114
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h655 d bad z u15 x0 x2 x6)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad u23 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h193 d bad z u32 u123
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 x6 z)
  have u112 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h149 d bad u15 u32 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u117 : (¬ (Compatible (w 4) (w 6))) := fun z => h458 d bad u112 z
  have u25 : (¬ (w 6 = .A)) := fun z => h96 d bad x2 z u99
  have u26 : (¬ (w 6 = .U)) := fun z => h167 d bad u17 z u117
  exact h7 d bad u25 u26 u27 u28

private theorem h663 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .G) → (¬ (w 6 = .G)) → (¬ (w 13 = .A)) → (Compatible (w 1) (w 11)) → (w 1 = .U) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .C) → (w 9 = .C) → (w 21 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h630 d bad z x6
  have u66 : (¬ (w 16 = .U)) := fun z => h627 d bad z x6
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad x6 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h193 d bad z x0 u123
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad x0 x8 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u25 : (¬ (w 6 = .A)) := fun z => h96 d bad x4 z u99
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 x1)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h204 d bad u26 x10 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h641 d bad z u126 u128 x3 x5 x6 x7 x9
  have u56 : (¬ (w 13 = .G)) := fun z => h642 d bad z u67 u126 u128 x3 x5 u66 u78 x7 x9
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad x2 u54 z u56)
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h49 d bad u55 z)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h350 d bad u64 x7 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h423 d bad x5 x3 u126 u128 z u162
  have u58 : (¬ (w 14 = .U)) := fun z => h271 d bad x6 z u143
  have u57 : (¬ (w 14 = .A)) := fun z => h331 d bad z x9 u158
  exact h658 d bad u58 u57 x2 u54

private theorem h664 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .G) → (¬ (w 3 = .G)) → (Compatible (w 1) (w 11)) → (w 1 = .U) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .C) → (w 9 = .C) → (w 21 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h662 d bad z x2 x3 x4 x5 x6 x7 x8 x9
  have u15 : (¬ (w 3 = .C)) := fun z => h137 d bad z x0 u109
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h178 d bad x0 x7 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h635 d bad x4 z u119 u10 x2 x3 x5 x6 x8 x9
  have u13 : (¬ (w 3 = .A)) := fun z => h88 d bad x3 z u97
  have u14 : (¬ (w 3 = .U)) := fun z => h160 d bad z x9 u115
  exact h4 d bad u13 u14 u15 x1

private theorem h665 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (¬ (w 13 = .A)) → (w 2 = .G) → (Compatible (w 1) (w 11)) → (w 1 = .U) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .C) → (w 9 = .C) → (w 21 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z x4
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad x4 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h574 d bad z u21 u33 x8 x2
  have u24 : (¬ (w 5 = .G)) := fun z => h556 d bad x2 z
  have u32 : (¬ (w 7 = .G)) := fun z => h663 d bad z x0 x1 x3 x4 x5 x6 x7 x8 x9 x10
  have u23 : (¬ (w 5 = .C)) := fun z => h37 d bad z u32
  exact h586 d bad u27 x0 u24 u23

private theorem h666 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .A)) → (w 2 = .G) → (Compatible (w 1) (w 11)) → (w 1 = .U) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .C) → (w 9 = .C) → (w 21 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z x3
  have u54 : (¬ (w 13 = .U)) := fun z => h630 d bad z x5
  have u66 : (¬ (w 16 = .U)) := fun z => h627 d bad z x5
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad x5 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h640 d bad z x0 u54
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h665 d bad z x0 x1 x2 x3 x4 x5 x6 x7 x8 x9)
  have u23 : (¬ (w 5 = .C)) := fun z => h181 d bad z u28 u120
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h202 d bad u28 x7 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h648 d bad z u28 u23 u60 u21 x2 x4 x5 x6 x7 x8 x9
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h654 d bad u28 z u21)
  have u55 : (¬ (w 13 = .C)) := fun z => h49 d bad z u64
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h188 d bad u22 x9 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad x0 u54 u55 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h647 d bad z u125 u122 x2 x4 x5 x6 x8
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h302 d bad u56 x6 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z u56
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z u66 u67 u68)
  have u57 : (¬ (w 14 = .A)) := fun z => h323 d bad z u78 u156
  have u58 : (¬ (w 14 = .U)) := fun z => h646 d bad u65 z u56 u125 u122 x2 x4 x6 x8
  exact h658 d bad u58 u57 x0 u54

private theorem h667 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (Compatible (w 1) (w 11)) → (w 10 = .A) → (w 1 = .U) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .C) → (w 9 = .C) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h666 d bad z x0 x1 x3 x4 x5 x6 x7 x8 x2)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad u53 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad u53 z u147
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h303 d bad u53 x8 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h652 d bad z u53 x5 x6
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h639 d bad u151 z x0 x1 x3 x4 x7 x2
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad u57 u58 u59 z)
  exact h330 d bad u60 x6 u157

private theorem h668 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (Compatible (w 0) (w 12)) → (w 20 = .C) → (w 9 = .C) → (w 11 = .A) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u80 : (¬ (w 19 = .G)) := fun z => h390 d bad z x2 u172
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u52 : (¬ (w 12 = .G)) := fun z => h286 d bad z x2 u146
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z x4
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad x4 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h564 d bad z x0
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad x0 x4 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h662 d bad z u101 x0 x1 u49 x2 x3 u86 x5
  have u12 : (¬ (w 2 = .G)) := fun z => h667 d bad z u101 x5 x0 x1 u49 x2 x3 u86
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h33 d bad u11 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h113 d bad u11 z u103
  exact h664 d bad u20 u16 u101 x0 x1 u49 x2 x3 u86 x5

private theorem h669 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u89 : (Compatible (w 0) (w 1)) := Classical.byContradiction (fun z => h56 d bad x1 x0 z)
  have u130 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h220 d bad u34 x2 z)
  exact h407 d bad u89 u130

private theorem h670 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 1 = .U)) → (¬ (w 1 = .A)) → (¬ (w 9 = .A)) → (¬ (w 9 = .U)) → False := by
  intro x0 x1 x2 x3
  have u100 : (¬ (Compatible (w 1) (w 9))) := fun z => h445 d bad z
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u39 : (¬ (w 9 = .C)) := fun z => h597 d bad z x0 x1
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d bad x2 x3 u39 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h101 d bad z u40 u100
  have u35 : (¬ (w 8 = .C)) := fun z => h217 d bad z u40 u129
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad x1 x0 u7 z)
  exact h30 d bad u8 u35

private theorem h671 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (w 14 = .G) → (w 15 = .U) → (w 12 = .A) → (w 20 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad x0 z u163
  have u72 : (¬ (w 17 = .G)) := fun z => h366 d bad z u75 u166
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h385 d bad u75 x4 z)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h322 d bad x1 u75 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u160 : (¬ (Compatible (w 15) (w 17))) := fun z => h498 d bad u155 z
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad x3 z u145
  have u69 : (¬ (w 17 = .A)) := fun z => h340 d bad x2 z u160
  exact h18 d bad u69 u70 u71 u72

private theorem h672 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 13 = .A) → (w 12 = .A) → (w 20 = .G) → False := by
  intro x0 x1 x2 x3
  have u65 : (¬ (w 16 = .A)) := fun z => h619 d bad x1 z
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h627 d bad z x2
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad x2 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h671 d bad z x0 u62 x2 x3
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h314 d bad x0 u67 z)
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h357 d bad u67 x3 z)
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  have u70 : (¬ (w 17 = .U)) := fun z => h291 d bad x1 z u148
  have u69 : (¬ (w 17 = .A)) := fun z => h367 d bad z u78 u167
  exact h623 d bad u67 u69 u70

private theorem h673 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (¬ (w 6 = .G)) → (Compatible (w 0) (w 12)) → (w 9 = .G) → (Compatible (w 1) (w 11)) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h572 d bad x0 x3 z)
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h188 d bad x0 x7 z)
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h201 d bad u27 x5 z)
  exact h418 d bad x4 x6 u122 u125 x2 x1

private theorem h674 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (¬ (w 6 = .G)) → (¬ (w 5 = .C)) → (w 20 = .G) → (w 9 = .G) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x5
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u51 : (¬ (w 12 = .C)) := fun z => h285 d bad z x3 u146
  have u79 : (¬ (w 19 = .C)) := fun z => h389 d bad z x3 u172
  have u52 : (¬ (w 12 = .G)) := fun z => h46 d bad z u79
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x5 u49 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x6 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x5 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x5 x6
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z u6
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x0 z u147
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h303 d bad x0 u86 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u60 : (¬ (w 14 = .G)) := fun z => h672 d bad z x0 u49 x3
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h329 d bad u59 x3 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h673 d bad z u157 u151 x1 u92 x4 u101 x6
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 x2 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad u24 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h182 d bad u24 z u120
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 x4 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u126 : (¬ (Compatible (w 6) (w 10))) := fun z => h422 d bad u92 u101 z u128 u151 u157
  have u25 : (¬ (w 6 = .A)) := fun z => h96 d bad u6 z u99
  have u26 : (¬ (w 6 = .U)) := fun z => h204 d bad z x6 u126
  exact h7 d bad u25 u26 u27 x1

private theorem h675 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (¬ (w 6 = .G)) → (¬ (w 5 = .C)) → (Compatible (w 0) (w 12)) → (w 9 = .G) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x7 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x6 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x6 x7
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z u6
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x6
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h673 d bad z x0 x1 x2 x4 x5 u101 x7
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 x3 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad u24 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h182 d bad u24 z u120
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 x5 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u126 : (¬ (Compatible (w 6) (w 10))) := fun z => h422 d bad x4 u101 z u128 x1 x0
  have u25 : (¬ (w 6 = .A)) := fun z => h96 d bad u6 z u99
  have u26 : (¬ (w 6 = .U)) := fun z => h204 d bad z x7 u126
  exact h7 d bad u25 u26 u27 x2

private theorem h676 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (w 13 = .C) → False := by
  intro x0 x1
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h49 d bad x1 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u159 : (Compatible (w 15) (w 16)) := Classical.byContradiction (fun z => h338 d bad u64 x0 z)
  have u149 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h297 d bad x1 u76 z)
  exact h491 d bad u149 u159

private theorem h679 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .G) → (Compatible (w 1) (w 11)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad x0 z u163
  have u72 : (¬ (w 17 = .G)) := fun z => h366 d bad z u75 u166
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h385 d bad u75 x5 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h425 d bad x3 x6 x1 x2 z u171
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad x4 z u145
  have u69 : (¬ (w 17 = .A)) := fun z => h375 d bad z x7 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h681 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (w 17 = .G) → (w 16 = .A) → (¬ (w 13 = .A)) → (¬ (w 13 = .U)) → (w 19 = .U) → (w 20 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h301 d bad x0 x6 z)
  have u148 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h293 d bad x0 x1 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u153 : (¬ (Compatible (w 14) (w 16))) := fun z => h487 d bad u148 z
  have u57 : (¬ (w 14 = .A)) := fun z => h323 d bad z x5 u156
  have u58 : (¬ (w 14 = .U)) := fun z => h312 d bad z x2 u153
  exact h658 d bad u58 u57 x3 x4

private theorem h682 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 15) (w 20)) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (¬ (w 13 = .A)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (Compatible (w 1) (w 11)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u54 : (¬ (w 13 = .U)) := fun z => h630 d bad z x5
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z x0
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h423 d bad x4 x6 x1 x2 z x0
  have u58 : (¬ (w 14 = .U)) := fun z => h271 d bad x5 z u143
  have u57 : (¬ (w 14 = .A)) := fun z => h331 d bad z x7 u158
  exact h658 d bad u58 u57 x3 u54

private theorem h683 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .G) → (¬ (w 13 = .A)) → (¬ (w 6 = .G)) → (w 20 = .G) → (w 9 = .G) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x5
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u51 : (¬ (w 12 = .C)) := fun z => h285 d bad z x3 u146
  have u79 : (¬ (w 19 = .C)) := fun z => h389 d bad z x3 u172
  have u52 : (¬ (w 12 = .G)) := fun z => h46 d bad z u79
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u54 : (¬ (w 13 = .U)) := fun z => h630 d bad z u49
  have u66 : (¬ (w 16 = .U)) := fun z => h627 d bad z u49
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x5 u49 z)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad u49 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x6 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x5 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x5 x6
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h182 d bad x0 z u120
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 x4 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u25 : (¬ (w 6 = .A)) := fun z => h96 d bad u6 z u99
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 x2)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h204 d bad u26 x6 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h679 d bad z u126 u128 u92 u49 x3 u101 u86
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h682 d bad z u126 u128 x1 u92 u49 u101 u86
  have u63 : (¬ (w 15 = .C)) := fun z => h349 d bad z x3 u162
  have u56 : (¬ (w 13 = .G)) := fun z => h50 d bad z u63
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad x1 u54 z u56)
  have u67 : (¬ (w 16 = .C)) := fun z => h676 d bad z u55
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z u66 u67 u68)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad u65 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h351 d bad u65 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h359 d bad u65 u86 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h681 d bad u55 z u65 x1 u54 u78 x3
  have u69 : (¬ (w 17 = .A)) := fun z => h363 d bad z u74 u166
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h424 d bad u92 u101 u126 u128 u165 z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  exact h373 d bad u71 x3 u168

private theorem h684 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (¬ (w 13 = .A)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .G) → (Compatible (w 1) (w 11)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h630 d bad z x4
  have u66 : (¬ (w 16 = .U)) := fun z => h627 d bad z x4
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad x4 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h679 d bad z x0 x1 x3 x4 x5 x6 x7
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h682 d bad z x0 x1 x2 x3 x4 x6 x7
  have u63 : (¬ (w 15 = .C)) := fun z => h349 d bad z x5 u162
  have u56 : (¬ (w 13 = .G)) := fun z => h50 d bad z u63
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad x2 u54 z u56)
  have u67 : (¬ (w 16 = .C)) := fun z => h676 d bad z u55
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z u66 u67 u68)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad u65 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h351 d bad u65 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h359 d bad u65 x7 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h681 d bad u55 z u65 x2 u54 u78 x5
  have u69 : (¬ (w 17 = .A)) := fun z => h363 d bad z u74 u166
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h424 d bad x3 x6 x0 x1 u165 z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  exact h373 d bad u71 x5 u168

private theorem h685 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 13 = .C) → (Compatible (w 6) (w 9)) → (Compatible (w 5) (w 10)) → (¬ (w 13 = .A)) → (¬ (w 13 = .U)) → (Compatible (w 0) (w 12)) → (w 19 = .U) → (w 20 = .G) → (Compatible (w 1) (w 11)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h351 d bad x0 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h359 d bad x0 x10 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h681 d bad x1 z x0 x4 x5 x7 x8
  have u69 : (¬ (w 17 = .A)) := fun z => h363 d bad z u74 u166
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h420 d bad x6 x9 x3 x2 u165 z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  exact h373 d bad u71 x8 u168

private theorem h686 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (Compatible (w 6) (w 9)) → (Compatible (w 5) (w 10)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .G) → (Compatible (w 1) (w 11)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad x0 z u163
  have u72 : (¬ (w 17 = .G)) := fun z => h366 d bad z u75 u166
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h385 d bad u75 x5 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h421 d bad x3 x6 x2 x1 z u171
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad x4 z u145
  have u69 : (¬ (w 17 = .A)) := fun z => h375 d bad z x7 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h687 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 15) (w 20)) → (Compatible (w 6) (w 9)) → (Compatible (w 5) (w 10)) → (¬ (w 13 = .A)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (Compatible (w 1) (w 11)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u54 : (¬ (w 13 = .U)) := fun z => h630 d bad z x5
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z x0
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h419 d bad x4 x6 x2 x1 z x0
  have u58 : (¬ (w 14 = .U)) := fun z => h271 d bad x5 z u143
  have u57 : (¬ (w 14 = .A)) := fun z => h331 d bad z x7 u158
  exact h658 d bad u58 u57 x3 u54

private theorem h688 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .U)) → (¬ (w 2 = .G)) → (w 20 = .G) → (w 9 = .G) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x4
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u51 : (¬ (w 12 = .C)) := fun z => h285 d bad z x2 u146
  have u79 : (¬ (w 19 = .C)) := fun z => h389 d bad z x2 u172
  have u52 : (¬ (w 12 = .G)) := fun z => h46 d bad z u79
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u54 : (¬ (w 13 = .U)) := fun z => h630 d bad z u49
  have u66 : (¬ (w 16 = .U)) := fun z => h627 d bad z u49
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x4 u49 z)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad u49 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x5 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x4 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x4 x5
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z u6
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h564 d bad z u6
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad u6 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x0 z x1)
  have u14 : (¬ (w 3 = .U)) := fun z => h563 d bad z x1 u33 x0 x3
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z u11
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h534 d bad u11 u14 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h592 d bad z u13 u11 u21 u23
  have u53 : (¬ (w 13 = .A)) := fun z => h674 d bad z u28 u23 x2 x3 x4 x5
  have u24 : (¬ (w 5 = .G)) := fun z => h683 d bad z u53 u28 x2 x3 x4 x5
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h586 d bad z u28 u24 u23)
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h188 d bad u22 x5 z)
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h201 d bad u27 x3 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h686 d bad z u125 u122 u92 u49 x2 u101 u86
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h687 d bad z u125 u122 u53 u92 u49 u101 u86
  have u63 : (¬ (w 15 = .C)) := fun z => h349 d bad z x2 u162
  have u56 : (¬ (w 13 = .G)) := fun z => h50 d bad z u63
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u67 : (¬ (w 16 = .C)) := fun z => h676 d bad z u55
  have u65 : (¬ (w 16 = .A)) := fun z => h685 d bad z u55 u125 u122 u53 u54 u92 u78 x2 u101 u86
  exact h17 d bad u65 u66 u67 u68

private theorem h689 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → False := by
  intro x0 x1 x2
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h182 d bad z x0 u120
  have u32 : (¬ (w 7 = .G)) := fun z => h193 d bad x0 z u123
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad x2 x1 z u24)
  exact h37 d bad u23 u32

private theorem h690 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .A)) → (Compatible (w 5) (w 10)) → (Compatible (w 6) (w 9)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .G) → (Compatible (w 1) (w 11)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u68 : (¬ (w 16 = .G)) := fun z => h686 d bad z x2 x1 x3 x4 x5 x6 x7
  have u54 : (¬ (w 13 = .U)) := fun z => h630 d bad z x4
  have u66 : (¬ (w 16 = .U)) := fun z => h627 d bad z x4
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad x4 z)
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h687 d bad z x2 x1 x0 x3 x4 x6 x7
  have u63 : (¬ (w 15 = .C)) := fun z => h349 d bad z x5 u162
  have u56 : (¬ (w 13 = .G)) := fun z => h50 d bad z u63
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad x0 u54 z u56)
  have u67 : (¬ (w 16 = .C)) := fun z => h676 d bad z u55
  have u65 : (¬ (w 16 = .A)) := fun z => h685 d bad z u55 x2 x1 x0 u54 x3 u78 x5 x6 x7
  exact h17 d bad u65 u66 u67 u68

private theorem h691 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (Compatible (w 3) (w 9)) → (Compatible (w 2) (w 10)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .G) → (Compatible (w 1) (w 11)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x0 z u147
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h303 d bad x0 x7 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h672 d bad z x0 x4 x5
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h410 d bad x3 x6 x2 x1 u151 z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  exact h329 d bad u59 x5 u157

private theorem h692 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (Compatible (w 3) (w 9)) → (Compatible (w 2) (w 10)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .G) → (Compatible (w 1) (w 11)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad x0 z u163
  have u72 : (¬ (w 17 = .G)) := fun z => h366 d bad z u75 u166
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h385 d bad u75 x5 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h413 d bad x3 x6 x2 x1 z u171
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad x4 z u145
  have u69 : (¬ (w 17 = .A)) := fun z => h375 d bad z x7 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h693 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (¬ (w 16 = .G)) → (¬ (w 13 = .A)) → (Compatible (w 3) (w 9)) → (Compatible (w 2) (w 10)) → (¬ (w 13 = .U)) → (¬ (w 16 = .U)) → (Compatible (w 0) (w 12)) → (w 19 = .U) → (w 20 = .G) → (Compatible (w 1) (w 11)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u67 : (¬ (w 16 = .C)) := fun z => h676 d bad z x0
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z x6 u67 x1)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad u65 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h351 d bad u65 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h359 d bad u65 x11 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h681 d bad x0 z u65 x2 x5 x8 x9
  have u69 : (¬ (w 17 = .A)) := fun z => h363 d bad z u74 u166
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h412 d bad x7 x10 x4 x3 u165 z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  exact h373 d bad u71 x9 u168

private theorem h694 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 3) (w 9)) → (Compatible (w 2) (w 10)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .G) → (Compatible (w 1) (w 11)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u54 : (¬ (w 13 = .U)) := fun z => h630 d bad z x3
  have u66 : (¬ (w 16 = .U)) := fun z => h627 d bad z x3
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad x3 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h691 d bad z x0 x1 x2 x3 x4 x5 x6
  have u68 : (¬ (w 16 = .G)) := fun z => h692 d bad z x0 x1 x2 x3 x4 x5 x6
  have u55 : (¬ (w 13 = .C)) := fun z => h693 d bad z u68 u53 x0 x1 u54 u66 x2 u78 x4 x5 x6
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h50 d bad u56 z)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h349 d bad u63 x4 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h411 d bad x2 x5 x1 x0 z u162
  have u58 : (¬ (w 14 = .U)) := fun z => h271 d bad x3 z u143
  have u57 : (¬ (w 14 = .A)) := fun z => h331 d bad z x6 u158
  exact h658 d bad u58 u57 u53 u54

private theorem h695 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .C) → (w 3 = .G) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → (w 2 = .U) → (w 9 = .G) → (w 8 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u121 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h185 d bad x0 x5 z)
  have u110 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h142 d bad x1 x0 z)
  have u124 : (¬ (Compatible (w 6) (w 8))) := fun z => h461 d bad u121 z
  have u104 : (¬ (Compatible (w 2) (w 6))) := fun z => h447 d bad z u110
  have u26 : (¬ (w 6 = .U)) := fun z => h196 d bad z x6 u124
  have u25 : (¬ (w 6 = .A)) := fun z => h116 d bad x4 z u104
  exact h7 d bad u25 u26 x2 x3

private theorem h696 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 20 = .G) → (w 9 = .G) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x3
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u51 : (¬ (w 12 = .C)) := fun z => h285 d bad z x1 u146
  have u79 : (¬ (w 19 = .C)) := fun z => h389 d bad z x1 u172
  have u52 : (¬ (w 12 = .G)) := fun z => h46 d bad z u79
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x3 u49 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x4 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x3 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x3 x4
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z u6
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad u6 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad x0 z u103
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad x0 z
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h128 d bad x0 x4 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h136 d bad z u17 u109
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h694 d bad z u107 u92 u49 x1 u101 u86
  have u15 : (¬ (w 3 = .C)) := fun z => h157 d bad z x2 u114
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h695 d bad z u16 u27 u28 x0 x2 u33
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 u23 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h674 d bad z u28 u23 x1 x2 x3 x4
  exact h683 d bad u24 u53 u28 x1 x2 x3 x4

private theorem h697 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 15) (w 20)) → (¬ (w 13 = .A)) → (Compatible (w 4) (w 9)) → (¬ (w 2 = .U)) → (w 12 = .A) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h630 d bad z x4
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x5 x4 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x5
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x6 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x5 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x5 x6
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z x0
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h535 d bad x2 x3 x6 u6 u101 u92 z x0
  have u58 : (¬ (w 14 = .U)) := fun z => h271 d bad x4 z u143
  have u57 : (¬ (w 14 = .A)) := fun z => h331 d bad z u86 u158
  exact h658 d bad u58 u57 x1 u54

private theorem h698 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 13 = .C) → (¬ (w 13 = .A)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (¬ (w 13 = .U)) → (Compatible (w 0) (w 12)) → (w 19 = .U) → (w 20 = .G) → (Compatible (w 1) (w 11)) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h351 d bad x0 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h359 d bad x0 x10 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h681 d bad x1 z x0 x2 x5 x7 x8
  have u69 : (¬ (w 17 = .A)) := fun z => h363 d bad z u74 u166
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h416 d bad x6 x9 x3 x4 u165 z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  exact h373 d bad u71 x8 u168

private theorem h699 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .A)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (¬ (w 2 = .U)) → (w 20 = .G) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x5
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u51 : (¬ (w 12 = .C)) := fun z => h285 d bad z x4 u146
  have u79 : (¬ (w 19 = .C)) := fun z => h389 d bad z x4 u172
  have u52 : (¬ (w 12 = .G)) := fun z => h46 d bad z u79
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u54 : (¬ (w 13 = .U)) := fun z => h630 d bad z u49
  have u66 : (¬ (w 16 = .U)) := fun z => h627 d bad z u49
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x5 u49 z)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad u49 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x6 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x5 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x5 x6
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h697 d bad z x0 x2 x3 u49 x5 x6
  have u63 : (¬ (w 15 = .C)) := fun z => h349 d bad z x4 u162
  have u56 : (¬ (w 13 = .G)) := fun z => h50 d bad z u63
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad x0 u54 z u56)
  have u67 : (¬ (w 16 = .C)) := fun z => h676 d bad z u55
  have u65 : (¬ (w 16 = .A)) := fun z => h698 d bad z u55 x0 x1 x2 u54 u92 u78 x4 u101 u86
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u171 : (¬ (Compatible (w 18) (w 20))) := fun z => h624 d bad z u65 u49 u92 x1 x2 u101 u86
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad u68 z)
  exact h385 d bad u75 x4 u171

private theorem h700 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .G) → (¬ (Compatible (w 9) (w 20))) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u174 : (¬ (Compatible (w 20) (w 21))) := fun z => h506 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x2 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x2
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x3 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x2 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x2 x3
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h395 d bad z u86 u174
  have u82 : (¬ (w 20 = .U)) := fun z => h263 d bad u45 z u141
  have u83 : (¬ (w 20 = .C)) := fun z => h238 d bad x0 z x1
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d bad u81 u82 u83 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h285 d bad z u84 u146
  have u79 : (¬ (w 19 = .C)) := fun z => h389 d bad z u84 u172
  have u52 : (¬ (w 12 = .G)) := fun z => h46 d bad z u79
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x2 u49 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h696 d bad z u84 x0 x2 x3
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h688 d bad u10 z u84 x0 x2 x3)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad u12 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h114 d bad u12 z u103
  have u16 : (¬ (w 3 = .G)) := fun z => h138 d bad z u19 u109
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h177 d bad u19 x0 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u13 : (¬ (w 3 = .A)) := fun z => h88 d bad u6 z u97
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h160 d bad u14 x3 z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h699 d bad z u115 u119 u10 u84 x2 x3)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad u53 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad u53 z u147
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h303 d bad u53 u86 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h672 d bad z u53 u49 u84
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h414 d bad u92 u101 u115 u119 u151 z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  exact h329 d bad u59 u84 u157

private theorem h701 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 9) (w 20))) → (w 0 = .U) → (w 10 = .A) → (¬ (w 0 = .G)) → False := by
  intro x0 x1 x2 x3
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u174 : (¬ (Compatible (w 20) (w 21))) := fun z => h506 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x2 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x1 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x1 x2
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x1 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x1
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h395 d bad z u86 u174
  have u3 : (¬ (w 0 = .C)) := fun z => h403 d bad z u45
  have u82 : (¬ (w 20 = .U)) := fun z => h263 d bad u45 z u141
  have u40 : (¬ (w 9 = .G)) := fun z => h700 d bad z x0 x1 x2
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h590 d bad x3 u40 u3 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h237 d bad u39 z x0
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h21 d bad u81 u82 z u84)
  have u52 : (¬ (w 12 = .G)) := fun z => h286 d bad z u83 u146
  have u80 : (¬ (w 19 = .G)) := fun z => h390 d bad z u83 u172
  have u92 : (¬ (Compatible (w 0) (w 12))) := fun z => h668 d bad u6 z u83 u39 u45 x2
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u49 : (¬ (w 12 = .A)) := fun z => h68 d bad x1 z u92
  exact h13 d bad u49 u50 u51 u52

private theorem h702 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (¬ (w 2 = .C)) → (w 13 = .A) → (w 20 = .C) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x4
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u52 : (¬ (w 12 = .G)) := fun z => h286 d bad z x3 u146
  have u80 : (¬ (w 19 = .G)) := fun z => h390 d bad z x3 u172
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u59 : (¬ (w 14 = .C)) := fun z => h652 d bad z x2 u49 x3
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x2 z u147
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x2 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad u57 u58 u59 z)
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h330 d bad u60 x3 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h303 d bad x2 u86 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x4 z u91
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x5 u132
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x4 x5
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x4 u49 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h668 d bad u6 u92 x3 z u45 x5
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d bad u37 u38 u39 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h564 d bad z u6
  have u12 : (¬ (w 2 = .G)) := fun z => h114 d bad z x0 u103
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h157 d bad x0 u40 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x1 u12)
  have u107 : (¬ (Compatible (w 2) (w 10))) := fun z => h410 d bad u92 u101 z u114 u151 u157
  exact h128 d bad u10 x5 u107

private theorem h703 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 4) (w 9)) → (w 13 = .A) → (w 20 = .C) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x3
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u52 : (¬ (w 12 = .G)) := fun z => h286 d bad z x2 u146
  have u80 : (¬ (w 19 = .G)) := fun z => h390 d bad z x2 u172
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u59 : (¬ (w 14 = .C)) := fun z => h652 d bad z x1 u49 x2
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x1 z u147
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad u57 u58 u59 z)
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h330 d bad u60 x2 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h303 d bad x1 u86 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x3 z u91
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x4 u132
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x3 x4
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x3 u49 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h668 d bad u6 u92 x2 z u45 x4
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d bad u37 u38 u39 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z u6
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h564 d bad z u6
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad u6 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z x0
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h414 d bad u92 u101 z x0 u151 u157
  have u13 : (¬ (w 3 = .A)) := fun z => h88 d bad u6 z u97
  have u14 : (¬ (w 3 = .U)) := fun z => h160 d bad z x4 u115
  have u11 : (¬ (w 2 = .C)) := fun z => h534 d bad z u14 u13
  have u15 : (¬ (w 3 = .C)) := fun z => h702 d bad z u11 x1 x2 x3 x4
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h138 d bad u16 z u109
  have u12 : (¬ (w 2 = .G)) := fun z => h34 d bad z u19
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad u10 z
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h675 d bad u157 u151 u28 z u92 u40 x3 x4)
  exact h695 d bad u23 u16 u27 u28 u10 u40 u33

private theorem h704 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (¬ (w 3 = .U)) → (w 13 = .A) → (w 20 = .C) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x4
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u52 : (¬ (w 12 = .G)) := fun z => h286 d bad z x3 u146
  have u80 : (¬ (w 19 = .G)) := fun z => h390 d bad z x3 u172
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u59 : (¬ (w 14 = .C)) := fun z => h652 d bad z x2 u49 x3
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x2 z u147
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x2 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad u57 u58 u59 z)
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h330 d bad u60 x3 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h303 d bad x2 u86 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x4 z u91
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x5 u132
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x4 x5
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x4 u49 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h668 d bad u6 u92 x3 z u45 x5
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d bad u37 u38 u39 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z u6
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad u6 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad x0 z u103
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad x0 z
  have u11 : (¬ (w 2 = .C)) := fun z => h534 d bad z x1 u13
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u15 : (¬ (w 3 = .C)) := fun z => h702 d bad z u11 x2 x3 x4 x5
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h675 d bad u157 u151 u28 z u92 u40 x4 x5)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 x1 u15 z)
  exact h695 d bad u23 u16 u27 u28 x0 u40 u33

private theorem h705 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .U)) → (w 13 = .A) → (w 20 = .C) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x3 z u91
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x4 u132
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x3
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x3 x4
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u52 : (¬ (w 12 = .G)) := fun z => h286 d bad z x2 u146
  have u80 : (¬ (w 19 = .G)) := fun z => h390 d bad z x2 u172
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x3 u49 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h668 d bad u6 u92 x2 z u45 x4
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d bad u37 u38 u39 z)
  have u119 : (¬ (Compatible (w 4) (w 9))) := fun z => h703 d bad z x1 x2 x3 x4
  have u19 : (¬ (w 4 = .C)) := fun z => h177 d bad z u40 u119
  have u12 : (¬ (w 2 = .G)) := fun z => h34 d bad z u19
  have u59 : (¬ (w 14 = .C)) := fun z => h652 d bad z x1 u49 x2
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x1 z u147
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad u57 u58 u59 z)
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h330 d bad u60 x2 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h303 d bad x1 u86 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z u6
  have u9 : (¬ (w 2 = .A)) := fun z => h564 d bad z u6
  have u10 : (¬ (w 2 = .U)) := fun z => h704 d bad z x0 x1 x2 x3 x4
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z u11
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h534 d bad u11 x0 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h675 d bad u157 u151 z u23 u92 u40 x3 x4)
  exact h592 d bad u28 u13 u11 u21 u23

private theorem h706 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 20 = .C) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x2 z u91
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x3 u132
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x2 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x2
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x2 x3
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u52 : (¬ (w 12 = .G)) := fun z => h286 d bad z x1 u146
  have u80 : (¬ (w 19 = .G)) := fun z => h390 d bad z x1 u172
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x2 u49 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h668 d bad u6 u92 x1 z u45 x3
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d bad u37 u38 u39 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad u6 z)
  have u119 : (¬ (Compatible (w 4) (w 9))) := fun z => h703 d bad z x0 x1 x2 x3
  have u19 : (¬ (w 4 = .C)) := fun z => h177 d bad z u40 u119
  have u12 : (¬ (w 2 = .G)) := fun z => h34 d bad z u19
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h705 d bad z x0 x1 x2 x3)
  have u17 : (¬ (w 4 = .A)) := fun z => h136 d bad u14 z u109
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h563 d bad u14 u12 u33 z u40)
  exact h32 d bad u10 u17

private theorem h707 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 20 = .C) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x2 z u91
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x3 u132
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x2 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x2
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x2 x3
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u52 : (¬ (w 12 = .G)) := fun z => h286 d bad z x1 u146
  have u80 : (¬ (w 19 = .G)) := fun z => h390 d bad z x1 u172
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x2 u49 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h668 d bad u6 u92 x1 z u45 x3
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d bad u37 u38 u39 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad u6 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h136 d bad x0 z u109
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h160 d bad x0 x3 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h32 d bad z u17
  have u119 : (¬ (Compatible (w 4) (w 9))) := fun z => h635 d bad u92 u115 z u10 u101 u6 u49 x1 u86 x3
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h563 d bad x0 z u33 u10 u40)
  have u19 : (¬ (w 4 = .C)) := fun z => h177 d bad z u40 u119
  exact h34 d bad u12 u19

private theorem h708 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (¬ (w 3 = .U)) → (w 9 = .G) → (w 1 = .U) → False := by
  intro x0 x1 x2 x3
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h114 d bad x0 z u103
  have u16 : (¬ (w 3 = .G)) := fun z => h138 d bad z u19 u109
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h177 d bad u19 x2 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x1 u15 u16)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  exact h88 d bad x3 u13 u97

private theorem h709 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .U)) → (w 2 = .C) → (w 20 = .C) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z x1
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x4 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x3 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x3 x4
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z u6
  have u14 : (¬ (w 3 = .U)) := fun z => h707 d bad z x2 x3 x4
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h534 d bad x1 u14 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h592 d bad z u13 x1 u21 u23
  have u53 : (¬ (w 13 = .A)) := fun z => h706 d bad z x2 x3 x4
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x3
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u52 : (¬ (w 12 = .G)) := fun z => h286 d bad z x2 u146
  have u80 : (¬ (w 19 = .G)) := fun z => h390 d bad z x2 u172
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x3 u49 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h668 d bad u6 u92 x2 z u45 x4
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d bad u37 u38 u39 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h630 d bad z u49
  have u66 : (¬ (w 16 = .U)) := fun z => h627 d bad z u49
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad u49 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z x0 u21
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 x0 u23 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad u24 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 u40 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u25 : (¬ (w 6 = .A)) := fun z => h96 d bad u6 z u99
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h204 d bad u26 x4 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h641 d bad z u126 u128 u101 u92 u49 x2 u86
  have u56 : (¬ (w 13 = .G)) := fun z => h642 d bad z u67 u126 u128 u101 u92 u66 u78 x2 u86
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h682 d bad z u126 u128 u53 u92 u49 u101 u86
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  have u64 : (¬ (w 15 = .G)) := fun z => h350 d bad z x2 u162
  exact h49 d bad u55 u64

private theorem h710 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 20 = .C) → (Compatible (w 9) (w 20)) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u14 : (¬ (w 3 = .U)) := fun z => h707 d bad z x1 x3 x4
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x3
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x4 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x3 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x3 x4
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad u6 z)
  have u131 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h223 d bad u33 u86 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z u6
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z x0
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h534 d bad x0 u14 z)
  have u97 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h88 d bad u6 u13 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h592 d bad z u13 x0 u21 u23
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h709 d bad z x0 x1 x3 x4)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad u22 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h572 d bad u22 u28 z)
  have u90 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h60 d bad x3 u29 z)
  have u117 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h170 d bad u20 u27 z)
  exact h408 d bad u90 u97 u117 u131 x2

private theorem h711 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .C) → (Compatible (w 9) (w 20)) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x3 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x2 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x2 x3
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z u6
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x2 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x2
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h564 d bad z u6
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad u6 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h286 d bad z x0 u146
  have u80 : (¬ (w 19 = .G)) := fun z => h390 d bad z x0 u172
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x2 u49 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h668 d bad u6 u92 x0 z u45 x3
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d bad u37 u38 u39 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h706 d bad z x0 x2 x3
  have u14 : (¬ (w 3 = .U)) := fun z => h707 d bad z x0 x2 x3
  have u12 : (¬ (w 2 = .G)) := fun z => h708 d bad z u14 u40 u6
  have u11 : (¬ (w 2 = .C)) := fun z => h710 d bad z x0 x1 x2 x3
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad u10 z u103
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad u10 z
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h128 d bad u10 x3 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h661 d bad z u53 u107 u101 u92 u49 x0 u86
  have u15 : (¬ (w 3 = .C)) := fun z => h157 d bad z u40 u114
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h695 d bad z u16 u27 u28 u10 u40 u33
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 u23 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad u24 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 u40 z)
  have u112 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h150 d bad u16 u31 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u117 : (¬ (Compatible (w 4) (w 6))) := fun z => h458 d bad u112 z
  have u25 : (¬ (w 6 = .A)) := fun z => h96 d bad u6 z u99
  have u26 : (¬ (w 6 = .U)) := fun z => h167 d bad u17 z u117
  exact h7 d bad u25 u26 u27 u28

private theorem h712 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 0 = .U) → (w 10 = .A) → (¬ (w 0 = .G)) → False := by
  intro x0 x1 x2 x3
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u174 : (¬ (Compatible (w 20) (w 21))) := fun z => h506 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x1 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x1
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h395 d bad z u86 u174
  have u82 : (¬ (w 20 = .U)) := fun z => h263 d bad u45 z u141
  have u134 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h701 d bad z x1 x2 x3)
  have u83 : (¬ (w 20 = .C)) := fun z => h711 d bad z u134 x1 x2
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d bad u81 u82 u83 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h285 d bad z u84 u146
  have u79 : (¬ (w 19 = .C)) := fun z => h389 d bad z u84 u172
  have u52 : (¬ (w 12 = .G)) := fun z => h46 d bad z u79
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x1 u49 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x2 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x1 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x1 x2
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z u6
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h403 d bad z u45
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad x0 z u103
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad x0 z
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h128 d bad x0 x2 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h696 d bad x0 u84 z x1 x2
  have u14 : (¬ (w 3 = .U)) := fun z => h136 d bad z u17 u109
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h694 d bad z u107 u92 u49 u84 u101 u86
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h590 d bad x3 u40 u3 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h158 d bad z u39 u114
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h655 d bad z u15 x0 u6 u39)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad u23 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 u39 z)
  have u112 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h149 d bad u15 u32 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u117 : (¬ (Compatible (w 4) (w 6))) := fun z => h458 d bad u112 z
  have u25 : (¬ (w 6 = .A)) := fun z => h96 d bad u6 z u99
  have u26 : (¬ (w 6 = .U)) := fun z => h167 d bad u17 z u117
  exact h7 d bad u25 u26 u27 u28

private theorem h713 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .G)) → (w 0 = .U) → (w 10 = .A) → (¬ (w 0 = .G)) → False := by
  intro x0 x1 x2 x3
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u174 : (¬ (Compatible (w 20) (w 21))) := fun z => h506 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h712 d bad z x1 x2 x3
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x1 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x1
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h395 d bad z u86 u174
  have u82 : (¬ (w 20 = .U)) := fun z => h263 d bad u45 z u141
  have u134 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h701 d bad z x1 x2 x3)
  have u83 : (¬ (w 20 = .C)) := fun z => h711 d bad z u134 x1 x2
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d bad u81 u82 u83 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h285 d bad z u84 u146
  have u79 : (¬ (w 19 = .C)) := fun z => h389 d bad z u84 u172
  have u52 : (¬ (w 12 = .G)) := fun z => h46 d bad z u79
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x1 u49 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x2 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x1 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x1 x2
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h564 d bad z u6
  have u3 : (¬ (w 0 = .C)) := fun z => h403 d bad z u45
  have u40 : (¬ (w 9 = .G)) := fun z => h688 d bad u10 x0 u84 z x1 x2
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z x0)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h590 d bad x3 u40 u3 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h33 d bad u11 z)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h178 d bad u20 u39 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u13 : (¬ (w 3 = .A)) := fun z => h88 d bad u6 z u97
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h534 d bad u11 z u13)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h160 d bad u14 x2 z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h699 d bad z u115 u119 u10 u84 x1 x2)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad u53 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad u53 z u147
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h303 d bad u53 u86 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h672 d bad z u53 u49 u84
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h414 d bad u92 u101 u115 u119 u151 z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  exact h329 d bad u59 u84 u157

private theorem h714 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 2 = .G) → (¬ (w 2 = .U)) → (w 20 = .G) → (w 0 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad x1 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x4
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u51 : (¬ (w 12 = .C)) := fun z => h285 d bad z x3 u146
  have u79 : (¬ (w 19 = .C)) := fun z => h389 d bad z x3 u172
  have u52 : (¬ (w 12 = .G)) := fun z => h46 d bad z u79
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x4 u49 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x5 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x4 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x4 x5
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad u6 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u113 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h152 d bad x0 u33 z)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h160 d bad x0 x5 z)
  have u106 : (¬ (Compatible (w 2) (w 9))) := fun z => h453 d bad z u113
  have u39 : (¬ (w 9 = .C)) := fun z => h126 d bad x1 z u106
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h10 d bad u37 u38 u39 z)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h177 d bad u19 u40 z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h699 d bad z u115 u119 x2 x3 x4 x5)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad u53 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad u53 z u147
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h303 d bad u53 u86 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h672 d bad z u53 u49 x3
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h414 d bad u92 u101 u115 u119 u151 z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  exact h329 d bad u59 x3 u157

private theorem h715 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 9 = .C) → (w 2 = .G) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .G) → (Compatible (w 1) (w 11)) → (w 1 = .U) → (w 21 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x0 z u147
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h303 d bad x0 x8 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h672 d bad z x0 x4 x5
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h639 d bad u151 z x2 x6 x7 x3 x1 x9
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  exact h329 d bad u59 x5 u157

private theorem h716 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .C)) → (¬ (w 13 = .A)) → (¬ (w 6 = .C)) → (w 9 = .C) → (¬ (w 5 = .G)) → (Compatible (w 0) (w 12)) → (w 12 = .A) → (w 20 = .G) → (¬ (w 5 = .A)) → (Compatible (w 1) (w 11)) → (w 21 = .U) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad x8 z x0 x4)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h586 d bad x2 z x4 x0)
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h188 d bad u22 x11 z)
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h202 d bad u28 x3 z)
  exact h690 d bad x1 u122 u125 x5 x6 x7 x9 x10

private theorem h717 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 10 = .A) → (¬ (w 0 = .G)) → False := by
  intro x0 x1 x2
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u174 : (¬ (Compatible (w 20) (w 21))) := fun z => h506 d bad z
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x1 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h64 d bad x0 z u91
  have u47 : (¬ (w 11 = .C)) := fun z => h401 d bad x0 z
  have u48 : (¬ (w 11 = .G)) := fun z => h402 d bad x0 z
  have u46 : (¬ (w 11 = .U)) := fun z => h618 d bad z x0
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h263 d bad u45 z u141
  have u3 : (¬ (w 0 = .C)) := fun z => h403 d bad z u45
  have u81 : (¬ (w 20 = .A)) := fun z => h395 d bad z u86 u174
  have u50 : (¬ (w 12 = .U)) := fun z => h629 d bad z u45
  have u5 : (¬ (w 1 = .A)) := fun z => h669 d bad z x0 x1
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h670 d bad z u5 u37 u38)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad u6 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h104 d bad u6 u45 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h638 d bad z u6
  have u134 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h701 d bad z x0 x1 x2)
  have u83 : (¬ (w 20 = .C)) := fun z => h711 d bad z u134 x0 x1
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h21 d bad u81 u82 u83 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h285 d bad z u84 u146
  have u79 : (¬ (w 19 = .C)) := fun z => h389 d bad z u84 u172
  have u52 : (¬ (w 12 = .G)) := fun z => h46 d bad z u79
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h68 d bad x0 u49 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h712 d bad z x0 x1 x2
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h713 d bad z x0 x1 x2)
  have u24 : (¬ (w 5 = .G)) := fun z => h556 d bad u12 z
  have u14 : (¬ (w 3 = .U)) := fun z => h714 d bad z u12 u10 u84 x0 x1
  have u40 : (¬ (w 9 = .G)) := fun z => h708 d bad u12 u14 z u6
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h590 d bad x2 u40 u3 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h574 d bad z u21 u33 u39 u12
  have u53 : (¬ (w 13 = .A)) := fun z => h715 d bad z u39 u12 u92 u49 u84 u101 u6 u86 x1
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h716 d bad z u53 u27 u39 u24 u92 u49 u84 u21 u101 u86 x1)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h181 d bad u23 z u120
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 u39 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u126 : (¬ (Compatible (w 6) (w 10))) := fun z => h684 d bad z u128 u53 u92 u49 u84 u101 u86
  have u25 : (¬ (w 6 = .A)) := fun z => h96 d bad u6 z u99
  have u26 : (¬ (w 6 = .U)) := fun z => h204 d bad z x1 u126
  exact h7 d bad u25 u26 u27 u28

private theorem h718 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .G) → (w 0 = .C) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u174 : (¬ (Compatible (w 20) (w 21))) := fun z => h506 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x1 z
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h265 d bad z x0 u141
  have u87 : (¬ (w 21 = .C)) := fun z => h398 d bad x0 z u174
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  exact h42 d bad u48 u87

private theorem h719 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (¬ (w 20 = .C)) → (¬ (w 20 = .G)) → False := by
  intro x0 x1 x2
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad x0 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h283 d bad x0 z u146
  have u81 : (¬ (w 20 = .A)) := fun z => h388 d bad u78 z u172
  exact h21 d bad u81 u82 x1 x2

private theorem h720 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 0 = .C) → False := by
  intro x0 x1
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x1 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u89 : (Compatible (w 0) (w 1)) := Classical.byContradiction (fun z => h57 d bad x1 x0 z)
  have u130 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h221 d bad u35 u44 z)
  exact h407 d bad u89 u130

private theorem h721 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 11 = .G) → False := by
  intro x0 x1
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x1 z)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u139 : (Compatible (w 11) (w 12)) := Classical.byContradiction (fun z => h258 d bad x1 x0 z)
  have u173 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h394 d bad u80 u87 z)
  exact h471 d bad u139 u173

private theorem h725 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .G) → (w 1 = .C) → False := by
  intro x0 x1
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad x1 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u98 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h93 d bad x1 x0 z)
  have u127 : (Compatible (w 7) (w 8)) := Classical.byContradiction (fun z => h209 d bad u31 u36 z)
  exact h441 d bad u98 u127

private theorem h728 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 20 = .A) → (Compatible (w 3) (w 9)) → (Compatible (w 2) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .G) → (w 21 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h351 d bad x0 z u163
  have u69 : (¬ (w 17 = .A)) := fun z => h363 d bad z u74 u166
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h384 d bad u74 x1 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h413 d bad x5 x4 x3 x2 z u171
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad x6 z u145
  have u72 : (¬ (w 17 = .G)) := fun z => h378 d bad z x7 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h729 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (w 12 = .G) → False := by
  intro x0 x1
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad x1 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h278 d bad x1 x0 z)
  have u170 : (Compatible (w 18) (w 19)) := Classical.byContradiction (fun z => h382 d bad u76 u79 z)
  exact h481 d bad u144 u170

private theorem h733 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (Compatible (w 18) (w 20)) → (Compatible (w 17) (w 21)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 8 = .G) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad x0 x7 z)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h197 d bad x0 x5 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h425 d bad x4 x3 u126 z x2 x1
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u30 : (¬ (w 7 = .U)) := fun z => h212 d bad z x6 u128
  have u22 : (¬ (w 5 = .U)) := fun z => h184 d bad z x6 u121
  have u21 : (¬ (w 5 = .A)) := fun z => h35 d bad z u30
  exact h689 d bad x0 u22 u21

private theorem h734 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (¬ (w 6 = .C)) → (w 20 = .A) → (w 16 = .A) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .G) → (w 21 = .C) → (w 1 = .C) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z x8
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z x0
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h129 d bad x0 x10 z)
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h728 d bad x3 x2 z u107 x4 x5 x6 x7
  have u14 : (¬ (w 3 = .U)) := fun z => h156 d bad z x9 u114
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h534 d bad x0 u14 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h586 d bad x1 z u24 u23)
  have u99 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h97 d bad x8 u28 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h592 d bad u28 u13 x0 z u23)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h444 d bad u99 z
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad u21 z)
  exact h212 d bad u30 x9 u128

private theorem h735 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (Compatible (w 18) (w 20)) → (Compatible (w 17) (w 21)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 1 = .C) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h111 d bad x0 z u103
  have u13 : (¬ (w 3 = .A)) := fun z => h135 d bad z u18 u109
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h176 d bad u18 x6 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h417 d bad x4 x3 z u119 x2 x1
  have u16 : (¬ (w 3 = .G)) := fun z => h89 d bad x5 z u97
  have u15 : (¬ (w 3 = .C)) := fun z => h161 d bad z x7 u115
  exact h4 d bad u13 u14 u15 u16

private theorem h736 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .C)) → (¬ (w 5 = .U)) → (¬ (w 6 = .C)) → (w 1 = .C) → (w 9 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z x3
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h586 d bad x2 z u24 x0)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z x1 x0 u24)
  have u99 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h97 d bad x3 u28 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad u21 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h444 d bad u99 z
  exact h212 d bad u30 x4 u128

private theorem h738 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 18) (w 20)) → (w 16 = .A) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 11 = .G) → (w 1 = .C) → (¬ (w 20 = .G)) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad x1 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h363 d bad z u74 u166
  have u70 : (¬ (w 17 = .U)) := fun z => h351 d bad x1 z u163
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad x4 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 x6
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 x6
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z x4
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x4 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z x5
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad x5 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z x0
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad u52 z u145
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad u69 u70 u71 z)
  have u167 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h370 d bad u72 u79 z)
  have u169 : (Compatible (w 17) (w 21)) := Classical.byContradiction (fun z => h378 d bad u72 u87 z)
  have u164 : (¬ (Compatible (w 16) (w 20))) := fun z => h501 d bad z u167
  have u27 : (¬ (w 6 = .C)) := fun z => h733 d bad z x0 u169 x2 x3 u36 x7 x8
  have u9 : (¬ (w 2 = .A)) := fun z => h735 d bad z x0 u169 x2 x3 x5 x7 x8
  have u82 : (¬ (w 20 = .U)) := fun z => h355 d bad x1 z u164
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 x6)
  have u11 : (¬ (w 2 = .C)) := fun z => h734 d bad z u27 u81 x1 x2 x3 u52 u87 x5 x7 x8
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad u10 z u103
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad u10 z
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h124 d bad u10 x7 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h136 d bad z u17 u109
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h736 d bad z u22 u27 x5 x7)
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u28 : (¬ (w 6 = .G)) := fun z => h181 d bad u23 z u120
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h189 d bad u23 x8 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h153 d bad z u36 u113
  have u125 : (¬ (Compatible (w 6) (w 9))) := fun z => h421 d bad x3 x2 u122 z u169 x0
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h200 d bad z x7 u125
  have u110 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h142 d bad u16 u23 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u104 : (¬ (Compatible (w 2) (w 6))) := fun z => h447 d bad z u110
  exact h116 d bad u10 u25 u104

private theorem h739 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .C) → (Compatible (w 1) (w 3)) → (w 3 = .G) → (w 2 = .U) → (Compatible (w 9) (w 20)) → (Compatible (w 8) (w 21)) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x3 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h181 d bad x0 z u120
  have u110 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h142 d bad x2 x0 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h193 d bad z u32 u123
  have u90 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h61 d bad x6 u32 z)
  have u104 : (¬ (Compatible (w 2) (w 6))) := fun z => h447 d bad z u110
  have u117 : (¬ (Compatible (w 4) (w 6))) := fun z => h408 d bad u90 x1 z x5 x4
  have u25 : (¬ (w 6 = .A)) := fun z => h116 d bad x3 z u104
  have u26 : (¬ (w 6 = .U)) := fun z => h167 d bad u17 z u117
  exact h7 d bad u25 u26 u27 u28

private theorem h740 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (w 12 = .G) → False := by
  intro x0 x1
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad x1 z)
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h49 d bad x0 z)
  have u142 : (Compatible (w 12) (w 13)) := Classical.byContradiction (fun z => h270 d bad x1 x0 z)
  have u161 : (Compatible (w 15) (w 19)) := Classical.byContradiction (fun z => h346 d bad u64 u79 z)
  exact h475 d bad u142 u161

private theorem h741 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 14 = .U) → (w 20 = .U) → (w 13 = .G) → (w 19 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h351 d bad x0 z u163
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h355 d bad x0 x2 z)
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h312 d bad x1 x0 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h363 d bad z u74 u166
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  have u72 : (¬ (w 17 = .G)) := fun z => h370 d bad z x4 u167
  have u71 : (¬ (w 17 = .C)) := fun z => h294 d bad x3 z u148
  exact h18 d bad u69 u70 u71 u72

private theorem h743 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (¬ (w 17 = .G)) → (w 14 = .A) → (w 13 = .G) → False := by
  intro x0 x1 x2 x3
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h311 d bad x2 x0 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h352 d bad x0 z u163
  have u70 : (¬ (w 17 = .U)) := fun z => h364 d bad z u73 u166
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z x1)
  exact h294 d bad x3 u71 u148

private theorem h744 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 20 = .A) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 11 = .G) → (w 1 = .C) → (¬ (w 20 = .G)) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u171 : (¬ (Compatible (w 18) (w 20))) := fun z => h738 d bad z x0 x2 x3 x4 x5 x6 x7 x8
  exact h384 d bad u74 x1 u171

private theorem h745 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .A) → (¬ (Compatible (w 14) (w 20))) → (¬ (w 13 = .U)) → (¬ (w 13 = .A)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 11 = .G) → (w 1 = .C) → (¬ (w 20 = .G)) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad x6 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 x8
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 x8
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z x6
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad x3 x2 u55 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z u56
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h328 d bad z x0 x1
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h658 d bad u58 z x3 x2)
  have u65 : (¬ (w 16 = .A)) := fun z => h744 d bad z x0 x4 x5 x6 x7 x8 x9 x10
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h356 d bad u66 x0 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h743 d bad u66 z u57 u56)
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  exact h370 d bad u72 u79 u167

private theorem h746 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 14) (w 20))) → (¬ (w 13 = .U)) → (¬ (w 13 = .A)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 11 = .G) → (w 1 = .C) → (¬ (w 20 = .G)) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad x5 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 x7
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 x7
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z x5
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad x2 x1 u55 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z u56
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h50 d bad u56 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h745 d bad z x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d bad u81 z u83 x7)
  have u57 : (¬ (w 14 = .A)) := fun z => h327 d bad z u82 x0
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h658 d bad z u57 x2 x1)
  have u65 : (¬ (w 16 = .A)) := fun z => h741 d bad z u58 u82 u56 u79
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad u66 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h352 d bad u66 z u163
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h320 d bad u58 u73 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h364 d bad z u73 u166
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h383 d bad u73 u82 z)
  have u160 : (¬ (Compatible (w 15) (w 17))) := fun z => h498 d bad u155 z
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u72 : (¬ (w 17 = .G)) := fun z => h341 d bad u63 z u160
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad u52 z u145
  exact h18 d bad u69 u70 u71 u72

private theorem h747 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (¬ (w 6 = .C)) → (Compatible (w 9) (w 20)) → (Compatible (w 8) (w 21)) → (w 9 = .A) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u100 : (¬ (Compatible (w 1) (w 9))) := fun z => h445 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u6 : (¬ (w 1 = .U)) := fun z => h100 d bad z x4 u100
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x5 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x5 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x5
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad x0 z u103
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad x0 z
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h124 d bad x0 x4 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h136 d bad z u17 u109
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h736 d bad z u22 x1 u7 x4)
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u15 : (¬ (w 3 = .C)) := fun z => h153 d bad z u36 u113
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u97 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h89 d bad u7 u16 z)
  exact h739 d bad u23 u97 u16 x0 x2 x3 x5

private theorem h749 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (¬ (w 5 = .A)) → (w 6 = .G) → (¬ (w 5 = .C)) → (¬ (w 2 = .U)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u18 : (¬ (w 4 = .U)) := fun z => h135 d bad x0 z u109
  have u11 : (¬ (w 2 = .C)) := fun z => h592 d bad x2 x0 z x1 x3
  have u9 : (¬ (w 2 = .A)) := fun z => h31 d bad z u18
  exact h3 d bad u9 x4 u11 x5

private theorem h750 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .U)) → (¬ (w 3 = .A)) → (¬ (w 2 = .U)) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 1 = .C) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z x7
  have u11 : (¬ (w 2 = .C)) := fun z => h534 d bad z x0 x1
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z x2 u11 u12)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad u9 z)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h176 d bad u18 x8 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h414 d bad x6 x5 z u119 x4 x3
  have u16 : (¬ (w 3 = .G)) := fun z => h89 d bad x7 z u97
  have u15 : (¬ (w 3 = .C)) := fun z => h161 d bad z x9 u115
  exact h4 d bad x1 x0 u15 u16

private theorem h751 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (¬ (w 2 = .U)) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (¬ (w 2 = .G)) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h111 d bad z x0 u103
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h156 d bad x0 x7 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x1 z x6)
  have u107 : (¬ (Compatible (w 2) (w 10))) := fun z => h410 d bad x5 x4 z u114 x3 x2
  exact h129 d bad u11 x8 u107

private theorem h752 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (¬ (w 5 = .C)) → (w 3 = .A) → (¬ (w 2 = .U)) → (w 1 = .C) → (w 9 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z x4
  have u99 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h97 d bad x4 x0 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h749 d bad x2 z x0 x1 x3 u12)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h444 d bad u99 z
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad u21 z)
  exact h212 d bad u30 x5 u128

private theorem h753 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .C)) → (¬ (w 2 = .U)) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 1 = .C) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z x6
  have u14 : (¬ (w 3 = .U)) := fun z => h751 d bad z x1 x2 x3 x4 x5 u12 x7 x8
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h750 d bad u14 z x1 x2 x3 x4 x5 x6 x7 x8)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z x6
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad x6 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h752 d bad z x0 u13 x1 x6 x7
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h586 d bad z u28 u24 x0)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad u27 x8 z)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h197 d bad u27 u36 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h422 d bad x5 x4 u126 z x3 x2
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u30 : (¬ (w 7 = .U)) := fun z => h212 d bad z x7 u128
  have u22 : (¬ (w 5 = .U)) := fun z => h184 d bad z x7 u121
  have u21 : (¬ (w 5 = .A)) := fun z => h35 d bad z u30
  exact h6 d bad u21 u22 x0 u24

private theorem h754 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .U)) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 1 = .C) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z x5
  have u14 : (¬ (w 3 = .U)) := fun z => h751 d bad z x0 x1 x2 x3 x4 u12 x6 x7
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h750 d bad u14 z x0 x1 x2 x3 x4 x5 x6 x7)
  have u18 : (¬ (w 4 = .U)) := fun z => h135 d bad u13 z u109
  have u9 : (¬ (w 2 = .A)) := fun z => h31 d bad z u18
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x0 z u12)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h753 d bad z x0 x1 x2 x3 x4 x5 x6 x7)
  exact h545 d bad u23 u11

private theorem h755 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .C) → (w 3 = .G) → (w 2 = .U) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h181 d bad x0 z u120
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h189 d bad x0 x8 z)
  have u110 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h142 d bad x1 x0 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h193 d bad z u32 u123
  have u125 : (¬ (Compatible (w 6) (w 9))) := fun z => h418 d bad x6 x5 u122 z x4 x3
  have u104 : (¬ (Compatible (w 2) (w 6))) := fun z => h447 d bad z u110
  have u26 : (¬ (w 6 = .U)) := fun z => h200 d bad z x7 u125
  have u25 : (¬ (w 6 = .A)) := fun z => h116 d bad x2 z u104
  exact h7 d bad u25 u26 u27 u28

private theorem h756 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .U)) → (¬ (w 13 = .A)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 11 = .G) → (w 1 = .C) → (¬ (w 20 = .G)) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad x4 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 x6
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 x6
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z x4
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x4 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z x5
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad x5 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad x1 x0 u55 z)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h306 d bad u56 u87 z)
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h746 d bad z x0 x1 x2 x3 x4 x5 x6 x7 x8)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h754 d bad z u157 u151 x2 x3 x5 x7 x8)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad u10 z u103
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad u10 z
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h124 d bad u10 x7 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h136 d bad z u17 u109
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u15 : (¬ (w 3 = .C)) := fun z => h153 d bad z u36 u113
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h755 d bad z u16 u10 u157 u151 x2 x3 x7 x8
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h736 d bad u23 u22 z x5 x7)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad u27 x8 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad u21 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h422 d bad x3 x2 u126 z u151 u157
  exact h212 d bad u30 x7 u128

private theorem h758 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (w 13 = .U) → False := by
  intro x0 x1
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h48 d bad x1 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u159 : (Compatible (w 15) (w 16)) := Classical.byContradiction (fun z => h335 d bad u61 x0 z)
  have u149 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h296 d bad x1 u73 z)
  exact h491 d bad u149 u159

private theorem h759 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .A) → (Compatible (w 7) (w 9)) → (Compatible (w 6) (w 10)) → (w 13 = .U) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 11 = .G) → (w 1 = .C) → (¬ (w 20 = .G)) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u66 : (¬ (w 16 = .U)) := fun z => h758 d bad z x3
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h48 d bad x3 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h308 d bad z u61 u152
  have u57 : (¬ (w 14 = .A)) := fun z => h288 d bad x3 z u147
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad x6 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 x8
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 x8
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z x6
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x6 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h744 d bad z x0 x4 x5 x6 x7 x8 x9 x10
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h300 d bad x3 x0 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u60 : (¬ (w 14 = .G)) := fun z => h326 d bad z u79 u156
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad u68 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad u68 z u163
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h313 d bad u59 u68 z)
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h362 d bad u68 u87 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h366 d bad z u75 u166
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h424 d bad x5 x4 x2 x1 u165 z
  have u69 : (¬ (w 17 = .A)) := fun z => h292 d bad x3 z u148
  have u70 : (¬ (w 17 = .U)) := fun z => h372 d bad z x0 u168
  exact h18 d bad u69 u70 u71 u72

private theorem h760 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .C)) → (¬ (w 5 = .U)) → (w 13 = .U) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 11 = .G) → (w 1 = .C) → (¬ (w 20 = .G)) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h48 d bad x2 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h308 d bad z u61 u152
  have u57 : (¬ (w 14 = .A)) := fun z => h288 d bad x2 z u147
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad x5 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 x7
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 x7
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z x5
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x5 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z x6
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h736 d bad x0 x1 z x6 x8)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z x1 x0 u24)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad u27 x9 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad u21 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h212 d bad u30 x8 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h759 d bad z u128 u126 x2 x3 x4 x5 x6 x7 x8 x9
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d bad u81 z u83 x7)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h347 d bad u61 u82 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h423 d bad x4 x3 u126 u128 z u162
  have u59 : (¬ (w 14 = .C)) := fun z => h274 d bad u52 z u143
  have u60 : (¬ (w 14 = .G)) := fun z => h334 d bad z u87 u158
  exact h15 d bad u57 u58 u59 u60

private theorem h761 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 13 = .U) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 11 = .G) → (w 9 = .A) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u100 : (¬ (Compatible (w 1) (w 9))) := fun z => h445 d bad z
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u66 : (¬ (w 16 = .U)) := fun z => h758 d bad z x1
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h48 d bad x1 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h308 d bad z u61 u152
  have u57 : (¬ (w 14 = .A)) := fun z => h288 d bad x1 z u147
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x6
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad x4 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z x4
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x4 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h100 d bad z x5 u100
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x6 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x6 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x6
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u131 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h226 d bad u36 u87 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad x0 z u103
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad x0 z
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h124 d bad x0 x5 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h136 d bad z u17 u109
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u15 : (¬ (w 3 = .C)) := fun z => h153 d bad z u36 u113
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u97 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h89 d bad u7 u16 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h760 d bad z u22 x1 x2 x3 x4 u7 u84 x5 u44)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h181 d bad u23 z u120
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h189 d bad u23 u44 z)
  have u110 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h142 d bad u16 u23 z)
  have u134 : (¬ (Compatible (w 9) (w 20))) := fun z => h739 d bad u23 u97 u16 x0 z u131 x6
  have u27 : (¬ (w 6 = .C)) := fun z => h193 d bad z u32 u123
  have u104 : (¬ (Compatible (w 2) (w 6))) := fun z => h447 d bad z u110
  have u82 : (¬ (w 20 = .U)) := fun z => h235 d bad x5 z u134
  have u25 : (¬ (w 6 = .A)) := fun z => h116 d bad x0 z u104
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u65 : (¬ (w 16 = .A)) := fun z => h744 d bad z u81 x2 x3 x4 u7 u84 x5 u44
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h300 d bad x1 u81 z)
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h200 d bad u26 x5 z)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad u68 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad u68 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h362 d bad u68 u87 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h326 d bad z u79 u156
  have u72 : (¬ (w 17 = .G)) := fun z => h366 d bad z u75 u166
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h420 d bad x3 x2 u122 u125 u165 z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u70 : (¬ (w 17 = .U)) := fun z => h372 d bad z u81 u168
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h313 d bad u59 u68 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  exact h292 d bad x1 u69 u148

private theorem h762 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (Compatible (w 17) (w 20)) → (Compatible (w 16) (w 21)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 1 = .C) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h111 d bad x0 z u103
  have u13 : (¬ (w 3 = .A)) := fun z => h135 d bad z u18 u109
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h176 d bad u18 x6 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h416 d bad x4 x3 z u119 x2 x1
  have u16 : (¬ (w 3 = .G)) := fun z => h89 d bad x5 z u97
  have u15 : (¬ (w 3 = .C)) := fun z => h161 d bad z x7 u115
  exact h4 d bad u13 u14 u15 u16

private theorem h763 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .A) → (¬ (w 6 = .C)) → (¬ (w 2 = .U)) → (w 13 = .U) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 11 = .G) → (w 1 = .C) → (¬ (w 20 = .G)) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u66 : (¬ (w 16 = .U)) := fun z => h758 d bad z x3
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h48 d bad x3 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h308 d bad z u61 u152
  have u57 : (¬ (w 14 = .A)) := fun z => h288 d bad x3 z u147
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad x6 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 x8
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 x8
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z x6
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x6 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z x7
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z x7
  have u65 : (¬ (w 16 = .A)) := fun z => h744 d bad z x0 x4 x5 x6 x7 x8 x9 x10
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h300 d bad x3 x0 z)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad u68 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad u68 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h362 d bad u68 u87 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h326 d bad z u79 u156
  have u72 : (¬ (w 17 = .G)) := fun z => h366 d bad z u75 u166
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h313 d bad u59 u68 z)
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  have u69 : (¬ (w 17 = .A)) := fun z => h292 d bad x3 z u148
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u168 : (Compatible (w 17) (w 20)) := Classical.byContradiction (fun z => h372 d bad u70 x0 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h762 d bad z u168 u165 x4 x5 x7 x9 x10
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x2 z u12)
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z u11
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h129 d bad u11 x10 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h586 d bad x1 z u24 u23)
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h412 d bad x5 x4 u107 z u165 u168
  have u13 : (¬ (w 3 = .A)) := fun z => h752 d bad u28 u23 z x2 x7 x9
  have u14 : (¬ (w 3 = .U)) := fun z => h156 d bad z x9 u114
  exact h534 d bad u11 u14 u13

private theorem h764 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (¬ (w 2 = .U)) → (w 13 = .U) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 11 = .G) → (w 1 = .C) → (¬ (w 20 = .G)) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h48 d bad x2 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h308 d bad z u61 u152
  have u57 : (¬ (w 14 = .A)) := fun z => h288 d bad x2 z u147
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad x5 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 x7
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 x7
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z x5
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x5 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z x6
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z x6
  have u81 : (¬ (w 20 = .A)) := fun z => h763 d bad z x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d bad u81 z u83 x7)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h347 d bad u61 u82 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u59 : (¬ (w 14 = .C)) := fun z => h274 d bad u52 z u143
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad u57 u58 u59 z)
  have u158 : (Compatible (w 14) (w 21)) := Classical.byContradiction (fun z => h334 d bad u60 u87 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h548 d bad z x8 x9 x6 x3 x4 u158 u162
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x1 z u12)
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z u11
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h129 d bad u11 x9 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h586 d bad x0 z u24 u23)
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h411 d bad x4 x3 u107 z u158 u162
  have u13 : (¬ (w 3 = .A)) := fun z => h752 d bad u28 u23 z x1 x6 x8
  have u14 : (¬ (w 3 = .U)) := fun z => h156 d bad z x8 u114
  exact h534 d bad u11 u14 u13

private theorem h765 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 11 = .G) → (w 9 = .A) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u100 : (¬ (Compatible (w 1) (w 9))) := fun z => h445 d bad z
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u6 : (¬ (w 1 = .U)) := fun z => h100 d bad z x4 u100
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x5 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x5 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x5
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x5
  have u10 : (¬ (w 2 = .U)) := fun z => h761 d bad z x0 x1 x2 x3 x4 x5
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h764 d bad z u10 x0 x1 x2 x3 u7 u84 x4 u44)
  have u32 : (¬ (w 7 = .G)) := fun z => h193 d bad u27 z u123
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h197 d bad u27 u36 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h37 d bad z u32
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h760 d bad u23 z x0 x1 x2 x3 u7 u84 x4 u44)
  exact h184 d bad u22 x4 u121

private theorem h766 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (¬ (w 17 = .U)) → (w 20 = .U) → (Compatible (w 7) (w 9)) → (Compatible (w 6) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 21 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad x0 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h362 d bad x0 x7 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h366 d bad z u75 u166
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h424 d bad x6 x5 x4 x3 u165 z
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z x1 u71 u72)
  exact h371 d bad u69 x2 u168

private theorem h767 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .U) → (w 6 = .C) → (w 13 = .A) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .G) → (w 21 = .C) → (w 8 = .G) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h197 d bad x1 x7 z)
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u22 : (¬ (w 5 = .U)) := fun z => h184 d bad z x8 u121
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h689 d bad x1 u22 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad u21 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h212 d bad u30 x8 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad x1 x9 z)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x2 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u65 : (¬ (w 16 = .A)) := fun z => h619 d bad x2 z
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x2 z u147
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z x5
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad x5 z)
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h299 d bad x2 x0 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u60 : (¬ (w 14 = .G)) := fun z => h326 d bad z u79 u156
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u70 : (¬ (w 17 = .U)) := fun z => h626 d bad z u67 u59 x2
  have u68 : (¬ (w 16 = .G)) := fun z => h766 d bad z u70 x0 u128 u126 x3 x4 x6
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad u66 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h352 d bad u66 z u163
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h383 d bad u73 x0 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h733 d bad x1 u171 z x3 x4 x7 x8 x9
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad x5 z u145
  have u72 : (¬ (w 17 = .G)) := fun z => h378 d bad z x6 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h768 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 13 = .A) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 11 = .G) → (w 8 = .G) → (¬ (w 20 = .G)) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x1 z u147
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad x4 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 x6
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 x6
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z x4
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x4 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad x0 x8 z)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h197 d bad x0 x5 z)
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u22 : (¬ (w 5 = .U)) := fun z => h184 d bad z x7 u121
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h689 d bad x0 u22 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad u21 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h212 d bad u30 x7 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h767 d bad z x0 x1 x2 x3 u52 u87 x5 x7 x8
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 x6)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h348 d bad u62 u81 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h423 d bad x3 x2 u126 u128 z u162
  have u59 : (¬ (w 14 = .C)) := fun z => h274 d bad u52 z u143
  have u60 : (¬ (w 14 = .G)) := fun z => h334 d bad z u87 u158
  exact h15 d bad u57 u58 u59 u60

private theorem h769 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 15) (w 20)) → (¬ (w 2 = .U)) → (¬ (w 6 = .C)) → (¬ (w 14 = .A)) → (¬ (w 14 = .U)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .G) → (w 21 = .C) → (w 1 = .C) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z x9
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z x9
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z x0
  have u59 : (¬ (w 14 = .C)) := fun z => h274 d bad x7 z u143
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad x3 x4 u59 z)
  have u158 : (Compatible (w 14) (w 21)) := Classical.byContradiction (fun z => h334 d bad u60 x8 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h548 d bad z x10 x11 x9 x5 x6 u158 x0
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x1 z u12)
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z u11
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h129 d bad u11 x11 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h586 d bad x2 z u24 u23)
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h411 d bad x6 x5 u107 z u158 x0
  have u13 : (¬ (w 3 = .A)) := fun z => h752 d bad u28 u23 z x1 x9 x10
  have u14 : (¬ (w 3 = .U)) := fun z => h156 d bad z x10 u114
  exact h534 d bad u11 u14 u13

private theorem h770 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (w 2 = .A) → (¬ (w 17 = .U)) → (w 20 = .U) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .G) → (w 21 = .C) → (w 1 = .C) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h352 d bad x0 z u163
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h383 d bad u73 x3 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h735 d bad x1 u171 z x4 x5 x8 x9 x10
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad x6 z u145
  have u72 : (¬ (w 17 = .G)) := fun z => h378 d bad z x7 u169
  exact h18 d bad u69 x2 u71 u72

private theorem h771 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (¬ (w 17 = .U)) → (w 20 = .U) → (¬ (w 16 = .A)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .G) → (w 21 = .C) → (w 1 = .C) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z x6
  have u66 : (¬ (w 16 = .U)) := fun z => h770 d bad z x0 x1 x2 x4 x5 x6 x7 x8 x9 x10
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad x3 u66 u67 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad u68 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad u68 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h362 d bad u68 x7 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h366 d bad z u75 u166
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h762 d bad x0 z u165 x4 x5 x8 x9 x10
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z x1 u71 u72)
  exact h371 d bad u69 x2 u168

private theorem h772 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (Compatible (w 3) (w 9)) → (Compatible (w 2) (w 10)) → (¬ (w 17 = .U)) → (w 20 = .U) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 21 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad x0 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h362 d bad x0 x7 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h366 d bad z u75 u166
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h412 d bad x6 x5 x2 x1 u165 z
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z x3 u71 u72)
  exact h371 d bad u69 x4 u168

private theorem h773 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 3) (w 9)) → (Compatible (w 2) (w 10)) → (¬ (w 17 = .U)) → (w 20 = .U) → (¬ (w 16 = .A)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .G) → (w 21 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z x7
  have u68 : (¬ (w 16 = .G)) := fun z => h772 d bad z x0 x1 x2 x3 x5 x6 x8
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad x4 z u67 u68)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad u66 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h352 d bad u66 z u163
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h383 d bad u73 x3 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h413 d bad x6 x5 x1 x0 z u171
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad x7 z u145
  have u72 : (¬ (w 17 = .G)) := fun z => h378 d bad z x8 u169
  exact h18 d bad u69 x2 u71 u72

private theorem h774 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .U)) → (w 13 = .A) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 11 = .G) → (w 1 = .C) → (¬ (w 20 = .G)) → (w 9 = .A) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad x5 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h768 d bad z x1 x2 x3 x4 u36 x6 x7 x8
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u65 : (¬ (w 16 = .A)) := fun z => h619 d bad x1 z
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x1 z u147
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad x4 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 x6
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 x6
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z x4
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x4 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z x5
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z x5
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h769 d bad z x0 u27 u57 u58 x2 x3 u52 u87 x5 x7 x8
  have u81 : (¬ (w 20 = .A)) := fun z => h348 d bad u62 z u162
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d bad u81 z u83 x6)
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h299 d bad x1 u82 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u60 : (¬ (w 14 = .G)) := fun z => h326 d bad z u79 u156
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u70 : (¬ (w 17 = .U)) := fun z => h626 d bad z u67 u59 x1
  have u9 : (¬ (w 2 = .A)) := fun z => h771 d bad z u70 u82 u65 x2 x3 u52 u87 x5 x7 x8
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x0 z u12)
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h129 d bad u11 x8 z)
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h773 d bad z u107 u70 u82 u65 x2 x3 u52 u87
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z u11
  have u14 : (¬ (w 3 = .U)) := fun z => h156 d bad z x7 u114
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h586 d bad u27 z u24 u23)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h534 d bad u11 u14 z)
  exact h752 d bad u28 u23 u13 x0 x5 x7

private theorem h775 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 11 = .G) → (w 9 = .A) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u100 : (¬ (Compatible (w 1) (w 9))) := fun z => h445 d bad z
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x4
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad x2 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z x2
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x2 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h100 d bad z x3 u100
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x4 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x4 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x4
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u131 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h226 d bad u36 u87 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h765 d bad z x0 x1 x2 x3 x4
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h756 d bad u54 z x0 x1 x2 u7 u84 x3 u44)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad u53 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad u53 z u147
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u27 : (¬ (w 6 = .C)) := fun z => h768 d bad z u53 x0 x1 x2 u36 u84 x3 u44
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h774 d bad z u53 x0 x1 x2 u7 u84 x3 u44)
  have u134 : (¬ (Compatible (w 9) (w 20))) := fun z => h747 d bad u10 u27 z u131 x3 x4
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad u10 z
  have u82 : (¬ (w 20 = .U)) := fun z => h235 d bad x3 z u134
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h736 d bad z u22 u27 u7 x3)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u28 : (¬ (w 6 = .G)) := fun z => h181 d bad u23 z u120
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h189 d bad u23 u44 z)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h348 d bad u62 u81 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u59 : (¬ (w 14 = .C)) := fun z => h274 d bad u52 z u143
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad u57 u58 u59 z)
  have u158 : (Compatible (w 14) (w 21)) := Classical.byContradiction (fun z => h334 d bad u60 u87 z)
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h551 d bad u44 u23 u28 u7 u40 z x0 x1 u158 u162)
  exact h419 d bad x1 x0 u122 u125 u158 u162

private theorem h776 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (w 9 = .A) → (w 0 = .C) → False := by
  intro x0 x1 x2
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u100 : (¬ (Compatible (w 1) (w 9))) := fun z => h445 d bad z
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u6 : (¬ (w 1 = .U)) := fun z => h100 d bad z x1 u100
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x2 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x2
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x2
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad x0 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z x0
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 x0 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x2 u52 z)
  exact h775 d bad u101 u92 x0 x1 x2

private theorem h777 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .A) → (¬ (w 0 = .G)) → (¬ (w 0 = .A)) → False := by
  intro x0 x1 x2
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u38 : (¬ (w 9 = .U)) := fun z => h228 d bad z x0 u132
  have u2 : (¬ (w 0 = .U)) := fun z => h717 d bad z x0 x1
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad x2 u2 z x1)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad u3 z u91
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad u3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad u3 z
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u48 : (¬ (w 11 = .G)) := fun z => h776 d bad z u37 u3
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u136 : (Compatible (w 10) (w 11)) := Classical.byContradiction (fun z => h246 d bad u44 u47 z)
  have u95 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h81 d bad u3 u88 z)
  exact h431 d bad u95 u136

private theorem h778 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (w 0 = .C) → False := by
  intro x0 x1
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x1 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x0 z)
  have u136 : (Compatible (w 10) (w 11)) := Classical.byContradiction (fun z => h246 d bad u44 x0 z)
  have u95 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h81 d bad x1 u88 z)
  exact h431 d bad u95 u136

private theorem h779 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (w 2 = .U) → (¬ (w 17 = .U)) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x4 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad x1 z u103
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x1 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h136 d bad z u17 u109
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x4
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x4 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x4 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x4
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x4
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h175 d bad u17 u38 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u16 : (¬ (w 3 = .G)) := fun z => h89 d bad u7 z u97
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h161 d bad u15 u44 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x4
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x4 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h352 d bad x0 z u163
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h383 d bad u73 x3 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h417 d bad u92 u101 u115 u119 z u171
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad u52 z u145
  have u72 : (¬ (w 17 = .G)) := fun z => h378 d bad z u87 u169
  exact h18 d bad u69 x2 u71 u72

private theorem h780 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 13 = .A) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x3
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x1 z u147
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h299 d bad x1 x2 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u60 : (¬ (w 14 = .G)) := fun z => h326 d bad z u79 u156
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u70 : (¬ (w 17 = .U)) := fun z => h626 d bad z u67 u59 x1
  have u65 : (¬ (w 16 = .A)) := fun z => h619 d bad x1 z
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x3
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x3 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x3 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad x0 z u103
  have u14 : (¬ (w 3 = .U)) := fun z => h136 d bad z u17 u109
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h175 d bad u17 u38 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u16 : (¬ (w 3 = .G)) := fun z => h89 d bad u7 z u97
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h161 d bad u15 u44 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h779 d bad z x0 u70 x2 x3
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad u68 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad u68 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h362 d bad u68 u87 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h366 d bad z u75 u166
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h416 d bad u92 u101 u115 u119 u165 z
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  exact h371 d bad u69 x2 u168

private theorem h781 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 16 = .G) → (w 13 = .A) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h780 d bad z x2 x3 x4
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x4
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x4 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x4
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x2 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x2 z u147
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h299 d bad x2 x3 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u60 : (¬ (w 14 = .G)) := fun z => h326 d bad z u79 u156
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u70 : (¬ (w 17 = .U)) := fun z => h626 d bad z u67 u59 x2
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x4
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x4 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x4 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x4
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x4 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h135 d bad x0 z u109
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h155 d bad x0 u38 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h31 d bad z u18
  have u107 : (¬ (Compatible (w 2) (w 10))) := fun z => h772 d bad x1 u114 z u70 x3 u101 u92 u87
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  exact h129 d bad u11 u44 u107

private theorem h782 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (w 2 = .C) → (w 3 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z x1
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x3
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x3 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u99 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h97 d bad u7 x0 z)
  have u104 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h117 d bad x1 x0 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h444 d bad u99 z
  have u110 : (¬ (Compatible (w 3) (w 5))) := fun z => h447 d bad u104 z
  have u29 : (¬ (w 7 = .A)) := fun z => h211 d bad z u38 u128
  have u21 : (¬ (w 5 = .A)) := fun z => h140 d bad x2 z u110
  have u22 : (¬ (w 5 = .U)) := fun z => h36 d bad z u29
  exact h6 d bad u21 u22 u23 u24

private theorem h783 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 16 = .G) → (w 13 = .A) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h780 d bad z x2 x3 x4
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x4
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x4 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x4
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x2 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x2 z u147
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h299 d bad x2 x3 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u60 : (¬ (w 14 = .G)) := fun z => h326 d bad z u79 u156
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u70 : (¬ (w 17 = .U)) := fun z => h626 d bad z u67 u59 x2
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x4
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x4 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x4 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x4
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x4 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h111 d bad z x0 u103
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z u11
  have u28 : (¬ (w 6 = .G)) := fun z => h782 d bad z u11 x0 x4
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h586 d bad z u28 u24 u23)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad u27 u44 z)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h197 d bad u27 u36 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h766 d bad x1 u70 x3 z u126 u101 u92 u87
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u29 : (¬ (w 7 = .A)) := fun z => h211 d bad z u38 u128
  have u21 : (¬ (w 5 = .A)) := fun z => h183 d bad z u38 u121
  have u22 : (¬ (w 5 = .U)) := fun z => h36 d bad z u29
  exact h6 d bad u21 u22 u23 u24

private theorem h784 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (¬ (w 5 = .A)) → (w 16 = .G) → (¬ (w 17 = .U)) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x5 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x5
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x5
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x5 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x5 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x5
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x5
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x5 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad x0 u44 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h689 d bad x0 z x1)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h766 d bad x2 x3 x4 z u126 u101 u92 u87
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad u22 z)
  exact h211 d bad u29 u38 u128

private theorem h785 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (¬ (w 6 = .C)) → (w 0 = .C) → False := by
  intro x0 x1 x2
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x2
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x2 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h572 d bad x0 z x1)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h211 d bad u29 u38 z)
  have u99 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h97 d bad u7 u28 z)
  exact h444 d bad u99 u128

private theorem h786 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (w 13 = .A) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h780 d bad z x1 x2 x3
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x3
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x1 z u147
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h299 d bad x1 x2 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u60 : (¬ (w 14 = .G)) := fun z => h326 d bad z u79 u156
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u70 : (¬ (w 17 = .U)) := fun z => h626 d bad z u67 u59 x1
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x3
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x3 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x3 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h354 d bad x0 z u163
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h362 d bad x0 u87 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h366 d bad z u75 u166
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u168 : (Compatible (w 17) (w 20)) := Classical.byContradiction (fun z => h371 d bad u69 x2 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h781 d bad z x0 x1 x2 x3
  have u14 : (¬ (w 3 = .U)) := fun z => h783 d bad z x0 x1 x2 x3
  have u11 : (¬ (w 2 = .C)) := fun z => h534 d bad z u14 u13
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad u9 z
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h123 d bad u9 u38 z)
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u15 : (¬ (w 3 = .C)) := fun z => h153 d bad z u36 u113
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h784 d bad z u21 x0 u70 x2 x3
  have u22 : (¬ (w 5 = .U)) := fun z => h785 d bad z u27 x3
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h189 d bad u23 u44 z)
  have u110 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h142 d bad u16 u23 z)
  have u125 : (¬ (Compatible (w 6) (w 9))) := fun z => h420 d bad u92 u101 u122 z u165 u168
  have u104 : (¬ (Compatible (w 2) (w 6))) := fun z => h447 d bad z u110
  have u25 : (¬ (w 6 = .A)) := fun z => h199 d bad z u38 u125
  have u26 : (¬ (w 6 = .U)) := fun z => h115 d bad u9 z u104
  exact h7 d bad u25 u26 u27 u28

private theorem h787 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .A)) → (¬ (w 6 = .C)) → (Compatible (w 17) (w 21)) → (Compatible (w 18) (w 20)) → (¬ (w 2 = .U)) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h785 d bad z x1 x5
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x5 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x5
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x5
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x5 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x5 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x5
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x5
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x5 u52 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad x0 u22 z u24)
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 x0
  have u11 : (¬ (w 2 = .C)) := fun z => h545 d bad u23 z
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h189 d bad u23 u44 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z x4 u11 u12)
  have u125 : (¬ (Compatible (w 6) (w 9))) := fun z => h421 d bad u92 u101 u122 z x2 x3
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h111 d bad u9 z u103
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h123 d bad u9 u38 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h199 d bad z u38 u125
  have u13 : (¬ (w 3 = .A)) := fun z => h135 d bad z u18 u109
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x1 u28)
  have u15 : (¬ (w 3 = .C)) := fun z => h153 d bad z u36 u113
  have u104 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h115 d bad u9 u26 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u110 : (¬ (Compatible (w 3) (w 5))) := fun z => h447 d bad u104 z
  exact h142 d bad u16 u23 u110

private theorem h788 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (w 13 = .A) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x3
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x1 z u147
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h299 d bad x1 x2 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u60 : (¬ (w 14 = .G)) := fun z => h326 d bad z u79 u156
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u70 : (¬ (w 17 = .U)) := fun z => h626 d bad z u67 u59 x1
  have u65 : (¬ (w 16 = .A)) := fun z => h619 d bad x1 z
  have u68 : (¬ (w 16 = .G)) := fun z => h786 d bad z x1 x2 x3
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u69 : (¬ (w 17 = .A)) := fun z => h352 d bad u66 z u163
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad u66 z)
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h383 d bad u73 x2 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad u52 z u145
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad u69 u70 u71 z)
  have u169 : (Compatible (w 17) (w 21)) := Classical.byContradiction (fun z => h378 d bad u72 u87 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h780 d bad z x1 x2 x3
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x3
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x3 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x3 u52 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h787 d bad z x0 u169 u171 u10 x3)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad u21 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h179 d bad u21 z u120
  have u9 : (¬ (w 2 = .A)) := fun z => h538 d bad z u21
  have u25 : (¬ (w 6 = .A)) := fun z => h191 d bad z u30 u123
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 x0 z)
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h129 d bad u11 u44 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h782 d bad u28 u11 z x3
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h773 d bad z u107 u70 x2 u65 u101 u92 u52 u87
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h534 d bad u11 u14 z)
  exact h155 d bad u13 u38 u114

private theorem h789 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x2
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x2 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x2
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x2 u52 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h287 d bad x0 z u147
  have u65 : (¬ (w 16 = .A)) := fun z => h619 d bad x0 z
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h299 d bad x0 x1 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h307 d bad z u62 u152
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u60 : (¬ (w 14 = .G)) := fun z => h326 d bad z u79 u156
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u70 : (¬ (w 17 = .U)) := fun z => h626 d bad z u67 u59 x0
  have u68 : (¬ (w 16 = .G)) := fun z => h786 d bad z x0 x1 x2
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad u66 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h352 d bad u66 z u163
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h383 d bad u73 x1 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad u52 z u145
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad u69 u70 u71 z)
  have u169 : (Compatible (w 17) (w 21)) := Classical.byContradiction (fun z => h378 d bad u72 u87 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h788 d bad z x0 x1 x2)
  have u32 : (¬ (w 7 = .G)) := fun z => h193 d bad u27 z u123
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad u27 u44 z)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h197 d bad u27 u36 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h37 d bad z u32
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h425 d bad u92 u101 u126 z u169 u171
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u29 : (¬ (w 7 = .A)) := fun z => h211 d bad z u38 u128
  have u21 : (¬ (w 5 = .A)) := fun z => h183 d bad z u38 u121
  have u22 : (¬ (w 5 = .U)) := fun z => h36 d bad z u29
  exact h6 d bad u21 u22 u23 u24

private theorem h790 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 17 = .U)) → (Compatible (w 18) (w 20)) → (w 6 = .C) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x4 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x4
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x4 z u91
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x4 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x4
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u32 : (¬ (w 7 = .G)) := fun z => h193 d bad x2 z u123
  have u23 : (¬ (w 5 = .C)) := fun z => h37 d bad z u32
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x4
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h197 d bad x2 u36 z)
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u21 : (¬ (w 5 = .A)) := fun z => h183 d bad z u38 u121
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad u22 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h211 d bad u29 u38 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad x2 u44 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x4
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x4 u52 z)
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h425 d bad u92 u101 u126 u128 z x1
  have u72 : (¬ (w 17 = .G)) := fun z => h378 d bad z u87 u169
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z x1
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad u52 z u145
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u68 : (¬ (w 16 = .G)) := fun z => h784 d bad x2 u21 z x0 x3 x4
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z x0 u71 u72)
  have u66 : (¬ (w 16 = .U)) := fun z => h352 d bad z u69 u163
  have u74 : (¬ (w 18 = .U)) := fun z => h363 d bad u69 z u166
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z u66 u67 u68)
  exact h51 d bad u65 u74

private theorem h791 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (w 6 = .C) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x3 z u91
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u32 : (¬ (w 7 = .G)) := fun z => h193 d bad x1 z u123
  have u23 : (¬ (w 5 = .C)) := fun z => h37 d bad z u32
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x3
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h197 d bad x1 u36 z)
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u21 : (¬ (w 5 = .A)) := fun z => h183 d bad z u38 u121
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad u22 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h211 d bad u29 u38 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad x1 u44 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x3
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x3 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h288 d bad x0 z u147
  have u58 : (¬ (w 14 = .U)) := fun z => h308 d bad z u61 u152
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h347 d bad u61 x2 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h423 d bad u92 u101 u126 u128 z u162
  have u59 : (¬ (w 14 = .C)) := fun z => h274 d bad u52 z u143
  have u60 : (¬ (w 14 = .G)) := fun z => h334 d bad z u87 u158
  exact h15 d bad u57 u58 u59 u60

private theorem h792 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u53 : (¬ (w 13 = .A)) := fun z => h789 d bad z x1 x2
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x2
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x2 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x2
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x2 u52 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h193 d bad x0 z u123
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad x0 u44 z)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h197 d bad x0 u36 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h37 d bad z u32
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u21 : (¬ (w 5 = .A)) := fun z => h183 d bad z u38 u121
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad u22 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h211 d bad u29 u38 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h791 d bad z x0 x1 x2
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z u56
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h306 d bad u56 u87 z)
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h422 d bad u92 u101 u126 u128 u151 z
  have u57 : (¬ (w 14 = .A)) := fun z => h327 d bad z x1 u157
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h658 d bad z u57 u53 u54)
  have u65 : (¬ (w 16 = .A)) := fun z => h741 d bad z u58 x1 u56 u79
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad u66 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h364 d bad z u73 u166
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h383 d bad u73 x1 z)
  exact h790 d bad u70 u171 x0 x1 x2

private theorem h799 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 6 = .U) → (w 5 = .C) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x3
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x3 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h111 d bad x0 z u103
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h123 d bad x0 u38 z)
  have u104 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h115 d bad x0 x1 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h135 d bad z u18 u109
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u110 : (¬ (Compatible (w 3) (w 5))) := fun z => h447 d bad u104 z
  have u15 : (¬ (w 3 = .C)) := fun z => h153 d bad z u36 u113
  have u16 : (¬ (w 3 = .G)) := fun z => h142 d bad z x2 u110
  exact h4 d bad u13 u14 u15 u16

private theorem h800 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (¬ (w 6 = .G)) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h792 d bad z x2 x3
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x3
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x3 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h586 d bad u27 x1 u24 z)
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h189 d bad u23 u44 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h545 d bad u23 z
  have u53 : (¬ (w 13 = .A)) := fun z => h789 d bad z x2 x3
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x3
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x3 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h288 d bad z x0 u147
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h327 d bad x0 x2 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h306 d bad u56 u87 z)
  have u125 : (¬ (Compatible (w 6) (w 9))) := fun z => h418 d bad u92 u101 u122 z u151 u157
  have u25 : (¬ (w 6 = .A)) := fun z => h199 d bad z u38 u125
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 x1)
  have u9 : (¬ (w 2 = .A)) := fun z => h799 d bad z u26 u23 x3
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h112 d bad u10 z u103
  have u14 : (¬ (w 3 = .U)) := fun z => h136 d bad z u17 u109
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h175 d bad u17 u38 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h414 d bad u92 u101 z u119 u151 u157
  have u16 : (¬ (w 3 = .G)) := fun z => h89 d bad u7 z u97
  have u15 : (¬ (w 3 = .C)) := fun z => h161 d bad z u44 u115
  exact h4 d bad u13 u14 u15 u16

private theorem h801 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (w 2 = .U) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h779 d bad x0 x1 z x2 x3)
  exact h364 d bad u70 u73 u166

private theorem h802 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .A) → (w 2 = .U) → (¬ (w 14 = .A)) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x4 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x4
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x4
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x4 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x4 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x4
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x4
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x4 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h308 d bad z x0 u152
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h347 d bad x0 x3 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h550 d bad x1 u38 u44 u7 u101 u92 z u162
  have u59 : (¬ (w 14 = .C)) := fun z => h274 d bad u52 z u143
  have u60 : (¬ (w 14 = .G)) := fun z => h334 d bad z u87 u158
  exact h15 d bad x2 u58 u59 u60

private theorem h803 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (¬ (w 14 = .A)) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u53 : (¬ (w 13 = .A)) := fun z => h789 d bad z x2 x3
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x3
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h801 d bad z x0 x2 x3
  have u61 : (¬ (w 15 = .A)) := fun z => h802 d bad z x0 x1 x2 x3
  have u54 : (¬ (w 13 = .U)) := fun z => h48 d bad z u61
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h658 d bad z x1 u53 u54)
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z u56
  have u65 : (¬ (w 16 = .A)) := fun z => h741 d bad z u58 x2 u56 u79
  exact h17 d bad u65 u66 u67 u68

private theorem h804 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (¬ (w 6 = .G)) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x3
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h229 d bad z u44 u132
  have u40 : (¬ (w 9 = .G)) := fun z => h65 d bad x3 z u91
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u27 : (¬ (w 6 = .C)) := fun z => h792 d bad z x2 x3
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h586 d bad u27 x1 u24 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h545 d bad u23 z
  have u57 : (¬ (w 14 = .A)) := fun z => h800 d bad z x1 x2 x3
  have u10 : (¬ (w 2 = .U)) := fun z => h803 d bad z u57 x2 x3
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad u9 z
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x3
  have u83 : (¬ (w 20 = .C)) := fun z => h266 d bad u48 z u141
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h352 d bad x0 z u163
  have u70 : (¬ (w 17 = .U)) := fun z => h364 d bad z u73 u166
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h383 d bad u73 x2 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h787 d bad u21 u27 z u171 u10 x3
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad u52 z u145
  have u72 : (¬ (w 17 = .G)) := fun z => h378 d bad z u87 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h807 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 9 = .U) → False := by
  intro x0 x1
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  exact h63 d bad x0 x1 u91

private theorem h809 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 9 = .G) → False := by
  intro x0 x1
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  exact h65 d bad x0 x1 u91

private theorem h810 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 9 = .C) → False := by
  intro x0 x1
  have u91 : (¬ (Compatible (w 0) (w 9))) := fun z => h409 d bad z
  exact h66 d bad x0 x1 u91

private theorem h812 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 9 = .A) → False := by
  intro x0 x1
  have u100 : (¬ (Compatible (w 1) (w 9))) := fun z => h445 d bad z
  exact h100 d bad x0 x1 u100

private theorem h815 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 3 = .U) → False := by
  intro x0 x1
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  exact h111 d bad x0 x1 u103

private theorem h816 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 3 = .A) → False := by
  intro x0 x1
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  exact h112 d bad x0 x1 u103

private theorem h818 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 3 = .C) → False := by
  intro x0 x1
  have u103 : (¬ (Compatible (w 2) (w 3))) := fun z => h446 d bad z
  exact h114 d bad x0 x1 u103

private theorem h819 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 4 = .U) → False := by
  intro x0 x1
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  exact h135 d bad x0 x1 u109

private theorem h820 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 4 = .A) → False := by
  intro x0 x1
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  exact h136 d bad x0 x1 u109

private theorem h822 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (w 4 = .C) → False := by
  intro x0 x1
  have u109 : (¬ (Compatible (w 3) (w 4))) := fun z => h455 d bad z
  exact h138 d bad x0 x1 u109

private theorem h823 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .A) → (w 6 = .U) → False := by
  intro x0 x1
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  exact h179 d bad x0 x1 u120

private theorem h824 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (w 6 = .A) → False := by
  intro x0 x1
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  exact h180 d bad x0 x1 u120

private theorem h826 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .G) → (w 6 = .C) → False := by
  intro x0 x1
  have u120 : (¬ (Compatible (w 5) (w 6))) := fun z => h460 d bad z
  exact h182 d bad x0 x1 u120

private theorem h827 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .A) → (w 7 = .U) → False := by
  intro x0 x1
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  exact h191 d bad x0 x1 u123

private theorem h829 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 7 = .G) → False := by
  intro x0 x1
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  exact h193 d bad x0 x1 u123

private theorem h830 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (w 7 = .C) → False := by
  intro x0 x1
  have u123 : (¬ (Compatible (w 6) (w 7))) := fun z => h463 d bad z
  exact h194 d bad x0 x1 u123

private theorem h831 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .A) → (w 9 = .U) → False := by
  intro x0 x1
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h465 d bad z
  exact h215 d bad x0 x1 u129

private theorem h837 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .C) → (w 10 = .G) → False := by
  intro x0 x1
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  exact h229 d bad x0 x1 u132

private theorem h838 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .G) → (w 10 = .C) → False := by
  intro x0 x1
  have u132 : (¬ (Compatible (w 9) (w 10))) := fun z => h466 d bad z
  exact h230 d bad x0 x1 u132

private theorem h839 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .A) → (w 20 = .U) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  exact h263 d bad x0 x1 u141

private theorem h840 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .U) → (w 20 = .A) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  exact h264 d bad x0 x1 u141

private theorem h841 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (w 20 = .G) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  exact h265 d bad x0 x1 u141

private theorem h842 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (w 20 = .C) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 11) (w 20))) := fun z => h472 d bad z
  exact h266 d bad x0 x1 u141

private theorem h844 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 20 = .A) → False := by
  intro x0 x1
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  exact h284 d bad x0 x1 u146

private theorem h845 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 20 = .G) → False := by
  intro x0 x1
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  exact h285 d bad x0 x1 u146

private theorem h846 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 20 = .C) → False := by
  intro x0 x1
  have u146 : (¬ (Compatible (w 12) (w 20))) := fun z => h485 d bad z
  exact h286 d bad x0 x1 u146

private theorem h847 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 14 = .U) → False := by
  intro x0 x1
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  exact h287 d bad x0 x1 u147

private theorem h848 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (w 14 = .A) → False := by
  intro x0 x1
  have u147 : (¬ (Compatible (w 13) (w 14))) := fun z => h486 d bad z
  exact h288 d bad x0 x1 u147

private theorem h851 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (w 15 = .U) → False := by
  intro x0 x1
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  exact h307 d bad x0 x1 u152

private theorem h852 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 15 = .A) → False := by
  intro x0 x1
  have u152 : (¬ (Compatible (w 14) (w 15))) := fun z => h495 d bad z
  exact h308 d bad x0 x1 u152

private theorem h855 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 17 = .U) → False := by
  intro x0 x1
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  exact h351 d bad x0 x1 u163

private theorem h856 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (w 17 = .A) → False := by
  intro x0 x1
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  exact h352 d bad x0 x1 u163

private theorem h857 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (w 17 = .G) → False := by
  intro x0 x1
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  exact h353 d bad x0 x1 u163

private theorem h858 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (w 17 = .C) → False := by
  intro x0 x1
  have u163 : (¬ (Compatible (w 16) (w 17))) := fun z => h500 d bad z
  exact h354 d bad x0 x1 u163

private theorem h859 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .A) → (w 18 = .U) → False := by
  intro x0 x1
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  exact h363 d bad x0 x1 u166

private theorem h860 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (w 18 = .A) → False := by
  intro x0 x1
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  exact h364 d bad x0 x1 u166

private theorem h861 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (w 18 = .G) → False := by
  intro x0 x1
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  exact h365 d bad x0 x1 u166

private theorem h862 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (w 18 = .C) → False := by
  intro x0 x1
  have u166 : (¬ (Compatible (w 17) (w 18))) := fun z => h503 d bad z
  exact h366 d bad x0 x1 u166

private theorem h864 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .U) → (w 20 = .A) → False := by
  intro x0 x1
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  exact h388 d bad x0 x1 u172

private theorem h865 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .C) → (w 20 = .G) → False := by
  intro x0 x1
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  exact h389 d bad x0 x1 u172

private theorem h866 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .G) → (w 20 = .C) → False := by
  intro x0 x1
  have u172 : (¬ (Compatible (w 19) (w 20))) := fun z => h505 d bad z
  exact h390 d bad x0 x1 u172

private theorem h867 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .A) → (w 21 = .U) → False := by
  intro x0 x1
  have u174 : (¬ (Compatible (w 20) (w 21))) := fun z => h506 d bad z
  exact h395 d bad x0 x1 u174

private theorem h868 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .U) → (w 21 = .A) → False := by
  intro x0 x1
  have u174 : (¬ (Compatible (w 20) (w 21))) := fun z => h506 d bad z
  exact h396 d bad x0 x1 u174

private theorem h869 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .C) → (w 21 = .G) → False := by
  intro x0 x1
  have u174 : (¬ (Compatible (w 20) (w 21))) := fun z => h506 d bad z
  exact h397 d bad x0 x1 u174

private theorem h871 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .U)) → (¬ (w 16 = .U)) → (¬ (w 14 = .A)) → (¬ (w 13 = .A)) → (w 20 = .U) → (w 12 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z x5
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z x5
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad x5 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad x3 x0 u55 z)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h658 d bad z x2 x3 x0)
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z u56
  have u65 : (¬ (w 16 = .A)) := fun z => h741 d bad z u58 x4 u56 u79
  exact h17 d bad u65 x1 u67 u68

private theorem h872 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2
  have u27 : (¬ (w 6 = .C)) := fun z => h792 d bad z x1 x2
  have u53 : (¬ (w 13 = .A)) := fun z => h789 d bad z x1 x2
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x2
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x2 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x2
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x2 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h586 d bad u27 x0 u24 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h800 d bad z x0 x1 x2
  have u66 : (¬ (w 16 = .U)) := fun z => h804 d bad z x0 x1 x2
  have u11 : (¬ (w 2 = .C)) := fun z => h545 d bad u23 z
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h189 d bad u23 u44 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h803 d bad z u57 x1 x2
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u26 : (¬ (w 6 = .U)) := fun z => h799 d bad u9 z u23 x2
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 x0)
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h199 d bad u25 u38 z)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h871 d bad z u66 u57 u53 x1 u52)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h48 d bad u54 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h852 d bad z u61
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h347 d bad u61 x1 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h419 d bad u92 u101 u122 u125 z u162
  have u59 : (¬ (w 14 = .C)) := fun z => h274 d bad u52 z u143
  have u60 : (¬ (w 14 = .G)) := fun z => h334 d bad z u87 u158
  exact h15 d bad u57 u58 u59 u60

private theorem h873 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .A) → (¬ (w 14 = .A)) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x3 z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x3
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u27 : (¬ (w 6 = .C)) := fun z => h792 d bad z x2 x3
  have u22 : (¬ (w 5 = .U)) := fun z => h785 d bad z u27 x3
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h872 d bad z x2 x3)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h654 d bad u28 u22 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h538 d bad z u21
  have u10 : (¬ (w 2 = .U)) := fun z => h803 d bad z x1 x2 x3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u14 : (¬ (w 3 = .U)) := fun z => h782 d bad u28 u11 z x3
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h534 d bad u11 u14 z)
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h155 d bad u13 u38 z)
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h129 d bad u11 u44 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x3
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x3 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h852 d bad z x0
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h347 d bad x0 x2 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h411 d bad u92 u101 u107 u114 z u162
  have u59 : (¬ (w 14 = .C)) := fun z => h274 d bad u52 z u143
  have u60 : (¬ (w 14 = .G)) := fun z => h334 d bad z u87 u158
  exact h15 d bad x1 u58 u59 u60

private theorem h874 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .A)) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2
  have u27 : (¬ (w 6 = .C)) := fun z => h792 d bad z x1 x2
  have u22 : (¬ (w 5 = .U)) := fun z => h785 d bad z u27 x2
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h872 d bad z x1 x2)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h654 d bad u28 u22 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h538 d bad z u21
  have u53 : (¬ (w 13 = .A)) := fun z => h789 d bad z x1 x2
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x2
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x2 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x2
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x2 u52 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h803 d bad z x0 x1 x2
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h129 d bad u11 u44 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h782 d bad u28 u11 z x2
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h534 d bad u11 u14 z)
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h155 d bad u13 u38 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h873 d bad z x0 x1 x2
  have u54 : (¬ (w 13 = .U)) := fun z => h48 d bad z u61
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h658 d bad z x0 u53 u54)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h871 d bad u54 z x0 u53 x1 u52)
  have u65 : (¬ (w 16 = .A)) := fun z => h741 d bad z u58 x1 u56 u79
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad u66 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h773 d bad u114 u107 z x1 u65 u101 u92 u52 u87)
  exact h860 d bad u70 u73

private theorem h876 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x2
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u53 : (¬ (w 13 = .A)) := fun z => h789 d bad z x1 x2
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h874 d bad z x1 x2)
  have u54 : (¬ (w 13 = .U)) := fun z => h848 d bad z u57
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h306 d bad u56 u87 z)
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h327 d bad u57 x1 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h872 d bad z x1 x2)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x2
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x2 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x2 u52 z)
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h129 d bad x0 u44 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h782 d bad u28 x0 z x2
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h410 d bad u92 u101 u107 z u151 u157
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h534 d bad x0 u14 z)
  exact h155 d bad u13 u38 u114

private theorem h877 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .U) → (w 0 = .C) → False := by
  intro x0 x1
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x1
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x1
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x1 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x1 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x1
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x1
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x1 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h789 d bad z x0 x1
  have u27 : (¬ (w 6 = .C)) := fun z => h792 d bad z x0 x1
  have u22 : (¬ (w 5 = .U)) := fun z => h785 d bad z u27 x1
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h872 d bad z x0 x1)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h654 d bad u28 u22 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h538 d bad z u21
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h874 d bad z x0 x1)
  have u54 : (¬ (w 13 = .U)) := fun z => h848 d bad z u57
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h327 d bad u57 x0 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h306 d bad u56 u87 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h876 d bad z x0 x1
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h816 d bad u10 z
  have u14 : (¬ (w 3 = .U)) := fun z => h820 d bad z u17
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h175 d bad u17 u38 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h414 d bad u92 u101 z u119 u151 u157
  have u16 : (¬ (w 3 = .G)) := fun z => h89 d bad u7 z u97
  have u15 : (¬ (w 3 = .C)) := fun z => h161 d bad z u44 u115
  exact h4 d bad u13 u14 u15 u16

private theorem h878 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (¬ (w 13 = .G)) → (¬ (w 13 = .C)) → False := by
  intro x0 x1 x2
  have u54 : (¬ (w 13 = .U)) := fun z => h848 d bad z x0
  have u62 : (¬ (w 15 = .U)) := fun z => h851 d bad x0 z
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 x2 x1)
  exact h47 d bad u53 u62

private theorem h879 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (¬ (w 14 = .A)) → (w 2 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x3
  have u82 : (¬ (w 20 = .U)) := fun z => h877 d bad z x3
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x3
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x3 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x3 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h847 d bad x0 z
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h348 d bad u62 u81 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h550 d bad x2 u38 u44 u7 u101 u92 z u162
  have u59 : (¬ (w 14 = .C)) := fun z => h274 d bad u52 z u143
  have u60 : (¬ (w 14 = .G)) := fun z => h334 d bad z u87 u158
  exact h15 d bad x1 u58 u59 u60

private theorem h880 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (¬ (w 13 = .G)) → (w 2 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x3
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z x1 u55
  have u53 : (¬ (w 13 = .A)) := fun z => h879 d bad z u57 x2 x3
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 x1)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h48 d bad u54 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h852 d bad z u61
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h877 d bad z x3
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h300 d bad u54 u81 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u60 : (¬ (w 14 = .G)) := fun z => h326 d bad z u79 u156
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h816 d bad x2 z
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x2 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h820 d bad z u17
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x3
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x3 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h175 d bad u17 u38 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u16 : (¬ (w 3 = .G)) := fun z => h89 d bad u7 z u97
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h161 d bad u15 u44 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x3 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h858 d bad x0 z
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h362 d bad x0 u87 z)
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h313 d bad u59 x0 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h862 d bad z u75
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h416 d bad u92 u101 u115 u119 u165 z
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  have u70 : (¬ (w 17 = .U)) := fun z => h372 d bad z u81 u168
  have u69 : (¬ (w 17 = .A)) := fun z => h292 d bad u54 z u148
  exact h18 d bad u69 u70 u71 u72

private theorem h881 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 2 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x2 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h816 d bad x1 z
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x1 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h820 d bad z u17
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x2
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x2 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h175 d bad u17 u38 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u16 : (¬ (w 3 = .G)) := fun z => h89 d bad u7 z u97
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h161 d bad u15 u44 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x2
  have u82 : (¬ (w 20 = .U)) := fun z => h877 d bad z x2
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x2 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h855 d bad x0 z
  have u69 : (¬ (w 17 = .A)) := fun z => h859 d bad z u74
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h384 d bad u74 u81 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h417 d bad u92 u101 u115 u119 z u171
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad u52 z u145
  have u72 : (¬ (w 17 = .G)) := fun z => h378 d bad z u87 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h882 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (w 2 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2
  have u56 : (¬ (w 13 = .G)) := fun z => h632 d bad x0 z
  exact h880 d bad x0 u56 x1 x2

private theorem h883 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .G)) → (w 2 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2
  have u65 : (¬ (w 16 = .A)) := fun z => h881 d bad z x1 x2
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x2
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u68 : (¬ (w 16 = .G)) := fun z => h882 d bad z x1 x2
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u54 : (¬ (w 13 = .U)) := fun z => h758 d bad u66 z
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z x0 u55
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 x0)
  exact h879 d bad u53 u57 x1 x2

private theorem h884 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 0 = .C) → False := by
  intro x0 x1
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x1
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x1
  have u82 : (¬ (w 20 = .U)) := fun z => h877 d bad z x1
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x1
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x1 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x1 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x1
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x1 u52 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h816 d bad x0 z
  have u14 : (¬ (w 3 = .U)) := fun z => h820 d bad z u17
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h175 d bad u17 u38 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u16 : (¬ (w 3 = .G)) := fun z => h89 d bad u7 z u97
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h161 d bad u15 u44 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h881 d bad z x0 x1
  have u68 : (¬ (w 16 = .G)) := fun z => h882 d bad z x0 x1
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h356 d bad u66 u81 z)
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  have u72 : (¬ (w 17 = .G)) := fun z => h370 d bad z u79 u167
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h883 d bad z x0 x1)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h306 d bad u56 u87 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h743 d bad u66 u72 z u56
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h414 d bad u92 u101 u115 u119 u151 z
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h622 d bad u56 z u57)
  exact h328 d bad u58 u81 u157

private theorem h885 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (w 6 = .G) → (w 0 = .C) → False := by
  intro x0 x1 x2
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x2
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x2 u52 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x2
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x2 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u99 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h97 d bad u7 x1 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h444 d bad u99 z
  have u29 : (¬ (w 7 = .A)) := fun z => h211 d bad z u38 u128
  have u22 : (¬ (w 5 = .U)) := fun z => h36 d bad z u29
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h654 d bad x1 u22 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h538 d bad z u21
  have u10 : (¬ (w 2 = .U)) := fun z => h884 d bad z x2
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h129 d bad u11 u44 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h877 d bad z x2
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u14 : (¬ (w 3 = .U)) := fun z => h782 d bad x1 u11 z x2
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h534 d bad u11 u14 z)
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h155 d bad u13 u38 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h728 d bad z u81 u114 u107 u101 u92 u52 u87
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z x0
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h306 d bad x0 u87 z)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h410 d bad u92 u101 u107 u114 u151 z
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h356 d bad u66 u81 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h328 d bad z u81 u157
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h622 d bad x0 u58 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h370 d bad z u79 u167
  exact h743 d bad u66 u72 u57 x0

private theorem h886 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 6 = .G) → (w 0 = .C) → False := by
  intro x0 x1 x2
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x2
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u56 : (¬ (w 13 = .G)) := fun z => h885 d bad z x1 x2
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z u56 u55
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x2 z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x2
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u99 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h97 d bad u7 x1 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h444 d bad u99 z
  have u29 : (¬ (w 7 = .A)) := fun z => h211 d bad z u38 u128
  have u22 : (¬ (w 5 = .U)) := fun z => h36 d bad z u29
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h654 d bad x1 u22 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h538 d bad z u21
  have u10 : (¬ (w 2 = .U)) := fun z => h884 d bad z x2
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u14 : (¬ (w 3 = .U)) := fun z => h782 d bad x1 u11 z x2
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h534 d bad u11 u14 z)
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h155 d bad u13 u38 z)
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h129 d bad u11 u44 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h877 d bad z x2
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x2 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h847 d bad x0 z
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h348 d bad u62 u81 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h411 d bad u92 u101 u107 u114 z u162
  have u59 : (¬ (w 14 = .C)) := fun z => h274 d bad u52 z u143
  have u60 : (¬ (w 14 = .G)) := fun z => h334 d bad z u87 u158
  exact h15 d bad u57 u58 u59 u60

private theorem h887 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (w 0 = .C) → False := by
  intro x0 x1
  have u10 : (¬ (w 2 = .U)) := fun z => h884 d bad z x1
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x1
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x1
  have u82 : (¬ (w 20 = .U)) := fun z => h877 d bad z x1
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x1
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x1 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x1 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x1
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x1 u52 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u99 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h97 d bad u7 x0 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h444 d bad u99 z
  have u29 : (¬ (w 7 = .A)) := fun z => h211 d bad z u38 u128
  have u22 : (¬ (w 5 = .U)) := fun z => h36 d bad z u29
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h654 d bad x0 u22 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h538 d bad z u21
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h129 d bad u11 u44 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h782 d bad x0 u11 z x1
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h534 d bad u11 u14 z)
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h155 d bad u13 u38 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h728 d bad z u81 u114 u107 u101 u92 u52 u87
  have u56 : (¬ (w 13 = .G)) := fun z => h885 d bad z x0 x1
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z u56 u55
  have u53 : (¬ (w 13 = .A)) := fun z => h886 d bad z x0 x1
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h48 d bad u54 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h758 d bad z u54
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h300 d bad u54 u81 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h852 d bad z u61
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad u68 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h858 d bad u68 z
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h362 d bad u68 u87 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h326 d bad z u79 u156
  have u72 : (¬ (w 17 = .G)) := fun z => h862 d bad z u75
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h412 d bad u92 u101 u107 u114 u165 z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u70 : (¬ (w 17 = .U)) := fun z => h372 d bad z u81 u168
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h313 d bad u59 u68 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  exact h292 d bad u54 u69 u148

private theorem h888 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (Compatible (w 2) (w 10)) → (Compatible (w 3) (w 9)) → (¬ (w 14 = .U)) → (¬ (w 14 = .A)) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x5 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x5
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x5
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x5 u52 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x5
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x5 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x5 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x5
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u82 : (¬ (w 20 = .U)) := fun z => h877 d bad z x5
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u65 : (¬ (w 16 = .A)) := fun z => h728 d bad z u81 x2 x1 u101 u92 u52 u87
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h758 d bad z x0
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h300 d bad x0 u81 z)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad u68 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h858 d bad u68 z
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h362 d bad u68 u87 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h326 d bad z u79 u156
  have u72 : (¬ (w 17 = .G)) := fun z => h862 d bad z u75
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h412 d bad u92 u101 x1 x2 u165 z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad x4 x3 z u60)
  have u70 : (¬ (w 17 = .U)) := fun z => h372 d bad z u81 u168
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h313 d bad u59 u68 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  exact h292 d bad x0 u69 u148

private theorem h889 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 2) (w 10)) → (Compatible (w 3) (w 9)) → (¬ (w 14 = .U)) → (¬ (w 13 = .G)) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x4
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x4 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x4
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z x3 u55
  have u82 : (¬ (w 20 = .U)) := fun z => h877 d bad z x4
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x4
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x4 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x4 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x4
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x4 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h888 d bad z x0 x1 x2 u57 x4
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 x3)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad u53 z)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h348 d bad u62 u81 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h411 d bad u92 u101 x0 x1 z u162
  have u59 : (¬ (w 14 = .C)) := fun z => h274 d bad u52 z u143
  have u60 : (¬ (w 14 = .G)) := fun z => h334 d bad z u87 u158
  exact h15 d bad u57 x2 u59 u60

private theorem h890 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .C) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u28 : (¬ (w 6 = .G)) := fun z => h887 d bad z x3
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x3
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x3 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x3
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x3 u52 z)
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h189 d bad x0 u44 z)
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h551 d bad u44 x0 u28 u7 u40 z u101 u92 x1 x2)
  exact h419 d bad u92 u101 u122 u125 x1 x2

private theorem h891 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 15) (w 20)) → (¬ (w 5 = .A)) → (¬ (w 14 = .U)) → (¬ (w 14 = .A)) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u28 : (¬ (w 6 = .G)) := fun z => h887 d bad z x4
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x4 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x4
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x4
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x4 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x4 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x4
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x4
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x4 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z x0
  have u59 : (¬ (w 14 = .C)) := fun z => h274 d bad u52 z u143
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad x3 x2 u59 z)
  have u158 : (Compatible (w 14) (w 21)) := Classical.byContradiction (fun z => h334 d bad u60 u87 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h890 d bad z u158 x0 x4
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h586 d bad z u28 u24 u23)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad x1 z u23 u24)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad u27 u44 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad u22 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h211 d bad u29 u38 z)
  exact h423 d bad u92 u101 u126 u128 u158 x0

private theorem h892 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (w 5 = .U) → (w 14 = .C) → (w 13 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x4 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h887 d bad z x4
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h572 d bad x1 u28 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad u27 u44 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x4 z
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x4 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x4
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x4
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad x1 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h211 d bad u29 u38 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x4
  have u82 : (¬ (w 20 = .U)) := fun z => h877 d bad z x4
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x4
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x4 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h858 d bad x0 z
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h362 d bad x0 u87 z)
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h313 d bad x2 x0 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h862 d bad z u75
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h424 d bad u92 u101 u126 u128 u165 z
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  have u70 : (¬ (w 17 = .U)) := fun z => h372 d bad z u81 u168
  have u69 : (¬ (w 17 = .A)) := fun z => h292 d bad x3 z u148
  exact h18 d bad u69 u70 u71 u72

private theorem h893 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (w 14 = .C) → (w 13 = .U) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u66 : (¬ (w 16 = .U)) := fun z => h758 d bad z x2
  have u28 : (¬ (w 6 = .G)) := fun z => h887 d bad z x3
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x3
  have u82 : (¬ (w 20 = .U)) := fun z => h877 d bad z x3
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x3
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x3 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x3 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h572 d bad x0 u28 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h211 d bad u29 u38 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad u27 u44 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h892 d bad z x0 x1 x2 x3
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z u66 u67 u68)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad u65 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h855 d bad u65 z
  have u69 : (¬ (w 17 = .A)) := fun z => h859 d bad z u74
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h384 d bad u74 u81 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h425 d bad u92 u101 u126 u128 z u171
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad u52 z u145
  have u72 : (¬ (w 17 = .G)) := fun z => h378 d bad z u87 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h894 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (¬ (w 14 = .U)) → (¬ (w 13 = .G)) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x3
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z x2 u55
  have u28 : (¬ (w 6 = .G)) := fun z => h887 d bad z x3
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x3 z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u82 : (¬ (w 20 = .U)) := fun z => h877 d bad z x3
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u134 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h236 d bad u38 u81 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x3
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u131 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h226 d bad u36 u87 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h815 d bad x0 z
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad x0 z
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h123 d bad x0 u38 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h819 d bad z u18
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u15 : (¬ (w 3 = .C)) := fun z => h153 d bad z u36 u113
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u97 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h89 d bad u7 u16 z)
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h891 d bad z u21 x1 u57 x3
  have u62 : (¬ (w 15 = .U)) := fun z => h348 d bad z u81 u162
  have u53 : (¬ (w 13 = .A)) := fun z => h47 d bad z u62
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 x2)
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h300 d bad u54 u81 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u60 : (¬ (w 14 = .G)) := fun z => h326 d bad z u79 u156
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 x1 z u60)
  have u22 : (¬ (w 5 = .U)) := fun z => h893 d bad z u59 u54 x3
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad u23 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h799 d bad x0 z u23 x3
  have u90 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h61 d bad x3 u32 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u117 : (¬ (Compatible (w 4) (w 6))) := fun z => h408 d bad u90 u97 z u131 u134
  exact h168 d bad u18 u25 u117

private theorem h895 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .U)) → (¬ (w 13 = .G)) → (w 0 = .C) → False := by
  intro x0 x1 x2
  have u28 : (¬ (w 6 = .G)) := fun z => h887 d bad z x2
  have u10 : (¬ (w 2 = .U)) := fun z => h884 d bad z x2
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x2
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x2 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h894 d bad z x0 x1 x2
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h33 d bad u11 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z u11
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h129 d bad u11 u44 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h586 d bad z u28 u24 u23)
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h889 d bad u107 z x0 x1 x2
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h197 d bad u27 u36 z)
  have u117 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h170 d bad u20 u27 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h155 d bad z u38 u114
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u112 : (¬ (Compatible (w 3) (w 7))) := fun z => h458 d bad z u117
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h534 d bad u11 z u13)
  have u21 : (¬ (w 5 = .A)) := fun z => h183 d bad z u38 u121
  have u29 : (¬ (w 7 = .A)) := fun z => h148 d bad u14 z u112
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  exact h36 d bad u22 u29

private theorem h896 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .G)) → (w 0 = .C) → False := by
  intro x0 x1
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x1
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x1
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h740 d bad z u52
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h895 d bad z x0 x1)
  have u53 : (¬ (w 13 = .A)) := fun z => h847 d bad z u58
  have u61 : (¬ (w 15 = .A)) := fun z => h852 d bad u58 z
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 x0)
  exact h48 d bad u54 u61

private theorem h897 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (Compatible (w 14) (w 20)) → (w 0 = .C) → False := by
  intro x0 x1 x2
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h896 d bad z x2)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h306 d bad u56 u87 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h887 d bad z x2
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x2
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x2 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x2
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x2 u52 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h572 d bad x0 u28 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h211 d bad u29 u38 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad u27 u44 z)
  exact h422 d bad u92 u101 u126 u128 u151 x1

private theorem h898 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (¬ (w 5 = .U)) → (w 0 = .C) → False := by
  intro x0 x1 x2
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x2
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x2 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x2 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h197 d bad x0 u36 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h689 d bad x0 x1 z)
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  exact h183 d bad u21 u38 u121

private theorem h899 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 14) (w 20)) → (w 0 = .C) → False := by
  intro x0 x1
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x1
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h896 d bad z x1)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h306 d bad u56 u87 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h887 d bad z x1
  have u10 : (¬ (w 2 = .U)) := fun z => h884 d bad z x1
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x1
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x1 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x1 z
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x1
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x1
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x1 u52 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h897 d bad z x0 x1
  have u27 : (¬ (w 6 = .C)) := fun z => h898 d bad z u22 x1
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h586 d bad u27 u28 u24 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h545 d bad u23 z
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h189 d bad u23 u44 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u125 : (¬ (Compatible (w 6) (w 9))) := fun z => h418 d bad u92 u101 u122 z u151 x0
  have u26 : (¬ (w 6 = .U)) := fun z => h799 d bad u9 z u23 x1
  have u25 : (¬ (w 6 = .A)) := fun z => h199 d bad z u38 u125
  exact h7 d bad u25 u26 u27 u28

private theorem h900 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (w 0 = .C) → False := by
  intro x0 x1
  have u28 : (¬ (w 6 = .G)) := fun z => h887 d bad z x1
  have u10 : (¬ (w 2 = .U)) := fun z => h884 d bad z x1
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x1 z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x1 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x1
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x1
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x1
  have u82 : (¬ (w 20 = .U)) := fun z => h877 d bad z x1
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u134 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h236 d bad u38 u81 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x1
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad u7 z)
  have u131 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h226 d bad u36 u87 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h725 d bad z u7
  have u12 : (¬ (w 2 = .G)) := fun z => h542 d bad z u7
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h586 d bad x0 u28 u24 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad u23 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h545 d bad u23 z
  have u90 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h61 d bad x1 u32 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h815 d bad u9 z
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h123 d bad u9 u38 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h799 d bad u9 z u23 x1
  have u13 : (¬ (w 3 = .A)) := fun z => h819 d bad z u18
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x0 u28)
  have u15 : (¬ (w 3 = .C)) := fun z => h153 d bad z u36 u113
  have u117 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h168 d bad u18 u25 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h408 d bad u90 z u117 u131 u134
  exact h89 d bad u7 u16 u97

private theorem h901 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 0 = .C) → False := by
  intro x0 x1
  have u40 : (¬ (w 9 = .G)) := fun z => h809 d bad x1 z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x1 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h837 d bad z u44
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x1
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h776 d bad u48 z x1
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h900 d bad z x1)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h898 d bad u27 z x1)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad u22 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h211 d bad u29 u38 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h205 d bad u27 u44 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x1
  have u82 : (¬ (w 20 = .U)) := fun z => h877 d bad z x1
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u8 : (¬ (w 1 = .G)) := fun z => h720 d bad z x1
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h105 d bad u7 u48 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h69 d bad x1 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h855 d bad x0 z
  have u69 : (¬ (w 17 = .A)) := fun z => h859 d bad z u74
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h384 d bad u74 u81 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h425 d bad u92 u101 u126 u128 z u171
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad u52 z u145
  have u72 : (¬ (w 17 = .G)) := fun z => h378 d bad z u87 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h902 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → False := by
  intro x0
  have u45 : (¬ (w 11 = .A)) := fun z => h403 d bad x0 z
  have u46 : (¬ (w 11 = .U)) := fun z => h404 d bad x0 z
  have u84 : (¬ (w 20 = .G)) := fun z => h718 d bad z x0
  have u47 : (¬ (w 11 = .C)) := fun z => h778 d bad z x0
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h842 d bad u48 z
  have u51 : (¬ (w 12 = .C)) := fun z => h721 d bad z u48
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad u52 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h729 d bad z u52
  have u82 : (¬ (w 20 = .U)) := fun z => h877 d bad z x0
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h896 d bad z x0)
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z u56
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h899 d bad z x0
  have u58 : (¬ (w 14 = .U)) := fun z => h328 d bad z u81 u157
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h622 d bad u56 u58 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h901 d bad z x0
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h356 d bad u66 u81 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h743 d bad u66 z u57 u56)
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  exact h370 d bad u72 u79 u167

private theorem h903 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 0 = .G)) → (¬ (w 0 = .A)) → False := by
  intro x0 x1
  have u3 : (¬ (w 0 = .C)) := fun z => h902 d bad z
  have u41 : (¬ (w 10 = .A)) := fun z => h777 d bad z x0 x1
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad x1 z u3 x0)
  exact h24 d bad u2 u41

private theorem h907 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (w 12 = .C) → False := by
  intro x0 x1
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad x1 z)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u142 : (Compatible (w 12) (w 13)) := Classical.byContradiction (fun z => h269 d bad x1 x0 z)
  have u161 : (Compatible (w 15) (w 19)) := Classical.byContradiction (fun z => h345 d bad u63 u80 z)
  exact h475 d bad u142 u161

private theorem h908 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .C)) → (¬ (w 14 = .G)) → (¬ (w 14 = .U)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (¬ (w 13 = .G)) → (¬ (w 13 = .U)) → (w 21 = .G) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z x5 x0
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z x6 x0 x5)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 x2 z x1)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad u53 z)
  have u158 : (Compatible (w 14) (w 21)) := Classical.byContradiction (fun z => h333 d bad u59 x7 z)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h348 d bad u62 x10 z)
  exact h415 d bad x9 x8 x3 x4 u158 u162

private theorem h909 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (¬ (w 14 = .U)) → (w 17 = .G) → (w 16 = .U) → False := by
  intro x0 x1 x2 x3
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h621 d bad x0 x1 z)
  have u148 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h293 d bad x0 x2 z)
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h311 d bad u57 x3 z)
  exact h487 d bad u148 u153

private theorem h910 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .U)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (w 17 = .G) → (w 16 = .U) → (w 21 = .G) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u50 : (¬ (w 12 = .U)) := fun z => h844 d bad z x8
  have u78 : (¬ (w 19 = .U)) := fun z => h864 d bad z x8
  have u49 : (¬ (w 12 = .A)) := fun z => h43 d bad z u78
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h356 d bad x4 x8 z)
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  have u79 : (¬ (w 19 = .C)) := fun z => h370 d bad x3 z u167
  have u52 : (¬ (w 12 = .G)) := fun z => h46 d bad z u79
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u54 : (¬ (w 13 = .U)) := fun z => h758 d bad x4 z
  have u55 : (¬ (w 13 = .C)) := fun z => h909 d bad z x0 x3 x4
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h908 d bad u55 z x0 x1 x2 u56 u54 x5 x6 x7 x8)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad u53 z)
  have u143 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h273 d bad u51 u60 z)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h348 d bad u62 x8 z)
  exact h478 d bad u143 u162

private theorem h911 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (¬ (w 13 = .G)) → (¬ (w 13 = .U)) → (w 21 = .G) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u53 : (¬ (w 13 = .A)) := fun z => h847 d bad z x0
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h328 d bad x0 x8 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 x2 z x1)
  have u151 : (¬ (Compatible (w 13) (w 21))) := fun z => h422 d bad x7 x6 x4 x5 z u157
  exact h305 d bad u55 x3 u151

private theorem h912 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (w 16 = .U) → (w 21 = .G) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h356 d bad x1 x7 z)
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  have u54 : (¬ (w 13 = .U)) := fun z => h758 d bad x1 z
  have u78 : (¬ (w 19 = .U)) := fun z => h864 d bad z x7
  have u49 : (¬ (w 12 = .A)) := fun z => h43 d bad z u78
  have u50 : (¬ (w 12 = .U)) := fun z => h844 d bad z x7
  have u79 : (¬ (w 19 = .C)) := fun z => h370 d bad x0 z u167
  have u52 : (¬ (w 12 = .G)) := fun z => h46 d bad z u79
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u58 : (¬ (w 14 = .U)) := fun z => h911 d bad z u56 u54 x2 x3 x4 x5 x6 x7
  have u55 : (¬ (w 13 = .C)) := fun z => h909 d bad z u58 x0 x1
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z u56 u55
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad u53 z)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h348 d bad u62 x7 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h423 d bad x6 x5 x3 x4 z u162
  have u60 : (¬ (w 14 = .G)) := fun z => h273 d bad u51 z u143
  have u59 : (¬ (w 14 = .C)) := fun z => h333 d bad z x2 u158
  exact h15 d bad u57 u58 u59 u60

private theorem h913 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 11 = .C) → False := by
  intro x0 x1
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x1 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u139 : (Compatible (w 11) (w 12)) := Classical.byContradiction (fun z => h257 d bad x1 x0 z)
  have u173 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h393 d bad u79 u88 z)
  exact h471 d bad u139 u173

private theorem h914 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (w 11 = .C) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u50 : (¬ (w 12 = .U)) := fun z => h844 d bad z x6
  have u78 : (¬ (w 19 = .U)) := fun z => h864 d bad z x6
  have u49 : (¬ (w 12 = .A)) := fun z => h43 d bad z u78
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z x1
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad u51 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x1 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h856 d bad x0 z
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h356 d bad x0 x6 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h912 d bad z x0 u88 x2 x3 x4 x5 x6
  have u70 : (¬ (w 17 = .U)) := fun z => h860 d bad z u73
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  exact h369 d bad u71 u80 u167

private theorem h918 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 11 = .C) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u50 : (¬ (w 12 = .U)) := fun z => h844 d bad z x6
  have u78 : (¬ (w 19 = .U)) := fun z => h864 d bad z x6
  have u49 : (¬ (w 12 = .A)) := fun z => h43 d bad z u78
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z x1
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x1 z)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h855 d bad x0 z
  have u69 : (¬ (w 17 = .A)) := fun z => h859 d bad z u74
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h384 d bad u74 x6 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h425 d bad x5 x4 x2 x3 z u171
  have u72 : (¬ (w 17 = .G)) := fun z => h281 d bad u51 z u145
  have u71 : (¬ (w 17 = .C)) := fun z => h377 d bad z u88 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h920 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (¬ (w 14 = .U)) → (w 17 = .A) → (¬ (w 14 = .A)) → (w 16 = .C) → (w 19 = .G) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h300 d bad x0 x6 z)
  have u148 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h292 d bad x0 x2 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u153 : (¬ (Compatible (w 14) (w 16))) := fun z => h487 d bad u148 z
  have u59 : (¬ (w 14 = .C)) := fun z => h325 d bad z x5 u156
  have u60 : (¬ (w 14 = .G)) := fun z => h314 d bad z x4 u153
  exact h15 d bad x3 x1 u59 u60

private theorem h921 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .U)) → (w 16 = .C) → (w 11 = .C) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x2 z)
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h361 d bad x1 u88 z)
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h424 d bad x6 x5 x3 x4 u165 z
  have u70 : (¬ (w 17 = .U)) := fun z => h372 d bad z x7 u168
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h623 d bad x1 z u70)
  have u50 : (¬ (w 12 = .U)) := fun z => h844 d bad z x7
  have u78 : (¬ (w 19 = .U)) := fun z => h864 d bad z x7
  have u49 : (¬ (w 12 = .A)) := fun z => h43 d bad z u78
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z x2
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u55 : (¬ (w 13 = .C)) := fun z => h676 d bad x1 z
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z u56 u55
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad u51 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h920 d bad z x0 u69 u57 x1 u80 x7
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad u53 z)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h348 d bad u62 x7 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h423 d bad x6 x5 x3 x4 z u162
  have u60 : (¬ (w 14 = .G)) := fun z => h273 d bad u51 z u143
  have u59 : (¬ (w 14 = .C)) := fun z => h333 d bad z u88 u158
  exact h15 d bad u57 x0 u59 u60

private theorem h922 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 11 = .C) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u50 : (¬ (w 12 = .U)) := fun z => h844 d bad z x6
  have u78 : (¬ (w 19 = .U)) := fun z => h864 d bad z x6
  have u49 : (¬ (w 12 = .A)) := fun z => h43 d bad z u78
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z x1
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x1 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h852 d bad x0 z
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h911 d bad x0 u56 z u88 x2 x3 x4 x5 x6)
  exact h48 d bad u54 u61

private theorem h923 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u78 : (¬ (w 19 = .U)) := fun z => h864 d bad z x5
  have u49 : (¬ (w 12 = .A)) := fun z => h43 d bad z u78
  have u50 : (¬ (w 12 = .U)) := fun z => h844 d bad z x5
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z x0
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad u51 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h914 d bad z x0 x1 x2 x3 x4 x5
  have u65 : (¬ (w 16 = .A)) := fun z => h918 d bad z x0 x1 x2 x3 x4 x5
  have u58 : (¬ (w 14 = .U)) := fun z => h922 d bad z x0 x1 x2 x3 x4 x5
  have u67 : (¬ (w 16 = .C)) := fun z => h921 d bad u58 z x0 x1 x2 x3 x4 x5
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad u68 z)
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h277 d bad u51 u68 z)
  have u170 : (Compatible (w 18) (w 19)) := Classical.byContradiction (fun z => h381 d bad u75 u80 z)
  exact h481 d bad u144 u170

private theorem h924 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (w 10 = .C) → False := by
  intro x0 x1
  have u3 : (¬ (w 0 = .C)) := fun z => h902 d bad z
  have u95 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h523 d bad x0 u3 z)
  have u136 : (Compatible (w 10) (w 11)) := Classical.byContradiction (fun z => h245 d bad x1 x0 z)
  exact h431 d bad u95 u136

private theorem h925 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (w 12 = .C) → False := by
  intro x0 x1
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad x1 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h277 d bad x1 x0 z)
  have u170 : (Compatible (w 18) (w 19)) := Classical.byContradiction (fun z => h381 d bad u75 u80 z)
  exact h481 d bad u144 u170

private theorem h926 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 0 = .G) → False := by
  intro x0 x1
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x1 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u89 : (Compatible (w 0) (w 1)) := Classical.byContradiction (fun z => h58 d bad x1 x0 z)
  have u130 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h222 d bad u36 u43 z)
  exact h407 d bad u89 u130

private theorem h927 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (¬ (w 2 = .G)) → (¬ (w 2 = .C)) → False := by
  intro x0 x1 x2
  have u10 : (¬ (w 2 = .U)) := fun z => h816 d bad z x0
  have u18 : (¬ (w 4 = .U)) := fun z => h819 d bad x0 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x2 x1)
  exact h31 d bad u9 u18

private theorem h928 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (¬ (w 3 = .G)) → (¬ (w 3 = .A)) → (w 5 = .G) → (w 6 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u104 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h116 d bad x0 x4 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h820 d bad z u17
  have u110 : (¬ (Compatible (w 3) (w 5))) := fun z => h447 d bad u104 z
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad x2 u14 z x1)
  exact h141 d bad u15 x3 u110

private theorem h929 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (w 5 = .G) → (w 6 = .A) → (w 1 = .G) → (w 9 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z x3
  have u12 : (¬ (w 2 = .G)) := fun z => h556 d bad z x1
  have u13 : (¬ (w 3 = .A)) := fun z => h927 d bad z u12 u11
  have u10 : (¬ (w 2 = .U)) := fun z => h928 d bad z x0 u13 x1 x2
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h815 d bad u9 z
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h176 d bad u18 x4 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z x0)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  exact h90 d bad x3 u15 u97

private theorem h931 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (Compatible (w 4) (w 9)) → (Compatible (w 3) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .C) → (w 20 = .A) → (w 21 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h855 d bad x0 z
  have u69 : (¬ (w 17 = .A)) := fun z => h859 d bad z u74
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h384 d bad u74 x6 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h417 d bad x4 x3 x2 x1 z u171
  have u72 : (¬ (w 17 = .G)) := fun z => h281 d bad x5 z u145
  have u71 : (¬ (w 17 = .C)) := fun z => h377 d bad z x7 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h932 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (Compatible (w 4) (w 9)) → (Compatible (w 3) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (¬ (w 13 = .G)) → (w 19 = .G) → (w 20 = .A) → (w 21 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h856 d bad x0 z
  have u54 : (¬ (w 13 = .U)) := fun z => h758 d bad x0 z
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h356 d bad x0 x7 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h860 d bad z u73
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  have u71 : (¬ (w 17 = .C)) := fun z => h369 d bad z x6 u167
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad u69 u70 u71 z)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h910 d bad z x2 x1 u72 x0 x8 x3 x4 x7)
  have u53 : (¬ (w 13 = .A)) := fun z => h847 d bad z u58
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h328 d bad u58 x7 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z x5)
  have u151 : (¬ (Compatible (w 13) (w 21))) := fun z => h414 d bad x4 x3 x2 x1 z u157
  exact h305 d bad u55 x8 u151

private theorem h933 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (¬ (w 13 = .C)) → (¬ (w 13 = .G)) → False := by
  intro x0 x1 x2
  have u53 : (¬ (w 13 = .A)) := fun z => h847 d bad z x0
  have u61 : (¬ (w 15 = .A)) := fun z => h852 d bad x0 z
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z x1 x2)
  exact h48 d bad u54 u61

private theorem h934 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .U)) → (Compatible (w 4) (w 9)) → (Compatible (w 3) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .C) → (w 20 = .A) → (w 21 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z x5
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z x5
  have u65 : (¬ (w 16 = .A)) := fun z => h931 d bad z x1 x2 x3 x4 x5 x6 x7
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad x5 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h932 d bad z x1 x2 x3 x4 u56 u80 x6 x7
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u55 : (¬ (w 13 = .C)) := fun z => h676 d bad u67 z
  have u58 : (¬ (w 14 = .U)) := fun z => h933 d bad z u55 u56
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z x0 u55 u56)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h908 d bad u55 z u58 x2 x1 u56 x0 x7 x3 x4 x6)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad u53 z)
  have u143 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h273 d bad x5 u60 z)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h348 d bad u62 x6 z)
  exact h478 d bad u143 u162

private theorem h935 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 20 = .A) → (w 9 = .A) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u50 : (¬ (w 12 = .U)) := fun z => h844 d bad z x3
  have u78 : (¬ (w 19 = .U)) := fun z => h864 d bad z x3
  have u49 : (¬ (w 12 = .A)) := fun z => h43 d bad z u78
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x5 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x5 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z u51
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad u51 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h812 d bad z x4
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x5 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x5
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z u8
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h822 d bad x0 z
  have u113 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h154 d bad x0 u35 z)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h162 d bad x0 u43 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h34 d bad z u19
  have u106 : (¬ (Compatible (w 2) (w 9))) := fun z => h453 d bad z u113
  have u10 : (¬ (w 2 = .U)) := fun z => h124 d bad z x4 u106
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad u9 z)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h176 d bad u18 x4 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h931 d bad z u119 u115 x1 x2 u51 x3 u88
  have u66 : (¬ (w 16 = .U)) := fun z => h932 d bad z u119 u115 x1 x2 u56 u80 x3 u88
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u55 : (¬ (w 13 = .C)) := fun z => h676 d bad u67 z
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h361 d bad u67 u88 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z u56 u55
  have u58 : (¬ (w 14 = .U)) := fun z => h933 d bad z u55 u56
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h934 d bad z u119 u115 x1 x2 u51 x3 u88)
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h416 d bad x2 x1 u115 u119 u165 z
  have u69 : (¬ (w 17 = .A)) := fun z => h920 d bad u54 u58 z u57 u67 u80 x3
  have u70 : (¬ (w 17 = .U)) := fun z => h372 d bad z x3 u168
  exact h623 d bad u67 u69 u70

private theorem h937 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .C) → (w 1 = .G) → False := by
  intro x0 x1
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad x1 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u98 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h94 d bad x1 x0 z)
  have u127 : (Compatible (w 7) (w 8)) := Classical.byContradiction (fun z => h210 d bad u32 u35 z)
  exact h441 d bad u98 u127

private theorem h938 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 16 = .C) → (w 5 = .U) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 20 = .A) → (w 9 = .A) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u50 : (¬ (w 12 = .U)) := fun z => h844 d bad z x5
  have u78 : (¬ (w 19 = .U)) := fun z => h864 d bad z x5
  have u49 : (¬ (w 12 = .A)) := fun z => h43 d bad z u78
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x7 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x7 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x7 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u55 : (¬ (w 13 = .C)) := fun z => h676 d bad x1 z
  have u58 : (¬ (w 14 = .U)) := fun z => h933 d bad z u55 u56
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z u56 u55
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h361 d bad x1 u88 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h812 d bad z x6
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x7 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x7
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u121 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h184 d bad x2 x6 z)
  have u124 : (¬ (Compatible (w 6) (w 8))) := fun z => h461 d bad u121 z
  have u28 : (¬ (w 6 = .G)) := fun z => h198 d bad z u35 u124
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h572 d bad x2 u28 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h935 d bad z x3 x4 x5 x6 x7
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad u51 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h818 d bad x0 z
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h130 d bad x0 u43 z)
  have u104 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h118 d bad x0 u27 z)
  have u110 : (¬ (Compatible (w 3) (w 5))) := fun z => h447 d bad u104 z
  have u13 : (¬ (w 3 = .A)) := fun z => h139 d bad z x2 u110
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h156 d bad u14 x6 z)
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h412 d bad x4 x3 u107 u114 u165 z
  have u70 : (¬ (w 17 = .U)) := fun z => h372 d bad z x5 u168
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h623 d bad x1 z u70)
  have u54 : (¬ (w 13 = .U)) := fun z => h920 d bad z u58 u69 u57 x1 u80 x5
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad u53 z)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h348 d bad u62 x5 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h411 d bad x4 x3 u107 u114 z u162
  have u60 : (¬ (w 14 = .G)) := fun z => h273 d bad u51 z u143
  have u59 : (¬ (w 14 = .C)) := fun z => h333 d bad z u88 u158
  exact h15 d bad u57 u58 u59 u60

private theorem h939 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .G)) → (¬ (w 2 = .U)) → (¬ (w 3 = .G)) → (w 1 = .G) → (w 9 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z x3
  have u13 : (¬ (w 3 = .A)) := fun z => h927 d bad z x0 u11
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z x1 u11 x0)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h815 d bad u9 z
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h176 d bad u18 x4 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z x2)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  exact h90 d bad x3 u15 u97

private theorem h940 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 4) (w 9)) → (Compatible (w 3) (w 10)) → (¬ (w 16 = .C)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .C) → (w 20 = .A) → (w 21 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z x5
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z x5
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad x5 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h931 d bad z x0 x1 x3 x4 x5 x6 x7
  have u66 : (¬ (w 16 = .U)) := fun z => h932 d bad z x0 x1 x3 x4 u56 u80 x6 x7
  exact h17 d bad u65 u66 x2 u68

private theorem h941 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (Compatible (w 3) (w 9)) → (Compatible (w 2) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .C) → (w 20 = .A) → (w 21 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h855 d bad x0 z
  have u69 : (¬ (w 17 = .A)) := fun z => h859 d bad z u74
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h384 d bad u74 x6 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h413 d bad x4 x3 x2 x1 z u171
  have u72 : (¬ (w 17 = .G)) := fun z => h281 d bad x5 z u145
  have u71 : (¬ (w 17 = .C)) := fun z => h377 d bad z x7 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h942 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .U)) → (w 16 = .U) → (Compatible (w 3) (w 9)) → (Compatible (w 2) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .C) → (w 20 = .A) → (w 21 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u69 : (¬ (w 17 = .A)) := fun z => h856 d bad x1 z
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad x1 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h860 d bad z u73
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad x6 z)
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h356 d bad x1 x7 z)
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  have u71 : (¬ (w 17 = .C)) := fun z => h369 d bad z u80 u167
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad u69 u70 u71 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h758 d bad x1 z
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z x6
  have u55 : (¬ (w 13 = .C)) := fun z => h909 d bad z x0 u72 x1
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z u56 u55
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad u53 z)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h348 d bad u62 x7 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h411 d bad x5 x4 x3 x2 z u162
  have u60 : (¬ (w 14 = .G)) := fun z => h273 d bad x6 z u143
  have u59 : (¬ (w 14 = .C)) := fun z => h333 d bad z x8 u158
  exact h15 d bad u57 x0 u59 u60

private theorem h943 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 20 = .A) → (w 9 = .A) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u16 : (¬ (w 3 = .G)) := fun z => h935 d bad z x1 x2 x3 x4 x5
  have u50 : (¬ (w 12 = .U)) := fun z => h844 d bad z x3
  have u78 : (¬ (w 19 = .U)) := fun z => h864 d bad z x3
  have u49 : (¬ (w 12 = .A)) := fun z => h43 d bad z u78
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x5 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x5 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z u51
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u6 : (¬ (w 1 = .U)) := fun z => h812 d bad z x4
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x5 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x5
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h532 d bad z x0
  have u121 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h184 d bad x0 x4 z)
  have u124 : (¬ (Compatible (w 6) (w 8))) := fun z => h461 d bad u121 z
  have u28 : (¬ (w 6 = .G)) := fun z => h198 d bad z u35 u124
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h572 d bad x0 u28 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h939 d bad z u10 u16 u8 x4)
  have u15 : (¬ (w 3 = .C)) := fun z => h818 d bad u12 z
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h130 d bad u12 u43 z)
  have u104 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h118 d bad u12 u27 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h938 d bad u12 z x0 x1 x2 x3 x4 x5
  have u110 : (¬ (Compatible (w 3) (w 5))) := fun z => h447 d bad u104 z
  have u13 : (¬ (w 3 = .A)) := fun z => h139 d bad z x0 u110
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h156 d bad u14 x4 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h941 d bad z u114 u107 x1 x2 u51 x3 u88
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h942 d bad z u66 u114 u107 x1 x2 u51 x3 u88)
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h328 d bad u58 x3 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h933 d bad u58 z u56)
  have u151 : (¬ (Compatible (w 13) (w 21))) := fun z => h410 d bad x2 x1 u107 u114 z u157
  exact h305 d bad u55 u88 u151

private theorem h944 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 3) (w 9)) → (w 16 = .U) → (Compatible (w 2) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .C) → (w 20 = .A) → (w 21 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z x5
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h942 d bad z x1 x0 x2 x3 x4 x5 x6 x7)
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h328 d bad u58 x6 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h933 d bad u58 z u56)
  have u151 : (¬ (Compatible (w 13) (w 21))) := fun z => h410 d bad x4 x3 x2 x0 z u157
  exact h305 d bad u55 x7 u151

private theorem h945 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (Compatible (w 6) (w 9)) → (Compatible (w 5) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (¬ (w 13 = .G)) → (w 20 = .A) → (w 21 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h328 d bad x0 x6 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h933 d bad x0 z x5)
  have u151 : (¬ (Compatible (w 13) (w 21))) := fun z => h418 d bad x4 x3 x2 x1 z u157
  exact h305 d bad u55 x7 u151

private theorem h946 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (Compatible (w 6) (w 9)) → (Compatible (w 5) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .C) → (w 20 = .A) → (w 21 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z x5
  have u58 : (¬ (w 14 = .U)) := fun z => h945 d bad z x1 x2 x3 x4 u56 x6 x7
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad x5 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h856 d bad x0 z
  have u54 : (¬ (w 13 = .U)) := fun z => h758 d bad x0 z
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h356 d bad x0 x6 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h860 d bad z u73
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  have u71 : (¬ (w 17 = .C)) := fun z => h369 d bad z u80 u167
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad u69 u70 u71 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h909 d bad z u58 u72 x0
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z u56 u55
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad u53 z)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h348 d bad u62 x6 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h419 d bad x4 x3 x2 x1 z u162
  have u60 : (¬ (w 14 = .G)) := fun z => h273 d bad x5 z u143
  have u59 : (¬ (w 14 = .C)) := fun z => h333 d bad z x7 u158
  exact h15 d bad u57 u58 u59 u60

private theorem h947 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (Compatible (w 6) (w 9)) → (Compatible (w 5) (w 10)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (w 12 = .C) → (w 20 = .A) → (w 21 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h855 d bad x0 z
  have u69 : (¬ (w 17 = .A)) := fun z => h859 d bad z u74
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h384 d bad u74 x6 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h421 d bad x4 x3 x2 x1 z u171
  have u72 : (¬ (w 17 = .G)) := fun z => h281 d bad x5 z u145
  have u71 : (¬ (w 17 = .C)) := fun z => h377 d bad z x7 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h963 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 17 = .U) → (¬ (w 14 = .U)) → (¬ (w 14 = .A)) → (w 16 = .C) → (w 20 = .U) → (w 19 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h299 d bad x0 x5 z)
  have u148 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h291 d bad x0 x1 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u153 : (¬ (Compatible (w 14) (w 16))) := fun z => h487 d bad u148 z
  have u59 : (¬ (w 14 = .C)) := fun z => h325 d bad z x6 u156
  have u60 : (¬ (w 14 = .G)) := fun z => h314 d bad z x4 u153
  exact h15 d bad x3 x2 u59 u60

private theorem h964 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (w 16 = .C) → (w 20 = .U) → (w 12 = .C) → False := by
  intro x0 x1 x2 x3
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z x3
  have u55 : (¬ (w 13 = .C)) := fun z => h676 d bad x1 z
  have u58 : (¬ (w 14 = .U)) := fun z => h933 d bad z u55 u56
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z u56 u55
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad x1 z)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad x3 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h963 d bad z x0 u58 u57 x1 x2 u80
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h48 d bad u54 z)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h347 d bad u61 x2 z)
  have u160 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h339 d bad u61 x0 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u155 : (¬ (Compatible (w 14) (w 18))) := fun z => h498 d bad z u160
  have u60 : (¬ (w 14 = .G)) := fun z => h273 d bad x3 z u143
  have u59 : (¬ (w 14 = .C)) := fun z => h321 d bad z u76 u155
  exact h15 d bad u57 u58 u59 u60

private theorem h965 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 3 = .A) → (w 2 = .G) → (w 1 = .G) → (w 9 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u99 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h98 d bad x3 x0 z)
  have u104 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h118 d bad x2 x0 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h444 d bad u99 z
  have u110 : (¬ (Compatible (w 3) (w 5))) := fun z => h447 d bad u104 z
  have u30 : (¬ (w 7 = .U)) := fun z => h212 d bad z x4 u128
  have u22 : (¬ (w 5 = .U)) := fun z => h139 d bad x1 z u110
  have u21 : (¬ (w 5 = .A)) := fun z => h35 d bad z u30
  exact h689 d bad x0 u22 u21

private theorem h966 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (Compatible (w 17) (w 20)) → (Compatible (w 16) (w 21)) → (w 9 = .A) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x4 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x4 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u6 : (¬ (w 1 = .U)) := fun z => h812 d bad z x3
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x4 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x4
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x4 u51 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h206 d bad x0 u43 z)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h198 d bad x0 u35 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h424 d bad u92 u101 u126 z x2 x1
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u30 : (¬ (w 7 = .U)) := fun z => h212 d bad z x3 u128
  have u22 : (¬ (w 5 = .U)) := fun z => h184 d bad z x3 u121
  have u21 : (¬ (w 5 = .A)) := fun z => h35 d bad z u30
  exact h654 d bad x0 u22 u21

private theorem h972 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 17 = .G) → (w 16 = .A) → (¬ (w 13 = .G)) → False := by
  intro x0 x1 x2 x3
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h312 d bad x0 x2 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h933 d bad x0 z x3)
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  exact h293 d bad u55 x1 u148

private theorem h975 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 15) (w 20)) → (Compatible (w 2) (w 10)) → (Compatible (w 3) (w 9)) → (Compatible (w 1) (w 11)) → (¬ (w 14 = .A)) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x6 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x6 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x6 u51 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z x0
  have u158 : (¬ (Compatible (w 14) (w 21))) := fun z => h411 d bad u92 x3 x1 x2 z x0
  have u60 : (¬ (w 14 = .G)) := fun z => h273 d bad u51 z u143
  have u59 : (¬ (w 14 = .C)) := fun z => h333 d bad z u88 u158
  exact h15 d bad x4 x5 u59 u60

private theorem h976 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (Compatible (w 2) (w 10)) → (Compatible (w 3) (w 9)) → (w 20 = .U) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x5 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x5 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x5 u51 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h856 d bad x0 z
  have u70 : (¬ (w 17 = .U)) := fun z => h860 d bad z u73
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h383 d bad u73 x3 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h413 d bad u92 x4 x1 x2 z u171
  have u72 : (¬ (w 17 = .G)) := fun z => h281 d bad u51 z u145
  have u71 : (¬ (w 17 = .C)) := fun z => h377 d bad z u88 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h977 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 2) (w 10)) → (Compatible (w 3) (w 9)) → (w 20 = .U) → (Compatible (w 1) (w 11)) → (¬ (w 13 = .C)) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x6 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x6 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z u56 x4
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z u51
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x6 u51 z)
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h975 d bad z x0 x1 x3 u57 x5 x6
  have u61 : (¬ (w 15 = .A)) := fun z => h347 d bad z x2 u162
  have u54 : (¬ (w 13 = .U)) := fun z => h48 d bad z u61
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 x4 u56)
  have u65 : (¬ (w 16 = .A)) := fun z => h619 d bad u53 z
  have u66 : (¬ (w 16 = .U)) := fun z => h976 d bad z x0 x1 x2 x3 x6
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h361 d bad u67 u88 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h964 d bad z u67 x2 u51
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h412 d bad u92 x3 x0 x1 u165 z
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h623 d bad u67 z u70)
  exact h371 d bad u69 x2 u168

private theorem h978 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (¬ (w 3 = .A)) → (w 9 = .U) → (Compatible (w 17) (w 20)) → (Compatible (w 16) (w 21)) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x6
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x6 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x6 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z x2
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x6 u51 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h820 d bad z x0
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h175 d bad x0 x2 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h416 d bad u92 x5 z u119 x4 x3
  have u15 : (¬ (w 3 = .C)) := fun z => h90 d bad u8 z u97
  have u16 : (¬ (w 3 = .G)) := fun z => h162 d bad z u43 u115
  exact h4 d bad x1 u14 u15 u16

private theorem h979 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (¬ (w 5 = .A)) → (w 1 = .G) → (w 9 = .U) → False := by
  intro x0 x1 x2 x3
  have u99 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h98 d bad x2 x0 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h689 d bad x0 z x1)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h444 d bad u99 z
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad u22 z)
  exact h211 d bad u29 x3 u128

private theorem h980 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (w 3 = .C) → (w 2 = .A) → (w 9 = .U) → (Compatible (w 17) (w 20)) → (Compatible (w 16) (w 21)) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x7
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x7 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x7 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z x3
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad x2 z
  have u27 : (¬ (w 6 = .C)) := fun z => h979 d bad z u21 u8 x3
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z u8
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x7 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x7 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x7 u51 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h586 d bad u27 x0 z u23)
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h190 d bad u24 u43 z)
  have u110 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h141 d bad x1 u24 z)
  have u125 : (¬ (Compatible (w 6) (w 9))) := fun z => h420 d bad u92 x6 u122 z x5 x4
  have u104 : (¬ (Compatible (w 2) (w 6))) := fun z => h447 d bad z u110
  have u25 : (¬ (w 6 = .A)) := fun z => h199 d bad z x3 u125
  have u26 : (¬ (w 6 = .U)) := fun z => h115 d bad x2 z u104
  exact h7 d bad u25 u26 u27 x0

private theorem h981 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .U) → (Compatible (w 17) (w 20)) → (Compatible (w 16) (w 21)) → (¬ (w 2 = .G)) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x5 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x5 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x5 u51 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x5
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x5 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z x0
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z u8
  have u13 : (¬ (w 3 = .A)) := fun z => h927 d bad z x3 u11
  have u17 : (¬ (w 4 = .A)) := fun z => h978 d bad z u13 x0 x1 x2 x4 x5
  have u10 : (¬ (w 2 = .U)) := fun z => h32 d bad z u17
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x3)
  have u14 : (¬ (w 3 = .U)) := fun z => h815 d bad u9 z
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad u9 z
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h123 d bad u9 x0 z)
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u16 : (¬ (w 3 = .G)) := fun z => h154 d bad z u35 u113
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h980 d bad z u15 u9 x0 x1 x2 x4 x5)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h654 d bad u28 z u21)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h206 d bad u28 u43 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad u22 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h424 d bad u92 x4 u126 z x2 x1
  exact h211 d bad u29 x0 u128

private theorem h982 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (¬ (w 3 = .A)) → (w 9 = .A) → (Compatible (w 17) (w 20)) → (Compatible (w 16) (w 21)) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x6
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x6 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x6 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h812 d bad z x2
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x6 u51 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h815 d bad x0 z
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h176 d bad u18 x2 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h416 d bad u92 x5 z u119 x4 x3
  have u15 : (¬ (w 3 = .C)) := fun z => h90 d bad u8 z u97
  have u16 : (¬ (w 3 = .G)) := fun z => h162 d bad z u43 u115
  exact h4 d bad x1 u14 u15 u16

private theorem h983 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .A)) → (¬ (w 3 = .G)) → (¬ (w 5 = .U)) → (w 9 = .A) → (Compatible (w 17) (w 20)) → (Compatible (w 16) (w 21)) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x7
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x7 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x7 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h812 d bad z x3
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z u8
  have u28 : (¬ (w 6 = .G)) := fun z => h966 d bad z x4 x5 x3 x7
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x7 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x7 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x7 u51 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z x2 x0
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x0 x2 u23 z)
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h190 d bad u24 u43 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h929 d bad x1 u24 z u8 x3
  have u125 : (¬ (Compatible (w 6) (w 9))) := fun z => h420 d bad u92 x6 u122 z x5 x4
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  exact h200 d bad u26 x3 u125

private theorem h984 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (¬ (w 2 = .G)) → (w 20 = .U) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x4 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x4 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x4
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x4 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h361 d bad x0 u88 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h964 d bad z x0 x2 u51
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h623 d bad x0 z u70)
  have u168 : (Compatible (w 17) (w 20)) := Classical.byContradiction (fun z => h371 d bad u69 x2 z)
  have u38 : (¬ (w 9 = .U)) := fun z => h981 d bad z u168 u165 x1 x3 x4
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u6 : (¬ (w 1 = .U)) := fun z => h812 d bad z u37
  have u28 : (¬ (w 6 = .G)) := fun z => h966 d bad z u168 u165 u37 x4
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z u8
  have u13 : (¬ (w 3 = .A)) := fun z => h927 d bad z x1 u11
  have u9 : (¬ (w 2 = .A)) := fun z => h982 d bad z u13 u37 u168 u165 x3 x4
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x1)
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad u10 z
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h124 d bad u10 u37 z)
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u16 : (¬ (w 3 = .G)) := fun z => h154 d bad z u35 u113
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h983 d bad z u16 u22 u37 u168 u165 x3 x4)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad u21 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h823 d bad u21 z
  have u25 : (¬ (w 6 = .A)) := fun z => h827 d bad z u30
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h212 d bad u30 u37 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 u26 z u28)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  exact h98 d bad u8 u27 u99

private theorem h985 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .A) → (¬ (w 16 = .C)) → (¬ (w 16 = .G)) → False := by
  intro x0 x1 x2
  have u66 : (¬ (w 16 = .U)) := fun z => h856 d bad z x0
  have u74 : (¬ (w 18 = .U)) := fun z => h859 d bad x0 z
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z u66 x1 x2)
  exact h51 d bad u65 u74

private theorem h987 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .A) → (¬ (w 6 = .G)) → (w 1 = .G) → (w 9 = .A) → False := by
  intro x0 x1 x2 x3
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h823 d bad x0 z
  have u25 : (¬ (w 6 = .A)) := fun z => h827 d bad z u30
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h212 d bad u30 x3 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 u26 z x1)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  exact h98 d bad x2 u27 u99

private theorem h988 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (¬ (w 3 = .G)) → (¬ (w 5 = .U)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → (w 9 = .A) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x7
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x7 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x7 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h812 d bad z x5
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z u8
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x7 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x7 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x7 u51 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h987 d bad z x0 u8 x5
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z x2 u21
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 x2 u23 z)
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h190 d bad u24 u43 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h929 d bad x1 u24 z u8 x5
  have u125 : (¬ (Compatible (w 6) (w 9))) := fun z => h419 d bad u92 x6 u122 z x3 x4
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 x0)
  exact h200 d bad u26 x5 u125

private theorem h989 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 15) (w 20)) → (w 9 = .A) → (¬ (w 2 = .G)) → (Compatible (w 1) (w 11)) → (¬ (w 14 = .A)) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x6
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x6 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x6 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h812 d bad z x1
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z u8
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x6 u51 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z x0
  have u60 : (¬ (w 14 = .G)) := fun z => h273 d bad u51 z u143
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad x4 x5 z u60)
  have u158 : (Compatible (w 14) (w 21)) := Classical.byContradiction (fun z => h333 d bad u59 u88 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h560 d bad z u43 x1 u8 x3 u92 u158 x0
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x2)
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad u10 z
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h124 d bad u10 x1 z)
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u16 : (¬ (w 3 = .G)) := fun z => h154 d bad z u35 u113
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h988 d bad z u16 u22 u158 x0 x1 x3 x6)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h206 d bad u28 u43 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h654 d bad u28 u22 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h423 d bad u92 x3 u126 z u158 x0
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad u21 z)
  exact h212 d bad u30 x1 u128

private theorem h990 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (Compatible (w 17) (w 21)) → (Compatible (w 18) (w 20)) → (w 9 = .A) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x5
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x5 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x5 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h812 d bad z x3
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x5 u51 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h206 d bad x0 u43 z)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h198 d bad x0 u35 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h425 d bad u92 x4 u126 z x1 x2
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u30 : (¬ (w 7 = .U)) := fun z => h212 d bad z x3 u128
  have u22 : (¬ (w 5 = .U)) := fun z => h184 d bad z x3 u121
  have u21 : (¬ (w 5 = .A)) := fun z => h35 d bad z u30
  exact h654 d bad x0 u22 u21

private theorem h991 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (Compatible (w 17) (w 21)) → (Compatible (w 18) (w 20)) → (w 9 = .A) → (¬ (w 2 = .G)) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x6
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x6 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x6 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h812 d bad z x3
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z u8
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x6 u51 z)
  have u113 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h154 d bad x0 u35 z)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h162 d bad x0 u43 z)
  have u106 : (¬ (Compatible (w 2) (w 9))) := fun z => h453 d bad z u113
  have u119 : (¬ (Compatible (w 4) (w 9))) := fun z => h417 d bad u92 x5 u115 z x1 x2
  have u10 : (¬ (w 2 = .U)) := fun z => h124 d bad z x3 u106
  have u18 : (¬ (w 4 = .U)) := fun z => h176 d bad z x3 u119
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x4)
  exact h31 d bad u9 u18

private theorem h992 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .A) → (¬ (w 2 = .G)) → (w 20 = .U) → (Compatible (w 1) (w 11)) → (¬ (w 13 = .C)) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x6 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x6 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z u51
  have u67 : (¬ (w 16 = .C)) := fun z => h984 d bad z x1 x2 x3 x6
  have u69 : (¬ (w 17 = .A)) := fun z => h985 d bad z u67 u68
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z u56 x4
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x6 u51 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x6
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x6 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h812 d bad z x0
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z u8
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h989 d bad z x0 x1 x3 u57 x5 x6
  have u61 : (¬ (w 15 = .A)) := fun z => h347 d bad z x2 u162
  have u54 : (¬ (w 13 = .U)) := fun z => h48 d bad z u61
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 x4 u56)
  have u65 : (¬ (w 16 = .A)) := fun z => h619 d bad u53 z
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad u66 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h860 d bad z u73
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h383 d bad u73 x2 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u72 : (¬ (w 17 = .G)) := fun z => h281 d bad u51 z u145
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  have u169 : (Compatible (w 17) (w 21)) := Classical.byContradiction (fun z => h377 d bad u71 u88 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h990 d bad z u169 u171 x0 x3 x6
  have u21 : (¬ (w 5 = .A)) := fun z => h987 d bad z u28 u8 x0
  have u16 : (¬ (w 3 = .G)) := fun z => h991 d bad z u169 u171 x0 x1 x3 x6
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h939 d bad x1 z u16 u8 x0)
  have u22 : (¬ (w 5 = .U)) := fun z => h532 d bad u10 z
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 u23 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h190 d bad u24 u43 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h929 d bad u16 u24 z u8 x0
  have u125 : (¬ (Compatible (w 6) (w 9))) := fun z => h421 d bad u92 x3 u122 z u169 u171
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  exact h200 d bad u26 x0 u125

private theorem h993 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (¬ (w 3 = .G)) → (¬ (w 3 = .A)) → (w 1 = .G) → (w 9 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u14 : (¬ (w 3 = .U)) := fun z => h820 d bad z x0
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h175 d bad x0 x4 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad x2 u14 z x1)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  exact h90 d bad x3 u15 u97

private theorem h994 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .G) → (¬ (w 6 = .A)) → (¬ (w 6 = .C)) → (w 3 = .C) → (w 2 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u110 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h141 d bad x3 x0 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h830 d bad z u31
  have u104 : (¬ (Compatible (w 2) (w 6))) := fun z => h447 d bad z u110
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad x1 z x2 u28)
  exact h115 d bad x4 u26 u104

private theorem h995 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .G)) → (¬ (w 5 = .A)) → (Compatible (w 18) (w 20)) → (Compatible (w 17) (w 21)) → (w 9 = .U) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x6
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x6 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x6 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z x4
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h979 d bad z x1 u8 x4
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z u8
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x6 u51 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h586 d bad u27 z x0 u23)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad x1 z u23 x0)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h206 d bad u28 u43 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad u22 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h425 d bad u92 x5 u126 z x3 x2
  exact h211 d bad u29 x4 u128

private theorem h996 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (Compatible (w 18) (w 20)) → (Compatible (w 17) (w 21)) → (w 9 = .U) → (¬ (w 2 = .G)) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x6
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x6 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x6 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z x3
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z u8
  have u13 : (¬ (w 3 = .A)) := fun z => h927 d bad z x4 u11
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x6 u51 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h993 d bad z x0 u13 u8 x3
  have u10 : (¬ (w 2 = .U)) := fun z => h32 d bad z u17
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x4)
  have u14 : (¬ (w 3 = .U)) := fun z => h815 d bad u9 z
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad u9 z
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z x0)
  have u27 : (¬ (w 6 = .C)) := fun z => h979 d bad z u21 u8 x3
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h995 d bad z u21 x1 x2 x3 x5 x6)
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h190 d bad u24 u43 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h994 d bad u24 z u27 u15 u9)
  have u125 : (¬ (Compatible (w 6) (w 9))) := fun z => h421 d bad u92 x5 u122 z x2 x1
  exact h199 d bad u25 x3 u125

private theorem h997 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (w 9 = .U) → (¬ (w 2 = .G)) → (w 20 = .U) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x5
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x5 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x5 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z x1
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z u8
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h984 d bad z x2 x3 x4 x5
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z u51
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x5 u51 z)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad u51 z)
  have u167 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h369 d bad x0 u80 z)
  have u169 : (Compatible (w 17) (w 21)) := Classical.byContradiction (fun z => h377 d bad x0 u88 z)
  have u164 : (¬ (Compatible (w 16) (w 20))) := fun z => h501 d bad z u167
  have u65 : (¬ (w 16 = .A)) := fun z => h355 d bad z x3 u164
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad u66 z)
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h383 d bad u73 x3 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h996 d bad z u171 u169 x1 x2 x4 x5)
  have u113 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h154 d bad u16 u35 z)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h162 d bad u16 u43 z)
  have u106 : (¬ (Compatible (w 2) (w 9))) := fun z => h453 d bad z u113
  have u119 : (¬ (Compatible (w 4) (w 9))) := fun z => h417 d bad u92 x4 u115 z u169 u171
  have u9 : (¬ (w 2 = .A)) := fun z => h123 d bad z x1 u106
  have u17 : (¬ (w 4 = .A)) := fun z => h175 d bad z x1 u119
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x2)
  exact h32 d bad u10 u17

private theorem h998 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (¬ (w 16 = .C)) → (¬ (w 16 = .G)) → False := by
  intro x0 x1 x2
  have u65 : (¬ (w 16 = .A)) := fun z => h855 d bad z x0
  have u73 : (¬ (w 18 = .A)) := fun z => h860 d bad x0 z
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z x1 x2)
  exact h52 d bad u66 u73

private theorem h999 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .A) → (¬ (w 5 = .A)) → (Compatible (w 14) (w 21)) → (Compatible (w 15) (w 20)) → (w 9 = .U) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x6
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x6 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x6 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z x4
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z u8
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x6 u51 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h824 d bad z x0
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h199 d bad x0 x4 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x1 u22 u23 z)
  have u122 : (¬ (Compatible (w 5) (w 10))) := fun z => h419 d bad u92 x5 z u125 x2 x3
  exact h190 d bad u24 u43 u122

private theorem h1000 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .G)) → (w 20 = .U) → (Compatible (w 1) (w 11)) → (¬ (w 13 = .C)) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x5 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x5 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z u56 x3
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z u51
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x5 u51 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x5
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x5 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u67 : (¬ (w 16 = .C)) := fun z => h984 d bad z x0 x1 x2 x5
  have u69 : (¬ (w 17 = .A)) := fun z => h985 d bad z u67 u68
  have u37 : (¬ (w 9 = .A)) := fun z => h992 d bad z x0 x1 x2 x3 x4 x5
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z u38
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z u8
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z u8
  have u13 : (¬ (w 3 = .A)) := fun z => h927 d bad z x0 u11
  have u71 : (¬ (w 17 = .C)) := fun z => h997 d bad z u38 x0 x1 x2 x5
  have u70 : (¬ (w 17 = .U)) := fun z => h998 d bad z u67 u68
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad u69 u70 u71 z)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad u51 u72 z)
  have u171 : (¬ (Compatible (w 18) (w 20))) := fun z => h484 d bad u145 z
  have u73 : (¬ (w 18 = .A)) := fun z => h383 d bad z x1 u171
  have u66 : (¬ (w 16 = .U)) := fun z => h52 d bad z u73
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z u66 u67 u68)
  have u53 : (¬ (w 13 = .A)) := fun z => h619 d bad z u65
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z x3 u56)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h48 d bad u54 z)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h347 d bad u61 x1 z)
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u60 : (¬ (w 14 = .G)) := fun z => h273 d bad u51 z u143
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 x4 z u60)
  have u158 : (Compatible (w 14) (w 21)) := Classical.byContradiction (fun z => h333 d bad u59 u88 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h558 d bad z u43 u38 u8 x2 u92 u158 u162
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x0)
  have u14 : (¬ (w 3 = .U)) := fun z => h815 d bad u9 z
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad u9 z
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h123 d bad u9 u38 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h979 d bad z u21 u8 u38
  have u113 : (¬ (Compatible (w 3) (w 8))) := fun z => h453 d bad u106 z
  have u16 : (¬ (w 3 = .G)) := fun z => h154 d bad z u35 u113
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u25 : (¬ (w 6 = .A)) := fun z => h999 d bad z u21 u158 u162 u38 x2 x5
  have u24 : (¬ (w 5 = .G)) := fun z => h994 d bad z u25 u27 u15 u9
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h586 d bad u27 z u24 u23)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h206 d bad u28 u43 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad u22 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h423 d bad u92 x2 u126 z u158 u162
  exact h211 d bad u29 u38 u128

private theorem h1001 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .A)) → (w 1 = .G) → (w 3 = .U) → (w 9 = .U) → (w 2 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z x1
  have u24 : (¬ (w 5 = .G)) := fun z => h556 d bad x4 z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad x4 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h979 d bad z x0 x1 x3
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad x0 z u23 u24)
  exact h576 d bad u22 u27 x2 u19

private theorem h1002 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .U) → (¬ (Compatible (w 3) (w 9))) → (w 2 = .G) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad x2 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h822 d bad z u19
  have u24 : (¬ (w 5 = .G)) := fun z => h556 d bad x2 z
  have u15 : (¬ (w 3 = .C)) := fun z => h818 d bad x2 z
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x3
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x3 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x3 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z x0
  have u13 : (¬ (w 3 = .A)) := fun z => h155 d bad z x0 x1
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z u8
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h1001 d bad z u8 u14 x0 x2)
  have u121 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h183 d bad u21 x0 z)
  have u110 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h140 d bad u14 u21 z)
  have u124 : (¬ (Compatible (w 6) (w 8))) := fun z => h461 d bad u121 z
  have u104 : (¬ (Compatible (w 2) (w 6))) := fun z => h447 d bad z u110
  have u28 : (¬ (w 6 = .G)) := fun z => h198 d bad z u35 u124
  have u27 : (¬ (w 6 = .C)) := fun z => h118 d bad x2 z u104
  exact h586 d bad u27 u28 u24 u23

private theorem h1003 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .U) → (Compatible (w 1) (w 11)) → (¬ (w 13 = .C)) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x4
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x4 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x4 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1000 d bad z x0 x1 x2 x3 x4)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad u12 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h818 d bad u12 z
  have u24 : (¬ (w 5 = .G)) := fun z => h556 d bad u12 z
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h130 d bad u12 u43 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h822 d bad z u19
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h977 d bad u107 z x0 x1 x2 x3 x4
  have u38 : (¬ (w 9 = .U)) := fun z => h1002 d bad z u114 u12 x4
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u6 : (¬ (w 1 = .U)) := fun z => h812 d bad z u37
  have u14 : (¬ (w 3 = .U)) := fun z => h156 d bad z u37 u114
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z u8
  have u27 : (¬ (w 6 = .C)) := fun z => h965 d bad z u13 u12 u8 u37
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h586 d bad u27 z u24 u23)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h198 d bad u28 u35 z)
  have u117 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h169 d bad u19 u28 z)
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u112 : (¬ (Compatible (w 3) (w 7))) := fun z => h458 d bad z u117
  have u22 : (¬ (w 5 = .U)) := fun z => h184 d bad z u37 u121
  have u30 : (¬ (w 7 = .U)) := fun z => h147 d bad u13 z u112
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h654 d bad u28 u22 z)
  exact h35 d bad u21 u30

private theorem h1004 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .A) → (w 9 = .A) → (w 20 = .A) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x4
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x4 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x4 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h812 d bad z x1
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x4 u51 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h987 d bad x0 z u8 x1)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h212 d bad u30 x1 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h206 d bad u28 u43 z)
  exact h923 d bad u47 u126 u128 x3 u92 x2

private theorem h1005 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .A) → (Compatible (w 1) (w 11)) → (¬ (w 13 = .C)) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x4 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x4 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u82 : (¬ (w 20 = .U)) := fun z => h1003 d bad z x1 x2 x3 x4
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z u56 x2
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z u51
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x4 u51 z)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad u51 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x4
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x4 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h812 d bad z x0
  have u16 : (¬ (w 3 = .G)) := fun z => h935 d bad z x1 u92 u81 x0 x4
  have u22 : (¬ (w 5 = .U)) := fun z => h943 d bad z x1 u92 u81 x0 x4
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z u8
  have u21 : (¬ (w 5 = .A)) := fun z => h1004 d bad z x0 u81 x1 x4
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u12 : (¬ (w 2 = .G)) := fun z => h556 d bad z u24
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h190 d bad u24 u43 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h929 d bad u16 u24 z u8 x0
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h989 d bad z x0 u12 x1 u57 x3 x4
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h200 d bad u26 x0 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h348 d bad z u81 u162
  have u66 : (¬ (w 16 = .U)) := fun z => h946 d bad z u125 u122 x1 u92 u51 u81 u88
  have u65 : (¬ (w 16 = .A)) := fun z => h947 d bad z u125 u122 x1 u92 u51 u81 u88
  have u53 : (¬ (w 13 = .A)) := fun z => h47 d bad z u62
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z x2 u56)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad u67 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h857 d bad u67 z
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h361 d bad u67 u88 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h920 d bad u54 x3 z u57 u67 u80 u81
  have u71 : (¬ (w 17 = .C)) := fun z => h861 d bad z u76
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h983 d bad u21 u16 u22 x0 z u165 x1 x4
  exact h372 d bad u70 u81 u168

private theorem h1006 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (Compatible (w 0) (w 7)) → (w 5 = .G) → (Compatible (w 8) (w 21)) → (w 1 = .G) → (Compatible (w 9) (w 20)) → (w 9 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z x4
  have u12 : (¬ (w 2 = .G)) := fun z => h556 d bad z x2
  have u13 : (¬ (w 3 = .A)) := fun z => h927 d bad z u12 u11
  have u27 : (¬ (w 6 = .C)) := fun z => h826 d bad x2 z
  have u17 : (¬ (w 4 = .A)) := fun z => h993 d bad z x0 u13 x4 x6
  have u10 : (¬ (w 2 = .U)) := fun z => h32 d bad z u17
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h31 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h815 d bad u9 z
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z x0)
  have u97 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h90 d bad x4 u15 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h994 d bad x2 z u27 u15 u9)
  have u117 : (¬ (Compatible (w 4) (w 6))) := fun z => h408 d bad x1 u97 z x3 x5
  exact h168 d bad u18 u25 u117

private theorem h1007 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .G) → (w 9 = .U) → (w 20 = .A) → (Compatible (w 1) (w 11)) → (¬ (w 14 = .A)) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x6 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x6 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x6
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x6 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z x1
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u131 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h225 d bad u35 u88 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z u8
  have u134 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h236 d bad x1 x2 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x6 u51 z)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad u51 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h826 d bad x0 z
  have u12 : (¬ (w 2 = .G)) := fun z => h556 d bad z x0
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h190 d bad x0 u43 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h830 d bad z u31
  have u90 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h62 d bad x6 u31 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h1006 d bad z u90 x0 u131 u8 u134 x1)
  have u113 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h154 d bad u16 u35 z)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h162 d bad u16 u43 z)
  have u112 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h150 d bad u16 u31 z)
  have u106 : (¬ (Compatible (w 2) (w 9))) := fun z => h453 d bad z u113
  have u117 : (¬ (Compatible (w 4) (w 6))) := fun z => h458 d bad u112 z
  have u9 : (¬ (w 2 = .A)) := fun z => h123 d bad z x1 u106
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad u10 z)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h175 d bad u17 x1 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h167 d bad u17 z u117
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h940 d bad u119 u115 z x3 u92 u51 x2 u88)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h934 d bad z u119 u115 x3 u92 u51 x2 u88)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad u67 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h857 d bad u67 z
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h361 d bad u67 u88 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h920 d bad u54 x5 z x4 u67 u80 x2
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h199 d bad u25 x1 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h861 d bad z u76
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h420 d bad u92 x3 u122 u125 u165 z
  exact h372 d bad u70 x2 u168

private theorem h1008 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (¬ (w 2 = .G)) → (w 9 = .U) → (w 20 = .A) → (Compatible (w 1) (w 11)) → (¬ (w 14 = .A)) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x7
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x7 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x7 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z x2
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z u8
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x7 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x7 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x7 u51 z)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad u51 z)
  have u113 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h154 d bad x0 u35 z)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h162 d bad x0 u43 z)
  have u106 : (¬ (Compatible (w 2) (w 9))) := fun z => h453 d bad z u113
  have u9 : (¬ (w 2 = .A)) := fun z => h123 d bad z x2 u106
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x1)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad u10 z)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h175 d bad u17 x2 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h940 d bad u119 u115 z x4 u92 u51 x3 u88)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h934 d bad z u119 u115 x4 u92 u51 x3 u88)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad u67 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h857 d bad u67 z
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h361 d bad u67 u88 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h920 d bad u54 x6 z x5 u67 u80 x3
  have u71 : (¬ (w 17 = .C)) := fun z => h861 d bad z u76
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h981 d bad x2 z u165 x1 x4 x7
  exact h372 d bad u70 x3 u168

private theorem h1009 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .A)) → (¬ (w 5 = .G)) → (w 9 = .U) → (w 20 = .A) → (Compatible (w 1) (w 11)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x5
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x5 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x5 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z x2
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z u8
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x5 u51 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h979 d bad z x0 u8 x2
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad x0 z u23 x1)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h586 d bad u27 z x1 u23)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad u22 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h206 d bad u28 u43 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h211 d bad u29 x2 z)
  exact h923 d bad u47 u126 u128 x4 u92 x3

private theorem h1010 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .G)) → (w 9 = .U) → (w 20 = .A) → (Compatible (w 1) (w 11)) → (¬ (w 14 = .A)) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u24 : (¬ (w 5 = .G)) := fun z => h1007 d bad z x1 x2 x3 x4 x5 x6
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h1009 d bad z u24 x1 x2 x3 x6)
  have u9 : (¬ (w 2 = .A)) := fun z => h538 d bad z u21
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x6
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x6 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x6 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u33 : (¬ (w 8 = .A)) := fun z => h831 d bad z x1
  have u6 : (¬ (w 1 = .U)) := fun z => h28 d bad z u33
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z u8
  have u13 : (¬ (w 3 = .A)) := fun z => h927 d bad z x0 u11
  have u16 : (¬ (w 3 = .G)) := fun z => h1008 d bad z x0 x1 x2 x3 x4 x5 x6
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 x0)
  have u17 : (¬ (w 4 = .A)) := fun z => h993 d bad z u16 u13 u8 x1
  exact h32 d bad u10 u17

private theorem h1011 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 11)) → (¬ (w 13 = .C)) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x3 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x3 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u57 : (¬ (w 14 = .A)) := fun z => h878 d bad z u56 x1
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z u51
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x3 u51 z)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad u51 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x3 z
  have u82 : (¬ (w 20 = .U)) := fun z => h1003 d bad z x0 x1 x2 x3
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u37 : (¬ (w 9 = .A)) := fun z => h1005 d bad z x0 x1 x2 x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1010 d bad z u38 u81 x0 u57 x2 x3)
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h130 d bad u12 u43 z)
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h1002 d bad u38 z u12 x3)
  have u65 : (¬ (w 16 = .A)) := fun z => h941 d bad z u114 u107 x0 u92 u51 u81 u88
  have u66 : (¬ (w 16 = .U)) := fun z => h944 d bad u114 z u107 x0 u92 u51 u81 u88
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h975 d bad z u107 u114 x0 u57 x2 x3
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u62 : (¬ (w 15 = .U)) := fun z => h348 d bad z u81 u162
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h361 d bad u67 u88 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h47 d bad z u62
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h412 d bad u92 x0 u107 u114 u165 z
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z x1 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h372 d bad z u81 u168
  have u69 : (¬ (w 17 = .A)) := fun z => h920 d bad u54 x2 z u57 u67 u80 u81
  exact h623 d bad u67 u69 u70

private theorem h1012 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 0 = .G) → False := by
  intro x0 x1
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x1 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x1 z
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h812 d bad x0 z
  have u38 : (¬ (w 9 = .U)) := fun z => h831 d bad u33 z
  exact h10 d bad u37 u38 u39 u40

private theorem h1013 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .A) → (w 9 = .A) → (¬ (w 16 = .C)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x3
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x3 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x3 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h1012 d bad z x3
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z u8
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z u51
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x3 u51 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h935 d bad z u101 u92 x0 x1 x3
  have u22 : (¬ (w 5 = .U)) := fun z => h943 d bad z u101 u92 x0 x1 x3
  have u21 : (¬ (w 5 = .A)) := fun z => h1004 d bad z x1 x0 u101 x3
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 u23 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h190 d bad u24 u43 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h929 d bad u16 u24 z u8 x1
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h200 d bad u26 x1 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h946 d bad z u125 u122 u101 u92 u51 x0 u88
  have u65 : (¬ (w 16 = .A)) := fun z => h947 d bad z u125 u122 u101 u92 u51 x0 u88
  exact h17 d bad u65 u66 x2 u68

private theorem h1014 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .G) → (¬ (w 3 = .G)) → (¬ (w 6 = .G)) → (Compatible (w 14) (w 20)) → (w 9 = .A) → (Compatible (w 13) (w 21)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x6 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x6 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x6
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x6 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h1012 d bad z x6
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x6 u51 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h826 d bad x0 z
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h190 d bad x0 u43 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h929 d bad x1 x0 z u8 x4
  have u125 : (¬ (Compatible (w 6) (w 9))) := fun z => h418 d bad u92 u101 u122 z x5 x3
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 x2)
  exact h200 d bad u26 x4 u125

private theorem h1015 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (¬ (w 6 = .G)) → (Compatible (w 14) (w 20)) → (w 9 = .A) → (Compatible (w 13) (w 21)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x5
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x5 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x5 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h1012 d bad z x5
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h987 d bad z x1 u8 x3
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z u8
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x5 u51 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h1014 d bad z x0 x1 x2 x3 x4 x5
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h586 d bad z x1 u24 u23)
  have u10 : (¬ (w 2 = .U)) := fun z => h532 d bad z u22
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h939 d bad z u10 x0 u8 x3)
  have u15 : (¬ (w 3 = .C)) := fun z => h818 d bad u12 z
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h130 d bad u12 u43 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h965 d bad u27 z u12 u8 x3
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 x0)
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h410 d bad u92 u101 u107 z x4 x2
  exact h156 d bad u14 x3 u114

private theorem h1017 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (Compatible (w 14) (w 20)) → (w 9 = .A) → (Compatible (w 13) (w 21)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x4 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x4 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x4
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x4 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h1012 d bad z x4
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z u8
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x4 u51 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h822 d bad x0 z
  have u113 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h154 d bad x0 u35 z)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h162 d bad x0 u43 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h34 d bad z u19
  have u106 : (¬ (Compatible (w 2) (w 9))) := fun z => h453 d bad z u113
  have u119 : (¬ (Compatible (w 4) (w 9))) := fun z => h414 d bad u92 u101 u115 z x3 x1
  have u10 : (¬ (w 2 = .U)) := fun z => h124 d bad z x2 u106
  have u18 : (¬ (w 4 = .U)) := fun z => h176 d bad z x2 u119
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  exact h31 d bad u9 u18

private theorem h1018 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .A) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x2 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x2 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x2
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x2 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h1012 d bad z x2
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1011 d bad u101 z x1 x2)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h305 d bad u55 u88 z)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h621 d bad u55 x1 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h676 d bad z u55
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z u8
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x2 u51 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h1013 d bad z x0 u67 x2
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d bad u81 z u83 u84)
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h327 d bad u57 u82 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h1017 d bad z u157 x0 u151 x2
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h1015 d bad u16 z u157 x0 u151 x2)
  have u31 : (¬ (w 7 = .C)) := fun z => h830 d bad u28 z
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h206 d bad u28 u43 z)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h198 d bad u28 u35 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h38 d bad z u31
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h422 d bad u92 u101 u126 z u151 u157
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u30 : (¬ (w 7 = .U)) := fun z => h212 d bad z x0 u128
  have u22 : (¬ (w 5 = .U)) := fun z => h184 d bad z x0 u121
  have u21 : (¬ (w 5 = .A)) := fun z => h35 d bad z u30
  exact h6 d bad u21 u22 u23 u24

private theorem h1019 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (Compatible (w 14) (w 20)) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x3 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x3 z
  have u37 : (¬ (w 9 = .A)) := fun z => h1018 d bad z x2 x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x3
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h1012 d bad z x3
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1011 d bad u101 z x2 x3)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h305 d bad u55 u88 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x3 u51 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h206 d bad x0 u43 z)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h198 d bad x0 u35 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h422 d bad u92 u101 u126 z u151 x1
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u29 : (¬ (w 7 = .A)) := fun z => h211 d bad z u38 u128
  have u21 : (¬ (w 5 = .A)) := fun z => h183 d bad z u38 u121
  have u22 : (¬ (w 5 = .U)) := fun z => h36 d bad z u29
  exact h654 d bad x0 u22 u21

private theorem h1020 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (Compatible (w 14) (w 20)) → (¬ (w 3 = .G)) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u28 : (¬ (w 6 = .G)) := fun z => h1019 d bad z x1 x3 x4
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x4 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x4 z
  have u37 : (¬ (w 9 = .A)) := fun z => h1018 d bad z x3 x4
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x4
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h1012 d bad z x4
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1011 d bad u101 z x3 x4)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h305 d bad u55 u88 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h937 d bad z u8
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z u8
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x4 u51 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h586 d bad x0 u28 z u23)
  have u12 : (¬ (w 2 = .G)) := fun z => h556 d bad z u24
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h190 d bad u24 u43 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h927 d bad z u12 u11
  have u125 : (¬ (Compatible (w 6) (w 9))) := fun z => h418 d bad u92 u101 u122 z u151 x1
  have u17 : (¬ (w 4 = .A)) := fun z => h993 d bad z x2 u13 u8 u38
  have u25 : (¬ (w 6 = .A)) := fun z => h199 d bad z u38 u125
  have u10 : (¬ (w 2 = .U)) := fun z => h32 d bad z u17
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u14 : (¬ (w 3 = .U)) := fun z => h815 d bad u9 z
  have u15 : (¬ (w 3 = .C)) := fun z => h994 d bad u24 u25 x0 z u9
  exact h4 d bad u13 u14 u15 x2

private theorem h1021 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .G)) → (¬ (w 2 = .A)) → (¬ (w 3 = .G)) → (w 9 = .U) → (w 1 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z x4
  have u13 : (¬ (w 3 = .A)) := fun z => h927 d bad z x0 u11
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad x1 z u11 x0)
  have u17 : (¬ (w 4 = .A)) := fun z => h993 d bad z x2 u13 x4 x3
  exact h32 d bad u10 u17

private theorem h1022 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 14) (w 20)) → (¬ (w 3 = .G)) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x3 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x3 z
  have u37 : (¬ (w 9 = .A)) := fun z => h1018 d bad z x2 x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x3
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h1012 d bad z x3
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1011 d bad u101 z x2 x3)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h305 d bad u55 u88 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x3 u51 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1020 d bad z x0 x1 x2 x3)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h979 d bad u27 z u8 u38)
  have u9 : (¬ (w 2 = .A)) := fun z => h538 d bad z u21
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1021 d bad z u9 x1 u38 u8)
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h130 d bad u12 u43 z)
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h1002 d bad u38 z u12 x3)
  exact h410 d bad u92 u101 u107 u114 u151 x0

private theorem h1023 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 20 = .A) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x3 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x3 z
  have u37 : (¬ (w 9 = .A)) := fun z => h1018 d bad z x2 x3
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x3
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h1012 d bad z x3
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1011 d bad u101 z x2 x3)
  have u67 : (¬ (w 16 = .C)) := fun z => h676 d bad z u55
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z u51
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x3 u51 z)
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h130 d bad x0 u43 z)
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h1002 d bad u38 z x0 x3)
  have u65 : (¬ (w 16 = .A)) := fun z => h941 d bad z u114 u107 u101 u92 u51 x1 u88
  have u66 : (¬ (w 16 = .U)) := fun z => h944 d bad u114 z u107 u101 u92 u51 x1 u88
  exact h17 d bad u65 u66 u67 u68

private theorem h1024 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1 x2
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x2 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x2 z
  have u37 : (¬ (w 9 = .A)) := fun z => h1018 d bad z x1 x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x2 z
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x2
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h1012 d bad z x2
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1011 d bad u101 z x1 x2)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h621 d bad u55 x1 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u131 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h225 d bad u35 u88 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h1022 d bad z x0 x1 x2
  have u82 : (¬ (w 20 = .U)) := fun z => h327 d bad u57 z u157
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u134 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h236 d bad u38 u81 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h1023 d bad z u81 x1 x2
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h1021 d bad u12 z x0 u38 u8)
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad u9 z
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h1009 d bad u21 z u38 u81 u101 x2)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad u24 z)
  have u90 : (¬ (Compatible (w 0) (w 7))) := fun z => h1006 d bad x0 z u24 u131 u8 u134 u38
  exact h62 d bad x2 u31 u90

private theorem h1025 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .U)) → (w 0 = .G) → False := by
  intro x0 x1
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x1 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x1 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x1
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x1 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h1012 d bad z x1
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z u8
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x1 u51 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1011 d bad u101 z x0 x1)
  have u67 : (¬ (w 16 = .C)) := fun z => h676 d bad z u55
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h621 d bad u55 x0 z)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h305 d bad u55 u88 z)
  have u37 : (¬ (w 9 = .A)) := fun z => h1018 d bad z x0 x1
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h10 d bad u37 z u39 u40)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h1024 d bad z x0 x1)
  have u19 : (¬ (w 4 = .C)) := fun z => h822 d bad u16 z
  have u113 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h154 d bad u16 u35 z)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h162 d bad u16 u43 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h34 d bad z u19
  have u106 : (¬ (Compatible (w 2) (w 9))) := fun z => h453 d bad z u113
  have u9 : (¬ (w 2 = .A)) := fun z => h123 d bad z u38 u106
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad u10 z)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h175 d bad u17 u38 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h940 d bad u119 u115 u67 u101 u92 u51 z u88
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h414 d bad u92 u101 u115 u119 u151 z
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d bad u81 z u83 u84)
  exact h327 d bad u57 u82 u157

private theorem h1026 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (w 9 = .U) → (w 0 = .G) → False := by
  intro x0 x1 x2
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x2 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x2 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z u51
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h1025 d bad z x2)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h933 d bad u58 z u56)
  have u67 : (¬ (w 16 = .C)) := fun z => h676 d bad z u55
  have u70 : (¬ (w 17 = .U)) := fun z => h998 d bad z u67 u68
  have u69 : (¬ (w 17 = .A)) := fun z => h985 d bad z u67 u68
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x2
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x2 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h1012 d bad z x2
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h554 d bad z u8
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x2 u51 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h822 d bad x0 z
  have u113 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h154 d bad x0 u35 z)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h162 d bad x0 u43 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h34 d bad z u19
  have u106 : (¬ (Compatible (w 2) (w 9))) := fun z => h453 d bad z u113
  have u9 : (¬ (w 2 = .A)) := fun z => h123 d bad z x1 u106
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h32 d bad u10 z)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h175 d bad u17 x1 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h940 d bad u119 u115 u67 u101 u92 u51 z u88
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d bad u81 z u83 u84)
  have u71 : (¬ (w 17 = .C)) := fun z => h997 d bad z x1 u12 u82 u101 x2
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad u69 u70 u71 z)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad u51 u72 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h972 d bad u58 u72 z u56
  have u171 : (¬ (Compatible (w 18) (w 20))) := fun z => h484 d bad u145 z
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u73 : (¬ (w 18 = .A)) := fun z => h383 d bad z u82 u171
  exact h52 d bad u66 u73

private theorem h1027 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .U) → (¬ (w 2 = .G)) → (w 9 = .U) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x3 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x3 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z u51
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h1025 d bad z x3)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h933 d bad u58 z u56)
  have u67 : (¬ (w 16 = .C)) := fun z => h676 d bad z u55
  have u70 : (¬ (w 17 = .U)) := fun z => h998 d bad z u67 u68
  have u69 : (¬ (w 17 = .A)) := fun z => h985 d bad z u67 u68
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x3
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x3 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h1012 d bad z x3
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h997 d bad z x2 x1 x0 u101 x3
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad u69 u70 u71 z)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad u51 u72 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h972 d bad u58 u72 z u56
  have u171 : (¬ (Compatible (w 18) (w 20))) := fun z => h484 d bad u145 z
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u73 : (¬ (w 18 = .A)) := fun z => h383 d bad z x0 u171
  exact h52 d bad u66 u73

private theorem h1028 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .G)) → (w 9 = .U) → (w 0 = .G) → False := by
  intro x0 x1 x2
  have u16 : (¬ (w 3 = .G)) := fun z => h1026 d bad z x1 x2
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x2 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x2 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x2
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x2 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h1012 d bad z x2
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h30 d bad u8 z)
  have u131 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h225 d bad u35 u88 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h1021 d bad x0 z u16 x1 u8)
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad u9 z
  have u82 : (¬ (w 20 = .U)) := fun z => h1027 d bad z x0 x1 x2
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h21 d bad z u82 u83 u84)
  have u134 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h236 d bad x1 u81 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h1009 d bad u21 z x1 u81 u101 x2)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad u24 z)
  have u90 : (¬ (Compatible (w 0) (w 7))) := fun z => h1006 d bad u16 z u24 u131 u8 u134 x1
  exact h62 d bad x2 u31 u90

private theorem h1029 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .U) → (w 0 = .G) → False := by
  intro x0 x1
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x1 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x1 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z u51
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h1025 d bad z x1)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h933 d bad u58 z u56)
  have u67 : (¬ (w 16 = .C)) := fun z => h676 d bad z u55
  have u70 : (¬ (w 17 = .U)) := fun z => h998 d bad z u67 u68
  have u69 : (¬ (w 17 = .A)) := fun z => h985 d bad z u67 u68
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h305 d bad u55 u88 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h926 d bad z x1
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x1 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u5 : (¬ (w 1 = .A)) := fun z => h529 d bad z u40 u39
  have u6 : (¬ (w 1 = .U)) := fun z => h1012 d bad z x1
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h106 d bad u8 u47 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h70 d bad x1 u51 z)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad u51 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1028 d bad z x0 x1)
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h130 d bad u12 u43 z)
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h1002 d bad x0 z u12 x1)
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h410 d bad u92 u101 u107 u114 u151 z
  have u81 : (¬ (w 20 = .A)) := fun z => h328 d bad u58 z u157
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d bad u81 z u83 u84)
  have u66 : (¬ (w 16 = .U)) := fun z => h976 d bad z u107 u114 u82 u101 x1
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z u66 u67 u68)
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h355 d bad u65 u82 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h972 d bad u58 z u65 u56
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  exact h369 d bad u71 u80 u167

private theorem h1030 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 0 = .G) → False := by
  intro x0 x1
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x1 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x1 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h1025 d bad z x1)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h933 d bad u58 z u56)
  have u67 : (¬ (w 16 = .C)) := fun z => h676 d bad z u55
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x1 z
  have u38 : (¬ (w 9 = .U)) := fun z => h1029 d bad z x1
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u81 : (¬ (w 20 = .A)) := fun z => h1013 d bad z u37 u67 x1
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d bad u81 z u83 u84)
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z u51
  have u70 : (¬ (w 17 = .U)) := fun z => h998 d bad z u67 u68
  have u69 : (¬ (w 17 = .A)) := fun z => h985 d bad z u67 u68
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h45 d bad u51 z)
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h355 d bad x0 u82 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h972 d bad u58 z x0 u56
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  exact h369 d bad u71 u80 u167

private theorem h1031 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → False := by
  intro x0
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x0 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h810 d bad x0 z
  have u45 : (¬ (w 11 = .A)) := fun z => h405 d bad x0 z
  have u46 : (¬ (w 11 = .U)) := fun z => h406 d bad x0 z
  have u40 : (¬ (w 9 = .G)) := fun z => h838 d bad z u43
  have u48 : (¬ (w 11 = .G)) := fun z => h924 d bad z u43
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h841 d bad u47 z
  have u52 : (¬ (w 12 = .G)) := fun z => h913 d bad z u47
  have u83 : (¬ (w 20 = .C)) := fun z => h869 d bad z u88
  have u50 : (¬ (w 12 = .U)) := fun z => h519 d bad z u83 u84
  have u49 : (¬ (w 12 = .A)) := fun z => h719 d bad z u83 u84
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u56 : (¬ (w 13 = .G)) := fun z => h907 d bad z u51
  have u68 : (¬ (w 16 = .G)) := fun z => h925 d bad z u51
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h1025 d bad z x0)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h933 d bad u58 z u56)
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h49 d bad u55 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h676 d bad z u55
  have u69 : (¬ (w 17 = .A)) := fun z => h985 d bad z u67 u68
  have u70 : (¬ (w 17 = .U)) := fun z => h998 d bad z u67 u68
  have u38 : (¬ (w 9 = .U)) := fun z => h1029 d bad z x0
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h10 d bad z u38 u39 u40)
  have u81 : (¬ (w 20 = .A)) := fun z => h1013 d bad z u37 u67 x0
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h21 d bad u81 z u83 u84)
  have u65 : (¬ (w 16 = .A)) := fun z => h1030 d bad z x0
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad u66 z)
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h383 d bad u73 u82 z)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h320 d bad u58 u73 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u160 : (¬ (Compatible (w 15) (w 17))) := fun z => h498 d bad u155 z
  have u72 : (¬ (w 17 = .G)) := fun z => h281 d bad u51 z u145
  have u71 : (¬ (w 17 = .C)) := fun z => h342 d bad u64 z u160
  exact h18 d bad u69 u70 u71 u72

private theorem h1032 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 0 = .A)) → False := by
  intro x0
  have u4 : (¬ (w 0 = .G)) := fun z => h1031 d bad z
  exact h903 d bad u4 x0

private theorem h1033 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .A) → False := by
  intro x0
  have u4 : (¬ (w 0 = .G)) := fun z => h1031 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h902 d bad z
  exact h508 d bad x0 u4 u3

private theorem h1034 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 10 = .U)) → False := by
  intro x0
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  exact h23 d bad u1 x0

private theorem h1035 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .U) → False := by
  intro x0
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  exact h807 d bad u1 x0

private theorem h1036 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → False := by
  intro x0
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  exact h399 d bad u1 x0

private theorem h1037 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → False := by
  intro x0
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  exact h400 d bad u1 x0

private theorem h1038 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → False := by
  intro x0
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  exact h617 d bad u1 x0

private theorem h1039 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 1 = .A)) → False := by
  intro x0
  have u38 : (¬ (w 9 = .U)) := fun z => h1035 d bad z
  have u37 : (¬ (w 9 = .A)) := fun z => h1033 d bad z
  have u6 : (¬ (w 1 = .U)) := fun z => h1038 d bad z
  exact h670 d bad u6 x0 u37 u38

private theorem h1040 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 8 = .U)) → False := by
  intro x0
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  exact h27 d bad u5 x0

private theorem h1041 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → False := by
  intro x0
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  exact h539 d bad x0 u5

private theorem h1042 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .U) → False := by
  intro x0
  have u48 : (¬ (w 11 = .G)) := fun z => h1037 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h1036 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h839 d bad z x0
  have u85 : (¬ (w 21 = .A)) := fun z => h868 d bad x0 z
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  exact h40 d bad u46 u85

private theorem h1043 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .G) → (w 13 = .C) → (¬ (w 12 = .A)) → (w 14 = .U) → False := by
  intro x0 x1 x2 x3
  have u52 : (¬ (w 12 = .G)) := fun z => h740 d bad x1 z
  have u51 : (¬ (w 12 = .C)) := fun z => h845 d bad z x0
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h301 d bad x1 x0 z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad x2 z u51 u52)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h44 d bad u50 z)
  exact h324 d bad x3 u77 u156

private theorem h1044 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .A) → False := by
  intro x0
  have u48 : (¬ (w 11 = .G)) := fun z => h1037 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h1036 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h840 d bad z x0
  have u86 : (¬ (w 21 = .U)) := fun z => h867 d bad x0 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  exact h39 d bad u45 u86

private theorem h1045 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (¬ (w 6 = .A)) → (¬ (w 6 = .G)) → (w 9 = .C) → (¬ (w 5 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h586 d bad x0 x2 x4 z)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad x1 z x0 x2)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad u23 z)
  have u99 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h95 d bad u5 u26 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 x3 z)
  exact h444 d bad u99 u128

private theorem h1047 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → False := by
  intro x0
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1040 d bad z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u98 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h91 d bad u5 x0 z)
  have u127 : (Compatible (w 7) (w 8)) := Classical.byContradiction (fun z => h207 d bad u29 u34 z)
  exact h441 d bad u98 u127

private theorem h1048 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 3 = .U) → (w 2 = .G) → False := by
  intro x0 x1 x2
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u104 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h118 d bad x2 x0 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h689 d bad x0 u22 z)
  have u110 : (¬ (Compatible (w 3) (w 5))) := fun z => h447 d bad u104 z
  exact h140 d bad x1 u21 u110

private theorem h1049 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .A) → (¬ (w 6 = .C)) → (w 9 = .C) → (¬ (w 5 = .G)) → (Compatible (w 14) (w 21)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (Compatible (w 15) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h187 d bad x0 u42 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h827 d bad z u30
  have u125 : (¬ (Compatible (w 6) (w 9))) := fun z => h419 d bad x6 x5 u122 z x4 x7
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h1045 d bad x1 u25 z x2 x3)
  exact h202 d bad u28 x2 u125

private theorem h1052 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .A)) → (¬ (w 3 = .G)) → (w 9 = .G) → (¬ (w 3 = .U)) → (¬ (w 2 = .G)) → (Compatible (w 14) (w 21)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (Compatible (w 15) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad x0 x3 z x1)
  have u11 : (¬ (w 2 = .C)) := fun z => h534 d bad z x3 x0
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h157 d bad u15 x2 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x4)
  have u107 : (¬ (Compatible (w 2) (w 10))) := fun z => h411 d bad x7 x6 z u114 x5 x8
  exact h127 d bad u9 u42 u107

private theorem h1053 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 9 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1040 d bad z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h927 d bad x0 x2 z)
  have u113 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h151 d bad x0 u34 z)
  have u106 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h125 d bad u11 x1 z)
  exact h453 d bad u106 u113

private theorem h1054 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .C) → (w 2 = .A) → (w 3 = .G) → (w 9 = .G) → False := by
  intro x0 x1 x2 x3
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1040 d bad z)
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad x1 z
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u121 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h185 d bad x0 x3 z)
  have u110 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h142 d bad x2 x0 z)
  have u124 : (¬ (Compatible (w 6) (w 8))) := fun z => h461 d bad u121 z
  have u104 : (¬ (Compatible (w 2) (w 6))) := fun z => h447 d bad z u110
  have u25 : (¬ (w 6 = .A)) := fun z => h195 d bad z u34 u124
  have u26 : (¬ (w 6 = .U)) := fun z => h115 d bad x1 z u104
  exact h7 d bad u25 u26 u27 u28

private theorem h1056 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .G) → (w 3 = .C) → (w 2 = .A) → (w 9 = .C) → False := by
  intro x0 x1 x2 x3
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1040 d bad z)
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad x2 z
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u121 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h186 d bad x0 x3 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h994 d bad x0 z u27 x1 x2)
  have u124 : (¬ (Compatible (w 6) (w 8))) := fun z => h461 d bad u121 z
  exact h195 d bad u25 u34 u124

private theorem h1058 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .G)) → (¬ (w 6 = .C)) → (w 9 = .G) → (w 2 = .C) → False := by
  intro x0 x1 x2 x3
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1040 d bad z)
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z x3
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 x0)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h586 d bad x1 z x0 u23)
  exact h566 d bad x3 u21 u28 u34 x2

private theorem h1061 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 9 = .G) → (Compatible (w 14) (w 21)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (Compatible (w 15) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z x0
  have u27 : (¬ (w 6 = .C)) := fun z => h588 d bad z u42 x1 u22 u23 x3 x4 x2 x5
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h1058 d bad z u27 x1 x0)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad u24 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h830 d bad z u31
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 x1 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u126 : (¬ (Compatible (w 6) (w 10))) := fun z => h423 d bad x4 x3 z u128 x2 x5
  have u26 : (¬ (w 6 = .U)) := fun z => h95 d bad u5 z u99
  have u25 : (¬ (w 6 = .A)) := fun z => h203 d bad z u42 u126
  exact h7 d bad u25 u26 u27 u28

private theorem h1062 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .G) → (¬ (w 2 = .G)) → (Compatible (w 14) (w 21)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (Compatible (w 15) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u13 : (¬ (w 3 = .A)) := fun z => h1053 d bad z x0 x1
  have u11 : (¬ (w 2 = .C)) := fun z => h1061 d bad z x0 x2 x3 x4 x5
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x1)
  have u14 : (¬ (w 3 = .U)) := fun z => h815 d bad u9 z
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad u9 z
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h1052 d bad u13 z x0 u14 x1 x2 x3 x4 x5)
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u23 : (¬ (w 5 = .C)) := fun z => h1054 d bad z u9 u16 x0
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h586 d bad u27 u28 z u23)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad u24 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 x0 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u126 : (¬ (Compatible (w 6) (w 10))) := fun z => h423 d bad x4 x3 z u128 x2 x5
  have u26 : (¬ (w 6 = .U)) := fun z => h95 d bad u5 z u99
  have u25 : (¬ (w 6 = .A)) := fun z => h203 d bad z u42 u126
  exact h7 d bad u25 u26 u27 u28

private theorem h1063 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .G)) → (Compatible (w 15) (w 20)) → (Compatible (w 14) (w 21)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → False := by
  intro x0 x1 x2 x3 x4
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1062 d bad z x0 x2 x3 x4 x1
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h529 d bad u5 u40 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h612 d bad z x0 u5 u39
  have u11 : (¬ (w 2 = .C)) := fun z => h613 d bad z u42 u14 x3 x2 x1 x4 u39
  have u13 : (¬ (w 3 = .A)) := fun z => h927 d bad z x0 u11
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x0)
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad u9 z
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h127 d bad u9 u42 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h411 d bad x4 x3 u107 z x2 x1
  have u16 : (¬ (w 3 = .G)) := fun z => h158 d bad z u39 u114
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u24 : (¬ (w 5 = .G)) := fun z => h1056 d bad z u15 u9 u39
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h1045 d bad u27 z u28 u39 u24)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad u23 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h203 d bad u25 u42 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 u39 z)
  exact h423 d bad x4 x3 u126 u128 x2 x1

private theorem h1064 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (w 9 = .C) → (Compatible (w 15) (w 20)) → (¬ (w 5 = .G)) → (Compatible (w 14) (w 21)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h1049 d bad z x0 x1 x3 x4 x5 x6 x2
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z x3)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h1045 d bad x0 z u28 x1 x3)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad u23 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h203 d bad u25 u42 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 x1 z)
  exact h423 d bad x6 x5 u126 u128 x4 x2

private theorem h1065 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 9 = .G)) → (Compatible (w 14) (w 21)) → (Compatible (w 1) (w 11)) → (Compatible (w 0) (w 12)) → (Compatible (w 15) (w 20)) → False := by
  intro x0 x1 x2 x3 x4
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1063 d bad z x4 x1 x2 x3)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad u12 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h822 d bad z u19
  have u24 : (¬ (w 5 = .G)) := fun z => h556 d bad u12 z
  have u15 : (¬ (w 3 = .C)) := fun z => h818 d bad u12 z
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h529 d bad u5 x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h570 d bad u5 z x0 u12
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u27 : (¬ (w 6 = .C)) := fun z => h1048 d bad z u14 u12
  exact h1064 d bad u27 u39 x4 u24 x1 x2 x3

private theorem h1066 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 15) (w 20)) → (Compatible (w 0) (w 12)) → (Compatible (w 14) (w 21)) → (Compatible (w 1) (w 11)) → False := by
  intro x0 x1 x2 x3
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1063 d bad z x0 x2 x3 x1)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad u12 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h818 d bad u12 z
  have u16 : (¬ (w 3 = .G)) := fun z => h822 d bad z u19
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1065 d bad z x2 x3 x1 x0)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h177 d bad u19 u40 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h415 d bad x1 x3 z u119 x2 x0
  have u14 : (¬ (w 3 = .U)) := fun z => h87 d bad u5 z u97
  have u13 : (¬ (w 3 = .A)) := fun z => h159 d bad z u42 u115
  exact h4 d bad u13 u14 u15 u16

private theorem h1067 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .C) → (w 13 = .C) → (w 14 = .U) → False := by
  intro x0 x1 x2
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  have u48 : (¬ (w 11 = .G)) := fun z => h1037 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h1036 d bad z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u52 : (¬ (w 12 = .G)) := fun z => h740 d bad x1 z
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h49 d bad x1 z)
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x0
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h350 d bad u64 x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z u162
  have u49 : (¬ (w 12 = .A)) := fun z => h271 d bad z x2 u143
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u45 : (¬ (w 11 = .A)) := fun z => h629 d bad u50 z
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h67 d bad u1 u50 z)
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h103 d bad u5 u46 z)
  have u158 : (Compatible (w 14) (w 21)) := Classical.byContradiction (fun z => h332 d bad x2 u85 z)
  exact h1066 d bad u162 u92 u158 u101

private theorem h1068 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .U) → (w 12 = .A) → False := by
  intro x0 x1
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h43 d bad x1 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad x0 z)
  have u139 : (Compatible (w 11) (w 12)) := Classical.byContradiction (fun z => h256 d bad x0 x1 z)
  have u173 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h392 d bad u78 u85 z)
  exact h471 d bad u139 u173

private theorem h1069 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .A) → False := by
  intro x0
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad x0 z)
  have u136 : (Compatible (w 10) (w 11)) := Classical.byContradiction (fun z => h244 d bad u42 x0 z)
  have u95 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h79 d bad u1 u86 z)
  exact h431 d bad u95 u136

private theorem h1070 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 11 = .U)) → False := by
  intro x0
  have u45 : (¬ (w 11 = .A)) := fun z => h1069 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h1036 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h1037 d bad z
  exact h12 d bad u45 x0 u47 u48

private theorem h1071 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 21 = .A)) → False := by
  intro x0
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h1070 d bad z)
  exact h40 d bad u46 x0

private theorem h1073 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 1) (w 11))) → False := by
  intro x0
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h1070 d bad z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  exact h103 d bad u5 u46 x0

private theorem h1074 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → False := by
  intro x0
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h1070 d bad z)
  exact h1068 d bad u46 x0

private theorem h1075 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 8) (w 21))) → False := by
  intro x0
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1040 d bad z)
  exact h224 d bad u34 u85 x0

private theorem h1076 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .G) → (w 14 = .U) → False := by
  intro x0 x1
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u158 : (Compatible (w 14) (w 21)) := Classical.byContradiction (fun z => h332 d bad x1 u85 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h845 d bad z x0
  have u79 : (¬ (w 19 = .C)) := fun z => h865 d bad z x0
  have u55 : (¬ (w 13 = .C)) := fun z => h1043 d bad x0 z u49 x1
  have u52 : (¬ (w 12 = .G)) := fun z => h46 d bad z u79
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h933 d bad x1 u55 z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h50 d bad u56 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h67 d bad u1 u50 z)
  have u162 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h349 d bad u63 x0 z)
  exact h1066 d bad u162 u92 u158 u101

private theorem h1077 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → False := by
  intro x0
  have u82 : (¬ (w 20 = .U)) := fun z => h1042 d bad z
  have u81 : (¬ (w 20 = .A)) := fun z => h1044 d bad z
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u84 : (¬ (w 20 = .G)) := fun z => h1076 d bad z x0
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h21 d bad u81 u82 z u84)
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z u83
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z u83
  have u55 : (¬ (w 13 = .C)) := fun z => h1067 d bad u83 z x0
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h933 d bad x0 u55 z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u150 : (Compatible (w 13) (w 20)) := Classical.byContradiction (fun z => h302 d bad u56 u83 z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h44 d bad u50 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h493 d bad u150 z
  exact h324 d bad x0 u77 u156

private theorem h1079 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (¬ (w 17 = .A)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 9)) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x4
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x4
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h67 d bad u1 u50 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h623 d bad x0 x1 z)
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h386 d bad u76 x4 z)
  have u169 : (Compatible (w 17) (w 21)) := Classical.byContradiction (fun z => h376 d bad u70 u85 z)
  exact h417 d bad u92 u101 x2 x3 u169 u171

private theorem h1081 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 12 = .U) → False := by
  intro x0 x1
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h44 d bad x1 z)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h276 d bad x1 x0 z)
  have u170 : (Compatible (w 18) (w 19)) := Classical.byContradiction (fun z => h380 d bad u74 u77 z)
  exact h481 d bad u144 u170

private theorem h1083 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (¬ (w 17 = .A)) → (w 20 = .C) → False := by
  intro x0 x1 x2
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x2
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x2
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h44 d bad u50 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h858 d bad x0 z
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h358 d bad x0 x2 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h862 d bad z u75
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad x1 z u71 u72)
  exact h368 d bad u70 u77 u167

private theorem h1084 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 17 = .A)) → (w 14 = .C) → (w 13 = .U) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u66 : (¬ (w 16 = .U)) := fun z => h758 d bad z x2
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h48 d bad x2 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x3
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x3
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u65 : (¬ (w 16 = .A)) := fun z => h1081 d bad z u50
  have u68 : (¬ (w 16 = .G)) := fun z => h1083 d bad z x0 x3
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad u67 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h623 d bad u67 x0 z)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h321 d bad x1 u76 z)
  have u160 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h339 d bad u61 u70 z)
  exact h498 d bad u155 u160

private theorem h1085 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (w 13 = .U) → (w 20 = .C) → False := by
  intro x0 x1 x2
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u66 : (¬ (w 16 = .U)) := fun z => h758 d bad z x1
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x2
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x2
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u65 : (¬ (w 16 = .A)) := fun z => h1081 d bad z u50
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h1084 d bad z x0 x1 x2)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h280 d bad u50 u69 z)
  have u148 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h292 d bad x1 u69 z)
  have u171 : (¬ (Compatible (w 18) (w 20))) := fun z => h484 d bad u145 z
  have u153 : (¬ (Compatible (w 14) (w 16))) := fun z => h487 d bad u148 z
  have u76 : (¬ (w 18 = .G)) := fun z => h386 d bad z x2 u171
  have u68 : (¬ (w 16 = .G)) := fun z => h313 d bad x0 z u153
  have u67 : (¬ (w 16 = .C)) := fun z => h53 d bad z u76
  exact h17 d bad u65 u66 u67 u68

private theorem h1086 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 9 = .G) → (¬ (w 2 = .C)) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (Compatible (w 0) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u12 : (¬ (w 2 = .G)) := fun z => h818 d bad z x0
  have u114 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h157 d bad x0 x1 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x2 u12)
  have u107 : (¬ (Compatible (w 2) (w 10))) := fun z => h410 d bad x5 u101 z u114 x4 x3
  exact h127 d bad u9 u42 u107

private theorem h1087 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .G) → (Compatible (w 4) (w 9)) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (Compatible (w 0) (w 12)) → False := by
  intro x0 x1 x2 x3 x4
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z x1
  have u14 : (¬ (w 3 = .U)) := fun z => h87 d bad u5 z u97
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h414 d bad x4 u101 z x1 x3 x2
  have u13 : (¬ (w 3 = .A)) := fun z => h159 d bad z u42 u115
  have u11 : (¬ (w 2 = .C)) := fun z => h534 d bad z u14 u13
  have u15 : (¬ (w 3 = .C)) := fun z => h1086 d bad z x0 u11 x2 x3 x4
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h822 d bad u16 z
  have u12 : (¬ (w 2 = .G)) := fun z => h34 d bad z u19
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad u9 z
  have u23 : (¬ (w 5 = .C)) := fun z => h1054 d bad z u9 u16 x0
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 u23 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad u24 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 x0 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u126 : (¬ (Compatible (w 6) (w 10))) := fun z => h422 d bad x4 u101 z u128 x3 x2
  have u26 : (¬ (w 6 = .U)) := fun z => h95 d bad u5 z u99
  have u25 : (¬ (w 6 = .A)) := fun z => h203 d bad z u42 u126
  exact h7 d bad u25 u26 u27 u28

private theorem h1088 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (Compatible (w 4) (w 9)) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (Compatible (w 0) (w 12)) → False := by
  intro x0 x1 x2 x3 x4
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u40 : (¬ (w 9 = .G)) := fun z => h1087 d bad z x1 x2 x3 x4
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h529 d bad u5 u40 z)
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h414 d bad x4 u101 z x1 x3 x2
  have u13 : (¬ (w 3 = .A)) := fun z => h159 d bad z u42 u115
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z x1
  have u14 : (¬ (w 3 = .U)) := fun z => h87 d bad u5 z u97
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad x0 z
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h127 d bad x0 u42 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h410 d bad x4 u101 u107 z x3 x2
  have u16 : (¬ (w 3 = .G)) := fun z => h158 d bad z u39 u114
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u24 : (¬ (w 5 = .G)) := fun z => h1056 d bad z u15 x0 u39
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h1045 d bad u27 z u28 u39 u24)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad u23 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h203 d bad u25 u42 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 u39 z)
  exact h422 d bad x4 u101 u126 u128 x3 x2

private theorem h1089 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 4) (w 9)) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (Compatible (w 0) (w 12)) → False := by
  intro x0 x1 x2 x3
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z x0
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h414 d bad x3 u101 z x0 x2 x1
  have u14 : (¬ (w 3 = .U)) := fun z => h87 d bad u5 z u97
  have u13 : (¬ (w 3 = .A)) := fun z => h159 d bad z u42 u115
  have u11 : (¬ (w 2 = .C)) := fun z => h534 d bad z u14 u13
  have u9 : (¬ (w 2 = .A)) := fun z => h1088 d bad z x0 x1 x2 x3
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad u12 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h818 d bad u12 z
  have u16 : (¬ (w 3 = .G)) := fun z => h822 d bad z u19
  exact h4 d bad u13 u14 u15 u16

private theorem h1090 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (¬ (w 6 = .C)) → (w 9 = .C) → (¬ (w 5 = .G)) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (Compatible (w 0) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h586 d bad x1 x0 x3 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h1045 d bad x1 z x0 x2 x3)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad u23 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h203 d bad u25 u42 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 x2 z)
  exact h422 d bad x6 u101 u126 u128 x5 x4

private theorem h1091 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (w 9 = .C) → (Compatible (w 0) (w 12)) → (¬ (w 5 = .G)) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h1090 d bad z x0 x1 x3 x4 x5 x2)
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h202 d bad u28 x1 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h654 d bad u28 u22 z)
  have u122 : (¬ (Compatible (w 5) (w 10))) := fun z => h418 d bad x2 u101 z u125 x5 x4
  exact h187 d bad u21 u42 u122

private theorem h1092 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (¬ (w 3 = .A)) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (Compatible (w 0) (w 12)) → False := by
  intro x0 x1 x2 x3 x4
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u119 : (¬ (Compatible (w 4) (w 9))) := fun z => h1089 d bad z x2 x3 x4
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h818 d bad x0 z
  have u24 : (¬ (w 5 = .G)) := fun z => h556 d bad x0 z
  have u16 : (¬ (w 3 = .G)) := fun z => h822 d bad z u19
  have u40 : (¬ (w 9 = .G)) := fun z => h177 d bad u19 z u119
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad x1 z u15 u16)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h529 d bad u5 u40 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h1048 d bad z u14 x0
  exact h1091 d bad u27 u39 x4 u24 x2 x3

private theorem h1093 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .G)) → (¬ (w 6 = .C)) → (¬ (w 3 = .A)) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (Compatible (w 0) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u3 : (¬ (w 0 = .C)) := fun z => h902 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h1031 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h1092 d bad z x2 x3 x4 x5
  have u39 : (¬ (w 9 = .C)) := fun z => h1091 d bad x1 z x5 x0 x3 x4
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h590 d bad u4 z u3 u39)
  have u11 : (¬ (w 2 = .C)) := fun z => h1058 d bad x0 x1 u40 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u15 : (¬ (w 3 = .C)) := fun z => h1086 d bad z u40 u11 x3 x4 x5
  have u14 : (¬ (w 3 = .U)) := fun z => h815 d bad u9 z
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad u9 z
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad x2 u14 u15 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z x0)
  exact h1054 d bad u23 u9 u16 u40

private theorem h1094 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 7) (w 9)) → (¬ (w 6 = .G)) → (¬ (w 6 = .C)) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (Compatible (w 0) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z x0
  have u126 : (¬ (Compatible (w 6) (w 10))) := fun z => h422 d bad x5 u101 z x0 x4 x3
  have u26 : (¬ (w 6 = .U)) := fun z => h95 d bad u5 z u99
  have u25 : (¬ (w 6 = .A)) := fun z => h203 d bad z u42 u126
  exact h7 d bad u25 u26 x2 x1

private theorem h1095 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (¬ (w 3 = .A)) → (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (Compatible (w 0) (w 12)) → False := by
  intro x0 x1 x2 x3 x4
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u12 : (¬ (w 2 = .G)) := fun z => h1092 d bad z x1 x2 x3 x4
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h1093 d bad z x0 x1 x2 x3 x4)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad u24 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h830 d bad z u31
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h1094 d bad z u28 x0 x2 x3 x4
  have u40 : (¬ (w 9 = .G)) := fun z => h213 d bad u31 z u128
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h529 d bad u5 u40 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h612 d bad z u12 u5 u39
  have u11 : (¬ (w 2 = .C)) := fun z => h534 d bad z u14 x1
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h127 d bad u9 u42 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h1056 d bad u24 z u9 u39
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h410 d bad x4 u101 u107 z x3 x2
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad x1 u14 u15 z)
  exact h158 d bad u16 u39 u114

private theorem h1096 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .A)) → (Compatible (w 14) (w 20)) → (Compatible (w 0) (w 12)) → (Compatible (w 13) (w 21)) → False := by
  intro x0 x1 x2 x3
  have u4 : (¬ (w 0 = .G)) := fun z => h1031 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h902 d bad z
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u12 : (¬ (w 2 = .G)) := fun z => h1092 d bad z x0 x1 x3 x2
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1095 d bad z x0 x1 x3 x2)
  have u32 : (¬ (w 7 = .G)) := fun z => h829 d bad u27 z
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h689 d bad u27 u22 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h37 d bad z u32
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h187 d bad u21 u42 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h595 d bad u27 u22 u5 z u23 u10 u12
  have u125 : (¬ (Compatible (w 6) (w 9))) := fun z => h418 d bad x2 u101 u122 z x3 x1
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h590 d bad u4 z u3 u39)
  exact h201 d bad u27 u40 u125

private theorem h1098 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 9 = .G)) → (w 3 = .A) → (¬ (Compatible (w 4) (w 9))) → False := by
  intro x0 x1 x2
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h529 d bad u5 x0 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h570 d bad u5 x1 x0 z
  have u20 : (¬ (w 4 = .G)) := fun z => h178 d bad z u39 x2
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h927 d bad x1 u12 z)
  exact h33 d bad u11 u20

private theorem h1099 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (¬ (Compatible (w 4) (w 9))) → False := by
  intro x0 x1
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1098 d bad z x0 x1)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1053 d bad x0 u40 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h177 d bad z u40 x1
  exact h34 d bad u12 u19

private theorem h1100 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 14) (w 20)) → (Compatible (w 13) (w 21)) → (Compatible (w 0) (w 12)) → False := by
  intro x0 x1 x2
  have u119 : (¬ (Compatible (w 4) (w 9))) := fun z => h1089 d bad z x0 x1 x2
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h1096 d bad z x0 x2 x1)
  exact h1099 d bad u13 u119

private theorem h1101 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 15) (w 20)) → (w 20 = .C) → False := by
  intro x0 x1
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u58 : (¬ (w 14 = .U)) := fun z => h1077 d bad z
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x1
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x1
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h67 d bad u1 u50 z)
  have u142 : (¬ (Compatible (w 12) (w 13))) := fun z => h476 d bad z x0
  have u143 : (¬ (Compatible (w 12) (w 14))) := fun z => h478 d bad z x0
  have u53 : (¬ (w 13 = .A)) := fun z => h268 d bad u50 z u142
  have u57 : (¬ (w 14 = .A)) := fun z => h272 d bad u50 z u143
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h658 d bad u58 u57 u53 z)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h304 d bad u54 u85 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h1085 d bad z u54 x1
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad u57 u58 u59 z)
  have u157 : (Compatible (w 14) (w 20)) := Classical.byContradiction (fun z => h330 d bad u60 x1 z)
  exact h1100 d bad u157 u151 u92

private theorem h1103 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (w 3 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h1099 d bad x1 z)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h159 d bad x1 u42 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x2
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x2
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h1079 d bad x0 z u115 u119 x2)
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h386 d bad u76 x2 z)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h280 d bad u50 u69 z)
  exact h484 d bad u145 u171

private theorem h1104 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 13 = .G) → (w 14 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z x1
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x3
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x3
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u65 : (¬ (w 16 = .A)) := fun z => h1081 d bad z u50
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h67 d bad u1 u50 z)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h159 d bad x0 u42 z)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h1099 d bad x0 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h1103 d bad z x0 x3
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h360 d bad u66 u85 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h743 d bad u66 z x2 x1)
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h416 d bad u92 u101 u115 u119 u165 z
  exact h374 d bad u72 x3 u168

private theorem h1107 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (¬ (w 3 = .U)) → (¬ (w 3 = .A)) → False := by
  intro x0 x1 x2
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h818 d bad x0 z
  have u16 : (¬ (w 3 = .G)) := fun z => h822 d bad z u19
  exact h4 d bad x2 x1 u15 u16

private theorem h1108 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (Compatible (w 17) (w 21)) → (Compatible (w 18) (w 20)) → (w 2 = .A) → (Compatible (w 0) (w 12)) → False := by
  intro x0 x1 x2 x3 x4
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h127 d bad x3 u42 z)
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h413 d bad x4 u101 u107 z x1 x2
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad x3 z
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u40 : (¬ (w 9 = .G)) := fun z => h157 d bad x0 z u114
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h529 d bad u5 u40 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h1056 d bad z x0 x3 u39
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h1045 d bad u27 z u28 u39 u24)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad u23 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h203 d bad u25 u42 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 u39 z)
  exact h425 d bad x4 u101 u126 u128 x1 x2

private theorem h1109 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (¬ (w 3 = .U)) → (¬ (w 3 = .A)) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u3 : (¬ (w 0 = .C)) := fun z => h902 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h1031 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u11 : (¬ (w 2 = .C)) := fun z => h534 d bad z x1 x2
  have u12 : (¬ (w 2 = .G)) := fun z => h1107 d bad z x1 x2
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad u9 z
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h127 d bad u9 u42 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x3
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x3
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h67 d bad u1 u50 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h386 d bad u76 x3 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad u50 z u145
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h623 d bad x0 u69 z)
  have u169 : (Compatible (w 17) (w 21)) := Classical.byContradiction (fun z => h376 d bad u70 u85 z)
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h413 d bad u92 u101 u107 z u169 u171
  have u15 : (¬ (w 3 = .C)) := fun z => h1108 d bad z u169 u171 u9 u92
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad x2 x1 u15 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h158 d bad u16 z u114
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h590 d bad u4 z u3 u39)
  have u23 : (¬ (w 5 = .C)) := fun z => h1054 d bad z u9 u16 u40
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 u23 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad u24 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 u40 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u126 : (¬ (Compatible (w 6) (w 10))) := fun z => h425 d bad u92 u101 z u128 u169 u171
  have u26 : (¬ (w 6 = .U)) := fun z => h95 d bad u5 z u99
  have u25 : (¬ (w 6 = .A)) := fun z => h203 d bad z u42 u126
  exact h7 d bad u25 u26 u27 u28

private theorem h1110 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .U)) → (w 13 = .G) → (w 14 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h1070 d bad z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u13 : (¬ (w 3 = .A)) := fun z => h1104 d bad z x1 x2 x3
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z x1
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h50 d bad x1 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x3
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x3
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u143 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h272 d bad u50 x2 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h1081 d bad z u50
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h44 d bad u50 z)
  have u137 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h248 d bad u42 u77 z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h67 d bad u1 u50 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h534 d bad z x0 u13
  have u12 : (¬ (w 2 = .G)) := fun z => h1107 d bad z x0 u13
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad u9 z
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h127 d bad u9 u42 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u27 : (¬ (w 6 = .C)) := fun z => h689 d bad z u22 u21
  have u67 : (¬ (w 16 = .C)) := fun z => h1109 d bad z x0 u13 x3
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h52 d bad u66 z)
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h360 d bad u66 u85 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h743 d bad u66 z x2 x1)
  have u140 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h260 d bad u46 u73 z)
  have u168 : (Compatible (w 17) (w 20)) := Classical.byContradiction (fun z => h374 d bad u72 x3 z)
  have u160 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h341 d bad u63 u72 z)
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h412 d bad u92 u101 u107 z u165 u168
  have u134 : (¬ (Compatible (w 9) (w 20))) := fun z => h468 d bad z u137 u140 u143 u160
  have u40 : (¬ (w 9 = .G)) := fun z => h238 d bad z x3 u134
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h529 d bad u5 u40 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h158 d bad z u39 u114
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 x0 z u16)
  have u24 : (¬ (w 5 = .G)) := fun z => h1056 d bad z u15 u9 u39
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h1045 d bad u27 z u28 u39 u24)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad u23 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h203 d bad u25 u42 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 u39 z)
  exact h424 d bad u92 u101 u126 u128 u165 u168

private theorem h1112 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (w 13 = .G) → (w 14 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x5
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x5
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h67 d bad u1 u50 z)
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h360 d bad x0 u85 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h743 d bad x0 z x4 x3)
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h424 d bad u92 u101 x1 x2 u165 z
  exact h374 d bad u72 x5 u168

private theorem h1113 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (¬ (w 2 = .G)) → (w 13 = .G) → (w 14 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h1031 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h902 d bad z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h1110 d bad z x2 x3 x4)
  have u39 : (¬ (w 9 = .C)) := fun z => h612 d bad u14 x1 u5 z
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h590 d bad u4 z u3 u39)
  have u9 : (¬ (w 2 = .A)) := fun z => h815 d bad z u14
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z x1)
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z x2
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x4
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x4
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u65 : (¬ (w 16 = .A)) := fun z => h1081 d bad z u50
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h67 d bad u1 u50 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h1058 d bad z x0 u40 u11)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad u24 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h830 d bad z u31
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 u40 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u26 : (¬ (w 6 = .U)) := fun z => h95 d bad u5 z u99
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x0 u28)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h203 d bad u25 u42 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h1112 d bad z u126 u128 x2 x3 x4
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad u67 z)
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h386 d bad u76 x4 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h425 d bad u92 u101 u126 u128 z u171
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad u50 z u145
  have u70 : (¬ (w 17 = .U)) := fun z => h376 d bad z u85 u169
  exact h623 d bad u67 u69 u70

private theorem h1114 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .G)) → (w 13 = .G) → (w 14 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u3 : (¬ (w 0 = .C)) := fun z => h902 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h1031 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u131 : (Compatible (w 8) (w 21)) := Classical.byContradiction (fun z => h1075 d bad z)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h1110 d bad z x1 x2 x3)
  have u97 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h87 d bad u5 u14 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h815 d bad z u14
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z x0)
  have u39 : (¬ (w 9 = .C)) := fun z => h612 d bad u14 x0 u5 z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h33 d bad u11 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h590 d bad u4 z u3 u39)
  have u134 : (Compatible (w 9) (w 20)) := Classical.byContradiction (fun z => h238 d bad u40 x3 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1113 d bad z x0 x1 x2 x3)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h689 d bad u27 u22 z)
  have u117 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h170 d bad u20 u27 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad u21 z)
  have u90 : (¬ (Compatible (w 0) (w 7))) := fun z => h408 d bad z u97 u117 u131 u134
  exact h59 d bad u1 u30 u90

private theorem h1115 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 6) (w 10)) → (Compatible (w 7) (w 9)) → (w 13 = .G) → (w 14 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z x2
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x4
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x4
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u65 : (¬ (w 16 = .A)) := fun z => h1081 d bad z u50
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h67 d bad u1 u50 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h1112 d bad z x0 x1 x2 x3 x4
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad u67 z)
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h386 d bad u76 x4 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h425 d bad u92 u101 x0 x1 z u171
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad u50 z u145
  have u70 : (¬ (w 17 = .U)) := fun z => h376 d bad z u85 u169
  exact h623 d bad u67 u69 u70

private theorem h1116 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (Compatible (w 6) (w 9)) → (Compatible (w 5) (w 10)) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x3
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x3
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h67 d bad u1 u50 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h386 d bad u76 x3 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h421 d bad u92 u101 x2 x1 z u171
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad u50 z u145
  have u70 : (¬ (w 17 = .U)) := fun z => h376 d bad z u85 u169
  exact h623 d bad x0 u69 u70

private theorem h1117 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .A) → (w 13 = .G) → (w 14 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h1110 d bad z x1 x2 x3)
  have u97 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h87 d bad u5 u14 z)
  have u119 : (¬ (Compatible (w 4) (w 9))) := fun z => h438 d bad u97 z
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1114 d bad z x1 x2 x3)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad u12 z)
  have u40 : (¬ (w 9 = .G)) := fun z => h177 d bad u19 z u119
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h529 d bad u5 u40 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h1048 d bad z u14 u12
  have u24 : (¬ (w 5 = .G)) := fun z => h556 d bad u12 z
  have u68 : (¬ (w 16 = .G)) := fun z => h632 d bad z x1
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x3
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x3
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u65 : (¬ (w 16 = .A)) := fun z => h1081 d bad z u50
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h67 d bad u1 u50 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h187 d bad x0 u42 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h827 d bad z u30
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h1045 d bad u27 u25 z u39 u24)
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h202 d bad u28 u39 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h1116 d bad z u125 u122 x3
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h360 d bad u66 u85 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h743 d bad u66 z x2 x1)
  have u168 : (¬ (Compatible (w 17) (w 20))) := fun z => h420 d bad u92 u101 u122 u125 u165 z
  exact h374 d bad u72 x3 u168

private theorem h1118 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (w 14 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h1110 d bad z x0 x1 x2)
  have u97 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h87 d bad u5 u14 z)
  have u119 : (¬ (Compatible (w 4) (w 9))) := fun z => h438 d bad u97 z
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1114 d bad z x0 x1 x2)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad u12 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h556 d bad u12 z
  have u27 : (¬ (w 6 = .C)) := fun z => h1048 d bad z u14 u12
  have u40 : (¬ (w 9 = .G)) := fun z => h177 d bad u19 z u119
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h529 d bad u5 u40 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h1117 d bad z x0 x1 x2
  have u28 : (¬ (w 6 = .G)) := fun z => h654 d bad z u22 u21
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h1045 d bad u27 z u28 u39 u24)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h37 d bad u23 z)
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h203 d bad u25 u42 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 u39 z)
  exact h1115 d bad u126 u128 x0 x1 x2

private theorem h1119 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 14) (w 20)) → (¬ (w 13 = .C)) → (w 20 = .C) → False := by
  intro x0 x1 x2
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u58 : (¬ (w 14 = .U)) := fun z => h1077 d bad z
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x2
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x2
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h67 d bad u1 u50 z)
  have u142 : (¬ (Compatible (w 12) (w 13))) := fun z => h474 d bad z x0
  have u151 : (¬ (Compatible (w 13) (w 21))) := fun z => h1100 d bad x0 z u92
  have u53 : (¬ (w 13 = .A)) := fun z => h268 d bad u50 z u142
  have u54 : (¬ (w 13 = .U)) := fun z => h304 d bad z u85 u151
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h658 d bad u58 z u53 u54)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 x1 z)
  exact h1118 d bad u56 u57 x2

private theorem h1120 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (¬ (w 13 = .C)) → (w 20 = .C) → False := by
  intro x0 x1 x2
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h878 d bad x0 z x1)
  exact h1118 d bad u56 x0 x2

private theorem h1121 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 12 = .U) → False := by
  intro x0 x1
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h44 d bad x1 z)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u142 : (Compatible (w 12) (w 13)) := Classical.byContradiction (fun z => h268 d bad x1 x0 z)
  have u161 : (Compatible (w 15) (w 19)) := Classical.byContradiction (fun z => h344 d bad u62 u77 z)
  exact h475 d bad u142 u161

private theorem h1122 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .C) → False := by
  intro x0
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u58 : (¬ (w 14 = .U)) := fun z => h1077 d bad z
  have u52 : (¬ (w 12 = .G)) := fun z => h846 d bad z x0
  have u80 : (¬ (w 19 = .G)) := fun z => h866 d bad z x0
  have u51 : (¬ (w 12 = .C)) := fun z => h45 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h1101 d bad z x0
  have u64 : (¬ (w 15 = .G)) := fun z => h350 d bad z x0 u162
  have u53 : (¬ (w 13 = .A)) := fun z => h1121 d bad z u50
  have u55 : (¬ (w 13 = .C)) := fun z => h49 d bad z u64
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h1119 d bad z u55 x0
  have u57 : (¬ (w 14 = .A)) := fun z => h1120 d bad z u55 x0
  have u60 : (¬ (w 14 = .G)) := fun z => h330 d bad z x0 u157
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h658 d bad u58 u57 u53 z)
  exact h1085 d bad u59 u54 x0

private theorem h1123 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 20 = .G)) → False := by
  intro x0
  have u83 : (¬ (w 20 = .C)) := fun z => h1122 d bad z
  have u81 : (¬ (w 20 = .A)) := fun z => h1044 d bad z
  have u82 : (¬ (w 20 = .U)) := fun z => h1042 d bad z
  exact h21 d bad u81 u82 u83 x0

private theorem h1124 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → False := by
  intro x0
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h1123 d bad z)
  exact h845 d bad x0 u84

private theorem h1125 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .C) → False := by
  intro x0
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h1123 d bad z)
  exact h865 d bad x0 u84

private theorem h1127 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → False := by
  intro x0
  have u79 : (¬ (w 19 = .C)) := fun z => h1125 d bad z
  exact h46 d bad x0 u79

private theorem h1128 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 12 = .U)) → False := by
  intro x0
  have u52 : (¬ (w 12 = .G)) := fun z => h1127 d bad z
  have u49 : (¬ (w 12 = .A)) := fun z => h1074 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h1124 d bad z
  exact h13 d bad u49 x0 u51 u52

private theorem h1129 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 19 = .A)) → False := by
  intro x0
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h1128 d bad z)
  exact h44 d bad u50 x0

private theorem h1130 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 0) (w 12))) → False := by
  intro x0
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h1128 d bad z)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1032 d bad z)
  exact h67 d bad u1 u50 x0

private theorem h1132 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → False := by
  intro x0
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h1128 d bad z)
  exact h1081 d bad x0 u50

private theorem h1133 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → False := by
  intro x0
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h1128 d bad z)
  exact h1121 d bad x0 u50

private theorem h1134 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 10) (w 19))) → False := by
  intro x0
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h1129 d bad z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  exact h248 d bad u42 u77 x0

private theorem h1135 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (Compatible (w 7) (w 9)) → (Compatible (w 6) (w 10)) → False := by
  intro x0 x1 x2
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h1123 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h1130 d bad z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h1128 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h858 d bad x0 z
  have u72 : (¬ (w 17 = .G)) := fun z => h862 d bad z u75
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h385 d bad u75 u84 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u169 : (¬ (Compatible (w 17) (w 21))) := fun z => h425 d bad u92 u101 x2 x1 z u171
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad u50 z u145
  have u70 : (¬ (w 17 = .U)) := fun z => h376 d bad z u85 u169
  exact h18 d bad u69 u70 u71 u72

private theorem h1136 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (¬ (w 14 = .A)) → False := by
  intro x0 x1
  have u53 : (¬ (w 13 = .A)) := fun z => h1133 d bad z
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h1130 d bad z)
  have u58 : (¬ (w 14 = .U)) := fun z => h1077 d bad z
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h1123 d bad z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h1129 d bad z)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h658 d bad u58 x1 u53 z)
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h304 d bad u54 u85 z)
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h1100 d bad z u151 u92
  have u59 : (¬ (w 14 = .C)) := fun z => h329 d bad z u84 u157
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad x1 u58 u59 z)
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h357 d bad x0 u84 z)
  have u153 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h314 d bad u60 x0 z)
  have u167 : (¬ (Compatible (w 17) (w 19))) := fun z => h501 d bad u164 z
  have u148 : (¬ (Compatible (w 13) (w 17))) := fun z => h487 d bad z u153
  have u70 : (¬ (w 17 = .U)) := fun z => h368 d bad z u77 u167
  have u69 : (¬ (w 17 = .A)) := fun z => h292 d bad u54 z u148
  exact h623 d bad x0 u69 u70

private theorem h1137 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .A)) → False := by
  intro x0
  have u53 : (¬ (w 13 = .A)) := fun z => h1133 d bad z
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h1130 d bad z)
  have u58 : (¬ (w 14 = .U)) := fun z => h1077 d bad z
  have u65 : (¬ (w 16 = .A)) := fun z => h1132 d bad z
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h1123 d bad z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h1128 d bad z)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h658 d bad u58 x0 u53 z)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h48 d bad u54 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h758 d bad z u54
  have u151 : (Compatible (w 13) (w 21)) := Classical.byContradiction (fun z => h304 d bad u54 u85 z)
  have u157 : (¬ (Compatible (w 14) (w 20))) := fun z => h1100 d bad z u151 u92
  have u59 : (¬ (w 14 = .C)) := fun z => h329 d bad z u84 u157
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad x0 u58 u59 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h1136 d bad z x0
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad u68 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h858 d bad u68 z
  have u72 : (¬ (w 17 = .G)) := fun z => h862 d bad z u75
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h385 d bad u75 u84 z)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h322 d bad u60 u75 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u160 : (¬ (Compatible (w 15) (w 17))) := fun z => h498 d bad u155 z
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad u50 z u145
  have u70 : (¬ (w 17 = .U)) := fun z => h339 d bad u61 z u160
  exact h18 d bad u69 u70 u71 u72

private theorem h1140 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 12) (w 14))) → False := by
  intro x0
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h1137 d bad z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h1128 d bad z)
  exact h272 d bad u50 u57 x0

private theorem h1143 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 15) (w 20)) → False := by
  intro x0
  have u143 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h1140 d bad z)
  exact h478 d bad u143 x0

private theorem h1144 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .C) → False := by
  intro x0
  have u162 : (¬ (Compatible (w 15) (w 20))) := fun z => h1143 d bad z
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h1123 d bad z)
  exact h349 d bad x0 u84 u162

private theorem h1145 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → False := by
  intro x0
  have u63 : (¬ (w 15 = .C)) := fun z => h1144 d bad z
  exact h50 d bad x0 u63

private theorem h1146 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .C)) → False := by
  intro x0
  have u56 : (¬ (w 13 = .G)) := fun z => h1145 d bad z
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h1137 d bad z)
  exact h878 d bad u57 u56 x0

private theorem h1147 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 15 = .G)) → False := by
  intro x0
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1146 d bad z)
  exact h49 d bad u55 x0

private theorem h1148 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → False := by
  intro x0
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1146 d bad z)
  exact h676 d bad x0 u55

private theorem h1153 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .A) → (w 9 = .C) → (w 16 = .G) → False := by
  intro x0 x1 x2
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h1040 d bad z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u30 : (¬ (w 7 = .U)) := fun z => h827 d bad x0 z
  have u126 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h203 d bad x0 u42 z)
  have u124 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h195 d bad x0 u34 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h35 d bad z u30
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h1135 d bad x2 z u126
  have u121 : (¬ (Compatible (w 5) (w 9))) := fun z => h461 d bad z u124
  have u32 : (¬ (w 7 = .G)) := fun z => h214 d bad z x1 u128
  have u24 : (¬ (w 5 = .G)) := fun z => h186 d bad z x1 u121
  have u23 : (¬ (w 5 = .C)) := fun z => h37 d bad z u32
  exact h6 d bad u21 u22 u23 u24

private theorem h1154 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .A)) → (¬ (w 2 = .G)) → (w 9 = .C) → (w 16 = .G) → False := by
  intro x0 x1 x2 x3
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h1123 d bad z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h1128 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h1130 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u14 : (¬ (w 3 = .U)) := fun z => h612 d bad z x1 u5 x2
  have u71 : (¬ (w 17 = .C)) := fun z => h858 d bad x3 z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x3 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h862 d bad z u75
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h385 d bad u75 u84 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad u50 z u145
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u169 : (Compatible (w 17) (w 21)) := Classical.byContradiction (fun z => h376 d bad u70 u85 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h534 d bad z u14 x0
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x1)
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h127 d bad u9 u42 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h1108 d bad z u169 u171 u9 u92
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h413 d bad u92 u101 u107 z u169 u171
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad x0 u14 u15 z)
  exact h158 d bad u16 x2 u114

private theorem h1155 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 16 = .G) → False := by
  intro x0 x1
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h1123 d bad z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h1128 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h1130 d bad z)
  have u71 : (¬ (w 17 = .C)) := fun z => h858 d bad x1 z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x1 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h862 d bad z u75
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h385 d bad u75 u84 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad u50 z u145
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u169 : (Compatible (w 17) (w 21)) := Classical.byContradiction (fun z => h376 d bad u70 u85 z)
  have u115 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h159 d bad x0 u42 z)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h1099 d bad x0 z)
  exact h417 d bad u92 u101 u115 u119 u169 u171

private theorem h1156 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .C) → (w 16 = .G) → False := by
  intro x0 x1
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h1123 d bad z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h1128 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h1130 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u13 : (¬ (w 3 = .A)) := fun z => h1155 d bad z x1
  have u71 : (¬ (w 17 = .C)) := fun z => h858 d bad x1 z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x1 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h862 d bad z u75
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h385 d bad u75 u84 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad u50 z u145
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u169 : (Compatible (w 17) (w 21)) := Classical.byContradiction (fun z => h376 d bad u70 u85 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h1153 d bad z x0 x1
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1154 d bad u13 z x0 x1)
  have u24 : (¬ (w 5 = .G)) := fun z => h556 d bad u12 z
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h1107 d bad u12 z u13)
  have u27 : (¬ (w 6 = .C)) := fun z => h1048 d bad z u14 u12
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h1045 d bad u27 u25 z x0 u24)
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h202 d bad u28 x0 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h654 d bad u28 u22 z)
  have u122 : (¬ (Compatible (w 5) (w 10))) := fun z => h421 d bad u92 u101 z u125 u169 u171
  exact h187 d bad u21 u42 u122

private theorem h1157 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 16 = .G) → False := by
  intro x0 x1
  have u4 : (¬ (w 0 = .G)) := fun z => h1031 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h902 d bad z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u39 : (¬ (w 9 = .C)) := fun z => h1156 d bad z x1
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h590 d bad u4 z u3 u39)
  have u13 : (¬ (w 3 = .A)) := fun z => h1155 d bad z x1
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h1107 d bad x0 z u13)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h177 d bad u19 u40 z)
  have u97 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h87 d bad u5 u14 z)
  exact h438 d bad u97 u119

private theorem h1158 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .G)) → (w 2 = .C) → (w 16 = .G) → False := by
  intro x0 x1 x2
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h1123 d bad z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h1128 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u4 : (¬ (w 0 = .G)) := fun z => h1031 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h902 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h1130 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z x1
  have u39 : (¬ (w 9 = .C)) := fun z => h1156 d bad z x2
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h590 d bad u4 z u3 u39)
  have u71 : (¬ (w 17 = .C)) := fun z => h858 d bad x2 z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x2 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h862 d bad z u75
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h385 d bad u75 u84 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad u50 z u145
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u169 : (Compatible (w 17) (w 21)) := Classical.byContradiction (fun z => h376 d bad u70 u85 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1058 d bad x0 z u40 x1)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 x0)
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h201 d bad u27 u40 z)
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h187 d bad u21 u42 z)
  exact h421 d bad u92 u101 u122 u125 u169 u171

private theorem h1159 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .G) → (w 16 = .G) → False := by
  intro x0 x1
  have u4 : (¬ (w 0 = .G)) := fun z => h1031 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h902 d bad z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u39 : (¬ (w 9 = .C)) := fun z => h1156 d bad z x1
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h590 d bad u4 z u3 u39)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h826 d bad x0 z
  have u28 : (¬ (w 6 = .G)) := fun z => h830 d bad z u31
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 u40 z)
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h444 d bad z u128
  have u126 : (¬ (Compatible (w 6) (w 10))) := fun z => h1135 d bad x1 u128 z
  have u26 : (¬ (w 6 = .U)) := fun z => h95 d bad u5 z u99
  have u25 : (¬ (w 6 = .A)) := fun z => h203 d bad z u42 u126
  exact h7 d bad u25 u26 u27 u28

private theorem h1160 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → False := by
  intro x0
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h1123 d bad z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h1128 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  have u3 : (¬ (w 0 = .C)) := fun z => h902 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h1031 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h1130 d bad z)
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h858 d bad x0 z
  have u72 : (¬ (w 17 = .G)) := fun z => h862 d bad z u75
  have u171 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h385 d bad u75 u84 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h484 d bad z u171
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad u50 z u145
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u169 : (Compatible (w 17) (w 21)) := Classical.byContradiction (fun z => h376 d bad u70 u85 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h1155 d bad z x0
  have u39 : (¬ (w 9 = .C)) := fun z => h1156 d bad z x0
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h590 d bad u4 z u3 u39)
  have u12 : (¬ (w 2 = .G)) := fun z => h1157 d bad z x0
  have u24 : (¬ (w 5 = .G)) := fun z => h1159 d bad z x0
  have u11 : (¬ (w 2 = .C)) := fun z => h1158 d bad u24 z x0
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u14 : (¬ (w 3 = .U)) := fun z => h815 d bad u9 z
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad u9 z
  have u15 : (¬ (w 3 = .C)) := fun z => h1108 d bad z u169 u171 u9 u92
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  exact h1054 d bad u23 u9 u16 u40

private theorem h1161 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 16 = .U)) → False := by
  intro x0
  have u68 : (¬ (w 16 = .G)) := fun z => h1160 d bad z
  have u67 : (¬ (w 16 = .C)) := fun z => h1148 d bad z
  have u65 : (¬ (w 16 = .A)) := fun z => h1132 d bad z
  exact h17 d bad u65 x0 u67 u68

private theorem h1162 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .A) → False := by
  intro x0
  have u68 : (¬ (w 16 = .G)) := fun z => h1160 d bad z
  have u67 : (¬ (w 16 = .C)) := fun z => h1148 d bad z
  exact h985 d bad x0 u67 u68

private theorem h1163 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → False := by
  intro x0
  have u68 : (¬ (w 16 = .G)) := fun z => h1160 d bad z
  have u67 : (¬ (w 16 = .C)) := fun z => h1148 d bad z
  exact h998 d bad x0 u67 u68

private theorem h1164 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 18 = .A)) → False := by
  intro x0
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h1161 d bad z)
  exact h52 d bad u66 x0

private theorem h1165 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → False := by
  intro x0
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h1161 d bad z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1146 d bad z)
  have u58 : (¬ (w 14 = .U)) := fun z => h1077 d bad z
  exact h909 d bad u55 u58 x0 u66

private theorem h1166 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 16) (w 21))) → False := by
  intro x0
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h1161 d bad z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h1071 d bad z)
  exact h360 d bad u66 u85 x0

private theorem h1168 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 17 = .C)) → False := by
  intro x0
  have u70 : (¬ (w 17 = .U)) := fun z => h1163 d bad z
  have u72 : (¬ (w 17 = .G)) := fun z => h1165 d bad z
  have u69 : (¬ (w 17 = .A)) := fun z => h1162 d bad z
  exact h18 d bad u69 u70 x0 u72

private theorem h1169 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 11) (w 18))) → False := by
  intro x0
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h1164 d bad z)
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h1070 d bad z)
  exact h260 d bad u46 u73 x0

private theorem h1173 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 17) (w 20))) → False := by
  intro x0
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h1168 d bad z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h1123 d bad z)
  exact h373 d bad u71 u84 x0

private theorem h1174 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 15) (w 17))) → False := by
  intro x0
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h1168 d bad z)
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h1147 d bad z)
  exact h342 d bad u64 u71 x0

private theorem h1178 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 9) (w 20)) → False := by
  intro x0
  have u160 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h1174 d bad z)
  have u143 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h1140 d bad z)
  have u140 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h1169 d bad z)
  have u137 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h1134 d bad z)
  exact h468 d bad x0 u137 u140 u143 u160

private theorem h1180 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .C) → False := by
  intro x0
  have u134 : (¬ (Compatible (w 9) (w 20))) := fun z => h1178 d bad z
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h1123 d bad z)
  exact h237 d bad x0 u84 u134

private theorem h1181 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 9 = .G)) → False := by
  intro x0
  have u39 : (¬ (w 9 = .C)) := fun z => h1180 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h1031 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h902 d bad z
  exact h590 d bad u4 x0 u3 u39

private theorem h1186 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .G)) → (w 5 = .C) → (¬ (w 2 = .C)) → False := by
  intro x0 x1 x2
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h1166 d bad z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h1130 d bad z)
  have u168 : (Compatible (w 17) (w 20)) := Classical.byContradiction (fun z => h1173 d bad z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1181 d bad z)
  have u13 : (¬ (w 3 = .A)) := fun z => h1053 d bad z u40 x0
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x2 x0)
  have u14 : (¬ (w 3 = .U)) := fun z => h815 d bad u9 z
  have u107 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h127 d bad u9 u42 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h1054 d bad x1 u9 z u40
  have u114 : (¬ (Compatible (w 3) (w 9))) := fun z => h412 d bad u92 u101 u107 z u165 u168
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  exact h157 d bad u15 u40 u114

private theorem h1187 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → False := by
  intro x0
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1181 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u168 : (Compatible (w 17) (w 20)) := Classical.byContradiction (fun z => h1173 d bad z)
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h1166 d bad z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h1130 d bad z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u119 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h177 d bad u19 u40 z)
  have u97 : (¬ (Compatible (w 1) (w 3))) := fun z => h438 d bad z u119
  have u115 : (¬ (Compatible (w 3) (w 10))) := fun z => h416 d bad u92 u101 z u119 u165 u168
  have u14 : (¬ (w 3 = .U)) := fun z => h87 d bad u5 z u97
  have u13 : (¬ (w 3 = .A)) := fun z => h159 d bad z u42 u115
  exact h1107 d bad x0 u14 u13

private theorem h1189 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .C)) → (¬ (w 5 = .G)) → False := by
  intro x0 x1
  have u10 : (¬ (w 2 = .U)) := fun z => h1041 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h1187 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x0 u12)
  have u23 : (¬ (w 5 = .C)) := fun z => h1186 d bad u12 z x0
  have u21 : (¬ (w 5 = .A)) := fun z => h538 d bad u9 z
  exact h6 d bad u21 u22 u23 x1

private theorem h1190 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .G)) → False := by
  intro x0
  have u22 : (¬ (w 5 = .U)) := fun z => h1047 d bad z
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1181 d bad z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u168 : (Compatible (w 17) (w 20)) := Classical.byContradiction (fun z => h1173 d bad z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h1130 d bad z)
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h1166 d bad z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h1189 d bad z x0)
  have u23 : (¬ (w 5 = .C)) := fun z => h545 d bad z u11
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1058 d bad x0 z u40 u11)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 x0)
  have u125 : (Compatible (w 6) (w 9)) := Classical.byContradiction (fun z => h201 d bad u27 u40 z)
  have u122 : (Compatible (w 5) (w 10)) := Classical.byContradiction (fun z => h187 d bad u21 u42 z)
  exact h420 d bad u92 u101 u122 u125 u165 u168

private theorem h1191 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 7 = .C)) → False := by
  intro x0
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h1190 d bad z)
  exact h38 d bad u24 x0

private theorem h1192 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → False := by
  intro x0
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h1190 d bad z)
  exact h826 d bad u24 x0

private theorem h1193 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → False := by
  intro x0
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h1191 d bad z)
  exact h830 d bad x0 u31

private theorem h1194 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 7) (w 9))) → False := by
  intro x0
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h1191 d bad z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h1181 d bad z)
  exact h213 d bad u31 u40 x0

private theorem h1196 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 6)) → False := by
  intro x0
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h1194 d bad z)
  exact h444 d bad x0 u128

private theorem h1197 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 6) (w 10)) → False := by
  intro x0
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h1194 d bad z)
  have u92 : (Compatible (w 0) (w 12)) := Classical.byContradiction (fun z => h1130 d bad z)
  have u101 : (Compatible (w 1) (w 11)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u165 : (Compatible (w 16) (w 21)) := Classical.byContradiction (fun z => h1166 d bad z)
  have u168 : (Compatible (w 17) (w 20)) := Classical.byContradiction (fun z => h1173 d bad z)
  exact h424 d bad u92 u101 x0 u128 u165 u168

private theorem h1198 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .U) → False := by
  intro x0
  have u99 : (¬ (Compatible (w 1) (w 6))) := fun z => h1196 d bad z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1039 d bad z)
  exact h95 d bad u5 x0 u99

private theorem h1200 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .A) → False := by
  intro x0
  have u126 : (¬ (Compatible (w 6) (w 10))) := fun z => h1197 d bad z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h1034 d bad z)
  exact h203 d bad x0 u42 u126

private theorem h1201 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : False := by
  have u26 : (¬ (w 6 = .U)) := fun z => h1198 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h1200 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h1192 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h1193 d bad z
  exact h7 d bad u25 u26 u27 u28

theorem law {w : Sequence 22} (d : UniqueDesigns w target) : ¬ (ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) := h1201 d
#print axioms law
end Port00
