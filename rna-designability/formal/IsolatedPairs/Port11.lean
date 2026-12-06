import IsolatedPairs.RivalList
import IsolatedPairs.Eligible
import IsolatedPairs.ExchangeColor
open RNA
namespace Port11
set_option autoImplicit false
set_option maxHeartbeats 0
set_option maxRecDepth 32000
macro "edge!" i:num j:num : term => `((⟨$i,$j,by decide⟩ : Arc 22))
def target : SecondaryStructure 22 := RivalList.make [edge! 0 10, edge! 2 9, edge! 3 5, edge! 6 8, edge! 11 21, edge! 13 20, edge! 14 16, edge! 17 19] (by decide)
private theorem h1 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 0 = .A)) → (¬ (w 0 = .U)) → (¬ (w 0 = .C)) → (¬ (w 0 = .G)) → False := fun a b c d => by cases eq : w 0 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h2 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 1 = .A)) → (¬ (w 1 = .U)) → (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → False := fun a b c d => by cases eq : w 1 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h3 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .A)) → (¬ (w 2 = .U)) → (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → False := fun a b c d => by cases eq : w 2 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h4 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .A)) → (¬ (w 3 = .U)) → (¬ (w 3 = .C)) → (¬ (w 3 = .G)) → False := fun a b c d => by cases eq : w 3 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h5 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .A)) → (¬ (w 4 = .U)) → (¬ (w 4 = .C)) → (¬ (w 4 = .G)) → False := fun a b c d => by cases eq : w 4 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h6 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 5 = .A)) → (¬ (w 5 = .U)) → (¬ (w 5 = .C)) → (¬ (w 5 = .G)) → False := fun a b c d => by cases eq : w 5 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h7 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .A)) → (¬ (w 6 = .U)) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → False := fun a b c d => by cases eq : w 6 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h8 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 7 = .A)) → (¬ (w 7 = .U)) → (¬ (w 7 = .C)) → (¬ (w 7 = .G)) → False := fun a b c d => by cases eq : w 7 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h12 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 11 = .A)) → (¬ (w 11 = .U)) → (¬ (w 11 = .C)) → (¬ (w 11 = .G)) → False := fun a b c d => by cases eq : w 11 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h13 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 12 = .A)) → (¬ (w 12 = .U)) → (¬ (w 12 = .C)) → (¬ (w 12 = .G)) → False := fun a b c d => by cases eq : w 12 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h14 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .A)) → (¬ (w 13 = .U)) → (¬ (w 13 = .C)) → (¬ (w 13 = .G)) → False := fun a b c d => by cases eq : w 13 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h15 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .A)) → (¬ (w 14 = .U)) → (¬ (w 14 = .C)) → (¬ (w 14 = .G)) → False := fun a b c d => by cases eq : w 14 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h16 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 15 = .A)) → (¬ (w 15 = .U)) → (¬ (w 15 = .C)) → (¬ (w 15 = .G)) → False := fun a b c d => by cases eq : w 15 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h17 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 16 = .A)) → (¬ (w 16 = .U)) → (¬ (w 16 = .C)) → (¬ (w 16 = .G)) → False := fun a b c d => by cases eq : w 16 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h18 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 17 = .A)) → (¬ (w 17 = .U)) → (¬ (w 17 = .C)) → (¬ (w 17 = .G)) → False := fun a b c d => by cases eq : w 17 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h19 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 18 = .A)) → (¬ (w 18 = .U)) → (¬ (w 18 = .C)) → (¬ (w 18 = .G)) → False := fun a b c d => by cases eq : w 18 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h20 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 19 = .A)) → (¬ (w 19 = .U)) → (¬ (w 19 = .C)) → (¬ (w 19 = .G)) → False := fun a b c d => by cases eq : w 19 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h23 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (¬ (w 10 = .U)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h24 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (¬ (w 10 = .A)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h25 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (¬ (w 10 = .G)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h26 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (¬ (w 10 = .C)) → False := fun a b => b ((d.1 (edge! 0 10) (by decide) : w 10 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h27 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (¬ (w 9 = .U)) → False := fun a b => b ((d.1 (edge! 2 9) (by decide) : w 9 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h28 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (¬ (w 9 = .A)) → False := fun a b => b ((d.1 (edge! 2 9) (by decide) : w 9 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h29 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (¬ (w 9 = .G)) → False := fun a b => b ((d.1 (edge! 2 9) (by decide) : w 9 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h30 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (¬ (w 9 = .C)) → False := fun a b => b ((d.1 (edge! 2 9) (by decide) : w 9 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h31 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (¬ (w 5 = .U)) → False := fun a b => b ((d.1 (edge! 3 5) (by decide) : w 5 = (w 3).comp).trans (congrArg Nucleotide.comp a))

private theorem h32 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (¬ (w 5 = .A)) → False := fun a b => b ((d.1 (edge! 3 5) (by decide) : w 5 = (w 3).comp).trans (congrArg Nucleotide.comp a))

private theorem h33 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (¬ (w 5 = .G)) → False := fun a b => b ((d.1 (edge! 3 5) (by decide) : w 5 = (w 3).comp).trans (congrArg Nucleotide.comp a))

private theorem h34 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (¬ (w 5 = .C)) → False := fun a b => b ((d.1 (edge! 3 5) (by decide) : w 5 = (w 3).comp).trans (congrArg Nucleotide.comp a))

private theorem h35 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .A) → (¬ (w 8 = .U)) → False := fun a b => b ((d.1 (edge! 6 8) (by decide) : w 8 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h36 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .U) → (¬ (w 8 = .A)) → False := fun a b => b ((d.1 (edge! 6 8) (by decide) : w 8 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h37 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (¬ (w 8 = .G)) → False := fun a b => b ((d.1 (edge! 6 8) (by decide) : w 8 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h38 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (¬ (w 8 = .C)) → False := fun a b => b ((d.1 (edge! 6 8) (by decide) : w 8 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h39 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .A) → (¬ (w 21 = .U)) → False := fun a b => b ((d.1 (edge! 11 21) (by decide) : w 21 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h40 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .U) → (¬ (w 21 = .A)) → False := fun a b => b ((d.1 (edge! 11 21) (by decide) : w 21 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h41 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (¬ (w 21 = .G)) → False := fun a b => b ((d.1 (edge! 11 21) (by decide) : w 21 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h42 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (¬ (w 21 = .C)) → False := fun a b => b ((d.1 (edge! 11 21) (by decide) : w 21 = (w 11).comp).trans (congrArg Nucleotide.comp a))

private theorem h43 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (¬ (w 20 = .U)) → False := fun a b => b ((d.1 (edge! 13 20) (by decide) : w 20 = (w 13).comp).trans (congrArg Nucleotide.comp a))

private theorem h44 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (¬ (w 20 = .A)) → False := fun a b => b ((d.1 (edge! 13 20) (by decide) : w 20 = (w 13).comp).trans (congrArg Nucleotide.comp a))

private theorem h45 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (¬ (w 20 = .G)) → False := fun a b => b ((d.1 (edge! 13 20) (by decide) : w 20 = (w 13).comp).trans (congrArg Nucleotide.comp a))

private theorem h46 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (¬ (w 20 = .C)) → False := fun a b => b ((d.1 (edge! 13 20) (by decide) : w 20 = (w 13).comp).trans (congrArg Nucleotide.comp a))

private theorem h47 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (¬ (w 16 = .U)) → False := fun a b => b ((d.1 (edge! 14 16) (by decide) : w 16 = (w 14).comp).trans (congrArg Nucleotide.comp a))

private theorem h48 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (¬ (w 16 = .A)) → False := fun a b => b ((d.1 (edge! 14 16) (by decide) : w 16 = (w 14).comp).trans (congrArg Nucleotide.comp a))

private theorem h49 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (¬ (w 16 = .G)) → False := fun a b => b ((d.1 (edge! 14 16) (by decide) : w 16 = (w 14).comp).trans (congrArg Nucleotide.comp a))

private theorem h50 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (¬ (w 16 = .C)) → False := fun a b => b ((d.1 (edge! 14 16) (by decide) : w 16 = (w 14).comp).trans (congrArg Nucleotide.comp a))

private theorem h51 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .A) → (¬ (w 19 = .U)) → False := fun a b => b ((d.1 (edge! 17 19) (by decide) : w 19 = (w 17).comp).trans (congrArg Nucleotide.comp a))

private theorem h52 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (¬ (w 19 = .A)) → False := fun a b => b ((d.1 (edge! 17 19) (by decide) : w 19 = (w 17).comp).trans (congrArg Nucleotide.comp a))

private theorem h53 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (¬ (w 19 = .G)) → False := fun a b => b ((d.1 (edge! 17 19) (by decide) : w 19 = (w 17).comp).trans (congrArg Nucleotide.comp a))

private theorem h54 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (¬ (w 19 = .C)) → False := fun a b => b ((d.1 (edge! 17 19) (by decide) : w 19 = (w 17).comp).trans (congrArg Nucleotide.comp a))

private theorem h55 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 1 = .U) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h56 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 1 = .A) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h57 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 1 = .G) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h58 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 1 = .C) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h59 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 2 = .U) → (¬ (Compatible (w 0) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h60 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 2 = .A) → (¬ (Compatible (w 0) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h61 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 2 = .G) → (¬ (Compatible (w 0) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h62 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 2 = .C) → (¬ (Compatible (w 0) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h63 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 4 = .U) → (¬ (Compatible (w 0) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h64 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 4 = .A) → (¬ (Compatible (w 0) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h65 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 4 = .G) → (¬ (Compatible (w 0) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h66 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 4 = .C) → (¬ (Compatible (w 0) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h67 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 5 = .U) → (¬ (Compatible (w 0) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h68 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 5 = .A) → (¬ (Compatible (w 0) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h69 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 5 = .G) → (¬ (Compatible (w 0) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h70 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 5 = .C) → (¬ (Compatible (w 0) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h71 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 7 = .U) → (¬ (Compatible (w 0) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h72 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 7 = .A) → (¬ (Compatible (w 0) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h73 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 7 = .G) → (¬ (Compatible (w 0) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h74 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 7 = .C) → (¬ (Compatible (w 0) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h75 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 8 = .U) → (¬ (Compatible (w 0) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h76 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 8 = .A) → (¬ (Compatible (w 0) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h77 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 8 = .G) → (¬ (Compatible (w 0) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h78 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 8 = .C) → (¬ (Compatible (w 0) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h83 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 21 = .U) → (¬ (Compatible (w 0) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h84 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 21 = .A) → (¬ (Compatible (w 0) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h85 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 21 = .G) → (¬ (Compatible (w 0) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h86 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 21 = .C) → (¬ (Compatible (w 0) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h87 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 2 = .U) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h88 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 2 = .A) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h89 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 2 = .G) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h90 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 2 = .C) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h91 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 3 = .U) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h92 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 3 = .A) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h93 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 3 = .G) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h94 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 3 = .C) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h95 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 4 = .U) → (¬ (Compatible (w 1) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h96 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 4 = .A) → (¬ (Compatible (w 1) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h97 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 4 = .G) → (¬ (Compatible (w 1) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h98 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 4 = .C) → (¬ (Compatible (w 1) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h99 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 5 = .U) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h100 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 5 = .A) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h101 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 5 = .G) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h102 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 5 = .C) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h103 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 6 = .U) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h104 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 6 = .A) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h105 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 6 = .G) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h106 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 6 = .C) → (¬ (Compatible (w 1) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h107 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 7 = .U) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h108 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 7 = .A) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h109 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 7 = .G) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h110 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 7 = .C) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h111 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 8 = .U) → (¬ (Compatible (w 1) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h112 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 8 = .A) → (¬ (Compatible (w 1) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h113 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 8 = .G) → (¬ (Compatible (w 1) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h114 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 8 = .C) → (¬ (Compatible (w 1) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h115 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 9 = .U) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h116 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 9 = .A) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h117 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 9 = .G) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h118 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 9 = .C) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h119 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 10 = .U) → (¬ (Compatible (w 1) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h120 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 10 = .A) → (¬ (Compatible (w 1) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h121 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 10 = .G) → (¬ (Compatible (w 1) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h122 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 10 = .C) → (¬ (Compatible (w 1) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h127 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 12 = .U) → (¬ (Compatible (w 1) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h128 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 12 = .A) → (¬ (Compatible (w 1) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h129 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 12 = .G) → (¬ (Compatible (w 1) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h130 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 12 = .C) → (¬ (Compatible (w 1) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h135 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 3 = .U) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h136 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 3 = .A) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h137 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 3 = .G) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h138 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 3 = .C) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h139 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 4 = .U) → (¬ (Compatible (w 2) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h140 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 4 = .A) → (¬ (Compatible (w 2) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h141 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 4 = .G) → (¬ (Compatible (w 2) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h142 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 4 = .C) → (¬ (Compatible (w 2) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h143 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 6 = .U) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h144 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 6 = .A) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h145 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 6 = .G) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h146 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 6 = .C) → (¬ (Compatible (w 2) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h147 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 7 = .U) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h148 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 7 = .A) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h149 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 7 = .G) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h150 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 7 = .C) → (¬ (Compatible (w 2) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h151 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 11 = .U) → (¬ (Compatible (w 2) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h152 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 11 = .A) → (¬ (Compatible (w 2) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h153 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 11 = .G) → (¬ (Compatible (w 2) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h154 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 11 = .C) → (¬ (Compatible (w 2) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h155 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 4 = .U) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h156 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 4 = .A) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h157 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 4 = .G) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h158 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (w 4 = .C) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h159 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 7 = .U) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h163 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 8 = .U) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h164 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 8 = .A) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h165 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 8 = .G) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h166 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (w 8 = .C) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h167 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 10 = .U) → (¬ (Compatible (w 3) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h168 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 10 = .A) → (¬ (Compatible (w 3) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h169 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 10 = .G) → (¬ (Compatible (w 3) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h170 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (w 10 = .C) → (¬ (Compatible (w 3) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h171 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (w 5 = .U) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h172 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .U) → (w 5 = .A) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h173 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (w 5 = .G) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h174 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .G) → (w 5 = .C) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h175 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (w 6 = .U) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h176 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .U) → (w 6 = .A) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h177 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (w 6 = .G) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h178 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .G) → (w 6 = .C) → (¬ (Compatible (w 4) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h183 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (w 8 = .U) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h184 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .U) → (w 8 = .A) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h185 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (w 8 = .G) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h186 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .G) → (w 8 = .C) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h187 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (w 9 = .U) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h188 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .U) → (w 9 = .A) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h189 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (w 9 = .G) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h190 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .G) → (w 9 = .C) → (¬ (Compatible (w 4) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h191 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .A) → (w 6 = .U) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h192 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (w 6 = .A) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h193 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .C) → (w 6 = .G) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h194 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .G) → (w 6 = .C) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h195 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .A) → (w 7 = .U) → (¬ (Compatible (w 5) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h196 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (w 7 = .A) → (¬ (Compatible (w 5) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h197 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .C) → (w 7 = .G) → (¬ (Compatible (w 5) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h198 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .G) → (w 7 = .C) → (¬ (Compatible (w 5) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h199 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .A) → (w 9 = .U) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h200 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (w 9 = .A) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h201 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .C) → (w 9 = .G) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h202 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .G) → (w 9 = .C) → (¬ (Compatible (w 5) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h203 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .A) → (w 7 = .U) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h204 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .U) → (w 7 = .A) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h205 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 7 = .G) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h206 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (w 7 = .C) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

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

private theorem h219 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .A) → (w 10 = .U) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h220 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .U) → (w 10 = .A) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h221 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .C) → (w 10 = .G) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h222 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .G) → (w 10 = .C) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h223 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .A) → (w 21 = .U) → (¬ (Compatible (w 9) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h224 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .U) → (w 21 = .A) → (¬ (Compatible (w 9) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h225 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .C) → (w 21 = .G) → (¬ (Compatible (w 9) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h226 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 9 = .G) → (w 21 = .C) → (¬ (Compatible (w 9) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h227 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .A) → (w 11 = .U) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h228 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .U) → (w 11 = .A) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h229 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .C) → (w 11 = .G) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h230 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .G) → (w 11 = .C) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h235 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .A) → (w 20 = .U) → (¬ (Compatible (w 10) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h236 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .U) → (w 20 = .A) → (¬ (Compatible (w 10) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h237 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .C) → (w 20 = .G) → (¬ (Compatible (w 10) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h238 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .G) → (w 20 = .C) → (¬ (Compatible (w 10) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h239 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .A) → (w 12 = .U) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h240 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .U) → (w 12 = .A) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h241 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (w 12 = .G) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h242 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (w 12 = .C) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h243 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .A) → (w 13 = .U) → (¬ (Compatible (w 11) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h244 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .U) → (w 13 = .A) → (¬ (Compatible (w 11) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h245 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (w 13 = .G) → (¬ (Compatible (w 11) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h246 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (w 13 = .C) → (¬ (Compatible (w 11) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h247 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .A) → (w 15 = .U) → (¬ (Compatible (w 11) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h248 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .U) → (w 15 = .A) → (¬ (Compatible (w 11) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h249 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (w 15 = .G) → (¬ (Compatible (w 11) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h250 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (w 15 = .C) → (¬ (Compatible (w 11) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h251 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .A) → (w 16 = .U) → (¬ (Compatible (w 11) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h252 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .U) → (w 16 = .A) → (¬ (Compatible (w 11) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h253 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (w 16 = .G) → (¬ (Compatible (w 11) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h254 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (w 16 = .C) → (¬ (Compatible (w 11) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h255 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .A) → (w 18 = .U) → (¬ (Compatible (w 11) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h256 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .U) → (w 18 = .A) → (¬ (Compatible (w 11) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h257 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (w 18 = .G) → (¬ (Compatible (w 11) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h258 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (w 18 = .C) → (¬ (Compatible (w 11) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h259 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .A) → (w 19 = .U) → (¬ (Compatible (w 11) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h260 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .U) → (w 19 = .A) → (¬ (Compatible (w 11) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h261 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (w 19 = .G) → (¬ (Compatible (w 11) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h262 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (w 19 = .C) → (¬ (Compatible (w 11) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h263 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 13 = .U) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h264 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 13 = .A) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h265 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 13 = .G) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h266 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 13 = .C) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h267 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 14 = .U) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h268 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 14 = .A) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h269 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 14 = .G) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h270 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 14 = .C) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h271 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 15 = .U) → (¬ (Compatible (w 12) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h272 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 15 = .A) → (¬ (Compatible (w 12) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h273 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 15 = .G) → (¬ (Compatible (w 12) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h274 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 15 = .C) → (¬ (Compatible (w 12) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h275 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 16 = .U) → (¬ (Compatible (w 12) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h276 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 16 = .A) → (¬ (Compatible (w 12) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h277 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 16 = .G) → (¬ (Compatible (w 12) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h278 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 16 = .C) → (¬ (Compatible (w 12) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h279 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 17 = .U) → (¬ (Compatible (w 12) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h280 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 17 = .A) → (¬ (Compatible (w 12) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h281 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 17 = .G) → (¬ (Compatible (w 12) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h282 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 17 = .C) → (¬ (Compatible (w 12) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h283 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 18 = .U) → (¬ (Compatible (w 12) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h284 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 18 = .A) → (¬ (Compatible (w 12) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h285 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 18 = .G) → (¬ (Compatible (w 12) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h286 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 18 = .C) → (¬ (Compatible (w 12) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h287 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 19 = .U) → (¬ (Compatible (w 12) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h288 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 19 = .A) → (¬ (Compatible (w 12) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h289 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 19 = .G) → (¬ (Compatible (w 12) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h290 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 19 = .C) → (¬ (Compatible (w 12) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h291 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 20 = .U) → (¬ (Compatible (w 12) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h292 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 20 = .A) → (¬ (Compatible (w 12) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h293 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 20 = .G) → (¬ (Compatible (w 12) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h294 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 20 = .C) → (¬ (Compatible (w 12) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h295 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 21 = .U) → (¬ (Compatible (w 12) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h296 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 21 = .A) → (¬ (Compatible (w 12) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h297 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 21 = .G) → (¬ (Compatible (w 12) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h298 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 21 = .C) → (¬ (Compatible (w 12) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h299 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 14 = .U) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h300 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (w 14 = .A) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h301 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (w 14 = .G) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h302 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (w 14 = .C) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h303 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 15 = .U) → (¬ (Compatible (w 13) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h304 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (w 15 = .A) → (¬ (Compatible (w 13) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h305 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (w 15 = .G) → (¬ (Compatible (w 13) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h306 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (w 15 = .C) → (¬ (Compatible (w 13) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h307 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 17 = .U) → (¬ (Compatible (w 13) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h308 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (w 17 = .A) → (¬ (Compatible (w 13) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h309 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (w 17 = .G) → (¬ (Compatible (w 13) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h310 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (w 17 = .C) → (¬ (Compatible (w 13) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h311 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 18 = .U) → (¬ (Compatible (w 13) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h312 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (w 18 = .A) → (¬ (Compatible (w 13) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h313 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (w 18 = .G) → (¬ (Compatible (w 13) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h314 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (w 18 = .C) → (¬ (Compatible (w 13) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h315 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (w 15 = .U) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h316 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 15 = .A) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h317 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (w 15 = .G) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h318 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 15 = .C) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h319 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (w 18 = .U) → (¬ (Compatible (w 14) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h320 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 18 = .A) → (¬ (Compatible (w 14) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h321 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (w 18 = .G) → (¬ (Compatible (w 14) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h322 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 18 = .C) → (¬ (Compatible (w 14) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h323 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (w 19 = .U) → (¬ (Compatible (w 14) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h324 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 19 = .A) → (¬ (Compatible (w 14) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h325 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (w 19 = .G) → (¬ (Compatible (w 14) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h326 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 19 = .C) → (¬ (Compatible (w 14) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h327 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .A) → (w 16 = .U) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h328 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .U) → (w 16 = .A) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h329 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .C) → (w 16 = .G) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h330 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 16 = .C) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h331 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .A) → (w 17 = .U) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h332 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .U) → (w 17 = .A) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h333 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .C) → (w 17 = .G) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h334 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 17 = .C) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h335 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .A) → (w 18 = .U) → (¬ (Compatible (w 15) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h339 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .A) → (w 19 = .U) → (¬ (Compatible (w 15) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h340 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .U) → (w 19 = .A) → (¬ (Compatible (w 15) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h341 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .C) → (w 19 = .G) → (¬ (Compatible (w 15) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h342 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 19 = .C) → (¬ (Compatible (w 15) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h343 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .A) → (w 20 = .U) → (¬ (Compatible (w 15) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h344 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .U) → (w 20 = .A) → (¬ (Compatible (w 15) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h345 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .C) → (w 20 = .G) → (¬ (Compatible (w 15) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h346 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 20 = .C) → (¬ (Compatible (w 15) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h347 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 17 = .U) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h348 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (w 17 = .A) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h349 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (w 17 = .G) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h350 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (w 17 = .C) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h351 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 18 = .U) → (¬ (Compatible (w 16) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h352 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (w 18 = .A) → (¬ (Compatible (w 16) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h353 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (w 18 = .G) → (¬ (Compatible (w 16) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h354 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (w 18 = .C) → (¬ (Compatible (w 16) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h355 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .A) → (w 20 = .U) → (¬ (Compatible (w 16) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h356 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .U) → (w 20 = .A) → (¬ (Compatible (w 16) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h357 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .C) → (w 20 = .G) → (¬ (Compatible (w 16) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h358 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (w 20 = .C) → (¬ (Compatible (w 16) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h359 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .A) → (w 18 = .U) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h360 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (w 18 = .A) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h361 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (w 18 = .G) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h362 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (w 18 = .C) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h363 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .A) → (w 19 = .U) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h364 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .U) → (w 19 = .A) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h365 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .C) → (w 19 = .G) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h366 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .G) → (w 19 = .C) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h367 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .A) → (w 20 = .U) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h368 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .U) → (w 20 = .A) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h369 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .C) → (w 20 = .G) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h370 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .G) → (w 20 = .C) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h371 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .A) → (w 20 = .U) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h372 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .U) → (w 20 = .A) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h373 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .C) → (w 20 = .G) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h374 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .G) → (w 20 = .C) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h375 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .A) → (w 21 = .U) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h376 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .U) → (w 21 = .A) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h377 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .C) → (w 21 = .G) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h378 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .G) → (w 21 = .C) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h379 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 11 = .C) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h380 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 11 = .G) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h381 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 11 = .C) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h382 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 11 = .G) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h383 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 11 = .A) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h384 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 11 = .U) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h385 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 11 = .A) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h386 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 11 = .U) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h387 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 1)) → False := by
  intro z0
  apply RivalList.ban d [edge! 0 1] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h388 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 2)) → (Compatible (w 9) (w 10)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 2, edge! 9 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h389 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 4)) → (Compatible (w 1) (w 3)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 4, edge! 1 3, edge! 9 21, edge! 10 20, edge! 11 15, edge! 12 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h390 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 4)) → (Compatible (w 1) (w 3)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 4, edge! 1 3, edge! 9 21, edge! 10 20, edge! 11 16, edge! 12 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h391 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 4)) → (Compatible (w 1) (w 3)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 17)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 4, edge! 1 3, edge! 9 21, edge! 10 20, edge! 11 18, edge! 12 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h392 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 4)) → (Compatible (w 1) (w 3)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 4, edge! 1 3, edge! 9 21, edge! 10 20, edge! 11 19, edge! 12 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h393 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 5)) → (Compatible (w 1) (w 4)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 5, edge! 1 4, edge! 9 21, edge! 10 20, edge! 11 15, edge! 12 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h394 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 5)) → (Compatible (w 1) (w 4)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 5, edge! 1 4, edge! 9 21, edge! 10 20, edge! 11 16, edge! 12 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h395 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 5)) → (Compatible (w 1) (w 4)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 17)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 5, edge! 1 4, edge! 9 21, edge! 10 20, edge! 11 18, edge! 12 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h396 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 5)) → (Compatible (w 1) (w 4)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 5, edge! 1 4, edge! 9 21, edge! 10 20, edge! 11 19, edge! 12 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h397 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 7)) → (Compatible (w 1) (w 6)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 7, edge! 1 6, edge! 9 21, edge! 10 20, edge! 11 15, edge! 12 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h398 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 7)) → (Compatible (w 1) (w 6)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 7, edge! 1 6, edge! 9 21, edge! 10 20, edge! 11 16, edge! 12 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h399 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 7)) → (Compatible (w 1) (w 6)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 17)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 7, edge! 1 6, edge! 9 21, edge! 10 20, edge! 11 18, edge! 12 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h400 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 7)) → (Compatible (w 1) (w 6)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 7, edge! 1 6, edge! 9 21, edge! 10 20, edge! 11 19, edge! 12 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h401 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 8)) → (Compatible (w 1) (w 7)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 8, edge! 1 7, edge! 9 21, edge! 10 20, edge! 11 15, edge! 12 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h402 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 8)) → (Compatible (w 1) (w 7)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 8, edge! 1 7, edge! 9 21, edge! 10 20, edge! 11 16, edge! 12 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h403 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 8)) → (Compatible (w 1) (w 7)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 17)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 8, edge! 1 7, edge! 9 21, edge! 10 20, edge! 11 18, edge! 12 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h404 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 8)) → (Compatible (w 1) (w 7)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → False := by
  intro z0 z1 z2 z3 z4 z5
  apply RivalList.ban d [edge! 0 8, edge! 1 7, edge! 9 21, edge! 10 20, edge! 11 19, edge! 12 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h408 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 21)) → (Compatible (w 1) (w 12)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 21, edge! 1 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h409 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 0) (w 21)) → (Compatible (w 10) (w 11)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 21, edge! 10 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h411 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 2)) → False := by
  intro z0
  apply RivalList.ban d [edge! 1 2] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h412 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 3)) → (Compatible (w 4) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 3, edge! 4 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h413 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 3)) → (Compatible (w 5) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 3, edge! 5 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h414 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 4)) → (Compatible (w 2) (w 3)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 4, edge! 2 3] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h415 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 4)) → (Compatible (w 5) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 4, edge! 5 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h417 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 5)) → (Compatible (w 2) (w 4)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 5, edge! 2 4] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h418 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 6)) → (Compatible (w 7) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 6, edge! 7 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h419 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 6)) → (Compatible (w 8) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 6, edge! 8 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h420 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 7)) → (Compatible (w 2) (w 6)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 7, edge! 2 6] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h421 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 7)) → (Compatible (w 8) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 7, edge! 8 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h423 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 8)) → (Compatible (w 2) (w 7)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 8, edge! 2 7] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h424 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 9)) → False := by
  intro z0
  apply RivalList.ban d [edge! 1 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h425 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 10)) → False := by
  intro z0
  apply RivalList.ban d [edge! 1 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h426 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 12)) → (Compatible (w 2) (w 11)) → (Compatible (w 3) (w 10)) → (Compatible (w 4) (w 6)) → (Compatible (w 7) (w 9)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 1 12, edge! 2 11, edge! 3 10, edge! 4 6, edge! 7 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h431 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 2) (w 3)) → (Compatible (w 5) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 3, edge! 5 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h432 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 2) (w 4)) → (Compatible (w 5) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 4, edge! 5 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h434 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 2) (w 6)) → (Compatible (w 8) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 6, edge! 8 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h435 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 2) (w 7)) → (Compatible (w 8) (w 9)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 7, edge! 8 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h436 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 3) (w 4)) → False := by
  intro z0
  apply RivalList.ban d [edge! 3 4] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h437 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 3) (w 7)) → (Compatible (w 4) (w 6)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 7, edge! 4 6] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h441 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 3) (w 8)) → (Compatible (w 5) (w 6)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 8, edge! 5 6] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h442 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 3) (w 8)) → (Compatible (w 5) (w 7)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 8, edge! 5 7] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h443 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 4) (w 5)) → False := by
  intro z0
  apply RivalList.ban d [edge! 4 5] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h445 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 4) (w 8)) → (Compatible (w 5) (w 6)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 4 8, edge! 5 6] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h446 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 4) (w 8)) → (Compatible (w 5) (w 7)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 4 8, edge! 5 7] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h447 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 6) (w 7)) → False := by
  intro z0
  apply RivalList.ban d [edge! 6 7] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h448 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 7) (w 8)) → False := by
  intro z0
  apply RivalList.ban d [edge! 7 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h449 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 11) (w 12)) → False := by
  intro z0
  apply RivalList.ban d [edge! 11 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h450 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 11) (w 13)) → (Compatible (w 20) (w 21)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 11 13, edge! 20 21] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h451 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 13)) → False := by
  intro z0
  apply RivalList.ban d [edge! 12 13] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h452 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 14)) → (Compatible (w 15) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 14, edge! 15 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h453 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 14)) → (Compatible (w 16) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 14, edge! 16 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h454 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 15)) → (Compatible (w 13) (w 14)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 15, edge! 13 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h455 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 15)) → (Compatible (w 16) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 15, edge! 16 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h457 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 16)) → (Compatible (w 13) (w 15)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 16, edge! 13 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h458 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 17)) → (Compatible (w 18) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 17, edge! 18 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h459 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 17)) → (Compatible (w 19) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 17, edge! 19 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h460 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 18)) → (Compatible (w 13) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 18, edge! 13 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h461 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 18)) → (Compatible (w 19) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 18, edge! 19 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h463 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 19)) → (Compatible (w 13) (w 18)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 12 19, edge! 13 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h464 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 20)) → False := by
  intro z0
  apply RivalList.ban d [edge! 12 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h465 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 21)) → False := by
  intro z0
  apply RivalList.ban d [edge! 12 21] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h466 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 13) (w 14)) → (Compatible (w 15) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 13 14, edge! 15 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h467 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 13) (w 14)) → (Compatible (w 16) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 13 14, edge! 16 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h468 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 13) (w 15)) → (Compatible (w 16) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 13 15, edge! 16 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h469 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 13) (w 17)) → (Compatible (w 18) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 13 17, edge! 18 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h470 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 13) (w 17)) → (Compatible (w 19) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 13 17, edge! 19 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h471 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 13) (w 18)) → (Compatible (w 19) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 13 18, edge! 19 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h472 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 14) (w 15)) → False := by
  intro z0
  apply RivalList.ban d [edge! 14 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h473 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 14) (w 18)) → (Compatible (w 15) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 14 18, edge! 15 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h477 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 14) (w 19)) → (Compatible (w 16) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 14 19, edge! 16 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h478 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 14) (w 19)) → (Compatible (w 16) (w 18)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 14 19, edge! 16 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h479 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 15) (w 16)) → False := by
  intro z0
  apply RivalList.ban d [edge! 15 16] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h480 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 15) (w 18)) → (Compatible (w 16) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 15 18, edge! 16 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h482 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 15) (w 19)) → (Compatible (w 16) (w 18)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 15 19, edge! 16 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h483 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 17) (w 18)) → False := by
  intro z0
  apply RivalList.ban d [edge! 17 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h484 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 18) (w 19)) → False := by
  intro z0
  apply RivalList.ban d [edge! 18 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h486 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → False := by
  intro x0 x1 x2
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h56 d bad z x0 u89
  have u42 : (¬ (w 10 = .U)) := fun z => h119 d bad x0 z u105
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 x2 x1)
  exact h23 d bad u1 u42

private theorem h488 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .G) → (¬ (w 15 = .G)) → (¬ (w 14 = .G)) → (¬ (w 15 = .A)) → (¬ (w 14 = .A)) → (Compatible (w 16) (w 18)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z x5
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h478 d bad z x5
  have u59 : (¬ (w 14 = .C)) := fun z => h325 d bad z x0 u156
  have u63 : (¬ (w 15 = .C)) := fun z => h341 d bad z x0 u160
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad x4 z u59 x2)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad x3 z u63 x1)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad u58 z)
  exact h328 d bad u62 u65 u157

private theorem h490 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .U) → (¬ (w 15 = .G)) → (¬ (w 14 = .G)) → (¬ (w 15 = .U)) → (¬ (w 14 = .U)) → (Compatible (w 16) (w 18)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z x5
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h478 d bad z x5
  have u57 : (¬ (w 14 = .A)) := fun z => h323 d bad z x0 u156
  have u61 : (¬ (w 15 = .A)) := fun z => h339 d bad z x0 u160
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 x4 z x2)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d bad u61 x3 z x1)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad u59 z)
  exact h329 d bad u63 u68 u157

private theorem h492 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (¬ (w 17 = .A)) → (¬ (w 13 = .U)) → (¬ (w 12 = .U)) → (¬ (w 12 = .C)) → (¬ (Compatible (w 14) (w 19))) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h467 d bad z x6
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h453 d bad z x6
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x7
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x7
  have u52 : (¬ (w 12 = .G)) := fun z => h270 d bad z x0 u142
  have u56 : (¬ (w 13 = .G)) := fun z => h302 d bad z x0 u150
  have u80 : (¬ (w 19 = .G)) := fun z => h325 d bad x0 z x5
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z x3 x4 u52)
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad u49 z u145
  have u82 : (¬ (w 20 = .U)) := fun z => h291 d bad u49 z u148
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad x1 u70 u71 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h43 d bad z u82
  have u55 : (¬ (w 13 = .C)) := fun z => h309 d bad z u72 u152
  exact h14 d bad u53 x2 u55 u56

private theorem h493 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (¬ (w 17 = .G)) → (¬ (w 13 = .C)) → (¬ (w 17 = .A)) → (¬ (w 13 = .U)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x5
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x5
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad x0 z u145
  have u82 : (¬ (w 20 = .U)) := fun z => h291 d bad x0 z u148
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad x3 u70 z x1)
  have u53 : (¬ (w 13 = .A)) := fun z => h43 d bad z u82
  have u56 : (¬ (w 13 = .G)) := fun z => h310 d bad z u71 u152
  exact h14 d bad u53 x4 x2 u56

private theorem h494 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .A) → (¬ (w 12 = .C)) → (Compatible (w 16) (w 18)) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4
  have u154 : (¬ (Compatible (w 14) (w 15))) := fun z => h472 d bad z
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z x2
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h478 d bad z x2
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h468 d bad z x3
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h467 d bad z x3
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h455 d bad z x3
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x4
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x4
  have u50 : (¬ (w 12 = .U)) := fun z => h272 d bad z x0 u143
  have u54 : (¬ (w 13 = .U)) := fun z => h304 d bad z x0 u151
  have u58 : (¬ (w 14 = .U)) := fun z => h316 d bad z x0 u154
  have u66 : (¬ (w 16 = .U)) := fun z => h327 d bad x0 z u157
  have u78 : (¬ (w 19 = .U)) := fun z => h339 d bad x0 z u160
  have u57 : (¬ (w 14 = .A)) := fun z => h47 d bad z u66
  have u69 : (¬ (w 17 = .A)) := fun z => h51 d bad z u78
  have u59 : (¬ (w 14 = .C)) := fun z => h492 d bad z u69 u54 u50 x1 u156 x3 x4
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad u57 u58 u59 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h301 d bad z u60 u150
  have u79 : (¬ (w 19 = .C)) := fun z => h326 d bad u60 z u156
  have u72 : (¬ (w 17 = .G)) := fun z => h54 d bad z u79
  have u49 : (¬ (w 12 = .A)) := fun z => h493 d bad z u72 u55 u69 u54 x4
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 x1 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad u52 z u145
  have u83 : (¬ (w 20 = .C)) := fun z => h294 d bad u52 z u148
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u56 : (¬ (w 13 = .G)) := fun z => h46 d bad z u83
  have u53 : (¬ (w 13 = .A)) := fun z => h307 d bad z u70 u152
  exact h14 d bad u53 u54 u55 u56

private theorem h495 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (¬ (w 13 = .C)) → (¬ (w 13 = .A)) → (¬ (w 12 = .A)) → (¬ (w 12 = .C)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x5
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x5
  have u52 : (¬ (w 12 = .G)) := fun z => h282 d bad z x0 u145
  have u56 : (¬ (w 13 = .G)) := fun z => h310 d bad z x0 u152
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad x3 z x4 u52)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad x2 z x1 u56)
  have u81 : (¬ (w 20 = .A)) := fun z => h292 d bad u50 z u148
  exact h44 d bad u54 u81

private theorem h496 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (¬ (w 17 = .U)) → (¬ (w 13 = .A)) → (¬ (w 12 = .A)) → (¬ (w 12 = .C)) → (¬ (Compatible (w 14) (w 19))) → (¬ (Compatible (w 13) (w 14))) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x7
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x7
  have u55 : (¬ (w 13 = .C)) := fun z => h301 d bad z x0 x6
  have u79 : (¬ (w 19 = .C)) := fun z => h326 d bad x0 z x5
  have u72 : (¬ (w 17 = .G)) := fun z => h54 d bad z u79
  have u71 : (¬ (w 17 = .C)) := fun z => h495 d bad z u55 x2 x3 x4 x7
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z x1 u71 u72)
  have u50 : (¬ (w 12 = .U)) := fun z => h280 d bad z u69 u145
  have u54 : (¬ (w 13 = .U)) := fun z => h308 d bad z u69 u152
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad x3 u50 x4 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad x2 u54 u55 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h294 d bad u52 z u148
  exact h46 d bad u56 u83

private theorem h497 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .U) → (¬ (w 15 = .G)) → (¬ (w 12 = .C)) → (Compatible (w 16) (w 18)) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u154 : (¬ (Compatible (w 14) (w 15))) := fun z => h472 d bad z
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u61 : (¬ (w 15 = .A)) := fun z => h494 d bad z x2 x3 x4 x5
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z x3
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h478 d bad z x3
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h468 d bad z x4
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h467 d bad z x4
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h455 d bad z x4
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h453 d bad z x4
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x5
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x5
  have u49 : (¬ (w 12 = .A)) := fun z => h271 d bad z x0 u143
  have u53 : (¬ (w 13 = .A)) := fun z => h303 d bad z x0 u151
  have u57 : (¬ (w 14 = .A)) := fun z => h315 d bad z x0 u154
  have u65 : (¬ (w 16 = .A)) := fun z => h328 d bad x0 z u157
  have u77 : (¬ (w 19 = .A)) := fun z => h340 d bad x0 z u160
  have u58 : (¬ (w 14 = .U)) := fun z => h48 d bad z u65
  have u70 : (¬ (w 17 = .U)) := fun z => h52 d bad z u77
  have u60 : (¬ (w 14 = .G)) := fun z => h496 d bad z u70 u53 u49 x2 u156 u150 x5
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u80 : (¬ (w 19 = .G)) := fun z => h488 d bad z x1 u60 u61 u57 x3
  have u52 : (¬ (w 12 = .G)) := fun z => h270 d bad z u59 u142
  have u56 : (¬ (w 13 = .G)) := fun z => h302 d bad z u59 u150
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z x2 u52)
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad u50 z u145
  have u81 : (¬ (w 20 = .A)) := fun z => h292 d bad u50 z u148
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad u69 u70 u71 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h44 d bad z u81
  have u55 : (¬ (w 13 = .C)) := fun z => h309 d bad z u72 u152
  exact h14 d bad u53 u54 u55 u56

private theorem h498 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (¬ (w 13 = .C)) → (¬ (w 13 = .G)) → False := by
  intro x0 x1 x2
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u53 : (¬ (w 13 = .A)) := fun z => h264 d bad x0 z u141
  have u81 : (¬ (w 20 = .A)) := fun z => h292 d bad x0 z u148
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z x1 x2)
  exact h44 d bad u54 u81

private theorem h499 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .C)) → (¬ (w 13 = .G)) → (¬ (w 12 = .G)) → (¬ (w 12 = .C)) → False := by
  intro x0 x1 x2 x3
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u50 : (¬ (w 12 = .U)) := fun z => h498 d bad z x0 x1
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 x3 x2)
  have u54 : (¬ (w 13 = .U)) := fun z => h263 d bad u49 z u141
  have u82 : (¬ (w 20 = .U)) := fun z => h291 d bad u49 z u148
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 x0 x1)
  exact h43 d bad u53 u82

private theorem h500 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (¬ (w 17 = .G)) → (¬ (w 17 = .C)) → (¬ (w 14 = .G)) → (¬ (w 15 = .U)) → (¬ (w 15 = .G)) → (Compatible (w 16) (w 18)) → (¬ (Compatible (w 12) (w 14))) → (¬ (Compatible (w 12) (w 17))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u58 : (¬ (w 14 = .U)) := fun z => h267 d bad x0 z x7
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad x0 z x8
  have u78 : (¬ (w 19 = .U)) := fun z => h490 d bad z x5 x3 x4 u58 x6
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 x2 x1)
  exact h51 d bad u69 u78

private theorem h501 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 15 = .G)) → (¬ (w 12 = .C)) → (Compatible (w 16) (w 18)) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4
  have u154 : (¬ (Compatible (w 14) (w 15))) := fun z => h472 d bad z
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u61 : (¬ (w 15 = .A)) := fun z => h494 d bad z x1 x2 x3 x4
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z x2
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h478 d bad z x2
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h468 d bad z x3
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h455 d bad z x3
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h453 d bad z x3
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x4
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x4
  have u62 : (¬ (w 15 = .U)) := fun z => h497 d bad z x0 x1 x2 x3 x4
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d bad u61 u62 z x0)
  have u52 : (¬ (w 12 = .G)) := fun z => h274 d bad z u63 u143
  have u56 : (¬ (w 13 = .G)) := fun z => h306 d bad z u63 u151
  have u60 : (¬ (w 14 = .G)) := fun z => h318 d bad z u63 u154
  have u68 : (¬ (w 16 = .G)) := fun z => h329 d bad u63 z u157
  have u80 : (¬ (w 19 = .G)) := fun z => h341 d bad u63 z u160
  have u59 : (¬ (w 14 = .C)) := fun z => h49 d bad z u68
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h499 d bad z u56 u52 x1)
  have u72 : (¬ (w 17 = .G)) := fun z => h309 d bad u55 z u152
  have u49 : (¬ (w 12 = .A)) := fun z => h500 d bad z u72 u71 u60 u62 x0 x2 u142 u145
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z x1 u52)
  have u57 : (¬ (w 14 = .A)) := fun z => h268 d bad u50 z u142
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad u50 z u145
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z u59 u60)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u77 : (¬ (w 19 = .A)) := fun z => h324 d bad u58 z u156
  exact h52 d bad u70 u77

private theorem h502 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .C) → (¬ (w 13 = .C)) → (¬ (w 12 = .C)) → (Compatible (w 16) (w 20)) → False := by
  intro x0 x1 x2 x3
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h468 d bad z x3
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h455 d bad z x3
  have u52 : (¬ (w 12 = .G)) := fun z => h274 d bad z x0 u143
  have u56 : (¬ (w 13 = .G)) := fun z => h306 d bad z x0 u151
  exact h499 d bad x1 u56 u52 x2

private theorem h503 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (¬ (w 13 = .G)) → (¬ (w 14 = .G)) → (¬ (w 14 = .C)) → (¬ (w 13 = .C)) → (¬ (Compatible (w 14) (w 19))) → (¬ (Compatible (w 13) (w 14))) → (¬ (Compatible (w 13) (w 17))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h307 d bad z x0 x7
  have u58 : (¬ (w 14 = .U)) := fun z => h324 d bad z u77 x5
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z x4 x1)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d bad z u58 x3 x2)
  exact h300 d bad u54 u57 x6

private theorem h504 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .G)) → (¬ (w 17 = .G)) → (¬ (w 14 = .G)) → (¬ (w 14 = .C)) → (¬ (w 13 = .C)) → (¬ (w 12 = .C)) → (¬ (Compatible (w 14) (w 19))) → (¬ (Compatible (w 13) (w 14))) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x8
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x8
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h499 d bad x4 x0 z x5)
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad u52 z u145
  have u70 : (¬ (w 17 = .U)) := fun z => h503 d bad z x0 x2 x3 x4 x6 x7 u152
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 x1)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h308 d bad z u69 u152
  have u57 : (¬ (w 14 = .A)) := fun z => h323 d bad z u78 x6
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 x4 x0)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z x3 x2)
  exact h299 d bad u53 u58 x7

private theorem h505 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (¬ (w 11 = .C)) → (¬ (w 11 = .G)) → False := by
  intro x0 x1 x2
  have u135 : (¬ (Compatible (w 11) (w 12))) := fun z => h449 d bad z
  have u149 : (¬ (Compatible (w 12) (w 21))) := fun z => h465 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h239 d bad z x0 u135
  have u85 : (¬ (w 21 = .A)) := fun z => h296 d bad x0 z u149
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z x1 x2)
  exact h40 d bad u46 u85

private theorem h507 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (¬ (w 17 = .G)) → (¬ (w 14 = .G)) → (¬ (w 13 = .C)) → (¬ (w 14 = .C)) → (¬ (Compatible (w 14) (w 19))) → (¬ (Compatible (w 12) (w 14))) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h263 d bad x0 z u141
  have u58 : (¬ (w 14 = .U)) := fun z => h267 d bad x0 z x6
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h493 d bad x0 x1 x3 z u54 x7)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d bad z u58 x4 x2)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  exact h323 d bad u57 u78 x5

private theorem h508 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (Compatible (w 16) (w 18)) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z x1
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h478 d bad z x1
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h468 d bad z x2
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h467 d bad z x2
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h453 d bad z x2
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x3
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x3
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h265 d bad z x0 u141
  have u59 : (¬ (w 14 = .C)) := fun z => h302 d bad x0 z u150
  have u71 : (¬ (w 17 = .C)) := fun z => h310 d bad x0 z u152
  have u52 : (¬ (w 12 = .G)) := fun z => h294 d bad z u83 u148
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h501 d bad z u51 x1 x2 x3)
  have u55 : (¬ (w 13 = .C)) := fun z => h305 d bad z u64 u151
  have u67 : (¬ (w 16 = .C)) := fun z => h330 d bad u64 z u157
  have u79 : (¬ (w 19 = .C)) := fun z => h342 d bad u64 z u160
  have u60 : (¬ (w 14 = .G)) := fun z => h50 d bad z u67
  have u72 : (¬ (w 17 = .G)) := fun z => h54 d bad z u79
  have u49 : (¬ (w 12 = .A)) := fun z => h507 d bad z u72 u60 u55 u59 u156 u142 x3
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u57 : (¬ (w 14 = .A)) := fun z => h268 d bad u50 z u142
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad u50 z u145
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z u59 u60)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u77 : (¬ (w 19 = .A)) := fun z => h324 d bad u58 z u156
  exact h52 d bad u70 u77

private theorem h509 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (¬ (w 13 = .C)) → (Compatible (w 16) (w 18)) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4
  have u154 : (¬ (Compatible (w 14) (w 15))) := fun z => h472 d bad z
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h508 d bad z x2 x3 x4
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z x2
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h478 d bad z x2
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h467 d bad z x3
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h455 d bad z x3
  have u51 : (¬ (w 12 = .C)) := fun z => h273 d bad z x0 u143
  have u59 : (¬ (w 14 = .C)) := fun z => h317 d bad z x0 u154
  have u67 : (¬ (w 16 = .C)) := fun z => h330 d bad x0 z u157
  have u79 : (¬ (w 19 = .C)) := fun z => h342 d bad x0 z u160
  have u60 : (¬ (w 14 = .G)) := fun z => h50 d bad z u67
  have u72 : (¬ (w 17 = .G)) := fun z => h54 d bad z u79
  exact h504 d bad u56 u72 u60 u59 x1 u51 u156 u150 x4

private theorem h510 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (¬ (w 15 = .C)) → (¬ (w 15 = .G)) → False := by
  intro x0 x1 x2
  have u154 : (¬ (Compatible (w 14) (w 15))) := fun z => h472 d bad z
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h316 d bad x0 z u154
  have u62 : (¬ (w 15 = .U)) := fun z => h328 d bad z u65 u157
  exact h16 d bad u61 u62 x1 x2

private theorem h511 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 15 = .C)) → (¬ (w 14 = .C)) → (¬ (w 14 = .G)) → (¬ (w 15 = .G)) → False := by
  intro x0 x1 x2 x3
  have u154 : (¬ (Compatible (w 14) (w 15))) := fun z => h472 d bad z
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u58 : (¬ (w 14 = .U)) := fun z => h510 d bad z x0 x3
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d bad z u58 x1 x2)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad u57 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h315 d bad u57 z u154
  have u61 : (¬ (w 15 = .A)) := fun z => h327 d bad z u66 u157
  exact h16 d bad u61 u62 x0 x3

private theorem h512 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .C)) → (¬ (w 17 = .G)) → (¬ (w 14 = .G)) → (¬ (w 15 = .G)) → (¬ (w 13 = .C)) → (¬ (w 13 = .G)) → (¬ (Compatible (w 15) (w 19))) → (¬ (Compatible (w 14) (w 19))) → (¬ (Compatible (w 13) (w 14))) → (¬ (Compatible (w 13) (w 17))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u70 : (¬ (w 17 = .U)) := fun z => h503 d bad z x5 x2 x0 x4 x7 x8 x9
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h511 d bad z x0 x2 x3)
  have u80 : (¬ (w 19 = .G)) := fun z => h341 d bad u63 z x6
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 x1)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h308 d bad z u69 x9
  have u57 : (¬ (w 14 = .A)) := fun z => h323 d bad z u78 x7
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 x4 x5)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z x0 x2)
  exact h299 d bad u53 u58 x8

private theorem h513 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .A) → (¬ (w 14 = .U)) → (¬ (w 14 = .G)) → (¬ (w 15 = .G)) → (¬ (w 13 = .C)) → (¬ (w 13 = .G)) → (Compatible (w 16) (w 18)) → (¬ (Compatible (w 13) (w 15))) → (¬ (Compatible (w 13) (w 17))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h308 d bad z x0 x8
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h490 d bad u78 x3 x2 z x1 x6)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 x4 x5)
  exact h303 d bad u53 u62 x7

private theorem h514 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .C)) → (Compatible (w 16) (w 18)) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h508 d bad z x1 x2 x3
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z x1
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h478 d bad z x1
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h468 d bad z x2
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h467 d bad z x2
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h453 d bad z x2
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x3
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x3
  have u64 : (¬ (w 15 = .G)) := fun z => h509 d bad z x0 x1 x2 x3
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h501 d bad u64 z x1 x2 x3)
  have u60 : (¬ (w 14 = .G)) := fun z => h269 d bad u51 z u142
  have u72 : (¬ (w 17 = .G)) := fun z => h281 d bad u51 z u145
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h512 d bad z u72 u60 u64 x0 u56 u160 u156 u150 u152)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad u59 z)
  have u80 : (¬ (w 19 = .G)) := fun z => h325 d bad u59 z u156
  have u63 : (¬ (w 15 = .C)) := fun z => h329 d bad z u68 u157
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u58 : (¬ (w 14 = .U)) := fun z => h510 d bad z u63 u64
  have u69 : (¬ (w 17 = .A)) := fun z => h513 d bad z u58 u60 u64 x0 u56 x1 u151 u152
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad u70 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h307 d bad z u70 u152
  have u62 : (¬ (w 15 = .U)) := fun z => h340 d bad z u77 u160
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z x0 u56)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 u64)
  exact h304 d bad u54 u61 u151

private theorem h515 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 16) (w 18)) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h468 d bad z x1
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h514 d bad z x0 x1 x2)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h45 d bad u55 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h305 d bad u55 z u151
  have u51 : (¬ (w 12 = .C)) := fun z => h293 d bad z u84 u148
  exact h501 d bad u64 u51 x0 x1 x2

private theorem h517 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (w 14 = .C) → False := by
  intro x0 x1
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad x1 z)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u162 : (Compatible (w 16) (w 17)) := Classical.byContradiction (fun z => h350 d bad u68 x0 z)
  have u156 : (Compatible (w 14) (w 19)) := Classical.byContradiction (fun z => h325 d bad x1 u80 z)
  exact h477 d bad u156 u162

private theorem h518 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (¬ (w 18 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2
  have u165 : (¬ (Compatible (w 17) (w 18))) := fun z => h483 d bad z
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u73 : (¬ (w 18 = .A)) := fun z => h360 d bad x0 z u165
  have u74 : (¬ (w 18 = .U)) := fun z => h364 d bad z u77 u166
  exact h19 d bad u73 u74 x1 x2

private theorem h519 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (¬ (w 18 = .G)) → (¬ (w 17 = .G)) → (¬ (Compatible (w 16) (w 18))) → False := by
  intro x0 x1 x2 x3
  have u165 : (¬ (Compatible (w 17) (w 18))) := fun z => h483 d bad z
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad x0 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h354 d bad u68 z x3
  have u71 : (¬ (w 17 = .C)) := fun z => h517 d bad z x0
  have u70 : (¬ (w 17 = .U)) := fun z => h518 d bad z u75 x1
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 x2)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u74 : (¬ (w 18 = .U)) := fun z => h359 d bad u69 z u165
  have u73 : (¬ (w 18 = .A)) := fun z => h363 d bad z u78 u166
  exact h19 d bad u73 u74 u75 x1

private theorem h520 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (w 13 = .C) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h45 d bad x1 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h293 d bad z u84 u148
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h471 d bad z x3
  have u76 : (¬ (w 18 = .G)) := fun z => h313 d bad x1 z u153
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x3
  have u72 : (¬ (w 17 = .G)) := fun z => h309 d bad x1 z u152
  have u52 : (¬ (w 12 = .G)) := fun z => h266 d bad z x1 u141
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h515 d bad z x2 x3
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h453 d bad z x2
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h461 d bad z x3
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x3
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h268 d bad z x0 u142
  have u73 : (¬ (w 18 = .A)) := fun z => h352 d bad u66 z u163
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad u49 z u145
  have u74 : (¬ (w 18 = .U)) := fun z => h283 d bad u49 z u146
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h19 d bad u73 u74 z u76)
  have u80 : (¬ (w 19 = .G)) := fun z => h365 d bad u75 z u166
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u162 : (Compatible (w 16) (w 17)) := Classical.byContradiction (fun z => h348 d bad u66 u69 z)
  have u156 : (Compatible (w 14) (w 19)) := Classical.byContradiction (fun z => h323 d bad x0 u78 z)
  exact h477 d bad u156 u162

private theorem h521 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h515 d bad z x1 x2
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h467 d bad z x1
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h453 d bad z x1
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h471 d bad z x2
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x2
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h461 d bad z x2
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x2
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h266 d bad z x0 u141
  have u60 : (¬ (w 14 = .G)) := fun z => h301 d bad x0 z u150
  have u72 : (¬ (w 17 = .G)) := fun z => h309 d bad x0 z u152
  have u76 : (¬ (w 18 = .G)) := fun z => h313 d bad x0 z u153
  have u51 : (¬ (w 12 = .C)) := fun z => h293 d bad z u84 u148
  have u59 : (¬ (w 14 = .C)) := fun z => h519 d bad z u76 u72 u163
  have u57 : (¬ (w 14 = .A)) := fun z => h520 d bad z x0 x1 x2
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z u59 u60)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad u58 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h267 d bad z u58 u142
  have u74 : (¬ (w 18 = .U)) := fun z => h351 d bad u65 z u163
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad u50 z u145
  have u73 : (¬ (w 18 = .A)) := fun z => h284 d bad u50 z u146
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h19 d bad u73 u74 z u76)
  have u80 : (¬ (w 19 = .G)) := fun z => h365 d bad u75 z u166
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad u70 z)
  have u162 : (Compatible (w 16) (w 17)) := Classical.byContradiction (fun z => h347 d bad u65 u70 z)
  have u156 : (Compatible (w 14) (w 19)) := Classical.byContradiction (fun z => h324 d bad u58 u77 z)
  exact h477 d bad u156 u162

private theorem h522 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 18 = .G)) → (w 17 = .U) → (¬ (w 17 = .G)) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x4
  have u53 : (¬ (w 13 = .A)) := fun z => h307 d bad z x1 u152
  have u55 : (¬ (w 13 = .C)) := fun z => h521 d bad z x3 x4
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h515 d bad z x3 x4
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h467 d bad z x3
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h453 d bad z x3
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h471 d bad z x4
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h461 d bad z x4
  have u59 : (¬ (w 14 = .C)) := fun z => h519 d bad z x0 x2 u163
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h518 d bad x1 z x0)
  have u52 : (¬ (w 12 = .G)) := fun z => h286 d bad z u75 u146
  have u56 : (¬ (w 13 = .G)) := fun z => h314 d bad z u75 u153
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h499 d bad u55 u56 u52 z)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u60 : (¬ (w 14 = .G)) := fun z => h269 d bad u51 z u142
  have u57 : (¬ (w 14 = .A)) := fun z => h300 d bad u54 z u150
  have u156 : (Compatible (w 14) (w 19)) := Classical.byContradiction (fun z => h503 d bad x1 u56 u60 u59 u55 z u150 u152)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z u59 u60)
  have u162 : (¬ (Compatible (w 16) (w 17))) := fun z => h477 d bad u156 z
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad u58 z)
  exact h347 d bad u65 x1 u162

private theorem h523 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .C) → (¬ (w 12 = .C)) → (¬ (w 13 = .C)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h471 d bad z x3
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h461 d bad z x3
  have u52 : (¬ (w 12 = .G)) := fun z => h286 d bad z x0 u146
  have u56 : (¬ (w 13 = .G)) := fun z => h314 d bad z x0 u153
  exact h499 d bad x2 u56 u52 x1

private theorem h524 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 17 = .U) → False := by
  intro x0 x1
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad x1 z)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u156 : (Compatible (w 14) (w 19)) := Classical.byContradiction (fun z => h324 d bad x0 u77 z)
  have u162 : (Compatible (w 16) (w 17)) := Classical.byContradiction (fun z => h347 d bad u65 x1 z)
  exact h477 d bad u156 u162

private theorem h525 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (¬ (w 12 = .C)) → (¬ (w 13 = .A)) → (¬ (w 12 = .A)) → (¬ (w 13 = .C)) → (¬ (Compatible (w 13) (w 14))) → (¬ (Compatible (w 12) (w 14))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u50 : (¬ (w 12 = .U)) := fun z => h268 d bad z x0 x6
  have u54 : (¬ (w 13 = .U)) := fun z => h300 d bad z x0 x5
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad x3 u50 x1 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad x2 u54 x4 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h294 d bad u52 z u148
  exact h46 d bad u56 u83

private theorem h526 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (¬ (w 17 = .G)) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3
  have u55 : (¬ (w 13 = .C)) := fun z => h521 d bad z x2 x3
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h515 d bad z x2 x3
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h467 d bad z x2
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h453 d bad z x2
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x3
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h461 d bad z x3
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x3
  have u49 : (¬ (w 12 = .A)) := fun z => h279 d bad z x0 u145
  have u53 : (¬ (w 13 = .A)) := fun z => h307 d bad z x0 u152
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h522 d bad z x0 x1 x2 x3)
  have u51 : (¬ (w 12 = .C)) := fun z => h285 d bad z u76 u146
  have u67 : (¬ (w 16 = .C)) := fun z => h353 d bad z u76 u163
  have u60 : (¬ (w 14 = .G)) := fun z => h50 d bad z u67
  have u58 : (¬ (w 14 = .U)) := fun z => h524 d bad z x0
  have u57 : (¬ (w 14 = .A)) := fun z => h525 d bad z u51 u53 u49 u55 u150 u142
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u52 : (¬ (w 12 = .G)) := fun z => h270 d bad z u59 u142
  have u56 : (¬ (w 13 = .G)) := fun z => h302 d bad z u59 u150
  exact h499 d bad u55 u56 u52 u51

private theorem h527 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (¬ (w 18 = .C)) → (¬ (w 18 = .G)) → (¬ (w 13 = .G)) → (¬ (w 13 = .C)) → (¬ (Compatible (w 16) (w 18))) → (¬ (Compatible (w 13) (w 14))) → (¬ (Compatible (w 13) (w 18))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u54 : (¬ (w 13 = .U)) := fun z => h300 d bad z x0 x6
  have u73 : (¬ (w 18 = .A)) := fun z => h352 d bad u66 z x5
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 x4 x3)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z x1 x2)
  exact h311 d bad u53 u74 x7

private theorem h528 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2
  have u165 : (¬ (Compatible (w 17) (w 18))) := fun z => h483 d bad z
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u55 : (¬ (w 13 = .C)) := fun z => h521 d bad z x1 x2
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h515 d bad z x1 x2
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h467 d bad z x1
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h453 d bad z x1
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h471 d bad z x2
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x2
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x2
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h282 d bad z x0 u145
  have u56 : (¬ (w 13 = .G)) := fun z => h310 d bad z x0 u152
  have u76 : (¬ (w 18 = .G)) := fun z => h361 d bad x0 z u165
  have u59 : (¬ (w 14 = .C)) := fun z => h517 d bad x0 z
  have u75 : (¬ (w 18 = .C)) := fun z => h365 d bad z u80 u166
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h499 d bad u55 u56 u52 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h269 d bad u51 z u142
  have u57 : (¬ (w 14 = .A)) := fun z => h527 d bad z u75 u76 u56 u55 u163 u150 u153
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z u59 u60)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad u58 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h299 d bad z u58 u150
  have u74 : (¬ (w 18 = .U)) := fun z => h351 d bad u65 z u163
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 u75 u76)
  exact h312 d bad u54 u73 u153

private theorem h529 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (¬ (w 17 = .A)) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3
  have u165 : (¬ (Compatible (w 17) (w 18))) := fun z => h483 d bad z
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u71 : (¬ (w 17 = .C)) := fun z => h528 d bad z x2 x3
  have u55 : (¬ (w 13 = .C)) := fun z => h521 d bad z x2 x3
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h515 d bad z x2 x3
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h467 d bad z x2
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h453 d bad z x2
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h471 d bad z x3
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h461 d bad z x3
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x3
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h267 d bad z x0 u142
  have u53 : (¬ (w 13 = .A)) := fun z => h299 d bad z x0 u150
  have u70 : (¬ (w 17 = .U)) := fun z => h524 d bad x0 z
  have u74 : (¬ (w 18 = .U)) := fun z => h351 d bad u65 z u163
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad x1 u70 u71 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad u72 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h281 d bad z u72 u145
  have u75 : (¬ (w 18 = .C)) := fun z => h362 d bad u72 z u165
  have u76 : (¬ (w 18 = .G)) := fun z => h366 d bad z u79 u166
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 u75 u76)
  have u50 : (¬ (w 12 = .U)) := fun z => h284 d bad z u73 u146
  have u54 : (¬ (w 13 = .U)) := fun z => h312 d bad z u73 u153
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h294 d bad u52 z u148
  exact h46 d bad u56 u83

private theorem h530 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (¬ (w 18 = .G)) → (¬ (w 18 = .A)) → (¬ (w 12 = .U)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h471 d bad z x4
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h461 d bad z x4
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h265 d bad z x0 u141
  have u75 : (¬ (w 18 = .C)) := fun z => h314 d bad x0 z u153
  have u52 : (¬ (w 12 = .G)) := fun z => h294 d bad z u83 u148
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad x2 z u75 x1)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z x3 u51 u52)
  exact h283 d bad u49 u74 u146

private theorem h531 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 18 = .G)) → (w 14 = .A) → (¬ (w 17 = .A)) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4
  have u165 : (¬ (Compatible (w 17) (w 18))) := fun z => h483 d bad z
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h515 d bad z x3 x4
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u73 : (¬ (w 18 = .A)) := fun z => h352 d bad u66 z u163
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h467 d bad z x3
  have u54 : (¬ (w 13 = .U)) := fun z => h300 d bad z x1 u150
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h453 d bad z x3
  have u50 : (¬ (w 12 = .U)) := fun z => h268 d bad z x1 u142
  have u71 : (¬ (w 17 = .C)) := fun z => h528 d bad z x3 x4
  have u55 : (¬ (w 13 = .C)) := fun z => h521 d bad z x3 x4
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h471 d bad z x4
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x4
  have u56 : (¬ (w 13 = .G)) := fun z => h530 d bad z x0 u73 u50 x4
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h527 d bad x1 z x0 u56 u55 u163 u150 u153)
  have u70 : (¬ (w 17 = .U)) := fun z => h307 d bad u53 z u152
  have u72 : (¬ (w 17 = .G)) := fun z => h362 d bad z u75 u165
  exact h18 d bad x2 u70 u71 u72

private theorem h532 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 17 = .G)) → (¬ (w 17 = .A)) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3
  have u71 : (¬ (w 17 = .C)) := fun z => h528 d bad z x2 x3
  have u70 : (¬ (w 17 = .U)) := fun z => h526 d bad z x0 x2 x3
  exact h18 d bad x1 u70 u71 x0

private theorem h533 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (¬ (w 12 = .C)) → (¬ (w 13 = .C)) → (¬ (Compatible (w 13) (w 14))) → (¬ (Compatible (w 12) (w 14))) → False := by
  intro x0 x1 x2 x3 x4
  have u52 : (¬ (w 12 = .G)) := fun z => h270 d bad z x0 x4
  have u56 : (¬ (w 13 = .G)) := fun z => h302 d bad z x0 x3
  exact h499 d bad x2 u56 u52 x1

private theorem h534 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 17 = .A)) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u55 : (¬ (w 13 = .C)) := fun z => h521 d bad z x1 x2
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h467 d bad z x1
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h453 d bad z x1
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x2
  have u58 : (¬ (w 14 = .U)) := fun z => h529 d bad z x0 x1 x2
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h532 d bad z x0 x1 x2)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad u72 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h281 d bad z u72 u145
  have u76 : (¬ (w 18 = .G)) := fun z => h366 d bad z u79 u166
  have u57 : (¬ (w 14 = .A)) := fun z => h531 d bad u76 z x0 x1 x2
  have u59 : (¬ (w 14 = .C)) := fun z => h533 d bad z u51 u55 u150 u142
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad u57 u58 u59 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad u60 z)
  have u156 : (Compatible (w 14) (w 19)) := Classical.byContradiction (fun z => h326 d bad u60 u79 z)
  have u162 : (Compatible (w 16) (w 17)) := Classical.byContradiction (fun z => h349 d bad u67 u72 z)
  exact h477 d bad u156 u162

private theorem h535 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (w 17 = .A) → False := by
  intro x0 x1
  have u165 : (¬ (Compatible (w 17) (w 18))) := fun z => h483 d bad z
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad x1 z)
  have u73 : (¬ (w 18 = .A)) := fun z => h363 d bad z u78 u166
  have u74 : (¬ (w 18 = .U)) := fun z => h359 d bad x1 z u165
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h362 d bad x0 z u165
  have u76 : (¬ (w 18 = .G)) := fun z => h366 d bad z u79 u166
  exact h19 d bad u73 u74 u75 u76

private theorem h536 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (w 17 = .A) → False := by
  intro x0 x1
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad x1 z)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u156 : (Compatible (w 14) (w 19)) := Classical.byContradiction (fun z => h323 d bad x0 u78 z)
  have u162 : (Compatible (w 16) (w 17)) := Classical.byContradiction (fun z => h348 d bad u66 x1 z)
  exact h477 d bad u156 u162

private theorem h537 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (¬ (w 17 = .G)) → (¬ (w 13 = .C)) → (¬ (Compatible (w 16) (w 18))) → (¬ (Compatible (w 13) (w 14))) → (¬ (Compatible (w 12) (w 14))) → (¬ (Compatible (w 12) (w 18))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h519 d bad x0 z x1 x3)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h533 d bad x0 z x2 x4 x5)
  exact h285 d bad u51 u76 x6

private theorem h538 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2
  have u165 : (¬ (Compatible (w 17) (w 18))) := fun z => h483 d bad z
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h534 d bad z x1 x2)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u73 : (¬ (w 18 = .A)) := fun z => h363 d bad z u78 u166
  have u74 : (¬ (w 18 = .U)) := fun z => h359 d bad u69 z u165
  have u55 : (¬ (w 13 = .C)) := fun z => h521 d bad z x1 x2
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h515 d bad z x1 x2
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h453 d bad z x1
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h269 d bad z x0 u142
  have u76 : (¬ (w 18 = .G)) := fun z => h353 d bad u67 z u163
  have u75 : (¬ (w 18 = .C)) := fun z => h523 d bad z u51 u55 x2
  exact h19 d bad u73 u74 u75 u76

private theorem h539 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 16) (w 20)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x1
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h461 d bad z x1
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x1
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h453 d bad z x0
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h467 d bad z x0
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h515 d bad z x0 x1
  have u55 : (¬ (w 13 = .C)) := fun z => h521 d bad z x0 x1
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h534 d bad z x0 x1)
  have u50 : (¬ (w 12 = .U)) := fun z => h280 d bad z u69 u145
  have u54 : (¬ (w 13 = .U)) := fun z => h308 d bad z u69 u152
  have u72 : (¬ (w 17 = .G)) := fun z => h535 d bad z u69
  have u57 : (¬ (w 14 = .A)) := fun z => h536 d bad z u69
  have u59 : (¬ (w 14 = .C)) := fun z => h537 d bad z u72 u55 u163 u150 u142 u146
  have u60 : (¬ (w 14 = .G)) := fun z => h538 d bad z x0 x1
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z u59 u60)
  have u49 : (¬ (w 12 = .A)) := fun z => h267 d bad z u58 u142
  have u53 : (¬ (w 13 = .A)) := fun z => h299 d bad z u58 u150
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h265 d bad z u56 u141
  have u52 : (¬ (w 12 = .G)) := fun z => h294 d bad z u83 u148
  exact h13 d bad u49 u50 u51 u52

private theorem h540 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .A) → (¬ (w 12 = .A)) → (¬ (w 12 = .C)) → (¬ (w 13 = .C)) → (¬ (w 13 = .A)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x5
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x5
  have u50 : (¬ (w 12 = .U)) := fun z => h280 d bad z x0 u145
  have u54 : (¬ (w 13 = .U)) := fun z => h308 d bad z x0 u152
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad x1 u50 x2 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad x4 u54 x3 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h294 d bad u52 z u148
  exact h46 d bad u56 u83

private theorem h543 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .C) → (Compatible (w 5) (w 7)) → (¬ (w 4 = .U)) → (¬ (w 3 = .U)) → (¬ (w 4 = .C)) → (¬ (w 3 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u121 : (¬ (Compatible (w 4) (w 8))) := fun z => h446 d bad z x1
  have u116 : (¬ (Compatible (w 3) (w 8))) := fun z => h442 d bad z x1
  have u16 : (¬ (w 3 = .G)) := fun z => h166 d bad z x0 u116
  have u20 : (¬ (w 4 = .G)) := fun z => h186 d bad z x0 u121
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x3 x5 u16)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z x2 x4 u20)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  exact h171 d bad u17 u22 u118

private theorem h544 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 5) (w 7)) → (¬ (w 4 = .U)) → (¬ (w 3 = .U)) → (¬ (w 4 = .C)) → (¬ (w 3 = .C)) → (¬ (w 6 = .U)) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u116 : (¬ (Compatible (w 3) (w 8))) := fun z => h442 d bad z x0
  have u121 : (¬ (Compatible (w 4) (w 8))) := fun z => h446 d bad z x0
  have u35 : (¬ (w 8 = .C)) := fun z => h543 d bad z x0 x1 x2 x3 x4
  have u28 : (¬ (w 6 = .G)) := fun z => h38 d bad z u35
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z x5 x6 u28)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h163 d bad z u34 u116
  have u17 : (¬ (w 4 = .A)) := fun z => h183 d bad z u34 u121
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 x2 x4 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 x1 x3 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  exact h174 d bad u20 u23 u118

private theorem h545 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .U) → (¬ (Compatible (w 3) (w 8))) → (¬ (Compatible (w 4) (w 8))) → (¬ (w 4 = .U)) → (¬ (w 3 = .U)) → (¬ (w 4 = .C)) → (¬ (w 3 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u13 : (¬ (w 3 = .A)) := fun z => h163 d bad z x0 x1
  have u17 : (¬ (w 4 = .A)) := fun z => h183 d bad z x0 x2
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 x4 x6 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 x3 x5 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  exact h174 d bad u20 u23 u118

private theorem h546 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 3) (w 8))) → (¬ (Compatible (w 4) (w 8))) → (¬ (w 4 = .U)) → (¬ (w 3 = .U)) → (¬ (w 4 = .C)) → (¬ (w 3 = .C)) → (¬ (w 6 = .U)) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u34 : (¬ (w 8 = .U)) := fun z => h545 d bad z x0 x1 x2 x3 x4 x5
  have u25 : (¬ (w 6 = .A)) := fun z => h35 d bad z u34
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 x6 x7 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h166 d bad z u35 x0
  have u20 : (¬ (w 4 = .G)) := fun z => h186 d bad z u35 x1
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x3 x5 u16)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z x2 x4 u20)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  exact h171 d bad u17 u22 u118

private theorem h547 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (¬ (Compatible (w 5) (w 6))) → (¬ (Compatible (w 4) (w 8))) → (¬ (w 3 = .U)) → (¬ (w 3 = .C)) → (¬ (w 6 = .U)) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h171 d bad x0 z u118
  have u34 : (¬ (w 8 = .U)) := fun z => h183 d bad x0 z x2
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d bad z u22
  have u25 : (¬ (w 6 = .A)) := fun z => h35 d bad z u34
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 x3 x4 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 x5 x6 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  exact h193 d bad u23 u28 x1

private theorem h548 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 4) (w 8))) → (¬ (w 4 = .U)) → (¬ (w 6 = .C)) → (¬ (w 3 = .U)) → (¬ (w 4 = .C)) → (¬ (w 3 = .C)) → (¬ (w 6 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u116 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h546 d bad z x0 x1 x3 x4 x5 x6 x2)
  have u123 : (¬ (Compatible (w 5) (w 6))) := fun z => h441 d bad u116 z
  have u17 : (¬ (w 4 = .A)) := fun z => h547 d bad z u123 x0 x3 x5 x6 x2
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 x1 x4 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h174 d bad u20 z u118
  have u35 : (¬ (w 8 = .C)) := fun z => h186 d bad u20 z x0
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d bad z u23
  have u28 : (¬ (w 6 = .G)) := fun z => h38 d bad z u35
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x3 x5 u16)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z x6 x2 u28)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  exact h192 d bad u22 u25 u123

private theorem h549 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (¬ (Compatible (w 5) (w 6))) → (¬ (Compatible (w 5) (w 7))) → (¬ (w 7 = .U)) → (¬ (w 6 = .U)) → (¬ (w 7 = .C)) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h192 d bad x0 z x1
  have u29 : (¬ (w 7 = .A)) := fun z => h196 d bad x0 z x2
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 x4 x6 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 x3 x5 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  exact h210 d bad u32 u35 u127

private theorem h550 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 5) (w 9)) → (Compatible (w 8) (w 9)) → (w 2 = .A) → (w 1 = .G) → False := by
  intro x0 x1 x2 x3
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h435 d bad z x1
  have u30 : (¬ (w 7 = .U)) := fun z => h147 d bad x2 z u112
  have u111 : (¬ (Compatible (w 2) (w 6))) := fun z => h434 d bad z x1
  have u26 : (¬ (w 6 = .U)) := fun z => h143 d bad x2 z u111
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h421 d bad z x1
  have u31 : (¬ (w 7 = .C)) := fun z => h110 d bad x3 z u102
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h419 d bad z x1
  have u27 : (¬ (w 6 = .C)) := fun z => h106 d bad x3 z u101
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h413 d bad z x0
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h415 d bad z x0
  have u109 : (¬ (Compatible (w 2) (w 3))) := fun z => h431 d bad z x0
  have u110 : (¬ (Compatible (w 2) (w 4))) := fun z => h432 d bad z x0
  have u15 : (¬ (w 3 = .C)) := fun z => h94 d bad x3 z u98
  have u19 : (¬ (w 4 = .C)) := fun z => h98 d bad x3 z u99
  have u14 : (¬ (w 3 = .U)) := fun z => h135 d bad x2 z u109
  have u18 : (¬ (w 4 = .U)) := fun z => h139 d bad x2 z u110
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h544 d bad z u18 u14 u19 u15 u26 u27
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h548 d bad z u18 u27 u14 u19 u15 u26)
  have u123 : (¬ (Compatible (w 5) (w 6))) := fun z => h445 d bad u121 z
  have u22 : (¬ (w 5 = .U)) := fun z => h549 d bad z u123 u124 u30 u26 u31 u27
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d bad z u22
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h197 d bad u23 z u124
  have u28 : (¬ (w 6 = .G)) := fun z => h193 d bad u23 z u123
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u34 : (¬ (w 8 = .U)) := fun z => h207 d bad u29 z u127
  exact h35 d bad u25 u34

private theorem h551 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .C) → (Compatible (w 4) (w 8)) → (¬ (w 7 = .U)) → (¬ (w 6 = .U)) → (¬ (w 7 = .C)) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h446 d bad x1 z
  have u123 : (¬ (Compatible (w 5) (w 6))) := fun z => h445 d bad x1 z
  have u32 : (¬ (w 7 = .G)) := fun z => h197 d bad x0 z u124
  have u28 : (¬ (w 6 = .G)) := fun z => h193 d bad x0 z u123
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z x2 x4 u32)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z x3 x5 u28)
  have u34 : (¬ (w 8 = .U)) := fun z => h207 d bad u29 z u127
  exact h35 d bad u25 u34

private theorem h552 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 4) (w 8)) → (¬ (w 5 = .A)) → (¬ (w 7 = .U)) → (¬ (w 6 = .U)) → (¬ (w 7 = .C)) → (¬ (w 6 = .C)) → (w 9 = .U) → (Compatible (w 9) (w 21)) → (w 1 = .G) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d bad z x1
  have u123 : (¬ (Compatible (w 5) (w 6))) := fun z => h445 d bad x0 z
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h446 d bad x0 z
  have u22 : (¬ (w 5 = .U)) := fun z => h549 d bad z u123 u124 x2 x3 x4 x5
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d bad z u22
  have u23 : (¬ (w 5 = .C)) := fun z => h551 d bad z x0 x2 x3 x4 x5
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d bad z u23
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x1 u22 u23 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h94 d bad x8 u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h157 d bad u15 z u114
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h390 d bad z u98 x7 x9 x11 x12
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u17 : (¬ (w 4 = .A)) := fun z => h187 d bad z x6 u122
  have u18 : (¬ (w 4 = .U)) := fun z => h63 d bad x10 z u91
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d bad u17 u18 z u20)
  exact h173 d bad u19 u24 u118

private theorem h553 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 9 = .U) → (Compatible (w 9) (w 21)) → (w 1 = .G) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h94 d bad x3 x0 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h157 d bad x0 z u114
  have u19 : (¬ (w 4 = .C)) := fun z => h173 d bad z u24 u118
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h390 d bad z u98 x2 x4 x6 x7
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u18 : (¬ (w 4 = .U)) := fun z => h63 d bad x5 z u91
  have u17 : (¬ (w 4 = .A)) := fun z => h187 d bad z x1 u122
  exact h5 d bad u17 u18 u19 u20

private theorem h554 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (¬ (Compatible (w 4) (w 8))) → (¬ (w 3 = .U)) → (¬ (w 6 = .U)) → (¬ (w 6 = .C)) → (¬ (w 3 = .C)) → (w 2 = .A) → (w 1 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h158 d bad x0 z u114
  have u100 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h102 d bad x7 u23 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h548 d bad x1 z x4 x2 u19 x5 x3)
  have u110 : (¬ (Compatible (w 2) (w 4))) := fun z => h417 d bad u100 z
  exact h139 d bad x6 u18 u110

private theorem h555 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 8) (w 9)) → (w 2 = .A) → (Compatible (w 9) (w 21)) → (w 1 = .G) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad x1 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h553 d bad z u38 x2 x3 x4 x5 x6 x7
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h419 d bad z x0
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h421 d bad z x0
  have u111 : (¬ (Compatible (w 2) (w 6))) := fun z => h434 d bad z x0
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h435 d bad z x0
  have u27 : (¬ (w 6 = .C)) := fun z => h106 d bad x3 z u101
  have u31 : (¬ (w 7 = .C)) := fun z => h110 d bad x3 z u102
  have u26 : (¬ (w 6 = .U)) := fun z => h143 d bad x1 z u111
  have u30 : (¬ (w 7 = .U)) := fun z => h147 d bad x1 z u112
  have u125 : (¬ (Compatible (w 5) (w 9))) := fun z => h550 d bad z x0 x1 x3
  have u21 : (¬ (w 5 = .A)) := fun z => h199 d bad z u38 u125
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d bad z u21
  have u121 : (¬ (Compatible (w 4) (w 8))) := fun z => h552 d bad z u21 u30 u26 u31 u27 u38 x2 x3 x4 x5 x6 x7
  have u16 : (¬ (w 3 = .G)) := fun z => h554 d bad z u121 u14 u26 u27 u15 x1 x3
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h155 d bad u13 z u114
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h67 d bad x5 u22 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h548 d bad u121 u18 u27 u14 z u15 u26)
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h394 d bad u92 z x2 x4 x6 x7
  exact h98 d bad x3 u19 u99

private theorem h556 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 4)) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (w 2 = .A) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u92 : (¬ (Compatible (w 0) (w 5))) := fun z => h394 d bad z x0 x4 x5 x7 x8
  have u109 : (¬ (Compatible (w 2) (w 3))) := fun z => h414 d bad x0 z
  have u22 : (¬ (w 5 = .U)) := fun z => h67 d bad x6 z u92
  have u14 : (¬ (w 3 = .U)) := fun z => h135 d bad x3 z u109
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d bad z u22
  exact h4 d bad u13 u14 x2 x1

private theorem h557 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 9 = .U) → (Compatible (w 9) (w 21)) → (w 1 = .G) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h106 d bad x3 x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h205 d bad x0 z u126
  have u31 : (¬ (w 7 = .C)) := fun z => h209 d bad z u36 u127
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h398 d bad z u101 x2 x4 x6 x7
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u30 : (¬ (w 7 = .U)) := fun z => h71 d bad x5 z u93
  have u29 : (¬ (w 7 = .A)) := fun z => h211 d bad z x1 u128
  exact h8 d bad u29 u30 u31 u32

private theorem h558 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .U)) → (¬ (w 4 = .C)) → (¬ (w 3 = .G)) → (¬ (w 6 = .C)) → (¬ (w 6 = .U)) → (¬ (w 3 = .C)) → (w 2 = .A) → (w 1 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x0 x5 x2)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h155 d bad u13 z u114
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h548 d bad z u18 x3 x0 x1 x5 x4)
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h544 d bad z u18 x0 x1 x5 x4 x3
  have u123 : (¬ (Compatible (w 5) (w 6))) := fun z => h445 d bad u121 z
  have u25 : (¬ (w 6 = .A)) := fun z => h192 d bad u22 z u123
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 x4 x3 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h206 d bad u28 z u126
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h114 d bad x7 u35 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h549 d bad u22 u123 u124 z x4 u31 x3)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  exact h147 d bad x6 u30 u112

private theorem h559 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 2 = .A) → False := by
  intro x0 x1
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad x1 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u109 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h135 d bad x1 x0 z)
  have u125 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h199 d bad u21 u38 z)
  exact h431 d bad u109 u125

private theorem h560 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (w 2 = .A) → (Compatible (w 9) (w 21)) → (w 1 = .G) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z x1
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad x1 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h557 d bad z u38 x2 x3 x4 x5 x6 x7
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h555 d bad z x1 x2 x3 x4 x5 x6 x7
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u26 : (¬ (w 6 = .U)) := fun z => h36 d bad z u33
  have u15 : (¬ (w 3 = .C)) := fun z => h553 d bad z u38 x2 x3 x4 x5 x6 x7
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h554 d bad x0 z u14 u26 u27 u15 x1 x3)
  have u123 : (¬ (Compatible (w 5) (w 6))) := fun z => h445 d bad u121 z
  have u28 : (¬ (w 6 = .G)) := fun z => h193 d bad u23 z u123
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h203 d bad u25 z u126
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h75 d bad x5 u34 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h551 d bad u23 u121 u30 u26 z u27)
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h402 d bad u94 z x2 x4 x6 x7
  exact h110 d bad x3 u31 u102

private theorem h561 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (Compatible (w 9) (w 21)) → (w 1 = .G) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h553 d bad z u38 x1 x2 x3 x4 x5 x6
  have u129 : (¬ (Compatible (w 8) (w 9))) := fun z => h555 d bad z x0 x1 x2 x3 x4 x5 x6
  have u33 : (¬ (w 8 = .A)) := fun z => h215 d bad z u38 u129
  have u26 : (¬ (w 6 = .U)) := fun z => h36 d bad z u33
  have u27 : (¬ (w 6 = .C)) := fun z => h557 d bad z u38 x1 x2 x3 x4 x5 x6
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z x0
  have u16 : (¬ (w 3 = .G)) := fun z => h560 d bad z x0 x1 x2 x3 x4 x5 x6
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h556 d bad z u16 u15 x0 x1 x3 x4 x5 x6
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h558 d bad u14 z u16 u27 u26 u15 x0 x2)
  exact h98 d bad x2 u19 u99

private theorem h562 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 0 = .A) → False := by
  intro x0 x1
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad x1 z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u90 : (Compatible (w 0) (w 2)) := Classical.byContradiction (fun z => h59 d bad x1 x0 z)
  have u130 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h219 d bad u37 u42 z)
  exact h388 d bad u90 u130

private theorem h563 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 16)) → (w 21 = .A) → (Compatible (w 12) (w 15)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x2
  have u11 : (¬ (w 2 = .C)) := fun z => h90 d bad x0 z u97
  have u39 : (¬ (w 9 = .C)) := fun z => h118 d bad x0 z u104
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (¬ (Compatible (w 9) (w 21))) := fun z => h561 d bad u9 z x0 x1 x2 x3 x5
  exact h224 d bad u38 x4 u131

private theorem h564 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (Compatible (w 9) (w 21)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x2 z u97
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x4
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x2 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h105 d bad x2 x0 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h206 d bad x0 z u126
  have u32 : (¬ (w 7 = .G)) := fun z => h210 d bad z u35 u127
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h398 d bad z u101 x1 x3 x5 x6
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u30 : (¬ (w 7 = .U)) := fun z => h71 d bad x4 z u93
  have u29 : (¬ (w 7 = .A)) := fun z => h211 d bad z u38 u128
  exact h8 d bad u29 u30 u31 u32

private theorem h565 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .A) → (w 3 = .A) → False := by
  intro x0 x1
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad x1 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u123 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h192 d bad u22 x0 z)
  have u116 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h163 d bad x1 u34 z)
  exact h441 d bad u116 u123

private theorem h566 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .U) → (w 2 = .A) → False := by
  intro x0 x1
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad x1 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u111 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h143 d bad x1 x0 z)
  have u129 : (Compatible (w 8) (w 9)) := Classical.byContradiction (fun z => h215 d bad u33 u38 z)
  exact h434 d bad u111 u129

private theorem h567 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (¬ (w 6 = .G)) → (w 2 = .A) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z x2
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z x2
  have u16 : (¬ (w 3 = .G)) := fun z => h158 d bad z x0 u114
  have u24 : (¬ (w 5 = .G)) := fun z => h173 d bad x0 z u118
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d bad z u24
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h565 d bad z u13
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 u26 z x1)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h205 d bad u27 z u126
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h113 d bad x3 u36 z)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h185 d bad x0 u36 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h209 d bad z u36 u127
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h446 d bad u121 z
  have u30 : (¬ (w 7 = .U)) := fun z => h147 d bad x2 z u112
  have u29 : (¬ (w 7 = .A)) := fun z => h196 d bad u22 z u124
  exact h8 d bad u29 u30 u31 u32

private theorem h568 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (Compatible (w 9) (w 21)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x3 z u97
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x5
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x3 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u28 : (¬ (w 6 = .G)) := fun z => h564 d bad z x2 x3 x4 x5 x6 x7
  have u19 : (¬ (w 4 = .C)) := fun z => h567 d bad z u28 u9 x3
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h556 d bad z x0 x1 u9 x2 x4 x5 x6 x7
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 x1 x0)
  have u20 : (¬ (w 4 = .G)) := fun z => h97 d bad x3 z u99
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h155 d bad u13 z u114
  have u17 : (¬ (w 4 = .A)) := fun z => h171 d bad z u22 u118
  exact h5 d bad u17 u18 u19 u20

private theorem h569 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (Compatible (w 9) (w 21)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x2 z u97
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x4
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x2 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u28 : (¬ (w 6 = .G)) := fun z => h564 d bad z x1 x2 x3 x4 x5 x6
  have u19 : (¬ (w 4 = .C)) := fun z => h567 d bad z u28 u9 x2
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h93 d bad x2 x0 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h174 d bad z u23 u118
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h390 d bad z u98 x1 x3 x5 x6
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u18 : (¬ (w 4 = .U)) := fun z => h63 d bad x4 z u91
  have u17 : (¬ (w 4 = .A)) := fun z => h187 d bad z u38 u122
  exact h5 d bad u17 u18 u19 u20

private theorem h570 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 3 = .C) → False := by
  intro x0 x1
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad x1 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u116 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h165 d bad x1 u36 z)
  have u123 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h194 d bad u24 x0 z)
  exact h441 d bad u116 u123

private theorem h572 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 3 = .C) → (¬ (w 1 = .A)) → (Compatible (w 11) (w 16)) → (w 21 = .A) → (Compatible (w 12) (w 15)) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad x1 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h173 d bad z u24 u118
  have u27 : (¬ (w 6 = .C)) := fun z => h570 d bad z x1
  have u20 : (¬ (w 4 = .G)) := fun z => h157 d bad x1 z u114
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad x0 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h55 d bad x0 z u89
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x0
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 x6 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h563 d bad z u134 x0 x3 x4 x5
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad x2 u6 z u8)
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad u7 z u97
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad u7 z u104
  have u100 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h101 d bad u7 u24 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u110 : (¬ (Compatible (w 2) (w 4))) := fun z => h417 d bad u100 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u18 : (¬ (w 4 = .U)) := fun z => h139 d bad u9 z u110
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z u9
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 u19 u20)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 x4 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h564 d bad z u131 u7 u134 x0 x3 x5
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h203 d bad u25 z u126
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h75 d bad x0 u34 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h207 d bad z u34 u127
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h183 d bad u17 u34 z)
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h402 d bad u94 z u131 u134 x3 x5
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h446 d bad u121 z
  have u32 : (¬ (w 7 = .G)) := fun z => h109 d bad u7 z u102
  have u31 : (¬ (w 7 = .C)) := fun z => h198 d bad u24 z u124
  exact h8 d bad u29 u30 u31 u32

private theorem h573 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 11 = .U) → False := by
  intro x0 x1
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad x1 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x0 z)
  have u96 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h84 d bad x0 u85 z)
  have u132 : (Compatible (w 10) (w 11)) := Classical.byContradiction (fun z => h227 d bad u41 x1 z)
  exact h409 d bad u96 u132

private theorem h575 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .A) → (w 15 = .C) → (¬ (w 17 = .C)) → (w 14 = .U) → False := by
  intro x0 x1 x2 x3
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u70 : (¬ (w 17 = .U)) := fun z => h524 d bad x3 z
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h320 d bad x3 x0 z)
  have u78 : (¬ (w 19 = .U)) := fun z => h363 d bad x0 z u166
  have u158 : (¬ (Compatible (w 15) (w 17))) := fun z => h473 d bad u155 z
  have u69 : (¬ (w 17 = .A)) := fun z => h51 d bad z u78
  have u72 : (¬ (w 17 = .G)) := fun z => h333 d bad x1 z u158
  exact h18 d bad u69 u70 x2 u72

private theorem h576 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → False := by
  intro x0 x1 x2
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u14 : (¬ (w 3 = .U)) := fun z => h156 d bad z x0 u114
  have u22 : (¬ (w 5 = .U)) := fun z => h171 d bad x0 z u118
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 x2 x1)
  exact h31 d bad u13 u22

private theorem h577 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .G) → (¬ (w 3 = .G)) → (w 2 = .C) → (w 1 = .A) → (Compatible (w 9) (w 21)) → (¬ (w 3 = .C)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h65 d bad x7 x0 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h141 d bad x2 x0 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h389 d bad u91 z x4 x6 x8 x9
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u14 : (¬ (w 3 = .U)) := fun z => h91 d bad x3 z u98
  have u22 : (¬ (w 5 = .U)) := fun z => h99 d bad x3 z u100
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 x5 x1)
  exact h31 d bad u13 u22

private theorem h578 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .U) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → False := by
  intro x0 x1 x2
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u13 : (¬ (w 3 = .A)) := fun z => h155 d bad z x0 u114
  have u21 : (¬ (w 5 = .A)) := fun z => h172 d bad x0 z u118
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z x2 x1)
  exact h32 d bad u14 u21

private theorem h579 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (w 2 = .C) → False := by
  intro x0 x1
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad x1 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u111 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h145 d bad x1 x0 z)
  have u129 : (Compatible (w 8) (w 9)) := Classical.byContradiction (fun z => h217 d bad u35 u40 z)
  exact h434 d bad u111 u129

private theorem h580 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .U) → (w 9 = .G) → (w 1 = .A) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h103 d bad x2 x0 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h204 d bad x0 z u126
  have u30 : (¬ (w 7 = .U)) := fun z => h208 d bad z u33 u127
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h397 d bad z u101 x3 x4 x6 x7
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u32 : (¬ (w 7 = .G)) := fun z => h73 d bad x5 z u93
  have u31 : (¬ (w 7 = .C)) := fun z => h213 d bad z x1 u128
  exact h8 d bad u29 u30 u31 u32

private theorem h581 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (w 2 = .C) → (w 1 = .A) → (Compatible (w 9) (w 21)) → (¬ (w 3 = .C)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad x1 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h580 d bad z u40 x2 x3 x5 x6 x7 x8
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z x1
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z x0 x4
  have u20 : (¬ (w 4 = .G)) := fun z => h577 d bad z x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z x0 x4
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d bad u17 u18 z u20)
  have u122 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h189 d bad u19 u40 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h412 d bad z u122
  have u14 : (¬ (w 3 = .U)) := fun z => h91 d bad x2 z u98
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 x4 x0)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h565 d bad z u13
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad u25 u26 z u28)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h205 d bad u27 z u126
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h77 d bad x6 u36 z)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h185 d bad u19 u36 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h209 d bad z u36 u127
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h401 d bad u94 z x3 x5 x7 x8
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h446 d bad u121 z
  have u30 : (¬ (w 7 = .U)) := fun z => h107 d bad x2 z u102
  have u29 : (¬ (w 7 = .A)) := fun z => h196 d bad u22 z u124
  exact h8 d bad u29 u30 u31 u32

private theorem h582 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 1 = .A) → (Compatible (w 9) (w 21)) → (¬ (w 3 = .C)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h581 d bad z x0 x1 x2 x3 x4 x5 x6 x7)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u109 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h137 d bad x0 u16 z)
  have u125 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h201 d bad u23 u40 z)
  exact h431 d bad u109 u125

private theorem h583 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (w 0 = .C) → False := by
  intro x0 x1
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x1 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u90 : (Compatible (w 0) (w 2)) := Classical.byContradiction (fun z => h61 d bad x1 x0 z)
  have u130 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h221 d bad u39 u44 z)
  exact h388 d bad u90 u130

private theorem h584 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 0 = .C) → False := by
  intro x0 x1
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x1 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h121 d bad z u44 u105
  have u8 : (¬ (w 1 = .G)) := fun z => h57 d bad x1 z u89
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h87 d bad z x0 u97
  have u6 : (¬ (w 1 = .U)) := fun z => h116 d bad z u37 u104
  exact h2 d bad u5 u6 u7 u8

private theorem h585 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 0 = .C) → False := by
  intro x0 x1
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x1 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h121 d bad z u44 u105
  have u8 : (¬ (w 1 = .G)) := fun z => h57 d bad x1 z u89
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h88 d bad z x0 u97
  have u5 : (¬ (w 1 = .A)) := fun z => h115 d bad z u38 u104
  exact h2 d bad u5 u6 u7 u8

private theorem h586 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (w 2 = .C) → False := by
  intro x0 x1
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad x1 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u109 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h137 d bad x1 x0 z)
  have u125 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h201 d bad u23 u40 z)
  exact h431 d bad u109 u125

private theorem h587 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 5 = .A) → (w 4 = .C) → (w 1 = .U) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h205 d bad x0 z u126
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h77 d bad x6 u36 z)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h185 d bad x2 u36 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h209 d bad z u36 u127
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h401 d bad u94 z x4 x5 x7 x8
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h446 d bad u121 z
  have u29 : (¬ (w 7 = .A)) := fun z => h108 d bad x3 z u102
  have u30 : (¬ (w 7 = .U)) := fun z => h195 d bad x1 z u124
  exact h8 d bad u29 u30 u31 u32

private theorem h588 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .A) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → False := by
  intro x0 x1 x2
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h204 d bad z x0 u126
  have u34 : (¬ (w 8 = .U)) := fun z => h207 d bad x0 z u127
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x1 x2)
  exact h35 d bad u25 u34

private theorem h590 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .U) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → False := by
  intro x0 x1 x2
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h203 d bad z x0 u126
  have u33 : (¬ (w 8 = .A)) := fun z => h208 d bad x0 z u127
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x1 x2)
  exact h36 d bad u26 u33

private theorem h592 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 6 = .U) → False := by
  intro x0 x1
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad x1 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u116 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h164 d bad x0 u33 z)
  have u123 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h191 d bad u21 x1 z)
  exact h441 d bad u116 u123

private theorem h593 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 3)) → (Compatible (w 9) (w 21)) → (¬ (w 3 = .C)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x4
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x4
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x4
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 x2
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 x2
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h389 d bad z x0 x1 x3 x5 x6
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad x0 z
  have u20 : (¬ (w 4 = .G)) := fun z => h65 d bad x4 z u91
  have u19 : (¬ (w 4 = .C)) := fun z => h189 d bad z u40 u122
  exact h5 d bad u17 u18 u19 u20

private theorem h594 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (¬ (w 6 = .U)) → (w 1 = .U) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x5
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x5
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x5
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z x0 u28
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x0 u28
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z x1 x0 u28)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h104 d bad x2 u25 z)
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h397 d bad z u101 x3 x4 x6 x7
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u32 : (¬ (w 7 = .G)) := fun z => h73 d bad x5 z u93
  have u31 : (¬ (w 7 = .C)) := fun z => h213 d bad z u40 u128
  exact h8 d bad u29 u30 u31 u32

private theorem h595 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 9) (w 21)) → (¬ (w 3 = .C)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x3
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 x1
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 x1
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h121 d bad z u44 u105
  have u8 : (¬ (w 1 = .G)) := fun z => h57 d bad x3 z u89
  have u5 : (¬ (w 1 = .A)) := fun z => h582 d bad u11 z x0 x1 x2 x3 x4 x5
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h593 d bad z x0 x1 x2 x3 x4 x5
  have u13 : (¬ (w 3 = .A)) := fun z => h92 d bad u6 z u98
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z x1 u16)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad u14 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h592 d bad u14 z
  have u100 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h100 d bad u6 u21 z)
  have u110 : (¬ (Compatible (w 2) (w 4))) := fun z => h417 d bad u100 z
  have u20 : (¬ (w 4 = .G)) := fun z => h141 d bad u11 z u110
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d bad u17 u18 z u20)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h594 d bad z u26 u6 x0 x2 x3 x4 x5)
  exact h587 d bad u27 u21 u19 u6 x0 x2 x3 x4 x5

private theorem h596 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h595 d bad x1 z x2 x3 x4 x5)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad u15 z)
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h69 d bad x3 u24 z)
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h393 d bad u92 z x1 x2 x4 x5
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x3
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u27 : (¬ (w 6 = .C)) := fun z => h570 d bad z u15
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z u27 u28
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z u27 u28
  have u19 : (¬ (w 4 = .C)) := fun z => h173 d bad z u24 u118
  have u20 : (¬ (w 4 = .G)) := fun z => h157 d bad u15 z u114
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h594 d bad u27 z x0 x1 x2 x3 x4 x5)
  have u17 : (¬ (w 4 = .A)) := fun z => h96 d bad x0 z u99
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h112 d bad x0 u33 z)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h184 d bad u18 u33 z)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h446 d bad u121 z
  have u32 : (¬ (w 7 = .G)) := fun z => h149 d bad u11 z u112
  have u31 : (¬ (w 7 = .C)) := fun z => h198 d bad u24 z u124
  exact h8 d bad u29 u30 u31 u32

private theorem h597 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (Compatible (w 11) (w 15)) → (w 21 = .C) → (w 20 = .C) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x0 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h57 d bad x0 z u89
  have u7 : (¬ (w 1 = .C)) := fun z => h121 d bad z u44 u105
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 x3 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x0
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x0
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x0
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 x2 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h595 d bad u131 z u134 x0 x1 x4)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h157 d bad u15 z u114
  have u27 : (¬ (w 6 = .C)) := fun z => h570 d bad z u15
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h69 d bad x0 u24 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h173 d bad z u24 u118
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z u27 u28
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z u27 u28
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h393 d bad u92 z u131 u134 x1 x4
  have u6 : (¬ (w 1 = .U)) := fun z => h596 d bad z u131 u134 x0 x1 x4
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u26 : (¬ (w 6 = .U)) := fun z => h580 d bad z u40 u5 u131 u134 x0 x1 x4
  have u18 : (¬ (w 4 = .U)) := fun z => h95 d bad u5 z u99
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 u19 u20)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h111 d bad u5 u34 z)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h183 d bad u17 u34 z)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h446 d bad u121 z
  have u32 : (¬ (w 7 = .G)) := fun z => h149 d bad u11 z u112
  have u31 : (¬ (w 7 = .C)) := fun z => h198 d bad u24 z u124
  exact h8 d bad u29 u30 u31 u32

private theorem h598 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (¬ (w 13 = .C)) → (¬ (w 14 = .C)) → (¬ (w 14 = .G)) → (¬ (w 13 = .A)) → (w 14 = .U) → (¬ (Compatible (w 11) (w 13))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u135 : (¬ (Compatible (w 11) (w 12))) := fun z => h449 d bad z
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  have u149 : (¬ (Compatible (w 12) (w 21))) := fun z => h465 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h240 d bad z x0 u135
  have u54 : (¬ (w 13 = .U)) := fun z => h263 d bad x0 z u141
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h267 d bad x0 x5 z)
  have u86 : (¬ (w 21 = .U)) := fun z => h295 d bad x0 z u149
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad x4 u54 x1 z)
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u45 : (¬ (w 11 = .A)) := fun z => h39 d bad z u86
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h245 d bad z u56 x6
  have u64 : (¬ (w 15 = .G)) := fun z => h346 d bad z u83 u161
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h511 d bad z x2 x3 u64)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u137 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h250 d bad u48 u63 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h380 d bad z u48
  have u2 : (¬ (w 0 = .U)) := fun z => h382 d bad z u48
  have u3 : (¬ (w 0 = .C)) := fun z => h597 d bad z u137 u87 u83 u142
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad u4 z)
  have u96 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h86 d bad u4 u87 z)
  have u132 : (Compatible (w 10) (w 11)) := Classical.byContradiction (fun z => h229 d bad u43 u48 z)
  exact h409 d bad u96 u132

private theorem h600 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 11 = .C)) → (¬ (w 12 = .C)) → (¬ (w 12 = .G)) → (¬ (w 11 = .G)) → False := by
  intro x0 x1 x2 x3
  have u135 : (¬ (Compatible (w 11) (w 12))) := fun z => h449 d bad z
  have u149 : (¬ (Compatible (w 12) (w 21))) := fun z => h465 d bad z
  have u50 : (¬ (w 12 = .U)) := fun z => h505 d bad z x0 x3
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 x1 x2)
  have u46 : (¬ (w 11 = .U)) := fun z => h240 d bad z u49 u135
  have u86 : (¬ (w 21 = .U)) := fun z => h295 d bad u49 z u149
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 x0 x3)
  exact h39 d bad u45 u86

private theorem h601 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .C)) → (¬ (w 6 = .U)) → (¬ (w 6 = .C)) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (w 9 = .C) → (Compatible (w 9) (w 21)) → (w 1 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z x3 x4
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z x3 x4
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 x0 z)
  have u122 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h190 d bad u20 x5 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h412 d bad z u122
  have u14 : (¬ (w 3 = .U)) := fun z => h91 d bad x7 z u98
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 x4 x3)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h548 d bad z u18 x2 u14 x0 x4 x1)
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h544 d bad z u18 u14 x0 x4 x1 x2
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h565 d bad z u13
  have u123 : (¬ (Compatible (w 5) (w 6))) := fun z => h445 d bad u121 z
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 x1 x2 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h206 d bad u28 z u126
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h78 d bad x11 u35 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h549 d bad u22 u123 u124 z x1 u31 x2)
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h401 d bad u94 z x6 x10 x8 x9
  exact h107 d bad x7 u30 u102

private theorem h602 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (w 2 = .G) → (Compatible (w 9) (w 21)) → (w 1 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h66 d bad x9 x0 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h142 d bad x3 x0 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h389 d bad u91 z x4 x8 x6 x7
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u14 : (¬ (w 3 = .U)) := fun z => h91 d bad x5 z u98
  have u22 : (¬ (w 5 = .U)) := fun z => h99 d bad x5 z u100
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 x2 x1)
  exact h31 d bad u13 u22

private theorem h603 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .U) → (w 9 = .C) → (Compatible (w 9) (w 21)) → (w 1 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h204 d bad x0 z u126
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h103 d bad x3 x0 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h208 d bad z u33 u127
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h397 d bad z u101 x2 x6 x4 x5
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u31 : (¬ (w 7 = .C)) := fun z => h74 d bad x7 z u93
  have u32 : (¬ (w 7 = .G)) := fun z => h214 d bad z x1 u128
  exact h8 d bad u29 u30 u31 u32

private theorem h604 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 2 = .G) → False := by
  intro x0 x1
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad x1 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u111 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h146 d bad x1 x0 z)
  have u129 : (Compatible (w 8) (w 9)) := Classical.byContradiction (fun z => h218 d bad u36 u39 z)
  exact h434 d bad u111 u129

private theorem h605 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (w 2 = .G) → (Compatible (w 9) (w 21)) → (w 1 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z x2
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad x2 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h603 d bad z u39 x3 x4 x5 x6 x7 x8
  have u19 : (¬ (w 4 = .C)) := fun z => h602 d bad z x0 x1 x2 x3 x4 x5 x6 x7 x8
  exact h601 d bad u19 u26 u27 x0 x1 u39 x3 x4 x5 x6 x7 x8

private theorem h606 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .C)) → (w 2 = .G) → (Compatible (w 9) (w 21)) → (w 1 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z x1
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad x1 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h603 d bad z u39 x2 x3 x4 x5 x6 x7
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h605 d bad z x0 x1 x2 x3 x4 x5 x6 x7)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h158 d bad u16 z u114
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h70 d bad x7 u23 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h174 d bad z u23 u118
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h393 d bad u92 z x2 x6 x4 x5
  have u18 : (¬ (w 4 = .U)) := fun z => h95 d bad x3 z u99
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 u19 u20)
  have u14 : (¬ (w 3 = .U)) := fun z => h156 d bad z u17 u114
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h548 d bad z u18 u27 u14 u19 x0 u26)
  have u123 : (¬ (Compatible (w 5) (w 6))) := fun z => h445 d bad u121 z
  have u28 : (¬ (w 6 = .G)) := fun z => h193 d bad u23 z u123
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z u27 u28
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h551 d bad u23 u121 u30 u26 z u27)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u112 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h150 d bad x1 u31 z)
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h111 d bad x3 u34 z)
  exact h423 d bad u103 u112

private theorem h607 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .G) → (Compatible (w 9) (w 21)) → (w 1 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h606 d bad z x0 x1 x2 x3 x4 x5 x6)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad u15 z)
  have u109 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h138 d bad x0 u15 z)
  have u125 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h202 d bad u24 u39 z)
  exact h431 d bad u109 u125

private theorem h608 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .C) → (w 0 = .G) → False := by
  intro x0 x1
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x1 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u90 : (Compatible (w 0) (w 2)) := Classical.byContradiction (fun z => h62 d bad x1 x0 z)
  have u130 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h222 d bad u40 u43 z)
  exact h388 d bad u90 u130

private theorem h609 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (w 21 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x4
  have u10 : (¬ (w 2 = .U)) := fun z => h87 d bad x0 z u97
  have u38 : (¬ (w 9 = .U)) := fun z => h115 d bad x0 z u104
  have u9 : (¬ (w 2 = .A)) := fun z => h27 d bad z u38
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u131 : (¬ (Compatible (w 9) (w 21))) := fun z => h607 d bad u12 z x0 x1 x2 x3 x4
  exact h225 d bad u39 x5 u131

private theorem h610 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 2 = .G) → False := by
  intro x0 x1
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad x1 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u109 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h138 d bad x1 x0 z)
  have u125 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h202 d bad u24 u39 z)
  exact h431 d bad u109 u125

private theorem h611 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .C) → (¬ (w 6 = .U)) → (Compatible (w 9) (w 21)) → (w 1 = .U) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x7
  have u9 : (¬ (w 2 = .A)) := fun z => h88 d bad x3 z u97
  have u37 : (¬ (w 9 = .A)) := fun z => h116 d bad x3 z u104
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u93 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h74 d bad x7 x0 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h206 d bad z x0 u126
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h397 d bad u93 z x2 x6 x4 x5
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z x1 u27 u28)
  exact h104 d bad x3 u25 u101

private theorem h612 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .A) → (¬ (w 7 = .C)) → (w 9 = .C) → (w 1 = .U) → False := by
  intro x0 x1 x2 x3
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h104 d bad x3 x0 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h203 d bad x0 z u126
  have u29 : (¬ (w 7 = .A)) := fun z => h207 d bad z u34 u127
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 x1 z)
  exact h214 d bad u32 x2 u128

private theorem h614 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (w 3 = .G) → False := by
  intro x0 x1
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad x1 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u123 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h193 d bad u23 x0 z)
  have u116 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h166 d bad x1 u35 z)
  exact h441 d bad u116 u123

private theorem h615 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .U)) → (¬ (w 6 = .G)) → (Compatible (w 9) (w 21)) → (w 1 = .U) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x7
  have u9 : (¬ (w 2 = .A)) := fun z => h88 d bad x3 z u97
  have u37 : (¬ (w 9 = .A)) := fun z => h116 d bad x3 z u104
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h611 d bad z x0 x2 x3 x4 x5 x6 x7
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z x0 u27 x1)
  exact h612 d bad u25 u31 u39 x3

private theorem h617 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (Compatible (w 7) (w 9)) → (w 7 = .G) → (w 6 = .U) → (Compatible (w 2) (w 11)) → (Compatible (w 1) (w 12)) → (w 10 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad x3 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h158 d bad x0 z u114
  have u117 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h170 d bad x0 x6 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h174 d bad z u23 u118
  have u124 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h197 d bad u23 x2 z)
  have u119 : (¬ (Compatible (w 4) (w 6))) := fun z => h426 d bad x5 x4 u117 z x1
  have u121 : (¬ (Compatible (w 4) (w 8))) := fun z => h446 d bad z u124
  have u17 : (¬ (w 4 = .A)) := fun z => h175 d bad z x3 u119
  have u18 : (¬ (w 4 = .U)) := fun z => h184 d bad z u33 u121
  exact h5 d bad u17 u18 u19 u20

private theorem h618 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .U) → (Compatible (w 9) (w 21)) → (Compatible (w 2) (w 11)) → (Compatible (w 1) (w 12)) → (w 1 = .U) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x8
  have u9 : (¬ (w 2 = .A)) := fun z => h88 d bad x4 z u97
  have u37 : (¬ (w 9 = .A)) := fun z => h116 d bad x4 z u104
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x8 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h204 d bad x0 z u126
  have u14 : (¬ (w 3 = .U)) := fun z => h592 d bad z x0
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h112 d bad x4 u33 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h208 d bad z u33 u127
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u31 : (¬ (w 7 = .C)) := fun z => h150 d bad u12 z u112
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 u31 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 u39 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h617 d bad z u128 u32 x0 x2 x3 u43
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h92 d bad x4 u13 z)
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h389 d bad z u98 x1 x7 x5 x6
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u19 : (¬ (w 4 = .C)) := fun z => h66 d bad x8 z u91
  have u20 : (¬ (w 4 = .G)) := fun z => h190 d bad z u39 u122
  exact h5 d bad u17 u18 u19 u20

private theorem h619 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .G) → (w 7 = .U) → (¬ (w 3 = .G)) → (w 8 = .C) → (¬ (w 3 = .C)) → (w 9 = .C) → (w 1 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u122 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h190 d bad x0 x5 z)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h186 d bad x0 x3 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h412 d bad z u122
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h446 d bad u121 z
  have u13 : (¬ (w 3 = .A)) := fun z => h92 d bad x6 z u98
  have u21 : (¬ (w 5 = .A)) := fun z => h195 d bad z x1 u124
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z x4 x2)
  exact h32 d bad u14 u21

private theorem h620 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 0 = .G) → (w 11 = .C) → (w 20 = .G) → (w 14 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x1
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x1 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h237 d bad u43 x3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h122 d bad z u43 u105
  have u7 : (¬ (w 1 = .C)) := fun z => h58 d bad x1 z u89
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x2 z)
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h267 d bad x0 x4 z)
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u63 : (¬ (w 15 = .C)) := fun z => h345 d bad z x3 u161
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h510 d bad x4 u63 z)
  have u137 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h249 d bad x2 u64 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h609 d bad z u137 u142 u134 x1 u88
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u9 : (¬ (w 2 = .A)) := fun z => h88 d bad u6 z u97
  have u37 : (¬ (w 9 = .A)) := fun z => h116 d bad u6 z u104
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h128 d bad u6 x0 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h154 d bad u12 x2 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h225 d bad u39 u88 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u26 : (¬ (w 6 = .U)) := fun z => h618 d bad z u131 u113 u107 u6 u137 u142 u134 x1
  have u31 : (¬ (w 7 = .C)) := fun z => h611 d bad z u26 u131 u6 u137 u142 u134 x1
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h615 d bad u26 z u131 u6 u137 u142 u134 x1)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h614 d bad u28 z
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h78 d bad x1 u35 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h210 d bad z u35 u127
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h401 d bad u94 z u131 u134 u137 u142
  have u29 : (¬ (w 7 = .A)) := fun z => h108 d bad u6 z u102
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u20 : (¬ (w 4 = .G)) := fun z => h619 d bad z u30 u16 u35 u15 u39 u6
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d bad u17 u18 z u20)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h66 d bad x1 u19 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h142 d bad u12 u19 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h389 d bad u91 z u131 u134 u137 u142
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u13 : (¬ (w 3 = .A)) := fun z => h92 d bad u6 z u98
  have u21 : (¬ (w 5 = .A)) := fun z => h100 d bad u6 z u100
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  exact h32 d bad u14 u21

private theorem h623 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (w 14 = .U) → False := by
  intro x0 x1
  have u154 : (¬ (Compatible (w 14) (w 15))) := fun z => h472 d bad z
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad x0 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h317 d bad x0 z u154
  have u63 : (¬ (w 15 = .C)) := fun z => h329 d bad z u68 u157
  exact h510 d bad x1 u63 u64

private theorem h626 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (¬ (w 13 = .G)) → (¬ (w 13 = .C)) → False := by
  intro x0 x1 x2
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h263 d bad x0 z u141
  have u82 : (¬ (w 20 = .U)) := fun z => h291 d bad x0 z u148
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 x2 x1)
  exact h43 d bad u53 u82

private theorem h627 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 13 = .A) → (w 16 = .C) → (w 14 = .C) → False := by
  intro x0 x1 x2 x3
  have u154 : (¬ (Compatible (w 14) (w 15))) := fun z => h472 d bad z
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad x1 z)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad x3 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h329 d bad z u68 u157
  have u64 : (¬ (w 15 = .G)) := fun z => h317 d bad x3 z u154
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h270 d bad x0 x3 z)
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h278 d bad x0 x2 z)
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  have u61 : (¬ (w 15 = .A)) := fun z => h343 d bad z u82 u161
  have u62 : (¬ (w 15 = .U)) := fun z => h303 d bad x1 z u151
  exact h16 d bad u61 u62 u63 u64

private theorem h631 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .U) → (Compatible (w 9) (w 21)) → (w 1 = .G) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x4
  have u11 : (¬ (w 2 = .C)) := fun z => h90 d bad x2 z u97
  have u39 : (¬ (w 9 = .C)) := fun z => h118 d bad x2 z u104
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u93 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h71 d bad x4 x0 z)
  have u112 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h147 d bad u9 x0 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h397 d bad u93 z x1 x3 x5 x6
  have u103 : (¬ (Compatible (w 1) (w 8))) := fun z => h423 d bad z u112
  have u27 : (¬ (w 6 = .C)) := fun z => h106 d bad x2 z u101
  have u35 : (¬ (w 8 = .C)) := fun z => h114 d bad x2 z u103
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h590 d bad x0 u27 z)
  exact h38 d bad u28 u35

private theorem h632 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (¬ (w 3 = .G)) → (Compatible (w 9) (w 21)) → (w 1 = .G) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x5
  have u11 : (¬ (w 2 = .C)) := fun z => h90 d bad x3 z u97
  have u39 : (¬ (w 9 = .C)) := fun z => h118 d bad x3 z u104
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h98 d bad x3 x0 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h173 d bad x0 z u118
  have u92 : (¬ (Compatible (w 0) (w 5))) := fun z => h393 d bad z u99 x2 x4 x6 x7
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d bad z u24
  have u22 : (¬ (w 5 = .U)) := fun z => h67 d bad x5 z u92
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 x1)
  exact h31 d bad u13 u22

private theorem h633 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (¬ (w 4 = .C)) → (Compatible (w 9) (w 21)) → (w 1 = .G) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x5
  have u11 : (¬ (w 2 = .C)) := fun z => h90 d bad x3 z u97
  have u39 : (¬ (w 9 = .C)) := fun z => h118 d bad x3 z u104
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h157 d bad x0 z u114
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h94 d bad x3 x0 z)
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h389 d bad z u98 x2 x4 x6 x7
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u18 : (¬ (w 4 = .U)) := fun z => h63 d bad x5 z u91
  have u17 : (¬ (w 4 = .A)) := fun z => h187 d bad z u38 u122
  exact h5 d bad u17 u18 x1 u20

private theorem h634 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (¬ (w 7 = .U)) → (w 9 = .U) → (w 1 = .G) → False := by
  intro x0 x1 x2 x3
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h106 d bad x3 x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h205 d bad x0 z u126
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u29 : (¬ (w 7 = .A)) := fun z => h211 d bad z x2 u128
  have u31 : (¬ (w 7 = .C)) := fun z => h209 d bad z u36 u127
  exact h8 d bad u29 x1 u31 u32

private theorem h635 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (Compatible (w 9) (w 21)) → (w 1 = .G) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x4
  have u11 : (¬ (w 2 = .C)) := fun z => h90 d bad x2 z u97
  have u39 : (¬ (w 9 = .C)) := fun z => h118 d bad x2 z u104
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h631 d bad z x1 x2 x3 x4 x5 x6
  have u27 : (¬ (w 6 = .C)) := fun z => h634 d bad z u30 u38 x2
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z u9
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u19 : (¬ (w 4 = .C)) := fun z => h632 d bad z x0 x1 x2 x3 x4 x5 x6
  have u15 : (¬ (w 3 = .C)) := fun z => h633 d bad z u19 x1 x2 x3 x4 x5 x6
  exact h558 d bad u14 u19 x0 u27 u26 u15 u9 x2

private theorem h636 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 15)) → (w 21 = .A) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x2
  have u11 : (¬ (w 2 = .C)) := fun z => h90 d bad x0 z u97
  have u39 : (¬ (w 9 = .C)) := fun z => h118 d bad x0 z u104
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z u9
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 x4 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h631 d bad z u131 x0 x1 x2 x3 x5
  have u27 : (¬ (w 6 = .C)) := fun z => h634 d bad z u30 u38 x0
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h635 d bad z u131 x0 x1 x2 x3 x5)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h158 d bad u16 z u114
  have u28 : (¬ (w 6 = .G)) := fun z => h614 d bad z u16
  have u15 : (¬ (w 3 = .C)) := fun z => h633 d bad z u19 u131 x0 x1 x2 x3 x5
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h554 d bad u16 z u14 u26 u27 u15 u9 x0)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h551 d bad u23 u121 u30 u26 z u27)
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h75 d bad x2 u34 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h110 d bad x0 u31 z)
  exact h401 d bad u94 u102 u131 x1 x3 x5

private theorem h637 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (Compatible (w 9) (w 21)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x4
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x2 z u97
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x2 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h93 d bad x2 x0 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h158 d bad x0 z u114
  have u20 : (¬ (w 4 = .G)) := fun z => h174 d bad z u23 u118
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h389 d bad z u98 x1 x3 x5 x6
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u18 : (¬ (w 4 = .U)) := fun z => h63 d bad x4 z u91
  have u17 : (¬ (w 4 = .A)) := fun z => h187 d bad z u38 u122
  exact h5 d bad u17 u18 u19 u20

private theorem h638 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .C) → (¬ (w 6 = .C)) → (w 5 = .G) → (w 4 = .A) → (¬ (w 6 = .U)) → False := by
  intro x0 x1 x2 x3 x4
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h206 d bad z x0 u126
  have u124 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h198 d bad x2 x0 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z x4 x1 u28)
  have u121 : (¬ (Compatible (w 4) (w 8))) := fun z => h446 d bad z u124
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  exact h183 d bad x3 u34 u121

private theorem h641 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .U) → (¬ (w 3 = .G)) → (w 2 = .A) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h139 d bad x2 x0 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h578 d bad x0 x1 z)
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad u15 z)
  exact h101 d bad x3 u24 u100

private theorem h642 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (¬ (w 7 = .C)) → (Compatible (w 9) (w 21)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x5
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x3 z u97
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x3 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h105 d bad x3 x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h210 d bad z u35 u127
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h397 d bad z u101 x2 x4 x6 x7
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u30 : (¬ (w 7 = .U)) := fun z => h71 d bad x5 z u93
  have u29 : (¬ (w 7 = .A)) := fun z => h211 d bad z u38 u128
  exact h8 d bad u29 u30 x1 u32

private theorem h643 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (Compatible (w 9) (w 21)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h637 d bad z x1 x2 x3 x4 x5 x6
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x4
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x2 z u97
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x2 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z u9
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h576 d bad x0 u16 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad u15 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h570 d bad z u15
  have u31 : (¬ (w 7 = .C)) := fun z => h638 d bad z u27 u24 x0 u26
  have u28 : (¬ (w 6 = .G)) := fun z => h642 d bad z u31 x1 x2 x3 x4 x5 x6
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z u27 u28
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z u27 u28
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 u31 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h109 d bad x2 u32 z)
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h75 d bad x4 u34 z)
  exact h401 d bad u94 u102 x1 x3 x5 x6

private theorem h644 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .G) → (Compatible (w 9) (w 21)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h637 d bad z x1 x2 x3 x4 x5 x6
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x4
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x2 z u97
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x2 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h97 d bad x2 x0 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h157 d bad z x0 u114
  have u92 : (¬ (Compatible (w 0) (w 5))) := fun z => h393 d bad z u99 x1 x3 x5 x6
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u22 : (¬ (w 5 = .U)) := fun z => h67 d bad x4 z u92
  exact h31 d bad u13 u22

private theorem h646 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (¬ (w 7 = .C)) → (w 9 = .A) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .U) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h105 d bad x8 x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h210 d bad z u35 u127
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h397 d bad z u101 x3 x4 x6 x7
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u29 : (¬ (w 7 = .A)) := fun z => h72 d bad x5 z u93
  have u30 : (¬ (w 7 = .U)) := fun z => h212 d bad z x2 u128
  exact h8 d bad u29 u30 x1 u32

private theorem h647 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .A) → (¬ (w 6 = .G)) → (w 2 = .U) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3
  have u112 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h148 d bad x2 x0 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h588 d bad x0 z x1)
  have u103 : (¬ (Compatible (w 1) (w 8))) := fun z => h423 d bad z u112
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  exact h113 d bad x3 u36 u103

private theorem h648 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .G) → (¬ (w 6 = .G)) → (w 2 = .U) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .U) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h109 d bad x8 x0 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h205 d bad z x0 u126
  have u94 : (¬ (Compatible (w 0) (w 8))) := fun z => h401 d bad z u102 x3 x4 x6 x7
  have u111 : (¬ (Compatible (w 2) (w 6))) := fun z => h420 d bad u102 z
  have u33 : (¬ (w 8 = .A)) := fun z => h76 d bad x5 z u94
  have u25 : (¬ (w 6 = .A)) := fun z => h144 d bad x2 z u111
  have u26 : (¬ (w 6 = .U)) := fun z => h36 d bad z u33
  exact h7 d bad u25 u26 u27 x1

private theorem h649 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 2 = .U) → False := by
  intro x0 x1
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad x1 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u109 : (Compatible (w 2) (w 3)) := Classical.byContradiction (fun z => h136 d bad x1 x0 z)
  have u125 : (Compatible (w 5) (w 9)) := Classical.byContradiction (fun z => h200 d bad u22 u37 z)
  exact h431 d bad u109 u125

private theorem h650 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 7 = .C)) → (w 4 = .C) → (w 2 = .U) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .U) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h173 d bad x1 z u118
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d bad z u24
  have u16 : (¬ (w 3 = .G)) := fun z => h158 d bad z x1 u114
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z x2
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad u14 z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad x2 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h646 d bad z x0 u37 x3 x4 x5 x6 x7 x8
  have u29 : (¬ (w 7 = .A)) := fun z => h647 d bad z u28 x2 x8
  have u32 : (¬ (w 7 = .G)) := fun z => h648 d bad z u28 x2 x3 x4 x5 x6 x7 x8
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z x0 u32)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h590 d bad u30 z u28)
  have u124 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h195 d bad u21 u30 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u121 : (¬ (Compatible (w 4) (w 8))) := fun z => h446 d bad z u124
  exact h185 d bad x1 u36 u121

private theorem h651 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .A) → (w 2 = .U) → False := by
  intro x0 x1
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad x1 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u111 : (Compatible (w 2) (w 6)) := Classical.byContradiction (fun z => h144 d bad x1 x0 z)
  have u129 : (Compatible (w 8) (w 9)) := Classical.byContradiction (fun z => h216 d bad u34 u37 z)
  exact h434 d bad u111 u129

private theorem h652 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (¬ (w 3 = .U)) → (¬ (w 3 = .A)) → False := by
  intro x0 x1 x2
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h158 d bad z x0 u114
  have u24 : (¬ (w 5 = .G)) := fun z => h173 d bad x0 z u118
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad x2 x1 z u16)
  exact h33 d bad u15 u24

private theorem h653 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (¬ (w 4 = .C)) → (w 8 = .A) → (w 7 = .C) → (¬ (w 4 = .A)) → False := by
  intro x0 x1 x2 x3 x4
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h157 d bad x0 z u114
  have u124 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h198 d bad u24 x3 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad x4 z x1 u20)
  have u121 : (¬ (Compatible (w 4) (w 8))) := fun z => h446 d bad z u124
  exact h184 d bad u18 x2 u121

private theorem h654 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (¬ (w 7 = .G)) → (¬ (w 6 = .G)) → (w 2 = .U) → (w 1 = .C) → (¬ (w 4 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u29 : (¬ (w 7 = .A)) := fun z => h647 d bad z x2 x3 x4
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z x3
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z x3
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad x3 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x0 x2
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x0 x2)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z x1)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h592 d bad z u26
  have u19 : (¬ (w 4 = .C)) := fun z => h652 d bad z u14 u13
  have u15 : (¬ (w 3 = .C)) := fun z => h653 d bad z u19 u33 u31 x5
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h93 d bad x4 u16 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h174 d bad z u23 u118
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad x5 z u19 u20)
  exact h188 d bad u18 u37 u122

private theorem h655 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (¬ (w 4 = .C)) → (w 9 = .A) → (w 1 = .C) → (¬ (w 4 = .A)) → False := by
  intro x0 x1 x2 x3 x4
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h93 d bad x3 x0 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h174 d bad z u23 u118
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad x4 z x1 u20)
  exact h188 d bad u18 x2 u122

private theorem h656 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (Compatible (w 2) (w 11)) → (w 2 = .U) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .U) → (Compatible (w 11) (w 15)) → (Compatible (w 1) (w 12)) → (Compatible (w 12) (w 14)) → (w 1 = .C) → (¬ (w 4 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z x2
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad x2 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x5 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h647 d bad z x0 x2 x9
  have u32 : (¬ (w 7 = .G)) := fun z => h648 d bad z x0 x2 x3 x4 x5 x6 x8 x9
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h654 d bad z u32 x0 x2 x9 x10)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad u27 z
  have u31 : (¬ (w 7 = .C)) := fun z => h209 d bad z u36 u127
  have u19 : (¬ (w 4 = .C)) := fun z => h650 d bad u31 z x2 x3 x4 x5 x6 x8 x9
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h212 d bad u30 u37 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h655 d bad z u19 u37 x9 x10
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u117 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h168 d bad u14 u41 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad x10 u18 u19 z)
  have u119 : (¬ (Compatible (w 4) (w 6))) := fun z => h426 d bad x7 x1 u117 z u128
  exact h178 d bad u20 u27 u119

private theorem h657 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 15)) → (w 11 = .A) → (Compatible (w 1) (w 12)) → (Compatible (w 12) (w 14)) → (w 1 = .C) → (¬ (w 4 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h58 d bad z x7 u89
  have u44 : (¬ (w 10 = .G)) := fun z => h121 d bad x7 z u105
  have u3 : (¬ (w 0 = .C)) := fun z => h25 d bad z u44
  have u96 : (¬ (Compatible (w 0) (w 21))) := fun z => h408 d bad z x5
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad x4 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h83 d bad z u86 u96
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h152 d bad x0 x4 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h656 d bad z u113 x0 x1 x2 u2 x3 x5 x6 x7 x8)
  have u31 : (¬ (w 7 = .C)) := fun z => h206 d bad u28 z u126
  exact h646 d bad u28 u31 u37 x1 x2 u2 x3 x6 x7

private theorem h658 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .A) → (w 0 = .U) → False := by
  intro x0 x1
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x1 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u90 : (Compatible (w 0) (w 2)) := Classical.byContradiction (fun z => h60 d bad x1 x0 z)
  have u130 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h220 d bad u38 u41 z)
  exact h388 d bad u90 u130

private theorem h659 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 14)) → (w 1 = .C) → (¬ (w 4 = .A)) → (¬ (w 11 = .U)) → (w 13 = .A) → (¬ (w 13 = .G)) → (¬ (w 15 = .G)) → (w 16 = .G) → (¬ (w 13 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u135 : (¬ (Compatible (w 11) (w 12))) := fun z => h449 d bad z
  have u149 : (¬ (Compatible (w 12) (w 21))) := fun z => h465 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h121 d bad x1 z u105
  have u3 : (¬ (w 0 = .C)) := fun z => h25 d bad z u44
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x1 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x1 z u97
  have u4 : (¬ (w 0 = .G)) := fun z => h58 d bad z x1 u89
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad x4 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h329 d bad z x7 u157
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad x0 z
  have u61 : (¬ (w 15 = .A)) := fun z => h343 d bad z u82 u161
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad u61 z u63 x6)
  have u151 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h303 d bad x4 u62 z)
  have u144 : (¬ (Compatible (w 12) (w 16))) := fun z => h457 d bad z u151
  have u51 : (¬ (w 12 = .C)) := fun z => h277 d bad z x7 u144
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h499 d bad x8 x5 z u51)
  have u47 : (¬ (w 11 = .C)) := fun z => h241 d bad z u52 u135
  have u87 : (¬ (w 21 = .C)) := fun z => h298 d bad u52 z u149
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h129 d bad x1 u52 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h42 d bad z u87
  have u96 : (¬ (Compatible (w 0) (w 21))) := fun z => h408 d bad z u107
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z x3 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u137 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h247 d bad u45 u62 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h83 d bad z u86 u96
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad u2 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z u2
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (¬ (Compatible (w 9) (w 21))) := fun z => h657 d bad u10 z u134 u137 u45 u107 x0 x1 x2
  exact h223 d bad u37 u86 u131

private theorem h660 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (¬ (w 17 = .U)) → (w 14 = .C) → (¬ (w 14 = .G)) → (¬ (w 13 = .C)) → (¬ (w 14 = .U)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u154 : (¬ (Compatible (w 14) (w 15))) := fun z => h472 d bad z
  have u164 : (¬ (Compatible (w 16) (w 20))) := fun z => h539 d bad z x6
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad x2 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h358 d bad u68 z u164
  have u56 : (¬ (w 13 = .G)) := fun z => h46 d bad z u83
  have u71 : (¬ (w 17 = .C)) := fun z => h517 d bad z x2
  have u64 : (¬ (w 15 = .G)) := fun z => h317 d bad x2 z u154
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x6
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h461 d bad z x6
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x6
  have u72 : (¬ (w 17 = .G)) := fun z => h281 d bad x0 z u145
  have u76 : (¬ (w 18 = .G)) := fun z => h285 d bad x0 z u146
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h277 d bad x0 u68 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z x1 u71 u72)
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h519 d bad x2 u76 u72 z)
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  exact h513 d bad u69 x5 x3 u64 x4 u56 u163 u151 u152

private theorem h661 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .G) → (w 7 = .U) → (¬ (w 3 = .G)) → (w 8 = .C) → (¬ (w 3 = .A)) → False := by
  intro x0 x1 x2 x3 x4
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h157 d bad z x0 u114
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h186 d bad x0 x3 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad x4 z u15 x2)
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h446 d bad u121 z
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad u14 z)
  exact h195 d bad u21 x1 u124

private theorem h662 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .U) → (¬ (w 3 = .G)) → (w 9 = .A) → (w 1 = .G) → False := by
  intro x0 x1 x2 x3
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h578 d bad x0 x1 z)
  have u122 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h188 d bad x0 x2 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h94 d bad x3 u15 z)
  exact h412 d bad u98 u122

private theorem h663 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (¬ (w 7 = .C)) → (Compatible (w 1) (w 12)) → (w 10 = .A) → (Compatible (w 2) (w 11)) → (w 2 = .U) → (w 1 = .G) → (¬ (w 4 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z x5
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad x5 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h614 d bad x0 z
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h114 d bad x6 u35 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h210 d bad z u35 u127
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u29 : (¬ (w 7 = .A)) := fun z => h148 d bad x5 z u112
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z x1 u32)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h212 d bad u30 u37 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h661 d bad z u30 u16 u35 u13
  have u18 : (¬ (w 4 = .U)) := fun z => h662 d bad z u16 u37 x6
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d bad x7 u18 z u20)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h652 d bad u19 z u13)
  have u119 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h177 d bad u19 x0 z)
  have u117 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h168 d bad u14 x3 z)
  exact h426 d bad x2 x4 u117 u119 u128

private theorem h664 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → (Compatible (w 9) (w 21)) → (¬ (w 3 = .A)) → (w 1 = .G) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h98 d bad x5 x0 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h652 d bad x0 z x4)
  have u92 : (¬ (Compatible (w 0) (w 5))) := fun z => h393 d bad z u99 x3 x1 x6 x7
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad u14 z)
  exact h68 d bad x2 u21 u92

private theorem h666 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .G) → (¬ (w 3 = .U)) → (¬ (w 3 = .A)) → False := by
  intro x0 x1 x2
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h157 d bad z x0 u114
  have u23 : (¬ (w 5 = .C)) := fun z => h174 d bad x0 z u118
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad x2 x1 u15 z)
  exact h34 d bad u16 u23

private theorem h667 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 7 = .C)) → (¬ (w 6 = .C)) → (Compatible (w 1) (w 12)) → (¬ (w 4 = .C)) → (w 10 = .A) → (Compatible (w 2) (w 11)) → (w 2 = .U) → (w 1 = .G) → (¬ (w 4 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z x6
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z x6
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad x6 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h663 d bad z x0 x2 x4 x5 x6 x7 x8
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x1 u28
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z x1 u28
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x1 u28)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 x0 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h592 d bad z u26
  have u20 : (¬ (w 4 = .G)) := fun z => h666 d bad z u14 u13
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad x8 z x3 u20)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h184 d bad u18 u33 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h662 d bad u18 z u37 x7)
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h446 d bad u121 z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  exact h197 d bad u23 u32 u124

private theorem h669 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → (Compatible (w 9) (w 21)) → (w 9 = .A) → (w 1 = .G) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h106 d bad x5 x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h205 d bad x0 z u126
  have u31 : (¬ (w 7 = .C)) := fun z => h209 d bad z u36 u127
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h397 d bad z u101 x3 x1 x6 x7
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u29 : (¬ (w 7 = .A)) := fun z => h72 d bad x2 z u93
  have u30 : (¬ (w 7 = .U)) := fun z => h212 d bad z x4 u128
  exact h8 d bad u29 u30 u31 u32

private theorem h670 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .A) → (¬ (w 6 = .C)) → (w 2 = .U) → (w 1 = .G) → False := by
  intro x0 x1 x2 x3
  have u112 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h148 d bad x2 x0 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h588 d bad x0 x1 z)
  have u103 : (¬ (Compatible (w 1) (w 8))) := fun z => h423 d bad z u112
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  exact h114 d bad x3 u35 u103

private theorem h671 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .G) → (¬ (w 6 = .C)) → (¬ (w 4 = .C)) → (¬ (w 6 = .A)) → (¬ (w 3 = .A)) → (w 9 = .A) → (w 1 = .G) → (¬ (w 4 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u35 : (¬ (w 8 = .C)) := fun z => h210 d bad x0 z u127
  have u28 : (¬ (w 6 = .G)) := fun z => h38 d bad z u35
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad x3 z x1 u28)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h592 d bad z u26
  have u20 : (¬ (w 4 = .G)) := fun z => h666 d bad z u14 x4
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad x7 z x2 u20)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h184 d bad u18 u33 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h662 d bad u18 z x5 x6)
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h446 d bad u121 z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  exact h197 d bad u23 x0 u124

private theorem h672 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .U) → (¬ (w 6 = .C)) → (¬ (w 4 = .C)) → (¬ (w 3 = .A)) → (w 9 = .A) → (w 1 = .G) → (¬ (w 4 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h590 d bad x0 x1 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h614 d bad u28 z
  have u18 : (¬ (w 4 = .U)) := fun z => h662 d bad z u16 x4 x5
  have u20 : (¬ (w 4 = .G)) := fun z => h661 d bad z x0 u16 u35 x3
  exact h5 d bad x6 u18 x2 u20

private theorem h673 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 2 = .U) → (w 1 = .G) → (¬ (w 4 = .A)) → (¬ (w 0 = .G)) → (Compatible (w 11) (w 15)) → (w 21 = .U) → (Compatible (w 12) (w 14)) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h57 d bad z x1 u89
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h562 d bad x0 z
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z x0
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z x0
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 x5 z)
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 x3)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad u2 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 x7 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h664 d bad z u134 u2 u131 u13 x1 x4 x6
  have u27 : (¬ (w 6 = .C)) := fun z => h669 d bad z u134 u2 u131 u37 x1 x4 x6
  have u29 : (¬ (w 7 = .A)) := fun z => h670 d bad z u27 x0 x1
  have u32 : (¬ (w 7 = .G)) := fun z => h671 d bad z u27 u19 u25 u13 u37 x1 x2
  have u30 : (¬ (w 7 = .U)) := fun z => h672 d bad z u27 u19 u13 u37 x1 x2
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h110 d bad x1 u31 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h206 d bad z u31 u126
  have u94 : (¬ (Compatible (w 0) (w 8))) := fun z => h401 d bad z u102 u131 u134 x4 x6
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u33 : (¬ (w 8 = .A)) := fun z => h76 d bad u2 z u94
  exact h36 d bad u26 u33

private theorem h674 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 11 = .A) → False := by
  intro x0 x1
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad x1 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad x0 z)
  have u96 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h83 d bad x0 u86 z)
  have u132 : (Compatible (w 10) (w 11)) := Classical.byContradiction (fun z => h228 d bad u42 x1 z)
  exact h409 d bad u96 u132

private theorem h675 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (¬ (w 4 = .A)) → (¬ (w 2 = .A)) → (¬ (w 0 = .G)) → (Compatible (w 11) (w 15)) → (w 21 = .U) → (Compatible (w 12) (w 14)) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h90 d bad x0 z u97
  have u39 : (¬ (w 9 = .C)) := fun z => h118 d bad x0 z u104
  have u10 : (¬ (w 2 = .U)) := fun z => h673 d bad z x0 x1 x3 x4 x5 x6 x7
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  exact h3 d bad x2 u10 u11 u12

private theorem h676 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .A)) → (¬ (w 1 = .U)) → (¬ (w 2 = .A)) → (¬ (w 1 = .A)) → (¬ (w 0 = .G)) → (Compatible (w 11) (w 15)) → (w 21 = .U) → (Compatible (w 12) (w 14)) → (¬ (w 11 = .U)) → (w 13 = .A) → (¬ (w 13 = .G)) → (¬ (w 15 = .G)) → (w 16 = .G) → (¬ (w 13 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad x9 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h659 d bad x7 z x0 x8 x9 x10 x11 x12 x13
  have u8 : (¬ (w 1 = .G)) := fun z => h675 d bad z x0 x2 x4 x5 x6 x7 u82
  exact h2 d bad x3 x1 u7 u8

private theorem h677 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (Compatible (w 0) (w 4)) → (w 4 = .A) → (Compatible (w 10) (w 20)) → (¬ (w 2 = .A)) → (Compatible (w 11) (w 15)) → (w 21 = .U) → (Compatible (w 12) (w 14)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h90 d bad x0 z u97
  have u39 : (¬ (w 9 = .C)) := fun z => h118 d bad x0 z u104
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad x4 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h140 d bad u10 x2 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 x6 z)
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h389 d bad x1 z u131 x3 x5 x7
  have u23 : (¬ (w 5 = .C)) := fun z => h102 d bad x0 z u100
  have u15 : (¬ (w 3 = .C)) := fun z => h94 d bad x0 z u98
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d bad z u23
  exact h576 d bad x2 u16 u15

private theorem h679 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (w 0 = .U) → False := by
  intro x0 x1
  have u149 : (¬ (Compatible (w 12) (w 21))) := fun z => h465 d bad z
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x1 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x1 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h295 d bad z u86 u149
  have u50 : (¬ (w 12 = .U)) := fun z => h505 d bad z u47 u48
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h265 d bad z x0 u141
  have u52 : (¬ (w 12 = .G)) := fun z => h294 d bad z u83 u148
  exact h13 d bad u49 u50 u51 u52

private theorem h680 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x5 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x5 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x3 z u97
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x5
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x3 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h64 d bad x5 x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h156 d bad z x0 u114
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h140 d bad u10 x0 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h389 d bad u91 z u131 x4 x1 x2
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u16 : (¬ (w 3 = .G)) := fun z => h93 d bad x3 z u98
  have u24 : (¬ (w 5 = .G)) := fun z => h101 d bad x3 z u100
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  exact h33 d bad u15 u24

private theorem h681 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (¬ (w 6 = .C)) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u17 : (¬ (w 4 = .A)) := fun z => h680 d bad z x2 x3 x4 x5 x6
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x6 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x6 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x4 z u97
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x4 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h648 d bad z x0 u10 u131 x5 x6 x2 x3 x4
  exact h654 d bad x1 u32 x0 u10 x4 u17

private theorem h682 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x5 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x5 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x3 z u97
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x5
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x3 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h206 d bad x0 z u126
  exact h646 d bad x0 u31 u37 u131 x4 x5 x1 x2 x3

private theorem h683 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x5 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x5 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x3 z u97
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x5
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x3 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h682 d bad z x1 x2 x3 x4 x5
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h681 d bad u28 z x1 x2 x3 x4 x5)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h209 d bad z u36 u127
  have u19 : (¬ (w 4 = .C)) := fun z => h650 d bad u31 z u10 u131 x4 x5 x1 x2 x3
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad u27 z
  have u17 : (¬ (w 4 = .A)) := fun z => h680 d bad z x1 x2 x3 x4 x5
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 x0)
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z x0 u15
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad u14 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h68 d bad x5 u21 z)
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h97 d bad x3 u20 z)
  exact h393 d bad u92 u99 u131 x4 x1 x2

private theorem h684 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x2 z u97
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x4
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x2 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h680 d bad z x0 x1 x2 x3 x4
  have u28 : (¬ (w 6 = .G)) := fun z => h682 d bad z x0 x1 x2 x3 x4
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h681 d bad u28 z x0 x1 x2 x3 x4)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h209 d bad z u36 u127
  have u19 : (¬ (w 4 = .C)) := fun z => h650 d bad u31 z u10 u131 x3 x4 x0 x1 x2
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h683 d bad z x0 x1 x2 x3 x4)
  exact h655 d bad u16 u19 u37 x2 u17

private theorem h685 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 14)) → (w 1 = .C) → (w 20 = .U) → (w 0 = .U) → (w 14 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u154 : (¬ (Compatible (w 14) (w 15))) := fun z => h472 d bad z
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x3 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 x2 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x3 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad x4 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h330 d bad z u67 u157
  have u63 : (¬ (w 15 = .C)) := fun z => h318 d bad x4 z u154
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad x0 z
  have u61 : (¬ (w 15 = .A)) := fun z => h343 d bad z x2 u161
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad u61 z u63 u64)
  have u137 : (¬ (Compatible (w 11) (w 15))) := fun z => h684 d bad z x0 x1 u134 x3
  exact h247 d bad u45 u62 u137

private theorem h686 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (¬ (w 4 = .A)) → (w 9 = .A) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u19 : (¬ (w 4 = .C)) := fun z => h158 d bad x0 z u114
  exact h655 d bad x0 u19 x2 x3 x1

private theorem h687 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (¬ (w 4 = .C)) → (¬ (w 4 = .A)) → (Compatible (w 1) (w 12)) → (Compatible (w 2) (w 11)) → (w 2 = .U) → (w 1 = .C) → (w 10 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad x5 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h686 d bad z x2 u37 x6
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z x5
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h205 d bad x0 z u126
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad x0 z
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h113 d bad x6 u36 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h209 d bad z u36 u127
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u117 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h168 d bad u14 x7 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad x2 u18 x1 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h148 d bad x5 z u112
  have u119 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h178 d bad u20 x0 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h426 d bad x3 x4 u117 u119 z
  exact h212 d bad u30 u37 u128

private theorem h688 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .C)) → (¬ (w 7 = .A)) → (¬ (w 7 = .C)) → (¬ (w 6 = .C)) → (¬ (w 4 = .C)) → (¬ (w 3 = .G)) → (¬ (w 4 = .A)) → (w 2 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z x7
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z x7
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z x0 x5)
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z x5 x0
  have u26 : (¬ (w 6 = .U)) := fun z => h592 d bad u14 z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad x6 u18 x4 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 x3 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h210 d bad z u35 u127
  have u30 : (¬ (w 7 = .U)) := fun z => h661 d bad u20 z x5 u35 u13
  exact h8 d bad x1 u30 x2 u32

private theorem h689 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 7 = .G)) → (¬ (w 7 = .A)) → (¬ (w 7 = .C)) → (¬ (w 6 = .C)) → (¬ (w 4 = .A)) → (w 2 = .U) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad x5 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h654 d bad x3 x0 z x5 x6 x4)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad x1 z x2 x0)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h105 d bad x6 u28 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h212 d bad u30 u37 z)
  exact h418 d bad u101 u128

private theorem h690 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (w 14 = .G) → False := by
  intro x0 x1
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad x1 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u162 : (Compatible (w 16) (w 17)) := Classical.byContradiction (fun z => h349 d bad u67 x0 z)
  have u156 : (Compatible (w 14) (w 19)) := Classical.byContradiction (fun z => h326 d bad x1 u79 z)
  exact h477 d bad u156 u162

private theorem h691 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 12 = .C)) → (w 13 = .A) → (¬ (w 13 = .G)) → (¬ (w 17 = .G)) → (¬ (w 15 = .C)) → (w 16 = .C) → (¬ (w 13 = .C)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h471 d bad z x7
  have u74 : (¬ (w 18 = .U)) := fun z => h311 d bad x1 z u153
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x7
  have u70 : (¬ (w 17 = .U)) := fun z => h307 d bad x1 z u152
  have u64 : (¬ (w 15 = .G)) := fun z => h330 d bad z x5 u157
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h459 d bad z x7
  have u75 : (¬ (w 18 = .C)) := fun z => h523 d bad z x0 x6 x7
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h499 d bad x6 x2 z x0)
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad u52 z u145
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h278 d bad u52 x5 z)
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  have u62 : (¬ (w 15 = .U)) := fun z => h303 d bad x1 z u151
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 x4 u64)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 x3)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u73 : (¬ (w 18 = .A)) := fun z => h363 d bad z u78 u166
  have u160 : (Compatible (w 15) (w 19)) := Classical.byContradiction (fun z => h339 d bad u61 u78 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h19 d bad u73 u74 u75 z)
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h482 d bad u160 z
  exact h353 d bad x5 u76 u163

private theorem h693 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .A) → (¬ (w 0 = .U)) → False := by
  intro x0 x1
  have u3 : (¬ (w 0 = .C)) := fun z => h383 d bad z x0
  have u4 : (¬ (w 0 = .G)) := fun z => h385 d bad z x0
  have u1 : (¬ (w 0 = .A)) := fun z => h674 d bad z x0
  exact h1 d bad u1 x1 u3 u4

private theorem h694 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 11 = .G) → False := by
  intro x0 x1
  have u135 : (¬ (Compatible (w 11) (w 12))) := fun z => h449 d bad z
  have u149 : (¬ (Compatible (w 12) (w 21))) := fun z => h465 d bad z
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x1 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h298 d bad z u87 u149
  have u51 : (¬ (w 12 = .C)) := fun z => h242 d bad x1 z u135
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad x0 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h264 d bad z x0 u141
  have u49 : (¬ (w 12 = .A)) := fun z => h291 d bad z u82 u148
  exact h13 d bad u49 u50 u51 u52

private theorem h696 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .G) → (w 4 = .A) → (Compatible (w 12) (w 15)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h57 d bad x5 z u89
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x5 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h121 d bad z u44 u105
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x5
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x5
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x5
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h576 d bad x1 u16 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad u15 z)
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h69 d bad x5 u24 z)
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h394 d bad u92 z x3 x4 x6 x2
  have u6 : (¬ (w 1 = .U)) := fun z => h96 d bad z x1 u99
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u27 : (¬ (w 6 = .C)) := fun z => h570 d bad z u15
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u93 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h73 d bad x5 x0 z)
  have u112 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h149 d bad u11 x0 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h398 d bad u93 z x3 x4 x6 x2
  have u103 : (¬ (Compatible (w 1) (w 8))) := fun z => h423 d bad z u112
  have u26 : (¬ (w 6 = .U)) := fun z => h103 d bad u5 z u101
  have u34 : (¬ (w 8 = .U)) := fun z => h111 d bad u5 z u103
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  exact h35 d bad u25 u34

private theorem h697 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (Compatible (w 12) (w 15)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x4
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x4
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x4
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x4 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h121 d bad z u44 u105
  have u8 : (¬ (w 1 = .G)) := fun z => h57 d bad x4 z u89
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h576 d bad x0 u16 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad u15 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h570 d bad z u15
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h69 d bad x4 u24 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z u27 u28
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z u27 u28
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h394 d bad u92 z x2 x3 x5 x1
  have u6 : (¬ (w 1 = .U)) := fun z => h96 d bad z x0 u99
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u32 : (¬ (w 7 = .G)) := fun z => h696 d bad z x0 x1 x2 x3 x4 x5
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h638 d bad u31 u27 u24 x0 z)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 u40 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h103 d bad u5 u26 z)
  exact h418 d bad u101 u128

private theorem h698 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 1 = .A) → (Compatible (w 12) (w 15)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u17 : (¬ (w 4 = .A)) := fun z => h697 d bad z x2 x3 x4 x5 x6
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h157 d bad x0 z u114
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h69 d bad x5 u24 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h173 d bad z u24 u118
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h394 d bad u92 z x3 x4 x6 x2
  exact h95 d bad x1 u18 u99

private theorem h699 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 3)) → (¬ (w 4 = .U)) → (Compatible (w 12) (w 15)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u17 : (¬ (w 4 = .A)) := fun z => h697 d bad z x2 x3 x4 x5 x6
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x5
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x5
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x5
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h390 d bad z x0 x3 x4 x6 x2
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad x0 z
  have u20 : (¬ (w 4 = .G)) := fun z => h65 d bad x5 z u91
  have u19 : (¬ (w 4 = .C)) := fun z => h189 d bad z u40 u122
  exact h5 d bad u17 x1 u19 u20

private theorem h700 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (w 1 = .A) → (Compatible (w 12) (w 15)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u15 : (¬ (w 3 = .C)) := fun z => h698 d bad z x1 x2 x3 x4 x5 x6
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x5
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x5
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x5
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h699 d bad z u18 x2 x3 x4 x5 x6
  have u14 : (¬ (w 3 = .U)) := fun z => h91 d bad x1 z u98
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u25 : (¬ (w 6 = .A)) := fun z => h565 d bad z u13
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z x0 u28
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x0 u28
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x0 u28)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h103 d bad x1 u26 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h398 d bad z u101 x3 x4 x6 x2
  have u31 : (¬ (w 7 = .C)) := fun z => h213 d bad z u40 u128
  have u32 : (¬ (w 7 = .G)) := fun z => h73 d bad x5 z u93
  exact h8 d bad u29 u30 u31 u32

private theorem h701 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (Compatible (w 12) (w 15)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u17 : (¬ (w 4 = .A)) := fun z => h697 d bad z x1 x2 x3 x4 x5
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x4
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x4
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x4
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u15 : (¬ (w 3 = .C)) := fun z => h698 d bad z x0 x1 x2 x3 x4 x5
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h699 d bad z u18 x1 x2 x3 x4 x5
  have u14 : (¬ (w 3 = .U)) := fun z => h91 d bad x0 z u98
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u100 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h99 d bad x0 u22 z)
  have u110 : (¬ (Compatible (w 2) (w 4))) := fun z => h417 d bad u100 z
  have u20 : (¬ (w 4 = .G)) := fun z => h141 d bad u11 z u110
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d bad u17 u18 z u20)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h700 d bad z x0 x1 x2 x3 x4 x5)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h205 d bad u27 z u126
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h77 d bad x4 u36 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h209 d bad z u36 u127
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h185 d bad u19 u36 z)
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h402 d bad u94 z x2 x3 x5 x1
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h446 d bad u121 z
  have u30 : (¬ (w 7 = .U)) := fun z => h107 d bad x0 z u102
  have u29 : (¬ (w 7 = .A)) := fun z => h196 d bad u22 z u124
  exact h8 d bad u29 u30 u31 u32

private theorem h702 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (Compatible (w 12) (w 15)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h57 d bad x4 z u89
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x4 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h121 d bad z u44 u105
  have u5 : (¬ (w 1 = .A)) := fun z => h701 d bad z x1 x2 x3 x4 x5
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u17 : (¬ (w 4 = .A)) := fun z => h697 d bad z x1 x2 x3 x4 x5
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x4
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x4
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x4
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h205 d bad x0 z u126
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad x0 z
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h77 d bad x4 u36 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h209 d bad z u36 u127
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h402 d bad u94 z x2 x3 x5 x1
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h699 d bad z u18 x1 x2 x3 x4 x5
  have u29 : (¬ (w 7 = .A)) := fun z => h108 d bad u6 z u102
  have u13 : (¬ (w 3 = .A)) := fun z => h92 d bad u6 z u98
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad u14 z)
  have u100 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h100 d bad u6 u21 z)
  have u124 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h195 d bad u21 u30 z)
  have u110 : (¬ (Compatible (w 2) (w 4))) := fun z => h417 d bad u100 z
  have u121 : (¬ (Compatible (w 4) (w 8))) := fun z => h446 d bad z u124
  have u20 : (¬ (w 4 = .G)) := fun z => h141 d bad u11 z u110
  have u19 : (¬ (w 4 = .C)) := fun z => h185 d bad z u36 u121
  exact h5 d bad u17 u18 u19 u20

private theorem h703 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .G) → (Compatible (w 12) (w 15)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h702 d bad z x1 x2 x3 x4 x5
  have u8 : (¬ (w 1 = .G)) := fun z => h57 d bad x4 z u89
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x4 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h121 d bad z u44 u105
  have u5 : (¬ (w 1 = .A)) := fun z => h701 d bad z x1 x2 x3 x4 x5
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x4
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x4
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x4
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u93 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h73 d bad x4 x0 z)
  have u112 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h149 d bad u11 x0 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h398 d bad u93 z x2 x3 x5 x1
  have u103 : (¬ (Compatible (w 1) (w 8))) := fun z => h423 d bad z u112
  have u25 : (¬ (w 6 = .A)) := fun z => h104 d bad u6 z u101
  have u33 : (¬ (w 8 = .A)) := fun z => h112 d bad u6 z u103
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  exact h36 d bad u26 u33

private theorem h704 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .C)) → (Compatible (w 12) (w 15)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x4
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x4
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x4
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u27 : (¬ (w 6 = .C)) := fun z => h702 d bad z x1 x2 x3 x4 x5
  have u8 : (¬ (w 1 = .G)) := fun z => h57 d bad x4 z u89
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x4 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h121 d bad z u44 u105
  have u5 : (¬ (w 1 = .A)) := fun z => h701 d bad z x1 x2 x3 x4 x5
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z u27 u28
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z u27 u28
  have u32 : (¬ (w 7 = .G)) := fun z => h703 d bad z x1 x2 x3 x4 x5
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 u40 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h418 d bad z u128
  have u25 : (¬ (w 6 = .A)) := fun z => h104 d bad u6 z u101
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u14 : (¬ (w 3 = .U)) := fun z => h592 d bad z u26
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 x0
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 x0 u16)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h699 d bad z u18 x1 x2 x3 x4 x5
  exact h92 d bad u6 u13 u98

private theorem h705 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 15)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x3
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x3 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h121 d bad z u44 u105
  have u8 : (¬ (w 1 = .G)) := fun z => h57 d bad x3 z u89
  have u17 : (¬ (w 4 = .A)) := fun z => h697 d bad z x0 x1 x2 x3 x4
  have u5 : (¬ (w 1 = .A)) := fun z => h701 d bad z x0 x1 x2 x3 x4
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u27 : (¬ (w 6 = .C)) := fun z => h702 d bad z x0 x1 x2 x3 x4
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z u27 u28
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z u27 u28
  have u32 : (¬ (w 7 = .G)) := fun z => h703 d bad z x0 x1 x2 x3 x4
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 u40 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h418 d bad z u128
  have u25 : (¬ (w 6 = .A)) := fun z => h104 d bad u6 z u101
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h704 d bad z x0 x1 x2 x3 x4)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad u15 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h653 d bad u15 z u33 u31 u17)
  exact h173 d bad u19 u24 u118

private theorem h706 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .A) → (¬ (Compatible (w 12) (w 15))) → (¬ (w 12 = .G)) → (¬ (w 12 = .C)) → (¬ (w 17 = .G)) → (w 16 = .C) → (¬ (w 13 = .C)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad x6 z x2 x3)
  have u50 : (¬ (w 12 = .U)) := fun z => h272 d bad z x0 x1
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 x3 x2)
  have u54 : (¬ (w 13 = .U)) := fun z => h263 d bad u49 z u141
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h493 d bad u49 x4 x6 z u54 x7)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u73 : (¬ (w 18 = .A)) := fun z => h363 d bad z u78 u166
  have u160 : (Compatible (w 15) (w 19)) := Classical.byContradiction (fun z => h339 d bad x0 u78 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h530 d bad u56 z u73 u50 x7)
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h482 d bad u160 z
  exact h353 d bad x5 u76 u163

private theorem h707 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (¬ (w 0 = .G)) → (¬ (w 0 = .U)) → (¬ (w 17 = .G)) → (¬ (w 15 = .C)) → (w 16 = .C) → (¬ (w 13 = .C)) → (Compatible (w 19) (w 20)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u135 : (¬ (Compatible (w 11) (w 12))) := fun z => h449 d bad z
  have u149 : (¬ (Compatible (w 12) (w 21))) := fun z => h465 d bad z
  have u64 : (¬ (w 15 = .G)) := fun z => h330 d bad z x5 u157
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x7
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h242 d bad x0 z u135
  have u1 : (¬ (w 0 = .A)) := fun z => h380 d bad z x0
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h254 d bad x0 x5 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h298 d bad z u87 u149
  have u75 : (¬ (w 18 = .C)) := fun z => h523 d bad z u51 x6 x7
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad x6 z u52 u51)
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 x2 z x1)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h310 d bad u56 z u152
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z u3
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h694 d bad z x0
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h705 d bad z u131 u134 u3 u138
  have u61 : (¬ (w 15 = .A)) := fun z => h706 d bad z u143 u52 u51 x3 x5 x6 x7
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad u61 z x4 u64)
  have u49 : (¬ (w 12 = .A)) := fun z => h271 d bad z u62 u143
  have u69 : (¬ (w 17 = .A)) := fun z => h540 d bad z u49 u51 x6 u53 x7
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 x3)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad u70 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h518 d bad u70 u75 z)
  have u160 : (Compatible (w 15) (w 19)) := Classical.byContradiction (fun z => h340 d bad u62 u77 z)
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h353 d bad x5 u76 z)
  exact h482 d bad u160 u163

private theorem h708 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (¬ (w 13 = .C)) → (¬ (Compatible (w 11) (w 13))) → False := by
  intro x0 x1 x2
  have u135 : (¬ (Compatible (w 11) (w 12))) := fun z => h449 d bad z
  have u149 : (¬ (Compatible (w 12) (w 21))) := fun z => h465 d bad z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x0 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h241 d bad x0 z u135
  have u56 : (¬ (w 13 = .G)) := fun z => h245 d bad x0 z x2
  have u51 : (¬ (w 12 = .C)) := fun z => h297 d bad z u88 u149
  exact h499 d bad x1 u56 u52 u51

private theorem h711 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (¬ (w 11 = .C)) → (¬ (w 11 = .A)) → False := by
  intro x0 x1 x2
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x0 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h386 d bad x0 z
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad x2 u46 x1 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u132 : (Compatible (w 10) (w 11)) := Classical.byContradiction (fun z => h229 d bad u43 u48 z)
  have u96 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h86 d bad x0 u87 z)
  exact h409 d bad u96 u132

private theorem h714 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 11 = .C) → False := by
  intro x0 x1
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x1 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x0 z)
  have u96 : (Compatible (w 0) (w 21)) := Classical.byContradiction (fun z => h85 d bad x0 u88 z)
  have u132 : (Compatible (w 10) (w 11)) := Classical.byContradiction (fun z => h230 d bad u44 x1 z)
  exact h409 d bad u96 u132

private theorem h715 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (¬ (w 7 = .C)) → (Compatible (w 9) (w 21)) → (w 1 = .U) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h88 d bad x3 z u97
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x6
  have u37 : (¬ (w 9 = .A)) := fun z => h116 d bad x3 z u104
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h614 d bad x0 z
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h78 d bad x6 u35 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h210 d bad z u35 u127
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h402 d bad u94 z x2 x5 x7 x4
  have u29 : (¬ (w 7 = .A)) := fun z => h108 d bad x3 z u102
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z x1 u32)
  have u20 : (¬ (w 4 = .G)) := fun z => h619 d bad z u30 u16 u35 u15 u39 x3
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d bad u17 u18 z u20)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h66 d bad x6 u19 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h142 d bad u12 u19 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h390 d bad u91 z x2 x5 x7 x4
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u13 : (¬ (w 3 = .A)) := fun z => h92 d bad x3 z u98
  have u21 : (¬ (w 5 = .A)) := fun z => h100 d bad x3 z u100
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  exact h32 d bad u14 u21

private theorem h716 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (¬ (w 3 = .U)) → (Compatible (w 9) (w 21)) → (w 1 = .U) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h66 d bad x6 x0 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h652 d bad x0 x1 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h390 d bad u91 z x2 x5 x7 x4
  exact h92 d bad x3 u13 u98

private theorem h717 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .A)) → (¬ (w 4 = .A)) → (¬ (w 4 = .C)) → (¬ (w 3 = .U)) → (w 8 = .A) → (w 7 = .G) → (¬ (w 3 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad x0 x3 x6 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h666 d bad z x3 x0
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad x1 z x2 u20)
  have u124 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h197 d bad u23 x5 z)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h184 d bad u18 x4 z)
  exact h446 d bad u121 u124

private theorem h718 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .A)) → (¬ (w 4 = .C)) → (¬ (w 3 = .U)) → (w 8 = .A) → (w 7 = .G) → (¬ (w 3 = .C)) → (w 9 = .C) → (w 1 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h717 d bad z x0 x1 x2 x3 x4 x5)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h92 d bad x7 u13 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h155 d bad u13 z u114
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad x0 u18 x1 z)
  exact h190 d bad u20 x6 u122

private theorem h719 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (Compatible (w 9) (w 21)) → (w 1 = .U) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h88 d bad x2 z u97
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x5
  have u37 : (¬ (w 9 = .A)) := fun z => h116 d bad x2 z u104
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h576 d bad x0 z u15)
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h96 d bad x2 x0 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u92 : (¬ (Compatible (w 0) (w 5))) := fun z => h394 d bad z u99 x1 x4 x6 x3
  exact h70 d bad x5 u23 u92

private theorem h720 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .G) → (¬ (w 3 = .U)) → (¬ (w 4 = .C)) → (¬ (w 4 = .A)) → (¬ (w 3 = .C)) → (¬ (w 6 = .C)) → (w 9 = .C) → (w 1 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u35 : (¬ (w 8 = .C)) := fun z => h210 d bad x0 z u127
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad x0 x6 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h718 d bad x3 x2 x1 z x0 x4 x6 x7
  have u28 : (¬ (w 6 = .G)) := fun z => h38 d bad z u35
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h418 d bad z u128
  have u26 : (¬ (w 6 = .U)) := fun z => h36 d bad z u33
  have u25 : (¬ (w 6 = .A)) := fun z => h104 d bad x7 z u101
  exact h7 d bad u25 u26 x5 u28

private theorem h721 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (¬ (w 6 = .U)) → (¬ (w 7 = .G)) → (Compatible (w 9) (w 21)) → (w 1 = .U) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h88 d bad x4 z u97
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x7
  have u37 : (¬ (w 9 = .A)) := fun z => h116 d bad x4 z u104
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z u27 x0
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z u27 x0
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z x1 u27 x0)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z x2)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h104 d bad x4 u25 z)
  have u93 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h74 d bad x7 u31 z)
  exact h398 d bad u93 u101 x3 x6 x8 x5

private theorem h722 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (Compatible (w 9) (w 21)) → (w 1 = .U) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u31 : (¬ (w 7 = .C)) := fun z => h206 d bad x0 z u126
  exact h715 d bad x0 u31 x1 x2 x3 x4 x5 x6

private theorem h723 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 7 = .G)) → (Compatible (w 9) (w 21)) → (w 1 = .U) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h88 d bad x2 z u97
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x5
  have u37 : (¬ (w 9 = .A)) := fun z => h116 d bad x2 z u104
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u28 : (¬ (w 6 = .G)) := fun z => h722 d bad z x1 x2 x3 x4 x5 x6
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z u27 u28
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z u27 u28
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h721 d bad u28 z x0 x1 x2 x3 x4 x5 x6)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z x0)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  have u112 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h150 d bad u12 u31 z)
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h112 d bad x2 u33 z)
  exact h423 d bad u103 u112

private theorem h724 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (Compatible (w 11) (w 16)) → (w 21 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x3
  have u9 : (¬ (w 2 = .A)) := fun z => h88 d bad x0 z u97
  have u37 : (¬ (w 9 = .A)) := fun z => h116 d bad x0 z u104
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h225 d bad u39 x5 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h719 d bad z u131 x0 x1 x2 x3 x4
  have u28 : (¬ (w 6 = .G)) := fun z => h722 d bad z u131 x0 x1 x2 x3 x4
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h723 d bad z u131 x0 x1 x2 x3 x4)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 u39 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h418 d bad z u128
  have u25 : (¬ (w 6 = .A)) := fun z => h104 d bad x0 z u101
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u14 : (¬ (w 3 = .U)) := fun z => h592 d bad z u26
  have u19 : (¬ (w 4 = .C)) := fun z => h716 d bad z u14 u131 x0 x1 x2 x3 x4
  exact h720 d bad u32 u14 u19 u17 u15 u27 u39 x0

private theorem h725 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .U)) → (¬ (w 4 = .C)) → (¬ (w 7 = .C)) → (w 6 = .A) → (¬ (w 6 = .U)) → (¬ (w 7 = .U)) → (Compatible (w 7) (w 9)) → (¬ (w 3 = .C)) → (¬ (w 6 = .C)) → (Compatible (w 2) (w 11)) → (Compatible (w 1) (w 12)) → (w 10 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u13 : (¬ (w 3 = .A)) := fun z => h565 d bad x3 z
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 x0 x7 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u117 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h170 d bad u16 x11 z)
  have u121 : (¬ (Compatible (w 4) (w 8))) := fun z => h551 d bad u23 z x5 x4 x2 x8
  have u119 : (¬ (Compatible (w 4) (w 6))) := fun z => h426 d bad x10 x9 u117 z x6
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h548 d bad u121 z x8 x0 x1 x7 x4)
  exact h176 d bad u18 x3 u119

private theorem h726 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .C)) → (¬ (w 7 = .C)) → (w 6 = .A) → (¬ (w 7 = .U)) → (Compatible (w 7) (w 9)) → (¬ (w 3 = .C)) → (¬ (w 6 = .C)) → (Compatible (w 2) (w 11)) → (w 9 = .C) → (Compatible (w 1) (w 12)) → (w 1 = .A) → (w 10 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h418 d bad z x4
  have u26 : (¬ (w 6 = .U)) := fun z => h103 d bad x10 z u101
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h725 d bad z x0 x1 x2 u26 x3 x4 x5 x6 x7 x9 x11)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad u14 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h91 d bad x10 u14 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h156 d bad u14 z u114
  have u18 : (¬ (w 4 = .U)) := fun z => h172 d bad z u21 u118
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 x0 z)
  exact h190 d bad u20 x8 u122

private theorem h727 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .G) → (Compatible (w 9) (w 21)) → (Compatible (w 2) (w 11)) → (Compatible (w 1) (w 12)) → (w 1 = .A) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h87 d bad x4 z u97
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x7
  have u38 : (¬ (w 9 = .U)) := fun z => h115 d bad x4 z u104
  have u9 : (¬ (w 2 = .A)) := fun z => h27 d bad z u38
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x7 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h210 d bad x0 z u127
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad x0 u39 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h38 d bad z u35
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h418 d bad z u128
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z u27 u28
  have u26 : (¬ (w 6 = .U)) := fun z => h103 d bad x4 z u101
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h565 d bad u25 z
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h111 d bad x4 u34 z)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u31 : (¬ (w 7 = .C)) := fun z => h150 d bad u12 z u112
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h726 d bad z u31 u25 u30 u128 u15 u27 x2 u39 x3 x4 u43)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h66 d bad x7 u19 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h652 d bad u19 z u13)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h390 d bad u91 z x1 x6 x8 x5
  exact h91 d bad x4 u14 u98

private theorem h728 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (¬ (w 6 = .U)) → (¬ (w 7 = .G)) → (w 2 = .G) → (w 1 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z x3
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z u27 x0
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z u27 x0
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z x1 u27 x0)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z x2)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u112 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h150 d bad x3 u31 z)
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h111 d bad x4 u34 z)
  exact h423 d bad u103 u112

private theorem h729 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (¬ (w 3 = .G)) → (Compatible (w 9) (w 21)) → (w 1 = .A) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h87 d bad x3 z u97
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x6
  have u38 : (¬ (w 9 = .U)) := fun z => h115 d bad x3 z u104
  have u9 : (¬ (w 2 = .A)) := fun z => h27 d bad z u38
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h66 d bad x6 x0 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h142 d bad u12 x0 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h390 d bad u91 z x2 x5 x7 x4
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u14 : (¬ (w 3 = .U)) := fun z => h91 d bad x3 z u98
  have u22 : (¬ (w 5 = .U)) := fun z => h99 d bad x3 z u100
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 x1)
  exact h31 d bad u13 u22

private theorem h730 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .U)) → (¬ (w 7 = .G)) → (Compatible (w 9) (w 21)) → (w 1 = .A) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h87 d bad x3 z u97
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x6
  have u38 : (¬ (w 9 = .U)) := fun z => h115 d bad x3 z u104
  have u9 : (¬ (w 2 = .A)) := fun z => h27 d bad z u38
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h728 d bad z x0 x1 u12 x3)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h206 d bad u28 z u126
  have u16 : (¬ (w 3 = .G)) := fun z => h614 d bad u28 z
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h78 d bad x6 u35 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h402 d bad u94 z x2 x5 x7 x4
  have u30 : (¬ (w 7 = .U)) := fun z => h107 d bad x3 z u102
  have u19 : (¬ (w 4 = .C)) := fun z => h729 d bad z u16 x2 x3 x4 x5 x6 x7
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u122 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h190 d bad u20 u39 z)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h186 d bad u20 u35 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h412 d bad z u122
  have u123 : (¬ (Compatible (w 5) (w 6))) := fun z => h445 d bad u121 z
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h446 d bad u121 z
  have u14 : (¬ (w 3 = .U)) := fun z => h91 d bad x3 z u98
  have u22 : (¬ (w 5 = .U)) := fun z => h549 d bad z u123 u124 u30 x0 u31 u27
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  exact h31 d bad u13 u22

private theorem h731 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 7 = .G)) → (Compatible (w 9) (w 21)) → (Compatible (w 11) (w 16)) → (w 1 = .A) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h730 d bad z x0 x1 x3 x4 x5 x6 x2)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h204 d bad u26 z u126
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h103 d bad x3 u26 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h208 d bad z u33 u127
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h398 d bad z u101 x1 x5 x2 x4
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z x0)
  exact h74 d bad x6 u31 u93

private theorem h732 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 9) (w 21)) → (Compatible (w 2) (w 11)) → (Compatible (w 11) (w 16)) → (Compatible (w 1) (w 12)) → (w 1 = .A) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u32 : (¬ (w 7 = .G)) := fun z => h727 d bad z x0 x1 x3 x4 x5 x6 x7 x2
  exact h731 d bad u32 x0 x2 x4 x5 x6 x7

private theorem h733 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (Compatible (w 10) (w 20)) → (¬ (Compatible (w 15) (w 19))) → (Compatible (w 11) (w 16)) → (¬ (w 15 = .C)) → (¬ (w 17 = .C)) → (¬ (w 15 = .G)) → (w 11 = .C) → (¬ (w 17 = .G)) → (¬ (Compatible (w 12) (w 17))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u1 : (¬ (w 0 = .A)) := fun z => h379 d bad z x7
  have u2 : (¬ (w 0 = .U)) := fun z => h381 d bad z x7
  have u3 : (¬ (w 0 = .C)) := fun z => h714 d bad z x7
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad u4 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h122 d bad z u43 u105
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z u4
  have u7 : (¬ (w 1 = .C)) := fun z => h58 d bad u4 z u89
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x7 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad x0 z x9
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z x5 x8)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad u70 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h340 d bad z u77 x2
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 x4 x6)
  have u143 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h272 d bad x0 u61 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h724 d bad z u143 x1 u4 x3 u88
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u10 : (¬ (w 2 = .U)) := fun z => h87 d bad u5 z u97
  have u38 : (¬ (w 9 = .U)) := fun z => h115 d bad u5 z u104
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h127 d bad u5 x0 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h27 d bad z u38
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h154 d bad u12 x7 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h225 d bad u39 u88 z)
  exact h732 d bad u131 u113 x3 u107 u5 u143 x1 u4

private theorem h736 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (Compatible (w 9) (w 21)) → (w 1 = .A) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (Compatible (w 11) (w 16)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u16 : (¬ (w 3 = .G)) := fun z => h158 d bad z x0 u114
  exact h729 d bad x0 u16 x1 x2 x3 x4 x5 x6

private theorem h737 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (¬ (w 4 = .C)) → (¬ (w 3 = .A)) → (¬ (w 3 = .C)) → (w 9 = .C) → (w 1 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z x0 x3
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z x0 x3
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad x2 z x3 x0)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 x1 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h91 d bad x5 u14 z)
  have u122 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h190 d bad u20 x4 z)
  exact h412 d bad u98 u122

private theorem h740 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (w 15 = .G) → (¬ (w 18 = .A)) → (¬ (w 18 = .G)) → (w 14 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u158 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h334 d bad x1 x0 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h365 d bad z u80 u166
  have u155 : (¬ (Compatible (w 14) (w 18))) := fun z => h473 d bad z u158
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad x2 z u75 x3)
  exact h319 d bad x4 u74 u155

private theorem h741 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (¬ (w 4 = .C)) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h385 d bad x5 z
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h711 d bad x5 z u45)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x5 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h122 d bad z u43 u105
  have u7 : (¬ (w 1 = .C)) := fun z => h58 d bad x5 z u89
  have u5 : (¬ (w 1 = .A)) := fun z => h609 d bad z x2 x3 x4 x5 u88
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u9 : (¬ (w 2 = .A)) := fun z => h88 d bad u6 z u97
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x5
  have u37 : (¬ (w 9 = .A)) := fun z => h116 d bad u6 z u104
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h225 d bad u39 u88 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h614 d bad z x0
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h70 d bad x5 u23 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z u27 u28
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z u27 u28
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h615 d bad z u28 u131 u6 x2 x3 x4 x5)
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h393 d bad u92 z u131 x4 x2 x3
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h592 d bad z u26
  have u17 : (¬ (w 4 = .A)) := fun z => h96 d bad u6 z u99
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h112 d bad u6 u33 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h718 d bad u17 x1 u14 u33 z u15 u39 u6
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  exact h150 d bad u12 u31 u112

private theorem h742 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .C)) → (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h385 d bad x4 z
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h711 d bad x4 z u45)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x4 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h122 d bad z u43 u105
  have u7 : (¬ (w 1 = .C)) := fun z => h58 d bad x4 z u89
  have u5 : (¬ (w 1 = .A)) := fun z => h609 d bad z x1 x2 x3 x4 u88
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u9 : (¬ (w 2 = .A)) := fun z => h88 d bad u6 z u97
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x4
  have u37 : (¬ (w 9 = .A)) := fun z => h116 d bad u6 z u104
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h225 d bad u39 u88 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u16 : (¬ (w 3 = .G)) := fun z => h741 d bad z x0 x1 x2 x3 x4
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 x0 z)
  have u122 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h190 d bad u20 u39 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h412 d bad z u122
  have u13 : (¬ (w 3 = .A)) := fun z => h92 d bad u6 z u98
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u26 : (¬ (w 6 = .U)) := fun z => h592 d bad u14 z
  have u31 : (¬ (w 7 = .C)) := fun z => h611 d bad z u26 u131 u6 x1 x2 x3 x4
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h615 d bad u26 z u131 u6 x1 x2 x3 x4)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h78 d bad x4 u35 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h210 d bad z u35 u127
  have u30 : (¬ (w 7 = .U)) := fun z => h619 d bad u20 z u16 u35 u15 u39 u6
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h401 d bad u94 z u131 x3 x1 x2
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  exact h108 d bad u6 u29 u102

private theorem h744 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (¬ (w 0 = .G)) → False := by
  intro x0 x1
  have u1 : (¬ (w 0 = .A)) := fun z => h379 d bad z x0
  have u2 : (¬ (w 0 = .U)) := fun z => h381 d bad z x0
  have u3 : (¬ (w 0 = .C)) := fun z => h714 d bad z x0
  exact h1 d bad u1 u2 u3 x1

private theorem h747 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (¬ (w 11 = .G)) → (¬ (w 11 = .C)) → False := by
  intro x0 x1 x2
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h265 d bad z x0 u141
  have u52 : (¬ (w 12 = .G)) := fun z => h294 d bad z u83 u148
  exact h600 d bad x2 u51 u52 x1

private theorem h748 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .A) → (w 1 = .C) → (Compatible (w 9) (w 21)) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 16)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x1 z u97
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x1 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u93 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h72 d bad x6 x0 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h647 d bad x0 z u10 x1)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h398 d bad u93 z x2 x4 x5 x3
  exact h105 d bad x1 u28 u101

private theorem h749 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 7 = .C)) → (¬ (w 7 = .G)) → (¬ (w 7 = .A)) → (w 2 = .U) → (w 1 = .C) → (w 4 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h173 d bad x5 z u118
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d bad z u24
  have u16 : (¬ (w 3 = .G)) := fun z => h158 d bad z x5 u114
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z x3
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad u14 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad x2 z x0 x1)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h689 d bad x1 x2 x0 z u17 x3 x4)
  have u124 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h195 d bad u21 u30 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u121 : (¬ (Compatible (w 4) (w 8))) := fun z => h446 d bad z u124
  exact h185 d bad x5 u36 u121

private theorem h750 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .C) → (¬ (w 6 = .U)) → (¬ (w 6 = .A)) → False := by
  intro x0 x1 x2
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h206 d bad z x0 u126
  have u36 : (¬ (w 8 = .G)) := fun z => h209 d bad x0 z u127
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad x2 x1 z u28)
  exact h37 d bad u27 u36

private theorem h751 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 4 = .C) → (Compatible (w 9) (w 21)) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 16)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h173 d bad x1 z u118
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d bad z u24
  have u16 : (¬ (w 3 = .G)) := fun z => h158 d bad z x1 u114
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x0 z u97
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x0 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z u10
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u26 : (¬ (w 6 = .U)) := fun z => h592 d bad u14 z
  have u29 : (¬ (w 7 = .A)) := fun z => h748 d bad z x0 x2 x3 x4 x5 x6
  have u31 : (¬ (w 7 = .C)) := fun z => h750 d bad z u26 u25
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h749 d bad u31 z u29 u10 x0 x1)
  have u27 : (¬ (w 6 = .C)) := fun z => h205 d bad z u32 u126
  have u35 : (¬ (w 8 = .C)) := fun z => h210 d bad u32 z u127
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 u27 z)
  exact h38 d bad u28 u35

private theorem h752 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (Compatible (w 9) (w 21)) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (¬ (w 1 = .A)) → (Compatible (w 11) (w 16)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x6 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h120 d bad z u41 u105
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u16 : (¬ (w 3 = .G)) := fun z => h158 d bad z x0 u114
  have u24 : (¬ (w 5 = .G)) := fun z => h173 d bad x0 z u118
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d bad z u24
  have u7 : (¬ (w 1 = .C)) := fun z => h751 d bad z x0 x1 x2 x3 x5 x6
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad x4 u6 u7 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h90 d bad u8 z u97
  have u39 : (¬ (w 9 = .C)) := fun z => h118 d bad u8 z u104
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h98 d bad u8 x0 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u109 : (¬ (Compatible (w 2) (w 3))) := fun z => h414 d bad u99 z
  have u92 : (¬ (Compatible (w 0) (w 5))) := fun z => h394 d bad z u99 x1 x3 x5 x2
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u13 : (¬ (w 3 = .A)) := fun z => h136 d bad u10 z u109
  have u21 : (¬ (w 5 = .A)) := fun z => h68 d bad x6 z u92
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  exact h32 d bad u14 u21

private theorem h753 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .G) → (¬ (w 4 = .A)) → (¬ (w 6 = .A)) → (¬ (w 3 = .A)) → (w 9 = .A) → (w 1 = .G) → (¬ (w 4 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h205 d bad z x0 u126
  exact h671 d bad x0 u27 x6 x2 x3 x4 x5 x1

private theorem h754 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (w 3 = .U) → (w 2 = .U) → (w 1 = .G) → (¬ (w 4 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  have u17 : (¬ (w 4 = .A)) := fun z => h156 d bad x1 z u114
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad x1 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h172 d bad z u21 u118
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 x4 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h174 d bad u20 z u118
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d bad z u23
  have u15 : (¬ (w 3 = .C)) := fun z => h157 d bad z u20 u114
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z x2
  have u26 : (¬ (w 6 = .U)) := fun z => h592 d bad x1 z
  have u31 : (¬ (w 7 = .C)) := fun z => h750 d bad z u26 u25
  have u29 : (¬ (w 7 = .A)) := fun z => h670 d bad z x0 x2 x3
  exact h688 d bad u15 u29 u31 x0 x4 u16 u17 x2

private theorem h755 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 1 = .G) → (¬ (w 4 = .C)) → (Compatible (w 9) (w 21)) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 16)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x7
  have u11 : (¬ (w 2 = .C)) := fun z => h90 d bad x1 z u97
  have u39 : (¬ (w 9 = .C)) := fun z => h118 d bad x1 z u104
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z u10
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h156 d bad x0 z u114
  have u26 : (¬ (w 6 = .U)) := fun z => h592 d bad x0 z
  have u31 : (¬ (w 7 = .C)) := fun z => h750 d bad z u26 u25
  have u32 : (¬ (w 7 = .G)) := fun z => h753 d bad z u17 u25 u13 u37 x1 x2
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h754 d bad z x0 u10 x1 x2)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h106 d bad x1 u27 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h398 d bad z u101 x3 x5 x6 x4
  have u30 : (¬ (w 7 = .U)) := fun z => h212 d bad z u37 u128
  have u29 : (¬ (w 7 = .A)) := fun z => h72 d bad x7 z u93
  exact h8 d bad u29 u30 u31 u32

private theorem h756 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 1 = .G) → (Compatible (w 9) (w 21)) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 16)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u11 : (¬ (w 2 = .C)) := fun z => h90 d bad x1 z u97
  have u39 : (¬ (w 9 = .C)) := fun z => h118 d bad x1 z u104
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h106 d bad x1 x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h205 d bad x0 z u126
  have u31 : (¬ (w 7 = .C)) := fun z => h209 d bad z u36 u127
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h398 d bad z u101 x2 x4 x5 x3
  have u30 : (¬ (w 7 = .U)) := fun z => h212 d bad z u37 u128
  have u29 : (¬ (w 7 = .A)) := fun z => h72 d bad x6 z u93
  exact h8 d bad u29 u30 u31 u32

private theorem h757 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .U) → (w 1 = .G) → (¬ (w 4 = .C)) → (Compatible (w 9) (w 21)) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 16)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h756 d bad z x1 x3 x4 x5 x6 x7
  have u14 : (¬ (w 3 = .U)) := fun z => h755 d bad z x1 x2 x3 x4 x5 x6 x7
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x7
  have u11 : (¬ (w 2 = .C)) := fun z => h90 d bad x1 z u97
  have u39 : (¬ (w 9 = .C)) := fun z => h118 d bad x1 z u104
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h590 d bad x0 u27 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h672 d bad x0 u27 x2 u13 u37 x1 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h614 d bad u28 z
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h64 d bad x7 u17 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h390 d bad u91 z x3 x5 x6 x4
  exact h94 d bad x1 u15 u98

private theorem h758 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (¬ (w 3 = .U)) → (w 1 = .G) → (Compatible (w 9) (w 21)) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 16)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x7
  have u11 : (¬ (w 2 = .C)) := fun z => h90 d bad x2 z u97
  have u39 : (¬ (w 9 = .C)) := fun z => h118 d bad x2 z u104
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h64 d bad x7 x0 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h140 d bad u10 x0 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h390 d bad u91 z x3 x5 x6 x4
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u15 : (¬ (w 3 = .C)) := fun z => h94 d bad x2 z u98
  have u23 : (¬ (w 5 = .C)) := fun z => h102 d bad x2 z u100
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 x1 u15 z)
  exact h34 d bad u16 u23

private theorem h759 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (¬ (w 4 = .C)) → (Compatible (w 9) (w 21)) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 16)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u11 : (¬ (w 2 = .C)) := fun z => h90 d bad x0 z u97
  have u39 : (¬ (w 9 = .C)) := fun z => h118 d bad x0 z u104
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z u10
  have u14 : (¬ (w 3 = .U)) := fun z => h755 d bad z x0 x1 x2 x3 x4 x5 x6
  have u27 : (¬ (w 6 = .C)) := fun z => h756 d bad z x0 x2 x3 x4 x5 x6
  have u29 : (¬ (w 7 = .A)) := fun z => h670 d bad z u27 u10 x0
  have u30 : (¬ (w 7 = .U)) := fun z => h757 d bad z x0 x1 x2 x3 x4 x5 x6
  have u17 : (¬ (w 4 = .A)) := fun z => h758 d bad z u14 x0 x2 x3 x4 x5 x6
  have u32 : (¬ (w 7 = .G)) := fun z => h753 d bad z u17 u25 u13 u37 x0 x1
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h110 d bad x0 u31 z)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h750 d bad u31 z u25)
  have u94 : (¬ (Compatible (w 0) (w 8))) := fun z => h402 d bad z u102 x2 x4 x5 x3
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  exact h76 d bad x6 u33 u94

private theorem h760 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .A)) → (¬ (w 7 = .G)) → (¬ (w 6 = .C)) → (w 2 = .U) → (¬ (w 7 = .A)) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h654 d bad x2 x1 z x3 x5 x0)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h689 d bad x1 x4 z x2 x0 x3 x5)
  exact h206 d bad u28 u31 u126

private theorem h761 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (w 1 = .C) → (Compatible (w 9) (w 21)) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 16)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x1 z u97
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x1 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h64 d bad x6 x0 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h140 d bad u10 x0 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h390 d bad u91 z x2 x4 x5 x3
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u16 : (¬ (w 3 = .G)) := fun z => h93 d bad x1 z u98
  have u24 : (¬ (w 5 = .G)) := fun z => h101 d bad x1 z u100
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d bad z u24
  have u14 : (¬ (w 3 = .U)) := fun z => h156 d bad z x0 u114
  exact h4 d bad u13 u14 u15 u16

private theorem h762 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (w 1 = .C) → (Compatible (w 9) (w 21)) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 16)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u17 : (¬ (w 4 = .A)) := fun z => h761 d bad z x1 x2 x3 x4 x5 x6
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x1 z u97
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x1 z u104
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z u10
  have u29 : (¬ (w 7 = .A)) := fun z => h748 d bad z x1 x2 x3 x4 x5 x6
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h760 d bad u17 z x0 u10 u29 x1)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h109 d bad x1 u32 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h210 d bad u32 z u127
  have u94 : (¬ (Compatible (w 0) (w 8))) := fun z => h402 d bad z u102 x2 x4 x5 x3
  have u28 : (¬ (w 6 = .G)) := fun z => h38 d bad z u35
  have u33 : (¬ (w 8 = .A)) := fun z => h76 d bad x6 z u94
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x0 u28)
  exact h36 d bad u26 u33

private theorem h763 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 9) (w 21)) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (¬ (w 1 = .A)) → (Compatible (w 11) (w 16)) → (w 11 = .A) → (w 12 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h693 d bad x5 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad u2 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h120 d bad z u41 u105
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z u2
  have u19 : (¬ (w 4 = .C)) := fun z => h752 d bad z x0 x1 x2 x3 x4 u2
  have u8 : (¬ (w 1 = .G)) := fun z => h759 d bad z u19 x0 x1 x2 x4 u2
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad x3 u6 z u8)
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad u7 z u97
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad u7 z u104
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h129 d bad u7 x6 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h152 d bad u10 x5 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h761 d bad z u7 x0 x1 x2 x4 u2
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h762 d bad z u7 x0 x1 x2 x4 u2)
  exact h687 d bad u27 u19 u17 u107 u113 u10 u7 u41

private theorem h764 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (¬ (w 2 = .U)) → (¬ (w 2 = .A)) → False := by
  intro x0 x1 x2
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h89 d bad x0 z u97
  have u40 : (¬ (w 9 = .G)) := fun z => h117 d bad x0 z u104
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad x2 x1 z u12)
  exact h29 d bad u11 u40

private theorem h766 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (¬ (w 1 = .A)) → (Compatible (w 11) (w 16)) → (w 0 = .U) → (w 21 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x5
  have u11 : (¬ (w 2 = .C)) := fun z => h90 d bad x0 z u97
  have u39 : (¬ (w 9 = .C)) := fun z => h118 d bad x0 z u104
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 x6 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h752 d bad z u131 x1 x2 x3 x4 x5
  exact h759 d bad x0 u19 u131 x1 x2 x4 x5

private theorem h768 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 11) (w 16)) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .U) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h58 d bad z x4 u89
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x3 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x3
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x4 z u9)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u44 : (¬ (w 10 = .G)) := fun z => h121 d bad x4 z u105
  have u3 : (¬ (w 0 = .C)) := fun z => h25 d bad z u44
  have u5 : (¬ (w 1 = .A)) := fun z => h486 d bad z u4 u3
  have u19 : (¬ (w 4 = .C)) := fun z => h752 d bad z u131 x1 x2 u5 x0 x3
  have u17 : (¬ (w 4 = .A)) := fun z => h761 d bad z x4 u131 x1 x2 x0 x3
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h762 d bad z x4 u131 x1 x2 x0 x3)
  have u16 : (¬ (w 3 = .G)) := fun z => h686 d bad z u17 u37 x4
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad u27 z
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad u14 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h68 d bad x3 u21 z)
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h97 d bad x4 u20 z)
  exact h394 d bad u92 u99 u131 x2 x0 x1

private theorem h769 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (¬ (w 14 = .U)) → (¬ (w 14 = .A)) → False := by
  intro x0 x1 x2
  have u154 : (¬ (Compatible (w 14) (w 15))) := fun z => h472 d bad z
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  have u59 : (¬ (w 14 = .C)) := fun z => h317 d bad z x0 u154
  have u67 : (¬ (w 16 = .C)) := fun z => h330 d bad x0 z u157
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad x2 x1 u59 z)
  exact h50 d bad u60 u67

private theorem h770 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 17 = .G)) → (¬ (w 15 = .U)) → (¬ (Compatible (w 12) (w 14))) → (w 14 = .C) → (¬ (w 14 = .G)) → (¬ (w 15 = .G)) → (¬ (w 17 = .U)) → (¬ (w 14 = .U)) → (¬ (w 13 = .C)) → (Compatible (w 1) (w 4)) → (Compatible (w 0) (w 5)) → (¬ (Compatible (w 13) (w 14))) → (Compatible (w 10) (w 20)) → (Compatible (w 9) (w 21)) → (w 11 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13 x14
  have u71 : (¬ (w 17 = .C)) := fun z => h517 d bad z x3
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z x6 u71 x0)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h490 d bad u78 x5 x4 x1 x7 z
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h259 d bad x14 u78 z)
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h537 d bad x3 x0 x8 u163 x11 x2 z)
  exact h396 d bad x10 x9 x13 x12 u140 u146

private theorem h771 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (w 20 = .U) → (Compatible (w 1) (w 4)) → (Compatible (w 0) (w 5)) → (w 12 = .C) → (Compatible (w 10) (w 20)) → (Compatible (w 9) (w 21)) → (w 11 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u165 : (¬ (Compatible (w 17) (w 18))) := fun z => h483 d bad z
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad x4 x0 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h362 d bad x0 z u165
  have u76 : (¬ (w 18 = .G)) := fun z => h366 d bad z u79 u166
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  have u139 : (¬ (Compatible (w 11) (w 18))) := fun z => h395 d bad x3 x2 x6 x5 z u145
  have u73 : (¬ (w 18 = .A)) := fun z => h367 d bad z x1 u167
  have u74 : (¬ (w 18 = .U)) := fun z => h255 d bad x7 z u139
  exact h19 d bad u73 u74 u75 u76

private theorem h772 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .G)) → (¬ (w 17 = .U)) → (w 13 = .A) → (Compatible (w 1) (w 4)) → (Compatible (w 0) (w 5)) → (w 12 = .C) → (¬ (w 4 = .A)) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .U) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h58 d bad z x10 u89
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x9 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x9 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x9
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x10 z u9)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad x2 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h771 d bad z u82 x3 x4 x5 x8 u131 u45
  have u138 : (¬ (Compatible (w 11) (w 16))) := fun z => h768 d bad z x7 x8 x9 x10
  have u66 : (¬ (w 16 = .U)) := fun z => h251 d bad u45 z u138
  have u57 : (¬ (w 14 = .A)) := fun z => h47 d bad z u66
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h454 d bad x7 z
  have u58 : (¬ (w 14 = .U)) := fun z => h299 d bad x2 z u150
  have u64 : (¬ (w 15 = .G)) := fun z => h769 d bad z u58 u57
  have u84 : (¬ (w 20 = .G)) := fun z => h293 d bad x5 z u148
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x9
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z x0)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad u59 z)
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h277 d bad x5 u68 z)
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h659 d bad z x10 x6 u46 x2 u56 u64 u68 u55
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h770 d bad u72 z u142 u59 x0 u64 x1 u58 u55 x3 x4 u150 x8 u131 u45)
  exact h303 d bad x2 u62 u151

private theorem h773 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .A)) → (w 6 = .C) → (¬ (w 4 = .C)) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (¬ (w 13 = .U)) → (w 0 = .U) → (w 1 = .C) → (¬ (Compatible (w 19) (w 20))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad x1 z
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x7 z u9)
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u4 : (¬ (w 0 = .G)) := fun z => h58 d bad z x7 u89
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x6 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h152 d bad u10 u45 z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x6
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x6 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h686 d bad z x0 u37 x7
  have u107 : (¬ (Compatible (w 1) (w 12))) := fun z => h687 d bad x1 x2 x0 z u113 u10 x7 u41
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u52 : (¬ (w 12 = .G)) := fun z => h129 d bad x7 z u107
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad u14 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad x0 u18 x2 z)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h68 d bad x6 u21 z)
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h97 d bad x7 u20 z)
  have u84 : (¬ (w 20 = .G)) := fun z => h293 d bad u51 z u148
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z x5 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u77 : (¬ (w 19 = .A)) := fun z => h371 d bad z u82 x8
  have u70 : (¬ (w 17 = .U)) := fun z => h52 d bad z u77
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h772 d bad z u70 u53 u99 u92 u51 x0 x3 x4 x6 x7)
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h269 d bad u51 u60 z)
  exact h685 d bad u142 x7 u82 x6 u60

private theorem h774 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .C) → (Compatible (w 1) (w 4)) → (Compatible (w 0) (w 5)) → (w 12 = .G) → (¬ (w 17 = .G)) → (¬ (w 17 = .U)) → (Compatible (w 10) (w 20)) → (Compatible (w 9) (w 21)) → (w 11 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h286 d bad x3 x0 z)
  have u80 : (¬ (w 19 = .G)) := fun z => h365 d bad x0 z u166
  have u140 : (¬ (Compatible (w 11) (w 19))) := fun z => h396 d bad x2 x1 x7 x6 z u146
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u78 : (¬ (w 19 = .U)) := fun z => h259 d bad x8 z u140
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z x5 u71 x4)
  exact h51 d bad u69 u78

private theorem h775 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .U) → (w 16 = .G) → (w 15 = .A) → (¬ (w 17 = .G)) → (¬ (w 17 = .U)) → False := by
  intro x0 x1 x2 x3 x4
  have u165 : (¬ (Compatible (w 17) (w 18))) := fun z => h483 d bad z
  have u159 : (Compatible (w 15) (w 18)) := Classical.byContradiction (fun z => h335 d bad x2 x0 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h359 d bad z x0 u165
  have u162 : (¬ (Compatible (w 16) (w 17))) := fun z => h480 d bad u159 z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 x4 z x3)
  exact h350 d bad x1 u71 u162

private theorem h776 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .A) → (w 12 = .G) → (¬ (w 17 = .G)) → (¬ (w 17 = .U)) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  have u78 : (¬ (w 19 = .U)) := fun z => h363 d bad x0 z u166
  have u167 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h367 d bad x0 x4 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h51 d bad z u78
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h458 d bad z u167
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 x3 z x2)
  exact h282 d bad x1 u71 u145

private theorem h777 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .G) → (w 15 = .A) → (¬ (w 17 = .G)) → (w 16 = .C) → (¬ (w 17 = .U)) → False := by
  intro x0 x1 x2 x3 x4
  have u165 : (¬ (Compatible (w 17) (w 18))) := fun z => h483 d bad z
  have u71 : (¬ (w 17 = .C)) := fun z => h361 d bad z x0 u165
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h353 d bad x3 x0 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z x4 u71 x2)
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z u163
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  exact h339 d bad x1 u78 u160

private theorem h778 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 4)) → (Compatible (w 0) (w 5)) → (¬ (w 18 = .G)) → (¬ (w 18 = .A)) → (w 12 = .G) → (¬ (w 17 = .G)) → (¬ (w 17 = .U)) → (Compatible (w 10) (w 20)) → (Compatible (w 9) (w 21)) → (w 11 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u165 : (¬ (Compatible (w 17) (w 18))) := fun z => h483 d bad z
  have u75 : (¬ (w 18 = .C)) := fun z => h774 d bad z x0 x1 x4 x5 x6 x7 x8 x9
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad x3 z u75 x2)
  have u69 : (¬ (w 17 = .A)) := fun z => h359 d bad z u74 u165
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h255 d bad x9 u74 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 x6 z x5)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h395 d bad x1 x0 x8 x7 u139 z
  exact h282 d bad x4 u71 u145

private theorem h779 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .A) → (w 1 = .U) → False := by
  intro x0 x1
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  exact h55 d bad x0 x1 u89

private theorem h780 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → (w 1 = .A) → False := by
  intro x0 x1
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  exact h56 d bad x0 x1 u89

private theorem h781 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (w 1 = .G) → False := by
  intro x0 x1
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  exact h57 d bad x0 x1 u89

private theorem h782 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (w 1 = .C) → False := by
  intro x0 x1
  have u89 : (¬ (Compatible (w 0) (w 1))) := fun z => h387 d bad z
  exact h58 d bad x0 x1 u89

private theorem h783 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 2 = .U) → False := by
  intro x0 x1
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  exact h87 d bad x0 x1 u97

private theorem h784 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 2 = .A) → False := by
  intro x0 x1
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  exact h88 d bad x0 x1 u97

private theorem h785 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 2 = .G) → False := by
  intro x0 x1
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  exact h89 d bad x0 x1 u97

private theorem h786 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 2 = .C) → False := by
  intro x0 x1
  have u97 : (¬ (Compatible (w 1) (w 2))) := fun z => h411 d bad z
  exact h90 d bad x0 x1 u97

private theorem h787 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (w 9 = .U) → False := by
  intro x0 x1
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  exact h115 d bad x0 x1 u104

private theorem h788 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 9 = .A) → False := by
  intro x0 x1
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  exact h116 d bad x0 x1 u104

private theorem h789 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 9 = .G) → False := by
  intro x0 x1
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  exact h117 d bad x0 x1 u104

private theorem h790 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 9 = .C) → False := by
  intro x0 x1
  have u104 : (¬ (Compatible (w 1) (w 9))) := fun z => h424 d bad z
  exact h118 d bad x0 x1 u104

private theorem h792 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (w 10 = .A) → False := by
  intro x0 x1
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  exact h120 d bad x0 x1 u105

private theorem h793 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 10 = .G) → False := by
  intro x0 x1
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  exact h121 d bad x0 x1 u105

private theorem h794 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 10 = .C) → False := by
  intro x0 x1
  have u105 : (¬ (Compatible (w 1) (w 10))) := fun z => h425 d bad z
  exact h122 d bad x0 x1 u105

private theorem h795 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (w 4 = .U) → False := by
  intro x0 x1
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  exact h155 d bad x0 x1 u114

private theorem h796 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (w 4 = .A) → False := by
  intro x0 x1
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  exact h156 d bad x0 x1 u114

private theorem h797 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 4 = .G) → False := by
  intro x0 x1
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  exact h157 d bad x0 x1 u114

private theorem h798 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (w 4 = .C) → False := by
  intro x0 x1
  have u114 : (¬ (Compatible (w 3) (w 4))) := fun z => h436 d bad z
  exact h158 d bad x0 x1 u114

private theorem h799 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (w 5 = .U) → False := by
  intro x0 x1
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  exact h171 d bad x0 x1 u118

private theorem h800 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .U) → (w 5 = .A) → False := by
  intro x0 x1
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  exact h172 d bad x0 x1 u118

private theorem h801 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (w 5 = .G) → False := by
  intro x0 x1
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  exact h173 d bad x0 x1 u118

private theorem h802 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .G) → (w 5 = .C) → False := by
  intro x0 x1
  have u118 : (¬ (Compatible (w 4) (w 5))) := fun z => h443 d bad z
  exact h174 d bad x0 x1 u118

private theorem h803 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .A) → (w 7 = .U) → False := by
  intro x0 x1
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  exact h203 d bad x0 x1 u126

private theorem h804 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .U) → (w 7 = .A) → False := by
  intro x0 x1
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  exact h204 d bad x0 x1 u126

private theorem h805 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 7 = .G) → False := by
  intro x0 x1
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  exact h205 d bad x0 x1 u126

private theorem h806 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (w 7 = .C) → False := by
  intro x0 x1
  have u126 : (¬ (Compatible (w 6) (w 7))) := fun z => h447 d bad z
  exact h206 d bad x0 x1 u126

private theorem h807 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .A) → (w 8 = .U) → False := by
  intro x0 x1
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  exact h207 d bad x0 x1 u127

private theorem h808 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .U) → (w 8 = .A) → False := by
  intro x0 x1
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  exact h208 d bad x0 x1 u127

private theorem h809 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .C) → (w 8 = .G) → False := by
  intro x0 x1
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  exact h209 d bad x0 x1 u127

private theorem h810 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .G) → (w 8 = .C) → False := by
  intro x0 x1
  have u127 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  exact h210 d bad x0 x1 u127

private theorem h812 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .U) → (w 12 = .A) → False := by
  intro x0 x1
  have u135 : (¬ (Compatible (w 11) (w 12))) := fun z => h449 d bad z
  exact h240 d bad x0 x1 u135

private theorem h813 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (w 12 = .G) → False := by
  intro x0 x1
  have u135 : (¬ (Compatible (w 11) (w 12))) := fun z => h449 d bad z
  exact h241 d bad x0 x1 u135

private theorem h814 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (w 12 = .C) → False := by
  intro x0 x1
  have u135 : (¬ (Compatible (w 11) (w 12))) := fun z => h449 d bad z
  exact h242 d bad x0 x1 u135

private theorem h815 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 13 = .U) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  exact h263 d bad x0 x1 u141

private theorem h816 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 13 = .A) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  exact h264 d bad x0 x1 u141

private theorem h817 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 13 = .G) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  exact h265 d bad x0 x1 u141

private theorem h818 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 13 = .C) → False := by
  intro x0 x1
  have u141 : (¬ (Compatible (w 12) (w 13))) := fun z => h451 d bad z
  exact h266 d bad x0 x1 u141

private theorem h820 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 20 = .A) → False := by
  intro x0 x1
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  exact h292 d bad x0 x1 u148

private theorem h821 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 20 = .G) → False := by
  intro x0 x1
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  exact h293 d bad x0 x1 u148

private theorem h822 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 20 = .C) → False := by
  intro x0 x1
  have u148 : (¬ (Compatible (w 12) (w 20))) := fun z => h464 d bad z
  exact h294 d bad x0 x1 u148

private theorem h824 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (w 21 = .A) → False := by
  intro x0 x1
  have u149 : (¬ (Compatible (w 12) (w 21))) := fun z => h465 d bad z
  exact h296 d bad x0 x1 u149

private theorem h825 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 21 = .G) → False := by
  intro x0 x1
  have u149 : (¬ (Compatible (w 12) (w 21))) := fun z => h465 d bad z
  exact h297 d bad x0 x1 u149

private theorem h826 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 21 = .C) → False := by
  intro x0 x1
  have u149 : (¬ (Compatible (w 12) (w 21))) := fun z => h465 d bad z
  exact h298 d bad x0 x1 u149

private theorem h827 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (w 15 = .U) → False := by
  intro x0 x1
  have u154 : (¬ (Compatible (w 14) (w 15))) := fun z => h472 d bad z
  exact h315 d bad x0 x1 u154

private theorem h828 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 15 = .A) → False := by
  intro x0 x1
  have u154 : (¬ (Compatible (w 14) (w 15))) := fun z => h472 d bad z
  exact h316 d bad x0 x1 u154

private theorem h830 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 15 = .C) → False := by
  intro x0 x1
  have u154 : (¬ (Compatible (w 14) (w 15))) := fun z => h472 d bad z
  exact h318 d bad x0 x1 u154

private theorem h831 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .A) → (w 16 = .U) → False := by
  intro x0 x1
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  exact h327 d bad x0 x1 u157

private theorem h833 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .C) → (w 16 = .G) → False := by
  intro x0 x1
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  exact h329 d bad x0 x1 u157

private theorem h834 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 16 = .C) → False := by
  intro x0 x1
  have u157 : (¬ (Compatible (w 15) (w 16))) := fun z => h479 d bad z
  exact h330 d bad x0 x1 u157

private theorem h835 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .A) → (w 18 = .U) → False := by
  intro x0 x1
  have u165 : (¬ (Compatible (w 17) (w 18))) := fun z => h483 d bad z
  exact h359 d bad x0 x1 u165

private theorem h837 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (w 18 = .G) → False := by
  intro x0 x1
  have u165 : (¬ (Compatible (w 17) (w 18))) := fun z => h483 d bad z
  exact h361 d bad x0 x1 u165

private theorem h838 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (w 18 = .C) → False := by
  intro x0 x1
  have u165 : (¬ (Compatible (w 17) (w 18))) := fun z => h483 d bad z
  exact h362 d bad x0 x1 u165

private theorem h839 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .A) → (w 19 = .U) → False := by
  intro x0 x1
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  exact h363 d bad x0 x1 u166

private theorem h840 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .U) → (w 19 = .A) → False := by
  intro x0 x1
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  exact h364 d bad x0 x1 u166

private theorem h841 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .C) → (w 19 = .G) → False := by
  intro x0 x1
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  exact h365 d bad x0 x1 u166

private theorem h842 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .G) → (w 19 = .C) → False := by
  intro x0 x1
  have u166 : (¬ (Compatible (w 18) (w 19))) := fun z => h484 d bad z
  exact h366 d bad x0 x1 u166

private theorem h843 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .U) → (w 12 = .G) → (¬ (w 17 = .G)) → (¬ (w 17 = .U)) → (Compatible (w 1) (w 3)) → (Compatible (w 0) (w 4)) → (Compatible (w 10) (w 20)) → (Compatible (w 9) (w 21)) → (w 11 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u69 : (¬ (w 17 = .A)) := fun z => h835 d bad z x0
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h255 d bad x8 x0 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 x3 z x2)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h391 d bad x5 x4 x7 x6 u139 z
  exact h282 d bad x1 u71 u145

private theorem h844 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (¬ (w 17 = .U)) → (¬ (w 15 = .G)) → (w 13 = .A) → (Compatible (w 1) (w 3)) → (Compatible (w 0) (w 4)) → (Compatible (w 10) (w 20)) → (w 0 = .U) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad x3 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h782 d bad z x8
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x7 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x7 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x7
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x8 z u9)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad x0 z
  have u72 : (¬ (w 17 = .G)) := fun z => h690 d bad z x0
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h685 d bad z x8 u82 x7 x0
  have u51 : (¬ (w 12 = .C)) := fun z => h269 d bad z x0 u142
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h600 d bad u47 u51 z u48)
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h278 d bad u52 u67 z)
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  have u62 : (¬ (w 15 = .U)) := fun z => h303 d bad x3 z u151
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 x2)
  have u73 : (¬ (w 18 = .A)) := fun z => h776 d bad z u52 u72 x1 u82
  have u76 : (¬ (w 18 = .G)) := fun z => h777 d bad z u61 u72 u67 x1
  have u74 : (¬ (w 18 = .U)) := fun z => h843 d bad z u52 u72 x1 x4 x5 x6 u131 u45
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h19 d bad u73 u74 z u76)
  have u80 : (¬ (w 19 = .G)) := fun z => h841 d bad u75 z
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h286 d bad u52 u75 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u140 : (¬ (Compatible (w 11) (w 19))) := fun z => h392 d bad x5 x4 u131 x6 z u146
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z x1 u71 u72)
  have u78 : (¬ (w 19 = .U)) := fun z => h259 d bad u45 z u140
  exact h51 d bad u69 u78

private theorem h845 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 18 = .G)) → (¬ (Compatible (w 12) (w 18))) → (¬ (w 18 = .U)) → (w 19 = .U) → (¬ (w 17 = .G)) → (w 14 = .C) → (¬ (w 14 = .G)) → (¬ (w 15 = .G)) → (¬ (w 14 = .U)) → (w 13 = .A) → (¬ (w 11 = .G)) → (¬ (w 11 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u73 : (¬ (w 18 = .A)) := fun z => h839 d bad z x3
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad x5 z)
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h519 d bad x5 x0 x4 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h19 d bad u73 x2 z x0)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h490 d bad x3 x7 x6 z x8 u163)
  have u52 : (¬ (w 12 = .G)) := fun z => h286 d bad z u75 x1
  have u151 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h303 d bad x9 u62 z)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad x11 z u52 x10)
  have u144 : (¬ (Compatible (w 12) (w 16))) := fun z => h457 d bad z u151
  exact h277 d bad u51 u68 u144

private theorem h846 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 17 = .G)) → (w 14 = .C) → (¬ (w 14 = .G)) → (¬ (w 17 = .U)) → (¬ (w 15 = .G)) → (¬ (w 14 = .U)) → (w 13 = .A) → (Compatible (w 1) (w 3)) → (Compatible (w 0) (w 4)) → (Compatible (w 10) (w 20)) → (Compatible (w 9) (w 21)) → (w 11 = .A) → (¬ (w 11 = .G)) → (¬ (w 11 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad x1 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h833 d bad z u68
  have u71 : (¬ (w 17 = .C)) := fun z => h517 d bad z x1
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad x6 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z x3 u71 x0)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u74 : (¬ (w 18 = .U)) := fun z => h835 d bad u69 z
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h259 d bad x11 u78 z)
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h392 d bad x8 x7 x10 x9 u140 z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h845 d bad z u146 u74 u78 x0 x1 x2 x4 x5 x6 x12 x13)
  have u51 : (¬ (w 12 = .C)) := fun z => h285 d bad z u76 u146
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h321 d bad x1 u76 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h600 d bad x13 u51 z x12)
  have u158 : (¬ (Compatible (w 15) (w 17))) := fun z => h473 d bad u155 z
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h270 d bad u52 x1 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h332 d bad z u69 u158
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 x4)
  exact h343 d bad u61 u82 u161

private theorem h847 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 14)) → (¬ (w 15 = .C)) → (¬ (w 15 = .G)) → (w 20 = .U) → (Compatible (w 10) (w 20)) → (w 0 = .U) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u4 : (¬ (w 0 = .G)) := fun z => h782 d bad z x6
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x5 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad x0 z
  have u137 : (¬ (Compatible (w 11) (w 15))) := fun z => h684 d bad z x0 x6 x4 x5
  have u61 : (¬ (w 15 = .A)) := fun z => h343 d bad z x3 u161
  have u62 : (¬ (w 15 = .U)) := fun z => h247 d bad u45 z u137
  exact h16 d bad u61 u62 x1 x2

private theorem h848 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (Compatible (w 1) (w 3)) → (Compatible (w 0) (w 4)) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 0 = .U) → (w 1 = .C) → (¬ (Compatible (w 19) (w 20))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u4 : (¬ (w 0 = .G)) := fun z => h782 d bad z x6
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x5 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u138 : (¬ (Compatible (w 11) (w 16))) := fun z => h768 d bad z x3 x4 x5 x6
  have u66 : (¬ (w 16 = .U)) := fun z => h251 d bad u45 z u138
  have u57 : (¬ (w 14 = .A)) := fun z => h47 d bad z u66
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h454 d bad x3 z
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x5
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x6 z u9)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad x0 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h299 d bad x0 z u150
  have u77 : (¬ (w 19 = .A)) := fun z => h371 d bad z u82 x7
  have u64 : (¬ (w 15 = .G)) := fun z => h769 d bad z u58 u57
  have u70 : (¬ (w 17 = .U)) := fun z => h52 d bad z u77
  have u60 : (¬ (w 14 = .G)) := fun z => h844 d bad z u70 u64 x0 x1 x2 x4 x5 x6
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad u59 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h833 d bad z u68
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h846 d bad z u59 u60 u70 u64 u58 x0 x1 x2 x4 u131 u45 u48 u47)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad u72 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h838 d bad u72 z
  have u76 : (¬ (w 18 = .G)) := fun z => h842 d bad z u79
  have u84 : (¬ (w 20 = .G)) := fun z => h373 d bad u79 z x7
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h847 d bad z u63 u64 u82 x4 x5 x6
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h533 d bad u59 z u55 u150 u142)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad u51 u72 z)
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  have u139 : (¬ (Compatible (w 11) (w 18))) := fun z => h391 d bad x2 x1 u131 x4 z u145
  have u73 : (¬ (w 18 = .A)) := fun z => h367 d bad z u82 u167
  have u74 : (¬ (w 18 = .U)) := fun z => h255 d bad u45 z u139
  exact h19 d bad u73 u74 u75 u76

private theorem h849 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (¬ (w 11 = .G)) → (¬ (w 11 = .C)) → False := by
  intro x0 x1 x2
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h818 d bad z x0
  have u51 : (¬ (w 12 = .C)) := fun z => h821 d bad z u84
  exact h600 d bad x2 u51 u52 x1

private theorem h850 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 16 = .C)) → (¬ (w 12 = .C)) → (¬ (w 16 = .A)) → (¬ (w 14 = .U)) → (¬ (w 16 = .U)) → (¬ (Compatible (w 13) (w 14))) → (Compatible (w 10) (w 20)) → (w 20 = .U) → (w 0 = .U) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u57 : (¬ (w 14 = .A)) := fun z => h47 d bad z x4
  have u64 : (¬ (w 15 = .G)) := fun z => h769 d bad z x3 u57
  have u4 : (¬ (w 0 = .G)) := fun z => h782 d bad z x9
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x8 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u60 : (¬ (w 14 = .G)) := fun z => h50 d bad z x0
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad x2 x4 x0 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 x3 z u60)
  have u63 : (¬ (w 15 = .C)) := fun z => h833 d bad z u68
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h533 d bad u59 x1 u55 x5 z)
  exact h847 d bad u142 u63 u64 x7 x6 x8 x9

private theorem h851 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 16 = .G) → (¬ (w 18 = .G)) → (w 15 = .A) → (¬ (w 18 = .A)) → (¬ (w 17 = .G)) → (¬ (w 17 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u74 : (¬ (w 18 = .U)) := fun z => h775 d bad z x0 x2 x4 x5
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h19 d bad x3 u74 z x1)
  have u80 : (¬ (w 19 = .G)) := fun z => h841 d bad u75 z
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h354 d bad x0 u75 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z u163
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z x5 u71 x4)
  have u78 : (¬ (w 19 = .U)) := fun z => h339 d bad x2 z u160
  exact h51 d bad u69 u78

private theorem h853 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 7 = .G)) → (¬ (w 6 = .C)) → (¬ (w 4 = .A)) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → (Compatible (w 10) (w 20)) → (w 0 = .U) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u4 : (¬ (w 0 = .G)) := fun z => h782 d bad z x7
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x6 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x7 z u9)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h760 d bad x2 x0 x1 u10 z x7)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h654 d bad x1 x0 z u10 x7 x2)
  have u93 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h72 d bad x6 u29 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h105 d bad x7 u28 z)
  exact h400 d bad u93 u101 u131 x5 x3 x4

private theorem h854 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .A)) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → (Compatible (w 1) (w 12)) → (¬ (w 4 = .C)) → (Compatible (w 10) (w 20)) → (w 0 = .U) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u4 : (¬ (w 0 = .G)) := fun z => h782 d bad z x7
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x6 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x7 z u9)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z u10
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h152 d bad u10 u45 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x6 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h687 d bad z x4 x0 x3 u113 u10 x7 u41
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h853 d bad z u27 x0 x1 x2 x5 x6 x7)
  have u35 : (¬ (w 8 = .C)) := fun z => h810 d bad u32 z
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h109 d bad x7 u32 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h38 d bad z u35
  have u94 : (¬ (Compatible (w 0) (w 8))) := fun z => h404 d bad z u102 u131 x5 x1 x2
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u33 : (¬ (w 8 = .A)) := fun z => h76 d bad x6 z u94
  exact h36 d bad u26 u33

private theorem h855 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (Compatible (w 12) (w 15)) → (Compatible (w 10) (w 20)) → (w 13 = .A) → (w 0 = .U) → (w 1 = .C) → (¬ (Compatible (w 19) (w 20))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x4
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x5 z u9)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h64 d bad x4 x0 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h140 d bad u10 x0 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h848 d bad x3 z u91 x1 x2 x4 x5 x6
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u16 : (¬ (w 3 = .G)) := fun z => h93 d bad x5 z u98
  have u24 : (¬ (w 5 = .G)) := fun z => h101 d bad x5 z u100
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h576 d bad x0 u16 z)
  exact h33 d bad u15 u24

private theorem h856 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → (¬ (w 4 = .A)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x6 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x4 z u9)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z u10
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h853 d bad z x0 x3 x1 x2 x5 x6 x4)
  have u35 : (¬ (w 8 = .C)) := fun z => h810 d bad u32 z
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h109 d bad x4 u32 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h38 d bad z u35
  have u94 : (¬ (Compatible (w 0) (w 8))) := fun z => h404 d bad z u102 u131 x5 x1 x2
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x0 u28)
  have u33 : (¬ (w 8 = .A)) := fun z => h76 d bad x6 z u94
  exact h36 d bad u26 u33

private theorem h857 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (w 11 = .A) → False := by
  intro x0 x1
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad x1 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad x0 z)
  have u136 : (Compatible (w 11) (w 13)) := Classical.byContradiction (fun z => h243 d bad x1 x0 z)
  have u169 : (Compatible (w 20) (w 21)) := Classical.byContradiction (fun z => h375 d bad u81 u86 z)
  exact h450 d bad u136 u169

private theorem h858 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 12 = .C) → (w 1 = .C) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x3
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x3 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x3 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h685 d bad z x2 u82 x3 x0
  exact h269 d bad x1 x0 u142

private theorem h859 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (Compatible (w 1) (w 6)) → (Compatible (w 0) (w 7)) → (¬ (w 17 = .A)) → (¬ (w 17 = .U)) → (Compatible (w 12) (w 15)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x8 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x8 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x8 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u138 : (¬ (Compatible (w 11) (w 16))) := fun z => h768 d bad z x5 x7 x8 x6
  have u66 : (¬ (w 16 = .U)) := fun z => h251 d bad u45 z u138
  have u57 : (¬ (w 14 = .A)) := fun z => h47 d bad z u66
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x8
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h454 d bad x5 z
  have u58 : (¬ (w 14 = .U)) := fun z => h299 d bad u53 z u150
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x8
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x6 z u9)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h858 d bad z x0 x6 x8
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u71 : (¬ (w 17 = .C)) := fun z => h517 d bad z u59
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad x3 x4 u71 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad u72 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h838 d bad u72 z
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad x0 u72 z)
  have u76 : (¬ (w 18 = .G)) := fun z => h842 d bad z u79
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  have u139 : (¬ (Compatible (w 11) (w 18))) := fun z => h399 d bad x2 x1 u131 x7 z u145
  have u73 : (¬ (w 18 = .A)) := fun z => h367 d bad z u82 u167
  have u74 : (¬ (w 18 = .U)) := fun z => h255 d bad u45 z u139
  exact h19 d bad u73 u74 u75 u76

private theorem h860 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 7 = .G)) → (¬ (w 17 = .A)) → (¬ (w 17 = .U)) → (¬ (w 6 = .C)) → (Compatible (w 12) (w 15)) → (¬ (w 4 = .A)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x8 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x8 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x8 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u138 : (¬ (Compatible (w 11) (w 16))) := fun z => h768 d bad z x4 x7 x8 x6
  have u66 : (¬ (w 16 = .U)) := fun z => h251 d bad u45 z u138
  have u57 : (¬ (w 14 = .A)) := fun z => h47 d bad z u66
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x8
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u164 : (¬ (Compatible (w 16) (w 20))) := fun z => h455 d bad x4 z
  have u65 : (¬ (w 16 = .A)) := fun z => h355 d bad z u82 u164
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h454 d bad x4 z
  have u58 : (¬ (w 14 = .U)) := fun z => h299 d bad u53 z u150
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x8
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x6 z u9)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h760 d bad x5 x0 x3 u10 z x6)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h654 d bad x3 x0 z u10 x6 x5)
  have u93 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h72 d bad x8 u29 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h105 d bad x6 u28 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h859 d bad z u101 u93 x1 x2 x4 x6 x7 x8
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h600 d bad u47 u51 z u48)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h850 d bad z u51 u65 u58 u66 u150 x7 u82 x8 x6)
  have u59 : (¬ (w 14 = .C)) := fun z => h627 d bad u52 u53 u67 z
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad u57 u58 u59 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h690 d bad z u60
  have u73 : (¬ (w 18 = .A)) := fun z => h776 d bad z u52 u72 x2 u82
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad x1 x2 z u72)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad u71 z)
  have u76 : (¬ (w 18 = .G)) := fun z => h837 d bad u71 z
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h282 d bad u52 u71 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h841 d bad z u80
  have u139 : (¬ (Compatible (w 11) (w 18))) := fun z => h399 d bad u93 u101 u131 x7 z u145
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 u76)
  exact h255 d bad u45 u74 u139

private theorem h861 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (Compatible (w 12) (w 17)) → (Compatible (w 11) (w 18)) → (¬ (w 6 = .G)) → (¬ (w 4 = .A)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x7 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x7 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x7 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x7
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x5 z u9)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z u10
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x0 x3)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h654 d bad x0 z x3 u10 x5 x4)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h109 d bad x5 u32 z)
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h76 d bad x7 u33 z)
  exact h403 d bad u94 u102 u131 x6 x2 x1

private theorem h862 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (¬ (w 7 = .A)) → (¬ (Compatible (w 19) (w 20))) → (Compatible (w 12) (w 15)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x6
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x6 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x6 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u17 : (¬ (w 4 = .A)) := fun z => h855 d bad z x3 x5 u53 x6 x4 x2
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x4 z u9)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad x0 z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h773 d bad u17 x0 z x3 x5 u54 x6 x4 x2)
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  exact h749 d bad u31 u32 x1 u10 x4 u19

private theorem h863 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .C) → (¬ (w 6 = .C)) → (¬ (w 17 = .U)) → (¬ (w 4 = .A)) → (¬ (w 17 = .G)) → (w 12 = .G) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x8 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x8 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x8 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u80 : (¬ (w 19 = .G)) := fun z => h841 d bad x0 z
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h286 d bad x5 x0 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u140 : (¬ (Compatible (w 11) (w 19))) := fun z => h856 d bad x1 z u146 x3 x6 x7 x8
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z x2 u71 x4)
  have u78 : (¬ (w 19 = .U)) := fun z => h259 d bad u45 z u140
  exact h51 d bad u69 u78

private theorem h864 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (w 14 = .G) → (w 12 = .G) → (Compatible (w 12) (w 15)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x6
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x6 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x6 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad x1 z
  have u72 : (¬ (w 17 = .G)) := fun z => h690 d bad z x1
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad x1 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h858 d bad x1 z x4 x6
  have u168 : (¬ (Compatible (w 19) (w 20))) := fun z => h691 d bad u51 u53 u56 u72 u63 u67 u55 z
  have u77 : (¬ (w 19 = .A)) := fun z => h371 d bad z u82 u168
  have u70 : (¬ (w 17 = .U)) := fun z => h52 d bad z u77
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h454 d bad x3 z
  have u58 : (¬ (w 14 = .U)) := fun z => h299 d bad u53 z u150
  have u138 : (¬ (Compatible (w 11) (w 16))) := fun z => h768 d bad z x3 x5 x6 x4
  have u66 : (¬ (w 16 = .U)) := fun z => h251 d bad u45 z u138
  have u57 : (¬ (w 14 = .A)) := fun z => h47 d bad z u66
  have u64 : (¬ (w 15 = .G)) := fun z => h769 d bad z u58 u57
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h278 d bad x2 u67 z)
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  have u62 : (¬ (w 15 = .U)) := fun z => h303 d bad u53 z u151
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 u64)
  have u76 : (¬ (w 18 = .G)) := fun z => h777 d bad z u61 u72 u67 u70
  have u73 : (¬ (w 18 = .A)) := fun z => h776 d bad z x2 u72 u70 u82
  have u17 : (¬ (w 4 = .A)) := fun z => h855 d bad z x3 x5 u53 x6 x4 u168
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x4 z u9)
  have u29 : (¬ (w 7 = .A)) := fun z => h647 d bad z x0 u10 x4
  have u27 : (¬ (w 6 = .C)) := fun z => h862 d bad z u29 u168 x3 x4 x5 x6
  have u75 : (¬ (w 18 = .C)) := fun z => h863 d bad z u27 u70 u17 u72 x2 x4 x5 x6
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 u76)
  have u69 : (¬ (w 17 = .A)) := fun z => h835 d bad z u74
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h255 d bad u45 u74 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h861 d bad u27 z u139 x0 u17 x4 x5 x6
  exact h282 d bad x2 u71 u145

private theorem h865 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 12 = .G) → (Compatible (w 12) (w 15)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x5
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x5 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x5 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h454 d bad x2 z
  have u58 : (¬ (w 14 = .U)) := fun z => h299 d bad u53 z u150
  have u138 : (¬ (Compatible (w 11) (w 16))) := fun z => h768 d bad z x2 x4 x5 x3
  have u66 : (¬ (w 16 = .U)) := fun z => h251 d bad u45 z u138
  have u57 : (¬ (w 14 = .A)) := fun z => h47 d bad z u66
  have u64 : (¬ (w 15 = .G)) := fun z => h769 d bad z u58 u57
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x5
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x3 z u9)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad x0 z
  have u72 : (¬ (w 17 = .G)) := fun z => h690 d bad z x0
  have u51 : (¬ (w 12 = .C)) := fun z => h858 d bad x0 z x3 x5
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h278 d bad x1 u67 z)
  have u168 : (¬ (Compatible (w 19) (w 20))) := fun z => h691 d bad u51 u53 u56 u72 u63 u67 u55 z
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  have u77 : (¬ (w 19 = .A)) := fun z => h371 d bad z u82 u168
  have u17 : (¬ (w 4 = .A)) := fun z => h855 d bad z x2 x4 u53 x5 x3 u168
  have u62 : (¬ (w 15 = .U)) := fun z => h303 d bad u53 z u151
  have u70 : (¬ (w 17 = .U)) := fun z => h52 d bad z u77
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 u64)
  have u73 : (¬ (w 18 = .A)) := fun z => h776 d bad z x1 u72 u70 u82
  have u76 : (¬ (w 18 = .G)) := fun z => h777 d bad z u61 u72 u67 u70
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h864 d bad z x0 x1 x2 x3 x4 x5)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h806 d bad u28 z
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h105 d bad x3 u28 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h810 d bad z u35
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u30 : (¬ (w 7 = .U)) := fun z => h212 d bad z u37 u128
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u112 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h148 d bad u10 u29 z)
  have u103 : (¬ (Compatible (w 1) (w 8))) := fun z => h423 d bad z u112
  have u36 : (¬ (w 8 = .G)) := fun z => h113 d bad x3 z u103
  have u27 : (¬ (w 6 = .C)) := fun z => h37 d bad z u36
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h860 d bad u32 z u70 u27 x2 u17 x3 x4 x5)
  have u75 : (¬ (w 18 = .C)) := fun z => h863 d bad z u27 u70 u17 u72 x1 x3 x4 x5
  have u74 : (¬ (w 18 = .U)) := fun z => h835 d bad u69 z
  exact h19 d bad u73 u74 u75 u76

private theorem h866 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (Compatible (w 12) (w 15)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h454 d bad x1 z
  have u58 : (¬ (w 14 = .U)) := fun z => h299 d bad u53 z u150
  have u138 : (¬ (Compatible (w 11) (w 16))) := fun z => h768 d bad z x1 x3 x4 x2
  have u66 : (¬ (w 16 = .U)) := fun z => h251 d bad u45 z u138
  have u57 : (¬ (w 14 = .A)) := fun z => h47 d bad z u66
  have u64 : (¬ (w 15 = .G)) := fun z => h769 d bad z u58 u57
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h865 d bad z x0 x1 x2 x3 x4
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad u59 z)
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h270 d bad x0 u59 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h833 d bad z u68
  exact h847 d bad u142 u63 u64 u82 x3 x4 x2

private theorem h867 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 19) (w 20)) → (w 14 = .C) → (¬ (w 14 = .G)) → (w 12 = .C) → (¬ (w 14 = .U)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x5
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x5 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x5 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h470 d bad z x0
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h660 d bad x3 z x1 x2 u55 x4 x0)
  exact h307 d bad u53 u70 u152

private theorem h868 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .A) → (¬ (w 6 = .C)) → (¬ (Compatible (w 13) (w 17))) → (Compatible (w 12) (w 15)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x6
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x6 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x6 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h454 d bad x3 z
  have u58 : (¬ (w 14 = .U)) := fun z => h299 d bad u53 z u150
  have u52 : (¬ (w 12 = .G)) := fun z => h866 d bad z x3 x4 x5 x6
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u60 : (¬ (w 14 = .G)) := fun z => h858 d bad z u51 x4 x6
  have u138 : (¬ (Compatible (w 11) (w 16))) := fun z => h768 d bad z x3 x5 x6 x4
  have u66 : (¬ (w 16 = .U)) := fun z => h251 d bad u45 z u138
  have u57 : (¬ (w 14 = .A)) := fun z => h47 d bad z u66
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u168 : (¬ (Compatible (w 19) (w 20))) := fun z => h867 d bad z u59 u60 u51 u58 x6
  have u17 : (¬ (w 4 = .A)) := fun z => h855 d bad z x3 x5 u53 x6 x4 u168
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad u59 z)
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h277 d bad u51 u68 z)
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h769 d bad z u58 u57
  have u63 : (¬ (w 15 = .C)) := fun z => h833 d bad z u68
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h847 d bad z u63 u64 u82 x5 x6 x4
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h535 d bad z x0
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h513 d bad x0 u58 u60 u64 u55 u56 z u151 x2
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h259 d bad u45 u78 z)
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h537 d bad u59 u72 u55 u163 u150 u142 z)
  exact h856 d bad x1 u140 u146 u17 x4 x5 x6

private theorem h869 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (¬ (Compatible (w 13) (w 17))) → (Compatible (w 12) (w 15)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x5
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x5 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x5 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h454 d bad x2 z
  have u58 : (¬ (w 14 = .U)) := fun z => h299 d bad u53 z u150
  have u52 : (¬ (w 12 = .G)) := fun z => h866 d bad z x2 x3 x4 x5
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u60 : (¬ (w 14 = .G)) := fun z => h858 d bad z u51 x3 x5
  have u138 : (¬ (Compatible (w 11) (w 16))) := fun z => h768 d bad z x2 x4 x5 x3
  have u66 : (¬ (w 16 = .U)) := fun z => h251 d bad u45 z u138
  have u57 : (¬ (w 14 = .A)) := fun z => h47 d bad z u66
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u168 : (¬ (Compatible (w 19) (w 20))) := fun z => h867 d bad z u59 u60 u51 u58 x5
  have u77 : (¬ (w 19 = .A)) := fun z => h371 d bad z u82 u168
  have u70 : (¬ (w 17 = .U)) := fun z => h52 d bad z u77
  have u17 : (¬ (w 4 = .A)) := fun z => h855 d bad z x2 x4 u53 x5 x3 u168
  have u71 : (¬ (w 17 = .C)) := fun z => h517 d bad z u59
  have u69 : (¬ (w 17 = .A)) := fun z => h868 d bad z x0 x1 x2 x3 x4 x5
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad u69 u70 u71 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h860 d bad z u69 u70 x0 x2 u17 x3 x4 x5)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad u72 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h838 d bad u72 z
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad u51 u72 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h810 d bad u32 z
  have u76 : (¬ (w 18 = .G)) := fun z => h842 d bad z u79
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  have u28 : (¬ (w 6 = .G)) := fun z => h38 d bad z u35
  have u73 : (¬ (w 18 = .A)) := fun z => h367 d bad z u82 u167
  have u139 : (¬ (Compatible (w 11) (w 18))) := fun z => h861 d bad x0 u145 z u28 u17 x3 x4 x5
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 u76)
  exact h255 d bad u45 u74 u139

private theorem h870 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (Compatible (w 12) (w 15)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h454 d bad x1 z
  have u58 : (¬ (w 14 = .U)) := fun z => h299 d bad u53 z u150
  have u52 : (¬ (w 12 = .G)) := fun z => h866 d bad z x1 x2 x3 x4
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u60 : (¬ (w 14 = .G)) := fun z => h858 d bad z u51 x2 x4
  have u138 : (¬ (Compatible (w 11) (w 16))) := fun z => h768 d bad z x1 x3 x4 x2
  have u66 : (¬ (w 16 = .U)) := fun z => h251 d bad u45 z u138
  have u57 : (¬ (w 14 = .A)) := fun z => h47 d bad z u66
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u168 : (¬ (Compatible (w 19) (w 20))) := fun z => h867 d bad z u59 u60 u51 u58 x4
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x4
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x2 z u9)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h862 d bad x0 z u168 x1 x2 x3 x4)
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h113 d bad x2 u36 z)
  have u112 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h148 d bad u10 u29 z)
  exact h423 d bad u103 u112

private theorem h871 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 15)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x3
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x3 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x3 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h454 d bad x0 z
  have u138 : (¬ (Compatible (w 11) (w 16))) := fun z => h768 d bad z x0 x2 x3 x1
  have u58 : (¬ (w 14 = .U)) := fun z => h299 d bad u53 z u150
  have u66 : (¬ (w 16 = .U)) := fun z => h251 d bad u45 z u138
  have u57 : (¬ (w 14 = .A)) := fun z => h47 d bad z u66
  have u64 : (¬ (w 15 = .G)) := fun z => h769 d bad z u58 u57
  have u52 : (¬ (w 12 = .G)) := fun z => h866 d bad z x0 x1 x2 x3
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u60 : (¬ (w 14 = .G)) := fun z => h858 d bad z u51 x1 x3
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad u59 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h833 d bad z u68
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h277 d bad u51 u68 z)
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  have u62 : (¬ (w 15 = .U)) := fun z => h303 d bad u53 z u151
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 u64)
  have u168 : (¬ (Compatible (w 19) (w 20))) := fun z => h867 d bad z u59 u60 u51 u58 x3
  have u77 : (¬ (w 19 = .A)) := fun z => h371 d bad z u82 u168
  have u17 : (¬ (w 4 = .A)) := fun z => h855 d bad z x0 x2 u53 x3 x1 u168
  have u70 : (¬ (w 17 = .U)) := fun z => h52 d bad z u77
  have u27 : (¬ (w 6 = .C)) := fun z => h870 d bad z x0 x1 x2 x3
  have u152 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h869 d bad u27 z x0 x1 x2 x3)
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h460 d bad z u152
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h469 d bad u152 z
  have u76 : (¬ (w 18 = .G)) := fun z => h285 d bad u51 z u146
  have u73 : (¬ (w 18 = .A)) := fun z => h367 d bad z u82 u167
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h851 d bad u68 u76 u61 u73 z u70)
  have u75 : (¬ (w 18 = .C)) := fun z => h838 d bad u72 z
  have u69 : (¬ (w 17 = .A)) := fun z => h535 d bad u72 z
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad u51 u72 z)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 u76)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h860 d bad z u69 u70 u27 x0 u17 x1 x2 x3)
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h255 d bad u45 u74 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h810 d bad u32 z
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h861 d bad u27 u145 u139 z u17 x1 x2 x3)
  exact h38 d bad u28 u35

private theorem h872 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (¬ (w 18 = .G)) → (w 12 = .C) → (¬ (w 4 = .A)) → (¬ (w 6 = .C)) → (¬ (w 18 = .A)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x8 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x8 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x8 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x8
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x6 z u9)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h838 d bad x0 z
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad x2 x0 z)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad x5 z u75 x1)
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h255 d bad u45 u74 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h861 d bad x4 u145 u139 z x3 x6 x7 x8)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h105 d bad x6 u28 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h810 d bad z u35
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h399 d bad z u101 u131 x7 u139 u145
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h760 d bad x3 u32 x4 u10 z x6)
  exact h72 d bad x8 u29 u93

private theorem h873 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .U)) → (¬ (w 14 = .A)) → (¬ (w 18 = .U)) → (w 19 = .U) → (¬ (w 17 = .G)) → (¬ (w 18 = .G)) → (¬ (w 15 = .G)) → (¬ (w 14 = .G)) → (¬ (Compatible (w 12) (w 18))) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x9
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x9 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x9 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x9 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad x1 x0 z x7)
  exact h845 d bad x5 x8 x2 x3 x4 u59 x7 x6 x0 u53 u48 u47

private theorem h874 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 13 = .A) → False := by
  intro x0 x1
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad x1 z)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u150 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h299 d bad x1 x0 z)
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h355 d bad u65 u82 z)
  exact h467 d bad u150 u164

private theorem h875 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (w 13 = .A) → False := by
  intro x0 x1
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad x1 z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u152 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h307 d bad x1 x0 z)
  have u168 : (Compatible (w 19) (w 20)) := Classical.byContradiction (fun z => h371 d bad u77 u82 z)
  exact h470 d bad u152 u168

private theorem h876 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .G)) → (w 12 = .G) → (w 17 = .C) → (¬ (w 18 = .A)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u59 : (¬ (w 14 = .C)) := fun z => h517 d bad x2 z
  have u76 : (¬ (w 18 = .G)) := fun z => h837 d bad x2 z
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h874 d bad z u53
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x4 z
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d bad z u58 u59 x0)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad u57 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h740 d bad x2 z x3 u76 u57
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h251 d bad u45 u66 z)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h511 d bad z u59 x0 u64)
  have u143 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h274 d bad x1 u63 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h768 d bad u138 u143 u134 x4 z
  have u8 : (¬ (w 1 = .G)) := fun z => h766 d bad z u143 u134 u5 u138 x4 u86
  exact h2 d bad u5 u6 u7 u8

private theorem h877 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (w 1 = .G) → (w 12 = .G) → (¬ (w 18 = .G)) → (¬ (w 18 = .A)) → (¬ (w 17 = .G)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x6 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x1 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x1 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x6
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x6 z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h652 d bad x0 z u13)
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h98 d bad x1 x0 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad u14 z)
  have u92 : (¬ (Compatible (w 0) (w 5))) := fun z => h778 d bad u99 z x3 x4 x2 x5 u70 u134 u131 u45
  exact h68 d bad x6 u21 u92

private theorem h878 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .C) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 17)) → (w 1 = .G) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x4
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x3 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x3 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z u10
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h110 d bad x3 x0 z)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h750 d bad x0 z u25)
  have u94 : (¬ (Compatible (w 0) (w 8))) := fun z => h403 d bad z u102 u131 u134 x1 x2
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  exact h76 d bad x4 u33 u94

private theorem h879 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (¬ (w 3 = .U)) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 17)) → (w 1 = .G) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x5 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x5
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x4 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x4 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x5 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x5
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h64 d bad x5 x0 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h140 d bad u10 x0 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h391 d bad u91 z u131 u134 x2 x3
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u15 : (¬ (w 3 = .C)) := fun z => h94 d bad x4 z u98
  have u23 : (¬ (w 5 = .C)) := fun z => h102 d bad x4 z u100
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 x1 u15 z)
  exact h34 d bad u16 u23

private theorem h880 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (Compatible (w 11) (w 18)) → (¬ (w 4 = .C)) → (Compatible (w 12) (w 17)) → (w 1 = .G) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u31 : (¬ (w 7 = .C)) := fun z => h878 d bad z x1 x3 x4 x5
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x5
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x4 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x4 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z u10
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h670 d bad z x0 u10 x4
  have u14 : (¬ (w 3 = .U)) := fun z => h754 d bad x0 z u10 x4 x2
  have u17 : (¬ (w 4 = .A)) := fun z => h879 d bad z u14 x1 x3 x4 x5
  have u32 : (¬ (w 7 = .G)) := fun z => h671 d bad z x0 x2 u25 u13 u37 x4 u17
  have u30 : (¬ (w 7 = .U)) := fun z => h672 d bad z x0 x2 u13 u37 x4 u17
  exact h8 d bad u29 u30 u31 u32

private theorem h881 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 1 = .G) → (w 17 = .C) → (¬ (w 17 = .G)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x4
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x1 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x1 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad x2 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h841 d bad z u80
  have u76 : (¬ (w 18 = .G)) := fun z => h837 d bad x2 z
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u73 : (¬ (w 18 = .A)) := fun z => h776 d bad z x0 x3 u70 u82
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h282 d bad x0 x2 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h877 d bad z x1 x0 u76 u73 x3 x4
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 u76)
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h255 d bad u45 u74 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h878 d bad z u139 u145 x1 x4
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h880 d bad z u139 u19 u145 x1 x4)
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad u27 z
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h106 d bad x1 u27 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h399 d bad z u101 u131 u134 u139 u145
  have u30 : (¬ (w 7 = .U)) := fun z => h212 d bad z u37 u128
  have u29 : (¬ (w 7 = .A)) := fun z => h72 d bad x4 z u93
  exact h8 d bad u29 u30 u31 u32

private theorem h883 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .G)) → (w 12 = .C) → (w 1 = .G) → (w 17 = .C) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad x3 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h841 d bad z u80
  have u76 : (¬ (w 18 = .G)) := fun z => h837 d bad x3 z
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u147 : (Compatible (w 12) (w 19)) := Classical.byContradiction (fun z => h289 d bad x1 u80 z)
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h463 d bad u147 z
  have u74 : (¬ (w 18 = .U)) := fun z => h311 d bad u53 z u153
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 u75 u76)
  have u59 : (¬ (w 14 = .C)) := fun z => h517 d bad x3 z
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h874 d bad z u53
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x4 z
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d bad z u58 u59 x0)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad u57 z)
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h251 d bad u45 u66 z)
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h352 d bad u66 u73 z)
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h766 d bad x2 z u134 u5 u138 x4 u86
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z u163
  have u64 : (¬ (w 15 = .G)) := fun z => h273 d bad x1 z u143
  have u63 : (¬ (w 15 = .C)) := fun z => h341 d bad z u80 u160
  exact h511 d bad u63 u59 x0 u64

private theorem h884 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (w 1 = .G) → (w 17 = .C) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x3 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x3
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x3 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x3 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h385 d bad z u45
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x3
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h883 d bad z x0 x1 x2 x3)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad u60 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad u60 z
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h269 d bad x0 u60 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h834 d bad z u67
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u61 : (¬ (w 15 = .A)) := fun z => h343 d bad z u82 u161
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad u61 z u63 u64)
  have u137 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h247 d bad u45 u62 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h675 d bad x1 z u9 u4 u137 u86 u142 u82)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h64 d bad x3 u17 z)
  exact h677 d bad x1 u91 u17 u134 u9 u137 u86 u142

private theorem h885 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 17 = .C) → (w 0 = .U) → False := by
  intro x0 x1 x2
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x2
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x2 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x2 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x2 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h884 d bad z x0 x1 x2
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h600 d bad u47 u51 z u48)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h282 d bad u52 x1 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h881 d bad u52 x0 x1 z x2)
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  have u60 : (¬ (w 14 = .G)) := fun z => h690 d bad u72 z
  have u73 : (¬ (w 18 = .A)) := fun z => h367 d bad z u82 u167
  exact h876 d bad u60 u52 x1 u73 x2

private theorem h886 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (¬ (w 14 = .G)) → (w 12 = .G) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x3
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x3 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x3 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h282 d bad x2 x0 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h876 d bad x1 x2 x0 z x3)
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  exact h367 d bad u73 u82 u167

private theorem h887 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 19 = .C) → (w 18 = .A) → (¬ (w 14 = .U)) → False := by
  intro x0 x1 x2 x3
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h769 d bad x0 x3 z)
  have u160 : (Compatible (w 15) (w 19)) := Classical.byContradiction (fun z => h342 d bad x0 x1 z)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad u57 z)
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h482 d bad u160 z
  exact h352 d bad u66 x2 u163

private theorem h888 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 15 = .G)) → (¬ (w 14 = .G)) → (w 1 = .C) → (w 12 = .G) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h871 d bad z x2 u134 x4
  have u63 : (¬ (w 15 = .C)) := fun z => h274 d bad x3 z u143
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h511 d bad u63 z x1 x0)
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h847 d bad z u63 x0 u82 u134 x4 x2
  exact h270 d bad x3 u59 u142

private theorem h889 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .G)) → (w 1 = .C) → (w 12 = .G) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x3
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x3 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x3 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u58 : (¬ (w 14 = .U)) := fun z => h874 d bad z u53
  have u71 : (¬ (w 17 = .C)) := fun z => h886 d bad z x0 x2 x3
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h888 d bad z x0 x1 x2 x3)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h769 d bad u64 u58 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h536 d bad u57 z
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad u69 u70 u71 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad u72 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h838 d bad u72 z
  have u76 : (¬ (w 18 = .G)) := fun z => h842 d bad z u79
  have u147 : (Compatible (w 12) (w 19)) := Classical.byContradiction (fun z => h290 d bad x2 u79 z)
  have u73 : (¬ (w 18 = .A)) := fun z => h887 d bad u64 u79 z u58
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h463 d bad u147 z
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 u76)
  exact h311 d bad u53 u74 u153

private theorem h890 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (w 1 = .C) → (w 14 = .G) → (w 0 = .U) → (¬ (w 15 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x3
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x1 z u9)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x3 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x3
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x3 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x3 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h64 d bad x3 x0 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h140 d bad u10 x0 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h844 d bad x2 u70 x4 u53 z u91 u134 x3 x1
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u16 : (¬ (w 3 = .G)) := fun z => h93 d bad x1 z u98
  have u24 : (¬ (w 5 = .G)) := fun z => h101 d bad x1 z u100
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h576 d bad x0 u16 z)
  exact h33 d bad u15 u24

private theorem h891 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 14 = .G) → (w 18 = .C) → (w 12 = .G) → (w 0 = .U) → (¬ (w 15 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u72 : (¬ (w 17 = .G)) := fun z => h838 d bad z x2
  have u80 : (¬ (w 19 = .G)) := fun z => h841 d bad x2 z
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h259 d bad u45 u78 z)
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h286 d bad x3 x2 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x4
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x0 z u9)
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h129 d bad x0 x3 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h890 d bad z x0 x1 x4 x5
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h863 d bad x2 z u70 u17 u72 x3 x0 u134 x4)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h854 d bad u17 u140 u146 u107 z u134 x4 x0)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad u27 z
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h113 d bad x0 u36 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h749 d bad u31 u32 z u10 x0 u19)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  exact h148 d bad u10 u29 u112

private theorem h892 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (¬ (w 7 = .G)) → (w 1 = .G) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x5 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x5
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x2 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x2 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x5 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x5
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h106 d bad x2 x0 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h400 d bad z u101 u131 u134 x3 x4
  have u30 : (¬ (w 7 = .U)) := fun z => h212 d bad z u37 u128
  have u29 : (¬ (w 7 = .A)) := fun z => h72 d bad x5 z u93
  exact h8 d bad u29 u30 u31 x1

private theorem h893 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .C) → (w 1 = .G) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x4
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x1 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x1 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z u10
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h110 d bad x1 x0 z)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h750 d bad x0 z u25)
  have u94 : (¬ (Compatible (w 0) (w 8))) := fun z => h404 d bad z u102 u131 u134 x2 x3
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  exact h76 d bad x4 u33 u94

private theorem h894 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (w 18 = .C) → (w 12 = .G) → (w 1 = .G) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u72 : (¬ (w 17 = .G)) := fun z => h838 d bad z x1
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x4
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x3 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x3 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h652 d bad x0 z u13)
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h98 d bad x3 x0 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad u14 z)
  have u92 : (¬ (Compatible (w 0) (w 5))) := fun z => h774 d bad x1 u99 z x2 u72 u70 u134 u131 u45
  exact h68 d bad x4 u21 u92

private theorem h895 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 7 = .G)) → (¬ (w 7 = .A)) → (¬ (w 4 = .C)) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → (w 1 = .G) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u31 : (¬ (w 7 = .C)) := fun z => h893 d bad z x5 x3 x4 x6
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x6 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x6 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x6
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x5 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x5 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x6 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x6
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h892 d bad z x0 x5 x3 x4 x6
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad x1 z u31 x0)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h590 d bad u30 u27 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h614 d bad u28 z
  have u14 : (¬ (w 3 = .U)) := fun z => h754 d bad u27 z u10 x5 x2
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h672 d bad u30 u27 x2 u13 u37 x5 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h64 d bad x6 u17 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h94 d bad x5 u15 z)
  exact h392 d bad u91 u98 u131 u134 x3 x4

private theorem h896 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → (w 1 = .G) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x4
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x3 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x3 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h64 d bad x4 x0 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h140 d bad u10 x0 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h392 d bad u91 z u131 u134 x1 x2
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u15 : (¬ (w 3 = .C)) := fun z => h94 d bad x3 z u98
  have u23 : (¬ (w 5 = .C)) := fun z => h102 d bad x3 z u100
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h576 d bad x0 z u15)
  exact h34 d bad u16 u23

private theorem h897 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .C) → (w 12 = .G) → (w 1 = .G) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x3
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x2 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x2 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z u10
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h885 d bad x2 z x3
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x3
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x3 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x3 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u72 : (¬ (w 17 = .G)) := fun z => h838 d bad z x0
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h286 d bad x1 x0 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h259 d bad u45 u78 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h894 d bad z x0 x1 x2 x3
  have u17 : (¬ (w 4 = .A)) := fun z => h896 d bad z u140 u146 x2 x3
  have u32 : (¬ (w 7 = .G)) := fun z => h753 d bad z u17 u25 u13 u37 x2 u19
  have u27 : (¬ (w 6 = .C)) := fun z => h892 d bad z u32 x2 u140 u146 x3
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h895 d bad u32 z u19 u140 u146 x2 x3)
  exact h670 d bad u29 u27 u10 x2

private theorem h899 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (¬ (w 15 = .G)) → (¬ (w 4 = .A)) → (w 12 = .G) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h385 d bad z u45
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x4
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x4 z
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad x0 z)
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h270 d bad x3 x0 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h833 d bad z u68
  have u137 : (¬ (Compatible (w 11) (w 15))) := fun z => h676 d bad x2 u6 u9 u5 u4 z u86 u142 u46 u53 u56 x1 u68 u55
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u62 : (¬ (w 15 = .U)) := fun z => h247 d bad u45 z u137
  have u61 : (¬ (w 15 = .A)) := fun z => h343 d bad z u82 u161
  exact h16 d bad u61 u62 u63 x1

private theorem h900 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (¬ (w 4 = .A)) → (¬ (w 18 = .C)) → (w 12 = .G) → (Compatible (w 9) (w 21)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x5 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x5
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x5 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x5 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h874 d bad z u53
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x5 z
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h690 d bad x0 z
  have u76 : (¬ (w 18 = .G)) := fun z => h842 d bad z u79
  have u147 : (Compatible (w 12) (w 19)) := Classical.byContradiction (fun z => h290 d bad x3 u79 z)
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h463 d bad u147 z
  have u74 : (¬ (w 18 = .U)) := fun z => h311 d bad u53 z u153
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 x2 u76)
  have u64 : (¬ (w 15 = .G)) := fun z => h887 d bad z u79 u73 u58
  have u59 : (¬ (w 14 = .C)) := fun z => h899 d bad z u64 x1 x3 x5
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d bad z u58 u59 u60)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h511 d bad z u59 u60 u64)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad u57 z)
  have u143 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h274 d bad x3 u63 z)
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h251 d bad u45 u66 z)
  exact h763 d bad x4 u143 u134 u5 u138 u45 x3

private theorem h901 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .A)) → (w 12 = .G) → (w 1 = .G) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3
  have u75 : (¬ (w 18 = .C)) := fun z => h897 d bad z x1 x2 x3
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x3 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x3
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x2 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x2 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h885 d bad x2 z x3
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x3
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u58 : (¬ (w 14 = .U)) := fun z => h874 d bad z u53
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h900 d bad z x0 u75 x1 u131 x3
  have u73 : (¬ (w 18 = .A)) := fun z => h776 d bad z x1 u72 u70 u82
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u74 : (¬ (w 18 = .U)) := fun z => h835 d bad u69 z
  have u57 : (¬ (w 14 = .A)) := fun z => h536 d bad z u69
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h19 d bad u73 u74 u75 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h769 d bad z u58 u57
  have u59 : (¬ (w 14 = .C)) := fun z => h899 d bad z u64 x0 x1 x3
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h15 d bad u57 u58 u59 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad u60 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad u60 z
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h278 d bad x1 u67 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h777 d bad u76 z u72 u67 u70
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad u61 z u63 u64)
  exact h303 d bad u53 u62 u151

private theorem h902 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (¬ (w 15 = .G)) → (w 12 = .G) → (w 4 = .A) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x4 z
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad x0 z
  have u72 : (¬ (w 17 = .G)) := fun z => h690 d bad z x0
  have u7 : (¬ (w 1 = .C)) := fun z => h890 d bad x3 z x0 x4 x1
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h278 d bad x2 u67 z)
  have u73 : (¬ (w 18 = .A)) := fun z => h776 d bad z x2 u72 u70 u82
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  have u71 : (¬ (w 17 = .C)) := fun z => h885 d bad u8 z x4
  have u75 : (¬ (w 18 = .C)) := fun z => h897 d bad z x2 u8 x4
  have u62 : (¬ (w 15 = .U)) := fun z => h303 d bad u53 z u151
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 x1)
  have u74 : (¬ (w 18 = .U)) := fun z => h835 d bad u69 z
  have u76 : (¬ (w 18 = .G)) := fun z => h777 d bad z u61 u72 u67 u70
  exact h19 d bad u73 u74 u75 u76

private theorem h903 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 15 = .C)) → (¬ (w 15 = .G)) → (w 12 = .G) → (w 4 = .A) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x4 z
  have u60 : (¬ (w 14 = .G)) := fun z => h902 d bad z x1 x2 x3 x4
  have u7 : (¬ (w 1 = .C)) := fun z => h889 d bad u60 z x2 x4
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h64 d bad x4 x3 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x4
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h511 d bad x0 z u60 x1)
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h270 d bad x2 u59 z)
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u137 : (¬ (Compatible (w 11) (w 15))) := fun z => h677 d bad u8 u91 x3 u134 u9 z u86 u142
  have u61 : (¬ (w 15 = .A)) := fun z => h343 d bad z u82 u161
  have u62 : (¬ (w 15 = .U)) := fun z => h247 d bad u45 z u137
  exact h16 d bad u61 u62 x0 x1

private theorem h904 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 15 = .G)) → (w 12 = .G) → (w 4 = .A) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x3 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x3
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x3 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x3 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x3 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h874 d bad z u53
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x3
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x3 z
  have u60 : (¬ (w 14 = .G)) := fun z => h902 d bad z x0 x1 x2 x3
  have u7 : (¬ (w 1 = .C)) := fun z => h889 d bad u60 z x1 x3
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad u8 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad u8 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h903 d bad z x0 x1 x2 x3)
  have u68 : (¬ (w 16 = .G)) := fun z => h833 d bad u63 z
  have u143 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h274 d bad x1 u63 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h49 d bad z u68
  have u138 : (¬ (Compatible (w 11) (w 16))) := fun z => h763 d bad u131 u143 u134 u5 z u45 x1
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d bad z u58 u59 u60)
  have u66 : (¬ (w 16 = .U)) := fun z => h251 d bad u45 z u138
  exact h47 d bad u57 u66

private theorem h905 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 4 = .A) → (w 0 = .U) → False := by
  intro x0 x1 x2
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x2
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x2 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x2 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x2 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u58 : (¬ (w 14 = .U)) := fun z => h874 d bad z u53
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h904 d bad z x0 x1 x2)
  have u67 : (¬ (w 16 = .C)) := fun z => h834 d bad u64 z
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h769 d bad u64 u58 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h50 d bad z u67
  have u69 : (¬ (w 17 = .A)) := fun z => h536 d bad u57 z
  have u71 : (¬ (w 17 = .C)) := fun z => h886 d bad z u60 x0 x2
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad u69 u70 u71 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad u72 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h838 d bad u72 z
  have u76 : (¬ (w 18 = .G)) := fun z => h842 d bad z u79
  have u147 : (Compatible (w 12) (w 19)) := Classical.byContradiction (fun z => h290 d bad x0 u79 z)
  have u73 : (¬ (w 18 = .A)) := fun z => h887 d bad u64 u79 z u58
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 u76)
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h463 d bad u147 z
  exact h311 d bad u53 u74 u153

private theorem h906 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 12 = .C) → (w 0 = .U) → False := by
  intro x0 x1 x2
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x2 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x2
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x2 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x2 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x2 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h874 d bad z u53
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x2 z
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h769 d bad x0 u58 z)
  have u143 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h273 d bad x1 x0 z)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad u57 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h871 d bad u143 z u134 x2
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h251 d bad u45 u66 z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  exact h766 d bad u8 u143 u134 u5 u138 x2 u86

private theorem h907 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (¬ (w 17 = .A)) → (w 4 = .A) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x3 z
  have u52 : (¬ (w 12 = .G)) := fun z => h905 d bad z x2 x3
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u14 : (¬ (w 3 = .U)) := fun z => h796 d bad z x2
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x3
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x3 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h885 d bad x0 z x3
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad x1 u70 u71 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad u72 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h838 d bad u72 z
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad u51 u72 z)
  have u76 : (¬ (w 18 = .G)) := fun z => h842 d bad z u79
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  have u139 : (¬ (Compatible (w 11) (w 18))) := fun z => h879 d bad x2 u14 z u145 x0 x3
  have u73 : (¬ (w 18 = .A)) := fun z => h367 d bad z u82 u167
  have u74 : (¬ (w 18 = .U)) := fun z => h255 d bad u45 z u139
  exact h19 d bad u73 u74 u75 u76

private theorem h908 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (¬ (w 18 = .C)) → (¬ (w 18 = .A)) → (w 1 = .C) → (w 4 = .A) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x5
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x3 z u9)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h140 d bad u10 x4 z)
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u24 : (¬ (w 5 = .G)) := fun z => h101 d bad x3 z u100
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d bad z u24
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h576 d bad x4 z u15)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h93 d bad x3 u16 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x5 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x5 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h905 d bad z x4 x5
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h64 d bad x5 x4 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x5 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x5
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad u51 x0 z)
  have u76 : (¬ (w 18 = .G)) := fun z => h842 d bad z u79
  have u139 : (¬ (Compatible (w 11) (w 18))) := fun z => h391 d bad u91 u98 u131 u134 z u145
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad x2 z x1 u76)
  exact h255 d bad u45 u74 u139

private theorem h909 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 18 = .C)) → (¬ (w 18 = .A)) → (¬ (w 17 = .A)) → (w 4 = .A) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x4 z
  have u8 : (¬ (w 1 = .G)) := fun z => h907 d bad z x2 x3 x4
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u52 : (¬ (w 12 = .G)) := fun z => h905 d bad z x3 x4
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u72 : (¬ (w 17 = .G)) := fun z => h908 d bad z x0 x1 u7 x3 x4
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad x2 u70 z u72)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad u71 z)
  have u76 : (¬ (w 18 = .G)) := fun z => h837 d bad u71 z
  have u147 : (Compatible (w 12) (w 19)) := Classical.byContradiction (fun z => h289 d bad u51 u80 z)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad x1 z x0 u76)
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h463 d bad u147 z
  exact h311 d bad u53 u74 u153

private theorem h910 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .C) → (¬ (w 17 = .A)) → (¬ (w 17 = .U)) → False := by
  intro x0 x1 x2
  have u72 : (¬ (w 17 = .G)) := fun z => h838 d bad z x0
  have u80 : (¬ (w 19 = .G)) := fun z => h841 d bad x0 z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad x1 x2 z u72)
  exact h53 d bad u71 u80

private theorem h911 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (w 4 = .A) → (w 0 = .U) → False := by
  intro x0 x1 x2
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x2 z
  have u52 : (¬ (w 12 = .G)) := fun z => h905 d bad z x1 x2
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u64 : (¬ (w 15 = .G)) := fun z => h906 d bad z u51 x2
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x2
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x2 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h827 d bad x0 z
  have u69 : (¬ (w 17 = .A)) := fun z => h536 d bad x0 z
  have u61 : (¬ (w 15 = .A)) := fun z => h831 d bad z u66
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d bad u61 u62 z u64)
  have u75 : (¬ (w 18 = .C)) := fun z => h910 d bad z u69 u70
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h909 d bad u75 z u69 x1 x2)
  have u167 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h367 d bad u73 u82 z)
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h352 d bad u66 u73 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h458 d bad z u167
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z u163
  have u72 : (¬ (w 17 = .G)) := fun z => h281 d bad u51 z u145
  have u80 : (¬ (w 19 = .G)) := fun z => h341 d bad u63 z u160
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  exact h53 d bad u71 u80

private theorem h912 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .A) → (w 4 = .A) → (w 0 = .U) → False := by
  intro x0 x1 x2
  have u57 : (¬ (w 14 = .A)) := fun z => h911 d bad z x1 x2
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x2 z
  have u52 : (¬ (w 12 = .G)) := fun z => h905 d bad z x1 x2
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x2
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x2 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u58 : (¬ (w 14 = .U)) := fun z => h874 d bad z u53
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x2 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x2 z
  have u78 : (¬ (w 19 = .U)) := fun z => h839 d bad x0 z
  have u167 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h367 d bad x0 u82 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h51 d bad z u78
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h458 d bad z u167
  have u8 : (¬ (w 1 = .G)) := fun z => h907 d bad z u69 x1 x2
  have u72 : (¬ (w 17 = .G)) := fun z => h281 d bad u51 z u145
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  have u60 : (¬ (w 14 = .G)) := fun z => h858 d bad z u51 u7 x2
  have u59 : (¬ (w 14 = .C)) := fun z => h517 d bad u71 z
  exact h15 d bad u57 u58 u59 u60

private theorem h913 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (w 4 = .A) → (w 0 = .U) → False := by
  intro x0 x1 x2
  have u73 : (¬ (w 18 = .A)) := fun z => h912 d bad z x1 x2
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u76 : (¬ (w 18 = .G)) := fun z => h837 d bad x0 z
  have u75 : (¬ (w 18 = .C)) := fun z => h841 d bad z u80
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 u76)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h909 d bad u75 u73 z x1 x2)
  exact h835 d bad u69 u74

private theorem h914 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (¬ (w 17 = .G)) → (w 4 = .A) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3
  have u57 : (¬ (w 14 = .A)) := fun z => h911 d bad z x2 x3
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x3 z
  have u52 : (¬ (w 12 = .G)) := fun z => h905 d bad z x2 x3
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u64 : (¬ (w 15 = .G)) := fun z => h906 d bad z u51 x3
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h64 d bad x3 x2 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x3 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x3
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x3 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u58 : (¬ (w 14 = .U)) := fun z => h874 d bad z u53
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x3
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x0 z u9)
  have u60 : (¬ (w 14 = .G)) := fun z => h858 d bad z u51 x0 x3
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h140 d bad u10 x2 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h846 d bad x1 u59 u60 u70 u64 u58 u53 z u91 u134 u131 u45 u48 u47
  have u24 : (¬ (w 5 = .G)) := fun z => h101 d bad x0 z u100
  have u16 : (¬ (w 3 = .G)) := fun z => h93 d bad x0 z u98
  have u15 : (¬ (w 3 = .C)) := fun z => h33 d bad z u24
  exact h576 d bad x2 u16 u15

private theorem h915 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 17 = .G)) → (w 4 = .A) → (w 0 = .U) → False := by
  intro x0 x1 x2
  have u71 : (¬ (w 17 = .C)) := fun z => h913 d bad z x1 x2
  have u73 : (¬ (w 18 = .A)) := fun z => h912 d bad z x1 x2
  have u57 : (¬ (w 14 = .A)) := fun z => h911 d bad z x1 x2
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x2 z
  have u52 : (¬ (w 12 = .G)) := fun z => h905 d bad z x1 x2
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u64 : (¬ (w 15 = .G)) := fun z => h906 d bad z u51 x2
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x2
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x2 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u58 : (¬ (w 14 = .U)) := fun z => h874 d bad z u53
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x2 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x2 z
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 x0)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u74 : (¬ (w 18 = .U)) := fun z => h835 d bad u69 z
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h259 d bad u45 u78 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h914 d bad z x0 x1 x2
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h896 d bad x1 u140 z u8 x2
  have u76 : (¬ (w 18 = .G)) := fun z => h285 d bad u51 z u146
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h19 d bad u73 u74 z u76)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h873 d bad u58 u57 u74 u78 x0 u76 u64 z u146 x2)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h322 d bad u60 u75 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad u60 z
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h269 d bad u51 u60 z)
  have u158 : (¬ (Compatible (w 15) (w 17))) := fun z => h473 d bad u155 z
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u62 : (¬ (w 15 = .U)) := fun z => h332 d bad z u69 u158
  have u61 : (¬ (w 15 = .A)) := fun z => h343 d bad z u82 u161
  exact h16 d bad u61 u62 u63 u64

private theorem h916 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (w 0 = .U) → False := by
  intro x0 x1
  have u73 : (¬ (w 18 = .A)) := fun z => h912 d bad z x0 x1
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h915 d bad z x0 x1)
  have u75 : (¬ (w 18 = .C)) := fun z => h838 d bad u72 z
  have u69 : (¬ (w 17 = .A)) := fun z => h535 d bad u72 z
  exact h909 d bad u75 u73 u69 x0 x1

private theorem h917 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 1 = .G) → (Compatible (w 12) (w 17)) → (Compatible (w 11) (w 18)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x4
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x1 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x1 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h878 d bad z x3 x2 x1 x4
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad x0 z
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h106 d bad x1 x0 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h399 d bad z u101 u131 u134 x3 x2
  have u30 : (¬ (w 7 = .U)) := fun z => h212 d bad z u37 u128
  have u29 : (¬ (w 7 = .A)) := fun z => h72 d bad x4 z u93
  exact h8 d bad u29 u30 u31 u32

private theorem h918 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (Compatible (w 12) (w 17)) → (w 12 = .C) → (Compatible (w 11) (w 18)) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u17 : (¬ (w 4 = .A)) := fun z => h916 d bad z x4
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x4
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x0 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x0 z
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h130 d bad x0 x2 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h878 d bad z x3 x1 x0 x4
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z u10
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h152 d bad u10 u45 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h663 d bad z u31 u107 u41 u113 u10 x0 u17
  have u27 : (¬ (w 6 = .C)) := fun z => h917 d bad z x0 x1 x3 x4
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h880 d bad u27 x3 z x1 x0 x4)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h652 d bad u19 z u13)
  exact h592 d bad u14 u26

private theorem h919 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 18 = .A)) → (w 17 = .G) → (w 0 = .U) → False := by
  intro x0 x1 x2
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad x1 z)
  have u76 : (¬ (w 18 = .G)) := fun z => h842 d bad z u79
  have u75 : (¬ (w 18 = .C)) := fun z => h838 d bad x1 z
  have u17 : (¬ (w 4 = .A)) := fun z => h916 d bad z x2
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x2 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x2
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x2 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x2 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x2 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x2
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x2 z
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad x0 z u75 u76)
  have u153 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h311 d bad u53 u74 z)
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h255 d bad u45 u74 z)
  have u147 : (¬ (Compatible (w 12) (w 19))) := fun z => h463 d bad z u153
  have u52 : (¬ (w 12 = .G)) := fun z => h290 d bad z u79 u147
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad u51 x1 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h918 d bad z u145 u51 u139 x2
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad u7 z u9)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h872 d bad x1 u76 u51 u17 z x0 u7 u134 x2)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad u27 z
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad u27 z
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h686 d bad z u17 u37 u7
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h113 d bad u7 u36 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad u14 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h148 d bad u10 z u112
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h68 d bad x2 u21 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h749 d bad u31 u32 u29 u10 u7 z
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h771 d bad x1 u82 z u92 u51 u134 u131 u45
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  exact h97 d bad u7 u20 u99

private theorem h920 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (w 0 = .U) → False := by
  intro x0 x1
  have u17 : (¬ (w 4 = .A)) := fun z => h916 d bad z x1
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x1
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x1 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x1 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x1 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x1 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x1 z
  have u60 : (¬ (w 14 = .G)) := fun z => h690 d bad x0 z
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h919 d bad z x0 x1)
  have u167 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h367 d bad u73 u82 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h458 d bad z u167
  have u51 : (¬ (w 12 = .C)) := fun z => h281 d bad z x0 u145
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h600 d bad u47 u51 z u48)
  have u8 : (¬ (w 1 = .G)) := fun z => h901 d bad u17 u52 z x1
  have u7 : (¬ (w 1 = .C)) := fun z => h889 d bad u60 z u52 x1
  exact h2 d bad u5 u6 u7 u8

private theorem h921 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 12 = .G) → (w 0 = .U) → False := by
  intro x0 x1 x2
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x2 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x2 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x2
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x2 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x2 z
  have u17 : (¬ (w 4 = .A)) := fun z => h916 d bad z x2
  have u8 : (¬ (w 1 = .G)) := fun z => h901 d bad u17 x1 z x2
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad u7 z u9)
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h152 d bad u10 u45 z)
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h129 d bad u7 x1 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad x0 z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h687 d bad x0 z u17 u107 u113 u10 u7 u41)
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h113 d bad u7 u36 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h749 d bad u31 u32 z u10 u7 u19)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  exact h148 d bad u10 u29 u112

private theorem h922 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 0 = .U) → False := by
  intro x0 x1
  have u72 : (¬ (w 17 = .G)) := fun z => h920 d bad z x1
  have u17 : (¬ (w 4 = .A)) := fun z => h916 d bad z x1
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x1 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x1
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x1 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x1 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x1 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x1
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x1 z
  have u8 : (¬ (w 1 = .G)) := fun z => h901 d bad u17 x0 z x1
  have u73 : (¬ (w 18 = .A)) := fun z => h776 d bad z x0 u72 u70 u82
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad u7 z u9)
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h871 d bad z u7 u134 x1
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h889 d bad z u7 x0 x1)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h274 d bad x0 z u143
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad u60 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h834 d bad z u67
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h278 d bad x0 u67 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h891 d bad u7 u60 z x0 x1 u64
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  have u62 : (¬ (w 15 = .U)) := fun z => h303 d bad u53 z u151
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 u64)
  have u76 : (¬ (w 18 = .G)) := fun z => h777 d bad z u61 u72 u67 u70
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 u76)
  have u69 : (¬ (w 17 = .A)) := fun z => h835 d bad z u74
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h255 d bad u45 u74 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h282 d bad x0 u71 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h921 d bad z x0 x1
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h861 d bad u27 u145 u139 z u17 u7 u134 x1)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h105 d bad u7 u28 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h810 d bad z u35
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h399 d bad z u101 u131 u134 u139 u145
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h760 d bad u17 u32 u27 u10 z u7)
  exact h72 d bad x1 u29 u93

private theorem h923 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .G) → (¬ (w 6 = .C)) → (w 1 = .C) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x3 z
  have u52 : (¬ (w 12 = .G)) := fun z => h922 d bad z x3
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u72 : (¬ (w 17 = .G)) := fun z => h920 d bad z x3
  have u17 : (¬ (w 4 = .A)) := fun z => h916 d bad z x3
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x3 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x3
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x3 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u71 : (¬ (w 17 = .C)) := fun z => h837 d bad z x0
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h285 d bad u51 x0 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u140 : (¬ (Compatible (w 11) (w 19))) := fun z => h856 d bad x1 z u146 u17 x2 u134 x3
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  exact h259 d bad u45 u78 u140

private theorem h925 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 18 = .U)) → (¬ (w 18 = .A)) → (¬ (w 6 = .C)) → (w 1 = .C) → (w 0 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u76 : (¬ (w 18 = .G)) := fun z => h923 d bad z x2 x3 x4
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x4 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x4 z
  have u52 : (¬ (w 12 = .G)) := fun z => h922 d bad z x4
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u60 : (¬ (w 14 = .G)) := fun z => h858 d bad z u51 x3 x4
  have u64 : (¬ (w 15 = .G)) := fun z => h906 d bad z u51 x4
  have u72 : (¬ (w 17 = .G)) := fun z => h920 d bad z x4
  have u17 : (¬ (w 4 = .A)) := fun z => h916 d bad z x4
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x4 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x4
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x4 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u58 : (¬ (w 14 = .U)) := fun z => h874 d bad z u53
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h19 d bad x1 x0 z u76)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h910 d bad u75 z u70)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h536 d bad z u69
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h259 d bad u45 u78 z)
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h873 d bad u58 u57 x0 u78 u72 u76 u64 u60 z x4)
  exact h856 d bad x2 u140 u146 u17 x3 u134 x4

private theorem h926 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .U) → (w 0 = .U) → False := by
  intro x0 x1
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x1 z
  have u52 : (¬ (w 12 = .G)) := fun z => h922 d bad z x1
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u72 : (¬ (w 17 = .G)) := fun z => h920 d bad z x1
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x1
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x1 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u69 : (¬ (w 17 = .A)) := fun z => h835 d bad z x0
  have u153 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h311 d bad u53 x0 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  have u147 : (¬ (Compatible (w 12) (w 19))) := fun z => h463 d bad z u153
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad u71 z)
  exact h289 d bad u51 u80 u147

private theorem h927 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .A) → (¬ (w 14 = .G)) → (w 0 = .U) → False := by
  intro x0 x1 x2
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x2 z
  have u52 : (¬ (w 12 = .G)) := fun z => h922 d bad z x2
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u64 : (¬ (w 15 = .G)) := fun z => h906 d bad z u51 x2
  have u72 : (¬ (w 17 = .G)) := fun z => h920 d bad z x2
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x2
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x2 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u58 : (¬ (w 14 = .U)) := fun z => h874 d bad z u53
  have u78 : (¬ (w 19 = .U)) := fun z => h839 d bad x0 z
  have u69 : (¬ (w 17 = .A)) := fun z => h51 d bad z u78
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad u71 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h517 d bad u71 z
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d bad z u58 u59 x1)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h511 d bad z u59 x1 u64)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad u57 z)
  have u160 : (Compatible (w 15) (w 19)) := Classical.byContradiction (fun z => h341 d bad u63 u80 z)
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h352 d bad u66 x0 z)
  exact h482 d bad u160 u163

private theorem h928 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 17 = .A)) → (¬ (w 18 = .A)) → (w 0 = .U) → False := by
  intro x0 x1 x2
  have u74 : (¬ (w 18 = .U)) := fun z => h926 d bad z x2
  have u72 : (¬ (w 17 = .G)) := fun z => h920 d bad z x2
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x2
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x2 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x2 z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x2 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u75 : (¬ (w 18 = .C)) := fun z => h910 d bad z x0 u70
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad x0 u70 z u72)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h19 d bad x1 u74 u75 z)
  exact h837 d bad u71 u76

private theorem h929 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (w 0 = .U) → False := by
  intro x0 x1
  have u74 : (¬ (w 18 = .U)) := fun z => h926 d bad z x1
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x1 z
  have u52 : (¬ (w 12 = .G)) := fun z => h922 d bad z x1
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u64 : (¬ (w 15 = .G)) := fun z => h906 d bad z u51 x1
  have u72 : (¬ (w 17 = .G)) := fun z => h920 d bad z x1
  have u17 : (¬ (w 4 = .A)) := fun z => h916 d bad z x1
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x1 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x1
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x1 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h235 d bad u41 u82 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h874 d bad z u53
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h39 d bad u45 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x1
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h764 d bad x0 z u9)
  have u60 : (¬ (w 14 = .G)) := fun z => h858 d bad z u51 x0 x1
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h28 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h223 d bad u37 u86 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h686 d bad z u17 u37 x0
  have u73 : (¬ (w 18 = .A)) := fun z => h927 d bad z u60 x1
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h925 d bad u74 u73 z x0 x1)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad u27 z
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad u27 z
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h113 d bad x0 u36 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad u14 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h148 d bad u10 z u112
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h68 d bad x1 u21 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h749 d bad u31 u32 u29 u10 x0 z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h97 d bad x0 u20 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h928 d bad z u73 x1)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h536 d bad z u69
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h259 d bad u45 u78 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h396 d bad u92 u99 u131 u134 u140 z
  have u76 : (¬ (w 18 = .G)) := fun z => h285 d bad u51 z u146
  exact h845 d bad u76 u146 u74 u78 u72 u59 u60 u64 u58 u53 u48 u47

private theorem h930 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (Compatible (w 12) (w 18)) → (w 0 = .U) → False := by
  intro x0 x1 x2
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x2 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x2 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x2
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u72 : (¬ (w 17 = .G)) := fun z => h920 d bad z x2
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x2 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x2 z
  have u7 : (¬ (w 1 = .C)) := fun z => h929 d bad z x2
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h885 d bad u8 z x2
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h259 d bad u45 u78 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad x0 z
  exact h892 d bad x0 u32 u8 u140 x1 x2

private theorem h931 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 18)) → (w 0 = .U) → False := by
  intro x0 x1
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x1 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x1 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x1 z
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x1
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u72 : (¬ (w 17 = .G)) := fun z => h920 d bad z x1
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x1 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x1 z
  have u7 : (¬ (w 1 = .C)) := fun z => h929 d bad z x1
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h885 d bad u8 z x1
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h259 d bad u45 u78 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h658 d bad z x1
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad u8 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad u8 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h152 d bad u10 u45 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h651 d bad z u10
  have u13 : (¬ (w 3 = .A)) := fun z => h649 d bad z u10
  have u52 : (¬ (w 12 = .G)) := fun z => h922 d bad z x1
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h130 d bad u8 u51 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h916 d bad z x1
  have u31 : (¬ (w 7 = .C)) := fun z => h893 d bad z u8 u140 x0 x1
  have u28 : (¬ (w 6 = .G)) := fun z => h663 d bad z u31 u107 u41 u113 u10 u8 u17
  have u27 : (¬ (w 6 = .C)) := fun z => h930 d bad z x0 x1
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h667 d bad u31 u27 u107 z u41 u113 u10 u8 u17)
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h652 d bad u19 z u13)
  exact h592 d bad u14 u26

private theorem h932 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .U) → False := by
  intro x0
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h24 d bad x0 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h780 d bad x0 z
  have u47 : (¬ (w 11 = .C)) := fun z => h381 d bad x0 z
  have u48 : (¬ (w 11 = .G)) := fun z => h382 d bad x0 z
  have u46 : (¬ (w 11 = .U)) := fun z => h573 d bad x0 z
  have u56 : (¬ (w 13 = .G)) := fun z => h679 d bad z x0
  have u6 : (¬ (w 1 = .U)) := fun z => h792 d bad z u41
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u54 : (¬ (w 13 = .U)) := fun z => h857 d bad z u45
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad u53 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h874 d bad z u53
  have u70 : (¬ (w 17 = .U)) := fun z => h875 d bad z u53
  have u72 : (¬ (w 17 = .G)) := fun z => h920 d bad z x0
  have u52 : (¬ (w 12 = .G)) := fun z => h922 d bad z x0
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h600 d bad u47 z u52 u48)
  have u64 : (¬ (w 15 = .G)) := fun z => h906 d bad z u51 x0
  have u74 : (¬ (w 18 = .U)) := fun z => h926 d bad z x0
  have u7 : (¬ (w 1 = .C)) := fun z => h929 d bad z x0
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h885 d bad u8 z x0
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h536 d bad z u69
  have u73 : (¬ (w 18 = .A)) := fun z => h839 d bad z u78
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h931 d bad z x0
  have u76 : (¬ (w 18 = .G)) := fun z => h285 d bad u51 z u146
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h19 d bad u73 u74 z u76)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h873 d bad u58 u57 u74 u78 u72 u76 u64 z u146 x0)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h322 d bad u60 u75 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad u60 z
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h269 d bad u51 u60 z)
  have u158 : (¬ (Compatible (w 15) (w 17))) := fun z => h473 d bad u155 z
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u62 : (¬ (w 15 = .U)) := fun z => h332 d bad z u69 u158
  have u61 : (¬ (w 15 = .A)) := fun z => h343 d bad z u82 u161
  exact h16 d bad u61 u62 u63 u64

private theorem h933 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .A) → False := by
  intro x0
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  exact h693 d bad x0 u2

private theorem h934 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (¬ (w 7 = .C)) → (Compatible (w 2) (w 11)) → (¬ (w 6 = .U)) → (¬ (w 3 = .U)) → (w 9 = .U) → (Compatible (w 1) (w 12)) → (w 10 = .U) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h652 d bad x0 x4 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h565 d bad z u13
  have u117 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h167 d bad u13 x7 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 x3 x8 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u119 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h177 d bad x0 u28 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h810 d bad z u35
  have u115 : (¬ (Compatible (w 3) (w 7))) := fun z => h437 d bad z u119
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h426 d bad x6 x2 u117 u119 z
  have u30 : (¬ (w 7 = .U)) := fun z => h159 d bad u13 z u115
  have u29 : (¬ (w 7 = .A)) := fun z => h211 d bad z x5 u128
  exact h8 d bad u29 u30 x1 u32

private theorem h935 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .A) → (¬ (w 4 = .C)) → (¬ (w 4 = .A)) → (w 2 = .A) → (w 1 = .G) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z x3
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z x3
  have u18 : (¬ (w 4 = .U)) := fun z => h795 d bad x0 z
  have u25 : (¬ (w 6 = .A)) := fun z => h565 d bad z x0
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad x2 u18 x1 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 x5 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h797 d bad z u20
  have u16 : (¬ (w 3 = .G)) := fun z => h614 d bad u28 z
  exact h558 d bad u14 x1 u16 x5 u26 u15 x3 x4

private theorem h937 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → (w 17 = .A) → False := by
  intro x0 x1
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad x1 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad x0 z)
  have u152 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h308 d bad x0 x1 z)
  have u168 : (Compatible (w 19) (w 20)) := Classical.byContradiction (fun z => h372 d bad u78 u81 z)
  exact h470 d bad u152 u168

private theorem h938 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .A) → (w 11 = .U) → False := by
  intro x0 x1
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad x1 z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h43 d bad x0 z)
  have u136 : (Compatible (w 11) (w 13)) := Classical.byContradiction (fun z => h244 d bad x1 x0 z)
  have u169 : (Compatible (w 20) (w 21)) := Classical.byContradiction (fun z => h376 d bad u82 u85 z)
  exact h450 d bad u136 u169

private theorem h940 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 15 = .C)) → (¬ (w 15 = .G)) → (¬ (w 14 = .G)) → (w 19 = .A) → (¬ (w 17 = .G)) → (w 12 = .C) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x5 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x5 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x5
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x5 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h511 d bad x0 z x2 x1)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad u59 z)
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h519 d bad u59 x6 x4 z)
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h277 d bad x5 u68 z)
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z u163
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  have u62 : (¬ (w 15 = .U)) := fun z => h340 d bad z x3 u160
  have u61 : (¬ (w 15 = .A)) := fun z => h304 d bad u54 z u151
  exact h16 d bad u61 u62 x0 x1

private theorem h941 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (w 13 = .U) → False := by
  intro x0 x1
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad x1 z)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u150 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h300 d bad x1 x0 z)
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h356 d bad u66 u81 z)
  exact h467 d bad u150 u164

private theorem h942 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .G)) → (w 17 = .U) → (¬ (w 17 = .G)) → (w 12 = .C) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u58 : (¬ (w 14 = .U)) := fun z => h524 d bad z x1
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x3 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x3 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x3
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u57 : (¬ (w 14 = .A)) := fun z => h941 d bad z u54
  have u64 : (¬ (w 15 = .G)) := fun z => h769 d bad z u58 u57
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad x1 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z x0)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h940 d bad z u64 x0 u77 x2 x3 x4)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad u59 z)
  exact h833 d bad u63 u68

private theorem h943 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (¬ (w 17 = .G)) → (¬ (w 3 = .G)) → (w 1 = .G) → (w 12 = .C) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x4
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x4 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x3 z
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x3 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x4 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x4 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u57 : (¬ (w 14 = .A)) := fun z => h941 d bad z u54
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h524 d bad z x0
  have u64 : (¬ (w 15 = .G)) := fun z => h769 d bad z u58 u57
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h942 d bad z x0 x1 x4 x5)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad u60 z
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h269 d bad x4 u60 z)
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u137 : (¬ (Compatible (w 11) (w 15))) := fun z => h635 d bad x2 u131 x3 u134 u1 z u142
  have u62 : (¬ (w 15 = .U)) := fun z => h344 d bad z u81 u161
  have u61 : (¬ (w 15 = .A)) := fun z => h248 d bad u46 z u137
  exact h16 d bad u61 u62 u63 u64

private theorem h944 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (¬ (w 3 = .G)) → (w 1 = .G) → (w 12 = .C) → False := by
  intro x0 x1 x2 x3
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x3
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x2 z
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x2 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x3 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x3 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad x0 z
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h269 d bad x3 x0 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h834 d bad z u67
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u137 : (¬ (Compatible (w 11) (w 15))) := fun z => h635 d bad x1 u131 x2 u134 u1 z u142
  have u62 : (¬ (w 15 = .U)) := fun z => h344 d bad z u81 u161
  have u61 : (¬ (w 15 = .A)) := fun z => h248 d bad u46 z u137
  exact h16 d bad u61 u62 u63 u64

private theorem h945 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 17 = .G)) → (¬ (w 3 = .G)) → (w 1 = .G) → (w 12 = .C) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u60 : (¬ (w 14 = .G)) := fun z => h944 d bad z x1 x2 x3
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x3 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x3 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x3
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u57 : (¬ (w 14 = .A)) := fun z => h941 d bad z u54
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h937 d bad u54 z
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h943 d bad z x0 x1 x2 x3 x4
  have u75 : (¬ (w 18 = .C)) := fun z => h910 d bad z u69 u70
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z x0)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad u71 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h517 d bad u71 z
  have u147 : (Compatible (w 12) (w 19)) := Classical.byContradiction (fun z => h289 d bad x3 u80 z)
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h463 d bad u147 z
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z u59 u60)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad u58 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h828 d bad u58 z
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h252 d bad u46 u65 z)
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h563 d bad x2 u134 u1 u138 u85 z
  have u64 : (¬ (w 15 = .G)) := fun z => h273 d bad x3 z u143
  have u73 : (¬ (w 18 = .A)) := fun z => h312 d bad u54 z u153
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h488 d bad u80 u64 u60 u61 u57 z
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 x4)
  exact h351 d bad u65 u74 u163

private theorem h946 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .C)) → (¬ (w 4 = .A)) → (w 1 = .G) → (w 12 = .C) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x3
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x2 z
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x2 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x3 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x3 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h935 d bad z x0 x1 u9 x2 x4
  have u20 : (¬ (w 4 = .G)) := fun z => h666 d bad z u14 u13
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad x1 z x0 u20)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h63 d bad u1 u18 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h139 d bad u9 u18 z)
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u23 : (¬ (w 5 = .C)) := fun z => h102 d bad x2 z u100
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d bad z u23
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h94 d bad x2 u15 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h945 d bad z u16 x2 x3 x5)
  have u75 : (¬ (w 18 = .C)) := fun z => h838 d bad u72 z
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad x3 u72 z)
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  have u139 : (¬ (Compatible (w 11) (w 18))) := fun z => h391 d bad u91 u98 u131 u134 z u145
  have u74 : (¬ (w 18 = .U)) := fun z => h368 d bad z u81 u167
  have u73 : (¬ (w 18 = .A)) := fun z => h256 d bad u46 z u139
  exact h19 d bad u73 u74 u75 x5

private theorem h947 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (Compatible (w 2) (w 11)) → (¬ (w 6 = .U)) → (¬ (w 3 = .U)) → (w 9 = .U) → (Compatible (w 1) (w 12)) → (w 10 = .U) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h652 d bad x0 x3 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h934 d bad x0 z x1 x2 x3 x4 x5 x6 x7)
  have u25 : (¬ (w 6 = .A)) := fun z => h565 d bad z u13
  exact h750 d bad u31 x2 u25

private theorem h948 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (Compatible (w 0) (w 8)) → (Compatible (w 1) (w 7)) → (Compatible (w 9) (w 21)) → (w 12 = .C) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x4 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x4
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x4 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x4 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h838 d bad x0 z
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad x4 x0 z)
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  have u139 : (¬ (Compatible (w 11) (w 18))) := fun z => h403 d bad x1 x2 x3 u134 z u145
  have u74 : (¬ (w 18 = .U)) := fun z => h368 d bad z u81 u167
  have u73 : (¬ (w 18 = .A)) := fun z => h256 d bad u46 z u139
  exact h19 d bad u73 u74 u75 x5

private theorem h949 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .G)) → (w 18 = .U) → (¬ (w 14 = .C)) → (w 19 = .G) → (w 1 = .G) → (w 12 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x5 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x5 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x5
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x5 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u57 : (¬ (w 14 = .A)) := fun z => h941 d bad z u54
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z x2 x0)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad u58 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h828 d bad u58 z
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h252 d bad u46 u65 z)
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h351 d bad u65 x1 z)
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h563 d bad x4 u134 u1 u138 u85 z
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h488 d bad x3 z x0 u61 u57 u163)
  exact h273 d bad x5 u64 u143

private theorem h950 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 1 = .G) → (w 12 = .C) → False := by
  intro x0 x1 x2
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x2
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x2 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x2 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad x0 z
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h269 d bad x2 x0 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h834 d bad z u67
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u137 : (¬ (Compatible (w 11) (w 15))) := fun z => h636 d bad x1 u134 u1 z u85 u142
  have u62 : (¬ (w 15 = .U)) := fun z => h344 d bad z u81 u161
  have u61 : (¬ (w 15 = .A)) := fun z => h248 d bad u46 z u137
  exact h16 d bad u61 u62 u63 u64

private theorem h951 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 12 = .C) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x1 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x1 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x1
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u69 : (¬ (w 17 = .A)) := fun z => h937 d bad u54 z
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x0 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x0 z
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h130 d bad x0 x1 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z u9
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h151 d bad u9 u46 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h947 d bad z u113 u26 u14 u38 u107 u42 x2
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h946 d bad u19 z x0 x1 x2 x3)
  have u122 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h187 d bad u17 u38 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h412 d bad z u122
  have u15 : (¬ (w 3 = .C)) := fun z => h94 d bad x0 z u98
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h558 d bad u14 u19 z x2 u26 u15 u9 x0)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h614 d bad z u16
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h554 d bad u16 z u14 u26 x2 u15 u9 x0)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x2 u28)
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x2 u28
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h551 d bad u23 u121 u30 u26 z x2)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h110 d bad x0 u31 z)
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h75 d bad u1 u34 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h948 d bad z u94 u102 u131 x1 x3
  have u60 : (¬ (w 14 = .G)) := fun z => h950 d bad z x0 x1
  have u70 : (¬ (w 17 = .U)) := fun z => h942 d bad u60 z u72 x1 x3
  have u75 : (¬ (w 18 = .C)) := fun z => h910 d bad z u69 u70
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad u71 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h517 d bad u71 z
  have u147 : (Compatible (w 12) (w 19)) := Classical.byContradiction (fun z => h289 d bad x1 u80 z)
  have u74 : (¬ (w 18 = .U)) := fun z => h949 d bad u60 z u59 u80 x0 x1
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h463 d bad u147 z
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 u75 x3)
  exact h312 d bad u54 u73 u153

private theorem h952 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (¬ (w 18 = .U)) → (w 1 = .C) → (w 12 = .C) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x3
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h764 d bad x2 u10 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x3 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x3 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h937 d bad u54 z
  have u5 : (¬ (w 1 = .A)) := fun z => h486 d bad z u4 u3
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h524 d bad x0 z
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h252 d bad u46 u65 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h910 d bad z u69 u70
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z x1 u75 x4)
  have u153 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h312 d bad u54 u73 z)
  have u147 : (¬ (Compatible (w 12) (w 19))) := fun z => h463 d bad z u153
  have u80 : (¬ (w 19 = .G)) := fun z => h289 d bad x3 z u147
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u63 : (¬ (w 15 = .C)) := fun z => h575 d bad u73 z u71 x0
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h510 d bad x0 u63 z)
  have u143 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h273 d bad x3 u64 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h572 d bad u1 z u5 u138 u85 u143 u81
  have u16 : (¬ (w 3 = .G)) := fun z => h569 d bad z u131 x2 u134 u1 u138 u143
  exact h568 d bad u16 u15 u131 x2 u134 u1 u138 u143

private theorem h953 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .A)) → (Compatible (w 12) (w 17)) → (Compatible (w 11) (w 18)) → (Compatible (w 9) (w 21)) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x6
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h764 d bad x4 u10 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z u9
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h750 d bad z u26 x0
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad x0 u26 x7 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h105 d bad x4 u28 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h810 d bad z u35
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h399 d bad z u101 x3 x5 x2 x1
  have u29 : (¬ (w 7 = .A)) := fun z => h211 d bad z u38 u128
  have u30 : (¬ (w 7 = .U)) := fun z => h71 d bad x6 z u93
  exact h8 d bad u29 u30 u31 u32

private theorem h954 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (w 7 = .C) → (¬ (w 3 = .A)) → (w 2 = .A) → (w 1 = .C) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z x3
  have u20 : (¬ (w 4 = .G)) := fun z => h666 d bad z u14 x2
  have u19 : (¬ (w 4 = .C)) := fun z => h652 d bad z u14 x2
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z x3
  have u18 : (¬ (w 4 = .U)) := fun z => h641 d bad z x0 x3 x4
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad x2 u14 z x0)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z u18 u19 u20)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad u15 z)
  exact h638 d bad x1 x5 u24 u17 u26

private theorem h955 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 18 = .C)) → (¬ (w 17 = .C)) → (¬ (w 18 = .U)) → (w 12 = .C) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x3
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x3 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u6 : (¬ (w 1 = .U)) := fun z => h779 d bad u1 z
  have u5 : (¬ (w 1 = .A)) := fun z => h486 d bad z u4 u3
  have u8 : (¬ (w 1 = .G)) := fun z => h951 d bad z x3 x4 x5
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h764 d bad u7 u10 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x3 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x3 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h937 d bad u54 z
  have u70 : (¬ (w 17 = .U)) := fun z => h518 d bad z x0 x5
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z x2 x0 x5)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad u69 u70 x1 z)
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h256 d bad u46 u73 z)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad x3 u72 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h953 d bad z u145 u139 u131 u7 u134 u1 x4)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h803 d bad u25 z
  have u13 : (¬ (w 3 = .A)) := fun z => h565 d bad u25 z
  have u29 : (¬ (w 7 = .A)) := fun z => h807 d bad z u34
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h75 d bad u1 u34 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h652 d bad z u14 u13
  have u20 : (¬ (w 4 = .G)) := fun z => h666 d bad z u14 u13
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h948 d bad u72 u94 z u131 x3 x5
  have u32 : (¬ (w 7 = .G)) := fun z => h109 d bad u7 z u102
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h954 d bad z u31 u13 u9 u7 x4)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h93 d bad u7 u16 z)
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h391 d bad z u98 u131 u134 u139 u145
  have u17 : (¬ (w 4 = .A)) := fun z => h187 d bad z u38 u122
  have u18 : (¬ (w 4 = .U)) := fun z => h63 d bad u1 z u91
  exact h5 d bad u17 u18 u19 u20

private theorem h956 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .G)) → (¬ (w 18 = .U)) → (w 12 = .C) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x2
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u6 : (¬ (w 1 = .U)) := fun z => h779 d bad u1 z
  have u5 : (¬ (w 1 = .A)) := fun z => h486 d bad z u4 u3
  have u8 : (¬ (w 1 = .G)) := fun z => h951 d bad z x2 x3 x4
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u58 : (¬ (w 14 = .U)) := fun z => h952 d bad z x1 u7 x2 x4
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x2 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x2 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u57 : (¬ (w 14 = .A)) := fun z => h941 d bad z u54
  have u69 : (¬ (w 17 = .A)) := fun z => h937 d bad u54 z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z x0)
  have u71 : (¬ (w 17 = .C)) := fun z => h517 d bad z u59
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h955 d bad z u71 x1 x2 x3 x4)
  have u72 : (¬ (w 17 = .G)) := fun z => h838 d bad z u75
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h910 d bad u75 u69 z)
  exact h942 d bad x0 u70 u72 x2 x4

private theorem h957 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 18 = .U)) → (w 12 = .C) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x1
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u6 : (¬ (w 1 = .U)) := fun z => h779 d bad u1 z
  have u5 : (¬ (w 1 = .A)) := fun z => h486 d bad z u4 u3
  have u8 : (¬ (w 1 = .G)) := fun z => h951 d bad z x1 x2 x3
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h764 d bad u7 u10 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x1 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x1 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u57 : (¬ (w 14 = .A)) := fun z => h941 d bad z u54
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h952 d bad z x0 u7 x1 x3
  have u64 : (¬ (w 15 = .G)) := fun z => h769 d bad z u58 u57
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h956 d bad z x0 x1 x2 x3)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad u60 z
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h269 d bad x1 u60 z)
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u62 : (¬ (w 15 = .U)) := fun z => h344 d bad z u81 u161
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 u64)
  have u137 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h248 d bad u46 u61 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h637 d bad z u131 u7 u134 u1 u137 u142
  have u17 : (¬ (w 4 = .A)) := fun z => h643 d bad z u131 u7 u134 u1 u137 u142
  have u20 : (¬ (w 4 = .G)) := fun z => h644 d bad z u131 u7 u134 u1 u137 u142
  have u18 : (¬ (w 4 = .U)) := fun z => h641 d bad z u16 u9 u7
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d bad u17 u18 z u20)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h567 d bad u19 z u9 u7)
  have u31 : (¬ (w 7 = .C)) := fun z => h806 d bad u28 z
  exact h642 d bad u28 u31 u131 u7 u134 u1 u137 u142

private theorem h958 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 1 = .C) → (w 12 = .C) → False := by
  intro x0 x1 x2
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x2
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h764 d bad x1 u10 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x2 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x2 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad x0 z
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h269 d bad x2 x0 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h834 d bad z u67
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u62 : (¬ (w 15 = .U)) := fun z => h344 d bad z u81 u161
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 u64)
  have u137 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h248 d bad u46 u61 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h637 d bad z u131 x1 u134 u1 u137 u142
  have u17 : (¬ (w 4 = .A)) := fun z => h643 d bad z u131 x1 u134 u1 u137 u142
  have u20 : (¬ (w 4 = .G)) := fun z => h644 d bad z u131 x1 u134 u1 u137 u142
  have u18 : (¬ (w 4 = .U)) := fun z => h641 d bad z u16 u9 x1
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d bad u17 u18 z u20)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h567 d bad u19 z u9 x1)
  have u31 : (¬ (w 7 = .C)) := fun z => h806 d bad u28 z
  exact h642 d bad u28 u31 u131 x1 u134 u1 u137 u142

private theorem h959 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x0
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x0 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad x0 z
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x0 z
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u5 : (¬ (w 1 = .A)) := fun z => h486 d bad z u4 u3
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h779 d bad u1 z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h937 d bad u54 z
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h941 d bad z u54
  have u8 : (¬ (w 1 = .G)) := fun z => h951 d bad z x0 x1 x2
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h764 d bad u7 u10 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h957 d bad z x0 x1 x2)
  have u77 : (¬ (w 19 = .A)) := fun z => h840 d bad u74 z
  have u167 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h368 d bad u74 u81 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h52 d bad z u77
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h458 d bad z u167
  have u72 : (¬ (w 17 = .G)) := fun z => h281 d bad x0 z u145
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad u71 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h517 d bad u71 z
  have u60 : (¬ (w 14 = .G)) := fun z => h958 d bad z u7 x0
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z u59 u60)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad u58 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h828 d bad u58 z
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h252 d bad u46 u65 z)
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h351 d bad u65 u74 z)
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h488 d bad u80 z u60 u61 u57 u163)
  have u143 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h273 d bad x0 u64 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h572 d bad u1 z u5 u138 u85 u143 u81
  have u16 : (¬ (w 3 = .G)) := fun z => h569 d bad z u131 u7 u134 u1 u138 u143
  exact h568 d bad u16 u15 u131 u7 u134 u1 u138 u143

private theorem h960 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .U) → (¬ (w 17 = .U)) → (w 16 = .A) → (w 15 = .G) → (¬ (w 17 = .A)) → (w 20 = .A) → (w 12 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u167 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h368 d bad x0 x5 z)
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h351 d bad x2 x0 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h458 d bad z u167
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z u163
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad x6 z u145
  have u79 : (¬ (w 19 = .C)) := fun z => h342 d bad x3 z u160
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h18 d bad x4 x1 u71 z)
  exact h54 d bad u72 u79

private theorem h961 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 13 = .U) → (w 12 = .G) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3
  have u57 : (¬ (w 14 = .A)) := fun z => h941 d bad z x1
  have u69 : (¬ (w 17 = .A)) := fun z => h937 d bad x1 z
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad x1 z)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h769 d bad x0 z u57)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad u58 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h524 d bad u58 z
  have u75 : (¬ (w 18 = .C)) := fun z => h910 d bad z u69 u70
  have u74 : (¬ (w 18 = .U)) := fun z => h960 d bad z u70 u65 x0 u69 u81 x2
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 u75 x3)
  have u153 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h312 d bad x1 u73 z)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h320 d bad u58 u73 z)
  have u147 : (¬ (Compatible (w 12) (w 19))) := fun z => h463 d bad z u153
  have u158 : (¬ (Compatible (w 15) (w 17))) := fun z => h473 d bad u155 z
  have u79 : (¬ (w 19 = .C)) := fun z => h290 d bad x2 z u147
  have u71 : (¬ (w 17 = .C)) := fun z => h334 d bad x0 z u158
  have u72 : (¬ (w 17 = .G)) := fun z => h54 d bad z u79
  exact h18 d bad u69 u70 u71 u72

private theorem h962 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (¬ (w 3 = .G)) → (¬ (w 15 = .G)) → (w 12 = .G) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h782 d bad z x4
  have u44 : (¬ (w 10 = .G)) := fun z => h793 d bad x4 z
  have u3 : (¬ (w 0 = .C)) := fun z => h25 d bad z u44
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u48 : (¬ (w 11 = .G)) := fun z => h380 d bad u1 z
  have u56 : (¬ (w 13 = .G)) := fun z => h747 d bad z u48 u47
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h764 d bad x4 u10 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h486 d bad z u4 u3
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h510 d bad x0 z x2)
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h252 d bad u46 u65 z)
  have u143 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h274 d bad x3 u63 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h572 d bad u1 z u5 u138 u85 u143 u81
  exact h568 d bad x1 u15 u131 x4 u134 u1 u138 u143

private theorem h963 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (¬ (w 15 = .G)) → (¬ (w 4 = .C)) → (w 12 = .G) → (w 1 = .C) → (¬ (w 14 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h782 d bad z x4
  have u44 : (¬ (w 10 = .G)) := fun z => h793 d bad x4 z
  have u3 : (¬ (w 0 = .C)) := fun z => h25 d bad z u44
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u48 : (¬ (w 11 = .G)) := fun z => h380 d bad u1 z
  have u56 : (¬ (w 13 = .G)) := fun z => h747 d bad z u48 u47
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h941 d bad z u54
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h764 d bad x4 u10 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h641 d bad z x0 u9 x4
  have u58 : (¬ (w 14 = .U)) := fun z => h962 d bad z x0 x1 x3 x4
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z x5)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad u59 z)
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h270 d bad x3 u59 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h833 d bad z u68
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u62 : (¬ (w 15 = .U)) := fun z => h344 d bad z u81 u161
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 x1)
  have u137 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h248 d bad u46 u61 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h643 d bad z u131 x4 u134 u1 u137 u142
  have u20 : (¬ (w 4 = .G)) := fun z => h644 d bad z u131 x4 u134 u1 u137 u142
  exact h5 d bad u17 u18 x2 u20

private theorem h964 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (w 3 = .G) → (¬ (w 15 = .G)) → (w 12 = .G) → (w 1 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h782 d bad z x4
  have u44 : (¬ (w 10 = .G)) := fun z => h793 d bad x4 z
  have u3 : (¬ (w 0 = .C)) := fun z => h25 d bad z u44
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u48 : (¬ (w 11 = .G)) := fun z => h380 d bad u1 z
  have u56 : (¬ (w 13 = .G)) := fun z => h747 d bad z u48 u47
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h764 d bad x4 u10 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad x0 z)
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h270 d bad x3 x0 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h833 d bad z u68
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u137 : (¬ (Compatible (w 11) (w 15))) := fun z => h637 d bad x1 u131 x4 u134 u1 z u142
  have u62 : (¬ (w 15 = .U)) := fun z => h344 d bad z u81 u161
  have u61 : (¬ (w 15 = .A)) := fun z => h248 d bad u46 z u137
  exact h16 d bad u61 u62 u63 x2

private theorem h965 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (¬ (w 14 = .G)) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h959 d bad z x2 x3
  have u4 : (¬ (w 0 = .G)) := fun z => h782 d bad z x0
  have u44 : (¬ (w 10 = .G)) := fun z => h793 d bad x0 z
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u3 : (¬ (w 0 = .C)) := fun z => h25 d bad z u44
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h380 d bad u1 z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u56 : (¬ (w 13 = .G)) := fun z => h747 d bad z u48 u47
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h600 d bad u47 u51 z u48)
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h764 d bad x0 u10 z)
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h129 d bad x0 u52 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h938 d bad z u46
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z u9
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h151 d bad u9 u46 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h947 d bad z u113 u26 u14 u38 u107 u42 x2
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h14 d bad u53 z u55 u56)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h941 d bad z u54
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h961 d bad z u54 u52 x3
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h963 d bad z u64 u19 u52 x0 x1)
  have u59 : (¬ (w 14 = .C)) := fun z => h964 d bad z u16 u64 u52 x0
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z u59 x1)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h511 d bad z u59 x1 u64)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad u58 z)
  have u143 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h274 d bad u52 u63 z)
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h252 d bad u46 u65 z)
  exact h569 d bad u16 u131 x0 u134 u1 u138 u143

private theorem h966 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 15 = .C) → (w 16 = .A) → (w 20 = .A) → (¬ (w 1 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h813 d bad z x0
  have u87 : (¬ (w 21 = .C)) := fun z => h826 d bad x0 z
  have u143 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h274 d bad x0 x1 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u48 : (¬ (w 11 = .G)) := fun z => h42 d bad z u87
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h252 d bad u46 x2 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h486 d bad z u4 u3
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h779 d bad u1 z
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 x3 z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 x4 z)
  exact h563 d bad u8 u134 u1 u138 u85 u143

private theorem h967 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (¬ (w 15 = .G)) → (w 20 = .A) → (¬ (w 1 = .C)) → (¬ (w 14 = .G)) → (¬ (w 12 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u50 : (¬ (w 12 = .U)) := fun z => h820 d bad z x2
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h623 d bad z x0
  have u53 : (¬ (w 13 = .A)) := fun z => h874 d bad x0 z
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h510 d bad x0 z x1)
  have u52 : (¬ (w 12 = .G)) := fun z => h966 d bad z u63 u65 x2 x3
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 x5 u52)
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h267 d bad u49 x0 z)
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u84 : (¬ (w 20 = .G)) := fun z => h345 d bad u63 z u161
  have u55 : (¬ (w 13 = .C)) := fun z => h45 d bad z u84
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h626 d bad u49 z u55)
  have u136 : (Compatible (w 11) (w 13)) := Classical.byContradiction (fun z => h598 d bad u49 u55 u59 x4 u53 x0 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u169 : (¬ (Compatible (w 20) (w 21))) := fun z => h450 d bad u136 z
  have u88 : (¬ (w 21 = .G)) := fun z => h377 d bad u83 z u169
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h600 d bad u47 x5 u52 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h380 d bad z u48
  have u137 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h250 d bad u48 u63 z)
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  exact h597 d bad u3 u137 u87 u83 u142

private theorem h968 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (w 11 = .G) → False := by
  intro x0 x1
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x1 z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u136 : (Compatible (w 11) (w 13)) := Classical.byContradiction (fun z => h246 d bad x1 x0 z)
  have u169 : (Compatible (w 20) (w 21)) := Classical.byContradiction (fun z => h378 d bad u84 u87 z)
  exact h450 d bad u136 u169

private theorem h969 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .C) → (¬ (w 13 = .C)) → (¬ (w 14 = .U)) → (w 20 = .A) → (¬ (w 14 = .G)) → (¬ (w 12 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u68 : (¬ (w 16 = .G)) := fun z => h833 d bad x0 z
  have u164 : (¬ (Compatible (w 16) (w 20))) := fun z => h502 d bad x0 x1 x5 z
  have u59 : (¬ (w 14 = .C)) := fun z => h49 d bad z u68
  have u66 : (¬ (w 16 = .U)) := fun z => h356 d bad z x3 u164
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d bad z x2 u59 x4)
  exact h47 d bad u57 u66

private theorem h970 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (¬ (w 14 = .U)) → (¬ (w 15 = .G)) → (w 20 = .A) → (¬ (w 14 = .G)) → (¬ (w 12 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u50 : (¬ (w 12 = .U)) := fun z => h820 d bad z x3
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x0 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h826 d bad z u87
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 x5 u52)
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z x0
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h626 d bad u49 z u55)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h969 d bad z u55 x1 x3 x4 x5
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h511 d bad u63 z x4 x2)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad u59 z)
  have u150 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h302 d bad u56 u59 z)
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h358 d bad u68 u83 z)
  exact h467 d bad u150 u164

private theorem h971 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 11 = .C)) → (¬ (w 15 = .G)) → (w 20 = .A) → (¬ (w 1 = .C)) → (¬ (w 14 = .G)) → (¬ (w 12 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u58 : (¬ (w 14 = .U)) := fun z => h967 d bad z x1 x2 x3 x4 x5
  have u48 : (¬ (w 11 = .G)) := fun z => h970 d bad z u58 x1 x2 x4 x5
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z x0 u45
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h600 d bad x0 x5 z u48)
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 x0
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z x0 u48)
  have u63 : (¬ (w 15 = .C)) := fun z => h969 d bad z u55 u58 x2 x4 x5
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h511 d bad u63 z x4 x1)
  have u5 : (¬ (w 1 = .A)) := fun z => h486 d bad z u4 u3
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h270 d bad u52 u59 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h779 d bad u1 z
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 x2 z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 x3 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h344 d bad z x2 u161
  have u137 : (¬ (Compatible (w 11) (w 15))) := fun z => h636 d bad u8 u134 u1 z u85 u142
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 x1)
  exact h248 d bad u46 u61 u137

private theorem h972 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .C)) → (w 12 = .A) → (w 11 = .C) → False := by
  intro x0 x1 x2
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x2 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h626 d bad x1 z x0)
  have u136 : (Compatible (w 11) (w 13)) := Classical.byContradiction (fun z => h708 d bad x2 x0 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u169 : (¬ (Compatible (w 20) (w 21))) := fun z => h450 d bad u136 z
  exact h377 d bad u83 u88 u169

private theorem h973 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (w 11 = .C) → False := by
  intro x0 x1
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x1 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u136 : (Compatible (w 11) (w 13)) := Classical.byContradiction (fun z => h245 d bad x1 x0 z)
  have u169 : (Compatible (w 20) (w 21)) := Classical.byContradiction (fun z => h377 d bad u83 u88 z)
  exact h450 d bad u136 u169

private theorem h974 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (w 20 = .G) → (w 12 = .A) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h279 d bad x2 x0 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h518 d bad x0 z x3)
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  exact h369 d bad u75 x1 u167

private theorem h975 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 15)) → (Compatible (w 11) (w 16)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (w 21 = .G) → (¬ (w 1 = .C)) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h794 d bad z u43
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x3
  have u6 : (¬ (w 1 = .U)) := fun z => h724 d bad z x0 x2 x3 x1 x4
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 x5 u8)
  have u10 : (¬ (w 2 = .U)) := fun z => h783 d bad u5 z
  have u38 : (¬ (w 9 = .U)) := fun z => h787 d bad u5 z
  have u9 : (¬ (w 2 = .A)) := fun z => h27 d bad z u38
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h225 d bad u39 x4 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h736 d bad z u131 u5 x0 x2 x3 x1
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h731 d bad z u131 x1 u5 x0 x2 x3)
  have u35 : (¬ (w 8 = .C)) := fun z => h810 d bad u32 z
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 u39 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h38 d bad z u35
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h418 d bad z u128
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x6 u28
  have u26 : (¬ (w 6 = .U)) := fun z => h103 d bad u5 z u101
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x6 u28)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h565 d bad u25 z
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h111 d bad u5 u34 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h737 d bad z u19 u13 u15 u39 u5)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h150 d bad u12 z u112
  have u20 : (¬ (w 4 = .G)) := fun z => h802 d bad z u23
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h70 d bad x3 u23 z)
  have u121 : (¬ (Compatible (w 4) (w 8))) := fun z => h551 d bad u23 z u30 u26 u31 x6
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h394 d bad u92 z u131 x2 x1 x0
  have u17 : (¬ (w 4 = .A)) := fun z => h183 d bad z u34 u121
  have u18 : (¬ (w 4 = .U)) := fun z => h95 d bad u5 z u99
  exact h5 d bad u17 u18 u19 u20

private theorem h976 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 17 = .G)) → (¬ (w 15 = .U)) → (w 14 = .C) → (¬ (w 17 = .U)) → (¬ (w 14 = .U)) → (¬ (w 15 = .G)) → (¬ (w 14 = .G)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u71 : (¬ (w 17 = .C)) := fun z => h517 d bad z x2
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z x3 u71 x0)
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h519 d bad x2 x7 x0 z)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  exact h490 d bad u78 x5 x6 x1 x4 u163

private theorem h977 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (w 13 = .C) → False := by
  intro x0 x1
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h45 d bad x1 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u152 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h309 d bad x1 x0 z)
  have u168 : (Compatible (w 19) (w 20)) := Classical.byContradiction (fun z => h373 d bad u79 u84 z)
  exact h470 d bad u152 u168

private theorem h978 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .U)) → (¬ (w 4 = .U)) → (¬ (w 6 = .G)) → (¬ (w 4 = .C)) → (w 5 = .C) → (w 2 = .G) → (w 1 = .A) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u20 : (¬ (w 4 = .G)) := fun z => h802 d bad z x4
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h5 d bad z x1 x3 u20)
  have u14 : (¬ (w 3 = .U)) := fun z => h796 d bad z u17
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z x5
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h728 d bad x2 x0 z x5 x6)
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h544 d bad z x1 u14 x3 u15 x0 x7
  exact h197 d bad x4 u32 u124

private theorem h979 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .G) → (Compatible (w 9) (w 21)) → (w 1 = .A) → (Compatible (w 12) (w 18)) → (Compatible (w 11) (w 19)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x6
  have u10 : (¬ (w 2 = .U)) := fun z => h783 d bad x2 z
  have u38 : (¬ (w 9 = .U)) := fun z => h787 d bad x2 z
  have u9 : (¬ (w 2 = .A)) := fun z => h27 d bad z u38
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h798 d bad x0 z
  have u28 : (¬ (w 6 = .G)) := fun z => h614 d bad z x0
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h70 d bad x6 u23 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x7 u28
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z x7 u28
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h396 d bad u92 z x1 x5 x4 x3
  have u18 : (¬ (w 4 = .U)) := fun z => h95 d bad x2 z u99
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h978 d bad z u18 u28 u19 u23 u12 x2 x7)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h103 d bad x2 u26 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h400 d bad z u101 x1 x5 x4 x3
  have u32 : (¬ (w 7 = .G)) := fun z => h214 d bad z u39 u128
  have u31 : (¬ (w 7 = .C)) := fun z => h74 d bad x6 z u93
  exact h8 d bad u29 u30 u31 u32

private theorem h980 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .U) → (Compatible (w 9) (w 21)) → (w 1 = .A) → (Compatible (w 12) (w 18)) → (Compatible (w 11) (w 19)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x6
  have u10 : (¬ (w 2 = .U)) := fun z => h783 d bad x2 z
  have u38 : (¬ (w 9 = .U)) := fun z => h787 d bad x2 z
  have u9 : (¬ (w 2 = .A)) := fun z => h27 d bad z u38
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h804 d bad x0 z
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h103 d bad x2 x0 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h808 d bad z u33
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h400 d bad z u101 x1 x5 x4 x3
  have u32 : (¬ (w 7 = .G)) := fun z => h214 d bad z u39 u128
  have u31 : (¬ (w 7 = .C)) := fun z => h74 d bad x6 z u93
  exact h8 d bad u29 u30 u31 u32

private theorem h981 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .C)) → (Compatible (w 9) (w 21)) → (w 1 = .A) → (Compatible (w 12) (w 18)) → (Compatible (w 11) (w 19)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u26 : (¬ (w 6 = .U)) := fun z => h980 d bad z x1 x2 x3 x4 x5 x6
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x6
  have u10 : (¬ (w 2 = .U)) := fun z => h783 d bad x2 z
  have u38 : (¬ (w 9 = .U)) := fun z => h787 d bad x2 z
  have u9 : (¬ (w 2 = .A)) := fun z => h27 d bad z u38
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u16 : (¬ (w 3 = .G)) := fun z => h979 d bad z x1 x2 x3 x4 x5 x6 x7
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h737 d bad u16 x0 z u15 u39 x2)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 x0 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h565 d bad z u13
  have u122 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h190 d bad u20 u39 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h412 d bad z u122
  have u14 : (¬ (w 3 = .U)) := fun z => h91 d bad x2 z u98
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 x7 z)
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h544 d bad z u18 u14 x0 u15 u26 x7
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h548 d bad z u18 x7 u14 x0 u15 u26)
  have u31 : (¬ (w 7 = .C)) := fun z => h750 d bad z u26 u25
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u123 : (¬ (Compatible (w 5) (w 6))) := fun z => h445 d bad u121 z
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h78 d bad x6 u35 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h549 d bad u22 u123 u124 z u26 u31 x7)
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h404 d bad u94 z x1 x5 x4 x3
  exact h107 d bad x2 u30 u102

private theorem h982 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (Compatible (w 12) (w 18)) → (Compatible (w 11) (w 19)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (w 21 = .G) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x4
  have u10 : (¬ (w 2 = .U)) := fun z => h783 d bad x0 z
  have u38 : (¬ (w 9 = .U)) := fun z => h787 d bad x0 z
  have u9 : (¬ (w 2 = .A)) := fun z => h27 d bad z u38
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h225 d bad u39 x5 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h979 d bad z u131 x0 x1 x2 x3 x4 x6
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h981 d bad z u131 x0 x1 x2 x3 x4 x6)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h66 d bad x4 u19 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h142 d bad u12 u19 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h392 d bad u91 z u131 x3 x2 x1
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u14 : (¬ (w 3 = .U)) := fun z => h91 d bad x0 z u98
  have u22 : (¬ (w 5 = .U)) := fun z => h99 d bad x0 z u100
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  exact h31 d bad u13 u22

private theorem h983 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (Compatible (w 9) (w 21)) → (w 1 = .U) → (Compatible (w 12) (w 18)) → (Compatible (w 11) (w 19)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x6
  have u9 : (¬ (w 2 = .A)) := fun z => h784 d bad x2 z
  have u37 : (¬ (w 9 = .A)) := fun z => h788 d bad x2 z
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h66 d bad x6 x0 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h142 d bad u12 x0 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h392 d bad u91 z x1 x5 x4 x3
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u13 : (¬ (w 3 = .A)) := fun z => h92 d bad x2 z u98
  have u21 : (¬ (w 5 = .A)) := fun z => h100 d bad x2 z u100
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h652 d bad x0 z u13)
  exact h32 d bad u14 u21

private theorem h984 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 7 = .C)) → (¬ (w 3 = .G)) → (Compatible (w 9) (w 21)) → (w 1 = .U) → (Compatible (w 12) (w 18)) → (Compatible (w 11) (w 19)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x7
  have u9 : (¬ (w 2 = .A)) := fun z => h784 d bad x3 z
  have u37 : (¬ (w 9 = .A)) := fun z => h788 d bad x3 z
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z x1 u15
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z x1 u15
  have u19 : (¬ (w 4 = .C)) := fun z => h983 d bad z x2 x3 x4 x5 x6 x7
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u122 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h190 d bad u20 u39 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h412 d bad z u122
  have u13 : (¬ (w 3 = .A)) := fun z => h92 d bad x3 z u98
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 x1)
  have u26 : (¬ (w 6 = .U)) := fun z => h592 d bad u14 z
  have u25 : (¬ (w 6 = .A)) := fun z => h612 d bad z x0 u39 x3
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 x8 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h810 d bad z u35
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h78 d bad x7 u35 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h619 d bad u20 z x1 u35 u15 u39 x3
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h404 d bad u94 z x2 x6 x5 x4
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 x0 u32)
  exact h108 d bad x3 u29 u102

private theorem h985 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (Compatible (w 9) (w 21)) → (w 1 = .U) → (Compatible (w 12) (w 18)) → (Compatible (w 11) (w 19)) → (Compatible (w 10) (w 20)) → (w 0 = .G) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u19 : (¬ (w 4 = .C)) := fun z => h983 d bad z x1 x2 x3 x4 x5 x6
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x6
  have u9 : (¬ (w 2 = .A)) := fun z => h784 d bad x2 z
  have u37 : (¬ (w 9 = .A)) := fun z => h788 d bad x2 z
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z x0 u15
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z x0 u15
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u122 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h190 d bad u20 u39 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h412 d bad z u122
  have u13 : (¬ (w 3 = .A)) := fun z => h92 d bad x2 z u98
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 x0)
  have u26 : (¬ (w 6 = .U)) := fun z => h592 d bad u14 z
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h984 d bad z x0 x1 x2 x3 x4 x5 x6 x7)
  have u93 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h74 d bad x6 u31 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h750 d bad u31 u26 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h400 d bad u93 z x1 x5 x4 x3
  exact h104 d bad x2 u25 u101

private theorem h986 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .C)) → (w 12 = .A) → (w 11 = .C) → (¬ (w 14 = .U)) → (¬ (w 15 = .G)) → (¬ (w 14 = .G)) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h972 d bad z x1 x2)
  have u72 : (¬ (w 17 = .G)) := fun z => h977 d bad z u55
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h45 d bad u55 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h974 d bad z u84 x1 x7
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad x2 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad u4 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h237 d bad u43 u84 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h794 d bad z u43
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z u4
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x2 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h965 d bad z x5 x6 x7
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d bad z x3 x0 x5)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h511 d bad z x0 x5 x4)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad u57 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h536 d bad u57 z
  have u75 : (¬ (w 18 = .C)) := fun z => h910 d bad z u69 u70
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad u71 z)
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h261 d bad x2 u80 z)
  have u160 : (Compatible (w 15) (w 19)) := Classical.byContradiction (fun z => h341 d bad u63 u80 z)
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h482 d bad u160 z
  have u73 : (¬ (w 18 = .A)) := fun z => h352 d bad u66 z u163
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 x7)
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h283 d bad x1 u74 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h982 d bad z u146 u140 u134 u4 u88 x6
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u9 : (¬ (w 2 = .A)) := fun z => h784 d bad u6 z
  have u37 : (¬ (w 9 = .A)) := fun z => h788 d bad u6 z
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h225 d bad u39 u88 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h983 d bad z u131 u6 u146 u140 u134 u4
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h985 d bad z u131 u6 u146 u140 u134 u4 x6)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h614 d bad z u16
  have u20 : (¬ (w 4 = .G)) := fun z => h802 d bad z u23
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h70 d bad u4 u23 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x6 u28
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z x6 u28
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h396 d bad u92 z u131 u134 u140 u146
  have u17 : (¬ (w 4 = .A)) := fun z => h96 d bad u6 z u99
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  have u21 : (¬ (w 5 = .A)) := fun z => h800 d bad u18 z
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d bad z u21
  have u32 : (¬ (w 7 = .G)) := fun z => h720 d bad z u14 u19 u17 u15 x6 u39 u6
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u93 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h74 d bad u4 u31 z)
  have u112 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h150 d bad u12 u31 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h400 d bad u93 z u131 u134 u140 u146
  have u103 : (¬ (Compatible (w 1) (w 8))) := fun z => h423 d bad z u112
  have u25 : (¬ (w 6 = .A)) := fun z => h104 d bad u6 z u101
  have u33 : (¬ (w 8 = .A)) := fun z => h112 d bad u6 z u103
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x6 u28)
  exact h36 d bad u26 u33

private theorem h987 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 15 = .G)) → (w 20 = .A) → (¬ (w 14 = .G)) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u50 : (¬ (w 12 = .U)) := fun z => h820 d bad z x1
  have u7 : (¬ (w 1 = .C)) := fun z => h965 d bad z x2 x3 x4
  have u51 : (¬ (w 12 = .C)) := fun z => h959 d bad z x3 x4
  have u58 : (¬ (w 14 = .U)) := fun z => h967 d bad z x0 x1 u7 x2 u51
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h971 d bad z x0 x1 u7 x2 u51)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h813 d bad u47 z
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad u47 z)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad u4 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h972 d bad z u49 u47)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h45 d bad u55 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h237 d bad u43 u84 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h974 d bad z u84 u49 x4
  have u72 : (¬ (w 17 = .G)) := fun z => h977 d bad z u55
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h986 d bad z u49 u47 u58 x0 x2 x3 x4)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad u59 z)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h976 d bad u72 z u59 u70 u58 x0 x2 x4)
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h253 d bad u47 u68 z)
  have u143 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h271 d bad u49 u62 z)
  exact h975 d bad u143 u138 u134 u4 u88 u7 x3

private theorem h988 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .C) → (w 12 = .A) → (w 15 = .G) → False := by
  intro x0 x1 x2
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad x0 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h972 d bad z x1 x0)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h45 d bad u55 z)
  have u151 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h305 d bad u55 x2 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h620 d bad x1 u4 x0 u84 z
  have u144 : (¬ (Compatible (w 12) (w 16))) := fun z => h457 d bad z u151
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h769 d bad x2 u58 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h275 d bad x1 z u144
  exact h47 d bad u57 u66

private theorem h991 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (¬ (w 3 = .A)) → (w 1 = .A) → (w 9 = .G) → False := by
  intro x0 x1 x2 x3
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h652 d bad x0 z x1)
  have u122 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h189 d bad x0 x3 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h91 d bad x2 u14 z)
  exact h412 d bad u98 u122

private theorem h993 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .U) → (w 4 = .A) → (w 5 = .G) → (w 1 = .A) → (¬ (w 7 = .A)) → (¬ (w 7 = .U)) → (w 2 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h111 d bad x3 x0 z)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h183 d bad x1 x0 z)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h446 d bad u121 z
  have u32 : (¬ (w 7 = .G)) := fun z => h149 d bad x6 z u112
  have u31 : (¬ (w 7 = .C)) := fun z => h198 d bad x2 z u124
  exact h8 d bad x4 x5 u31 u32

private theorem h994 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 6)) → (Compatible (w 12) (w 18)) → (Compatible (w 11) (w 19)) → (¬ (w 7 = .A)) → (¬ (w 7 = .U)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x7
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x7
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x7
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad x0 z
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h400 d bad z x0 x5 x6 x2 x1
  have u31 : (¬ (w 7 = .C)) := fun z => h213 d bad z u40 u128
  have u32 : (¬ (w 7 = .G)) := fun z => h73 d bad x7 z u93
  exact h8 d bad x3 x4 u31 u32

private theorem h995 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (¬ (w 4 = .C)) → (w 8 = .U) → (w 1 = .A) → (Compatible (w 12) (w 18)) → (Compatible (w 11) (w 19)) → (¬ (w 7 = .A)) → (¬ (w 7 = .U)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x10
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x10
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x10
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h797 d bad x0 z
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h69 d bad x10 u24 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h993 d bad x2 z u24 x3 x6 x7 u11
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h396 d bad u92 z x8 x9 x5 x4
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z x1 u20)
  exact h95 d bad x3 u18 u99

private theorem h996 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (Compatible (w 12) (w 18)) → (Compatible (w 11) (w 19)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x5
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x5
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x5
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x6 u28
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z x6 u28
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h994 d bad z x1 x2 u29 u30 x3 x4 x5
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h103 d bad x0 z u101
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x6 u28)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h565 d bad u25 z
  have u19 : (¬ (w 4 = .C)) := fun z => h991 d bad z u13 x0 u40
  have u15 : (¬ (w 3 = .C)) := fun z => h995 d bad z u19 u34 x0 x1 x2 u29 u30 x3 x4 x5
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h91 d bad x0 u14 z)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h65 d bad x5 u20 z)
  exact h392 d bad u91 u98 x3 x4 x2 x1

private theorem h997 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .C)) → (¬ (w 3 = .U)) → (w 1 = .U) → (Compatible (w 12) (w 18)) → (Compatible (w 11) (w 19)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x7
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x7
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x7
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 x0
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 x0
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x1 x0 u16)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h92 d bad x2 u13 z)
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h392 d bad z u98 x5 x6 x4 x3
  have u19 : (¬ (w 4 = .C)) := fun z => h189 d bad z u40 u122
  have u20 : (¬ (w 4 = .G)) := fun z => h65 d bad x7 z u91
  exact h5 d bad u17 u18 u19 u20

private theorem h998 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → (w 12 = .A) → (w 15 = .G) → (¬ (w 1 = .C)) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h812 d bad z x1
  have u47 : (¬ (w 11 = .C)) := fun z => h988 d bad z x1 x2
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h626 d bad x1 z u55)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u161 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h346 d bad x2 u83 z)
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h452 d bad z u161
  have u58 : (¬ (w 14 = .U)) := fun z => h267 d bad x1 z u142
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u1 : (¬ (w 0 = .A)) := fun z => h380 d bad z u48
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z x4 u28
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x4 u28
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h153 d bad u11 u48 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h781 d bad u3 z
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad x0 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h838 d bad x0 z
  have u73 : (¬ (w 18 = .A)) := fun z => h887 d bad x2 u79 z u58
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h262 d bad u48 u79 z)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 x5)
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h283 d bad x1 u74 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h994 d bad z u146 u140 u29 u30 u131 u134 u3
  have u5 : (¬ (w 1 = .A)) := fun z => h996 d bad z u146 u140 u131 u134 u3 x4
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z x3 u8)
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h128 d bad u6 x1 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h104 d bad u6 z u101
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x4 u28)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h592 d bad z u26
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h112 d bad u6 u33 z)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u32 : (¬ (w 7 = .G)) := fun z => h149 d bad u11 z u112
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 u40 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h997 d bad z u14 u6 u146 u140 u131 u134 u3)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad u15 z)
  have u117 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h169 d bad u15 u44 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h801 d bad z u24
  have u119 : (¬ (Compatible (w 4) (w 6))) := fun z => h426 d bad u107 u113 u117 z u128
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h653 d bad u15 u19 u33 u31 z)
  exact h175 d bad u17 u26 u119

private theorem h999 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 18)) → (Compatible (w 11) (w 19)) → (w 1 = .U) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x5
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x5
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x5
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z x6 u28
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x6 u28
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h994 d bad z x0 x1 u29 u30 x3 x4 x5
  have u25 : (¬ (w 6 = .A)) := fun z => h104 d bad x2 z u101
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x6 u28)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h592 d bad z u26
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h112 d bad x2 u33 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h997 d bad z u14 x2 x0 x1 x3 x4 x5)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad u15 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h149 d bad u11 z u112
  have u19 : (¬ (w 4 = .C)) := fun z => h801 d bad z u24
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h69 d bad x5 u24 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h653 d bad u15 u19 u33 u31 z)
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h396 d bad u92 z x3 x4 x1 x0
  exact h96 d bad x2 u17 u99

private theorem h1000 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 8 = .A) → (¬ (w 4 = .A)) → (w 3 = .C) → (w 1 = .U) → (¬ (w 7 = .A)) → (¬ (w 7 = .U)) → (w 2 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad x2 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h801 d bad z u24
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h112 d bad x3 x0 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h653 d bad x2 u19 x0 z x1
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad x4 x5 u31 z)
  exact h149 d bad x6 u32 u112

private theorem h1001 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 6)) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 17)) → (¬ (w 7 = .A)) → (¬ (w 7 = .U)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x7
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x7
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x7
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad x0 z
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h399 d bad z x0 x5 x6 x1 x2
  have u31 : (¬ (w 7 = .C)) := fun z => h213 d bad z u40 u128
  have u32 : (¬ (w 7 = .G)) := fun z => h73 d bad x7 z u93
  exact h8 d bad x3 x4 u31 u32

private theorem h1002 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 6 = .U) → (Compatible (w 1) (w 12)) → (w 1 = .U) → (¬ (w 7 = .A)) → (¬ (w 7 = .U)) → (Compatible (w 2) (w 11)) → (w 2 = .C) → (w 10 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad x7 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad x1 z)
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h112 d bad x3 u33 z)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u32 : (¬ (w 7 = .G)) := fun z => h149 d bad x7 z u112
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad x4 x5 z u32)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h213 d bad u31 u40 z)
  have u117 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h169 d bad x0 x8 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h1000 d bad u33 z x0 x3 x4 x5 x7)
  have u119 : (¬ (Compatible (w 4) (w 6))) := fun z => h426 d bad x2 x6 u117 z u128
  exact h175 d bad u17 x1 u119

private theorem h1003 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 17)) → (Compatible (w 9) (w 21)) → (Compatible (w 2) (w 11)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (w 12 = .A) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x6
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x6
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x6
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x8 u28
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z x8 u28
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h1001 d bad z x1 x2 u29 u30 x3 x5 x6
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x6 z)
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h128 d bad x0 x7 z)
  have u25 : (¬ (w 6 = .A)) := fun z => h104 d bad x0 z u101
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x8 u28)
  have u14 : (¬ (w 3 = .U)) := fun z => h592 d bad z u26
  have u15 : (¬ (w 3 = .C)) := fun z => h1002 d bad z u26 u107 x0 u29 u30 x4 u11 u44
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h92 d bad x0 u13 z)
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h391 d bad z u98 x3 x5 x1 x2
  have u19 : (¬ (w 4 = .C)) := fun z => h189 d bad z u40 u122
  have u20 : (¬ (w 4 = .G)) := fun z => h65 d bad x6 z u91
  exact h5 d bad u17 u18 u19 u20

private theorem h1004 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .C)) → (¬ (w 3 = .A)) → (w 1 = .A) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 17)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x7
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x7
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x7
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h991 d bad z x1 x2 u40
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 x0
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 x0
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad x1 z x0 u16)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h91 d bad x2 u14 z)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h65 d bad x7 u20 z)
  exact h391 d bad u91 u98 x5 x6 x3 x4

private theorem h1005 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 15 = .G) → (w 20 = .A) → (¬ (w 1 = .C)) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h812 d bad z x0
  have u47 : (¬ (w 11 = .C)) := fun z => h988 d bad z x0 x1
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h380 d bad z u48
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h626 d bad x0 z u55)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h781 d bad u3 z
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z u3
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u161 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h346 d bad x1 u83 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h153 d bad u11 u48 z)
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h452 d bad z u161
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x4 u28
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z x4 u28
  have u58 : (¬ (w 14 = .U)) := fun z => h267 d bad x0 z u142
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h769 d bad x1 u58 z)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad u57 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h536 d bad u57 z
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h356 d bad u66 x2 z)
  have u168 : (¬ (Compatible (w 19) (w 20))) := fun z => h539 d bad u164 z
  have u80 : (¬ (w 19 = .G)) := fun z => h374 d bad z u83 u168
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u72 : (¬ (w 17 = .G)) := fun z => h998 d bad z x0 x1 x3 x4 x5
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h279 d bad x0 u70 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h518 d bad u70 z x5)
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h258 d bad u48 u75 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h1001 d bad z u139 u145 u29 u30 u131 u134 u3
  have u6 : (¬ (w 1 = .U)) := fun z => h1003 d bad z u139 u145 u131 u113 u134 u3 x0 x4
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 x3 u8)
  have u26 : (¬ (w 6 = .U)) := fun z => h103 d bad u5 z u101
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x4 u28)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h565 d bad u25 z
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h111 d bad u5 u34 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h991 d bad z u13 u5 u40
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u32 : (¬ (w 7 = .G)) := fun z => h149 d bad u11 z u112
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h1004 d bad z u13 u5 u139 u145 u131 u134 u3)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h797 d bad u15 z
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h69 d bad u3 u24 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h638 d bad u31 x4 u24 z u26
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h395 d bad u92 z u131 u134 u139 u145
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  exact h95 d bad u5 u18 u99

private theorem h1006 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 20 = .A) → (¬ (w 14 = .G)) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h965 d bad z x1 x2 x3
  have u51 : (¬ (w 12 = .C)) := fun z => h959 d bad z x2 x3
  have u50 : (¬ (w 12 = .U)) := fun z => h820 d bad z x0
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h987 d bad z x0 x1 x2 x3)
  have u49 : (¬ (w 12 = .A)) := fun z => h1005 d bad z u64 x0 u7 x2 x3
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h813 d bad z u52
  have u55 : (¬ (w 13 = .C)) := fun z => h818 d bad u52 z
  have u83 : (¬ (w 20 = .C)) := fun z => h822 d bad u52 z
  have u87 : (¬ (w 21 = .C)) := fun z => h826 d bad u52 z
  have u54 : (¬ (w 13 = .U)) := fun z => h961 d bad u64 z u52 x3
  have u56 : (¬ (w 13 = .G)) := fun z => h46 d bad z u83
  have u48 : (¬ (w 11 = .G)) := fun z => h42 d bad z u87
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z u54 u55 u56)
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  exact h938 d bad u53 u46

private theorem h1007 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 11 = .C)) → (¬ (w 13 = .G)) → (¬ (w 11 = .G)) → (¬ (w 13 = .U)) → False := by
  intro x0 x1 x2 x3
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z x2 x0
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z x0 x2)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z x3 u55 x1)
  exact h938 d bad u53 u46

private theorem h1008 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 13 = .C) → (w 12 = .U) → (w 11 = .C) → (¬ (w 1 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad x3 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad u4 z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h45 d bad x1 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h237 d bad u43 u84 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h794 d bad z u43
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z u4
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x3 z)
  have u137 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h249 d bad x3 x0 z)
  have u151 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h305 d bad x1 x0 z)
  have u144 : (¬ (Compatible (w 12) (w 16))) := fun z => h457 d bad z u151
  have u65 : (¬ (w 16 = .A)) := fun z => h276 d bad x2 z u144
  have u58 : (¬ (w 14 = .U)) := fun z => h48 d bad z u65
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h769 d bad x0 u58 z)
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h268 d bad x2 u57 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h609 d bad z u137 u142 u134 u4 u88
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h742 d bad z u137 u142 u134 u4)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z x4 u8)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h66 d bad u4 u19 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h784 d bad u6 z
  have u37 : (¬ (w 9 = .A)) := fun z => h788 d bad u6 z
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h142 d bad u12 u19 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h225 d bad u39 u88 z)
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h389 d bad u91 z u131 u134 u137 u142
  have u21 : (¬ (w 5 = .A)) := fun z => h100 d bad u6 z u100
  have u13 : (¬ (w 3 = .A)) := fun z => h92 d bad u6 z u98
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d bad z u21
  exact h652 d bad u19 u14 u13

private theorem h1009 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (¬ (w 15 = .G)) → (w 20 = .G) → (w 12 = .U) → False := by
  intro x0 x1 x2 x3
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h827 d bad x0 z
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h268 d bad x3 x0 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h831 d bad z u66
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d bad u61 u62 z x1)
  exact h345 d bad u63 x2 u161

private theorem h1010 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 15 = .C)) → (¬ (w 15 = .G)) → (¬ (w 17 = .G)) → (w 20 = .G) → (w 12 = .U) → (w 11 = .C) → (¬ (w 14 = .G)) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad x5 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad u4 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h237 d bad u43 x3 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x5 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h965 d bad z x6 x7 x8
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h511 d bad x0 z x6 x1)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad u59 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h517 d bad z u59
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h519 d bad u59 x8 x2 z)
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h253 d bad x5 u68 z)
  have u156 : (¬ (Compatible (w 14) (w 19))) := fun z => h478 d bad z u163
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z u163
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h975 d bad z u138 u134 u4 u88 u7 x7
  have u80 : (¬ (w 19 = .G)) := fun z => h325 d bad u59 z u156
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h733 d bad x4 u134 u160 u138 x0 u71 x1 x5 x2 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h272 d bad x4 z u143
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  have u168 : (¬ (Compatible (w 19) (w 20))) := fun z => h459 d bad u145 z
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad u61 z x0 x1)
  have u75 : (¬ (w 18 = .C)) := fun z => h369 d bad z x3 u167
  have u79 : (¬ (w 19 = .C)) := fun z => h373 d bad z x3 u168
  have u77 : (¬ (w 19 = .A)) := fun z => h340 d bad u62 z u160
  have u70 : (¬ (w 17 = .U)) := fun z => h518 d bad z u75 x8
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h20 d bad u77 z u79 u80)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 x2)
  have u73 : (¬ (w 18 = .A)) := fun z => h839 d bad z u78
  have u74 : (¬ (w 18 = .U)) := fun z => h835 d bad u69 z
  exact h19 d bad u73 u74 u75 x8

private theorem h1011 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 17 = .C)) → (¬ (w 18 = .C)) → (w 14 = .U) → (w 15 = .C) → (¬ (w 17 = .G)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u70 : (¬ (w 17 = .U)) := fun z => h524 d bad x2 z
  have u73 : (¬ (w 18 = .A)) := fun z => h575 d bad z x3 x0 x2
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 x0 x4)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z x1 x5)
  exact h835 d bad u69 u74

private theorem h1012 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 18 = .C)) → (w 15 = .C) → (¬ (w 14 = .A)) → (¬ (w 15 = .G)) → (Compatible (w 10) (w 20)) → (¬ (w 17 = .G)) → (w 12 = .U) → (w 11 = .C) → (¬ (w 14 = .G)) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u68 : (¬ (w 16 = .G)) := fun z => h833 d bad x1 z
  have u59 : (¬ (w 14 = .C)) := fun z => h49 d bad z u68
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad x2 z u59 x8)
  have u61 : (¬ (w 15 = .A)) := fun z => h828 d bad u58 z
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad u58 z)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad x7 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad u4 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h794 d bad z u43
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z u4
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad x7 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h965 d bad z x8 x9 x10
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h1011 d bad z x0 u58 x1 x5 x10)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad u71 z)
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h261 d bad x7 u80 z)
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h488 d bad u80 x3 x8 u61 x2 z
  have u74 : (¬ (w 18 = .U)) := fun z => h351 d bad u65 z u163
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 x0 x10)
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h284 d bad x6 u73 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h982 d bad z u146 u140 x4 u4 u88 x9
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u9 : (¬ (w 2 = .A)) := fun z => h784 d bad u6 z
  have u37 : (¬ (w 9 = .A)) := fun z => h788 d bad u6 z
  have u10 : (¬ (w 2 = .U)) := fun z => h28 d bad z u37
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h225 d bad u39 u88 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h983 d bad z u131 u6 u146 u140 x4 u4
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h985 d bad z u131 u6 u146 u140 x4 u4 x9)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h614 d bad z u16
  have u20 : (¬ (w 4 = .G)) := fun z => h802 d bad z u23
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h70 d bad u4 u23 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x9 u28
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z x9 u28
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h396 d bad u92 z u131 x4 u140 u146
  have u17 : (¬ (w 4 = .A)) := fun z => h96 d bad u6 z u99
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  have u21 : (¬ (w 5 = .A)) := fun z => h800 d bad u18 z
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d bad z u21
  have u32 : (¬ (w 7 = .G)) := fun z => h720 d bad z u14 u19 u17 u15 x9 u39 u6
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u93 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h74 d bad u4 u31 z)
  have u112 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h150 d bad u12 u31 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h400 d bad u93 z u131 x4 u140 u146
  have u103 : (¬ (Compatible (w 1) (w 8))) := fun z => h423 d bad z u112
  have u25 : (¬ (w 6 = .A)) := fun z => h104 d bad u6 z u101
  have u33 : (¬ (w 8 = .A)) := fun z => h112 d bad u6 z u103
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x9 u28)
  exact h36 d bad u26 u33

private theorem h1013 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .G)) → (¬ (w 12 = .A)) → (¬ (w 11 = .G)) → (¬ (w 14 = .G)) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u81 : (¬ (w 20 = .A)) := fun z => h1006 d bad z x3 x4 x5
  have u54 : (¬ (w 13 = .U)) := fun z => h44 d bad z u81
  have u7 : (¬ (w 1 = .C)) := fun z => h965 d bad z x3 x4 x5
  have u51 : (¬ (w 12 = .C)) := fun z => h959 d bad z x4 x5
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h1007 d bad z x0 x2 u54)
  have u52 : (¬ (w 12 = .G)) := fun z => h813 d bad u47 z
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad u47 z)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad x1 z u51 u52)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h499 d bad z x0 u52 u51)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad u4 z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h45 d bad u55 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h977 d bad z u55
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h237 d bad u43 u84 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h1008 d bad z u55 u50 u47 u7
  have u57 : (¬ (w 14 = .A)) := fun z => h1009 d bad z u64 u84 u50
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h1010 d bad z u64 u72 u84 u50 u47 x3 x4 x5)
  have u68 : (¬ (w 16 = .G)) := fun z => h833 d bad u63 z
  have u59 : (¬ (w 14 = .C)) := fun z => h49 d bad z u68
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z u59 x3)
  have u70 : (¬ (w 17 = .U)) := fun z => h524 d bad u58 z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h1012 d bad z u63 u57 u64 u134 u72 u50 u47 x3 x4 x5)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h910 d bad u75 z u70)
  have u167 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h369 d bad u75 u84 z)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h280 d bad u50 u69 z)
  exact h458 d bad u145 u167

private theorem h1014 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (¬ (w 11 = .G)) → False := by
  intro x0 x1
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h747 d bad x0 x1 z)
  exact h973 d bad x0 u47

private theorem h1015 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 11 = .G)) → (¬ (w 14 = .G)) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3
  have u81 : (¬ (w 20 = .A)) := fun z => h1006 d bad z x1 x2 x3
  have u54 : (¬ (w 13 = .U)) := fun z => h44 d bad z u81
  have u7 : (¬ (w 1 = .C)) := fun z => h965 d bad z x1 x2 x3
  have u56 : (¬ (w 13 = .G)) := fun z => h1014 d bad z x0
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h1007 d bad z u56 x0 u54)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h1013 d bad u56 z x0 x1 x2 x3)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad u47 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h972 d bad z u49 u47)
  have u64 : (¬ (w 15 = .G)) := fun z => h988 d bad u47 u49 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad u4 z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h45 d bad u55 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h977 d bad z u55
  have u58 : (¬ (w 14 = .U)) := fun z => h620 d bad u49 u4 u47 u84 z
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h237 d bad u43 u84 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h974 d bad z u84 u49 x3
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h986 d bad z u49 u47 u58 u64 x1 x2 x3)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h976 d bad u72 z u59 u70 u58 u64 x1 x3)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad u59 z)
  have u143 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h271 d bad u49 u62 z)
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h253 d bad u47 u68 z)
  exact h975 d bad u143 u138 u134 u4 u88 u7 x2

private theorem h1017 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .C) → (w 13 = .G) → False := by
  intro x0 x1
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad x1 z)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h49 d bad x0 z)
  have u150 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h302 d bad x1 x0 z)
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h358 d bad u68 u83 z)
  exact h467 d bad u150 u164

private theorem h1019 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (¬ (Compatible (w 12) (w 16))) → (¬ (Compatible (w 12) (w 14))) → (¬ (w 12 = .G)) → (¬ (w 12 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h267 d bad z x0 x2
  have u50 : (¬ (w 12 = .U)) := fun z => h276 d bad z u65 x1
  exact h13 d bad u49 u50 x4 x3

private theorem h1020 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .C) → (w 13 = .G) → (w 11 = .G) → (¬ (w 14 = .G)) → (¬ (w 12 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u59 : (¬ (w 14 = .C)) := fun z => h1017 d bad z x1
  have u1 : (¬ (w 0 = .A)) := fun z => h380 d bad z x2
  have u47 : (¬ (w 11 = .C)) := fun z => h973 d bad x1 z
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad x1 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x2 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h826 d bad z u87
  have u137 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h250 d bad x2 x0 z)
  have u151 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h306 d bad x1 x0 z)
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h597 d bad u3 u137 u87 u83 z
  have u144 : (¬ (Compatible (w 12) (w 16))) := fun z => h457 d bad z u151
  have u58 : (¬ (w 14 = .U)) := fun z => h1019 d bad z u144 u142 u52 x4
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h15 d bad z u58 u59 x3)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h47 d bad u57 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h268 d bad z u57 u142
  have u49 : (¬ (w 12 = .A)) := fun z => h275 d bad z u66 u144
  exact h13 d bad u49 u50 x4 u52

private theorem h1021 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .A) → (¬ (w 14 = .G)) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h1015 d bad z x1 x2 x3)
  have u53 : (¬ (w 13 = .A)) := fun z => h694 d bad z u48
  have u81 : (¬ (w 20 = .A)) := fun z => h1006 d bad z x1 x2 x3
  have u54 : (¬ (w 13 = .U)) := fun z => h44 d bad z u81
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h1017 d bad z u56
  have u51 : (¬ (w 12 = .C)) := fun z => h959 d bad z x2 x3
  have u63 : (¬ (w 15 = .C)) := fun z => h1020 d bad z u56 u48 x1 u51
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h511 d bad u63 u59 x1 z)
  have u161 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h346 d bad u64 u83 z)
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h466 d bad z u161
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h452 d bad z u161
  have u1 : (¬ (w 0 = .A)) := fun z => h380 d bad z u48
  have u47 : (¬ (w 11 = .C)) := fun z => h973 d bad u56 z
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z x2 u28
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x2 u28
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h153 d bad u11 u48 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h781 d bad u3 z
  have u7 : (¬ (w 1 = .C)) := fun z => h965 d bad z x1 x2 x3
  have u69 : (¬ (w 17 = .A)) := fun z => h536 d bad x0 z
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h525 d bad x0 u51 u53 z u55 u150 u142)
  have u72 : (¬ (w 17 = .G)) := fun z => h998 d bad z u49 u64 u7 x2 x3
  have u168 : (¬ (Compatible (w 19) (w 20))) := fun z => h493 d bad u49 u72 u55 u69 u54 z
  have u80 : (¬ (w 19 = .G)) := fun z => h374 d bad z u83 u168
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h279 d bad u49 u70 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h518 d bad u70 z x3)
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h258 d bad u48 u75 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h1001 d bad z u139 u145 u29 u30 u131 u134 u3
  have u6 : (¬ (w 1 = .U)) := fun z => h1003 d bad z u139 u145 u131 u113 u134 u3 u49 x2
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u26 : (¬ (w 6 = .U)) := fun z => h103 d bad u5 z u101
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x2 u28)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h565 d bad u25 z
  have u19 : (¬ (w 4 = .C)) := fun z => h991 d bad z u13 u5 u40
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h1004 d bad z u13 u5 u139 u145 u131 u134 u3)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h797 d bad u15 z
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h69 d bad u3 u24 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h993 d bad u34 z u24 u5 u29 u30 u11
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h395 d bad u92 z u131 u134 u139 u145
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  exact h95 d bad u5 u18 u99

private theorem h1022 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (Compatible (w 12) (w 17)) → (Compatible (w 11) (w 18)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x5
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x5
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x5
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x6 u28
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z x6 u28
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h1001 d bad z x2 x1 u29 u30 x3 x4 x5
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h103 d bad x0 z u101
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x6 u28)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h565 d bad u25 z
  have u19 : (¬ (w 4 = .C)) := fun z => h991 d bad z u13 x0 u40
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h1004 d bad z u13 x0 x2 x1 x3 x4 x5)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h797 d bad u15 z
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h69 d bad x5 u24 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h993 d bad u34 z u24 x0 u29 u30 u11
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h395 d bad u92 z x3 x4 x2 x1
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  exact h95 d bad x0 u18 u99

private theorem h1023 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .C) → (w 8 = .A) → (w 1 = .U) → (Compatible (w 12) (w 17)) → (Compatible (w 11) (w 18)) → (¬ (w 7 = .A)) → (¬ (w 7 = .U)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x9
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x9
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x9
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h1000 d bad x1 z x0 x2 x5 x6 u11)
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h69 d bad x9 u24 z)
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h96 d bad x2 u17 z)
  exact h395 d bad u92 u99 x7 x8 x4 x3

private theorem h1024 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .C) → (w 12 = .U) → (¬ (w 17 = .U)) → (Compatible (w 10) (w 20)) → (w 0 = .C) → (w 11 = .G) → (¬ (w 1 = .C)) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x4
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x4
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x4
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u28 : (¬ (w 6 = .G)) := fun z => h579 d bad z u11
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z x7 u28
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x7 u28
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x5 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u8 : (¬ (w 1 = .G)) := fun z => h781 d bad x4 z
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h258 d bad x5 x0 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h910 d bad x0 z x2)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h280 d bad x1 u69 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h1001 d bad z u139 u145 u29 u30 u131 x3 x4
  have u5 : (¬ (w 1 = .A)) := fun z => h1022 d bad z u145 u139 u131 x3 x4 x7
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z x6 u8)
  have u25 : (¬ (w 6 = .A)) := fun z => h104 d bad u6 z u101
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x7 u28)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h592 d bad z u26
  have u15 : (¬ (w 3 = .C)) := fun z => h1023 d bad z u33 u6 u145 u139 u29 u30 u131 x3 x4
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h92 d bad u6 u13 z)
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h391 d bad z u98 u131 x3 u139 u145
  have u19 : (¬ (w 4 = .C)) := fun z => h189 d bad z u40 u122
  have u20 : (¬ (w 4 = .G)) := fun z => h65 d bad x4 z u91
  exact h5 d bad u17 u18 u19 u20

private theorem h1025 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .A) → (¬ (w 18 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u74 : (¬ (w 18 = .U)) := fun z => h835 d bad x0 z
  have u73 : (¬ (w 18 = .A)) := fun z => h839 d bad z u78
  exact h19 d bad u73 u74 x1 x2

private theorem h1026 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .C) → (¬ (w 14 = .G)) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h965 d bad z x1 x2 x3
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h1015 d bad z x1 x2 x3)
  have u1 : (¬ (w 0 = .A)) := fun z => h380 d bad z u48
  have u53 : (¬ (w 13 = .A)) := fun z => h694 d bad z u48
  have u81 : (¬ (w 20 = .A)) := fun z => h1006 d bad z x1 x2 x3
  have u54 : (¬ (w 13 = .U)) := fun z => h44 d bad z u81
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h973 d bad u56 z
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h1017 d bad z u56
  have u51 : (¬ (w 12 = .C)) := fun z => h959 d bad z x2 x3
  have u63 : (¬ (w 15 = .C)) := fun z => h1020 d bad z u56 u48 x1 u51
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h511 d bad u63 u59 x1 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h1021 d bad z x1 x2 x3
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h769 d bad u64 z u57)
  have u70 : (¬ (w 17 = .U)) := fun z => h524 d bad u58 z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h826 d bad z u87
  have u161 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h346 d bad u64 u83 z)
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h452 d bad z u161
  have u49 : (¬ (w 12 = .A)) := fun z => h267 d bad z u58 u142
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u75 : (¬ (w 18 = .C)) := fun z => h1024 d bad z u50 u70 u134 u3 u48 u7 x2
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad u58 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h781 d bad u3 z
  have u160 : (Compatible (w 15) (w 19)) := Classical.byContradiction (fun z => h342 d bad u64 x0 z)
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h262 d bad u48 x0 z)
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h482 d bad u160 z
  have u74 : (¬ (w 18 = .U)) := fun z => h351 d bad u65 z u163
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 u75 x3)
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h284 d bad u50 u73 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h996 d bad z u146 u140 u131 u134 u3 x2
  have u6 : (¬ (w 1 = .U)) := fun z => h999 d bad u146 u140 z u131 u134 u3 x2
  exact h2 d bad u5 u6 u7 u8

private theorem h1027 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .G)) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h959 d bad z x1 x2
  have u7 : (¬ (w 1 = .C)) := fun z => h965 d bad z x0 x1 x2
  have u81 : (¬ (w 20 = .A)) := fun z => h1006 d bad z x0 x1 x2
  have u54 : (¬ (w 13 = .U)) := fun z => h44 d bad z u81
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h1015 d bad z x0 x1 x2)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h380 d bad z u48
  have u53 : (¬ (w 13 = .A)) := fun z => h694 d bad z u48
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u52 : (¬ (w 12 = .G)) := fun z => h826 d bad z u87
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h14 d bad u53 u54 u55 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h973 d bad u56 z
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h1017 d bad z u56
  have u63 : (¬ (w 15 = .C)) := fun z => h1020 d bad z u56 u48 x0 u51
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h511 d bad u63 u59 x0 z)
  have u161 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h346 d bad u64 u83 z)
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h452 d bad z u161
  have u57 : (¬ (w 14 = .A)) := fun z => h1021 d bad z x0 x1 x2
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h769 d bad u64 z u57)
  have u70 : (¬ (w 17 = .U)) := fun z => h524 d bad u58 z
  have u49 : (¬ (w 12 = .A)) := fun z => h267 d bad z u58 u142
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u75 : (¬ (w 18 = .C)) := fun z => h1024 d bad z u50 u70 u134 u3 u48 u7 x1
  have u69 : (¬ (w 17 = .A)) := fun z => h1025 d bad z u75 x2
  have u79 : (¬ (w 19 = .C)) := fun z => h1026 d bad z x0 x1 x2
  have u72 : (¬ (w 17 = .G)) := fun z => h54 d bad z u79
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h18 d bad u69 u70 z u72)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad u71 z)
  have u168 : (¬ (Compatible (w 19) (w 20))) := fun z => h495 d bad u71 u55 u53 u49 u51 z
  exact h374 d bad u80 u83 u168

private theorem h1028 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 18 = .C)) → (¬ (w 17 = .C)) → (¬ (w 17 = .G)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3
  have u70 : (¬ (w 17 = .U)) := fun z => h518 d bad z x0 x3
  have u69 : (¬ (w 17 = .A)) := fun z => h1025 d bad z x0 x3
  exact h18 d bad u69 u70 x1 x2

private theorem h1029 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (¬ (Compatible (w 15) (w 17))) → (¬ (Compatible (w 12) (w 19))) → (¬ (Compatible (w 12) (w 15))) → (¬ (w 12 = .G)) → (¬ (w 15 = .G)) → (¬ (w 15 = .C)) → (¬ (w 12 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h331 d bad z x0 x1
  have u50 : (¬ (w 12 = .U)) := fun z => h288 d bad z u77 x2
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad u61 z x6 x5)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 x7 x4)
  exact h271 d bad u49 u62 x3

private theorem h1030 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .C) → (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h1027 d bad z x1 x2)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad u60 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h834 d bad z u67
  have u72 : (¬ (w 17 = .G)) := fun z => h690 d bad z u60
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad u60 z
  have u51 : (¬ (w 12 = .C)) := fun z => h959 d bad z x1 x2
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad x0 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h384 d bad x0 z
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z x0
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z x0
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z x0
  have u47 : (¬ (w 11 = .C)) := fun z => h714 d bad x0 z
  have u7 : (¬ (w 1 = .C)) := fun z => h793 d bad z u44
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h254 d bad u48 u67 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h826 d bad z u87
  have u168 : (¬ (Compatible (w 19) (w 20))) := fun z => h707 d bad u48 u4 u2 u72 u63 u67 u55 z
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad u55 z u52 u51)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u80 : (¬ (w 19 = .G)) := fun z => h374 d bad z u83 u168
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h705 d bad z u131 u134 x0 u138
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h1028 d bad z u71 u72 x2)
  have u153 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h314 d bad u56 u75 z)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h322 d bad u60 u75 z)
  have u147 : (¬ (Compatible (w 12) (w 19))) := fun z => h463 d bad z u153
  have u158 : (¬ (Compatible (w 15) (w 17))) := fun z => h473 d bad u155 z
  have u70 : (¬ (w 17 = .U)) := fun z => h1029 d bad z u158 u147 u143 u52 u64 u63 u51
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u50 : (¬ (w 12 = .U)) := fun z => h1024 d bad u75 z u70 u134 x0 u48 u7 x1
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  exact h287 d bad u49 u78 u147

private theorem h1031 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → (w 14 = .G) → False := by
  intro x0 x1
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad x1 z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u150 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h301 d bad x0 x1 z)
  have u164 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h357 d bad u67 u84 z)
  exact h467 d bad u150 u164

private theorem h1032 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .G)) → (¬ (w 13 = .U)) → (¬ (w 13 = .C)) → (¬ (w 12 = .C)) → False := by
  intro x0 x1 x2 x3
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h14 d bad z x1 x2 x0)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h499 d bad x2 x0 z x3)
  have u48 : (¬ (w 11 = .G)) := fun z => h694 d bad u53 z
  have u46 : (¬ (w 11 = .U)) := fun z => h938 d bad u53 z
  have u47 : (¬ (w 11 = .C)) := fun z => h813 d bad z u52
  exact h12 d bad u45 u46 u47 u48

private theorem h1033 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .G) → (¬ (w 0 = .C)) → False := by
  intro x0 x1
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h1014 d bad x0 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h973 d bad x0 z
  have u1 : (¬ (w 0 = .A)) := fun z => h380 d bad z u48
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  exact h1 d bad u1 u2 x1 u4

private theorem h1034 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .A) → (¬ (w 7 = .U)) → (¬ (w 3 = .C)) → (w 1 = .G) → (Compatible (w 9) (w 21)) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x8
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x3 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x3 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z u9
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h565 d bad x0 z
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h75 d bad x8 u34 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 x2 z)
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h404 d bad u94 z x4 x7 x5 x6
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h554 d bad u16 z u14 u26 x9 x2 u9 x3)
  have u31 : (¬ (w 7 = .C)) := fun z => h110 d bad x3 z u102
  exact h551 d bad u23 u121 x1 u26 u31 x9

private theorem h1035 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (w 1 = .G) → (Compatible (w 9) (w 21)) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x7
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x2 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x2 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z u9
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h558 d bad u14 z x0 x8 u26 x1 u9 x2)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 x1 x0)
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h98 d bad x2 u19 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u92 : (¬ (Compatible (w 0) (w 5))) := fun z => h396 d bad z u99 x3 x6 x4 x5
  exact h67 d bad x7 u22 u92

private theorem h1036 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .C)) → (w 1 = .G) → (Compatible (w 9) (w 21)) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x6
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x1 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x1 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z u9
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h1035 d bad z x0 x1 x2 x3 x4 x5 x6 x7)
  have u28 : (¬ (w 6 = .G)) := fun z => h614 d bad z u16
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x7 u28
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x7 u28)
  exact h1034 d bad u25 u30 x0 x1 x2 x3 x4 x5 x6 x7

private theorem h1037 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (Compatible (w 9) (w 21)) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x5
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad x0 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad x0 z
  have u12 : (¬ (w 2 = .G)) := fun z => h30 d bad z u39
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h1036 d bad z x0 x1 x2 x3 x4 x5 x6)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h33 d bad u15 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h797 d bad u15 z
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h94 d bad x0 u15 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h801 d bad z u24
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h392 d bad z u98 x1 x4 x2 x3
  have u17 : (¬ (w 4 = .A)) := fun z => h187 d bad z u38 u122
  have u18 : (¬ (w 4 = .U)) := fun z => h63 d bad x5 z u91
  exact h5 d bad u17 u18 u19 u20

private theorem h1038 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (¬ (w 7 = .C)) → (w 1 = .C) → (Compatible (w 9) (w 21)) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x7
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h764 d bad x2 u10 z)
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z u9
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x8 x0
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z x8 x0
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 x8 x0)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 x1 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h109 d bad x2 u32 z)
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h75 d bad x7 u34 z)
  exact h404 d bad u94 u102 x3 x6 x4 x5

private theorem h1039 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 7 = .C)) → (w 1 = .C) → (Compatible (w 9) (w 21)) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x6
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h764 d bad x1 u10 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h1038 d bad z x0 x1 x2 x3 x4 x5 x6 x7)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h105 d bad x1 u28 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h810 d bad z u35
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad u101 z
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h400 d bad z u101 x2 x5 x3 x4
  have u29 : (¬ (w 7 = .A)) := fun z => h211 d bad z u38 u128
  have u30 : (¬ (w 7 = .U)) := fun z => h71 d bad x6 z u93
  exact h8 d bad u29 u30 x0 u32

private theorem h1040 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 9) (w 21)) → (Compatible (w 11) (w 19)) → (Compatible (w 12) (w 18)) → (Compatible (w 10) (w 20)) → (¬ (w 1 = .A)) → (w 0 = .A) → (w 12 = .G) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x5
  have u6 : (¬ (w 1 = .U)) := fun z => h779 d bad x5 z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad x5 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h813 d bad z x6
  have u87 : (¬ (w 21 = .C)) := fun z => h826 d bad x6 z
  have u48 : (¬ (w 11 = .G)) := fun z => h42 d bad z u87
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u8 : (¬ (w 1 = .G)) := fun z => h1037 d bad z x0 x1 x2 x3 x5 x7
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad x4 u6 z u8)
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h129 d bad u7 x6 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h764 d bad u7 u10 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z u9
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h151 d bad u9 u46 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h947 d bad z u113 u26 u14 u38 u107 u42 x7
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h1039 d bad z u7 x0 x1 x2 x3 x5 x7)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h750 d bad u31 u26 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h565 d bad u25 z
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h954 d bad z u31 u13 u9 u7 x7)
  have u20 : (¬ (w 4 = .G)) := fun z => h666 d bad z u14 u13
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h93 d bad u7 u16 z)
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h392 d bad z u98 x0 x3 x1 x2
  have u17 : (¬ (w 4 = .A)) := fun z => h187 d bad z u38 u122
  have u18 : (¬ (w 4 = .U)) := fun z => h63 d bad x5 z u91
  exact h5 d bad u17 u18 u19 u20

private theorem h1041 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 2 = .A)) → (¬ (w 2 = .U)) → (¬ (w 1 = .U)) → (¬ (w 1 = .A)) → False := by
  intro x0 x1 x2 x3
  have u7 : (¬ (w 1 = .C)) := fun z => h764 d bad z x1 x0
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad x3 x2 u7 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h786 d bad u8 z
  have u39 : (¬ (w 9 = .C)) := fun z => h790 d bad u8 z
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x0 x1 u11 z)
  exact h30 d bad u12 u39

private theorem h1042 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .C) → (Compatible (w 10) (w 20)) → (¬ (w 1 = .A)) → (w 0 = .A) → (¬ (w 17 = .A)) → (w 12 = .G) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u47 : (¬ (w 11 = .C)) := fun z => h813 d bad z x5
  have u87 : (¬ (w 21 = .C)) := fun z => h826 d bad x5 z
  have u48 : (¬ (w 11 = .G)) := fun z => h42 d bad z u87
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h779 d bad x3 z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x3
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h1041 d bad z u10 u6 x2)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h286 d bad x5 x0 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h910 d bad x0 x4 z)
  have u140 : (¬ (Compatible (w 11) (w 19))) := fun z => h1040 d bad u131 z u146 x1 x2 x3 x5 x6
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad u70 z)
  exact h260 d bad u46 u77 u140

private theorem h1043 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .C) → (w 1 = .G) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 17)) → (Compatible (w 9) (w 21)) → (¬ (w 6 = .U)) → (Compatible (w 10) (w 20)) → (w 0 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h110 d bad x1 x0 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h750 d bad x0 x5 z)
  have u94 : (¬ (Compatible (w 0) (w 8))) := fun z => h403 d bad z u102 x4 x6 x2 x3
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  exact h75 d bad x7 u34 u94

private theorem h1044 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .A)) → (¬ (w 4 = .A)) → (w 1 = .G) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 17)) → (Compatible (w 9) (w 21)) → (w 2 = .A) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z x6
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z x6
  have u19 : (¬ (w 4 = .C)) := fun z => h652 d bad z u14 x0
  have u20 : (¬ (w 4 = .G)) := fun z => h666 d bad z u14 x0
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad x1 z u19 u20)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h63 d bad x8 u18 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h139 d bad x6 u18 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h391 d bad u91 z x5 x7 x3 x4
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u15 : (¬ (w 3 = .C)) := fun z => h94 d bad x2 z u98
  have u23 : (¬ (w 5 = .C)) := fun z => h102 d bad x2 z u100
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h558 d bad u14 u19 z x9 u26 u15 x6 x2)
  exact h34 d bad u16 u23

private theorem h1045 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .A)) → (w 1 = .G) → (¬ (w 6 = .C)) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 17)) → (Compatible (w 9) (w 21)) → (w 2 = .A) → (Compatible (w 10) (w 20)) → (w 0 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h1044 d bad z x0 x1 x3 x4 x5 x6 x7 x8 x2)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h935 d bad u13 z x0 x6 x1 x2)
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h67 d bad x8 u22 z)
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h98 d bad x1 u19 z)
  exact h395 d bad u92 u99 x5 x7 x3 x4

private theorem h1046 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 17)) → (Compatible (w 9) (w 21)) → (w 2 = .A) → (Compatible (w 10) (w 20)) → (w 0 = .A) → (¬ (w 6 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z x4
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z x4
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad x4 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h1043 d bad z x0 x1 x2 x3 u26 x5 x6
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h1045 d bad z x0 x7 x1 x2 x3 x4 x5 x6)
  have u22 : (¬ (w 5 = .U)) := fun z => h799 d bad u17 z
  have u122 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h187 d bad u17 u38 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d bad z u22
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h412 d bad z u122
  have u19 : (¬ (w 4 = .C)) := fun z => h652 d bad z u14 u13
  have u15 : (¬ (w 3 = .C)) := fun z => h94 d bad x0 z u98
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h558 d bad u14 u19 z x7 u26 u15 x4 x0)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h614 d bad z u16
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h554 d bad u16 z u14 u26 x7 u15 x4 x0)
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z x7 u28
  exact h551 d bad u23 u121 u30 u26 u31 x7

private theorem h1047 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h959 d bad z x0 x1
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h1027 d bad z x0 x1)
  have u72 : (¬ (w 17 = .G)) := fun z => h690 d bad z u60
  have u3 : (¬ (w 0 = .C)) := fun z => h1030 d bad z x0 x1
  have u55 : (¬ (w 13 = .C)) := fun z => h1031 d bad z u60
  have u56 : (¬ (w 13 = .G)) := fun z => h1033 d bad z u3
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h499 d bad u55 u56 z u51)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h1032 d bad u56 z u55 u51)
  have u47 : (¬ (w 11 = .C)) := fun z => h813 d bad z u52
  have u87 : (¬ (w 21 = .C)) := fun z => h826 d bad u52 z
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h937 d bad u54 z
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u48 : (¬ (w 11 = .G)) := fun z => h42 d bad z u87
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u5 : (¬ (w 1 = .A)) := fun z => h486 d bad z u4 u3
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h779 d bad u1 z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h1041 d bad z u10 u6 u5)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z u9
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h151 d bad u9 u46 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h1042 d bad z u134 u5 u1 u69 u52 x0
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h1028 d bad u75 z u72 x1)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h282 d bad u52 u71 z)
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  have u74 : (¬ (w 18 = .U)) := fun z => h368 d bad z u81 u167
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 u75 x1)
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h256 d bad u46 u73 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h1046 d bad z u139 u145 u131 u9 u134 u1 x0
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h129 d bad u7 u52 z)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h953 d bad z u145 u139 u131 u7 u134 u1 x0)
  have u19 : (¬ (w 4 = .C)) := fun z => h947 d bad z u113 u26 u14 u38 u107 u42 x0
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h803 d bad u25 z
  have u13 : (¬ (w 3 = .A)) := fun z => h565 d bad u25 z
  have u29 : (¬ (w 7 = .A)) := fun z => h807 d bad z u34
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h75 d bad u1 u34 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h666 d bad z u14 u13
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h403 d bad u94 z u131 u134 u139 u145
  have u32 : (¬ (w 7 = .G)) := fun z => h109 d bad u7 z u102
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h954 d bad z u31 u13 u9 u7 x0)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h93 d bad u7 u16 z)
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h391 d bad z u98 u131 u134 u139 u145
  have u17 : (¬ (w 4 = .A)) := fun z => h187 d bad z u38 u122
  have u18 : (¬ (w 4 = .U)) := fun z => h63 d bad u1 z u91
  exact h5 d bad u17 u18 u19 u20

private theorem h1048 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .A)) → (¬ (w 4 = .A)) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 17)) → (¬ (w 4 = .C)) → (w 1 = .C) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (¬ (w 3 = .U)) → (w 0 = .A) → (¬ (w 3 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u20 : (¬ (w 4 = .G)) := fun z => h666 d bad z x8 x0
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad x0 x8 x10 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad x1 z x4 u20)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h93 d bad x5 u16 z)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h63 d bad x9 u18 z)
  exact h391 d bad u91 u98 x6 x7 x2 x3

private theorem h1049 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .A)) → (Compatible (w 11) (w 18)) → (Compatible (w 12) (w 17)) → (¬ (w 4 = .C)) → (Compatible (w 7) (w 9)) → (Compatible (w 1) (w 12)) → (w 1 = .C) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 2) (w 11)) → (¬ (w 3 = .U)) → (w 0 = .A) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad x11 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad x12 z
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h1048 d bad z x0 x1 x2 x3 x6 x7 x8 x10 x11 u15)
  have u18 : (¬ (w 4 = .U)) := fun z => h795 d bad u13 z
  have u117 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h167 d bad u13 u42 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad x0 u18 x3 z)
  have u119 : (¬ (Compatible (w 4) (w 6))) := fun z => h426 d bad x5 x9 u117 z x4
  exact h178 d bad u20 x12 u119

private theorem h1050 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (w 1 = .C) → (w 9 = .U) → (¬ (w 3 = .C)) → False := by
  intro x0 x1 x2 x3
  have u122 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h187 d bad x0 x2 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h576 d bad x0 z x3)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h412 d bad z u122
  exact h93 d bad x1 u16 u98

private theorem h1051 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (Compatible (w 1) (w 12)) → (w 1 = .C) → (Compatible (w 2) (w 11)) → (w 2 = .A) → (w 10 = .U) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad x6 z
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad x4 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h1050 d bad z x2 u38 u15
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x6 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad x6 z
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h113 d bad x2 u36 z)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u30 : (¬ (w 7 = .U)) := fun z => h147 d bad x4 z u112
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h211 d bad u29 u38 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h418 d bad z u128
  have u28 : (¬ (w 6 = .G)) := fun z => h105 d bad x2 z u101
  have u19 : (¬ (w 4 = .C)) := fun z => h567 d bad z u28 x4 x2
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z x4
  have u18 : (¬ (w 4 = .U)) := fun z => h641 d bad z x0 x4 x2
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 x0)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u117 : (Compatible (w 3) (w 10)) := Classical.byContradiction (fun z => h167 d bad u13 x5 z)
  have u119 : (Compatible (w 4) (w 6)) := Classical.byContradiction (fun z => h178 d bad u20 x6 z)
  exact h426 d bad x1 x3 u117 u119 u128

private theorem h1052 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .C) → (Compatible (w 0) (w 4)) → (Compatible (w 1) (w 3)) → (w 12 = .G) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (¬ (w 17 = .A)) → (w 11 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h286 d bad x3 x0 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h910 d bad x0 x6 z)
  have u140 : (¬ (Compatible (w 11) (w 19))) := fun z => h392 d bad x1 x2 x4 x5 z u146
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad u70 z)
  exact h260 d bad x7 u77 u140

private theorem h1053 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .G)) → (Compatible (w 0) (w 4)) → (¬ (w 14 = .C)) → (Compatible (w 1) (w 3)) → (¬ (w 15 = .G)) → (w 12 = .G) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (¬ (w 14 = .A)) → (w 11 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad x8 z x2 x0)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h511 d bad z x2 x0 x4)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad u58 z)
  have u143 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h274 d bad x5 u63 z)
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h252 d bad x9 u65 z)
  exact h390 d bad x1 x3 x6 x7 u138 u143

private theorem h1054 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → (¬ (w 15 = .G)) → (w 12 = .G) → (¬ (w 14 = .A)) → (¬ (w 17 = .A)) → (w 20 = .A) → (w 2 = .A) → (w 11 = .U) → (w 0 = .A) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad x7 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad x6 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad x8 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 x5 z)
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h151 d bad x6 x7 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z x6
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x9)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad u27 z
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad u27 z
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h129 d bad x0 x2 z)
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h113 d bad x0 u36 z)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u30 : (¬ (w 7 = .U)) := fun z => h147 d bad x6 z u112
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h211 d bad u29 u38 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h418 d bad z u128
  have u28 : (¬ (w 6 = .G)) := fun z => h105 d bad x0 z u101
  have u19 : (¬ (w 4 = .C)) := fun z => h567 d bad z u28 x6 x0
  have u17 : (¬ (w 4 = .A)) := fun z => h1050 d bad z x0 u38 u15
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h1051 d bad z u107 x0 u113 x6 u42 u27)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h93 d bad x0 u16 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h964 d bad z u16 x1 x2 x0
  have u20 : (¬ (w 4 = .G)) := fun z => h802 d bad z u23
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h63 d bad x8 u18 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h1052 d bad z u91 u98 x2 u131 u134 x4 x7
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h1053 d bad z u91 u59 u98 x1 x2 u131 u134 x3 x7)
  have u72 : (¬ (w 17 = .G)) := fun z => h690 d bad z u60
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h1028 d bad u75 z u72 x9)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h282 d bad x2 u71 z)
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  have u139 : (¬ (Compatible (w 11) (w 18))) := fun z => h1049 d bad u17 z u145 u19 u128 u107 x0 u131 u134 u113 u14 x8 u27
  have u74 : (¬ (w 18 = .U)) := fun z => h368 d bad z x5 u167
  have u73 : (¬ (w 18 = .A)) := fun z => h256 d bad x7 z u139
  exact h19 d bad u73 u74 u75 x9

private theorem h1058 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 12) (w 17))) → (¬ (w 18 = .C)) → (¬ (w 1 = .C)) → (¬ (w 15 = .G)) → (w 12 = .G) → (w 20 = .A) → (¬ (w 11 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u71 : (¬ (w 17 = .C)) := fun z => h282 d bad x4 z x0
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h1028 d bad x1 u71 z x7)
  have u60 : (¬ (w 14 = .G)) := fun z => h690 d bad u72 z
  have u51 : (¬ (w 12 = .C)) := fun z => h281 d bad z u72 x0
  exact h971 d bad x6 x3 x5 x2 u60 u51

private theorem h1059 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 18 = .C)) → (Compatible (w 0) (w 7)) → (Compatible (w 1) (w 6)) → (¬ (w 1 = .C)) → (¬ (w 15 = .G)) → (w 12 = .G) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 20 = .A) → (w 11 = .U) → (¬ (w 11 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h1058 d bad z x0 x3 x4 x5 x8 x10 x11)
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  have u139 : (¬ (Compatible (w 11) (w 18))) := fun z => h399 d bad x1 x2 x6 x7 z u145
  have u74 : (¬ (w 18 = .U)) := fun z => h368 d bad z x8 u167
  have u73 : (¬ (w 18 = .A)) := fun z => h256 d bad x9 z u139
  exact h19 d bad u73 u74 x0 x11

private theorem h1060 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 13 = .U) → (¬ (w 1 = .A)) → (w 0 = .A) → (¬ (w 11 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h380 d bad x3 z
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z x4 u48)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h779 d bad x3 z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z x3
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h1041 d bad z u10 u6 x2)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad x3 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad x1 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h941 d bad z x1
  have u69 : (¬ (w 17 = .A)) := fun z => h937 d bad x1 z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x5)
  have u64 : (¬ (w 15 = .G)) := fun z => h961 d bad z x1 x0 x5
  have u7 : (¬ (w 1 = .C)) := fun z => h1054 d bad z u64 x0 u57 u69 u81 u9 u46 x3 x5
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad x2 u6 u7 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h634 d bad u27 z u38 u8)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h106 d bad u8 u27 z)
  have u93 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h71 d bad x3 u30 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h1059 d bad z u93 u101 u7 u64 x0 u131 u134 u81 u46 x4 x5)
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h286 d bad x0 u75 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h910 d bad u75 u69 z)
  have u140 : (¬ (Compatible (w 11) (w 19))) := fun z => h400 d bad u93 u101 u131 u134 z u146
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad u70 z)
  exact h260 d bad u46 u77 u140

private theorem h1061 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 12 = .C) → (¬ (w 1 = .U)) → (¬ (w 1 = .A)) → False := by
  intro x0 x1 x2 x3
  have u8 : (¬ (w 1 = .G)) := fun z => h950 d bad x0 z x1
  have u7 : (¬ (w 1 = .C)) := fun z => h958 d bad x0 z x1
  exact h2 d bad x3 x2 u7 u8

private theorem h1062 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .U) → (¬ (w 14 = .G)) → (w 12 = .C) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h518 d bad x0 z x3)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h942 d bad x1 x0 z x2 x3)
  exact h838 d bad u72 u75

private theorem h1063 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 17)) → (Compatible (w 0) (w 7)) → (Compatible (w 1) (w 6)) → (¬ (w 18 = .C)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (w 20 = .A) → (w 11 = .U) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad x0 z
  have u139 : (¬ (Compatible (w 11) (w 18))) := fun z => h399 d bad x1 x2 x4 x5 z x0
  have u74 : (¬ (w 18 = .U)) := fun z => h368 d bad z x6 u167
  have u73 : (¬ (w 18 = .A)) := fun z => h256 d bad x7 z u139
  exact h19 d bad u73 u74 x3 x8

private theorem h1064 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (¬ (w 14 = .G)) → (w 12 = .C) → (w 9 = .U) → (w 13 = .U) → (w 11 = .U) → (w 0 = .A) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u69 : (¬ (w 17 = .A)) := fun z => h937 d bad x4 z
  have u70 : (¬ (w 17 = .U)) := fun z => h1062 d bad z x1 x2 x7
  have u75 : (¬ (w 18 = .C)) := fun z => h910 d bad z u69 u70
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad x5 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad x3 u85 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad x6 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad x4 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x7)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h634 d bad u27 z x3 x0)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h106 d bad x0 u27 z)
  have u93 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h71 d bad x6 u30 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h1063 d bad z u93 u101 u75 u131 u134 u81 x5 x7
  have u72 : (¬ (w 17 = .G)) := fun z => h281 d bad x2 z u145
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h1028 d bad u75 z u72 x7)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad u71 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h517 d bad u71 z
  have u147 : (Compatible (w 12) (w 19)) := Classical.byContradiction (fun z => h289 d bad x2 u80 z)
  have u74 : (¬ (w 18 = .U)) := fun z => h949 d bad x1 z u59 u80 x0 x2
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h463 d bad u147 z
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 u75 x7)
  exact h312 d bad x4 u73 u153

private theorem h1065 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (w 1 = .C) → (¬ (w 14 = .G)) → (w 12 = .C) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (¬ (w 14 = .A)) → (w 11 = .U) → (w 0 = .A) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x9)
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad u27 z
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h517 d bad x0 z
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad x6 z u59 x2)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad u58 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h828 d bad u58 z
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h952 d bad u58 z x1 x3 x9)
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h252 d bad x7 u65 z)
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h351 d bad u65 u74 z)
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h488 d bad u80 z x2 u61 x6 u163)
  have u143 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h273 d bad x3 u64 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h569 d bad z x4 x1 x5 x8 u138 u143
  exact h568 d bad u16 u15 x4 x1 x5 x8 u138 u143

private theorem h1066 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 11) (w 18)) → (¬ (w 4 = .A)) → (¬ (w 3 = .C)) → (Compatible (w 12) (w 17)) → (¬ (w 4 = .C)) → (w 1 = .C) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (¬ (w 3 = .U)) → (w 0 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h1048 d bad z x1 x0 x3 x4 x5 x6 x7 x8 x9 x2)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h795 d bad u13 z
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h67 d bad x9 u22 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad x1 u18 x4 z)
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h395 d bad u92 z x6 x7 x0 x3
  exact h97 d bad x5 u20 u99

private theorem h1067 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h1033 d bad z x1
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x2)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad u27 z
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad u27 z
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z x0
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 x1 x0)
  have u5 : (¬ (w 1 = .A)) := fun z => h486 d bad z x0 x1
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h779 d bad u1 z
  have u48 : (¬ (w 11 = .G)) := fun z => h380 d bad u1 z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u55 : (¬ (w 13 = .C)) := fun z => h849 d bad z u48 u47
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h1007 d bad u47 u56 u48 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h1041 d bad z u10 u6 u5)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h937 d bad u54 z
  have u57 : (¬ (w 14 = .A)) := fun z => h941 d bad z u54
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h1060 d bad z u54 u5 u1 u47 x2
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h499 d bad u55 u56 u52 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h1061 d bad z u51 u6 u5
  have u70 : (¬ (w 17 = .U)) := fun z => h1062 d bad z u60 u51 x2
  have u75 : (¬ (w 18 = .C)) := fun z => h910 d bad z u69 u70
  have u8 : (¬ (w 1 = .G)) := fun z => h1064 d bad z u60 u51 u38 u54 u46 u1 x2
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h113 d bad u7 u36 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h1050 d bad z u7 u38 u15
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u30 : (¬ (w 7 = .U)) := fun z => h147 d bad u9 z u112
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h211 d bad u29 u38 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h418 d bad z u128
  have u28 : (¬ (w 6 = .G)) := fun z => h105 d bad u7 z u101
  have u19 : (¬ (w 4 = .C)) := fun z => h567 d bad z u28 u9 u7
  have u71 : (¬ (w 17 = .C)) := fun z => h1065 d bad z u7 u60 u51 u131 u134 u57 u46 u1 x2
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h1028 d bad u75 u71 z x2)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h281 d bad u51 u72 z)
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  have u74 : (¬ (w 18 = .U)) := fun z => h368 d bad z u81 u167
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 u75 x2)
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h256 d bad u46 u73 z)
  exact h1066 d bad u139 u17 u15 u145 u19 u7 u131 u134 u14 u1

private theorem h1070 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2
  have u9 : (¬ (w 2 = .A)) := fun z => h784 d bad x0 z
  have u37 : (¬ (w 9 = .A)) := fun z => h788 d bad x0 z
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z x1 x2)
  exact h28 d bad u10 u37

private theorem h1071 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 0 = .G) → (¬ (w 2 = .G)) → False := by
  intro x0 x1
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h782 d bad x0 z
  have u11 : (¬ (w 2 = .C)) := fun z => h608 d bad z x0
  have u8 : (¬ (w 1 = .G)) := fun z => h794 d bad z u43
  have u6 : (¬ (w 1 = .U)) := fun z => h1070 d bad z u11 x1
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u10 : (¬ (w 2 = .U)) := fun z => h783 d bad u5 z
  have u38 : (¬ (w 9 = .U)) := fun z => h787 d bad u5 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 x1)
  exact h27 d bad u9 u38

private theorem h1072 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .U) → (w 7 = .A) → (w 1 = .A) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x3)
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad u27 z
  have u12 : (¬ (w 2 = .G)) := fun z => h604 d bad u27 z
  have u4 : (¬ (w 0 = .G)) := fun z => h1071 d bad z u12
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1067 d bad u4 z x3)
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u100 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h99 d bad x2 x0 z)
  have u124 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h196 d bad x0 x1 z)
  have u110 : (¬ (Compatible (w 2) (w 4))) := fun z => h417 d bad u100 z
  have u121 : (¬ (Compatible (w 4) (w 8))) := fun z => h446 d bad z u124
  have u20 : (¬ (w 4 = .G)) := fun z => h141 d bad u11 z u110
  have u19 : (¬ (w 4 = .C)) := fun z => h185 d bad z u36 u121
  exact h5 d bad u17 u18 u19 u20

private theorem h1073 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 18 = .C)) → (¬ (w 17 = .C)) → (w 15 = .G) → (w 12 = .A) → (w 1 = .A) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x5)
  have u12 : (¬ (w 2 = .G)) := fun z => h604 d bad u27 z
  have u4 : (¬ (w 0 = .G)) := fun z => h1071 d bad z u12
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1067 d bad u4 z x5)
  have u46 : (¬ (w 11 = .U)) := fun z => h384 d bad u3 z
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h814 d bad u48 z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h826 d bad z u87
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad u55 z u52 u51)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u161 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h346 d bad x2 u83 z)
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h452 d bad z u161
  have u58 : (¬ (w 14 = .U)) := fun z => h267 d bad x3 z u142
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad u27 z
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h77 d bad u3 u36 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad u27 z
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h1028 d bad x0 x1 z x5)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad u72 z)
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h262 d bad u48 u79 z)
  have u73 : (¬ (w 18 = .A)) := fun z => h887 d bad x2 u79 z u58
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z x0 x5)
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h283 d bad x3 u74 z)
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h404 d bad u94 z u131 u134 u140 u146
  have u30 : (¬ (w 7 = .U)) := fun z => h107 d bad x4 z u102
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u22 : (¬ (w 5 = .U)) := fun z => h1072 d bad z u29 x4 x5
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d bad z u22
  have u19 : (¬ (w 4 = .C)) := fun z => h991 d bad z u13 x4 u40
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h91 d bad x4 u14 z)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h65 d bad u3 u20 z)
  exact h392 d bad u91 u98 u131 u134 u140 u146

private theorem h1074 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 12) (w 17)) → (w 15 = .G) → (w 12 = .A) → (w 1 = .A) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3 x4
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x4)
  have u12 : (¬ (w 2 = .G)) := fun z => h604 d bad u27 z
  have u4 : (¬ (w 0 = .G)) := fun z => h1071 d bad z u12
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1067 d bad u4 z x4)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u46 : (¬ (w 11 = .U)) := fun z => h384 d bad u3 z
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h814 d bad u48 z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h826 d bad z u87
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad u55 z u52 u51)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h77 d bad u3 u36 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad u27 z
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad u27 z
  have u168 : (¬ (Compatible (w 19) (w 20))) := fun z => h459 d bad x0 z
  have u80 : (¬ (w 19 = .G)) := fun z => h374 d bad z u83 u168
  have u71 : (¬ (w 17 = .C)) := fun z => h53 d bad z u80
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h1073 d bad z u71 x1 x2 x3 x4)
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h258 d bad u48 u75 z)
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h403 d bad u94 z u131 u134 u139 x0
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h1004 d bad u15 z x3 u139 x0 u131 u134 u3)
  have u30 : (¬ (w 7 = .U)) := fun z => h107 d bad x3 z u102
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  exact h1072 d bad u22 u29 x3 x4

private theorem h1075 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → (w 13 = .G) → False := by
  intro x0 x1
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad x1 z)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h53 d bad x0 z)
  have u152 : (Compatible (w 13) (w 17)) := Classical.byContradiction (fun z => h310 d bad x1 x0 z)
  have u168 : (Compatible (w 19) (w 20)) := Classical.byContradiction (fun z => h374 d bad u80 u83 z)
  exact h470 d bad u152 u168

private theorem h1076 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (w 15 = .G) → (w 1 = .A) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x3)
  have u12 : (¬ (w 2 = .G)) := fun z => h604 d bad u27 z
  have u4 : (¬ (w 0 = .G)) := fun z => h1071 d bad z u12
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1067 d bad u4 z x3)
  have u46 : (¬ (w 11 = .U)) := fun z => h384 d bad u3 z
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h814 d bad u48 z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h826 d bad z u87
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad u55 z u52 u51)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u161 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h346 d bad x1 u83 z)
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h452 d bad z u161
  have u71 : (¬ (w 17 = .C)) := fun z => h1075 d bad z u56
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h1074 d bad z x1 x0 x2 x3
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h1073 d bad z u71 x1 x0 x2 x3)
  have u58 : (¬ (w 14 = .U)) := fun z => h267 d bad x0 z u142
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad x0 z u145
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h769 d bad x1 u58 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h910 d bad u75 z u70)
  exact h536 d bad u57 u69

private theorem h1077 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 18 = .C) → (w 15 = .G) → (w 1 = .A) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u67 : (¬ (w 16 = .C)) := fun z => h834 d bad x1 z
  have u60 : (¬ (w 14 = .G)) := fun z => h50 d bad z u67
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x3)
  have u12 : (¬ (w 2 = .G)) := fun z => h604 d bad u27 z
  have u4 : (¬ (w 0 = .G)) := fun z => h1071 d bad z u12
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1067 d bad u4 z x3)
  have u46 : (¬ (w 11 = .U)) := fun z => h384 d bad u3 z
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h814 d bad u48 z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h826 d bad z u87
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad u55 z u52 u51)
  have u59 : (¬ (w 14 = .C)) := fun z => h1017 d bad z u56
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u161 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h346 d bad x1 u83 z)
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h466 d bad z u161
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h452 d bad z u161
  have u53 : (¬ (w 13 = .A)) := fun z => h694 d bad z u48
  have u49 : (¬ (w 12 = .A)) := fun z => h1076 d bad z x1 x2 x3
  have u57 : (¬ (w 14 = .A)) := fun z => h525 d bad z u51 u53 u49 u55 u150 u142
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z u59 u60)
  have u70 : (¬ (w 17 = .U)) := fun z => h524 d bad u58 z
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h77 d bad u3 u36 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad u27 z
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad u27 z
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h258 d bad u48 x0 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h910 d bad x0 z u70)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h280 d bad u50 u69 z)
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h403 d bad u94 z u131 u134 u139 u145
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h1004 d bad u15 z x2 u139 u145 u131 u134 u3)
  have u30 : (¬ (w 7 = .U)) := fun z => h107 d bad x2 z u102
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  exact h1072 d bad u22 u29 x2 x3

private theorem h1078 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 1 = .A) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x2)
  have u12 : (¬ (w 2 = .G)) := fun z => h604 d bad u27 z
  have u4 : (¬ (w 0 = .G)) := fun z => h1071 d bad z u12
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1067 d bad u4 z x2)
  have u46 : (¬ (w 11 = .U)) := fun z => h384 d bad u3 z
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h814 d bad u48 z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h826 d bad z u87
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad u55 z u52 u51)
  have u71 : (¬ (w 17 = .C)) := fun z => h1075 d bad z u56
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h1017 d bad z u56
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad u27 z
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u53 : (¬ (w 13 = .A)) := fun z => h694 d bad z u48
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h77 d bad u3 u36 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad u27 z
  have u67 : (¬ (w 16 = .C)) := fun z => h834 d bad x0 z
  have u161 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h346 d bad x0 u83 z)
  have u60 : (¬ (w 14 = .G)) := fun z => h50 d bad z u67
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h452 d bad z u161
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h466 d bad z u161
  have u49 : (¬ (w 12 = .A)) := fun z => h1076 d bad z x0 x1 x2
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u57 : (¬ (w 14 = .A)) := fun z => h525 d bad z u51 u53 u49 u55 u150 u142
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z u59 u60)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad u58 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h1077 d bad z x0 x1 x2
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h1028 d bad u75 u71 z x2)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad u72 z)
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h262 d bad u48 u79 z)
  have u160 : (Compatible (w 15) (w 19)) := Classical.byContradiction (fun z => h342 d bad x0 u79 z)
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h482 d bad u160 z
  have u74 : (¬ (w 18 = .U)) := fun z => h351 d bad u65 z u163
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 u75 x2)
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h284 d bad u50 u73 z)
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h404 d bad u94 z u131 u134 u140 u146
  have u30 : (¬ (w 7 = .U)) := fun z => h107 d bad x1 z u102
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u22 : (¬ (w 5 = .U)) := fun z => h1072 d bad z u29 x1 x2
  have u13 : (¬ (w 3 = .A)) := fun z => h31 d bad z u22
  have u19 : (¬ (w 4 = .C)) := fun z => h991 d bad z u13 x1 u40
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h91 d bad x1 u14 z)
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h65 d bad u3 u20 z)
  exact h392 d bad u91 u98 u131 u134 u140 u146

private theorem h1079 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 14 = .G)) → (¬ (w 15 = .G)) → (w 11 = .G) → False := by
  intro x0 x1 x2
  have u51 : (¬ (w 12 = .C)) := fun z => h814 d bad x2 z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x2 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h826 d bad z u87
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z x2
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad u55 z u52 u51)
  have u59 : (¬ (w 14 = .C)) := fun z => h1017 d bad z u56
  have u63 : (¬ (w 15 = .C)) := fun z => h1020 d bad z u56 x2 x0 u51
  exact h511 d bad u63 u59 x0 x1

private theorem h1080 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 15 = .G)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x1)
  have u12 : (¬ (w 2 = .G)) := fun z => h604 d bad u27 z
  have u4 : (¬ (w 0 = .G)) := fun z => h1071 d bad z u12
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1067 d bad u4 z x1)
  have u46 : (¬ (w 11 = .U)) := fun z => h384 d bad u3 z
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h814 d bad u48 z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h826 d bad z u87
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad u55 z u52 u51)
  have u71 : (¬ (w 17 = .C)) := fun z => h1075 d bad z u56
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h1079 d bad z x0 u48)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad u60 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad u60 z
  have u72 : (¬ (w 17 = .G)) := fun z => h690 d bad z u60
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h254 d bad u48 u67 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h1028 d bad z u71 u72 x1)
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h705 d bad z u131 u134 u3 u138
  have u153 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h314 d bad u56 u75 z)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h322 d bad u60 u75 z)
  have u147 : (¬ (Compatible (w 12) (w 19))) := fun z => h463 d bad z u153
  have u158 : (¬ (Compatible (w 15) (w 17))) := fun z => h473 d bad u155 z
  have u70 : (¬ (w 17 = .U)) := fun z => h1029 d bad z u158 u147 u143 u52 x0 u63 u51
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h51 d bad u69 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h332 d bad z u69 u158
  have u49 : (¬ (w 12 = .A)) := fun z => h287 d bad z u78 u147
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 x0)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  exact h272 d bad u50 u61 u143

private theorem h1081 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 5 = .A) → (w 7 = .U) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x2)
  have u12 : (¬ (w 2 = .G)) := fun z => h604 d bad u27 z
  have u4 : (¬ (w 0 = .G)) := fun z => h1071 d bad z u12
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1067 d bad u4 z x2)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h793 d bad z u44
  have u8 : (¬ (w 1 = .G)) := fun z => h781 d bad u3 z
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h1080 d bad z x2)
  have u5 : (¬ (w 1 = .A)) := fun z => h1078 d bad u64 z x2
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad u27 z
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u100 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h100 d bad u6 x0 z)
  have u124 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h195 d bad x0 x1 z)
  have u110 : (¬ (Compatible (w 2) (w 4))) := fun z => h417 d bad u100 z
  have u121 : (¬ (Compatible (w 4) (w 8))) := fun z => h446 d bad z u124
  have u20 : (¬ (w 4 = .G)) := fun z => h141 d bad u11 z u110
  have u19 : (¬ (w 4 = .C)) := fun z => h185 d bad z u36 u121
  exact h5 d bad u17 u18 u19 u20

private theorem h1082 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .U) → (¬ (w 18 = .G)) → False := by
  intro x0 x1
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x1)
  have u12 : (¬ (w 2 = .G)) := fun z => h604 d bad u27 z
  have u4 : (¬ (w 0 = .G)) := fun z => h1071 d bad z u12
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1067 d bad u4 z x1)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h793 d bad z u44
  have u8 : (¬ (w 1 = .G)) := fun z => h781 d bad u3 z
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h1080 d bad z x1)
  have u5 : (¬ (w 1 = .A)) := fun z => h1078 d bad u64 z x1
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad u27 z
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u16 : (¬ (w 3 = .G)) := fun z => h586 d bad z u11
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h1081 d bad z x0 x1
  have u14 : (¬ (w 3 = .U)) := fun z => h32 d bad z u21
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u115 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h159 d bad u13 x0 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h92 d bad u6 u13 z)
  have u119 : (¬ (Compatible (w 4) (w 6))) := fun z => h437 d bad u115 z
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u20 : (¬ (w 4 = .G)) := fun z => h178 d bad z u27 u119
  have u19 : (¬ (w 4 = .C)) := fun z => h189 d bad z u40 u122
  exact h5 d bad u17 u18 u19 u20

private theorem h1083 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → (¬ (Compatible (w 12) (w 17))) → (¬ (Compatible (w 12) (w 19))) → (w 18 = .C) → False := by
  intro x0 x1 x2 x3
  have u77 : (¬ (w 19 = .A)) := fun z => h288 d bad x0 z x2
  have u69 : (¬ (w 17 = .A)) := fun z => h280 d bad x0 z x1
  have u70 : (¬ (w 17 = .U)) := fun z => h52 d bad z u77
  exact h910 d bad x3 u69 u70

private theorem h1084 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 17 = .G)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x1)
  have u12 : (¬ (w 2 = .G)) := fun z => h604 d bad u27 z
  have u4 : (¬ (w 0 = .G)) := fun z => h1071 d bad z u12
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1067 d bad u4 z x1)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h793 d bad z u44
  have u8 : (¬ (w 1 = .G)) := fun z => h781 d bad u3 z
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h1080 d bad z x1)
  have u5 : (¬ (w 1 = .A)) := fun z => h1078 d bad u64 z x1
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad u27 z
  have u30 : (¬ (w 7 = .U)) := fun z => h1082 d bad z x1
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h108 d bad u6 u29 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u46 : (¬ (w 11 = .U)) := fun z => h384 d bad u3 z
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h814 d bad u48 z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h826 d bad z u87
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad u55 z u52 u51)
  have u71 : (¬ (w 17 = .C)) := fun z => h1075 d bad z u56
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h77 d bad u3 u36 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h1028 d bad z u71 x0 x1)
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h258 d bad u48 u75 z)
  have u153 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h314 d bad u56 u75 z)
  have u147 : (¬ (Compatible (w 12) (w 19))) := fun z => h463 d bad z u153
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h403 d bad u94 u102 u131 u134 u139 z
  have u50 : (¬ (w 12 = .U)) := fun z => h1083 d bad z u145 u147 u75
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u78 : (¬ (w 19 = .U)) := fun z => h287 d bad u49 z u147
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad u49 z u145
  have u69 : (¬ (w 17 = .A)) := fun z => h51 d bad z u78
  exact h18 d bad u69 u70 u71 x0

private theorem h1085 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .A) → (¬ (w 18 = .G)) → False := by
  intro x0 x1
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x1)
  have u12 : (¬ (w 2 = .G)) := fun z => h604 d bad u27 z
  have u4 : (¬ (w 0 = .G)) := fun z => h1071 d bad z u12
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1067 d bad u4 z x1)
  have u46 : (¬ (w 11 = .U)) := fun z => h384 d bad u3 z
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h77 d bad u3 u36 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h814 d bad u48 z
  have u52 : (¬ (w 12 = .G)) := fun z => h826 d bad z u87
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad u55 z u52 u51)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h793 d bad z u44
  have u8 : (¬ (w 1 = .G)) := fun z => h781 d bad u3 z
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h1080 d bad z x1)
  have u5 : (¬ (w 1 = .A)) := fun z => h1078 d bad u64 z x1
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad u27 z
  have u30 : (¬ (w 7 = .U)) := fun z => h1082 d bad z x1
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h108 d bad u6 u29 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h1084 d bad z x1)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad u72 z)
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h262 d bad u48 u79 z)
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h404 d bad u94 u102 u131 u134 u140 z
  have u75 : (¬ (w 18 = .C)) := fun z => h838 d bad u72 z
  have u161 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h346 d bad u64 u83 z)
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h452 d bad z u161
  have u58 : (¬ (w 14 = .U)) := fun z => h267 d bad x0 z u142
  have u74 : (¬ (w 18 = .U)) := fun z => h283 d bad x0 z u146
  have u73 : (¬ (w 18 = .A)) := fun z => h887 d bad u64 u79 z u58
  exact h19 d bad u73 u74 u75 x1

private theorem h1086 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 18 = .G)) → False := by
  intro x0
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1047 d bad z x0)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad u27 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad u27 z
  have u12 : (¬ (w 2 = .G)) := fun z => h604 d bad u27 z
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u4 : (¬ (w 0 = .G)) := fun z => h1071 d bad z u12
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1067 d bad u4 z x0)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h781 d bad u3 z
  have u46 : (¬ (w 11 = .U)) := fun z => h384 d bad u3 z
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h77 d bad u3 u36 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h793 d bad z u44
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h814 d bad u48 z
  have u53 : (¬ (w 13 = .A)) := fun z => h694 d bad z u48
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h826 d bad z u87
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad u55 z u52 u51)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h1017 d bad z u56
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h1080 d bad z x0)
  have u67 : (¬ (w 16 = .C)) := fun z => h834 d bad u64 z
  have u161 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h346 d bad u64 u83 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h1078 d bad u64 z x0
  have u60 : (¬ (w 14 = .G)) := fun z => h50 d bad z u67
  have u142 : (¬ (Compatible (w 12) (w 14))) := fun z => h452 d bad z u161
  have u150 : (¬ (Compatible (w 13) (w 14))) := fun z => h466 d bad z u161
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u30 : (¬ (w 7 = .U)) := fun z => h1082 d bad z x0
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h108 d bad u6 u29 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h1084 d bad z x0)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h54 d bad u72 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h838 d bad u72 z
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h262 d bad u48 u79 z)
  have u160 : (Compatible (w 15) (w 19)) := Classical.byContradiction (fun z => h342 d bad u64 u79 z)
  have u146 : (¬ (Compatible (w 12) (w 18))) := fun z => h404 d bad u94 u102 u131 u134 u140 z
  have u163 : (¬ (Compatible (w 16) (w 18))) := fun z => h482 d bad u160 z
  have u49 : (¬ (w 12 = .A)) := fun z => h1085 d bad z x0
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u57 : (¬ (w 14 = .A)) := fun z => h525 d bad z u51 u53 u49 u55 u150 u142
  have u73 : (¬ (w 18 = .A)) := fun z => h284 d bad u50 z u146
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h15 d bad u57 z u59 u60)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 x0)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad u58 z)
  exact h351 d bad u65 u74 u163

private theorem h1087 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .C) → False := by
  intro x0
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  exact h837 d bad x0 u76

private theorem h1088 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .C) → False := by
  intro x0
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  exact h842 d bad u76 x0

private theorem h1089 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 17 = .G) → False := by
  intro x0
  have u79 : (¬ (w 19 = .C)) := fun z => h1088 d bad z
  exact h54 d bad x0 u79

private theorem h1090 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .U) → (w 15 = .G) → (¬ (w 12 = .G)) → (¬ (w 12 = .C)) → (w 12 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u70 : (¬ (w 17 = .U)) := fun z => h524 d bad x0 z
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h276 d bad x4 u65 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h280 d bad x4 u69 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h305 d bad z x1 u151
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad u55 z x2 x3)
  have u83 : (¬ (w 20 = .C)) := fun z => h370 d bad u76 z u167
  exact h46 d bad u56 u83

private theorem h1091 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (¬ (w 12 = .G)) → (w 12 = .U) → (¬ (w 12 = .C)) → False := by
  intro x0 x1 x2 x3
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u58 : (¬ (w 14 = .U)) := fun z => h1090 d bad z x0 x1 x3 x2
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h769 d bad x0 u58 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h536 d bad u57 z
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h268 d bad x2 u57 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u161 : (¬ (Compatible (w 15) (w 20))) := fun z => h452 d bad u142 z
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad u70 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h346 d bad x0 z u161
  have u147 : (Compatible (w 12) (w 19)) := Classical.byContradiction (fun z => h288 d bad x2 u77 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h46 d bad z u83
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h463 d bad u147 z
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h499 d bad z u56 x1 x3)
  exact h313 d bad u55 u76 u153

private theorem h1092 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 19 = .A) → (¬ (w 12 = .G)) → (¬ (w 12 = .C)) → (w 12 = .U) → False := by
  intro x0 x1 x2 x3
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u64 : (¬ (w 15 = .G)) := fun z => h1091 d bad z x1 x3 x2
  have u147 : (Compatible (w 12) (w 19)) := Classical.byContradiction (fun z => h288 d bad x3 x0 z)
  have u153 : (¬ (Compatible (w 13) (w 18))) := fun z => h463 d bad u147 z
  have u55 : (¬ (w 13 = .C)) := fun z => h313 d bad z u76 u153
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad u55 z x1 x2)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h1014 d bad u56 z)
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1033 d bad u56 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad u48 z)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h1079 d bad z u64 u48)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h25 d bad u3 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z u3
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad u60 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad u60 z
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h238 d bad u44 u83 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h353 d bad u67 u76 z)
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h254 d bad u48 u67 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h29 d bad u11 z)
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z u163
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h226 d bad u40 u87 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h340 d bad z x0 u160
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h705 d bad z u131 u134 u3 u138
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 u64)
  exact h272 d bad x3 u61 u143

private theorem h1094 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (¬ (w 3 = .U)) → (w 1 = .U) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 18)) → (w 0 = .G) → (Compatible (w 12) (w 17)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h66 d bad x6 x0 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h652 d bad x0 x1 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h391 d bad u91 z x3 x4 x5 x7
  exact h92 d bad x2 u13 u98

private theorem h1096 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .G) → (¬ (w 4 = .A)) → (w 1 = .U) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 18)) → (w 0 = .G) → (Compatible (w 12) (w 17)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1071 d bad x6 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h810 d bad x0 z
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad x0 u39 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h38 d bad z u35
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h418 d bad z u128
  have u25 : (¬ (w 6 = .A)) := fun z => h104 d bad x2 z u101
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad u26 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h592 d bad z u26
  have u19 : (¬ (w 4 = .C)) := fun z => h1094 d bad z u14 x2 x3 x4 x5 x6 x7
  exact h718 d bad x1 u19 u14 u33 x0 u15 u39 x2

private theorem h1097 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .U) → (¬ (w 7 = .G)) → (w 1 = .U) → (w 2 = .G) → False := by
  intro x0 x1 x2 x3
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h804 d bad x0 z
  have u30 : (¬ (w 7 = .U)) := fun z => h808 d bad z u33
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h112 d bad x2 u33 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z x1)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  exact h150 d bad x3 u31 u112

private theorem h1102 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (¬ (w 7 = .G)) → (¬ (w 7 = .A)) → (w 1 = .A) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 18)) → (w 0 = .G) → (Compatible (w 12) (w 17)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h806 d bad x0 z
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h78 d bad x7 u35 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad x2 z u31 x1)
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h403 d bad u94 z x4 x5 x6 x8
  exact h107 d bad x3 u30 u102

private theorem h1105 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .C)) → (w 7 = .A) → (w 1 = .A) → (w 2 = .G) → False := by
  intro x0 x1 x2 x3
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z x3
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z x3
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h588 d bad x1 u27 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h614 d bad u28 z
  have u17 : (¬ (w 4 = .A)) := fun z => h576 d bad z u16 u15
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad x3 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h737 d bad u16 x0 z u15 u39 x2)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 x0 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h186 d bad u20 u35 z)
  have u124 : (Compatible (w 5) (w 7)) := Classical.byContradiction (fun z => h196 d bad u22 x1 z)
  exact h446 d bad u121 u124

private theorem h1107 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 7 = .A) → (w 1 = .A) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 18)) → (w 0 = .G) → (Compatible (w 12) (w 17)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1071 d bad x5 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h588 d bad x0 u27 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h1105 d bad z x0 x1 u12)
  have u16 : (¬ (w 3 = .G)) := fun z => h614 d bad u28 z
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h66 d bad x5 u19 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h142 d bad u12 u19 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h391 d bad u91 z x2 x3 x4 x6
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u14 : (¬ (w 3 = .U)) := fun z => h91 d bad x1 z u98
  have u22 : (¬ (w 5 = .U)) := fun z => h99 d bad x1 z u100
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  exact h31 d bad u13 u22

private theorem h1108 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (w 1 = .A) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 18)) → (w 0 = .G) → (Compatible (w 12) (w 17)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1071 d bad x5 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u16 : (¬ (w 3 = .G)) := fun z => h798 d bad z x0
  have u91 : (Compatible (w 0) (w 4)) := Classical.byContradiction (fun z => h66 d bad x5 x0 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h142 d bad u12 x0 z)
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h391 d bad u91 z x2 x3 x4 x6
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u14 : (¬ (w 3 = .U)) := fun z => h91 d bad x1 z u98
  have u22 : (¬ (w 5 = .U)) := fun z => h99 d bad x1 z u100
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  exact h31 d bad u13 u22

private theorem h1109 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .G) → (w 1 = .A) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 18)) → (w 0 = .G) → (Compatible (w 12) (w 17)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u29 : (¬ (w 7 = .A)) := fun z => h1107 d bad z x1 x2 x3 x4 x5 x6
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h1102 d bad x0 z u29 x1 x2 x3 x4 x5 x6)
  exact h810 d bad u32 u35

private theorem h1110 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 1) (w 6)) → (w 1 = .A) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 18)) → (w 0 = .G) → (Compatible (w 12) (w 17)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1071 d bad x5 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u28 : (¬ (w 6 = .G)) := fun z => h1109 d bad z x1 x2 x3 x4 x5 x6
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z u27 u28
  have u29 : (¬ (w 7 = .A)) := fun z => h1107 d bad z x1 x2 x3 x4 x5 x6
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u128 : (¬ (Compatible (w 7) (w 9))) := fun z => h418 d bad x0 z
  have u93 : (¬ (Compatible (w 0) (w 7))) := fun z => h399 d bad z x0 x2 x3 x4 x6
  have u32 : (¬ (w 7 = .G)) := fun z => h214 d bad z u39 u128
  have u31 : (¬ (w 7 = .C)) := fun z => h74 d bad x5 z u93
  exact h8 d bad u29 u30 u31 u32

private theorem h1111 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .A) → (Compatible (w 9) (w 21)) → (Compatible (w 2) (w 11)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 18)) → (w 0 = .G) → (Compatible (w 12) (w 17)) → (w 12 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1071 d bad x5 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad x5 z)
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h127 d bad x0 x7 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h1108 d bad z x0 x1 x3 x4 x5 x6
  have u28 : (¬ (w 6 = .G)) := fun z => h1109 d bad z x0 x1 x3 x4 x5 x6
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z u27 u28
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h1110 d bad z x0 x1 x3 x4 x5 x6
  have u26 : (¬ (w 6 = .U)) := fun z => h103 d bad x0 z u101
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h728 d bad u28 u26 z u12 x0)
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h214 d bad u32 u39 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h35 d bad u25 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h726 d bad u19 z u25 u30 u128 u15 u27 x2 u39 u107 x0 u43)
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h111 d bad x0 u34 z)
  have u112 : (Compatible (w 2) (w 7)) := Classical.byContradiction (fun z => h150 d bad u12 u31 z)
  exact h423 d bad u103 u112

private theorem h1112 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .A) → (w 1 = .U) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 18)) → (w 0 = .G) → (Compatible (w 12) (w 17)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1071 d bad x5 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h96 d bad x1 x0 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h576 d bad x0 z u15)
  have u92 : (¬ (Compatible (w 0) (w 5))) := fun z => h395 d bad z u99 x2 x3 x4 x6
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  exact h70 d bad x5 u23 u92

private theorem h1113 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 6 = .G)) → (w 1 = .U) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 11) (w 18)) → (w 0 = .G) → (Compatible (w 12) (w 17)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1071 d bad x5 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h1112 d bad z x1 x2 x3 x4 x5 x6
  have u32 : (¬ (w 7 = .G)) := fun z => h1096 d bad z u17 x1 x2 x3 x4 x5 x6
  have u26 : (¬ (w 6 = .U)) := fun z => h1097 d bad z u32 x1 u12
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u30 : (¬ (w 7 = .U)) := fun z => h590 d bad z u27 x0
  have u29 : (¬ (w 7 = .A)) := fun z => h588 d bad z u27 x0
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 x0)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h104 d bad x1 u25 z)
  have u93 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h74 d bad x5 u31 z)
  exact h399 d bad u93 u101 x2 x3 x4 x6

private theorem h1114 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 12 = .G)) → (¬ (w 12 = .C)) → (w 12 = .U) → False := by
  intro x0 x1 x2
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u85 : (¬ (w 21 = .A)) := fun z => h824 d bad x2 z
  have u46 : (¬ (w 11 = .U)) := fun z => h40 d bad z u85
  have u77 : (¬ (w 19 = .A)) := fun z => h1092 d bad z x0 x1 x2
  have u70 : (¬ (w 17 = .U)) := fun z => h52 d bad z u77
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h280 d bad x2 u69 z)
  have u167 : (¬ (Compatible (w 18) (w 20))) := fun z => h458 d bad u145 z
  have u83 : (¬ (w 20 = .C)) := fun z => h370 d bad u76 z u167
  have u56 : (¬ (w 13 = .G)) := fun z => h46 d bad z u83
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h499 d bad z u56 x0 x1)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h45 d bad u55 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h968 d bad u55 z
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad u47 z)
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h257 d bad u47 u76 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad u4 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h782 d bad u4 z
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1071 d bad u4 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h794 d bad z u43
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h237 d bad u43 u84 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h154 d bad u12 u47 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h225 d bad u39 u88 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h1111 d bad z u131 u113 u134 u139 u4 u145 x2
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u17 : (¬ (w 4 = .A)) := fun z => h1112 d bad z u6 u131 u134 u139 u4 u145
  have u32 : (¬ (w 7 = .G)) := fun z => h1096 d bad z u17 u6 u131 u134 u139 u4 u145
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h1113 d bad z u6 u131 u134 u139 u4 u145)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h806 d bad u28 z
  have u16 : (¬ (w 3 = .G)) := fun z => h614 d bad u28 z
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h78 d bad u4 u35 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h403 d bad u94 z u131 u134 u139 u145
  have u29 : (¬ (w 7 = .A)) := fun z => h108 d bad u6 z u102
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u20 : (¬ (w 4 = .G)) := fun z => h619 d bad z u30 u16 u35 u15 u39 u6
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h5 d bad u17 u18 z u20)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h142 d bad u12 u19 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h1094 d bad u19 z u6 u131 u134 u139 u4 u145)
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad u14 z)
  exact h100 d bad u6 u21 u100

private theorem h1115 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → (w 12 = .U) → False := by
  intro x0 x1
  have u55 : (¬ (w 13 = .C)) := fun z => h818 d bad x0 z
  have u83 : (¬ (w 20 = .C)) := fun z => h822 d bad x0 z
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h498 d bad x1 u55 z)
  exact h46 d bad u56 u83

private theorem h1116 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .U) → False := by
  intro x0
  have u53 : (¬ (w 13 = .A)) := fun z => h816 d bad x0 z
  have u81 : (¬ (w 20 = .A)) := fun z => h820 d bad x0 z
  have u54 : (¬ (w 13 = .U)) := fun z => h44 d bad z u81
  have u52 : (¬ (w 12 = .G)) := fun z => h1115 d bad z x0
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h1114 d bad u52 z x0)
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad u51 z
  have u84 : (¬ (w 20 = .G)) := fun z => h821 d bad u51 z
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h14 d bad u53 u54 z u56)
  exact h45 d bad u55 u84

private theorem h1122 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .G) → (w 12 = .C) → False := by
  intro x0 x1
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x1
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u5 : (¬ (w 1 = .A)) := fun z => h486 d bad z u4 u3
  have u6 : (¬ (w 1 = .U)) := fun z => h779 d bad u1 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h1041 d bad z u10 u6 u5)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x1 z
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h1007 d bad u47 u56 u48 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h285 d bad x1 u76 z)
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h460 d bad u146 z
  have u69 : (¬ (w 17 = .A)) := fun z => h308 d bad u54 z u152
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad u70 z)
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h260 d bad u46 u77 z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h1037 d bad x0 u131 u140 u146 u134 u1 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h634 d bad u27 z u38 x0)
  have u101 : (Compatible (w 1) (w 6)) := Classical.byContradiction (fun z => h106 d bad x0 u27 z)
  have u93 : (Compatible (w 0) (w 7)) := Classical.byContradiction (fun z => h71 d bad u1 u30 z)
  exact h400 d bad u93 u101 u131 u134 u140 u146

private theorem h1123 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 3 = .G)) → (w 6 = .C) → (w 12 = .C) → False := by
  intro x0 x1 x2
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x2 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x2
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u6 : (¬ (w 1 = .U)) := fun z => h779 d bad u1 z
  have u5 : (¬ (w 1 = .A)) := fun z => h486 d bad z u4 u3
  have u8 : (¬ (w 1 = .G)) := fun z => h1122 d bad z x2
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h1041 d bad z u10 u6 u5)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x1 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad x1 z
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h113 d bad u7 u36 z)
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u30 : (¬ (w 7 = .U)) := fun z => h147 d bad u9 z u112
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h211 d bad u29 u38 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h418 d bad z u128
  have u28 : (¬ (w 6 = .G)) := fun z => h105 d bad u7 z u101
  have u19 : (¬ (w 4 = .C)) := fun z => h567 d bad z u28 u9 u7
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad x1 z
  have u17 : (¬ (w 4 = .A)) := fun z => h1050 d bad z u7 u38 u15
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x2 z
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h1007 d bad u47 u56 u48 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h285 d bad x2 u76 z)
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h460 d bad u146 z
  have u69 : (¬ (w 17 = .A)) := fun z => h308 d bad u54 z u152
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad u70 z)
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h260 d bad u46 u77 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h641 d bad z x0 u9 u7
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 x0)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad u17 u18 u19 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h97 d bad u7 u20 z)
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h67 d bad u1 u22 z)
  exact h396 d bad u92 u99 u131 u134 u140 u146

private theorem h1124 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 6 = .C) → (w 12 = .C) → False := by
  intro x0 x1
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x1 z
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x1
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u6 : (¬ (w 1 = .U)) := fun z => h779 d bad u1 z
  have u5 : (¬ (w 1 = .A)) := fun z => h486 d bad z u4 u3
  have u8 : (¬ (w 1 = .G)) := fun z => h1122 d bad z x1
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h1041 d bad z u10 u6 u5)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x1 z
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h1007 d bad u47 u56 u48 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h285 d bad x1 u76 z)
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h460 d bad u146 z
  have u69 : (¬ (w 17 = .A)) := fun z => h308 d bad u54 z u152
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad u70 z)
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h260 d bad u46 u77 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h805 d bad x0 z
  have u15 : (¬ (w 3 = .C)) := fun z => h570 d bad x0 z
  have u31 : (¬ (w 7 = .C)) := fun z => h809 d bad z u36
  have u103 : (Compatible (w 1) (w 8)) := Classical.byContradiction (fun z => h113 d bad u7 u36 z)
  have u17 : (¬ (w 4 = .A)) := fun z => h1050 d bad z u7 u38 u15
  have u112 : (¬ (Compatible (w 2) (w 7))) := fun z => h423 d bad u103 z
  have u30 : (¬ (w 7 = .U)) := fun z => h147 d bad u9 z u112
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u128 : (Compatible (w 7) (w 9)) := Classical.byContradiction (fun z => h211 d bad u29 u38 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h418 d bad z u128
  have u28 : (¬ (w 6 = .G)) := fun z => h105 d bad u7 z u101
  have u19 : (¬ (w 4 = .C)) := fun z => h567 d bad z u28 u9 u7
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h1123 d bad z x0 x1)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h93 d bad u7 u16 z)
  have u20 : (¬ (w 4 = .G)) := fun z => h802 d bad z u23
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h392 d bad z u98 u131 u134 u140 u146
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad u17 z u19 u20)
  exact h63 d bad u1 u18 u91

private theorem h1125 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .C) → False := by
  intro x0
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h814 d bad z x0
  have u56 : (¬ (w 13 = .G)) := fun z => h817 d bad x0 z
  have u88 : (¬ (w 21 = .G)) := fun z => h825 d bad x0 z
  have u146 : (Compatible (w 12) (w 18)) := Classical.byContradiction (fun z => h285 d bad x0 u76 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h41 d bad z u88
  have u152 : (¬ (Compatible (w 13) (w 17))) := fun z => h460 d bad u146 z
  have u4 : (¬ (w 0 = .G)) := fun z => h711 d bad z u47 u45
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h1007 d bad u47 u56 u48 z)
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u69 : (¬ (w 17 = .A)) := fun z => h308 d bad u54 z u152
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h40 d bad u46 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h384 d bad z u46
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u5 : (¬ (w 1 = .A)) := fun z => h486 d bad z u4 u3
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad u70 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h779 d bad u1 z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u140 : (Compatible (w 11) (w 19)) := Classical.byContradiction (fun z => h260 d bad u46 u77 z)
  have u134 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h236 d bad u42 u81 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h1041 d bad z u10 u6 u5)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z u9
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h224 d bad u38 u85 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h1122 d bad z x0
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u27 : (¬ (w 6 = .C)) := fun z => h1124 d bad z x0
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h1039 d bad z u7 u131 u140 u146 u134 u1 u27)
  have u28 : (¬ (w 6 = .G)) := fun z => h806 d bad z u31
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h750 d bad u31 u26 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h567 d bad z u28 u9 u7
  have u13 : (¬ (w 3 = .A)) := fun z => h565 d bad u25 z
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h954 d bad z u31 u13 u9 u7 u27)
  have u20 : (¬ (w 4 = .G)) := fun z => h666 d bad z u14 u13
  have u98 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h93 d bad u7 u16 z)
  have u122 : (¬ (Compatible (w 4) (w 9))) := fun z => h412 d bad u98 z
  have u91 : (¬ (Compatible (w 0) (w 4))) := fun z => h392 d bad z u98 u131 u134 u140 u146
  have u17 : (¬ (w 4 = .A)) := fun z => h187 d bad z u38 u122
  have u18 : (¬ (w 4 = .U)) := fun z => h63 d bad u1 z u91
  exact h5 d bad u17 u18 u19 u20

private theorem h1126 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 14 = .G) → (w 1 = .C) → False := by
  intro x0 x1
  have u51 : (¬ (w 12 = .C)) := fun z => h1125 d bad z
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u4 : (¬ (w 0 = .G)) := fun z => h782 d bad z x1
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u44 : (¬ (w 10 = .G)) := fun z => h793 d bad x1 z
  have u3 : (¬ (w 0 = .C)) := fun z => h25 d bad z u44
  have u56 : (¬ (w 13 = .G)) := fun z => h1033 d bad z u3
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u48 : (¬ (w 11 = .G)) := fun z => h380 d bad u1 z
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h1007 d bad u47 u56 u48 z)
  have u57 : (¬ (w 14 = .A)) := fun z => h941 d bad z u54
  have u69 : (¬ (w 17 = .A)) := fun z => h937 d bad u54 z
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u58 : (¬ (w 14 = .U)) := fun z => h524 d bad z u70
  have u64 : (¬ (w 15 = .G)) := fun z => h769 d bad z u58 u57
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad u70 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h600 d bad u47 u51 z u48)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad x0 z
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h353 d bad u67 u76 z)
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h278 d bad u52 u67 z)
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z u163
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  have u62 : (¬ (w 15 = .U)) := fun z => h340 d bad z u77 u160
  have u61 : (¬ (w 15 = .A)) := fun z => h304 d bad u54 z u151
  exact h16 d bad u61 u62 u63 u64

private theorem h1127 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .C) → False := by
  intro x0
  have u2 : (¬ (w 0 = .U)) := fun z => h932 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h1125 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h933 d bad z
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h782 d bad z x0
  have u12 : (¬ (w 2 = .G)) := fun z => h785 d bad x0 z
  have u40 : (¬ (w 9 = .G)) := fun z => h789 d bad x0 z
  have u44 : (¬ (w 10 = .G)) := fun z => h793 d bad x0 z
  have u47 : (¬ (w 11 = .C)) := fun z => h744 d bad z u4
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u3 : (¬ (w 0 = .C)) := fun z => h25 d bad z u44
  have u56 : (¬ (w 13 = .G)) := fun z => h1033 d bad z u3
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h23 d bad u1 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h380 d bad u1 z
  have u10 : (¬ (w 2 = .U)) := fun z => h562 d bad z u1
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h600 d bad u47 u51 z u48)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h1007 d bad u47 u56 u48 z)
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u107 : (Compatible (w 1) (w 12)) := Classical.byContradiction (fun z => h129 d bad x0 u52 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h937 d bad u54 z
  have u57 : (¬ (w 14 = .A)) := fun z => h941 d bad z u54
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h27 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h559 d bad z u9
  have u26 : (¬ (w 6 = .U)) := fun z => h566 d bad z u9
  have u113 : (Compatible (w 2) (w 11)) := Classical.byContradiction (fun z => h151 d bad u9 u46 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u58 : (¬ (w 14 = .U)) := fun z => h524 d bad z u70
  have u64 : (¬ (w 15 = .G)) := fun z => h769 d bad z u58 u57
  have u60 : (¬ (w 14 = .G)) := fun z => h1126 d bad z x0
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h15 d bad u57 u58 z u60)
  have u16 : (¬ (w 3 = .G)) := fun z => h964 d bad u59 z u64 u52 x0
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h963 d bad u16 u64 z u52 x0 u60)
  have u27 : (¬ (w 6 = .C)) := fun z => h1051 d bad u16 u107 x0 u113 u9 u42 z
  exact h947 d bad u19 u113 u26 u14 u38 u107 u42 u27

private theorem h1128 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 12 = .G) → False := by
  intro x0
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h1125 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h1127 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u47 : (¬ (w 11 = .C)) := fun z => h813 d bad z x0
  have u55 : (¬ (w 13 = .C)) := fun z => h818 d bad x0 z
  have u83 : (¬ (w 20 = .C)) := fun z => h822 d bad x0 z
  have u56 : (¬ (w 13 = .G)) := fun z => h46 d bad z u83
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h1032 d bad u56 z u55 u51)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h44 d bad u54 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h937 d bad u54 z
  have u57 : (¬ (w 14 = .A)) := fun z => h941 d bad z u54
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h52 d bad u70 z)
  have u58 : (¬ (w 14 = .U)) := fun z => h524 d bad z u70
  have u64 : (¬ (w 15 = .G)) := fun z => h769 d bad z u58 u57
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h971 d bad u47 u64 u81 u7 z u51)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad u60 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad u60 z
  have u163 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h353 d bad u67 u76 z)
  have u144 : (Compatible (w 12) (w 16)) := Classical.byContradiction (fun z => h278 d bad x0 u67 z)
  have u160 : (¬ (Compatible (w 15) (w 19))) := fun z => h482 d bad z u163
  have u151 : (¬ (Compatible (w 13) (w 15))) := fun z => h457 d bad u144 z
  have u62 : (¬ (w 15 = .U)) := fun z => h340 d bad z u77 u160
  have u61 : (¬ (w 15 = .A)) := fun z => h304 d bad u54 z u151
  exact h16 d bad u61 u62 u63 u64

private theorem h1129 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 12 = .A)) → False := by
  intro x0
  have u52 : (¬ (w 12 = .G)) := fun z => h1128 d bad z
  have u50 : (¬ (w 12 = .U)) := fun z => h1116 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h1125 d bad z
  exact h13 d bad x0 u50 u51 u52

private theorem h1131 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .U) → False := by
  intro x0
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h1129 d bad z)
  exact h815 d bad u49 x0

private theorem h1137 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 4 = .C) → (¬ (w 11 = .G)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → False := by
  intro x0 x1 x2 x3
  have u52 : (¬ (w 12 = .G)) := fun z => h1128 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h1131 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h1125 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h1129 d bad z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1127 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h1014 d bad z x1
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1032 d bad u56 u54 z u51)
  have u153 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h313 d bad u55 u76 z)
  have u147 : (¬ (Compatible (w 12) (w 19))) := fun z => h463 d bad z u153
  have u78 : (¬ (w 19 = .U)) := fun z => h287 d bad u49 z u147
  have u69 : (¬ (w 17 = .A)) := fun z => h51 d bad z u78
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h279 d bad u49 u70 z)
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h600 d bad z u51 u52 x1)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad u47 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad u4 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h794 d bad z u43
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1071 d bad u4 z)
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h257 d bad u47 u76 z)
  have u110 : (Compatible (w 2) (w 4)) := Classical.byContradiction (fun z => h142 d bad u12 x0 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h1108 d bad x0 z x2 x3 u139 u4 u145
  have u100 : (¬ (Compatible (w 1) (w 5))) := fun z => h417 d bad z u110
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u21 : (¬ (w 5 = .A)) := fun z => h100 d bad u6 z u100
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h1094 d bad x0 z u6 x2 x3 u139 u4 u145)
  exact h32 d bad u14 u21

private theorem h1138 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 3 = .U) → (¬ (w 4 = .A)) → (¬ (w 11 = .G)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → False := by
  intro x0 x1 x2 x3 x4
  have u52 : (¬ (w 12 = .G)) := fun z => h1128 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h1131 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h1125 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h1129 d bad z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1127 d bad z
  have u19 : (¬ (w 4 = .C)) := fun z => h1137 d bad z x2 x3 x4
  have u56 : (¬ (w 13 = .G)) := fun z => h1014 d bad z x2
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1032 d bad u56 u54 z u51)
  have u153 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h313 d bad u55 u76 z)
  have u147 : (¬ (Compatible (w 12) (w 19))) := fun z => h463 d bad z u153
  have u78 : (¬ (w 19 = .U)) := fun z => h287 d bad u49 z u147
  have u69 : (¬ (w 17 = .A)) := fun z => h51 d bad z u78
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h279 d bad u49 u70 z)
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h600 d bad z u51 u52 x2)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad u47 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1071 d bad u4 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad u4 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h794 d bad z u43
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h257 d bad u47 u76 z)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h800 d bad z u21
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad x1 u18 u19 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h802 d bad u20 z
  have u122 : (Compatible (w 4) (w 9)) := Classical.byContradiction (fun z => h190 d bad u20 u39 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h34 d bad z u23
  have u98 : (¬ (Compatible (w 1) (w 3))) := fun z => h412 d bad z u122
  have u5 : (¬ (w 1 = .A)) := fun z => h91 d bad z x0 u98
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h1113 d bad z u6 x3 x4 u139 u4 u145)
  have u32 : (¬ (w 7 = .G)) := fun z => h1096 d bad z x1 u6 x3 x4 u139 u4 u145
  have u13 : (¬ (w 3 = .A)) := fun z => h92 d bad u6 z u98
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h806 d bad u28 z
  have u30 : (¬ (w 7 = .U)) := fun z => h661 d bad u20 z u16 u35 u13
  have u94 : (Compatible (w 0) (w 8)) := Classical.byContradiction (fun z => h78 d bad u4 u35 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u102 : (¬ (Compatible (w 1) (w 7))) := fun z => h403 d bad u94 z x3 x4 u139 u145
  exact h108 d bad u6 u29 u102

private theorem h1139 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 1 = .U) → (¬ (w 4 = .A)) → (¬ (w 11 = .G)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → False := by
  intro x0 x1 x2 x3 x4
  have u52 : (¬ (w 12 = .G)) := fun z => h1128 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h1131 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h1125 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h1129 d bad z)
  have u14 : (¬ (w 3 = .U)) := fun z => h1138 d bad z x1 x2 x3 x4
  have u19 : (¬ (w 4 = .C)) := fun z => h1137 d bad z x2 x3 x4
  have u56 : (¬ (w 13 = .G)) := fun z => h1014 d bad z x2
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1032 d bad u56 u54 z u51)
  have u153 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h313 d bad u55 u76 z)
  have u147 : (¬ (Compatible (w 12) (w 19))) := fun z => h463 d bad z u153
  have u78 : (¬ (w 19 = .U)) := fun z => h287 d bad u49 z u147
  have u69 : (¬ (w 17 = .A)) := fun z => h51 d bad z u78
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h279 d bad u49 u70 z)
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h600 d bad z u51 u52 x2)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad u47 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1071 d bad u4 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h30 d bad u12 z)
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h257 d bad u47 u76 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h1113 d bad z x0 x3 x4 u139 u4 u145)
  have u32 : (¬ (w 7 = .G)) := fun z => h1096 d bad z x1 x0 x3 x4 u139 u4 u145
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h38 d bad u28 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h806 d bad u28 z
  have u16 : (¬ (w 3 = .G)) := fun z => h614 d bad u28 z
  have u26 : (¬ (w 6 = .U)) := fun z => h1097 d bad z u32 x0 u12
  have u18 : (¬ (w 4 = .U)) := fun z => h578 d bad z u16 u15
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h5 d bad x1 u18 u19 z)
  have u121 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h548 d bad z u18 u27 u14 u19 u15 u26)
  have u124 : (¬ (Compatible (w 5) (w 7))) := fun z => h544 d bad z u18 u14 u19 u15 u26 u27
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h31 d bad u13 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h619 d bad u20 z u16 u35 u15 u39 x0
  have u123 : (¬ (Compatible (w 5) (w 6))) := fun z => h445 d bad u121 z
  exact h549 d bad u22 u123 u124 u30 u26 u31 u27

private theorem h1140 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 4 = .A)) → (¬ (w 11 = .G)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → False := by
  intro x0 x1 x2 x3
  have u52 : (¬ (w 12 = .G)) := fun z => h1128 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h1131 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h1125 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h1129 d bad z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1127 d bad z
  have u19 : (¬ (w 4 = .C)) := fun z => h1137 d bad z x1 x2 x3
  have u56 : (¬ (w 13 = .G)) := fun z => h1014 d bad z x1
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1032 d bad u56 u54 z u51)
  have u153 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h313 d bad u55 u76 z)
  have u147 : (¬ (Compatible (w 12) (w 19))) := fun z => h463 d bad z u153
  have u78 : (¬ (w 19 = .U)) := fun z => h287 d bad u49 z u147
  have u69 : (¬ (w 17 = .A)) := fun z => h51 d bad z u78
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h279 d bad u49 u70 z)
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h600 d bad z u51 u52 x1)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad u47 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1071 d bad u4 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad u4 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h794 d bad z u43
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h257 d bad u47 u76 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h1138 d bad z x0 x1 x2 x3
  have u6 : (¬ (w 1 = .U)) := fun z => h1139 d bad z x0 x1 x2 x3
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u28 : (¬ (w 6 = .G)) := fun z => h1109 d bad z u5 x2 x3 u139 u4 u145
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h1110 d bad z u5 x2 x3 u139 u4 u145
  have u26 : (¬ (w 6 = .U)) := fun z => h103 d bad u5 z u101
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u13 : (¬ (w 3 = .A)) := fun z => h565 d bad u25 z
  have u20 : (¬ (w 4 = .G)) := fun z => h666 d bad z u14 u13
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h5 d bad x0 z u19 u20)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u99 : (Compatible (w 1) (w 4)) := Classical.byContradiction (fun z => h95 d bad u5 u18 z)
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h70 d bad u4 u23 z)
  exact h395 d bad u92 u99 x2 x3 u139 u145

private theorem h1141 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 11 = .G)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → False := by
  intro x0 x1 x2
  have u52 : (¬ (w 12 = .G)) := fun z => h1128 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h1125 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h1131 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h1129 d bad z)
  have u7 : (¬ (w 1 = .C)) := fun z => h1127 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h1014 d bad z x0
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h600 d bad z u51 u52 x0)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1032 d bad u56 u54 z u51)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad u47 z)
  have u139 : (Compatible (w 11) (w 18)) := Classical.byContradiction (fun z => h257 d bad u47 u76 z)
  have u153 : (Compatible (w 13) (w 18)) := Classical.byContradiction (fun z => h313 d bad u55 u76 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad u4 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1071 d bad u4 z)
  have u147 : (¬ (Compatible (w 12) (w 19))) := fun z => h463 d bad z u153
  have u8 : (¬ (w 1 = .G)) := fun z => h794 d bad z u43
  have u27 : (¬ (w 6 = .C)) := fun z => h604 d bad z u12
  have u15 : (¬ (w 3 = .C)) := fun z => h610 d bad z u12
  have u78 : (¬ (w 19 = .U)) := fun z => h287 d bad u49 z u147
  have u69 : (¬ (w 17 = .A)) := fun z => h51 d bad z u78
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h18 d bad u69 z u71 u72)
  have u145 : (Compatible (w 12) (w 17)) := Classical.byContradiction (fun z => h279 d bad u49 u70 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h1137 d bad z x0 x1 x2
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h1140 d bad z x0 x1 x2)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h576 d bad u17 z u15)
  have u6 : (¬ (w 1 = .U)) := fun z => h1112 d bad u17 z x1 x2 u139 u4 u145
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h34 d bad u16 z)
  have u28 : (¬ (w 6 = .G)) := fun z => h614 d bad z u16
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u92 : (Compatible (w 0) (w 5)) := Classical.byContradiction (fun z => h70 d bad u4 u23 z)
  have u101 : (¬ (Compatible (w 1) (w 6))) := fun z => h1110 d bad z u5 x1 x2 u139 u4 u145
  have u99 : (¬ (Compatible (w 1) (w 4))) := fun z => h395 d bad u92 z x1 x2 u139 u145
  have u26 : (¬ (w 6 = .U)) := fun z => h103 d bad u5 z u101
  have u18 : (¬ (w 4 = .U)) := fun z => h95 d bad u5 z u99
  exact h978 d bad u26 u18 u28 u19 u23 u12 u5 u27

private theorem h1143 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 15 = .G) → (w 20 = .C) → False := by
  intro x0 x1
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u71 : (¬ (w 17 = .C)) := fun z => h1087 d bad z
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h1129 d bad z)
  have u167 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h370 d bad u76 x1 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h458 d bad z u167
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad u49 z u145
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h18 d bad z u70 u71 u72)
  have u57 : (¬ (w 14 = .A)) := fun z => h536 d bad z u69
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h769 d bad x0 z u57)
  have u161 : (Compatible (w 15) (w 20)) := Classical.byContradiction (fun z => h346 d bad x0 x1 z)
  have u142 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h267 d bad u49 u58 z)
  exact h452 d bad u142 u161

private theorem h1144 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → False := by
  intro x0 x1
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h1129 d bad z)
  have u72 : (¬ (w 17 = .G)) := fun z => h1089 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h1086 d bad z)
  have u52 : (¬ (w 12 = .G)) := fun z => h1128 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h1125 d bad z
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h1141 d bad z x0 x1)
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z u48
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad u55 z u52 u51)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h46 d bad u56 z)
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1033 d bad u56 z)
  have u167 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h370 d bad u76 u83 z)
  have u145 : (¬ (Compatible (w 12) (w 17))) := fun z => h458 d bad z u167
  have u70 : (¬ (w 17 = .U)) := fun z => h279 d bad u49 z u145
  have u64 : (¬ (w 15 = .G)) := fun z => h1143 d bad z u83
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h1079 d bad z u64 u48)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h50 d bad u60 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h830 d bad u60 z
  have u138 : (Compatible (w 11) (w 16)) := Classical.byContradiction (fun z => h254 d bad u48 u67 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h777 d bad u76 z u72 u67 u70
  have u143 : (¬ (Compatible (w 12) (w 15))) := fun z => h705 d bad z x0 x1 u3 u138
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad u61 z u63 u64)
  exact h271 d bad u49 u62 u143

private theorem h1145 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 11 = .G) → (¬ (Compatible (w 9) (w 21))) → False := by
  intro x0 x1
  have u51 : (¬ (w 12 = .C)) := fun z => h1125 d bad z
  have u52 : (¬ (w 12 = .G)) := fun z => h1128 d bad z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h42 d bad x0 z)
  have u55 : (¬ (w 13 = .C)) := fun z => h968 d bad z x0
  have u40 : (¬ (w 9 = .G)) := fun z => h226 d bad z u87 x1
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h499 d bad u55 z u52 u51)
  have u11 : (¬ (w 2 = .C)) := fun z => h29 d bad z u40
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1033 d bad u56 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h583 d bad z u3
  have u10 : (¬ (w 2 = .U)) := fun z => h584 d bad z u3
  have u9 : (¬ (w 2 = .A)) := fun z => h585 d bad z u3
  exact h3 d bad u9 u10 u11 u12

private theorem h1146 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (Compatible (w 9) (w 21))) → False := by
  intro x0
  have u52 : (¬ (w 12 = .G)) := fun z => h1128 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h1125 d bad z
  have u48 : (¬ (w 11 = .G)) := fun z => h1145 d bad z x0
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h600 d bad z u51 u52 u48)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h41 d bad u47 z)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad u47 z)
  have u39 : (¬ (w 9 = .C)) := fun z => h225 d bad z u88 x0
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h1071 d bad u4 z)
  exact h30 d bad u12 u39

private theorem h1147 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (Compatible (w 10) (w 20)) → False := by
  intro x0
  have u131 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h1146 d bad z)
  exact h1144 d bad u131 x0

private theorem h1148 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 11 = .G)) → False := by
  intro x0
  have u52 : (¬ (w 12 = .G)) := fun z => h1128 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h1125 d bad z
  have u54 : (¬ (w 13 = .U)) := fun z => h1131 d bad z
  have u134 : (¬ (Compatible (w 10) (w 20))) := fun z => h1147 d bad z
  have u56 : (¬ (w 13 = .G)) := fun z => h1014 d bad z x0
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h600 d bad z u51 u52 x0)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h1032 d bad u56 u54 z u51)
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h744 d bad u47 z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h45 d bad u55 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h26 d bad u4 z)
  exact h237 d bad u43 u84 u134

private theorem h1151 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 13 = .C) → False := by
  intro x0
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h1148 d bad z)
  exact h968 d bad x0 u48

private theorem h1153 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 13 = .G)) → False := by
  intro x0
  have u55 : (¬ (w 13 = .C)) := fun z => h1151 d bad z
  have u52 : (¬ (w 12 = .G)) := fun z => h1128 d bad z
  have u51 : (¬ (w 12 = .C)) := fun z => h1125 d bad z
  exact h499 d bad u55 x0 u52 u51

private theorem h1155 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 20 = .C)) → False := by
  intro x0
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h1153 d bad z)
  exact h46 d bad u56 x0

private theorem h1157 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (¬ (w 0 = .C)) → False := by
  intro x0
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h1153 d bad z)
  exact h1033 d bad u56 x0

private theorem h1160 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : (w 10 = .G) → False := by
  intro x0
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h1155 d bad z)
  have u134 : (¬ (Compatible (w 10) (w 20))) := fun z => h1147 d bad z
  exact h238 d bad x0 u83 u134

private theorem h1165 {w : Sequence 22} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) : False := by
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1157 d bad z)
  have u44 : (¬ (w 10 = .G)) := fun z => h1160 d bad z
  exact h25 d bad u3 u44

theorem law {w : Sequence 22} (d : UniqueDesigns w target) : ¬ (ExchangeColor.family (w 0) = ExchangeColor.family (w 11)) := h1165 d
#print axioms law
end Port11
