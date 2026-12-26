import IsolatedPairs.RivalList
import IsolatedPairs.Eligible
import IsolatedPairs.ExchangeColor
open RNA
namespace ChainMiddle
set_option autoImplicit false
set_option maxHeartbeats 0
set_option maxRecDepth 32000
macro "edge!" i:num j:num : term => `((⟨$i,$j,by decide⟩ : Arc 24))
def target : SecondaryStructure 24 := RivalList.make [edge! 0 23, edge! 1 21, edge! 2 4, edge! 5 20, edge! 6 18, edge! 7 9, edge! 10 17, edge! 11 15, edge! 12 14] (by decide)
private theorem h1 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 0 = .A)) → (¬ (w 0 = .U)) → (¬ (w 0 = .C)) → (¬ (w 0 = .G)) → False := fun a b c d => by cases eq : w 0 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h2 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 1 = .A)) → (¬ (w 1 = .U)) → (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → False := fun a b c d => by cases eq : w 1 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h3 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 2 = .A)) → (¬ (w 2 = .U)) → (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → False := fun a b c d => by cases eq : w 2 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h4 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 3 = .A)) → (¬ (w 3 = .U)) → (¬ (w 3 = .C)) → (¬ (w 3 = .G)) → False := fun a b c d => by cases eq : w 3 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h6 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 5 = .A)) → (¬ (w 5 = .U)) → (¬ (w 5 = .C)) → (¬ (w 5 = .G)) → False := fun a b c d => by cases eq : w 5 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h7 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 6 = .A)) → (¬ (w 6 = .U)) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → False := fun a b c d => by cases eq : w 6 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h8 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 7 = .A)) → (¬ (w 7 = .U)) → (¬ (w 7 = .C)) → (¬ (w 7 = .G)) → False := fun a b c d => by cases eq : w 7 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h9 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 8 = .A)) → (¬ (w 8 = .U)) → (¬ (w 8 = .C)) → (¬ (w 8 = .G)) → False := fun a b c d => by cases eq : w 8 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h10 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 9 = .A)) → (¬ (w 9 = .U)) → (¬ (w 9 = .C)) → (¬ (w 9 = .G)) → False := fun a b c d => by cases eq : w 9 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h11 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 10 = .A)) → (¬ (w 10 = .U)) → (¬ (w 10 = .C)) → (¬ (w 10 = .G)) → False := fun a b c d => by cases eq : w 10 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h17 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 16 = .A)) → (¬ (w 16 = .U)) → (¬ (w 16 = .C)) → (¬ (w 16 = .G)) → False := fun a b c d => by cases eq : w 16 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h20 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 19 = .A)) → (¬ (w 19 = .U)) → (¬ (w 19 = .C)) → (¬ (w 19 = .G)) → False := fun a b c d => by cases eq : w 19 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h22 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 21 = .A)) → (¬ (w 21 = .U)) → (¬ (w 21 = .C)) → (¬ (w 21 = .G)) → False := fun a b c d => by cases eq : w 21 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h23 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 22 = .A)) → (¬ (w 22 = .U)) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → False := fun a b c d => by cases eq : w 22 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h25 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .A) → (¬ (w 23 = .U)) → False := fun a b => b ((d.1 (edge! 0 23) (by decide) : w 23 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h26 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .U) → (¬ (w 23 = .A)) → False := fun a b => b ((d.1 (edge! 0 23) (by decide) : w 23 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h27 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .C) → (¬ (w 23 = .G)) → False := fun a b => b ((d.1 (edge! 0 23) (by decide) : w 23 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h28 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .G) → (¬ (w 23 = .C)) → False := fun a b => b ((d.1 (edge! 0 23) (by decide) : w 23 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h29 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (¬ (w 21 = .U)) → False := fun a b => b ((d.1 (edge! 1 21) (by decide) : w 21 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h30 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → (¬ (w 21 = .A)) → False := fun a b => b ((d.1 (edge! 1 21) (by decide) : w 21 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h31 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .C) → (¬ (w 21 = .G)) → False := fun a b => b ((d.1 (edge! 1 21) (by decide) : w 21 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h32 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .G) → (¬ (w 21 = .C)) → False := fun a b => b ((d.1 (edge! 1 21) (by decide) : w 21 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h33 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (¬ (w 4 = .U)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h34 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (¬ (w 4 = .A)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h35 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (¬ (w 4 = .G)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h36 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (¬ (w 4 = .C)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h37 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .A) → (¬ (w 20 = .U)) → False := fun a b => b ((d.1 (edge! 5 20) (by decide) : w 20 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h38 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .U) → (¬ (w 20 = .A)) → False := fun a b => b ((d.1 (edge! 5 20) (by decide) : w 20 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h39 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .C) → (¬ (w 20 = .G)) → False := fun a b => b ((d.1 (edge! 5 20) (by decide) : w 20 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h40 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .G) → (¬ (w 20 = .C)) → False := fun a b => b ((d.1 (edge! 5 20) (by decide) : w 20 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h41 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .A) → (¬ (w 18 = .U)) → False := fun a b => b ((d.1 (edge! 6 18) (by decide) : w 18 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h42 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .U) → (¬ (w 18 = .A)) → False := fun a b => b ((d.1 (edge! 6 18) (by decide) : w 18 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h43 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .C) → (¬ (w 18 = .G)) → False := fun a b => b ((d.1 (edge! 6 18) (by decide) : w 18 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h44 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .G) → (¬ (w 18 = .C)) → False := fun a b => b ((d.1 (edge! 6 18) (by decide) : w 18 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h45 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .A) → (¬ (w 9 = .U)) → False := fun a b => b ((d.1 (edge! 7 9) (by decide) : w 9 = (w 7).comp).trans (congrArg Nucleotide.comp a))

private theorem h46 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .U) → (¬ (w 9 = .A)) → False := fun a b => b ((d.1 (edge! 7 9) (by decide) : w 9 = (w 7).comp).trans (congrArg Nucleotide.comp a))

private theorem h47 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (¬ (w 9 = .G)) → False := fun a b => b ((d.1 (edge! 7 9) (by decide) : w 9 = (w 7).comp).trans (congrArg Nucleotide.comp a))

private theorem h48 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (¬ (w 9 = .C)) → False := fun a b => b ((d.1 (edge! 7 9) (by decide) : w 9 = (w 7).comp).trans (congrArg Nucleotide.comp a))

private theorem h49 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .A) → (¬ (w 17 = .U)) → False := fun a b => b ((d.1 (edge! 10 17) (by decide) : w 17 = (w 10).comp).trans (congrArg Nucleotide.comp a))

private theorem h50 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .U) → (¬ (w 17 = .A)) → False := fun a b => b ((d.1 (edge! 10 17) (by decide) : w 17 = (w 10).comp).trans (congrArg Nucleotide.comp a))

private theorem h51 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .C) → (¬ (w 17 = .G)) → False := fun a b => b ((d.1 (edge! 10 17) (by decide) : w 17 = (w 10).comp).trans (congrArg Nucleotide.comp a))

private theorem h52 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .G) → (¬ (w 17 = .C)) → False := fun a b => b ((d.1 (edge! 10 17) (by decide) : w 17 = (w 10).comp).trans (congrArg Nucleotide.comp a))

private theorem h63 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .C) → (w 1 = .G) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h65 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .A) → (w 22 = .U) → (¬ (Compatible (w 0) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h66 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .U) → (w 22 = .A) → (¬ (Compatible (w 0) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h67 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .C) → (w 22 = .G) → (¬ (Compatible (w 0) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h68 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .G) → (w 22 = .C) → (¬ (Compatible (w 0) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h69 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (w 2 = .U) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h70 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → (w 2 = .A) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h71 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .C) → (w 2 = .G) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h72 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .G) → (w 2 = .C) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h73 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (w 3 = .U) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h74 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → (w 3 = .A) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h75 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .C) → (w 3 = .G) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h76 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .G) → (w 3 = .C) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h77 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (w 5 = .U) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h78 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → (w 5 = .A) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h79 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .C) → (w 5 = .G) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h80 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .G) → (w 5 = .C) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h81 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (w 7 = .U) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h82 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → (w 7 = .A) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h83 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .C) → (w 7 = .G) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h84 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .G) → (w 7 = .C) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h85 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (w 9 = .U) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h86 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → (w 9 = .A) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h87 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .C) → (w 9 = .G) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h88 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .G) → (w 9 = .C) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h89 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (w 18 = .U) → (¬ (Compatible (w 1) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h90 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → (w 18 = .A) → (¬ (Compatible (w 1) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h91 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .C) → (w 18 = .G) → (¬ (Compatible (w 1) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h92 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .G) → (w 18 = .C) → (¬ (Compatible (w 1) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h93 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (w 19 = .U) → (¬ (Compatible (w 1) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h94 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → (w 19 = .A) → (¬ (Compatible (w 1) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h95 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .C) → (w 19 = .G) → (¬ (Compatible (w 1) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h96 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .G) → (w 19 = .C) → (¬ (Compatible (w 1) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h97 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (w 22 = .U) → (¬ (Compatible (w 1) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h98 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → (w 22 = .A) → (¬ (Compatible (w 1) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h99 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .C) → (w 22 = .G) → (¬ (Compatible (w 1) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h100 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .G) → (w 22 = .C) → (¬ (Compatible (w 1) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h101 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (w 3 = .U) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h102 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (w 3 = .A) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h103 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (w 3 = .G) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h104 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (w 3 = .C) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h105 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (w 8 = .U) → (¬ (Compatible (w 2) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h106 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (w 8 = .A) → (¬ (Compatible (w 2) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h107 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (w 8 = .G) → (¬ (Compatible (w 2) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h108 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (w 8 = .C) → (¬ (Compatible (w 2) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h109 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (w 9 = .U) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h110 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (w 9 = .A) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h111 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (w 9 = .G) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h112 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (w 9 = .C) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h113 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (w 10 = .U) → (¬ (Compatible (w 2) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h114 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (w 10 = .A) → (¬ (Compatible (w 2) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h115 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (w 10 = .G) → (¬ (Compatible (w 2) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h116 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (w 10 = .C) → (¬ (Compatible (w 2) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h117 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (w 17 = .U) → (¬ (Compatible (w 2) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h118 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (w 17 = .A) → (¬ (Compatible (w 2) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h119 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (w 17 = .G) → (¬ (Compatible (w 2) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h120 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (w 17 = .C) → (¬ (Compatible (w 2) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h121 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (w 19 = .U) → (¬ (Compatible (w 2) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h122 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (w 19 = .A) → (¬ (Compatible (w 2) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h123 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (w 19 = .G) → (¬ (Compatible (w 2) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h124 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (w 19 = .C) → (¬ (Compatible (w 2) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h125 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (w 20 = .U) → (¬ (Compatible (w 2) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h126 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (w 20 = .A) → (¬ (Compatible (w 2) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h127 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (w 20 = .G) → (¬ (Compatible (w 2) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h128 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (w 20 = .C) → (¬ (Compatible (w 2) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h129 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (w 22 = .U) → (¬ (Compatible (w 2) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h130 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (w 22 = .A) → (¬ (Compatible (w 2) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h131 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (w 22 = .G) → (¬ (Compatible (w 2) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h132 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (w 22 = .C) → (¬ (Compatible (w 2) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h133 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .A) → (w 4 = .U) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h134 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (w 4 = .A) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h135 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (w 4 = .G) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h136 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .G) → (w 4 = .C) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h137 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .A) → (w 5 = .U) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h138 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (w 5 = .A) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h139 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (w 5 = .G) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h140 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .G) → (w 5 = .C) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h141 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .A) → (w 7 = .U) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h142 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (w 7 = .A) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h143 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (w 7 = .G) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h144 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .G) → (w 7 = .C) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h145 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .A) → (w 8 = .U) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h146 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (w 8 = .A) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h147 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (w 8 = .G) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h148 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .G) → (w 8 = .C) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h149 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .A) → (w 9 = .U) → (¬ (Compatible (w 3) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h150 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (w 9 = .A) → (¬ (Compatible (w 3) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h151 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (w 9 = .G) → (¬ (Compatible (w 3) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h152 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .G) → (w 9 = .C) → (¬ (Compatible (w 3) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h153 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .A) → (w 16 = .U) → (¬ (Compatible (w 3) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h154 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (w 16 = .A) → (¬ (Compatible (w 3) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h155 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (w 16 = .G) → (¬ (Compatible (w 3) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h156 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .G) → (w 16 = .C) → (¬ (Compatible (w 3) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h157 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .A) → (w 19 = .U) → (¬ (Compatible (w 3) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h158 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (w 19 = .A) → (¬ (Compatible (w 3) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h159 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (w 19 = .G) → (¬ (Compatible (w 3) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h160 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .G) → (w 19 = .C) → (¬ (Compatible (w 3) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h161 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .A) → (w 20 = .U) → (¬ (Compatible (w 3) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h162 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (w 20 = .A) → (¬ (Compatible (w 3) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h163 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (w 20 = .G) → (¬ (Compatible (w 3) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h164 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .G) → (w 20 = .C) → (¬ (Compatible (w 3) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h165 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .A) → (w 21 = .U) → (¬ (Compatible (w 3) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h166 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (w 21 = .A) → (¬ (Compatible (w 3) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h167 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (w 21 = .G) → (¬ (Compatible (w 3) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h168 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .G) → (w 21 = .C) → (¬ (Compatible (w 3) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h170 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (w 22 = .A) → (¬ (Compatible (w 3) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h173 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .A) → (w 5 = .U) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h174 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .U) → (w 5 = .A) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h175 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .C) → (w 5 = .G) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h176 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .G) → (w 5 = .C) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h177 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .A) → (w 7 = .U) → (¬ (Compatible (w 4) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h178 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .U) → (w 7 = .A) → (¬ (Compatible (w 4) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h179 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .C) → (w 7 = .G) → (¬ (Compatible (w 4) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h180 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .G) → (w 7 = .C) → (¬ (Compatible (w 4) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h181 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .A) → (w 8 = .U) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h182 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .U) → (w 8 = .A) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h183 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .C) → (w 8 = .G) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h184 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .G) → (w 8 = .C) → (¬ (Compatible (w 4) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h185 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .A) → (w 10 = .U) → (¬ (Compatible (w 4) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h186 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .U) → (w 10 = .A) → (¬ (Compatible (w 4) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h187 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .C) → (w 10 = .G) → (¬ (Compatible (w 4) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h188 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .G) → (w 10 = .C) → (¬ (Compatible (w 4) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h189 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .A) → (w 18 = .U) → (¬ (Compatible (w 4) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h190 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .U) → (w 18 = .A) → (¬ (Compatible (w 4) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h191 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .C) → (w 18 = .G) → (¬ (Compatible (w 4) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h192 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .G) → (w 18 = .C) → (¬ (Compatible (w 4) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h193 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .A) → (w 19 = .U) → (¬ (Compatible (w 4) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h194 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .U) → (w 19 = .A) → (¬ (Compatible (w 4) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h195 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .C) → (w 19 = .G) → (¬ (Compatible (w 4) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h196 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .G) → (w 19 = .C) → (¬ (Compatible (w 4) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h197 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .A) → (w 21 = .U) → (¬ (Compatible (w 4) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h198 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .U) → (w 21 = .A) → (¬ (Compatible (w 4) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h199 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .C) → (w 21 = .G) → (¬ (Compatible (w 4) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h200 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .G) → (w 21 = .C) → (¬ (Compatible (w 4) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h201 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .A) → (w 22 = .U) → (¬ (Compatible (w 4) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h202 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .U) → (w 22 = .A) → (¬ (Compatible (w 4) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h203 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .C) → (w 22 = .G) → (¬ (Compatible (w 4) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h204 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 4 = .G) → (w 22 = .C) → (¬ (Compatible (w 4) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h205 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .A) → (w 6 = .U) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h206 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .U) → (w 6 = .A) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h207 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .C) → (w 6 = .G) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h208 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .G) → (w 6 = .C) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h209 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .A) → (w 17 = .U) → (¬ (Compatible (w 5) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h210 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .U) → (w 17 = .A) → (¬ (Compatible (w 5) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h211 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .C) → (w 17 = .G) → (¬ (Compatible (w 5) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h212 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .G) → (w 17 = .C) → (¬ (Compatible (w 5) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h213 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .A) → (w 19 = .U) → (¬ (Compatible (w 5) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h214 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .U) → (w 19 = .A) → (¬ (Compatible (w 5) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h215 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .C) → (w 19 = .G) → (¬ (Compatible (w 5) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h216 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .G) → (w 19 = .C) → (¬ (Compatible (w 5) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h217 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .A) → (w 22 = .U) → (¬ (Compatible (w 5) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h218 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .U) → (w 22 = .A) → (¬ (Compatible (w 5) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h219 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .C) → (w 22 = .G) → (¬ (Compatible (w 5) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h220 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .G) → (w 22 = .C) → (¬ (Compatible (w 5) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h221 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .A) → (w 7 = .U) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h222 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .U) → (w 7 = .A) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h223 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .C) → (w 7 = .G) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h224 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .G) → (w 7 = .C) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h225 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .A) → (w 8 = .U) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h226 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .U) → (w 8 = .A) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h227 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .C) → (w 8 = .G) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h228 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .G) → (w 8 = .C) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h229 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .A) → (w 10 = .U) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h230 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .U) → (w 10 = .A) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h231 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .C) → (w 10 = .G) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h232 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .G) → (w 10 = .C) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h237 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .A) → (w 16 = .U) → (¬ (Compatible (w 6) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h238 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .U) → (w 16 = .A) → (¬ (Compatible (w 6) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h239 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .C) → (w 16 = .G) → (¬ (Compatible (w 6) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h240 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .G) → (w 16 = .C) → (¬ (Compatible (w 6) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h241 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .A) → (w 19 = .U) → (¬ (Compatible (w 6) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h242 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .U) → (w 19 = .A) → (¬ (Compatible (w 6) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h243 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .C) → (w 19 = .G) → (¬ (Compatible (w 6) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h244 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .G) → (w 19 = .C) → (¬ (Compatible (w 6) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h245 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .A) → (w 21 = .U) → (¬ (Compatible (w 6) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h246 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .U) → (w 21 = .A) → (¬ (Compatible (w 6) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h247 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .C) → (w 21 = .G) → (¬ (Compatible (w 6) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h248 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .G) → (w 21 = .C) → (¬ (Compatible (w 6) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h249 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .A) → (w 8 = .U) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h250 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .U) → (w 8 = .A) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h251 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (w 8 = .G) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h252 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (w 8 = .C) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h253 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .A) → (w 16 = .U) → (¬ (Compatible (w 7) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h254 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .U) → (w 16 = .A) → (¬ (Compatible (w 7) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h255 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (w 16 = .G) → (¬ (Compatible (w 7) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h256 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (w 16 = .C) → (¬ (Compatible (w 7) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h257 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .A) → (w 17 = .U) → (¬ (Compatible (w 7) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h258 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .U) → (w 17 = .A) → (¬ (Compatible (w 7) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h259 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (w 17 = .G) → (¬ (Compatible (w 7) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h260 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (w 17 = .C) → (¬ (Compatible (w 7) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h261 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .A) → (w 19 = .U) → (¬ (Compatible (w 7) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h262 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .U) → (w 19 = .A) → (¬ (Compatible (w 7) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h263 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (w 19 = .G) → (¬ (Compatible (w 7) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h264 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (w 19 = .C) → (¬ (Compatible (w 7) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h265 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .A) → (w 20 = .U) → (¬ (Compatible (w 7) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h266 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .U) → (w 20 = .A) → (¬ (Compatible (w 7) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h267 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (w 20 = .G) → (¬ (Compatible (w 7) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h268 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (w 20 = .C) → (¬ (Compatible (w 7) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h269 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .A) → (w 9 = .U) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h270 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .U) → (w 9 = .A) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h271 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .C) → (w 9 = .G) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h272 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .G) → (w 9 = .C) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h273 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .A) → (w 10 = .U) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h274 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .U) → (w 10 = .A) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h275 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .C) → (w 10 = .G) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h276 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .G) → (w 10 = .C) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h285 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .A) → (w 17 = .U) → (¬ (Compatible (w 8) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h286 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .U) → (w 17 = .A) → (¬ (Compatible (w 8) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h287 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .C) → (w 17 = .G) → (¬ (Compatible (w 8) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h288 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .G) → (w 17 = .C) → (¬ (Compatible (w 8) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h289 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .A) → (w 18 = .U) → (¬ (Compatible (w 8) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h290 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .U) → (w 18 = .A) → (¬ (Compatible (w 8) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h291 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .C) → (w 18 = .G) → (¬ (Compatible (w 8) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h292 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .G) → (w 18 = .C) → (¬ (Compatible (w 8) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h293 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .A) → (w 19 = .U) → (¬ (Compatible (w 8) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h294 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .U) → (w 19 = .A) → (¬ (Compatible (w 8) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h295 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .C) → (w 19 = .G) → (¬ (Compatible (w 8) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h296 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .G) → (w 19 = .C) → (¬ (Compatible (w 8) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h297 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .A) → (w 20 = .U) → (¬ (Compatible (w 8) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h298 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .U) → (w 20 = .A) → (¬ (Compatible (w 8) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h299 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .C) → (w 20 = .G) → (¬ (Compatible (w 8) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h300 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .G) → (w 20 = .C) → (¬ (Compatible (w 8) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h301 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .A) → (w 22 = .U) → (¬ (Compatible (w 8) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h302 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .U) → (w 22 = .A) → (¬ (Compatible (w 8) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h303 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .C) → (w 22 = .G) → (¬ (Compatible (w 8) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h304 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .G) → (w 22 = .C) → (¬ (Compatible (w 8) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h305 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .A) → (w 10 = .U) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h306 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .U) → (w 10 = .A) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h307 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .C) → (w 10 = .G) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h308 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .G) → (w 10 = .C) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h313 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .A) → (w 16 = .U) → (¬ (Compatible (w 9) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h314 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .U) → (w 16 = .A) → (¬ (Compatible (w 9) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h315 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .C) → (w 16 = .G) → (¬ (Compatible (w 9) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h316 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .G) → (w 16 = .C) → (¬ (Compatible (w 9) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h317 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .A) → (w 18 = .U) → (¬ (Compatible (w 9) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h318 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .U) → (w 18 = .A) → (¬ (Compatible (w 9) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h319 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .C) → (w 18 = .G) → (¬ (Compatible (w 9) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h320 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .G) → (w 18 = .C) → (¬ (Compatible (w 9) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h321 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .A) → (w 19 = .U) → (¬ (Compatible (w 9) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h322 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .U) → (w 19 = .A) → (¬ (Compatible (w 9) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h323 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .C) → (w 19 = .G) → (¬ (Compatible (w 9) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h324 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .G) → (w 19 = .C) → (¬ (Compatible (w 9) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h325 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .A) → (w 21 = .U) → (¬ (Compatible (w 9) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h326 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .U) → (w 21 = .A) → (¬ (Compatible (w 9) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h327 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .C) → (w 21 = .G) → (¬ (Compatible (w 9) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h328 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .G) → (w 21 = .C) → (¬ (Compatible (w 9) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h333 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .A) → (w 16 = .U) → (¬ (Compatible (w 10) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h334 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .U) → (w 16 = .A) → (¬ (Compatible (w 10) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h335 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .C) → (w 16 = .G) → (¬ (Compatible (w 10) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h336 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .G) → (w 16 = .C) → (¬ (Compatible (w 10) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h337 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .A) → (w 19 = .U) → (¬ (Compatible (w 10) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h338 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .U) → (w 19 = .A) → (¬ (Compatible (w 10) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h339 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .C) → (w 19 = .G) → (¬ (Compatible (w 10) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h340 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .G) → (w 19 = .C) → (¬ (Compatible (w 10) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h341 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .A) → (w 20 = .U) → (¬ (Compatible (w 10) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h342 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .U) → (w 20 = .A) → (¬ (Compatible (w 10) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h343 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .C) → (w 20 = .G) → (¬ (Compatible (w 10) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h344 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .G) → (w 20 = .C) → (¬ (Compatible (w 10) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h397 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .A) → (w 17 = .U) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h398 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .U) → (w 17 = .A) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h399 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .C) → (w 17 = .G) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h400 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .G) → (w 17 = .C) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h401 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .A) → (w 18 = .U) → (¬ (Compatible (w 16) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h402 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .U) → (w 18 = .A) → (¬ (Compatible (w 16) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h403 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .C) → (w 18 = .G) → (¬ (Compatible (w 16) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h404 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .G) → (w 18 = .C) → (¬ (Compatible (w 16) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h405 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .A) → (w 19 = .U) → (¬ (Compatible (w 16) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h406 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .U) → (w 19 = .A) → (¬ (Compatible (w 16) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h407 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .C) → (w 19 = .G) → (¬ (Compatible (w 16) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h408 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .G) → (w 19 = .C) → (¬ (Compatible (w 16) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h409 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .A) → (w 20 = .U) → (¬ (Compatible (w 16) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h410 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .U) → (w 20 = .A) → (¬ (Compatible (w 16) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h411 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .C) → (w 20 = .G) → (¬ (Compatible (w 16) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h412 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .G) → (w 20 = .C) → (¬ (Compatible (w 16) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h413 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 17 = .A) → (w 18 = .U) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h414 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 17 = .U) → (w 18 = .A) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h415 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 17 = .C) → (w 18 = .G) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h416 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 17 = .G) → (w 18 = .C) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h417 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 17 = .A) → (w 19 = .U) → (¬ (Compatible (w 17) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h418 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 17 = .U) → (w 19 = .A) → (¬ (Compatible (w 17) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h419 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 17 = .C) → (w 19 = .G) → (¬ (Compatible (w 17) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h420 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 17 = .G) → (w 19 = .C) → (¬ (Compatible (w 17) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h421 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 18 = .A) → (w 19 = .U) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h422 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 18 = .U) → (w 19 = .A) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h423 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 18 = .C) → (w 19 = .G) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h424 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 18 = .G) → (w 19 = .C) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h425 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 18 = .A) → (w 20 = .U) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h426 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 18 = .U) → (w 20 = .A) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h427 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 18 = .C) → (w 20 = .G) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h428 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 18 = .G) → (w 20 = .C) → (¬ (Compatible (w 18) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h429 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 18 = .A) → (w 22 = .U) → (¬ (Compatible (w 18) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h430 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 18 = .U) → (w 22 = .A) → (¬ (Compatible (w 18) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h431 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 18 = .C) → (w 22 = .G) → (¬ (Compatible (w 18) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h432 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 18 = .G) → (w 22 = .C) → (¬ (Compatible (w 18) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h433 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .A) → (w 20 = .U) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h434 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .U) → (w 20 = .A) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h435 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .C) → (w 20 = .G) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h436 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .G) → (w 20 = .C) → (¬ (Compatible (w 19) (w 20))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h437 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .A) → (w 21 = .U) → (¬ (Compatible (w 19) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h438 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .U) → (w 21 = .A) → (¬ (Compatible (w 19) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h439 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .C) → (w 21 = .G) → (¬ (Compatible (w 19) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h440 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .G) → (w 21 = .C) → (¬ (Compatible (w 19) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h441 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .A) → (w 22 = .U) → (¬ (Compatible (w 19) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h442 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .U) → (w 22 = .A) → (¬ (Compatible (w 19) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h443 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .C) → (w 22 = .G) → (¬ (Compatible (w 19) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h444 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .G) → (w 22 = .C) → (¬ (Compatible (w 19) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h445 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 20 = .A) → (w 21 = .U) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h446 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 20 = .U) → (w 21 = .A) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h447 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 20 = .C) → (w 21 = .G) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h448 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 20 = .G) → (w 21 = .C) → (¬ (Compatible (w 20) (w 21))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h449 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 20 = .A) → (w 22 = .U) → (¬ (Compatible (w 20) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h450 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 20 = .U) → (w 22 = .A) → (¬ (Compatible (w 20) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h451 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 20 = .C) → (w 22 = .G) → (¬ (Compatible (w 20) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h452 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 20 = .G) → (w 22 = .C) → (¬ (Compatible (w 20) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h453 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 21 = .A) → (w 22 = .U) → (¬ (Compatible (w 21) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h454 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 21 = .U) → (w 22 = .A) → (¬ (Compatible (w 21) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h455 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 21 = .C) → (w 22 = .G) → (¬ (Compatible (w 21) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h456 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 21 = .G) → (w 22 = .C) → (¬ (Compatible (w 21) (w 22))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h459 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 21 = .C) → (w 23 = .G) → (¬ (Compatible (w 21) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h461 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .A) → (w 23 = .U) → (¬ (Compatible (w 22) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h462 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .U) → (w 23 = .A) → (¬ (Compatible (w 22) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h463 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .C) → (w 23 = .G) → (¬ (Compatible (w 22) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h464 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .G) → (w 23 = .C) → (¬ (Compatible (w 22) (w 23))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h465 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .A) → (w 10 = .A) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h466 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .A) → (w 10 = .U) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h467 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .U) → (w 10 = .A) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h468 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .U) → (w 10 = .U) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h469 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .C) → (w 10 = .C) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h470 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .C) → (w 10 = .G) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h471 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .G) → (w 10 = .C) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h472 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .G) → (w 10 = .G) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h473 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 0) (w 1)) → (Compatible (w 21) (w 23)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 1, edge! 21 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h474 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 0) (w 22)) → False := by
  intro z0
  apply RivalList.ban d [edge! 0 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h476 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 1) (w 2)) → (Compatible (w 3) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 2, edge! 3 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h477 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 1) (w 2)) → (Compatible (w 4) (w 21)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 2, edge! 4 21] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h480 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 1) (w 3)) → (Compatible (w 4) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 3, edge! 4 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h482 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 1) (w 5)) → (Compatible (w 19) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 5, edge! 19 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h483 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 1) (w 5)) → (Compatible (w 20) (w 21)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 5, edge! 20 21] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h484 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 1) (w 5)) → (Compatible (w 20) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 5, edge! 20 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h485 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 1) (w 7)) → (Compatible (w 8) (w 22)) → (Compatible (w 9) (w 21)) → (Compatible (w 10) (w 20)) → (Compatible (w 16) (w 19)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 1 7, edge! 8 22, edge! 9 21, edge! 10 20, edge! 16 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h486 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 1) (w 9)) → (Compatible (w 2) (w 8)) → (Compatible (w 3) (w 7)) → (Compatible (w 18) (w 22)) → (Compatible (w 19) (w 21)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 1 9, edge! 2 8, edge! 3 7, edge! 18 22, edge! 19 21] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h487 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 1) (w 18)) → (Compatible (w 2) (w 17)) → (Compatible (w 3) (w 16)) → (Compatible (w 4) (w 10)) → (Compatible (w 19) (w 22)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 1 18, edge! 2 17, edge! 3 16, edge! 4 10, edge! 19 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h488 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 1) (w 19)) → (Compatible (w 20) (w 21)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 19, edge! 20 21] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h489 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 1) (w 19)) → (Compatible (w 20) (w 22)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 19, edge! 20 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h490 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 1) (w 22)) → False := by
  intro z0
  apply RivalList.ban d [edge! 1 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h491 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 2) (w 3)) → False := by
  intro z0
  apply RivalList.ban d [edge! 2 3] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h492 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 2) (w 9)) → (Compatible (w 3) (w 8)) → (Compatible (w 4) (w 7)) → (Compatible (w 10) (w 20)) → (Compatible (w 16) (w 19)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 2 9, edge! 3 8, edge! 4 7, edge! 10 20, edge! 16 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h493 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 2) (w 9)) → (Compatible (w 3) (w 8)) → (Compatible (w 4) (w 7)) → (Compatible (w 16) (w 20)) → (Compatible (w 17) (w 19)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 2 9, edge! 3 8, edge! 4 7, edge! 16 20, edge! 17 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h494 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 2) (w 10)) → (Compatible (w 3) (w 9)) → (Compatible (w 4) (w 8)) → (Compatible (w 16) (w 20)) → (Compatible (w 17) (w 19)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 2 10, edge! 3 9, edge! 4 8, edge! 16 20, edge! 17 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h495 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 2) (w 19)) → (Compatible (w 3) (w 5)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 19, edge! 3 5] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h498 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 2) (w 20)) → (Compatible (w 3) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 20, edge! 3 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h499 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 2) (w 20)) → (Compatible (w 4) (w 5)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 20, edge! 4 5] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h501 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 2) (w 22)) → (Compatible (w 3) (w 5)) → (Compatible (w 6) (w 21)) → (Compatible (w 7) (w 20)) → (Compatible (w 8) (w 19)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 2 22, edge! 3 5, edge! 6 21, edge! 7 20, edge! 8 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h502 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 2) (w 22)) → (Compatible (w 3) (w 5)) → (Compatible (w 6) (w 21)) → (Compatible (w 8) (w 20)) → (Compatible (w 9) (w 19)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 2 22, edge! 3 5, edge! 6 21, edge! 8 20, edge! 9 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h503 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 2) (w 22)) → (Compatible (w 3) (w 5)) → (Compatible (w 6) (w 21)) → (Compatible (w 16) (w 20)) → (Compatible (w 17) (w 19)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 2 22, edge! 3 5, edge! 6 21, edge! 16 20, edge! 17 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h504 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 2) (w 22)) → (Compatible (w 3) (w 21)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 22, edge! 3 21] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h505 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 2) (w 22)) → (Compatible (w 4) (w 21)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 22, edge! 4 21] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h506 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 3) (w 4)) → False := by
  intro z0
  apply RivalList.ban d [edge! 3 4] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h508 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 3) (w 19)) → (Compatible (w 4) (w 18)) → (Compatible (w 5) (w 17)) → (Compatible (w 6) (w 8)) → (Compatible (w 9) (w 16)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 3 19, edge! 4 18, edge! 5 17, edge! 6 8, edge! 9 16] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h510 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 3) (w 20)) → (Compatible (w 4) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 20, edge! 4 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h512 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 5) (w 6)) → (Compatible (w 18) (w 20)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 5 6, edge! 18 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h513 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 5) (w 19)) → False := by
  intro z0
  apply RivalList.ban d [edge! 5 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h514 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 5) (w 22)) → (Compatible (w 19) (w 21)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 5 22, edge! 19 21] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h515 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 5) (w 22)) → (Compatible (w 20) (w 21)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 5 22, edge! 20 21] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h518 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 6) (w 7)) → (Compatible (w 9) (w 18)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 7, edge! 9 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h519 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 6) (w 7)) → (Compatible (w 9) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 7, edge! 9 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h521 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 6) (w 8)) → (Compatible (w 9) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 8, edge! 9 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h523 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 6) (w 10)) → (Compatible (w 16) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 10, edge! 16 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h524 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 6) (w 10)) → (Compatible (w 17) (w 18)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 10, edge! 17 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h528 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 6) (w 16)) → (Compatible (w 17) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 16, edge! 17 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h529 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 6) (w 19)) → False := by
  intro z0
  apply RivalList.ban d [edge! 6 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h530 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 7) (w 8)) → False := by
  intro z0
  apply RivalList.ban d [edge! 7 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h531 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 7) (w 16)) → (Compatible (w 8) (w 10)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 7 16, edge! 8 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h535 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 7) (w 17)) → (Compatible (w 9) (w 10)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 7 17, edge! 9 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h536 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 7) (w 17)) → (Compatible (w 9) (w 16)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 7 17, edge! 9 16] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h537 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 7) (w 19)) → (Compatible (w 8) (w 18)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 7 19, edge! 8 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h539 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 8) (w 9)) → False := by
  intro z0
  apply RivalList.ban d [edge! 8 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h541 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 8) (w 17)) → (Compatible (w 9) (w 10)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 8 17, edge! 9 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h542 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 8) (w 17)) → (Compatible (w 9) (w 16)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 8 17, edge! 9 16] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h543 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 8) (w 19)) → (Compatible (w 9) (w 18)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 8 19, edge! 9 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h545 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 10) (w 16)) → False := by
  intro z0
  apply RivalList.ban d [edge! 10 16] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h546 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 10) (w 19)) → (Compatible (w 16) (w 18)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 10 19, edge! 16 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h561 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 16) (w 17)) → False := by
  intro z0
  apply RivalList.ban d [edge! 16 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h563 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 18) (w 19)) → False := by
  intro z0
  apply RivalList.ban d [edge! 18 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h564 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 19) (w 20)) → False := by
  intro z0
  apply RivalList.ban d [edge! 19 20] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h565 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 19) (w 22)) → (Compatible (w 20) (w 21)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 19 22, edge! 20 21] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h566 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 21) (w 22)) → False := by
  intro z0
  apply RivalList.ban d [edge! 21 22] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h567 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 22) (w 23)) → False := by
  intro z0
  apply RivalList.ban d [edge! 22 23] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h571 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (¬ (w 2 = .U)) → (¬ (w 2 = .A)) → False := by
  intro x0 x1 x2
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h104 d bad z x0 u107
  have u20 : (¬ (w 4 = .G)) := fun z => h135 d bad x0 z u115
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad x2 x1 z u12)
  exact h35 d bad u11 u20

private theorem h574 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (¬ (w 5 = .A)) → (¬ (w 1 = .A)) → (¬ (w 5 = .U)) → (¬ (w 1 = .U)) → (¬ (Compatible (w 2) (w 20))) → (¬ (Compatible (w 1) (w 2))) → (¬ (Compatible (w 1) (w 5))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u7 : (¬ (w 1 = .C)) := fun z => h71 d bad z x0 x6
  have u83 : (¬ (w 20 = .C)) := fun z => h128 d bad x0 z x5
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad x2 x4 u7 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h40 d bad z u83
  have u23 : (¬ (w 5 = .C)) := fun z => h80 d bad u8 z x7
  exact h6 d bad x1 x3 u23 u24

private theorem h586 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .C) → (¬ (Compatible (w 2) (w 20))) → (¬ (w 5 = .U)) → (¬ (w 2 = .U)) → (¬ (w 5 = .A)) → (¬ (w 2 = .A)) → (¬ (Compatible (w 2) (w 22))) → (¬ (Compatible (w 5) (w 22))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u12 : (¬ (w 2 = .G)) := fun z => h132 d bad z x0 x6
  have u24 : (¬ (w 5 = .G)) := fun z => h220 d bad z x0 x7
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad x5 x3 z u12)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad x4 x2 z u24)
  have u84 : (¬ (w 20 = .G)) := fun z => h127 d bad u11 z x1
  exact h39 d bad u23 u84

private theorem h587 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (Compatible (w 2) (w 20))) → (¬ (w 5 = .U)) → (¬ (w 2 = .U)) → (¬ (w 22 = .U)) → (¬ (w 22 = .A)) → (¬ (w 5 = .A)) → (¬ (w 2 = .A)) → (¬ (Compatible (w 2) (w 22))) → (¬ (Compatible (w 5) (w 22))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u91 : (¬ (w 22 = .C)) := fun z => h586 d bad z x0 x1 x2 x5 x6 x7 x8
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d bad x4 x3 u91 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h131 d bad z u92 x7
  have u23 : (¬ (w 5 = .C)) := fun z => h219 d bad z u92 x8
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x6 x2 u11 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x5 x1 u23 z)
  have u83 : (¬ (w 20 = .C)) := fun z => h128 d bad u12 z x0
  exact h40 d bad u24 u83

private theorem h588 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .G) → (¬ (Compatible (w 4) (w 5))) → (¬ (w 5 = .U)) → (¬ (w 2 = .U)) → (¬ (w 5 = .A)) → (¬ (w 2 = .A)) → (¬ (Compatible (w 2) (w 22))) → (¬ (Compatible (w 5) (w 22))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u11 : (¬ (w 2 = .C)) := fun z => h131 d bad z x0 x6
  have u23 : (¬ (w 5 = .C)) := fun z => h219 d bad z x0 x7
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x5 x3 u11 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x4 x2 u23 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad u12 z)
  exact h175 d bad u19 u24 x1

private theorem h589 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 5 = .U)) → (¬ (w 2 = .U)) → (¬ (Compatible (w 5) (w 22))) → (¬ (w 22 = .U)) → (¬ (w 22 = .A)) → (¬ (w 5 = .A)) → (¬ (w 2 = .A)) → (¬ (Compatible (w 2) (w 22))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u113 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h587 d bad z x0 x1 x3 x4 x5 x6 x7 x2)
  have u125 : (¬ (Compatible (w 4) (w 5))) := fun z => h499 d bad u113 z
  have u92 : (¬ (w 22 = .G)) := fun z => h588 d bad z u125 x0 x1 x5 x6 x7 x2
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h23 d bad x4 x3 z u92)
  have u12 : (¬ (w 2 = .G)) := fun z => h132 d bad z u91 x7
  have u24 : (¬ (w 5 = .G)) := fun z => h220 d bad z u91 x2
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad x6 x1 z u12)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad x5 x0 z u24)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad u11 z)
  exact h176 d bad u20 u23 u125

private theorem h590 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .C) → (¬ (w 19 = .U)) → (¬ (w 2 = .U)) → (¬ (w 19 = .A)) → (¬ (w 2 = .A)) → (¬ (Compatible (w 4) (w 19))) → (¬ (Compatible (w 2) (w 22))) → (¬ (Compatible (w 19) (w 22))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u12 : (¬ (w 2 = .G)) := fun z => h132 d bad z x0 x6
  have u80 : (¬ (w 19 = .G)) := fun z => h444 d bad z x0 x7
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad x4 x2 z u12)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h20 d bad x3 x1 z u80)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad u11 z)
  exact h196 d bad u20 u79 x5

private theorem h591 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 2 = .U)) → (¬ (w 22 = .U)) → (¬ (w 22 = .A)) → (¬ (w 19 = .A)) → (¬ (w 5 = .A)) → (¬ (w 2 = .A)) → (¬ (Compatible (w 4) (w 19))) → (¬ (Compatible (w 2) (w 22))) → (Compatible (w 20) (w 21)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u190 : (¬ (Compatible (w 19) (w 20))) := fun z => h564 d bad z
  have u192 : (¬ (Compatible (w 19) (w 22))) := fun z => h565 d bad z x8
  have u136 : (¬ (Compatible (w 5) (w 22))) := fun z => h515 d bad z x8
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h589 d bad z x0 u136 x1 x2 x4 x5 x7)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad u22 z)
  have u78 : (¬ (w 19 = .U)) := fun z => h434 d bad z u81 u190
  have u91 : (¬ (w 22 = .C)) := fun z => h590 d bad z u78 x0 x3 x5 x6 x7 u192
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d bad x2 x1 u91 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h131 d bad z u92 x7
  have u79 : (¬ (w 19 = .C)) := fun z => h443 d bad z u92 u192
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x5 x0 u11 z)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h20 d bad x3 u78 u79 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad u12 z)
  exact h195 d bad u19 u80 x6

private theorem h592 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .U) → (w 2 = .U) → False := by
  intro x0 x1
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad x1 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u125 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h173 d bad u17 x0 z)
  have u113 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h126 d bad x1 u81 z)
  exact h499 d bad u113 u125

private theorem h593 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .C) → (¬ (w 19 = .U)) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2
  have u135 : (¬ (Compatible (w 5) (w 19))) := fun z => h513 d bad z
  have u190 : (¬ (Compatible (w 19) (w 20))) := fun z => h564 d bad z
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h39 d bad x0 z)
  have u80 : (¬ (w 19 = .G)) := fun z => h215 d bad x0 z u135
  have u79 : (¬ (w 19 = .C)) := fun z => h435 d bad z u84 u190
  exact h20 d bad x2 x1 u79 u80

private theorem h594 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 22 = .U)) → (¬ (w 22 = .A)) → (Compatible (w 20) (w 21)) → (¬ (w 19 = .A)) → (¬ (w 5 = .A)) → (¬ (w 2 = .A)) → (¬ (Compatible (w 4) (w 19))) → (¬ (Compatible (w 2) (w 22))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u190 : (¬ (Compatible (w 19) (w 20))) := fun z => h564 d bad z
  have u135 : (¬ (Compatible (w 5) (w 19))) := fun z => h513 d bad z
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h591 d bad z x0 x1 x3 x4 x5 x6 x7 x2)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u78 : (¬ (w 19 = .U)) := fun z => h193 d bad u17 z x6
  have u22 : (¬ (w 5 = .U)) := fun z => h592 d bad z u10
  have u23 : (¬ (w 5 = .C)) := fun z => h593 d bad z u78 x3
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x4 u22 u23 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad u24 z)
  have u79 : (¬ (w 19 = .C)) := fun z => h216 d bad u24 z u135
  have u80 : (¬ (w 19 = .G)) := fun z => h436 d bad z u83 u190
  exact h20 d bad x3 u78 u79 u80

private theorem h596 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .G) → (¬ (w 19 = .U)) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2
  have u135 : (¬ (Compatible (w 5) (w 19))) := fun z => h513 d bad z
  have u190 : (¬ (Compatible (w 19) (w 20))) := fun z => h564 d bad z
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x0 z)
  have u79 : (¬ (w 19 = .C)) := fun z => h216 d bad x0 z u135
  have u80 : (¬ (w 19 = .G)) := fun z => h436 d bad z u83 u190
  exact h20 d bad x2 x1 u79 u80

private theorem h601 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (¬ (w 5 = .U)) → (¬ (w 1 = .A)) → (¬ (w 5 = .A)) → (¬ (w 1 = .U)) → (¬ (Compatible (w 1) (w 2))) → (¬ (Compatible (w 1) (w 5))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h72 d bad z x0 x5
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad x2 x4 z u8)
  have u24 : (¬ (w 5 = .G)) := fun z => h79 d bad u7 z x6
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad x3 x1 z u24)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h39 d bad u23 z)
  have u125 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h176 d bad u20 u23 z)
  have u113 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h127 d bad x0 u84 z)
  exact h499 d bad u113 u125

private theorem h604 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (¬ (w 5 = .A)) → (¬ (w 19 = .A)) → (Compatible (w 20) (w 22)) → False := by
  intro x0 x1 x2 x3
  have u105 : (¬ (Compatible (w 1) (w 19))) := fun z => h489 d bad z x3
  have u101 : (¬ (Compatible (w 1) (w 5))) := fun z => h484 d bad z x3
  have u22 : (¬ (w 5 = .U)) := fun z => h77 d bad x0 z u101
  have u78 : (¬ (w 19 = .U)) := fun z => h93 d bad x0 z u105
  have u23 : (¬ (w 5 = .C)) := fun z => h593 d bad z u78 x2
  have u24 : (¬ (w 5 = .G)) := fun z => h596 d bad z u78 x2
  exact h6 d bad x1 u22 u23 u24

private theorem h605 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .G) → (¬ (w 22 = .A)) → (¬ (w 22 = .U)) → False := by
  intro x0 x1 x2
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u91 : (¬ (w 22 = .C)) := fun z => h100 d bad x0 z u106
  have u92 : (¬ (w 22 = .G)) := fun z => h455 d bad u87 z u195
  exact h23 d bad x1 x2 u91 u92

private theorem h606 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 22 = .A)) → (¬ (w 1 = .A)) → (¬ (w 22 = .U)) → (¬ (w 1 = .U)) → False := by
  intro x0 x1 x2 x3
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h605 d bad z x0 x2
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad x1 x3 z u8)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad u7 z)
  have u92 : (¬ (w 22 = .G)) := fun z => h99 d bad u7 z u106
  have u91 : (¬ (w 22 = .C)) := fun z => h456 d bad u88 z u195
  exact h23 d bad x0 x2 u91 u92

private theorem h608 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (w 5 = .A) → False := by
  intro x0 x1
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x1 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u113 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h125 d bad x0 u82 z)
  have u125 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h174 d bad u18 x1 z)
  exact h499 d bad u113 u125

private theorem h614 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (¬ (w 1 = .A)) → (¬ (w 5 = .U)) → (¬ (w 1 = .U)) → (¬ (w 5 = .A)) → (¬ (Compatible (w 1) (w 2))) → (¬ (Compatible (w 1) (w 5))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h71 d bad z x0 x5
  have u113 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h574 d bad x0 x4 x1 x2 x3 z x5 x6)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad x1 x3 u7 z)
  have u125 : (¬ (Compatible (w 4) (w 5))) := fun z => h499 d bad u113 z
  have u23 : (¬ (w 5 = .C)) := fun z => h80 d bad u8 z x6
  have u24 : (¬ (w 5 = .G)) := fun z => h175 d bad u19 z u125
  exact h6 d bad x4 x2 u23 u24

private theorem h619 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .G) → (¬ (w 2 = .U)) → (¬ (w 2 = .A)) → False := by
  intro x0 x1 x2
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h103 d bad z x0 u107
  have u19 : (¬ (w 4 = .C)) := fun z => h136 d bad x0 z u115
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x2 x1 u11 z)
  exact h36 d bad u12 u19

private theorem h621 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 5 = .U)) → (¬ (w 2 = .U)) → (¬ (w 1 = .U)) → (¬ (w 1 = .A)) → (¬ (w 5 = .A)) → (¬ (w 2 = .A)) → (¬ (Compatible (w 1) (w 2))) → (¬ (Compatible (w 1) (w 5))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u11 : (¬ (w 2 = .C)) := fun z => h601 d bad z x0 x3 x4 x2 x6 x7
  have u12 : (¬ (w 2 = .G)) := fun z => h614 d bad z x3 x0 x2 x4 x6 x7
  exact h3 d bad x5 x1 u11 u12

private theorem h633 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .C) → (w 6 = .G) → False := by
  intro x0 x1
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x1 z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h39 d bad x0 z)
  have u133 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h207 d bad x0 x1 z)
  have u188 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h427 d bad u75 u84 z)
  exact h512 d bad u133 u188

private theorem h635 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .A) → (¬ (w 8 = .G)) → (¬ (w 8 = .C)) → False := by
  intro x0 x1 x2
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h249 d bad x0 z u144
  have u33 : (¬ (w 8 = .A)) := fun z => h269 d bad z u38 u149
  exact h9 d bad u33 u34 x2 x1

private theorem h636 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (w 10 = .G) → False := by
  intro x0 x1
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad x1 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u146 : (Compatible (w 7) (w 17)) := Classical.byContradiction (fun z => h260 d bad x0 u71 z)
  have u158 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h307 d bad u39 x1 z)
  exact h535 d bad u146 u158

private theorem h637 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .A) → (¬ (w 8 = .C)) → (w 19 = .U) → (w 18 = .C) → False := by
  intro x0 x1 x2 x3
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h261 d bad x0 x2 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h635 d bad x0 z x1)
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  exact h292 d bad u36 x3 u154

private theorem h638 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (Compatible (w 16) (w 19)) → (Compatible (w 10) (w 20)) → (w 8 = .G) → (w 7 = .U) → (w 19 = .U) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad x4 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h102 d bad x0 z u107
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h110 d bad x0 u37 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h134 d bad z u17 u115
  have u130 : (Compatible (w 4) (w 19)) := Classical.byContradiction (fun z => h193 d bad u17 x5 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h177 d bad u17 x4 z)
  have u118 : (¬ (Compatible (w 3) (w 8))) := fun z => h492 d bad u109 z u126 x2 x1
  have u122 : (¬ (Compatible (w 3) (w 20))) := fun z => h510 d bad z u130
  have u15 : (¬ (w 3 = .C)) := fun z => h147 d bad z x3 u118
  have u16 : (¬ (w 3 = .G)) := fun z => h164 d bad z x6 u122
  exact h4 d bad u13 u14 u15 u16

private theorem h639 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (¬ (Compatible (w 5) (w 22))) → (¬ (w 22 = .A)) → (w 21 = .A) → (¬ (w 2 = .U)) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u90 : (¬ (w 22 = .U)) := fun z => h453 d bad x3 z u195
  have u9 : (¬ (w 2 = .A)) := fun z => h101 d bad z x0 u107
  have u123 : (Compatible (w 3) (w 21)) := Classical.byContradiction (fun z => h166 d bad x0 x3 z)
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h589 d bad x5 x4 x1 u90 x2 x6 u9 z)
  exact h504 d bad u114 u123

private theorem h640 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (¬ (w 2 = .U)) → (w 19 = .U) → (w 5 = .G) → False := by
  intro x0 x1 x2 x3
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h571 d bad x0 x1 z)
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h139 d bad x0 x3 z)
  have u112 : (Compatible (w 2) (w 19)) := Classical.byContradiction (fun z => h121 d bad u9 x2 z)
  exact h495 d bad u112 u116

private theorem h642 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (w 1 = .U) → False := by
  intro x0 x1
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h30 d bad x1 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u99 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h70 d bad x1 x0 z)
  have u131 : (Compatible (w 4) (w 21)) := Classical.byContradiction (fun z => h198 d bad u18 u85 z)
  exact h477 d bad u99 u131

private theorem h643 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → (¬ (w 2 = .U)) → (w 8 = .G) → (w 7 = .U) → (w 19 = .U) → (w 5 = .G) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 18 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h640 d bad z x1 x4 x5
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad x3 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x5 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h98 d bad x0 z u106
  have u103 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h86 d bad x0 u37 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h453 d bad u85 z u195
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h438 d bad x4 u85 z)
  have u136 : (¬ (Compatible (w 5) (w 22))) := fun z => h514 d bad z u191
  have u91 : (¬ (w 22 = .C)) := fun z => h220 d bad x5 z u136
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d bad u89 u90 u91 z)
  have u189 : (Compatible (w 18) (w 22)) := Classical.byContradiction (fun z => h431 d bad x8 u92 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h639 d bad z u136 u89 u85 x1 x6 x7
  have u9 : (¬ (w 2 = .A)) := fun z => h642 d bad z x0
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z x1 u9
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u121 : (Compatible (w 3) (w 19)) := Classical.byContradiction (fun z => h157 d bad u13 x4 z)
  have u117 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h141 d bad u13 x3 z)
  have u113 : (¬ (Compatible (w 2) (w 20))) := fun z => h498 d bad z u121
  have u108 : (¬ (Compatible (w 2) (w 8))) := fun z => h486 d bad u103 z u117 u189 u191
  have u12 : (¬ (w 2 = .G)) := fun z => h128 d bad z u83 u113
  have u11 : (¬ (w 2 = .C)) := fun z => h107 d bad z x2 u108
  exact h3 d bad u9 x1 u11 u12

private theorem h644 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 22 = .A)) → (¬ (w 22 = .C)) → (¬ (w 22 = .U)) → (¬ (w 1 = .U)) → (¬ (w 19 = .A)) → (w 20 = .C) → (¬ (w 5 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h606 d bad x0 z x2 x3)
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d bad x0 x2 x1 z)
  have u194 : (¬ (Compatible (w 20) (w 22))) := fun z => h604 d bad u5 x6 x4 z
  exact h451 d bad x5 u92 u194

private theorem h645 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .A) → (w 10 = .G) → False := by
  intro x0 x1
  have u98 : (¬ (Compatible (w 0) (w 22))) := fun z => h474 d bad z
  have u197 : (¬ (Compatible (w 22) (w 23))) := fun z => h567 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h472 d bad z x1
  have u3 : (¬ (w 0 = .C)) := fun z => h470 d bad z x1
  have u2 : (¬ (w 0 = .U)) := fun z => h66 d bad z x0 u98
  have u94 : (¬ (w 23 = .U)) := fun z => h461 d bad x0 z u197
  have u1 : (w 0 = .A) := Classical.byContradiction (fun z => h1 d bad z u2 u3 u4)
  exact h25 d bad u1 u94

private theorem h646 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 22 = .U)) → (¬ (w 22 = .A)) → (¬ (w 1 = .U)) → (Compatible (w 16) (w 19)) → (Compatible (w 10) (w 20)) → (¬ (w 19 = .A)) → (w 8 = .G) → (w 7 = .U) → (w 20 = .C) → (¬ (w 5 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad x7 z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h606 d bad x1 z x0 x2)
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h644 d bad x1 z x0 x2 x5 x8 x9)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h29 d bad u5 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h81 d bad u5 x7 z)
  have u157 : (Compatible (w 8) (w 22)) := Classical.byContradiction (fun z => h304 d bad x6 u91 z)
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h325 d bad u37 u86 z)
  exact h485 d bad u102 u157 u163 x4 x3

private theorem h648 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .G) → (w 22 = .U) → False := by
  intro x0 x1
  have u98 : (¬ (Compatible (w 0) (w 22))) := fun z => h474 d bad z
  have u197 : (¬ (Compatible (w 22) (w 23))) := fun z => h567 d bad z
  have u93 : (¬ (w 23 = .A)) := fun z => h462 d bad x1 z u197
  have u2 : (¬ (w 0 = .U)) := fun z => h26 d bad z u93
  have u1 : (¬ (w 0 = .A)) := fun z => h65 d bad z x1 u98
  have u3 : (¬ (w 0 = .C)) := fun z => h470 d bad z x0
  have u4 : (¬ (w 0 = .G)) := fun z => h472 d bad z x0
  exact h1 d bad u1 u2 u3 u4

private theorem h649 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .C) → (w 6 = .G) → False := by
  intro x0 x1
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x1 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u139 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h232 d bad x1 x0 z)
  have u185 : (Compatible (w 17) (w 18)) := Classical.byContradiction (fun z => h416 d bad u72 u75 z)
  exact h524 d bad u139 u185

private theorem h650 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 17 = .C) → (w 8 = .G) → (¬ (w 16 = .U)) → (w 7 = .U) → (¬ (w 10 = .A)) → (w 19 = .U) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x8 z)
  have u154 : (Compatible (w 8) (w 18)) := Classical.byContradiction (fun z => h292 d bad x1 u75 z)
  have u147 : (¬ (Compatible (w 7) (w 19))) := fun z => h537 d bad z u154
  have u77 : (¬ (w 19 = .A)) := fun z => h262 d bad x3 z u147
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad x3 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h633 d bad z x8
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x7 x6 u23 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad u24 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h649 d bad z x8
  have u68 : (¬ (w 16 = .G)) := fun z => h400 d bad z x0 u181
  have u153 : (Compatible (w 8) (w 17)) := Classical.byContradiction (fun z => h288 d bad x1 x0 z)
  have u158 : (¬ (Compatible (w 9) (w 10))) := fun z => h541 d bad u153 z
  have u42 : (¬ (w 10 = .U)) := fun z => h305 d bad u37 z u158
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad x4 u42 u43 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h336 d bad u44 z u165
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h344 d bad u44 u83 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h645 d bad z u44
  have u90 : (¬ (w 22 = .U)) := fun z => h648 d bad u44 z
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z x2 u67 u68)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h405 d bad u65 x5 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h638 d bad z u183 u167 x1 x3 x5 u83
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h646 d bad u90 u89 z u183 u167 u77 x1 x3 u83 x7)
  exact h643 d bad u6 u10 x1 x3 x5 u24 x6 x7 u75

private theorem h651 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .U) → (¬ (Compatible (w 9) (w 16))) → (¬ (w 8 = .C)) → (¬ (w 10 = .A)) → (w 19 = .U) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h649 d bad z x7
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h250 d bad x0 z u144
  have u34 : (¬ (w 8 = .U)) := fun z => h270 d bad z u37 u149
  have u66 : (¬ (w 16 = .U)) := fun z => h313 d bad u37 z x1
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d bad u33 u34 x2 z)
  have u71 : (¬ (w 17 = .C)) := fun z => h650 d bad z u36 u66 x0 x3 x4 x5 x6 x7
  have u44 : (¬ (w 10 = .G)) := fun z => h52 d bad z u71
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad x3 z u43 u44)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad u42 z)
  have u158 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h305 d bad u37 u42 z)
  have u146 : (Compatible (w 7) (w 17)) := Classical.byContradiction (fun z => h258 d bad x0 u69 z)
  exact h535 d bad u146 u158

private theorem h652 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (Compatible (w 9) (w 16))) → (Compatible (w 9) (w 19)) → (¬ (w 10 = .A)) → (w 19 = .U) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x6 z)
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z x1
  have u35 : (¬ (w 8 = .C)) := fun z => h228 d bad x6 z u138
  have u29 : (¬ (w 7 = .A)) := fun z => h637 d bad z u35 x3 u75
  have u137 : (¬ (Compatible (w 6) (w 7))) := fun z => h519 d bad z x1
  have u31 : (¬ (w 7 = .C)) := fun z => h224 d bad x6 z u137
  have u43 : (¬ (w 10 = .C)) := fun z => h649 d bad z x6
  have u30 : (¬ (w 7 = .U)) := fun z => h651 d bad z x0 u35 x2 x3 x4 x5 x6
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 u31 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad u32 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h636 d bad u32 z
  have u68 : (¬ (w 16 = .G)) := fun z => h315 d bad u39 z x0
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad x2 z u43 u44)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad u42 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h334 d bad u42 z u165
  have u66 : (¬ (w 16 = .U)) := fun z => h398 d bad z u69 u181
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h417 d bad u69 x3 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u141 : (¬ (Compatible (w 6) (w 16))) := fun z => h528 d bad z u186
  exact h240 d bad x6 u67 u141

private theorem h653 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .G) → (w 10 = .U) → False := by
  intro x0 x1
  have u98 : (¬ (Compatible (w 0) (w 22))) := fun z => h474 d bad z
  have u197 : (¬ (Compatible (w 22) (w 23))) := fun z => h567 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h468 d bad z x1
  have u1 : (¬ (w 0 = .A)) := fun z => h466 d bad z x1
  have u3 : (¬ (w 0 = .C)) := fun z => h67 d bad z x0 u98
  have u95 : (¬ (w 23 = .C)) := fun z => h464 d bad x0 z u197
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  exact h28 d bad u4 u95

private theorem h654 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .C) → (w 10 = .U) → False := by
  intro x0 x1
  have u98 : (¬ (Compatible (w 0) (w 22))) := fun z => h474 d bad z
  have u197 : (¬ (Compatible (w 22) (w 23))) := fun z => h567 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h468 d bad z x1
  have u1 : (¬ (w 0 = .A)) := fun z => h466 d bad z x1
  have u4 : (¬ (w 0 = .G)) := fun z => h68 d bad z x0 u98
  have u96 : (¬ (w 23 = .G)) := fun z => h463 d bad x0 z u197
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  exact h27 d bad u3 u96

private theorem h655 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 0 = .C) → (w 1 = .G) → False := by
  intro x0 x1
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad x1 z)
  have u96 : (w 23 = .G) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u97 : (Compatible (w 0) (w 1)) := Classical.byContradiction (fun z => h63 d bad x0 x1 z)
  have u196 : (Compatible (w 21) (w 23)) := Classical.byContradiction (fun z => h459 d bad u87 u96 z)
  exact h473 d bad u97 u196

private theorem h658 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .G) → (¬ (w 2 = .U)) → (Compatible (w 16) (w 20)) → (w 8 = .A) → (w 9 = .C) → (Compatible (w 17) (w 19)) → (w 10 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h619 d bad x0 x1 z)
  have u119 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h152 d bad x0 x4 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad u9 z)
  have u110 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h113 d bad u9 x6 z)
  have u127 : (¬ (Compatible (w 4) (w 8))) := fun z => h494 d bad u110 u119 z x2 x5
  exact h182 d bad u18 x3 u127

private theorem h659 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → False := by
  intro x0 x1 x2
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h101 d bad x0 z u107
  have u13 : (¬ (w 3 = .A)) := fun z => h133 d bad z u18 u115
  exact h4 d bad u13 u14 x2 x1

private theorem h660 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 2 = .U)) → (w 22 = .A) → (Compatible (w 16) (w 20)) → (w 8 = .A) → (w 9 = .C) → (w 10 = .U) → (w 19 = .U) → (w 5 = .G) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u86 : (¬ (w 21 = .U)) := fun z => h454 d bad z x1 u195
  have u5 : (¬ (w 1 = .A)) := fun z => h29 d bad z u86
  have u6 : (¬ (w 1 = .U)) := fun z => h98 d bad z x1 u106
  have u192 : (Compatible (w 19) (w 22)) := Classical.byContradiction (fun z => h442 d bad x6 x1 z)
  have u101 : (¬ (Compatible (w 1) (w 5))) := fun z => h482 d bad z u192
  have u7 : (¬ (w 1 = .C)) := fun z => h79 d bad z x7 u101
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad x5 z)
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h417 d bad u69 x6 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x7 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h640 d bad z x0 x6 x7
  have u16 : (¬ (w 3 = .G)) := fun z => h658 d bad z x0 x2 x3 x4 u186 x5
  have u9 : (¬ (w 2 = .A)) := fun z => h659 d bad z u16 u15
  have u99 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h621 d bad x8 x0 u6 u5 x9 u9 z u101)
  have u124 : (¬ (Compatible (w 3) (w 22))) := fun z => h476 d bad u99 z
  have u131 : (¬ (Compatible (w 4) (w 21))) := fun z => h477 d bad u99 z
  have u14 : (¬ (w 3 = .U)) := fun z => h170 d bad z x1 u124
  have u20 : (¬ (w 4 = .G)) := fun z => h200 d bad z u87 u131
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u11 : (¬ (w 2 = .C)) := fun z => h35 d bad z u20
  have u121 : (Compatible (w 3) (w 19)) := Classical.byContradiction (fun z => h157 d bad u13 x6 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 x0 u11 z)
  have u113 : (¬ (Compatible (w 2) (w 20))) := fun z => h498 d bad z u121
  exact h128 d bad u12 u83 u113

private theorem h661 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .A) → (w 8 = .A) → (w 16 = .G) → (w 9 = .C) → (w 10 = .U) → (w 19 = .U) → (w 5 = .G) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 18 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x6 z)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h412 d bad x2 u83 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad x4 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h98 d bad z x0 u106
  have u192 : (Compatible (w 19) (w 22)) := Classical.byContradiction (fun z => h442 d bad x5 x0 z)
  have u86 : (¬ (w 21 = .U)) := fun z => h454 d bad z x0 u195
  have u101 : (¬ (Compatible (w 1) (w 5))) := fun z => h482 d bad z u192
  have u5 : (¬ (w 1 = .A)) := fun z => h29 d bad z u86
  have u7 : (¬ (w 1 = .C)) := fun z => h79 d bad z x6 u101
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u104 : (Compatible (w 1) (w 18)) := Classical.byContradiction (fun z => h92 d bad u8 x9 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h660 d bad z x0 u184 x1 x3 x4 x5 x6 x7 x8)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h102 d bad u10 z u107
  have u111 : (Compatible (w 2) (w 17)) := Classical.byContradiction (fun z => h118 d bad u10 u69 z)
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h130 d bad u10 x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h134 d bad z u17 u115
  have u128 : (Compatible (w 4) (w 10)) := Classical.byContradiction (fun z => h185 d bad u17 x4 z)
  have u120 : (¬ (Compatible (w 3) (w 16))) := fun z => h487 d bad u104 u111 z u128 u192
  have u123 : (¬ (Compatible (w 3) (w 21))) := fun z => h504 d bad u114 z
  have u15 : (¬ (w 3 = .C)) := fun z => h155 d bad z x2 u120
  have u16 : (¬ (w 3 = .G)) := fun z => h168 d bad z u87 u123
  exact h4 d bad u13 u14 u15 u16

private theorem h662 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .C) → (w 5 = .G) → False := by
  intro x0 x1
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x1 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u101 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h79 d bad x0 x1 z)
  have u193 : (Compatible (w 20) (w 21)) := Classical.byContradiction (fun z => h447 d bad u83 u88 z)
  exact h483 d bad u101 u193

private theorem h663 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (w 1 = .G) → (w 22 = .U) → (w 19 = .U) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h102 d bad x0 z u107
  have u14 : (¬ (w 3 = .U)) := fun z => h134 d bad z u17 u115
  have u130 : (Compatible (w 4) (w 19)) := Classical.byContradiction (fun z => h193 d bad u17 x3 z)
  have u132 : (Compatible (w 4) (w 22)) := Classical.byContradiction (fun z => h201 d bad u17 x2 z)
  have u122 : (¬ (Compatible (w 3) (w 20))) := fun z => h510 d bad z u130
  have u100 : (¬ (Compatible (w 1) (w 3))) := fun z => h480 d bad z u132
  have u16 : (¬ (w 3 = .G)) := fun z => h164 d bad z x4 u122
  have u15 : (¬ (w 3 = .C)) := fun z => h76 d bad x1 z u100
  exact h4 d bad u13 u14 u15 u16

private theorem h664 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (w 1 = .G) → False := by
  intro x0 x1
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad x1 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u99 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h72 d bad x1 x0 z)
  have u131 : (Compatible (w 4) (w 21)) := Classical.byContradiction (fun z => h200 d bad u20 u87 z)
  exact h477 d bad u99 u131

private theorem h665 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (w 5 = .G) → False := by
  intro x0 x1
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x1 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u113 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h128 d bad x0 u83 z)
  have u125 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h175 d bad u19 x1 z)
  exact h499 d bad u113 u125

private theorem h666 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (¬ (w 19 = .A)) → (w 3 = .U) → (w 4 = .G) → (w 20 = .C) → (¬ (w 5 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h97 d bad x0 z u106
  have u194 : (¬ (Compatible (w 20) (w 22))) := fun z => h604 d bad x0 x5 x1 z
  have u100 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h73 d bad x0 x2 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h454 d bad u86 z u195
  have u92 : (¬ (w 22 = .G)) := fun z => h451 d bad x4 z u194
  have u132 : (¬ (Compatible (w 4) (w 22))) := fun z => h480 d bad u100 z
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h23 d bad u89 u90 z u92)
  exact h204 d bad x3 u91 u132

private theorem h667 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (Compatible (w 3) (w 19))) → (¬ (w 1 = .G)) → (w 4 = .G) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (¬ (w 2 = .U)) → (w 19 = .U) → (¬ (w 1 = .C)) → (w 20 = .C) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u13 : (¬ (w 3 = .A)) := fun z => h157 d bad z x6 x0
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z x4 x3)
  have u77 : (¬ (w 19 = .A)) := fun z => h158 d bad u14 z x0
  have u5 : (¬ (w 1 = .A)) := fun z => h666 d bad z u77 u14 x2 x8 x10
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z x7 x1)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h30 d bad u6 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h98 d bad u6 z u106
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h438 d bad x6 u85 z)
  have u136 : (Compatible (w 5) (w 22)) := Classical.byContradiction (fun z => h639 d bad u14 z u89 u85 x5 x9 x10)
  exact h514 d bad u136 u191

private theorem h668 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .G) → (¬ (Compatible (w 8) (w 17))) → (¬ (w 7 = .A)) → (¬ (w 8 = .C)) → (¬ (w 7 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h636 d bad z x0
  have u36 : (¬ (w 8 = .G)) := fun z => h288 d bad z u71 x1
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad x2 z x4 u32)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad u30 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h250 d bad u30 z u144
  have u34 : (¬ (w 8 = .U)) := fun z => h270 d bad z u37 u149
  exact h9 d bad u33 u34 x3 u36

private theorem h669 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 2 = .U)) → (¬ (w 2 = .C)) → (Compatible (w 16) (w 20)) → (w 8 = .A) → (w 9 = .C) → (w 10 = .U) → (w 19 = .U) → (w 5 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad x5 z)
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h417 d bad u69 x6 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h665 d bad z x7
  have u15 : (¬ (w 3 = .C)) := fun z => h640 d bad z x0 x6 x7
  have u16 : (¬ (w 3 = .G)) := fun z => h658 d bad z x0 x2 x3 x4 u186 x5
  have u9 : (¬ (w 2 = .A)) := fun z => h659 d bad z u16 u15
  exact h3 d bad u9 x0 x1 u12

private theorem h670 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 9) (w 19)) → (¬ (w 10 = .A)) → (w 19 = .U) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h633 d bad z x5
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x4 x3 u23 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z u24
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad u24 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h649 d bad z x5
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x5 z)
  have u137 : (¬ (Compatible (w 6) (w 7))) := fun z => h519 d bad z x0
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z x0
  have u31 : (¬ (w 7 = .C)) := fun z => h224 d bad x5 z u137
  have u35 : (¬ (w 8 = .C)) := fun z => h228 d bad x5 z u138
  have u29 : (¬ (w 7 = .A)) := fun z => h637 d bad z u35 x2 u75
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h652 d bad z x0 x1 x2 x3 x4 x5)
  have u146 : (¬ (Compatible (w 7) (w 17))) := fun z => h536 d bad z u160
  have u153 : (¬ (Compatible (w 8) (w 17))) := fun z => h542 d bad z u160
  have u44 : (¬ (w 10 = .G)) := fun z => h668 d bad z u153 u29 u35 u31
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad x1 z u43 u44)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad u42 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h334 d bad u42 z u165
  have u92 : (¬ (w 22 = .G)) := fun z => h653 d bad z u42
  have u91 : (¬ (w 22 = .C)) := fun z => h654 d bad z u42
  have u30 : (¬ (w 7 = .U)) := fun z => h258 d bad z u69 u146
  have u66 : (¬ (w 16 = .U)) := fun z => h398 d bad z u69 u181
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h417 d bad u69 x2 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h286 d bad z u69 u153
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 u31 z)
  have u141 : (¬ (Compatible (w 6) (w 16))) := fun z => h528 d bad z u186
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad u32 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h240 d bad x5 z u141
  have u36 : (¬ (w 8 = .G)) := fun z => h272 d bad z u39 u149
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h412 d bad u68 u83 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h661 d bad z u33 u68 u39 u42 x2 u24 x3 x4 u75
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d bad u89 z u91 u92)
  have u5 : (¬ (w 1 = .A)) := fun z => h97 d bad z u90 u106
  have u85 : (¬ (w 21 = .A)) := fun z => h453 d bad z u90 u195
  have u6 : (¬ (w 1 = .U)) := fun z => h30 d bad z u85
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h664 d bad z u8
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h669 d bad z u11 u184 u33 u39 u42 x2 u24)
  exact h663 d bad u10 u8 u90 x2 u83

private theorem h671 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .A) → (w 16 = .G) → (w 10 = .U) → (¬ (w 9 = .A)) → (w 19 = .U) → (w 5 = .G) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 18 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x5 z)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h412 d bad x1 u83 z)
  have u91 : (¬ (w 22 = .C)) := fun z => h654 d bad z x2
  have u92 : (¬ (w 22 = .G)) := fun z => h653 d bad z x2
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z x5
  have u38 : (¬ (w 9 = .U)) := fun z => h269 d bad x0 z u149
  have u155 : (Compatible (w 8) (w 19)) := Classical.byContradiction (fun z => h293 d bad x0 x4 z)
  have u161 : (¬ (Compatible (w 9) (w 18))) := fun z => h543 d bad u155 z
  have u40 : (¬ (w 9 = .G)) := fun z => h320 d bad z x8 u161
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h10 d bad x3 u38 z u40)
  have u89 : (¬ (w 22 = .A)) := fun z => h661 d bad z x0 x1 u39 x2 x4 x5 x6 x7 x8
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d bad u89 z u91 u92)
  have u5 : (¬ (w 1 = .A)) := fun z => h97 d bad z u90 u106
  have u85 : (¬ (w 21 = .A)) := fun z => h453 d bad z u90 u195
  have u6 : (¬ (w 1 = .U)) := fun z => h30 d bad z u85
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h663 d bad z u8 u90 x4 u83
  have u11 : (¬ (w 2 = .C)) := fun z => h664 d bad z u8
  exact h669 d bad u10 u11 u184 x0 u39 x2 x4 x5

private theorem h672 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .C) → (w 3 = .G) → (w 2 = .A) → (Compatible (w 16) (w 20)) → (Compatible (w 17) (w 19)) → (¬ (w 7 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad x2 z)
  have u118 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h148 d bad x1 x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h252 d bad z x0 u144
  have u40 : (¬ (w 9 = .G)) := fun z => h271 d bad x0 z u149
  have u31 : (¬ (w 7 = .C)) := fun z => h47 d bad z u40
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z x5 u31 u32)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad u29 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h178 d bad u18 u29 z)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h109 d bad x2 u38 z)
  exact h493 d bad u109 u118 u126 x3 x4

private theorem h673 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .C) → (¬ (w 8 = .C)) → (¬ (w 8 = .A)) → (w 16 = .G) → (w 17 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u36 : (¬ (w 8 = .G)) := fun z => h272 d bad z x0 u149
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h315 d bad x0 x3 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad x2 z x1 u36)
  have u153 : (¬ (Compatible (w 8) (w 17))) := fun z => h542 d bad z u160
  exact h286 d bad u34 x4 u153

private theorem h674 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (w 6 = .G) → False := by
  intro x0 x1
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x1 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u137 : (Compatible (w 6) (w 7)) := Classical.byContradiction (fun z => h224 d bad x1 x0 z)
  have u161 : (Compatible (w 9) (w 18)) := Classical.byContradiction (fun z => h320 d bad u40 u75 z)
  exact h518 d bad u137 u161

private theorem h675 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .G) → (w 8 = .C) → (Compatible (w 16) (w 20)) → (Compatible (w 17) (w 19)) → (¬ (w 7 = .U)) → (w 19 = .U) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u122 : (Compatible (w 3) (w 20)) := Classical.byContradiction (fun z => h164 d bad x0 x6 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h672 d bad x1 x0 z x2 x3 x4
  have u130 : (¬ (Compatible (w 4) (w 19))) := fun z => h510 d bad u122 z
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h619 d bad x0 z u9)
  have u17 : (¬ (w 4 = .A)) := fun z => h193 d bad z x5 u130
  exact h34 d bad u10 u17

private theorem h676 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (¬ (w 3 = .G)) → (Compatible (w 1) (w 18)) → (w 1 = .G) → (w 16 = .G) → (w 10 = .U) → (w 19 = .U) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad x5 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h102 d bad x0 z u107
  have u111 : (Compatible (w 2) (w 17)) := Classical.byContradiction (fun z => h118 d bad x0 u69 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h663 d bad x0 x3 z x6 x7
  have u14 : (¬ (w 3 = .U)) := fun z => h134 d bad z u17 u115
  have u128 : (Compatible (w 4) (w 10)) := Classical.byContradiction (fun z => h185 d bad u17 x5 z)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h605 d bad x3 z u90)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z x1)
  have u192 : (Compatible (w 19) (w 22)) := Classical.byContradiction (fun z => h442 d bad x6 u89 z)
  have u120 : (Compatible (w 3) (w 16)) := Classical.byContradiction (fun z => h155 d bad u15 x4 z)
  exact h487 d bad x2 u111 u120 u128 u192

private theorem h677 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 3 = .G)) → (Compatible (w 1) (w 18)) → (w 1 = .G) → (¬ (w 2 = .C)) → (w 16 = .G) → (w 10 = .U) → (w 19 = .U) → (w 5 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u12 : (¬ (w 2 = .G)) := fun z => h665 d bad z x7
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x7 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h676 d bad z x0 x1 x2 x4 x5 x6 u83
  have u15 : (¬ (w 3 = .C)) := fun z => h640 d bad z u10 x6 x7
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x3 u12)
  exact h659 d bad u9 x0 u15

private theorem h678 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 8 = .C)) → (¬ (w 8 = .A)) → (w 16 = .G) → (w 17 = .A) → (¬ (w 7 = .U)) → (w 19 = .U) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u31 : (¬ (w 7 = .C)) := fun z => h674 d bad z x6
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x6 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h637 d bad z x0 x5 u75
  have u39 : (¬ (w 9 = .C)) := fun z => h673 d bad z x0 x1 x2 x3
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 x4 u31 z)
  exact h48 d bad u32 u39

private theorem h679 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (¬ (w 3 = .G)) → (w 19 = .U) → (w 5 = .G) → False := by
  intro x0 x1 x2 x3
  have u112 : (Compatible (w 2) (w 19)) := Classical.byContradiction (fun z => h121 d bad x0 x2 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h659 d bad x0 x1 z)
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h495 d bad u112 z
  exact h139 d bad u15 x3 u116

private theorem h681 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .U) → (¬ (w 1 = .G)) → (¬ (w 1 = .C)) → False := by
  intro x0 x1 x2
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u5 : (¬ (w 1 = .A)) := fun z => h97 d bad z x0 u106
  have u85 : (¬ (w 21 = .A)) := fun z => h453 d bad z x0 u195
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z x2 x1)
  exact h30 d bad u6 u85

private theorem h682 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 1 = .G)) → (w 10 = .U) → (¬ (w 1 = .C)) → False := by
  intro x0 x1 x2
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u91 : (¬ (w 22 = .C)) := fun z => h654 d bad z x1
  have u92 : (¬ (w 22 = .G)) := fun z => h653 d bad z x1
  have u90 : (¬ (w 22 = .U)) := fun z => h681 d bad z x0 x2
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d bad z u90 u91 u92)
  have u6 : (¬ (w 1 = .U)) := fun z => h98 d bad z u89 u106
  have u86 : (¬ (w 21 = .U)) := fun z => h454 d bad z u89 u195
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 x2 x0)
  exact h29 d bad u5 u86

private theorem h683 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .U) → (¬ (w 9 = .A)) → (w 19 = .U) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u30 : (¬ (w 7 = .U)) := fun z => h46 d bad z x1
  have u23 : (¬ (w 5 = .C)) := fun z => h633 d bad z x5
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x4 x3 u23 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z u24
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad u24 z)
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x5 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h334 d bad x0 z u165
  have u66 : (¬ (w 16 = .U)) := fun z => h398 d bad z u69 u181
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h417 d bad u69 x2 z)
  have u141 : (¬ (Compatible (w 6) (w 16))) := fun z => h528 d bad z u186
  have u67 : (¬ (w 16 = .C)) := fun z => h240 d bad x5 z u141
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h412 d bad u68 u83 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h671 d bad z u68 x0 x1 x2 u24 x3 x4 u75
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h678 d bad z u33 u68 u69 u30 x2 x5)
  have u16 : (¬ (w 3 = .G)) := fun z => h675 d bad z u35 u184 u186 u30 x2 u83
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h682 d bad z x0 u7)
  have u104 : (Compatible (w 1) (w 18)) := Classical.byContradiction (fun z => h92 d bad u8 u75 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h664 d bad z u8
  exact h677 d bad u16 u104 u8 u11 u68 x0 x2 u24

private theorem h684 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (w 2 = .U) → False := by
  intro x0 x1
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad x1 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u99 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h69 d bad x0 x1 z)
  have u131 : (Compatible (w 4) (w 21)) := Classical.byContradiction (fun z => h197 d bad u17 u86 z)
  exact h477 d bad u99 u131

private theorem h685 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → (Compatible (w 16) (w 19)) → (w 8 = .C) → (w 7 = .A) → (¬ (w 22 = .U)) → (¬ (w 22 = .A)) → (Compatible (w 10) (w 20)) → (w 19 = .U) → (w 5 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad x3 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h82 d bad x0 x3 z)
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h438 d bad x7 u85 z)
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h326 d bad u38 u85 z)
  have u157 : (¬ (Compatible (w 8) (w 22))) := fun z => h485 d bad u102 z u163 x6 x1
  have u136 : (¬ (Compatible (w 5) (w 22))) := fun z => h514 d bad z u191
  have u92 : (¬ (w 22 = .G)) := fun z => h303 d bad x2 z u157
  have u91 : (¬ (w 22 = .C)) := fun z => h220 d bad x8 z u136
  exact h23 d bad x5 x4 u91 u92

private theorem h686 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 3 = .G)) → (¬ (w 2 = .U)) → (Compatible (w 9) (w 16)) → (Compatible (w 6) (w 8)) → (¬ (w 1 = .G)) → (Compatible (w 5) (w 17)) → (w 19 = .U) → (w 5 = .G) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 18 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10
  have u15 : (¬ (w 3 = .C)) := fun z => h640 d bad z x1 x6 x7
  have u12 : (¬ (w 2 = .G)) := fun z => h665 d bad z x7
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z x7
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x7 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h679 d bad z x0 x6 x7
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x1 z u12)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad u11 z)
  have u129 : (Compatible (w 4) (w 18)) := Classical.byContradiction (fun z => h192 d bad u20 x10 z)
  have u121 : (Compatible (w 3) (w 19)) := Classical.byContradiction (fun z => h667 d bad z x4 u20 x0 u15 x1 x6 u7 u83 x8 x9)
  exact h508 d bad u121 u129 x5 x3 x2

private theorem h687 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 10 = .A)) → (w 19 = .U) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h633 d bad z x4
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x3 x2 u23 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z u24
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad u24 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h674 d bad z x4
  have u43 : (¬ (w 10 = .C)) := fun z => h649 d bad z x4
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x4 z)
  have u162 : (¬ (Compatible (w 9) (w 19))) := fun z => h670 d bad z x0 x1 x2 x3 x4
  have u37 : (¬ (w 9 = .A)) := fun z => h321 d bad z x1 u162
  have u30 : (¬ (w 7 = .U)) := fun z => h46 d bad z u37
  have u42 : (¬ (w 10 = .U)) := fun z => h683 d bad z u37 x1 x2 x3 x4
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad x0 u42 u43 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad u44 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h336 d bad u44 z u165
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h344 d bad u44 u83 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h636 d bad z u44
  have u89 : (¬ (w 22 = .A)) := fun z => h645 d bad z u44
  have u90 : (¬ (w 22 = .U)) := fun z => h648 d bad u44 z
  have u134 : (Compatible (w 5) (w 17)) := Classical.byContradiction (fun z => h212 d bad u24 u71 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h400 d bad z u71 u181
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u8 : (¬ (w 1 = .G)) := fun z => h605 d bad z u89 u90
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad u29 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h637 d bad u29 z x1 u75)
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h228 d bad x4 u35 z)
  have u150 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h275 d bad u35 u44 z)
  have u145 : (¬ (Compatible (w 7) (w 16))) := fun z => h531 d bad z u150
  have u66 : (¬ (w 16 = .U)) := fun z => h253 d bad u29 z u145
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z u66 u67 u68)
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h314 d bad u38 u65 z)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h405 d bad u65 x1 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h685 d bad z u183 u35 u29 u90 u89 u167 x1 u24
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u10 : (¬ (w 2 = .U)) := fun z => h684 d bad u5 z
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h686 d bad z u10 u160 u138 u8 u134 x1 u24 x2 x3 u75)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h619 d bad u16 u10 z)
  have u118 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h148 d bad u16 u35 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad u9 z)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h109 d bad u9 u38 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h178 d bad u18 u29 z)
  exact h492 d bad u109 u118 u126 u167 u183

private theorem h688 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .C) → (w 10 = .A) → False := by
  intro x0 x1
  have u98 : (¬ (Compatible (w 0) (w 22))) := fun z => h474 d bad z
  have u197 : (¬ (Compatible (w 22) (w 23))) := fun z => h567 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h467 d bad z x1
  have u1 : (¬ (w 0 = .A)) := fun z => h465 d bad z x1
  have u4 : (¬ (w 0 = .G)) := fun z => h68 d bad z x0 u98
  have u96 : (¬ (w 23 = .G)) := fun z => h463 d bad x0 z u197
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  exact h27 d bad u3 u96

private theorem h689 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .G) → (w 10 = .A) → False := by
  intro x0 x1
  have u98 : (¬ (Compatible (w 0) (w 22))) := fun z => h474 d bad z
  have u197 : (¬ (Compatible (w 22) (w 23))) := fun z => h567 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h467 d bad z x1
  have u1 : (¬ (w 0 = .A)) := fun z => h465 d bad z x1
  have u3 : (¬ (w 0 = .C)) := fun z => h67 d bad z x0 u98
  have u95 : (¬ (w 23 = .C)) := fun z => h464 d bad x0 z u197
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  exact h28 d bad u4 u95

private theorem h690 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .U) → (w 19 = .U) → (w 5 = .G) → False := by
  intro x0 x1 x2
  have u12 : (¬ (w 2 = .G)) := fun z => h665 d bad z x2
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z x2
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x2 z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h681 d bad x0 z u7)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h664 d bad z u8
  have u10 : (¬ (w 2 = .U)) := fun z => h663 d bad z u8 x0 x1 u83
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u15 : (¬ (w 3 = .C)) := fun z => h640 d bad z u10 x1 x2
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h659 d bad u9 z u15)
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h129 d bad u9 x0 z)
  have u123 : (Compatible (w 3) (w 21)) := Classical.byContradiction (fun z => h168 d bad u16 u87 z)
  exact h504 d bad u114 u123

private theorem h691 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (Compatible (w 1) (w 18)) → (w 16 = .C) → (w 10 = .A) → (w 19 = .U) → (w 5 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u91 : (¬ (w 22 = .C)) := fun z => h688 d bad z x3
  have u92 : (¬ (w 22 = .G)) := fun z => h689 d bad z x3
  have u90 : (¬ (w 22 = .U)) := fun z => h690 d bad z x4 x5
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d bad z u90 u91 u92)
  have u192 : (Compatible (w 19) (w 22)) := Classical.byContradiction (fun z => h442 d bad x4 u89 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad x3 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h679 d bad x0 z x4 x5)
  have u111 : (Compatible (w 2) (w 17)) := Classical.byContradiction (fun z => h117 d bad x0 u70 z)
  have u128 : (Compatible (w 4) (w 10)) := Classical.byContradiction (fun z => h186 d bad u18 x3 z)
  have u120 : (Compatible (w 3) (w 16)) := Classical.byContradiction (fun z => h156 d bad u16 x2 z)
  exact h487 d bad x1 u111 u120 u128 u192

private theorem h692 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .A) → (w 10 = .A) → False := by
  intro x0 x1
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad x1 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u146 : (Compatible (w 7) (w 17)) := Classical.byContradiction (fun z => h257 d bad x0 u70 z)
  have u158 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h306 d bad u38 x1 z)
  exact h535 d bad u146 u158

private theorem h694 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .U) → (Compatible (w 3) (w 5)) → (Compatible (w 2) (w 22)) → (Compatible (w 6) (w 21)) → (w 19 = .U) → (w 20 = .C) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h250 d bad x0 z u144
  have u34 : (¬ (w 8 = .U)) := fun z => h270 d bad z u37 u149
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h321 d bad u37 x4 z)
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z u162
  have u156 : (¬ (Compatible (w 8) (w 20))) := fun z => h502 d bad x2 x1 x3 z u162
  have u35 : (¬ (w 8 = .C)) := fun z => h228 d bad x6 z u138
  have u36 : (¬ (w 8 = .G)) := fun z => h300 d bad z x5 u156
  exact h9 d bad u33 u34 u35 u36

private theorem h695 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .U) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h633 d bad z x3
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x2 x1 u23 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h665 d bad z u24
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z u24
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad u24 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h674 d bad z x3
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x3 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h687 d bad z x0 x1 x2 x3)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad u41 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h333 d bad u41 z u165
  have u166 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h337 d bad u41 x0 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h397 d bad z u70 u181
  have u182 : (¬ (Compatible (w 16) (w 18))) := fun z => h546 d bad u166 z
  have u68 : (¬ (w 16 = .G)) := fun z => h404 d bad z u75 u182
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u91 : (¬ (w 22 = .C)) := fun z => h688 d bad z u41
  have u92 : (¬ (w 22 = .G)) := fun z => h689 d bad z u41
  have u90 : (¬ (w 22 = .U)) := fun z => h690 d bad z x0 u24
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d bad z u90 u91 u92)
  have u6 : (¬ (w 1 = .U)) := fun z => h98 d bad z u89 u106
  have u86 : (¬ (w 21 = .U)) := fun z => h454 d bad z u89 u195
  have u5 : (¬ (w 1 = .A)) := fun z => h29 d bad z u86
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u104 : (Compatible (w 1) (w 18)) := Classical.byContradiction (fun z => h92 d bad u8 u75 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h664 d bad z u8
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h248 d bad x3 u87 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h691 d bad z u104 u67 u41 x0 u24
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h102 d bad u10 z u107
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h130 d bad u10 u89 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h134 d bad z u17 u115
  have u123 : (¬ (Compatible (w 3) (w 21))) := fun z => h504 d bad u114 z
  have u16 : (¬ (w 3 = .G)) := fun z => h168 d bad z u87 u123
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h139 d bad u15 u24 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h692 d bad z u41
  have u30 : (¬ (w 7 = .U)) := fun z => h694 d bad z u116 u114 u143 x0 u83 x3
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 u31 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad u32 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h252 d bad u32 z u144
  have u148 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h268 d bad u32 u83 z)
  have u145 : (Compatible (w 7) (w 16)) := Classical.byContradiction (fun z => h256 d bad u32 u67 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h272 d bad z u39 u149
  have u155 : (¬ (Compatible (w 8) (w 19))) := fun z => h501 d bad u114 u116 u143 u148 z
  have u150 : (¬ (Compatible (w 8) (w 10))) := fun z => h531 d bad u145 z
  have u33 : (¬ (w 8 = .A)) := fun z => h293 d bad z x0 u155
  have u34 : (¬ (w 8 = .U)) := fun z => h274 d bad z u41 u150
  exact h9 d bad u33 u34 u35 u36

private theorem h696 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (Compatible (w 6) (w 21)) → (w 22 = .A) → (Compatible (w 7) (w 20)) → (Compatible (w 8) (w 19)) → (w 5 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z x5
  have u6 : (¬ (w 1 = .U)) := fun z => h98 d bad z x2 u106
  have u86 : (¬ (w 21 = .U)) := fun z => h454 d bad z x2 u195
  have u5 : (¬ (w 1 = .A)) := fun z => h29 d bad z u86
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h102 d bad x0 z u107
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h130 d bad x0 x2 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h134 d bad z u17 u115
  have u123 : (¬ (Compatible (w 3) (w 21))) := fun z => h504 d bad u114 z
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h501 d bad u114 z x1 x3 x4
  have u16 : (¬ (w 3 = .G)) := fun z => h168 d bad z u87 u123
  have u15 : (¬ (w 3 = .C)) := fun z => h139 d bad z x5 u116
  exact h4 d bad u13 u14 u15 u16

private theorem h697 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .A) → (Compatible (w 7) (w 20)) → (Compatible (w 8) (w 19)) → (w 19 = .A) → (w 5 = .G) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h665 d bad z x4
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z x4
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x4 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h98 d bad z x0 u106
  have u86 : (¬ (w 21 = .U)) := fun z => h454 d bad z x0 u195
  have u5 : (¬ (w 1 = .A)) := fun z => h29 d bad z u86
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h664 d bad z u8
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h248 d bad x5 u87 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h696 d bad z u143 x0 x1 x2 x4
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h101 d bad u9 z u107
  have u13 : (¬ (w 3 = .A)) := fun z => h133 d bad z u18 u115
  have u130 : (Compatible (w 4) (w 19)) := Classical.byContradiction (fun z => h194 d bad u18 x3 z)
  have u132 : (Compatible (w 4) (w 22)) := Classical.byContradiction (fun z => h202 d bad u18 x0 z)
  have u122 : (¬ (Compatible (w 3) (w 20))) := fun z => h510 d bad z u130
  have u100 : (¬ (Compatible (w 1) (w 3))) := fun z => h480 d bad z u132
  have u16 : (¬ (w 3 = .G)) := fun z => h164 d bad z u83 u122
  have u15 : (¬ (w 3 = .C)) := fun z => h76 d bad u8 z u100
  exact h4 d bad u13 u14 u15 u16

private theorem h698 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 1 = .G)) → (¬ (w 22 = .G)) → (¬ (w 22 = .A)) → (¬ (w 10 = .G)) → (¬ (w 1 = .C)) → (¬ (w 10 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u90 : (¬ (w 22 = .U)) := fun z => h681 d bad z x0 x4
  have u42 : (¬ (w 10 = .U)) := fun z => h682 d bad x0 z x4
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h23 d bad x2 u90 z x1)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 x5 x3)
  exact h688 d bad u91 u41

private theorem h699 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 21 = .C) → (¬ (w 3 = .C)) → (¬ (w 2 = .U)) → (¬ (w 22 = .A)) → (¬ (w 10 = .G)) → (w 5 = .G) → (¬ (w 10 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h665 d bad z x5
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z x5
  have u92 : (¬ (w 22 = .G)) := fun z => h455 d bad x0 z u195
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h698 d bad z u92 x3 x4 u7 x6)
  have u11 : (¬ (w 2 = .C)) := fun z => h664 d bad z u8
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h605 d bad u8 x3 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z x2 u11 u12)
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h129 d bad u9 u90 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h659 d bad u9 z x1)
  have u123 : (¬ (Compatible (w 3) (w 21))) := fun z => h504 d bad u114 z
  exact h168 d bad u16 x0 u123

private theorem h700 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 1 = .G)) → (¬ (w 22 = .A)) → (¬ (w 10 = .G)) → (¬ (w 1 = .C)) → (¬ (w 10 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u42 : (¬ (w 10 = .U)) := fun z => h682 d bad x0 z x3
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h698 d bad x0 z x1 x2 x3 x4)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 x4 x2)
  exact h689 d bad u92 u41

private theorem h701 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 2 = .U)) → (Compatible (w 6) (w 21)) → (¬ (w 22 = .A)) → (¬ (w 10 = .G)) → (Compatible (w 7) (w 20)) → (Compatible (w 8) (w 19)) → (w 5 = .G) → (¬ (w 10 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z x6
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h700 d bad z x2 x3 u7 x7)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h605 d bad u8 x2 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h664 d bad z u8
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h665 d bad z x6
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h699 d bad u87 z x0 x2 x3 x6 x7)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z x0 u11 u12)
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h129 d bad u9 u90 z)
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h139 d bad u15 x6 z)
  exact h501 d bad u114 u116 x1 x4 x5

private theorem h702 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .A) → (Compatible (w 3) (w 9)) → (w 2 = .U) → (w 7 = .G) → (w 8 = .U) → (w 19 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad x2 z)
  have u127 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h181 d bad u17 x4 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad x0 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h333 d bad x0 z u165
  have u150 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h274 d bad x4 x0 z)
  have u110 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h114 d bad x2 x0 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h397 d bad z u70 u181
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h418 d bad u70 x5 z)
  have u145 : (¬ (Compatible (w 7) (w 16))) := fun z => h531 d bad z u150
  have u184 : (¬ (Compatible (w 16) (w 20))) := fun z => h494 d bad u110 x1 u127 z u186
  have u67 : (¬ (w 16 = .C)) := fun z => h256 d bad x3 z u145
  have u68 : (¬ (w 16 = .G)) := fun z => h412 d bad z x6 u184
  exact h17 d bad u65 u66 u67 u68

private theorem h703 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 8 = .G)) → (¬ (w 8 = .A)) → (¬ (w 8 = .C)) → (¬ (w 7 = .U)) → (w 19 = .A) → (w 5 = .G) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z x5
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x5 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h674 d bad z x6
  have u43 : (¬ (w 10 = .C)) := fun z => h649 d bad z x6
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x6 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h635 d bad z x0 x2
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad x1 z x2 x0)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 x3 u31 z)
  have u155 : (Compatible (w 8) (w 19)) := Classical.byContradiction (fun z => h294 d bad u34 x4 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad u32 z)
  have u148 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h268 d bad u32 u83 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h636 d bad u32 z
  have u89 : (¬ (w 22 = .A)) := fun z => h697 d bad z u148 u155 x4 x5 x6
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h700 d bad z u89 u44 u7 u43)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u104 : (Compatible (w 1) (w 18)) := Classical.byContradiction (fun z => h92 d bad u8 u75 z)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h605 d bad u8 u89 z)
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h248 d bad x6 u87 z)
  have u192 : (Compatible (w 19) (w 22)) := Classical.byContradiction (fun z => h441 d bad x4 u90 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h701 d bad z u143 u89 u44 u148 u155 x5 u43)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h102 d bad u10 z u107
  have u112 : (Compatible (w 2) (w 19)) := Classical.byContradiction (fun z => h122 d bad u10 x4 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h134 d bad z u17 u115
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h495 d bad u112 z
  have u15 : (¬ (w 3 = .C)) := fun z => h139 d bad z x5 u116
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u119 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h152 d bad u16 u39 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h702 d bad z u119 u10 u32 u34 x4 u83
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad u42 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h334 d bad u42 z u165
  have u128 : (Compatible (w 4) (w 10)) := Classical.byContradiction (fun z => h185 d bad u17 u42 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h398 d bad z u69 u181
  have u111 : (Compatible (w 2) (w 17)) := Classical.byContradiction (fun z => h118 d bad u10 u69 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h673 d bad u39 x2 x1 z u69
  have u120 : (¬ (Compatible (w 3) (w 16))) := fun z => h487 d bad u104 u111 z u128 u192
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  exact h156 d bad u16 u67 u120

private theorem h705 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → (w 10 = .G) → (¬ (w 22 = .A)) → (w 7 = .A) → (w 8 = .G) → (w 19 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad x1 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h400 d bad z u71 u181
  have u67 : (¬ (w 16 = .C)) := fun z => h336 d bad x1 z u165
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad x3 z)
  have u153 : (Compatible (w 8) (w 17)) := Classical.byContradiction (fun z => h288 d bad x4 u71 z)
  have u160 : (¬ (Compatible (w 9) (w 16))) := fun z => h542 d bad u153 z
  have u65 : (¬ (w 16 = .A)) := fun z => h314 d bad u38 z u160
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h406 d bad u66 x5 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h648 d bad x1 z
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h344 d bad x1 x6 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u105 : (Compatible (w 1) (w 19)) := Classical.byContradiction (fun z => h94 d bad x0 x5 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h82 d bad x0 x3 z)
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h326 d bad u38 u85 z)
  have u194 : (¬ (Compatible (w 20) (w 22))) := fun z => h489 d bad u105 z
  have u157 : (¬ (Compatible (w 8) (w 22))) := fun z => h485 d bad u102 z u163 u167 u183
  have u92 : (¬ (w 22 = .G)) := fun z => h451 d bad x6 z u194
  have u91 : (¬ (w 22 = .C)) := fun z => h304 d bad x4 z u157
  exact h23 d bad x2 u90 u91 u92

private theorem h706 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .G) → (¬ (w 2 = .U)) → (w 19 = .A) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3
  have u122 : (Compatible (w 3) (w 20)) := Classical.byContradiction (fun z => h164 d bad x0 x3 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h619 d bad x0 x1 z)
  have u130 : (¬ (Compatible (w 4) (w 19))) := fun z => h510 d bad u122 z
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad u9 z)
  exact h194 d bad u18 x2 u130

private theorem h707 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (¬ (w 3 = .G)) → (Compatible (w 16) (w 19)) → (Compatible (w 10) (w 20)) → (w 7 = .A) → (w 8 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad x4 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h659 d bad x0 x1 z)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h109 d bad x0 u38 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h178 d bad u18 x4 z)
  have u118 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h147 d bad u15 x5 z)
  exact h492 d bad u109 u118 u126 x3 x2

private theorem h708 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .G) → (¬ (w 22 = .A)) → (w 7 = .A) → (w 8 = .G) → (w 19 = .A) → (w 5 = .G) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 18 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad x2 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h665 d bad z x5
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x5 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h336 d bad x0 z u165
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h344 d bad x0 u83 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h648 d bad x0 z
  have u68 : (¬ (w 16 = .G)) := fun z => h400 d bad z u71 u181
  have u153 : (Compatible (w 8) (w 17)) := Classical.byContradiction (fun z => h288 d bad x3 u71 z)
  have u160 : (¬ (Compatible (w 9) (w 16))) := fun z => h542 d bad u153 z
  have u65 : (¬ (w 16 = .A)) := fun z => h314 d bad u38 z u160
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h406 d bad u66 x4 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h705 d bad z x0 x1 x2 x3 x4 u83
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h606 d bad x1 z u90 u6)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h29 d bad u5 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h684 d bad u5 z
  have u103 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h85 d bad u5 u38 z)
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h437 d bad x4 u86 z)
  have u136 : (¬ (Compatible (w 5) (w 22))) := fun z => h514 d bad z u191
  have u91 : (¬ (w 22 = .C)) := fun z => h220 d bad x5 z u136
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d bad x1 u90 u91 z)
  have u189 : (Compatible (w 18) (w 22)) := Classical.byContradiction (fun z => h431 d bad x8 u92 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h706 d bad z u10 x4 u83
  have u9 : (¬ (w 2 = .A)) := fun z => h707 d bad z u16 u183 u167 x2 x3
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z u10 u9
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h589 d bad x6 u10 u136 u90 x1 x7 u9 z)
  have u108 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h107 d bad u11 x3 z)
  have u123 : (¬ (Compatible (w 3) (w 21))) := fun z => h504 d bad u114 z
  have u117 : (¬ (Compatible (w 3) (w 7))) := fun z => h486 d bad u103 u108 z u189 u191
  have u13 : (¬ (w 3 = .A)) := fun z => h165 d bad z u86 u123
  have u14 : (¬ (w 3 = .U)) := fun z => h142 d bad z x2 u117
  exact h4 d bad u13 u14 u15 u16

private theorem h709 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 2 = .U)) → (Compatible (w 6) (w 21)) → (¬ (w 10 = .G)) → (¬ (w 22 = .A)) → (Compatible (w 9) (w 19)) → (Compatible (w 8) (w 20)) → (w 5 = .G) → (¬ (w 10 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z x6
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h700 d bad z x3 x2 u7 x7)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h605 d bad u8 x3 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h664 d bad z u8
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h665 d bad z x6
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h699 d bad u87 z x0 x3 x2 x6 x7)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z x0 u11 u12)
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h139 d bad u15 x6 z)
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h129 d bad u9 u90 z)
  exact h502 d bad u114 u116 x1 x5 x4

private theorem h710 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 22 = .A)) → (w 7 = .A) → (w 8 = .G) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h633 d bad z x5
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x4 x3 u23 z)
  have u78 : (¬ (w 19 = .U)) := fun z => h695 d bad z x3 x4 x5
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h596 d bad u24 u78 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad x1 z)
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h322 d bad u38 u77 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h692 d bad x1 z
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad u24 z)
  have u156 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h300 d bad x2 u83 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z u24
  have u43 : (¬ (w 10 = .C)) := fun z => h649 d bad z x5
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x5 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h708 d bad z x0 x1 x2 u77 u24 x3 x4 u75
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h700 d bad z x0 u44 u7 u43)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad u42 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h334 d bad u42 z u165
  have u166 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h338 d bad u42 u77 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u104 : (Compatible (w 1) (w 18)) := Classical.byContradiction (fun z => h92 d bad u8 u75 z)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h605 d bad u8 x0 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h398 d bad z u69 u181
  have u182 : (¬ (Compatible (w 16) (w 18))) := fun z => h546 d bad u166 z
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h248 d bad x5 u87 z)
  have u192 : (Compatible (w 19) (w 22)) := Classical.byContradiction (fun z => h441 d bad u77 u90 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h404 d bad z u75 u182
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h709 d bad z u143 u44 x0 u162 u156 u24 u43)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h102 d bad u10 z u107
  have u112 : (Compatible (w 2) (w 19)) := Classical.byContradiction (fun z => h122 d bad u10 u77 z)
  have u111 : (Compatible (w 2) (w 17)) := Classical.byContradiction (fun z => h118 d bad u10 u69 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h134 d bad z u17 u115
  have u128 : (Compatible (w 4) (w 10)) := Classical.byContradiction (fun z => h185 d bad u17 u42 z)
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h495 d bad u112 z
  have u120 : (¬ (Compatible (w 3) (w 16))) := fun z => h487 d bad u104 u111 z u128 u192
  have u15 : (¬ (w 3 = .C)) := fun z => h139 d bad z u24 u116
  have u16 : (¬ (w 3 = .G)) := fun z => h156 d bad z u67 u120
  exact h4 d bad u13 u14 u15 u16

private theorem h711 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (Compatible (w 6) (w 21)) → (w 22 = .A) → (Compatible (w 9) (w 19)) → (Compatible (w 8) (w 20)) → (w 5 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z x5
  have u6 : (¬ (w 1 = .U)) := fun z => h98 d bad z x2 u106
  have u86 : (¬ (w 21 = .U)) := fun z => h454 d bad z x2 u195
  have u5 : (¬ (w 1 = .A)) := fun z => h29 d bad z u86
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h102 d bad x0 z u107
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h130 d bad x0 x2 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h134 d bad z u17 u115
  have u123 : (¬ (Compatible (w 3) (w 21))) := fun z => h504 d bad u114 z
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h502 d bad u114 z x1 x4 x3
  have u16 : (¬ (w 3 = .G)) := fun z => h168 d bad z u87 u123
  have u15 : (¬ (w 3 = .C)) := fun z => h139 d bad z x5 u116
  exact h4 d bad u13 u14 u15 u16

private theorem h712 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .G) → (¬ (w 7 = .U)) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h633 d bad z x4
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x3 x2 u23 z)
  have u78 : (¬ (w 19 = .U)) := fun z => h695 d bad z x2 x3 x4
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h596 d bad u24 u78 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h665 d bad z u24
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z u24
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad u24 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h674 d bad z x4
  have u39 : (¬ (w 9 = .C)) := fun z => h272 d bad x0 z u149
  have u156 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h300 d bad x0 u83 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h48 d bad z u39
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z x1 u31 u32)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad u29 z)
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h322 d bad u38 u77 z)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h710 d bad z u29 x0 x2 x3 x4)
  have u6 : (¬ (w 1 = .U)) := fun z => h98 d bad z u89 u106
  have u86 : (¬ (w 21 = .U)) := fun z => h454 d bad z u89 u195
  have u5 : (¬ (w 1 = .A)) := fun z => h29 d bad z u86
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h664 d bad z u8
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h248 d bad x4 u87 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h711 d bad z u143 u89 u162 u156 u24
  have u16 : (¬ (w 3 = .G)) := fun z => h706 d bad z u10 u77 u83
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad u9 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h659 d bad u9 u16 z)
  have u132 : (Compatible (w 4) (w 22)) := Classical.byContradiction (fun z => h202 d bad u18 u89 z)
  have u100 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h76 d bad u8 u15 z)
  exact h480 d bad u100 u132

private theorem h713 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .A) → (¬ (w 1 = .U)) → (w 4 = .U) → (w 3 = .C) → (¬ (w 1 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u86 : (¬ (w 21 = .U)) := fun z => h454 d bad z x0 u195
  have u132 : (Compatible (w 4) (w 22)) := Classical.byContradiction (fun z => h202 d bad x2 x0 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h29 d bad z u86
  have u100 : (¬ (Compatible (w 1) (w 3))) := fun z => h480 d bad z u132
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 x1 x4 z)
  exact h76 d bad u8 x3 u100

private theorem h714 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .U) → (¬ (w 16 = .U)) → (w 7 = .G) → (w 8 = .A) → (w 19 = .A) → (w 18 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u65 : (¬ (w 16 = .A)) := fun z => h334 d bad x0 z u165
  have u166 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h338 d bad x0 x4 z)
  have u150 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h273 d bad x3 x0 z)
  have u182 : (¬ (Compatible (w 16) (w 18))) := fun z => h546 d bad u166 z
  have u145 : (¬ (Compatible (w 7) (w 16))) := fun z => h531 d bad z u150
  have u68 : (¬ (w 16 = .G)) := fun z => h404 d bad z x5 u182
  have u67 : (¬ (w 16 = .C)) := fun z => h256 d bad x2 z u145
  exact h17 d bad u65 x1 u67 u68

private theorem h716 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .U) → (¬ (w 10 = .G)) → (¬ (w 10 = .C)) → False := by
  intro x0 x1 x2
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u41 : (¬ (w 10 = .A)) := fun z => h333 d bad z x0 u165
  have u69 : (¬ (w 17 = .A)) := fun z => h398 d bad x0 z u181
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z x2 x1)
  exact h50 d bad u42 u69

private theorem h717 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 8 = .C)) → (¬ (w 8 = .G)) → (¬ (w 7 = .U)) → (w 19 = .A) → (w 5 = .G) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u31 : (¬ (w 7 = .C)) := fun z => h674 d bad z x5
  have u43 : (¬ (w 10 = .C)) := fun z => h649 d bad z x5
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x5 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h635 d bad z x1 x0
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h703 d bad x1 z x0 x2 x3 x4 x5)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 x2 u31 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad u32 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h636 d bad u32 z
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  have u42 : (¬ (w 10 = .U)) := fun z => h714 d bad z u66 u32 u33 x3 u75
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad u41 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h397 d bad z u70 u181
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h418 d bad u70 x3 z)
  have u153 : (Compatible (w 8) (w 17)) := Classical.byContradiction (fun z => h285 d bad u33 u70 z)
  have u141 : (¬ (Compatible (w 6) (w 16))) := fun z => h528 d bad z u186
  have u160 : (¬ (Compatible (w 9) (w 16))) := fun z => h542 d bad u153 z
  have u67 : (¬ (w 16 = .C)) := fun z => h240 d bad x5 z u141
  have u68 : (¬ (w 16 = .G)) := fun z => h315 d bad u39 z u160
  exact h17 d bad u65 u66 u67 u68

private theorem h718 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 7 = .U)) → (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h633 d bad z x3
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x2 x1 u23 z)
  have u78 : (¬ (w 19 = .U)) := fun z => h695 d bad z x1 x2 x3
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h596 d bad u24 u78 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h674 d bad z x3
  have u36 : (¬ (w 8 = .G)) := fun z => h712 d bad z x0 x1 x2 x3
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h717 d bad z u36 x0 u77 u24 x3)
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h228 d bad x3 u35 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h252 d bad z u35 u144
  have u162 : (¬ (Compatible (w 9) (w 19))) := fun z => h521 d bad u138 z
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z x0 u31 u32)
  have u38 : (¬ (w 9 = .U)) := fun z => h322 d bad z u77 u162
  exact h45 d bad u29 u38

private theorem h719 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (¬ (w 2 = .U)) → (¬ (Compatible (w 2) (w 22))) → (w 10 = .A) → (¬ (w 1 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u92 : (¬ (w 22 = .G)) := fun z => h689 d bad z x3
  have u91 : (¬ (w 22 = .C)) := fun z => h688 d bad z x3
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h571 d bad x0 x1 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad u9 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h642 d bad u9 z
  have u90 : (¬ (w 22 = .U)) := fun z => h129 d bad u9 z x2
  have u89 : (¬ (w 22 = .A)) := fun z => h713 d bad z u6 u18 x0 x4
  exact h23 d bad u89 u90 u91 u92

private theorem h720 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 1 = .G)) → (¬ (w 10 = .G)) → (¬ (w 10 = .C)) → (¬ (w 1 = .C)) → False := by
  intro x0 x1 x2 x3
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h700 d bad x0 z x1 x3 x2)
  have u6 : (¬ (w 1 = .U)) := fun z => h98 d bad z u89 u106
  have u86 : (¬ (w 21 = .U)) := fun z => h454 d bad z u89 u195
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 x3 x0)
  exact h29 d bad u5 u86

private theorem h721 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 3) (w 5)) → (Compatible (w 6) (w 21)) → (Compatible (w 16) (w 20)) → (w 10 = .A) → (¬ (w 2 = .C)) → (w 19 = .A) → (¬ (w 2 = .G)) → (¬ (w 1 = .C)) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad x3 z)
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h418 d bad u70 x5 z)
  have u112 : (¬ (Compatible (w 2) (w 19))) := fun z => h495 d bad z x0
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h503 d bad z x0 x1 x2 u186
  have u10 : (¬ (w 2 = .U)) := fun z => h122 d bad z x5 u112
  have u16 : (¬ (w 3 = .G)) := fun z => h706 d bad z u10 x5 x8
  have u15 : (¬ (w 3 = .C)) := fun z => h719 d bad z u10 u114 x3 x7
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 x4 x6)
  exact h659 d bad u9 u16 u15

private theorem h722 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 2 = .U)) → (¬ (w 3 = .C)) → (¬ (w 2 = .C)) → (w 19 = .A) → (¬ (w 2 = .G)) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u16 : (¬ (w 3 = .G)) := fun z => h706 d bad z x0 x3 x5
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z x0 x2 x4)
  exact h659 d bad u9 u16 x1

private theorem h723 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 3 = .C)) → (Compatible (w 16) (w 20)) → (Compatible (w 17) (w 19)) → (¬ (w 2 = .C)) → (w 8 = .C) → (w 7 = .U) → (w 19 = .A) → (¬ (w 2 = .G)) → (w 20 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad x5 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h722 d bad z x0 x3 x6 x7 x8)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h102 d bad u10 z u107
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h110 d bad u10 u37 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h134 d bad z u17 u115
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h177 d bad u17 x5 z)
  have u118 : (¬ (Compatible (w 3) (w 8))) := fun z => h493 d bad u109 z u126 x1 x2
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 x0 z)
  exact h148 d bad u16 x4 u118

private theorem h724 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .A) → (¬ (w 10 = .G)) → (w 7 = .U) → (w 19 = .A) → (w 5 = .G) → (w 6 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h662 d bad z x4
  have u43 : (¬ (w 10 = .C)) := fun z => h649 d bad z x5
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h720 d bad z x1 u43 u7)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h248 d bad x5 u87 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h664 d bad z u8
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z x1 u43
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad x2 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h270 d bad z u37 u149
  have u33 : (¬ (w 8 = .A)) := fun z => h250 d bad x2 z u144
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x5 z)
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h262 d bad x2 x3 z)
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u36 : (¬ (w 8 = .G)) := fun z => h292 d bad z u75 u154
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d bad u33 u34 z u36)
  have u12 : (¬ (w 2 = .G)) := fun z => h665 d bad z x4
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x4 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad x0 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h397 d bad z u70 u181
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h418 d bad u70 x3 z)
  have u141 : (¬ (Compatible (w 6) (w 16))) := fun z => h528 d bad z u186
  have u67 : (¬ (w 16 = .C)) := fun z => h240 d bad x5 z u141
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h412 d bad u68 u83 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h723 d bad z u184 u186 u11 u35 x2 x3 u12 u83)
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h139 d bad u15 x4 z)
  exact h721 d bad u116 u143 u184 x0 u11 x3 u12 u7 u83

private theorem h725 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .U) → (w 7 = .U) → False := by
  intro x0 x1
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad x1 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u158 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h305 d bad u37 x0 z)
  have u146 : (Compatible (w 7) (w 17)) := Classical.byContradiction (fun z => h258 d bad x1 u69 z)
  exact h535 d bad u146 u158

private theorem h726 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (w 10 = .G) → (w 8 = .C) → (w 7 = .U) → (w 19 = .A) → (w 5 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad x1 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h400 d bad z u71 u181
  have u67 : (¬ (w 16 = .C)) := fun z => h336 d bad x1 z u165
  have u150 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h275 d bad x2 x1 z)
  have u145 : (¬ (Compatible (w 7) (w 16))) := fun z => h531 d bad z u150
  have u65 : (¬ (w 16 = .A)) := fun z => h254 d bad x3 z u145
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h406 d bad u66 x4 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h648 d bad x1 z
  have u89 : (¬ (w 22 = .A)) := fun z => h645 d bad z x1
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x5 z)
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h344 d bad x1 u83 z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad x3 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h81 d bad x0 x3 z)
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h437 d bad x4 u86 z)
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h325 d bad u37 u86 z)
  have u157 : (¬ (Compatible (w 8) (w 22))) := fun z => h485 d bad u102 z u163 u167 u183
  have u136 : (¬ (Compatible (w 5) (w 22))) := fun z => h514 d bad z u191
  have u92 : (¬ (w 22 = .G)) := fun z => h303 d bad x2 z u157
  have u91 : (¬ (w 22 = .C)) := fun z => h220 d bad x5 z u136
  exact h23 d bad u89 u90 u91 u92

private theorem h727 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 2 = .U)) → (w 22 = .C) → (w 1 = .U) → (Compatible (w 9) (w 16)) → (Compatible (w 5) (w 17)) → (Compatible (w 6) (w 8)) → (w 19 = .A) → (¬ (w 2 = .G)) → (w 20 = .C) → (w 18 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u9 : (¬ (w 2 = .A)) := fun z => h642 d bad z x2
  have u16 : (¬ (w 3 = .G)) := fun z => h706 d bad z x0 x6 x8
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x0 z x7)
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z x0 u9
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad u11 z)
  have u129 : (Compatible (w 4) (w 18)) := Classical.byContradiction (fun z => h192 d bad u20 x9 z)
  have u121 : (¬ (Compatible (w 3) (w 19))) := fun z => h508 d bad z u129 x4 x5 x3
  have u132 : (Compatible (w 4) (w 22)) := Classical.byContradiction (fun z => h204 d bad u20 x1 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h158 d bad z x6 u121
  have u100 : (¬ (Compatible (w 1) (w 3))) := fun z => h480 d bad z u132
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  exact h74 d bad x2 u13 u100

private theorem h728 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .G) → (Compatible (w 6) (w 8)) → (w 7 = .U) → (w 19 = .A) → (w 5 = .G) → (w 18 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad x2 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h270 d bad z u37 u149
  have u33 : (¬ (w 8 = .A)) := fun z => h250 d bad x2 z u144
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h262 d bad x2 x3 z)
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u36 : (¬ (w 8 = .G)) := fun z => h292 d bad z x5 u154
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d bad u33 u34 z u36)
  have u12 : (¬ (w 2 = .G)) := fun z => h665 d bad z x4
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x4 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h336 d bad x0 z u165
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h344 d bad x0 u83 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h645 d bad z x0
  have u90 : (¬ (w 22 = .U)) := fun z => h648 d bad x0 z
  have u150 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h275 d bad u35 x0 z)
  have u134 : (Compatible (w 5) (w 17)) := Classical.byContradiction (fun z => h212 d bad x4 u71 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h400 d bad z u71 u181
  have u145 : (¬ (Compatible (w 7) (w 16))) := fun z => h531 d bad z u150
  have u65 : (¬ (w 16 = .A)) := fun z => h254 d bad x2 z u145
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h406 d bad u66 x3 z)
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h313 d bad u37 u66 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h726 d bad z x0 u35 x2 x3 x4
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h606 d bad u89 u5 u90 z)
  have u105 : (Compatible (w 1) (w 19)) := Classical.byContradiction (fun z => h94 d bad u6 x3 z)
  have u194 : (¬ (Compatible (w 20) (w 22))) := fun z => h489 d bad u105 z
  have u92 : (¬ (w 22 = .G)) := fun z => h451 d bad u83 z u194
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h23 d bad u89 u90 z u92)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h727 d bad z u91 u6 u160 u134 x1 x3 u12 u83 x5)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h102 d bad u10 z u107
  have u112 : (Compatible (w 2) (w 19)) := Classical.byContradiction (fun z => h122 d bad u10 x3 z)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h110 d bad u10 u37 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h134 d bad z u17 u115
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h177 d bad u17 x2 z)
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h495 d bad u112 z
  have u118 : (¬ (Compatible (w 3) (w 8))) := fun z => h492 d bad u109 z u126 u167 u183
  have u15 : (¬ (w 3 = .C)) := fun z => h139 d bad z x4 u116
  have u16 : (¬ (w 3 = .G)) := fun z => h148 d bad z u35 u118
  exact h4 d bad u13 u14 u15 u16

private theorem h729 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 5 = .U)) → (¬ (w 5 = .A)) → (w 6 = .G) → False := by
  intro x0 x1 x2
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h649 d bad z x2
  have u23 : (¬ (w 5 = .C)) := fun z => h633 d bad z x2
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x2 z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad x1 x0 u23 z)
  have u78 : (¬ (w 19 = .U)) := fun z => h695 d bad z x0 x1 x2
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h596 d bad u24 u78 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h718 d bad z x0 x1 x2)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad u30 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h250 d bad u30 z u144
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h262 d bad u30 u77 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h270 d bad z u37 u149
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u36 : (¬ (w 8 = .G)) := fun z => h292 d bad z u75 u154
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d bad u33 u34 z u36)
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h228 d bad x2 u35 z)
  have u42 : (¬ (w 10 = .U)) := fun z => h725 d bad z u30
  have u44 : (¬ (w 10 = .G)) := fun z => h728 d bad z u138 u30 u77 u24 u75
  have u41 : (¬ (w 10 = .A)) := fun z => h724 d bad z u44 u30 u77 u24 x2
  exact h11 d bad u41 u42 u43 u44

private theorem h730 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .U) → (w 6 = .G) → False := by
  intro x0 x1
  have u142 : (¬ (Compatible (w 6) (w 19))) := fun z => h529 d bad z
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u135 : (¬ (Compatible (w 5) (w 19))) := fun z => h513 d bad z
  have u190 : (¬ (Compatible (w 19) (w 20))) := fun z => h564 d bad z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x1 z)
  have u80 : (¬ (w 19 = .G)) := fun z => h423 d bad u75 z u187
  have u79 : (¬ (w 19 = .C)) := fun z => h244 d bad x1 z u142
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u77 : (¬ (w 19 = .A)) := fun z => h214 d bad x0 z u135
  have u78 : (¬ (w 19 = .U)) := fun z => h434 d bad z u81 u190
  exact h20 d bad u77 u78 u79 u80

private theorem h731 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .G) → False := by
  intro x0
  have u142 : (¬ (Compatible (w 6) (w 19))) := fun z => h529 d bad z
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u135 : (¬ (Compatible (w 5) (w 19))) := fun z => h513 d bad z
  have u190 : (¬ (Compatible (w 19) (w 20))) := fun z => h564 d bad z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h44 d bad x0 z)
  have u79 : (¬ (w 19 = .C)) := fun z => h244 d bad x0 z u142
  have u80 : (¬ (w 19 = .G)) := fun z => h423 d bad u75 z u187
  have u22 : (¬ (w 5 = .U)) := fun z => h730 d bad z x0
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h729 d bad u22 z x0)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad u21 z)
  have u78 : (¬ (w 19 = .U)) := fun z => h213 d bad u21 z u135
  have u77 : (¬ (w 19 = .A)) := fun z => h433 d bad z u82 u190
  exact h20 d bad u77 u78 u79 u80

private theorem h732 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .U) → (w 5 = .A) → False := by
  intro x0 x1
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x1 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad x0 z)
  have u133 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h205 d bad x1 x0 z)
  have u188 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h425 d bad u73 u82 z)
  exact h512 d bad u133 u188

private theorem h733 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .U) → (w 6 = .A) → False := by
  intro x0 x1
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad x1 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u139 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h229 d bad x1 x0 z)
  have u185 : (Compatible (w 17) (w 18)) := Classical.byContradiction (fun z => h413 d bad u69 u74 z)
  exact h524 d bad u139 u185

private theorem h739 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (¬ (w 8 = .C)) → (w 16 = .C) → (w 17 = .U) → (w 6 = .A) → (w 19 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad x0 z u144
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h324 d bad u40 x5 z)
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h316 d bad u40 x2 z)
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z u162
  have u153 : (¬ (Compatible (w 8) (w 17))) := fun z => h542 d bad z u160
  have u34 : (¬ (w 8 = .U)) := fun z => h225 d bad x4 z u138
  have u33 : (¬ (w 8 = .A)) := fun z => h285 d bad z x3 u153
  exact h9 d bad u33 u34 x1 u36

private theorem h742 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .C) → (w 16 = .A) → (w 17 = .G) → (¬ (w 7 = .U)) → False := by
  intro x0 x1 x2 x3
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h252 d bad z x0 u144
  have u40 : (¬ (w 9 = .G)) := fun z => h271 d bad x0 z u149
  have u153 : (Compatible (w 8) (w 17)) := Classical.byContradiction (fun z => h287 d bad x0 x2 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h47 d bad z u40
  have u160 : (¬ (Compatible (w 9) (w 16))) := fun z => h542 d bad u153 z
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z x3 u31 u32)
  have u38 : (¬ (w 9 = .U)) := fun z => h314 d bad z x1 u160
  exact h45 d bad u29 u38

private theorem h745 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (w 10 = .C) → False := by
  intro x0 x1
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad x1 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u146 : (Compatible (w 7) (w 17)) := Classical.byContradiction (fun z => h259 d bad x0 u72 z)
  have u158 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h308 d bad u40 x1 z)
  exact h535 d bad u146 u158

private theorem h747 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → (w 5 = .A) → False := by
  intro x0 x1
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x1 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u101 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h78 d bad x0 x1 z)
  have u193 : (Compatible (w 20) (w 21)) := Classical.byContradiction (fun z => h446 d bad u82 u85 z)
  exact h483 d bad u101 u193

private theorem h751 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .U) → (w 10 = .C) → False := by
  intro x0 x1
  have u98 : (¬ (Compatible (w 0) (w 22))) := fun z => h474 d bad z
  have u197 : (¬ (Compatible (w 22) (w 23))) := fun z => h567 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h471 d bad z x1
  have u3 : (¬ (w 0 = .C)) := fun z => h469 d bad z x1
  have u1 : (¬ (w 0 = .A)) := fun z => h65 d bad z x0 u98
  have u93 : (¬ (w 23 = .A)) := fun z => h462 d bad x0 z u197
  have u2 : (w 0 = .U) := Classical.byContradiction (fun z => h1 d bad u1 z u3 u4)
  exact h26 d bad u2 u93

private theorem h757 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (w 1 = .C) → False := by
  intro x0 x1
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad x1 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u99 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h71 d bad x1 x0 z)
  have u131 : (Compatible (w 4) (w 21)) := Classical.byContradiction (fun z => h199 d bad u19 u88 z)
  exact h477 d bad u99 u131

private theorem h758 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 2 = .U)) → (Compatible (w 16) (w 19)) → (w 7 = .C) → (¬ (w 2 = .G)) → (Compatible (w 10) (w 20)) → (w 19 = .C) → (w 5 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad x2 z u144
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x2 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z x5 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u26 : (¬ (w 6 = .U)) := fun z => h732 d bad z x6
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h324 d bad u40 x5 z)
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z u162
  have u34 : (¬ (w 8 = .U)) := fun z => h225 d bad u25 z u138
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u9 : (¬ (w 2 = .A)) := fun z => h608 d bad z x6
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x6 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z x0 u9
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z x0 u9
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x0 z x3)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad u11 z)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h111 d bad u11 u40 z)
  have u130 : (Compatible (w 4) (w 19)) := Classical.byContradiction (fun z => h196 d bad u20 x5 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h180 d bad u20 x2 z)
  have u118 : (¬ (Compatible (w 3) (w 8))) := fun z => h492 d bad u109 z u126 x4 x1
  have u122 : (¬ (Compatible (w 3) (w 20))) := fun z => h510 d bad z u130
  have u14 : (¬ (w 3 = .U)) := fun z => h146 d bad z u33 u118
  have u13 : (¬ (w 3 = .A)) := fun z => h161 d bad z u82 u122
  exact h4 d bad u13 u14 u15 u16

private theorem h765 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .U) → (¬ (w 1 = .C)) → (w 19 = .G) → (w 5 = .A) → False := by
  intro x0 x1 x2 x3
  have u136 : (Compatible (w 5) (w 22)) := Classical.byContradiction (fun z => h217 d bad x3 x0 z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h681 d bad x0 z x1)
  have u191 : (¬ (Compatible (w 19) (w 21))) := fun z => h514 d bad u136 z
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  exact h440 d bad x2 u87 u191

private theorem h769 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .G) → (Compatible (w 2) (w 22)) → (Compatible (w 3) (w 5)) → (Compatible (w 6) (w 21)) → (w 6 = .A) → (w 19 = .G) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h336 d bad x0 z u165
  have u68 : (¬ (w 16 = .G)) := fun z => h400 d bad z u71 u181
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h419 d bad u71 x5 z)
  have u141 : (¬ (Compatible (w 6) (w 16))) := fun z => h528 d bad z u186
  have u184 : (¬ (Compatible (w 16) (w 20))) := fun z => h503 d bad x1 x2 x3 z u186
  have u66 : (¬ (w 16 = .U)) := fun z => h237 d bad x4 z u141
  have u65 : (¬ (w 16 = .A)) := fun z => h409 d bad z x6 u184
  exact h17 d bad u65 u66 u67 u68

private theorem h770 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .A) → (¬ (w 7 = .G)) → (¬ (w 7 = .C)) → False := by
  intro x0 x1 x2
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u30 : (¬ (w 7 = .U)) := fun z => h250 d bad z x0 u144
  have u38 : (¬ (w 9 = .U)) := fun z => h269 d bad x0 z u149
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 x2 x1)
  exact h45 d bad u29 u38

private theorem h771 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .A) → (w 16 = .U) → (w 10 = .C) → (Compatible (w 2) (w 22)) → (Compatible (w 3) (w 5)) → (Compatible (w 6) (w 21)) → (w 19 = .G) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u148 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h265 d bad x0 x7 z)
  have u145 : (Compatible (w 7) (w 16)) := Classical.byContradiction (fun z => h253 d bad x0 x1 z)
  have u155 : (¬ (Compatible (w 8) (w 19))) := fun z => h501 d bad x3 x4 x5 u148 z
  have u150 : (¬ (Compatible (w 8) (w 10))) := fun z => h531 d bad u145 z
  have u35 : (¬ (w 8 = .C)) := fun z => h295 d bad z x6 u155
  have u36 : (¬ (w 8 = .G)) := fun z => h276 d bad z x2 u150
  exact h635 d bad x0 u36 u35

private theorem h772 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 7 = .G)) → (¬ (w 8 = .G)) → (¬ (w 8 = .C)) → (¬ (w 7 = .A)) → (¬ (w 7 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u33 : (¬ (w 8 = .A)) := fun z => h770 d bad z x0 x4
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad x3 z x4 x0)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z x2 x1)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad u30 z)
  exact h270 d bad u34 u37 u149

private theorem h773 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 8 = .G)) → (¬ (w 8 = .C)) → (¬ (w 7 = .A)) → (¬ (w 7 = .C)) → (Compatible (w 2) (w 22)) → (Compatible (w 3) (w 5)) → (Compatible (w 6) (w 21)) → (w 6 = .A) → (w 19 = .G) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h772 d bad z x0 x1 x2 x3)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad u32 z)
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h323 d bad u39 x8 z)
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z u162
  have u156 : (¬ (Compatible (w 8) (w 20))) := fun z => h502 d bad x4 x5 x6 z u162
  have u34 : (¬ (w 8 = .U)) := fun z => h225 d bad x7 z u138
  have u33 : (¬ (w 8 = .A)) := fun z => h297 d bad z x9 u156
  exact h9 d bad u33 u34 x1 x0

private theorem h774 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .U) → (w 6 = .A) → False := by
  intro x0 x1
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad x1 z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u137 : (Compatible (w 6) (w 7)) := Classical.byContradiction (fun z => h221 d bad x1 x0 z)
  have u161 : (Compatible (w 9) (w 18)) := Classical.byContradiction (fun z => h317 d bad u37 u74 z)
  exact h518 d bad u137 u161

private theorem h775 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 3) (w 5)) → (w 22 = .C) → (Compatible (w 6) (w 21)) → (¬ (w 2 = .U)) → (¬ (w 1 = .G)) → (w 19 = .G) → (w 5 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u142 : (¬ (Compatible (w 6) (w 19))) := fun z => h529 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u88 : (¬ (w 21 = .G)) := fun z => h456 d bad z x1 u195
  have u7 : (¬ (w 1 = .C)) := fun z => h31 d bad z u88
  have u26 : (¬ (w 6 = .U)) := fun z => h732 d bad z x6
  have u27 : (¬ (w 6 = .C)) := fun z => h243 d bad z x5 u142
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u30 : (¬ (w 7 = .U)) := fun z => h774 d bad z u25
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad u25 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h608 d bad z x6
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x6 z)
  have u112 : (¬ (Compatible (w 2) (w 19))) := fun z => h495 d bad z x0
  have u11 : (¬ (w 2 = .C)) := fun z => h123 d bad z x5 u112
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 x3 u11 z)
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h132 d bad u12 x1 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h769 d bad z u114 x0 x2 u25 x5 u82
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h720 d bad x4 u44 z u7)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad u43 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h335 d bad u43 z u165
  have u166 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h339 d bad u43 x5 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h745 d bad z u43
  have u67 : (¬ (w 16 = .C)) := fun z => h399 d bad z u72 u181
  have u182 : (¬ (Compatible (w 16) (w 18))) := fun z => h546 d bad u166 z
  have u65 : (¬ (w 16 = .A)) := fun z => h401 d bad z u74 u182
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u29 : (¬ (w 7 = .A)) := fun z => h771 d bad z u66 u43 u114 x0 x2 x5 u82
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 u31 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad u32 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h252 d bad u32 z u144
  have u36 : (¬ (w 8 = .G)) := fun z => h272 d bad z u39 u149
  exact h773 d bad u36 u35 u29 u31 u114 x0 x2 u25 x5 u82

private theorem h776 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .C) → (w 2 = .C) → (w 3 = .A) → (Compatible (w 19) (w 22)) → (Compatible (w 1) (w 18)) → (w 18 = .U) → (w 19 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad x1 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h335 d bad x0 z u165
  have u166 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h339 d bad x0 x6 z)
  have u128 : (Compatible (w 4) (w 10)) := Classical.byContradiction (fun z => h188 d bad u20 x0 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h399 d bad z u72 u181
  have u111 : (Compatible (w 2) (w 17)) := Classical.byContradiction (fun z => h119 d bad x1 u72 z)
  have u182 : (¬ (Compatible (w 16) (w 18))) := fun z => h546 d bad u166 z
  have u120 : (¬ (Compatible (w 3) (w 16))) := fun z => h487 d bad x4 u111 z u128 x3
  have u65 : (¬ (w 16 = .A)) := fun z => h401 d bad z x5 u182
  have u66 : (¬ (w 16 = .U)) := fun z => h153 d bad x2 z u120
  exact h17 d bad u65 u66 u67 u68

private theorem h777 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (Compatible (w 16) (w 20)) → (Compatible (w 17) (w 19)) → (w 2 = .C) → (w 3 = .A) → (w 18 = .U) → (w 19 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad x3 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad x0 z u144
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h263 d bad x0 x6 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h180 d bad u20 x0 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h111 d bad x3 u40 z)
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u33 : (¬ (w 8 = .A)) := fun z => h289 d bad z x5 u154
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  have u118 : (¬ (Compatible (w 3) (w 8))) := fun z => h493 d bad u109 z u126 x1 x2
  exact h145 d bad x4 u34 u118

private theorem h778 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .C) → (Compatible (w 1) (w 18)) → (¬ (w 2 = .U)) → (w 21 = .U) → (¬ (w 1 = .G)) → (w 19 = .G) → (w 5 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u142 : (¬ (Compatible (w 6) (w 19))) := fun z => h529 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h608 d bad z x6
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z x2 u9
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z x2 u9
  have u26 : (¬ (w 6 = .U)) := fun z => h732 d bad z x6
  have u27 : (¬ (w 6 = .C)) := fun z => h243 d bad z x5 u142
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h245 d bad u25 x3 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h774 d bad z u25
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad u25 z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x6 z)
  have u192 : (Compatible (w 19) (w 22)) := Classical.byContradiction (fun z => h444 d bad x5 x0 z)
  have u88 : (¬ (w 21 = .G)) := fun z => h456 d bad z x0 u195
  have u7 : (¬ (w 1 = .C)) := fun z => h31 d bad z u88
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h775 d bad z x0 u143 x2 x4 x5 x6
  have u14 : (¬ (w 3 = .U)) := fun z => h138 d bad z x6 u116
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u123 : (Compatible (w 3) (w 21)) := Classical.byContradiction (fun z => h165 d bad u13 x3 z)
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h504 d bad z u123
  have u12 : (¬ (w 2 = .G)) := fun z => h132 d bad z x0 u114
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x2 z u12)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad u11 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h776 d bad z u11 u13 u192 x1 u74 x5
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h720 d bad x4 z u43 u7)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad u44 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h336 d bad u44 z u165
  have u32 : (¬ (w 7 = .G)) := fun z => h636 d bad z u44
  have u110 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h115 d bad u11 u44 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h400 d bad z u71 u181
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h419 d bad u71 x5 z)
  have u141 : (¬ (Compatible (w 6) (w 16))) := fun z => h528 d bad z u186
  have u66 : (¬ (w 16 = .U)) := fun z => h237 d bad u25 z u141
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z u66 u67 u68)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h409 d bad u65 u82 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h777 d bad z u184 u186 u11 u13 u74 x5
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad u29 z)
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h314 d bad u38 u65 z)
  have u119 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h149 d bad u13 u38 z)
  have u153 : (¬ (Compatible (w 8) (w 17))) := fun z => h542 d bad z u160
  have u127 : (¬ (Compatible (w 4) (w 8))) := fun z => h494 d bad u110 u119 z u184 u186
  have u36 : (¬ (w 8 = .G)) := fun z => h288 d bad z u71 u153
  have u35 : (¬ (w 8 = .C)) := fun z => h184 d bad u20 z u127
  exact h635 d bad u29 u36 u35

private theorem h779 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .A) → (w 22 = .G) → (¬ (w 2 = .U)) → (w 21 = .U) → (w 19 = .G) → (w 5 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u9 : (¬ (w 2 = .A)) := fun z => h608 d bad z x5
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x5 z)
  have u123 : (Compatible (w 3) (w 21)) := Classical.byContradiction (fun z => h165 d bad x0 x3 z)
  have u122 : (Compatible (w 3) (w 20)) := Classical.byContradiction (fun z => h161 d bad x0 u82 z)
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h504 d bad z u123
  have u130 : (¬ (Compatible (w 4) (w 19))) := fun z => h510 d bad u122 z
  have u11 : (¬ (w 2 = .C)) := fun z => h131 d bad z x1 u114
  have u19 : (¬ (w 4 = .C)) := fun z => h195 d bad z x4 u130
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 x2 u11 z)
  exact h36 d bad u12 u19

private theorem h780 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 22 = .U)) → (¬ (w 22 = .A)) → (w 19 = .G) → (w 5 = .A) → False := by
  intro x0 x1 x2 x3
  have u142 : (¬ (Compatible (w 6) (w 19))) := fun z => h529 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h732 d bad z x3
  have u27 : (¬ (w 6 = .C)) := fun z => h243 d bad z x2 u142
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad u25 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h747 d bad z x3
  have u9 : (¬ (w 2 = .A)) := fun z => h608 d bad z x3
  have u8 : (¬ (w 1 = .G)) := fun z => h605 d bad z x1 x0
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h606 d bad x1 z x0 u6)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h29 d bad u5 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h684 d bad u5 z
  have u104 : (Compatible (w 1) (w 18)) := Classical.byContradiction (fun z => h89 d bad u5 u74 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z u10 u9
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z u10 u9
  have u91 : (¬ (w 22 = .C)) := fun z => h778 d bad z u104 u10 u86 u8 x2 x3
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d bad x1 x0 u91 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h779 d bad z u92 u10 u86 x2 x3
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h138 d bad u14 x3 z)
  have u100 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h73 d bad u5 u14 z)
  have u112 : (¬ (Compatible (w 2) (w 19))) := fun z => h495 d bad z u116
  have u132 : (¬ (Compatible (w 4) (w 22))) := fun z => h480 d bad u100 z
  have u11 : (¬ (w 2 = .C)) := fun z => h123 d bad z x2 u112
  have u19 : (¬ (w 4 = .C)) := fun z => h203 d bad z u92 u132
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  exact h36 d bad u12 u19

private theorem h781 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (¬ (w 2 = .G)) → (w 19 = .G) → (w 5 = .A) → False := by
  intro x0 x1 x2 x3
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h608 d bad z x3
  have u17 : (¬ (w 4 = .A)) := fun z => h134 d bad x0 z u115
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h138 d bad x0 x3 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h34 d bad z u17
  have u112 : (¬ (Compatible (w 2) (w 19))) := fun z => h495 d bad z u116
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z x1)
  exact h123 d bad u11 x2 u112

private theorem h782 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (w 3 = .A) → (w 2 = .C) → (Compatible (w 10) (w 20)) → (w 10 = .A) → (¬ (w 16 = .U)) → (w 18 = .U) → (w 19 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad x2 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad x4 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h397 d bad z u70 u181
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad x0 z u144
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h263 d bad x0 x7 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h180 d bad u20 x0 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h111 d bad x2 u40 z)
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u33 : (¬ (w 8 = .A)) := fun z => h289 d bad z x6 u154
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  have u150 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h274 d bad u34 x4 z)
  have u118 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h145 d bad x1 u34 z)
  have u145 : (¬ (Compatible (w 7) (w 16))) := fun z => h531 d bad z u150
  have u183 : (¬ (Compatible (w 16) (w 19))) := fun z => h492 d bad u109 u118 u126 x3 z
  have u68 : (¬ (w 16 = .G)) := fun z => h255 d bad x0 z u145
  have u67 : (¬ (w 16 = .C)) := fun z => h407 d bad z x7 u183
  exact h17 d bad u65 x5 u67 u68

private theorem h783 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (Compatible (w 10) (w 20)) → (w 1 = .C) → (w 22 = .U) → (w 6 = .A) → (w 19 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h648 d bad z x3
  have u42 : (¬ (w 10 = .U)) := fun z => h733 d bad z x4
  have u43 : (¬ (w 10 = .C)) := fun z => h751 d bad x3 z
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad u41 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h397 d bad z u70 u181
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad x2 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h252 d bad x0 z u144
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h83 d bad x2 x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h272 d bad z u39 u149
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h323 d bad u39 x5 z)
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h327 d bad u39 u88 z)
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z u162
  have u34 : (¬ (w 8 = .U)) := fun z => h225 d bad x4 z u138
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u157 : (Compatible (w 8) (w 22)) := Classical.byContradiction (fun z => h301 d bad u33 x3 z)
  have u153 : (Compatible (w 8) (w 17)) := Classical.byContradiction (fun z => h285 d bad u33 u70 z)
  have u183 : (¬ (Compatible (w 16) (w 19))) := fun z => h485 d bad u102 u157 u163 x1 z
  have u160 : (¬ (Compatible (w 9) (w 16))) := fun z => h542 d bad u153 z
  have u67 : (¬ (w 16 = .C)) := fun z => h407 d bad z x5 u183
  have u68 : (¬ (w 16 = .G)) := fun z => h315 d bad u39 z u160
  exact h17 d bad u65 u66 u67 u68

private theorem h784 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 2 = .U)) → (w 7 = .C) → (¬ (w 3 = .U)) → (Compatible (w 10) (w 20)) → (¬ (w 2 = .G)) → (w 10 = .A) → (¬ (w 16 = .U)) → (w 18 = .U) → (w 19 = .G) → (¬ (w 2 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z x0 x9
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z x0 x9
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad x9 x0 z x4)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x2 u15 u16)
  exact h782 d bad x1 u13 u11 x3 x5 x6 x7 x8

private theorem h785 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .U) → (w 19 = .G) → (w 5 = .A) → False := by
  intro x0 x1 x2
  have u142 : (¬ (Compatible (w 6) (w 19))) := fun z => h529 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h732 d bad z x2
  have u27 : (¬ (w 6 = .C)) := fun z => h243 d bad z x1 u142
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u30 : (¬ (w 7 = .U)) := fun z => h774 d bad z u25
  have u42 : (¬ (w 10 = .U)) := fun z => h733 d bad z u25
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad u25 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h608 d bad z x2
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x2 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h648 d bad z x0
  have u43 : (¬ (w 10 = .C)) := fun z => h751 d bad x0 z
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h765 d bad x0 z x1 x2)
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u12 : (¬ (w 2 = .G)) := fun z => h757 d bad z u7
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad u41 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h692 d bad z u41
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h341 d bad u41 u82 z)
  have u134 : (Compatible (w 5) (w 17)) := Classical.byContradiction (fun z => h209 d bad x2 u70 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h397 d bad z u70 u181
  have u14 : (¬ (w 3 = .U)) := fun z => h781 d bad z u12 x1 x2
  have u32 : (¬ (w 7 = .G)) := fun z => h783 d bad z u167 u7 x0 u25 x1
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad u31 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad u31 z u144
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h263 d bad u31 x1 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u33 : (¬ (w 8 = .A)) := fun z => h289 d bad z u74 u154
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h225 d bad u25 u34 z)
  have u150 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h274 d bad u34 u41 z)
  have u145 : (¬ (Compatible (w 7) (w 16))) := fun z => h531 d bad z u150
  have u68 : (¬ (w 16 = .G)) := fun z => h255 d bad u31 z u145
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h316 d bad u40 u67 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h784 d bad z u31 u14 u167 u12 u41 u66 u74 x1 u9)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h102 d bad u10 z u107
  have u129 : (Compatible (w 4) (w 18)) := Classical.byContradiction (fun z => h189 d bad u17 u74 z)
  have u132 : (Compatible (w 4) (w 22)) := Classical.byContradiction (fun z => h201 d bad u17 x0 z)
  have u121 : (¬ (Compatible (w 3) (w 19))) := fun z => h508 d bad z u129 u134 u138 u160
  have u100 : (¬ (Compatible (w 1) (w 3))) := fun z => h480 d bad z u132
  have u15 : (¬ (w 3 = .C)) := fun z => h159 d bad z x1 u121
  have u16 : (¬ (w 3 = .G)) := fun z => h75 d bad u7 z u100
  exact h4 d bad u13 u14 u15 u16

private theorem h786 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (Compatible (w 10) (w 20)) → (w 10 = .A) → (w 1 = .G) → (w 22 = .A) → (w 18 = .U) → (w 19 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u197 : (¬ (Compatible (w 22) (w 23))) := fun z => h567 d bad z
  have u98 : (¬ (Compatible (w 0) (w 22))) := fun z => h474 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad x2 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h397 d bad z u70 u181
  have u44 : (¬ (w 10 = .G)) := fun z => h645 d bad x4 z
  have u2 : (¬ (w 0 = .U)) := fun z => h66 d bad z x4 u98
  have u94 : (¬ (w 23 = .U)) := fun z => h461 d bad x4 z u197
  have u1 : (¬ (w 0 = .A)) := fun z => h25 d bad z u94
  have u3 : (¬ (w 0 = .C)) := fun z => h655 d bad z x3
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h471 d bad u4 z
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad x3 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad x0 z u144
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h263 d bad x0 x6 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h84 d bad x3 x0 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h328 d bad u40 u87 z)
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u33 : (¬ (w 8 = .A)) := fun z => h289 d bad z x5 u154
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  have u150 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h274 d bad u34 x2 z)
  have u157 : (Compatible (w 8) (w 22)) := Classical.byContradiction (fun z => h302 d bad u34 x4 z)
  have u145 : (¬ (Compatible (w 7) (w 16))) := fun z => h531 d bad z u150
  have u183 : (¬ (Compatible (w 16) (w 19))) := fun z => h485 d bad u102 u157 u163 x1 z
  have u68 : (¬ (w 16 = .G)) := fun z => h255 d bad x0 z u145
  have u67 : (¬ (w 16 = .C)) := fun z => h407 d bad z x6 u183
  exact h17 d bad u65 u66 u67 u68

private theorem h787 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (¬ (w 3 = .U)) → (w 8 = .A) → (Compatible (w 1) (w 9)) → (w 7 = .G) → (Compatible (w 19) (w 21)) → (w 21 = .C) → (Compatible (w 18) (w 22)) → (w 22 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u13 : (¬ (w 3 = .A)) := fun z => h102 d bad x0 z u107
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h130 d bad x0 x8 z)
  have u108 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h106 d bad x0 x2 z)
  have u123 : (¬ (Compatible (w 3) (w 21))) := fun z => h504 d bad u114 z
  have u117 : (¬ (Compatible (w 3) (w 7))) := fun z => h486 d bad x3 u108 z x7 x5
  have u16 : (¬ (w 3 = .G)) := fun z => h168 d bad z x6 u123
  have u15 : (¬ (w 3 = .C)) := fun z => h143 d bad z x4 u117
  exact h4 d bad u13 x1 u15 u16

private theorem h788 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 3 = .U)) → (w 19 = .G) → (w 5 = .A) → False := by
  intro x0 x1 x2
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u197 : (¬ (Compatible (w 22) (w 23))) := fun z => h567 d bad z
  have u98 : (¬ (Compatible (w 0) (w 22))) := fun z => h474 d bad z
  have u142 : (¬ (Compatible (w 6) (w 19))) := fun z => h529 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h732 d bad z x2
  have u27 : (¬ (w 6 = .C)) := fun z => h243 d bad z x1 u142
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u30 : (¬ (w 7 = .U)) := fun z => h774 d bad z u25
  have u90 : (¬ (w 22 = .U)) := fun z => h785 d bad z x1 x2
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h780 d bad u90 z x1 x2)
  have u44 : (¬ (w 10 = .G)) := fun z => h645 d bad u89 z
  have u42 : (¬ (w 10 = .U)) := fun z => h733 d bad z u25
  have u2 : (¬ (w 0 = .U)) := fun z => h66 d bad z u89 u98
  have u94 : (¬ (w 23 = .U)) := fun z => h461 d bad u89 z u197
  have u1 : (¬ (w 0 = .A)) := fun z => h25 d bad z u94
  have u86 : (¬ (w 21 = .U)) := fun z => h454 d bad z u89 u195
  have u5 : (¬ (w 1 = .A)) := fun z => h29 d bad z u86
  have u6 : (¬ (w 1 = .U)) := fun z => h747 d bad z x2
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x2 z)
  have u194 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h450 d bad u82 u89 z)
  have u105 : (¬ (Compatible (w 1) (w 19))) := fun z => h489 d bad z u194
  have u7 : (¬ (w 1 = .C)) := fun z => h95 d bad z x1 u105
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h655 d bad z u8
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h471 d bad u4 z
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u29 : (¬ (w 7 = .A)) := fun z => h692 d bad z u41
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad u25 z)
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h341 d bad u41 u82 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h786 d bad z u167 u41 u8 u89 u74 x1
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 u31 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h252 d bad u32 z u144
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad u32 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h272 d bad z u39 u149
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h323 d bad u39 x1 z)
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z u162
  have u34 : (¬ (w 8 = .U)) := fun z => h225 d bad u25 z u138
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u103 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h88 d bad u8 u39 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h440 d bad x1 u87 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h664 d bad z u8
  have u189 : (Compatible (w 18) (w 22)) := Classical.byContradiction (fun z => h430 d bad u74 u89 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h608 d bad z x2
  have u10 : (¬ (w 2 = .U)) := fun z => h787 d bad z x0 u33 u103 u32 u191 u87 u189 u89
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z u10 u9
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z u10 u9
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x0 u15 u16)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad u12 z)
  have u122 : (Compatible (w 3) (w 20)) := Classical.byContradiction (fun z => h161 d bad u13 u82 z)
  have u130 : (Compatible (w 4) (w 19)) := Classical.byContradiction (fun z => h195 d bad u19 x1 z)
  exact h510 d bad u122 u130

private theorem h789 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .G) → (w 5 = .A) → False := by
  intro x0 x1
  have u142 : (¬ (Compatible (w 6) (w 19))) := fun z => h529 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u98 : (¬ (Compatible (w 0) (w 22))) := fun z => h474 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u197 : (¬ (Compatible (w 22) (w 23))) := fun z => h567 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u6 : (¬ (w 1 = .U)) := fun z => h747 d bad z x1
  have u26 : (¬ (w 6 = .U)) := fun z => h732 d bad z x1
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x1 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h243 d bad z x0 u142
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad u25 z)
  have u42 : (¬ (w 10 = .U)) := fun z => h733 d bad z u25
  have u30 : (¬ (w 7 = .U)) := fun z => h774 d bad z u25
  have u90 : (¬ (w 22 = .U)) := fun z => h785 d bad z x0 x1
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h780 d bad u90 z x0 x1)
  have u2 : (¬ (w 0 = .U)) := fun z => h66 d bad z u89 u98
  have u86 : (¬ (w 21 = .U)) := fun z => h454 d bad z u89 u195
  have u94 : (¬ (w 23 = .U)) := fun z => h461 d bad u89 z u197
  have u44 : (¬ (w 10 = .G)) := fun z => h645 d bad u89 z
  have u194 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h450 d bad u82 u89 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h29 d bad z u86
  have u1 : (¬ (w 0 = .A)) := fun z => h25 d bad z u94
  have u105 : (¬ (Compatible (w 1) (w 19))) := fun z => h489 d bad z u194
  have u7 : (¬ (w 1 = .C)) := fun z => h95 d bad z x0 u105
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h655 d bad z u8
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h471 d bad u4 z
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad u41 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h692 d bad z u41
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h341 d bad u41 u82 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h397 d bad z u70 u181
  have u31 : (¬ (w 7 = .C)) := fun z => h786 d bad z u167 u41 u8 u89 u74 x0
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 u31 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad u32 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h252 d bad u32 z u144
  have u36 : (¬ (w 8 = .G)) := fun z => h272 d bad z u39 u149
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h323 d bad u39 x0 z)
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z u162
  have u34 : (¬ (w 8 = .U)) := fun z => h225 d bad u25 z u138
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u153 : (Compatible (w 8) (w 17)) := Classical.byContradiction (fun z => h285 d bad u33 u70 z)
  have u160 : (¬ (Compatible (w 9) (w 16))) := fun z => h542 d bad u153 z
  have u68 : (¬ (w 16 = .G)) := fun z => h315 d bad u39 z u160
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h407 d bad u67 x0 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h788 d bad z x0 x1)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h781 d bad u14 z x0 x1)
  have u118 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h146 d bad u14 u33 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad u12 z)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h112 d bad u12 u39 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h179 d bad u19 u32 z)
  exact h492 d bad u109 u118 u126 u167 u183

private theorem h790 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .A) → (¬ (w 16 = .G)) → (¬ (w 16 = .U)) → (w 8 = .U) → (w 7 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad x0 z)
  have u150 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h274 d bad x3 x0 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h397 d bad z u70 u181
  have u145 : (¬ (Compatible (w 7) (w 16))) := fun z => h531 d bad z u150
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 x2 z x1)
  exact h256 d bad x4 u67 u145

private theorem h791 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .C) → (w 22 = .A) → False := by
  intro x0 x1
  have u98 : (¬ (Compatible (w 0) (w 22))) := fun z => h474 d bad z
  have u197 : (¬ (Compatible (w 22) (w 23))) := fun z => h567 d bad z
  have u94 : (¬ (w 23 = .U)) := fun z => h461 d bad x1 z u197
  have u1 : (¬ (w 0 = .A)) := fun z => h25 d bad z u94
  have u2 : (¬ (w 0 = .U)) := fun z => h66 d bad z x1 u98
  have u3 : (¬ (w 0 = .C)) := fun z => h469 d bad z x0
  have u4 : (¬ (w 0 = .G)) := fun z => h471 d bad z x0
  exact h1 d bad u1 u2 u3 u4

private theorem h792 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .A) → (w 8 = .U) → (w 7 = .G) → (¬ (w 10 = .U)) → (w 19 = .C) → (¬ (w 1 = .U)) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h636 d bad x2 z
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad x2 z)
  have u86 : (¬ (w 21 = .U)) := fun z => h454 d bad z x0 u195
  have u194 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h450 d bad x6 x0 z)
  have u157 : (Compatible (w 8) (w 22)) := Classical.byContradiction (fun z => h302 d bad x1 x0 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h29 d bad z u86
  have u105 : (¬ (Compatible (w 1) (w 19))) := fun z => h489 d bad z u194
  have u8 : (¬ (w 1 = .G)) := fun z => h96 d bad z x4 u105
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 x5 z u8)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad u7 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h83 d bad u7 x2 z)
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h327 d bad u39 u88 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h791 d bad z x0
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z x3 u43 u44)
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h341 d bad u41 x6 z)
  have u183 : (¬ (Compatible (w 16) (w 19))) := fun z => h485 d bad u102 u157 u163 u167 z
  have u68 : (¬ (w 16 = .G)) := fun z => h408 d bad z x4 u183
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  exact h790 d bad u41 u68 u66 x1 x2

private theorem h793 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (¬ (w 2 = .C)) → (w 19 = .C) → (w 5 = .A) → False := by
  intro x0 x1 x2 x3
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h608 d bad z x3
  have u17 : (¬ (w 4 = .A)) := fun z => h134 d bad x0 z u115
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h138 d bad x0 x3 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h34 d bad z u17
  have u112 : (¬ (Compatible (w 2) (w 19))) := fun z => h495 d bad z u116
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 x1 z)
  exact h124 d bad u12 x2 u112

private theorem h794 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (¬ (w 3 = .U)) → (Compatible (w 16) (w 19)) → (Compatible (w 10) (w 20)) → (w 8 = .U) → (w 7 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad x5 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h104 d bad x0 z u107
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h112 d bad x0 u39 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h136 d bad z u19 u115
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h179 d bad u19 x5 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x1 u15 u16)
  have u118 : (¬ (Compatible (w 3) (w 8))) := fun z => h492 d bad u109 z u126 x3 x2
  exact h145 d bad u13 x4 u118

private theorem h795 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .A) → (w 7 = .G) → (w 19 = .C) → (w 5 = .A) → False := by
  intro x0 x1 x2 x3
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x3 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h747 d bad z x3
  have u26 : (¬ (w 6 = .U)) := fun z => h732 d bad z x3
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z x2 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u42 : (¬ (w 10 = .U)) := fun z => h733 d bad z u25
  have u35 : (¬ (w 8 = .C)) := fun z => h252 d bad x1 z u144
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad x1 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h272 d bad z u39 u149
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad u25 z)
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h264 d bad x1 x2 z)
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u33 : (¬ (w 8 = .A)) := fun z => h289 d bad z u74 u154
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  have u89 : (¬ (w 22 = .A)) := fun z => h792 d bad z u34 x1 u42 x2 u6 u82
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h225 d bad u25 u34 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h608 d bad z x3
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad x0 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h333 d bad x0 z u165
  have u91 : (¬ (w 22 = .C)) := fun z => h688 d bad z x0
  have u92 : (¬ (w 22 = .G)) := fun z => h689 d bad z x0
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h341 d bad x0 u82 z)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h790 d bad x0 z u66 u34 x1)
  have u134 : (Compatible (w 5) (w 17)) := Classical.byContradiction (fun z => h209 d bad x3 u70 z)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d bad u89 z u91 u92)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h408 d bad u68 x2 z)
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h315 d bad u39 u68 z)
  have u136 : (Compatible (w 5) (w 22)) := Classical.byContradiction (fun z => h217 d bad x3 u90 z)
  have u191 : (¬ (Compatible (w 19) (w 21))) := fun z => h514 d bad u136 z
  have u88 : (¬ (w 21 = .G)) := fun z => h439 d bad x2 z u191
  have u7 : (¬ (w 1 = .C)) := fun z => h31 d bad z u88
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h681 d bad u90 z u7)
  have u11 : (¬ (w 2 = .C)) := fun z => h664 d bad z u8
  have u14 : (¬ (w 3 = .U)) := fun z => h793 d bad z u11 x2 x3
  have u12 : (¬ (w 2 = .G)) := fun z => h794 d bad z u14 u183 u167 u34 x1
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h102 d bad u10 z u107
  have u129 : (Compatible (w 4) (w 18)) := Classical.byContradiction (fun z => h189 d bad u17 u74 z)
  have u132 : (Compatible (w 4) (w 22)) := Classical.byContradiction (fun z => h201 d bad u17 u90 z)
  have u121 : (¬ (Compatible (w 3) (w 19))) := fun z => h508 d bad z u129 u134 u138 u160
  have u100 : (¬ (Compatible (w 1) (w 3))) := fun z => h480 d bad z u132
  have u16 : (¬ (w 3 = .G)) := fun z => h160 d bad z x2 u121
  have u15 : (¬ (w 3 = .C)) := fun z => h76 d bad u8 z u100
  exact h4 d bad u13 u14 u15 u16

private theorem h796 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .A) → (Compatible (w 16) (w 20)) → (¬ (w 2 = .U)) → (Compatible (w 17) (w 19)) → (w 8 = .U) → (w 7 = .G) → (w 19 = .C) → (¬ (w 2 = .A)) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad x5 z)
  have u122 : (Compatible (w 3) (w 20)) := Classical.byContradiction (fun z => h161 d bad x0 x8 z)
  have u118 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h145 d bad x0 x4 z)
  have u130 : (¬ (Compatible (w 4) (w 19))) := fun z => h510 d bad u122 z
  have u20 : (¬ (w 4 = .G)) := fun z => h196 d bad z x6 u130
  have u11 : (¬ (w 2 = .C)) := fun z => h35 d bad z u20
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x7 x2 u11 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad u12 z)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h112 d bad u12 u39 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h179 d bad u19 x5 z)
  exact h493 d bad u109 u118 u126 x1 x3

private theorem h797 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (w 19 = .C) → (w 5 = .A) → False := by
  intro x0 x1 x2
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h732 d bad z x2
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z x1 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u42 : (¬ (w 10 = .U)) := fun z => h733 d bad z u25
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad u25 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h747 d bad z x2
  have u9 : (¬ (w 2 = .A)) := fun z => h608 d bad z x2
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x2 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h252 d bad x0 z u144
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h264 d bad x0 x1 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h636 d bad x0 z
  have u36 : (¬ (w 8 = .G)) := fun z => h272 d bad z u39 u149
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u33 : (¬ (w 8 = .A)) := fun z => h289 d bad z u74 u154
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  have u89 : (¬ (w 22 = .A)) := fun z => h792 d bad z u34 x0 u42 x1 u6 u82
  have u41 : (¬ (w 10 = .A)) := fun z => h795 d bad z x0 x1 x2
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad u43 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h335 d bad u43 z u165
  have u90 : (¬ (w 22 = .U)) := fun z => h751 d bad z u43
  have u67 : (¬ (w 16 = .C)) := fun z => h399 d bad z u72 u181
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h420 d bad u72 x1 z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h606 d bad u89 z u90 u6)
  have u141 : (¬ (Compatible (w 6) (w 16))) := fun z => h528 d bad z u186
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h29 d bad u5 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h684 d bad u5 z
  have u66 : (¬ (w 16 = .U)) := fun z => h237 d bad u25 z u141
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h245 d bad u25 u86 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z u10 u9
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z u10 u9
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z u66 u67 u68)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h409 d bad u65 u82 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h796 d bad z u184 u10 u186 u34 x0 x1 u9 u82
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h138 d bad u14 x2 z)
  have u100 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h73 d bad u5 u14 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h793 d bad u14 z x1 x2)
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h503 d bad z u116 u143 u184 u186
  have u132 : (¬ (Compatible (w 4) (w 22))) := fun z => h480 d bad u100 z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad u11 z)
  have u92 : (¬ (w 22 = .G)) := fun z => h131 d bad u11 z u114
  have u91 : (¬ (w 22 = .C)) := fun z => h204 d bad u20 z u132
  exact h23 d bad u89 u90 u91 u92

private theorem h798 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .U) → (¬ (w 7 = .G)) → (w 6 = .A) → (w 19 = .C) → False := by
  intro x0 x1 x2 x3
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u30 : (¬ (w 7 = .U)) := fun z => h774 d bad z x2
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h225 d bad x2 x0 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h249 d bad z x0 u144
  have u162 : (¬ (Compatible (w 9) (w 19))) := fun z => h521 d bad u138 z
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z x1)
  have u40 : (¬ (w 9 = .G)) := fun z => h324 d bad z x3 u162
  exact h47 d bad u31 u40

private theorem h799 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .A) → (w 8 = .C) → (¬ (w 10 = .A)) → (¬ (w 7 = .U)) → (¬ (w 10 = .U)) → (w 18 = .U) → (w 19 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u182 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h401 d bad x0 x5 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h742 d bad x1 x0 z x3
  have u166 : (¬ (Compatible (w 10) (w 19))) := fun z => h546 d bad z u182
  have u43 : (¬ (w 10 = .C)) := fun z => h51 d bad z u72
  have u44 : (¬ (w 10 = .G)) := fun z => h340 d bad z x6 u166
  exact h11 d bad x2 x4 u43 u44

private theorem h802 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .C) → (¬ (w 16 = .A)) → (w 6 = .A) → (w 19 = .C) → False := by
  intro x0 x1 x2 x3
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h335 d bad x0 z u165
  have u67 : (¬ (w 16 = .C)) := fun z => h399 d bad z u72 u181
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h420 d bad u72 x3 z)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad x1 z u67 u68)
  have u141 : (¬ (Compatible (w 6) (w 16))) := fun z => h528 d bad z u186
  exact h237 d bad x2 u66 u141

private theorem h803 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .C) → (w 7 = .A) → (w 6 = .A) → (w 19 = .C) → False := by
  intro x0 x1 x2 x3
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u41 : (¬ (w 10 = .A)) := fun z => h692 d bad x1 z
  have u30 : (¬ (w 7 = .U)) := fun z => h774 d bad z x2
  have u42 : (¬ (w 10 = .U)) := fun z => h733 d bad z x2
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad x2 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h799 d bad z x0 u41 u30 u42 u74 x3
  have u43 : (¬ (w 10 = .C)) := fun z => h802 d bad z u65 x2 x3
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad u41 u42 u43 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad u44 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h336 d bad u44 z u165
  have u150 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h275 d bad x0 u44 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h400 d bad z u71 u181
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u145 : (¬ (Compatible (w 7) (w 16))) := fun z => h531 d bad z u150
  exact h253 d bad x1 u66 u145

private theorem h804 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .G) → (w 2 = .C) → (Compatible (w 3) (w 5)) → (w 3 = .U) → (Compatible (w 8) (w 19)) → (Compatible (w 7) (w 20)) → (w 6 = .A) → (¬ (w 1 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad x1 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h645 d bad z x0
  have u90 : (¬ (w 22 = .U)) := fun z => h648 d bad x0 z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h606 d bad u89 z u90 x7)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h29 d bad u5 z)
  have u100 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h73 d bad u5 x3 z)
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h245 d bad x6 u86 z)
  have u132 : (¬ (Compatible (w 4) (w 22))) := fun z => h480 d bad u100 z
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h501 d bad z x2 u143 x5 x4
  have u91 : (¬ (w 22 = .C)) := fun z => h204 d bad u20 z u132
  have u92 : (¬ (w 22 = .G)) := fun z => h131 d bad x1 z u114
  exact h23 d bad u89 u90 u91 u92

private theorem h805 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (¬ (w 7 = .C)) → (w 19 = .C) → (w 5 = .A) → False := by
  intro x0 x1 x2 x3
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h732 d bad z x3
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z x2 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u32 : (¬ (w 7 = .G)) := fun z => h797 d bad z x2 x3
  have u34 : (¬ (w 8 = .U)) := fun z => h798 d bad z u32 u25 x2
  have u33 : (¬ (w 8 = .A)) := fun z => h770 d bad z u32 x1
  have u30 : (¬ (w 7 = .U)) := fun z => h774 d bad z u25
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 x1 u32)
  have u35 : (¬ (w 8 = .C)) := fun z => h803 d bad z u29 u25 x2
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d bad u33 u34 u35 z)
  have u155 : (Compatible (w 8) (w 19)) := Classical.byContradiction (fun z => h296 d bad u36 x2 z)
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x3 z)
  have u148 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h265 d bad u29 u82 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h692 d bad u29 z
  have u42 : (¬ (w 10 = .U)) := fun z => h733 d bad z u25
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad u25 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h747 d bad z x3
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h138 d bad x0 x3 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h793 d bad x0 z x2 x3)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad u11 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h804 d bad z u11 u116 x0 u155 u148 u25 u6
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad u43 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h751 d bad z u43
  have u89 : (¬ (w 22 = .A)) := fun z => h791 d bad u43 z
  have u128 : (Compatible (w 4) (w 10)) := Classical.byContradiction (fun z => h188 d bad u20 u43 z)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h802 d bad u43 z u25 x2)
  have u111 : (Compatible (w 2) (w 17)) := Classical.byContradiction (fun z => h119 d bad u11 u72 z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h606 d bad u89 z u90 u6)
  have u120 : (Compatible (w 3) (w 16)) := Classical.byContradiction (fun z => h154 d bad x0 u65 z)
  have u104 : (Compatible (w 1) (w 18)) := Classical.byContradiction (fun z => h89 d bad u5 u74 z)
  have u100 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h73 d bad u5 x0 z)
  have u192 : (¬ (Compatible (w 19) (w 22))) := fun z => h487 d bad u104 u111 u120 u128 z
  have u132 : (¬ (Compatible (w 4) (w 22))) := fun z => h480 d bad u100 z
  have u92 : (¬ (w 22 = .G)) := fun z => h443 d bad x2 z u192
  have u91 : (¬ (w 22 = .C)) := fun z => h204 d bad u20 z u132
  exact h23 d bad u89 u90 u91 u92

private theorem h806 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .C) → (¬ (w 3 = .U)) → (w 8 = .G) → (w 9 = .U) → (w 6 = .A) → (w 19 = .C) → (¬ (w 1 = .U)) → (¬ (w 2 = .A)) → (w 20 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h751 d bad z x0
  have u89 : (¬ (w 22 = .A)) := fun z => h791 d bad x0 z
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h802 d bad x0 z x4 x5)
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h420 d bad u72 x5 z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h606 d bad u89 z u90 x6)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h409 d bad u65 x8 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h684 d bad u5 z
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z u10 x7
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z u10 x7
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x1 u15 u16)
  have u122 : (Compatible (w 3) (w 20)) := Classical.byContradiction (fun z => h161 d bad u13 x8 z)
  have u119 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h149 d bad u13 x3 z)
  have u130 : (¬ (Compatible (w 4) (w 19))) := fun z => h510 d bad u122 z
  have u20 : (¬ (w 4 = .G)) := fun z => h196 d bad z x5 u130
  have u11 : (¬ (w 2 = .C)) := fun z => h35 d bad z u20
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x7 u10 u11 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad u12 z)
  have u110 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h116 d bad u12 x0 z)
  have u127 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h183 d bad u19 x2 z)
  exact h494 d bad u110 u119 u127 u184 u186

private theorem h807 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 7 = .C)) → (w 19 = .C) → (w 5 = .A) → False := by
  intro x0 x1 x2
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h732 d bad z x2
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z x1 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u32 : (¬ (w 7 = .G)) := fun z => h797 d bad z x1 x2
  have u34 : (¬ (w 8 = .U)) := fun z => h798 d bad z u32 u25 x1
  have u30 : (¬ (w 7 = .U)) := fun z => h774 d bad z u25
  have u42 : (¬ (w 10 = .U)) := fun z => h733 d bad z u25
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad u25 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h747 d bad z x2
  have u9 : (¬ (w 2 = .A)) := fun z => h608 d bad z x2
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x2 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 x0 u32)
  have u33 : (¬ (w 8 = .A)) := fun z => h770 d bad z u32 x0
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad u29 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h692 d bad u29 z
  have u35 : (¬ (w 8 = .C)) := fun z => h803 d bad z u29 u25 x1
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d bad u33 u34 u35 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h805 d bad z x0 x1 x2
  have u43 : (¬ (w 10 = .C)) := fun z => h806 d bad z u14 u36 u38 u25 x1 u6 u9 u82
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad u41 u42 u43 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad u44 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h336 d bad u44 z u165
  have u166 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h340 d bad u44 x1 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h645 d bad z u44
  have u90 : (¬ (w 22 = .U)) := fun z => h648 d bad u44 z
  have u68 : (¬ (w 16 = .G)) := fun z => h400 d bad z u71 u181
  have u182 : (¬ (Compatible (w 16) (w 18))) := fun z => h546 d bad u166 z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h606 d bad u89 z u90 u6)
  have u65 : (¬ (w 16 = .A)) := fun z => h401 d bad z u74 u182
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h29 d bad u5 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h684 d bad u5 z
  have u104 : (Compatible (w 1) (w 18)) := Classical.byContradiction (fun z => h89 d bad u5 u74 z)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z u10 u9
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z u10 u9
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u122 : (Compatible (w 3) (w 20)) := Classical.byContradiction (fun z => h161 d bad u13 u82 z)
  have u123 : (Compatible (w 3) (w 21)) := Classical.byContradiction (fun z => h165 d bad u13 u86 z)
  have u120 : (Compatible (w 3) (w 16)) := Classical.byContradiction (fun z => h153 d bad u13 u66 z)
  have u130 : (¬ (Compatible (w 4) (w 19))) := fun z => h510 d bad u122 z
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h504 d bad z u123
  have u20 : (¬ (w 4 = .G)) := fun z => h196 d bad z x1 u130
  have u11 : (¬ (w 2 = .C)) := fun z => h35 d bad z u20
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad u12 z)
  have u91 : (¬ (w 22 = .C)) := fun z => h132 d bad u12 z u114
  have u111 : (Compatible (w 2) (w 17)) := Classical.byContradiction (fun z => h120 d bad u12 u71 z)
  have u128 : (Compatible (w 4) (w 10)) := Classical.byContradiction (fun z => h187 d bad u19 u44 z)
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d bad u89 u90 u91 z)
  have u192 : (¬ (Compatible (w 19) (w 22))) := fun z => h487 d bad u104 u111 u120 u128 z
  exact h443 d bad x1 u92 u192

private theorem h808 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (¬ (w 2 = .C)) → (¬ (w 3 = .U)) → (¬ (w 10 = .C)) → (w 18 = .U) → (w 19 = .C) → (¬ (w 2 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h97 d bad x0 z u106
  have u10 : (¬ (w 2 = .U)) := fun z => h684 d bad x0 z
  have u104 : (Compatible (w 1) (w 18)) := Classical.byContradiction (fun z => h89 d bad x0 x4 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h454 d bad u86 z u195
  have u8 : (¬ (w 1 = .G)) := fun z => h605 d bad z u89 u90
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z u10 x6
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z u10 x6
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x6 u10 x1 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x2 u15 u16)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad u12 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h757 d bad u12 z
  have u123 : (Compatible (w 3) (w 21)) := Classical.byContradiction (fun z => h165 d bad u13 u86 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h720 d bad u8 z x3 u7)
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h504 d bad z u123
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad u44 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h336 d bad u44 z u165
  have u166 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h340 d bad u44 x5 z)
  have u128 : (Compatible (w 4) (w 10)) := Classical.byContradiction (fun z => h187 d bad u19 u44 z)
  have u91 : (¬ (w 22 = .C)) := fun z => h132 d bad u12 z u114
  have u68 : (¬ (w 16 = .G)) := fun z => h400 d bad z u71 u181
  have u111 : (Compatible (w 2) (w 17)) := Classical.byContradiction (fun z => h120 d bad u12 u71 z)
  have u182 : (¬ (Compatible (w 16) (w 18))) := fun z => h546 d bad u166 z
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h23 d bad u89 u90 u91 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h401 d bad z x4 u182
  have u192 : (Compatible (w 19) (w 22)) := Classical.byContradiction (fun z => h443 d bad x5 u92 z)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u120 : (¬ (Compatible (w 3) (w 16))) := fun z => h487 d bad u104 u111 z u128 u192
  exact h153 d bad u13 u66 u120

private theorem h809 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .U) → (w 19 = .C) → (w 5 = .A) → False := by
  intro x0 x1 x2
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h732 d bad z x2
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z x1 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u32 : (¬ (w 7 = .G)) := fun z => h797 d bad z x1 x2
  have u34 : (¬ (w 8 = .U)) := fun z => h798 d bad z u32 u25 x1
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h807 d bad z x1 x2)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad u31 z u144
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad u31 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u43 : (¬ (w 10 = .C)) := fun z => h745 d bad u31 z
  have u42 : (¬ (w 10 = .U)) := fun z => h733 d bad z u25
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x2 z)
  have u136 : (Compatible (w 5) (w 22)) := Classical.byContradiction (fun z => h217 d bad x2 x0 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h648 d bad z x0
  have u157 : (Compatible (w 8) (w 22)) := Classical.byContradiction (fun z => h301 d bad u33 x0 z)
  have u191 : (¬ (Compatible (w 19) (w 21))) := fun z => h514 d bad u136 z
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  have u88 : (¬ (w 21 = .G)) := fun z => h439 d bad x1 z u191
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad u41 z)
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h341 d bad u41 u82 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h31 d bad z u88
  have u65 : (¬ (w 16 = .A)) := fun z => h397 d bad z u70 u181
  have u67 : (¬ (w 16 = .C)) := fun z => h739 d bad u31 u35 z u70 u25 x1
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h681 d bad x0 z u7)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h84 d bad u8 u31 z)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h408 d bad u68 x1 z)
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h328 d bad u40 u87 z)
  exact h485 d bad u102 u157 u163 u167 u183

private theorem h810 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 1 = .A)) → (w 19 = .C) → (w 5 = .A) → False := by
  intro x0 x1 x2
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u90 : (¬ (w 22 = .U)) := fun z => h809 d bad z x1 x2
  have u26 : (¬ (w 6 = .U)) := fun z => h732 d bad z x2
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z x1 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u32 : (¬ (w 7 = .G)) := fun z => h797 d bad z x1 x2
  have u34 : (¬ (w 8 = .U)) := fun z => h798 d bad z u32 u25 x1
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h807 d bad z x1 x2)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad u31 z u144
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad u31 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u43 : (¬ (w 10 = .C)) := fun z => h745 d bad u31 z
  have u42 : (¬ (w 10 = .U)) := fun z => h733 d bad z u25
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad u25 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h747 d bad z x2
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x2 z)
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h606 d bad z x0 u90 u6)
  have u44 : (¬ (w 10 = .G)) := fun z => h645 d bad u89 z
  have u194 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h450 d bad u82 u89 z)
  have u189 : (Compatible (w 18) (w 22)) := Classical.byContradiction (fun z => h430 d bad u74 u89 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  have u105 : (¬ (Compatible (w 1) (w 19))) := fun z => h489 d bad z u194
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad u41 z)
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h341 d bad u41 u82 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h96 d bad z x1 u105
  have u65 : (¬ (w 16 = .A)) := fun z => h397 d bad z u70 u181
  have u67 : (¬ (w 16 = .C)) := fun z => h739 d bad u31 u35 z u70 u25 x1
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad x0 u6 z u8)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad u7 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h757 d bad z u7
  have u103 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h87 d bad u7 u40 z)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h408 d bad u68 x1 z)
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h439 d bad x1 u88 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h758 d bad z u183 u31 u12 u167 x1 x2)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h102 d bad u10 z u107
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h130 d bad u10 u89 z)
  have u108 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h106 d bad u10 u33 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h134 d bad z u17 u115
  have u123 : (¬ (Compatible (w 3) (w 21))) := fun z => h504 d bad u114 z
  have u117 : (¬ (Compatible (w 3) (w 7))) := fun z => h486 d bad u103 u108 z u189 u191
  have u15 : (¬ (w 3 = .C)) := fun z => h167 d bad z u88 u123
  have u16 : (¬ (w 3 = .G)) := fun z => h144 d bad z u31 u117
  exact h4 d bad u13 u14 u15 u16

private theorem h811 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .A) → (¬ (w 22 = .A)) → (¬ (w 22 = .U)) → False := by
  intro x0 x1 x2
  have u91 : (¬ (w 22 = .C)) := fun z => h688 d bad z x0
  have u92 : (¬ (w 22 = .G)) := fun z => h689 d bad z x0
  exact h23 d bad x1 x2 u91 u92

private theorem h813 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 2) (w 22)) → (¬ (w 3 = .G)) → (¬ (w 3 = .C)) → (Compatible (w 6) (w 21)) → (w 21 = .U) → (Compatible (w 8) (w 20)) → (Compatible (w 9) (w 19)) → (w 5 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u123 : (¬ (Compatible (w 3) (w 21))) := fun z => h504 d bad x0 z
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h502 d bad x0 z x3 x5 x6
  have u13 : (¬ (w 3 = .A)) := fun z => h165 d bad z x4 u123
  have u14 : (¬ (w 3 = .U)) := fun z => h138 d bad z x7 u116
  exact h4 d bad u13 u14 x2 x1

private theorem h814 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 2 = .C)) → (w 19 = .C) → (w 5 = .A) → False := by
  intro x0 x1 x2
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h810 d bad z x1 x2)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h807 d bad z x1 x2)
  have u43 : (¬ (w 10 = .C)) := fun z => h745 d bad u31 z
  have u26 : (¬ (w 6 = .U)) := fun z => h732 d bad z x2
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z x1 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad u25 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h608 d bad z x2
  have u14 : (¬ (w 3 = .U)) := fun z => h793 d bad z x0 x1 x2
  exact h808 d bad u5 x0 u14 u43 u74 x1 u9

private theorem h815 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .A) → (¬ (w 19 = .U)) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u82 : (w 20 = .U) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h608 d bad z x0
  have u26 : (¬ (w 6 = .U)) := fun z => h732 d bad z x0
  have u80 : (¬ (w 19 = .G)) := fun z => h789 d bad z x0
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h20 d bad x2 x1 z u80)
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z u79 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u32 : (¬ (w 7 = .G)) := fun z => h797 d bad z u79 x0
  have u34 : (¬ (w 8 = .U)) := fun z => h798 d bad z u32 u25 u79
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h807 d bad z u79 x0)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad u31 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad u31 z u144
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h324 d bad u40 u79 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u156 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h297 d bad u33 u82 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h809 d bad z u79 x0
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h810 d bad z u79 x0)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h29 d bad u5 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h684 d bad u5 z
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h245 d bad u25 u86 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h454 d bad u86 z u195
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z u10 u9
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z u10 u9
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h813 d bad z u16 u15 u143 u86 u156 u162 x0
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h814 d bad z u79 x0)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad u11 z)
  have u92 : (¬ (w 22 = .G)) := fun z => h131 d bad u11 z u114
  have u130 : (Compatible (w 4) (w 19)) := Classical.byContradiction (fun z => h196 d bad u20 u79 z)
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h23 d bad u89 u90 z u92)
  have u122 : (¬ (Compatible (w 3) (w 20))) := fun z => h510 d bad z u130
  have u132 : (Compatible (w 4) (w 22)) := Classical.byContradiction (fun z => h204 d bad u20 u91 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h161 d bad z u82 u122
  have u100 : (¬ (Compatible (w 1) (w 3))) := fun z => h480 d bad z u132
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h4 d bad u13 z u15 u16)
  exact h73 d bad u5 u14 u100

private theorem h816 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (w 5 = .U) → False := by
  intro x0 x1
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad x1 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u101 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h77 d bad x0 x1 z)
  have u193 : (Compatible (w 20) (w 21)) := Classical.byContradiction (fun z => h445 d bad u81 u86 z)
  exact h483 d bad u101 u193

private theorem h817 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 21 = .U) → (w 3 = .U) → (w 19 = .C) → (¬ (w 19 = .U)) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2 x3 x4
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h101 d bad z x1 u107
  have u24 : (¬ (w 5 = .G)) := fun z => h596 d bad z x3 x4
  have u23 : (¬ (w 5 = .C)) := fun z => h593 d bad z x3 x4
  have u21 : (¬ (w 5 = .A)) := fun z => h815 d bad z x3 x4
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u10 : (¬ (w 2 = .U)) := fun z => h592 d bad u22 z
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad u22 z)
  have u122 : (Compatible (w 3) (w 20)) := Classical.byContradiction (fun z => h162 d bad x1 u81 z)
  have u130 : (¬ (Compatible (w 4) (w 19))) := fun z => h510 d bad u122 z
  have u20 : (¬ (w 4 = .G)) := fun z => h196 d bad z x2 u130
  have u11 : (¬ (w 2 = .C)) := fun z => h35 d bad z u20
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h757 d bad u12 z
  have u5 : (¬ (w 1 = .A)) := fun z => h816 d bad z u22
  have u89 : (¬ (w 22 = .A)) := fun z => h454 d bad x0 z u195
  have u193 : (Compatible (w 20) (w 21)) := Classical.byContradiction (fun z => h445 d bad u81 x0 z)
  have u105 : (¬ (Compatible (w 1) (w 19))) := fun z => h488 d bad z u193
  have u8 : (¬ (w 1 = .G)) := fun z => h96 d bad z x2 u105
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u90 : (¬ (w 22 = .U)) := fun z => h681 d bad z u8 u7
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h30 d bad u6 z)
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h594 d bad u90 u89 u193 x4 u21 u9 u130 z)
  have u123 : (Compatible (w 3) (w 21)) := Classical.byContradiction (fun z => h166 d bad x1 u85 z)
  exact h504 d bad u114 u123

private theorem h819 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .A) → (w 5 = .U) → False := by
  intro x0 x1
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad x1 z)
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h41 d bad x0 z)
  have u133 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h206 d bad x1 x0 z)
  have u188 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h426 d bad u74 u81 z)
  exact h512 d bad u133 u188

private theorem h822 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .A) → (w 6 = .U) → False := by
  intro x0 x1
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad x1 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad x0 z)
  have u139 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h230 d bad x1 x0 z)
  have u185 : (Compatible (w 17) (w 18)) := Classical.byContradiction (fun z => h414 d bad u70 u73 z)
  exact h524 d bad u139 u185

private theorem h824 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (¬ (w 8 = .A)) → (w 18 = .A) → (w 19 = .C) → False := by
  intro x0 x1 x2 x3
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h252 d bad x0 z u144
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h264 d bad x0 x3 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h272 d bad z u39 u149
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad x1 z u35 u36)
  exact h290 d bad u34 x2 u154

private theorem h826 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (w 16 = .C) → (w 17 = .A) → (w 6 = .U) → (w 19 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad x0 z u144
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h324 d bad u40 x4 z)
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h316 d bad u40 x1 z)
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z u162
  have u153 : (¬ (Compatible (w 8) (w 17))) := fun z => h542 d bad z u160
  have u33 : (¬ (w 8 = .A)) := fun z => h226 d bad x3 z u138
  have u34 : (¬ (w 8 = .U)) := fun z => h286 d bad z x2 u153
  exact h9 d bad u33 u34 u35 u36

private theorem h827 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .A) → (w 6 = .U) → False := by
  intro x0 x1
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad x1 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u137 : (Compatible (w 6) (w 7)) := Classical.byContradiction (fun z => h222 d bad x1 x0 z)
  have u161 : (Compatible (w 9) (w 18)) := Classical.byContradiction (fun z => h318 d bad u38 u73 z)
  exact h518 d bad u137 u161

private theorem h828 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (Compatible (w 10) (w 20)) → (w 10 = .U) → (¬ (w 16 = .U)) → (w 2 = .G) → (w 3 = .U) → (w 18 = .A) → (w 19 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u65 : (¬ (w 16 = .A)) := fun z => h334 d bad x2 z u165
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad x4 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h179 d bad u19 x0 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h824 d bad x0 z x6 x7)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h112 d bad x4 u39 z)
  have u118 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h146 d bad x5 u33 z)
  have u150 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h273 d bad u33 x2 z)
  have u183 : (¬ (Compatible (w 16) (w 19))) := fun z => h492 d bad u109 u118 u126 x1 z
  have u145 : (¬ (Compatible (w 7) (w 16))) := fun z => h531 d bad z u150
  have u68 : (¬ (w 16 = .G)) := fun z => h408 d bad z x7 u183
  have u67 : (¬ (w 16 = .C)) := fun z => h256 d bad x0 z u145
  exact h17 d bad u65 x3 u67 u68

private theorem h829 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 2) (w 22)) → (¬ (w 21 = .U)) → (w 3 = .U) → (w 19 = .C) → (w 5 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h101 d bad z x2 u107
  have u10 : (¬ (w 2 = .U)) := fun z => h592 d bad x4 z
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad x4 z)
  have u122 : (Compatible (w 3) (w 20)) := Classical.byContradiction (fun z => h162 d bad x2 u81 z)
  have u130 : (¬ (Compatible (w 4) (w 19))) := fun z => h510 d bad u122 z
  have u20 : (¬ (w 4 = .G)) := fun z => h196 d bad z x3 u130
  have u11 : (¬ (w 2 = .C)) := fun z => h35 d bad z u20
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h757 d bad u12 z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad u12 z)
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z x3 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u25 : (¬ (w 6 = .A)) := fun z => h819 d bad z x4
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u29 : (¬ (w 7 = .A)) := fun z => h827 d bad z u26
  have u41 : (¬ (w 10 = .A)) := fun z => h822 d bad z u26
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad u26 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h816 d bad z x4
  have u123 : (¬ (Compatible (w 3) (w 21))) := fun z => h504 d bad x0 z
  have u131 : (¬ (Compatible (w 4) (w 21))) := fun z => h505 d bad x0 z
  have u85 : (¬ (w 21 = .A)) := fun z => h166 d bad x2 z u123
  have u88 : (¬ (w 21 = .G)) := fun z => h199 d bad u19 z u131
  have u6 : (¬ (w 1 = .U)) := fun z => h30 d bad z u85
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h22 d bad u85 x1 z u88)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  have u105 : (Compatible (w 1) (w 19)) := Classical.byContradiction (fun z => h96 d bad u8 x3 z)
  have u194 : (¬ (Compatible (w 20) (w 22))) := fun z => h489 d bad u105 z
  have u90 : (¬ (w 22 = .U)) := fun z => h449 d bad u81 z u194
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h606 d bad z u5 u90 u6)
  have u44 : (¬ (w 10 = .G)) := fun z => h645 d bad u89 z
  have u43 : (¬ (w 10 = .C)) := fun z => h791 d bad z u89
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad u42 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h334 d bad u42 z u165
  have u30 : (¬ (w 7 = .U)) := fun z => h725 d bad u42 z
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h342 d bad u42 u81 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h828 d bad z u167 u42 u66 u12 x2 u73 x3
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad u31 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad u31 z u144
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h84 d bad u8 u31 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h826 d bad u31 z u69 u26 x3
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h324 d bad u40 x3 z)
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h328 d bad u40 u87 z)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z u162
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h408 d bad u68 x3 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h226 d bad u26 z u138
  have u157 : (¬ (Compatible (w 8) (w 22))) := fun z => h485 d bad u102 z u163 u167 u183
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  exact h302 d bad u34 u89 u157

private theorem h830 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .U) → (w 7 = .C) → (¬ (w 1 = .C)) → (w 6 = .U) → (w 19 = .C) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad x1 z u144
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h324 d bad u40 x4 z)
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z u162
  have u33 : (¬ (w 8 = .A)) := fun z => h226 d bad x3 z u138
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h334 d bad x0 z u165
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h342 d bad x0 x5 z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h682 d bad z x0 x2)
  have u66 : (¬ (w 16 = .U)) := fun z => h398 d bad z u69 u181
  have u67 : (¬ (w 16 = .C)) := fun z => h826 d bad x1 z u69 x3 x4
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u105 : (Compatible (w 1) (w 19)) := Classical.byContradiction (fun z => h96 d bad u8 x4 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h84 d bad u8 x1 z)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h328 d bad u40 u87 z)
  have u194 : (¬ (Compatible (w 20) (w 22))) := fun z => h489 d bad u105 z
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h408 d bad u68 x4 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h449 d bad x5 z u194
  have u157 : (¬ (Compatible (w 8) (w 22))) := fun z => h485 d bad u102 z u163 u167 u183
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h605 d bad u8 z u90)
  exact h302 d bad u34 u89 u157

private theorem h831 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .G) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → False := by
  intro x0 x1 x2
  have u89 : (¬ (w 22 = .A)) := fun z => h645 d bad z x0
  have u90 : (¬ (w 22 = .U)) := fun z => h648 d bad x0 z
  exact h23 d bad u89 u90 x1 x2

private theorem h832 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .C) → (¬ (w 22 = .C)) → (¬ (w 22 = .G)) → False := by
  intro x0 x1 x2
  have u90 : (¬ (w 22 = .U)) := fun z => h751 d bad z x0
  have u89 : (¬ (w 22 = .A)) := fun z => h791 d bad x0 z
  exact h23 d bad u89 u90 x1 x2

private theorem h833 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (¬ (w 22 = .G)) → (w 19 = .C) → (¬ (w 19 = .U)) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2 x3 x4
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z x2 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u24 : (¬ (w 5 = .G)) := fun z => h596 d bad z x3 x4
  have u23 : (¬ (w 5 = .C)) := fun z => h593 d bad z x3 x4
  have u21 : (¬ (w 5 = .A)) := fun z => h815 d bad z x3 x4
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u25 : (¬ (w 6 = .A)) := fun z => h819 d bad z u22
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u29 : (¬ (w 7 = .A)) := fun z => h827 d bad z u26
  have u41 : (¬ (w 10 = .A)) := fun z => h822 d bad z u26
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad u26 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h592 d bad u22 z
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad u22 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h101 d bad z x0 u107
  have u122 : (Compatible (w 3) (w 20)) := Classical.byContradiction (fun z => h162 d bad x0 u81 z)
  have u130 : (¬ (Compatible (w 4) (w 19))) := fun z => h510 d bad u122 z
  have u20 : (¬ (w 4 = .G)) := fun z => h196 d bad z x2 u130
  have u11 : (¬ (w 2 = .C)) := fun z => h35 d bad z u20
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h757 d bad u12 z
  have u86 : (¬ (w 21 = .U)) := fun z => h817 d bad z x0 x2 x3 x4
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h829 d bad z u86 x0 x2 u22
  have u91 : (¬ (w 22 = .C)) := fun z => h132 d bad u12 z u114
  have u44 : (¬ (w 10 = .G)) := fun z => h831 d bad z u91 x1
  have u43 : (¬ (w 10 = .C)) := fun z => h832 d bad z u91 x1
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u30 : (¬ (w 7 = .U)) := fun z => h725 d bad u42 z
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h342 d bad u42 u81 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h830 d bad u42 z u7 u26 x2 u81
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 u31 z)
  exact h828 d bad u32 u167 u42 u66 u12 x0 u73 x2

private theorem h834 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (¬ (w 3 = .U)) → (w 19 = .C) → (w 5 = .U) → False := by
  intro x0 x1 x2 x3
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h104 d bad x0 z u107
  have u112 : (Compatible (w 2) (w 19)) := Classical.byContradiction (fun z => h124 d bad x0 x2 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h136 d bad z u19 u115
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h495 d bad u112 z
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x1 u15 u16)
  exact h137 d bad u13 x3 u116

private theorem h838 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 1 = .C)) → (w 3 = .C) → (w 10 = .U) → (w 19 = .C) → (w 5 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u10 : (¬ (w 2 = .U)) := fun z => h592 d bad x4 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h571 d bad x1 u10 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h642 d bad u9 z
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad u9 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h816 d bad z x4
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad x4 z)
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h682 d bad z x2 x0)
  have u89 : (¬ (w 22 = .A)) := fun z => h713 d bad z u6 u18 x1 x0
  have u105 : (Compatible (w 1) (w 19)) := Classical.byContradiction (fun z => h96 d bad u8 x3 z)
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h606 d bad u89 u5 z u6)
  have u194 : (¬ (Compatible (w 20) (w 22))) := fun z => h489 d bad u105 z
  exact h449 d bad u81 u90 u194

private theorem h839 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (w 10 = .U) → (w 19 = .C) → (w 5 = .U) → False := by
  intro x0 x1 x2 x3
  have u5 : (¬ (w 1 = .A)) := fun z => h816 d bad z x3
  have u10 : (¬ (w 2 = .U)) := fun z => h592 d bad x3 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h571 d bad x0 u10 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h642 d bad u9 z
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h838 d bad z x0 x1 x2 x3)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad u7 z)
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h439 d bad x2 u88 z)
  have u123 : (Compatible (w 3) (w 21)) := Classical.byContradiction (fun z => h167 d bad x0 u88 z)
  have u136 : (¬ (Compatible (w 5) (w 22))) := fun z => h514 d bad z u191
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h504 d bad z u123
  have u89 : (¬ (w 22 = .A)) := fun z => h218 d bad x3 z u136
  have u90 : (¬ (w 22 = .U)) := fun z => h129 d bad u9 z u114
  exact h606 d bad u89 u5 u90 u6

private theorem h840 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (Compatible (w 3) (w 19)) → (Compatible (w 4) (w 18)) → (Compatible (w 5) (w 17)) → (w 10 = .U) → (w 6 = .U) → (w 19 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad x4 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h398 d bad z u69 u181
  have u65 : (¬ (w 16 = .A)) := fun z => h334 d bad x4 z u165
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad x5 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h824 d bad x0 z u73 x6)
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h226 d bad x5 u33 z)
  have u150 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h273 d bad u33 x4 z)
  have u160 : (¬ (Compatible (w 9) (w 16))) := fun z => h508 d bad x1 x2 x3 u138 z
  have u145 : (¬ (Compatible (w 7) (w 16))) := fun z => h531 d bad z u150
  have u68 : (¬ (w 16 = .G)) := fun z => h315 d bad u39 z u160
  have u67 : (¬ (w 16 = .C)) := fun z => h256 d bad x0 z u145
  exact h17 d bad u65 u66 u67 u68

private theorem h841 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (Compatible (w 18) (w 22)) → (w 1 = .C) → (¬ (w 3 = .C)) → (Compatible (w 5) (w 17)) → (w 10 = .U) → (w 6 = .U) → (w 19 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad x2 z)
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h439 d bad x7 u88 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h725 d bad x5 z
  have u29 : (¬ (w 7 = .A)) := fun z => h827 d bad z x6
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad x6 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h659 d bad x0 z x3)
  have u129 : (Compatible (w 4) (w 18)) := Classical.byContradiction (fun z => h190 d bad u18 u73 z)
  have u121 : (Compatible (w 3) (w 19)) := Classical.byContradiction (fun z => h160 d bad u16 x7 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h840 d bad z u121 u129 x4 x5 x6 x7
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad u31 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad u31 z u144
  have u117 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h144 d bad u16 u31 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h324 d bad u40 x7 z)
  have u103 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h87 d bad x2 u40 z)
  have u108 : (¬ (Compatible (w 2) (w 8))) := fun z => h486 d bad u103 z u117 x1 u191
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z u162
  have u34 : (¬ (w 8 = .U)) := fun z => h105 d bad x0 z u108
  have u33 : (¬ (w 8 = .A)) := fun z => h226 d bad x6 z u138
  exact h9 d bad u33 u34 u35 u36

private theorem h842 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (w 3 = .A) → (w 2 = .C) → (Compatible (w 10) (w 20)) → (¬ (w 16 = .A)) → (w 17 = .A) → (w 6 = .U) → (w 19 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad x2 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h398 d bad z x5 u181
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad x0 z u144
  have u67 : (¬ (w 16 = .C)) := fun z => h826 d bad x0 z x5 x6 x7
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h180 d bad u20 x0 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h324 d bad u40 x7 z)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h111 d bad x2 u40 z)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad x4 u66 u67 z)
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z u162
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h408 d bad u68 x7 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h226 d bad x6 z u138
  have u118 : (¬ (Compatible (w 3) (w 8))) := fun z => h492 d bad u109 z u126 x3 u183
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  exact h145 d bad x1 u34 u118

private theorem h843 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .C) → (w 10 = .U) → (¬ (w 3 = .U)) → (¬ (w 22 = .G)) → (w 19 = .C) → (w 5 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h839 d bad z x1 x4 x5
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad x1 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h398 d bad z u69 u181
  have u134 : (Compatible (w 5) (w 17)) := Classical.byContradiction (fun z => h210 d bad x5 u69 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad x5 z)
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h342 d bad x1 u81 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h725 d bad x1 z
  have u91 : (¬ (w 22 = .C)) := fun z => h654 d bad z x1
  have u65 : (¬ (w 16 = .A)) := fun z => h334 d bad x1 z u165
  have u12 : (¬ (w 2 = .G)) := fun z => h834 d bad z x2 x4 x5
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z x4 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u25 : (¬ (w 6 = .A)) := fun z => h819 d bad z x5
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u29 : (¬ (w 7 = .A)) := fun z => h827 d bad z u26
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad u26 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h592 d bad x5 z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h439 d bad x4 u88 z)
  have u136 : (¬ (Compatible (w 5) (w 22))) := fun z => h514 d bad z u191
  have u89 : (¬ (w 22 = .A)) := fun z => h218 d bad x5 z u136
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d bad u89 z u91 x3)
  have u189 : (Compatible (w 18) (w 22)) := Classical.byContradiction (fun z => h429 d bad u73 u90 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h841 d bad z u189 x0 u15 u134 x1 u26 x4
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z u10 u9
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x2 u15 u16)
  have u31 : (¬ (w 7 = .C)) := fun z => h842 d bad z u13 u11 u167 u65 u69 u26 x4
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 u31 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad u32 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h824 d bad u32 z u73 x4)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h83 d bad x0 u32 z)
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h327 d bad u39 u88 z)
  have u150 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h273 d bad u33 x1 z)
  have u157 : (Compatible (w 8) (w 22)) := Classical.byContradiction (fun z => h301 d bad u33 u90 z)
  have u145 : (¬ (Compatible (w 7) (w 16))) := fun z => h531 d bad z u150
  have u183 : (¬ (Compatible (w 16) (w 19))) := fun z => h485 d bad u102 u157 u163 u167 z
  have u67 : (¬ (w 16 = .C)) := fun z => h256 d bad u32 z u145
  have u68 : (¬ (w 16 = .G)) := fun z => h408 d bad z x4 u183
  exact h17 d bad u65 u66 u67 u68

private theorem h844 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .U) → (¬ (w 3 = .U)) → (¬ (w 22 = .G)) → (w 19 = .C) → (w 5 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h834 d bad z x1 x3 x4
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z x3 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u25 : (¬ (w 6 = .A)) := fun z => h819 d bad z x4
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u29 : (¬ (w 7 = .A)) := fun z => h827 d bad z u26
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad u26 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h592 d bad x4 z
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad x4 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad x0 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h725 d bad x0 z
  have u134 : (Compatible (w 5) (w 17)) := Classical.byContradiction (fun z => h210 d bad x4 u69 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h839 d bad z x0 x3 x4
  have u7 : (¬ (w 1 = .C)) := fun z => h843 d bad z x0 x1 x2 x3 x4
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h682 d bad z x0 u7)
  have u31 : (¬ (w 7 = .C)) := fun z => h830 d bad x0 z u7 u26 x3 u81
  have u11 : (¬ (w 2 = .C)) := fun z => h664 d bad z u8
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 u31 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad u9 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h659 d bad u9 z u15)
  have u129 : (Compatible (w 4) (w 18)) := Classical.byContradiction (fun z => h190 d bad u18 u73 z)
  have u121 : (Compatible (w 3) (w 19)) := Classical.byContradiction (fun z => h160 d bad u16 x3 z)
  exact h840 d bad u32 u121 u129 u134 x0 u26 x3

private theorem h845 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .C) → (¬ (w 1 = .U)) → (¬ (w 1 = .A)) → False := by
  intro x0 x1 x2
  have u90 : (¬ (w 22 = .U)) := fun z => h751 d bad z x0
  have u89 : (¬ (w 22 = .A)) := fun z => h791 d bad x0 z
  exact h606 d bad u89 x2 u90 x1

private theorem h846 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 1 = .U)) → (¬ (w 10 = .U)) → (¬ (w 10 = .A)) → (¬ (w 1 = .A)) → False := by
  intro x0 x1 x2 x3
  have u43 : (¬ (w 10 = .C)) := fun z => h845 d bad z x0 x3
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad x2 x1 u43 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h645 d bad z u44
  have u90 : (¬ (w 22 = .U)) := fun z => h648 d bad u44 z
  exact h606 d bad u89 x3 u90 x0

private theorem h847 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 22 = .G)) → (w 19 = .C) → (¬ (w 19 = .U)) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2 x3
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z x1 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u24 : (¬ (w 5 = .G)) := fun z => h596 d bad z x2 x3
  have u23 : (¬ (w 5 = .C)) := fun z => h593 d bad z x2 x3
  have u21 : (¬ (w 5 = .A)) := fun z => h815 d bad z x2 x3
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u25 : (¬ (w 6 = .A)) := fun z => h819 d bad z u22
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u41 : (¬ (w 10 = .A)) := fun z => h822 d bad z u26
  have u5 : (¬ (w 1 = .A)) := fun z => h816 d bad z u22
  have u10 : (¬ (w 2 = .U)) := fun z => h592 d bad u22 z
  have u14 : (¬ (w 3 = .U)) := fun z => h833 d bad z x0 x1 x2 x3
  have u12 : (¬ (w 2 = .G)) := fun z => h834 d bad z u14 x1 u22
  have u42 : (¬ (w 10 = .U)) := fun z => h844 d bad z u14 x0 x1 u22
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h846 d bad z u42 u41 u5)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h30 d bad u6 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h98 d bad u6 z u106
  have u9 : (¬ (w 2 = .A)) := fun z => h642 d bad z u6
  have u90 : (¬ (w 22 = .U)) := fun z => h453 d bad u85 z u195
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z u10 u9
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z u10 u9
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h23 d bad u89 u90 z x0)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad u11 z)
  have u132 : (Compatible (w 4) (w 22)) := Classical.byContradiction (fun z => h204 d bad u20 u91 z)
  have u100 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h74 d bad u6 u13 z)
  exact h480 d bad u100 u132

private theorem h848 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 7 = .C)) → (w 16 = .A) → (w 10 = .G) → (Compatible (w 2) (w 22)) → (Compatible (w 3) (w 5)) → (Compatible (w 6) (w 21)) → (¬ (w 7 = .A)) → (w 19 = .C) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u32 : (¬ (w 7 = .G)) := fun z => h636 d bad z x2
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad x6 z x0 u32)
  have u148 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h266 d bad u30 x8 z)
  have u145 : (Compatible (w 7) (w 16)) := Classical.byContradiction (fun z => h254 d bad u30 x1 z)
  have u155 : (¬ (Compatible (w 8) (w 19))) := fun z => h501 d bad x3 x4 x5 u148 z
  have u150 : (¬ (Compatible (w 8) (w 10))) := fun z => h531 d bad u145 z
  have u36 : (¬ (w 8 = .G)) := fun z => h296 d bad z x7 u155
  have u35 : (¬ (w 8 = .C)) := fun z => h275 d bad z x2 u150
  exact h772 d bad u32 u36 u35 x6 x0

private theorem h849 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (Compatible (w 2) (w 22)) → (Compatible (w 3) (w 5)) → (Compatible (w 6) (w 21)) → (w 6 = .U) → (w 19 = .C) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad x0 z u144
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h324 d bad u40 x5 z)
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z u162
  have u156 : (¬ (Compatible (w 8) (w 20))) := fun z => h502 d bad x1 x2 x3 z u162
  have u33 : (¬ (w 8 = .A)) := fun z => h226 d bad x4 z u138
  have u34 : (¬ (w 8 = .U)) := fun z => h298 d bad z x6 u156
  exact h9 d bad u33 u34 u35 u36

private theorem h850 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .G) → (¬ (w 7 = .C)) → (Compatible (w 2) (w 22)) → (Compatible (w 3) (w 5)) → (Compatible (w 6) (w 21)) → (¬ (w 7 = .A)) → (w 18 = .A) → (w 19 = .C) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h336 d bad x0 z u165
  have u166 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h340 d bad x0 x7 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h848 d bad x1 z x0 x2 x3 x4 x5 x7 x8
  have u68 : (¬ (w 16 = .G)) := fun z => h400 d bad z u71 u181
  have u182 : (¬ (Compatible (w 16) (w 18))) := fun z => h546 d bad u166 z
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  exact h402 d bad u66 x6 u182

private theorem h851 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 3 = .U)) → (w 22 = .G) → (w 19 = .C) → (w 5 = .U) → False := by
  intro x0 x1 x2 x3
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h592 d bad x3 z
  have u5 : (¬ (w 1 = .A)) := fun z => h816 d bad z x3
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z x2 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u25 : (¬ (w 6 = .A)) := fun z => h819 d bad z x3
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u41 : (¬ (w 10 = .A)) := fun z => h822 d bad z u26
  have u42 : (¬ (w 10 = .U)) := fun z => h653 d bad x1 z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h846 d bad z u42 u41 u5)
  have u9 : (¬ (w 2 = .A)) := fun z => h642 d bad z u6
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z u10 u9
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z u10 u9
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h30 d bad u6 z)
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h246 d bad u26 u85 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad u26 z)
  have u104 : (Compatible (w 1) (w 18)) := Classical.byContradiction (fun z => h90 d bad u6 u73 z)
  have u192 : (Compatible (w 19) (w 22)) := Classical.byContradiction (fun z => h443 d bad x2 x1 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h827 d bad z u26
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad x3 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h834 d bad z x0 x2 x3
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x0 u15 u16)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h137 d bad u13 x3 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad u11 z)
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h131 d bad u11 x1 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h849 d bad z u114 u116 u143 u26 x2 u81
  have u44 : (¬ (w 10 = .G)) := fun z => h850 d bad z u31 u114 u116 u143 u29 u73 x2 u81
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad u43 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h335 d bad u43 z u165
  have u128 : (Compatible (w 4) (w 10)) := Classical.byContradiction (fun z => h188 d bad u20 u43 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h399 d bad z u72 u181
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h420 d bad u72 x2 z)
  have u111 : (Compatible (w 2) (w 17)) := Classical.byContradiction (fun z => h119 d bad u11 u72 z)
  have u120 : (¬ (Compatible (w 3) (w 16))) := fun z => h487 d bad u104 u111 z u128 u192
  have u141 : (¬ (Compatible (w 6) (w 16))) := fun z => h528 d bad z u186
  have u66 : (¬ (w 16 = .U)) := fun z => h153 d bad u13 z u120
  have u65 : (¬ (w 16 = .A)) := fun z => h238 d bad u26 z u141
  exact h17 d bad u65 u66 u67 u68

private theorem h853 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 7 = .G)) → (Compatible (w 16) (w 20)) → (w 16 = .U) → (Compatible (w 17) (w 19)) → (Compatible (w 2) (w 10)) → (¬ (w 7 = .C)) → (w 17 = .G) → (w 4 = .C) → (w 3 = .U) → (¬ (w 7 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad x9 z x5 x0)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad u30 z)
  have u119 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h150 d bad x8 u37 z)
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h313 d bad u37 x2 z)
  have u127 : (¬ (Compatible (w 4) (w 8))) := fun z => h494 d bad x4 u119 z x1 x3
  have u153 : (¬ (Compatible (w 8) (w 17))) := fun z => h542 d bad z u160
  have u36 : (¬ (w 8 = .G)) := fun z => h183 d bad x7 z u127
  have u35 : (¬ (w 8 = .C)) := fun z => h287 d bad z x6 u153
  exact h772 d bad x0 u36 u35 x9 x5

private theorem h854 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .C) → (w 2 = .G) → (w 3 = .U) → (w 6 = .U) → (w 19 = .C) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad x1 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h827 d bad z x3
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad x3 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h335 d bad x0 z u165
  have u31 : (¬ (w 7 = .C)) := fun z => h745 d bad z x0
  have u110 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h116 d bad x1 x0 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h399 d bad z u72 u181
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h420 d bad u72 x4 z)
  have u141 : (¬ (Compatible (w 6) (w 16))) := fun z => h528 d bad z u186
  have u65 : (¬ (w 16 = .A)) := fun z => h238 d bad x3 z u141
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h410 d bad u66 x5 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h853 d bad z u184 u66 u186 u110 u31 u72 u19 x2 u29)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad u32 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h179 d bad u19 u32 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h824 d bad u32 z u73 x4)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h112 d bad x1 u39 z)
  have u118 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h146 d bad x2 u33 z)
  exact h493 d bad u109 u118 u126 u184 u186

private theorem h855 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .C) → (¬ (w 19 = .U)) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u24 : (¬ (w 5 = .G)) := fun z => h596 d bad z x1 x2
  have u23 : (¬ (w 5 = .C)) := fun z => h593 d bad z x1 x2
  have u21 : (¬ (w 5 = .A)) := fun z => h815 d bad z x1 x2
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u25 : (¬ (w 6 = .A)) := fun z => h819 d bad z u22
  have u5 : (¬ (w 1 = .A)) := fun z => h816 d bad z u22
  have u10 : (¬ (w 2 = .U)) := fun z => h592 d bad u22 z
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad u22 z)
  have u76 : (¬ (w 18 = .G)) := fun z => h424 d bad z x0 u187
  have u27 : (¬ (w 6 = .C)) := fun z => h43 d bad z u76
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad u26 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h822 d bad z u26
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h847 d bad z x0 x1 x2)
  have u192 : (Compatible (w 19) (w 22)) := Classical.byContradiction (fun z => h443 d bad x0 u92 z)
  have u42 : (¬ (w 10 = .U)) := fun z => h653 d bad u92 z
  have u193 : (¬ (Compatible (w 20) (w 21))) := fun z => h565 d bad u192 z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h846 d bad z u42 u41 u5)
  have u86 : (¬ (w 21 = .U)) := fun z => h445 d bad u81 z u193
  have u9 : (¬ (w 2 = .A)) := fun z => h642 d bad z u6
  have u104 : (Compatible (w 1) (w 18)) := Classical.byContradiction (fun z => h90 d bad u6 u73 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h851 d bad z u92 x0 u22)
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h829 d bad z u86 u14 x0 u22
  have u11 : (¬ (w 2 = .C)) := fun z => h131 d bad z u92 u114
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad u12 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h854 d bad z u12 u14 u26 x0 u81
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad u41 u42 u43 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad u44 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h336 d bad u44 z u165
  have u166 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h340 d bad u44 x0 z)
  have u128 : (Compatible (w 4) (w 10)) := Classical.byContradiction (fun z => h187 d bad u19 u44 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h400 d bad z u71 u181
  have u111 : (Compatible (w 2) (w 17)) := Classical.byContradiction (fun z => h120 d bad u12 u71 z)
  have u182 : (¬ (Compatible (w 16) (w 18))) := fun z => h546 d bad u166 z
  have u120 : (¬ (Compatible (w 3) (w 16))) := fun z => h487 d bad u104 u111 z u128 u192
  have u66 : (¬ (w 16 = .U)) := fun z => h402 d bad z u73 u182
  have u65 : (¬ (w 16 = .A)) := fun z => h154 d bad u14 z u120
  exact h17 d bad u65 u66 u67 u68

private theorem h856 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (w 22 = .A) → (w 1 = .C) → (Compatible (w 10) (w 20)) → (w 10 = .U) → (Compatible (w 16) (w 19)) → (w 16 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad x2 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h252 d bad x0 z u144
  have u145 : (Compatible (w 7) (w 16)) := Classical.byContradiction (fun z => h256 d bad x0 x6 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h83 d bad x2 x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h272 d bad z u39 u149
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h327 d bad u39 u88 z)
  have u150 : (¬ (Compatible (w 8) (w 10))) := fun z => h531 d bad u145 z
  have u157 : (¬ (Compatible (w 8) (w 22))) := fun z => h485 d bad u102 z u163 x3 x5
  have u33 : (¬ (w 8 = .A)) := fun z => h273 d bad z x4 u150
  have u34 : (¬ (w 8 = .U)) := fun z => h302 d bad z x1 u157
  exact h9 d bad u33 u34 u35 u36

private theorem h857 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (w 10 = .U) → (w 16 = .C) → (¬ (w 7 = .A)) → (w 18 = .A) → (w 19 = .G) → (¬ (w 2 = .U)) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h342 d bad x1 x7 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h725 d bad x1 z
  have u91 : (¬ (w 22 = .C)) := fun z => h654 d bad z x1
  have u92 : (¬ (w 22 = .G)) := fun z => h653 d bad z x1
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h407 d bad x2 x5 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h101 d bad z x0 u107
  have u122 : (Compatible (w 3) (w 20)) := Classical.byContradiction (fun z => h162 d bad x0 x7 z)
  have u130 : (¬ (Compatible (w 4) (w 19))) := fun z => h510 d bad u122 z
  have u19 : (¬ (w 4 = .C)) := fun z => h195 d bad z x5 u130
  have u12 : (¬ (w 2 = .G)) := fun z => h36 d bad z u19
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x6 z u12)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad u11 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h664 d bad u11 z
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h682 d bad u8 x1 z)
  have u105 : (Compatible (w 1) (w 19)) := Classical.byContradiction (fun z => h95 d bad u7 x5 z)
  have u194 : (¬ (Compatible (w 20) (w 22))) := fun z => h489 d bad u105 z
  have u90 : (¬ (w 22 = .U)) := fun z => h449 d bad x7 z u194
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d bad z u90 u91 u92)
  have u32 : (¬ (w 7 = .G)) := fun z => h856 d bad z u89 u7 u167 x1 u183 x2
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad x3 u30 z u32)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad u31 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad u31 z u144
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h263 d bad u31 x5 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h180 d bad u20 u31 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h111 d bad u11 u40 z)
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u118 : (¬ (Compatible (w 3) (w 8))) := fun z => h492 d bad u109 z u126 u167 u183
  have u34 : (¬ (w 8 = .U)) := fun z => h290 d bad z x4 u154
  have u33 : (¬ (w 8 = .A)) := fun z => h146 d bad x0 z u118
  exact h9 d bad u33 u34 u35 u36

private theorem h858 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (¬ (w 3 = .U)) → (w 19 = .G) → (w 5 = .U) → False := by
  intro x0 x1 x2 x3
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h103 d bad x0 z u107
  have u112 : (Compatible (w 2) (w 19)) := Classical.byContradiction (fun z => h123 d bad x0 x2 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h135 d bad z u20 u115
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x1 u15 u16)
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h495 d bad u112 z
  exact h137 d bad u13 x3 u116

private theorem h859 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .A) → (w 7 = .C) → (w 16 = .C) → (w 19 = .G) → (w 5 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u142 : (¬ (Compatible (w 6) (w 19))) := fun z => h529 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h819 d bad z x4
  have u27 : (¬ (w 6 = .C)) := fun z => h243 d bad z x3 u142
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad x1 z u144
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad u26 z)
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h263 d bad x1 x3 z)
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u34 : (¬ (w 8 = .U)) := fun z => h290 d bad z u73 u154
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h226 d bad u26 u33 z)
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h316 d bad u40 x2 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad x4 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h592 d bad x4 z
  have u29 : (¬ (w 7 = .A)) := fun z => h827 d bad z u26
  have u44 : (¬ (w 10 = .G)) := fun z => h336 d bad z x2 u165
  have u41 : (¬ (w 10 = .A)) := fun z => h822 d bad z u26
  have u72 : (¬ (w 17 = .G)) := fun z => h399 d bad x2 z u181
  have u43 : (¬ (w 10 = .C)) := fun z => h51 d bad z u72
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u14 : (¬ (w 3 = .U)) := fun z => h857 d bad z u42 x2 u29 u73 x3 u10 u81
  have u11 : (¬ (w 2 = .C)) := fun z => h858 d bad z u14 x3 x4
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad u42 z)
  have u134 : (Compatible (w 5) (w 17)) := Classical.byContradiction (fun z => h210 d bad x4 u69 z)
  have u136 : (Compatible (w 5) (w 22)) := Classical.byContradiction (fun z => h218 d bad x4 x0 z)
  have u191 : (¬ (Compatible (w 19) (w 21))) := fun z => h514 d bad u136 z
  have u87 : (¬ (w 21 = .C)) := fun z => h440 d bad x3 z u191
  have u8 : (¬ (w 1 = .G)) := fun z => h32 d bad z u87
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h682 d bad u8 u42 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h757 d bad z u7
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad u9 z)
  have u129 : (Compatible (w 4) (w 18)) := Classical.byContradiction (fun z => h190 d bad u18 u73 z)
  have u132 : (Compatible (w 4) (w 22)) := Classical.byContradiction (fun z => h202 d bad u18 x0 z)
  have u121 : (¬ (Compatible (w 3) (w 19))) := fun z => h508 d bad z u129 u134 u138 u160
  have u100 : (¬ (Compatible (w 1) (w 3))) := fun z => h480 d bad z u132
  have u15 : (¬ (w 3 = .C)) := fun z => h159 d bad z x3 u121
  have u16 : (¬ (w 3 = .G)) := fun z => h75 d bad u7 z u100
  exact h659 d bad u9 u16 u15

private theorem h860 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (w 16 = .C) → (w 19 = .G) → (w 5 = .U) → False := by
  intro x0 x1 x2 x3
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  have u142 : (¬ (Compatible (w 6) (w 19))) := fun z => h529 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad x3 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h336 d bad z x1 u165
  have u25 : (¬ (w 6 = .A)) := fun z => h819 d bad z x3
  have u27 : (¬ (w 6 = .C)) := fun z => h243 d bad z x2 u142
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u41 : (¬ (w 10 = .A)) := fun z => h822 d bad z u26
  have u72 : (¬ (w 17 = .G)) := fun z => h399 d bad x1 z u181
  have u43 : (¬ (w 10 = .C)) := fun z => h51 d bad z u72
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h342 d bad u42 u81 z)
  have u91 : (¬ (w 22 = .C)) := fun z => h654 d bad z u42
  have u92 : (¬ (w 22 = .G)) := fun z => h653 d bad z u42
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h407 d bad x1 x2 z)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad u26 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h251 d bad x0 z u144
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h263 d bad x0 x2 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h271 d bad z u40 u149
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u34 : (¬ (w 8 = .U)) := fun z => h290 d bad z u73 u154
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u89 : (¬ (w 22 = .A)) := fun z => h859 d bad z x0 x1 x2 x3
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d bad u89 z u91 u92)
  have u194 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h449 d bad u81 u90 z)
  have u157 : (Compatible (w 8) (w 22)) := Classical.byContradiction (fun z => h301 d bad u33 u90 z)
  have u105 : (¬ (Compatible (w 1) (w 19))) := fun z => h489 d bad z u194
  have u7 : (¬ (w 1 = .C)) := fun z => h95 d bad z x2 u105
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h682 d bad z u42 u7)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h84 d bad u8 x0 z)
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h328 d bad u40 u87 z)
  exact h485 d bad u102 u157 u163 u167 u183

private theorem h861 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 6 = .U)) → (¬ (w 6 = .C)) → (¬ (w 6 = .A)) → False := by
  intro x0 x1 x2
  have u28 : (¬ (w 6 = .G)) := fun z => h731 d bad z
  exact h7 d bad x2 x0 x1 u28

private theorem h867 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → (w 22 = .A) → False := by
  intro x0 x1
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  exact h98 d bad x0 x1 u106

private theorem h868 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .C) → (w 22 = .G) → False := by
  intro x0 x1
  have u106 : (¬ (Compatible (w 1) (w 22))) := fun z => h490 d bad z
  exact h99 d bad x0 x1 u106

private theorem h870 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (w 3 = .U) → False := by
  intro x0 x1
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  exact h101 d bad x0 x1 u107

private theorem h871 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (w 3 = .A) → False := by
  intro x0 x1
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  exact h102 d bad x0 x1 u107

private theorem h872 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (w 3 = .G) → False := by
  intro x0 x1
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  exact h103 d bad x0 x1 u107

private theorem h873 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (w 3 = .C) → False := by
  intro x0 x1
  have u107 : (¬ (Compatible (w 2) (w 3))) := fun z => h491 d bad z
  exact h104 d bad x0 x1 u107

private theorem h874 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .A) → (w 4 = .U) → False := by
  intro x0 x1
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  exact h133 d bad x0 x1 u115

private theorem h875 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .U) → (w 4 = .A) → False := by
  intro x0 x1
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  exact h134 d bad x0 x1 u115

private theorem h876 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (w 4 = .G) → False := by
  intro x0 x1
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  exact h135 d bad x0 x1 u115

private theorem h877 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .G) → (w 4 = .C) → False := by
  intro x0 x1
  have u115 : (¬ (Compatible (w 3) (w 4))) := fun z => h506 d bad z
  exact h136 d bad x0 x1 u115

private theorem h878 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .A) → (w 19 = .U) → False := by
  intro x0 x1
  have u135 : (¬ (Compatible (w 5) (w 19))) := fun z => h513 d bad z
  exact h213 d bad x0 x1 u135

private theorem h879 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .U) → (w 19 = .A) → False := by
  intro x0 x1
  have u135 : (¬ (Compatible (w 5) (w 19))) := fun z => h513 d bad z
  exact h214 d bad x0 x1 u135

private theorem h882 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .A) → (w 19 = .U) → False := by
  intro x0 x1
  have u142 : (¬ (Compatible (w 6) (w 19))) := fun z => h529 d bad z
  exact h241 d bad x0 x1 u142

private theorem h883 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .U) → (w 19 = .A) → False := by
  intro x0 x1
  have u142 : (¬ (Compatible (w 6) (w 19))) := fun z => h529 d bad z
  exact h242 d bad x0 x1 u142

private theorem h884 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .C) → (w 19 = .G) → False := by
  intro x0 x1
  have u142 : (¬ (Compatible (w 6) (w 19))) := fun z => h529 d bad z
  exact h243 d bad x0 x1 u142

private theorem h886 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .U) → (w 8 = .A) → False := by
  intro x0 x1
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  exact h250 d bad x0 x1 u144

private theorem h887 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (w 8 = .G) → False := by
  intro x0 x1
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  exact h251 d bad x0 x1 u144

private theorem h888 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (w 8 = .C) → False := by
  intro x0 x1
  have u144 : (¬ (Compatible (w 7) (w 8))) := fun z => h530 d bad z
  exact h252 d bad x0 x1 u144

private theorem h890 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .U) → (w 9 = .A) → False := by
  intro x0 x1
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  exact h270 d bad x0 x1 u149

private theorem h891 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .C) → (w 9 = .G) → False := by
  intro x0 x1
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  exact h271 d bad x0 x1 u149

private theorem h892 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .G) → (w 9 = .C) → False := by
  intro x0 x1
  have u149 : (¬ (Compatible (w 8) (w 9))) := fun z => h539 d bad z
  exact h272 d bad x0 x1 u149

private theorem h893 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .A) → (w 16 = .U) → False := by
  intro x0 x1
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  exact h333 d bad x0 x1 u165

private theorem h894 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .U) → (w 16 = .A) → False := by
  intro x0 x1
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  exact h334 d bad x0 x1 u165

private theorem h895 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .C) → (w 16 = .G) → False := by
  intro x0 x1
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  exact h335 d bad x0 x1 u165

private theorem h896 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .G) → (w 16 = .C) → False := by
  intro x0 x1
  have u165 : (¬ (Compatible (w 10) (w 16))) := fun z => h545 d bad z
  exact h336 d bad x0 x1 u165

private theorem h913 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .A) → (w 17 = .U) → False := by
  intro x0 x1
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  exact h397 d bad x0 x1 u181

private theorem h914 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .U) → (w 17 = .A) → False := by
  intro x0 x1
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  exact h398 d bad x0 x1 u181

private theorem h915 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .C) → (w 17 = .G) → False := by
  intro x0 x1
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  exact h399 d bad x0 x1 u181

private theorem h916 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .G) → (w 17 = .C) → False := by
  intro x0 x1
  have u181 : (¬ (Compatible (w 16) (w 17))) := fun z => h561 d bad z
  exact h400 d bad x0 x1 u181

private theorem h917 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 18 = .A) → (w 19 = .U) → False := by
  intro x0 x1
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  exact h421 d bad x0 x1 u187

private theorem h918 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 18 = .U) → (w 19 = .A) → False := by
  intro x0 x1
  have u187 : (¬ (Compatible (w 18) (w 19))) := fun z => h563 d bad z
  exact h422 d bad x0 x1 u187

private theorem h921 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .A) → (w 20 = .U) → False := by
  intro x0 x1
  have u190 : (¬ (Compatible (w 19) (w 20))) := fun z => h564 d bad z
  exact h433 d bad x0 x1 u190

private theorem h922 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 19 = .U) → (w 20 = .A) → False := by
  intro x0 x1
  have u190 : (¬ (Compatible (w 19) (w 20))) := fun z => h564 d bad z
  exact h434 d bad x0 x1 u190

private theorem h925 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 21 = .A) → (w 22 = .U) → False := by
  intro x0 x1
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  exact h453 d bad x0 x1 u195

private theorem h928 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 21 = .G) → (w 22 = .C) → False := by
  intro x0 x1
  have u195 : (¬ (Compatible (w 21) (w 22))) := fun z => h566 d bad z
  exact h456 d bad x0 x1 u195

private theorem h933 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .U) → (Compatible (w 2) (w 8)) → (w 2 = .A) → (w 7 = .G) → (w 10 = .U) → (w 18 = .A) → (w 19 = .G) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad x3 z)
  have u194 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h449 d bad x7 x0 z)
  have u189 : (Compatible (w 18) (w 22)) := Classical.byContradiction (fun z => h429 d bad x5 x0 z)
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h129 d bad x2 x0 z)
  have u105 : (¬ (Compatible (w 1) (w 19))) := fun z => h489 d bad z u194
  have u123 : (¬ (Compatible (w 3) (w 21))) := fun z => h504 d bad u114 z
  have u7 : (¬ (w 1 = .C)) := fun z => h95 d bad z x6 u105
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h682 d bad z x4 u7)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad u8 z)
  have u103 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h88 d bad u8 u39 z)
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h440 d bad x6 u87 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h168 d bad z u87 u123
  have u117 : (¬ (Compatible (w 3) (w 7))) := fun z => h486 d bad u103 x1 z u189 u191
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h659 d bad x2 u16 z)
  exact h143 d bad u15 x3 u117

private theorem h934 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .C) → (w 19 = .G) → (w 5 = .U) → False := by
  intro x0 x1 x2
  have u25 : (¬ (w 6 = .A)) := fun z => h819 d bad z x2
  have u27 : (¬ (w 6 = .C)) := fun z => h884 d bad z x1
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h861 d bad z u27 u25)
  have u29 : (¬ (w 7 = .A)) := fun z => h827 d bad z u26
  have u41 : (¬ (w 10 = .A)) := fun z => h822 d bad z u26
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad u26 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h592 d bad x2 z
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad x2 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h896 d bad z x0
  have u72 : (¬ (w 17 = .G)) := fun z => h915 d bad x0 z
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h407 d bad x0 x1 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h51 d bad z u72
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u92 : (¬ (w 22 = .G)) := fun z => h653 d bad z u42
  have u91 : (¬ (w 22 = .C)) := fun z => h654 d bad z u42
  have u30 : (¬ (w 7 = .U)) := fun z => h725 d bad u42 z
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h342 d bad u42 u81 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h857 d bad z u42 x0 u29 u73 x1 u10 u81
  have u11 : (¬ (w 2 = .C)) := fun z => h858 d bad z u14 x1 x2
  have u31 : (¬ (w 7 = .C)) := fun z => h860 d bad z x0 x1 x2
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 u31 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad u32 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h888 d bad u32 z
  have u145 : (Compatible (w 7) (w 16)) := Classical.byContradiction (fun z => h256 d bad u32 x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h892 d bad z u39
  have u150 : (¬ (Compatible (w 8) (w 10))) := fun z => h531 d bad u145 z
  have u33 : (¬ (w 8 = .A)) := fun z => h273 d bad z u42 u150
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  have u12 : (¬ (w 2 = .G)) := fun z => h794 d bad z u14 u183 u167 u34 u32
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u108 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h105 d bad u9 u34 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h933 d bad z u108 u9 u32 u42 u73 x1 u81
  have u89 : (w 22 = .A) := Classical.byContradiction (fun z => h23 d bad z u90 u91 u92)
  have u136 : (Compatible (w 5) (w 22)) := Classical.byContradiction (fun z => h218 d bad x2 u89 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h856 d bad u32 u89 z u167 u42 u183 x0
  have u191 : (¬ (Compatible (w 19) (w 21))) := fun z => h514 d bad u136 z
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h682 d bad z u42 u7)
  have u87 : (¬ (w 21 = .C)) := fun z => h440 d bad x1 z u191
  exact h32 d bad u8 u87

private theorem h935 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (w 16 = .G) → (w 6 = .U) → (w 19 = .G) → False := by
  intro x0 x1 x2 x3
  have u43 : (¬ (w 10 = .C)) := fun z => h895 d bad z x1
  have u41 : (¬ (w 10 = .A)) := fun z => h822 d bad z x2
  have u71 : (¬ (w 17 = .C)) := fun z => h916 d bad x1 z
  have u44 : (¬ (w 10 = .G)) := fun z => h52 d bad z u71
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad u42 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h888 d bad x0 z
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h673 d bad u39 u35 z x1 u69)
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h323 d bad u39 x3 z)
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h226 d bad x2 u33 z)
  exact h521 d bad u138 u162

private theorem h936 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .G) → (w 6 = .U) → (w 19 = .G) → False := by
  intro x0 x1 x2
  have u29 : (¬ (w 7 = .A)) := fun z => h827 d bad z x1
  have u41 : (¬ (w 10 = .A)) := fun z => h822 d bad z x1
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad x1 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h895 d bad z x0
  have u71 : (¬ (w 17 = .C)) := fun z => h916 d bad x0 z
  have u44 : (¬ (w 10 = .G)) := fun z => h52 d bad z u71
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u30 : (¬ (w 7 = .U)) := fun z => h725 d bad u42 z
  have u32 : (¬ (w 7 = .G)) := fun z => h935 d bad z x0 x1 x2
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 u30 z u32)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad u31 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h887 d bad u31 z
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h263 d bad u31 x2 z)
  have u145 : (Compatible (w 7) (w 16)) := Classical.byContradiction (fun z => h255 d bad u31 x0 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h891 d bad z u40
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u150 : (¬ (Compatible (w 8) (w 10))) := fun z => h531 d bad u145 z
  have u34 : (¬ (w 8 = .U)) := fun z => h290 d bad z u73 u154
  have u33 : (¬ (w 8 = .A)) := fun z => h273 d bad z u42 u150
  exact h9 d bad u33 u34 u35 u36

private theorem h937 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (w 16 = .U) → (w 19 = .G) → (w 5 = .U) → False := by
  intro x0 x1 x2 x3
  have u25 : (¬ (w 6 = .A)) := fun z => h819 d bad z x3
  have u27 : (¬ (w 6 = .C)) := fun z => h884 d bad z x2
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h861 d bad z u27 u25)
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad u26 z)
  have u182 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h402 d bad x1 u73 z)
  have u166 : (¬ (Compatible (w 10) (w 19))) := fun z => h546 d bad z u182
  have u43 : (¬ (w 10 = .C)) := fun z => h339 d bad z x2 u166
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h716 d bad x1 z u43)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad u44 z)
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h419 d bad u71 x2 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h592 d bad x3 z
  have u5 : (¬ (w 1 = .A)) := fun z => h816 d bad z x3
  have u41 : (¬ (w 10 = .A)) := fun z => h822 d bad z u26
  have u69 : (¬ (w 17 = .A)) := fun z => h914 d bad x1 z
  have u42 : (¬ (w 10 = .U)) := fun z => h50 d bad z u69
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h846 d bad z u42 u41 u5)
  have u9 : (¬ (w 2 = .A)) := fun z => h642 d bad z u6
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z u10 u9
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z u10 u9
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h30 d bad u6 z)
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h246 d bad u26 u85 z)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad x3 z)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h410 d bad x1 u81 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u130 : (Compatible (w 4) (w 19)) := Classical.byContradiction (fun z => h195 d bad u19 x2 z)
  have u122 : (¬ (Compatible (w 3) (w 20))) := fun z => h510 d bad z u130
  have u14 : (¬ (w 3 = .U)) := fun z => h162 d bad z u81 u122
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h137 d bad u13 x3 z)
  have u100 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h74 d bad u6 u13 z)
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h503 d bad z u116 u143 u184 u186
  have u132 : (¬ (Compatible (w 4) (w 22))) := fun z => h480 d bad u100 z
  have u91 : (¬ (w 22 = .C)) := fun z => h132 d bad x0 z u114
  have u92 : (¬ (w 22 = .G)) := fun z => h203 d bad u19 z u132
  exact h831 d bad u44 u91 u92

private theorem h938 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (w 3 = .U) → (w 2 = .C) → (Compatible (w 17) (w 19)) → (Compatible (w 16) (w 20)) → (w 18 = .A) → (w 19 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad x2 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h887 d bad x0 z
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h263 d bad x0 x6 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h891 d bad z u40
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u34 : (¬ (w 8 = .U)) := fun z => h290 d bad z x5 u154
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h111 d bad x2 u40 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h180 d bad u20 x0 z)
  have u118 : (¬ (Compatible (w 3) (w 8))) := fun z => h493 d bad u109 z u126 x4 x3
  exact h146 d bad x1 u33 u118

private theorem h939 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .U) → (w 19 = .G) → (w 5 = .U) → False := by
  intro x0 x1 x2
  have u25 : (¬ (w 6 = .A)) := fun z => h819 d bad z x2
  have u27 : (¬ (w 6 = .C)) := fun z => h884 d bad z x1
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h861 d bad z u27 u25)
  have u29 : (¬ (w 7 = .A)) := fun z => h827 d bad z u26
  have u41 : (¬ (w 10 = .A)) := fun z => h822 d bad z u26
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad u26 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h816 d bad z x2
  have u10 : (¬ (w 2 = .U)) := fun z => h592 d bad x2 z
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad x2 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h914 d bad x0 z
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h410 d bad x0 u81 z)
  have u182 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h402 d bad x0 u73 z)
  have u42 : (¬ (w 10 = .U)) := fun z => h50 d bad z u69
  have u166 : (¬ (Compatible (w 10) (w 19))) := fun z => h546 d bad z u182
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h846 d bad z u42 u41 u5)
  have u43 : (¬ (w 10 = .C)) := fun z => h339 d bad z x1 u166
  have u9 : (¬ (w 2 = .A)) := fun z => h642 d bad z u6
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h716 d bad x0 z u43)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad u44 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h636 d bad z u44
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h419 d bad u71 x1 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h937 d bad z x0 x1 x2
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad u11 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h858 d bad u11 z x1 x2)
  have u110 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h115 d bad u11 u44 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h938 d bad z u14 u11 u186 u184 u73 x1
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad u30 z)
  have u119 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h150 d bad u14 u37 z)
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h313 d bad u37 x0 z)
  have u127 : (¬ (Compatible (w 4) (w 8))) := fun z => h494 d bad u110 u119 z u184 u186
  have u153 : (¬ (Compatible (w 8) (w 17))) := fun z => h542 d bad z u160
  have u35 : (¬ (w 8 = .C)) := fun z => h184 d bad u20 z u127
  exact h668 d bad u44 u153 u29 u35 u31

private theorem h940 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (w 19 = .G) → (w 5 = .U) → False := by
  intro x0 x1 x2
  have u67 : (¬ (w 16 = .C)) := fun z => h934 d bad z x1 x2
  have u25 : (¬ (w 6 = .A)) := fun z => h819 d bad z x2
  have u27 : (¬ (w 6 = .C)) := fun z => h884 d bad z x1
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h861 d bad z u27 u25)
  have u68 : (¬ (w 16 = .G)) := fun z => h936 d bad z u26 x1
  have u66 : (¬ (w 16 = .U)) := fun z => h939 d bad z x1 x2
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z u66 u67 u68)
  have u42 : (¬ (w 10 = .U)) := fun z => h894 d bad z u65
  have u41 : (¬ (w 10 = .A)) := fun z => h822 d bad z u26
  have u141 : (Compatible (w 6) (w 16)) := Classical.byContradiction (fun z => h238 d bad u26 u65 z)
  have u186 : (¬ (Compatible (w 17) (w 19))) := fun z => h528 d bad u141 z
  have u71 : (¬ (w 17 = .C)) := fun z => h419 d bad z x1 u186
  have u44 : (¬ (w 10 = .G)) := fun z => h52 d bad z u71
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad u43 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h816 d bad z x2
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h846 d bad z u42 u41 u5)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h30 d bad u6 z)
  have u90 : (¬ (w 22 = .U)) := fun z => h925 d bad u85 z
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h42 d bad u26 z)
  have u104 : (Compatible (w 1) (w 18)) := Classical.byContradiction (fun z => h90 d bad u6 u73 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h867 d bad u6 z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h858 d bad x0 z x1 x2)
  have u111 : (Compatible (w 2) (w 17)) := Classical.byContradiction (fun z => h119 d bad x0 u72 z)
  have u128 : (Compatible (w 4) (w 10)) := Classical.byContradiction (fun z => h188 d bad u20 u43 z)
  have u123 : (Compatible (w 3) (w 21)) := Classical.byContradiction (fun z => h166 d bad u14 u85 z)
  have u120 : (Compatible (w 3) (w 16)) := Classical.byContradiction (fun z => h154 d bad u14 u65 z)
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h504 d bad z u123
  have u192 : (¬ (Compatible (w 19) (w 22))) := fun z => h487 d bad u104 u111 u120 u128 z
  have u92 : (¬ (w 22 = .G)) := fun z => h131 d bad x0 z u114
  have u91 : (¬ (w 22 = .C)) := fun z => h444 d bad x1 z u192
  exact h23 d bad u89 u90 u91 u92

private theorem h941 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 7 = .G)) → (¬ (w 8 = .C)) → (w 10 = .C) → (w 16 = .A) → (¬ (w 7 = .A)) → False := by
  intro x0 x1 x2 x3 x4
  have u31 : (¬ (w 7 = .C)) := fun z => h745 d bad z x2
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad x4 z u31 x0)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h772 d bad x0 z x1 x4 u31)
  have u145 : (Compatible (w 7) (w 16)) := Classical.byContradiction (fun z => h254 d bad u30 x3 z)
  have u150 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h276 d bad u36 x2 z)
  exact h531 d bad u145 u150

private theorem h942 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 8 = .C)) → (Compatible (w 2) (w 22)) → (Compatible (w 3) (w 5)) → (Compatible (w 6) (w 21)) → (w 16 = .A) → (w 6 = .U) → (w 19 = .G) → (w 20 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u42 : (¬ (w 10 = .U)) := fun z => h894 d bad z x4
  have u41 : (¬ (w 10 = .A)) := fun z => h822 d bad z x5
  have u141 : (Compatible (w 6) (w 16)) := Classical.byContradiction (fun z => h238 d bad x5 x4 z)
  have u186 : (¬ (Compatible (w 17) (w 19))) := fun z => h528 d bad u141 z
  have u71 : (¬ (w 17 = .C)) := fun z => h419 d bad z x6 u186
  have u44 : (¬ (w 10 = .G)) := fun z => h52 d bad z u71
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u29 : (¬ (w 7 = .A)) := fun z => h827 d bad z x5
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h941 d bad z x0 u43 x4 u29)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad u32 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h892 d bad z u39
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h323 d bad u39 x6 z)
  have u138 : (¬ (Compatible (w 6) (w 8))) := fun z => h521 d bad z u162
  have u156 : (¬ (Compatible (w 8) (w 20))) := fun z => h502 d bad x1 x2 x3 z u162
  have u33 : (¬ (w 8 = .A)) := fun z => h226 d bad x5 z u138
  have u34 : (¬ (w 8 = .U)) := fun z => h298 d bad z x7 u156
  exact h9 d bad u33 u34 x0 u36

private theorem h943 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 19 = .U)) → (¬ (w 19 = .A)) → False := by
  intro x0 x1
  have u23 : (¬ (w 5 = .C)) := fun z => h593 d bad z x0 x1
  have u24 : (¬ (w 5 = .G)) := fun z => h596 d bad z x0 x1
  have u21 : (¬ (w 5 = .A)) := fun z => h815 d bad z x0 x1
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u81 : (w 20 = .A) := Classical.byContradiction (fun z => h38 d bad u22 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h592 d bad u22 z
  have u5 : (¬ (w 1 = .A)) := fun z => h816 d bad z u22
  have u25 : (¬ (w 6 = .A)) := fun z => h819 d bad z u22
  have u79 : (¬ (w 19 = .C)) := fun z => h855 d bad z x0 x1
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h20 d bad x1 x0 u79 z)
  have u27 : (¬ (w 6 = .C)) := fun z => h884 d bad z u80
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h861 d bad z u27 u25)
  have u41 : (¬ (w 10 = .A)) := fun z => h822 d bad z u26
  have u67 : (¬ (w 16 = .C)) := fun z => h934 d bad z u80 u22
  have u68 : (¬ (w 16 = .G)) := fun z => h936 d bad z u26 u80
  have u66 : (¬ (w 16 = .U)) := fun z => h939 d bad z u80 u22
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h17 d bad z u66 u67 u68)
  have u42 : (¬ (w 10 = .U)) := fun z => h894 d bad z u65
  have u141 : (Compatible (w 6) (w 16)) := Classical.byContradiction (fun z => h238 d bad u26 u65 z)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h846 d bad z u42 u41 u5)
  have u186 : (¬ (Compatible (w 17) (w 19))) := fun z => h528 d bad u141 z
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h30 d bad u6 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h867 d bad u6 z
  have u9 : (¬ (w 2 = .A)) := fun z => h642 d bad z u6
  have u71 : (¬ (w 17 = .C)) := fun z => h419 d bad z u80 u186
  have u90 : (¬ (w 22 = .U)) := fun z => h925 d bad u85 z
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h246 d bad u26 u85 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z u10 u9
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z u10 u9
  have u44 : (¬ (w 10 = .G)) := fun z => h52 d bad z u71
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad u43 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h940 d bad z u80 u22
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad u12 z)
  have u130 : (Compatible (w 4) (w 19)) := Classical.byContradiction (fun z => h195 d bad u19 u80 z)
  have u122 : (¬ (Compatible (w 3) (w 20))) := fun z => h510 d bad z u130
  have u14 : (¬ (w 3 = .U)) := fun z => h162 d bad z u81 u122
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z u14 u15 u16)
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h137 d bad u13 u22 z)
  have u100 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h74 d bad u6 u13 z)
  have u132 : (¬ (Compatible (w 4) (w 22))) := fun z => h480 d bad u100 z
  have u92 : (¬ (w 22 = .G)) := fun z => h203 d bad u19 z u132
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h23 d bad u89 u90 z u92)
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h132 d bad u12 u91 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h942 d bad z u114 u116 u143 u65 u26 u80 u81)
  have u155 : (Compatible (w 8) (w 19)) := Classical.byContradiction (fun z => h295 d bad u35 u80 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h742 d bad u35 u65 u72 z)
  have u148 : (¬ (Compatible (w 7) (w 20))) := fun z => h501 d bad u114 u116 u143 z u155
  exact h266 d bad u30 u81 u148

private theorem h944 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .G) → (Compatible (w 1) (w 9)) → (¬ (w 3 = .U)) → (Compatible (w 19) (w 21)) → (Compatible (w 18) (w 22)) → (w 7 = .U) → (w 8 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h873 d bad x0 z
  have u108 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h108 d bad x0 x6 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h877 d bad z u19
  have u117 : (¬ (Compatible (w 3) (w 7))) := fun z => h486 d bad x1 u108 z x4 x3
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x2 u15 u16)
  exact h141 d bad u13 x5 u117

private theorem h945 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .A) → (¬ (w 2 = .G)) → (w 20 = .G) → (¬ (w 2 = .A)) → (w 19 = .U) → False := by
  intro x0 x1 x2 x3 x4
  have u10 : (¬ (w 2 = .U)) := fun z => h871 d bad z x0
  have u121 : (Compatible (w 3) (w 19)) := Classical.byContradiction (fun z => h157 d bad x0 x4 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad x3 u10 z x1)
  have u113 : (¬ (Compatible (w 2) (w 20))) := fun z => h498 d bad z u121
  exact h127 d bad u11 x2 u113

private theorem h946 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (¬ (w 3 = .A)) → (¬ (w 3 = .U)) → False := by
  intro x0 x1 x2
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h872 d bad x0 z
  have u15 : (¬ (w 3 = .C)) := fun z => h876 d bad z u20
  exact h4 d bad x1 x2 u15 u16

private theorem h947 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 21 = .A) → (Compatible (w 2) (w 22)) → (w 22 = .C) → (w 8 = .C) → (w 16 = .A) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u131 : (¬ (Compatible (w 4) (w 21))) := fun z => h505 d bad x1 z
  have u123 : (¬ (Compatible (w 3) (w 21))) := fun z => h504 d bad x1 z
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h943 d bad z x5)
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z u78
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z u78
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h43 d bad u27 z)
  have u189 : (Compatible (w 18) (w 22)) := Classical.byContradiction (fun z => h432 d bad u76 x2 z)
  have u42 : (¬ (w 10 = .U)) := fun z => h894 d bad z x4
  have u70 : (¬ (w 17 = .U)) := fun z => h913 d bad x4 z
  have u41 : (¬ (w 10 = .A)) := fun z => h49 d bad z u70
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h405 d bad x4 u78 z)
  have u139 : (¬ (Compatible (w 6) (w 10))) := fun z => h523 d bad z u183
  have u44 : (¬ (w 10 = .G)) := fun z => h231 d bad u27 z u139
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad u43 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h742 d bad x3 x4 u72 z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad u30 z)
  have u81 : (¬ (w 20 = .A)) := fun z => h922 d bad u78 z
  have u22 : (¬ (w 5 = .U)) := fun z => h38 d bad z u81
  have u21 : (¬ (w 5 = .A)) := fun z => h878 d bad z u78
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h438 d bad u78 x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h166 d bad z x0 u123
  have u18 : (¬ (w 4 = .U)) := fun z => h198 d bad z x0 u131
  have u136 : (¬ (Compatible (w 5) (w 22))) := fun z => h514 d bad z u191
  have u9 : (¬ (w 2 = .A)) := fun z => h33 d bad z u18
  have u24 : (¬ (w 5 = .G)) := fun z => h220 d bad z x2 u136
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h39 d bad u23 z)
  have u194 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h452 d bad u84 x2 z)
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h343 d bad u43 u84 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h604 d bad z u21 x5 u194
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h846 d bad z u42 u41 u5)
  have u103 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h86 d bad u6 u37 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h944 d bad z u103 u14 u191 u189 u30 x3
  have u13 : (¬ (w 3 = .A)) := fun z => h945 d bad z u12 u84 u9 u78
  have u11 : (¬ (w 2 = .C)) := fun z => h946 d bad z u13 u14
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h110 d bad u10 u37 z)
  have u130 : (Compatible (w 4) (w 19)) := Classical.byContradiction (fun z => h193 d bad u17 u78 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h177 d bad u17 u30 z)
  have u122 : (¬ (Compatible (w 3) (w 20))) := fun z => h510 d bad z u130
  have u118 : (¬ (Compatible (w 3) (w 8))) := fun z => h492 d bad u109 z u126 u167 u183
  have u15 : (¬ (w 3 = .C)) := fun z => h163 d bad z u84 u122
  have u16 : (¬ (w 3 = .G)) := fun z => h148 d bad z x3 u118
  exact h4 d bad u13 u14 u15 u16

private theorem h948 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .G) → (w 6 = .C) → False := by
  intro x0 x1
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h43 d bad x1 z)
  have u83 : (w 20 = .C) := Classical.byContradiction (fun z => h40 d bad x0 z)
  have u133 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h208 d bad x0 x1 z)
  have u188 : (Compatible (w 18) (w 20)) := Classical.byContradiction (fun z => h428 d bad u76 u83 z)
  exact h512 d bad u133 u188

private theorem h949 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .C) → (w 8 = .C) → (w 16 = .A) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2 x3
  have u42 : (¬ (w 10 = .U)) := fun z => h894 d bad z x2
  have u70 : (¬ (w 17 = .U)) := fun z => h913 d bad x2 z
  have u41 : (¬ (w 10 = .A)) := fun z => h49 d bad z u70
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h943 d bad z x3)
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z u78
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z u78
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h405 d bad x2 u78 z)
  have u139 : (¬ (Compatible (w 6) (w 10))) := fun z => h523 d bad z u183
  have u44 : (¬ (w 10 = .G)) := fun z => h231 d bad u27 z u139
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad u43 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h742 d bad x1 x2 u72 z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad u30 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h878 d bad z u78
  have u81 : (¬ (w 20 = .A)) := fun z => h922 d bad u78 z
  have u22 : (¬ (w 5 = .U)) := fun z => h38 d bad z u81
  have u24 : (¬ (w 5 = .G)) := fun z => h948 d bad z u27
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h39 d bad u23 z)
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h343 d bad u43 u84 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h791 d bad u43 z
  have u90 : (¬ (w 22 = .U)) := fun z => h751 d bad z u43
  have u194 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h452 d bad u84 x0 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h604 d bad z u21 x3 u194
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h846 d bad z u42 u41 u5)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h30 d bad u6 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h642 d bad z u6
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h438 d bad u78 u85 z)
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h947 d bad u85 z x0 x1 x2 x3
  have u136 : (¬ (Compatible (w 5) (w 22))) := fun z => h514 d bad z u191
  have u12 : (¬ (w 2 = .G)) := fun z => h132 d bad z x0 u114
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h589 d bad u22 z u136 u90 u89 u21 u9 u114)
  have u13 : (¬ (w 3 = .A)) := fun z => h945 d bad z u12 u84 u9 u78
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h110 d bad u10 u37 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h875 d bad z u17
  have u130 : (Compatible (w 4) (w 19)) := Classical.byContradiction (fun z => h193 d bad u17 u78 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h177 d bad u17 u30 z)
  have u122 : (¬ (Compatible (w 3) (w 20))) := fun z => h510 d bad z u130
  have u118 : (¬ (Compatible (w 3) (w 8))) := fun z => h492 d bad u109 z u126 u167 u183
  have u15 : (¬ (w 3 = .C)) := fun z => h163 d bad z u84 u122
  have u16 : (¬ (w 3 = .G)) := fun z => h148 d bad z x1 u118
  exact h4 d bad u13 u14 u15 u16

private theorem h950 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .C) → (w 16 = .A) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2
  have u42 : (¬ (w 10 = .U)) := fun z => h894 d bad z x1
  have u70 : (¬ (w 17 = .U)) := fun z => h913 d bad x1 z
  have u41 : (¬ (w 10 = .A)) := fun z => h49 d bad z u70
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h943 d bad z x2)
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z u78
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z u78
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h405 d bad x1 u78 z)
  have u139 : (¬ (Compatible (w 6) (w 10))) := fun z => h523 d bad z u183
  have u44 : (¬ (w 10 = .G)) := fun z => h231 d bad u27 z u139
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u21 : (¬ (w 5 = .A)) := fun z => h878 d bad z u78
  have u81 : (¬ (w 20 = .A)) := fun z => h922 d bad u78 z
  have u22 : (¬ (w 5 = .U)) := fun z => h38 d bad z u81
  have u24 : (¬ (w 5 = .G)) := fun z => h948 d bad z u27
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h39 d bad u23 z)
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h343 d bad u43 u84 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad u43 z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h742 d bad x0 x1 u72 z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad u30 z)
  have u91 : (¬ (w 22 = .C)) := fun z => h949 d bad z x0 x1 x2
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h832 d bad u43 u91 z)
  have u136 : (Compatible (w 5) (w 22)) := Classical.byContradiction (fun z => h219 d bad u23 u92 z)
  have u157 : (Compatible (w 8) (w 22)) := Classical.byContradiction (fun z => h303 d bad x0 u92 z)
  have u191 : (¬ (Compatible (w 19) (w 21))) := fun z => h514 d bad u136 z
  have u85 : (¬ (w 21 = .A)) := fun z => h438 d bad u78 z u191
  have u6 : (¬ (w 1 = .U)) := fun z => h30 d bad z u85
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h845 d bad u43 u6 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h29 d bad u5 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h81 d bad u5 u30 z)
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h325 d bad u37 u86 z)
  exact h485 d bad u102 u157 u163 u167 u183

private theorem h951 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .U) → (¬ (w 8 = .C)) → (w 10 = .C) → (w 16 = .A) → False := by
  intro x0 x1 x2 x3
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h886 d bad x0 z
  have u145 : (Compatible (w 7) (w 16)) := Classical.byContradiction (fun z => h254 d bad x0 x3 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h890 d bad z u37
  have u150 : (¬ (Compatible (w 8) (w 10))) := fun z => h531 d bad u145 z
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d bad u33 u34 x1 z)
  exact h276 d bad u36 x2 u150

private theorem h953 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → (w 6 = .C) → False := by
  intro x0 x1
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h43 d bad x1 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u137 : (Compatible (w 6) (w 7)) := Classical.byContradiction (fun z => h223 d bad x1 x0 z)
  have u161 : (Compatible (w 9) (w 18)) := Classical.byContradiction (fun z => h319 d bad u39 u76 z)
  exact h518 d bad u137 u161

private theorem h954 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (w 8 = .G) → (w 7 = .A) → (Compatible (w 10) (w 20)) → (Compatible (w 16) (w 19)) → (w 19 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u21 : (¬ (w 5 = .A)) := fun z => h878 d bad z x5
  have u81 : (¬ (w 20 = .A)) := fun z => h922 d bad x5 z
  have u22 : (¬ (w 5 = .U)) := fun z => h38 d bad z u81
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z x5
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z x5
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u24 : (¬ (w 5 = .G)) := fun z => h948 d bad z u27
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u112 : (Compatible (w 2) (w 19)) := Classical.byContradiction (fun z => h121 d bad x0 x5 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h707 d bad x0 z x4 x3 x2 x1)
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h495 d bad u112 z
  exact h140 d bad u16 u23 u116

private theorem h955 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → (w 8 = .G) → (w 7 = .A) → (w 10 = .C) → (Compatible (w 16) (w 19)) → (w 19 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad x2 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h878 d bad z x5
  have u81 : (¬ (w 20 = .A)) := fun z => h922 d bad x5 z
  have u22 : (¬ (w 5 = .U)) := fun z => h38 d bad z u81
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z x5
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z x5
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u24 : (¬ (w 5 = .G)) := fun z => h948 d bad z u27
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h39 d bad u23 z)
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h343 d bad x3 u84 z)
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h82 d bad x0 x2 z)
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h438 d bad x5 u85 z)
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h326 d bad u38 u85 z)
  have u157 : (¬ (Compatible (w 8) (w 22))) := fun z => h485 d bad u102 z u163 u167 x4
  have u136 : (¬ (Compatible (w 5) (w 22))) := fun z => h514 d bad z u191
  have u91 : (¬ (w 22 = .C)) := fun z => h304 d bad x1 z u157
  have u92 : (¬ (w 22 = .G)) := fun z => h219 d bad u23 z u136
  exact h832 d bad x3 u91 u92

private theorem h956 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → (w 5 = .C) → False := by
  intro x0 x1
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h39 d bad x1 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u113 : (Compatible (w 2) (w 20)) := Classical.byContradiction (fun z => h127 d bad x0 u84 z)
  have u125 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h176 d bad u20 x1 z)
  exact h499 d bad u113 u125

private theorem h957 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .A) → (¬ (w 19 = .A)) → False := by
  intro x0 x1
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h943 d bad z x1)
  have u21 : (¬ (w 5 = .A)) := fun z => h878 d bad z u78
  have u81 : (¬ (w 20 = .A)) := fun z => h922 d bad u78 z
  have u22 : (¬ (w 5 = .U)) := fun z => h38 d bad z u81
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z u78
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z u78
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u24 : (¬ (w 5 = .G)) := fun z => h948 d bad z u27
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u11 : (¬ (w 2 = .C)) := fun z => h956 d bad z u23
  have u32 : (¬ (w 7 = .G)) := fun z => h953 d bad z u27
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h39 d bad u23 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h43 d bad u27 z)
  have u42 : (¬ (w 10 = .U)) := fun z => h894 d bad z x0
  have u70 : (¬ (w 17 = .U)) := fun z => h913 d bad x0 z
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h405 d bad x0 u78 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h49 d bad z u70
  have u139 : (¬ (Compatible (w 6) (w 10))) := fun z => h523 d bad z u183
  have u44 : (¬ (w 10 = .G)) := fun z => h231 d bad u27 z u139
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad u43 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h745 d bad z u43
  have u134 : (Compatible (w 5) (w 17)) := Classical.byContradiction (fun z => h211 d bad u23 u72 z)
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h343 d bad u43 u84 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h950 d bad z x0 x1
  have u30 : (¬ (w 7 = .U)) := fun z => h951 d bad z u35 u43 x0
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad u29 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h635 d bad u29 z u35)
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h314 d bad u38 x0 z)
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h227 d bad u27 u36 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h954 d bad z u36 u29 u167 u183 u78
  have u6 : (¬ (w 1 = .U)) := fun z => h955 d bad z u36 u29 u43 u183 u78
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h845 d bad u43 u6 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h684 d bad u5 z
  have u194 : (¬ (Compatible (w 20) (w 22))) := fun z => h604 d bad u5 u21 x1 z
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z u10 u9
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z u10 u9
  have u91 : (¬ (w 22 = .C)) := fun z => h452 d bad u84 z u194
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h832 d bad u43 u91 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad u12 z)
  have u129 : (Compatible (w 4) (w 18)) := Classical.byContradiction (fun z => h191 d bad u19 u76 z)
  have u132 : (Compatible (w 4) (w 22)) := Classical.byContradiction (fun z => h203 d bad u19 u92 z)
  have u121 : (¬ (Compatible (w 3) (w 19))) := fun z => h508 d bad z u129 u134 u138 u160
  have u100 : (¬ (Compatible (w 1) (w 3))) := fun z => h480 d bad z u132
  have u13 : (¬ (w 3 = .A)) := fun z => h157 d bad z u78 u121
  have u14 : (¬ (w 3 = .U)) := fun z => h73 d bad u5 z u100
  exact h4 d bad u13 u14 u15 u16

private theorem h958 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .C) → (w 7 = .A) → (w 8 = .G) → (¬ (w 16 = .A)) → False := by
  intro x0 x1 x2 x3
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h895 d bad x0 z
  have u150 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h276 d bad x2 x0 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h915 d bad z u72
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad x3 z u67 u68)
  have u145 : (¬ (Compatible (w 7) (w 16))) := fun z => h531 d bad z u150
  exact h253 d bad x1 u66 u145

private theorem h959 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .G) → (¬ (w 10 = .C)) → (¬ (w 10 = .A)) → (w 19 = .U) → False := by
  intro x0 x1 x2 x3
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z x3
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z x3
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u71 : (¬ (w 17 = .C)) := fun z => h916 d bad x0 z
  have u141 : (Compatible (w 6) (w 16)) := Classical.byContradiction (fun z => h239 d bad u27 x0 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h52 d bad z u71
  have u186 : (¬ (Compatible (w 17) (w 19))) := fun z => h528 d bad u141 z
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad x2 z x1 u44)
  have u69 : (¬ (w 17 = .A)) := fun z => h417 d bad z x3 u186
  exact h50 d bad u42 u69

private theorem h960 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .G) → (w 6 = .C) → False := by
  intro x0 x1
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h43 d bad x1 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h52 d bad x0 z)
  have u139 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h231 d bad x1 x0 z)
  have u185 : (Compatible (w 17) (w 18)) := Classical.byContradiction (fun z => h415 d bad u71 u76 z)
  exact h524 d bad u139 u185

private theorem h961 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .G) → (w 5 = .C) → False := by
  intro x0 x1
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h39 d bad x1 z)
  have u87 : (w 21 = .C) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u101 : (Compatible (w 1) (w 5)) := Classical.byContradiction (fun z => h80 d bad x0 x1 z)
  have u193 : (Compatible (w 20) (w 21)) := Classical.byContradiction (fun z => h448 d bad u84 u87 z)
  exact h483 d bad u101 u193

private theorem h962 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .G) → (w 10 = .C) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2
  have u31 : (¬ (w 7 = .C)) := fun z => h745 d bad z x1
  have u65 : (¬ (w 16 = .A)) := fun z => h957 d bad z x2
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h943 d bad z x2)
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z u78
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z u78
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u32 : (¬ (w 7 = .G)) := fun z => h953 d bad z u27
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h227 d bad u27 x0 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h958 d bad x1 z x0 u65
  have u162 : (¬ (Compatible (w 9) (w 19))) := fun z => h521 d bad u138 z
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u37 : (¬ (w 9 = .A)) := fun z => h321 d bad z u78 u162
  exact h46 d bad u30 u37

private theorem h963 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 8 = .C)) → (¬ (w 8 = .G)) → (¬ (w 7 = .C)) → (¬ (w 7 = .G)) → False := by
  intro x0 x1 x2 x3
  have u29 : (¬ (w 7 = .A)) := fun z => h635 d bad z x1 x0
  exact h772 d bad x3 x1 x0 u29 x2

private theorem h964 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .C) → (¬ (w 19 = .A)) → False := by
  intro x0 x1
  have u65 : (¬ (w 16 = .A)) := fun z => h957 d bad z x1
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h943 d bad z x1)
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z u78
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z u78
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u32 : (¬ (w 7 = .G)) := fun z => h953 d bad z u27
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h43 d bad u27 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad x0 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h895 d bad x0 z
  have u31 : (¬ (w 7 = .C)) := fun z => h745 d bad z x0
  have u67 : (¬ (w 16 = .C)) := fun z => h915 d bad z u72
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u36 : (¬ (w 8 = .G)) := fun z => h962 d bad z x0 x1
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h963 d bad z u36 u31 u32)
  have u153 : (Compatible (w 8) (w 17)) := Classical.byContradiction (fun z => h287 d bad u35 u72 z)
  have u154 : (Compatible (w 8) (w 18)) := Classical.byContradiction (fun z => h291 d bad u35 u76 z)
  have u160 : (¬ (Compatible (w 9) (w 16))) := fun z => h542 d bad u153 z
  have u147 : (¬ (Compatible (w 7) (w 19))) := fun z => h537 d bad z u154
  have u37 : (¬ (w 9 = .A)) := fun z => h313 d bad z u66 u160
  have u29 : (¬ (w 7 = .A)) := fun z => h261 d bad z u78 u147
  have u30 : (¬ (w 7 = .U)) := fun z => h46 d bad z u37
  exact h8 d bad u29 u30 u31 u32

private theorem h967 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (w 10 = .A) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h943 d bad z x2)
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z u78
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z u78
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u44 : (¬ (w 10 = .G)) := fun z => h960 d bad z u27
  have u43 : (¬ (w 10 = .C)) := fun z => h964 d bad z x2
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  have u65 : (¬ (w 16 = .A)) := fun z => h957 d bad z x2
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h43 d bad u27 z)
  have u166 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h337 d bad x1 u78 z)
  have u182 : (¬ (Compatible (w 16) (w 18))) := fun z => h546 d bad u166 z
  have u67 : (¬ (w 16 = .C)) := fun z => h403 d bad z u76 u182
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad x1 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h878 d bad z u78
  have u81 : (¬ (w 20 = .A)) := fun z => h922 d bad u78 z
  have u22 : (¬ (w 5 = .U)) := fun z => h38 d bad z u81
  have u24 : (¬ (w 5 = .G)) := fun z => h948 d bad z u27
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u8 : (¬ (w 1 = .G)) := fun z => h961 d bad z u23
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h720 d bad u8 u44 u43 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad u7 z)
  have u91 : (¬ (w 22 = .C)) := fun z => h928 d bad u88 z
  have u104 : (Compatible (w 1) (w 18)) := Classical.byContradiction (fun z => h91 d bad u7 u76 z)
  have u92 : (¬ (w 22 = .G)) := fun z => h868 d bad u7 z
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u112 : (Compatible (w 2) (w 19)) := Classical.byContradiction (fun z => h121 d bad x0 u78 z)
  have u111 : (Compatible (w 2) (w 17)) := Classical.byContradiction (fun z => h117 d bad x0 u70 z)
  have u128 : (Compatible (w 4) (w 10)) := Classical.byContradiction (fun z => h186 d bad u18 x1 z)
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h495 d bad u112 z
  have u16 : (¬ (w 3 = .G)) := fun z => h140 d bad z u23 u116
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h659 d bad x0 u16 z)
  have u123 : (Compatible (w 3) (w 21)) := Classical.byContradiction (fun z => h167 d bad u15 u88 z)
  have u120 : (Compatible (w 3) (w 16)) := Classical.byContradiction (fun z => h155 d bad u15 u68 z)
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h504 d bad z u123
  have u192 : (¬ (Compatible (w 19) (w 22))) := fun z => h487 d bad u104 u111 u120 u128 z
  have u90 : (¬ (w 22 = .U)) := fun z => h129 d bad x0 z u114
  have u89 : (¬ (w 22 = .A)) := fun z => h442 d bad u78 z u192
  exact h23 d bad u89 u90 u91 u92

private theorem h968 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 7 = .C)) → (¬ (w 7 = .A)) → (¬ (w 8 = .G)) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2 x3
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h943 d bad z x3)
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z u78
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z u78
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u21 : (¬ (w 5 = .A)) := fun z => h878 d bad z u78
  have u81 : (¬ (w 20 = .A)) := fun z => h922 d bad u78 z
  have u22 : (¬ (w 5 = .U)) := fun z => h38 d bad z u81
  have u24 : (¬ (w 5 = .G)) := fun z => h948 d bad z u27
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u8 : (¬ (w 1 = .G)) := fun z => h961 d bad z u23
  have u44 : (¬ (w 10 = .G)) := fun z => h960 d bad z u27
  have u43 : (¬ (w 10 = .C)) := fun z => h964 d bad z x3
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h720 d bad u8 u44 u43 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad u7 z)
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h247 d bad u27 u88 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h757 d bad z u7
  have u11 : (¬ (w 2 = .C)) := fun z => h956 d bad z u23
  have u32 : (¬ (w 7 = .G)) := fun z => h953 d bad z u27
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h39 d bad u23 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h963 d bad z x2 x0 u32)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad x1 z x0 u32)
  have u156 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h299 d bad u35 u84 z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad u30 z)
  have u42 : (¬ (w 10 = .U)) := fun z => h725 d bad z u30
  have u162 : (Compatible (w 9) (w 19)) := Classical.byContradiction (fun z => h321 d bad u37 u78 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u9 : (¬ (w 2 = .A)) := fun z => h967 d bad z u41 x3
  have u13 : (¬ (w 3 = .A)) := fun z => h945 d bad z u12 u84 u9 u78
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h875 d bad z u17
  have u130 : (Compatible (w 4) (w 19)) := Classical.byContradiction (fun z => h193 d bad u17 u78 z)
  have u122 : (¬ (Compatible (w 3) (w 20))) := fun z => h510 d bad z u130
  have u15 : (¬ (w 3 = .C)) := fun z => h163 d bad z u84 u122
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h140 d bad u16 u23 z)
  have u100 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h75 d bad u7 u16 z)
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h502 d bad z u116 u143 u156 u162
  have u132 : (¬ (Compatible (w 4) (w 22))) := fun z => h480 d bad u100 z
  have u89 : (¬ (w 22 = .A)) := fun z => h130 d bad u10 z u114
  have u90 : (¬ (w 22 = .U)) := fun z => h201 d bad u17 z u132
  exact h811 d bad u41 u89 u90

private theorem h969 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .A) → (w 7 = .C) → (¬ (w 8 = .G)) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2 x3
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h891 d bad z u40
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h943 d bad z x3)
  have u21 : (¬ (w 5 = .A)) := fun z => h878 d bad z u78
  have u81 : (¬ (w 20 = .A)) := fun z => h922 d bad u78 z
  have u22 : (¬ (w 5 = .U)) := fun z => h38 d bad z u81
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z u78
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z u78
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u24 : (¬ (w 5 = .G)) := fun z => h948 d bad z u27
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h39 d bad u23 z)
  have u148 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h267 d bad x1 u84 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h961 d bad z u23
  have u44 : (¬ (w 10 = .G)) := fun z => h960 d bad z u27
  have u43 : (¬ (w 10 = .C)) := fun z => h964 d bad z x3
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h720 d bad u8 u44 u43 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad u7 z)
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h247 d bad u27 u88 z)
  have u91 : (¬ (w 22 = .C)) := fun z => h928 d bad u88 z
  have u12 : (¬ (w 2 = .G)) := fun z => h757 d bad z u7
  have u92 : (¬ (w 22 = .G)) := fun z => h868 d bad u7 z
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  have u65 : (¬ (w 16 = .A)) := fun z => h957 d bad z x3
  have u11 : (¬ (w 2 = .C)) := fun z => h956 d bad z u23
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h43 d bad u27 z)
  have u166 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h337 d bad x0 u78 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h967 d bad z x0 x3
  have u182 : (¬ (Compatible (w 16) (w 18))) := fun z => h546 d bad u166 z
  have u13 : (¬ (w 3 = .A)) := fun z => h945 d bad z u12 u84 u9 u78
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u67 : (¬ (w 16 = .C)) := fun z => h403 d bad z u76 u182
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h875 d bad z u17
  have u130 : (Compatible (w 4) (w 19)) := Classical.byContradiction (fun z => h193 d bad u17 u78 z)
  have u145 : (Compatible (w 7) (w 16)) := Classical.byContradiction (fun z => h255 d bad x1 u68 z)
  have u122 : (¬ (Compatible (w 3) (w 20))) := fun z => h510 d bad z u130
  have u150 : (¬ (Compatible (w 8) (w 10))) := fun z => h531 d bad u145 z
  have u15 : (¬ (w 3 = .C)) := fun z => h163 d bad z u84 u122
  have u34 : (¬ (w 8 = .U)) := fun z => h274 d bad z x0 u150
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 x2)
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h140 d bad u16 u23 z)
  have u100 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h75 d bad u7 u16 z)
  have u155 : (Compatible (w 8) (w 19)) := Classical.byContradiction (fun z => h293 d bad u33 u78 z)
  have u132 : (¬ (Compatible (w 4) (w 22))) := fun z => h480 d bad u100 z
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h501 d bad z u116 u143 u148 u155
  have u90 : (¬ (w 22 = .U)) := fun z => h201 d bad u17 z u132
  have u89 : (¬ (w 22 = .A)) := fun z => h130 d bad u10 z u114
  exact h23 d bad u89 u90 u91 u92

private theorem h970 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 2 = .A)) → (¬ (w 10 = .A)) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h943 d bad z x2)
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z u78
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z u78
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u44 : (¬ (w 10 = .G)) := fun z => h960 d bad z u27
  have u43 : (¬ (w 10 = .C)) := fun z => h964 d bad z x2
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad x1 z u43 u44)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad u42 z)
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h417 d bad u69 u78 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h878 d bad z u78
  have u81 : (¬ (w 20 = .A)) := fun z => h922 d bad u78 z
  have u22 : (¬ (w 5 = .U)) := fun z => h38 d bad z u81
  have u24 : (¬ (w 5 = .G)) := fun z => h948 d bad z u27
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h39 d bad u23 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  have u65 : (¬ (w 16 = .A)) := fun z => h957 d bad z x2
  have u68 : (¬ (w 16 = .G)) := fun z => h959 d bad z u43 x1 u78
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h411 d bad u67 u84 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h961 d bad z u23
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h720 d bad u8 u44 u43 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad u7 z)
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h247 d bad u27 u88 z)
  have u91 : (¬ (w 22 = .C)) := fun z => h928 d bad u88 z
  have u12 : (¬ (w 2 = .G)) := fun z => h757 d bad z u7
  have u92 : (¬ (w 22 = .G)) := fun z => h868 d bad u7 z
  have u11 : (¬ (w 2 = .C)) := fun z => h956 d bad z u23
  have u13 : (¬ (w 3 = .A)) := fun z => h945 d bad z u12 u84 x0 u78
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad x0 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h875 d bad z u17
  have u130 : (Compatible (w 4) (w 19)) := Classical.byContradiction (fun z => h193 d bad u17 u78 z)
  have u122 : (¬ (Compatible (w 3) (w 20))) := fun z => h510 d bad z u130
  have u15 : (¬ (w 3 = .C)) := fun z => h163 d bad z u84 u122
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h140 d bad u16 u23 z)
  have u100 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h75 d bad u7 u16 z)
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h503 d bad z u116 u143 u184 u186
  have u132 : (¬ (Compatible (w 4) (w 22))) := fun z => h480 d bad u100 z
  have u89 : (¬ (w 22 = .A)) := fun z => h130 d bad u10 z u114
  have u90 : (¬ (w 22 = .U)) := fun z => h201 d bad u17 z u132
  exact h23 d bad u89 u90 u91 u92

private theorem h971 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → (¬ (w 8 = .G)) → (¬ (w 19 = .A)) → False := by
  intro x0 x1 x2
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h943 d bad z x2)
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z u78
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z u78
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u44 : (¬ (w 10 = .G)) := fun z => h960 d bad z u27
  have u43 : (¬ (w 10 = .C)) := fun z => h964 d bad z x2
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  have u65 : (¬ (w 16 = .A)) := fun z => h957 d bad z x2
  have u21 : (¬ (w 5 = .A)) := fun z => h878 d bad z u78
  have u81 : (¬ (w 20 = .A)) := fun z => h922 d bad u78 z
  have u22 : (¬ (w 5 = .U)) := fun z => h38 d bad z u81
  have u24 : (¬ (w 5 = .G)) := fun z => h948 d bad z u27
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h39 d bad u23 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h891 d bad z u40
  have u41 : (¬ (w 10 = .A)) := fun z => h969 d bad z x0 x1 x2
  have u68 : (¬ (w 16 = .G)) := fun z => h959 d bad z u43 u41 u78
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad u42 z)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h411 d bad u67 u84 z)
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h316 d bad u40 u67 z)
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h417 d bad u69 u78 z)
  have u153 : (¬ (Compatible (w 8) (w 17))) := fun z => h542 d bad z u160
  have u34 : (¬ (w 8 = .U)) := fun z => h286 d bad z u69 u153
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 x1)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h970 d bad z u41 x2)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad u9 z)
  have u112 : (Compatible (w 2) (w 19)) := Classical.byContradiction (fun z => h121 d bad u9 u78 z)
  have u110 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h113 d bad u9 u42 z)
  have u127 : (Compatible (w 4) (w 8)) := Classical.byContradiction (fun z => h182 d bad u18 u33 z)
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h495 d bad u112 z
  have u119 : (¬ (Compatible (w 3) (w 9))) := fun z => h494 d bad u110 z u127 u184 u186
  have u16 : (¬ (w 3 = .G)) := fun z => h140 d bad z u23 u116
  have u15 : (¬ (w 3 = .C)) := fun z => h151 d bad z u40 u119
  exact h659 d bad u9 u16 u15

private theorem h972 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 8 = .G)) → (¬ (w 19 = .A)) → False := by
  intro x0 x1
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h943 d bad z x1)
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z u78
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z u78
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u32 : (¬ (w 7 = .G)) := fun z => h953 d bad z u27
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h43 d bad u27 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h971 d bad z x0 x1
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h963 d bad z x0 u31 u32)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h968 d bad u31 z x0 x1)
  have u154 : (Compatible (w 8) (w 18)) := Classical.byContradiction (fun z => h291 d bad u35 u76 z)
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h261 d bad u29 u78 z)
  exact h537 d bad u147 u154

private theorem h973 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 19 = .A)) → False := by
  intro x0
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h943 d bad z x0)
  have u21 : (¬ (w 5 = .A)) := fun z => h878 d bad z u78
  have u25 : (¬ (w 6 = .A)) := fun z => h882 d bad z u78
  have u73 : (¬ (w 18 = .A)) := fun z => h917 d bad z u78
  have u81 : (¬ (w 20 = .A)) := fun z => h922 d bad u78 z
  have u26 : (¬ (w 6 = .U)) := fun z => h42 d bad z u73
  have u22 : (¬ (w 5 = .U)) := fun z => h38 d bad z u81
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h861 d bad u26 z u25)
  have u24 : (¬ (w 5 = .G)) := fun z => h948 d bad z u27
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h39 d bad u23 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h953 d bad z u27
  have u65 : (¬ (w 16 = .A)) := fun z => h957 d bad z x0
  have u44 : (¬ (w 10 = .G)) := fun z => h960 d bad z u27
  have u43 : (¬ (w 10 = .C)) := fun z => h964 d bad z x0
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h972 d bad z x0)
  have u31 : (¬ (w 7 = .C)) := fun z => h887 d bad z u36
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h227 d bad u27 u36 z)
  have u162 : (¬ (Compatible (w 9) (w 19))) := fun z => h521 d bad u138 z
  have u37 : (¬ (w 9 = .A)) := fun z => h321 d bad z u78 u162
  have u30 : (¬ (w 7 = .U)) := fun z => h46 d bad z u37
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad u29 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h692 d bad u29 z
  have u68 : (¬ (w 16 = .G)) := fun z => h959 d bad z u43 u41 u78
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h970 d bad z u41 x0)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad u42 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad u9 z)
  have u112 : (Compatible (w 2) (w 19)) := Classical.byContradiction (fun z => h121 d bad u9 u78 z)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h109 d bad u9 u38 z)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h411 d bad u67 u84 z)
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h417 d bad u69 u78 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h178 d bad u18 u29 z)
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h495 d bad u112 z
  have u118 : (¬ (Compatible (w 3) (w 8))) := fun z => h493 d bad u109 z u126 u184 u186
  have u16 : (¬ (w 3 = .G)) := fun z => h140 d bad z u23 u116
  have u15 : (¬ (w 3 = .C)) := fun z => h147 d bad z u36 u118
  exact h659 d bad u9 u16 u15

private theorem h974 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .U) → False := by
  intro x0
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  exact h879 d bad x0 u77

private theorem h975 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .U) → False := by
  intro x0
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  exact h883 d bad x0 u77

private theorem h976 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 18 = .U) → False := by
  intro x0
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  exact h918 d bad x0 u77

private theorem h977 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 20 = .U) → False := by
  intro x0
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  exact h921 d bad u77 x0

private theorem h978 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 6 = .A) → False := by
  intro x0
  have u74 : (¬ (w 18 = .U)) := fun z => h976 d bad z
  exact h41 d bad x0 u74

private theorem h979 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .A) → False := by
  intro x0
  have u82 : (¬ (w 20 = .U)) := fun z => h977 d bad z
  exact h37 d bad x0 u82

private theorem h980 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 6 = .C)) → False := by
  intro x0
  have u25 : (¬ (w 6 = .A)) := fun z => h978 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h975 d bad z
  exact h861 d bad u26 x0 u25

private theorem h981 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 18 = .G)) → False := by
  intro x0
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h980 d bad z)
  exact h43 d bad u27 x0

private theorem h983 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 5 = .G) → False := by
  intro x0
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h980 d bad z)
  exact h948 d bad x0 u27

private theorem h984 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .G) → False := by
  intro x0
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h980 d bad z)
  exact h953 d bad x0 u27

private theorem h985 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .G) → False := by
  intro x0
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h980 d bad z)
  exact h960 d bad x0 u27

private theorem h987 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 5 = .C)) → False := by
  intro x0
  have u24 : (¬ (w 5 = .G)) := fun z => h983 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h974 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h979 d bad z
  exact h6 d bad u21 u22 x0 u24

private theorem h988 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 20 = .G)) → False := by
  intro x0
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h987 d bad z)
  exact h39 d bad u23 x0

private theorem h989 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .C) → False := by
  intro x0
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h987 d bad z)
  exact h956 d bad x0 u23

private theorem h990 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .G) → False := by
  intro x0
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h987 d bad z)
  exact h961 d bad x0 u23

private theorem h995 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .A) → (w 10 = .A) → False := by
  intro x0 x1
  have u44 : (¬ (w 10 = .G)) := fun z => h985 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h990 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h980 d bad z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h988 d bad z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h987 d bad z)
  have u66 : (¬ (w 16 = .U)) := fun z => h893 d bad x1 z
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad x1 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h913 d bad z u70
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h418 d bad u70 u77 z)
  have u141 : (¬ (Compatible (w 6) (w 16))) := fun z => h528 d bad z u186
  have u68 : (¬ (w 16 = .G)) := fun z => h239 d bad u27 z u141
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h411 d bad u67 u84 z)
  have u91 : (¬ (w 22 = .C)) := fun z => h688 d bad z x1
  have u92 : (¬ (w 22 = .G)) := fun z => h689 d bad z x1
  have u43 : (¬ (w 10 = .C)) := fun z => h832 d bad z u91 u92
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h720 d bad u8 u44 u43 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad u7 z)
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h247 d bad u27 u88 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h870 d bad x0 z
  have u13 : (¬ (w 3 = .A)) := fun z => h874 d bad z u18
  have u130 : (Compatible (w 4) (w 19)) := Classical.byContradiction (fun z => h194 d bad u18 u77 z)
  have u122 : (¬ (Compatible (w 3) (w 20))) := fun z => h510 d bad z u130
  have u15 : (¬ (w 3 = .C)) := fun z => h163 d bad z u84 u122
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h140 d bad u16 u23 z)
  have u100 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h75 d bad u7 u16 z)
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h503 d bad z u116 u143 u184 u186
  have u132 : (¬ (Compatible (w 4) (w 22))) := fun z => h480 d bad u100 z
  have u90 : (¬ (w 22 = .U)) := fun z => h129 d bad x0 z u114
  have u89 : (¬ (w 22 = .A)) := fun z => h202 d bad u18 z u132
  exact h23 d bad u89 u90 u91 u92

private theorem h996 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 9 = .G) → (¬ (w 8 = .G)) → (w 10 = .A) → False := by
  intro x0 x1 x2
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h980 d bad z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h988 d bad z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h987 d bad z)
  have u11 : (¬ (w 2 = .C)) := fun z => h989 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h985 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h990 d bad z
  have u91 : (¬ (w 22 = .C)) := fun z => h688 d bad z x2
  have u92 : (¬ (w 22 = .G)) := fun z => h689 d bad z x2
  have u43 : (¬ (w 10 = .C)) := fun z => h832 d bad z u91 u92
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h720 d bad u8 u44 u43 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h757 d bad z u7
  have u9 : (¬ (w 2 = .A)) := fun z => h995 d bad z x2
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h875 d bad z u17
  have u13 : (¬ (w 3 = .A)) := fun z => h871 d bad u10 z
  have u112 : (Compatible (w 2) (w 19)) := Classical.byContradiction (fun z => h122 d bad u10 u77 z)
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h495 d bad u112 z
  have u16 : (¬ (w 3 = .G)) := fun z => h140 d bad z u23 u116
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u110 : (Compatible (w 2) (w 10)) := Classical.byContradiction (fun z => h114 d bad u10 x2 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h893 d bad x2 z
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad x2 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h913 d bad z u70
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h418 d bad u70 u77 z)
  have u141 : (¬ (Compatible (w 6) (w 16))) := fun z => h528 d bad z u186
  have u68 : (¬ (w 16 = .G)) := fun z => h239 d bad u27 z u141
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h411 d bad u67 u84 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h891 d bad z x0
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h316 d bad x0 u67 z)
  have u119 : (Compatible (w 3) (w 9)) := Classical.byContradiction (fun z => h151 d bad u15 x0 z)
  have u153 : (¬ (Compatible (w 8) (w 17))) := fun z => h542 d bad z u160
  have u127 : (¬ (Compatible (w 4) (w 8))) := fun z => h494 d bad u110 u119 z u184 u186
  have u33 : (¬ (w 8 = .A)) := fun z => h285 d bad z u70 u153
  have u34 : (¬ (w 8 = .U)) := fun z => h181 d bad u17 z u127
  exact h9 d bad u33 u34 u35 x1

private theorem h997 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 8 = .G)) → (w 10 = .A) → False := by
  intro x0 x1
  have u32 : (¬ (w 7 = .G)) := fun z => h984 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h981 d bad z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  have u29 : (¬ (w 7 = .A)) := fun z => h692 d bad z x1
  have u40 : (¬ (w 9 = .G)) := fun z => h996 d bad z x0 x1
  have u31 : (¬ (w 7 = .C)) := fun z => h47 d bad z u40
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h963 d bad z x0 u31 u32)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u154 : (Compatible (w 8) (w 18)) := Classical.byContradiction (fun z => h291 d bad u35 u76 z)
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h262 d bad u30 u77 z)
  exact h537 d bad u147 u154

private theorem h998 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .A) → False := by
  intro x0
  have u8 : (¬ (w 1 = .G)) := fun z => h990 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h985 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h980 d bad z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h988 d bad z)
  have u11 : (¬ (w 2 = .C)) := fun z => h989 d bad z
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h987 d bad z)
  have u32 : (¬ (w 7 = .G)) := fun z => h984 d bad z
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h49 d bad x0 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h893 d bad x0 z
  have u91 : (¬ (w 22 = .C)) := fun z => h688 d bad z x0
  have u92 : (¬ (w 22 = .G)) := fun z => h689 d bad z x0
  have u29 : (¬ (w 7 = .A)) := fun z => h692 d bad z x0
  have u65 : (¬ (w 16 = .A)) := fun z => h913 d bad z u70
  have u186 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h418 d bad u70 u77 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h832 d bad z u91 u92
  have u141 : (¬ (Compatible (w 6) (w 16))) := fun z => h528 d bad z u186
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h720 d bad u8 u44 u43 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h239 d bad u27 z u141
  have u12 : (¬ (w 2 = .G)) := fun z => h757 d bad z u7
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h17 d bad u65 u66 z u68)
  have u184 : (Compatible (w 16) (w 20)) := Classical.byContradiction (fun z => h411 d bad u67 u84 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h995 d bad z x0
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h871 d bad u10 z
  have u112 : (Compatible (w 2) (w 19)) := Classical.byContradiction (fun z => h122 d bad u10 u77 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h875 d bad z u17
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h495 d bad u112 z
  have u16 : (¬ (w 3 = .G)) := fun z => h140 d bad z u23 u116
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h4 d bad u13 u14 z u16)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h997 d bad z x0)
  have u118 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h147 d bad u15 u36 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h887 d bad z u36
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad u30 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h177 d bad u17 u30 z)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h110 d bad u10 u37 z)
  exact h493 d bad u109 u118 u126 u184 u186

private theorem h999 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (w 8 = .G) → False := by
  intro x0 x1
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h981 d bad z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h980 d bad z)
  have u32 : (¬ (w 7 = .G)) := fun z => h984 d bad z
  have u41 : (¬ (w 10 = .A)) := fun z => h998 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h985 d bad z
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h988 d bad z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  have u11 : (¬ (w 2 = .C)) := fun z => h989 d bad z
  have u31 : (¬ (w 7 = .C)) := fun z => h887 d bad z x1
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h227 d bad u27 x1 z)
  have u162 : (¬ (Compatible (w 9) (w 19))) := fun z => h521 d bad u138 z
  have u38 : (¬ (w 9 = .U)) := fun z => h322 d bad z u77 u162
  have u29 : (¬ (w 7 = .A)) := fun z => h45 d bad z u38
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u42 : (¬ (w 10 = .U)) := fun z => h725 d bad z u30
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad u43 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h915 d bad z u72
  have u68 : (¬ (w 16 = .G)) := fun z => h895 d bad u43 z
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h262 d bad u30 u77 z)
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u35 : (¬ (w 8 = .C)) := fun z => h291 d bad z u76 u154
  have u65 : (¬ (w 16 = .A)) := fun z => h951 d bad u30 u35 u43 z
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h406 d bad u66 u77 z)
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h343 d bad u43 u84 z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad u30 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h873 d bad z x0
  have u122 : (Compatible (w 3) (w 20)) := Classical.byContradiction (fun z => h163 d bad x0 u84 z)
  have u118 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h147 d bad x0 x1 z)
  have u130 : (¬ (Compatible (w 4) (w 19))) := fun z => h510 d bad u122 z
  have u18 : (¬ (w 4 = .U)) := fun z => h194 d bad z u77 u130
  have u9 : (¬ (w 2 = .A)) := fun z => h33 d bad z u18
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h110 d bad u10 u37 z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h177 d bad u17 u30 z)
  exact h492 d bad u109 u118 u126 u167 u183

private theorem h1000 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (¬ (w 3 = .U)) → (¬ (w 3 = .C)) → False := by
  intro x0 x1 x2
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h987 d bad z)
  have u13 : (¬ (w 3 = .A)) := fun z => h871 d bad x0 z
  have u112 : (Compatible (w 2) (w 19)) := Classical.byContradiction (fun z => h122 d bad x0 u77 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 x1 x2 z)
  have u116 : (¬ (Compatible (w 3) (w 5))) := fun z => h495 d bad u112 z
  exact h140 d bad u16 u23 u116

private theorem h1001 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (Compatible (w 2) (w 22))) → (w 3 = .A) → (¬ (w 2 = .A)) → (¬ (w 2 = .U)) → (¬ (w 10 = .U)) → False := by
  intro x0 x1 x2 x3 x4
  have u44 : (¬ (w 10 = .G)) := fun z => h985 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h989 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h974 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h979 d bad z
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  have u41 : (¬ (w 10 = .A)) := fun z => h998 d bad z
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x2 x3 u11 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad u12 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 x4 z u44)
  have u89 : (¬ (w 22 = .A)) := fun z => h791 d bad u43 z
  have u90 : (¬ (w 22 = .U)) := fun z => h751 d bad z u43
  have u91 : (¬ (w 22 = .C)) := fun z => h132 d bad u12 z x0
  have u136 : (Compatible (w 5) (w 22)) := Classical.byContradiction (fun z => h589 d bad u22 x3 z u90 u89 u21 x2 x0)
  have u92 : (w 22 = .G) := Classical.byContradiction (fun z => h832 d bad u43 u91 z)
  have u191 : (¬ (Compatible (w 19) (w 21))) := fun z => h514 d bad u136 z
  have u132 : (Compatible (w 4) (w 22)) := Classical.byContradiction (fun z => h203 d bad u19 u92 z)
  have u86 : (¬ (w 21 = .U)) := fun z => h437 d bad u77 z u191
  have u100 : (¬ (Compatible (w 1) (w 3))) := fun z => h480 d bad z u132
  have u5 : (¬ (w 1 = .A)) := fun z => h29 d bad z u86
  have u6 : (¬ (w 1 = .U)) := fun z => h74 d bad z x1 u100
  exact h846 d bad u6 x4 u41 u5

private theorem h1002 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 2 = .A)) → (¬ (w 3 = .U)) → (w 8 = .G) → False := by
  intro x0 x1 x2
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h980 d bad z)
  have u32 : (¬ (w 7 = .G)) := fun z => h984 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h985 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h989 d bad z
  have u41 : (¬ (w 10 = .A)) := fun z => h998 d bad z
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h988 d bad z)
  have u15 : (¬ (w 3 = .C)) := fun z => h999 d bad z x2
  have u10 : (¬ (w 2 = .U)) := fun z => h1000 d bad z x1 u15
  have u31 : (¬ (w 7 = .C)) := fun z => h887 d bad z x2
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h227 d bad u27 x2 z)
  have u162 : (¬ (Compatible (w 9) (w 19))) := fun z => h521 d bad u138 z
  have u38 : (¬ (w 9 = .U)) := fun z => h322 d bad z u77 u162
  have u29 : (¬ (w 7 = .A)) := fun z => h45 d bad z u38
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u42 : (¬ (w 10 = .U)) := fun z => h725 d bad z u30
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z u10 x0
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x0 u10 u11 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h4 d bad z x1 u15 u16)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h36 d bad u12 z)
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h1001 d bad z u13 x0 u10 u42)
  have u123 : (¬ (Compatible (w 3) (w 21))) := fun z => h504 d bad u114 z
  have u86 : (¬ (w 21 = .U)) := fun z => h165 d bad u13 z u123
  have u5 : (¬ (w 1 = .A)) := fun z => h29 d bad z u86
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h846 d bad z u42 u41 u5)
  have u105 : (Compatible (w 1) (w 19)) := Classical.byContradiction (fun z => h94 d bad u6 u77 z)
  have u100 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h74 d bad u6 u13 z)
  have u194 : (¬ (Compatible (w 20) (w 22))) := fun z => h489 d bad u105 z
  have u132 : (¬ (Compatible (w 4) (w 22))) := fun z => h480 d bad u100 z
  have u91 : (¬ (w 22 = .C)) := fun z => h452 d bad u84 z u194
  have u92 : (¬ (w 22 = .G)) := fun z => h203 d bad u19 z u132
  exact h832 d bad u43 u91 u92

private theorem h1003 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .A) → (w 8 = .G) → False := by
  intro x0 x1
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h988 d bad z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h981 d bad z)
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h980 d bad z)
  have u32 : (¬ (w 7 = .G)) := fun z => h984 d bad z
  have u41 : (¬ (w 10 = .A)) := fun z => h998 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h985 d bad z
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h987 d bad z)
  have u31 : (¬ (w 7 = .C)) := fun z => h887 d bad z x1
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h227 d bad u27 x1 z)
  have u162 : (¬ (Compatible (w 9) (w 19))) := fun z => h521 d bad u138 z
  have u38 : (¬ (w 9 = .U)) := fun z => h322 d bad z u77 u162
  have u29 : (¬ (w 7 = .A)) := fun z => h45 d bad z u38
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u42 : (¬ (w 10 = .U)) := fun z => h725 d bad z u30
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad u43 z)
  have u67 : (¬ (w 16 = .C)) := fun z => h915 d bad z u72
  have u68 : (¬ (w 16 = .G)) := fun z => h895 d bad u43 z
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h262 d bad u30 u77 z)
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u35 : (¬ (w 8 = .C)) := fun z => h291 d bad z u76 u154
  have u65 : (¬ (w 16 = .A)) := fun z => h951 d bad u30 u35 u43 z
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h406 d bad u66 u77 z)
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h343 d bad u43 u84 z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad u30 z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h81 d bad x0 u30 z)
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h437 d bad u77 u86 z)
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h325 d bad u37 u86 z)
  have u136 : (¬ (Compatible (w 5) (w 22))) := fun z => h514 d bad z u191
  have u157 : (¬ (Compatible (w 8) (w 22))) := fun z => h485 d bad u102 z u163 u167 u183
  have u92 : (¬ (w 22 = .G)) := fun z => h219 d bad u23 z u136
  have u91 : (¬ (w 22 = .C)) := fun z => h304 d bad x1 z u157
  exact h832 d bad u43 u91 u92

private theorem h1004 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 8 = .G) → False := by
  intro x0
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h980 d bad z)
  have u32 : (¬ (w 7 = .G)) := fun z => h984 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h985 d bad z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h987 d bad z)
  have u41 : (¬ (w 10 = .A)) := fun z => h998 d bad z
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  have u11 : (¬ (w 2 = .C)) := fun z => h989 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h981 d bad z)
  have u31 : (¬ (w 7 = .C)) := fun z => h887 d bad z x0
  have u138 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h227 d bad u27 x0 z)
  have u162 : (¬ (Compatible (w 9) (w 19))) := fun z => h521 d bad u138 z
  have u38 : (¬ (w 9 = .U)) := fun z => h322 d bad z u77 u162
  have u29 : (¬ (w 7 = .A)) := fun z => h45 d bad z u38
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h46 d bad u30 z)
  have u42 : (¬ (w 10 = .U)) := fun z => h725 d bad z u30
  have u147 : (Compatible (w 7) (w 19)) := Classical.byContradiction (fun z => h262 d bad u30 u77 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u154 : (¬ (Compatible (w 8) (w 18))) := fun z => h537 d bad u147 z
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad u43 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h895 d bad u43 z
  have u35 : (¬ (w 8 = .C)) := fun z => h291 d bad z u76 u154
  have u67 : (¬ (w 16 = .C)) := fun z => h915 d bad z u72
  have u134 : (Compatible (w 5) (w 17)) := Classical.byContradiction (fun z => h211 d bad u23 u72 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h951 d bad u30 u35 u43 z
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u160 : (Compatible (w 9) (w 16)) := Classical.byContradiction (fun z => h313 d bad u37 u66 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h1003 d bad z x0
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h846 d bad z u42 u41 u5)
  have u9 : (¬ (w 2 = .A)) := fun z => h642 d bad z u6
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h1002 d bad u9 z x0)
  have u17 : (¬ (w 4 = .A)) := fun z => h875 d bad u14 z
  have u121 : (Compatible (w 3) (w 19)) := Classical.byContradiction (fun z => h158 d bad u14 u77 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h34 d bad z u17
  have u129 : (¬ (Compatible (w 4) (w 18))) := fun z => h508 d bad u121 z u134 u138 u160
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h191 d bad z u76 u129
  exact h36 d bad u12 u19

private theorem h1005 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .G) → False := by
  intro x0
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h987 d bad z)
  have u8 : (¬ (w 1 = .G)) := fun z => h990 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h985 d bad z
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h988 d bad z)
  have u36 : (¬ (w 8 = .G)) := fun z => h1004 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h981 d bad z)
  have u41 : (¬ (w 10 = .A)) := fun z => h998 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h984 d bad z
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  have u7 : (¬ (w 1 = .C)) := fun z => h868 d bad z x0
  have u42 : (¬ (w 10 = .U)) := fun z => h653 d bad x0 z
  have u136 : (Compatible (w 5) (w 22)) := Classical.byContradiction (fun z => h219 d bad u23 x0 z)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h720 d bad u8 u44 z u7)
  have u191 : (¬ (Compatible (w 19) (w 21))) := fun z => h514 d bad u136 z
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h51 d bad u43 z)
  have u68 : (¬ (w 16 = .G)) := fun z => h895 d bad u43 z
  have u31 : (¬ (w 7 = .C)) := fun z => h745 d bad z u43
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h343 d bad u43 u84 z)
  have u86 : (¬ (w 21 = .U)) := fun z => h437 d bad u77 z u191
  have u67 : (¬ (w 16 = .C)) := fun z => h915 d bad z u72
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h963 d bad z u36 u31 u32)
  have u5 : (¬ (w 1 = .A)) := fun z => h29 d bad z u86
  have u154 : (Compatible (w 8) (w 18)) := Classical.byContradiction (fun z => h291 d bad u35 u76 z)
  have u157 : (Compatible (w 8) (w 22)) := Classical.byContradiction (fun z => h303 d bad u35 x0 z)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h846 d bad z u42 u41 u5)
  have u147 : (¬ (Compatible (w 7) (w 19))) := fun z => h537 d bad z u154
  have u85 : (w 21 = .A) := Classical.byContradiction (fun z => h30 d bad u6 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h262 d bad z u77 u147
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u65 : (¬ (w 16 = .A)) := fun z => h742 d bad u35 z u72 u30
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h45 d bad u29 z)
  have u102 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h82 d bad u6 u29 z)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h17 d bad u65 z u67 u68)
  have u163 : (Compatible (w 9) (w 21)) := Classical.byContradiction (fun z => h326 d bad u38 u85 z)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h406 d bad u66 u77 z)
  exact h485 d bad u102 u157 u163 u167 u183

private theorem h1007 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → (¬ (w 3 = .C)) → False := by
  intro x0 x1
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h1000 d bad x0 z x1)
  exact h875 d bad u14 u17

private theorem h1009 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → (w 22 = .A) → (w 21 = .G) → False := by
  intro x0 x1 x2
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h988 d bad z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  have u122 : (Compatible (w 3) (w 20)) := Classical.byContradiction (fun z => h163 d bad x0 u84 z)
  have u123 : (Compatible (w 3) (w 21)) := Classical.byContradiction (fun z => h167 d bad x0 x2 z)
  have u130 : (¬ (Compatible (w 4) (w 19))) := fun z => h510 d bad u122 z
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h504 d bad z u123
  have u18 : (¬ (w 4 = .U)) := fun z => h194 d bad z u77 u130
  have u10 : (¬ (w 2 = .U)) := fun z => h130 d bad z x1 u114
  have u9 : (¬ (w 2 = .A)) := fun z => h33 d bad z u18
  exact h571 d bad x0 u10 u9

private theorem h1010 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .A) → (w 1 = .C) → False := by
  intro x0 x1
  have u11 : (¬ (w 2 = .C)) := fun z => h989 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h757 d bad z x1
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad x1 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h1009 d bad z x0 u88
  have u10 : (¬ (w 2 = .U)) := fun z => h1007 d bad z u15
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h33 d bad u9 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h659 d bad u9 z u15)
  have u132 : (Compatible (w 4) (w 22)) := Classical.byContradiction (fun z => h202 d bad u18 x0 z)
  have u100 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h75 d bad x1 u16 z)
  exact h480 d bad u100 u132

private theorem h1011 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 8 = .C)) → (Compatible (w 3) (w 5)) → (Compatible (w 2) (w 22)) → (¬ (w 10 = .C)) → False := by
  intro x0 x1 x2 x3
  have u8 : (¬ (w 1 = .G)) := fun z => h990 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h980 d bad z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h981 d bad z)
  have u41 : (¬ (w 10 = .A)) := fun z => h998 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h985 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h984 d bad z
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h988 d bad z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  have u36 : (¬ (w 8 = .G)) := fun z => h1004 d bad z
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 x3
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z x3 u44)
  have u65 : (¬ (w 16 = .A)) := fun z => h894 d bad u42 z
  have u166 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h338 d bad u42 u77 z)
  have u182 : (¬ (Compatible (w 16) (w 18))) := fun z => h546 d bad u166 z
  have u67 : (¬ (w 16 = .C)) := fun z => h403 d bad z u76 u182
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h720 d bad u8 u44 x3 z)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad u7 z)
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h247 d bad u27 u88 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h963 d bad x0 u36 z u32)
  have u148 : (Compatible (w 7) (w 20)) := Classical.byContradiction (fun z => h267 d bad u31 u84 z)
  have u145 : (Compatible (w 7) (w 16)) := Classical.byContradiction (fun z => h255 d bad u31 u68 z)
  have u155 : (¬ (Compatible (w 8) (w 19))) := fun z => h501 d bad x2 x1 u143 u148 z
  have u150 : (¬ (Compatible (w 8) (w 10))) := fun z => h531 d bad u145 z
  have u34 : (¬ (w 8 = .U)) := fun z => h294 d bad z u77 u155
  have u33 : (¬ (w 8 = .A)) := fun z => h273 d bad z u42 u150
  exact h9 d bad u33 u34 x0 u36

private theorem h1012 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 3 = .C)) → (¬ (w 22 = .C)) → False := by
  intro x0 x1
  have u41 : (¬ (w 10 = .A)) := fun z => h998 d bad z
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h980 d bad z)
  have u44 : (¬ (w 10 = .G)) := fun z => h985 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h990 d bad z
  have u92 : (¬ (w 22 = .G)) := fun z => h1005 d bad z
  have u11 : (¬ (w 2 = .C)) := fun z => h989 d bad z
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h987 d bad z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h988 d bad z)
  have u32 : (¬ (w 7 = .G)) := fun z => h984 d bad z
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  have u43 : (¬ (w 10 = .C)) := fun z => h832 d bad z x1 u92
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h720 d bad u8 u44 u43 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h1010 d bad z u7
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d bad u89 z x1 u92)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad u7 z)
  have u143 : (Compatible (w 6) (w 21)) := Classical.byContradiction (fun z => h247 d bad u27 u88 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u30 : (¬ (w 7 = .U)) := fun z => h725 d bad u42 z
  have u12 : (¬ (w 2 = .G)) := fun z => h757 d bad z u7
  have u10 : (¬ (w 2 = .U)) := fun z => h1007 d bad z x0
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h3 d bad z u10 u11 u12)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h659 d bad u9 z x0)
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h129 d bad u9 u90 z)
  have u116 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h140 d bad u16 u23 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h1011 d bad z u116 u114 u43)
  have u40 : (¬ (w 9 = .G)) := fun z => h891 d bad u35 z
  have u156 : (Compatible (w 8) (w 20)) := Classical.byContradiction (fun z => h299 d bad u35 u84 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h47 d bad z u40
  have u162 : (¬ (Compatible (w 9) (w 19))) := fun z => h502 d bad u114 u116 u143 u156 z
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u38 : (¬ (w 9 = .U)) := fun z => h322 d bad z u77 u162
  exact h45 d bad u29 u38

private theorem h1013 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 22 = .C)) → False := by
  intro x0
  have u8 : (¬ (w 1 = .G)) := fun z => h990 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h985 d bad z
  have u41 : (¬ (w 10 = .A)) := fun z => h998 d bad z
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h981 d bad z)
  have u92 : (¬ (w 22 = .G)) := fun z => h1005 d bad z
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  have u11 : (¬ (w 2 = .C)) := fun z => h989 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h832 d bad z x0 u92
  have u66 : (¬ (w 16 = .U)) := fun z => h716 d bad z u44 u43
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h720 d bad u8 u44 u43 z)
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u88 : (w 21 = .G) := Classical.byContradiction (fun z => h31 d bad u7 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h757 d bad z u7
  have u104 : (Compatible (w 1) (w 18)) := Classical.byContradiction (fun z => h91 d bad u7 u76 z)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h50 d bad u42 z)
  have u65 : (¬ (w 16 = .A)) := fun z => h894 d bad u42 z
  have u166 : (Compatible (w 10) (w 19)) := Classical.byContradiction (fun z => h338 d bad u42 u77 z)
  have u182 : (¬ (Compatible (w 16) (w 18))) := fun z => h546 d bad u166 z
  have u67 : (¬ (w 16 = .C)) := fun z => h403 d bad z u76 u182
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h17 d bad u65 u66 u67 z)
  have u89 : (¬ (w 22 = .A)) := fun z => h1010 d bad z u7
  have u90 : (w 22 = .U) := Classical.byContradiction (fun z => h23 d bad u89 z x0 u92)
  have u192 : (Compatible (w 19) (w 22)) := Classical.byContradiction (fun z => h441 d bad u77 u90 z)
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h1012 d bad z x0)
  have u120 : (Compatible (w 3) (w 16)) := Classical.byContradiction (fun z => h155 d bad u15 u68 z)
  have u123 : (Compatible (w 3) (w 21)) := Classical.byContradiction (fun z => h167 d bad u15 u88 z)
  have u114 : (¬ (Compatible (w 2) (w 22))) := fun z => h504 d bad z u123
  have u9 : (¬ (w 2 = .A)) := fun z => h129 d bad z u90 u114
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h3 d bad u9 z u11 u12)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h34 d bad u10 z)
  have u111 : (Compatible (w 2) (w 17)) := Classical.byContradiction (fun z => h118 d bad u10 u69 z)
  have u128 : (Compatible (w 4) (w 10)) := Classical.byContradiction (fun z => h185 d bad u17 u42 z)
  exact h487 d bad u104 u111 u120 u128 u192

private theorem h1015 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 21 = .G) → False := by
  intro x0
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h1013 d bad z)
  exact h928 d bad x0 u91

private theorem h1017 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 10 = .U) → False := by
  intro x0
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h1013 d bad z)
  exact h654 d bad u91 x0

private theorem h1018 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (Compatible (w 18) (w 22))) → False := by
  intro x0
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h1013 d bad z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h981 d bad z)
  exact h432 d bad u76 u91 x0

private theorem h1019 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (Compatible (w 20) (w 22))) → False := by
  intro x0
  have u91 : (w 22 = .C) := Classical.byContradiction (fun z => h1013 d bad z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h988 d bad z)
  exact h452 d bad u84 u91 x0

private theorem h1020 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .C) → False := by
  intro x0
  have u88 : (¬ (w 21 = .G)) := fun z => h1015 d bad z
  exact h31 d bad x0 u88

private theorem h1022 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 10 = .C)) → False := by
  intro x0
  have u42 : (¬ (w 10 = .U)) := fun z => h1017 d bad z
  have u41 : (¬ (w 10 = .A)) := fun z => h998 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h985 d bad z
  exact h11 d bad u41 u42 x0 u44

private theorem h1024 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 1) (w 19)) → False := by
  intro x0
  have u194 : (Compatible (w 20) (w 22)) := Classical.byContradiction (fun z => h1019 d bad z)
  exact h489 d bad x0 u194

private theorem h1025 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .U) → False := by
  intro x0
  have u7 : (¬ (w 1 = .C)) := fun z => h1020 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h990 d bad z
  exact h681 d bad x0 u8 u7

private theorem h1026 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 17 = .G)) → False := by
  intro x0
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h1022 d bad z)
  exact h51 d bad u43 x0

private theorem h1027 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .G) → False := by
  intro x0
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h1022 d bad z)
  exact h895 d bad u43 x0

private theorem h1028 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .C) → False := by
  intro x0
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h1022 d bad z)
  exact h745 d bad x0 u43

private theorem h1029 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 22 = .A) → False := by
  intro x0
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h1022 d bad z)
  exact h791 d bad u43 x0

private theorem h1030 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (Compatible (w 10) (w 20))) → False := by
  intro x0
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h1022 d bad z)
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h988 d bad z)
  exact h343 d bad u43 u84 x0

private theorem h1031 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 1 = .U) → False := by
  intro x0
  have u105 : (¬ (Compatible (w 1) (w 19))) := fun z => h1024 d bad z
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  exact h94 d bad x0 u77 u105

private theorem h1032 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .C) → False := by
  intro x0
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h1026 d bad z)
  exact h915 d bad x0 u72

private theorem h1035 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 8 = .C)) → False := by
  intro x0
  have u31 : (¬ (w 7 = .C)) := fun z => h1028 d bad z
  have u36 : (¬ (w 8 = .G)) := fun z => h1004 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h984 d bad z
  exact h963 d bad x0 u36 u31 u32

private theorem h1036 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 1 = .A)) → False := by
  intro x0
  have u89 : (¬ (w 22 = .A)) := fun z => h1029 d bad z
  have u90 : (¬ (w 22 = .U)) := fun z => h1025 d bad z
  have u6 : (¬ (w 1 = .U)) := fun z => h1031 d bad z
  exact h606 d bad u89 x0 u90 u6

private theorem h1038 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (Compatible (w 8) (w 18))) → False := by
  intro x0
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h1035 d bad z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h981 d bad z)
  exact h291 d bad u35 u76 x0

private theorem h1041 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 21 = .U)) → False := by
  intro x0
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1036 d bad z)
  exact h29 d bad u5 x0

private theorem h1042 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 2 = .U) → False := by
  intro x0
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1036 d bad z)
  exact h684 d bad u5 x0

private theorem h1044 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 7) (w 19)) → False := by
  intro x0
  have u154 : (Compatible (w 8) (w 18)) := Classical.byContradiction (fun z => h1038 d bad z)
  exact h537 d bad x0 u154

private theorem h1047 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (Compatible (w 19) (w 21))) → False := by
  intro x0
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h1041 d bad z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  exact h437 d bad u77 u86 x0

private theorem h1048 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 7 = .U) → False := by
  intro x0
  have u147 : (¬ (Compatible (w 7) (w 19))) := fun z => h1044 d bad z
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  exact h262 d bad x0 u77 u147

private theorem h1049 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 5) (w 22)) → False := by
  intro x0
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h1047 d bad z)
  exact h514 d bad x0 u191

private theorem h1051 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 16 = .A) → False := by
  intro x0
  have u30 : (¬ (w 7 = .U)) := fun z => h1048 d bad z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h1035 d bad z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h1026 d bad z)
  exact h742 d bad u35 x0 u72 u30

private theorem h1052 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 7 = .A)) → False := by
  intro x0
  have u30 : (¬ (w 7 = .U)) := fun z => h1048 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h984 d bad z
  have u31 : (¬ (w 7 = .C)) := fun z => h1028 d bad z
  exact h8 d bad x0 u30 u31 u32

private theorem h1053 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 16 = .U)) → False := by
  intro x0
  have u65 : (¬ (w 16 = .A)) := fun z => h1051 d bad z
  have u68 : (¬ (w 16 = .G)) := fun z => h1027 d bad z
  have u67 : (¬ (w 16 = .C)) := fun z => h1032 d bad z
  exact h17 d bad u65 x0 u67 u68

private theorem h1054 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 9 = .U)) → False := by
  intro x0
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h1052 d bad z)
  exact h45 d bad u29 x0

private theorem h1059 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (Compatible (w 16) (w 19))) → False := by
  intro x0
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h1053 d bad z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  exact h406 d bad u66 u77 x0

private theorem h1062 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (Compatible (w 1) (w 9))) → False := by
  intro x0
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h1054 d bad z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h1036 d bad z)
  exact h85 d bad u5 u38 x0

private theorem h1070 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 2 = .A)) → False := by
  intro x0
  have u11 : (¬ (w 2 = .C)) := fun z => h989 d bad z
  have u89 : (¬ (w 22 = .A)) := fun z => h1029 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h974 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h979 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h1042 d bad z
  have u136 : (¬ (Compatible (w 5) (w 22))) := fun z => h1049 d bad z
  have u90 : (¬ (w 22 = .U)) := fun z => h1025 d bad z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h1035 d bad z)
  have u189 : (Compatible (w 18) (w 22)) := Classical.byContradiction (fun z => h1018 d bad z)
  have u103 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h1062 d bad z)
  have u191 : (Compatible (w 19) (w 21)) := Classical.byContradiction (fun z => h1047 d bad z)
  have u86 : (w 21 = .U) := Classical.byContradiction (fun z => h1041 d bad z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h1052 d bad z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x0 u10 u11 z)
  have u16 : (¬ (w 3 = .G)) := fun z => h619 d bad z u10 x0
  have u15 : (¬ (w 3 = .C)) := fun z => h571 d bad z u10 x0
  have u114 : (Compatible (w 2) (w 22)) := Classical.byContradiction (fun z => h589 d bad u22 u10 u136 u90 u89 u21 x0 z)
  have u108 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h108 d bad u12 u35 z)
  have u123 : (¬ (Compatible (w 3) (w 21))) := fun z => h504 d bad u114 z
  have u117 : (¬ (Compatible (w 3) (w 7))) := fun z => h486 d bad u103 u108 z u189 u191
  have u13 : (¬ (w 3 = .A)) := fun z => h165 d bad z u86 u123
  have u14 : (¬ (w 3 = .U)) := fun z => h142 d bad z u29 u117
  exact h4 d bad u13 u14 u15 u16

private theorem h1071 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (w 4 = .U)) → False := by
  intro x0
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h1070 d bad z)
  exact h33 d bad u9 x0

private theorem h1073 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (Compatible (w 2) (w 9))) → False := by
  intro x0
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h1070 d bad z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h1054 d bad z)
  exact h109 d bad u9 u38 x0

private theorem h1075 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (Compatible (w 4) (w 19))) → False := by
  intro x0
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h1071 d bad z)
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h973 d bad z)
  exact h194 d bad u18 u77 x0

private theorem h1076 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (¬ (Compatible (w 4) (w 7))) → False := by
  intro x0
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h1071 d bad z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h1052 d bad z)
  exact h178 d bad u18 u29 x0

private theorem h1077 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 3) (w 8)) → False := by
  intro x0
  have u109 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h1073 d bad z)
  have u183 : (Compatible (w 16) (w 19)) := Classical.byContradiction (fun z => h1059 d bad z)
  have u126 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h1076 d bad z)
  have u167 : (Compatible (w 10) (w 20)) := Classical.byContradiction (fun z => h1030 d bad z)
  exact h492 d bad u109 x0 u126 u167 u183

private theorem h1079 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (Compatible (w 3) (w 20)) → False := by
  intro x0
  have u130 : (Compatible (w 4) (w 19)) := Classical.byContradiction (fun z => h1075 d bad z)
  exact h510 d bad x0 u130

private theorem h1080 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .G) → False := by
  intro x0
  have u118 : (¬ (Compatible (w 3) (w 8))) := fun z => h1077 d bad z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h1035 d bad z)
  exact h148 d bad x0 u35 u118

private theorem h1081 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : (w 3 = .C) → False := by
  intro x0
  have u122 : (¬ (Compatible (w 3) (w 20))) := fun z => h1079 d bad z
  have u84 : (w 20 = .G) := Classical.byContradiction (fun z => h988 d bad z)
  exact h163 d bad x0 u84 u122

private theorem h1082 {w : Sequence 24} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) : False := by
  have u16 : (¬ (w 3 = .G)) := fun z => h1080 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h1081 d bad z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h1070 d bad z)
  exact h659 d bad u9 u16 u15

theorem law {w : Sequence 24} (d : UniqueDesigns w target) : ¬ (ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 10)) := h1082 d
#print axioms law
end ChainMiddle
