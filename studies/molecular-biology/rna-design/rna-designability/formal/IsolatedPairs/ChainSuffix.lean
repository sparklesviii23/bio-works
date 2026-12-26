import IsolatedPairs.RivalList
import IsolatedPairs.Eligible
import IsolatedPairs.ExchangeColor
open RNA
namespace ChainSuffix
set_option autoImplicit false
set_option maxHeartbeats 0
set_option maxRecDepth 32000
macro "edge!" i:num j:num : term => `((⟨$i,$j,by decide⟩ : Arc 20))
def target : SecondaryStructure 20 := RivalList.make [edge! 0 19, edge! 1 17, edge! 2 4, edge! 5 16, edge! 6 14, edge! 7 9, edge! 10 13] (by decide)
private theorem h1 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 0 = .A)) → (¬ (w 0 = .U)) → (¬ (w 0 = .C)) → (¬ (w 0 = .G)) → False := fun a b c d => by cases eq : w 0 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h2 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 1 = .A)) → (¬ (w 1 = .U)) → (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → False := fun a b c d => by cases eq : w 1 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h3 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 2 = .A)) → (¬ (w 2 = .U)) → (¬ (w 2 = .C)) → (¬ (w 2 = .G)) → False := fun a b c d => by cases eq : w 2 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h4 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 3 = .A)) → (¬ (w 3 = .U)) → (¬ (w 3 = .C)) → (¬ (w 3 = .G)) → False := fun a b c d => by cases eq : w 3 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h6 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 5 = .A)) → (¬ (w 5 = .U)) → (¬ (w 5 = .C)) → (¬ (w 5 = .G)) → False := fun a b c d => by cases eq : w 5 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h7 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 6 = .A)) → (¬ (w 6 = .U)) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → False := fun a b c d => by cases eq : w 6 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h8 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 7 = .A)) → (¬ (w 7 = .U)) → (¬ (w 7 = .C)) → (¬ (w 7 = .G)) → False := fun a b c d => by cases eq : w 7 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h9 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 8 = .A)) → (¬ (w 8 = .U)) → (¬ (w 8 = .C)) → (¬ (w 8 = .G)) → False := fun a b c d => by cases eq : w 8 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h11 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 10 = .A)) → (¬ (w 10 = .U)) → (¬ (w 10 = .C)) → (¬ (w 10 = .G)) → False := fun a b c d => by cases eq : w 10 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h12 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 11 = .A)) → (¬ (w 11 = .U)) → (¬ (w 11 = .C)) → (¬ (w 11 = .G)) → False := fun a b c d => by cases eq : w 11 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h13 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 12 = .A)) → (¬ (w 12 = .U)) → (¬ (w 12 = .C)) → (¬ (w 12 = .G)) → False := fun a b c d => by cases eq : w 12 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h16 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 15 = .A)) → (¬ (w 15 = .U)) → (¬ (w 15 = .C)) → (¬ (w 15 = .G)) → False := fun a b c d => by cases eq : w 15 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h19 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 18 = .A)) → (¬ (w 18 = .U)) → (¬ (w 18 = .C)) → (¬ (w 18 = .G)) → False := fun a b c d => by cases eq : w 18 <;> first | exact a eq | exact b eq | exact c eq | exact d eq

private theorem h21 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .A) → (¬ (w 19 = .U)) → False := fun a b => b ((d.1 (edge! 0 19) (by decide) : w 19 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h22 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .U) → (¬ (w 19 = .A)) → False := fun a b => b ((d.1 (edge! 0 19) (by decide) : w 19 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h23 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .C) → (¬ (w 19 = .G)) → False := fun a b => b ((d.1 (edge! 0 19) (by decide) : w 19 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h24 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .G) → (¬ (w 19 = .C)) → False := fun a b => b ((d.1 (edge! 0 19) (by decide) : w 19 = (w 0).comp).trans (congrArg Nucleotide.comp a))

private theorem h25 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .A) → (¬ (w 17 = .U)) → False := fun a b => b ((d.1 (edge! 1 17) (by decide) : w 17 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h26 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .U) → (¬ (w 17 = .A)) → False := fun a b => b ((d.1 (edge! 1 17) (by decide) : w 17 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h27 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .C) → (¬ (w 17 = .G)) → False := fun a b => b ((d.1 (edge! 1 17) (by decide) : w 17 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h28 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .G) → (¬ (w 17 = .C)) → False := fun a b => b ((d.1 (edge! 1 17) (by decide) : w 17 = (w 1).comp).trans (congrArg Nucleotide.comp a))

private theorem h29 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .A) → (¬ (w 4 = .U)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h30 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .U) → (¬ (w 4 = .A)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h31 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .C) → (¬ (w 4 = .G)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h32 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .G) → (¬ (w 4 = .C)) → False := fun a b => b ((d.1 (edge! 2 4) (by decide) : w 4 = (w 2).comp).trans (congrArg Nucleotide.comp a))

private theorem h33 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .A) → (¬ (w 16 = .U)) → False := fun a b => b ((d.1 (edge! 5 16) (by decide) : w 16 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h34 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .U) → (¬ (w 16 = .A)) → False := fun a b => b ((d.1 (edge! 5 16) (by decide) : w 16 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h35 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .C) → (¬ (w 16 = .G)) → False := fun a b => b ((d.1 (edge! 5 16) (by decide) : w 16 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h36 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .G) → (¬ (w 16 = .C)) → False := fun a b => b ((d.1 (edge! 5 16) (by decide) : w 16 = (w 5).comp).trans (congrArg Nucleotide.comp a))

private theorem h37 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .A) → (¬ (w 14 = .U)) → False := fun a b => b ((d.1 (edge! 6 14) (by decide) : w 14 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h38 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .U) → (¬ (w 14 = .A)) → False := fun a b => b ((d.1 (edge! 6 14) (by decide) : w 14 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h39 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .C) → (¬ (w 14 = .G)) → False := fun a b => b ((d.1 (edge! 6 14) (by decide) : w 14 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h40 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .G) → (¬ (w 14 = .C)) → False := fun a b => b ((d.1 (edge! 6 14) (by decide) : w 14 = (w 6).comp).trans (congrArg Nucleotide.comp a))

private theorem h41 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .A) → (¬ (w 9 = .U)) → False := fun a b => b ((d.1 (edge! 7 9) (by decide) : w 9 = (w 7).comp).trans (congrArg Nucleotide.comp a))

private theorem h42 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .U) → (¬ (w 9 = .A)) → False := fun a b => b ((d.1 (edge! 7 9) (by decide) : w 9 = (w 7).comp).trans (congrArg Nucleotide.comp a))

private theorem h43 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .C) → (¬ (w 9 = .G)) → False := fun a b => b ((d.1 (edge! 7 9) (by decide) : w 9 = (w 7).comp).trans (congrArg Nucleotide.comp a))

private theorem h44 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .G) → (¬ (w 9 = .C)) → False := fun a b => b ((d.1 (edge! 7 9) (by decide) : w 9 = (w 7).comp).trans (congrArg Nucleotide.comp a))

private theorem h45 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (¬ (w 13 = .U)) → False := fun a b => b ((d.1 (edge! 10 13) (by decide) : w 13 = (w 10).comp).trans (congrArg Nucleotide.comp a))

private theorem h46 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .U) → (¬ (w 13 = .A)) → False := fun a b => b ((d.1 (edge! 10 13) (by decide) : w 13 = (w 10).comp).trans (congrArg Nucleotide.comp a))

private theorem h47 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .C) → (¬ (w 13 = .G)) → False := fun a b => b ((d.1 (edge! 10 13) (by decide) : w 13 = (w 10).comp).trans (congrArg Nucleotide.comp a))

private theorem h48 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .G) → (¬ (w 13 = .C)) → False := fun a b => b ((d.1 (edge! 10 13) (by decide) : w 13 = (w 10).comp).trans (congrArg Nucleotide.comp a))

private theorem h51 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .C) → (w 1 = .G) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h52 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .G) → (w 1 = .C) → (¬ (Compatible (w 0) (w 1))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h53 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .A) → (w 18 = .U) → (¬ (Compatible (w 0) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h54 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .U) → (w 18 = .A) → (¬ (Compatible (w 0) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h55 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .C) → (w 18 = .G) → (¬ (Compatible (w 0) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h56 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .G) → (w 18 = .C) → (¬ (Compatible (w 0) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h57 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .A) → (w 2 = .U) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h58 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .U) → (w 2 = .A) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h59 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .C) → (w 2 = .G) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h60 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .G) → (w 2 = .C) → (¬ (Compatible (w 1) (w 2))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h61 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .A) → (w 3 = .U) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h62 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .U) → (w 3 = .A) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h63 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .C) → (w 3 = .G) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h64 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .G) → (w 3 = .C) → (¬ (Compatible (w 1) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h68 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .G) → (w 5 = .C) → (¬ (Compatible (w 1) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h69 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .A) → (w 7 = .U) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h70 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .U) → (w 7 = .A) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h71 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .C) → (w 7 = .G) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h72 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .G) → (w 7 = .C) → (¬ (Compatible (w 1) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h73 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .A) → (w 9 = .U) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h74 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .U) → (w 9 = .A) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h75 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .C) → (w 9 = .G) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h76 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .G) → (w 9 = .C) → (¬ (Compatible (w 1) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h77 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .A) → (w 15 = .U) → (¬ (Compatible (w 1) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h78 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .U) → (w 15 = .A) → (¬ (Compatible (w 1) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h79 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .C) → (w 15 = .G) → (¬ (Compatible (w 1) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h80 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .G) → (w 15 = .C) → (¬ (Compatible (w 1) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h81 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .A) → (w 18 = .U) → (¬ (Compatible (w 1) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h82 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .U) → (w 18 = .A) → (¬ (Compatible (w 1) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h83 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .C) → (w 18 = .G) → (¬ (Compatible (w 1) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h84 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .G) → (w 18 = .C) → (¬ (Compatible (w 1) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h85 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .A) → (w 3 = .U) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h86 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .U) → (w 3 = .A) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h87 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .C) → (w 3 = .G) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h88 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .G) → (w 3 = .C) → (¬ (Compatible (w 2) (w 3))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h89 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .A) → (w 8 = .U) → (¬ (Compatible (w 2) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h90 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .U) → (w 8 = .A) → (¬ (Compatible (w 2) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h91 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .C) → (w 8 = .G) → (¬ (Compatible (w 2) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h92 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .G) → (w 8 = .C) → (¬ (Compatible (w 2) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h93 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .A) → (w 9 = .U) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h94 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .U) → (w 9 = .A) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h95 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .C) → (w 9 = .G) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h96 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .G) → (w 9 = .C) → (¬ (Compatible (w 2) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h97 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .A) → (w 15 = .U) → (¬ (Compatible (w 2) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h98 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .U) → (w 15 = .A) → (¬ (Compatible (w 2) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h99 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .C) → (w 15 = .G) → (¬ (Compatible (w 2) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h100 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .G) → (w 15 = .C) → (¬ (Compatible (w 2) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h101 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .A) → (w 16 = .U) → (¬ (Compatible (w 2) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h102 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .U) → (w 16 = .A) → (¬ (Compatible (w 2) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h103 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .C) → (w 16 = .G) → (¬ (Compatible (w 2) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h104 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .G) → (w 16 = .C) → (¬ (Compatible (w 2) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h105 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .A) → (w 18 = .U) → (¬ (Compatible (w 2) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h106 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .U) → (w 18 = .A) → (¬ (Compatible (w 2) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h107 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .C) → (w 18 = .G) → (¬ (Compatible (w 2) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h108 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .G) → (w 18 = .C) → (¬ (Compatible (w 2) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h109 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .A) → (w 4 = .U) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h110 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .U) → (w 4 = .A) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h111 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .C) → (w 4 = .G) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h112 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .G) → (w 4 = .C) → (¬ (Compatible (w 3) (w 4))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h113 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .A) → (w 5 = .U) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h114 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .U) → (w 5 = .A) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h115 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .C) → (w 5 = .G) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h116 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .G) → (w 5 = .C) → (¬ (Compatible (w 3) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h117 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .A) → (w 7 = .U) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h118 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .U) → (w 7 = .A) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h119 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .C) → (w 7 = .G) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h120 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .G) → (w 7 = .C) → (¬ (Compatible (w 3) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h121 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .A) → (w 8 = .U) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h122 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .U) → (w 8 = .A) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h123 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .C) → (w 8 = .G) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h124 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .G) → (w 8 = .C) → (¬ (Compatible (w 3) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h125 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .A) → (w 14 = .U) → (¬ (Compatible (w 3) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h126 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .U) → (w 14 = .A) → (¬ (Compatible (w 3) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h127 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .C) → (w 14 = .G) → (¬ (Compatible (w 3) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h128 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .G) → (w 14 = .C) → (¬ (Compatible (w 3) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h129 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .A) → (w 15 = .U) → (¬ (Compatible (w 3) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h130 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .U) → (w 15 = .A) → (¬ (Compatible (w 3) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h131 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .C) → (w 15 = .G) → (¬ (Compatible (w 3) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h132 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .G) → (w 15 = .C) → (¬ (Compatible (w 3) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h133 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .A) → (w 16 = .U) → (¬ (Compatible (w 3) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h134 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .U) → (w 16 = .A) → (¬ (Compatible (w 3) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h135 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .C) → (w 16 = .G) → (¬ (Compatible (w 3) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h136 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .G) → (w 16 = .C) → (¬ (Compatible (w 3) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h137 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .A) → (w 17 = .U) → (¬ (Compatible (w 3) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h138 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .U) → (w 17 = .A) → (¬ (Compatible (w 3) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h139 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .C) → (w 17 = .G) → (¬ (Compatible (w 3) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h140 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .G) → (w 17 = .C) → (¬ (Compatible (w 3) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h144 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .G) → (w 18 = .C) → (¬ (Compatible (w 3) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h145 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .A) → (w 5 = .U) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h146 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .U) → (w 5 = .A) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h147 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .C) → (w 5 = .G) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h148 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .G) → (w 5 = .C) → (¬ (Compatible (w 4) (w 5))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h149 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .A) → (w 7 = .U) → (¬ (Compatible (w 4) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h150 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .U) → (w 7 = .A) → (¬ (Compatible (w 4) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h151 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .C) → (w 7 = .G) → (¬ (Compatible (w 4) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h152 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .G) → (w 7 = .C) → (¬ (Compatible (w 4) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h153 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .A) → (w 14 = .U) → (¬ (Compatible (w 4) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h154 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .U) → (w 14 = .A) → (¬ (Compatible (w 4) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h155 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .C) → (w 14 = .G) → (¬ (Compatible (w 4) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h156 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .G) → (w 14 = .C) → (¬ (Compatible (w 4) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h157 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .A) → (w 15 = .U) → (¬ (Compatible (w 4) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h158 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .U) → (w 15 = .A) → (¬ (Compatible (w 4) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h159 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .C) → (w 15 = .G) → (¬ (Compatible (w 4) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h160 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .G) → (w 15 = .C) → (¬ (Compatible (w 4) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h161 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .A) → (w 17 = .U) → (¬ (Compatible (w 4) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h162 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .U) → (w 17 = .A) → (¬ (Compatible (w 4) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h163 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .C) → (w 17 = .G) → (¬ (Compatible (w 4) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h164 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .G) → (w 17 = .C) → (¬ (Compatible (w 4) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h165 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .A) → (w 18 = .U) → (¬ (Compatible (w 4) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h166 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .U) → (w 18 = .A) → (¬ (Compatible (w 4) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h167 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .C) → (w 18 = .G) → (¬ (Compatible (w 4) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h168 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 4 = .G) → (w 18 = .C) → (¬ (Compatible (w 4) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h169 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .A) → (w 6 = .U) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h170 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .U) → (w 6 = .A) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h171 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .C) → (w 6 = .G) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h172 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .G) → (w 6 = .C) → (¬ (Compatible (w 5) (w 6))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h173 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .A) → (w 12 = .U) → (¬ (Compatible (w 5) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h174 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .U) → (w 12 = .A) → (¬ (Compatible (w 5) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h175 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .C) → (w 12 = .G) → (¬ (Compatible (w 5) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h176 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .G) → (w 12 = .C) → (¬ (Compatible (w 5) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h177 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .A) → (w 15 = .U) → (¬ (Compatible (w 5) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h178 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .U) → (w 15 = .A) → (¬ (Compatible (w 5) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h179 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .C) → (w 15 = .G) → (¬ (Compatible (w 5) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h180 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .G) → (w 15 = .C) → (¬ (Compatible (w 5) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h181 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .A) → (w 18 = .U) → (¬ (Compatible (w 5) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h182 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .U) → (w 18 = .A) → (¬ (Compatible (w 5) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h183 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .C) → (w 18 = .G) → (¬ (Compatible (w 5) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h184 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .G) → (w 18 = .C) → (¬ (Compatible (w 5) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h185 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .A) → (w 7 = .U) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h186 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .U) → (w 7 = .A) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h187 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .C) → (w 7 = .G) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h188 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .G) → (w 7 = .C) → (¬ (Compatible (w 6) (w 7))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h189 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .A) → (w 8 = .U) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h190 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .U) → (w 8 = .A) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h191 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .C) → (w 8 = .G) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h192 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .G) → (w 8 = .C) → (¬ (Compatible (w 6) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h193 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .A) → (w 10 = .U) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h194 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .U) → (w 10 = .A) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h195 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .C) → (w 10 = .G) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h196 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .G) → (w 10 = .C) → (¬ (Compatible (w 6) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h197 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .A) → (w 11 = .U) → (¬ (Compatible (w 6) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h198 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .U) → (w 11 = .A) → (¬ (Compatible (w 6) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h199 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .C) → (w 11 = .G) → (¬ (Compatible (w 6) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h200 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .G) → (w 11 = .C) → (¬ (Compatible (w 6) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h201 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .A) → (w 12 = .U) → (¬ (Compatible (w 6) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h202 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .U) → (w 12 = .A) → (¬ (Compatible (w 6) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h203 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .C) → (w 12 = .G) → (¬ (Compatible (w 6) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h204 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .G) → (w 12 = .C) → (¬ (Compatible (w 6) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h205 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .A) → (w 15 = .U) → (¬ (Compatible (w 6) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h206 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .U) → (w 15 = .A) → (¬ (Compatible (w 6) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h207 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .C) → (w 15 = .G) → (¬ (Compatible (w 6) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h208 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .G) → (w 15 = .C) → (¬ (Compatible (w 6) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h209 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .A) → (w 8 = .U) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h210 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .U) → (w 8 = .A) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h211 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .C) → (w 8 = .G) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h212 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .G) → (w 8 = .C) → (¬ (Compatible (w 7) (w 8))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h213 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .A) → (w 11 = .U) → (¬ (Compatible (w 7) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h214 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .U) → (w 11 = .A) → (¬ (Compatible (w 7) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h215 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .C) → (w 11 = .G) → (¬ (Compatible (w 7) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h216 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .G) → (w 11 = .C) → (¬ (Compatible (w 7) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h217 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .A) → (w 12 = .U) → (¬ (Compatible (w 7) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h218 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .U) → (w 12 = .A) → (¬ (Compatible (w 7) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h219 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .C) → (w 12 = .G) → (¬ (Compatible (w 7) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h220 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .G) → (w 12 = .C) → (¬ (Compatible (w 7) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h221 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .A) → (w 13 = .U) → (¬ (Compatible (w 7) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h222 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .U) → (w 13 = .A) → (¬ (Compatible (w 7) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h223 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .C) → (w 13 = .G) → (¬ (Compatible (w 7) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h224 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .G) → (w 13 = .C) → (¬ (Compatible (w 7) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h225 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .A) → (w 15 = .U) → (¬ (Compatible (w 7) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h226 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .U) → (w 15 = .A) → (¬ (Compatible (w 7) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h227 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .C) → (w 15 = .G) → (¬ (Compatible (w 7) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h228 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .G) → (w 15 = .C) → (¬ (Compatible (w 7) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h229 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .A) → (w 9 = .U) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h230 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .U) → (w 9 = .A) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h231 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .C) → (w 9 = .G) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h232 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .G) → (w 9 = .C) → (¬ (Compatible (w 8) (w 9))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h233 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .A) → (w 10 = .U) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h234 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .U) → (w 10 = .A) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h235 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .C) → (w 10 = .G) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h236 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .G) → (w 10 = .C) → (¬ (Compatible (w 8) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h237 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .A) → (w 11 = .U) → (¬ (Compatible (w 8) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h238 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .U) → (w 11 = .A) → (¬ (Compatible (w 8) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h239 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .C) → (w 11 = .G) → (¬ (Compatible (w 8) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h240 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .G) → (w 11 = .C) → (¬ (Compatible (w 8) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h245 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .A) → (w 13 = .U) → (¬ (Compatible (w 8) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h246 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .U) → (w 13 = .A) → (¬ (Compatible (w 8) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h247 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .C) → (w 13 = .G) → (¬ (Compatible (w 8) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h248 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .G) → (w 13 = .C) → (¬ (Compatible (w 8) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h249 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .A) → (w 14 = .U) → (¬ (Compatible (w 8) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h250 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .U) → (w 14 = .A) → (¬ (Compatible (w 8) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h251 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .C) → (w 14 = .G) → (¬ (Compatible (w 8) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h252 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .G) → (w 14 = .C) → (¬ (Compatible (w 8) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h253 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .A) → (w 15 = .U) → (¬ (Compatible (w 8) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h254 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .U) → (w 15 = .A) → (¬ (Compatible (w 8) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h255 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .C) → (w 15 = .G) → (¬ (Compatible (w 8) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h256 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .G) → (w 15 = .C) → (¬ (Compatible (w 8) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h257 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .A) → (w 18 = .U) → (¬ (Compatible (w 8) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h258 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .U) → (w 18 = .A) → (¬ (Compatible (w 8) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h259 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .C) → (w 18 = .G) → (¬ (Compatible (w 8) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h260 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .G) → (w 18 = .C) → (¬ (Compatible (w 8) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h261 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .A) → (w 10 = .U) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h262 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .U) → (w 10 = .A) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h263 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .C) → (w 10 = .G) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h264 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .G) → (w 10 = .C) → (¬ (Compatible (w 9) (w 10))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h265 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .A) → (w 11 = .U) → (¬ (Compatible (w 9) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h266 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .U) → (w 11 = .A) → (¬ (Compatible (w 9) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h267 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .C) → (w 11 = .G) → (¬ (Compatible (w 9) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h268 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .G) → (w 11 = .C) → (¬ (Compatible (w 9) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h269 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .A) → (w 12 = .U) → (¬ (Compatible (w 9) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h270 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .U) → (w 12 = .A) → (¬ (Compatible (w 9) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h271 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .C) → (w 12 = .G) → (¬ (Compatible (w 9) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h272 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .G) → (w 12 = .C) → (¬ (Compatible (w 9) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h273 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .A) → (w 14 = .U) → (¬ (Compatible (w 9) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h274 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .U) → (w 14 = .A) → (¬ (Compatible (w 9) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h275 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .C) → (w 14 = .G) → (¬ (Compatible (w 9) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h276 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .G) → (w 14 = .C) → (¬ (Compatible (w 9) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h277 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .A) → (w 15 = .U) → (¬ (Compatible (w 9) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h278 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .U) → (w 15 = .A) → (¬ (Compatible (w 9) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h279 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .C) → (w 15 = .G) → (¬ (Compatible (w 9) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h280 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .G) → (w 15 = .C) → (¬ (Compatible (w 9) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h281 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .A) → (w 17 = .U) → (¬ (Compatible (w 9) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h282 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .U) → (w 17 = .A) → (¬ (Compatible (w 9) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h283 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .C) → (w 17 = .G) → (¬ (Compatible (w 9) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h284 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .G) → (w 17 = .C) → (¬ (Compatible (w 9) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h285 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (w 11 = .U) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h286 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .U) → (w 11 = .A) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h287 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .C) → (w 11 = .G) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h288 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .G) → (w 11 = .C) → (¬ (Compatible (w 10) (w 11))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h289 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (w 12 = .U) → (¬ (Compatible (w 10) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h290 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .U) → (w 12 = .A) → (¬ (Compatible (w 10) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h291 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .C) → (w 12 = .G) → (¬ (Compatible (w 10) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h292 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .G) → (w 12 = .C) → (¬ (Compatible (w 10) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h293 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (w 15 = .U) → (¬ (Compatible (w 10) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h294 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .U) → (w 15 = .A) → (¬ (Compatible (w 10) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h295 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .C) → (w 15 = .G) → (¬ (Compatible (w 10) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h296 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .G) → (w 15 = .C) → (¬ (Compatible (w 10) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h297 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (w 16 = .U) → (¬ (Compatible (w 10) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h298 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .U) → (w 16 = .A) → (¬ (Compatible (w 10) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h299 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .C) → (w 16 = .G) → (¬ (Compatible (w 10) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h300 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .G) → (w 16 = .C) → (¬ (Compatible (w 10) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h301 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .A) → (w 12 = .U) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h303 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .C) → (w 12 = .G) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h304 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .G) → (w 12 = .C) → (¬ (Compatible (w 11) (w 12))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h305 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .A) → (w 13 = .U) → (¬ (Compatible (w 11) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h306 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .U) → (w 13 = .A) → (¬ (Compatible (w 11) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h307 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .C) → (w 13 = .G) → (¬ (Compatible (w 11) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h308 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .G) → (w 13 = .C) → (¬ (Compatible (w 11) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h309 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .A) → (w 14 = .U) → (¬ (Compatible (w 11) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h310 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .U) → (w 14 = .A) → (¬ (Compatible (w 11) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h311 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .C) → (w 14 = .G) → (¬ (Compatible (w 11) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h312 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .G) → (w 14 = .C) → (¬ (Compatible (w 11) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h313 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .A) → (w 15 = .U) → (¬ (Compatible (w 11) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h314 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .U) → (w 15 = .A) → (¬ (Compatible (w 11) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h315 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .C) → (w 15 = .G) → (¬ (Compatible (w 11) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h316 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .G) → (w 15 = .C) → (¬ (Compatible (w 11) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h317 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .A) → (w 13 = .U) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h318 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .U) → (w 13 = .A) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h319 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .C) → (w 13 = .G) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h320 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .G) → (w 13 = .C) → (¬ (Compatible (w 12) (w 13))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h321 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .A) → (w 14 = .U) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h322 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .U) → (w 14 = .A) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h323 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .C) → (w 14 = .G) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h324 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .G) → (w 14 = .C) → (¬ (Compatible (w 12) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h325 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .A) → (w 15 = .U) → (¬ (Compatible (w 12) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h326 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .U) → (w 15 = .A) → (¬ (Compatible (w 12) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h327 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .C) → (w 15 = .G) → (¬ (Compatible (w 12) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h328 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .G) → (w 15 = .C) → (¬ (Compatible (w 12) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h329 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 13 = .A) → (w 14 = .U) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h330 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 13 = .U) → (w 14 = .A) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h331 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 13 = .C) → (w 14 = .G) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h332 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 13 = .G) → (w 14 = .C) → (¬ (Compatible (w 13) (w 14))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h333 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 13 = .A) → (w 15 = .U) → (¬ (Compatible (w 13) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h334 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 13 = .U) → (w 15 = .A) → (¬ (Compatible (w 13) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h335 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 13 = .C) → (w 15 = .G) → (¬ (Compatible (w 13) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h336 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 13 = .G) → (w 15 = .C) → (¬ (Compatible (w 13) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h337 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 14 = .A) → (w 15 = .U) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h338 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 14 = .U) → (w 15 = .A) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h339 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 14 = .C) → (w 15 = .G) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h340 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 14 = .G) → (w 15 = .C) → (¬ (Compatible (w 14) (w 15))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h341 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 14 = .A) → (w 16 = .U) → (¬ (Compatible (w 14) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h342 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 14 = .U) → (w 16 = .A) → (¬ (Compatible (w 14) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h343 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 14 = .C) → (w 16 = .G) → (¬ (Compatible (w 14) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h344 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 14 = .G) → (w 16 = .C) → (¬ (Compatible (w 14) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h345 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 14 = .A) → (w 18 = .U) → (¬ (Compatible (w 14) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h346 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 14 = .U) → (w 18 = .A) → (¬ (Compatible (w 14) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h347 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 14 = .C) → (w 18 = .G) → (¬ (Compatible (w 14) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h348 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 14 = .G) → (w 18 = .C) → (¬ (Compatible (w 14) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h349 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .A) → (w 16 = .U) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h350 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .U) → (w 16 = .A) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h351 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .C) → (w 16 = .G) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h352 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .G) → (w 16 = .C) → (¬ (Compatible (w 15) (w 16))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h353 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .A) → (w 17 = .U) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h354 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .U) → (w 17 = .A) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h355 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .C) → (w 17 = .G) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h356 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .G) → (w 17 = .C) → (¬ (Compatible (w 15) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h357 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .A) → (w 18 = .U) → (¬ (Compatible (w 15) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h364 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 16 = .G) → (w 17 = .C) → (¬ (Compatible (w 16) (w 17))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h365 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 16 = .A) → (w 18 = .U) → (¬ (Compatible (w 16) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h366 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 16 = .U) → (w 18 = .A) → (¬ (Compatible (w 16) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h367 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 16 = .C) → (w 18 = .G) → (¬ (Compatible (w 16) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h368 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 16 = .G) → (w 18 = .C) → (¬ (Compatible (w 16) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h369 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 17 = .A) → (w 18 = .U) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h370 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 17 = .U) → (w 18 = .A) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h371 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 17 = .C) → (w 18 = .G) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h372 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 17 = .G) → (w 18 = .C) → (¬ (Compatible (w 17) (w 18))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h375 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 17 = .C) → (w 19 = .G) → (¬ (Compatible (w 17) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h376 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 17 = .G) → (w 19 = .C) → (¬ (Compatible (w 17) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h377 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .A) → (w 19 = .U) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h378 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .U) → (w 19 = .A) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h379 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .C) → (w 19 = .G) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h380 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .G) → (w 19 = .C) → (¬ (Compatible (w 18) (w 19))) → False := fun a b c => c (by rw [a,b]; decide)

private theorem h381 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .A) → (w 5 = .A) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h382 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .A) → (w 5 = .U) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h383 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .U) → (w 5 = .A) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h384 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .U) → (w 5 = .U) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h385 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .C) → (w 5 = .C) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h386 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .C) → (w 5 = .G) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h387 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .G) → (w 5 = .C) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h388 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .G) → (w 5 = .G) → False := fun p q => by simp [p,q,ExchangeColor.family] at bad

private theorem h389 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 0) (w 1)) → (Compatible (w 17) (w 19)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 0 1, edge! 17 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h390 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 0) (w 18)) → False := by
  intro z0
  apply RivalList.ban d [edge! 0 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h393 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 1) (w 2)) → (Compatible (w 4) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 2, edge! 4 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h396 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 1) (w 3)) → (Compatible (w 4) (w 18)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 3, edge! 4 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h397 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 1) (w 5)) → (Compatible (w 15) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 5, edge! 15 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h399 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 1) (w 5)) → (Compatible (w 16) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 5, edge! 16 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h401 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 1) (w 7)) → (Compatible (w 8) (w 18)) → (Compatible (w 9) (w 17)) → (Compatible (w 10) (w 16)) → (Compatible (w 11) (w 15)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 1 7, edge! 8 18, edge! 9 17, edge! 10 16, edge! 11 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h402 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 1) (w 9)) → (Compatible (w 2) (w 8)) → (Compatible (w 3) (w 7)) → (Compatible (w 14) (w 18)) → (Compatible (w 15) (w 17)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 1 9, edge! 2 8, edge! 3 7, edge! 14 18, edge! 15 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h403 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 1) (w 15)) → (Compatible (w 16) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 15, edge! 16 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h404 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 1) (w 15)) → (Compatible (w 16) (w 18)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 1 15, edge! 16 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h405 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 1) (w 18)) → False := by
  intro z0
  apply RivalList.ban d [edge! 1 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h406 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 2) (w 3)) → False := by
  intro z0
  apply RivalList.ban d [edge! 2 3] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h407 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 2) (w 9)) → (Compatible (w 3) (w 8)) → (Compatible (w 4) (w 7)) → (Compatible (w 10) (w 16)) → (Compatible (w 11) (w 15)) → False := by
  intro z0 z1 z2 z3 z4
  apply RivalList.ban d [edge! 2 9, edge! 3 8, edge! 4 7, edge! 10 16, edge! 11 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl <;> assumption

private theorem h408 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 2) (w 15)) → (Compatible (w 3) (w 5)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 15, edge! 3 5] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h409 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 2) (w 15)) → (Compatible (w 3) (w 14)) → (Compatible (w 5) (w 12)) → (Compatible (w 6) (w 11)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 2 15, edge! 3 14, edge! 5 12, edge! 6 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h413 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 2) (w 16)) → (Compatible (w 4) (w 5)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 16, edge! 4 5] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h415 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 2) (w 18)) → (Compatible (w 3) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 2 18, edge! 3 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h417 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 3) (w 4)) → False := by
  intro z0
  apply RivalList.ban d [edge! 3 4] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h419 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 3) (w 15)) → (Compatible (w 4) (w 14)) → (Compatible (w 5) (w 12)) → (Compatible (w 6) (w 11)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 3 15, edge! 4 14, edge! 5 12, edge! 6 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h421 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 3) (w 16)) → (Compatible (w 4) (w 15)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 16, edge! 4 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h422 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 3) (w 18)) → (Compatible (w 4) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 3 18, edge! 4 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h423 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 5) (w 6)) → (Compatible (w 14) (w 16)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 5 6, edge! 14 16] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h424 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 5) (w 12)) → (Compatible (w 6) (w 11)) → (Compatible (w 14) (w 18)) → (Compatible (w 15) (w 17)) → False := by
  intro z0 z1 z2 z3
  apply RivalList.ban d [edge! 5 12, edge! 6 11, edge! 14 18, edge! 15 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl <;> assumption

private theorem h425 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 5) (w 15)) → False := by
  intro z0
  apply RivalList.ban d [edge! 5 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h426 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 5) (w 18)) → (Compatible (w 15) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 5 18, edge! 15 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h427 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 5) (w 18)) → (Compatible (w 16) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 5 18, edge! 16 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h428 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 6) (w 7)) → (Compatible (w 8) (w 14)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 7, edge! 8 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h429 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 6) (w 7)) → (Compatible (w 8) (w 15)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 7, edge! 8 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h430 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 6) (w 7)) → (Compatible (w 9) (w 14)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 7, edge! 9 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h432 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 6) (w 8)) → (Compatible (w 9) (w 11)) → (Compatible (w 12) (w 15)) → False := by
  intro z0 z1 z2
  apply RivalList.ban d [edge! 6 8, edge! 9 11, edge! 12 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl <;> assumption

private theorem h434 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 6) (w 8)) → (Compatible (w 9) (w 15)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 8, edge! 9 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h439 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 6) (w 10)) → (Compatible (w 13) (w 14)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 10, edge! 13 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h440 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 6) (w 10)) → (Compatible (w 13) (w 15)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 10, edge! 13 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h442 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 6) (w 11)) → (Compatible (w 12) (w 15)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 11, edge! 12 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h444 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 6) (w 11)) → (Compatible (w 13) (w 15)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 11, edge! 13 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h446 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 6) (w 12)) → (Compatible (w 13) (w 15)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 6 12, edge! 13 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h447 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 6) (w 15)) → False := by
  intro z0
  apply RivalList.ban d [edge! 6 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h448 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 7) (w 8)) → False := by
  intro z0
  apply RivalList.ban d [edge! 7 8] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h449 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 7) (w 11)) → (Compatible (w 8) (w 10)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 7 11, edge! 8 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h451 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 7) (w 12)) → (Compatible (w 8) (w 10)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 7 12, edge! 8 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h452 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 7) (w 12)) → (Compatible (w 8) (w 11)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 7 12, edge! 8 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h455 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 7) (w 13)) → (Compatible (w 8) (w 10)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 7 13, edge! 8 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h458 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 7) (w 13)) → (Compatible (w 9) (w 10)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 7 13, edge! 9 10] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h460 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 7) (w 13)) → (Compatible (w 9) (w 12)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 7 13, edge! 9 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h461 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 7) (w 15)) → (Compatible (w 8) (w 11)) → (Compatible (w 12) (w 14)) → False := by
  intro z0 z1 z2
  apply RivalList.ban d [edge! 7 15, edge! 8 11, edge! 12 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl <;> assumption

private theorem h462 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 7) (w 15)) → (Compatible (w 8) (w 14)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 7 15, edge! 8 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h463 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 7) (w 15)) → (Compatible (w 9) (w 14)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 7 15, edge! 9 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h464 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 8) (w 9)) → False := by
  intro z0
  apply RivalList.ban d [edge! 8 9] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h469 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 8) (w 13)) → (Compatible (w 9) (w 11)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 8 13, edge! 9 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h470 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 8) (w 13)) → (Compatible (w 9) (w 12)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 8 13, edge! 9 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h471 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 8) (w 15)) → (Compatible (w 9) (w 11)) → (Compatible (w 12) (w 14)) → False := by
  intro z0 z1 z2
  apply RivalList.ban d [edge! 8 15, edge! 9 11, edge! 12 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl <;> assumption

private theorem h473 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 10) (w 11)) → False := by
  intro z0
  apply RivalList.ban d [edge! 10 11] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h474 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 10) (w 12)) → False := by
  intro z0
  apply RivalList.ban d [edge! 10 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h475 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 10) (w 15)) → (Compatible (w 11) (w 14)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 10 15, edge! 11 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h476 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 10) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 10 15, edge! 12 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h478 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 11) (w 12)) → False := by
  intro z0
  apply RivalList.ban d [edge! 11 12] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h479 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 11) (w 13)) → False := by
  intro z0
  apply RivalList.ban d [edge! 11 13] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h480 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 11) (w 15)) → (Compatible (w 12) (w 14)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 11 15, edge! 12 14] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h482 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 12) (w 13)) → False := by
  intro z0
  apply RivalList.ban d [edge! 12 13] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h484 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 14) (w 15)) → False := by
  intro z0
  apply RivalList.ban d [edge! 14 15] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h485 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 15) (w 16)) → False := by
  intro z0
  apply RivalList.ban d [edge! 15 16] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h486 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 15) (w 18)) → (Compatible (w 16) (w 17)) → False := by
  intro z0 z1
  apply RivalList.ban d [edge! 15 18, edge! 16 17] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl <;> assumption

private theorem h487 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 17) (w 18)) → False := by
  intro z0
  apply RivalList.ban d [edge! 17 18] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h488 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 18) (w 19)) → False := by
  intro z0
  apply RivalList.ban d [edge! 18 19] (by decide) (by decide) (by decide) (by decide)
  intro a h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl <;> assumption

private theorem h492 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .C) → (¬ (w 2 = .U)) → (¬ (w 2 = .A)) → False := by
  intro x0 x1 x2
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h88 d bad z x0 u90
  have u20 : (¬ (w 4 = .G)) := fun z => h111 d bad x0 z u96
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad x2 x1 z u12)
  exact h31 d bad u11 u20

private theorem h495 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 2 = .A)) → (¬ (w 3 = .A)) → (¬ (w 3 = .U)) → (¬ (w 2 = .U)) → False := by
  intro x0 x1 x2 x3
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u15 : (¬ (w 3 = .C)) := fun z => h492 d bad z x3 x0
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad x1 x2 u15 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h87 d bad z u16 u90
  have u19 : (¬ (w 4 = .C)) := fun z => h112 d bad u16 z u96
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x0 x3 u11 z)
  exact h32 d bad u12 u19

private theorem h498 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .C) → (w 18 = .A) → False := by
  intro x0 x1
  have u82 : (¬ (Compatible (w 0) (w 18))) := fun z => h390 d bad z
  have u163 : (¬ (Compatible (w 18) (w 19))) := fun z => h488 d bad z
  have u78 : (¬ (w 19 = .U)) := fun z => h377 d bad x1 z u163
  have u1 : (¬ (w 0 = .A)) := fun z => h21 d bad z u78
  have u2 : (¬ (w 0 = .U)) := fun z => h54 d bad z x1 u82
  have u3 : (¬ (w 0 = .C)) := fun z => h385 d bad z x0
  have u4 : (¬ (w 0 = .G)) := fun z => h387 d bad z x0
  exact h1 d bad u1 u2 u3 u4

private theorem h506 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .C) → (¬ (w 18 = .U)) → (¬ (w 18 = .A)) → (¬ (w 15 = .A)) → (¬ (w 2 = .A)) → (¬ (Compatible (w 4) (w 15))) → (¬ (Compatible (w 2) (w 18))) → (¬ (Compatible (w 5) (w 18))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h179 d bad x0 z u113
  have u76 : (¬ (w 18 = .G)) := fun z => h183 d bad x0 z x7
  have u63 : (¬ (w 15 = .C)) := fun z => h351 d bad z u68 u156
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h19 d bad x2 x1 z u76)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad x3 z u63 u64)
  have u12 : (¬ (w 2 = .G)) := fun z => h108 d bad z u75 x6
  have u17 : (¬ (w 4 = .A)) := fun z => h157 d bad z u62 x5
  have u10 : (¬ (w 2 = .U)) := fun z => h30 d bad z u17
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad x4 u10 z u12)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h31 d bad u11 z)
  have u94 : (Compatible (w 2) (w 16)) := Classical.byContradiction (fun z => h103 d bad u11 u68 z)
  have u105 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h148 d bad u20 x0 z)
  exact h413 d bad u94 u105

private theorem h508 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .C) → (¬ (w 0 = .U)) → (¬ (w 0 = .A)) → False := by
  intro x0 x1 x2
  have u82 : (¬ (Compatible (w 0) (w 18))) := fun z => h390 d bad z
  have u163 : (¬ (Compatible (w 18) (w 19))) := fun z => h488 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h56 d bad z x0 u82
  have u80 : (¬ (w 19 = .G)) := fun z => h379 d bad x0 z u163
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad x2 x1 z u4)
  exact h23 d bad u3 u80

private theorem h512 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .A) → (¬ (w 18 = .C)) → (¬ (w 18 = .G)) → (¬ (Compatible (w 15) (w 18))) → False := by
  intro x0 x1 x2 x3
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u82 : (¬ (Compatible (w 0) (w 18))) := fun z => h390 d bad z
  have u163 : (¬ (Compatible (w 18) (w 19))) := fun z => h488 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h178 d bad z x0 u113
  have u66 : (¬ (w 16 = .U)) := fun z => h349 d bad x0 z u156
  have u74 : (¬ (w 18 = .U)) := fun z => h357 d bad x0 z x3
  have u21 : (¬ (w 5 = .A)) := fun z => h33 d bad z u66
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 x1 x2)
  have u2 : (¬ (w 0 = .U)) := fun z => h54 d bad z u73 u82
  have u78 : (¬ (w 19 = .U)) := fun z => h377 d bad u73 z u163
  have u23 : (¬ (w 5 = .C)) := fun z => h498 d bad z u73
  have u1 : (¬ (w 0 = .A)) := fun z => h21 d bad z u78
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 u23 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h386 d bad z u24
  have u4 : (¬ (w 0 = .G)) := fun z => h388 d bad z u24
  exact h1 d bad u1 u2 u3 u4

private theorem h514 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .U) → (¬ (w 18 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2
  have u82 : (¬ (Compatible (w 0) (w 18))) := fun z => h390 d bad z
  have u163 : (¬ (Compatible (w 18) (w 19))) := fun z => h488 d bad z
  have u77 : (w 19 = .A) := Classical.byContradiction (fun z => h22 d bad x0 z)
  have u73 : (¬ (w 18 = .A)) := fun z => h54 d bad x0 z u82
  have u74 : (¬ (w 18 = .U)) := fun z => h378 d bad z u77 u163
  exact h19 d bad u73 u74 x1 x2

private theorem h515 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .A) → (¬ (w 18 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2
  have u82 : (¬ (Compatible (w 0) (w 18))) := fun z => h390 d bad z
  have u163 : (¬ (Compatible (w 18) (w 19))) := fun z => h488 d bad z
  have u78 : (w 19 = .U) := Classical.byContradiction (fun z => h21 d bad x0 z)
  have u74 : (¬ (w 18 = .U)) := fun z => h53 d bad x0 z u82
  have u73 : (¬ (w 18 = .A)) := fun z => h377 d bad z u78 u163
  exact h19 d bad u73 u74 x1 x2

private theorem h523 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .C) → (¬ (w 10 = .G)) → (¬ (w 8 = .G)) → (¬ (w 10 = .U)) → (¬ (w 8 = .U)) → (Compatible (w 9) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u130 : (¬ (Compatible (w 8) (w 13))) := fun z => h470 d bad z x5
  have u124 : (¬ (Compatible (w 7) (w 13))) := fun z => h460 d bad z x5
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad x0 z)
  have u56 : (¬ (w 13 = .G)) := fun z => h223 d bad x0 z u124
  have u35 : (¬ (w 8 = .C)) := fun z => h231 d bad z u40 u126
  have u43 : (¬ (w 10 = .C)) := fun z => h47 d bad z u56
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z x4 u35 x2)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z x3 u43 x1)
  have u54 : (¬ (w 13 = .U)) := fun z => h245 d bad u33 z u130
  exact h45 d bad u41 u54

private theorem h525 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 13 = .A) → (¬ (w 8 = .G)) → (¬ (w 7 = .G)) → (¬ (w 8 = .A)) → (¬ (w 7 = .A)) → (Compatible (w 9) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u130 : (¬ (Compatible (w 8) (w 13))) := fun z => h470 d bad z x5
  have u124 : (¬ (Compatible (w 7) (w 13))) := fun z => h460 d bad z x5
  have u30 : (¬ (w 7 = .U)) := fun z => h222 d bad z x0 u124
  have u34 : (¬ (w 8 = .U)) := fun z => h246 d bad z x0 u130
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad x4 u30 z x2)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d bad x3 u34 z x1)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad u31 z)
  exact h231 d bad u35 u40 u126

private theorem h530 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 13 = .C) → (¬ (w 7 = .A)) → (¬ (w 8 = .A)) → (¬ (w 8 = .C)) → (¬ (w 7 = .C)) → (Compatible (w 9) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u130 : (¬ (Compatible (w 8) (w 13))) := fun z => h470 d bad z x5
  have u124 : (¬ (Compatible (w 7) (w 13))) := fun z => h460 d bad z x5
  have u32 : (¬ (w 7 = .G)) := fun z => h224 d bad z x0 u124
  have u36 : (¬ (w 8 = .G)) := fun z => h248 d bad z x0 u130
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad x1 z x4 u32)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad x2 z x3 u36)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h42 d bad u30 z)
  exact h230 d bad u34 u37 u126

private theorem h532 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .G) → (¬ (w 10 = .U)) → (¬ (w 7 = .U)) → (¬ (w 10 = .C)) → (¬ (w 7 = .C)) → (Compatible (w 9) (w 12)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u130 : (¬ (Compatible (w 8) (w 13))) := fun z => h470 d bad z x5
  have u124 : (¬ (Compatible (w 7) (w 13))) := fun z => h460 d bad z x5
  have u39 : (¬ (w 9 = .C)) := fun z => h232 d bad x0 z u126
  have u55 : (¬ (w 13 = .C)) := fun z => h248 d bad x0 z u130
  have u32 : (¬ (w 7 = .G)) := fun z => h44 d bad z u39
  have u44 : (¬ (w 10 = .G)) := fun z => h48 d bad z u55
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z x2 x4 u32)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z x1 x3 u44)
  have u54 : (¬ (w 13 = .U)) := fun z => h221 d bad u29 z u124
  exact h45 d bad u41 u54

private theorem h541 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (¬ (w 15 = .G)) → (¬ (w 6 = .G)) → (¬ (w 6 = .A)) → (¬ (w 15 = .A)) → (¬ (Compatible (w 10) (w 15))) → (¬ (Compatible (w 6) (w 10))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h194 d bad z x0 x6
  have u62 : (¬ (w 15 = .U)) := fun z => h293 d bad x0 z x5
  have u27 : (w 6 = .C) := Classical.byContradiction (fun z => h7 d bad x3 u26 z x2)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d bad x4 u62 z x1)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad u27 z)
  exact h340 d bad u60 u63 u153

private theorem h543 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .U) → (¬ (w 7 = .G)) → (¬ (w 15 = .C)) → (¬ (w 7 = .U)) → (¬ (w 15 = .A)) → (¬ (Compatible (w 7) (w 15))) → (¬ (Compatible (w 6) (w 7))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h186 d bad x0 z x6
  have u62 : (¬ (w 15 = .U)) := fun z => h337 d bad u57 z u153
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 x3 z x1)
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d bad x4 u62 x2 z)
  exact h227 d bad u31 u64 x5

private theorem h549 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 6 = .A)) → (¬ (w 10 = .U)) → (¬ (w 6 = .C)) → (¬ (w 7 = .G)) → (¬ (w 15 = .G)) → (¬ (w 6 = .G)) → (¬ (w 10 = .G)) → (¬ (w 7 = .U)) → (¬ (Compatible (w 7) (w 13))) → (¬ (w 15 = .A)) → (¬ (Compatible (w 6) (w 7))) → (¬ (Compatible (w 10) (w 15))) → (¬ (Compatible (w 6) (w 10))) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12
  have u41 : (¬ (w 10 = .A)) := fun z => h541 d bad z x4 x5 x0 x9 x11 x12
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad x0 z x2 x5)
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 x1 z x6)
  have u29 : (¬ (w 7 = .A)) := fun z => h186 d bad u26 z x10
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad u43 z)
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 x7 z x3)
  exact h223 d bad u31 u56 x8

private theorem h560 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .U) → (¬ (w 6 = .C)) → (¬ (w 6 = .G)) → False := by
  intro x0 x1 x2
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h205 d bad z x0 u120
  have u57 : (¬ (w 14 = .A)) := fun z => h337 d bad z x0 u153
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z x1 x2)
  exact h38 d bad u26 u57

private theorem h565 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .G) → (w 6 = .C) → False := by
  intro x0 x1
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x1 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h44 d bad x0 z)
  have u115 : (Compatible (w 6) (w 7)) := Classical.byContradiction (fun z => h187 d bad x1 x0 z)
  have u137 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h275 d bad u39 u60 z)
  exact h430 d bad u115 u137

private theorem h566 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .G) → (w 6 = .C) → False := by
  intro x0 x1
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x1 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u117 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h195 d bad x1 x0 z)
  have u151 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h331 d bad u55 u60 z)
  exact h439 d bad u117 u151

private theorem h569 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .U) → (¬ (w 8 = .G)) → (w 9 = .G) → (¬ (w 7 = .A)) → (w 10 = .U) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad x4 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h318 d bad z u53 u148
  have u46 : (¬ (w 11 = .U)) := fun z => h306 d bad z u53 u145
  have u49 : (¬ (w 12 = .A)) := fun z => h290 d bad x4 z u141
  have u45 : (¬ (w 11 = .A)) := fun z => h286 d bad x4 z u140
  have u32 : (¬ (w 7 = .G)) := fun z => h565 d bad z x5
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x5 z)
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h333 d bad u53 x0 z)
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h444 d bad z u152
  have u119 : (¬ (Compatible (w 6) (w 12))) := fun z => h446 d bad z u152
  have u48 : (¬ (w 11 = .G)) := fun z => h199 d bad x5 z u118
  have u52 : (¬ (w 12 = .G)) := fun z => h203 d bad x5 z u119
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u135 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h268 d bad x2 u47 z)
  have u136 : (Compatible (w 9) (w 12)) := Classical.byContradiction (fun z => h272 d bad x2 u51 z)
  have u149 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h323 d bad u51 u60 z)
  have u132 : (¬ (Compatible (w 8) (w 15))) := fun z => h471 d bad z u135 u149
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h525 d bad u53 x1 u32 z x3 u136)
  exact h253 d bad u33 x0 u132

private theorem h570 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 16) (w 17)) → (Compatible (w 5) (w 12)) → (w 5 = .C) → (Compatible (w 6) (w 11)) → (w 15 = .A) → (w 14 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u85 : (¬ (Compatible (w 1) (w 5))) := fun z => h399 d bad z x0
  have u88 : (¬ (Compatible (w 1) (w 15))) := fun z => h403 d bad z x0
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h427 d bad z x0
  have u158 : (¬ (Compatible (w 15) (w 18))) := fun z => h486 d bad z x0
  have u8 : (¬ (w 1 = .G)) := fun z => h68 d bad z x2 u85
  have u6 : (¬ (w 1 = .U)) := fun z => h78 d bad z x4 u88
  have u76 : (¬ (w 18 = .G)) := fun z => h183 d bad x2 z u114
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h512 d bad x4 z u76 u158)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h348 d bad x5 u75 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h372 d bad z u75 u161
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h424 d bad x1 x3 u155 z
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u70 : (¬ (w 17 = .U)) := fun z => h353 d bad x4 z u157
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  exact h25 d bad u5 u70

private theorem h571 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .C) → (¬ (w 1 = .G)) → (Compatible (w 5) (w 12)) → (w 16 = .G) → (Compatible (w 6) (w 11)) → (w 15 = .A) → (w 14 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h348 d bad x6 x0 z)
  have u160 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h368 d bad x3 x0 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h372 d bad z x0 u161
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h424 d bad x2 x4 u155 z
  have u88 : (¬ (Compatible (w 1) (w 15))) := fun z => h404 d bad z u160
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u70 : (¬ (w 17 = .U)) := fun z => h353 d bad x5 z u157
  have u6 : (¬ (w 1 = .U)) := fun z => h78 d bad z x5 u88
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 x1)
  exact h25 d bad u5 u70

private theorem h572 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .A) → (¬ (w 18 = .C)) → (w 5 = .C) → (w 15 = .A) → False := by
  intro x0 x1 x2 x3
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u73 : (¬ (w 18 = .A)) := fun z => h498 d bad x2 z
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h25 d bad x0 z)
  have u74 : (¬ (w 18 = .U)) := fun z => h81 d bad x0 z u89
  have u157 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h353 d bad x3 u70 z)
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h19 d bad u73 u74 x1 z)
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h426 d bad z u157
  exact h183 d bad x2 u76 u114

private theorem h573 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 18 = .G)) → (¬ (w 18 = .C)) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → False := by
  intro x0 x1 x2 x3
  have u2 : (¬ (w 0 = .U)) := fun z => h514 d bad z x1 x0
  have u1 : (¬ (w 0 = .A)) := fun z => h515 d bad z x1 x0
  exact h1 d bad u1 u2 x3 x2

private theorem h574 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .U) → (¬ (w 3 = .A)) → (¬ (w 3 = .C)) → (w 5 = .C) → (w 15 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u93 : (Compatible (w 2) (w 15)) := Classical.byContradiction (fun z => h98 d bad x0 x4 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h110 d bad z u17 u96
  have u97 : (¬ (Compatible (w 3) (w 5))) := fun z => h408 d bad u93 z
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad x1 u14 x2 z)
  exact h116 d bad u16 x3 u97

private theorem h575 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 3 = .A)) → (¬ (w 2 = .A)) → (¬ (w 3 = .C)) → (¬ (w 2 = .C)) → (Compatible (w 5) (w 12)) → (w 5 = .C) → (Compatible (w 6) (w 11)) → (w 15 = .A) → (w 14 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u10 : (¬ (w 2 = .U)) := fun z => h574 d bad z x0 x2 x5 x7
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x1 u10 x3 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h495 d bad x1 x0 z u10)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h32 d bad u12 z)
  have u101 : (Compatible (w 3) (w 15)) := Classical.byContradiction (fun z => h130 d bad u14 x7 z)
  have u107 : (Compatible (w 4) (w 14)) := Classical.byContradiction (fun z => h155 d bad u19 x8 z)
  exact h419 d bad u101 u107 x4 x6

private theorem h576 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 2 = .A)) → (¬ (w 3 = .C)) → (¬ (w 2 = .C)) → (Compatible (w 5) (w 12)) → (w 5 = .C) → (Compatible (w 6) (w 11)) → (w 15 = .A) → (w 14 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h35 d bad x4 z)
  have u159 : (¬ (Compatible (w 16) (w 17))) := fun z => h570 d bad z x3 x4 x5 x6 x7
  have u71 : (¬ (w 17 = .C)) := fun z => h364 d bad u68 z u159
  have u8 : (¬ (w 1 = .G)) := fun z => h28 d bad z u71
  have u75 : (¬ (w 18 = .C)) := fun z => h571 d bad z u8 x3 u68 x5 x6 x7
  have u5 : (¬ (w 1 = .A)) := fun z => h572 d bad z u75 x4 x6
  have u3 : (¬ (w 0 = .C)) := fun z => h385 d bad z x4
  have u4 : (¬ (w 0 = .G)) := fun z => h387 d bad z x4
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h573 d bad z u75 u4 u3)
  have u7 : (¬ (w 1 = .C)) := fun z => h83 d bad z u76 u89
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h575 d bad z x0 x1 x2 x3 x4 x5 x6 x7)
  have u84 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h62 d bad u6 u13 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h86 d bad z u13 u90
  have u110 : (¬ (Compatible (w 4) (w 18))) := fun z => h396 d bad u84 z
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x0 u10 x2 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h167 d bad z u76 u110
  exact h32 d bad u12 u19

private theorem h577 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .A) → (w 1 = .U) → False := by
  intro x0 x1
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h26 d bad x1 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u83 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h58 d bad x1 x0 z)
  have u109 : (Compatible (w 4) (w 17)) := Classical.byContradiction (fun z => h162 d bad u18 u69 z)
  exact h393 d bad u83 u109

private theorem h578 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .C) → (¬ (w 2 = .A)) → (Compatible (w 5) (w 12)) → (Compatible (w 6) (w 11)) → (w 15 = .A) → (w 14 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u100 : (Compatible (w 3) (w 14)) := Classical.byContradiction (fun z => h127 d bad x0 x5 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h492 d bad x0 z x1)
  have u93 : (¬ (Compatible (w 2) (w 15))) := fun z => h409 d bad z u100 x2 x3
  exact h98 d bad u10 x4 u93

private theorem h579 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .C) → (Compatible (w 6) (w 11)) → (w 12 = .G) → (w 15 = .A) → (w 14 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u112 : (Compatible (w 5) (w 12)) := Classical.byContradiction (fun z => h175 d bad x0 x2 z)
  have u3 : (¬ (w 0 = .C)) := fun z => h385 d bad z x0
  have u4 : (¬ (w 0 = .G)) := fun z => h387 d bad z x0
  have u159 : (¬ (Compatible (w 16) (w 17))) := fun z => h570 d bad z u112 x0 x1 x3 x4
  have u71 : (¬ (w 17 = .C)) := fun z => h364 d bad u68 z u159
  have u8 : (¬ (w 1 = .G)) := fun z => h28 d bad z u71
  have u75 : (¬ (w 18 = .C)) := fun z => h571 d bad z u8 u112 u68 x1 x3 x4
  have u5 : (¬ (w 1 = .A)) := fun z => h572 d bad z u75 x0 x3
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h573 d bad z u75 u4 u3)
  have u7 : (¬ (w 1 = .C)) := fun z => h83 d bad z u76 u89
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u9 : (¬ (w 2 = .A)) := fun z => h577 d bad z u6
  have u15 : (¬ (w 3 = .C)) := fun z => h578 d bad z u9 u112 x1 x3 x4
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h576 d bad u9 u15 z u112 x0 x1 x3 x4)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h31 d bad u11 z)
  have u94 : (Compatible (w 2) (w 16)) := Classical.byContradiction (fun z => h103 d bad u11 u68 z)
  have u105 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h148 d bad u20 x0 z)
  exact h413 d bad u94 u105

private theorem h580 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .G) → (w 6 = .C) → False := by
  intro x0 x1
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x1 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u111 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h172 d bad x0 x1 z)
  have u154 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h344 d bad u60 u67 z)
  exact h423 d bad u111 u154

private theorem h581 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .A) → (w 6 = .C) → False := by
  intro x0 x1
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x1 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h340 d bad u60 z u153
  have u64 : (¬ (w 15 = .G)) := fun z => h207 d bad x1 z u120
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h177 d bad x0 z u113
  have u61 : (¬ (w 15 = .A)) := fun z => h349 d bad z u66 u156
  exact h16 d bad u61 u62 u63 u64

private theorem h582 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .U) → (w 6 = .C) → False := by
  intro x0 x1
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x1 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h340 d bad u60 z u153
  have u64 : (¬ (w 15 = .G)) := fun z => h207 d bad x1 z u120
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h178 d bad x0 z u113
  have u62 : (¬ (w 15 = .U)) := fun z => h350 d bad z u65 u156
  exact h16 d bad u61 u62 u63 u64

private theorem h583 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .C) → (w 5 = .C) → False := by
  intro x0 x1
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h35 d bad x1 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u94 : (Compatible (w 2) (w 16)) := Classical.byContradiction (fun z => h103 d bad x0 u68 z)
  have u105 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h148 d bad u20 x1 z)
  exact h413 d bad u94 u105

private theorem h584 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .U) → (¬ (w 3 = .A)) → (w 15 = .U) → (¬ (w 15 = .A)) → (¬ (Compatible (w 4) (w 15))) → (w 5 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u17 : (¬ (w 4 = .A)) := fun z => h157 d bad z x2 x4
  have u10 : (¬ (w 2 = .U)) := fun z => h30 d bad z u17
  have u73 : (¬ (w 18 = .A)) := fun z => h498 d bad x5 z
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h26 d bad x0 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h577 d bad z x0
  have u157 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h354 d bad x2 u69 z)
  have u74 : (¬ (w 18 = .U)) := fun z => h369 d bad u69 z u161
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h495 d bad u9 x1 z u10)
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h426 d bad z u157
  have u103 : (Compatible (w 3) (w 17)) := Classical.byContradiction (fun z => h138 d bad u14 u69 z)
  have u95 : (Compatible (w 2) (w 18)) := Classical.byContradiction (fun z => h506 d bad x5 u74 u73 x3 u9 x4 z u114)
  exact h415 d bad u95 u103

private theorem h586 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .G) → (w 4 = .C) → (w 3 = .U) → (¬ (w 1 = .U)) → False := by
  intro x0 x1 x2 x3
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h83 d bad z x0 u89
  have u71 : (¬ (w 17 = .C)) := fun z => h371 d bad z x0 u161
  have u110 : (Compatible (w 4) (w 18)) := Classical.byContradiction (fun z => h167 d bad x1 x0 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h28 d bad z u71
  have u84 : (¬ (Compatible (w 1) (w 3))) := fun z => h396 d bad z u110
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z x3 u7 u8)
  exact h61 d bad u5 x2 u84

private theorem h587 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .C) → (¬ (w 1 = .U)) → (w 15 = .U) → (w 16 = .G) → False := by
  intro x0 x1 x2 x3
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h84 d bad z x0 u89
  have u160 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h368 d bad x3 x0 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h372 d bad z x0 u161
  have u88 : (¬ (Compatible (w 1) (w 15))) := fun z => h404 d bad z u160
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u5 : (¬ (w 1 = .A)) := fun z => h77 d bad z x2 u88
  exact h2 d bad u5 x1 u7 u8

private theorem h588 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 2 = .A)) → (w 18 = .G) → (¬ (w 1 = .U)) → (¬ (w 2 = .U)) → (¬ (w 3 = .A)) → (¬ (w 2 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x0 x3 x5 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h495 d bad x0 x4 z x3)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h32 d bad u12 z)
  exact h586 d bad x1 u19 u14 x2

private theorem h589 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 7 = .A)) → (w 15 = .U) → (¬ (w 7 = .U)) → (w 10 = .U) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h565 d bad z x4
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad x0 x2 z u32)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad u31 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h211 d bad u31 z u121
  exact h569 d bad x1 u36 u40 x0 x3 x4

private theorem h590 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .U) → (¬ (w 7 = .U)) → (w 10 = .U) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad x2 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h318 d bad z u53 u148
  have u46 : (¬ (w 11 = .U)) := fun z => h306 d bad z u53 u145
  have u49 : (¬ (w 12 = .A)) := fun z => h290 d bad x2 z u141
  have u45 : (¬ (w 11 = .A)) := fun z => h286 d bad x2 z u140
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x3 z)
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h333 d bad u53 x0 z)
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h444 d bad z u152
  have u119 : (¬ (Compatible (w 6) (w 12))) := fun z => h446 d bad z u152
  have u48 : (¬ (w 11 = .G)) := fun z => h199 d bad x3 z u118
  have u52 : (¬ (w 12 = .G)) := fun z => h203 d bad x3 z u119
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u149 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h323 d bad u51 u60 z)
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h589 d bad z x0 x1 x2 x3)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad u29 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h209 d bad u29 z u121
  have u125 : (Compatible (w 7) (w 15)) := Classical.byContradiction (fun z => h225 d bad u29 x0 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h229 d bad z u38 u126
  have u131 : (¬ (Compatible (w 8) (w 14))) := fun z => h462 d bad u125 z
  have u128 : (¬ (Compatible (w 8) (w 11))) := fun z => h461 d bad u125 z u149
  have u35 : (¬ (w 8 = .C)) := fun z => h251 d bad z u60 u131
  have u36 : (¬ (w 8 = .G)) := fun z => h240 d bad z u47 u128
  exact h9 d bad u33 u34 u35 u36

private theorem h591 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .A) → (w 10 = .U) → (w 6 = .C) → False := by
  intro x0 x1 x2
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad x1 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h318 d bad z u53 u148
  have u46 : (¬ (w 11 = .U)) := fun z => h306 d bad z u53 u145
  have u49 : (¬ (w 12 = .A)) := fun z => h290 d bad x1 z u141
  have u45 : (¬ (w 11 = .A)) := fun z => h286 d bad x1 z u140
  have u21 : (¬ (w 5 = .A)) := fun z => h581 d bad z x2
  have u24 : (¬ (w 5 = .G)) := fun z => h580 d bad z x2
  have u22 : (¬ (w 5 = .U)) := fun z => h582 d bad z x2
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x2 z)
  have u142 : (Compatible (w 10) (w 15)) := Classical.byContradiction (fun z => h294 d bad x1 x0 z)
  have u146 : (¬ (Compatible (w 11) (w 14))) := fun z => h475 d bad u142 z
  have u149 : (¬ (Compatible (w 12) (w 14))) := fun z => h476 d bad u142 z
  have u47 : (¬ (w 11 = .C)) := fun z => h311 d bad z u60 u146
  have u51 : (¬ (w 12 = .C)) := fun z => h323 d bad z u60 u149
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h199 d bad x2 u48 z)
  exact h579 d bad u23 u118 u52 x0 u60

private theorem h592 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .U) → (w 6 = .C) → False := by
  intro x0 x1
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x1 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h340 d bad u60 z u153
  have u64 : (¬ (w 15 = .G)) := fun z => h207 d bad x1 z u120
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h591 d bad z x0 x1
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad u61 z u63 u64)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h590 d bad u62 z x0 x1)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h42 d bad u30 z)
  have u124 : (Compatible (w 7) (w 13)) := Classical.byContradiction (fun z => h222 d bad u30 u53 z)
  have u134 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h261 d bad u37 x0 z)
  exact h458 d bad u124 u134

private theorem h593 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 1 = .U)) → (Compatible (w 11) (w 15)) → (Compatible (w 10) (w 16)) → (w 8 = .C) → (w 7 = .U) → (w 15 = .U) → (w 5 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h42 d bad x4 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h387 d bad z x6
  have u3 : (¬ (w 0 = .C)) := fun z => h385 d bad z x6
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h35 d bad x6 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h587 d bad z x0 x5 u68
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h573 d bad z u75 u4 u3)
  have u7 : (¬ (w 1 = .C)) := fun z => h83 d bad z u76 u89
  have u71 : (¬ (w 17 = .C)) := fun z => h371 d bad z u76 u161
  have u133 : (Compatible (w 8) (w 18)) := Classical.byContradiction (fun z => h259 d bad x3 u76 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h28 d bad z u71
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z x0 u7 u8)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h25 d bad u5 z)
  have u86 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h69 d bad u5 x4 z)
  have u139 : (Compatible (w 9) (w 17)) := Classical.byContradiction (fun z => h281 d bad u37 u70 z)
  exact h401 d bad u86 u133 u139 x2 x1

private theorem h594 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 2 = .U)) → (¬ (w 3 = .A)) → (w 18 = .C) → (¬ (w 2 = .A)) → (w 17 = .A) → (¬ (w 2 = .C)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h495 d bad x3 x1 z x0)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x3 x0 x5 z)
  have u103 : (Compatible (w 3) (w 17)) := Classical.byContradiction (fun z => h138 d bad u14 x4 z)
  have u95 : (Compatible (w 2) (w 18)) := Classical.byContradiction (fun z => h108 d bad u12 x2 z)
  exact h415 d bad u95 u103

private theorem h595 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 3 = .A)) → (Compatible (w 11) (w 15)) → (Compatible (w 10) (w 16)) → (w 8 = .C) → (w 7 = .U) → (w 15 = .U) → (¬ (w 15 = .A)) → (w 5 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h385 d bad z x7
  have u4 : (¬ (w 0 = .G)) := fun z => h387 d bad z x7
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h593 d bad z x1 x2 x3 x4 x5 x7)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h26 d bad u6 z)
  have u157 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h354 d bad x5 u69 z)
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h426 d bad z u157
  have u76 : (¬ (w 18 = .G)) := fun z => h183 d bad x7 z u114
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h573 d bad u76 z u4 u3)
  have u9 : (¬ (w 2 = .A)) := fun z => h577 d bad z u6
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h42 d bad x4 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h583 d bad z x7
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h35 d bad x7 z)
  have u108 : (Compatible (w 4) (w 15)) := Classical.byContradiction (fun z => h584 d bad u6 x0 x5 x6 z x7)
  have u102 : (¬ (Compatible (w 3) (w 16))) := fun z => h421 d bad z u108
  have u15 : (¬ (w 3 = .C)) := fun z => h135 d bad z u68 u102
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h594 d bad z x0 u75 u9 u69 u11)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h30 d bad u10 z)
  have u92 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h94 d bad u10 u37 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h110 d bad z u17 u96
  have u106 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h149 d bad u17 x4 z)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad x0 u14 u15 z)
  have u99 : (¬ (Compatible (w 3) (w 8))) := fun z => h407 d bad u92 z u106 x2 x1
  exact h124 d bad u16 x3 u99

private theorem h598 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .A) → (Compatible (w 5) (w 12)) → (Compatible (w 6) (w 11)) → (w 15 = .U) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h581 d bad z x4
  have u24 : (¬ (w 5 = .G)) := fun z => h580 d bad z x4
  have u22 : (¬ (w 5 = .U)) := fun z => h582 d bad z x4
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u11 : (¬ (w 2 = .C)) := fun z => h583 d bad z u23
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x4 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h86 d bad z x0 u90
  have u18 : (¬ (w 4 = .U)) := fun z => h109 d bad x0 z u96
  have u101 : (Compatible (w 3) (w 15)) := Classical.byContradiction (fun z => h129 d bad x0 x3 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h29 d bad z u18
  have u107 : (¬ (Compatible (w 4) (w 14))) := fun z => h419 d bad u101 z x1 x2
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u19 : (¬ (w 4 = .C)) := fun z => h155 d bad z u60 u107
  exact h32 d bad u12 u19

private theorem h599 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 17 = .A) → (¬ (w 2 = .U)) → (¬ (w 2 = .A)) → (¬ (w 3 = .A)) → (w 15 = .U) → (w 5 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u11 : (¬ (w 2 = .C)) := fun z => h583 d bad z x5
  have u4 : (¬ (w 0 = .G)) := fun z => h387 d bad z x5
  have u3 : (¬ (w 0 = .C)) := fun z => h385 d bad z x5
  have u157 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h354 d bad x4 x0 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h594 d bad x1 x3 z x2 x0 u11
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h426 d bad z u157
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h573 d bad z u75 u4 u3)
  exact h183 d bad x5 u76 u114

private theorem h600 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 2 = .U)) → (¬ (w 2 = .A)) → (¬ (w 3 = .A)) → (w 15 = .U) → (w 5 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u11 : (¬ (w 2 = .C)) := fun z => h583 d bad z x4
  have u4 : (¬ (w 0 = .G)) := fun z => h387 d bad z x4
  have u3 : (¬ (w 0 = .C)) := fun z => h385 d bad z x4
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h35 d bad x4 z)
  have u69 : (¬ (w 17 = .A)) := fun z => h599 d bad z x0 x1 x2 x3 x4
  have u6 : (¬ (w 1 = .U)) := fun z => h26 d bad z u69
  have u75 : (¬ (w 18 = .C)) := fun z => h587 d bad z u6 x3 u68
  have u76 : (¬ (w 18 = .G)) := fun z => h588 d bad x1 z u6 x0 x2 u11
  exact h573 d bad u76 u75 u4 u3

private theorem h601 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .A) → (w 2 = .U) → False := by
  intro x0 x1
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h30 d bad x1 z)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h25 d bad x0 z)
  have u83 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h57 d bad x0 x1 z)
  have u109 : (Compatible (w 4) (w 17)) := Classical.byContradiction (fun z => h161 d bad u17 u70 z)
  exact h393 d bad u83 u109

private theorem h602 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 1 = .U)) → (¬ (w 1 = .A)) → (w 15 = .U) → (w 5 = .C) → False := by
  intro x0 x1 x2 x3
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h387 d bad z x3
  have u3 : (¬ (w 0 = .C)) := fun z => h385 d bad z x3
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h35 d bad x3 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h587 d bad z x0 x2 u68
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h573 d bad z u75 u4 u3)
  have u7 : (¬ (w 1 = .C)) := fun z => h83 d bad z u76 u89
  have u71 : (¬ (w 17 = .C)) := fun z => h371 d bad z u76 u161
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad x1 x0 u7 z)
  exact h28 d bad u8 u71

private theorem h603 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 15) (w 17)) → (Compatible (w 5) (w 12)) → (Compatible (w 6) (w 11)) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3
  have u21 : (¬ (w 5 = .A)) := fun z => h581 d bad z x3
  have u24 : (¬ (w 5 = .G)) := fun z => h580 d bad z x3
  have u22 : (¬ (w 5 = .U)) := fun z => h582 d bad z x3
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u4 : (¬ (w 0 = .G)) := fun z => h387 d bad z u23
  have u3 : (¬ (w 0 = .C)) := fun z => h385 d bad z u23
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x3 z)
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h426 d bad z x0
  have u155 : (¬ (Compatible (w 14) (w 18))) := fun z => h424 d bad x1 x2 z x0
  have u76 : (¬ (w 18 = .G)) := fun z => h183 d bad u23 z u114
  have u75 : (¬ (w 18 = .C)) := fun z => h348 d bad u60 z u155
  exact h573 d bad u76 u75 u4 u3

private theorem h604 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (¬ (w 11 = .A)) → (w 15 = .U) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h581 d bad z x3
  have u24 : (¬ (w 5 = .G)) := fun z => h580 d bad z x3
  have u22 : (¬ (w 5 = .U)) := fun z => h582 d bad z x3
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x3 z)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h285 d bad x0 z u140
  have u50 : (¬ (w 12 = .U)) := fun z => h289 d bad x0 z u141
  have u142 : (Compatible (w 10) (w 15)) := Classical.byContradiction (fun z => h293 d bad x0 x2 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h317 d bad z u54 u148
  have u146 : (¬ (Compatible (w 11) (w 14))) := fun z => h475 d bad u142 z
  have u149 : (¬ (Compatible (w 12) (w 14))) := fun z => h476 d bad u142 z
  have u47 : (¬ (w 11 = .C)) := fun z => h311 d bad z u60 u146
  have u51 : (¬ (w 12 = .C)) := fun z => h323 d bad z u60 u149
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad x1 u46 u47 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h199 d bad x3 u48 z)
  have u112 : (Compatible (w 5) (w 12)) := Classical.byContradiction (fun z => h175 d bad u23 u52 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h598 d bad z u112 u118 x2 x3
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h603 d bad z u112 u118 x3
  have u69 : (¬ (w 17 = .A)) := fun z => h354 d bad x2 z u157
  have u6 : (¬ (w 1 = .U)) := fun z => h26 d bad z u69
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h602 d bad u6 z x2 u23)
  have u10 : (¬ (w 2 = .U)) := fun z => h601 d bad u5 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h600 d bad u10 z u13 x2 u23)
  have u14 : (¬ (w 3 = .U)) := fun z => h85 d bad u9 z u90
  have u93 : (Compatible (w 2) (w 15)) := Classical.byContradiction (fun z => h97 d bad u9 x2 z)
  have u97 : (¬ (Compatible (w 3) (w 5))) := fun z => h408 d bad u93 z
  have u100 : (¬ (Compatible (w 3) (w 14))) := fun z => h409 d bad u93 z u112 u118
  have u16 : (¬ (w 3 = .G)) := fun z => h116 d bad z u23 u97
  have u15 : (¬ (w 3 = .C)) := fun z => h127 d bad z u60 u100
  exact h4 d bad u13 u14 u15 u16

private theorem h605 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 11 = .A)) → (w 7 = .U) → (w 15 = .U) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u33 : (¬ (w 8 = .A)) := fun z => h210 d bad x1 z u121
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h42 d bad x1 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h230 d bad z u37 u126
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h277 d bad u37 x2 z)
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h434 d bad z u138
  have u36 : (¬ (w 8 = .G)) := fun z => h191 d bad x3 z u116
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d bad u33 u34 z u36)
  have u42 : (¬ (w 10 = .U)) := fun z => h592 d bad z x3
  have u44 : (¬ (w 10 = .G)) := fun z => h566 d bad z x3
  have u41 : (¬ (w 10 = .A)) := fun z => h604 d bad z x0 x2 x3
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad u43 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h287 d bad u43 z u140
  have u130 : (Compatible (w 8) (w 13)) := Classical.byContradiction (fun z => h247 d bad u35 u56 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h307 d bad z u56 u145
  have u135 : (¬ (Compatible (w 9) (w 11))) := fun z => h469 d bad u130 z
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad x0 z u47 u48)
  exact h265 d bad u37 u46 u135

private theorem h606 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .U) → (¬ (w 15 = .A)) → (w 6 = .C) → False := by
  intro x0 x1 x2
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u64 : (¬ (w 15 = .G)) := fun z => h207 d bad x2 z u120
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x2 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h340 d bad u60 z u153
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad x1 z u63 u64)
  have u42 : (¬ (w 10 = .U)) := fun z => h592 d bad z x2
  have u21 : (¬ (w 5 = .A)) := fun z => h581 d bad z x2
  have u24 : (¬ (w 5 = .G)) := fun z => h580 d bad z x2
  have u22 : (¬ (w 5 = .U)) := fun z => h582 d bad z x2
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u11 : (¬ (w 2 = .C)) := fun z => h583 d bad z u23
  have u4 : (¬ (w 0 = .G)) := fun z => h387 d bad z u23
  have u3 : (¬ (w 0 = .C)) := fun z => h385 d bad z u23
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h35 d bad u23 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h566 d bad z x2
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h42 d bad x0 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h210 d bad x0 z u121
  have u34 : (¬ (w 8 = .U)) := fun z => h230 d bad z u37 u126
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h277 d bad u37 u62 z)
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h434 d bad z u138
  have u36 : (¬ (w 8 = .G)) := fun z => h191 d bad x2 z u116
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d bad u33 u34 z u36)
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h605 d bad z x0 u62 x2)
  have u54 : (¬ (w 13 = .U)) := fun z => h305 d bad u45 z u145
  have u147 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h313 d bad u45 u62 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h45 d bad z u54
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u143 : (Compatible (w 10) (w 16)) := Classical.byContradiction (fun z => h299 d bad u43 u68 z)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h593 d bad z u147 u143 u35 x0 u62 u23)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h595 d bad z u147 u143 u35 x0 u62 x1 u23)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h26 d bad u6 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h577 d bad z u6
  have u87 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h74 d bad u6 u37 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h86 d bad z u13 u90
  have u98 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h117 d bad u13 x0 z)
  have u157 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h354 d bad u62 u69 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h426 d bad z u157
  have u91 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h92 d bad u12 u35 z)
  have u76 : (¬ (w 18 = .G)) := fun z => h183 d bad u23 z u114
  have u155 : (¬ (Compatible (w 14) (w 18))) := fun z => h402 d bad u87 u91 u98 z u157
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h573 d bad u76 z u4 u3)
  exact h348 d bad u60 u75 u155

private theorem h607 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .C) → (¬ (w 15 = .A)) → (w 6 = .C) → False := by
  intro x0 x1 x2
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u30 : (¬ (w 7 = .U)) := fun z => h606 d bad z x1 x2
  have u64 : (¬ (w 15 = .G)) := fun z => h207 d bad x2 z u120
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x2 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h340 d bad u60 z u153
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad x1 z u63 u64)
  have u32 : (¬ (w 7 = .G)) := fun z => h565 d bad z x2
  have u40 : (¬ (w 9 = .G)) := fun z => h231 d bad x0 z u126
  have u131 : (Compatible (w 8) (w 14)) := Classical.byContradiction (fun z => h251 d bad x0 u60 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h43 d bad z u40
  have u125 : (¬ (Compatible (w 7) (w 15))) := fun z => h462 d bad z u131
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  exact h225 d bad u29 u62 u125

private theorem h608 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .C) → (w 10 = .C) → False := by
  intro x0 x1
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad x0 z)
  have u124 : (Compatible (w 7) (w 13)) := Classical.byContradiction (fun z => h223 d bad x0 u56 z)
  have u134 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h264 d bad u40 x1 z)
  exact h458 d bad u124 u134

private theorem h609 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .A) → (¬ (w 15 = .A)) → (w 6 = .C) → False := by
  intro x0 x1 x2
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u144 : (¬ (Compatible (w 11) (w 12))) := fun z => h478 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u35 : (¬ (w 8 = .C)) := fun z => h607 d bad z x1 x2
  have u30 : (¬ (w 7 = .U)) := fun z => h606 d bad z x1 x2
  have u64 : (¬ (w 15 = .G)) := fun z => h207 d bad x2 z u120
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x2 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h340 d bad u60 z u153
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad x1 z u63 u64)
  have u42 : (¬ (w 10 = .U)) := fun z => h592 d bad z x2
  have u44 : (¬ (w 10 = .G)) := fun z => h566 d bad z x2
  have u32 : (¬ (w 7 = .G)) := fun z => h565 d bad z x2
  have u50 : (¬ (w 12 = .U)) := fun z => h301 d bad x0 z u144
  have u54 : (¬ (w 13 = .U)) := fun z => h305 d bad x0 z u145
  have u147 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h313 d bad x0 u62 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h45 d bad z u54
  have u149 : (¬ (Compatible (w 12) (w 14))) := fun z => h480 d bad u147 z
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u51 : (¬ (w 12 = .C)) := fun z => h323 d bad z u60 u149
  have u52 : (¬ (w 12 = .G)) := fun z => h291 d bad u43 z u141
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u150 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h325 d bad u49 u62 z)
  have u31 : (¬ (w 7 = .C)) := fun z => h608 d bad z u43
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad u29 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h209 d bad u29 z u121
  have u33 : (¬ (w 8 = .A)) := fun z => h229 d bad z u38 u126
  have u135 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h266 d bad u38 x0 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d bad u33 u34 u35 z)
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h432 d bad z u135 u150
  exact h191 d bad x2 u36 u116

private theorem h610 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 15 = .A)) → (w 6 = .C) → False := by
  intro x0 x1
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u42 : (¬ (w 10 = .U)) := fun z => h592 d bad z x1
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x1 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h340 d bad u60 z u153
  have u44 : (¬ (w 10 = .G)) := fun z => h566 d bad z x1
  have u32 : (¬ (w 7 = .G)) := fun z => h565 d bad z x1
  have u64 : (¬ (w 15 = .G)) := fun z => h207 d bad x1 z u120
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad x0 z u63 u64)
  have u30 : (¬ (w 7 = .U)) := fun z => h606 d bad z x0 x1
  have u35 : (¬ (w 8 = .C)) := fun z => h607 d bad z x0 x1
  have u45 : (¬ (w 11 = .A)) := fun z => h609 d bad z x0 x1
  have u41 : (¬ (w 10 = .A)) := fun z => h604 d bad z u45 u62 x1
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad u43 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h287 d bad u43 z u140
  have u31 : (¬ (w 7 = .C)) := fun z => h608 d bad z u43
  have u47 : (¬ (w 11 = .C)) := fun z => h307 d bad z u56 u145
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad u29 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h209 d bad u29 z u121
  have u122 : (Compatible (w 7) (w 11)) := Classical.byContradiction (fun z => h213 d bad u29 u46 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h229 d bad z u38 u126
  have u127 : (¬ (Compatible (w 8) (w 10))) := fun z => h449 d bad u122 z
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d bad u33 u34 u35 z)
  exact h236 d bad u36 u43 u127

private theorem h611 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .A) → (¬ (w 2 = .U)) → (w 17 = .U) → (w 18 = .C) → (¬ (w 2 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u18 : (¬ (w 4 = .U)) := fun z => h109 d bad x0 z u96
  have u103 : (Compatible (w 3) (w 17)) := Classical.byContradiction (fun z => h137 d bad x0 x2 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h29 d bad z u18
  have u95 : (¬ (Compatible (w 2) (w 18))) := fun z => h415 d bad z u103
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 x1 x4 z)
  exact h108 d bad u12 x3 u95

private theorem h612 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 15) (w 17)) → (w 17 = .A) → (w 6 = .C) → False := by
  intro x0 x1 x2
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h610 d bad z x2)
  have u21 : (¬ (w 5 = .A)) := fun z => h581 d bad z x2
  have u24 : (¬ (w 5 = .G)) := fun z => h580 d bad z x2
  have u22 : (¬ (w 5 = .U)) := fun z => h582 d bad z x2
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u11 : (¬ (w 2 = .C)) := fun z => h583 d bad z u23
  have u4 : (¬ (w 0 = .G)) := fun z => h387 d bad z u23
  have u3 : (¬ (w 0 = .C)) := fun z => h385 d bad z u23
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h35 d bad u23 z)
  have u85 : (¬ (Compatible (w 1) (w 5))) := fun z => h397 d bad z x0
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h426 d bad z x0
  have u8 : (¬ (w 1 = .G)) := fun z => h68 d bad z u23 u85
  have u76 : (¬ (w 18 = .G)) := fun z => h183 d bad u23 z u114
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h573 d bad u76 z u4 u3)
  have u160 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h368 d bad u68 u75 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h372 d bad z u75 u161
  have u88 : (¬ (Compatible (w 1) (w 15))) := fun z => h404 d bad z u160
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u6 : (¬ (w 1 = .U)) := fun z => h78 d bad z u61 u88
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h25 d bad u5 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h601 d bad u5 z
  have u13 : (¬ (w 3 = .A)) := fun z => h611 d bad z u10 u70 u75 u11
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h594 d bad u10 u13 u75 z x1 u11)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h29 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h85 d bad u9 z u90
  have u108 : (Compatible (w 4) (w 15)) := Classical.byContradiction (fun z => h158 d bad u18 u61 z)
  have u109 : (Compatible (w 4) (w 17)) := Classical.byContradiction (fun z => h162 d bad u18 x1 z)
  have u102 : (¬ (Compatible (w 3) (w 16))) := fun z => h421 d bad z u108
  have u104 : (¬ (Compatible (w 3) (w 18))) := fun z => h422 d bad z u109
  have u15 : (¬ (w 3 = .C)) := fun z => h135 d bad z u68 u102
  have u16 : (¬ (w 3 = .G)) := fun z => h144 d bad z u75 u104
  exact h4 d bad u13 u14 u15 u16

private theorem h613 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .A) → (¬ (w 3 = .A)) → (w 10 = .C) → (w 7 = .A) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h610 d bad z x4)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad x2 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h307 d bad z u56 u145
  have u48 : (¬ (w 11 = .G)) := fun z => h287 d bad x2 z u140
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad x3 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h229 d bad z u38 u126
  have u34 : (¬ (w 8 = .U)) := fun z => h209 d bad x3 z u121
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h278 d bad u38 u61 z)
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h434 d bad z u138
  have u36 : (¬ (w 8 = .G)) := fun z => h191 d bad x4 z u116
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d bad u33 u34 z u36)
  have u130 : (Compatible (w 8) (w 13)) := Classical.byContradiction (fun z => h247 d bad u35 u56 z)
  have u135 : (¬ (Compatible (w 9) (w 11))) := fun z => h469 d bad u130 z
  have u45 : (¬ (w 11 = .A)) := fun z => h266 d bad u38 z u135
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u147 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h314 d bad u46 u61 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h581 d bad z x4
  have u24 : (¬ (w 5 = .G)) := fun z => h580 d bad z x4
  have u22 : (¬ (w 5 = .U)) := fun z => h582 d bad z x4
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h35 d bad u23 z)
  have u143 : (Compatible (w 10) (w 16)) := Classical.byContradiction (fun z => h299 d bad x2 u68 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h85 d bad x0 z u90
  have u92 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h93 d bad x0 u38 z)
  have u108 : (Compatible (w 4) (w 15)) := Classical.byContradiction (fun z => h158 d bad u18 u61 z)
  have u106 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h150 d bad u18 x3 z)
  have u102 : (¬ (Compatible (w 3) (w 16))) := fun z => h421 d bad z u108
  have u99 : (¬ (Compatible (w 3) (w 8))) := fun z => h407 d bad u92 z u106 u143 u147
  have u15 : (¬ (w 3 = .C)) := fun z => h135 d bad z u68 u102
  have u16 : (¬ (w 3 = .G)) := fun z => h124 d bad z u35 u99
  exact h4 d bad x1 u14 u15 u16

private theorem h615 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .G) → (¬ (w 1 = .A)) → (Compatible (w 9) (w 17)) → (Compatible (w 11) (w 15)) → (Compatible (w 10) (w 16)) → (w 8 = .C) → (w 7 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h83 d bad z x0 u89
  have u71 : (¬ (w 17 = .C)) := fun z => h371 d bad z x0 u161
  have u133 : (Compatible (w 8) (w 18)) := Classical.byContradiction (fun z => h259 d bad x5 x0 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h28 d bad z u71
  have u86 : (¬ (Compatible (w 1) (w 7))) := fun z => h401 d bad z u133 x2 x4 x3
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad x1 z u7 u8)
  exact h70 d bad u6 x6 u86

private theorem h616 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 17 = .A) → (w 10 = .C) → (w 7 = .A) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h610 d bad z x3)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h307 d bad z u56 u145
  have u48 : (¬ (w 11 = .G)) := fun z => h287 d bad x1 z u140
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad x2 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h229 d bad z u38 u126
  have u34 : (¬ (w 8 = .U)) := fun z => h209 d bad x2 z u121
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h278 d bad u38 u61 z)
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h434 d bad z u138
  have u36 : (¬ (w 8 = .G)) := fun z => h191 d bad x3 z u116
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d bad u33 u34 z u36)
  have u130 : (Compatible (w 8) (w 13)) := Classical.byContradiction (fun z => h247 d bad u35 u56 z)
  have u135 : (¬ (Compatible (w 9) (w 11))) := fun z => h469 d bad u130 z
  have u45 : (¬ (w 11 = .A)) := fun z => h266 d bad u38 z u135
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u147 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h314 d bad u46 u61 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h581 d bad z x3
  have u24 : (¬ (w 5 = .G)) := fun z => h580 d bad z x3
  have u22 : (¬ (w 5 = .U)) := fun z => h582 d bad z x3
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h35 d bad u23 z)
  have u143 : (Compatible (w 10) (w 16)) := Classical.byContradiction (fun z => h299 d bad x1 u68 z)
  have u4 : (¬ (w 0 = .G)) := fun z => h387 d bad z u23
  have u3 : (¬ (w 0 = .C)) := fun z => h385 d bad z u23
  have u139 : (Compatible (w 9) (w 17)) := Classical.byContradiction (fun z => h282 d bad u38 x0 z)
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h612 d bad z x0 x3
  have u70 : (¬ (w 17 = .U)) := fun z => h353 d bad u61 z u157
  have u5 : (¬ (w 1 = .A)) := fun z => h25 d bad z u70
  have u76 : (¬ (w 18 = .G)) := fun z => h615 d bad z u5 u139 u147 u143 u35 x2
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h573 d bad u76 z u4 u3)
  have u8 : (¬ (w 1 = .G)) := fun z => h84 d bad z u75 u89
  have u160 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h368 d bad u68 u75 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h372 d bad z u75 u161
  have u88 : (¬ (Compatible (w 1) (w 15))) := fun z => h404 d bad z u160
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u6 : (¬ (w 1 = .U)) := fun z => h78 d bad z u61 u88
  exact h2 d bad u5 u6 u7 u8

private theorem h617 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .C) → (w 10 = .C) → (w 7 = .A) → (w 6 = .C) → False := by
  intro x0 x1 x2 x3
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u69 : (¬ (w 17 = .A)) := fun z => h616 d bad z x1 x2 x3
  have u6 : (¬ (w 1 = .U)) := fun z => h26 d bad z u69
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad x2 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h229 d bad z u38 u126
  have u34 : (¬ (w 8 = .U)) := fun z => h209 d bad x2 z u121
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h610 d bad z x3)
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h278 d bad u38 u61 z)
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h434 d bad z u138
  have u36 : (¬ (w 8 = .G)) := fun z => h191 d bad x3 z u116
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d bad u33 u34 z u36)
  have u21 : (¬ (w 5 = .A)) := fun z => h581 d bad z x3
  have u24 : (¬ (w 5 = .G)) := fun z => h580 d bad z x3
  have u22 : (¬ (w 5 = .U)) := fun z => h582 d bad z x3
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u11 : (¬ (w 2 = .C)) := fun z => h583 d bad z u23
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x3 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h84 d bad z x0 u89
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h348 d bad u60 x0 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h372 d bad z x0 u161
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h25 d bad u5 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h601 d bad u5 z
  have u87 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h73 d bad u5 u38 z)
  have u157 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h353 d bad u61 u70 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h611 d bad z u10 u70 x0 u11
  have u9 : (¬ (w 2 = .A)) := fun z => h613 d bad z u13 x1 x2 x3
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h495 d bad u9 u13 z u10)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u98 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h118 d bad u14 x2 z)
  have u91 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h92 d bad u12 u35 z)
  exact h402 d bad u87 u91 u98 u155 u157

private theorem h618 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .C) → (w 7 = .A) → (w 6 = .C) → False := by
  intro x0 x1 x2
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h610 d bad z x2)
  have u21 : (¬ (w 5 = .A)) := fun z => h581 d bad z x2
  have u24 : (¬ (w 5 = .G)) := fun z => h580 d bad z x2
  have u22 : (¬ (w 5 = .U)) := fun z => h582 d bad z x2
  have u23 : (w 5 = .C) := Classical.byContradiction (fun z => h6 d bad u21 u22 z u24)
  have u4 : (¬ (w 0 = .G)) := fun z => h387 d bad z u23
  have u3 : (¬ (w 0 = .C)) := fun z => h385 d bad z u23
  have u69 : (¬ (w 17 = .A)) := fun z => h616 d bad z x0 x1 x2
  have u6 : (¬ (w 1 = .U)) := fun z => h26 d bad z u69
  have u75 : (¬ (w 18 = .C)) := fun z => h617 d bad z x0 x1 x2
  have u5 : (¬ (w 1 = .A)) := fun z => h572 d bad z u75 u23 u61
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h573 d bad z u75 u4 u3)
  have u7 : (¬ (w 1 = .C)) := fun z => h83 d bad z u76 u89
  have u71 : (¬ (w 17 = .C)) := fun z => h371 d bad z u76 u161
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h2 d bad u5 u6 u7 z)
  exact h28 d bad u8 u71

private theorem h619 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .A) → (w 6 = .C) → False := by
  intro x0 x1
  have u42 : (¬ (w 10 = .U)) := fun z => h592 d bad z x1
  have u44 : (¬ (w 10 = .G)) := fun z => h566 d bad z x1
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad x0 z)
  have u43 : (¬ (w 10 = .C)) := fun z => h618 d bad z x0 x1
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad u41 z)
  have u134 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h262 d bad u38 u41 z)
  have u124 : (Compatible (w 7) (w 13)) := Classical.byContradiction (fun z => h221 d bad x0 u54 z)
  exact h458 d bad u124 u134

private theorem h620 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .C) → (w 6 = .C) → False := by
  intro x0 x1
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h610 d bad z x1)
  have u42 : (¬ (w 10 = .U)) := fun z => h592 d bad z x1
  have u44 : (¬ (w 10 = .G)) := fun z => h566 d bad z x1
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x1 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h211 d bad x0 z u121
  have u43 : (¬ (w 10 = .C)) := fun z => h608 d bad x0 z
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad u41 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h285 d bad u41 z u140
  have u50 : (¬ (w 12 = .U)) := fun z => h289 d bad u41 z u141
  have u45 : (¬ (w 11 = .A)) := fun z => h305 d bad z u54 u145
  have u49 : (¬ (w 12 = .A)) := fun z => h317 d bad z u54 u148
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h334 d bad u54 u61 z)
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h444 d bad z u152
  have u119 : (¬ (Compatible (w 6) (w 12))) := fun z => h446 d bad z u152
  have u48 : (¬ (w 11 = .G)) := fun z => h199 d bad x1 z u118
  have u52 : (¬ (w 12 = .G)) := fun z => h203 d bad x1 z u119
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u135 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h268 d bad u40 u47 z)
  have u149 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h323 d bad u51 u60 z)
  have u136 : (Compatible (w 9) (w 12)) := Classical.byContradiction (fun z => h272 d bad u40 u51 z)
  have u132 : (¬ (Compatible (w 8) (w 15))) := fun z => h471 d bad z u135 u149
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h523 d bad x0 u44 u36 u42 z u136)
  exact h254 d bad u34 u61 u132

private theorem h621 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (w 6 = .C) → False := by
  intro x0 x1
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h565 d bad z x1
  have u29 : (¬ (w 7 = .A)) := fun z => h619 d bad z x1
  have u31 : (¬ (w 7 = .C)) := fun z => h620 d bad z x1
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h42 d bad u30 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h230 d bad z u37 u126
  have u33 : (¬ (w 8 = .A)) := fun z => h210 d bad u30 z u121
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x1 z)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h610 d bad z x1)
  have u125 : (Compatible (w 7) (w 15)) := Classical.byContradiction (fun z => h226 d bad u30 u61 z)
  have u131 : (¬ (Compatible (w 8) (w 14))) := fun z => h462 d bad u125 z
  have u35 : (¬ (w 8 = .C)) := fun z => h251 d bad z u60 u131
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d bad u33 u34 u35 z)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h285 d bad x0 z u140
  have u50 : (¬ (w 12 = .U)) := fun z => h289 d bad x0 z u141
  have u45 : (¬ (w 11 = .A)) := fun z => h305 d bad z u54 u145
  have u49 : (¬ (w 12 = .A)) := fun z => h317 d bad z u54 u148
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h334 d bad u54 u61 z)
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h444 d bad z u152
  have u119 : (¬ (Compatible (w 6) (w 12))) := fun z => h446 d bad z u152
  have u48 : (¬ (w 11 = .G)) := fun z => h199 d bad x1 z u118
  have u52 : (¬ (w 12 = .G)) := fun z => h203 d bad x1 z u119
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u128 : (Compatible (w 8) (w 11)) := Classical.byContradiction (fun z => h240 d bad u36 u47 z)
  have u149 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h323 d bad u51 u60 z)
  exact h461 d bad u125 u128 u149

private theorem h622 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .C) → False := by
  intro x0
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u60 : (w 14 = .G) := Classical.byContradiction (fun z => h39 d bad x0 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h565 d bad z x0
  have u44 : (¬ (w 10 = .G)) := fun z => h566 d bad z x0
  have u42 : (¬ (w 10 = .U)) := fun z => h592 d bad z x0
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h610 d bad z x0)
  have u29 : (¬ (w 7 = .A)) := fun z => h619 d bad z x0
  have u31 : (¬ (w 7 = .C)) := fun z => h620 d bad z x0
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h8 d bad u29 z u31 u32)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h42 d bad u30 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h210 d bad u30 z u121
  have u125 : (Compatible (w 7) (w 15)) := Classical.byContradiction (fun z => h226 d bad u30 u61 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h230 d bad z u37 u126
  have u131 : (¬ (Compatible (w 8) (w 14))) := fun z => h462 d bad u125 z
  have u35 : (¬ (w 8 = .C)) := fun z => h251 d bad z u60 u131
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d bad u33 u34 u35 z)
  have u116 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h191 d bad x0 u36 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h621 d bad z x0
  have u43 : (w 10 = .C) := Classical.byContradiction (fun z => h11 d bad u41 u42 z u44)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad u43 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h287 d bad u43 z u140
  have u52 : (¬ (w 12 = .G)) := fun z => h291 d bad u43 z u141
  have u127 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h236 d bad u36 u43 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h307 d bad z u56 u145
  have u51 : (¬ (w 12 = .C)) := fun z => h319 d bad z u56 u148
  have u122 : (¬ (Compatible (w 7) (w 11))) := fun z => h449 d bad z u127
  have u123 : (¬ (Compatible (w 7) (w 12))) := fun z => h451 d bad z u127
  have u45 : (¬ (w 11 = .A)) := fun z => h214 d bad u30 z u122
  have u49 : (¬ (w 12 = .A)) := fun z => h218 d bad u30 z u123
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u135 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h265 d bad u37 u46 z)
  have u150 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h326 d bad u50 u61 z)
  exact h432 d bad u116 u135 u150

private theorem h625 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .U) → (¬ (w 8 = .G)) → (w 11 = .U) → (w 13 = .G) → False := by
  intro x0 x1 x2 x3
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h42 d bad x0 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h210 d bad x0 z u121
  have u34 : (¬ (w 8 = .U)) := fun z => h230 d bad z u37 u126
  have u135 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h265 d bad u37 x2 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d bad u33 u34 z x1)
  have u130 : (¬ (Compatible (w 8) (w 13))) := fun z => h469 d bad z u135
  exact h247 d bad u35 x3 u130

private theorem h627 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .U) → (¬ (w 7 = .U)) → (w 15 = .C) → (w 14 = .A) → (¬ (w 7 = .C)) → False := by
  intro x0 x1 x2 x3 x4
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u29 : (¬ (w 7 = .A)) := fun z => h209 d bad z x0 u121
  have u131 : (Compatible (w 8) (w 14)) := Classical.byContradiction (fun z => h250 d bad x0 x3 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 x1 x4 z)
  have u125 : (¬ (Compatible (w 7) (w 15))) := fun z => h462 d bad z u131
  exact h228 d bad u32 x2 u125

private theorem h628 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .G) → (¬ (w 8 = .U)) → (¬ (w 8 = .G)) → (w 15 = .C) → (Compatible (w 12) (w 14)) → (w 11 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u35 : (¬ (w 8 = .C)) := fun z => h212 d bad x0 z u121
  have u125 : (Compatible (w 7) (w 15)) := Classical.byContradiction (fun z => h228 d bad x0 x3 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z x1 u35 x2)
  have u128 : (¬ (Compatible (w 8) (w 11))) := fun z => h461 d bad u125 z x4
  exact h237 d bad u33 x5 u128

private theorem h630 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .G) → (w 10 = .C) → False := by
  intro x0 x1
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad x0 z)
  have u117 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h196 d bad x0 x1 z)
  have u151 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h332 d bad u56 u59 z)
  exact h439 d bad u117 u151

private theorem h631 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .U) → (w 6 = .A) → False := by
  intro x0 x1
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad x1 z)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h34 d bad x0 z)
  have u111 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h170 d bad x0 x1 z)
  have u154 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h342 d bad u58 u65 z)
  exact h423 d bad u111 u154

private theorem h632 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 17 = .C) → (¬ (w 18 = .C)) → (Compatible (w 5) (w 12)) → (w 5 = .A) → (Compatible (w 6) (w 11)) → (w 14 = .U) → (w 15 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u76 : (¬ (w 18 = .G)) := fun z => h371 d bad x0 z u161
  have u157 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h356 d bad x6 x0 z)
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h426 d bad z u157
  have u74 : (¬ (w 18 = .U)) := fun z => h181 d bad x3 z u114
  have u155 : (¬ (Compatible (w 14) (w 18))) := fun z => h424 d bad x2 x4 z u157
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 x1 u76)
  exact h346 d bad x5 u73 u155

private theorem h633 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .G) → (w 1 = .C) → False := by
  intro x0 x1
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h27 d bad x1 z)
  have u79 : (w 19 = .C) := Classical.byContradiction (fun z => h24 d bad x0 z)
  have u81 : (Compatible (w 0) (w 1)) := Classical.byContradiction (fun z => h52 d bad x0 x1 z)
  have u162 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h376 d bad u72 u79 z)
  exact h389 d bad u81 u162

private theorem h634 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .G) → (w 1 = .C) → False := by
  intro x0 x1
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h27 d bad x1 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u83 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h59 d bad x1 x0 z)
  have u109 : (Compatible (w 4) (w 17)) := Classical.byContradiction (fun z => h163 d bad u19 u72 z)
  exact h393 d bad u83 u109

private theorem h635 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 2 = .U)) → (¬ (w 2 = .A)) → (¬ (w 3 = .A)) → (¬ (w 2 = .G)) → (w 5 = .A) → (w 15 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h495 d bad x1 x2 z x0)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad x1 x0 z x3)
  have u97 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h114 d bad u14 x4 z)
  have u93 : (Compatible (w 2) (w 15)) := Classical.byContradiction (fun z => h99 d bad u11 x5 z)
  exact h408 d bad u93 u97

private theorem h637 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .A) → (w 5 = .A) → False := by
  intro x0 x1
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h33 d bad x1 z)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h29 d bad x0 z)
  have u94 : (Compatible (w 2) (w 16)) := Classical.byContradiction (fun z => h101 d bad x0 u66 z)
  have u105 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h146 d bad u18 x1 z)
  exact h413 d bad u94 u105

private theorem h638 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 2 = .U)) → (¬ (w 2 = .G)) → (Compatible (w 5) (w 12)) → (w 5 = .A) → (Compatible (w 6) (w 11)) → (w 14 = .U) → (w 15 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u9 : (¬ (w 2 = .A)) := fun z => h637 d bad z x3
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h635 d bad x0 u9 z x1 x3 x6)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x0 z x1)
  have u100 : (Compatible (w 3) (w 14)) := Classical.byContradiction (fun z => h125 d bad u13 x5 z)
  have u93 : (Compatible (w 2) (w 15)) := Classical.byContradiction (fun z => h99 d bad u11 x6 z)
  exact h409 d bad u93 u100 x2 x4

private theorem h639 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .C) → (¬ (w 18 = .C)) → (Compatible (w 5) (w 12)) → (w 5 = .A) → (Compatible (w 6) (w 11)) → (w 14 = .U) → (w 15 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h33 d bad x3 z)
  have u76 : (¬ (w 18 = .G)) := fun z => h83 d bad x0 z u89
  have u88 : (Compatible (w 1) (w 15)) := Classical.byContradiction (fun z => h79 d bad x0 x6 z)
  have u160 : (¬ (Compatible (w 16) (w 18))) := fun z => h404 d bad u88 z
  have u73 : (¬ (w 18 = .A)) := fun z => h366 d bad u66 z u160
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z x1 u76)
  have u12 : (¬ (w 2 = .G)) := fun z => h634 d bad z x0
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h638 d bad z u12 x2 x3 x4 x5 x6)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h30 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h86 d bad u10 z u90
  have u14 : (¬ (w 3 = .U)) := fun z => h110 d bad z u17 u96
  have u107 : (Compatible (w 4) (w 14)) := Classical.byContradiction (fun z => h153 d bad u17 x5 z)
  have u110 : (Compatible (w 4) (w 18)) := Classical.byContradiction (fun z => h165 d bad u17 u74 z)
  have u101 : (¬ (Compatible (w 3) (w 15))) := fun z => h419 d bad z u107 x2 x4
  have u84 : (¬ (Compatible (w 1) (w 3))) := fun z => h396 d bad z u110
  have u15 : (¬ (w 3 = .C)) := fun z => h131 d bad z x6 u101
  have u16 : (¬ (w 3 = .G)) := fun z => h63 d bad x0 z u84
  exact h4 d bad u13 u14 u15 u16

private theorem h640 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .G) → (w 5 = .A) → False := by
  intro x0 x1
  have u82 : (¬ (Compatible (w 0) (w 18))) := fun z => h390 d bad z
  have u163 : (¬ (Compatible (w 18) (w 19))) := fun z => h488 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h383 d bad z x1
  have u1 : (¬ (w 0 = .A)) := fun z => h381 d bad z x1
  have u3 : (¬ (w 0 = .C)) := fun z => h55 d bad z x0 u82
  have u79 : (¬ (w 19 = .C)) := fun z => h380 d bad x0 z u163
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  exact h24 d bad u4 u79

private theorem h641 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .U) → (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u5 : (¬ (w 1 = .A)) := fun z => h81 d bad z x0 u89
  have u69 : (¬ (w 17 = .A)) := fun z => h369 d bad z x0 u161
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z x1 x2)
  exact h26 d bad u6 u69

private theorem h642 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 18 = .C)) → (Compatible (w 5) (w 12)) → (w 5 = .A) → (Compatible (w 6) (w 11)) → (w 14 = .U) → (w 15 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u76 : (¬ (w 18 = .G)) := fun z => h640 d bad z x2
  have u71 : (¬ (w 17 = .C)) := fun z => h632 d bad z x0 x1 x2 x3 x4 x5
  have u8 : (¬ (w 1 = .G)) := fun z => h28 d bad z u71
  have u7 : (¬ (w 1 = .C)) := fun z => h639 d bad z x0 x1 x2 x3 x4 x5
  have u74 : (¬ (w 18 = .U)) := fun z => h641 d bad z u7 u8
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 x0 u76)
  have u6 : (¬ (w 1 = .U)) := fun z => h82 d bad z u73 u89
  have u70 : (¬ (w 17 = .U)) := fun z => h370 d bad z u73 u161
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  exact h25 d bad u5 u70

private theorem h643 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .A) → (w 15 = .G) → (w 12 = .U) → (w 11 = .U) → False := by
  intro x0 x1 x2 x3
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u67 : (¬ (w 16 = .C)) := fun z => h352 d bad x1 z u156
  have u24 : (¬ (w 5 = .G)) := fun z => h36 d bad z u67
  have u23 : (¬ (w 5 = .C)) := fun z => h179 d bad z x1 u113
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h197 d bad x0 x3 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h631 d bad z x0
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u112 : (Compatible (w 5) (w 12)) := Classical.byContradiction (fun z => h173 d bad u21 x2 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h381 d bad z u21
  have u2 : (¬ (w 0 = .U)) := fun z => h383 d bad z u21
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h642 d bad z u112 u21 u118 u58 x1)
  exact h508 d bad u75 u2 u1

private theorem h645 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .A) → (w 6 = .U) → False := by
  intro x0 x1
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h38 d bad x1 z)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h33 d bad x0 z)
  have u111 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h169 d bad x0 x1 z)
  have u154 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h341 d bad u57 u66 z)
  exact h423 d bad u111 u154

private theorem h647 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .U) → (Compatible (w 5) (w 12)) → (w 16 = .A) → (Compatible (w 6) (w 11)) → (w 14 = .A) → (w 15 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h345 d bad x4 x0 z)
  have u160 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h365 d bad x2 x0 z)
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h424 d bad x1 x3 u155 z
  have u88 : (¬ (Compatible (w 1) (w 15))) := fun z => h404 d bad z u160
  have u71 : (¬ (w 17 = .C)) := fun z => h356 d bad x5 z u157
  have u7 : (¬ (w 1 = .C)) := fun z => h79 d bad z x5 u88
  have u8 : (¬ (w 1 = .G)) := fun z => h28 d bad z u71
  exact h641 d bad x0 u7 u8

private theorem h648 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .G) → (w 5 = .U) → False := by
  intro x0 x1
  have u82 : (¬ (Compatible (w 0) (w 18))) := fun z => h390 d bad z
  have u163 : (¬ (Compatible (w 18) (w 19))) := fun z => h488 d bad z
  have u2 : (¬ (w 0 = .U)) := fun z => h384 d bad z x1
  have u1 : (¬ (w 0 = .A)) := fun z => h382 d bad z x1
  have u3 : (¬ (w 0 = .C)) := fun z => h55 d bad z x0 u82
  have u79 : (¬ (w 19 = .C)) := fun z => h380 d bad x0 z u163
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad u1 u2 u3 z)
  exact h24 d bad u4 u79

private theorem h649 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 3 = .U)) → (¬ (w 3 = .A)) → (¬ (w 2 = .U)) → (w 1 = .C) → (w 18 = .A) → (Compatible (w 5) (w 12)) → (Compatible (w 6) (w 11)) → (w 14 = .A) → (w 15 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h495 d bad z x1 x0 x2)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h29 d bad u9 z)
  have u110 : (Compatible (w 4) (w 18)) := Classical.byContradiction (fun z => h166 d bad u18 x4 z)
  have u107 : (Compatible (w 4) (w 14)) := Classical.byContradiction (fun z => h154 d bad u18 x7 z)
  have u84 : (¬ (Compatible (w 1) (w 3))) := fun z => h396 d bad z u110
  have u101 : (¬ (Compatible (w 3) (w 15))) := fun z => h419 d bad z u107 x5 x6
  have u16 : (¬ (w 3 = .G)) := fun z => h63 d bad x3 z u84
  have u15 : (¬ (w 3 = .C)) := fun z => h131 d bad z x8 u101
  exact h4 d bad x1 x0 u15 u16

private theorem h650 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .U) → (¬ (w 2 = .U)) → (¬ (w 2 = .G)) → (Compatible (w 5) (w 12)) → (Compatible (w 6) (w 11)) → (w 14 = .A) → (w 15 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h85 d bad z x0 u90
  have u100 : (Compatible (w 3) (w 14)) := Classical.byContradiction (fun z => h126 d bad x0 x5 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x1 z x2)
  have u93 : (¬ (Compatible (w 2) (w 15))) := fun z => h409 d bad z u100 x3 x4
  exact h99 d bad u11 x6 u93

private theorem h651 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 2 = .U)) → (Compatible (w 5) (w 12)) → (w 5 = .U) → (Compatible (w 6) (w 11)) → (w 14 = .A) → (w 15 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u1 : (¬ (w 0 = .A)) := fun z => h382 d bad z x2
  have u2 : (¬ (w 0 = .U)) := fun z => h384 d bad z x2
  have u75 : (¬ (w 18 = .C)) := fun z => h508 d bad z u2 u1
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h34 d bad x2 z)
  have u74 : (¬ (w 18 = .U)) := fun z => h647 d bad z x1 u65 x3 x4 x5
  have u76 : (¬ (w 18 = .G)) := fun z => h648 d bad z x2
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 u75 u76)
  have u6 : (¬ (w 1 = .U)) := fun z => h82 d bad z u73 u89
  have u70 : (¬ (w 17 = .U)) := fun z => h370 d bad z u73 u161
  have u5 : (¬ (w 1 = .A)) := fun z => h25 d bad z u70
  have u114 : (Compatible (w 5) (w 18)) := Classical.byContradiction (fun z => h182 d bad x2 u73 z)
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h426 d bad u114 z
  have u71 : (¬ (w 17 = .C)) := fun z => h356 d bad x5 z u157
  have u8 : (¬ (w 1 = .G)) := fun z => h28 d bad z u71
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  have u12 : (¬ (w 2 = .G)) := fun z => h634 d bad z u7
  have u14 : (¬ (w 3 = .U)) := fun z => h650 d bad z x0 u12 x1 x3 x4 x5
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h649 d bad u14 z x0 u7 u73 x1 x3 x4 x5)
  have u18 : (¬ (w 4 = .U)) := fun z => h109 d bad u13 z u96
  have u97 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h113 d bad u13 x2 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h29 d bad z u18
  have u93 : (¬ (Compatible (w 2) (w 15))) := fun z => h408 d bad z u97
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x0 z u12)
  exact h99 d bad u11 x5 u93

private theorem h652 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .U) → (w 15 = .G) → (w 10 = .C) → False := by
  intro x0 x1 x2
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u67 : (¬ (w 16 = .C)) := fun z => h352 d bad x1 z u156
  have u24 : (¬ (w 5 = .G)) := fun z => h36 d bad z u67
  have u142 : (Compatible (w 10) (w 15)) := Classical.byContradiction (fun z => h295 d bad x2 x1 z)
  have u149 : (¬ (Compatible (w 12) (w 14))) := fun z => h476 d bad u142 z
  have u146 : (¬ (Compatible (w 11) (w 14))) := fun z => h475 d bad u142 z
  have u23 : (¬ (w 5 = .C)) := fun z => h179 d bad z x1 u113
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad x2 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h319 d bad z u56 u148
  have u47 : (¬ (w 11 = .C)) := fun z => h307 d bad z u56 u145
  have u52 : (¬ (w 12 = .G)) := fun z => h291 d bad x2 z u141
  have u48 : (¬ (w 11 = .G)) := fun z => h287 d bad x2 z u140
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h322 d bad z u57 u149
  have u46 : (¬ (w 11 = .U)) := fun z => h310 d bad z u57 u146
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h198 d bad x0 u45 z)
  have u21 : (¬ (w 5 = .A)) := fun z => h645 d bad z x0
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h34 d bad u22 z)
  have u112 : (Compatible (w 5) (w 12)) := Classical.byContradiction (fun z => h174 d bad u22 u49 z)
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h651 d bad z u112 u22 u118 u57 x1)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h30 d bad u10 z)
  have u94 : (Compatible (w 2) (w 16)) := Classical.byContradiction (fun z => h102 d bad u10 u65 z)
  have u105 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h145 d bad u17 u22 z)
  exact h413 d bad u94 u105

private theorem h653 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .G) → (w 10 = .C) → False := by
  intro x0 x1
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h630 d bad z x1
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h319 d bad z u56 u148
  have u47 : (¬ (w 11 = .C)) := fun z => h307 d bad z u56 u145
  have u52 : (¬ (w 12 = .G)) := fun z => h291 d bad x1 z u141
  have u48 : (¬ (w 11 = .G)) := fun z => h287 d bad x1 z u140
  have u142 : (Compatible (w 10) (w 15)) := Classical.byContradiction (fun z => h295 d bad x1 x0 z)
  have u146 : (¬ (Compatible (w 11) (w 14))) := fun z => h475 d bad u142 z
  have u149 : (¬ (Compatible (w 12) (w 14))) := fun z => h476 d bad u142 z
  have u26 : (¬ (w 6 = .U)) := fun z => h652 d bad z x0 x1
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad u25 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h309 d bad z u58 u146
  have u49 : (¬ (w 12 = .A)) := fun z => h321 d bad z u58 u149
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  exact h643 d bad u25 x0 u50 u46

private theorem h654 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .A) → (w 3 = .C) → (w 2 = .U) → (w 16 = .U) → (w 15 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u5 : (¬ (w 1 = .A)) := fun z => h601 d bad z x2
  have u6 : (¬ (w 1 = .U)) := fun z => h82 d bad z x0 u89
  have u160 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h366 d bad x3 x0 z)
  have u95 : (Compatible (w 2) (w 18)) := Classical.byContradiction (fun z => h106 d bad x2 x0 z)
  have u88 : (¬ (Compatible (w 1) (w 15))) := fun z => h404 d bad z u160
  have u103 : (¬ (Compatible (w 3) (w 17))) := fun z => h415 d bad u95 z
  have u8 : (¬ (w 1 = .G)) := fun z => h80 d bad z x4 u88
  have u72 : (¬ (w 17 = .G)) := fun z => h139 d bad x1 z u103
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h2 d bad u5 u6 z u8)
  exact h27 d bad u7 u72

private theorem h656 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 0 = .C) → (w 1 = .G) → False := by
  intro x0 x1
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h28 d bad x1 z)
  have u80 : (w 19 = .G) := Classical.byContradiction (fun z => h23 d bad x0 z)
  have u81 : (Compatible (w 0) (w 1)) := Classical.byContradiction (fun z => h51 d bad x0 x1 z)
  have u162 : (Compatible (w 17) (w 19)) := Classical.byContradiction (fun z => h375 d bad u71 u80 z)
  exact h389 d bad u81 u162

private theorem h657 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 9 = .U) → (¬ (w 8 = .U)) → (¬ (w 8 = .G)) → (w 12 = .A) → (w 13 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u33 : (¬ (w 8 = .A)) := fun z => h229 d bad z x0 u126
  have u136 : (Compatible (w 9) (w 12)) := Classical.byContradiction (fun z => h270 d bad x0 x3 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d bad u33 x1 z x2)
  have u130 : (¬ (Compatible (w 8) (w 13))) := fun z => h470 d bad z u136
  exact h247 d bad u35 x4 u130

private theorem h658 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 8 = .U)) → (¬ (w 7 = .U)) → (¬ (w 8 = .G)) → (w 6 = .A) → (w 10 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u52 : (¬ (w 12 = .G)) := fun z => h291 d bad x4 z u141
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad x4 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h319 d bad z u56 u148
  have u28 : (¬ (w 6 = .G)) := fun z => h630 d bad z x4
  have u62 : (¬ (w 15 = .U)) := fun z => h560 d bad z u27 u28
  have u64 : (¬ (w 15 = .G)) := fun z => h653 d bad z x4
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad x3 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h338 d bad u58 z u153
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d bad u61 u62 z u64)
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h336 d bad u56 u63 z)
  have u119 : (¬ (Compatible (w 6) (w 12))) := fun z => h446 d bad z u152
  have u50 : (¬ (w 12 = .U)) := fun z => h201 d bad x3 z u119
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u31 : (¬ (w 7 = .C)) := fun z => h608 d bad z x4
  have u38 : (¬ (w 9 = .U)) := fun z => h657 d bad z x0 x2 u49 u56
  have u29 : (¬ (w 7 = .A)) := fun z => h41 d bad z u38
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 x1 u31 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h212 d bad u32 z u121
  have u125 : (Compatible (w 7) (w 15)) := Classical.byContradiction (fun z => h228 d bad u32 u63 z)
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z x0 u35 x2)
  have u131 : (¬ (Compatible (w 8) (w 14))) := fun z => h462 d bad u125 z
  exact h249 d bad u33 u58 u131

private theorem h659 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 7 = .U)) → (¬ (w 8 = .G)) → (w 6 = .A) → (w 10 = .C) → False := by
  intro x0 x1 x2 x3
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad x2 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h291 d bad x3 z u141
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad x3 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h319 d bad z u56 u148
  have u28 : (¬ (w 6 = .G)) := fun z => h630 d bad z x3
  have u62 : (¬ (w 15 = .U)) := fun z => h560 d bad z u27 u28
  have u64 : (¬ (w 15 = .G)) := fun z => h653 d bad z x3
  have u61 : (¬ (w 15 = .A)) := fun z => h338 d bad u58 z u153
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d bad u61 u62 z u64)
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h336 d bad u56 u63 z)
  have u119 : (¬ (Compatible (w 6) (w 12))) := fun z => h446 d bad z u152
  have u50 : (¬ (w 12 = .U)) := fun z => h201 d bad x2 z u119
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u149 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h321 d bad u49 u58 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h307 d bad z u56 u145
  have u48 : (¬ (w 11 = .G)) := fun z => h287 d bad x3 z u140
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h444 d bad z u152
  have u46 : (¬ (w 11 = .U)) := fun z => h197 d bad x2 z u118
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u31 : (¬ (w 7 = .C)) := fun z => h608 d bad z x3
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h658 d bad z x0 x1 x2 x3)
  have u29 : (¬ (w 7 = .A)) := fun z => h209 d bad z u34 u121
  have u128 : (Compatible (w 8) (w 11)) := Classical.byContradiction (fun z => h238 d bad u34 u45 z)
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 x0 u31 z)
  have u125 : (¬ (Compatible (w 7) (w 15))) := fun z => h461 d bad z u128 u149
  exact h228 d bad u32 u63 u125

private theorem h660 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .U) → (w 6 = .A) → False := by
  intro x0 x1
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad x1 z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h42 d bad x0 z)
  have u115 : (Compatible (w 6) (w 7)) := Classical.byContradiction (fun z => h185 d bad x1 x0 z)
  have u137 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h273 d bad u37 u58 z)
  exact h430 d bad u115 u137

private theorem h661 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .A) → (w 10 = .C) → False := by
  intro x0 x1
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u64 : (¬ (w 15 = .G)) := fun z => h653 d bad z x1
  have u28 : (¬ (w 6 = .G)) := fun z => h630 d bad z x1
  have u62 : (¬ (w 15 = .U)) := fun z => h560 d bad z u27 u28
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h319 d bad z u56 u148
  have u47 : (¬ (w 11 = .C)) := fun z => h307 d bad z u56 u145
  have u31 : (¬ (w 7 = .C)) := fun z => h608 d bad z x1
  have u52 : (¬ (w 12 = .G)) := fun z => h291 d bad x1 z u141
  have u48 : (¬ (w 11 = .G)) := fun z => h287 d bad x1 z u140
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h338 d bad u58 z u153
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d bad u61 u62 z u64)
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h336 d bad u56 u63 z)
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h444 d bad z u152
  have u119 : (¬ (Compatible (w 6) (w 12))) := fun z => h446 d bad z u152
  have u46 : (¬ (w 11 = .U)) := fun z => h197 d bad x0 z u118
  have u50 : (¬ (w 12 = .U)) := fun z => h201 d bad x0 z u119
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u149 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h321 d bad u49 u58 z)
  have u30 : (¬ (w 7 = .U)) := fun z => h660 d bad z x0
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h659 d bad u30 z x0 x1)
  have u39 : (¬ (w 9 = .C)) := fun z => h232 d bad u36 z u126
  have u132 : (Compatible (w 8) (w 15)) := Classical.byContradiction (fun z => h256 d bad u36 u63 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h44 d bad z u39
  have u135 : (¬ (Compatible (w 9) (w 11))) := fun z => h471 d bad u132 z u149
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z u30 u31 u32)
  have u38 : (¬ (w 9 = .U)) := fun z => h266 d bad z u45 u135
  exact h41 d bad u29 u38

private theorem h662 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .G) → (¬ (w 10 = .G)) → (¬ (w 10 = .U)) → (w 10 = .C) → False := by
  intro x0 x1 x2 x3
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h630 d bad z x3
  have u25 : (¬ (w 6 = .A)) := fun z => h661 d bad z x3
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h38 d bad u26 z)
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad x3 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h307 d bad z u56 u145
  have u48 : (¬ (w 11 = .G)) := fun z => h287 d bad x3 z u140
  have u62 : (¬ (w 15 = .U)) := fun z => h560 d bad z u27 u28
  have u64 : (¬ (w 15 = .G)) := fun z => h653 d bad z x3
  have u61 : (¬ (w 15 = .A)) := fun z => h206 d bad u26 z u120
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d bad u61 u62 z u64)
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h336 d bad u56 u63 z)
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h444 d bad z u152
  have u45 : (¬ (w 11 = .A)) := fun z => h198 d bad u26 z u118
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u146 : (Compatible (w 11) (w 14)) := Classical.byContradiction (fun z => h310 d bad u46 u57 z)
  have u142 : (¬ (Compatible (w 10) (w 15))) := fun z => h475 d bad z u146
  have u52 : (¬ (w 12 = .G)) := fun z => h291 d bad x3 z u141
  have u51 : (¬ (w 12 = .C)) := fun z => h319 d bad z u56 u148
  have u119 : (¬ (Compatible (w 6) (w 12))) := fun z => h446 d bad z u152
  have u49 : (¬ (w 12 = .A)) := fun z => h202 d bad u26 z u119
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u149 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h322 d bad u50 u57 z)
  have u117 : (¬ (Compatible (w 6) (w 10))) := fun z => h440 d bad z u152
  have u39 : (¬ (w 9 = .C)) := fun z => h232 d bad x0 z u126
  have u132 : (Compatible (w 8) (w 15)) := Classical.byContradiction (fun z => h256 d bad x0 u63 z)
  have u127 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h236 d bad x0 x3 z)
  have u32 : (¬ (w 7 = .G)) := fun z => h44 d bad z u39
  have u115 : (¬ (Compatible (w 6) (w 7))) := fun z => h429 d bad z u132
  have u135 : (¬ (Compatible (w 9) (w 11))) := fun z => h471 d bad u132 z u149
  have u124 : (¬ (Compatible (w 7) (w 13))) := fun z => h455 d bad z u127
  have u37 : (¬ (w 9 = .A)) := fun z => h265 d bad z u46 u135
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h549 d bad u25 x2 u27 u32 u64 u28 x1 z u124 u61 u115 u142 u117)
  exact h42 d bad u30 u37

private theorem h663 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .A) → (w 6 = .U) → False := by
  intro x0 x1
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h38 d bad x1 z)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad x0 z)
  have u115 : (Compatible (w 6) (w 7)) := Classical.byContradiction (fun z => h186 d bad x1 x0 z)
  have u137 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h274 d bad u38 u57 z)
  exact h430 d bad u115 u137

private theorem h664 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 8 = .G)) → (w 10 = .C) → False := by
  intro x0 x1
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h630 d bad z x1
  have u25 : (¬ (w 6 = .A)) := fun z => h661 d bad z x1
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u29 : (¬ (w 7 = .A)) := fun z => h663 d bad z u26
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h38 d bad u26 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h291 d bad x1 z u141
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad x1 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h319 d bad z u56 u148
  have u62 : (¬ (w 15 = .U)) := fun z => h560 d bad z u27 u28
  have u64 : (¬ (w 15 = .G)) := fun z => h653 d bad z x1
  have u61 : (¬ (w 15 = .A)) := fun z => h206 d bad u26 z u120
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d bad u61 u62 z u64)
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h336 d bad u56 u63 z)
  have u119 : (¬ (Compatible (w 6) (w 12))) := fun z => h446 d bad z u152
  have u49 : (¬ (w 12 = .A)) := fun z => h202 d bad u26 z u119
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u149 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h322 d bad u50 u57 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h307 d bad z u56 u145
  have u48 : (¬ (w 11 = .G)) := fun z => h287 d bad x1 z u140
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h444 d bad z u152
  have u45 : (¬ (w 11 = .A)) := fun z => h198 d bad u26 z u118
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u31 : (¬ (w 7 = .C)) := fun z => h608 d bad z x1
  have u30 : (¬ (w 7 = .U)) := fun z => h625 d bad z x0 u46 u56
  have u34 : (¬ (w 8 = .U)) := fun z => h627 d bad z u30 u63 u57 u31
  have u32 : (w 7 = .G) := Classical.byContradiction (fun z => h8 d bad u29 u30 u31 z)
  exact h628 d bad u32 u34 x0 u63 u149 u46

private theorem h665 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .C) → False := by
  intro x0
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u56 : (w 13 = .G) := Classical.byContradiction (fun z => h47 d bad x0 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h287 d bad x0 z u140
  have u47 : (¬ (w 11 = .C)) := fun z => h307 d bad z u56 u145
  have u28 : (¬ (w 6 = .G)) := fun z => h630 d bad z x0
  have u62 : (¬ (w 15 = .U)) := fun z => h560 d bad z u27 u28
  have u64 : (¬ (w 15 = .G)) := fun z => h653 d bad z x0
  have u25 : (¬ (w 6 = .A)) := fun z => h661 d bad z x0
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h38 d bad u26 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h206 d bad u26 z u120
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d bad u61 u62 z u64)
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h336 d bad u56 u63 z)
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h444 d bad z u152
  have u45 : (¬ (w 11 = .A)) := fun z => h198 d bad u26 z u118
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u53 : (¬ (w 13 = .A)) := fun z => h306 d bad u46 z u145
  have u146 : (Compatible (w 11) (w 14)) := Classical.byContradiction (fun z => h310 d bad u46 u57 z)
  have u142 : (¬ (Compatible (w 10) (w 15))) := fun z => h475 d bad z u146
  have u44 : (¬ (w 10 = .G)) := fun z => h296 d bad z u63 u142
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h664 d bad z x0)
  have u42 : (¬ (w 10 = .U)) := fun z => h46 d bad z u53
  exact h662 d bad u36 u44 u42 x0

private theorem h667 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .U) → (¬ (w 11 = .U)) → (¬ (w 12 = .U)) → (w 8 = .A) → (w 15 = .C) → (w 7 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h208 d bad z x4 u120
  have u125 : (Compatible (w 7) (w 15)) := Classical.byContradiction (fun z => h228 d bad x5 x4 z)
  have u131 : (¬ (Compatible (w 8) (w 14))) := fun z => h462 d bad u125 z
  have u58 : (¬ (w 14 = .U)) := fun z => h249 d bad x3 z u131
  have u25 : (¬ (w 6 = .A)) := fun z => h37 d bad z u58
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u116 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h190 d bad u26 x3 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h44 d bad x5 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h286 d bad x0 z u140
  have u49 : (¬ (w 12 = .A)) := fun z => h290 d bad x0 z u141
  have u127 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h233 d bad x3 x0 z)
  have u122 : (¬ (Compatible (w 7) (w 11))) := fun z => h449 d bad z u127
  have u123 : (¬ (Compatible (w 7) (w 12))) := fun z => h451 d bad z u127
  have u47 : (¬ (w 11 = .C)) := fun z => h216 d bad x5 z u122
  have u51 : (¬ (w 12 = .C)) := fun z => h220 d bad x5 z u123
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 x1 u47 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 x2 u51 z)
  have u135 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h267 d bad u39 u48 z)
  have u150 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h328 d bad u52 x4 z)
  exact h432 d bad u116 u135 u150

private theorem h668 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (w 6 = .U) → (w 14 = .A) → False := by
  intro x0 x1 x2
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u117 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h194 d bad x1 x0 z)
  have u151 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h330 d bad u54 x2 z)
  exact h439 d bad u117 u151

private theorem h669 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .G) → (w 7 = .G) → False := by
  intro x0 x1
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h44 d bad x1 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u134 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h263 d bad u39 x0 z)
  have u124 : (Compatible (w 7) (w 13)) := Classical.byContradiction (fun z => h224 d bad x1 u55 z)
  exact h458 d bad u124 u134

private theorem h671 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .U) → (w 5 = .U) → False := by
  intro x0 x1
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h34 d bad x1 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u94 : (Compatible (w 2) (w 16)) := Classical.byContradiction (fun z => h102 d bad x0 u65 z)
  have u105 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h145 d bad u17 x1 z)
  exact h413 d bad u94 u105

private theorem h672 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 3 = .U)) → (¬ (w 3 = .C)) → (¬ (w 3 = .A)) → (w 18 = .U) → (w 17 = .C) → (¬ (w 2 = .U)) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h495 d bad z x2 x0 x5)
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad x2 x0 x1 z)
  have u95 : (Compatible (w 2) (w 18)) := Classical.byContradiction (fun z => h105 d bad u9 x3 z)
  have u103 : (Compatible (w 3) (w 17)) := Classical.byContradiction (fun z => h140 d bad u16 x4 z)
  exact h415 d bad u95 u103

private theorem h673 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .C) → (w 1 = .G) → False := by
  intro x0 x1
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h28 d bad x1 z)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h31 d bad x0 z)
  have u83 : (Compatible (w 1) (w 2)) := Classical.byContradiction (fun z => h60 d bad x1 x0 z)
  have u109 : (Compatible (w 4) (w 17)) := Classical.byContradiction (fun z => h164 d bad u20 u71 z)
  exact h393 d bad u83 u109

private theorem h674 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 2 = .A)) → (¬ (w 2 = .C)) → (¬ (w 2 = .U)) → (Compatible (w 11) (w 15)) → (Compatible (w 10) (w 16)) → (w 8 = .U) → (w 16 = .A) → (w 15 = .G) → (w 7 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h44 d bad x8 z)
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x0 x2 x1 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h32 d bad u12 z)
  have u92 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h96 d bad u12 u39 z)
  have u108 : (Compatible (w 4) (w 15)) := Classical.byContradiction (fun z => h159 d bad u19 x7 z)
  have u106 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h151 d bad u19 x8 z)
  have u102 : (¬ (Compatible (w 3) (w 16))) := fun z => h421 d bad z u108
  have u99 : (¬ (Compatible (w 3) (w 8))) := fun z => h407 d bad u92 z u106 x4 x3
  have u14 : (¬ (w 3 = .U)) := fun z => h134 d bad z x6 u102
  have u13 : (¬ (w 3 = .A)) := fun z => h121 d bad z x5 u99
  exact h495 d bad x0 u13 u14 x2

private theorem h675 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .G) → (Compatible (w 11) (w 15)) → (Compatible (w 10) (w 16)) → (w 8 = .U) → (w 5 = .U) → (w 15 = .G) → (w 14 = .A) → (w 7 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h671 d bad z x4
  have u1 : (¬ (w 0 = .A)) := fun z => h382 d bad z x4
  have u2 : (¬ (w 0 = .U)) := fun z => h384 d bad z x4
  have u75 : (¬ (w 18 = .C)) := fun z => h508 d bad z u2 u1
  have u76 : (¬ (w 18 = .G)) := fun z => h648 d bad z x4
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h34 d bad x4 z)
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h44 d bad x7 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u87 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h76 d bad x0 u39 z)
  have u157 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h356 d bad x5 u71 z)
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h426 d bad z u157
  have u73 : (¬ (w 18 = .A)) := fun z => h182 d bad x4 z u114
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 u76)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h345 d bad x6 u74 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h673 d bad z x0
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h674 d bad z u11 u10 x1 x2 x3 u65 x5 x7)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h29 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h85 d bad u9 z u90
  have u91 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h89 d bad u9 x3 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h109 d bad z u18 u96
  have u98 : (¬ (Compatible (w 3) (w 7))) := fun z => h402 d bad u87 u91 z u155 u157
  have u15 : (w 3 = .C) := Classical.byContradiction (fun z => h672 d bad u14 z u13 u74 u71 u10)
  exact h119 d bad u15 x7 u98

private theorem h676 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 1 = .C)) → (¬ (w 1 = .G)) → (¬ (w 18 = .C)) → (¬ (w 18 = .G)) → False := by
  intro x0 x1 x2 x3
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u74 : (¬ (w 18 = .U)) := fun z => h641 d bad z x0 x1
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 x2 x3)
  have u6 : (¬ (w 1 = .U)) := fun z => h82 d bad z u73 u89
  have u70 : (¬ (w 17 = .U)) := fun z => h370 d bad z u73 u161
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 x0 x1)
  exact h25 d bad u5 u70

private theorem h677 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .U) → (w 10 = .U) → (¬ (w 15 = .C)) → (w 14 = .A) → (w 7 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad x1 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h306 d bad z u53 u145
  have u45 : (¬ (w 11 = .A)) := fun z => h286 d bad x1 z u140
  have u62 : (¬ (w 15 = .U)) := fun z => h337 d bad x3 z u153
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h44 d bad x4 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h232 d bad z u39 u126
  have u35 : (¬ (w 8 = .C)) := fun z => h212 d bad x4 z u121
  have u61 : (¬ (w 15 = .A)) := fun z => h206 d bad x0 z u120
  have u21 : (¬ (w 5 = .A)) := fun z => h645 d bad z x0
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d bad u61 u62 x2 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h179 d bad z u64 u113
  have u67 : (¬ (w 16 = .C)) := fun z => h352 d bad u64 z u156
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h279 d bad u39 u64 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h36 d bad z u67
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h434 d bad z u138
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u33 : (¬ (w 8 = .A)) := fun z => h190 d bad x0 z u116
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h34 d bad u22 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h382 d bad z u22
  have u2 : (¬ (w 0 = .U)) := fun z => h384 d bad z u22
  have u76 : (¬ (w 18 = .G)) := fun z => h648 d bad z u22
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  have u143 : (Compatible (w 10) (w 16)) := Classical.byContradiction (fun z => h298 d bad x1 u65 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h508 d bad z u2 u1
  have u130 : (Compatible (w 8) (w 13)) := Classical.byContradiction (fun z => h246 d bad u34 u53 z)
  have u135 : (¬ (Compatible (w 9) (w 11))) := fun z => h469 d bad u130 z
  have u48 : (¬ (w 11 = .G)) := fun z => h267 d bad u39 z u135
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u147 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h315 d bad u47 u64 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h675 d bad z u147 u143 u34 u22 u64 x3 x4
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h676 d bad z u8 u75 u76)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h27 d bad u7 z)
  have u88 : (Compatible (w 1) (w 15)) := Classical.byContradiction (fun z => h79 d bad u7 u64 z)
  have u86 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h71 d bad u7 x4 z)
  have u139 : (Compatible (w 9) (w 17)) := Classical.byContradiction (fun z => h283 d bad u39 u72 z)
  have u160 : (¬ (Compatible (w 16) (w 18))) := fun z => h404 d bad u88 z
  have u133 : (¬ (Compatible (w 8) (w 18))) := fun z => h401 d bad u86 z u139 u143 u147
  have u74 : (¬ (w 18 = .U)) := fun z => h365 d bad u65 z u160
  have u73 : (¬ (w 18 = .A)) := fun z => h258 d bad u34 z u133
  exact h19 d bad u73 u74 u75 u76

private theorem h678 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .U) → (¬ (w 6 = .U)) → (¬ (w 15 = .C)) → (¬ (w 15 = .U)) → False := by
  intro x0 x1 x2 x3
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u61 : (¬ (w 15 = .A)) := fun z => h178 d bad x0 z u113
  have u25 : (¬ (w 6 = .A)) := fun z => h631 d bad x0 z
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d bad u61 x3 x2 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 x1 u27 z)
  have u59 : (¬ (w 14 = .C)) := fun z => h339 d bad z u64 u153
  exact h40 d bad u28 u59

private theorem h679 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .A) → (w 10 = .U) → False := by
  intro x0 x1
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad x1 z)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u117 : (Compatible (w 6) (w 10)) := Classical.byContradiction (fun z => h193 d bad x0 x1 z)
  have u151 : (Compatible (w 13) (w 14)) := Classical.byContradiction (fun z => h329 d bad u53 u58 z)
  exact h439 d bad u117 u151

private theorem h680 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .G) → (Compatible (w 14) (w 18)) → (w 18 = .G) → (¬ (w 1 = .G)) → (Compatible (w 6) (w 11)) → (w 12 = .C) → (w 15 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h83 d bad z x2 u89
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h36 d bad x0 z)
  have u112 : (Compatible (w 5) (w 12)) := Classical.byContradiction (fun z => h176 d bad x0 x5 z)
  have u160 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h367 d bad u67 x2 z)
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h424 d bad u112 x4 x1 z
  have u88 : (¬ (Compatible (w 1) (w 15))) := fun z => h404 d bad z u160
  have u70 : (¬ (w 17 = .U)) := fun z => h353 d bad x6 z u157
  have u6 : (¬ (w 1 = .U)) := fun z => h78 d bad z x6 u88
  have u5 : (¬ (w 1 = .A)) := fun z => h25 d bad z u70
  exact h2 d bad u5 u6 u7 x3

private theorem h681 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .C) → (w 6 = .G) → False := by
  intro x0 x1
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad x1 z)
  have u68 : (w 16 = .G) := Classical.byContradiction (fun z => h35 d bad x0 z)
  have u111 : (Compatible (w 5) (w 6)) := Classical.byContradiction (fun z => h171 d bad x0 x1 z)
  have u154 : (Compatible (w 14) (w 16)) := Classical.byContradiction (fun z => h343 d bad u59 u68 z)
  exact h423 d bad u111 u154

private theorem h682 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .G) → (¬ (w 1 = .G)) → (w 5 = .G) → (Compatible (w 6) (w 11)) → (w 12 = .C) → (w 15 = .A) → (w 14 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h347 d bad x6 x0 z)
  exact h680 d bad x2 u155 x0 x1 x3 x4 x5

private theorem h684 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .G) → (w 5 = .G) → False := by
  intro x0 x1
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h36 d bad x1 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h32 d bad x0 z)
  have u94 : (Compatible (w 2) (w 16)) := Classical.byContradiction (fun z => h104 d bad x0 u67 z)
  have u105 : (Compatible (w 4) (w 5)) := Classical.byContradiction (fun z => h147 d bad u19 x1 z)
  exact h413 d bad u94 u105

private theorem h685 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 2 = .A)) → (¬ (w 2 = .U)) → (w 5 = .G) → (Compatible (w 6) (w 11)) → (w 12 = .C) → (w 15 = .A) → (w 14 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u12 : (¬ (w 2 = .G)) := fun z => h684 d bad z x2
  have u4 : (¬ (w 0 = .G)) := fun z => h388 d bad z x2
  have u3 : (¬ (w 0 = .C)) := fun z => h386 d bad z x2
  have u112 : (Compatible (w 5) (w 12)) := Classical.byContradiction (fun z => h176 d bad x2 x4 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad x0 x1 z u12)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h31 d bad u11 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h673 d bad u11 z
  have u107 : (Compatible (w 4) (w 14)) := Classical.byContradiction (fun z => h156 d bad u20 x6 z)
  have u76 : (¬ (w 18 = .G)) := fun z => h682 d bad z u8 x2 x3 x4 x5 x6
  have u101 : (¬ (Compatible (w 3) (w 15))) := fun z => h419 d bad z u107 u112 x3
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h573 d bad u76 z u4 u3)
  have u14 : (¬ (w 3 = .U)) := fun z => h130 d bad z x5 u101
  have u114 : (Compatible (w 5) (w 18)) := Classical.byContradiction (fun z => h184 d bad x2 u75 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h372 d bad z u75 u161
  have u110 : (Compatible (w 4) (w 18)) := Classical.byContradiction (fun z => h168 d bad u20 u75 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h495 d bad x0 z u14 x1)
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h426 d bad u114 z
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u84 : (¬ (Compatible (w 1) (w 3))) := fun z => h396 d bad z u110
  have u70 : (¬ (w 17 = .U)) := fun z => h353 d bad x5 z u157
  have u6 : (¬ (w 1 = .U)) := fun z => h62 d bad z u13 u84
  have u5 : (¬ (w 1 = .A)) := fun z => h25 d bad z u70
  exact h2 d bad u5 u6 u7 u8

private theorem h686 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 1 = .G)) → (¬ (w 1 = .U)) → (w 5 = .G) → (Compatible (w 6) (w 11)) → (w 12 = .C) → (w 15 = .A) → (w 14 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h388 d bad z x2
  have u3 : (¬ (w 0 = .C)) := fun z => h386 d bad z x2
  have u76 : (¬ (w 18 = .G)) := fun z => h682 d bad z x0 x2 x3 x4 x5 x6
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h573 d bad u76 z u4 u3)
  have u114 : (Compatible (w 5) (w 18)) := Classical.byContradiction (fun z => h184 d bad x2 u75 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h372 d bad z u75 u161
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h426 d bad u114 z
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u70 : (¬ (w 17 = .U)) := fun z => h353 d bad x5 z u157
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z x1 u7 x0)
  exact h25 d bad u5 u70

private theorem h687 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .G) → (w 5 = .G) → False := by
  intro x0 x1
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u4 : (¬ (w 0 = .G)) := fun z => h388 d bad z x1
  have u3 : (¬ (w 0 = .C)) := fun z => h386 d bad z x1
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h84 d bad x0 z u89
  have u76 : (¬ (w 18 = .G)) := fun z => h371 d bad u71 z u161
  exact h573 d bad u76 u75 u4 u3

private theorem h688 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .U) → (¬ (w 15 = .C)) → (w 14 = .A) → (w 7 = .G) → False := by
  intro x0 x1 x2 x3
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u62 : (¬ (w 15 = .U)) := fun z => h337 d bad x2 z u153
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h286 d bad x0 z u140
  have u49 : (¬ (w 12 = .A)) := fun z => h290 d bad x0 z u141
  have u46 : (¬ (w 11 = .U)) := fun z => h306 d bad z u53 u145
  have u50 : (¬ (w 12 = .U)) := fun z => h318 d bad z u53 u148
  have u26 : (¬ (w 6 = .U)) := fun z => h677 d bad z x0 x1 x2 x3
  have u22 : (¬ (w 5 = .U)) := fun z => h678 d bad z u26 x1 u62
  have u25 : (¬ (w 6 = .A)) := fun z => h679 d bad z x0
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 u27 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h339 d bad u59 z u153
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 x1 u64)
  have u142 : (Compatible (w 10) (w 15)) := Classical.byContradiction (fun z => h294 d bad x0 u61 z)
  have u66 : (¬ (w 16 = .U)) := fun z => h349 d bad u61 z u156
  have u146 : (¬ (Compatible (w 11) (w 14))) := fun z => h475 d bad u142 z
  have u149 : (¬ (Compatible (w 12) (w 14))) := fun z => h476 d bad u142 z
  have u21 : (¬ (w 5 = .A)) := fun z => h33 d bad z u66
  have u48 : (¬ (w 11 = .G)) := fun z => h312 d bad z u59 u146
  have u52 : (¬ (w 12 = .G)) := fun z => h324 d bad z u59 u149
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h200 d bad u28 u47 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h681 d bad z u28
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 u23 z)
  have u112 : (Compatible (w 5) (w 12)) := Classical.byContradiction (fun z => h176 d bad u24 u51 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h687 d bad z u24
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h686 d bad u8 z u24 u118 u51 u61 u59)
  have u9 : (¬ (w 2 = .A)) := fun z => h577 d bad z u6
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h685 d bad u9 z u24 u118 u51 u61 u59)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h30 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h86 d bad u10 z u90
  have u93 : (Compatible (w 2) (w 15)) := Classical.byContradiction (fun z => h98 d bad u10 u61 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h110 d bad z u17 u96
  have u97 : (¬ (Compatible (w 3) (w 5))) := fun z => h408 d bad u93 z
  have u100 : (¬ (Compatible (w 3) (w 14))) := fun z => h409 d bad u93 z u112 u118
  have u15 : (¬ (w 3 = .C)) := fun z => h115 d bad z u24 u97
  have u16 : (¬ (w 3 = .G)) := fun z => h128 d bad z u59 u100
  exact h4 d bad u13 u14 u15 u16

private theorem h689 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .A) → (¬ (Compatible (w 6) (w 12))) → (¬ (Compatible (w 6) (w 11))) → (¬ (w 6 = .U)) → (¬ (w 12 = .U)) → (¬ (w 11 = .U)) → (w 13 = .U) → (w 7 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u49 : (¬ (w 12 = .A)) := fun z => h317 d bad z x6 u148
  have u45 : (¬ (w 11 = .A)) := fun z => h305 d bad z x6 u145
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h44 d bad x7 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h232 d bad z u39 u126
  have u35 : (¬ (w 8 = .C)) := fun z => h212 d bad x7 z u121
  have u58 : (¬ (w 14 = .U)) := fun z => h338 d bad z x0 u153
  have u25 : (¬ (w 6 = .A)) := fun z => h37 d bad z u58
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 x3 u27 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h200 d bad u28 z x2
  have u51 : (¬ (w 12 = .C)) := fun z => h204 d bad u28 z x1
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 x5 u47 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 x4 u51 z)
  have u135 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h267 d bad u39 u48 z)
  have u149 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h324 d bad u52 u59 z)
  have u130 : (¬ (Compatible (w 8) (w 13))) := fun z => h469 d bad z u135
  have u132 : (¬ (Compatible (w 8) (w 15))) := fun z => h471 d bad z u135 u149
  have u33 : (¬ (w 8 = .A)) := fun z => h245 d bad z x6 u130
  have u34 : (¬ (w 8 = .U)) := fun z => h254 d bad z x0 u132
  exact h9 d bad u33 u34 u35 u36

private theorem h691 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .G) → (w 6 = .A) → (¬ (w 15 = .U)) → (w 7 = .G) → False := by
  intro x0 x1 x2 x3
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u144 : (¬ (Compatible (w 11) (w 12))) := fun z => h478 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h669 d bad z x3
  have u42 : (¬ (w 10 = .U)) := fun z => h679 d bad x1 z
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad u41 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h305 d bad z u54 u145
  have u46 : (¬ (w 11 = .U)) := fun z => h285 d bad u41 z u140
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad x1 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h338 d bad u58 z u153
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h44 d bad x3 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h232 d bad z u39 u126
  have u35 : (¬ (w 8 = .C)) := fun z => h212 d bad x3 z u121
  have u47 : (¬ (w 11 = .C)) := fun z => h303 d bad z x0 u144
  have u136 : (Compatible (w 9) (w 12)) := Classical.byContradiction (fun z => h271 d bad u39 x0 z)
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u130 : (¬ (Compatible (w 8) (w 13))) := fun z => h470 d bad z u136
  have u135 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h267 d bad u39 u48 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h245 d bad z u54 u130
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  have u116 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h189 d bad x1 u34 z)
  have u138 : (¬ (Compatible (w 9) (w 15))) := fun z => h434 d bad u116 z
  have u150 : (¬ (Compatible (w 12) (w 15))) := fun z => h432 d bad u116 u135 z
  have u64 : (¬ (w 15 = .G)) := fun z => h279 d bad u39 z u138
  have u63 : (¬ (w 15 = .C)) := fun z => h328 d bad x0 z u150
  exact h16 d bad u61 x2 u63 u64

private theorem h692 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .C) → (¬ (w 18 = .C)) → (Compatible (w 10) (w 16)) → (¬ (w 18 = .G)) → (w 16 = .U) → (Compatible (w 11) (w 15)) → (w 15 = .G) → (w 8 = .A) → (w 7 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h44 d bad x8 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u88 : (Compatible (w 1) (w 15)) := Classical.byContradiction (fun z => h79 d bad x0 x6 z)
  have u86 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h71 d bad x0 x8 z)
  have u139 : (Compatible (w 9) (w 17)) := Classical.byContradiction (fun z => h283 d bad u39 u72 z)
  have u160 : (¬ (Compatible (w 16) (w 18))) := fun z => h404 d bad u88 z
  have u133 : (¬ (Compatible (w 8) (w 18))) := fun z => h401 d bad u86 z u139 x2 x5
  have u73 : (¬ (w 18 = .A)) := fun z => h366 d bad x4 z u160
  have u74 : (¬ (w 18 = .U)) := fun z => h257 d bad x7 z u133
  exact h19 d bad u73 u74 x1 x3

private theorem h693 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .U) → (Compatible (w 14) (w 18)) → (w 18 = .A) → (Compatible (w 15) (w 17)) → (Compatible (w 1) (w 9)) → (w 17 = .C) → (w 8 = .A) → (w 7 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h86 d bad x0 z u90
  have u91 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h90 d bad x0 x6 z)
  have u95 : (Compatible (w 2) (w 18)) := Classical.byContradiction (fun z => h106 d bad x0 x2 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h110 d bad z u17 u96
  have u98 : (¬ (Compatible (w 3) (w 7))) := fun z => h402 d bad x4 u91 z x1 x3
  have u103 : (¬ (Compatible (w 3) (w 17))) := fun z => h415 d bad u95 z
  have u15 : (¬ (w 3 = .C)) := fun z => h119 d bad z x7 u98
  have u16 : (¬ (w 3 = .G)) := fun z => h140 d bad z x5 u103
  exact h4 d bad u13 u14 u15 u16

private theorem h694 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 6 = .G)) → (¬ (w 6 = .U)) → (w 7 = .G) → False := by
  intro x0 x1 x2
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u144 : (¬ (Compatible (w 11) (w 12))) := fun z => h478 d bad z
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h669 d bad z x2
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h44 d bad x2 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h232 d bad z u39 u126
  have u35 : (¬ (w 8 = .C)) := fun z => h212 d bad x2 z u121
  have u62 : (¬ (w 15 = .U)) := fun z => h560 d bad z u27 x0
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z x1 u27 x0)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad u25 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h631 d bad z u25
  have u42 : (¬ (w 10 = .U)) := fun z => h679 d bad u25 z
  have u61 : (¬ (w 15 = .A)) := fun z => h338 d bad u58 z u153
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad u41 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h285 d bad u41 z u140
  have u50 : (¬ (w 12 = .U)) := fun z => h289 d bad u41 z u141
  have u45 : (¬ (w 11 = .A)) := fun z => h305 d bad z u54 u145
  have u49 : (¬ (w 12 = .A)) := fun z => h317 d bad z u54 u148
  have u52 : (¬ (w 12 = .G)) := fun z => h691 d bad z u25 u62 x2
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u123 : (Compatible (w 7) (w 12)) := Classical.byContradiction (fun z => h220 d bad x2 u51 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h304 d bad z u51 u144
  have u127 : (¬ (Compatible (w 8) (w 10))) := fun z => h451 d bad u123 z
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h12 d bad u45 u46 z u48)
  have u34 : (¬ (w 8 = .U)) := fun z => h234 d bad z u41 u127
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u131 : (Compatible (w 8) (w 14)) := Classical.byContradiction (fun z => h249 d bad u33 u58 z)
  have u125 : (¬ (Compatible (w 7) (w 15))) := fun z => h462 d bad z u131
  have u63 : (¬ (w 15 = .C)) := fun z => h228 d bad x2 z u125
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d bad u61 u62 u63 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h179 d bad z u64 u113
  have u67 : (¬ (w 16 = .C)) := fun z => h352 d bad u64 z u156
  have u147 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h315 d bad u47 u64 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h36 d bad z u67
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h33 d bad u21 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h381 d bad z u21
  have u2 : (¬ (w 0 = .U)) := fun z => h383 d bad z u21
  have u9 : (¬ (w 2 = .A)) := fun z => h637 d bad z u21
  have u76 : (¬ (w 18 = .G)) := fun z => h640 d bad z u21
  have u143 : (Compatible (w 10) (w 16)) := Classical.byContradiction (fun z => h297 d bad u41 u66 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h508 d bad z u2 u1
  have u7 : (¬ (w 1 = .C)) := fun z => h692 d bad z u75 u143 u76 u66 u147 u64 u33 x2
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h676 d bad u7 z u75 u76)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h28 d bad u8 z)
  have u87 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h76 d bad u8 u39 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h673 d bad z u8
  have u157 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h356 d bad u64 u71 z)
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h426 d bad z u157
  have u74 : (¬ (w 18 = .U)) := fun z => h181 d bad u21 z u114
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 u75 u76)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h346 d bad u58 u73 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h693 d bad z u155 u73 u157 u87 u71 u33 x2
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u19 : (w 4 = .C) := Classical.byContradiction (fun z => h32 d bad u12 z)
  have u92 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h96 d bad u12 u39 z)
  have u108 : (Compatible (w 4) (w 15)) := Classical.byContradiction (fun z => h159 d bad u19 u64 z)
  have u106 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h151 d bad u19 x2 z)
  have u102 : (¬ (Compatible (w 3) (w 16))) := fun z => h421 d bad z u108
  have u99 : (¬ (Compatible (w 3) (w 8))) := fun z => h407 d bad u92 z u106 u143 u147
  have u13 : (¬ (w 3 = .A)) := fun z => h133 d bad z u66 u102
  have u14 : (¬ (w 3 = .U)) := fun z => h122 d bad z u33 u99
  exact h495 d bad u9 u13 u14 u10

private theorem h695 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .U) → (¬ (w 5 = .G)) → (¬ (w 5 = .C)) → False := by
  intro x0 x1 x2
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u21 : (¬ (w 5 = .A)) := fun z => h177 d bad z x0 u113
  have u65 : (¬ (w 16 = .A)) := fun z => h350 d bad x0 z u156
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z x2 x1)
  exact h34 d bad u22 u65

private theorem h696 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 5 = .G)) → (¬ (w 15 = .G)) → (¬ (w 5 = .C)) → (¬ (w 15 = .C)) → (¬ (w 6 = .U)) → False := by
  intro x0 x1 x2 x3 x4
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u62 : (¬ (w 15 = .U)) := fun z => h695 d bad z x0 x2
  have u22 : (¬ (w 5 = .U)) := fun z => h678 d bad z x4 x3 u62
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 x3 x1)
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 x2 x0)
  have u66 : (¬ (w 16 = .U)) := fun z => h349 d bad u61 z u156
  exact h33 d bad u21 u66

private theorem h697 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .C) → (w 15 = .A) → (w 8 = .A) → (w 6 = .G) → (w 7 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h669 d bad z x4
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h200 d bad x3 x0 z)
  have u122 : (Compatible (w 7) (w 11)) := Classical.byContradiction (fun z => h216 d bad x4 x0 z)
  have u152 : (¬ (Compatible (w 13) (w 15))) := fun z => h444 d bad u118 z
  have u127 : (¬ (Compatible (w 8) (w 10))) := fun z => h449 d bad u122 z
  have u54 : (¬ (w 13 = .U)) := fun z => h334 d bad z x1 u152
  have u42 : (¬ (w 10 = .U)) := fun z => h233 d bad x2 z u127
  have u41 : (¬ (w 10 = .A)) := fun z => h45 d bad z u54
  exact h11 d bad u41 u42 u43 u44

private theorem h698 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .U) → (¬ (w 11 = .C)) → (w 15 = .A) → (w 14 = .C) → False := by
  intro x0 x1 x2 x3
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h286 d bad x0 z u140
  have u142 : (Compatible (w 10) (w 15)) := Classical.byContradiction (fun z => h294 d bad x0 x2 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h306 d bad z u53 u145
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 x1 z)
  have u146 : (¬ (Compatible (w 11) (w 14))) := fun z => h475 d bad u142 z
  exact h312 d bad u48 x3 u146

private theorem h699 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .A) → (w 8 = .A) → (w 6 = .G) → (w 7 = .G) → False := by
  intro x0 x1 x2 x3
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad x2 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h669 d bad z x3
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h44 d bad x3 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h697 d bad z x0 x1 x2 x3
  have u42 : (¬ (w 10 = .U)) := fun z => h698 d bad z u47 x0 u59
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad u41 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h285 d bad u41 z u140
  have u45 : (¬ (w 11 = .A)) := fun z => h305 d bad z u54 u145
  have u130 : (Compatible (w 8) (w 13)) := Classical.byContradiction (fun z => h245 d bad x1 u54 z)
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u135 : (¬ (Compatible (w 9) (w 11))) := fun z => h469 d bad u130 z
  exact h267 d bad u39 u48 u135

private theorem h700 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (¬ (w 11 = .C)) → (w 15 = .U) → (w 14 = .C) → False := by
  intro x0 x1 x2 x3
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h285 d bad x0 z u140
  have u142 : (Compatible (w 10) (w 15)) := Classical.byContradiction (fun z => h293 d bad x0 x2 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h305 d bad z u54 u145
  have u146 : (¬ (Compatible (w 11) (w 14))) := fun z => h475 d bad u142 z
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 x1 z)
  exact h312 d bad u48 x3 u146

private theorem h701 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 11 = .C)) → (Compatible (w 8) (w 15)) → (w 15 = .U) → (w 14 = .C) → (w 7 = .G) → False := by
  intro x0 x1 x2 x3 x4
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u144 : (¬ (Compatible (w 11) (w 12))) := fun z => h478 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h669 d bad z x4
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h44 d bad x4 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h700 d bad z x0 x2 x3
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad u42 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h286 d bad u42 z u140
  have u49 : (¬ (w 12 = .A)) := fun z => h290 d bad u42 z u141
  have u46 : (¬ (w 11 = .U)) := fun z => h306 d bad z u53 u145
  have u50 : (¬ (w 12 = .U)) := fun z => h318 d bad z u53 u148
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 x0 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h304 d bad u48 z u144
  have u135 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h267 d bad u39 u48 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u149 : (¬ (Compatible (w 12) (w 14))) := fun z => h471 d bad x1 u135 z
  exact h324 d bad u52 x3 u149

private theorem h702 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .G) → (Compatible (w 5) (w 12)) → (Compatible (w 6) (w 11)) → (w 15 = .U) → (¬ (w 1 = .G)) → (w 16 = .C) → (w 14 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h83 d bad z x0 u89
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h347 d bad x6 x0 z)
  have u160 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h367 d bad x5 x0 z)
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h424 d bad x1 x2 u155 z
  have u88 : (¬ (Compatible (w 1) (w 15))) := fun z => h404 d bad z u160
  have u69 : (¬ (w 17 = .A)) := fun z => h354 d bad x3 z u157
  have u5 : (¬ (w 1 = .A)) := fun z => h77 d bad z x3 u88
  have u6 : (¬ (w 1 = .U)) := fun z => h26 d bad z u69
  exact h2 d bad u5 u6 u7 x4

private theorem h703 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 3 = .U)) → (¬ (w 3 = .A)) → (Compatible (w 5) (w 12)) → (Compatible (w 6) (w 11)) → (w 15 = .U) → (w 5 = .G) → (w 14 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u3 : (¬ (w 0 = .C)) := fun z => h386 d bad z x5
  have u4 : (¬ (w 0 = .G)) := fun z => h388 d bad z x5
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h36 d bad x5 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h687 d bad z x5
  have u76 : (¬ (w 18 = .G)) := fun z => h702 d bad z x2 x3 x4 u8 u67 x6
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h573 d bad u76 z u4 u3)
  have u72 : (¬ (w 17 = .G)) := fun z => h372 d bad z u75 u161
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u114 : (Compatible (w 5) (w 18)) := Classical.byContradiction (fun z => h184 d bad x5 u75 z)
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h426 d bad u114 z
  have u69 : (¬ (w 17 = .A)) := fun z => h354 d bad x4 z u157
  have u6 : (¬ (w 1 = .U)) := fun z => h26 d bad z u69
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u10 : (¬ (w 2 = .U)) := fun z => h601 d bad u5 z
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h495 d bad z x1 x0 u10)
  have u93 : (Compatible (w 2) (w 15)) := Classical.byContradiction (fun z => h97 d bad u9 x4 z)
  have u97 : (¬ (Compatible (w 3) (w 5))) := fun z => h408 d bad u93 z
  have u100 : (¬ (Compatible (w 3) (w 14))) := fun z => h409 d bad u93 z x2 x3
  have u15 : (¬ (w 3 = .C)) := fun z => h115 d bad z x5 u97
  have u16 : (¬ (w 3 = .G)) := fun z => h128 d bad z x6 u100
  exact h4 d bad x1 x0 u15 u16

private theorem h704 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .U) → (w 1 = .A) → (w 18 = .C) → (¬ (w 2 = .G)) → False := by
  intro x0 x1 x2 x3
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h601 d bad x1 z
  have u9 : (¬ (w 2 = .A)) := fun z => h85 d bad z x0 u90
  have u84 : (Compatible (w 1) (w 3)) := Classical.byContradiction (fun z => h61 d bad x1 x0 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z x3)
  have u110 : (¬ (Compatible (w 4) (w 18))) := fun z => h396 d bad u84 z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h31 d bad u11 z)
  exact h168 d bad u20 x2 u110

private theorem h705 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .A) → (¬ (w 6 = .U)) → (w 7 = .G) → False := by
  intro x0 x1 x2
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u144 : (¬ (Compatible (w 11) (w 12))) := fun z => h478 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h694 d bad z x1 x2)
  have u63 : (¬ (w 15 = .C)) := fun z => h208 d bad u28 z u120
  have u23 : (¬ (w 5 = .C)) := fun z => h681 d bad z u28
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h339 d bad u59 z u153
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h696 d bad z u64 u23 u63 x1)
  have u8 : (¬ (w 1 = .G)) := fun z => h687 d bad z u24
  have u12 : (¬ (w 2 = .G)) := fun z => h684 d bad z u24
  have u4 : (¬ (w 0 = .G)) := fun z => h388 d bad z u24
  have u3 : (¬ (w 0 = .C)) := fun z => h386 d bad z u24
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h36 d bad u24 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h669 d bad z x2
  have u61 : (¬ (w 15 = .A)) := fun z => h699 d bad z x0 u28 x2
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad u61 z u63 u64)
  have u132 : (Compatible (w 8) (w 15)) := Classical.byContradiction (fun z => h253 d bad x0 u62 z)
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h701 d bad z u132 u62 u59 x2)
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h200 d bad u28 u47 z)
  have u122 : (Compatible (w 7) (w 11)) := Classical.byContradiction (fun z => h216 d bad x2 u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h303 d bad u47 z u144
  have u150 : (¬ (Compatible (w 12) (w 15))) := fun z => h442 d bad u118 z
  have u127 : (¬ (Compatible (w 8) (w 10))) := fun z => h449 d bad u122 z
  have u49 : (¬ (w 12 = .A)) := fun z => h325 d bad z u62 u150
  have u42 : (¬ (w 10 = .U)) := fun z => h233 d bad x0 z u127
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u50 : (¬ (w 12 = .U)) := fun z => h289 d bad u41 z u141
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u112 : (Compatible (w 5) (w 12)) := Classical.byContradiction (fun z => h176 d bad u24 u51 z)
  have u76 : (¬ (w 18 = .G)) := fun z => h702 d bad z u112 u118 u62 u8 u67 u59
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h573 d bad u76 z u4 u3)
  have u114 : (Compatible (w 5) (w 18)) := Classical.byContradiction (fun z => h184 d bad u24 u75 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h372 d bad z u75 u161
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h426 d bad u114 z
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u69 : (¬ (w 17 = .A)) := fun z => h354 d bad u62 z u157
  have u6 : (¬ (w 1 = .U)) := fun z => h26 d bad z u69
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h25 d bad u5 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h601 d bad u5 z
  have u14 : (¬ (w 3 = .U)) := fun z => h704 d bad z u5 u75 u12
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h703 d bad u14 z u112 u118 u62 u24 u59)
  have u101 : (Compatible (w 3) (w 15)) := Classical.byContradiction (fun z => h129 d bad u13 u62 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h611 d bad u13 u10 u70 u75 z)
  have u107 : (¬ (Compatible (w 4) (w 14))) := fun z => h419 d bad u101 z u112 u118
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h31 d bad u11 z)
  exact h156 d bad u20 u59 u107

private theorem h706 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (w 15 = .U) → (¬ (w 6 = .U)) → (w 7 = .G) → False := by
  intro x0 x1 x2 x3
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h44 d bad x3 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h232 d bad z u39 u126
  have u35 : (¬ (w 8 = .C)) := fun z => h212 d bad x3 z u121
  have u33 : (¬ (w 8 = .A)) := fun z => h705 d bad z x2 x3
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h694 d bad z x2 x3)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h700 d bad x0 z x1 u59)
  have u127 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h234 d bad u34 x0 z)
  have u122 : (Compatible (w 7) (w 11)) := Classical.byContradiction (fun z => h216 d bad x3 u47 z)
  exact h449 d bad u122 u127

private theorem h707 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .U) → (¬ (w 6 = .U)) → (w 7 = .G) → False := by
  intro x0 x1 x2
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h44 d bad x2 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h232 d bad z u39 u126
  have u35 : (¬ (w 8 = .C)) := fun z => h212 d bad x2 z u121
  have u33 : (¬ (w 8 = .A)) := fun z => h705 d bad z x1 x2
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h694 d bad z x1 x2)
  have u44 : (¬ (w 10 = .G)) := fun z => h669 d bad z x2
  have u41 : (¬ (w 10 = .A)) := fun z => h706 d bad z x0 x1 x2
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad u42 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h286 d bad u42 z u140
  have u46 : (¬ (w 11 = .U)) := fun z => h306 d bad z u53 u145
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h333 d bad u53 x0 z)
  have u130 : (Compatible (w 8) (w 13)) := Classical.byContradiction (fun z => h246 d bad u34 u53 z)
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h444 d bad z u152
  have u135 : (¬ (Compatible (w 9) (w 11))) := fun z => h469 d bad u130 z
  have u47 : (¬ (w 11 = .C)) := fun z => h200 d bad u28 z u118
  have u48 : (¬ (w 11 = .G)) := fun z => h267 d bad u39 z u135
  exact h12 d bad u45 u46 u47 u48

private theorem h708 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (¬ (w 6 = .U)) → (w 7 = .G) → False := by
  intro x0 x1 x2
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h694 d bad z x1 x2)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h339 d bad u59 z u153
  have u63 : (¬ (w 15 = .C)) := fun z => h208 d bad u28 z u120
  have u62 : (¬ (w 15 = .U)) := fun z => h707 d bad z x1 x2
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 u64)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h285 d bad x0 z u140
  have u50 : (¬ (w 12 = .U)) := fun z => h289 d bad x0 z u141
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h334 d bad u54 u61 z)
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h444 d bad z u152
  have u119 : (¬ (Compatible (w 6) (w 12))) := fun z => h446 d bad z u152
  exact h689 d bad u61 u119 u118 x1 u50 u46 u54 x2

private theorem h709 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 6 = .U)) → (w 7 = .G) → False := by
  intro x0 x1
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u144 : (¬ (Compatible (w 11) (w 12))) := fun z => h478 d bad z
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h669 d bad z x1
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h694 d bad z x0 x1)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h208 d bad u28 z u120
  have u23 : (¬ (w 5 = .C)) := fun z => h681 d bad z u28
  have u64 : (¬ (w 15 = .G)) := fun z => h339 d bad u59 z u153
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h696 d bad z u64 u23 u63 x0)
  have u8 : (¬ (w 1 = .G)) := fun z => h687 d bad z u24
  have u62 : (¬ (w 15 = .U)) := fun z => h707 d bad z x0 x1
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 u64)
  have u41 : (¬ (w 10 = .A)) := fun z => h708 d bad z x0 x1
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad u42 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h290 d bad u42 z u141
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h698 d bad u42 z u61 u59)
  have u50 : (¬ (w 12 = .U)) := fun z => h318 d bad z u53 u148
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h200 d bad u28 u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h303 d bad u47 z u144
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u112 : (Compatible (w 5) (w 12)) := Classical.byContradiction (fun z => h176 d bad u24 u51 z)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h686 d bad u8 z u24 u118 u51 u61 u59)
  have u9 : (¬ (w 2 = .A)) := fun z => h577 d bad z u6
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h685 d bad u9 z u24 u118 u51 u61 u59)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h30 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h86 d bad u10 z u90
  have u93 : (Compatible (w 2) (w 15)) := Classical.byContradiction (fun z => h98 d bad u10 u61 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h110 d bad z u17 u96
  have u97 : (¬ (Compatible (w 3) (w 5))) := fun z => h408 d bad u93 z
  have u100 : (¬ (Compatible (w 3) (w 14))) := fun z => h409 d bad u93 z u112 u118
  have u15 : (¬ (w 3 = .C)) := fun z => h115 d bad z u24 u97
  have u16 : (¬ (w 3 = .G)) := fun z => h128 d bad z u59 u100
  exact h4 d bad u13 u14 u15 u16

private theorem h710 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .G) → False := by
  intro x0
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u39 : (w 9 = .C) := Classical.byContradiction (fun z => h44 d bad x0 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h212 d bad x0 z u121
  have u36 : (¬ (w 8 = .G)) := fun z => h232 d bad z u39 u126
  have u44 : (¬ (w 10 = .G)) := fun z => h669 d bad z x0
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h709 d bad z x0)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h38 d bad u26 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h668 d bad z u26 u57
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad u42 z)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h688 d bad u42 z u57 x0)
  have u46 : (¬ (w 11 = .U)) := fun z => h306 d bad z u53 u145
  have u50 : (¬ (w 12 = .U)) := fun z => h318 d bad z u53 u148
  have u125 : (Compatible (w 7) (w 15)) := Classical.byContradiction (fun z => h228 d bad x0 u63 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h667 d bad u42 u46 u50 z u63 x0
  have u131 : (¬ (Compatible (w 8) (w 14))) := fun z => h462 d bad u125 z
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  exact h250 d bad u34 u57 u131

private theorem h711 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .C) → (¬ (Compatible (w 12) (w 15))) → (w 13 = .A) → (¬ (w 8 = .G)) → (w 9 = .G) → (w 6 = .U) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h710 d bad z
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h38 d bad x5 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h337 d bad u57 z u153
  have u29 : (¬ (w 7 = .A)) := fun z => h663 d bad z x5
  have u61 : (¬ (w 15 = .A)) := fun z => h206 d bad x5 z u120
  have u136 : (Compatible (w 9) (w 12)) := Classical.byContradiction (fun z => h272 d bad x4 x0 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h327 d bad x0 z x1
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h525 d bad x2 x3 u32 z u29 u136)
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h16 d bad u61 u62 z u64)
  have u116 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h190 d bad x5 u33 z)
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h280 d bad x4 u63 z)
  exact h434 d bad u116 u138

private theorem h712 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (Compatible (w 12) (w 15))) → (w 10 = .U) → (w 7 = .C) → (w 6 = .U) → False := by
  intro x0 x1 x2 x3
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad x1 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h318 d bad z u53 u148
  have u49 : (¬ (w 12 = .A)) := fun z => h290 d bad x1 z u141
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad x2 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h231 d bad z u40 u126
  have u36 : (¬ (w 8 = .G)) := fun z => h211 d bad x2 z u121
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h38 d bad x3 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h337 d bad u57 z u153
  have u61 : (¬ (w 15 = .A)) := fun z => h206 d bad x3 z u120
  have u51 : (¬ (w 12 = .C)) := fun z => h711 d bad z x0 u53 u36 u40 x3
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u123 : (Compatible (w 7) (w 12)) := Classical.byContradiction (fun z => h219 d bad x2 u52 z)
  have u63 : (¬ (w 15 = .C)) := fun z => h328 d bad u52 z x0
  have u127 : (¬ (Compatible (w 8) (w 10))) := fun z => h451 d bad u123 z
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d bad u61 u62 u63 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h233 d bad z x1 u127
  have u125 : (Compatible (w 7) (w 15)) := Classical.byContradiction (fun z => h227 d bad x2 u64 z)
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  have u131 : (¬ (Compatible (w 8) (w 14))) := fun z => h462 d bad u125 z
  exact h250 d bad u34 u57 u131

private theorem h713 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .A) → (w 10 = .U) → (w 7 = .C) → (w 6 = .U) → False := by
  intro x0 x1 x2 x3
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u150 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h712 d bad z x1 x2 x3)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad x1 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h306 d bad z u53 u145
  have u45 : (¬ (w 11 = .A)) := fun z => h286 d bad x1 z u140
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad x2 z)
  have u116 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h190 d bad x3 x0 z)
  have u127 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h233 d bad x0 x1 z)
  have u135 : (¬ (Compatible (w 9) (w 11))) := fun z => h432 d bad u116 z u150
  have u122 : (¬ (Compatible (w 7) (w 11))) := fun z => h449 d bad z u127
  have u47 : (¬ (w 11 = .C)) := fun z => h268 d bad u40 z u135
  have u48 : (¬ (w 11 = .G)) := fun z => h215 d bad x2 z u122
  exact h12 d bad u45 u46 u47 u48

private theorem h714 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .C) → (Compatible (w 2) (w 8)) → (¬ (w 3 = .U)) → (¬ (w 3 = .A)) → (w 5 = .U) → (w 15 = .C) → (w 7 = .C) → (w 14 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u10 : (¬ (w 2 = .U)) := fun z => h671 d bad z x4
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h495 d bad z x3 x2 u10)
  have u1 : (¬ (w 0 = .A)) := fun z => h382 d bad z x4
  have u2 : (¬ (w 0 = .U)) := fun z => h384 d bad z x4
  have u75 : (¬ (w 18 = .C)) := fun z => h508 d bad z u2 u1
  have u76 : (¬ (w 18 = .G)) := fun z => h648 d bad z x4
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad x6 z)
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h27 d bad x0 z)
  have u87 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h75 d bad x0 u40 z)
  have u157 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h355 d bad x5 u72 z)
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h426 d bad z u157
  have u73 : (¬ (w 18 = .A)) := fun z => h182 d bad x4 z u114
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 u76)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h345 d bad x7 u74 z)
  have u95 : (Compatible (w 2) (w 18)) := Classical.byContradiction (fun z => h105 d bad u9 u74 z)
  have u98 : (¬ (Compatible (w 3) (w 7))) := fun z => h402 d bad u87 x1 z u155 u157
  have u103 : (¬ (Compatible (w 3) (w 17))) := fun z => h415 d bad u95 z
  have u16 : (¬ (w 3 = .G)) := fun z => h120 d bad z x6 u98
  have u15 : (¬ (w 3 = .C)) := fun z => h139 d bad z u72 u103
  exact h4 d bad x3 x2 u15 u16

private theorem h715 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .G) → (¬ (w 18 = .C)) → (Compatible (w 10) (w 16)) → (¬ (w 18 = .G)) → (w 16 = .A) → (Compatible (w 11) (w 15)) → (w 15 = .C) → (w 8 = .U) → (w 7 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad x8 z)
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u88 : (Compatible (w 1) (w 15)) := Classical.byContradiction (fun z => h80 d bad x0 x6 z)
  have u86 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h72 d bad x0 x8 z)
  have u139 : (Compatible (w 9) (w 17)) := Classical.byContradiction (fun z => h284 d bad u40 u71 z)
  have u160 : (¬ (Compatible (w 16) (w 18))) := fun z => h404 d bad u88 z
  have u133 : (¬ (Compatible (w 8) (w 18))) := fun z => h401 d bad u86 z u139 x2 x5
  have u74 : (¬ (w 18 = .U)) := fun z => h365 d bad x4 z u160
  have u73 : (¬ (w 18 = .A)) := fun z => h258 d bad x7 z u133
  exact h19 d bad u73 u74 x1 x3

private theorem h716 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 3 = .U)) → (¬ (w 3 = .A)) → (w 1 = .C) → (w 5 = .U) → (w 15 = .C) → (w 8 = .U) → (w 7 = .C) → (w 14 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u10 : (¬ (w 2 = .U)) := fun z => h671 d bad z x3
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h495 d bad z x1 x0 u10)
  have u91 : (¬ (Compatible (w 2) (w 8))) := fun z => h714 d bad x2 z x0 x1 x3 x4 x6 x7
  exact h89 d bad u9 x5 u91

private theorem h717 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .U) → (¬ (w 2 = .G)) → (¬ (w 2 = .U)) → (w 16 = .A) → (w 15 = .C) → False := by
  intro x0 x1 x2 x3 x4
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u9 : (¬ (w 2 = .A)) := fun z => h85 d bad z x0 u90
  have u102 : (Compatible (w 3) (w 16)) := Classical.byContradiction (fun z => h134 d bad x0 x3 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 x2 z x1)
  have u108 : (¬ (Compatible (w 4) (w 15))) := fun z => h421 d bad u102 z
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h31 d bad u11 z)
  exact h160 d bad u20 x4 u108

private theorem h718 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .U) → (w 6 = .U) → (¬ (w 7 = .U)) → False := by
  intro x0 x1 x2
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h710 d bad z
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u29 : (¬ (w 7 = .A)) := fun z => h663 d bad z x1
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 x2 z u32)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad u31 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h231 d bad z u40 u126
  have u36 : (¬ (w 8 = .G)) := fun z => h211 d bad u31 z u121
  have u21 : (¬ (w 5 = .A)) := fun z => h645 d bad z x1
  have u61 : (¬ (w 15 = .A)) := fun z => h206 d bad x1 z u120
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h38 d bad x1 z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h286 d bad x0 z u140
  have u46 : (¬ (w 11 = .U)) := fun z => h306 d bad z u53 u145
  have u33 : (¬ (w 8 = .A)) := fun z => h713 d bad z x0 u31 x1
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  have u131 : (Compatible (w 8) (w 14)) := Classical.byContradiction (fun z => h250 d bad u34 u57 z)
  have u130 : (Compatible (w 8) (w 13)) := Classical.byContradiction (fun z => h246 d bad u34 u53 z)
  have u115 : (¬ (Compatible (w 6) (w 7))) := fun z => h428 d bad z u131
  have u125 : (¬ (Compatible (w 7) (w 15))) := fun z => h462 d bad z u131
  have u135 : (¬ (Compatible (w 9) (w 11))) := fun z => h469 d bad u130 z
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h543 d bad x1 u32 z x2 u61 u125 u115)
  have u47 : (¬ (w 11 = .C)) := fun z => h268 d bad u40 z u135
  have u24 : (¬ (w 5 = .G)) := fun z => h180 d bad z u63 u113
  have u68 : (¬ (w 16 = .G)) := fun z => h351 d bad u63 z u156
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h35 d bad z u68
  have u147 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h316 d bad u48 u63 z)
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h34 d bad u22 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h382 d bad z u22
  have u2 : (¬ (w 0 = .U)) := fun z => h384 d bad z u22
  have u76 : (¬ (w 18 = .G)) := fun z => h648 d bad z u22
  have u10 : (¬ (w 2 = .U)) := fun z => h671 d bad z u22
  have u143 : (Compatible (w 10) (w 16)) := Classical.byContradiction (fun z => h298 d bad x0 u65 z)
  have u75 : (¬ (w 18 = .C)) := fun z => h508 d bad z u2 u1
  have u8 : (¬ (w 1 = .G)) := fun z => h715 d bad z u75 u143 u76 u65 u147 u63 u34 u31
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h676 d bad z u8 u75 u76)
  have u12 : (¬ (w 2 = .G)) := fun z => h634 d bad z u7
  have u14 : (¬ (w 3 = .U)) := fun z => h717 d bad z u12 u10 u65 u63
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h716 d bad u14 z u7 u22 u63 u34 u31 u57)
  have u18 : (¬ (w 4 = .U)) := fun z => h109 d bad u13 z u96
  have u99 : (Compatible (w 3) (w 8)) := Classical.byContradiction (fun z => h121 d bad u13 u34 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h29 d bad z u18
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h31 d bad u11 z)
  have u92 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h95 d bad u11 u40 z)
  have u106 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h152 d bad u20 u31 z)
  exact h407 d bad u92 u99 u106 u143 u147

private theorem h719 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 15) (w 17)) → (Compatible (w 5) (w 12)) → (Compatible (w 6) (w 11)) → (w 5 = .U) → (w 14 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u1 : (¬ (w 0 = .A)) := fun z => h382 d bad z x3
  have u2 : (¬ (w 0 = .U)) := fun z => h384 d bad z x3
  have u75 : (¬ (w 18 = .C)) := fun z => h508 d bad z u2 u1
  have u76 : (¬ (w 18 = .G)) := fun z => h648 d bad z x3
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h426 d bad z x0
  have u155 : (¬ (Compatible (w 14) (w 18))) := fun z => h424 d bad x1 x2 z x0
  have u73 : (¬ (w 18 = .A)) := fun z => h182 d bad x3 z u114
  have u74 : (¬ (w 18 = .U)) := fun z => h345 d bad x4 z u155
  exact h19 d bad u73 u74 u75 u76

private theorem h720 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 3 = .A) → (¬ (w 2 = .C)) → (w 5 = .U) → (w 15 = .C) → False := by
  intro x0 x1 x2 x3
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u10 : (¬ (w 2 = .U)) := fun z => h671 d bad z x2
  have u18 : (¬ (w 4 = .U)) := fun z => h109 d bad x0 z u96
  have u97 : (Compatible (w 3) (w 5)) := Classical.byContradiction (fun z => h113 d bad x0 x2 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h29 d bad z u18
  have u93 : (¬ (Compatible (w 2) (w 15))) := fun z => h408 d bad z u97
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 x1 z)
  exact h100 d bad u12 x3 u93

private theorem h721 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 2 = .A)) → (¬ (w 3 = .A)) → (¬ (w 2 = .C)) → (Compatible (w 5) (w 12)) → (Compatible (w 6) (w 11)) → (¬ (w 2 = .U)) → (w 15 = .C) → (w 14 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad x0 x5 x2 z)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h495 d bad x0 x1 z x5)
  have u93 : (Compatible (w 2) (w 15)) := Classical.byContradiction (fun z => h100 d bad u12 x6 z)
  have u100 : (Compatible (w 3) (w 14)) := Classical.byContradiction (fun z => h126 d bad u14 x7 z)
  exact h409 d bad u93 u100 x3 x4

private theorem h722 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .C) → (w 10 = .G) → (w 6 = .U) → False := by
  intro x0 x1 x2
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad x1 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h320 d bad z u55 u148
  have u48 : (¬ (w 11 = .G)) := fun z => h308 d bad z u55 u145
  have u51 : (¬ (w 12 = .C)) := fun z => h292 d bad x1 z u141
  have u47 : (¬ (w 11 = .C)) := fun z => h288 d bad x1 z u140
  have u21 : (¬ (w 5 = .A)) := fun z => h645 d bad z x2
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h38 d bad x2 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h180 d bad z x0 u113
  have u68 : (¬ (w 16 = .G)) := fun z => h351 d bad x0 z u156
  have u142 : (Compatible (w 10) (w 15)) := Classical.byContradiction (fun z => h296 d bad x1 x0 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h35 d bad z u68
  have u146 : (¬ (Compatible (w 11) (w 14))) := fun z => h475 d bad u142 z
  have u149 : (¬ (Compatible (w 12) (w 14))) := fun z => h476 d bad u142 z
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h6 d bad u21 z u23 u24)
  have u46 : (¬ (w 11 = .U)) := fun z => h310 d bad z u57 u146
  have u50 : (¬ (w 12 = .U)) := fun z => h322 d bad z u57 u149
  have u65 : (w 16 = .A) := Classical.byContradiction (fun z => h34 d bad u22 z)
  have u1 : (¬ (w 0 = .A)) := fun z => h382 d bad z u22
  have u2 : (¬ (w 0 = .U)) := fun z => h384 d bad z u22
  have u76 : (¬ (w 18 = .G)) := fun z => h648 d bad z u22
  have u10 : (¬ (w 2 = .U)) := fun z => h671 d bad z u22
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u75 : (¬ (w 18 = .C)) := fun z => h508 d bad z u2 u1
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h198 d bad x2 u45 z)
  have u112 : (Compatible (w 5) (w 12)) := Classical.byContradiction (fun z => h174 d bad u22 u49 z)
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h719 d bad z u112 u118 u22 u57
  have u72 : (¬ (w 17 = .G)) := fun z => h355 d bad x0 z u157
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h676 d bad u7 z u75 u76)
  have u88 : (Compatible (w 1) (w 15)) := Classical.byContradiction (fun z => h80 d bad u8 x0 z)
  have u11 : (¬ (w 2 = .C)) := fun z => h673 d bad z u8
  have u160 : (¬ (Compatible (w 16) (w 18))) := fun z => h404 d bad u88 z
  have u74 : (¬ (w 18 = .U)) := fun z => h365 d bad u65 z u160
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 u75 u76)
  have u13 : (¬ (w 3 = .A)) := fun z => h720 d bad z u11 u22 x0
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h721 d bad z u13 u11 u112 u118 u10 x0 u57)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h29 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h85 d bad u9 z u90
  have u107 : (Compatible (w 4) (w 14)) := Classical.byContradiction (fun z => h154 d bad u18 u57 z)
  have u110 : (Compatible (w 4) (w 18)) := Classical.byContradiction (fun z => h166 d bad u18 u73 z)
  have u101 : (¬ (Compatible (w 3) (w 15))) := fun z => h419 d bad z u107 u112 u118
  have u84 : (¬ (Compatible (w 1) (w 3))) := fun z => h396 d bad z u110
  have u16 : (¬ (w 3 = .G)) := fun z => h132 d bad z x0 u101
  have u15 : (¬ (w 3 = .C)) := fun z => h64 d bad u8 z u84
  exact h4 d bad u13 u14 u15 u16

private theorem h723 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .U) → (¬ (w 7 = .U)) → False := by
  intro x0 x1
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h710 d bad z
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h38 d bad x0 z)
  have u61 : (¬ (w 15 = .A)) := fun z => h206 d bad x0 z u120
  have u29 : (¬ (w 7 = .A)) := fun z => h663 d bad z x0
  have u41 : (¬ (w 10 = .A)) := fun z => h668 d bad z x0 u57
  have u62 : (¬ (w 15 = .U)) := fun z => h337 d bad u57 z u153
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 x1 z u32)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad u31 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h211 d bad u31 z u121
  have u35 : (¬ (w 8 = .C)) := fun z => h231 d bad z u40 u126
  have u42 : (¬ (w 10 = .U)) := fun z => h718 d bad z x0 x1
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad u41 u42 u43 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad u44 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h288 d bad u44 z u140
  have u51 : (¬ (w 12 = .C)) := fun z => h292 d bad u44 z u141
  have u48 : (¬ (w 11 = .G)) := fun z => h308 d bad z u55 u145
  have u52 : (¬ (w 12 = .G)) := fun z => h320 d bad z u55 u148
  have u63 : (¬ (w 15 = .C)) := fun z => h722 d bad z u44 x0
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d bad u61 u62 u63 z)
  have u125 : (Compatible (w 7) (w 15)) := Classical.byContradiction (fun z => h227 d bad u31 u64 z)
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h335 d bad u55 u64 z)
  have u131 : (¬ (Compatible (w 8) (w 14))) := fun z => h462 d bad u125 z
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h444 d bad z u152
  have u119 : (¬ (Compatible (w 6) (w 12))) := fun z => h446 d bad z u152
  have u34 : (¬ (w 8 = .U)) := fun z => h250 d bad z u57 u131
  have u45 : (¬ (w 11 = .A)) := fun z => h198 d bad x0 z u118
  have u49 : (¬ (w 12 = .A)) := fun z => h202 d bad x0 z u119
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u128 : (Compatible (w 8) (w 11)) := Classical.byContradiction (fun z => h237 d bad u33 u46 z)
  have u149 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h322 d bad u50 u57 z)
  exact h461 d bad u125 u128 u149

private theorem h725 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .C) → (¬ (w 12 = .A)) → (Compatible (w 6) (w 8)) → (¬ (w 10 = .U)) → (w 15 = .G) → (w 9 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u144 : (¬ (Compatible (w 11) (w 12))) := fun z => h478 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u44 : (¬ (w 10 = .G)) := fun z => h288 d bad z x0 u140
  have u52 : (¬ (w 12 = .G)) := fun z => h303 d bad x0 z u144
  have u135 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h268 d bad x5 x0 z)
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z x3 u43 u44)
  have u150 : (¬ (Compatible (w 12) (w 15))) := fun z => h432 d bad x2 u135 z
  have u50 : (¬ (w 12 = .U)) := fun z => h289 d bad u41 z u141
  have u51 : (¬ (w 12 = .C)) := fun z => h327 d bad z x4 u150
  exact h13 d bad x1 u50 u51 u52

private theorem h726 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .G) → (w 8 = .U) → (¬ (w 10 = .U)) → (w 7 = .C) → False := by
  intro x0 x1 x2 x3
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u55 : (¬ (w 13 = .C)) := fun z => h308 d bad x0 z u145
  have u122 : (Compatible (w 7) (w 11)) := Classical.byContradiction (fun z => h215 d bad x3 x0 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h48 d bad z u55
  have u127 : (¬ (Compatible (w 8) (w 10))) := fun z => h449 d bad u122 z
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z x2 u43 u44)
  exact h234 d bad x1 u41 u127

private theorem h727 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .U) → (w 15 = .G) → (w 6 = .A) → False := by
  intro x0 x1 x2
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u42 : (¬ (w 10 = .U)) := fun z => h679 d bad x2 z
  have u41 : (¬ (w 10 = .A)) := fun z => h285 d bad z x0 u140
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h197 d bad x2 x0 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad u41 u42 u43 z)
  have u152 : (¬ (Compatible (w 13) (w 15))) := fun z => h444 d bad u118 z
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad u44 z)
  exact h335 d bad u55 x1 u152

private theorem h728 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .C) → (Compatible (w 6) (w 8)) → (¬ (w 10 = .U)) → (w 14 = .U) → (w 15 = .G) → (w 9 = .G) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u147 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h315 d bad x0 x4 z)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h725 d bad x0 z x1 x2 x4 x5)
  have u149 : (¬ (Compatible (w 12) (w 14))) := fun z => h480 d bad u147 z
  exact h321 d bad u49 x3 u149

private theorem h729 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .C) → (Compatible (w 7) (w 15)) → (¬ (w 15 = .A)) → (¬ (w 15 = .C)) → (¬ (w 6 = .U)) → False := by
  intro x0 x1 x2 x3 x4
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u144 : (¬ (Compatible (w 11) (w 12))) := fun z => h478 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u137 : (¬ (Compatible (w 9) (w 14))) := fun z => h463 d bad x1 z
  have u131 : (¬ (Compatible (w 8) (w 14))) := fun z => h462 d bad x1 z
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h211 d bad x0 z u121
  have u35 : (¬ (w 8 = .C)) := fun z => h231 d bad z u40 u126
  have u59 : (¬ (w 14 = .C)) := fun z => h276 d bad u40 z u137
  have u28 : (¬ (w 6 = .G)) := fun z => h40 d bad z u59
  have u62 : (¬ (w 15 = .U)) := fun z => h560 d bad z u27 u28
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z x4 u27 u28)
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d bad x2 u62 x3 z)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad u25 z)
  have u42 : (¬ (w 10 = .U)) := fun z => h679 d bad u25 z
  have u33 : (¬ (w 8 = .A)) := fun z => h249 d bad z u58 u131
  have u34 : (w 8 = .U) := Classical.byContradiction (fun z => h9 d bad u33 z u35 u36)
  have u116 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h189 d bad u25 u34 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h726 d bad z u34 u42 x0
  have u46 : (¬ (w 11 = .U)) := fun z => h727 d bad z u64 u25
  have u47 : (¬ (w 11 = .C)) := fun z => h728 d bad z u116 u42 u58 u64 u40
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u50 : (¬ (w 12 = .U)) := fun z => h301 d bad u45 z u144
  have u54 : (¬ (w 13 = .U)) := fun z => h305 d bad u45 z u145
  have u128 : (Compatible (w 8) (w 11)) := Classical.byContradiction (fun z => h238 d bad u34 u45 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h45 d bad z u54
  have u123 : (¬ (Compatible (w 7) (w 12))) := fun z => h452 d bad z u128
  have u149 : (¬ (Compatible (w 12) (w 14))) := fun z => h461 d bad x1 u128 z
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad u41 u42 u43 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h219 d bad x0 z u123
  have u49 : (¬ (w 12 = .A)) := fun z => h321 d bad z u58 u149
  have u51 : (¬ (w 12 = .C)) := fun z => h292 d bad u44 z u141
  exact h13 d bad u49 u50 u51 u52

private theorem h730 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .A) → (w 15 = .G) → (¬ (w 10 = .U)) → (w 14 = .U) → (w 7 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u144 : (¬ (Compatible (w 11) (w 12))) := fun z => h478 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad x4 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h229 d bad z u38 u126
  have u34 : (¬ (w 8 = .U)) := fun z => h209 d bad x4 z u121
  have u50 : (¬ (w 12 = .U)) := fun z => h301 d bad x0 z u144
  have u54 : (¬ (w 13 = .U)) := fun z => h305 d bad x0 z u145
  have u135 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h266 d bad u38 x0 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h45 d bad z u54
  have u130 : (¬ (Compatible (w 8) (w 13))) := fun z => h469 d bad z u135
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad u41 x2 u43 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad u44 z)
  have u51 : (¬ (w 12 = .C)) := fun z => h292 d bad u44 z u141
  have u36 : (¬ (w 8 = .G)) := fun z => h248 d bad z u55 u130
  have u52 : (¬ (w 12 = .G)) := fun z => h320 d bad z u55 u148
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d bad u33 u34 z u36)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u132 : (Compatible (w 8) (w 15)) := Classical.byContradiction (fun z => h255 d bad u35 x1 z)
  have u149 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h321 d bad u49 x3 z)
  exact h471 d bad u132 u135 u149

private theorem h732 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (w 7 = .A) → False := by
  intro x0 x1
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad x1 z)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u134 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h262 d bad u38 x0 z)
  have u124 : (Compatible (w 7) (w 13)) := Classical.byContradiction (fun z => h221 d bad x1 u54 z)
  exact h458 d bad u124 u134

private theorem h733 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .A) → (w 7 = .A) → (¬ (w 15 = .A)) → (¬ (w 15 = .C)) → False := by
  intro x0 x1 x2 x3
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u41 : (¬ (w 10 = .A)) := fun z => h732 d bad z x1
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad x0 z)
  have u62 : (¬ (w 15 = .U)) := fun z => h205 d bad x0 z u120
  have u42 : (¬ (w 10 = .U)) := fun z => h679 d bad x0 z
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d bad x2 u62 x3 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h727 d bad z u64 x0
  have u45 : (¬ (w 11 = .A)) := fun z => h730 d bad z u64 u42 u58 x1
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad u41 u42 u43 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad u44 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h288 d bad u44 z u140
  have u48 : (¬ (w 11 = .G)) := fun z => h308 d bad z u55 u145
  exact h12 d bad u45 u46 u47 u48

private theorem h734 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .G) → (Compatible (w 6) (w 8)) → (w 15 = .U) → (w 8 = .C) → (w 7 = .A) → False := by
  intro x0 x1 x2 x3 x4
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad x4 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h288 d bad x0 z u140
  have u51 : (¬ (w 12 = .C)) := fun z => h292 d bad x0 z u141
  have u127 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h235 d bad x3 x0 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h308 d bad z u55 u145
  have u52 : (¬ (w 12 = .G)) := fun z => h320 d bad z u55 u148
  have u122 : (¬ (Compatible (w 7) (w 11))) := fun z => h449 d bad z u127
  have u123 : (¬ (Compatible (w 7) (w 12))) := fun z => h451 d bad z u127
  have u46 : (¬ (w 11 = .U)) := fun z => h213 d bad x4 z u122
  have u50 : (¬ (w 12 = .U)) := fun z => h217 d bad x4 z u123
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u49 : (w 12 = .A) := Classical.byContradiction (fun z => h13 d bad z u50 u51 u52)
  have u135 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h266 d bad u38 u45 z)
  have u150 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h325 d bad u49 x2 z)
  exact h432 d bad x1 u135 u150

private theorem h735 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 7) (w 15)) → (¬ (w 15 = .A)) → (¬ (w 15 = .C)) → (¬ (w 7 = .U)) → False := by
  intro x0 x1 x2 x3
  have u32 : (¬ (w 7 = .G)) := fun z => h710 d bad z
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h723 d bad z x3
  have u131 : (¬ (Compatible (w 8) (w 14))) := fun z => h462 d bad x0 z
  have u31 : (¬ (w 7 = .C)) := fun z => h729 d bad z x0 x1 x2 u26
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z x3 u31 u32)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad u29 z)
  have u34 : (¬ (w 8 = .U)) := fun z => h209 d bad u29 z u121
  have u33 : (¬ (w 8 = .A)) := fun z => h229 d bad z u38 u126
  have u41 : (¬ (w 10 = .A)) := fun z => h732 d bad z u29
  have u25 : (¬ (w 6 = .A)) := fun z => h733 d bad z u29 x1 x2
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 u27 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h252 d bad z u59 u131
  have u64 : (¬ (w 15 = .G)) := fun z => h339 d bad u59 z u153
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d bad u33 u34 z u36)
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad x1 z x2 u64)
  have u116 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h192 d bad u28 u35 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h734 d bad z u116 u62 u35 u29
  have u42 : (w 10 = .U) := Classical.byContradiction (fun z => h11 d bad u41 z u43 u44)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad u42 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h286 d bad u42 z u140
  have u49 : (¬ (w 12 = .A)) := fun z => h290 d bad u42 z u141
  have u46 : (¬ (w 11 = .U)) := fun z => h306 d bad z u53 u145
  have u50 : (¬ (w 12 = .U)) := fun z => h318 d bad z u53 u148
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h333 d bad u53 u62 z)
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h444 d bad z u152
  have u119 : (¬ (Compatible (w 6) (w 12))) := fun z => h446 d bad z u152
  have u47 : (¬ (w 11 = .C)) := fun z => h200 d bad u28 z u118
  have u51 : (¬ (w 12 = .C)) := fun z => h204 d bad u28 z u119
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u128 : (Compatible (w 8) (w 11)) := Classical.byContradiction (fun z => h239 d bad u35 u48 z)
  have u149 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h324 d bad u52 u59 z)
  exact h461 d bad x0 u128 u149

private theorem h736 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .G) → (¬ (w 15 = .A)) → (¬ (w 15 = .C)) → (¬ (w 7 = .U)) → False := by
  intro x0 x1 x2 x3
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h710 d bad z
  have u125 : (¬ (Compatible (w 7) (w 15))) := fun z => h735 d bad z x1 x2 x3
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad x0 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h339 d bad u59 z u153
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad x1 z x2 u64)
  have u29 : (¬ (w 7 = .A)) := fun z => h225 d bad z u62 u125
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h8 d bad u29 x3 z u32)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad u31 z)
  have u115 : (Compatible (w 6) (w 7)) := Classical.byContradiction (fun z => h188 d bad x0 u31 z)
  have u137 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h276 d bad u40 u59 z)
  exact h430 d bad u115 u137

private theorem h737 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 15 = .A)) → (¬ (w 15 = .C)) → (¬ (w 7 = .U)) → False := by
  intro x0 x1 x2
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h710 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h723 d bad z x2
  have u125 : (¬ (Compatible (w 7) (w 15))) := fun z => h735 d bad z x0 x1 x2
  have u28 : (¬ (w 6 = .G)) := fun z => h736 d bad z x0 x1 x2
  have u62 : (¬ (w 15 = .U)) := fun z => h560 d bad z u27 u28
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d bad x0 u62 x1 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h733 d bad u25 z x0 x1
  have u31 : (¬ (w 7 = .C)) := fun z => h227 d bad z u64 u125
  exact h8 d bad u29 x2 u31 u32

private theorem h738 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .G) → (Compatible (w 3) (w 7)) → (Compatible (w 2) (w 8)) → (w 9 = .U) → (¬ (w 1 = .G)) → (w 16 = .C) → (w 14 = .C) → (w 15 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h83 d bad z x0 u89
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h347 d bad x6 x0 z)
  have u160 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h367 d bad x5 x0 z)
  have u88 : (¬ (Compatible (w 1) (w 15))) := fun z => h404 d bad z u160
  have u6 : (¬ (w 1 = .U)) := fun z => h78 d bad z x7 u88
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 x4)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h25 d bad u5 z)
  have u87 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h73 d bad u5 x3 z)
  have u157 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h353 d bad x7 u70 z)
  exact h402 d bad u87 x2 x1 u155 u157

private theorem h739 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 2 = .U)) → (¬ (w 2 = .A)) → (¬ (w 3 = .A)) → (Compatible (w 11) (w 15)) → (Compatible (w 10) (w 16)) → (w 8 = .G) → (w 7 = .A) → (¬ (w 1 = .G)) → (¬ (w 2 = .G)) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (w 16 = .C) → (w 14 = .C) → (w 15 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad x6 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad x1 x0 z x8)
  have u14 : (w 3 = .U) := Classical.byContradiction (fun z => h495 d bad x1 x2 z x0)
  have u91 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h91 d bad u11 x5 z)
  have u98 : (Compatible (w 3) (w 7)) := Classical.byContradiction (fun z => h118 d bad u14 x6 z)
  have u76 : (¬ (w 18 = .G)) := fun z => h738 d bad z u98 u91 u38 x7 x11 x12 x13
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h573 d bad u76 z x9 x10)
  have u72 : (¬ (w 17 = .G)) := fun z => h372 d bad z u75 u161
  have u133 : (Compatible (w 8) (w 18)) := Classical.byContradiction (fun z => h260 d bad x5 u75 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h704 d bad u14 z u75 x8
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 x7)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h26 d bad u6 z)
  have u86 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h70 d bad u6 x6 z)
  have u139 : (Compatible (w 9) (w 17)) := Classical.byContradiction (fun z => h282 d bad u38 u69 z)
  exact h401 d bad u86 u133 u139 x4 x3

private theorem h740 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .C) → (¬ (w 1 = .A)) → (Compatible (w 11) (w 15)) → (Compatible (w 10) (w 16)) → (w 8 = .G) → (w 7 = .A) → (¬ (w 1 = .G)) → False := by
  intro x0 x1 x2 x3 x4 x5 x6
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad x5 z)
  have u72 : (¬ (w 17 = .G)) := fun z => h372 d bad z x0 u161
  have u133 : (Compatible (w 8) (w 18)) := Classical.byContradiction (fun z => h260 d bad x4 x0 z)
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad x1 z u7 x6)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h26 d bad u6 z)
  have u86 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h70 d bad u6 x5 z)
  have u139 : (Compatible (w 9) (w 17)) := Classical.byContradiction (fun z => h282 d bad u38 u69 z)
  exact h401 d bad u86 u133 u139 x3 x2

private theorem h741 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 1 = .A)) → (Compatible (w 11) (w 15)) → (Compatible (w 10) (w 16)) → (w 8 = .G) → (w 7 = .A) → (¬ (w 1 = .G)) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (w 16 = .C) → (w 15 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u75 : (¬ (w 18 = .C)) := fun z => h740 d bad z x0 x1 x2 x3 x4 x5
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h573 d bad z u75 x6 x7)
  have u7 : (¬ (w 1 = .C)) := fun z => h83 d bad z u76 u89
  have u160 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h367 d bad x8 u76 z)
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad x0 z u7 x5)
  have u88 : (¬ (Compatible (w 1) (w 15))) := fun z => h404 d bad z u160
  exact h78 d bad u6 x9 u88

private theorem h742 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 3 = .A)) → (Compatible (w 11) (w 15)) → (Compatible (w 10) (w 16)) → (w 8 = .G) → (w 7 = .A) → (¬ (w 1 = .G)) → (¬ (w 2 = .G)) → (¬ (w 0 = .G)) → (¬ (w 0 = .C)) → (w 16 = .C) → (w 14 = .C) → (w 15 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h741 d bad z x1 x2 x3 x4 x5 x7 x8 x9 x11)
  have u10 : (¬ (w 2 = .U)) := fun z => h601 d bad u5 z
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad x4 z)
  have u9 : (w 2 = .A) := Classical.byContradiction (fun z => h739 d bad u10 z x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11)
  have u18 : (w 4 = .U) := Classical.byContradiction (fun z => h29 d bad u9 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h85 d bad u9 z u90
  have u92 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h93 d bad u9 u38 z)
  have u108 : (Compatible (w 4) (w 15)) := Classical.byContradiction (fun z => h158 d bad u18 x11 z)
  have u106 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h150 d bad u18 x4 z)
  have u102 : (¬ (Compatible (w 3) (w 16))) := fun z => h421 d bad z u108
  have u99 : (¬ (Compatible (w 3) (w 8))) := fun z => h407 d bad u92 z u106 x2 x1
  have u16 : (¬ (w 3 = .G)) := fun z => h136 d bad z x9 u102
  have u15 : (¬ (w 3 = .C)) := fun z => h123 d bad z x3 u99
  exact h4 d bad x0 u14 u15 u16

private theorem h743 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 10 = .U)) → (¬ (w 7 = .C)) → (w 15 = .A) → (¬ (w 7 = .U)) → False := by
  intro x0 x1 x2 x3
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h710 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u144 : (¬ (Compatible (w 11) (w 12))) := fun z => h478 d bad z
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z x3 x1 u32)
  have u38 : (w 9 = .U) := Classical.byContradiction (fun z => h41 d bad u29 z)
  have u33 : (¬ (w 8 = .A)) := fun z => h229 d bad z u38 u126
  have u34 : (¬ (w 8 = .U)) := fun z => h209 d bad u29 z u121
  have u26 : (¬ (w 6 = .U)) := fun z => h723 d bad z x3
  have u58 : (¬ (w 14 = .U)) := fun z => h338 d bad z x2 u153
  have u25 : (¬ (w 6 = .A)) := fun z => h37 d bad z u58
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 u27 z)
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h278 d bad u38 x2 z)
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h434 d bad z u138
  have u35 : (¬ (w 8 = .C)) := fun z => h192 d bad u28 z u116
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d bad u33 u34 u35 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h732 d bad z u29
  have u66 : (¬ (w 16 = .U)) := fun z => h349 d bad x2 z u156
  have u21 : (¬ (w 5 = .A)) := fun z => h33 d bad z u66
  have u22 : (¬ (w 5 = .U)) := fun z => h178 d bad z x2 u113
  have u23 : (¬ (w 5 = .C)) := fun z => h681 d bad z u28
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 u23 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h687 d bad z u24
  have u12 : (¬ (w 2 = .G)) := fun z => h684 d bad z u24
  have u4 : (¬ (w 0 = .G)) := fun z => h388 d bad z u24
  have u3 : (¬ (w 0 = .C)) := fun z => h386 d bad z u24
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h36 d bad u24 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad u41 x0 u43 z)
  have u136 : (¬ (Compatible (w 9) (w 12))) := fun z => h532 d bad u36 x0 x3 u43 x1 z
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad u44 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h288 d bad u44 z u140
  have u51 : (¬ (w 12 = .C)) := fun z => h292 d bad u44 z u141
  have u143 : (Compatible (w 10) (w 16)) := Classical.byContradiction (fun z => h300 d bad u44 u67 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h270 d bad u38 z u136
  have u48 : (¬ (w 11 = .G)) := fun z => h308 d bad z u55 u145
  have u52 : (¬ (w 12 = .G)) := fun z => h320 d bad z u55 u148
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u45 : (¬ (w 11 = .A)) := fun z => h301 d bad z u50 u144
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u147 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h314 d bad u46 x2 z)
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h741 d bad z u147 u143 u36 u29 u8 u4 u3 u67 x2)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h25 d bad u5 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h601 d bad u5 z
  have u157 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h353 d bad x2 u70 z)
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h426 d bad z u157
  have u75 : (¬ (w 18 = .C)) := fun z => h184 d bad u24 z u114
  have u76 : (w 18 = .G) := Classical.byContradiction (fun z => h573 d bad z u75 u4 u3)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h742 d bad z u147 u143 u36 u29 u8 u12 u4 u3 u67 u59 x2)
  have u103 : (Compatible (w 3) (w 17)) := Classical.byContradiction (fun z => h137 d bad u13 u70 z)
  have u18 : (¬ (w 4 = .U)) := fun z => h109 d bad u13 z u96
  have u95 : (¬ (Compatible (w 2) (w 18))) := fun z => h415 d bad z u103
  have u9 : (¬ (w 2 = .A)) := fun z => h29 d bad z u18
  have u11 : (¬ (w 2 = .C)) := fun z => h107 d bad z u76 u95
  exact h3 d bad u9 u10 u11 u12

private theorem h744 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .C) → (Compatible (w 6) (w 11)) → (w 5 = .G) → (¬ (w 1 = .G)) → (w 14 = .C) → (w 15 = .A) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h686 d bad x3 z x2 x1 x0 x5 x4)
  have u112 : (Compatible (w 5) (w 12)) := Classical.byContradiction (fun z => h176 d bad x2 x0 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h577 d bad z u6
  have u10 : (w 2 = .U) := Classical.byContradiction (fun z => h685 d bad u9 z x2 x1 x0 x5 x4)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h30 d bad u10 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h86 d bad u10 z u90
  have u93 : (Compatible (w 2) (w 15)) := Classical.byContradiction (fun z => h98 d bad u10 x5 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h110 d bad z u17 u96
  have u97 : (¬ (Compatible (w 3) (w 5))) := fun z => h408 d bad u93 z
  have u100 : (¬ (Compatible (w 3) (w 14))) := fun z => h409 d bad u93 z u112 x1
  have u15 : (¬ (w 3 = .C)) := fun z => h115 d bad z x2 u97
  have u16 : (¬ (w 3 = .G)) := fun z => h128 d bad z x4 u100
  exact h4 d bad u13 u14 u15 u16

private theorem h745 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .U) → (w 6 = .G) → (w 15 = .A) → False := by
  intro x0 x1 x2
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u144 : (¬ (Compatible (w 11) (w 12))) := fun z => h478 d bad z
  have u66 : (¬ (w 16 = .U)) := fun z => h349 d bad x2 z u156
  have u21 : (¬ (w 5 = .A)) := fun z => h33 d bad z u66
  have u22 : (¬ (w 5 = .U)) := fun z => h178 d bad z x2 u113
  have u23 : (¬ (w 5 = .C)) := fun z => h681 d bad z x1
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h6 d bad u21 u22 u23 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h687 d bad z u24
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad x1 z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u49 : (¬ (w 12 = .A)) := fun z => h290 d bad x0 z u141
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h698 d bad x0 z x2 u59)
  have u50 : (¬ (w 12 = .U)) := fun z => h318 d bad z u53 u148
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h200 d bad x1 u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h303 d bad u47 z u144
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  exact h744 d bad u51 u118 u24 u8 u59 x2

private theorem h746 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .A) → (¬ (w 7 = .U)) → False := by
  intro x0 x1
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h723 d bad z x1
  have u58 : (¬ (w 14 = .U)) := fun z => h338 d bad z x0 u153
  have u25 : (¬ (w 6 = .A)) := fun z => h37 d bad z u58
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 u27 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  have u42 : (¬ (w 10 = .U)) := fun z => h745 d bad z u28 x0
  have u31 : (w 7 = .C) := Classical.byContradiction (fun z => h743 d bad u42 z x0 x1)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad u31 z)
  have u115 : (Compatible (w 6) (w 7)) := Classical.byContradiction (fun z => h188 d bad u28 u31 z)
  have u137 : (Compatible (w 9) (w 14)) := Classical.byContradiction (fun z => h276 d bad u40 u59 z)
  exact h430 d bad u115 u137

private theorem h747 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .C) → (¬ (w 8 = .U)) → (w 7 = .C) → (¬ (w 10 = .U)) → False := by
  intro x0 x1 x2 x3
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u36 : (¬ (w 8 = .G)) := fun z => h211 d bad x2 z u121
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad x2 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h292 d bad z x0 u141
  have u136 : (Compatible (w 9) (w 12)) := Classical.byContradiction (fun z => h272 d bad u40 x0 z)
  exact h523 d bad x2 u44 u36 x3 x1 u136

private theorem h749 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 15) (w 17)) → (Compatible (w 5) (w 12)) → (Compatible (w 6) (w 11)) → (¬ (w 7 = .U)) → False := by
  intro x0 x1 x2 x3
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u61 : (¬ (w 15 = .A)) := fun z => h746 d bad z x3
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h737 d bad u61 z x3)
  have u24 : (¬ (w 5 = .G)) := fun z => h180 d bad z u63 u113
  have u26 : (¬ (w 6 = .U)) := fun z => h723 d bad z x3
  have u28 : (¬ (w 6 = .G)) := fun z => h208 d bad z u63 u120
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u22 : (¬ (w 5 = .U)) := fun z => h631 d bad z u25
  have u68 : (¬ (w 16 = .G)) := fun z => h351 d bad u63 z u156
  have u23 : (¬ (w 5 = .C)) := fun z => h35 d bad z u68
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u1 : (¬ (w 0 = .A)) := fun z => h381 d bad z u21
  have u2 : (¬ (w 0 = .U)) := fun z => h383 d bad z u21
  have u75 : (¬ (w 18 = .C)) := fun z => h508 d bad z u2 u1
  have u76 : (¬ (w 18 = .G)) := fun z => h640 d bad z u21
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad u25 z)
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h426 d bad z x0
  have u74 : (¬ (w 18 = .U)) := fun z => h181 d bad u21 z u114
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 u75 u76)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h346 d bad u58 u73 z)
  exact h424 d bad x1 x2 u155 x0

private theorem h750 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .U) → (Compatible (w 5) (w 12)) → (Compatible (w 6) (w 11)) → (¬ (w 7 = .U)) → False := by
  intro x0 x1 x2 x3
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u61 : (¬ (w 15 = .A)) := fun z => h746 d bad z x3
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h737 d bad u61 z x3)
  have u24 : (¬ (w 5 = .G)) := fun z => h180 d bad z u63 u113
  have u26 : (¬ (w 6 = .U)) := fun z => h723 d bad z x3
  have u28 : (¬ (w 6 = .G)) := fun z => h208 d bad z u63 u120
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u22 : (¬ (w 5 = .U)) := fun z => h631 d bad z u25
  have u68 : (¬ (w 16 = .G)) := fun z => h351 d bad u63 z u156
  have u23 : (¬ (w 5 = .C)) := fun z => h35 d bad z u68
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u1 : (¬ (w 0 = .A)) := fun z => h381 d bad z u21
  have u2 : (¬ (w 0 = .U)) := fun z => h383 d bad z u21
  have u75 : (¬ (w 18 = .C)) := fun z => h508 d bad z u2 u1
  have u76 : (¬ (w 18 = .G)) := fun z => h640 d bad z u21
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h33 d bad u21 z)
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h749 d bad z x1 x2 x3
  have u72 : (¬ (w 17 = .G)) := fun z => h355 d bad u63 z u157
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h676 d bad u7 z u75 u76)
  have u88 : (Compatible (w 1) (w 15)) := Classical.byContradiction (fun z => h80 d bad u8 u63 z)
  have u160 : (¬ (Compatible (w 16) (w 18))) := fun z => h404 d bad u88 z
  have u73 : (¬ (w 18 = .A)) := fun z => h366 d bad u66 z u160
  have u74 : (w 18 = .U) := Classical.byContradiction (fun z => h19 d bad u73 z u75 u76)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad u25 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h86 d bad x0 z u90
  have u14 : (¬ (w 3 = .U)) := fun z => h110 d bad z u17 u96
  have u107 : (Compatible (w 4) (w 14)) := Classical.byContradiction (fun z => h153 d bad u17 u58 z)
  have u110 : (Compatible (w 4) (w 18)) := Classical.byContradiction (fun z => h165 d bad u17 u74 z)
  have u101 : (¬ (Compatible (w 3) (w 15))) := fun z => h419 d bad z u107 x1 x2
  have u84 : (¬ (Compatible (w 1) (w 3))) := fun z => h396 d bad z u110
  have u16 : (¬ (w 3 = .G)) := fun z => h132 d bad z u63 u101
  have u15 : (¬ (w 3 = .C)) := fun z => h64 d bad u8 z u84
  exact h4 d bad u13 u14 u15 u16

private theorem h753 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .G) → (w 10 = .A) → (w 7 = .C) → (¬ (w 7 = .U)) → False := by
  intro x0 x1 x2 x3
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u144 : (¬ (Compatible (w 11) (w 12))) := fun z => h478 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u61 : (¬ (w 15 = .A)) := fun z => h746 d bad z x3
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h737 d bad u61 z x3)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad x1 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h305 d bad z u54 u145
  have u46 : (¬ (w 11 = .U)) := fun z => h285 d bad x1 z u140
  have u26 : (¬ (w 6 = .U)) := fun z => h723 d bad z x3
  have u28 : (¬ (w 6 = .G)) := fun z => h208 d bad z u63 u120
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u42 : (¬ (w 10 = .U)) := fun z => h679 d bad u25 z
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad x2 z)
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h280 d bad u40 u63 z)
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h434 d bad z u138
  have u34 : (¬ (w 8 = .U)) := fun z => h189 d bad u25 z u116
  have u51 : (¬ (w 12 = .C)) := fun z => h747 d bad z u34 x2 u42
  have u49 : (¬ (w 12 = .A)) := fun z => h317 d bad z u54 u148
  have u50 : (¬ (w 12 = .U)) := fun z => h289 d bad x1 z u141
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h303 d bad z u52 u144
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u147 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h316 d bad u48 u63 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h180 d bad z u63 u113
  have u22 : (¬ (w 5 = .U)) := fun z => h631 d bad z u25
  have u68 : (¬ (w 16 = .G)) := fun z => h351 d bad u63 z u156
  have u23 : (¬ (w 5 = .C)) := fun z => h35 d bad z u68
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h33 d bad u21 z)
  have u143 : (Compatible (w 10) (w 16)) := Classical.byContradiction (fun z => h297 d bad x1 u66 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h211 d bad x2 z u121
  have u35 : (¬ (w 8 = .C)) := fun z => h231 d bad z u40 u126
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u1 : (¬ (w 0 = .A)) := fun z => h381 d bad z u21
  have u2 : (¬ (w 0 = .U)) := fun z => h383 d bad z u21
  have u75 : (¬ (w 18 = .C)) := fun z => h508 d bad z u2 u1
  have u76 : (¬ (w 18 = .G)) := fun z => h640 d bad z u21
  have u71 : (w 17 = .C) := Classical.byContradiction (fun z => h28 d bad x0 z)
  have u88 : (Compatible (w 1) (w 15)) := Classical.byContradiction (fun z => h80 d bad x0 u63 z)
  have u86 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h72 d bad x0 x2 z)
  have u139 : (Compatible (w 9) (w 17)) := Classical.byContradiction (fun z => h284 d bad u40 u71 z)
  have u160 : (¬ (Compatible (w 16) (w 18))) := fun z => h404 d bad u88 z
  have u133 : (¬ (Compatible (w 8) (w 18))) := fun z => h401 d bad u86 z u139 u143 u147
  have u73 : (¬ (w 18 = .A)) := fun z => h366 d bad u66 z u160
  have u74 : (¬ (w 18 = .U)) := fun z => h257 d bad u33 z u133
  exact h19 d bad u73 u74 u75 u76

private theorem h755 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .U) → (w 1 = .C) → (w 7 = .C) → (¬ (w 7 = .U)) → False := by
  intro x0 x1 x2 x3
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h723 d bad z x3
  have u61 : (¬ (w 15 = .A)) := fun z => h746 d bad z x3
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h737 d bad u61 z x3)
  have u28 : (¬ (w 6 = .G)) := fun z => h208 d bad z u63 u120
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad u25 z)
  have u24 : (¬ (w 5 = .G)) := fun z => h180 d bad z u63 u113
  have u22 : (¬ (w 5 = .U)) := fun z => h631 d bad z u25
  have u68 : (¬ (w 16 = .G)) := fun z => h351 d bad u63 z u156
  have u23 : (¬ (w 5 = .C)) := fun z => h35 d bad z u68
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u1 : (¬ (w 0 = .A)) := fun z => h381 d bad z u21
  have u2 : (¬ (w 0 = .U)) := fun z => h383 d bad z u21
  have u75 : (¬ (w 18 = .C)) := fun z => h508 d bad z u2 u1
  have u76 : (¬ (w 18 = .G)) := fun z => h640 d bad z u21
  have u72 : (w 17 = .G) := Classical.byContradiction (fun z => h27 d bad x1 z)
  have u157 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h355 d bad u63 u72 z)
  have u114 : (¬ (Compatible (w 5) (w 18))) := fun z => h426 d bad z u157
  have u74 : (¬ (w 18 = .U)) := fun z => h181 d bad u21 z u114
  have u73 : (w 18 = .A) := Classical.byContradiction (fun z => h19 d bad z u74 u75 u76)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h346 d bad u58 u73 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad x2 z)
  have u87 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h75 d bad x1 u40 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h211 d bad x2 z u121
  have u35 : (¬ (w 8 = .C)) := fun z => h231 d bad z u40 u126
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h280 d bad u40 u63 z)
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h434 d bad z u138
  have u34 : (¬ (w 8 = .U)) := fun z => h189 d bad u25 z u116
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h33 d bad u21 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h86 d bad x0 z u90
  have u91 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h90 d bad x0 u33 z)
  have u15 : (¬ (w 3 = .C)) := fun z => h654 d bad u73 z x0 u66 u63
  have u14 : (¬ (w 3 = .U)) := fun z => h110 d bad z u17 u96
  have u98 : (¬ (Compatible (w 3) (w 7))) := fun z => h402 d bad u87 u91 z u155 u157
  have u16 : (w 3 = .G) := Classical.byContradiction (fun z => h4 d bad u13 u14 u15 z)
  exact h120 d bad u16 x2 u98

private theorem h756 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (w 7 = .C) → (¬ (w 7 = .U)) → False := by
  intro x0 x1 x2
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u144 : (¬ (Compatible (w 11) (w 12))) := fun z => h478 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h723 d bad z x2
  have u61 : (¬ (w 15 = .A)) := fun z => h746 d bad z x2
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h737 d bad u61 z x2)
  have u28 : (¬ (w 6 = .G)) := fun z => h208 d bad z u63 u120
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u42 : (¬ (w 10 = .U)) := fun z => h679 d bad u25 z
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad x1 z)
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h280 d bad u40 u63 z)
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h434 d bad z u138
  have u34 : (¬ (w 8 = .U)) := fun z => h189 d bad u25 z u116
  have u51 : (¬ (w 12 = .C)) := fun z => h747 d bad z u34 x1 u42
  have u36 : (¬ (w 8 = .G)) := fun z => h211 d bad x1 z u121
  have u35 : (¬ (w 8 = .C)) := fun z => h231 d bad z u40 u126
  have u33 : (w 8 = .A) := Classical.byContradiction (fun z => h9 d bad z u34 u35 u36)
  have u24 : (¬ (w 5 = .G)) := fun z => h180 d bad z u63 u113
  have u22 : (¬ (w 5 = .U)) := fun z => h631 d bad z u25
  have u68 : (¬ (w 16 = .G)) := fun z => h351 d bad u63 z u156
  have u23 : (¬ (w 5 = .C)) := fun z => h35 d bad z u68
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u1 : (¬ (w 0 = .A)) := fun z => h381 d bad z u21
  have u2 : (¬ (w 0 = .U)) := fun z => h383 d bad z u21
  have u75 : (¬ (w 18 = .C)) := fun z => h508 d bad z u2 u1
  have u76 : (¬ (w 18 = .G)) := fun z => h640 d bad z u21
  have u9 : (¬ (w 2 = .A)) := fun z => h637 d bad z u21
  have u66 : (w 16 = .U) := Classical.byContradiction (fun z => h33 d bad u21 z)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h285 d bad x0 z u140
  have u50 : (¬ (w 12 = .U)) := fun z => h289 d bad x0 z u141
  have u143 : (Compatible (w 10) (w 16)) := Classical.byContradiction (fun z => h297 d bad x0 u66 z)
  have u45 : (¬ (w 11 = .A)) := fun z => h305 d bad z u54 u145
  have u49 : (¬ (w 12 = .A)) := fun z => h317 d bad z u54 u148
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h303 d bad z u52 u144
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u147 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h316 d bad u48 u63 z)
  have u8 : (¬ (w 1 = .G)) := fun z => h753 d bad z x0 x1 x2
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h676 d bad z u8 u75 u76)
  have u12 : (¬ (w 2 = .G)) := fun z => h634 d bad z u7
  have u10 : (¬ (w 2 = .U)) := fun z => h755 d bad z u7 x1 x2
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h31 d bad u11 z)
  have u92 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h95 d bad u11 u40 z)
  have u108 : (Compatible (w 4) (w 15)) := Classical.byContradiction (fun z => h160 d bad u20 u63 z)
  have u106 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h152 d bad u20 x1 z)
  have u102 : (¬ (Compatible (w 3) (w 16))) := fun z => h421 d bad z u108
  have u99 : (¬ (Compatible (w 3) (w 8))) := fun z => h407 d bad u92 z u106 u143 u147
  have u13 : (¬ (w 3 = .A)) := fun z => h133 d bad z u66 u102
  have u14 : (¬ (w 3 = .U)) := fun z => h122 d bad z u33 u99
  exact h495 d bad u9 u13 u14 u10

private theorem h757 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .C) → (¬ (w 7 = .U)) → False := by
  intro x0 x1
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u61 : (¬ (w 15 = .A)) := fun z => h746 d bad z x1
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h737 d bad u61 z x1)
  have u24 : (¬ (w 5 = .G)) := fun z => h180 d bad z u63 u113
  have u26 : (¬ (w 6 = .U)) := fun z => h723 d bad z x1
  have u28 : (¬ (w 6 = .G)) := fun z => h208 d bad z u63 u120
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u22 : (¬ (w 5 = .U)) := fun z => h631 d bad z u25
  have u68 : (¬ (w 16 = .G)) := fun z => h351 d bad u63 z u156
  have u23 : (¬ (w 5 = .C)) := fun z => h35 d bad z u68
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u1 : (¬ (w 0 = .A)) := fun z => h381 d bad z u21
  have u2 : (¬ (w 0 = .U)) := fun z => h383 d bad z u21
  have u75 : (¬ (w 18 = .C)) := fun z => h508 d bad z u2 u1
  have u76 : (¬ (w 18 = .G)) := fun z => h640 d bad z u21
  have u9 : (¬ (w 2 = .A)) := fun z => h637 d bad z u21
  have u42 : (¬ (w 10 = .U)) := fun z => h679 d bad u25 z
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad u25 z)
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad x0 z)
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h280 d bad u40 u63 z)
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h434 d bad z u138
  have u34 : (¬ (w 8 = .U)) := fun z => h189 d bad u25 z u116
  have u51 : (¬ (w 12 = .C)) := fun z => h747 d bad z u34 x0 u42
  have u41 : (¬ (w 10 = .A)) := fun z => h756 d bad z x0 x1
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad u41 u42 u43 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad u44 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h288 d bad u44 z u140
  have u142 : (Compatible (w 10) (w 15)) := Classical.byContradiction (fun z => h296 d bad u44 u63 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h308 d bad z u55 u145
  have u52 : (¬ (w 12 = .G)) := fun z => h320 d bad z u55 u148
  have u146 : (¬ (Compatible (w 11) (w 14))) := fun z => h475 d bad u142 z
  have u149 : (¬ (Compatible (w 12) (w 14))) := fun z => h476 d bad u142 z
  have u45 : (¬ (w 11 = .A)) := fun z => h309 d bad z u58 u146
  have u49 : (¬ (w 12 = .A)) := fun z => h321 d bad z u58 u149
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h197 d bad u25 u46 z)
  have u112 : (Compatible (w 5) (w 12)) := Classical.byContradiction (fun z => h173 d bad u21 u50 z)
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h749 d bad z u112 u118 x1
  have u10 : (¬ (w 2 = .U)) := fun z => h750 d bad z u112 u118 x1
  have u72 : (¬ (w 17 = .G)) := fun z => h355 d bad u63 z u157
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h676 d bad u7 z u75 u76)
  have u11 : (¬ (w 2 = .C)) := fun z => h673 d bad z u8
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u93 : (Compatible (w 2) (w 15)) := Classical.byContradiction (fun z => h100 d bad u12 u63 z)
  have u97 : (¬ (Compatible (w 3) (w 5))) := fun z => h408 d bad u93 z
  have u100 : (¬ (Compatible (w 3) (w 14))) := fun z => h409 d bad u93 z u112 u118
  have u14 : (¬ (w 3 = .U)) := fun z => h114 d bad z u21 u97
  have u13 : (¬ (w 3 = .A)) := fun z => h125 d bad z u58 u100
  exact h495 d bad u9 u13 u14 u10

private theorem h758 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 7 = .U)) → False := by
  intro x0
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u32 : (¬ (w 7 = .G)) := fun z => h710 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u26 : (¬ (w 6 = .U)) := fun z => h723 d bad z x0
  have u61 : (¬ (w 15 = .A)) := fun z => h746 d bad z x0
  have u63 : (w 15 = .C) := Classical.byContradiction (fun z => h737 d bad u61 z x0)
  have u24 : (¬ (w 5 = .G)) := fun z => h180 d bad z u63 u113
  have u28 : (¬ (w 6 = .G)) := fun z => h208 d bad z u63 u120
  have u68 : (¬ (w 16 = .G)) := fun z => h351 d bad u63 z u156
  have u25 : (w 6 = .A) := Classical.byContradiction (fun z => h7 d bad z u26 u27 u28)
  have u23 : (¬ (w 5 = .C)) := fun z => h35 d bad z u68
  have u58 : (w 14 = .U) := Classical.byContradiction (fun z => h37 d bad u25 z)
  have u22 : (¬ (w 5 = .U)) := fun z => h631 d bad z u25
  have u42 : (¬ (w 10 = .U)) := fun z => h679 d bad u25 z
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z u22 u23 u24)
  have u1 : (¬ (w 0 = .A)) := fun z => h381 d bad z u21
  have u2 : (¬ (w 0 = .U)) := fun z => h383 d bad z u21
  have u9 : (¬ (w 2 = .A)) := fun z => h637 d bad z u21
  have u76 : (¬ (w 18 = .G)) := fun z => h640 d bad z u21
  have u75 : (¬ (w 18 = .C)) := fun z => h508 d bad z u2 u1
  have u31 : (¬ (w 7 = .C)) := fun z => h757 d bad z x0
  have u29 : (w 7 = .A) := Classical.byContradiction (fun z => h8 d bad z x0 u31 u32)
  have u41 : (¬ (w 10 = .A)) := fun z => h732 d bad z u29
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad u41 u42 u43 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad u44 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h288 d bad u44 z u140
  have u51 : (¬ (w 12 = .C)) := fun z => h292 d bad u44 z u141
  have u142 : (Compatible (w 10) (w 15)) := Classical.byContradiction (fun z => h296 d bad u44 u63 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h308 d bad z u55 u145
  have u52 : (¬ (w 12 = .G)) := fun z => h320 d bad z u55 u148
  have u146 : (¬ (Compatible (w 11) (w 14))) := fun z => h475 d bad u142 z
  have u149 : (¬ (Compatible (w 12) (w 14))) := fun z => h476 d bad u142 z
  have u45 : (¬ (w 11 = .A)) := fun z => h309 d bad z u58 u146
  have u49 : (¬ (w 12 = .A)) := fun z => h321 d bad z u58 u149
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h197 d bad u25 u46 z)
  have u112 : (Compatible (w 5) (w 12)) := Classical.byContradiction (fun z => h173 d bad u21 u50 z)
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h749 d bad z u112 u118 x0
  have u10 : (¬ (w 2 = .U)) := fun z => h750 d bad z u112 u118 x0
  have u72 : (¬ (w 17 = .G)) := fun z => h355 d bad u63 z u157
  have u7 : (¬ (w 1 = .C)) := fun z => h27 d bad z u72
  have u8 : (w 1 = .G) := Classical.byContradiction (fun z => h676 d bad u7 z u75 u76)
  have u11 : (¬ (w 2 = .C)) := fun z => h673 d bad z u8
  have u12 : (w 2 = .G) := Classical.byContradiction (fun z => h3 d bad u9 u10 u11 z)
  have u93 : (Compatible (w 2) (w 15)) := Classical.byContradiction (fun z => h100 d bad u12 u63 z)
  have u97 : (¬ (Compatible (w 3) (w 5))) := fun z => h408 d bad u93 z
  have u100 : (¬ (Compatible (w 3) (w 14))) := fun z => h409 d bad u93 z u112 u118
  have u14 : (¬ (w 3 = .U)) := fun z => h114 d bad z u21 u97
  have u13 : (¬ (w 3 = .A)) := fun z => h125 d bad z u58 u100
  exact h495 d bad u9 u13 u14 u10

private theorem h759 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 9 = .A)) → False := by
  intro x0
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h758 d bad z)
  exact h42 d bad u30 x0

private theorem h760 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .A) → False := by
  intro x0
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h758 d bad z)
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  exact h210 d bad u30 x0 u121

private theorem h761 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .A) → False := by
  intro x0
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h758 d bad z)
  exact h660 d bad u30 x0

private theorem h762 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .U) → False := by
  intro x0
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h759 d bad z)
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  exact h230 d bad x0 u37 u126

private theorem h763 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .U) → False := by
  intro x0
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h759 d bad z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h758 d bad z)
  have u53 : (w 13 = .A) := Classical.byContradiction (fun z => h46 d bad x0 z)
  have u134 : (Compatible (w 9) (w 10)) := Classical.byContradiction (fun z => h261 d bad u37 x0 z)
  have u124 : (Compatible (w 7) (w 13)) := Classical.byContradiction (fun z => h222 d bad u30 u53 z)
  exact h458 d bad u124 u134

private theorem h764 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .C) → False := by
  intro x0
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h761 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u42 : (¬ (w 10 = .U)) := fun z => h763 d bad z
  have u28 : (¬ (w 6 = .G)) := fun z => h208 d bad z x0 u120
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h38 d bad u26 z)
  have u41 : (¬ (w 10 = .A)) := fun z => h668 d bad z u26 u57
  have u44 : (¬ (w 10 = .G)) := fun z => h722 d bad x0 z u26
  exact h11 d bad u41 u42 u43 u44

private theorem h765 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .U) → (¬ (w 15 = .U)) → (¬ (w 7 = .C)) → False := by
  intro x0 x1 x2
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u63 : (¬ (w 15 = .C)) := fun z => h764 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u42 : (¬ (w 10 = .U)) := fun z => h763 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h759 d bad z)
  have u33 : (¬ (w 8 = .A)) := fun z => h760 d bad z
  have u61 : (¬ (w 15 = .A)) := fun z => h178 d bad x0 z u113
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h678 d bad x0 z u63 x1)
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h16 d bad u61 x1 u63 z)
  have u57 : (w 14 = .A) := Classical.byContradiction (fun z => h38 d bad u26 z)
  have u29 : (¬ (w 7 = .A)) := fun z => h663 d bad z u26
  have u41 : (¬ (w 10 = .A)) := fun z => h668 d bad z u26 u57
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad u41 u42 u43 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad u44 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h288 d bad u44 z u140
  have u51 : (¬ (w 12 = .C)) := fun z => h292 d bad u44 z u141
  have u48 : (¬ (w 11 = .G)) := fun z => h308 d bad z u55 u145
  have u52 : (¬ (w 12 = .G)) := fun z => h320 d bad z u55 u148
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h335 d bad u55 u64 z)
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h444 d bad z u152
  have u119 : (¬ (Compatible (w 6) (w 12))) := fun z => h446 d bad z u152
  have u45 : (¬ (w 11 = .A)) := fun z => h198 d bad u26 z u118
  have u49 : (¬ (w 12 = .A)) := fun z => h202 d bad u26 z u119
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u135 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h265 d bad u37 u46 z)
  have u149 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h322 d bad u50 u57 z)
  have u136 : (Compatible (w 9) (w 12)) := Classical.byContradiction (fun z => h269 d bad u37 u50 z)
  have u132 : (¬ (Compatible (w 8) (w 15))) := fun z => h471 d bad z u135 u149
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h530 d bad u55 u29 u33 z x2 u136)
  exact h255 d bad u35 u64 u132

private theorem h766 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 5 = .U)) → (¬ (w 5 = .G)) → (¬ (w 5 = .C)) → False := by
  intro x0 x1 x2
  have u153 : (¬ (Compatible (w 14) (w 15))) := fun z => h484 d bad z
  have u63 : (¬ (w 15 = .C)) := fun z => h764 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h761 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u21 : (w 5 = .A) := Classical.byContradiction (fun z => h6 d bad z x0 x2 x1)
  have u26 : (¬ (w 6 = .U)) := fun z => h645 d bad u21 z
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 u27 z)
  have u64 : (w 15 = .G) := Classical.byContradiction (fun z => h696 d bad x1 z x2 u63 u26)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  exact h339 d bad u59 u64 u153

private theorem h767 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .G) → (¬ (w 7 = .C)) → (¬ (w 0 = .A)) → (¬ (w 0 = .U)) → False := by
  intro x0 x1 x2 x3
  have u3 : (¬ (w 0 = .C)) := fun z => h656 d bad z x0
  have u24 : (¬ (w 5 = .G)) := fun z => h687 d bad x0 z
  have u4 : (w 0 = .G) := Classical.byContradiction (fun z => h1 d bad x2 x3 u3 z)
  have u23 : (¬ (w 5 = .C)) := fun z => h387 d bad u4 z
  have u62 : (¬ (w 15 = .U)) := fun z => h695 d bad z u24 u23
  have u22 : (¬ (w 5 = .U)) := fun z => h765 d bad z u62 x1
  exact h766 d bad u22 u24 u23

private theorem h768 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 7 = .C)) → (¬ (w 18 = .G)) → (¬ (w 18 = .C)) → False := by
  intro x0 x1 x2
  have u1 : (¬ (w 0 = .A)) := fun z => h515 d bad z x2 x1
  have u2 : (¬ (w 0 = .U)) := fun z => h514 d bad z x2 x1
  have u8 : (¬ (w 1 = .G)) := fun z => h767 d bad z x0 u1 u2
  have u7 : (w 1 = .C) := Classical.byContradiction (fun z => h676 d bad z u8 x2 x1)
  have u4 : (¬ (w 0 = .G)) := fun z => h633 d bad z u7
  have u3 : (w 0 = .C) := Classical.byContradiction (fun z => h1 d bad u1 u2 z u4)
  have u23 : (¬ (w 5 = .C)) := fun z => h385 d bad u3 z
  have u24 : (¬ (w 5 = .G)) := fun z => h386 d bad u3 z
  have u62 : (¬ (w 15 = .U)) := fun z => h695 d bad z u24 u23
  have u22 : (w 5 = .U) := Classical.byContradiction (fun z => h766 d bad z u24 u23)
  exact h765 d bad u22 u62 x0

private theorem h769 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 7 = .C) → False := by
  intro x0
  have u121 : (¬ (Compatible (w 7) (w 8))) := fun z => h448 d bad z
  have u126 : (¬ (Compatible (w 8) (w 9))) := fun z => h464 d bad z
  have u33 : (¬ (w 8 = .A)) := fun z => h760 d bad z
  have u34 : (¬ (w 8 = .U)) := fun z => h762 d bad z
  have u40 : (w 9 = .G) := Classical.byContradiction (fun z => h43 d bad x0 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h211 d bad x0 z u121
  have u35 : (¬ (w 8 = .C)) := fun z => h231 d bad z u40 u126
  exact h9 d bad u33 u34 u35 u36

private theorem h770 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .C) → False := by
  intro x0
  have u113 : (¬ (Compatible (w 5) (w 15))) := fun z => h425 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h761 d bad z
  have u63 : (¬ (w 15 = .C)) := fun z => h764 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u64 : (¬ (w 15 = .G)) := fun z => h179 d bad x0 z u113
  have u28 : (¬ (w 6 = .G)) := fun z => h681 d bad x0 z
  have u62 : (¬ (w 15 = .U)) := fun z => h560 d bad z u27 u28
  have u26 : (w 6 = .U) := Classical.byContradiction (fun z => h7 d bad u25 z u27 u28)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h16 d bad z u62 u63 u64)
  exact h206 d bad u26 u61 u120

private theorem h771 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .G) → (Compatible (w 8) (w 18)) → (Compatible (w 9) (w 17)) → (Compatible (w 1) (w 7)) → (w 15 = .A) → (w 16 = .C) → False := by
  intro x0 x1 x2 x3 x4 x5
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h761 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u34 : (¬ (w 8 = .U)) := fun z => h762 d bad z
  have u33 : (¬ (w 8 = .A)) := fun z => h760 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h758 d bad z)
  have u26 : (¬ (w 6 = .U)) := fun z => h206 d bad z x4 u120
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 u27 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  have u125 : (Compatible (w 7) (w 15)) := Classical.byContradiction (fun z => h226 d bad u30 x4 z)
  have u131 : (¬ (Compatible (w 8) (w 14))) := fun z => h462 d bad u125 z
  have u36 : (¬ (w 8 = .G)) := fun z => h252 d bad z u59 u131
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d bad u33 u34 z u36)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h288 d bad x0 z u140
  have u143 : (Compatible (w 10) (w 16)) := Classical.byContradiction (fun z => h300 d bad x0 x5 z)
  have u127 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h235 d bad u35 x0 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h308 d bad z u55 u145
  have u147 : (¬ (Compatible (w 11) (w 15))) := fun z => h401 d bad x3 x1 x2 u143 z
  have u122 : (¬ (Compatible (w 7) (w 11))) := fun z => h449 d bad z u127
  have u46 : (¬ (w 11 = .U)) := fun z => h314 d bad z x4 u147
  have u45 : (¬ (w 11 = .A)) := fun z => h214 d bad u30 z u122
  exact h12 d bad u45 u46 u47 u48

private theorem h772 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .A) → (w 18 = .G) → False := by
  intro x0 x1
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h770 d bad z
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h761 d bad z
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h758 d bad z)
  have u33 : (¬ (w 8 = .A)) := fun z => h760 d bad z
  have u34 : (¬ (w 8 = .U)) := fun z => h762 d bad z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h759 d bad z)
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u42 : (¬ (w 10 = .U)) := fun z => h763 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h648 d bad x1 z
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h766 d bad u22 z u23)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h36 d bad u24 z)
  have u160 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h367 d bad u67 x1 z)
  have u88 : (¬ (Compatible (w 1) (w 15))) := fun z => h404 d bad z u160
  have u71 : (¬ (w 17 = .C)) := fun z => h371 d bad z x1 u161
  have u8 : (¬ (w 1 = .G)) := fun z => h28 d bad z u71
  have u7 : (¬ (w 1 = .C)) := fun z => h83 d bad z x1 u89
  have u26 : (¬ (w 6 = .U)) := fun z => h206 d bad z x0 u120
  have u125 : (Compatible (w 7) (w 15)) := Classical.byContradiction (fun z => h226 d bad u30 x0 z)
  have u6 : (¬ (w 1 = .U)) := fun z => h78 d bad z x0 u88
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h7 d bad u25 u26 u27 z)
  have u131 : (¬ (Compatible (w 8) (w 14))) := fun z => h462 d bad u125 z
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  have u36 : (¬ (w 8 = .G)) := fun z => h252 d bad z u59 u131
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h25 d bad u5 z)
  have u86 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h69 d bad u5 u30 z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h9 d bad u33 u34 z u36)
  have u139 : (Compatible (w 9) (w 17)) := Classical.byContradiction (fun z => h281 d bad u37 u70 z)
  have u133 : (Compatible (w 8) (w 18)) := Classical.byContradiction (fun z => h259 d bad u35 x1 z)
  have u44 : (¬ (w 10 = .G)) := fun z => h771 d bad z u133 u139 u86 x0 u67
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad u41 z)
  have u46 : (¬ (w 11 = .U)) := fun z => h285 d bad u41 z u140
  have u50 : (¬ (w 12 = .U)) := fun z => h289 d bad u41 z u141
  have u45 : (¬ (w 11 = .A)) := fun z => h305 d bad z u54 u145
  have u49 : (¬ (w 12 = .A)) := fun z => h317 d bad z u54 u148
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h334 d bad u54 x0 z)
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h444 d bad z u152
  have u119 : (¬ (Compatible (w 6) (w 12))) := fun z => h446 d bad z u152
  have u47 : (¬ (w 11 = .C)) := fun z => h200 d bad u28 z u118
  have u51 : (¬ (w 12 = .C)) := fun z => h204 d bad u28 z u119
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h12 d bad u45 u46 u47 z)
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h13 d bad u49 u50 u51 z)
  have u128 : (Compatible (w 8) (w 11)) := Classical.byContradiction (fun z => h239 d bad u35 u48 z)
  have u149 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h324 d bad u52 u59 z)
  exact h461 d bad u125 u128 u149

private theorem h773 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (w 18 = .G) → False := by
  intro x0 x1
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u63 : (¬ (w 15 = .C)) := fun z => h764 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h770 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u144 : (¬ (Compatible (w 11) (w 12))) := fun z => h478 d bad z
  have u22 : (¬ (w 5 = .U)) := fun z => h648 d bad x1 z
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h766 d bad u22 z u23)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h36 d bad u24 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h352 d bad z u67 u156
  have u61 : (¬ (w 15 = .A)) := fun z => h772 d bad z x1
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad u61 z u63 u64)
  have u71 : (¬ (w 17 = .C)) := fun z => h371 d bad z x1 u161
  have u8 : (¬ (w 1 = .G)) := fun z => h28 d bad z u71
  have u7 : (¬ (w 1 = .C)) := fun z => h83 d bad z x1 u89
  have u160 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h367 d bad u67 x1 z)
  have u88 : (¬ (Compatible (w 1) (w 15))) := fun z => h404 d bad z u160
  have u5 : (¬ (w 1 = .A)) := fun z => h77 d bad z u62 u88
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h26 d bad u6 z)
  have u157 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h354 d bad u62 u69 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h560 d bad u62 u27 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h347 d bad u59 x1 z)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h289 d bad x0 z u141
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h700 d bad x0 z u62 u59)
  have u49 : (¬ (w 12 = .A)) := fun z => h317 d bad z u54 u148
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h200 d bad u28 u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h303 d bad u47 z u144
  have u112 : (¬ (Compatible (w 5) (w 12))) := fun z => h424 d bad z u118 u155 u157
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  exact h176 d bad u24 u51 u112

private theorem h774 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 2 = .U) → (w 18 = .G) → False := by
  intro x0 x1
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u34 : (¬ (w 8 = .U)) := fun z => h762 d bad z
  have u33 : (¬ (w 8 = .A)) := fun z => h760 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u42 : (¬ (w 10 = .U)) := fun z => h763 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u63 : (¬ (w 15 = .C)) := fun z => h764 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h770 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u90 : (¬ (Compatible (w 2) (w 3))) := fun z => h406 d bad z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h759 d bad z)
  have u96 : (¬ (Compatible (w 3) (w 4))) := fun z => h417 d bad z
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h758 d bad z)
  have u22 : (¬ (w 5 = .U)) := fun z => h648 d bad x1 z
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h766 d bad u22 z u23)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h36 d bad u24 z)
  have u64 : (¬ (w 15 = .G)) := fun z => h352 d bad z u67 u156
  have u61 : (¬ (w 15 = .A)) := fun z => h772 d bad z x1
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad u61 z u63 u64)
  have u41 : (¬ (w 10 = .A)) := fun z => h773 d bad z x1
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad u41 u42 u43 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h288 d bad u44 z u140
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad u44 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h308 d bad z u55 u145
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h560 d bad u62 u27 z)
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h277 d bad u37 u62 z)
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h434 d bad z u138
  have u35 : (¬ (w 8 = .C)) := fun z => h192 d bad u28 z u116
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d bad u33 u34 u35 z)
  have u130 : (Compatible (w 8) (w 13)) := Classical.byContradiction (fun z => h248 d bad u36 u55 z)
  have u135 : (¬ (Compatible (w 9) (w 11))) := fun z => h469 d bad u130 z
  have u46 : (¬ (w 11 = .U)) := fun z => h265 d bad u37 z u135
  have u45 : (w 11 = .A) := Classical.byContradiction (fun z => h12 d bad z u46 u47 u48)
  have u147 : (Compatible (w 11) (w 15)) := Classical.byContradiction (fun z => h313 d bad u45 u62 z)
  have u143 : (Compatible (w 10) (w 16)) := Classical.byContradiction (fun z => h300 d bad u44 u67 z)
  have u17 : (w 4 = .A) := Classical.byContradiction (fun z => h30 d bad x0 z)
  have u13 : (¬ (w 3 = .A)) := fun z => h86 d bad x0 z u90
  have u92 : (Compatible (w 2) (w 9)) := Classical.byContradiction (fun z => h94 d bad x0 u37 z)
  have u14 : (¬ (w 3 = .U)) := fun z => h110 d bad z u17 u96
  have u108 : (Compatible (w 4) (w 15)) := Classical.byContradiction (fun z => h157 d bad u17 u62 z)
  have u106 : (Compatible (w 4) (w 7)) := Classical.byContradiction (fun z => h149 d bad u17 u30 z)
  have u102 : (¬ (Compatible (w 3) (w 16))) := fun z => h421 d bad z u108
  have u99 : (¬ (Compatible (w 3) (w 8))) := fun z => h407 d bad u92 z u106 u143 u147
  have u16 : (¬ (w 3 = .G)) := fun z => h136 d bad z u67 u102
  have u15 : (¬ (w 3 = .C)) := fun z => h123 d bad z u36 u99
  exact h4 d bad u13 u14 u15 u16

private theorem h775 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 18 = .G) → False := by
  intro x0
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h770 d bad z
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  have u63 : (¬ (w 15 = .C)) := fun z => h764 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h759 d bad z)
  have u33 : (¬ (w 8 = .A)) := fun z => h760 d bad z
  have u34 : (¬ (w 8 = .U)) := fun z => h762 d bad z
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h758 d bad z)
  have u7 : (¬ (w 1 = .C)) := fun z => h83 d bad z x0 u89
  have u71 : (¬ (w 17 = .C)) := fun z => h371 d bad z x0 u161
  have u22 : (¬ (w 5 = .U)) := fun z => h648 d bad x0 z
  have u8 : (¬ (w 1 = .G)) := fun z => h28 d bad z u71
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h766 d bad u22 z u23)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h36 d bad u24 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h684 d bad z u24
  have u64 : (¬ (w 15 = .G)) := fun z => h352 d bad z u67 u156
  have u160 : (Compatible (w 16) (w 18)) := Classical.byContradiction (fun z => h367 d bad u67 x0 z)
  have u88 : (¬ (Compatible (w 1) (w 15))) := fun z => h404 d bad z u160
  have u61 : (¬ (w 15 = .A)) := fun z => h772 d bad z x0
  have u62 : (w 15 = .U) := Classical.byContradiction (fun z => h16 d bad u61 z u63 u64)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h560 d bad u62 u27 z)
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h277 d bad u37 u62 z)
  have u5 : (¬ (w 1 = .A)) := fun z => h77 d bad z u62 u88
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h434 d bad z u138
  have u6 : (w 1 = .U) := Classical.byContradiction (fun z => h2 d bad u5 z u7 u8)
  have u155 : (Compatible (w 14) (w 18)) := Classical.byContradiction (fun z => h347 d bad u59 x0 z)
  have u35 : (¬ (w 8 = .C)) := fun z => h192 d bad u28 z u116
  have u69 : (w 17 = .A) := Classical.byContradiction (fun z => h26 d bad u6 z)
  have u9 : (¬ (w 2 = .A)) := fun z => h577 d bad z u6
  have u87 : (Compatible (w 1) (w 9)) := Classical.byContradiction (fun z => h74 d bad u6 u37 z)
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d bad u33 u34 u35 z)
  have u157 : (Compatible (w 15) (w 17)) := Classical.byContradiction (fun z => h354 d bad u62 u69 z)
  have u10 : (¬ (w 2 = .U)) := fun z => h774 d bad z x0
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h3 d bad u9 u10 z u12)
  have u91 : (Compatible (w 2) (w 8)) := Classical.byContradiction (fun z => h91 d bad u11 u36 z)
  have u95 : (Compatible (w 2) (w 18)) := Classical.byContradiction (fun z => h107 d bad u11 x0 z)
  have u98 : (¬ (Compatible (w 3) (w 7))) := fun z => h402 d bad u87 u91 z u155 u157
  have u103 : (¬ (Compatible (w 3) (w 17))) := fun z => h415 d bad u95 z
  have u13 : (¬ (w 3 = .A)) := fun z => h117 d bad z u30 u98
  have u14 : (¬ (w 3 = .U)) := fun z => h138 d bad z u69 u103
  exact h495 d bad u9 u13 u14 u10

private theorem h776 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 18 = .C)) → False := by
  intro x0
  have u76 : (¬ (w 18 = .G)) := fun z => h775 d bad z
  have u31 : (¬ (w 7 = .C)) := fun z => h769 d bad z
  exact h768 d bad u31 u76 x0

private theorem h778 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .G) → False := by
  intro x0
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h776 d bad z)
  have u89 : (¬ (Compatible (w 1) (w 18))) := fun z => h405 d bad z
  exact h84 d bad x0 u75 u89

private theorem h779 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 17 = .G) → False := by
  intro x0
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h776 d bad z)
  have u161 : (¬ (Compatible (w 17) (w 18))) := fun z => h487 d bad z
  exact h372 d bad x0 u75 u161

private theorem h781 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 1 = .C) → False := by
  intro x0
  have u72 : (¬ (w 17 = .G)) := fun z => h779 d bad z
  exact h27 d bad x0 u72

private theorem h784 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 11) (w 15)) → (w 15 = .U) → False := by
  intro x0 x1
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u34 : (¬ (w 8 = .U)) := fun z => h762 d bad z
  have u33 : (¬ (w 8 = .A)) := fun z => h760 d bad z
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h758 d bad z)
  have u23 : (¬ (w 5 = .C)) := fun z => h770 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h781 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h778 d bad z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h759 d bad z)
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u42 : (¬ (w 10 = .U)) := fun z => h763 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h776 d bad z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h695 d bad x1 z u23)
  have u114 : (Compatible (w 5) (w 18)) := Classical.byContradiction (fun z => h184 d bad u24 u75 z)
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h426 d bad u114 z
  have u69 : (¬ (w 17 = .A)) := fun z => h354 d bad x1 z u157
  have u6 : (¬ (w 1 = .U)) := fun z => h26 d bad z u69
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h25 d bad u5 z)
  have u139 : (Compatible (w 9) (w 17)) := Classical.byContradiction (fun z => h281 d bad u37 u70 z)
  have u12 : (¬ (w 2 = .G)) := fun z => h684 d bad z u24
  have u14 : (¬ (w 3 = .U)) := fun z => h704 d bad z u5 u75 u12
  have u10 : (¬ (w 2 = .U)) := fun z => h601 d bad u5 z
  have u86 : (Compatible (w 1) (w 7)) := Classical.byContradiction (fun z => h69 d bad u5 u30 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h560 d bad x1 u27 z)
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h277 d bad u37 x1 z)
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h434 d bad z u138
  have u35 : (¬ (w 8 = .C)) := fun z => h192 d bad u28 z u116
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d bad u33 u34 u35 z)
  have u133 : (Compatible (w 8) (w 18)) := Classical.byContradiction (fun z => h260 d bad u36 u75 z)
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h36 d bad u24 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  have u149 : (¬ (Compatible (w 12) (w 14))) := fun z => h480 d bad x0 z
  have u143 : (¬ (Compatible (w 10) (w 16))) := fun z => h401 d bad u86 u133 u139 z x0
  have u52 : (¬ (w 12 = .G)) := fun z => h324 d bad z u59 u149
  have u44 : (¬ (w 10 = .G)) := fun z => h300 d bad z u67 u143
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h11 d bad z u42 u43 u44)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad u41 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h289 d bad u41 z u141
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h700 d bad u41 z x1 u59)
  have u49 : (¬ (w 12 = .A)) := fun z => h317 d bad z u54 u148
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h200 d bad u28 u47 z)
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u112 : (Compatible (w 5) (w 12)) := Classical.byContradiction (fun z => h176 d bad u24 u51 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h703 d bad u14 z u112 u118 x1 u24 u59)
  have u101 : (Compatible (w 3) (w 15)) := Classical.byContradiction (fun z => h129 d bad u13 x1 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h611 d bad u13 u10 u70 u75 z)
  have u107 : (¬ (Compatible (w 4) (w 14))) := fun z => h419 d bad u101 z u112 u118
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h31 d bad u11 z)
  exact h156 d bad u20 u59 u107

private theorem h785 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .A) → (w 15 = .U) → False := by
  intro x0 x1
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u7 : (¬ (w 1 = .C)) := fun z => h781 d bad z
  have u8 : (¬ (w 1 = .G)) := fun z => h778 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h770 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u144 : (¬ (Compatible (w 11) (w 12))) := fun z => h478 d bad z
  have u75 : (w 18 = .C) := Classical.byContradiction (fun z => h776 d bad z)
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h695 d bad x1 z u23)
  have u12 : (¬ (w 2 = .G)) := fun z => h684 d bad z u24
  have u114 : (Compatible (w 5) (w 18)) := Classical.byContradiction (fun z => h184 d bad u24 u75 z)
  have u157 : (¬ (Compatible (w 15) (w 17))) := fun z => h426 d bad u114 z
  have u69 : (¬ (w 17 = .A)) := fun z => h354 d bad x1 z u157
  have u6 : (¬ (w 1 = .U)) := fun z => h26 d bad z u69
  have u5 : (w 1 = .A) := Classical.byContradiction (fun z => h2 d bad z u6 u7 u8)
  have u14 : (¬ (w 3 = .U)) := fun z => h704 d bad z u5 u75 u12
  have u10 : (¬ (w 2 = .U)) := fun z => h601 d bad u5 z
  have u70 : (w 17 = .U) := Classical.byContradiction (fun z => h25 d bad u5 z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h560 d bad x1 u27 z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h40 d bad u28 z)
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h45 d bad x0 z)
  have u50 : (¬ (w 12 = .U)) := fun z => h289 d bad x0 z u141
  have u47 : (w 11 = .C) := Classical.byContradiction (fun z => h700 d bad x0 z x1 u59)
  have u49 : (¬ (w 12 = .A)) := fun z => h317 d bad z u54 u148
  have u118 : (Compatible (w 6) (w 11)) := Classical.byContradiction (fun z => h200 d bad u28 u47 z)
  have u52 : (¬ (w 12 = .G)) := fun z => h303 d bad u47 z u144
  have u51 : (w 12 = .C) := Classical.byContradiction (fun z => h13 d bad u49 u50 z u52)
  have u112 : (Compatible (w 5) (w 12)) := Classical.byContradiction (fun z => h176 d bad u24 u51 z)
  have u13 : (w 3 = .A) := Classical.byContradiction (fun z => h703 d bad u14 z u112 u118 x1 u24 u59)
  have u101 : (Compatible (w 3) (w 15)) := Classical.byContradiction (fun z => h129 d bad u13 x1 z)
  have u11 : (w 2 = .C) := Classical.byContradiction (fun z => h611 d bad u13 u10 u70 u75 z)
  have u107 : (¬ (Compatible (w 4) (w 14))) := fun z => h419 d bad u101 z u112 u118
  have u20 : (w 4 = .G) := Classical.byContradiction (fun z => h31 d bad u11 z)
  exact h156 d bad u20 u59 u107

private theorem h786 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .U) → False := by
  intro x0
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  have u33 : (¬ (w 8 = .A)) := fun z => h760 d bad z
  have u34 : (¬ (w 8 = .U)) := fun z => h762 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  have u42 : (¬ (w 10 = .U)) := fun z => h763 d bad z
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h759 d bad z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h560 d bad x0 u27 z)
  have u138 : (Compatible (w 9) (w 15)) := Classical.byContradiction (fun z => h277 d bad u37 x0 z)
  have u116 : (¬ (Compatible (w 6) (w 8))) := fun z => h434 d bad z u138
  have u35 : (¬ (w 8 = .C)) := fun z => h192 d bad u28 z u116
  have u36 : (w 8 = .G) := Classical.byContradiction (fun z => h9 d bad u33 u34 u35 z)
  have u147 : (¬ (Compatible (w 11) (w 15))) := fun z => h784 d bad z x0
  have u45 : (¬ (w 11 = .A)) := fun z => h313 d bad z x0 u147
  have u41 : (¬ (w 10 = .A)) := fun z => h785 d bad z x0
  have u44 : (w 10 = .G) := Classical.byContradiction (fun z => h11 d bad u41 u42 u43 z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad u44 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h288 d bad u44 z u140
  have u48 : (¬ (w 11 = .G)) := fun z => h308 d bad z u55 u145
  have u130 : (Compatible (w 8) (w 13)) := Classical.byContradiction (fun z => h248 d bad u36 u55 z)
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u135 : (¬ (Compatible (w 9) (w 11))) := fun z => h469 d bad u130 z
  exact h265 d bad u37 u46 u135

private theorem h787 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 5 = .U) → False := by
  intro x0
  have u62 : (¬ (w 15 = .U)) := fun z => h786 d bad z
  have u31 : (¬ (w 7 = .C)) := fun z => h769 d bad z
  exact h765 d bad x0 u62 u31

private theorem h788 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 5 = .G)) → False := by
  intro x0
  have u22 : (¬ (w 5 = .U)) := fun z => h787 d bad z
  have u23 : (¬ (w 5 = .C)) := fun z => h770 d bad z
  exact h766 d bad u22 x0 u23

private theorem h789 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 16 = .C)) → False := by
  intro x0
  have u24 : (w 5 = .G) := Classical.byContradiction (fun z => h788 d bad z)
  exact h36 d bad u24 x0

private theorem h792 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 15 = .G) → False := by
  intro x0
  have u67 : (w 16 = .C) := Classical.byContradiction (fun z => h789 d bad z)
  have u156 : (¬ (Compatible (w 15) (w 16))) := fun z => h485 d bad z
  exact h352 d bad x0 u67 u156

private theorem h795 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 15 = .A)) → False := by
  intro x0
  have u64 : (¬ (w 15 = .G)) := fun z => h792 d bad z
  have u63 : (¬ (w 15 = .C)) := fun z => h764 d bad z
  have u62 : (¬ (w 15 = .U)) := fun z => h786 d bad z
  exact h16 d bad x0 u62 u63 u64

private theorem h796 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 6 = .U) → False := by
  intro x0
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h795 d bad z)
  have u120 : (¬ (Compatible (w 6) (w 15))) := fun z => h447 d bad z
  exact h206 d bad x0 u61 u120

private theorem h799 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (Compatible (w 7) (w 15))) → False := by
  intro x0
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h795 d bad z)
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h758 d bad z)
  exact h226 d bad u30 u61 x0

private theorem h801 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 6 = .G)) → False := by
  intro x0
  have u26 : (¬ (w 6 = .U)) := fun z => h796 d bad z
  have u25 : (¬ (w 6 = .A)) := fun z => h761 d bad z
  have u27 : (¬ (w 6 = .C)) := fun z => h622 d bad z
  exact h7 d bad u25 u26 u27 x0

private theorem h803 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 8) (w 14)) → False := by
  intro x0
  have u125 : (Compatible (w 7) (w 15)) := Classical.byContradiction (fun z => h799 d bad z)
  exact h462 d bad u125 x0

private theorem h806 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 14 = .C)) → False := by
  intro x0
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h801 d bad z)
  exact h40 d bad u28 x0

private theorem h807 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 8 = .G) → False := by
  intro x0
  have u131 : (¬ (Compatible (w 8) (w 14))) := fun z => h803 d bad z
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h806 d bad z)
  exact h252 d bad x0 u59 u131

private theorem h810 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 8 = .C)) → False := by
  intro x0
  have u36 : (¬ (w 8 = .G)) := fun z => h807 d bad z
  have u34 : (¬ (w 8 = .U)) := fun z => h762 d bad z
  have u33 : (¬ (w 8 = .A)) := fun z => h760 d bad z
  exact h9 d bad u33 u34 x0 u36

private theorem h818 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (Compatible (w 6) (w 8))) → False := by
  intro x0
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h810 d bad z)
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h801 d bad z)
  exact h192 d bad u28 u35 x0

private theorem h826 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 10 = .G) → False := by
  intro x0
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h810 d bad z)
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  have u30 : (w 7 = .U) := Classical.byContradiction (fun z => h758 d bad z)
  have u37 : (w 9 = .A) := Classical.byContradiction (fun z => h759 d bad z)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h795 d bad z)
  have u116 : (Compatible (w 6) (w 8)) := Classical.byContradiction (fun z => h818 d bad z)
  have u55 : (w 13 = .C) := Classical.byContradiction (fun z => h48 d bad x0 z)
  have u47 : (¬ (w 11 = .C)) := fun z => h288 d bad x0 z u140
  have u51 : (¬ (w 12 = .C)) := fun z => h292 d bad x0 z u141
  have u127 : (Compatible (w 8) (w 10)) := Classical.byContradiction (fun z => h235 d bad u35 x0 z)
  have u48 : (¬ (w 11 = .G)) := fun z => h308 d bad z u55 u145
  have u52 : (¬ (w 12 = .G)) := fun z => h320 d bad z u55 u148
  have u122 : (¬ (Compatible (w 7) (w 11))) := fun z => h449 d bad z u127
  have u123 : (¬ (Compatible (w 7) (w 12))) := fun z => h451 d bad z u127
  have u45 : (¬ (w 11 = .A)) := fun z => h214 d bad u30 z u122
  have u49 : (¬ (w 12 = .A)) := fun z => h218 d bad u30 z u123
  have u46 : (w 11 = .U) := Classical.byContradiction (fun z => h12 d bad u45 z u47 u48)
  have u50 : (w 12 = .U) := Classical.byContradiction (fun z => h13 d bad u49 z u51 u52)
  have u135 : (Compatible (w 9) (w 11)) := Classical.byContradiction (fun z => h265 d bad u37 u46 z)
  have u150 : (Compatible (w 12) (w 15)) := Classical.byContradiction (fun z => h326 d bad u50 u61 z)
  exact h432 d bad u116 u135 u150

private theorem h827 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 10 = .A)) → False := by
  intro x0
  have u44 : (¬ (w 10 = .G)) := fun z => h826 d bad z
  have u42 : (¬ (w 10 = .U)) := fun z => h763 d bad z
  have u43 : (¬ (w 10 = .C)) := fun z => h665 d bad z
  exact h11 d bad x0 u42 u43 u44

private theorem h828 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 13 = .U)) → False := by
  intro x0
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h827 d bad z)
  exact h45 d bad u41 x0

private theorem h829 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .U) → False := by
  intro x0
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h827 d bad z)
  have u140 : (¬ (Compatible (w 10) (w 11))) := fun z => h473 d bad z
  exact h285 d bad u41 x0 u140

private theorem h830 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .U) → False := by
  intro x0
  have u41 : (w 10 = .A) := Classical.byContradiction (fun z => h827 d bad z)
  have u141 : (¬ (Compatible (w 10) (w 12))) := fun z => h474 d bad z
  exact h289 d bad u41 x0 u141

private theorem h831 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .A) → False := by
  intro x0
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h828 d bad z)
  have u145 : (¬ (Compatible (w 11) (w 13))) := fun z => h479 d bad z
  exact h305 d bad x0 u54 u145

private theorem h832 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .A) → False := by
  intro x0
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h828 d bad z)
  have u148 : (¬ (Compatible (w 12) (w 13))) := fun z => h482 d bad z
  exact h317 d bad x0 u54 u148

private theorem h833 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (Compatible (w 13) (w 15))) → False := by
  intro x0
  have u54 : (w 13 = .U) := Classical.byContradiction (fun z => h828 d bad z)
  have u61 : (w 15 = .A) := Classical.byContradiction (fun z => h795 d bad z)
  exact h334 d bad u54 u61 x0

private theorem h835 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 6) (w 11)) → False := by
  intro x0
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h833 d bad z)
  exact h444 d bad x0 u152

private theorem h836 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (Compatible (w 6) (w 12)) → False := by
  intro x0
  have u152 : (Compatible (w 13) (w 15)) := Classical.byContradiction (fun z => h833 d bad z)
  exact h446 d bad x0 u152

private theorem h837 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 11 = .C) → False := by
  intro x0
  have u118 : (¬ (Compatible (w 6) (w 11))) := fun z => h835 d bad z
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h801 d bad z)
  exact h200 d bad u28 x0 u118

private theorem h838 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (w 12 = .C) → False := by
  intro x0
  have u119 : (¬ (Compatible (w 6) (w 12))) := fun z => h836 d bad z
  have u28 : (w 6 = .G) := Classical.byContradiction (fun z => h801 d bad z)
  exact h204 d bad u28 x0 u119

private theorem h839 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 11 = .G)) → False := by
  intro x0
  have u47 : (¬ (w 11 = .C)) := fun z => h837 d bad z
  have u45 : (¬ (w 11 = .A)) := fun z => h831 d bad z
  have u46 : (¬ (w 11 = .U)) := fun z => h829 d bad z
  exact h12 d bad u45 u46 u47 x0

private theorem h840 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (w 12 = .G)) → False := by
  intro x0
  have u51 : (¬ (w 12 = .C)) := fun z => h838 d bad z
  have u49 : (¬ (w 12 = .A)) := fun z => h832 d bad z
  have u50 : (¬ (w 12 = .U)) := fun z => h830 d bad z
  exact h13 d bad u49 u50 u51 x0

private theorem h842 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (Compatible (w 8) (w 11))) → False := by
  intro x0
  have u48 : (w 11 = .G) := Classical.byContradiction (fun z => h839 d bad z)
  have u35 : (w 8 = .C) := Classical.byContradiction (fun z => h810 d bad z)
  exact h239 d bad u35 u48 x0

private theorem h845 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : (¬ (Compatible (w 12) (w 14))) → False := by
  intro x0
  have u52 : (w 12 = .G) := Classical.byContradiction (fun z => h840 d bad z)
  have u59 : (w 14 = .C) := Classical.byContradiction (fun z => h806 d bad z)
  exact h324 d bad u52 u59 x0

private theorem h848 {w : Sequence 20} (d : UniqueDesigns w target) (bad : ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) : False := by
  have u128 : (Compatible (w 8) (w 11)) := Classical.byContradiction (fun z => h842 d bad z)
  have u149 : (Compatible (w 12) (w 14)) := Classical.byContradiction (fun z => h845 d bad z)
  have u125 : (Compatible (w 7) (w 15)) := Classical.byContradiction (fun z => h799 d bad z)
  exact h461 d bad u125 u128 u149

theorem law {w : Sequence 20} (d : UniqueDesigns w target) : ¬ (ExchangeColor.family (w 0) ≠ ExchangeColor.family (w 5)) := h848 d
#print axioms law
end ChainSuffix
